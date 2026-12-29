// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Where the current queue was started from (playlist, album or artist).
///
/// All fields are null when the queue was started from an ad-hoc source.
class PlaybackOrigin {
  /// Creates a playback origin snapshot.
  const PlaybackOrigin({
    this.playlistId,
    this.playlistName,
    this.albumArtistKey,
    this.albumKey,
    this.artistKey,
  });

  /// Playlist id when playing from a playlist.
  final String? playlistId;

  /// Playlist name when playing from a playlist.
  final String? playlistName;

  /// Album artist key when playing from an album.
  final String? albumArtistKey;

  /// Album key when playing from an album.
  final String? albumKey;

  /// Artist key when playing from an artist.
  final String? artistKey;

  /// Whether no origin is bound.
  bool get isEmpty =>
      playlistId == null &&
      (albumArtistKey == null || albumKey == null) &&
      artistKey == null;

  Map<String, Object?> toJson() => {
    'playlistId': playlistId,
    'playlistName': playlistName,
    'albumArtistKey': albumArtistKey,
    'albumKey': albumKey,
    'artistKey': artistKey,
  };

  /// Deserializes from a JSON map.
  factory PlaybackOrigin.fromJson(Map<String, Object?> json) {
    return PlaybackOrigin(
      playlistId: json['playlistId'] as String?,
      playlistName: json['playlistName'] as String?,
      albumArtistKey: json['albumArtistKey'] as String?,
      albumKey: json['albumKey'] as String?,
      artistKey: json['artistKey'] as String?,
    );
  }
}

/// Persists the queue origin so playlist/album/artist play state survives
/// app restarts. Failures are swallowed: origin is a UI nicety, not critical.
class PlaybackOriginStore {
  static const _key = 'playback_origin';

  /// Shared singleton store used across UI, CarPlay, and assistant playback.
  static final PlaybackOriginStore shared = PlaybackOriginStore();

  final StreamController<PlaybackOrigin> _originController =
      StreamController<PlaybackOrigin>.broadcast();

  /// Broadcast stream of saved origin updates from external surfaces.
  Stream<PlaybackOrigin> get originStream => _originController.stream;

  /// Loads the saved origin, or `null` if none or unreadable.
  Future<PlaybackOrigin?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final origin = PlaybackOrigin.fromJson(
        Map<String, Object?>.from(decoded),
      );
      return origin.isEmpty ? null : origin;
    } on Object {
      return null;
    }
  }

  /// Saves [origin]; an empty origin removes the saved value.
  ///
  /// When [notify] is `true`, emits [origin] on [originStream] so active
  /// listeners (such as `PlayerBloc`) stay in sync with external playback
  /// triggers like CarPlay or Siri.
  Future<void> save(PlaybackOrigin origin, {bool notify = true}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (origin.isEmpty) {
        await prefs.remove(_key);
      } else {
        await prefs.setString(_key, jsonEncode(origin.toJson()));
      }
      if (notify && !_originController.isClosed) {
        _originController.add(origin);
      }
    } on Object {
      // Intentionally ignored; see class docs.
    }
  }
}
