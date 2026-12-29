// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:ui';

import 'package:ember_audio/core/utils/locale_collator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocaleCollator', () {
    test('Swedish collation places å/ö after z', () {
      final collator = LocaleCollator.forLocale(const Locale('sv'));
      final names = ['Östen', 'Anna', 'Åsa', 'Bertil'];
      collator.sortBy(names, (n) => n);
      expect(names, ['Anna', 'Bertil', 'Åsa', 'Östen']);
    });

    test('German collation keeps ä with a (not after z)', () {
      final collator = LocaleCollator.forLocale(const Locale('de'));
      final names = ['Zebra', 'Äpfel', 'Apfel', 'Banane'];
      collator.sortBy(names, (n) => n);
      // Under German UCA, ä sorts with a — both apples come before Banane/Zebra.
      expect(names.indexOf('Apfel'), lessThan(names.indexOf('Banane')));
      expect(names.indexOf('Äpfel'), lessThan(names.indexOf('Banane')));
      expect(names.last, 'Zebra');
    });

    test('Swedish and German disagree on ö placement', () {
      final names = ['Osten', 'Östen', 'Zebra'];
      final sv = LocaleCollator.forLocale(
        const Locale('sv'),
      ).sortedBy(names, (n) => n);
      final de = LocaleCollator.forLocale(
        const Locale('de'),
      ).sortedBy(names, (n) => n);
      expect(sv, ['Osten', 'Zebra', 'Östen']);
      expect(de.first, 'Osten');
      expect(de.indexOf('Östen'), lessThan(de.indexOf('Zebra')));
    });

    test('secondary strength is case-insensitive', () {
      final collator = LocaleCollator.forLocale(const Locale('en'));
      expect(collator.compare('apple', 'Apple'), 0);
      expect(collator.compare('banana', 'Apple'), greaterThan(0));
    });

    test('sortedBy returns a new list', () {
      final collator = LocaleCollator.forLocale(const Locale('en'));
      final original = ['c', 'a', 'b'];
      final sorted = collator.sortedBy(original, (s) => s);
      expect(sorted, ['a', 'b', 'c']);
      expect(original, ['c', 'a', 'b']);
    });

    test('compareMedia ignores leading articles', () {
      final collator = LocaleCollator.forLocale(const Locale('en'));
      final names = ['The Beatles', 'Abba', 'A Tribe Called Quest', 'Coldplay'];
      final sorted = collator.sortedByMedia(names, (n) => n);
      expect(sorted, [
        'Abba',
        'The Beatles',
        'Coldplay',
        'A Tribe Called Quest',
      ]);
    });

    test(
      'non-Latin scripts and numbers sort before Latin letters (# section)',
      () {
        final collator = LocaleCollator.forLocale(const Locale('en'));
        final names = [
          'Zebra',
          'あいみょん',
          'Abba',
          '100 gecs',
          'Молчат дома',
          'Coldplay',
          r'¥$',
        ];
        final sorted = collator.sortedBy(names, (n) => n);
        expect(sorted, [
          '100 gecs',
          r'¥$',
          'Молчат дома',
          'あいみょん',
          'Abba',
          'Coldplay',
          'Zebra',
        ]);
      },
    );
  });
}
