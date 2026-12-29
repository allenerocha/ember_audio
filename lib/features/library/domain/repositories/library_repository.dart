// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';

/// Contract for local library persistence and import.
abstract class LibraryRepository {
  /// Watches lightweight artist overviews (id, name, picturePath, albumCount, trackCount).
  Stream<List<ArtistOverview>> watchArtistOverviews({
    LibraryGroupingMode? groupBy,
    bool downloadedOnly = false,
  });

  /// Returns lightweight artist overviews once.
  Future<Result<List<ArtistOverview>>> getArtistOverviews({
    LibraryGroupingMode? groupBy,
    bool downloadedOnly = false,
  });

  /// Returns all tracks for a specific artist.
  Future<Result<List<Track>>> getTracksForArtist(String artistName);

  /// Returns all tracks for multiple artists in a single batch query.
  Future<Result<List<Track>>> getTracksForArtists(List<String> artistNames);

  /// Watches lightweight album overviews for a given artist.
  Stream<List<AlbumOverview>> watchAlbumOverviewsForArtist(
    String artistName, {
    bool downloadedOnly = false,
  });

  /// Watches all lightweight album overviews across the entire library.
  Stream<List<AlbumOverview>> watchAlbumOverviews({
    bool downloadedOnly = false,
  });

  /// Watches lightweight album overviews where the artist appears as a guest or on compilations.
  Stream<List<AlbumOverview>> watchAppearsOnAlbumOverviewsForArtist(
    String artistName, {
    bool downloadedOnly = false,
  });

  /// Watches tracks for a given artist.
  Stream<List<Track>> watchTracksForArtist(String artistName);

  /// Returns lightweight album overviews for a given artist once.
  Future<Result<List<AlbumOverview>>> getAlbumOverviewsForArtist(
    String artistName, {
    bool downloadedOnly = false,
  });

  /// Returns all lightweight album overviews across the entire library once.
  Future<Result<List<AlbumOverview>>> getAlbumOverviews({
    bool downloadedOnly = false,
  });

  /// Returns lightweight album overviews where the artist appears as a guest or on compilations once.
  Future<Result<List<AlbumOverview>>> getAppearsOnAlbumOverviewsForArtist(
    String artistName, {
    bool downloadedOnly = false,
  });

  /// Watches tracks for a specific album by artist and album name.
  Stream<List<Track>> watchTracksForAlbum(String artistName, String albumName);

  /// Watches lightweight track overviews for a specific album.
  Stream<List<TrackOverview>> watchTrackOverviewsForAlbum(
    String artistName,
    String albumName,
  );

  /// Returns tracks for a specific album by artist and album name once.
  Future<Result<List<Track>>> getTracksForAlbum(
    String artistName,
    String albumName,
  );

  /// Returns lightweight track overviews for a specific album once.
  Future<Result<List<TrackOverview>>> getTrackOverviewsForAlbum(
    String artistName,
    String albumName,
  );

  /// Watches all tracks ordered by title.
  Stream<List<Track>> watchTracks();

  /// Returns all tracks once.
  Future<Result<List<Track>>> getTracks();

  /// Returns tracks matching [ids], preserving order. Missing ids are skipped.
  Future<Result<List<Track>>> getTracksByIds(List<String> ids);

  /// Returns a track by id.
  Future<Result<Track>> getTrackById(String id);

  /// Full-text search across artists, albums, and tracks.
  ///
  /// When [titleOnly] is true, only matches each entity's own name/title
  /// (artist name, album title, track title) rather than subtitle metadata.
  Future<LibrarySearchResults> searchLibrary(
    String query, {
    int limit = 50,
    bool titleOnly = false,
  });

  /// Upserts a track into SQLite.
  Future<Result<Track>> upsertTrack(Track track);

  /// Batch upserts multiple tracks into SQLite, resolving artists, albums,
  /// genres, artworks, and tags with high-performance batch operations.
  Future<Result<int>> batchUpsertTracks(
    List<Track> tracks, {
    Map<String, Map<String, String>>? trackTags,
    void Function(int processed, int total)? onProgress,
  });

  /// Saves genres with vote counts for a specific track.
  Future<Result<void>> saveTrackGenres(
    String trackId,
    List<({String name, int count})> genres,
  );

  /// Increments the playback count for a specific track by 1.
  Future<Result<void>> incrementPlayCount(String trackId);

  /// Increments the skip count for a specific track by 1.
  Future<Result<void>> incrementSkipCount(String trackId);

  /// Deletes a track by id.
  Future<Result<void>> deleteTrack(String id);

  /// Deletes multiple tracks immediately by their IDs.
  Future<Result<void>> deleteTracks(List<String> ids);

  /// Offloads downloaded remote tracks by deleting their local audio files and
  /// reverting them back to stream from their remote source.
  ///
  /// Only tracks downloaded from a remote source are affected. Returns the list
  /// of updated [Track] entities that were offloaded.
  Future<Result<List<Track>>> offloadTracks(List<String> ids);

  /// Trashes a track by id (hide and schedule for delete).
  Future<Result<void>> trashTrack(String id);

  /// Trashes multiple tracks by their IDs.
  Future<Result<void>> trashTracks(List<String> ids);

  /// Emits all tracks marked for trash ordered by expiration time.
  Stream<List<Track>> watchTrashedTracks();

  /// Gets all tracks marked for trash.
  Future<Result<List<Track>>> getTrashedTracks();

  /// Restores a trashed track by id.
  Future<Result<void>> restoreTrack(String id);

  /// Restores multiple trashed tracks by their IDs.
  Future<Result<void>> restoreTracks(List<String> ids);

  /// Imports media files from [paths] into the library folder and database.
  Future<Result<List<Track>>> importPaths(
    List<String> paths, {
    void Function(int current, int total)? onProgress,
  });

  /// Scans [directoryPath] for supported media and imports new files.
  Future<Result<List<Track>>> scanDirectory(
    String directoryPath, {
    void Function(int current, int total)? onProgress,
  });

  /// Marks a track as played (sets isNew = false).
  Future<Result<void>> markTrackPlayed(String id);

  /// Marks a track as corrupted (sets isCorrupted = true).
  Future<Result<void>> markTrackCorrupted(String id);

  /// Toggles the favorite status of a track and returns the new favorite state.
  Future<Result<bool>> toggleTrackFavorite(String trackId);

  /// Toggles the favorite status of an album and returns the new favorite state.
  Future<Result<bool>> toggleAlbumFavorite(String albumId);

  /// Watches whether the album with [albumId] is marked as favorite.
  Stream<bool> watchAlbumFavorite(String albumId);

  /// Toggles the favorite status of an artist and returns the new favorite state.
  Future<Result<bool>> toggleArtistFavorite(String artistId);

  /// Watches all tracks marked as favorite, ordered by most recently played / added.
  Stream<List<Track>> watchFavoriteTracks();

  /// Returns all favorite tracks once.
  Future<Result<List<Track>>> getFavoriteTracks();

  /// Watches lightweight track overviews of favorite tracks.
  Stream<List<TrackOverview>> watchFavoriteTrackOverviews();
}
