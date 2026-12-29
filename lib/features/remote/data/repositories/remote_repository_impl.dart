// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:rxdart/rxdart.dart';

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/database/app_database.dart' as db;
import 'package:ember_audio/core/database/entity_mappers.dart';
import 'package:ember_audio/core/database/library_fts.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/failure.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/presentation/widgets/artwork_pie.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:ember_audio/core/services/audio_checksum_calculator.dart';
import 'package:ember_audio/core/services/connectivity_service.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/services/download_storage_guard.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:ember_audio/core/utils/locale_collator.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/remote/data/services/background_http_downloader.dart';
import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart';
import 'package:ember_audio/features/remote/data/services/download_progress_service.dart';
import 'package:ember_audio/features/remote/data/services/plex_service.dart';
import 'package:ember_audio/features/remote/data/services/remote_stream_resolver.dart';
import 'package:ember_audio/features/remote/data/services/subsonic_service.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/services/artwork_extractor.dart';
import 'package:ember_audio/core/services/playlist_format_service.dart';
import 'package:ember_audio/features/playlists/data/mood_background_service.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/remote/data/services/remote_audio_tag_prober.dart';
import 'package:ember_audio/features/remote/data/services/remote_cache_manager.dart';
import 'package:ember_audio/features/remote/domain/repositories/remote_repository.dart';
import 'package:dartssh2/dartssh2.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show kReleaseMode, visibleForTesting;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Drift + dartssh2 + HTTP [RemoteRepository] implementation.
@LazySingleton(as: RemoteRepository)
class RemoteRepositoryImpl implements RemoteRepository {
  /// Creates a remote repository.
  RemoteRepositoryImpl(
    this._database,
    this._secureStorage,
    this._libraryRepository,
    this._trackTagRepository,
    this._keepAlive,
    this._backgroundHttp, [
    this._progressService,
    DownloadStorageGuard? storageGuard,
  ]) : _storageGuard = storageGuard ?? DownloadStorageGuard(_database) {
    unawaited(_preloadCredentials());
    ConnectivityService().onConnectivityChanged.listen((_) {
      unawaited(processQueue());
    });
  }

  final db.AppDatabase _database;
  final FlutterSecureStorage _secureStorage;
  final LibraryRepository _libraryRepository;
  final TrackTagRepository _trackTagRepository;
  final DownloadKeepAliveService _keepAlive;
  final BackgroundHttpDownloader _backgroundHttp;
  final DownloadProgressService? _progressService;
  final DownloadStorageGuard _storageGuard;
  final Uuid _uuid = const Uuid();
  final Map<String, String> _credentialCache = {};
  final Set<String> _migratedCredentialIds = {};
  bool _processing = false;
  final Map<String, _ActiveJob> _activeJobs = {};
  final RemoteCacheManager _cacheManager = const RemoteCacheManager();
  final RemoteAudioTagProber _audioTagProber = const RemoteAudioTagProber();

  @override
  Stream<List<RemoteServer>> watchServers() {
    return _database
        .select(_database.remoteServers)
        .watch()
        .map((rows) => rows.map(EntityMappers.remoteServerFromRow).toList());
  }

  @override
  Stream<List<DownloadJob>> watchJobs() {
    final query = _database.select(_database.downloadJobs)
      ..orderBy([(j) => OrderingTerm.desc(j.updatedAtMs)]);
    return query.watch().map(
      (rows) => rows.map(EntityMappers.downloadJobFromRow).toList(),
    );
  }

