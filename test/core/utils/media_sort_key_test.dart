// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/utils/media_sort_key.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('mediaSortKey', () {
    test('strips leading The / A / An', () {
      expect(mediaSortKey('The Beatles'), 'Beatles');
      expect(mediaSortKey('the beatles'), 'beatles');
      expect(mediaSortKey('A Tribe Called Quest'), 'Tribe Called Quest');
      expect(mediaSortKey('An Emotional Fish'), 'Emotional Fish');
    });

    test('leaves bare article words alone', () {
      expect(mediaSortKey('The'), 'The');
      expect(mediaSortKey('A'), 'A');
      expect(mediaSortKey('An'), 'An');
    });

    test('strips leading punctuation then articles', () {
      expect(mediaSortKey('"The Beatles"'), 'Beatles"');
      expect(mediaSortKey('(The Artist)'), 'Artist)');
    });

    test('preserves bracketed placeholders', () {
      expect(mediaSortKey('[Unknown Artist]'), '[Unknown Artist]');
    });
  });
}
