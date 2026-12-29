// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart' as db;
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/services/diagnostic_report_service.dart';
import 'package:ember_audio/features/library/data/repositories/library_repository_impl.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/playlists/data/mood_playlist_service.dart';
import 'package:ember_audio/features/remote/data/repositories/remote_repository_impl.dart';
import 'package:ember_audio/features/remote/data/services/background_http_downloader.dart';
import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';

class _MockArtworkThumbnailService extends Mock
    implements ArtworkThumbnailService {}

class _MockTrackTagRepository extends Mock implements TrackTagRepository {}

class _MockMoodPlaylistService extends Mock implements MoodPlaylistService {}

class _MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class _MockDownloadKeepAliveService extends Mock
    implements DownloadKeepAliveService {}

class _MockBackgroundHttpDownloader extends Mock
    implements BackgroundHttpDownloader {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    const connectivityChannel = MethodChannel(
      'dev.fluttercommunity.plus/connectivity',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(connectivityChannel, (call) async {
          if (call.method == 'check') {
            return <String>['wifi'];
          }
          return null;
        });
  });

  setUp(() {
    CrashlyticsService.resetPendingBuffers();
    DiagnosticReportService.clearLogBuffer();
    PackageInfo.setMockInitialValues(
      appName: 'Ember Audio Test',
      packageName: 'com.ember.audio.test',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  group('CrashlyticsService cold-boot buffering & error formatting', () {
    test('buffers breadcrumbs and non-fatals prior to initialization', () {
      CrashlyticsService.log('[RemoteCred] cold boot breadcrumb');
      CrashlyticsService.recordNonFatal(
        PlatformException(
          code: '-25308',
          message: 'errSecInteractionNotAllowed',
          details: 'Keychain locked',
        ),
        StackTrace.current,
        reason: 'Keychain read failed on cold boot',
        information: ['serverId=srv-1', 'caller=getPlayableUri'],
      );

      expect(
        CrashlyticsService.pendingLogsForTesting.any(
          (l) => l.contains('[RemoteCred] cold boot breadcrumb'),
        ),
        isTrue,
      );
      expect(CrashlyticsService.pendingNonFatalCountForTesting, equals(1));
    });

    test(
      'describeError includes PlatformException code, message, and details',
      () {
        final described = CrashlyticsService.describeError(
          PlatformException(
            code: '-25308',
            message: 'User interaction is not allowed',
            details: 'SecItemCopyMatching failed',
          ),
        );

        expect(described, contains('PlatformException'));
        expect(described, contains('-25308'));
        expect(described, contains('User interaction is not allowed'));
        expect(described, contains('SecItemCopyMatching failed'));
      },
    );
  });

  group('Verbose server credential logging without secret leakage', () {
    late db.AppDatabase database;
    late _MockFlutterSecureStorage secureStorage;
    late LibraryRepositoryImpl libraryRepo;
    late RemoteRepositoryImpl remoteRepo;

    const testSecret = 'UltraSecretPassword_987654321!';

    setUp(() async {
      database = db.AppDatabase(NativeDatabase.memory());
      secureStorage = _MockFlutterSecureStorage();

      when(
        () => secureStorage.read(key: any(named: 'key')),
      ).thenAnswer((_) async => null);
      when(
        () => secureStorage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) async {});
      when(
        () => secureStorage.delete(key: any(named: 'key')),
      ).thenAnswer((_) async {});

      libraryRepo = LibraryRepositoryImpl(
        database,
        _MockArtworkThumbnailService(),
        _MockTrackTagRepository(),
        _MockMoodPlaylistService(),
        secureStorage: secureStorage,
      );

      remoteRepo = RemoteRepositoryImpl(
        database,
        secureStorage,
        libraryRepo,
        _MockTrackTagRepository(),
        _MockDownloadKeepAliveService(),
        _MockBackgroundHttpDownloader(),
      );

      // Allow constructor's _preloadCredentials() on empty DB to settle.
      await Future<void>.delayed(const Duration(milliseconds: 20));
      CrashlyticsService.resetPendingBuffers();
      DiagnosticReportService.clearLogBuffer();

      await database
          .into(database.remoteServers)
          .insert(
            db.RemoteServersCompanion.insert(
              id: 'srv-subsonic',
              name: 'Home Navidrome',
              host: 'https://music.example.com',
              port: const Value(443),
              username: 'username',
              remoteRoot: const Value('/'),
              serverType: const Value(ServerType.subsonic),
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
            ),
          );
    });

    tearDown(() async {
      await database.close();
    });

    final remoteTrack = Track(
      id: 'track-remote-1',
      path: 'remote://srv-subsonic/id:song-99.flac',
      title: 'Cold Boot Song',
      artist: 'Artist',
      album: 'Album',
      durationMs: 180000,
      format: 'flac',
      source: TrackSource.remote,
      remotePath: 'id:song-99.flac',
      createdAt: DateTime(2026, 1, 1),
    );

    test(
      'logs verbose breadcrumbs and records non-fatal when keychain silently returns null',
      () async {
        final result = await remoteRepo.getPlayableUri(remoteTrack);

        expect(result.isFailure, isTrue);
        final logs = CrashlyticsService.pendingLogsForTesting.join('\n');
        expect(logs, contains('[RemoteCred] getPlayableUri start'));
        expect(logs, contains('_readCredential cache MISS'));
        expect(logs, contains('primary read'));
        expect(logs, contains('-> null'));
        expect(logs, contains('legacy read'));
        expect(logs, contains('getPlayableUri ABORT: empty credential'));
        expect(
          CrashlyticsService.pendingNonFatalCountForTesting,
          greaterThanOrEqualTo(2),
        );
      },
    );

    test(
      'logs PlatformException keychain error details and records non-fatal',
      () async {
        when(
          () => secureStorage.read(key: 'remote_credential_srv-subsonic'),
        ).thenThrow(
          PlatformException(
            code: 'Unexpected security result code',
            message: 'Code: -25308, Message: User interaction is not allowed.',
            details: '-25308',
          ),
        );

        final result = await remoteRepo.getPlayableUri(remoteTrack);

        expect(result.isFailure, isTrue);
        final logs = CrashlyticsService.pendingLogsForTesting.join('\n');
        expect(logs, contains('_readCredential EXCEPTION'));
        expect(logs, contains('-25308'));
        expect(logs, contains('User interaction is not allowed'));
        expect(
          CrashlyticsService.pendingNonFatalCountForTesting,
          greaterThanOrEqualTo(2),
        );
      },
    );

    test(
      'logs credential retrieval length/cache status without ever leaking secret value',
      () async {
        when(
          () => secureStorage.read(key: 'remote_credential_srv-subsonic'),
        ).thenAnswer((_) async => testSecret);

        // Mock path_provider for RemoteCacheManager inside RemoteStreamResolver.
        const channel = MethodChannel('plugins.flutter.io/path_provider');
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async => '/tmp');

        final firstResult = await remoteRepo.getPlayableUri(remoteTrack);
        final secondResult = await remoteRepo.getPlayableUri(remoteTrack);

        expect(firstResult.isSuccess, isTrue);
        expect(secondResult.isSuccess, isTrue);

        final logs = CrashlyticsService.pendingLogsForTesting.join('\n');
        expect(logs, contains('present(len=${testSecret.length})'));
        expect(logs, contains('_readCredential cache HIT'));
        expect(logs, isNot(contains(testSecret)));

        final report = await DiagnosticReportService()
            .generateSanitizedReport();
        expect(report, isNot(contains(testSecret)));
      },
    );

    test(
      'LibraryRepositoryImpl records non-fatal to Crashlytics on keychain exception without leaking secrets',
      () async {
        await database
            .into(database.tracks)
            .insert(
              db.TracksCompanion.insert(
                id: 'track-lib-1',
                path: 'remote://srv-subsonic/id:song-99.flac',
                title: 'Song',
                durationMs: const Value(180000),
                format: 'flac',
                source: TrackSource.remote,
                remotePath: const Value('id:song-99.flac'),
                createdAtMs: DateTime.now().millisecondsSinceEpoch,
              ),
            );

        when(
          () => secureStorage.read(key: 'remote_credential_srv-subsonic'),
        ).thenThrow(
          PlatformException(
            code: 'keychain_locked',
            message: 'errSecInteractionNotAllowed (-25308)',
          ),
        );

        final ok = await libraryRepo.syncRemoteFavoriteForTrack(
          'track-lib-1',
          true,
        );

        expect(ok, isFalse);
        final logs = CrashlyticsService.pendingLogsForTesting.join('\n');
        expect(
          logs,
          contains('[LibraryCred] _getRemoteServerCredential EXCEPTION'),
        );
        expect(logs, contains('-25308'));
        expect(CrashlyticsService.pendingNonFatalCountForTesting, equals(1));
      },
    );
  });
}
