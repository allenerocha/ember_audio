// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/mixtape/domain/entities/mixtape_permissions.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How Mixtape handles an existing upcoming playback queue when hosting starts.
enum MixtapeQueueStartBehavior {
  /// Ask the host each time upcoming tracks are present.
  ask,

  /// Always clear upcoming tracks and start with a fresh Mixtape queue.
  startNew,

  /// Always keep the current upcoming tracks in the Mixtape queue.
  useCurrent,
}

/// Persisted user preferences for Mixtape hosting and guest moderation.
class MixtapeSettings extends Equatable {
  /// Creates a [MixtapeSettings] snapshot.
  const MixtapeSettings({
    this.defaultHostNickname = defaultNickname,
    this.defaultIsCloud = true,
    this.queueStartBehavior = MixtapeQueueStartBehavior.ask,
    this.hideExplicitFromGuests = false,
    this.defaultPermissions = const MixtapePermissions(),
    this.lockGuestNicknamesByDefault = false,
    this.maxGuests = defaultMaxGuests,
    this.maxQueueLength = defaultMaxQueueLength,
    this.customRelayHost,
    this.localServerPort = defaultLocalPort,
  });

  /// Default host display name when no custom name is configured.
  static const String defaultNickname = 'Host';

  /// Default maximum concurrent guests allowed per session.
  static const int defaultMaxGuests = 32;

  /// Default maximum queued tracks allowed per session.
  static const int defaultMaxQueueLength = 200;

  /// Default Local Wi-Fi HTTP/WebSocket port.
  static const int defaultLocalPort = 8080;

  /// Default settings instance matching baseline app behavior.
  static const MixtapeSettings defaults = MixtapeSettings();

  /// Allowed preset values for [maxGuests].
  static const List<int> maxGuestsOptions = [4, 8, 16, 32, 64];

  /// Allowed preset values for [maxQueueLength].
  static const List<int> maxQueueLengthOptions = [25, 50, 100, 200, 500];

  /// Default nickname pre-filled on the Mixtape host form.
  final String defaultHostNickname;

  /// Whether Mixtape hosting defaults to Cloud mode (`true`) or Local Wi-Fi (`false`).
  final bool defaultIsCloud;

  /// Behavior when starting a Mixtape while upcoming tracks are already queued.
  final MixtapeQueueStartBehavior queueStartBehavior;

  /// When `true`, explicit tracks are hidden from guest Mixtape search and `queue_add`.
  final bool hideExplicitFromGuests;

  /// Default guest permissions applied whenever a new session starts.
  final MixtapePermissions defaultPermissions;

  /// When `true`, newly joining guests have their assigned nickname locked by default.
  final bool lockGuestNicknamesByDefault;

  /// Maximum number of guests permitted in a hosted session (`1..64`).
  final int maxGuests;

  /// Maximum upcoming queue length for guest submissions (`10..500`).
  final int maxQueueLength;

  /// Optional custom self-hosted Cloudflare relay domain (`null` = official `api.emberaud.io`).
  final String? customRelayHost;

  /// TCP port used by the embedded Local Wi-Fi server (`1024..65535`).
  final int localServerPort;

  /// Whether a non-official self-hosted relay domain is configured.
  bool get hasCustomRelay =>
      customRelayHost != null &&
      customRelayHost!.trim().isNotEmpty &&
      customRelayHost!.trim() != 'api.emberaud.io';

  /// Returns a copy with specified fields replaced.
  MixtapeSettings copyWith({
    String? defaultHostNickname,
    bool? defaultIsCloud,
    MixtapeQueueStartBehavior? queueStartBehavior,
    bool? hideExplicitFromGuests,
    MixtapePermissions? defaultPermissions,
    bool? lockGuestNicknamesByDefault,
    int? maxGuests,
    int? maxQueueLength,
    String? customRelayHost,
    bool clearCustomRelayHost = false,
    int? localServerPort,
  }) {
    return MixtapeSettings(
      defaultHostNickname: defaultHostNickname ?? this.defaultHostNickname,
      defaultIsCloud: defaultIsCloud ?? this.defaultIsCloud,
      queueStartBehavior: queueStartBehavior ?? this.queueStartBehavior,
      hideExplicitFromGuests:
          hideExplicitFromGuests ?? this.hideExplicitFromGuests,
      defaultPermissions: defaultPermissions ?? this.defaultPermissions,
      lockGuestNicknamesByDefault:
          lockGuestNicknamesByDefault ?? this.lockGuestNicknamesByDefault,
      maxGuests: maxGuests ?? this.maxGuests,
      maxQueueLength: maxQueueLength ?? this.maxQueueLength,
      customRelayHost: clearCustomRelayHost
          ? null
          : (customRelayHost ?? this.customRelayHost),
      localServerPort: localServerPort ?? this.localServerPort,
    );
  }

  @override
  List<Object?> get props => [
    defaultHostNickname,
    defaultIsCloud,
    queueStartBehavior,
    hideExplicitFromGuests,
    defaultPermissions,
    lockGuestNicknamesByDefault,
    maxGuests,
    maxQueueLength,
    customRelayHost,
    localServerPort,
  ];
}

