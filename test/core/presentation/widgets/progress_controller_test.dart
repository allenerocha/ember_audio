// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/presentation/widgets/synchronized_progress_indicator_scope.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'SynchronizedProgressIndicatorScope injects controller into ProgressIndicatorThemeData',
    (tester) async {
      AnimationController? capturedController;

      await tester.pumpWidget(
        MaterialApp(
          home: SynchronizedProgressIndicatorScope(
            child: Builder(
              builder: (context) {
                capturedController = ProgressIndicatorTheme.of(
                  context,
                ).controller;
                return const Scaffold(body: Text('Ready'));
              },
            ),
          ),
        ),
      );

      expect(capturedController, isNotNull);
      expect(capturedController!.isAnimating, isFalse);

      // When indicator mounts, controller starts ticking
      await tester.pumpWidget(
        MaterialApp(
          home: SynchronizedProgressIndicatorScope(
            child: const Scaffold(body: CircularProgressIndicator()),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 50));
      final activeController = ProgressIndicatorTheme.of(
        tester.element(find.byType(CircularProgressIndicator)),
      ).controller;

      expect(activeController, isNotNull);
      expect(activeController!.isAnimating, isTrue);

      // When indicator unmounts, controller stops and pumpAndSettle succeeds
      await tester.pumpWidget(
        MaterialApp(
          home: SynchronizedProgressIndicatorScope(
            child: const Scaffold(body: Text('Done')),
          ),
        ),
      );

      await tester.pump();
      expect(activeController.isAnimating, isFalse);
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'LinearProgressIndicator also consumes the synchronized controller',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SynchronizedProgressIndicatorScope(
            child: const Scaffold(body: LinearProgressIndicator()),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 50));
      final controller = ProgressIndicatorTheme.of(
        tester.element(find.byType(LinearProgressIndicator)),
      ).controller;

      expect(controller, isNotNull);
      expect(controller!.isAnimating, isTrue);
    },
  );
}
