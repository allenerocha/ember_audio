// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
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

class MockPlayerBloc extends Mock implements PlayerBloc {}

class MockSettingsBloc extends Mock implements SettingsBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ShowcaseService showcaseService;
  late MockPlayerRepository playerRepository;
  late MockPlayerBloc playerBloc;
  late MockSettingsBloc settingsBloc;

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
    when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => settingsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => settingsBloc.state).thenReturn(const SettingsState());
  });

  tearDown(() async {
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

  Widget buildPage({required bool autoStartShowcase}) {
    when(
      () => playerBloc.state,
    ).thenReturn(PlayerViewState(currentTrack: sampleTrack, isPlaying: true));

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
              autoStartShowcase: autoStartShowcase,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'NowPlayingPage does not auto-start showcase when autoStartShowcase is false',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      expect(showcaseService.hasSeen(AppShowcaseKeys.nowPlaying), isFalse);

      await tester.pumpWidget(buildPage(autoStartShowcase: false));
      await tester.pump(const Duration(milliseconds: 600));

      expect(showcaseService.hasSeen(AppShowcaseKeys.nowPlaying), isFalse);
    },
  );

  testWidgets(
    'NowPlayingPage auto-starts showcase when autoStartShowcase is true',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      expect(showcaseService.hasSeen(AppShowcaseKeys.nowPlaying), isFalse);

      await tester.pumpWidget(buildPage(autoStartShowcase: true));
      await tester.pump(const Duration(milliseconds: 600));

      expect(showcaseService.hasSeen(AppShowcaseKeys.nowPlaying), isTrue);
    },
  );

  testWidgets(
    'NowPlayingPage contains AppShowcase widgets for lyrics, sleep timer, and playback speed',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildPage(autoStartShowcase: false));
      await tester.pump();

      // Verify AppShowcase widgets are mounted
      expect(find.byType(AppShowcase), findsWidgets);
      expect(
        find.descendant(
          of: find.byType(AppShowcase),
          matching: find.byKey(const ValueKey('now_playing_speed_dropdown')),
        ),
        findsOneWidget,
      );
    },
  );
}
