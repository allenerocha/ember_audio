// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:ember_audio/core/database/app_database.dart' as _i1045;
import 'package:ember_audio/core/di/injection.dart' as _i572;
import 'package:ember_audio/core/domain/entities.dart' as _i461;
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart'
    as _i36;
import 'package:ember_audio/core/services/composite_artwork_service.dart'
    as _i839;
import 'package:ember_audio/core/services/connectivity_service.dart' as _i817;
import 'package:ember_audio/core/services/crashlytics_service.dart' as _i163;
import 'package:ember_audio/core/services/diagnostic_report_service.dart'
    as _i405;
import 'package:ember_audio/core/services/download_storage_guard.dart' as _i32;
import 'package:ember_audio/core/services/embedded_artwork_stripper_service.dart'
    as _i283;
import 'package:ember_audio/core/services/media_offload_service.dart' as _i876;
import 'package:ember_audio/core/services/musicbrainz_service.dart' as _i919;
import 'package:ember_audio/core/services/orientation_lock_service.dart'
    as _i944;
import 'package:ember_audio/core/services/playback_power_mode.dart' as _i413;
import 'package:ember_audio/core/services/share_intent_service.dart' as _i451;
import 'package:ember_audio/core/services/showcase_service.dart' as _i114;
import 'package:ember_audio/core/theme/dynamic_theme_service.dart' as _i240;
import 'package:ember_audio/core/theme/theme_sync_service.dart' as _i553;
import 'package:ember_audio/features/assistant/data/assistant_media_search_service.dart'
    as _i423;
import 'package:ember_audio/features/assistant/data/assistant_service.dart'
    as _i529;
import 'package:ember_audio/features/car_integration/data/car_integration_service.dart'
    as _i144;
import 'package:ember_audio/features/home_widgets/data/home_widget_sync_service.dart'
    as _i504;
import 'package:ember_audio/features/home_widgets/data/playback_deep_link_service.dart'
    as _i921;
import 'package:ember_audio/features/library/data/media_duration_reader.dart'
    as _i611;
import 'package:ember_audio/features/library/data/repositories/library_repository_impl.dart'
    as _i1012;
import 'package:ember_audio/features/library/data/repositories/lyrics_repository_impl.dart'
    as _i231;
import 'package:ember_audio/features/library/data/repositories/track_tag_repository_impl.dart'
    as _i1033;
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart'
    as _i329;
import 'package:ember_audio/features/library/domain/repositories/lyrics_repository.dart'
    as _i378;
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart'
    as _i1067;
import 'package:ember_audio/features/library/domain/usecases/toggle_track_favorite.dart'
    as _i808;
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart'
    as _i521;
import 'package:ember_audio/features/mixtape/data/repositories/mixtape_repository_impl.dart'
    as _i641;
import 'package:ember_audio/features/mixtape/data/services/mixtape_client_service.dart'
    as _i638;
import 'package:ember_audio/features/mixtape/data/services/mixtape_discovery_service.dart'
    as _i821;
import 'package:ember_audio/features/mixtape/data/services/mixtape_server_service.dart'
    as _i914;
import 'package:ember_audio/features/mixtape/domain/repositories/mixtape_repository.dart'
    as _i62;
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart'
    as _i946;
import 'package:ember_audio/features/player/data/audio_loudness_analyzer.dart'
    as _i535;
import 'package:ember_audio/features/player/data/audio_routing_service.dart'
    as _i698;
import 'package:ember_audio/features/player/data/media_kit_audio_handler.dart'
    as _i187;
import 'package:ember_audio/features/player/data/playback_origin_store.dart'
    as _i550;
import 'package:ember_audio/features/player/data/playback_session_store.dart'
    as _i455;
import 'package:ember_audio/features/player/data/player_repository_impl.dart'
    as _i401;
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart'
    as _i995;
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart'
    as _i96;
import 'package:ember_audio/features/playlists/data/audio_mood_analyzer.dart'
    as _i559;
import 'package:ember_audio/features/playlists/data/mood_background_service.dart'
    as _i456;
