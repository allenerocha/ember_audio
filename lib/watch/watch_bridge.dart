// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:ember_audio/core/playback/playback_info.dart';

class WatchBridge {
  static const MethodChannel _channel = MethodChannel('com.emberaudio/watch');

  /// Sends playback information to the native watch extensions.
  static Future<void> sendPlaybackInfo(PlaybackInfo info) async {
    try {
      await _channel.invokeMethod('updatePlayback', jsonEncode(info.toJson()));
    } catch (_) {
      // ignore if watch not reachable
    }
  }

  /// Receives commands from native side (e.g., play, pause, next, previous).
  static void setMethodCallHandler(void Function(String command) handler) {
    _channel.setMethodCallHandler((call) async {
      handler(call.method);
    });
  }
}
