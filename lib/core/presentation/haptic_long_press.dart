// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:flutter/services.dart';

/// Wraps a long-press [callback] with haptic-only feedback (no system click).
///
/// Flutter's default [Feedback.forLongPress] plays [SystemSoundType.click] on
/// iOS, which briefly ducks music under a playback audio session. Pair this
/// helper with `enableFeedback: false` on [InkWell] / [ListTile].
VoidCallback? hapticLongPress(VoidCallback? callback) {
  if (callback == null) {
    return null;
  }
  return () {
    HapticFeedback.mediumImpact();
    callback();
  };
}
