// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/domain/entities.dart' as domain;
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/connectivity_service.dart';
import 'package:ember_audio/features/playlists/data/audio_mood_analyzer.dart';
import 'package:ember_audio/features/playlists/data/mood_scoring_service.dart';
import 'package:ember_audio/features/remote/data/services/remote_cache_manager.dart';
import 'package:ember_audio/features/remote/domain/repositories/remote_repository.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

class MockAudioMoodAnalyzer extends Mock implements AudioMoodAnalyzer {}

class MockRemoteRepository extends Mock implements RemoteRepository {}

class MockRemoteCacheManager extends Mock implements RemoteCacheManager {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockConnectivityService extends Mock implements ConnectivityService {}

class MockHttpClient extends Mock implements http.Client {}

class FakeTrack extends Fake implements domain.Track {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uri.parse('http://example.com'));
    registerFallbackValue(http.Request('GET', Uri.parse('http://example.com')));
    registerFallbackValue(FakeTrack());
    registerFallbackValue(Uint8List(0));
  });

  group('MoodScoringService', () {
    late AppDatabase db;
    late MockAudioMoodAnalyzer mockAnalyzer;
    late MockRemoteRepository mockRemoteRepo;
    late MockRemoteCacheManager mockCacheManager;
    late MockSettingsRepository mockSettingsRepo;
    late MockConnectivityService mockConnectivity;
    late MockHttpClient mockHttpClient;
    late MoodScoringService service;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      mockAnalyzer = MockAudioMoodAnalyzer();
      mockRemoteRepo = MockRemoteRepository();
      mockCacheManager = MockRemoteCacheManager();
      mockSettingsRepo = MockSettingsRepository();
      mockConnectivity = MockConnectivityService();
      mockHttpClient = MockHttpClient();

      when(() => mockConnectivity.isOffline).thenReturn(false);
      when(() => mockConnectivity.isWifi).thenReturn(true);
      when(() => mockSettingsRepo.getSettings()).thenAnswer(
        (_) async => Success(
          domain.PlayerSettingsEntity.defaults.copyWith(
            downloadOverWifiOnly: true,
          ),
        ),
      );
      when(
        () => mockCacheManager.isTrackCached(any()),
      ).thenAnswer((_) async => false);

      service = MoodScoringService.forTesting(
        db,
        mockAnalyzer,
        remoteRepository: mockRemoteRepo,
        remoteCacheManager: mockCacheManager,
        settingsRepository: mockSettingsRepo,
        connectivityService: mockConnectivity,
        httpClient: mockHttpClient,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'analyzes local track and persists scores into track_mood_scores',
      () async {
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'track-1',
                path: '/music/song1.mp3',
                title: 'Uplifting Beat',
                durationMs: const Value(200000),
                format: 'mp3',
                source: TrackSource.local,
                createdAtMs: DateTime.now().millisecondsSinceEpoch,
              ),
            );

        when(
          () => mockAnalyzer.analyzeFile(
            '/music/song1.mp3',
            knownDuration: any(named: 'knownDuration'),
          ),
        ).thenAnswer(
          (_) async => {
            'Aggressive': 0.1,
            'Energetic': 0.85,
            'Focus': 0.4,
            'Joyful': 0.9,
            'Melancholy': 0.1,
            'Relaxing': 0.2,
            'Romantic': 0.3,
            'Sad': 0.05,
          },
        );

        final hasBefore = await service.hasUnanalyzedTracks();
        expect(hasBefore, isTrue);

        final result = await service.analyzeUnanalyzedTracks();
        expect(result.isSuccess, isTrue);

        final hasAfter = await service.hasUnanalyzedTracks();
        expect(hasAfter, isFalse);

        final scores = await (db.select(
          db.trackMoodScores,
        )..where((t) => t.trackId.equals('track-1'))).get();

        expect(scores.length, equals(8));
        final joyful = scores.firstWhere((s) => s.mood == 'Joyful');
        expect(joyful.score, equals(0.9));
        final energetic = scores.firstWhere((s) => s.mood == 'Energetic');
        expect(energetic.score, equals(0.85));
      },
    );

    test('scores remote track via byte-range chunk probe', () async {
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'remote-1',
              path: 'remote://server1/song.flac',
              remotePath: const Value('song.flac'),
              title: 'Remote Song',
              durationMs: const Value(240000),
              format: 'flac',
              source: TrackSource.remote,
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
            ),
          );

      when(() => mockRemoteRepo.getPlayableUri(any())).thenAnswer(
        (_) async => const Success('https://myserver.com/stream/song.flac'),
      );

      final fakeAudioChunk = Uint8List(16384);
      final response = http.StreamedResponse(
        Stream.value(fakeAudioChunk),
        206,
        contentLength: fakeAudioChunk.length,
      );

      when(() => mockHttpClient.send(any())).thenAnswer((_) async => response);

      when(
        () => mockAnalyzer.analyzeBytes(any(), format: any(named: 'format')),
      ).thenAnswer(
        (_) async => {
          'Aggressive': 0.2,
          'Energetic': 0.75,
          'Focus': 0.5,
          'Joyful': 0.8,
          'Melancholy': 0.1,
          'Relaxing': 0.3,
          'Romantic': 0.4,
          'Sad': 0.1,
        },
      );

      final result = await service.analyzeUnanalyzedTracks();
      expect(result.isSuccess, isTrue);
      expect((result as Success<int>).value, equals(1));

      final scores = await (db.select(
        db.trackMoodScores,
      )..where((t) => t.trackId.equals('remote-1'))).get();
      expect(scores.length, equals(8));
      final energetic = scores.firstWhere((s) => s.mood == 'Energetic');
      expect(energetic.score, equals(0.75));
    });

    test('falls back to genre metadata when audio analysis fails', () async {
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'genre-track',
              path: '/music/ambient.mp3',
              title: 'Ambient Clouds',
              durationMs: const Value(300000),
              format: 'mp3',
              source: TrackSource.local,
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
            ),
          );

      // Insert genre 'Ambient' for this track
      await db
          .into(db.genres)
          .insert(GenresCompanion.insert(id: 'g-ambient', name: 'Ambient'));
      await db.customStatement(
        'INSERT INTO track_genres (track_id, genre_id, count) VALUES (?, ?, 1)',
        ['genre-track', 'g-ambient'],
      );

      // Analyzer returns empty (audio analysis failed)
      when(
        () => mockAnalyzer.analyzeFile(
          '/music/ambient.mp3',
          knownDuration: any(named: 'knownDuration'),
        ),
      ).thenAnswer((_) async => {});

      final result = await service.analyzeUnanalyzedTracks();
      expect(result.isSuccess, isTrue);

      final scores = await (db.select(
        db.trackMoodScores,
      )..where((t) => t.trackId.equals('genre-track'))).get();
      expect(scores.length, equals(8));

      final relaxing = scores.firstWhere((s) => s.mood == 'Relaxing');
      expect(relaxing.score, equals(0.90));
      final focus = scores.firstWhere((s) => s.mood == 'Focus');
      expect(focus.score, equals(0.85));
    });

    test(
      'unanalyzable track records 0.0 scores to prevent infinite retry and playlist poisoning',
      () async {
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'broken-track',
                path: '/music/broken.mp3',
                title: 'Broken File',
                durationMs: const Value(10000),
                format: 'mp3',
                source: TrackSource.local,
                createdAtMs: DateTime.now().millisecondsSinceEpoch,
              ),
            );

        // Audio analysis fails
        when(
          () => mockAnalyzer.analyzeFile(
            any(),
            knownDuration: any(named: 'knownDuration'),
          ),
        ).thenAnswer((_) async => {});

        final result = await service.analyzeUnanalyzedTracks();
        expect(result.isSuccess, isTrue);

        // Should be marked analyzed
        final hasAfter = await service.hasUnanalyzedTracks();
        expect(hasAfter, isFalse);

        final scores = await (db.select(
          db.trackMoodScores,
        )..where((t) => t.trackId.equals('broken-track'))).get();
        expect(scores.length, equals(8));
        for (final s in scores) {
          expect(s.score, equals(0.0));
        }
      },
    );

    test(
      'defers remote track analysis when on cellular data and downloadOverWifiOnly is true',
      () async {
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'remote-cell',
                path: 'remote://srv/test.mp3',
                title: 'Remote Song',
                durationMs: const Value(180000),
                format: 'mp3',
                source: TrackSource.remote,
                createdAtMs: DateTime.now().millisecondsSinceEpoch,
              ),
            );

        // Not on Wi-Fi (e.g. mobile cellular)
        when(() => mockConnectivity.isWifi).thenReturn(false);

        final result = await service.analyzeUnanalyzedTracks();
        expect(result.isSuccess, isTrue);
        // Processed should be 0 because it was deferred
        expect((result as Success<int>).value, equals(0));

        // Still considered unanalyzed so it will be processed when on Wi-Fi
        final hasPending = await service.hasUnanalyzedTracks();
        expect(hasPending, isTrue);
      },
    );

    test(
      'uses transcoded stream format (mp3) instead of original m4a format when probing remote chunk',
      () async {
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'remote-m4a-transcoded',
                path: 'remote://srv/song.m4a',
                remotePath: const Value('id:123.m4a'),
                title: 'Transcoded Track',
                durationMs: const Value(200000),
                format: 'm4a',
                source: TrackSource.remote,
                createdAtMs: DateTime.now().millisecondsSinceEpoch,
              ),
            );

        when(() => mockRemoteRepo.getPlayableUri(any())).thenAnswer(
          (_) async => const Success(
            'https://demo.navidrome.org/rest/stream.view?id=123&maxBitRate=320&format=mp3',
          ),
        );

        final fakeAudioChunk = Uint8List(16384);
        final response = http.StreamedResponse(
          Stream.value(fakeAudioChunk),
          200,
          headers: {'content-type': 'audio/mpeg'},
          contentLength: fakeAudioChunk.length,
        );
        when(
          () => mockHttpClient.send(any()),
        ).thenAnswer((_) async => response);

        String? capturedFormat;
        when(
          () => mockAnalyzer.analyzeBytes(any(), format: any(named: 'format')),
        ).thenAnswer((invocation) async {
          capturedFormat = invocation.namedArguments[#format] as String?;
          return AudioMoodAnalyzer.zeroMoodScores();
        });

        await service.analyzeUnanalyzedTracks();
        expect(capturedFormat, equals('mp3'));
      },
    );

    test(
      'backs off after 3 consecutive remote timeouts instead of hammering the server',
      () async {
        for (var i = 0; i < 5; i++) {
          await db
              .into(db.tracks)
              .insert(
                TracksCompanion.insert(
                  id: 'remote-timeout-$i',
                  path: 'remote://srv/song$i.mp3',
                  remotePath: Value('id:$i.mp3'),
                  title: 'Track $i',
                  durationMs: const Value(180000),
                  format: 'mp3',
                  source: TrackSource.remote,
                  createdAtMs: DateTime.now().millisecondsSinceEpoch,
                ),
              );
        }

        when(() => mockRemoteRepo.getPlayableUri(any())).thenAnswer(
          (_) async => const Success(
            'https://demo.navidrome.org/rest/stream.view?id=1&format=mp3',
          ),
        );
        when(
          () => mockHttpClient.send(any()),
        ).thenThrow(TimeoutException('Timed out'));

        final result = await service.analyzeUnanalyzedTracks(limit: 5);
        expect(result.isSuccess, isTrue);
        expect((result as Success<int>).value, equals(0));
        // Stopped probing after 3 consecutive timeouts instead of hitting all 5
        verify(() => mockHttpClient.send(any())).called(3);
      },
    );

    test(
      'AudioMoodAnalyzer.isLikelyDecodableChunk filters unplayable chunks',
      () {
        // Reject JSON error response
        final jsonBytes = Uint8List.fromList(
          utf8.encode('{"subsonic-response":{"status":"failed"}}'),
        );
        expect(
          AudioMoodAnalyzer.isLikelyDecodableChunk(jsonBytes, 'mp3'),
          isFalse,
        );

        // Reject ID3v2 header larger than slice (artwork-only slice)
        final hugeId3 = Uint8List(4096);
        hugeId3[0] = 0x49; // I
        hugeId3[1] = 0x44; // D
        hugeId3[2] = 0x33; // 3
        // syncsafe size = 16384 (0x00, 0x01, 0x00, 0x00 -> 1 << 14 = 16384)
        hugeId3[7] = 0x01;
        expect(
          AudioMoodAnalyzer.isLikelyDecodableChunk(hugeId3, 'mp3'),
          isFalse,
        );

        // Reject non-faststart M4A (ftyp + mdat, no moov)
        final nonFaststartM4a = Uint8List(1024);
        // box 1: size 24, type 'ftyp'
        nonFaststartM4a[3] = 24;
        nonFaststartM4a.setRange(4, 8, 'ftyp'.codeUnits);
        // box 2: size 500000, type 'mdat'
        nonFaststartM4a[25] = 0x07;
        nonFaststartM4a[26] = 0xA1;
        nonFaststartM4a[27] = 0x20;
        nonFaststartM4a.setRange(28, 32, 'mdat'.codeUnits);
        expect(
          AudioMoodAnalyzer.isLikelyDecodableChunk(nonFaststartM4a, 'm4a'),
          isFalse,
        );

        // Accept faststart M4A (ftyp + moov contained in slice)
        final faststartM4a = Uint8List(1024);
        faststartM4a[3] = 24;
        faststartM4a.setRange(4, 8, 'ftyp'.codeUnits);
        faststartM4a[27] = 64;
        faststartM4a.setRange(28, 32, 'moov'.codeUnits);
        expect(
          AudioMoodAnalyzer.isLikelyDecodableChunk(faststartM4a, 'm4a'),
          isTrue,
        );
      },
    );
  });
}
