// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/services/orientation_lock_service.dart';
import 'package:ember_audio/core/services/playback_power_mode.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/core/theme/theme_sync_service.dart';
import 'package:ember_audio/features/player/data/audio_equalizer_service.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:injectable/injectable.dart';

/// Settings feature events.
sealed class SettingsEvent extends Equatable {
  /// Creates a settings event.
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

/// Subscribes to settings updates.
final class SettingsStarted extends SettingsEvent {
  /// Creates the event.
  const SettingsStarted();
}

/// Updates the light/dark/system preference.
final class SettingsThemeChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsThemeChanged(this.preference);

  /// New theme preference.
  final ThemePreference preference;

  @override
  List<Object?> get props => [preference];
}

/// Updates the named color scheme.
final class SettingsThemeSchemeChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsThemeSchemeChanged(this.scheme);

  /// New color scheme.
  final AppThemeScheme scheme;

  @override
  List<Object?> get props => [scheme];
}

/// Updates the UI density.
final class SettingsDensityChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsDensityChanged(this.density);

  /// New density.
  final AppDensity density;

  @override
  List<Object?> get props => [density];
}

/// Updates the browse layout mode.
final class SettingsLayoutModeChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsLayoutModeChanged(this.layoutMode);

  /// New layout mode.
  final LayoutMode layoutMode;

  @override
  List<Object?> get props => [layoutMode];
}

/// Updates the screen orientation lock preference.
final class SettingsOrientationLockChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsOrientationLockChanged(this.orientationLock);

  /// New orientation lock preference.
  final OrientationLock orientationLock;

  @override
  List<Object?> get props => [orientationLock];
}

/// Updates the library grouping mode.
final class SettingsLibraryGroupingChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsLibraryGroupingChanged(this.grouping);

  /// New grouping mode.
  final LibraryGroupingMode grouping;

  @override
  List<Object?> get props => [grouping];
}

/// Updates the locale override (`null` clears it).
final class SettingsLocaleChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsLocaleChanged(this.localeCode);

  /// Locale code such as `en_US`, or `null` for system.
  final String? localeCode;

  @override
  List<Object?> get props => [localeCode];
}

/// Updates the visualizer style.
final class SettingsVisualizerChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsVisualizerChanged(this.style);

  /// New visualizer style.
  final VisualizerStyle style;

  @override
  List<Object?> get props => [style];
}

/// Updates the maximum concurrent downloads limit.
final class SettingsMaxConcurrentDownloadsChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsMaxConcurrentDownloadsChanged(this.maxConcurrentDownloads);

  /// New limit.
  final int maxConcurrentDownloads;

  @override
  List<Object?> get props => [maxConcurrentDownloads];
}

/// Updates the streaming quality preference.
final class SettingsStreamingQualityChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsStreamingQualityChanged(this.quality);

  /// New streaming quality.
  final AudioQuality quality;

  @override
  List<Object?> get props => [quality];
}

/// Updates the download quality preference.
final class SettingsDownloadQualityChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsDownloadQualityChanged(this.quality);

  /// New download quality.
  final AudioQuality quality;

  @override
  List<Object?> get props => [quality];
}

/// Updates the download storage limit preference.
final class SettingsDownloadStorageLimitChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsDownloadStorageLimitChanged(this.limit);

  /// New storage limit.
  final DownloadStorageLimit limit;

  @override
  List<Object?> get props => [limit];
}

/// Updates the download over Wi-Fi only preference.
final class SettingsDownloadOverWifiOnlyChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsDownloadOverWifiOnlyChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates the download notifications enabled preference.
final class SettingsDownloadNotificationsEnabledChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsDownloadNotificationsEnabledChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates the download notification style preference.
final class SettingsDownloadNotificationStyleChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsDownloadNotificationStyleChanged(this.style);

  /// Notification style.
  final DownloadNotificationStyle style;

  @override
  List<Object?> get props => [style];
}

/// Updates the offline only when not on Wi-Fi playback preference.
final class SettingsOfflineOnlyWhenNoWifiChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsOfflineOnlyWhenNoWifiChanged(this.enabled, {this.duration});

  /// Enabled state.
  final bool enabled;

  /// Optional duration override to apply when enabling.
  final OfflineOnlyDuration? duration;

  @override
  List<Object?> get props => [enabled, duration];
}

