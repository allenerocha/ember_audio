// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/services/orientation_lock_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OrientationLockService', () {
    test('maps each OrientationLock to expected DeviceOrientations', () {
      expect(
        OrientationLockService.orientationsFor(OrientationLock.system),
        isEmpty,
      );
      expect(
        OrientationLockService.orientationsFor(OrientationLock.portrait),
        equals(const [
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
        ]),
      );
      expect(
        OrientationLockService.orientationsFor(OrientationLock.landscape),
        equals(const [
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]),
      );
    });

    test(
      'applies orientations and deduplicates identical consecutive calls',
      () async {
        final calls = <List<DeviceOrientation>>[];
        final service = OrientationLockService.withSetter((orientations) async {
          calls.add(orientations);
        });

        await service.apply(OrientationLock.portrait);
        await service.apply(OrientationLock.portrait);
        await service.apply(OrientationLock.landscape);
        await service.apply(OrientationLock.system);

        expect(calls, hasLength(3));
        expect(
          calls[0],
          equals(const [
            DeviceOrientation.portraitUp,
            DeviceOrientation.portraitDown,
          ]),
        );
        expect(
          calls[1],
          equals(const [
            DeviceOrientation.landscapeLeft,
            DeviceOrientation.landscapeRight,
          ]),
        );
        expect(calls[2], isEmpty);
      },
    );

    test('recovers gracefully and retries when setter throws', () async {
      var shouldThrow = true;
      var attemptCount = 0;
      final service = OrientationLockService.withSetter((orientations) async {
        attemptCount++;
        if (shouldThrow) {
          throw PlatformException(code: 'unavailable');
        }
      });

      await expectLater(service.apply(OrientationLock.landscape), completes);
      expect(attemptCount, 1);

      // Because the first attempt failed, retrying the same lock must run again.
      shouldThrow = false;
      await service.apply(OrientationLock.landscape);
      expect(attemptCount, 2);

      // Once applied successfully, duplicate calls are deduplicated.
      await service.apply(OrientationLock.landscape);
      expect(attemptCount, 2);
    });
  });
}
