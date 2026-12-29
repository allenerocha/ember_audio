// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:ember_audio/core/database/app_database.dart' as db;
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/failure.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/download_storage_guard.dart';
import 'package:ember_audio/features/remote/data/services/background_http_downloader.dart';
import 'package:ember_audio/features/rss_feeds/data/services/rss_parser_service.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_episode.dart'
    as domain;
import 'package:ember_audio/features/rss_feeds/domain/repositories/rss_feed_repository.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:rxdart/rxdart.dart';

/// Implementation of [RssFeedRepository] backed by Drift DB and [RssParserService].
@LazySingleton(as: RssFeedRepository)
class RssFeedRepositoryImpl implements RssFeedRepository {
  /// Creates the RSS feed repository implementation.
  RssFeedRepositoryImpl(
    this._db,
    this._parser,
    this._downloader, [
    DownloadStorageGuard? storageGuard,
  ]) : _storageGuard = storageGuard ?? DownloadStorageGuard(_db);

  final db.AppDatabase _db;
  final RssParserService _parser;
  final BackgroundHttpDownloader _downloader;
  final DownloadStorageGuard _storageGuard;

  @override
  Future<Result<List<RssFeed>>> getSubscribedFeeds({
    bool includeAllEpisodes = false,
  }) async {
    try {
      final feedRows =
          await (_db.select(_db.rssFeeds)..orderBy([
                (t) => OrderingTerm(
                  expression: t.createdAtMs,
                  mode: OrderingMode.desc,
                ),
              ]))
              .get();

      if (feedRows.isEmpty) {
        return const Success([]);
      }

      // Query aggregate episode counts and new status per feed in a single query
      // instead of eagerly loading all historical episodes across the database.
      final statsQuery = await _db
          .customSelect(
            'SELECT feed_id, COUNT(*) AS ep_count, MAX(is_new) AS has_new FROM rss_episodes GROUP BY feed_id',
          )
          .get();

      final countByFeed = <String, int>{};
      final hasNewByFeed = <String, bool>{};
      for (final row in statsQuery) {
        final fid = row.read<String>('feed_id');
        countByFeed[fid] = row.read<int>('ep_count');
        hasNewByFeed[fid] = (row.read<int?>('has_new') ?? 0) == 1;
      }

      final episodesByFeed = <String, List<domain.RssEpisode>>{};
      if (includeAllEpisodes) {
        final epRows =
            await (_db.select(_db.rssEpisodes)..orderBy([
                  (e) => OrderingTerm(
                    expression: e.pubDateMs,
                    mode: OrderingMode.desc,
                  ),
                ]))
                .get();

        for (final epRow in epRows) {
          episodesByFeed
              .putIfAbsent(epRow.feedId, () => [])
              .add(_mapEpisodeRowToEntity(epRow));
        }
      }

      final resultFeeds = feedRows.map((feedRow) {
        final episodes = episodesByFeed[feedRow.id] ?? const [];
        final totalCount = countByFeed[feedRow.id] ?? episodes.length;
        final hasNew = hasNewByFeed[feedRow.id] ?? episodes.any((e) => e.isNew);

        return RssFeed(
          id: feedRow.id,
          title: feedRow.title,
          url: feedRow.url,
          description: feedRow.description,
          imageUrl: feedRow.imageUrl,
          author: feedRow.author,
          link: feedRow.link,
          lastFetchedAt: feedRow.lastFetchedAtMs != null
              ? DateTime.fromMillisecondsSinceEpoch(
                  feedRow.lastFetchedAtMs!,
                  isUtc: true,
                )
              : null,
          createdAt: DateTime.fromMillisecondsSinceEpoch(
            feedRow.createdAtMs,
            isUtc: true,
          ),
          episodes: episodes,
          episodeCountOverride: totalCount,
          hasNewEpisodesOverride: hasNew,
          sortBy: feedRow.sortBy,
          etag: feedRow.etag,
          lastModified: feedRow.lastModified,
          notificationsEnabled: feedRow.notificationsEnabled,
          autoDownloadEnabled: feedRow.autoDownloadEnabled,
        );
      }).toList();

      return Success(resultFeeds);
    } catch (e) {
      return ErrorResult(
        DatabaseFailure('Failed to fetch subscribed RSS feeds: $e'),
      );
    }
  }

