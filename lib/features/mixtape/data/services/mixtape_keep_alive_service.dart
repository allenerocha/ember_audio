// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Coordinates screen wake-lock, persisted Mixtape screen-on preference, and
/// Android foreground keep-alive while hosting a Mixtape session.
class MixtapeKeepAliveService {
  MixtapeKeepAliveService._() : _overrideDownloadKeepAlive = null;

  /// Shared singleton instance used across Mixtape hosting and Settings UI.
  static final MixtapeKeepAliveService shared = MixtapeKeepAliveService._();

  /// Creates an isolated instance for unit tests.
  @visibleForTesting
  MixtapeKeepAliveService.forTesting({
    DownloadKeepAliveService? downloadKeepAliveService,
  }) : _overrideDownloadKeepAlive = downloadKeepAliveService;

  static const String _keepScreenOnDefaultKey =
      'mixtape_keep_screen_on_default_v1';

  static const MethodChannel _keepAliveChannel = MethodChannel(
    'com.emberaudio.ember/keep_alive',
  );

  final DownloadKeepAliveService? _overrideDownloadKeepAlive;

  SharedPreferences? _preferences;
  bool _initialized = false;
  bool _androidForegroundHeld = false;

  /// Reactive notifier for the saved default Keep Screen On setting.
  final ValueNotifier<bool> keepScreenOnDefaultNotifier = ValueNotifier<bool>(
    true,
  );

  /// Override platform check in unit tests.
  @visibleForTesting
  static bool? debugOverrideIsAndroid;

  bool get _isAndroid => debugOverrideIsAndroid ?? Platform.isAndroid;

  /// Whether newly opened Mixtape host sessions should keep the screen awake
  /// by default (persisted in Settings -> Mixtape).
  bool get keepScreenOnDefault => keepScreenOnDefaultNotifier.value;

  /// Whether this service currently holds an Android foreground service lock.
  bool get isAndroidForegroundHeld => _androidForegroundHeld;

  /// Injects a [SharedPreferences] instance for deterministic tests.
  @visibleForTesting
  void setPreferencesForTesting(SharedPreferences preferences) {
    _preferences = preferences;
    _initialized = true;
    keepScreenOnDefaultNotifier.value =
        preferences.getBool(_keepScreenOnDefaultKey) ?? true;
  }

  /// Resets in-memory state for testing.
  @visibleForTesting
  void resetForTesting() {
    _preferences = null;
    _initialized = false;
    _androidForegroundHeld = false;
    keepScreenOnDefaultNotifier.value = true;
  }

  /// Loads the persisted Keep Screen On preference into memory.
  Future<void> ensureInitialized() async {
    if (_initialized && _preferences != null) return;
    try {
      final prefs = _preferences ?? await SharedPreferences.getInstance();
      _preferences = prefs;
      keepScreenOnDefaultNotifier.value =
          prefs.getBool(_keepScreenOnDefaultKey) ?? true;
      _initialized = true;
    } catch (_) {
      // Fall back to in-memory default when SharedPreferences plugin is unavailable.
    }
  }

  /// Persists the default Keep Screen On setting configured in Settings.
  Future<void> setKeepScreenOnDefault(bool enabled) async {
    keepScreenOnDefaultNotifier.value = enabled;
    try {
      final prefs = _preferences ?? await SharedPreferences.getInstance();
      _preferences = prefs;
      await prefs.setBool(_keepScreenOnDefaultKey, enabled);
    } catch (_) {
      // Retain in-memory value when persistence plugin is unavailable.
    }
  }

  /// Toggles native screen wake-lock (`isIdleTimerDisabled` on iOS,
  /// `FLAG_KEEP_SCREEN_ON` on Android) for the active host session.
  Future<void> setKeepScreenOn(bool enabled) async {
    try {
      await _keepAliveChannel.invokeMethod<void>('setKeepScreenOn', enabled);
    } catch (_) {
      // Safe no-op on unsupported platforms or tests without channel mocks.
    }
  }

  /// Acquires the shared Android foreground service while hosting a Local
  /// Wi-Fi Mixtape so Android does not suspend the embedded HTTP/WS server
  /// when backgrounded with no track playing.
  ///
  /// No-op on iOS and desktop platforms.
  Future<void> acquireAndroidHostForeground({
    required String title,
    required String body,
  }) async {
    if (!_isAndroid || _androidForegroundHeld) return;
    final service = _resolveDownloadKeepAlive();
    if (service == null) return;
    _androidForegroundHeld = true;
    try {
      await service.acquire(title: title, body: body);
    } catch (_) {
      _androidForegroundHeld = false;
    }
  }

  /// Releases the Android foreground service lock acquired for local hosting.
  Future<void> releaseAndroidHostForeground() async {
    if (!_androidForegroundHeld) return;
    _androidForegroundHeld = false;
    final service = _resolveDownloadKeepAlive();
    if (service == null) return;
    try {
      await service.release();
    } catch (_) {}
  }

  DownloadKeepAliveService? _resolveDownloadKeepAlive() {
    if (_overrideDownloadKeepAlive != null) {
      return _overrideDownloadKeepAlive;
    }
    try {
      if (getIt.isRegistered<DownloadKeepAliveService>()) {
        return getIt<DownloadKeepAliveService>();
      }
    } catch (_) {}
    return null;
  }
}
