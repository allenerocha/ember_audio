// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:drift/drift.dart';
import 'package:ember_audio/core/database/app_database.dart';

/// Shared SELECT body for track rows joined with artist, album, and artwork.
const kTracksWithDetailsSelect = '''
SELECT
  t.id, t.path, t.title, t.artist_id, t.album_id, t.music_brainz_id,
  t.duration_ms, t.format, t.source, t.remote_path,
  t.checksum, t.created_at_ms, t.delete_at_ms, t.track_number, t.disc_number,
  t.is_explicit, t.is_new, t.play_count, t.skip_count, t.bitrate, t.sample_rate,
  t.is_corrupted, t.is_favorite, t.last_played_at_ms,
  COALESCE(NULLIF(t.display_artist, ''), a.name) AS artist_name,
  a.music_brainz_id AS artist_music_brainz_id,
  al.title AS album_title,
  al.music_brainz_id AS album_music_brainz_id,
  al.year AS album_year,
  COALESCE(NULLIF(al.display_artist, ''), NULLIF(alb_a.name, ''), a.name) AS album_artist_name,
  alb_a.music_brainz_id AS album_artist_music_brainz_id,
  COALESCE(aw.source_path, alaw.source_path) AS artwork_source_path,
  COALESCE(aw.small_path, alaw.small_path) AS artwork_small_path,
  COALESCE(aw.medium_path, alaw.medium_path) AS artwork_medium_path,
  COALESCE(aw.large_path, alaw.large_path) AS artwork_large_path
FROM tracks t
LEFT JOIN artists a ON a.id = t.artist_id
LEFT JOIN albums al ON al.id = t.album_id
LEFT JOIN artists alb_a ON alb_a.id = al.artist_id
LEFT JOIN track_artworks ta ON ta.track_id = t.id AND ta.type = 3
LEFT JOIN artworks aw ON aw.id = ta.artwork_id
LEFT JOIN album_artworks ala ON ala.album_id = t.album_id
LEFT JOIN artworks alaw ON alaw.id = ala.artwork_id
''';

/// SQL predicate for unknown / missing artist rows.
const kUnknownArtistSql = '''
(
  a.name IS NULL OR a.name = '' OR LOWER(a.name) = 'unknown artist'
  OR t.artist_id IS NULL OR t.artist_id = '' OR LOWER(t.artist_id) = 'unknown'
)
''';

/// SQL predicate for unknown / missing album rows.
const kUnknownAlbumSql = '''
(
  al.title IS NULL OR al.title = '' OR LOWER(al.title) = 'unknown album'
  OR t.album_id IS NULL OR t.album_id = '' OR LOWER(t.album_id) = 'unknown'
)
''';

/// Helpers for scoped [tracksWithDetails]-shaped queries.
extension TracksWithDetailsQueries on AppDatabase {
  Set<ResultSetImplementation<dynamic, dynamic>> get _tracksWithDetailsTables =>
      {
        tracks,
        artists,
        albums,
        artworks,
        trackArtworks,
        albumArtworks,
        albumArtists,
        trackArtists,
      };

