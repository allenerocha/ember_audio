// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:audio_metadata_reader/audio_metadata_reader.dart'
    show PictureType;

export 'package:audio_metadata_reader/audio_metadata_reader.dart'
    show PictureType;

/// Server protocol type.
enum ServerType {
  /// Secure Shell File Transfer Protocol.
  sftp,

  /// Subsonic / OpenSubsonic / Navidrome REST API.
  subsonic,

  /// Plex Media Server REST API.
  plex,
}

/// Track source origin.
enum TrackSource {
  /// Imported or scanned from local storage.
  local,

  /// Legacy remote source index. Kept for intEnum stability; migrated to [remote].
  @Deprecated('Use TrackSource.remote; legacy rows are migrated in schema 30')
  sftp,

  /// Downloaded or streamed from a remote server (SFTP, Subsonic, Plex).
  remote,
}

/// Download job lifecycle status.
enum DownloadStatus {
  /// Waiting to start.
  queued,

  /// Actively downloading.
  running,

  /// Finished successfully.
  completed,

  /// Failed and may be retried.
  failed,

  /// Cancelled by the user.
  cancelled,
}

/// Repeat mode for playback.
enum RepeatMode {
  /// Do not repeat.
  off,

  /// Repeat the entire queue.
  all,

  /// Repeat the current track.
  one,
}

/// Visualizer style identifiers.
enum VisualizerStyle {
  /// Vertical frequency bars.
  bars,

  /// Waveform line.
  waveform,

  /// Circular radial bars.
  circular,

  /// Vertical frequency bars displaying the album art.
  albumArtBars,
}

/// Theme preference.
enum ThemePreference {
  /// Follow system.
  system,

  /// Force light.
  light,

  /// Force dark.
  dark,
}

/// Surface design style.
enum SurfaceStyle {
  /// Follows the host platform (Liquid Glass on iOS/macOS, Material 3 on Android).
  adaptive,

  /// Google Material 3 tonal elevation containers.
  material3,

  /// Apple Liquid Glass (translucent blur with specular rim lighting).
  liquidGlass,
}

/// Style of download notifications.
enum DownloadNotificationStyle {
  /// Standard system notifications.
  notifications,

  /// Dynamic Island / Live Activities on supported platforms.
  liveActivities,
}

/// Named application color schemes.
enum AppThemeScheme {
  /// Default warm Ember palette.
  ember,

  /// Teal Pulse palette.
  pulse,

  /// Dracula dark palette.
  dracula,

  /// Synthwave / retro neon palette.
  synthwave,

  /// Aqua / cyan coastal palette.
  aqua,

  /// Monokai classic palette.
  monokai,

  /// Night Owl dark palette.
  nightOwl,

  /// Classic Vim green-on-black palette.
  vim,

  /// Nord arctic palette.
  nord,

  /// Solarized Dark palette.
  solarizedDark,

  /// Gruvbox dark palette.
  gruvbox,

  /// Tokyo Night palette.
  tokyoNight,

  /// Catppuccin Mocha palette.
  catppuccin,

  /// Ruby – deep crimson palette.
  ruby,

  /// Amethyst – violet / purple palette.
  amethyst,

  /// Sapphire – deep blue palette.
  sapphire,

  /// Emerald – deep green palette.
  emerald,

  /// Dynamic palette generated from current song's album art.
  dynamic,

  /// Coffee – mint #C0FFEE palette. Appended at the end for intEnum stability;
  /// UI ordering is controlled by [AppThemePalette.all].
  coffee,
}

/// UI Density options.
enum AppDensity {
  /// Spacious layout for large displays.
  spacious,

  /// Normal layout (default).
  normal,

  /// Compact layout for small displays.
  compact,
}

/// Extension methods for [AppDensity].
extension AppDensityX on AppDensity {
  /// Scaling factor for padding and margins.
  double get paddingScale {
    return switch (this) {
      .spacious => 1.25,
      .normal => 1.0,
      .compact => 0.75,
    };
  }

  /// Scales [value] according to [paddingScale].
  double scale(double value) => (value * paddingScale).roundToDouble();
}

