// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'package:material_ui/material_ui.dart';

/// A widget that displays its [child] for [visibleDuration], then smoothly
/// fades it out to opacity 0.0 over [fadeDuration].
class FadeWidget extends StatefulWidget {
  /// Creates a widget that fades its child after a delay.
  const FadeWidget({
    super.key,
    required this.child,
    this.visibleDuration = const Duration(seconds: 5),
    this.fadeDuration = const Duration(seconds: 1),
    this.curve = Curves.easeInOut,
    this.resetKey,
  });

  /// The widget below this widget in the tree.
  final Widget child;

  /// How long the widget stays fully visible before fading begins.
  final Duration visibleDuration;

  /// The duration of the fade-out animation.
  final Duration fadeDuration;

  /// The animation curve used for fading.
  final Curve curve;

  /// Optional value that resets the visibility timer whenever it changes.
  final Object? resetKey;

  @override
  State<FadeWidget> createState() => _FadeWidgetState();
}

class _FadeWidgetState extends State<FadeWidget> {
  double _opacity = 1.0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant FadeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.resetKey != null && widget.resetKey != oldWidget.resetKey) ||
        widget.visibleDuration != oldWidget.visibleDuration) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    if (_opacity != 1.0) {
      setState(() {
        _opacity = 1.0;
      });
    }
    _timer = Timer(widget.visibleDuration, () {
      if (mounted) {
        setState(() {
          _opacity = 0.0;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: _opacity == 0.0,
      child: AnimatedOpacity(
        opacity: _opacity,
        duration: widget.fadeDuration,
        curve: widget.curve,
        child: widget.child,
      ),
    );
  }
}
