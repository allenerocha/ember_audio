// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;
import 'package:ember_audio/core/domain/enums.dart';
import 'package:flutter/foundation.dart';
import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:material_ui/material_ui.dart';

/// Resolved color tokens for a named [AppThemeScheme].
class AppThemePalette {
  /// Creates a palette.
  const AppThemePalette({
    required this.scheme,
    required this.displayName,
    required this.brightness,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.background,
    required this.surface,
    required this.onSurface,
    required this.error,
  });

  /// Scheme identifier.
  final AppThemeScheme scheme;

  /// User-facing name.
  final String displayName;

  /// Material brightness for this palette.
  final Brightness brightness;

  /// Primary brand color.
  final Color primary;

  /// Secondary color.
  final Color secondary;

  /// Accent / tertiary color.
  final Color accent;

  /// Scaffold background.
  final Color background;

  /// Elevated surface.
  final Color surface;

  /// Default text/icon on surface.
  final Color onSurface;

  /// Error color.
  final Color error;

  /// ARGB hex for [primary] (native surfaces).
  String get primaryHex => _toHex(primary);

  /// ARGB hex for [secondary].
  String get secondaryHex => _toHex(secondary);

  /// ARGB hex for [accent].
  String get accentHex => _toHex(accent);

  /// ARGB hex for [background].
  String get backgroundHex => _toHex(background);

  /// ARGB hex for [surface].
  String get surfaceHex => _toHex(surface);

  /// ARGB hex for [onSurface].
  String get onSurfaceHex => _toHex(onSurface);

  static String _toHex(Color color) {
    final value = color.toARGB32();
    return '#${value.toRadixString(16).padLeft(8, '0').toUpperCase()}';
  }

  /// Returns the palette for [scheme].
  static AppThemePalette of(AppThemeScheme scheme) =>
      _palettes[scheme] ?? _palettes[AppThemeScheme.ember]!;

  /// Explicit display order decoupled from [AppThemeScheme.values] so
  /// persisted `intEnum` database indices remain stable when inserting themes.
  static const List<AppThemeScheme> _displayOrder = [
    .ember,
    .pulse,
    .dracula,
    .synthwave,
    .aqua,
    .monokai,
    .nightOwl,
    .vim,
    .nord,
    .solarizedDark,
    .gruvbox,
    .tokyoNight,
    .catppuccin,
    .coffee,
    .ruby,
    .amethyst,
    .sapphire,
    .emerald,
    .dynamic,
  ];

  /// All selectable schemes in display order.
  static List<AppThemePalette> get all =>
      _displayOrder.map(of).toList(growable: false);

