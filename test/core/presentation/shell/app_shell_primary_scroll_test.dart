// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('PrimaryScrollController binds controller to Scaffold ancestor', (
    tester,
  ) async {
    final scrollController = ScrollController();
    addTearDown(scrollController.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: PrimaryScrollController(
          controller: scrollController,
          child: Scaffold(
            body: ListView.builder(
              controller: scrollController,
              itemCount: 100,
              itemBuilder: (context, index) =>
                  SizedBox(height: 50, child: Text('Item $index')),
            ),
          ),
        ),
      ),
    );

    // Scroll down
    scrollController.jumpTo(500);
    await tester.pumpAndSettle();
    expect(scrollController.offset, equals(500));

    // Verify PrimaryScrollController has clients
    final scaffoldContext = tester.element(find.byType(Scaffold));
    final primary = PrimaryScrollController.maybeOf(scaffoldContext);
    expect(primary, isNotNull);
    expect(primary, equals(scrollController));
    expect(primary!.hasClients, isTrue);

    // Animate to 0 as Scaffold.handleStatusBarTap does
    primary.jumpTo(0);
    await tester.pumpAndSettle();
    expect(scrollController.offset, equals(0));
  });

  testWidgets(
    'Element visitor finds active PrimaryScrollController and scrolls to 0',
    (tester) async {
      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);
      final navKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Navigator(
            key: navKey,
            onGenerateRoute: (_) => MaterialPageRoute(
              builder: (_) => PrimaryScrollController(
                controller: scrollController,
                child: Scaffold(
                  body: ListView.builder(
                    controller: scrollController,
                    itemCount: 100,
                    itemBuilder: (context, index) =>
                        SizedBox(height: 50, child: Text('Item $index')),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      scrollController.jumpTo(600);
      await tester.pumpAndSettle();
      expect(scrollController.offset, equals(600));

      // Simulate tab re-tap visitor logic
      bool scrolled = false;
      void scrollActiveToTop(Element element) {
        if (scrolled) return;
        final widget = element.widget;
        if (widget is PrimaryScrollController &&
            widget.controller != null &&
            widget.controller!.hasClients) {
          widget.controller!.jumpTo(0);
          scrolled = true;
          return;
        }
        element.visitChildren(scrollActiveToTop);
      }

      final navContext = navKey.currentContext as Element?;
      expect(navContext, isNotNull);
      scrollActiveToTop(navContext!);

      await tester.pumpAndSettle();
      expect(scrolled, isTrue);
      expect(scrollController.offset, equals(0));
    },
  );
}
