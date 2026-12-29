// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:background_downloader/background_downloader.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

/// Coordinates download progress reporting across system notifications and iOS Live Activities.
@lazySingleton
class DownloadProgressService {
  /// Creates the progress coordination service.
  DownloadProgressService(this._settingsRepository, this._keepAliveService) {
    unawaited(syncNotifications());
    _subscription = _settingsRepository.watchSettings().listen((settings) {
      _cachedSettings = settings;
      _syncBackgroundDownloaderNotifications(settings);
    });
  }

  final SettingsRepository _settingsRepository;
  final DownloadKeepAliveService _keepAliveService;
  StreamSubscription<PlayerSettingsEntity>? _subscription;
  PlayerSettingsEntity? _cachedSettings;

  static const MethodChannel _activityChannel = MethodChannel(
    'com.emberaudio.ember/download_activity',
  );

  final Set<String> _activeLiveActivityIds = {};

  /// Returns current settings, falling back to defaults if not yet cached.
  PlayerSettingsEntity get currentSettings =>
      _cachedSettings ?? PlayerSettingsEntity.defaults;

  /// Loads current settings and syncs the background downloader notification configuration.
  Future<void> syncNotifications() async {
    final result = await _settingsRepository.getSettings();
    if (result is Success<PlayerSettingsEntity>) {
      _cachedSettings = result.value;
      _syncBackgroundDownloaderNotifications(result.value);
    }
  }

  /// Updates progress for a specific download task.
  Future<void> updateProgress({
    required String id,
    required String title,
    required double progress,
    String? status,
  }) async {
    final settings = currentSettings;

    // If download notifications are disabled, ensure any active Live Activity is ended and bail out.
    if (!settings.downloadNotificationsEnabled) {
      if (_activeLiveActivityIds.contains(id)) {
        await endProgress(id: id);
      }
      return;
    }

    final clampedProgress = progress.clamp(0.0, 1.0);
    final percent = (clampedProgress * 100).toInt();

    if (settings.downloadNotificationStyle ==
        DownloadNotificationStyle.liveActivities) {
      _activeLiveActivityIds.add(id);
      try {
        await _activityChannel.invokeMethod('update', {
          'id': id,
          'title': title,
          'progress': clampedProgress,
          'status': status ?? '$percent% · Downloading',
        });
      } on MissingPluginException {
        // Method channel not implemented on current platform; fall back to keep-alive notification.
        await _keepAliveService.updateNotification(
          title: 'Downloading $title',
          body: '$percent%',
        );
      } catch (e, st) {
        CrashlyticsService.recordNonFatal(
          e,
          st,
          reason: 'DownloadProgressService Live Activity update failed',
        );
      }
    } else {
      // Standard notification style.
      // If a Live Activity was active for this id previously, dismiss it.
      if (_activeLiveActivityIds.contains(id)) {
        await _stopLiveActivity(id);
      }
      await _keepAliveService.updateNotification(
        title: 'Downloading $title',
        body: '$percent%',
      );
    }
  }

  /// Ends progress reporting for a specific download task.
  Future<void> endProgress({required String id}) async {
    if (_activeLiveActivityIds.contains(id)) {
      await _stopLiveActivity(id);
    }
  }

  /// Cancels all active progress indicators across notifications and Live Activities.
  Future<void> cancelAll() async {
    _activeLiveActivityIds.clear();
    try {
      await _activityChannel.invokeMethod('stop');
    } catch (_) {}
  }

  Future<void> _stopLiveActivity(String id) async {
    _activeLiveActivityIds.remove(id);
    try {
      await _activityChannel.invokeMethod('stop', {'id': id});
    } catch (_) {}
  }

  void _syncBackgroundDownloaderNotifications(PlayerSettingsEntity settings) {
    try {
      final notificationsEnabled = settings.downloadNotificationsEnabled;
      final isLiveActivities =
          settings.downloadNotificationStyle ==
          DownloadNotificationStyle.liveActivities;

      // Omit groupNotificationId so background_downloader renders per-task
      // notifications; grouped notifications ignore intra-task byte progress
      // and stay at 0% (numFinished/numTotal) until a task completes.
      FileDownloader().configureNotification(
        running: (notificationsEnabled && !isLiveActivities)
            ? const TaskNotification(
                'Downloading',
                '{displayName} • {progress}',
              )
            : null,
        complete: null,
        error: notificationsEnabled
            ? const TaskNotification('Download failed', '{displayName}')
            : null,
        progressBar: notificationsEnabled && !isLiveActivities,
      );
    } catch (_) {}
  }

  /// Disposes background subscriptions.
  @disposeMethod
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }
}
