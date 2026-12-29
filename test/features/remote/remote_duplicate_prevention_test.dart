// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/domain/entities.dart' as domain;
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/remote/data/repositories/remote_repository_impl.dart';
import 'package:ember_audio/features/remote/data/services/background_http_downloader.dart';
import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockTrackTagRepository extends Mock implements TrackTagRepository {}

class MockDownloadKeepAliveService extends Mock
    implements DownloadKeepAliveService {}

class MockBackgroundHttpDownloader extends Mock
    implements BackgroundHttpDownloader {}

class FakeTrack extends Fake implements domain.Track {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;
  late MockFlutterSecureStorage secureStorage;
  late MockLibraryRepository libraryRepository;
  late MockTrackTagRepository trackTagRepository;
  late MockDownloadKeepAliveService keepAlive;
  late MockBackgroundHttpDownloader backgroundHttp;
  late RemoteRepositoryImpl repository;
  late Directory tempDir;

  setUpAll(() {
    registerFallbackValue(FakeTrack());
    const connectivityChannel = MethodChannel(
      'dev.fluttercommunity.plus/connectivity',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(connectivityChannel, (
          MethodCall methodCall,
        ) async {
          if (methodCall.method == 'check') {
            return ['wifi'];
          }
          return null;
        });
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('remote_dup_test_');
    const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathChannel, (MethodCall methodCall) async {
          if (methodCall.method == 'getApplicationCacheDirectory' ||
              methodCall.method == 'getApplicationDocumentsDirectory' ||
              methodCall.method == 'getTemporaryDirectory') {
            return tempDir.path;
          }
          return null;
        });

    database = AppDatabase(NativeDatabase.memory());
    secureStorage = MockFlutterSecureStorage();
    libraryRepository = MockLibraryRepository();
    trackTagRepository = MockTrackTagRepository();
    keepAlive = MockDownloadKeepAliveService();
    backgroundHttp = MockBackgroundHttpDownloader();

    when(() => secureStorage.readAll()).thenAnswer((_) async => {});
    when(
      () => secureStorage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'mock-secret');

    when(() => libraryRepository.upsertTrack(any())).thenAnswer((
      invocation,
    ) async {
      final t = invocation.positionalArguments.first as domain.Track;
      await database
          .into(database.tracks)
          .insertOnConflictUpdate(
            TracksCompanion.insert(
              id: t.id,
              path: t.path,
              title: t.title,
              durationMs: Value(t.durationMs),
              format: t.format,
              source: t.source,
              createdAtMs: t.createdAt.millisecondsSinceEpoch,
              remotePath: Value(t.remotePath),
            ),
          );
      return Success(t);
    });

    when(
      () => trackTagRepository.syncTagsFromFile(any(), any(), any()),
    ).thenAnswer((_) async => const Success(null));

    when(
      () => keepAlive.acquire(
        title: any(named: 'title'),
        body: any(named: 'body'),
      ),
    ).thenAnswer((_) async {});
    when(() => keepAlive.release()).thenAnswer((_) async {});
    when(() => backgroundHttp.cancel(any())).thenAnswer((_) async {});

    repository = RemoteRepositoryImpl(
      database,
      secureStorage,
      libraryRepository,
      trackTagRepository,
      keepAlive,
      backgroundHttp,
    );
  });

  tearDown(() async {
    final jobs = await database.select(database.downloadJobs).get();
    for (final job in jobs) {
      await repository.cancelDownload(job.id);
    }
    await Future<void>.delayed(const Duration(milliseconds: 60));
    await database.close();
    try {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    } catch (_) {}
  });

