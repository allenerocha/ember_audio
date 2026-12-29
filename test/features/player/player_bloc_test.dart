// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/playback_power_mode.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/lyrics_repository.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerRepository extends Mock implements PlayerRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockLyricsRepository extends Mock implements LyricsRepository {}

class MockPlaylistRepository extends Mock implements PlaylistRepository {}

class MockPlaybackPowerMode extends Mock implements PlaybackPowerMode {}

class FakeTrack extends Fake implements Track {}

void main() {
  late MockPlayerRepository playerRepository;
  late MockSettingsRepository settingsRepository;
  late MockLibraryRepository libraryRepository;
  late MockLyricsRepository lyricsRepository;
  late MockPlaylistRepository playlistRepository;
  late MockPlaybackPowerMode playbackPowerMode;
  late StreamController<Track?> currentTrackController;
  late StreamController<bool> playingController;
  late StreamController<Duration> positionController;
  late StreamController<Duration> bufferedPositionController;
  late StreamController<bool> bufferingController;
  late StreamController<Duration> durationController;
  late StreamController<List<Track>> queueController;
  late StreamController<List<double>> amplitudeController;
  late StreamController<String> errorController;
  late StreamController<PlayerSettingsEntity> settingsController;
  late StreamController<bool> foregroundController;

  setUpAll(() {
    registerFallbackValue(PlayerSettingsEntity.defaults);
    registerFallbackValue(FakeTrack());
  });

  setUp(() {
    playerRepository = MockPlayerRepository();
    settingsRepository = MockSettingsRepository();
    libraryRepository = MockLibraryRepository();
    lyricsRepository = MockLyricsRepository();
    playlistRepository = MockPlaylistRepository();
    playbackPowerMode = MockPlaybackPowerMode();

    currentTrackController = StreamController<Track?>.broadcast();
    playingController = StreamController<bool>.broadcast();
    positionController = StreamController<Duration>.broadcast();
    bufferedPositionController = StreamController<Duration>.broadcast();
    bufferingController = StreamController<bool>.broadcast();
    durationController = StreamController<Duration>.broadcast();
    queueController = StreamController<List<Track>>.broadcast();
    amplitudeController = StreamController<List<double>>.broadcast();
    errorController = StreamController<String>.broadcast();
    settingsController = StreamController<PlayerSettingsEntity>.broadcast();
    foregroundController = StreamController<bool>.broadcast();

    when(
      () => playerRepository.currentTrackStream,
    ).thenAnswer((_) => currentTrackController.stream);
    when(
      () => playerRepository.playingStream,
    ).thenAnswer((_) => playingController.stream);
    when(
      () => playerRepository.positionStream,
    ).thenAnswer((_) => positionController.stream);
    when(
      () => playerRepository.bufferedPositionStream,
    ).thenAnswer((_) => bufferedPositionController.stream);
    when(
      () => playerRepository.bufferingStream,
    ).thenAnswer((_) => bufferingController.stream);
    when(
      () => playerRepository.durationStream,
    ).thenAnswer((_) => durationController.stream);
    when(
      () => playerRepository.queueStream,
    ).thenAnswer((_) => queueController.stream);
    when(
      () => playerRepository.amplitudeStream,
    ).thenAnswer((_) => amplitudeController.stream);
    when(
      () => playerRepository.errorStream,
    ).thenAnswer((_) => errorController.stream);
    when(
      () => playerRepository.sleepTimerStream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => playerRepository.setVisualizerActive(any())).thenReturn(null);
    when(() => playbackPowerMode.isForeground).thenReturn(true);
    when(
      () => playbackPowerMode.foregroundStream,
    ).thenAnswer((_) => foregroundController.stream);
    when(
      () => settingsRepository.watchSettings(),
    ).thenAnswer((_) => settingsController.stream);
    when(
      () => settingsRepository.getSettings(),
    ).thenAnswer((_) async => const Success(PlayerSettingsEntity.defaults));
    when(
      () => libraryRepository.markTrackPlayed(any()),
    ).thenAnswer((_) async => const Success(null));
    when(
      () => lyricsRepository.getLyricsForTrack(any()),
    ).thenAnswer((_) async => const Success(null));
  });

  tearDown(() async {
    await currentTrackController.close();
    await playingController.close();
    await positionController.close();
    await bufferedPositionController.close();
    await bufferingController.close();
    await durationController.close();
    await queueController.close();
    await amplitudeController.close();
    await errorController.close();
    await settingsController.close();
    await foregroundController.close();
  });

  test(
    'PlayerBloc handles errorStream discretely without sticky cached error state',
    () async {
      final bloc = PlayerBloc(
        playerRepository,
        settingsRepository,
        libraryRepository,
        lyricsRepository,
        playlistRepository,
        playbackPowerMode,
      );
      bloc.add(const PlayerStarted());

      await pumpEventQueue();

      expect(bloc.state.errorMessage, isNull);

      errorController.add('Error decoding audio');
      await pumpEventQueue();

      expect(bloc.state.errorMessage, equals('Error decoding audio'));

      // Visualizer / user interaction clears error state
      when(
        () => settingsRepository.updateSettings(any()),
      ).thenAnswer((_) async => const Success(PlayerSettingsEntity.defaults));
      bloc.add(const PlayerVisualizerChanged(.waveform));
      await pumpEventQueue();

      expect(bloc.state.errorMessage, isNull);

      // Amplitude updates should NOT re-trigger the previous error message
      // (and are ignored unless display mode is visualizer).
      amplitudeController.add([0.5, 0.6, 0.7]);
      await pumpEventQueue();

      expect(bloc.state.errorMessage, isNull);

      await bloc.close();
    },
  );

  test('PlayerBloc handles PlayerQueueItemRemoved', () async {
    final bloc = PlayerBloc(
      playerRepository,
      settingsRepository,
      libraryRepository,
      lyricsRepository,
      playlistRepository,
      playbackPowerMode,
    );

    when(
      () => playerRepository.removeQueueItemAt(any()),
    ).thenAnswer((_) async => const Success(null));

    bloc.add(const PlayerQueueItemRemoved(2));
    await pumpEventQueue();

    verify(() => playerRepository.removeQueueItemAt(2)).called(1);
    await bloc.close();
  });

  test(
    'PlayerBloc handles PlayerAppendTracks without restarting playback',
    () async {
      final bloc = PlayerBloc(
        playerRepository,
        settingsRepository,
        libraryRepository,
        lyricsRepository,
        playlistRepository,
        playbackPowerMode,
      );
      bloc.add(const PlayerStarted());
      await pumpEventQueue();

      final track1 = Track(
        id: 't1',
        title: 'Track 1',
        artist: 'Artist 1',
        album: 'Album 1',
        durationMs: 180000,
        path: '/path/1.mp3',
        format: 'mp3',
        source: TrackSource.local,
        createdAt: DateTime(2025, 1, 1),
      );
      final track2 = Track(
        id: 't2',
        title: 'Track 2',
        artist: 'Artist 2',
        album: 'Album 2',
        durationMs: 200000,
        path: '/path/2.mp3',
        format: 'mp3',
        source: TrackSource.local,
        createdAt: DateTime(2025, 1, 1),
      );

      // 1. When no track is playing, appending initiates queue
      when(
        () => playerRepository.setQueue(any()),
      ).thenAnswer((_) async => const Success(null));
      bloc.add(PlayerAppendTracks([track1]));
      await pumpEventQueue();
      verify(() => playerRepository.setQueue([track1])).called(1);

      // 2. When a track is already playing, appending calls appendToQueue without setQueue
      playingController.add(true);
      positionController.add(Duration.zero);
      durationController.add(const Duration(minutes: 3));
      queueController.add([track1]);
      settingsController.add(PlayerSettingsEntity.defaults);
      currentTrackController.add(track1);
      await pumpEventQueue();

      when(
        () => playerRepository.appendToQueue(any()),
      ).thenAnswer((_) async => const Success(null));
      bloc.add(PlayerAppendTracks([track2]));
      await pumpEventQueue();

      verify(() => playerRepository.appendToQueue([track2])).called(1);

      await bloc.close();
    },
  );

  test('PlayerBloc handles PlayerTracksUpdated', () async {
    final bloc = PlayerBloc(
      playerRepository,
      settingsRepository,
      libraryRepository,
      lyricsRepository,
      playlistRepository,
      playbackPowerMode,
    );

    final track = Track(
      id: 't1',
      title: 'Track 1',
      artist: 'Artist 1',
      album: 'Album 1',
      durationMs: 180000,
      path: '/path/1.mp3',
      format: 'mp3',
      source: TrackSource.remote,
      createdAt: DateTime(2025, 1, 1),
      isExplicit: true,
    );

    when(
      () => playerRepository.updateTracksMetadata(any()),
    ).thenAnswer((_) async => const Success(null));

    bloc.add(PlayerTracksUpdated([track]));
    await pumpEventQueue();

    verify(() => playerRepository.updateTracksMetadata([track])).called(1);
    await bloc.close();
  });

  test(
    'PlayerBloc calls markTrackPlayed only once per track across ticks',
    () async {
      final bloc = PlayerBloc(
        playerRepository,
        settingsRepository,
        libraryRepository,
        lyricsRepository,
        playlistRepository,
        playbackPowerMode,
      );
      bloc.add(const PlayerStarted());
      await pumpEventQueue();

      final track = Track(
        id: 'new_remote_1',
        title: 'New Track',
        artist: 'Artist 1',
        album: 'Album 1',
        durationMs: 180000,
        path: 'remote://srv1/song.flac',
        format: 'flac',
        source: TrackSource.remote,
        createdAt: DateTime(2025, 1, 1),
        isNew: true,
      );

      playingController.add(true);
      durationController.add(const Duration(minutes: 3));
      queueController.add([track]);
      settingsController.add(PlayerSettingsEntity.defaults);
      currentTrackController.add(track);
      positionController.add(Duration.zero);
      await pumpEventQueue();

      // Emit multiple subsequent state ticks while in-memory track still has isNew: true
      playingController.add(false);
      await pumpEventQueue();
      playingController.add(true);
      await pumpEventQueue();

      verify(() => libraryRepository.markTrackPlayed('new_remote_1')).called(1);
      await bloc.close();
    },
  );
}
