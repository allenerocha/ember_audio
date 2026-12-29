// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_settings_service.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists tracks, albums, and artists hidden from guest Mixtape searches.
///
/// Items hidden here remain fully visible and playable in the host's own
/// library, but are filtered out of Mixtape guest search results (web companion
/// and app/cloud guests) and rejected if requested via guest `queue_add`.
class MixtapeVisibilityService {
  MixtapeVisibilityService._() : _settingsService = null;

  /// Shared singleton instance used across the app.
  static final MixtapeVisibilityService shared = MixtapeVisibilityService._();

  /// Creates an isolated instance for unit tests.
  @visibleForTesting
  MixtapeVisibilityService.forTesting({MixtapeSettingsService? settingsService})
    : _settingsService = settingsService;

  static const String _hiddenTracksKey = 'mixtape_hidden_track_ids_v1';
  static const String _hiddenAlbumsKey = 'mixtape_hidden_albums_v1';
  static const String _hiddenArtistsKey = 'mixtape_hidden_artists_v1';
  static const String _hiddenAlbumLabelsKey = 'mixtape_hidden_album_labels_v1';
  static const String _hiddenArtistLabelsKey =
      'mixtape_hidden_artist_labels_v1';

  final MixtapeSettingsService? _settingsService;

  SharedPreferences? _preferences;
  bool _initialized = false;

  final Set<String> _hiddenTrackIds = <String>{};
  final Set<String> _hiddenAlbumKeys = <String>{};
  final Set<String> _hiddenArtistKeys = <String>{};
  final Map<String, ({String artist, String album})> _hiddenAlbumLabels = {};
  final Map<String, String> _hiddenArtistLabels = {};

  /// Monotonically incremented whenever visibility rules change so UI menus
  /// or listeners can stay synchronized.
  final ValueNotifier<int> version = ValueNotifier<int>(0);

  MixtapeSettingsService get _effectiveSettingsService =>
      _settingsService ?? MixtapeSettingsService.shared;

  /// Normalizes an artist name into a case-insensitive key.
  static String normalizeArtistKey(String artist) =>
      artist.trim().toLowerCase();

  /// Normalizes an `(artist, album)` pair into a case-insensitive key.
  static String normalizeAlbumKey({
    required String artist,
    required String album,
  }) => '${artist.trim().toLowerCase()}::${album.trim().toLowerCase()}';

  /// Current explicitly hidden track IDs.
  List<String> get hiddenTrackIds => List<String>.unmodifiable(_hiddenTrackIds);

  /// Current hidden artists with preserved display labels (sorted alphabetically).
  List<({String key, String artist})> get hiddenArtists {
    final list = _hiddenArtistKeys
        .map((key) => (key: key, artist: _hiddenArtistLabels[key] ?? key))
        .toList(growable: false);
    list.sort(
      (a, b) => a.artist.toLowerCase().compareTo(b.artist.toLowerCase()),
    );
    return list;
  }

  /// Current hidden albums with preserved display labels (sorted alphabetically).
  List<({String key, String artist, String album})> get hiddenAlbums {
    final list = _hiddenAlbumKeys
        .map((key) {
          final label = _hiddenAlbumLabels[key];
          if (label != null) {
            return (key: key, artist: label.artist, album: label.album);
          }
          final sep = key.indexOf('::');
          if (sep >= 0) {
            return (
              key: key,
              artist: key.substring(0, sep),
              album: key.substring(sep + 2),
            );
          }
          return (key: key, artist: '', album: key);
        })
        .toList(growable: false);
    list.sort((a, b) => a.album.toLowerCase().compareTo(b.album.toLowerCase()));
    return list;
  }

  /// Total number of explicitly hidden artists, albums, and tracks.
  int get totalHiddenCount =>
      _hiddenArtistKeys.length +
      _hiddenAlbumKeys.length +
      _hiddenTrackIds.length;

  /// Injects a [SharedPreferences] instance and resets in-memory state for tests.
  @visibleForTesting
  void setPreferencesForTesting(SharedPreferences preferences) {
    _preferences = preferences;
    _initialized = false;
    _clearInMemory();
    _loadFromPrefs(preferences);
    _initialized = true;
    version.value++;
  }

  /// Clears all hidden rules in memory and storage (for testing).
  @visibleForTesting
  Future<void> resetForTesting() async {
    _clearInMemory();
    final prefs = _preferences;
    if (prefs != null) {
      await prefs.remove(_hiddenTracksKey);
      await prefs.remove(_hiddenAlbumsKey);
      await prefs.remove(_hiddenArtistsKey);
      await prefs.remove(_hiddenAlbumLabelsKey);
      await prefs.remove(_hiddenArtistLabelsKey);
    }
    version.value++;
  }

