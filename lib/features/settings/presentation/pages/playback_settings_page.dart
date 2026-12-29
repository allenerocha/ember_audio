// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/player/data/audio_equalizer_service.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/equalizer_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

/// Playback quality and behavior settings.
class PlaybackSettingsPage extends StatefulWidget {
  /// Creates the playback settings page.
  const PlaybackSettingsPage({super.key});

  @override
  State<PlaybackSettingsPage> createState() => _PlaybackSettingsPageState();
}

class _PlaybackSettingsPageState extends State<PlaybackSettingsPage> {
  final GlobalKey _streamingQualityKey = GlobalKey();
  final GlobalKey _resumePlaybackKey = GlobalKey();
  final GlobalKey _crossfadeKey = GlobalKey();
  final GlobalKey _normalizeVolumeKey = GlobalKey();
  final GlobalKey _autoRegenerateMoodKey = GlobalKey();
  final GlobalKey _offlineOnlyNoWifiKey = GlobalKey();
  final GlobalKey _equalizerTileKey = GlobalKey();

  String _audioQualityLabel(AppLocalizations l10n, AudioQuality quality) {
    return switch (quality) {
      .low => l10n.audioQualityLow,
      .medium => l10n.audioQualityMedium,
      .high => l10n.audioQualityHigh,
      .lossless => l10n.audioQualityLossless,
    };
  }

  String _normalizationLevelLabel(
    AppLocalizations l10n,
    NormalizationLevel level,
  ) {
    return switch (level) {
      .quiet => l10n.volumeLevelQuiet,
      .normal => l10n.volumeLevelNormal,
      .loud => l10n.volumeLevelLoud,
    };
  }

  String _normalizationLevelDescription(
    AppLocalizations l10n,
    NormalizationLevel level,
  ) {
    return switch (level) {
      .quiet => l10n.volumeLevelQuietDesc,
      .normal => l10n.volumeLevelNormalDesc,
      .loud => l10n.volumeLevelLoudDesc,
    };
  }

  String _offlineOnlyDurationLabel(
    AppLocalizations l10n,
    OfflineOnlyDuration duration,
  ) {
    return switch (duration) {
      .untilTurnedOff => l10n.offlineOnlyDurationUntilTurnedOff,
      .thirtyMinutes => l10n.offlineOnlyDuration30Min,
      .oneHour => l10n.offlineOnlyDuration1Hour,
      .twoHours => l10n.offlineOnlyDuration2Hours,
      .fourHours => l10n.offlineOnlyDuration4Hours,
      .eightHours => l10n.offlineOnlyDuration8Hours,
      .twelveHours => l10n.offlineOnlyDuration12Hours,
      .twentyFourHours => l10n.offlineOnlyDuration24Hours,
    };
  }

