// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('required schemes are available', () {
    final names = AppThemePalette.all.map((p) => p.scheme).toSet();
    expect(
      names.containsAll({
        AppThemeScheme.ember,
        AppThemeScheme.dracula,
        AppThemeScheme.synthwave,
        AppThemeScheme.aqua,
        AppThemeScheme.monokai,
        AppThemeScheme.nightOwl,
        AppThemeScheme.vim,
        AppThemeScheme.coffee,
      }),
      isTrue,
    );
    expect(AppThemePalette.all.length, equals(AppThemeScheme.values.length));
    expect(names, equals(AppThemeScheme.values.toSet()));
  });

  test('coffee theme uses #C0FFEE primary and appears before ruby', () {
    final palette = AppThemePalette.of(.coffee);
    expect(palette.displayName, equals('Coffee'));
    expect(palette.primary, equals(const Color(0xFFC0FFEE)));
    expect(palette.primaryHex, equals('#FFC0FFEE'));

    final schemes = AppThemePalette.all.map((p) => p.scheme).toList();
    final coffeeIndex = schemes.indexOf(AppThemeScheme.coffee);
    final rubyIndex = schemes.indexOf(AppThemeScheme.ruby);
    expect(coffeeIndex, greaterThanOrEqualTo(0));
    expect(rubyIndex, equals(coffeeIndex + 1));

    // Existing persisted intEnum indices remain unchanged.
    expect(AppThemeScheme.ruby.index, equals(13));
    expect(AppThemeScheme.dynamic.index, equals(17));
  });

  test('builds material themes for each scheme', () {
    // Native schemes whose raw palette.primary falls below WCAG AA 4.5:1
    // against surface or its contrasting ink are nudged along the same HCT hue.
    const contrastNudgedNativeSchemes = {
      AppThemeScheme.aqua,
      AppThemeScheme.ruby,
      AppThemeScheme.pulse,
      AppThemeScheme.dynamic,
      AppThemeScheme.solarizedDark,
      AppThemeScheme.dracula,
    };
    const exactDarkPrimarySchemes = {
      AppThemeScheme.ember,
      AppThemeScheme.coffee,
      AppThemeScheme.nord,
      AppThemeScheme.catppuccin,
      AppThemeScheme.gruvbox,
      AppThemeScheme.tokyoNight,
      AppThemeScheme.monokai,
      AppThemeScheme.nightOwl,
      AppThemeScheme.synthwave,
      AppThemeScheme.vim,
      AppThemeScheme.amethyst,
      AppThemeScheme.sapphire,
      AppThemeScheme.emerald,
    };

    for (final palette in AppThemePalette.all) {
      final theme = AppTheme.forScheme(palette.scheme);
      expect(theme.useMaterial3, isTrue);
      expect(theme.tooltipTheme.enableFeedback, isFalse);
      if (!contrastNudgedNativeSchemes.contains(palette.scheme)) {
        expect(
          theme.colorScheme.primary,
          palette.primary,
          reason: '${palette.displayName} native primary should stay exact',
        );
      }
      if (exactDarkPrimarySchemes.contains(palette.scheme)) {
        final darkTheme = AppTheme.dark(palette.scheme);
        expect(
          darkTheme.colorScheme.primary,
          palette.primary,
          reason: '${palette.displayName} dark primary should stay exact',
        );
      }
    }
  });

  test(
    'all palettes meet WCAG AA >= 4.5:1 contrast in light and dark modes',
    () {
      void expectAccessibleTheme(
        ThemeData theme,
        String label, {
        required double minRatio,
      }) {
        final cs = theme.colorScheme;
        final bg = theme.scaffoldBackgroundColor;

        expect(
          AppTheme.contrastRatio(cs.onSurface, cs.surface),
          greaterThanOrEqualTo(minRatio),
          reason: '$label onSurface/surface',
        );
        expect(
          AppTheme.contrastRatio(cs.onSurface, bg),
          greaterThanOrEqualTo(minRatio),
          reason: '$label onSurface/background',
        );
        expect(
          AppTheme.contrastRatio(cs.primary, cs.surface),
          greaterThanOrEqualTo(minRatio),
          reason: '$label primary/surface',
        );
        expect(
          AppTheme.contrastRatio(cs.onPrimary, cs.primary),
          greaterThanOrEqualTo(minRatio),
          reason: '$label onPrimary/primary',
        );
        expect(
          AppTheme.contrastRatio(cs.onSecondary, cs.secondary),
          greaterThanOrEqualTo(minRatio),
          reason: '$label onSecondary/secondary',
        );
        expect(
          AppTheme.contrastRatio(cs.onTertiary, cs.tertiary),
          greaterThanOrEqualTo(minRatio),
          reason: '$label onTertiary/tertiary',
        );
        expect(
          AppTheme.contrastRatio(cs.onError, cs.error),
          greaterThanOrEqualTo(minRatio),
          reason: '$label onError/error',
        );
        expect(
          AppTheme.contrastRatio(
            theme.floatingActionButtonTheme.foregroundColor!,
            theme.floatingActionButtonTheme.backgroundColor!,
          ),
          greaterThanOrEqualTo(minRatio),
          reason: '$label FAB foreground/background',
        );
      }

      for (final palette in AppThemePalette.all) {
        expectAccessibleTheme(
          AppTheme.light(palette.scheme),
          '${palette.displayName} (light)',
          minRatio: 4.5,
        );
        expectAccessibleTheme(
          AppTheme.dark(palette.scheme),
          '${palette.displayName} (dark)',
          minRatio: 4.5,
        );
        expectAccessibleTheme(
          AppTheme.highContrastLight(palette.scheme),
          '${palette.displayName} (high contrast light)',
          minRatio: 7.0,
        );
        expectAccessibleTheme(
          AppTheme.highContrastDark(palette.scheme),
          '${palette.displayName} (high contrast dark)',
          minRatio: 7.0,
        );
      }
    },
  );

  testWidgets('Tooltip inherits enableFeedback: false from AppTheme', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.forScheme(AppThemeScheme.ember),
        home: const Scaffold(
          body: Tooltip(message: 'Test Tooltip', child: Text('Target')),
        ),
      ),
    );

    final tooltipTheme = TooltipTheme.of(tester.element(find.byType(Tooltip)));
    expect(tooltipTheme.enableFeedback, isFalse);
  });

  test('exports ARGB hex tokens for native surfaces', () {
    final palette = AppThemePalette.of(.dracula);
    expect(palette.primaryHex, startsWith('#FF'));
    expect(palette.backgroundHex.length, 9);
  });

  test('AppDensity paddingScale scaling factors are correct', () {
    expect(AppDensity.spacious.paddingScale, equals(1.25));
    expect(AppDensity.normal.paddingScale, equals(1.0));
    expect(AppDensity.compact.paddingScale, equals(0.75));

    expect(AppDensity.spacious.scale(16.0), equals(20.0));
    expect(AppDensity.normal.scale(16.0), equals(16.0));
    expect(AppDensity.compact.scale(16.0), equals(12.0));
  });

  test(
    'AppTheme registers AppSpacingExtension with active density scaling',
    () {
      final spaciousTheme = AppTheme.forScheme(.dracula, density: .spacious);
      final spaciousSpacing = spaciousTheme.extension<AppSpacingExtension>();
      expect(spaciousSpacing, isNotNull);
      expect(spaciousSpacing!.density, equals(AppDensity.spacious));
      expect(spaciousSpacing.scale, equals(1.25));

      final compactTheme = AppTheme.forScheme(.dracula, density: .compact);
      final compactSpacing = compactTheme.extension<AppSpacingExtension>();
      expect(compactSpacing, isNotNull);
      expect(compactSpacing!.density, equals(AppDensity.compact));
      expect(compactSpacing.scale, equals(0.75));
    },
  );
}
