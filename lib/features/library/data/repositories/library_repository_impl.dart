// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:http/http.dart' as http;
import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/database/app_database.dart' as db;
// MediaFormats lives alongside AppConstants.
import 'package:ember_audio/core/database/entity_mappers.dart';
import 'package:ember_audio/core/database/library_fts.dart';
import 'package:ember_audio/core/database/tracks_with_details_query.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/failure.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/library/data/media_duration_reader.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'package:ember_audio/core/services/artwork_extractor.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:ember_audio/core/services/audio_checksum_calculator.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/services/media_offload_service.dart';
import 'package:rxdart/rxdart.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ember_audio/core/utils/locale_collator.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/features/playlists/data/mood_background_service.dart';
import 'package:ember_audio/features/playlists/data/mood_playlist_service.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/remote/data/services/plex_service.dart';
import 'package:ember_audio/features/remote/data/services/subsonic_service.dart';
import 'package:ember_audio/core/presentation/widgets/artwork_pie.dart';
import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';

/// Drift-backed [LibraryRepository] implementation.
@LazySingleton(as: LibraryRepository)
class LibraryRepositoryImpl implements LibraryRepository {
  /// Creates a library repository.
  LibraryRepositoryImpl(
    this._database,
    this._thumbnailService,
    this._trackTagRepository,
    this._moodPlaylistService, {
    FlutterSecureStorage secureStorage = const FlutterSecureStorage(
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    ),
    MediaDurationReader durationReader = const MediaDurationReader(),
  }) : _secureStorage = secureStorage,
       _durationReader = durationReader;

  final db.AppDatabase _database;
  final MediaDurationReader _durationReader;
  final ArtworkThumbnailService _thumbnailService;
  final TrackTagRepository _trackTagRepository;
  final MoodPlaylistService _moodPlaylistService;
  final FlutterSecureStorage _secureStorage;
  final Map<String, String> _credentialCache = {};
  final Uuid _uuid = const Uuid();
  DateTime? _lastCleanupTime;
  bool _isCleaningUp = false;

  List<List<T>> _chunkList<T>(List<T> list, int size) {
    final chunks = <List<T>>[];
    for (var i = 0; i < list.length; i += size) {
      chunks.add(list.sublist(i, (i + size).clamp(0, list.length)));
    }
    return chunks;
  }

  Future<Map<String, List<String>>> _getGenresForTrackIds(
    List<String> trackIds,
  ) async {
    if (trackIds.isEmpty) return {};
    const chunkSize = 500;
    final result = <String, List<String>>{};

    for (var i = 0; i < trackIds.length; i += chunkSize) {
      final chunk = trackIds.sublist(
        i,
        math.min(i + chunkSize, trackIds.length),
      );
      final placeholders = List.filled(chunk.length, '?').join(',');
      final rows = await _database
          .customSelect(
            '''
            SELECT tg.track_id, g.name 
            FROM track_genres tg
            JOIN genres g ON g.id = tg.genre_id
            WHERE tg.track_id IN ($placeholders)
            ORDER BY tg.count DESC, LOWER(g.name) ASC
            ''',
            variables: chunk.map((id) => Variable.withString(id)).toList(),
            readsFrom: {_database.trackGenres, _database.genres},
          )
          .get();

      for (final row in rows) {
        final tId = row.read<String>('track_id');
        final gName = row.read<String>('name');
        (result[tId] ??= []).add(gName);
      }
    }
    return result;
  }

  /// Deduplicates a list of tracks by ID, keeping the first occurrence.
  /// Necessary because JOINs on junction tables (track_artworks, album_artworks)
  /// can produce multiple rows for the same track when duplicate artwork records
  /// share the same source path.
  List<Track> _deduplicateTracks(List<Track> tracks) {
    final seen = <String>{};
    return tracks.where((t) => seen.add(t.id)).toList();
  }

  Future<List<Track>> _populateGenresForTracks(List<Track> tracks) async {
    if (tracks.isEmpty) return tracks;
    final trackIds = tracks.map((t) => t.id).toList();
    final genreMap = await _getGenresForTrackIds(trackIds);
    return tracks.map((t) {
      final gList = genreMap[t.id];
      if (gList != null && gList.isNotEmpty) {
        return t.copyWith(genres: gList);
      }
      return t;
    }).toList();
  }

  Future<List<TrackOverview>> _populateGenresForOverviews(
    List<TrackOverview> tracks,
  ) async {
    if (tracks.isEmpty) return tracks;
    final trackIds = tracks.map((t) => t.id).toList();
    final genreMap = await _getGenresForTrackIds(trackIds);
    return tracks.map((t) {
      final gList = genreMap[t.id];
      if (gList != null && gList.isNotEmpty) {
        return t.copyWith(genres: gList);
      }
      return t;
    }).toList();
  }

  /// Single-pass instantiation of [Track]s with genres and deduplication,
  /// avoiding redundant [Track.copyWith] calls over thousands of items.
  Future<List<Track>> _tracksFromDetailsWithGenres(
    List<db.TracksWithDetailsResult> rows,
  ) async {
    if (rows.isEmpty) return const [];
    final trackIds = <String>{};
    for (final r in rows) {
      trackIds.add(r.id);
    }
    final genreMap = await _getGenresForTrackIds(trackIds.toList());
    final seen = <String>{};
    final tracks = <Track>[];
    for (final row in rows) {
      if (seen.add(row.id)) {
        final genres = genreMap[row.id] ?? const [];
        tracks.add(EntityMappers.trackFromView(row, genres: genres));
      }
    }
    return tracks;
  }

  /// Single-pass instantiation of [TrackOverview]s with genres and deduplication.
  Future<List<TrackOverview>> _overviewsFromDetailsWithGenres(
    List<db.TracksWithDetailsResult> rows,
  ) async {
    if (rows.isEmpty) return const [];
    final trackIds = <String>{};
    for (final r in rows) {
      trackIds.add(r.id);
    }
    final genreMap = await _getGenresForTrackIds(trackIds.toList());
    final seen = <String>{};
    final overviews = <TrackOverview>[];
    for (final row in rows) {
      if (seen.add(row.id)) {
        final genres = genreMap[row.id] ?? const [];
        overviews.add(EntityMappers.trackOverviewFromView(row, genres: genres));
      }
    }
    return overviews;
  }

  List<Track> _tracksFromDetails(List<db.TracksWithDetailsResult> rows) {
    return _deduplicateTracks(rows.map(EntityMappers.trackFromView).toList());
  }

  void _sortAlbumTracks(List<db.TracksWithDetailsResult> rows) {
    rows.sort((a, b) {
      final discCmp = (a.discNumber ?? 0).compareTo(b.discNumber ?? 0);
      if (discCmp != 0) return discCmp;
      final trackCmp = (a.trackNumber ?? 0).compareTo(b.trackNumber ?? 0);
      if (trackCmp != 0) return trackCmp;
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });
  }

  /// Returns a SQL predicate fragment restricting `tracks` (aliased as `t`) to
  /// locally available / downloaded tracks when [downloadedOnly] is `true`.
  static String _downloadedTrackSql(bool downloadedOnly) {
    if (!downloadedOnly) return '';
    return " AND t.source = ${db.TrackSource.local.index} AND t.path NOT LIKE 'remote://%'";
  }

  static String _buildArtistOverviewsQuery({bool downloadedOnly = false}) {
    final dl = _downloadedTrackSql(downloadedOnly);
    return '''
    SELECT 
      ar.id AS artist_id,
      ar.name AS artist_name,
      ar.is_favorite AS is_favorite,
      COALESCE(
        (
          SELECT aw.medium_path 
          FROM artist_artworks aa 
          JOIN artworks aw ON aw.id = aa.artwork_id 
          LEFT JOIN album_artworks ala ON ala.artwork_id = aw.id
          LEFT JOIN track_artworks ta ON ta.artwork_id = aw.id
          WHERE aa.artist_id = ar.id AND aw.medium_path IS NOT NULL 
          ORDER BY (CASE WHEN ala.album_id IS NULL AND ta.track_id IS NULL THEN 0 ELSE 1 END) ASC, aa."primary" DESC, aw.created_at_ms DESC
          LIMIT 1
        ),
        (
          SELECT aw.medium_path
          FROM track_artists ta
          JOIN track_artworks tr_aw ON tr_aw.track_id = ta.track_id AND tr_aw.type = 3
          JOIN artworks aw ON aw.id = tr_aw.artwork_id
          WHERE ta.artist_id = ar.id AND aw.medium_path IS NOT NULL
          ORDER BY aw.created_at_ms DESC
          LIMIT 1
        ),
        (
          SELECT aw.medium_path
          FROM tracks t
          JOIN track_artworks tr_aw ON tr_aw.track_id = t.id AND tr_aw.type = 3
          JOIN artworks aw ON aw.id = tr_aw.artwork_id
          WHERE t.artist_id = ar.id AND aw.medium_path IS NOT NULL
          ORDER BY aw.created_at_ms DESC
          LIMIT 1
        )
      ) AS artwork_path,
      COUNT(DISTINCT link.album_id) AS album_count,
      COUNT(DISTINCT link.track_id) AS track_count
    FROM artists ar
    JOIN (
      SELECT ala.artist_id, t.id AS track_id, COALESCE(NULLIF(t.album_id, ''), 'unknown') AS album_id
      FROM album_artists ala
      JOIN tracks t ON t.album_id = ala.album_id
      WHERE t.delete_at_ms IS NULL$dl

      UNION

      SELECT al.artist_id, t.id AS track_id, COALESCE(NULLIF(t.album_id, ''), 'unknown') AS album_id
      FROM albums al
      JOIN tracks t ON t.album_id = al.id
      WHERE al.artist_id IS NOT NULL AND t.delete_at_ms IS NULL$dl

      UNION

      SELECT t.artist_id, t.id AS track_id, COALESCE(NULLIF(t.album_id, ''), 'unknown') AS album_id
      FROM tracks t
      WHERE t.artist_id IS NOT NULL AND t.delete_at_ms IS NULL$dl

      UNION

      SELECT ta.artist_id, t.id AS track_id, COALESCE(NULLIF(t.album_id, ''), 'unknown') AS album_id
      FROM track_artists ta
      JOIN tracks t ON t.id = ta.track_id
      WHERE t.delete_at_ms IS NULL$dl
    ) link ON link.artist_id = ar.id
    WHERE ar.name IS NOT NULL AND ar.name != ''
    GROUP BY ar.id, ar.name
    ORDER BY LOWER(artist_name) ASC
  ''';
  }

  static String _buildAlbumArtistOverviewsQuery({bool downloadedOnly = false}) {
    final dl = _downloadedTrackSql(downloadedOnly);
    return '''
    SELECT 
      ar.id AS artist_id,
      ar.name AS artist_name,
      ar.is_favorite AS is_favorite,
      COALESCE(
        (
          SELECT aw.medium_path 
          FROM artist_artworks aa 
          JOIN artworks aw ON aw.id = aa.artwork_id 
          LEFT JOIN album_artworks ala ON ala.artwork_id = aw.id
          LEFT JOIN track_artworks ta ON ta.artwork_id = aw.id
          WHERE aa.artist_id = ar.id AND aw.medium_path IS NOT NULL 
          ORDER BY (CASE WHEN ala.album_id IS NULL AND ta.track_id IS NULL THEN 0 ELSE 1 END) ASC, aa."primary" DESC, aw.created_at_ms DESC
          LIMIT 1
        ),
        (
          SELECT aw.medium_path
          FROM track_artists ta
          JOIN track_artworks tr_aw ON tr_aw.track_id = ta.track_id AND tr_aw.type = 3
          JOIN artworks aw ON aw.id = tr_aw.artwork_id
          WHERE ta.artist_id = ar.id AND aw.medium_path IS NOT NULL
          ORDER BY aw.created_at_ms DESC
          LIMIT 1
        ),
        (
          SELECT aw.medium_path
          FROM tracks t
          JOIN track_artworks tr_aw ON tr_aw.track_id = t.id AND tr_aw.type = 3
          JOIN artworks aw ON aw.id = tr_aw.artwork_id
          WHERE t.artist_id = ar.id AND aw.medium_path IS NOT NULL
          ORDER BY aw.created_at_ms DESC
          LIMIT 1
        )
      ) AS artwork_path,
      COUNT(DISTINCT link.album_id) AS album_count,
      COUNT(DISTINCT link.track_id) AS track_count
    FROM artists ar
    JOIN (
      SELECT ala.artist_id, t.id AS track_id, COALESCE(NULLIF(t.album_id, ''), 'unknown') AS album_id
      FROM album_artists ala
      JOIN tracks t ON t.album_id = ala.album_id
      WHERE t.delete_at_ms IS NULL$dl

      UNION

      SELECT al.artist_id, t.id AS track_id, COALESCE(NULLIF(t.album_id, ''), 'unknown') AS album_id
      FROM albums al
      JOIN tracks t ON t.album_id = al.id
      WHERE al.artist_id IS NOT NULL AND t.delete_at_ms IS NULL$dl

      UNION

      SELECT t.artist_id, t.id AS track_id, COALESCE(NULLIF(t.album_id, ''), 'unknown') AS album_id
      FROM tracks t
      LEFT JOIN albums al ON al.id = t.album_id
      WHERE t.artist_id IS NOT NULL 
        AND t.delete_at_ms IS NULL$dl
        AND (
          t.album_id IS NULL 
          OR t.album_id = '' 
          OR (
            al.artist_id IS NULL 
            AND NOT EXISTS (SELECT 1 FROM album_artists aa WHERE aa.album_id = al.id)
          )
        )
    ) link ON link.artist_id = ar.id
    WHERE ar.name IS NOT NULL AND ar.name != ''
    GROUP BY ar.id, ar.name
    ORDER BY LOWER(artist_name) ASC
  ''';
  }

  Set<TableInfo> get _artistOverviewsTables => {
    _database.tracks,
    _database.artists,
    _database.albums,
    _database.artistArtworks,
    _database.artworks,
    _database.artistMetadata,
    _database.trackArtists,
    _database.albumArtists,
    _database.playerSettings,
  };

  Future<LibraryGroupingMode> _getLibraryGroupingSetting() async {
    try {
      final setting = await (_database.select(
        _database.playerSettings,
      )..where((s) => s.id.equals('default'))).getSingleOrNull();
      return setting?.libraryGrouping ?? LibraryGroupingMode.artist;
    } catch (_) {
      return LibraryGroupingMode.artist;
    }
  }

  @override
  Stream<List<ArtistOverview>> watchArtistOverviews({
    LibraryGroupingMode? groupBy,
    bool downloadedOnly = false,
  }) {
    _cleanupExpiredTracks();
    if (groupBy != null) {
      final query = groupBy == LibraryGroupingMode.albumArtist
          ? _buildAlbumArtistOverviewsQuery(downloadedOnly: downloadedOnly)
          : _buildArtistOverviewsQuery(downloadedOnly: downloadedOnly);
      return _database
          .customSelect(query, readsFrom: _artistOverviewsTables)
          .watch()
          .asyncMap(_mapArtistOverviewRows);
    }
    return (_database.select(_database.playerSettings)
          ..where((s) => s.id.equals('default')))
        .watchSingleOrNull()
        .switchMap((setting) {
          final mode = setting?.libraryGrouping ?? LibraryGroupingMode.artist;
          final query = mode == LibraryGroupingMode.albumArtist
              ? _buildAlbumArtistOverviewsQuery(downloadedOnly: downloadedOnly)
              : _buildArtistOverviewsQuery(downloadedOnly: downloadedOnly);
          return _database
              .customSelect(query, readsFrom: _artistOverviewsTables)
              .watch()
              .asyncMap(_mapArtistOverviewRows);
        });
  }

  Future<List<ArtistOverview>> _mapArtistOverviewRows(
    List<QueryRow> rows,
  ) async {
    final docsPath =
        AppPathResolver.cachedDocsPath ??
        (await getApplicationDocumentsDirectory()).path;
    final artistsDir = Directory(p.join(docsPath, 'artists'));
    final Set<String> customArtistFiles = artistsDir.existsSync()
        ? artistsDir
              .listSync()
              .whereType<File>()
              .map((f) => p.basename(f.path))
              .toSet()
        : const <String>{};

    final overviews = rows.map((row) {
      final id = row.read<String>('artist_id');
      final name = row.read<String>('artist_name');
      final albumCount = row.read<int>('album_count');
      final trackCount = row.read<int>('track_count');
      final isFavorite = row.read<bool>('is_favorite');

      final safeName = AppPathResolver.safeArtistName(name);
      final customFileName = '$safeName.jpg';
      String? finalPicturePath;

      if (customArtistFiles.contains(customFileName)) {
        finalPicturePath = p.join(artistsDir.path, customFileName);
      } else {
        final artistPicturePath = row.readNullable<String>('artwork_path');
        if (artistPicturePath != null && artistPicturePath.isNotEmpty) {
          finalPicturePath = AppPathResolver.resolve(artistPicturePath);
        }
      }

      return ArtistOverview(
        id: id.isNotEmpty ? id : name,
        name: name,
        picturePath: finalPicturePath,
        albumCount: albumCount > 0 ? albumCount : 1,
        trackCount: trackCount,
        isFavorite: isFavorite,
      );
    }).toList();

    LocaleCollator.current().sortByMedia(overviews, (a) => a.name);
    return overviews;
  }

