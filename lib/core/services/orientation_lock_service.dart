// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

/// Signature for applying preferred device orientations via platform services.
typedef PreferredOrientationsSetter =
    Future<void> Function(List<DeviceOrientation> orientations);

/// Applies the user's [OrientationLock] preference to the host OS via
/// [SystemChrome.setPreferredOrientations].
@lazySingleton
class OrientationLockService {
  /// Creates the orientation lock service backed by [SystemChrome].
  OrientationLockService()
    : _setPreferredOrientations = SystemChrome.setPreferredOrientations;

  /// Creates an instance with a custom setter for unit testing.
  @visibleForTesting
  OrientationLockService.withSetter(this._setPreferredOrientations);

  final PreferredOrientationsSetter _setPreferredOrientations;
  OrientationLock? _lastApplied;

  /// Maps [lock] to the corresponding Flutter [DeviceOrientation] list.
  ///
  /// **Purpose**: Translates the domain orientation preference into platform
  /// orientation constraints.
  ///
  /// **Inputs**:
  /// - [lock]: Desired screen orientation lock mode.
  ///
  /// **Outputs**: An unmodifiable list of allowed [DeviceOrientation] values.
  /// An empty list defers to the operating system's default supported
  /// orientations.
  static List<DeviceOrientation> orientationsFor(OrientationLock lock) {
    return switch (lock) {
      OrientationLock.system => const <DeviceOrientation>[],
      OrientationLock.portrait => const <DeviceOrientation>[
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ],
      OrientationLock.landscape => const <DeviceOrientation>[
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ],
    };
  }

  /// Applies [lock] to the system orientation preferences.
  ///
  /// **Purpose**: Locks the app to portrait or landscape, or restores automatic
  /// system rotation when set to [OrientationLock.system].
  ///
  /// **Inputs**:
  /// - [lock]: The [OrientationLock] preference to enforce.
  ///
  /// **Outputs**: Completes once the platform request finishes or fails safely.
  ///
  /// **Side effects**: Invokes `SystemChrome.setPreferredOrientations` when
  /// [lock] differs from the last successfully applied preference.
  Future<void> apply(OrientationLock lock) async {
    if (_lastApplied == lock) {
      return;
    }

    try {
      await _setPreferredOrientations(orientationsFor(lock));
      _lastApplied = lock;
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Failed to apply screen orientation lock ($lock)',
      );
    }
  }
}
