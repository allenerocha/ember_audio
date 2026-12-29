// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/services/share_intent_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isLrcFile', () {
    test('detects .lrc extension', () {
      expect(isLrcFile('/path/to/song.lrc'), isTrue);
    });

    test('detects .LRC extension (case insensitive)', () {
      expect(isLrcFile('/path/to/song.LRC'), isTrue);
    });

    test('detects .txt extension', () {
      expect(isLrcFile('/path/to/lyrics.txt'), isTrue);
    });

    test('detects .TXT extension (case insensitive)', () {
      expect(isLrcFile('/path/to/lyrics.TXT'), isTrue);
    });

    test('rejects .mp3 files', () {
      expect(isLrcFile('/path/to/song.mp3'), isFalse);
    });

    test('rejects .flac files', () {
      expect(isLrcFile('/path/to/song.flac'), isFalse);
    });

    test('rejects .wav files', () {
      expect(isLrcFile('/path/to/audio.wav'), isFalse);
    });

    test('rejects files with no extension', () {
      expect(isLrcFile('/path/to/noextension'), isFalse);
    });

    test('rejects .m4a files', () {
      expect(isLrcFile('/path/to/track.m4a'), isFalse);
    });

    test('handles file names with multiple dots', () {
      expect(isLrcFile('/path/to/song.synced.lrc'), isTrue);
    });

    test('handles file names with spaces', () {
      expect(isLrcFile('/path/to/My Song.lrc'), isTrue);
    });
  });
}
