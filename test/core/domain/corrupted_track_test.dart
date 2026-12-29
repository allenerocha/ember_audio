// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Corrupted Track entity tests', () {
    test('Track defaults isCorrupted to false', () {
      final track = Track(
        id: 'track-1',
        path: '/path/to/song.mp3',
        title: 'Title',
        artist: 'Artist',
        album: 'Album',
        durationMs: 180000,
        format: 'mp3',
        source: .local,
        createdAt: DateTime.now(),
      );

      expect(track.isCorrupted, isFalse);
    });

    test('Track supports isCorrupted flag and copyWith', () {
      final track = Track(
        id: 'track-2',
        path: '/path/to/corrupted.flac',
        title: 'Corrupted Song',
        artist: 'Artist',
        album: 'Album',
        durationMs: 0,
        format: 'flac',
        source: .local,
        createdAt: DateTime.now(),
        isCorrupted: true,
      );

      expect(track.isCorrupted, isTrue);

      final updated = track.copyWith(isCorrupted: false);
      expect(updated.isCorrupted, isFalse);
    });

    test('TrackOverview defaults isCorrupted to false and accepts true', () {
      const overview1 = TrackOverview(
        id: 'track-1',
        title: 'Song',
        artist: 'Artist',
        durationMs: 120000,
        format: 'mp3',
      );
      expect(overview1.isCorrupted, isFalse);

      const overview2 = TrackOverview(
        id: 'track-2',
        title: 'Bad Song',
        artist: 'Artist',
        durationMs: 0,
        format: 'wav',
        isCorrupted: true,
      );
      expect(overview2.isCorrupted, isTrue);
    });
  });
}
