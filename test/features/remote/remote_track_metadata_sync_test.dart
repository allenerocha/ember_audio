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

  group('RemoteRepository.syncTrackMetadata', () {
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
      ).thenAnswer((_) async => 'mock-secret');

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
    });

    tearDown(() async {
      await database.close();
    });

    test('returns original track immediately if track is not remote', () async {
      final localTrack = domain.Track(
        id: 'track-1',
        path: '/storage/music/song.mp3',
        title: 'Local Song',
        artist: 'Local Artist',
        album: 'Local Album',
        durationMs: 180000,
        format: 'mp3',
        source: TrackSource.local,
        createdAt: DateTime.now().toUtc(),
      );

      final result = await repository.syncTrackMetadata(localTrack);

      expect(result.isSuccess, isTrue);
      expect(result.dataOrThrow.id, 'track-1');
      expect(result.dataOrThrow.title, 'Local Song');
      verifyNever(() => libraryRepository.upsertTrack(any()));
      verifyNever(
        () => trackTagRepository.syncTagsFromFile(any(), any(), any()),
      );
    });

    test(
      'returns original track when server cannot be found in database',
      () async {
        final remoteTrack = domain.Track(
          id: 'track-2',
          path: 'remote://non-existent-server/music/song.mp3',
          title: 'Remote Song',
          artist: 'Remote Artist',
          album: 'Remote Album',
          durationMs: 200000,
          format: 'mp3',
          source: TrackSource.remote,
          remotePath: 'music/song.mp3',
          createdAt: DateTime.now().toUtc(),
        );

        final result = await repository.syncTrackMetadata(remoteTrack);

        expect(result.isSuccess, isTrue);
        expect(result.dataOrThrow.id, 'track-2');
        verifyNever(() => libraryRepository.upsertTrack(any()));
      },
    );

    test(
      'fetches updates from Subsonic server and applies track and tag updates',
      () async {
        await database
            .into(database.remoteServers)
            .insert(
              RemoteServersCompanion.insert(
                id: 'subsonic-1',
                name: 'My Subsonic',
                host: 'http://subsonic.local',
                port: const Value(4040),
                username: 'user',
                remoteRoot: const Value('/'),
                serverType: const Value(ServerType.subsonic),
                createdAtMs: 1000,
              ),
            );

        final track = domain.Track(
          id: 'track-sub-1',
          path: 'remote://subsonic-1/id:song123.flac',
          title: 'Old Title',
          artist: 'Old Artist',
          album: 'Old Album',
          durationMs: 180000,
          format: 'flac',
          source: TrackSource.remote,
          remotePath: 'id:song123.flac',
          createdAt: DateTime.now().toUtc(),
          isExplicit: false,
        );

        final mockClient = MockHttpClient();
        final subsonicResponseJson = jsonEncode({
          'subsonic-response': {
            'status': 'ok',
            'song': {
              'id': 'song123',
              'title': 'Updated Title',
              'artist': 'Updated Artist',
              'album': 'Updated Album',
              'duration': 210,
              'track': 4,
              'discNumber': 1,
              'suffix': 'flac',
              'explicit': true,
              'tags': {
                'REPLAYGAIN_TRACK_GAIN': ['-6.50 dB'],
                'GENRE': ['Rock'],
              },
            },
          },
        });

        when(
          () => mockClient.get(any()),
        ).thenAnswer((_) async => http.Response(subsonicResponseJson, 200));

        await http.runWithClient(() async {
          final result = await repository.syncTrackMetadata(track);

          expect(result.isSuccess, isTrue);
          final updated = result.dataOrThrow;
          expect(updated.title, 'Updated Title');
          expect(updated.artist, 'Updated Artist');
          expect(updated.album, 'Updated Album');
          expect(updated.trackNumber, 4);
          expect(updated.isExplicit, isTrue);

          verify(
            () => libraryRepository.upsertTrack(
              any(
                that: isA<domain.Track>()
                    .having((t) => t.title, 'title', 'Updated Title')
                    .having((t) => t.isExplicit, 'isExplicit', isTrue),
              ),
            ),
          ).called(1);

          verify(
            () => trackTagRepository.syncTagsFromFile(
              'track-sub-1',
              'remote://subsonic-1/id:song123.flac',
              any(that: containsPair('REPLAYGAIN_TRACK_GAIN', '-6.50 dB')),
            ),
          ).called(1);
        }, () => mockClient);
      },
    );

    test(
      'does not update database if Subsonic metadata is unchanged',
      () async {
        await database
            .into(database.remoteServers)
            .insert(
              RemoteServersCompanion.insert(
                id: 'subsonic-2',
                name: 'My Subsonic 2',
                host: 'http://subsonic.local',
                port: const Value(4040),
                username: 'user',
                remoteRoot: const Value('/'),
                serverType: const Value(ServerType.subsonic),
                createdAtMs: 1000,
              ),
            );

        final track = domain.Track(
          id: 'track-sub-2',
          path: 'remote://subsonic-2/id:song456.mp3',
          title: 'Current Title',
          artist: 'Current Artist',
          album: 'Current Album',
          durationMs: 200000,
          format: 'mp3',
          source: TrackSource.remote,
          remotePath: 'id:song456.mp3',
          createdAt: DateTime.now().toUtc(),
          isExplicit: false,
        );

        final mockClient = MockHttpClient();
        final subsonicResponseJson = jsonEncode({
          'subsonic-response': {
            'status': 'ok',
            'song': {
              'id': 'song456',
              'title': 'Current Title',
              'artist': 'Current Artist',
              'album': 'Current Album',
              'duration': 200,
              'suffix': 'mp3',
            },
          },
        });

        when(
          () => mockClient.get(any()),
        ).thenAnswer((_) async => http.Response(subsonicResponseJson, 200));

        await http.runWithClient(() async {
          final result = await repository.syncTrackMetadata(track);

          expect(result.isSuccess, isTrue);
          expect(result.dataOrThrow.title, 'Current Title');
          verifyNever(() => libraryRepository.upsertTrack(any()));
        }, () => mockClient);
      },
    );

    test(
      'fetches updates from Plex server and applies track updates',
      () async {
        await database
            .into(database.remoteServers)
            .insert(
              RemoteServersCompanion.insert(
                id: 'plex-1',
                name: 'My Plex',
                host: 'http://plex.local',
                port: const Value(32400),
                username: 'user',
                remoteRoot: const Value('/'),
                serverType: const Value(ServerType.plex),
                createdAtMs: 1000,
              ),
            );

        final track = domain.Track(
          id: 'track-plex-1',
          path: 'remote://plex-1/1001',
          title: 'Plex Old Title',
          artist: 'Plex Old Artist',
          album: 'Plex Old Album',
          durationMs: 150000,
          format: 'mp3',
          source: TrackSource.remote,
          remotePath: '1001',
          createdAt: DateTime.now().toUtc(),
        );

        final mockClient = MockHttpClient();
        final plexResponseJson = jsonEncode({
          'MediaContainer': {
            'Metadata': [
              {
                'ratingKey': '1001',
                'title': 'Plex Updated Title',
                'grandparentTitle': 'Plex Updated Artist',
                'parentTitle': 'Plex Updated Album',
                'duration': 175000,
                'index': 3,
                'parentIndex': 2,
                'Media': [
                  {'container': 'flac', 'bitrate': 900},
                ],
                'Genre': [
                  {'tag': 'Jazz'},
                ],
              },
            ],
          },
        });

        when(
          () => mockClient.get(any(), headers: any(named: 'headers')),
        ).thenAnswer((_) async => http.Response(plexResponseJson, 200));

        await http.runWithClient(() async {
          final result = await repository.syncTrackMetadata(track);

          expect(result.isSuccess, isTrue);
          final updated = result.dataOrThrow;
          expect(updated.title, 'Plex Updated Title');
          expect(updated.artist, 'Plex Updated Artist');
          expect(updated.album, 'Plex Updated Album');
          expect(updated.durationMs, 175000);
          expect(updated.trackNumber, 3);
          expect(updated.discNumber, 2);
          expect(updated.format, 'flac');
          expect(updated.bitrate, 900);
          expect(updated.genres, ['Jazz']);

          verify(
            () => libraryRepository.upsertTrack(
              any(
                that: isA<domain.Track>()
                    .having((t) => t.title, 'title', 'Plex Updated Title')
                    .having((t) => t.artist, 'artist', 'Plex Updated Artist')
                    .having((t) => t.genres, 'genres', ['Jazz']),
              ),
            ),
          ).called(1);
        }, () => mockClient);
      },
    );
  });
}
