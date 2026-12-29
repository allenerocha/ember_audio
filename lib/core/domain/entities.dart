// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:equatable/equatable.dart';
import 'package:path/path.dart' as p;

export 'package:ember_audio/core/domain/enums.dart';
export 'package:ember_audio/features/rss_feeds/domain/entities/rss_feed.dart';
export 'package:ember_audio/features/rss_feeds/domain/entities/rss_episode.dart';

/// Domain track entity.
class Track extends Equatable {
  /// Creates a track.
  Track({
    required this.id,
    required this.path,
    required this.title,
    required this.artist,
    required this.album,
    required this.durationMs,
    required this.format,
    required this.source,
    required this.createdAt,
    this.artistId,
    this.albumId,
    this.albumArtist,
    this.musicBrainzId,
    this.artistMusicBrainzId,
    this.albumMusicBrainzId,
    this.albumArtistMusicBrainzId,
    this.artworkPath,
    this.smallArtworkPath,
    this.mediumArtworkPath,
    this.largeArtworkPath,
    this.remotePath,
    this.checksum,
    this.deleteAt,
    this.trackNumber,
    this.discNumber,
    this.year,
    List<String>? genres,
    String? genre,
    this.artistNames = const [],
    this.albumArtistNames = const [],
    bool isExplicit = false,
    this.isNew = true,
    this.playCount = 0,
    this.skipCount = 0,
    this.bitrate,
    this.sampleRate,
    this.isCorrupted = false,
    this.description,
    this.playPositionMs = 0,
    this.isListened = false,
    this.isHidden = false,
    this.isFavorite = false,
    this.lastPlayedAt,
  }) : isExplicit = isExplicit ? true : isTitleExplicit(title),
       genres =
           genres ?? (genre != null && genre.isNotEmpty ? [genre] : const []);

  /// Returns `true` if [title] contains explicit indicators such as
  /// "[Explicit]", "(Explicit)", "[Explicit Version]", etc.
  static bool isTitleExplicit(String? title) {
    if (title == null || title.isEmpty) return false;
    final lower = title.toLowerCase().trim();
    if (lower == 'explicit') return true;
    if (!lower.contains('explicit')) return false;
    return lower.contains('(explicit') ||
        lower.contains('[explicit') ||
        lower.contains('【explicit') ||
        lower.contains('（explicit') ||
        lower.contains(' - explicit') ||
        lower.contains('· explicit') ||
        lower.contains('• explicit');
  }

  /// Unique identifier.
  final String id;

  /// Local file path.
  final String path;

  /// Title.
  final String title;

  /// Artist.
  final String artist;

  /// Album.
  final String album;

  /// Album artist (e.g. main artist of the release or "Various Artists").
  final String? albumArtist;

  /// Foreign key reference to Artists.
  final String? artistId;

  /// Foreign key reference to Albums.
  final String? albumId;

  /// MusicBrainz Track ID (MBID).
  final String? musicBrainzId;

  /// MusicBrainz Artist ID (MBID).
  final String? artistMusicBrainzId;

  /// MusicBrainz Album ID (MBID).
  final String? albumMusicBrainzId;

  /// MusicBrainz Album Artist ID (MBID).
  final String? albumArtistMusicBrainzId;

  /// List of individual artist names for tracks with multiple artists.
  final List<String> artistNames;

  /// List of individual album artist names for albums with multiple artists.
  final List<String> albumArtistNames;

  /// Duration in milliseconds.
  final int durationMs;

  /// Format extension.
  final String format;

  /// Artwork path when available.
  final String? artworkPath;

  /// Small 128x128 thumbnail path when available.
  final String? smallArtworkPath;

  /// Medium 512x512 thumbnail path when available.
  final String? mediumArtworkPath;

  /// Large 2048x2048 high-res thumbnail path when available.
  final String? largeArtworkPath;

  /// Track origin.
  final TrackSource source;

  /// Remote path for SFTP tracks.
  final String? remotePath;

  /// Optional content checksum.
  final String? checksum;

  /// Creation time.
  final DateTime createdAt;

  /// Timestamp to permanently delete the track (UTC milliseconds). If null, not trashed.
  final DateTime? deleteAt;

  /// Track number on the album.
  final int? trackNumber;

  /// Disc number.
  final int? discNumber;

  /// Release year of the track's album (e.g. 2005, 2019).
  final int? year;

  /// Genres associated with this track.
  final List<String> genres;

  /// Primary genre string for backwards compatibility.
  String? get genre => genres.isNotEmpty ? genres.first : null;

  /// Whether the track is marked as explicit.
  final bool isExplicit;

  /// Whether the track is newly imported/downloaded and unplayed.
  final bool isNew;

  /// Total playback count.
  final int playCount;

  /// Total skip count (skipped before 10% playback).
  final int skipCount;

  /// Bitrate in kbps (or null if unknown).
  final int? bitrate;

  /// Sample rate in Hz (or null if unknown).
  final int? sampleRate;

  /// Whether the track file is corrupted or unrecognized format.
  final bool isCorrupted;

  /// Optional track/episode description.
  final String? description;

  /// Current saved play position in milliseconds (for podcasts/episodes).
  final int playPositionMs;

  /// Whether the episode has been played to completion.
  final bool isListened;

  /// Whether the track/episode has been marked hidden by the user.
  final bool isHidden;

  /// Whether the track is favorited / liked by the user.
  final bool isFavorite;

  /// Timestamp when the track was last played/listened to.
  final DateTime? lastPlayedAt;

  /// Whether this track is a podcast episode.
  bool get isPodcast =>
      id.startsWith('rss_ep_') ||
      path.startsWith('http://') ||
      path.startsWith('https://');

  /// Formatted sample rate string (e.g. '44.1 kHz', '48 kHz', '96 kHz', '192 kHz').
  String get formattedSampleRate {
    final sr = sampleRate ?? _inferDefaultSampleRate();
    if (sr == null || sr <= 0) return '';
    final khz = sr / 1000.0;
    if (khz == khz.roundToDouble()) {
      return '${khz.toInt()} kHz';
    }
    return '${khz.toStringAsFixed(1)} kHz';
  }

  /// Formatted bitrate string (e.g. '1411 kbps', '960 kbps', '320 kbps').
  String get formattedBitrate {
    final br = bitrate ?? _inferDefaultBitrate();
    if (br == null || br <= 0) return '';
    final kbps = br > 10000 ? (br ~/ 1000) : br;
    return '$kbps kbps';
  }

  /// Tooltip message displaying bitrate and sample rate for the track.
  String get qualityTooltip {
    final brStr = formattedBitrate;
    final srStr = formattedSampleRate;
    if (brStr.isNotEmpty && srStr.isNotEmpty) {
      return '$brStr • $srStr';
    } else if (brStr.isNotEmpty) {
      return brStr;
    } else if (srStr.isNotEmpty) {
      return srStr;
    }
    return isHighQuality ? 'High Quality Audio' : '';
  }

  /// Whether the track originates from a remote source.
  bool get isRemote =>
      source == TrackSource.remote ||
      source == TrackSource.sftp ||
      path.startsWith('remote://');

  /// Whether the track is a locally downloaded file originating from a remote source.
  bool get isDownloadedFromRemote =>
      path.isNotEmpty &&
      !path.startsWith('remote://') &&
      !isPodcast &&
      remotePath != null &&
      remotePath!.isNotEmpty;

  /// Returns `(serverId, remotePath)` if track is from a remote server, or `null` otherwise.
  (String, String)? get remoteDetails {
    if (!isRemote) return null;

    if (path.startsWith('remote://')) {
      final uriStr = path.substring('remote://'.length);
      final slashIndex = uriStr.indexOf('/');
      if (slashIndex != -1) {
        final sId = uriStr.substring(0, slashIndex);
        final rPath = (remotePath != null && remotePath!.isNotEmpty)
            ? remotePath!
            : uriStr.substring(slashIndex + 1);
        return (sId, rPath);
      }
    }
    return null;
  }

