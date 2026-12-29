// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:ui';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/widgets/alphabet_scroll_wrapper.dart';
import 'package:ember_audio/core/utils/locale_collator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RemoteBrowse sorting and section mapping', () {
    test('preserves server index bucket order and sorts within each bucket', () {
      final rawEntries = [
        // Server bucket '#' containing numbers and non-Latin artists
        const RemoteEntry(
          name: 'あいみょん',
          path: 'id:1',
          isDirectory: true,
          sectionIndex: '#',
        ),
        const RemoteEntry(
          name: '1000 Homo DJs',
          path: 'id:2',
          isDirectory: true,
          sectionIndex: '#',
        ),
        const RemoteEntry(
          name: r'¥$',
          path: 'id:3',
          isDirectory: true,
          sectionIndex: '#',
        ),
        const RemoteEntry(
          name: 'Česká filharmonie',
          path: 'id:4',
          isDirectory: true,
          sectionIndex: '#',
        ),
        // Server bucket 'A'
        const RemoteEntry(
          name: 'The Beatles',
          path: 'id:5',
          isDirectory: true,
          sectionIndex: 'A',
        ),
        const RemoteEntry(
          name: 'Abba',
          path: 'id:6',
          isDirectory: true,
          sectionIndex: 'A',
        ),
      ];

      final collator = LocaleCollator.forLocale(const Locale('en'));
      final dirs = List<RemoteEntry>.from(rawEntries);

      // Replicate the sorting logic from RemoteBrowsePage
      final hasSectionIndexes = dirs.any((e) => e.sectionIndex != null);
      expect(hasSectionIndexes, isTrue);

      final bucketOrder = <String>[];
      final buckets = <String, List<RemoteEntry>>{};
      final unsectioned = <RemoteEntry>[];

      for (final e in dirs) {
        final sec = e.sectionIndex;
        if (sec != null) {
          if (!buckets.containsKey(sec)) {
            bucketOrder.add(sec);
            buckets[sec] = [];
          }
          buckets[sec]!.add(e);
        } else {
          unsectioned.add(e);
        }
      }

      dirs.clear();
      for (final sec in bucketOrder) {
        final bucket = buckets[sec]!;
        collator.sortByMedia(bucket, (e) => e.name);
        dirs.addAll(bucket);
      }
      if (unsectioned.isNotEmpty) {
        collator.sortByMedia(unsectioned, (e) => e.name);
        dirs.addAll(unsectioned);
      }

      // Verify that all '#' items appear BEFORE 'A' items
      expect(dirs.map((e) => e.sectionIndex).toList(), [
        '#',
        '#',
        '#',
        '#',
        'A',
        'A',
      ]);

      // Within '#', items are sorted by media collator (symbols/non-Latin before Latin)
      expect(dirs[0].name, '1000 Homo DJs');
      expect(dirs[1].name, r'¥$');
      expect(dirs[2].name, 'あいみょん');
      expect(dirs[3].name, 'Česká filharmonie');

      // Within 'A', media collator stripped 'The' for sorting
      expect(dirs[4].name, 'Abba');
      expect(dirs[5].name, 'The Beatles');

      // Verify section letters for AlphabetScrollWrapper
      String getSectionLetter(RemoteEntry entry) =>
          (entry.sectionIndex != null && entry.sectionIndex!.isNotEmpty)
          ? entry.sectionIndex!
          : AlphabetScrollWrapper.getSectionLetter(entry.name);

      expect(dirs.map(getSectionLetter).toList(), [
        '#',
        '#',
        '#',
        '#',
        'A',
        'A',
      ]);
    });
  });
}
