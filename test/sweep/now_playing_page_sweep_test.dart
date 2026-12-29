// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/player/domain/entities/sleep_timer.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/pages/now_playing_page.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locale_sweep/locale_sweep.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerRepository extends Mock implements PlayerRepository {}

class MockPlayerBloc extends Mock implements PlayerBloc {}

class MockSettingsBloc extends Mock implements SettingsBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockPlayerRepository playerRepository;
  late MockPlayerBloc activeSleepTimerBloc;
  late MockPlayerBloc standardPlayerBloc;
  late MockSettingsBloc settingsBloc;

  final sampleTrack = Track(
    id: 'track_1',
    title: 'The Fall',
    artist: '3TEETH',
    album: 'Metawar',
    durationMs: 243000,
    format: 'flac',
    source: TrackSource.local,
    createdAt: DateTime(2026, 1, 1),
    path: '/music/the_fall.flac',
  );

  setUpAll(() {
    BouncingMarqueeText.enableAnimation = false;
  });

  tearDownAll(() {
    BouncingMarqueeText.enableAnimation = true;
  });

  setUp(() {
    playerRepository = MockPlayerRepository();
    settingsBloc = MockSettingsBloc();
    when(() => settingsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => settingsBloc.state).thenReturn(const SettingsState());

    activeSleepTimerBloc = MockPlayerBloc();
    when(
      () => activeSleepTimerBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => activeSleepTimerBloc.state).thenReturn(
      PlayerViewState(
        currentTrack: sampleTrack,
        isPlaying: true,
        sleepTimer: const SleepTimerState(
          isActive: true,
          mode: SleepTimerMode.duration,
          remaining: Duration(hours: 2, minutes: 43, seconds: 18),
        ),
      ),
    );

    standardPlayerBloc = MockPlayerBloc();
    when(
      () => standardPlayerBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => standardPlayerBloc.state).thenReturn(
      PlayerViewState(
        currentTrack: sampleTrack,
        isPlaying: true,
        sleepTimer: const SleepTimerState(isActive: false),
      ),
    );
  });

  Widget wrapInOverlay(Widget child) {
    return Overlay(
      initialEntries: [
        OverlayEntry(builder: (context) => Material(child: child)),
      ],
    );
  }

  sweepTest(
    'now_playing_page_active_sleep_timer',
    builder: () => MultiBlocProvider(
      providers: [
        BlocProvider<PlayerBloc>.value(value: activeSleepTimerBloc),
        BlocProvider<SettingsBloc>.value(value: settingsBloc),
      ],
      child: wrapInOverlay(
        NowPlayingPage(
          playerRepository: playerRepository,
          onCollapse: () {},
          autoStartShowcase: false,
        ),
      ),
    ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    locales: ['en', 'de', 'es', 'fr', 'ja', 'ko', 'ru', 'zh'],
    textScales: [1.0, 1.5, 2.0],
    viewports: [ViewportPreset.phone, ViewportPreset.tablet],
    darkMode: true,
    compareScreenshots: false,
    captureScreenshots: false,
    arbDir: 'lib/l10n',
    // Dynamic track title uses BouncingMarqueeText (clipped when marquee
    // animation is disabled in tests).
    ignoreTruncation: [TruncationIgnores.byText(RegExp(r'^The Fall$'))],
  );

  sweepTest(
    'now_playing_page_standard',
    builder: () => MultiBlocProvider(
      providers: [
        BlocProvider<PlayerBloc>.value(value: standardPlayerBloc),
        BlocProvider<SettingsBloc>.value(value: settingsBloc),
      ],
      child: wrapInOverlay(
        NowPlayingPage(
          playerRepository: playerRepository,
          onCollapse: () {},
          autoStartShowcase: false,
        ),
      ),
    ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    locales: ['en', 'de', 'es', 'fr', 'ja', 'ko', 'ru', 'zh'],
    textScales: [1.0, 1.5, 2.0],
    viewports: [ViewportPreset.phone, ViewportPreset.tablet],
    darkMode: true,
    compareScreenshots: false,
    captureScreenshots: false,
    arbDir: 'lib/l10n',
    // Dynamic track title uses BouncingMarqueeText (clipped when marquee
    // animation is disabled in tests).
    ignoreTruncation: [TruncationIgnores.byText(RegExp(r'^The Fall$'))],
  );
}
