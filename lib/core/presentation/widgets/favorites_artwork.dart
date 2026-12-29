// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Distinctive visual artwork component for the Favorites system playlist.
class FavoritesArtwork extends StatelessWidget {
  /// Creates the favorites artwork.
  const FavoritesArtwork({
    super.key,
    this.size,
    this.borderRadius,
    this.isCircle = false,
    this.iconSize,
  });

  /// Overall size of the artwork square (width and height).
  final double? size;

  /// Corner radius when not a circle. Defaults to 8.
  final BorderRadius? borderRadius;

  /// Whether to render inside a circular clip.
  final bool isCircle;

  /// Center icon size. Defaults to half the size or 32.
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final effectiveSize = size ?? 56.0;
    final effectiveIconSize = iconSize ?? (effectiveSize * 0.5);

    Widget box = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF3366), Color(0xFFFF6584), Color(0xFFE0245E)],
        ),
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle
            ? null
            : (borderRadius ?? BorderRadius.circular(8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF3366).withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: SvgPicture.asset(
          AppAssets.heartFilled,
          width: effectiveIconSize,
          height: effectiveIconSize,
          colorFilter: ColorFilter.mode(
            Theme.of(context).colorScheme.primary,
            BlendMode.srcIn,
          ),
        ),
      ),
    );

    return box;
  }
}
