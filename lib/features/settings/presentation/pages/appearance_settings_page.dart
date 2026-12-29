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

/// Appearance settings: color mode, layout mode, density, and screen orientation.
class AppearanceSettingsPage extends StatefulWidget {
  /// Creates the appearance settings page.
  const AppearanceSettingsPage({super.key});

  @override
  State<AppearanceSettingsPage> createState() => _AppearanceSettingsPageState();
}

class _AppearanceSettingsPageState extends State<AppearanceSettingsPage> {
  final GlobalKey _themePrefKey = GlobalKey();
  final GlobalKey _layoutModeKey = GlobalKey();
  final GlobalKey _densityKey = GlobalKey();
  final GlobalKey _orientationKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.appearanceSettings,
      showcaseKeys: [
        _themePrefKey,
        _layoutModeKey,
        _densityKey,
        _orientationKey,
      ],
      builder: (showcaseContext) => Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.appearance,
            softWrap: true,
            overflow: TextOverflow.clip,
          ),
        ),
        body: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final settings = state.settings;
            final bloc = context.read<SettingsBloc>();

            return ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    8,
                  ).scaled(context),
                  child: Text(
                    l10n.colorMode,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                AppShowcase(
                  showcaseKey: _themePrefKey,
                  title: l10n.colorMode,
                  description: l10n.showcaseAppearanceThemeDesc,
                  child: RadioGroup<ThemePreference>(
                    groupValue: settings.themePreference,
                    onChanged: (value) {
                      if (value != null) {
                        bloc.add(SettingsThemeChanged(value));
                      }
                    },
                    child: Column(
                      children: [
                        RadioListTile<ThemePreference>(
                          title: Text(l10n.themeSystem),
                          value: .system,
                        ),
                        RadioListTile<ThemePreference>(
                          title: Text(l10n.themeLight),
                          value: .light,
                        ),
                        RadioListTile<ThemePreference>(
                          title: Text(l10n.themeDark),
                          value: .dark,
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    8,
                  ).scaled(context),
                  child: Text(
                    l10n.layoutMode,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                AppShowcase(
                  showcaseKey: _layoutModeKey,
                  title: l10n.layoutMode,
                  description: l10n.showcaseAppearanceLayoutDesc,
                  child: RadioGroup<LayoutMode>(
                    groupValue: settings.layoutMode,
                    onChanged: (value) {
                      if (value != null) {
                        bloc.add(SettingsLayoutModeChanged(value));
                      }
                    },
                    child: Column(
                      children: [
                        RadioListTile<LayoutMode>(
                          value: .list,
                          secondary: const Icon(Icons.view_list),
                          title: Text(l10n.layoutList),
                        ),
                        RadioListTile<LayoutMode>(
                          value: .tile,
                          secondary: const Icon(Icons.grid_view),
                          title: Text(l10n.layoutTile),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    8,
                  ).scaled(context),
                  child: Text(
                    l10n.density,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                AppShowcase(
                  showcaseKey: _densityKey,
                  title: l10n.density,
                  description: l10n.showcaseAppearanceDensityDesc,
                  child: RadioGroup<AppDensity>(
                    groupValue: settings.density,
                    onChanged: (value) {
                      if (value != null) {
                        bloc.add(SettingsDensityChanged(value));
                      }
                    },
                    child: Column(
                      children: [
                        RadioListTile<AppDensity>(
                          value: .spacious,
                          secondary: const Icon(Icons.density_large),
                          title: Text(l10n.densitySpacious),
                          subtitle: Text(l10n.densitySpaciousSubtitle),
                        ),
                        RadioListTile<AppDensity>(
                          value: .normal,
                          secondary: const Icon(Icons.density_medium),
                          title: Text(l10n.densityNormal),
                          subtitle: Text(l10n.densityNormalSubtitle),
                        ),
                        RadioListTile<AppDensity>(
                          value: .compact,
                          secondary: const Icon(Icons.density_small),
                          title: Text(l10n.densityCompact),
                          subtitle: Text(l10n.densityCompactSubtitle),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    8,
                  ).scaled(context),
                  child: Text(
                    l10n.screenOrientation,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                AppShowcase(
                  showcaseKey: _orientationKey,
                  title: l10n.screenOrientation,
                  description: l10n.showcaseAppearanceOrientationDesc,
                  child: RadioGroup<OrientationLock>(
                    groupValue: settings.orientationLock,
                    onChanged: (value) {
                      if (value != null) {
                        bloc.add(SettingsOrientationLockChanged(value));
                      }
                    },
                    child: Column(
                      children: [
                        RadioListTile<OrientationLock>(
                          value: .system,
                          secondary: const Icon(Icons.screen_rotation),
                          title: Text(l10n.orientationSystem),
                          subtitle: Text(l10n.orientationSystemSubtitle),
                        ),
                        RadioListTile<OrientationLock>(
                          value: .portrait,
                          secondary: const Icon(Icons.screen_lock_portrait),
                          title: Text(l10n.orientationPortrait),
                          subtitle: Text(l10n.orientationPortraitSubtitle),
                        ),
                        RadioListTile<OrientationLock>(
                          value: .landscape,
                          secondary: const Icon(Icons.screen_lock_landscape),
                          title: Text(l10n.orientationLandscape),
                          subtitle: Text(l10n.orientationLandscapeSubtitle),
                        ),
                      ],
                    ),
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

/// Preview of AppearanceSettingsPage UI structure.
@PagePreview(name: 'AppearanceSettingsPage Preview')
Widget appearanceSettingsPagePreview() {
  return Scaffold(
    appBar: AppBar(title: const Text('Appearance')),
    body: ListView(
      children: const [
        ListTile(
          title: Text('Theme Preference'),
          subtitle: Text('System / Dark / Light'),
        ),
        ListTile(
          title: Text('Density'),
          subtitle: Text('Spacious / Normal / Compact'),
        ),
        ListTile(
          title: Text('Screen orientation'),
          subtitle: Text('Automatic / Portrait / Landscape'),
        ),
      ],
    ),
  );
}
