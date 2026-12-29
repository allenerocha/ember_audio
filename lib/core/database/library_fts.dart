// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:drift/drift.dart';
import 'package:ember_audio/core/database/app_database.dart';

/// FTS5 helpers for library search.
extension LibraryFts on AppDatabase {
  /// Creates the library_fts virtual table if missing.
  Future<void> createLibraryFtsTable() async {
    await customStatement('''
      CREATE VIRTUAL TABLE IF NOT EXISTS library_fts USING fts5(
        entity_type UNINDEXED,
        entity_id UNINDEXED,
        title,
        subtitle,
        tokenize = 'unicode61'
      )
    ''');
  }

  /// Rebuilds FTS rows from current library tables.
  Future<void> rebuildLibraryFts() async {
    await createLibraryFtsTable();
    await customStatement('DELETE FROM library_fts');

    await customStatement('''
      INSERT INTO library_fts(entity_type, entity_id, title, subtitle)
      SELECT 'artist', a.id, a.name, ''
      FROM artists a
      WHERE a.id IN (
        SELECT t.artist_id FROM tracks t
        WHERE t.artist_id IS NOT NULL AND t.delete_at_ms IS NULL
        UNION
        SELECT ta.artist_id FROM track_artists ta
        JOIN tracks t ON t.id = ta.track_id
        WHERE t.delete_at_ms IS NULL
        UNION
        SELECT aa.artist_id FROM album_artists aa
        JOIN tracks t ON t.album_id = aa.album_id
        WHERE t.delete_at_ms IS NULL
      )
    ''');

    await customStatement('''
      INSERT INTO library_fts(entity_type, entity_id, title, subtitle)
      SELECT
        'album',
        al.id,
        al.title,
        COALESCE(NULLIF(al.display_artist, ''), a.name, '')
      FROM albums al
      LEFT JOIN artists a ON a.id = al.artist_id
      WHERE al.id IN (
        SELECT DISTINCT t.album_id FROM tracks t
        WHERE t.album_id IS NOT NULL AND t.delete_at_ms IS NULL
      )
    ''');

    await customStatement('''
      INSERT INTO library_fts(entity_type, entity_id, title, subtitle)
      SELECT
        'track',
        t.id,
        t.title,
        COALESCE(NULLIF(t.display_artist, ''), a.name, '') || ' ' || COALESCE(al.title, '')
      FROM tracks t
      LEFT JOIN artists a ON a.id = t.artist_id
      LEFT JOIN albums al ON al.id = t.album_id
      WHERE t.delete_at_ms IS NULL
    ''');
  }

  /// Upserts FTS rows for a track and its artist/album.
  Future<void> upsertTrackFts({
    required String trackId,
    required String title,
    required String artistName,
    required String albumTitle,
    String? artistId,
    String? albumId,
  }) async {
    await createLibraryFtsTable();
    await removeFtsEntity('track', trackId);
    await customStatement(
      'INSERT INTO library_fts(entity_type, entity_id, title, subtitle) '
      'VALUES (?, ?, ?, ?)',
      ['track', trackId, title, '$artistName $albumTitle'.trim()],
    );

    if (artistId != null && artistId.isNotEmpty && artistName.isNotEmpty) {
      await removeFtsEntity('artist', artistId);
      await customStatement(
        'INSERT INTO library_fts(entity_type, entity_id, title, subtitle) '
        'VALUES (?, ?, ?, ?)',
        ['artist', artistId, artistName, ''],
      );
    }

    if (albumId != null && albumId.isNotEmpty && albumTitle.isNotEmpty) {
      await removeFtsEntity('album', albumId);
      await customStatement(
        'INSERT INTO library_fts(entity_type, entity_id, title, subtitle) '
        'VALUES (?, ?, ?, ?)',
        ['album', albumId, albumTitle, artistName],
      );
    }
  }

