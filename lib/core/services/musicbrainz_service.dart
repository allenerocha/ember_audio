// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'dart:io';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/features/library/data/media_duration_reader.dart';
import 'package:drift/drift.dart';
import 'package:flutter/painting.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Metadata model for a MusicBrainz artist.
class MusicBrainzArtist {
  final String mbid;
  final String name;
  final String? type;
  final String? country;
  final String? lifeSpan;
  final String? disambiguation;
  final String? bio;
  final String? imageUrl;
  final List<String> genres;
  final String? musicBrainzUrl;
  final String? wikipediaUrl;

  const MusicBrainzArtist({
    required this.mbid,
    required this.name,
    this.type,
    this.country,
    this.lifeSpan,
    this.disambiguation,
    this.bio,
    this.imageUrl,
    this.genres = const [],
    this.musicBrainzUrl,
    this.wikipediaUrl,
  });
}

/// Metadata model for a MusicBrainz album / release group.
class MusicBrainzAlbum {
  final String mbid;
  final String title;
  final String? primaryType;
  final String? firstReleaseDate;
  final String? artistName;
  final String? coverArtUrl;
  final List<String> genres;

  const MusicBrainzAlbum({
    required this.mbid,
    required this.title,
    this.primaryType,
    this.firstReleaseDate,
    this.artistName,
    this.coverArtUrl,
    this.genres = const [],
  });
}

/// Genre item returned from MusicBrainz with vote count.
class MusicBrainzGenre {
  final String name;
  final int count;

  const MusicBrainzGenre({required this.name, this.count = 0});
}

/// Metadata model for a MusicBrainz track / recording.
class MusicBrainzTrack {
  final String mbid;
  final String title;
  final int? lengthMs;
  final String? artistName;
  final String? albumName;
  final String? firstReleaseDate;
  final List<String> isrcs;
  final List<MusicBrainzGenre> genres;

  const MusicBrainzTrack({
    required this.mbid,
    required this.title,
    this.lengthMs,
    this.artistName,
    this.albumName,
    this.firstReleaseDate,
    this.isrcs = const [],
    this.genres = const [],
  });

  /// Primary genre name for backwards compatibility.
  String? get genre => genres.isNotEmpty ? genres.first.name : null;

  /// List of genre names.
  List<String> get genreNames => genres.map((g) => g.name).toList();

  /// Formatted duration in mm:ss.
  String? get formattedDuration {
    if (lengthMs == null) return null;
    final totalSeconds = (lengthMs! / 1000).round();
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

/// Detailed track metadata returned when looking up an album's release tracklist.
class MusicBrainzReleaseTrack {
  final int? position;
  final int? discNumber;
  final String title;
  final String? artistName;
  final String? albumName;
  final String? genre;
  final List<MusicBrainzGenre> genres;
  final String mbid;

  const MusicBrainzReleaseTrack({
    this.position,
    this.discNumber,
    required this.title,
    this.artistName,
    this.albumName,
    this.genre,
    this.genres = const [],
    required this.mbid,
  });
}

/// Service providing MusicBrainz API lookups for artists, albums, and tracks.
@lazySingleton
class MusicBrainzService {
  static const String _userAgent =
      'EmberAudio/1.0.0 ( contact@morninglight.llc )';
  static const String _baseUrl = 'https://musicbrainz.org/ws/2';

  /// Performs an HTTP GET request to MusicBrainz API with required headers.
  Future<Map<String, dynamic>?> _getJson(String pathWithQuery) async {
    final client = HttpClient();
    try {
      final uri = Uri.parse(
        pathWithQuery.contains('?')
            ? '$pathWithQuery&fmt=json'
            : '$pathWithQuery?fmt=json',
      );
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.userAgentHeader, _userAgent);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');

      final response = await request.close();
      if (response.statusCode != 200) {
        return null;
      }

      final body = await response.transform(utf8.decoder).join();
      final json = jsonDecode(body);
      if (json is Map<String, dynamic>) {
        return json;
      }
      return null;
    } catch (e, stack) {
      // debugPrint('MusicBrainz API error: $e');
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'MusicBrainz API error',
      );
      if (e is SocketException || e is HandshakeException) {
        rethrow;
      }
      return null;
    } finally {
      client.close();
    }
  }

  /// Extracts MBID from a MusicBrainz URL or string.
  String? parseMbid(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    final mbidRegex = RegExp(
      r'[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}',
    );
    final match = mbidRegex.firstMatch(trimmed);
    return match?.group(0);
  }

  String _cleanQueryTerm(String input) {
    return input.replaceAll('"', '').replaceAll("'", '').trim();
  }

