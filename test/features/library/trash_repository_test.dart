// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart' hide Track;
import 'package:ember_audio/core/database/library_fts.dart';
import 'package:ember_audio/core/di/injection.dart';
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
    tempDir = await Directory.systemTemp.createTemp('trash_repo_test_');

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

    await db
        .into(db.artists)
        .insert(ArtistsCompanion.insert(id: 'artist_1', name: 'Test Artist'));

    await db
        .into(db.albums)
        .insert(
          AlbumsCompanion.insert(
            id: 'album_1',
            title: 'Test Album',
            artistId: const Value('artist_1'),
          ),
        );

    final trackFile = File('${tempDir.path}/track1.mp3');
    await trackFile.writeAsBytes([0, 1, 2, 3]);

    await db
        .into(db.tracks)
        .insert(
          TracksCompanion.insert(
            id: 'track_1',
            path: trackFile.path,
            title: 'Song One',
            displayArtist: const Value('Test Artist'),
            artistId: const Value('artist_1'),
            albumId: const Value('album_1'),
            durationMs: const Value(180000),
            format: 'mp3',
            source: TrackSource.local,
            createdAtMs: 1000,
          ),
        );

    await db
        .into(db.trackTags)
        .insertOnConflictUpdate(
          TrackTagsCompanion.insert(
            trackId: 'track_1',
            tagTypeId: 'ALBUM',
            value: 'Test Album',
          ),
        );

    await db.upsertTrackFts(
      trackId: 'track_1',
      title: 'Song One',
      artistName: 'Test Artist',
      albumTitle: 'Test Album',
      artistId: 'artist_1',
      albumId: 'album_1',
    );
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
    'trashing track hides it from getTracks and adds it to watchTrashedTracks',
    () async {
      final activeBefore = await repository.getTracks();
      expect(activeBefore.dataOrThrow.length, 1);

      final trashedBefore = await repository.getTrashedTracks();
      expect(trashedBefore.dataOrThrow, isEmpty);

      await repository.trashTrack('track_1');

      final activeAfter = await repository.getTracks();
      expect(activeAfter.dataOrThrow, isEmpty);

      final trashedAfter = await repository.getTrashedTracks();
      expect(trashedAfter.dataOrThrow.length, 1);
      expect(trashedAfter.dataOrThrow.first.id, 'track_1');
      expect(trashedAfter.dataOrThrow.first.deleteAt, isNotNull);
    },
  );

  test(
    'restoring track removes it from trash and restores to active tracks and FTS',
    () async {
      await repository.trashTrack('track_1');

      final searchTrashed = await repository.searchLibrary('Song');
      expect(searchTrashed.tracks, isEmpty);

      final restoreResult = await repository.restoreTracks(['track_1']);
      expect(restoreResult.isSuccess, isTrue);

      final activeAfterRestore = await repository.getTracks();
      expect(activeAfterRestore.dataOrThrow.length, 1);
      expect(activeAfterRestore.dataOrThrow.first.id, 'track_1');
      expect(activeAfterRestore.dataOrThrow.first.deleteAt, isNull);

      final trashedAfterRestore = await repository.getTrashedTracks();
      expect(trashedAfterRestore.dataOrThrow, isEmpty);

      final searchRestored = await repository.searchLibrary('Song');
      expect(searchRestored.tracks.length, 1);
      expect(searchRestored.tracks.first.id, 'track_1');
    },
  );

  test('permanently deleting track removes it from database', () async {
    await repository.trashTrack('track_1');

    final deleteResult = await repository.deleteTracks(['track_1']);
    expect(deleteResult.isSuccess, isTrue);

    final trashedAfter = await repository.getTrashedTracks();
    expect(trashedAfter.dataOrThrow, isEmpty);

    final activeAfter = await repository.getTracks();
    expect(activeAfter.dataOrThrow, isEmpty);
  });

  test(
    'restoring tracks after artist/album were deleted self-heals and displays in artist overviews',
    () async {
      // 1. Trash the track
      await repository.trashTrack('track_1');

      // 2. Simulate the old buggy behavior where artists and albums were wiped while tracks were in trash
      await db.customStatement('DELETE FROM artists WHERE id = ?', [
        'artist_1',
      ]);
      await db.customStatement('DELETE FROM albums WHERE id = ?', ['album_1']);

      // Verify artist is gone
      final artistsBefore = await (db.select(
        db.artists,
      )..where((a) => a.id.equals('artist_1'))).get();
      expect(artistsBefore, isEmpty);

      // 3. Restore track
      final restoreRes = await repository.restoreTracks(['track_1']);
      expect(restoreRes.isSuccess, isTrue);

      // 4. Verify artist and album were recreated/self-healed
      final artistsAfter = await (db.select(
        db.artists,
      )..where((a) => a.id.equals('artist_1'))).get();
      expect(artistsAfter, isNotEmpty);
      expect(artistsAfter.first.name, 'Test Artist');

      final albumsAfter = await (db.select(
        db.albums,
      )..where((a) => a.id.equals('album_1'))).get();
      expect(albumsAfter, isNotEmpty);
      expect(albumsAfter.first.title, 'Test Album');

      // 5. Verify artist shows up in artist overviews (library page)
      final overviews = await repository.getArtistOverviews();
      expect(overviews.dataOrThrow.any((a) => a.name == 'Test Artist'), isTrue);
    },
  );

  test(
    'trashing track does not delete artist or album during cleanup',
    () async {
      await repository.trashTrack('track_1');

      // Trigger thumbnail service cleanup
      final thumbService = ArtworkThumbnailService();
      await thumbService.cleanUnusedArtworkFiles(force: true);

      // Artist and album must still exist in DB even though track is in trash
      final artists = await (db.select(
        db.artists,
      )..where((a) => a.id.equals('artist_1'))).get();
      expect(artists, isNotEmpty);
      expect(artists.first.name, 'Test Artist');

      final albums = await (db.select(
        db.albums,
      )..where((a) => a.id.equals('album_1'))).get();
      expect(albums, isNotEmpty);
      expect(albums.first.title, 'Test Album');

      // Now restore
      final restoreRes = await repository.restoreTracks(['track_1']);
      expect(restoreRes.isSuccess, isTrue);

      final overviews = await repository.getArtistOverviews();
      expect(overviews.dataOrThrow.any((a) => a.name == 'Test Artist'), isTrue);
    },
  );
}