import 'package:ember_audio/features/playlists/data/mood_playlist_service.dart'
    as _i866;
import 'package:ember_audio/features/playlists/data/mood_scoring_service.dart'
    as _i22;
import 'package:ember_audio/features/playlists/data/repositories/playlist_repository_impl.dart'
    as _i85;
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart'
    as _i571;
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart'
    as _i965;
import 'package:ember_audio/features/remote/data/repositories/remote_repository_impl.dart'
    as _i203;
import 'package:ember_audio/features/remote/data/services/background_http_downloader.dart'
    as _i382;
import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart'
    as _i373;
import 'package:ember_audio/features/remote/data/services/download_progress_service.dart'
    as _i223;
import 'package:ember_audio/features/remote/data/services/remote_audio_tag_prober.dart'
    as _i29;
import 'package:ember_audio/features/remote/data/services/remote_cache_manager.dart'
    as _i323;
import 'package:ember_audio/features/remote/domain/repositories/remote_repository.dart'
    as _i334;
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart'
    as _i457;
import 'package:ember_audio/features/rss_feeds/data/repositories/rss_feed_repository_impl.dart'
    as _i330;
import 'package:ember_audio/features/rss_feeds/data/services/rss_background_service.dart'
    as _i926;
import 'package:ember_audio/features/rss_feeds/data/services/rss_parser_service.dart'
    as _i207;
import 'package:ember_audio/features/rss_feeds/domain/repositories/rss_feed_repository.dart'
    as _i280;
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_bloc.dart'
    as _i284;
import 'package:ember_audio/features/scrobbling/data/services/lastfm_client.dart'
    as _i450;
import 'package:ember_audio/features/scrobbling/data/services/listenbrainz_client.dart'
    as _i1014;
import 'package:ember_audio/features/scrobbling/data/services/scrobble_credential_store.dart'
    as _i724;
import 'package:ember_audio/features/scrobbling/data/services/scrobble_service.dart'
    as _i667;
import 'package:ember_audio/features/settings/data/repositories/settings_repository_impl.dart'
    as _i707;
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart'
    as _i909;
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart'
    as _i454;
import 'package:ember_audio/features/subscription/data/repositories/subscription_repository_impl.dart'
    as _i37;
import 'package:ember_audio/features/subscription/data/services/in_app_purchase_service.dart'
    as _i337;
import 'package:ember_audio/features/subscription/domain/repositories/subscription_repository.dart'
    as _i1054;
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_bloc.dart'
    as _i241;
