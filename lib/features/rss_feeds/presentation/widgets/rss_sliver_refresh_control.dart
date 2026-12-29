// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:math' as math;

import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Sliver pull-to-refresh control for RSS feeds showing the refresh icon
/// and "Pull down to refresh the feed" text above the icon.
class RssSliverRefreshControl extends StatelessWidget {
  /// Creates the RSS pull-to-refresh control sliver.
  const RssSliverRefreshControl({
    super.key,
    required this.onRefresh,
    this.refreshTriggerPullDistance = 80.0,
    this.refreshIndicatorExtent = 68.0,
    this.customText,
  });

  /// Asynchronous callback invoked when refresh is triggered.
  final Future<void> Function() onRefresh;

  /// Drag distance in logical pixels needed to trigger refresh.
  final double refreshTriggerPullDistance;

  /// Height extent occupied by the indicator while refreshing.
  final double refreshIndicatorExtent;

  /// Optional text override for "Pull down to refresh the feed".
  final String? customText;

  @override
  Widget build(BuildContext context) {
    return CupertinoSliverRefreshControl(
      refreshTriggerPullDistance: refreshTriggerPullDistance,
      refreshIndicatorExtent: refreshIndicatorExtent,
      onRefresh: onRefresh,
      builder:
          (
            context,
            refreshState,
            pulledExtent,
            refreshTriggerPullDistance,
            refreshIndicatorExtent,
          ) {
            return RssPullRefreshHeader(
              refreshState: refreshState,
              pulledExtent: pulledExtent,
              refreshTriggerPullDistance: refreshTriggerPullDistance,
              refreshIndicatorExtent: refreshIndicatorExtent,
              customText: customText,
            );
          },
    );
  }
}

/// Visual header displayed during pull-to-refresh gestures and loading states.
class RssPullRefreshHeader extends StatefulWidget {
  /// Creates the pull-to-refresh header visual component.
  const RssPullRefreshHeader({
    super.key,
    required this.refreshState,
    required this.pulledExtent,
    required this.refreshTriggerPullDistance,
    required this.refreshIndicatorExtent,
    this.customText,
  });

  /// Current state of the refresh control gesture or execution.
  final RefreshIndicatorMode refreshState;

  /// Extent in logical pixels by which the user has pulled down the scroll view.
  final double pulledExtent;

  /// Drag distance needed to trigger refresh.
  final double refreshTriggerPullDistance;

  /// Height extent occupied by the indicator while active.
  final double refreshIndicatorExtent;

  /// Optional text override for the header message.
  final String? customText;

  @override
  State<RssPullRefreshHeader> createState() => _RssPullRefreshHeaderState();
}

class _RssPullRefreshHeaderState extends State<RssPullRefreshHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.refreshState == RefreshIndicatorMode.refresh) {
      _spinController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant RssPullRefreshHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshState == RefreshIndicatorMode.refresh &&
        !_spinController.isAnimating) {
      _spinController.repeat();
    } else if (widget.refreshState != RefreshIndicatorMode.refresh &&
        _spinController.isAnimating) {
      _spinController.stop();
      _spinController.reset();
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.pulledExtent <= 0 &&
        widget.refreshState == RefreshIndicatorMode.inactive) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final progress = (widget.pulledExtent / widget.refreshTriggerPullDistance)
        .clamp(0.0, 1.0);
    final opacity =
        (widget.pulledExtent / (widget.refreshIndicatorExtent * 0.5)).clamp(
          0.0,
          1.0,
        );

    final isRefreshing = widget.refreshState == RefreshIndicatorMode.refresh;
    final text = widget.customText ?? l10n.pullDownToRefreshFeed;

    return Container(
      key: const ValueKey('rss_pull_refresh_header'),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.center,
          minHeight: 0,
          maxHeight: widget.refreshIndicatorExtent,
          child: Opacity(
            opacity: opacity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  text,
                  key: const ValueKey('rss_refresh_text'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                if (isRefreshing)
                  RotationTransition(
                    turns: _spinController,
                    child: Icon(
                      Icons.refresh,
                      key: const ValueKey('rss_refresh_icon'),
                      size: 22,
                      color: theme.colorScheme.primary,
                    ),
                  )
                else
                  Transform.rotate(
                    angle: progress * 2 * math.pi,
                    child: Icon(
                      Icons.refresh,
                      key: const ValueKey('rss_refresh_icon'),
                      size: 22,
                      color: theme.colorScheme.primary.withValues(
                        alpha: 0.5 + (0.5 * progress),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
