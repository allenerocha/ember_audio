// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

/// Settings page for configuring RSS feed background updates, notifications,
/// auto-downloads, and lock-screen playback controls.
class RssFeedsSettingsPage extends StatefulWidget {
  /// Creates the RSS feeds settings page.
  const RssFeedsSettingsPage({super.key});

  @override
  State<RssFeedsSettingsPage> createState() => _RssFeedsSettingsPageState();
}

class _RssFeedsSettingsPageState extends State<RssFeedsSettingsPage> {
  final GlobalKey _rssAutoCheckKey = GlobalKey();
  final GlobalKey _rssFrequencyKey = GlobalKey();
  final GlobalKey _rssNotificationKey = GlobalKey();
  final GlobalKey _rssAutoDownloadKey = GlobalKey();
  final GlobalKey _rssPreferSkipRewindKey = GlobalKey();

  String _rssCheckIntervalLabel(
    AppLocalizations l10n,
    RssCheckInterval interval,
  ) {
    return switch (interval) {
      .fifteenMinutes => l10n.rssInterval15Min,
      .thirtyMinutes => l10n.rssInterval30Min,
      .oneHour => l10n.rssInterval1Hour,
      .fourHours => l10n.rssInterval4Hours,
      .sixHours => l10n.rssInterval6Hours,
      .twelveHours => l10n.rssInterval12Hours,
      .oncePerDay => l10n.rssIntervalOncePerDay,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.rssFeedsSettings,
      showcaseKeys: [
        _rssAutoCheckKey,
        _rssFrequencyKey,
        _rssNotificationKey,
        _rssAutoDownloadKey,
        _rssPreferSkipRewindKey,
      ],
      builder: (showcaseContext) => Scaffold(
        appBar: AppBar(title: Text(l10n.tabRssFeeds)),
        body: BlocConsumer<SettingsBloc, SettingsState>(
          listenWhen: (previous, current) => current.errorMessage != null,
          listener: (context, state) {
            if (state.errorMessage != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
            }
          },
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final settings = state.settings;
            final bloc = context.read<SettingsBloc>();
            final isAutoCheckEnabled = settings.rssAutoCheckEnabled;

            return ListView(
              children: [
                AppShowcase(
                  showcaseKey: _rssAutoCheckKey,
                  title: l10n.rssCheckNewEpisodes,
                  description: l10n.showcaseRssAutoCheckDesc,
                  child: CheckboxListTile(
                    title: Text(l10n.rssCheckNewEpisodes),
                    subtitle: Text(l10n.rssCheckNewEpisodesDesc),
                    value: settings.rssAutoCheckEnabled,
                    onChanged: (value) {
                      if (value != null) {
                        bloc.add(SettingsRssAutoCheckChanged(value));
                      }
                    },
                  ),
                ),
                AppShowcase(
                  showcaseKey: _rssFrequencyKey,
                  title: l10n.rssCheckFrequency,
                  description: l10n.showcaseRssFrequencyDesc,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ).scaled(context),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.rssCheckFrequency,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(
                                      color: isAutoCheckEnabled
                                          ? null
                                          : Theme.of(context).disabledColor,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.rssCheckFrequencyDesc,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: isAutoCheckEnabled
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant
                                          : Theme.of(context).disabledColor,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        DropdownButton<RssCheckInterval>(
                          value: settings.rssCheckInterval,
                          items: RssCheckInterval.values
                              .map(
                                (interval) => DropdownMenuItem(
                                  value: interval,
                                  child: Text(
                                    _rssCheckIntervalLabel(l10n, interval),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: isAutoCheckEnabled
                              ? (value) {
                                  if (value != null) {
                                    bloc.add(
                                      SettingsRssCheckIntervalChanged(value),
                                    );
                                  }
                                }
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(),
                AppShowcase(
                  showcaseKey: _rssNotificationKey,
                  title: l10n.rssShowNotification,
                  description: l10n.showcaseRssNotificationDesc,
                  child: CheckboxListTile(
                    title: Text(l10n.rssShowNotification),
                    subtitle: Text(l10n.rssShowNotificationDesc),
                    value:
                        isAutoCheckEnabled &&
                        settings.rssNotifyNewEpisodesEnabled,
                    enabled: isAutoCheckEnabled,
                    onChanged: isAutoCheckEnabled
                        ? (value) {
                            if (value != null) {
                              bloc.add(
                                SettingsRssNotifyNewEpisodesChanged(value),
                              );
                            }
                          }
                        : null,
                  ),
                ),
                AppShowcase(
                  showcaseKey: _rssAutoDownloadKey,
                  title: l10n.rssAutoDownload,
                  description: l10n.showcaseRssAutoDownloadDesc,
                  child: CheckboxListTile(
                    title: Text(l10n.rssAutoDownload),
                    subtitle: Text(l10n.rssAutoDownloadDesc),
                    value:
                        isAutoCheckEnabled &&
                        settings.rssAutoDownloadNewEpisodesEnabled,
                    enabled: isAutoCheckEnabled,
                    onChanged: isAutoCheckEnabled
                        ? (value) {
                            if (value != null) {
                              bloc.add(
                                SettingsRssAutoDownloadNewEpisodesChanged(
                                  value,
                                ),
                              );
                            }
                          }
                        : null,
                  ),
                ),
                const Divider(),
                AppShowcase(
                  showcaseKey: _rssPreferSkipRewindKey,
                  title: l10n.rssPreferSkipRewindControls,
                  description: l10n.showcaseRssPreferSkipRewindDesc,
                  child: CheckboxListTile(
                    title: Text(l10n.rssPreferSkipRewindControls),
                    subtitle: Text(l10n.rssPreferSkipRewindControlsDesc),
                    value: settings.rssPreferSkipRewindControls,
                    onChanged: (value) {
                      if (value != null) {
                        bloc.add(
                          SettingsRssPreferSkipRewindControlsChanged(value),
                        );
                      }
                    },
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

/// Preview of [RssFeedsSettingsPage].
@PagePreview(name: 'RssFeedsSettingsPage Preview')
Widget rssFeedsSettingsPagePreview() {
  return const RssFeedsSettingsPage();
}