  /// Maps a custom-select row to [TracksWithDetailsResult].
  TracksWithDetailsResult mapTracksWithDetailsRow(QueryRow row) {
    return TracksWithDetailsResult(
      id: row.read<String>('id'),
      path: row.read<String>('path'),
      title: row.read<String>('title'),
      artistId: row.readNullable<String>('artist_id'),
      albumId: row.readNullable<String>('album_id'),
      musicBrainzId: row.readNullable<String>('music_brainz_id'),
      durationMs: row.read<int>('duration_ms'),
      format: row.read<String>('format'),
      source: $TracksTable.$convertersource.fromSql(row.read<int>('source')),
      remotePath: row.readNullable<String>('remote_path'),
      checksum: row.readNullable<String>('checksum'),
      createdAtMs: row.read<int>('created_at_ms'),
      deleteAtMs: row.readNullable<int>('delete_at_ms'),
      trackNumber: row.readNullable<int>('track_number'),
      discNumber: row.readNullable<int>('disc_number'),
      isExplicit: row.read<bool>('is_explicit'),
      isNew: row.read<bool>('is_new'),
      playCount: row.read<int>('play_count'),
      skipCount: row.read<int>('skip_count'),
      bitrate: row.readNullable<int>('bitrate'),
      sampleRate: row.readNullable<int>('sample_rate'),
      isCorrupted: row.read<bool>('is_corrupted'),
      isFavorite: row.read<bool>('is_favorite'),
      lastPlayedAtMs: row.readNullable<int>('last_played_at_ms'),
      artistName: row.readNullable<String>('artist_name'),
      artistMusicBrainzId: row.readNullable<String>('artist_music_brainz_id'),
      albumTitle: row.readNullable<String>('album_title'),
      albumMusicBrainzId: row.readNullable<String>('album_music_brainz_id'),
      albumYear: row.readNullable<int>('album_year'),
      albumArtistName: row.readNullable<String>('album_artist_name'),
      albumArtistMusicBrainzId: row.readNullable<String>(
        'album_artist_music_brainz_id',
      ),
      artworkSourcePath: row.readNullable<String>('artwork_source_path'),
      artworkSmallPath: row.readNullable<String>('artwork_small_path'),
      artworkMediumPath: row.readNullable<String>('artwork_medium_path'),
      artworkLargePath: row.readNullable<String>('artwork_large_path'),
    );
  }

  Selectable<TracksWithDetailsResult> selectTracksWithDetailsWhere(
    String whereClause,
    List<Variable> variables, {
    String? orderBy,
  }) {
    final orderSql = (orderBy != null && orderBy.isNotEmpty)
        ? ' ORDER BY $orderBy'
        : '';
    return customSelect(
      '$kTracksWithDetailsSelect WHERE $whereClause$orderSql',
      variables: variables,
      readsFrom: _tracksWithDetailsTables,
    ).map(mapTracksWithDetailsRow);
  }

  /// Active (non-trashed) track by id.
  Future<TracksWithDetailsResult?> getTrackWithDetailsById(String id) {
    return selectTracksWithDetailsWhere('t.id = ? AND t.delete_at_ms IS NULL', [
      Variable.withString(id),
    ]).getSingleOrNull();
  }

  /// Active tracks matching [ids], preserving caller order.
  Future<List<TracksWithDetailsResult>> getTracksWithDetailsByIds(
    List<String> ids,
  ) async {
    if (ids.isEmpty) return const [];
    const chunkSize = 400;
    final byId = <String, TracksWithDetailsResult>{};
    for (var i = 0; i < ids.length; i += chunkSize) {
      final chunk = ids.sublist(
        i,
        i + chunkSize > ids.length ? ids.length : i + chunkSize,
      );
      final placeholders = List.filled(chunk.length, '?').join(',');
      final rows = await selectTracksWithDetailsWhere(
        't.id IN ($placeholders) AND t.delete_at_ms IS NULL',
        chunk.map(Variable.withString).toList(),
      ).get();
      for (final row in rows) {
        byId[row.id] = row;
      }
    }
    final ordered = <TracksWithDetailsResult>[];
    final seen = <String>{};
    for (final id in ids) {
      final row = byId[id];
      if (row != null && seen.add(id)) {
        ordered.add(row);
      }
    }
    return ordered;
  }

  bool _isUnknownArtist(String artistName) {
    final lower = artistName.toLowerCase();
    return lower == 'unknown' || lower == 'unknown artist' || lower.isEmpty;
  }

  bool _isUnknownAlbum(String albumName) {
    final lower = albumName.toLowerCase();
    return lower == 'unknown' || lower == 'unknown album' || lower.isEmpty;
  }

