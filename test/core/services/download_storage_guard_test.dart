// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart' as db;
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/failure.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/download_storage_guard.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/remote/data/repositories/remote_repository_impl.dart';
import 'package:ember_audio/features/remote/data/services/background_http_downloader.dart';
import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart';
import 'package:ember_audio/features/remote/data/services/subsonic_service.dart';
import 'package:ember_audio/features/rss_feeds/data/repositories/rss_feed_repository_impl.dart';
import 'package:ember_audio/features/rss_feeds/data/services/rss_parser_service.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_episode.dart'
    as domain;
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

class _MockLibraryRepository extends Mock implements LibraryRepository {}

class _MockTrackTagRepository extends Mock implements TrackTagRepository {}

class _MockKeepAliveService extends Mock implements DownloadKeepAliveService {}

class _MockBackgroundHttpDownloader extends Mock
    implements BackgroundHttpDownloader {}

class _MockRssParserService extends Mock implements RssParserService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late db.AppDatabase database;
  late Directory tempRoot;
  late Directory docsDir;
  late Directory cacheDir;
  late Directory tempDir;

  setUp(() async {
    database = db.AppDatabase(NativeDatabase.memory());
    tempRoot = await Directory.systemTemp.createTemp('ember_storage_guard_');
    docsDir = await Directory(p.join(tempRoot.path, 'docs')).create();
    cacheDir = await Directory(p.join(tempRoot.path, 'cache')).create();
    tempDir = await Directory(p.join(tempRoot.path, 'tmp')).create();

    // Mock path_provider channel for repositories that call getApplicationDocumentsDirectory.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async {
            return switch (call.method) {
              'getApplicationDocumentsDirectory' => docsDir.path,
              'getApplicationCacheDirectory' => cacheDir.path,
              'getTemporaryDirectory' => tempDir.path,
              _ => tempRoot.path,
            };
          },
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/connectivity'),
          (call) async => ['wifi'],
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
          (call) async => null,
        );
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/connectivity'),
          null,
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
          null,
        );
    await database.close();
    if (tempRoot.existsSync()) {
      await tempRoot.delete(recursive: true);
    }
  });

  DownloadStorageGuard buildGuard({
    int? availableDeviceBytes,
    int minFreeStorageBytes = 500 * 1024 * 1024,
  }) {
    return DownloadStorageGuard(
      database,
      availableBytesProvider: (_) async => availableDeviceBytes,
      documentsDirProvider: () async => docsDir,
      cacheDirProvider: () async => cacheDir,
      tempDirProvider: () async => tempDir,
      minFreeStorageBytes: minFreeStorageBytes,
    );
  }

  Future<void> setStorageLimit(DownloadStorageLimit limit) async {
    await (database.update(database.playerSettings)
          ..where((s) => s.id.equals('default')))
        .write(db.PlayerSettingsCompanion(downloadStorageLimit: Value(limit)));
  }

  group('DownloadStorageGuard', () {
    test(
      'blocks download when free device space is below safety buffer',
      () async {
        final guard = buildGuard(
          availableDeviceBytes: 400 * 1024 * 1024, // 400 MB < 500 MB reserve
        );

        await expectLater(
          () => guard.ensureCanDownload(),
          throwsA(
            isA<InsufficientStorageException>().having(
              (e) => e.reason,
              'reason',
              StorageBlockReason.lowDeviceSpace,
            ),
          ),
        );
      },
    );

    test(
      'blocks download when expected file size would breach safety buffer',
      () async {
        final guard = buildGuard(
          availableDeviceBytes: 520 * 1024 * 1024, // 20 MB above 500 MB reserve
        );

        // 10 MB file fits.
        await expectLater(
          guard.ensureCanDownload(expectedBytes: 10 * 1024 * 1024),
          completes,
        );

        // 30 MB file would leave 490 MB < 500 MB reserve.
        await expectLater(
          () => guard.ensureCanDownload(expectedBytes: 30 * 1024 * 1024),
          throwsA(
            isA<InsufficientStorageException>().having(
              (e) => e.reason,
              'reason',
              StorageBlockReason.lowDeviceSpace,
            ),
          ),
        );
      },
    );

    test('enforces configured app download storage limit', () async {
      await setStorageLimit(DownloadStorageLimit.oneGb);

      // Seed a downloaded remote track file of 10 MB in <docs>/library.
      final libraryDir = await Directory(
        p.join(docsDir.path, 'library'),
      ).create();
      final downloadedFile = File(p.join(libraryDir.path, 'remote_song.flac'));
      await downloadedFile.writeAsBytes(List.filled(10 * 1024 * 1024, 1));

      await database
          .into(database.tracks)
          .insert(
            db.TracksCompanion.insert(
              id: 't_remote_dl',
              path: downloadedFile.path,
              title: 'Remote Song',
              format: 'flac',
              source: TrackSource.local,
              remotePath: const Value('id:123.flac'),
              createdAtMs: 1000,
            ),
          );

      final guard = buildGuard(
        availableDeviceBytes: 20 * 1024 * 1024 * 1024, // 20 GB free on device
      );

      final used = await guard.getDownloadedMediaBytes();
      expect(used, equals(10 * 1024 * 1024));

      // Requesting 1020 MB exceeds the 1 GB (1024 MB) cap given 10 MB already used.
      await expectLater(
        () => guard.ensureCanDownload(expectedBytes: 1020 * 1024 * 1024),
        throwsA(
          isA<InsufficientStorageException>().having(
            (e) => e.reason,
            'reason',
            StorageBlockReason.downloadLimitReached,
          ),
        ),
      );

      // Requesting 500 MB fits within the 1 GB cap.
      await expectLater(
        guard.ensureCanDownload(expectedBytes: 500 * 1024 * 1024),
        completes,
      );
    });

    test(
      'excludes user-imported local tracks from download storage usage',
      () async {
        final libraryDir = await Directory(
          p.join(docsDir.path, 'library'),
        ).create();
        final localImported = File(p.join(libraryDir.path, 'my_cd_rip.flac'));
        await localImported.writeAsBytes(List.filled(4096, 7));

        final remoteDownloaded = File(
          p.join(libraryDir.path, 'from_server.mp3'),
        );
        await remoteDownloaded.writeAsBytes(List.filled(2048, 3));

        final podcastsDir = await Directory(
          p.join(docsDir.path, 'podcasts'),
        ).create();
        final podcastFile = File(p.join(podcastsDir.path, 'rss_ep_1.mp3'));
        await podcastFile.writeAsBytes(List.filled(1024, 5));

        final remoteCacheDir = await Directory(
          p.join(cacheDir.path, 'remote_cache'),
        ).create();
        final cachedStream = File(p.join(remoteCacheDir.path, 'srv_song.flac'));
        await cachedStream.writeAsBytes(List.filled(512, 9));

        await database
            .into(database.tracks)
            .insert(
              db.TracksCompanion.insert(
                id: 't_local',
                path: localImported.path,
                title: 'Local CD Rip',
                format: 'flac',
                source: TrackSource.local,
                createdAtMs: 1000,
              ),
            );
        await database
            .into(database.tracks)
            .insert(
              db.TracksCompanion.insert(
                id: 't_remote',
                path: remoteDownloaded.path,
                title: 'Server Track',
                format: 'mp3',
                source: TrackSource.local,
                remotePath: const Value('/music/from_server.mp3'),
                createdAtMs: 1000,
              ),
            );

        final guard = buildGuard(availableDeviceBytes: 10 * 1024 * 1024 * 1024);
        final used = await guard.getDownloadedMediaBytes();

        // Should count remoteDownloaded (2048) + podcastFile (1024) + cachedStream (512),
        // and NOT localImported (4096).
        expect(used, equals(2048 + 1024 + 512));
      },
    );

    test(
      'tracks concurrent in-flight byte reservations so parallel jobs cannot race past buffer',
      () async {
        final guard = buildGuard(
          availableDeviceBytes:
              550 * 1024 * 1024, // 50 MB headroom above 500 MB reserve
        );

        // Job 1 reserves 40 MB -> succeeds (10 MB headroom left).
        await guard.ensureCanDownload(
          expectedBytes: 40 * 1024 * 1024,
          jobId: 'job_1',
        );

        // Job 2 wants 20 MB while Job 1 is still active -> blocked.
        await expectLater(
          () => guard.ensureCanDownload(
            expectedBytes: 20 * 1024 * 1024,
            jobId: 'job_2',
          ),
          throwsA(isA<InsufficientStorageException>()),
        );

        // Releasing Job 1 restores headroom so Job 2 can proceed.
        guard.releaseReservation('job_1');
        await expectLater(
          guard.ensureCanDownload(
            expectedBytes: 20 * 1024 * 1024,
            jobId: 'job_2',
          ),
          completes,
        );
      },
    );

    test(
      'isOutOfSpaceError detects OS ENOSPC, EDQUOT, disk full, and InsufficientStorageException',
      () {
        expect(
          DownloadStorageGuard.isOutOfSpaceError(
            const InsufficientStorageException(
              reason: StorageBlockReason.lowDeviceSpace,
              message: 'Low space',
            ),
          ),
          isTrue,
        );
        expect(
          DownloadStorageGuard.isOutOfSpaceError(
            const FileSystemException(
              'Write failed',
              '/tmp/a',
              OSError('No space left on device', 28),
            ),
          ),
          isTrue,
        );
        expect(
          DownloadStorageGuard.isOutOfSpaceError(
            const FileSystemException(
              'Write failed',
              '/tmp/a',
              OSError('Quota exceeded', 69),
            ),
          ),
          isTrue,
        );
        expect(
          DownloadStorageGuard.isOutOfSpaceError(
            const FileSystemException(
              'Write failed',
              '/tmp/a',
              OSError('Disk full', 112),
            ),
          ),
          isTrue,
        );
        expect(
          DownloadStorageGuard.isOutOfSpaceError(Exception('Network timeout')),
          isFalse,
        );
      },
    );
  });

  group('Download path enforcement', () {
    test(
      'RemoteRepositoryImpl.enqueueDownload fails fast with StorageFailure when device space is low',
      () async {
        final guard = buildGuard(availableDeviceBytes: 100 * 1024 * 1024);
        final secureStorage = _MockSecureStorage();
        when(() => secureStorage.readAll()).thenAnswer((_) async => {});
        final repo = RemoteRepositoryImpl(
          database,
          secureStorage,
          _MockLibraryRepository(),
          _MockTrackTagRepository(),
          _MockKeepAliveService(),
          _MockBackgroundHttpDownloader(),
          null,
          guard,
        );

        final result = await repo.enqueueDownload(
          serverId: 'srv_1',
          remotePath: '/music/track.flac',
          displayName: 'Track',
        );

        expect(result, isA<ErrorResult<DownloadJob>>());
        final failure = (result as ErrorResult<DownloadJob>).failure;
        expect(failure, isA<StorageFailure>());
        expect(failure.message, contains('500 MB'));

        // No download job row should be queued.
        final jobs = await database.select(database.downloadJobs).get();
        expect(jobs, isEmpty);
      },
    );

    test(
      'RemoteRepositoryImpl.processQueue fails queued jobs cleanly without retrying when storage is exhausted',
      () async {
        final guard = buildGuard(availableDeviceBytes: 100 * 1024 * 1024);
        final secureStorage = _MockSecureStorage();
        when(() => secureStorage.readAll()).thenAnswer((_) async => {});
        final repo = RemoteRepositoryImpl(
          database,
          secureStorage,
          _MockLibraryRepository(),
          _MockTrackTagRepository(),
          _MockKeepAliveService(),
          _MockBackgroundHttpDownloader(),
          null,
          guard,
        );

        final now = DateTime.now().toUtc().millisecondsSinceEpoch;
        await database
            .into(database.downloadJobs)
            .insert(
              db.DownloadJobsCompanion.insert(
                id: 'job_q1',
                serverId: 'srv_1',
                remotePath: '/music/a.flac',
                localPath: p.join(docsDir.path, 'library', 'a.flac'),
                status: DownloadStatus.queued,
                createdAtMs: now,
                updatedAtMs: now,
              ),
            );
        await database
            .into(database.downloadJobs)
            .insert(
              db.DownloadJobsCompanion.insert(
                id: 'job_q2',
                serverId: 'srv_1',
                remotePath: '/music/b.flac',
                localPath: p.join(docsDir.path, 'library', 'b.flac'),
                status: DownloadStatus.queued,
                createdAtMs: now + 1,
                updatedAtMs: now + 1,
              ),
            );

        await repo.processQueue();

        final jobs = await database.select(database.downloadJobs).get();
        expect(jobs, hasLength(2));
        for (final job in jobs) {
          expect(job.status, equals(DownloadStatus.failed));
          expect(job.errorMessage, isNotNull);
          expect(job.errorMessage, contains('Not enough device storage'));
        }
      },
    );

    test(
      'RssFeedRepositoryImpl.downloadEpisodes returns StorageFailure and marks job failed when storage is low',
      () async {
        final guard = buildGuard(availableDeviceBytes: 100 * 1024 * 1024);
        final downloader = _MockBackgroundHttpDownloader();
        final repo = RssFeedRepositoryImpl(
          database,
          _MockRssParserService(),
          downloader,
          guard,
        );

        final episode = domain.RssEpisode(
          id: 'ep_1',
          feedId: 'feed_1',
          title: 'Episode 1',
          audioUrl: 'https://example.com/ep1.mp3',
          createdAt: DateTime.now(),
        );

        final res = await repo.downloadEpisodes([episode]);
        expect(res, isA<ErrorResult<void>>());
        expect((res as ErrorResult<void>).failure, isA<StorageFailure>());

        final job = await (database.select(
          database.downloadJobs,
        )..where((j) => j.id.equals('rss_dl_ep_1'))).getSingle();
        expect(job.status, equals(DownloadStatus.failed));
        expect(job.errorMessage, contains('Not enough device storage'));

        // Downloader should never have been invoked.
        verifyNever(
          () => downloader.downloadToFile(
            jobId: any(named: 'jobId'),
            url: any(named: 'url'),
            targetFilePath: any(named: 'targetFilePath'),
            displayName: any(named: 'displayName'),
          ),
        );
      },
    );

    test(
      'SubsonicService.downloadTrackToFile throws InsufficientStorageException and cleans partial file when stream exceeds headroom',
      () async {
        final guard = buildGuard(
          availableDeviceBytes: 500 * 1024 * 1024 + 1024, // Only 1 KB headroom
        );
        final targetPath = p.join(
          docsDir.path,
          'library',
          'big_track.flac.tmp',
        );

        final mockClient = MockClient.streaming((request, bodyStream) async {
          // Return 4 KB payload (exceeds 1 KB headroom) with known content-length.
          final payload = List<int>.filled(4096, 42);
          return http.StreamedResponse(
            Stream.value(payload),
            200,
            contentLength: payload.length,
            headers: {'content-type': 'audio/flac'},
          );
        });

        final server = RemoteServer(
          id: 'srv_sub',
          name: 'Navidrome',
          host: 'https://music.example.com',
          port: 443,
          username: 'user',
          remoteRoot: '/',
          createdAt: DateTime.now(),
          serverType: ServerType.subsonic,
        );

        await expectLater(
          () => const SubsonicService().downloadTrackToFile(
            server,
            'pass',
            'id:99',
            targetPath,
            client: mockClient,
            storageGuard: guard,
            jobId: 'job_sub_1',
          ),
          throwsA(isA<InsufficientStorageException>()),
        );

        expect(File(targetPath).existsSync(), isFalse);
      },
    );
  });
}
