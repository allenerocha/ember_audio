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
import 'package:ember_audio/features/mixtape/data/services/mixtape_visibility_service.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_message.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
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
import 'package:shared_preferences/shared_preferences.dart';

class _MockPlayerRepository extends Mock implements PlayerRepository {}

class _MockSettingsRepository extends Mock implements SettingsRepository {}

class _MockLibraryRepository extends Mock implements LibraryRepository {}

class _MockLyricsRepository extends Mock implements LyricsRepository {}

class _MockPlaylistRepository extends Mock implements PlaylistRepository {}

class _MockPlaybackPowerMode extends Mock implements PlaybackPowerMode {}

class _MockDiscoveryService extends Mock implements MixtapeDiscoveryService {}

class _MockSubscriptionRepository extends Mock
    implements SubscriptionRepository {}

class _PassthroughHttpOverrides extends HttpOverrides {}

Track _makeTrack({
  required String id,
  required String title,
  required String artist,
  required String album,
  String? albumArtist,
  List<String> artistNames = const [],
}) {
  return Track(
    id: id,
    title: title,
    artist: artist,
    album: album,
    albumArtist: albumArtist,
    artistNames: artistNames,
    durationMs: 200000,
    format: 'flac',
    source: TrackSource.local,
    path: '/music/$id.flac',
    createdAt: DateTime(2026),
  );
}