import 'package:ember_audio/features/watch/data/watch_sync_service.dart'
    as _i570;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final appModule = _$AppModule();
    gh.factory<_i611.MediaDurationReader>(
      () => const _i611.MediaDurationReader(),
    );
    gh.lazySingleton<_i550.PlaybackOriginStore>(
      () => appModule.playbackOriginStore,
    );
    gh.lazySingleton<_i698.AudioRoutingService>(
      () => appModule.audioRoutingService,
    );
    gh.lazySingleton<_i817.ConnectivityService>(
      () => appModule.connectivityService,
    );
    gh.lazySingleton<_i450.LastFmClient>(() => appModule.lastFmClient);
    gh.lazySingleton<_i1014.ListenBrainzClient>(
      () => appModule.listenBrainzClient,
    );
    gh.lazySingleton<_i558.FlutterSecureStorage>(() => appModule.secureStorage);
    gh.lazySingleton<_i1045.AppDatabase>(() => appModule.database);
    gh.lazySingleton<_i36.ArtworkThumbnailService>(
      () => _i36.ArtworkThumbnailService(),
    );
    gh.lazySingleton<_i839.CompositeArtworkService>(
      () => _i839.CompositeArtworkService(),
    );
    gh.lazySingleton<_i163.CrashlyticsService>(
      () => _i163.CrashlyticsService(),
    );
    gh.lazySingleton<_i283.EmbeddedArtworkStripperService>(
      () => _i283.EmbeddedArtworkStripperService(),
    );
    gh.lazySingleton<_i919.MusicBrainzService>(
      () => _i919.MusicBrainzService(),
    );
    gh.lazySingleton<_i944.OrientationLockService>(
      () => _i944.OrientationLockService(),
    );
    gh.lazySingleton<_i413.PlaybackPowerMode>(() => _i413.PlaybackPowerMode());
    gh.lazySingleton<_i114.ShowcaseService>(() => _i114.ShowcaseService());
    gh.lazySingleton<_i240.DynamicThemeService>(
      () => _i240.DynamicThemeService(),
    );
    gh.lazySingleton<_i504.HomeWidgetSyncService>(
      () => _i504.HomeWidgetSyncService(),
    );
    gh.lazySingleton<_i638.MixtapeClientService>(
      () => _i638.MixtapeClientService(),
    );
    gh.lazySingleton<_i821.MixtapeDiscoveryService>(
      () => _i821.MixtapeDiscoveryService(),
    );
    gh.lazySingleton<_i914.MixtapeServerService>(
      () => _i914.MixtapeServerService(),
    );
    gh.lazySingleton<_i535.AudioLoudnessAnalyzer>(
      () => const _i535.AudioLoudnessAnalyzer(),
    );
    gh.lazySingleton<_i455.PlaybackSessionStore>(
      () => _i455.PlaybackSessionStore(),
    );
    gh.lazySingleton<_i559.AudioMoodAnalyzer>(() => _i559.AudioMoodAnalyzer());
    gh.lazySingleton<_i382.BackgroundHttpDownloader>(
      () => _i382.BackgroundHttpDownloader(),
    );
    gh.lazySingleton<_i373.DownloadKeepAliveService>(
      () => _i373.DownloadKeepAliveService(),
    );
    gh.lazySingleton<_i29.RemoteAudioTagProber>(
      () => const _i29.RemoteAudioTagProber(),
    );
    gh.lazySingleton<_i323.RemoteCacheManager>(
      () => const _i323.RemoteCacheManager(),
    );
    gh.lazySingleton<_i207.RssParserService>(
      () => const _i207.RssParserService(),
    );
    gh.lazySingleton<_i337.InAppPurchaseService>(
      () => _i337.InAppPurchaseService(),
    );
    gh.lazySingleton<_i280.RssFeedRepository>(
      () => _i330.RssFeedRepositoryImpl(
        gh<_i1045.AppDatabase>(),
        gh<_i207.RssParserService>(),
        gh<_i382.BackgroundHttpDownloader>(),
        gh<_i32.DownloadStorageGuard>(),
      ),
    );
    gh.lazySingleton<_i22.MoodScoringService>(
      () => _i22.MoodScoringService(
        gh<_i1045.AppDatabase>(),
        gh<_i559.AudioMoodAnalyzer>(),
      ),
    );
    gh.lazySingleton<_i876.MediaOffloadService>(
      () => _i876.MediaOffloadService(
        gh<_i1045.AppDatabase>(),
        remoteCacheManager: gh<_i323.RemoteCacheManager>(),
      ),
    );
    gh.lazySingleton<_i32.DownloadStorageGuard>(
      () => appModule.downloadStorageGuard(gh<_i1045.AppDatabase>()),
    );
    gh.lazySingleton<_i724.ScrobbleCredentialStore>(
      () => _i724.ScrobbleCredentialStore(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i909.SettingsRepository>(
      () => _i707.SettingsRepositoryImpl(gh<_i1045.AppDatabase>()),
    );
    await gh.lazySingletonAsync<_i461.PlayerSettingsEntity>(
      () => appModule.playerSettings(gh<_i909.SettingsRepository>()),
      preResolve: true,
    );
    gh.lazySingleton<_i926.RssBackgroundService>(
      () => _i926.RssBackgroundService(
        gh<_i280.RssFeedRepository>(),
        gh<_i909.SettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i456.MoodBackgroundService>(
      () => _i456.MoodBackgroundService(gh<_i22.MoodScoringService>()),
    );
    gh.lazySingleton<_i571.PlaylistRepository>(
      () => _i85.PlaylistRepositoryImpl(gh<_i1045.AppDatabase>()),
    );
    gh.lazySingleton<_i1067.TrackTagRepository>(
      () => _i1033.TrackTagRepositoryImpl(gh<_i1045.AppDatabase>()),
    );
    gh.lazySingleton<_i284.RssFeedBloc>(
      () => _i284.RssFeedBloc(gh<_i280.RssFeedRepository>()),
    );
    gh.lazySingleton<_i1054.SubscriptionRepository>(
      () => _i37.SubscriptionRepositoryImpl(
        gh<_i558.FlutterSecureStorage>(),
        gh<_i337.InAppPurchaseService>(),
      ),
    );
    gh.lazySingleton<_i378.LyricsRepository>(
      () => _i231.LyricsRepositoryImpl(gh<_i1067.TrackTagRepository>()),
    );
    gh.lazySingleton<_i866.MoodPlaylistService>(
      () => _i866.MoodPlaylistService(
        gh<_i1045.AppDatabase>(),
        gh<_i571.PlaylistRepository>(),
        gh<_i22.MoodScoringService>(),
      ),
    );
    gh.lazySingleton<_i667.ScrobbleService>(
      () => appModule.scrobbleService(
        gh<_i1045.AppDatabase>(),
        gh<_i724.ScrobbleCredentialStore>(),
        gh<_i450.LastFmClient>(),
        gh<_i1014.ListenBrainzClient>(),
        gh<_i817.ConnectivityService>(),
        gh<_i909.SettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i223.DownloadProgressService>(
      () => _i223.DownloadProgressService(
        gh<_i909.SettingsRepository>(),
        gh<_i373.DownloadKeepAliveService>(),
      ),
      dispose: (i) => i.dispose(),
    );
    gh.factory<_i241.SubscriptionBloc>(
      () => _i241.SubscriptionBloc(gh<_i1054.SubscriptionRepository>()),
    );
    gh.lazySingleton<_i405.DiagnosticReportService>(
      () => appModule.diagnosticReportService(
        gh<_i1045.AppDatabase>(),
        gh<_i909.SettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i329.LibraryRepository>(
      () => _i1012.LibraryRepositoryImpl(
        gh<_i1045.AppDatabase>(),
        gh<_i36.ArtworkThumbnailService>(),
        gh<_i1067.TrackTagRepository>(),
        gh<_i866.MoodPlaylistService>(),
        secureStorage: gh<_i558.FlutterSecureStorage>(),
        durationReader: gh<_i611.MediaDurationReader>(),
      ),
    );
    gh.factory<_i965.PlaylistBloc>(
      () => _i965.PlaylistBloc(
        gh<_i571.PlaylistRepository>(),
        gh<_i866.MoodPlaylistService>(),
      ),
    );
    gh.lazySingleton<_i334.RemoteRepository>(
      () => _i203.RemoteRepositoryImpl(
        gh<_i1045.AppDatabase>(),
        gh<_i558.FlutterSecureStorage>(),
        gh<_i329.LibraryRepository>(),
        gh<_i1067.TrackTagRepository>(),
        gh<_i373.DownloadKeepAliveService>(),
        gh<_i382.BackgroundHttpDownloader>(),
        gh<_i223.DownloadProgressService>(),
        gh<_i32.DownloadStorageGuard>(),
      ),
    );
    gh.factory<_i521.LibraryBloc>(
      () => _i521.LibraryBloc(gh<_i329.LibraryRepository>()),
    );
    gh.lazySingleton<_i808.ToggleTrackFavorite>(
      () => _i808.ToggleTrackFavorite(gh<_i329.LibraryRepository>()),
    );
    gh.factory<_i457.RemoteBloc>(
      () => _i457.RemoteBloc(gh<_i334.RemoteRepository>()),
    );
    gh.lazySingleton<_i62.MixtapeRepository>(
      () => _i641.MixtapeRepositoryImpl(
        libraryRepository: gh<_i329.LibraryRepository>(),
        serverService: gh<_i914.MixtapeServerService>(),
        clientService: gh<_i638.MixtapeClientService>(),
        discoveryService: gh<_i821.MixtapeDiscoveryService>(),
        subscriptionRepository: gh<_i1054.SubscriptionRepository>(),
      ),
    );
    await gh.lazySingletonAsync<_i187.MediaKitAudioHandler>(
      () => appModule.mediaKitAudioHandler(
        gh<_i329.LibraryRepository>(),
        gh<_i909.SettingsRepository>(),
        gh<_i571.PlaylistRepository>(),
        gh<_i504.HomeWidgetSyncService>(),
        gh<_i1067.TrackTagRepository>(),
        gh<_i334.RemoteRepository>(),
        gh<_i455.PlaybackSessionStore>(),
        gh<_i413.PlaybackPowerMode>(),
      ),
      preResolve: true,
    );
    gh.lazySingleton<_i921.PlaybackDeepLinkService>(
      () => _i921.PlaybackDeepLinkService(gh<_i187.MediaKitAudioHandler>()),
    );
    gh.lazySingleton<_i570.WatchSyncService>(
      () => _i570.WatchSyncService(gh<_i187.MediaKitAudioHandler>()),
    );
    gh.lazySingleton<_i144.CarIntegrationService>(
      () => _i144.CarIntegrationService(
        gh<_i329.LibraryRepository>(),
        gh<_i571.PlaylistRepository>(),
        gh<_i280.RssFeedRepository>(),
        gh<_i909.SettingsRepository>(),
        gh<_i187.MediaKitAudioHandler>(),
        gh<_i423.AssistantMediaSearchService>(),
      ),
    );
    gh.lazySingleton<_i423.AssistantMediaSearchService>(
      () => _i423.AssistantMediaSearchService(
        libraryRepository: gh<_i329.LibraryRepository>(),
        playlistRepository: gh<_i571.PlaylistRepository>(),
        audioHandler: gh<_i187.MediaKitAudioHandler>(),
      ),
    );
    gh.lazySingleton<_i529.AssistantService>(
      () => _i529.AssistantService(gh<_i423.AssistantMediaSearchService>()),
    );
    gh.lazySingleton<_i995.PlayerRepository>(
      () => _i401.PlayerRepositoryImpl(gh<_i187.MediaKitAudioHandler>()),
    );
    gh.lazySingleton<_i553.ThemeSyncService>(
      () => _i553.ThemeSyncService(
        gh<_i504.HomeWidgetSyncService>(),
        gh<_i144.CarIntegrationService>(),
        gh<_i187.MediaKitAudioHandler>(),
      ),
    );
    gh.lazySingleton<_i96.PlayerBloc>(
      () => _i96.PlayerBloc(
        gh<_i995.PlayerRepository>(),
        gh<_i909.SettingsRepository>(),
        gh<_i329.LibraryRepository>(),
        gh<_i378.LyricsRepository>(),
        gh<_i571.PlaylistRepository>(),
        gh<_i413.PlaybackPowerMode>(),
        gh<_i698.AudioRoutingService>(),
        gh<_i550.PlaybackOriginStore>(),
      ),
    );
    gh.lazySingleton<_i451.ShareIntentService>(
      () => _i451.ShareIntentService(
        gh<_i329.LibraryRepository>(),
        gh<_i96.PlayerBloc>(),
      ),
    );
    gh.factory<_i946.MixtapeBloc>(
      () => _i946.MixtapeBloc(
        gh<_i62.MixtapeRepository>(),
        gh<_i96.PlayerBloc>(),
        gh<_i329.LibraryRepository>(),
      ),
    );
    gh.factory<_i454.SettingsBloc>(
      () => _i454.SettingsBloc(
        gh<_i909.SettingsRepository>(),
        gh<_i553.ThemeSyncService>(),
        gh<_i163.CrashlyticsService>(),
        gh<_i461.PlayerSettingsEntity>(),
        orientationLockService: gh<_i944.OrientationLockService>(),
      ),
    );
    return this;
  }
}

class _$AppModule extends _i572.AppModule {}
