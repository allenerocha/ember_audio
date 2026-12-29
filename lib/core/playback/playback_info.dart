// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

// lib/core/playback/playback_info.dart

import 'dart:convert';

/// A simple model that represents the current playback state.
///
/// This class is deliberately lightweight – it only contains the fields that
/// are required by the existing `WatchBridge.sendPlaybackInfo` method. If your
/// app needs additional data, you can extend this class without breaking
/// existing callers.
class PlaybackInfo {
  /// Unique identifier of the currently playing track.
  final String trackId;

  /// Human‑readable title of the track.
  final String title;

  /// Artist or creator of the track.
  final String artist;

  /// Current playback position in milliseconds.
  final int positionMs;

  /// Total duration of the track in milliseconds.
  final int durationMs;

  /// Whether playback is currently active.
  final bool isPlaying;

  /// Timestamp in milliseconds when this playback info was created.
  final int updatedAtMs;

  const PlaybackInfo({
    required this.trackId,
    required this.title,
    this.artist = '',
    required this.positionMs,
    required this.durationMs,
    required this.isPlaying,
    this.updatedAtMs = 0,
  });

  /// Creates a [PlaybackInfo] from a JSON‑compatible map.
  factory PlaybackInfo.fromJson(Map<String, dynamic> json) => PlaybackInfo(
    trackId: json['trackId'] as String? ?? '',
    title: json['title'] as String? ?? '',
    artist: json['artist'] as String? ?? '',
    positionMs: json['positionMs'] as int? ?? 0,
    durationMs: json['durationMs'] as int? ?? 0,
    isPlaying: json['isPlaying'] as bool? ?? false,
    updatedAtMs: json['updatedAtMs'] as int? ?? 0,
  );

  /// Converts this instance to a map that can be passed to `jsonEncode`.
  Map<String, dynamic> toJson() => {
    'trackId': trackId,
    'title': title,
    'artist': artist,
    'positionMs': positionMs,
    'durationMs': durationMs,
    'isPlaying': isPlaying,
    'updatedAtMs': updatedAtMs,
  };

  @override
  String toString() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlaybackInfo &&
          runtimeType == other.runtimeType &&
          trackId == other.trackId &&
          title == other.title &&
          artist == other.artist &&
          positionMs == other.positionMs &&
          durationMs == other.durationMs &&
          isPlaying == other.isPlaying &&
          updatedAtMs == other.updatedAtMs;

  @override
  int get hashCode =>
      trackId.hashCode ^
      title.hashCode ^
      artist.hashCode ^
      positionMs.hashCode ^
      durationMs.hashCode ^
      isPlaying.hashCode ^
      updatedAtMs.hashCode;
}
