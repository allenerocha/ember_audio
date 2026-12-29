// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/config/app_config.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/navigation/app_router.dart';
import 'package:ember_audio/core/presentation/app_error_listeners.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/services/license_registration_service.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/core/theme/dynamic_theme_service.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_bloc.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_event.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:ember_audio/features/player/presentation/widgets/global_player_overlay.dart';
import 'package:ember_audio/core/presentation/widgets/synchronized_progress_indicator_scope.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:path_provider/path_provider.dart';

import 'package:ember_audio/features/playlists/data/mood_background_service.dart';
import 'package:ember_audio/features/rss_feeds/data/services/rss_background_service.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    hide GlassButton, GlassButtonStyle;
import 'package:workmanager/workmanager.dart';

/// Shared application bootstrap for all flavors.
Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistrationService.register();
  try {
    await LiquidGlassWidgets.initialize();
  } catch (e) {
    debugPrint('[LiquidGlass] Initialize failed: $e');
  }
  // Required before runApp for download keep-alive isolate communication.
  FlutterForegroundTask.initCommunicationPort();
  final docs = await getApplicationDocumentsDirectory();
  AppPathResolver.setDocsPath(docs.path);
  try {
    await configureDependencies(config);
  } catch (error, stack) {
    debugPrint('[Bootstrap] Error during configureDependencies: $error');
    CrashlyticsService.recordNonFatal(
      error,
      stack,
      reason: 'Failed to configure dependencies during bootstrap',
    );
  }

  final router = createRouter();
  runApp(
    LiquidGlassWidgets.wrap(
      child: EmberApp(config: config, router: router),
      brightnessResolver: Theme.maybeBrightnessOf,
    ),
  );

  // Initialize Workmanager after runApp to avoid isolate race conditions during app startup
  try {
    Workmanager().initialize(rssBackgroundCallbackDispatcher);
  } catch (e) {
    debugPrint('[Workmanager] Initialize failed: $e');
  }

  try {
    getIt<RssBackgroundService>().init();
  } catch (_) {}

  try {
    if (getIt.isRegistered<MoodBackgroundService>()) {
      // debugPrint('[MoodService] Initializing MoodBackgroundService from bootstrap...');
      getIt<MoodBackgroundService>().init();
    }
  } catch (e) {
    // debugPrint('[MoodService] Error initializing MoodBackgroundService: $e');
  }
}

/// Root application widget.
class EmberApp extends StatelessWidget {
  /// Creates the app.
  const EmberApp({required this.config, required this.router, super.key});

  /// Active flavor configuration.
  final AppConfig config;