  @override
  Future<Result<List<ArtistOverview>>> getArtistOverviews({
    LibraryGroupingMode? groupBy,
    bool downloadedOnly = false,
  }) async {
    try {
      _cleanupExpiredTracks();
      final mode = groupBy ?? await _getLibraryGroupingSetting();
      final query = mode == LibraryGroupingMode.albumArtist
          ? _buildAlbumArtistOverviewsQuery(downloadedOnly: downloadedOnly)
          : _buildArtistOverviewsQuery(downloadedOnly: downloadedOnly);
      final rows = await _database
          .customSelect(query, readsFrom: _artistOverviewsTables)
          .get();

      final overviews = await _mapArtistOverviewRows(rows);
      return Success(overviews);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<List<Track>>> getTracksForArtist(String artistName) async {
    try {
      _cleanupExpiredTracks();
      final rows = await _database
          .selectTracksWithDetailsForArtist(artistName)
          .get();
      rows.sort((a, b) => a.title.compareTo(b.title));
      return Success(_tracksFromDetails(rows));
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<List<Track>>> getTracksForArtists(
    List<String> artistNames,
  ) async {
    if (artistNames.isEmpty) {
      return const Success([]);
    }
    try {
      _cleanupExpiredTracks();
      const chunkSize = 250;
      final allRows = <db.TracksWithDetailsResult>[];
      for (var i = 0; i < artistNames.length; i += chunkSize) {
        final chunk = artistNames.sublist(
          i,
          (i + chunkSize).clamp(0, artistNames.length),
        );
        final rows = await _database
            .selectTracksWithDetailsForArtists(chunk)
            .get();
        allRows.addAll(rows);
      }
      allRows.sort((a, b) => a.title.compareTo(b.title));
      return Success(_tracksFromDetails(allRows));
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  static bool _isUnknownArtistIdentifier(String artistIdOrName) {
    final lower = artistIdOrName.trim().toLowerCase();
    return lower.isEmpty || lower == 'unknown' || lower == 'unknown artist';
  }

  /// Indexed CTE query for an artist's owned albums.
  /// Resolves matching artist IDs first via PK / COLLATE NOCASE index, then gathers
  /// only that artist's tracks via indexed UNIONs before joining artworks and tags.
  static String _buildAlbumOverviewsForArtistQuery({
    bool downloadedOnly = false,
  }) {
    final dl = _downloadedTrackSql(downloadedOnly);
    return '''
    WITH target_artists AS (
      SELECT id FROM artists
      WHERE id = ? OR name = ? COLLATE NOCASE
    ),
    artist_albums AS (
      SELECT al.id FROM albums al
      WHERE al.artist_id IN (SELECT id FROM target_artists)
      UNION
      SELECT aa.album_id AS id FROM album_artists aa
      WHERE aa.artist_id IN (SELECT id FROM target_artists)
    ),
    matched_tracks AS (
      SELECT t.id FROM tracks t
      WHERE t.delete_at_ms IS NULL$dl AND t.album_id IN (SELECT id FROM artist_albums)
      UNION
      SELECT t.id FROM tracks t
      LEFT JOIN albums al ON al.id = t.album_id
      WHERE t.delete_at_ms IS NULL$dl
        AND al.artist_id IS NULL
        AND t.artist_id IN (SELECT id FROM target_artists)
      UNION
      SELECT ta.track_id AS id FROM track_artists ta
      JOIN tracks t ON t.id = ta.track_id
      LEFT JOIN albums al ON al.id = t.album_id
      WHERE t.delete_at_ms IS NULL$dl
        AND al.artist_id IS NULL
        AND ta.artist_id IN (SELECT id FROM target_artists)
    )
    SELECT 
      MIN(COALESCE(NULLIF(al.id, ''), NULLIF(t.album_id, ''), 'unknown')) AS album_id,
      COALESCE(NULLIF(al.title, ''), 'Unknown album') AS album_title,
      COALESCE(NULLIF(al.display_artist, ''), NULLIF(alb_a.name, ''), NULLIF(a.name, ''), 'Unknown artist') AS artist_name,
      COALESCE(NULLIF(alb_a.id, ''), NULLIF(al.artist_id, ''), NULLIF(a.id, ''), NULLIF(t.artist_id, ''), 'unknown') AS artist_id,
      MAX(COALESCE(art.source_path, tart.source_path)) AS artwork_path,
      COUNT(DISTINCT t.id) AS track_count,
      COALESCE(
        al.year,
        MIN(CASE WHEN UPPER(tt.tag_type_id) IN ('YEAR', 'DATE', 'TYER', 'RELEASEDATE', 'RELEASE_DATE') THEN NULLIF(CAST(SUBSTR(tt.value, 1, 4) AS INTEGER), 0) END),
        MIN(CASE WHEN UPPER(tt.tag_type_id) IN ('ORIGINALYEAR', 'ORIGINALDATE') THEN NULLIF(CAST(SUBSTR(tt.value, 1, 4) AS INTEGER), 0) END)
      ) AS album_year,
      NULLIF(TRIM(al.music_brainz_id), '') AS album_music_brainz_id,
      MAX(COALESCE(al.is_favorite, 0)) AS is_favorite
    FROM matched_tracks mt
    JOIN tracks t ON t.id = mt.id
    LEFT JOIN albums al ON al.id = t.album_id
    LEFT JOIN artists alb_a ON alb_a.id = al.artist_id
    LEFT JOIN artists a ON a.id = t.artist_id
    LEFT JOIN album_artworks ala ON ala.album_id = al.id
    LEFT JOIN artworks art ON art.id = ala.artwork_id
    LEFT JOIN track_artworks ta ON ta.track_id = t.id AND ta.type = 3
    LEFT JOIN artworks tart ON tart.id = ta.artwork_id
    LEFT JOIN track_tags tt ON tt.track_id = t.id 
      AND UPPER(tt.tag_type_id) IN ('YEAR', 'DATE', 'TYER', 'RELEASEDATE', 'RELEASE_DATE', 'ORIGINALYEAR', 'ORIGINALDATE')
      AND tt.value GLOB '[12][0-9][0-9][0-9]*'
    GROUP BY
      LOWER(COALESCE(NULLIF(al.title, ''), 'Unknown album')),
      COALESCE(al.year, 0),
      LOWER(COALESCE(NULLIF(TRIM(al.music_brainz_id), ''), ''))
    ORDER BY LOWER(album_title) ASC, COALESCE(album_year, 9999) ASC, album_id ASC
  ''';
  }

  static String _buildUnknownArtistAlbumOverviewsQuery({
    bool downloadedOnly = false,
  }) {
    final dl = _downloadedTrackSql(downloadedOnly);
    return '''
    SELECT 
      MIN(COALESCE(NULLIF(al.id, ''), NULLIF(t.album_id, ''), 'unknown')) AS album_id,
      COALESCE(NULLIF(al.title, ''), 'Unknown album') AS album_title,
      COALESCE(NULLIF(al.display_artist, ''), NULLIF(alb_a.name, ''), NULLIF(a.name, ''), 'Unknown artist') AS artist_name,
      COALESCE(NULLIF(alb_a.id, ''), NULLIF(al.artist_id, ''), NULLIF(a.id, ''), NULLIF(t.artist_id, ''), 'unknown') AS artist_id,
      MAX(COALESCE(art.source_path, tart.source_path)) AS artwork_path,
      COUNT(DISTINCT t.id) AS track_count,
      COALESCE(
        al.year,
        MIN(CASE WHEN UPPER(tt.tag_type_id) IN ('YEAR', 'DATE', 'TYER', 'RELEASEDATE', 'RELEASE_DATE') THEN NULLIF(CAST(SUBSTR(tt.value, 1, 4) AS INTEGER), 0) END),
        MIN(CASE WHEN UPPER(tt.tag_type_id) IN ('ORIGINALYEAR', 'ORIGINALDATE') THEN NULLIF(CAST(SUBSTR(tt.value, 1, 4) AS INTEGER), 0) END)
      ) AS album_year,
      NULLIF(TRIM(al.music_brainz_id), '') AS album_music_brainz_id,
      MAX(COALESCE(al.is_favorite, 0)) AS is_favorite
    FROM tracks t
    LEFT JOIN albums al ON al.id = t.album_id
    LEFT JOIN artists alb_a ON alb_a.id = al.artist_id
    LEFT JOIN artists a ON a.id = t.artist_id
    LEFT JOIN album_artworks ala ON ala.album_id = al.id
    LEFT JOIN artworks art ON art.id = ala.artwork_id
    LEFT JOIN track_artworks ta ON ta.track_id = t.id AND ta.type = 3
    LEFT JOIN artworks tart ON tart.id = ta.artwork_id
    LEFT JOIN track_tags tt ON tt.track_id = t.id 
      AND UPPER(tt.tag_type_id) IN ('YEAR', 'DATE', 'TYER', 'RELEASEDATE', 'RELEASE_DATE', 'ORIGINALYEAR', 'ORIGINALDATE')
      AND tt.value GLOB '[12][0-9][0-9][0-9]*'
    WHERE t.delete_at_ms IS NULL$dl
      AND (alb_a.id IS NULL OR alb_a.name IS NULL OR alb_a.name = '' OR LOWER(alb_a.name) = 'unknown artist')
    GROUP BY
      LOWER(COALESCE(NULLIF(al.title, ''), 'Unknown album')),
      COALESCE(al.year, 0),
      LOWER(COALESCE(NULLIF(TRIM(al.music_brainz_id), ''), ''))
    ORDER BY LOWER(album_title) ASC, COALESCE(album_year, 9999) ASC, album_id ASC
  ''';
  }

  static String _buildAllAlbumOverviewsQuery({bool downloadedOnly = false}) {
    final dl = _downloadedTrackSql(downloadedOnly);
    return '''
    SELECT 
      MIN(COALESCE(NULLIF(al.id, ''), NULLIF(t.album_id, ''), 'unknown')) AS album_id,
      COALESCE(NULLIF(al.title, ''), 'Unknown album') AS album_title,
      COALESCE(NULLIF(al.display_artist, ''), NULLIF(alb_a.name, ''), NULLIF(a.name, ''), 'Unknown artist') AS artist_name,
      COALESCE(NULLIF(alb_a.id, ''), NULLIF(al.artist_id, ''), NULLIF(a.id, ''), NULLIF(t.artist_id, ''), 'unknown') AS artist_id,
      MAX(COALESCE(art.source_path, tart.source_path)) AS artwork_path,
      COUNT(DISTINCT t.id) AS track_count,
      COALESCE(
        al.year,
        MIN(CASE WHEN UPPER(tt.tag_type_id) IN ('YEAR', 'DATE', 'TYER', 'RELEASEDATE', 'RELEASE_DATE') THEN NULLIF(CAST(SUBSTR(tt.value, 1, 4) AS INTEGER), 0) END),
        MIN(CASE WHEN UPPER(tt.tag_type_id) IN ('ORIGINALYEAR', 'ORIGINALDATE') THEN NULLIF(CAST(SUBSTR(tt.value, 1, 4) AS INTEGER), 0) END)
      ) AS album_year,
      NULLIF(TRIM(al.music_brainz_id), '') AS album_music_brainz_id,
      MAX(COALESCE(al.is_favorite, 0)) AS is_favorite
    FROM tracks t
    LEFT JOIN albums al ON al.id = t.album_id
    LEFT JOIN artists alb_a ON alb_a.id = al.artist_id
    LEFT JOIN artists a ON a.id = t.artist_id
    LEFT JOIN album_artworks ala ON ala.album_id = al.id
    LEFT JOIN artworks art ON art.id = ala.artwork_id
    LEFT JOIN track_artworks ta ON ta.track_id = t.id AND ta.type = 3
    LEFT JOIN artworks tart ON tart.id = ta.artwork_id
    LEFT JOIN track_tags tt ON tt.track_id = t.id 
      AND UPPER(tt.tag_type_id) IN ('YEAR', 'DATE', 'TYER', 'RELEASEDATE', 'RELEASE_DATE', 'ORIGINALYEAR', 'ORIGINALDATE')
      AND tt.value GLOB '[12][0-9][0-9][0-9]*'
    WHERE t.delete_at_ms IS NULL$dl
    GROUP BY
      LOWER(COALESCE(NULLIF(al.title, ''), 'Unknown album')),
      LOWER(COALESCE(NULLIF(al.display_artist, ''), NULLIF(alb_a.name, ''), NULLIF(a.name, ''), 'Unknown artist')),
      COALESCE(al.year, 0),
      LOWER(COALESCE(NULLIF(TRIM(al.music_brainz_id), ''), ''))
    ORDER BY LOWER(album_title) ASC, COALESCE(album_year, 9999) ASC, album_id ASC
  ''';
  }

  /// Indexed CTE query for albums an artist appears on (guest / compilation tracks).
  static String _buildAppearsOnAlbumOverviewsForArtistQuery({
    bool downloadedOnly = false,
  }) {
    final dl = _downloadedTrackSql(downloadedOnly);
    return '''
    WITH target_artists AS (
      SELECT id, name FROM artists
      WHERE id = ? OR name = ? COLLATE NOCASE
    ),
    owned_albums AS (
      SELECT al.id FROM albums al
      WHERE al.artist_id IN (SELECT id FROM target_artists)
      UNION
      SELECT aa.album_id AS id FROM album_artists aa
      WHERE aa.artist_id IN (SELECT id FROM target_artists)
    ),
    featured_tracks AS (
      SELECT t.id FROM tracks t
      WHERE t.delete_at_ms IS NULL$dl AND t.artist_id IN (SELECT id FROM target_artists)
      UNION
      SELECT ta.track_id AS id FROM track_artists ta
      JOIN tracks t ON t.id = ta.track_id
      WHERE t.delete_at_ms IS NULL$dl AND ta.artist_id IN (SELECT id FROM target_artists)
    )
    SELECT 
      MIN(COALESCE(NULLIF(al.id, ''), NULLIF(t.album_id, ''), 'unknown')) AS album_id,
      COALESCE(NULLIF(al.title, ''), 'Unknown album') AS album_title,
      COALESCE(NULLIF(al.display_artist, ''), NULLIF(alb_a.name, ''), 'Unknown artist') AS artist_name,
      COALESCE(NULLIF(alb_a.id, ''), NULLIF(al.artist_id, ''), 'unknown') AS artist_id,
      MAX(COALESCE(art.source_path, tart.source_path)) AS artwork_path,
      COUNT(DISTINCT t.id) AS track_count,
      COALESCE(
        al.year,
        MIN(CASE WHEN UPPER(tt.tag_type_id) IN ('YEAR', 'DATE', 'TYER', 'RELEASEDATE', 'RELEASE_DATE') THEN NULLIF(CAST(SUBSTR(tt.value, 1, 4) AS INTEGER), 0) END),
        MIN(CASE WHEN UPPER(tt.tag_type_id) IN ('ORIGINALYEAR', 'ORIGINALDATE') THEN NULLIF(CAST(SUBSTR(tt.value, 1, 4) AS INTEGER), 0) END)
      ) AS album_year,
      NULLIF(TRIM(al.music_brainz_id), '') AS album_music_brainz_id,
      MAX(COALESCE(al.is_favorite, 0)) AS is_favorite
    FROM featured_tracks ft
    JOIN tracks t ON t.id = ft.id
    LEFT JOIN albums al ON al.id = t.album_id
    LEFT JOIN artists alb_a ON alb_a.id = al.artist_id
    LEFT JOIN album_artworks ala ON ala.album_id = al.id
    LEFT JOIN artworks art ON art.id = ala.artwork_id
    LEFT JOIN track_artworks ta ON ta.track_id = t.id AND ta.type = 3
    LEFT JOIN artworks tart ON tart.id = ta.artwork_id
    LEFT JOIN track_tags tt ON tt.track_id = t.id 
      AND UPPER(tt.tag_type_id) IN ('YEAR', 'DATE', 'TYER', 'RELEASEDATE', 'RELEASE_DATE', 'ORIGINALYEAR', 'ORIGINALDATE')
      AND tt.value GLOB '[12][0-9][0-9][0-9]*'
    WHERE (
      (al.id IS NULL OR al.id NOT IN (SELECT id FROM owned_albums))
      OR (
        alb_a.name IS NOT NULL
        AND LOWER(alb_a.name) = 'various artists'
        AND NOT EXISTS (SELECT 1 FROM target_artists WHERE LOWER(name) = 'various artists')
      )
    )
    GROUP BY
      LOWER(COALESCE(NULLIF(al.title, ''), 'Unknown album')),
      COALESCE(al.year, 0),
      LOWER(COALESCE(NULLIF(TRIM(al.music_brainz_id), ''), ''))
    ORDER BY LOWER(album_title) ASC, COALESCE(album_year, 9999) ASC, album_id ASC
  ''';
  }

  Set<TableInfo> get _albumOverviewsTables => {
    _database.tracks,
    _database.artists,
    _database.albums,
    _database.albumArtworks,
    _database.trackArtworks,
    _database.artworks,
    _database.albumArtists,
    _database.trackArtists,
    _database.trackTags,
  };

  List<AlbumOverview> _mapAlbumOverviewRows(List<QueryRow> rows) {
    final collator = LocaleCollator.current();
    final overviews = rows.map((row) {
      return AlbumOverview(
        id: row.read<String>('album_id'),
        title: row.read<String>('album_title'),
        artistName: row.read<String>('artist_name'),
        artistId: row.readNullable<String>('artist_id'),
        artworkPath: row.readNullable<String>('artwork_path') != null
            ? AppPathResolver.resolve(row.readNullable<String>('artwork_path')!)
            : null,
        trackCount: row.read<int>('track_count'),
        year: row.readNullable<int>('album_year'),
        musicBrainzId: row.readNullable<String>('album_music_brainz_id'),
        isFavorite: (row.readNullable<int>('is_favorite') ?? 0) == 1,
      );
    }).toList();
    overviews.sort((a, b) {
      final titleCmp = collator.compareMedia(a.title, b.title);
      if (titleCmp != 0) return titleCmp;
      final yearCmp = (a.year ?? 9999).compareTo(b.year ?? 9999);
      if (yearCmp != 0) return yearCmp;
      final mbCmp = (a.musicBrainzId ?? '').compareTo(b.musicBrainzId ?? '');
      if (mbCmp != 0) return mbCmp;
      return a.id.compareTo(b.id);
    });
    return overviews;
  }

  @override
  Stream<List<AlbumOverview>> watchAlbumOverviewsForArtist(
    String artistIdOrName, {
    bool downloadedOnly = false,
  }) {
    _cleanupExpiredTracks();
    final isUnknown = _isUnknownArtistIdentifier(artistIdOrName);
    final query = isUnknown
        ? _buildUnknownArtistAlbumOverviewsQuery(downloadedOnly: downloadedOnly)
        : _buildAlbumOverviewsForArtistQuery(downloadedOnly: downloadedOnly);
    final variables = isUnknown
        ? const <Variable>[]
        : [
            Variable.withString(artistIdOrName),
            Variable.withString(artistIdOrName),
          ];

    return _database
        .customSelect(
          query,
          variables: variables,
          readsFrom: _albumOverviewsTables,
        )
        .watch()
        .map(_mapAlbumOverviewRows);
  }

  @override
  Stream<List<AlbumOverview>> watchAlbumOverviews({
    bool downloadedOnly = false,
  }) {
    _cleanupExpiredTracks();
    return _database
        .customSelect(
          _buildAllAlbumOverviewsQuery(downloadedOnly: downloadedOnly),
          readsFrom: _albumOverviewsTables,
        )
        .watch()
        .map(_mapAlbumOverviewRows);
  }

  @override
  Stream<List<AlbumOverview>> watchAppearsOnAlbumOverviewsForArtist(
    String artistIdOrName, {
    bool downloadedOnly = false,
  }) {
    _cleanupExpiredTracks();
    if (_isUnknownArtistIdentifier(artistIdOrName)) {
      return Stream.value(const <AlbumOverview>[]);
    }
    final variables = [
      Variable.withString(artistIdOrName),
      Variable.withString(artistIdOrName),
    ];

    return _database
        .customSelect(
          _buildAppearsOnAlbumOverviewsForArtistQuery(
            downloadedOnly: downloadedOnly,
          ),
          variables: variables,
          readsFrom: _albumOverviewsTables,
        )
        .watch()
        .map(_mapAlbumOverviewRows);
  }

  @override
  Future<Result<List<AlbumOverview>>> getAlbumOverviewsForArtist(
    String artistIdOrName, {
    bool downloadedOnly = false,
  }) async {
    try {
      _cleanupExpiredTracks();
      final isUnknown = _isUnknownArtistIdentifier(artistIdOrName);
      final query = isUnknown
          ? _buildUnknownArtistAlbumOverviewsQuery(
              downloadedOnly: downloadedOnly,
            )
          : _buildAlbumOverviewsForArtistQuery(downloadedOnly: downloadedOnly);
      final variables = isUnknown
          ? const <Variable>[]
          : [
              Variable.withString(artistIdOrName),
              Variable.withString(artistIdOrName),
            ];

      final rows = await _database
          .customSelect(
            query,
            variables: variables,
            readsFrom: _albumOverviewsTables,
          )
          .get();

      return Success(_mapAlbumOverviewRows(rows));
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<List<AlbumOverview>>> getAlbumOverviews({
    bool downloadedOnly = false,
  }) async {
    try {
      _cleanupExpiredTracks();
      final rows = await _database
          .customSelect(
            _buildAllAlbumOverviewsQuery(downloadedOnly: downloadedOnly),
            readsFrom: _albumOverviewsTables,
          )
          .get();

      return Success(_mapAlbumOverviewRows(rows));
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<List<AlbumOverview>>> getAppearsOnAlbumOverviewsForArtist(
    String artistIdOrName, {
    bool downloadedOnly = false,
  }) async {
    try {
      _cleanupExpiredTracks();
      if (_isUnknownArtistIdentifier(artistIdOrName)) {
        return const Success(<AlbumOverview>[]);
      }
      final variables = [
        Variable.withString(artistIdOrName),
        Variable.withString(artistIdOrName),
      ];

      final rows = await _database
          .customSelect(
            _buildAppearsOnAlbumOverviewsForArtistQuery(
              downloadedOnly: downloadedOnly,
            ),
            variables: variables,
            readsFrom: _albumOverviewsTables,
          )
          .get();

      return Success(_mapAlbumOverviewRows(rows));
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Stream<List<Track>> watchTracksForArtist(String artistName) {
    return _database
        .selectTracksWithDetailsForArtist(artistName)
        .watch()
        .asyncMap((rows) async {
          rows.sort((a, b) => a.title.compareTo(b.title));
          return _tracksFromDetailsWithGenres(rows);
        });
  }

  @override
  Stream<List<Track>> watchTracksForAlbum(String artistName, String albumName) {
    return _database
        .selectTracksWithDetailsForAlbum(artistName, albumName)
        .watch()
        .asyncMap((rows) async {
          _sortAlbumTracks(rows);
          return _tracksFromDetailsWithGenres(rows);
        });
  }

  @override
  Stream<List<TrackOverview>> watchTrackOverviewsForAlbum(
    String artistName,
    String albumName,
  ) {
    _cleanupExpiredTracks();
    return _database
        .selectTracksWithDetailsForAlbum(artistName, albumName)
        .watch()
        .asyncMap((rows) async {
          _sortAlbumTracks(rows);
          return _overviewsFromDetailsWithGenres(rows);
        });
  }

  @override
  Future<Result<List<Track>>> getTracksForAlbum(
    String artistName,
    String albumName,
  ) async {
    try {
      _cleanupExpiredTracks();
      final rows = await _database
          .selectTracksWithDetailsForAlbum(artistName, albumName)
          .get();
      _sortAlbumTracks(rows);
      return Success(await _tracksFromDetailsWithGenres(rows));
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<List<TrackOverview>>> getTrackOverviewsForAlbum(
    String artistName,
    String albumName,
  ) async {
    try {
      _cleanupExpiredTracks();
      final rows = await _database
          .selectTracksWithDetailsForAlbum(artistName, albumName)
          .get();
      _sortAlbumTracks(rows);
      return Success(await _overviewsFromDetailsWithGenres(rows));
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Stream<List<Track>> watchTracks() {
    return _database
        .selectTracksWithDetailsWhere(
          't.delete_at_ms IS NULL',
          const [],
          orderBy: 'LOWER(t.title) ASC',
        )
        .watch()
        .asyncMap(_tracksFromDetailsWithGenres);
  }

  @override
  Future<Result<List<Track>>> getTracks() async {
    try {
      final rows = await _database
          .selectTracksWithDetailsWhere(
            't.delete_at_ms IS NULL',
            const [],
            orderBy: 'LOWER(t.title) ASC',
          )
          .get();
      return Success(await _tracksFromDetailsWithGenres(rows));
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<List<Track>>> getTracksByIds(List<String> ids) async {
    try {
      if (ids.isEmpty) return const Success([]);
      final rows = await _database.getTracksWithDetailsByIds(ids);
      return Success(await _tracksFromDetailsWithGenres(rows));
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<Track>> getTrackById(String id) async {
    try {
      final match = await _database.getTrackWithDetailsById(id);
      if (match == null) {
        return const ErrorResult(NotFoundFailure('Track not found'));
      }
      final track = EntityMappers.trackFromView(match);
      final populated = await _populateGenresForTracks([track]);
      return Success(populated.first);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<LibrarySearchResults> searchLibrary(
    String query, {
    int limit = 50,
    bool titleOnly = false,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return const LibrarySearchResults();
    }
    return _searchLibraryFts(trimmed, limit: limit, titleOnly: titleOnly);
  }

  Future<LibrarySearchResults> _searchLibraryFts(
    String query, {
    required int limit,
    required bool titleOnly,
  }) async {
    try {
      await _database.createLibraryFtsTable();
      final hits = await _database.searchLibraryFts(
        query,
        limit: limit * 3,
        titleOnly: titleOnly,
      );
      if (hits.isEmpty) {
        return const LibrarySearchResults();
      }

      final artistIds = <String>[];
      final seenArtistIds = <String>{};
      final albumIds = <String>[];
      final seenAlbumIds = <String>{};
      final trackIds = <String>[];
      final seenTrackIds = <String>{};
      for (final hit in hits) {
        if (hit.entityType == 'artist') {
          if (artistIds.length < limit && seenArtistIds.add(hit.entityId)) {
            artistIds.add(hit.entityId);
          }
        } else if (hit.entityType == 'album') {
          if (albumIds.length < limit && seenAlbumIds.add(hit.entityId)) {
            albumIds.add(hit.entityId);
          }
        } else if (hit.entityType == 'track') {
          if (trackIds.length < limit && seenTrackIds.add(hit.entityId)) {
            trackIds.add(hit.entityId);
          }
        }
      }

      final tracks = trackIds.isEmpty
          ? const <TrackOverview>[]
          : await _populateGenresForOverviews(
              (await _database.getTracksWithDetailsByIds(
                trackIds,
              )).map(EntityMappers.trackOverviewFromView).toList(),
            );
      final artists = artistIds.isEmpty
          ? const <ArtistOverview>[]
          : await _hydrateArtistOverviews(artistIds);
      final albums = albumIds.isEmpty
          ? const <AlbumOverview>[]
          : await _hydrateAlbumOverviews(albumIds);

      return LibrarySearchResults(
        artists: artists,
        albums: albums,
        tracks: tracks,
      );
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return const LibrarySearchResults();
    }
  }

  Future<List<ArtistOverview>> _hydrateArtistOverviews(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final overviews = await getArtistOverviews();
    final all = overviews.fold(
      onFailure: (_) => <ArtistOverview>[],
      onSuccess: (list) => list,
    );
    final byId = {for (final a in all) a.id: a};
    final result = <ArtistOverview>[];
    final seenIds = <String>{};
    for (final id in ids) {
      if (byId[id] != null) {
        final artist = byId[id]!;
        if (seenIds.add(artist.id)) {
          result.add(artist);
        }
      } else {
        final artistRow = await (_database.select(
          _database.artists,
        )..where((a) => a.id.equals(id) | a.name.equals(id))).getSingleOrNull();
        if (artistRow != null && seenIds.add(artistRow.id)) {
          result.add(
            ArtistOverview(
              id: artistRow.id,
              name: artistRow.name,
              albumCount: 0,
              trackCount: 0,
            ),
          );
        }
      }
    }
    return result;
  }

  Future<List<AlbumOverview>> _hydrateAlbumOverviews(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final uniqueIds = ids.toSet().toList();
    final placeholders = List.filled(uniqueIds.length, '?').join(',');
    final rows = await _database
        .customSelect(
          '''
          SELECT
            MIN(COALESCE(NULLIF(al.id, ''), NULLIF(t.album_id, ''), 'unknown'))
              AS album_id,
            COALESCE(NULLIF(al.title, ''), 'Unknown album') AS album_title,
            COALESCE(NULLIF(al.display_artist, ''), NULLIF(alb_a.name, ''), NULLIF(a.name, ''), 'Unknown artist') AS artist_name,
            COALESCE(NULLIF(alb_a.id, ''), NULLIF(al.artist_id, ''), NULLIF(a.id, ''), NULLIF(t.artist_id, ''), 'unknown')
              AS artist_id,
            MAX(COALESCE(art.source_path, tart.source_path)) AS artwork_path,
            COUNT(DISTINCT t.id) AS track_count,
            COALESCE(
              al.year,
              MIN(CASE WHEN UPPER(tt.tag_type_id) IN ('YEAR', 'DATE', 'TYER', 'RELEASEDATE', 'RELEASE_DATE') THEN NULLIF(CAST(SUBSTR(tt.value, 1, 4) AS INTEGER), 0) END),
              MIN(CASE WHEN UPPER(tt.tag_type_id) IN ('ORIGINALYEAR', 'ORIGINALDATE') THEN NULLIF(CAST(SUBSTR(tt.value, 1, 4) AS INTEGER), 0) END)
            ) AS album_year,
            NULLIF(TRIM(al.music_brainz_id), '') AS album_music_brainz_id
          FROM tracks t
          LEFT JOIN albums al ON al.id = t.album_id
          LEFT JOIN artists alb_a ON alb_a.id = al.artist_id
          LEFT JOIN artists a ON a.id = t.artist_id
          LEFT JOIN album_artworks ala ON ala.album_id = al.id
          LEFT JOIN artworks art ON art.id = ala.artwork_id
          LEFT JOIN track_artworks ta ON ta.track_id = t.id AND ta.type = 3
          LEFT JOIN artworks tart ON tart.id = ta.artwork_id
          LEFT JOIN track_tags tt ON tt.track_id = t.id 
            AND UPPER(tt.tag_type_id) IN ('YEAR', 'DATE', 'TYER', 'RELEASEDATE', 'RELEASE_DATE', 'ORIGINALYEAR', 'ORIGINALDATE')
            AND tt.value GLOB '[12][0-9][0-9][0-9]*'
          WHERE t.delete_at_ms IS NULL
            AND al.id IN ($placeholders)
          GROUP BY
            LOWER(COALESCE(NULLIF(al.title, ''), 'Unknown album')),
            LOWER(COALESCE(NULLIF(al.display_artist, ''), NULLIF(alb_a.name, ''), NULLIF(a.name, ''), 'Unknown artist')),
            COALESCE(al.year, 0),
            LOWER(COALESCE(NULLIF(TRIM(al.music_brainz_id), ''), ''))
          ''',
          variables: uniqueIds.map(Variable.withString).toList(),
          readsFrom: {
            _database.tracks,
            _database.artists,
            _database.albums,
            _database.albumArtworks,
            _database.trackArtworks,
            _database.artworks,
            _database.albumArtists,
            _database.trackArtists,
            _database.trackTags,
          },
        )
        .get();

    final orderIndex = <String, int>{
      for (var i = 0; i < uniqueIds.length; i++) uniqueIds[i]: i,
    };
    final hydrated = <AlbumOverview>[];
    for (final row in rows) {
      hydrated.add(
        AlbumOverview(
          id: row.read<String>('album_id'),
          title: row.read<String>('album_title'),
          artistName: row.read<String>('artist_name'),
          artistId: row.readNullable<String>('artist_id'),
          artworkPath: row.readNullable<String>('artwork_path') != null
              ? AppPathResolver.resolve(
                  row.readNullable<String>('artwork_path')!,
                )
              : null,
          trackCount: row.read<int>('track_count'),
          year: row.readNullable<int>('album_year'),
          musicBrainzId: row.readNullable<String>('album_music_brainz_id'),
        ),
      );
    }
    hydrated.sort(
      (a, b) => (orderIndex[a.id] ?? uniqueIds.length).compareTo(
        orderIndex[b.id] ?? uniqueIds.length,
      ),
    );
    return hydrated;
  }

  static String? _normalizeMbid(String? raw) {
    final trimmed = raw?.trim();
    return (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
  }

  /// Selects an existing [db.Album] matching [albumTitle], [year], and
  /// [mbid] (MusicBrainz Release ID) without merging distinct years or
  /// conflicting MusicBrainz Release IDs.
  ///
  /// **Purpose**: Shared album identity matcher for both `upsertTrack` and
  /// `batchUpsertTracks`. Keeps partially-tagged releases unified (e.g. a
  /// remote track with `null` MBID merges with a matching-year local track
  /// carrying an MBID), while keeping distinct years or distinct non-empty
  /// MBIDs separate.
  static db.Album? _selectMatchingAlbum({
    required Iterable<db.Album> candidates,
    required String albumTitle,
    required int? year,
    required String? mbid,
    Set<String>? allowedArtistIds,
    Map<String, Set<String>>? albumArtistIdsByAlbumId,
  }) {
    final normalizedTitle = albumTitle.trim().toLowerCase();
    final normalizedMbid = _normalizeMbid(mbid)?.toLowerCase();

    // Priority 1: Exact MusicBrainz Release ID match.
    if (normalizedMbid != null) {
      for (final album in candidates) {
        final candMb = _normalizeMbid(album.musicBrainzId)?.toLowerCase();
        if (candMb != null && candMb == normalizedMbid) {
          return album;
        }
      }
    }

    // Priority 2: Title + Album Artist with compatible year and non-conflicting MBID.
    final compatible = <db.Album>[];
    for (final album in candidates) {
      if (album.title.trim().toLowerCase() != normalizedTitle) continue;

      if (allowedArtistIds != null && allowedArtistIds.isNotEmpty) {
        final matchesPrimary =
            album.artistId != null && allowedArtistIds.contains(album.artistId);
        final linkedArtists = albumArtistIdsByAlbumId?[album.id];
        final matchesJunction =
            linkedArtists != null &&
            linkedArtists.any(allowedArtistIds.contains);
        if (!matchesPrimary && !matchesJunction) continue;
      }

      final candMb = _normalizeMbid(album.musicBrainzId)?.toLowerCase();
      if (normalizedMbid != null &&
          candMb != null &&
          candMb != normalizedMbid) {
        continue;
      }

      if (year != null && album.year != null && album.year != year) {
        continue;
      }

      compatible.add(album);
    }

    if (compatible.isEmpty) return null;

    // 2a: Exact year match (including both null).
    final exactYear = compatible.where((a) => a.year == year).toList();
    if (exactYear.isNotEmpty) {
      if (normalizedMbid == null && exactYear.length > 1) {
        final nullMb = exactYear.where(
          (a) => _normalizeMbid(a.musicBrainzId) == null,
        );
        if (nullMb.isNotEmpty) return nullMb.first;
        // Multiple distinct non-null MBID editions exist for the same year:
        // do not arbitrarily merge an untagged track into one of them.
        return null;
      }
      return exactYear.first;
    }

    // 2b: Incoming has a year and an existing album has null year — backfill it.
    if (year != null) {
      final undated = compatible.where((a) => a.year == null).toList();
      if (undated.isNotEmpty) {
        if (normalizedMbid == null && undated.length > 1) {
          final nullMb = undated.where(
            (a) => _normalizeMbid(a.musicBrainzId) == null,
          );
          if (nullMb.isNotEmpty) return nullMb.first;
          return null;
        }
        return undated.first;
      }
      return null;
    }

    // 2c: Incoming has null year — attach only if unambiguous (single edition).
    if (compatible.length == 1) {
      return compatible.first;
    }
    return null;
  }

  /// Resolves existing artist rows by name or inserts missing ones.
  ///
  /// Inputs: ordered artist [names], optional [preferredPrimaryId] for the first
  /// artist, and optional [primaryMusicBrainzId] for the first artist.
  /// Outputs: unique list of resolved artist IDs preserving input order.
  /// Side effects: inserts missing rows or updates missing/changed MBID in `artists`.
  Future<List<String>> _resolveOrCreateArtistIds(
    List<String> names, {
    String? preferredPrimaryId,
    String? primaryMusicBrainzId,
  }) async {
    final resolvedIds = <String>[];
    for (var i = 0; i < names.length; i++) {
      final name = names[i].trim();
      if (name.isEmpty) continue;

      final existing =
          await (_database.select(_database.artists)
                ..where((a) => a.name.equals(name))
                ..limit(1))
              .getSingleOrNull();

      final String artistId;
      if (existing != null) {
        artistId = existing.id;
        if (i == 0 &&
            primaryMusicBrainzId != null &&
            primaryMusicBrainzId.isNotEmpty &&
            existing.musicBrainzId != primaryMusicBrainzId) {
          await (_database.update(
            _database.artists,
          )..where((a) => a.id.equals(existing.id))).write(
            db.ArtistsCompanion(musicBrainzId: Value(primaryMusicBrainzId)),
          );
        }
      } else {
        // Only reuse preferredPrimaryId when it does not already belong to a
        // different artist row; otherwise inserting fails with a PK collision.
        String? candidateId =
            (i == 0 &&
                preferredPrimaryId != null &&
                preferredPrimaryId.isNotEmpty)
            ? preferredPrimaryId
            : null;
        if (candidateId != null) {
          final existingById =
              await (_database.select(_database.artists)
                    ..where((a) => a.id.equals(candidateId!))
                    ..limit(1))
                  .getSingleOrNull();
          if (existingById != null) {
            candidateId = null;
          }
        }
        artistId = candidateId ?? _uuid.v4();
        await _database
            .into(_database.artists)
            .insert(
              db.ArtistsCompanion.insert(
                id: artistId,
                name: name,
                musicBrainzId: Value(i == 0 ? primaryMusicBrainzId : null),
              ),
            );
      }
      if (!resolvedIds.contains(artistId)) {
        resolvedIds.add(artistId);
      }
    }
    return resolvedIds;
  }

  @override
  Future<Result<Track>> upsertTrack(Track track) async {
    try {
      final savedTrack = await _database.transaction(() async {
        var trackToSave = track;

        // Multi-artist resolution
        // Determine album artist names
        List<String> rawAlbumArtistNames = track.albumArtistNames;
        if (rawAlbumArtistNames.isEmpty) {
          final rawAlbumArtist = track.albumArtist?.trim();
          if (rawAlbumArtist != null && rawAlbumArtist.isNotEmpty) {
            rawAlbumArtistNames = MediaDurationReader.splitArtistList(
              rawAlbumArtist,
            );
          } else if (track.artistNames.isNotEmpty) {
            rawAlbumArtistNames = track.artistNames;
          } else {
            rawAlbumArtistNames = MediaDurationReader.splitArtistList(
              track.artist,
            );
          }
        }
        if (rawAlbumArtistNames.isEmpty) {
          rawAlbumArtistNames = ['Unknown artist'];
        }

        if (rawAlbumArtistNames.length == 1 &&
            (rawAlbumArtistNames.first.toLowerCase() == 'various' ||
                rawAlbumArtistNames.first.toLowerCase() == 'various artists')) {
          rawAlbumArtistNames = ['Various Artists'];
        }

        final effectiveAlbumArtist =
            (track.albumArtist != null && track.albumArtist!.trim().isNotEmpty)
            ? track.albumArtist!.trim()
            : rawAlbumArtistNames.join(' & ');

        List<String> rawTrackArtistNames = track.artistNames;
        if (rawTrackArtistNames.isEmpty) {
          rawTrackArtistNames = MediaDurationReader.splitArtistList(
            track.artist,
          );
        }
        if (rawTrackArtistNames.isEmpty) {
          rawTrackArtistNames = ['Unknown artist'];
        }

        // 1. Resolve or Create Track Artist rows
        final resolvedTrackArtistIds = await _resolveOrCreateArtistIds(
          rawTrackArtistNames,
          preferredPrimaryId: track.artistId,
          primaryMusicBrainzId: track.artistMusicBrainzId,
        );

        final resolvedTrackArtistId = resolvedTrackArtistIds.isNotEmpty
            ? resolvedTrackArtistIds.first
            : null;

        // 2. Resolve or Create Album Artist rows
        final resolvedAlbumArtistIds = await _resolveOrCreateArtistIds(
          rawAlbumArtistNames,
          primaryMusicBrainzId: track.albumArtistMusicBrainzId,
        );

        final resolvedAlbumArtistId = resolvedAlbumArtistIds.isNotEmpty
            ? resolvedAlbumArtistIds.first
            : resolvedTrackArtistId;

        // 3. Resolve or Create Album row (title + artist + release year + MB Release ID)
        String? resolvedAlbumId = track.albumId;
        final albumTitle = track.album.trim();
        if (albumTitle.isNotEmpty) {
          final incomingMbid = _normalizeMbid(track.albumMusicBrainzId);
          final incomingYear = track.year;
          db.Album? matchedAlbum;

          // Priority 1: MusicBrainz Release ID match (case-insensitive)
          if (incomingMbid != null) {
            matchedAlbum =
                await (_database.select(_database.albums)
                      ..where(
                        (a) => a.musicBrainzId.lower().equals(
                          incomingMbid.toLowerCase(),
                        ),
                      )
                      ..limit(1))
                    .getSingleOrNull();
          }

          // Priority 2: Title + Album Artist + compatible year & non-conflicting MBID
          if (matchedAlbum == null && resolvedAlbumArtistId != null) {
            final candidates =
                await (_database.select(_database.albums)..where((a) {
                      final artistCondition = resolvedAlbumArtistIds.isNotEmpty
                          ? (a.artistId.equals(resolvedAlbumArtistId) |
                                a.id.isInQuery(
                                  _database.selectOnly(_database.albumArtists)
                                    ..addColumns([
                                      _database.albumArtists.albumId,
                                    ])
                                    ..where(
                                      _database.albumArtists.artistId.isIn(
                                        resolvedAlbumArtistIds,
                                      ),
                                    ),
                                ))
                          : a.artistId.equals(resolvedAlbumArtistId);
                      return a.title.lower().equals(albumTitle.toLowerCase()) &
                          artistCondition;
                    }))
                    .get();

            matchedAlbum = _selectMatchingAlbum(
              candidates: candidates,
              albumTitle: albumTitle,
              year: incomingYear,
              mbid: incomingMbid,
            );
          }

          if (matchedAlbum != null) {
            resolvedAlbumId = matchedAlbum.id;
            final shouldUpdateMbid =
                incomingMbid != null &&
                _normalizeMbid(matchedAlbum.musicBrainzId) == null;
            final shouldUpdateYear =
                incomingYear != null && matchedAlbum.year == null;
            await (_database.update(
              _database.albums,
            )..where((a) => a.id.equals(matchedAlbum!.id))).write(
              db.AlbumsCompanion(
                displayArtist: Value(effectiveAlbumArtist),
                musicBrainzId: shouldUpdateMbid
                    ? Value(incomingMbid)
                    : const Value.absent(),
                year: shouldUpdateYear
                    ? Value(incomingYear)
                    : const Value.absent(),
              ),
            );
          } else {
            resolvedAlbumId = _uuid.v4();
            await _database
                .into(_database.albums)
                .insert(
                  db.AlbumsCompanion.insert(
                    id: resolvedAlbumId,
                    title: albumTitle,
                    artistId: Value(resolvedAlbumArtistId),
                    displayArtist: Value(effectiveAlbumArtist),
                    musicBrainzId: Value(incomingMbid),
                    year: Value(incomingYear),
                  ),
                );
          }

          // Populate album_artists junction table
          for (var i = 0; i < resolvedAlbumArtistIds.length; i++) {
            await _database
                .into(_database.albumArtists)
                .insert(
                  db.AlbumArtistsCompanion.insert(
                    albumId: resolvedAlbumId,
                    artistId: resolvedAlbumArtistIds[i],
                    position: Value(i),
                  ),
                  mode: InsertMode.insertOrReplace,
                );
          }
        }

        trackToSave = trackToSave.copyWith(
          artistId: resolvedTrackArtistId,
          albumId: resolvedAlbumId,
          albumArtist: effectiveAlbumArtist,
          artistNames: rawTrackArtistNames,
          albumArtistNames: rawAlbumArtistNames,
        );

        await _database
            .into(_database.tracks)
            .insertOnConflictUpdate(
              EntityMappers.trackToCompanion(trackToSave),
            );

        // Populate track_artists junction table
        await (_database.delete(
          _database.trackArtists,
        )..where((ta) => ta.trackId.equals(trackToSave.id))).go();

        for (var i = 0; i < resolvedTrackArtistIds.length; i++) {
          final artId = resolvedTrackArtistIds[i];
          final isAlbArt = resolvedAlbumArtistIds.contains(artId);
          await _database
              .into(_database.trackArtists)
              .insert(
                db.TrackArtistsCompanion.insert(
                  trackId: trackToSave.id,
                  artistId: artId,
                  isAlbumArtist: Value(isAlbArt),
                  position: Value(i),
                ),
                mode: InsertMode.insertOrReplace,
              );
        }

        // Handle Artwork saving in normalized tables
        if (track.artworkPath != null && track.artworkPath!.isNotEmpty) {
          final oldTrackArtwork =
              await (_database.select(_database.trackArtworks)..where(
                    (ta) =>
                        ta.trackId.equals(trackToSave.id) &
                        ta.type.equalsValue(PictureType.coverFront),
                  ))
                  .getSingleOrNull();

          String finalSourcePath = track.artworkPath!;
          final artsDir = await _artsDirectory();
          final sourceFile = File(finalSourcePath);
          if (sourceFile.existsSync() &&
              !p.isWithin(artsDir.path, sourceFile.path)) {
            final ext = p.extension(finalSourcePath);
            final destFileName =
                '${_uuid.v4()}${ext.isNotEmpty ? ext : '.jpg'}';
            final destFile = File(p.join(artsDir.path, destFileName));
            await sourceFile.copy(destFile.path);
            finalSourcePath = destFile.path;
            trackToSave = trackToSave.copyWith(artworkPath: finalSourcePath);
          }

          final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
          final thumbs = await _thumbnailService.generateThumbnails(
            finalSourcePath,
          );

          // Check if an artwork with this sourcePath already exists in DB
          final existingArtwork =
              await (_database.select(_database.artworks)
                    ..where((a) => a.sourcePath.equals(finalSourcePath))
                    ..limit(1))
                  .getSingleOrNull();

          final String artworkId;
          if (existingArtwork != null) {
            artworkId = existingArtwork.id;
            // Update thumbnail paths if they were missing previously
            await _database
                .into(_database.artworks)
                .insertOnConflictUpdate(
                  db.ArtworksCompanion.insert(
                    id: artworkId,
                    sourcePath: finalSourcePath,
                    smallPath: Value(
                      thumbs?.smallPath ?? existingArtwork.smallPath,
                    ),
                    mediumPath: Value(
                      thumbs?.mediumPath ?? existingArtwork.mediumPath,
                    ),
                    largePath: Value(
                      thumbs?.largePath ?? existingArtwork.largePath,
                    ),
                    createdAtMs: existingArtwork.createdAtMs,
                  ),
                );
          } else {
            artworkId = _uuid.v4();
            await _database
                .into(_database.artworks)
                .insertOnConflictUpdate(
                  db.ArtworksCompanion.insert(
                    id: artworkId,
                    sourcePath: finalSourcePath,
                    smallPath: Value(thumbs?.smallPath),
                    mediumPath: Value(thumbs?.mediumPath),
                    largePath: Value(thumbs?.largePath),
                    createdAtMs: nowMs,
                  ),
                );
          }

          await _database
              .into(_database.trackArtworks)
              .insertOnConflictUpdate(
                db.TrackArtworksCompanion.insert(
                  trackId: trackToSave.id,
                  artworkId: artworkId,
                  type: const Value(PictureType.coverFront),
                ),
              );

          if (resolvedAlbumId != null) {
            await _database
                .into(_database.albumArtworks)
                .insertOnConflictUpdate(
                  db.AlbumArtworksCompanion.insert(
                    albumId: resolvedAlbumId,
                    artworkId: artworkId,
                  ),
                );
          }

          final artistsForArt = resolvedAlbumArtistIds.isNotEmpty
              ? resolvedAlbumArtistIds
              : (resolvedTrackArtistId != null
                    ? [resolvedTrackArtistId]
                    : const <String>[]);
          for (final aId in artistsForArt) {
            await _database
                .into(_database.artistArtworks)
                .insert(
                  db.ArtistArtworksCompanion.insert(
                    artistId: aId,
                    artworkId: artworkId,
                    primary: const Value(false),
                  ),
                  mode: InsertMode.insertOrIgnore,
                );
          }

          if (oldTrackArtwork != null &&
              oldTrackArtwork.artworkId != artworkId) {
            await _cleanUpOrphanArtwork(oldTrackArtwork.artworkId);
          }

          try {
            PaintingBinding.instance.imageCache.clear();
            PaintingBinding.instance.imageCache.clearLiveImages();
          } catch (_) {}
          ArtworkPie.clearCache();
          MediaTileMetrics.clearCache();

          trackToSave = trackToSave.copyWith(
            smallArtworkPath: thumbs?.smallPath,
            mediumArtworkPath: thumbs?.mediumPath,
            largeArtworkPath: thumbs?.largePath,
          );

          // Also resolve and register back cover if present
          try {
            final audioFile = File(trackToSave.path);
            if (audioFile.existsSync()) {
              await ArtworkExtractor.resolveBackArtwork(
                audioFile,
                targetDir: artsDir,
                trackId: trackToSave.id,
                frontArtworkPath: trackToSave.artworkPath,
                album: trackToSave.album,
                albumId: trackToSave.albumId ?? resolvedAlbumId,
              );
            }
          } catch (_) {}
        } else if (track.artworkPath == '') {
          final oldTrackArtwork =
              await (_database.select(_database.trackArtworks)..where(
                    (ta) =>
                        ta.trackId.equals(trackToSave.id) &
                        ta.type.equalsValue(PictureType.coverFront),
                  ))
                  .getSingleOrNull();
          if (oldTrackArtwork != null) {
            await (_database.delete(_database.trackArtworks)..where(
                  (ta) =>
                      ta.trackId.equals(trackToSave.id) &
                      ta.type.equalsValue(PictureType.coverFront),
                ))
                .go();

            if (resolvedAlbumId != null) {
              final remainingAlbumTracksWithArt = await (_database.customSelect(
                'SELECT ta.artwork_id FROM track_artworks ta JOIN tracks t ON t.id = ta.track_id WHERE t.album_id = ? AND ta.type = 1 LIMIT 1',
                variables: [Variable.withString(resolvedAlbumId)],
                readsFrom: {_database.trackArtworks, _database.tracks},
              )).get();
              if (remainingAlbumTracksWithArt.isEmpty) {
                await (_database.delete(
                  _database.albumArtworks,
                )..where((aa) => aa.albumId.equals(resolvedAlbumId!))).go();
              } else {
                final nextArtId = remainingAlbumTracksWithArt.first
                    .read<String>('artwork_id');
                await _database
                    .into(_database.albumArtworks)
                    .insertOnConflictUpdate(
                      db.AlbumArtworksCompanion.insert(
                        albumId: resolvedAlbumId,
                        artworkId: nextArtId,
                      ),
                    );
              }
            }

            await _cleanUpOrphanArtwork(oldTrackArtwork.artworkId);
          }

          try {
            PaintingBinding.instance.imageCache.clear();
            PaintingBinding.instance.imageCache.clearLiveImages();
          } catch (_) {}
          ArtworkPie.clearCache();
          MediaTileMetrics.clearCache();

          trackToSave = trackToSave.copyWith(
            artworkPath: '',
            smallArtworkPath: '',
            mediumArtworkPath: '',
            largeArtworkPath: '',
          );
        }

        // Save genres into genres & track_genres tables
        List<String> rawGenres = track.genres;
        if (rawGenres.isEmpty &&
            track.genre != null &&
            track.genre!.trim().isNotEmpty) {
          rawGenres = MediaDurationReader.splitGenreList(track.genre);
        } else if (rawGenres.isNotEmpty) {
          rawGenres = MediaDurationReader.splitGenreList(null, rawGenres);
        }

        if (rawGenres.isNotEmpty) {
          trackToSave = trackToSave.copyWith(genres: rawGenres);
          for (final genreName in rawGenres) {
            final trimmed = genreName.trim();
            if (trimmed.isEmpty) continue;
            final normalizedId = trimmed.toLowerCase();

            await _database.customStatement(
              'INSERT OR IGNORE INTO genres (id, name) VALUES (?, ?)',
              [normalizedId, trimmed],
            );

            await _database.customStatement(
              'INSERT OR IGNORE INTO track_genres (track_id, genre_id, count) VALUES (?, ?, 0)',
              [trackToSave.id, normalizedId],
            );
          }
        }

        return trackToSave;
      });

      await _database.upsertTrackFts(
        trackId: savedTrack.id,
        title: savedTrack.title,
        artistName: savedTrack.artist,
        albumTitle: savedTrack.album,
        artistId: savedTrack.artistId,
        albumId: savedTrack.albumId,
      );

      return Success(savedTrack);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<int>> batchUpsertTracks(
    List<Track> tracks, {
    Map<String, Map<String, String>>? trackTags,
    void Function(int processed, int total)? onProgress,
  }) async {
    if (tracks.isEmpty) return const Success(0);

    try {
      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      const chunkSize = 500;

      // 1. In-memory artist and album resolution
      final allArtistNames = <String>{};
      final trackToAlbumArtistNames = <String, List<String>>{};
      final trackToTrackArtistNames = <String, List<String>>{};
      final trackToEffectiveAlbumArtist = <String, String>{};

      for (final track in tracks) {
        List<String> rawAlbumArtistNames = track.albumArtistNames;
        if (rawAlbumArtistNames.isEmpty) {
          final rawAlbumArtist = track.albumArtist?.trim();
          if (rawAlbumArtist != null && rawAlbumArtist.isNotEmpty) {
            rawAlbumArtistNames = MediaDurationReader.splitArtistList(
              rawAlbumArtist,
            );
          } else if (track.artistNames.isNotEmpty) {
            rawAlbumArtistNames = track.artistNames;
          } else {
            rawAlbumArtistNames = MediaDurationReader.splitArtistList(
              track.artist,
            );
          }
        }
        if (rawAlbumArtistNames.isEmpty) {
          rawAlbumArtistNames = ['Unknown artist'];
        }
        if (rawAlbumArtistNames.length == 1 &&
            (rawAlbumArtistNames.first.toLowerCase() == 'various' ||
                rawAlbumArtistNames.first.toLowerCase() == 'various artists')) {
          rawAlbumArtistNames = ['Various Artists'];
        }
        final effectiveAlbumArtist =
            (track.albumArtist != null && track.albumArtist!.trim().isNotEmpty)
            ? track.albumArtist!.trim()
            : rawAlbumArtistNames.join(' & ');

        List<String> rawTrackArtistNames = track.artistNames;
        if (rawTrackArtistNames.isEmpty) {
          rawTrackArtistNames = MediaDurationReader.splitArtistList(
            track.artist,
          );
        }
        if (rawTrackArtistNames.isEmpty) {
          rawTrackArtistNames = ['Unknown artist'];
        }

        trackToAlbumArtistNames[track.id] = rawAlbumArtistNames;
        trackToTrackArtistNames[track.id] = rawTrackArtistNames;
        trackToEffectiveAlbumArtist[track.id] = effectiveAlbumArtist;

        allArtistNames.addAll(rawAlbumArtistNames);
        allArtistNames.addAll(rawTrackArtistNames);
      }

      // Query existing artists in chunks
      final artistNameToRow = <String, db.Artist>{};
      final artistNameList = allArtistNames.toList();
      for (var i = 0; i < artistNameList.length; i += chunkSize) {
        final chunk = artistNameList.sublist(
          i,
          math.min(i + chunkSize, artistNameList.length),
        );
        final found = await (_database.select(
          _database.artists,
        )..where((a) => a.name.isIn(chunk))).get();
        for (final row in found) {
          artistNameToRow[row.name.toLowerCase()] = row;
        }
      }

      final missingArtists = <db.ArtistsCompanion>[];
      final artistNameToId = <String, String>{};

      for (final name in allArtistNames) {
        final lower = name.toLowerCase();
        final existing = artistNameToRow[lower];
        if (existing != null) {
          artistNameToId[lower] = existing.id;
        } else {
          final newId = _uuid.v4();
          artistNameToId[lower] = newId;
          missingArtists.add(db.ArtistsCompanion.insert(id: newId, name: name));
        }
      }

      if (missingArtists.isNotEmpty) {
        await _database.batch((batch) {
          batch.insertAll(
            _database.artists,
            missingArtists,
            mode: InsertMode.insertOrIgnore,
          );
        });
      }

      // 2. Resolve or Create Albums (respecting title, album artist, year, and MusicBrainz Release ID)
      final trackIdToAlbumId = <String, String>{};
      final albumTitlesLower = <String>{};
      final albumMbidsLower = <String>{};
      final trackResolvedYear = <String, int?>{};
      final trackResolvedMbid = <String, String?>{};

      for (final track in tracks) {
        final albumTitle = track.album.trim();
        if (albumTitle.isNotEmpty) {
          albumTitlesLower.add(albumTitle.toLowerCase());
        }
        final tags = trackTags?[track.id];
        final year =
            track.year ??
            (tags != null ? MediaDurationReader.parseReleaseYear(tags) : null);
        final mbid =
            _normalizeMbid(track.albumMusicBrainzId) ??
            (tags != null
                ? _normalizeMbid(
                    MediaDurationReader.extractAlbumMusicBrainzId(tags),
                  )
                : null);
        trackResolvedYear[track.id] = year;
        trackResolvedMbid[track.id] = mbid;
        if (mbid != null) {
          albumMbidsLower.add(mbid.toLowerCase());
        }
      }

      final existingAlbumsById = <String, db.Album>{};
      final titleList = albumTitlesLower.toList();
      for (var i = 0; i < titleList.length; i += chunkSize) {
        final chunk = titleList.sublist(
          i,
          math.min(i + chunkSize, titleList.length),
        );
        final found = await (_database.select(
          _database.albums,
        )..where((a) => a.title.lower().isIn(chunk))).get();
        for (final alb in found) {
          existingAlbumsById[alb.id] = alb;
        }
      }
      final mbidList = albumMbidsLower.toList();
      for (var i = 0; i < mbidList.length; i += chunkSize) {
        final chunk = mbidList.sublist(
          i,
          math.min(i + chunkSize, mbidList.length),
        );
        final found = await (_database.select(
          _database.albums,
        )..where((a) => a.musicBrainzId.lower().isIn(chunk))).get();
        for (final alb in found) {
          existingAlbumsById[alb.id] = alb;
        }
      }

      final albumArtistIdsByAlbumId = <String, Set<String>>{};
      final existingAlbumIds = existingAlbumsById.keys.toList();
      for (var i = 0; i < existingAlbumIds.length; i += chunkSize) {
        final chunk = existingAlbumIds.sublist(
          i,
          math.min(i + chunkSize, existingAlbumIds.length),
        );
        final links = await (_database.select(
          _database.albumArtists,
        )..where((aa) => aa.albumId.isIn(chunk))).get();
        for (final link in links) {
          (albumArtistIdsByAlbumId[link.albumId] ??= <String>{}).add(
            link.artistId,
          );
        }
      }

      final albumsByTitleLower = <String, List<db.Album>>{};
      final albumByMbidLower = <String, db.Album>{};
      for (final alb in existingAlbumsById.values) {
        (albumsByTitleLower[alb.title.trim().toLowerCase()] ??= []).add(alb);
        final mb = _normalizeMbid(alb.musicBrainzId);
        if (mb != null) {
          albumByMbidLower[mb.toLowerCase()] = alb;
        }
      }

      final missingAlbumsById = <String, db.AlbumsCompanion>{};
      final albumsToUpdateById = <String, db.AlbumsCompanion>{};
      final albumArtistsToInsert = <db.AlbumArtistsCompanion>[];

      for (final track in tracks) {
        final albumTitle = track.album.trim();
        if (albumTitle.isEmpty) continue;

        final albumArtistNames =
            trackToAlbumArtistNames[track.id] ?? ['Unknown artist'];
        final resolvedArtistIdSet = <String>{};
        for (final name in albumArtistNames) {
          final id = artistNameToId[name.toLowerCase()];
          if (id != null) resolvedArtistIdSet.add(id);
        }
        final primaryAlbumArtistId =
            artistNameToId[albumArtistNames.first.toLowerCase()];
        final incomingYear = trackResolvedYear[track.id];
        final incomingMbid = trackResolvedMbid[track.id];
        final titleLower = albumTitle.toLowerCase();

        db.Album? matchedAlbum;
        if (incomingMbid != null) {
          matchedAlbum = albumByMbidLower[incomingMbid.toLowerCase()];
        }
        if (matchedAlbum == null) {
          final titleCandidates =
              albumsByTitleLower[titleLower] ?? const <db.Album>[];
          matchedAlbum = _selectMatchingAlbum(
            candidates: titleCandidates,
            albumTitle: albumTitle,
            year: incomingYear,
            mbid: incomingMbid,
            allowedArtistIds: resolvedArtistIdSet,
            albumArtistIdsByAlbumId: albumArtistIdsByAlbumId,
          );
        }

        if (matchedAlbum != null) {
          trackIdToAlbumId[track.id] = matchedAlbum.id;
          final needsMbid =
              incomingMbid != null &&
              _normalizeMbid(matchedAlbum.musicBrainzId) == null;
          final needsYear = incomingYear != null && matchedAlbum.year == null;
          if (needsMbid || needsYear) {
            final updatedAlbum = matchedAlbum.copyWith(
              musicBrainzId: needsMbid
                  ? Value(incomingMbid)
                  : Value(matchedAlbum.musicBrainzId),
              year: needsYear ? Value(incomingYear) : Value(matchedAlbum.year),
            );
            final titleBucket =
                albumsByTitleLower[matchedAlbum.title.trim().toLowerCase()];
            if (titleBucket != null) {
              final idx = titleBucket.indexWhere(
                (a) => a.id == matchedAlbum!.id,
              );
              if (idx != -1) titleBucket[idx] = updatedAlbum;
            }
            if (needsMbid) {
              albumByMbidLower[incomingMbid.toLowerCase()] = updatedAlbum;
            }
            if (missingAlbumsById.containsKey(matchedAlbum.id)) {
              missingAlbumsById[matchedAlbum.id] = db.AlbumsCompanion.insert(
                id: updatedAlbum.id,
                title: updatedAlbum.title,
                artistId: Value(updatedAlbum.artistId),
                displayArtist: Value(updatedAlbum.displayArtist),
                musicBrainzId: Value(updatedAlbum.musicBrainzId),
                year: Value(updatedAlbum.year),
              );
            } else {
              albumsToUpdateById[matchedAlbum.id] = db.AlbumsCompanion(
                musicBrainzId: needsMbid
                    ? Value(incomingMbid)
                    : const Value.absent(),
                year: needsYear ? Value(incomingYear) : const Value.absent(),
              );
            }
          }
        } else {
          final newAlbumId = _uuid.v4();
          trackIdToAlbumId[track.id] = newAlbumId;
          final effectiveAlbumArtist = trackToEffectiveAlbumArtist[track.id];
          missingAlbumsById[newAlbumId] = db.AlbumsCompanion.insert(
            id: newAlbumId,
            title: albumTitle,
            artistId: Value(primaryAlbumArtistId),
            displayArtist: Value(effectiveAlbumArtist),
            musicBrainzId: Value(incomingMbid),
            year: Value(incomingYear),
          );

          final newAlbumRow = db.Album(
            id: newAlbumId,
            title: albumTitle,
            artistId: primaryAlbumArtistId,
            displayArtist: effectiveAlbumArtist,
            musicBrainzId: incomingMbid,
            year: incomingYear,
            isFavorite: false,
          );
          (albumsByTitleLower[titleLower] ??= []).add(newAlbumRow);
          if (incomingMbid != null) {
            albumByMbidLower[incomingMbid.toLowerCase()] = newAlbumRow;
          }
          albumArtistIdsByAlbumId[newAlbumId] = Set<String>.from(
            resolvedArtistIdSet,
          );

          for (var idx = 0; idx < albumArtistNames.length; idx++) {
            final aId = artistNameToId[albumArtistNames[idx].toLowerCase()];
            if (aId != null) {
              albumArtistsToInsert.add(
                db.AlbumArtistsCompanion.insert(
                  albumId: newAlbumId,
                  artistId: aId,
                  position: Value(idx),
                ),
              );
            }
          }
        }
      }

      if (missingAlbumsById.isNotEmpty || albumArtistsToInsert.isNotEmpty) {
        await _database.batch((batch) {
          if (missingAlbumsById.isNotEmpty) {
            batch.insertAll(
              _database.albums,
              missingAlbumsById.values.toList(),
              mode: InsertMode.insertOrIgnore,
            );
          }
          if (albumArtistsToInsert.isNotEmpty) {
            batch.insertAll(
              _database.albumArtists,
              albumArtistsToInsert,
              mode: InsertMode.insertOrReplace,
            );
          }
        });
      }
      if (albumsToUpdateById.isNotEmpty) {
        await _database.transaction(() async {
          for (final entry in albumsToUpdateById.entries) {
            await (_database.update(
              _database.albums,
            )..where((a) => a.id.equals(entry.key))).write(entry.value);
          }
        });
      }

      // 3. Resolve Genres
      final allGenres = <String>{};
      for (final t in tracks) {
        allGenres.addAll(t.genres);
      }
      if (allGenres.isNotEmpty) {
        final genreCompanions = allGenres.map((g) {
          final norm = g.toLowerCase().trim();
          return db.GenresCompanion.insert(id: norm, name: g.trim());
        }).toList();
        await _database.batch((batch) {
          batch.insertAll(
            _database.genres,
            genreCompanions,
            mode: InsertMode.insertOrIgnore,
          );
        });
      }

      // 4. Batch upsert Tracks, TrackArtists, TrackGenres, Artworks
      // Preload existing valid local cached artworks so re-syncing remote tracks
      // preserves already-downloaded files instead of reverting them to HTTP URLs.
      final existingLocalTrackArtworkId = <String, String>{};
      final existingLocalAlbumArtworkId = <String, String>{};
      final localFileExistsCache = <String, bool>{};
      bool hasExistingLocalFile(String rawPath) {
        final trimmed = rawPath.trim();
        if (trimmed.isEmpty ||
            trimmed.startsWith('http://') ||
            trimmed.startsWith('https://') ||
            trimmed.startsWith('remote://') ||
            trimmed.startsWith('subsonic_art://') ||
            trimmed.startsWith('plex_art://')) {
          return false;
        }
        return localFileExistsCache.putIfAbsent(trimmed, () {
          try {
            final resolved = AppPathResolver.resolve(trimmed);
            final f = File(resolved);
            return f.existsSync() && f.lengthSync() > 0;
          } catch (_) {
            return false;
          }
        });
      }

      try {
        final existingTrackArtRows = await _database
            .customSelect(
              'SELECT ta.track_id, ta.artwork_id, aw.source_path '
              'FROM track_artworks ta '
              'JOIN artworks aw ON aw.id = ta.artwork_id '
              "WHERE ta.type = 3 AND aw.source_path NOT LIKE 'http%' "
              "AND aw.source_path NOT LIKE 'remote://%' "
              "AND aw.source_path NOT LIKE 'subsonic_art://%' "
              "AND aw.source_path NOT LIKE 'plex_art://%'",
            )
            .get();
        for (final row in existingTrackArtRows) {
          final sourcePath = row.read<String>('source_path');
          if (hasExistingLocalFile(sourcePath)) {
            existingLocalTrackArtworkId[row.read<String>('track_id')] = row
                .read<String>('artwork_id');
          }
        }

        final existingAlbumArtRows = await _database
            .customSelect(
              'SELECT aa.album_id, aa.artwork_id, aw.source_path '
              'FROM album_artworks aa '
              'JOIN artworks aw ON aw.id = aa.artwork_id '
              "WHERE aw.source_path NOT LIKE 'http%' "
              "AND aw.source_path NOT LIKE 'remote://%' "
              "AND aw.source_path NOT LIKE 'subsonic_art://%' "
              "AND aw.source_path NOT LIKE 'plex_art://%'",
            )
            .get();
        for (final row in existingAlbumArtRows) {
          final sourcePath = row.read<String>('source_path');
          if (hasExistingLocalFile(sourcePath)) {
            existingLocalAlbumArtworkId[row.read<String>('album_id')] = row
                .read<String>('artwork_id');
          }
        }
      } catch (_) {}

      final tracksToInsert = <db.TracksCompanion>[];
      final trackArtistsToInsert = <db.TrackArtistsCompanion>[];
      final trackGenresToInsert = <db.TrackGenresCompanion>[];
      final artworksToInsert = <db.ArtworksCompanion>[];
      final trackArtworksToInsert = <db.TrackArtworksCompanion>[];
      final albumArtworksToInsert = <db.AlbumArtworksCompanion>[];
      final seenArtworkUrls = <String, String>{};
      final ftsItems =
          <
            ({
              String trackId,
              String title,
              String artistName,
              String albumTitle,
              String? artistId,
              String? albumId,
            })
          >[];

      for (final track in tracks) {
        final albumArtistNames =
            trackToAlbumArtistNames[track.id] ?? ['Unknown artist'];
        final trackArtistNames =
            trackToTrackArtistNames[track.id] ?? ['Unknown artist'];
        final effectiveAlbumArtist = trackToEffectiveAlbumArtist[track.id];

        final primaryTrackArtistId =
            artistNameToId[trackArtistNames.first.toLowerCase()];
        final resolvedAlbumId = trackIdToAlbumId[track.id];

        final updatedTrack = track.copyWith(
          artistId: primaryTrackArtistId,
          albumId: resolvedAlbumId,
          albumArtist: effectiveAlbumArtist,
          year: trackResolvedYear[track.id] ?? track.year,
          albumMusicBrainzId:
              trackResolvedMbid[track.id] ?? track.albumMusicBrainzId,
          artistNames: trackArtistNames,
          albumArtistNames: albumArtistNames,
        );

        tracksToInsert.add(EntityMappers.trackToCompanion(updatedTrack));

        ftsItems.add((
          trackId: updatedTrack.id,
          title: updatedTrack.title,
          artistName: updatedTrack.artist,
          albumTitle: updatedTrack.album,
          artistId: primaryTrackArtistId,
          albumId: resolvedAlbumId,
        ));

        // TrackArtists
        for (var idx = 0; idx < trackArtistNames.length; idx++) {
          final aId = artistNameToId[trackArtistNames[idx].toLowerCase()];
          if (aId != null) {
            final isAlbArt = albumArtistNames.contains(trackArtistNames[idx]);
            trackArtistsToInsert.add(
              db.TrackArtistsCompanion.insert(
                trackId: updatedTrack.id,
                artistId: aId,
                isAlbumArtist: Value(isAlbArt),
                position: Value(idx),
              ),
            );
          }
        }

        // TrackGenres
        for (final g in updatedTrack.genres) {
          final norm = g.toLowerCase().trim();
          if (norm.isNotEmpty) {
            trackGenresToInsert.add(
              db.TrackGenresCompanion.insert(
                trackId: updatedTrack.id,
                genreId: norm,
              ),
            );
          }
        }

        // Network Artwork
        final artPath = updatedTrack.artworkPath;
        if (artPath != null &&
            (artPath.startsWith('http://') ||
                artPath.startsWith('https://') ||
                artPath.startsWith('subsonic_art://') ||
                artPath.startsWith('plex_art://'))) {
          final preservedArtId =
              existingLocalTrackArtworkId[updatedTrack.id] ??
              (resolvedAlbumId != null
                  ? existingLocalAlbumArtworkId[resolvedAlbumId]
                  : null);
          if (preservedArtId != null) {
            if (!existingLocalTrackArtworkId.containsKey(updatedTrack.id)) {
              trackArtworksToInsert.add(
                db.TrackArtworksCompanion.insert(
                  trackId: updatedTrack.id,
                  artworkId: preservedArtId,
                  type: const Value(PictureType.coverFront),
                ),
              );
            }
            if (resolvedAlbumId != null &&
                !existingLocalAlbumArtworkId.containsKey(resolvedAlbumId)) {
              albumArtworksToInsert.add(
                db.AlbumArtworksCompanion.insert(
                  albumId: resolvedAlbumId,
                  artworkId: preservedArtId,
                ),
              );
              existingLocalAlbumArtworkId[resolvedAlbumId] = preservedArtId;
            }
          } else {
            var artId = seenArtworkUrls[artPath];
            if (artId == null) {
              artId = _uuid.v4();
              seenArtworkUrls[artPath] = artId;
              artworksToInsert.add(
                db.ArtworksCompanion.insert(
                  id: artId,
                  sourcePath: artPath,
                  createdAtMs: nowMs,
                ),
              );
            }
            trackArtworksToInsert.add(
              db.TrackArtworksCompanion.insert(
                trackId: updatedTrack.id,
                artworkId: artId,
                type: const Value(PictureType.coverFront),
              ),
            );
            if (resolvedAlbumId != null &&
                !existingLocalAlbumArtworkId.containsKey(resolvedAlbumId)) {
              albumArtworksToInsert.add(
                db.AlbumArtworksCompanion.insert(
                  albumId: resolvedAlbumId,
                  artworkId: artId,
                ),
              );
            }
          }
        }
      }

      // Pre-group junction records by trackId to avoid O(N * M) scans per chunk
      final artistsByTrackId = <String, List<db.TrackArtistsCompanion>>{};
      for (final ta in trackArtistsToInsert) {
        (artistsByTrackId[ta.trackId.value] ??= []).add(ta);
      }
      final genresByTrackId = <String, List<db.TrackGenresCompanion>>{};
      for (final tg in trackGenresToInsert) {
        (genresByTrackId[tg.trackId.value] ??= []).add(tg);
      }

      // Execute track chunk inserts within a single transaction so table watchers
      // (like watchTracks) are notified once at completion instead of per chunk.
      await _database.transaction(() async {
        for (var i = 0; i < tracksToInsert.length; i += chunkSize) {
          final end = math.min(i + chunkSize, tracksToInsert.length);
          final trackChunk = tracksToInsert.sublist(i, end);

          await _database.batch((batch) {
            batch.insertAllOnConflictUpdate(_database.tracks, trackChunk);

            final artistsForChunk = <db.TrackArtistsCompanion>[];
            final genresForChunk = <db.TrackGenresCompanion>[];
            for (final t in trackChunk) {
              final tId = t.id.value;
              final arts = artistsByTrackId[tId];
              if (arts != null) artistsForChunk.addAll(arts);
              final gnrs = genresByTrackId[tId];
              if (gnrs != null) genresForChunk.addAll(gnrs);
            }

            if (artistsForChunk.isNotEmpty) {
              batch.insertAll(
                _database.trackArtists,
                artistsForChunk,
                mode: InsertMode.insertOrReplace,
              );
            }

            if (genresForChunk.isNotEmpty) {
              batch.insertAll(
                _database.trackGenres,
                genresForChunk,
                mode: InsertMode.insertOrReplace,
              );
            }
          });
          onProgress?.call(end, tracksToInsert.length);
        }
      });

      // Insert Artworks
      if (artworksToInsert.isNotEmpty ||
          trackArtworksToInsert.isNotEmpty ||
          albumArtworksToInsert.isNotEmpty) {
        await _database.batch((batch) {
          if (artworksToInsert.isNotEmpty) {
            batch.insertAll(
              _database.artworks,
              artworksToInsert,
              mode: InsertMode.insertOrIgnore,
            );
          }
          if (trackArtworksToInsert.isNotEmpty) {
            batch.insertAll(
              _database.trackArtworks,
              trackArtworksToInsert,
              mode: InsertMode.insertOrReplace,
            );
          }
          if (albumArtworksToInsert.isNotEmpty) {
            batch.insertAll(
              _database.albumArtworks,
              albumArtworksToInsert,
              mode: InsertMode.insertOrReplace,
            );
          }
        });
      }

      // 5. Batch Tags
      if (trackTags != null && trackTags.isNotEmpty) {
        await _trackTagRepository.batchUpsertTags(trackTags);
      }

      // 6. FTS Index
      if (ftsItems.isNotEmpty) {
        await _database.batchUpsertTrackFts(ftsItems);
      }

      try {
        PaintingBinding.instance.imageCache.clear();
        PaintingBinding.instance.imageCache.clearLiveImages();
      } catch (_) {}
      ArtworkPie.clearCache();
      MediaTileMetrics.clearCache();

      return Success(tracks.length);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'batchUpsertTracks failed',
      );
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> saveTrackGenres(
    String trackId,
    List<({String name, int count})> genres,
  ) async {
    try {
      await _database.transaction(() async {
        for (final g in genres) {
          final name = g.name.trim();
          if (name.isEmpty) continue;
          final normalizedId = name.toLowerCase();

          await _database.customStatement(
            'INSERT OR IGNORE INTO genres (id, name) VALUES (?, ?)',
            [normalizedId, name],
          );

          await _database.customStatement(
            '''
            INSERT INTO track_genres (track_id, genre_id, count) 
            VALUES (?, ?, ?)
            ON CONFLICT(track_id, genre_id) DO UPDATE SET count = excluded.count
            ''',
            [trackId, normalizedId, g.count],
          );
        }
      });
      return const Success(null);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> incrementPlayCount(String trackId) async {
    try {
      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      await _database.customStatement(
        'UPDATE tracks SET play_count = play_count + 1, last_played_at_ms = ? WHERE id = ?',
        [nowMs, trackId],
      );
      unawaited(_scrobbleIfSubsonicTrack(trackId));
      return const Success(null);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  Future<(String?, String?)> _resolveServerAndRemotePath(Track track) async {
    String? serverId;
    String? remotePath = track.remotePath;

    final details = track.remoteDetails;
    if (details != null && details.$1.isNotEmpty && details.$2.isNotEmpty) {
      serverId = details.$1;
      remotePath = details.$2;
    } else if (track.path.startsWith('remote://')) {
      final uriStr = track.path.substring('remote://'.length);
      final slashIndex = uriStr.indexOf('/');
      if (slashIndex != -1) {
        serverId = uriStr.substring(0, slashIndex);
        remotePath ??= uriStr.substring(slashIndex + 1);
      }
    }

    if (serverId == null) {
      final job =
          await (_database.select(_database.downloadJobs)..where(
                (j) =>
                    j.localPath.equals(track.path) |
                    (track.remotePath != null
                        ? j.remotePath.equals(track.remotePath!)
                        : const Constant(false)),
              ))
              .getSingleOrNull();

      if (job != null) {
        serverId = job.serverId;
        remotePath ??= job.remotePath;
      }
    }

    if (serverId == null && remotePath != null && remotePath.isNotEmpty) {
      if (remotePath.startsWith('item:')) {
        final plexServers = await (_database.select(
          _database.remoteServers,
        )..where((s) => s.serverType.equals(db.ServerType.plex.index))).get();
        if (plexServers.length == 1) {
          serverId = plexServers.first.id;
        }
      } else {
        final subsonicServers =
            await (_database.select(_database.remoteServers)..where(
                  (s) => s.serverType.equals(db.ServerType.subsonic.index),
                ))
                .get();

        if (subsonicServers.length == 1) {
          serverId = subsonicServers.first.id;
        }
      }
    }

    if (serverId == null) {
      final allServers = await _database.select(_database.remoteServers).get();
      if (allServers.length == 1) {
        serverId = allServers.first.id;
      }
    }

    return (serverId, remotePath);
  }

  String _describeStoredCredential(String? value) {
    if (value == null) return 'null';
    if (value.isEmpty) return 'empty';
    return 'present(len=${value.length})';
  }

  Future<String> _getRemoteServerCredential(
    String serverId, {
    String caller = 'unknown',
  }) async {
    final stopwatch = Stopwatch()..start();
    final lifecycle = CrashlyticsService.currentLifecycleState();
    var password = _credentialCache[serverId] ?? '';
    if (password.isNotEmpty) {
      CrashlyticsService.log(
        '[LibraryCred] _getRemoteServerCredential cache HIT: caller=$caller, '
        'serverId=$serverId, len=${password.length}, lifecycle=$lifecycle',
      );
      return password;
    }

    final credentialKey = 'remote_credential_$serverId';
    final legacyKey = 'sftp_password_$serverId';
    CrashlyticsService.log(
      '[LibraryCred] _getRemoteServerCredential cache MISS: caller=$caller, '
      'serverId=$serverId, primaryKey=$credentialKey, '
      'cacheSize=${_credentialCache.length}, lifecycle=$lifecycle, '
      'crashlyticsReady=${CrashlyticsService.isReady}',
    );

    String primaryState = 'unread';
    String legacyState = 'unread';
    var storageExceptionRecorded = false;

    try {
      final primarySw = Stopwatch()..start();
      final primaryRaw = await _secureStorage.read(key: credentialKey);
      primaryState = _describeStoredCredential(primaryRaw);
      CrashlyticsService.log(
        '[LibraryCred] primary read: caller=$caller, serverId=$serverId, '
        'key=$credentialKey -> $primaryState in ${primarySw.elapsedMilliseconds}ms',
      );
      password = primaryRaw ?? '';

      if (password.isEmpty) {
        final legacySw = Stopwatch()..start();
        final legacyRaw = await _secureStorage.read(key: legacyKey);
        legacyState = _describeStoredCredential(legacyRaw);
        CrashlyticsService.log(
          '[LibraryCred] legacy read: caller=$caller, serverId=$serverId, '
          'key=$legacyKey -> $legacyState in ${legacySw.elapsedMilliseconds}ms',
        );
        password = legacyRaw ?? '';
        if (password.isNotEmpty) {
          CrashlyticsService.log(
            '[LibraryCred] migrating legacy credential to $credentialKey: '
            'caller=$caller, serverId=$serverId, len=${password.length}',
          );
          try {
            await _secureStorage.delete(key: credentialKey);
          } catch (deleteError) {
            CrashlyticsService.log(
              '[LibraryCred] migration pre-delete error (continuing): '
              'serverId=$serverId, '
              'error=${CrashlyticsService.describeError(deleteError)}',
            );
          }
          await _secureStorage.write(key: credentialKey, value: password);
          try {
            await _secureStorage.delete(key: legacyKey);
          } catch (deleteError) {
            CrashlyticsService.log(
              '[LibraryCred] migration legacy-delete error (continuing): '
              'serverId=$serverId, '
              'error=${CrashlyticsService.describeError(deleteError)}',
            );
          }
          CrashlyticsService.log(
            '[LibraryCred] legacy migration complete: serverId=$serverId, '
            'elapsedMs=${stopwatch.elapsedMilliseconds}',
          );
        }
      }
      if (password.isNotEmpty) {
        _credentialCache[serverId] = password;
        CrashlyticsService.setCustomKey('last_cred_outcome', 'library_hit');
        CrashlyticsService.setCustomKey('last_cred_caller', caller);
        CrashlyticsService.setCustomKey('last_cred_server_id', serverId);
      }
    } catch (error, stack) {
      storageExceptionRecorded = true;
      CrashlyticsService.log(
        '[LibraryCred] _getRemoteServerCredential EXCEPTION: caller=$caller, '
        'serverId=$serverId, primaryState=$primaryState, '
        'legacyState=$legacyState, elapsedMs=${stopwatch.elapsedMilliseconds}, '
        'lifecycle=$lifecycle, error=${CrashlyticsService.describeError(error)}',
      );
      CrashlyticsService.setCustomKey(
        'last_cred_outcome',
        'library_storage_exception',
      );
      CrashlyticsService.setCustomKey('last_cred_caller', caller);
      CrashlyticsService.setCustomKey('last_cred_server_id', serverId);
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason:
            'LibraryRepository._getRemoteServerCredential failed for '
            '$serverId (caller=$caller)',
        information: [
          'caller=$caller',
          'serverId=$serverId',
          'primaryKey=$credentialKey',
          'primaryState=$primaryState',
          'legacyState=$legacyState',
          'cacheSize=${_credentialCache.length}',
          'elapsedMs=${stopwatch.elapsedMilliseconds}',
          'lifecycle=$lifecycle',
        ],
      );
    }

    if (password.isEmpty && !storageExceptionRecorded) {
      CrashlyticsService.log(
        '[LibraryCred] _getRemoteServerCredential MISSING: caller=$caller, '
        'serverId=$serverId, primaryState=$primaryState, '
        'legacyState=$legacyState, elapsedMs=${stopwatch.elapsedMilliseconds}, '
        'lifecycle=$lifecycle',
      );
      CrashlyticsService.setCustomKey('last_cred_outcome', 'library_missing');
      CrashlyticsService.setCustomKey('last_cred_caller', caller);
      CrashlyticsService.setCustomKey('last_cred_server_id', serverId);
      CrashlyticsService.recordNonFatal(
        StateError(
          'Remote server credential missing in LibraryRepository for $serverId',
        ),
        StackTrace.current,
        reason:
            'LibraryRepository credential missing for $serverId (caller=$caller)',
        information: [
          'caller=$caller',
          'serverId=$serverId',
          'primaryKey=$credentialKey',
          'primaryState=$primaryState',
          'legacyState=$legacyState',
          'cacheSize=${_credentialCache.length}',
          'elapsedMs=${stopwatch.elapsedMilliseconds}',
          'lifecycle=$lifecycle',
        ],
      );
    }
    return password;
  }

  Future<void> _scrobbleIfSubsonicTrack(String trackId) async {
    try {
      final trackRow = await (_database.select(
        _database.tracks,
      )..where((t) => t.id.equals(trackId))).getSingleOrNull();
      if (trackRow == null) return;

      final track = EntityMappers.trackFromRow(trackRow);
      final (serverId, remotePath) = await _resolveServerAndRemotePath(track);
      if (serverId == null || remotePath == null || remotePath.isEmpty) {
        return;
      }

      final serverRow = await (_database.select(
        _database.remoteServers,
      )..where((s) => s.id.equals(serverId))).getSingleOrNull();
      if (serverRow == null) return;

      final server = EntityMappers.remoteServerFromRow(serverRow);
      if (server.serverType != ServerType.subsonic) return;

      final password = await _getRemoteServerCredential(
        serverId,
        caller: '_scrobbleIfSubsonicTrack(track=$trackId)',
      );
      if (password.isNotEmpty) {
        await const SubsonicService().scrobble(server, password, remotePath);
      } else {
        CrashlyticsService.log(
          '[LibraryCred] _scrobbleIfSubsonicTrack skipped: empty credential '
          'for serverId=$serverId, trackId=$trackId',
        );
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Failed to scrobble track $trackId to Subsonic server',
      );
    }
  }

  @override
  Future<Result<void>> incrementSkipCount(String trackId) async {
    try {
      await _database.customStatement(
        'UPDATE tracks SET skip_count = skip_count + 1 WHERE id = ?',
        [trackId],
      );
      return const Success(null);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> deleteTrack(String id) async {
    return deleteTracks([id]);
  }

  @override
  Future<Result<void>> deleteTracks(List<String> ids) async {
    if (ids.isEmpty) {
      return const Success(null);
    }
    try {
      final idChunks = _chunkList(ids, 300);
      final rows = <db.Track>[];
      for (final chunk in idChunks) {
        final chunkRows = await (_database.select(
          _database.tracks,
        )..where((t) => t.id.isIn(chunk))).get();
        rows.addAll(chunkRows);
      }

      final affectedAlbumIds = <String>{};
      final affectedArtistIds = <String>{};
      final docsDir = await getApplicationDocumentsDirectory();

      // Collect candidate artwork IDs before deleting track associations
      final candidateArtworkIds = <String>{};
      for (final chunk in idChunks) {
        final candidateArtworksQuery =
            _database.select(_database.artworks).join([
              innerJoin(
                _database.trackArtworks,
                _database.trackArtworks.artworkId.equalsExp(
                  _database.artworks.id,
                ),
              ),
            ])..where(_database.trackArtworks.trackId.isIn(chunk));
        final candidateArtRows = await candidateArtworksQuery.get();
        candidateArtworkIds.addAll(
          candidateArtRows.map((r) => r.readTable(_database.artworks).id),
        );
      }

      for (final chunk in idChunks) {
        final trackArtistRows = await (_database.select(
          _database.trackArtists,
        )..where((ta) => ta.trackId.isIn(chunk))).get();
        for (final ta in trackArtistRows) {
          affectedArtistIds.add(ta.artistId);
        }
      }

      final remotePathsToDelete = <String>{};
      final localPathsToDelete = <String>{};
      final lyricsDir = Directory(p.join(docsDir.path, 'lyrics'));

      for (final row in rows) {
        if (row.albumId != null && row.albumId!.isNotEmpty) {
          affectedAlbumIds.add(row.albumId!);
        }
        if (row.artistId != null && row.artistId!.isNotEmpty) {
          affectedArtistIds.add(row.artistId!);
        }

        final isRemote =
            row.source == db.TrackSource.remote ||
            row.path.startsWith('remote://') ||
            row.path.startsWith('http://') ||
            row.path.startsWith('https://');

        // Delete track audio file only if local
        if (!isRemote) {
          _deleteFileAndEvict(row.path);
        }

        // Delete associated lyrics files in lyrics directory
        final trackIdLrc = File(p.join(lyricsDir.path, '${row.id}.lrc'));
        if (trackIdLrc.existsSync()) {
          _deleteFileAndEvict(trackIdLrc.path);
        }
        if (!isRemote) {
          final baseLrc = File(
            p.join(
              lyricsDir.path,
              '${p.basenameWithoutExtension(row.path)}.lrc',
            ),
          );
          if (baseLrc.existsSync()) {
            _deleteFileAndEvict(baseLrc.path);
          }
        }

        if (row.remotePath != null && row.remotePath!.isNotEmpty) {
          remotePathsToDelete.add(row.remotePath!);
        }
        localPathsToDelete.add(row.path);
      }

      // Execute all database mutations atomically in a single transaction
      await _database.transaction(() async {
        // Delete entries in download_jobs in bulk
        if (remotePathsToDelete.isNotEmpty) {
          for (final chunk in _chunkList(remotePathsToDelete.toList(), 300)) {
            await (_database.delete(
              _database.downloadJobs,
            )..where((j) => j.remotePath.isIn(chunk))).go();
          }
        }
        if (localPathsToDelete.isNotEmpty) {
          for (final chunk in _chunkList(localPathsToDelete.toList(), 300)) {
            await (_database.delete(
              _database.downloadJobs,
            )..where((j) => j.localPath.isIn(chunk))).go();
          }
        }

        // Delete entries in playlist_items
        for (final chunk in idChunks) {
          await (_database.delete(
            _database.playlistItems,
          )..where((pi) => pi.trackId.isIn(chunk))).go();
        }

        // Delete track artwork associations for deleted tracks
        for (final chunk in idChunks) {
          await (_database.delete(
            _database.trackArtworks,
          )..where((ta) => ta.trackId.isIn(chunk))).go();
        }

        // Delete track artist junction associations for deleted tracks
        for (final chunk in idChunks) {
          await (_database.delete(
            _database.trackArtists,
          )..where((ta) => ta.trackId.isIn(chunk))).go();
        }

        // Delete track rows from database
        for (final chunk in idChunks) {
          await (_database.delete(
            _database.tracks,
          )..where((t) => t.id.isIn(chunk))).go();
        }

        // Safely clean up orphaned artworks in bulk
        if (candidateArtworkIds.isNotEmpty) {
          for (final artChunk in _chunkList(
            candidateArtworkIds.toList(),
            300,
          )) {
            final activeArtIds = <String>{};

            final taArtRows =
                await (_database.selectOnly(
                        _database.trackArtworks,
                        distinct: true,
                      )
                      ..addColumns([_database.trackArtworks.artworkId])
                      ..where(_database.trackArtworks.artworkId.isIn(artChunk)))
                    .get();
            for (final r in taArtRows) {
              final id = r.read(_database.trackArtworks.artworkId);
              if (id != null) activeArtIds.add(id);
            }

            final aaArtRows =
                await (_database.selectOnly(
                        _database.albumArtworks,
                        distinct: true,
                      )
                      ..addColumns([_database.albumArtworks.artworkId])
                      ..where(_database.albumArtworks.artworkId.isIn(artChunk)))
                    .get();
            for (final r in aaArtRows) {
              final id = r.read(_database.albumArtworks.artworkId);
              if (id != null) activeArtIds.add(id);
            }

            final orphanArtIds = artChunk
                .where((id) => !activeArtIds.contains(id))
                .toList();
            if (orphanArtIds.isNotEmpty) {
              for (final oChunk in _chunkList(orphanArtIds, 300)) {
                final orphanArtRows = await (_database.select(
                  _database.artworks,
                )..where((a) => a.id.isIn(oChunk))).get();
                for (final art in orphanArtRows) {
                  if (art.smallPath != null) {
                    _deleteFileAndEvict(art.smallPath!);
                  }
                  if (art.mediumPath != null) {
                    _deleteFileAndEvict(art.mediumPath!);
                  }
                  if (art.largePath != null) {
                    _deleteFileAndEvict(art.largePath!);
                  }
                }
                await (_database.delete(
                  _database.artworks,
                )..where((a) => a.id.isIn(oChunk))).go();
              }
            }
          }
        }

        // Cleanup orphan albums in bulk
        if (affectedAlbumIds.isNotEmpty) {
          final orphanAlbumIds = <String>[];
          for (final albumChunk in _chunkList(affectedAlbumIds.toList(), 300)) {
            final activeAlbumRows =
                await (_database.selectOnly(_database.tracks, distinct: true)
                      ..addColumns([_database.tracks.albumId])
                      ..where(_database.tracks.albumId.isIn(albumChunk)))
                    .get();
            final activeAlbumIds = activeAlbumRows
                .map((r) => r.read(_database.tracks.albumId))
                .whereType<String>()
                .toSet();

            orphanAlbumIds.addAll(
              albumChunk.where((id) => !activeAlbumIds.contains(id)),
            );
          }

          if (orphanAlbumIds.isNotEmpty) {
            for (final oChunk in _chunkList(orphanAlbumIds, 300)) {
              final albumRows = await (_database.select(
                _database.albums,
              )..where((a) => a.id.isIn(oChunk))).get();
              for (final a in albumRows) {
                if (a.artistId != null && a.artistId!.isNotEmpty) {
                  affectedArtistIds.add(a.artistId!);
                }
              }
              final albumArtistRows = await (_database.select(
                _database.albumArtists,
              )..where((aa) => aa.albumId.isIn(oChunk))).get();
              for (final aa in albumArtistRows) {
                affectedArtistIds.add(aa.artistId);
              }
              await (_database.delete(
                _database.albumArtists,
              )..where((aa) => aa.albumId.isIn(oChunk))).go();
              await (_database.delete(
                _database.albums,
              )..where((a) => a.id.isIn(oChunk))).go();
            }
          }
        }

        // Cleanup orphan artists in bulk
        if (affectedArtistIds.isNotEmpty) {
          final orphanArtistIds = <String>[];
          for (final artistChunk in _chunkList(
            affectedArtistIds.toList(),
            300,
          )) {
            final activeArtistIds = <String>{};

            final tRows =
                await (_database.selectOnly(_database.tracks, distinct: true)
                      ..addColumns([_database.tracks.artistId])
                      ..where(_database.tracks.artistId.isIn(artistChunk)))
                    .get();
            for (final r in tRows) {
              final id = r.read(_database.tracks.artistId);
              if (id != null) activeArtistIds.add(id);
            }

            final alRows =
                await (_database.selectOnly(_database.albums, distinct: true)
                      ..addColumns([_database.albums.artistId])
                      ..where(_database.albums.artistId.isIn(artistChunk)))
                    .get();
            for (final r in alRows) {
              final id = r.read(_database.albums.artistId);
              if (id != null) activeArtistIds.add(id);
            }

            final taRows =
                await (_database.selectOnly(
                        _database.trackArtists,
                        distinct: true,
                      )
                      ..addColumns([_database.trackArtists.artistId])
                      ..where(
                        _database.trackArtists.artistId.isIn(artistChunk),
                      ))
                    .get();
            for (final r in taRows) {
              final id = r.read(_database.trackArtists.artistId);
              if (id != null) activeArtistIds.add(id);
            }

            final aaRows =
                await (_database.selectOnly(
                        _database.albumArtists,
                        distinct: true,
                      )
                      ..addColumns([_database.albumArtists.artistId])
                      ..where(
                        _database.albumArtists.artistId.isIn(artistChunk),
                      ))
                    .get();
            for (final r in aaRows) {
              final id = r.read(_database.albumArtists.artistId);
              if (id != null) activeArtistIds.add(id);
            }

            orphanArtistIds.addAll(
              artistChunk.where((id) => !activeArtistIds.contains(id)),
            );
          }

          if (orphanArtistIds.isNotEmpty) {
            for (final oChunk in _chunkList(orphanArtistIds, 300)) {
              final artistRows = await (_database.select(
                _database.artists,
              )..where((a) => a.id.isIn(oChunk))).get();

              final artistNames = <String>[];
              for (final artist in artistRows) {
                artistNames.add(artist.name);
                final safeName = artist.name.replaceAll(
                  RegExp(r'[^\w\s\-]'),
                  '_',
                );
                final profileFile = p.join(
                  docsDir.path,
                  'artists',
                  '$safeName.jpg',
                );
                final bgFile = p.join(
                  docsDir.path,
                  'artists',
                  '${safeName}_bg.jpg',
                );
                _deleteFileAndEvict(profileFile);
                _deleteFileAndEvict(bgFile);
              }

              await (_database.delete(
                _database.artists,
              )..where((a) => a.id.isIn(oChunk))).go();
              if (artistNames.isNotEmpty) {
                for (final nameChunk in _chunkList(artistNames, 300)) {
                  await (_database.delete(
                    _database.artistMetadata,
                  )..where((m) => m.artistName.isIn(nameChunk))).go();
                }
              }
            }
          }
        }

        await _database.removeTracksFts(ids);
      });

      return const Success(null);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<List<Track>>> offloadTracks(List<String> ids) async {
    try {
      if (ids.isEmpty) return const Success([]);
      String? docsPath;
      try {
        docsPath = (await getApplicationDocumentsDirectory()).path;
      } catch (_) {}

      final offloaded = <Track>[];
      for (final chunk in _chunkList(ids, 300)) {
        final rows = await (_database.select(
          _database.tracks,
        )..where((t) => t.id.isIn(chunk) & t.deleteAtMs.isNull())).get();

        for (final row in rows) {
          final updatedRow = await MediaOffloadService.offloadTrackRow(
            _database,
            row,
            docsPath: docsPath,
          );
          if (updatedRow != null) {
            final hydrated = await _database.getTrackWithDetailsById(
              updatedRow.id,
            );
            if (hydrated != null) {
              offloaded.add(EntityMappers.trackFromView(hydrated));
            } else {
              offloaded.add(EntityMappers.trackFromRow(updatedRow));
            }
          }
        }
      }

      return Success(offloaded);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'offloadTracks failed',
      );
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  void _deleteFileAndEvict(String path) {
    try {
      final file = File(path);
      if (file.existsSync()) {
        file.deleteSync();
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: '_deleteFileAndEvict failed for $path',
      );
    }
    FileImage(File(path)).evict();
  }

  Future<void> _cleanUpOrphanArtwork(String artworkId) async {
    final art = await (_database.select(
      _database.artworks,
    )..where((a) => a.id.equals(artworkId))).getSingleOrNull();
    if (art == null) return;

    final trackRefCount =
        await (_database.selectOnly(_database.trackArtworks)
              ..addColumns([_database.trackArtworks.trackId.count()])
              ..where(_database.trackArtworks.artworkId.equals(artworkId)))
            .map(
              (row) => row.read<int>(_database.trackArtworks.trackId.count()),
            )
            .getSingle();

    final albumRefCount =
        await (_database.selectOnly(_database.albumArtworks)
              ..addColumns([_database.albumArtworks.albumId.count()])
              ..where(_database.albumArtworks.artworkId.equals(artworkId)))
            .map(
              (row) => row.read<int>(_database.albumArtworks.albumId.count()),
            )
            .getSingle();

    final artistRefCount =
        await (_database.selectOnly(_database.artistArtworks)
              ..addColumns([_database.artistArtworks.artistId.count()])
              ..where(_database.artistArtworks.artworkId.equals(artworkId)))
            .map(
              (row) => row.read<int>(_database.artistArtworks.artistId.count()),
            )
            .getSingle();

    final playlistRefCount =
        await (_database.selectOnly(_database.playlistArtworks)
              ..addColumns([_database.playlistArtworks.playlistId.count()])
              ..where(_database.playlistArtworks.artworkId.equals(artworkId)))
            .map(
              (row) =>
                  row.read<int>(_database.playlistArtworks.playlistId.count()),
            )
            .getSingle();

    final totalRefs =
        (trackRefCount ?? 0) +
        (albumRefCount ?? 0) +
        (artistRefCount ?? 0) +
        (playlistRefCount ?? 0);

    if (totalRefs == 0) {
      await (_database.delete(
        _database.artworks,
      )..where((a) => a.id.equals(artworkId))).go();

      Future<void> safeDeleteFile(String? filePath) async {
        if (filePath == null || filePath.isEmpty) return;
        final remaining =
            await (_database.select(_database.artworks)
                  ..where(
                    (a) =>
                        a.sourcePath.equals(filePath) |
                        a.smallPath.equals(filePath) |
                        a.mediumPath.equals(filePath) |
                        a.largePath.equals(filePath),
                  )
                  ..limit(1))
                .get();
        if (remaining.isEmpty) {
          _deleteFileAndEvict(filePath);
        }
      }

      await safeDeleteFile(art.sourcePath);
      await safeDeleteFile(art.smallPath);
      await safeDeleteFile(art.mediumPath);
      await safeDeleteFile(art.largePath);
    }
  }

  @override
  Stream<List<Track>> watchTrashedTracks() {
    _cleanupExpiredTracks();
    return _database
        .selectTracksWithDetailsWhere('t.delete_at_ms IS NOT NULL', const [])
        .watch()
        .asyncMap((rows) async {
          rows.sort((a, b) => (a.deleteAtMs ?? 0).compareTo(b.deleteAtMs ?? 0));
          return _tracksFromDetailsWithGenres(rows);
        });
  }

  @override
  Future<Result<List<Track>>> getTrashedTracks() async {
    try {
      _cleanupExpiredTracks();
      final rows = await _database
          .selectTracksWithDetailsWhere('t.delete_at_ms IS NOT NULL', const [])
          .get();
      rows.sort((a, b) => (a.deleteAtMs ?? 0).compareTo(b.deleteAtMs ?? 0));
      return Success(await _tracksFromDetailsWithGenres(rows));
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> restoreTrack(String id) async {
    return restoreTracks([id]);
  }

  @override
  Future<Result<void>> restoreTracks(List<String> ids) async {
    if (ids.isEmpty) {
      return const Success(null);
    }
    try {
      await _database.transaction(() async {
        for (final chunk in _chunkList(ids, 300)) {
          await (_database.update(_database.tracks)
                ..where((t) => t.id.isIn(chunk)))
              .write(const db.TracksCompanion(deleteAtMs: Value(null)));
        }
      });
      await _selfHealMissingMetadata(trackIds: ids);
      final restoredRows = await _database.getTracksWithDetailsByIds(ids);
      for (final r in restoredRows) {
        await _database.upsertTrackFts(
          trackId: r.id,
          title: r.title,
          artistName: r.artistName ?? '',
          albumTitle: r.albumTitle ?? '',
          artistId: r.artistId,
          albumId: r.albumId,
        );
      }
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> trashTrack(String id) async {
    return trashTracks([id]);
  }

  @override
  Future<Result<void>> trashTracks(List<String> ids) async {
    if (ids.isEmpty) {
      return const Success(null);
    }
    try {
      final deleteAt = DateTime.now()
          .add(const Duration(days: 7))
          .millisecondsSinceEpoch;
      await _database.transaction(() async {
        for (final chunk in _chunkList(ids, 300)) {
          await (_database.update(_database.tracks)
                ..where((t) => t.id.isIn(chunk)))
              .write(db.TracksCompanion(deleteAtMs: Value(deleteAt)));
        }
        await _database.removeTracksFts(ids);
      });
      return const Success(null);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> markTrackPlayed(String id) async {
    try {
      // Use customStatement (like incrementPlayCount) so clearing is_new does
      // not trigger Drift table-wide stream notifications across all library
      // and playlist watchers during track transitions.
      await _database.customStatement(
        'UPDATE tracks SET is_new = 0 WHERE id = ? AND is_new != 0',
        [id],
      );
      return const Success(null);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> markTrackCorrupted(String id) async {
    try {
      await (_database.update(_database.tracks)..where((t) => t.id.equals(id)))
          .write(const db.TracksCompanion(isCorrupted: Value(true)));
      return const Success(null);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @visibleForTesting
  Future<bool> syncRemoteFavoriteForTrack(
    String trackId,
    bool isFavorite, {
    http.Client? client,
  }) async {
    try {
      final trackRow = await (_database.select(
        _database.tracks,
      )..where((t) => t.id.equals(trackId))).getSingleOrNull();
      if (trackRow == null) {
        debugPrint(
          'syncRemoteFavoriteForTrack: Track $trackId not found in database',
        );
        return false;
      }

      final track = EntityMappers.trackFromRow(trackRow);
      final (serverId, remotePath) = await _resolveServerAndRemotePath(track);
      if (serverId == null || remotePath == null || remotePath.isEmpty) {
        debugPrint(
          'syncRemoteFavoriteForTrack: Could not resolve serverId or remotePath for track $trackId '
          '(path: ${track.path}, remotePath: ${track.remotePath})',
        );
        return false;
      }

      final serverRow = await (_database.select(
        _database.remoteServers,
      )..where((s) => s.id.equals(serverId))).getSingleOrNull();
      if (serverRow == null) {
        debugPrint(
          'syncRemoteFavoriteForTrack: Remote server $serverId not found for track $trackId',
        );
        return false;
      }

      final server = EntityMappers.remoteServerFromRow(serverRow);
      final credential = await _getRemoteServerCredential(
        serverId,
        caller: 'syncRemoteFavoriteForTrack(track=$trackId)',
      );
      if (credential.isEmpty &&
          server.username.isNotEmpty &&
          server.serverType != ServerType.sftp) {
        CrashlyticsService.log(
          '[LibraryCred] syncRemoteFavoriteForTrack: Credential empty for '
          'server $serverId (${server.name})',
        );
        return false;
      }

      bool success = false;
      if (server.serverType == ServerType.subsonic) {
        success = isFavorite
            ? await const SubsonicService().star(
                server,
                credential,
                trackId: remotePath,
                client: client,
              )
            : await const SubsonicService().unstar(
                server,
                credential,
                trackId: remotePath,
                client: client,
              );
      } else if (server.serverType == ServerType.plex) {
        success = isFavorite
            ? await const PlexService().star(
                server,
                credential,
                remotePath,
                client: client,
              )
            : await const PlexService().unstar(
                server,
                credential,
                remotePath,
                client: client,
              );
      }
      debugPrint(
        'syncRemoteFavoriteForTrack: ${isFavorite ? "Star" : "Unstar"} track $trackId '
        '(remotePath: $remotePath, server: ${server.name}) result: $success',
      );
      return success;
    } catch (error, stack) {
      debugPrint(
        'syncRemoteFavoriteForTrack error for $trackId: $error\n$stack',
      );
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason:
            'Failed to sync favorite state ($isFavorite) for track $trackId',
      );
      return false;
    }
  }

  @visibleForTesting
  Future<bool> syncRemoteFavoriteForAlbum(
    String albumId,
    bool isFavorite, {
    http.Client? client,
  }) async {
    try {
      final candidateRows = await (_database.select(
        _database.tracks,
      )..where((t) => t.albumId.equals(albumId) & t.deleteAtMs.isNull())).get();
      if (candidateRows.isEmpty) {
        debugPrint(
          'syncRemoteFavoriteForAlbum: No active tracks found for album $albumId in database',
        );
        return false;
      }

      // Prioritize tracks with explicit remote paths/URIs so mixed local/remote
      // albums still resolve their remote server reliably.
      candidateRows.sort((a, b) {
        final aRemote =
            (a.remotePath != null && a.remotePath!.isNotEmpty) ||
            a.path.startsWith('remote://');
        final bRemote =
            (b.remotePath != null && b.remotePath!.isNotEmpty) ||
            b.path.startsWith('remote://');
        if (aRemote == bRemote) return 0;
        return aRemote ? -1 : 1;
      });

      final serverToRemotePath = <String, String>{};
      for (final row in candidateRows) {
        final track = EntityMappers.trackFromRow(row);
        final (serverId, remotePath) = await _resolveServerAndRemotePath(track);
        if (serverId != null &&
            serverId.isNotEmpty &&
            remotePath != null &&
            remotePath.isNotEmpty) {
          serverToRemotePath.putIfAbsent(serverId, () => remotePath);
        }
      }

      if (serverToRemotePath.isEmpty) {
        debugPrint(
          'syncRemoteFavoriteForAlbum: Could not resolve serverId or remotePath for album $albumId',
        );
        return false;
      }

      var anySuccess = false;
      for (final entry in serverToRemotePath.entries) {
        final serverId = entry.key;
        final remotePath = entry.value;

        final serverRow = await (_database.select(
          _database.remoteServers,
        )..where((s) => s.id.equals(serverId))).getSingleOrNull();
        if (serverRow == null) {
          debugPrint(
            'syncRemoteFavoriteForAlbum: Remote server $serverId not found for album $albumId',
          );
          continue;
        }

        final server = EntityMappers.remoteServerFromRow(serverRow);
        final credential = await _getRemoteServerCredential(
          serverId,
          caller: 'syncRemoteFavoriteForAlbum(album=$albumId)',
        );
        if (credential.isEmpty &&
            server.username.isNotEmpty &&
            server.serverType != ServerType.sftp) {
          CrashlyticsService.log(
            '[LibraryCred] syncRemoteFavoriteForAlbum: Credential empty for '
            'server $serverId (${server.name})',
          );
          continue;
        }

        bool success = false;
        if (server.serverType == ServerType.subsonic) {
          final meta = await const SubsonicService().getSongMetadata(
            server,
            credential,
            remotePath,
            client: client,
          );
          final remoteAlbumId = meta?['albumId'] as String?;
          if (remoteAlbumId != null && remoteAlbumId.isNotEmpty) {
            success = isFavorite
                ? await const SubsonicService().star(
                    server,
                    credential,
                    albumId: remoteAlbumId,
                    client: client,
                  )
                : await const SubsonicService().unstar(
                    server,
                    credential,
                    albumId: remoteAlbumId,
                    client: client,
                  );
          }
        } else if (server.serverType == ServerType.plex) {
          final meta = await const PlexService().getSongMetadata(
            server,
            credential,
            remotePath,
            client: client,
          );
          final remoteAlbumId = meta?['albumId'] as String?;
          if (remoteAlbumId != null && remoteAlbumId.isNotEmpty) {
            success = isFavorite
                ? await const PlexService().star(
                    server,
                    credential,
                    remoteAlbumId,
                    client: client,
                  )
                : await const PlexService().unstar(
                    server,
                    credential,
                    remoteAlbumId,
                    client: client,
                  );
          }
        }
        debugPrint(
          'syncRemoteFavoriteForAlbum: ${isFavorite ? "Star" : "Unstar"} album $albumId on ${server.name} result: $success',
        );
        if (success) {
          anySuccess = true;
        }
      }
      return anySuccess;
    } catch (error, stack) {
      debugPrint(
        'syncRemoteFavoriteForAlbum error for $albumId: $error\n$stack',
      );
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason:
            'Failed to sync favorite state ($isFavorite) for album $albumId',
      );
      return false;
    }
  }

  @visibleForTesting
  Future<bool> syncRemoteFavoriteForArtist(
    String artistId,
    bool isFavorite, {
    http.Client? client,
  }) async {
    try {
      final trackRow =
          await (_database.select(_database.tracks)
                ..where((t) => t.artistId.equals(artistId))
                ..limit(1))
              .getSingleOrNull();
      if (trackRow == null) {
        debugPrint(
          'syncRemoteFavoriteForArtist: No tracks found for artist $artistId in database',
        );
        return false;
      }

      final track = EntityMappers.trackFromRow(trackRow);
      final (serverId, remotePath) = await _resolveServerAndRemotePath(track);
      if (serverId == null || remotePath == null || remotePath.isEmpty) {
        debugPrint(
          'syncRemoteFavoriteForArtist: Could not resolve serverId or remotePath for artist $artistId',
        );
        return false;
      }

      final serverRow = await (_database.select(
        _database.remoteServers,
      )..where((s) => s.id.equals(serverId))).getSingleOrNull();
      if (serverRow == null) {
        debugPrint(
          'syncRemoteFavoriteForArtist: Remote server $serverId not found for artist $artistId',
        );
        return false;
      }

      final server = EntityMappers.remoteServerFromRow(serverRow);
      final credential = await _getRemoteServerCredential(
        serverId,
        caller: 'syncRemoteFavoriteForArtist(artist=$artistId)',
      );
      if (credential.isEmpty &&
          server.username.isNotEmpty &&
          server.serverType != ServerType.sftp) {
        CrashlyticsService.log(
          '[LibraryCred] syncRemoteFavoriteForArtist: Credential empty for '
          'server $serverId (${server.name})',
        );
        return false;
      }

      bool success = false;
      if (server.serverType == ServerType.subsonic) {
        final meta = await const SubsonicService().getSongMetadata(
          server,
          credential,
          remotePath,
        );
        final remoteArtistId = meta?['artistId'] as String?;
        if (remoteArtistId != null && remoteArtistId.isNotEmpty) {
          success = isFavorite
              ? await const SubsonicService().star(
                  server,
                  credential,
                  artistId: remoteArtistId,
                  client: client,
                )
              : await const SubsonicService().unstar(
                  server,
                  credential,
                  artistId: remoteArtistId,
                  client: client,
                );
        }
      } else if (server.serverType == ServerType.plex) {
        final meta = await const PlexService().getSongMetadata(
          server,
          credential,
          remotePath,
        );
        final remoteArtistId = meta?['artistId'] as String?;
        if (remoteArtistId != null && remoteArtistId.isNotEmpty) {
          success = isFavorite
              ? await const PlexService().star(
                  server,
                  credential,
                  remoteArtistId,
                  client: client,
                )
              : await const PlexService().unstar(
                  server,
                  credential,
                  remoteArtistId,
                  client: client,
                );
        }
      }
      debugPrint(
        'syncRemoteFavoriteForArtist: ${isFavorite ? "Star" : "Unstar"} artist $artistId on ${server.name} result: $success',
      );
      return success;
    } catch (error, stack) {
      debugPrint(
        'syncRemoteFavoriteForArtist error for $artistId: $error\n$stack',
      );
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason:
            'Failed to sync favorite state ($isFavorite) for artist $artistId',
      );
      return false;
    }
  }

  @override
  Future<Result<bool>> toggleTrackFavorite(String trackId) async {
    try {
      final track = await (_database.select(
        _database.tracks,
      )..where((t) => t.id.equals(trackId))).getSingleOrNull();
      if (track == null) {
        return const ErrorResult(NotFoundFailure('Track not found'));
      }
      final newFavorite = !track.isFavorite;
      await (_database.update(_database.tracks)
            ..where((t) => t.id.equals(trackId)))
          .write(db.TracksCompanion(isFavorite: Value(newFavorite)));
      if (!newFavorite) {
        await (_database.delete(_database.playlistItems)..where(
              (pi) =>
                  pi.playlistId.equals(
                    PlaylistRepository.kFavoritesPlaylistId,
                  ) &
                  pi.trackId.equals(trackId),
            ))
            .go();
      }
      unawaited(syncRemoteFavoriteForTrack(trackId, newFavorite));
      return Success(newFavorite);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<bool>> toggleAlbumFavorite(String albumId) async {
    try {
      final album = await (_database.select(
        _database.albums,
      )..where((a) => a.id.equals(albumId))).getSingleOrNull();
      if (album == null) {
        return const ErrorResult(NotFoundFailure('Album not found'));
      }
      final newFavorite = !album.isFavorite;
      await (_database.update(_database.albums)
            ..where((a) => a.id.equals(albumId)))
          .write(db.AlbumsCompanion(isFavorite: Value(newFavorite)));
      unawaited(syncRemoteFavoriteForAlbum(albumId, newFavorite));
      return Success(newFavorite);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Stream<bool> watchAlbumFavorite(String albumId) {
    return (_database.select(_database.albums)
          ..where((a) => a.id.equals(albumId)))
        .watchSingleOrNull()
        .map((row) => row?.isFavorite ?? false);
  }

  @override
  Future<Result<bool>> toggleArtistFavorite(String artistId) async {
    try {
      final artist = await (_database.select(
        _database.artists,
      )..where((a) => a.id.equals(artistId))).getSingleOrNull();
      if (artist == null) {
        return const ErrorResult(NotFoundFailure('Artist not found'));
      }
      final newFavorite = !artist.isFavorite;
      await (_database.update(_database.artists)
            ..where((a) => a.id.equals(artistId)))
          .write(db.ArtistsCompanion(isFavorite: Value(newFavorite)));
      unawaited(syncRemoteFavoriteForArtist(artistId, newFavorite));
      return Success(newFavorite);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Stream<List<Track>> watchFavoriteTracks() {
    _cleanupExpiredTracks();
    return _database
        .selectTracksWithDetailsWhere(
          't.is_favorite = 1 AND t.delete_at_ms IS NULL',
          const [],
          orderBy: 't.created_at_ms ASC',
        )
        .watch()
        .asyncMap(_populateGenresForTracksDetails);
  }

  Future<List<Track>> _populateGenresForTracksDetails(
    List<db.TracksWithDetailsResult> rows,
  ) async {
    return _tracksFromDetailsWithGenres(rows);
  }

  @override
  Future<Result<List<Track>>> getFavoriteTracks() async {
    try {
      _cleanupExpiredTracks();
      final rows = await _database
          .selectTracksWithDetailsWhere(
            't.is_favorite = 1 AND t.delete_at_ms IS NULL',
            const [],
            orderBy: 't.created_at_ms ASC',
          )
          .get();
      return Success(await _tracksFromDetailsWithGenres(rows));
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack);
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Stream<List<TrackOverview>> watchFavoriteTrackOverviews() {
    _cleanupExpiredTracks();
    return _database
        .selectTracksWithDetailsWhere(
          't.is_favorite = 1 AND t.delete_at_ms IS NULL',
          const [],
          orderBy: 't.created_at_ms ASC',
        )
        .watch()
        .asyncMap(_populateGenresForOverviewsDetails);
  }

  Future<List<TrackOverview>> _populateGenresForOverviewsDetails(
    List<db.TracksWithDetailsResult> rows,
  ) async {
    return _overviewsFromDetailsWithGenres(rows);
  }

  Future<void> _cleanupExpiredTracks({bool force = false}) async {
    final now = DateTime.now();
    if (_isCleaningUp) return;
    if (!force &&
        _lastCleanupTime != null &&
        now.difference(_lastCleanupTime!) < const Duration(minutes: 30)) {
      return;
    }
    _isCleaningUp = true;
    _lastCleanupTime = now;
    try {
      final nowMs = now.millisecondsSinceEpoch;
      final expired =
          await (_database.select(_database.tracks)..where(
                (t) =>
                    t.deleteAtMs.isNotNull() &
                    t.deleteAtMs.isSmallerThanValue(nowMs),
              ))
              .get();
      for (final row in expired) {
        final isRemote =
            row.source == db.TrackSource.remote ||
            row.path.startsWith('remote://') ||
            row.path.startsWith('http://') ||
            row.path.startsWith('https://');
        if (!isRemote) {
          final file = File(row.path);
          if (file.existsSync()) {
            try {
              await file.delete();
            } catch (error, stack) {
              CrashlyticsService.recordNonFatal(
                error,
                stack,
                reason: 'Expired track file deletion failed for ${row.path}',
              );
            }
          }
        }
        await (_database.delete(
          _database.tracks,
        )..where((t) => t.id.equals(row.id))).go();
      }

      final docs = await getApplicationDocumentsDirectory();
      AppPathResolver.setDocsPath(docs.path);

      final artworkRows = await _database.select(_database.artworks).get();
      final artworkUpdates = <({String id, db.ArtworksCompanion companion})>[];
      for (final art in artworkRows) {
        final resSource = AppPathResolver.resolve(
          art.sourcePath,
          docsPath: docs.path,
        );
        final resSmall = art.smallPath != null
            ? AppPathResolver.resolve(art.smallPath!, docsPath: docs.path)
            : null;
        final resMedium = art.mediumPath != null
            ? AppPathResolver.resolve(art.mediumPath!, docsPath: docs.path)
            : null;
        final resLarge = art.largePath != null
            ? AppPathResolver.resolve(art.largePath!, docsPath: docs.path)
            : null;

        if (resSource != art.sourcePath ||
            resSmall != art.smallPath ||
            resMedium != art.mediumPath ||
            resLarge != art.largePath) {
          artworkUpdates.add((
            id: art.id,
            companion: db.ArtworksCompanion(
              sourcePath: Value(resSource),
              smallPath: Value(resSmall),
              mediumPath: Value(resMedium),
              largePath: Value(resLarge),
            ),
          ));
        }
      }

      if (artworkUpdates.isNotEmpty) {
        await _database.batch((batch) {
          for (final update in artworkUpdates) {
            batch.update(
              _database.artworks,
              update.companion,
              where: (a) => a.id.equals(update.id),
            );
          }
        });
      }

      // Load completed download jobs once into memory instead of issuing one
      // LIKE query per remote track (which becomes O(N) SQLite round-trips on
      // large remote libraries).
      final completedJobs =
          await (_database.select(_database.downloadJobs)
                ..where((j) => j.status.equalsValue(DownloadStatus.completed))
                ..orderBy([(j) => OrderingTerm.desc(j.updatedAtMs)]))
              .get();

      final completedByPath = <String, db.DownloadJob>{};
      final completedByCleanId = <String, db.DownloadJob>{};
      for (final job in completedJobs) {
        if (job.localPath.isEmpty) continue;
        completedByPath.putIfAbsent(job.remotePath, () => job);
        if (job.remotePath.startsWith('id:')) {
          var cleanJobId = job.remotePath.substring(3);
          final dotIdx = cleanJobId.lastIndexOf('.');
          if (dotIdx != -1) cleanJobId = cleanJobId.substring(0, dotIdx);
          if (cleanJobId.isNotEmpty) {
            completedByCleanId.putIfAbsent(cleanJobId, () => job);
          }
        }
      }

      // When there are no completed download jobs to self-heal, skip loading
      // remote track rows entirely.
      final tracksQuery = _database.select(_database.tracks)
        ..where((t) {
          final active = t.deleteAtMs.isNull();
          if (completedByPath.isNotEmpty) {
            return active;
          }
          return active &
              t.source.equalsValue(db.TrackSource.remote).not() &
              t.path.like('remote://%').not() &
              t.path.like('http://%').not() &
              t.path.like('https://%').not();
        })
        ..orderBy([(t) => OrderingTerm.asc(t.createdAtMs)]);
      final rows = await tracksQuery.get();

      for (final track in rows) {
        final isRemote =
            track.source == db.TrackSource.remote ||
            track.path.startsWith('remote://') ||
            track.path.startsWith('http://') ||
            track.path.startsWith('https://');

        if (isRemote) {
          // Self-heal: If this remote placeholder has a completed download on disk,
          // upgrade it to a local track so restart/library access reflects local offline state.
          final rPath = track.remotePath;
          if (rPath != null && rPath.isNotEmpty && completedByPath.isNotEmpty) {
            String cleanId = rPath;
            if (cleanId.startsWith('id:')) cleanId = cleanId.substring(3);
            final dotIdx = cleanId.lastIndexOf('.');
            if (dotIdx != -1) cleanId = cleanId.substring(0, dotIdx);

            final job = completedByPath[rPath] ?? completedByCleanId[cleanId];

            if (job != null &&
                job.localPath.isNotEmpty &&
                File(job.localPath).existsSync()) {
              final ext = p
                  .extension(job.localPath)
                  .replaceFirst('.', '')
                  .toLowerCase();
              await (_database.update(
                _database.tracks,
              )..where((t) => t.id.equals(track.id))).write(
                db.TracksCompanion(
                  path: Value(job.localPath),
                  source: const Value(db.TrackSource.local),
                  format: ext.isNotEmpty ? Value(ext) : const Value.absent(),
                ),
              );
            }
          }
          continue;
        }

        final resolvedPath = AppPathResolver.resolve(
          track.path,
          docsPath: docs.path,
        );

        if (resolvedPath != track.path && File(resolvedPath).existsSync()) {
          await (_database.update(_database.tracks)
                ..where((t) => t.id.equals(track.id)))
              .write(db.TracksCompanion(path: Value(resolvedPath)));
        }

        final activePath =
            resolvedPath != track.path && File(resolvedPath).existsSync()
            ? resolvedPath
            : track.path;

        if (!File(activePath).existsSync()) {
          await (_database.delete(
            _database.tracks,
          )..where((t) => t.id.equals(track.id))).go();
          continue;
        }
      }

      await _selfHealMissingMetadata();

      // Remove orphaned albums with no tracks
      await _database.customStatement('''
        DELETE FROM albums 
        WHERE id NOT IN (
          SELECT DISTINCT album_id FROM tracks WHERE album_id IS NOT NULL
        )
      ''');

      // Remove orphaned junction entries
      await _database.customStatement('''
        DELETE FROM album_artists
        WHERE album_id NOT IN (SELECT id FROM albums)
      ''');
      await _database.customStatement('''
        DELETE FROM track_artists
        WHERE track_id NOT IN (SELECT id FROM tracks)
      ''');

      // Remove orphaned artists with no tracks, no associated albums, and no junction entries
      await _database.customStatement('''
        DELETE FROM artists 
        WHERE id NOT IN (
          SELECT DISTINCT artist_id FROM tracks WHERE artist_id IS NOT NULL
        )
        AND id NOT IN (
          SELECT DISTINCT artist_id FROM albums WHERE artist_id IS NOT NULL
        )
        AND id NOT IN (
          SELECT DISTINCT artist_id FROM album_artists
        )
        AND id NOT IN (
          SELECT DISTINCT artist_id FROM track_artists
        )
      ''');
    } catch (_) {
    } finally {
      _isCleaningUp = false;
    }
  }

  /// Self-heals tracks that are missing artist or album records,
  /// or missing track_artists/album_artists junction entries.
  Future<void> _selfHealMissingMetadata({List<String>? trackIds}) async {
    try {
      // 1. Re-link missing junction records where artist/album already exists
      await _database.customStatement('''
        INSERT OR IGNORE INTO track_artists (track_id, artist_id)
        SELECT t.id, t.artist_id
        FROM tracks t
        WHERE t.artist_id IS NOT NULL
          AND t.artist_id IN (SELECT id FROM artists)
          AND t.id NOT IN (SELECT track_id FROM track_artists);
      ''');

      await _database.customStatement('''
        INSERT OR IGNORE INTO album_artists (album_id, artist_id, position)
        SELECT DISTINCT al.id, al.artist_id, 0
        FROM albums al
        WHERE al.artist_id IS NOT NULL
          AND al.artist_id IN (SELECT id FROM artists)
          AND al.id NOT IN (SELECT album_id FROM album_artists);
      ''');

      // 2. Identify tracks that are missing either artist or album records
      final String whereClause;
      final List<Variable> variables;
      if (trackIds != null && trackIds.isNotEmpty) {
        final placeholders = List.filled(trackIds.length, '?').join(',');
        whereClause =
            '''
          t.id IN ($placeholders) AND (
            t.artist_id IS NULL 
            OR t.artist_id NOT IN (SELECT id FROM artists)
            OR t.album_id IS NULL 
            OR t.album_id NOT IN (SELECT id FROM albums)
          )
        ''';
        variables = trackIds.map(Variable.withString).toList();
      } else {
        whereClause = '''
          t.artist_id IS NULL 
          OR t.artist_id NOT IN (SELECT id FROM artists)
          OR t.album_id IS NULL 
          OR t.album_id NOT IN (SELECT id FROM albums)
        ''';
        variables = const [];
      }

      final orphanTracks = await _database.customSelect('''
        SELECT t.id, t.path, t.title, t.artist_id, t.album_id, t.display_artist, t.source, t.remote_path
        FROM tracks t
        WHERE $whereClause
        ''', variables: variables).get();

      if (orphanTracks.isEmpty) return;

      for (final row in orphanTracks) {
        final trackId = row.read<String>('id');
        final trackPath = row.read<String>('path');
        final trackTitle = row.read<String>('title');
        final existingArtistId = row.readNullable<String>('artist_id');
        final existingAlbumId = row.readNullable<String>('album_id');
        final displayArtist = row.readNullable<String>('display_artist');
        final sourceInt = row.read<int>('source');

        // Resolve artist name
        final artistTagRow = await _database
            .customSelect(
              '''
          SELECT value FROM track_tags 
          WHERE track_id = ? AND UPPER(tag_type_id) IN ('ARTIST', 'PERFORMER', 'ALBUMARTIST')
          ORDER BY CASE UPPER(tag_type_id) WHEN 'ARTIST' THEN 1 WHEN 'PERFORMER' THEN 2 ELSE 3 END
          LIMIT 1
          ''',
              variables: [Variable.withString(trackId)],
            )
            .getSingleOrNull();

        var artistName = artistTagRow?.readNullable<String>('value')?.trim();
        if (artistName == null || artistName.isEmpty) {
          if (displayArtist != null && displayArtist.trim().isNotEmpty) {
            artistName = displayArtist.trim();
          }
        }

        // Resolve album title
        final albumTagRow = await _database
            .customSelect(
              '''
          SELECT value FROM track_tags 
          WHERE track_id = ? AND UPPER(tag_type_id) IN ('ALBUM')
          LIMIT 1
          ''',
              variables: [Variable.withString(trackId)],
            )
            .getSingleOrNull();

        var albumTitle = albumTagRow?.readNullable<String>('value')?.trim();

        // Resolve album artist
        final albumArtistTagRow = await _database
            .customSelect(
              '''
          SELECT value FROM track_tags 
          WHERE track_id = ? AND UPPER(tag_type_id) IN ('ALBUMARTIST', 'ALBUM_ARTIST')
          LIMIT 1
          ''',
              variables: [Variable.withString(trackId)],
            )
            .getSingleOrNull();

        var albumArtist = albumArtistTagRow
            ?.readNullable<String>('value')
            ?.trim();

        // If local file exists and info is still missing, probe tags from disk
        if ((artistName == null ||
                artistName.isEmpty ||
                albumTitle == null ||
                albumTitle.isEmpty) &&
            sourceInt == db.TrackSource.local.index &&
            File(trackPath).existsSync()) {
          try {
            final meta = await _durationReader.read(trackPath);
            if (artistName == null || artistName.isEmpty) {
              artistName = meta.artist?.trim() ?? meta.albumArtist?.trim();
            }
            if (albumTitle == null || albumTitle.isEmpty) {
              albumTitle = meta.album?.trim();
            }
            if (albumArtist == null || albumArtist.isEmpty) {
              albumArtist = meta.albumArtist?.trim();
            }
          } catch (_) {}
        }

        artistName ??= 'Unknown Artist';
        albumTitle ??= 'Unknown Album';
        albumArtist ??= artistName;

        // Resolve or create artist row
        String resolvedArtistId;
        final existingArtistByName =
            await (_database.select(_database.artists)
                  ..where((a) => a.name.equals(artistName!))
                  ..limit(1))
                .getSingleOrNull();

        if (existingArtistByName != null) {
          resolvedArtistId = existingArtistByName.id;
        } else {
          final canReuseId =
              existingArtistId != null &&
              existingArtistId.isNotEmpty &&
              (await (_database.select(_database.artists)
                        ..where((a) => a.id.equals(existingArtistId))
                        ..limit(1))
                      .getSingleOrNull()) ==
                  null;

          resolvedArtistId = canReuseId ? existingArtistId : _uuid.v4();
          await _database
              .into(_database.artists)
              .insert(
                db.ArtistsCompanion.insert(
                  id: resolvedArtistId,
                  name: artistName,
                ),
              );
        }

        // Resolve or create album row
        String resolvedAlbumId;
        final existingAlbum =
            await (_database.select(_database.albums)
                  ..where(
                    (a) =>
                        a.title.lower().equals(albumTitle!.toLowerCase()) &
                        a.artistId.equals(resolvedArtistId),
                  )
                  ..limit(1))
                .getSingleOrNull();

        if (existingAlbum != null) {
          resolvedAlbumId = existingAlbum.id;
        } else {
          final canReuseAlbumId =
              existingAlbumId != null &&
              existingAlbumId.isNotEmpty &&
              (await (_database.select(_database.albums)
                        ..where((a) => a.id.equals(existingAlbumId))
                        ..limit(1))
                      .getSingleOrNull()) ==
                  null;

          resolvedAlbumId = canReuseAlbumId ? existingAlbumId : _uuid.v4();
          await _database
              .into(_database.albums)
              .insert(
                db.AlbumsCompanion.insert(
                  id: resolvedAlbumId,
                  title: albumTitle,
                  artistId: Value(resolvedArtistId),
                  displayArtist: Value(albumArtist),
                ),
              );
        }

        // Update track
        await (_database.update(
          _database.tracks,
        )..where((t) => t.id.equals(trackId))).write(
          db.TracksCompanion(
            artistId: Value(resolvedArtistId),
            albumId: Value(resolvedAlbumId),
            displayArtist: (displayArtist == null || displayArtist.isEmpty)
                ? Value(artistName)
                : const Value.absent(),
          ),
        );

        // Update junction tables
        await _database
            .into(_database.trackArtists)
            .insert(
              db.TrackArtistsCompanion.insert(
                trackId: trackId,
                artistId: resolvedArtistId,
              ),
              mode: InsertMode.insertOrIgnore,
            );

        await _database
            .into(_database.albumArtists)
            .insert(
              db.AlbumArtistsCompanion.insert(
                albumId: resolvedAlbumId,
                artistId: resolvedArtistId,
                position: const Value(0),
              ),
              mode: InsertMode.insertOrIgnore,
            );

        // Reconnect artwork associations if present
        final trackArt = await _database
            .customSelect(
              '''
          SELECT artwork_id FROM track_artworks
          WHERE track_id = ? AND type = 3
          LIMIT 1
          ''',
              variables: [Variable.withString(trackId)],
            )
            .getSingleOrNull();

        if (trackArt != null) {
          final artId = trackArt.read<String>('artwork_id');
          await _database
              .into(_database.albumArtworks)
              .insert(
                db.AlbumArtworksCompanion.insert(
                  albumId: resolvedAlbumId,
                  artworkId: artId,
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }

        // Update FTS
        await _database.upsertTrackFts(
          trackId: trackId,
          title: trackTitle,
          artistName: artistName,
          albumTitle: albumTitle,
          artistId: resolvedArtistId,
          albumId: resolvedAlbumId,
        );
      }
    } catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: '_selfHealMissingMetadata failed',
      );
    }
  }

  @override
  Future<Result<List<Track>>> importPaths(
    List<String> paths, {
    void Function(int current, int total)? onProgress,
  }) async {
    try {
      final libraryDir = await _libraryDirectory();
      final validPaths = paths
          .where((path) => MediaFormats.isSupported(p.extension(path)))
          .toList();

      if (validPaths.isEmpty) {
        onProgress?.call(0, 0);
        return const Success([]);
      }

      onProgress?.call(0, validPaths.length);

      var maxConcurrent = 2;
      try {
        final settings = await (_database.select(
          _database.playerSettings,
        )..where((s) => s.id.equals('default'))).getSingleOrNull();
        if (settings != null && settings.maxConcurrentDownloads > 0) {
          maxConcurrent = settings.maxConcurrentDownloads;
        }
      } catch (_) {}

      final imported = <Track>[];
      for (var i = 0; i < validPaths.length; i += maxConcurrent) {
        final end = (i + maxConcurrent < validPaths.length)
            ? i + maxConcurrent
            : validPaths.length;
        final chunk = validPaths.sublist(i, end);

        final chunkResults = await Future.wait(
          chunk.map((path) => _importFile(File(path), libraryDir)),
        );
        imported.addAll(chunkResults);
        onProgress?.call(imported.length, validPaths.length);
      }

      if (imported.isNotEmpty) {
        await _maybeAutoRegenerateMoodPlaylists();
      }

      return Success(imported);
    } on Object catch (error) {
      return ErrorResult(FileFailure(error.toString()));
    }
  }

  Future<void> _maybeAutoRegenerateMoodPlaylists() async {
    try {
      if (getIt.isRegistered<MoodBackgroundService>()) {
        getIt<MoodBackgroundService>().trigger();
      }
      final settings = await (_database.select(
        _database.playerSettings,
      )..where((s) => s.id.equals('default'))).getSingleOrNull();
      if (settings == null || !settings.autoRegenerateMoodPlaylists) {
        return;
      }
      await _moodPlaylistService.regenerateAll();
    } catch (_) {}
  }

  @override
  Future<Result<List<Track>>> scanDirectory(
    String directoryPath, {
    void Function(int current, int total)? onProgress,
  }) async {
    try {
      if (directoryPath.startsWith('content://')) {
        return const ErrorResult(
          FileFailure(
            'Google Drive and cloud folders cannot be scanned directly. Please download the folder to your device storage (e.g. Downloads or Music folder) first.',
          ),
        );
      }
      final directory = Directory(directoryPath);
      if (!directory.existsSync()) {
        return ErrorResult(
          FileFailure(
            'Folder not found on device storage. If using Google Drive, please make files available offline or download them to your device first.',
          ),
        );
      }
      final paths = <String>[];
      await for (final entity in directory.list(recursive: true)) {
        if (entity is File &&
            MediaFormats.isSupported(p.extension(entity.path))) {
          paths.add(entity.path);
        }
      }
      return await importPaths(paths, onProgress: onProgress);
    } on Object catch (error) {
      return ErrorResult(FileFailure(error.toString()));
    }
  }

  Future<Directory> _libraryDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    final directory = Directory(p.join(docs.path, 'library'));
    if (!directory.existsSync()) {
      await directory.create(recursive: true);
    }
    await _migrateStorageDirectories();
    return directory;
  }

  Future<Directory> _artsDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    final directory = Directory(p.join(docs.path, 'arts'));
    if (!directory.existsSync()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  Future<void> _migrateStorageDirectories() async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final libraryDir = Directory(p.join(docs.path, 'library'));
      final artsDir = Directory(p.join(docs.path, 'arts'));
      final lyricsDir = Directory(p.join(docs.path, 'lyrics'));

      if (!artsDir.existsSync()) {
        await artsDir.create(recursive: true);
      }
      if (!lyricsDir.existsSync()) {
        await lyricsDir.create(recursive: true);
      }

      if (!libraryDir.existsSync()) return;

      const imageExts = {'.jpg', '.jpeg', '.png', '.webp', '.bmp', '.gif'};

      final entities = libraryDir.listSync();
      for (final entity in entities) {
        if (entity is File) {
          final ext = p.extension(entity.path).toLowerCase();
          final filename = p.basename(entity.path);

          if (imageExts.contains(ext)) {
            final destPath = p.join(artsDir.path, filename);
            final destFile = File(destPath);
            if (!destFile.existsSync()) {
              await entity.copy(destPath);
            }
            await entity.delete();
          } else if (ext == '.lrc') {
            final destPath = p.join(lyricsDir.path, filename);
            final destFile = File(destPath);
            if (!destFile.existsSync()) {
              await entity.copy(destPath);
            }
            await entity.delete();
          }
        }
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: '_migrateStorageDirectories failed',
      );
    }
  }

  Future<Track> _importFile(File source, Directory libraryDir) async {
    if (!source.existsSync() || source.lengthSync() == 0) {
      throw Exception('Source file missing or empty: ${source.path}');
    }

    final extension = p
        .extension(source.path)
        .replaceFirst('.', '')
        .toLowerCase();

    final result = await _durationReader.read(source.path);
    final title = result.title?.trim().isNotEmpty == true
        ? result.title!.trim()
        : p.basenameWithoutExtension(source.path);
    final folderMeta = _inferFolderMetadata(source.path);
    final artist = result.artist?.trim().isNotEmpty == true
        ? result.artist!.trim()
        : folderMeta.artist;
    final album = result.album?.trim().isNotEmpty == true
        ? result.album!.trim()
        : folderMeta.album;
    final durationMs = result.duration.inMilliseconds;

    final audioChecksum = await AudioChecksumCalculator.computeChecksum(
      source.path,
    );

    // Targeted dedupe lookups — avoid loading the full library join.
    db.TracksWithDetailsResult? existingMatch;

    if (audioChecksum != null) {
      final byChecksum = await _database.selectTracksWithDetailsWhere(
        't.delete_at_ms IS NULL AND t.checksum = ?',
        [Variable.withString(audioChecksum)],
      ).get();
      if (byChecksum.isNotEmpty) {
        existingMatch = byChecksum.first;
      }
    }

    if (existingMatch == null) {
      final byPath = await _database.selectTracksWithDetailsWhere(
        't.delete_at_ms IS NULL AND t.path = ?',
        [Variable.withString(source.path)],
      ).get();
      if (byPath.isNotEmpty) {
        existingMatch = byPath.first;
      }
    }

    if (existingMatch == null) {
      final matchingJobs =
          await (_database.select(_database.downloadJobs)
                ..where((j) => j.localPath.equals(source.path))
                ..orderBy([(j) => OrderingTerm.desc(j.updatedAtMs)]))
              .get();
      for (final job in matchingJobs) {
        final remoteUri = 'remote://${job.serverId}/${job.remotePath}';
        final canonicalKey = db.AppDatabase.canonicalRemotePathKey(
          job.remotePath,
        );
        final hasTypedRemoteKey =
            canonicalKey.startsWith('id:') || canonicalKey.startsWith('item:');
        final remotePrefix = 'remote://${job.serverId}/';

        final byRemote = await _database
            .selectTracksWithDetailsWhere(
              hasTypedRemoteKey
                  ? '''
          t.delete_at_ms IS NULL AND (
            t.path = ?
            OR t.remote_path = ?
            OR ((t.remote_path LIKE ? OR t.remote_path = ?) AND (t.path LIKE ? OR t.source IN (${db.TrackSource.sftp.index}, ${db.TrackSource.remote.index})))
            OR (t.path LIKE ?)
          )
          '''
                  : '''
          t.delete_at_ms IS NULL AND (
            t.path = ?
            OR t.remote_path = ?
          )
          ''',
              hasTypedRemoteKey
                  ? [
                      Variable.withString(remoteUri),
                      Variable.withString(job.remotePath),
                      Variable.withString('$canonicalKey.%'),
                      Variable.withString(canonicalKey),
                      Variable.withString('$remotePrefix%'),
                      Variable.withString('$remotePrefix%$canonicalKey%'),
                    ]
                  : [
                      Variable.withString(remoteUri),
                      Variable.withString(job.remotePath),
                    ],
            )
            .get();
        if (byRemote.isNotEmpty) {
          existingMatch = byRemote.first;
          break;
        }
      }
    }

    if (existingMatch == null) {
      final baseName = p.basenameWithoutExtension(source.path);
      String? typedCanonicalKey;
      if (baseName.startsWith('id_')) {
        typedCanonicalKey = 'id:${baseName.substring(3)}';
      } else if (baseName.startsWith('item_')) {
        typedCanonicalKey = 'item:${baseName.substring(5)}';
      }
      if (typedCanonicalKey != null) {
        final byCleanId = await _database
            .selectTracksWithDetailsWhere(
              '''
          t.delete_at_ms IS NULL AND (
            t.remote_path LIKE ?
            OR t.remote_path = ?
            OR t.path LIKE ?
          )
          ''',
              [
                Variable.withString('$typedCanonicalKey.%'),
                Variable.withString(typedCanonicalKey),
                Variable.withString('%/$typedCanonicalKey%'),
              ],
            )
            .get();
        if (byCleanId.isNotEmpty) {
          existingMatch = byCleanId.first;
        }
      }
    }

    if (existingMatch == null) {
      final byMeta = await _database
          .selectTracksWithDetailsWhere(
            '''
            t.delete_at_ms IS NULL
            AND LOWER(t.title) = LOWER(?)
            AND LOWER(COALESCE(a.name, '')) = LOWER(?)
            AND LOWER(COALESCE(al.title, '')) = LOWER(?)
            ''',
            [
              Variable.withString(title),
              Variable.withString(artist),
              Variable.withString(album),
            ],
          )
          .get();
      for (final candidate in byMeta) {
        // Do not collapse tracks from different editions/years or conflicting MB Release IDs.
        if (result.year != null &&
            candidate.albumYear != null &&
            candidate.albumYear != result.year) {
          continue;
        }
        final incomingAlbMb = _normalizeMbid(result.albumMusicBrainzId);
        final candAlbMb = _normalizeMbid(candidate.albumMusicBrainzId);
        if (incomingAlbMb != null &&
            candAlbMb != null &&
            incomingAlbMb.toLowerCase() != candAlbMb.toLowerCase()) {
          continue;
        }
        final isCandidateRemote =
            candidate.source == db.TrackSource.remote ||
            candidate.path.startsWith('remote://');
        final maxDurationDiff = isCandidateRemote ? 5000 : 2000;
        final matchesDuration =
            durationMs == 0 ||
            (candidate.durationMs - durationMs).abs() < maxDurationDiff;
        if (matchesDuration) {
          existingMatch = candidate;
          break;
        }
      }
    }

    if (existingMatch != null) {
      final row = EntityMappers.trackFromView(existingMatch);
      final isRemotePlaceholder =
          row.path.startsWith('remote://') ||
          row.source == .remote ||
          row.source == .sftp;
      final resolvedRowPath = isRemotePlaceholder
          ? row.path
          : AppPathResolver.resolve(row.path);
      final matchesPath =
          p.normalize(resolvedRowPath) == p.normalize(source.path);

      if (!isRemotePlaceholder && File(resolvedRowPath).existsSync()) {
        if (!matchesPath &&
            p.normalize(source.path) != p.normalize(resolvedRowPath) &&
            source.existsSync()) {
          final destFile = File(resolvedRowPath);
          await source.copy(destFile.path);
          try {
            await source.delete();
          } catch (_) {}
          final updatedTrack = row.copyWith(
            path: resolvedRowPath,
            title: (title.isNotEmpty) ? title : row.title,
            artist: (artist.isNotEmpty) ? artist : row.artist,
            album: (album.isNotEmpty) ? album : row.album,
            albumArtist: result.albumArtist ?? row.albumArtist,
            artistNames: result.artistNames.isNotEmpty
                ? result.artistNames
                : row.artistNames,
            albumArtistNames: result.albumArtistNames.isNotEmpty
                ? result.albumArtistNames
                : row.albumArtistNames,
            musicBrainzId: result.musicBrainzId ?? row.musicBrainzId,
            artistMusicBrainzId:
                result.artistMusicBrainzId ?? row.artistMusicBrainzId,
            albumMusicBrainzId:
                result.albumMusicBrainzId ?? row.albumMusicBrainzId,
            albumArtistMusicBrainzId:
                result.albumArtistMusicBrainzId ?? row.albumArtistMusicBrainzId,
            year: result.year ?? row.year,
            checksum: audioChecksum ?? row.checksum,
            durationMs: durationMs > 0 ? durationMs : row.durationMs,
            bitrate: result.bitrate ?? row.bitrate,
            sampleRate: result.sampleRate ?? row.sampleRate,
            isExplicit: result.isExplicit || row.isExplicit,
            isCorrupted: result.isCorrupted,
          );
          await upsertTrack(updatedTrack);
          if (result.rawTags.isNotEmpty) {
            unawaited(_trackTagRepository.upsertTags(row.id, result.rawTags));
          }
          return updatedTrack;
        }
        if ((row.checksum == null && audioChecksum != null) ||
            (artist.isNotEmpty && artist != row.artist) ||
            (album.isNotEmpty && album != row.album) ||
            (result.albumArtist != null &&
                result.albumArtist != row.albumArtist)) {
          final updatedTrack = row.copyWith(
            title: (title.isNotEmpty) ? title : row.title,
            artist: (artist.isNotEmpty) ? artist : row.artist,
            album: (album.isNotEmpty) ? album : row.album,
            albumArtist: result.albumArtist ?? row.albumArtist,
            artistNames: result.artistNames.isNotEmpty
                ? result.artistNames
                : row.artistNames,
            albumArtistNames: result.albumArtistNames.isNotEmpty
                ? result.albumArtistNames
                : row.albumArtistNames,
            musicBrainzId: result.musicBrainzId ?? row.musicBrainzId,
            artistMusicBrainzId:
                result.artistMusicBrainzId ?? row.artistMusicBrainzId,
            albumMusicBrainzId:
                result.albumMusicBrainzId ?? row.albumMusicBrainzId,
            albumArtistMusicBrainzId:
                result.albumArtistMusicBrainzId ?? row.albumArtistMusicBrainzId,
            year: result.year ?? row.year,
            checksum: audioChecksum ?? row.checksum,
            isExplicit: result.isExplicit || row.isExplicit,
          );
          await upsertTrack(updatedTrack);
          if (result.rawTags.isNotEmpty) {
            unawaited(_trackTagRepository.upsertTags(row.id, result.rawTags));
          }
          return updatedTrack;
        }
        return row;
      } else if (isRemotePlaceholder) {
        // Convert a library_add streaming placeholder into a local file
        // instead of deleting the row (File('remote://…') never exists).
        final destination = File(
          p.join(libraryDir.path, '${row.id}.$extension'),
        );
        if (p.normalize(source.path) != p.normalize(destination.path)) {
          await source.copy(destination.path);
        }

        final artsDir = await _artsDirectory();
        // Re-read the latest front artwork in case background probing upgraded
        // the track's cover while the downloaded file was being copied/hashed.
        final latestFrontArtwork = await _database.getTrackArtwork(
          row.id,
          type: PictureType.coverFront,
        );
        final existingArtworkPath = latestFrontArtwork != null
            ? AppPathResolver.resolve(latestFrontArtwork.sourcePath)
            : row.artworkPath;
        final artworkPath =
            existingArtworkPath ??
            await ArtworkExtractor.resolveArtwork(
              destination,
              artsDir,
              row.id,
              originalSourceFile: source,
              libraryDir: libraryDir,
            );

        // Also resolve and register back cover if present
        try {
          await ArtworkExtractor.resolveBackArtwork(
            destination,
            targetDir: artsDir,
            trackId: row.id,
            originalSourceFile: source,
            libraryDir: libraryDir,
            frontArtworkPath: artworkPath,
            album: album,
            albumId: row.albumId,
          );
        } catch (_) {}

        if (p.normalize(source.path) != p.normalize(destination.path)) {
          if (source.existsSync()) {
            try {
              await source.delete();
            } catch (_) {}
          }
        }

        // Preserve previously synced multi-artist links (e.g. from Subsonic)
        // when the downloaded audio file lacks multi-artist tags.
        var resolvedArtistNames = result.artistNames.isNotEmpty
            ? result.artistNames
            : row.artistNames;
        if (resolvedArtistNames.length <= 1) {
          final existingTrackArtists =
              await (_database.select(_database.trackArtists).join([
                      innerJoin(
                        _database.artists,
                        _database.artists.id.equalsExp(
                          _database.trackArtists.artistId,
                        ),
                      ),
                    ])
                    ..where(_database.trackArtists.trackId.equals(row.id))
                    ..orderBy([
                      OrderingTerm.asc(_database.trackArtists.position),
                    ]))
                  .get();
          final existingNames = existingTrackArtists
              .map((r) => r.readTable(_database.artists).name)
              .where((n) => n.trim().isNotEmpty)
              .toList();
          if (existingNames.length > 1) {
            resolvedArtistNames = existingNames;
          }
        }

        var resolvedAlbumArtistNames = result.albumArtistNames.isNotEmpty
            ? result.albumArtistNames
            : row.albumArtistNames;
        if (resolvedAlbumArtistNames.length <= 1 && row.albumId != null) {
          final existingAlbumArtists =
              await (_database.select(_database.albumArtists).join([
                      innerJoin(
                        _database.artists,
                        _database.artists.id.equalsExp(
                          _database.albumArtists.artistId,
                        ),
                      ),
                    ])
                    ..where(_database.albumArtists.albumId.equals(row.albumId!))
                    ..orderBy([
                      OrderingTerm.asc(_database.albumArtists.position),
                    ]))
                  .get();
          final existingNames = existingAlbumArtists
              .map((r) => r.readTable(_database.artists).name)
              .where((n) => n.trim().isNotEmpty)
              .toList();
          if (existingNames.length > 1) {
            resolvedAlbumArtistNames = existingNames;
          }
        }

        final updatedTrack = row.copyWith(
          title: (title.isNotEmpty) ? title : row.title,
          artist: (artist.isNotEmpty) ? artist : row.artist,
          album: (album.isNotEmpty) ? album : row.album,
          artistNames: resolvedArtistNames,
          albumArtistNames: resolvedAlbumArtistNames,
          albumMusicBrainzId:
              result.albumMusicBrainzId ?? row.albumMusicBrainzId,
          year: result.year ?? row.year,
          path: destination.path,
          source: .local,
          remotePath: row.remotePath,
          checksum: audioChecksum ?? row.checksum,
          durationMs: durationMs > 0 ? durationMs : row.durationMs,
          format: extension.isNotEmpty ? extension : row.format,
          artworkPath: artworkPath,
          bitrate: result.bitrate ?? row.bitrate,
          sampleRate: result.sampleRate ?? row.sampleRate,
          isExplicit: result.isExplicit || row.isExplicit,
          isCorrupted: result.isCorrupted,
        );
        late Track savedTrack;
        final upsert = await upsertTrack(updatedTrack);
        upsert.fold(
          onFailure: (failure) {
            throw Exception(failure.message);
          },
          onSuccess: (saved) {
            savedTrack = saved;
          },
        );
        if (result.rawTags.isNotEmpty) {
          unawaited(_trackTagRepository.upsertTags(row.id, result.rawTags));
        }
        return savedTrack;
      } else {
        // Track row exists in DB but its file was deleted from disk.
        // Delete stale database row so re-import works cleanly.
        await (_database.delete(
          _database.tracks,
        )..where((t) => t.id.equals(row.id))).go();
      }
    }

    final id = _uuid.v4();
    final destination = File(p.join(libraryDir.path, '$id.$extension'));
    if (p.normalize(source.path) != p.normalize(destination.path)) {
      await source.copy(destination.path);
    }

    final artsDir = await _artsDirectory();
    final artworkPath = await ArtworkExtractor.resolveArtwork(
      destination,
      artsDir,
      id,
      originalSourceFile: source,
      libraryDir: libraryDir,
    );

    // Also resolve and register companion or embedded back cover artwork during import.
    try {
      await ArtworkExtractor.resolveBackArtwork(
        destination,
        targetDir: artsDir,
        trackId: id,
        originalSourceFile: source,
        libraryDir: libraryDir,
        frontArtworkPath: artworkPath,
        album: album,
      );
    } catch (_) {}

    if (p.normalize(source.path) != p.normalize(destination.path)) {
      if (source.existsSync()) {
        try {
          await source.delete();
        } catch (_) {}
      }
    }

    final track = Track(
      id: id,
      path: destination.path,
      title: title,
      artist: artist,
      album: album,
      albumArtist: result.albumArtist,
      artistNames: result.artistNames,
      albumArtistNames: result.albumArtistNames,
      musicBrainzId: result.musicBrainzId,
      artistMusicBrainzId: result.artistMusicBrainzId,
      albumMusicBrainzId: result.albumMusicBrainzId,
      albumArtistMusicBrainzId: result.albumArtistMusicBrainzId,
      durationMs: durationMs,
      format: extension,
      source: .local,
      createdAt: DateTime.now().toUtc(),
      artworkPath: artworkPath,
      checksum: audioChecksum,
      trackNumber: result.trackNumber,
      discNumber: result.discNumber,
      year: result.year,
      genre: result.genre,
      genres: result.genres.isNotEmpty
          ? result.genres
          : (result.genre != null && result.genre!.isNotEmpty
                ? [result.genre!]
                : const []),
      isExplicit: result.isExplicit,
      bitrate: result.bitrate,
      sampleRate: result.sampleRate,
      isCorrupted: result.isCorrupted,
    );
    final upsert = await upsertTrack(track);
    upsert.fold(
      onFailure: (failure) {
        throw Exception(failure.message);
      },
      onSuccess: (_) {},
    );

    // Store all raw file tags in track_tags (best-effort; never blocks import).
    if (result.rawTags.isNotEmpty) {
      unawaited(_trackTagRepository.upsertTags(id, result.rawTags));
    }

    return track;
  }

  /// Infers artist/album from `.../Artist/Album/track.ext` when tags are absent.
  ({String artist, String album}) _inferFolderMetadata(String path) {
    final parent = p.dirname(path);
    final grandParent = p.dirname(parent);
    final album = p.basename(parent);
    final artist = p.basename(grandParent);
    final skip = {
      'library',
      'download',
      'downloads',
      'music',
      'audio',
      'media',
      'dcim',
      'documents',
      'tmp',
      'temp',
      'app_flutter',
      'files',
      'cache',
      'com.emberaudio.ember_audio',
      'dev.morninglight.ember_audio',
      'data',
      'user',
      '0',
    };
    final albumOk =
        album.isNotEmpty &&
        !skip.contains(album.toLowerCase()) &&
        album != p.separator;
    final artistOk =
        albumOk &&
        artist.isNotEmpty &&
        !skip.contains(artist.toLowerCase()) &&
        artist != p.separator &&
        grandParent != parent;
    return (artist: artistOk ? artist : '', album: albumOk ? album : '');
  }
}