  /// Bulk upserts multiple tracks into the FTS index inside a single transaction.
  ///
  /// **Purpose**: Updates the FTS5 search index efficiently without triggering
  /// $O(N^2)$ full-table scans on unindexed `entity_id` columns.
  ///
  /// For large batches (>= 200 items), rebuilds `library_fts` in a single atomic
  /// set-based SQL transaction (< 0.3s for 18,000+ tracks). For small batches,
  /// uses chunked `IN` deletes followed by inserts.
  Future<void> batchUpsertTrackFts(
    List<
      ({
        String trackId,
        String title,
        String artistName,
        String albumTitle,
        String? artistId,
        String? albumId,
      })
    >
    items,
  ) async {
    if (items.isEmpty) return;
    await createLibraryFtsTable();

    // `entity_id` is UNINDEXED in FTS5, so per-row DELETE is O(N) per row (O(N^2) total).
    // For large bulk imports, a full set-based rebuild inside a single transaction is orders of magnitude faster.
    if (items.length >= 200) {
      await transaction(() async {
        await rebuildLibraryFts();
      });
      return;
    }

    await transaction(() async {
      final trackIds = items.map((e) => e.trackId).toSet().toList();
      final artistEntries = <String, String>{};
      final albumEntries = <String, ({String title, String artistName})>{};

      for (final item in items) {
        if (item.artistId != null &&
            item.artistId!.isNotEmpty &&
            item.artistName.isNotEmpty) {
          artistEntries[item.artistId!] = item.artistName;
        }
        if (item.albumId != null &&
            item.albumId!.isNotEmpty &&
            item.albumTitle.isNotEmpty) {
          albumEntries[item.albumId!] = (
            title: item.albumTitle,
            artistName: item.artistName,
          );
        }
      }

      await _deleteFtsEntitiesBatch('track', trackIds);
      if (artistEntries.isNotEmpty) {
        await _deleteFtsEntitiesBatch('artist', artistEntries.keys.toList());
      }
      if (albumEntries.isNotEmpty) {
        await _deleteFtsEntitiesBatch('album', albumEntries.keys.toList());
      }

      for (final item in items) {
        await customStatement(
          'INSERT INTO library_fts(entity_type, entity_id, title, subtitle) '
          'VALUES (?, ?, ?, ?)',
          [
            'track',
            item.trackId,
            item.title,
            '${item.artistName} ${item.albumTitle}'.trim(),
          ],
        );
      }
      for (final entry in artistEntries.entries) {
        await customStatement(
          'INSERT INTO library_fts(entity_type, entity_id, title, subtitle) '
          'VALUES (?, ?, ?, ?)',
          ['artist', entry.key, entry.value, ''],
        );
      }
      for (final entry in albumEntries.entries) {
        await customStatement(
          'INSERT INTO library_fts(entity_type, entity_id, title, subtitle) '
          'VALUES (?, ?, ?, ?)',
          ['album', entry.key, entry.value.title, entry.value.artistName],
        );
      }
    });
  }

  Future<void> _deleteFtsEntitiesBatch(
    String entityType,
    List<String> entityIds,
  ) async {
    if (entityIds.isEmpty) return;
    const chunkSize = 300;
    for (var i = 0; i < entityIds.length; i += chunkSize) {
      final chunk = entityIds.sublist(
        i,
        (i + chunkSize).clamp(0, entityIds.length),
      );
      final placeholders = List.filled(chunk.length, '?').join(', ');
      await customStatement(
        'DELETE FROM library_fts WHERE entity_type = ? AND entity_id IN ($placeholders)',
        [entityType, ...chunk],
      );
    }
  }

  /// Removes an FTS row for [entityType] + [entityId].
  Future<void> removeFtsEntity(String entityType, String entityId) async {
    await customStatement(
      'DELETE FROM library_fts WHERE entity_type = ? AND entity_id = ?',
      [entityType, entityId],
    );
  }

  /// Removes FTS rows for the given track ids in batches.
  Future<void> removeTracksFts(Iterable<String> trackIds) async {
    final ids = trackIds.toList();
    if (ids.isEmpty) return;
    const chunkSize = 300;
    for (var i = 0; i < ids.length; i += chunkSize) {
      final chunk = ids.sublist(i, (i + chunkSize).clamp(0, ids.length));
      final placeholders = List.filled(chunk.length, '?').join(', ');
      await customStatement(
        'DELETE FROM library_fts WHERE entity_type = ? AND entity_id IN ($placeholders)',
        ['track', ...chunk],
      );
    }
  }

  /// Escapes a user query into an FTS5 MATCH expression (prefix tokens).
  ///
  /// When [titleOnly] is true, restricts matches to the `title` column so
  /// entities match only by their own name/title rather than `subtitle`.
  String buildFtsMatchQuery(String raw, {bool titleOnly = false}) {
    final tokens = raw
        .trim()
        .split(RegExp(r'\s+'))
        .map((t) => t.replaceAll(RegExp(r'[^\w\u00C0-\u024F]+'), ''))
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.isEmpty) return '';
    if (titleOnly) {
      return tokens.map((t) => 'title : $t*').join(' ');
    }
    // Unquoted prefix tokens: Alpha* Artist*
    return tokens.map((t) => '$t*').join(' ');
  }

  /// Runs FTS MATCH and returns deduplicated entity_type / entity_id pairs.
  Future<List<({String entityType, String entityId})>> searchLibraryFts(
    String query, {
    int limit = 50,
    bool titleOnly = false,
  }) async {
    final match = buildFtsMatchQuery(query, titleOnly: titleOnly);
    if (match.isEmpty) return const [];

    final rows = await customSelect(
      '''
      SELECT DISTINCT entity_type, entity_id
      FROM library_fts
      WHERE library_fts MATCH ?
      LIMIT ?
      ''',
      variables: [Variable.withString(match), Variable.withInt(limit)],
    ).get();

    return rows
        .map(
          (r) => (
            entityType: r.read<String>('entity_type'),
            entityId: r.read<String>('entity_id'),
          ),
        )
        .toList();
  }
}
