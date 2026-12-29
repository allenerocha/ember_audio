// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/rss_feeds/presentation/widgets/add_rss_feed_dialog.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestDialog({void Function(AddRssFeedResult?)? onResult}) {
    return MaterialApp(
      theme: AppTheme.light(.ember),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () async {
                final result = await AddRssFeedDialog.show(context);
                onResult?.call(result);
              },
              child: const Text('Open Dialog'),
            );
          },
        ),
      ),
    );
  }

  testWidgets(
    'AddRssFeedDialog displays checkboxes unchecked by default and returns result on submit',
    (tester) async {
      AddRssFeedResult? returnedResult;

      await tester.pumpWidget(
        buildTestDialog(onResult: (res) => returnedResult = res),
      );
      await tester.pumpAndSettle();

      // Open sheet
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      // Verify it is presented as a modal bottom sheet, not an AlertDialog
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);

      // Verify checkboxes are present
      final autoDownloadFinder = find.widgetWithText(
        CheckboxListTile,
        'Enable Auto-download',
      );
      final notificationsFinder = find.widgetWithText(
        CheckboxListTile,
        'Enable Notifications',
      );

      expect(autoDownloadFinder, findsOneWidget);
      expect(notificationsFinder, findsOneWidget);

      // Verify checkboxes are unchecked by default
      final autoDownloadTile = tester.widget<CheckboxListTile>(
        autoDownloadFinder,
      );
      final notificationsTile = tester.widget<CheckboxListTile>(
        notificationsFinder,
      );

      expect(autoDownloadTile.value, isFalse);
      expect(notificationsTile.value, isFalse);

      // Enter feed URL
      await tester.enterText(
        find.byType(TextField),
        'https://example.com/feed.xml',
      );
      await tester.pumpAndSettle();

      // Tap both checkboxes to enable them
      await tester.tap(autoDownloadFinder);
      await tester.tap(notificationsFinder);
      await tester.pumpAndSettle();

      expect(tester.widget<CheckboxListTile>(autoDownloadFinder).value, isTrue);
      expect(
        tester.widget<CheckboxListTile>(notificationsFinder).value,
        isTrue,
      );

      // Tap Subscribe
      await tester.tap(find.text('Subscribe'));
      await tester.pumpAndSettle();

      expect(returnedResult, isNotNull);
      expect(returnedResult!.url, equals('https://example.com/feed.xml'));
      expect(returnedResult!.autoDownloadEnabled, isTrue);
      expect(returnedResult!.notificationsEnabled, isTrue);
    },
  );

  testWidgets(
    'AddRssFeedDialog returns unchecked values if user does not toggle checkboxes',
    (tester) async {
      AddRssFeedResult? returnedResult;

      await tester.pumpWidget(
        buildTestDialog(onResult: (res) => returnedResult = res),
      );
      await tester.pumpAndSettle();

      // Open sheet
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      // Verify it is presented as a modal bottom sheet, not an AlertDialog
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);

      // Enter feed URL
      await tester.enterText(
        find.byType(TextField),
        'https://example.com/podcast.xml',
      );
      await tester.pumpAndSettle();

      // Tap Subscribe without checking checkboxes
      await tester.tap(find.text('Subscribe'));
      await tester.pumpAndSettle();

      expect(returnedResult, isNotNull);
      expect(returnedResult!.url, equals('https://example.com/podcast.xml'));
      expect(returnedResult!.autoDownloadEnabled, isFalse);
      expect(returnedResult!.notificationsEnabled, isFalse);
    },
  );
}
