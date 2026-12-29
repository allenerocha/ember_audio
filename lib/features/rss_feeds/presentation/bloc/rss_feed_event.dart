// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_episode.dart';
import 'package:equatable/equatable.dart';

/// Events handled by [RssFeedBloc].
sealed class RssFeedEvent extends Equatable {
  const RssFeedEvent();

  @override
  List<Object?> get props => [];
}

/// Requests loading subscribed feeds from persistence.
final class RssFeedLoadRequested extends RssFeedEvent {
  const RssFeedLoadRequested();
}

/// Requests subscribing to a new feed URL.
final class RssFeedAddRequested extends RssFeedEvent {
  const RssFeedAddRequested(
    this.url, {
    this.autoDownloadEnabled = false,
    this.notificationsEnabled = false,
  });

  /// Target RSS feed URL string.
  final String url;

  /// Whether auto-downloads are enabled for the new feed.
  final bool autoDownloadEnabled;

  /// Whether notifications are enabled for the new feed.
  final bool notificationsEnabled;

  @override
  List<Object?> get props => [url, autoDownloadEnabled, notificationsEnabled];
}

/// Requests deleting/unsubscribing an RSS feed.
final class RssFeedRemoveRequested extends RssFeedEvent {
  const RssFeedRemoveRequested(this.feedId);

  /// ID of feed to remove.
  final String feedId;

  @override
  List<Object?> get props => [feedId];
}

/// Requests refreshing all feeds or a single feed.
final class RssFeedRefreshRequested extends RssFeedEvent {
  const RssFeedRefreshRequested({this.feedId});

  /// Optional specific feed ID to refresh.
  final String? feedId;

  @override
  List<Object?> get props => [feedId];
}

/// Dispatched when an episode playback completes or updates progress.
final class RssFeedEpisodeProgressUpdated extends RssFeedEvent {
  const RssFeedEpisodeProgressUpdated({
    required this.episodeId,
    required this.positionMs,
    required this.isListened,
  });

  final String episodeId;
  final int positionMs;
  final bool isListened;

  @override
  List<Object?> get props => [episodeId, positionMs, isListened];
}

/// Requests downloading one or multiple episodes locally.
final class RssFeedEpisodesDownloadRequested extends RssFeedEvent {
  const RssFeedEpisodesDownloadRequested(this.episodes);

  final List<RssEpisode> episodes;

  @override
  List<Object?> get props => [episodes];
}

/// Requests deleting local download for one or multiple episodes.
final class RssFeedEpisodesDeleteDownloadRequested extends RssFeedEvent {
  const RssFeedEpisodesDeleteDownloadRequested(this.episodes);

  final List<RssEpisode> episodes;

  @override
  List<Object?> get props => [episodes];
}

/// Requests marking one or multiple episodes as played.
final class RssFeedEpisodesMarkPlayedRequested extends RssFeedEvent {
  const RssFeedEpisodesMarkPlayedRequested(this.episodeIds);

  final List<String> episodeIds;

  @override
  List<Object?> get props => [episodeIds];
}

/// Requests hiding or unhiding one or multiple episodes.
final class RssFeedEpisodesHideToggled extends RssFeedEvent {
  const RssFeedEpisodesHideToggled({
    required this.episodeIds,
    required this.isHidden,
  });

  final List<String> episodeIds;
  final bool isHidden;

  @override
  List<Object?> get props => [episodeIds, isHidden];
}

/// Requests updating the saved episode sort option for an RSS feed.
final class RssFeedSortOptionUpdated extends RssFeedEvent {
  const RssFeedSortOptionUpdated({required this.feedId, required this.sortBy});

  final String feedId;
  final RssEpisodeSortOption sortBy;

  @override
  List<Object?> get props => [feedId, sortBy];
}

/// Requests toggling notifications for an RSS feed.
final class RssFeedNotificationsToggled extends RssFeedEvent {
  const RssFeedNotificationsToggled({
    required this.feedId,
    required this.enabled,
  });

  final String feedId;
  final bool enabled;

  @override
  List<Object?> get props => [feedId, enabled];
}

/// Requests toggling auto-downloads for an RSS feed.
final class RssFeedAutoDownloadToggled extends RssFeedEvent {
  const RssFeedAutoDownloadToggled({
    required this.feedId,
    required this.enabled,
  });

  final String feedId;
  final bool enabled;

  @override
  List<Object?> get props => [feedId, enabled];
}
