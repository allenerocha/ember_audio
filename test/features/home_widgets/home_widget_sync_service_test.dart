// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/home_widgets/data/home_widget_sync_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final savedData = <String, dynamic>{};
  var updateWidgetCallCount = 0;

  setUp(() {
    savedData.clear();
    updateWidgetCallCount = 0;

    const channel = MethodChannel('home_widget');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          switch (methodCall.method) {
            case 'setAppGroupId':
              return null;
            case 'saveWidgetData':
              final args = methodCall.arguments as Map<dynamic, dynamic>;
              final id = args['id'] as String;
              final data = args['data'];
              savedData[id] = data;
              return true;
            case 'updateWidget':
              updateWidgetCallCount++;
              return true;
            default:
              return null;
          }
        });
  });

  tearDown(() {
    const channel = MethodChannel('home_widget');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('HomeWidgetSyncService', () {
    test('sync writes track info and updates widget', () async {
      final service = HomeWidgetSyncService();
      final track = Track(
        id: '1',
        title: 'Song Title',
        artist: 'Artist Name',
        album: 'Album Name',
        durationMs: 180000,
        path: '/tmp/test.mp3',
        format: 'mp3',
        source: TrackSource.local,
        createdAt: DateTime(2026, 1, 1),
      );

      await service.sync(
        track: track,
        isPlaying: true,
        position: const Duration(seconds: 10),
        duration: const Duration(seconds: 180),
      );

      expect(savedData['title'], 'Song Title');
      expect(savedData['artist'], 'Artist Name');
      expect(savedData['isPlaying'], true);
      expect(savedData['positionMs'], 10000);
      expect(savedData['durationMs'], 180000);
      expect(updateWidgetCallCount, greaterThan(0));
    });

    test('sync updates widget on position-only tick', () async {
      final service = HomeWidgetSyncService();
      final track = Track(
        id: '1',
        title: 'Song Title',
        artist: 'Artist Name',
        album: 'Album Name',
        durationMs: 180000,
        path: '/tmp/test.mp3',
        format: 'mp3',
        source: TrackSource.local,
        createdAt: DateTime(2026, 1, 1),
      );

      // Initial sync
      await service.sync(
        track: track,
        isPlaying: true,
        position: const Duration(seconds: 10),
        duration: const Duration(seconds: 180),
      );
      final initialCount = updateWidgetCallCount;

      // Position-only change tick
      await service.sync(
        track: track,
        isPlaying: true,
        position: const Duration(seconds: 15),
        duration: const Duration(seconds: 180),
      );

      expect(savedData['positionMs'], 15000);
      expect(updateWidgetCallCount, greaterThan(initialCount));
    });

    test('syncTheme writes theme tokens and updates widget', () async {
      final service = HomeWidgetSyncService();
      final palette = AppThemePalette.of(AppThemeScheme.dracula);

      await service.syncTheme(palette);

      expect(savedData['themeScheme'], AppThemeScheme.dracula.name);
      expect(savedData['themePrimary'], palette.primaryHex);
      expect(savedData['themeBackground'], palette.backgroundHex);
      expect(savedData['themeSurface'], palette.surfaceHex);
      expect(savedData['themeOnSurface'], palette.onSurfaceHex);
      expect(updateWidgetCallCount, greaterThan(0));
    });

    test('ensureInitialized persists initial palette', () async {
      final service = HomeWidgetSyncService();
      final palette = AppThemePalette.of(AppThemeScheme.nord);

      await service.ensureInitialized(initialPalette: palette);

      expect(savedData['themeScheme'], AppThemeScheme.nord.name);
      expect(savedData['themePrimary'], palette.primaryHex);
      expect(savedData['themeBackground'], palette.backgroundHex);
      expect(updateWidgetCallCount, greaterThan(0));
    });
  });
}