  int? _inferDefaultSampleRate() {
    if (isHighQuality) {
      return 44100;
    }
    return null;
  }

  int? _inferDefaultBitrate() {
    final fmt = format.toLowerCase().replaceFirst('.', '');
    if (fmt == 'wav') {
      return 1411;
    } else if (fmt == 'flac' || fmt == 'alac') {
      if (durationMs > 0 && path.isNotEmpty) {
        try {
          final file = File(path);
          if (file.existsSync()) {
            final bytes = file.lengthSync();
            final sec = durationMs / 1000.0;
            if (sec > 0) {
              return ((bytes * 8) / (sec * 1000)).round();
            }
          }
        } catch (error, stack) {
          CrashlyticsService.recordNonFatal(
            error,
            stack,
            reason: '_inferDefaultBitrate failed',
          );
        }
      }
      return 960;
    }
    return null;
  }

  /// Whether the track is in a high-quality/lossless audio format (FLAC, ALAC, WAV).
  bool get isHighQuality => MediaFormats.isHighQuality(format);

  /// Effective album artist (albumArtist when present, falling back to artist).
  String get effectiveAlbumArtist {
    if (albumArtist != null && albumArtist!.trim().isNotEmpty) {
      return albumArtist!.trim();
    }
    return artist.trim();
  }

  /// Duration as [Duration].
  Duration get duration => Duration(milliseconds: durationMs);

  /// Copies with overrides.
  Track copyWith({
    String? id,
    String? path,
    String? title,
    String? artist,
    String? album,
    String? artistId,
    String? albumId,
    String? albumArtist,
    String? musicBrainzId,
    String? artistMusicBrainzId,
    String? albumMusicBrainzId,
    String? albumArtistMusicBrainzId,
    int? durationMs,
    String? format,
    String? artworkPath,
    String? smallArtworkPath,
    String? mediumArtworkPath,
    String? largeArtworkPath,
    TrackSource? source,
    String? remotePath,
    String? checksum,
    DateTime? createdAt,
    DateTime? deleteAt,
    int? trackNumber,
    int? discNumber,
    int? year,
    List<String>? genres,
    String? genre,
    List<String>? artistNames,
    List<String>? albumArtistNames,
    bool? isExplicit,
    bool? isNew,
    int? playCount,
    int? skipCount,
    int? bitrate,
    int? sampleRate,
    bool? isCorrupted,
    String? description,
    bool? isHidden,
    bool? isFavorite,
    DateTime? lastPlayedAt,
  }) {
    return Track(
      id: id ?? this.id,
      path: path ?? this.path,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      artistId: artistId ?? this.artistId,
      albumId: albumId ?? this.albumId,
      albumArtist: albumArtist ?? this.albumArtist,
      musicBrainzId: musicBrainzId ?? this.musicBrainzId,
      artistMusicBrainzId: artistMusicBrainzId ?? this.artistMusicBrainzId,
      albumMusicBrainzId: albumMusicBrainzId ?? this.albumMusicBrainzId,
      albumArtistMusicBrainzId:
          albumArtistMusicBrainzId ?? this.albumArtistMusicBrainzId,
      durationMs: durationMs ?? this.durationMs,
      format: format ?? this.format,
      artworkPath: artworkPath ?? this.artworkPath,
      smallArtworkPath: smallArtworkPath ?? this.smallArtworkPath,
      mediumArtworkPath: mediumArtworkPath ?? this.mediumArtworkPath,
      largeArtworkPath: largeArtworkPath ?? this.largeArtworkPath,
      source: source ?? this.source,
      remotePath: remotePath ?? this.remotePath,
      checksum: checksum ?? this.checksum,
      createdAt: createdAt ?? this.createdAt,
      deleteAt: deleteAt ?? this.deleteAt,
      trackNumber: trackNumber ?? this.trackNumber,
      discNumber: discNumber ?? this.discNumber,
      year: year ?? this.year,
      genres:
          genres ??
          (genre != null ? (genre.isNotEmpty ? [genre] : []) : this.genres),
      artistNames: artistNames ?? this.artistNames,
      albumArtistNames: albumArtistNames ?? this.albumArtistNames,
      isExplicit: isExplicit ?? this.isExplicit,
      isNew: isNew ?? this.isNew,
      playCount: playCount ?? this.playCount,
      skipCount: skipCount ?? this.skipCount,
      bitrate: bitrate ?? this.bitrate,
      sampleRate: sampleRate ?? this.sampleRate,
      isCorrupted: isCorrupted ?? this.isCorrupted,
      description: description ?? this.description,
      isHidden: isHidden ?? this.isHidden,
      isFavorite: isFavorite ?? this.isFavorite,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    path,
    title,
    artist,
    album,
    artistId,
    albumId,
    albumArtist,
    musicBrainzId,
    artistMusicBrainzId,
    albumMusicBrainzId,
    albumArtistMusicBrainzId,
    durationMs,
    format,
    artworkPath,
    smallArtworkPath,
    mediumArtworkPath,
    largeArtworkPath,
    source,
    remotePath,
    checksum,
    createdAt,
    deleteAt,
    trackNumber,
    discNumber,
    year,
    genres,
    artistNames,
    albumArtistNames,
    isExplicit,
    isNew,
    playCount,
    skipCount,
    bitrate,
    sampleRate,
    isCorrupted,
    description,
    isHidden,
    isFavorite,
    lastPlayedAt,
  ];
}

/// Domain artwork entity representing a stored image with resolution variants.
class Artwork extends Equatable {
  /// Creates an artwork.
  const Artwork({
    required this.id,
    required this.sourcePath,
    this.smallPath,
    this.mediumPath,
    this.largePath,
    required this.createdAt,
  });

  /// Unique identifier.
  final String id;

  /// Original extracted / imported image path.
  final String sourcePath;

  /// 128x128 thumbnail path.
  final String? smallPath;

  /// 512×512 thumbnail path.
  final String? mediumPath;

  /// 2048×2048 high-res thumbnail path.
  final String? largePath;

  /// Creation time.
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    id,
    sourcePath,
    smallPath,
    mediumPath,
    largePath,
    createdAt,
  ];
}

/// Lightweight artist summary for library views.
class ArtistOverview extends Equatable {
  /// Creates an artist overview.
  const ArtistOverview({
    required this.id,
    required this.name,
    this.picturePath,
    required this.albumCount,
    required this.trackCount,
    this.isFavorite = false,
  });

  /// Unique artist identifier or name key.
  final String id;

  /// Display name of the artist.
  final String name;

  /// Optional profile picture / avatar path.
  final String? picturePath;

  /// Total number of distinct albums by this artist.
  final int albumCount;

  /// Total number of tracks by this artist.
  final int trackCount;

  /// Whether artist is favorited / liked.
  final bool isFavorite;

  @override
  List<Object?> get props => [
    id,
    name,
    picturePath,
    albumCount,
    trackCount,
    isFavorite,
  ];
}

/// Lightweight album summary for artist album views.
class AlbumOverview extends Equatable {
  /// Creates an album overview.
  const AlbumOverview({
    required this.id,
    required this.title,
    required this.artistName,
    this.artistId,
    this.artworkPath,
    this.year,
    this.musicBrainzId,
    required this.trackCount,
    this.isFavorite = false,
  });

  /// Unique album identifier or title key.
  final String id;

  /// Album title.
  final String title;

  /// Artist name.
  final String artistName;