  @override
  Future<Result<List<domain.RssEpisode>>> getEpisodesForFeed(
    String feedId, {
    int? limit,
    int? offset,
  }) async {
    try {
      final query = _db.select(_db.rssEpisodes)
        ..where((e) => e.feedId.equals(feedId))
        ..orderBy([
          (e) => OrderingTerm(expression: e.pubDateMs, mode: OrderingMode.desc),
        ]);
      if (limit != null) {
        query.limit(limit, offset: offset);
      }
      final rows = await query.get();
      return Success(rows.map(_mapEpisodeRowToEntity).toList());
    } catch (e) {
      return ErrorResult(
        DatabaseFailure('Failed to fetch episodes for feed: $e'),
      );
    }
  }

  @override
  Future<Result<List<Track>>> getTracksForEpisodeIds(
    List<String> episodeIds,
  ) async {
    if (episodeIds.isEmpty) return const Success([]);
    try {
      final epRows = await (_db.select(
        _db.rssEpisodes,
      )..where((e) => e.id.isIn(episodeIds))).get();
      if (epRows.isEmpty) return const Success([]);

      final feedIds = epRows.map((e) => e.feedId).toSet().toList();
      final feedRows = await (_db.select(
        _db.rssFeeds,
      )..where((f) => f.id.isIn(feedIds))).get();

      final feedMap = <String, RssFeed>{};
      for (final f in feedRows) {
        feedMap[f.id] = _mapFeedRowToEntity(f);
      }

      final tracks = <Track>[];
      for (final epRow in epRows) {
        final feed = feedMap[epRow.feedId];
        if (feed != null) {
          final ep = _mapEpisodeRowToEntity(epRow);
          tracks.add(ep.toTrack(feed));
        }
      }
      return Success(tracks);
    } catch (e) {
      return ErrorResult(
        DatabaseFailure('Failed to fetch tracks for episode IDs: $e'),
      );
    }
  }

  @override
  Future<Result<String?>> getFeedIdForEpisode(String episodeId) async {
    try {
      final epRow = await (_db.select(
        _db.rssEpisodes,
      )..where((e) => e.id.equals(episodeId))).getSingleOrNull();
      return Success(epRow?.feedId);
    } catch (e) {
      return ErrorResult(
        DatabaseFailure('Failed to fetch feed ID for episode: $e'),
      );
    }
  }

  @override
  Future<Result<RssFeed?>> getFeedWithEpisodes(String feedId) async {
    try {
      final feedRow = await (_db.select(
        _db.rssFeeds,
      )..where((f) => f.id.equals(feedId))).getSingleOrNull();
      if (feedRow == null) return const Success(null);

      final epRows =
          await (_db.select(_db.rssEpisodes)
                ..where((e) => e.feedId.equals(feedId))
                ..orderBy([
                  (e) => OrderingTerm(
                    expression: e.pubDateMs,
                    mode: OrderingMode.desc,
                  ),
                ]))
              .get();

      final episodes = epRows.map(_mapEpisodeRowToEntity).toList();
      final feed = _mapFeedRowToEntity(feedRow, episodes);
      return Success(feed);
    } catch (e) {
      return ErrorResult(
        DatabaseFailure('Failed to fetch feed with episodes: $e'),
      );
    }
  }

  @override
  Future<Result<Set<String>>> getAllEpisodeIds() async {
    try {
      final rows = await (_db.selectOnly(
        _db.rssEpisodes,
      )..addColumns([_db.rssEpisodes.id])).get();
      final ids = rows.map((r) => r.read(_db.rssEpisodes.id)!).toSet();
      return Success(ids);
    } catch (e) {
      return ErrorResult(DatabaseFailure('Failed to fetch episode IDs: $e'));
    }
  }

