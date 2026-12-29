// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

/// Color scheme palette selection settings.
class ColorSchemeSettingsPage extends StatefulWidget {
  /// Creates the color scheme settings page.
  const ColorSchemeSettingsPage({super.key});

  @override
  State<ColorSchemeSettingsPage> createState() =>
      _ColorSchemeSettingsPageState();
}

class _ColorSchemeSettingsPageState extends State<ColorSchemeSettingsPage> {
  final GlobalKey _themeSchemeKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.colorSchemeSettings,
      showcaseKeys: [_themeSchemeKey],
      builder: (showcaseContext) => Scaffold(
        appBar: AppBar(title: Text(l10n.colorScheme)),
        body: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final settings = state.settings;
            final bloc = context.read<SettingsBloc>();

            return ListView(
              children: [
                RadioGroup<AppThemeScheme>(
                  groupValue: settings.themeScheme,
                  onChanged: (value) {
                    if (value != null) {
                      bloc.add(SettingsThemeSchemeChanged(value));
                    }
                  },
                  child: Column(
                    children: [
                      for (final palette in AppThemePalette.all) ...[
                        if (AppThemePalette.all.indexOf(palette) == 0) ...[
                          AppShowcase(
                            showcaseKey: _themeSchemeKey,
                            title: l10n.colorScheme,
                            description: l10n.showcaseColorSchemeDesc,
                            child: RadioListTile<AppThemeScheme>(
                              value: palette.scheme,
                              title: Text(palette.displayName),
                              subtitle: Text(palette.primaryHex),
                              secondary: _SchemeSwatch(palette: palette),
                            ),
                          ),
                        ] else ...[
                          RadioListTile<AppThemeScheme>(
                            value: palette.scheme,
                            title: Text(palette.displayName),
                            subtitle: Text(palette.primaryHex),
                            secondary: _SchemeSwatch(palette: palette),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 88),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SchemeSwatch extends StatelessWidget {
  const _SchemeSwatch({required this.palette});

  final AppThemePalette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Dot(color: palette.primary),
        _Dot(color: palette.secondary),
        _Dot(color: palette.accent),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      margin: const EdgeInsets.only(left: 4),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    );
  }
}

/// Preview of ColorSchemeSettingsPage UI structure.
@PagePreview(name: 'ColorSchemeSettingsPage Preview')
Widget colorSchemeSettingsPagePreview() {
  return Scaffold(
    appBar: AppBar(title: const Text('Color Scheme')),
    body: ListView(
      children: [
        for (final palette in AppThemePalette.all.take(4))
          ListTile(
            title: Text(palette.displayName),
            subtitle: Text(palette.primaryHex),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Dot(color: palette.primary),
                _Dot(color: palette.secondary),
                _Dot(color: palette.accent),
              ],
            ),
          ),
      ],
    ),
  );
}