  static final Map<AppThemeScheme, AppThemePalette> _palettes = {
    .dynamic: const AppThemePalette(
      scheme: .dynamic,
      displayName: 'Dynamic (Album Art)',
      brightness: Brightness.dark,
      primary: Color(0xFF0D9488),
      secondary: Color(0xFF0F766E),
      accent: Color(0xFFF59E0B),
      background: Color(0xFF0F172A),
      surface: Color(0xFF1E293B),
      onSurface: Color(0xFFF8FAFC),
      error: Color(0xFFDC2626),
    ),
    .ember: const AppThemePalette(
      scheme: .ember,
      displayName: 'Ember',
      brightness: Brightness.dark,
      primary: Color(0xFFF97316),
      secondary: Color(0xFFEA580C),
      accent: Color(0xFFF59E0B),
      background: Color(0xFF120E0C),
      surface: Color(0xFF1C1614),
      onSurface: Color(0xFFFDF8F6),
      error: Color(0xFFDC2626),
    ),
    .pulse: const AppThemePalette(
      scheme: .pulse,
      displayName: 'Pulse',
      brightness: Brightness.dark,
      primary: Color(0xFF0D9488),
      secondary: Color(0xFF0F766E),
      accent: Color(0xFFF59E0B),
      background: Color(0xFF0F172A),
      surface: Color(0xFF1E293B),
      onSurface: Color(0xFFF8FAFC),
      error: Color(0xFFDC2626),
    ),
    .dracula: const AppThemePalette(
      scheme: .dracula,
      displayName: 'Dracula',
      brightness: Brightness.dark,
      primary: Color(0xFFBD93F9),
      secondary: Color(0xFFFF79C6),
      accent: Color(0xFF50FA7B),
      background: Color(0xFF282A36),
      surface: Color(0xFF44475A),
      onSurface: Color(0xFFF8F8F2),
      error: Color(0xFFFF5555),
    ),
    .synthwave: const AppThemePalette(
      scheme: .synthwave,
      displayName: 'Synthwave',
      brightness: Brightness.dark,
      primary: Color(0xFFFF7EDB),
      secondary: Color(0xFF36F9F6),
      accent: Color(0xFFF97E72),
      background: Color(0xFF2A2139),
      surface: Color(0xFF241B2F),
      onSurface: Color(0xFFF8F8F2),
      error: Color(0xFFFE4450),
    ),
    .aqua: const AppThemePalette(
      scheme: .aqua,
      displayName: 'Aqua',
      brightness: Brightness.light,
      primary: Color(0xFF0891B2),
      secondary: Color(0xFF0E7490),
      accent: Color(0xFF06B6D4),
      background: Color(0xFFECFEFF),
      surface: Color(0xFFCFFAFE),
      onSurface: Color(0xFF164E63),
      error: Color(0xFFDC2626),
    ),
    .monokai: const AppThemePalette(
      scheme: .monokai,
      displayName: 'Monokai',
      brightness: Brightness.dark,
      primary: Color(0xFFA6E22E),
      secondary: Color(0xFF66D9EF),
      accent: Color(0xFFF92672),
      background: Color(0xFF272822),
      surface: Color(0xFF3E3D32),
      onSurface: Color(0xFFF8F8F2),
      error: Color(0xFFF92672),
    ),
    .nightOwl: const AppThemePalette(
      scheme: .nightOwl,
      displayName: 'Night Owl',
      brightness: Brightness.dark,
      primary: Color(0xFF82AAFF),
      secondary: Color(0xFFC792EA),
      accent: Color(0xFF7FDBCA),
      background: Color(0xFF011627),
      surface: Color(0xFF0B2942),
      onSurface: Color(0xFFD6DEEB),
      error: Color(0xFFEF5350),
    ),
    .vim: const AppThemePalette(
      scheme: .vim,
      displayName: 'Vim',
      brightness: Brightness.dark,
      primary: Color(0xFF00FF00),
      secondary: Color(0xFF00AAAA),
      accent: Color(0xFFFFFF00),
      background: Color(0xFF000000),
      surface: Color(0xFF1C1C1C),
      onSurface: Color(0xFF00FF00),
      error: Color(0xFFFF0000),
    ),
    .nord: const AppThemePalette(
      scheme: .nord,
      displayName: 'Nord',
      brightness: Brightness.dark,
      primary: Color(0xFF88C0D0),
      secondary: Color(0xFF81A1C1),
      accent: Color(0xFFA3BE8C),
      background: Color(0xFF2E3440),
      surface: Color(0xFF3B4252),
      onSurface: Color(0xFFECEFF4),
      error: Color(0xFFBF616A),
    ),
    .solarizedDark: const AppThemePalette(
      scheme: .solarizedDark,
      displayName: 'Solarized Dark',
      brightness: Brightness.dark,
      primary: Color(0xFF268BD2),
      secondary: Color(0xFF2AA198),
      accent: Color(0xFFB58900),
      background: Color(0xFF002B36),
      surface: Color(0xFF073642),
      onSurface: Color(0xFF93A1A1),
      error: Color(0xFFDC322F),
    ),
    .gruvbox: const AppThemePalette(
      scheme: .gruvbox,
      displayName: 'Gruvbox',
      brightness: Brightness.dark,
      primary: Color(0xFFFABD2F),
      secondary: Color(0xFFFE8019),
      accent: Color(0xFFB8BB26),
      background: Color(0xFF282828),
      surface: Color(0xFF3C3836),
      onSurface: Color(0xFFEBDBB2),
      error: Color(0xFFFB4934),
    ),
    .tokyoNight: const AppThemePalette(
      scheme: .tokyoNight,
      displayName: 'Tokyo Night',
      brightness: Brightness.dark,
      primary: Color(0xFF7AA2F7),
      secondary: Color(0xFFBB9AF7),
      accent: Color(0xFF9ECE6A),
      background: Color(0xFF1A1B26),
      surface: Color(0xFF24283B),
      onSurface: Color(0xFFC0CAF5),
      error: Color(0xFFF7768E),
    ),
    .catppuccin: const AppThemePalette(
      scheme: .catppuccin,
      displayName: 'Catppuccin',
      brightness: Brightness.dark,
      primary: Color(0xFFCBA6F7),
      secondary: Color(0xFFF5C2E7),
      accent: Color(0xFFA6E3A1),
      background: Color(0xFF1E1E2E),
      surface: Color(0xFF313244),
      onSurface: Color(0xFFCDD6F4),
      error: Color(0xFFF38BA8),
    ),
    .coffee: const AppThemePalette(
      scheme: .coffee,
      displayName: 'Coffee',
      brightness: Brightness.dark,
      primary: Color(0xFFC0FFEE),
      secondary: Color(0xFF7CE8CA),
      accent: Color(0xFFE6C39C),
      background: Color(0xFF111A18),
      surface: Color(0xFF1A2825),
      onSurface: Color(0xFFECFDF7),
      error: Color(0xFFDC2626),
    ),
    .ruby: const AppThemePalette(
      scheme: .ruby,
      displayName: 'Ruby',
      brightness: Brightness.dark,
      primary: Color(0xFFE53935),
      secondary: Color(0xFFBA1319),
      accent: Color(0xFFFF7043),
      background: Color(0xFF000000),
      surface: Color(0xFF0A0505),
      onSurface: Color(0xFFE0E0E0),
      error: Color(0xFFEF4444),
    ),
    .amethyst: const AppThemePalette(
      scheme: .amethyst,
      displayName: 'Amethyst',
      brightness: Brightness.dark,
      primary: Color(0xFFA78BFA),
      secondary: Color(0xFF8B5CF6),
      accent: Color(0xFFF472B6),
      background: Color(0xFF000000),
      surface: Color(0xFF0A0A0A),
      onSurface: Color(0xFFE2E8F0),
      error: Color(0xFFEF4444),
    ),
    .sapphire: const AppThemePalette(
      scheme: .sapphire,
      displayName: 'Sapphire',
      brightness: Brightness.dark,
      primary: Color(0xFF60A5FA),
      secondary: Color(0xFF3B82F6),
      accent: Color(0xFF22D3EE),
      background: Color(0xFF000000),
      surface: Color(0xFF09090B),
      onSurface: Color(0xFFE2E8F0),
      error: Color(0xFFEF4444),
    ),
    .emerald: const AppThemePalette(
      scheme: .emerald,
      displayName: 'Emerald',
      brightness: Brightness.dark,
      primary: Color(0xFF22C55E),
      secondary: Color(0xFF15803D),
      accent: Color(0xFF2E7D32),
      background: Color(0xFF000000),
      surface: Color(0xFF050A05),
      onSurface: Color(0xFFE0E0E0),
      error: Color(0xFFEF4444),
    ),
  };
}

