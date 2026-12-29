// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service managing persistent once-only showcase completion flags.
@lazySingleton
class ShowcaseService {
  /// Creates a [ShowcaseService].
  ShowcaseService();

  SharedPreferences? _preferences;
  final Set<String> _inMemorySeen = {};
  bool _initialized = false;

  static const String _keyPrefix = 'ember_showcase_seen_';

  /// Sets [SharedPreferences] instance for testing.
  void setPreferencesForTesting(SharedPreferences preferences) {
    _preferences = preferences;
    _initialized = true;
  }

  /// Initializes preferences cache.
  Future<void> ensureInitialized() async {
    if (_initialized && _preferences != null) return;
    _preferences ??= await SharedPreferences.getInstance();
    _initialized = true;
  }

  /// Checks whether a showcase with [showcaseKey] has already been seen.
  bool hasSeen(String showcaseKey) {
    if (_inMemorySeen.contains(showcaseKey)) {
      return true;
    }
    final prefs = _preferences;
    if (prefs == null) return false;
    final seen = prefs.getBool('$_keyPrefix$showcaseKey') ?? false;
    if (seen) {
      _inMemorySeen.add(showcaseKey);
    }
    return seen;
  }

  /// Marks the showcase with [showcaseKey] as seen permanently.
  Future<void> markSeen(String showcaseKey) async {
    _inMemorySeen.add(showcaseKey);
    final prefs = _preferences ?? await SharedPreferences.getInstance();
    _preferences = prefs;
    await prefs.setBool('$_keyPrefix$showcaseKey', true);
  }

  /// Resets a specific showcase so it will appear on next visit.
  Future<void> reset(String showcaseKey) async {
    _inMemorySeen.remove(showcaseKey);
    final prefs = _preferences ?? await SharedPreferences.getInstance();
    _preferences = prefs;
    await prefs.remove('$_keyPrefix$showcaseKey');
  }

  /// Resets all showcases so all tours will appear on subsequent visits.
  Future<void> resetAll() async {
    _inMemorySeen.clear();
    final prefs = _preferences ?? await SharedPreferences.getInstance();
    _preferences = prefs;
    final allKeys = prefs
        .getKeys()
        .where((k) => k.startsWith(_keyPrefix))
        .toList();
    for (final key in allKeys) {
      await prefs.remove(key);
    }
  }
}
