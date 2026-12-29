// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/library/data/media_duration_reader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MediaDurationReader.isExplicitFromTags', () {
    test('returns true for ITUNESADVISORY = 1', () {
      expect(
        MediaDurationReader.isExplicitFromTags({'ITUNESADVISORY': '1'}),
        isTrue,
      );
    });

    test('returns true for ITUNADVISORY = 1', () {
      expect(
        MediaDurationReader.isExplicitFromTags({'ITUNADVISORY': '1'}),
        isTrue,
      );
    });

    test('returns true for ITUNES_ADVISORY = 1', () {
      expect(
        MediaDurationReader.isExplicitFromTags({'ITUNES_ADVISORY': '1'}),
        isTrue,
      );
    });

    test('returns true for EXPLICIT = true / 1 / yes', () {
      expect(
        MediaDurationReader.isExplicitFromTags({'EXPLICIT': 'true'}),
        isTrue,
      );
      expect(MediaDurationReader.isExplicitFromTags({'EXPLICIT': '1'}), isTrue);
      expect(
        MediaDurationReader.isExplicitFromTags({'EXPLICIT': 'yes'}),
        isTrue,
      );
    });

    test('returns false for clean or non-explicit tags', () {
      expect(
        MediaDurationReader.isExplicitFromTags({'ITUNESADVISORY': '0'}),
        isFalse,
      );
      expect(
        MediaDurationReader.isExplicitFromTags({'ITUNESADVISORY': '2'}),
        isFalse,
      );
      expect(
        MediaDurationReader.isExplicitFromTags({'EXPLICIT': '0'}),
        isFalse,
      );
      expect(
        MediaDurationReader.isExplicitFromTags({'EXPLICIT': 'false'}),
        isFalse,
      );
      expect(MediaDurationReader.isExplicitFromTags({}), isFalse);
    });
  });
}
