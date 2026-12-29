// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';

import 'package:ember_audio/core/database/app_database.dart' as db;
import 'package:ember_audio/core/navigation/app_router.dart';
import 'package:ember_audio/core/services/connectivity_service.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:ember_audio/features/remote/data/services/background_http_downloader.dart';
import 'package:ember_audio/features/rss_feeds/data/repositories/rss_feed_repository_impl.dart';
import 'package:ember_audio/features/rss_feeds/data/services/rss_parser_service.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_episode.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_feed.dart';
import 'package:ember_audio/features/rss_feeds/domain/repositories/rss_feed_repository.dart';
import 'package:ember_audio/features/rss_feeds/presentation/pages/rss_feed_detail_page.dart';
import 'package:ember_audio/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:workmanager/workmanager.dart';

/// Unique task name for Workmanager periodic background checks.
const String kRssBackgroundTaskName = 'dev.morninglight.ember_audio.rssCheck';

/// Tag for Workmanager RSS tasks.
const String kRssBackgroundTaskTag = 'ember_rss_check';

/// Helper service for presenting local notifications across platforms and background isolates.
class RssNotificationHelper {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  static bool _isInitialized = false;

  static const MethodChannel _notificationChannel = MethodChannel(
    'com.emberaudio.ember/notifications',
  );

  /// Initializes the local notifications plugin.
  static Future<void> ensureInitialized() async {
    if (_isInitialized) return;
    _isInitialized = true;

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/launcher_icon',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    try {
      await _notificationsPlugin.initialize(settings: initSettings);

      if (Platform.isAndroid) {
        final androidImpl = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        if (androidImpl != null) {
          const channel = AndroidNotificationChannel(
            'ember_rss_notifications',
            'RSS Feed Updates',
            description: 'Notifications for new podcast episodes.',
            importance: Importance.defaultImportance,
          );
          await androidImpl.createNotificationChannel(channel);
        }
      }
    } catch (_) {}
  }

  /// Downloads or locates the cover image for an episode / feed notification.
  static Future<String?> resolveNotificationImage(
    RssFeed feed,
    RssEpisode episode,
  ) async {
    final rawUrl =
        (episode.imageUrl != null && episode.imageUrl!.trim().isNotEmpty)
        ? episode.imageUrl!.trim()
        : ((feed.imageUrl != null && feed.imageUrl!.trim().isNotEmpty)
              ? feed.imageUrl!.trim()
              : null);

    if (rawUrl == null || rawUrl.isEmpty) {
      return null;
    }

    try {
      if (rawUrl.startsWith('http://') || rawUrl.startsWith('https://')) {
        final cacheDir = await getTemporaryDirectory();
        final notifDir = Directory(
          p.join(cacheDir.path, 'notification_images'),
        );
        if (!notifDir.existsSync()) {
          notifDir.createSync(recursive: true);
        }

        final uri = Uri.parse(rawUrl);
        var ext = p.extension(uri.path);
        if (ext.isEmpty ||
            ![
              '.png',
              '.jpg',
              '.jpeg',
              '.webp',
              '.gif',
            ].contains(ext.toLowerCase())) {
          ext = '.jpg';
        }

        final hashedName = '${rawUrl.hashCode.abs()}$ext';
        final targetFile = File(p.join(notifDir.path, hashedName));

        if (targetFile.existsSync() && targetFile.lengthSync() > 0) {
          return targetFile.path;
        }

        final client = http.Client();
        try {
          final response = await client
              .get(uri)
              .timeout(const Duration(seconds: 5));
          if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
            await targetFile.writeAsBytes(response.bodyBytes);
            return targetFile.path;
          }
        } finally {
          client.close();
        }
      } else if (File(rawUrl).existsSync()) {
        return rawUrl;
      }
    } catch (_) {
      // Fallback silently if image cannot be downloaded
    }

    return null;
  }

  /// Shows a local notification for a newly discovered RSS episode.
  static Future<void> showEpisodeNotification({
    required RssFeed feed,
    required RssEpisode episode,
  }) async {
    try {
      await ensureInitialized();

      final title = '🎤 New Episode: ${feed.title}';
      final body = episode.title;
      final imagePath = await resolveNotificationImage(feed, episode);

      // Check notification permissions if needed
      if (Platform.isAndroid || Platform.isIOS) {
        final permission =
            await FlutterForegroundTask.checkNotificationPermission();
        if (permission != NotificationPermission.granted) {
          final requested =
              await FlutterForegroundTask.requestNotificationPermission();
          if (requested != NotificationPermission.granted) {
            return;
          }
        }
      }

      // Configure platform-specific notification details
      AndroidNotificationDetails? androidDetails;
      if (imagePath != null && File(imagePath).existsSync()) {
        androidDetails = AndroidNotificationDetails(
          'ember_rss_notifications',
          'RSS Feed Updates',
          channelDescription: 'Notifications for new podcast episodes.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          styleInformation: BigPictureStyleInformation(
            FilePathAndroidBitmap(imagePath),
            contentTitle: title,
            summaryText: body,
          ),
        );
      } else {
        androidDetails = const AndroidNotificationDetails(
          'ember_rss_notifications',
          'RSS Feed Updates',
          channelDescription: 'Notifications for new podcast episodes.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        );
      }

      DarwinNotificationDetails? darwinDetails;
      if (imagePath != null && File(imagePath).existsSync()) {
        darwinDetails = DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          attachments: [DarwinNotificationAttachment(imagePath)],
        );
      } else {
        darwinDetails = const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );
      }

      final notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
        macOS: darwinDetails,
      );

      final notifId = (DateTime.now().millisecondsSinceEpoch % 100000);
      try {
        await _notificationsPlugin.show(
          id: notifId,
          title: title,
          body: body,
          notificationDetails: notificationDetails,
        );
        return;
      } catch (_) {}

      // Fallback via platform method channel
      try {
        await _notificationChannel.invokeMethod('showNotification', {
          'title': title,
          'body': body,
          'imagePath': imagePath,
        });
      } catch (_) {
        if (await FlutterForegroundTask.isRunningService) {
          await FlutterForegroundTask.updateService(
            notificationTitle: title,
            notificationText: body,
          );
        } else {
          await FlutterForegroundTask.startService(
            serviceId: 4202,
            notificationTitle: title,
            notificationText: body,
            callback: rssNotificationCallback,
          );
        }
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Failed to show RSS new episode notification',
      );
    }
  }
}

