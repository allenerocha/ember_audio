// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/playback_power_mode.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/lyrics_repository.dart';
import 'package:ember_audio/features/mixtape/data/repositories/mixtape_repository_impl.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_client_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_discovery_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_server_service.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_message.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_permissions.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/player/domain/entities/sleep_timer.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:ember_audio/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPlayerRepository extends Mock implements PlayerRepository {}

class _MockSettingsRepository extends Mock implements SettingsRepository {}

class _MockLibraryRepository extends Mock implements LibraryRepository {}

class _MockLyricsRepository extends Mock implements LyricsRepository {}

class _MockPlaylistRepository extends Mock implements PlaylistRepository {}

class _MockPlaybackPowerMode extends Mock implements PlaybackPowerMode {}

class _MockDiscoveryService extends Mock implements MixtapeDiscoveryService {}

class _MockSubscriptionRepository extends Mock
    implements SubscriptionRepository {}

Track _makeTrack(String id, String title, {String artist = 'Artist'}) {
  return Track(
    id: id,
    path: '/music/$id.flac',
    title: title,
    artist: artist,
    album: 'Album',
    durationMs: 200000,
    format: 'flac',
    source: TrackSource.local,
    createdAt: DateTime(2026),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(_makeTrack('fallback', 'Fallback'));
  });

  late _MockPlayerRepository playerRepository;
  late _MockSettingsRepository settingsRepository;
  late _MockLibraryRepository libraryRepository;
  late _MockLyricsRepository lyricsRepository;
  late _MockPlaylistRepository playlistRepository;
  late _MockPlaybackPowerMode playbackPowerMode;
  late _MockDiscoveryService discoveryService;
  late _MockSubscriptionRepository subscriptionRepository;

  late MixtapeServerService serverService;
  late MixtapeClientService clientService;
  late MixtapeRepositoryImpl mixtapeRepository;

  late StreamController<Track?> currentTrackController;
  late StreamController<bool> playingController;
  late StreamController<Duration> positionController;
  late StreamController<Duration> durationController;
  late StreamController<List<Track>> queueController;
  late StreamController<List<double>> amplitudeController;
  late StreamController<String> playerErrorController;
  late StreamController<PlayerSettingsEntity> settingsController;
  late StreamController<bool> foregroundController;
  late StreamController<SleepTimerState> sleepTimerController;

  late List<Track> liveQueue;
  Track? liveCurrentTrack;
  bool livePlaying = true;

  late PlayerBloc playerBloc;
  late MixtapeBloc mixtapeBloc;

  final trackHistory = _makeTrack('t_hist', 'History Track');
  final trackCurrent = _makeTrack('t_cur', 'Current Track');
  final trackNext1 = _makeTrack('t_up1', 'Upcoming One');
  final trackNext2 = _makeTrack('t_up2', 'Upcoming Two');
  final trackGuest = _makeTrack(
    't_guest',
    'Guest Request',
    artist: 'Guest Band',
  );

  Future<int> findFreePort() async {
    final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = socket.port;
    await socket.close();
    return port;
  }

  void emitPlayerSnapshot() {
    currentTrackController.add(liveCurrentTrack);
    playingController.add(livePlaying);
    queueController.add(List<Track>.unmodifiable(liveQueue));
  }

  setUp(() async {
    playerRepository = _MockPlayerRepository();
    settingsRepository = _MockSettingsRepository();
    libraryRepository = _MockLibraryRepository();
    lyricsRepository = _MockLyricsRepository();
    playlistRepository = _MockPlaylistRepository();
    playbackPowerMode = _MockPlaybackPowerMode();
    discoveryService = _MockDiscoveryService();
    subscriptionRepository = _MockSubscriptionRepository();

    currentTrackController = StreamController<Track?>.broadcast();
    playingController = StreamController<bool>.broadcast();
    positionController = StreamController<Duration>.broadcast();
    durationController = StreamController<Duration>.broadcast();
    queueController = StreamController<List<Track>>.broadcast();
    amplitudeController = StreamController<List<double>>.broadcast();
    playerErrorController = StreamController<String>.broadcast();
    settingsController = StreamController<PlayerSettingsEntity>.broadcast();
    foregroundController = StreamController<bool>.broadcast();
    sleepTimerController = StreamController<SleepTimerState>.broadcast();

    liveQueue = [trackHistory, trackCurrent, trackNext1, trackNext2];
    liveCurrentTrack = trackCurrent;
    livePlaying = true;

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
    when(
      () => playerRepository.sleepTimerStream,
    ).thenAnswer((_) => sleepTimerController.stream);
    when(() => playerRepository.setVisualizerActive(any())).thenReturn(null);
    when(
      () => playerRepository.currentTrack,
    ).thenAnswer((_) => liveCurrentTrack);
    when(() => playerRepository.queue).thenAnswer((_) => liveQueue);
    when(() => playerRepository.isPlaying).thenAnswer((_) => livePlaying);

    when(
      () => playerRepository.setQueue(
        any(),
        startIndex: any(named: 'startIndex'),
        preservePlayback: any(named: 'preservePlayback'),
      ),
    ).thenAnswer((invocation) async {
      final tracks = invocation.positionalArguments[0] as List<Track>;
      final startIndex = invocation.namedArguments[#startIndex] as int? ?? 0;
      liveQueue = List<Track>.from(tracks);
      liveCurrentTrack = liveQueue.isEmpty
          ? null
          : liveQueue[startIndex.clamp(0, liveQueue.length - 1)];
      emitPlayerSnapshot();
      return const Success(null);
    });

    when(() => playerRepository.appendToQueue(any())).thenAnswer((
      invocation,
    ) async {
      final tracks = invocation.positionalArguments[0] as List<Track>;
      liveQueue = [...liveQueue, ...tracks];
      emitPlayerSnapshot();
      return const Success(null);
    });

    when(() => playerRepository.playNext(any())).thenAnswer((invocation) async {
      final tracks = invocation.positionalArguments[0] as List<Track>;
      final curIdx = liveCurrentTrack != null
          ? liveQueue.indexWhere((t) => t.id == liveCurrentTrack!.id)
          : -1;
      final insertIdx = curIdx >= 0 ? curIdx + 1 : 0;
      final updated = List<Track>.from(liveQueue)..insertAll(insertIdx, tracks);
      liveQueue = updated;
      emitPlayerSnapshot();
      return const Success(null);
    });

    when(() => playerRepository.reorderQueue(any(), any())).thenAnswer((
      invocation,
    ) async {
      final oldIndex = invocation.positionalArguments[0] as int;
      final newIndex = invocation.positionalArguments[1] as int;
      final updated = List<Track>.from(liveQueue);
      final item = updated.removeAt(oldIndex);
      updated.insert(newIndex, item);
      liveQueue = updated;
      emitPlayerSnapshot();
      return const Success(null);
    });

    when(() => playerRepository.removeQueueItemAt(any())).thenAnswer((
      invocation,
    ) async {
      final idx = invocation.positionalArguments[0] as int;
      final updated = List<Track>.from(liveQueue)..removeAt(idx);
      liveQueue = updated;
      emitPlayerSnapshot();
      return const Success(null);
    });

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
      () => lyricsRepository.getLyricsForTrack(any()),
    ).thenAnswer((_) async => const Success(null));
    when(
      () => libraryRepository.markTrackPlayed(any()),
    ).thenAnswer((_) async => const Success(null));

    when(
      () => libraryRepository.getTrackById(trackGuest.id),
    ).thenAnswer((_) async => Success(trackGuest));
    when(
      () => libraryRepository.getTrackById(trackNext1.id),
    ).thenAnswer((_) async => Success(trackNext1));
    when(
      () => libraryRepository.getTrackById(trackNext2.id),
    ).thenAnswer((_) async => Success(trackNext2));
    when(
      () => libraryRepository.searchLibrary(any()),
    ).thenAnswer((_) async => const LibrarySearchResults());

    when(
      () => discoveryService.discoveredServices,
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => discoveryService.startAdvertising(
        sessionName: any(named: 'sessionName'),
        port: any(named: 'port'),
        roomPin: any(named: 'roomPin'),
      ),
    ).thenAnswer((_) async {});
    when(() => discoveryService.stopAdvertising()).thenAnswer((_) async {});
    when(() => discoveryService.dispose()).thenReturn(null);

    serverService = MixtapeServerService();
    clientService = MixtapeClientService();
    mixtapeRepository = MixtapeRepositoryImpl(
      libraryRepository: libraryRepository,
      serverService: serverService,
      clientService: clientService,
      discoveryService: discoveryService,
      subscriptionRepository: subscriptionRepository,
    );

    playerBloc = PlayerBloc(
      playerRepository,
      settingsRepository,
      libraryRepository,
      lyricsRepository,
      playlistRepository,
      playbackPowerMode,
    );
    playerBloc.add(const PlayerStarted());
    await pumpEventQueue();

    settingsController.add(PlayerSettingsEntity.defaults);
    durationController.add(const Duration(milliseconds: 200000));
    positionController.add(Duration.zero);
    emitPlayerSnapshot();
    await pumpEventQueue();

    mixtapeBloc = MixtapeBloc(mixtapeRepository, playerBloc, libraryRepository);
    mixtapeBloc.add(const MixtapeStarted());
    await pumpEventQueue();
  });

  tearDown(() async {
    await mixtapeBloc.close();
    await playerBloc.close();
    mixtapeRepository.dispose();
    await currentTrackController.close();
    await playingController.close();
    await positionController.close();
    await durationController.close();
    await queueController.close();
    await amplitudeController.close();
    await playerErrorController.close();
    await settingsController.close();
    await foregroundController.close();
    await sleepTimerController.close();
  });

  test(
    'Use current queue syncs host upcoming tracks to MixtapeSession and keeps guest add & reorder in sync',
    () async {
      final port = await findFreePort();
      mixtapeBloc.add(
        MixtapeHostRequested(
          nickname: 'DJ Host',
          port: port,
          startNewQueue: false,
        ),
      );
      await pumpEventQueue(times: 20);

      final session = mixtapeBloc.state.session;
      expect(session, isNotNull);
      expect(session!.currentTrack?.trackId, equals(trackCurrent.id));
      // Only tracks AFTER currentTrack are in the upcoming Mixtape queue
      expect(
        session.queue.map((q) => q.trackId).toList(),
        equals([trackNext1.id, trackNext2.id]),
      );

      // Connect a simulated web guest over WebSocket
      final ws = await WebSocket.connect('ws://127.0.0.1:$port/ws');
      final syncs = <Map<String, dynamic>>[];
      ws.listen((data) {
        final map = jsonDecode(data.toString()) as Map<String, dynamic>;
        if (map['type'] == 'session_sync') {
          syncs.add(map['session'] as Map<String, dynamic>);
        }
      });

      final webGuest = MixtapeParticipant(
        id: 'web_1',
        nickname: 'WebGuest',
        avatarColor: 0xFFE05A47,
      );
      ws.add(
        MixtapeHandshakeMessage(
          participant: webGuest,
          roomPin: session.roomPin,
        ).encode(),
      );
      await pumpEventQueue(times: 20);

      // Web guest sees the full existing upcoming queue immediately on connect
      expect(syncs, isNotEmpty);
      final initialWebQueue = syncs.last['queue'] as List<dynamic>;
      expect(
        initialWebQueue.map((e) => (e as Map)['trackId']).toList(),
        equals([trackNext1.id, trackNext2.id]),
      );

      // Web guest queues a track
      ws.add(
        MixtapeQueueAddMessage(
          trackId: trackGuest.id,
          title: trackGuest.title,
          artist: trackGuest.artist,
          album: trackGuest.album,
          durationMs: trackGuest.durationMs,
          queuedBy: webGuest,
        ).encode(),
      );
      await pumpEventQueue(times: 20);

      // Both PlayerBloc and MixtapeSession contain the added track
      expect(
        playerBloc.state.queue.map((t) => t.id).toList(),
        equals([
          trackHistory.id,
          trackCurrent.id,
          trackNext1.id,
          trackNext2.id,
          trackGuest.id,
        ]),
      );
      expect(
        mixtapeBloc.state.session!.queue.map((q) => q.trackId).toList(),
        equals([trackNext1.id, trackNext2.id, trackGuest.id]),
      );
      expect(
        mixtapeBloc.state.session!.queue.last.queuedBy.nickname,
        equals('WebGuest'),
      );

      // Web guest reorders Guest Request (index 2) to the very top (index 0)
      ws.add(
        const MixtapeQueueReorderMessage(
          oldIndex: 2,
          newIndex: 0,
          requesterId: 'web_1',
        ).encode(),
      );
      await pumpEventQueue(times: 20);

      // Both MixtapeSession and PlayerBloc reflect Guest Request next up
      expect(
        mixtapeBloc.state.session!.queue.map((q) => q.trackId).toList(),
        equals([trackGuest.id, trackNext1.id, trackNext2.id]),
      );
      expect(
        playerBloc.state.queue.map((t) => t.id).toList(),
        equals([
          trackHistory.id,
          trackCurrent.id,
          trackGuest.id,
          trackNext1.id,
          trackNext2.id,
        ]),
      );

      // Web guest moves Guest Request DOWN by 1 (index 0 -> index 1)
      ws.add(
        const MixtapeQueueReorderMessage(
          oldIndex: 0,
          newIndex: 1,
          requesterId: 'web_1',
        ).encode(),
      );
      await pumpEventQueue(times: 20);

      expect(
        mixtapeBloc.state.session!.queue.map((q) => q.trackId).toList(),
        equals([trackNext1.id, trackGuest.id, trackNext2.id]),
      );
      expect(
        playerBloc.state.queue.map((t) => t.id).toList(),
        equals([
          trackHistory.id,
          trackCurrent.id,
          trackNext1.id,
          trackGuest.id,
          trackNext2.id,
        ]),
      );

      // Host disables queue reordering -> guest reorder is ignored
      mixtapeBloc.add(
        const MixtapePermissionsChanged(
          MixtapePermissions(guestsCanReorderQueue: false),
        ),
      );
      await pumpEventQueue(times: 20);

      ws.add(
        const MixtapeQueueReorderMessage(
          oldIndex: 1,
          newIndex: 0,
          requesterId: 'web_1',
        ).encode(),
      );
      await pumpEventQueue(times: 20);

      expect(
        mixtapeBloc.state.session!.queue.map((q) => q.trackId).toList(),
        equals([trackNext1.id, trackGuest.id, trackNext2.id]),
      );

      await ws.close();
    },
  );

  test(
    'Start new queue clears upcoming host tracks while preserving current playback so web-queued track plays next',
    () async {
      final port = await findFreePort();
      mixtapeBloc.add(
        MixtapeHostRequested(
          nickname: 'DJ Host',
          port: port,
          startNewQueue: true,
        ),
      );
      await pumpEventQueue(times: 20);

      // Current track stays playing; old upcoming tracks are cleared
      expect(playerBloc.state.currentTrack?.id, equals(trackCurrent.id));
      expect(
        playerBloc.state.queue.map((t) => t.id).toList(),
        equals([trackCurrent.id]),
      );
      expect(mixtapeBloc.state.session!.queue, isEmpty);

      // Guest queues a track via WebSocket
      final ws = await WebSocket.connect('ws://127.0.0.1:$port/ws');
      final webGuest = MixtapeParticipant(
        id: 'web_2',
        nickname: 'PartyGuest',
        avatarColor: 0xFFE05A47,
      );
      ws.add(
        MixtapeHandshakeMessage(
          participant: webGuest,
          roomPin: mixtapeBloc.state.session!.roomPin,
        ).encode(),
      );
      await pumpEventQueue(times: 20);

      ws.add(
        MixtapeQueueAddMessage(
          trackId: trackGuest.id,
          title: trackGuest.title,
          artist: trackGuest.artist,
          album: trackGuest.album,
          durationMs: trackGuest.durationMs,
          queuedBy: webGuest,
        ).encode(),
      );
      await pumpEventQueue(times: 20);

      // PlayerBloc queue now has [currentTrack, trackGuest] so trackGuest is immediately next!
      expect(
        playerBloc.state.queue.map((t) => t.id).toList(),
        equals([trackCurrent.id, trackGuest.id]),
      );
      expect(
        mixtapeBloc.state.session!.queue.map((q) => q.trackId).toList(),
        equals([trackGuest.id]),
      );
      expect(
        mixtapeBloc.state.session!.queue.first.queuedBy.nickname,
        equals('PartyGuest'),
      );

      await ws.close();
    },
  );

  test(
    'Local web companion HTML exposes full queue tab and reorder controls gated by guestsCanReorderQueue',
    () async {
      final port = await findFreePort();
      mixtapeBloc.add(
        MixtapeHostRequested(
          nickname: 'DJ Host',
          port: port,
          startNewQueue: false,
        ),
      );
      await pumpEventQueue(times: 20);

      final client = HttpClient();
      final req = await client.getUrl(Uri.parse('http://127.0.0.1:$port/'));
      final res = await req.close();
      final html = await utf8.decodeStream(res);
      client.close(force: true);

      expect(res.statusCode, equals(HttpStatus.ok));
      expect(html, contains('id="tab-queue"'));
      expect(html, contains('id="full-queue-items"'));
      expect(html, contains('guestsCanReorderQueue'));
      expect(html, contains("type: 'queue_reorder'"));
      expect(html, contains('data-action="move-up"'));
      expect(html, contains('data-action="move-down"'));
      expect(html, contains('data-drag-handle'));
      expect(html, contains('escapeHtml'));
    },
  );
}
