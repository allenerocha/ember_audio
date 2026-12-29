// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Manages local cached files for streamed remote tracks with eviction support.
@LazySingleton()
class RemoteCacheManager {
  /// Singleton / const constructor.
  const RemoteCacheManager();

  /// Gets the remote cache directory (`<cacheDir>/remote_cache`).
  Future<Directory> getCacheDir() async {
    final baseCache = await getApplicationCacheDirectory();
    final cacheDir = Directory(p.join(baseCache.path, 'remote_cache'));
    if (!cacheDir.existsSync()) {
      await cacheDir.create(recursive: true);
    }
    return cacheDir;
  }

  /// Generates a local cache File path for a given remote track at [quality].
  ///
  /// Lossy qualities append a bitrate suffix and use a `.mp3` extension so
  /// different quality variants do not collide.
  Future<File> getCacheFile(
    String serverId,
    String remotePath, {
    AudioQuality quality = AudioQuality.lossless,
  }) async {
    final dir = await getCacheDir();
    final sanitize = remotePath.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final base = p.withoutExtension(sanitize);
    final ext = quality.isLossy ? '.mp3' : p.extension(sanitize);
    final fileName = '${serverId}_$base${quality.cacheSuffix}$ext';
    return File(p.join(dir.path, fileName));
  }

  static final Map<String, bool> _trackCacheStatusMap = {};

  /// Invalidates the cache status lookup map for a given track or all tracks.
  static void invalidateCacheStatus([String? path]) {
    if (path != null) {
      _trackCacheStatusMap.remove(path);
    } else {
      _trackCacheStatusMap.clear();
    }
  }

  /// Checks if a track's audio file is locally available (cached or local).
  ///
  /// For remote tracks, returns true if any quality variant is cached.
  Future<bool> isTrackCachedByPath({
    required TrackSource source,
    required String path,
    String? remotePath,
  }) async {
    if (source == .local && !path.startsWith('remote://')) {
      return path.isNotEmpty && File(path).existsSync();
    }
    final cached = _trackCacheStatusMap[path];
    if (cached != null) return cached;

    final pathUri = Uri.parse(path);
    String serverId = '';
    if (pathUri.scheme == 'remote' && pathUri.host.isNotEmpty) {
      serverId = pathUri.host;
    }
    final rPath =
        remotePath ?? path.replaceFirst(RegExp(r'^remote:\/\/[^\/]+\/'), '');
    for (final quality in AudioQuality.values) {
      final cacheFile = await getCacheFile(serverId, rPath, quality: quality);
      if (cacheFile.existsSync() && cacheFile.lengthSync() > 0) {
        if (_trackCacheStatusMap.length > 2000) {
          _trackCacheStatusMap.clear();
        }
        _trackCacheStatusMap[path] = true;
        return true;
      }
    }
    if (_trackCacheStatusMap.length > 2000) {
      _trackCacheStatusMap.clear();
    }
    _trackCacheStatusMap[path] = false;
    return false;
  }

  /// Checks if a track or track overview is locally available.
  Future<bool> isTrackCached(dynamic track) {
    final TrackSource source = track.source as TrackSource;
    final String path = track.path as String;
    final String? remotePath = track.remotePath as String?;
    return isTrackCachedByPath(
      source: source,
      path: path,
      remotePath: remotePath,
    );
  }

  /// Evicts cached files older than [maxAge]. Defaults to 7 days.
  Future<int> cleanCache({Duration maxAge = const Duration(days: 7)}) async {
    int deletedCount = 0;
    try {
      final dir = await getCacheDir();
      if (!dir.existsSync()) return 0;

      final now = DateTime.now();
      final entities = dir.listSync();

      for (final entity in entities) {
        if (entity is File) {
          final stat = entity.statSync();
          final age = now.difference(stat.modified);
          if (age > maxAge) {
            try {
              entity.deleteSync();
              deletedCount++;
            } catch (error, stack) {
              CrashlyticsService.recordNonFatal(
                error,
                stack,
                reason: 'Remote cache file deletion failed',
              );
            }
          }
        }
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'cleanCache failed',
      );
    }
    _trackCacheStatusMap.clear();
    return deletedCount;
  }
}
