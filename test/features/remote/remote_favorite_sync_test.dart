// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart' as db;
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:ember_audio/features/library/data/repositories/library_repository_impl.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/playlists/data/mood_playlist_service.dart';
import 'package:ember_audio/features/remote/data/repositories/remote_repository_impl.dart';
import 'package:ember_audio/features/remote/data/services/background_http_downloader.dart';
import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart';
import 'package:ember_audio/features/remote/data/services/plex_service.dart';
import 'package:ember_audio/features/remote/data/services/subsonic_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';

class MockArtworkThumbnailService extends Mock
    implements ArtworkThumbnailService {}

class MockTrackTagRepository extends Mock implements TrackTagRepository {}

class MockMoodPlaylistService extends Mock implements MoodPlaylistService {}

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class MockDownloadKeepAliveService extends Mock
    implements DownloadKeepAliveService {}

class MockBackgroundHttpDownloader extends Mock
    implements BackgroundHttpDownloader {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final subsonicServer = RemoteServer(
    id: 'subsonic-1',
    name: 'Navidrome Server',
    host: 'http://navidrome.local',
    port: 4533,
    username: 'admin',
    remoteRoot: '/',
    serverType: ServerType.subsonic,
    createdAt: DateTime.now(),
  );

  final plexServer = RemoteServer(
    id: 'plex-1',
    name: 'Plex Server',
    host: 'http://plex.local',
    port: 32400,
    username: 'admin',
    remoteRoot: '/',
    serverType: ServerType.plex,
    createdAt: DateTime.now(),
  );

  group('SubsonicService star & unstar', () {
    const service = SubsonicService();

    test(
      'star sends GET to star.view with track id and returns true on ok status',
      () async {
        Uri? capturedUri;
        final mockClient = MockClient((request) async {
          capturedUri = request.url;
          expect(request.method, 'GET');
          return http.Response(
            jsonEncode({
              'subsonic-response': {'status': 'ok', 'version': '1.16.1'},
            }),
            200,
          );
        });

        final result = await service.star(
          subsonicServer,
          'secret',
          trackId: 'id:song-42.flac',
          client: mockClient,
        );

        expect(result, isTrue);
        expect(capturedUri, isNotNull);
        expect(capturedUri!.path, contains('star.view'));
        expect(capturedUri!.queryParameters['id'], 'song-42');
        expect(capturedUri!.queryParameters['u'], 'admin');
      },
    );

    test(
      'unstar sends GET to unstar.view with track id and returns true on ok status',
      () async {
        Uri? capturedUri;
        final mockClient = MockClient((request) async {
          capturedUri = request.url;
          expect(request.method, 'GET');
          return http.Response(
            jsonEncode({
              'subsonic-response': {'status': 'ok', 'version': '1.16.1'},
            }),
            200,
          );
        });

        final result = await service.unstar(
          subsonicServer,
          'secret',
          trackId: 'id:song-42.flac',
          client: mockClient,
        );

        expect(result, isTrue);
        expect(capturedUri, isNotNull);
        expect(capturedUri!.path, contains('unstar.view'));
        expect(capturedUri!.queryParameters['id'], 'song-42');
      },
    );

    test('star supports albumId and artistId', () async {
      Uri? capturedUri;
      final mockClient = MockClient((request) async {
        capturedUri = request.url;
        return http.Response(
          jsonEncode({
            'subsonic-response': {'status': 'ok', 'version': '1.16.1'},
          }),
          200,
        );
      });

      final result = await service.star(
        subsonicServer,
        'secret',
        albumId: 'id:alb-123',
        artistId: 'id:art-456',
        client: mockClient,
      );

      expect(result, isTrue);
      expect(capturedUri!.queryParameters['albumId'], 'alb-123');
      expect(capturedUri!.queryParameters['artistId'], 'art-456');
    });

    test('star/unstar handles error gracefully and returns false', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });

      final result = await service.star(
        subsonicServer,
        'secret',
        trackId: '123',
        client: mockClient,
      );
      expect(result, isFalse);
    });

    test(
      'getStarredAlbumIds parses album list from getStarred2.view',
      () async {
        Uri? capturedUri;
        final mockClient = MockClient((request) async {
          capturedUri = request.url;
          return http.Response(
            jsonEncode({
              'subsonic-response': {
                'status': 'ok',
                'version': '1.16.1',
                'starred2': {
                  'album': [
                    {'id': 'alb-1', 'name': 'Album One'},
                    {'id': 'alb-2', 'name': 'Album Two'},
                  ],
                },
              },
            }),
            200,
          );
        });

        final ids = await service.getStarredAlbumIds(
          subsonicServer,
          'secret',
          client: mockClient,
        );

        expect(capturedUri!.path, contains('getStarred2.view'));
        expect(ids, equals({'alb-1', 'alb-2'}));
      },
    );

    test('getStarredAlbumIds returns null on HTTP error', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Server Error', 500);
      });

      final ids = await service.getStarredAlbumIds(
        subsonicServer,
        'secret',
        client: mockClient,
      );

      expect(ids, isNull);
    });
  });

  group('PlexService star & unstar', () {
    const service = PlexService();

    test(
      'star sends PUT to /:/rate with rating=10 and X-Plex-Token header',
      () async {
        Uri? capturedUri;
        Map<String, String>? capturedHeaders;
        final mockClient = MockClient((request) async {
          capturedUri = request.url;
          capturedHeaders = request.headers;
          expect(request.method, 'PUT');
          return http.Response('', 200);
        });

        final result = await service.star(
          plexServer,
          'plex-token-xyz',
          'item:98765.mp3',
          client: mockClient,
        );

        expect(result, isTrue);
        expect(capturedUri, isNotNull);
        expect(capturedUri!.path, '/:/rate');
        expect(capturedUri!.queryParameters['key'], '98765');
        expect(
          capturedUri!.queryParameters['identifier'],
          'com.plexapp.plugins.library',
        );
        expect(capturedUri!.queryParameters['rating'], '10');
        expect(capturedHeaders!['X-Plex-Token'], 'plex-token-xyz');
      },
    );

    test('unstar sends PUT to /:/rate with rating=-1', () async {
      Uri? capturedUri;
      final mockClient = MockClient((request) async {
        capturedUri = request.url;
        expect(request.method, 'PUT');
        return http.Response('', 200);
      });

      final result = await service.unstar(
        plexServer,
        'plex-token-xyz',
        '/library/metadata/98765',
        client: mockClient,
      );

      expect(result, isTrue);
      expect(capturedUri!.path, '/:/rate');
      expect(capturedUri!.queryParameters['key'], '98765');
      expect(capturedUri!.queryParameters['rating'], '-1');
    });

    test(
      'star/unstar handles HTTP errors gracefully and returns false',
      () async {
        final mockClient = MockClient((request) async {
          return http.Response('Forbidden', 403);
        });

        final result = await service.star(
          plexServer,
          'invalid-token',
          'item:999',
          client: mockClient,
        );
        expect(result, isFalse);
      },
    );

    test(
      'getStarredAlbumIds fetches type=9 albums across music sections with userRating >= 9',
      () async {
        final requestedPaths = <String>[];
        final mockClient = MockClient((request) async {
          requestedPaths.add(
            '${request.url.path}${request.url.hasQuery ? '?${request.url.query}' : ''}',
          );
          if (request.url.path == '/library/sections') {
            return http.Response(
              jsonEncode({
                'MediaContainer': {
                  'Directory': [
                    {'key': '1', 'type': 'movie', 'title': 'Movies'},
                    {'key': '2', 'type': 'artist', 'title': 'Music'},
                  ],
                },
              }),
              200,
            );
          }
          if (request.url.path == '/library/sections/2/all') {
            expect(request.url.queryParameters['type'], '9');
            return http.Response(
              jsonEncode({
                'MediaContainer': {
                  'Metadata': [
                    {
                      'ratingKey': '101',
                      'title': 'Fav Album',
                      'userRating': 10.0,
                    },
                    {
                      'ratingKey': '102',
                      'title': 'Mid Album',
                      'userRating': 6.0,
                    },
                    {'ratingKey': '103', 'title': 'Unrated Album'},
                  ],
                },
              }),
              200,
            );
          }
          return http.Response('Not Found', 404);
        });

        final ids = await service.getStarredAlbumIds(
          plexServer,
          'plex-token-xyz',
          client: mockClient,
        );

        expect(ids, equals({'101'}));
        expect(requestedPaths, contains('/library/sections'));
        expect(requestedPaths, contains('/library/sections/2/all?type=9'));
      },
    );

    test('getStarredAlbumIds returns null on HTTP failure', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Unauthorized', 401);
      });

      final ids = await service.getStarredAlbumIds(
        plexServer,
        'bad-token',
        client: mockClient,
      );

      expect(ids, isNull);
    });
  });

  group('LibraryRepositoryImpl remote favorite synchronization', () {
    late db.AppDatabase database;
    late MockFlutterSecureStorage secureStorage;
    late LibraryRepositoryImpl libraryRepo;
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('fav_remote_test_');
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
            if (methodCall.method == 'getApplicationDocumentsDirectory') {
              return tempDir.path;
            }
            return null;
          });

      database = db.AppDatabase(NativeDatabase.memory());
      secureStorage = MockFlutterSecureStorage();

      libraryRepo = LibraryRepositoryImpl(
        database,
        MockArtworkThumbnailService(),
        MockTrackTagRepository(),
        MockMoodPlaylistService(),
        secureStorage: secureStorage,
      );

      // Insert servers into DB
      await database
          .into(database.remoteServers)
          .insert(
            db.RemoteServersCompanion.insert(
              id: 'subsonic-1',
              name: 'Navidrome',
              host: 'http://navidrome.local',
              port: const Value(4533),
              username: 'user',
              remoteRoot: const Value('/'),
              serverType: const Value(ServerType.subsonic),
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
            ),
          );

      await database
          .into(database.remoteServers)
          .insert(
            db.RemoteServersCompanion.insert(
              id: 'plex-1',
              name: 'Plex',
              host: 'http://plex.local',
              port: const Value(32400),
              username: 'user',
              remoteRoot: const Value('/'),
              serverType: const Value(ServerType.plex),
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
            ),
          );

      when(
        () => secureStorage.read(key: 'remote_credential_subsonic-1'),
      ).thenAnswer((_) async => 'subsonic-pass');
      when(
        () => secureStorage.read(key: 'remote_credential_plex-1'),
      ).thenAnswer((_) async => 'plex-token');
      when(
        () => secureStorage.read(
          key: any(named: 'key', that: startsWith('sftp_password_')),
        ),
      ).thenAnswer((_) async => null);

      // Insert a Subsonic remote track
      await database
          .into(database.tracks)
          .insert(
            db.TracksCompanion.insert(
              id: 'subsonic-track-1',
              path: 'remote://subsonic-1/id:sub-100.flac',
              title: 'Navidrome Song',
              format: 'flac',
              source: TrackSource.remote,
              remotePath: const Value('id:sub-100.flac'),
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
            ),
          );

      // Insert a Plex remote track
      await database
          .into(database.tracks)
          .insert(
            db.TracksCompanion.insert(
              id: 'plex-track-1',
              path: 'remote://plex-1/item:plex-200.mp3',
              title: 'Plex Song',
              format: 'mp3',
              source: TrackSource.remote,
              remotePath: const Value('item:plex-200.mp3'),
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
            ),
          );

      // Insert a local non-remote track
      await database
          .into(database.tracks)
          .insert(
            db.TracksCompanion.insert(
              id: 'local-track-1',
              path: '${tempDir.path}/local.mp3',
              title: 'Local Song',
              format: 'mp3',
              source: TrackSource.local,
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
            ),
          );
    });

    tearDown(() async {
      await database.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test(
      'syncRemoteFavoriteForTrack calls star on Navidrome when favoriting',
      () async {
        Uri? capturedUri;
        final mockClient = MockClient((request) async {
          capturedUri = request.url;
          return http.Response(
            jsonEncode({
              'subsonic-response': {'status': 'ok', 'version': '1.16.1'},
            }),
            200,
          );
        });

        final ok = await libraryRepo.syncRemoteFavoriteForTrack(
          'subsonic-track-1',
          true,
          client: mockClient,
        );

        expect(ok, isTrue);
        expect(capturedUri, isNotNull);
        expect(capturedUri!.path, contains('star.view'));
        expect(capturedUri!.queryParameters['id'], 'sub-100');
      },
    );

    test(
      'syncRemoteFavoriteForTrack calls unstar on Navidrome when unfavoriting',
      () async {
        Uri? capturedUri;
        final mockClient = MockClient((request) async {
          capturedUri = request.url;
          return http.Response(
            jsonEncode({
              'subsonic-response': {'status': 'ok', 'version': '1.16.1'},
            }),
            200,
          );
        });

        final ok = await libraryRepo.syncRemoteFavoriteForTrack(
          'subsonic-track-1',
          false,
          client: mockClient,
        );

        expect(ok, isTrue);
        expect(capturedUri, isNotNull);
        expect(capturedUri!.path, contains('unstar.view'));
        expect(capturedUri!.queryParameters['id'], 'sub-100');
      },
    );

    test(
      'syncRemoteFavoriteForTrack calls star on Plex with rating 10',
      () async {
        Uri? capturedUri;
        final mockClient = MockClient((request) async {
          capturedUri = request.url;
          return http.Response('', 200);
        });

        final ok = await libraryRepo.syncRemoteFavoriteForTrack(
          'plex-track-1',
          true,
          client: mockClient,
        );

        expect(ok, isTrue);
        expect(capturedUri, isNotNull);
        expect(capturedUri!.path, '/:/rate');
        expect(capturedUri!.queryParameters['key'], 'plex-200');
        expect(capturedUri!.queryParameters['rating'], '10');
      },
    );

    test(
      'syncRemoteFavoriteForTrack calls unstar on Plex with rating -1',
      () async {
        Uri? capturedUri;
        final mockClient = MockClient((request) async {
          capturedUri = request.url;
          return http.Response('', 200);
        });

        final ok = await libraryRepo.syncRemoteFavoriteForTrack(
          'plex-track-1',
          false,
          client: mockClient,
        );

        expect(ok, isTrue);
        expect(capturedUri, isNotNull);
        expect(capturedUri!.path, '/:/rate');
        expect(capturedUri!.queryParameters['key'], 'plex-200');
        expect(capturedUri!.queryParameters['rating'], '-1');
      },
    );

    test(
      'syncRemoteFavoriteForTrack returns false for local tracks without network calls',
      () async {
        var called = false;
        final mockClient = MockClient((request) async {
          called = true;
          return http.Response('', 200);
        });

        final ok = await libraryRepo.syncRemoteFavoriteForTrack(
          'local-track-1',
          true,
          client: mockClient,
        );

        expect(ok, isFalse);
        expect(called, isFalse);
      },
    );

    test(
      'toggleTrackFavorite updates database and triggers remote sync',
      () async {
        final res = await libraryRepo.toggleTrackFavorite('subsonic-track-1');
        expect(res.isSuccess, isTrue);
        expect(res.dataOrThrow, isTrue);

        final trackInDb = await (database.select(
          database.tracks,
        )..where((t) => t.id.equals('subsonic-track-1'))).getSingle();
        expect(trackInDb.isFavorite, isTrue);
      },
    );

    test(
      'syncRemoteFavoriteForAlbum stars and unstars album on Navidrome',
      () async {
        await database
            .into(database.albums)
            .insert(
              db.AlbumsCompanion.insert(
                id: 'subsonic-alb-1',
                title: 'Navidrome Album',
              ),
            );
        await (database.update(database.tracks)
              ..where((t) => t.id.equals('subsonic-track-1')))
            .write(const db.TracksCompanion(albumId: Value('subsonic-alb-1')));

        final capturedUris = <Uri>[];
        final mockClient = MockClient((request) async {
          capturedUris.add(request.url);
          if (request.url.path.contains('getSong.view')) {
            return http.Response(
              jsonEncode({
                'subsonic-response': {
                  'status': 'ok',
                  'version': '1.16.1',
                  'song': {
                    'id': 'sub-100',
                    'title': 'Navidrome Song',
                    'albumId': 'nav-remote-alb-42',
                  },
                },
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'subsonic-response': {'status': 'ok', 'version': '1.16.1'},
            }),
            200,
          );
        });

        final starOk = await libraryRepo.syncRemoteFavoriteForAlbum(
          'subsonic-alb-1',
          true,
          client: mockClient,
        );
        expect(starOk, isTrue);
        expect(capturedUris.last.path, contains('star.view'));
        expect(
          capturedUris.last.queryParameters['albumId'],
          'nav-remote-alb-42',
        );

        final unstarOk = await libraryRepo.syncRemoteFavoriteForAlbum(
          'subsonic-alb-1',
          false,
          client: mockClient,
        );
        expect(unstarOk, isTrue);
        expect(capturedUris.last.path, contains('unstar.view'));
        expect(
          capturedUris.last.queryParameters['albumId'],
          'nav-remote-alb-42',
        );
      },
    );

    test(
      'syncRemoteFavoriteForAlbum stars and unstars album on Plex via parentRatingKey',
      () async {
        await database
            .into(database.albums)
            .insert(
              db.AlbumsCompanion.insert(id: 'plex-alb-1', title: 'Plex Album'),
            );
        await (database.update(database.tracks)
              ..where((t) => t.id.equals('plex-track-1')))
            .write(const db.TracksCompanion(albumId: Value('plex-alb-1')));

        final capturedRequests = <http.Request>[];
        final mockClient = MockClient((request) async {
          capturedRequests.add(request);
          if (request.url.path == '/library/metadata/plex-200') {
            return http.Response(
              jsonEncode({
                'MediaContainer': {
                  'Metadata': [
                    {
                      'ratingKey': 'plex-200',
                      'parentRatingKey': 'plex-alb-777',
                      'title': 'Plex Song',
                    },
                  ],
                },
              }),
              200,
            );
          }
          return http.Response('', 200);
        });

        final starOk = await libraryRepo.syncRemoteFavoriteForAlbum(
          'plex-alb-1',
          true,
          client: mockClient,
        );
        expect(starOk, isTrue);
        expect(capturedRequests.last.method, 'PUT');
        expect(capturedRequests.last.url.path, '/:/rate');
        expect(
          capturedRequests.last.url.queryParameters['key'],
          'plex-alb-777',
        );
        expect(capturedRequests.last.url.queryParameters['rating'], '10');

        final unstarOk = await libraryRepo.syncRemoteFavoriteForAlbum(
          'plex-alb-1',
          false,
          client: mockClient,
        );
        expect(unstarOk, isTrue);
        expect(capturedRequests.last.url.path, '/:/rate');
        expect(
          capturedRequests.last.url.queryParameters['key'],
          'plex-alb-777',
        );
        expect(capturedRequests.last.url.queryParameters['rating'], '-1');
      },
    );

    test(
      'syncRemoteFavoriteForAlbum resolves remote track in mixed local/remote album and ignores local-only albums',
      () async {
        await database
            .into(database.albums)
            .insert(
              db.AlbumsCompanion.insert(id: 'mixed-alb', title: 'Mixed Album'),
            );
        await database
            .into(database.albums)
            .insert(
              db.AlbumsCompanion.insert(
                id: 'local-only-alb',
                title: 'Local Album',
              ),
            );
        await (database.update(database.tracks)
              ..where((t) => t.id.equals('local-track-1')))
            .write(const db.TracksCompanion(albumId: Value('local-only-alb')));

        await database
            .into(database.tracks)
            .insert(
              db.TracksCompanion.insert(
                id: 'mixed-local-track',
                path: '${tempDir.path}/mixed_local.mp3',
                title: 'Local Track',
                albumId: const Value('mixed-alb'),
                format: 'mp3',
                source: TrackSource.local,
                createdAtMs: DateTime.now().millisecondsSinceEpoch,
              ),
            );
        await (database.update(database.tracks)
              ..where((t) => t.id.equals('subsonic-track-1')))
            .write(const db.TracksCompanion(albumId: Value('mixed-alb')));

        var localNetworkCalled = false;
        final localClient = MockClient((request) async {
          localNetworkCalled = true;
          return http.Response('', 200);
        });
        final localResult = await libraryRepo.syncRemoteFavoriteForAlbum(
          'local-only-alb',
          true,
          client: localClient,
        );
        expect(localResult, isFalse);
        expect(localNetworkCalled, isFalse);

        final mixedClient = MockClient((request) async {
          if (request.url.path.contains('getSong.view')) {
            return http.Response(
              jsonEncode({
                'subsonic-response': {
                  'status': 'ok',
                  'song': {'id': 'sub-100', 'albumId': 'nav-mixed-9'},
                },
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'subsonic-response': {'status': 'ok'},
            }),
            200,
          );
        });
        final mixedResult = await libraryRepo.syncRemoteFavoriteForAlbum(
          'mixed-alb',
          true,
          client: mixedClient,
        );
        expect(mixedResult, isTrue);
      },
    );
  });

  group('RemoteRepositoryImpl setRemoteTrackFavorite', () {
    late db.AppDatabase database;
    late MockFlutterSecureStorage secureStorage;
    late RemoteRepositoryImpl remoteRepo;

    setUp(() async {
      const connectivityChannel = MethodChannel(
        'dev.fluttercommunity.plus/connectivity',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(connectivityChannel, (call) async {
            if (call.method == 'check') {
              return ['wifi'];
            }
            return null;
          });

      database = db.AppDatabase(NativeDatabase.memory());
      secureStorage = MockFlutterSecureStorage();

      final libRepo = LibraryRepositoryImpl(
        database,
        MockArtworkThumbnailService(),
        MockTrackTagRepository(),
        MockMoodPlaylistService(),
        secureStorage: secureStorage,
      );

      remoteRepo = RemoteRepositoryImpl(
        database,
        secureStorage,
        libRepo,
        MockTrackTagRepository(),
        MockDownloadKeepAliveService(),
        MockBackgroundHttpDownloader(),
      );

      await database
          .into(database.remoteServers)
          .insert(
            db.RemoteServersCompanion.insert(
              id: 'subsonic-1',
              name: 'Navidrome',
              host: 'http://navidrome.local',
              port: const Value(4533),
              username: 'user',
              remoteRoot: const Value('/'),
              serverType: const Value(ServerType.subsonic),
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
            ),
          );

      when(
        () => secureStorage.read(key: 'remote_credential_subsonic-1'),
      ).thenAnswer((_) async => 'subsonic-pass');
    });

    tearDown(() async {
      await database.close();
    });

    test('setRemoteTrackFavorite gracefully executes remote star call', () async {
      final track = Track(
        id: 'sub-track-1',
        path: 'remote://subsonic-1/id:12345.mp3',
        title: 'Song',
        artist: 'Artist',
        album: 'Album',
        durationMs: 3000,
        format: 'mp3',
        source: TrackSource.remote,
        remotePath: 'id:12345.mp3',
        createdAt: DateTime.now(),
      );

      // Will fail gracefully as host is offline/unmocked, returning Success(false)
      final result = await remoteRepo.setRemoteTrackFavorite(
        track,
        isFavorite: true,
      );
      expect(result.isSuccess, isTrue);
      expect(result.dataOrThrow, isFalse);
    });

    test(
      'syncRemoteAlbumFavorites pulls Navidrome starred albums and preserves local-only albums',
      () async {
        await database
            .into(database.albums)
            .insert(
              db.AlbumsCompanion.insert(
                id: 'local-alb-starred',
                title: 'Starred Remote Album',
                isFavorite: const Value(false),
              ),
            );
        await database
            .into(database.albums)
            .insert(
              db.AlbumsCompanion.insert(
                id: 'local-alb-unstarred',
                title: 'Unstarred Remote Album',
                isFavorite: const Value(true),
              ),
            );
        await database
            .into(database.albums)
            .insert(
              db.AlbumsCompanion.insert(
                id: 'local-alb-only',
                title: 'Pure Local Album',
                isFavorite: const Value(true),
              ),
            );

        final now = DateTime.now().millisecondsSinceEpoch;
        await database
            .into(database.tracks)
            .insert(
              db.TracksCompanion.insert(
                id: 'tr-1',
                path: 'remote://subsonic-1/id:1.flac',
                title: 'Song 1',
                albumId: const Value('local-alb-starred'),
                format: 'flac',
                source: TrackSource.remote,
                createdAtMs: now,
              ),
            );
        await database
            .into(database.tracks)
            .insert(
              db.TracksCompanion.insert(
                id: 'tr-2',
                path: 'remote://subsonic-1/id:2.flac',
                title: 'Song 2',
                albumId: const Value('local-alb-unstarred'),
                format: 'flac',
                source: TrackSource.remote,
                createdAtMs: now,
              ),
            );

        final mockClient = MockClient((request) async {
          expect(request.url.path, contains('getStarred2.view'));
          return http.Response(
            jsonEncode({
              'subsonic-response': {
                'status': 'ok',
                'starred2': {
                  'album': [
                    {'id': 'remote-alb-1', 'name': 'Starred Remote Album'},
                  ],
                },
              },
            }),
            200,
          );
        });

        final updatedCount = await remoteRepo.syncRemoteAlbumFavorites(
          server: subsonicServer,
          credential: 'subsonic-pass',
          remoteAlbumIdToTrackIds: {
            'remote-alb-1': {'tr-1'},
            'remote-alb-2': {'tr-2'},
          },
          client: mockClient,
        );

        expect(updatedCount, 2);

        final starredRow = await (database.select(
          database.albums,
        )..where((a) => a.id.equals('local-alb-starred'))).getSingle();
        final unstarredRow = await (database.select(
          database.albums,
        )..where((a) => a.id.equals('local-alb-unstarred'))).getSingle();
        final localOnlyRow = await (database.select(
          database.albums,
        )..where((a) => a.id.equals('local-alb-only'))).getSingle();

        expect(starredRow.isFavorite, isTrue);
        expect(unstarredRow.isFavorite, isFalse);
        expect(localOnlyRow.isFavorite, isTrue);
      },
    );

    test(
      'syncRemoteAlbumFavorites pulls Plex rated albums and skips update on error',
      () async {
        await database
            .into(database.albums)
            .insert(
              db.AlbumsCompanion.insert(
                id: 'plex-local-alb-1',
                title: 'Plex Favorite Album',
                isFavorite: const Value(false),
              ),
            );
        await database
            .into(database.tracks)
            .insert(
              db.TracksCompanion.insert(
                id: 'plex-tr-1',
                path: 'remote://plex-1/item:501.mp3',
                title: 'Plex Song',
                albumId: const Value('plex-local-alb-1'),
                format: 'mp3',
                source: TrackSource.remote,
                createdAtMs: DateTime.now().millisecondsSinceEpoch,
              ),
            );

        final plexClient = MockClient((request) async {
          if (request.url.path == '/library/sections') {
            return http.Response(
              jsonEncode({
                'MediaContainer': {
                  'Directory': [
                    {'key': '3', 'type': 'artist', 'title': 'Music'},
                  ],
                },
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'MediaContainer': {
                'Metadata': [
                  {'ratingKey': 'plex-alb-900', 'userRating': 10.0},
                ],
              },
            }),
            200,
          );
        });

        final updated = await remoteRepo.syncRemoteAlbumFavorites(
          server: plexServer,
          credential: 'plex-token',
          remoteAlbumIdToTrackIds: {
            'plex-alb-900': {'plex-tr-1'},
          },
          client: plexClient,
        );
        expect(updated, 1);

        var row = await (database.select(
          database.albums,
        )..where((a) => a.id.equals('plex-local-alb-1'))).getSingle();
        expect(row.isFavorite, isTrue);

        final failingClient = MockClient((request) async {
          return http.Response('Error', 500);
        });
        final updatedOnFailure = await remoteRepo.syncRemoteAlbumFavorites(
          server: plexServer,
          credential: 'plex-token',
          remoteAlbumIdToTrackIds: {
            'plex-alb-900': {'plex-tr-1'},
          },
          client: failingClient,
        );
        expect(updatedOnFailure, 0);

        row = await (database.select(
          database.albums,
        )..where((a) => a.id.equals('plex-local-alb-1'))).getSingle();
        expect(row.isFavorite, isTrue);
      },
    );
  });
}
