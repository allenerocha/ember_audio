// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppBottomSpacing', () {
    testWidgets(
      'iOS Liquid Glass in portrait with active track and home indicator',
      (tester) async {
        tester.view.physicalSize = const Size(393 * 3, 852 * 3);
        tester.view.devicePixelRatio = 3.0;
        tester.view.padding = const FakeViewPadding(bottom: 34 * 3);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);

        late double spacing;
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(platform: TargetPlatform.iOS),
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  spacing = context.bottomBarSpacing(hasActiveTrack: true);
                  return const SizedBox();
                },
              ),
            ),
          ),
        );

        // navBar: 64.0 capsule + 20.0 bottom margin = 84.0
        // miniPlayer: 72.0 card + 8.0 margin = 80.0
        // extra: 16.0
        // total = 84 + 80 + 16 = 180.0
        expect(spacing, 180.0);
      },
    );

    testWidgets('iOS Liquid Glass in portrait without active track', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(393 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3.0;
      tester.view.padding = const FakeViewPadding(bottom: 34 * 3);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);

      late double spacing;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                spacing = context.bottomBarSpacing(hasActiveTrack: false);
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      // navBar: 64.0 + 20.0 = 84.0
      // miniPlayer: 0.0
      // extra: 16.0
      // total = 84 + 16 = 100.0
      expect(spacing, 100.0);
    });

    testWidgets(
      'iOS Liquid Glass on device without home indicator (bottom safe area = 0)',
      (tester) async {
        tester.view.physicalSize = const Size(375 * 2, 667 * 2);
        tester.view.devicePixelRatio = 2.0;
        tester.view.padding = FakeViewPadding.zero;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);

        late double spacing;
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(platform: TargetPlatform.iOS),
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  spacing = context.bottomBarSpacing(hasActiveTrack: true);
                  return const SizedBox();
                },
              ),
            ),
          ),
        );

        // navBar: 64.0 + 12.0 margin = 76.0
        // miniPlayer: 80.0
        // extra: 16.0
        // total = 76 + 80 + 16 = 172.0
        expect(spacing, 172.0);
      },
    );

    testWidgets('Android Material 3 in portrait with active track', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412 * 2.6, 915 * 2.6);
      tester.view.devicePixelRatio = 2.6;
      tester.view.padding = const FakeViewPadding(bottom: 24 * 2.6);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);

      late double spacing;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.android),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                spacing = context.bottomBarSpacing(hasActiveTrack: true);
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      // navBar: 80.0 + 24.0 = 104.0
      // miniPlayer: 68.0
      // extra: 16.0
      // total = 104 + 68 + 16 = 188.0
      expect(spacing, 188.0);
    });

    testWidgets('Landscape layout handles navigation rail correctly', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(852 * 3, 393 * 3);
      tester.view.devicePixelRatio = 3.0;
      tester.view.padding = const FakeViewPadding(bottom: 21 * 3);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);

      late double spacing;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                spacing = context.bottomBarSpacing(hasActiveTrack: true);
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      // Landscape: mini player 80.0 + safe area 21.0 + extra 16.0 = 117.0
      expect(spacing, 117.0);
    });
  });
}
