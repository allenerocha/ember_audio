// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/features/player/data/media_kit_audio_handler.dart';
import 'package:home_widget/home_widget.dart';
import 'package:injectable/injectable.dart';

/// Handles deep links from home widgets and Live Activities.
@lazySingleton
class PlaybackDeepLinkService {
  /// Creates the deep link service.
  PlaybackDeepLinkService(this._audioHandler);

  final MediaKitAudioHandler _audioHandler;
  StreamSubscription<Uri?>? _subscription;

  /// Starts listening for widget / Live Activity URL schemes.
  Future<void> start() async {
    await HomeWidget.setAppGroupId(AppConstants.appGroupId);
    final initial = await HomeWidget.initiallyLaunchedFromHomeWidget();
    if (initial != null) {
      await _handle(initial);
    }
    _subscription = HomeWidget.widgetClicked.listen(_handle);
  }

  Future<void> _handle(Uri? uri) async {
    if (uri == null) {
      return;
    }
    switch (uri.host) {
      case 'playpause':
        if (_audioHandler.isPlaying) {
          await _audioHandler.pause();
        } else {
          await _audioHandler.play();
        }
      case 'next':
        await _audioHandler.skipToNext();
      case 'previous':
        await _audioHandler.skipToPrevious();
    }
  }

  /// Cancels the subscription.
  Future<void> dispose() async {
    await _subscription?.cancel();
  }
}
