// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';

/// Contract for remote server configuration, browsing, and downloads.
abstract class RemoteRepository {
  /// Watches configured servers.
  Stream<List<RemoteServer>> watchServers();

  /// Watches download jobs.
  Stream<List<DownloadJob>> watchJobs();

  /// Creates or updates a server and stores [password] securely.
  Future<Result<RemoteServer>> saveServer({
    String? id,
    required String name,
    required String host,
    required int port,
    required String username,
    required String password,
    required String remoteRoot,
    ServerType serverType = .sftp,
  });

  /// Deletes a server and its stored credentials.
  Future<Result<void>> deleteServer(String id);

  /// Tests connectivity for [serverId].
  Future<Result<void>> testConnection(String serverId);

  /// Lists remote entries under [remotePath].
  Future<Result<List<RemoteEntry>>> listDirectory(
    String serverId,
    String remotePath,
  );

  /// Enqueues a download job.
  Future<Result<DownloadJob>> enqueueDownload({
    required String serverId,
    required String remotePath,
    String? displayName,
  });

  /// Cancels a download job.
  Future<Result<void>> cancelDownload(String jobId);

  /// Retries a failed download job.
  Future<Result<void>> retryDownload(String jobId);

  /// Clears completed download jobs from database.
  Future<Result<void>> clearCompletedDownloads();

  /// Adds a remote entry directly to local library without downloading the full audio file.
  Future<Result<Track>> addToLibrary({
    required String serverId,
    required RemoteEntry entry,
    Map<String, dynamic>? preloadedMetadata,
  });

  /// Indexes all available remote tracks on [serverId] and imports them to the local library.
  Future<Result<int>> importServerTracks(
    String serverId, {
    void Function(
      int processed,
      int total,
      String phase,
      String? error, {
      String? currentTrack,
      String? completedTrack,
      String? failedTrack,
    })?
    onProgress,
    bool Function()? isCancelled,
    int? maxConcurrent,
  });

  /// Resolves playable stream URL or cached file path for a remote track.
  Future<Result<String>> getPlayableUri(Track track);

  /// Prefetches audio data for [track] into local cache for seamless playback.
  Future<Result<String>> prefetchTrack(Track track);

  /// Checks the source server for any track or tag updates for [track] and applies them.
  /// Returns the updated [Track] if changes were applied, or the original [track] if up to date.
  Future<Result<Track>> syncTrackMetadata(Track track);

  /// Attempts to reconcile a remote track whose server ID may have changed
  /// (e.g. after a Navidrome or Subsonic rescan). Searches the server by
  /// title, artist, and duration, updates the local database with the new
  /// remote path, and returns the updated [Track].
  Future<Result<Track>> reconcileRemoteTrack(Track track);

  /// Stars or unstars a track on its remote server (Navidrome / Subsonic or Plex).
  Future<Result<bool>> setRemoteTrackFavorite(
    Track track, {
    required bool isFavorite,
  });

  /// Resolves back artwork for a remote track.
  ///
  /// Checks local cache / downloaded files first. For SFTP servers, searches
  /// the remote parent folder for companion back cover images and remote file header.
  /// For streaming servers (Subsonic/Plex), probes the audio stream header for
  /// embedded back cover images. Extracted artwork is saved to local storage
  /// and recorded in the database.
  Future<String?> resolveRemoteBackArtwork(Track track);

  /// Resolves missing back artwork for all remote tracks in the library.
  /// Returns the number of back artworks resolved and saved.
  Future<int> resolveMissingRemoteBackArtworks({int maxConcurrency = 2});

  /// Watches remote paths that are already added to the local library (either streaming or downloaded) for [serverId].
  Stream<Set<String>> watchLibraryRemotePaths(String serverId);

  /// Watches remote paths that are downloaded locally on disk for [serverId].
  Stream<Set<String>> watchDownloadedRemotePaths(String serverId);

  /// Returns remote paths that are already in the local library (either streaming or downloaded) for [serverId].
  Future<Set<String>> getExistingRemotePaths(String serverId);

  /// Processes queued downloads (idempotent worker entry).
  Future<void> processQueue();

  /// Fetches playlists available on [serverId].
  Future<Result<List<RemotePlaylist>>> getRemotePlaylists(String serverId);

  /// Fetches tracks belonging to [playlistId] on [serverId].
  Future<Result<List<RemotePlaylistTrack>>> getRemotePlaylistTracks(
    String serverId,
    String playlistId,
  );

  /// Imports a remote playlist into the local library and creates a local playlist.
  ///
  /// Checks whether remote tracks are already in the library before adding them.
  Future<Result<Playlist>> importRemotePlaylist(
    String serverId,
    RemotePlaylist playlist, {
    void Function(int processed, int total, String trackName)? onProgress,
  });
}
