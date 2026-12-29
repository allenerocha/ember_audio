// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/rss_feeds/domain/entities/rss_feed.dart';
import 'package:equatable/equatable.dart';

/// Status of [RssFeedState].
enum RssFeedStatus {
  /// Initial uninitialized state.
  initial,

  /// Loading feeds from repository or network.
  loading,

  /// Feeds successfully loaded.
  loaded,

  /// Error state.
  failure,
}

/// State emitted by [RssFeedBloc].
class RssFeedState extends Equatable {
  /// Creates RSS feed state.
  const RssFeedState({
    this.status = RssFeedStatus.initial,
    this.feeds = const [],
    this.errorMessage,
    this.isAdding = false,
    this.isRefreshing = false,
    this.refreshingFeedIds = const {},
  });

  /// Current lifecycle status.
  final RssFeedStatus status;

  /// Subscribed podcast feeds.
  final List<RssFeed> feeds;

  /// User-visible error message if present.
  final String? errorMessage;

  /// Whether a new RSS feed subscription request is in progress.
  final bool isAdding;

  /// Whether feeds are actively refreshing.
  final bool isRefreshing;

  /// Specific feed IDs that are actively refreshing (empty means all feeds if isRefreshing is true).
  final Set<String> refreshingFeedIds;

  /// Returns whether a specific feed is currently updating/refreshing.
  bool isFeedUpdating(String feedId) {
    if (!isRefreshing) return false;
    return refreshingFeedIds.contains(feedId);
  }

  /// Copies state with optional overrides.
  RssFeedState copyWith({
    RssFeedStatus? status,
    List<RssFeed>? feeds,
    String? errorMessage,
    bool? isAdding,
    bool? isRefreshing,
    Set<String>? refreshingFeedIds,
  }) {
    return RssFeedState(
      status: status ?? this.status,
      feeds: feeds ?? this.feeds,
      errorMessage: errorMessage,
      isAdding: isAdding ?? this.isAdding,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      refreshingFeedIds: refreshingFeedIds ?? this.refreshingFeedIds,
    );
  }

  @override
  List<Object?> get props => [
    status,
    feeds,
    errorMessage,
    isAdding,
    isRefreshing,
    refreshingFeedIds,
  ];
}