  Selectable<TracksWithDetailsResult> selectTracksWithDetailsForArtist(
    String artistName,
  ) {
    if (_isUnknownArtist(artistName)) {
      return selectTracksWithDetailsWhere(
        't.delete_at_ms IS NULL AND ($kUnknownArtistSql OR alb_a.name IS NULL OR alb_a.name = \'\' OR LOWER(alb_a.name) = \'unknown artist\')',
        const [],
      );
    }

    // Resolve matching artist IDs first via indexed PK / COLLATE NOCASE lookup,
    // then gather only that artist's track IDs via indexed UNIONs before joining details.
    const sql =
        '''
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
matched_track_ids AS (
  SELECT t.id FROM tracks t
  WHERE t.delete_at_ms IS NULL AND t.artist_id IN (SELECT id FROM target_artists)
  UNION
  SELECT t.id FROM tracks t
  WHERE t.delete_at_ms IS NULL AND t.album_id IN (SELECT id FROM artist_albums)
  UNION
  SELECT ta.track_id AS id FROM track_artists ta
  JOIN tracks t ON t.id = ta.track_id
  WHERE t.delete_at_ms IS NULL AND ta.artist_id IN (SELECT id FROM target_artists)
)
$kTracksWithDetailsSelect
WHERE t.id IN (SELECT id FROM matched_track_ids)
''';
    return customSelect(
      sql,
      variables: [
        Variable.withString(artistName),
        Variable.withString(artistName),
      ],
      readsFrom: _tracksWithDetailsTables,
    ).map(mapTracksWithDetailsRow);
  }

  Selectable<TracksWithDetailsResult> selectTracksWithDetailsForAlbum(
    String artistName,
    String albumName,
  ) {
    final isUnknownArt = _isUnknownArtist(artistName);
    final isUnknownAlb = _isUnknownAlbum(albumName);

    if (isUnknownAlb) {
      final artistClause = isUnknownArt
          ? '($kUnknownArtistSql OR alb_a.name IS NULL OR alb_a.name = \'\' OR LOWER(alb_a.name) = \'unknown artist\')'
          : '(alb_a.name = ? COLLATE NOCASE OR al.artist_id = ? OR a.name = ? COLLATE NOCASE OR t.artist_id = ? '
                'OR EXISTS (SELECT 1 FROM album_artists aa JOIN artists art_sub ON art_sub.id = aa.artist_id WHERE aa.album_id = al.id AND (art_sub.name = ? COLLATE NOCASE OR art_sub.id = ?)) '
                'OR EXISTS (SELECT 1 FROM track_artists ta JOIN artists art_sub ON art_sub.id = ta.artist_id WHERE ta.track_id = t.id AND (art_sub.name = ? COLLATE NOCASE OR art_sub.id = ?)) '
                'OR al.display_artist = ? COLLATE NOCASE OR t.display_artist = ? COLLATE NOCASE)';
      final variables = isUnknownArt
          ? const <Variable>[]
          : List.generate(10, (_) => Variable.withString(artistName));
      return selectTracksWithDetailsWhere(
        't.delete_at_ms IS NULL AND $artistClause AND $kUnknownAlbumSql',
        variables,
      );
    }

    // Scope to candidate albums first via albums table, then fetch tracks via idx_tracks_album_id.
    // Match strictly by exact album ID when albumName is a known album ID so
    // same-title editions (different years or MusicBrainz Release IDs) never mix.
    if (isUnknownArt) {
      const sql =
          '''
WITH target_albums AS (
  SELECT id FROM albums WHERE id = ?
  UNION
  SELECT id FROM albums
  WHERE title = ? COLLATE NOCASE
    AND NOT EXISTS (SELECT 1 FROM albums WHERE id = ?)
)
$kTracksWithDetailsSelect
WHERE t.delete_at_ms IS NULL
  AND (t.album_id IN (SELECT id FROM target_albums) OR t.album_id = ?)
  AND ($kUnknownArtistSql OR alb_a.name IS NULL OR alb_a.name = '' OR LOWER(alb_a.name) = 'unknown artist')
''';
      return customSelect(
        sql,
        variables: [
          Variable.withString(albumName),
          Variable.withString(albumName),
          Variable.withString(albumName),
          Variable.withString(albumName),
        ],
        readsFrom: _tracksWithDetailsTables,
      ).map(mapTracksWithDetailsRow);
    }

    const sql =
        '''
WITH target_albums AS (
  SELECT id FROM albums WHERE id = ?
  UNION
  SELECT id FROM albums
  WHERE title = ? COLLATE NOCASE
    AND NOT EXISTS (SELECT 1 FROM albums WHERE id = ?)
),
target_artists AS (
  SELECT id FROM artists
  WHERE id = ? OR name = ? COLLATE NOCASE
)
$kTracksWithDetailsSelect
WHERE t.delete_at_ms IS NULL
  AND (t.album_id IN (SELECT id FROM target_albums) OR t.album_id = ?)
  AND (
    al.artist_id IN (SELECT id FROM target_artists)
    OR t.artist_id IN (SELECT id FROM target_artists)
    OR EXISTS (SELECT 1 FROM album_artists aa WHERE aa.album_id = al.id AND aa.artist_id IN (SELECT id FROM target_artists))
    OR EXISTS (SELECT 1 FROM track_artists ta WHERE ta.track_id = t.id AND ta.artist_id IN (SELECT id FROM target_artists))
    OR al.display_artist = ? COLLATE NOCASE
    OR t.display_artist = ? COLLATE NOCASE
  )
''';
    return customSelect(
      sql,
      variables: [
        Variable.withString(albumName),
        Variable.withString(albumName),
        Variable.withString(albumName),
        Variable.withString(artistName),
        Variable.withString(artistName),
        Variable.withString(albumName),
        Variable.withString(artistName),
        Variable.withString(artistName),
      ],
      readsFrom: _tracksWithDetailsTables,
    ).map(mapTracksWithDetailsRow);
  }

