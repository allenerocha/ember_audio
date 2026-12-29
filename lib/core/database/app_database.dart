// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'dart:math' as math;

import 'package:ember_audio/core/database/genre_mood_seeds.dart';
import 'package:ember_audio/core/database/library_fts.dart';
import 'package:ember_audio/core/database/tag_type_seeds.dart';
import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' show Database;
import 'package:uuid/uuid.dart';

export 'package:ember_audio/core/domain/enums.dart';

part 'app_database.g.dart';

/// Normalized artists table.
class Artists extends Table {
  /// Primary key.
  TextColumn get id => text()();

  /// Display name.
  TextColumn get name => text()();

  /// MusicBrainz Artist ID (MBID).
  TextColumn get musicBrainzId => text().nullable()();

  /// External URL.
  TextColumn get linkUrl => text().nullable()();

  /// Biography text.
  TextColumn get bio => text().nullable()();

  /// Whether artist is favorited / liked.
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Normalized albums table.
class Albums extends Table {
  /// Primary key.
  TextColumn get id => text()();

  /// Display title.
  TextColumn get title => text()();

  /// Foreign key to Artists.
  TextColumn get artistId => text().nullable().references(Artists, #id)();

  /// Formatted display artist string when album has multiple artists.
  TextColumn get displayArtist => text().nullable()();

  /// MusicBrainz Album/Release ID (MBID).
  TextColumn get musicBrainzId => text().nullable()();

  /// Release year of the album (e.g. 2005, 2019).
  IntColumn get year => integer().nullable()();

  /// Whether album is favorited / liked.
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Local media tracks table.
class Tracks extends Table {
  /// Primary key.
  TextColumn get id => text()();

  /// Absolute local file path.
  TextColumn get path => text()();

  /// Display title.
  TextColumn get title => text()();

  /// Foreign key reference to Artists.
  TextColumn get artistId => text().nullable().references(Artists, #id)();

  /// Formatted display artist string when track has multiple artists.
  TextColumn get displayArtist => text().nullable()();

  /// Foreign key reference to Albums.
  TextColumn get albumId => text().nullable().references(Albums, #id)();

  /// MusicBrainz Track/Recording ID (MBID).
  TextColumn get musicBrainzId => text().nullable()();

  /// Duration in milliseconds.
  IntColumn get durationMs => integer().withDefault(const Constant(0))();

  /// File format extension.
  TextColumn get format => text()();

  /// Origin of the track.
  IntColumn get source => intEnum<TrackSource>()();

  /// Remote path when sourced from SFTP.
  TextColumn get remotePath => text().nullable()();

  /// Optional content checksum.
  TextColumn get checksum => text().nullable()();

  /// Creation timestamp (UTC milliseconds).
  IntColumn get createdAtMs => integer()();

  /// Timestamp to permanently delete the track (UTC milliseconds). If null, not trashed.
  IntColumn get deleteAtMs => integer().nullable()();

  /// Track number on the album.
  IntColumn get trackNumber => integer().nullable()();

  /// Disc number.
  IntColumn get discNumber => integer().nullable()();

  /// Whether the track is marked as explicit.
  BoolColumn get isExplicit => boolean().withDefault(const Constant(false))();

  /// Whether the track is newly imported/downloaded and unplayed.
  BoolColumn get isNew => boolean().withDefault(const Constant(true))();

  /// Total playback count.
  IntColumn get playCount => integer().withDefault(const Constant(0))();

  /// Total skip count (skipped before 10% playback).
  IntColumn get skipCount => integer().withDefault(const Constant(0))();

  /// Bitrate in kbps.
  IntColumn get bitrate => integer().nullable()();

  /// Sample rate in Hz.
  IntColumn get sampleRate => integer().nullable()();

  /// Whether the track is corrupted / failed format recognition.
  BoolColumn get isCorrupted => boolean().withDefault(const Constant(false))();

  /// Timestamp when the track was last played/listened to (UTC milliseconds).
  IntColumn get lastPlayedAtMs => integer().nullable()();

  /// Whether the track is favorited / liked.
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Normalized genres table.
class Genres extends Table {
  /// Primary key (normalized lowercase string, e.g. 'metal').
  TextColumn get id => text()();

  /// Display name of the genre (e.g. 'Metal').
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Junction table relating tracks to genres with ranking/vote count.
class TrackGenres extends Table {
  /// Track reference.
  TextColumn get trackId =>
      text().references(Tracks, #id, onDelete: KeyAction.cascade)();

  /// Genre reference.
  TextColumn get genreId =>
      text().references(Genres, #id, onDelete: KeyAction.cascade)();

  /// Ranking / vote count (0 for file metadata, >0 for MusicBrainz vote count).
  IntColumn get count => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {trackId, genreId};
}

/// Central artwork record holding all resolution variants.
class Artworks extends Table {
  /// Primary key.
  TextColumn get id => text()();

  /// Original extracted / imported image path.
  TextColumn get sourcePath => text()();

  /// 128x128 thumbnail path.
  TextColumn get smallPath => text().nullable()();

  /// 512×512 thumbnail path.
  TextColumn get mediumPath => text().nullable()();

  /// 2048×2048 high-res thumbnail path.
  TextColumn get largePath => text().nullable()();

  /// Creation timestamp (UTC milliseconds).
  IntColumn get createdAtMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Junction table relating Artists to Artworks.
class ArtistArtworks extends Table {
  /// Artist reference.
  TextColumn get artistId =>
      text().references(Artists, #id, onDelete: KeyAction.cascade)();

  /// Artwork reference.
  TextColumn get artworkId =>
      text().references(Artworks, #id, onDelete: KeyAction.cascade)();

  /// Whether this artwork is the primary photo displayed for the artist.
  BoolColumn get primary => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {artistId, artworkId};
}

/// Junction table relating Albums to Artworks.
/// Each album has at most one artwork (albumId is the sole primary key).
class AlbumArtworks extends Table {
  /// Album reference — also serves as primary key (one artwork per album).
  TextColumn get albumId =>
      text().references(Albums, #id, onDelete: KeyAction.cascade)();

  /// Artwork reference.
  TextColumn get artworkId =>
      text().references(Artworks, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {albumId};
}

/// Junction table relating Tracks to Artworks.
/// A track can have multiple artworks distinguished by ID3 [type] (e.g. front cover, back cover).
class TrackArtworks extends Table {
  /// Track reference.
  TextColumn get trackId =>
      text().references(Tracks, #id, onDelete: KeyAction.cascade)();

  /// Artwork reference.
  TextColumn get artworkId =>
      text().references(Artworks, #id, onDelete: KeyAction.noAction)();

  /// Picture type from ID3 APIC specification (e.g. 3 = front cover, 4 = back cover).
  /// Values match https://exiftool.org/TagNames/ID3.html#PictureType
  IntColumn get type => intEnum<PictureType>().withDefault(
    Constant(PictureType.coverFront.index),
  )();

  @override
  Set<Column<Object>> get primaryKey => {trackId, type};
}

/// Junction table relating albums to one or more artists (multi-artist support).
class AlbumArtists extends Table {
  /// Album reference.
  TextColumn get albumId =>
      text().references(Albums, #id, onDelete: KeyAction.cascade)();

  /// Artist reference.
  TextColumn get artistId =>
      text().references(Artists, #id, onDelete: KeyAction.cascade)();

  /// Display order / ranking (0 = primary album artist, 1 = second, etc.).
  IntColumn get position => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {albumId, artistId};
}

/// Junction table relating tracks to one or more artists (multi-artist support).
class TrackArtists extends Table {
  /// Track reference.
  TextColumn get trackId =>
      text().references(Tracks, #id, onDelete: KeyAction.cascade)();

  /// Artist reference.
  TextColumn get artistId =>
      text().references(Artists, #id, onDelete: KeyAction.cascade)();

  /// Whether this artist is an album artist for this track's album.
  BoolColumn get isAlbumArtist =>
      boolean().withDefault(const Constant(false))();

  /// Display order / ranking (0 = primary, 1 = second, etc.).
  IntColumn get position => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {trackId, artistId};
}

/// Junction table relating Playlists to Artworks.
class PlaylistArtworks extends Table {
  /// Playlist reference.
  TextColumn get playlistId =>
      text().references(Playlists, #id, onDelete: KeyAction.cascade)();

  /// Artwork reference.
  TextColumn get artworkId =>
      text().references(Artworks, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {playlistId, artworkId};
}

/// Playlists table.
class Playlists extends Table {
  /// Primary key.
  TextColumn get id => text()();

  /// Playlist display name.
  TextColumn get name => text()();

  /// Optional description for the playlist.
  TextColumn get description => text().nullable()();

  /// Mood identifier for generated mood playlists; null for manual playlists.
  TextColumn get mood => text().nullable()();

  /// Creation timestamp (UTC milliseconds).
  IntColumn get createdAtMs => integer()();

  /// Last update timestamp (UTC milliseconds).
  IntColumn get updatedAtMs => integer()();

  /// Saved track sorting option for this playlist.
  IntColumn get sortBy => intEnum<PlaylistSortOption>().withDefault(
    Constant(PlaylistSortOption.dateAddedAsc.index),
  )();

  /// Whether this is a reserved system playlist (e.g. Favorites).
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();

  /// Optional remote server identifier if imported from a remote server (e.g. Subsonic/Plex).
  TextColumn get remoteServerId => text().nullable()();

  /// Optional remote playlist identifier from the remote server.
  TextColumn get remotePlaylistId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Ordered playlist membership.
class PlaylistItems extends Table {
  /// Primary key.
  TextColumn get id => text()();

  /// Parent playlist id.
  TextColumn get playlistId => text().references(Playlists, #id)();

  /// Track id.
  TextColumn get trackId => text().references(Tracks, #id)();

  /// Zero-based order within the playlist.
  IntColumn get position => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Remote server configurations (credentials stored separately).
class RemoteServers extends Table {
  /// Primary key.
  TextColumn get id => text()();

  /// Display name.
  TextColumn get name => text()();

  /// Hostname or IP.
  TextColumn get host => text()();

  /// TCP port.
  IntColumn get port => integer().withDefault(const Constant(22))();

  /// SSH username.
  TextColumn get username => text()();

  /// Optional remote root path.
  TextColumn get remoteRoot => text().withDefault(const Constant('/'))();

  /// Creation timestamp (UTC milliseconds).
  IntColumn get createdAtMs => integer()();

  /// Protocol type (sftp, subsonic, plex).
  IntColumn get serverType =>
      intEnum<ServerType>().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Artist metadata (links, bio).
class ArtistMetadata extends Table {
  /// Artist name (unique key).
  TextColumn get artistName => text()();

  /// URL.
  TextColumn get linkUrl => text().nullable()();

  /// Scraping retrieved bio text.
  TextColumn get bio => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {artistName};
}

/// Persisted remote download jobs.
class DownloadJobs extends Table {
  /// Primary key.
  TextColumn get id => text()();

  /// Target server id.
  TextColumn get serverId => text().references(RemoteServers, #id)();

  /// Remote file path.
  TextColumn get remotePath => text()();

  /// Human-readable name when [remotePath] is an opaque id (Subsonic/Plex).
  TextColumn get displayName => text().nullable()();

  /// Destination local path.
  TextColumn get localPath => text()();

  /// Job status.
  IntColumn get status => intEnum<DownloadStatus>()();

  /// Progress from 0.0 to 1.0.
  RealColumn get progress => real().withDefault(const Constant(0))();

  /// Optional error message.
  TextColumn get errorMessage => text().nullable()();

  /// Retry attempt count.
  IntColumn get retryCount => integer().withDefault(const Constant(0))();

  /// Creation timestamp (UTC milliseconds).
  IntColumn get createdAtMs => integer()();

  /// Update timestamp (UTC milliseconds).
  IntColumn get updatedAtMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Singleton-style player settings row.
class PlayerSettings extends Table {
  /// Always `default` for the single settings row.
  TextColumn get id => text()();

  /// Selected visualizer style.
  IntColumn get visualizerStyle => intEnum<VisualizerStyle>().withDefault(
    Constant(VisualizerStyle.bars.index),
  )();

  /// Shuffle enabled.
  BoolColumn get shuffleEnabled =>
      boolean().withDefault(const Constant(false))();

  /// Repeat mode.
  IntColumn get repeatMode =>
      intEnum<RepeatMode>().withDefault(Constant(RepeatMode.off.index))();

  /// Theme preference.
  IntColumn get themePreference => intEnum<ThemePreference>().withDefault(
    Constant(ThemePreference.system.index),
  )();

  /// Named color scheme.
  IntColumn get themeScheme => intEnum<AppThemeScheme>().withDefault(
    Constant(AppThemeScheme.ember.index),
  )();

  /// Optional locale override (BCP-47), null = device.
  TextColumn get localeOverride => text().nullable()();

  /// Maximum concurrent downloads (1-4).
  IntColumn get maxConcurrentDownloads =>
      integer().withDefault(const Constant(2))();

  /// Resume playback.
  BoolColumn get resumePlayback =>
      boolean().withDefault(const Constant(true))();

  /// Crossfade.
  BoolColumn get crossfade => boolean().withDefault(const Constant(false))();

  /// Normalize volume.
  BoolColumn get normalizeVolume =>
      boolean().withDefault(const Constant(false))();

  /// Loudness normalization target level (quiet, normal, loud).
  IntColumn get normalizationLevel => intEnum<NormalizationLevel>().withDefault(
    Constant(NormalizationLevel.normal.index),
  )();

  /// UI Density preference.
  IntColumn get density =>
      intEnum<AppDensity>().withDefault(Constant(AppDensity.normal.index))();

  /// Browse layout mode preference.
  IntColumn get layoutMode =>
      intEnum<LayoutMode>().withDefault(Constant(LayoutMode.list.index))();

  /// Screen orientation lock preference.
  IntColumn get orientationLock => intEnum<OrientationLock>().withDefault(
    Constant(OrientationLock.system.index),
  )();

  /// Library artist grouping mode preference.
  IntColumn get libraryGrouping => intEnum<LibraryGroupingMode>().withDefault(
    Constant(LibraryGroupingMode.artist.index),
  )();

  /// Hide incompatible files in remote browser.
  BoolColumn get hideIncompatibleRemoteFiles =>
      boolean().withDefault(const Constant(false))();

  /// Whether Firebase Crashlytics collection is enabled by user.
  BoolColumn get crashlyticsEnabled =>
      boolean().withDefault(const Constant(false))();

  /// Whether the user has been prompted for Crashlytics permission.
  BoolColumn get crashlyticsPrompted =>
      boolean().withDefault(const Constant(false))();

  /// Auto-regenerate mood playlists when new tracks are imported.
  BoolColumn get autoRegenerateMoodPlaylists =>
      boolean().withDefault(const Constant(false))();

  /// Preferred quality when streaming from Subsonic / Plex.
  IntColumn get streamingQuality => intEnum<AudioQuality>().withDefault(
    Constant(AudioQuality.lossless.index),
  )();

  /// Preferred quality when downloading from Subsonic / Plex.
  IntColumn get downloadQuality => intEnum<AudioQuality>().withDefault(
    Constant(AudioQuality.lossless.index),
  )();

  /// Restrict background downloads and background update checks to Wi-Fi only.
  BoolColumn get downloadOverWifiOnly =>
      boolean().withDefault(const Constant(false))();

  /// Whether download notifications / Live Activities are enabled.
  BoolColumn get downloadNotificationsEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Style of download notifications (notifications vs Live Activities).
  IntColumn get downloadNotificationStyle =>
      intEnum<DownloadNotificationStyle>().withDefault(
        Constant(DownloadNotificationStyle.notifications.index),
      )();

  /// Check subscribed RSS feeds periodically in the background for new episodes.
  BoolColumn get rssAutoCheckEnabled =>
      boolean().withDefault(const Constant(false))();

  /// Frequency interval for background RSS feed checks.
  IntColumn get rssCheckInterval => intEnum<RssCheckInterval>().withDefault(
    Constant(RssCheckInterval.fifteenMinutes.index),
  )();

  /// Show a notification when a new RSS episode is found.
  BoolColumn get rssNotifyNewEpisodesEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Automatically download new RSS podcast episodes.
  BoolColumn get rssAutoDownloadNewEpisodesEnabled =>
      boolean().withDefault(const Constant(false))();

  /// Prefer 10-second skip/rewind controls over previous/next in lock screen
  /// and media center when playing RSS podcast episodes.
  BoolColumn get rssPreferSkipRewindControls =>
      boolean().withDefault(const Constant(true))();

  /// Delete downloaded podcast episodes from local device once completed.
  BoolColumn get deleteCompletedPodcastDownloads =>
      boolean().withDefault(const Constant(false))();

  /// Duration threshold for auto-offloading unplayed/inactive downloads.
  IntColumn get autoOffloadDuration => intEnum<AutoOffloadDuration>()
      .withDefault(Constant(AutoOffloadDuration.never.index))();

  /// Maximum local storage budget allowed for downloaded audio media.
  IntColumn get downloadStorageLimit => intEnum<DownloadStorageLimit>()
      .withDefault(Constant(DownloadStorageLimit.unlimited.index))();

  /// Whether graphic equalizer is enabled.
  BoolColumn get equalizerEnabled =>
      boolean().withDefault(const Constant(false))();

  /// Active equalizer preset name ('flat', 'rock', etc.).
  TextColumn get equalizerPreset =>
      text().withDefault(const Constant('flat'))();

  /// Serialized 10-band gains in JSON format.
  TextColumn get equalizerBands => text().withDefault(
    const Constant(
      '{"32":0.0,"64":0.0,"125":0.0,"250":0.0,"500":0.0,"1000":0.0,"2000":0.0,"4000":0.0,"8000":0.0,"16000":0.0}',
    ),
  )();

  /// Bass boost gain in dB (0.0 to 12.0).
  RealColumn get bassBoost => real().withDefault(const Constant(0.0))();

  /// Treble boost gain in dB (-12.0 to 12.0).
  RealColumn get trebleBoost => real().withDefault(const Constant(0.0))();

  /// User-saved custom equalizer presets serialized as JSON.
  TextColumn get customEqualizerPresets =>
      text().withDefault(const Constant('{}'))();

  /// Restrict playback off Wi-Fi or in Airplane mode to downloaded tracks only.
  BoolColumn get offlineOnlyWhenNoWifi =>
      boolean().withDefault(const Constant(false))();

  /// Selected duration for how long [offlineOnlyWhenNoWifi] stays enabled.
  IntColumn get offlineOnlyDuration => intEnum<OfflineOnlyDuration>()
      .withDefault(Constant(OfflineOnlyDuration.untilTurnedOff.index))();

  /// UTC epoch milliseconds when [offlineOnlyWhenNoWifi] automatically turns off.
  IntColumn get offlineOnlyExpiresAtMs => integer().nullable()();

  /// Whether Last.fm scrobbling is enabled.
  BoolColumn get lastFmEnabled =>
      boolean().withDefault(const Constant(false))();

  /// Whether ListenBrainz scrobbling is enabled.
  BoolColumn get listenBrainzEnabled =>
      boolean().withDefault(const Constant(false))();

  /// Whether to scrobble podcast episodes.
  BoolColumn get scrobblePodcasts =>
      boolean().withDefault(const Constant(false))();

  /// Restrict scrobble submissions to Wi-Fi only.
  BoolColumn get scrobbleWifiOnly =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Catalogue of known tag field names (from the mp3tag mapping table).
/// Rows with [isStandard] = true are seeded automatically on DB creation;
/// custom tag types discovered during import have [isStandard] = false.
class TagTypes extends Table {
  /// Tag field name in UPPER_SNAKE_CASE, e.g. 'TITLE', 'BPM'. Primary key.
  TextColumn get id => text()();

  /// Human-readable label shown in the tag editor, e.g. 'Title'.
  TextColumn get displayName => text()();

  /// True when the tag originates from the mp3tag standard mapping table.
  BoolColumn get isStandard => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Per-track raw tag values.  One row per (track, tag) pair.
class TrackTags extends Table {
  /// Track reference.
  TextColumn get trackId =>
      text().references(Tracks, #id, onDelete: KeyAction.cascade)();

  /// Tag type reference.
  TextColumn get tagTypeId =>
      text().references(TagTypes, #id, onDelete: KeyAction.cascade)();

  /// Raw string value of the tag for this track.
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {trackId, tagTypeId};
}

/// Genre mood weights table mapping genres to different moods using a 0.0 - 1.0 weight system.
class GenreMoodWeights extends Table {
  /// Genre name (lowercase).
  TextColumn get genreName => text()();

  /// Mood identifier.
  TextColumn get mood => text()();

  /// Weight value (0.0 to 1.0).
  RealColumn get weight => real()();

  @override
  Set<Column<Object>> get primaryKey => {genreName, mood};
}

/// Track mood scores computed via on-device audio ML analysis.
class TrackMoodScores extends Table {
  /// Track reference.
  TextColumn get trackId =>
      text().references(Tracks, #id, onDelete: KeyAction.cascade)();

  /// Mood identifier (one of [kMoods]).
  TextColumn get mood => text()();

  /// Normalized mood score (0.0 to 1.0).
  RealColumn get score => real()();

  /// Timestamp when the track was analyzed (UTC milliseconds).
  IntColumn get analyzedAtMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {trackId, mood};
}

/// Podcast RSS feeds table.
class RssFeeds extends Table {
  /// Primary key.
  TextColumn get id => text()();

  /// Feed/Channel title.
  TextColumn get title => text()();

  /// Feed XML source URL.
  TextColumn get url => text()();

  /// Optional description summary.
  TextColumn get description => text().nullable()();

  /// Cover artwork image URL.
  TextColumn get imageUrl => text().nullable()();

  /// Podcast author / publisher.
  TextColumn get author => text().nullable()();

  /// Podcast external website link.
  TextColumn get link => text().nullable()();

  /// Timestamp when feed items were last updated (UTC ms).
  IntColumn get lastFetchedAtMs => integer().nullable()();

  /// Creation timestamp (UTC ms).
  IntColumn get createdAtMs => integer()();

  /// Saved episode sort option for this feed.
  IntColumn get sortBy => intEnum<RssEpisodeSortOption>().withDefault(
    Constant(RssEpisodeSortOption.releaseDateDesc.index),
  )();

  /// HTTP ETag response header from the last fetch.
  TextColumn get etag => text().nullable()();

  /// HTTP Last-Modified response header from the last fetch.
  TextColumn get lastModified => text().nullable()();

  /// Whether notifications are enabled for this feed.
  BoolColumn get notificationsEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Whether auto-downloads are enabled for this feed.
  BoolColumn get autoDownloadEnabled =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Podcast RSS feed episodes table.
class RssEpisodes extends Table {
  /// Primary key.
  TextColumn get id => text()();

  /// Parent RSS feed ID.
  TextColumn get feedId =>
      text().references(RssFeeds, #id, onDelete: KeyAction.cascade)();

  /// Episode title.
  TextColumn get title => text()();

  /// Episode description/summary text.
  TextColumn get description => text().nullable()();

  /// Direct audio media stream URL.
  TextColumn get audioUrl => text()();

  /// Publication timestamp (UTC ms).
  IntColumn get pubDateMs => integer().nullable()();

  /// Duration in milliseconds.
  IntColumn get durationMs => integer().withDefault(const Constant(0))();

  /// Episode artwork URL.
  TextColumn get imageUrl => text().nullable()();

  /// Whether episode has been played.
  BoolColumn get isListened => boolean().withDefault(const Constant(false))();

  /// Play position in milliseconds.
  IntColumn get playPositionMs => integer().withDefault(const Constant(0))();

  /// Entry creation timestamp (UTC ms).
  IntColumn get createdAtMs => integer()();

  /// Whether episode is marked as explicit.
  BoolColumn get isExplicit => boolean().withDefault(const Constant(false))();

  /// Whether episode is newly added and unplayed.
  BoolColumn get isNew => boolean().withDefault(const Constant(true))();

  /// Whether episode is downloaded locally.
  BoolColumn get isDownloaded => boolean().withDefault(const Constant(false))();

  /// Whether episode is hidden by user.
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();

  /// Timestamp when the episode was last listened to (UTC milliseconds).
  IntColumn get lastListenedAtMs => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Pending scrobbles awaiting submission to Last.fm or ListenBrainz.
class PendingScrobbles extends Table {
  /// Unique scrobble id.
  TextColumn get id => text()();

  /// Target service: 'lastfm' or 'listenbrainz'.
  TextColumn get service => text()();

  /// Track title.
  TextColumn get trackTitle => text()();

  /// Artist name.
  TextColumn get artistName => text()();

  /// Album name (optional).
  TextColumn get albumName => text().nullable()();

  /// Duration in milliseconds.
  IntColumn get durationMs => integer()();

  /// Timestamp when playback began in milliseconds since epoch.
  IntColumn get timestampMs => integer()();

  /// Created at timestamp in milliseconds since epoch.
  IntColumn get createdAtMs => integer()();

  /// Retry attempt count.
  IntColumn get retryCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Application Drift database.
@DriftDatabase(
  tables: [
    Tracks,
    Playlists,
    PlaylistItems,
    RemoteServers,
    DownloadJobs,
    PlayerSettings,
    ArtistMetadata,
    Artists,
    Albums,
    Genres,
    TrackGenres,
    Artworks,
    ArtistArtworks,
    AlbumArtworks,
    TrackArtworks,
    AlbumArtists,
    TrackArtists,
    PlaylistArtworks,
    TagTypes,
    TrackTags,
    GenreMoodWeights,
    TrackMoodScores,
    RssFeeds,
    RssEpisodes,
    PendingScrobbles,
  ],
  queries: {
    'tracksWithDetails': '''
      SELECT
        t.id, t.path, t.title, t.artist_id, t.album_id, t.music_brainz_id,
        t.duration_ms, t.format, t.source, t.remote_path,
        t.checksum, t.created_at_ms, t.delete_at_ms, t.track_number, t.disc_number,
        t.is_explicit, t.is_new, t.play_count, t.skip_count, t.bitrate, t.sample_rate, t.is_corrupted,
        t.is_favorite,
        t.last_played_at_ms,
        COALESCE(NULLIF(t.display_artist, ''), a.name) AS artist_name,
        a.music_brainz_id AS artist_music_brainz_id,
        al.title AS album_title,
        al.music_brainz_id AS album_music_brainz_id,
        al.year AS album_year,
        COALESCE(NULLIF(al.display_artist, ''), NULLIF(alb_a.name, ''), a.name) AS album_artist_name,
        alb_a.music_brainz_id AS album_artist_music_brainz_id,
        COALESCE(aw.source_path, alaw.source_path) AS artwork_source_path,
        COALESCE(aw.small_path, alaw.small_path) AS artwork_small_path,
        COALESCE(aw.medium_path, alaw.medium_path) AS artwork_medium_path,
        COALESCE(aw.large_path, alaw.large_path) AS artwork_large_path
      FROM tracks t
      LEFT JOIN artists a ON a.id = t.artist_id
      LEFT JOIN albums al ON al.id = t.album_id
      LEFT JOIN artists alb_a ON alb_a.id = al.artist_id
      LEFT JOIN track_artworks ta ON ta.track_id = t.id AND ta.type = 3
      LEFT JOIN artworks aw ON aw.id = ta.artwork_id
      LEFT JOIN album_artworks ala ON ala.album_id = t.album_id
      LEFT JOIN artworks alaw ON alaw.id = ala.artwork_id
    ''',
  },
)
class AppDatabase extends _$AppDatabase {
  /// Creates a database backed by [executor].
  AppDatabase(super.executor);

  static void _setupDatabase(Database rawDb) {
    rawDb.execute('PRAGMA busy_timeout = 30000;');
    rawDb.execute('PRAGMA journal_mode = WAL;');
    rawDb.execute('PRAGMA synchronous = NORMAL;');
  }

  static Future<File> _resolveDatabaseFile() async {
    final docsPath = AppPathResolver.cachedDocsPath;
    final String basePath;
    if (docsPath != null && docsPath.isNotEmpty) {
      basePath = docsPath;
    } else {
      final dir = await getApplicationDocumentsDirectory();
      basePath = dir.path;
    }
    return File(p.join(basePath, 'ember_audio.sqlite'));
  }

  /// Opens the on-device SQLite database backed by a background isolate.
  factory AppDatabase.open() {
    return AppDatabase(
      LazyDatabase(() async {
        final file = await _resolveDatabaseFile();
        return NativeDatabase.createInBackground(file, setup: _setupDatabase);
      }),
    );
  }

  /// Opens the on-device SQLite database directly on the current isolate.
  ///
  /// Recommended for background workers (e.g. Workmanager) to avoid spawning nested isolates.
  factory AppDatabase.openDirect() {
    return AppDatabase(
      LazyDatabase(() async {
        final file = await _resolveDatabaseFile();
        return NativeDatabase(file, setup: _setupDatabase);
      }),
    );
  }

  @override
  int get schemaVersion => 63;

  Future<void> _createIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tracks_album_id ON tracks(album_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tracks_artist_id ON tracks(artist_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tracks_created_at_ms ON tracks(created_at_ms);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tracks_checksum ON tracks(checksum);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_track_genres_track_id ON track_genres(track_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_playlist_items_playlist_id ON playlist_items(playlist_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_playlist_items_playlist_track '
      'ON playlist_items(playlist_id, track_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_track_artworks_track_id ON track_artworks(track_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_album_artworks_album_id ON album_artworks(album_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_album_artists_album_id ON album_artists(album_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_album_artists_artist_id ON album_artists(artist_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_track_artists_track_id ON track_artists(track_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_track_artists_artist_id ON track_artists(artist_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_artist_artworks_artist_id ON artist_artworks(artist_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_playlist_artworks_playlist_id ON playlist_artworks(playlist_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_rss_episodes_feed_pubdate '
      'ON rss_episodes(feed_id, pub_date_ms DESC);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_track_mood_scores_mood '
      'ON track_mood_scores(mood, score DESC);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tracks_is_favorite ON tracks(is_favorite);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_albums_is_favorite ON albums(is_favorite);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_artists_is_favorite ON artists(is_favorite);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_playlists_remote ON playlists(remote_server_id, remote_playlist_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_albums_artist_id ON albums(artist_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_artists_name_nocase ON artists(name COLLATE NOCASE);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_artworks_source_path ON artworks(source_path);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tracks_delete_at_ms ON tracks(delete_at_ms);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_download_jobs_status_server_remote ON download_jobs(status, server_id, remote_path);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_download_jobs_status_updated ON download_jobs(status, updated_at_ms);',
    );
  }

  /// Ensures hot-path indexes exist on existing installations without bumping schema version.
  Future<void> _ensurePerformanceIndexes() async {
    try {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_albums_artist_id ON albums(artist_id);',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_artists_name_nocase ON artists(name COLLATE NOCASE);',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_artworks_source_path ON artworks(source_path);',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_tracks_delete_at_ms ON tracks(delete_at_ms);',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_download_jobs_status_server_remote ON download_jobs(status, server_id, remote_path);',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_download_jobs_status_updated ON download_jobs(status, updated_at_ms);',
      );
    } catch (_) {}
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator migrator) async {
      await migrator.createAll();
      await into(
        playerSettings,
      ).insert(PlayerSettingsCompanion.insert(id: 'default'));
      await _createIndexes();

      // Seed standard tag types from mp3tag mapping table.
      for (final seed in kStandardTagTypes) {
        await customStatement(
          'INSERT OR IGNORE INTO tag_types (id, display_name, is_standard) VALUES (?, ?, 1)',
          [seed.id, seed.displayName],
        );
      }

      // Seed genre mood weights.
      await _seedGenreMoodWeights();
      await rebuildLibraryFts();
    },
    onUpgrade: (Migrator migrator, int from, int to) async {
      if (from < 2) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.themeScheme,
        );
      }
      if (from < 3) {
        await addColumnIfDoesNotExist(migrator, tracks, tracks.deleteAtMs);
      }
      if (from < 4) {
        await addColumnIfDoesNotExist(migrator, tracks, tracks.trackNumber);
        await addColumnIfDoesNotExist(migrator, tracks, tracks.discNumber);
        await customStatement('ALTER TABLE tracks ADD COLUMN genre TEXT');
      }
      if (from < 5) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.maxConcurrentDownloads,
        );
      }
      if (from < 6) {
        await addColumnIfDoesNotExist(migrator, tracks, tracks.isExplicit);
      }
      if (from < 7) {
        await migrator.createTable(artistMetadata);
      }
      if (from < 8) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.resumePlayback,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.crossfade,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.normalizeVolume,
        );
      }
      if (from < 9) {
        await customStatement(
          'ALTER TABLE tracks ADD COLUMN small_artwork_path TEXT',
        );
        await customStatement(
          'ALTER TABLE tracks ADD COLUMN large_artwork_path TEXT',
        );
      }
      if (from < 10) {
        await addColumnIfDoesNotExist(
          migrator,
          playlists,
          playlists.description,
        );
      }
      if (from < 11) {
        await addColumnIfDoesNotExist(migrator, tracks, tracks.isNew);
        await customStatement('UPDATE tracks SET is_new = 0');
      }
      if (from < 12) {
        // Legacy physical column name; renamed to hide_incompatible_remote_files in v30.
        await customStatement(
          'ALTER TABLE player_settings ADD COLUMN hide_incompatible_sftp_files '
          'INTEGER NOT NULL DEFAULT 0 '
          'CHECK (hide_incompatible_sftp_files IN (0, 1))',
        );
      }
      if (from < 13) {
        await migrator.createTable(artists);
        await migrator.createTable(albums);
        await addColumnIfDoesNotExist(migrator, tracks, tracks.artistId);
        await addColumnIfDoesNotExist(migrator, tracks, tracks.albumId);
        await addColumnIfDoesNotExist(migrator, tracks, tracks.musicBrainzId);
      }
      if (from < 14) {
        await migrator.createTable(genres);
        await migrator.createTable(trackGenres);

        try {
          final existingTracks = await customSelect(
            'SELECT id, genre FROM tracks WHERE genre IS NOT NULL AND TRIM(genre) != ""',
          ).get();

          for (final row in existingTracks) {
            final trackId = row.read<String>('id');
            final rawGenre = row.read<String>('genre').trim();
            if (rawGenre.isEmpty) continue;

            final normalizedId = rawGenre.toLowerCase();

            await customStatement(
              'INSERT OR IGNORE INTO genres (id, name) VALUES (?, ?)',
              [normalizedId, rawGenre],
            );

            await customStatement(
              'INSERT OR IGNORE INTO track_genres (track_id, genre_id, count) VALUES (?, ?, 0)',
              [trackId, normalizedId],
            );
          }
        } catch (_) {}
      }
      if (from < 15) {
        await addColumnIfDoesNotExist(migrator, tracks, tracks.playCount);
      }
      if (from < 16) {
        await addColumnIfDoesNotExist(migrator, tracks, tracks.skipCount);
      }
      if (from < 17) {
        await _createIndexes();
      }
      if (from < 18) {
        await customStatement(
          'ALTER TABLE tracks RENAME COLUMN large_artwork_path TO medium_artwork_path',
        );
        await customStatement(
          'ALTER TABLE tracks ADD COLUMN large_artwork_path TEXT',
        );
      }
      if (from < 19) {
        await migrator.createTable(artworks);
        await migrator.createTable(artistArtworks);
        // Create with old composite PK — will be replaced in v20
        await customStatement(
          'CREATE TABLE IF NOT EXISTS album_artworks (album_id TEXT NOT NULL REFERENCES albums(id) ON DELETE CASCADE, artwork_id TEXT NOT NULL REFERENCES artworks(id) ON DELETE CASCADE, PRIMARY KEY (album_id, artwork_id))',
        );
        await customStatement(
          'CREATE TABLE IF NOT EXISTS track_artworks (track_id TEXT NOT NULL REFERENCES tracks(id) ON DELETE CASCADE, artwork_id TEXT NOT NULL REFERENCES artworks(id) ON DELETE CASCADE, PRIMARY KEY (track_id, artwork_id))',
        );
        await migrator.createTable(playlistArtworks);

        // Migrate track artwork paths
        try {
          final trackRows = await customSelect(
            'SELECT id, artwork_path, small_artwork_path, medium_artwork_path, large_artwork_path FROM tracks WHERE artwork_path IS NOT NULL AND TRIM(artwork_path) != ""',
          ).get();

          for (final row in trackRows) {
            final trackId = row.read<String>('id');
            final sourcePath = row.read<String>('artwork_path');
            final smallPath = row.readNullable<String>('small_artwork_path');
            final mediumPath = row.readNullable<String>('medium_artwork_path');
            final largePath = row.readNullable<String>('large_artwork_path');
            final artworkId = 'mig_track_$trackId';
            final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;

            await customStatement(
              'INSERT OR IGNORE INTO artworks (id, source_path, small_path, medium_path, large_path, created_at_ms) VALUES (?, ?, ?, ?, ?, ?)',
              [artworkId, sourcePath, smallPath, mediumPath, largePath, nowMs],
            );
            await customStatement(
              'INSERT OR IGNORE INTO track_artworks (track_id, artwork_id) VALUES (?, ?)',
              [trackId, artworkId],
            );
          }
        } catch (_) {}

        // Migrate album artwork paths
        try {
          final albumRows = await customSelect(
            'SELECT id, artwork_path FROM albums WHERE artwork_path IS NOT NULL AND TRIM(artwork_path) != ""',
          ).get();

          for (final row in albumRows) {
            final albumId = row.read<String>('id');
            final sourcePath = row.read<String>('artwork_path');
            final artworkId = 'mig_album_$albumId';
            final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;

            await customStatement(
              'INSERT OR IGNORE INTO artworks (id, source_path, small_path, medium_path, large_path, created_at_ms) VALUES (?, ?, NULL, NULL, NULL, ?)',
              [artworkId, sourcePath, nowMs],
            );
            await customStatement(
              'INSERT OR IGNORE INTO album_artworks (album_id, artwork_id) VALUES (?, ?)',
              [albumId, artworkId],
            );
          }
        } catch (_) {}
      }
      if (from < 20) {
        // Enforce one-artwork-per-track: deduplicate track_artworks keeping
        // the row with the most complete artwork (non-null small_path preferred)
        // then recreate the table with trackId as sole PK.
        await customStatement('''
          CREATE TABLE track_artworks_new (
            track_id TEXT NOT NULL PRIMARY KEY REFERENCES tracks(id) ON DELETE CASCADE,
            artwork_id TEXT NOT NULL REFERENCES artworks(id) ON DELETE CASCADE
          )
          ''');
        await customStatement('''
          INSERT OR IGNORE INTO track_artworks_new (track_id, artwork_id)
          SELECT ta.track_id,
                 ta.artwork_id
          FROM track_artworks ta
          JOIN artworks aw ON aw.id = ta.artwork_id
          GROUP BY ta.track_id
          HAVING aw.small_path IS NOT NULL
          UNION ALL
          SELECT ta.track_id,
                 MIN(ta.artwork_id)
          FROM track_artworks ta
          WHERE ta.track_id NOT IN (SELECT track_id FROM track_artworks_new)
          GROUP BY ta.track_id
          ''');
        await customStatement('DROP TABLE track_artworks');
        await customStatement(
          'ALTER TABLE track_artworks_new RENAME TO track_artworks',
        );

        // Enforce one-artwork-per-album: deduplicate album_artworks keeping
        // the row with the most complete artwork, then recreate with albumId as sole PK.
        await customStatement('''
          CREATE TABLE album_artworks_new (
            album_id TEXT NOT NULL PRIMARY KEY REFERENCES albums(id) ON DELETE CASCADE,
            artwork_id TEXT NOT NULL REFERENCES artworks(id) ON DELETE CASCADE
          )
          ''');
        await customStatement('''
          INSERT OR IGNORE INTO album_artworks_new (album_id, artwork_id)
          SELECT aa.album_id,
                 aa.artwork_id
          FROM album_artworks aa
          JOIN artworks aw ON aw.id = aa.artwork_id
          GROUP BY aa.album_id
          HAVING aw.small_path IS NOT NULL
          UNION ALL
          SELECT aa.album_id,
                 MIN(aa.artwork_id)
          FROM album_artworks aa
          WHERE aa.album_id NOT IN (SELECT album_id FROM album_artworks_new)
          GROUP BY aa.album_id
          ''');
        await customStatement('DROP TABLE album_artworks');
        await customStatement(
          'ALTER TABLE album_artworks_new RENAME TO album_artworks',
        );

        // Re-create indexes
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_track_artworks_track_id ON track_artworks(track_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_album_artworks_album_id ON album_artworks(album_id)',
        );
      }
      if (from < 21) {
        await migrator.createTable(tagTypes);
        await migrator.createTable(trackTags);

        // Seed standard tag types from mp3tag mapping table.
        for (final seed in kStandardTagTypes) {
          await customStatement(
            'INSERT OR IGNORE INTO tag_types (id, display_name, is_standard) VALUES (?, ?, 1)',
            [seed.id, seed.displayName],
          );
        }

        // Backfill known tags for existing tracks.
        try {
          final existingTracks = await customSelect(
            'SELECT id, title, artist_id, album_id, music_brainz_id, track_number, disc_number, is_explicit FROM tracks WHERE delete_at_ms IS NULL',
          ).get();

          // Resolve artist names via artists table.
          final artistRows = await customSelect(
            'SELECT id, name FROM artists',
          ).get();
          final artistNames = {
            for (final r in artistRows)
              r.read<String>('id'): r.read<String>('name'),
          };

          // Resolve album titles via albums table.
          final albumRows = await customSelect(
            'SELECT id, title FROM albums',
          ).get();
          final albumTitles = {
            for (final r in albumRows)
              r.read<String>('id'): r.read<String>('title'),
          };

          // Resolve genre names via track_genres + genres tables.
          final genreRows = await customSelect(
            'SELECT tg.track_id, g.name FROM track_genres tg JOIN genres g ON g.id = tg.genre_id ORDER BY tg.count DESC',
          ).get();
          final genreMap = <String, String>{};
          for (final r in genreRows) {
            genreMap.putIfAbsent(
              r.read<String>('track_id'),
              () => r.read<String>('name'),
            );
          }

          for (final row in existingTracks) {
            final trackId = row.read<String>('id');
            final title = row.readNullable<String>('title') ?? '';
            final artistId = row.readNullable<String>('artist_id');
            final albumId = row.readNullable<String>('album_id');
            final mbId = row.readNullable<String>('music_brainz_id');
            final trackNum = row.readNullable<int>('track_number');
            final discNum = row.readNullable<int>('disc_number');
            final isExplicit = row.read<int>('is_explicit');
            final artistName = artistId != null ? artistNames[artistId] : null;
            final albumTitle = albumId != null ? albumTitles[albumId] : null;
            final genre = genreMap[trackId];

            final tagValues = <String, String>{};
            if (title.isNotEmpty) tagValues['TITLE'] = title;
            if (artistName != null && artistName.isNotEmpty) {
              tagValues['ARTIST'] = artistName;
            }
            if (albumTitle != null && albumTitle.isNotEmpty) {
              tagValues['ALBUM'] = albumTitle;
            }
            if (trackNum != null) tagValues['TRACK'] = trackNum.toString();
            if (discNum != null) tagValues['DISCNUMBER'] = discNum.toString();
            if (genre != null && genre.isNotEmpty) tagValues['GENRE'] = genre;
            if (mbId != null && mbId.isNotEmpty) {
              tagValues['MUSICBRAINZ_TRACKID'] = mbId;
            }
            if (isExplicit == 1) tagValues['COMPILATION'] = '1';

            for (final entry in tagValues.entries) {
              await customStatement(
                'INSERT OR IGNORE INTO track_tags (track_id, tag_type_id, value) VALUES (?, ?, ?)',
                [trackId, entry.key, entry.value],
              );
            }
          }
        } catch (error, stack) {
          CrashlyticsService.recordNonFatal(
            error,
            stack,
            reason: 'Migration to version 21 tag backfill failed',
          );
        }

        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_track_tags_track_id ON track_tags(track_id)',
        );
      }
      if (from < 22) {
        // Legacy physical table name; renamed to remote_servers in v30.
        await customStatement(
          'ALTER TABLE sftp_servers ADD COLUMN server_type '
          'INTEGER NOT NULL DEFAULT 0',
        );
      }
      if (from < 23) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.density as GeneratedColumn<Object>,
        );
      }
      if (from < 24) {
        await customStatement('ALTER TABLE tracks ADD COLUMN bitrate INTEGER;');
        await customStatement(
          'ALTER TABLE tracks ADD COLUMN sample_rate INTEGER;',
        );
      }
      if (from < 25) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.crashlyticsEnabled as GeneratedColumn<Object>,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.crashlyticsPrompted as GeneratedColumn<Object>,
        );
      }
      if (from < 26) {
        await addColumnIfDoesNotExist(migrator, tracks, tracks.isCorrupted);
      }
      if (from < 27) {
        await migrator.createTable(genreMoodWeights);
        await _seedGenreMoodWeights();
      }
      if (from < 28) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.layoutMode as GeneratedColumn<Object>,
        );
      }
      if (from < 29) {
        await addColumnIfDoesNotExist(migrator, playlists, playlists.mood);
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.autoRegenerateMoodPlaylists as GeneratedColumn<Object>,
        );
      }
      if (from < 30) {
        final legacyServers = await customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'sftp_servers'",
        ).get();
        if (legacyServers.isNotEmpty) {
          await customStatement(
            'ALTER TABLE sftp_servers RENAME TO remote_servers',
          );
        }

        final settingsColumns = await customSelect(
          "PRAGMA table_info('player_settings')",
        ).get();
        final hasLegacyHideColumn = settingsColumns.any(
          (row) => row.read<String>('name') == 'hide_incompatible_sftp_files',
        );
        if (hasLegacyHideColumn) {
          await customStatement(
            'ALTER TABLE player_settings RENAME COLUMN '
            'hide_incompatible_sftp_files TO hide_incompatible_remote_files',
          );
        }

        // TrackSource.sftp (1) → TrackSource.remote (2)
        await customStatement('UPDATE tracks SET source = 2 WHERE source = 1');
      }
      if (from < 31) {
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_tracks_checksum ON tracks(checksum);',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_playlist_items_playlist_track '
          'ON playlist_items(playlist_id, track_id);',
        );
        await rebuildLibraryFts();
      }
      if (from < 32) {
        await customStatement('ALTER TABLE tracks DROP COLUMN has_video_track');
      }
      if (from < 33) {
        await addColumnIfDoesNotExist(
          migrator,
          downloadJobs,
          downloadJobs.displayName,
        );
      }
      if (from < 34) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.streamingQuality,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.downloadQuality,
        );
      }
      if (from < 35) {
        await addColumnIfDoesNotExist(migrator, playlists, playlists.sortBy);
      }
      if (from < 36) {
        await migrator.createTable(rssFeeds);
        await migrator.createTable(rssEpisodes);
      }
      if (from < 37) {
        await addColumnIfDoesNotExist(
          migrator,
          rssEpisodes,
          rssEpisodes.isExplicit,
        );
      }
      if (from < 38) {
        await addColumnIfDoesNotExist(migrator, rssEpisodes, rssEpisodes.isNew);
      }
      if (from < 39) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.rssAutoCheckEnabled as GeneratedColumn<Object>,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.rssNotifyNewEpisodesEnabled as GeneratedColumn<Object>,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.rssAutoDownloadNewEpisodesEnabled
              as GeneratedColumn<Object>,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.deleteCompletedPodcastDownloads
              as GeneratedColumn<Object>,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.autoOffloadDuration as GeneratedColumn<Object>,
        );
        await addColumnIfDoesNotExist(migrator, tracks, tracks.lastPlayedAtMs);
        await addColumnIfDoesNotExist(
          migrator,
          rssEpisodes,
          rssEpisodes.isDownloaded,
        );
        await addColumnIfDoesNotExist(
          migrator,
          rssEpisodes,
          rssEpisodes.isHidden,
        );
        await addColumnIfDoesNotExist(
          migrator,
          rssEpisodes,
          rssEpisodes.lastListenedAtMs,
        );
        await addColumnIfDoesNotExist(migrator, rssFeeds, rssFeeds.sortBy);

        final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
        await customStatement(
          'UPDATE tracks SET last_played_at_ms = ? WHERE last_played_at_ms IS NULL',
          [nowMs],
        );
        await customStatement(
          'UPDATE rss_episodes SET last_listened_at_ms = ? WHERE last_listened_at_ms IS NULL',
          [nowMs],
        );
      }
      if (from < 40) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.rssCheckInterval as GeneratedColumn<Object>,
        );
      }
      if (from < 41) {
        await addColumnIfDoesNotExist(
          migrator,
          artistArtworks,
          artistArtworks.primary as GeneratedColumn<Object>,
        );
      }
      if (from < 42) {
        await addColumnIfDoesNotExist(migrator, rssFeeds, rssFeeds.etag);
        await addColumnIfDoesNotExist(
          migrator,
          rssFeeds,
          rssFeeds.lastModified,
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_rss_episodes_feed_pubdate '
          'ON rss_episodes(feed_id, pub_date_ms DESC);',
        );
      }
      if (from < 43) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.downloadOverWifiOnly as GeneratedColumn<Object>,
        );
      }
      if (from < 44) {
        await addColumnIfDoesNotExist(
          migrator,
          rssFeeds,
          rssFeeds.notificationsEnabled as GeneratedColumn<Object>,
        );
      }
      if (from < 45) {
        await migrator.createTable(trackMoodScores);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_track_mood_scores_mood '
          'ON track_mood_scores(mood, score DESC);',
        );
      }
      if (from < 46) {
        await addColumnIfDoesNotExist(migrator, tracks, tracks.displayArtist);
        await addColumnIfDoesNotExist(migrator, albums, albums.displayArtist);
        await migrator.createTable(albumArtists);
        await migrator.createTable(trackArtists);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_album_artists_album_id ON album_artists(album_id);',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_album_artists_artist_id ON album_artists(artist_id);',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_track_artists_track_id ON track_artists(track_id);',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_track_artists_artist_id ON track_artists(artist_id);',
        );

        // Backfill junction tables for existing albums and tracks
        await customStatement(
          'INSERT OR IGNORE INTO album_artists (album_id, artist_id, position) '
          'SELECT id, artist_id, 0 FROM albums WHERE artist_id IS NOT NULL',
        );
        await customStatement(
          'INSERT OR IGNORE INTO track_artists (track_id, artist_id, is_album_artist, position) '
          'SELECT id, artist_id, 0, 0 FROM tracks WHERE artist_id IS NOT NULL',
        );
      }
      if (from < 47) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.normalizationLevel as GeneratedColumn<Object>,
        );
      }
      if (from < 48) {
        await addColumnIfDoesNotExist(
          migrator,
          rssFeeds,
          rssFeeds.autoDownloadEnabled,
        );
      }
      if (from < 49) {
        // Recreate track_artworks with `type` column and composite PK (track_id, type)
        await customStatement('''
          CREATE TABLE track_artworks_new (
            track_id TEXT NOT NULL REFERENCES tracks(id) ON DELETE CASCADE,
            artwork_id TEXT NOT NULL REFERENCES artworks(id) ON DELETE NO ACTION,
            type INTEGER NOT NULL DEFAULT 3,
            PRIMARY KEY (track_id, type)
          )
        ''');
        await customStatement('''
          INSERT OR IGNORE INTO track_artworks_new (track_id, artwork_id, type)
          SELECT track_id, artwork_id, 3 FROM track_artworks
        ''');
        await customStatement('DROP TABLE track_artworks');
        await customStatement(
          'ALTER TABLE track_artworks_new RENAME TO track_artworks',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_track_artworks_track_id ON track_artworks(track_id);',
        );
      }
      if (from < 50) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.equalizerEnabled as GeneratedColumn<Object>,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.equalizerPreset as GeneratedColumn<Object>,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.equalizerBands as GeneratedColumn<Object>,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.bassBoost as GeneratedColumn<Object>,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.trebleBoost as GeneratedColumn<Object>,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.customEqualizerPresets as GeneratedColumn<Object>,
        );
      }
      if (from < 51) {
        await addColumnIfDoesNotExist(migrator, tracks, tracks.isFavorite);
        await addColumnIfDoesNotExist(migrator, albums, albums.isFavorite);
        await addColumnIfDoesNotExist(migrator, artists, artists.isFavorite);
        await addColumnIfDoesNotExist(migrator, playlists, playlists.isSystem);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_tracks_is_favorite ON tracks(is_favorite);',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_albums_is_favorite ON albums(is_favorite);',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_artists_is_favorite ON artists(is_favorite);',
        );
      }
      if (from < 52) {
        // Clean up cross-album contaminated track_artworks for coverBack (type = 4)
        await customStatement('''
          DELETE FROM track_artworks
          WHERE type = 4
            AND artwork_id LIKE 'art_4_%'
            AND track_id != SUBSTR(artwork_id, 7)
            AND (
              (SELECT album_id FROM tracks WHERE id = track_artworks.track_id) IS NULL
              OR (SELECT album_id FROM tracks WHERE id = SUBSTR(track_artworks.artwork_id, 7)) IS NULL
              OR (SELECT album_id FROM tracks WHERE id = track_artworks.track_id) !=
                 (SELECT album_id FROM tracks WHERE id = SUBSTR(track_artworks.artwork_id, 7))
            )
        ''');
      }
      if (from < 53) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.offlineOnlyWhenNoWifi as GeneratedColumn<Object>,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.lastFmEnabled as GeneratedColumn<Object>,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.listenBrainzEnabled as GeneratedColumn<Object>,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.scrobblePodcasts as GeneratedColumn<Object>,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.scrobbleWifiOnly as GeneratedColumn<Object>,
        );
        await migrator.createTable(pendingScrobbles);
      }
      if (from < 54) {
        // Clean up tracks where front artwork (type = 3) was incorrectly linked to a back cover image
        await customStatement('''
          DELETE FROM track_artworks
          WHERE type = 3
            AND artwork_id IN (
              SELECT id FROM artworks
              WHERE source_path LIKE '%_back%'
                 OR id LIKE 'art_4_%'
            );
        ''');

        // Clean up remote track back artworks probed with earlier single-block prober
        // so that resolveRemoteBackArtwork cleanly re-probes both front and back covers
        await customStatement('''
          DELETE FROM track_artworks
          WHERE type = 4
            AND artwork_id LIKE 'art_4_%'
            AND track_id IN (
              SELECT id FROM tracks WHERE path LIKE 'remote://%'
            );
        ''');
      }
      if (from < 55) {
        await migrator.addColumn(
          playerSettings,
          playerSettings.downloadNotificationsEnabled
              as GeneratedColumn<Object>,
        );
        await migrator.addColumn(
          playerSettings,
          playerSettings.downloadNotificationStyle as GeneratedColumn<Object>,
        );
      }
      if (from < 56) {
        await addColumnIfDoesNotExist(
          migrator,
          playlists,
          playlists.remoteServerId,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playlists,
          playlists.remotePlaylistId,
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_playlists_remote ON playlists(remote_server_id, remote_playlist_id);',
        );
      }
      if (from < 57) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.libraryGrouping,
        );
      }
      if (from < 58) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.offlineOnlyDuration as GeneratedColumn<Object>,
        );
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.offlineOnlyExpiresAtMs as GeneratedColumn<Object>,
        );
      }
      if (from < 59) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.orientationLock as GeneratedColumn<Object>,
        );
      }
      if (from < 60) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.downloadStorageLimit as GeneratedColumn<Object>,
        );
      }
      if (from < 61) {
        await deduplicateDownloadedRemoteTracks();
      }
      if (from < 62) {
        await addColumnIfDoesNotExist(
          migrator,
          playerSettings,
          playerSettings.rssPreferSkipRewindControls as GeneratedColumn<Object>,
        );
      }
      if (from < 63) {
        await addColumnIfDoesNotExist(migrator, albums, albums.year);
        await migrateAlbumsByYearAndMusicBrainzId();
        await rebuildLibraryFts();
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await _ensurePerformanceIndexes();
      await healStaleArtistArtworks();
      await healSplitAlbumArtworks();
      if (details.wasCreated || details.hadUpgrade) {
        try {
          await customStatement(
            'UPDATE tracks SET is_explicit = 1 '
            'WHERE is_explicit = 0 AND ('
            "  LOWER(title) LIKE '%(explicit)%' OR "
            "  LOWER(title) LIKE '%[explicit]%' OR "
            "  LOWER(title) LIKE '% - explicit%' OR "
            "  LOWER(title) LIKE '%【explicit】%' OR "
            "  LOWER(title) LIKE '%（explicit）%'"
            ')',
          );
        } catch (error, stack) {
          CrashlyticsService.recordNonFatal(
            error,
            stack,
            reason: 'beforeOpen explicit track backfill failed',
          );
        }
      }
    },
  );

  /// Retrieves the artwork for a track by [PictureType] (default: [PictureType.coverFront]).
  Future<Artwork?> getTrackArtwork(
    String trackId, {
    PictureType type = PictureType.coverFront,
  }) async {
    final query =
        select(trackArtworks).join([
          innerJoin(artworks, artworks.id.equalsExp(trackArtworks.artworkId)),
        ])..where(
          trackArtworks.trackId.equals(trackId) &
              trackArtworks.type.equalsValue(type),
        );
    final row = await query.getSingleOrNull();
    return row?.readTable(artworks);
  }

  /// Retrieves all artworks associated with a track mapped by [PictureType].
  Future<Map<PictureType, Artwork>> getTrackArtworks(String trackId) async {
    final query = select(trackArtworks).join([
      innerJoin(artworks, artworks.id.equalsExp(trackArtworks.artworkId)),
    ])..where(trackArtworks.trackId.equals(trackId));
    final rows = await query.get();
    final result = <PictureType, Artwork>{};
    for (final row in rows) {
      final ta = row.readTable(trackArtworks);
      final art = row.readTable(artworks);
      result[ta.type] = art;
    }
    return result;
  }

  /// Sets [artworkId] as the primary artwork for [artistId], clearing primary status on any other artworks for this artist.
  Future<void> setPrimaryArtistArtwork(
    String artistId,
    String artworkId,
  ) async {
    await transaction(() async {
      await (update(artistArtworks)..where((t) => t.artistId.equals(artistId)))
          .write(const ArtistArtworksCompanion(primary: Value(false)));
      await (update(artistArtworks)..where(
            (t) => t.artistId.equals(artistId) & t.artworkId.equals(artworkId),
          ))
          .write(const ArtistArtworksCompanion(primary: Value(true)));
    });
  }

  /// Heals artist_artworks records where an older artwork (such as an initial track/album cover)
  /// is marked as primary instead of a newer dedicated artist picture.
  Future<void> healStaleArtistArtworks() async {
    try {
      await customStatement('''
        UPDATE artist_artworks
        SET "primary" = CASE 
          WHEN artwork_id = (
            SELECT aa2.artwork_id 
            FROM artist_artworks aa2 
            JOIN artworks aw ON aw.id = aa2.artwork_id 
            LEFT JOIN album_artworks ala ON ala.artwork_id = aw.id
            LEFT JOIN track_artworks ta ON ta.artwork_id = aw.id
            WHERE aa2.artist_id = artist_artworks.artist_id 
            ORDER BY 
              (CASE WHEN ala.album_id IS NULL AND ta.track_id IS NULL THEN 0 ELSE 1 END) ASC,
              aw.created_at_ms DESC 
            LIMIT 1
          ) THEN 1 
          ELSE 0 
        END
        WHERE artist_id IN (
          SELECT artist_id 
          FROM artist_artworks 
          GROUP BY artist_id 
          HAVING COUNT(*) > 1
        );
      ''');
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'healStaleArtistArtworks failed',
      );
    }
  }

  /// Heals albums whose front-cover `track_artworks` were split between a single
  /// probed embedded front cover (`art_3_%`) and a single pre-probe cover (such
  /// as a server-fetched cover), restoring uniform album artwork so album headers
  /// render the album cover consistently.
  ///
  /// **Purpose**: Unifies `track_artworks` (coverFront) and `album_artworks` for
  /// albums affected by earlier single-track remote probing without altering
  /// albums whose tracks genuinely have distinct per-track covers.
  ///
  /// **Inputs**: None.
  ///
  /// **Outputs**: Completes when qualifying albums have been updated.
  ///
  /// **Side effects**: Updates `track_artworks` and `album_artworks` rows in SQLite.
  Future<void> healSplitAlbumArtworks() async {
    try {
      final splitAlbums = await customSelect('''
        SELECT
          t.album_id AS album_id,
          MAX(CASE WHEN ta.artwork_id LIKE 'art_3_%' THEN ta.artwork_id END) AS target_artwork_id
        FROM tracks t
        JOIN track_artworks ta ON ta.track_id = t.id AND ta.type = 3
        JOIN artworks aw ON aw.id = ta.artwork_id
        WHERE t.delete_at_ms IS NULL
          AND t.album_id IS NOT NULL
          AND t.album_id IN (
            SELECT DISTINCT t2.album_id
            FROM track_artworks ta2
            JOIN tracks t2 ON t2.id = ta2.track_id
            WHERE ta2.type = 3
              AND ta2.artwork_id LIKE 'art_3_%'
              AND t2.delete_at_ms IS NULL
              AND t2.album_id IS NOT NULL
          )
        GROUP BY t.album_id
        HAVING COUNT(DISTINCT CASE WHEN ta.artwork_id LIKE 'art_3_%' AND aw.source_path NOT LIKE '%_back%' THEN aw.source_path END) = 1
           AND COUNT(DISTINCT CASE WHEN ta.artwork_id NOT LIKE 'art_3_%' THEN aw.source_path END) = 1
           AND COUNT(DISTINCT CASE WHEN ta.artwork_id LIKE 'art_3_%' THEN aw.source_path END) = 1
      ''').get();

      if (splitAlbums.isEmpty) return;

      await transaction(() async {
        for (final row in splitAlbums) {
          final albumId = row.read<String>('album_id');
          final targetArtworkId = row.readNullable<String>('target_artwork_id');
          if (targetArtworkId == null || targetArtworkId.isEmpty) continue;

          await customStatement(
            '''
            UPDATE track_artworks
            SET artwork_id = ?
            WHERE type = 3
              AND artwork_id != ?
              AND track_id IN (
                SELECT id FROM tracks
                WHERE album_id = ? AND delete_at_ms IS NULL
              )
            ''',
            [targetArtworkId, targetArtworkId, albumId],
          );

          await into(albumArtworks).insertOnConflictUpdate(
            AlbumArtworksCompanion.insert(
              albumId: albumId,
              artworkId: targetArtworkId,
            ),
          );
        }
      });
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'healSplitAlbumArtworks failed',
      );
    }
  }

  /// Returns a suffix-independent canonical key for Subsonic (`id:<id>`) and
  /// Plex (`item:<id>`) remote paths, or the trimmed path as-is for other protocols.
  ///
  /// **Purpose**: Matches remote tracks with their locally downloaded counterparts
  /// even when lossy transcoding or server re-indexing changes the file extension.
  ///
  /// **Inputs**:
  /// - [remotePath]: Raw `remote_path` stored on a track or download job.
  ///
  /// **Outputs**: Canonical matching key string.
  static String canonicalRemotePathKey(String remotePath) {
    final trimmed = remotePath.trim();
    if (trimmed.startsWith('id:') || trimmed.startsWith('item:')) {
      final dotIdx = trimmed.lastIndexOf('.');
      if (dotIdx > trimmed.indexOf(':')) {
        return trimmed.substring(0, dotIdx);
      }
    }
    return trimmed;
  }

  /// Merges a duplicate remote track row into its corresponding local downloaded
  /// track row and removes the duplicate remote row.
  ///
  /// **Purpose**: Preserves playlist membership, play/skip counts, favorites,
  /// explicit status, genres, tags, artworks, and mood scores when eliminating
  /// a duplicate remote streaming placeholder for an already-downloaded track.
  ///
  /// **Inputs**:
  /// - [localTrackId]: ID of the surviving locally downloaded track row.
  /// - [remoteTrackId]: ID of the duplicate remote track row to remove.
  ///
  /// **Outputs**: `true` if a duplicate remote row was merged and deleted; `false` otherwise.
  ///
  /// **Side effects**: Updates `tracks`, `playlist_items`, `track_genres`,
  /// `track_tags`, `track_artworks`, `track_mood_scores`, and `library_fts`.
  Future<bool> mergeDuplicateRemoteTrackIntoLocal({
    required String localTrackId,
    required String remoteTrackId,
  }) async {
    if (localTrackId == remoteTrackId) return false;
    final merged = await transaction(() async {
      return _mergeDuplicateRemoteTrackIntoLocalInTx(
        localTrackId: localTrackId,
        remoteTrackId: remoteTrackId,
      );
    });
    if (merged) {
      try {
        await removeFtsEntity('track', remoteTrackId);
      } catch (_) {}
    }
    return merged;
  }

  Future<bool> _mergeDuplicateRemoteTrackIntoLocalInTx({
    required String localTrackId,
    required String remoteTrackId,
  }) async {
    if (localTrackId == remoteTrackId) return false;

    final localRow = await (select(
      tracks,
    )..where((t) => t.id.equals(localTrackId))).getSingleOrNull();
    final remoteRow = await (select(
      tracks,
    )..where((t) => t.id.equals(remoteTrackId))).getSingleOrNull();

    if (localRow == null || remoteRow == null) return false;

    final mergedPlayCount = math.max(localRow.playCount, remoteRow.playCount);
    final mergedSkipCount = math.max(localRow.skipCount, remoteRow.skipCount);
    final mergedFavorite = localRow.isFavorite || remoteRow.isFavorite;
    final mergedExplicit = localRow.isExplicit || remoteRow.isExplicit;
    final int? mergedLastPlayed;
    if (localRow.lastPlayedAtMs != null && remoteRow.lastPlayedAtMs != null) {
      mergedLastPlayed = math.max(
        localRow.lastPlayedAtMs!,
        remoteRow.lastPlayedAtMs!,
      );
    } else {
      mergedLastPlayed = localRow.lastPlayedAtMs ?? remoteRow.lastPlayedAtMs;
    }

    final resolvedRemotePath =
        (localRow.remotePath != null && localRow.remotePath!.trim().isNotEmpty)
        ? localRow.remotePath
        : remoteRow.remotePath;

    await (update(tracks)..where((t) => t.id.equals(localTrackId))).write(
      TracksCompanion(
        playCount: Value(mergedPlayCount),
        skipCount: Value(mergedSkipCount),
        isFavorite: Value(mergedFavorite),
        isExplicit: Value(mergedExplicit),
        lastPlayedAtMs: Value(mergedLastPlayed),
        remotePath: resolvedRemotePath != localRow.remotePath
            ? Value(resolvedRemotePath)
            : const Value.absent(),
      ),
    );

    // Avoid duplicate playlist entries when both rows are in the same playlist.
    await customStatement(
      '''
      DELETE FROM playlist_items
      WHERE track_id = ?
        AND playlist_id IN (
          SELECT playlist_id FROM playlist_items WHERE track_id = ?
        )
      ''',
      [remoteTrackId, localTrackId],
    );
    await customStatement(
      'UPDATE playlist_items SET track_id = ? WHERE track_id = ?',
      [localTrackId, remoteTrackId],
    );

    // Preserve any missing metadata associations from the remote row.
    await customStatement(
      '''
      INSERT OR IGNORE INTO track_genres (track_id, genre_id, count)
      SELECT ?, genre_id, count FROM track_genres WHERE track_id = ?
      ''',
      [localTrackId, remoteTrackId],
    );
    await customStatement(
      '''
      INSERT OR IGNORE INTO track_tags (track_id, tag_type_id, value)
      SELECT ?, tag_type_id, value FROM track_tags WHERE track_id = ?
      ''',
      [localTrackId, remoteTrackId],
    );
    await customStatement(
      '''
      INSERT OR IGNORE INTO track_artworks (track_id, artwork_id, type)
      SELECT ?, artwork_id, type FROM track_artworks WHERE track_id = ?
      ''',
      [localTrackId, remoteTrackId],
    );
    await customStatement(
      '''
      INSERT OR IGNORE INTO track_mood_scores (track_id, mood, score, analyzed_at_ms)
      SELECT ?, mood, score, analyzed_at_ms FROM track_mood_scores WHERE track_id = ?
      ''',
      [localTrackId, remoteTrackId],
    );

    await (delete(tracks)..where((t) => t.id.equals(remoteTrackId))).go();
    return true;
  }

  /// Removes duplicate remote streaming track rows that already have an active
  /// locally downloaded track row with the same `remote_path`.
  ///
  /// **Purpose**: Cleans up duplicate `(local, remote)` track pairs created by
  /// earlier remote server re-syncs that ignored already-downloaded tracks,
  /// preserving playlist links and play/favorite stats on the local row.
  ///
  /// **Inputs**: None.
  ///
  /// **Outputs**: Number of duplicate remote track rows merged and removed.
  ///
  /// **Side effects**: Merges metadata into surviving local rows, deletes duplicate
  /// remote rows from `tracks`, and cleans their entries from `library_fts`.
  Future<int> deduplicateDownloadedRemoteTracks() async {
    try {
      final localRows =
          await (select(tracks)
                ..where(
                  (t) =>
                      t.deleteAtMs.isNull() &
                      t.source.equalsValue(TrackSource.local) &
                      t.remotePath.isNotNull() &
                      t.path.like('remote://%').not() &
                      t.path.like('http://%').not() &
                      t.path.like('https://%').not(),
                )
                ..orderBy([(t) => OrderingTerm.asc(t.createdAtMs)]))
              .get();

      if (localRows.isEmpty) return 0;

      final localByExactPath = <String, Track>{};
      final localByCanonicalKey = <String, Track>{};
      for (final row in localRows) {
        final rPath = row.remotePath?.trim();
        if (rPath == null || rPath.isEmpty) continue;
        localByExactPath.putIfAbsent(rPath, () => row);
        final canonical = canonicalRemotePathKey(rPath);
        if (canonical.isNotEmpty) {
          localByCanonicalKey.putIfAbsent(canonical, () => row);
        }
      }

      if (localByExactPath.isEmpty) return 0;

      final remoteRows =
          await (select(tracks)..where(
                (t) =>
                    t.source.equalsValue(TrackSource.remote) |
                    t.source.equalsValue(TrackSource.sftp) |
                    t.path.like('remote://%'),
              ))
              .get();

      if (remoteRows.isEmpty) return 0;

      // Count configured servers per protocol so multi-server setups apply an
      // extra title-match guard against cross-server path/ID collisions.
      final servers = await select(remoteServers).get();
      final subsonicCount = servers
          .where((s) => s.serverType == ServerType.subsonic)
          .length;
      final plexCount = servers
          .where((s) => s.serverType == ServerType.plex)
          .length;
      final sftpCount = servers
          .where((s) => s.serverType == ServerType.sftp)
          .length;

      final pairsToMerge = <({String localId, String remoteId})>[];
      final remotePrefixPattern = RegExp(r'^remote://[^/]+/');

      for (final remote in remoteRows) {
        String? rPath = remote.remotePath?.trim();
        if ((rPath == null || rPath.isEmpty) &&
            remote.path.startsWith('remote://')) {
          rPath = remote.path.replaceFirst(remotePrefixPattern, '').trim();
        }
        if (rPath == null || rPath.isEmpty) continue;

        final canonical = canonicalRemotePathKey(rPath);
        final matchedLocal =
            localByExactPath[rPath] ?? localByCanonicalKey[canonical];
        if (matchedLocal == null || matchedLocal.id == remote.id) continue;

        final bool hasMultipleSameTypeServers;
        if (rPath.startsWith('id:')) {
          hasMultipleSameTypeServers = subsonicCount > 1;
        } else if (rPath.startsWith('item:')) {
          hasMultipleSameTypeServers = plexCount > 1;
        } else {
          hasMultipleSameTypeServers = sftpCount > 1;
        }

        if (hasMultipleSameTypeServers &&
            matchedLocal.title.trim().toLowerCase() !=
                remote.title.trim().toLowerCase()) {
          continue;
        }

        pairsToMerge.add((localId: matchedLocal.id, remoteId: remote.id));
      }

      if (pairsToMerge.isEmpty) return 0;

      final deletedRemoteIds = <String>[];
      await transaction(() async {
        for (final pair in pairsToMerge) {
          final merged = await _mergeDuplicateRemoteTrackIntoLocalInTx(
            localTrackId: pair.localId,
            remoteTrackId: pair.remoteId,
          );
          if (merged) {
            deletedRemoteIds.add(pair.remoteId);
          }
        }
      });

      if (deletedRemoteIds.isNotEmpty) {
        try {
          await removeTracksFts(deletedRemoteIds);
        } catch (_) {}
      }

      return deletedRemoteIds.length;
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'deduplicateDownloadedRemoteTracks failed',
      );
      return 0;
    }
  }

  /// Parses a 4-digit release year (1600–2999) from a raw tag string.
  static int? parseFourDigitYear(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final match = RegExp(r'\b(1[6-9]\d{2}|2\d{3})\b').firstMatch(trimmed);
    if (match == null) return null;
    return int.tryParse(match.group(1)!);
  }

  /// Splits existing albums whose tracks span multiple release years or
  /// conflicting MusicBrainz Release IDs into distinct `albums` rows, backfills
  /// `albums.year` and `albums.music_brainz_id`, and merges exact legacy
  /// duplicate album rows.
  ///
  /// **Purpose**: Ensures different editions/reissues sharing an album title
  /// (such as 2005 and 2019 editions of the same album, or same-year releases
  /// with distinct MusicBrainz Release IDs) are stored as independent albums
  /// while keeping partially-tagged albums (where only downloaded tracks carry
  /// a MusicBrainz Release ID) unified.
  ///
  /// **Inputs**: None.
  ///
  /// **Outputs**: Completes when all album rows have been normalized.
  ///
  /// **Side effects**: Updates/inserts/deletes rows in `albums`, `album_artists`,
  /// `album_artworks`, and `tracks.album_id`.
  Future<void> migrateAlbumsByYearAndMusicBrainzId() async {
    const uuid = Uuid();
    const yearTagPriority = <String, int>{
      'YEAR': 0,
      'DATE': 1,
      'TYER': 2,
      'RELEASEDATE': 3,
      'RELEASE_DATE': 4,
      'ORIGINALYEAR': 5,
      'ORIGINALDATE': 6,
    };
    const mbidTagPriority = <String, int>{
      'MUSICBRAINZ_ALBUMID': 0,
      'MUSICBRAINZ_ALBUM_ID': 1,
      'MUSICBRAINZ ALBUM ID': 2,
      'MUSICBRAINZ_RELEASEID': 3,
      'MUSICBRAINZ RELEASE ID': 4,
    };

    await transaction(() async {
      final albumRows = await customSelect(
        'SELECT id, title, artist_id, display_artist, music_brainz_id, year, is_favorite '
        'FROM albums',
      ).get();
      if (albumRows.isEmpty) return;

      final trackRows = await customSelect(
        'SELECT id, album_id FROM tracks WHERE album_id IS NOT NULL',
      ).get();

      final tracksByAlbum = <String, List<String>>{};
      for (final row in trackRows) {
        final albumId = row.readNullable<String>('album_id');
        if (albumId == null || albumId.isEmpty) continue;
        (tracksByAlbum[albumId] ??= []).add(row.read<String>('id'));
      }

      final tagRows = await customSelect('''
        SELECT track_id, UPPER(tag_type_id) AS tag_key, value
        FROM track_tags
        WHERE UPPER(tag_type_id) IN (
          'YEAR', 'DATE', 'TYER', 'RELEASEDATE', 'RELEASE_DATE',
          'ORIGINALYEAR', 'ORIGINALDATE',
          'MUSICBRAINZ_ALBUMID', 'MUSICBRAINZ_ALBUM_ID', 'MUSICBRAINZ ALBUM ID',
          'MUSICBRAINZ_RELEASEID', 'MUSICBRAINZ RELEASE ID'
        )
      ''').get();

      final trackYear = <String, int>{};
      final trackYearPrio = <String, int>{};
      final trackMbid = <String, String>{};
      final trackMbidPrio = <String, int>{};

      for (final row in tagRows) {
        final trackId = row.read<String>('track_id');
        final key = row.read<String>('tag_key');
        final val = row.read<String>('value').trim();
        if (val.isEmpty) continue;

        final yPrio = yearTagPriority[key];
        if (yPrio != null) {
          final parsed = parseFourDigitYear(val);
          if (parsed != null) {
            final prevPrio = trackYearPrio[trackId];
            if (prevPrio == null || yPrio < prevPrio) {
              trackYear[trackId] = parsed;
              trackYearPrio[trackId] = yPrio;
            }
          }
          continue;
        }

        final mPrio = mbidTagPriority[key];
        if (mPrio != null) {
          final prevPrio = trackMbidPrio[trackId];
          if (prevPrio == null || mPrio < prevPrio) {
            trackMbid[trackId] = val;
            trackMbidPrio[trackId] = mPrio;
          }
        }
      }

      final frontArtworkRows = await customSelect(
        'SELECT track_id, artwork_id FROM track_artworks WHERE type = 3',
      ).get();
      final frontArtworkByTrack = <String, String>{
        for (final row in frontArtworkRows)
          row.read<String>('track_id'): row.read<String>('artwork_id'),
      };

      String? pickArtworkForTracks(List<String> trackIds) {
        final counts = <String, int>{};
        String? bestId;
        var bestCount = 0;
        for (final tId in trackIds) {
          final artId = frontArtworkByTrack[tId];
          if (artId == null || artId.isEmpty) continue;
          final next = (counts[artId] ?? 0) + 1;
          counts[artId] = next;
          if (next > bestCount) {
            bestCount = next;
            bestId = artId;
          }
        }
        return bestId;
      }

      // Pass 1: Backfill album year/MBID and split multi-year or conflicting-MBID albums.
      for (final albumRow in albumRows) {
        final albumId = albumRow.read<String>('id');
        final albumTracks = tracksByAlbum[albumId];
        if (albumTracks == null || albumTracks.isEmpty) continue;

        final title = albumRow.read<String>('title');
        final artistId = albumRow.readNullable<String>('artist_id');
        final displayArtist = albumRow.readNullable<String>('display_artist');
        final existingMbidRaw = albumRow.readNullable<String>(
          'music_brainz_id',
        );
        final existingMbid =
            (existingMbidRaw != null && existingMbidRaw.trim().isNotEmpty)
            ? existingMbidRaw.trim()
            : null;
        final existingYear = albumRow.readNullable<int>('year');
        final isFavorite = albumRow.read<int>('is_favorite');

        final distinctYears = <int>{};
        for (final tId in albumTracks) {
          final y = trackYear[tId];
          if (y != null) distinctYears.add(y);
        }

        // Partition tracks by release year. If all tagged tracks agree on a
        // single year, untagged tracks stay with that year.
        final tracksByYear = <int?, List<String>>{};
        if (distinctYears.length <= 1) {
          final singleYear = distinctYears.isEmpty
              ? existingYear
              : distinctYears.first;
          tracksByYear[singleYear] = List<String>.from(albumTracks);
        } else {
          for (final tId in albumTracks) {
            (tracksByYear[trackYear[tId]] ??= []).add(tId);
          }
        }

        // Within each year bucket, partition only when 2+ distinct non-null
        // MusicBrainz Release IDs conflict; a single non-null MBID unifies with
        // null-MBID remote tracks of the same release.
        final buckets = <({int? year, String? mbid, List<String> trackIds})>[];
        for (final entry in tracksByYear.entries) {
          final bucketYear = entry.key;
          final yearTracks = entry.value;
          final mbidCanonical = <String, String>{};
          for (final tId in yearTracks) {
            final mb = trackMbid[tId];
            if (mb != null && mb.isNotEmpty) {
              mbidCanonical.putIfAbsent(mb.toLowerCase(), () => mb);
            }
          }

          if (mbidCanonical.isEmpty) {
            buckets.add((year: bucketYear, mbid: null, trackIds: yearTracks));
          } else if (mbidCanonical.length == 1) {
            buckets.add((
              year: bucketYear,
              mbid: mbidCanonical.values.first,
              trackIds: yearTracks,
            ));
          } else {
            final byMbid = <String?, List<String>>{};
            for (final tId in yearTracks) {
              final mb = trackMbid[tId];
              final key = (mb != null && mb.isNotEmpty)
                  ? mbidCanonical[mb.toLowerCase()]
                  : null;
              (byMbid[key] ??= []).add(tId);
            }
            for (final mbEntry in byMbid.entries) {
              buckets.add((
                year: bucketYear,
                mbid: mbEntry.key,
                trackIds: mbEntry.value,
              ));
            }
          }
        }

        if (buckets.length == 1) {
          final only = buckets.first;
          final resolvedYear = only.year ?? existingYear;
          final resolvedMbid = only.mbid ?? existingMbid;
          if (resolvedYear != existingYear || resolvedMbid != existingMbid) {
            await customStatement(
              'UPDATE albums SET year = ?, music_brainz_id = ? WHERE id = ?',
              [resolvedYear, resolvedMbid, albumId],
            );
          }
          continue;
        }

        // Deterministic ordering so the primary bucket retains the original ID.
        buckets.sort((a, b) {
          final aMatchesExisting =
              (existingYear != null && a.year == existingYear) ||
              (existingMbid != null &&
                  a.mbid != null &&
                  a.mbid!.toLowerCase() == existingMbid.toLowerCase());
          final bMatchesExisting =
              (existingYear != null && b.year == existingYear) ||
              (existingMbid != null &&
                  b.mbid != null &&
                  b.mbid!.toLowerCase() == existingMbid.toLowerCase());
          if (aMatchesExisting != bMatchesExisting) {
            return aMatchesExisting ? -1 : 1;
          }
          final countCmp = b.trackIds.length.compareTo(a.trackIds.length);
          if (countCmp != 0) return countCmp;
          final yearCmp = (a.year ?? 9999).compareTo(b.year ?? 9999);
          if (yearCmp != 0) return yearCmp;
          return (a.mbid ?? '').compareTo(b.mbid ?? '');
        });

        final primary = buckets.first;
        await customStatement(
          'UPDATE albums SET year = ?, music_brainz_id = ? WHERE id = ?',
          [primary.year, primary.mbid, albumId],
        );
        final primaryArtId = pickArtworkForTracks(primary.trackIds);
        if (primaryArtId != null) {
          await customStatement(
            'INSERT OR REPLACE INTO album_artworks (album_id, artwork_id) VALUES (?, ?)',
            [albumId, primaryArtId],
          );
        }

        for (var i = 1; i < buckets.length; i++) {
          final bucket = buckets[i];
          final newAlbumId = uuid.v4();
          await customStatement(
            'INSERT INTO albums (id, title, artist_id, display_artist, music_brainz_id, year, is_favorite) '
            'VALUES (?, ?, ?, ?, ?, ?, ?)',
            [
              newAlbumId,
              title,
              artistId,
              displayArtist,
              bucket.mbid,
              bucket.year,
              isFavorite,
            ],
          );
          await customStatement(
            'INSERT OR IGNORE INTO album_artists (album_id, artist_id, position) '
            'SELECT ?, artist_id, position FROM album_artists WHERE album_id = ?',
            [newAlbumId, albumId],
          );

          const chunkSize = 400;
          for (var j = 0; j < bucket.trackIds.length; j += chunkSize) {
            final chunk = bucket.trackIds.sublist(
              j,
              math.min(j + chunkSize, bucket.trackIds.length),
            );
            final placeholders = List.filled(chunk.length, '?').join(',');
            await customStatement(
              'UPDATE tracks SET album_id = ? WHERE id IN ($placeholders)',
              [newAlbumId, ...chunk],
            );
          }

          final bucketArtId = pickArtworkForTracks(bucket.trackIds);
          if (bucketArtId != null) {
            await customStatement(
              'INSERT OR REPLACE INTO album_artworks (album_id, artwork_id) VALUES (?, ?)',
              [newAlbumId, bucketArtId],
            );
          } else {
            await customStatement(
              'INSERT OR IGNORE INTO album_artworks (album_id, artwork_id) '
              'SELECT ?, artwork_id FROM album_artworks WHERE album_id = ?',
              [newAlbumId, albumId],
            );
          }
        }
      }

      // Pass 2: Merge legacy duplicate rows sharing artist_id, LOWER(title),
      // year, and compatible MusicBrainz Release ID.
      final normalizedRows = await customSelect('''
        SELECT
          al.id, al.title, al.artist_id, al.music_brainz_id, al.year, al.is_favorite,
          COUNT(t.id) AS track_count
        FROM albums al
        LEFT JOIN tracks t ON t.album_id = al.id
        GROUP BY al.id
      ''').get();

      final byKey =
          <
            String,
            List<
              ({
                String id,
                String? mbid,
                int? year,
                int isFavorite,
                int trackCount,
              })
            >
          >{};
      for (final row in normalizedRows) {
        final title = row.read<String>('title').trim().toLowerCase();
        if (title.isEmpty) continue;
        final artistId = row.readNullable<String>('artist_id') ?? '';
        final year = row.readNullable<int>('year');
        final mbRaw = row.readNullable<String>('music_brainz_id')?.trim();
        final mb = (mbRaw != null && mbRaw.isNotEmpty) ? mbRaw : null;
        final key = '$artistId|$title|${year ?? ''}';
        (byKey[key] ??= []).add((
          id: row.read<String>('id'),
          mbid: mb,
          year: year,
          isFavorite: row.read<int>('is_favorite'),
          trackCount: row.read<int>('track_count'),
        ));
      }

      for (final group in byKey.values) {
        if (group.length <= 1) continue;
        group.sort((a, b) {
          final cntCmp = b.trackCount.compareTo(a.trackCount);
          if (cntCmp != 0) return cntCmp;
          final aHasMb = a.mbid != null ? 1 : 0;
          final bHasMb = b.mbid != null ? 1 : 0;
          if (aHasMb != bHasMb) return bHasMb.compareTo(aHasMb);
          return a.id.compareTo(b.id);
        });

        final survivors =
            <({String id, String? mbid, int isFavorite, int trackCount})>[];

        for (final entry in group) {
          int? targetIndex;
          final matchingIndices = <int>[];
          for (var i = 0; i < survivors.length; i++) {
            final s = survivors[i];
            final compatible =
                s.mbid == null ||
                entry.mbid == null ||
                s.mbid!.toLowerCase() == entry.mbid!.toLowerCase();
            if (compatible) {
              matchingIndices.add(i);
            }
          }
          if (matchingIndices.length == 1) {
            targetIndex = matchingIndices.first;
          } else if (matchingIndices.length > 1 && entry.mbid != null) {
            final exactIdx = matchingIndices.firstWhere(
              (idx) =>
                  survivors[idx].mbid != null &&
                  survivors[idx].mbid!.toLowerCase() ==
                      entry.mbid!.toLowerCase(),
              orElse: () => -1,
            );
            if (exactIdx != -1) targetIndex = exactIdx;
          }

          if (targetIndex == null) {
            survivors.add((
              id: entry.id,
              mbid: entry.mbid,
              isFavorite: entry.isFavorite,
              trackCount: entry.trackCount,
            ));
          } else {
            final target = survivors[targetIndex];
            final mergedMbid = target.mbid ?? entry.mbid;
            final mergedFav = (target.isFavorite == 1 || entry.isFavorite == 1)
                ? 1
                : 0;
            await customStatement(
              'UPDATE tracks SET album_id = ? WHERE album_id = ?',
              [target.id, entry.id],
            );
            await customStatement(
              'INSERT OR IGNORE INTO album_artists (album_id, artist_id, position) '
              'SELECT ?, artist_id, position FROM album_artists WHERE album_id = ?',
              [target.id, entry.id],
            );
            await customStatement(
              'INSERT OR IGNORE INTO album_artworks (album_id, artwork_id) '
              'SELECT ?, artwork_id FROM album_artworks WHERE album_id = ?',
              [target.id, entry.id],
            );
            if (mergedMbid != target.mbid || mergedFav != target.isFavorite) {
              await customStatement(
                'UPDATE albums SET music_brainz_id = ?, is_favorite = ? WHERE id = ?',
                [mergedMbid, mergedFav, target.id],
              );
            }
            await customStatement('DELETE FROM albums WHERE id = ?', [
              entry.id,
            ]);
            survivors[targetIndex] = (
              id: target.id,
              mbid: mergedMbid,
              isFavorite: mergedFav,
              trackCount: target.trackCount + entry.trackCount,
            );
          }
        }
      }
    });
  }

  /// Adds a column to a table only if it does not already exist in the schema.
  ///
  /// **Purpose**: Makes migrations idempotent by preventing `duplicate column name` SQLite errors.
  ///
  /// **Inputs**:
  /// - [migrator]: Drift migration helper used to execute table alterations.
  /// - [table]: Target table schema definition.
  /// - [column]: Generated column definition to add.
  ///
  /// **Outputs**: A [Future] that completes when the column is added or determined to already exist.
  ///
  /// **Side effects**: Queries `PRAGMA table_info` on SQLite and alters the table schema if the column is missing.
  Future<void> addColumnIfDoesNotExist(
    Migrator migrator,
    TableInfo table,
    GeneratedColumn column,
  ) async {
    final existingColumns = await customSelect(
      "PRAGMA table_info('${table.actualTableName}')",
    ).get();

    final columnExists = existingColumns.any(
      (row) => row.read<String>('name') == column.name,
    );

    if (!columnExists) {
      await migrator.addColumn(table, column);
    }
  }

  Future<void> _seedGenreMoodWeights() async {
    // Deprecated: On-device ML audio analysis replaces static genre seeds.
  }

  /// Inserts a pending scrobble record.
  Future<void> insertPendingScrobble(PendingScrobblesCompanion entry) async {
    await into(pendingScrobbles).insert(entry, mode: InsertMode.replace);
  }

  /// Retrieves all pending scrobbles ordered by creation time.
  Future<List<PendingScrobble>> getPendingScrobbles() async {
    return (select(
      pendingScrobbles,
    )..orderBy([(t) => OrderingTerm.asc(t.createdAtMs)])).get();
  }

  /// Removes a pending scrobble once submitted.
  Future<void> deletePendingScrobble(String id) async {
    await (delete(pendingScrobbles)..where((t) => t.id.equals(id))).go();
  }

  /// Increments retry count for a pending scrobble.
  Future<void> incrementPendingScrobbleRetry(String id) async {
    await customStatement(
      'UPDATE pending_scrobbles SET retry_count = retry_count + 1 WHERE id = ?;',
      [id],
    );
  }

  /// Watches count of pending scrobbles.
  Stream<int> watchPendingScrobblesCount() {
    final countExp = pendingScrobbles.id.count();
    final query = selectOnly(pendingScrobbles)..addColumns([countExp]);
    return query.map((row) => row.read(countExp) ?? 0).watchSingle();
  }

  /// Clears all pending scrobbles.
  Future<void> clearAllPendingScrobbles() async {
    await delete(pendingScrobbles).go();
  }
}
