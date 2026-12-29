// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/playback/playback_info.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PlaybackInfo', () {
    test('serializes and deserializes correctly to JSON', () {
      const info = PlaybackInfo(
        trackId: 'track-123',
        title: 'Song Title',
        artist: 'Artist Name',
        positionMs: 45000,
        durationMs: 180000,
        isPlaying: true,
        updatedAtMs: 1700000000000,
      );

      final jsonMap = info.toJson();
      expect(jsonMap['trackId'], 'track-123');
      expect(jsonMap['title'], 'Song Title');
      expect(jsonMap['artist'], 'Artist Name');
      expect(jsonMap['positionMs'], 45000);
      expect(jsonMap['durationMs'], 180000);
      expect(jsonMap['isPlaying'], true);
      expect(jsonMap['updatedAtMs'], 1700000000000);

      final fromJson = PlaybackInfo.fromJson(jsonMap);
      expect(fromJson, equals(info));
    });

    test('handles missing or null JSON values with safe defaults', () {
      final fromJson = PlaybackInfo.fromJson(const {});
      expect(fromJson.trackId, '');
      expect(fromJson.title, '');
      expect(fromJson.artist, '');
      expect(fromJson.positionMs, 0);
      expect(fromJson.durationMs, 0);
      expect(fromJson.isPlaying, false);
      expect(fromJson.updatedAtMs, 0);
    });
  });
}
