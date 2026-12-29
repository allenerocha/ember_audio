// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:ember_audio/core/database/app_database.dart' as db;
import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:ember_audio/features/remote/data/services/remote_cache_manager.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Service responsible for automatically offloading downloaded tracks and podcast
/// episodes that have not been played or listened to within the user-configured duration threshold.
@LazySingleton()
class MediaOffloadService {
  /// Creates a media offload service.
  MediaOffloadService(
    this._database, {
    this.remoteCacheManager = const RemoteCacheManager(),
  });

  final db.AppDatabase _database;

  /// Remote cache manager for streamed audio files.
  final RemoteCacheManager remoteCacheManager;

  /// Offloads a single downloaded remote [trackRow] back to a streaming
  /// `remote://` URI if and only if it was downloaded from a remote source.
  ///
  /// Deletes the local downloaded audio file (and any `.tmp` sibling), removes
  /// matching `download_jobs` records, and updates the `tracks` row to
  /// `TrackSource.remote` with `remote://<serverId>/<remotePath>`.
  ///
  /// Returns the updated [db.Track] row if offloaded, or `null` if [trackRow]
  /// is not eligible (e.g., pure local track, already remote, podcast episode,
  /// or unable to resolve a remote server/path).
  static Future<db.Track?> offloadTrackRow(
    db.AppDatabase database,
    db.Track trackRow, {
    String? docsPath,
    db.DownloadJob? knownJob,
  }) async {
    if (trackRow.path.isEmpty ||
        trackRow.path.startsWith('remote://') ||
        trackRow.path.startsWith('http://') ||
        trackRow.path.startsWith('https://') ||
        trackRow.id.startsWith('rss_ep_')) {
      return null;
    }

    final resolvedLocalPath = AppPathResolver.resolve(
      trackRow.path,
      docsPath: docsPath,
    );

    final matchingJobs = knownJob != null
        ? [knownJob]
        : await (database.select(database.downloadJobs)
                ..where(
                  (j) =>
                      j.localPath.equals(trackRow.path) |
                      j.localPath.equals(resolvedLocalPath) |
                      (trackRow.remotePath != null &&
                              trackRow.remotePath!.isNotEmpty
                          ? j.remotePath.equals(trackRow.remotePath!)
                          : const Constant(false)),
                )
                ..orderBy([(j) => OrderingTerm.desc(j.updatedAtMs)]))
              .get();

    final job = matchingJobs.isNotEmpty ? matchingJobs.first : null;
    final remotePath =
        (trackRow.remotePath != null && trackRow.remotePath!.isNotEmpty)
        ? trackRow.remotePath!
        : (job?.remotePath ?? '');

    if (remotePath.isEmpty) {
      return null;
    }

    String? serverId = job?.serverId;
    if (serverId == null || serverId.isEmpty) {
      final servers = await database.select(database.remoteServers).get();
      if (remotePath.startsWith('id:')) {
        final subsonicServers = servers
            .where((s) => s.serverType == ServerType.subsonic)
            .toList();
        if (subsonicServers.length == 1) {
          serverId = subsonicServers.first.id;
        }
      } else if (remotePath.startsWith('item:')) {
        final plexServers = servers
            .where((s) => s.serverType == ServerType.plex)
            .toList();
        if (plexServers.length == 1) {
          serverId = plexServers.first.id;
        }
      } else if (servers.length == 1) {
        serverId = servers.first.id;
      }
    }

    if (serverId == null || serverId.isEmpty) {
      return null;
    }

    final pathsToDelete = <String>{
      resolvedLocalPath,
      trackRow.path,
      if (job != null && job.localPath.isNotEmpty) ...[
        job.localPath,
        AppPathResolver.resolve(job.localPath, docsPath: docsPath),
      ],
    };

    for (final path in pathsToDelete) {
      if (path.isEmpty ||
          path.startsWith('remote://') ||
          path.startsWith('http://') ||
          path.startsWith('https://')) {
        continue;
      }
      final file = File(path);
      if (file.existsSync()) {
        try {
          file.deleteSync();
        } catch (error, stack) {
          CrashlyticsService.recordNonFatal(
            error,
            stack,
            reason: 'Failed to delete offloaded track audio file',
          );
        }
      }
      final tmpFile = File('$path.tmp');
      if (tmpFile.existsSync()) {
        try {
          tmpFile.deleteSync();
        } catch (_) {}
      }
      RemoteCacheManager.invalidateCacheStatus(path);
    }

    final remoteUri = 'remote://$serverId/$remotePath';
    await database.transaction(() async {
      await (database.update(
        database.tracks,
      )..where((t) => t.id.equals(trackRow.id))).write(
        db.TracksCompanion(
          path: Value(remoteUri),
          source: const Value(db.TrackSource.remote),
          remotePath: Value(remotePath),
        ),
      );

      await (database.delete(database.downloadJobs)..where(
            (j) =>
                (j.serverId.equals(serverId!) &
                    j.remotePath.equals(remotePath)) |
                j.localPath.equals(trackRow.path) |
                j.localPath.equals(resolvedLocalPath) |
                (job != null ? j.id.equals(job.id) : const Constant(false)),
          ))
          .go();
    });

    RemoteCacheManager.invalidateCacheStatus(remoteUri);

    return (database.select(
      database.tracks,
    )..where((t) => t.id.equals(trackRow.id))).getSingleOrNull();
  }

