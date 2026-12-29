// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

// import 'package:ember_audio/core/presentation/previews/app_store_previews.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/features/settings/presentation/pages/appearance_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/color_scheme_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/downloads_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/library_performance_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/mixtape_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/playback_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/privacy_diagnostics_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/rss_feeds_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/scrobbling_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/visualizer_settings_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// App settings hub — category list that opens section pages.
class SettingsPage extends StatelessWidget {
  /// Creates the settings page.
  const SettingsPage({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          ListTile(
            title: Text(l10n.appearance),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const AppearanceSettingsPage()),
          ),
          ListTile(
            title: Text(l10n.colorScheme),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const ColorSchemeSettingsPage()),
          ),
          ListTile(
            title: Text(l10n.visualizer),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const VisualizerSettingsPage()),
          ),
          ListTile(
            title: Text(l10n.playback),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const PlaybackSettingsPage()),
          ),
          ListTile(
            title: Text(l10n.scrobbling),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const ScrobblingSettingsPage()),
          ),
          ListTile(
            title: Text(l10n.downloads),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const DownloadsSettingsPage()),
          ),
          ListTile(
            title: Text(l10n.tabRssFeeds),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const RssFeedsSettingsPage()),
          ),
          ListTile(
            title: Text(l10n.mixtape),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const MixtapeSettingsPage()),
          ),
          ListTile(
            title: Text(l10n.libraryAndPerformance),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const LibraryPerformanceSettingsPage()),
          ),
          ListTile(
            title: Text(l10n.privacyAndDiagnostics),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const PrivacyDiagnosticsSettingsPage()),
          ),

          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const SizedBox.shrink();
              }
              final info = snapshot.data!;
              final versionText = info.buildNumber.isNotEmpty
                  ? l10n.versionWithBuild(info.version, info.buildNumber)
                  : l10n.versionWithoutBuild(info.version);
              return Padding(
                padding: const EdgeInsets.only(top: 24, bottom: 8),
                child: Center(
                  child: Column(
                    children: [
                      Text(
                        versionText,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        l10n.madeWithLove,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 88),
        ],
      ),
    );
  }
}

/// Preview of SettingsPage UI structure.
@PagePreview(name: 'SettingsPage Preview')
Widget settingsPagePreview() {
  return const SettingsPage();
}