/// Updates the duration for which offline-only playback off Wi-Fi stays enabled.
final class SettingsOfflineOnlyDurationChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsOfflineOnlyDurationChanged(this.duration);

  /// Selected duration before automatically turning off.
  final OfflineOnlyDuration duration;

  @override
  List<Object?> get props => [duration];
}

/// Checks whether a timed offline-only playback session has expired and turns
/// it off if so.
final class SettingsOfflineOnlyExpirationChecked extends SettingsEvent {
  /// Creates the event.
  const SettingsOfflineOnlyExpirationChecked();
}

/// Updates the Last.fm scrobbling enabled flag.
final class SettingsLastFmEnabledChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsLastFmEnabledChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates the ListenBrainz scrobbling enabled flag.
final class SettingsListenBrainzEnabledChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsListenBrainzEnabledChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates the scrobble podcasts preference.
final class SettingsScrobblePodcastsChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsScrobblePodcastsChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates the scrobble on Wi-Fi only preference.
final class SettingsScrobbleWifiOnlyChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsScrobbleWifiOnlyChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates the resume playback flag.
final class SettingsResumePlaybackChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsResumePlaybackChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates the crossfade flag.
final class SettingsCrossfadeChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsCrossfadeChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates the normalize volume flag.
final class SettingsNormalizeVolumeChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsNormalizeVolumeChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates the loudness normalization level preset.
final class SettingsNormalizationLevelChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsNormalizationLevelChanged(this.level);

  /// Target normalization preset (quiet, normal, loud).
  final NormalizationLevel level;

  @override
  List<Object?> get props => [level];
}

/// Updates the auto-regenerate mood playlists flag.
final class SettingsAutoRegenerateMoodPlaylistsChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsAutoRegenerateMoodPlaylistsChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates the hide incompatible SFTP files flag.
final class SettingsHideIncompatibleRemoteFilesChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsHideIncompatibleRemoteFilesChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates the Crashlytics opt-in state and marks prompt as answered.
final class SettingsCrashlyticsOptInChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsCrashlyticsOptInChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates the RSS auto-check background flag.
final class SettingsRssAutoCheckChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsRssAutoCheckChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates the RSS background check frequency interval.
final class SettingsRssCheckIntervalChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsRssCheckIntervalChanged(this.interval);

  /// Interval setting.
  final RssCheckInterval interval;

  @override
  List<Object?> get props => [interval];
}

/// Updates the RSS new episode notification flag.
final class SettingsRssNotifyNewEpisodesChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsRssNotifyNewEpisodesChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates the RSS auto-download new episodes flag.
final class SettingsRssAutoDownloadNewEpisodesChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsRssAutoDownloadNewEpisodesChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates whether RSS podcast episodes prefer 10-second skip/rewind controls
/// in lock screen and media center surfaces.
final class SettingsRssPreferSkipRewindControlsChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsRssPreferSkipRewindControlsChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates the delete completed podcast downloads flag.
final class SettingsDeleteCompletedPodcastDownloadsChanged
    extends SettingsEvent {
  /// Creates the event.
  const SettingsDeleteCompletedPodcastDownloadsChanged(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Updates the auto-offload duration threshold for unused downloads.
final class SettingsAutoOffloadDurationChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsAutoOffloadDurationChanged(this.duration);

  /// New duration threshold.
  final AutoOffloadDuration duration;

  @override
  List<Object?> get props => [duration];
}

/// Updates the active dynamic theme palette.
final class SettingsDynamicPaletteUpdated extends SettingsEvent {
  /// Creates the event.
  const SettingsDynamicPaletteUpdated(this.palette);

  /// Dynamic palette.
  final AppThemePalette palette;

  @override
  List<Object?> get props => [palette];
}

/// Toggles the graphic equalizer on or off.
final class SettingsEqualizerToggled extends SettingsEvent {
  /// Creates the event.
  const SettingsEqualizerToggled(this.enabled);

  /// Enabled state.
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Selects an equalizer preset.
final class SettingsEqualizerPresetSelected extends SettingsEvent {
  /// Creates the event.
  const SettingsEqualizerPresetSelected(this.preset);

  /// Preset identifier.
  final String preset;

  @override
  List<Object?> get props => [preset];
}

/// Updates gain of an individual equalizer frequency band.
final class SettingsEqualizerBandChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsEqualizerBandChanged({
    required this.frequency,
    required this.gain,
  });

  /// Center frequency in Hz.
  final int frequency;

  /// Gain in dB.
  final double gain;

  @override
  List<Object?> get props => [frequency, gain];
}

/// Updates bass boost gain in dB.
final class SettingsEqualizerBassBoostChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsEqualizerBassBoostChanged(this.gain);

  /// Boost gain in dB (0.0 to 12.0).
  final double gain;

  @override
  List<Object?> get props => [gain];
}

