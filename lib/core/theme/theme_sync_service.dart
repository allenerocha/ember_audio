// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/car_integration/data/car_integration_service.dart';
import 'package:ember_audio/features/home_widgets/data/home_widget_sync_service.dart';
import 'package:ember_audio/features/player/data/media_kit_audio_handler.dart';
import 'package:injectable/injectable.dart';

/// Pushes the active color scheme to widgets and CarPlay.
@lazySingleton
class ThemeSyncService {
  /// Creates the theme sync service.
  ThemeSyncService(
    this._homeWidgetSyncService,
    this._carIntegrationService,
    this._audioHandler,
  );

  final HomeWidgetSyncService _homeWidgetSyncService;
  final CarIntegrationService _carIntegrationService;
  final MediaKitAudioHandler _audioHandler;

  AppThemePalette? _lastApplied;

  /// Applies [palette] across native and car surfaces.
  ///
  /// No-ops when [palette] matches the last successfully applied values so
  /// shuffle/repeat/playback settings writes do not hit platform I/O.
  Future<void> apply(AppThemePalette palette) async {
    if (_lastApplied != null && _samePalette(_lastApplied!, palette)) {
      return;
    }
    _lastApplied = palette;
    await _homeWidgetSyncService.syncTheme(palette);
    await _carIntegrationService.applyTheme(palette);
    await _homeWidgetSyncService.sync(
      track: _audioHandler.currentTrack,
      isPlaying: _audioHandler.isPlaying,
      position: _audioHandler.mediaPlayer.state.position,
      duration: _audioHandler.mediaPlayer.state.duration,
    );
  }

  static bool _samePalette(AppThemePalette a, AppThemePalette b) {
    return a.scheme == b.scheme &&
        a.primary == b.primary &&
        a.secondary == b.secondary &&
        a.accent == b.accent &&
        a.background == b.background &&
        a.surface == b.surface &&
        a.onSurface == b.onSurface;
  }
}
