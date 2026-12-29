// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/adaptive_surface.dart';
import 'package:ember_audio/core/utils/device_form_factor.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/pages/album_tracks_page.dart';
import 'package:ember_audio/features/library/presentation/pages/artist_albums_page.dart';
import 'package:ember_audio/features/library/presentation/pages/library_page.dart';
import 'package:ember_audio/features/library/presentation/pages/search_page.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/pages/playlists_page.dart';
import 'package:ember_audio/features/remote/presentation/pages/remote_page.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/settings_page.dart';
import 'package:ember_audio/features/watch/presentation/widgets/wear_watch_shell.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    hide GlassButton, GlassButtonStyle;

/// Root shell with bottom navigation and mini player.
class AppShell extends StatefulWidget {
  /// Creates the app shell.
  const AppShell({super.key});

  /// Opens the artist albums page in the Library tab.
  static void openArtist(
    BuildContext context, {
    required String artistLabel,
    String? artistId,
  }) {
    final state =
        context.findAncestorStateOfType<_AppShellState>() ??
        _AppShellState.activeState;
    if (state != null) {
      state._openArtistInLibrary(artistLabel: artistLabel, artistId: artistId);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider.value(value: context.read<LibraryBloc>()),
              BlocProvider.value(value: context.read<PlayerBloc>()),
              BlocProvider.value(value: context.read<PlaylistBloc>()),
            ],
            child: ArtistAlbumsPage(
              artistLabel: artistLabel,
              artistId: artistId,
            ),
          ),
        ),
      );
    }
  }

  /// Opens the album tracks page in the Library tab.
  static void openAlbum(
    BuildContext context, {
    required String artistLabel,
    required String albumLabel,
    String? artistId,
    String? albumId,
    String? year,
  }) {
    final state =
        context.findAncestorStateOfType<_AppShellState>() ??
        _AppShellState.activeState;
    if (state != null) {
      state._openAlbumInLibrary(
        artistLabel: artistLabel,
        albumLabel: albumLabel,
        artistId: artistId,
        albumId: albumId,
        year: year,
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider.value(value: context.read<LibraryBloc>()),
              BlocProvider.value(value: context.read<PlayerBloc>()),
              BlocProvider.value(value: context.read<PlaylistBloc>()),
            ],
            child: AlbumTracksPage(
              artistLabel: artistLabel,
              albumLabel: albumLabel,
              artistId: artistId,
              albumId: albumId,
              year: year,
            ),
          ),
        ),
      );
    }
  }

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static _AppShellState? _activeState;

  /// Returns the current active [AppShell] state if mounted.
  static _AppShellState? get activeState {
    if (_activeState != null && !_activeState!.mounted) {
      _activeState = null;
    }
    return _activeState;
  }

  int _index = 0;
  bool _hasPromptedCrashlytics = false;
  final GlobalKey<NavigatorState> _libraryNavigatorKey =
      GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> _searchNavigatorKey =
      GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> _playlistsNavigatorKey =
      GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> _remoteNavigatorKey =
      GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> _settingsNavigatorKey =
      GlobalKey<NavigatorState>();

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _activeState = this;
    _pages = [
      TabNavigator(
        navigatorKey: _libraryNavigatorKey,
        child: const LibraryPage(),
      ),
      TabNavigator(
        navigatorKey: _searchNavigatorKey,
        child: const SearchPage(),
      ),
      TabNavigator(
        navigatorKey: _playlistsNavigatorKey,
        child: const PlaylistsPage(),
      ),
      TabNavigator(
        navigatorKey: _remoteNavigatorKey,
        child: const RemotePage(),
      ),
      TabNavigator(
        navigatorKey: _settingsNavigatorKey,
        child: const SettingsPage(),
      ),
    ];
  }

  @override
  void dispose() {
    if (_activeState == this) {
      _activeState = null;
    }
    super.dispose();
  }

  void _onDestinationSelected(int idx) {
    final platform = Theme.of(context).platform;
    if (platform == TargetPlatform.iOS || platform == TargetPlatform.android) {
      HapticFeedback.selectionClick();
    }
    final keys = [
      _libraryNavigatorKey,
      _searchNavigatorKey,
      _playlistsNavigatorKey,
      _remoteNavigatorKey,
      _settingsNavigatorKey,
    ];

    if (idx == _index) {
      final state = keys[idx].currentState;
      if (state != null && state.canPop()) {
        state.popUntil((route) => route.isFirst);
      } else {
        bool scrolled = false;
        void scrollActiveToTop(Element element) {
          if (scrolled) return;
          final widget = element.widget;
          if (widget is PrimaryScrollController &&
              widget.controller != null &&
              widget.controller!.hasClients) {
            widget.controller!.animateTo(
              0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
            scrolled = true;
            return;
          }
          element.visitChildren(scrollActiveToTop);
        }

        final navContext = keys[idx].currentContext as Element?;
        if (navContext != null) {
          scrollActiveToTop(navContext);
        }
      }
    } else {
      setState(() => _index = idx);
    }
  }

  void _openArtistInLibrary({required String artistLabel, String? artistId}) {
    if (!mounted) return;
    setState(() => _index = 0);
    final navState = _libraryNavigatorKey.currentState;
    final libraryBloc = context.read<LibraryBloc>();
    final playerBloc = context.read<PlayerBloc>();
    final playlistBloc = context.read<PlaylistBloc>();

    void pushRoute(NavigatorState navigator) {
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider.value(value: libraryBloc),
              BlocProvider.value(value: playerBloc),
              BlocProvider.value(value: playlistBloc),
            ],
            child: ArtistAlbumsPage(
              artistLabel: artistLabel,
              artistId: artistId,
            ),
          ),
        ),
      );
    }

    if (navState != null) {
      pushRoute(navState);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final lateNavState = _libraryNavigatorKey.currentState;
        if (lateNavState != null) {
          pushRoute(lateNavState);
        }
      });
    }
  }

  void _openAlbumInLibrary({
    required String artistLabel,
    required String albumLabel,
    String? artistId,
    String? albumId,
    String? year,
  }) {
    if (!mounted) return;
    setState(() => _index = 0);
    final navState = _libraryNavigatorKey.currentState;
    final libraryBloc = context.read<LibraryBloc>();
    final playerBloc = context.read<PlayerBloc>();
    final playlistBloc = context.read<PlaylistBloc>();

    void pushRoute(NavigatorState navigator) {
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider.value(value: libraryBloc),
              BlocProvider.value(value: playerBloc),
              BlocProvider.value(value: playlistBloc),
            ],
            child: AlbumTracksPage(
              artistLabel: artistLabel,
              albumLabel: albumLabel,
              artistId: artistId,
              albumId: albumId,
              year: year,
            ),
          ),
        ),
      );
    }

    if (navState != null) {
      pushRoute(navState);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final lateNavState = _libraryNavigatorKey.currentState;
        if (lateNavState != null) {
          pushRoute(lateNavState);
        }
      });
    }
  }

  void _checkCrashlyticsPrompt(BuildContext context, SettingsState state) {
    if (_hasPromptedCrashlytics ||
        state.isLoading ||
        state.settings.crashlyticsPrompted) {
      return;
    }
    _hasPromptedCrashlytics = true;
    final l10n = AppLocalizations.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(l10n.crashReporting),
            content: Text(l10n.crashReportingDialogMessage),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  context.read<SettingsBloc>().add(
                    const SettingsCrashlyticsOptInChanged(false),
                  );
                },
                child: Text(l10n.decline),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  context.read<SettingsBloc>().add(
                    const SettingsCrashlyticsOptInChanged(true),
                  );
                },
                child: Text(l10n.accept),
              ),
            ],
          );
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) =>
          !current.isLoading && !current.settings.crashlyticsPrompted,
      listener: (context, state) => _checkCrashlyticsPrompt(context, state),
      child: OrientationBuilder(
        builder: (context, orientation) {
          if (DeviceFormFactor.isWatch(context)) {
            return const WearWatchShell();
          }

          _checkCrashlyticsPrompt(context, context.read<SettingsBloc>().state);
          final isLandscape = orientation == Orientation.landscape;

          if (isLandscape) {
            return Scaffold(
              primary: false,
              body: Row(
                children: [
                  SafeArea(
                    right: false,
                    top: false,
                    bottom: false,
                    child: Builder(
                      builder: (railContext) {
                        final isGlass = AdaptiveSurface.isGlassActive(
                          railContext,
                        );
                        final theme = Theme.of(railContext);
                        final textScale = MediaQuery.textScalerOf(
                          railContext,
                        ).scale(1.0).clamp(1.0, 2.0);
                        final railWidth =
                            (80.0 * (1.0 + (textScale - 1.0) * 0.45))
                                .ceilToDouble();

                        Widget rail = NavigationRail(
                          backgroundColor: isGlass ? Colors.transparent : null,
                          indicatorColor: isGlass ? Colors.transparent : null,
                          selectedIconTheme: isGlass
                              ? IconThemeData(
                                  color: theme.colorScheme.primary,
                                  size: 24.0,
                                )
                              : null,
                          unselectedIconTheme: isGlass
                              ? IconThemeData(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  size: 24.0,
                                )
                              : null,
                          selectedLabelTextStyle: isGlass
                              ? TextStyle(
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.primary,
                                )
                              : null,
                          unselectedLabelTextStyle: isGlass
                              ? TextStyle(
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.w500,
                                  color: theme.colorScheme.onSurfaceVariant,
                                )
                              : null,
                          selectedIndex: _index,
                          onDestinationSelected: _onDestinationSelected,
                          minWidth: railWidth,
                          labelType: NavigationRailLabelType.all,
                          destinations: [
                            NavigationRailDestination(
                              icon: const Icon(Icons.library_music_outlined),
                              selectedIcon: const Icon(Icons.library_music),
                              label: Text(l10n.navLibrary),
                            ),
                            NavigationRailDestination(
                              icon: const Icon(Icons.search_outlined),
                              selectedIcon: const Icon(Icons.search),
                              label: Text(l10n.navSearch),
                            ),
                            NavigationRailDestination(
                              icon: const Icon(Icons.playlist_play_outlined),
                              selectedIcon: const Icon(Icons.playlist_play),
                              label: Text(l10n.navPlaylists),
                            ),
                            NavigationRailDestination(
                              icon: const Icon(Icons.dns_outlined),
                              selectedIcon: const Icon(Icons.dns),
                              label: Text(l10n.navRemote),
                            ),
                            NavigationRailDestination(
                              icon: const Icon(Icons.settings_outlined),
                              selectedIcon: const Icon(Icons.settings),
                              label: Text(l10n.navSettings),
                            ),
                          ],
                        );

                        if (isGlass) {
                          rail = AdaptiveSurface(
                            borderRadius: const BorderRadius.all(
                              Radius.circular(24),
                            ),
                            margin: const EdgeInsets.fromLTRB(12, 12, 0, 12),
                            elevation: 6.0,
                            child: rail,
                          );
                        }

                        return SizedBox(
                          width: isGlass ? railWidth + 12.0 : railWidth,
                          child: rail,
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: IndexedStack(
                      index: _index,
                      children: [
                        for (int i = 0; i < _pages.length; i++)
                          TickerMode(enabled: _index == i, child: _pages[i]),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return Scaffold(
            primary: false,
            extendBody: true,
            body: IndexedStack(
              index: _index,
              children: [
                for (int i = 0; i < _pages.length; i++)
                  TickerMode(enabled: _index == i, child: _pages[i]),
              ],
            ),
            bottomNavigationBar: Builder(
              builder: (navContext) {
                final isGlass = AdaptiveSurface.isGlassActive(navContext);
                final hasActiveTrack = navContext.select<PlayerBloc, bool>(
                  (b) => b.state.currentTrack != null,
                );
                final viewPadding = MediaQuery.viewPaddingOf(navContext);
                final theme = Theme.of(navContext);
                final isDark = theme.brightness == Brightness.dark;
                final navBarBottomMargin = isGlass
                    ? (viewPadding.bottom > 0 ? 20.0 : 12.0)
                    : 0.0;

                final destinations = [
                  _NavDestinationItem(
                    icon: const Icon(Icons.library_music_outlined),
                    selectedIcon: const Icon(Icons.library_music),
                    label: l10n.navLibrary,
                  ),
                  _NavDestinationItem(
                    icon: const Icon(Icons.search_outlined),
                    selectedIcon: const Icon(Icons.search),
                    label: l10n.navSearch,
                  ),
                  _NavDestinationItem(
                    icon: const Icon(Icons.playlist_play_outlined),
                    selectedIcon: const Icon(Icons.playlist_play),
                    label: l10n.navPlaylists,
                  ),
                  _NavDestinationItem(
                    icon: const Icon(Icons.dns_outlined),
                    selectedIcon: const Icon(Icons.dns),
                    label: l10n.navRemote,
                  ),
                  _NavDestinationItem(
                    icon: const Icon(Icons.settings_outlined),
                    selectedIcon: const Icon(Icons.settings),
                    label: l10n.navSettings,
                  ),
                ];

                final Widget navBarSurface;
                if (isGlass) {
                  final textScale = MediaQuery.textScalerOf(
                    navContext,
                  ).scale(1.0).clamp(1.0, 2.0);
                  final tabBarHeight = (64.0 + (textScale - 1.0) * 20.0)
                      .ceilToDouble();
                  navBarSurface = Padding(
                    padding: EdgeInsets.fromLTRB(0, 0, 0, navBarBottomMargin),
                    child: GlassTabBar.bottom(
                      selectedIndex: _index,
                      onTabSelected: _onDestinationSelected,
                      barHeight: tabBarHeight,
                      horizontalPadding: 16.0,
                      verticalPadding: 0.0,
                      barBorderRadius: 32.0,
                      selectedIconColor: theme.colorScheme.primary,
                      selectedLabelColor: theme.colorScheme.primary,
                      unselectedIconColor: isDark
                          ? Colors.white.withValues(alpha: 0.85)
                          : Colors.black.withValues(alpha: 0.85),
                      unselectedLabelColor: isDark
                          ? Colors.white.withValues(alpha: 0.85)
                          : Colors.black.withValues(alpha: 0.85),
                      tabs: [
                        for (final d in destinations)
                          GlassTab(
                            icon: d.icon,
                            activeIcon: d.selectedIcon,
                            label: d.label,
                          ),
                      ],
                    ),
                  );
                } else {
                  navBarSurface = NavigationBarTheme(
                    data: theme.navigationBarTheme,
                    child: NavigationBar(
                      selectedIndex: _index,
                      onDestinationSelected: _onDestinationSelected,
                      destinations: [
                        for (final d in destinations)
                          NavigationDestination(
                            icon: d.icon,
                            selectedIcon: d.selectedIcon,
                            label: d.label,
                          ),
                      ],
                    ),
                  );
                }

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hasActiveTrack)
                      IgnorePointer(
                        child: SizedBox(height: isGlass ? 80.0 : 68.0),
                      ),
                    navBarSurface,
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// A non-poppable route used exclusively for the root screen of each tab in [AppShell].
///
/// Overrides [didPop] to return false, preventing accidental double-pops or
/// pop calls from removing the root tab screen and leaving an empty/black Navigator.
class _TabRootRoute<T> extends MaterialPageRoute<T> {
  _TabRootRoute({required super.builder, super.settings});

  @override
  // ignore: must_call_super
  bool didPop(T? result) {
    // The tab's root screen must never be popped.
    return false;
  }

  @override
  bool get willHandlePopInternally => false;
}

/// Helper widget to wrap tab contents in a local Navigator.
class TabNavigator extends StatelessWidget {
  /// Creates a TabNavigator.
  const TabNavigator({super.key, required this.child, this.navigatorKey});

  /// The root page for this tab.
  final Widget child;

  /// Optional navigator key for controlling navigation stack from outside.
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      onGenerateRoute: (settings) =>
          _TabRootRoute(builder: (context) => child, settings: settings),
    );
  }
}

/// Data model for destinations in Liquid Glass and Material navigation bars.
class _NavDestinationItem {
  const _NavDestinationItem({
    required this.icon,
    this.selectedIcon,
    required this.label,
  });

  final Widget icon;
  final Widget? selectedIcon;
  final String label;
}

/// Preview of NavigationBar items in AppShell.
@ComponentPreview(name: 'AppShell - NavigationBar')
Widget appShellNavBarPreview() {
  return Builder(
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return NavigationBar(
        selectedIndex: 0,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.library_music_outlined),
            selectedIcon: const Icon(Icons.library_music),
            label: l10n.navLibrary,
          ),
          NavigationDestination(
            icon: const Icon(Icons.search_outlined),
            selectedIcon: const Icon(Icons.search),
            label: l10n.navSearch,
          ),
          NavigationDestination(
            icon: const Icon(Icons.playlist_play_outlined),
            selectedIcon: const Icon(Icons.playlist_play),
            label: l10n.navPlaylists,
          ),
          NavigationDestination(
            icon: const Icon(Icons.cloud_outlined),
            selectedIcon: const Icon(Icons.cloud),
            label: l10n.navRemote,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.settings,
          ),
        ],
      );
    },
  );
}
