// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/playlist_format_service.dart';

/// Contract for playlist persistence.
abstract class PlaylistRepository {
  /// Reserved identifier for the system-managed Favorites playlist.
  static const String kFavoritesPlaylistId = 'system_favorites';

  /// Watches playlists with track counts.
  Stream<List<Playlist>> watchPlaylists();

  /// Watches tracks in a playlist ordered by position.
  Stream<List<Track>> watchPlaylistTracks(String playlistId);

  /// Watches lightweight track overviews in a playlist ordered by position.
  Stream<List<TrackOverview>> watchPlaylistTrackOverviews(String playlistId);

  /// Creates a playlist with optional [description], [mood], images, and remote identity.
  Future<Result<Playlist>> createPlaylist(
    String name, {
    String? description,
    String? mood,
    File? coverFile,
    File? bgFile,
    String? remoteServerId,
    String? remotePlaylistId,
  });

  /// Updates a playlist's [name], optional [description], and images.
  Future<Result<Playlist>> updatePlaylist(
    String id, {
    required String name,
    String? description,
    File? coverFile,
    bool removeCover = false,
    File? bgFile,
    bool removeBg = false,
  });

  /// Renames a playlist.
  Future<Result<Playlist>> renamePlaylist(String id, String name);

  /// Deletes a playlist and its items.
  Future<Result<void>> deletePlaylist(String id);

  /// Adds a track to a playlist.
  ///
  /// No-ops if the track is already in the playlist.
  Future<Result<void>> addTrack(String playlistId, String trackId);

  /// Adds multiple tracks to a playlist.
  ///
  /// Skips tracks that are already in the playlist (and duplicates within
  /// [trackIds]). Returns the number of tracks actually inserted.
  Future<Result<int>> addTracks(String playlistId, List<String> trackIds);

  /// Returns the subset of [trackIds] already present in [playlistId].
  Future<Set<String>> getExistingTrackIds(
    String playlistId,
    Iterable<String> trackIds,
  );

  /// For each playlist in [playlistIds], returns which of [trackIds] are
  /// already present in that playlist.
  Future<Map<String, Set<String>>> getExistingTrackIdsByPlaylist(
    Iterable<String> playlistIds,
    Iterable<String> trackIds,
  );

  /// Replaces all tracks in a playlist with [trackIds] in order.
  Future<Result<void>> replaceTracks(String playlistId, List<String> trackIds);

  /// Returns the mood-generated playlist for [mood], or null if none exists.
  Future<Result<Playlist?>> findPlaylistByMood(String mood);

  /// Returns all mood-generated playlists.
  Future<Result<List<Playlist>>> getMoodPlaylists();

  /// Removes a track membership.
  Future<Result<void>> removeTrack(String playlistItemId);

  /// Removes multiple tracks from a playlist by track IDs.
  Future<Result<void>> removeTracksFromPlaylist(
    String playlistId,
    List<String> trackIds,
  );

  /// Reorders playlist items to match [orderedTrackIds] and optionally updates [sortBy].
  Future<Result<void>> reorderTracks(
    String playlistId,
    List<String> orderedTrackIds, {
    PlaylistSortOption? sortBy,
  });

  /// Returns tracks for a playlist once.
  Future<Result<List<Track>>> getPlaylistTracks(String playlistId);

  /// Returns the playlist item ID (junction row) for a given [trackId] in
  /// [playlistId], or `null` if not found.
  Future<String?> getPlaylistItemIdForTrack(String playlistId, String trackId);

  /// Imports an M3U, M3U8, or XSPF playlist file into the library.
  Future<Result<Playlist>> importPlaylist(File playlistFile);

  /// Exports a playlist into M3U, M3U8, or XSPF format to [targetFilePath].
  Future<Result<File>> exportPlaylist(
    String playlistId,
    String targetFilePath,
    PlaylistFormat format,
  );
}