  @override
  Future<Result<RemoteServer>> saveServer({
    String? id,
    required String name,
    required String host,
    required int port,
    required String username,
    required String password,
    required String remoteRoot,
    ServerType serverType = .sftp,
  }) async {
    try {
      if (name.trim().isEmpty || host.trim().isEmpty) {
        return const ErrorResult(ValidationFailure('Missing required fields'));
      }
      final serverId = id ?? _uuid.v4();
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;
      final companion = db.RemoteServersCompanion.insert(
        id: serverId,
        name: name.trim(),
        host: host.trim(),
        port: Value(port),
        username: username.trim(),
        remoteRoot: Value(remoteRoot.trim().isEmpty ? '/' : remoteRoot.trim()),
        createdAtMs: now,
        serverType: Value(serverType),
      );
      await _database
          .into(_database.remoteServers)
          .insertOnConflictUpdate(companion);
      await _writeCredential(serverId, password, caller: 'saveServer');
      final row = await (_database.select(
        _database.remoteServers,
      )..where((s) => s.id.equals(serverId))).getSingle();
      return Success(EntityMappers.remoteServerFromRow(row));
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'saveServer failed',
      );
      return ErrorResult(RemoteFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> deleteServer(String id) async {
    try {
      await (_database.delete(
        _database.downloadJobs,
      )..where((j) => j.serverId.equals(id))).go();
      await (_database.delete(
        _database.remoteServers,
      )..where((s) => s.id.equals(id))).go();
      await _deleteCredential(id);
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'deleteServer failed for $id',
      );
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  String _friendlyErrorMessage(Object error) {
    if (error is SocketException) {
      final osMsg = error.osError?.message;
      if (osMsg != null && osMsg.isNotEmpty) {
        return 'Connection error: ${error.message} ($osMsg)';
      }
      return 'Connection error: ${error.message}';
    }
    if (error is http.ClientException) {
      final msg = error.message;
      if (msg.isNotEmpty) {
        return 'Connection error: $msg';
      }
      return 'Network connection failed';
    }
    if (error is TimeoutException) {
      return 'Connection timed out';
    }
    if (error is HandshakeException) {
      return 'SSL/TLS connection error: ${error.message}';
    }
    if (error is HttpException) {
      return error.message;
    }
    if (error is FormatException) {
      return error.message;
    }
    if (error is Failure) {
      return error.message;
    }
    var str = error.toString();
    if (str.contains('?')) {
      str = str.replaceAll(RegExp(r'\?[^,\s\)]+'), '');
    }
    return str;
  }

  @override
  Future<Result<void>> testConnection(String serverId) async {
    try {
      final serverRow = await (_database.select(
        _database.remoteServers,
      )..where((s) => s.id.equals(serverId))).getSingleOrNull();
      if (serverRow == null) {
        return const ErrorResult(RemoteFailure('Server not found'));
      }
      final server = EntityMappers.remoteServerFromRow(serverRow);
      final password =
          await _readCredential(serverId, caller: 'testConnection') ?? '';

      if (server.serverType == .subsonic) {
        final ok = await const SubsonicService().ping(server, password);
        return ok
            ? const Success(null)
            : const ErrorResult(
                RemoteFailure(
                  'Subsonic connection failed: Server returned an invalid response',
                ),
              );
      } else if (server.serverType == .plex) {
        final ok = await const PlexService().ping(server, password);
        return ok
            ? const Success(null)
            : const ErrorResult(
                RemoteFailure(
                  'Plex connection failed: Server returned an invalid response',
                ),
              );
      }

      final client = await _connect(serverId);
      client.close();
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'testConnection failed for $serverId',
      );
      return ErrorResult(
        RemoteFailure('Connection failed: ${_friendlyErrorMessage(error)}'),
      );
    }
  }

  @override
  Future<Result<List<RemoteEntry>>> listDirectory(
    String serverId,
    String remotePath,
  ) async {
    try {
      final serverRow = await (_database.select(
        _database.remoteServers,
      )..where((s) => s.id.equals(serverId))).getSingleOrNull();
      if (serverRow == null) {
        return const ErrorResult(RemoteFailure('Server not found'));
      }
      final server = EntityMappers.remoteServerFromRow(serverRow);
      final password =
          await _readCredential(serverId, caller: 'listDirectory') ?? '';

      if (server.serverType == .subsonic) {
        final entries = await const SubsonicService().listEntries(
          server,
          password,
          remotePath,
        );
        return Success(entries);
      } else if (server.serverType == .plex) {
        final entries = await const PlexService().listEntries(
          server,
          password,
          remotePath,
        );
        return Success(entries);
      }

      SSHClient? client;
      try {
        client = await _connect(serverId);
        final sftp = await client.sftp();
        final items = await sftp.listdir(remotePath);
        final entries = <RemoteEntry>[];
        for (final item in items) {
          final name = item.filename;
          if (name == '.' || name == '..') {
            continue;
          }
          final path = remotePath.endsWith('/')
              ? '$remotePath$name'
              : '$remotePath/$name';
          final attrs = item.attr;
          final ext = p.extension(name).replaceFirst('.', '');
          entries.add(
            RemoteEntry(
              name: name,
              path: path,
              isDirectory: attrs.isDirectory,
              size: attrs.size,
              format: attrs.isDirectory ? null : (ext.isNotEmpty ? ext : null),
            ),
          );
        }
        entries.sort((a, b) {
          if (a.isDirectory != b.isDirectory) {
            return a.isDirectory ? -1 : 1;
          }
          return LocaleCollator.current().compareMedia(a.name, b.name);
        });
        return Success(entries);
      } finally {
        client?.close();
      }
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'listDirectory failed for $serverId ($remotePath)',
      );
      return ErrorResult(
        RemoteFailure('Failed to list files: ${_friendlyErrorMessage(error)}'),
      );
    }
  }

  @override
  Future<Result<DownloadJob>> enqueueDownload({
    required String serverId,
    required String remotePath,
    String? displayName,
  }) async {
    try {
      final existingJobs =
          await (_database.select(_database.downloadJobs)
                ..where(
                  (j) =>
                      j.serverId.equals(serverId) &
                      j.remotePath.equals(remotePath),
                )
                ..orderBy([(j) => OrderingTerm.desc(j.updatedAtMs)]))
              .get();

      if (existingJobs.isNotEmpty) {
        final jobRow = existingJobs.first;
        if (jobRow.status == .queued || jobRow.status == .running) {
          // Recover jobs left as "running" after process death / stalled HTTP,
          // and always nudge the queue so re-tapping download can restart work.
          if (jobRow.status == .running &&
              !_activeJobs.containsKey(jobRow.id)) {
            final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
            await (_database.update(
              _database.downloadJobs,
            )..where((j) => j.id.equals(jobRow.id))).write(
              db.DownloadJobsCompanion(
                status: const Value(.queued),
                progress: const Value(0),
                updatedAtMs: Value(nowMs),
                displayName: displayName != null && displayName.isNotEmpty
                    ? Value(displayName)
                    : const Value.absent(),
              ),
            );
          } else if (displayName != null &&
              displayName.isNotEmpty &&
              (jobRow.displayName == null || jobRow.displayName!.isEmpty)) {
            await (_database.update(
              _database.downloadJobs,
            )..where((j) => j.id.equals(jobRow.id))).write(
              db.DownloadJobsCompanion(displayName: Value(displayName)),
            );
          }
          unawaited(processQueue());
          final refreshed = await (_database.select(
            _database.downloadJobs,
          )..where((j) => j.id.equals(jobRow.id))).getSingle();
          return Success(EntityMappers.downloadJobFromRow(refreshed));
        }
        if (jobRow.status == .completed) {
          final matchingTracks =
              await (_database.select(_database.tracks)..where(
                    (t) =>
                        (t.remotePath.equals(remotePath) |
                            t.path.equals(jobRow.localPath)) &
                        t.deleteAtMs.isNull(),
                  ))
                  .get();
          var trackExistsOnDisk = matchingTracks.any(
            (t) => _localFileExists(t.path) && !t.isCorrupted,
          );
          if (!trackExistsOnDisk && _localFileExists(jobRow.localPath)) {
            final jobChecksum = await AudioChecksumCalculator.computeChecksum(
              AppPathResolver.resolve(jobRow.localPath),
            );
            if (jobChecksum != null) {
              final checksumTracks =
                  await (_database.select(_database.tracks)..where(
                        (t) =>
                            t.checksum.equals(jobChecksum) &
                            t.deleteAtMs.isNull(),
                      ))
                      .get();
              trackExistsOnDisk = checksumTracks.any(
                (t) => _localFileExists(t.path) && !t.isCorrupted,
              );
            }
          }
          if (trackExistsOnDisk) {
            // Track is already downloaded and present on disk. Do not re-download.
            return Success(EntityMappers.downloadJobFromRow(jobRow));
          }
        }
        // Failed/cancelled/orphaned where file is missing on disk: drop and re-enqueue.
        await (_database.delete(_database.downloadJobs)..where(
              (j) =>
                  j.serverId.equals(serverId) & j.remotePath.equals(remotePath),
            ))
            .go();
      }

      // Check if track was already downloaded in library even if completed download job was cleared
      final canonicalRemote = db.AppDatabase.canonicalRemotePathKey(remotePath);
      final matchingLocalTracks =
          await (_database.select(_database.tracks)..where(
                (t) =>
                    t.deleteAtMs.isNull() &
                    t.source.equalsValue(TrackSource.local) &
                    (t.remotePath.equals(remotePath) |
                        (canonicalRemote != remotePath
                            ? t.remotePath.like('$canonicalRemote.%')
                            : const Constant(false))),
              ))
              .get();
      final downloadedTrack = matchingLocalTracks
          .where(
            (t) =>
                _isDownloadedLocalTrack(t) &&
                _localFileExists(t.path) &&
                !t.isCorrupted,
          )
          .firstOrNull;

      if (downloadedTrack != null) {
        final now = DateTime.now().toUtc().millisecondsSinceEpoch;
        final id = _uuid.v4();
        await _database
            .into(_database.downloadJobs)
            .insert(
              db.DownloadJobsCompanion.insert(
                id: id,
                serverId: serverId,
                remotePath: remotePath,
                displayName: Value(
                  displayName != null && displayName.isNotEmpty
                      ? displayName
                      : downloadedTrack.title,
                ),
                localPath: downloadedTrack.path,
                status: .completed,
                progress: const Value(1.0),
                createdAtMs: now,
                updatedAtMs: now,
              ),
            );
        final row = await (_database.select(
          _database.downloadJobs,
        )..where((j) => j.id.equals(id))).getSingle();
        return Success(EntityMappers.downloadJobFromRow(row));
      }

      final docs = await getApplicationDocumentsDirectory();
      // Subsonic/Plex remote paths use prefixes like `id:123.mp3` / `item:456.mp3`.
      // Colon (and other reserved chars) are illegal in Windows filenames.
      final fileName = p
          .basename(remotePath)
          .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      final localPath = p.join(docs.path, 'library', fileName);

      // Fail fast before enqueuing when storage is already insufficient.
      try {
        await _storageGuard.ensureCanDownload(targetPath: localPath);
      } on InsufficientStorageException catch (e) {
        return ErrorResult(StorageFailure(e.message));
      }

      final now = DateTime.now().toUtc().millisecondsSinceEpoch;
      final id = _uuid.v4();
      await _database
          .into(_database.downloadJobs)
          .insert(
            db.DownloadJobsCompanion.insert(
              id: id,
              serverId: serverId,
              remotePath: remotePath,
              displayName: Value(
                displayName != null && displayName.isNotEmpty
                    ? displayName
                    : null,
              ),
              localPath: localPath,
              status: .queued,
              createdAtMs: now,
              updatedAtMs: now,
            ),
          );
      final row = await (_database.select(
        _database.downloadJobs,
      )..where((j) => j.id.equals(id))).getSingle();
      unawaited(processQueue());
      return Success(EntityMappers.downloadJobFromRow(row));
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'enqueueDownload failed for $serverId ($remotePath)',
      );
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> cancelDownload(String jobId) async {
    try {
      final active = _activeJobs.remove(jobId);
      active?.dispose();
      unawaited(_progressService?.endProgress(id: jobId));
      unawaited(_backgroundHttp.cancel(jobId));
      unawaited(_syncKeepAlive());

      await (_database.update(
        _database.downloadJobs,
      )..where((j) => j.id.equals(jobId))).write(
        db.DownloadJobsCompanion(
          status: const Value(.cancelled),
          updatedAtMs: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
        ),
      );
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'cancelDownload failed for $jobId',
      );
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> retryDownload(String jobId) async {
    try {
      final jobRow = await (_database.select(
        _database.downloadJobs,
      )..where((j) => j.id.equals(jobId))).getSingleOrNull();
      try {
        await _storageGuard.ensureCanDownload(targetPath: jobRow?.localPath);
      } on InsufficientStorageException catch (e) {
        return ErrorResult(StorageFailure(e.message));
      }

      await (_database.update(
        _database.downloadJobs,
      )..where((j) => j.id.equals(jobId))).write(
        db.DownloadJobsCompanion(
          status: const Value(.queued),
          progress: const Value(0),
          errorMessage: const Value(null),
          updatedAtMs: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
        ),
      );
      unawaited(processQueue());
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'retryDownload failed for $jobId',
      );
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<Track>> addToLibrary({
    required String serverId,
    required RemoteEntry entry,
    Map<String, dynamic>? preloadedMetadata,
  }) async {
    try {
      if (entry.isDirectory) {
        final listRes = await listDirectory(serverId, entry.path);
        Track? lastAdded;
        await listRes.fold(
          onFailure: (_) async {},
          onSuccess: (children) async {
            for (final child in children) {
              final res = await addToLibrary(serverId: serverId, entry: child);
              res.fold(
                onFailure: (_) {},
                onSuccess: (t) {
                  lastAdded = t;
                },
              );
            }
          },
        );
        if (lastAdded != null) {
          return Success(lastAdded!);
        }
        return const ErrorResult(
          DatabaseFailure('No playable tracks in directory'),
        );
      }

      // Check if this remote track is already in the library (either streaming or downloaded)
      final prefix = 'remote://$serverId/';
      final remoteUri = '$prefix${entry.path}';

      final existingTracks =
          await (_database.select(_database.tracks)..where(
                (t) =>
                    t.deleteAtMs.isNull() &
                    (t.path.equals(remoteUri) |
                        (t.remotePath.equals(entry.path) &
                            (t.path.like('$prefix%') |
                                t.source.equalsValue(TrackSource.remote)))),
              ))
              .get();

      if (existingTracks.isNotEmpty) {
        final existingTrack = existingTracks.first;
        if (preloadedMetadata != null) {
          final rawTagsMap = preloadedMetadata['rawTags'];
          if (rawTagsMap is Map && rawTagsMap.isNotEmpty) {
            final rawTags = rawTagsMap.map(
              (k, v) => MapEntry(k.toString(), v.toString()),
            );
            unawaited(
              _trackTagRepository.upsertTags(existingTrack.id, rawTags),
            );
          }
        }
        return Success(EntityMappers.trackFromRow(existingTrack));
      }

      final completedJobs =
          await (_database.select(_database.downloadJobs)..where(
                (j) =>
                    j.serverId.equals(serverId) &
                    j.remotePath.equals(entry.path) &
                    j.status.equalsValue(DownloadStatus.completed),
              ))
              .get();

      for (final job in completedJobs) {
        final matchingTrack =
            await (_database.select(_database.tracks)..where(
                  (t) =>
                      t.deleteAtMs.isNull() &
                      (t.path.equals(job.localPath) |
                          t.remotePath.equals(entry.path)),
                ))
                .getSingleOrNull();
        if (matchingTrack != null && _localFileExists(matchingTrack.path)) {
          return Success(EntityMappers.trackFromRow(matchingTrack));
        }
      }

      final canonicalEntryPath = db.AppDatabase.canonicalRemotePathKey(
        entry.path,
      );
      final localTracksWithRemotePath =
          await (_database.select(_database.tracks)..where(
                (t) =>
                    t.deleteAtMs.isNull() &
                    t.source.equalsValue(TrackSource.local) &
                    (t.remotePath.equals(entry.path) |
                        (canonicalEntryPath != entry.path
                            ? t.remotePath.like('$canonicalEntryPath.%')
                            : const Constant(false))),
              ))
              .get();
      for (final lt in localTracksWithRemotePath) {
        if (_isDownloadedLocalTrack(lt) && _localFileExists(lt.path)) {
          return Success(EntityMappers.trackFromRow(lt));
        }
      }

      final now = DateTime.now().toUtc().millisecondsSinceEpoch;
      final rawExt = p.extension(entry.path).replaceAll('.', '').toLowerCase();
      var format = rawExt.isNotEmpty ? rawExt : 'mp3';

      var cleanTitle = entry.name.trim();
      if (cleanTitle.isEmpty ||
          cleanTitle.startsWith('id:') ||
          cleanTitle.startsWith('item:')) {
        final fileName = p.basename(entry.path);
        cleanTitle = p.basenameWithoutExtension(fileName);
      }

      final id = _uuid.v4();

      // Build minimal track first so it can be saved even if metadata fetch fails.
      var track = Track(
        id: id,
        path: 'remote://$serverId/${entry.path}',
        title: cleanTitle,
        artist: 'Unknown Artist',
        album: 'Unknown Album',
        durationMs: 0,
        format: format,
        source: .remote,
        remotePath: entry.path,
        createdAt: DateTime.fromMillisecondsSinceEpoch(now, isUtc: true),
        isExplicit: false,
      );

      // For Subsonic/OpenSubsonic/Navidrome servers, enrich with full metadata
      // from the getSong.view API or search3 before persisting.
      final serverRow = await (_database.select(
        _database.remoteServers,
      )..where((s) => s.id.equals(serverId))).getSingleOrNull();

      String? subsonicArtistId;
      String? plexArtistThumb;
      String? plexArtistId;
      String? artistName;

      if (serverRow != null) {
        final server = EntityMappers.remoteServerFromRow(serverRow);
        if (server.serverType == .subsonic) {
          final password =
              await _readCredential(
                serverId,
                caller: 'addToLibrary.subsonic',
              ) ??
              '';
          final meta =
              preloadedMetadata ??
              await const SubsonicService().getSongMetadata(
                server,
                password,
                entry.path,
              );

          if (meta != null) {
            final metaFormat = (meta['suffix'] as String?)?.toLowerCase();
            if (metaFormat != null && metaFormat.isNotEmpty) {
              format = metaFormat;
            }

            subsonicArtistId = meta['artistId'] as String?;
            artistName = (meta['artist'] as String?) ?? cleanTitle;

            // Download and cache cover art to a local file so all existing
            // File-based artwork rendering widgets work without changes.
            String? localArtworkPath;
            final coverArtId = meta['coverArtId'] as String?;
            if (meta['hasCoverArt'] == true &&
                coverArtId != null &&
                coverArtId.isNotEmpty) {
              final artworkUrl = const SubsonicService().buildCoverArtUrl(
                server,
                password,
                coverArtId,
              );
              localArtworkPath = await _downloadAndCacheCoverArt(artworkUrl);
            }

            track = Track(
              id: id,
              path: 'remote://$serverId/${entry.path}',
              title: (meta['title'] as String?) ?? cleanTitle,
              artist: (meta['trackArtist'] as String?) ?? artistName,
              album: (meta['album'] as String?) ?? 'Unknown Album',
              albumArtist: (meta['albumArtist'] as String?) ?? artistName,
              artistNames: (meta['artistNames'] as List<String>?) ?? const [],
              albumArtistNames:
                  (meta['albumArtistNames'] as List<String>?) ?? const [],
              durationMs: (meta['durationMs'] as int?) ?? 0,
              format: format,
              source: .remote,
              remotePath: entry.path,
              createdAt: DateTime.fromMillisecondsSinceEpoch(now, isUtc: true),
              isExplicit: (meta['isExplicit'] as bool?) ?? false,
              trackNumber: meta['trackNumber'] as int?,
              discNumber: meta['discNumber'] as int?,
              year: meta['year'] as int?,
              bitrate: meta['bitrate'] as int?,
              sampleRate: meta['sampleRate'] as int?,
              genres: (meta['genres'] as List<String>?) ?? const [],
              musicBrainzId: meta['mbzRecordingId'] as String?,
              artistMusicBrainzId: meta['mbzArtistId'] as String?,
              albumMusicBrainzId: meta['mbzAlbumId'] as String?,
              albumArtistMusicBrainzId: meta['mbzAlbumArtistId'] as String?,
              artworkPath: localArtworkPath,
              mediumArtworkPath: localArtworkPath,
              playCount: (meta['playCount'] as int?) ?? 0,
            );

            final rawTagsMap = meta['rawTags'];
            if (rawTagsMap is Map && rawTagsMap.isNotEmpty) {
              final rawTags = rawTagsMap.map(
                (k, v) => MapEntry(k.toString(), v.toString()),
              );
              unawaited(_trackTagRepository.upsertTags(id, rawTags));
            }
          }
        } else if (server.serverType == .plex) {
          final token =
              await _readCredential(serverId, caller: 'addToLibrary.plex') ??
              '';
          final meta =
              preloadedMetadata ??
              await const PlexService().getSongMetadata(
                server,
                token,
                entry.path,
              );
          if (meta != null) {
            artistName = (meta['artist'] as String?) ?? cleanTitle;
            plexArtistThumb = meta['artistThumb'] as String?;
            plexArtistId = meta['artistId'] as String?;
            final metaFormat = (meta['format'] as String?)?.toLowerCase();
            if (metaFormat != null && metaFormat.isNotEmpty) {
              format = metaFormat;
            }

            String? localArtworkPath;
            final thumbPath = meta['thumb'] as String?;
            if (thumbPath != null && thumbPath.isNotEmpty) {
              final artworkUrl = const PlexService().buildCoverArtUrl(
                server,
                token,
                thumbPath,
              );
              localArtworkPath = await _downloadAndCacheCoverArt(artworkUrl);
            }

            track = Track(
              id: id,
              path: 'remote://$serverId/${entry.path}',
              title: (meta['title'] as String?) ?? cleanTitle,
              artist: (meta['trackArtist'] as String?) ?? artistName,
              album: (meta['album'] as String?) ?? 'Unknown Album',
              albumArtist: (meta['albumArtist'] as String?) ?? artistName,
              durationMs: (meta['durationMs'] as int?) ?? 0,
              format: format,
              source: .remote,
              remotePath: entry.path,
              createdAt: DateTime.fromMillisecondsSinceEpoch(now, isUtc: true),
              isExplicit: (meta['isExplicit'] as bool?) ?? false,
              trackNumber: meta['trackNumber'] as int?,
              discNumber: meta['discNumber'] as int?,
              year: meta['year'] as int?,
              artworkPath: localArtworkPath,
              mediumArtworkPath: localArtworkPath,
              genres: (meta['genres'] as List<String>?) ?? const [],
              musicBrainzId: meta['mbzRecordingId'] as String?,
              artistMusicBrainzId: meta['mbzArtistId'] as String?,
              albumMusicBrainzId: meta['mbzAlbumId'] as String?,
            );

            final rawTagsMap = meta['rawTags'];
            if (rawTagsMap is Map && rawTagsMap.isNotEmpty) {
              final rawTags = rawTagsMap.map(
                (k, v) => MapEntry(k.toString(), v.toString()),
              );
              unawaited(_trackTagRepository.upsertTags(id, rawTags));
            }
          }
        }
      }

      final result = await _libraryRepository.upsertTrack(track);

      // Trigger back artwork extraction asynchronously for remote track
      unawaited(resolveRemoteBackArtwork(track));

      if (serverRow != null &&
          artistName != null &&
          artistName.isNotEmpty &&
          artistName != 'Unknown Artist') {
        final server = EntityMappers.remoteServerFromRow(serverRow);
        if (server.serverType == .subsonic) {
          final password =
              await _readCredential(
                serverId,
                caller: 'addToLibrary.subsonicArtist',
              ) ??
              '';
          final remoteIds =
              (preloadedMetadata?['artistRemoteIds'] as Map<String, String>?) ??
              const {};
          final artistsToProcess = <String, String>{};
          if (subsonicArtistId != null && subsonicArtistId.isNotEmpty) {
            artistsToProcess[artistName] = subsonicArtistId;
          }
          remoteIds.forEach((name, rId) {
            artistsToProcess[name] = rId;
          });
          for (final entry in artistsToProcess.entries) {
            await _processSubsonicArtistArtwork(
              server: server,
              password: password,
              artistName: entry.key,
              subsonicArtistId: entry.value,
            );
            await _processSubsonicArtistBio(
              server: server,
              password: password,
              artistName: entry.key,
              subsonicArtistId: entry.value,
            );
          }
        } else if (server.serverType == .plex) {
          final token =
              await _readCredential(
                serverId,
                caller: 'addToLibrary.plexArtist',
              ) ??
              '';
          if (plexArtistThumb != null && plexArtistThumb.isNotEmpty) {
            await _processPlexArtistArtwork(
              server: server,
              token: token,
              artistName: artistName,
              artistThumb: plexArtistThumb,
            );
          }
          await _processPlexArtistBio(
            server: server,
            token: token,
            artistName: artistName,
            plexArtistId: plexArtistId,
          );
        }
      }

      return result;
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'addToLibrary failed for $serverId (${entry.path})',
      );
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  bool _isDownloadedLocalTrack(db.Track row) {
    return row.source == TrackSource.local &&
        !row.path.startsWith('remote://') &&
        !row.path.startsWith('http://') &&
        !row.path.startsWith('https://');
  }

  bool _localFileExists(String path) {
    if (path.isEmpty ||
        path.startsWith('remote://') ||
        path.startsWith('http://') ||
        path.startsWith('https://')) {
      return false;
    }
    try {
      final resolved = AppPathResolver.resolve(path);
      return File(resolved).existsSync();
    } catch (_) {
      return false;
    }
  }

  bool _remotePathMatchesServerType(String remotePath, ServerType serverType) {
    switch (serverType) {
      case ServerType.subsonic:
        return remotePath.startsWith('id:');
      case ServerType.plex:
        return remotePath.startsWith('item:');
      case ServerType.sftp:
        return !remotePath.startsWith('id:') && !remotePath.startsWith('item:');
    }
  }

  bool _localTrackMatchesServer({
    required db.Track track,
    required ServerType? serverType,
    required Set<String> serverJobRemotePaths,
    required Set<String> serverJobLocalPaths,
    required Set<String> otherServerRemotePaths,
  }) {
    final rPath = track.remotePath?.trim();
    if (rPath == null || rPath.isEmpty) return false;
    if (serverJobRemotePaths.contains(rPath) ||
        serverJobLocalPaths.contains(track.path)) {
      return true;
    }
    if (otherServerRemotePaths.contains(rPath)) {
      return false;
    }
    if (serverType != null) {
      return _remotePathMatchesServerType(rPath, serverType);
    }
    return true;
  }

  @override
  Stream<Set<String>> watchLibraryRemotePaths(String serverId) {
    final prefix = 'remote://$serverId/';
    final tracksStream =
        (_database.select(_database.tracks)..where(
              (t) =>
                  t.deleteAtMs.isNull() &
                  (t.path.like('$prefix%') | t.remotePath.isNotNull()),
            ))
            .watch();
    final jobsStream = _database.select(_database.downloadJobs).watch();
    final serverStream = (_database.select(
      _database.remoteServers,
    )..where((s) => s.id.equals(serverId))).watchSingleOrNull();

    return Rx.combineLatest3(tracksStream, jobsStream, serverStream, (
      List<db.Track> trackRows,
      List<db.DownloadJob> allJobs,
      db.RemoteServer? serverRow,
    ) {
      final serverJobs = <db.DownloadJob>[];
      final serverJobRemotePaths = <String>{};
      final serverJobLocalPaths = <String>{};
      final otherServerRemotePaths = <String>{};
      for (final job in allJobs) {
        if (job.status != DownloadStatus.completed) continue;
        if (job.serverId == serverId) {
          serverJobs.add(job);
          serverJobRemotePaths.add(job.remotePath);
          serverJobLocalPaths.add(job.localPath);
        } else {
          otherServerRemotePaths.add(job.remotePath);
        }
      }

      final paths = <String>{};
      for (final row in trackRows) {
        if (row.path.startsWith(prefix)) {
          paths.add(row.remotePath ?? row.path.replaceFirst(prefix, ''));
        } else if (_isDownloadedLocalTrack(row) &&
            row.remotePath != null &&
            _localFileExists(row.path) &&
            _localTrackMatchesServer(
              track: row,
              serverType: serverRow?.serverType,
              serverJobRemotePaths: serverJobRemotePaths,
              serverJobLocalPaths: serverJobLocalPaths,
              otherServerRemotePaths: otherServerRemotePaths,
            )) {
          paths.add(row.remotePath!);
        }
      }
      for (final job in serverJobs) {
        final hasTrack = trackRows.any(
          (t) => t.path == job.localPath || t.remotePath == job.remotePath,
        );
        if (hasTrack || _localFileExists(job.localPath)) {
          paths.add(job.remotePath);
        }
      }
      return paths;
    }).distinct();
  }

  @override
  Stream<Set<String>> watchDownloadedRemotePaths(String serverId) {
    final jobsStream = (_database.select(
      _database.downloadJobs,
    )..where((j) => j.status.equalsValue(DownloadStatus.completed))).watch();
    final tracksStream =
        (_database.select(_database.tracks)..where(
              (t) =>
                  t.deleteAtMs.isNull() &
                  t.remotePath.isNotNull() &
                  t.source.equalsValue(TrackSource.local),
            ))
            .watch();
    final serverStream = (_database.select(
      _database.remoteServers,
    )..where((s) => s.id.equals(serverId))).watchSingleOrNull();

    return Rx.combineLatest3(jobsStream, tracksStream, serverStream, (
      List<db.DownloadJob> allCompletedJobs,
      List<db.Track> trackRows,
      db.RemoteServer? serverRow,
    ) {
      final serverJobs = <db.DownloadJob>[];
      final serverJobRemotePaths = <String>{};
      final serverJobLocalPaths = <String>{};
      final otherServerRemotePaths = <String>{};
      for (final job in allCompletedJobs) {
        if (job.serverId == serverId) {
          serverJobs.add(job);
          serverJobRemotePaths.add(job.remotePath);
          serverJobLocalPaths.add(job.localPath);
        } else {
          otherServerRemotePaths.add(job.remotePath);
        }
      }

      final paths = <String>{};
      for (final job in serverJobs) {
        final hasTrack = trackRows.any(
          (t) => t.path == job.localPath || t.remotePath == job.remotePath,
        );
        if (hasTrack || _localFileExists(job.localPath)) {
          paths.add(job.remotePath);
        }
      }
      for (final track in trackRows) {
        if (_isDownloadedLocalTrack(track) &&
            track.remotePath != null &&
            _localFileExists(track.path) &&
            _localTrackMatchesServer(
              track: track,
              serverType: serverRow?.serverType,
              serverJobRemotePaths: serverJobRemotePaths,
              serverJobLocalPaths: serverJobLocalPaths,
              otherServerRemotePaths: otherServerRemotePaths,
            )) {
          paths.add(track.remotePath!);
        }
      }
      return paths;
    }).distinct();
  }

  @override
  Future<Set<String>> getExistingRemotePaths(String serverId) async {
    final prefix = 'remote://$serverId/';
    final tracks =
        await (_database.select(_database.tracks)..where(
              (t) =>
                  t.deleteAtMs.isNull() &
                  (t.path.like('$prefix%') | t.remotePath.isNotNull()),
            ))
            .get();
    final allJobs = await (_database.select(
      _database.downloadJobs,
    )..where((j) => j.status.equalsValue(DownloadStatus.completed))).get();
    final serverRow = await (_database.select(
      _database.remoteServers,
    )..where((s) => s.id.equals(serverId))).getSingleOrNull();

    final serverJobs = <db.DownloadJob>[];
    final serverJobRemotePaths = <String>{};
    final serverJobLocalPaths = <String>{};
    final otherServerRemotePaths = <String>{};
    for (final job in allJobs) {
      if (job.serverId == serverId) {
        serverJobs.add(job);
        serverJobRemotePaths.add(job.remotePath);
        serverJobLocalPaths.add(job.localPath);
      } else {
        otherServerRemotePaths.add(job.remotePath);
      }
    }

    final paths = <String>{};
    for (final row in tracks) {
      if (row.path.startsWith(prefix)) {
        paths.add(row.remotePath ?? row.path.replaceFirst(prefix, ''));
      } else if (_isDownloadedLocalTrack(row) &&
          row.remotePath != null &&
          _localFileExists(row.path) &&
          _localTrackMatchesServer(
            track: row,
            serverType: serverRow?.serverType,
            serverJobRemotePaths: serverJobRemotePaths,
            serverJobLocalPaths: serverJobLocalPaths,
            otherServerRemotePaths: otherServerRemotePaths,
          )) {
        paths.add(row.remotePath!);
      }
    }
    for (final job in serverJobs) {
      final hasTrack = tracks.any(
        (t) => t.path == job.localPath || t.remotePath == job.remotePath,
      );
      if (hasTrack || _localFileExists(job.localPath)) {
        paths.add(job.remotePath);
      }
    }
    return paths;
  }

  Future<void> _runConcurrent<T>(
    List<T> items,
    int concurrency,
    Future<void> Function(T item) worker, {
    bool Function()? isCancelled,
  }) async {
    if (items.isEmpty) return;
    final effectiveConcurrency = concurrency.clamp(1, items.length);
    var index = 0;

    Future<void> runWorker() async {
      while (true) {
        if (isCancelled?.call() == true) return;
        if (index >= items.length) return;
        final item = items[index++];
        try {
          await worker(item);
        } catch (error, stack) {
          CrashlyticsService.recordNonFatal(
            error,
            stack,
            reason: 'Worker failed in runConcurrent',
          );
        }
      }
    }

    final workers = List.generate(effectiveConcurrency, (_) => runWorker());

    await Future.wait(workers);
  }

  @override
  Future<Result<int>> importServerTracks(
    String serverId, {
    void Function(
      int processed,
      int total,
      String phase,
      String? error, {
      String? currentTrack,
      String? completedTrack,
      String? failedTrack,
    })?
    onProgress,
    bool Function()? isCancelled,
    int? maxConcurrent,
  }) async {
    try {
      final serverRow = await (_database.select(
        _database.remoteServers,
      )..where((s) => s.id.equals(serverId))).getSingleOrNull();

      if (serverRow == null) {
        return const ErrorResult(RemoteFailure('Server not found'));
      }

      final server = EntityMappers.remoteServerFromRow(serverRow);
      final credential =
          await _readCredential(serverId, caller: 'importServerTracks') ?? '';
      final existingPaths = await getExistingRemotePaths(serverId);
      int importedCount = 0;

      var effectiveMaxConcurrent = 2;
      try {
        final settings = await (_database.select(
          _database.playerSettings,
        )..where((s) => s.id.equals('default'))).getSingleOrNull();
        if (settings != null && settings.maxConcurrentDownloads > 0) {
          effectiveMaxConcurrent = settings.maxConcurrentDownloads;
        }
      } catch (_) {}

      if (maxConcurrent != null && maxConcurrent > 0) {
        effectiveMaxConcurrent = maxConcurrent;
      }

      if (server.serverType == ServerType.plex) {
        onProgress?.call(0, 0, 'Connecting to Plex server...', null);
        final fetchResult = await const PlexService()
            .getAllTracksWithMetadataWithStatus(
              server,
              credential,
              onProgress: (fetched, status) {
                onProgress?.call(0, 0, status, null);
              },
            );
        final rawSongs = fetchResult.tracks;
        if (isCancelled?.call() == true) {
          onProgress?.call(0, rawSongs.length, 'Import cancelled', null);
          return const Success(0);
        }
        if (!fetchResult.isComplete) {
          final reason =
              fetchResult.error ?? 'Connection interrupted while syncing Plex';
          onProgress?.call(0, rawSongs.length, 'Sync interrupted', reason);
          return ErrorResult(
            RemoteFailure(
              'Plex sync did not complete ($reason). Existing library preserved.',
            ),
          );
        }

        final total = rawSongs.length;
        onProgress?.call(
          0,
          total,
          'Preparing $total tracks from Plex...',
          null,
        );

        final prefix = 'remote://$serverId/';
        final existingRows = await (_database.select(
          _database.tracks,
        )..where((t) => t.path.like('$prefix%'))).get();

        // Also load already-downloaded local Plex tracks so re-syncing does not
        // recreate duplicate remote:// rows for downloaded tracks.
        final downloadedLocalRows =
            await (_database.select(_database.tracks)..where(
                  (t) =>
                      t.deleteAtMs.isNull() &
                      t.source.equalsValue(TrackSource.local) &
                      t.remotePath.like('item:%') &
                      t.path.like('remote://%').not(),
                ))
                .get();
        final plexServerCount =
            (await (_database.select(_database.remoteServers)
                      ..where((s) => s.serverType.equalsValue(ServerType.plex)))
                    .get())
                .length;

        final downloadedByRemotePath = <String, db.Track>{};
        final downloadedByCanonicalKey = <String, db.Track>{};
        for (final row in downloadedLocalRows) {
          final rPath = row.remotePath?.trim();
          if (rPath == null || rPath.isEmpty) continue;
          downloadedByRemotePath.putIfAbsent(rPath, () => row);
          downloadedByCanonicalKey.putIfAbsent(
            db.AppDatabase.canonicalRemotePathKey(rPath),
            () => row,
          );
        }

        final remotePathToExisting = <String, db.Track>{};
        final remoteRowsByCanonicalKey = <String, List<db.Track>>{};
        for (final row in existingRows) {
          final rPath =
              row.remotePath ??
              (row.path.startsWith(prefix)
                  ? row.path.replaceFirst(prefix, '')
                  : null);
          if (rPath != null) {
            final prev = remotePathToExisting[rPath];
            if (prev == null ||
                (prev.deleteAtMs != null && row.deleteAtMs == null)) {
              remotePathToExisting[rPath] = row;
            }
            final canonical = db.AppDatabase.canonicalRemotePathKey(rPath);
            (remoteRowsByCanonicalKey[canonical] ??= []).add(row);
          }
        }

        final tracksToBatch = <Track>[];
        final tagsToBatch = <String, Map<String, String>>{};
        final seenRemotePaths = <String>{};
        final duplicateRemoteMerges =
            <({String localTrackId, String remoteTrackId})>[];
        final backgroundArtworks = <({String artworkUrl, String albumId})>[];
        final coverArtUrlByKey = <String, String>{};
        final plexArtistThumbs = <String, String>{};
        final remoteAlbumIdToTrackIds = <String, Set<String>>{};
        final now = DateTime.now().toUtc().millisecondsSinceEpoch;
        var syncedDownloadedCount = 0;

        for (final meta in rawSongs) {
          if (isCancelled?.call() == true) break;
          final remotePath = meta['remotePath'] as String? ?? '';
          if (remotePath.isEmpty) continue;
          if (!seenRemotePaths.add(remotePath)) continue;

          final canonicalKey = db.AppDatabase.canonicalRemotePathKey(
            remotePath,
          );
          final incomingTitle = (meta['title'] as String?) ?? 'Unknown Track';
          final downloadedCandidate =
              downloadedByRemotePath[remotePath] ??
              downloadedByCanonicalKey[canonicalKey];
          final isDownloadedMatch =
              downloadedCandidate != null &&
              (plexServerCount <= 1 ||
                  downloadedCandidate.title.trim().toLowerCase() ==
                      incomingTitle.trim().toLowerCase());

          final artistThumb = meta['artistThumb'] as String?;
          final artistLabel =
              (meta['albumArtist'] as String?) ?? (meta['artist'] as String?);
          if (artistThumb != null &&
              artistThumb.isNotEmpty &&
              artistLabel != null &&
              artistLabel.trim().isNotEmpty &&
              artistLabel.trim() != 'Unknown Artist') {
            plexArtistThumbs.putIfAbsent(artistLabel.trim(), () => artistThumb);
          }

          final remoteAlbumId = meta['albumId']?.toString().trim();
          if (isDownloadedMatch) {
            syncedDownloadedCount++;
            if (remoteAlbumId != null && remoteAlbumId.isNotEmpty) {
              remoteAlbumIdToTrackIds
                  .putIfAbsent(remoteAlbumId, () => <String>{})
                  .add(downloadedCandidate.id);
            }
            final leftoverRemotes = remoteRowsByCanonicalKey[canonicalKey];
            if (leftoverRemotes != null) {
              for (final dupRemote in leftoverRemotes) {
                if (dupRemote.id != downloadedCandidate.id) {
                  duplicateRemoteMerges.add((
                    localTrackId: downloadedCandidate.id,
                    remoteTrackId: dupRemote.id,
                  ));
                }
              }
            }
            continue;
          }

          final existing = remotePathToExisting[remotePath];
          final trackId = existing?.id ?? _uuid.v4();

          final thumbPath = meta['thumb'] as String?;
          String? artworkUrl;
          if (thumbPath != null && thumbPath.isNotEmpty) {
            artworkUrl = coverArtUrlByKey.putIfAbsent(
              thumbPath,
              () => const PlexService().buildCoverArtUrl(
                server,
                credential,
                thumbPath,
              ),
            );
          }

          final track = Track(
            id: trackId,
            path: 'remote://$serverId/$remotePath',
            title: incomingTitle,
            artist:
                (meta['trackArtist'] as String?) ??
                (meta['artist'] as String?) ??
                'Unknown Artist',
            album: (meta['album'] as String?) ?? 'Unknown Album',
            albumArtist:
                (meta['albumArtist'] as String?) ?? (meta['artist'] as String?),
            durationMs: (meta['durationMs'] as int?) ?? 0,
            format: (meta['format'] as String?) ?? 'mp3',
            source: TrackSource.remote,
            remotePath: remotePath,
            createdAt: existing != null
                ? DateTime.fromMillisecondsSinceEpoch(
                    existing.createdAtMs,
                    isUtc: true,
                  )
                : DateTime.fromMillisecondsSinceEpoch(now, isUtc: true),
            isExplicit: (meta['isExplicit'] as bool?) ?? false,
            trackNumber: meta['trackNumber'] as int?,
            discNumber: meta['discNumber'] as int?,
            year: meta['year'] as int?,
            bitrate: meta['bitrate'] as int?,
            artworkPath: artworkUrl,
            mediumArtworkPath: artworkUrl,
            genres: (meta['genres'] as List<String>?) ?? const [],
            musicBrainzId: meta['mbzRecordingId'] as String?,
            artistMusicBrainzId: meta['mbzArtistId'] as String?,
            albumMusicBrainzId: meta['mbzAlbumId'] as String?,
            playCount: existing?.playCount ?? 0,
            skipCount: existing?.skipCount ?? 0,
            isFavorite:
                existing?.isFavorite ?? (meta['isFavorite'] as bool?) ?? false,
            lastPlayedAt: existing?.lastPlayedAtMs != null
                ? DateTime.fromMillisecondsSinceEpoch(
                    existing!.lastPlayedAtMs!,
                    isUtc: true,
                  )
                : null,
          );

          tracksToBatch.add(track);

          if (remoteAlbumId != null && remoteAlbumId.isNotEmpty) {
            remoteAlbumIdToTrackIds
                .putIfAbsent(remoteAlbumId, () => <String>{})
                .add(trackId);
          }

          final rawTagsMap = meta['rawTags'];
          if (rawTagsMap is Map && rawTagsMap.isNotEmpty) {
            tagsToBatch[trackId] = rawTagsMap.map(
              (k, v) => MapEntry(k.toString(), v.toString()),
            );
          }

          if (artworkUrl != null) {
            final albId = meta['albumId']?.toString() ?? track.album;
            backgroundArtworks.add((artworkUrl: artworkUrl, albumId: albId));
          }
        }

        if (isCancelled?.call() == true) {
          onProgress?.call(0, total, 'Import cancelled', null);
          return const Success(0);
        }

        onProgress?.call(0, total, 'Saving $total tracks to library...', null);
        if (tracksToBatch.isNotEmpty) {
          final upsertRes = await _libraryRepository.batchUpsertTracks(
            tracksToBatch,
            trackTags: tagsToBatch,
            onProgress: (processed, batchTotal) {
              onProgress?.call(
                processed + syncedDownloadedCount,
                total,
                'Importing ${processed + syncedDownloadedCount} of $total tracks...',
                null,
              );
            },
          );
          if (upsertRes is ErrorResult<int>) {
            return ErrorResult(upsertRes.failure);
          }
        }

        for (final merge in duplicateRemoteMerges) {
          await _database.mergeDuplicateRemoteTrackIntoLocal(
            localTrackId: merge.localTrackId,
            remoteTrackId: merge.remoteTrackId,
          );
        }

        if (remoteAlbumIdToTrackIds.isNotEmpty) {
          await syncRemoteAlbumFavorites(
            server: server,
            credential: credential,
            remoteAlbumIdToTrackIds: remoteAlbumIdToTrackIds,
          );
        }

        // Differential pruning: only prune tracks belonging to this server after a complete fetch.
        final toPrune = existingRows.where((r) {
          if (r.deleteAtMs != null || !r.path.startsWith(prefix)) return false;
          final rPath = r.remotePath ?? r.path.replaceFirst(prefix, '');
          return !seenRemotePaths.contains(rPath) &&
              r.source == TrackSource.remote;
        }).toList();

        if (toPrune.isNotEmpty && seenRemotePaths.isNotEmpty) {
          final pruneDeleteAt = now + const Duration(days: 7).inMilliseconds;
          final pruneIds = toPrune.map((r) => r.id).toList();
          for (var i = 0; i < pruneIds.length; i += 500) {
            final chunk = pruneIds.sublist(
              i,
              math.min(i + 500, pruneIds.length),
            );
            await (_database.update(_database.tracks)
                  ..where((t) => t.id.isIn(chunk)))
                .write(db.TracksCompanion(deleteAtMs: Value(pruneDeleteAt)));
          }
        }

        importedCount = tracksToBatch.length + syncedDownloadedCount;
        onProgress?.call(
          importedCount,
          total,
          'Sync complete! Imported $importedCount tracks',
          null,
        );

        if (backgroundArtworks.isNotEmpty) {
          _cacheAlbumCoversInBackground(backgroundArtworks);
        }

        if (plexArtistThumbs.isNotEmpty) {
          _cachePlexArtistCoversInBackground(
            server: server,
            token: credential,
            artistThumbs: plexArtistThumbs,
          );
        }

        return Success(importedCount);
      } else if (server.serverType == ServerType.subsonic) {
        onProgress?.call(0, 0, 'Connecting to Subsonic server...', null);
        final fetchResult = await const SubsonicService()
            .getAllTracksViaSearch3WithStatus(
              server,
              credential,
              onProgress: (fetched, status) {
                onProgress?.call(0, 0, status, null);
              },
              isCancelled: isCancelled,
            );
        final songs = fetchResult.songs;

        if (isCancelled?.call() == true) {
          onProgress?.call(0, songs.length, 'Import cancelled', null);
          return const Success(0);
        }
        if (!fetchResult.isComplete) {
          final reason =
              fetchResult.error ??
              'Connection interrupted while syncing Subsonic';
          onProgress?.call(0, songs.length, 'Sync interrupted', reason);
          return ErrorResult(
            RemoteFailure(
              'Subsonic sync did not complete after ${songs.length} tracks ($reason). Existing library preserved.',
            ),
          );
        }

        final total = songs.length;
        onProgress?.call(
          0,
          total,
          'Fetching album metadata from Subsonic...',
          null,
        );
        final albumMetadataById = await const SubsonicService()
            .getAllAlbumMetadata(server, credential, isCancelled: isCancelled);

        if (isCancelled?.call() == true) {
          onProgress?.call(0, total, 'Import cancelled', null);
          return const Success(0);
        }

        onProgress?.call(
          0,
          total,
          'Preparing $total tracks from Subsonic...',
          null,
        );

        final prefix = 'remote://$serverId/';
        final existingRows = await (_database.select(
          _database.tracks,
        )..where((t) => t.path.like('$prefix%'))).get();

        // Also load already-downloaded local Subsonic tracks so re-syncing does not
        // recreate duplicate remote:// rows for downloaded tracks.
        final downloadedLocalRows =
            await (_database.select(_database.tracks)..where(
                  (t) =>
                      t.deleteAtMs.isNull() &
                      t.source.equalsValue(TrackSource.local) &
                      t.remotePath.like('id:%') &
                      t.path.like('remote://%').not(),
                ))
                .get();
        final subsonicServerCount =
            (await (_database.select(_database.remoteServers)..where(
                      (s) => s.serverType.equalsValue(ServerType.subsonic),
                    ))
                    .get())
                .length;

        final downloadedByRemotePath = <String, db.Track>{};
        final downloadedByCanonicalKey = <String, db.Track>{};
        for (final row in downloadedLocalRows) {
          final rPath = row.remotePath?.trim();
          if (rPath == null || rPath.isEmpty) continue;
          downloadedByRemotePath.putIfAbsent(rPath, () => row);
          downloadedByCanonicalKey.putIfAbsent(
            db.AppDatabase.canonicalRemotePathKey(rPath),
            () => row,
          );
        }

        // Pre-compute the canonical remote keys returned by the server so the
        // title+artist reconciliation fallback only matches rows whose old remote
        // ID actually vanished from the server (never hijacking another album's track).
        final serverCanonicalKeys = <String>{};
        for (final song in songs) {
          final songId = song['id']?.toString() ?? '';
          if (songId.isNotEmpty) {
            serverCanonicalKeys.add('id:$songId');
          }
        }

        final remotePathToExisting = <String, db.Track>{};
        final remoteRowsByCanonicalKey = <String, List<db.Track>>{};
        final titleArtistToTrack = <String, db.Track>{};
        for (final row in existingRows) {
          final rPath =
              row.remotePath ??
              (row.path.startsWith(prefix)
                  ? row.path.replaceFirst(prefix, '')
                  : null);
          String? canonical;
          if (rPath != null) {
            final prev = remotePathToExisting[rPath];
            if (prev == null ||
                (prev.deleteAtMs != null && row.deleteAtMs == null)) {
              remotePathToExisting[rPath] = row;
            }
            canonical = db.AppDatabase.canonicalRemotePathKey(rPath);
            (remoteRowsByCanonicalKey[canonical] ??= []).add(row);
          }

          final stillPresentOnServer =
              canonical != null && serverCanonicalKeys.contains(canonical);
          if (!stillPresentOnServer) {
            final resolvedArtist =
                (row.displayArtist?.isNotEmpty == true
                        ? row.displayArtist!
                        : '')
                    .toLowerCase()
                    .trim();
            final cleanTitle = row.title.toLowerCase().trim();
            if (resolvedArtist.isNotEmpty && cleanTitle.isNotEmpty) {
              titleArtistToTrack.putIfAbsent(
                '$cleanTitle|$resolvedArtist',
                () => row,
              );
            }
          }
        }

        final tracksToBatch = <Track>[];
        final tagsToBatch = <String, Map<String, String>>{};
        final seenRemotePaths = <String>{};
        final claimedTrackIds = <String>{};
        final duplicateRemoteMerges =
            <({String localTrackId, String remoteTrackId})>[];
        final backgroundArtworks = <({String artworkUrl, String albumId})>[];
        final coverArtUrlByKey = <String, String>{};
        final subsonicArtistRemoteIds = <String, String>{};
        final remoteAlbumIdToTrackIds = <String, Set<String>>{};
        final downloadedMbidBackfills =
            <({String trackId, String? albumId, String mbid, int? year})>[];
        final now = DateTime.now().toUtc().millisecondsSinceEpoch;
        var syncedDownloadedCount = 0;

        for (final song in songs) {
          if (isCancelled?.call() == true) break;
          final rawSongAlbumId = song['albumId']?.toString().trim();
          final remoteAlbumMeta =
              (rawSongAlbumId != null && rawSongAlbumId.isNotEmpty)
              ? albumMetadataById[rawSongAlbumId]
              : null;
          final parsedMeta = const SubsonicService().parseSongMetadata(
            song,
            albumMetadata: remoteAlbumMeta,
          );
          final songId = song['id']?.toString() ?? '';
          if (songId.isEmpty) continue;
          final suffix = (parsedMeta['suffix'] as String?) ?? 'mp3';
          final remotePath = 'id:$songId.$suffix';
          if (!seenRemotePaths.add(remotePath)) continue;

          final canonicalKey = 'id:$songId';
          final incomingTitle =
              (parsedMeta['title'] as String?) ??
              (song['title']?.toString()) ??
              'Unknown Track';
          final remoteAlbumId = parsedMeta['albumId'] as String?;
          final cleanRemoteAlbumId = remoteAlbumId?.trim();

          final remoteIds =
              (parsedMeta['artistRemoteIds'] as Map<String, String>?) ??
              const {};
          remoteIds.forEach((name, rId) {
            final clean = name.trim();
            if (clean.isNotEmpty &&
                rId.isNotEmpty &&
                clean != 'Unknown Artist') {
              subsonicArtistRemoteIds.putIfAbsent(clean, () => rId);
            }
          });
          final primaryRemoteArtistId = parsedMeta['artistId'] as String?;
          final primaryArtistLabel =
              (parsedMeta['albumArtist'] as String?) ??
              (parsedMeta['artist'] as String?);
          if (primaryRemoteArtistId != null &&
              primaryRemoteArtistId.isNotEmpty &&
              primaryArtistLabel != null &&
              primaryArtistLabel.trim().isNotEmpty &&
              primaryArtistLabel.trim() != 'Unknown Artist') {
            subsonicArtistRemoteIds.putIfAbsent(
              primaryArtistLabel.trim(),
              () => primaryRemoteArtistId,
            );
          }

          final downloadedCandidate =
              downloadedByRemotePath[remotePath] ??
              downloadedByCanonicalKey[canonicalKey];
          final isDownloadedMatch =
              downloadedCandidate != null &&
              (subsonicServerCount <= 1 ||
                  downloadedCandidate.title.trim().toLowerCase() ==
                      incomingTitle.trim().toLowerCase());

          if (isDownloadedMatch) {
            syncedDownloadedCount++;
            claimedTrackIds.add(downloadedCandidate.id);
            if (cleanRemoteAlbumId != null && cleanRemoteAlbumId.isNotEmpty) {
              remoteAlbumIdToTrackIds
                  .putIfAbsent(cleanRemoteAlbumId, () => <String>{})
                  .add(downloadedCandidate.id);
            }
            final serverAlbumMbid = remoteAlbumMeta?.musicBrainzId?.trim();
            if (serverAlbumMbid != null && serverAlbumMbid.isNotEmpty) {
              downloadedMbidBackfills.add((
                trackId: downloadedCandidate.id,
                albumId: downloadedCandidate.albumId,
                mbid: serverAlbumMbid,
                year: remoteAlbumMeta?.year,
              ));
            }
            final leftoverRemotes = remoteRowsByCanonicalKey[canonicalKey];
            if (leftoverRemotes != null) {
              for (final dupRemote in leftoverRemotes) {
                if (dupRemote.id != downloadedCandidate.id) {
                  duplicateRemoteMerges.add((
                    localTrackId: downloadedCandidate.id,
                    remoteTrackId: dupRemote.id,
                  ));
                }
              }
            }
            continue;
          }

          // Check if existing or reconciled
          var existing = remotePathToExisting[remotePath];
          if (existing == null) {
            final byCanonical = remoteRowsByCanonicalKey[canonicalKey];
            if (byCanonical != null && byCanonical.isNotEmpty) {
              existing = byCanonical.firstWhere(
                (r) => r.deleteAtMs == null,
                orElse: () => byCanonical.first,
              );
            }
          }
          if (existing == null) {
            final songTitle = incomingTitle.trim().toLowerCase();
            final songArtist =
                ((parsedMeta['artist'] as String?) ??
                        song['artist']?.toString() ??
                        '')
                    .trim()
                    .toLowerCase();
            if (songTitle.isNotEmpty && songArtist.isNotEmpty) {
              final fallback = titleArtistToTrack['$songTitle|$songArtist'];
              if (fallback != null && !claimedTrackIds.contains(fallback.id)) {
                existing = fallback;
              }
            }
          }

          final trackId =
              (existing != null && !claimedTrackIds.contains(existing.id))
              ? existing.id
              : _uuid.v4();
          claimedTrackIds.add(trackId);

          String? artworkUrl;
          final coverArtId = parsedMeta['coverArtId'] as String?;
          final albumTitle =
              (parsedMeta['album'] as String?) ?? 'Unknown Album';
          if (parsedMeta['hasCoverArt'] == true &&
              coverArtId != null &&
              coverArtId.isNotEmpty) {
            // Navidrome returns per-track `mf-<songId>` coverArt IDs in search3,
            // and Subsonic auth salts change every millisecond. Reuse a single URL
            // per remote album (excluding "Unknown Album") so every track on an album
            // shares one artwork row and background caching downloads each album once.
            final useAlbumKey =
                remoteAlbumId != null &&
                remoteAlbumId.isNotEmpty &&
                albumTitle.trim().toLowerCase() != 'unknown album';
            final artDedupeKey = useAlbumKey
                ? 'album:$remoteAlbumId'
                : 'art:$coverArtId';
            artworkUrl = coverArtUrlByKey.putIfAbsent(
              artDedupeKey,
              () => const SubsonicService().buildCoverArtUrl(
                server,
                credential,
                coverArtId,
              ),
            );
          }

          final track = Track(
            id: trackId,
            path: 'remote://$serverId/$remotePath',
            title: incomingTitle,
            artist:
                (parsedMeta['trackArtist'] as String?) ??
                (parsedMeta['artist'] as String?) ??
                'Unknown Artist',
            album: (parsedMeta['album'] as String?) ?? 'Unknown Album',
            albumArtist:
                (parsedMeta['albumArtist'] as String?) ??
                (parsedMeta['artist'] as String?),
            artistNames:
                (parsedMeta['artistNames'] as List<String>?) ?? const [],
            albumArtistNames:
                (parsedMeta['albumArtistNames'] as List<String>?) ?? const [],
            durationMs: (parsedMeta['durationMs'] as int?) ?? 0,
            format: suffix,
            source: TrackSource.remote,
            remotePath: remotePath,
            createdAt: existing != null
                ? DateTime.fromMillisecondsSinceEpoch(
                    existing.createdAtMs,
                    isUtc: true,
                  )
                : DateTime.fromMillisecondsSinceEpoch(now, isUtc: true),
            isExplicit: (parsedMeta['isExplicit'] as bool?) ?? false,
            trackNumber: parsedMeta['trackNumber'] as int?,
            discNumber: parsedMeta['discNumber'] as int?,
            year: parsedMeta['year'] as int?,
            bitrate: parsedMeta['bitrate'] as int?,
            sampleRate: parsedMeta['sampleRate'] as int?,
            artworkPath: artworkUrl,
            mediumArtworkPath: artworkUrl,
            genres: (parsedMeta['genres'] as List<String>?) ?? const [],
            musicBrainzId: parsedMeta['mbzRecordingId'] as String?,
            artistMusicBrainzId: parsedMeta['mbzArtistId'] as String?,
            albumMusicBrainzId: parsedMeta['mbzAlbumId'] as String?,
            albumArtistMusicBrainzId: parsedMeta['mbzAlbumArtistId'] as String?,
            playCount:
                existing?.playCount ?? (parsedMeta['playCount'] as int?) ?? 0,
            skipCount: existing?.skipCount ?? 0,
            isFavorite:
                existing?.isFavorite ??
                (parsedMeta['isFavorite'] as bool?) ??
                false,
            lastPlayedAt: existing?.lastPlayedAtMs != null
                ? DateTime.fromMillisecondsSinceEpoch(
                    existing!.lastPlayedAtMs!,
                    isUtc: true,
                  )
                : null,
          );

          tracksToBatch.add(track);

          if (cleanRemoteAlbumId != null && cleanRemoteAlbumId.isNotEmpty) {
            remoteAlbumIdToTrackIds
                .putIfAbsent(cleanRemoteAlbumId, () => <String>{})
                .add(trackId);
          }

          final rawTagsMap = parsedMeta['rawTags'];
          if (rawTagsMap is Map && rawTagsMap.isNotEmpty) {
            tagsToBatch[trackId] = rawTagsMap.map(
              (k, v) => MapEntry(k.toString(), v.toString()),
            );
          }

          if (artworkUrl != null) {
            final albId = (parsedMeta['albumId'] as String?) ?? track.album;
            backgroundArtworks.add((artworkUrl: artworkUrl, albumId: albId));
          }
        }

        if (isCancelled?.call() == true) {
          onProgress?.call(0, total, 'Import cancelled', null);
          return const Success(0);
        }

        onProgress?.call(0, total, 'Saving $total tracks to library...', null);
        if (tracksToBatch.isNotEmpty) {
          final upsertRes = await _libraryRepository.batchUpsertTracks(
            tracksToBatch,
            trackTags: tagsToBatch,
            onProgress: (processed, batchTotal) {
              onProgress?.call(
                processed + syncedDownloadedCount,
                total,
                'Importing ${processed + syncedDownloadedCount} of $total tracks...',
                null,
              );
            },
          );
          if (upsertRes is ErrorResult<int>) {
            return ErrorResult(upsertRes.failure);
          }
        }

        for (final merge in duplicateRemoteMerges) {
          await _database.mergeDuplicateRemoteTrackIntoLocal(
            localTrackId: merge.localTrackId,
            remoteTrackId: merge.remoteTrackId,
          );
        }

        if (downloadedMbidBackfills.isNotEmpty) {
          try {
            await _database.transaction(() async {
              final updatedAlbumIds = <String>{};
              for (final item in downloadedMbidBackfills) {
                await _database.customStatement(
                  'INSERT OR IGNORE INTO track_tags (track_id, tag_type_id, value) '
                  "VALUES (?, 'MUSICBRAINZ_ALBUMID', ?)",
                  [item.trackId, item.mbid],
                );
                final albId = item.albumId;
                if (albId != null &&
                    albId.isNotEmpty &&
                    updatedAlbumIds.add(albId)) {
                  await _database.customStatement(
                    'UPDATE albums '
                    "SET music_brainz_id = COALESCE(NULLIF(TRIM(music_brainz_id), ''), ?), "
                    '    year = COALESCE(year, ?) '
                    'WHERE id = ?',
                    [item.mbid, item.year, albId],
                  );
                }
              }
            });
          } catch (_) {}
        }

        if (remoteAlbumIdToTrackIds.isNotEmpty) {
          await syncRemoteAlbumFavorites(
            server: server,
            credential: credential,
            remoteAlbumIdToTrackIds: remoteAlbumIdToTrackIds,
          );
        }

        // Differential pruning: only prune tracks belonging to this server after a complete fetch.
        final toPrune = existingRows.where((r) {
          if (r.deleteAtMs != null || !r.path.startsWith(prefix)) return false;
          final rPath = r.remotePath ?? r.path.replaceFirst(prefix, '');
          return !seenRemotePaths.contains(rPath) &&
              r.source == TrackSource.remote;
        }).toList();

        if (toPrune.isNotEmpty) {
          // Cross-check server total track count via getScanStatus before pruning to prevent
          // accidental mass-deletion if the server returned a truncated search3 result set.
          var safeToPrune = seenRemotePaths.isNotEmpty;
          final scanStatus = await const SubsonicService().getScanStatus(
            server,
            credential,
          );
          final serverCountRaw = scanStatus?['count'];
          final serverCount = serverCountRaw is num
              ? serverCountRaw.toInt()
              : null;
          if (serverCount != null) {
            if (serverCount == 0 && seenRemotePaths.isEmpty) {
              safeToPrune = true;
            } else if (serverCount > 0 &&
                seenRemotePaths.length < (serverCount * 0.9).floor()) {
              safeToPrune = false;
            }
          }

          if (safeToPrune) {
            final pruneDeleteAt = now + const Duration(days: 7).inMilliseconds;
            final pruneIds = toPrune.map((r) => r.id).toList();
            for (var i = 0; i < pruneIds.length; i += 500) {
              final chunk = pruneIds.sublist(
                i,
                math.min(i + 500, pruneIds.length),
              );
              await (_database.update(_database.tracks)
                    ..where((t) => t.id.isIn(chunk)))
                  .write(db.TracksCompanion(deleteAtMs: Value(pruneDeleteAt)));
            }
          }
        }

        importedCount = tracksToBatch.length + syncedDownloadedCount;
        onProgress?.call(
          importedCount,
          total,
          'Sync complete! Imported $importedCount tracks',
          null,
        );

        if (backgroundArtworks.isNotEmpty) {
          _cacheAlbumCoversInBackground(backgroundArtworks);
        }

        _cacheSubsonicArtistCoversInBackground(
          server: server,
          password: credential,
          artistNameToRemoteId: subsonicArtistRemoteIds,
        );

        return Success(importedCount);
      } else {
        onProgress?.call(0, 0, 'Scanning server directory tree...', null);
        final rootPath = server.remoteRoot.isEmpty || server.remoteRoot == '/'
            ? '/'
            : server.remoteRoot;

        final queue = <String>[rootPath];
        final visited = <String>{};
        final discoveredEntries = <RemoteEntry>[];

        while (queue.isNotEmpty) {
          if (isCancelled?.call() == true) {
            onProgress?.call(
              importedCount,
              discoveredEntries.length,
              'Import cancelled',
              null,
            );
            return Success(importedCount);
          }

          final currentPath = queue.removeAt(0);
          if (!visited.add(currentPath)) continue;

          onProgress?.call(
            0,
            discoveredEntries.length,
            'Scanning: $currentPath',
            null,
          );

          final listRes = await listDirectory(serverId, currentPath);
          await listRes.fold(
            onFailure: (err) async {
              onProgress?.call(
                0,
                discoveredEntries.length,
                'Failed to scan "$currentPath"',
                err.message,
              );
            },
            onSuccess: (entries) async {
              for (final entry in entries) {
                if (entry.isDirectory) {
                  queue.add(entry.path);
                } else if (entry.isCompatible) {
                  discoveredEntries.add(entry);
                }
              }
            },
          );
        }

        final total = discoveredEntries.length;
        onProgress?.call(0, total, 'Discovered $total tracks', null);

        await _runConcurrent<RemoteEntry>(
          discoveredEntries,
          effectiveMaxConcurrent,
          (entry) async {
            if (isCancelled?.call() == true) return;

            if (existingPaths.contains(entry.path)) {
              importedCount++;
              onProgress?.call(
                importedCount,
                total,
                'Skipping "${entry.name}" (already imported)',
                null,
              );
              return;
            }

            onProgress?.call(
              importedCount,
              total,
              'Importing "${entry.name}"',
              null,
              currentTrack: entry.name,
            );
            final res = await addToLibrary(serverId: serverId, entry: entry);
            res.fold(
              onFailure: (err) {
                onProgress?.call(
                  importedCount,
                  total,
                  'Failed to import "${entry.name}"',
                  err.message,
                  failedTrack: entry.name,
                );
              },
              onSuccess: (_) {
                importedCount++;
                existingPaths.add(entry.path);
                onProgress?.call(
                  importedCount,
                  total,
                  'Importing tracks...',
                  null,
                  completedTrack: entry.name,
                );
              },
            );
          },
          isCancelled: isCancelled,
        );

        if (isCancelled?.call() == true) {
          onProgress?.call(importedCount, total, 'Import cancelled', null);
          return Success(importedCount);
        }
      }

      onProgress?.call(
        importedCount,
        importedCount,
        'Import completed successfully',
        null,
      );
      if (importedCount > 0 && getIt.isRegistered<MoodBackgroundService>()) {
        getIt<MoodBackgroundService>().trigger();
      }
      return Success(importedCount);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'importServerTracks failed for $serverId',
      );
      return ErrorResult(RemoteFailure(error.toString()));
    }
  }

  @override
  Future<Result<String>> getPlayableUri(Track track) async {
    try {
      if (track.isPodcast ||
          track.path.startsWith('http://') ||
          track.path.startsWith('https://')) {
        return Success(track.path);
      }

      final pathUri = Uri.parse(track.path);
      String serverId = '';
      if (pathUri.scheme == 'remote' && pathUri.host.isNotEmpty) {
        serverId = pathUri.host;
      }

      _logCredentialEvent(
        'getPlayableUri start: trackId=${track.id}, source=${track.source.name}, '
        'parsedServerId=${serverId.isEmpty ? '<none>' : serverId}, '
        'lifecycle=${CrashlyticsService.currentLifecycleState()}',
      );

      final serverQuery = _database.select(_database.remoteServers);
      if (serverId.isNotEmpty) {
        serverQuery.where((s) => s.id.equals(serverId));
      } else {
        serverQuery.limit(1);
      }
      final serverRow = await serverQuery.getSingleOrNull();

      if (serverRow == null) {
        _logCredentialEvent(
          'getPlayableUri ABORT: remote server not found for trackId=${track.id}, '
          'parsedServerId=${serverId.isEmpty ? '<none>' : serverId}',
        );
        CrashlyticsService.recordNonFatal(
          StateError('Remote server not found for track ${track.id}'),
          StackTrace.current,
          reason: 'getPlayableUri server row missing for track ${track.id}',
          information: [
            'trackId=${track.id}',
            'parsedServerId=$serverId',
            'lifecycle=${CrashlyticsService.currentLifecycleState()}',
          ],
        );
        return ErrorResult(RemoteFailure('Remote server not found for track'));
      }

      final server = EntityMappers.remoteServerFromRow(serverRow);
      final remotePath =
          track.remotePath ??
          track.path.replaceFirst(RegExp(r'^remote:\/\/[^\/]+\/'), '');

      // Check if there is a completed download job for this track first
      String cleanRemoteId = remotePath;
      if (cleanRemoteId.startsWith('id:')) {
        cleanRemoteId = cleanRemoteId.substring(3);
      }
      final dotIdx = cleanRemoteId.lastIndexOf('.');
      if (dotIdx != -1) cleanRemoteId = cleanRemoteId.substring(0, dotIdx);

      final completedJob =
          await (_database.select(_database.downloadJobs)
                ..where(
                  (j) =>
                      j.serverId.equals(server.id) &
                      (j.remotePath.equals(remotePath) |
                          j.remotePath.like('id:$cleanRemoteId%')) &
                      j.status.equalsValue(DownloadStatus.completed),
                )
                ..orderBy([(j) => OrderingTerm.desc(j.updatedAtMs)])
                ..limit(1))
              .getSingleOrNull();

      if (completedJob != null &&
          completedJob.localPath.isNotEmpty &&
          File(completedJob.localPath).existsSync()) {
        if (track.isRemote || track.path.startsWith('remote://')) {
          final localExt = p
              .extension(completedJob.localPath)
              .replaceFirst('.', '')
              .toLowerCase();
          unawaited(
            (_database.update(
              _database.tracks,
            )..where((t) => t.id.equals(track.id))).write(
              db.TracksCompanion(
                path: Value(completedJob.localPath),
                source: const Value(TrackSource.local),
                format: localExt.isNotEmpty
                    ? Value(localExt)
                    : const Value.absent(),
                remotePath: Value(remotePath),
              ),
            ),
          );
        }
        return Success(completedJob.localPath);
      }

      _logCredentialEvent(
        'getPlayableUri requesting credential: trackId=${track.id}, '
        'serverId=${server.id}, serverType=${server.serverType.name}, '
        'hasUsername=${server.username.isNotEmpty}',
      );
      final password =
          await _readCredential(
            server.id,
            caller: 'getPlayableUri(track=${track.id})',
          ) ??
          '';
      if (password.isEmpty &&
          server.username.isNotEmpty &&
          server.serverType != ServerType.sftp) {
        _logCredentialEvent(
          'getPlayableUri ABORT: empty credential for serverId=${server.id}, '
          'serverType=${server.serverType.name}, trackId=${track.id}, '
          'lifecycle=${CrashlyticsService.currentLifecycleState()}',
        );
        CrashlyticsService.recordNonFatal(
          StateError('Credentials unavailable for server "${server.name}"'),
          StackTrace.current,
          reason:
              'getPlayableUri empty credential for server ${server.id} '
              '(track=${track.id})',
          information: [
            'trackId=${track.id}',
            'serverId=${server.id}',
            'serverType=${server.serverType.name}',
            'hasUsername=${server.username.isNotEmpty}',
            'cacheHasKey=${_credentialCache.containsKey(server.id)}',
            'cacheSize=${_credentialCache.length}',
            'migrated=${_migratedCredentialIds.contains(server.id)}',
            'lifecycle=${CrashlyticsService.currentLifecycleState()}',
          ],
        );
        return ErrorResult(
          RemoteFailure('Credentials unavailable for server "${server.name}"'),
        );
      }

      final settingsRow = await (_database.select(
        _database.playerSettings,
      )..where((s) => s.id.equals('default'))).getSingleOrNull();
      final streamingQuality =
          settingsRow?.streamingQuality ?? AudioQuality.lossless;

      final uri = await RemoteStreamResolver(storageGuard: _storageGuard)
          .resolvePlayableUri(
            track: track,
            server: server,
            password: password,
            quality: streamingQuality,
          );

      _logCredentialEvent(
        'getPlayableUri resolved: trackId=${track.id}, serverId=${server.id}, '
        'isHttp=${uri.startsWith('http://') || uri.startsWith('https://')}, '
        'quality=${streamingQuality.name}',
      );

      return Success(uri);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'getPlayableUri failed for ${track.id}',
      );
      return ErrorResult(RemoteFailure(error.toString()));
    }
  }

  @override
  Future<Result<String>> prefetchTrack(Track track) async {
    try {
      if (ConnectivityService().isOffline) {
        return ErrorResult(
          const NetworkFailure('Cannot prefetch while offline'),
        );
      }

      if (track.isPodcast) {
        return Success(track.path);
      }

      // If it's already a local file, nothing to prefetch
      if (track.source == TrackSource.local &&
          !track.path.startsWith('remote://')) {
        if (File(track.path).existsSync()) {
          return Success(track.path);
        }
      }

      // Resolve playable URI at the active streaming quality. If already
      // cached locally at that quality (or downloaded), getPlayableUri returns
      // the local file path directly.
      final uriResult = await getPlayableUri(track);
      if (uriResult is! Success<String>) {
        return uriResult;
      }

      final uri = uriResult.value;
      // If getPlayableUri returned a local path (e.g. already cached at active
      // quality, SFTP already downloaded it, or a download job exists)
      if (!uri.startsWith('http://') && !uri.startsWith('https://')) {
        return Success(uri);
      }

      // For remote HTTP streams (Subsonic, Plex, etc.):
      final details = await _resolveRemoteTrackDetails(track);
      final serverId = details?.$1 ?? '';
      final remotePath = details?.$2 ?? '';
      if (serverId.isEmpty || remotePath.isEmpty) {
        return Success(uri);
      }

      final settingsRow = await (_database.select(
        _database.playerSettings,
      )..where((s) => s.id.equals('default'))).getSingleOrNull();
      final streamingQuality =
          settingsRow?.streamingQuality ?? AudioQuality.lossless;

      final targetFile = await _cacheManager.getCacheFile(
        serverId,
        remotePath,
        quality: streamingQuality,
      );

      if (targetFile.existsSync() && targetFile.lengthSync() > 0) {
        return Success(targetFile.path);
      }

      final tempFile = File('${targetFile.path}.part');
      final client = http.Client();
      try {
        final request = http.Request('GET', Uri.parse(uri));
        request.headers['User-Agent'] = 'EmberAudio/1.0';
        final streamedResponse = await client
            .send(request)
            .timeout(const Duration(seconds: 20));
        if (streamedResponse.statusCode >= 200 &&
            streamedResponse.statusCode < 300) {
          final sink = tempFile.openWrite();
          await streamedResponse.stream.pipe(sink);
          await sink.close();
          if (tempFile.existsSync() && tempFile.lengthSync() > 0) {
            if (targetFile.existsSync()) {
              try {
                targetFile.deleteSync();
              } catch (_) {}
            }
            tempFile.renameSync(targetFile.path);
            RemoteCacheManager.invalidateCacheStatus(track.path);
            return Success(targetFile.path);
          }
        }
      } finally {
        client.close();
        if (tempFile.existsSync()) {
          try {
            tempFile.deleteSync();
          } catch (_) {}
        }
      }

      return Success(uri);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'prefetchTrack failed for ${track.id}',
      );
      return ErrorResult(RemoteFailure(error.toString()));
    }
  }

  Future<(String, String)?> _resolveRemoteTrackDetails(Track track) async {
    final details = track.remoteDetails;
    if (details != null && details.$1.isNotEmpty && details.$2.isNotEmpty) {
      return details;
    }

    if (track.path.startsWith('remote://')) {
      final uriStr = track.path.substring('remote://'.length);
      final slashIndex = uriStr.indexOf('/');
      if (slashIndex != -1) {
        final sId = uriStr.substring(0, slashIndex);
        final rPath = (track.remotePath != null && track.remotePath!.isNotEmpty)
            ? track.remotePath!
            : uriStr.substring(slashIndex + 1);
        if (sId.isNotEmpty && rPath.isNotEmpty) {
          return (sId, rPath);
        }
      }
    }

    if (track.remotePath != null && track.remotePath!.isNotEmpty) {
      final job =
          await (_database.select(_database.downloadJobs)
                ..where(
                  (j) =>
                      j.remotePath.equals(track.remotePath!) |
                      j.localPath.equals(track.path),
                )
                ..limit(1))
              .getSingleOrNull();
      if (job != null && job.serverId.isNotEmpty) {
        return (job.serverId, track.remotePath!);
      }
    }

    return null;
  }

  bool _listEquals(List<String>? a, List<String>? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null) return a == b;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Future<Result<Track>> syncTrackMetadata(Track track) async {
    try {
      if (!track.isRemote) {
        return Success(track);
      }

      final details = await _resolveRemoteTrackDetails(track);
      if (details == null) {
        return Success(track);
      }

      final (serverId, remotePath) = details;
      String cleanRemoteId = remotePath;
      if (cleanRemoteId.startsWith('id:')) {
        cleanRemoteId = cleanRemoteId.substring(3);
      }
      final dotIdx = cleanRemoteId.lastIndexOf('.');
      if (dotIdx != -1) cleanRemoteId = cleanRemoteId.substring(0, dotIdx);

      final completedJob =
          await (_database.select(_database.downloadJobs)
                ..where(
                  (j) =>
                      (j.remotePath.equals(remotePath) |
                          j.remotePath.like('id:$cleanRemoteId%')) &
                      j.status.equalsValue(DownloadStatus.completed),
                )
                ..orderBy([(j) => OrderingTerm.desc(j.updatedAtMs)])
                ..limit(1))
              .getSingleOrNull();

      if (completedJob != null &&
          completedJob.localPath.isNotEmpty &&
          File(completedJob.localPath).existsSync()) {
        final localExt = p
            .extension(completedJob.localPath)
            .replaceFirst('.', '')
            .toLowerCase();
        final localTrack = track.copyWith(
          path: completedJob.localPath,
          source: TrackSource.local,
          format: localExt.isNotEmpty ? localExt : track.format,
          remotePath: remotePath,
        );
        await (_database.update(
          _database.tracks,
        )..where((t) => t.id.equals(track.id))).write(
          db.TracksCompanion(
            path: Value(completedJob.localPath),
            source: const Value(TrackSource.local),
            format: localExt.isNotEmpty
                ? Value(localExt)
                : const Value.absent(),
            remotePath: Value(remotePath),
          ),
        );
        return Success(localTrack);
      }

      if (ConnectivityService().isOffline) {
        return Success(track);
      }

      final dbTrackRes = await _libraryRepository.getTrackById(track.id);
      final dbTrack = dbTrackRes.fold(
        onSuccess: (t) => t,
        onFailure: (_) => null,
      );
      final wasExplicit = track.isExplicit || (dbTrack?.isExplicit ?? false);

      final serverRow = await (_database.select(
        _database.remoteServers,
      )..where((s) => s.id.equals(serverId))).getSingleOrNull();

      if (serverRow == null) {
        return Success(track);
      }

      final server = EntityMappers.remoteServerFromRow(serverRow);
      final credential =
          await _readCredential(
            serverId,
            caller: 'syncTrackMetadata(track=${track.id})',
          ) ??
          '';
      if (credential.isEmpty &&
          server.username.isNotEmpty &&
          server.serverType != ServerType.sftp) {
        _logCredentialEvent(
          'syncTrackMetadata skipped: empty credential for serverId=$serverId, '
          'trackId=${track.id}',
        );
        return Success(track);
      }

      if (server.serverType == ServerType.subsonic) {
        final meta = await const SubsonicService().getSongMetadata(
          server,
          credential,
          remotePath,
        );

        if (meta == null) {
          return Success(track);
        }

        // 1. Sync raw tags to track_tags table if present
        final rawTagsMap = meta['rawTags'];
        if (rawTagsMap is Map && rawTagsMap.isNotEmpty) {
          final rawTags = rawTagsMap.map(
            (k, v) => MapEntry(k.toString(), v.toString()),
          );
          final enrichedTags = Map<String, String>.from(rawTags);
          final rgTrackGain = enrichedTags['REPLAYGAIN_TRACK_GAIN'];
          if (rgTrackGain != null && !enrichedTags.containsKey('LUFS')) {
            final clean = rgTrackGain
                .replaceAll('dB', '')
                .replaceAll(' ', '')
                .replaceAll('\u0000', '')
                .trim();
            final dbVal = double.tryParse(clean);
            if (dbVal != null) {
              final lufsStr = '${(-18.0 - dbVal).toStringAsFixed(2)} LUFS';
              enrichedTags['LUFS'] = lufsStr;
              enrichedTags['TRACK_LOUDNESS'] = lufsStr;
            }
          }
          final rgAlbumGain = enrichedTags['REPLAYGAIN_ALBUM_GAIN'];
          if (rgAlbumGain != null &&
              !enrichedTags.containsKey('ALBUM_LOUDNESS')) {
            final clean = rgAlbumGain
                .replaceAll('dB', '')
                .replaceAll(' ', '')
                .replaceAll('\u0000', '')
                .trim();
            final dbVal = double.tryParse(clean);
            if (dbVal != null) {
              enrichedTags['ALBUM_LOUDNESS'] =
                  '${(-18.0 - dbVal).toStringAsFixed(2)} LUFS';
            }
          }

          await _trackTagRepository.syncTagsFromFile(
            track.id,
            track.path,
            enrichedTags,
          );
        }

        // 2. Check cover art
        String? localArtworkPath = track.artworkPath;
        final coverArtId = meta['coverArtId'] as String?;
        if (meta['hasCoverArt'] == true &&
            coverArtId != null &&
            coverArtId.isNotEmpty) {
          final currentArtworkFile = localArtworkPath != null
              ? File(localArtworkPath)
              : null;
          if (currentArtworkFile == null ||
              !currentArtworkFile.existsSync() ||
              currentArtworkFile.lengthSync() == 0) {
            final artworkUrl = const SubsonicService().buildCoverArtUrl(
              server,
              credential,
              coverArtId,
            );
            final downloadedPath = await _downloadAndCacheCoverArt(artworkUrl);
            if (downloadedPath != null && downloadedPath.isNotEmpty) {
              localArtworkPath = downloadedPath;
            }
          }
        }

        // 3. Process artist artwork & bio in background
        final subsonicArtistId = meta['artistId'] as String?;
        final artistName =
            (meta['artist'] as String?) ?? (meta['trackArtist'] as String?);
        final remoteIds =
            (meta['artistRemoteIds'] as Map<String, String>?) ?? const {};
        final artistsToProcess = <String, String>{};
        if (subsonicArtistId != null &&
            subsonicArtistId.isNotEmpty &&
            artistName != null &&
            artistName.isNotEmpty &&
            artistName != 'Unknown Artist') {
          artistsToProcess[artistName] = subsonicArtistId;
        }
        remoteIds.forEach((name, rId) {
          if (name.isNotEmpty && name != 'Unknown Artist') {
            artistsToProcess[name] = rId;
          }
        });

        for (final entry in artistsToProcess.entries) {
          unawaited(
            _processSubsonicArtistArtwork(
              server: server,
              password: credential,
              artistName: entry.key,
              subsonicArtistId: entry.value,
            ),
          );
          unawaited(
            _processSubsonicArtistBio(
              server: server,
              password: credential,
              artistName: entry.key,
              subsonicArtistId: entry.value,
            ),
          );
        }

        // 4. Check for track field updates
        final newTitle = (meta['title'] as String?)?.trim();
        final newArtist =
            ((meta['trackArtist'] as String?) ?? (meta['artist'] as String?))
                ?.trim();
        final newAlbum = (meta['album'] as String?)?.trim();
        final newAlbumArtist = (meta['albumArtist'] as String?)?.trim();
        final newArtistNames = meta['artistNames'] as List<String>?;
        final newAlbumArtistNames = meta['albumArtistNames'] as List<String>?;
        final newDuration = meta['durationMs'] as int?;
        final newFormat = (meta['suffix'] as String?)?.toLowerCase();
        final newExplicit = meta['isExplicit'] as bool?;
        final newTrackNumber = meta['trackNumber'] as int?;
        final newDiscNumber = meta['discNumber'] as int?;
        final newYear = meta['year'] as int?;
        final newBitrate = meta['bitrate'] as int?;
        final newSampleRate = meta['sampleRate'] as int?;
        final newGenres = meta['genres'] as List<String>?;
        final newMbzRecordingId = meta['mbzRecordingId'] as String?;
        final newMbzArtistId = meta['mbzArtistId'] as String?;
        final newMbzAlbumId = meta['mbzAlbumId'] as String?;
        final newMbzAlbumArtistId = meta['mbzAlbumArtistId'] as String?;
        final serverPlayCount = meta['playCount'] as int?;
        final effectivePlayCount =
            (serverPlayCount != null && serverPlayCount > track.playCount)
            ? serverPlayCount
            : track.playCount;

        var hasTrackChanges = false;
        var updatedTrack = track;

        if (newTitle != null &&
            newTitle.isNotEmpty &&
            newTitle != track.title) {
          updatedTrack = updatedTrack.copyWith(title: newTitle);
          hasTrackChanges = true;
        }
        if (newArtist != null &&
            newArtist.isNotEmpty &&
            newArtist != track.artist) {
          updatedTrack = updatedTrack.copyWith(artist: newArtist);
          hasTrackChanges = true;
        }
        if (newAlbum != null &&
            newAlbum.isNotEmpty &&
            newAlbum != track.album) {
          updatedTrack = updatedTrack.copyWith(album: newAlbum);
          hasTrackChanges = true;
        }
        if (newAlbumArtist != null &&
            newAlbumArtist.isNotEmpty &&
            newAlbumArtist != track.albumArtist) {
          updatedTrack = updatedTrack.copyWith(albumArtist: newAlbumArtist);
          hasTrackChanges = true;
        }
        if (newArtistNames != null &&
            newArtistNames.isNotEmpty &&
            !_listEquals(newArtistNames, track.artistNames)) {
          updatedTrack = updatedTrack.copyWith(artistNames: newArtistNames);
          hasTrackChanges = true;
        }
        if (newAlbumArtistNames != null &&
            newAlbumArtistNames.isNotEmpty &&
            !_listEquals(newAlbumArtistNames, track.albumArtistNames)) {
          updatedTrack = updatedTrack.copyWith(
            albumArtistNames: newAlbumArtistNames,
          );
          hasTrackChanges = true;
        }
        if (newDuration != null &&
            newDuration > 0 &&
            newDuration != track.durationMs) {
          updatedTrack = updatedTrack.copyWith(durationMs: newDuration);
          hasTrackChanges = true;
        }
        if (newFormat != null &&
            newFormat.isNotEmpty &&
            newFormat != track.format) {
          updatedTrack = updatedTrack.copyWith(format: newFormat);
          hasTrackChanges = true;
        }
        if (wasExplicit) {
          if (!updatedTrack.isExplicit) {
            updatedTrack = updatedTrack.copyWith(isExplicit: true);
            hasTrackChanges = true;
          }
        } else if (newExplicit == true) {
          updatedTrack = updatedTrack.copyWith(isExplicit: true);
          hasTrackChanges = true;
        }
        if (newTrackNumber != null && newTrackNumber != track.trackNumber) {
          updatedTrack = updatedTrack.copyWith(trackNumber: newTrackNumber);
          hasTrackChanges = true;
        }
        if (newDiscNumber != null && newDiscNumber != track.discNumber) {
          updatedTrack = updatedTrack.copyWith(discNumber: newDiscNumber);
          hasTrackChanges = true;
        }
        if (newYear != null && newYear != track.year) {
          updatedTrack = updatedTrack.copyWith(year: newYear);
          hasTrackChanges = true;
        }
        if (newBitrate != null && newBitrate != track.bitrate) {
          updatedTrack = updatedTrack.copyWith(bitrate: newBitrate);
          hasTrackChanges = true;
        }
        if (newSampleRate != null && newSampleRate != track.sampleRate) {
          updatedTrack = updatedTrack.copyWith(sampleRate: newSampleRate);
          hasTrackChanges = true;
        }
        if (newGenres != null &&
            newGenres.isNotEmpty &&
            !_listEquals(newGenres, track.genres)) {
          updatedTrack = updatedTrack.copyWith(genres: newGenres);
          hasTrackChanges = true;
        }
        if (newMbzRecordingId != null &&
            newMbzRecordingId != track.musicBrainzId) {
          updatedTrack = updatedTrack.copyWith(
            musicBrainzId: newMbzRecordingId,
          );
          hasTrackChanges = true;
        }
        if (newMbzArtistId != null &&
            newMbzArtistId != track.artistMusicBrainzId) {
          updatedTrack = updatedTrack.copyWith(
            artistMusicBrainzId: newMbzArtistId,
          );
          hasTrackChanges = true;
        }
        if (newMbzAlbumId != null &&
            newMbzAlbumId != track.albumMusicBrainzId) {
          updatedTrack = updatedTrack.copyWith(
            albumMusicBrainzId: newMbzAlbumId,
          );
          hasTrackChanges = true;
        }
        if (newMbzAlbumArtistId != null &&
            newMbzAlbumArtistId != track.albumArtistMusicBrainzId) {
          updatedTrack = updatedTrack.copyWith(
            albumArtistMusicBrainzId: newMbzAlbumArtistId,
          );
          hasTrackChanges = true;
        }
        if (localArtworkPath != null && localArtworkPath != track.artworkPath) {
          updatedTrack = updatedTrack.copyWith(
            artworkPath: localArtworkPath,
            mediumArtworkPath: localArtworkPath,
          );
          hasTrackChanges = true;
        }
        if (effectivePlayCount != track.playCount) {
          updatedTrack = updatedTrack.copyWith(playCount: effectivePlayCount);
          hasTrackChanges = true;
        }

        if (hasTrackChanges) {
          final upsertRes = await _libraryRepository.upsertTrack(updatedTrack);
          upsertRes.fold(
            onFailure: (_) {},
            onSuccess: (saved) {
              updatedTrack = saved;
            },
          );
        }

        unawaited(resolveRemoteBackArtwork(updatedTrack));
        return Success(updatedTrack);
      } else if (server.serverType == ServerType.plex) {
        final token =
            await _readCredential(
              serverId,
              caller: 'syncTrackMetadata.plex(track=${track.id})',
            ) ??
            '';
        final meta = await const PlexService().getSongMetadata(
          server,
          token,
          remotePath,
        );

        if (meta == null) {
          return Success(track);
        }

        final newTitle = (meta['title'] as String?)?.trim();
        final newArtist =
            ((meta['trackArtist'] as String?) ?? (meta['artist'] as String?))
                ?.trim();
        final newAlbum = (meta['album'] as String?)?.trim();
        final newAlbumArtist = (meta['albumArtist'] as String?)?.trim();
        final newDuration = meta['durationMs'] as int?;
        final newFormat = (meta['format'] as String?)?.toLowerCase();
        final newExplicit = meta['isExplicit'] as bool?;
        final newTrackNumber = meta['trackNumber'] as int?;
        final newDiscNumber = meta['discNumber'] as int?;
        final newYear = meta['year'] as int?;
        final newBitrate = meta['bitrate'] as int?;
        final newGenres = meta['genres'] as List<String>?;

        String? localArtworkPath = track.artworkPath;
        final thumbPath = meta['thumb'] as String?;
        if (thumbPath != null && thumbPath.isNotEmpty) {
          final currentArtworkFile = localArtworkPath != null
              ? File(localArtworkPath)
              : null;
          if (currentArtworkFile == null ||
              !currentArtworkFile.existsSync() ||
              currentArtworkFile.lengthSync() == 0) {
            final artworkUrl = const PlexService().buildCoverArtUrl(
              server,
              token,
              thumbPath,
            );
            final downloadedPath = await _downloadAndCacheCoverArt(artworkUrl);
            if (downloadedPath != null && downloadedPath.isNotEmpty) {
              localArtworkPath = downloadedPath;
            }
          }
        }

        final artistName = newArtist ?? track.artist;
        final plexArtistThumb = meta['artistThumb'] as String?;
        final plexArtistId = meta['artistId'] as String?;
        if (artistName.isNotEmpty && artistName != 'Unknown Artist') {
          if (plexArtistThumb != null && plexArtistThumb.isNotEmpty) {
            unawaited(
              _processPlexArtistArtwork(
                server: server,
                token: token,
                artistName: artistName,
                artistThumb: plexArtistThumb,
              ),
            );
          }
          unawaited(
            _processPlexArtistBio(
              server: server,
              token: token,
              artistName: artistName,
              plexArtistId: plexArtistId,
            ),
          );
        }

        final newMbzRecordingId = meta['mbzRecordingId'] as String?;
        final newMbzArtistId = meta['mbzArtistId'] as String?;
        final newMbzAlbumId = meta['mbzAlbumId'] as String?;

        var hasTrackChanges = false;
        var updatedTrack = track;

        if (newTitle != null &&
            newTitle.isNotEmpty &&
            newTitle != track.title) {
          updatedTrack = updatedTrack.copyWith(title: newTitle);
          hasTrackChanges = true;
        }
        if (newArtist != null &&
            newArtist.isNotEmpty &&
            newArtist != track.artist) {
          updatedTrack = updatedTrack.copyWith(artist: newArtist);
          hasTrackChanges = true;
        }
        if (newAlbum != null &&
            newAlbum.isNotEmpty &&
            newAlbum != track.album) {
          updatedTrack = updatedTrack.copyWith(album: newAlbum);
          hasTrackChanges = true;
        }
        if (newAlbumArtist != null &&
            newAlbumArtist.isNotEmpty &&
            newAlbumArtist != track.albumArtist) {
          updatedTrack = updatedTrack.copyWith(albumArtist: newAlbumArtist);
          hasTrackChanges = true;
        }
        if (newDuration != null &&
            newDuration > 0 &&
            newDuration != track.durationMs) {
          updatedTrack = updatedTrack.copyWith(durationMs: newDuration);
          hasTrackChanges = true;
        }
        if (newFormat != null &&
            newFormat.isNotEmpty &&
            newFormat != track.format) {
          updatedTrack = updatedTrack.copyWith(format: newFormat);
          hasTrackChanges = true;
        }
        if (newTrackNumber != null && newTrackNumber != track.trackNumber) {
          updatedTrack = updatedTrack.copyWith(trackNumber: newTrackNumber);
          hasTrackChanges = true;
        }
        if (newDiscNumber != null && newDiscNumber != track.discNumber) {
          updatedTrack = updatedTrack.copyWith(discNumber: newDiscNumber);
          hasTrackChanges = true;
        }
        if (newYear != null && newYear != track.year) {
          updatedTrack = updatedTrack.copyWith(year: newYear);
          hasTrackChanges = true;
        }
        if (newBitrate != null && newBitrate != track.bitrate) {
          updatedTrack = updatedTrack.copyWith(bitrate: newBitrate);
          hasTrackChanges = true;
        }
        if (newGenres != null &&
            newGenres.isNotEmpty &&
            !_listEquals(newGenres, track.genres)) {
          updatedTrack = updatedTrack.copyWith(genres: newGenres);
          hasTrackChanges = true;
        }
        if (wasExplicit) {
          if (!updatedTrack.isExplicit) {
            updatedTrack = updatedTrack.copyWith(isExplicit: true);
            hasTrackChanges = true;
          }
        } else if (newExplicit == true) {
          updatedTrack = updatedTrack.copyWith(isExplicit: true);
          hasTrackChanges = true;
        }
        if (localArtworkPath != null && localArtworkPath != track.artworkPath) {
          updatedTrack = updatedTrack.copyWith(
            artworkPath: localArtworkPath,
            mediumArtworkPath: localArtworkPath,
          );
          hasTrackChanges = true;
        }
        if (newMbzRecordingId != null &&
            newMbzRecordingId.isNotEmpty &&
            newMbzRecordingId != track.musicBrainzId) {
          updatedTrack = updatedTrack.copyWith(
            musicBrainzId: newMbzRecordingId,
          );
          hasTrackChanges = true;
        }
        if (newMbzArtistId != null &&
            newMbzArtistId.isNotEmpty &&
            newMbzArtistId != track.artistMusicBrainzId) {
          updatedTrack = updatedTrack.copyWith(
            artistMusicBrainzId: newMbzArtistId,
          );
          hasTrackChanges = true;
        }
        if (newMbzAlbumId != null &&
            newMbzAlbumId.isNotEmpty &&
            newMbzAlbumId != track.albumMusicBrainzId) {
          updatedTrack = updatedTrack.copyWith(
            albumMusicBrainzId: newMbzAlbumId,
          );
          hasTrackChanges = true;
        }

        if (hasTrackChanges) {
          final upsertRes = await _libraryRepository.upsertTrack(updatedTrack);
          upsertRes.fold(
            onFailure: (_) {},
            onSuccess: (saved) {
              updatedTrack = saved;
            },
          );
        }

        unawaited(resolveRemoteBackArtwork(updatedTrack));
        return Success(updatedTrack);
      } else if (server.serverType == ServerType.sftp) {
        unawaited(resolveRemoteBackArtwork(track));
        return Success(track);
      }

      return Success(track);
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'syncTrackMetadata failed for ${track.id}',
      );
      return Success(track);
    }
  }

  @override
  Future<Result<Track>> reconcileRemoteTrack(Track track) async {
    try {
      // 1. Fetch full track details from SQLite so artist, album, and duration are accurately resolved
      final fullTrackRes = await _libraryRepository.getTrackById(track.id);
      final targetTrack = fullTrackRes.fold(
        onSuccess: (t) => t,
        onFailure: (_) => track,
      );

      final pathUri = Uri.parse(targetTrack.path);
      String serverId = '';
      if (pathUri.scheme == 'remote' && pathUri.host.isNotEmpty) {
        serverId = pathUri.host;
      }
      if (serverId.isEmpty && targetTrack.remotePath != null) {
        final firstServer = await (_database.select(
          _database.remoteServers,
        )..limit(1)).getSingleOrNull();
        if (firstServer != null) {
          serverId = firstServer.id;
        }
      }
      if (serverId.isEmpty) {
        return const ErrorResult(
          RemoteFailure('Cannot extract server ID from track path'),
        );
      }

      final serverRow = await (_database.select(
        _database.remoteServers,
      )..where((s) => s.id.equals(serverId))).getSingleOrNull();
      if (serverRow == null) {
        return const ErrorResult(RemoteFailure('Server not found'));
      }

      final server = EntityMappers.remoteServerFromRow(serverRow);
      final credential =
          await _readCredential(
            serverId,
            caller: 'reconcileRemoteTrack(track=${targetTrack.id})',
          ) ??
          '';

      if (server.serverType == ServerType.subsonic) {
        final match = await const SubsonicService().searchSong(
          server: server,
          password: credential,
          title: targetTrack.title,
          artist: targetTrack.artist,
          album: targetTrack.album,
          durationMs: targetTrack.durationMs,
        );

        if (match == null) {
          return const ErrorResult(RemoteFailure('Track not found on server'));
        }

        final newSongId = match['id']?.toString() ?? '';
        if (newSongId.isEmpty) {
          return const ErrorResult(
            RemoteFailure('Invalid track ID returned by server'),
          );
        }
        final suffix = (match['suffix'] as String?) ?? targetTrack.format;
        final newRemotePath = 'id:$newSongId.$suffix';
        final newPath = 'remote://$serverId/$newRemotePath';

        await (_database.update(
          _database.tracks,
        )..where((t) => t.id.equals(targetTrack.id))).write(
          db.TracksCompanion(
            path: Value(newPath),
            remotePath: Value(newRemotePath),
            isCorrupted: const Value(false),
          ),
        );

        final updatedTrack = targetTrack.copyWith(
          path: newPath,
          remotePath: newRemotePath,
          isCorrupted: false,
        );

        RemoteCacheManager.invalidateCacheStatus(track.path);
        RemoteCacheManager.invalidateCacheStatus(newPath);

        // Reconcile sibling tracks in the same album safely (scoped to target album)
        final albumId =
            match['albumId']?.toString() ?? match['parent']?.toString();
        if (albumId != null &&
            albumId.isNotEmpty &&
            targetTrack.albumId != null &&
            targetTrack.albumId!.isNotEmpty) {
          unawaited(
            _reconcileSubsonicAlbumSiblings(
              server: server,
              password: credential,
              albumId: albumId,
              serverId: serverId,
              localAlbumId: targetTrack.albumId!,
              localArtistId: targetTrack.artistId,
            ),
          );
        }

        return Success(updatedTrack);
      } else if (server.serverType == ServerType.plex) {
        final match = await const PlexService().searchSong(
          server: server,
          token: credential,
          title: targetTrack.title,
          artist: targetTrack.artist,
          album: targetTrack.album,
          durationMs: targetTrack.durationMs,
        );
        if (match == null) {
          return const ErrorResult(RemoteFailure('Track not found on server'));
        }
        final newPartKey = match['partKey'] as String?;
        if (newPartKey == null || newPartKey.isEmpty) {
          return const ErrorResult(
            RemoteFailure('No part key found for track'),
          );
        }
        final newRemotePath = newPartKey;
        final newPath = 'remote://$serverId/$newRemotePath';

        await (_database.update(
          _database.tracks,
        )..where((t) => t.id.equals(targetTrack.id))).write(
          db.TracksCompanion(
            path: Value(newPath),
            remotePath: Value(newRemotePath),
            isCorrupted: const Value(false),
          ),
        );

        final updatedTrack = targetTrack.copyWith(
          path: newPath,
          remotePath: newRemotePath,
          isCorrupted: false,
        );

        RemoteCacheManager.invalidateCacheStatus(track.path);
        RemoteCacheManager.invalidateCacheStatus(newPath);

        return Success(updatedTrack);
      }

      return const ErrorResult(
        RemoteFailure('Server type not supported for reconciliation'),
      );
    } catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'reconcileRemoteTrack failed for ${track.id}',
      );
      return ErrorResult(RemoteFailure(e.toString()));
    }
  }

  /// Pulls album favorite states from Navidrome/Subsonic or Plex and reconciles
  /// `albums.is_favorite` for local albums mapped via [remoteAlbumIdToTrackIds].
  ///
  /// Local-only albums are never modified, and if the remote query fails no
  /// local favorite states are overwritten. Returns the number of updated rows.
  @visibleForTesting
  Future<int> syncRemoteAlbumFavorites({
    required RemoteServer server,
    required String credential,
    required Map<String, Set<String>> remoteAlbumIdToTrackIds,
    http.Client? client,
  }) async {
    if (remoteAlbumIdToTrackIds.isEmpty) return 0;
    try {
      Set<String>? starredRemoteAlbumIds;
      if (server.serverType == ServerType.subsonic) {
        starredRemoteAlbumIds = await const SubsonicService()
            .getStarredAlbumIds(server, credential, client: client);
      } else if (server.serverType == ServerType.plex) {
        starredRemoteAlbumIds = await const PlexService().getStarredAlbumIds(
          server,
          credential,
          client: client,
        );
      } else {
        return 0;
      }

      if (starredRemoteAlbumIds == null) {
        return 0;
      }

      final allTrackIds = remoteAlbumIdToTrackIds.values
          .expand((ids) => ids)
          .toSet()
          .toList(growable: false);
      if (allTrackIds.isEmpty) return 0;

      final trackIdToLocalAlbumId = <String, String>{};
      for (var i = 0; i < allTrackIds.length; i += 300) {
        final chunk = allTrackIds.sublist(
          i,
          math.min(i + 300, allTrackIds.length),
        );
        final rows = await (_database.select(
          _database.tracks,
        )..where((t) => t.id.isIn(chunk))).get();
        for (final row in rows) {
          final albId = row.albumId;
          if (albId != null && albId.isNotEmpty) {
            trackIdToLocalAlbumId[row.id] = albId;
          }
        }
      }

      final localAlbumDesired = <String, bool>{};
      for (final entry in remoteAlbumIdToTrackIds.entries) {
        final isStarred = starredRemoteAlbumIds.contains(entry.key);
        for (final trackId in entry.value) {
          final localAlbumId = trackIdToLocalAlbumId[trackId];
          if (localAlbumId == null) continue;
          if (isStarred) {
            localAlbumDesired[localAlbumId] = true;
          } else {
            localAlbumDesired.putIfAbsent(localAlbumId, () => false);
          }
        }
      }

      if (localAlbumDesired.isEmpty) return 0;

      final localAlbumIds = localAlbumDesired.keys.toList(growable: false);
      final toFavorite = <String>[];
      final toUnfavorite = <String>[];

      for (var i = 0; i < localAlbumIds.length; i += 300) {
        final chunk = localAlbumIds.sublist(
          i,
          math.min(i + 300, localAlbumIds.length),
        );
        final rows = await (_database.select(
          _database.albums,
        )..where((a) => a.id.isIn(chunk))).get();
        for (final row in rows) {
          final desired = localAlbumDesired[row.id];
          if (desired == null || row.isFavorite == desired) continue;
          if (desired) {
            toFavorite.add(row.id);
          } else {
            toUnfavorite.add(row.id);
          }
        }
      }

      if (toFavorite.isEmpty && toUnfavorite.isEmpty) return 0;

      await _database.transaction(() async {
        for (var i = 0; i < toFavorite.length; i += 300) {
          final chunk = toFavorite.sublist(
            i,
            math.min(i + 300, toFavorite.length),
          );
          await (_database.update(_database.albums)
                ..where((a) => a.id.isIn(chunk)))
              .write(const db.AlbumsCompanion(isFavorite: Value(true)));
        }
        for (var i = 0; i < toUnfavorite.length; i += 300) {
          final chunk = toUnfavorite.sublist(
            i,
            math.min(i + 300, toUnfavorite.length),
          );
          await (_database.update(_database.albums)
                ..where((a) => a.id.isIn(chunk)))
              .write(const db.AlbumsCompanion(isFavorite: Value(false)));
        }
      });

      return toFavorite.length + toUnfavorite.length;
    } catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'syncRemoteAlbumFavorites failed for server ${server.id}',
      );
      return 0;
    }
  }

  @override
  Future<Result<bool>> setRemoteTrackFavorite(
    Track track, {
    required bool isFavorite,
  }) async {
    try {
      final details = await _resolveRemoteTrackDetails(track);
      if (details == null) {
        return const ErrorResult(
          RemoteFailure('Track is not from a remote server'),
        );
      }
      final (serverId, remotePath) = details;
      final serverRow = await (_database.select(
        _database.remoteServers,
      )..where((s) => s.id.equals(serverId))).getSingleOrNull();
      if (serverRow == null) {
        return const ErrorResult(RemoteFailure('Server not found'));
      }
      final server = EntityMappers.remoteServerFromRow(serverRow);
      final credential =
          await _readCredential(
            serverId,
            caller: 'setRemoteTrackFavorite(track=${track.id})',
          ) ??
          '';

      if (server.serverType == ServerType.subsonic) {
        final ok = isFavorite
            ? await const SubsonicService().star(
                server,
                credential,
                trackId: remotePath,
              )
            : await const SubsonicService().unstar(
                server,
                credential,
                trackId: remotePath,
              );
        return Success(ok);
      } else if (server.serverType == ServerType.plex) {
        final ok = isFavorite
            ? await const PlexService().star(server, credential, remotePath)
            : await const PlexService().unstar(server, credential, remotePath);
        return Success(ok);
      }
      return const ErrorResult(
        RemoteFailure('Server type does not support starring'),
      );
    } catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'setRemoteTrackFavorite failed for ${track.id}',
      );
      return ErrorResult(RemoteFailure(e.toString()));
    }
  }

  Future<void> _reconcileSubsonicAlbumSiblings({
    required RemoteServer server,
    required String password,
    required String albumId,
    required String serverId,
    required String localAlbumId,
    String? localArtistId,
  }) async {
    try {
      final entries = await const SubsonicService().listEntries(
        server,
        password,
        'id:$albumId',
      );
      if (entries.isEmpty) return;

      final prefix = 'remote://$serverId/';
      for (final entry in entries) {
        if (entry.isDirectory) continue;
        final songTitle = entry.name.toLowerCase().trim();
        final query = _database.select(_database.tracks)
          ..where(
            (t) =>
                t.title.lower().equals(songTitle) &
                t.albumId.equals(localAlbumId) &
                t.path.like('$prefix%') &
                t.deleteAtMs.isNull(),
          );
        if (localArtistId != null && localArtistId.isNotEmpty) {
          query.where((t) => t.artistId.equals(localArtistId));
        }
        final matchingTracks = await query.get();

        for (final t in matchingTracks) {
          if (t.remotePath != entry.path) {
            final newPath = '$prefix${entry.path}';
            await (_database.update(
              _database.tracks,
            )..where((row) => row.id.equals(t.id))).write(
              db.TracksCompanion(
                path: Value(newPath),
                remotePath: Value(entry.path),
                isCorrupted: const Value(false),
              ),
            );
            RemoteCacheManager.invalidateCacheStatus(t.path);
            RemoteCacheManager.invalidateCacheStatus(newPath);
          }
        }
      }
    } catch (_) {}
  }

  @override
  Future<String?> resolveRemoteBackArtwork(Track track) async {
    try {
      if (!track.isRemote) return null;

      // 0. Check SQLite database first
      final existingBack = await _database.getTrackArtwork(
        track.id,
        type: PictureType.coverBack,
      );
      if (existingBack != null) {
        final artPath =
            existingBack.largePath ??
            existingBack.mediumPath ??
            existingBack.sourcePath;
        final resolved = AppPathResolver.resolve(artPath);
        final frontPath = track.artworkPath != null
            ? AppPathResolver.resolve(track.artworkPath!)
            : null;
        final isFrontContaminatedWithBack =
            frontPath != null &&
            (frontPath == resolved ||
                frontPath.contains('_back') ||
                (File(frontPath).existsSync() &&
                    File(resolved).existsSync() &&
                    File(frontPath).lengthSync() > 0 &&
                    File(frontPath).lengthSync() ==
                        File(resolved).lengthSync() &&
                    ArtworkExtractor.areBytesIdentical(
                      File(frontPath).readAsBytesSync(),
                      File(resolved).readAsBytesSync(),
                    )));

        if (!isFrontContaminatedWithBack && File(resolved).existsSync()) {
          return resolved;
        }
      }

      final details = await _resolveRemoteTrackDetails(track);
      if (details == null) return null;

      final (serverId, remotePath) = details;

      // 1. Check local completed download jobs
      final completedJob =
          await (_database.select(_database.downloadJobs)
                ..where(
                  (j) =>
                      j.serverId.equals(serverId) &
                      j.remotePath.equals(remotePath) &
                      j.status.equalsValue(DownloadStatus.completed),
                )
                ..limit(1))
              .getSingleOrNull();

      if (completedJob != null &&
          completedJob.localPath.isNotEmpty &&
          File(completedJob.localPath).existsSync()) {
        final localFile = File(completedJob.localPath);
        final resolved = await ArtworkExtractor.resolveBackArtwork(
          localFile,
          trackId: track.id,
          frontArtworkPath: track.artworkPath,
          cacheKey: track.id,
        );
        if (resolved != null && File(resolved).existsSync()) {
          return resolved;
        }
      }

      // 2. Check cached file in RemoteCacheManager
      for (final quality in AudioQuality.values) {
        final cacheFile = await _cacheManager.getCacheFile(
          serverId,
          remotePath,
          quality: quality,
        );
        if (cacheFile.existsSync() && cacheFile.lengthSync() > 0) {
          final resolved = await ArtworkExtractor.resolveBackArtwork(
            cacheFile,
            trackId: track.id,
            frontArtworkPath: track.artworkPath,
            cacheKey: track.id,
          );
          if (resolved != null && File(resolved).existsSync()) {
            return resolved;
          }
        }
      }

      if (ConnectivityService().isOffline) return null;

      final serverRow = await (_database.select(
        _database.remoteServers,
      )..where((s) => s.id.equals(serverId))).getSingleOrNull();
      if (serverRow == null) return null;

      final server = EntityMappers.remoteServerFromRow(serverRow);
      final credential =
          await _readCredential(
            serverId,
            caller: 'resolveRemoteBackArtwork(track=${track.id})',
          ) ??
          '';

      if (server.serverType == ServerType.sftp) {
        return await _resolveSftpBackArtwork(
          server: server,
          credential: credential,
          remotePath: remotePath,
          trackId: track.id,
          albumId: track.albumId,
        );
      } else if (server.serverType == ServerType.subsonic ||
          server.serverType == ServerType.plex) {
        return await _resolveStreamBackArtwork(
          server: server,
          credential: credential,
          track: track,
          remotePath: remotePath,
        );
      }

      return null;
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'resolveRemoteBackArtwork failed for ${track.id}',
      );
      return null;
    }
  }

  Future<String?> _resolveSftpBackArtwork({
    required RemoteServer server,
    required String credential,
    required String remotePath,
    required String trackId,
    String? albumId,
  }) async {
    SSHClient? client;
    try {
      client = await _connect(server.id);
      final sftp = await client.sftp();
      final parentDir = p.posix.dirname(remotePath);

      final items = await sftp.listdir(parentDir);
      final validExtensions = ['.jpg', '.jpeg', '.png', '.webp'];
      final backRegex = RegExp(
        r'(^|[_\-\s.])(back|rear|tray|inlay|reverse)($|[_\-\s.])',
        caseSensitive: false,
      );

      final audioBaseName = p.posix
          .basenameWithoutExtension(remotePath)
          .toLowerCase()
          .trim();
      final imageItems = items.where((it) {
        final ext = p.posix.extension(it.filename).toLowerCase();
        return validExtensions.contains(ext);
      }).toList();

      SftpName? bestMatch;

      // Priority 1: priorityBackNames
      for (final pName in ArtworkExtractor.priorityBackNames) {
        for (final item in imageItems) {
          final base = p.posix
              .basenameWithoutExtension(item.filename)
              .toLowerCase()
              .trim();
          if (base == pName) {
            bestMatch = item;
            break;
          }
        }
        if (bestMatch != null) break;
      }

      // Priority 2: audio file basename + _back
      if (bestMatch == null && audioBaseName.isNotEmpty) {
        for (final item in imageItems) {
          final base = p.posix
              .basenameWithoutExtension(item.filename)
              .toLowerCase()
              .trim();
          if (base == '${audioBaseName}_back' ||
              base == '$audioBaseName-back' ||
              base == '$audioBaseName back') {
            bestMatch = item;
            break;
          }
        }
      }

      // Priority 3: regex match
      if (bestMatch == null) {
        for (final item in imageItems) {
          final base = p.posix
              .basenameWithoutExtension(item.filename)
              .toLowerCase()
              .trim();
          if (backRegex.hasMatch(base)) {
            bestMatch = item;
            break;
          }
        }
      }

      if (bestMatch != null) {
        final remoteImgPath = p.posix.join(parentDir, bestMatch.filename);
        final remoteFile = await sftp.open(remoteImgPath);
        final builder = BytesBuilder();
        await for (final chunk in remoteFile.read()) {
          builder.add(chunk);
        }
        final bytes = builder.toBytes();
        if (ArtworkExtractor.isValidImageBytes(bytes)) {
          final ext = p.posix.extension(bestMatch.filename);
          final saved = await ArtworkExtractor.saveArtworkBytes(
            bytes,
            ext,
            suffix: '_back',
          );
          if (saved != null) {
            await ArtworkExtractor.saveTrackArtworkToDatabase(
              trackId: trackId,
              artworkPath: saved,
              pictureType: PictureType.coverBack,
              albumId: albumId,
            );
            return saved;
          }
        }
      }

      // 2. If no companion image found, probe the remote audio file (up to 6 MB)
      final remoteAudio = await sftp.open(remotePath);
      final builder = BytesBuilder(copy: false);
      int lastCheckBytes = 0;
      await for (final chunk in remoteAudio.read()) {
        builder.add(chunk);
        if (builder.length >= 6291456) break;
        if (builder.length >= 32768 &&
            (builder.length - lastCheckBytes >= 131072 ||
                lastCheckBytes == 0)) {
          lastCheckBytes = builder.length;
          final current = builder.toBytes();
          final hasBack =
              ArtworkExtractor.extractEmbeddedBackArtworkFromBytes(current) !=
              null;
          final hasFront =
              ArtworkExtractor.extractEmbeddedFrontArtworkFromBytes(current) !=
              null;
          if (ArtworkExtractor.hasExceededAudioMetadata(current) ||
              (hasBack && hasFront)) {
            break;
          }
        }
      }
      final headerBytes = builder.takeBytes();
      if (headerBytes.isNotEmpty) {
        final probeResult = _audioTagProber.parseTagBytes(headerBytes);
        if (probeResult.isExplicit) {
          unawaited(
            (_database.update(_database.tracks)
                  ..where((t) => t.id.equals(trackId)))
                .write(const db.TracksCompanion(isExplicit: Value(true))),
          );
        }

        // 1. Extract embedded Front cover if present
        final embeddedFront = headerBytes.length > 131072
            ? await Isolate.run(
                () => ArtworkExtractor.extractEmbeddedFrontArtworkFromBytes(
                  headerBytes,
                ),
              )
            : ArtworkExtractor.extractEmbeddedFrontArtworkFromBytes(
                headerBytes,
              );
        if (embeddedFront != null && embeddedFront.isNotEmpty) {
          final savedFront = await ArtworkExtractor.saveArtworkBytes(
            embeddedFront,
            '.jpg',
            suffix: '',
          );
          if (savedFront != null) {
            await ArtworkExtractor.saveTrackArtworkToDatabase(
              trackId: trackId,
              artworkPath: savedFront,
              pictureType: PictureType.coverFront,
              albumId: albumId,
            );
          }
        }

        // 2. Extract embedded Back cover if present
        final embedded = headerBytes.length > 131072
            ? await Isolate.run(
                () => ArtworkExtractor.extractEmbeddedBackArtworkFromBytes(
                  headerBytes,
                ),
              )
            : ArtworkExtractor.extractEmbeddedBackArtworkFromBytes(headerBytes);
        if (embedded != null && embedded.isNotEmpty) {
          final saved = await ArtworkExtractor.saveArtworkBytes(
            embedded,
            '.jpg',
            suffix: '_back',
          );
          if (saved != null) {
            await ArtworkExtractor.saveTrackArtworkToDatabase(
              trackId: trackId,
              artworkPath: saved,
              pictureType: PictureType.coverBack,
              albumId: albumId,
            );
            return saved;
          }
        }
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: '_resolveSftpBackArtwork failed for track $trackId',
      );
    } finally {
      client?.close();
    }
    return null;
  }

  Future<String?> _resolveStreamBackArtwork({
    required RemoteServer server,
    required String credential,
    required Track track,
    required String remotePath,
  }) async {
    try {
      final urlsToTry = <(String, Map<String, String>?)>[];

      if (server.serverType == ServerType.subsonic) {
        // Priority 1: download.view (serves the untranscoded original file with all embedded tags)
        final downloadUrl = const SubsonicService().buildDownloadUrl(
          server,
          credential,
          remotePath,
        );
        urlsToTry.add((downloadUrl, null));

        // Priority 2: stream.view fallback
        final streamUrl = const SubsonicService().buildStreamUrl(
          server,
          credential,
          remotePath,
          quality: AudioQuality.lossless,
        );
        if (streamUrl != downloadUrl) {
          urlsToTry.add((streamUrl, null));
        }
      } else if (server.serverType == ServerType.plex) {
        const plex = PlexService();
        final downloadUrl = await plex.resolveDownloadUrl(
          server,
          credential,
          remotePath,
          quality: AudioQuality.lossless,
        );
        if (downloadUrl != null) {
          urlsToTry.add((downloadUrl, plex.downloadHeaders(credential)));
        }
        final streamUrl = plex.buildStreamUrl(
          server,
          credential,
          remotePath,
          quality: AudioQuality.lossless,
        );
        if (streamUrl != downloadUrl) {
          urlsToTry.add((streamUrl, plex.downloadHeaders(credential)));
        }
      } else {
        final streamUrl =
            await RemoteStreamResolver(
              storageGuard: _storageGuard,
            ).resolvePlayableUri(
              track: track,
              server: server,
              password: credential,
              quality: AudioQuality.lossless,
            );
        urlsToTry.add((streamUrl, null));
      }

      for (final (url, headers) in urlsToTry) {
        // If it resolved to a local cached file:
        if (!url.startsWith('http://') && !url.startsWith('https://')) {
          final localFile = File(url);
          if (localFile.existsSync()) {
            final res = await ArtworkExtractor.resolveBackArtwork(
              localFile,
              trackId: track.id,
              frontArtworkPath: track.artworkPath,
              cacheKey: track.id,
            );
            if (res != null) return res;
          }
          continue;
        }

        // Probe stream header bytes via HTTP Range request (up to 6 MB)
        final headerBytes = await _audioTagProber.probeStreamBytes(
          url,
          headers: headers,
          maxBytes: 6291456,
          shouldStop: (accumulated) {
            if (ArtworkExtractor.hasExceededAudioMetadata(accumulated)) {
              return true;
            }
            final hasBack =
                ArtworkExtractor.extractEmbeddedBackArtworkFromBytes(
                  accumulated,
                ) !=
                null;
            final hasFront =
                ArtworkExtractor.extractEmbeddedFrontArtworkFromBytes(
                  accumulated,
                ) !=
                null;
            return hasBack && hasFront;
          },
        );

        if (headerBytes != null && headerBytes.isNotEmpty) {
          final probeResult = _audioTagProber.parseTagBytes(headerBytes);
          if (probeResult.isExplicit) {
            unawaited(
              (_database.update(_database.tracks)
                    ..where((t) => t.id.equals(track.id)))
                  .write(const db.TracksCompanion(isExplicit: Value(true))),
            );
          }
          // 1. Extract embedded Front cover if present
          final embeddedFront = headerBytes.length > 131072
              ? await Isolate.run(
                  () => ArtworkExtractor.extractEmbeddedFrontArtworkFromBytes(
                    headerBytes,
                  ),
                )
              : ArtworkExtractor.extractEmbeddedFrontArtworkFromBytes(
                  headerBytes,
                );
          if (embeddedFront != null && embeddedFront.isNotEmpty) {
            final savedFront = await ArtworkExtractor.saveArtworkBytes(
              embeddedFront,
              '.jpg',
              suffix: '',
            );
            if (savedFront != null) {
              await ArtworkExtractor.saveTrackArtworkToDatabase(
                trackId: track.id,
                artworkPath: savedFront,
                pictureType: PictureType.coverFront,
                albumId: track.albumId,
              );
            }
          }

          // 2. Extract embedded Back cover if present
          final embedded = headerBytes.length > 131072
              ? await Isolate.run(
                  () => ArtworkExtractor.extractEmbeddedBackArtworkFromBytes(
                    headerBytes,
                  ),
                )
              : ArtworkExtractor.extractEmbeddedBackArtworkFromBytes(
                  headerBytes,
                );
          if (embedded != null && embedded.isNotEmpty) {
            final savedPath = await ArtworkExtractor.saveArtworkBytes(
              embedded,
              '.jpg',
              suffix: '_back',
            );
            if (savedPath != null) {
              await ArtworkExtractor.saveTrackArtworkToDatabase(
                trackId: track.id,
                artworkPath: savedPath,
                pictureType: PictureType.coverBack,
                albumId: track.albumId,
              );
              return savedPath;
            }
          }
        }
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: '_resolveStreamBackArtwork failed for ${track.id}',
      );
    }
    return null;
  }

  @override
  Future<int> resolveMissingRemoteBackArtworks({int maxConcurrency = 2}) async {
    try {
      if (ConnectivityService().isOffline) return 0;

      final allRemoteTracks = await (_database.select(
        _database.tracks,
      )..where((t) => t.path.like('remote://%'))).get();

      if (allRemoteTracks.isEmpty) return 0;

      final existingBackTrackIds =
          (await (_database.select(_database.trackArtworks)
                    ..where((ta) => ta.type.equalsValue(PictureType.coverBack)))
                  .get())
              .map((ta) => ta.trackId)
              .toSet();

      final missingTracks = allRemoteTracks
          .where((t) => !existingBackTrackIds.contains(t.id))
          .map(EntityMappers.trackFromRow)
          .toList();

      if (missingTracks.isEmpty) return 0;

      int resolvedCount = 0;
      for (int i = 0; i < missingTracks.length; i += maxConcurrency) {
        final chunk = missingTracks.sublist(
          i,
          math.min(i + maxConcurrency, missingTracks.length),
        );
        final results = await Future.wait(
          chunk.map((t) => resolveRemoteBackArtwork(t)),
        );
        resolvedCount += results.where((r) => r != null).length;
      }

      return resolvedCount;
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'resolveMissingRemoteBackArtworks failed',
      );
      return 0;
    }
  }

  @override
  Future<void> processQueue() async {
    if (_processing) {
      return;
    }
    _processing = true;
    try {
      // Find all running jobs from the database
      final dbRunning = await (_database.select(
        _database.downloadJobs,
      )..where((j) => j.status.equalsValue(.running))).get();

      // Filter to find those that are NOT active in memory (stale)
      final staleJobIds = dbRunning
          .map((j) => j.id)
          .where((id) => !_activeJobs.containsKey(id))
          .toList();

      if (staleJobIds.isNotEmpty) {
        final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
        await (_database.update(
          _database.downloadJobs,
        )..where((j) => j.id.isIn(staleJobIds))).write(
          db.DownloadJobsCompanion(
            status: const Value(.queued),
            updatedAtMs: Value(nowMs),
          ),
        );
      }

      final settings = await (_database.select(
        _database.playerSettings,
      )..where((s) => s.id.equals('default'))).getSingle();
      final maxConcurrent = settings.maxConcurrentDownloads;

      if (settings.downloadOverWifiOnly) {
        final isWifi = await ConnectivityService().isWifiConnection();
        if (!isWifi) {
          return;
        }
      }

      while (true) {
        final runningJobs = await (_database.select(
          _database.downloadJobs,
        )..where((j) => j.status.equalsValue(.running))).get();

        if (runningJobs.length >= maxConcurrent) {
          break;
        }

        final job =
            await (_database.select(_database.downloadJobs)
                  ..where((j) => j.status.equalsValue(.queued))
                  ..orderBy([(j) => OrderingTerm.asc(j.createdAtMs)])
                  ..limit(1))
                .getSingleOrNull();

        if (job == null) {
          break;
        }

        // Stop draining the queue if storage headroom is already exhausted.
        try {
          await _storageGuard.ensureCanDownload(targetPath: job.localPath);
        } on InsufficientStorageException catch (e) {
          await _failQueuedJobsForStorage(e.message);
          break;
        }

        // Set status to running immediately to claim it
        final now = DateTime.now().toUtc().millisecondsSinceEpoch;
        await (_database.update(
          _database.downloadJobs,
        )..where((j) => j.id.equals(job.id))).write(
          db.DownloadJobsCompanion(
            status: const Value(.running),
            updatedAtMs: Value(now),
          ),
        );

        // Run the job in the background asynchronously
        unawaited(_runJob(job.id));
      }
    } on StateError catch (error, stack) {
      // Ignore database-closed errors during shutdown/teardown.
      if (!error.message.contains('closing')) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'processQueue failed',
        );
      }
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'processQueue failed',
      );
    } finally {
      _processing = false;
    }
  }

  Future<void> _runJob(String jobId) async {
    var job = await (_database.select(
      _database.downloadJobs,
    )..where((j) => j.id.equals(jobId))).getSingle();

    // Re-anchor localPath to active sandbox container (e.g. on iOS after app rebuild/rotation).
    final resolvedPath = AppPathResolver.resolve(job.localPath);
    if (resolvedPath != job.localPath) {
      await (_database.update(
        _database.downloadJobs,
      )..where((j) => j.id.equals(jobId))).write(
        db.DownloadJobsCompanion(
          localPath: Value(resolvedPath),
          updatedAtMs: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
        ),
      );
      job = job.copyWith(localPath: resolvedPath);
    }

    // Sanitize reserved path characters (e.g. Subsonic `id:123.mp3`).
    final safeFileName = p
        .basename(job.localPath)
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final safeLocalPath = p.join(p.dirname(job.localPath), safeFileName);
    if (safeLocalPath != job.localPath) {
      await (_database.update(
        _database.downloadJobs,
      )..where((j) => j.id.equals(jobId))).write(
        db.DownloadJobsCompanion(
          localPath: Value(safeLocalPath),
          updatedAtMs: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
        ),
      );
      job = job.copyWith(localPath: safeLocalPath);
    }

    if (job.id.startsWith('rss_dl_')) {
      final epId = job.id.replaceFirst('rss_dl_', '');
      final epRow = await (_database.select(
        _database.rssEpisodes,
      )..where((e) => e.id.equals(epId))).getSingleOrNull();

      final displayName =
          (job.displayName != null && job.displayName!.trim().isNotEmpty)
          ? job.displayName!.trim()
          : (epRow?.title ?? p.basename(job.localPath));

      await _keepAlive.acquire(title: 'Downloading', body: displayName);
      _activeJobs[jobId] = _ActiveJob();
      unawaited(_syncKeepAlive());

      final settingsRow = await (_database.select(
        _database.playerSettings,
      )..where((s) => s.id.equals('default'))).getSingleOrNull();
      final requiresWiFi = settingsRow?.downloadOverWifiOnly ?? false;
      var stoppedForStorage = false;

      try {
        await _storageGuard.ensureCanDownload(
          targetPath: job.localPath,
          jobId: jobId,
        );
        final success = await _backgroundHttp.downloadToFile(
          jobId: jobId,
          url: job.remotePath,
          targetFilePath: job.localPath,
          displayName: displayName,
          requiresWiFi: requiresWiFi,
          storageGuard: _storageGuard,
          onProgress: (progress) {
            _progressService?.updateProgress(
              id: jobId,
              title: displayName,
              progress: progress,
            );
            _database.update(_database.downloadJobs)
              ..where((j) => j.id.equals(jobId))
              ..write(
                db.DownloadJobsCompanion(
                  progress: Value(progress),
                  updatedAtMs: Value(
                    DateTime.now().toUtc().millisecondsSinceEpoch,
                  ),
                ),
              );
          },
        );

        if (success || File(job.localPath).existsSync()) {
          if (epRow != null) {
            await (_database.update(
              _database.rssEpisodes,
            )..where((e) => e.id.equals(epId))).write(
              const db.RssEpisodesCompanion(isDownloaded: Value(true)),
            );
          }
          await (_database.update(
            _database.downloadJobs,
          )..where((j) => j.id.equals(jobId))).write(
            db.DownloadJobsCompanion(
              status: const Value(.completed),
              progress: const Value(1.0),
              errorMessage: const Value(null),
              updatedAtMs: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
            ),
          );
        } else {
          final currentJob = await (_database.select(
            _database.downloadJobs,
          )..where((j) => j.id.equals(jobId))).getSingleOrNull();
          if (currentJob?.status != .cancelled) {
            await (_database.update(
              _database.downloadJobs,
            )..where((j) => j.id.equals(jobId))).write(
              db.DownloadJobsCompanion(
                status: const Value(.failed),
                errorMessage: const Value('Download failed'),
                updatedAtMs: Value(
                  DateTime.now().toUtc().millisecondsSinceEpoch,
                ),
              ),
            );
          }
        }
      } catch (error, stack) {
        final isStorageError = DownloadStorageGuard.isOutOfSpaceError(error);
        if (!isStorageError) {
          CrashlyticsService.recordNonFatal(
            error,
            stack,
            reason: 'RSS episode download failed ($jobId)',
          );
        }
        final storageMessage = error is InsufficientStorageException
            ? error.message
            : (isStorageError
                  ? DownloadStorageGuard.diskFullException(error).message
                  : error.toString());
        final currentJob = await (_database.select(
          _database.downloadJobs,
        )..where((j) => j.id.equals(jobId))).getSingleOrNull();
        if (currentJob?.status != .cancelled) {
          await (_database.update(
            _database.downloadJobs,
          )..where((j) => j.id.equals(jobId))).write(
            db.DownloadJobsCompanion(
              status: const Value(.failed),
              errorMessage: Value(storageMessage),
              updatedAtMs: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
            ),
          );
        }
        if (isStorageError) {
          stoppedForStorage = true;
          await _failQueuedJobsForStorage(storageMessage);
        }
      } finally {
        _storageGuard.releaseReservation(jobId);
        _activeJobs.remove(jobId)?.dispose();
        unawaited(_progressService?.endProgress(id: jobId));
        unawaited(_syncKeepAlive());
        if (!stoppedForStorage) {
          unawaited(processQueue());
        }
      }
      return;
    }

    var keepAliveAcquired = false;
    var stoppedForStorage = false;
    try {
      final storageStatus = await _storageGuard.ensureCanDownload(
        targetPath: job.localPath,
        jobId: jobId,
      );
      final server = await (_database.select(
        _database.remoteServers,
      )..where((s) => s.id.equals(job.serverId))).getSingleOrNull();
      if (server == null) {
        throw Exception('Server not found');
      }

      final password = await _readCredential(
        job.serverId,
        caller: '_runJob(job=$jobId)',
      );
      if (password == null || password.isEmpty) {
        _logCredentialEvent(
          '_runJob ABORT: missing credentials for serverId=${job.serverId}, jobId=$jobId',
        );
        throw Exception('Missing credentials');
      }

      final remoteServer = EntityMappers.remoteServerFromRow(server);
      final settingsRow = await (_database.select(
        _database.playerSettings,
      )..where((s) => s.id.equals('default'))).getSingleOrNull();
      final downloadQuality =
          settingsRow?.downloadQuality ?? AudioQuality.lossless;
      final useLossyTranscode =
          downloadQuality.isLossy &&
          (remoteServer.serverType == .subsonic ||
              remoteServer.serverType == .plex);

      if (useLossyTranscode) {
        final mp3Path = p.setExtension(job.localPath, '.mp3');
        if (mp3Path != job.localPath) {
          await (_database.update(
            _database.downloadJobs,
          )..where((j) => j.id.equals(jobId))).write(
            db.DownloadJobsCompanion(
              localPath: Value(mp3Path),
              updatedAtMs: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
            ),
          );
          job = job.copyWith(localPath: mp3Path);
        }
      }

      final displayName =
          (job.displayName != null && job.displayName!.trim().isNotEmpty)
          ? job.displayName!.trim()
          : p.basename(job.localPath);

      await _keepAlive.acquire(title: 'Downloading', body: displayName);
      keepAliveAcquired = true;
      _activeJobs[jobId] = _ActiveJob();
      unawaited(_syncKeepAlive());

      if (remoteServer.serverType == .subsonic) {
        final tempFile = File('${job.localPath}.tmp');
        final success = await _downloadSubsonic(
          jobId: jobId,
          server: remoteServer,
          password: password,
          remotePath: job.remotePath,
          tempPath: tempFile.path,
          displayName: displayName,
          quality: downloadQuality,
          requiresWiFi: settingsRow?.downloadOverWifiOnly ?? false,
        );
        if (!success) {
          throw Exception(
            'Subsonic download failed for track ${job.remotePath}',
          );
        }
        final targetFile = File(job.localPath);
        if (targetFile.existsSync()) await targetFile.delete();
        await tempFile.rename(job.localPath);
      } else if (remoteServer.serverType == .plex) {
        final tempFile = File('${job.localPath}.tmp');
        final success = await _downloadPlex(
          jobId: jobId,
          server: remoteServer,
          token: password,
          remotePath: job.remotePath,
          tempPath: tempFile.path,
          displayName: displayName,
          quality: downloadQuality,
          requiresWiFi: settingsRow?.downloadOverWifiOnly ?? false,
        );
        if (!success) {
          throw Exception('Plex download failed for item ${job.remotePath}');
        }
        final targetFile = File(job.localPath);
        if (targetFile.existsSync()) await targetFile.delete();
        await tempFile.rename(job.localPath);
      } else {
        final receivePort = ReceivePort();
        final isolate = await Isolate.spawn(
          _downloadIsolateEntrypoint,
          _DownloadParams(
            host: server.host,
            port: server.port,
            username: server.username,
            password: password,
            remotePath: job.remotePath,
            localPath: job.localPath,
            sendPort: receivePort.sendPort,
            maxAllowedBytes: storageStatus.maxAllowedDownloadBytes,
            minFreeReserveBytes: storageStatus.minFreeReserveBytes,
            downloadLimitBytes: storageStatus.downloadLimitBytes,
            availableDeviceBytes: storageStatus.availableDeviceBytes,
            usedDownloadBytes: storageStatus.usedDownloadBytes,
            reservedInFlightBytes: storageStatus.reservedInFlightBytes,
          ),
        );

        _activeJobs[jobId] = _ActiveJob(
          isolate: isolate,
          receivePort: receivePort,
        );

        double lastReportedProgress = 0.0;
        final completer = Completer<void>();

        receivePort.listen(
          (message) async {
            if (message is Map) {
              final type = message['type'];
              if (type == 'progress') {
                final progress = message['value'] as double;
                if (progress - lastReportedProgress > 0.05 || progress == 1.0) {
                  lastReportedProgress = progress;
                  _progressService?.updateProgress(
                    id: jobId,
                    title: displayName,
                    progress: progress,
                  );
                  await (_database.update(
                    _database.downloadJobs,
                  )..where((j) => j.id.equals(jobId))).write(
                    db.DownloadJobsCompanion(
                      progress: Value(progress),
                      updatedAtMs: Value(
                        DateTime.now().toUtc().millisecondsSinceEpoch,
                      ),
                    ),
                  );
                }
              } else if (type == 'success') {
                if (!completer.isCompleted) {
                  completer.complete();
                }
              } else if (type == 'storage_error') {
                if (!completer.isCompleted) {
                  final reasonName = message['reason'] as String?;
                  final reason = StorageBlockReason.values.firstWhere(
                    (r) => r.name == reasonName,
                    orElse: () => StorageBlockReason.lowDeviceSpace,
                  );
                  completer.completeError(
                    InsufficientStorageException(
                      reason: reason,
                      message:
                          (message['message'] as String?) ??
                          DownloadStorageGuard.diskFullException().message,
                    ),
                  );
                }
              } else if (type == 'error') {
                if (!completer.isCompleted) {
                  completer.completeError(Exception(message['message']));
                }
              }
            }
          },
          onError: (err) {
            if (!completer.isCompleted) {
              completer.completeError(
                err is Error ? Exception(err.toString()) : err,
              );
            }
          },
          onDone: () {
            if (!completer.isCompleted) {
              completer.completeError(Exception('Isolate closed unexpectedly'));
            }
          },
        );

        await completer.future;
      }

      _activeJobs.remove(jobId)?.dispose();

      // Check if job was cancelled during/after download
      final currentJob = await (_database.select(
        _database.downloadJobs,
      )..where((j) => j.id.equals(jobId))).getSingleOrNull();
      if (currentJob != null && currentJob.status == .cancelled) {
        throw Exception('Cancelled');
      }

      String finalLocalPath = job.localPath;
      if (MediaFormats.isSupported(p.extension(job.localPath))) {
        final localFile = File(job.localPath);
        if (!localFile.existsSync() || localFile.lengthSync() == 0) {
          throw Exception(
            'Downloaded file missing or empty at ${job.localPath}',
          );
        }

        Track? importedTrack;
        final importResult = await _libraryRepository.importPaths([
          job.localPath,
        ]);
        importResult.fold(
          onFailure: (failure) {
            throw Exception(failure.message);
          },
          onSuccess: (importedTracks) {
            if (importedTracks.isNotEmpty) {
              importedTrack = importedTracks.first;
              finalLocalPath = importedTracks.first.path;
            }
          },
        );

        if (remoteServer.serverType == .subsonic) {
          final meta = await const SubsonicService().getSongMetadata(
            remoteServer,
            password,
            job.remotePath,
          );
          if (meta != null) {
            final metaArtistNames =
                (meta['artistNames'] as List<String>?) ?? const [];
            final metaAlbumArtistNames =
                (meta['albumArtistNames'] as List<String>?) ?? const [];
            if (importedTrack != null &&
                ((metaArtistNames.length > 1 &&
                        importedTrack!.artistNames.length <= 1) ||
                    (metaAlbumArtistNames.length > 1 &&
                        importedTrack!.albumArtistNames.length <= 1))) {
              final updatedWithMeta = importedTrack!.copyWith(
                artist:
                    (meta['trackArtist'] as String?) ?? importedTrack!.artist,
                albumArtist:
                    (meta['albumArtist'] as String?) ??
                    importedTrack!.albumArtist,
                artistNames: metaArtistNames.length > 1
                    ? metaArtistNames
                    : importedTrack!.artistNames,
                albumArtistNames: metaAlbumArtistNames.length > 1
                    ? metaAlbumArtistNames
                    : importedTrack!.albumArtistNames,
              );
              await _libraryRepository.upsertTrack(updatedWithMeta);
            }

            final subsonicArtistId = meta['artistId'] as String?;
            final artistName = meta['artist'] as String?;
            final remoteIds =
                (meta['artistRemoteIds'] as Map<String, String>?) ?? const {};
            final artistsToProcess = <String, String>{};
            if (subsonicArtistId != null &&
                subsonicArtistId.isNotEmpty &&
                artistName != null &&
                artistName.isNotEmpty &&
                artistName != 'Unknown Artist') {
              artistsToProcess[artistName] = subsonicArtistId;
            }
            remoteIds.forEach((name, rId) {
              if (name.isNotEmpty && name != 'Unknown Artist') {
                artistsToProcess[name] = rId;
              }
            });

            for (final entry in artistsToProcess.entries) {
              await _processSubsonicArtistArtwork(
                server: remoteServer,
                password: password,
                artistName: entry.key,
                subsonicArtistId: entry.value,
              );
              await _processSubsonicArtistBio(
                server: remoteServer,
                password: password,
                artistName: entry.key,
                subsonicArtistId: entry.value,
              );
            }

            final serverPlayCount = meta['playCount'] as int?;
            final downloadedTrack = await (_database.select(
              _database.tracks,
            )..where((t) => t.path.equals(finalLocalPath))).getSingleOrNull();

            // Download and cache server cover art only when the downloaded track
            // does not already have a valid local front cover on disk (e.g. when
            // the audio file lacked APIC tags or still points to a network URL).
            final coverArtId = meta['coverArtId'] as String?;
            if (downloadedTrack != null &&
                meta['hasCoverArt'] == true &&
                coverArtId != null &&
                coverArtId.isNotEmpty &&
                !(await hasValidLocalFrontArtwork(downloadedTrack.id))) {
              final artworkUrl = const SubsonicService().buildCoverArtUrl(
                remoteServer,
                password,
                coverArtId,
              );
              final cachedArtwork = await _downloadAndCacheCoverArt(artworkUrl);
              if (cachedArtwork != null) {
                await ArtworkExtractor.saveTrackArtworkToDatabase(
                  trackId: downloadedTrack.id,
                  artworkPath: cachedArtwork,
                  pictureType: PictureType.coverFront,
                  albumId: downloadedTrack.albumId,
                  isProbedEmbedded: false,
                );
                ArtworkPie.clearCache();
              }
            }

            if (downloadedTrack != null) {
              final currentPlayCount = downloadedTrack.playCount;
              final newPlayCount =
                  (serverPlayCount != null &&
                      serverPlayCount > currentPlayCount)
                  ? serverPlayCount
                  : currentPlayCount;

              final isExplicitMeta = (meta['isExplicit'] as bool?) == true;
              await (_database.update(
                _database.tracks,
              )..where((t) => t.id.equals(downloadedTrack.id))).write(
                db.TracksCompanion(
                  remotePath: Value(
                    downloadedTrack.remotePath ?? job.remotePath,
                  ),
                  playCount: Value(newPlayCount),
                  isExplicit: isExplicitMeta
                      ? const Value(true)
                      : const Value.absent(),
                ),
              );

              final rawTagsMap = meta['rawTags'];
              if (rawTagsMap is Map && rawTagsMap.isNotEmpty) {
                final rawTags = rawTagsMap.map(
                  (k, v) => MapEntry(k.toString(), v.toString()),
                );
                unawaited(
                  _trackTagRepository.upsertTags(downloadedTrack.id, rawTags),
                );
              }
            }
          }
        } else if (remoteServer.serverType == .plex) {
          final meta = await const PlexService().getSongMetadata(
            remoteServer,
            password,
            job.remotePath,
          );
          if (meta != null) {
            final artistName = (meta['artist'] as String?)?.trim();
            final plexArtistThumb = meta['artistThumb'] as String?;
            final plexArtistId = meta['artistId'] as String?;
            if (artistName != null &&
                artistName.isNotEmpty &&
                artistName != 'Unknown Artist') {
              if (plexArtistThumb != null && plexArtistThumb.isNotEmpty) {
                await _processPlexArtistArtwork(
                  server: remoteServer,
                  token: password,
                  artistName: artistName,
                  artistThumb: plexArtistThumb,
                );
              }
              await _processPlexArtistBio(
                server: remoteServer,
                token: password,
                artistName: artistName,
                plexArtistId: plexArtistId,
              );
            }

            final plexCover =
                meta['thumb'] as String? ?? meta['parentThumb'] as String?;
            if (plexCover != null && plexCover.isNotEmpty) {
              final downloadedTrack = await (_database.select(
                _database.tracks,
              )..where((t) => t.path.equals(finalLocalPath))).getSingleOrNull();
              if (downloadedTrack != null &&
                  !(await hasValidLocalFrontArtwork(downloadedTrack.id))) {
                final artworkUrl = const PlexService().buildCoverArtUrl(
                  remoteServer,
                  password,
                  plexCover,
                );
                final cachedArtwork = await _downloadAndCacheCoverArt(
                  artworkUrl,
                );
                if (cachedArtwork != null) {
                  await ArtworkExtractor.saveTrackArtworkToDatabase(
                    trackId: downloadedTrack.id,
                    artworkPath: cachedArtwork,
                    pictureType: PictureType.coverFront,
                    albumId: downloadedTrack.albumId,
                    isProbedEmbedded: false,
                  );
                  ArtworkPie.clearCache();
                }
              }
            }
          }
        }

        // Lossy downloads are always MP3; ensure library metadata matches so
        // the high-quality badge is not shown for transcoded files.
        if (useLossyTranscode) {
          final downloadedTrack = await (_database.select(
            _database.tracks,
          )..where((t) => t.path.equals(finalLocalPath))).getSingleOrNull();
          if (downloadedTrack != null) {
            await (_database.update(
              _database.tracks,
            )..where((t) => t.id.equals(downloadedTrack.id))).write(
              db.TracksCompanion(
                format: const Value('mp3'),
                bitrate: Value(downloadQuality.maxBitRateKbps),
              ),
            );
          }
        }

        // Ensure remotePath, local source, and local format are set on downloadedTrack
        final downloadedTrack = await (_database.select(
          _database.tracks,
        )..where((t) => t.path.equals(finalLocalPath))).getSingleOrNull();

        if (downloadedTrack != null) {
          final ext = p
              .extension(finalLocalPath)
              .replaceFirst('.', '')
              .toLowerCase();
          final needsUpdate =
              downloadedTrack.remotePath != job.remotePath ||
              downloadedTrack.source != TrackSource.local;
          if (needsUpdate) {
            await (_database.update(
              _database.tracks,
            )..where((t) => t.id.equals(downloadedTrack.id))).write(
              db.TracksCompanion(
                source: const Value(TrackSource.local),
                remotePath: downloadedTrack.remotePath != job.remotePath
                    ? Value(job.remotePath)
                    : const Value.absent(),
                format: (ext.isNotEmpty && !useLossyTranscode)
                    ? Value(ext)
                    : const Value.absent(),
              ),
            );
          }
        }

        // Clean up any old streaming placeholder for this remote track in the library
        // to prevent duplicate library tracks, preserving playlists/stats/FTS.
        final remotePrefix = 'remote://${job.serverId}/';
        final remoteUri = '$remotePrefix${job.remotePath}';
        final canonicalRemoteKey = db.AppDatabase.canonicalRemotePathKey(
          job.remotePath,
        );
        final hasTypedRemoteKey =
            canonicalRemoteKey.startsWith('id:') ||
            canonicalRemoteKey.startsWith('item:');

        final oldPlaceholders =
            await (_database.select(_database.tracks)..where(
                  (t) =>
                      (t.path.equals(remoteUri) |
                          (t.remotePath.equals(job.remotePath) &
                              (t.path.like('$remotePrefix%') |
                                  t.source.equalsValue(TrackSource.remote) |
                                  t.source.equalsValue(TrackSource.sftp))) |
                          (hasTypedRemoteKey
                              ? ((t.remotePath.like('$canonicalRemoteKey.%') |
                                        t.remotePath.equals(
                                          canonicalRemoteKey,
                                        )) &
                                    (t.path.like('$remotePrefix%') |
                                        t.source.equalsValue(
                                          TrackSource.remote,
                                        ) |
                                        t.source.equalsValue(TrackSource.sftp)))
                              : const Constant(false)) |
                          (hasTypedRemoteKey
                              ? t.path.like(
                                  '$remotePrefix%$canonicalRemoteKey%',
                                )
                              : const Constant(false))) &
                      (downloadedTrack != null
                          ? t.id.isNotValue(downloadedTrack.id)
                          : const Constant(true)),
                ))
                .get();
        for (final placeholder in oldPlaceholders) {
          if (downloadedTrack != null) {
            await _database.mergeDuplicateRemoteTrackIntoLocal(
              localTrackId: downloadedTrack.id,
              remoteTrackId: placeholder.id,
            );
          } else {
            await (_database.delete(
              _database.tracks,
            )..where((t) => t.id.equals(placeholder.id))).go();
            try {
              await _database.removeFtsEntity('track', placeholder.id);
            } catch (_) {}
          }
        }
      }

      await (_database.update(
        _database.downloadJobs,
      )..where((j) => j.id.equals(jobId))).write(
        db.DownloadJobsCompanion(
          status: const Value(.completed),
          localPath: Value(finalLocalPath),
          progress: const Value(1),
          updatedAtMs: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
        ),
      );
    } on Object catch (error, stack) {
      final isStorageError = DownloadStorageGuard.isOutOfSpaceError(error);
      if (!isStorageError) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: '_runJob failed for $jobId',
        );
      }
      _activeJobs.remove(jobId)?.dispose();

      try {
        final f = File(job.localPath);
        if (f.existsSync()) {
          await f.delete();
        }
        final tmp = File('${job.localPath}.tmp');
        if (tmp.existsSync()) {
          await tmp.delete();
        }
      } catch (e, st) {
        CrashlyticsService.recordNonFatal(
          e,
          st,
          reason: 'Failed to cleanup failed download file',
        );
      }

      final isCancelled =
          !isStorageError &&
          (error.toString().contains('Cancelled') ||
              error.toString().contains('Stream closed') ||
              error.toString().contains('Closed') ||
              error.toString().contains('Isolate closed unexpectedly'));

      final currentJob = await (_database.select(
        _database.downloadJobs,
      )..where((j) => j.id.equals(jobId))).getSingleOrNull();

      final actualIsCancelled =
          !isStorageError &&
          (isCancelled ||
              (currentJob != null && currentJob.status == .cancelled));

      final retries = job.retryCount + 1;
      final shouldRetry =
          !actualIsCancelled &&
          !isStorageError &&
          (retries < AppConstants.maxDownloadRetries);

      final failureMessage = error is InsufficientStorageException
          ? error.message
          : (isStorageError
                ? DownloadStorageGuard.diskFullException(error).message
                : error.toString());

      await (_database.update(
        _database.downloadJobs,
      )..where((j) => j.id.equals(jobId))).write(
        db.DownloadJobsCompanion(
          status: Value(
            actualIsCancelled ? .cancelled : (shouldRetry ? .queued : .failed),
          ),
          errorMessage: Value(actualIsCancelled ? null : failureMessage),
          retryCount: Value(actualIsCancelled ? job.retryCount : retries),
          updatedAtMs: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
        ),
      );
      if (isStorageError) {
        stoppedForStorage = true;
        await _failQueuedJobsForStorage(failureMessage);
      } else if (shouldRetry) {
        final delayMs = 500 * (1 << (retries - 1).clamp(0, 6));
        await Future<void>.delayed(Duration(milliseconds: delayMs));
      }
    } finally {
      _storageGuard.releaseReservation(jobId);
      if (keepAliveAcquired) {
        await _keepAlive.release();
      }
      _activeJobs.remove(jobId);
      unawaited(_progressService?.endProgress(id: jobId));
      unawaited(_syncKeepAlive());
      if (!stoppedForStorage) {
        unawaited(processQueue());
      }
    }
  }

  /// Marks all remaining queued downloads as failed with [message] so the queue
  /// stops cleanly instead of retrying every track when storage is exhausted.
  Future<void> _failQueuedJobsForStorage(String message) async {
    await (_database.update(
      _database.downloadJobs,
    )..where((j) => j.status.equalsValue(.queued))).write(
      db.DownloadJobsCompanion(
        status: const Value(.failed),
        errorMessage: Value(message),
        updatedAtMs: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
      ),
    );
  }

  Future<bool> _downloadSubsonic({
    required String jobId,
    required RemoteServer server,
    required String password,
    required String remotePath,
    required String tempPath,
    required String displayName,
    AudioQuality quality = AudioQuality.lossless,
    bool requiresWiFi = false,
  }) async {
    var lastReportedProgress = 0.0;
    void reportProgress(double progress) {
      if (progress - lastReportedProgress > 0.05 || progress == 1.0) {
        lastReportedProgress = progress;
        _progressService?.updateProgress(
          id: jobId,
          title: displayName,
          progress: progress,
        );
        unawaited(
          (_database.update(
            _database.downloadJobs,
          )..where((j) => j.id.equals(jobId))).write(
            db.DownloadJobsCompanion(
              progress: Value(progress),
              updatedAtMs: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
            ),
          ),
        );
      }
    }

    if (Platform.isIOS) {
      const subsonic = SubsonicService();
      final urls = subsonic.buildTransferUrls(
        server,
        password,
        remotePath,
        quality: quality,
      );
      for (final url in urls) {
        final ok = await _backgroundHttp.downloadToFile(
          jobId: jobId,
          url: url,
          targetFilePath: tempPath,
          displayName: displayName,
          onProgress: reportProgress,
          rejectSubsonicErrorBody: true,
          requiresWiFi: requiresWiFi,
          storageGuard: _storageGuard,
        );
        if (ok) {
          return true;
        }
      }
      return false;
    }

    final client = http.Client();
    _activeJobs[jobId] = _ActiveJob(httpClient: client);
    return const SubsonicService().downloadTrackToFile(
      server,
      password,
      remotePath,
      tempPath,
      quality: quality,
      client: client,
      onProgress: reportProgress,
      storageGuard: _storageGuard,
      jobId: jobId,
    );
  }

  Future<bool> _downloadPlex({
    required String jobId,
    required RemoteServer server,
    required String token,
    required String remotePath,
    required String tempPath,
    required String displayName,
    AudioQuality quality = AudioQuality.lossless,
    bool requiresWiFi = false,
  }) async {
    var lastReportedProgress = 0.0;
    void reportProgress(double progress) {
      if (progress - lastReportedProgress > 0.05 || progress == 1.0) {
        lastReportedProgress = progress;
        _progressService?.updateProgress(
          id: jobId,
          title: displayName,
          progress: progress,
        );
        unawaited(
          (_database.update(
            _database.downloadJobs,
          )..where((j) => j.id.equals(jobId))).write(
            db.DownloadJobsCompanion(
              progress: Value(progress),
              updatedAtMs: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
            ),
          ),
        );
      }
    }

    if (Platform.isIOS) {
      const plex = PlexService();
      final url = await plex.resolveDownloadUrl(
        server,
        token,
        remotePath,
        quality: quality,
      );
      if (url == null) {
        return false;
      }
      return _backgroundHttp.downloadToFile(
        jobId: jobId,
        url: url,
        targetFilePath: tempPath,
        displayName: displayName,
        headers: plex.downloadHeaders(token),
        onProgress: reportProgress,
        requiresWiFi: requiresWiFi,
        storageGuard: _storageGuard,
      );
    }

    final client = http.Client();
    _activeJobs[jobId] = _ActiveJob(httpClient: client);
    return const PlexService().downloadTrackToFile(
      server,
      token,
      remotePath,
      tempPath,
      quality: quality,
      client: client,
      onProgress: reportProgress,
      storageGuard: _storageGuard,
      jobId: jobId,
    );
  }

  Future<void> _syncKeepAlive() async {
    final count = _activeJobs.length;
    if (count == 0) {
      return;
    }
    await _keepAlive.updateNotification(
      title: 'Downloading',
      body: count == 1 ? '1 track in progress' : '$count tracks in progress',
    );
  }

  Future<SSHClient> _connect(String serverId) async {
    final row = await (_database.select(
      _database.remoteServers,
    )..where((s) => s.id.equals(serverId))).getSingleOrNull();
    if (row == null) {
      throw const RemoteFailure('Server not found');
    }
    final password = await _readCredential(serverId, caller: '_connect');
    if (password == null || password.isEmpty) {
      _logCredentialEvent(
        '_connect ABORT: missing credentials for serverId=$serverId',
      );
      throw const RemoteFailure('Missing credentials');
    }
    final socket = await SSHSocket.connect(row.host, row.port);
    return SSHClient(
      socket,
      username: row.username,
      onPasswordRequest: () => password,
    );
  }

  @override
  Future<Result<void>> clearCompletedDownloads() async {
    try {
      await (_database.delete(_database.downloadJobs)..where(
            (j) =>
                j.status.equalsValue(.completed) |
                j.status.equalsValue(.cancelled) |
                j.status.equalsValue(.failed),
          ))
          .go();
      return const Success(null);
    } catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'clearCompletedDownloads failed',
      );
      return ErrorResult(
        DatabaseFailure('Failed to clear completed downloads: $e'),
      );
    }
  }

  void _logCredentialEvent(String message) {
    CrashlyticsService.log('[RemoteCred] $message');
  }

  String _describeStoredValue(String? value) {
    if (value == null) return 'null';
    if (value.isEmpty) return 'empty';
    return 'present(len=${value.length})';
  }

  Future<void> _preloadCredentials() async {
    final stopwatch = Stopwatch()..start();
    _logCredentialEvent(
      '_preloadCredentials start: releaseMode=$kReleaseMode, '
      'crashlyticsReady=${CrashlyticsService.isReady}, '
      'lifecycle=${CrashlyticsService.currentLifecycleState()}, '
      'cacheSize=${_credentialCache.length}',
    );
    try {
      final servers = await _database.select(_database.remoteServers).get();
      _logCredentialEvent(
        '_preloadCredentials found ${servers.length} remote server(s) in DB',
      );
      for (final server in servers) {
        final alreadyCached = _credentialCache.containsKey(server.id);
        _logCredentialEvent(
          '_preloadCredentials server=${server.id} '
          '(type=${server.serverType.name}, hasUsername=${server.username.isNotEmpty}, '
          'alreadyCached=$alreadyCached, '
          'alreadyMigrated=${_migratedCredentialIds.contains(server.id)})',
        );
        if (!alreadyCached) {
          final cred = await _readCredential(
            server.id,
            caller: '_preloadCredentials',
          );
          if (cred != null && cred.isNotEmpty) {
            _credentialCache[server.id] = cred;
            if (!_migratedCredentialIds.contains(server.id)) {
              _logCredentialEvent(
                '_preloadCredentials scheduling unawaited accessibility migration '
                '_writeCredential for server=${server.id}',
              );
              unawaited(
                _writeCredential(
                  server.id,
                  cred,
                  caller: '_preloadCredentials.migrate',
                ),
              );
            }
          } else {
            _logCredentialEvent(
              '_preloadCredentials could not load credential for server=${server.id} '
              '(result=${_describeStoredValue(cred)})',
            );
          }
        }
      }
      _logCredentialEvent(
        '_preloadCredentials finished in ${stopwatch.elapsedMilliseconds}ms '
        '(cachedCount=${_credentialCache.length}, '
        'migratedCount=${_migratedCredentialIds.length})',
      );
    } catch (error, stack) {
      _logCredentialEvent(
        '_preloadCredentials EXCEPTION in ${stopwatch.elapsedMilliseconds}ms: '
        '${CrashlyticsService.describeError(error)}',
      );
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Failed to preload remote server credentials',
        information: [
          'elapsedMs=${stopwatch.elapsedMilliseconds}',
          'cacheSize=${_credentialCache.length}',
          'lifecycle=${CrashlyticsService.currentLifecycleState()}',
        ],
      );
    }
  }

  String _credentialKey(String serverId) => 'remote_credential_$serverId';

  String _legacyCredentialKey(String serverId) => 'sftp_password_$serverId';

  Future<String?> _readCredential(
    String serverId, {
    String caller = 'unknown',
  }) async {
    final stopwatch = Stopwatch()..start();
    final lifecycle = CrashlyticsService.currentLifecycleState();
    final cached = _credentialCache[serverId];
    if (cached != null && cached.isNotEmpty) {
      _logCredentialEvent(
        '_readCredential cache HIT: caller=$caller, serverId=$serverId, '
        'len=${cached.length}, lifecycle=$lifecycle',
      );
      CrashlyticsService.setCustomKey('last_cred_outcome', 'cache_hit');
      CrashlyticsService.setCustomKey('last_cred_caller', caller);
      CrashlyticsService.setCustomKey('last_cred_server_id', serverId);
      return cached;
    }

    final key = _credentialKey(serverId);
    final legacyKey = _legacyCredentialKey(serverId);
    _logCredentialEvent(
      '_readCredential cache MISS: caller=$caller, serverId=$serverId, '
      'primaryKey=$key, cacheSize=${_credentialCache.length}, '
      'migrated=${_migratedCredentialIds.contains(serverId)}, '
      'lifecycle=$lifecycle, crashlyticsReady=${CrashlyticsService.isReady}',
    );

    String primaryState = 'unread';
    String legacyState = 'unread';
    var storageExceptionRecorded = false;

    try {
      final primarySw = Stopwatch()..start();
      final current = await _secureStorage.read(key: key);
      primaryState = _describeStoredValue(current);
      _logCredentialEvent(
        '_readCredential primary read: caller=$caller, serverId=$serverId, '
        'key=$key -> $primaryState in ${primarySw.elapsedMilliseconds}ms',
      );
      if (current != null && current.isNotEmpty) {
        _credentialCache[serverId] = current;
        CrashlyticsService.setCustomKey('last_cred_outcome', 'primary_hit');
        CrashlyticsService.setCustomKey('last_cred_caller', caller);
        CrashlyticsService.setCustomKey('last_cred_server_id', serverId);
        return current;
      }

      final legacySw = Stopwatch()..start();
      final legacy = await _secureStorage.read(key: legacyKey);
      legacyState = _describeStoredValue(legacy);
      _logCredentialEvent(
        '_readCredential legacy read: caller=$caller, serverId=$serverId, '
        'key=$legacyKey -> $legacyState in ${legacySw.elapsedMilliseconds}ms',
      );
      if (legacy != null && legacy.isNotEmpty) {
        _credentialCache[serverId] = legacy;
        CrashlyticsService.setCustomKey('last_cred_outcome', 'legacy_hit');
        CrashlyticsService.setCustomKey('last_cred_caller', caller);
        CrashlyticsService.setCustomKey('last_cred_server_id', serverId);
        await _writeCredential(
          serverId,
          legacy,
          caller: '_readCredential.legacyMigration:$caller',
        );
        return legacy;
      }
    } catch (error, stack) {
      storageExceptionRecorded = true;
      _logCredentialEvent(
        '_readCredential EXCEPTION: caller=$caller, serverId=$serverId, '
        'primaryState=$primaryState, legacyState=$legacyState, '
        'elapsedMs=${stopwatch.elapsedMilliseconds}, lifecycle=$lifecycle, '
        'error=${CrashlyticsService.describeError(error)}',
      );
      CrashlyticsService.setCustomKey('last_cred_outcome', 'storage_exception');
      CrashlyticsService.setCustomKey('last_cred_caller', caller);
      CrashlyticsService.setCustomKey('last_cred_server_id', serverId);
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason:
            'Failed to read credential for $serverId from secure storage '
            '(caller=$caller)',
        information: [
          'caller=$caller',
          'serverId=$serverId',
          'primaryKey=$key',
          'primaryState=$primaryState',
          'legacyState=$legacyState',
          'cacheSize=${_credentialCache.length}',
          'migrated=${_migratedCredentialIds.contains(serverId)}',
          'elapsedMs=${stopwatch.elapsedMilliseconds}',
          'lifecycle=$lifecycle',
        ],
      );
    }

    final fallback = _credentialCache[serverId];
    final fallbackState = _describeStoredValue(fallback);
    _logCredentialEvent(
      '_readCredential MISS/END: caller=$caller, serverId=$serverId, '
      'primaryState=$primaryState, legacyState=$legacyState, '
      'fallbackCache=$fallbackState, elapsedMs=${stopwatch.elapsedMilliseconds}, '
      'lifecycle=$lifecycle',
    );
    if ((fallback == null || fallback.isEmpty) && !storageExceptionRecorded) {
      CrashlyticsService.setCustomKey('last_cred_outcome', 'missing');
      CrashlyticsService.setCustomKey('last_cred_caller', caller);
      CrashlyticsService.setCustomKey('last_cred_server_id', serverId);
      CrashlyticsService.recordNonFatal(
        StateError(
          'Remote server credential not found in secure storage for $serverId',
        ),
        StackTrace.current,
        reason:
            'Credential missing from secure storage for $serverId '
            '(caller=$caller)',
        information: [
          'caller=$caller',
          'serverId=$serverId',
          'primaryKey=$key',
          'primaryState=$primaryState',
          'legacyState=$legacyState',
          'cacheSize=${_credentialCache.length}',
          'migrated=${_migratedCredentialIds.contains(serverId)}',
          'elapsedMs=${stopwatch.elapsedMilliseconds}',
          'lifecycle=$lifecycle',
        ],
      );
    }
    return fallback;
  }

  Future<void> _writeCredential(
    String serverId,
    String password, {
    String caller = 'unknown',
  }) async {
    final stopwatch = Stopwatch()..start();
    final lifecycle = CrashlyticsService.currentLifecycleState();
    _credentialCache[serverId] = password;
    _migratedCredentialIds.add(serverId);
    final key = _credentialKey(serverId);
    final legacyKey = _legacyCredentialKey(serverId);
    _logCredentialEvent(
      '_writeCredential start: caller=$caller, serverId=$serverId, '
      'key=$key, len=${password.length}, lifecycle=$lifecycle',
    );
    try {
      // In iOS Keychain Services, SecItemUpdate cannot update the accessibility
      // attribute (kSecAttrAccessible) of an existing item. Deleting first forces
      // SecItemAdd so that KeychainAccessibility.first_unlock (kSecAttrAccessibleAfterFirstUnlock)
      // is guaranteed. This allows credentials to be read during CarPlay and
      // background playback even while the iPhone screen is locked.
      try {
        await _secureStorage.delete(key: key);
        _logCredentialEvent(
          '_writeCredential pre-delete ok: caller=$caller, serverId=$serverId, '
          'elapsedMs=${stopwatch.elapsedMilliseconds}',
        );
      } catch (deleteError) {
        _logCredentialEvent(
          '_writeCredential pre-delete error (continuing): caller=$caller, '
          'serverId=$serverId, error=${CrashlyticsService.describeError(deleteError)}',
        );
      }
      await _secureStorage.write(key: key, value: password);
      _logCredentialEvent(
        '_writeCredential write ok: caller=$caller, serverId=$serverId, '
        'elapsedMs=${stopwatch.elapsedMilliseconds}',
      );
      await _secureStorage.delete(key: legacyKey);
      _logCredentialEvent(
        '_writeCredential complete: caller=$caller, serverId=$serverId, '
        'totalMs=${stopwatch.elapsedMilliseconds}',
      );
    } catch (error, stack) {
      _logCredentialEvent(
        '_writeCredential EXCEPTION: caller=$caller, serverId=$serverId, '
        'elapsedMs=${stopwatch.elapsedMilliseconds}, lifecycle=$lifecycle, '
        'error=${CrashlyticsService.describeError(error)}',
      );
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason:
            'Failed to write credential for $serverId to secure storage '
            '(caller=$caller)',
        information: [
          'caller=$caller',
          'serverId=$serverId',
          'key=$key',
          'len=${password.length}',
          'elapsedMs=${stopwatch.elapsedMilliseconds}',
          'lifecycle=$lifecycle',
        ],
      );
    }
  }

  Future<void> _deleteCredential(String serverId) async {
    _credentialCache.remove(serverId);
    _logCredentialEvent(
      '_deleteCredential start: serverId=$serverId, '
      'lifecycle=${CrashlyticsService.currentLifecycleState()}',
    );
    try {
      await _secureStorage.delete(key: _credentialKey(serverId));
      await _secureStorage.delete(key: _legacyCredentialKey(serverId));
      _logCredentialEvent('_deleteCredential complete: serverId=$serverId');
    } catch (error, stack) {
      _logCredentialEvent(
        '_deleteCredential EXCEPTION: serverId=$serverId, '
        'error=${CrashlyticsService.describeError(error)}',
      );
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Failed to delete credential for $serverId from secure storage',
      );
    }
  }

  /// Asynchronously caches album covers in the background without blocking the sync.
  void _cacheAlbumCoversInBackground(
    List<({String artworkUrl, String albumId})> items,
  ) {
    unawaited(cacheAlbumCovers(items));
  }

  /// Downloads and caches remote album covers in parallel batches, updating
  /// `artworks` rows from HTTP(S) URLs to local file paths as batches complete.
  ///
  /// **Purpose**: Transitions quick-synced album artwork from remote URLs to
  /// local files in `arts/` quickly without duplicating downloads across tracks
  /// or re-downloading covers already cached on disk.
  ///
  /// **Inputs**:
  /// - [items]: Candidate `(artworkUrl, albumId)` records collected during sync.
  ///
  /// **Outputs**: The number of `artworks` rows updated to local paths.
  ///
  /// **Side effects**: Queries `artworks`, downloads missing cover images using
  /// up to 4 concurrent workers, writes files to `arts/`, updates `artworks` in
  /// batches of 25, and clears `ArtworkPie`'s file-existence cache.
  @visibleForTesting
  Future<int> cacheAlbumCovers(
    List<({String artworkUrl, String albumId})> items,
  ) async {
    final seenUrls = <String>{};
    final uniqueUrls = <String>[];
    for (final item in items) {
      if (item.artworkUrl.isNotEmpty && seenUrls.add(item.artworkUrl)) {
        uniqueUrls.add(item.artworkUrl);
      }
    }
    if (uniqueUrls.isEmpty) return 0;

    // Only download URLs still stored as network source_paths in `artworks`
    // (skips albums whose cached local cover was preserved on re-sync).
    final activeDbUrls = <String>{};
    const queryChunkSize = 400;
    try {
      for (var i = 0; i < uniqueUrls.length; i += queryChunkSize) {
        final chunk = uniqueUrls.sublist(
          i,
          math.min(i + queryChunkSize, uniqueUrls.length),
        );
        final rows = await (_database.select(
          _database.artworks,
        )..where((a) => a.sourcePath.isIn(chunk))).get();
        for (final row in rows) {
          activeDbUrls.add(row.sourcePath);
        }
      }
    } catch (_) {
      activeDbUrls.addAll(uniqueUrls);
    }

    final urlsToDownload = uniqueUrls.where(activeDbUrls.contains).toList();
    if (urlsToDownload.isEmpty) return 0;

    const concurrency = 4;
    const flushBatchSize = 25;
    var nextIndex = 0;
    var consecutiveFailures = 0;
    var updatedCount = 0;
    final pendingUpdates = <String, String>{};
    Future<void>? activeFlush;

    Future<void> flushUpdates({bool force = false}) async {
      if (pendingUpdates.isEmpty ||
          (!force && pendingUpdates.length < flushBatchSize)) {
        return;
      }
      if (activeFlush != null) {
        await activeFlush;
        if (pendingUpdates.isEmpty ||
            (!force && pendingUpdates.length < flushBatchSize)) {
          return;
        }
      }

      final batchMap = Map<String, String>.from(pendingUpdates);
      pendingUpdates.clear();

      final completer = Completer<void>();
      activeFlush = completer.future;
      try {
        final sourceUrls = batchMap.keys.toList();
        final existingRows = await (_database.select(
          _database.artworks,
        )..where((a) => a.sourcePath.isIn(sourceUrls))).get();

        if (existingRows.isNotEmpty) {
          await _database.batch((batch) {
            for (final existing in existingRows) {
              final local = batchMap[existing.sourcePath];
              if (local != null && local.isNotEmpty) {
                batch.update(
                  _database.artworks,
                  db.ArtworksCompanion(
                    sourcePath: Value(local),
                    mediumPath: Value(local),
                    smallPath: Value(local),
                    largePath: Value(local),
                  ),
                  where: (a) => a.id.equals(existing.id),
                );
                updatedCount++;
              }
            }
          });
          ArtworkPie.clearCache();
        }
      } catch (_) {
      } finally {
        activeFlush = null;
        completer.complete();
      }
    }

    Future<void> worker() async {
      while (true) {
        // Stop background caching if the server fails 5 times consecutively
        // with network/5xx errors to avoid battery drain.
        if (consecutiveFailures >= 5) return;
        final idx = nextIndex++;
        if (idx >= urlsToDownload.length) return;
        final url = urlsToDownload[idx];

        try {
          final res = await _downloadCoverArtWithStatus(url);
          if (res.localPath != null && res.localPath!.isNotEmpty) {
            consecutiveFailures = 0;
            pendingUpdates[url] = res.localPath!;
            if (pendingUpdates.length >= flushBatchSize) {
              await flushUpdates();
            }
          } else if (res.isNetworkError) {
            consecutiveFailures++;
          } else {
            consecutiveFailures = 0;
          }
        } catch (_) {
          consecutiveFailures++;
        }
      }
    }

    await Future.wait(
      List.generate(
        math.min(concurrency, urlsToDownload.length),
        (_) => worker(),
      ),
    );
    await flushUpdates(force: true);
    return updatedCount;
  }

  static const String _lastFmPlaceholderHash =
      '2a96cbd8b46e442fc41c2b86b821562f';

  /// Launches background artist cover caching for a Subsonic/Navidrome quick sync.
  void _cacheSubsonicArtistCoversInBackground({
    required RemoteServer server,
    required String password,
    required Map<String, String> artistNameToRemoteId,
  }) {
    unawaited(
      cacheSubsonicArtistCovers(
        server: server,
        password: password,
        artistNameToRemoteId: artistNameToRemoteId,
      ),
    );
  }

  /// Launches background artist cover caching for a Plex quick sync.
  void _cachePlexArtistCoversInBackground({
    required RemoteServer server,
    required String token,
    required Map<String, String> artistThumbs,
  }) {
    unawaited(
      cachePlexArtistCovers(
        server: server,
        token: token,
        artistThumbs: artistThumbs,
      ),
    );
  }

  /// Loads existing DB artists, artists that already have artwork, and custom disk photo filenames.
  Future<
    ({
      Map<String, db.Artist> artistsByLowerName,
      Set<String> artistsWithArtwork,
      Set<String> customArtistFiles,
    })
  >
  _loadArtistArtworkCacheContext() async {
    final allArtists = await _database.select(_database.artists).get();
    final artistsByLowerName = <String, db.Artist>{};
    for (final artist in allArtists) {
      final key = artist.name.toLowerCase().trim();
      if (key.isNotEmpty) {
        artistsByLowerName.putIfAbsent(key, () => artist);
      }
    }

    final existingArtRows = await _database
        .customSelect(
          'SELECT DISTINCT aa.artist_id FROM artist_artworks aa '
          'JOIN artworks aw ON aw.id = aa.artwork_id '
          "WHERE aw.medium_path IS NOT NULL AND aw.medium_path != ''",
        )
        .get();
    final artistsWithArtwork = existingArtRows
        .map((r) => r.read<String>('artist_id'))
        .toSet();

    Set<String> customArtistFiles = const <String>{};
    try {
      final docsPath = await AppPathResolver.getDocsPath();
      final artistsDir = Directory(p.join(docsPath, 'artists'));
      if (artistsDir.existsSync()) {
        customArtistFiles = artistsDir
            .listSync()
            .whereType<File>()
            .map((f) => p.basename(f.path))
            .toSet();
      }
    } catch (_) {}

    return (
      artistsByLowerName: artistsByLowerName,
      artistsWithArtwork: artistsWithArtwork,
      customArtistFiles: customArtistFiles,
    );
  }

  /// Persists a batch of downloaded artist artworks to `artworks` and `artist_artworks`.
  Future<void> _flushArtistArtworksBatch(
    List<({String dbArtistId, String artistName, String localPath})> items,
    Set<String> customArtistFiles,
  ) async {
    if (items.isEmpty) return;

    try {
      final uniquePaths = items.map((e) => e.localPath).toSet().toList();
      final existingRows = await (_database.select(
        _database.artworks,
      )..where((a) => a.sourcePath.isIn(uniquePaths))).get();

      final pathToArtworkId = <String, String>{};
      final artworksNeedingThumbBackfill = <db.Artwork>[];
      for (final row in existingRows) {
        pathToArtworkId[row.sourcePath] = row.id;
        if (row.mediumPath == null || row.mediumPath!.isEmpty) {
          artworksNeedingThumbBackfill.add(row);
        }
      }

      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      final newArtworks = <db.ArtworksCompanion>[];
      final newLinks = <db.ArtistArtworksCompanion>[];

      for (final item in items) {
        var artworkId = pathToArtworkId[item.localPath];
        if (artworkId == null) {
          artworkId = _uuid.v4();
          pathToArtworkId[item.localPath] = artworkId;
          newArtworks.add(
            db.ArtworksCompanion.insert(
              id: artworkId,
              sourcePath: item.localPath,
              smallPath: Value(item.localPath),
              mediumPath: Value(item.localPath),
              largePath: Value(item.localPath),
              createdAtMs: nowMs,
            ),
          );
        }

        final safeName = AppPathResolver.safeArtistName(item.artistName);
        final hasCustomPhoto = customArtistFiles.contains('$safeName.jpg');
        newLinks.add(
          db.ArtistArtworksCompanion.insert(
            artistId: item.dbArtistId,
            artworkId: artworkId,
            primary: Value(!hasCustomPhoto),
          ),
        );
      }

      await _database.batch((batch) {
        if (newArtworks.isNotEmpty) {
          batch.insertAll(
            _database.artworks,
            newArtworks,
            mode: InsertMode.insertOrIgnore,
          );
        }
        for (final row in artworksNeedingThumbBackfill) {
          batch.update(
            _database.artworks,
            db.ArtworksCompanion(
              smallPath: Value(row.sourcePath),
              mediumPath: Value(row.sourcePath),
              largePath: Value(row.sourcePath),
            ),
            where: (a) => a.id.equals(row.id),
          );
        }
        if (newLinks.isNotEmpty) {
          batch.insertAll(
            _database.artistArtworks,
            newLinks,
            mode: InsertMode.insertOrIgnore,
          );
        }
      });
    } catch (_) {}
  }

  /// Resolves, downloads, and caches Subsonic/Navidrome artist pictures in batches.
  ///
  /// **Purpose**: Populates `artworks` and `artist_artworks` for artists synced via
  /// quick sync so the Library page displays actual Navidrome artist photos instead of placeholders.
  ///
  /// **Inputs**:
  /// - [server]: Remote Subsonic/Navidrome server instance.
  /// - [password]: Plaintext server credential.
  /// - [artistNameToRemoteId]: Map of artist display names to remote Subsonic artist IDs.
  ///
  /// **Outputs**: The number of artists whose artwork was cached and linked.
  ///
  /// **Side effects**: Calls `getArtists.view` once, downloads missing artist images to `arts/`,
  /// and inserts `artworks` + `artist_artworks` in batches of 20.
  @visibleForTesting
  Future<int> cacheSubsonicArtistCovers({
    required RemoteServer server,
    required String password,
    required Map<String, String> artistNameToRemoteId,
  }) async {
    try {
      final ctx = await _loadArtistArtworkCacheContext();
      if (ctx.artistsByLowerName.isEmpty) return 0;

      const subsonic = SubsonicService();
      final bulkEntries = await subsonic.getAllArtistCoverArt(server, password);

      final bulkById =
          <
            String,
            ({
              String id,
              String name,
              String? coverArtId,
              String? artistImageUrl,
            })
          >{};
      final bulkByLowerName =
          <
            String,
            ({
              String id,
              String name,
              String? coverArtId,
              String? artistImageUrl,
            })
          >{};
      for (final entry in bulkEntries) {
        if (entry.id.isNotEmpty) {
          bulkById[entry.id] = entry;
        }
        final lower = entry.name.toLowerCase().trim();
        if (lower.isNotEmpty) {
          bulkByLowerName.putIfAbsent(lower, () => entry);
        }
      }

      String? buildDirectUrl(String? coverArtId) {
        if (coverArtId == null || coverArtId.isEmpty) return null;
        if (coverArtId.startsWith('http://') ||
            coverArtId.startsWith('https://')) {
          return coverArtId;
        }
        return subsonic.buildCoverArtUrl(server, password, coverArtId);
      }

      String? sanitizeImageUrl(String? url) {
        if (url == null || url.isEmpty) return null;
        if (url.contains(_lastFmPlaceholderHash)) return null;
        return url;
      }

      final candidatesByDbId =
          <
            String,
            ({
              db.Artist dbArtist,
              String? primaryUrl,
              String? secondaryUrl,
              String? fallbackSubsonicId,
            })
          >{};

      void addCandidate(
        db.Artist dbArtist, {
        String? coverArtId,
        String? artistImageUrl,
        String? fallbackSubsonicId,
      }) {
        if (ctx.artistsWithArtwork.contains(dbArtist.id)) return;
        if (candidatesByDbId.containsKey(dbArtist.id)) return;

        final primaryUrl = buildDirectUrl(coverArtId);
        final secondaryUrl = sanitizeImageUrl(artistImageUrl);
        if (primaryUrl == null &&
            secondaryUrl == null &&
            (fallbackSubsonicId == null || fallbackSubsonicId.isEmpty)) {
          return;
        }

        candidatesByDbId[dbArtist.id] = (
          dbArtist: dbArtist,
          primaryUrl: primaryUrl ?? secondaryUrl,
          secondaryUrl:
              (primaryUrl != null &&
                  secondaryUrl != null &&
                  secondaryUrl != primaryUrl)
              ? secondaryUrl
              : null,
          fallbackSubsonicId: fallbackSubsonicId,
        );
      }

      for (final entry in bulkEntries) {
        final dbArtist =
            ctx.artistsByLowerName[entry.name.toLowerCase().trim()];
        if (dbArtist == null) continue;
        addCandidate(
          dbArtist,
          coverArtId: entry.coverArtId,
          artistImageUrl: entry.artistImageUrl,
          fallbackSubsonicId: entry.id.isNotEmpty ? entry.id : null,
        );
      }

      for (final entry in artistNameToRemoteId.entries) {
        final lower = entry.key.toLowerCase().trim();
        final dbArtist = ctx.artistsByLowerName[lower];
        if (dbArtist == null) continue;
        final bulk = bulkById[entry.value] ?? bulkByLowerName[lower];
        addCandidate(
          dbArtist,
          coverArtId: bulk?.coverArtId,
          artistImageUrl: bulk?.artistImageUrl,
          fallbackSubsonicId: entry.value,
        );
      }

      final candidates = candidatesByDbId.values.toList();
      if (candidates.isEmpty) return 0;

      var consecutiveNetworkFailures = 0;
      var cachedCount = 0;
      final pendingBatch =
          <({String dbArtistId, String artistName, String localPath})>[];

      Future<void> flushIfReady({bool force = false}) async {
        if (pendingBatch.isEmpty) return;
        if (!force && pendingBatch.length < 50) return;
        final toFlush =
            List<
              ({String dbArtistId, String artistName, String localPath})
            >.from(pendingBatch);
        pendingBatch.clear();
        await _flushArtistArtworksBatch(toFlush, ctx.customArtistFiles);
        if (!force) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      }

      await _runConcurrent(candidates, 4, (candidate) async {
        if (consecutiveNetworkFailures >= 5) return;

        String? localPath;
        bool networkFailed = false;

        if (candidate.primaryUrl != null) {
          final res = await _downloadCoverArtWithStatus(candidate.primaryUrl!);
          localPath = res.localPath;
          networkFailed = res.isNetworkError;
        }

        if (localPath == null &&
            !networkFailed &&
            candidate.secondaryUrl != null) {
          final res = await _downloadCoverArtWithStatus(
            candidate.secondaryUrl!,
          );
          localPath = res.localPath;
          networkFailed = res.isNetworkError;
        }

        if (localPath == null &&
            !networkFailed &&
            candidate.primaryUrl == null &&
            candidate.secondaryUrl == null &&
            candidate.fallbackSubsonicId != null) {
          final coverArtId = await subsonic.getArtistCoverArtId(
            server,
            password,
            candidate.fallbackSubsonicId!,
          );
          final fallbackUrl = sanitizeImageUrl(buildDirectUrl(coverArtId));
          if (fallbackUrl != null) {
            final res = await _downloadCoverArtWithStatus(fallbackUrl);
            localPath = res.localPath;
            networkFailed = res.isNetworkError;
          }
        }

        if (networkFailed) {
          consecutiveNetworkFailures++;
          return;
        }
        consecutiveNetworkFailures = 0;

        if (localPath != null && localPath.isNotEmpty) {
          cachedCount++;
          pendingBatch.add((
            dbArtistId: candidate.dbArtist.id,
            artistName: candidate.dbArtist.name,
            localPath: localPath,
          ));
          await flushIfReady();
        }
      }, isCancelled: () => consecutiveNetworkFailures >= 5);

      await flushIfReady(force: true);
      return cachedCount;
    } catch (_) {
      return 0;
    }
  }

  /// Downloads and caches Plex artist pictures in batches without blocking quick sync.
  ///
  /// **Purpose**: Populates `artworks` and `artist_artworks` for artists synced from Plex.
  ///
  /// **Inputs**:
  /// - [server]: Remote Plex server instance.
  /// - [token]: Plex authentication token.
  /// - [artistThumbs]: Map of artist display names to Plex `grandparentThumb` paths.
  ///
  /// **Outputs**: The number of artists whose artwork was cached and linked.
  ///
  /// **Side effects**: Downloads missing artist images to `arts/` and inserts records in batches of 20.
  @visibleForTesting
  Future<int> cachePlexArtistCovers({
    required RemoteServer server,
    required String token,
    required Map<String, String> artistThumbs,
  }) async {
    try {
      final ctx = await _loadArtistArtworkCacheContext();
      if (ctx.artistsByLowerName.isEmpty) return 0;

      const plex = PlexService();
      final candidates = <({db.Artist dbArtist, String artworkUrl})>[];
      final seenDbIds = <String>{};

      for (final entry in artistThumbs.entries) {
        final dbArtist = ctx.artistsByLowerName[entry.key.toLowerCase().trim()];
        if (dbArtist == null) continue;
        if (ctx.artistsWithArtwork.contains(dbArtist.id)) continue;
        if (!seenDbIds.add(dbArtist.id)) continue;

        final url = plex.buildCoverArtUrl(server, token, entry.value);
        if (url.isNotEmpty) {
          candidates.add((dbArtist: dbArtist, artworkUrl: url));
        }
      }

      if (candidates.isEmpty) return 0;

      var consecutiveNetworkFailures = 0;
      var cachedCount = 0;
      final pendingBatch =
          <({String dbArtistId, String artistName, String localPath})>[];

      Future<void> flushIfReady({bool force = false}) async {
        if (pendingBatch.isEmpty) return;
        if (!force && pendingBatch.length < 50) return;
        final toFlush =
            List<
              ({String dbArtistId, String artistName, String localPath})
            >.from(pendingBatch);
        pendingBatch.clear();
        await _flushArtistArtworksBatch(toFlush, ctx.customArtistFiles);
        if (!force) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      }

      await _runConcurrent(candidates, 4, (candidate) async {
        if (consecutiveNetworkFailures >= 5) return;
        final res = await _downloadCoverArtWithStatus(candidate.artworkUrl);
        if (res.isNetworkError) {
          consecutiveNetworkFailures++;
          return;
        }
        consecutiveNetworkFailures = 0;

        if (res.localPath != null && res.localPath!.isNotEmpty) {
          cachedCount++;
          pendingBatch.add((
            dbArtistId: candidate.dbArtist.id,
            artistName: candidate.dbArtist.name,
            localPath: res.localPath!,
          ));
          await flushIfReady();
        }
      }, isCancelled: () => consecutiveNetworkFailures >= 5);

      await flushIfReady(force: true);
      return cachedCount;
    } catch (_) {
      return 0;
    }
  }

  static bool _isNetworkOrTimeoutError(Object error) {
    if (error is TimeoutException ||
        error is SocketException ||
        error is http.ClientException ||
        error is HandshakeException ||
        error is HttpException) {
      return true;
    }
    final msg = error.toString().toLowerCase();
    return msg.contains('timed out') ||
        msg.contains('timeout') ||
        msg.contains('connection refused') ||
        msg.contains('connection reset') ||
        msg.contains('network is unreachable') ||
        msg.contains('host lookup failed') ||
        msg.contains('handshake') ||
        msg.contains('broken pipe') ||
        msg.contains('connection closed');
  }

  /// Returns true when [trackId] already has a front cover artwork row pointing
  /// to an existing, non-empty local image file on disk.
  ///
  /// **Purpose**: Prevents completed remote downloads from overwriting an
  /// existing local or probed embedded front cover with a server-resized cover,
  /// which would downgrade artwork resolution and split uniform album artwork.
  ///
  /// **Inputs**:
  /// - [trackId]: Local track identifier to check.
  ///
  /// **Outputs**: `true` if a non-empty local front cover file exists on disk.
  ///
  /// **Side effects**: Reads `track_artworks`/`artworks` and checks file status.
  @visibleForTesting
  Future<bool> hasValidLocalFrontArtwork(String trackId) async {
    final existingFront = await _database.getTrackArtwork(
      trackId,
      type: PictureType.coverFront,
    );
    if (existingFront == null) return false;
    final rawPath = existingFront.sourcePath.trim();
    if (rawPath.isEmpty ||
        ArtworkPie.isNetworkUrl(rawPath) ||
        rawPath.startsWith('remote://') ||
        rawPath.startsWith('sftp://') ||
        rawPath.startsWith('content://')) {
      return false;
    }
    final resolved = AppPathResolver.resolve(rawPath);
    final file = File(resolved);
    return file.existsSync() && file.lengthSync() > 0;
  }

  /// Downloads a cover art image from [url] and saves it to the app arts directory
  /// using sha256 deduplication (same convention as [ArtworkExtractor]).
  ///
  /// Returns the local file path on success, or null if the download fails.
  Future<String?> _downloadAndCacheCoverArt(String url) async {
    final res = await _downloadCoverArtWithStatus(url);
    return res.localPath;
  }

  /// Downloads a cover art image from [url], distinguishing network/5xx errors from missing images (404).
  Future<({String? localPath, bool isNetworkError})>
  _downloadCoverArtWithStatus(String url) async {
    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 500) {
        return (localPath: null, isNetworkError: true);
      }
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        return (localPath: null, isNetworkError: false);
      }

      final bytes = response.bodyBytes;
      if (bytes.length < 4) {
        return (localPath: null, isNetworkError: false);
      }

      // Validate image binary header bytes (skip saving if server returned JSON/HTML error)
      final isJpeg = bytes[0] == 0xFF && bytes[1] == 0xD8;
      final isPng = bytes[0] == 0x89 && bytes[1] == 0x50;
      final isWebp =
          bytes.length >= 12 &&
          bytes[8] == 0x57 &&
          bytes[9] == 0x45 &&
          bytes[10] == 0x42 &&
          bytes[11] == 0x50;
      final isGif = bytes[0] == 0x47 && bytes[1] == 0x49 && bytes[2] == 0x46;

      if (!isJpeg && !isPng && !isWebp && !isGif) {
        return (localPath: null, isNetworkError: false);
      }
      final hash = sha256.convert(bytes).toString();

      // Determine extension from Content-Type header.
      String ext = '.jpg';
      final contentType = response.headers['content-type'] ?? '';
      if (contentType.contains('png')) {
        ext = '.png';
      } else if (contentType.contains('webp')) {
        ext = '.webp';
      }

      final docsPath = await AppPathResolver.getDocsPath();
      final artsDir = Directory('$docsPath/arts');
      if (!artsDir.existsSync()) {
        await artsDir.create(recursive: true);
      }

      final destFile = File('${artsDir.path}/$hash$ext');
      if (!destFile.existsSync() || destFile.lengthSync() == 0) {
        await destFile.writeAsBytes(bytes, flush: true);
      }
      return (localPath: destFile.path, isNetworkError: false);
    } catch (error, stack) {
      final isNet = _isNetworkOrTimeoutError(error);
      if (!isNet) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: '_downloadAndCacheCoverArt failed for $url',
        );
      }
      return (localPath: null, isNetworkError: isNet);
    }
  }

  /// Checks whether an artist already has a custom photo uploaded/pinned on disk by the user.
  Future<bool> _hasCustomArtistDiskPhoto(String artistName) async {
    final docs = await getApplicationDocumentsDirectory();
    final safeName = AppPathResolver.safeArtistName(artistName);
    final diskFile = File(p.join(docs.path, 'artists', '$safeName.jpg'));
    return diskFile.existsSync() && diskFile.lengthSync() > 0;
  }

  /// Checks and fetches Subsonic artist info / biography for [artistName] if not already saved locally.
  ///
  /// **Purpose**: Populates the local artist biography in both `artists` and `artistMetadata` tables
  /// when importing, downloading, or streaming tracks from a Subsonic/Navidrome server.
  ///
  /// **Inputs**:
  /// - [server]: Remote Subsonic server instance.
  /// - [password]: Server credential.
  /// - [artistName]: Display name of the artist.
  /// - [subsonicArtistId]: Remote Subsonic ID of the artist.
  ///
  /// **Outputs**: A [Future] that completes when the bio check/update is done.
  ///
  /// **Side effects**: Queries database; performs network fetch if bio is missing; updates `artists` and `artistMetadata`.
  Future<void> _processSubsonicArtistBio({
    required RemoteServer server,
    required String password,
    required String artistName,
    required String subsonicArtistId,
  }) async {
    try {
      final trimmedName = artistName.trim();
      if (trimmedName.isEmpty ||
          subsonicArtistId.isEmpty ||
          trimmedName == 'Unknown Artist') {
        return;
      }

      // Check if artist already has bio saved locally
      final existingArtist =
          await (_database.select(_database.artists)
                ..where((a) => a.name.equals(trimmedName))
                ..limit(1))
              .getSingleOrNull();

      final existingMeta =
          await (_database.select(_database.artistMetadata)
                ..where((m) => m.artistName.equals(trimmedName))
                ..limit(1))
              .getSingleOrNull();

      final hasArtistBio =
          existingArtist?.bio != null && existingArtist!.bio!.trim().isNotEmpty;
      final hasMetaBio =
          existingMeta?.bio != null && existingMeta!.bio!.trim().isNotEmpty;

      final wikiUrl =
          'https://en.wikipedia.org/wiki/${Uri.encodeComponent(trimmedName.replaceAll(' ', '_'))}';

      // If artist info / bio is already saved locally in both places, migrate Last.fm URLs if needed
      if (hasArtistBio && hasMetaBio) {
        final metaHasLastFm =
            existingMeta.linkUrl?.contains('last.fm') ?? false;
        final artistHasLastFm =
            existingArtist.linkUrl?.contains('last.fm') ?? false;
        if (metaHasLastFm || artistHasLastFm) {
          if (metaHasLastFm) {
            await _database
                .into(_database.artistMetadata)
                .insertOnConflictUpdate(
                  db.ArtistMetadataCompanion(
                    artistName: Value(trimmedName),
                    linkUrl: Value(wikiUrl),
                  ),
                );
          }
          if (artistHasLastFm) {
            await (_database.update(_database.artists)
                  ..where((a) => a.id.equals(existingArtist.id)))
                .write(db.ArtistsCompanion(linkUrl: Value(wikiUrl)));
          }
        }
        return;
      }

      // If one table has bio but the other doesn't, sync without network call
      if (hasArtistBio && !hasMetaBio) {
        final link =
            (existingArtist.linkUrl != null &&
                !existingArtist.linkUrl!.contains('last.fm'))
            ? existingArtist.linkUrl
            : wikiUrl;
        await _database
            .into(_database.artistMetadata)
            .insertOnConflictUpdate(
              db.ArtistMetadataCompanion(
                artistName: Value(trimmedName),
                bio: Value(existingArtist.bio),
                linkUrl: Value(link),
              ),
            );
        return;
      } else if (!hasArtistBio && hasMetaBio) {
        if (existingArtist != null) {
          final link =
              (existingMeta.linkUrl != null &&
                  !existingMeta.linkUrl!.contains('last.fm'))
              ? existingMeta.linkUrl
              : wikiUrl;
          await (_database.update(
            _database.artists,
          )..where((a) => a.id.equals(existingArtist.id))).write(
            db.ArtistsCompanion(
              bio: Value(existingMeta.bio),
              linkUrl: Value(link),
            ),
          );
        }
        return;
      }

      // Neither has bio saved locally: fetch from Subsonic / Navidrome
      final info = await const SubsonicService().getArtistInfo(
        server,
        password,
        subsonicArtistId,
      );

      if (info == null) return;

      final cleanBio = SubsonicService.cleanBiography(info.biography);
      final hasLastFm = info.lastFmUrl != null && info.lastFmUrl!.isNotEmpty;
      final hasMbz =
          info.musicBrainzId != null && info.musicBrainzId!.isNotEmpty;

      if (cleanBio == null && !hasLastFm && !hasMbz) return;

      // Save to normalized Artists table
      if (existingArtist != null) {
        final shouldSetLink =
            (existingArtist.linkUrl == null ||
                existingArtist.linkUrl!.isEmpty ||
                existingArtist.linkUrl!.contains('last.fm')) &&
            (hasLastFm || cleanBio != null);

        await (_database.update(
          _database.artists,
        )..where((a) => a.id.equals(existingArtist.id))).write(
          db.ArtistsCompanion(
            bio: cleanBio != null ? Value(cleanBio) : const Value.absent(),
            linkUrl: shouldSetLink ? Value(wikiUrl) : const Value.absent(),
            musicBrainzId:
                (existingArtist.musicBrainzId == null ||
                        existingArtist.musicBrainzId!.isEmpty) &&
                    hasMbz
                ? Value(info.musicBrainzId)
                : const Value.absent(),
          ),
        );
      } else {
        final newArtistId = _uuid.v4();
        await _database
            .into(_database.artists)
            .insert(
              db.ArtistsCompanion.insert(
                id: newArtistId,
                name: trimmedName,
                bio: Value(cleanBio),
                linkUrl: (hasLastFm || cleanBio != null)
                    ? Value(wikiUrl)
                    : const Value.absent(),
                musicBrainzId: Value(info.musicBrainzId),
              ),
            );
      }

      // Save to ArtistMetadata table for UI observation
      if (cleanBio != null || hasLastFm) {
        final existingMetaLink = existingMeta?.linkUrl;
        final shouldSetMetaLink =
            existingMetaLink == null ||
            existingMetaLink.isEmpty ||
            existingMetaLink.contains('last.fm');

        await _database
            .into(_database.artistMetadata)
            .insertOnConflictUpdate(
              db.ArtistMetadataCompanion(
                artistName: Value(trimmedName),
                bio: Value(cleanBio ?? existingMeta?.bio),
                linkUrl: shouldSetMetaLink
                    ? Value(wikiUrl)
                    : Value(existingMetaLink),
              ),
            );
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason:
            '_processSubsonicArtistBio failed for $artistName ($subsonicArtistId)',
      );
    }
  }

  /// Fetches the artist picture from Subsonic using [subsonicArtistId]
  /// and saves it locally. If the artist doesn't have a photo set, marks it as primary.
  /// If the artist already has a photo, saves it with primary = false for suggestions.
  Future<void> _processSubsonicArtistArtwork({
    required RemoteServer server,
    required String password,
    required String artistName,
    required String subsonicArtistId,
  }) async {
    try {
      if (artistName.isEmpty || subsonicArtistId.isEmpty) return;

      // Safeguard: ensure artist bio is also processed
      unawaited(
        _processSubsonicArtistBio(
          server: server,
          password: password,
          artistName: artistName,
          subsonicArtistId: subsonicArtistId,
        ),
      );

      // Find artist in database
      final existingArtist =
          await (_database.select(_database.artists)
                ..where((a) => a.name.equals(artistName))
                ..limit(1))
              .getSingleOrNull();

      if (existingArtist == null) return;
      final dbArtistId = existingArtist.id;

      // 1. Get the actual coverArt ID or image URL for the artist via getArtist.view
      final artistCoverArtId = await const SubsonicService()
          .getArtistCoverArtId(server, password, subsonicArtistId);

      if (artistCoverArtId == null || artistCoverArtId.isEmpty) return;

      // 2. Build direct URL to artist picture
      final String artistArtworkUrl;
      if (artistCoverArtId.startsWith('http://') ||
          artistCoverArtId.startsWith('https://')) {
        artistArtworkUrl = artistCoverArtId;
      } else {
        artistArtworkUrl = const SubsonicService().buildCoverArtUrl(
          server,
          password,
          artistCoverArtId,
        );
      }

      // 3. Download and cache the artist picture
      final localImagePath = await _downloadAndCacheCoverArt(artistArtworkUrl);
      if (localImagePath == null || localImagePath.isEmpty) return;

      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      final thumbs = await ArtworkThumbnailService().generateThumbnails(
        localImagePath,
      );

      final existingArtworkRecord =
          await (_database.select(_database.artworks)
                ..where((a) => a.sourcePath.equals(localImagePath))
                ..limit(1))
              .getSingleOrNull();

      final String artworkId;
      if (existingArtworkRecord != null) {
        artworkId = existingArtworkRecord.id;
      } else {
        artworkId = _uuid.v4();
        await _database
            .into(_database.artworks)
            .insertOnConflictUpdate(
              db.ArtworksCompanion.insert(
                id: artworkId,
                sourcePath: localImagePath,
                smallPath: Value(thumbs?.smallPath),
                mediumPath: Value(thumbs?.mediumPath),
                largePath: Value(thumbs?.largePath),
                createdAtMs: nowMs,
              ),
            );
      }

      final existingLink =
          await (_database.select(_database.artistArtworks)..where(
                (aa) =>
                    aa.artistId.equals(dbArtistId) &
                    aa.artworkId.equals(artworkId),
              ))
              .getSingleOrNull();

      final hasCustomPhoto = await _hasCustomArtistDiskPhoto(artistName);

      if (existingLink == null) {
        await _database
            .into(_database.artistArtworks)
            .insertOnConflictUpdate(
              db.ArtistArtworksCompanion.insert(
                artistId: dbArtistId,
                artworkId: artworkId,
                primary: Value(!hasCustomPhoto),
              ),
            );
      }

      if (!hasCustomPhoto) {
        await _database.setPrimaryArtistArtwork(dbArtistId, artworkId);
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason:
            '_processSubsonicArtistArtwork failed for $artistName ($subsonicArtistId)',
      );
    }
  }

  /// Fetches the artist picture from Plex using [artistThumb]
  /// and saves it locally. If the artist doesn't have a photo set, marks it as primary.
  /// If the artist already has a photo, saves it with primary = false for suggestions.
  Future<void> _processPlexArtistArtwork({
    required RemoteServer server,
    required String token,
    required String artistName,
    required String artistThumb,
  }) async {
    try {
      if (artistName.isEmpty || artistThumb.isEmpty) return;

      // Safeguard: ensure artist bio is also processed
      unawaited(
        _processPlexArtistBio(
          server: server,
          token: token,
          artistName: artistName,
        ),
      );

      // Find artist in database
      final existingArtist =
          await (_database.select(_database.artists)
                ..where((a) => a.name.equals(artistName))
                ..limit(1))
              .getSingleOrNull();

      if (existingArtist == null) return;
      final dbArtistId = existingArtist.id;

      // 1. Build direct URL to Plex artist picture
      final artistArtworkUrl = const PlexService().buildCoverArtUrl(
        server,
        token,
        artistThumb,
      );

      // 2. Download and cache the artist picture
      final localImagePath = await _downloadAndCacheCoverArt(artistArtworkUrl);
      if (localImagePath == null || localImagePath.isEmpty) return;

      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      final thumbs = await ArtworkThumbnailService().generateThumbnails(
        localImagePath,
      );

      final existingArtworkRecord =
          await (_database.select(_database.artworks)
                ..where((a) => a.sourcePath.equals(localImagePath))
                ..limit(1))
              .getSingleOrNull();

      final String artworkId;
      if (existingArtworkRecord != null) {
        artworkId = existingArtworkRecord.id;
      } else {
        artworkId = _uuid.v4();
        await _database
            .into(_database.artworks)
            .insertOnConflictUpdate(
              db.ArtworksCompanion.insert(
                id: artworkId,
                sourcePath: localImagePath,
                smallPath: Value(thumbs?.smallPath),
                mediumPath: Value(thumbs?.mediumPath),
                largePath: Value(thumbs?.largePath),
                createdAtMs: nowMs,
              ),
            );
      }

      final existingLink =
          await (_database.select(_database.artistArtworks)..where(
                (aa) =>
                    aa.artistId.equals(dbArtistId) &
                    aa.artworkId.equals(artworkId),
              ))
              .getSingleOrNull();

      final hasCustomPhoto = await _hasCustomArtistDiskPhoto(artistName);

      if (existingLink == null) {
        await _database
            .into(_database.artistArtworks)
            .insertOnConflictUpdate(
              db.ArtistArtworksCompanion.insert(
                artistId: dbArtistId,
                artworkId: artworkId,
                primary: Value(!hasCustomPhoto),
              ),
            );
      }

      if (!hasCustomPhoto) {
        await _database.setPrimaryArtistArtwork(dbArtistId, artworkId);
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason:
            '_processPlexArtistArtwork failed for $artistName ($artistThumb)',
      );
    }
  }

  /// Fetches the artist biography and information from Plex using [plexArtistId]
  /// or [artistName] and saves it locally.
  Future<void> _processPlexArtistBio({
    required RemoteServer server,
    required String token,
    required String artistName,
    String? plexArtistId,
  }) async {
    try {
      final trimmedName = artistName.trim();
      if (trimmedName.isEmpty || trimmedName == 'Unknown Artist') {
        return;
      }

      // Check if artist already has bio saved locally
      final existingArtist =
          await (_database.select(_database.artists)
                ..where((a) => a.name.equals(trimmedName))
                ..limit(1))
              .getSingleOrNull();

      final existingMeta =
          await (_database.select(_database.artistMetadata)
                ..where((m) => m.artistName.equals(trimmedName))
                ..limit(1))
              .getSingleOrNull();

      final hasArtistBio =
          existingArtist?.bio != null && existingArtist!.bio!.trim().isNotEmpty;
      final hasMetaBio =
          existingMeta?.bio != null && existingMeta!.bio!.trim().isNotEmpty;

      final wikiUrl =
          'https://en.wikipedia.org/wiki/${Uri.encodeComponent(trimmedName.replaceAll(' ', '_'))}';

      // If artist info / bio is already saved locally in both places, migrate Last.fm URLs if needed
      if (hasArtistBio && hasMetaBio) {
        final metaHasLastFm =
            existingMeta.linkUrl?.contains('last.fm') ?? false;
        final artistHasLastFm =
            existingArtist.linkUrl?.contains('last.fm') ?? false;
        if (metaHasLastFm || artistHasLastFm) {
          if (metaHasLastFm) {
            await _database
                .into(_database.artistMetadata)
                .insertOnConflictUpdate(
                  db.ArtistMetadataCompanion(
                    artistName: Value(trimmedName),
                    linkUrl: Value(wikiUrl),
                  ),
                );
          }
          if (artistHasLastFm) {
            await (_database.update(_database.artists)
                  ..where((a) => a.id.equals(existingArtist.id)))
                .write(db.ArtistsCompanion(linkUrl: Value(wikiUrl)));
          }
        }
        return;
      }

      // If one table has bio but the other doesn't, sync without network call
      if (hasArtistBio && !hasMetaBio) {
        final link =
            (existingArtist.linkUrl != null &&
                !existingArtist.linkUrl!.contains('last.fm'))
            ? existingArtist.linkUrl
            : wikiUrl;
        await _database
            .into(_database.artistMetadata)
            .insertOnConflictUpdate(
              db.ArtistMetadataCompanion(
                artistName: Value(trimmedName),
                bio: Value(existingArtist.bio),
                linkUrl: Value(link),
              ),
            );
        return;
      } else if (!hasArtistBio && hasMetaBio) {
        if (existingArtist != null) {
          final link =
              (existingMeta.linkUrl != null &&
                  !existingMeta.linkUrl!.contains('last.fm'))
              ? existingMeta.linkUrl
              : wikiUrl;
          await (_database.update(
            _database.artists,
          )..where((a) => a.id.equals(existingArtist.id))).write(
            db.ArtistsCompanion(
              bio: Value(existingMeta.bio),
              linkUrl: Value(link),
            ),
          );
        }
        return;
      }

      // Neither has bio saved locally: fetch from Plex
      final info = await const PlexService().getArtistInfo(
        server,
        token,
        artistRatingKey: plexArtistId,
        artistName: trimmedName,
      );

      if (info == null) return;

      final cleanBio = info.biography;
      final hasMbz =
          info.musicBrainzId != null && info.musicBrainzId!.isNotEmpty;

      if (cleanBio == null && !hasMbz) return;

      // Save to normalized Artists table
      if (existingArtist != null) {
        final shouldSetLink =
            (existingArtist.linkUrl == null ||
                existingArtist.linkUrl!.isEmpty ||
                existingArtist.linkUrl!.contains('last.fm')) &&
            cleanBio != null;

        await (_database.update(
          _database.artists,
        )..where((a) => a.id.equals(existingArtist.id))).write(
          db.ArtistsCompanion(
            bio: cleanBio != null ? Value(cleanBio) : const Value.absent(),
            linkUrl: shouldSetLink ? Value(wikiUrl) : const Value.absent(),
            musicBrainzId:
                (existingArtist.musicBrainzId == null ||
                        existingArtist.musicBrainzId!.isEmpty) &&
                    hasMbz
                ? Value(info.musicBrainzId)
                : const Value.absent(),
          ),
        );
      } else {
        final newArtistId = _uuid.v4();
        await _database
            .into(_database.artists)
            .insert(
              db.ArtistsCompanion.insert(
                id: newArtistId,
                name: trimmedName,
                bio: Value(cleanBio),
                linkUrl: cleanBio != null
                    ? Value(wikiUrl)
                    : const Value.absent(),
                musicBrainzId: Value(info.musicBrainzId),
              ),
            );
      }

      // Save to ArtistMetadata table for UI observation
      if (cleanBio != null) {
        final existingMetaLink = existingMeta?.linkUrl;
        final shouldSetMetaLink =
            existingMetaLink == null ||
            existingMetaLink.isEmpty ||
            existingMetaLink.contains('last.fm');

        await _database
            .into(_database.artistMetadata)
            .insertOnConflictUpdate(
              db.ArtistMetadataCompanion(
                artistName: Value(trimmedName),
                bio: Value(cleanBio),
                linkUrl: shouldSetMetaLink
                    ? Value(wikiUrl)
                    : Value(existingMetaLink),
              ),
            );
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: '_processPlexArtistBio failed for $artistName ($plexArtistId)',
      );
    }
  }

  @override
  Future<Result<List<RemotePlaylist>>> getRemotePlaylists(
    String serverId,
  ) async {
    try {
      final serverRow = await (_database.select(
        _database.remoteServers,
      )..where((s) => s.id.equals(serverId))).getSingleOrNull();
      if (serverRow == null) {
        return const ErrorResult(RemoteFailure('Server not found'));
      }
      final server = EntityMappers.remoteServerFromRow(serverRow);
      final credential =
          await _readCredential(serverId, caller: 'getRemotePlaylists') ?? '';

      if (server.serverType == ServerType.subsonic) {
        final playlists = await const SubsonicService().getPlaylists(
          server,
          credential,
        );
        return Success(playlists);
      } else if (server.serverType == ServerType.plex) {
        final playlists = await const PlexService().getPlaylists(
          server,
          credential,
        );
        return Success(playlists);
      } else if (server.serverType == ServerType.sftp) {
        final listRes = await listDirectory(serverId, server.remoteRoot);
        if (listRes is ErrorResult<List<RemoteEntry>>) {
          return ErrorResult(listRes.failure);
        }
        final entries = listRes.dataOrThrow;
        final playlists = <RemotePlaylist>[];
        for (final e in entries) {
          if (!e.isDirectory) {
            final ext = p.extension(e.name).toLowerCase();
            if (ext == '.m3u' || ext == '.m3u8' || ext == '.xspf') {
              playlists.add(
                RemotePlaylist(
                  id: e.path,
                  name: p.basenameWithoutExtension(e.name),
                ),
              );
            }
          }
        }
        return Success(playlists);
      }
      return const Success([]);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'getRemotePlaylists failed for $serverId',
      );
      return ErrorResult(RemoteFailure(_friendlyErrorMessage(error)));
    }
  }

  @override
  Future<Result<List<RemotePlaylistTrack>>> getRemotePlaylistTracks(
    String serverId,
    String playlistId,
  ) async {
    try {
      final serverRow = await (_database.select(
        _database.remoteServers,
      )..where((s) => s.id.equals(serverId))).getSingleOrNull();
      if (serverRow == null) {
        return const ErrorResult(RemoteFailure('Server not found'));
      }
      final server = EntityMappers.remoteServerFromRow(serverRow);
      final credential =
          await _readCredential(
            serverId,
            caller: 'getRemotePlaylistTracks(playlist=$playlistId)',
          ) ??
          '';

      if (server.serverType == ServerType.subsonic) {
        final tracks = await const SubsonicService().getPlaylistTracks(
          server,
          credential,
          playlistId,
        );
        return Success(tracks);
      } else if (server.serverType == ServerType.plex) {
        final tracks = await const PlexService().getPlaylistTracks(
          server,
          credential,
          playlistId,
        );
        return Success(tracks);
      } else if (server.serverType == ServerType.sftp) {
        SSHClient? client;
        try {
          client = await _connect(serverId);
          final sftp = await client.sftp();
          final file = await sftp.open(playlistId);
          final bytes = await file.readBytes();
          await file.close();
          final content = utf8.decode(bytes, allowMalformed: true);
          final ext = p.extension(playlistId).toLowerCase();
          final parsed = ext == '.xspf'
              ? PlaylistFormatService.parseXspf(
                  content,
                  baseDir: p.dirname(playlistId),
                  defaultTitle: p.basenameWithoutExtension(playlistId),
                )
              : PlaylistFormatService.parseM3u(
                  content,
                  baseDir: p.dirname(playlistId),
                  defaultTitle: p.basenameWithoutExtension(playlistId),
                );

          final tracks = <RemotePlaylistTrack>[];
          for (final item in parsed.items) {
            final remotePath = p.isAbsolute(item.location)
                ? item.location
                : p.normalize(p.join(p.dirname(playlistId), item.location));
            final title = item.title ?? p.basenameWithoutExtension(remotePath);
            tracks.add(
              RemotePlaylistTrack(
                entry: RemoteEntry(
                  name: title,
                  path: remotePath,
                  isDirectory: false,
                ),
                title: title,
                artist: item.artist,
                durationMs: item.durationMs ?? 0,
              ),
            );
          }
          return Success(tracks);
        } finally {
          client?.close();
        }
      }
      return const Success([]);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'getRemotePlaylistTracks failed for $serverId ($playlistId)',
      );
      return ErrorResult(RemoteFailure(_friendlyErrorMessage(error)));
    }
  }

  @override
  Future<Result<Playlist>> importRemotePlaylist(
    String serverId,
    RemotePlaylist playlist, {
    void Function(int processed, int total, String trackName)? onProgress,
  }) async {
    try {
      final serverRow = await (_database.select(
        _database.remoteServers,
      )..where((s) => s.id.equals(serverId))).getSingleOrNull();
      if (serverRow == null) {
        return const ErrorResult(RemoteFailure('Server not found'));
      }
      final server = EntityMappers.remoteServerFromRow(serverRow);
      final credential =
          await _readCredential(
            serverId,
            caller: 'importRemotePlaylist(playlist=${playlist.id})',
          ) ??
          '';

      // 1. Fetch tracks belonging to this remote playlist
      final tracksRes = await getRemotePlaylistTracks(serverId, playlist.id);
      if (tracksRes is ErrorResult<List<RemotePlaylistTrack>>) {
        return ErrorResult(tracksRes.failure);
      }
      final remoteTracks = tracksRes.dataOrThrow;

      // 2. Query all existing tracks in local library for this server to check if already added
      final prefix = 'remote://$serverId/';
      final existingRows =
          await (_database.select(_database.tracks)..where(
                (t) =>
                    t.deleteAtMs.isNull() &
                    (t.path.like('$prefix%') | t.remotePath.isNotNull()),
              ))
              .get();

      final existingByPath = <String, String>{};
      for (final row in existingRows) {
        if (row.path.startsWith(prefix)) {
          final rPath = row.remotePath ?? row.path.substring(prefix.length);
          existingByPath[rPath] = row.id;
          if (row.remotePath != null) {
            existingByPath[row.remotePath!] = row.id;
          }
        } else if (row.remotePath != null) {
          existingByPath[row.remotePath!] = row.id;
        }
      }

      // Also check completed download jobs
      final completedJobs =
          await (_database.select(_database.downloadJobs)..where(
                (j) =>
                    j.serverId.equals(serverId) &
                    j.status.equalsValue(DownloadStatus.completed),
              ))
              .get();
      for (final job in completedJobs) {
        if (!existingByPath.containsKey(job.remotePath)) {
          final localTrack =
              await (_database.select(_database.tracks)..where(
                    (t) =>
                        t.deleteAtMs.isNull() &
                        (t.path.equals(job.localPath) |
                            t.remotePath.equals(job.remotePath)),
                  ))
                  .getSingleOrNull();
          if (localTrack != null && _localFileExists(localTrack.path)) {
            existingByPath[job.remotePath] = localTrack.id;
          }
        }
      }

      final resolvedTrackIds = <String>[];
      final total = remoteTracks.length;

      // 3. For each track, check if already added to library. If not, add to library.
      for (var i = 0; i < remoteTracks.length; i++) {
        final rTrack = remoteTracks[i];
        final trackName = rTrack.title ?? rTrack.entry.name;
        onProgress?.call(i + 1, total, trackName);

        final entryPath = rTrack.entry.path;
        String? trackId = existingByPath[entryPath];

        if (trackId == null) {
          // Not yet added: add to library
          final addRes = await addToLibrary(
            serverId: serverId,
            entry: rTrack.entry,
            preloadedMetadata: rTrack.metadata,
          );
          if (addRes is Success<Track>) {
            final addedTrack = addRes.dataOrThrow;
            trackId = addedTrack.id;
            existingByPath[entryPath] = trackId;
          }
        }

        if (trackId != null && !resolvedTrackIds.contains(trackId)) {
          resolvedTrackIds.add(trackId);
        }
      }

      // 4. Download and cache cover artwork if available
      File? coverFile;
      if (playlist.coverArt != null && playlist.coverArt!.isNotEmpty) {
        String? coverUrl;
        if (server.serverType == ServerType.subsonic) {
          coverUrl = const SubsonicService().buildCoverArtUrl(
            server,
            credential,
            playlist.coverArt!,
          );
        } else if (server.serverType == ServerType.plex) {
          coverUrl = const PlexService().buildCoverArtUrl(
            server,
            credential,
            playlist.coverArt!,
          );
        }
        if (coverUrl != null) {
          final cachedCover = await _downloadAndCacheCoverArt(coverUrl);
          if (cachedCover != null) {
            coverFile = File(cachedCover);
          }
        }
      }

      // 5. Find existing local playlist by remote identity (serverId + playlist.id) or fallback to name
      final playlistRepo = getIt<PlaylistRepository>();
      final existingByRemoteId =
          await (_database.select(_database.playlists)..where(
                (p) =>
                    p.remoteServerId.equals(serverId) &
                    p.remotePlaylistId.equals(playlist.id),
              ))
              .get();

      db.Playlist? matchedRow = existingByRemoteId.firstOrNull;

      if (matchedRow == null) {
        // Fallback: match by name for playlists imported prior to schema v56
        final existingByName =
            await (_database.select(_database.playlists)..where(
                  (p) =>
                      p.name.equals(playlist.name) & p.isSystem.equals(false),
                ))
                .get();
        matchedRow = existingByName.firstOrNull;
        if (matchedRow != null && matchedRow.remoteServerId == null) {
          // Link this legacy playlist to the remote identity
          await (_database.update(
            _database.playlists,
          )..where((p) => p.id.equals(matchedRow!.id))).write(
            db.PlaylistsCompanion(
              remoteServerId: Value(serverId),
              remotePlaylistId: Value(playlist.id),
            ),
          );
        }
      }

      final String targetPlaylistId;
      final Playlist targetPlaylist;

      if (matchedRow != null) {
        targetPlaylistId = matchedRow.id;
        targetPlaylist = EntityMappers.playlistFromRow(
          matchedRow,
          trackCount: 0,
        );
      } else {
        final createRes = await playlistRepo.createPlaylist(
          playlist.name,
          description: playlist.comment,
          coverFile: coverFile,
          remoteServerId: serverId,
          remotePlaylistId: playlist.id,
        );
        if (createRes is ErrorResult<Playlist>) {
          return createRes;
        }
        final created = createRes.dataOrThrow;
        targetPlaylistId = created.id;
        targetPlaylist = created;
      }

      // 6. Add tracks to playlist (skips tracks already in playlist)
      if (resolvedTrackIds.isNotEmpty) {
        await playlistRepo.addTracks(targetPlaylistId, resolvedTrackIds);
      }

      // Fetch the updated playlist entity with trackCount
      final updatedPlaylists = await playlistRepo.watchPlaylists().first;
      final finalPlaylist = updatedPlaylists.firstWhere(
        (p) => p.id == targetPlaylistId,
        orElse: () => targetPlaylist,
      );

      return Success(finalPlaylist);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'importRemotePlaylist failed for $serverId (${playlist.name})',
      );
      return ErrorResult(RemoteFailure(_friendlyErrorMessage(error)));
    }
  }
}