  /// Application router.
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<SettingsBloc>()..add(const SettingsStarted()),
        ),
        BlocProvider(
          create: (_) => getIt<LibraryBloc>()..add(const LibraryStarted()),
        ),
        BlocProvider(
          create: (_) => getIt<PlaylistBloc>()..add(const PlaylistStarted()),
        ),
        BlocProvider(
          create: (_) => getIt<RemoteBloc>()
            ..add(const RemoteStarted())
            ..add(const RemoteWatchJobs()),
        ),
        BlocProvider.value(
          value: getIt<PlayerBloc>()..add(const PlayerStarted()),
        ),
        BlocProvider(
          create: (_) =>
              getIt<RssFeedBloc>()..add(const RssFeedLoadRequested()),
        ),
        BlocProvider(
          create: (_) => getIt<MixtapeBloc>()..add(const MixtapeStarted()),
        ),
        BlocProvider(
          create: (_) =>
              getIt<SubscriptionBloc>()..add(const SubscriptionStarted()),
        ),
      ],
      child: BlocListener<PlayerBloc, PlayerViewState>(
        listenWhen: (previous, current) =>
            previous.currentTrack?.id != current.currentTrack?.id ||
            previous.queue != current.queue,
        listener: (context, playerState) async {
          final settingsBloc = context.read<SettingsBloc>();
          final settings = settingsBloc.state.settings;
          if (settings.themeScheme == .dynamic) {
            final brightness = switch (settings.themePreference) {
              .light => Brightness.light,
              .dark => Brightness.dark,
              .system => View.of(context).platformDispatcher.platformBrightness,
            };
            final dynamicService = getIt<DynamicThemeService>();
            final palette = await dynamicService.getPaletteForTrack(
              playerState.currentTrack,
              brightness,
            );
            settingsBloc.add(SettingsDynamicPaletteUpdated(palette));
            unawaited(
              dynamicService.preloadQueue(playerState.queue, brightness),
            );
          }
        },
        child: BlocConsumer<SettingsBloc, SettingsState>(
          listenWhen: (previous, current) =>
              previous.settings.themeScheme != current.settings.themeScheme &&
              current.settings.themeScheme == .dynamic,
          buildWhen: (previous, current) =>
              previous.settings.themePreference !=
                  current.settings.themePreference ||
              previous.settings.themeScheme != current.settings.themeScheme ||
              previous.settings.density != current.settings.density ||
              previous.settings.localeOverride !=
                  current.settings.localeOverride ||
              previous.dynamicPalette != current.dynamicPalette ||
              previous.isLoading != current.isLoading,
          listener: (context, settingsState) async {
            final playerState = context.read<PlayerBloc>().state;
            final brightness = switch (settingsState.settings.themePreference) {
              .light => Brightness.light,
              .dark => Brightness.dark,
              .system => View.of(context).platformDispatcher.platformBrightness,
            };
            final dynamicService = getIt<DynamicThemeService>();
            final palette = await dynamicService.getPaletteForTrack(
              playerState.currentTrack,
              brightness,
            );
            if (!context.mounted) return;
            context.read<SettingsBloc>().add(
              SettingsDynamicPaletteUpdated(palette),
            );
            unawaited(
              dynamicService.preloadQueue(playerState.queue, brightness),
            );
          },
          builder: (context, settingsState) {
            final scheme = settingsState.settings.themeScheme;
            final themeMode = switch (settingsState.settings.themePreference) {
              .system => ThemeMode.system,
              .light => ThemeMode.light,
              .dark => ThemeMode.dark,
            };
            // final locale = _parseLocale(settingsState.settings.localeOverride);

            final density = settingsState.settings.density;
            final ThemeData lightTheme;
            final ThemeData darkTheme;
            final ThemeData highContrastLightTheme;
            final ThemeData highContrastDarkTheme;
            if (scheme == .dynamic && settingsState.dynamicPalette != null) {
              lightTheme = AppTheme.fromPalette(
                settingsState.dynamicPalette!,
                brightnessOverride: Brightness.light,
                density: density,
              );
              darkTheme = AppTheme.fromPalette(
                settingsState.dynamicPalette!,
                brightnessOverride: Brightness.dark,
                density: density,
              );
              highContrastLightTheme = AppTheme.highContrastFromPalette(
                settingsState.dynamicPalette!,
                brightnessOverride: Brightness.light,
                density: density,
              );
              highContrastDarkTheme = AppTheme.highContrastFromPalette(
                settingsState.dynamicPalette!,
                brightnessOverride: Brightness.dark,
                density: density,
              );
            } else {
              lightTheme = AppTheme.light(scheme, density: density);
              darkTheme = AppTheme.dark(scheme, density: density);
              highContrastLightTheme = AppTheme.highContrastLight(
                scheme,
                density: density,
              );
              highContrastDarkTheme = AppTheme.highContrastDark(
                scheme,
                density: density,
              );
            }

            return MaterialApp.router(
              title: config.appName,
              theme: lightTheme,
              darkTheme: darkTheme,
              highContrastTheme: highContrastLightTheme,
              highContrastDarkTheme: highContrastDarkTheme,
              themeMode: themeMode,
              debugShowCheckedModeBanner: false,
              routerConfig: router,
              localizationsDelegates: [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => AppErrorListeners(
                child: SynchronizedProgressIndicatorScope(
                  child: GlobalPlayerOverlay(
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