TrackOverview _makeOverview(Track track) {
  return TrackOverview(
    id: track.id,
    title: track.title,
    artist: track.artist,
    album: track.album,
    albumArtist: track.albumArtist,
    artistNames: track.artistNames,
    durationMs: track.durationMs,
    format: track.format,
    source: track.source,
    path: track.path,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(
      _makeTrack(id: 'fb', title: 'Fallback', artist: 'Artist', album: 'Album'),
    );
  });

  group('MixtapeVisibilityService', () {
    late MixtapeVisibilityService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      service = MixtapeVisibilityService.forTesting()
        ..setPreferencesForTesting(prefs);
    });

    test(
      'hides and unhides individual tracks and persists across reloads',
      () async {
        final t1 = _makeTrack(
          id: 't1',
          title: 'Secret Song',
          artist: 'Artist A',
          album: 'Album 1',
        );
        final t2 = _makeTrack(
          id: 't2',
          title: 'Public Song',
          artist: 'Artist A',
          album: 'Album 1',
        );

        expect(service.isTrackHidden('t1'), isFalse);
        final hidden = await service.toggleTrackHidden('t1');
        expect(hidden, isTrue);
        expect(service.isTrackOverviewHidden(_makeOverview(t1)), isTrue);
        expect(service.isTrackEntityHidden(t1), isTrue);
        expect(service.isTrackOverviewHidden(_makeOverview(t2)), isFalse);

        // Reload from SharedPreferences into a fresh instance
        final prefs = await SharedPreferences.getInstance();
        final reloaded = MixtapeVisibilityService.forTesting()
          ..setPreferencesForTesting(prefs);
        expect(reloaded.isTrackHidden('t1'), isTrue);
        expect(reloaded.isTrackOverviewHidden(_makeOverview(t1)), isTrue);

        // Unhide
        final stillHidden = await reloaded.toggleTrackHidden('t1');
        expect(stillHidden, isFalse);
        expect(reloaded.isTrackOverviewHidden(_makeOverview(t1)), isFalse);
      },
    );

    test(
      'hides and unhides albums case-insensitively without hiding other albums by same artist',
      () async {
        final album1Track = _makeTrack(
          id: 't_a1',
          title: 'Song 1',
          artist: 'Tool',
          album: 'Lateralus',
        );
        final album2Track = _makeTrack(
          id: 't_a2',
          title: 'Song 2',
          artist: 'Tool',
          album: '10,000 Days',
        );
        final compilationTrack = _makeTrack(
          id: 't_comp',
          title: 'Guest Vocal',
          artist: 'Featured Singer',
          album: 'Lateralus',
          albumArtist: 'Tool',
        );

        final hidden = await service.toggleAlbumHidden(
          artist: 'tool',
          album: 'LATERALUS',
        );
        expect(hidden, isTrue);
        expect(
          service.isTrackOverviewHidden(_makeOverview(album1Track)),
          isTrue,
        );
        expect(
          service.isTrackOverviewHidden(_makeOverview(compilationTrack)),
          isTrue,
        );
        expect(
          service.isTrackOverviewHidden(_makeOverview(album2Track)),
          isFalse,
        );

        final unhidden = await service.toggleAlbumHidden(
          artist: 'Tool',
          album: 'Lateralus',
        );
        expect(unhidden, isFalse);
        expect(
          service.isTrackOverviewHidden(_makeOverview(album1Track)),
          isFalse,
        );
      },
    );

    test(
      'hides and unhides artists across artist, albumArtist, and artistNames',
      () async {
        final mainTrack = _makeTrack(
          id: 't_art1',
          title: 'Main',
          artist: 'Deftones',
          album: 'White Pony',
        );
        final collabTrack = _makeTrack(
          id: 't_art2',
          title: 'Collab',
          artist: 'Other Band',
          album: 'Split EP',
          artistNames: const ['Other Band', 'Deftones'],
        );
        final unrelatedTrack = _makeTrack(
          id: 't_art3',
          title: 'Other',
          artist: 'Gojira',
          album: 'Magma',
        );

        await service.toggleArtistHidden('deftones');
        expect(service.isTrackOverviewHidden(_makeOverview(mainTrack)), isTrue);
        expect(
          service.isTrackOverviewHidden(_makeOverview(collabTrack)),
          isTrue,
        );
        expect(
          service.isTrackOverviewHidden(_makeOverview(unrelatedTrack)),
          isFalse,
        );

        await service.toggleArtistHidden('Deftones');
        expect(
          service.isTrackOverviewHidden(_makeOverview(mainTrack)),
          isFalse,
        );
        expect(
          service.isTrackOverviewHidden(_makeOverview(collabTrack)),
          isFalse,
        );
      },
    );
  });

  group('Mixtape guest search & queue enforcement with hidden items', () {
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

    late PlayerBloc playerBloc;
    late MixtapeBloc mixtapeBloc;
    late int port;
    late String roomPin;

    final visibleTrack = _makeTrack(
      id: 't_visible',
      title: 'Visible Anthem',
      artist: 'Open Artist',
      album: 'Open Album',
    );
    final hiddenTrack = _makeTrack(
      id: 't_hidden_track',
      title: 'Private Demo',
      artist: 'Open Artist',
      album: 'Open Album',
    );
    final hiddenAlbumTrack = _makeTrack(
      id: 't_hidden_album',
      title: 'Album Track',
      artist: 'Open Artist',
      album: 'Secret Album',
    );
    final hiddenArtistTrack = _makeTrack(
      id: 't_hidden_artist',
      title: 'Artist Track',
      artist: 'Secret Artist',
      album: 'Normal Album',
    );

    Future<int> findFreePort() async {
      final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final p = socket.port;
      await socket.close();
      return p;
    }

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      MixtapeVisibilityService.shared.setPreferencesForTesting(prefs);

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
      when(() => playerRepository.currentTrack).thenReturn(visibleTrack);
      when(() => playerRepository.isPlaying).thenReturn(true);
      when(() => playerRepository.queue).thenReturn([visibleTrack]);
      when(
        () => playerRepository.appendToQueue(any()),
      ).thenAnswer((_) async => const Success(null));

      when(
        () => settingsRepository.watchSettings(),
      ).thenAnswer((_) => settingsController.stream);
      when(
        () => settingsRepository.getSettings(),
      ).thenAnswer((_) async => const Success(PlayerSettingsEntity.defaults));
      when(
        () => playbackPowerMode.foregroundStream,
      ).thenAnswer((_) => foregroundController.stream);
      when(() => playbackPowerMode.isForeground).thenReturn(true);
      when(
        () => lyricsRepository.getLyricsForTrack(any()),
      ).thenAnswer((_) async => const Success(null));
      when(
        () => libraryRepository.markTrackPlayed(any()),
      ).thenAnswer((_) async => const Success(null));

      final allTracks = [
        visibleTrack,
        hiddenTrack,
        hiddenAlbumTrack,
        hiddenArtistTrack,
      ];
      for (final t in allTracks) {
        when(
          () => libraryRepository.getTrackById(t.id),
        ).thenAnswer((_) async => Success(t));
      }
      when(() => libraryRepository.searchLibrary(any())).thenAnswer(
        (_) async =>
            LibrarySearchResults(tracks: allTracks.map(_makeOverview).toList()),
      );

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
      currentTrackController.add(visibleTrack);
      playingController.add(true);
      queueController.add([visibleTrack]);
      await pumpEventQueue();

      mixtapeBloc = MixtapeBloc(
        mixtapeRepository,
        playerBloc,
        libraryRepository,
      );
      mixtapeBloc.add(const MixtapeStarted());
      await pumpEventQueue();

      port = await findFreePort();
      mixtapeBloc.add(MixtapeHostRequested(nickname: 'Host', port: port));
      await pumpEventQueue(times: 20);
      roomPin = mixtapeBloc.state.session!.roomPin;
    });

    tearDown(() async {
      await MixtapeVisibilityService.shared.resetForTesting();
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
      'filters hidden track, album, and artist from guest search and rejects direct guest queue_add',
      () async {
        await MixtapeVisibilityService.shared.toggleTrackHidden(hiddenTrack.id);
        await MixtapeVisibilityService.shared.toggleAlbumHidden(
          artist: 'Open Artist',
          album: 'Secret Album',
        );
        await MixtapeVisibilityService.shared.toggleArtistHidden(
          'Secret Artist',
        );

        await HttpOverrides.runWithHttpOverrides(() async {
          final client = HttpClient();
          final req = await client.getUrl(
            Uri.parse('http://127.0.0.1:$port/api/v1/tracks?q=all'),
          );
          req.headers.set('X-Mixtape-Pin', roomPin);
          final res = await req.close();
          final body = await utf8.decodeStream(res);
          expect(res.statusCode, equals(HttpStatus.ok));

          final tracks = (jsonDecode(body) as List<dynamic>)
              .cast<Map<String, dynamic>>();
          expect(tracks.map((t) => t['id']).toList(), equals(['t_visible']));

          // Unhide artist -> artist track immediately reappears
          await MixtapeVisibilityService.shared.toggleArtistHidden(
            'Secret Artist',
          );
          final req2 = await client.getUrl(
            Uri.parse('http://127.0.0.1:$port/api/v1/tracks?q=all'),
          );
          req2.headers.set('X-Mixtape-Pin', roomPin);
          final res2 = await req2.close();
          final tracks2 = (jsonDecode(await utf8.decodeStream(res2)) as List)
              .cast<Map<String, dynamic>>();
          expect(
            tracks2.map((t) => t['id']).toList(),
            containsAll(['t_visible', 't_hidden_artist']),
          );
          expect(
            tracks2.map((t) => t['id']).toList(),
            isNot(contains('t_hidden_track')),
          );
          expect(
            tracks2.map((t) => t['id']).toList(),
            isNot(contains('t_hidden_album')),
          );
          client.close(force: true);
        }, _PassthroughHttpOverrides());

        // Direct WebSocket queue_add for hidden track or hidden album must be rejected
        final ws = await WebSocket.connect('ws://127.0.0.1:$port/ws');
        final guest = MixtapeParticipant(
          id: 'guest_vis',
          nickname: 'Guest',
          avatarColor: 0xFFE05A47,
        );
        ws.add(
          MixtapeHandshakeMessage(
            participant: guest,
            roomPin: roomPin,
          ).encode(),
        );
        await pumpEventQueue(times: 10);

        ws.add(
          MixtapeQueueAddMessage(
            trackId: hiddenTrack.id,
            title: hiddenTrack.title,
            artist: hiddenTrack.artist,
            album: hiddenTrack.album,
            durationMs: hiddenTrack.durationMs,
            queuedBy: guest,
          ).encode(),
        );
        ws.add(
          MixtapeQueueAddMessage(
            trackId: hiddenAlbumTrack.id,
            title: hiddenAlbumTrack.title,
            artist: hiddenAlbumTrack.artist,
            album: hiddenAlbumTrack.album,
            durationMs: hiddenAlbumTrack.durationMs,
            queuedBy: guest,
          ).encode(),
        );
        await pumpEventQueue(times: 15);

        verifyNever(() => playerRepository.appendToQueue(any()));
        await ws.close();
      },
    );
  });
}