  /// Optional artist identifier.
  final String? artistId;

  /// Optional album artwork path.
  final String? artworkPath;

  /// Optional release year.
  final int? year;

  /// Optional MusicBrainz Release ID (MBID).
  final String? musicBrainzId;

  /// Total number of tracks in this album.
  final int trackCount;

  /// Whether album is favorited / liked.
  final bool isFavorite;

  /// Copies with overrides.
  AlbumOverview copyWith({
    String? id,
    String? title,
    String? artistName,
    String? artistId,
    String? artworkPath,
    int? year,
    String? musicBrainzId,
    int? trackCount,
    bool? isFavorite,
  }) {
    return AlbumOverview(
      id: id ?? this.id,
      title: title ?? this.title,
      artistName: artistName ?? this.artistName,
      artistId: artistId ?? this.artistId,
      artworkPath: artworkPath ?? this.artworkPath,
      year: year ?? this.year,
      musicBrainzId: musicBrainzId ?? this.musicBrainzId,
      trackCount: trackCount ?? this.trackCount,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    artistName,
    artistId,
    artworkPath,
    year,
    musicBrainzId,
    trackCount,
    isFavorite,
  ];
}

/// Results from a library full-text search.
class LibrarySearchResults extends Equatable {
  /// Creates search results.
  const LibrarySearchResults({
    this.artists = const [],
    this.albums = const [],
    this.tracks = const [],
  });

  /// Matching artists.
  final List<ArtistOverview> artists;

  /// Matching albums.
  final List<AlbumOverview> albums;

  /// Matching tracks.
  final List<TrackOverview> tracks;

  /// Whether every list is empty.
  bool get isEmpty => artists.isEmpty && albums.isEmpty && tracks.isEmpty;

  @override
  List<Object?> get props => [artists, albums, tracks];
}

/// Lightweight track summary for list views (playlists, queue, etc.).
class TrackOverview extends Equatable {
  /// Creates a track overview.
  const TrackOverview({
    required this.id,
    required this.title,
    required this.artist,
    required this.durationMs,
    required this.format,
    this.album = '',
    this.albumArtist,
    this.artistId,
    this.albumId,
    this.trackNumber,
    this.discNumber,
    this.genres = const [],
    this.artistNames = const [],
    this.albumArtistNames = const [],
    this.artworkPath,
    this.smallArtworkPath,
    this.mediumArtworkPath,
    this.largeArtworkPath,
    bool isExplicit = false,
    this.bitrate,
    this.sampleRate,
    this.isCorrupted = false,
    this.source = .local,
    this.path = '',
    this.remotePath,
    this.isFavorite = false,
  }) : _isExplicit = isExplicit;

  /// Unique track identifier.
  final String id;

  /// Track title.
  final String title;

  /// Artist name.
  final String artist;

  /// Album title.
  final String album;

  /// Album artist (e.g. main artist of the release or "Various Artists").
  final String? albumArtist;

  /// List of individual artist names for tracks with multiple artists.
  final List<String> artistNames;

  /// List of individual album artist names for albums with multiple artists.
  final List<String> albumArtistNames;

  /// Foreign key reference to Artists.
  final String? artistId;

  /// Foreign key reference to Albums.
  final String? albumId;

  /// Disc track number when known.
  final int? trackNumber;

  /// Disc number when known.
  final int? discNumber;

  /// Associated genre names.
  final List<String> genres;

  /// Track origin source.
  final TrackSource source;

  /// File path or remote URI.
  final String path;

  /// Remote server path.
  final String? remotePath;

  /// Duration in milliseconds.
  final int durationMs;

  /// Format extension string.
  final String format;

  /// Full resolution artwork path.
  final String? artworkPath;

  /// Small thumbnail artwork path.
  final String? smallArtworkPath;

  /// Medium thumbnail artwork path.
  final String? mediumArtworkPath;

  /// Large thumbnail artwork path.
  final String? largeArtworkPath;

  final bool _isExplicit;

  /// Explicit flag.
  bool get isExplicit => _isExplicit ? true : Track.isTitleExplicit(title);

  /// Bitrate in kbps.
  final int? bitrate;

  /// Sample rate in Hz.
  final int? sampleRate;

  /// Whether track file is corrupted or unrecognized format.
  final bool isCorrupted;

  /// Whether track is favorited / liked.
  final bool isFavorite;

  /// First genre name when present.
  String? get genre => genres.isNotEmpty ? genres.first : null;

