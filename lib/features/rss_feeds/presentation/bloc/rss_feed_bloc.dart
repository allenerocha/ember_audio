// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:ember_audio/features/rss_feeds/domain/entities/rss_feed.dart';
import 'package:ember_audio/features/rss_feeds/domain/repositories/rss_feed_repository.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_event.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:injectable/injectable.dart';

/// BLoC managing RSS podcast feed subscriptions and episode states.
@lazySingleton
class RssFeedBloc extends Bloc<RssFeedEvent, RssFeedState> {
  /// Creates the RSS feed BLoC.
  RssFeedBloc(this._repository) : super(const RssFeedState()) {
    on<RssFeedLoadRequested>(_onLoadRequested);
    on<RssFeedAddRequested>(_onAddRequested);
    on<RssFeedRemoveRequested>(_onRemoveRequested);
    on<RssFeedRefreshRequested>(_onRefreshRequested);
    on<RssFeedEpisodeProgressUpdated>(_onEpisodeProgressUpdated);
    on<RssFeedEpisodesDownloadRequested>(_onEpisodesDownloadRequested);
    on<RssFeedEpisodesDeleteDownloadRequested>(
      _onEpisodesDeleteDownloadRequested,
    );
    on<RssFeedEpisodesMarkPlayedRequested>(_onEpisodesMarkPlayedRequested);
    on<RssFeedEpisodesHideToggled>(_onEpisodesHideToggled);
    on<RssFeedSortOptionUpdated>(_onSortOptionUpdated);
    on<RssFeedNotificationsToggled>(_onNotificationsToggled);
    on<RssFeedAutoDownloadToggled>(_onAutoDownloadToggled);
  }

  final RssFeedRepository _repository;

  Future<void> _onLoadRequested(
    RssFeedLoadRequested event,
    Emitter<RssFeedState> emit,
  ) async {
    emit(state.copyWith(status: RssFeedStatus.loading, errorMessage: null));
    await emit.forEach<List<RssFeed>>(
      _repository.watchSubscribedFeeds(),
      onData: (feeds) => state.copyWith(
        status: RssFeedStatus.loaded,
        feeds: feeds,
        errorMessage: null,
      ),
      onError: (error, stackTrace) => state.copyWith(
        status: RssFeedStatus.failure,
        errorMessage: error.toString(),
      ),
    );
  }

  Future<void> _onAddRequested(
    RssFeedAddRequested event,
    Emitter<RssFeedState> emit,
  ) async {
    emit(state.copyWith(isAdding: true, errorMessage: null));
    final res = await _repository.addFeed(
      event.url,
      autoDownloadEnabled: event.autoDownloadEnabled,
      notificationsEnabled: event.notificationsEnabled,
    );
    await res.fold(
      onFailure: (failure) async {
        emit(state.copyWith(isAdding: false, errorMessage: failure.message));
      },
      onSuccess: (newFeed) async {
        final loadRes = await _repository.getSubscribedFeeds();
        loadRes.fold(
          onFailure: (_) => emit(state.copyWith(isAdding: false)),
          onSuccess: (feeds) => emit(
            state.copyWith(
              status: RssFeedStatus.loaded,
              feeds: feeds,
              isAdding: false,
              errorMessage: null,
            ),
          ),
        );
      },
    );
  }

  Future<void> _onRemoveRequested(
    RssFeedRemoveRequested event,
    Emitter<RssFeedState> emit,
  ) async {
    final res = await _repository.removeFeed(event.feedId);
    await res.fold(
      onFailure: (failure) async {
        emit(state.copyWith(errorMessage: failure.message));
      },
      onSuccess: (_) async {
        final updatedFeeds = state.feeds
            .where((f) => f.id != event.feedId)
            .toList();
        emit(state.copyWith(feeds: updatedFeeds, errorMessage: null));
      },
    );
  }

