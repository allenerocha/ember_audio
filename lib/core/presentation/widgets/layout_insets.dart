// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:material_ui/material_ui.dart';

import 'package:ember_audio/core/presentation/widgets/adaptive_surface.dart';
import 'package:ember_audio/core/theme/app_theme.dart';

/// Centralized utility for calculating bottom clearance in scrollable views
/// to ensure items can scroll completely clear of the floating navigation bar
/// and Now Playing mini player.
class AppBottomSpacing {
  const AppBottomSpacing._();

  /// Computes the bottom clearance needed so scrollable content
  /// can scroll completely clear of the floating navigation bar and mini player.
  ///
  /// - [context]: Build context to determine screen dimensions, platform, and theme density.
  /// - [hasActiveTrack]: Whether a track is currently active/playing in PlayerBloc.
  /// - [hasNavBar]: Whether the bottom navigation bar is present (defaults to `true`).
  /// - [extraPadding]: Additional breathing room below the last item (defaults to `16.0`).
  static double of(
    BuildContext context, {
    required bool hasActiveTrack,
    bool hasNavBar = true,
    double extraPadding = 16.0,
  }) {
    final mediaQuery = MediaQuery.of(context);
    final isLandscape = mediaQuery.orientation == Orientation.landscape;
    final isGlass = AdaptiveSurface.isGlassActive(context);
    final scaledExtra = context.scaledSpacing(extraPadding);

    // In landscape mode, navigation is via NavigationRail on the leading edge.
    if (isLandscape) {
      final miniPlayerHeight = hasActiveTrack ? (isGlass ? 80.0 : 68.0) : 0.0;
      final bottomInset = mediaQuery.padding.bottom;
      return miniPlayerHeight + bottomInset + scaledExtra;
    }

    // In portrait mode:
    // 1. Navigation bar vertical footprint:
    final double navBarHeight;
    if (!hasNavBar) {
      navBarHeight = mediaQuery.viewPadding.bottom > 0
          ? mediaQuery.viewPadding.bottom
          : mediaQuery.padding.bottom;
    } else if (isGlass) {
      // Liquid Glass navigation bar is 64.0pt high with 20.0pt bottom margin
      // on devices with home indicator, or 12.0pt on devices without.
      final hasBottomSafeArea =
          mediaQuery.padding.bottom > 0 || mediaQuery.viewPadding.bottom > 0;
      final navBarBottomMargin = hasBottomSafeArea ? 20.0 : 12.0;
      navBarHeight = 64.0 + navBarBottomMargin;
    } else {
      // Material 3 NavigationBar is 80.0pt high + device bottom padding.
      // When inside Scaffold(extendBody: true), mediaQuery.padding.bottom already
      // includes the 80.0pt navigation bar. To avoid double-counting the 80.0pt bar,
      // we extract the true system bottom padding.
      final systemBottomPadding = mediaQuery.viewPadding.bottom > 0
          ? mediaQuery.viewPadding.bottom
          : (mediaQuery.padding.bottom >= 80.0
                ? mediaQuery.padding.bottom - 80.0
                : mediaQuery.padding.bottom);
      navBarHeight = 80.0 + systemBottomPadding;
    }

    // 2. Mini player vertical footprint:
    final double miniPlayerHeight;
    if (!hasActiveTrack) {
      miniPlayerHeight = 0.0;
    } else if (isGlass) {
      // Liquid Glass mini player card is 72.0pt high with 8.0pt bottom margin.
      miniPlayerHeight = 80.0;
    } else {
      // Material 3 mini player is 68.0pt high.
      miniPlayerHeight = 68.0;
    }

    return navBarHeight + miniPlayerHeight + scaledExtra;
  }
}

/// Convenience extension on [BuildContext] for bottom spacing.
extension AppBottomSpacingContextX on BuildContext {
  /// Computes the bottom clearance needed so scrollable content
  /// can scroll completely clear of the floating navigation bar and mini player.
  double bottomBarSpacing({
    required bool hasActiveTrack,
    bool hasNavBar = true,
    double extraPadding = 16.0,
  }) {
    return AppBottomSpacing.of(
      this,
      hasActiveTrack: hasActiveTrack,
      hasNavBar: hasNavBar,
      extraPadding: extraPadding,
    );
  }
}
