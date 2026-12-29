// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/database/app_database.dart' as db;
import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Reason a download was prevented or aborted by [DownloadStorageGuard].
enum StorageBlockReason {
  /// Available device disk space would fall below the safety buffer.
  lowDeviceSpace,

  /// Downloaded media would exceed the user-configured app download limit.
  downloadLimitReached,

  /// The operating system reported out-of-space (`ENOSPC` / disk full) during write.
  diskFull,
}

/// Exception thrown when a download cannot proceed because storage is insufficient.
class InsufficientStorageException implements Exception {
  /// Creates an insufficient storage exception.
  const InsufficientStorageException({
    required this.reason,
    required this.message,
    this.availableBytes,
    this.usedDownloadBytes,
    this.limitBytes,
  });

  /// Why storage was deemed insufficient.
  final StorageBlockReason reason;

  /// Clear, actionable message suitable for display in download queues or SnackBars.
  final String message;

  /// Available free device space in bytes at check time, if known.
  final int? availableBytes;

  /// Current bytes used by downloaded audio media, if known.
  final int? usedDownloadBytes;

  /// Configured download storage limit in bytes, if any.
  final int? limitBytes;

  @override
  String toString() => message;
}

/// Snapshot of storage headroom and usage used for enforcement and Settings UI.
class StorageStatus {
  /// Creates a storage status snapshot.
  const StorageStatus({
    required this.usedDownloadBytes,
    required this.availableDeviceBytes,
    required this.minFreeReserveBytes,
    required this.downloadLimitBytes,
    required this.reservedInFlightBytes,
  });

  /// Total bytes currently occupied on disk by downloaded audio media.
  final int usedDownloadBytes;

  /// Available free space on the device volume, or `null` if unavailable.
  final int? availableDeviceBytes;

  /// Safety floor reserved for the OS and user's device.
  final int minFreeReserveBytes;

  /// User-configured app download cap, or `null` when unlimited.
  final int? downloadLimitBytes;

  /// Bytes currently reserved by other concurrent in-flight downloads.
  final int reservedInFlightBytes;

  /// Maximum additional bytes a new download may write without violating either
  /// the device safety buffer or the user's download cap.
  ///
  /// Returns `null` only when both [availableDeviceBytes] and [downloadLimitBytes]
  /// are unknown/unbounded.
  int? get maxAllowedDownloadBytes {
    int? deviceHeadroom;
    if (availableDeviceBytes != null) {
      deviceHeadroom = math.max(
        0,
        availableDeviceBytes! - reservedInFlightBytes - minFreeReserveBytes,
      );
    }
    int? limitHeadroom;
    if (downloadLimitBytes != null) {
      limitHeadroom = math.max(
        0,
        downloadLimitBytes! - (usedDownloadBytes + reservedInFlightBytes),
      );
    }
    if (deviceHeadroom != null && limitHeadroom != null) {
      return math.min(deviceHeadroom, limitHeadroom);
    }
    return deviceHeadroom ?? limitHeadroom;
  }
}

/// Guards all audio download paths against filling up device storage or
/// exceeding the user's configured download storage limit.
///
/// Enforces two complementary protections:
/// 1. **Device free-space safety buffer**: keeps at least [minFreeStorageBytes]
///    (default 500 MB) free on the device volume at all times.
/// 2. **App download storage limit**: honors [DownloadStorageLimit] configured
///    in `Settings > Downloads`.
///
/// Also tracks concurrent in-flight byte reservations so parallel downloads
/// cannot race past either limit.
class DownloadStorageGuard {
  /// Creates a download storage guard.
  DownloadStorageGuard(
    this._database, {
    Future<int?> Function(String path)? availableBytesProvider,
    Future<Directory> Function()? documentsDirProvider,
    Future<Directory> Function()? cacheDirProvider,
    Future<Directory> Function()? tempDirProvider,
    int? minFreeStorageBytes,
  }) : _availableBytesProvider = availableBytesProvider,
       _documentsDirProvider = documentsDirProvider,
       _cacheDirProvider = cacheDirProvider,
       _tempDirProvider = tempDirProvider,
       minFreeStorageBytes =
           minFreeStorageBytes ?? AppConstants.minFreeStorageBytes;