  /// Performs the offload maintenance check.
  ///
  /// Checks both downloaded tracks and podcast episodes against the configured
  /// [AutoOffloadDuration] threshold. Returns the total count of media files offloaded.
  Future<int> performOffloadCheck() async {
    try {
      final settingsRow = await (_database.select(
        _database.playerSettings,
      )..where((s) => s.id.equals('default'))).getSingleOrNull();

      if (settingsRow == null ||
          settingsRow.autoOffloadDuration == AutoOffloadDuration.never) {
        return 0;
      }

      final duration = settingsRow.autoOffloadDuration.duration;
      if (duration == null) {
        return 0;
      }

      final now = DateTime.now();
      final cutoff = now.subtract(duration);
      final cutoffMs = cutoff.toUtc().millisecondsSinceEpoch;
      int offloadedCount = 0;

      // 1. Evict expired remote stream cache files
      try {
        await remoteCacheManager.cleanCache(maxAge: duration);
      } catch (error, stack) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'RemoteCacheManager cleanCache failed during offload check',
        );
      }

      // 2. Offload inactive downloaded podcast episodes
      try {
        final downloadedEpisodes = await (_database.select(
          _database.rssEpisodes,
        )..where((e) => e.isDownloaded.equals(true))).get();

        final docs = await getApplicationDocumentsDirectory();

        for (final ep in downloadedEpisodes) {
          int? lastActivityMs = ep.lastListenedAtMs;
          final safeEpId = ep.id.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
          final possiblePaths = [
            p.join(docs.path, 'podcasts', 'rss_ep_$safeEpId.mp3'),
            p.join(docs.path, 'podcasts', 'rss_ep_${ep.id}.mp3'),
            p.join(docs.path, 'podcasts', '$safeEpId.mp3'),
            p.join(docs.path, 'podcasts', '${ep.id}.mp3'),
          ];

          File? existingFile;
          for (final path in possiblePaths) {
            final f = File(path);
            if (f.existsSync()) {
              existingFile = f;
              break;
            }
          }

          if (lastActivityMs == null && existingFile != null) {
            try {
              final stat = existingFile.statSync();
              lastActivityMs = stat.modified.toUtc().millisecondsSinceEpoch;
            } catch (_) {}
          }
          lastActivityMs ??= ep.createdAtMs;

          if (lastActivityMs < cutoffMs) {
            for (final path in possiblePaths) {
              final f = File(path);
              if (f.existsSync()) {
                try {
                  f.deleteSync();
                } catch (error, stack) {
                  CrashlyticsService.recordNonFatal(
                    error,
                    stack,
                    reason: 'Failed to delete offloaded podcast episode file',
                  );
                }
              }
            }

            await (_database.update(
              _database.rssEpisodes,
            )..where((e) => e.id.equals(ep.id))).write(
              const db.RssEpisodesCompanion(isDownloaded: Value(false)),
            );
            offloadedCount++;
          }
        }
      } catch (error, stack) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'Podcast offload check failed in MediaOffloadService',
        );
      }

      // 3. Offload inactive downloaded tracks
      try {
        final docs = await getApplicationDocumentsDirectory();
        final completedJobs =
            await (_database.select(_database.downloadJobs)..where(
                  (j) => j.status.equalsValue(db.DownloadStatus.completed),
                ))
                .get();

        for (final job in completedJobs) {
          final matchingTracks =
              await (_database.select(_database.tracks)..where(
                    (t) =>
                        (t.path.equals(job.localPath) |
                            (job.remotePath.isNotEmpty
                                ? t.remotePath.equals(job.remotePath)
                                : const Constant(false))) &
                        t.deleteAtMs.isNull(),
                  ))
                  .get();

          int? lastActivityMs;
          db.Track? trackRow;
          if (matchingTracks.isNotEmpty) {
            trackRow = matchingTracks.first;
            lastActivityMs = trackRow.lastPlayedAtMs;
          }

          final localFile = File(job.localPath);
          if (lastActivityMs == null && localFile.existsSync()) {
            try {
              lastActivityMs = localFile
                  .statSync()
                  .modified
                  .toUtc()
                  .millisecondsSinceEpoch;
            } catch (_) {}
          }
          lastActivityMs ??= trackRow?.createdAtMs ?? job.updatedAtMs;

          if (lastActivityMs < cutoffMs) {
            if (trackRow != null &&
                trackRow.path == job.localPath &&
                job.remotePath.isNotEmpty) {
              final offloaded = await offloadTrackRow(
                _database,
                trackRow,
                docsPath: docs.path,
                knownJob: job,
              );
              if (offloaded != null) {
                offloadedCount++;
              }
            } else {
              if (localFile.existsSync()) {
                try {
                  localFile.deleteSync();
                } catch (error, stack) {
                  CrashlyticsService.recordNonFatal(
                    error,
                    stack,
                    reason: 'Failed to delete offloaded track audio file',
                  );
                }
              }

              final tmpFile = File('${job.localPath}.tmp');
              if (tmpFile.existsSync()) {
                try {
                  tmpFile.deleteSync();
                } catch (_) {}
              }

              await (_database.delete(
                _database.downloadJobs,
              )..where((j) => j.id.equals(job.id))).go();
              offloadedCount++;
            }
          }
        }

        // Check any remaining tracks that point to local library files with remote paths
        final libraryDir = p.join(docs.path, 'library');
        final localRemoteTracks =
            await (_database.select(_database.tracks)..where(
                  (t) =>
                      (t.source.equalsValue(db.TrackSource.remote) |
                          t.remotePath.isNotNull()) &
                      t.deleteAtMs.isNull(),
                ))
                .get();

        for (final track in localRemoteTracks) {
          if (track.path.startsWith(libraryDir) &&
              track.remotePath != null &&
              track.remotePath!.isNotEmpty) {
            final localFile = File(track.path);
            int? lastActivityMs = track.lastPlayedAtMs;
            if (lastActivityMs == null && localFile.existsSync()) {
              try {
                lastActivityMs = localFile
                    .statSync()
                    .modified
                    .toUtc()
                    .millisecondsSinceEpoch;
              } catch (_) {}
            }
            lastActivityMs ??= track.createdAtMs;

            if (lastActivityMs < cutoffMs) {
              final offloaded = await offloadTrackRow(
                _database,
                track,
                docsPath: docs.path,
              );
              if (offloaded != null) {
                offloadedCount++;
              }
            }
          }
        }
      } catch (error, stack) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'Track offload check failed in MediaOffloadService',
        );
      }

      return offloadedCount;
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'performOffloadCheck failed in MediaOffloadService',
      );
      return 0;
    }
  }
}
