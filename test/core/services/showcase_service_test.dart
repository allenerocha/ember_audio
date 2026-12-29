// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ShowcaseService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    service = ShowcaseService();
    service.setPreferencesForTesting(prefs);
  });

  group('ShowcaseService', () {
    test('hasSeen returns false for new tour', () {
      expect(service.hasSeen(AppShowcaseKeys.library), isFalse);
      expect(service.hasSeen(AppShowcaseKeys.nowPlaying), isFalse);
    });

    test('markSeen marks tour as seen and persists', () async {
      expect(service.hasSeen(AppShowcaseKeys.library), isFalse);

      await service.markSeen(AppShowcaseKeys.library);

      expect(service.hasSeen(AppShowcaseKeys.library), isTrue);
      expect(service.hasSeen(AppShowcaseKeys.nowPlaying), isFalse);
    });

    test('reset resets individual tour', () async {
      await service.markSeen(AppShowcaseKeys.library);
      await service.markSeen(AppShowcaseKeys.nowPlaying);

      expect(service.hasSeen(AppShowcaseKeys.library), isTrue);
      expect(service.hasSeen(AppShowcaseKeys.nowPlaying), isTrue);

      await service.reset(AppShowcaseKeys.library);

      expect(service.hasSeen(AppShowcaseKeys.library), isFalse);
      expect(service.hasSeen(AppShowcaseKeys.nowPlaying), isTrue);
    });

    test('resetAll clears all recorded showcase tours', () async {
      await service.markSeen(AppShowcaseKeys.library);
      await service.markSeen(AppShowcaseKeys.playlists);
      await service.markSeen(AppShowcaseKeys.remote);
      await service.markSeen(AppShowcaseKeys.nowPlaying);

      expect(service.hasSeen(AppShowcaseKeys.library), isTrue);
      expect(service.hasSeen(AppShowcaseKeys.playlists), isTrue);

      await service.resetAll();

      expect(service.hasSeen(AppShowcaseKeys.library), isFalse);
      expect(service.hasSeen(AppShowcaseKeys.playlists), isFalse);
      expect(service.hasSeen(AppShowcaseKeys.remote), isFalse);
      expect(service.hasSeen(AppShowcaseKeys.nowPlaying), isFalse);
    });
  });
}
