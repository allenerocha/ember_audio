// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/player/data/media_kit_audio_handler.dart';
import 'package:ember_audio/features/player/data/playback_origin_store.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:injectable/injectable.dart';

/// Service responsible for handling AI Voice Assistant (Siri & Google Assistant)
/// playback requests by searching across tracks, artists, albums, and playlists.
///
/// **Inputs**:
/// - Voice search query string
/// - Optional structured fields (`mediaType`, `artist`, `album`, `playlist`, `title`)
///
/// **Outputs**:
/// - `Future<bool>` indicating whether matching media was found and queued for playback.
///
/// **Side Effects**:
/// - Replaces current queue in [MediaKitAudioHandler] and triggers track playback.
@lazySingleton
class AssistantMediaSearchService {
  /// Creates the assistant media search service and registers it with [MediaKitAudioHandler].
  AssistantMediaSearchService({
    required LibraryRepository libraryRepository,
    required PlaylistRepository playlistRepository,
    required MediaKitAudioHandler audioHandler,
  }) : _libraryRepository = libraryRepository,
       _playlistRepository = playlistRepository,
       _audioHandler = audioHandler {
    _audioHandler.assistantMediaSearchService = this;
  }

  final LibraryRepository _libraryRepository;
  final PlaylistRepository _playlistRepository;
  final MediaKitAudioHandler _audioHandler;

  /// Executes voice search for tracks, artists, albums, or playlists and initiates playback.
  Future<bool> playFromSearch({
    required String query,
    String? mediaType,
    String? artist,
    String? album,
    String? playlist,
    String? title,
  }) async {
    final (parsedQuery, inferredType) = _parseVoiceCommand(query);
    final cleanQuery = parsedQuery.isNotEmpty ? parsedQuery : query.trim();
    final normalizedType = _normalizeMediaType(mediaType);
    final effectiveType = normalizedType.isNotEmpty
        ? normalizedType
        : inferredType;
    final targetArtist = artist?.trim();
    final targetAlbum = album?.trim();
    final targetPlaylist = playlist?.trim();
    final targetTitle = title?.trim();

    // 1. Explicit Playlist Request
    if (effectiveType == 'playlist' ||
        (targetPlaylist != null && targetPlaylist.isNotEmpty)) {
      final success = await _playPlaylist(targetPlaylist ?? cleanQuery);
      if (success) return true;
    }

    // 2. Explicit Artist Request
    if (effectiveType == 'artist' ||
        (targetArtist != null && targetArtist.isNotEmpty)) {
      final success = await _playArtist(targetArtist ?? cleanQuery);
      if (success) return true;
    }

    // 3. Explicit Album Request
    if (effectiveType == 'album' ||
        (targetAlbum != null && targetAlbum.isNotEmpty)) {
      final success = await _playAlbum(
        targetAlbum ?? cleanQuery,
        artistName: targetArtist,
      );
      if (success) return true;
    }

    // 4. Explicit Track Request
    if (effectiveType == 'track' ||
        (targetTitle != null && targetTitle.isNotEmpty)) {
      final success = await _playTrack(targetTitle ?? cleanQuery);
      if (success) return true;
    }

    // 5. Generic / Unspecified Query Search
    if (cleanQuery.isNotEmpty) {
      // Heuristic 1: Exact / close playlist match
      final playlistMatched = await _playPlaylist(cleanQuery);
      if (playlistMatched) return true;

      // Heuristic 2: Exact / close artist match
      final artistMatched = await _playArtist(cleanQuery);
      if (artistMatched) return true;

      // Heuristic 3: Exact / close album match
      final albumMatched = await _playAlbum(cleanQuery);
      if (albumMatched) return true;

      // Heuristic 4: Track title match
      final trackMatched = await _playTrack(cleanQuery);
      if (trackMatched) return true;

      // Heuristic 5: Full-text library search fallback
      final ftsMatched = await _playFromFullTextSearch(cleanQuery);
      if (ftsMatched) return true;
    }

    // 6. Default Fallback (Empty query or no match found)
    // If currently paused with queue, resume playback. Otherwise, play random library tracks.
    if (_audioHandler.trackQueue.isNotEmpty) {
      await _audioHandler.play();
      return true;
    }

    final tracksResult = await _libraryRepository.getTracks();
    final allTracks = tracksResult.fold(
      onFailure: (_) => <Track>[],
      onSuccess: (list) => list,
    );

    if (allTracks.isNotEmpty) {
      final shuffled = List<Track>.from(allTracks)..shuffle();
      await _audioHandler.setTrackQueue(shuffled);
      unawaited(PlaybackOriginStore.shared.save(const PlaybackOrigin()));
      return true;
    }

    return false;
  }

