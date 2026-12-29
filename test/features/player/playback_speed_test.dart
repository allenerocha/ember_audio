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
import 'package:ember_audio/features/player/presentation/pages/now_playing_page.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(const PlayerStarted());
  });

  group('PlayerBloc Playback Speed', () {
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
      ).thenAnswer((_) => const Stream.empty());
      when(() => playerRepository.setVisualizerActive(any())).thenReturn(null);
      when(
        () => playerRepository.setSpeed(any()),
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
      await settingsController.close();
      await foregroundController.close();
    });

    test(
      'defaults to 1.0 playback speed and updates when PlayerPlaybackSpeedChanged is dispatched',
      () async {
        final bloc = PlayerBloc(
          playerRepository,
          settingsRepository,
          libraryRepository,
          lyricsRepository,
          playlistRepository,
          playbackPowerMode,
        );

        expect(bloc.state.playbackSpeed, equals(1.0));

        bloc.add(const PlayerPlaybackSpeedChanged(1.5));
        await pumpEventQueue();

        expect(bloc.state.playbackSpeed, equals(1.5));
        verify(() => playerRepository.setSpeed(1.5)).called(1);

        await bloc.close();
      },
    );

    test('retains selected playback speed when a new track starts', () async {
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

      // Change speed to 1.25
      bloc.add(const PlayerPlaybackSpeedChanged(1.25));
      await pumpEventQueue();
      expect(bloc.state.playbackSpeed, equals(1.25));

      // Simulate a new track starting on currentTrackStream
      final track1 = Track(
        id: 'track-1',
        title: 'Song 1',
        artist: 'Artist 1',
        album: 'Album 1',
        durationMs: 120000,
        format: 'mp3',
        source: TrackSource.local,
        createdAt: DateTime.now(),
        path: '/track1.mp3',
      );
      currentTrackController.add(track1);
      playingController.add(true);
      settingsController.add(PlayerSettingsEntity.defaults);
      await pumpEventQueue();

      // Verify speed is still 1.25
      expect(bloc.state.playbackSpeed, equals(1.25));

      // Simulate next track
      final track2 = Track(
        id: 'track-2',
        title: 'Song 2',
        artist: 'Artist 2',
        album: 'Album 2',
        durationMs: 140000,
        format: 'mp3',
        source: TrackSource.local,
        createdAt: DateTime.now(),
        path: '/track2.mp3',
      );
      currentTrackController.add(track2);
      await pumpEventQueue();

      // Speed must remain remembered
      expect(bloc.state.playbackSpeed, equals(1.25));

      await bloc.close();
    });
  });

  group('NowPlayingPage Layout & Speed Control Widget', () {
    late MockPlayerRepository playerRepository;
    late MockPlayerBloc playerBloc;
    late MockSettingsBloc settingsBloc;

    final testTrack = Track(
      id: 'track-test',
      title: 'Test Song',
      artist: 'Test Artist',
      album: 'Test Album',
      durationMs: 200000,
      format: 'mp3',
      source: TrackSource.local,
      createdAt: DateTime.now(),
      path: '/test.mp3',
    );

    setUp(() {
      playerRepository = MockPlayerRepository();
      playerBloc = MockPlayerBloc();
      settingsBloc = MockSettingsBloc();
      when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => settingsBloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => settingsBloc.state).thenReturn(const SettingsState());
    });

    Widget buildNowPlaying({
      required double speed,
      double width = 400,
      double height = 800,
    }) {
      when(() => playerBloc.state).thenReturn(
        PlayerViewState(
          currentTrack: testTrack,
          isPlaying: true,
          playbackSpeed: speed,
        ),
      );

      return MultiBlocProvider(
        providers: [
          BlocProvider<PlayerBloc>.value(value: playerBloc),
          BlocProvider<SettingsBloc>.value(value: settingsBloc),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SizedBox(
              width: width,
              height: height,
              child: NowPlayingPage(
                playerRepository: playerRepository,
                onCollapse: () {},
                autoStartShowcase: false,
              ),
            ),
          ),
        ),
      );
    }

    testWidgets(
      'renders speed dropdown on left, queue button in middle, and lyrics on right',
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(buildNowPlaying(speed: 1.0));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final speedFinder = find.byKey(
          const ValueKey('now_playing_speed_dropdown'),
        );
        final queueFinder = find.widgetWithText(TextButton, 'Queue');
        final lyricsFinder = find.byTooltip('Lyrics');

        expect(speedFinder, findsOneWidget);
        expect(queueFinder, findsOneWidget);
        expect(lyricsFinder, findsOneWidget);

        final speedPos = tester.getCenter(speedFinder);
        final queuePos = tester.getCenter(queueFinder);
        final lyricsPos = tester.getCenter(lyricsFinder);

        // Verify horizontal ordering: speed is left of queue, queue is left of lyrics
        expect(speedPos.dx, lessThan(queuePos.dx));
        expect(queuePos.dx, lessThan(lyricsPos.dx));

        // Verify queue button is approximately in the center of the 400px screen
        expect(queuePos.dx, closeTo(200.0, 30.0));
      },
    );

    testWidgets(
      'speed dropdown contains options: 0.25, 0.50, 1.0, 1.25, 1.50, 2.0 and selecting dispatches event',
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(buildNowPlaying(speed: 1.0));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final speedDropdown = find.byKey(
          const ValueKey('now_playing_speed_dropdown'),
        );
        expect(speedDropdown, findsOneWidget);

        // Open dropdown
        await tester.tap(speedDropdown);
        await tester.pumpAndSettle();

        // Verify all options exist
        expect(
          find.byKey(const ValueKey('now_playing_speed_0.25')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('now_playing_speed_0.50')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('now_playing_speed_1.0')),
          findsWidgets,
        ); // one in menu, one on trigger
        expect(
          find.byKey(const ValueKey('now_playing_speed_1.25')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('now_playing_speed_1.50')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('now_playing_speed_2.0')),
          findsOneWidget,
        );

        // Tap 1.50
        await tester.tap(
          find.byKey(const ValueKey('now_playing_speed_1.50')).last,
        );
        await tester.pumpAndSettle();

        verify(
          () => playerBloc.add(const PlayerPlaybackSpeedChanged(1.50)),
        ).called(1);
      },
    );

    testWidgets(
      'tapping 2.0 updates the selected value shown on the dropdown widget',
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final stateController = StreamController<PlayerViewState>.broadcast();
        var currentState = PlayerViewState(
          currentTrack: testTrack,
          isPlaying: true,
          playbackSpeed: 1.0,
        );
        when(() => playerBloc.state).thenAnswer((_) => currentState);
        when(() => playerBloc.stream).thenAnswer((_) => stateController.stream);

        when(() => playerBloc.add(any())).thenAnswer((invocation) {
          final event = invocation.positionalArguments.first;
          if (event is PlayerPlaybackSpeedChanged) {
            currentState = currentState.copyWith(playbackSpeed: event.speed);
            when(() => playerBloc.state).thenAnswer((_) => currentState);
            stateController.add(currentState);
          }
        });

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<PlayerBloc>.value(value: playerBloc),
              BlocProvider<SettingsBloc>.value(value: settingsBloc),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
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
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final dropdownFinder = find.byKey(
          const ValueKey('now_playing_speed_dropdown'),
        );
        DropdownButton<double> dropdown = tester.widget(dropdownFinder);
        expect(dropdown.value, equals(1.0));

        // Open dropdown
        await tester.tap(dropdownFinder);
        await tester.pumpAndSettle();

        // Tap 2.0 option
        await tester.tap(
          find.byKey(const ValueKey('now_playing_speed_2.0')).last,
        );
        await tester.pumpAndSettle();

        // Verify the dropdown widget on screen now has value 2.0!
        dropdown = tester.widget(dropdownFinder);
        expect(dropdown.value, equals(2.0));

        await stateController.close();
      },
    );
  });
}
