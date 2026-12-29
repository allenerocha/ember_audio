// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/lyric.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Manual Lyrics Editor Logic', () {
    test('splits multi-line pasted text into individual LRC items', () {
      const pasted = '''
[00:10.00]First line of lyric
[00:15.50]Second line of lyric
Third line without timestamp
''';

      final lyrics = LrcParser.parse(pasted);

      expect(lyrics.lines.length, equals(3));
      expect(lyrics.lines[0].timestamp, equals(const Duration(seconds: 10)));
      expect(lyrics.lines[0].text, equals('First line of lyric'));

      expect(
        lyrics.lines[1].timestamp,
        equals(const Duration(milliseconds: 15500)),
      );
      expect(lyrics.lines[1].text, equals('Second line of lyric'));

      expect(lyrics.lines[2].timestamp, isNull);
      expect(lyrics.lines[2].text, equals('Third line without timestamp'));
    });

    test(
      'compiles manually entered time tags and text lines into valid LRC format',
      () {
        final items = [
          (time: '[00:05.10]', text: 'Intro verse'),
          (time: '00:12.00', text: 'Second verse'),
          (time: '', text: 'Unsynced ending line'),
        ];

        final buffer = StringBuffer();
        for (final item in items) {
          final time = item.time.trim();
          final text = item.text.trim();
          if (text.isEmpty && time.isEmpty) continue;

          if (time.isNotEmpty) {
            final formattedTime = time.startsWith('[') ? time : '[$time]';
            buffer.writeln('$formattedTime $text');
          } else {
            buffer.writeln(text);
          }
        }

        final compiled = buffer.toString();
        final parsed = LrcParser.parse(compiled);

        expect(parsed.lines.length, equals(3));
        expect(parsed.isSynced, isTrue);
        expect(
          parsed.lines[0].timestamp,
          equals(const Duration(milliseconds: 5100)),
        );
        expect(parsed.lines[0].text, equals('Intro verse'));
        expect(parsed.lines[1].timestamp, equals(const Duration(seconds: 12)));
        expect(parsed.lines[1].text, equals('Second verse'));
        expect(parsed.lines[2].timestamp, isNull);
        expect(parsed.lines[2].text, equals('Unsynced ending line'));
      },
    );
  });
}