/// Updates treble boost gain in dB.
final class SettingsEqualizerTrebleBoostChanged extends SettingsEvent {
  /// Creates the event.
  const SettingsEqualizerTrebleBoostChanged(this.gain);

  /// Treble gain in dB (-12.0 to 12.0).
  final double gain;

  @override
  List<Object?> get props => [gain];
}

/// Saves a custom equalizer preset profile.
final class SettingsEqualizerCustomPresetSaved extends SettingsEvent {
  /// Creates the event.
  const SettingsEqualizerCustomPresetSaved({
    required this.name,
    required this.bands,
    this.bass = 0.0,
    this.treble = 0.0,
  });

  /// User-defined preset name.
  final String name;

  /// 10-band gain map in dB.
  final Map<int, double> bands;

  /// Bass boost gain in dB.
  final double bass;

  /// Treble boost gain in dB.
  final double treble;

  @override
  List<Object?> get props => [name, bands, bass, treble];
}

/// Deletes a custom equalizer preset.
final class SettingsEqualizerCustomPresetDeleted extends SettingsEvent {
  /// Creates the event.
  const SettingsEqualizerCustomPresetDeleted(this.name);

  /// Custom preset name.
  final String name;

  @override
  List<Object?> get props => [name];
}

/// Resets equalizer to Flat preset.
final class SettingsEqualizerReset extends SettingsEvent {
  /// Creates the event.
  const SettingsEqualizerReset();
}

/// Settings feature state.
class SettingsState extends Equatable {
  /// Creates settings state.
  const SettingsState({
    this.settings = PlayerSettingsEntity.defaults,
    this.isLoading = true,
    this.errorMessage,
    this.dynamicPalette,
  });

  /// Current settings.
  final PlayerSettingsEntity settings;

  /// Initial load flag.
  final bool isLoading;

  /// Optional error.
  final String? errorMessage;

  /// Active dynamic theme palette.
  final AppThemePalette? dynamicPalette;

  /// Copies with overrides.
  SettingsState copyWith({
    PlayerSettingsEntity? settings,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    AppThemePalette? dynamicPalette,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      dynamicPalette: dynamicPalette ?? this.dynamicPalette,
    );
  }

  @override
  List<Object?> get props => [
    settings,
    isLoading,
    errorMessage,
    dynamicPalette,
  ];
}

