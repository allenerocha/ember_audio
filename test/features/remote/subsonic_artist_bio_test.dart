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
import 'package:ember_audio/features/remote/data/services/subsonic_service.dart';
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

  group('SubsonicService.cleanBiography', () {
    test('cleans HTML tags, Last.fm links, and license notice', () {
      const raw =
          '<b>Radiohead</b> are an English rock band formed in Abingdon.<br /><br />'
          'The band consists of Thom Yorke &amp; Jonny Greenwood.<p>'
          '<a href="https://www.last.fm/music/Radiohead">Read more on Last.fm</a>. '
          'User-contributed text is available under the Creative Commons By-SA License; additional terms may apply.';

      final cleaned = SubsonicService.cleanBiography(raw);
      expect(cleaned, isNotNull);
      expect(cleaned, contains('Radiohead are an English rock band'));
      expect(cleaned, contains('Thom Yorke & Jonny Greenwood'));
      expect(cleaned, isNot(contains('<b>')));
      expect(cleaned, isNot(contains('<br')));
      expect(cleaned, isNot(contains('&amp;')));
      expect(cleaned, isNot(contains('Read more on Last.fm')));
      expect(cleaned, isNot(contains('Creative Commons By-SA License')));
    });

    test('returns null for empty or null raw bio', () {
      expect(SubsonicService.cleanBiography(null), isNull);
      expect(SubsonicService.cleanBiography(''), isNull);
      expect(SubsonicService.cleanBiography('   '), isNull);
      expect(SubsonicService.cleanBiography('<br/><p></p>'), isNull);
    });
  });

  group('SubsonicService.getArtistInfo', () {
    const subsonicService = SubsonicService();
    final server = domain.RemoteServer(
      id: 'srv1',
      name: 'Navidrome',
      host: 'http://localhost',
      port: 4533,
      username: 'user',
      remoteRoot: '/',
      serverType: ServerType.subsonic,
      createdAt: DateTime.now(),
    );

    test('fetches and parses artistInfo2 response', () async {
      final mockClient = MockHttpClient();
      final responseJson = jsonEncode({
        'subsonic-response': {
          'status': 'ok',
          'version': '1.16.1',
          'artistInfo2': {
            'biography': 'Pink Floyd were an English rock band.',
            'musicBrainzId': '83d91898-7763-47d7-b03b-b92132375c47',
            'lastFmUrl': 'https://www.last.fm/music/Pink+Floyd',
            'largeImageUrl': 'https://example.com/large.jpg',
          },
        },
      });

      when(
        () => mockClient.get(
          any(
            that: predicate<Uri>((u) => u.path.contains('getArtistInfo2.view')),
          ),
        ),
      ).thenAnswer((_) async => http.Response(responseJson, 200));

      await http.runWithClient(() async {
        final info = await subsonicService.getArtistInfo(
          server,
          'pass',
          'art-123',
        );
        expect(info, isNotNull);
        expect(info!.biography, 'Pink Floyd were an English rock band.');
        expect(info.musicBrainzId, '83d91898-7763-47d7-b03b-b92132375c47');
        expect(info.lastFmUrl, 'https://www.last.fm/music/Pink+Floyd');
        expect(info.largeImageUrl, 'https://example.com/large.jpg');
      }, () => mockClient);
    });

    test('falls back to getArtistInfo.view if getArtistInfo2 fails', () async {
      final mockClient = MockHttpClient();
      final fallbackJson = jsonEncode({
        'subsonic-response': {
          'status': 'ok',
          'version': '1.16.1',
          'artistInfo': {
            'biography': 'Legacy artist info bio.',
            'lastFmUrl': 'https://www.last.fm/music/Legacy',
          },
        },
      });

      when(
        () => mockClient.get(
          any(
            that: predicate<Uri>((u) => u.path.contains('getArtistInfo2.view')),
          ),
        ),
      ).thenAnswer((_) async => http.Response('Not Found', 404));

      when(
        () => mockClient.get(
          any(
            that: predicate<Uri>((u) => u.path.contains('getArtistInfo.view')),
          ),
        ),
      ).thenAnswer((_) async => http.Response(fallbackJson, 200));

      await http.runWithClient(() async {
        final info = await subsonicService.getArtistInfo(
          server,
          'pass',
          'art-fallback',
        );
        expect(info, isNotNull);
        expect(info!.biography, 'Legacy artist info bio.');
        expect(info.lastFmUrl, 'https://www.last.fm/music/Legacy');
      }, () => mockClient);
    });
  });

  group('RemoteRepository Subsonic Artist Bio persistence', () {
    late AppDatabase database;
    late MockFlutterSecureStorage secureStorage;
    late MockLibraryRepository libraryRepository;
    late MockTrackTagRepository trackTagRepository;
    late MockDownloadKeepAliveService keepAlive;
    late MockBackgroundHttpDownloader backgroundHttp;
    late RemoteRepositoryImpl repository;

    setUp(() async {
      database = AppDatabase(NativeDatabase.memory());
      secureStorage = MockFlutterSecureStorage();
      libraryRepository = MockLibraryRepository();
      trackTagRepository = MockTrackTagRepository();
      keepAlive = MockDownloadKeepAliveService();
      backgroundHttp = MockBackgroundHttpDownloader();

      when(() => secureStorage.readAll()).thenAnswer((_) async => {});
      when(
        () => secureStorage.read(key: any(named: 'key')),
      ).thenAnswer((_) async => 'mock-pass');

      when(() => libraryRepository.upsertTrack(any())).thenAnswer((
        invocation,
      ) async {
        final t = invocation.positionalArguments.first as domain.Track;
        return Success(t);
      });

      when(() => libraryRepository.getTrackById(any())).thenAnswer(
        (_) async => const ErrorResult(DatabaseFailure('not found')),
      );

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

      // Insert server
      await database
          .into(database.remoteServers)
          .insert(
            RemoteServersCompanion.insert(
              id: 'sub-server-1',
              name: 'Navidrome',
              host: 'http://navidrome.local',
              port: const Value(4533),
              username: 'admin',
              remoteRoot: const Value('/'),
              serverType: const Value(ServerType.subsonic),
              createdAtMs: 1000,
            ),
          );
    });

    tearDown(() async {
      await database.close();
    });

    test('addToLibrary saves artist bio when not already saved locally', () async {
      // Pre-insert an artist row without bio in database
      await database
          .into(database.artists)
          .insert(ArtistsCompanion.insert(id: 'artist-id-1', name: 'Coldplay'));

      final mockClient = MockHttpClient();
      final artistInfoResponse = jsonEncode({
        'subsonic-response': {
          'status': 'ok',
          'version': '1.16.1',
          'artistInfo2': {
            'biography':
                'Coldplay are a British rock band formed in London in 1997.<br>'
                '<a href="https://www.last.fm/music/Coldplay">Read more on Last.fm</a>.',
            'musicBrainzId': 'cc197006-26ce-4408-b6da-3bc701b76824',
            'lastFmUrl': 'https://www.last.fm/music/Coldplay',
          },
        },
      });

      // getArtist.view for artwork (returns no artwork)
      when(
        () => mockClient.get(
          any(that: predicate<Uri>((u) => u.path.contains('getArtist.view'))),
        ),
      ).thenAnswer(
        (_) async => http.Response(
          jsonEncode({
            'subsonic-response': {
              'status': 'ok',
              'artist': {'id': 'art-coldplay'},
            },
          }),
          200,
        ),
      );

      // getArtistInfo2.view
      when(
        () => mockClient.get(
          any(
            that: predicate<Uri>((u) => u.path.contains('getArtistInfo2.view')),
          ),
        ),
      ).thenAnswer((_) async => http.Response(artistInfoResponse, 200));

      final entry = domain.RemoteEntry(
        name: 'Yellow.mp3',
        path: 'id:song-yellow',
        isDirectory: false,
      );

      await http.runWithClient(() async {
        final res = await repository.addToLibrary(
          serverId: 'sub-server-1',
          entry: entry,
          preloadedMetadata: {
            'title': 'Yellow',
            'artist': 'Coldplay',
            'album': 'Parachutes',
            'artistId': 'art-coldplay',
          },
        );

        expect(res.isSuccess, isTrue);

        // Verify artist in database now has bio
        final artistRow = await (database.select(
          database.artists,
        )..where((a) => a.id.equals('artist-id-1'))).getSingle();

        expect(artistRow.bio, isNotNull);
        expect(
          artistRow.bio,
          'Coldplay are a British rock band formed in London in 1997.',
        );
        expect(artistRow.musicBrainzId, 'cc197006-26ce-4408-b6da-3bc701b76824');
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
    });

    test(
      'does not overwrite existing artist bio if already saved locally',
      () async {
        // Pre-insert an artist row WITH bio in both tables
        await database
            .into(database.artists)
            .insert(
              ArtistsCompanion.insert(
                id: 'artist-id-2',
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

        when(
          () => mockClient.get(
            any(that: predicate<Uri>((u) => u.path.contains('getArtist.view'))),
          ),
        ).thenAnswer(
          (_) async => http.Response(
            jsonEncode({
              'subsonic-response': {
                'status': 'ok',
                'artist': {'id': 'art-radiohead'},
              },
            }),
            200,
          ),
        );

        final entry = domain.RemoteEntry(
          name: 'Creep.mp3',
          path: 'id:song-creep',
          isDirectory: false,
        );

        await http.runWithClient(() async {
          final res = await repository.addToLibrary(
            serverId: 'sub-server-1',
            entry: entry,
            preloadedMetadata: {
              'title': 'Creep',
              'artist': 'Radiohead',
              'album': 'Pablo Honey',
              'artistId': 'art-radiohead',
            },
          );

          expect(res.isSuccess, isTrue);

          // Ensure getArtistInfo2.view was never called because bio is already saved
          verifyNever(
            () => mockClient.get(
              any(
                that: predicate<Uri>(
                  (u) => u.path.contains('getArtistInfo2.view'),
                ),
              ),
            ),
          );

          // Verify bio unchanged
          final artistRow = await (database.select(
            database.artists,
          )..where((a) => a.id.equals('artist-id-2'))).getSingle();
          expect(artistRow.bio, 'Pre-existing local biography.');
        }, () => mockClient);
      },
    );

    test(
      'syncTrackMetadata (streaming) saves artist bio when missing locally',
      () async {
        await database
            .into(database.artists)
            .insert(ArtistsCompanion.insert(id: 'artist-id-3', name: 'Muse'));

        final mockClient = MockHttpClient();
        final songMetadataResponse = jsonEncode({
          'subsonic-response': {
            'status': 'ok',
            'song': {
              'id': 'song-starlight',
              'title': 'Starlight',
              'artist': 'Muse',
              'album': 'Black Holes and Revelations',
              'artistId': 'art-muse',
            },
          },
        });

        final artistInfoResponse = jsonEncode({
          'subsonic-response': {
            'status': 'ok',
            'version': '1.16.1',
            'artistInfo2': {
              'biography':
                  'Muse are an English rock band formed in Teignmouth, Devon.',
              'musicBrainzId': '9c9f138b-de60-4234-bd35-f97b8bbb0190',
            },
          },
        });

        when(
          () => mockClient.get(
            any(that: predicate<Uri>((u) => u.path.contains('getSong.view'))),
          ),
        ).thenAnswer((_) async => http.Response(songMetadataResponse, 200));

        when(
          () => mockClient.get(
            any(that: predicate<Uri>((u) => u.path.contains('getArtist.view'))),
          ),
        ).thenAnswer(
          (_) async => http.Response(
            jsonEncode({
              'subsonic-response': {
                'status': 'ok',
                'artist': {'id': 'art-muse'},
              },
            }),
            200,
          ),
        );

        when(
          () => mockClient.get(
            any(
              that: predicate<Uri>(
                (u) => u.path.contains('getArtistInfo2.view'),
              ),
            ),
          ),
        ).thenAnswer((_) async => http.Response(artistInfoResponse, 200));

        final track = domain.Track(
          id: 'track-stream-1',
          path: 'remote://sub-server-1/id:song-starlight.flac',
          title: 'Starlight',
          artist: 'Muse',
          album: 'Black Holes and Revelations',
          durationMs: 240000,
          format: 'flac',
          source: TrackSource.remote,
          remotePath: 'id:song-starlight.flac',
          createdAt: DateTime.now().toUtc(),
        );

        await http.runWithClient(() async {
          final res = await repository.syncTrackMetadata(track);
          expect(res.isSuccess, isTrue);

          // Allow asynchronous unawaited bio processing to complete
          await Future.delayed(const Duration(milliseconds: 50));

          final artistRow = await (database.select(
            database.artists,
          )..where((a) => a.id.equals('artist-id-3'))).getSingle();

          expect(
            artistRow.bio,
            'Muse are an English rock band formed in Teignmouth, Devon.',
          );
          expect(
            artistRow.musicBrainzId,
            '9c9f138b-de60-4234-bd35-f97b8bbb0190',
          );
        }, () => mockClient);
      },
    );
  });
}