  String _offlineOnlyDurationDescription(
    BuildContext context,
    AppLocalizations l10n,
    PlayerSettingsEntity settings,
  ) {
    final expiresAtMs = settings.offlineOnlyExpiresAtMs;
    if (settings.offlineOnlyDuration == OfflineOnlyDuration.untilTurnedOff ||
        expiresAtMs == null) {
      return l10n.offlineOnlyDurationUntilTurnedOffDesc;
    }
    final expiresLocal = DateTime.fromMillisecondsSinceEpoch(
      expiresAtMs,
      isUtc: true,
    ).toLocal();
    final nowLocal = DateTime.now();
    final formattedTime = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(expiresLocal),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final isSameDay =
        expiresLocal.year == nowLocal.year &&
        expiresLocal.month == nowLocal.month &&
        expiresLocal.day == nowLocal.day;
    return isSameDay
        ? l10n.offlineOnlyTurnsOffAt(formattedTime)
        : l10n.offlineOnlyTurnsOffTomorrowAt(formattedTime);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.playbackSettings,
      showcaseKeys: [
        _streamingQualityKey,
        _resumePlaybackKey,
        _crossfadeKey,
        _normalizeVolumeKey,
        _autoRegenerateMoodKey,
        _offlineOnlyNoWifiKey,
        _equalizerTileKey,
      ],
      builder: (showcaseContext) => Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.playback,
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

            final isLargeText =
                MediaQuery.textScalerOf(context).scale(1.0) > 1.2;

            return ListView(
              children: [
                AppShowcase(
                  showcaseKey: _streamingQualityKey,
                  title: l10n.streamingQuality,
                  description: l10n.showcasePlaybackQualityDesc,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ).scaled(context),
                    child: isLargeText
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.streamingQuality,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              DropdownButton<AudioQuality>(
                                isExpanded: true,
                                itemHeight: null,
                                value: settings.streamingQuality,
                                items: AudioQuality.values
                                    .map(
                                      (q) => DropdownMenuItem(
                                        value: q,
                                        child: Text(
                                          _audioQualityLabel(l10n, q),
                                          softWrap: true,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    bloc.add(
                                      SettingsStreamingQualityChanged(value),
                                    );
                                  }
                                },
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.streamingQuality,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ),
                              DropdownButton<AudioQuality>(
                                value: settings.streamingQuality,
                                items: AudioQuality.values
                                    .map(
                                      (q) => DropdownMenuItem(
                                        value: q,
                                        child: Text(
                                          _audioQualityLabel(l10n, q),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    bloc.add(
                                      SettingsStreamingQualityChanged(value),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                  ),
                ),
                AppShowcase(
                  showcaseKey: _resumePlaybackKey,
                  title: l10n.resumePlayback,
                  description: l10n.showcasePlaybackBehaviorDesc,
                  child: CheckboxListTile(
                    title: Text(l10n.resumePlayback),
                    value: settings.resumePlayback,
                    onChanged: (value) {
                      if (value != null) {
                        bloc.add(SettingsResumePlaybackChanged(value));
                      }
                    },
                  ),
                ),
                AppShowcase(
                  showcaseKey: _crossfadeKey,
                  title: l10n.crossfade,
                  description: l10n.showcasePlaybackCrossfadeDesc,
                  child: CheckboxListTile(
                    title: Text(l10n.crossfade),
                    value: settings.crossfade,
                    onChanged: (value) {
                      if (value != null) {
                        bloc.add(SettingsCrossfadeChanged(value));
                      }
                    },
                  ),
                ),
                AppShowcase(
                  showcaseKey: _normalizeVolumeKey,
                  title: l10n.normalizeVolume,
                  description: l10n.showcasePlaybackNormalizeDesc,
                  child: CheckboxListTile(
                    title: Text(l10n.normalizeVolume),
                    subtitle: Text(l10n.normalizeVolumeSubtitle),
                    value: settings.normalizeVolume,
                    onChanged: (value) {
                      if (value != null) {
                        bloc.add(SettingsNormalizeVolumeChanged(value));
                      }
                    },
                  ),
                ),
                if (settings.normalizeVolume)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ).scaled(context),
                    child: isLargeText
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.volumeLevel,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _normalizationLevelDescription(
                                  l10n,
                                  settings.normalizationLevel,
                                ),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              DropdownButton<NormalizationLevel>(
                                isExpanded: true,
                                itemHeight: null,
                                value: settings.normalizationLevel,
                                items: NormalizationLevel.values
                                    .map(
                                      (lvl) => DropdownMenuItem(
                                        value: lvl,
                                        child: Text(
                                          _normalizationLevelLabel(l10n, lvl),
                                          softWrap: true,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    bloc.add(
                                      SettingsNormalizationLevelChanged(value),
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
                                  children: [
                                    Text(
                                      l10n.volumeLevel,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _normalizationLevelDescription(
                                        l10n,
                                        settings.normalizationLevel,
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              DropdownButton<NormalizationLevel>(
                                value: settings.normalizationLevel,
                                items: NormalizationLevel.values
                                    .map(
                                      (lvl) => DropdownMenuItem(
                                        value: lvl,
                                        child: Text(
                                          _normalizationLevelLabel(l10n, lvl),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    bloc.add(
                                      SettingsNormalizationLevelChanged(value),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                  ),
                AppShowcase(
                  showcaseKey: _autoRegenerateMoodKey,
                  title: l10n.autoRegenerateMoodPlaylists,
                  description: l10n.showcasePlaybackMoodPlaylistDesc,
                  child: CheckboxListTile(
                    title: Text(l10n.autoRegenerateMoodPlaylists),
                    value: settings.autoRegenerateMoodPlaylists,
                    onChanged: (value) {
                      if (value != null) {
                        bloc.add(
                          SettingsAutoRegenerateMoodPlaylistsChanged(value),
                        );
                      }
                    },
                  ),
                ),
                AppShowcase(
                  showcaseKey: _offlineOnlyNoWifiKey,
                  title: l10n.offlineOnlyWhenNoWifi,
                  description: l10n.showcasePlaybackOfflineOnlyDesc,
                  child: SwitchListTile(
                    key: const Key('playback_settings_offline_only_tile'),
                    title: Text(l10n.offlineOnlyWhenNoWifi),
                    subtitle: Text(l10n.offlineOnlyWhenNoWifiDesc),
                    value: settings.isOfflineOnlyActive,
                    onChanged: (value) {
                      bloc.add(SettingsOfflineOnlyWhenNoWifiChanged(value));
                    },
                  ),
                ),
                if (settings.isOfflineOnlyActive)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ).scaled(context),
                    child: isLargeText
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.offlineOnlyDuration,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _offlineOnlyDurationDescription(
                                  context,
                                  l10n,
                                  settings,
                                ),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              DropdownButton<OfflineOnlyDuration>(
                                key: const Key(
                                  'playback_settings_offline_only_duration_dropdown',
                                ),
                                isExpanded: true,
                                itemHeight: null,
                                value: settings.offlineOnlyDuration,
                                items: OfflineOnlyDuration.values
                                    .map(
                                      (duration) => DropdownMenuItem(
                                        value: duration,
                                        child: Text(
                                          _offlineOnlyDurationLabel(
                                            l10n,
                                            duration,
                                          ),
                                          softWrap: true,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    bloc.add(
                                      SettingsOfflineOnlyDurationChanged(value),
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
                                  children: [
                                    Text(
                                      l10n.offlineOnlyDuration,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _offlineOnlyDurationDescription(
                                        context,
                                        l10n,
                                        settings,
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              DropdownButton<OfflineOnlyDuration>(
                                key: const Key(
                                  'playback_settings_offline_only_duration_dropdown',
                                ),
                                value: settings.offlineOnlyDuration,
                                items: OfflineOnlyDuration.values
                                    .map(
                                      (duration) => DropdownMenuItem(
                                        value: duration,
                                        child: Text(
                                          _offlineOnlyDurationLabel(
                                            l10n,
                                            duration,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    bloc.add(
                                      SettingsOfflineOnlyDurationChanged(value),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                  ),
                const Divider(),
                AppShowcase(
                  showcaseKey: _equalizerTileKey,
                  title: l10n.equalizer,
                  description: l10n.showcasePlaybackEqualizerDesc,
                  child: ListTile(
                    key: const Key('playback_settings_equalizer_tile'),
                    leading: const Icon(Icons.equalizer),
                    title: Text(l10n.equalizer),
                    subtitle: Text(
                      settings.equalizerEnabled
                          ? AudioEqualizerService.getPresetDisplayName(
                              l10n,
                              settings.equalizerPreset,
                            )
                          : l10n.equalizerDescription,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const EqualizerPage(),
                        ),
                      );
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

/// Preview of PlaybackSettingsPage UI structure.
@PagePreview(name: 'PlaybackSettingsPage Preview')
Widget playbackSettingsPagePreview() {
  return Scaffold(
    appBar: AppBar(title: const Text('Playback Settings')),
    body: ListView(
      children: const [
        ListTile(title: Text('Streaming Quality'), trailing: Text('High')),
        CheckboxListTile(
          title: Text('Normalize Volume'),
          value: true,
          onChanged: null,
        ),
      ],
    ),
  );
}