/// Bloc for application settings.
@injectable
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(
    this._repository,
    this._themeSyncService,
    this._crashlyticsService,
    PlayerSettingsEntity initialSettings, {
    OrientationLockService? orientationLockService,
  }) : _orientationLockService =
           orientationLockService ?? OrientationLockService(),
       super(SettingsState(settings: initialSettings, isLoading: false)) {
    on<SettingsStarted>(_onStarted);
    on<SettingsThemeChanged>(_onThemeChanged);
    on<SettingsThemeSchemeChanged>(_onThemeSchemeChanged);
    on<SettingsDensityChanged>(_onDensityChanged);
    on<SettingsLayoutModeChanged>(_onLayoutModeChanged);
    on<SettingsOrientationLockChanged>(_onOrientationLockChanged);
    on<SettingsLibraryGroupingChanged>(_onLibraryGroupingChanged);
    on<SettingsLocaleChanged>(_onLocaleChanged);
    on<SettingsVisualizerChanged>(_onVisualizerChanged);
    on<SettingsMaxConcurrentDownloadsChanged>(_onMaxConcurrentDownloadsChanged);
    on<SettingsStreamingQualityChanged>(_onStreamingQualityChanged);
    on<SettingsDownloadQualityChanged>(_onDownloadQualityChanged);
    on<SettingsDownloadStorageLimitChanged>(_onDownloadStorageLimitChanged);
    on<SettingsDownloadOverWifiOnlyChanged>(_onDownloadOverWifiOnlyChanged);
    on<SettingsDownloadNotificationsEnabledChanged>(
      _onDownloadNotificationsEnabledChanged,
    );
    on<SettingsDownloadNotificationStyleChanged>(
      _onDownloadNotificationStyleChanged,
    );
    on<SettingsOfflineOnlyWhenNoWifiChanged>(_onOfflineOnlyWhenNoWifiChanged);
    on<SettingsOfflineOnlyDurationChanged>(_onOfflineOnlyDurationChanged);
    on<SettingsOfflineOnlyExpirationChecked>(_onOfflineOnlyExpirationChecked);
    on<SettingsLastFmEnabledChanged>(_onLastFmEnabledChanged);
    on<SettingsListenBrainzEnabledChanged>(_onListenBrainzEnabledChanged);
    on<SettingsScrobblePodcastsChanged>(_onScrobblePodcastsChanged);
    on<SettingsScrobbleWifiOnlyChanged>(_onScrobbleWifiOnlyChanged);
    on<SettingsResumePlaybackChanged>(_onResumePlaybackChanged);
    on<SettingsCrossfadeChanged>(_onCrossfadeChanged);
    on<SettingsNormalizeVolumeChanged>(_onNormalizeVolumeChanged);
    on<SettingsNormalizationLevelChanged>(_onNormalizationLevelChanged);
    on<SettingsAutoRegenerateMoodPlaylistsChanged>(
      _onAutoRegenerateMoodPlaylistsChanged,
    );
    on<SettingsHideIncompatibleRemoteFilesChanged>(
      _onHideIncompatibleRemoteFilesChanged,
    );
    on<SettingsCrashlyticsOptInChanged>(_onCrashlyticsOptInChanged);
    on<SettingsDynamicPaletteUpdated>(_onDynamicPaletteUpdated);
    on<SettingsRssAutoCheckChanged>(_onRssAutoCheckChanged);
    on<SettingsRssCheckIntervalChanged>(_onRssCheckIntervalChanged);
    on<SettingsRssNotifyNewEpisodesChanged>(_onRssNotifyNewEpisodesChanged);
    on<SettingsRssAutoDownloadNewEpisodesChanged>(
      _onRssAutoDownloadNewEpisodesChanged,
    );
    on<SettingsRssPreferSkipRewindControlsChanged>(
      _onRssPreferSkipRewindControlsChanged,
    );
    on<SettingsDeleteCompletedPodcastDownloadsChanged>(
      _onDeleteCompletedPodcastDownloadsChanged,
    );
    on<SettingsAutoOffloadDurationChanged>(_onAutoOffloadDurationChanged);
    on<SettingsEqualizerToggled>(_onEqualizerToggled);
    on<SettingsEqualizerPresetSelected>(_onEqualizerPresetSelected);
    on<SettingsEqualizerBandChanged>(_onEqualizerBandChanged);
    on<SettingsEqualizerBassBoostChanged>(_onEqualizerBassBoostChanged);
    on<SettingsEqualizerTrebleBoostChanged>(_onEqualizerTrebleBoostChanged);
    on<SettingsEqualizerCustomPresetSaved>(_onEqualizerCustomPresetSaved);
    on<SettingsEqualizerCustomPresetDeleted>(_onEqualizerCustomPresetDeleted);
    on<SettingsEqualizerReset>(_onEqualizerReset);
  }

  final SettingsRepository _repository;
  final ThemeSyncService _themeSyncService;
  final CrashlyticsService _crashlyticsService;
  final OrientationLockService _orientationLockService;
  Timer? _offlineOnlyExpiryTimer;
  StreamSubscription<bool>? _foregroundSub;
  bool _isDisablingExpiredOfflineOnly = false;

  /// UTC clock used for computing and checking offline-only expiration times.
  @visibleForTesting
  DateTime Function() nowUtc = () => DateTime.now().toUtc();

  int _nowUtcMs() => nowUtc().toUtc().millisecondsSinceEpoch;

  /// Schedules or cancels the auto-disable timer for timed offline-only mode.
  void _syncOfflineOnlyExpiryTimer(PlayerSettingsEntity settings) {
    _offlineOnlyExpiryTimer?.cancel();
    _offlineOnlyExpiryTimer = null;

    if (!settings.offlineOnlyWhenNoWifi) return;
    final expiresAtMs = settings.offlineOnlyExpiresAtMs;
    if (expiresAtMs == null) return;

    final remainingMs = expiresAtMs - _nowUtcMs();
    if (remainingMs <= 0) {
      if (!_isDisablingExpiredOfflineOnly && !isClosed) {
        add(const SettingsOfflineOnlyExpirationChecked());
      }
      return;
    }

    _offlineOnlyExpiryTimer = Timer(Duration(milliseconds: remainingMs), () {
      if (!isClosed) {
        add(const SettingsOfflineOnlyExpirationChecked());
      }
    });
  }

  @override
  Future<void> close() {
    _offlineOnlyExpiryTimer?.cancel();
    _offlineOnlyExpiryTimer = null;
    _foregroundSub?.cancel();
    _foregroundSub = null;
    return super.close();
  }

  Future<void> _onStarted(
    SettingsStarted event,
    Emitter<SettingsState> emit,
  ) async {
    _syncOfflineOnlyExpiryTimer(state.settings);
    _foregroundSub?.cancel();
    if (getIt.isRegistered<PlaybackPowerMode>()) {
      _foregroundSub = getIt<PlaybackPowerMode>().foregroundStream.listen((
        isForeground,
      ) {
        if (isForeground && !isClosed) {
          add(const SettingsOfflineOnlyExpirationChecked());
        }
      });
    }

    await emit.forEach<PlayerSettingsEntity>(
      _repository.watchSettings(),
      onData: (settings) {
        _syncOfflineOnlyExpiryTimer(settings);
        // Only push native theme when the scheme changes — shuffle/repeat and
        // other playback flags share this row and must not hit widget I/O.
        if (settings.themeScheme != state.settings.themeScheme) {
          final palette =
              (settings.themeScheme == AppThemeScheme.dynamic &&
                  state.dynamicPalette != null)
              ? state.dynamicPalette!
              : AppThemePalette.of(settings.themeScheme);
          unawaited(_themeSyncService.apply(palette));
        }
        if (settings.orientationLock != state.settings.orientationLock) {
          unawaited(_orientationLockService.apply(settings.orientationLock));
        }
        return state.copyWith(
          settings: settings,
          isLoading: false,
          clearError: true,
        );
      },
      onError: (error, _) =>
          state.copyWith(isLoading: false, errorMessage: error.toString()),
    );
  }

  Future<void> _onThemeChanged(
    SettingsThemeChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(themePreference: event.preference);
    final result = await _repository.updateSettings(updated);
    await result.fold(
      onFailure: (failure) async =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) async {
        final palette =
            (settings.themeScheme == AppThemeScheme.dynamic &&
                state.dynamicPalette != null)
            ? state.dynamicPalette!
            : AppThemePalette.of(settings.themeScheme);
        await _themeSyncService.apply(palette);
        emit(state.copyWith(settings: settings, clearError: true));
      },
    );
  }

  Future<void> _onThemeSchemeChanged(
    SettingsThemeSchemeChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(themeScheme: event.scheme);
    final result = await _repository.updateSettings(updated);
    await result.fold(
      onFailure: (failure) async =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) async {
        final palette =
            (settings.themeScheme == AppThemeScheme.dynamic &&
                state.dynamicPalette != null)
            ? state.dynamicPalette!
            : AppThemePalette.of(settings.themeScheme);
        await _themeSyncService.apply(palette);
        emit(state.copyWith(settings: settings, clearError: true));
      },
    );
  }

  Future<void> _onDensityChanged(
    SettingsDensityChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(density: event.density);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onLayoutModeChanged(
    SettingsLayoutModeChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(layoutMode: event.layoutMode);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onOrientationLockChanged(
    SettingsOrientationLockChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(
      orientationLock: event.orientationLock,
    );
    final result = await _repository.updateSettings(updated);
    await result.fold(
      onFailure: (failure) async =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) async {
        await _orientationLockService.apply(settings.orientationLock);
        emit(state.copyWith(settings: settings, clearError: true));
      },
    );
  }

  Future<void> _onLibraryGroupingChanged(
    SettingsLibraryGroupingChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(libraryGrouping: event.grouping);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onLocaleChanged(
    SettingsLocaleChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(
      localeOverride: event.localeCode,
      clearLocale: event.localeCode == null,
    );
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onVisualizerChanged(
    SettingsVisualizerChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(visualizerStyle: event.style);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onMaxConcurrentDownloadsChanged(
    SettingsMaxConcurrentDownloadsChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(
      maxConcurrentDownloads: event.maxConcurrentDownloads,
    );
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onStreamingQualityChanged(
    SettingsStreamingQualityChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(streamingQuality: event.quality);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onDownloadQualityChanged(
    SettingsDownloadQualityChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(downloadQuality: event.quality);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onDownloadStorageLimitChanged(
    SettingsDownloadStorageLimitChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(downloadStorageLimit: event.limit);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onDownloadOverWifiOnlyChanged(
    SettingsDownloadOverWifiOnlyChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(
      downloadOverWifiOnly: event.enabled,
    );
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onDownloadNotificationsEnabledChanged(
    SettingsDownloadNotificationsEnabledChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(
      downloadNotificationsEnabled: event.enabled,
    );
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onDownloadNotificationStyleChanged(
    SettingsDownloadNotificationStyleChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(
      downloadNotificationStyle: event.style,
    );
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onOfflineOnlyWhenNoWifiChanged(
    SettingsOfflineOnlyWhenNoWifiChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final effectiveDuration =
        event.duration ?? state.settings.offlineOnlyDuration;
    final durationSpan = event.enabled ? effectiveDuration.duration : null;
    final expiresAtMs = durationSpan != null
        ? _nowUtcMs() + durationSpan.inMilliseconds
        : null;
    final updated = state.settings.copyWith(
      offlineOnlyWhenNoWifi: event.enabled,
      offlineOnlyDuration: effectiveDuration,
      offlineOnlyExpiresAtMs: expiresAtMs,
      clearOfflineOnlyExpiresAt: expiresAtMs == null,
    );
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) {
        _syncOfflineOnlyExpiryTimer(settings);
        emit(state.copyWith(settings: settings, clearError: true));
      },
    );
  }

  Future<void> _onOfflineOnlyDurationChanged(
    SettingsOfflineOnlyDurationChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final isEnabled = state.settings.offlineOnlyWhenNoWifi;
    final durationSpan = isEnabled ? event.duration.duration : null;
    final expiresAtMs = durationSpan != null
        ? _nowUtcMs() + durationSpan.inMilliseconds
        : null;
    final updated = state.settings.copyWith(
      offlineOnlyDuration: event.duration,
      offlineOnlyExpiresAtMs: expiresAtMs,
      clearOfflineOnlyExpiresAt: expiresAtMs == null,
    );
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) {
        _syncOfflineOnlyExpiryTimer(settings);
        emit(state.copyWith(settings: settings, clearError: true));
      },
    );
  }

  Future<void> _onOfflineOnlyExpirationChecked(
    SettingsOfflineOnlyExpirationChecked event,
    Emitter<SettingsState> emit,
  ) async {
    final current = state.settings;
    if (!current.offlineOnlyWhenNoWifi) return;
    final expiresAtMs = current.offlineOnlyExpiresAtMs;
    if (expiresAtMs == null) return;

    if (_nowUtcMs() < expiresAtMs) {
      // Still active; re-sync timer to guard against OS sleep drift.
      _syncOfflineOnlyExpiryTimer(current);
      return;
    }

    _offlineOnlyExpiryTimer?.cancel();
    _offlineOnlyExpiryTimer = null;
    _isDisablingExpiredOfflineOnly = true;
    try {
      final updated = current.copyWith(
        offlineOnlyWhenNoWifi: false,
        clearOfflineOnlyExpiresAt: true,
      );
      final result = await _repository.updateSettings(updated);
      result.fold(
        onFailure: (failure) =>
            emit(state.copyWith(errorMessage: failure.message)),
        onSuccess: (settings) =>
            emit(state.copyWith(settings: settings, clearError: true)),
      );
    } finally {
      _isDisablingExpiredOfflineOnly = false;
    }
  }

  Future<void> _onLastFmEnabledChanged(
    SettingsLastFmEnabledChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(lastFmEnabled: event.enabled);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onListenBrainzEnabledChanged(
    SettingsListenBrainzEnabledChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(listenBrainzEnabled: event.enabled);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onScrobblePodcastsChanged(
    SettingsScrobblePodcastsChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(scrobblePodcasts: event.enabled);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onScrobbleWifiOnlyChanged(
    SettingsScrobbleWifiOnlyChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(scrobbleWifiOnly: event.enabled);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onResumePlaybackChanged(
    SettingsResumePlaybackChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(resumePlayback: event.enabled);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onCrossfadeChanged(
    SettingsCrossfadeChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(crossfade: event.enabled);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onNormalizeVolumeChanged(
    SettingsNormalizeVolumeChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(normalizeVolume: event.enabled);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onNormalizationLevelChanged(
    SettingsNormalizationLevelChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(normalizationLevel: event.level);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onAutoRegenerateMoodPlaylistsChanged(
    SettingsAutoRegenerateMoodPlaylistsChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(
      autoRegenerateMoodPlaylists: event.enabled,
    );
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onHideIncompatibleRemoteFilesChanged(
    SettingsHideIncompatibleRemoteFilesChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(
      hideIncompatibleRemoteFiles: event.enabled,
    );
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onCrashlyticsOptInChanged(
    SettingsCrashlyticsOptInChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(
      crashlyticsEnabled: event.enabled,
      crashlyticsPrompted: true,
    );
    final result = await _repository.updateSettings(updated);
    await result.fold(
      onFailure: (failure) async =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) async {
        await _crashlyticsService.setCollectionEnabled(event.enabled);
        emit(state.copyWith(settings: settings, clearError: true));
      },
    );
  }

  Future<void> _onDynamicPaletteUpdated(
    SettingsDynamicPaletteUpdated event,
    Emitter<SettingsState> emit,
  ) async {
    await _themeSyncService.apply(event.palette);
    emit(state.copyWith(dynamicPalette: event.palette));
  }

  Future<void> _onRssAutoCheckChanged(
    SettingsRssAutoCheckChanged event,
    Emitter<SettingsState> emit,
  ) async {
    if (event.enabled &&
        state.settings.rssNotifyNewEpisodesEnabled &&
        (Platform.isAndroid || Platform.isIOS)) {
      final status = await FlutterForegroundTask.checkNotificationPermission();
      if (status != NotificationPermission.granted) {
        await FlutterForegroundTask.requestNotificationPermission();
      }
    }

    final updated = state.settings.copyWith(rssAutoCheckEnabled: event.enabled);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onRssCheckIntervalChanged(
    SettingsRssCheckIntervalChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(rssCheckInterval: event.interval);
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onRssNotifyNewEpisodesChanged(
    SettingsRssNotifyNewEpisodesChanged event,
    Emitter<SettingsState> emit,
  ) async {
    bool enabled = event.enabled;
    if (enabled && (Platform.isAndroid || Platform.isIOS)) {
      final status = await FlutterForegroundTask.checkNotificationPermission();
      if (status != NotificationPermission.granted) {
        final requested =
            await FlutterForegroundTask.requestNotificationPermission();
        if (requested != NotificationPermission.granted) {
          enabled = false;
          emit(
            state.copyWith(
              errorMessage:
                  'Notification permission required to receive episode notifications.',
            ),
          );
        }
      }
    }

    final updated = state.settings.copyWith(
      rssNotifyNewEpisodesEnabled: enabled,
    );
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onRssAutoDownloadNewEpisodesChanged(
    SettingsRssAutoDownloadNewEpisodesChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(
      rssAutoDownloadNewEpisodesEnabled: event.enabled,
    );
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onRssPreferSkipRewindControlsChanged(
    SettingsRssPreferSkipRewindControlsChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(
      rssPreferSkipRewindControls: event.enabled,
    );
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onDeleteCompletedPodcastDownloadsChanged(
    SettingsDeleteCompletedPodcastDownloadsChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(
      deleteCompletedPodcastDownloads: event.enabled,
    );
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onAutoOffloadDurationChanged(
    SettingsAutoOffloadDurationChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(
      autoOffloadDuration: event.duration,
    );
    final result = await _repository.updateSettings(updated);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (settings) =>
          emit(state.copyWith(settings: settings, clearError: true)),
    );
  }

  Future<void> _onEqualizerToggled(
    SettingsEqualizerToggled event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(equalizerEnabled: event.enabled);
    emit(state.copyWith(settings: updated));
    await _repository.updateSettings(updated);
  }

  Future<void> _onEqualizerPresetSelected(
    SettingsEqualizerPresetSelected event,
    Emitter<SettingsState> emit,
  ) async {
    final presetKey = event.preset;
    Map<int, double> targetBands;
    double bass = state.settings.bassBoost;
    double treble = state.settings.trebleBoost;

    if (AudioEqualizerService.kBuiltInPresets.containsKey(presetKey)) {
      final p = AudioEqualizerService.kBuiltInPresets[presetKey]!;
      targetBands = Map<int, double>.from(p.bands);
      bass = p.bassBoost;
      treble = p.trebleBoost;
    } else if (state.settings.customEqualizerPresets.containsKey(presetKey)) {
      targetBands = Map<int, double>.from(
        state.settings.customEqualizerPresets[presetKey]!,
      );
    } else {
      targetBands = AudioEqualizerService.flatBands;
    }

    final updated = state.settings.copyWith(
      equalizerPreset: presetKey,
      equalizerBands: targetBands,
      bassBoost: bass,
      trebleBoost: treble,
    );
    emit(state.copyWith(settings: updated));
    await _repository.updateSettings(updated);
  }

  Future<void> _onEqualizerBandChanged(
    SettingsEqualizerBandChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updatedBands = Map<int, double>.from(state.settings.equalizerBands);
    updatedBands[event.frequency] = event.gain.clamp(
      AudioEqualizerService.minGain,
      AudioEqualizerService.maxGain,
    );
    final updated = state.settings.copyWith(
      equalizerPreset: 'custom',
      equalizerBands: updatedBands,
    );
    emit(state.copyWith(settings: updated));
    await _repository.updateSettings(updated);
  }

  Future<void> _onEqualizerBassBoostChanged(
    SettingsEqualizerBassBoostChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(
      bassBoost: event.gain.clamp(0.0, 12.0),
      equalizerPreset: 'custom',
    );
    emit(state.copyWith(settings: updated));
    await _repository.updateSettings(updated);
  }

  Future<void> _onEqualizerTrebleBoostChanged(
    SettingsEqualizerTrebleBoostChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(
      trebleBoost: event.gain.clamp(-12.0, 12.0),
      equalizerPreset: 'custom',
    );
    emit(state.copyWith(settings: updated));
    await _repository.updateSettings(updated);
  }

  Future<void> _onEqualizerCustomPresetSaved(
    SettingsEqualizerCustomPresetSaved event,
    Emitter<SettingsState> emit,
  ) async {
    final updatedPresets = Map<String, Map<int, double>>.from(
      state.settings.customEqualizerPresets,
    );
    updatedPresets[event.name] = Map<int, double>.from(event.bands);
    final updated = state.settings.copyWith(
      equalizerPreset: event.name,
      equalizerBands: Map<int, double>.from(event.bands),
      bassBoost: event.bass,
      trebleBoost: event.treble,
      customEqualizerPresets: updatedPresets,
    );
    emit(state.copyWith(settings: updated));
    await _repository.updateSettings(updated);
  }

  Future<void> _onEqualizerCustomPresetDeleted(
    SettingsEqualizerCustomPresetDeleted event,
    Emitter<SettingsState> emit,
  ) async {
    final updatedPresets = Map<String, Map<int, double>>.from(
      state.settings.customEqualizerPresets,
    );
    updatedPresets.remove(event.name);
    final isCurrent = state.settings.equalizerPreset == event.name;
    final updated = state.settings.copyWith(
      equalizerPreset: isCurrent ? 'flat' : state.settings.equalizerPreset,
      equalizerBands: isCurrent
          ? AudioEqualizerService.flatBands
          : state.settings.equalizerBands,
      customEqualizerPresets: updatedPresets,
    );
    emit(state.copyWith(settings: updated));
    await _repository.updateSettings(updated);
  }

  Future<void> _onEqualizerReset(
    SettingsEqualizerReset event,
    Emitter<SettingsState> emit,
  ) async {
    final updated = state.settings.copyWith(
      equalizerPreset: 'flat',
      equalizerBands: AudioEqualizerService.flatBands,
      bassBoost: 0.0,
      trebleBoost: 0.0,
    );
    emit(state.copyWith(settings: updated));
    await _repository.updateSettings(updated);
  }
}