  /// Copies with optional overrides.
  TrackOverview copyWith({
    String? id,
    String? title,
    String? artist,
    String? album,
    String? albumArtist,
    String? artistId,
    String? albumId,
    int? trackNumber,
    int? discNumber,
    List<String>? genres,
    List<String>? artistNames,
    List<String>? albumArtistNames,
    TrackSource? source,
    String? path,
    String? remotePath,
    int? durationMs,
    String? format,
    String? artworkPath,
    String? smallArtworkPath,
    String? mediumArtworkPath,
    String? largeArtworkPath,
    bool? isExplicit,
    int? bitrate,
    int? sampleRate,
    bool? isCorrupted,
    bool? isFavorite,
  }) {
    return TrackOverview(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      albumArtist: albumArtist ?? this.albumArtist,
      artistNames: artistNames ?? this.artistNames,
      albumArtistNames: albumArtistNames ?? this.albumArtistNames,
      artistId: artistId ?? this.artistId,
      albumId: albumId ?? this.albumId,
      trackNumber: trackNumber ?? this.trackNumber,
      discNumber: discNumber ?? this.discNumber,
      genres: genres ?? this.genres,
      source: source ?? this.source,
      path: path ?? this.path,
      remotePath: remotePath ?? this.remotePath,
      durationMs: durationMs ?? this.durationMs,
      format: format ?? this.format,
      artworkPath: artworkPath ?? this.artworkPath,
      smallArtworkPath: smallArtworkPath ?? this.smallArtworkPath,
      mediumArtworkPath: mediumArtworkPath ?? this.mediumArtworkPath,
      largeArtworkPath: largeArtworkPath ?? this.largeArtworkPath,
      isExplicit: isExplicit ?? this.isExplicit,
      bitrate: bitrate ?? this.bitrate,
      sampleRate: sampleRate ?? this.sampleRate,
      isCorrupted: isCorrupted ?? this.isCorrupted,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  /// Formatted sample rate string.
  String get formattedSampleRate {
    final sr = sampleRate ?? (isHighQuality ? 44100 : null);
    if (sr == null || sr <= 0) return '';
    final khz = sr / 1000.0;
    if (khz == khz.roundToDouble()) {
      return '${khz.toInt()} kHz';
    }
    return '${khz.toStringAsFixed(1)} kHz';
  }

  /// Formatted bitrate string.
  String get formattedBitrate {
    final br = bitrate ?? _inferDefaultBitrate();
    if (br == null || br <= 0) return '';
    final kbps = br > 10000 ? (br ~/ 1000) : br;
    return '$kbps kbps';
  }

  /// Tooltip message displaying bitrate and sample rate for the track.
  String get qualityTooltip {
    final brStr = formattedBitrate;
    final srStr = formattedSampleRate;
    if (brStr.isNotEmpty && srStr.isNotEmpty) {
      return '$brStr • $srStr';
    } else if (brStr.isNotEmpty) {
      return brStr;
    } else if (srStr.isNotEmpty) {
      return srStr;
    }
    return isHighQuality ? 'High Quality Audio' : '';
  }

  /// Whether the track originates from a remote source.
  bool get isRemote =>
      source == .remote || source == .sftp || path.startsWith('remote://');

  /// Whether this track is a podcast episode.
  bool get isPodcast =>
      id.startsWith('rss_ep_') ||
      path.startsWith('http://') ||
      path.startsWith('https://');

  /// Whether the track is a locally downloaded file originating from a remote source.
  bool get isDownloadedFromRemote =>
      path.isNotEmpty &&
      !path.startsWith('remote://') &&
      !isPodcast &&
      remotePath != null &&
      remotePath!.isNotEmpty;

  /// Returns `(serverId, remotePath)` if track is from a remote server, or `null` otherwise.
  (String, String)? get remoteDetails {
    if (!isRemote) return null;

    if (path.startsWith('remote://')) {
      final uriStr = path.substring('remote://'.length);
      final slashIndex = uriStr.indexOf('/');
      if (slashIndex != -1) {
        final sId = uriStr.substring(0, slashIndex);
        final rPath = (remotePath != null && remotePath!.isNotEmpty)
            ? remotePath!
            : uriStr.substring(slashIndex + 1);
        return (sId, rPath);
      }
    }
    return null;
  }

  int? _inferDefaultBitrate() {
    final fmt = format.toLowerCase().replaceFirst('.', '');
    if (fmt == 'wav') {
      return 1411;
    } else if (fmt == 'flac' || fmt == 'alac') {
      return 960;
    }
    return null;
  }

  /// Whether the track is in a high-quality/lossless audio format.
  bool get isHighQuality => MediaFormats.isHighQuality(format);

  /// Effective album artist (albumArtist when present, falling back to artist).
  String get effectiveAlbumArtist {
    if (albumArtist != null && albumArtist!.trim().isNotEmpty) {
      return albumArtist!.trim();
    }
    return artist.trim();
  }

  /// Duration as [Duration].
  Duration get duration => Duration(milliseconds: durationMs);

  @override
  List<Object?> get props => [
    id,
    title,
    artist,
    album,
    albumArtist,
    artistId,
    albumId,
    trackNumber,
    discNumber,
    genres,
    artistNames,
    albumArtistNames,
    durationMs,
    format,
    artworkPath,
    smallArtworkPath,
    mediumArtworkPath,
    largeArtworkPath,
    isExplicit,
    isCorrupted,
    isFavorite,
  ];
}

/// Domain playlist entity.
class Playlist extends Equatable {
  /// Creates a playlist.
  const Playlist({
    required this.id,
    required this.name,
    this.description,
    this.mood,
    required this.createdAt,
    required this.updatedAt,
    this.trackCount = 0,
    this.sortBy = PlaylistSortOption.dateAddedAsc,
    this.isSystem = false,
    this.remoteServerId,
    this.remotePlaylistId,
  });

  /// Unique identifier.
  final String id;

  /// Display name.
  final String name;

  /// Optional description.
  final String? description;

  /// Mood for generated mood playlists; null for manual playlists.
  final String? mood;

  /// Creation time.
  final DateTime createdAt;

  /// Last update time.
  final DateTime updatedAt;

  /// Number of tracks in the playlist.
  final int trackCount;

  /// Saved track sorting option for this playlist.
  final PlaylistSortOption sortBy;

  /// Whether this is a reserved system playlist (e.g. Favorites).
  final bool isSystem;

  /// Optional server identifier if imported from a remote server.
  final String? remoteServerId;

  /// Optional remote playlist identifier if imported from a remote server.
  final String? remotePlaylistId;

  /// Whether this playlist was imported from a remote server.
  bool get isRemote => remoteServerId != null && remotePlaylistId != null;

  /// Whether this playlist was generated from a mood.
  bool get isMoodGenerated => mood != null;

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    mood,
    createdAt,
    updatedAt,
    trackCount,
    sortBy,
    isSystem,
    remoteServerId,
    remotePlaylistId,
  ];
}

/// Playlist item linking a track at a position.
class PlaylistItem extends Equatable {
  /// Creates a playlist item.
  const PlaylistItem({
    required this.id,
    required this.playlistId,
    required this.trackId,
    required this.position,
  });

  /// Unique identifier.
  final String id;

  /// Parent playlist.
  final String playlistId;

  /// Track reference.
  final String trackId;

  /// Order index.
  final int position;

  @override
  List<Object?> get props => [id, playlistId, trackId, position];
}

/// Remote server configuration entity (SFTP, Subsonic/Navidrome, Plex).
class RemoteServer extends Equatable {
  /// Creates a remote server config.
  const RemoteServer({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    required this.username,
    required this.remoteRoot,
    required this.createdAt,
    this.serverType = .sftp,
  });

  /// Unique identifier.
  final String id;

  /// Display name.
  final String name;

  /// Hostname or base URL.
  final String host;

  /// Port.
  final int port;

  /// Username.
  final String username;

  /// Remote root path or library section.
  final String remoteRoot;

  /// Creation time.
  final DateTime createdAt;

  /// Protocol server type (SFTP, Subsonic, Plex).
  final ServerType serverType;

  @override
  List<Object?> get props => [
    id,
    name,
    host,
    port,
    username,
    remoteRoot,
    createdAt,
    serverType,
  ];
}

/// Remote directory / library browse entry.
class RemoteEntry extends Equatable {
  /// Creates a remote entry.
  const RemoteEntry({
    required this.name,
    required this.path,
    required this.isDirectory,
    this.size,
    this.sectionIndex,
    this.bitrate,
    this.sampleRate,
    this.bitDepth,
    this.format,
  });

  /// Entry name.
  final String name;

  /// Absolute remote path.
  final String path;

  /// Whether the entry is a directory.
  final bool isDirectory;

  /// File size in bytes when known.
  final int? size;

  /// Optional server-provided alphabet index (e.g. Subsonic/Navidrome index name).
  final String? sectionIndex;

  /// Audio bitrate in kbps when known.
  final int? bitrate;

  /// Audio sample rate in Hz when known (e.g. 44100, 96000).
  final int? sampleRate;

  /// Audio bit depth when known (e.g. 16, 24).
  final int? bitDepth;

  /// Audio container or codec format when known (e.g. 'flac', 'mp3', 'dsf').
  final String? format;

  /// Resolved format string in uppercase (e.g. 'FLAC', 'MP3', 'DSF').
  String? get resolvedFormat {
    if (format != null && format!.trim().isNotEmpty) {
      return format!.trim().toUpperCase();
    }
    final extFromPath = p.extension(path);
    if (extFromPath.isNotEmpty) {
      return extFromPath.replaceFirst('.', '').toUpperCase();
    }
    final extFromName = p.extension(name);
    if (extFromName.isNotEmpty) {
      return extFromName.replaceFirst('.', '').toUpperCase();
    }
    return null;
  }

  /// Whether this entry is in a DSD format (DSF, DFF, DSD).
  bool get isDsd {
    final fmt = resolvedFormat;
    return fmt == 'DSF' || fmt == 'DFF' || fmt == 'DSD';
  }

  /// Formatted audio quality string similar to Navidrome (e.g. 'FLAC 24/96', 'FLAC 16/44.1', 'MP3 320', 'DSD64').
  String? get qualityLabel {
    if (isDirectory) return null;

    final fmt = resolvedFormat;
    if (fmt == null || fmt.isEmpty) return null;

    if (isDsd) {
      if (sampleRate != null && sampleRate! > 0) {
        if (sampleRate! >= 22579200) return 'DSD512';
        if (sampleRate! >= 11289600) return 'DSD256';
        if (sampleRate! >= 5644800) return 'DSD128';
        if (sampleRate! >= 2822400) return 'DSD64';
      }
      if (bitrate != null && bitrate! > 0) {
        final kbps = bitrate! >= 32000 ? (bitrate! ~/ 1000) : bitrate!;
        if (kbps >= 45158) return 'DSD512';
        if (kbps >= 22579) return 'DSD256';
        if (kbps >= 11289) return 'DSD128';
        if (kbps >= 5644) return 'DSD64';
      }
      return fmt;
    }

    if (bitDepth != null &&
        bitDepth! > 0 &&
        sampleRate != null &&
        sampleRate! > 0) {
      final khz = sampleRate! / 1000.0;
      final khzStr = khz == khz.roundToDouble()
          ? '${khz.toInt()}'
          : khz.toStringAsFixed(1);
      return '$fmt $bitDepth/$khzStr';
    }

    if (bitrate != null && bitrate! > 0) {
      final kbps = bitrate! >= 32000 ? (bitrate! ~/ 1000) : bitrate!;
      return '$fmt $kbps';
    }

    return fmt;
  }