  /// Resolves MusicBrainz Track/Recording MBID by inspecting:
  /// 1. Explicit [explicitMbid]
  /// 2. Database `tracks` and `track_tags` tables using [trackId]
  /// 3. Audio file on disk at [filePath]
  /// 4. Database lookup by [trackTitle] and [artistName]
  Future<String?> resolveTrackMbid({
    String? explicitMbid,
    String? trackId,
    String? filePath,
    String? trackTitle,
    String? artistName,
  }) async {
    if (explicitMbid != null) {
      final parsed = parseMbid(explicitMbid);
      if (parsed != null) return parsed;
    }

    try {
      if (getIt.isRegistered<AppDatabase>()) {
        final db = getIt<AppDatabase>();

        if (trackId != null && trackId.isNotEmpty) {
          final trackRows = await db
              .customSelect(
                'SELECT music_brainz_id FROM tracks WHERE id = ? LIMIT 1',
                variables: [Variable.withString(trackId)],
              )
              .get();
          if (trackRows.isNotEmpty) {
            final val = trackRows.first.readNullable<String>('music_brainz_id');
            if (val != null) {
              final parsed = parseMbid(val);
              if (parsed != null) return parsed;
            }
          }

          final tagRows = await db
              .customSelect(
                '''SELECT value FROM track_tags 
               WHERE track_id = ? 
               AND UPPER(tag_type_id) IN (
                 'MUSICBRAINZ_TRACKID', 
                 'MUSICBRAINZ_RECORDINGID', 
                 'MUSICBRAINZ TRACK ID', 
                 'MUSICBRAINZ RECORDING ID',
                 'MUSICBRAINZ_RELEASETRACKID',
                 'MUSICBRAINZ RELEASE TRACK ID'
               )''',
                variables: [Variable.withString(trackId)],
              )
              .get();
          for (final row in tagRows) {
            final parsed = parseMbid(row.read<String>('value'));
            if (parsed != null) return parsed;
          }
        }
      }

      if (filePath != null && filePath.isNotEmpty) {
        final file = File(filePath);
        if (file.existsSync()) {
          final meta = await const MediaDurationReader().read(filePath);
          if (meta.musicBrainzId != null && meta.musicBrainzId!.isNotEmpty) {
            final parsed = parseMbid(meta.musicBrainzId!);
            if (parsed != null) return parsed;
          }
          for (final entry in meta.rawTags.entries) {
            final key = entry.key.toUpperCase();
            if (key == 'MUSICBRAINZ_TRACKID' ||
                key == 'MUSICBRAINZ_RECORDINGID' ||
                key == 'MUSICBRAINZ TRACK ID' ||
                key == 'MUSICBRAINZ RECORDING ID' ||
                key == 'MUSICBRAINZ_RELEASETRACKID' ||
                key == 'MUSICBRAINZ RELEASE TRACK ID') {
              final parsed = parseMbid(entry.value);
              if (parsed != null) return parsed;
            }
          }
        }
      }

      if (getIt.isRegistered<AppDatabase>() &&
          trackTitle != null &&
          trackTitle.isNotEmpty) {
        final db = getIt<AppDatabase>();
        final candidateRows = await db
            .customSelect(
              '''SELECT t.music_brainz_id, tt.value
             FROM tracks t
             LEFT JOIN track_tags tt ON tt.track_id = t.id AND UPPER(tt.tag_type_id) IN (
               'MUSICBRAINZ_TRACKID', 
               'MUSICBRAINZ_RECORDINGID', 
               'MUSICBRAINZ TRACK ID', 
               'MUSICBRAINZ RECORDING ID'
             )
             WHERE LOWER(t.title) = LOWER(?)
             LIMIT 5''',
              variables: [Variable.withString(trackTitle.trim())],
            )
            .get();
        for (final row in candidateRows) {
          final directMb = row.readNullable<String>('music_brainz_id');
          if (directMb != null) {
            final parsed = parseMbid(directMb);
            if (parsed != null) return parsed;
          }
          final tagVal = row.readNullable<String>('value');
          if (tagVal != null) {
            final parsed = parseMbid(tagVal);
            if (parsed != null) return parsed;
          }
        }
      }
    } catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'resolveTrackMbid failed',
      );
    }

    return null;
  }

  /// Resolves MusicBrainz Release/Album MBID by inspecting:
  /// 1. Explicit [explicitMbid]
  /// 2. Database `albums` and `track_tags` tables using [albumId] or [trackId] / [trackIds]
  /// 3. Audio file on disk at [filePath]
  /// 4. Database lookup by [albumTitle] and [artistName]
  Future<String?> resolveAlbumMbid({
    String? explicitMbid,
    String? albumId,
    String? trackId,
    List<String>? trackIds,
    String? filePath,
    String? albumTitle,
    String? artistName,
  }) async {
    if (explicitMbid != null) {
      final parsed = parseMbid(explicitMbid);
      if (parsed != null) return parsed;
    }

    try {
      if (getIt.isRegistered<AppDatabase>()) {
        final db = getIt<AppDatabase>();

        if (albumId != null && albumId.isNotEmpty) {
          final albumRows = await db
              .customSelect(
                'SELECT music_brainz_id FROM albums WHERE id = ? LIMIT 1',
                variables: [Variable.withString(albumId)],
              )
              .get();
          if (albumRows.isNotEmpty) {
            final val = albumRows.first.readNullable<String>('music_brainz_id');
            if (val != null) {
              final parsed = parseMbid(val);
              if (parsed != null) return parsed;
            }
          }

          final tagRows = await db
              .customSelect(
                '''SELECT tt.value FROM track_tags tt
               JOIN tracks t ON t.id = tt.track_id
               WHERE t.album_id = ?
               AND UPPER(tt.tag_type_id) IN (
                 'MUSICBRAINZ_ALBUMID',
                 'MUSICBRAINZ_RELEASEID',
                 'MUSICBRAINZ_RELEASEGROUPID',
                 'MUSICBRAINZ ALBUM ID',
                 'MUSICBRAINZ RELEASE ID',
                 'MUSICBRAINZ RELEASE GROUP ID'
               )
               LIMIT 10''',
                variables: [Variable.withString(albumId)],
              )
              .get();
          for (final row in tagRows) {
            final parsed = parseMbid(row.read<String>('value'));
            if (parsed != null) return parsed;
          }
        }

        final effectiveTrackIds = [
          if (trackId != null && trackId.isNotEmpty) trackId,
          if (trackIds != null) ...trackIds.where((id) => id.isNotEmpty),
        ];
        if (effectiveTrackIds.isNotEmpty) {
          final placeholders = List.filled(
            effectiveTrackIds.length,
            '?',
          ).join(',');
          final tagRows = await db.customSelect(
            '''SELECT value FROM track_tags
               WHERE track_id IN ($placeholders)
               AND UPPER(tag_type_id) IN (
                 'MUSICBRAINZ_ALBUMID',
                 'MUSICBRAINZ_RELEASEID',
                 'MUSICBRAINZ_RELEASEGROUPID',
                 'MUSICBRAINZ ALBUM ID',
                 'MUSICBRAINZ RELEASE ID',
                 'MUSICBRAINZ RELEASE GROUP ID'
               )''',
            variables: effectiveTrackIds
                .map((id) => Variable.withString(id))
                .toList(),
          ).get();
          for (final row in tagRows) {
            final parsed = parseMbid(row.read<String>('value'));
            if (parsed != null) return parsed;
          }
        }
      }

      if (filePath != null && filePath.isNotEmpty) {
        final file = File(filePath);
        if (file.existsSync()) {
          final meta = await const MediaDurationReader().read(filePath);
          if (meta.albumMusicBrainzId != null &&
              meta.albumMusicBrainzId!.isNotEmpty) {
            final parsed = parseMbid(meta.albumMusicBrainzId!);
            if (parsed != null) return parsed;
          }
          for (final entry in meta.rawTags.entries) {
            final key = entry.key.toUpperCase();
            if (key == 'MUSICBRAINZ_ALBUMID' ||
                key == 'MUSICBRAINZ_RELEASEID' ||
                key == 'MUSICBRAINZ_RELEASEGROUPID' ||
                key == 'MUSICBRAINZ ALBUM ID' ||
                key == 'MUSICBRAINZ RELEASE ID' ||
                key == 'MUSICBRAINZ RELEASE GROUP ID') {
              final parsed = parseMbid(entry.value);
              if (parsed != null) return parsed;
            }
          }
        }
      }

      if (getIt.isRegistered<AppDatabase>() &&
          albumTitle != null &&
          albumTitle.isNotEmpty) {
        final db = getIt<AppDatabase>();
        final candidateRows = await db
            .customSelect(
              '''SELECT al.music_brainz_id, tt.value
             FROM albums al
             LEFT JOIN tracks t ON t.album_id = al.id
             LEFT JOIN track_tags tt ON tt.track_id = t.id AND UPPER(tt.tag_type_id) IN (
               'MUSICBRAINZ_ALBUMID',
               'MUSICBRAINZ_RELEASEID',
               'MUSICBRAINZ_RELEASEGROUPID',
               'MUSICBRAINZ ALBUM ID',
               'MUSICBRAINZ RELEASE ID',
               'MUSICBRAINZ RELEASE GROUP ID'
             )
             WHERE LOWER(al.title) = LOWER(?)
             LIMIT 5''',
              variables: [Variable.withString(albumTitle.trim())],
            )
            .get();
        for (final row in candidateRows) {
          final directMb = row.readNullable<String>('music_brainz_id');
          if (directMb != null) {
            final parsed = parseMbid(directMb);
            if (parsed != null) return parsed;
          }
          final tagVal = row.readNullable<String>('value');
          if (tagVal != null) {
            final parsed = parseMbid(tagVal);
            if (parsed != null) return parsed;
          }
        }
      }
    } catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'resolveAlbumMbid failed',
      );
    }

    return null;
  }

  /// Resolves MusicBrainz Artist MBID by inspecting:
  /// 1. Explicit [explicitMbid]
  /// 2. Database `artists` and `track_tags` tables using [artistId] or [trackId]
  /// 3. Audio file on disk at [filePath]
  /// 4. Database lookup by [artistName]
  Future<String?> resolveArtistMbid({
    String? explicitMbid,
    String? artistId,
    String? trackId,
    String? filePath,
    String? artistName,
  }) async {
    if (explicitMbid != null) {
      final parsed = parseMbid(explicitMbid);
      if (parsed != null) return parsed;
    }

    try {
      if (getIt.isRegistered<AppDatabase>()) {
        final db = getIt<AppDatabase>();

        if (artistId != null && artistId.isNotEmpty) {
          final artistRows = await db
              .customSelect(
                'SELECT music_brainz_id FROM artists WHERE id = ? LIMIT 1',
                variables: [Variable.withString(artistId)],
              )
              .get();
          if (artistRows.isNotEmpty) {
            final val = artistRows.first.readNullable<String>(
              'music_brainz_id',
            );
            if (val != null) {
              final parsed = parseMbid(val);
              if (parsed != null) return parsed;
            }
          }

          final tagRows = await db
              .customSelect(
                '''SELECT tt.value FROM track_tags tt
               JOIN tracks t ON t.id = tt.track_id
               WHERE t.artist_id = ?
               AND UPPER(tt.tag_type_id) IN (
                 'MUSICBRAINZ_ARTISTID',
                 'MUSICBRAINZ_ALBUMARTISTID',
                 'MUSICBRAINZ ARTIST ID',
                 'MUSICBRAINZ ALBUM ARTIST ID'
               )
               LIMIT 10''',
                variables: [Variable.withString(artistId)],
              )
              .get();
          for (final row in tagRows) {
            final parsed = parseMbid(row.read<String>('value'));
            if (parsed != null) return parsed;
          }
        }

        if (trackId != null && trackId.isNotEmpty) {
          final tagRows = await db
              .customSelect(
                '''SELECT value FROM track_tags
               WHERE track_id = ?
               AND UPPER(tag_type_id) IN (
                 'MUSICBRAINZ_ARTISTID',
                 'MUSICBRAINZ_ALBUMARTISTID',
                 'MUSICBRAINZ ARTIST ID',
                 'MUSICBRAINZ ALBUM ARTIST ID'
               )''',
                variables: [Variable.withString(trackId)],
              )
              .get();
          for (final row in tagRows) {
            final parsed = parseMbid(row.read<String>('value'));
            if (parsed != null) return parsed;
          }
        }
      }

      if (filePath != null && filePath.isNotEmpty) {
        final file = File(filePath);
        if (file.existsSync()) {
          final meta = await const MediaDurationReader().read(filePath);
          if (meta.artistMusicBrainzId != null &&
              meta.artistMusicBrainzId!.isNotEmpty) {
            final parsed = parseMbid(meta.artistMusicBrainzId!);
            if (parsed != null) return parsed;
          }
          if (meta.albumArtistMusicBrainzId != null &&
              meta.albumArtistMusicBrainzId!.isNotEmpty) {
            final parsed = parseMbid(meta.albumArtistMusicBrainzId!);
            if (parsed != null) return parsed;
          }
          for (final entry in meta.rawTags.entries) {
            final key = entry.key.toUpperCase();
            if (key == 'MUSICBRAINZ_ARTISTID' ||
                key == 'MUSICBRAINZ_ALBUMARTISTID' ||
                key == 'MUSICBRAINZ ARTIST ID' ||
                key == 'MUSICBRAINZ ALBUM ARTIST ID') {
              final parsed = parseMbid(entry.value);
              if (parsed != null) return parsed;
            }
          }
        }
      }

      if (getIt.isRegistered<AppDatabase>() &&
          artistName != null &&
          artistName.isNotEmpty) {
        final db = getIt<AppDatabase>();
        final candidateRows = await db
            .customSelect(
              '''SELECT a.music_brainz_id, tt.value
             FROM artists a
             LEFT JOIN tracks t ON t.artist_id = a.id
             LEFT JOIN track_tags tt ON tt.track_id = t.id AND UPPER(tt.tag_type_id) IN (
               'MUSICBRAINZ_ARTISTID',
               'MUSICBRAINZ_ALBUMARTISTID',
               'MUSICBRAINZ ARTIST ID',
               'MUSICBRAINZ ALBUM ARTIST ID'
             )
             WHERE LOWER(a.name) = LOWER(?)
             LIMIT 5''',
              variables: [Variable.withString(artistName.trim())],
            )
            .get();
        for (final row in candidateRows) {
          final directMb = row.readNullable<String>('music_brainz_id');
          if (directMb != null) {
            final parsed = parseMbid(directMb);
            if (parsed != null) return parsed;
          }
          final tagVal = row.readNullable<String>('value');
          if (tagVal != null) {
            final parsed = parseMbid(tagVal);
            if (parsed != null) return parsed;
          }
        }
      }
    } catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'resolveArtistMbid failed',
      );
    }

    return null;
  }

  /// Fetches artist information by artist name or MBID, checking for MBID tags first.
  Future<MusicBrainzArtist?> fetchArtistInfo(
    String artistNameOrMbid, {
    String? artistMbid,
    String? artistId,
    String? trackId,
    String? filePath,
  }) async {
    final mbid =
        artistMbid ??
        parseMbid(artistNameOrMbid) ??
        await resolveArtistMbid(
          explicitMbid: artistMbid,
          artistId: artistId,
          trackId: trackId,
          filePath: filePath,
          artistName: artistNameOrMbid,
        );
    if (mbid != null && mbid.isNotEmpty) {
      final artist = await lookupArtistByMbid(mbid);
      if (artist != null) return artist;
    }

    final cleanName = _cleanQueryTerm(artistNameOrMbid);
    if (cleanName.isEmpty) return null;

    var query = Uri.encodeComponent('artist:"$cleanName"');
    var json = await _getJson('$_baseUrl/artist/?query=$query');

    if (json == null || (json['artists'] as List?)?.isEmpty == true) {
      query = Uri.encodeComponent('artist:$cleanName');
      json = await _getJson('$_baseUrl/artist/?query=$query');
    }

    if (json == null || (json['artists'] as List?)?.isEmpty == true) {
      query = Uri.encodeComponent(cleanName);
      json = await _getJson('$_baseUrl/artist/?query=$query');
    }

    if (json == null) return null;

    final artists = json['artists'] as List?;
    if (artists == null || artists.isEmpty) return null;

    final first = artists.first as Map<String, dynamic>;
    final firstArtistMbid = first['id'] as String?;
    if (firstArtistMbid == null) return null;

    return lookupArtistByMbid(firstArtistMbid);
  }

  /// Looks up detailed artist information by MBID.
  Future<MusicBrainzArtist?> lookupArtistByMbid(String mbid) async {
    final json = await _getJson(
      '$_baseUrl/artist/$mbid?inc=url-rels+tags+genres+aliases',
    );
    if (json == null) return null;

    final name = json['name'] as String? ?? 'Unknown Artist';
    final type = json['type'] as String?;
    final country = json['country'] as String?;
    final disambiguation = json['disambiguation'] as String?;

    String? lifeSpan;
    final lifeSpanJson = json['life-span'] as Map<String, dynamic>?;
    if (lifeSpanJson != null) {
      final begin = lifeSpanJson['begin'] as String?;
      final end = lifeSpanJson['end'] as String?;
      final ended = lifeSpanJson['ended'] as bool? ?? false;
      if (begin != null && begin.isNotEmpty) {
        if (ended && end != null) {
          lifeSpan = '$begin – $end';
        } else {
          lifeSpan = '$begin – Present';
        }
      }
    }

    final genres = <String>[];
    final genresList = json['genres'] as List?;
    if (genresList != null) {
      for (final g in genresList) {
        if (g is Map && g['name'] != null) {
          genres.add(g['name'].toString());
        }
      }
    }

    final tagsList = json['tags'] as List?;
    if (tagsList != null && genres.isEmpty) {
      for (final t in tagsList.take(5)) {
        if (t is Map && t['name'] != null) {
          genres.add(t['name'].toString());
        }
      }
    }

    String? wikipediaUrl;
    String? imageUrl;
    final relations = json['relations'] as List?;
    if (relations != null) {
      for (final rel in relations) {
        if (rel is Map) {
          final relType = rel['type'] as String?;
          final urlMap = rel['url'] as Map?;
          final resource = urlMap?['resource'] as String?;
          if (resource != null) {
            if (relType == 'wikipedia' || resource.contains('wikipedia.org')) {
              wikipediaUrl = resource;
            } else if (relType == 'image' ||
                resource.contains('wikimedia.org')) {
              imageUrl = resource;
            }
          }
        }
      }
    }

    // Try fetching summary bio & image from Wikipedia if available
    String? bio;
    if (wikipediaUrl != null) {
      final wikiResult = await _fetchWikipediaSummary(wikipediaUrl);
      if (wikiResult != null) {
        bio = wikiResult['extract'];
        imageUrl ??= wikiResult['imageUrl'];
      }
    }

    if (bio == null || bio.isEmpty) {
      if (disambiguation != null && disambiguation.isNotEmpty) {
        bio = disambiguation;
      }
    }

    final mbUrl = 'https://musicbrainz.org/artist/$mbid';

    return MusicBrainzArtist(
      mbid: mbid,
      name: name,
      type: type,
      country: country,
      lifeSpan: lifeSpan,
      disambiguation: disambiguation,
      bio: bio,
      imageUrl: imageUrl,
      genres: genres,
      musicBrainzUrl: mbUrl,
      wikipediaUrl: wikipediaUrl,
    );
  }

  /// Fetches summary text and thumbnail image from Wikipedia API.
  Future<Map<String, String>?> _fetchWikipediaSummary(String wikiUrl) async {
    final client = HttpClient();
    try {
      final uri = Uri.parse(wikiUrl);
      final pageName = uri.pathSegments.isNotEmpty
          ? uri.pathSegments.last
          : null;
      if (pageName == null || pageName.isEmpty) return null;

      final lang = uri.host.split('.').first;
      final apiUri = Uri.parse(
        'https://$lang.wikipedia.org/api/rest_v1/page/summary/$pageName',
      );
      final req = await client.getUrl(apiUri);
      req.headers.set(HttpHeaders.userAgentHeader, _userAgent);
      final res = await req.close();

      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        final json = jsonDecode(body) as Map<String, dynamic>;
        final extract = json['extract'] as String?;
        final thumbnail = json['thumbnail'] as Map?;
        final imgUrl = thumbnail?['source'] as String?;

        final result = <String, String>{};
        if (extract != null && extract.isNotEmpty) {
          result['extract'] = extract;
        }
        if (imgUrl != null && imgUrl.isNotEmpty) {
          result['imageUrl'] = imgUrl;
        }
        return result;
      }
      return null;
    } catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: '_fetchWikipediaSummary failed',
      );
      return null;
    } finally {
      client.close();
    }
  }

  /// Fetches album information by artist and album name, checking for MBID tags first.
  Future<MusicBrainzAlbum?> fetchAlbumInfo(
    String artistName,
    String albumName, {
    String? albumMbid,
    String? albumId,
    String? trackId,
    List<String>? trackIds,
    String? filePath,
  }) async {
    final resolvedMbid =
        albumMbid ??
        parseMbid(albumName) ??
        await resolveAlbumMbid(
          explicitMbid: albumMbid,
          albumId: albumId,
          trackId: trackId,
          trackIds: trackIds,
          filePath: filePath,
          albumTitle: albumName,
          artistName: artistName,
        );

    if (resolvedMbid != null && resolvedMbid.isNotEmpty) {
      final album = await lookupAlbumByMbid(resolvedMbid);
      if (album != null) return album;
    }

    final cleanArtist = _cleanQueryTerm(artistName);
    final cleanAlbum = _cleanQueryTerm(albumName);

    var query = Uri.encodeComponent(
      'artist:"$cleanArtist" AND release:"$cleanAlbum"',
    );
    var json = await _getJson('$_baseUrl/release-group/?query=$query');

    if (json == null || (json['release-groups'] as List?)?.isEmpty == true) {
      query = Uri.encodeComponent(
        'artist:$cleanArtist AND release:$cleanAlbum',
      );
      json = await _getJson('$_baseUrl/release-group/?query=$query');
    }

    if (json == null || (json['release-groups'] as List?)?.isEmpty == true) {
      query = Uri.encodeComponent('$cleanArtist $cleanAlbum');
      json = await _getJson('$_baseUrl/release-group/?query=$query');
    }

    if (json == null) return null;

    final releaseGroups = json['release-groups'] as List?;
    if (releaseGroups == null || releaseGroups.isEmpty) return null;

    final first = releaseGroups.first as Map<String, dynamic>;
    final mbid = first['id'] as String?;
    if (mbid == null) return null;

    return lookupAlbumByMbid(mbid);
  }

  /// Looks up detailed album information by release group or release MBID.
  Future<MusicBrainzAlbum?> lookupAlbumByMbid(String mbid) async {
    // 1. Try release-group lookup
    final rgJson = await _getJson(
      '$_baseUrl/release-group/$mbid?inc=artist-credits+tags+genres',
    );
    if (rgJson != null) {
      final title = rgJson['title'] as String? ?? 'Unknown Album';
      final primaryType = rgJson['primary-type'] as String?;
      final firstReleaseDate = rgJson['first-release-date'] as String?;

      String? artistName;
      final artistCredits = rgJson['artist-credit'] as List?;
      if (artistCredits != null && artistCredits.isNotEmpty) {
        final credit = artistCredits.first as Map?;
        artistName = credit?['name'] as String?;
      }

      final genres = <String>[];
      final genresList = rgJson['genres'] as List?;
      if (genresList != null) {
        for (final g in genresList) {
          if (g is Map && g['name'] != null) {
            genres.add(g['name'].toString());
          }
        }
      }

      final coverArtUrl =
          'https://coverartarchive.org/release-group/$mbid/front';

      return MusicBrainzAlbum(
        mbid: mbid,
        title: title,
        primaryType: primaryType,
        firstReleaseDate: firstReleaseDate,
        artistName: artistName,
        coverArtUrl: coverArtUrl,
        genres: genres,
      );
    }

    // 2. Try release lookup (if mbid is a release ID instead of a release-group ID)
    final relJson = await _getJson(
      '$_baseUrl/release/$mbid?inc=artist-credits+tags+genres+release-groups',
    );
    if (relJson != null) {
      final title = relJson['title'] as String? ?? 'Unknown Album';
      final relGroup = relJson['release-group'] as Map<String, dynamic>?;
      final primaryType =
          (relGroup?['primary-type'] as String?) ??
          (relJson['status'] as String?);
      final firstReleaseDate =
          (relJson['date'] as String?) ??
          (relGroup?['first-release-date'] as String?);

      String? artistName;
      final artistCredits = relJson['artist-credit'] as List?;
      if (artistCredits != null && artistCredits.isNotEmpty) {
        final credit = artistCredits.first as Map?;
        artistName = credit?['name'] as String?;
      }

      final genres = <String>[];
      final genresList =
          (relJson['genres'] as List?) ?? (relGroup?['genres'] as List?);
      if (genresList != null) {
        for (final g in genresList) {
          if (g is Map && g['name'] != null) {
            genres.add(g['name'].toString());
          }
        }
      }

      final tagsList =
          (relJson['tags'] as List?) ?? (relGroup?['tags'] as List?);
      if (tagsList != null && genres.isEmpty) {
        for (final t in tagsList.take(5)) {
          if (t is Map && t['name'] != null) {
            genres.add(t['name'].toString());
          }
        }
      }

      final rgId = relGroup?['id'] as String?;
      final coverArtUrl = rgId != null
          ? 'https://coverartarchive.org/release-group/$rgId/front'
          : 'https://coverartarchive.org/release/$mbid/front';

      return MusicBrainzAlbum(
        mbid: mbid,
        title: title,
        primaryType: primaryType,
        firstReleaseDate: firstReleaseDate,
        artistName: artistName,
        coverArtUrl: coverArtUrl,
        genres: genres,
      );
    }

    return null;
  }

  /// Fetches track information by artist and track title, checking for MBID tags first.
  Future<MusicBrainzTrack?> fetchTrackInfo(
    String artistName,
    String trackTitle, {
    String? albumName,
    String? trackMbid,
    String? trackId,
    String? filePath,
  }) async {
    final resolvedMbid =
        trackMbid ??
        parseMbid(trackTitle) ??
        await resolveTrackMbid(
          explicitMbid: trackMbid,
          trackId: trackId,
          filePath: filePath,
          trackTitle: trackTitle,
          artistName: artistName,
        );

    if (resolvedMbid != null && resolvedMbid.isNotEmpty) {
      final track = await lookupTrackByMbid(resolvedMbid);
      if (track != null) return track;
    }

    final cleanArtist = _cleanQueryTerm(artistName);
    final cleanTrack = _cleanQueryTerm(trackTitle);
    final cleanAlbum = albumName != null ? _cleanQueryTerm(albumName) : null;

    Map<String, dynamic>? json;

    // 1. Try search including release/album filter if provided
    if (cleanAlbum != null && cleanAlbum.isNotEmpty) {
      var query = Uri.encodeComponent(
        'artist:"$cleanArtist" AND recording:"$cleanTrack" AND release:"$cleanAlbum"',
      );
      json = await _getJson('$_baseUrl/recording/?query=$query');

      if (json == null || (json['recordings'] as List?)?.isEmpty == true) {
        query = Uri.encodeComponent(
          'artist:$cleanArtist AND recording:$cleanTrack AND release:$cleanAlbum',
        );
        json = await _getJson('$_baseUrl/recording/?query=$query');
      }
    }

    // 2. Fallback to artist and recording title search
    if (json == null || (json['recordings'] as List?)?.isEmpty == true) {
      var query = Uri.encodeComponent(
        'artist:"$cleanArtist" AND recording:"$cleanTrack"',
      );
      json = await _getJson('$_baseUrl/recording/?query=$query');
    }

    if (json == null || (json['recordings'] as List?)?.isEmpty == true) {
      var query = Uri.encodeComponent(
        'artist:$cleanArtist AND recording:$cleanTrack',
      );
      json = await _getJson('$_baseUrl/recording/?query=$query');
    }

    if (json == null || (json['recordings'] as List?)?.isEmpty == true) {
      final query = Uri.encodeComponent('$cleanArtist $cleanTrack');
      json = await _getJson('$_baseUrl/recording/?query=$query');
    }

    if (json == null) return null;

    final recordings = json['recordings'] as List?;
    if (recordings == null || recordings.isEmpty) return null;

    final first = recordings.first as Map<String, dynamic>;
    final mbid = first['id'] as String?;
    if (mbid == null) return null;

    return lookupTrackByMbid(mbid);
  }

  /// Looks up detailed track information by recording MBID.
  Future<MusicBrainzTrack?> lookupTrackByMbid(String mbid) async {
    final json = await _getJson(
      '$_baseUrl/recording/$mbid?inc=artists+releases+tags+genres+isrcs',
    );
    if (json == null) return null;

    final title = json['title'] as String? ?? 'Unknown Track';
    final lengthMs = json['length'] as int?;
    final firstReleaseDate = json['first-release-date'] as String?;

    String? artistName;
    final artistCredits = json['artist-credit'] as List?;
    if (artistCredits != null && artistCredits.isNotEmpty) {
      final credit = artistCredits.first as Map?;
      artistName = credit?['name'] as String?;
    }

    String? albumName;
    final releases = json['releases'] as List?;
    if (releases != null && releases.isNotEmpty) {
      final rel = releases.first as Map?;
      albumName = rel?['title'] as String?;
    }

    final isrcs = <String>[];
    final isrcList = json['isrcs'] as List?;
    if (isrcList != null) {
      for (final isrc in isrcList) {
        if (isrc != null) isrcs.add(isrc.toString());
      }
    }

    final genres = <MusicBrainzGenre>[];
    final genresList = json['genres'] as List?;
    if (genresList != null) {
      for (final g in genresList) {
        if (g is Map && g['name'] != null) {
          final name = g['name'].toString();
          final count = (g['count'] is int)
              ? g['count'] as int
              : int.tryParse(g['count']?.toString() ?? '') ?? 0;
          genres.add(MusicBrainzGenre(name: name, count: count));
        }
      }
    }

    if (genres.isEmpty) {
      final tagsList = json['tags'] as List?;
      if (tagsList != null) {
        for (final t in tagsList) {
          if (t is Map && t['name'] != null) {
            final name = t['name'].toString();
            final count = (t['count'] is int)
                ? t['count'] as int
                : int.tryParse(t['count']?.toString() ?? '') ?? 0;
            genres.add(MusicBrainzGenre(name: name, count: count));
          }
        }
      }
    }

    return MusicBrainzTrack(
      mbid: mbid,
      title: title,
      lengthMs: lengthMs,
      artistName: artistName,
      albumName: albumName,
      firstReleaseDate: firstReleaseDate,
      isrcs: isrcs,
      genres: genres,
    );
  }

  /// Synchronizes artist metadata from MusicBrainz and saves it to AppDatabase.
  Future<String?> syncArtistMetadata(
    String artistName, {
    String? urlOrMbid,
    String? artistId,
  }) async {
    final resolvedMbid = (urlOrMbid != null && urlOrMbid.isNotEmpty)
        ? parseMbid(urlOrMbid)
        : await resolveArtistMbid(artistId: artistId, artistName: artistName);

    final mbArtist = (resolvedMbid != null && resolvedMbid.isNotEmpty)
        ? (await lookupArtistByMbid(resolvedMbid) ??
              await fetchArtistInfo(resolvedMbid))
        : await fetchArtistInfo(artistName);

    if (mbArtist == null) {
      return 'No MusicBrainz details found for $artistName';
    }

    final db = getIt<AppDatabase>();
    final existingMeta = await (db.select(
      db.artistMetadata,
    )..where((t) => t.artistName.equals(artistName))).getSingleOrNull();

    final effectiveBio = (mbArtist.bio != null && mbArtist.bio!.isNotEmpty)
        ? mbArtist.bio
        : existingMeta?.bio;

    final wikiUrl =
        mbArtist.wikipediaUrl ??
        (artistName.trim().isNotEmpty
            ? 'https://en.wikipedia.org/wiki/${Uri.encodeComponent(artistName.trim().replaceAll(' ', '_'))}'
            : mbArtist.musicBrainzUrl);

    await db
        .into(db.artistMetadata)
        .insertOnConflictUpdate(
          ArtistMetadataCompanion(
            artistName: Value(artistName),
            linkUrl: Value(wikiUrl),
            bio: Value(effectiveBio),
          ),
        );

    final existingArtist = await (db.select(
      db.artists,
    )..where((a) => a.name.equals(artistName))).getSingleOrNull();

    if (existingArtist != null) {
      await (db.update(
        db.artists,
      )..where((a) => a.id.equals(existingArtist.id))).write(
        ArtistsCompanion(
          musicBrainzId: Value(mbArtist.mbid),
          linkUrl: Value(wikiUrl),
          bio: Value(effectiveBio),
        ),
      );
    }

    // Download profile picture if found
    if (mbArtist.imageUrl != null && mbArtist.imageUrl!.isNotEmpty) {
      final client = HttpClient();
      try {
        final docs = await getApplicationDocumentsDirectory();
        final dir = Directory(p.join(docs.path, 'artists'));
        if (!dir.existsSync()) {
          await dir.create(recursive: true);
        }
        final safeName = AppPathResolver.safeArtistName(artistName);
        final destFile = File(p.join(dir.path, '$safeName.jpg'));

        final imgReq = await client.getUrl(Uri.parse(mbArtist.imageUrl!));
        imgReq.headers.set(HttpHeaders.userAgentHeader, _userAgent);
        final imgRes = await imgReq.close();
        if (imgRes.statusCode == 200) {
          final bytes = await imgRes.fold<List<int>>(
            [],
            (prev, elem) => prev..addAll(elem),
          );
          if (bytes.isNotEmpty) {
            await destFile.writeAsBytes(bytes);
            await FileImage(destFile).evict();
          }
        }
      } catch (e, stack) {
        // debugPrint('Failed to download artist image: $e');
        CrashlyticsService.recordNonFatal(
          e,
          stack,
          reason: 'Failed to download artist image',
        );
      } finally {
        client.close();
      }
    }

    return null; // Success
  }

  /// Fetches an album's tracklist and track metadata from MusicBrainz by artist and album name,
  /// checking for MusicBrainz ID tags first.
  Future<List<MusicBrainzReleaseTrack>?> fetchReleaseTracks(
    String artistName,
    String albumName, {
    String? releaseId,
    String? albumId,
    String? trackId,
    List<String>? trackIds,
    String? filePath,
  }) async {
    final resolvedReleaseId =
        releaseId ??
        await resolveAlbumMbid(
          explicitMbid: releaseId,
          albumId: albumId,
          trackId: trackId,
          trackIds: trackIds,
          filePath: filePath,
          albumTitle: albumName,
          artistName: artistName,
        );

    if (resolvedReleaseId != null && resolvedReleaseId.isNotEmpty) {
      final tracks = await fetchReleaseTracksById(
        resolvedReleaseId,
        artistName: artistName,
        albumName: albumName,
      );
      if (tracks != null && tracks.isNotEmpty) return tracks;
    }

    final candidates = await searchReleases(artistName, albumName);
    if (candidates == null || candidates.isEmpty) return null;

    return fetchReleaseTracksById(
      candidates.first.id,
      artistName: artistName,
      albumName: albumName,
    );
  }

  /// Searches for candidate releases by artist and album name.
  Future<List<MusicBrainzReleaseCandidate>?> searchReleases(
    String artistName,
    String albumName,
  ) async {
    final cleanArtist = _cleanQueryTerm(artistName);
    final cleanAlbum = _cleanQueryTerm(albumName);

    var query = Uri.encodeComponent(
      'artist:"$cleanArtist" AND release:"$cleanAlbum"',
    );
    var json = await _getJson('$_baseUrl/release/?query=$query');

    if (json == null || (json['releases'] as List?)?.isEmpty == true) {
      query = Uri.encodeComponent(
        'artist:$cleanArtist AND release:$cleanAlbum',
      );
      json = await _getJson('$_baseUrl/release/?query=$query');
    }

    if (json == null || (json['releases'] as List?)?.isEmpty == true) {
      query = Uri.encodeComponent('$cleanArtist $cleanAlbum');
      json = await _getJson('$_baseUrl/release/?query=$query');
    }

    if (json == null) return null;

    final releases = json['releases'] as List?;
    if (releases == null || releases.isEmpty) return null;

    return releases.map((r) {
      final map = r as Map<String, dynamic>;
      String? artist;
      final artistCredit = map['artist-credit'] as List?;
      if (artistCredit != null && artistCredit.isNotEmpty) {
        final credit = artistCredit.first as Map?;
        artist = credit?['name'] as String?;
      }
      return MusicBrainzReleaseCandidate(
        id: map['id'] as String? ?? '',
        title: map['title'] as String? ?? '',
        artist: artist,
        date: map['date'] as String?,
        trackCount: map['track-count'] as int? ?? map['track_count'] as int?,
        status: map['status'] as String?,
      );
    }).toList();
  }

  /// Fetches an album's tracklist and track metadata by release ID.
  Future<List<MusicBrainzReleaseTrack>?> fetchReleaseTracksById(
    String releaseId, {
    String? artistName,
    String? albumName,
  }) async {
    // Fetch full release details with recordings, media, artist-credits, and genres
    final releaseJson = await _getJson(
      '$_baseUrl/release/$releaseId?inc=recordings+artist-credits+genres+media',
    );
    if (releaseJson == null) return null;

    final releaseTitle = releaseJson['title'] as String? ?? albumName ?? '';
    String? defaultArtist;
    final releaseArtistCredit = releaseJson['artist-credit'] as List?;
    if (releaseArtistCredit != null && releaseArtistCredit.isNotEmpty) {
      final credit = releaseArtistCredit.first as Map?;
      defaultArtist = credit?['name'] as String?;
    }
    defaultArtist ??= artistName;

    final releaseGenresList = <MusicBrainzGenre>[];
    final releaseGenres = releaseJson['genres'] as List?;
    if (releaseGenres != null) {
      for (final g in releaseGenres) {
        if (g is Map) {
          final name = g['name'] as String?;
          final count = g['count'] as int? ?? 0;
          if (name != null && name.isNotEmpty) {
            releaseGenresList.add(MusicBrainzGenre(name: name, count: count));
          }
        }
      }
    }
    final String? defaultGenre = releaseGenresList.isNotEmpty
        ? releaseGenresList.first.name
        : null;

    final mediaList = releaseJson['media'] as List?;
    if (mediaList == null || mediaList.isEmpty) return null;

    final resultTracks = <MusicBrainzReleaseTrack>[];

    int discIndex = 1;
    for (final media in mediaList) {
      if (media is! Map<String, dynamic>) continue;
      final positionDisc = media['position'] as int? ?? discIndex;
      discIndex++;

      final tracks = media['tracks'] as List?;
      if (tracks == null) continue;

      for (final t in tracks) {
        if (t is! Map<String, dynamic>) continue;
        final trackPosition = t['position'] as int?;
        final trackTitle = t['title'] as String? ?? 'Unknown Track';
        final trackId = t['id'] as String? ?? '';

        String? trackArtist = defaultArtist;
        final trackArtistCredit = t['artist-credit'] as List?;
        if (trackArtistCredit != null && trackArtistCredit.isNotEmpty) {
          final credit = trackArtistCredit.first as Map?;
          trackArtist = credit?['name'] as String? ?? defaultArtist;
        }

        final trackGenresList = <MusicBrainzGenre>[];
        final rec = t['recording'] as Map<String, dynamic>?;
        if (rec != null) {
          final recGenres = rec['genres'] as List?;
          if (recGenres != null) {
            for (final g in recGenres) {
              if (g is Map) {
                final name = g['name'] as String?;
                final count = g['count'] as int? ?? 0;
                if (name != null && name.isNotEmpty) {
                  trackGenresList.add(
                    MusicBrainzGenre(name: name, count: count),
                  );
                }
              }
            }
          }
        }
        if (trackGenresList.isEmpty) {
          trackGenresList.addAll(releaseGenresList);
        }

        final trackGenre = trackGenresList.isNotEmpty
            ? trackGenresList.first.name
            : defaultGenre;

        resultTracks.add(
          MusicBrainzReleaseTrack(
            position: trackPosition,
            discNumber: positionDisc,
            title: trackTitle,
            artistName: trackArtist,
            albumName: releaseTitle,
            genre: trackGenre,
            genres: trackGenresList,
            mbid: trackId,
          ),
        );
      }
    }

    return resultTracks.isNotEmpty ? resultTracks : null;
  }
}

/// Candidate release metadata returned by MusicBrainz search.
class MusicBrainzReleaseCandidate {
  final String id;
  final String title;
  final String? artist;
  final String? date;
  final int? trackCount;
  final String? status;

  const MusicBrainzReleaseCandidate({
    required this.id,
    required this.title,
    this.artist,
    this.date,
    this.trackCount,
    this.status,
  });
}
