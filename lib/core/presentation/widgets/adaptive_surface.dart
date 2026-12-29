// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:math' as math;

import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    hide GlassButton, GlassButtonStyle;

/// Renders either an iOS Liquid Glass surface (translucency, backdrop refraction/blur, specular highlights)
/// or a Google Material 3 surface (tonal elevation container) depending on host platform or override.
class AdaptiveSurface extends StatelessWidget {
  /// Creates an adaptive surface.
  const AdaptiveSurface({
    super.key,
    required this.child,
    this.styleOverride,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.blurSigma,
    this.border,
    this.color,
    this.padding,
    this.margin,
    this.clipBehavior = Clip.antiAlias,
    this.elevation,
    this.shadowColor,
    this.useOwnLayer = true,
  });

  /// The widget below this surface in the tree.
  final Widget child;

  /// Optional override to force [SurfaceStyle.liquidGlass] or [SurfaceStyle.material3].
  final SurfaceStyle? styleOverride;

  /// Corner radius for the surface.
  final BorderRadius borderRadius;

  /// Blur intensity (sigma) when rendering Liquid Glass.
  final double? blurSigma;

  /// Explicit border override. If null in Liquid Glass mode, specular highlight shader is applied.
  final BoxBorder? border;

  /// Background color tint. If null, resolves from [ColorScheme.surfaceContainerHigh] (M3)
  /// or tinted translucent surface (Liquid Glass).
  final Color? color;

  /// Optional padding inside the surface.
  final EdgeInsetsGeometry? padding;

  /// Optional outer margin.
  final EdgeInsetsGeometry? margin;

  /// Clip behavior.
  final Clip clipBehavior;

  /// Elevation shadow.
  final double? elevation;

  /// Color of elevation shadow.
  final Color? shadowColor;

  /// Whether this glass surface creates its own rendering layer (true, high-DPI standalone)
  /// or shares an ancestor layer (false, grouped mode).
  final bool useOwnLayer;

  /// Whether Liquid Glass styling is active for this context.
  static bool isGlassActive(BuildContext context, {SurfaceStyle? override}) {
    if (override == SurfaceStyle.liquidGlass) return true;
    if (override == SurfaceStyle.material3) return false;
    final platform = Theme.of(context).platform;
    return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
  }

  @override
  Widget build(BuildContext context) {
    final useGlass = isGlassActive(context, override: styleOverride);

    if (useGlass) {
      return _buildLiquidGlass(context);
    }
    return _buildMaterial3(context);
  }

  LiquidShape _resolveShape(
    BorderRadius radius, {
    BorderSide side = BorderSide.none,
  }) {
    final tl = radius.topLeft.x;
    final tr = radius.topRight.x;
    final bl = radius.bottomLeft.x;
    final br = radius.bottomRight.x;

    if (tl == tr && bl == br) {
      if (tl == bl) {
        return LiquidRoundedSuperellipse(borderRadius: tl, side: side);
      } else {
        return LiquidVerticalRoundedSuperellipse(
          topRadius: tl,
          bottomRadius: bl,
          side: side,
        );
      }
    }

    final top = math.max(tl, tr);
    final bottom = math.max(bl, br);
    if (top == bottom) {
      return LiquidRoundedSuperellipse(borderRadius: top, side: side);
    }
    return LiquidVerticalRoundedSuperellipse(
      topRadius: top,
      bottomRadius: bottom,
      side: side,
    );
  }

  Widget _buildLiquidGlass(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final glassExt = theme.extension<AppGlassExtension>();

    final sigma = blurSigma ?? 3.0;
    final opacity = glassExt?.glassOpacity ?? (isDark ? 0.28 : 0.40);

    final resolvedColor =
        color ??
        (isDark
            ? Color.alphaBlend(
                Colors.white.withValues(alpha: 0.08),
                theme.colorScheme.surface.withValues(alpha: opacity),
              )
            : Colors.white.withValues(alpha: opacity));

    final resolvedSide = border is Border && (border! as Border).isUniform
        ? (border! as Border).top
        : BorderSide.none;

    final shadowList = (elevation != null && elevation! > 0)
        ? [
            BoxShadow(
              color: (shadowColor ?? Colors.black).withValues(
                alpha: isDark ? 0.20 : 0.08,
              ),
              blurRadius: elevation! * 2.5,
              offset: Offset(0, elevation! / 2),
            ),
          ]
        : null;

    final shape = _resolveShape(borderRadius, side: resolvedSide);

    final liquidSettings = LiquidGlassSettings(
      thickness: 30,
      blur: sigma,
      glassColor: resolvedColor,
      refractiveIndex: 1.59,
      chromaticAberration: 0.3,
      lightIntensity: 0.6,
      saturation: 0.7,
      ambientStrength: 1.0,
      lightAngle: 0.75 * math.pi,
      shadowElevation: elevation ?? 0.0,
      shadow: shadowList,
    );

    Widget content = child;
    if (border != null &&
        !(border is Border && (border! as Border).isUniform)) {
      content = DecoratedBox(
        decoration: BoxDecoration(borderRadius: borderRadius, border: border),
        child: content,
      );
    }

    return GlassContainer(
      useOwnLayer: useOwnLayer,
      quality: GlassQuality.premium,
      shape: shape,
      clipBehavior: clipBehavior,
      padding: padding,
      margin: margin,
      settings: liquidSettings,
      child: content,
    );
  }

  Widget _buildMaterial3(BuildContext context) {
    final theme = Theme.of(context);
    final resolvedColor = color ?? theme.colorScheme.surfaceContainerHigh;

    Widget surface = Material(
      color: resolvedColor,
      borderRadius: borderRadius,
      clipBehavior: clipBehavior,
      elevation: elevation ?? 0.0,
      shadowColor: shadowColor,
      child: Container(
        padding: padding,
        decoration: border != null
            ? BoxDecoration(borderRadius: borderRadius, border: border)
            : null,
        child: child,
      ),
    );

    if (margin != null) {
      surface = Padding(padding: margin!, child: surface);
    }

    return surface;
  }
}
