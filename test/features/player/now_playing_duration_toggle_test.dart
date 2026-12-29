// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/pages/now_playing_page.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockPlayerRepository extends Mock implements PlayerRepository {}

class MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

class MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ShowcaseService showcaseService;
  late MockPlayerRepository playerRepository;
  late MockPlayerBloc playerBloc;
  late MockSettingsBloc settingsBloc;
  late StreamController<PlayerViewState> playerStateController;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    showcaseService = ShowcaseService();
    showcaseService.setPreferencesForTesting(prefs);

    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    getIt.registerSingleton<ShowcaseService>(showcaseService);

    playerRepository = MockPlayerRepository();
    playerBloc = MockPlayerBloc();
    settingsBloc = MockSettingsBloc();
    playerStateController = StreamController<PlayerViewState>.broadcast();

    NowPlayingPage.resetDurationToggleForTesting();

    when(() => settingsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => settingsBloc.state).thenReturn(const SettingsState());
  });

  tearDown(() async {
    NowPlayingPage.resetDurationToggleForTesting();
    await playerStateController.close();
    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
  });

  final sampleTrack = Track(
    id: 'track-1',
    title: 'Test Song',
    artist: 'Test Artist',
    album: 'Test Album',
    durationMs: 180000,
    format: 'mp3',
    source: TrackSource.local,
    createdAt: DateTime.now(),
    path: '/path/to/test.mp3',
  );

  Widget buildPage(PlayerViewState initialState) {
    whenListen(
      playerBloc,
      playerStateController.stream,
      initialState: initialState,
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
    );
  }

  testWidgets(
    'tapping duration toggles between total duration and remaining time',
    (tester) async {
      tester.view.physicalSize = const Size(600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final initialState = PlayerViewState(
        currentTrack: sampleTrack,
        isPlaying: false,
        position: const Duration(seconds: 60),
        duration: const Duration(seconds: 180),
      );

      await tester.pumpWidget(buildPage(initialState));
      await tester.pump();

      // Initially shows elapsed position "1:00" and total duration "3:00".
      expect(find.text('1:00'), findsOneWidget);
      expect(find.text('3:00'), findsOneWidget);
      expect(find.text('-2:00'), findsNothing);

      // Tap duration to toggle to remaining time.
      await tester.tap(find.text('3:00'));
      await tester.pump();

      // Now displays remaining time "-2:00" instead of "3:00".
      expect(find.text('1:00'), findsOneWidget);
      expect(find.text('-2:00'), findsOneWidget);
      expect(find.text('3:00'), findsNothing);

      // Update position to 90 seconds while remaining time is active.
      final updatedState = initialState.copyWith(
        position: const Duration(seconds: 90),
      );
      playerStateController.add(updatedState);
      await tester.pumpAndSettle();

      expect(find.text('1:30'), findsOneWidget);
      expect(find.text('-1:30'), findsOneWidget);

      // Tap remaining time to toggle back to total duration.
      await tester.tap(find.text('-1:30'));
      await tester.pump();

      // Displays total duration "3:00" again.
      expect(find.text('1:30'), findsOneWidget);
      expect(find.text('3:00'), findsOneWidget);
      expect(find.text('-1:30'), findsNothing);
    },
  );

  testWidgets(
    'displays remaining time correctly for hour-long track and handles end of track gracefully',
    (tester) async {
      tester.view.physicalSize = const Size(600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final initialState = PlayerViewState(
        currentTrack: sampleTrack,
        isPlaying: false,
        position: const Duration(minutes: 15),
        duration: const Duration(hours: 1, minutes: 5),
      );

      await tester.pumpWidget(buildPage(initialState));
      await tester.pump();

      // Initially shows elapsed "15:00" and total duration "1:05:00".
      expect(find.text('15:00'), findsOneWidget);
      expect(find.text('1:05:00'), findsOneWidget);

      // Tap duration to toggle to remaining time (50 minutes remaining).
      await tester.tap(find.text('1:05:00'));
      await tester.pump();

      expect(find.text('15:00'), findsOneWidget);
      expect(find.text('-50:00'), findsOneWidget);

      // Track reaches end (position equals duration).
      final endState = initialState.copyWith(
        position: const Duration(hours: 1, minutes: 5),
      );
      playerStateController.add(endState);
      await tester.pumpAndSettle();

      expect(find.text('1:05:00'), findsOneWidget);
      expect(find.text('-0:00'), findsOneWidget);
    },
  );
}
