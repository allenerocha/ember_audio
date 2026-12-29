// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/settings/presentation/pages/settings_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Ember Audio',
      packageName: 'com.ember.audio',
      version: '0.4.0',
      buildNumber: '4',
      buildSignature: '',
    );
  });

  testWidgets(
    'SettingsPage renders all settings sections and app version at bottom',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(.ember),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsPage(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Color scheme'), findsOneWidget);
      expect(find.text('Visualizer'), findsOneWidget);
      expect(find.text('Playback'), findsOneWidget);
      expect(find.text('Scrobbling'), findsOneWidget);
      expect(find.text('Downloads'), findsOneWidget);
      expect(find.text('RSS Feeds'), findsOneWidget);
      expect(find.text('Mixtape'), findsOneWidget);
      expect(find.text('Library & Performance'), findsOneWidget);
      expect(find.text('Privacy & Diagnostics'), findsOneWidget);
      expect(find.text('Version 0.4.0 (4)'), findsOneWidget);
    },
  );
}