/// Builds Material 3 [ThemeData] from named palettes.
abstract final class AppTheme {
  static const Color _darkOnColor = Color(0xFF0F172A);

  static double _linearizeChannel(double channel) {
    return channel <= 0.04045
        ? channel / 12.92
        : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }

  static double _relativeLuminance(Color color) {
    final r = _linearizeChannel(color.r);
    final g = _linearizeChannel(color.g);
    final b = _linearizeChannel(color.b);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  /// Computes the WCAG 2.x relative-luminance contrast ratio between [a] and [b].
  @visibleForTesting
  static double contrastRatio(Color a, Color b) => _contrastRatio(a, b);

  static double _contrastRatio(Color a, Color b) {
    final l1 = _relativeLuminance(a);
    final l2 = _relativeLuminance(b);
    final lighter = math.max(l1, l2);
    final darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  static Color _contrastingOnColor(
    Color bg, {
    Color darkOnColor = _darkOnColor,
  }) {
    final darkRatio = _contrastRatio(darkOnColor, bg);
    final lightRatio = _contrastRatio(Colors.white, bg);
    return darkRatio >= lightRatio ? darkOnColor : Colors.white;
  }

  /// Preserves [color]'s exact HCT hue while stepping tone until both contrast
  /// against [surface] (and optional [background]) and contrast with its
  /// contrasting foreground meet [minRatio].
  static Color _resolveAccessibleAccent(
    Color color, {
    required Color surface,
    Color? background,
    required Brightness brightness,
    double minRatio = 4.5,
    Color darkOnColor = _darkOnColor,
  }) {
    bool passes(Color candidate) {
      final onCandidate = _contrastingOnColor(
        candidate,
        darkOnColor: darkOnColor,
      );
      final meetsSurface = _contrastRatio(candidate, surface) >= minRatio;
      final meetsBackground =
          background == null ||
          _contrastRatio(candidate, background) >= minRatio;
      return meetsSurface &&
          meetsBackground &&
          _contrastRatio(onCandidate, candidate) >= minRatio;
    }

    if (passes(color)) {
      return color;
    }

    final hct = Hct.fromInt(color.toARGB32());
    // Step away from the surface luminance (lighter on dark surfaces, darker on light).
    final isDarkSurface = _relativeLuminance(surface) < 0.5;
    final primaryStep = isDarkSurface ? 2.0 : -2.0;

    Color? search(double step) {
      var tone = hct.tone;
      while (true) {
        tone = (tone + step).clamp(0.0, 100.0);
        final candidate = Color(Hct.from(hct.hue, hct.chroma, tone).toInt());
        if (passes(candidate)) {
          return candidate;
        }
        if (tone <= 0.0 || tone >= 100.0) {
          return null;
        }
      }
    }

    return search(primaryStep) ??
        search(-primaryStep) ??
        (brightness == Brightness.dark ? Colors.white : darkOnColor);
  }

  /// Resolves [VisualDensity] from [AppDensity].
  static VisualDensity visualDensityFor(AppDensity density) {
    return switch (density) {
      .spacious => const VisualDensity(horizontal: 1.0, vertical: 1.0),
      .normal => VisualDensity.standard,
      .compact => VisualDensity.compact,
    };
  }

  /// Theme for [scheme], optionally forcing [brightnessOverride] and [density].
  static ThemeData forScheme(
    AppThemeScheme scheme, {
    Brightness? brightnessOverride,
    AppDensity density = .normal,
  }) {
    return fromPalette(
      AppThemePalette.of(scheme),
      brightnessOverride: brightnessOverride,
      density: density,
    );
  }

  /// Theme for custom [palette], optionally forcing [brightnessOverride] and [density].
  static ThemeData fromPalette(
    AppThemePalette palette, {
    Brightness? brightnessOverride,
    AppDensity density = .normal,
  }) {
    final brightness = brightnessOverride ?? palette.brightness;
    final isDark = brightness == Brightness.dark;

    // Light override of a dark palette lightens surfaces while keeping accents.
    final background = isDark
        ? palette.background
        : (palette.brightness == Brightness.light
              ? palette.background
              : const Color(0xFFF8FAFC));
    final surface = isDark
        ? palette.surface
        : (palette.brightness == Brightness.light
              ? palette.surface
              : const Color(0xFFFFFFFF));
    final onSurface = isDark
        ? palette.onSurface
        : (palette.brightness == Brightness.light
              ? palette.onSurface
              : const Color(0xFF0F172A));

    final primary = _resolveAccessibleAccent(
      palette.primary,
      surface: surface,
      background: background,
      brightness: brightness,
    );
    final secondary = _resolveAccessibleAccent(
      palette.secondary,
      surface: surface,
      background: background,
      brightness: brightness,
    );
    final tertiary = _resolveAccessibleAccent(
      palette.accent,
      surface: surface,
      background: background,
      brightness: brightness,
    );
    final error = _resolveAccessibleAccent(
      palette.error,
      surface: surface,
      background: background,
      brightness: brightness,
    );

    return _buildThemeData(
      brightness: brightness,
      density: density,
      primary: primary,
      onPrimary: _contrastingOnColor(primary),
      secondary: secondary,
      onSecondary: _contrastingOnColor(secondary),
      tertiary: tertiary,
      onTertiary: _contrastingOnColor(tertiary),
      error: error,
      onError: _contrastingOnColor(error),
      background: background,
      surface: surface,
      onSurface: onSurface,
    );
  }

  /// High-contrast theme (WCAG AAA >= 7.0:1) for [palette].
  static ThemeData highContrastFromPalette(
    AppThemePalette palette, {
    Brightness? brightnessOverride,
    AppDensity density = .normal,
  }) {
    final brightness = brightnessOverride ?? palette.brightness;
    final isDark = brightness == Brightness.dark;

    final background = isDark ? Colors.black : Colors.white;
    final surface = isDark ? Colors.black : Colors.white;
    final onSurface = isDark ? Colors.white : Colors.black;

    final primary = _resolveAccessibleAccent(
      palette.primary,
      surface: surface,
      brightness: brightness,
      minRatio: 7.0,
      darkOnColor: Colors.black,
    );
    final secondary = _resolveAccessibleAccent(
      palette.secondary,
      surface: surface,
      brightness: brightness,
      minRatio: 7.0,
      darkOnColor: Colors.black,
    );
    final tertiary = _resolveAccessibleAccent(
      palette.accent,
      surface: surface,
      brightness: brightness,
      minRatio: 7.0,
      darkOnColor: Colors.black,
    );
    final error = _resolveAccessibleAccent(
      palette.error,
      surface: surface,
      brightness: brightness,
      minRatio: 7.0,
      darkOnColor: Colors.black,
    );

    return _buildThemeData(
      brightness: brightness,
      density: density,
      primary: primary,
      onPrimary: _contrastingOnColor(primary, darkOnColor: Colors.black),
      secondary: secondary,
      onSecondary: _contrastingOnColor(secondary, darkOnColor: Colors.black),
      tertiary: tertiary,
      onTertiary: _contrastingOnColor(tertiary, darkOnColor: Colors.black),
      error: error,
      onError: _contrastingOnColor(error, darkOnColor: Colors.black),
      background: background,
      surface: surface,
      onSurface: onSurface,
    );
  }

  static ThemeData _buildThemeData({
    required Brightness brightness,
    required AppDensity density,
    required Color primary,
    required Color onPrimary,
    required Color secondary,
    required Color onSecondary,
    required Color tertiary,
    required Color onTertiary,
    required Color error,
    required Color onError,
    required Color background,
    required Color surface,
    required Color onSurface,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: secondary,
      onSecondary: onSecondary,
      tertiary: tertiary,
      onTertiary: onTertiary,
      error: error,
      onError: onError,
      surface: surface,
      onSurface: onSurface,
    );

    final scale = density.paddingScale;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      visualDensity: visualDensityFor(density),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      extensions: [
        AppSpacingExtension(density: density, scale: scale),
        AppGlassExtension(
          blurSigma: 18.0,
          glassOpacity: isDark ? 0.28 : 0.40,
          borderOpacity: isDark ? 0.22 : 0.35,
        ),
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: onSurface,
        elevation: 0,
        centerTitle:
            defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primary.withValues(alpha: isDark ? 0.28 : 0.18),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      cardTheme: CardThemeData(margin: EdgeInsets.all(12 * scale)),
      dialogTheme: DialogThemeData(
        insetPadding: EdgeInsets.symmetric(
          horizontal: 40 * scale,
          vertical: 24 * scale,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16 * scale,
          vertical: 12 * scale,
        ),
      ),
      chipTheme: ChipThemeData(
        padding: EdgeInsets.symmetric(
          horizontal: 12 * scale,
          vertical: 8 * scale,
        ),
        labelPadding: EdgeInsets.symmetric(horizontal: 8 * scale),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: primary,
        visualDensity: visualDensityFor(density),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16 * scale,
          vertical: 4 * scale,
        ),
      ),
      tooltipTheme: const TooltipThemeData(
        // Disables Flutter's default Feedback.forLongPress which triggers
        // SystemSoundType.click on iOS, causing brief audio ducking during playback.
        enableFeedback: false,
      ),
    );
  }

  /// Convenience light theme for [scheme].
  static ThemeData light(
    AppThemeScheme scheme, {
    AppDensity density = .normal,
  }) =>
      forScheme(scheme, brightnessOverride: Brightness.light, density: density);

  /// Convenience dark theme for [scheme].
  static ThemeData dark(
    AppThemeScheme scheme, {
    AppDensity density = .normal,
  }) =>
      forScheme(scheme, brightnessOverride: Brightness.dark, density: density);

  /// Convenience high-contrast light theme for [scheme].
  static ThemeData highContrastLight(
    AppThemeScheme scheme, {
    AppDensity density = .normal,
  }) => highContrastFromPalette(
    AppThemePalette.of(scheme),
    brightnessOverride: Brightness.light,
    density: density,
  );

  /// Convenience high-contrast dark theme for [scheme].
  static ThemeData highContrastDark(
    AppThemeScheme scheme, {
    AppDensity density = .normal,
  }) => highContrastFromPalette(
    AppThemePalette.of(scheme),
    brightnessOverride: Brightness.dark,
    density: density,
  );
}

/// Theme extension for app spacing and padding scale.
@immutable
class AppSpacingExtension extends ThemeExtension<AppSpacingExtension> {
  /// Creates an [AppSpacingExtension].
  const AppSpacingExtension({required this.density, required this.scale});