  static const MethodChannel _channel = MethodChannel(
    AppConstants.storageMethodChannel,
  );

  final db.AppDatabase _database;
  final Future<int?> Function(String path)? _availableBytesProvider;
  final Future<Directory> Function()? _documentsDirProvider;
  final Future<Directory> Function()? _cacheDirProvider;
  final Future<Directory> Function()? _tempDirProvider;

  /// Minimum device free space preserved before permitting downloads.
  final int minFreeStorageBytes;

  /// Active in-flight byte reservations keyed by download job ID.
  final Map<String, int> _reservedBytesByJob = {};

  /// Returns whether [error] represents an out-of-space / storage-limit error.
  ///
  /// Detects [InsufficientStorageException], OS `ENOSPC` / `EDQUOT` /
  /// `ERROR_DISK_FULL` `FileSystemException`s, and disk-full messages returned
  /// by native downloaders or isolates.
  static bool isOutOfSpaceError(Object error) {
    if (error is InsufficientStorageException) {
      return true;
    }
    if (error is FileSystemException) {
      final code = error.osError?.errorCode;
      // POSIX ENOSPC (28), Linux EDQUOT (122), macOS/iOS EDQUOT (69), Windows ERROR_DISK_FULL (112).
      if (code == 28 || code == 69 || code == 112 || code == 122) {
        return true;
      }
    }
    final lower = error.toString().toLowerCase();
    return lower.contains('no space left on device') ||
        lower.contains('not enough space') ||
        lower.contains('not enough device storage') ||
        lower.contains('download storage limit reached') ||
        lower.contains('disk full') ||
        lower.contains('enospc') ||
        lower.contains('insufficient storage');
  }

