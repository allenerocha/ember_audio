// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:showcaseview/showcaseview.dart';

/// Screen-level wrapper managing [ShowCaseWidget] lifecycle, automatic
/// once-only triggering, and persistence via [ShowcaseService].
class AppShowcaseWrapper extends StatefulWidget {
  /// Creates an [AppShowcaseWrapper].
  const AppShowcaseWrapper({
    super.key,
    required this.pageKey,
    required this.showcaseKeys,
    required this.builder,
    this.autoStart = true,
    this.delay = const Duration(milliseconds: 400),
  });

  /// Identifier for the page tour in [ShowcaseService].
  final String pageKey;

  /// Ordered list of showcase targets to highlight on this page.
  final List<GlobalKey> showcaseKeys;

  /// Page builder providing the child widget tree.
  final Widget Function(BuildContext showcaseContext) builder;

  /// Whether to automatically start the showcase on initial page load if unseen.
  final bool autoStart;

  /// Initial delay before starting the tour to allow route transitions to complete.
  final Duration delay;

  @override
  State<AppShowcaseWrapper> createState() => _AppShowcaseWrapperState();
}

class _AppShowcaseWrapperState extends State<AppShowcaseWrapper> {
  Timer? _startTimer;
  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.valuesOf(context).enabled) {
      _startTimer?.cancel();
      if (_showcaseService != null &&
          !_showcaseService!.hasSeen(widget.pageKey)) {
        _hasStarted = false;
      }
    }
    _checkAndScheduleShowcase();
  }

  @override
  void didUpdateWidget(AppShowcaseWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageKey != widget.pageKey) {
      _startTimer?.cancel();
      _hasStarted = false;
      _checkAndScheduleShowcase();
    } else if (!oldWidget.autoStart && widget.autoStart) {
      _checkAndScheduleShowcase();
    } else if (oldWidget.autoStart && !widget.autoStart) {
      _startTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    super.dispose();
  }

  ShowcaseService? get _showcaseService {
    try {
      if (getIt.isRegistered<ShowcaseService>()) {
        return getIt<ShowcaseService>();
      }
    } catch (_) {}
    return null;
  }

  void _markSeen() {
    _showcaseService?.markSeen(widget.pageKey);
  }

  void _checkAndScheduleShowcase() {
    if (!widget.autoStart || widget.showcaseKeys.isEmpty || _hasStarted) return;
    if (!mounted || !TickerMode.valuesOf(context).enabled) return;

    final service = _showcaseService;
    if (service == null || service.hasSeen(widget.pageKey)) return;

    _hasStarted = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !TickerMode.valuesOf(context).enabled ||
          !widget.autoStart) {
        _hasStarted = false;
        return;
      }
      _startTimer?.cancel();
      _startTimer = Timer(widget.delay, () {
        if (!mounted ||
            !TickerMode.valuesOf(context).enabled ||
            !widget.autoStart) {
          _hasStarted = false;
          return;
        }
        try {
          if (ShowcaseView.get().isShowcaseRunning) {
            _hasStarted = false;
            _startTimer = Timer(
              const Duration(milliseconds: 500),
              _checkAndScheduleShowcase,
            );
            return;
          }
        } catch (_) {}
        try {
          _markSeen();
          ShowcaseView.get().startShowCase(widget.showcaseKeys);
        } catch (_) {}
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return ShowCaseWidget(
      onFinish: _markSeen,
      builder: (showcaseContext) => widget.builder(showcaseContext),
    );
  }
}
