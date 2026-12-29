// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:ember_audio/core/config/app_config.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/di/injection.config.dart';
import 'package:ember_audio/features/assistant/data/assistant_service.dart';
import 'package:ember_audio/features/car_integration/data/car_integration_service.dart';
import 'package:ember_audio/features/home_widgets/data/home_widget_sync_service.dart';
import 'package:ember_audio/features/home_widgets/data/playback_deep_link_service.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/player/data/audio_routing_service.dart';
import 'package:ember_audio/features/player/data/media_kit_audio_handler.dart';
import 'package:ember_audio/features/player/data/playback_origin_store.dart';
import 'package:ember_audio/features/player/data/playback_session_store.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/remote/data/services/background_http_downloader.dart';
import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart';
import 'package:ember_audio/features/remote/data/services/download_progress_service.dart';
import 'package:ember_audio/features/remote/domain/repositories/remote_repository.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:media_kit/media_kit.dart';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/services/diagnostic_report_service.dart';
import 'package:ember_audio/core/services/download_storage_guard.dart';
import 'package:ember_audio/core/services/orientation_lock_service.dart';
import 'package:ember_audio/core/services/playback_power_mode.dart';
import 'package:ember_audio/core/services/share_intent_service.dart';

import 'package:ember_audio/core/services/connectivity_service.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_keep_alive_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_settings_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_visibility_service.dart';
import 'package:ember_audio/features/scrobbling/data/services/lastfm_client.dart';
import 'package:ember_audio/features/scrobbling/data/services/listenbrainz_client.dart';
import 'package:ember_audio/features/scrobbling/data/services/scrobble_credential_store.dart';
import 'package:ember_audio/features/scrobbling/data/services/scrobble_service.dart';
import 'package:ember_audio/features/watch/data/watch_sync_service.dart';

/// Global service locator.
final GetIt getIt = GetIt.instance;

/// Configures dependency injection and on-device ML services for the active [config].
@InjectableInit()
Future<void> configureDependencies(AppConfig config) async {
  getIt.registerSingleton<AppConfig>(config);
  MediaKit.ensureInitialized();
  await getIt.init();
  await getIt<ShowcaseService>().ensureInitialized();
  await MixtapeVisibilityService.shared.ensureInitialized();
  await MixtapeSettingsService.shared.ensureInitialized();
  await MixtapeKeepAliveService.shared.ensureInitialized();
  getIt<PlaybackPowerMode>().start();
  final settings = getIt<PlayerSettingsEntity>();
  await getIt<OrientationLockService>().apply(settings.orientationLock);
  await getIt<CrashlyticsService>().initialize(
    crashlyticsEnabled: settings.crashlyticsEnabled,
    crashlyticsPrompted: settings.crashlyticsPrompted,
  );
  await getIt<HomeWidgetSyncService>().ensureInitialized(
    initialPalette: AppThemePalette.of(settings.themeScheme),
  );
  await getIt<PlaybackDeepLinkService>().start();
  await getIt<CarIntegrationService>().initialize();
  await getIt<WatchSyncService>().initialize();
  await getIt<DownloadKeepAliveService>().ensureInitialized();
  await getIt<DownloadProgressService>().syncNotifications();
  await getIt<BackgroundHttpDownloader>().ensureInitialized();
  unawaited(getIt<RemoteRepository>().processQueue());
  getIt<ShareIntentService>().start();
  getIt<AssistantService>().start();
}

/// Injectable module for third-party and platform dependencies.
@module
abstract class AppModule {
  /// Store for persisting and broadcasting playback queue origin across UI, CarPlay, and Siri.
  @lazySingleton
  PlaybackOriginStore get playbackOriginStore => PlaybackOriginStore.shared;

  /// Service managing audio route monitoring and system wireless output selector dialogs.
  @lazySingleton
  AudioRoutingService get audioRoutingService => AudioRoutingService();

  /// Connectivity service for monitoring network status changes.
  @lazySingleton
  ConnectivityService get connectivityService => ConnectivityService();

  /// Client for Last.fm Audioscrobbler 2.0 API.
  @lazySingleton
  LastFmClient get lastFmClient => LastFmClient();

