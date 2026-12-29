// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/lyric.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LrcParser', () {
    test('parses synced LRC content correctly', () {
      const lrc = '''
[ar: Test Artist]
[ti: Test Title]
[00:12.34]Line 1
[01:05.50]Line 2
[02:10.123]Line 3
''';

      final lyrics = LrcParser.parse(lrc);

      expect(lyrics.isSynced, isTrue);
      expect(lyrics.lines.length, equals(3));
      expect(
        lyrics.lines[0].timestamp,
        equals(const Duration(milliseconds: 12340)),
      );
      expect(lyrics.lines[0].text, equals('Line 1'));
      expect(
        lyrics.lines[1].timestamp,
        equals(const Duration(milliseconds: 65500)),
      );
      expect(lyrics.lines[1].text, equals('Line 2'));
      expect(
        lyrics.lines[2].timestamp,
        equals(const Duration(milliseconds: 130123)),
      );
      expect(lyrics.lines[2].text, equals('Line 3'));
    });

    test('parses multi-timestamp lines and sorts chronologically', () {
      const lrc = '''
[01:00.00][00:10.00]Repeated chorus line
''';

      final lyrics = LrcParser.parse(lrc);

      expect(lyrics.isSynced, isTrue);
      expect(lyrics.lines.length, equals(2));
      expect(lyrics.lines[0].timestamp, equals(const Duration(seconds: 10)));
      expect(lyrics.lines[0].text, equals('Repeated chorus line'));
      expect(lyrics.lines[1].timestamp, equals(const Duration(seconds: 60)));
      expect(lyrics.lines[1].text, equals('Repeated chorus line'));
    });

    test('parses unsynced plain text lyrics', () {
      const plain = '''
Verse 1
This is a plain text lyric.
No timestamps here.
''';

      final lyrics = LrcParser.parse(plain);

      expect(lyrics.isSynced, isFalse);
      expect(lyrics.lines.length, equals(3));
      expect(lyrics.lines[0].timestamp, isNull);
      expect(lyrics.lines[0].text, equals('Verse 1'));
    });

    test('returns empty lyrics for empty string', () {
      final lyrics = LrcParser.parse('   ');

      expect(lyrics.isEmpty, isTrue);
      expect(lyrics.lines, isEmpty);
    });
  });
}