/// Standalone headless execution for periodic RSS feed updates.
Future<void> performHeadlessRssCheck({
  required RssFeedRepository rssRepository,
  required SettingsRepository settingsRepository,
}) async {
  final settingsRes = await settingsRepository.getSettings();
  final settings = settingsRes.fold(
    onFailure: (_) => null,
    onSuccess: (s) => s,
  );

  if (settings == null || !settings.rssAutoCheckEnabled) {
    return;
  }

  // If download over Wi-Fi only is enabled, ensure active connection is Wi-Fi or Ethernet
  if (settings.downloadOverWifiOnly) {
    final isWifi = await ConnectivityService().isWifiConnection();
    if (!isWifi) {
      return;
    }
  }

  // Fetch existing episode IDs directly without loading thousands of historical entities into heap
  final previousEpisodeIdsRes = await rssRepository.getAllEpisodeIds();
  final previousEpisodeIds = previousEpisodeIdsRes.fold(
    onFailure: (_) => <String>{},
    onSuccess: (ids) => ids,
  );

  // Perform RSS feeds refresh
  final updatedFeedsRes = await rssRepository.refreshAllFeeds();
  final updatedFeeds = updatedFeedsRes.fold(
    onFailure: (_) => <RssFeed>[],
    onSuccess: (f) => f,
  );

  for (final feed in updatedFeeds) {
    if (!feed.notificationsEnabled && !feed.autoDownloadEnabled) continue;

    // Only query recent episodes for feeds that have notifications or auto-download enabled
    final epRes = await rssRepository.getEpisodesForFeed(feed.id, limit: 20);
    final episodes = epRes.fold(
      onFailure: (_) => const <RssEpisode>[],
      onSuccess: (e) => e,
    );
    final newEpisodes = episodes
        .where((ep) => !previousEpisodeIds.contains(ep.id))
        .toList();

    for (final episode in newEpisodes) {
      // Send Notification
      if (settings.rssNotifyNewEpisodesEnabled && feed.notificationsEnabled) {
        await RssNotificationHelper.showEpisodeNotification(
          feed: feed,
          episode: episode,
        );
      }

      // Auto-download
      if (settings.rssAutoDownloadNewEpisodesEnabled &&
          feed.autoDownloadEnabled) {
        try {
          if (!episode.isDownloaded) {
            await rssRepository.downloadEpisodes([episode]);
          }
        } catch (_) {}
      }
    }
  }
}

/// Headless callback dispatcher entry point for Workmanager.
@pragma('vm:entry-point')
void rssBackgroundCallbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      final docs = await getApplicationDocumentsDirectory();
      AppPathResolver.setDocsPath(docs.path);

      final database = db.AppDatabase.openDirect();
      try {
        final settingsRepo = SettingsRepositoryImpl(database);
        final parser = RssParserService();
        final downloader = BackgroundHttpDownloader();
        final rssRepo = RssFeedRepositoryImpl(database, parser, downloader);

        await performHeadlessRssCheck(
          rssRepository: rssRepo,
          settingsRepository: settingsRepo,
        );
      } finally {
        await database.close();
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Workmanager background RSS check failed',
      );
    }
    return true;
  });
}

/// Background service managing periodic RSS feed updates, notifications, and auto-downloads.
@lazySingleton
class RssBackgroundService with WidgetsBindingObserver {
  /// Creates the RSS background service.
  RssBackgroundService(this._rssRepository, this._settingsRepository);

  final RssFeedRepository _rssRepository;
  final SettingsRepository _settingsRepository;

  StreamSubscription<dynamic>? _settingsSubscription;
  Timer? _checkTimer;
  Duration _currentInterval = const Duration(minutes: 15);
  bool _isChecking = false;
  bool _isForegrounded = true;
  bool _autoCheckEnabled = false;
  DateTime? _lastCheckedAt;

