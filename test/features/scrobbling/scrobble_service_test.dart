// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart' hide Track;
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/connectivity_service.dart';
import 'package:ember_audio/features/scrobbling/data/services/lastfm_client.dart';
import 'package:ember_audio/features/scrobbling/data/services/listenbrainz_client.dart';
import 'package:ember_audio/features/scrobbling/data/services/scrobble_credential_store.dart';
import 'package:ember_audio/features/scrobbling/data/services/scrobble_service.dart';
import 'package:ember_audio/features/scrobbling/domain/entities/scrobble_credential.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockScrobbleCredentialStore extends Mock
    implements ScrobbleCredentialStore {}

class MockLastFmClient extends Mock implements LastFmClient {}

class MockListenBrainzClient extends Mock implements ListenBrainzClient {}

class MockConnectivityService extends Mock implements ConnectivityService {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late AppDatabase db;
  late MockScrobbleCredentialStore mockCredentialStore;
  late MockLastFmClient mockLastFmClient;
  late MockListenBrainzClient mockListenBrainzClient;
  late MockConnectivityService mockConnectivityService;
  late MockSettingsRepository mockSettingsRepository;
  late StreamController<bool> connectivityController;
  late StreamController<PlayerSettingsEntity> settingsController;
  late ScrobbleService service;

