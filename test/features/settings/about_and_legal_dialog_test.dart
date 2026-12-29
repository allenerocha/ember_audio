// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/services/license_registration_service.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/settings/presentation/widgets/about_and_legal_dialog.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Ember Audio',
      packageName: 'com.ember.audio',
      version: '0.5.0',
      buildNumber: '5',
      buildSignature: '',
    );
  });

  testWidgets(
    'AboutAndLegalDialog renders version, AGPL notice, LGPL notice, and actions',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(.ember),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: AboutAndLegalDialog()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Ember Audio'), findsOneWidget);
      expect(find.text('Version 0.5.0 (Build 5)'), findsOneWidget);
      expect(find.text('License & Source Code'), findsOneWidget);
      expect(
        find.textContaining('Copyright © 2026 Morning Light Development LLC'),
        findsOneWidget,
      );
      expect(find.textContaining('AGPL-3.0-or-later'), findsOneWidget);
      expect(find.textContaining('ABSOLUTELY NO WARRANTY'), findsOneWidget);
      expect(find.textContaining('FFmpeg (GNU LGPL-3.0+)'), findsOneWidget);
      expect(find.text('Source Code (GitHub)'), findsOneWidget);
      expect(find.text('Open Source Licenses'), findsOneWidget);
    },
  );

  test(
    'LicenseRegistrationService registers AGPL-3.0 and LGPL media entries',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      LicenseRegistrationService.register();

      final entries = await LicenseRegistry.licenses.toList();
      final packages = entries.expand((e) => e.packages).toSet();

      expect(packages, contains('Ember Audio'));
      expect(packages, contains('FFmpeg (via media_kit_libs_audio)'));
      expect(packages, contains('libmpv (via media_kit_libs_audio)'));
      expect(packages, contains('LottieFiles Community Animations'));

      final emberEntry = entries.firstWhere(
        (e) => e.packages.contains('Ember Audio'),
      );
      final emberText = emberEntry.paragraphs.map((p) => p.text).join('\n');
      expect(
        emberText,
        contains('Copyright (C) 2026 Morning Light Development LLC'),
      );
      expect(emberText, contains('GNU Affero General Public License'));
      expect(
        emberText,
        contains(
          'https://github.com/Morning-Light-Development-LLC/ember_audio',
        ),
      );
    },
  );
}
