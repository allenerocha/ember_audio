// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/download_storage_guard.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

/// Download quality and cache settings.
class DownloadsSettingsPage extends StatefulWidget {
  /// Creates the downloads settings page.
  const DownloadsSettingsPage({super.key});

  @override
  State<DownloadsSettingsPage> createState() => _DownloadsSettingsPageState();
}

class _DownloadsSettingsPageState extends State<DownloadsSettingsPage> {
  bool _isClearingCache = false;
  int? _usedDownloadBytes;
  final GlobalKey _downloadQualityKey = GlobalKey();
  final GlobalKey _downloadStorageLimitKey = GlobalKey();
  final GlobalKey _maxConcurrentDownloadsKey = GlobalKey();
  final GlobalKey _downloadWifiOnlyKey = GlobalKey();
  final GlobalKey _downloadNotificationsKey = GlobalKey();
  final GlobalKey _hideIncompatibleFilesKey = GlobalKey();
  final GlobalKey _deletePodcastDownloadsKey = GlobalKey();
  final GlobalKey _clearCacheKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    unawaited(_loadStorageUsage());
  }

  Future<void> _loadStorageUsage() async {
    if (!getIt.isRegistered<DownloadStorageGuard>()) return;
    try {
      final used = await getIt<DownloadStorageGuard>()
          .getDownloadedMediaBytes();
      if (mounted) {
        setState(() {
          _usedDownloadBytes = used;
        });
      }
    } catch (_) {}
  }

  String _storageLimitLabel(AppLocalizations l10n, DownloadStorageLimit limit) {
    return switch (limit) {
      .unlimited => l10n.downloadStorageLimitUnlimited,
      .oneGb => l10n.downloadStorageLimitGb(1),
      .twoGb => l10n.downloadStorageLimitGb(2),
      .fiveGb => l10n.downloadStorageLimitGb(5),
      .tenGb => l10n.downloadStorageLimitGb(10),
      .twentyFiveGb => l10n.downloadStorageLimitGb(25),
      .fiftyGb => l10n.downloadStorageLimitGb(50),
    };
  }

  String _audioQualityLabel(AppLocalizations l10n, AudioQuality quality) {
    return switch (quality) {
      .low => l10n.audioQualityLow,
      .medium => l10n.audioQualityMedium,
      .high => l10n.audioQualityHigh,
      .lossless => l10n.audioQualityLossless,
    };
  }

  String _notificationStyleLabel(
    AppLocalizations l10n,
    DownloadNotificationStyle style,
  ) {
    return switch (style) {
      .notifications => l10n.downloadNotificationStyleNotifications,
      .liveActivities => l10n.downloadNotificationStyleLiveActivities,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.downloadsSettings,
      showcaseKeys: [
        _downloadQualityKey,
        _downloadStorageLimitKey,
        _maxConcurrentDownloadsKey,
        _downloadWifiOnlyKey,
        _downloadNotificationsKey,
        _hideIncompatibleFilesKey,
        _deletePodcastDownloadsKey,
        _clearCacheKey,
      ],
      builder: (showcaseContext) => Scaffold(
        appBar: AppBar(title: Text(l10n.downloads)),
        body: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final settings = state.settings;
            final bloc = context.read<SettingsBloc>();
            final isLargeText =
                MediaQuery.textScalerOf(context).scale(1.0) > 1.2;
            final usedBytes = _usedDownloadBytes;
            final usageSummary = usedBytes != null
                ? (settings.downloadStorageLimit.maxBytes != null
                      ? l10n.downloadStorageUsageOfLimit(
                          DownloadStorageGuard.formatBytes(usedBytes),
                          _storageLimitLabel(
                            l10n,
                            settings.downloadStorageLimit,
                          ),
                        )
                      : l10n.downloadStorageUsage(
                          DownloadStorageGuard.formatBytes(usedBytes),
                        ))
                : null;

            return ListView(
              children: [
                AppShowcase(
                  showcaseKey: _downloadQualityKey,
                  title: l10n.downloadQuality,
                  description: l10n.showcaseDownloadsQualityDesc,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ).scaled(context),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.downloadQuality,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                        DropdownButton<AudioQuality>(
                          value: settings.downloadQuality,
                          items: AudioQuality.values
                              .map(
                                (q) => DropdownMenuItem(
                                  value: q,
                                  child: Text(_audioQualityLabel(l10n, q)),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              bloc.add(SettingsDownloadQualityChanged(value));
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                AppShowcase(
                  showcaseKey: _downloadStorageLimitKey,
                  title: l10n.downloadStorageLimit,
                  description: l10n.showcaseDownloadsStorageLimitDesc,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ).scaled(context),
                    child: isLargeText
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.downloadStorageLimit,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.downloadStorageLimitDesc,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              if (usageSummary != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  usageSummary,
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                      ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              DropdownButton<DownloadStorageLimit>(
                                isExpanded: true,
                                value: settings.downloadStorageLimit,
                                items: DownloadStorageLimit.values
                                    .map(
                                      (limit) => DropdownMenuItem(
                                        value: limit,
                                        child: Text(
                                          _storageLimitLabel(l10n, limit),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    bloc.add(
                                      SettingsDownloadStorageLimitChanged(
                                        value,
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      l10n.downloadStorageLimit,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.downloadStorageLimitDesc,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                    if (usageSummary != null) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        usageSummary,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              DropdownButton<DownloadStorageLimit>(
                                value: settings.downloadStorageLimit,
                                items: DownloadStorageLimit.values
                                    .map(
                                      (limit) => DropdownMenuItem(
                                        value: limit,
                                        child: Text(
                                          _storageLimitLabel(l10n, limit),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    bloc.add(
                                      SettingsDownloadStorageLimitChanged(
                                        value,
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                  ),
                ),
                AppShowcase(
                  showcaseKey: _maxConcurrentDownloadsKey,
                  title: l10n.maxConcurrentDownloads,
                  description: l10n.showcaseDownloadsConcurrencyDesc,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ).scaled(context),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.maxConcurrentDownloads,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                        DropdownButton<int>(
                          value: settings.maxConcurrentDownloads,
                          items: [1, 2, 3, 4]
                              .map(
                                (val) => DropdownMenuItem(
                                  value: val,
                                  child: Text(val.toString()),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              bloc.add(
                                SettingsMaxConcurrentDownloadsChanged(value),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                AppShowcase(
                  showcaseKey: _downloadWifiOnlyKey,
                  title: l10n.downloadOverWifiOnly,
                  description: l10n.showcaseDownloadsWifiOnlyDesc,
                  child: SwitchListTile(
                    title: Text(l10n.downloadOverWifiOnly),
                    subtitle: Text(l10n.downloadOverWifiOnlyDesc),
                    value: settings.downloadOverWifiOnly,
                    onChanged: (value) {
                      bloc.add(SettingsDownloadOverWifiOnlyChanged(value));
                    },
                  ),
                ),
                AppShowcase(
                  showcaseKey: _downloadNotificationsKey,
                  title: l10n.downloadNotifications,
                  description: l10n.showcaseDownloadsNotificationsDesc,
                  child: SwitchListTile(
                    title: Text(l10n.downloadNotifications),
                    subtitle: Text(l10n.downloadNotificationsDesc),
                    value: settings.downloadNotificationsEnabled,
                    onChanged: (value) {
                      bloc.add(
                        SettingsDownloadNotificationsEnabledChanged(value),
                      );
                    },
                  ),
                ),
                if (settings.downloadNotificationsEnabled)
                  Padding(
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
                                l10n.downloadNotificationStyle,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.downloadNotificationStyleDesc,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        DropdownButton<DownloadNotificationStyle>(
                          value: settings.downloadNotificationStyle,
                          items: DownloadNotificationStyle.values
                              .map(
                                (style) => DropdownMenuItem(
                                  value: style,
                                  child: Text(
                                    _notificationStyleLabel(l10n, style),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              bloc.add(
                                SettingsDownloadNotificationStyleChanged(value),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                AppShowcase(
                  showcaseKey: _hideIncompatibleFilesKey,
                  title: l10n.hideIncompatibleFiles,
                  description: l10n.showcaseDownloadsIncompatibleDesc,
                  child: CheckboxListTile(
                    title: Text(l10n.hideIncompatibleFiles),
                    subtitle: Text(l10n.hideIncompatibleFilesSubtitle),
                    value: settings.hideIncompatibleRemoteFiles,
                    onChanged: (value) {
                      if (value != null) {
                        bloc.add(
                          SettingsHideIncompatibleRemoteFilesChanged(value),
                        );
                      }
                    },
                  ),
                ),
                AppShowcase(
                  showcaseKey: _deletePodcastDownloadsKey,
                  title: l10n.deleteCompletedPodcastDownloads,
                  description: l10n.showcaseDownloadsDeleteCompletedDesc,
                  child: CheckboxListTile(
                    title: Text(l10n.deleteCompletedPodcastDownloads),
                    subtitle: Text(
                      l10n.deleteCompletedPodcastDownloadsSubtitle,
                    ),
                    value: settings.deleteCompletedPodcastDownloads,
                    onChanged: (value) {
                      if (value != null) {
                        bloc.add(
                          SettingsDeleteCompletedPodcastDownloadsChanged(value),
                        );
                      }
                    },
                  ),
                ),
                AppShowcase(
                  showcaseKey: _clearCacheKey,
                  title: l10n.clearDownloadCache,
                  description: l10n.showcaseDownloadsClearCacheDesc,
                  child: ListTile(
                    leading: _isClearingCache
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : const Icon(Icons.cleaning_services_outlined),
                    title: Text(l10n.clearDownloadCache),
                    subtitle: Text(l10n.clearDownloadCacheSubtitle),
                    enabled: !_isClearingCache,
                    onTap: () async {
                      setState(() {
                        _isClearingCache = true;
                      });
                      context.read<RemoteBloc>().add(
                        const RemoteClearCompletedDownloadsRequested(),
                      );
                      await Future.delayed(const Duration(milliseconds: 400));
                      unawaited(_loadStorageUsage());
                      if (mounted && context.mounted) {
                        setState(() {
                          _isClearingCache = false;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.downloadCacheCleared)),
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

/// Preview of DownloadsSettingsPage UI structure.
@PagePreview(name: 'DownloadsSettingsPage Preview')
Widget downloadsSettingsPagePreview() {
  return Scaffold(
    appBar: AppBar(title: const Text('Downloads Settings')),
    body: ListView(
      children: const [
        ListTile(title: Text('Download Quality'), trailing: Text('Lossless')),
        SwitchListTile(
          title: Text('Download over Wi-Fi only'),
          subtitle: Text(
            'Restrict background downloads and automatic update checks to Wi-Fi',
          ),
          value: false,
          onChanged: null,
        ),
        SwitchListTile(
          title: Text('Download Notifications'),
          subtitle: Text('Show download progress outside the app'),
          value: true,
          onChanged: null,
        ),
        ListTile(
          title: Text('Clear Cache'),
          subtitle: Text('Free up local storage'),
          trailing: Icon(Icons.delete_outline),
        ),
      ],
    ),
  );
}