  /// Descriptive quality tooltip (e.g. '24-bit • 96 kHz • 2840 kbps • FLAC').
  String? get qualityTooltip {
    if (isDirectory) return null;
    final parts = <String>[];
    if (bitDepth != null && bitDepth! > 0) {
      parts.add('$bitDepth-bit');
    }
    if (sampleRate != null && sampleRate! > 0) {
      if (sampleRate! >= 1000000) {
        final mhz = sampleRate! / 1000000.0;
        parts.add(
          mhz == mhz.roundToDouble()
              ? '${mhz.toInt()} MHz'
              : '${mhz.toStringAsFixed(1)} MHz',
        );
      } else {
        final khz = sampleRate! / 1000.0;
        parts.add(
          khz == khz.roundToDouble()
              ? '${khz.toInt()} kHz'
              : '${khz.toStringAsFixed(1)} kHz',
        );
      }
    }
    if (bitrate != null && bitrate! > 0) {
      final kbps = bitrate! >= 32000 ? (bitrate! ~/ 1000) : bitrate!;
      parts.add('$kbps kbps');
    }
    final fmt = resolvedFormat;
    if (fmt != null && fmt.isNotEmpty) {
      parts.add(fmt);
    }
    if (parts.isEmpty) return null;
    return parts.join(' • ');
  }

  /// Creates a copy of this entry with the given fields replaced.
  RemoteEntry copyWith({
    String? name,
    String? path,
    bool? isDirectory,
    int? size,
    String? sectionIndex,
    int? bitrate,
    int? sampleRate,
    int? bitDepth,
    String? format,
  }) {
    return RemoteEntry(
      name: name ?? this.name,
      path: path ?? this.path,
      isDirectory: isDirectory ?? this.isDirectory,
      size: size ?? this.size,
      sectionIndex: sectionIndex ?? this.sectionIndex,
      bitrate: bitrate ?? this.bitrate,
      sampleRate: sampleRate ?? this.sampleRate,
      bitDepth: bitDepth ?? this.bitDepth,
      format: format ?? this.format,
    );
  }

  /// Whether this entry is a directory or a supported media file.
  bool get isCompatible {
    if (isDirectory) return true;
    if (path.startsWith('id:') || path.startsWith('item:')) {
      return true;
    }
    final extFromPath = p.extension(path);
    if (extFromPath.isNotEmpty && MediaFormats.isSupported(extFromPath)) {
      return true;
    }
    final extFromName = p.extension(name);
    if (extFromName.isNotEmpty && MediaFormats.isSupported(extFromName)) {
      return true;
    }
    if (extFromPath.isEmpty && extFromName.isEmpty) {
      return true;
    }
    return false;
  }

  @override
  List<Object?> get props => [
    name,
    path,
    isDirectory,
    size,
    sectionIndex,
    bitrate,
    sampleRate,
    bitDepth,
    format,
  ];
}

/// Represents a playlist hosted on a remote server.
class RemotePlaylist extends Equatable {
  /// Creates a remote playlist.
  const RemotePlaylist({
    required this.id,
    required this.name,
    this.comment,
    this.trackCount = 0,
    this.durationSec = 0,
    this.coverArt,
  });

  /// Remote identifier (e.g. Subsonic ID, Plex ratingKey, or SFTP path).
  final String id;

  /// Playlist display name.
  final String name;

  /// Optional playlist description or comment.
  final String? comment;

  /// Total number of tracks in the playlist.
  final int trackCount;

  /// Total playlist duration in seconds.
  final int durationSec;

  /// Optional cover art identifier or key.
  final String? coverArt;

  @override
  List<Object?> get props => [
    id,
    name,
    comment,
    trackCount,
    durationSec,
    coverArt,
  ];
}

/// Represents a track within a remote playlist.
class RemotePlaylistTrack extends Equatable {
  /// Creates a remote playlist track.
  const RemotePlaylistTrack({
    required this.entry,
    this.title,
    this.artist,
    this.durationMs = 0,
    this.metadata,
  });

  /// Underlying remote entry.
  final RemoteEntry entry;

  /// Display title.
  final String? title;

  /// Artist name.
  final String? artist;

  /// Track duration in milliseconds.
  final int durationMs;

  /// Preloaded track metadata map (compatible with addToLibrary preloadedMetadata).
  final Map<String, dynamic>? metadata;

  @override
  List<Object?> get props => [entry, title, artist, durationMs, metadata];
}

/// Download job entity.
class DownloadJob extends Equatable {
  /// Creates a download job.
  const DownloadJob({
    required this.id,
    required this.serverId,
    required this.remotePath,
    required this.localPath,
    required this.status,
    required this.progress,
    required this.retryCount,
    required this.createdAt,
    required this.updatedAt,
    this.displayName,
    this.errorMessage,
  });

  /// Unique identifier.
  final String id;

  /// Server id.
  final String serverId;

  /// Remote path.
  final String remotePath;

  /// Human-readable name when [remotePath] is an opaque id.
  final String? displayName;

  /// Local destination.
  final String localPath;

  /// Status.
  final DownloadStatus status;

  /// Progress 0..1.
  final double progress;

  /// Error message when failed.
  final String? errorMessage;

  /// Retry count.
  final int retryCount;

  /// Created at.
  final DateTime createdAt;

  /// Updated at.
  final DateTime updatedAt;

  /// Label suitable for UI (display name, else remote path basename).
  String get title {
    final name = displayName?.trim();
    if (name != null && name.isNotEmpty) {
      return name;
    }
    return remotePath.split('/').last;
  }

  @override
  List<Object?> get props => [
    id,
    serverId,
    remotePath,
    displayName,
    localPath,
    status,
    progress,
    errorMessage,
    retryCount,
    createdAt,
    updatedAt,
  ];
}

/// Status of a remote import operation.
enum RemoteImportStatus { running, completed, failed, cancelled }

/// Remote import job entity tracking track indexing and import progress.
class RemoteImportJob extends Equatable {
  /// Creates a remote import job.
  const RemoteImportJob({
    required this.id,
    required this.serverId,
    required this.serverName,
    required this.status,
    required this.processedItems,
    required this.totalItems,
    required this.currentPhase,
    required this.errors,
    required this.createdAt,
    required this.updatedAt,
    this.completedTracks = const [],
    this.activeTracks = const [],
    this.currentTrack,
  });

  /// Job identifier.
  final String id;

  /// Server identifier.
  final String serverId;

  /// Display name of the remote server.
  final String serverName;

  /// Current status.
  final RemoteImportStatus status;

  /// Number of tracks successfully processed so far.
  final int processedItems;

  /// Estimated total items to process (0 if discovering).
  final int totalItems;

  /// Current phase / activity status text (e.g. "Scanning directories...", "Importing Track X").
  final String currentPhase;

  /// List of non-fatal errors encountered during import.
  final List<String> errors;

  /// Creation timestamp.
  final DateTime createdAt;

  /// Last update timestamp.
  final DateTime updatedAt;