/// Browse layout mode for library collections.
enum LayoutMode {
  /// Vertical list of rows (default).
  list,

  /// Grid of artwork tiles.
  tile,
}

/// Screen orientation lock preference.
enum OrientationLock {
  /// Follow device / system orientation settings (default).
  system,

  /// Lock the app to portrait orientation.
  portrait,

  /// Lock the app to landscape orientation.
  landscape,
}

/// Library artist grouping mode.
enum LibraryGroupingMode {
  /// Group by track artist (lists all contributing artists).
  artist,

  /// Group by album artist.
  albumArtist,

  /// Group by album.
  album,
}

/// Remote stream / download audio quality preference.
enum AudioQuality {
  /// Transcode to ~96 kbps.
  low,

  /// Transcode to ~160 kbps.
  medium,

  /// Transcode to ~320 kbps.
  high,

  /// Original / untranscoded file.
  lossless,
}

/// Helpers for [AudioQuality].
extension AudioQualityX on AudioQuality {
  /// Max bitrate in kbps, or `null` for lossless (no cap).
  int? get maxBitRateKbps => switch (this) {
    .low => 96,
    .medium => 160,
    .high => 320,
    .lossless => null,
  };

  /// Whether this quality requests server-side lossy transcoding.
  bool get isLossy => this != .lossless;

  /// Cache / filename suffix for this quality (empty for lossless).
  String get cacheSuffix {
    final br = maxBitRateKbps;
    return br == null ? '' : '_q$br';
  }
}

/// Sorting options for playlist tracks.
enum PlaylistSortOption {
  /// Sort by track title alphabetically.
  title,

  /// Sort by artist name alphabetically.
  artist,

  /// Sort by album name alphabetically.
  album,

  /// Sort by date added, oldest to newest.
  dateAddedAsc,

  /// Sort by date added, newest to oldest.
  dateAddedDesc,

  /// Custom manual reorder position.
  custom,
}

/// Sorting options for RSS feed episodes.
enum RssEpisodeSortOption {
  /// Newest first (release date descending).
  releaseDateDesc,

  /// Oldest first (release date ascending).
  releaseDateAsc,
}

/// Duration threshold for auto-offloading downloaded tracks and podcasts.
enum AutoOffloadDuration {
  /// Never auto-offload (default).
  never,

  /// Offload if not listened to in 1 week.
  oneWeek,

  /// Offload if not listened to in 1 month (30 days).
  oneMonth,

  /// Offload if not listened to in 6 months (180 days).
  sixMonths,

  /// Offload if not listened to in 1+ years (365 days).
  oneYear,
}

/// Helpers for [AutoOffloadDuration].
extension AutoOffloadDurationX on AutoOffloadDuration {
  /// Duration corresponding to this threshold, or `null` if [never].
  Duration? get duration => switch (this) {
    .never => null,
    .oneWeek => const Duration(days: 7),
    .oneMonth => const Duration(days: 30),
    .sixMonths => const Duration(days: 180),
    .oneYear => const Duration(days: 365),
  };
}

/// Maximum local storage budget allowed for downloaded audio media.
enum DownloadStorageLimit {
  /// No app-imposed cap (device free-space safety buffer still applies).
  unlimited,

  /// Up to 1 GB of downloaded audio.
  oneGb,

  /// Up to 2 GB of downloaded audio.
  twoGb,

  /// Up to 5 GB of downloaded audio.
  fiveGb,

  /// Up to 10 GB of downloaded audio.
  tenGb,

  /// Up to 25 GB of downloaded audio.
  twentyFiveGb,

  /// Up to 50 GB of downloaded audio.
  fiftyGb,
}

/// Helpers for [DownloadStorageLimit].
extension DownloadStorageLimitX on DownloadStorageLimit {
  static const int _bytesPerGb = 1024 * 1024 * 1024;

