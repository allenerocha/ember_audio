// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

/// NATO phonetic alphabet reference and assignment utility.
class NatoPhoneticAlphabet {
  const NatoPhoneticAlphabet._();

  /// Standard 26 NATO phonetic alphabet words.
  static const List<String> words = [
    'Alfa',
    'Bravo',
    'Charlie',
    'Delta',
    'Echo',
    'Foxtrot',
    'Golf',
    'Hotel',
    'India',
    'Juliett',
    'Kilo',
    'Lima',
    'Mike',
    'November',
    'Oscar',
    'Papa',
    'Quebec',
    'Romeo',
    'Sierra',
    'Tango',
    'Uniform',
    'Victor',
    'Whiskey',
    'X-ray',
    'Yankee',
    'Zulu',
  ];

  /// Returns the next available NATO phonetic name that is not already taken
  /// by any existing participant in [existingNames].
  ///
  /// Evaluates names case-insensitively. If all 26 base words are currently
  /// in use, appends an incrementing counter (e.g. 'Alfa 2', 'Bravo 2').
  static String assignNextName(Iterable<String> existingNames) {
    final existingLower = existingNames
        .map((n) => n.trim().toLowerCase())
        .where((n) => n.isNotEmpty)
        .toSet();

    // 1. Check for any available base word
    for (final word in words) {
      if (!existingLower.contains(word.toLowerCase())) {
        return word;
      }
    }

    // 2. All 26 base words are taken; cycle with numeric suffix
    var cycle = 2;
    while (true) {
      for (final word in words) {
        final candidate = '$word $cycle';
        if (!existingLower.contains(candidate.toLowerCase())) {
          return candidate;
        }
      }
      cycle++;
    }
  }
}
