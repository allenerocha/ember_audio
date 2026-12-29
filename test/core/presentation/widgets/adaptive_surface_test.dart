// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/presentation/widgets/adaptive_surface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    hide GlassButton, GlassButtonStyle;

void main() {
  group('AdaptiveSurface', () {
    testWidgets('renders Material container on Android by default', (
      tester,
    ) async {
      await tester.pumpWidget(
        Theme(
          data: ThemeData(platform: TargetPlatform.android),
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: AdaptiveSurface(child: Text('Content')),
          ),
        ),
      );

      expect(find.text('Content'), findsOneWidget);
      expect(find.byType(Material), findsOneWidget);
      expect(find.byType(GlassContainer), findsNothing);
    });

    testWidgets('renders GlassContainer Liquid Glass on iOS by default', (
      tester,
    ) async {
      await tester.pumpWidget(
        Theme(
          data: ThemeData(platform: TargetPlatform.iOS),
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: AdaptiveSurface(child: Text('Content')),
          ),
        ),
      );

      expect(find.text('Content'), findsOneWidget);
      expect(find.byType(GlassContainer), findsOneWidget);
      expect(find.byType(AdaptiveGlass), findsOneWidget);
    });

    testWidgets('forces liquidGlass when styleOverride is liquidGlass', (
      tester,
    ) async {
      await tester.pumpWidget(
        Theme(
          data: ThemeData(platform: TargetPlatform.android),
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: AdaptiveSurface(
              styleOverride: SurfaceStyle.liquidGlass,
              child: Text('Content'),
            ),
          ),
        ),
      );

      expect(find.byType(GlassContainer), findsOneWidget);
      expect(find.byType(AdaptiveGlass), findsOneWidget);
    });

    testWidgets('forces material3 when styleOverride is material3', (
      tester,
    ) async {
      await tester.pumpWidget(
        Theme(
          data: ThemeData(platform: TargetPlatform.iOS),
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: AdaptiveSurface(
              styleOverride: SurfaceStyle.material3,
              child: Text('Content'),
            ),
          ),
        ),
      );

      expect(find.byType(GlassContainer), findsNothing);
      expect(find.byType(Material), findsOneWidget);
    });
  });
}