  group('Duplicate prevention for remote tracks', () {
    const serverId = 'server_123';
    const remotePath = 'music/awesome_song.mp3';
    const remoteEntry = domain.RemoteEntry(
      name: 'awesome_song.mp3',
      path: remotePath,
      isDirectory: false,
    );

    test('addToLibrary adds track and is idempotent on repeat calls', () async {
      final res1 = await repository.addToLibrary(
        serverId: serverId,
        entry: remoteEntry,
      );

      expect(res1.isSuccess, isTrue);
      final track1 = res1.dataOrThrow;
      expect(track1.path, 'remote://$serverId/$remotePath');

      // Verify exactly 1 track exists in DB
      final tracksAfterFirst = await (database.select(
        database.tracks,
      )..where((t) => t.path.equals('remote://$serverId/$remotePath'))).get();
      expect(tracksAfterFirst.length, 1);

      // Call addToLibrary again for the exact same track
      final res2 = await repository.addToLibrary(
        serverId: serverId,
        entry: remoteEntry,
      );

      expect(res2.isSuccess, isTrue);
      final track2 = res2.dataOrThrow;
      expect(track2.id, track1.id);

      // Verify still exactly 1 track in DB (no duplicates created)
      final tracksAfterSecond = await (database.select(
        database.tracks,
      )..where((t) => t.path.equals('remote://$serverId/$remotePath'))).get();
      expect(tracksAfterSecond.length, 1);
    });

    test(
      'addToLibrary returns existing downloaded track if already downloaded',
      () async {
        final dummyFile = File('${tempDir.path}/awesome_song.mp3');
        await dummyFile.writeAsString('audio-content');

        // Insert local track that was downloaded
        final now = DateTime.now().toUtc().millisecondsSinceEpoch;
        await database
            .into(database.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'local_track_1',
                path: dummyFile.path,
                title: 'Awesome Song',
                durationMs: const Value(120000),
                format: 'mp3',
                source: TrackSource.local,
                createdAtMs: now,
                remotePath: const Value(remotePath),
              ),
            );

        // Also insert completed download job
        await database
            .into(database.downloadJobs)
            .insert(
              DownloadJobsCompanion.insert(
                id: 'job_1',
                serverId: serverId,
                remotePath: remotePath,
                localPath: dummyFile.path,
                status: DownloadStatus.completed,
                createdAtMs: now,
                updatedAtMs: now,
              ),
            );

        final res = await repository.addToLibrary(
          serverId: serverId,
          entry: remoteEntry,
        );

        expect(res.isSuccess, isTrue);
        final track = res.dataOrThrow;
        expect(track.id, 'local_track_1');
        expect(track.path, dummyFile.path);

        // Ensure no remote:// streaming duplicate was added
        final remoteTracks = await (database.select(
          database.tracks,
        )..where((t) => t.path.equals('remote://$serverId/$remotePath'))).get();
        expect(remoteTracks, isEmpty);
      },
    );

    test(
      'enqueueDownload is idempotent when job is queued or running',
      () async {
        final res1 = await repository.enqueueDownload(
          serverId: serverId,
          remotePath: remotePath,
          displayName: 'Awesome Song',
        );

        expect(res1.isSuccess, isTrue);
        final job1 = res1.dataOrThrow;

        // Check DB contains 1 job
        final jobsAfterFirst =
            await (database.select(database.downloadJobs)..where(
                  (j) =>
                      j.serverId.equals(serverId) &
                      j.remotePath.equals(remotePath),
                ))
                .get();
        expect(jobsAfterFirst.length, 1);

        // Call enqueueDownload again
        final res2 = await repository.enqueueDownload(
          serverId: serverId,
          remotePath: remotePath,
          displayName: 'Awesome Song',
        );

        expect(res2.isSuccess, isTrue);
        final job2 = res2.dataOrThrow;
        expect(job2.id, job1.id);

        // DB still contains only 1 job
        final jobsAfterSecond =
            await (database.select(database.downloadJobs)..where(
                  (j) =>
                      j.serverId.equals(serverId) &
                      j.remotePath.equals(remotePath),
                ))
                .get();
        expect(jobsAfterSecond.length, 1);
      },
    );

    test(
      'enqueueDownload returns completed job when track exists on disk',
      () async {
        final dummyFile = File('${tempDir.path}/awesome_song.mp3');
        await dummyFile.writeAsString('audio-bytes');

        final now = DateTime.now().toUtc().millisecondsSinceEpoch;
        await database
            .into(database.downloadJobs)
            .insert(
              DownloadJobsCompanion.insert(
                id: 'job_completed',
                serverId: serverId,
                remotePath: remotePath,
                localPath: dummyFile.path,
                status: DownloadStatus.completed,
                createdAtMs: now,
                updatedAtMs: now,
              ),
            );
        await database
            .into(database.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'track_completed',
                path: dummyFile.path,
                title: 'Awesome Song',
                durationMs: const Value(120000),
                format: 'mp3',
                source: TrackSource.local,
                createdAtMs: now,
                remotePath: const Value(remotePath),
              ),
            );

        final res = await repository.enqueueDownload(
          serverId: serverId,
          remotePath: remotePath,
        );

        expect(res.isSuccess, isTrue);
        final job = res.dataOrThrow;
        expect(job.id, 'job_completed');
        expect(job.status, domain.DownloadStatus.completed);

        final allJobs =
            await (database.select(database.downloadJobs)..where(
                  (j) =>
                      j.serverId.equals(serverId) &
                      j.remotePath.equals(remotePath),
                ))
                .get();
        expect(allJobs.length, 1);
      },
    );

