// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

/// Supported media file extensions for library import and playback.
abstract final class MediaFormats {
  /// Audio extensions accepted by the player.
  static const Set<String> supportedExtensions = {
    'flac',
    'm4a',
    'alac',
    'mp3',
    'wav',
    'ogg',
  };

  /// High quality / lossless audio formats.
  static const Set<String> highQualityExtensions = {'flac', 'alac', 'wav'};

  /// Returns `true` when [extension] is a high quality audio format.
  static bool isHighQuality(String extension) {
    final normalized = extension.toLowerCase().replaceFirst('.', '');
    return highQualityExtensions.contains(normalized);
  }

  /// Returns `true` when [extension] is a supported media extension.
  static bool isSupported(String extension) {
    final normalized = extension.toLowerCase().replaceFirst('.', '');
    return supportedExtensions.contains(normalized);
  }
}

/// Shared application constants.
abstract final class AppConstants {
  /// iOS App Group used by home widgets.
  static const String appGroupId = 'group.com.emberaudio.ember';

  /// Home widget Android provider / iOS kind name.
  static const String homeWidgetName = 'EmberWidget';

  /// Fully qualified Android `AppWidgetProvider` class name.
  ///
  /// Must use the Kotlin/Java package (`namespace`), not `applicationId`.
  static const String homeWidgetAndroidQualifiedName =
      'dev.morninglight.ember_audio.EmberWidget';

  /// URL scheme for widget deep links.
  static const String urlScheme = 'emberaudio';

  /// Default SFTP port.
  static const int defaultSftpPort = 22;

  /// Maximum download retry attempts.
  static const int maxDownloadRetries = 5;

  /// Minimum free device storage (500 MB) preserved before allowing downloads.
  static const int minFreeStorageBytes = 500 * 1024 * 1024;

  /// MethodChannel name for querying native filesystem available space.
  static const String storageMethodChannel = 'com.emberaudio.ember/storage';

  /// Official public source code repository URL.
  static const String sourceRepositoryUrl =
      'https://github.com/Morning-Light-Development-LLC/ember_audio';

  /// Direct URL to the project license file in the repository.
  static const String licenseUrl =
      'https://github.com/Morning-Light-Development-LLC/ember_audio/blob/main/LICENSE.md';

  /// Official privacy policy URL.
  static const String privacyPolicyUrl = 'https://emberaudio.io';

  /// Apple Standard EULA URL (Apple App Store binary distributions only).
  static const String appleStandardEulaUrl =
      'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/';
}

/// Application asset paths.
abstract final class AppAssets {
  /// MetaBrainz / MusicBrainz logo SVG without text.
  static const String metaBrainzLogoNoTextSvg =
      'assets/svg/MetaBrainz_logo_no_text.svg';

  /// E explicit SVG
  static const String explicit = 'assets/svg/explicit.svg';

  // HQ high quality SVG
  static const String highQuality = 'assets/svg/high_quality.svg';

  // HQ off high quality SVG
  static const String highQualityOff = 'assets/svg/high_quality_off.svg';

  // App icon SVG
  static const String appIcon = 'assets/svg/icon.svg';

  // Icon for a track that is not favorited
  static const String heartOutline = 'assets/svg/heart_outline.svg';

  // Icon for a favorited track
  static const String heartFilled = 'assets/svg/heart_filled.svg';

  // Now Playing animation
  static const String nowPlaying = 'assets/lottie/now_playing.json';

  // Success checkmark with confetti animation
  static const String successConfetti = 'assets/lottie/success_confetti.json';

  // Animated icon for launch screen
  static const String animatedIcon = 'assets/lottie/animated_icon.json';

  // Animated favorite animation
  static const String animatedFavorite = 'assets/lottie/favorite.json';

  /// Full GNU AGPL-3.0 license and Section 7 additional permissions.
  static const String licenseAgpl = 'LICENSE.md';

  /// Apple App Store Section 7 additional permission notice.
  static const String licenseCopyingIos = 'COPYING.iOS';

  /// GNU LGPL-3.0 license text (FFmpeg via media_kit_libs_audio).
  static const String licenseLgpl3 = 'assets/licenses/LGPL-3.0.txt';

  /// GNU GPL-3.0 license text (incorporated by reference into LGPL-3.0).
  static const String licenseGpl3 = 'assets/licenses/GPL-3.0.txt';

  /// GNU LGPL-2.1 license text (libmpv via media_kit_libs_audio).
  static const String licenseLgpl21 = 'assets/licenses/LGPL-2.1.txt';
}
