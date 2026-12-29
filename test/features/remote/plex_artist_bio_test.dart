// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/domain/entities.dart' as domain;
import 'package:ember_audio/core/error/failure.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/remote/data/repositories/remote_repository_impl.dart';
import 'package:ember_audio/features/remote/data/services/background_http_downloader.dart';
import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart';
import 'package:ember_audio/features/remote/data/services/plex_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockTrackTagRepository extends Mock implements TrackTagRepository {}

class MockDownloadKeepAliveService extends Mock
    implements DownloadKeepAliveService {}

class MockBackgroundHttpDownloader extends Mock
    implements BackgroundHttpDownloader {}

class MockHttpClient extends Mock implements http.Client {}

class FakeTrack extends Fake implements domain.Track {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(FakeTrack());
    registerFallbackValue(Uri.parse('http://example.com'));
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

  group('PlexService.getArtistInfo', () {
    const plexService = PlexService();
    final server = domain.RemoteServer(
      id: 'plex-srv1',
      name: 'Plex Server',
      host: 'http://localhost',
      port: 32400,
      username: 'user',
      remoteRoot: '/',
      serverType: ServerType.plex,
      createdAt: DateTime.now(),
    );

    test('fetches and parses artist info with bio, MBID, and thumb', () async {
      final mockClient = MockHttpClient();
      final plexArtistResponse = jsonEncode({
        'MediaContainer': {
          'size': 1,
          'Metadata': [
            {
              'ratingKey': '100',
              'type': 'artist',
              'title': 'Pink Floyd',
              'summary':
                  'Pink Floyd were an English rock band formed in London in 1965.<br>'
                  '<a href="https://www.last.fm/music/Pink+Floyd">Read more on Last.fm</a>.',
              'thumb': '/library/metadata/100/thumb/1234567890',
              'art': '/library/metadata/100/art/1234567890',
              'country': 'United Kingdom',
              'Genre': [
                {'tag': 'Progressive Rock'},
                {'tag': 'Psychedelic Rock'},
              ],
              'Guid': [
                {'id': 'mbid://83d91898-7763-47d7-b03b-b92132375c47'},
                {'id': 'plex://artist/5d42...'},
              ],
            },
          ],
        },
      });

      when(
        () => mockClient.get(
          any(
            that: predicate<Uri>(
              (u) => u.path.contains('/library/metadata/100'),
            ),
          ),
          headers: any(named: 'headers'),
        ),
      ).thenAnswer((_) async => http.Response(plexArtistResponse, 200));

      await http.runWithClient(() async {
        final info = await plexService.getArtistInfo(
          server,
          'plex_token_xyz',
          artistRatingKey: '100',
        );

        expect(info, isNotNull);
        expect(
          info!.biography,
          'Pink Floyd were an English rock band formed in London in 1965.',
        );
        expect(info.musicBrainzId, '83d91898-7763-47d7-b03b-b92132375c47');
        expect(info.thumb, '/library/metadata/100/thumb/1234567890');
        expect(info.art, '/library/metadata/100/art/1234567890');
        expect(info.genres, ['Progressive Rock', 'Psychedelic Rock']);
        expect(info.country, 'United Kingdom');
      }, () => mockClient);
    });

    test('falls back to search query when artistRatingKey is null', () async {
      final mockClient = MockHttpClient();
      final plexSearchResponse = jsonEncode({
        'MediaContainer': {
          'size': 1,
          'Metadata': [
            {
              'ratingKey': '200',
              'type': 'artist',
              'title': 'Radiohead',
              'summary':
                  'Radiohead are an English rock band formed in Abingdon.',
              'guid': 'mbid://a74b1b7f-71a5-4011-9441-d0b5e4122711',
            },
          ],
        },
      });

      when(
        () => mockClient.get(
          any(that: predicate<Uri>((u) => u.path.contains('/search'))),
          headers: any(named: 'headers'),
        ),
      ).thenAnswer((_) async => http.Response(plexSearchResponse, 200));

      await http.runWithClient(() async {
        final info = await plexService.getArtistInfo(
          server,
          'plex_token_xyz',
          artistName: 'Radiohead',
        );

        expect(info, isNotNull);
        expect(
          info!.biography,
          'Radiohead are an English rock band formed in Abingdon.',
        );
        expect(info.musicBrainzId, 'a74b1b7f-71a5-4011-9441-d0b5e4122711');
      }, () => mockClient);
    });
  });

