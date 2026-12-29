// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/equalizer_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locale_sweep/locale_sweep.dart';
import 'package:mocktail/mocktail.dart';

class MockSettingsBloc extends Mock implements SettingsBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockSettingsBloc enabledSettingsBloc;
  late MockSettingsBloc disabledSettingsBloc;

  setUp(() {
    enabledSettingsBloc = MockSettingsBloc();
    when(
      () => enabledSettingsBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => enabledSettingsBloc.state).thenReturn(
      SettingsState(
        settings: PlayerSettingsEntity.defaults.copyWith(
          equalizerEnabled: true,
          equalizerPreset: 'rock',
          bassBoost: 3.5,
          trebleBoost: -1.5,
        ),
        isLoading: false,
      ),
    );

    disabledSettingsBloc = MockSettingsBloc();
    when(
      () => disabledSettingsBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => disabledSettingsBloc.state).thenReturn(
      SettingsState(
        settings: PlayerSettingsEntity.defaults.copyWith(
          equalizerEnabled: false,
        ),
        isLoading: false,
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
    'equalizer_page_enabled',
    builder: () => BlocProvider<SettingsBloc>.value(
      value: enabledSettingsBloc,
      child: wrapInOverlay(const EqualizerPage()),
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
    'equalizer_page_disabled',
    builder: () => BlocProvider<SettingsBloc>.value(
      value: disabledSettingsBloc,
      child: wrapInOverlay(const EqualizerPage()),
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