  /// Parses natural language voice commands to extract target search text and inferred media type.
  ///
  /// **Inputs**:
  /// - [rawQuery]: The spoken voice query (e.g. "play track Yesterday", "play artist Queen").
  ///
  /// **Outputs**:
  /// - A record `(parsedQuery, inferredType)` with stripped command verbs and identified media type ('track', 'album', 'artist', 'playlist', or '').
  static (String, String) _parseVoiceCommand(String rawQuery) {
    final text = rawQuery.trim();
    if (text.isEmpty) return ('', '');

    final patterns = [
      (
        RegExp(
          r'^(?:please\s+)?(?:play|listen\s+to|put\s+on)?\s*(?:the\s+)?track\s+',
          caseSensitive: false,
        ),
        'track',
      ),
      (
        RegExp(
          r'^(?:please\s+)?(?:play|listen\s+to|put\s+on)?\s*(?:the\s+)?song\s+',
          caseSensitive: false,
        ),
        'track',
      ),
      (
        RegExp(
          r'^(?:please\s+)?(?:play|listen\s+to|put\s+on)?\s*(?:the\s+)?artist\s+',
          caseSensitive: false,
        ),
        'artist',
      ),
      (
        RegExp(
          r'^(?:please\s+)?(?:play|listen\s+to|put\s+on)?\s*(?:the\s+)?band\s+',
          caseSensitive: false,
        ),
        'artist',
      ),
      (
        RegExp(
          r'^(?:please\s+)?(?:play|listen\s+to|put\s+on)?\s*(?:the\s+)?album\s+',
          caseSensitive: false,
        ),
        'album',
      ),
      (
        RegExp(
          r'^(?:please\s+)?(?:play|listen\s+to|put\s+on)?\s*(?:the\s+)?record\s+',
          caseSensitive: false,
        ),
        'album',
      ),
      (
        RegExp(
          r'^(?:please\s+)?(?:play|listen\s+to|put\s+on)?\s*(?:the\s+)?playlist\s+',
          caseSensitive: false,
        ),
        'playlist',
      ),
      // Catch-all: bare action verb with an optional filler word.
      // Handles phrases like "play me Slayer", "play some Metallica", "play us Tool".
      (
        RegExp(
          r'^(?:please\s+)?(?:play|shuffle|listen\s+to|put\s+on)\s+(?:me|some|us|a\s+bit\s+of|a\s+little|something\s+like)?\s*',
          caseSensitive: false,
        ),
        '',
      ),
    ];

    // Apple's Speech framework formattedString can append trailing punctuation (e.g. a
    // period at the end of a sentence). Stripping it ensures "Play Slayer." normalizes
    // to "Play Slayer" before verb-stripping so the search term comes out clean.
    final sanitized = text.replaceAll(RegExp(r'[.!?,;]+$'), '').trim();

    for (final (regex, inferredType) in patterns) {
      if (regex.hasMatch(sanitized)) {
        final stripped = sanitized.replaceFirst(regex, '').trim();
        if (stripped.isNotEmpty) {
          return (stripped, inferredType);
        }
      }
    }

    return (sanitized, '');
  }

  /// Normalizes system media types from Android (MediaStore focus) and iOS (Siri INMediaItemType).
  String _normalizeMediaType(String? rawType) {
    if (rawType == null) return '';
    final lower = rawType.toLowerCase();
    if (lower.contains('artist')) return 'artist';
    if (lower.contains('album')) return 'album';
    if (lower.contains('playlist')) return 'playlist';
    if (lower.contains('song') ||
        lower.contains('track') ||
        lower.contains('audio')) {
      return 'track';
    }
    return '';
  }

  /// Resolves and plays tracks from a matching playlist.
  Future<bool> _playPlaylist(String playlistName) async {
    if (playlistName.isEmpty) return false;
    final playlists = await _playlistRepository.watchPlaylists().first;
    if (playlists.isEmpty) return false;

    final targetLower = playlistName.toLowerCase();

    // Exact match first, then substring match
    Playlist? matched = playlists
        .where((p) => p.name.toLowerCase() == targetLower)
        .firstOrNull;

    matched ??= playlists
        .where(
          (p) =>
              p.name.toLowerCase().contains(targetLower) ||
              targetLower.contains(p.name.toLowerCase()),
        )
        .firstOrNull;

    if (matched == null) return false;

    final tracksResult = await _playlistRepository.getPlaylistTracks(
      matched.id,
    );
    final tracks = tracksResult.fold(
      onFailure: (_) => <Track>[],
      onSuccess: (list) => list,
    );

    if (tracks.isEmpty) return false;
    await _audioHandler.setTrackQueue(tracks);
    unawaited(
      PlaybackOriginStore.shared.save(
        PlaybackOrigin(playlistId: matched.id, playlistName: matched.name),
      ),
    );
    return true;
  }