  /// List of track names that completed importing.
  final List<String> completedTracks;

  /// Tracks currently importing concurrently.
  final List<String> activeTracks;

  /// Currently importing track name.
  final String? currentTrack;

  /// Calculates progress ratio (0.0 to 1.0) when totalItems > 0.
  double get progress {
    if (totalItems <= 0) return 0.0;
    return (processedItems / totalItems).clamp(0.0, 1.0);
  }

  /// Copies with overrides.
  RemoteImportJob copyWith({
    String? id,
    String? serverId,
    String? serverName,
    RemoteImportStatus? status,
    int? processedItems,
    int? totalItems,
    String? currentPhase,
    List<String>? errors,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? completedTracks,
    List<String>? activeTracks,
    String? currentTrack,
  }) {
    return RemoteImportJob(
      id: id ?? this.id,
      serverId: serverId ?? this.serverId,
      serverName: serverName ?? this.serverName,
      status: status ?? this.status,
      processedItems: processedItems ?? this.processedItems,
      totalItems: totalItems ?? this.totalItems,
      currentPhase: currentPhase ?? this.currentPhase,
      errors: errors ?? this.errors,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedTracks: completedTracks ?? this.completedTracks,
      activeTracks: activeTracks ?? this.activeTracks,
      currentTrack: currentTrack ?? this.currentTrack,
    );
  }

  @override
  List<Object?> get props => [
    id,
    serverId,
    serverName,
    status,
    processedItems,
    totalItems,
    currentPhase,
    errors,
    createdAt,
    updatedAt,
    completedTracks,
    activeTracks,
    currentTrack,
  ];
}

/// Player settings entity.
class PlayerSettingsEntity extends Equatable {
  /// Creates settings.
  const PlayerSettingsEntity({
    required this.visualizerStyle,
    required this.shuffleEnabled,
    required this.repeatMode,
    required this.themePreference,
    required this.themeScheme,
    this.density = .normal,
    this.layoutMode = .list,
    this.orientationLock = OrientationLock.system,
    this.libraryGrouping = LibraryGroupingMode.artist,
    this.localeOverride,
    this.maxConcurrentDownloads = 2,
    this.resumePlayback = true,
    this.crossfade = false,
    this.normalizeVolume = false,
    this.normalizationLevel = NormalizationLevel.normal,
    this.hideIncompatibleRemoteFiles = false,
    this.crashlyticsEnabled = false,
    this.crashlyticsPrompted = false,
    this.autoRegenerateMoodPlaylists = false,
    this.streamingQuality = .lossless,
    this.downloadQuality = .lossless,
    this.downloadOverWifiOnly = false,
    this.downloadNotificationsEnabled = true,
    this.downloadNotificationStyle = DownloadNotificationStyle.notifications,
    this.rssAutoCheckEnabled = false,
    this.rssCheckInterval = RssCheckInterval.fifteenMinutes,
    this.rssNotifyNewEpisodesEnabled = true,
    this.rssAutoDownloadNewEpisodesEnabled = false,
    this.rssPreferSkipRewindControls = true,
    this.deleteCompletedPodcastDownloads = false,
    this.autoOffloadDuration = AutoOffloadDuration.never,
    this.downloadStorageLimit = DownloadStorageLimit.unlimited,
    this.offlineOnlyWhenNoWifi = false,
    this.offlineOnlyDuration = OfflineOnlyDuration.untilTurnedOff,
    this.offlineOnlyExpiresAtMs,
    this.lastFmEnabled = false,
    this.listenBrainzEnabled = false,
    this.scrobblePodcasts = false,
    this.scrobbleWifiOnly = false,
    this.equalizerEnabled = false,
    this.equalizerPreset = 'flat',
    this.equalizerBands = const {
      32: 0.0,
      64: 0.0,
      125: 0.0,
      250: 0.0,
      500: 0.0,
      1000: 0.0,
      2000: 0.0,
      4000: 0.0,
      8000: 0.0,
      16000: 0.0,
    },
    this.bassBoost = 0.0,
    this.trebleBoost = 0.0,
    this.customEqualizerPresets = const {},
  });

  /// Visualizer style.
  final VisualizerStyle visualizerStyle;

  /// Shuffle flag.
  final bool shuffleEnabled;

  /// Repeat mode.
  final RepeatMode repeatMode;

  /// Light / dark / system preference.
  final ThemePreference themePreference;

  /// Named color scheme.
  final AppThemeScheme themeScheme;

  /// UI Density.
  final AppDensity density;

  /// Browse layout mode (list vs tile).
  final LayoutMode layoutMode;

  /// Screen orientation lock preference (system, portrait, landscape).
  final OrientationLock orientationLock;

  /// Library artist grouping mode (artist vs album artist).
  final LibraryGroupingMode libraryGrouping;

  /// Locale override.
  final String? localeOverride;

  /// Maximum concurrent downloads (1-4).
  final int maxConcurrentDownloads;

  /// Resume playback.
  final bool resumePlayback;

  /// Crossfade.
  final bool crossfade;

  /// Normalize volume.
  final bool normalizeVolume;

  /// Loudness normalization target level (quiet, normal, loud).
  final NormalizationLevel normalizationLevel;

  /// Hide incompatible files in remote browser.
  final bool hideIncompatibleRemoteFiles;

  /// Whether Firebase Crashlytics collection is enabled by user.
  final bool crashlyticsEnabled;

  /// Whether the user has been prompted for Crashlytics permission.
  final bool crashlyticsPrompted;

  /// Auto-regenerate mood playlists when new tracks are imported.
  final bool autoRegenerateMoodPlaylists;

  /// Preferred quality when streaming from Subsonic / Plex.
  final AudioQuality streamingQuality;

  /// Preferred quality when downloading from Subsonic / Plex.
  final AudioQuality downloadQuality;

  /// Restrict background downloads and background update checks to Wi-Fi only.
  final bool downloadOverWifiOnly;

  /// Whether download notifications / Live Activities are enabled.
  final bool downloadNotificationsEnabled;

  /// Preferred display style for download notifications (notifications vs Live Activities).
  final DownloadNotificationStyle downloadNotificationStyle;

  /// Check subscribed RSS feeds periodically in the background for new episodes.
  final bool rssAutoCheckEnabled;

  /// Frequency interval for background RSS feed checks.
  final RssCheckInterval rssCheckInterval;

  /// Show a notification when a new RSS episode is found.
  final bool rssNotifyNewEpisodesEnabled;

  /// Automatically download new RSS podcast episodes.
  final bool rssAutoDownloadNewEpisodesEnabled;

  /// Prefer 10-second skip/rewind controls over previous/next in lock screen
  /// and media center when playing RSS podcast episodes.
  final bool rssPreferSkipRewindControls;

  /// Delete downloaded podcast episodes from local device once completed.
  final bool deleteCompletedPodcastDownloads;

  /// Duration threshold for auto-offloading unplayed/inactive downloads.
  final AutoOffloadDuration autoOffloadDuration;

  /// Maximum local storage budget allowed for downloaded audio media.
  final DownloadStorageLimit downloadStorageLimit;

  /// Restrict playback off Wi-Fi or in Airplane mode to downloaded tracks only.
  final bool offlineOnlyWhenNoWifi;

  /// Selected duration for how long [offlineOnlyWhenNoWifi] stays enabled.
  final OfflineOnlyDuration offlineOnlyDuration;

  /// UTC epoch milliseconds when [offlineOnlyWhenNoWifi] automatically turns
  /// off, or `null` when disabled or set to [OfflineOnlyDuration.untilTurnedOff].
  final int? offlineOnlyExpiresAtMs;

