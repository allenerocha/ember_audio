// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart' hide Track;
import 'package:ember_audio/core/database/library_fts.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:ember_audio/features/library/data/repositories/library_repository_impl.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/playlists/data/mood_playlist_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockArtworkThumbnailService extends Mock
    implements ArtworkThumbnailService {}

class MockTrackTagRepository extends Mock implements TrackTagRepository {}

class MockMoodPlaylistService extends Mock implements MoodPlaylistService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late LibraryRepositoryImpl repository;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('batch_delete_test_');

    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          if (methodCall.method == 'getApplicationDocumentsDirectory') {
            return tempDir.path;
          }
          return null;
        });

    db = AppDatabase(NativeDatabase.memory());
    repository = LibraryRepositoryImpl(
      db,
      MockArtworkThumbnailService(),
      MockTrackTagRepository(),
      MockMoodPlaylistService(),
    );

    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    getIt.registerSingleton<AppDatabase>(db);

    await db.createLibraryFtsTable();
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
  });

  test(
    'getTracksForArtists returns tracks for multiple artists in a single query',
    () async {
      await db
          .into(db.artists)
          .insert(
            ArtistsCompanion.insert(id: 'artist_1', name: 'Artist Alpha'),
          );
      await db
          .into(db.artists)
          .insert(ArtistsCompanion.insert(id: 'artist_2', name: 'Artist Beta'));
      await db
          .into(db.artists)
          .insert(
            ArtistsCompanion.insert(id: 'artist_3', name: 'Artist Gamma'),
          );

      await db
          .into(db.albums)
          .insert(
            AlbumsCompanion.insert(
              id: 'album_1',
              title: 'Album 1',
              artistId: const Value('artist_1'),
            ),
          );
      await db
          .into(db.albums)
          .insert(
            AlbumsCompanion.insert(
              id: 'album_2',
              title: 'Album 2',
              artistId: const Value('artist_2'),
            ),
          );
      await db
          .into(db.albums)
          .insert(
            AlbumsCompanion.insert(
              id: 'album_3',
              title: 'Album 3',
              artistId: const Value('artist_3'),
            ),
          );

      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_1',
              path: 'remote://track1.mp3',
              title: 'Alpha Song',
              artistId: const Value('artist_1'),
              albumId: const Value('album_1'),
              durationMs: const Value(120000),
              format: 'mp3',
              source: TrackSource.remote,
              createdAtMs: 1000,
            ),
          );
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_2',
              path: 'remote://track2.mp3',
              title: 'Beta Song',
              artistId: const Value('artist_2'),
              albumId: const Value('album_2'),
              durationMs: const Value(130000),
              format: 'mp3',
              source: TrackSource.remote,
              createdAtMs: 2000,
            ),
          );
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_3',
              path: 'remote://track3.mp3',
              title: 'Gamma Song',
              artistId: const Value('artist_3'),
              albumId: const Value('album_3'),
              durationMs: const Value(140000),
              format: 'mp3',
              source: TrackSource.remote,
              createdAtMs: 3000,
            ),
          );

      final res = await repository.getTracksForArtists([
        'Artist Alpha',
        'Artist Beta',
      ]);
      expect(res.isSuccess, isTrue);
      final tracks = res.dataOrThrow;
      expect(tracks.length, 2);
      expect(tracks.map((t) => t.id).toSet(), {'track_1', 'track_2'});
    },
  );

  test(
    'deleteTracks deletes remote tracks cleanly without local filesystem errors',
    () async {
      await db
          .into(db.artists)
          .insert(
            ArtistsCompanion.insert(id: 'artist_remote', name: 'Remote Artist'),
          );
      await db
          .into(db.albums)
          .insert(
            AlbumsCompanion.insert(
              id: 'album_remote',
              title: 'Remote Album',
              artistId: const Value('artist_remote'),
            ),
          );
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_remote_1',
              path: 'https://example.com/audio/remote1.mp3',
              title: 'Remote Stream',
              artistId: const Value('artist_remote'),
              albumId: const Value('album_remote'),
              durationMs: const Value(200000),
              format: 'mp3',
              source: TrackSource.remote,
              createdAtMs: 1000,
            ),
          );
      await db.upsertTrackFts(
        trackId: 'track_remote_1',
        title: 'Remote Stream',
        artistName: 'Remote Artist',
        albumTitle: 'Remote Album',
        artistId: 'artist_remote',
        albumId: 'album_remote',
      );

      final deleteResult = await repository.deleteTracks(['track_remote_1']);
      expect(deleteResult.isSuccess, isTrue);

      final activeTracks = await repository.getTracks();
      expect(activeTracks.dataOrThrow, isEmpty);

      final searchResult = await repository.searchLibrary('Remote');
      expect(searchResult.tracks, isEmpty);
    },
  );

  test(
    'deleteTracks handles batched track deletion within transaction',
    () async {
      await db
          .into(db.artists)
          .insert(
            ArtistsCompanion.insert(id: 'bulk_artist', name: 'Bulk Artist'),
          );
      await db
          .into(db.albums)
          .insert(
            AlbumsCompanion.insert(
              id: 'bulk_album',
              title: 'Bulk Album',
              artistId: const Value('bulk_artist'),
            ),
          );

      final ids = <String>[];
      for (var i = 0; i < 50; i++) {
        final id = 'bulk_track_$i';
        ids.add(id);
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: id,
                path: 'remote://track_$i.mp3',
                title: 'Bulk Track $i',
                artistId: const Value('bulk_artist'),
                albumId: const Value('bulk_album'),
                durationMs: const Value(150000),
                format: 'mp3',
                source: TrackSource.remote,
                createdAtMs: 1000 + i,
              ),
            );
        await db.upsertTrackFts(
          trackId: id,
          title: 'Bulk Track $i',
          artistName: 'Bulk Artist',
          albumTitle: 'Bulk Album',
          artistId: 'bulk_artist',
          albumId: 'bulk_album',
        );
      }

      final tracksBefore = await repository.getTracks();
      expect(tracksBefore.dataOrThrow.length, 50);

      final deleteResult = await repository.deleteTracks(ids);
      expect(deleteResult.isSuccess, isTrue);

      final tracksAfter = await repository.getTracks();
      expect(tracksAfter.dataOrThrow, isEmpty);

      final searchResult = await repository.searchLibrary('Bulk');
      expect(searchResult.tracks, isEmpty);
    },
  );
}
