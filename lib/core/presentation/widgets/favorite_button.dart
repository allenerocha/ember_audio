// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:math' as math;

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';

/// Interactive Favorite Button that plays the Lottie favorite animation
/// when toggled to the favorited state.
class FavoriteButton extends StatefulWidget {
  /// Creates the favorite button.
  const FavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onToggle,
    this.size = 24.0,
    this.color,
    this.unselectedColor,
    this.tooltip,
    this.padding = const EdgeInsets.all(8.0),
  });

  /// Whether the track/item is currently a favorite.
  final bool isFavorite;

  /// Callback when user taps to toggle favorite state.
  final VoidCallback onToggle;

  /// Icon / Lottie animation size.
  final double size;

  /// Active favorite color. If null, defaults to `Theme.of(context).colorScheme.primary`.
  final Color? color;

  /// Unselected color. If null, defaults to theme icon color or onSurface with opacity.
  final Color? unselectedColor;

  /// Optional accessibility tooltip.
  final String? tooltip;

  /// Padding around the button.
  final EdgeInsetsGeometry padding;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isPlayingAnimation = false;

  @override
  void initState() {
    super.initState();
    // favorite.json is 28 frames at 20fps = 1400ms duration
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) {
          setState(() {
            _isPlayingAnimation = false;
          });
        }
      }
    });
  }

  @override
  void didUpdateWidget(covariant FavoriteButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // When unfavorited (e.g. from another surface or changing to an unfavorited track),
    // cancel any currently running burst animation.
    // Note: Transitioning into favorited state must NOT play the animation here;
    // the burst animation only plays when the user explicitly taps the button (_handleTap).
    if (oldWidget.isFavorite && !widget.isFavorite && _isPlayingAnimation) {
      setState(() {
        _isPlayingAnimation = false;
      });
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _playAnimation() {
    setState(() {
      _isPlayingAnimation = true;
    });
    _controller.reset();
    _controller.forward();
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    if (!widget.isFavorite && !MediaQuery.disableAnimationsOf(context)) {
      _playAnimation();
    }
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final primaryColor = widget.color ?? theme.colorScheme.primary;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final resolvedTooltip =
        widget.tooltip ??
        (widget.isFavorite
            ? (l10n?.removeFromFavorites ?? 'Remove from Favorites')
            : (l10n?.favorite ?? 'Favorite'));

    final Widget iconWidget;
    if (_isPlayingAnimation && !reduceMotion) {
      // Scale Lottie widget slightly larger so the heart matches the 24dp bounds exactly
      // (as favorite.json has particle bursts that extend to the 48x48 viewport edges).
      iconWidget = ExcludeSemantics(
        child: SizedBox(
          width: widget.size * 1.6,
          height: widget.size * 1.6,
          child: Lottie.asset(
            AppAssets.animatedFavorite,
            animate: !reduceMotion,
            controller: _controller,
            fit: BoxFit.contain,
            onLoaded: (composition) {
              _controller.duration = composition.duration;
              if (_isPlayingAnimation && !_controller.isAnimating) {
                _controller.forward();
              }
            },
            delegates: LottieDelegates(
              values: [
                ValueDelegate.color(const ['**'], value: primaryColor),
                ValueDelegate.strokeColor(const ['**'], value: primaryColor),
              ],
            ),
          ),
        ),
      );
    } else {
      iconWidget = SvgPicture.asset(
        widget.isFavorite ? AppAssets.heartFilled : AppAssets.heartOutline,
        width: widget.size,
        height: widget.size,
        excludeFromSemantics: true,
        colorFilter: ColorFilter.mode(
          widget.isFavorite
              ? primaryColor
              : (widget.unselectedColor ??
                    theme.iconTheme.color ??
                    primaryColor),
          BlendMode.srcIn,
        ),
      );
    }

    final button = Semantics(
      container: true,
      toggled: widget.isFavorite,
      child: IconButton(
        tooltip: resolvedTooltip,
        padding: widget.padding,
        constraints: BoxConstraints(
          minWidth: math.max(kMinInteractiveDimension, widget.size + 16),
          minHeight: math.max(kMinInteractiveDimension, widget.size + 16),
        ),
        icon: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Center(child: iconWidget),
        ),
        onPressed: _handleTap,
      ),
    );

    return button;
  }
}
