// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_episode.dart';
import 'package:equatable/equatable.dart';

/// Domain entity representing a podcast RSS channel / feed.
class RssFeed extends Equatable {
  /// Creates an RSS feed entity.
  const RssFeed({
    required this.id,
    required this.title,
    required this.url,
    this.description,
    this.imageUrl,
    this.author,
    this.link,
    this.lastFetchedAt,
    required this.createdAt,
    this.episodes = const [],
    this.episodeCountOverride,
    this.hasNewEpisodesOverride,
    this.sortBy = RssEpisodeSortOption.releaseDateDesc,
    this.etag,
    this.lastModified,
    this.notificationsEnabled = true,
    this.autoDownloadEnabled = false,
  });

  /// Unique identifier.
  final String id;

  /// Channel title.
  final String title;

  /// Podcast feed XML source URL.
  final String url;

  /// Channel description summary.
  final String? description;

  /// Podcast cover art image URL.
  final String? imageUrl;

  /// Podcast author / publisher.
  final String? author;

  /// Podcast external website link.
  final String? link;

  /// Timestamp when feed items were last updated.
  final DateTime? lastFetchedAt;

  /// Timestamp when feed subscription was created.
  final DateTime createdAt;

  /// Subscribed episodes associated with this RSS feed.
  final List<RssEpisode> episodes;

  /// Saved episode sort option for this feed.
  final RssEpisodeSortOption sortBy;

  /// HTTP ETag response header from the last fetch.
  final String? etag;

  /// HTTP Last-Modified response header from the last fetch.
  final String? lastModified;

  /// Whether notifications are enabled for this feed.
  final bool notificationsEnabled;

  /// Whether auto-downloads are enabled for this feed.
  final bool autoDownloadEnabled;

  /// Total count of episodes in this feed (optionally overridden when episodes are paginated).
  final int? episodeCountOverride;

  /// Whether new episodes exist in this feed (optionally overridden when episodes are paginated).
  final bool? hasNewEpisodesOverride;

  /// Total count of episodes in this feed.
  int get episodeCount => episodeCountOverride ?? episodes.length;

  /// Whether this feed has unplayed new episodes.
  bool get hasNewEpisodes =>
      hasNewEpisodesOverride ?? episodes.any((ep) => ep.isNew);

  /// Copies object with optional overrides.
  RssFeed copyWith({
    String? id,
    String? title,
    String? url,
    String? description,
    String? imageUrl,
    String? author,
    String? link,
    DateTime? lastFetchedAt,
    DateTime? createdAt,
    List<RssEpisode>? episodes,
    int? episodeCountOverride,
    bool? hasNewEpisodesOverride,
    RssEpisodeSortOption? sortBy,
    String? etag,
    String? lastModified,
    bool? notificationsEnabled,
    bool? autoDownloadEnabled,
  }) {
    return RssFeed(
      id: id ?? this.id,
      title: title ?? this.title,
      url: url ?? this.url,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      author: author ?? this.author,
      link: link ?? this.link,
      lastFetchedAt: lastFetchedAt ?? this.lastFetchedAt,
      createdAt: createdAt ?? this.createdAt,
      episodes: episodes ?? this.episodes,
      episodeCountOverride: episodeCountOverride ?? this.episodeCountOverride,
      hasNewEpisodesOverride:
          hasNewEpisodesOverride ?? this.hasNewEpisodesOverride,
      sortBy: sortBy ?? this.sortBy,
      etag: etag ?? this.etag,
      lastModified: lastModified ?? this.lastModified,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      autoDownloadEnabled: autoDownloadEnabled ?? this.autoDownloadEnabled,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    url,
    description,
    imageUrl,
    author,
    link,
    lastFetchedAt,
    createdAt,
    episodes,
    episodeCountOverride,
    hasNewEpisodesOverride,
    sortBy,
    etag,
    lastModified,
    notificationsEnabled,
    autoDownloadEnabled,
  ];
}