  group('Plex Artist Bio Sync via RemoteRepositoryImpl', () {
    late AppDatabase database;
    late MockFlutterSecureStorage secureStorage;
    late MockLibraryRepository libraryRepository;
    late MockTrackTagRepository trackTagRepository;
    late MockDownloadKeepAliveService keepAliveService;
    late MockBackgroundHttpDownloader downloader;
    late RemoteRepositoryImpl repository;

    setUp(() async {
      database = AppDatabase(NativeDatabase.memory());
      secureStorage = MockFlutterSecureStorage();
      libraryRepository = MockLibraryRepository();
      trackTagRepository = MockTrackTagRepository();
      keepAliveService = MockDownloadKeepAliveService();
      downloader = MockBackgroundHttpDownloader();

      when(
        () => secureStorage.read(key: any(named: 'key')),
      ).thenAnswer((_) async => 'plex_secret_token');

      when(() => libraryRepository.upsertTrack(any())).thenAnswer(
        (inv) async => Success(inv.positionalArguments.first as domain.Track),
      );

      when(() => libraryRepository.getTrackById(any())).thenAnswer(
        (_) async => const ErrorResult(DatabaseFailure('not found')),
      );

      when(
        () => trackTagRepository.syncTagsFromFile(any(), any(), any()),
      ).thenAnswer((_) async => const Success(null));

      when(
        () => trackTagRepository.upsertTags(any(), any()),
      ).thenAnswer((_) async => const Success(null));

      repository = RemoteRepositoryImpl(
        database,
        secureStorage,
        libraryRepository,
        trackTagRepository,
        keepAliveService,
        downloader,
      );

      // Preload a Plex server
      await database
          .into(database.remoteServers)
          .insert(
            RemoteServersCompanion.insert(
              id: 'plex-server-1',
              name: 'My Plex Server',
              host: 'http://localhost',
              port: const Value(32400),
              username: 'user',
              remoteRoot: const Value('/'),
              serverType: const Value(ServerType.plex),
              createdAtMs: 1000,
            ),
          );
    });

    tearDown(() async {
      await database.close();
    });

    test(
      'addToLibrary fetches Plex artist bio, MBID, and saves Wikipedia link to database',
      () async {
        // Pre-insert an artist row without bio
        await database
            .into(database.artists)
            .insert(
              ArtistsCompanion.insert(id: 'artist-id-plex-1', name: 'Coldplay'),
            );

        final mockClient = MockHttpClient();
        final songMetadataResponse = jsonEncode({
          'MediaContainer': {
            'Metadata': [
              {
                'ratingKey': '101',
                'title': 'Yellow',
                'parentTitle': 'Parachutes',
                'grandparentTitle': 'Coldplay',
                'grandparentRatingKey': '201',
                'grandparentThumb': '/library/metadata/201/thumb/12345',
                'duration': 269000,
              },
            ],
          },
        });

        final artistInfoResponse = jsonEncode({
          'MediaContainer': {
            'Metadata': [
              {
                'ratingKey': '201',
                'type': 'artist',
                'title': 'Coldplay',
                'summary':
                    'Coldplay are a British rock band formed in London in 1997.<br>'
                    '<a href="https://www.last.fm/music/Coldplay">Read more on Last.fm</a>.',
                'Guid': [
                  {'id': 'mbid://cc197006-26ce-4408-b6da-3bc701b76824'},
                ],
              },
            ],
          },
        });

        // Mock song metadata call
        when(
          () => mockClient.get(
            any(
              that: predicate<Uri>(
                (u) => u.path.contains('/library/metadata/101'),
              ),
            ),
            headers: any(named: 'headers'),
          ),
        ).thenAnswer((_) async => http.Response(songMetadataResponse, 200));

        // Mock artist info call
        when(
          () => mockClient.get(
            any(
              that: predicate<Uri>(
                (u) => u.path.contains('/library/metadata/201'),
              ),
            ),
            headers: any(named: 'headers'),
          ),
        ).thenAnswer((_) async => http.Response(artistInfoResponse, 200));

        // Mock artist thumb download (returns 404 or image)
        when(
          () => mockClient.get(
            any(that: predicate<Uri>((u) => u.path.contains('/thumb/'))),
            headers: any(named: 'headers'),
          ),
        ).thenAnswer((_) async => http.Response('not found', 404));

        final entry = domain.RemoteEntry(
          name: 'Yellow.mp3',
          path: 'item:101.mp3',
          isDirectory: false,
        );

        await http.runWithClient(() async {
          final res = await repository.addToLibrary(
            serverId: 'plex-server-1',
            entry: entry,
          );

          expect(res.isSuccess, isTrue);

          // Verify artist in database now has bio, MBID, and Wikipedia link
          final artistRow = await (database.select(
            database.artists,
          )..where((a) => a.id.equals('artist-id-plex-1'))).getSingle();

          expect(artistRow.bio, isNotNull);
          expect(
            artistRow.bio,
            'Coldplay are a British rock band formed in London in 1997.',
          );
          expect(
            artistRow.musicBrainzId,
            'cc197006-26ce-4408-b6da-3bc701b76824',
          );
          expect(artistRow.linkUrl, 'https://en.wikipedia.org/wiki/Coldplay');

          // Verify artistMetadata also updated
          final metaRow = await (database.select(
            database.artistMetadata,
          )..where((m) => m.artistName.equals('Coldplay'))).getSingle();

          expect(
            metaRow.bio,
            'Coldplay are a British rock band formed in London in 1997.',
          );
          expect(metaRow.linkUrl, 'https://en.wikipedia.org/wiki/Coldplay');
        }, () => mockClient);
      },
    );

    test(
      'does not fetch from Plex if artist bio is already saved locally',
      () async {
        await database
            .into(database.artists)
            .insert(
              ArtistsCompanion.insert(
                id: 'artist-id-plex-2',
                name: 'Radiohead',
                bio: const Value('Pre-existing local biography.'),
              ),
            );
        await database
            .into(database.artistMetadata)
            .insert(
              ArtistMetadataCompanion.insert(
                artistName: 'Radiohead',
                bio: const Value('Pre-existing local biography.'),
              ),
            );

        final mockClient = MockHttpClient();
        final songMetadataResponse = jsonEncode({
          'MediaContainer': {
            'Metadata': [
              {
                'ratingKey': '102',
                'title': 'Creep',
                'parentTitle': 'Pablo Honey',
                'grandparentTitle': 'Radiohead',
                'grandparentRatingKey': '202',
                'duration': 238000,
              },
            ],
          },
        });

        when(
          () => mockClient.get(
            any(
              that: predicate<Uri>(
                (u) => u.path.contains('/library/metadata/102'),
              ),
            ),
            headers: any(named: 'headers'),
          ),
        ).thenAnswer((_) async => http.Response(songMetadataResponse, 200));

        final entry = domain.RemoteEntry(
          name: 'Creep.mp3',
          path: 'item:102.mp3',
          isDirectory: false,
        );

        await http.runWithClient(() async {
          final res = await repository.addToLibrary(
            serverId: 'plex-server-1',
            entry: entry,
          );

          expect(res.isSuccess, isTrue);

          // Verify getArtistInfo (/library/metadata/202) was never requested
          verifyNever(
            () => mockClient.get(
              any(
                that: predicate<Uri>(
                  (u) => u.path.contains('/library/metadata/202'),
                ),
              ),
              headers: any(named: 'headers'),
            ),
          );

          final artistRow = await (database.select(
            database.artists,
          )..where((a) => a.id.equals('artist-id-plex-2'))).getSingle();
          expect(artistRow.bio, 'Pre-existing local biography.');
        }, () => mockClient);
      },
    );

    test(
      'syncTrackMetadata (streaming) saves artist bio when missing locally',
      () async {
        await database
            .into(database.artists)
            .insert(
              ArtistsCompanion.insert(id: 'artist-id-plex-3', name: 'Muse'),
            );

        final mockClient = MockHttpClient();
        final songMetadataResponse = jsonEncode({
          'MediaContainer': {
            'Metadata': [
              {
                'ratingKey': '103',
                'title': 'Starlight',
                'parentTitle': 'Black Holes and Revelations',
                'grandparentTitle': 'Muse',
                'grandparentRatingKey': '203',
                'duration': 240000,
              },
            ],
          },
        });

        final artistInfoResponse = jsonEncode({
          'MediaContainer': {
            'Metadata': [
              {
                'ratingKey': '203',
                'type': 'artist',
                'title': 'Muse',
                'summary':
                    'Muse are an English rock band formed in Teignmouth, Devon.',
                'guid': 'mbid://9c9f138b-de60-4234-bd35-f97b8bbb0190',
              },
            ],
          },
        });

        when(
          () => mockClient.get(
            any(
              that: predicate<Uri>(
                (u) => u.path.contains('/library/metadata/103'),
              ),
            ),
            headers: any(named: 'headers'),
          ),
        ).thenAnswer((_) async => http.Response(songMetadataResponse, 200));

        when(
          () => mockClient.get(
            any(
              that: predicate<Uri>(
                (u) => u.path.contains('/library/metadata/203'),
              ),
            ),
            headers: any(named: 'headers'),
          ),
        ).thenAnswer((_) async => http.Response(artistInfoResponse, 200));

        final track = domain.Track(
          id: 'track-plex-stream-1',
          path: 'remote://plex-server-1/item:103.mp3',
          title: 'Starlight',
          artist: 'Muse',
          album: 'Black Holes and Revelations',
          durationMs: 240000,
          format: 'mp3',
          source: TrackSource.remote,
          remotePath: 'item:103.mp3',
          createdAt: DateTime.now().toUtc(),
        );

        await http.runWithClient(() async {
          final res = await repository.syncTrackMetadata(track);
          expect(res.isSuccess, isTrue);

          // Allow asynchronous unawaited bio processing to complete
          await Future.delayed(const Duration(milliseconds: 50));

          final artistRow = await (database.select(
            database.artists,
          )..where((a) => a.id.equals('artist-id-plex-3'))).getSingle();

          expect(
            artistRow.bio,
            'Muse are an English rock band formed in Teignmouth, Devon.',
          );
          expect(
            artistRow.musicBrainzId,
            '9c9f138b-de60-4234-bd35-f97b8bbb0190',
          );
          expect(artistRow.linkUrl, 'https://en.wikipedia.org/wiki/Muse');
        }, () => mockClient);
      },
    );
  });
}
