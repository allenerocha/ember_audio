// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

/// Tracks whether the Flutter UI is in the foreground for power-saving gates.
///
/// Audio may keep running while backgrounded; this service only reflects
/// app lifecycle so visualizer/FFT and other UI-only work can pause.
@lazySingleton
class PlaybackPowerMode with WidgetsBindingObserver {
  /// Creates the power-mode tracker (starts foreground until [start] observes otherwise).
  PlaybackPowerMode();

  bool _foreground = true;
  bool _started = false;
  final StreamController<bool> _foregroundController =
      StreamController<bool>.broadcast();

  /// Whether the app is currently resumed / UI-visible.
  bool get isForeground => _foreground;

  /// Emits whenever [isForeground] changes.
  Stream<bool> get foregroundStream => _foregroundController.stream;

  /// Registers for [AppLifecycleState] updates. Safe to call more than once.
  void start() {
    if (_started) {
      return;
    }
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null) {
      _applyLifecycle(state);
    }
  }

  /// Unregisters the lifecycle observer.
  void stop() {
    if (!_started) {
      return;
    }
    _started = false;
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _applyLifecycle(state);
  }

  void _applyLifecycle(AppLifecycleState state) {
    final foreground = state == AppLifecycleState.resumed;
    if (_foreground == foreground) {
      return;
    }
    _foreground = foreground;
    _foregroundController.add(foreground);
  }

  /// Releases the broadcast stream. Call only on full app teardown.
  void dispose() {
    stop();
    unawaited(_foregroundController.close());
  }
}
