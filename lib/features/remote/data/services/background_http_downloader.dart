// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/services/download_storage_guard.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;

/// Native-backed HTTP file downloads that survive backgrounding / screen-off.
///
/// Uses URLSession (iOS) and WorkManager / foreground data-sync (Android).
@lazySingleton
class BackgroundHttpDownloader {
  /// Creates the downloader.
  BackgroundHttpDownloader();

  bool _configured = false;
  final Map<String, String> _jobTaskIds = {};

  /// One-time configuration for foreground Android runs and notifications.
  Future<void> ensureInitialized() async {
    if (_configured) {
      return;
    }
    _configured = true;

    // Track tasks natively. Notification configuration is managed dynamically
    // by [DownloadProgressService] according to user settings.
    await FileDownloader().trackTasks();
  }

  /// Downloads [url] into [targetFilePath], reporting [onProgress] (0–1).
  ///
  /// When [rejectSubsonicErrorBody] is true, Subsonic JSON/XML error payloads
  /// are treated as failures.
  Future<bool> downloadToFile({
    required String jobId,
    required String url,
    required String targetFilePath,
    required String displayName,
    Map<String, String> headers = const {},
    void Function(double progress)? onProgress,
    bool rejectSubsonicErrorBody = false,
    bool requiresWiFi = false,
    DownloadStorageGuard? storageGuard,
  }) async {
    await ensureInitialized();

    final resolvedTarget = AppPathResolver.resolve(targetFilePath);
    if (storageGuard != null) {
      await storageGuard.ensureCanDownload(
        targetPath: resolvedTarget,
        jobId: jobId,
      );
    }

    final safeName = p
        .basename(resolvedTarget)
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final taskId = '${jobId}_${DateTime.now().millisecondsSinceEpoch}';
    final task = DownloadTask(
      taskId: taskId,
      url: url,
      headers: headers,
      baseDirectory: BaseDirectory.temporary,
      directory: 'ember_dl',
      filename: '${taskId}_$safeName',
      displayName: displayName,
      updates: Updates.statusAndProgress,
      allowPause: true,
      retries: 2,
      requiresWiFi: requiresWiFi,
    );

    _jobTaskIds[jobId] = task.taskId;
    InsufficientStorageException? abortedForStorage;
    var lastStorageCheckAt = DateTime.now();
    var storageCheckInFlight = false;

    try {
      final result = await FileDownloader().download(
        task,
        onProgress: (progress) {
          if (progress >= 0 && progress <= 1) {
            onProgress?.call(progress);
          }
          if (storageGuard != null &&
              abortedForStorage == null &&
              !storageCheckInFlight &&
              DateTime.now().difference(lastStorageCheckAt) >=
                  const Duration(seconds: 2)) {
            lastStorageCheckAt = DateTime.now();
            storageCheckInFlight = true;
            unawaited(() async {
              try {
                await storageGuard.ensureCanDownload(
                  targetPath: resolvedTarget,
                  jobId: jobId,
                );
              } on InsufficientStorageException catch (e) {
                abortedForStorage = e;
                await FileDownloader().cancelTaskWithId(task.taskId);
              } catch (_) {
              } finally {
                storageCheckInFlight = false;
              }
            }());
          }
        },
      );

      final downloadedPath = await task.filePath();
      final downloaded = File(downloadedPath);

      if (abortedForStorage != null) {
        if (downloaded.existsSync()) {
          try {
            await downloaded.delete();
          } catch (_) {}
        }
        throw abortedForStorage!;
      }

      if (result.status != TaskStatus.complete) {
        if (downloaded.existsSync()) {
          try {
            await downloaded.delete();
          } catch (_) {}
        }
        final taskException = result.exception;
        if (taskException != null &&
            DownloadStorageGuard.isOutOfSpaceError(taskException)) {
          throw DownloadStorageGuard.diskFullException(taskException);
        }
        return false;
      }

      if (!downloaded.existsSync() || downloaded.lengthSync() == 0) {
        if (downloaded.existsSync()) {
          try {
            await downloaded.delete();
          } catch (_) {}
        }
        return false;
      }

      if (rejectSubsonicErrorBody) {
        final preview = await _readPreview(downloaded);
        if (_looksLikeSubsonicError(preview)) {
          try {
            await downloaded.delete();
          } catch (_) {}
          return false;
        }
      }

      // Final check before committing the completed temp file to the library/podcast directory.
      if (storageGuard != null) {
        try {
          await storageGuard.ensureCanDownload(
            targetPath: resolvedTarget,
            jobId: jobId,
          );
        } on InsufficientStorageException {
          try {
            await downloaded.delete();
          } catch (_) {}
          rethrow;
        }
      }

      final target = File(resolvedTarget);
      await target.parent.create(recursive: true);
      if (target.existsSync()) {
        await target.delete();
      }
      try {
        await downloaded.rename(resolvedTarget);
      } on Object {
        try {
          await storageGuard?.ensureCanDownload(
            expectedBytes: downloaded.lengthSync(),
            targetPath: resolvedTarget,
            jobId: jobId,
          );
          await downloaded.copy(resolvedTarget);
          await downloaded.delete();
        } on Object catch (copyError) {
          if (downloaded.existsSync()) {
            try {
              await downloaded.delete();
            } catch (_) {}
          }
          if (target.existsSync()) {
            try {
              await target.delete();
            } catch (_) {}
          }
          if (copyError is InsufficientStorageException) {
            rethrow;
          }
          if (DownloadStorageGuard.isOutOfSpaceError(copyError)) {
            throw DownloadStorageGuard.diskFullException(copyError);
          }
          rethrow;
        }
      }

      onProgress?.call(1.0);
      return target.existsSync() && target.lengthSync() > 0;
    } on InsufficientStorageException {
      rethrow;
    } on Object catch (error, stack) {
      if (DownloadStorageGuard.isOutOfSpaceError(error)) {
        throw DownloadStorageGuard.diskFullException(error);
      }
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'BackgroundHttpDownloader failed ($jobId)',
      );
      return false;
    } finally {
      _jobTaskIds.remove(jobId);
      storageGuard?.releaseReservation(jobId);
    }
  }

  /// Cancels an in-flight native download for [jobId], if any.
  Future<void> cancel(String jobId) async {
    final taskId = _jobTaskIds.remove(jobId) ?? jobId;
    try {
      await FileDownloader().cancelTaskWithId(taskId);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'BackgroundHttpDownloader cancel failed ($jobId)',
      );
    }
  }

  Future<String> _readPreview(File file) async {
    final raf = await file.open();
    try {
      final length = file.lengthSync().clamp(0, 96);
      final bytes = await raf.read(length);
      return utf8.decode(bytes, allowMalformed: true);
    } finally {
      await raf.close();
    }
  }

  bool _looksLikeSubsonicError(String preview) {
    final trimmed = preview.trimLeft();
    return preview.contains('subsonic-response') ||
        preview.contains('<subsonic-response') ||
        (trimmed.startsWith('{') && preview.contains('"error"'));
  }
}
