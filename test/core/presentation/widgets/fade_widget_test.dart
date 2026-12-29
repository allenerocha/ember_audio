// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/presentation/widgets/fade_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FadeWidget', () {
    testWidgets('displays child with full opacity initially', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: FadeWidget(child: Text('Test Badge'))),
        ),
      );

      final animatedOpacity = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      );
      expect(animatedOpacity.opacity, 1.0);
      expect(find.text('Test Badge'), findsOneWidget);
    });

    testWidgets('remains visible before visibleDuration elapses', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FadeWidget(
              visibleDuration: Duration(seconds: 5),
              child: Text('Test Badge'),
            ),
          ),
        ),
      );

      // Advance by 4 seconds (less than 5s)
      await tester.pump(const Duration(seconds: 4));

      final animatedOpacity = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      );
      expect(animatedOpacity.opacity, 1.0);
    });

    testWidgets(
      'fades out to 0.0 opacity after visibleDuration and fadeDuration',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: FadeWidget(
                visibleDuration: Duration(seconds: 5),
                fadeDuration: Duration(seconds: 1),
                child: Text('Test Badge'),
              ),
            ),
          ),
        );

        // Advance past 5 seconds to trigger fade
        await tester.pump(const Duration(seconds: 5));
        // Advance by 1 second to complete fade animation
        await tester.pump(const Duration(seconds: 1));

        final animatedOpacity = tester.widget<AnimatedOpacity>(
          find.byType(AnimatedOpacity),
        );
        expect(animatedOpacity.opacity, 0.0);

        final ignorePointer = tester.widget<IgnorePointer>(
          find.descendant(
            of: find.byType(FadeWidget),
            matching: find.byType(IgnorePointer),
          ),
        );
        expect(ignorePointer.ignoring, isTrue);
      },
    );

    testWidgets('allows taps while visible and ignores taps when faded', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FadeWidget(
              visibleDuration: const Duration(seconds: 5),
              fadeDuration: const Duration(seconds: 1),
              child: ElevatedButton(
                onPressed: () => tapped = true,
                child: const Text('Tap Me'),
              ),
            ),
          ),
        ),
      );

      // Tap when visible
      await tester.tap(find.text('Tap Me'));
      expect(tapped, isTrue);

      // Reset tap tracker and advance past fade
      tapped = false;
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));

      // Attempt to tap when faded out
      await tester.tap(find.text('Tap Me'), warnIfMissed: false);
      expect(tapped, isFalse);
    });

    testWidgets('resets opacity and timer when resetKey changes', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FadeWidget(
              resetKey: 'key1',
              visibleDuration: Duration(seconds: 5),
              fadeDuration: Duration(seconds: 1),
              child: Text('Test Badge'),
            ),
          ),
        ),
      );

      // Advance until faded out
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));

      var animatedOpacity = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      );
      expect(animatedOpacity.opacity, 0.0);

      // Update widget with new resetKey
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FadeWidget(
              resetKey: 'key2',
              visibleDuration: Duration(seconds: 5),
              fadeDuration: Duration(seconds: 1),
              child: Text('Test Badge'),
            ),
          ),
        ),
      );
      await tester.pump();

      animatedOpacity = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      );
      expect(animatedOpacity.opacity, 1.0);

      // It should remain visible for another 4 seconds
      await tester.pump(const Duration(seconds: 4));
      animatedOpacity = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      );
      expect(animatedOpacity.opacity, 1.0);
    });

    testWidgets('cancels timer gracefully on dispose without errors', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FadeWidget(
              visibleDuration: Duration(seconds: 5),
              child: Text('Test Badge'),
            ),
          ),
        ),
      );

      // Dispose before timer fires
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: SizedBox.shrink())),
      );

      // Advancing time should not throw any unhandled exceptions
      await tester.pump(const Duration(seconds: 6));
      expect(find.text('Test Badge'), findsNothing);
    });
  });
}
