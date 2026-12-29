// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;

/// Static public wrapper function for widget components in dark mode.
Widget buildWidgetPreviewWrapper(Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.forScheme(
      AppThemeScheme.ember,
      brightnessOverride: Brightness.dark,
    ),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Center(child: child)),
  );
}

/// Static public wrapper function for light mode widget components.
Widget buildLightWidgetPreviewWrapper(Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.forScheme(
      AppThemeScheme.aqua,
      brightnessOverride: Brightness.light,
    ),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Center(child: child)),
  );
}

/// Static public wrapper function for full pages and screens.
Widget buildPagePreviewWrapper(Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.forScheme(
      AppThemeScheme.ember,
      brightnessOverride: Brightness.dark,
    ),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

/// Custom preview annotation for individual UI components.
final class ComponentPreview extends Preview {
  /// Creates a component preview annotation.
  const ComponentPreview({
    super.name,
    super.group = 'Components',
    super.size,
    super.textScaleFactor,
    super.brightness,
  }) : super(wrapper: buildWidgetPreviewWrapper);
}

/// Custom preview annotation for full pages/screens.
final class PagePreview extends Preview {
  /// Creates a page preview annotation.
  const PagePreview({
    super.name,
    super.group = 'Pages',
    super.size,
    super.textScaleFactor,
    super.brightness,
  }) : super(wrapper: buildPagePreviewWrapper);
}

/// Custom multi-preview annotation for comparing dark and light themes.
final class MultiThemePreview extends MultiPreview {
  /// Creates a multi-theme preview annotation.
  const MultiThemePreview({this.name, this.group = 'Theme Comparison'});

  /// Optional prefix for the preview name.
  final String? name;

  /// Preview group name.
  final String group;

  @override
  List<Preview> get previews => [
    Preview(
      name: name != null ? '$name (Dark)' : 'Dark Theme',
      group: group,
      brightness: Brightness.dark,
      wrapper: buildWidgetPreviewWrapper,
    ),
    Preview(
      name: name != null ? '$name (Light)' : 'Light Theme',
      group: group,
      brightness: Brightness.light,
      wrapper: buildLightWidgetPreviewWrapper,
    ),
  ];
}