  RssFeed _mapFeedRowToEntity(
    db.RssFeed feedRow, [
    List<domain.RssEpisode> episodes = const [],
  ]) {
    return RssFeed(
      id: feedRow.id,
      title: feedRow.title,
      url: feedRow.url,
      description: feedRow.description,
      imageUrl: feedRow.imageUrl,
      author: feedRow.author,
      link: feedRow.link,
      lastFetchedAt: feedRow.lastFetchedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(
              feedRow.lastFetchedAtMs!,
              isUtc: true,
            )
          : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        feedRow.createdAtMs,
        isUtc: true,
      ),
      episodes: episodes,
      episodeCountOverride: episodes.length,
      hasNewEpisodesOverride: episodes.any((e) => e.isNew),
      sortBy: feedRow.sortBy,
      etag: feedRow.etag,
      lastModified: feedRow.lastModified,
      notificationsEnabled: feedRow.notificationsEnabled,
      autoDownloadEnabled: feedRow.autoDownloadEnabled,
    );
  }

  @override
  Future<Result<RssFeed>> addFeed(
    String url, {
    bool autoDownloadEnabled = false,
    bool notificationsEnabled = false,
  }) async {
    try {
      final cleanUrl = url.trim();
      final existing = await (_db.select(
        _db.rssFeeds,
      )..where((f) => f.url.equals(cleanUrl))).getSingleOrNull();

      if (existing != null) {
        final feedsRes = await getSubscribedFeeds();
        if (feedsRes is Success<List<RssFeed>>) {
          final feed = feedsRes.value.firstWhere((f) => f.id == existing.id);
          return Success(feed);
        }
      }

      final parsed = await _parser.fetchAndParseFeed(cleanUrl);
      final feedToSave = parsed.feed.copyWith(
        autoDownloadEnabled: autoDownloadEnabled,
        notificationsEnabled: notificationsEnabled,
      );
      await _saveFeedAndEpisodes(feedToSave, parsed.episodes);
      return Success(feedToSave);
    } catch (e) {
      return ErrorResult(NetworkFailure('Failed to add RSS feed: $e'));
    }
  }

  @override
  Future<Result<void>> removeFeed(String feedId) async {
    try {
      await (_db.delete(
        _db.downloadJobs,
      )..where((j) => j.serverId.equals(feedId))).go();
      await (_db.delete(
        _db.rssEpisodes,
      )..where((e) => e.feedId.equals(feedId))).go();
      await (_db.delete(_db.rssFeeds)..where((f) => f.id.equals(feedId))).go();
      return const Success(null);
    } catch (e) {
      return ErrorResult(DatabaseFailure('Failed to delete RSS feed: $e'));
    }
  }

  @override
  Future<Result<RssFeed>> refreshFeed(String feedId) async {
    try {
      final feedRow = await (_db.select(
        _db.rssFeeds,
      )..where((f) => f.id.equals(feedId))).getSingleOrNull();
      if (feedRow == null) {
        return const ErrorResult(DatabaseFailure('Feed not found'));
      }

      final existingEpRows = await (_db.select(
        _db.rssEpisodes,
      )..where((e) => e.feedId.equals(feedId))).get();
      final existingEpIds = existingEpRows.map((e) => e.id).toSet();

      final parsed = await _parser.fetchAndParseFeed(
        feedRow.url,
        etag: feedRow.etag,
        lastModified: feedRow.lastModified,
        existingEpisodeIds: existingEpIds,
        incrementalOnly: false,
      );

      final now = DateTime.now().toUtc().millisecondsSinceEpoch;

      if (parsed.isNotModified) {
        await (_db.update(_db.rssFeeds)..where((f) => f.id.equals(feedId)))
            .write(db.RssFeedsCompanion(lastFetchedAtMs: Value(now)));

        final episodes = existingEpRows.map(_mapEpisodeRowToEntity).toList();
        return Success(
          RssFeed(
            id: feedRow.id,
            title: feedRow.title,
            url: feedRow.url,
            description: feedRow.description,
            imageUrl: feedRow.imageUrl,
            author: feedRow.author,
            link: feedRow.link,
            lastFetchedAt: DateTime.fromMillisecondsSinceEpoch(
              now,
              isUtc: true,
            ),
            createdAt: DateTime.fromMillisecondsSinceEpoch(
              feedRow.createdAtMs,
              isUtc: true,
            ),
            episodes: episodes,
            sortBy: feedRow.sortBy,
            etag: feedRow.etag,
            lastModified: feedRow.lastModified,
            notificationsEnabled: feedRow.notificationsEnabled,
            autoDownloadEnabled: feedRow.autoDownloadEnabled,
          ),
        );
      }

      final updatedFeed = parsed.feed.copyWith(id: feedRow.id);

      await _saveFeedAndEpisodes(
        updatedFeed,
        parsed.episodes.map((e) => e.copyWith(feedId: feedRow.id)).toList(),
      );
      return Success(updatedFeed);
    } catch (e) {
      return ErrorResult(NetworkFailure('Failed to refresh RSS feed: $e'));
    }
  }

  @override
  Future<Result<List<RssFeed>>> refreshAllFeeds() async {
    try {
      final feedRows = await _db.select(_db.rssFeeds).get();
      if (feedRows.isEmpty) {
        return const Success([]);
      }

      // Refresh feeds with throttled concurrency (max 3 workers)
      await _runWithConcurrencyLimit(feedRows, 3, (feedRow) async {
        try {
          final existingEpRows = await (_db.select(
            _db.rssEpisodes,
          )..where((e) => e.feedId.equals(feedRow.id))).get();
          final existingEpIds = existingEpRows.map((e) => e.id).toSet();

          final parsed = await _parser.fetchAndParseFeed(
            feedRow.url,
            etag: feedRow.etag,
            lastModified: feedRow.lastModified,
            existingEpisodeIds: existingEpIds,
            incrementalOnly: false,
          );

          final now = DateTime.now().toUtc().millisecondsSinceEpoch;

          if (parsed.isNotModified) {
            await (_db.update(_db.rssFeeds)
                  ..where((f) => f.id.equals(feedRow.id)))
                .write(db.RssFeedsCompanion(lastFetchedAtMs: Value(now)));
            return;
          }

          final updatedFeed = parsed.feed.copyWith(id: feedRow.id);
          await _saveFeedAndEpisodes(
            updatedFeed,
            parsed.episodes.map((e) => e.copyWith(feedId: feedRow.id)).toList(),
          );
        } catch (_) {}
      });

      return await getSubscribedFeeds();
    } catch (e) {
      return ErrorResult(NetworkFailure('Failed to refresh RSS feeds: $e'));
    }
  }

  static Future<void> _runWithConcurrencyLimit<T>(
    List<T> items,
    int maxConcurrent,
    Future<void> Function(T item) action,
  ) async {
    var index = 0;
    Future<void> worker() async {
      while (index < items.length) {
        final item = items[index++];
        await action(item);
      }
    }

    final workerCount = items.length < maxConcurrent
        ? items.length
        : maxConcurrent;
    final workers = List.generate(workerCount, (_) => worker());
    await Future.wait(workers);
  }

  @override
  Future<Result<void>> updateEpisodeProgress({
    required String episodeId,
    required int positionMs,
    required bool isListened,
    bool? isNew,
  }) async {
    try {
      await (_db.update(
        _db.rssEpisodes,
      )..where((e) => e.id.equals(episodeId))).write(
        db.RssEpisodesCompanion(
          playPositionMs: Value(positionMs),
          isListened: Value(isListened),
          isNew: Value(isNew ?? false),
          lastListenedAtMs: Value(
            DateTime.now().toUtc().millisecondsSinceEpoch,
          ),
        ),
      );

      if (isListened) {
        await _deleteLocalEpisodeFileIfRequested(episodeId);
      }

      return const Success(null);
    } catch (e) {
      return ErrorResult(
        DatabaseFailure('Failed to update episode progress: $e'),
      );
    }
  }

  @override
  Future<Result<void>> downloadEpisodes(
    List<domain.RssEpisode> episodes,
  ) async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      for (final ep in episodes) {
        final safeEpId = ep.id.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
        final targetPath = p.join(
          docs.path,
          'podcasts',
          'rss_ep_$safeEpId.mp3',
        );
        final jobId = 'rss_dl_${ep.id}';
        final now = DateTime.now().toUtc().millisecondsSinceEpoch;

        // Verify storage headroom before starting the podcast download.
        try {
          await _storageGuard.ensureCanDownload(
            targetPath: targetPath,
            jobId: jobId,
          );
        } on InsufficientStorageException catch (e) {
          await _db
              .into(_db.downloadJobs)
              .insertOnConflictUpdate(
                db.DownloadJobsCompanion(
                  id: Value(jobId),
                  serverId: Value(ep.feedId),
                  remotePath: Value(ep.audioUrl),
                  displayName: Value(ep.title),
                  localPath: Value(targetPath),
                  status: const Value(DownloadStatus.failed),
                  progress: const Value(0.0),
                  errorMessage: Value(e.message),
                  createdAtMs: Value(now),
                  updatedAtMs: Value(now),
                ),
              );
          return ErrorResult(StorageFailure(e.message));
        }

        await _db
            .into(_db.downloadJobs)
            .insertOnConflictUpdate(
              db.DownloadJobsCompanion(
                id: Value(jobId),
                serverId: Value(ep.feedId),
                remotePath: Value(ep.audioUrl),
                displayName: Value(ep.title),
                localPath: Value(targetPath),
                status: const Value(DownloadStatus.running),
                progress: const Value(0.0),
                errorMessage: const Value(null),
                createdAtMs: Value(now),
                updatedAtMs: Value(now),
              ),
            );

        final settingsRow = await (_db.select(
          _db.playerSettings,
        )..where((s) => s.id.equals('default'))).getSingleOrNull();
        final requiresWiFi = settingsRow?.downloadOverWifiOnly ?? false;

        bool success;
        try {
          success = await _downloader.downloadToFile(
            jobId: jobId,
            url: ep.audioUrl,
            targetFilePath: targetPath,
            displayName: ep.title,
            requiresWiFi: requiresWiFi,
            storageGuard: _storageGuard,
            onProgress: (progress) {
              _db.update(_db.downloadJobs)
                ..where((j) => j.id.equals(jobId))
                ..write(
                  db.DownloadJobsCompanion(
                    status: const Value(DownloadStatus.running),
                    progress: Value(progress),
                    updatedAtMs: Value(
                      DateTime.now().toUtc().millisecondsSinceEpoch,
                    ),
                  ),
                );
            },
          );
        } on InsufficientStorageException catch (e) {
          await (_db.update(
            _db.downloadJobs,
          )..where((j) => j.id.equals(jobId))).write(
            db.DownloadJobsCompanion(
              status: const Value(DownloadStatus.failed),
              errorMessage: Value(e.message),
              updatedAtMs: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
            ),
          );
          return ErrorResult(StorageFailure(e.message));
        } finally {
          _storageGuard.releaseReservation(jobId);
        }

        if (success || File(targetPath).existsSync()) {
          await (_db.update(_db.rssEpisodes)..where((e) => e.id.equals(ep.id)))
              .write(const db.RssEpisodesCompanion(isDownloaded: Value(true)));
          await (_db.update(
            _db.downloadJobs,
          )..where((j) => j.id.equals(jobId))).write(
            db.DownloadJobsCompanion(
              status: const Value(DownloadStatus.completed),
              progress: const Value(1.0),
              errorMessage: const Value(null),
              updatedAtMs: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
            ),
          );
        } else {
          final currentJob = await (_db.select(
            _db.downloadJobs,
          )..where((j) => j.id.equals(jobId))).getSingleOrNull();
          if (currentJob?.status != DownloadStatus.cancelled) {
            await (_db.update(
              _db.downloadJobs,
            )..where((j) => j.id.equals(jobId))).write(
              db.DownloadJobsCompanion(
                status: const Value(DownloadStatus.failed),
                errorMessage: const Value('Download failed'),
                updatedAtMs: Value(
                  DateTime.now().toUtc().millisecondsSinceEpoch,
                ),
              ),
            );
          }
        }
      }
      return const Success(null);
    } catch (e) {
      if (DownloadStorageGuard.isOutOfSpaceError(e)) {
        return ErrorResult(
          StorageFailure(DownloadStorageGuard.diskFullException(e).message),
        );
      }
      return ErrorResult(DatabaseFailure('Failed to download episode: $e'));
    }
  }

  @override
  Future<Result<void>> deleteEpisodeDownloads(
    List<domain.RssEpisode> episodes,
  ) async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      for (final ep in episodes) {
        final safeEpId = ep.id.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
        final possiblePaths = [
          p.join(docs.path, 'podcasts', 'rss_ep_$safeEpId.mp3'),
          p.join(docs.path, 'podcasts', 'rss_ep_${ep.id}.mp3'),
          p.join(docs.path, 'podcasts', '$safeEpId.mp3'),
          p.join(docs.path, 'podcasts', '${ep.id}.mp3'),
        ];

        for (final path in possiblePaths) {
          final file = File(path);
          if (file.existsSync()) {
            try {
              await file.delete();
            } catch (_) {}
          }
        }

        await (_db.update(_db.rssEpisodes)..where((e) => e.id.equals(ep.id)))
            .write(const db.RssEpisodesCompanion(isDownloaded: Value(false)));

        final jobId = 'rss_dl_${ep.id}';
        await (_db.delete(
          _db.downloadJobs,
        )..where((j) => j.id.equals(jobId))).go();
      }
      return const Success(null);
    } catch (e) {
      return ErrorResult(
        DatabaseFailure('Failed to delete downloaded episode: $e'),
      );
    }
  }

  @override
  Future<Result<void>> markEpisodesAsPlayed(List<String> episodeIds) async {
    try {
      for (final episodeId in episodeIds) {
        final epRow = await (_db.select(
          _db.rssEpisodes,
        )..where((e) => e.id.equals(episodeId))).getSingleOrNull();
        final durationMs = epRow?.durationMs ?? 0;
        await (_db.update(
          _db.rssEpisodes,
        )..where((e) => e.id.equals(episodeId))).write(
          db.RssEpisodesCompanion(
            isListened: const Value(true),
            isNew: const Value(false),
            playPositionMs: Value(durationMs),
            lastListenedAtMs: Value(
              DateTime.now().toUtc().millisecondsSinceEpoch,
            ),
          ),
        );
        await _deleteLocalEpisodeFileIfRequested(episodeId);
      }
      return const Success(null);
    } catch (e) {
      return ErrorResult(
        DatabaseFailure('Failed to mark episodes as played: $e'),
      );
    }
  }

  @override
  Future<Result<void>> setEpisodesHidden({
    required List<String> episodeIds,
    required bool isHidden,
  }) async {
    try {
      for (final episodeId in episodeIds) {
        await (_db.update(_db.rssEpisodes)
              ..where((e) => e.id.equals(episodeId)))
            .write(db.RssEpisodesCompanion(isHidden: Value(isHidden)));
      }
      return const Success(null);
    } catch (e) {
      return ErrorResult(
        DatabaseFailure('Failed to set episode hidden state: $e'),
      );
    }
  }

  @override
  Future<Result<void>> updateFeedSortOption({
    required String feedId,
    required RssEpisodeSortOption sortBy,
  }) async {
    try {
      await (_db.update(_db.rssFeeds)..where((f) => f.id.equals(feedId))).write(
        db.RssFeedsCompanion(sortBy: Value(sortBy)),
      );
      return const Success(null);
    } catch (e) {
      return ErrorResult(
        DatabaseFailure('Failed to update feed sort option: $e'),
      );
    }
  }

  @override
  Future<Result<void>> setFeedNotificationsEnabled({
    required String feedId,
    required bool enabled,
  }) async {
    try {
      await (_db.update(_db.rssFeeds)..where((f) => f.id.equals(feedId))).write(
        db.RssFeedsCompanion(notificationsEnabled: Value(enabled)),
      );
      return const Success(null);
    } catch (e) {
      return ErrorResult(
        DatabaseFailure('Failed to update feed notifications: $e'),
      );
    }
  }

  @override
  Future<Result<void>> setFeedAutoDownloadEnabled({
    required String feedId,
    required bool enabled,
  }) async {
    try {
      await (_db.update(_db.rssFeeds)..where((f) => f.id.equals(feedId))).write(
        db.RssFeedsCompanion(autoDownloadEnabled: Value(enabled)),
      );
      return const Success(null);
    } catch (e) {
      return ErrorResult(
        DatabaseFailure('Failed to update feed auto-download: $e'),
      );
    }
  }

  Future<void> _deleteLocalEpisodeFileIfRequested(String episodeId) async {
    try {
      final settingsRow = await (_db.select(
        _db.playerSettings,
      )..where((s) => s.id.equals('default'))).getSingleOrNull();

      if (settingsRow == null || !settingsRow.deleteCompletedPodcastDownloads) {
        return;
      }

      final docs = await getApplicationDocumentsDirectory();
      final safeEpId = episodeId.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      final possiblePaths = [
        p.join(docs.path, 'podcasts', 'rss_ep_$safeEpId.mp3'),
        p.join(docs.path, 'podcasts', 'rss_ep_$episodeId.mp3'),
        p.join(docs.path, 'podcasts', '$safeEpId.mp3'),
        p.join(docs.path, 'podcasts', '$episodeId.mp3'),
      ];

      for (final path in possiblePaths) {
        final file = File(path);
        if (file.existsSync()) {
          try {
            await file.delete();
          } catch (_) {}
        }
      }

      await (_db.update(_db.rssEpisodes)..where((e) => e.id.equals(episodeId)))
          .write(const db.RssEpisodesCompanion(isDownloaded: Value(false)));
    } catch (_) {}
  }

  Future<void> _saveFeedAndEpisodes(
    RssFeed feed,
    List<domain.RssEpisode> episodes,
  ) async {
    final existing = await (_db.select(
      _db.rssFeeds,
    )..where((f) => f.id.equals(feed.id))).getSingleOrNull();
    final createdAtMs =
        existing?.createdAtMs ?? feed.createdAt.millisecondsSinceEpoch;

    await _db
        .into(_db.rssFeeds)
        .insert(
          db.RssFeedsCompanion.insert(
            id: feed.id,
            title: feed.title,
            url: feed.url,
            description: Value(feed.description),
            imageUrl: Value(feed.imageUrl),
            author: Value(feed.author),
            link: Value(feed.link),
            lastFetchedAtMs: Value(feed.lastFetchedAt?.millisecondsSinceEpoch),
            createdAtMs: createdAtMs,
            etag: Value(feed.etag),
            lastModified: Value(feed.lastModified),
            notificationsEnabled: Value(feed.notificationsEnabled),
            autoDownloadEnabled: Value(feed.autoDownloadEnabled),
          ),
          onConflict: DoUpdate(
            (_) => db.RssFeedsCompanion(
              title: Value(feed.title),
              url: Value(feed.url),
              description: Value(feed.description),
              imageUrl: Value(feed.imageUrl),
              author: Value(feed.author),
              link: Value(feed.link),
              lastFetchedAtMs: Value(
                feed.lastFetchedAt?.millisecondsSinceEpoch,
              ),
              etag: Value(feed.etag),
              lastModified: Value(feed.lastModified),
            ),
          ),
        );

    // Diff-based episode persistence:
    // 1. Fetch existing episodes for this feed to avoid running thousands of SQLite UPSERTs
    final existingEpRows = await (_db.select(
      _db.rssEpisodes,
    )..where((e) => e.feedId.equals(feed.id))).get();
    final existingMap = {for (final e in existingEpRows) e.id: e};

    final newEpisodesToInsert = <domain.RssEpisode>[];
    final existingEpisodesToUpdate = <domain.RssEpisode>[];

    for (final ep in episodes) {
      final existingEp = existingMap[ep.id];
      if (existingEp == null) {
        newEpisodesToInsert.add(ep);
      } else {
        // Check if important remote metadata changed (title, description, duration, artwork, audio)
        final titleChanged = existingEp.title != ep.title;
        final descChanged = existingEp.description != ep.description;
        final durationChanged =
            existingEp.durationMs != ep.durationMs && ep.durationMs > 0;
        final imageChanged =
            ep.imageUrl != null && existingEp.imageUrl != ep.imageUrl;
        final audioChanged = existingEp.audioUrl != ep.audioUrl;

        if (titleChanged ||
            descChanged ||
            durationChanged ||
            imageChanged ||
            audioChanged) {
          existingEpisodesToUpdate.add(ep);
        }
      }
    }

    if (newEpisodesToInsert.isNotEmpty || existingEpisodesToUpdate.isNotEmpty) {
      await _db.batch((batch) {
        for (final ep in newEpisodesToInsert) {
          batch.insert(
            _db.rssEpisodes,
            db.RssEpisodesCompanion.insert(
              id: ep.id,
              feedId: feed.id,
              title: ep.title,
              description: Value(ep.description),
              audioUrl: ep.audioUrl,
              pubDateMs: Value(ep.pubDate?.millisecondsSinceEpoch),
              durationMs: Value(ep.durationMs),
              imageUrl: Value(ep.imageUrl),
              isListened: Value(ep.isListened),
              playPositionMs: Value(ep.playPositionMs),
              isExplicit: Value(ep.isExplicit),
              isNew: Value(ep.isNew),
              isDownloaded: Value(ep.isDownloaded),
              isHidden: Value(ep.isHidden),
              createdAtMs: ep.createdAt.millisecondsSinceEpoch,
            ),
          );
        }

        for (final ep in existingEpisodesToUpdate) {
          batch.update(
            _db.rssEpisodes,
            db.RssEpisodesCompanion(
              title: Value(ep.title),
              description: Value(ep.description),
              audioUrl: Value(ep.audioUrl),
              pubDateMs: Value(ep.pubDate?.millisecondsSinceEpoch),
              durationMs: Value(ep.durationMs),
              imageUrl: Value(ep.imageUrl),
              isExplicit: Value(ep.isExplicit),
            ),
            where: (e) => e.id.equals(ep.id),
          );
        }
      });
    }
  }

  domain.RssEpisode _mapEpisodeRowToEntity(db.RssEpisode row) {
    return domain.RssEpisode(
      id: row.id,
      feedId: row.feedId,
      title: row.title,
      description: row.description,
      audioUrl: row.audioUrl,
      pubDate: row.pubDateMs != null
          ? DateTime.fromMillisecondsSinceEpoch(row.pubDateMs!, isUtc: true)
          : null,
      durationMs: row.durationMs,
      imageUrl: row.imageUrl,
      isListened: row.isListened,
      playPositionMs: row.playPositionMs,
      isExplicit: row.isExplicit,
      isNew: row.isNew,
      isDownloaded: row.isDownloaded,
      isHidden: row.isHidden,
      lastListenedAt: row.lastListenedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(
              row.lastListenedAtMs!,
              isUtc: true,
            )
          : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAtMs,
        isUtc: true,
      ),
    );
  }

  @override
  Stream<List<RssFeed>> watchSubscribedFeeds() {
    // Use tableUpdates instead of .watch() so Drift notifies us of table mutations
    // without executing `SELECT * FROM rss_episodes` or pinning thousands of row objects in memory.
    return _db
        .tableUpdates(
          TableUpdateQuery.allOf([
            TableUpdateQuery.onTable(_db.rssFeeds),
            TableUpdateQuery.onTable(_db.rssEpisodes),
          ]),
        )
        .startWith(const <TableUpdate>{})
        .debounceTime(const Duration(milliseconds: 100))
        .asyncMap((_) async {
          final res = await getSubscribedFeeds();
          return res.fold(
            onFailure: (_) => <RssFeed>[],
            onSuccess: (feeds) => feeds,
          );
        });
  }

  @override
  Stream<RssFeed?> watchFeed(String feedId) {
    final feedStream = (_db.select(
      _db.rssFeeds,
    )..where((f) => f.id.equals(feedId))).watchSingleOrNull();
    final epsStream =
        (_db.select(_db.rssEpisodes)
              ..where((e) => e.feedId.equals(feedId))
              ..orderBy([
                (e) => OrderingTerm(
                  expression: e.pubDateMs,
                  mode: OrderingMode.desc,
                ),
              ]))
            .watch();

    return Rx.combineLatest2(feedStream, epsStream, (feedRow, epRows) {
      if (feedRow == null) return null;
      final episodes = epRows.map(_mapEpisodeRowToEntity).toList();
      return RssFeed(
        id: feedRow.id,
        title: feedRow.title,
        url: feedRow.url,
        description: feedRow.description,
        imageUrl: feedRow.imageUrl,
        author: feedRow.author,
        link: feedRow.link,
        lastFetchedAt: feedRow.lastFetchedAtMs != null
            ? DateTime.fromMillisecondsSinceEpoch(
                feedRow.lastFetchedAtMs!,
                isUtc: true,
              )
            : null,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          feedRow.createdAtMs,
          isUtc: true,
        ),
        episodes: episodes,
        sortBy: feedRow.sortBy,
        etag: feedRow.etag,
        lastModified: feedRow.lastModified,
        notificationsEnabled: feedRow.notificationsEnabled,
        autoDownloadEnabled: feedRow.autoDownloadEnabled,
      );
    }).debounceTime(const Duration(milliseconds: 50));
  }
}
