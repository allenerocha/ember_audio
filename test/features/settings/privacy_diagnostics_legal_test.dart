// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/privacy_diagnostics_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/widgets/privacy_policy_dialog.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockSettingsBloc settingsBloc;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final showcase = ShowcaseService();
    showcase.setPreferencesForTesting(prefs);
    await showcase.markSeen(AppShowcaseKeys.privacyDiagnosticsSettings);

    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    getIt.registerSingleton<ShowcaseService>(showcase);
  });

  setUp(() {
    settingsBloc = MockSettingsBloc();
    when(() => settingsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => settingsBloc.state).thenReturn(
      const SettingsState(
        settings: PlayerSettingsEntity.defaults,
        isLoading: false,
      ),
    );
  });

  testWidgets(
    'PrivacyDiagnosticsSettingsPage renders AGPL source link and omits Apple EULA on Android',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<SettingsBloc>.value(
            value: settingsBloc,
            child: const PrivacyDiagnosticsSettingsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Privacy & Diagnostics'), findsOneWidget);
      expect(find.text('Privacy Policy & Data Rights'), findsOneWidget);
      expect(find.text('Source Code & License (AGPL-3.0)'), findsOneWidget);
      expect(find.text('Terms of Use (EULA)'), findsNothing);
      expect(find.text('About Ember & Trademarks'), findsOneWidget);
      expect(find.text('Export Diagnostic Report'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'PrivacyDiagnosticsSettingsPage renders Apple EULA and AGPL source link on iOS',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<SettingsBloc>.value(
            value: settingsBloc,
            child: const PrivacyDiagnosticsSettingsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Privacy & Diagnostics'), findsOneWidget);
      expect(find.text('Privacy Policy & Data Rights'), findsOneWidget);
      expect(find.text('Source Code & License (AGPL-3.0)'), findsOneWidget);
      expect(find.text('Terms of Use (EULA)'), findsOneWidget);
      expect(find.text('About Ember & Trademarks'), findsOneWidget);
      expect(find.text('Export Diagnostic Report'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('PrivacyPolicyDialog renders dialog with View Online action', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: PrivacyPolicyDialog()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Privacy Policy & Data Rights'), findsOneWidget);
    expect(find.text('View Online'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
  });
}