  /// Maximum allowed download bytes, or `null` for [unlimited].
  int? get maxBytes => switch (this) {
    .unlimited => null,
    .oneGb => 1 * _bytesPerGb,
    .twoGb => 2 * _bytesPerGb,
    .fiveGb => 5 * _bytesPerGb,
    .tenGb => 10 * _bytesPerGb,
    .twentyFiveGb => 25 * _bytesPerGb,
    .fiftyGb => 50 * _bytesPerGb,
  };
}

/// Duration for which "Only Play Downloaded Content Off Wi-Fi / Airplane Mode"
/// remains enabled before automatically turning off.
enum OfflineOnlyDuration {
  /// Remains enabled indefinitely until manually turned off (default).
  untilTurnedOff,

  /// Automatically turns off after 30 minutes.
  thirtyMinutes,

  /// Automatically turns off after 1 hour.
  oneHour,

  /// Automatically turns off after 2 hours.
  twoHours,

  /// Automatically turns off after 4 hours.
  fourHours,

  /// Automatically turns off after 8 hours.
  eightHours,

  /// Automatically turns off after 12 hours.
  twelveHours,

  /// Automatically turns off after 24 hours.
  twentyFourHours,
}

/// Helpers for [OfflineOnlyDuration].
extension OfflineOnlyDurationX on OfflineOnlyDuration {
  /// Timed duration before automatic turn-off, or `null` for [untilTurnedOff].
  Duration? get duration => switch (this) {
    .untilTurnedOff => null,
    .thirtyMinutes => const Duration(minutes: 30),
    .oneHour => const Duration(hours: 1),
    .twoHours => const Duration(hours: 2),
    .fourHours => const Duration(hours: 4),
    .eightHours => const Duration(hours: 8),
    .twelveHours => const Duration(hours: 12),
    .twentyFourHours => const Duration(hours: 24),
  };
}

/// Frequency interval for background RSS feed checks.
enum RssCheckInterval {
  /// Check every 15 minutes.
  fifteenMinutes,

  /// Check every 30 minutes.
  thirtyMinutes,

  /// Check every 1 hour.
  oneHour,

  /// Check every 4 hours.
  fourHours,

  /// Check every 6 hours.
  sixHours,

  /// Check every 12 hours.
  twelveHours,

  /// Check once per day.
  oncePerDay,
}

/// Helpers for [RssCheckInterval].
extension RssCheckIntervalX on RssCheckInterval {
  /// Duration corresponding to this check interval.
  Duration get duration => switch (this) {
    .fifteenMinutes => const Duration(minutes: 15),
    .thirtyMinutes => const Duration(minutes: 30),
    .oneHour => const Duration(hours: 1),
    .fourHours => const Duration(hours: 4),
    .sixHours => const Duration(hours: 6),
    .twelveHours => const Duration(hours: 12),
    .oncePerDay => const Duration(hours: 24),
  };
}

/// Loudness normalization target preset modeled after normalization standard.
enum NormalizationLevel {
  /// -19 dB LUFS target. Maximum dynamic range; ideal for quiet listening environments or classical music.
  quiet,

  /// -14 dB LUFS target. Default standard; balanced dynamic range and loudness.
  normal,

  /// -11 dB LUFS target. Higher perceived loudness with peak limiting; ideal for noisy environments.
  loud;

  /// Target integrated loudness in LUFS according to ITU-R BS.1770 / EBU R128.
  double get targetLufs => switch (this) {
    NormalizationLevel.quiet => -19.0,
    NormalizationLevel.normal => -14.0,
    NormalizationLevel.loud => -11.0,
  };

  /// Whether a peak limiter is engaged to prevent digital clipping when boosting (Loud mode).
  bool get limiterEnabled => this == NormalizationLevel.loud;
}

/// Extension on [PictureType] providing ID3 metadata values and helpers.
/// Values match https://exiftool.org/TagNames/ID3.html#PictureType
extension PictureTypeEx on PictureType {
  /// The integer ID3 picture type value (0 to 20).
  int get id3Value => index;

  /// Returns the corresponding [PictureType] for an ID3 numeric value (0 to 20).
  static PictureType fromId3Value(int value) {
    if (value >= 0 && value < PictureType.values.length) {
      return PictureType.values[value];
    }
    return PictureType.other;
  }
}
