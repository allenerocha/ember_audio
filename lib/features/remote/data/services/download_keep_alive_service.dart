// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';

import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:injectable/injectable.dart';

/// Keeps the process alive while remote downloads are active.
///
/// On Android this starts a `dataSync` foreground service with a wake lock so
/// HTTP/SFTP transfers continue when the app is backgrounded or the screen is
/// off. On iOS this asserts a background task via [UIApplication.shared.beginBackgroundTask]
/// so queue processing and file operations continue without suspension between tracks.
@lazySingleton
class DownloadKeepAliveService {
  /// Creates the keep-alive controller.
  DownloadKeepAliveService();

  int _holders = 0;
  bool _initialized = false;
  Future<void>? _startInFlight;
  Timer? _releaseTimer;

  static const MethodChannel _keepAliveChannel = MethodChannel(
    'com.emberaudio.ember/keep_alive',
  );

  /// Initializes notification channels / task options. Safe to call repeatedly.
  Future<void> ensureInitialized() async {
    if (_initialized) {
      return;
    }
    _initialized = true;

    FlutterForegroundTask.initCommunicationPort();

    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'ember_downloads',
        channelName: 'Downloads',
        channelDescription:
            'Shown while Ember is downloading music in the background.',
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        autoRunOnBoot: false,
        autoRunOnMyPackageReplaced: false,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );

    if (Platform.isAndroid || Platform.isIOS) {
      try {
        final permission =
            await FlutterForegroundTask.checkNotificationPermission();
        if (permission != NotificationPermission.granted) {
          await FlutterForegroundTask.requestNotificationPermission();
        }
      } catch (error, stack) {
        // Notification permission checks fail when started in background services
        // (such as MediaBrowserService / Android Auto) where no Activity is attached.
        if (error is! PlatformException ||
            error.code != 'ActivityNotAttachedException') {
          CrashlyticsService.recordNonFatal(
            error,
            stack,
            reason:
                'DownloadKeepAliveService notification permission check failed',
          );
        }
      }
    }
  }

  /// Increments the active-download refcount and starts the service if needed.
  Future<void> acquire({required String title, required String body}) async {
    if (!_supportsKeepAlive) {
      return;
    }
    _releaseTimer?.cancel();
    _releaseTimer = null;
    _holders++;
    if (_holders != 1) {
      await _updateNotification(title: title, body: body);
      return;
    }
    await _start(title: title, body: body);
  }

  /// Decrements the refcount and stops the service when nothing remains.
  Future<void> release() async {
    if (!_supportsKeepAlive) {
      return;
    }
    if (_holders <= 0) {
      _holders = 0;
      return;
    }
    _holders--;
    if (_holders > 0) {
      return;
    }
    // Grace period between sequential downloads so iOS/Android process is not
    // suspended while queue processing picks up the next track.
    _releaseTimer?.cancel();
    _releaseTimer = Timer(const Duration(seconds: 3), () async {
      if (_holders == 0) {
        await _stop();
      }
    });
  }

  /// Visible for testing to override platform checks.
  @visibleForTesting
  static bool? debugOverrideSupportsKeepAlive;

  /// Visible for testing to simulate iOS platform behavior.
  @visibleForTesting
  static bool? debugOverrideIsIOS;

  bool get _supportsKeepAlive =>
      debugOverrideSupportsKeepAlive ?? (Platform.isAndroid || Platform.isIOS);

  bool get _isIOS => debugOverrideIsIOS ?? Platform.isIOS;

  /// Updates the ongoing notification text while the service is running.
  Future<void> updateNotification({
    required String title,
    required String body,
  }) => _updateNotification(title: title, body: body);

  Future<void> _start({required String title, required String body}) async {
    await ensureInitialized();

    if (_isIOS) {
      try {
        await _keepAliveChannel.invokeMethod('beginBackgroundTask');
      } catch (_) {}
    }

    final existing = _startInFlight;
    if (existing != null) {
      await existing;
      return;
    }

    final future = _startService(title: title, body: body);
    _startInFlight = future;
    try {
      await future;
    } finally {
      _startInFlight = null;
    }
  }

  Future<void> _startService({
    required String title,
    required String body,
  }) async {
    try {
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.updateService(
          notificationTitle: title,
          notificationText: body,
        );
        return;
      }

      final result = await FlutterForegroundTask.startService(
        serviceId: 4201,
        notificationTitle: title,
        notificationText: body,
        callback: downloadKeepAliveCallback,
        serviceTypes: const [ForegroundServiceTypes.dataSync],
      );

      if (result is ServiceRequestFailure) {
        CrashlyticsService.recordNonFatal(
          Exception(result.error.toString()),
          StackTrace.current,
          reason: 'DownloadKeepAliveService start failed',
        );
      }
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'DownloadKeepAliveService start threw',
      );
    }
  }

  Future<void> _updateNotification({
    required String title,
    required String body,
  }) async {
    if (!await FlutterForegroundTask.isRunningService) {
      return;
    }
    try {
      await FlutterForegroundTask.updateService(
        notificationTitle: title,
        notificationText: body,
      );
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'DownloadKeepAliveService update failed',
      );
    }
  }

  Future<void> _stop() async {
    _releaseTimer?.cancel();
    _releaseTimer = null;
    if (_isIOS) {
      try {
        await _keepAliveChannel.invokeMethod('endBackgroundTask');
      } catch (_) {}
    }
    try {
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.stopService();
      }
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'DownloadKeepAliveService stop failed',
      );
    }
  }
}

/// Entry point for the download keep-alive foreground task isolate.
@pragma('vm:entry-point')
void downloadKeepAliveCallback() {
  FlutterForegroundTask.setTaskHandler(_DownloadKeepAliveTaskHandler());
}

class _DownloadKeepAliveTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}
}