class _DownloadParams {
  final String host;
  final int port;
  final String username;
  final String password;
  final String remotePath;
  final String localPath;
  final SendPort sendPort;
  final int? maxAllowedBytes;
  final int minFreeReserveBytes;
  final int? downloadLimitBytes;
  final int? availableDeviceBytes;
  final int usedDownloadBytes;
  final int reservedInFlightBytes;

  _DownloadParams({
    required this.host,
    required this.port,
    required this.username,
    required this.password,
    required this.remotePath,
    required this.localPath,
    required this.sendPort,
    this.maxAllowedBytes,
    this.minFreeReserveBytes = AppConstants.minFreeStorageBytes,
    this.downloadLimitBytes,
    this.availableDeviceBytes,
    this.usedDownloadBytes = 0,
    this.reservedInFlightBytes = 0,
  });

  ({StorageBlockReason reason, String message}) buildStorageExceededMessage(
    int requiredBytes,
  ) {
    final available = availableDeviceBytes;
    if (available != null &&
        available - reservedInFlightBytes - requiredBytes <
            minFreeReserveBytes) {
      return (
        reason: StorageBlockReason.lowDeviceSpace,
        message:
            'Not enough device storage available (keeping at least '
            '${DownloadStorageGuard.formatBytes(minFreeReserveBytes)} free). '
            'Free up space to continue downloading.',
      );
    }
    final limit = downloadLimitBytes;
    if (limit != null &&
        usedDownloadBytes + reservedInFlightBytes + requiredBytes > limit) {
      return (
        reason: StorageBlockReason.downloadLimitReached,
        message:
            'Download storage limit reached '
            '(${DownloadStorageGuard.formatBytes(limit)}). '
            'Increase the limit in Settings > Downloads or free up downloaded tracks.',
      );
    }
    return (
      reason: StorageBlockReason.diskFull,
      message: DownloadStorageGuard.diskFullException().message,
    );
  }
}

