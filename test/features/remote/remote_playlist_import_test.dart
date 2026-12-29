// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart' as domain;
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/remote/data/repositories/remote_repository_impl.dart';
import 'package:ember_audio/features/remote/data/services/background_http_downloader.dart';
import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockTrackTagRepository extends Mock implements TrackTagRepository {}

class MockDownloadKeepAliveService extends Mock
    implements DownloadKeepAliveService {}

class MockBackgroundHttpDownloader extends Mock
    implements BackgroundHttpDownloader {}

class MockPlaylistRepository extends Mock implements PlaylistRepository {}

class FakeTrack extends Fake implements domain.Track {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;
  late MockFlutterSecureStorage secureStorage;
  late MockLibraryRepository libraryRepository;
  late MockTrackTagRepository trackTagRepository;
  late MockDownloadKeepAliveService keepAlive;
  late MockBackgroundHttpDownloader backgroundHttp;
  late MockPlaylistRepository playlistRepository;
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
    tempDir = await Directory.systemTemp.createTemp('remote_playlist_test_');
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
    playlistRepository = MockPlaylistRepository();

    if (getIt.isRegistered<PlaylistRepository>()) {
      getIt.unregister<PlaylistRepository>();
    }
    getIt.registerSingleton<PlaylistRepository>(playlistRepository);

    when(() => secureStorage.readAll()).thenAnswer((_) async => {});
    when(
      () => secureStorage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'mock-pass');

