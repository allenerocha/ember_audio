// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'dart:math' as math;

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/fade_widget.dart';

import 'package:ember_audio/core/services/artwork_extractor.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/widgets/audio_visualizer.dart';
import 'package:ember_audio/features/player/presentation/widgets/lyrics_view.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart' hide RepeatMode;
import 'package:flutter_bloc/flutter_bloc.dart';

/// Hero surface for now-playing: artwork, visualizer, or lyrics.
class NowPlayingSurface extends StatefulWidget {
  /// Creates a now-playing surface.
  const NowPlayingSurface({super.key, required this.state});

  /// Current player view state.
  final PlayerViewState state;

  @override
  State<NowPlayingSurface> createState() => _NowPlayingSurfaceState();
}

class _NowPlayingSurfaceState extends State<NowPlayingSurface> {
  late PageController _verticalPageController;
  late PageController _horizontalPageController;
  late int _verticalPage;
  PlayerBloc? _playerBloc;

  /// Guards against feedback loops between [didUpdateWidget] jumpToPage
  /// and [_onHorizontalScrollEnd] dispatching next/previous events.
  bool _isProgrammaticJump = false;

  bool get _hasArtwork {
    final artwork = widget.state.currentTrack?.artworkPath;
    return artwork != null && artwork.isNotEmpty;
  }

  int get _verticalPageCount => _hasArtwork ? 5 : 3;

  int _getPageIndex() {
    if (widget.state.displayMode == .lyrics) {
      return 0;
    }
    if (_hasArtwork) {
      if (widget.state.displayMode == .artwork) {
        return 0;
      }
      return switch (widget.state.visualizerStyle) {
        .albumArtBars => 1,
        .bars => 2,
        .waveform => 3,
        .circular => 4,
      };
    } else {
      return switch (widget.state.visualizerStyle) {
        .bars || .albumArtBars => 0,
        .waveform => 1,
        .circular => 2,
      };
    }
  }

  int _getCurrentTrackIndex() {
    final queue = widget.state.queue;
    final currentTrack = widget.state.currentTrack;
    if (queue.isEmpty || currentTrack == null) return 0;
    final index = queue.indexWhere((t) => t.id == currentTrack.id);
    return index != -1 ? index : 0;
  }

  bool _isVisualizerPage(int index) {
    if (_hasArtwork) {
      return index >= 1;
    }
    return true;
  }

  VisualizerStyle _styleForPage(int index) {
    if (_hasArtwork) {
      return switch (index) {
        1 => VisualizerStyle.albumArtBars,
        2 => VisualizerStyle.bars,
        3 => VisualizerStyle.waveform,
        4 => VisualizerStyle.circular,
        _ => VisualizerStyle.albumArtBars,
      };
    }
    return switch (index) {
      0 => VisualizerStyle.bars,
      1 => VisualizerStyle.waveform,
      2 => VisualizerStyle.circular,
      _ => VisualizerStyle.bars,
    };
  }

  void _notifyViewportVisibility() {
    final bloc = _playerBloc;
    if (bloc == null) return;
    final visible =
        widget.state.displayMode == .visualizer &&
        _isVisualizerPage(_verticalPage);
    bloc.add(PlayerVisualizerViewportChanged(visible));
  }