  /// Selected density option.
  final AppDensity density;

  /// Density scaling multiplier.
  final double scale;

  @override
  AppSpacingExtension copyWith({AppDensity? density, double? scale}) {
    return AppSpacingExtension(
      density: density ?? this.density,
      scale: scale ?? this.scale,
    );
  }

  @override
  AppSpacingExtension lerp(
    ThemeExtension<AppSpacingExtension>? other,
    double t,
  ) {
    if (other is! AppSpacingExtension) return this;
    return AppSpacingExtension(
      density: t < 0.5 ? density : other.density,
      scale: lerpDouble(scale, other.scale, t) ?? scale,
    );
  }
}

/// Theme extension for Apple Liquid Glass styling parameters.
@immutable
class AppGlassExtension extends ThemeExtension<AppGlassExtension> {
  /// Creates an [AppGlassExtension].
  const AppGlassExtension({
    this.blurSigma = 18.0,
    this.glassOpacity = 0.28,
    this.borderOpacity = 0.22,
  });

  /// Blur intensity (sigma) applied to the backdrop filter.
  final double blurSigma;

  /// Translucent alpha opacity applied to the surface color.
  final double glassOpacity;

  /// Opacity of the specular highlight border.
  final double borderOpacity;

  @override
  AppGlassExtension copyWith({
    double? blurSigma,
    double? glassOpacity,
    double? borderOpacity,
  }) {
    return AppGlassExtension(
      blurSigma: blurSigma ?? this.blurSigma,
      glassOpacity: glassOpacity ?? this.glassOpacity,
      borderOpacity: borderOpacity ?? this.borderOpacity,
    );
  }