  /// Resolves and plays tracks from a matching artist.
  Future<bool> _playArtist(String artistName) async {
    if (artistName.isEmpty) return false;
    final artistsResult = await _libraryRepository.getArtistOverviews();
    final artists = artistsResult.fold(
      onFailure: (_) => <ArtistOverview>[],
      onSuccess: (list) => list,
    );

    if (artists.isEmpty) return false;

    final targetLower = artistName.toLowerCase();

    ArtistOverview? matched = artists
        .where((a) => a.name.toLowerCase() == targetLower)
        .firstOrNull;

    matched ??= artists
        .where(
          (a) =>
              a.name.toLowerCase().contains(targetLower) ||
              targetLower.contains(a.name.toLowerCase()),
        )
        .firstOrNull;

    if (matched == null) return false;

    final tracksResult = await _libraryRepository.getTracksForArtist(
      matched.name,
    );
    final tracks = tracksResult.fold(
      onFailure: (_) => <Track>[],
      onSuccess: (list) => list,
    );

    if (tracks.isEmpty) return false;
    await _audioHandler.setTrackQueue(tracks);
    unawaited(
      PlaybackOriginStore.shared.save(PlaybackOrigin(artistKey: matched.name)),
    );
    return true;
  }

  /// Resolves and plays tracks from a matching album.
  Future<bool> _playAlbum(String albumName, {String? artistName}) async {
    if (albumName.isEmpty) return false;
    final searchResults = await _libraryRepository.searchLibrary(albumName);
    if (searchResults.albums.isEmpty) return false;

    final targetLower = albumName.toLowerCase();

    AlbumOverview? matched = searchResults.albums
        .where((a) => a.title.toLowerCase() == targetLower)
        .firstOrNull;

    if (matched == null && artistName != null && artistName.isNotEmpty) {
      final artistLower = artistName.toLowerCase();
      matched = searchResults.albums
          .where((a) => a.artistName.toLowerCase().contains(artistLower))
          .firstOrNull;
    }

    matched ??= searchResults.albums
        .where(
          (a) =>
              a.title.toLowerCase().contains(targetLower) ||
              targetLower.contains(a.title.toLowerCase()),
        )
        .firstOrNull;

    if (matched == null) return false;

    final albumKey = (matched.id.isNotEmpty && matched.id != 'unknown')
        ? matched.id
        : matched.title;
    final tracksResult = await _libraryRepository.getTracksForAlbum(
      matched.artistName,
      albumKey,
    );
    final tracks = tracksResult.fold(
      onFailure: (_) => <Track>[],
      onSuccess: (list) => list,
    );

    if (tracks.isEmpty) return false;
    await _audioHandler.setTrackQueue(tracks);
    unawaited(
      PlaybackOriginStore.shared.save(
        PlaybackOrigin(albumArtistKey: matched.artistName, albumKey: albumKey),
      ),
    );
    return true;
  }

  /// Resolves and plays a specific track title.
  Future<bool> _playTrack(String trackTitle) async {
    if (trackTitle.isEmpty) return false;
    final searchResults = await _libraryRepository.searchLibrary(trackTitle);
    if (searchResults.tracks.isEmpty) return false;

    final targetLower = trackTitle.toLowerCase();

    TrackOverview? matched = searchResults.tracks
        .where((t) => t.title.toLowerCase() == targetLower)
        .firstOrNull;

    matched ??= searchResults.tracks
        .where(
          (t) =>
              t.title.toLowerCase().contains(targetLower) ||
              targetLower.contains(t.title.toLowerCase()),
        )
        .firstOrNull;

    if (matched == null) return false;

    final allTracksResult = await _libraryRepository.getTracks();
    final allTracks = allTracksResult.fold(
      onFailure: (_) => <Track>[],
      onSuccess: (list) => list,
    );

    final targetTrackIndex = allTracks.indexWhere((t) => t.id == matched!.id);
    if (targetTrackIndex >= 0) {
      await _audioHandler.setTrackQueue(
        allTracks,
        startIndex: targetTrackIndex,
      );
      unawaited(PlaybackOriginStore.shared.save(const PlaybackOrigin()));
      return true;
    }

    final singleTrackResult = await _libraryRepository.getTrackById(matched.id);
    return singleTrackResult.fold(
      onFailure: (_) => false,
      onSuccess: (t) async {
        await _audioHandler.setTrackQueue([t]);
        unawaited(PlaybackOriginStore.shared.save(const PlaybackOrigin()));
        return true;
      },
    );
  }

  /// Full-text search fallback.
  Future<bool> _playFromFullTextSearch(String query) async {
    final results = await _libraryRepository.searchLibrary(query);
    if (results.isEmpty) return false;

    if (results.tracks.isNotEmpty) {
      final trackIds = results.tracks.map((t) => t.id).toList();
      final tracksResult = await _libraryRepository.getTracksByIds(trackIds);
      final tracks = tracksResult.fold(
        onFailure: (_) => <Track>[],
        onSuccess: (list) => list,
      );
      if (tracks.isNotEmpty) {
        await _audioHandler.setTrackQueue(tracks);
        unawaited(PlaybackOriginStore.shared.save(const PlaybackOrigin()));
        return true;
      }
    }

    if (results.albums.isNotEmpty) {
      final album = results.albums.first;
      return _playAlbum(album.title, artistName: album.artistName);
    }

    if (results.artists.isNotEmpty) {
      final artist = results.artists.first;
      return _playArtist(artist.name);
    }

    return false;
  }
}