  /// Client for ListenBrainz API.
  @lazySingleton
  ListenBrainzClient get listenBrainzClient => ListenBrainzClient();

  /// Central coordinator for Last.fm and ListenBrainz scrobbling.
  @lazySingleton
  ScrobbleService scrobbleService(
    AppDatabase database,
    ScrobbleCredentialStore credentialStore,
    LastFmClient lastFmClient,
    ListenBrainzClient listenBrainzClient,
    ConnectivityService connectivityService,
    SettingsRepository settingsRepository,
  ) => ScrobbleService(
    database,
    credentialStore,
    lastFmClient,
    listenBrainzClient,
    connectivityService,
    settingsRepository,
  );

  /// Collector and exporter for sanitized system diagnostic reports.
  @lazySingleton
  DiagnosticReportService diagnosticReportService(
    AppDatabase database,
    SettingsRepository settingsRepository,
  ) => DiagnosticReportService(
    database: database,
    settingsRepository: settingsRepository,
  );

  /// Guards all audio downloads against filling up device storage or exceeding
  /// the user-configured download storage limit.
  @lazySingleton
  DownloadStorageGuard downloadStorageGuard(AppDatabase database) =>
      DownloadStorageGuard(database);

  /// Pre-resolves initial player settings at startup.
  @preResolve
  @lazySingleton
  Future<PlayerSettingsEntity> playerSettings(
    SettingsRepository repository,
  ) async {
    final result = await repository.getSettings();
    return result.fold(
      onFailure: (_) => PlayerSettingsEntity.defaults,
      onSuccess: (s) => s,
    );
  }

  /// Secure storage for remote server credentials.
  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  /// Opens the Drift database.
  @lazySingleton
  AppDatabase get database => AppDatabase.open();

  /// Initializes audio_service with a media_kit-backed handler.
  @preResolve
  @lazySingleton
  Future<MediaKitAudioHandler> mediaKitAudioHandler(
    LibraryRepository libraryRepository,
    SettingsRepository settingsRepository,
    PlaylistRepository playlistRepository,
    HomeWidgetSyncService homeWidgetSyncService,
    TrackTagRepository trackTagRepository,
    RemoteRepository remoteRepository,
    PlaybackSessionStore playbackSessionStore,
    PlaybackPowerMode playbackPowerMode,
  ) async {
    final settingsResult = await settingsRepository.getSettings();
    final scheme = settingsResult.fold(
      onFailure: (_) => AppThemeScheme.ember,
      onSuccess: (s) => s.themeScheme,
    );
    final palette = AppThemePalette.of(scheme);

    return AudioService.init(
      builder: () => MediaKitAudioHandler(
        libraryRepository: libraryRepository,
        settingsRepository: settingsRepository,
        playlistRepository: playlistRepository,
        homeWidgetSyncService: homeWidgetSyncService,
        trackTagRepository: trackTagRepository,
        remoteRepository: remoteRepository,
        playbackSessionStore: playbackSessionStore,
        playbackPowerMode: playbackPowerMode,
      ),
      config: AudioServiceConfig(
        androidNotificationChannelId: 'com.emberaudio.ember.audio',
        androidNotificationChannelName: 'Ember',
        androidNotificationIcon: 'drawable/ic_notification',
        androidNotificationOngoing: false,
        androidStopForegroundOnPause: true,
        fastForwardInterval: MediaKitAudioHandler.podcastSkipInterval,
        rewindInterval: MediaKitAudioHandler.podcastSkipInterval,
        notificationColor: palette.primary,
        androidBrowsableRootExtras: {
          'android.media.browse.SEARCH_SUPPORTED': true,
          AndroidContentStyle.supportedKey: true,
          AndroidContentStyle.browsableHintKey:
              AndroidContentStyle.listItemHintValue,
          AndroidContentStyle.playableHintKey:
              AndroidContentStyle.listItemHintValue,
          'android.support.v4.media.CONTENT_STYLE_SUPPORTED': true,
          'android.support.v4.media.CONTENT_STYLE_BROWSABLE_HINT': 1,
          'android.support.v4.media.CONTENT_STYLE_PLAYABLE_HINT': 1,
        },
      ),
    );
  }
}