  @override
  void initState() {
    super.initState();
    _verticalPage = _getPageIndex();
    _verticalPageController = PageController(initialPage: _verticalPage);
    _horizontalPageController = PageController(
      initialPage: _getCurrentTrackIndex(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _notifyViewportVisibility();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _playerBloc = context.read<PlayerBloc>();
  }

  @override
  void didUpdateWidget(covariant NowPlayingSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    final targetPage = _getPageIndex();
    if (_verticalPageController.hasClients) {
      final currentPage = _verticalPageController.page?.round();
      if (currentPage != targetPage) {
        _verticalPage = targetPage;
        _verticalPageController.jumpToPage(targetPage);
      }
    } else if (_verticalPage != targetPage) {
      _verticalPage = targetPage;
    }

    final targetTrackIndex = _getCurrentTrackIndex();
    if (_horizontalPageController.hasClients) {
      final currentTrackPage = _horizontalPageController.page?.round();
      if (currentTrackPage != targetTrackIndex) {
        _isProgrammaticJump = true;
        _horizontalPageController.jumpToPage(targetTrackIndex);
        _isProgrammaticJump = false;
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_verticalPageController.hasClients) {
        final current = _verticalPageController.page?.round();
        if (current != _verticalPage) {
          _verticalPageController.jumpToPage(_verticalPage);
        }
      }
    });

    if (oldWidget.state.displayMode != widget.state.displayMode ||
        oldWidget.state.visualizerStyle != widget.state.visualizerStyle) {
      _notifyViewportVisibility();
    }
  }

  @override
  void dispose() {
    _playerBloc?.add(const PlayerVisualizerViewportChanged(false));
    _verticalPageController.dispose();
    _horizontalPageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _verticalPage = index);
    final hasArtwork = _hasArtwork;
    final bloc = context.read<PlayerBloc>();

    if (hasArtwork) {
      if (index == 0) {
        bloc.add(const PlayerDisplayModeChanged(.artwork));
        bloc.add(const PlayerVisualizerViewportChanged(false));
      } else {
        bloc.add(const PlayerDisplayModeChanged(.visualizer));
        bloc.add(PlayerVisualizerChanged(_styleForPage(index)));
        bloc.add(const PlayerVisualizerViewportChanged(true));
      }
    } else {
      bloc.add(const PlayerDisplayModeChanged(.visualizer));
      bloc.add(PlayerVisualizerChanged(_styleForPage(index)));
      bloc.add(const PlayerVisualizerViewportChanged(true));
    }
  }