/// Persists and broadcasts [MixtapeSettings] via `SharedPreferences`.
class MixtapeSettingsService {
  MixtapeSettingsService._();

  /// Shared singleton instance used across Mixtape hosting and Settings UI.
  static final MixtapeSettingsService shared = MixtapeSettingsService._();

  /// Creates an isolated instance for unit tests.
  @visibleForTesting
  MixtapeSettingsService.forTesting();

  static const String _keyDefaultNickname = 'mixtape_default_host_nickname_v1';
  static const String _keyDefaultIsCloud = 'mixtape_default_is_cloud_v1';
  static const String _keyQueueStartBehavior =
      'mixtape_queue_start_behavior_v1';
  static const String _keyHideExplicit = 'mixtape_hide_explicit_guests_v1';
  static const String _keyPermPlayback = 'mixtape_perm_playback_v1';
  static const String _keyPermReorder = 'mixtape_perm_reorder_v1';
  static const String _keyPermSubmissions = 'mixtape_perm_submissions_v1';
  static const String _keyPermRemove = 'mixtape_perm_remove_v1';
  static const String _keyLockGuestNames = 'mixtape_lock_guest_names_v1';
  static const String _keyMaxGuests = 'mixtape_max_guests_v1';
  static const String _keyMaxQueueLength = 'mixtape_max_queue_length_v1';
  static const String _keyCustomRelay = 'ember_custom_mixtape_relay';
  static const String _keyLocalPort = 'mixtape_local_server_port_v1';

  SharedPreferences? _preferences;
  bool _initialized = false;

  /// Reactive notifier emitting the latest [MixtapeSettings].
  final ValueNotifier<MixtapeSettings> settingsNotifier =
      ValueNotifier<MixtapeSettings>(MixtapeSettings.defaults);

  /// Current [MixtapeSettings] snapshot.
  MixtapeSettings get settings => settingsNotifier.value;

  /// Injects a [SharedPreferences] instance and loads values for tests.
  @visibleForTesting
  void setPreferencesForTesting(SharedPreferences preferences) {
    _preferences = preferences;
    _initialized = true;
    _loadFromPrefs(preferences);
  }

  /// Resets in-memory state back to defaults for tests.
  @visibleForTesting
  void resetForTesting() {
    _preferences = null;
    _initialized = false;
    settingsNotifier.value = MixtapeSettings.defaults;
  }

  /// Loads persisted settings once into memory.
  Future<void> ensureInitialized() async {
    if (_initialized && _preferences != null) return;
    try {
      final prefs = _preferences ?? await SharedPreferences.getInstance();
      _preferences = prefs;
      _loadFromPrefs(prefs);
      _initialized = true;
    } catch (_) {
      // Fall back to defaults when SharedPreferences plugin is unavailable.
    }
  }

  void _loadFromPrefs(SharedPreferences prefs) {
    final rawNickname = prefs.getString(_keyDefaultNickname);
    final sanitizedNickname = _sanitizeNickname(rawNickname);

    final behaviorName = prefs.getString(_keyQueueStartBehavior);
    final behavior = MixtapeQueueStartBehavior.values.firstWhere(
      (b) => b.name == behaviorName,
      orElse: () => MixtapeQueueStartBehavior.ask,
    );

    final rawRelay = prefs.getString(_keyCustomRelay);
    final cleanRelay = _normalizeRelayHost(rawRelay);

    final savedMaxGuests =
        prefs.getInt(_keyMaxGuests) ?? MixtapeSettings.defaultMaxGuests;
    final savedMaxQueue =
        prefs.getInt(_keyMaxQueueLength) ??
        MixtapeSettings.defaultMaxQueueLength;
    final savedPort =
        prefs.getInt(_keyLocalPort) ?? MixtapeSettings.defaultLocalPort;

    settingsNotifier.value = MixtapeSettings(
      defaultHostNickname: sanitizedNickname,
      defaultIsCloud: prefs.getBool(_keyDefaultIsCloud) ?? true,
      queueStartBehavior: behavior,
      hideExplicitFromGuests: prefs.getBool(_keyHideExplicit) ?? false,
      defaultPermissions: MixtapePermissions(
        guestsCanControlPlayback: prefs.getBool(_keyPermPlayback) ?? false,
        guestsCanReorderQueue: prefs.getBool(_keyPermReorder) ?? true,
        allowGuestSubmissions: prefs.getBool(_keyPermSubmissions) ?? true,
        guestsCanRemoveTracks: prefs.getBool(_keyPermRemove) ?? false,
      ),
      lockGuestNicknamesByDefault: prefs.getBool(_keyLockGuestNames) ?? false,
      maxGuests: savedMaxGuests.clamp(1, 64),
      maxQueueLength: savedMaxQueue.clamp(10, 500),
      customRelayHost: cleanRelay,
      localServerPort: _validatePort(savedPort),
    );
  }

