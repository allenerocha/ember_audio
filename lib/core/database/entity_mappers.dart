// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:drift/drift.dart';
import 'package:ember_audio/core/database/app_database.dart' as db;
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/player/data/audio_equalizer_service.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';

/// Maps Drift rows to domain entities and companions.
abstract final class EntityMappers {
  /// Maps an artwork row to a domain [Artwork].
  static Artwork artworkFromRow(db.Artwork row) {
    return Artwork(
      id: row.id,
      sourcePath: AppPathResolver.resolve(row.sourcePath),
      smallPath: row.smallPath != null
          ? AppPathResolver.resolve(row.smallPath!)
          : null,
      mediumPath: row.mediumPath != null
          ? AppPathResolver.resolve(row.mediumPath!)
          : null,
      largePath: row.largePath != null
          ? AppPathResolver.resolve(row.largePath!)
          : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAtMs,
        isUtc: true,
      ),
    );
  }

  /// Maps a track row and optional joined artist/album/artwork rows to a domain [Track].
  static Track trackFromRow(
    db.Track row, {
    db.Artist? artistRow,
    db.Album? albumRow,
    db.Artist? albumArtistRow,
    db.Artwork? artworkRow,
    db.Artwork? albumArtworkRow,
    List<String> genres = const [],
  }) {
    final effectiveArtwork = artworkRow ?? albumArtworkRow;
    return Track(
      id: row.id,
      path: AppPathResolver.resolve(row.path),
      title: row.title,
      artist: artistRow?.name ?? '',
      album: albumRow?.title ?? '',
      albumArtist: albumArtistRow?.name ?? artistRow?.name,
      artistId: row.artistId ?? artistRow?.id,
      albumId: row.albumId ?? albumRow?.id,
      musicBrainzId: row.musicBrainzId,
      artistMusicBrainzId: artistRow?.musicBrainzId,
      albumMusicBrainzId: albumRow?.musicBrainzId,
      albumArtistMusicBrainzId: albumArtistRow?.musicBrainzId,
      durationMs: row.durationMs,
      format: row.format,
      artworkPath: effectiveArtwork?.sourcePath != null
          ? AppPathResolver.resolve(effectiveArtwork!.sourcePath)
          : null,
      smallArtworkPath: effectiveArtwork?.smallPath != null
          ? AppPathResolver.resolve(effectiveArtwork!.smallPath!)
          : null,
      mediumArtworkPath: effectiveArtwork?.mediumPath != null
          ? AppPathResolver.resolve(effectiveArtwork!.mediumPath!)
          : null,
      largeArtworkPath: effectiveArtwork?.largePath != null
          ? AppPathResolver.resolve(effectiveArtwork!.largePath!)
          : null,
      source: row.source,
      remotePath: row.remotePath,
      checksum: row.checksum,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAtMs,
        isUtc: true,
      ),
      deleteAt: row.deleteAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(row.deleteAtMs!, isUtc: true)
          : null,
      trackNumber: row.trackNumber,
      discNumber: row.discNumber,
      year: albumRow?.year,
      genres: genres,
      isExplicit: row.isExplicit,
      isNew: row.isNew,
      playCount: row.playCount,
      skipCount: row.skipCount,
      bitrate: row.bitrate,
      sampleRate: row.sampleRate,
      isCorrupted: row.isCorrupted,
      isFavorite: row.isFavorite,
      lastPlayedAt: row.lastPlayedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(
              row.lastPlayedAtMs!,
              isUtc: true,
            )
          : null,
    );
  }

  /// Maps a compiled [db.TracksWithDetailsResult] query view row to a domain [Track].
  static Track trackFromView(
    db.TracksWithDetailsResult row, {
    List<String> genres = const [],
  }) {
    return Track(
      id: row.id,
      path: AppPathResolver.resolve(row.path),
      title: row.title,
      artist: row.artistName ?? '',
      album: row.albumTitle ?? '',
      albumArtist: row.albumArtistName ?? row.artistName,
      artistId: row.artistId,
      albumId: row.albumId,
      musicBrainzId: row.musicBrainzId,
      artistMusicBrainzId: row.artistMusicBrainzId,
      albumMusicBrainzId: row.albumMusicBrainzId,
      albumArtistMusicBrainzId: row.albumArtistMusicBrainzId,
      durationMs: row.durationMs,
      format: row.format,
      artworkPath: row.artworkSourcePath != null
          ? AppPathResolver.resolve(row.artworkSourcePath!)
          : null,
      smallArtworkPath: row.artworkSmallPath != null
          ? AppPathResolver.resolve(row.artworkSmallPath!)
          : null,
      mediumArtworkPath: row.artworkMediumPath != null
          ? AppPathResolver.resolve(row.artworkMediumPath!)
          : null,
      largeArtworkPath: row.artworkLargePath != null
          ? AppPathResolver.resolve(row.artworkLargePath!)
          : null,
      source: row.source,
      remotePath: row.remotePath,
      checksum: row.checksum,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAtMs,
        isUtc: true,
      ),
      deleteAt: row.deleteAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(row.deleteAtMs!, isUtc: true)
          : null,
      trackNumber: row.trackNumber,
      discNumber: row.discNumber,
      year: row.albumYear,
      genres: genres,
      isExplicit: row.isExplicit,
      isNew: row.isNew,
      playCount: row.playCount,
      skipCount: row.skipCount,
      bitrate: row.bitrate,
      sampleRate: row.sampleRate,
      isCorrupted: row.isCorrupted,
      isFavorite: row.isFavorite,
      lastPlayedAt: row.lastPlayedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(
              row.lastPlayedAtMs!,
              isUtc: true,
            )
          : null,
    );
  }

  /// Maps a track row and optional joined artist/album/artwork rows to a lightweight domain [TrackOverview].
  static TrackOverview trackOverviewFromRow(
    db.Track row, {
    db.Artist? artistRow,
    db.Album? albumRow,
    db.Artist? albumArtistRow,
    db.Artwork? artworkRow,
    List<String> genres = const [],
  }) {
    return TrackOverview(
      id: row.id,
      title: row.title,
      artist: artistRow?.name ?? '',
      album: albumRow?.title ?? '',
      albumArtist: albumArtistRow?.name ?? artistRow?.name,
      artistId: row.artistId ?? artistRow?.id,
      albumId: row.albumId ?? albumRow?.id,
      trackNumber: row.trackNumber,
      discNumber: row.discNumber,
      genres: genres,
      durationMs: row.durationMs,
      format: row.format,
      artworkPath: artworkRow?.largePath != null
          ? AppPathResolver.resolve(artworkRow!.largePath!)
          : (artworkRow?.sourcePath != null
                ? AppPathResolver.resolve(artworkRow!.sourcePath)
                : null),
      smallArtworkPath: artworkRow?.smallPath != null
          ? AppPathResolver.resolve(artworkRow!.smallPath!)
          : null,
      mediumArtworkPath: artworkRow?.mediumPath != null
          ? AppPathResolver.resolve(artworkRow!.mediumPath!)
          : null,
      largeArtworkPath: artworkRow?.largePath != null
          ? AppPathResolver.resolve(artworkRow!.largePath!)
          : null,
      isExplicit: row.isExplicit,
      bitrate: row.bitrate,
      sampleRate: row.sampleRate,
      isCorrupted: row.isCorrupted,
      isFavorite: row.isFavorite,
      source: row.source,
      path: AppPathResolver.resolve(row.path),
      remotePath: row.remotePath,
    );
  }

  /// Maps a compiled [db.TracksWithDetailsResult] query view row to a [TrackOverview].
  static TrackOverview trackOverviewFromView(
    db.TracksWithDetailsResult row, {
    List<String> genres = const [],
  }) {
    return TrackOverview(
      id: row.id,
      title: row.title,
      artist: row.artistName ?? '',
      album: row.albumTitle ?? '',
      albumArtist: row.albumArtistName ?? row.artistName,
      artistId: row.artistId,
      albumId: row.albumId,
      trackNumber: row.trackNumber,
      discNumber: row.discNumber,
      genres: genres,
      durationMs: row.durationMs,
      format: row.format,
      artworkPath: row.artworkLargePath != null
          ? AppPathResolver.resolve(row.artworkLargePath!)
          : (row.artworkSourcePath != null
                ? AppPathResolver.resolve(row.artworkSourcePath!)
                : null),
      smallArtworkPath: row.artworkSmallPath != null
          ? AppPathResolver.resolve(row.artworkSmallPath!)
          : null,
      mediumArtworkPath: row.artworkMediumPath != null
          ? AppPathResolver.resolve(row.artworkMediumPath!)
          : null,
      largeArtworkPath: row.artworkLargePath != null
          ? AppPathResolver.resolve(row.artworkLargePath!)
          : null,
      isExplicit: row.isExplicit,
      bitrate: row.bitrate,
      sampleRate: row.sampleRate,
      isCorrupted: row.isCorrupted,
      isFavorite: row.isFavorite,
      source: row.source,
      path: AppPathResolver.resolve(row.path),
      remotePath: row.remotePath,
    );
  }

  /// Maps a domain track to a Drift companion.
  static db.TracksCompanion trackToCompanion(Track track) {
    return db.TracksCompanion.insert(
      id: track.id,
      path: track.path,
      title: track.title,
      artistId: Value(track.artistId),
      displayArtist: Value(track.artist),
      albumId: Value(track.albumId),
      musicBrainzId: Value(track.musicBrainzId),
      durationMs: Value(track.durationMs),
      format: track.format,
      source: track.source,
      remotePath: Value(track.remotePath),
      checksum: Value(track.checksum),
      createdAtMs: track.createdAt.toUtc().millisecondsSinceEpoch,
      deleteAtMs: Value(track.deleteAt?.toUtc().millisecondsSinceEpoch),
      trackNumber: Value(track.trackNumber),
      discNumber: Value(track.discNumber),
      isExplicit: Value(track.isExplicit),
      isNew: Value(track.isNew),
      playCount: Value(track.playCount),
      skipCount: Value(track.skipCount),
      bitrate: Value(track.bitrate),
      sampleRate: Value(track.sampleRate),
      isFavorite: Value(track.isFavorite),
      lastPlayedAtMs: Value(track.lastPlayedAt?.toUtc().millisecondsSinceEpoch),
    );
  }

  /// Maps a playlist row.
  static Playlist playlistFromRow(db.Playlist row, {int trackCount = 0}) {
    return Playlist(
      id: row.id,
      name: row.name,
      description: row.description,
      mood: row.mood,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAtMs,
        isUtc: true,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAtMs,
        isUtc: true,
      ),
      trackCount: trackCount,
      sortBy: row.sortBy,
      isSystem: row.isSystem,
      remoteServerId: row.remoteServerId,
      remotePlaylistId: row.remotePlaylistId,
    );
  }

  /// Maps a remote server row.
  static RemoteServer remoteServerFromRow(db.RemoteServer row) {
    return RemoteServer(
      id: row.id,
      name: row.name,
      host: row.host,
      port: row.port,
      username: row.username,
      remoteRoot: row.remoteRoot,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAtMs,
        isUtc: true,
      ),
      serverType: row.serverType,
    );
  }

  /// Maps a download job row.
  static DownloadJob downloadJobFromRow(db.DownloadJob row) {
    return DownloadJob(
      id: row.id,
      serverId: row.serverId,
      remotePath: row.remotePath,
      displayName: row.displayName,
      localPath: AppPathResolver.resolve(row.localPath),
      status: row.status,
      progress: row.progress,
      errorMessage: row.errorMessage,
      retryCount: row.retryCount,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAtMs,
        isUtc: true,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAtMs,
        isUtc: true,
      ),
    );
  }

  /// Maps player settings row.
  static PlayerSettingsEntity settingsFromRow(db.PlayerSetting row) {
    return PlayerSettingsEntity(
      visualizerStyle: row.visualizerStyle,
      shuffleEnabled: row.shuffleEnabled,
      repeatMode: row.repeatMode,
      themePreference: row.themePreference,
      themeScheme: row.themeScheme,
      density: row.density,
      layoutMode: row.layoutMode,
      orientationLock: row.orientationLock,
      libraryGrouping: row.libraryGrouping,
      localeOverride: row.localeOverride,
      maxConcurrentDownloads: row.maxConcurrentDownloads,
      resumePlayback: row.resumePlayback,
      crossfade: row.crossfade,
      normalizeVolume: row.normalizeVolume,
      normalizationLevel: row.normalizationLevel,
      hideIncompatibleRemoteFiles: row.hideIncompatibleRemoteFiles,
      crashlyticsEnabled: row.crashlyticsEnabled,
      crashlyticsPrompted: row.crashlyticsPrompted,
      autoRegenerateMoodPlaylists: row.autoRegenerateMoodPlaylists,
      streamingQuality: row.streamingQuality,
      downloadQuality: row.downloadQuality,
      downloadOverWifiOnly: row.downloadOverWifiOnly,
      downloadNotificationsEnabled: row.downloadNotificationsEnabled,
      downloadNotificationStyle: row.downloadNotificationStyle,
      rssAutoCheckEnabled: row.rssAutoCheckEnabled,
      rssCheckInterval: row.rssCheckInterval,
      rssNotifyNewEpisodesEnabled: row.rssNotifyNewEpisodesEnabled,
      rssAutoDownloadNewEpisodesEnabled: row.rssAutoDownloadNewEpisodesEnabled,
      rssPreferSkipRewindControls: row.rssPreferSkipRewindControls,
      deleteCompletedPodcastDownloads: row.deleteCompletedPodcastDownloads,
      autoOffloadDuration: row.autoOffloadDuration,
      downloadStorageLimit: row.downloadStorageLimit,
      offlineOnlyWhenNoWifi: row.offlineOnlyWhenNoWifi,
      offlineOnlyDuration: row.offlineOnlyDuration,
      offlineOnlyExpiresAtMs: row.offlineOnlyExpiresAtMs,
      lastFmEnabled: row.lastFmEnabled,
      listenBrainzEnabled: row.listenBrainzEnabled,
      scrobblePodcasts: row.scrobblePodcasts,
      scrobbleWifiOnly: row.scrobbleWifiOnly,
      equalizerEnabled: row.equalizerEnabled,
      equalizerPreset: row.equalizerPreset,
      equalizerBands: AudioEqualizerService.bandsFromJson(row.equalizerBands),
      bassBoost: row.bassBoost,
      trebleBoost: row.trebleBoost,
      customEqualizerPresets: AudioEqualizerService.customPresetsFromJson(
        row.customEqualizerPresets,
      ),
    );
  }

  /// Maps pending scrobble row.
  static PendingScrobbleEntity pendingScrobbleFromRow(db.PendingScrobble row) {
    return PendingScrobbleEntity(
      id: row.id,
      service: row.service,
      trackTitle: row.trackTitle,
      artistName: row.artistName,
      albumName: row.albumName,
      durationMs: row.durationMs,
      timestampMs: row.timestampMs,
      createdAtMs: row.createdAtMs,
      retryCount: row.retryCount,
    );
  }
}
