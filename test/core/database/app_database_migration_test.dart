// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/database/library_fts.dart';
import 'package:ember_audio/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('AppDatabase.addColumnIfDoesNotExist', () {
    test('skips safely when column already exists', () async {
      final migrator = db.createMigrator();
      final table = db.tracks;
      final column = db.tracks.lastPlayedAtMs;

      // Verify column exists in the initialized schema
      final columns = await db
          .customSelect("PRAGMA table_info('${table.actualTableName}')")
          .get();
      expect(columns.any((r) => r.read<String>('name') == column.name), isTrue);

      // Calling addColumnIfDoesNotExist on an existing column must complete without error
      await expectLater(
        db.addColumnIfDoesNotExist(migrator, table, column),
        completes,
      );
    });

    test('adds column when column does not exist', () async {
      final migrator = db.createMigrator();

      // Drop a column using SQLite 3.35+ DROP COLUMN syntax to simulate a legacy schema
      await db.customStatement(
        'ALTER TABLE tracks DROP COLUMN last_played_at_ms;',
      );

      // Verify column is gone
      final beforeColumns = await db
          .customSelect("PRAGMA table_info('${db.tracks.actualTableName}')")
          .get();
      expect(
        beforeColumns.any(
          (r) => r.read<String>('name') == db.tracks.lastPlayedAtMs.name,
        ),
        isFalse,
      );

      // Call addColumnIfDoesNotExist to add it
      await db.addColumnIfDoesNotExist(
        migrator,
        db.tracks,
        db.tracks.lastPlayedAtMs,
      );

      // Verify column now exists
      final afterColumns = await db
          .customSelect("PRAGMA table_info('${db.tracks.actualTableName}')")
          .get();
      expect(
        afterColumns.any(
          (r) => r.read<String>('name') == db.tracks.lastPlayedAtMs.name,
        ),
        isTrue,
      );

      // Verify calling it again is idempotent and doesn't fail
      await expectLater(
        db.addColumnIfDoesNotExist(
          migrator,
          db.tracks,
          db.tracks.lastPlayedAtMs,
        ),
        completes,
      );
    });
  });

  group('TrackArtworks PictureType support', () {
    test(
      'supports both front cover and back cover for the same track',
      () async {
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'track_1',
                path: '/path/song.mp3',
                title: 'Song 1',
                format: 'mp3',
                source: TrackSource.local,
                createdAtMs: 1000,
              ),
            );

        await db
            .into(db.artworks)
            .insert(
              ArtworksCompanion.insert(
                id: 'art_front',
                sourcePath: '/path/front.jpg',
                createdAtMs: 1000,
              ),
            );

        await db
            .into(db.artworks)
            .insert(
              ArtworksCompanion.insert(
                id: 'art_back',
                sourcePath: '/path/back.jpg',
                createdAtMs: 1000,
              ),
            );

        // Insert front cover (PictureType.coverFront = 3)
        await db
            .into(db.trackArtworks)
            .insert(
              TrackArtworksCompanion.insert(
                trackId: 'track_1',
                artworkId: 'art_front',
                type: const Value(PictureType.coverFront),
              ),
            );

        // Insert back cover (PictureType.coverBack = 4)
        await db
            .into(db.trackArtworks)
            .insert(
              TrackArtworksCompanion.insert(
                trackId: 'track_1',
                artworkId: 'art_back',
                type: const Value(PictureType.coverBack),
              ),
            );

        // Query front cover specifically
        final frontArt = await db.getTrackArtwork(
          'track_1',
          type: PictureType.coverFront,
        );
        expect(frontArt, isNotNull);
        expect(frontArt!.id, equals('art_front'));

        // Query back cover specifically
        final backArt = await db.getTrackArtwork(
          'track_1',
          type: PictureType.coverBack,
        );
        expect(backArt, isNotNull);
        expect(backArt!.id, equals('art_back'));

        // Query all track artworks mapped by PictureType
        final allArt = await db.getTrackArtworks('track_1');
        expect(allArt.length, equals(2));
        expect(allArt[PictureType.coverFront]?.id, equals('art_front'));
        expect(allArt[PictureType.coverBack]?.id, equals('art_back'));
      },
    );

    test(
      'migrates legacy track_artworks to include type column and composite primary key',
      () async {
        await db.customStatement('DROP TABLE track_artworks');
        await db.customStatement('''
        CREATE TABLE track_artworks (
          track_id TEXT NOT NULL PRIMARY KEY REFERENCES tracks(id) ON DELETE CASCADE,
          artwork_id TEXT NOT NULL REFERENCES artworks(id) ON DELETE NO ACTION
        )
      ''');
        await db.customStatement('''
        INSERT INTO track_artworks (track_id, artwork_id) VALUES ('track_legacy', 'art_front')
      ''');

        // Execute migration 49 logic
        await db.customStatement('''
        CREATE TABLE track_artworks_new (
          track_id TEXT NOT NULL REFERENCES tracks(id) ON DELETE CASCADE,
          artwork_id TEXT NOT NULL REFERENCES artworks(id) ON DELETE NO ACTION,
          type INTEGER NOT NULL DEFAULT 3,
          PRIMARY KEY (track_id, type)
        )
      ''');
        await db.customStatement('''
        INSERT OR IGNORE INTO track_artworks_new (track_id, artwork_id, type)
        SELECT track_id, artwork_id, 3 FROM track_artworks
      ''');
        await db.customStatement('DROP TABLE track_artworks');
        await db.customStatement(
          'ALTER TABLE track_artworks_new RENAME TO track_artworks',
        );
        await db.customStatement(
          'CREATE INDEX IF NOT EXISTS idx_track_artworks_track_id ON track_artworks(track_id);',
        );

        // Verify migrated data has type = 3
        final rows = await db
            .customSelect(
              'SELECT track_id, artwork_id, type FROM track_artworks WHERE track_id = ?',
              variables: [Variable.withString('track_legacy')],
            )
            .get();
        expect(rows.length, equals(1));
        expect(rows.first.read<int>('type'), equals(3));

        // Verify we can now insert back cover (type = 4) for the same track without PK conflict
        await db.customStatement(
          'INSERT INTO track_artworks (track_id, artwork_id, type) VALUES (?, ?, ?)',
          ['track_legacy', 'art_back', 4],
        );
        final updatedRows = await db
            .customSelect(
              'SELECT track_id, artwork_id, type FROM track_artworks WHERE track_id = ? ORDER BY type ASC',
              variables: [Variable.withString('track_legacy')],
            )
            .get();
        expect(updatedRows.length, equals(2));
        expect(updatedRows[0].read<int>('type'), equals(3));
        expect(updatedRows[1].read<int>('type'), equals(4));
      },
    );
  });

  group('beforeOpen explicit track detection', () {
    test(
      'updates explicit tracks when opened on creation or upgrade',
      () async {
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'track_explicit_1',
                path: '/path/song_explicit.mp3',
                title: 'Song Title (Explicit)',
                format: 'mp3',
                source: TrackSource.local,
                createdAtMs: 1000,
                isExplicit: const Value(false),
              ),
            );

        await db.migration.beforeOpen?.call(const OpeningDetails(null, 49));

        final track = await (db.select(
          db.tracks,
        )..where((t) => t.id.equals('track_explicit_1'))).getSingle();
        expect(track.isExplicit, isTrue);
      },
    );

    test('skips update when neither created nor upgraded', () async {
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_explicit_2',
              path: '/path/song_explicit_2.mp3',
              title: 'Song Title 2 (Explicit)',
              format: 'mp3',
              source: TrackSource.local,
              createdAtMs: 1000,
              isExplicit: const Value(false),
            ),
          );

      await db.migration.beforeOpen?.call(const OpeningDetails(49, 49));

      final track = await (db.select(
        db.tracks,
      )..where((t) => t.id.equals('track_explicit_2'))).getSingle();
      expect(track.isExplicit, isFalse);
    });
  });

  group('PlayerSettings orientationLock schema v59', () {
    test('defaults to OrientationLock.system and persists updates', () async {
      final repo = SettingsRepositoryImpl(db);
      final initial = (await repo.getSettings()).dataOrNull;
      expect(initial, isNotNull);
      expect(initial!.orientationLock, equals(OrientationLock.system));

      final updated = initial.copyWith(
        orientationLock: OrientationLock.portrait,
      );
      await repo.updateSettings(updated);

      final reloaded = (await repo.getSettings()).dataOrNull;
      expect(reloaded, isNotNull);
      expect(reloaded!.orientationLock, equals(OrientationLock.portrait));
    });

    test('adds orientation_lock column idempotently during upgrade', () async {
      final migrator = db.createMigrator();
      await db.customStatement(
        'ALTER TABLE player_settings DROP COLUMN orientation_lock;',
      );

      await db.addColumnIfDoesNotExist(
        migrator,
        db.playerSettings,
        db.playerSettings.orientationLock as GeneratedColumn<Object>,
      );

      final columns = await db
          .customSelect(
            "PRAGMA table_info('${db.playerSettings.actualTableName}')",
          )
          .get();
      expect(
        columns.any(
          (r) =>
              r.read<String>('name') == db.playerSettings.orientationLock.name,
        ),
        isTrue,
      );
    });
  });

  group('PlayerSettings downloadStorageLimit schema v60', () {
    test(
      'defaults to DownloadStorageLimit.unlimited and persists updates',
      () async {
        final repo = SettingsRepositoryImpl(db);
        final initial = (await repo.getSettings()).dataOrNull;
        expect(initial, isNotNull);
        expect(
          initial!.downloadStorageLimit,
          equals(DownloadStorageLimit.unlimited),
        );

        final updated = initial.copyWith(
          downloadStorageLimit: DownloadStorageLimit.tenGb,
        );
        await repo.updateSettings(updated);

        final reloaded = (await repo.getSettings()).dataOrNull;
        expect(reloaded, isNotNull);
        expect(
          reloaded!.downloadStorageLimit,
          equals(DownloadStorageLimit.tenGb),
        );
      },
    );

    test(
      'adds download_storage_limit column idempotently during upgrade',
      () async {
        final migrator = db.createMigrator();
        await db.customStatement(
          'ALTER TABLE player_settings DROP COLUMN download_storage_limit;',
        );

        await db.addColumnIfDoesNotExist(
          migrator,
          db.playerSettings,
          db.playerSettings.downloadStorageLimit as GeneratedColumn<Object>,
        );

        final columns = await db
            .customSelect(
              "PRAGMA table_info('${db.playerSettings.actualTableName}')",
            )
            .get();
        expect(
          columns.any(
            (r) =>
                r.read<String>('name') ==
                db.playerSettings.downloadStorageLimit.name,
          ),
          isTrue,
        );
      },
    );
  });

  group('deduplicateDownloadedRemoteTracks schema v61', () {
    test(
      'merges duplicate remote rows into local downloaded rows and preserves playlists, stats, and FTS',
      () async {
        await db
            .into(db.remoteServers)
            .insert(
              RemoteServersCompanion.insert(
                id: 'srv_sub',
                name: 'Navidrome',
                host: 'http://127.0.0.1:4533',
                username: 'user',
                createdAtMs: 1000,
                serverType: const Value(ServerType.subsonic),
              ),
            );

        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'local_hikage',
                path: '/docs/library/local_hikage.flac',
                title: 'Hikage',
                format: 'flac',
                source: TrackSource.local,
                remotePath: const Value('id:6S49l2W96baxDN7yLaCmYc.flac'),
                createdAtMs: 1000,
                playCount: const Value(2),
                skipCount: const Value(1),
                isFavorite: const Value(false),
                lastPlayedAtMs: const Value(2000),
              ),
            );

        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'remote_hikage',
                path: 'remote://srv_sub/id:6S49l2W96baxDN7yLaCmYc.flac',
                title: 'Hikage',
                format: 'flac',
                source: TrackSource.remote,
                remotePath: const Value('id:6S49l2W96baxDN7yLaCmYc.flac'),
                createdAtMs: 3000,
                playCount: const Value(5),
                skipCount: const Value(0),
                isFavorite: const Value(true),
                isExplicit: const Value(true),
                lastPlayedAtMs: const Value(4000),
              ),
            );

        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'remote_only',
                path: 'remote://srv_sub/id:otherSong.flac',
                title: 'Remote Only Song',
                format: 'flac',
                source: TrackSource.remote,
                remotePath: const Value('id:otherSong.flac'),
                createdAtMs: 3000,
              ),
            );

        // Playlist 1 has only the remote duplicate (must be repointed to local).
        // Playlist 2 has both local and remote (must deduplicate to 1 row).
        await db
            .into(db.playlists)
            .insert(
              PlaylistsCompanion.insert(
                id: 'pl_1',
                name: 'Playlist 1',
                createdAtMs: 1000,
                updatedAtMs: 1000,
              ),
            );
        await db
            .into(db.playlists)
            .insert(
              PlaylistsCompanion.insert(
                id: 'pl_2',
                name: 'Playlist 2',
                createdAtMs: 1000,
                updatedAtMs: 1000,
              ),
            );
        await db
            .into(db.playlistItems)
            .insert(
              PlaylistItemsCompanion.insert(
                id: 'pi_1',
                playlistId: 'pl_1',
                trackId: 'remote_hikage',
                position: 0,
              ),
            );
        await db
            .into(db.playlistItems)
            .insert(
              PlaylistItemsCompanion.insert(
                id: 'pi_2a',
                playlistId: 'pl_2',
                trackId: 'local_hikage',
                position: 0,
              ),
            );
        await db
            .into(db.playlistItems)
            .insert(
              PlaylistItemsCompanion.insert(
                id: 'pi_2b',
                playlistId: 'pl_2',
                trackId: 'remote_hikage',
                position: 1,
              ),
            );

        await db.upsertTrackFts(
          trackId: 'local_hikage',
          title: 'Hikage',
          artistName: '宇宙ネコ子',
          albumTitle: '日の当たる場所にきてよ',
        );
        await db.upsertTrackFts(
          trackId: 'remote_hikage',
          title: 'Hikage',
          artistName: '宇宙ネコ子',
          albumTitle: '日の当たる場所にきてよ',
        );

        final removedCount = await db.deduplicateDownloadedRemoteTracks();
        expect(removedCount, equals(1));

        final remainingTracks = await db.select(db.tracks).get();
        expect(
          remainingTracks.map((t) => t.id).toSet(),
          equals({'local_hikage', 'remote_only'}),
        );

        final mergedLocal = remainingTracks.firstWhere(
          (t) => t.id == 'local_hikage',
        );
        expect(mergedLocal.playCount, equals(5));
        expect(mergedLocal.skipCount, equals(1));
        expect(mergedLocal.isFavorite, isTrue);
        expect(mergedLocal.isExplicit, isTrue);
        expect(mergedLocal.lastPlayedAtMs, equals(4000));

        final pl1Items = await (db.select(
          db.playlistItems,
        )..where((pi) => pi.playlistId.equals('pl_1'))).get();
        expect(pl1Items.length, equals(1));
        expect(pl1Items.first.trackId, equals('local_hikage'));

        final pl2Items = await (db.select(
          db.playlistItems,
        )..where((pi) => pi.playlistId.equals('pl_2'))).get();
        expect(pl2Items.length, equals(1));
        expect(pl2Items.first.trackId, equals('local_hikage'));

        final ftsRows = await db
            .customSelect(
              "SELECT entity_id FROM library_fts WHERE entity_type = 'track'",
            )
            .get();
        expect(
          ftsRows.map((r) => r.read<String>('entity_id')).toList(),
          equals(['local_hikage']),
        );
      },
    );

    test(
      'matches canonical Subsonic/Plex IDs across format extensions and guards multi-server collisions',
      () async {
        await db
            .into(db.remoteServers)
            .insert(
              RemoteServersCompanion.insert(
                id: 'plex_1',
                name: 'Plex 1',
                host: 'http://127.0.0.1:32400',
                username: 'u1',
                createdAtMs: 1000,
                serverType: const Value(ServerType.plex),
              ),
            );
        await db
            .into(db.remoteServers)
            .insert(
              RemoteServersCompanion.insert(
                id: 'plex_2',
                name: 'Plex 2',
                host: 'http://127.0.0.2:32400',
                username: 'u2',
                createdAtMs: 1000,
                serverType: const Value(ServerType.plex),
              ),
            );

        // Transcoded local .mp3 matching remote .flac with same title -> should merge
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'local_plex_101',
                path: '/docs/library/local_plex_101.mp3',
                title: 'Same Song',
                format: 'mp3',
                source: TrackSource.local,
                remotePath: const Value('item:101.mp3'),
                createdAtMs: 1000,
              ),
            );
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'remote_plex_101',
                path: 'remote://plex_1/item:101.flac',
                title: 'Same Song',
                format: 'flac',
                source: TrackSource.remote,
                remotePath: const Value('item:101.flac'),
                createdAtMs: 2000,
              ),
            );

        // Different Plex server happened to reuse item:101 for a different song -> must NOT merge
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'remote_plex2_101',
                path: 'remote://plex_2/item:101.flac',
                title: 'Completely Different Song',
                format: 'flac',
                source: TrackSource.remote,
                remotePath: const Value('item:101.flac'),
                createdAtMs: 2000,
              ),
            );

        final removedCount = await db.deduplicateDownloadedRemoteTracks();
        expect(removedCount, equals(1));

        final remainingIds = (await db.select(db.tracks).get())
            .map((t) => t.id)
            .toSet();
        expect(remainingIds, equals({'local_plex_101', 'remote_plex2_101'}));
      },
    );
  });

  group('PlayerSettings rssPreferSkipRewindControls migration', () {
    test('defaults to true and persists updates', () async {
      final repo = SettingsRepositoryImpl(db);
      final initial = await repo.getSettings();
      final settings = initial.fold(
        onFailure: (f) => fail(f.message),
        onSuccess: (s) => s,
      );
      expect(settings.rssPreferSkipRewindControls, isTrue);

      final updated = await repo.updateSettings(
        settings.copyWith(rssPreferSkipRewindControls: false),
      );
      expect(
        updated.fold(
          onFailure: (f) => fail(f.message),
          onSuccess: (s) => s.rssPreferSkipRewindControls,
        ),
        isFalse,
      );

      final reloaded = await repo.getSettings();
      expect(
        reloaded.fold(
          onFailure: (f) => fail(f.message),
          onSuccess: (s) => s.rssPreferSkipRewindControls,
        ),
        isFalse,
      );
    });

    test(
      'adds rss_prefer_skip_rewind_controls column with default true when missing',
      () async {
        final migrator = db.createMigrator();
        await db.customStatement(
          'ALTER TABLE player_settings DROP COLUMN rss_prefer_skip_rewind_controls;',
        );

        await db.addColumnIfDoesNotExist(
          migrator,
          db.playerSettings,
          db.playerSettings.rssPreferSkipRewindControls
              as GeneratedColumn<Object>,
        );

        final repo = SettingsRepositoryImpl(db);
        final result = await repo.getSettings();
        expect(
          result.fold(
            onFailure: (f) => fail(f.message),
            onSuccess: (s) => s.rssPreferSkipRewindControls,
          ),
          isTrue,
        );
      },
    );
  });

  group('Album year & MusicBrainz Release ID migration (v63)', () {
    test(
      'splits multi-year album into distinct albums with per-edition artwork and album_artists',
      () async {
        await db
            .into(db.artists)
            .insert(
              ArtistsCompanion.insert(id: 'art_nin', name: 'Nine Inch Nails'),
            );
        await db
            .into(db.albums)
            .insert(
              AlbumsCompanion.insert(
                id: 'alb_wt',
                title: 'With Teeth',
                artistId: const Value('art_nin'),
                displayArtist: const Value('Nine Inch Nails'),
              ),
            );
        await db
            .into(db.albumArtists)
            .insert(
              AlbumArtistsCompanion.insert(
                albumId: 'alb_wt',
                artistId: 'art_nin',
              ),
            );
        await db
            .into(db.artworks)
            .insert(
              ArtworksCompanion.insert(
                id: 'aw_2005',
                sourcePath: '/art/wt_2005.jpg',
                createdAtMs: 1000,
              ),
            );
        await db
            .into(db.artworks)
            .insert(
              ArtworksCompanion.insert(
                id: 'aw_2019',
                sourcePath: '/art/wt_2019.jpg',
                createdAtMs: 2000,
              ),
            );

        for (var i = 1; i <= 2; i++) {
          final id = 'tr_2005_$i';
          await db
              .into(db.tracks)
              .insert(
                TracksCompanion.insert(
                  id: id,
                  path: '/music/$id.flac',
                  title: 'Track $i',
                  format: 'flac',
                  source: TrackSource.remote,
                  createdAtMs: 1000,
                  artistId: const Value('art_nin'),
                  albumId: const Value('alb_wt'),
                ),
              );
          await db
              .into(db.trackTags)
              .insert(
                TrackTagsCompanion.insert(
                  trackId: id,
                  tagTypeId: 'YEAR',
                  value: '2005',
                ),
              );
          await db
              .into(db.trackArtworks)
              .insert(
                TrackArtworksCompanion.insert(
                  trackId: id,
                  artworkId: 'aw_2005',
                  type: const Value(PictureType.coverFront),
                ),
              );
        }

        for (var i = 1; i <= 3; i++) {
          final id = 'tr_2019_$i';
          await db
              .into(db.tracks)
              .insert(
                TracksCompanion.insert(
                  id: id,
                  path: '/music/$id.flac',
                  title: 'Track $i',
                  format: 'flac',
                  source: TrackSource.remote,
                  createdAtMs: 2000,
                  artistId: const Value('art_nin'),
                  albumId: const Value('alb_wt'),
                ),
              );
          await db
              .into(db.trackTags)
              .insert(
                TrackTagsCompanion.insert(
                  trackId: id,
                  tagTypeId: 'YEAR',
                  value: '2019',
                ),
              );
          await db
              .into(db.trackArtworks)
              .insert(
                TrackArtworksCompanion.insert(
                  trackId: id,
                  artworkId: 'aw_2019',
                  type: const Value(PictureType.coverFront),
                ),
              );
        }

        await db.migrateAlbumsByYearAndMusicBrainzId();

        final albums =
            await (db.select(db.albums)
                  ..where((a) => a.title.equals('With Teeth'))
                  ..orderBy([(a) => OrderingTerm.asc(a.year)]))
                .get();
        expect(albums.length, equals(2));
        expect(albums.map((a) => a.year).toList(), equals([2005, 2019]));

        final alb2005 = albums[0];
        final alb2019 = albums[1];

        final tracks2005 = await (db.select(
          db.tracks,
        )..where((t) => t.albumId.equals(alb2005.id))).get();
        final tracks2019 = await (db.select(
          db.tracks,
        )..where((t) => t.albumId.equals(alb2019.id))).get();
        expect(tracks2005.map((t) => t.id).toSet(), {'tr_2005_1', 'tr_2005_2'});
        expect(tracks2019.map((t) => t.id).toSet(), {
          'tr_2019_1',
          'tr_2019_2',
          'tr_2019_3',
        });

        final art2005 = await (db.select(
          db.albumArtworks,
        )..where((aa) => aa.albumId.equals(alb2005.id))).getSingle();
        final art2019 = await (db.select(
          db.albumArtworks,
        )..where((aa) => aa.albumId.equals(alb2019.id))).getSingle();
        expect(art2005.artworkId, equals('aw_2005'));
        expect(art2019.artworkId, equals('aw_2019'));

        final links2005 = await (db.select(
          db.albumArtists,
        )..where((aa) => aa.albumId.equals(alb2005.id))).get();
        final links2019 = await (db.select(
          db.albumArtists,
        )..where((aa) => aa.albumId.equals(alb2019.id))).get();
        expect(links2005.map((l) => l.artistId), ['art_nin']);
        expect(links2019.map((l) => l.artistId), ['art_nin']);
      },
    );

    test(
      'splits same-year album with conflicting MB Release IDs while keeping partial-MBID albums unified',
      () async {
        await db
            .into(db.artists)
            .insert(
              ArtistsCompanion.insert(id: 'art_soad', name: 'System of a Down'),
            );
        // 1. Partially downloaded album (Toxicity): track 1 has MBID, track 2 has null -> stays 1 album
        await db
            .into(db.albums)
            .insert(
              AlbumsCompanion.insert(
                id: 'alb_tox',
                title: 'Toxicity',
                artistId: const Value('art_soad'),
              ),
            );
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'tox_1',
                path: '/local/tox_1.flac',
                title: 'Chop Suey!',
                format: 'flac',
                source: TrackSource.local,
                createdAtMs: 1000,
                artistId: const Value('art_soad'),
                albumId: const Value('alb_tox'),
              ),
            );
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'tox_2',
                path: 'remote://srv/id:2.flac',
                title: 'Prison Song',
                format: 'flac',
                source: TrackSource.remote,
                createdAtMs: 1000,
                artistId: const Value('art_soad'),
                albumId: const Value('alb_tox'),
              ),
            );
        await db
            .into(db.trackTags)
            .insert(
              TrackTagsCompanion.insert(
                trackId: 'tox_1',
                tagTypeId: 'YEAR',
                value: '2001',
              ),
            );
        await db
            .into(db.trackTags)
            .insert(
              TrackTagsCompanion.insert(
                trackId: 'tox_1',
                tagTypeId: 'MUSICBRAINZ_ALBUMID',
                value: '6ccd6705-2f8e-4394-a2c7-68c7ec20fcb2',
              ),
            );
        await db
            .into(db.trackTags)
            .insert(
              TrackTagsCompanion.insert(
                trackId: 'tox_2',
                tagTypeId: 'YEAR',
                value: '2001',
              ),
            );

        // 2. Conflicting MB Release IDs in the same year -> splits into 2 albums
        await db
            .into(db.albums)
            .insert(
              AlbumsCompanion.insert(
                id: 'alb_conflict',
                title: 'Special Release',
                artistId: const Value('art_soad'),
              ),
            );
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'conf_1',
                path: '/local/conf_1.flac',
                title: 'Track A',
                format: 'flac',
                source: TrackSource.local,
                createdAtMs: 1000,
                artistId: const Value('art_soad'),
                albumId: const Value('alb_conflict'),
              ),
            );
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'conf_2',
                path: '/local/conf_2.flac',
                title: 'Track B',
                format: 'flac',
                source: TrackSource.local,
                createdAtMs: 1000,
                artistId: const Value('art_soad'),
                albumId: const Value('alb_conflict'),
              ),
            );
        await db
            .into(db.trackTags)
            .insert(
              TrackTagsCompanion.insert(
                trackId: 'conf_1',
                tagTypeId: 'YEAR',
                value: '2005',
              ),
            );
        await db
            .into(db.trackTags)
            .insert(
              TrackTagsCompanion.insert(
                trackId: 'conf_1',
                tagTypeId: 'MUSICBRAINZ_ALBUMID',
                value: '11111111-1111-1111-1111-111111111111',
              ),
            );
        await db
            .into(db.trackTags)
            .insert(
              TrackTagsCompanion.insert(
                trackId: 'conf_2',
                tagTypeId: 'YEAR',
                value: '2005',
              ),
            );
        await db
            .into(db.trackTags)
            .insert(
              TrackTagsCompanion.insert(
                trackId: 'conf_2',
                tagTypeId: 'MUSICBRAINZ_ALBUMID',
                value: '22222222-2222-2222-2222-222222222222',
              ),
            );

        // 3. Remaster with YEAR=2014 and ORIGINALDATE=1973-11 -> prefers 2014
        await db
            .into(db.albums)
            .insert(
              AlbumsCompanion.insert(
                id: 'alb_remaster',
                title: 'Remaster Album',
                artistId: const Value('art_soad'),
              ),
            );
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'rem_1',
                path: '/local/rem_1.flac',
                title: 'Track R',
                format: 'flac',
                source: TrackSource.local,
                createdAtMs: 1000,
                artistId: const Value('art_soad'),
                albumId: const Value('alb_remaster'),
              ),
            );
        await db
            .into(db.trackTags)
            .insert(
              TrackTagsCompanion.insert(
                trackId: 'rem_1',
                tagTypeId: 'YEAR',
                value: '2014',
              ),
            );
        await db
            .into(db.trackTags)
            .insert(
              TrackTagsCompanion.insert(
                trackId: 'rem_1',
                tagTypeId: 'ORIGINALDATE',
                value: '1973-11',
              ),
            );

        // 4. Legacy exact duplicates (same title, artist, year, compatible MBID) -> merged
        await db
            .into(db.albums)
            .insert(
              AlbumsCompanion.insert(
                id: 'alb_dup_1',
                title: 'Legacy Dup',
                artistId: const Value('art_soad'),
              ),
            );
        await db
            .into(db.albums)
            .insert(
              AlbumsCompanion.insert(
                id: 'alb_dup_2',
                title: 'Legacy Dup',
                artistId: const Value('art_soad'),
              ),
            );
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'dup_1',
                path: '/local/dup_1.flac',
                title: 'Dup 1',
                format: 'flac',
                source: TrackSource.remote,
                createdAtMs: 1000,
                artistId: const Value('art_soad'),
                albumId: const Value('alb_dup_1'),
              ),
            );
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'dup_2',
                path: '/local/dup_2.flac',
                title: 'Dup 2',
                format: 'flac',
                source: TrackSource.local,
                createdAtMs: 1000,
                artistId: const Value('art_soad'),
                albumId: const Value('alb_dup_2'),
              ),
            );
        await db
            .into(db.trackTags)
            .insert(
              TrackTagsCompanion.insert(
                trackId: 'dup_1',
                tagTypeId: 'YEAR',
                value: '2020',
              ),
            );
        await db
            .into(db.trackTags)
            .insert(
              TrackTagsCompanion.insert(
                trackId: 'dup_2',
                tagTypeId: 'YEAR',
                value: '2020',
              ),
            );
        await db
            .into(db.trackTags)
            .insert(
              TrackTagsCompanion.insert(
                trackId: 'dup_2',
                tagTypeId: 'MUSICBRAINZ_ALBUMID',
                value: '33333333-3333-3333-3333-333333333333',
              ),
            );

        await db.migrateAlbumsByYearAndMusicBrainzId();

        final toxAlbums = await (db.select(
          db.albums,
        )..where((a) => a.title.equals('Toxicity'))).get();
        expect(toxAlbums.length, equals(1));
        expect(toxAlbums.first.year, equals(2001));
        expect(
          toxAlbums.first.musicBrainzId,
          equals('6ccd6705-2f8e-4394-a2c7-68c7ec20fcb2'),
        );

        final conflictAlbums = await (db.select(
          db.albums,
        )..where((a) => a.title.equals('Special Release'))).get();
        expect(conflictAlbums.length, equals(2));
        expect(
          conflictAlbums.map((a) => a.musicBrainzId).toSet(),
          equals({
            '11111111-1111-1111-1111-111111111111',
            '22222222-2222-2222-2222-222222222222',
          }),
        );

        final remasterAlbum = await (db.select(
          db.albums,
        )..where((a) => a.id.equals('alb_remaster'))).getSingle();
        expect(remasterAlbum.year, equals(2014));

        final dupAlbums = await (db.select(
          db.albums,
        )..where((a) => a.title.equals('Legacy Dup'))).get();
        expect(dupAlbums.length, equals(1));
        expect(dupAlbums.first.year, equals(2020));
        expect(
          dupAlbums.first.musicBrainzId,
          equals('33333333-3333-3333-3333-333333333333'),
        );
        final dupTracks = await (db.select(
          db.tracks,
        )..where((t) => t.albumId.equals(dupAlbums.first.id))).get();
        expect(dupTracks.length, equals(2));
      },
    );

    test(
      'migrates temporary copy of databases/ember_audio.sqlite cleanly when present',
      () async {
        final sourceDbFile = File('databases/ember_audio.sqlite');
        if (!sourceDbFile.existsSync()) return;

        final tempDir = await Directory.systemTemp.createTemp('ember_mig_v63_');
        final copyFile = File('${tempDir.path}/ember_audio_copy.sqlite');
        await sourceDbFile.copy(copyFile.path);
        final copyDb = AppDatabase(NativeDatabase(copyFile));
        try {
          // Opening copyDb automatically triggers onUpgrade to v63!
          final wtAlbums =
              await (copyDb.select(copyDb.albums)
                    ..where((a) => a.title.equals('With Teeth'))
                    ..orderBy([(a) => OrderingTerm.asc(a.year)]))
                  .get();
          expect(wtAlbums.length, equals(2));
          expect(wtAlbums.map((a) => a.year).toList(), equals([2005, 2019]));

          final wt2005Tracks = await (copyDb.select(
            copyDb.tracks,
          )..where((t) => t.albumId.equals(wtAlbums[0].id))).get();
          final wt2019Tracks = await (copyDb.select(
            copyDb.tracks,
          )..where((t) => t.albumId.equals(wtAlbums[1].id))).get();
          expect(wt2005Tracks.length, equals(13));
          expect(wt2019Tracks.length, equals(14));

          final sbsAlbums =
              await (copyDb.select(copyDb.albums)
                    ..where((a) => a.title.equals('Sabbath Bloody Sabbath'))
                    ..orderBy([(a) => OrderingTerm.asc(a.year)]))
                  .get();
          expect(sbsAlbums.length, equals(2));
          expect(sbsAlbums.map((a) => a.year).toList(), equals([1986, 2014]));

          final toxAlbums = await (copyDb.select(
            copyDb.albums,
          )..where((a) => a.title.equals('Toxicity'))).get();
          expect(toxAlbums.length, equals(1));
          expect(toxAlbums.first.year, equals(2001));
          final toxTracks = await (copyDb.select(
            copyDb.tracks,
          )..where((t) => t.albumId.equals(toxAlbums.first.id))).get();
          expect(toxTracks.length, equals(15));

          final etazhiAlbums = await (copyDb.select(
            copyDb.albums,
          )..where((a) => a.title.equals('Этажи'))).get();
          expect(etazhiAlbums.length, equals(1));
          expect(etazhiAlbums.first.year, equals(2020));
        } finally {
          await copyDb.close();
          if (tempDir.existsSync()) {
            await tempDir.delete(recursive: true);
          }
        }
      },
    );
  });
}