  void _clearInMemory() {
    _hiddenTrackIds.clear();
    _hiddenAlbumKeys.clear();
    _hiddenArtistKeys.clear();
    _hiddenAlbumLabels.clear();
    _hiddenArtistLabels.clear();
  }

  /// Loads persisted hidden sets once into memory.
  Future<void> ensureInitialized() async {
    if (_initialized && _preferences != null) return;
    try {
      final prefs = _preferences ?? await SharedPreferences.getInstance();
      _preferences = prefs;
      _loadFromPrefs(prefs);
      _initialized = true;
    } catch (_) {
      // Gracefully operate in-memory when SharedPreferences plugin is unavailable
      // (for example, in unit or widget tests without platform channel mocks).
    }
  }

  void _loadFromPrefs(SharedPreferences prefs) {
    _hiddenTrackIds
      ..clear()
      ..addAll(prefs.getStringList(_hiddenTracksKey) ?? const <String>[]);
    _hiddenAlbumKeys
      ..clear()
      ..addAll(prefs.getStringList(_hiddenAlbumsKey) ?? const <String>[]);
    _hiddenArtistKeys
      ..clear()
      ..addAll(prefs.getStringList(_hiddenArtistsKey) ?? const <String>[]);

    _hiddenArtistLabels.clear();
    final rawArtistLabels = prefs.getString(_hiddenArtistLabelsKey);
    if (rawArtistLabels != null && rawArtistLabels.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawArtistLabels);
        if (decoded is Map<String, dynamic>) {
          for (final entry in decoded.entries) {
            if (entry.value is String &&
                _hiddenArtistKeys.contains(entry.key)) {
              _hiddenArtistLabels[entry.key] = entry.value as String;
            }
          }
        }
      } catch (_) {}
    }

    _hiddenAlbumLabels.clear();
    final rawAlbumLabels = prefs.getString(_hiddenAlbumLabelsKey);
    if (rawAlbumLabels != null && rawAlbumLabels.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawAlbumLabels);
        if (decoded is Map<String, dynamic>) {
          for (final entry in decoded.entries) {
            if (entry.value is Map<String, dynamic> &&
                _hiddenAlbumKeys.contains(entry.key)) {
              final map = entry.value as Map<String, dynamic>;
              _hiddenAlbumLabels[entry.key] = (
                artist: (map['artist'] as String?) ?? '',
                album: (map['album'] as String?) ?? '',
              );
            }
          }
        }
      } catch (_) {}
    }
  }

  /// Returns `true` if the specific track ID is explicitly hidden.
  bool isTrackHidden(String trackId) => _hiddenTrackIds.contains(trackId);

  /// Returns `true` if the album is explicitly hidden.
  bool isAlbumHidden({required String artist, required String album}) {
    final trimmedAlbum = album.trim();
    if (trimmedAlbum.isEmpty) return false;
    return _hiddenAlbumKeys.contains(
      normalizeAlbumKey(artist: artist, album: trimmedAlbum),
    );
  }

  /// Returns `true` if the artist is explicitly hidden.
  bool isArtistHidden(String artist) {
    final key = normalizeArtistKey(artist);
    return key.isNotEmpty && _hiddenArtistKeys.contains(key);
  }

  /// Returns `true` if [track] should be excluded from guest Mixtape searches
  /// because explicit tracks are hidden, or because the track itself, its
  /// album, or any of its artists is hidden.
  bool isTrackOverviewHidden(TrackOverview track) {
    if (_effectiveSettingsService.settings.hideExplicitFromGuests &&
        track.isExplicit) {
      return true;
    }
    if (isTrackHidden(track.id)) return true;

    if (track.album.trim().isNotEmpty) {
      if (isAlbumHidden(artist: track.artist, album: track.album)) {
        return true;
      }
      final albumArtist = track.albumArtist?.trim() ?? '';
      if (albumArtist.isNotEmpty &&
          isAlbumHidden(artist: albumArtist, album: track.album)) {
        return true;
      }
      if (isAlbumHidden(artist: '', album: track.album)) {
        return true;
      }
    }

    if (isArtistHidden(track.artist)) return true;
    if (track.albumArtist != null && isArtistHidden(track.albumArtist!)) {
      return true;
    }
    for (final name in track.artistNames) {
      if (isArtistHidden(name)) return true;
    }
    for (final name in track.albumArtistNames) {
      if (isArtistHidden(name)) return true;
    }
    return false;
  }

  /// Returns `true` if full [track] entity should be excluded from guest
  /// Mixtape searches and guest `queue_add` requests.
  bool isTrackEntityHidden(Track track) {
    if (_effectiveSettingsService.settings.hideExplicitFromGuests &&
        track.isExplicit) {
      return true;
    }
    if (isTrackHidden(track.id)) return true;

    if (track.album.trim().isNotEmpty) {
      if (isAlbumHidden(artist: track.artist, album: track.album)) {
        return true;
      }
      final albumArtist = track.albumArtist?.trim() ?? '';
      if (albumArtist.isNotEmpty &&
          isAlbumHidden(artist: albumArtist, album: track.album)) {
        return true;
      }
      if (isAlbumHidden(artist: '', album: track.album)) {
        return true;
      }
    }

    if (isArtistHidden(track.artist)) return true;
    if (track.albumArtist != null && isArtistHidden(track.albumArtist!)) {
      return true;
    }
    for (final name in track.artistNames) {
      if (isArtistHidden(name)) return true;
    }
    for (final name in track.albumArtistNames) {
      if (isArtistHidden(name)) return true;
    }
    return false;
  }

  /// Toggles hidden state for [trackId] and returns the new hidden state.
  Future<bool> toggleTrackHidden(String trackId) async {
    await ensureInitialized();
    final nextHidden = !isTrackHidden(trackId);
    await setTracksHidden([trackId], hidden: nextHidden);
    return nextHidden;
  }

  /// Sets hidden state for all [trackIds].
  Future<void> setTracksHidden(
    Iterable<String> trackIds, {
    required bool hidden,
  }) async {
    await ensureInitialized();
    for (final id in trackIds) {
      if (id.isEmpty) continue;
      if (hidden) {
        _hiddenTrackIds.add(id);
      } else {
        _hiddenTrackIds.remove(id);
      }
    }
    await _persist();
  }

  /// Toggles hidden state for an album and returns the new hidden state.
  Future<bool> toggleAlbumHidden({
    required String artist,
    required String album,
  }) async {
    await ensureInitialized();
    final nextHidden = !isAlbumHidden(artist: artist, album: album);
    await setAlbumsHidden([(artist: artist, album: album)], hidden: nextHidden);
    return nextHidden;
  }

  /// Sets hidden state for all [albums].
  Future<void> setAlbumsHidden(
    Iterable<({String artist, String album})> albums, {
    required bool hidden,
  }) async {
    await ensureInitialized();
    for (final entry in albums) {
      final trimmedAlbum = entry.album.trim();
      if (trimmedAlbum.isEmpty) continue;
      final trimmedArtist = entry.artist.trim();
      final key = normalizeAlbumKey(artist: trimmedArtist, album: trimmedAlbum);
      if (hidden) {
        _hiddenAlbumKeys.add(key);
        _hiddenAlbumLabels[key] = (artist: trimmedArtist, album: trimmedAlbum);
      } else {
        _hiddenAlbumKeys.remove(key);
        _hiddenAlbumLabels.remove(key);
      }
    }
    await _persist();
  }

  /// Toggles hidden state for [artist] and returns the new hidden state.
  Future<bool> toggleArtistHidden(String artist) async {
    await ensureInitialized();
    final nextHidden = !isArtistHidden(artist);
    await setArtistsHidden([artist], hidden: nextHidden);
    return nextHidden;
  }

  /// Sets hidden state for all [artists].
  Future<void> setArtistsHidden(
    Iterable<String> artists, {
    required bool hidden,
  }) async {
    await ensureInitialized();
    for (final artist in artists) {
      final trimmed = artist.trim();
      final key = normalizeArtistKey(trimmed);
      if (key.isEmpty) continue;
      if (hidden) {
        _hiddenArtistKeys.add(key);
        _hiddenArtistLabels[key] = trimmed;
      } else {
        _hiddenArtistKeys.remove(key);
        _hiddenArtistLabels.remove(key);
      }
    }
    await _persist();
  }

  /// Removes all explicitly hidden tracks, albums, and artists.
  Future<void> unhideAll() async {
    await ensureInitialized();
    _clearInMemory();
    await _persist();
  }

  Future<void> _persist() async {
    try {
      final prefs = _preferences ?? await SharedPreferences.getInstance();
      _preferences = prefs;
      await prefs.setStringList(_hiddenTracksKey, _hiddenTrackIds.toList());
      await prefs.setStringList(_hiddenAlbumsKey, _hiddenAlbumKeys.toList());
      await prefs.setStringList(_hiddenArtistsKey, _hiddenArtistKeys.toList());
      await prefs.setString(
        _hiddenArtistLabelsKey,
        jsonEncode(_hiddenArtistLabels),
      );
      await prefs.setString(
        _hiddenAlbumLabelsKey,
        jsonEncode(
          _hiddenAlbumLabels.map(
            (key, value) =>
                MapEntry(key, {'artist': value.artist, 'album': value.album}),
          ),
        ),
      );
    } catch (_) {
      // Retain in-memory changes when persistence plugin is unavailable.
    }
    version.value++;
  }
}