  /// Whether [offlineOnlyWhenNoWifi] is currently active at [nowUtc], accounting
  /// for any configured expiration timestamp.
  bool isOfflineOnlyActiveAt(DateTime nowUtc) {
    if (!offlineOnlyWhenNoWifi) return false;
    final expiresAtMs = offlineOnlyExpiresAtMs;
    if (expiresAtMs == null) return true;
    return nowUtc.toUtc().millisecondsSinceEpoch < expiresAtMs;
  }

  /// Whether [offlineOnlyWhenNoWifi] is currently active right now.
  bool get isOfflineOnlyActive => isOfflineOnlyActiveAt(DateTime.now().toUtc());

  /// Whether Last.fm scrobbling is enabled.
  final bool lastFmEnabled;

  /// Whether ListenBrainz scrobbling is enabled.
  final bool listenBrainzEnabled;

  /// Whether to scrobble podcast episodes.
  final bool scrobblePodcasts;

  /// Restrict scrobble submissions to Wi-Fi only.
  final bool scrobbleWifiOnly;

  /// Whether graphic equalizer is active.
  final bool equalizerEnabled;

  /// Active preset identifier (e.g. 'flat', 'rock', or custom name).
  final String equalizerPreset;

  /// Current 10-band equalizer gains in dB.
  final Map<int, double> equalizerBands;

  /// Bass boost gain in dB (0.0 to 12.0).
  final double bassBoost;

  /// Treble boost gain in dB (-12.0 to 12.0).
  final double trebleBoost;

  /// User-saved custom equalizer presets.
  final Map<String, Map<int, double>> customEqualizerPresets;

  /// Whether artist, album, and track artwork should be displayed in lists.
  bool get showListArtwork => density != .compact;

  /// Default settings.
  static const PlayerSettingsEntity defaults = PlayerSettingsEntity(
    visualizerStyle: .bars,
    shuffleEnabled: false,
    repeatMode: .off,
    themePreference: .system,
    themeScheme: .ember,
    density: .normal,
    layoutMode: .list,
    orientationLock: OrientationLock.system,
    libraryGrouping: LibraryGroupingMode.artist,
    maxConcurrentDownloads: 2,
    resumePlayback: true,
    crossfade: false,
    normalizeVolume: false,
    normalizationLevel: NormalizationLevel.normal,
    hideIncompatibleRemoteFiles: false,
    crashlyticsEnabled: false,
    crashlyticsPrompted: false,
    autoRegenerateMoodPlaylists: false,
    streamingQuality: .lossless,
    downloadQuality: .lossless,
    downloadOverWifiOnly: false,
    downloadNotificationsEnabled: true,
    downloadNotificationStyle: DownloadNotificationStyle.notifications,
    rssAutoCheckEnabled: false,
    rssCheckInterval: RssCheckInterval.fifteenMinutes,
    rssNotifyNewEpisodesEnabled: true,
    rssAutoDownloadNewEpisodesEnabled: false,
    rssPreferSkipRewindControls: true,
    deleteCompletedPodcastDownloads: false,
    autoOffloadDuration: AutoOffloadDuration.never,
    downloadStorageLimit: DownloadStorageLimit.unlimited,
    offlineOnlyWhenNoWifi: false,
    offlineOnlyDuration: OfflineOnlyDuration.untilTurnedOff,
    lastFmEnabled: false,
    listenBrainzEnabled: false,
    scrobblePodcasts: false,
    scrobbleWifiOnly: false,
    equalizerEnabled: false,
    equalizerPreset: 'flat',
    equalizerBands: {
      32: 0.0,
      64: 0.0,
      125: 0.0,
      250: 0.0,
      500: 0.0,
      1000: 0.0,
      2000: 0.0,
      4000: 0.0,
      8000: 0.0,
      16000: 0.0,
    },
    bassBoost: 0.0,
    trebleBoost: 0.0,
    customEqualizerPresets: {},
  );

  /// Copies with overrides.
  PlayerSettingsEntity copyWith({
    VisualizerStyle? visualizerStyle,
    bool? shuffleEnabled,
    RepeatMode? repeatMode,
    ThemePreference? themePreference,
    AppThemeScheme? themeScheme,
    AppDensity? density,
    LayoutMode? layoutMode,
    OrientationLock? orientationLock,
    LibraryGroupingMode? libraryGrouping,
    String? localeOverride,
    int? maxConcurrentDownloads,
    bool? resumePlayback,
    bool? crossfade,
    bool? normalizeVolume,
    NormalizationLevel? normalizationLevel,
    bool? hideIncompatibleRemoteFiles,
    bool? crashlyticsEnabled,
    bool? crashlyticsPrompted,
    bool? autoRegenerateMoodPlaylists,
    AudioQuality? streamingQuality,
    AudioQuality? downloadQuality,
    bool? downloadOverWifiOnly,
    bool? downloadNotificationsEnabled,
    DownloadNotificationStyle? downloadNotificationStyle,
    bool? rssAutoCheckEnabled,
    RssCheckInterval? rssCheckInterval,
    bool? rssNotifyNewEpisodesEnabled,
    bool? rssAutoDownloadNewEpisodesEnabled,
    bool? rssPreferSkipRewindControls,
    bool? deleteCompletedPodcastDownloads,
    AutoOffloadDuration? autoOffloadDuration,
    DownloadStorageLimit? downloadStorageLimit,
    bool? offlineOnlyWhenNoWifi,
    OfflineOnlyDuration? offlineOnlyDuration,
    int? offlineOnlyExpiresAtMs,
    bool? lastFmEnabled,
    bool? listenBrainzEnabled,
    bool? scrobblePodcasts,
    bool? scrobbleWifiOnly,
    bool? equalizerEnabled,
    String? equalizerPreset,
    Map<int, double>? equalizerBands,
    double? bassBoost,
    double? trebleBoost,
    Map<String, Map<int, double>>? customEqualizerPresets,
    bool clearLocale = false,
    bool clearOfflineOnlyExpiresAt = false,
  }) {
    return PlayerSettingsEntity(
      visualizerStyle: visualizerStyle ?? this.visualizerStyle,
      shuffleEnabled: shuffleEnabled ?? this.shuffleEnabled,
      repeatMode: repeatMode ?? this.repeatMode,
      themePreference: themePreference ?? this.themePreference,
      themeScheme: themeScheme ?? this.themeScheme,
      density: density ?? this.density,
      layoutMode: layoutMode ?? this.layoutMode,
      orientationLock: orientationLock ?? this.orientationLock,
      libraryGrouping: libraryGrouping ?? this.libraryGrouping,
      localeOverride: clearLocale
          ? null
          : (localeOverride ?? this.localeOverride),
      maxConcurrentDownloads:
          maxConcurrentDownloads ?? this.maxConcurrentDownloads,
      resumePlayback: resumePlayback ?? this.resumePlayback,
      crossfade: crossfade ?? this.crossfade,
      normalizeVolume: normalizeVolume ?? this.normalizeVolume,
      normalizationLevel: normalizationLevel ?? this.normalizationLevel,
      hideIncompatibleRemoteFiles:
          hideIncompatibleRemoteFiles ?? this.hideIncompatibleRemoteFiles,
      crashlyticsEnabled: crashlyticsEnabled ?? this.crashlyticsEnabled,
      crashlyticsPrompted: crashlyticsPrompted ?? this.crashlyticsPrompted,
      autoRegenerateMoodPlaylists:
          autoRegenerateMoodPlaylists ?? this.autoRegenerateMoodPlaylists,
      streamingQuality: streamingQuality ?? this.streamingQuality,
      downloadQuality: downloadQuality ?? this.downloadQuality,
      downloadOverWifiOnly: downloadOverWifiOnly ?? this.downloadOverWifiOnly,
      downloadNotificationsEnabled:
          downloadNotificationsEnabled ?? this.downloadNotificationsEnabled,
      downloadNotificationStyle:
          downloadNotificationStyle ?? this.downloadNotificationStyle,
      rssAutoCheckEnabled: rssAutoCheckEnabled ?? this.rssAutoCheckEnabled,
      rssCheckInterval: rssCheckInterval ?? this.rssCheckInterval,
      rssNotifyNewEpisodesEnabled:
          rssNotifyNewEpisodesEnabled ?? this.rssNotifyNewEpisodesEnabled,
      rssAutoDownloadNewEpisodesEnabled:
          rssAutoDownloadNewEpisodesEnabled ??
          this.rssAutoDownloadNewEpisodesEnabled,
      rssPreferSkipRewindControls:
          rssPreferSkipRewindControls ?? this.rssPreferSkipRewindControls,
      deleteCompletedPodcastDownloads:
          deleteCompletedPodcastDownloads ??
          this.deleteCompletedPodcastDownloads,
      autoOffloadDuration: autoOffloadDuration ?? this.autoOffloadDuration,
      downloadStorageLimit: downloadStorageLimit ?? this.downloadStorageLimit,
      offlineOnlyWhenNoWifi:
          offlineOnlyWhenNoWifi ?? this.offlineOnlyWhenNoWifi,
      offlineOnlyDuration: offlineOnlyDuration ?? this.offlineOnlyDuration,
      offlineOnlyExpiresAtMs: clearOfflineOnlyExpiresAt
          ? null
          : (offlineOnlyExpiresAtMs ?? this.offlineOnlyExpiresAtMs),
      lastFmEnabled: lastFmEnabled ?? this.lastFmEnabled,
      listenBrainzEnabled: listenBrainzEnabled ?? this.listenBrainzEnabled,
      scrobblePodcasts: scrobblePodcasts ?? this.scrobblePodcasts,
      scrobbleWifiOnly: scrobbleWifiOnly ?? this.scrobbleWifiOnly,
      equalizerEnabled: equalizerEnabled ?? this.equalizerEnabled,
      equalizerPreset: equalizerPreset ?? this.equalizerPreset,
      equalizerBands: equalizerBands ?? this.equalizerBands,
      bassBoost: bassBoost ?? this.bassBoost,
      trebleBoost: trebleBoost ?? this.trebleBoost,
      customEqualizerPresets:
          customEqualizerPresets ?? this.customEqualizerPresets,
    );
  }

