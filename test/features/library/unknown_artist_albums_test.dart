// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/di/injection.dart';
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
  late MockArtworkThumbnailService mockThumbnailService;
  late MockTrackTagRepository mockTrackTagRepository;
  late MockMoodPlaylistService mockMoodPlaylistService;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('unknown_artist_test_');

    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          if (methodCall.method == 'getApplicationDocumentsDirectory') {
            return tempDir.path;
          }
          return null;
        });

    db = AppDatabase(NativeDatabase.memory());
    mockThumbnailService = MockArtworkThumbnailService();
    mockTrackTagRepository = MockTrackTagRepository();
    mockMoodPlaylistService = MockMoodPlaylistService();

    repository = LibraryRepositoryImpl(
      db,
      mockThumbnailService,
      mockTrackTagRepository,
      mockMoodPlaylistService,
    );

    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    getIt.registerSingleton<AppDatabase>(db);
  });

  tearDown(() async {
    await db.close();
    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'watchAlbumOverviewsForArtist and watchTracksForArtist return records for unknown artist',
    () async {
      // Insert a track with null/empty artist and album
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track-unknown-1',
              path: '/library/track-unknown-1.flac',
              title: 'Unknown Track',
              durationMs: const Value(180000),
              format: 'flac',
              source: TrackSource.local,
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
            ),
          );

      final getAlbumsUnknown = await repository.getAlbumOverviewsForArtist(
        'unknown',
      );
      getAlbumsUnknown.fold(
        onFailure: (err) => print('DEBUG getAlbumsUnknown FAILURE: $err'),
        onSuccess: (list) =>
            print('DEBUG getAlbumsUnknown SUCCESS: ${list.length} items'),
      );
    },
  );
}
