// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/navigation/app_router.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/adaptive_surface.dart';
import 'package:ember_audio/core/services/share_intent_service.dart';
import 'package:ember_audio/core/utils/device_form_factor.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/pages/lrc_track_picker_page.dart';
import 'package:ember_audio/features/player/presentation/pages/now_playing_page.dart';
import 'package:ember_audio/features/player/presentation/widgets/mini_player_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GlobalPlayerOverlay extends StatefulWidget {
  const GlobalPlayerOverlay({super.key, required this.child});
  final Widget child;

  @override
  State<GlobalPlayerOverlay> createState() => GlobalPlayerOverlayState();
}

class GlobalPlayerOverlayState extends State<GlobalPlayerOverlay>
    with SingleTickerProviderStateMixin {
  final GlobalKey<NavigatorState> _overlayNavigatorKey =
      GlobalKey<NavigatorState>();
  final GlobalKey _miniPlayerFavoriteKey = GlobalKey();
  late final AnimationController _controller;
  double _dragStart = 0.0;
  StreamSubscription<String>? _lrcSub;
  bool _isLrcPickerOpen = false;

  void expand() {
    if (mounted) {
      _controller.forward();
    }
  }

  void collapse() {
    if (mounted) {
      _controller.reverse();
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    appRouter.routerDelegate.addListener(_onRouteChanged);
    appNavigatorObserver.canPopNotifier.addListener(_onRouteChanged);
    _lrcSub = getIt<ShareIntentService>().pendingLrcFileStream.listen(
      _onLrcFileReceived,
    );
  }

  @override
  void dispose() {
    _lrcSub?.cancel();
    appRouter.routerDelegate.removeListener(_onRouteChanged);
    appNavigatorObserver.canPopNotifier.removeListener(_onRouteChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onLrcFileReceived(String lrcPath) {
    if (!mounted || _isLrcPickerOpen) return;
    final navigator = rootNavigatorKey.currentState;
    if (navigator == null) return;

    _isLrcPickerOpen = true;
    navigator
        .push<void>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => LrcTrackPickerPage(lrcFilePath: lrcPath),
          ),
        )
        .whenComplete(() => _isLrcPickerOpen = false);
  }

  void _onRouteChanged() {
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {});
        }
      });
    }
  }

  void _handleVerticalDragStart(DragStartDetails details) {
    _dragStart = details.globalPosition.dy;
  }

  void _handleVerticalDragUpdate(
    BuildContext context,
    DragUpdateDetails details,
  ) {
    final mediaQuery = MediaQuery.of(context);
    final isLandscape = mediaQuery.orientation == Orientation.landscape;
    final isGlass = AdaptiveSurface.isGlassActive(context);
    final collapsedHeight = MiniPlayerBar.heightFor(context, isGlass: isGlass);
    final bottomOffset = isLandscape
        ? mediaQuery.padding.bottom
        : (isGlass
              ? ((mediaQuery.padding.bottom > 0 ? 20.0 : 12.0) + 64.0)
              : (80.0 + mediaQuery.padding.bottom));
    final expandedHeight = mediaQuery.size.height;
    final heightRange = expandedHeight - collapsedHeight - bottomOffset;

    if (heightRange <= 0) return;
    final delta =
        details.primaryDelta ?? (details.globalPosition.dy - _dragStart);
    _dragStart = details.globalPosition.dy;
    _controller.value = (_controller.value - delta / heightRange).clamp(
      0.0,
      1.0,
    );
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity < -300) {
      _controller.forward();
    } else if (velocity > 300) {
      _controller.reverse();
    } else if (_controller.value > 0.5) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _handleVerticalDragCancel() {
    if (_controller.value > 0.5) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: _overlayNavigatorKey,
      onGenerateRoute: (settings) => PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => PopScope(
          canPop: _controller.value == 0.0,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && _controller.value > 0.0) {
              _controller.reverse();
            }
          },
          child: FocusTraversalGroup(
            policy: OrderedTraversalPolicy(),
            child: Stack(
              children: [
                Positioned.fill(
                  child: FocusTraversalOrder(
                    order: const NumericFocusOrder(1),
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        final isExpanded = _controller.value > 0.0;
                        return ExcludeSemantics(
                          excluding: isExpanded,
                          child: ExcludeFocus(
                            excluding: isExpanded,
                            child: child!,
                          ),
                        );
                      },
                      child: _OverlayChild(overlayState: this),
                    ),
                  ),
                ),
                BlocBuilder<PlayerBloc, PlayerViewState>(
                  buildWhen: (previous, current) =>
                      previous.currentTrack?.id != current.currentTrack?.id ||
                      previous.isPlaying != current.isPlaying ||
                      !identical(previous.queue, current.queue) ||
                      (previous.currentTrack == null) !=
                          (current.currentTrack == null),
                  builder: (context, playerState) {
                    final track = playerState.currentTrack;
                    final location =
                        appRouter.routerDelegate.currentConfiguration.uri.path;
                    final onSplash = location == AppRoutes.splash;
                    if (track == null ||
                        onSplash ||
                        DeviceFormFactor.isWatch(context)) {
                      return const SizedBox.shrink();
                    }

                    final miniPlayerContent = AppShowcaseWrapper(
                      pageKey: AppShowcaseKeys.miniPlayer,
                      showcaseKeys: [_miniPlayerFavoriteKey],
                      autoStart: _controller.value == 0.0,
                      delay: const Duration(milliseconds: 600),
                      builder: (showcaseContext) => GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onVerticalDragStart: _handleVerticalDragStart,
                        onVerticalDragUpdate: (d) =>
                            _handleVerticalDragUpdate(context, d),
                        onVerticalDragEnd: _handleVerticalDragEnd,
                        onVerticalDragCancel: _handleVerticalDragCancel,
                        onTap: () => _controller.forward(),
                        child: MiniPlayerBar(
                          favoriteShowcaseKey: _miniPlayerFavoriteKey,
                          useSafeArea: false,
                          onTap: () => _controller.forward(),
                        ),
                      ),
                    );

                    final nowPlayingContent = NowPlayingPage(
                      playerRepository: getIt<PlayerRepository>(),
                      onCollapse: () => _controller.reverse(),
                      autoStartShowcase: true,
                      onDragStart: _handleVerticalDragStart,
                      onDragUpdate: (d) =>
                          _handleVerticalDragUpdate(context, d),
                      onDragEnd: _handleVerticalDragEnd,
                      onDragCancel: _handleVerticalDragCancel,
                    );

                    return AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        final mediaQuery = MediaQuery.of(context);
                        final isLandscape =
                            mediaQuery.orientation == Orientation.landscape;
                        final isGlass = AdaptiveSurface.isGlassActive(context);
                        final collapsedHeight = MiniPlayerBar.heightFor(
                          context,
                          isGlass: isGlass,
                        );
                        final screenHeight = mediaQuery.size.height;
                        final bottomPadding = mediaQuery.padding.bottom;
                        final leftPadding = mediaQuery.padding.left;

                        final value = _controller.value;

                        final double currentBottom;
                        final double currentLeft;
                        final double currentHeight =
                            collapsedHeight +
                            value * (screenHeight - collapsedHeight);

                        if (isLandscape) {
                          final navRailWidth = isGlass ? 92.0 : 80.0;
                          currentLeft =
                              (leftPadding + navRailWidth) * (1.0 - value);
                          currentBottom = bottomPadding * (1.0 - value);
                        } else {
                          final navBarOffset = isGlass
                              ? ((bottomPadding > 0 ? 20.0 : 12.0) + 64.0)
                              : (80.0 + bottomPadding);
                          currentLeft = 0.0;
                          currentBottom = navBarOffset * (1.0 - value);
                        }

                        final surfaceColor = Theme.of(
                          context,
                        ).colorScheme.surface;
                        final overlayColor = isGlass
                            ? surfaceColor.withValues(
                                alpha: (value * 1.5).clamp(0.0, 1.0),
                              )
                            : surfaceColor;
                        final overlayElevation = isGlass ? (value * 8.0) : 8.0;

                        return Positioned(
                          left: currentLeft,
                          right: 0,
                          bottom: currentBottom,
                          height: currentHeight,
                          child: FocusTraversalOrder(
                            order: const NumericFocusOrder(2),
                            child: Material(
                              elevation: overlayElevation,
                              clipBehavior: isGlass && value == 0.0
                                  ? Clip.none
                                  : Clip.antiAlias,
                              color: overlayColor,
                              child: Stack(
                                children: [
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    top: 0,
                                    height: collapsedHeight,
                                    child: Offstage(
                                      offstage: value > 0.0,
                                      child: ExcludeSemantics(
                                        excluding: value > 0.0,
                                        child: ExcludeFocus(
                                          excluding: value > 0.0,
                                          child: Builder(
                                            builder: (context) {
                                              final miniPlayerOpacity =
                                                  (1.0 - value * 3.0).clamp(
                                                    0.0,
                                                    1.0,
                                                  );
                                              return Opacity(
                                                opacity: miniPlayerOpacity,
                                                child: IgnorePointer(
                                                  ignoring: value > 0.0,
                                                  child: miniPlayerContent,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned.fill(
                                    child: Offstage(
                                      offstage: value == 0.0,
                                      child: TickerMode(
                                        enabled: value > 0.0,
                                        child: Builder(
                                          builder: (context) {
                                            final nowPlayingOpacity =
                                                (value * 1.25).clamp(0.0, 1.0);
                                            return Opacity(
                                              opacity: nowPlayingOpacity,
                                              child: IgnorePointer(
                                                ignoring: value == 0.0,
                                                child: nowPlayingContent,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }
}

class _OverlayChild extends StatelessWidget {
  const _OverlayChild({required this.overlayState});
  final GlobalPlayerOverlayState overlayState;

  @override
  Widget build(BuildContext context) {
    return overlayState.widget.child;
  }
}

/// Preview of mini player bar in global player overlay.
@ComponentPreview(name: 'GlobalPlayerOverlay - Mini Player Bar')
Widget miniPlayerBarPreview() {
  return Material(
    elevation: 8,
    color: Colors.black87,
    child: Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.deepOrange,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.music_note, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Mini Player Track Title',
                  style: TextStyle(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Artist Name',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                  maxLines: 1,
                ),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.play_arrow), onPressed: () {}),
          IconButton(icon: const Icon(Icons.skip_next), onPressed: () {}),
        ],
      ),
    ),
  );
}