  /// Starts periodic background checking for subscribed RSS feeds.
  void init() {
    _checkTimer?.cancel();
    WidgetsBinding.instance.addObserver(this);

    unawaited(RssNotificationHelper.ensureInitialized());

    if (Platform.isAndroid || Platform.isIOS) {
      FlutterForegroundTask.init(
        androidNotificationOptions: AndroidNotificationOptions(
          channelId: 'ember_rss_notifications',
          channelName: 'RSS Feed Updates',
          channelDescription: 'Notifications for new podcast episodes.',
          onlyAlertOnce: true,
        ),
        iosNotificationOptions: const IOSNotificationOptions(
          showNotification: true,
          playSound: true,
        ),
        foregroundTaskOptions: ForegroundTaskOptions(
          eventAction: ForegroundTaskEventAction.nothing(),
          autoRunOnBoot: false,
          autoRunOnMyPackageReplaced: false,
          allowWakeLock: false,
          allowWifiLock: false,
        ),
      );
    }

    _settingsSubscription?.cancel();
    _settingsSubscription = _settingsRepository.watchSettings().listen((
      settings,
    ) {
      unawaited(
        _applySettings(
          settings.rssAutoCheckEnabled,
          settings.rssCheckInterval.duration,
          settings.downloadOverWifiOnly,
        ),
      );
    });

    // Also run an initial check shortly after launch
    Future.delayed(const Duration(seconds: 10), () {
      unawaited(checkNewEpisodes());
    });
  }

  Future<void> _applySettings(
    bool autoCheckEnabled,
    Duration interval,
    bool downloadOverWifiOnly,
  ) async {
    _autoCheckEnabled = autoCheckEnabled;

    if (!autoCheckEnabled) {
      _checkTimer?.cancel();
      _checkTimer = null;
      try {
        await Workmanager().cancelByUniqueName(kRssBackgroundTaskName);
      } catch (_) {}
      return;
    }

    _currentInterval = interval;

    // Only run the in-app timer while the app is in the foreground.
    // Workmanager handles checks when the app is backgrounded, so running
    // both simultaneously would produce duplicate notifications.
    if (_isForegrounded) {
      _startForegroundTimer();
    }

    // Register or update the Workmanager periodic background task
    try {
      await Workmanager().registerPeriodicTask(
        kRssBackgroundTaskName,
        kRssBackgroundTaskName,
        frequency: interval,
        initialDelay: interval,
        constraints: Constraints(
          networkType: downloadOverWifiOnly
              ? NetworkType.unmetered
              : NetworkType.connected,
        ),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
        tag: kRssBackgroundTaskTag,
      );
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Failed to schedule Workmanager RSS background task',
      );
    }
  }

  /// Starts or restarts the foreground-only periodic timer.
  void _startForegroundTimer() {
    _checkTimer?.cancel();
    _checkTimer = Timer.periodic(_currentInterval, (_) {
      unawaited(checkNewEpisodes());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _isForegrounded = true;

      // Restart the in-app timer now that we're back in the foreground.
      if (_autoCheckEnabled) {
        _startForegroundTimer();
      }

      final now = DateTime.now();
      if (_lastCheckedAt == null ||
          now.difference(_lastCheckedAt!).inSeconds >= 15) {
        unawaited(checkNewEpisodes());
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _isForegrounded = false;

      // Stop the in-app timer while backgrounded; Workmanager will
      // continue to fire independently and avoids duplicate notifications.
      _checkTimer?.cancel();
      _checkTimer = null;
    }
  }

  /// Manually or periodically performs RSS feed checks in the active isolate.
  Future<void> checkNewEpisodes() async {
    if (_isChecking) return;

    final settingsRes = await _settingsRepository.getSettings();
    final settings = settingsRes.fold(
      onFailure: (_) => null,
      onSuccess: (s) => s,
    );

    if (settings != null && settings.downloadOverWifiOnly) {
      final isWifi = await ConnectivityService().isWifiConnection();
      if (!isWifi) {
        return;
      }
    }

    _isChecking = true;
    _lastCheckedAt = DateTime.now();

    try {
      await performHeadlessRssCheck(
        rssRepository: _rssRepository,
        settingsRepository: _settingsRepository,
      );
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'RssBackgroundService.checkNewEpisodes failed',
      );
    } finally {
      _isChecking = false;
    }
  }

  /// Navigates the app to [feed]'s detail page without starting playback.
  void navigateToFeedItem(RssFeed feed) {
    final navContext = rootNavigatorKey.currentContext;
    if (navContext != null && navContext.mounted) {
      Navigator.of(navContext).push(
        MaterialPageRoute<void>(builder: (_) => RssFeedDetailPage(feed: feed)),
      );
    }
  }

  /// Cancels background timer and removes observer.
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _settingsSubscription?.cancel();
    _checkTimer?.cancel();
  }
}

/// Entry point for RSS notification task isolate.
@pragma('vm:entry-point')
void rssNotificationCallback() {
  FlutterForegroundTask.setTaskHandler(_RssTaskHandler());
}

class _RssTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}
}