  /// Commits a track change once the horizontal swipe has fully settled.
  ///
  /// [PageView.onPageChanged] fires as soon as the drag crosses the halfway
  /// point, which would switch tracks while the user is merely peeking at a
  /// neighbor. Waiting for [ScrollEndNotification] means the track only
  /// changes after release, once the snap animation lands on a new page.
  ///
  /// Returns `false` so the notification continues to bubble.
  bool _onHorizontalScrollEnd(ScrollEndNotification notification) {
    // Ignore scroll ends from the nested vertical PageView.
    if (notification.depth != 0 || _isProgrammaticJump) return false;

    final settledPage = _horizontalPageController.page?.round();
    final currentIndex = _getCurrentTrackIndex();
    if (settledPage == null || settledPage == currentIndex) return false;

    final bloc = context.read<PlayerBloc>();
    if (settledPage > currentIndex) {
      bloc.add(const PlayerNextRequested());
    } else {
      bloc.add(const PlayerPreviousRequested());
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    Widget content;
    if (widget.state.displayMode == .lyrics) {
      content = LyricsView(
        state: widget.state,
        onDismiss: () {
          final targetMode = _hasArtwork
              ? NowPlayingDisplayMode.artwork
              : NowPlayingDisplayMode.visualizer;
          context.read<PlayerBloc>().add(PlayerDisplayModeChanged(targetMode));
          if (targetMode == NowPlayingDisplayMode.visualizer) {
            context.read<PlayerBloc>().add(
              const PlayerVisualizerViewportChanged(true),
            );
          } else {
            context.read<PlayerBloc>().add(
              const PlayerVisualizerViewportChanged(false),
            );
          }
        },
      );
    } else {
      final currentTrack = widget.state.currentTrack;
      final currentArtwork =
          currentTrack?.largeArtworkPath ?? currentTrack?.artworkPath;
      final l10n = Localizations.of<AppLocalizations>(
        context,
        AppLocalizations,
      );
      final customActions = <CustomSemanticsAction, VoidCallback>{};
      if (_hasArtwork) {
        if (_verticalPage == 0) {
          customActions[CustomSemanticsAction(
            label: l10n?.switchToVisualizer ?? 'Switch to visualizer',
          )] = () {
            if (_verticalPageController.hasClients) {
              _verticalPageController.jumpToPage(1);
            }
            _onPageChanged(1);
          };
        } else {
          customActions[CustomSemanticsAction(
            label: l10n?.switchToArtwork ?? 'Switch to artwork',
          )] = () {
            if (_verticalPageController.hasClients) {
              _verticalPageController.jumpToPage(0);
            }
            _onPageChanged(0);
          };
          if (_verticalPageCount > 2) {
            customActions[CustomSemanticsAction(
              label: l10n?.switchToVisualizer ?? 'Switch to visualizer',
            )] = () {
              final nextViz = _verticalPage + 1 < _verticalPageCount
                  ? _verticalPage + 1
                  : 1;
              if (_verticalPageController.hasClients) {
                _verticalPageController.jumpToPage(nextViz);
              }
              _onPageChanged(nextViz);
            };
          }
        }
      } else if (_verticalPageCount > 1) {
        customActions[CustomSemanticsAction(
          label: l10n?.switchToVisualizer ?? 'Switch to visualizer',
        )] = () {
          final nextPage = (_verticalPage + 1) % _verticalPageCount;
          if (_verticalPageController.hasClients) {
            _verticalPageController.jumpToPage(nextPage);
          }
          _onPageChanged(nextPage);
        };
      }

      content = Semantics(
        customSemanticsActions: customActions,
        child: PageView.builder(
          scrollDirection: Axis.vertical,
          controller: _verticalPageController,
          itemCount: _verticalPageCount,
          onPageChanged: _onPageChanged,
          itemBuilder: (context, index) {
            if (_hasArtwork && index == 0) {
              return _ArtworkPane(
                key: ValueKey('current_${currentTrack?.id}'),
                artworkPath: currentArtwork,
                track: currentTrack,
              );
            }

            // Only the currently visible visualizer page mounts an AudioVisualizer
            // and receives amplitude-driven paints. Neighbors stay inert placeholders
            // so swiping does not run multiple visualizers at once.
            final isActivePage = index == _verticalPage;
            final style = _styleForPage(index);
            final child = isActivePage
                ? BlocBuilder<PlayerBloc, PlayerViewState>(
                    buildWhen: (previous, current) =>
                        previous.amplitudes != current.amplitudes ||
                        previous.visualizerStyle != current.visualizerStyle,
                    builder: (context, playerState) {
                      final artForBars =
                          currentTrack?.mediumArtworkPath ??
                          currentTrack?.smallArtworkPath ??
                          currentArtwork;
                      return AudioVisualizer(
                        style: style,
                        amplitudes: playerState.amplitudes,
                        artworkPath: style == .albumArtBars ? artForBars : null,
                      );
                    },
                  )
                : const SizedBox.expand();

            return _wrapVisualizer(
              colorScheme,
              Padding(padding: const EdgeInsets.all(24), child: child),
            );
          },
        ),
      );
    }

    final queue = widget.state.queue;
    final currentIndex = _getCurrentTrackIndex();

    if (queue.isEmpty) {
      return content;
    }

    return NotificationListener<ScrollEndNotification>(
      onNotification: _onHorizontalScrollEnd,
      child: PageView.builder(
        controller: _horizontalPageController,
        itemCount: queue.length,
        findChildIndexCallback: (Key key) {
          final valueKey = key as ValueKey<String>?;
          if (valueKey != null) {
            final trackId = valueKey.value.startsWith('pane_')
                ? valueKey.value.substring(5)
                : valueKey.value.startsWith('page_')
                ? valueKey.value.substring(5)
                : valueKey.value;
            final index = queue.indexWhere((t) => t.id == trackId);
            return index != -1 ? index : null;
          }
          return null;
        },
        itemBuilder: (context, index) {
          final itemTrack = queue[index];
          Widget child;
          if (index == currentIndex) {
            child = content;
          } else {
            child = Center(
              child: _ArtworkPane(
                key: ValueKey('pane_${itemTrack.id}'),
                artworkPath:
                    itemTrack.largeArtworkPath ?? itemTrack.artworkPath,
                track: itemTrack,
              ),
            );
          }

          return Padding(
            key: ValueKey('page_${itemTrack.id}'),
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: child,
          );
        },
      ),
    );
  }

  Widget _wrapVisualizer(ColorScheme colorScheme, Widget visualizer) {
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: visualizer,
          ),
        ),
      ),
    );
  }
}