  @override
  List<Object?> get props => [
    visualizerStyle,
    shuffleEnabled,
    repeatMode,
    themePreference,
    themeScheme,
    density,
    layoutMode,
    orientationLock,
    libraryGrouping,
    localeOverride,
    maxConcurrentDownloads,
    resumePlayback,
    crossfade,
    normalizeVolume,
    normalizationLevel,
    hideIncompatibleRemoteFiles,
    crashlyticsEnabled,
    crashlyticsPrompted,
    autoRegenerateMoodPlaylists,
    streamingQuality,
    downloadQuality,
    downloadOverWifiOnly,
    downloadNotificationsEnabled,
    downloadNotificationStyle,
    rssAutoCheckEnabled,
    rssCheckInterval,
    rssNotifyNewEpisodesEnabled,
    rssAutoDownloadNewEpisodesEnabled,
    rssPreferSkipRewindControls,
    deleteCompletedPodcastDownloads,
    autoOffloadDuration,
    downloadStorageLimit,
    offlineOnlyWhenNoWifi,
    offlineOnlyDuration,
    offlineOnlyExpiresAtMs,
    lastFmEnabled,
    listenBrainzEnabled,
    scrobblePodcasts,
    scrobbleWifiOnly,
    equalizerEnabled,
    equalizerPreset,
    equalizerBands,
    bassBoost,
    trebleBoost,
    customEqualizerPresets,
  ];
}

/// Represents an offline scrobble waiting to be sent to Last.fm or ListenBrainz.
class PendingScrobbleEntity extends Equatable {
  /// Creates a pending scrobble entity.
  const PendingScrobbleEntity({
    required this.id,
    required this.service,
    required this.trackTitle,
    required this.artistName,
    this.albumName,
    required this.durationMs,
    required this.timestampMs,
    required this.createdAtMs,
    this.retryCount = 0,
  });

  /// Unique pending scrobble ID.
  final String id;

  /// Target service ('lastfm' or 'listenbrainz').
  final String service;

  /// Track title.
  final String trackTitle;

  /// Artist name.
  final String artistName;

  /// Album name (optional).
  final String? albumName;

  /// Track duration in milliseconds.
  final int durationMs;

  /// Playback start timestamp in milliseconds since epoch.
  final int timestampMs;

  /// Creation timestamp in milliseconds since epoch.
  final int createdAtMs;

  /// Delivery retry count.
  final int retryCount;

  /// Copies with overrides.
  PendingScrobbleEntity copyWith({
    String? id,
    String? service,
    String? trackTitle,
    String? artistName,
    String? albumName,
    int? durationMs,
    int? timestampMs,
    int? createdAtMs,
    int? retryCount,
  }) {
    return PendingScrobbleEntity(
      id: id ?? this.id,
      service: service ?? this.service,
      trackTitle: trackTitle ?? this.trackTitle,
      artistName: artistName ?? this.artistName,
      albumName: albumName ?? this.albumName,
      durationMs: durationMs ?? this.durationMs,
      timestampMs: timestampMs ?? this.timestampMs,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      retryCount: retryCount ?? this.retryCount,
    );
  }

  @override
  List<Object?> get props => [
    id,
    service,
    trackTitle,
    artistName,
    albumName,
    durationMs,
    timestampMs,
    createdAtMs,
    retryCount,
  ];
}

/// Resolves now-playing display mode from track metadata.
enum NowPlayingDisplayMode {
  /// Show artwork/thumbnail.
  artwork,

  /// Show selected visualizer.
  visualizer,

  /// Show synchronized or unsynchronized lyrics.
  lyrics,
}

/// Determines display mode for the now-playing surface.
abstract final class NowPlayingDisplayResolver {
  /// Resolves display mode for [track].
  ///
  /// If the user currently has [NowPlayingDisplayMode.visualizer] open, that
  /// selection is preserved across track changes until the user explicitly
  /// changes it.
  static NowPlayingDisplayMode resolve(
    Track? track, {
    NowPlayingDisplayMode? currentMode,
  }) {
    if (currentMode == NowPlayingDisplayMode.visualizer) {
      return NowPlayingDisplayMode.visualizer;
    }
    if (track == null) {
      return .visualizer;
    }
    final artwork = track.artworkPath;
    if (artwork != null && artwork.isNotEmpty) {
      return .artwork;
    }
    return .visualizer;
  }
}

/// A single tag type entry from the catalogue.
class TagTypeEntry extends Equatable {
  const TagTypeEntry({
    required this.id,
    required this.displayName,
    required this.isStandard,
  });
  final String id;
  final String displayName;
  final bool isStandard;
  @override
  List<Object?> get props => [id, displayName, isStandard];
}

/// A raw tag value attached to a specific track.
class TrackTagEntry extends Equatable {
  const TrackTagEntry({
    required this.tagTypeId,
    required this.displayName,
    required this.isStandard,
    required this.value,
  });
  final String tagTypeId;
  final String displayName;
  final bool isStandard;
  final String value;
  TrackTagEntry copyWith({String? value}) => TrackTagEntry(
    tagTypeId: tagTypeId,
    displayName: displayName,
    isStandard: isStandard,
    value: value ?? this.value,
  );
  @override
  List<Object?> get props => [tagTypeId, displayName, isStandard, value];
}
