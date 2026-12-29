// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/rss_feeds/presentation/widgets/rss_sliver_refresh_control.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({required Widget child}) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );
  }

  group('RssPullRefreshHeader', () {
    testWidgets(
      'renders refresh icon and "Pull down to refresh the feed" text when dragged',
      (tester) async {
        await tester.pumpWidget(
          buildTestWidget(
            child: const RssPullRefreshHeader(
              refreshState: RefreshIndicatorMode.drag,
              pulledExtent: 50.0,
              refreshTriggerPullDistance: 80.0,
              refreshIndicatorExtent: 68.0,
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Pull down to refresh the feed'), findsOneWidget);
        expect(find.byIcon(Icons.refresh), findsOneWidget);
      },
    );

    testWidgets('renders custom text when customText is provided', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: const RssPullRefreshHeader(
            refreshState: RefreshIndicatorMode.drag,
            pulledExtent: 50.0,
            refreshTriggerPullDistance: 80.0,
            refreshIndicatorExtent: 68.0,
            customText: 'Custom Refresh Text',
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Custom Refresh Text'), findsOneWidget);
      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });

    testWidgets('renders spinning refresh icon when in refresh state', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: const RssPullRefreshHeader(
            refreshState: RefreshIndicatorMode.refresh,
            pulledExtent: 68.0,
            refreshTriggerPullDistance: 80.0,
            refreshIndicatorExtent: 68.0,
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Pull down to refresh the feed'), findsOneWidget);
      expect(find.byIcon(Icons.refresh), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(RssPullRefreshHeader),
          matching: find.byType(RotationTransition),
        ),
        findsOneWidget,
      );
    });
  });

  group('RssSliverRefreshControl', () {
    testWidgets('triggers onRefresh callback when pulled down', (tester) async {
      var refreshCalled = false;

      await tester.pumpWidget(
        buildTestWidget(
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              RssSliverRefreshControl(
                refreshTriggerPullDistance: 60.0,
                refreshIndicatorExtent: 50.0,
                onRefresh: () async {
                  refreshCalled = true;
                },
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => ListTile(title: Text('Item $index')),
                  childCount: 10,
                ),
              ),
            ],
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Drag down by 150 pixels to trigger pull to refresh
      await tester.drag(find.text('Item 0'), const Offset(0, 150));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(refreshCalled, isTrue);
    });
  });
}
