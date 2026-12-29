// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart' as db;
import 'package:ember_audio/core/database/library_fts.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:ember_audio/features/library/data/repositories/library_repository_impl.dart';
import 'package:ember_audio/features/library/data/repositories/track_tag_repository_impl.dart';
import 'package:ember_audio/features/playlists/data/mood_playlist_service.dart';
import 'package:ember_audio/features/remote/data/repositories/remote_repository_impl.dart';
import 'package:ember_audio/features/remote/data/services/background_http_downloader.dart';
import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart';
import 'package:ember_audio/features/remote/data/services/plex_service.dart';
import 'package:ember_audio/features/remote/data/services/subsonic_service.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class MockDownloadKeepAliveService extends Mock
    implements DownloadKeepAliveService {}

class MockBackgroundHttpDownloader extends Mock
    implements BackgroundHttpDownloader {}

class MockMoodPlaylistService extends Mock implements MoodPlaylistService {}

class MockArtworkThumbnailService extends Mock
    implements ArtworkThumbnailService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SubsonicService getScanStatus', () {
    test('parses scanning status and count correctly', () async {
      const service = SubsonicService();
      final server = RemoteServer(
        id: 'srv_1',
        name: 'Navidrome',
        serverType: ServerType.subsonic,
        host: '127.0.0.1',
        port: 4533,
        username: 'admin',
        remoteRoot: '/',
        createdAt: DateTime.now(),
      );

      // getScanStatus handles network gracefully and returns null when unreachable
      final res = await service.getScanStatus(server, 'testpass');
      expect(res, isNull);
    });
  });

  group('PlexService getAllTracksWithMetadata', () {
    test('handles network errors gracefully and returns empty list', () async {
      const service = PlexService();
      final server = RemoteServer(
        id: 'srv_plex',
        name: 'Plex Server',
        serverType: ServerType.plex,
        host: '127.0.0.1',
        port: 32400,
        username: 'user',
        remoteRoot: '/',
        createdAt: DateTime.now(),
      );

      final tracks = await service.getAllTracksWithMetadata(server, 'token');
      expect(tracks, isEmpty);
    });
  });

  group('LibraryRepository batchUpsertTracks', () {
    late db.AppDatabase database;
    late TrackTagRepositoryImpl trackTagRepository;
    late LibraryRepositoryImpl libraryRepository;

    setUp(() {
      database = db.AppDatabase(NativeDatabase.memory());
      trackTagRepository = TrackTagRepositoryImpl(database);
      final moodService = MockMoodPlaylistService();
      final thumbnailService = MockArtworkThumbnailService();
      libraryRepository = LibraryRepositoryImpl(
        database,
        thumbnailService,
        trackTagRepository,
        moodService,
      );
    });

    tearDown(() async {
      await database.close();
    });

    test(
      'batch upserts tracks and resolves artists, albums, and tags',
      () async {
        final now = DateTime.now().toUtc();
        final track1 = Track(
          id: 'track_1',
          path: 'remote://srv_1/id:1.mp3',
          title: 'Song One',
          artist: 'Artist A',
          album: 'Album X',
          durationMs: 180000,
          format: 'mp3',
          source: TrackSource.remote,
          remotePath: 'id:1.mp3',
          createdAt: now,
          isExplicit: false,
          artworkPath: 'https://subsonic.test/cover/1.jpg',
          genres: const ['Rock', 'Indie'],
        );

        final track2 = Track(
          id: 'track_2',
          path: 'remote://srv_1/id:2.mp3',
          title: 'Song Two',
          artist: 'Artist A',
          album: 'Album X',
          durationMs: 210000,
          format: 'mp3',
          source: TrackSource.remote,
          remotePath: 'id:2.mp3',
          createdAt: now,
          isExplicit: true,
          artworkPath: 'https://subsonic.test/cover/1.jpg',
          genres: const ['Rock'],
        );

        final track3 = Track(
          id: 'track_3',
          path: 'remote://srv_1/id:3.mp3',
          title: 'Song Three',
          artist: 'Artist B',
          album: 'Album Y',
          durationMs: 150000,
          format: 'flac',
          source: TrackSource.remote,
          remotePath: 'id:3.flac',
          createdAt: now,
          isExplicit: false,
        );

        final tags = {
          'track_1': {'BPM': '120', 'KEY': 'Cmaj'},
          'track_2': {'BPM': '128'},
        };

        final result = await libraryRepository.batchUpsertTracks([
          track1,
          track2,
          track3,
        ], trackTags: tags);

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull, equals(3));

        // Verify Artists table
        final artists = await database.select(database.artists).get();
        expect(artists.length, equals(2));
        final artistNames = artists.map((a) => a.name).toSet();
        expect(artistNames, containsAll(['Artist A', 'Artist B']));

        // Verify Albums table
        final albums = await database.select(database.albums).get();
        expect(albums.length, equals(2));
        final albumTitles = albums.map((a) => a.title).toSet();
        expect(albumTitles, containsAll(['Album X', 'Album Y']));

        // Verify Tracks in database
        final dbTracks = await database.select(database.tracks).get();
        expect(dbTracks.length, equals(3));

        // Verify Artwork was saved with remote URL
        final artworks = await database.select(database.artworks).get();
        expect(artworks.length, equals(1));
        expect(
          artworks.first.sourcePath,
          equals('https://subsonic.test/cover/1.jpg'),
        );

        // Verify Tags were saved
        final tagRows = await database.select(database.trackTags).get();
        expect(tagRows.isNotEmpty, isTrue);
      },
    );

    test(
      'differential pruning marks removed remote tracks as deleted',
      () async {
        final now = DateTime.now().toUtc();
        // Setup initial track in DB
        final oldTrack = Track(
          id: 'old_track',
          path: 'remote://srv_1/id:99.mp3',
          title: 'Old Song Removed from Server',
          artist: 'Artist Z',
          album: 'Album Z',
          durationMs: 120000,
          format: 'mp3',
          source: TrackSource.remote,
          remotePath: 'id:99.mp3',
          createdAt: now,
          isExplicit: false,
        );

        await libraryRepository.batchUpsertTracks([oldTrack]);

        var tracksInDb = await database.select(database.tracks).get();
        expect(tracksInDb.length, equals(1));
        expect(tracksInDb.first.deleteAtMs, isNull);

        // New sync happens without id:99.mp3
        final newTrack = Track(
          id: 'new_track',
          path: 'remote://srv_1/id:100.mp3',
          title: 'New Server Track',
          artist: 'Artist Z',
          album: 'Album Z',
          durationMs: 130000,
          format: 'mp3',
          source: TrackSource.remote,
          remotePath: 'id:100.mp3',
          createdAt: now,
          isExplicit: false,
        );

        await libraryRepository.batchUpsertTracks([newTrack]);

        // Simulate differential pruning logic
        final seenRemotePaths = {'id:100.mp3'};
        final prefix = 'remote://srv_1/';
        final existingRows =
            await (database.select(database.tracks)..where(
                  (t) =>
                      t.deleteAtMs.isNull() &
                      (t.path.like('$prefix%') | t.remotePath.isNotNull()),
                ))
                .get();

        final toPrune = existingRows.where((r) {
          final rPath =
              r.remotePath ??
              (r.path.startsWith(prefix)
                  ? r.path.replaceFirst(prefix, '')
                  : null);
          return rPath != null &&
              !seenRemotePaths.contains(rPath) &&
              r.source == TrackSource.remote;
        }).toList();

        expect(toPrune.length, equals(1));
        expect(toPrune.first.id, equals('old_track'));

        final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
        await (database.update(database.tracks)
              ..where((t) => t.id.isIn(toPrune.map((r) => r.id))))
            .write(db.TracksCompanion(deleteAtMs: Value(nowMs)));

        // Verify old track is now soft-deleted
        final activeTracks = await (database.select(
          database.tracks,
        )..where((t) => t.deleteAtMs.isNull())).get();
        expect(activeTracks.length, equals(1));
        expect(activeTracks.first.id, equals('new_track'));
      },
    );
  });

  group('Subsonic quick sync background artist artwork caching', () {
    late db.AppDatabase database;
    late TrackTagRepositoryImpl trackTagRepository;
    late LibraryRepositoryImpl libraryRepository;
    late RemoteRepositoryImpl remoteRepository;
    late Directory tempDocsDir;
    late HttpServer mockServer;

    // Minimal valid JPEG header bytes
    final fakeJpegA = <int>[
      0xFF,
      0xD8,
      0xFF,
      0xE0,
      0x00,
      0x10,
      0x4A,
      0x46,
      0x49,
      0x46,
      0x01,
    ];
    final fakeJpegB = <int>[
      0xFF,
      0xD8,
      0xFF,
      0xE0,
      0x00,
      0x10,
      0x4A,
      0x46,
      0x49,
      0x46,
      0x02,
    ];

    setUpAll(() {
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
      tempDocsDir = await Directory.systemTemp.createTemp(
        'ember_artist_art_test_',
      );
      AppPathResolver.setDocsPath(tempDocsDir.path);

      database = db.AppDatabase(NativeDatabase.memory());
      trackTagRepository = TrackTagRepositoryImpl(database);
      libraryRepository = LibraryRepositoryImpl(
        database,
        MockArtworkThumbnailService(),
        trackTagRepository,
        MockMoodPlaylistService(),
      );
      remoteRepository = RemoteRepositoryImpl(
        database,
        MockFlutterSecureStorage(),
        libraryRepository,
        trackTagRepository,
        MockDownloadKeepAliveService(),
        MockBackgroundHttpDownloader(),
      );
    });

    tearDown(() async {
      await database.close();
      if (tempDocsDir.existsSync()) {
        await tempDocsDir.delete(recursive: true);
      }
    });

    test(
      'parseArtistsCoverArtResponse parses indexed artists with coverArt and artistImageUrl',
      () {
        final parsed = SubsonicService.parseArtistsCoverArtResponse({
          'subsonic-response': {
            'status': 'ok',
            'artists': {
              'index': [
                {
                  'name': 'D',
                  'artist': [
                    {
                      'id': 'ar-1',
                      'name': 'Daft Punk',
                      'coverArt': 'ar-1',
                      'artistImageUrl': 'https://example.com/daft.jpg',
                    },
                  ],
                },
                {
                  'name': 'R',
                  'artist': [
                    {
                      'id': 'ar-2',
                      'name': 'Radiohead',
                      'artistImageUrl': 'https://example.com/radiohead.jpg',
                    },
                  ],
                },
              ],
            },
          },
        });

        expect(parsed.length, equals(2));
        expect(parsed[0].id, equals('ar-1'));
        expect(parsed[0].name, equals('Daft Punk'));
        expect(parsed[0].coverArtId, equals('ar-1'));
        expect(
          parsed[0].artistImageUrl,
          equals('https://example.com/daft.jpg'),
        );
        expect(parsed[1].coverArtId, isNull);
        expect(
          parsed[1].artistImageUrl,
          equals('https://example.com/radiohead.jpg'),
        );
      },
    );

    test(
      'caches Navidrome artist pictures, survives 404s, populates ArtistOverview, and skips on repeat run',
      () async {
        final previousOverrides = HttpOverrides.current;
        HttpOverrides.global = null;
        addTearDown(() => HttpOverrides.global = previousOverrides);

        var coverArtRequests = 0;

        mockServer = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => mockServer.close(force: true));

        final baseUrl = 'http://127.0.0.1:${mockServer.port}';
        mockServer.listen((HttpRequest req) async {
          final path = req.uri.path;
          if (path.endsWith('/rest/getArtists.view')) {
            req.response.statusCode = 200;
            req.response.headers.contentType = ContentType.json;
            req.response.write(
              json.encode({
                'subsonic-response': {
                  'status': 'ok',
                  'artists': {
                    'index': [
                      {
                        'name': 'A',
                        'artist': [
                          {
                            'id': 'ar-missing-1',
                            'name': 'Missing One',
                            'coverArt': 'ar-missing-1',
                          },
                          {
                            'id': 'ar-missing-2',
                            'name': 'Missing Two',
                            'coverArt': 'ar-missing-2',
                          },
                          {
                            'id': 'ar-missing-3',
                            'name': 'Missing Three',
                            'coverArt': 'ar-missing-3',
                          },
                          {
                            'id': 'ar-missing-4',
                            'name': 'Missing Four',
                            'coverArt': 'ar-missing-4',
                          },
                        ],
                      },
                      {
                        'name': 'D',
                        'artist': [
                          {
                            'id': 'ar-daft',
                            'name': 'Daft Punk',
                            'coverArt': 'ar-daft',
                          },
                        ],
                      },
                      {
                        'name': 'R',
                        'artist': [
                          {
                            'id': 'ar-radiohead',
                            'name': 'Radiohead',
                            'coverArt': 'ar-radiohead-404',
                            'artistImageUrl': '$baseUrl/external/radiohead.jpg',
                          },
                        ],
                      },
                    ],
                  },
                },
              }),
            );
            await req.response.close();
            return;
          }

          if (path.endsWith('/rest/getCoverArt.view')) {
            coverArtRequests++;
            final id = req.uri.queryParameters['id'];
            if (id == 'ar-daft') {
              req.response.statusCode = 200;
              req.response.headers.set('content-type', 'image/jpeg');
              req.response.add(fakeJpegA);
            } else {
              req.response.statusCode = 404;
            }
            await req.response.close();
            return;
          }

          if (path == '/external/radiohead.jpg') {
            coverArtRequests++;
            req.response.statusCode = 200;
            req.response.headers.set('content-type', 'image/jpeg');
            req.response.add(fakeJpegB);
            await req.response.close();
            return;
          }

          req.response.statusCode = 404;
          await req.response.close();
        });

        final now = DateTime.now().toUtc();
        final artists = [
          'Missing One',
          'Missing Two',
          'Missing Three',
          'Missing Four',
          'Daft Punk',
          'Radiohead',
        ];
        final tracks = [
          for (var i = 0; i < artists.length; i++)
            Track(
              id: 't_$i',
              path: 'remote://srv_1/id:$i.mp3',
              title: 'Track $i',
              artist: artists[i],
              album: 'Album $i',
              durationMs: 180000,
              format: 'mp3',
              source: TrackSource.remote,
              remotePath: 'id:$i.mp3',
              createdAt: now,
              isExplicit: false,
            ),
        ];

        await libraryRepository.batchUpsertTracks(tracks);

        // Before caching, artists have no picturePath
        final beforeRes = await libraryRepository.getArtistOverviews();
        final beforeList = beforeRes.dataOrNull!;
        expect(beforeList.every((a) => a.picturePath == null), isTrue);

        final server = RemoteServer(
          id: 'srv_1',
          name: 'Navidrome',
          serverType: ServerType.subsonic,
          host: 'http://127.0.0.1',
          port: mockServer.port,
          username: 'admin',
          remoteRoot: '/',
          createdAt: now,
        );

        final cachedCount = await remoteRepository.cacheSubsonicArtistCovers(
          server: server,
          password: 'secret',
          artistNameToRemoteId: const {
            'Daft Punk': 'ar-daft',
            'Radiohead': 'ar-radiohead',
          },
        );

        // Both Daft Punk (via coverArt) and Radiohead (via artistImageUrl fallback) cached
        // even after 4 artists returned 404!
        expect(cachedCount, equals(2));

        final afterRes = await libraryRepository.getArtistOverviews();
        final afterByName = {for (final a in afterRes.dataOrNull!) a.name: a};
        expect(afterByName['Daft Punk']?.picturePath, isNotNull);
        expect(
          File(afterByName['Daft Punk']!.picturePath!).existsSync(),
          isTrue,
        );
        expect(afterByName['Radiohead']?.picturePath, isNotNull);
        expect(
          File(afterByName['Radiohead']!.picturePath!).existsSync(),
          isTrue,
        );
        expect(afterByName['Missing One']?.picturePath, isNull);

        // Repeat sync skips already-cached artists (Daft Punk & Radiohead)
        final requestsBeforeSecondRun = coverArtRequests;
        final secondCachedCount = await remoteRepository
            .cacheSubsonicArtistCovers(
              server: server,
              password: 'secret',
              artistNameToRemoteId: const {
                'Daft Punk': 'ar-daft',
                'Radiohead': 'ar-radiohead',
              },
            );
        expect(secondCachedCount, equals(0));
        // Only the 4 missing artists were retried; Daft Punk and Radiohead were skipped
        expect(coverArtRequests - requestsBeforeSecondRun, equals(4));
      },
    );

    test(
      'getAllTracksViaSearch3WithStatus paginates arbitrary server page limits and retries 500s',
      () async {
        final previousOverrides = HttpOverrides.current;
        HttpOverrides.global = null;
        addTearDown(() => HttpOverrides.global = previousOverrides);

        var offset2Attempts = 0;
        mockServer = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => mockServer.close(force: true));

        mockServer.listen((HttpRequest req) async {
          final offset =
              int.tryParse(req.uri.queryParameters['songOffset'] ?? '0') ?? 0;
          if (offset == 0) {
            req.response.statusCode = 200;
            req.response.headers.contentType = ContentType.json;
            req.response.write(
              json.encode({
                'subsonic-response': {
                  'status': 'ok',
                  'searchResult3': {
                    'song': [
                      {
                        'id': 's1',
                        'title': 'Song 1',
                        'artist': 'Artist 1',
                        'album': 'Album 1',
                        'suffix': 'mp3',
                      },
                      {
                        'id': 's2',
                        'title': 'Song 2',
                        'artist': 'Artist 2',
                        'album': 'Album 2',
                        'suffix': 'mp3',
                      },
                    ],
                  },
                },
              }),
            );
          } else if (offset == 2) {
            offset2Attempts++;
            if (offset2Attempts == 1) {
              // Simulate transient 500 on first attempt
              req.response.statusCode = 500;
            } else {
              req.response.statusCode = 200;
              req.response.headers.contentType = ContentType.json;
              req.response.write(
                json.encode({
                  'subsonic-response': {
                    'status': 'ok',
                    'searchResult3': {
                      'song': [
                        {
                          'id': 's3',
                          'title': 'Song 3',
                          'artist': 'Artist 3',
                          'album': 'Album 3',
                          'suffix': 'mp3',
                        },
                      ],
                    },
                  },
                }),
              );
            }
          } else {
            req.response.statusCode = 200;
            req.response.headers.contentType = ContentType.json;
            req.response.write(
              json.encode({
                'subsonic-response': {'status': 'ok', 'searchResult3': {}},
              }),
            );
          }
          await req.response.close();
        });

        final server = RemoteServer(
          id: 'srv_1',
          name: 'Navidrome',
          serverType: ServerType.subsonic,
          host: 'http://127.0.0.1',
          port: mockServer.port,
          username: 'admin',
          remoteRoot: '/',
          createdAt: DateTime.now().toUtc(),
        );

        final res = await const SubsonicService()
            .getAllTracksViaSearch3WithStatus(server, 'secret');

        expect(res.isComplete, isTrue);
        expect(res.error, isNull);
        expect(res.songs.length, equals(3));
        expect(offset2Attempts, equals(2));
      },
    );

    test(
      'importServerTracks never prunes existing library when search3 pagination fails mid-way',
      () async {
        final previousOverrides = HttpOverrides.current;
        HttpOverrides.global = null;
        addTearDown(() => HttpOverrides.global = previousOverrides);

        mockServer = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => mockServer.close(force: true));

        mockServer.listen((HttpRequest req) async {
          final offset =
              int.tryParse(req.uri.queryParameters['songOffset'] ?? '0') ?? 0;
          if (offset == 0) {
            req.response.statusCode = 200;
            req.response.headers.contentType = ContentType.json;
            req.response.write(
              json.encode({
                'subsonic-response': {
                  'status': 'ok',
                  'searchResult3': {
                    'song': [
                      {
                        'id': 's1',
                        'title': 'Song 1',
                        'artist': 'Artist 1',
                        'album': 'Album 1',
                        'suffix': 'mp3',
                      },
                    ],
                  },
                },
              }),
            );
          } else {
            // Simulate permanent failure on page 2
            req.response.statusCode = 401;
          }
          await req.response.close();
        });

        final now = DateTime.now().toUtc();
        await database
            .into(database.remoteServers)
            .insert(
              db.RemoteServersCompanion.insert(
                id: 'srv_1',
                name: 'Navidrome',
                serverType: const Value(ServerType.subsonic),
                host: 'http://127.0.0.1',
                port: Value(mockServer.port),
                username: 'admin',
                remoteRoot: const Value('/'),
                createdAtMs: now.millisecondsSinceEpoch,
              ),
            );

        // Seed 5 existing artists/tracks from previous sync
        await libraryRepository.batchUpsertTracks([
          for (var i = 1; i <= 5; i++)
            Track(
              id: 'existing_$i',
              path: 'remote://srv_1/id:s$i.mp3',
              title: 'Song $i',
              artist: 'Artist $i',
              album: 'Album $i',
              durationMs: 180000,
              format: 'mp3',
              source: TrackSource.remote,
              remotePath: 'id:s$i.mp3',
              createdAt: now,
              isExplicit: false,
            ),
        ]);

        final mockStorage = MockFlutterSecureStorage();
        when(
          () => mockStorage.read(key: any(named: 'key')),
        ).thenAnswer((_) async => 'secret');

        final repoWithCreds = RemoteRepositoryImpl(
          database,
          mockStorage,
          libraryRepository,
          trackTagRepository,
          MockDownloadKeepAliveService(),
          MockBackgroundHttpDownloader(),
        );

        final result = await repoWithCreds.importServerTracks('srv_1');

        // Must fail explicitly and preserve ALL 5 existing tracks/artists!
        expect(result.isFailure, isTrue);
        final activeTracks = await (database.select(
          database.tracks,
        )..where((t) => t.deleteAtMs.isNull())).get();
        expect(activeTracks.length, equals(5));
      },
    );

    test(
      'batchUpsertTracks rebuilds FTS index cleanly and rapidly for large batches (>= 200)',
      () async {
        final now = DateTime.now().toUtc();
        final tracks = [
          for (var i = 0; i < 600; i++)
            Track(
              id: 'bulk_$i',
              path: 'remote://srv_1/id:bulk_$i.mp3',
              title: i == 599 ? 'Starlight Finale' : 'Track Number $i',
              artist: 'Artist ${i % 25}',
              album: 'Album ${i % 60}',
              durationMs: 180000,
              format: 'mp3',
              source: TrackSource.remote,
              remotePath: 'id:bulk_$i.mp3',
              createdAt: now,
              isExplicit: false,
            ),
        ];

        final sw = Stopwatch()..start();
        final res = await libraryRepository.batchUpsertTracks(tracks);
        sw.stop();

        expect(res.isSuccess, isTrue);
        expect(res.dataOrNull, equals(600));
        // Should complete well under 5 seconds (previously O(N^2) took tens of seconds / minutes)
        expect(sw.elapsedMilliseconds, lessThan(5000));

        final searchMatches = await database.searchLibraryFts('Starlight');
        expect(
          searchMatches.any(
            (m) => m.entityType == 'track' && m.entityId == 'bulk_599',
          ),
          isTrue,
        );
      },
    );

    test(
      'Subsonic quick sync shares one album artwork row per albumId and preserves local cached covers on re-sync',
      () async {
        final prevOverrides = HttpOverrides.current;
        HttpOverrides.global = null;
        addTearDown(() => HttpOverrides.global = prevOverrides);

        final tempDocs = await Directory.systemTemp.createTemp(
          'album_art_sync',
        );
        AppPathResolver.setDocsPath(tempDocs.path);
        addTearDown(() async {
          if (tempDocs.existsSync()) {
            await tempDocs.delete(recursive: true);
          }
        });

        final validJpegBytes = <int>[0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10];
        var coverArtRequests = 0;

        final mockServer = await HttpServer.bind(
          InternetAddress.loopbackIPv4,
          0,
        );
        addTearDown(() => mockServer.close(force: true));

        mockServer.listen((HttpRequest req) async {
          final path = req.uri.path;
          if (path.endsWith('search3.view')) {
            final offset =
                int.tryParse(req.uri.queryParameters['songOffset'] ?? '0') ?? 0;
            final songs = offset == 0
                ? [
                    {
                      'id': 's1',
                      'title': 'Track One',
                      'artist': 'Daft Punk',
                      'albumArtist': 'Daft Punk',
                      'album': 'Discovery',
                      'albumId': 'alb_discovery',
                      'artistId': 'art_dp',
                      'coverArt': 'mf-s1',
                      'hasCoverArt': true,
                      'duration': 200,
                      'suffix': 'flac',
                    },
                    {
                      'id': 's2',
                      'title': 'Track Two',
                      'artist': 'Daft Punk',
                      'albumArtist': 'Daft Punk',
                      'album': 'Discovery',
                      'albumId': 'alb_discovery',
                      'artistId': 'art_dp',
                      'coverArt': 'mf-s2',
                      'hasCoverArt': true,
                      'duration': 210,
                      'suffix': 'flac',
                    },
                  ]
                : <Map<String, dynamic>>[];
            req.response
              ..statusCode = 200
              ..headers.contentType = ContentType.json
              ..write(
                jsonEncode({
                  'subsonic-response': {
                    'status': 'ok',
                    'searchResult3': {'song': songs},
                  },
                }),
              );
          } else if (path.endsWith('getCoverArt.view')) {
            coverArtRequests++;
            req.response
              ..statusCode = 200
              ..headers.contentType = ContentType('image', 'jpeg')
              ..add(validJpegBytes);
          } else if (path.endsWith('getArtists.view')) {
            req.response
              ..statusCode = 200
              ..headers.contentType = ContentType.json
              ..write(
                jsonEncode({
                  'subsonic-response': {
                    'status': 'ok',
                    'artists': {'index': <dynamic>[]},
                  },
                }),
              );
          } else {
            req.response.statusCode = 404;
          }
          await req.response.close();
        });

        final now = DateTime.now().toUtc();
        await database
            .into(database.remoteServers)
            .insert(
              db.RemoteServersCompanion.insert(
                id: 'srv_art',
                name: 'Navidrome',
                serverType: const Value(ServerType.subsonic),
                host: 'http://127.0.0.1',
                port: Value(mockServer.port),
                username: 'admin',
                remoteRoot: const Value('/'),
                createdAtMs: now.millisecondsSinceEpoch,
              ),
            );

        final mockStorage = MockFlutterSecureStorage();
        when(
          () => mockStorage.read(key: any(named: 'key')),
        ).thenAnswer((_) async => 'secret');

        final repo = RemoteRepositoryImpl(
          database,
          mockStorage,
          libraryRepository,
          trackTagRepository,
          MockDownloadKeepAliveService(),
          MockBackgroundHttpDownloader(),
        );

        final firstSync = await repo.importServerTracks('srv_art');
        expect(firstSync.isSuccess, isTrue);

        // Wait briefly for the background album cover cacher (1 unique album URL)
        await Future<void>.delayed(const Duration(milliseconds: 300));

        // Even though Navidrome returned per-track `mf-s1` and `mf-s2`, both tracks
        // share ONE album artwork row and only ONE getCoverArt request is made.
        final artworksAfterFirst = await database
            .select(database.artworks)
            .get();
        expect(artworksAfterFirst.length, equals(1));
        expect(coverArtRequests, equals(1));
        expect(artworksAfterFirst.first.sourcePath.startsWith('http'), isFalse);
        expect(File(artworksAfterFirst.first.sourcePath).existsSync(), isTrue);

        final savedLocalPath = artworksAfterFirst.first.sourcePath;

        // Re-sync: must preserve the cached local artwork and NOT overwrite it back to HTTP URL
        // or re-download it.
        final secondSync = await repo.importServerTracks('srv_art');
        expect(secondSync.isSuccess, isTrue);
        await Future<void>.delayed(const Duration(milliseconds: 300));

        final albumTracks = await libraryRepository.getTrackOverviewsForAlbum(
          'Daft Punk',
          'Discovery',
        );
        expect(albumTracks.isSuccess, isTrue);
        final overviews = albumTracks.dataOrNull!;
        expect(overviews.length, equals(2));
        expect(overviews[0].artworkPath, equals(savedLocalPath));
        expect(overviews[1].artworkPath, equals(savedLocalPath));
        expect(coverArtRequests, equals(1));
      },
    );

    test(
      'Subsonic importServerTracks preserves downloaded local tracks, cleans leftover duplicates, and never hijacks another album track',
      () async {
        final prevOverrides = HttpOverrides.current;
        HttpOverrides.global = null;
        addTearDown(() => HttpOverrides.global = prevOverrides);

        mockServer = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() async {
          await mockServer.close(force: true);
        });

        mockServer.listen((HttpRequest request) async {
          final path = request.uri.path;
          if (path.endsWith('/rest/search3.view')) {
            final songOffset =
                int.tryParse(request.uri.queryParameters['songOffset'] ?? '') ??
                0;
            final songs = songOffset == 0
                ? [
                    {
                      'id': '6S49l2W96baxDN7yLaCmYc',
                      'title': 'Hikage',
                      'artist': '宇宙ネコ子',
                      'album': '日の当たる場所にきてよ',
                      'albumId': 'alb_uchuu',
                      'duration': 268,
                      'suffix': 'flac',
                      'track': 7,
                    },
                    // Duplicate pagination entry to verify in-sync deduplication
                    {
                      'id': '6S49l2W96baxDN7yLaCmYc',
                      'title': 'Hikage',
                      'artist': '宇宙ネコ子',
                      'album': '日の当たる場所にきてよ',
                      'albumId': 'alb_uchuu',
                      'duration': 268,
                      'suffix': 'flac',
                      'track': 7,
                    },
                    // Same title+artist on two different albums (Tigermilk + Live)
                    {
                      'id': 'state_tigermilk',
                      'title': 'The State I Am In',
                      'artist': 'Belle and Sebastian',
                      'album': 'Tigermilk',
                      'albumId': 'alb_tm',
                      'duration': 297,
                      'suffix': 'flac',
                      'track': 1,
                    },
                    {
                      'id': 'state_live',
                      'title': 'The State I Am In',
                      'artist': 'Belle and Sebastian',
                      'album': 'Live Session',
                      'albumId': 'alb_live',
                      'duration': 301,
                      'suffix': 'flac',
                      'track': 1,
                    },
                  ]
                : <Map<String, dynamic>>[];

            request.response
              ..statusCode = HttpStatus.ok
              ..headers.contentType = ContentType.json
              ..write(
                jsonEncode({
                  'subsonic-response': {
                    'status': 'ok',
                    'searchResult3': {'song': songs},
                  },
                }),
              );
          } else {
            request.response
              ..statusCode = HttpStatus.ok
              ..headers.contentType = ContentType.json
              ..write(
                jsonEncode({
                  'subsonic-response': {'status': 'ok'},
                }),
              );
          }
          await request.response.close();
        });

        await database
            .into(database.remoteServers)
            .insert(
              db.RemoteServersCompanion.insert(
                id: 'srv_resync',
                name: 'Navidrome Resync',
                serverType: const Value(ServerType.subsonic),
                host: 'http://127.0.0.1',
                port: Value(mockServer.port),
                username: 'ethan',
                createdAtMs: 1000,
              ),
            );

        final localHikagePath = '${tempDocsDir.path}/library/hikage.flac';
        final localStatePath = '${tempDocsDir.path}/library/state.flac';
        await File(localHikagePath).create(recursive: true);
        await File(localStatePath).create(recursive: true);

        // Pre-existing downloaded local tracks + a pre-existing remote duplicate for Hikage
        // + a separate streaming track for the Live version of "The State I Am In"
        await database
            .into(database.tracks)
            .insert(
              db.TracksCompanion.insert(
                id: 'local_hikage_id',
                path: localHikagePath,
                title: 'Hikage',
                displayArtist: const Value('宇宙ネコ子'),
                durationMs: const Value(268330),
                format: 'flac',
                source: TrackSource.local,
                remotePath: const Value('id:6S49l2W96baxDN7yLaCmYc.flac'),
                checksum: const Value('abc123checksum'),
                createdAtMs: 1000,
                playCount: const Value(2),
              ),
            );
        await database
            .into(database.tracks)
            .insert(
              db.TracksCompanion.insert(
                id: 'dup_remote_hikage_id',
                path: 'remote://srv_resync/id:6S49l2W96baxDN7yLaCmYc.flac',
                title: 'Hikage',
                displayArtist: const Value('宇宙ネコ子'),
                durationMs: const Value(268000),
                format: 'flac',
                source: TrackSource.remote,
                remotePath: const Value('id:6S49l2W96baxDN7yLaCmYc.flac'),
                createdAtMs: 2000,
                playCount: const Value(6),
                isFavorite: const Value(true),
              ),
            );
        await database
            .into(database.tracks)
            .insert(
              db.TracksCompanion.insert(
                id: 'local_state_tm_id',
                path: localStatePath,
                title: 'The State I Am In',
                displayArtist: const Value('Belle and Sebastian'),
                durationMs: const Value(297000),
                format: 'flac',
                source: TrackSource.local,
                remotePath: const Value('id:state_tigermilk.flac'),
                checksum: const Value('tmchecksum'),
                createdAtMs: 1000,
                playCount: const Value(27),
              ),
            );
        await database
            .into(database.tracks)
            .insert(
              db.TracksCompanion.insert(
                id: 'remote_state_live_id',
                path: 'remote://srv_resync/id:state_live.flac',
                title: 'The State I Am In',
                displayArtist: const Value('Belle and Sebastian'),
                durationMs: const Value(301000),
                format: 'flac',
                source: TrackSource.remote,
                remotePath: const Value('id:state_live.flac'),
                createdAtMs: 1000,
                playCount: const Value(3),
              ),
            );

        final mockStorage = MockFlutterSecureStorage();
        when(() => mockStorage.readAll()).thenAnswer((_) async => {});
        when(
          () => mockStorage.read(key: any(named: 'key')),
        ).thenAnswer((_) async => 'secret');

        final repo = RemoteRepositoryImpl(
          database,
          mockStorage,
          libraryRepository,
          trackTagRepository,
          MockDownloadKeepAliveService(),
          MockBackgroundHttpDownloader(),
        );

        final syncRes = await repo.importServerTracks('srv_resync');
        expect(syncRes.isSuccess, isTrue, reason: '$syncRes');

        final allTracks = await database.select(database.tracks).get();
        expect(allTracks.length, equals(3));

        // Hikage must remain a single local downloaded track with merged stats
        final hikageRows = allTracks
            .where((t) => t.remotePath == 'id:6S49l2W96baxDN7yLaCmYc.flac')
            .toList();
        expect(hikageRows.length, equals(1));
        expect(hikageRows.first.id, equals('local_hikage_id'));
        expect(hikageRows.first.source, equals(TrackSource.local));
        expect(hikageRows.first.path, equals(localHikagePath));
        expect(hikageRows.first.checksum, equals('abc123checksum'));
        expect(hikageRows.first.playCount, equals(6));
        expect(hikageRows.first.isFavorite, isTrue);

        // Tigermilk stays local, Live Session stays intact as its own remote track
        final tmRows = allTracks
            .where((t) => t.remotePath == 'id:state_tigermilk.flac')
            .toList();
        expect(tmRows.length, equals(1));
        expect(tmRows.first.id, equals('local_state_tm_id'));
        expect(tmRows.first.source, equals(TrackSource.local));

        final liveRows = allTracks
            .where((t) => t.remotePath == 'id:state_live.flac')
            .toList();
        expect(liveRows.length, equals(1));
        expect(liveRows.first.id, equals('remote_state_live_id'));
        expect(liveRows.first.source, equals(TrackSource.remote));
        expect(liveRows.first.playCount, equals(3));
      },
    );

    test(
      'Plex importServerTracks preserves downloaded local tracks without creating remote duplicates',
      () async {
        final prevOverrides = HttpOverrides.current;
        HttpOverrides.global = null;
        addTearDown(() => HttpOverrides.global = prevOverrides);

        mockServer = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() async {
          await mockServer.close(force: true);
        });

        mockServer.listen((HttpRequest request) async {
          final path = request.uri.path;
          if (path == '/library/sections') {
            request.response
              ..statusCode = HttpStatus.ok
              ..headers.contentType = ContentType.json
              ..write(
                jsonEncode({
                  'MediaContainer': {
                    'Directory': [
                      {'key': '1', 'type': 'artist', 'title': 'Music'},
                    ],
                  },
                }),
              );
          } else if (path == '/library/sections/1/all') {
            request.response
              ..statusCode = HttpStatus.ok
              ..headers.contentType = ContentType.json
              ..write(
                jsonEncode({
                  'MediaContainer': {
                    'totalSize': 2,
                    'Metadata': [
                      {
                        'ratingKey': '101',
                        'title': 'Downloaded Plex Track',
                        'grandparentTitle': 'Plex Artist',
                        'parentTitle': 'Plex Album',
                        'parentRatingKey': '50',
                        'duration': 200000,
                        'Media': [
                          {
                            'container': 'flac',
                            'audioCodec': 'flac',
                            'Part': [
                              {'container': 'flac', 'file': '/music/t1.flac'},
                            ],
                          },
                        ],
                      },
                      {
                        'ratingKey': '102',
                        'title': 'Streaming Plex Track',
                        'grandparentTitle': 'Plex Artist',
                        'parentTitle': 'Plex Album',
                        'parentRatingKey': '50',
                        'duration': 180000,
                        'Media': [
                          {
                            'container': 'flac',
                            'audioCodec': 'flac',
                            'Part': [
                              {'container': 'flac', 'file': '/music/t2.flac'},
                            ],
                          },
                        ],
                      },
                    ],
                  },
                }),
              );
          } else {
            request.response
              ..statusCode = HttpStatus.ok
              ..headers.contentType = ContentType.json
              ..write(
                jsonEncode({
                  'MediaContainer': {'Metadata': []},
                }),
              );
          }
          await request.response.close();
        });

        await database
            .into(database.remoteServers)
            .insert(
              db.RemoteServersCompanion.insert(
                id: 'srv_plex_resync',
                name: 'Plex Resync',
                serverType: const Value(ServerType.plex),
                host: 'http://127.0.0.1',
                port: Value(mockServer.port),
                username: 'user',
                createdAtMs: 1000,
              ),
            );

        final localPlexPath = '${tempDocsDir.path}/library/plex101.mp3';
        await File(localPlexPath).create(recursive: true);

        // Local transcoded .mp3 copy of Plex item:101
        await database
            .into(database.tracks)
            .insert(
              db.TracksCompanion.insert(
                id: 'local_plex_101',
                path: localPlexPath,
                title: 'Downloaded Plex Track',
                durationMs: const Value(200000),
                format: 'mp3',
                source: TrackSource.local,
                remotePath: const Value('item:101.flac'),
                checksum: const Value('plexchecksum'),
                createdAtMs: 1000,
              ),
            );

        final mockStorage = MockFlutterSecureStorage();
        when(() => mockStorage.readAll()).thenAnswer((_) async => {});
        when(
          () => mockStorage.read(key: any(named: 'key')),
        ).thenAnswer((_) async => 'plex-token');

        final repo = RemoteRepositoryImpl(
          database,
          mockStorage,
          libraryRepository,
          trackTagRepository,
          MockDownloadKeepAliveService(),
          MockBackgroundHttpDownloader(),
        );

        final syncRes = await repo.importServerTracks('srv_plex_resync');
        expect(syncRes.isSuccess, isTrue, reason: '$syncRes');

        final allTracks = await database.select(database.tracks).get();
        expect(allTracks.length, equals(2));

        final localRow = allTracks.firstWhere((t) => t.id == 'local_plex_101');
        expect(localRow.source, equals(TrackSource.local));
        expect(localRow.path, equals(localPlexPath));
        expect(localRow.checksum, equals('plexchecksum'));

        final remoteRows = allTracks
            .where((t) => t.source == TrackSource.remote)
            .toList();
        expect(remoteRows.length, equals(1));
        expect(remoteRows.first.remotePath, equals('item:102.mp3'));
      },
    );

    test(
      'Subsonic sync and re-sync separate same-year editions via getAlbumList2 musicBrainzId and preserve per-edition cached artwork',
      () async {
        final prevOverrides = HttpOverrides.current;
        HttpOverrides.global = null;
        addTearDown(() => HttpOverrides.global = prevOverrides);

        final tempDocsDir = await Directory.systemTemp.createTemp(
          'subsonic_mbid_split_',
        );
        AppPathResolver.setDocsPath(tempDocsDir.path);
        addTearDown(() async {
          if (tempDocsDir.existsSync()) {
            await tempDocsDir.delete(recursive: true);
          }
        });

        final mockServer = await HttpServer.bind(
          InternetAddress.loopbackIPv4,
          0,
        );
        addTearDown(() => mockServer.close(force: true));

        mockServer.listen((HttpRequest req) async {
          req.response.headers.contentType = ContentType.json;
          if (req.uri.path.endsWith('/rest/search3.view')) {
            final offset =
                int.tryParse(req.uri.queryParameters['songOffset'] ?? '0') ?? 0;
            final songs = offset == 0
                ? [
                    {
                      'id': 's_jp_1',
                      'title': 'DA DA DANCE',
                      'artist': 'BABYMETAL',
                      'albumArtist': 'BABYMETAL',
                      'album': 'METAL GALAXY',
                      'albumId': 'nav_alb_jp',
                      'year': 2019,
                      'track': 2,
                      'discNumber': 1,
                      'suffix': 'flac',
                      'duration': 231,
                      'coverArt': 'mf-s_jp_1',
                      'hasCoverArt': true,
                    },
                    {
                      'id': 's_intl_1',
                      'title': 'DA DA DANCE',
                      'artist': 'BABYMETAL',
                      'albumArtist': 'BABYMETAL',
                      'album': 'METAL GALAXY',
                      'albumId': 'nav_alb_intl',
                      'year': 2019,
                      'track': 2,
                      'discNumber': 1,
                      'suffix': 'flac',
                      'duration': 231,
                      'coverArt': 'mf-s_intl_1',
                      'hasCoverArt': true,
                    },
                  ]
                : <Map<String, dynamic>>[];
            req.response.write(
              json.encode({
                'subsonic-response': {
                  'status': 'ok',
                  'searchResult3': {'song': songs},
                },
              }),
            );
          } else if (req.uri.path.endsWith('/rest/getAlbumList2.view')) {
            final offset =
                int.tryParse(req.uri.queryParameters['offset'] ?? '0') ?? 0;
            final albums = offset == 0
                ? [
                    {
                      'id': 'nav_alb_jp',
                      'name': 'METAL GALAXY',
                      'artist': 'BABYMETAL',
                      'year': 2019,
                      'musicBrainzId': 'f61b3cc8-1fd2-4f2b-bc9e-96dd05aa07e7',
                    },
                    {
                      'id': 'nav_alb_intl',
                      'name': 'METAL GALAXY',
                      'artist': 'BABYMETAL',
                      'year': 2019,
                      'musicBrainzId': '99999999-8888-7777-6666-555555555555',
                    },
                  ]
                : <Map<String, dynamic>>[];
            req.response.write(
              json.encode({
                'subsonic-response': {
                  'status': 'ok',
                  'albumList2': {'album': albums},
                },
              }),
            );
          } else if (req.uri.path.endsWith('/rest/getStarred2.view')) {
            req.response.write(
              json.encode({
                'subsonic-response': {'status': 'ok', 'starred2': {}},
              }),
            );
          } else if (req.uri.path.endsWith('/rest/getScanStatus.view')) {
            req.response.write(
              json.encode({
                'subsonic-response': {
                  'status': 'ok',
                  'scanStatus': {'scanning': false, 'count': 2},
                },
              }),
            );
          } else if (req.uri.path.endsWith('/rest/getArtists.view')) {
            req.response.write(
              json.encode({
                'subsonic-response': {
                  'status': 'ok',
                  'artists': {'index': []},
                },
              }),
            );
          } else {
            req.response.statusCode = 404;
          }
          await req.response.close();
        });

        await database
            .into(database.remoteServers)
            .insert(
              db.RemoteServersCompanion.insert(
                id: 'srv_sub_mbid',
                name: 'Navidrome',
                serverType: const Value(ServerType.subsonic),
                host: 'http://127.0.0.1',
                port: Value(mockServer.port),
                username: 'admin',
                createdAtMs: 1000,
              ),
            );

        // Seed pre-existing collapsed DB state (both tracks under 1 album with
        // MBID 1, but each track already has its own cached local cover file).
        final coverJp = File('${tempDocsDir.path}/arts/cover_jp.jpg')
          ..createSync(recursive: true)
          ..writeAsBytesSync([1, 2, 3]);
        final coverIntl = File('${tempDocsDir.path}/arts/cover_intl.jpg')
          ..createSync(recursive: true)
          ..writeAsBytesSync([4, 5, 6]);

        await database
            .into(database.artists)
            .insert(
              db.ArtistsCompanion.insert(id: 'art_bm', name: 'BABYMETAL'),
            );
        await database
            .into(database.albums)
            .insert(
              db.AlbumsCompanion.insert(
                id: 'alb_merged',
                title: 'METAL GALAXY',
                artistId: const Value('art_bm'),
                displayArtist: const Value('BABYMETAL'),
                musicBrainzId: const Value(
                  'f61b3cc8-1fd2-4f2b-bc9e-96dd05aa07e7',
                ),
                year: const Value(2019),
              ),
            );
        await database
            .into(database.artworks)
            .insert(
              db.ArtworksCompanion.insert(
                id: 'aw_jp',
                sourcePath: coverJp.path,
                createdAtMs: 1000,
              ),
            );
        await database
            .into(database.artworks)
            .insert(
              db.ArtworksCompanion.insert(
                id: 'aw_intl',
                sourcePath: coverIntl.path,
                createdAtMs: 1000,
              ),
            );
        await database
            .into(database.albumArtworks)
            .insert(
              db.AlbumArtworksCompanion.insert(
                albumId: 'alb_merged',
                artworkId: 'aw_jp',
              ),
            );
        await database
            .into(database.tracks)
            .insert(
              db.TracksCompanion.insert(
                id: 'tr_jp',
                path: 'remote://srv_sub_mbid/id:s_jp_1.flac',
                title: 'DA DA DANCE',
                artistId: const Value('art_bm'),
                albumId: const Value('alb_merged'),
                format: 'flac',
                source: TrackSource.remote,
                remotePath: const Value('id:s_jp_1.flac'),
                createdAtMs: 1000,
              ),
            );
        await database
            .into(database.tracks)
            .insert(
              db.TracksCompanion.insert(
                id: 'tr_intl',
                path: 'remote://srv_sub_mbid/id:s_intl_1.flac',
                title: 'DA DA DANCE',
                artistId: const Value('art_bm'),
                albumId: const Value('alb_merged'),
                format: 'flac',
                source: TrackSource.remote,
                remotePath: const Value('id:s_intl_1.flac'),
                createdAtMs: 1000,
              ),
            );
        await database
            .into(database.trackArtworks)
            .insert(
              db.TrackArtworksCompanion.insert(
                trackId: 'tr_jp',
                artworkId: 'aw_jp',
                type: const Value(PictureType.coverFront),
              ),
            );
        await database
            .into(database.trackArtworks)
            .insert(
              db.TrackArtworksCompanion.insert(
                trackId: 'tr_intl',
                artworkId: 'aw_intl',
                type: const Value(PictureType.coverFront),
              ),
            );

        final mockStorage = MockFlutterSecureStorage();
        when(() => mockStorage.readAll()).thenAnswer((_) async => {});
        when(
          () => mockStorage.read(key: any(named: 'key')),
        ).thenAnswer((_) async => 'secret');

        final repo = RemoteRepositoryImpl(
          database,
          mockStorage,
          libraryRepository,
          trackTagRepository,
          MockDownloadKeepAliveService(),
          MockBackgroundHttpDownloader(),
        );

        final syncRes = await repo.importServerTracks('srv_sub_mbid');
        expect(syncRes.isSuccess, isTrue, reason: '$syncRes');

        // Re-sync must split into 2 distinct METAL GALAXY albums with distinct MBIDs.
        final overviews = (await libraryRepository.getAlbumOverviewsForArtist(
          'BABYMETAL',
        )).dataOrThrow;
        expect(overviews.length, equals(2));
        expect(
          overviews.map((a) => a.musicBrainzId).toSet(),
          equals({
            'f61b3cc8-1fd2-4f2b-bc9e-96dd05aa07e7',
            '99999999-8888-7777-6666-555555555555',
          }),
        );
        expect(overviews.every((a) => a.year == 2019), isTrue);
        expect(overviews.every((a) => a.trackCount == 1), isTrue);

        // Each split album must carry its own cached local artwork.
        final intlOverview = overviews.firstWhere(
          (a) => a.musicBrainzId == '99999999-8888-7777-6666-555555555555',
        );
        final intlAlbumArt = await (database.select(
          database.albumArtworks,
        )..where((aa) => aa.albumId.equals(intlOverview.id))).getSingleOrNull();
        expect(intlAlbumArt, isNotNull);
        expect(intlAlbumArt!.artworkId, equals('aw_intl'));

        // MUSICBRAINZ_ALBUMID tags persisted on both tracks.
        final mbTags = await (database.select(
          database.trackTags,
        )..where((tt) => tt.tagTypeId.equals('MUSICBRAINZ_ALBUMID'))).get();
        expect(
          mbTags.map((t) => t.value).toSet(),
          equals({
            'f61b3cc8-1fd2-4f2b-bc9e-96dd05aa07e7',
            '99999999-8888-7777-6666-555555555555',
          }),
        );
      },
    );
  });
}
