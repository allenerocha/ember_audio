// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/library/presentation/widgets/slidable_tile.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestApp({required Widget child}) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );
  }

  group('SlidableTile', () {
    testWidgets(
      'completes swipe right in a single continuous drag without releasing',
      (tester) async {
        var playNextCalls = 0;

        await tester.pumpWidget(
          buildTestApp(
            child: ListView(
              children: [
                SlidableTile(
                  onPlayNext: () => playNextCalls++,
                  onTrash: () {},
                  onDelete: () {},
                  child: const ListTile(title: Text('Track 1')),
                ),
              ],
            ),
          ),
        );

        final tileFinder = find.text('Track 1');
        final start = tester.getCenter(tileFinder);

        // Perform a single continuous drag broken into small deltas (matching
        // real touch input) past the 100px right-swipe threshold.
        final gesture = await tester.startGesture(start);
        await tester.pump();
        for (var i = 0; i < 15; i++) {
          await gesture.moveBy(const Offset(10, 0));
          await tester.pump();
        }

        // Before release, the tile must have moved significantly right (> 100px)
        // rather than getting stuck after the first frame.
        expect(tester.getCenter(tileFinder).dx - start.dx, greaterThan(100));

        await gesture.up();
        await tester.pumpAndSettle();

        expect(playNextCalls, 1);
        // Snapped back to closed position.
        expect(tester.getCenter(tileFinder).dx, closeTo(start.dx, 0.1));
      },
    );

    testWidgets(
      'completes swipe left in a single continuous drag and triggers actions',
      (tester) async {
        var trashCalls = 0;
        var deleteCalls = 0;

        await tester.pumpWidget(
          buildTestApp(
            child: ListView(
              children: [
                SlidableTile(
                  onPlayNext: () {},
                  onTrash: () => trashCalls++,
                  onDelete: () => deleteCalls++,
                  child: const ListTile(title: Text('Track 2')),
                ),
              ],
            ),
          ),
        );

        final tileFinder = find.text('Track 2');
        final start = tester.getCenter(tileFinder);

        // Single continuous drag left past -80px threshold.
        final gesture = await tester.startGesture(start);
        await tester.pump();
        for (var i = 0; i < 14; i++) {
          await gesture.moveBy(const Offset(-10, 0));
          await tester.pump();
        }

        expect(start.dx - tester.getCenter(tileFinder).dx, greaterThan(80));

        await gesture.up();
        await tester.pumpAndSettle();

        // Snapped open to -160px, exposing Trash and Delete buttons.
        expect(tester.getCenter(tileFinder).dx, closeTo(start.dx - 160, 0.1));
        expect(find.byIcon(Icons.delete_outline), findsOneWidget);
        expect(find.byIcon(Icons.delete_forever), findsOneWidget);

        await tester.tap(find.byIcon(Icons.delete_outline));
        await tester.pumpAndSettle();
        expect(trashCalls, 1);
        expect(tester.getCenter(tileFinder).dx, closeTo(start.dx, 0.1));

        // Swipe open a second time and tap Delete (verifies repeated snap cycles).
        final gesture2 = await tester.startGesture(start);
        await tester.pump();
        for (var i = 0; i < 14; i++) {
          await gesture2.moveBy(const Offset(-10, 0));
          await tester.pump();
        }
        await gesture2.up();
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.delete_forever));
        await tester.pumpAndSettle();
        expect(deleteCalls, 1);
        expect(tester.getCenter(tileFinder).dx, closeTo(start.dx, 0.1));
      },
    );

    testWidgets(
      'interrupting snap animation with a new drag tracks the finger cleanly',
      (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            child: ListView(
              children: [
                SlidableTile(
                  onPlayNext: () {},
                  onTrash: () {},
                  onDelete: () {},
                  child: const ListTile(title: Text('Track 3')),
                ),
              ],
            ),
          ),
        );

        final tileFinder = find.text('Track 3');
        final start = tester.getCenter(tileFinder);

        // Partial drag right, then release to start snap-back animation.
        await tester.drag(tileFinder, const Offset(60, 0));
        await tester.pump(const Duration(milliseconds: 50));

        final midSnapCenter = tester.getCenter(tileFinder);
        expect(midSnapCenter.dx, greaterThan(start.dx));

        // Grab and drag left mid-animation.
        final gesture = await tester.startGesture(midSnapCenter);
        await tester.pump();
        for (var i = 0; i < 16; i++) {
          await gesture.moveBy(const Offset(-10, 0));
          await tester.pump(const Duration(milliseconds: 16));
        }

        // Tile should now be well to the left of start, not pulled back by old snap.
        expect(tester.getCenter(tileFinder).dx, lessThan(start.dx - 80));

        await gesture.up();
        await tester.pumpAndSettle();
        expect(tester.getCenter(tileFinder).dx, closeTo(start.dx - 160, 0.1));
      },
    );

    testWidgets(
      'swipe gesture works smoothly inside TabBarView without getting stuck',
      (tester) async {
        var playNextCalls = 0;

        await tester.pumpWidget(
          buildTestApp(
            child: DefaultTabController(
              length: 2,
              child: TabBarView(
                children: [
                  ListView(
                    children: [
                      SlidableTile(
                        onPlayNext: () => playNextCalls++,
                        onTrash: () {},
                        onDelete: () {},
                        child: const ListTile(title: Text('Tab Track')),
                      ),
                    ],
                  ),
                  const SizedBox.shrink(),
                ],
              ),
            ),
          ),
        );

        final tileFinder = find.text('Tab Track');
        final start = tester.getCenter(tileFinder);

        final gesture = await tester.startGesture(start);
        await tester.pump();
        for (var i = 0; i < 15; i++) {
          await gesture.moveBy(const Offset(10, 0));
          await tester.pump();
        }

        expect(tester.getCenter(tileFinder).dx - start.dx, greaterThan(100));

        await gesture.up();
        await tester.pumpAndSettle();

        expect(playNextCalls, 1);
      },
    );
  });
}
