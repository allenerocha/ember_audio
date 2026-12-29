// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:flutter/widgets.dart';

/// Utilities for detecting device form factors.
abstract final class DeviceFormFactor {
  /// Returns whether the current device viewport corresponds to a smartwatch
  /// (e.g., Wear OS or Apple Watch).
  ///
  /// Smartwatches have compact screen viewports, typically between 180 and 280 logical dp.
  /// Standard phones and tablets have a longest side exceeding 450 dp (mostly > 600 dp).
  static bool isWatch(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.shortestSide <= 340 && size.longestSide <= 380;
  }
}
