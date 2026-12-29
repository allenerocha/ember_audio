// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Snapshot of the in-progress playback queue and position.
class PlaybackSession {
  /// Creates a playback session snapshot.
  const PlaybackSession({
    required this.queueTrackIds,
    required this.originalQueueTrackIds,
    required this.queueIndex,
    required this.positionMs,
  });

  /// Track IDs in current play order (post-shuffle if applicable).
  final List<String> queueTrackIds;

  /// Track IDs in original order before shuffle.
  final List<String> originalQueueTrackIds;

  /// Index of the current track in [queueTrackIds].
  final int queueIndex;

  /// Playback position within the current track.
  final int positionMs;

  /// Serializes to a JSON-compatible map.
  Map<String, Object?> toJson() => {
    'queueTrackIds': queueTrackIds,
    'originalQueueTrackIds': originalQueueTrackIds,
    'queueIndex': queueIndex,
    'positionMs': positionMs,
  };

  /// Deserializes from a JSON map.
  factory PlaybackSession.fromJson(Map<String, Object?> json) {
    List<String> readIds(Object? value) {
      if (value is! List) return const [];
      return value.whereType<String>().toList(growable: false);
    }

    return PlaybackSession(
      queueTrackIds: readIds(json['queueTrackIds']),
      originalQueueTrackIds: readIds(json['originalQueueTrackIds']),
      queueIndex: (json['queueIndex'] as num?)?.toInt() ?? 0,
      positionMs: (json['positionMs'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Persists and restores the last playback session across app restarts.
@lazySingleton
class PlaybackSessionStore {
  static const _key = 'playback_session';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _ensurePrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  /// Loads the last saved session, or `null` if none exists.
  Future<PlaybackSession?> load() async {
    final prefs = await _ensurePrefs();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final session = PlaybackSession.fromJson(
        Map<String, Object?>.from(decoded),
      );
      if (session.queueTrackIds.isEmpty) return null;
      return session;
    } on Object {
      return null;
    }
  }

  /// Persists [session], replacing any previous snapshot.
  Future<void> save(PlaybackSession session) async {
    if (session.queueTrackIds.isEmpty) {
      await clear();
      return;
    }
    final prefs = await _ensurePrefs();
    await prefs.setString(_key, jsonEncode(session.toJson()));
  }

  /// Removes any saved session.
  Future<void> clear() async {
    final prefs = await _ensurePrefs();
    await prefs.remove(_key);
  }
}