class _ArtworkPane extends StatefulWidget {
  const _ArtworkPane({super.key, this.artworkPath, this.track});

  final String? artworkPath;
  final Track? track;

  @override
  State<_ArtworkPane> createState() => _ArtworkPaneState();
}

class _ArtworkPaneState extends State<_ArtworkPane>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final AnimationController _flipController;
  late final Animation<double> _flipAnimation;

  String? _backArtworkPath;
  bool _showBack = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _flipAnimation = CurvedAnimation(
      parent: _flipController,
      curve: Curves.easeInOutCubic,
    );
    _backArtworkPath = ArtworkExtractor.getCachedBackArtwork(widget.track?.id);
    _resolveBackArtwork();
  }

  @override
  void didUpdateWidget(covariant _ArtworkPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.track?.id != widget.track?.id ||
        oldWidget.artworkPath != widget.artworkPath) {
      if (_showBack) {
        _showBack = false;
        _flipController.value = 0.0;
      }
      _backArtworkPath = ArtworkExtractor.getCachedBackArtwork(
        widget.track?.id,
      );
      _resolveBackArtwork();
    }
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  Future<void> _resolveBackArtwork() async {
    final track = widget.track;
    if (track == null) {
      if (mounted && _backArtworkPath != null) {
        setState(() => _backArtworkPath = null);
      }
      return;
    }

    final backPath = await ArtworkExtractor.resolveBackArtworkForTrack(
      track,
      frontArtworkPath: widget.artworkPath,
    );
    if (!mounted) return;
    if (_backArtworkPath != backPath) {
      setState(() {
        _backArtworkPath = backPath;
      });
    }
  }

  void _toggleFlip() {
    if (_backArtworkPath == null || _flipController.isAnimating) return;
    setState(() {
      _showBack = !_showBack;
    });
    if (_showBack) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
  }

  Widget _buildFlipBadge(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);

    final flipTooltip = _showBack
        ? (l10n?.showFrontCover ?? 'Show front cover')
        : (l10n?.showBackCover ?? 'Show back cover');
    return Tooltip(
      message: flipTooltip,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: kMinInteractiveDimension,
          minHeight: kMinInteractiveDimension,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _toggleFlip,
            child: Center(
              child: Material(
                color: colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.35,
                ),
                shape: const CircleBorder(),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Icon(
                    _showBack
                        ? Icons.flip_to_front_rounded
                        : Icons.flip_to_back_rounded,
                    size: 20,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage({
    required BuildContext context,
    required String? imagePath,
    required double artSize,
    required MediaQueryData mediaQuery,
    required bool isBack,
  }) {
    final rawPath = imagePath;
    final isNetworkUrl =
        rawPath != null &&
        (rawPath.startsWith('http://') || rawPath.startsWith('https://'));
    final coverPath = (!isNetworkUrl && rawPath != null)
        ? AppPathResolver.resolve(rawPath)
        : rawPath;

    final placeholder = Center(
      child: SizedBox(
        width: artSize,
        height: artSize,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            child: Icon(
              isBack ? Icons.album_outlined : Icons.album,
              size: (artSize * 0.35).clamp(32.0, 96.0),
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );

    if (coverPath == null || coverPath.isEmpty) {
      return placeholder;
    }

    if (isNetworkUrl) {
      return Center(
        child: SizedBox(
          width: artSize,
          height: artSize,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              coverPath,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              errorBuilder: (context, error, stackTrace) => placeholder,
            ),
          ),
        ),
      );
    }

    if (!File(coverPath).existsSync()) {
      return placeholder;
    }

    final targetPx = (artSize * mediaQuery.devicePixelRatio).round();

    return Center(
      child: SizedBox(
        width: artSize,
        height: artSize,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.file(
            File(coverPath),
            fit: BoxFit.cover,
            gaplessPlayback: true,
            excludeFromSemantics: true,
            cacheWidth: targetPx > 0 ? targetPx : null,
            cacheHeight: targetPx > 0 ? targetPx : null,
            errorBuilder: (context, error, stackTrace) {
              return ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                child: Icon(
                  Icons.broken_image_outlined,
                  size: (artSize * 0.3).clamp(24.0, 64.0),
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final mediaQuery = MediaQuery.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(constraints.maxWidth, constraints.maxHeight);
        final artSize = side.isFinite && side > 0
            ? side
            : (mediaQuery.size.shortestSide - 48.0);

        final frontWidget = _buildImage(
          context: context,
          imagePath: widget.artworkPath,
          artSize: artSize,
          mediaQuery: mediaQuery,
          isBack: false,
        );

        final hasBack =
            _backArtworkPath != null &&
            _backArtworkPath != widget.artworkPath &&
            (widget.artworkPath == null ||
                AppPathResolver.resolve(_backArtworkPath!) !=
                    AppPathResolver.resolve(widget.artworkPath!));

        final backWidget = hasBack
            ? _buildImage(
                context: context,
                imagePath: _backArtworkPath,
                artSize: artSize,
                mediaQuery: mediaQuery,
                isBack: true,
              )
            : const SizedBox.shrink();

        final cardFlip = AnimatedBuilder(
          animation: _flipAnimation,
          builder: (context, child) {
            final angle = _flipAnimation.value * math.pi;
            final isBackFacing = angle > (math.pi / 2);

            final currentWidget = (isBackFacing && hasBack)
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: backWidget,
                  )
                : frontWidget;

            if (angle == 0.0) {
              return currentWidget;
            }

            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(angle),
              child: currentWidget,
            );
          },
        );

        final l10n = Localizations.of<AppLocalizations>(
          context,
          AppLocalizations,
        );
        final flipLabel = _showBack
            ? (l10n?.showFrontCover ?? 'Show front cover')
            : (l10n?.showBackCover ?? 'Show back cover');

        return Center(
          child: SizedBox(
            width: artSize,
            height: artSize,
            child: Semantics(
              label: hasBack ? flipLabel : null,
              button: hasBack ? true : null,
              child: GestureDetector(
                onTap: hasBack ? _toggleFlip : null,
                behavior: HitTestBehavior.opaque,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    cardFlip,
                    if (hasBack)
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: FadeWidget(
                          key: ValueKey('${widget.track?.id}_$_showBack'),
                          resetKey: '${widget.track?.id}_$_showBack',
                          child: _buildFlipBadge(context),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Preview of NowPlayingSurface in artwork mode.
@ComponentPreview(name: 'NowPlayingSurface - Artwork Mode')
Widget nowPlayingSurfaceArtworkPreview() {
  final mockTrack = Track(
    id: 'track_1',
    title: 'Starboy',
    artist: 'The Weeknd',
    album: 'Starboy',
    durationMs: 230000,
    format: 'mp3',
    source: TrackSource.local,
    createdAt: DateTime.now(),
    path: '/path/to/starboy.mp3',
  );
  final mockState = PlayerViewState(
    currentTrack: mockTrack,
    displayMode: NowPlayingDisplayMode.artwork,
  );
  return SizedBox(
    height: 320,
    width: 320,
    child: NowPlayingSurface(state: mockState),
  );
}

/// Preview of NowPlayingSurface in visualizer mode.
@ComponentPreview(name: 'NowPlayingSurface - Visualizer Mode')
Widget nowPlayingSurfaceVisualizerPreview() {
  final mockTrack = Track(
    id: 'track_2',
    title: 'Blinding Lights',
    artist: 'The Weeknd',
    album: 'After Hours',
    durationMs: 200000,
    format: 'mp3',
    source: TrackSource.local,
    createdAt: DateTime.now(),
    path: '/path/to/blinding.mp3',
  );
  final mockState = PlayerViewState(
    currentTrack: mockTrack,
    displayMode: NowPlayingDisplayMode.visualizer,
  );
  return SizedBox(
    height: 320,
    width: 320,
    child: NowPlayingSurface(state: mockState),
  );
}
