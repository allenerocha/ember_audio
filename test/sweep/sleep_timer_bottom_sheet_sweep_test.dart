// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/player/domain/entities/sleep_timer.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/widgets/sleep_timer_bottom_sheet.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locale_sweep/locale_sweep.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerBloc extends Mock implements PlayerBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockPlayerBloc inactivePlayerBloc;
  late MockPlayerBloc activePlayerBloc;

  setUp(() {
    inactivePlayerBloc = MockPlayerBloc();
    when(
      () => inactivePlayerBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => inactivePlayerBloc.state).thenReturn(
      const PlayerViewState(sleepTimer: SleepTimerState(isActive: false)),
    );

    activePlayerBloc = MockPlayerBloc();
    when(() => activePlayerBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => activePlayerBloc.state).thenReturn(
      const PlayerViewState(
        sleepTimer: SleepTimerState(
          isActive: true,
          mode: SleepTimerMode.duration,
          remaining: Duration(hours: 2, minutes: 43, seconds: 18),
        ),
      ),
    );
  });

  Widget wrapInOverlay(Widget child) {
    return Overlay(
      initialEntries: [
        OverlayEntry(
          builder: (context) =>
              Material(child: SingleChildScrollView(child: child)),
        ),
      ],
    );
  }

  sweepTest(
    'sleep_timer_bottom_sheet_inactive',
    builder: () => BlocProvider<PlayerBloc>.value(
      value: inactivePlayerBloc,
      child: wrapInOverlay(const SleepTimerBottomSheet()),
    ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    locales: ['en', 'de', 'es', 'fr', 'ja', 'ko', 'ru', 'zh'],
    textScales: [1.0, 1.5, 2.0],
    viewports: [ViewportPreset.phone, ViewportPreset.tablet],
    darkMode: true,
    compareScreenshots: false,
    captureScreenshots: false,
    arbDir: 'lib/l10n',
  );

  sweepTest(
    'sleep_timer_bottom_sheet_active',
    builder: () => BlocProvider<PlayerBloc>.value(
      value: activePlayerBloc,
      child: wrapInOverlay(const SleepTimerBottomSheet()),
    ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    locales: ['en', 'de', 'es', 'fr', 'ja', 'ko', 'ru', 'zh'],
    textScales: [1.0, 1.5, 2.0],
    viewports: [ViewportPreset.phone, ViewportPreset.tablet],
    darkMode: true,
    compareScreenshots: false,
    captureScreenshots: false,
    arbDir: 'lib/l10n',
  );
}
