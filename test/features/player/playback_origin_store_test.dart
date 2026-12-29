// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/playback_power_mode.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/lyrics_repository.dart';
import 'package:ember_audio/features/player/data/playback_origin_store.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  final testTrack = Track(
    id: 't1',
    title: 'Pictures of You',
    artist: 'The Cure',
    album: 'Disintegration',
    durationMs: 448000,
    path: '/music/pictures.flac',
    format: 'flac',
    source: TrackSource.local,
    createdAt: DateTime(2025, 1, 1),
  );

  setUpAll(() {
    registerFallbackValue(FakeTrack());
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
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
      () => playlistRepository.watchPlaylistTracks(any()),
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => playlistRepository.watchPlaylists(),
    ).thenAnswer((_) => const Stream.empty());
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
    'PlaybackOriginStore persists playlist origin and notifies when requested',
    () async {
      final store = PlaybackOriginStore();
      final emitted = <PlaybackOrigin>[];
      final sub = store.originStream.listen(emitted.add);

      await store.save(
        const PlaybackOrigin(
          playlistId: 'pl_1',
          playlistName: 'Late Night Goth',
        ),
        notify: false,
      );
      expect(emitted, isEmpty);

      final loaded = await store.load();
      expect(loaded?.playlistId, 'pl_1');
      expect(loaded?.playlistName, 'Late Night Goth');

      await store.save(
        const PlaybackOrigin(playlistId: 'pl_2', playlistName: 'Road Trip'),
      );
      await pumpEventQueue();
      expect(emitted.length, 1);
      expect(emitted.single.playlistName, 'Road Trip');

      await sub.cancel();
    },
  );

  test(
    'PlayerBloc restores playlist title after restart and keeps it when queue emits',
    () async {
      final store = PlaybackOriginStore();
      await store.save(
        const PlaybackOrigin(
          playlistId: 'pl_1',
          playlistName: 'Late Night Goth',
        ),
        notify: false,
      );

      final bloc = PlayerBloc(
        playerRepository,
        settingsRepository,
        libraryRepository,
        lyricsRepository,
        playlistRepository,
        playbackPowerMode,
        null,
        store,
      );
      bloc.add(const PlayerStarted());
      await pumpEventQueue();

      expect(bloc.state.activePlaylistId, 'pl_1');
      expect(bloc.state.activePlaylistName, 'Late Night Goth');

      currentTrackController.add(testTrack);
      playingController.add(false);
      positionController.add(const Duration(seconds: 45));
      durationController.add(const Duration(milliseconds: 448000));
      queueController.add([testTrack]);
      settingsController.add(PlayerSettingsEntity.defaults);
      bufferedPositionController.add(Duration.zero);
      bufferingController.add(false);
      await pumpEventQueue();

      expect(bloc.state.currentTrack?.id, 't1');
      expect(bloc.state.activePlaylistId, 'pl_1');
      expect(bloc.state.activePlaylistName, 'Late Night Goth');

      // Re-dispatching PlayerStarted (e.g. UI reattach) keeps origin intact.
      bloc.add(const PlayerStarted());
      await pumpEventQueue();
      expect(bloc.state.activePlaylistName, 'Late Night Goth');

      await bloc.close();
    },
  );

  test(
    'PlayerBloc backfills missing playlistName from PlaylistRepository on restart',
    () async {
      final store = PlaybackOriginStore();
      await store.save(const PlaybackOrigin(playlistId: 'pl_1'), notify: false);
      when(() => playlistRepository.watchPlaylists()).thenAnswer(
        (_) => Stream.value([
          Playlist(
            id: 'pl_1',
            name: 'Recovered Playlist',
            createdAt: DateTime(2025, 1, 1),
            updatedAt: DateTime(2025, 1, 1),
            trackCount: 1,
          ),
        ]),
      );

      final bloc = PlayerBloc(
        playerRepository,
        settingsRepository,
        libraryRepository,
        lyricsRepository,
        playlistRepository,
        playbackPowerMode,
        null,
        store,
      );
      bloc.add(const PlayerStarted());
      await pumpEventQueue();

      expect(bloc.state.activePlaylistId, 'pl_1');
      expect(bloc.state.activePlaylistName, 'Recovered Playlist');

      await bloc.close();
    },
  );

  test(
    'PlayerBloc updates playlist origin when external surface (e.g. CarPlay) plays a playlist',
    () async {
      final store = PlaybackOriginStore();
      final bloc = PlayerBloc(
        playerRepository,
        settingsRepository,
        libraryRepository,
        lyricsRepository,
        playlistRepository,
        playbackPowerMode,
        null,
        store,
      );
      bloc.add(const PlayerStarted());
      await pumpEventQueue();

      await store.save(
        const PlaybackOrigin(playlistId: 'pl_car', playlistName: 'CarPlay Mix'),
      );
      await pumpEventQueue();

      expect(bloc.state.activePlaylistId, 'pl_car');
      expect(bloc.state.activePlaylistName, 'CarPlay Mix');

      await bloc.close();
    },
  );
}
