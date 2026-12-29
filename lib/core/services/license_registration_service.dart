// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Registers Ember Audio's AGPL-3.0 license, Section 7 exceptions, and
/// third-party LGPL media engine licenses with Flutter's [LicenseRegistry].
abstract final class LicenseRegistrationService {
  static bool _registered = false;

  /// Registers lazy license entries for Ember Audio, FFmpeg, and libmpv.
  ///
  /// **Purpose**: Ensures [showLicensePage] displays Ember Audio's full
  /// AGPL-3.0-or-later license and Section 7 additional permissions, along with
  /// required LGPL-3.0/LGPL-2.1 notices for dynamically linked FFmpeg and
  /// libmpv binaries bundled via `media_kit_libs_audio`.
  ///
  /// **Inputs**: None.
  /// **Outputs**: None.
  /// **Side effects**: Appends lazy license providers to [LicenseRegistry] once
  /// per process lifetime.
  static void register() {
    if (_registered) return;
    _registered = true;

    LicenseRegistry.addLicense(() async* {
      final agplText = await _loadAssetOrFallback(
        AppAssets.licenseAgpl,
        'GNU Affero General Public License v3.0 or later (AGPL-3.0-or-later).\n'
        'Full license available at: ${AppConstants.licenseUrl}',
      );
      final copyingIosText = await _loadAssetOrFallback(
        AppAssets.licenseCopyingIos,
        'See ${AppConstants.sourceRepositoryUrl} for Apple App Store Section 7 '
        'additional permissions.',
      );

      yield LicenseEntryWithLineBreaks(
        const ['Ember Audio'],
        'Copyright (C) 2026 Morning Light Development LLC\n'
        'Source Code: ${AppConstants.sourceRepositoryUrl}\n\n'
        'Ember Audio is free software: you can redistribute it and/or modify it '
        'under the terms of the GNU Affero General Public License as published '
        'by the Free Software Foundation, either version 3 of the License, or '
        '(at your option) any later version.\n\n'
        'This program is distributed in the hope that it will be useful, but '
        'WITHOUT ANY WARRANTY; without even the implied warranty of '
        'MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.\n\n'
        '$agplText\n\n'
        '$copyingIosText',
      );

      final lgpl3Text = await _loadAssetOrFallback(
        AppAssets.licenseLgpl3,
        'GNU Lesser General Public License v3.0 or later '
        '(https://www.gnu.org/licenses/lgpl-3.0.txt).',
      );
      final gpl3Text = await _loadAssetOrFallback(
        AppAssets.licenseGpl3,
        'GNU General Public License v3.0 '
        '(https://www.gnu.org/licenses/gpl-3.0.txt).',
      );

      yield LicenseEntryWithLineBreaks(
        const ['FFmpeg (via media_kit_libs_audio)'],
        'Ember Audio dynamically links FFmpeg libraries (libavcodec, '
        'libavformat, libavfilter, libavutil, libswresample, libswscale) '
        'compiled under the GNU Lesser General Public License version 3 or '
        'later (LGPL-3.0-or-later, built with --enable-version3 and without '
        '--enable-gpl).\n\n'
        'FFmpeg is a trademark of Fabrice Bellard, originator of the FFmpeg '
        'project (https://ffmpeg.org).\n\n'
        'Corresponding build recipes and upstream sources:\n'
        '- iOS (v0.6.0): https://github.com/media-kit/libmpv-darwin-build\n'
        '- Android (v1.1.8): https://github.com/media-kit/libmpv-android-audio-build\n\n'
        '$lgpl3Text\n\n'
        '$gpl3Text',
      );

      final lgpl21Text = await _loadAssetOrFallback(
        AppAssets.licenseLgpl21,
        'GNU Lesser General Public License v2.1 or later '
        '(https://www.gnu.org/licenses/old-licenses/lgpl-2.1.txt).',
      );

      yield LicenseEntryWithLineBreaks(
        const ['libmpv (via media_kit_libs_audio)'],
        'Ember Audio dynamically links libmpv compiled under the GNU Lesser '
        'General Public License version 2.1 or later (LGPL-2.1-or-later, '
        'built with -Dgpl=false).\n\n'
        'Upstream project: https://mpv.io\n'
        'Corresponding build recipes and upstream sources:\n'
        '- iOS (v0.6.0): https://github.com/media-kit/libmpv-darwin-build\n'
        '- Android (v1.1.8): https://github.com/media-kit/libmpv-android-audio-build\n\n'
        '$lgpl21Text',
      );

      yield const LicenseEntryWithLineBreaks(
        ['LottieFiles Community Animations'],
        'The following bundled animation assets are third-party creative works '
        'licensed separately under the Lottie Simple License '
        '(https://lottiefiles.com/page/license) and are not covered by '
        'AGPL-3.0:\n\n'
        '- assets/lottie/success_confetti.json (Success Confetti by Deepesh '
        'Reddy): https://lottiefiles.com/free-animation/success-confetti-f5PdexvrBK\n'
        '- assets/lottie/favorite.json (Like): '
        'https://lottiefiles.com/free-animation/like-oWZfadnX6c\n'
        '- assets/lottie/now_playing.json (Audio Playing Animation by Foluso '
        'Ayodele): https://lottiefiles.com/free-animation/audio-playing-animation-6zkYMvZEeT\n\n'
        'Any redistribution or derivative use of these animation files remains '
        'subject to the Lottie Simple License (https://lottiefiles.com/page/license), '
        'without additional restrictions and excluding use to replicate or '
        'develop a competing LottieFiles service.',
      );
    });
  }

  static Future<String> _loadAssetOrFallback(
    String assetPath,
    String fallback,
  ) async {
    try {
      return await rootBundle.loadString(assetPath);
    } catch (_) {
      return fallback;
    }
  }
}
