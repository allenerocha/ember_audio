// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';

/// Abstract repository managing subscribed RSS podcast feeds and episodes.
abstract class RssFeedRepository {
  /// Fetches all subscribed RSS feeds from persistence.
  ///
  /// When [includeAllEpisodes] is false (the default), feed metadata,
  /// episode counts, and new-episode indicators are populated via lightweight
  /// aggregate queries without loading thousands of historical episode entities
  /// into heap memory.
  Future<Result<List<RssFeed>>> getSubscribedFeeds({
    bool includeAllEpisodes = false,
  });

  /// Fetches episodes for a specific feed by [feedId], with optional [limit] and [offset].
  Future<Result<List<RssEpisode>>> getEpisodesForFeed(
    String feedId, {
    int? limit,
    int? offset,
  });

  /// Fetches episodes and their parent feeds by episode IDs directly from SQLite.
  /// Converts matched episodes to domain [Track] instances without eagerly loading
  /// all historical episodes across all feeds into heap memory.
  Future<Result<List<Track>>> getTracksForEpisodeIds(List<String> episodeIds);

  /// Fetches the feed ID for a specific episode ID.
  Future<Result<String?>> getFeedIdForEpisode(String episodeId);

  /// Fetches a single feed by ID with its episodes.
  Future<Result<RssFeed?>> getFeedWithEpisodes(String feedId);

  /// Fetches all episode IDs directly from SQLite as a set of strings
  /// without instantiating domain or database row entities.
  Future<Result<Set<String>>> getAllEpisodeIds();

  /// Subscribes to a new RSS feed by parsing its XML URL and caching to DB.
  Future<Result<RssFeed>> addFeed(
    String url, {
    bool autoDownloadEnabled = false,
    bool notificationsEnabled = false,
  });

  /// Unsubscribes/removes a feed and its episodes from DB.
  Future<Result<void>> removeFeed(String feedId);

  /// Refreshes items for a specific feed URL.
  Future<Result<RssFeed>> refreshFeed(String feedId);

  /// Refreshes all subscribed feeds.
  Future<Result<List<RssFeed>>> refreshAllFeeds();

  /// Updates progress or listened status for an episode.
  Future<Result<void>> updateEpisodeProgress({
    required String episodeId,
    required int positionMs,
    required bool isListened,
    bool? isNew,
  });

  /// Downloads one or multiple RSS episodes locally.
  Future<Result<void>> downloadEpisodes(List<RssEpisode> episodes);

  /// Deletes local downloaded audio files for one or multiple RSS episodes.
  Future<Result<void>> deleteEpisodeDownloads(List<RssEpisode> episodes);

  /// Marks one or multiple episodes as played.
  Future<Result<void>> markEpisodesAsPlayed(List<String> episodeIds);

  /// Hides or unhides one or multiple episodes.
  Future<Result<void>> setEpisodesHidden({
    required List<String> episodeIds,
    required bool isHidden,
  });

  /// Updates the saved episode sort option for a feed.
  Future<Result<void>> updateFeedSortOption({
    required String feedId,
    required RssEpisodeSortOption sortBy,
  });

  /// Enables or disables notifications for a specific feed.
  Future<Result<void>> setFeedNotificationsEnabled({
    required String feedId,
    required bool enabled,
  });

  /// Enables or disables auto-downloads for a specific feed.
  Future<Result<void>> setFeedAutoDownloadEnabled({
    required String feedId,
    required bool enabled,
  });

  /// Watches all subscribed RSS feeds and their episodes, emitting on any DB change.
  Stream<List<RssFeed>> watchSubscribedFeeds();

  /// Watches a specific subscribed RSS feed and its episodes by [feedId].
  Stream<RssFeed?> watchFeed(String feedId);
}