  /// Formats [bytes] into a concise human-readable string (e.g. `500 MB`, `1.5 GB`).
  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    const kb = 1024;
    const mb = 1024 * kb;
    const gb = 1024 * mb;
    if (bytes >= gb) {
      final value = bytes / gb;
      return value >= 10 || value == value.roundToDouble()
          ? '${value.round()} GB'
          : '${value.toStringAsFixed(1)} GB';
    }
    if (bytes >= mb) {
      final value = bytes / mb;
      return value >= 10 || value == value.roundToDouble()
          ? '${value.round()} MB'
          : '${value.toStringAsFixed(1)} MB';
    }
    if (bytes >= kb) {
      return '${(bytes / kb).round()} KB';
    }
    return '$bytes B';
  }

  /// Queries available free space in bytes on the filesystem containing [path].
  ///
  /// Returns `null` if the platform channel is unavailable (e.g., in headless
  /// tests or unsupported environments).
  Future<int?> getAvailableDeviceBytes({String? path}) async {
    try {
      final targetPath = path ?? (await _getDocumentsDir()).path;
      final customProvider = _availableBytesProvider;
      if (customProvider != null) {
        return await customProvider(targetPath);
      }
      final result = await _channel.invokeMethod<dynamic>(
        'getAvailableSpaceBytes',
        {'path': targetPath},
      );
      if (result is int) {
        return result >= 0 ? result : null;
      }
      if (result is num) {
        final value = result.toInt();
        return value >= 0 ? value : null;
      }
      return null;
    } on MissingPluginException {
      return null;
    } on PlatformException catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'getAvailableDeviceBytes failed',
      );
      return null;
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'getAvailableDeviceBytes unexpected failure',
      );
      return null;
    }
  }

  /// Computes total bytes currently used on disk by downloaded audio media.
  ///
  /// Includes downloaded remote tracks (distinguished from user-imported local
  /// files by `remotePath` or `download_jobs` records), downloaded podcast
  /// episodes (`<docs>/podcasts`), remote stream cache (`<cache>/remote_cache`),
  /// and in-flight temporary files (`<tmp>/ember_dl`).
  Future<int> getDownloadedMediaBytes() async {
    final countedPaths = <String>{};
    var totalBytes = 0;

    void countFilePath(String rawPath) {
      if (rawPath.isEmpty ||
          rawPath.startsWith('remote://') ||
          rawPath.startsWith('http://') ||
          rawPath.startsWith('https://')) {
        return;
      }
      final normalized = p.normalize(rawPath);
      if (!countedPaths.add(normalized)) return;
      final file = File(normalized);
      if (file.existsSync()) {
        try {
          totalBytes += file.lengthSync();
        } catch (_) {}
      }
    }

    void countDirectory(Directory dir) {
      if (!dir.existsSync()) return;
      try {
        for (final entity in dir.listSync(
          recursive: true,
          followLinks: false,
        )) {
          if (entity is File) {
            final normalized = p.normalize(entity.path);
            if (!countedPaths.add(normalized)) continue;
            try {
              totalBytes += entity.lengthSync();
            } catch (_) {}
          }
        }
      } catch (_) {}
    }

    final docs = await _getDocumentsDir();
    final docsPath = docs.path;

    // 1. Downloaded remote tracks in library (excludes user-imported local files).
    try {
      final remoteTracks = await (_database.select(
        _database.tracks,
      )..where((t) => t.remotePath.isNotNull() & t.deleteAtMs.isNull())).get();
      for (final track in remoteTracks) {
        if (track.remotePath == null || track.remotePath!.isEmpty) continue;
        final resolved = AppPathResolver.resolve(
          track.path,
          docsPath: docsPath,
        );
        countFilePath(resolved);
        countFilePath('$resolved.tmp');
      }
    } catch (_) {}

    // 2. Active / completed download jobs (including `.tmp` siblings).
    try {
      final jobs = await _database.select(_database.downloadJobs).get();
      for (final job in jobs) {
        final resolved = AppPathResolver.resolve(
          job.localPath,
          docsPath: docsPath,
        );
        countFilePath(resolved);
        countFilePath('$resolved.tmp');
      }
    } catch (_) {}

    // 3. Downloaded podcast episodes.
    countDirectory(Directory(p.join(docsPath, 'podcasts')));

    // 4. Streamed remote audio cache (e.g., SFTP cache).
    try {
      final cache = await _getCacheDir();
      countDirectory(Directory(p.join(cache.path, 'remote_cache')));
    } catch (_) {}

    // 5. In-flight background_downloader temporary files.
    try {
      final temp = await _getTempDir();
      countDirectory(Directory(p.join(temp.path, 'ember_dl')));
    } catch (_) {}

    return totalBytes;
  }

  /// Reads the user's configured [DownloadStorageLimit] from settings.
  Future<DownloadStorageLimit> getConfiguredLimit() async {
    try {
      final row = await (_database.select(
        _database.playerSettings,
      )..where((s) => s.id.equals('default'))).getSingleOrNull();
      return row?.downloadStorageLimit ?? DownloadStorageLimit.unlimited;
    } catch (_) {
      return DownloadStorageLimit.unlimited;
    }
  }

  /// Returns a snapshot of current download storage usage and headroom.
  ///
  /// When [excludeJobId] is provided, that job's existing reservation is not
  /// double-counted in [StorageStatus.reservedInFlightBytes].
  Future<StorageStatus> getStorageStatus({
    String? targetPath,
    String? excludeJobId,
  }) async {
    final limit = await getConfiguredLimit();
    final availableBytes = await getAvailableDeviceBytes(path: targetPath);
    final usedBytes = await getDownloadedMediaBytes();

    var otherReserved = 0;
    for (final entry in _reservedBytesByJob.entries) {
      if (entry.key != excludeJobId) {
        otherReserved += entry.value;
      }
    }

    return StorageStatus(
      usedDownloadBytes: usedBytes,
      availableDeviceBytes: availableBytes,
      minFreeReserveBytes: minFreeStorageBytes,
      downloadLimitBytes: limit.maxBytes,
      reservedInFlightBytes: otherReserved,
    );
  }

  /// Reserves [bytes] for an in-flight download [jobId] so concurrent downloads
  /// account for each other's space requirements.
  void reserveBytes(String jobId, int bytes) {
    if (bytes <= 0) return;
    _reservedBytesByJob[jobId] = bytes;
  }

  /// Releases any space reservation held for [jobId].
  void releaseReservation(String jobId) {
    _reservedBytesByJob.remove(jobId);
  }

  /// Verifies that writing [expectedBytes] will not violate either the device
  /// free-space safety buffer or the user's configured download storage limit.
  ///
  /// Throws [InsufficientStorageException] when storage is insufficient.
  /// Returns the [StorageStatus] snapshot when the download is permitted (and
  /// records a byte reservation when [jobId] and positive [expectedBytes] are
  /// provided).
  Future<StorageStatus> ensureCanDownload({
    int expectedBytes = 0,
    String? targetPath,
    String? jobId,
  }) async {
    final safeExpected = expectedBytes > 0 ? expectedBytes : 0;
    final status = await getStorageStatus(
      targetPath: targetPath,
      excludeJobId: jobId,
    );

    // 1. Enforce device free-space safety buffer.
    final available = status.availableDeviceBytes;
    if (available != null) {
      final projectedRemaining =
          available - status.reservedInFlightBytes - safeExpected;
      if (projectedRemaining < status.minFreeReserveBytes) {
        throw InsufficientStorageException(
          reason: StorageBlockReason.lowDeviceSpace,
          message:
              'Not enough device storage available (keeping at least '
              '${formatBytes(status.minFreeReserveBytes)} free). '
              'Free up space to continue downloading.',
          availableBytes: available,
          usedDownloadBytes: status.usedDownloadBytes,
          limitBytes: status.downloadLimitBytes,
        );
      }
    }

    // 2. Enforce app download storage cap (when configured).
    final limitBytes = status.downloadLimitBytes;
    if (limitBytes != null) {
      final projectedUsed =
          status.usedDownloadBytes +
          status.reservedInFlightBytes +
          safeExpected;
      if (projectedUsed > limitBytes ||
          (safeExpected == 0 && projectedUsed >= limitBytes)) {
        throw InsufficientStorageException(
          reason: StorageBlockReason.downloadLimitReached,
          message:
              'Download storage limit reached (${formatBytes(limitBytes)}). '
              'Increase the limit in Settings > Downloads or free up downloaded tracks.',
          availableBytes: available,
          usedDownloadBytes: status.usedDownloadBytes,
          limitBytes: limitBytes,
        );
      }
    }

    if (jobId != null && safeExpected > 0) {
      reserveBytes(jobId, safeExpected);
    }

    return status;
  }

  /// Converts an OS disk-full error into a clear [InsufficientStorageException].
  static InsufficientStorageException diskFullException([Object? cause]) {
    if (cause is InsufficientStorageException) {
      return cause;
    }
    return const InsufficientStorageException(
      reason: StorageBlockReason.diskFull,
      message:
          'Device storage is full. Free up space on your device to continue downloading.',
    );
  }

  Future<Directory> _getDocumentsDir() async {
    final provider = _documentsDirProvider;
    if (provider != null) return provider();
    return getApplicationDocumentsDirectory();
  }

  Future<Directory> _getCacheDir() async {
    final provider = _cacheDirProvider;
    if (provider != null) return provider();
    return getApplicationCacheDirectory();
  }

  Future<Directory> _getTempDir() async {
    final provider = _tempDirProvider;
    if (provider != null) return provider();
    return getTemporaryDirectory();
  }
}