  Future<void> _onRefreshRequested(
    RssFeedRefreshRequested event,
    Emitter<RssFeedState> emit,
  ) async {
    final targetFeedId = event.feedId;
    if (targetFeedId != null) {
      final updatedRefreshing = Set<String>.from(state.refreshingFeedIds)
        ..add(targetFeedId);
      emit(
        state.copyWith(
          isRefreshing: true,
          refreshingFeedIds: updatedRefreshing,
          errorMessage: null,
        ),
      );

      await _repository.refreshFeed(targetFeedId);

      final remaining = Set<String>.from(state.refreshingFeedIds)
        ..remove(targetFeedId);
      emit(
        state.copyWith(
          isRefreshing: remaining.isNotEmpty,
          refreshingFeedIds: remaining,
        ),
      );
      return;
    }

    // Refresh all feeds concurrently
    var allFeedIds = state.feeds.map((f) => f.id).toSet();
    if (allFeedIds.isEmpty) {
      final feedsRes = await _repository.getSubscribedFeeds();
      feedsRes.fold(
        onFailure: (_) {},
        onSuccess: (feeds) {
          allFeedIds = feeds.map((f) => f.id).toSet();
        },
      );
    }

    if (allFeedIds.isEmpty) {
      emit(state.copyWith(isRefreshing: false, refreshingFeedIds: const {}));
      return;
    }

    final activeRefreshing = Set<String>.from(allFeedIds);
    emit(
      state.copyWith(
        isRefreshing: true,
        refreshingFeedIds: Set<String>.from(activeRefreshing),
        errorMessage: null,
      ),
    );

    await Future.wait(
      allFeedIds.map((feedId) async {
        try {
          await _repository.refreshFeed(feedId);
        } catch (_) {}
        activeRefreshing.remove(feedId);
        emit(
          state.copyWith(
            isRefreshing: activeRefreshing.isNotEmpty,
            refreshingFeedIds: Set<String>.from(activeRefreshing),
          ),
        );
      }),
    );
  }

  Future<void> _onEpisodeProgressUpdated(
    RssFeedEpisodeProgressUpdated event,
    Emitter<RssFeedState> emit,
  ) async {
    await _repository.updateEpisodeProgress(
      episodeId: event.episodeId,
      positionMs: event.positionMs,
      isListened: event.isListened,
    );
  }

  Future<void> _onEpisodesDownloadRequested(
    RssFeedEpisodesDownloadRequested event,
    Emitter<RssFeedState> emit,
  ) async {
    final res = await _repository.downloadEpisodes(event.episodes);
    res.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (_) {},
    );
  }

  Future<void> _onEpisodesDeleteDownloadRequested(
    RssFeedEpisodesDeleteDownloadRequested event,
    Emitter<RssFeedState> emit,
  ) async {
    final res = await _repository.deleteEpisodeDownloads(event.episodes);
    res.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (_) {},
    );
  }

  Future<void> _onEpisodesMarkPlayedRequested(
    RssFeedEpisodesMarkPlayedRequested event,
    Emitter<RssFeedState> emit,
  ) async {
    final res = await _repository.markEpisodesAsPlayed(event.episodeIds);
    res.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (_) {},
    );
  }

  Future<void> _onEpisodesHideToggled(
    RssFeedEpisodesHideToggled event,
    Emitter<RssFeedState> emit,
  ) async {
    final res = await _repository.setEpisodesHidden(
      episodeIds: event.episodeIds,
      isHidden: event.isHidden,
    );
    res.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (_) {},
    );
  }

  Future<void> _onSortOptionUpdated(
    RssFeedSortOptionUpdated event,
    Emitter<RssFeedState> emit,
  ) async {
    final res = await _repository.updateFeedSortOption(
      feedId: event.feedId,
      sortBy: event.sortBy,
    );
    res.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (_) {},
    );
  }

  Future<void> _onNotificationsToggled(
    RssFeedNotificationsToggled event,
    Emitter<RssFeedState> emit,
  ) async {
    bool enabled = event.enabled;
    if (enabled && (Platform.isAndroid || Platform.isIOS)) {
      final status = await FlutterForegroundTask.checkNotificationPermission();
      if (status != NotificationPermission.granted) {
        final requested =
            await FlutterForegroundTask.requestNotificationPermission();
        if (requested != NotificationPermission.granted) {
          enabled = false;
          emit(
            state.copyWith(
              errorMessage:
                  'Notification permission required to receive episode notifications.',
            ),
          );
          return;
        }
      }
    }

    final res = await _repository.setFeedNotificationsEnabled(
      feedId: event.feedId,
      enabled: enabled,
    );
    res.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (_) {},
    );
  }

  Future<void> _onAutoDownloadToggled(
    RssFeedAutoDownloadToggled event,
    Emitter<RssFeedState> emit,
  ) async {
    final res = await _repository.setFeedAutoDownloadEnabled(
      feedId: event.feedId,
      enabled: event.enabled,
    );
    res.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (_) {},
    );
  }
}