  Selectable<TracksWithDetailsResult> selectTracksWithDetailsForArtists(
    List<String> artistNames,
  ) {
    if (artistNames.isEmpty) {
      return selectTracksWithDetailsWhere('1 = 0', const []);
    }
    final hasUnknown = artistNames.any(_isUnknownArtist);
    final knownArtists = artistNames
        .where((a) => !_isUnknownArtist(a))
        .toList();

    final conditions = <String>[];
    final variables = <Variable>[];

    if (knownArtists.isNotEmpty) {
      final placeholders = List.filled(knownArtists.length, '?').join(', ');
      conditions.add(
        '(alb_a.name IN ($placeholders) OR al.artist_id IN ($placeholders) OR a.name IN ($placeholders) OR t.artist_id IN ($placeholders) '
        'OR al.id IN (SELECT aa.album_id FROM album_artists aa JOIN artists art_sub ON art_sub.id = aa.artist_id WHERE art_sub.name IN ($placeholders) OR art_sub.id IN ($placeholders)) '
        'OR t.id IN (SELECT ta.track_id FROM track_artists ta JOIN artists art_sub ON art_sub.id = ta.artist_id WHERE art_sub.name IN ($placeholders) OR art_sub.id IN ($placeholders)))',
      );
      for (var i = 0; i < 8; i++) {
        for (final name in knownArtists) {
          variables.add(Variable.withString(name));
        }
      }
    }

    if (hasUnknown) {
      conditions.add(
        '($kUnknownArtistSql OR alb_a.name IS NULL OR alb_a.name = \'\' OR LOWER(alb_a.name) = \'unknown artist\')',
      );
    }

    if (conditions.isEmpty) {
      return selectTracksWithDetailsWhere('1 = 0', const []);
    }

    final whereClause =
        't.delete_at_ms IS NULL AND (${conditions.join(' OR ')})';
    return selectTracksWithDetailsWhere(whereClause, variables);
  }
}