    test(
      'getExistingRemotePaths returns streaming and downloaded paths',
      () async {
        final dummyFile = File('${tempDir.path}/downloaded.mp3');
        await dummyFile.writeAsString('bytes');

        final now = DateTime.now().toUtc().millisecondsSinceEpoch;
        // 1. Streaming track
        await database
            .into(database.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'streaming_1',
                path: 'remote://$serverId/streaming_path.mp3',
                title: 'Streaming',
                durationMs: const Value(100),
                format: 'mp3',
                source: TrackSource.remote,
                createdAtMs: now,
              ),
            );

        // 2. Downloaded track
        await database
            .into(database.downloadJobs)
            .insert(
              DownloadJobsCompanion.insert(
                id: 'job_done',
                serverId: serverId,
                remotePath: 'downloaded_path.mp3',
                localPath: dummyFile.path,
                status: DownloadStatus.completed,
                createdAtMs: now,
                updatedAtMs: now,
              ),
            );

        final existingPaths = await repository.getExistingRemotePaths(serverId);
        expect(existingPaths, contains('streaming_path.mp3'));
        expect(existingPaths, contains('downloaded_path.mp3'));
      },
    );

    test(
      'watchLibraryRemotePaths and watchDownloadedRemotePaths emit correct sets',
      () async {
        final dummyFile = File('${tempDir.path}/offline.mp3');
        await dummyFile.writeAsString('audio-offline');
        final now = DateTime.now().toUtc().millisecondsSinceEpoch;

        final libraryPathsExpectation = expectLater(
          repository.watchLibraryRemotePaths(serverId),
          emitsThrough(containsAll(['stream_a.mp3', 'offline_b.mp3'])),
        );

        final downloadedPathsExpectation = expectLater(
          repository.watchDownloadedRemotePaths(serverId),
          emitsThrough(contains('offline_b.mp3')),
        );

        // Add streaming track
        await database
            .into(database.tracks)
            .insert(
              TracksCompanion.insert(
                id: 't_stream',
                path: 'remote://$serverId/stream_a.mp3',
                title: 'Stream A',
                durationMs: const Value(100),
                format: 'mp3',
                source: TrackSource.remote,
                createdAtMs: now,
                remotePath: const Value('stream_a.mp3'),
              ),
            );

        // Add downloaded job and local track
        await database
            .into(database.downloadJobs)
            .insert(
              DownloadJobsCompanion.insert(
                id: 'job_offline',
                serverId: serverId,
                remotePath: 'offline_b.mp3',
                localPath: dummyFile.path,
                status: DownloadStatus.completed,
                createdAtMs: now,
                updatedAtMs: now,
              ),
            );
        await database
            .into(database.tracks)
            .insert(
              TracksCompanion.insert(
                id: 't_offline',
                path: dummyFile.path,
                title: 'Offline B',
                durationMs: const Value(200),
                format: 'mp3',
                source: TrackSource.local,
                createdAtMs: now,
                remotePath: const Value('offline_b.mp3'),
              ),
            );

        await libraryPathsExpectation;
        await downloadedPathsExpectation;
      },
    );

    test(
      'getPlayableUri self-heals remote track to local source when download job is completed',
      () async {
        const serverId = 'srv_heal';
        await database
            .into(database.remoteServers)
            .insert(
              RemoteServersCompanion.insert(
                id: serverId,
                name: 'Subsonic Test',
                serverType: const Value(ServerType.subsonic),
                host: '127.0.0.1',
                port: const Value(4533),
                username: 'admin',
                createdAtMs: DateTime.now().millisecondsSinceEpoch,
              ),
            );

        final dummyFile = File('${tempDir.path}/track_heal.flac');
        await dummyFile.writeAsString('test audio data');

        final now = DateTime.now().millisecondsSinceEpoch;
        await database
            .into(database.tracks)
            .insert(
              TracksCompanion.insert(
                id: 't_remote_placeholder',
                path: 'remote://$serverId/id:500.flac',
                title: 'Placeholder Song',
                durationMs: const Value(180000),
                format: 'flac',
                source: TrackSource.remote,
                createdAtMs: now,
                remotePath: const Value('id:500.flac'),
              ),
            );

        await database
            .into(database.downloadJobs)
            .insert(
              DownloadJobsCompanion.insert(
                id: 'job_heal_500',
                serverId: serverId,
                remotePath: 'id:500.flac',
                localPath: dummyFile.path,
                status: DownloadStatus.completed,
                createdAtMs: now,
                updatedAtMs: now,
              ),
            );

        final domainTrack = domain.Track(
          id: 't_remote_placeholder',
          path: 'remote://$serverId/id:500.flac',
          title: 'Placeholder Song',
          artist: 'Artist',
          album: 'Album',
          durationMs: 180000,
          format: 'flac',
          source: domain.TrackSource.remote,
          remotePath: 'id:500.flac',
          createdAt: DateTime.fromMillisecondsSinceEpoch(now),
        );

        final res = await repository.getPlayableUri(domainTrack);
        expect(res.isSuccess, isTrue);
        expect(res.dataOrThrow, equals(dummyFile.path));

        // Verify the database row was self-healed to local source
        final row = await (database.select(
          database.tracks,
        )..where((t) => t.id.equals('t_remote_placeholder'))).getSingle();
        expect(row.source, equals(TrackSource.local));
        expect(row.path, equals(dummyFile.path));
        expect(row.format, equals('flac'));
      },
    );

    test(
      'syncTrackMetadata self-heals remote track to local source when download job is completed',
      () async {
        const serverId = 'srv_heal2';
        await database
            .into(database.remoteServers)
            .insert(
              RemoteServersCompanion.insert(
                id: serverId,
                name: 'Subsonic Test 2',
                serverType: const Value(ServerType.subsonic),
                host: '127.0.0.1',
                port: const Value(4533),
                username: 'admin',
                createdAtMs: DateTime.now().millisecondsSinceEpoch,
              ),
            );

        final dummyFile = File('${tempDir.path}/track_heal2.flac');
        await dummyFile.writeAsString('test audio flac 2');

        final now = DateTime.now().millisecondsSinceEpoch;
        await database
            .into(database.tracks)
            .insert(
              TracksCompanion.insert(
                id: 't_remote_placeholder2',
                path: 'remote://$serverId/id:600.flac',
                title: 'Placeholder Song 2',
                durationMs: const Value(210000),
                format: 'flac',
                source: TrackSource.remote,
                createdAtMs: now,
                remotePath: const Value('id:600.flac'),
              ),
            );

        await database
            .into(database.downloadJobs)
            .insert(
              DownloadJobsCompanion.insert(
                id: 'job_heal_600',
                serverId: serverId,
                remotePath: 'id:600.flac',
                localPath: dummyFile.path,
                status: DownloadStatus.completed,
                createdAtMs: now,
                updatedAtMs: now,
              ),
            );

        final domainTrack = domain.Track(
          id: 't_remote_placeholder2',
          path: 'remote://$serverId/id:600.flac',
          title: 'Placeholder Song 2',
          artist: 'Artist',
          album: 'Album',
          durationMs: 210000,
          format: 'flac',
          source: domain.TrackSource.remote,
          remotePath: 'id:600.flac',
          createdAt: DateTime.fromMillisecondsSinceEpoch(now),
        );

        final syncRes = await repository.syncTrackMetadata(domainTrack);
        expect(syncRes.isSuccess, isTrue);
        final syncedTrack = syncRes.dataOrThrow;
        expect(syncedTrack.source, equals(domain.TrackSource.local));
        expect(syncedTrack.path, equals(dummyFile.path));
        expect(syncedTrack.format, equals('flac'));
        expect(syncedTrack.isHighQuality, isTrue);

        final row = await (database.select(
          database.tracks,
        )..where((t) => t.id.equals('t_remote_placeholder2'))).getSingle();
        expect(row.source, equals(TrackSource.local));
        expect(row.path, equals(dummyFile.path));
        expect(row.format, equals('flac'));
      },
    );

    test(
      'getExistingRemotePaths and watchDownloadedRemotePaths recognize downloaded tracks after download_jobs are cleared',
      () async {
        const subsonicServerId = 'srv_subsonic_cleared';
        await database
            .into(database.remoteServers)
            .insert(
              RemoteServersCompanion.insert(
                id: subsonicServerId,
                name: 'Navidrome',
                serverType: const Value(ServerType.subsonic),
                host: 'http://127.0.0.1:4533',
                port: const Value(4533),
                username: 'user',
                createdAtMs: DateTime.now().millisecondsSinceEpoch,
              ),
            );

        final libraryDir = Directory('${tempDir.path}/library');
        await libraryDir.create(recursive: true);
        final localFile = File('${libraryDir.path}/hikage_local.flac');
        await localFile.writeAsString('flac-audio-bytes');
        AppPathResolver.setDocsPath(tempDir.path);

        // Simulate an iOS rotated sandbox container path pointing to the same Documents/library file
        const rotatedPath =
            '/var/mobile/Containers/Data/Application/OLD-UUID/Documents/library/hikage_local.flac';
        final now = DateTime.now().toUtc().millisecondsSinceEpoch;
        await database
            .into(database.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'hikage_local',
                path: rotatedPath,
                title: 'Hikage',
                durationMs: const Value(268330),
                format: 'flac',
                source: TrackSource.local,
                createdAtMs: now,
                remotePath: const Value('id:6S49l2W96baxDN7yLaCmYc.flac'),
              ),
            );

        // download_jobs is intentionally empty (cleared completed downloads)
        final existingPaths = await repository.getExistingRemotePaths(
          subsonicServerId,
        );
        expect(existingPaths, contains('id:6S49l2W96baxDN7yLaCmYc.flac'));

        final downloadedPaths = await repository
            .watchDownloadedRemotePaths(subsonicServerId)
            .first;
        expect(downloadedPaths, contains('id:6S49l2W96baxDN7yLaCmYc.flac'));

        final libraryPaths = await repository
            .watchLibraryRemotePaths(subsonicServerId)
            .first;
        expect(libraryPaths, contains('id:6S49l2W96baxDN7yLaCmYc.flac'));

        // addToLibrary must also return the existing downloaded local track
        final addRes = await repository.addToLibrary(
          serverId: subsonicServerId,
          entry: const domain.RemoteEntry(
            name: 'Hikage',
            path: 'id:6S49l2W96baxDN7yLaCmYc.flac',
            isDirectory: false,
          ),
        );
        expect(addRes.isSuccess, isTrue);
        expect(addRes.dataOrThrow.id, equals('hikage_local'));
        final allTracks = await database.select(database.tracks).get();
        expect(allTracks.length, equals(1));
      },
    );
  });
}
