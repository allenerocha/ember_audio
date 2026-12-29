// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/playback_power_mode.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/lyrics_repository.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_queue_item.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_session.dart';
import 'package:ember_audio/features/mixtape/domain/repositories/mixtape_repository.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockMixtapeRepository extends Mock implements MixtapeRepository {}

class MockPlayerRepository extends Mock implements PlayerRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockLyricsRepository extends Mock implements LyricsRepository {}

class MockPlaylistRepository extends Mock implements PlaylistRepository {}

class MockPlaybackPowerMode extends Mock implements PlaybackPowerMode {}

void main() {
  late MockMixtapeRepository mixtapeRepository;
  late MockPlayerRepository playerRepository;
  late MockSettingsRepository settingsRepository;
  late MockLibraryRepository libraryRepository;
  late MockLyricsRepository lyricsRepository;
  late MockPlaylistRepository playlistRepository;
  late MockPlaybackPowerMode playbackPowerMode;

  late StreamController<MixtapeSession?> sessionController;
  late StreamController<String> mixtapeErrorController;

  late StreamController<Track?> currentTrackController;
  late StreamController<bool> playingController;
  late StreamController<Duration> positionController;
  late StreamController<Duration> durationController;
  late StreamController<List<Track>> queueController;
  late StreamController<List<double>> amplitudeController;
  late StreamController<String> playerErrorController;
  late StreamController<PlayerSettingsEntity> settingsController;
  late StreamController<bool> foregroundController;

  late PlayerBloc playerBloc;
  late MixtapeBloc mixtapeBloc;

  setUp(() {
    mixtapeRepository = MockMixtapeRepository();
    playerRepository = MockPlayerRepository();
    settingsRepository = MockSettingsRepository();
    libraryRepository = MockLibraryRepository();
    lyricsRepository = MockLyricsRepository();
    playlistRepository = MockPlaylistRepository();
    playbackPowerMode = MockPlaybackPowerMode();

    sessionController = StreamController<MixtapeSession?>.broadcast();
    mixtapeErrorController = StreamController<String>.broadcast();

    currentTrackController = StreamController<Track?>.broadcast();
    playingController = StreamController<bool>.broadcast();
    positionController = StreamController<Duration>.broadcast();
    durationController = StreamController<Duration>.broadcast();
    queueController = StreamController<List<Track>>.broadcast();
    amplitudeController = StreamController<List<double>>.broadcast();
    playerErrorController = StreamController<String>.broadcast();
    settingsController = StreamController<PlayerSettingsEntity>.broadcast();
    foregroundController = StreamController<bool>.broadcast();

    when(
      () => mixtapeRepository.sessionStream,
    ).thenAnswer((_) => sessionController.stream);
    when(
      () => mixtapeRepository.errorStream,
    ).thenAnswer((_) => mixtapeErrorController.stream);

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
    ).thenAnswer((_) => Stream.value(Duration.zero));
    when(
      () => playerRepository.bufferingStream,
    ).thenAnswer((_) => Stream.value(false));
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
    ).thenAnswer((_) => playerErrorController.stream);
    when(() => playerRepository.setVisualizerActive(any())).thenReturn(null);
    when(() => playerRepository.currentTrack).thenReturn(null);
    when(() => playerRepository.queue).thenReturn(const []);
    when(() => playerRepository.isPlaying).thenReturn(false);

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

    playerBloc = PlayerBloc(
      playerRepository,
      settingsRepository,
      libraryRepository,
      lyricsRepository,
      playlistRepository,
      playbackPowerMode,
    );

    mixtapeBloc = MixtapeBloc(mixtapeRepository, playerBloc, libraryRepository);
    mixtapeBloc.add(const MixtapeStarted());
  });

  tearDown(() async {
    await mixtapeBloc.close();
    await playerBloc.close();
    await sessionController.close();
    await mixtapeErrorController.close();
  });

  final host = MixtapeParticipant(
    id: 'host_1',
    nickname: 'Master DJ',
    avatarColor: 0xFF5500,
    isHost: true,
  );

  final guest = MixtapeParticipant(
    id: 'guest_1',
    nickname: 'Guest Listener',
    avatarColor: 0x0055FF,
    isHost: false,
  );

  final currentItem = MixtapeQueueItem(
    trackId: 'track_host_current',
    title: 'Master Active Track',
    artist: 'Master Artist',
    album: 'Master Album',
    durationMs: 240000,
    queuedBy: host,
  );

  final nextItem = MixtapeQueueItem(
    trackId: 'track_host_next',
    title: 'Master Queued Track',
    artist: 'Queued Artist',
    album: 'Queued Album',
    durationMs: 180000,
    queuedBy: guest,
  );

  MixtapeSession createGuestSession({
    MixtapeQueueItem? currentTrack,
    List<MixtapeQueueItem> queue = const [],
    bool isPlaying = true,
    int positionMs = 0,
    int durationMs = 240000,
  }) {
    return MixtapeSession(
      sessionId: 'session_123',
      roomPin: '1234',
      hostParticipant: host,
      participants: [host, guest],
      queue: queue,
      currentTrack: currentTrack,
      isPlaying: isPlaying,
      positionMs: positionMs,
      durationMs: durationMs,
      hostIp: '192.168.1.50',
      port: 8080,
    );
  }

  test(
    'Guest player mirrors host current track, queue, position, and status',
    () async {
      final guestSession = createGuestSession(
        currentTrack: currentItem,
        queue: [nextItem],
        isPlaying: true,
        positionMs: 45000,
        durationMs: 240000,
      );

      sessionController.add(guestSession);
      await pumpEventQueue();

      expect(playerBloc.state.currentTrack?.id, equals('track_host_current'));
      expect(
        playerBloc.state.currentTrack?.title,
        equals('Master Active Track'),
      );
      expect(playerBloc.state.isPlaying, isTrue);
      expect(playerBloc.state.position.inMilliseconds, equals(45000));
      expect(playerBloc.state.duration.inMilliseconds, equals(240000));

      // Full queue in player should be [currentTrack, nextItem]
      expect(playerBloc.state.queue.length, equals(2));
      expect(playerBloc.state.queue[0].id, equals('track_host_current'));
      expect(playerBloc.state.queue[1].id, equals('track_host_next'));
      expect(
        playerBloc.state.queue[1].artworkPath,
        equals(
          'http://192.168.1.50:8080/api/v1/artworks/track_host_next?pin=1234',
        ),
      );
    },
  );

  test(
    'Guest transport actions on PlayerBloc route to Mixtape transport commands',
    () async {
      when(
        () => mixtapeRepository.sendTransportCommand(
          command: any(named: 'command'),
          seekPositionMs: any(named: 'seekPositionMs'),
        ),
      ).thenAnswer((_) async {});

      final guestSession = createGuestSession(
        currentTrack: currentItem,
        queue: [nextItem],
        isPlaying: true,
        positionMs: 30000,
        durationMs: 240000,
      );

      sessionController.add(guestSession);
      await pumpEventQueue();

      // Toggle play/pause
      playerBloc.add(const PlayerPlayPauseToggled());
      await pumpEventQueue();
      verify(
        () => mixtapeRepository.sendTransportCommand(command: 'toggle'),
      ).called(1);

      // Skip next
      playerBloc.add(const PlayerNextRequested());
      await pumpEventQueue();
      verify(
        () => mixtapeRepository.sendTransportCommand(command: 'next'),
      ).called(1);

      // Seek
      playerBloc.add(const PlayerSeeked(Duration(milliseconds: 90000)));
      await pumpEventQueue();
      verify(
        () => mixtapeRepository.sendTransportCommand(
          command: 'seek',
          seekPositionMs: 90000,
        ),
      ).called(1);
    },
  );

  test(
    'Guest queue reorder on PlayerBloc routes to MixtapeRepository',
    () async {
      when(
        () => mixtapeRepository.reorderQueue(any(), any()),
      ).thenAnswer((_) async {});

      final item2 = MixtapeQueueItem(
        trackId: 'track_2',
        title: 'Track 2',
        artist: 'Artist 2',
        album: 'Album 2',
        durationMs: 150000,
        queuedBy: guest,
      );

      final guestSession = createGuestSession(
        currentTrack: currentItem,
        queue: [nextItem, item2],
        isPlaying: true,
        positionMs: 30000,
        durationMs: 240000,
      );

      sessionController.add(guestSession);
      await pumpEventQueue();

      // Queue in PlayerBloc has: [currentItem, nextItem, item2]
      // Reordering item2 (index 2) to nextItem's slot (index 1):
      playerBloc.add(const PlayerQueueReordered(2, 1));
      await pumpEventQueue();

      // Session queue indices: nextItem is 0, item2 is 1. (offset = 1)
      // So sessionOldIndex = 2 - 1 = 1, sessionNewIndex = 1 - 1 = 0.
      verify(() => mixtapeRepository.reorderQueue(1, 0)).called(1);
    },
  );

  test('Guest session end restores local player state', () async {
    final guestSession = createGuestSession(
      currentTrack: currentItem,
      queue: [nextItem],
      isPlaying: true,
      positionMs: 45000,
      durationMs: 240000,
    );

    sessionController.add(guestSession);
    await pumpEventQueue();
    expect(playerBloc.state.currentTrack?.id, equals('track_host_current'));

    // Session disconnects (null emitted)
    sessionController.add(null);
    await pumpEventQueue();

    // PlayerBloc resets to local repository state (which has currentTrack = null)
    expect(playerBloc.state.currentTrack, isNull);
    expect(playerBloc.state.queue, isEmpty);
  });
}