    when(() => libraryRepository.upsertTrack(any())).thenAnswer((inv) async {
      final t = inv.positionalArguments.first as domain.Track;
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
      () => trackTagRepository.upsertTags(any(), any()),
    ).thenAnswer((_) async => const Success(null));
    when(
      () => trackTagRepository.syncTagsFromFile(any(), any(), any()),
    ).thenAnswer((_) async => const Success(null));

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
    if (getIt.isRegistered<PlaylistRepository>()) {
      getIt.unregister<PlaylistRepository>();
    }
    await database.close();
    try {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    } catch (_) {}
  });

  test(
    'importRemotePlaylist skips already-added library tracks and adds new ones',
    () async {
      const serverId = 'server_sub_1';

      // 1. Insert remote server
      await database
          .into(database.remoteServers)
          .insert(
            RemoteServersCompanion.insert(
              id: serverId,
              name: 'My Navidrome',
              host: 'http://subsonic.test',
              port: const Value(4533),
              username: 'admin',
              remoteRoot: const Value('/'),
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
              serverType: const Value(domain.ServerType.subsonic),
            ),
          );

      // 2. Pre-insert track_1 into the library (simulating an already added track)
      const existingTrackId = 'existing-track-123';
      await database
          .into(database.tracks)
          .insert(
            TracksCompanion.insert(
              id: existingTrackId,
              path: 'remote://$serverId/id:s1.mp3',
              title: 'Already Added Song',
              durationMs: const Value(180000),
              format: 'mp3',
              source: domain.TrackSource.remote,
              remotePath: const Value('id:s1.mp3'),
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
            ),
          );

      // 3. Mock HTTP responses for Subsonic playlist tracks and cover art
      final mockClient = MockClient((request) async {
        if (request.url.path == '/rest/getPlaylist.view') {
          final body = json.encode({
            'subsonic-response': {
              'status': 'ok',
              'version': '1.16.1',
              'playlist': {
                'id': 'remote_pl_1',
                'name': 'Great Mix',
                'comment': 'Best songs',
                'entry': [
                  {
                    'id': 's1',
                    'title': 'Already Added Song',
                    'artist': 'Artist A',
                    'suffix': 'mp3',
                    'duration': 180,
                  },
                  {
                    'id': 's2',
                    'title': 'Brand New Song',
                    'artist': 'Artist B',
                    'suffix': 'flac',
                    'duration': 240,
                  },
                ],
              },
            },
          });
          return http.Response(body, 200);
        }
        return http.Response('not found', 404);
      });

      final createdPlaylist = domain.Playlist(
        id: 'local_pl_1',
        name: 'Great Mix',
        trackCount: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final updatedPlaylist = domain.Playlist(
        id: 'local_pl_1',
        name: 'Great Mix',
        trackCount: 2,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      when(
        () => playlistRepository.createPlaylist(
          any(),
          description: any(named: 'description'),
          coverFile: any(named: 'coverFile'),
          remoteServerId: any(named: 'remoteServerId'),
          remotePlaylistId: any(named: 'remotePlaylistId'),
        ),
      ).thenAnswer((_) async => Success(createdPlaylist));

      when(
        () => playlistRepository.addTracks(any(), any()),
      ).thenAnswer((_) async => const Success(2));

      when(
        () => playlistRepository.watchPlaylists(),
      ).thenAnswer((_) => Stream.value([updatedPlaylist]));

      await http.runWithClient(() async {
        const remotePlaylist = domain.RemotePlaylist(
          id: 'remote_pl_1',
          name: 'Great Mix',
          comment: 'Best songs',
          trackCount: 2,
        );

        final progressEvents = <(int, int, String)>[];
        final result = await repository.importRemotePlaylist(
          serverId,
          remotePlaylist,
          onProgress: (processed, total, trackName) {
            progressEvents.add((processed, total, trackName));
          },
        );

        expect(result is Success<domain.Playlist>, isTrue);
        expect(result.dataOrThrow.name, 'Great Mix');

        // Verify progress callbacks fired
        expect(progressEvents.length, 2);
        expect(progressEvents[0].$1, 1);
        expect(progressEvents[1].$1, 2);

        // Verify upsertTrack was called ONLY for the new track (s2), NOT for s1
        final capturedTracks = verify(
          () => libraryRepository.upsertTrack(captureAny()),
        ).captured.cast<domain.Track>();
        expect(capturedTracks.length, 1);
        expect(capturedTracks.first.remotePath, 'id:s2.flac');
        expect(capturedTracks.first.title, 'Brand New Song');

        // Verify playlistRepository.addTracks was called with BOTH tracks:
        // [existingTrackId, capturedTracks.first.id]
        final capturedTrackIds =
            verify(
                  () =>
                      playlistRepository.addTracks('local_pl_1', captureAny()),
                ).captured.first
                as List<String>;
        expect(capturedTrackIds.length, 2);
        expect(capturedTrackIds[0], existingTrackId);
        expect(capturedTrackIds[1], capturedTracks.first.id);
      }, () => mockClient);
    },
  );

  test(
    'importRemotePlaylist reuses existing local playlist instead of creating duplicate',
    () async {
      const serverId = 'server_sub_dup';
      await database
          .into(database.remoteServers)
          .insert(
            RemoteServersCompanion.insert(
              id: serverId,
              name: 'Subsonic Dup',
              host: 'http://sub.test',
              port: const Value(4533),
              username: 'admin',
              remoteRoot: const Value('/'),
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
              serverType: const Value(domain.ServerType.subsonic),
            ),
          );

      const existingPlId = 'existing_local_pl_99';
      await database
          .into(database.playlists)
          .insert(
            PlaylistsCompanion.insert(
              id: existingPlId,
              name: 'Reused Mix',
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
              updatedAtMs: DateTime.now().millisecondsSinceEpoch,
              remoteServerId: const Value(serverId),
              remotePlaylistId: const Value('remote_pl_reused'),
            ),
          );

      final mockClient = MockClient((request) async {
        if (request.url.path.contains('getPlaylist.view')) {
          final body = json.encode({
            'subsonic-response': {
              'status': 'ok',
              'version': '1.16.1',
              'playlist': {
                'id': 'remote_pl_reused',
                'name': 'Reused Mix',
                'entry': [
                  {
                    'id': 's10',
                    'title': 'Track Ten',
                    'artist': 'Artist Ten',
                    'duration': 150,
                    'suffix': 'mp3',
                  },
                ],
              },
            },
          });
          return http.Response(body, 200);
        }
        return http.Response('not found', 404);
      });

      final updatedPlaylist = domain.Playlist(
        id: existingPlId,
        name: 'Reused Mix',
        trackCount: 1,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      when(
        () => playlistRepository.addTracks(any(), any()),
      ).thenAnswer((_) async => const Success(1));

      when(
        () => playlistRepository.watchPlaylists(),
      ).thenAnswer((_) => Stream.value([updatedPlaylist]));

      await http.runWithClient(() async {
        const remotePlaylist = domain.RemotePlaylist(
          id: 'remote_pl_reused',
          name: 'Reused Mix',
          trackCount: 1,
        );

        final result = await repository.importRemotePlaylist(
          serverId,
          remotePlaylist,
        );

        expect(result is Success<domain.Playlist>, isTrue);
        expect(result.dataOrThrow.id, existingPlId);
        expect(result.dataOrThrow.name, 'Reused Mix');

        // Verify createPlaylist was NEVER called since it reuses the existing playlist
        verifyNever(
          () => playlistRepository.createPlaylist(
            any(),
            description: any(named: 'description'),
            coverFile: any(named: 'coverFile'),
            remoteServerId: any(named: 'remoteServerId'),
            remotePlaylistId: any(named: 'remotePlaylistId'),
          ),
        );

        // Verify addTracks was called for the existing playlist ID
        verify(
          () => playlistRepository.addTracks(existingPlId, captureAny()),
        ).called(1);
      }, () => mockClient);
    },
  );

  test('getRemotePlaylists fetches playlists for subsonic server', () async {
    const serverId = 'server_sub_2';
    await database
        .into(database.remoteServers)
        .insert(
          RemoteServersCompanion.insert(
            id: serverId,
            name: 'Subsonic 2',
            host: 'http://sub.test',
            port: const Value(4533),
            username: 'admin',
            remoteRoot: const Value('/'),
            createdAtMs: DateTime.now().millisecondsSinceEpoch,
            serverType: const Value(domain.ServerType.subsonic),
          ),
        );

    final mockClient = MockClient((request) async {
      final body = json.encode({
        'subsonic-response': {
          'status': 'ok',
          'version': '1.16.1',
          'playlists': {
            'playlist': [
              {
                'id': 'pl_abc',
                'name': 'Party Playlist',
                'songCount': 15,
                'duration': 3600,
              },
            ],
          },
        },
      });
      return http.Response(body, 200);
    });

    await http.runWithClient(() async {
      final result = await repository.getRemotePlaylists(serverId);
      expect(result is Success<List<domain.RemotePlaylist>>, isTrue);
      final list = result.dataOrThrow;
      expect(list.length, 1);
      expect(list.first.id, 'pl_abc');
      expect(list.first.name, 'Party Playlist');
      expect(list.first.trackCount, 15);
    }, () => mockClient);
  });
}
