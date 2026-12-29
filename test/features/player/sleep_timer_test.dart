// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/playback_power_mode.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/lyrics_repository.dart';
import 'package:ember_audio/features/player/domain/entities/sleep_timer.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/pages/now_playing_page.dart';
import 'package:ember_audio/features/player/presentation/widgets/sleep_timer_bottom_sheet.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerRepository extends Mock implements PlayerRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockLyricsRepository extends Mock implements LyricsRepository {}

class MockPlaylistRepository extends Mock implements PlaylistRepository {}

class MockPlaybackPowerMode extends Mock implements PlaybackPowerMode {}

class MockPlayerBloc extends Mock implements PlayerBloc {}

class MockSettingsBloc extends Mock implements SettingsBloc {}

class MockPlaylistBloc extends Mock implements PlaylistBloc {}

class MockRemoteBloc extends Mock implements RemoteBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(const PlayerStarted());
    registerFallbackValue(
      const PlayerSleepTimerStarted(duration: Duration(minutes: 15)),
    );
    registerFallbackValue(const Duration(minutes: 15));
  });

  group('SleepTimerState Entity', () {
    test('formats remaining duration accurately for minutes and seconds', () {
      const state = SleepTimerState(
        isActive: true,
        mode: SleepTimerMode.duration,
        remaining: Duration(minutes: 14, seconds: 25),
      );
      expect(state.formattedRemaining, '14:25');
    });

    test('formats remaining duration accurately when hours are present', () {
      const state = SleepTimerState(
        isActive: true,
        mode: SleepTimerMode.duration,
        remaining: Duration(hours: 1, minutes: 5, seconds: 3),
      );
      expect(state.formattedRemaining, '1:05:03');
    });

    test('formats remaining as "End of Track" when mode is endOfTrack', () {
      const state = SleepTimerState(
        isActive: true,
        mode: SleepTimerMode.endOfTrack,
      );
      expect(state.formattedRemaining, 'End of Track');
    });

    test('returns empty formattedRemaining when inactive', () {
      const state = SleepTimerState();
      expect(state.formattedRemaining, '');
    });
  });

  group('PlayerBloc Sleep Timer Events', () {
    late MockPlayerRepository playerRepository;
    late MockSettingsRepository settingsRepository;
    late MockLibraryRepository libraryRepository;
    late MockLyricsRepository lyricsRepository;
    late MockPlaylistRepository playlistRepository;
    late MockPlaybackPowerMode playbackPowerMode;
    late StreamController<Track?> currentTrackController;
    late StreamController<bool> playingController;
    late StreamController<Duration> positionController;
    late StreamController<Duration> durationController;
    late StreamController<List<Track>> queueController;
    late StreamController<List<double>> amplitudeController;
    late StreamController<String> errorController;
    late StreamController<SleepTimerState> sleepTimerController;
    late StreamController<PlayerSettingsEntity> settingsController;
    late StreamController<bool> foregroundController;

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
      durationController = StreamController<Duration>.broadcast();
      queueController = StreamController<List<Track>>.broadcast();
      amplitudeController = StreamController<List<double>>.broadcast();
      errorController = StreamController<String>.broadcast();
      sleepTimerController = StreamController<SleepTimerState>.broadcast();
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
      ).thenAnswer((_) => errorController.stream);
      when(
        () => playerRepository.sleepTimerStream,
      ).thenAnswer((_) => sleepTimerController.stream);
      when(() => playerRepository.setVisualizerActive(any())).thenReturn(null);
      when(
        () => playerRepository.setSleepTimer(
          any(),
          fadeOut: any(named: 'fadeOut'),
        ),
      ).thenAnswer((_) async => const Success(null));
      when(
        () => playerRepository.setSleepTimerEndOfTrack(
          fadeOut: any(named: 'fadeOut'),
        ),
      ).thenAnswer((_) async => const Success(null));
      when(
        () => playerRepository.cancelSleepTimer(),
      ).thenAnswer((_) async => const Success(null));
      when(
        () => playerRepository.extendSleepTimer(any()),
      ).thenAnswer((_) async => const Success(null));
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
    });

    tearDown(() async {
      await currentTrackController.close();
      await playingController.close();
      await positionController.close();
      await durationController.close();
      await queueController.close();
      await amplitudeController.close();
      await errorController.close();
      await sleepTimerController.close();
      await settingsController.close();
      await foregroundController.close();
    });

    test(
      'PlayerBloc updates state when sleepTimerStream emits new timer state',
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
        await Future<void>.delayed(const Duration(milliseconds: 50));

        const timerUpdate = SleepTimerState(
          isActive: true,
          mode: SleepTimerMode.duration,
          remaining: Duration(minutes: 30),
        );
        sleepTimerController.add(timerUpdate);
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(bloc.state.sleepTimer.isActive, isTrue);
        expect(bloc.state.sleepTimer.mode, SleepTimerMode.duration);
        expect(bloc.state.sleepTimer.remaining, const Duration(minutes: 30));

        await bloc.close();
      },
    );

    test('PlayerBloc dispatches setSleepTimer to playerRepository', () async {
      final bloc = PlayerBloc(
        playerRepository,
        settingsRepository,
        libraryRepository,
        lyricsRepository,
        playlistRepository,
        playbackPowerMode,
      );

      bloc.add(
        const PlayerSleepTimerStarted(
          duration: Duration(minutes: 45),
          fadeOut: true,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      verify(
        () => playerRepository.setSleepTimer(
          const Duration(minutes: 45),
          fadeOut: true,
        ),
      ).called(1);

      await bloc.close();
    });

    test(
      'PlayerBloc dispatches setSleepTimerEndOfTrack to playerRepository',
      () async {
        final bloc = PlayerBloc(
          playerRepository,
          settingsRepository,
          libraryRepository,
          lyricsRepository,
          playlistRepository,
          playbackPowerMode,
        );

        bloc.add(const PlayerSleepTimerEndOfTrackStarted(fadeOut: false));
        await Future<void>.delayed(const Duration(milliseconds: 50));

        verify(
          () => playerRepository.setSleepTimerEndOfTrack(fadeOut: false),
        ).called(1);

        await bloc.close();
      },
    );

    test(
      'PlayerBloc dispatches cancelSleepTimer to playerRepository',
      () async {
        final bloc = PlayerBloc(
          playerRepository,
          settingsRepository,
          libraryRepository,
          lyricsRepository,
          playlistRepository,
          playbackPowerMode,
        );

        bloc.add(const PlayerSleepTimerCancelled());
        await Future<void>.delayed(const Duration(milliseconds: 50));

        verify(() => playerRepository.cancelSleepTimer()).called(1);

        await bloc.close();
      },
    );

    test(
      'PlayerBloc dispatches extendSleepTimer to playerRepository',
      () async {
        final bloc = PlayerBloc(
          playerRepository,
          settingsRepository,
          libraryRepository,
          lyricsRepository,
          playlistRepository,
          playbackPowerMode,
        );

        bloc.add(const PlayerSleepTimerExtended(Duration(minutes: 5)));
        await Future<void>.delayed(const Duration(milliseconds: 50));

        verify(
          () => playerRepository.extendSleepTimer(const Duration(minutes: 5)),
        ).called(1);

        await bloc.close();
      },
    );
  });

  group('SleepTimerBottomSheet UI', () {
    late MockPlayerBloc playerBloc;

    setUp(() {
      playerBloc = MockPlayerBloc();
      when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => playerBloc.state).thenReturn(
        const PlayerViewState(sleepTimer: SleepTimerState(isActive: false)),
      );
    });

    testWidgets(
      'renders all standard duration presets and end of track option',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: BlocProvider<PlayerBloc>.value(
                value: playerBloc,
                child: const SleepTimerBottomSheet(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Sleep Timer'), findsOneWidget);
        expect(find.text('15 minutes'), findsOneWidget);
        expect(find.text('30 minutes'), findsOneWidget);
        expect(find.text('45 minutes'), findsOneWidget);
        expect(find.text('60 minutes'), findsOneWidget);
        expect(find.text('End of current track'), findsOneWidget);
        expect(find.text('Fade out audio'), findsOneWidget);
      },
    );

    testWidgets(
      'shows active timer info, extend buttons, and turn off button when active',
      (tester) async {
        when(() => playerBloc.state).thenReturn(
          const PlayerViewState(
            sleepTimer: SleepTimerState(
              isActive: true,
              mode: SleepTimerMode.duration,
              remaining: Duration(minutes: 24, seconds: 15),
            ),
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: BlocProvider<PlayerBloc>.value(
                value: playerBloc,
                child: const SleepTimerBottomSheet(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Sleep Timer: 24:15'), findsOneWidget);
        expect(find.text('+5 min'), findsOneWidget);
        expect(find.text('+15 min'), findsOneWidget);
        expect(find.text('Turn Off Timer'), findsOneWidget);
        expect(find.byType(Wrap), findsWidgets);

        await tester.tap(find.text('+5 min'));
        await tester.pump();
        verify(
          () => playerBloc.add(
            const PlayerSleepTimerExtended(Duration(minutes: 5)),
          ),
        ).called(1);

        await tester.tap(find.text('Turn Off Timer'));
        await tester.pump();
        verify(
          () => playerBloc.add(const PlayerSleepTimerCancelled()),
        ).called(1);
      },
    );
  });

  group('NowPlayingPage Sleep Timer Integration', () {
    late MockPlayerBloc playerBloc;
    late MockSettingsBloc settingsBloc;
    late MockPlaylistBloc playlistBloc;
    late MockRemoteBloc remoteBloc;
    late MockPlayerRepository playerRepository;

    setUp(() {
      playerBloc = MockPlayerBloc();
      settingsBloc = MockSettingsBloc();
      playlistBloc = MockPlaylistBloc();
      remoteBloc = MockRemoteBloc();
      playerRepository = MockPlayerRepository();

      when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => settingsBloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => settingsBloc.state).thenReturn(const SettingsState());
      when(() => playlistBloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => playlistBloc.state).thenReturn(const PlaylistState());
      when(() => remoteBloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => remoteBloc.state).thenReturn(const RemoteState());
    });

    testWidgets(
      'displays active countdown chip in NowPlayingPage top bar when timer is active',
      (tester) async {
        final track = Track(
          id: 't1',
          path: '/song.mp3',
          title: 'Sleep Track',
          artist: 'Ambient Artist',
          album: 'Nighttime',
          durationMs: 300000,
          format: 'mp3',
          source: TrackSource.local,
          createdAt: DateTime.utc(2026, 1, 1),
        );

        when(() => playerBloc.state).thenReturn(
          PlayerViewState(
            currentTrack: track,
            isPlaying: true,
            sleepTimer: const SleepTimerState(
              isActive: true,
              mode: SleepTimerMode.duration,
              remaining: Duration(minutes: 18, seconds: 40),
            ),
          ),
        );

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<PlayerBloc>.value(value: playerBloc),
              BlocProvider<SettingsBloc>.value(value: settingsBloc),
              BlocProvider<PlaylistBloc>.value(value: playlistBloc),
              BlocProvider<RemoteBloc>.value(value: remoteBloc),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: MediaQuery(
                data: const MediaQueryData(size: Size(400, 800)),
                child: Scaffold(
                  body: SizedBox(
                    width: 400,
                    height: 800,
                    child: NowPlayingPage(
                      playerRepository: playerRepository,
                      onCollapse: () {},
                      autoStartShowcase: false,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final chipFinder = find.byKey(
          const Key('now_playing_sleep_timer_chip'),
        );
        expect(chipFinder, findsOneWidget);
        expect(find.text('18:40'), findsOneWidget);
      },
    );

    testWidgets(
      'displays active countdown chip in NowPlayingPage top bar in landscape mode',
      (tester) async {
        final track = Track(
          id: 't1',
          path: '/song.mp3',
          title: 'Sleep Track',
          artist: 'Ambient Artist',
          album: 'Nighttime',
          durationMs: 300000,
          format: 'mp3',
          source: TrackSource.local,
          createdAt: DateTime.utc(2026, 1, 1),
        );

        when(() => playerBloc.state).thenReturn(
          PlayerViewState(
            currentTrack: track,
            isPlaying: true,
            sleepTimer: const SleepTimerState(
              isActive: true,
              mode: SleepTimerMode.duration,
              remaining: Duration(minutes: 18, seconds: 40),
            ),
          ),
        );

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<PlayerBloc>.value(value: playerBloc),
              BlocProvider<SettingsBloc>.value(value: settingsBloc),
              BlocProvider<PlaylistBloc>.value(value: playlistBloc),
              BlocProvider<RemoteBloc>.value(value: remoteBloc),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: MediaQuery(
                data: const MediaQueryData(size: Size(800, 400)),
                child: Scaffold(
                  body: SizedBox(
                    width: 800,
                    height: 400,
                    child: NowPlayingPage(
                      playerRepository: playerRepository,
                      onCollapse: () {},
                      autoStartShowcase: false,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final chipFinder = find.byKey(
          const Key('now_playing_sleep_timer_chip_landscape'),
        );
        expect(chipFinder, findsOneWidget);
        expect(find.text('18:40'), findsOneWidget);
      },
    );

    testWidgets('updates active countdown chip in real time as timer ticks', (
      tester,
    ) async {
      final stateController = StreamController<PlayerViewState>.broadcast();
      addTearDown(stateController.close);

      final track = Track(
        id: 't1',
        path: '/song.mp3',
        title: 'Sleep Track',
        artist: 'Ambient Artist',
        album: 'Nighttime',
        durationMs: 300000,
        format: 'mp3',
        source: TrackSource.local,
        createdAt: DateTime.utc(2026, 1, 1),
      );

      final initial = PlayerViewState(
        currentTrack: track,
        isPlaying: true,
        sleepTimer: const SleepTimerState(
          isActive: true,
          mode: SleepTimerMode.duration,
          remaining: Duration(minutes: 18, seconds: 40),
        ),
      );

      when(() => playerBloc.state).thenReturn(initial);
      when(() => playerBloc.stream).thenAnswer((_) => stateController.stream);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<PlayerBloc>.value(value: playerBloc),
            BlocProvider<SettingsBloc>.value(value: settingsBloc),
            BlocProvider<PlaylistBloc>.value(value: playlistBloc),
            BlocProvider<RemoteBloc>.value(value: remoteBloc),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MediaQuery(
              data: const MediaQueryData(size: Size(400, 800)),
              child: Scaffold(
                body: SizedBox(
                  width: 400,
                  height: 800,
                  child: NowPlayingPage(
                    playerRepository: playerRepository,
                    onCollapse: () {},
                    autoStartShowcase: false,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('18:40'), findsOneWidget);

      // Simulate a 1-second countdown tick emitted by playerBloc
      final ticked = initial.copyWith(
        sleepTimer: const SleepTimerState(
          isActive: true,
          mode: SleepTimerMode.duration,
          remaining: Duration(minutes: 18, seconds: 39),
        ),
      );
      when(() => playerBloc.state).thenReturn(ticked);
      stateController.add(ticked);
      await tester.pump();

      expect(find.text('18:39'), findsOneWidget);
    });
  });
}
