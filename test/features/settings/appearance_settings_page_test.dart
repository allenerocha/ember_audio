// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/appearance_settings_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockSettingsBloc extends Mock implements SettingsBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockSettingsBloc settingsBloc;

  setUpAll(() {
    registerFallbackValue(const SettingsStarted());
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final showcaseService = ShowcaseService();
    showcaseService.setPreferencesForTesting(prefs);
    await showcaseService.markSeen(AppShowcaseKeys.appearanceSettings);

    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    getIt.registerSingleton<ShowcaseService>(showcaseService);

    settingsBloc = _MockSettingsBloc();
    when(() => settingsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => settingsBloc.state).thenReturn(
      const SettingsState(
        settings: PlayerSettingsEntity.defaults,
        isLoading: false,
      ),
    );
    when(() => settingsBloc.add(any())).thenReturn(null);
  });

  tearDown(() {
    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
  });

  Widget buildPage() {
    return MaterialApp(
      theme: AppTheme.light(.ember),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<SettingsBloc>.value(
        value: settingsBloc,
        child: const AppearanceSettingsPage(),
      ),
    );
  }

  testWidgets(
    'renders Screen orientation section and dispatches orientation lock events',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Landscape'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Screen orientation'), findsOneWidget);
      expect(find.text('Automatic'), findsOneWidget);
      expect(find.text('Portrait'), findsOneWidget);
      expect(find.text('Landscape'), findsOneWidget);

      await tester.tap(find.text('Portrait'));
      await tester.pump();
      verify(
        () => settingsBloc.add(
          const SettingsOrientationLockChanged(OrientationLock.portrait),
        ),
      ).called(1);

      await tester.tap(find.text('Landscape'));
      await tester.pump();
      verify(
        () => settingsBloc.add(
          const SettingsOrientationLockChanged(OrientationLock.landscape),
        ),
      ).called(1);
    },
  );

  testWidgets('allows switching back to Automatic when locked in portrait', (
    tester,
  ) async {
    when(() => settingsBloc.state).thenReturn(
      SettingsState(
        settings: PlayerSettingsEntity.defaults.copyWith(
          orientationLock: OrientationLock.portrait,
        ),
        isLoading: false,
      ),
    );

    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Automatic'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Automatic'));
    await tester.pump();
    verify(
      () => settingsBloc.add(
        const SettingsOrientationLockChanged(OrientationLock.system),
      ),
    ).called(1);
  });
}
