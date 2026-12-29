// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:ember_audio/features/library/data/repositories/library_repository_impl.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/playlists/data/mood_playlist_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;

class MockArtworkThumbnailService extends Mock
    implements ArtworkThumbnailService {}

class MockTrackTagRepository extends Mock implements TrackTagRepository {}

class MockMoodPlaylistService extends Mock implements MoodPlaylistService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late AppDatabase db;
  late LibraryRepositoryImpl repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('offload_tracks_test_');

    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          if (methodCall.method == 'getApplicationDocumentsDirectory' ||
              methodCall.method == 'getApplicationCacheDirectory') {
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
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'offloadTracks only offloads tracks downloaded from a remote source and preserves pure local tracks',
    () async {
      final libraryDir = Directory(p.join(tempDir.path, 'library'))
        ..createSync(recursive: true);
      final remoteDlFile = File(p.join(libraryDir.path, 'remote_dl.flac'))
        ..writeAsStringSync('remote downloaded audio');
      final pureLocalFile = File(p.join(libraryDir.path, 'pure_local.mp3'))
        ..writeAsStringSync('pure local audio');

      final now = DateTime.now().toUtc().millisecondsSinceEpoch;
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 't_remote_dl',
              path: remoteDlFile.path,
              title: 'Downloaded Remote',
              format: 'flac',
              source: TrackSource.local,
              remotePath: const Value('id:101'),
              createdAtMs: now,
            ),
          );
      await db
          .into(db.downloadJobs)
          .insert(
            DownloadJobsCompanion.insert(
              id: 'job_101',
              serverId: 'srv_1',
              remotePath: 'id:101',
              localPath: remoteDlFile.path,
              status: DownloadStatus.completed,
              createdAtMs: now,
              updatedAtMs: now,
            ),
          );
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 't_pure_local',
              path: pureLocalFile.path,
              title: 'Pure Local',
              format: 'mp3',
              source: TrackSource.local,
              createdAtMs: now,
            ),
          );

      final result = await repository.offloadTracks([
        't_remote_dl',
        't_pure_local',
      ]);

      expect(result.isSuccess, isTrue);
      final offloaded = result.fold(
        onFailure: (_) => throw StateError('Expected success'),
        onSuccess: (tracks) => tracks,
      );

      expect(offloaded.length, 1);
      expect(offloaded.first.id, 't_remote_dl');
      expect(offloaded.first.path, 'remote://srv_1/id:101');
      expect(offloaded.first.source, TrackSource.remote);
      expect(offloaded.first.isRemote, isTrue);
      expect(offloaded.first.isDownloadedFromRemote, isFalse);

      expect(remoteDlFile.existsSync(), isFalse);
      expect(pureLocalFile.existsSync(), isTrue);

      final localRow = await (db.select(
        db.tracks,
      )..where((t) => t.id.equals('t_pure_local'))).getSingle();
      expect(localRow.path, pureLocalFile.path);
      expect(localRow.source, TrackSource.local);
    },
  );
}
