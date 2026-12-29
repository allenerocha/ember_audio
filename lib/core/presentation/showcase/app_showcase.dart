// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:showcaseview/showcaseview.dart';

/// Reusable themed showcase wrapper around [Showcase].
class AppShowcase extends StatelessWidget {
  /// Creates an [AppShowcase].
  const AppShowcase({
    super.key,
    required this.showcaseKey,
    required this.title,
    required this.description,
    required this.child,
    this.targetShapeBorder,
    this.targetBorderRadius,
    this.targetPadding = const EdgeInsets.all(4),
  });

  /// Key identifying the showcase target.
  final GlobalKey showcaseKey;

  /// Header title displayed in the showcase tooltip.
  final String title;

  /// Informational description explaining the feature.
  final String description;

  /// Target widget to highlight.
  final Widget child;

  /// Shape of the spotlight highlight.
  final ShapeBorder? targetShapeBorder;

  /// Rounded corner radius for target highlighting.
  final BorderRadius? targetBorderRadius;

  /// Inner padding around the highlighted target.
  final EdgeInsets targetPadding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final tooltipBg = isDark
        ? ElevationOverlay.applySurfaceTint(
            colorScheme.surfaceContainerHigh,
            colorScheme.primary,
            3,
          )
        : colorScheme.surfaceContainerHighest;

    final onTooltipColor = colorScheme.onSurface;
    final primaryColor = colorScheme.primary;

    return Showcase(
      key: showcaseKey,
      title: title,
      description: description,
      titleTextStyle: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: onTooltipColor,
      ),
      descTextStyle: theme.textTheme.bodyMedium?.copyWith(
        color: onTooltipColor.withValues(alpha: 0.85),
      ),
      tooltipBackgroundColor: tooltipBg,
      textColor: onTooltipColor,
      tooltipBorderRadius: BorderRadius.circular(16),
      tooltipPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      targetPadding: targetPadding,
      targetBorderRadius: targetBorderRadius ?? BorderRadius.circular(12),
      targetShapeBorder:
          targetShapeBorder ??
          RoundedRectangleBorder(
            borderRadius: targetBorderRadius ?? BorderRadius.circular(12),
          ),
      tooltipActionConfig: const TooltipActionConfig(
        position: TooltipActionPosition.inside,
        alignment: MainAxisAlignment.spaceBetween,
        gapBetweenContentAndAction: 12,
      ),
      tooltipActions: [
        TooltipActionButton(
          type: TooltipDefaultActionType.skip,
          name: AppLocalizations.of(context).showcaseSkip,
          textStyle: theme.textTheme.labelLarge?.copyWith(
            color: colorScheme.error.withValues(alpha: 0.9),
            fontWeight: FontWeight.w600,
          ),
          onTap: () {
            ShowcaseView.get().dismiss();
          },
        ),
        TooltipActionButton(
          type: TooltipDefaultActionType.next,
          name: AppLocalizations.of(context).showcaseNext,
          backgroundColor: primaryColor,
          borderRadius: BorderRadius.circular(20),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          textStyle: theme.textTheme.labelLarge?.copyWith(
            color: colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
      child: child,
    );
  }
}
