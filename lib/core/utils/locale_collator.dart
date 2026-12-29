// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:ember_audio/core/utils/media_sort_key.dart';
import 'package:flutter/widgets.dart';

/// Represents precomputed primary and secondary collation weights for a string.
final class CollationKey implements Comparable<CollationKey> {
  /// Creates a collation key with primary and secondary weights.
  const CollationKey(this.primary, this.secondary);

  /// Primary (base character) weights.
  final List<int> primary;

  /// Secondary (accent/diacritic) weights.
  final List<int> secondary;

  @override
  int compareTo(CollationKey other) {
    if (identical(this, other)) return 0;
    final pA = primary;
    final pB = other.primary;
    final minLen = pA.length < pB.length ? pA.length : pB.length;
    for (var i = 0; i < minLen; i++) {
      final diff = pA[i].compareTo(pB[i]);
      if (diff != 0) return diff;
    }
    if (pA.length != pB.length) return pA.length.compareTo(pB.length);

    final sA = secondary;
    final sB = other.secondary;
    final minSecLen = sA.length < sB.length ? sA.length : sB.length;
    for (var i = 0; i < minSecLen; i++) {
      final diff = sA[i].compareTo(sB[i]);
      if (diff != 0) return diff;
    }
    return sA.length.compareTo(sB.length);
  }
}

/// Locale-aware string comparison with secondary collation strength
/// (case-insensitive, accent-sensitive) in pure Dart.
///
/// Prefer [LocaleCollator.of] in widgets so sorting tracks [Localizations].
/// Use [LocaleCollator.current] in non-UI layers (repositories, services).
///
/// Media library lists should prefer [compareMedia] / [sortByMedia] so leading
/// articles are ignored consistently with the alphabet scrollbar.
final class LocaleCollator {
  LocaleCollator._(this.localeTag)
    : _languageCode = localeTag.split(RegExp('[-_]')).first.toLowerCase();

  /// BCP-47 locale tag used to build this collator.
  final String localeTag;

  final String _languageCode;

  static final Map<String, LocaleCollator> _cache = {};

  static const _scandinavianLangs = {'sv', 'da', 'no', 'nb', 'nn', 'fi'};

  bool get _isScandinavian => _scandinavianLangs.contains(_languageCode);

  /// Collator for the ambient Flutter locale.
  factory LocaleCollator.of(BuildContext context) {
    return LocaleCollator.forLocale(Localizations.localeOf(context));
  }

  /// Collator for the platform / engine locale (no [BuildContext]).
  factory LocaleCollator.current() {
    return LocaleCollator.forLocale(PlatformDispatcher.instance.locale);
  }

  /// Collator for an explicit [locale].
  factory LocaleCollator.forLocale(Locale locale) {
    final tag = _languageTag(locale);
    return _cache.putIfAbsent(tag, () => LocaleCollator._(tag));
  }

  final Map<String, CollationKey> _keyCache = {};
  final Map<String, CollationKey> _mediaKeyCache = {};

  /// Returns precomputed collation weights for [s], caching results to avoid
  /// repeated rune iteration and list allocation during sorting.
  CollationKey collationKey(String s) {
    final cached = _keyCache[s];
    if (cached != null) return cached;
    final key = CollationKey(_toPrimaryKeys(s), _toSecondaryKeys(s));
    if (_keyCache.length >= 2048) {
      _keyCache.clear();
    }
    _keyCache[s] = key;
    return key;
  }

  /// Returns precomputed collation weights after stripping leading articles via [mediaSortKey].
  CollationKey mediaCollationKey(String s) {
    final cached = _mediaKeyCache[s];
    if (cached != null) return cached;
    final clean = mediaSortKey(s);
    final key = collationKey(clean);
    if (_mediaKeyCache.length >= 2048) {
      _mediaKeyCache.clear();
    }
    _mediaKeyCache[s] = key;
    return key;
  }

  /// Raw locale-aware compare (no article stripping).
  ///
  /// Evaluates primary base characters first, then breaks ties with secondary
  /// accent/diacritic weights (case-insensitive).
  int compare(String a, String b) {
    if (identical(a, b)) return 0;
    return collationKey(a).compareTo(collationKey(b));
  }

  /// Locale-aware compare after [mediaSortKey] (strips leading The/A/An).
  int compareMedia(String a, String b) {
    if (identical(a, b)) return 0;
    return mediaCollationKey(a).compareTo(mediaCollationKey(b));
  }

  /// Sort [items] in place by the string returned from [keyOf].
  void sortBy<T>(List<T> items, String Function(T item) keyOf) {
    if (items.length <= 1) return;
    final decorated = [
      for (final item in items) (collationKey(keyOf(item)), item),
    ];
    decorated.sort((a, b) => a.$1.compareTo(b.$1));
    for (var i = 0; i < items.length; i++) {
      items[i] = decorated[i].$2;
    }
  }