  final testTrack = Track(
    id: 'track_1',
    path: '/music/song.flac',
    title: 'March of the Pigs',
    artist: 'Nine Inch Nails',
    album: 'The Downward Spiral',
    durationMs: 180000, // 3 minutes
    format: 'flac',
    source: TrackSource.local,
    createdAt: DateTime.now(),
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    mockCredentialStore = MockScrobbleCredentialStore();
    mockLastFmClient = MockLastFmClient();
    mockListenBrainzClient = MockListenBrainzClient();
    mockConnectivityService = MockConnectivityService();
    mockSettingsRepository = MockSettingsRepository();

    connectivityController = StreamController<bool>.broadcast();
    settingsController = StreamController<PlayerSettingsEntity>.broadcast();

    when(() => mockConnectivityService.isOffline).thenReturn(false);
    when(() => mockConnectivityService.isWifi).thenReturn(true);
    when(
      () => mockConnectivityService.onConnectivityChanged,
    ).thenAnswer((_) => connectivityController.stream);

    when(
      () => mockSettingsRepository.watchSettings(),
    ).thenAnswer((_) => settingsController.stream);

    when(() => mockCredentialStore.getLastFmCredential()).thenAnswer(
      (_) async =>
          const LastFmCredential(username: 'test_user', sessionKey: 'sk_123'),
    );

    when(() => mockCredentialStore.getListenBrainzCredential()).thenAnswer(
      (_) async => const ListenBrainzCredential(
        username: 'test_user',
        token: 'token_123',
      ),
    );

    when(
      () => mockLastFmClient.updateNowPlaying(
        artist: any(named: 'artist'),
        track: any(named: 'track'),
        album: any(named: 'album'),
        sessionKey: any(named: 'sessionKey'),
      ),
    ).thenAnswer((_) async {});

    when(
      () => mockLastFmClient.scrobble(
        artist: any(named: 'artist'),
        track: any(named: 'track'),
        album: any(named: 'album'),
        timestampSeconds: any(named: 'timestampSeconds'),
        durationSeconds: any(named: 'durationSeconds'),
        sessionKey: any(named: 'sessionKey'),
      ),
    ).thenAnswer((_) async {});

    when(
      () => mockListenBrainzClient.submitPlayingNow(
        artist: any(named: 'artist'),
        track: any(named: 'track'),
        album: any(named: 'album'),
        userToken: any(named: 'userToken'),
      ),
    ).thenAnswer((_) async {});

    when(
      () => mockListenBrainzClient.submitSingle(
        artist: any(named: 'artist'),
        track: any(named: 'track'),
        album: any(named: 'album'),
        listenedAtSeconds: any(named: 'listenedAtSeconds'),
        durationMs: any(named: 'durationMs'),
        userToken: any(named: 'userToken'),
      ),
    ).thenAnswer((_) async {});

    service = ScrobbleService(
      db,
      mockCredentialStore,
      mockLastFmClient,
      mockListenBrainzClient,
      mockConnectivityService,
      mockSettingsRepository,
    );

    service.updateSettings(
      PlayerSettingsEntity.defaults.copyWith(
        lastFmEnabled: true,
        listenBrainzEnabled: true,
      ),
    );
  });

  tearDown(() async {
    service.dispose();
    await connectivityController.close();
    await settingsController.close();
    await db.close();
  });

  group('ScrobbleService', () {
    test(
      'onTrackPlaybackStarted triggers now playing updates when online',
      () async {
        await service.onTrackPlaybackStarted(testTrack);

        verify(
          () => mockLastFmClient.updateNowPlaying(
            artist: 'Nine Inch Nails',
            track: 'March of the Pigs',
            album: 'The Downward Spiral',
            sessionKey: 'sk_123',
          ),
        ).called(1);

        verify(
          () => mockListenBrainzClient.submitPlayingNow(
            artist: 'Nine Inch Nails',
            track: 'March of the Pigs',
            album: 'The Downward Spiral',
            userToken: 'token_123',
          ),
        ).called(1);
      },
    );

    test('ignores tracks under 30 seconds', () async {
      final shortTrack = Track(
        id: 'short',
        path: '/short.mp3',
        title: 'Intro',
        artist: 'Nine Inch Nails',
        album: 'The Downward Spiral',
        durationMs: 25000,
        format: 'mp3',
        source: TrackSource.local,
        createdAt: DateTime.now(),
      );

      await service.onTrackPlaybackStarted(shortTrack);
      await service.onTrackPlaybackProgress(
        shortTrack,
        const Duration(seconds: 20),
      );

      verifyNever(
        () => mockLastFmClient.scrobble(
          artist: any(named: 'artist'),
          track: any(named: 'track'),
          sessionKey: any(named: 'sessionKey'),
          timestampSeconds: any(named: 'timestampSeconds'),
        ),
      );
    });

    test('ignores podcasts when scrobblePodcasts is false', () async {
      final podcastTrack = Track(
        id: 'rss_ep_1',
        path: 'http://example.com/episode.mp3',
        title: 'Episode 1',
        artist: 'Podcast Show',
        album: 'Podcast Show',
        durationMs: 600000,
        format: 'mp3',
        source: TrackSource.remote,
        createdAt: DateTime.now(),
      );

      service.updateSettings(
        PlayerSettingsEntity.defaults.copyWith(
          lastFmEnabled: true,
          scrobblePodcasts: false,
        ),
      );

      await service.onTrackPlaybackStarted(podcastTrack);
      await service.onTrackPlaybackProgress(
        podcastTrack,
        const Duration(seconds: 300),
      );

      verifyNever(
        () => mockLastFmClient.scrobble(
          artist: any(named: 'artist'),
          track: any(named: 'track'),
          sessionKey: any(named: 'sessionKey'),
          timestampSeconds: any(named: 'timestampSeconds'),
        ),
      );
    });

    test(
      'triggers scrobble at 50% threshold and only scrobbles once',
      () async {
        await service.onTrackPlaybackStarted(testTrack);

        // Before 50% (track is 180s, 50% is 90s)
        await service.onTrackPlaybackProgress(
          testTrack,
          const Duration(seconds: 40),
        );
        verifyNever(
          () => mockLastFmClient.scrobble(
            artist: any(named: 'artist'),
            track: any(named: 'track'),
            sessionKey: any(named: 'sessionKey'),
            timestampSeconds: any(named: 'timestampSeconds'),
          ),
        );

        // Reaching 90s
        await service.onTrackPlaybackProgress(
          testTrack,
          const Duration(seconds: 90),
        );

        verify(
          () => mockLastFmClient.scrobble(
            artist: 'Nine Inch Nails',
            track: 'March of the Pigs',
            album: 'The Downward Spiral',
            durationSeconds: 180,
            sessionKey: 'sk_123',
            timestampSeconds: any(named: 'timestampSeconds'),
          ),
        ).called(1);

        verify(
          () => mockListenBrainzClient.submitSingle(
            artist: 'Nine Inch Nails',
            track: 'March of the Pigs',
            album: 'The Downward Spiral',
            durationMs: 180000,
            userToken: 'token_123',
            listenedAtSeconds: any(named: 'listenedAtSeconds'),
          ),
        ).called(1);

        // Subsequent position updates should not trigger another scrobble
        await service.onTrackPlaybackProgress(
          testTrack,
          const Duration(seconds: 120),
        );
        verifyNever(
          () => mockLastFmClient.scrobble(
            artist: any(named: 'artist'),
            track: any(named: 'track'),
            sessionKey: any(named: 'sessionKey'),
            timestampSeconds: any(named: 'timestampSeconds'),
          ),
        );
      },
    );

    test(
      'persists to offline queue when offline and flushes on reconnect',
      () async {
        // Set offline
        when(() => mockConnectivityService.isOffline).thenReturn(true);

        await service.onTrackPlaybackStarted(testTrack);
        await service.onTrackPlaybackProgress(
          testTrack,
          const Duration(seconds: 90),
        );

        // Remote APIs should NOT have been called while offline
        verifyNever(
          () => mockLastFmClient.scrobble(
            artist: any(named: 'artist'),
            track: any(named: 'track'),
            sessionKey: any(named: 'sessionKey'),
            timestampSeconds: any(named: 'timestampSeconds'),
          ),
        );

        // Verify pending scrobbles table received records
        final pending = await db.getPendingScrobbles();
        expect(pending.length, equals(2)); // 1 for lastfm, 1 for listenbrainz
        expect(pending.any((p) => p.service == 'lastfm'), isTrue);
        expect(pending.any((p) => p.service == 'listenbrainz'), isTrue);

        // Now bring connection back online
        when(() => mockConnectivityService.isOffline).thenReturn(false);

        final flushed = await service.flushQueue();
        expect(flushed, equals(2));

        // Verified remote APIs were called during flush
        verify(
          () => mockLastFmClient.scrobble(
            artist: 'Nine Inch Nails',
            track: 'March of the Pigs',
            album: 'The Downward Spiral',
            sessionKey: 'sk_123',
            durationSeconds: 180,
            timestampSeconds: any(named: 'timestampSeconds'),
          ),
        ).called(1);

        verify(
          () => mockListenBrainzClient.submitSingle(
            artist: 'Nine Inch Nails',
            track: 'March of the Pigs',
            album: 'The Downward Spiral',
            durationMs: 180000,
            userToken: 'token_123',
            listenedAtSeconds: any(named: 'listenedAtSeconds'),
          ),
        ).called(1);

        // Verify queue is now empty
        final remaining = await db.getPendingScrobbles();
        expect(remaining.isEmpty, isTrue);
      },
    );
  });
}
