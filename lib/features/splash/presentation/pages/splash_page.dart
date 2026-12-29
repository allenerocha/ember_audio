// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/navigation/app_router.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:ember_audio/core/services/embedded_artwork_stripper_service.dart';
import 'package:ember_audio/core/services/media_offload_service.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

/// Splash screen displayed during application launch to preload core features.
class SplashPage extends StatefulWidget {
  /// Creates the splash screen page.
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  static const Duration _minSplashDuration = Duration(seconds: 3);
  static const Duration _maxTimeout = Duration(seconds: 10);

  late DateTime _startTime;
  Timer? _timeoutTimer;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();

    _timeoutTimer = Timer(_maxTimeout, () {
      _navigateToHome();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startArtworkCleanup();
      _checkPreloadState();
    });
  }

  void _startArtworkCleanup() {
    if (getIt.isRegistered<ArtworkThumbnailService>()) {
      getIt<ArtworkThumbnailService>().cleanUnusedArtworkFiles();
    }
    if (getIt.isRegistered<EmbeddedArtworkStripperService>()) {
      getIt<EmbeddedArtworkStripperService>().stripEmbeddedArtworks();
    }
    if (getIt.isRegistered<MediaOffloadService>()) {
      getIt<MediaOffloadService>().performOffloadCheck();
    }
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    super.dispose();
  }

  void _checkPreloadState() {
    if (!mounted || _hasNavigated) return;

    final libraryState = context.read<LibraryBloc>().state;
    final playlistState = context.read<PlaylistBloc>().state;
    final remoteState = context.read<RemoteBloc>().state;
    final settingsState = context.read<SettingsBloc>().state;

    final isPreloaded =
        !libraryState.isLoading &&
        !playlistState.isLoading &&
        !remoteState.isLoading &&
        !settingsState.isLoading;

    if (isPreloaded) {
      _navigateToHome();
    }
  }

  void _navigateToHome() {
    if (!mounted || _hasNavigated) return;

    final elapsed = DateTime.now().difference(_startTime);
    final remaining = _minSplashDuration - elapsed;

    _hasNavigated = true;
    _timeoutTimer?.cancel();

    if (remaining > Duration.zero) {
      Future.delayed(remaining, () {
        if (mounted) {
          context.go(AppRoutes.home);
        }
      });
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<LibraryBloc, LibraryState>(
          listenWhen: (prev, curr) => prev.isLoading != curr.isLoading,
          listener: (context, state) => _checkPreloadState(),
        ),
        BlocListener<PlaylistBloc, PlaylistState>(
          listenWhen: (prev, curr) => prev.isLoading != curr.isLoading,
          listener: (context, state) => _checkPreloadState(),
        ),
        BlocListener<RemoteBloc, RemoteState>(
          listenWhen: (prev, curr) => prev.isLoading != curr.isLoading,
          listener: (context, state) => _checkPreloadState(),
        ),
        BlocListener<SettingsBloc, SettingsState>(
          listenWhen: (prev, curr) => prev.isLoading != curr.isLoading,
          listener: (context, state) => _checkPreloadState(),
        ),
      ],
      child: Scaffold(
        body: SafeArea(
          child: SizedBox.expand(
            child: Column(
              children: [
                const Spacer(),
                ExcludeSemantics(
                  child: Lottie.asset(
                    AppAssets.animatedIcon,
                    animate: !MediaQuery.disableAnimationsOf(context),
                    fit: BoxFit.contain,
                    repeat: true,
                    reverse: true,
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 24.0,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          semanticsLabel: l10n.loading,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.welcomeBack,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.splashWarmingUp,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Preview of SplashPage UI structure.
@PagePreview(name: 'SplashPage Preview')
Widget splashPagePreview() {
  return Scaffold(
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.local_fire_department, size: 96, color: Colors.orange),
          SizedBox(height: 16),
          Text(
            'Ember Audio',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 24),
          CircularProgressIndicator(),
        ],
      ),
    ),
  );
}
