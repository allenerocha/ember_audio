// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'package:dartssh2/dartssh2.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/services/download_storage_guard.dart';
import 'package:ember_audio/features/remote/data/services/plex_service.dart';
import 'package:ember_audio/features/remote/data/services/remote_cache_manager.dart';
import 'package:ember_audio/features/remote/data/services/subsonic_service.dart';

/// Resolves playable URIs (direct HTTP URLs or local cached files) for remote tracks.
class RemoteStreamResolver {
  /// Constructor.
  const RemoteStreamResolver({
    this.cacheManager = const RemoteCacheManager(),
    this.storageGuard,
  });

  /// Cache manager dependency.
  final RemoteCacheManager cacheManager;

  /// Optional storage guard enforcing free-space reserve and download cap for SFTP cache.
  final DownloadStorageGuard? storageGuard;

  /// Resolves playable URI for a given [track], [server], and [password]/token.
  ///
  /// For all remote server types (SFTP, Subsonic, Plex), this method checks
  /// if the file is already cached locally. If missing, it downloads the file
  /// into the local cache before returning the playable local file path.
  ///
  /// [quality] applies to Subsonic/Plex only (SFTP always transfers original).
  Future<String> resolvePlayableUri({
    required Track track,
    required RemoteServer server,
    required String password,
    AudioQuality quality = AudioQuality.lossless,
  }) async {
    final remotePath =
        track.remotePath ??
        track.path.replaceFirst(RegExp(r'^remote:\/\/[^\/]+\/'), '');

    final effectiveQuality =
        (server.serverType == .subsonic || server.serverType == .plex)
        ? quality
        : AudioQuality.lossless;

    // Check local cache first for all server types
    final cacheFile = await cacheManager.getCacheFile(
      server.id,
      remotePath,
      quality: effectiveQuality,
    );
    if (cacheFile.existsSync() && cacheFile.lengthSync() > 0) {
      CrashlyticsService.log(
        '[RemoteCred] RemoteStreamResolver cache HIT: trackId=${track.id}, '
        'serverId=${server.id}, serverType=${server.serverType.name}, '
        'quality=${effectiveQuality.name}',
      );
      return cacheFile.path;
    }

    CrashlyticsService.log(
      '[RemoteCred] RemoteStreamResolver cache MISS: trackId=${track.id}, '
      'serverId=${server.id}, serverType=${server.serverType.name}, '
      'hasUsername=${server.username.isNotEmpty}, '
      'credentialLen=${password.length}, quality=${effectiveQuality.name}, '
      'lifecycle=${CrashlyticsService.currentLifecycleState()}',
    );

    if (server.serverType == .subsonic || server.serverType == .plex) {
      if (password.isEmpty && server.username.isNotEmpty) {
        final error = StateError(
          'Credentials required for server "${server.name}"',
        );
        CrashlyticsService.log(
          '[RemoteCred] RemoteStreamResolver THROW missing credentials: '
          'trackId=${track.id}, serverId=${server.id}, '
          'serverType=${server.serverType.name}, '
          'lifecycle=${CrashlyticsService.currentLifecycleState()}',
        );
        CrashlyticsService.recordNonFatal(
          error,
          StackTrace.current,
          reason:
              'RemoteStreamResolver missing credentials for server ${server.id} '
              '(track=${track.id})',
          information: [
            'trackId=${track.id}',
            'serverId=${server.id}',
            'serverType=${server.serverType.name}',
            'hasUsername=${server.username.isNotEmpty}',
            'lifecycle=${CrashlyticsService.currentLifecycleState()}',
          ],
        );
        throw error;
      }
      if (server.serverType == .subsonic) {
        return const SubsonicService().buildStreamUrl(
          server,
          password,
          remotePath,
          quality: effectiveQuality,
        );
      } else {
        return const PlexService().buildStreamUrl(
          server,
          password,
          remotePath,
          quality: effectiveQuality,
        );
      }
    }

    // SFTP / SSH playback: download on-demand into cache
    final cacheJobId = 'sftp_cache_${server.id}_${track.id}';
    await storageGuard?.ensureCanDownload(
      targetPath: cacheFile.path,
      jobId: cacheJobId,
    );

    SSHClient? client;
    IOSink? sink;
    final tempFile = File('${cacheFile.path}.tmp');
    try {
      final socket = await SSHSocket.connect(
        server.host,
        server.port,
        timeout: const Duration(seconds: 15),
      );
      client = SSHClient(
        socket,
        username: server.username,
        onPasswordRequest: () => password,
      );
      final sftp = await client.sftp();
      final stat = await sftp.stat(remotePath);
      final expectedBytes = stat.size ?? 0;

      final storageStatus = await storageGuard?.ensureCanDownload(
        expectedBytes: expectedBytes,
        targetPath: cacheFile.path,
        jobId: cacheJobId,
      );

      final remoteFile = await sftp.open(remotePath);
      await tempFile.parent.create(recursive: true);
      sink = tempFile.openWrite();

      var received = 0;
      var bytesSinceCheck = 0;
      const checkIntervalBytes = 1024 * 1024;
      await for (final chunk in remoteFile.read()) {
        received += chunk.length;
        bytesSinceCheck += chunk.length;
        if (storageGuard != null) {
          final maxAllowed = storageStatus?.maxAllowedDownloadBytes;
          if ((maxAllowed != null && received > maxAllowed) ||
              (expectedBytes <= 0 && bytesSinceCheck >= checkIntervalBytes)) {
            bytesSinceCheck = 0;
            await sink.flush();
            await storageGuard!.ensureCanDownload(
              expectedBytes: expectedBytes > received
                  ? expectedBytes - received
                  : 0,
              targetPath: cacheFile.path,
              jobId: cacheJobId,
            );
          }
        }
        sink.add(chunk);
      }
      await sink.flush();
      await sink.close();
      sink = null;
      client.close();
      client = null;

      if (await tempFile.exists()) {
        await tempFile.rename(cacheFile.path);
      }

      return cacheFile.path;
    } on Object catch (error) {
      try {
        await sink?.close();
      } catch (_) {}
      try {
        if (tempFile.existsSync()) {
          await tempFile.delete();
        }
      } catch (_) {}
      if (error is InsufficientStorageException) {
        rethrow;
      }
      if (DownloadStorageGuard.isOutOfSpaceError(error)) {
        throw DownloadStorageGuard.diskFullException(error);
      }
      rethrow;
    } finally {
      client?.close();
      storageGuard?.releaseReservation(cacheJobId);
    }
  }
}