  /// Sort [items] in place ignoring leading articles in [keyOf].
  void sortByMedia<T>(List<T> items, String Function(T item) keyOf) {
    if (items.length <= 1) return;
    final decorated = [
      for (final item in items) (mediaCollationKey(keyOf(item)), item),
    ];
    decorated.sort((a, b) => a.$1.compareTo(b.$1));
    for (var i = 0; i < items.length; i++) {
      items[i] = decorated[i].$2;
    }
  }

  /// Returns a sorted copy of [items] by [keyOf].
  List<T> sortedBy<T>(List<T> items, String Function(T item) keyOf) {
    final copy = List<T>.from(items);
    sortBy(copy, keyOf);
    return copy;
  }

  /// Returns a sorted copy of [items] ignoring leading articles in [keyOf].
  List<T> sortedByMedia<T>(List<T> items, String Function(T item) keyOf) {
    final copy = List<T>.from(items);
    sortByMedia(copy, keyOf);
    return copy;
  }

  List<int> _toPrimaryKeys(String s) {
    final keys = <int>[];
    for (final rune in s.runes) {
      keys.add(_getPrimaryWeight(rune));
    }
    return keys;
  }

  List<int> _toSecondaryKeys(String s) {
    final keys = <int>[];
    for (final rune in s.runes) {
      keys.add(_getSecondaryWeight(rune));
    }
    return keys;
  }

  static const int _latinBaseWeight = 0x200000;
  static const int _scandinavianBaseWeight = _latinBaseWeight + 26;

  int _getPrimaryWeight(int rune) {
    final lowerRune = _toLowerCaseRune(rune);

    if (_isScandinavian) {
      // Scandinavian languages (Swedish, Norwegian, Danish, Finnish) place
      // Å, Ä/Æ, Ö/Ø at the end of the alphabet, after Z.
      switch (lowerRune) {
        case 0x00E5: // å
          return _scandinavianBaseWeight + 1;
        case 0x00E4: // ä
        case 0x00E6: // æ
          return _scandinavianBaseWeight + 2;
        case 0x00F6: // ö
        case 0x00F8: // ø
          return _scandinavianBaseWeight + 3;
      }
    }

    final base = _baseLatinMap[lowerRune] ?? lowerRune;
    if (base >= 0x61 && base <= 0x7A) {
      // Latin letters A-Z are placed after the '#' section (numbers, symbols,
      // and non-Latin scripts), matching the alphabet scrollbar order.
      return _latinBaseWeight + (base - 0x61);
    }

    return lowerRune;
  }

  int _getSecondaryWeight(int rune) {
    final lowerRune = _toLowerCaseRune(rune);

    if (_isScandinavian) {
      if (lowerRune == 0x00E5 ||
          lowerRune == 0x00E4 ||
          lowerRune == 0x00E6 ||
          lowerRune == 0x00F6 ||
          lowerRune == 0x00F8) {
        return 0;
      }
    }

    return _secondaryWeightMap[lowerRune] ?? 0;
  }

  static int _toLowerCaseRune(int rune) {
    if (rune >= 0x0041 && rune <= 0x005A) return rune + 0x0020;
    if (rune >= 0x00C0 && rune <= 0x00D6) return rune + 0x0020;
    if (rune >= 0x00D8 && rune <= 0x00DE) return rune + 0x0020;
    if (rune >= 0x0100 && rune <= 0x017E && rune.isEven) return rune + 1;
    final char = String.fromCharCode(rune).toLowerCase();
    return char.runes.first;
  }

  static String _languageTag(Locale locale) {
    final tag = locale.toLanguageTag();
    if (tag.isNotEmpty) return tag;
    final country = locale.countryCode;
    if (country != null && country.isNotEmpty) {
      return '${locale.languageCode}-$country';
    }
    return locale.languageCode;
  }

