// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:material_ui/material_ui.dart';

/// A specialized [AnimationController] that starts looping when at least one
/// listener is active and stops ticking when all listeners are unregistered.
///
/// This avoids consuming CPU cycles and prevents test timeouts (`pumpAndSettle`)
/// when no progress indicator is actively mounted on screen.
class _AutoStartingProgressController extends AnimationController {
  _AutoStartingProgressController({required super.vsync, super.duration});

  int _activeListenerCount = 0;

  @override
  void didRegisterListener() {
    super.didRegisterListener();
    _activeListenerCount++;
    // Start indeterminate looping when the first indicator mounts.
    if (_activeListenerCount == 1 && !isAnimating) {
      repeat();
    }
  }

  @override
  void didUnregisterListener() {
    super.didUnregisterListener();
    _activeListenerCount--;
    // Stop the ticker as soon as all indicators unmount.
    if (_activeListenerCount <= 0) {
      _activeListenerCount = 0;
      if (isAnimating) {
        stop();
      }
    }
  }
}

/// A scope that provides a synchronized [AnimationController] via [ProgressIndicatorTheme].
///
/// ### Why this exists:
/// In Flutter 3.47+, [CircularProgressIndicator] and [LinearProgressIndicator] fall back
/// to an uncached getter `_controller` that executes:
/// ```dart
/// context.findAncestorWidgetOfExactType<Theme>()?.data.progressIndicatorTheme.controller
/// ```
/// Because this runs on every animation frame for every active indicator, it causes an
/// $O(N)$ linear element tree walk inspecting `ancestor.widget.runtimeType == Theme`.
/// In deep widget trees, this consumes up to ~28% of the CPU thread budget.
///
/// By injecting a shared [AnimationController] into [ProgressIndicatorThemeData.controller],
/// Flutter resolves the controller via `context.getInheritedWidgetOfExactType<ProgressIndicatorTheme>()`
/// in $O(1)$ constant time, completely bypassing the expensive tree-walk.
///
/// ### Side Effects:
/// - All indeterminate progress indicators within this subtree share the same synchronized
///   animation cycle.
/// - The controller starts ticking only when an indicator is listening, consuming zero CPU
///   when idle.
class SynchronizedProgressIndicatorScope extends StatefulWidget {
  /// Creates a synchronized progress indicator scope wrapping [child].
  const SynchronizedProgressIndicatorScope({required this.child, super.key});

  /// The subtree containing progress indicators to synchronize.
  final Widget child;

  @override
  State<SynchronizedProgressIndicatorScope> createState() =>
      _SynchronizedProgressIndicatorScopeState();
}

class _SynchronizedProgressIndicatorScopeState
    extends State<SynchronizedProgressIndicatorScope>
    with SingleTickerProviderStateMixin {
  late final _AutoStartingProgressController _controller;

  @override
  void initState() {
    super.initState();
    _controller = _AutoStartingProgressController(
      vsync: this,
      duration: CircularProgressIndicator.defaultAnimationDuration,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentTheme = ProgressIndicatorTheme.of(context);
    return ProgressIndicatorTheme(
      data: currentTheme.copyWith(controller: _controller),
      child: widget.child,
    );
  }
}