  @override
  AppGlassExtension lerp(ThemeExtension<AppGlassExtension>? other, double t) {
    if (other is! AppGlassExtension) return this;
    return AppGlassExtension(
      blurSigma: lerpDouble(blurSigma, other.blurSigma, t) ?? blurSigma,
      glassOpacity:
          lerpDouble(glassOpacity, other.glassOpacity, t) ?? glassOpacity,
      borderOpacity:
          lerpDouble(borderOpacity, other.borderOpacity, t) ?? borderOpacity,
    );
  }
}

/// Extension on [BuildContext] for density-aware padding and spacing.
extension DensityBuildContextX on BuildContext {
  /// Resolves active [AppDensity] from [ThemeData].
  AppDensity get appDensity {
    final ext = Theme.of(this).extension<AppSpacingExtension>();
    if (ext != null) return ext.density;
    final vd = Theme.of(this).visualDensity;
    if (vd == VisualDensity.compact) return .compact;
    if (vd.horizontal > 0) return .spacious;
    return .normal;
  }

  /// Returns current density padding/margin scaling factor.
  double get paddingScale {
    final ext = Theme.of(this).extension<AppSpacingExtension>();
    return ext?.scale ?? appDensity.paddingScale;
  }

  /// Scales [value] by current density padding scale.
  double scaledSpacing(double value) => (value * paddingScale).roundToDouble();

  /// Scales [insets] by current density padding scale.
  EdgeInsets scaledPadding(EdgeInsets insets) {
    final s = paddingScale;
    return EdgeInsets.fromLTRB(
      (insets.left * s).roundToDouble(),
      (insets.top * s).roundToDouble(),
      (insets.right * s).roundToDouble(),
      (insets.bottom * s).roundToDouble(),
    );
  }
}

/// Extension on [EdgeInsets] for density scaling.
extension EdgeInsetsDensityX on EdgeInsets {
  /// Scales this [EdgeInsets] instance according to current [BuildContext]'s density.
  EdgeInsets scaled(BuildContext context) => context.scaledPadding(this);
}