  static const Map<int, int> _baseLatinMap = {
    // a variants
    0x00E0: 0x61,
    0x00E1: 0x61,
    0x00E2: 0x61,
    0x00E3: 0x61,
    0x00E4: 0x61,
    0x00E5: 0x61,
    0x00E6: 0x61,
    0x0101: 0x61, 0x0103: 0x61, 0x0105: 0x61,
    // c variants
    0x00E7: 0x63, 0x0107: 0x63, 0x0109: 0x63, 0x010B: 0x63, 0x010D: 0x63,
    // d variants
    0x00F0: 0x64, 0x010F: 0x64, 0x0111: 0x64,
    // e variants
    0x00E8: 0x65, 0x00E9: 0x65, 0x00EA: 0x65, 0x00EB: 0x65,
    0x0113: 0x65, 0x0115: 0x65, 0x0117: 0x65, 0x0119: 0x65, 0x011B: 0x65,
    // g variants
    0x011D: 0x67, 0x011F: 0x67, 0x0121: 0x67, 0x0123: 0x67,
    // h variants
    0x0125: 0x68, 0x0127: 0x68,
    // i variants
    0x00EC: 0x69, 0x00ED: 0x69, 0x00EE: 0x69, 0x00EF: 0x69,
    0x0129: 0x69, 0x012B: 0x69, 0x012D: 0x69, 0x012F: 0x69, 0x0131: 0x69,
    // j variants
    0x0135: 0x6A,
    // k variants
    0x0137: 0x6B,
    // l variants
    0x013A: 0x6C, 0x013C: 0x6C, 0x013E: 0x6C, 0x0140: 0x6C, 0x0142: 0x6C,
    // n variants
    0x00F1: 0x6E, 0x0144: 0x6E, 0x0146: 0x6E, 0x0148: 0x6E, 0x014B: 0x6E,
    // o variants
    0x00F2: 0x6F,
    0x00F3: 0x6F,
    0x00F4: 0x6F,
    0x00F5: 0x6F,
    0x00F6: 0x6F,
    0x00F8: 0x6F,
    0x014D: 0x6F, 0x014F: 0x6F, 0x0151: 0x6F, 0x0153: 0x6F,
    // r variants
    0x0155: 0x72, 0x0157: 0x72, 0x0159: 0x72,
    // s variants
    0x00DF: 0x73, 0x015B: 0x73, 0x015D: 0x73, 0x015F: 0x73, 0x0161: 0x73,
    // t variants
    0x0163: 0x74, 0x0165: 0x74, 0x0167: 0x74,
    // u variants
    0x00F9: 0x75, 0x00FA: 0x75, 0x00FB: 0x75, 0x00FC: 0x75,
    0x0169: 0x75,
    0x016B: 0x75,
    0x016D: 0x75,
    0x016F: 0x75,
    0x0171: 0x75,
    0x0173: 0x75,
    // w variants
    0x0175: 0x77,
    // y variants
    0x00FD: 0x79, 0x00FF: 0x79, 0x0177: 0x79,
    // z variants
    0x017A: 0x7A, 0x017C: 0x7A, 0x017E: 0x7A,
  };

  static const Map<int, int> _secondaryWeightMap = {
    0x00E0: 1,
    0x00E1: 2,
    0x00E2: 3,
    0x00E3: 4,
    0x00E4: 5,
    0x00E5: 6,
    0x00E6: 7,
    0x00E7: 5,
    0x00E8: 1,
    0x00E9: 2,
    0x00EA: 3,
    0x00EB: 4,
    0x00EC: 1,
    0x00ED: 2,
    0x00EE: 3,
    0x00EF: 4,
    0x00F0: 5,
    0x00F1: 4,
    0x00F2: 1,
    0x00F3: 2,
    0x00F4: 3,
    0x00F5: 4,
    0x00F6: 5,
    0x00F8: 6,
    0x00F9: 1,
    0x00FA: 2,
    0x00FB: 3,
    0x00FC: 4,
    0x00FD: 2,
    0x00FF: 4,
    0x00DF: 1,
    0x0101: 1,
    0x0103: 2,
    0x0105: 3,
    0x0107: 1,
    0x0109: 2,
    0x010B: 3,
    0x010D: 4,
    0x010F: 1,
    0x0111: 2,
    0x0113: 1,
    0x0115: 2,
    0x0117: 3,
    0x0119: 4,
    0x011B: 5,
    0x011D: 1,
    0x011F: 2,
    0x0121: 3,
    0x0123: 4,
    0x0129: 1,
    0x012B: 2,
    0x012D: 3,
    0x012F: 4,
    0x013A: 1,
    0x013C: 2,
    0x013E: 3,
    0x0140: 4,
    0x0142: 5,
    0x0144: 1,
    0x0146: 2,
    0x0148: 3,
    0x014D: 1,
    0x014F: 2,
    0x0151: 3,
    0x0153: 4,
    0x0155: 1,
    0x0157: 2,
    0x0159: 3,
    0x015B: 1,
    0x015D: 2,
    0x015F: 3,
    0x0161: 4,
    0x0163: 1,
    0x0165: 2,
    0x0167: 3,
    0x0169: 1,
    0x016B: 2,
    0x016D: 3,
    0x016F: 4,
    0x0171: 5,
    0x0173: 6,
    0x017A: 1,
    0x017C: 2,
    0x017E: 3,
  };
}
