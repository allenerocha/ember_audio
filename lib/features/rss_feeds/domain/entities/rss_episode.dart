// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:equatable/equatable.dart';

/// Domain entity representing a podcast episode from an RSS feed.
class RssEpisode extends Equatable {
  /// Creates an RSS episode entity.
  const RssEpisode({
    required this.id,
    required this.feedId,
    required this.title,
    this.description,
    required this.audioUrl,
    this.pubDate,
    this.durationMs = 0,
    this.imageUrl,
    this.isListened = false,
    this.playPositionMs = 0,
    this.isExplicit = false,
    this.isNew = true,
    this.isDownloaded = false,
    this.isHidden = false,
    this.lastListenedAt,
    required this.createdAt,
  });

  /// Unique episode identifier.
  final String id;

  /// Foreign key referencing parent RSS feed.
  final String feedId;

  /// Episode title.
  final String title;

  /// Episode description/summary text.
  final String? description;

  /// Direct audio media stream or file URL.
  final String audioUrl;

  /// Episode publication timestamp.
  final DateTime? pubDate;

  /// Episode duration in milliseconds.
  final int durationMs;

  /// Episode specific artwork URL.
  final String? imageUrl;

  /// Whether episode has been played/listened to.
  final bool isListened;

  /// Current playback progress position in milliseconds.
  final int playPositionMs;

  /// Whether episode is marked explicit (itunes:explicit).
  final bool isExplicit;

  /// Whether episode is newly added and unplayed.
  final bool isNew;

  /// Whether episode audio file is downloaded locally.
  final bool isDownloaded;

  /// Whether episode is marked hidden by the user.
  final bool isHidden;

  /// Timestamp when the episode was last listened to.
  final DateTime? lastListenedAt;

  /// Entry creation timestamp.
  final DateTime createdAt;

  /// Converts this RSS episode into a playable domain [Track].
  Track toTrack(RssFeed feed, {String? localPath}) {
    final playablePath = localPath ?? audioUrl;
    final epArt = imageUrl != null && imageUrl!.trim().isNotEmpty
        ? imageUrl!.trim()
        : null;
    final feedArt = feed.imageUrl != null && feed.imageUrl!.trim().isNotEmpty
        ? feed.imageUrl!.trim()
        : null;
    final resolvedArt = epArt ?? feedArt;

    return Track(
      id: 'rss_ep_$id',
      path: playablePath,
      title: title,
      artist: feed.author?.isNotEmpty == true ? feed.author! : feed.title,
      album: feed.title,
      durationMs: durationMs,
      format: _inferFormatFromUrl(playablePath),
      source: localPath != null ? TrackSource.local : TrackSource.remote,
      artworkPath: resolvedArt,
      smallArtworkPath: resolvedArt,
      mediumArtworkPath: resolvedArt,
      largeArtworkPath: resolvedArt,
      createdAt: pubDate ?? createdAt,
      description: description,
      isExplicit: isExplicit,
      isNew: isNew,
      playPositionMs: playPositionMs,
      isListened: isListened,
      isHidden: isHidden,
      lastPlayedAt: lastListenedAt,
    );
  }

  static String _inferFormatFromUrl(String url) {
    final lower = url.toLowerCase();
    if (lower.contains('.mp3')) return 'mp3';
    if (lower.contains('.m4a')) return 'm4a';
    if (lower.contains('.aac')) return 'aac';
    if (lower.contains('.ogg')) return 'ogg';
    if (lower.contains('.wav')) return 'wav';
    if (lower.contains('.flac')) return 'flac';
    return 'mp3';
  }

  /// Copies object with optional overrides.
  RssEpisode copyWith({
    String? id,
    String? feedId,
    String? title,
    String? description,
    String? audioUrl,
    DateTime? pubDate,
    int? durationMs,
    String? imageUrl,
    bool? isListened,
    int? playPositionMs,
    bool? isExplicit,
    bool? isNew,
    bool? isDownloaded,
    bool? isHidden,
    DateTime? lastListenedAt,
    DateTime? createdAt,
  }) {
    return RssEpisode(
      id: id ?? this.id,
      feedId: feedId ?? this.feedId,
      title: title ?? this.title,
      description: description ?? this.description,
      audioUrl: audioUrl ?? this.audioUrl,
      pubDate: pubDate ?? this.pubDate,
      durationMs: durationMs ?? this.durationMs,
      imageUrl: imageUrl ?? this.imageUrl,
      isListened: isListened ?? this.isListened,
      playPositionMs: playPositionMs ?? this.playPositionMs,
      isExplicit: isExplicit ?? this.isExplicit,
      isNew: isNew ?? this.isNew,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      isHidden: isHidden ?? this.isHidden,
      lastListenedAt: lastListenedAt ?? this.lastListenedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    feedId,
    title,
    description,
    audioUrl,
    pubDate,
    durationMs,
    imageUrl,
    isListened,
    playPositionMs,
    isExplicit,
    isNew,
    isDownloaded,
    isHidden,
    lastListenedAt,
    createdAt,
  ];
}