  /// Updates the default host nickname.
  Future<void> setDefaultHostNickname(String nickname) async {
    final cleaned = _sanitizeNickname(nickname);
    await _update(
      settings.copyWith(defaultHostNickname: cleaned),
      (prefs) => prefs.setString(_keyDefaultNickname, cleaned),
    );
  }

  /// Updates the default hosting mode (`true` = Cloud, `false` = Local Wi-Fi).
  Future<void> setDefaultIsCloud(bool isCloud) async {
    await _update(
      settings.copyWith(defaultIsCloud: isCloud),
      (prefs) => prefs.setBool(_keyDefaultIsCloud, isCloud),
    );
  }

  /// Updates queue behavior when starting a Mixtape with upcoming tracks.
  Future<void> setQueueStartBehavior(MixtapeQueueStartBehavior behavior) async {
    await _update(
      settings.copyWith(queueStartBehavior: behavior),
      (prefs) => prefs.setString(_keyQueueStartBehavior, behavior.name),
    );
  }

  /// Updates whether explicit tracks are hidden from guest Mixtape searches.
  Future<void> setHideExplicitFromGuests(bool hide) async {
    await _update(
      settings.copyWith(hideExplicitFromGuests: hide),
      (prefs) => prefs.setBool(_keyHideExplicit, hide),
    );
  }

  /// Updates default session permissions applied to newly hosted sessions.
  Future<void> setDefaultPermissions(MixtapePermissions permissions) async {
    await _update(settings.copyWith(defaultPermissions: permissions), (
      prefs,
    ) async {
      await prefs.setBool(
        _keyPermPlayback,
        permissions.guestsCanControlPlayback,
      );
      await prefs.setBool(_keyPermReorder, permissions.guestsCanReorderQueue);
      await prefs.setBool(
        _keyPermSubmissions,
        permissions.allowGuestSubmissions,
      );
      await prefs.setBool(_keyPermRemove, permissions.guestsCanRemoveTracks);
    });
  }

  /// Updates whether guest nicknames are locked by default upon joining.
  Future<void> setLockGuestNicknamesByDefault(bool locked) async {
    await _update(
      settings.copyWith(lockGuestNicknamesByDefault: locked),
      (prefs) => prefs.setBool(_keyLockGuestNames, locked),
    );
  }

  /// Updates maximum allowed guests per session (clamped to `1..64`).
  Future<void> setMaxGuests(int value) async {
    final clamped = value.clamp(1, 64);
    await _update(
      settings.copyWith(maxGuests: clamped),
      (prefs) => prefs.setInt(_keyMaxGuests, clamped),
    );
  }

  /// Updates maximum queue length for guest submissions (clamped to `10..500`).
  Future<void> setMaxQueueLength(int value) async {
    final clamped = value.clamp(10, 500);
    await _update(
      settings.copyWith(maxQueueLength: clamped),
      (prefs) => prefs.setInt(_keyMaxQueueLength, clamped),
    );
  }

  /// Updates or clears the custom self-hosted Cloud relay domain.
  Future<void> setCustomRelayHost(String? host) async {
    final clean = _normalizeRelayHost(host);
    await _update(
      clean == null
          ? settings.copyWith(clearCustomRelayHost: true)
          : settings.copyWith(customRelayHost: clean),
      (prefs) async {
        if (clean == null) {
          await prefs.remove(_keyCustomRelay);
        } else {
          await prefs.setString(_keyCustomRelay, clean);
        }
      },
    );
  }

  /// Updates the Local Wi-Fi HTTP/WebSocket server port (`1024..65535`).
  Future<void> setLocalServerPort(int port) async {
    final valid = _validatePort(port);
    await _update(
      settings.copyWith(localServerPort: valid),
      (prefs) => prefs.setInt(_keyLocalPort, valid),
    );
  }

  Future<void> _update(
    MixtapeSettings next,
    Future<void> Function(SharedPreferences prefs) write,
  ) async {
    settingsNotifier.value = next;
    try {
      final prefs = _preferences ?? await SharedPreferences.getInstance();
      _preferences = prefs;
      await write(prefs);
    } catch (_) {
      // Retain in-memory setting if persistence plugin is unavailable.
    }
  }

  static String _sanitizeNickname(String? raw) {
    final cleaned = (raw ?? '')
        .replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '')
        .trim();
    if (cleaned.isEmpty) return MixtapeSettings.defaultNickname;
    return cleaned.length > 32 ? cleaned.substring(0, 32) : cleaned;
  }

  static String? _normalizeRelayHost(String? raw) {
    if (raw == null) return null;
    final cleaned = raw
        .trim()
        .replaceAll('https://', '')
        .replaceAll('http://', '')
        .split('/')
        .first
        .trim();
    if (cleaned.isEmpty || cleaned == 'api.emberaud.io') return null;
    return cleaned;
  }

  static int _validatePort(int port) {
    if (port < 1024 || port > 65535) {
      return MixtapeSettings.defaultLocalPort;
    }
    return port;
  }
}