class _ActiveJob {
  final Isolate? isolate;
  final ReceivePort? receivePort;
  final http.Client? httpClient;

  _ActiveJob({this.isolate, this.receivePort, this.httpClient});

  void dispose() {
    httpClient?.close();
    isolate?.kill(priority: Isolate.beforeNextEvent);
    receivePort?.close();
  }
}

Future<void> _downloadIsolateEntrypoint(_DownloadParams params) async {
  SSHClient? client;
  IOSink? ios;
  final tempPath = '${params.localPath}.tmp';
  final tempFile = File(tempPath);

  try {
    if (tempFile.existsSync()) {
      try {
        await tempFile.delete();
      } catch (_) {}
    }

    final socket = await SSHSocket.connect(params.host, params.port);
    client = SSHClient(
      socket,
      username: params.username,
      onPasswordRequest: () => params.password,
    );
    final sftp = await client.sftp();
    final stat = await sftp.stat(params.remotePath);
    final totalSize = stat.size ?? 0;

    final maxAllowed = params.maxAllowedBytes;
    if (maxAllowed != null && totalSize > maxAllowed) {
      final err = params.buildStorageExceededMessage(totalSize);
      params.sendPort.send({
        'type': 'storage_error',
        'reason': err.reason.name,
        'message': err.message,
      });
      return;
    }

    await tempFile.parent.create(recursive: true);

    ios = tempFile.openWrite();
    await sftp.download(
      params.remotePath,
      ios,
      onProgress: (bytesRead) {
        if (maxAllowed != null && bytesRead > maxAllowed) {
          final err = params.buildStorageExceededMessage(bytesRead);
          throw InsufficientStorageException(
            reason: err.reason,
            message: err.message,
          );
        }
        if (totalSize > 0) {
          final progress = (bytesRead / totalSize).clamp(0.0, 1.0);
          params.sendPort.send({'type': 'progress', 'value': progress});
        }
      },
    );
    await ios.close();
    ios = null;

    final downloadedSize = await tempFile.length();
    if (maxAllowed != null && downloadedSize > maxAllowed) {
      if (tempFile.existsSync()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
      final err = params.buildStorageExceededMessage(downloadedSize);
      params.sendPort.send({
        'type': 'storage_error',
        'reason': err.reason.name,
        'message': err.message,
      });
      return;
    }
    if (stat.size != null && stat.size! > 0 && downloadedSize != stat.size!) {
      if (tempFile.existsSync()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
      throw Exception(
        'Incomplete SFTP download: expected ${stat.size} bytes, got $downloadedSize bytes',
      );
    }

    if (downloadedSize == 0) {
      if (tempFile.existsSync()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
      throw Exception('Downloaded file is 0 bytes');
    }

    final targetFile = File(params.localPath);
    if (targetFile.existsSync()) {
      try {
        await targetFile.delete();
      } catch (_) {}
    }
    await tempFile.rename(params.localPath);

    params.sendPort.send({'type': 'success'});
  } on InsufficientStorageException catch (error) {
    try {
      await ios?.close();
    } catch (_) {}
    try {
      if (tempFile.existsSync()) {
        await tempFile.delete();
      }
    } catch (_) {}
    params.sendPort.send({
      'type': 'storage_error',
      'reason': error.reason.name,
      'message': error.message,
    });
  } catch (error) {
    try {
      await ios?.close();
    } catch (_) {}
    try {
      if (tempFile.existsSync()) {
        await tempFile.delete();
      }
    } catch (_) {}
    if (DownloadStorageGuard.isOutOfSpaceError(error)) {
      final storageErr = DownloadStorageGuard.diskFullException(error);
      params.sendPort.send({
        'type': 'storage_error',
        'reason': storageErr.reason.name,
        'message': storageErr.message,
      });
    } else {
      params.sendPort.send({'type': 'error', 'message': error.toString()});
    }
  } finally {
    client?.close();
  }
}
