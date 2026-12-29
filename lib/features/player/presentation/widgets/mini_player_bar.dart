// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'dart:math' as math;

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/widgets/adaptive_surface.dart';
import 'package:ember_audio/core/presentation/widgets/favorite_button.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/widgets/global_player_overlay.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    hide GlassButton, GlassButtonStyle;

/// Compact now-playing bar displayed above the navigation bar.
class MiniPlayerBar extends StatelessWidget {
  /// Creates a mini player bar.
  const MiniPlayerBar({
    super.key,
    this.useSafeArea = false,
    this.onTap,
    this.favoriteShowcaseKey,
  });

  /// Whether to include bottom safe area.
  final bool useSafeArea;

  /// Custom tap callback (prevents GoRouter lookup if provided).
  final VoidCallback? onTap;

  /// Optional showcase key for highlighting the favorite button.
  final GlobalKey? favoriteShowcaseKey;

  /// Computes the text-scale-aware height of the mini player bar so
  /// 2-line track/artist text never clips at 1.5x–2.0x text scales.
  static double heightFor(BuildContext context, {required bool isGlass}) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final base = isGlass ? 80.0 : 68.0;
    if (textScale <= 1.0) return base;
    return base + ((textScale - 1.0) * 32.0).ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayerViewState>(
      buildWhen: (previous, current) =>
          previous.currentTrack != current.currentTrack ||
          previous.isPlaying != current.isPlaying ||
          previous.isBuffering != current.isBuffering ||
          previous.queue != current.queue,
      builder: (context, state) {
        final track = state.currentTrack;
        if (track == null) {
          return const SizedBox.shrink();
        }

        final l10n = AppLocalizations.of(context);
        final isGlass = AdaptiveSurface.isGlassActive(context);
        final glassForeground = Theme.of(context).colorScheme.onSurface;
        final barHeight = heightFor(context, isGlass: isGlass);
        final barSemanticsLabel =
            '${l10n.nowPlaying}: ${track.title.isNotEmpty ? track.title : l10n.unknownTitle}, ${track.artist.isNotEmpty ? track.artist : l10n.unknownArtist}';

        if (isGlass) {
          return SizedBox(
            height: barHeight,
            child: GlassCard(
              useOwnLayer: true,
              quality: GlassQuality.premium,
              settings: const LiquidGlassSettings(
                thickness: 30,
                blur: 3,
                chromaticAberration: 0.3,
                lightIntensity: 0.6,
                refractiveIndex: 1.59,
                saturation: 0.7,
                ambientStrength: 1,
                lightAngle: 0.75 * math.pi,
                glassColor: Color(0x3DFFFFFF),
              ),
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              padding: EdgeInsets.zero,
              shape: const LiquidRoundedSuperellipse(borderRadius: 32),
              child: Semantics(
                label: barSemanticsLabel,
                child: InkWell(
                  onTap:
                      onTap ??
                      () {
                        final state = context
                            .findAncestorStateOfType<
                              GlobalPlayerOverlayState
                            >();
                        if (state != null) {
                          state.expand();
                        } else {
                          context.push('/now-playing');
                        }
                      },
                  child: SafeArea(
                    top: false,
                    bottom: useSafeArea,
                    child: Column(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const SizedBox(width: 12),
                              _ArtworkThumb(
                                path:
                                    track.smallArtworkPath ?? track.artworkPath,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _MiniPlayerTrackTitleSwiper(
                                  state: state,
                                ),
                              ),
                              favoriteShowcaseKey != null
                                  ? AppShowcase(
                                      showcaseKey: favoriteShowcaseKey!,
                                      title: l10n.favorite,
                                      description:
                                          l10n.showcaseMiniPlayerFavoriteDesc,
                                      child: FavoriteButton(
                                        key: const Key(
                                          'mini_player_favorite_button',
                                        ),
                                        size: 22.0,
                                        tooltip: track.isFavorite
                                            ? l10n.removeFromFavorites
                                            : l10n.addToFavorites,
                                        isFavorite: track.isFavorite,
                                        unselectedColor: glassForeground,
                                        onToggle: () {
                                          context.read<PlayerBloc>().add(
                                            PlayerTrackFavoriteToggled(
                                              track.id,
                                            ),
                                          );
                                        },
                                      ),
                                    )
                                  : FavoriteButton(
                                      key: const Key(
                                        'mini_player_favorite_button',
                                      ),
                                      size: 22.0,
                                      tooltip: track.isFavorite
                                          ? l10n.removeFromFavorites
                                          : l10n.addToFavorites,
                                      isFavorite: track.isFavorite,
                                      unselectedColor: glassForeground,
                                      onToggle: () {
                                        context.read<PlayerBloc>().add(
                                          PlayerTrackFavoriteToggled(track.id),
                                        );
                                      },
                                    ),
                              IconButton(
                                iconSize: 28.0,
                                tooltip: state.isPlaying
                                    ? l10n.pause
                                    : l10n.play,
                                onPressed: () {
                                  context.read<PlayerBloc>().add(
                                    const PlayerPlayPauseToggled(),
                                  );
                                },
                                icon: state.isBuffering
                                    ? SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          semanticsLabel: l10n.buffering,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                glassForeground,
                                              ),
                                        ),
                                      )
                                    : Icon(
                                        state.isPlaying
                                            ? Icons.pause
                                            : Icons.play_arrow,
                                        color: glassForeground,
                                      ),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                iconSize: 26.0,
                                tooltip: l10n.skipNext,
                                onPressed: () {
                                  context.read<PlayerBloc>().add(
                                    const PlayerNextRequested(),
                                  );
                                },
                                icon: Icon(
                                  Icons.skip_next,
                                  color: glassForeground,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        return SizedBox(
          height: barHeight,
          child: AdaptiveSurface(
            borderRadius: isGlass
                ? const BorderRadius.all(Radius.circular(32))
                : BorderRadius.zero,
            margin: isGlass
                ? const EdgeInsets.fromLTRB(16, 0, 16, 8)
                : EdgeInsets.zero,
            elevation: isGlass ? 6.0 : 0.0,
            child: Material(
              color: Colors.transparent,
              child: Semantics(
                label: barSemanticsLabel,
                child: InkWell(
                  onTap:
                      onTap ??
                      () {
                        final state = context
                            .findAncestorStateOfType<
                              GlobalPlayerOverlayState
                            >();
                        if (state != null) {
                          state.expand();
                        } else {
                          context.push('/now-playing');
                        }
                      },
                  child: SafeArea(
                    top: false,
                    bottom: useSafeArea,
                    child: Column(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const SizedBox(width: 12),
                              _ArtworkThumb(
                                path:
                                    track.smallArtworkPath ?? track.artworkPath,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _MiniPlayerTrackTitleSwiper(
                                  state: state,
                                ),
                              ),
                              favoriteShowcaseKey != null
                                  ? AppShowcase(
                                      showcaseKey: favoriteShowcaseKey!,
                                      title: l10n.favorite,
                                      description:
                                          l10n.showcaseMiniPlayerFavoriteDesc,
                                      child: FavoriteButton(
                                        key: const Key(
                                          'mini_player_favorite_button',
                                        ),
                                        size: 22.0,
                                        tooltip: track.isFavorite
                                            ? l10n.removeFromFavorites
                                            : l10n.addToFavorites,
                                        isFavorite: track.isFavorite,
                                        unselectedColor: isGlass
                                            ? Colors.white
                                            : null,
                                        onToggle: () {
                                          context.read<PlayerBloc>().add(
                                            PlayerTrackFavoriteToggled(
                                              track.id,
                                            ),
                                          );
                                        },
                                      ),
                                    )
                                  : FavoriteButton(
                                      key: const Key(
                                        'mini_player_favorite_button',
                                      ),
                                      size: 22.0,
                                      tooltip: track.isFavorite
                                          ? l10n.removeFromFavorites
                                          : l10n.addToFavorites,
                                      isFavorite: track.isFavorite,
                                      unselectedColor: isGlass
                                          ? Colors.white
                                          : null,
                                      onToggle: () {
                                        context.read<PlayerBloc>().add(
                                          PlayerTrackFavoriteToggled(track.id),
                                        );
                                      },
                                    ),
                              IconButton(
                                iconSize: 28.0,
                                tooltip: state.isPlaying
                                    ? l10n.pause
                                    : l10n.play,
                                onPressed: () {
                                  context.read<PlayerBloc>().add(
                                    const PlayerPlayPauseToggled(),
                                  );
                                },
                                icon: state.isBuffering
                                    ? SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          semanticsLabel: l10n.buffering,
                                          valueColor: isGlass
                                              ? const AlwaysStoppedAnimation<
                                                  Color
                                                >(Colors.white)
                                              : null,
                                        ),
                                      )
                                    : Icon(
                                        state.isPlaying
                                            ? Icons.pause
                                            : Icons.play_arrow,
                                        color: isGlass ? Colors.white : null,
                                      ),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                iconSize: 26.0,
                                tooltip: l10n.skipNext,
                                onPressed: () {
                                  context.read<PlayerBloc>().add(
                                    const PlayerNextRequested(),
                                  );
                                },
                                icon: Icon(
                                  Icons.skip_next,
                                  color: isGlass
                                      ? Colors.white.withValues(alpha: 0.85)
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ),
                        ),
                        if (!isGlass) ...[
                          const _MiniPlayerProgress(),
                          const Divider(height: 1),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Horizontal swiper for track title and artist in the miniplayer bar.
class _MiniPlayerTrackTitleSwiper extends StatefulWidget {
  /// Creates the title swiper.
  const _MiniPlayerTrackTitleSwiper({required this.state});

  /// Player state containing current track and queue.
  final PlayerViewState state;

  @override
  State<_MiniPlayerTrackTitleSwiper> createState() =>
      _MiniPlayerTrackTitleSwiperState();
}

class _MiniPlayerTrackTitleSwiperState
    extends State<_MiniPlayerTrackTitleSwiper> {
  late PageController _pageController;

  /// Guards against feedback loops between [didUpdateWidget] jumpToPage
  /// and [onPageChanged] dispatching next/previous events.
  bool _isProgrammaticJump = false;

  int _getCurrentTrackIndex() {
    final queue = widget.state.queue;
    final currentTrack = widget.state.currentTrack;
    if (queue.isEmpty || currentTrack == null) return 0;
    final index = queue.indexWhere((t) => t.id == currentTrack.id);
    return index != -1 ? index : 0;
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _getCurrentTrackIndex());
  }

  @override
  void didUpdateWidget(covariant _MiniPlayerTrackTitleSwiper oldWidget) {
    super.didUpdateWidget(oldWidget);
    final targetTrackIndex = _getCurrentTrackIndex();
    if (_pageController.hasClients) {
      final currentTrackPage = _pageController.page?.round();
      if (currentTrackPage != targetTrackIndex) {
        _isProgrammaticJump = true;
        _pageController.jumpToPage(targetTrackIndex);
        _isProgrammaticJump = false;
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final queue = widget.state.queue;
    final currentIndex = _getCurrentTrackIndex();
    final l10n = AppLocalizations.of(context);

    Widget buildTrackText(Track? track) {
      final titleText = track?.title.isNotEmpty == true
          ? track!.title
          : l10n.unknownTitle;
      final artistText = track?.artist.isNotEmpty == true
          ? track!.artist
          : l10n.unknownArtist;

      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  titleText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              if (track?.isExplicit == true) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.explicit,
                  size: 14,
                  semanticLabel: l10n.explicitContent,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ],
            ],
          ),
          Row(
            children: [
              Flexible(
                child: Text(
                  artistText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              if (track != null && !track.isPodcast) ...[
                ExcludeSemantics(
                  child: Text(
                    ' • ',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Tooltip(
                  message: track.qualityTooltip,
                  child: track.isHighQuality
                      ? Icon(
                          Icons.high_quality,
                          size: 14,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        )
                      : SvgPicture.asset(
                          AppAssets.highQualityOff,
                          width: 14,
                          height: 14,
                          colorFilter: ColorFilter.mode(
                            Theme.of(context).colorScheme.onSurfaceVariant,
                            BlendMode.srcIn,
                          ),
                        ),
                ),
              ],
            ],
          ),
        ],
      );
    }

    final Widget content;
    if (queue.isEmpty) {
      content = buildTrackText(widget.state.currentTrack);
    } else {
      content = PageView.builder(
        controller: _pageController,
        itemCount: queue.length,
        onPageChanged: (index) {
          // Skip events triggered by programmatic jumpToPage to prevent
          // a feedback loop: swipe → next → didUpdateWidget → jumpToPage → next…
          if (_isProgrammaticJump) return;
          if (index != currentIndex) {
            if (index > currentIndex) {
              context.read<PlayerBloc>().add(const PlayerNextRequested());
            } else {
              context.read<PlayerBloc>().add(const PlayerPreviousRequested());
            }
          }
        },
        itemBuilder: (context, index) {
          final track =
              (index == currentIndex && widget.state.currentTrack != null)
              ? widget.state.currentTrack!
              : queue[index];
          return buildTrackText(track);
        },
      );
    }

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.6,
      child: content,
    );
  }
}

class _MiniPlayerProgress extends StatelessWidget {
  const _MiniPlayerProgress();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayerViewState>(
      buildWhen: (previous, current) =>
          previous.position != current.position ||
          previous.bufferedPosition != current.bufferedPosition ||
          previous.duration != current.duration,
      builder: (context, state) {
        final duration = state.duration.inMilliseconds;
        final position = state.position.inMilliseconds;
        final buffered = state.bufferedPosition.inMilliseconds;
        final progress = (duration > 0)
            ? (position / duration).clamp(0.0, 1.0)
            : 0.0;
        final bufferProgress = (duration > 0)
            ? (buffered / duration).clamp(0.0, 1.0)
            : 0.0;

        return SizedBox(
          height: 3,
          child: Stack(
            children: [
              LinearProgressIndicator(
                value: bufferProgress,
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.35),
              ),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.transparent,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ArtworkThumb extends StatelessWidget {
  const _ArtworkThumb({this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final rawPath = path;
    final isNetworkUrl =
        rawPath != null &&
        (rawPath.startsWith('http://') || rawPath.startsWith('https://'));

    if (isNetworkUrl) {
      return Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.15),
            width: 0.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9.5),
          child: Image.network(
            rawPath,
            width: 44,
            height: 44,
            cacheWidth: 132,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => _fallback(colorScheme),
          ),
        ),
      );
    }

    final artwork = rawPath != null ? AppPathResolver.resolve(rawPath) : null;
    if (artwork != null && artwork.isNotEmpty && File(artwork).existsSync()) {
      return Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.15),
            width: 0.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9.5),
          child: Image.file(
            File(artwork),
            width: 44,
            height: 44,
            cacheWidth: 132,
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
        ),
      );
    }

    return _fallback(colorScheme);
  }

  Widget _fallback(ColorScheme colorScheme) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
          width: 0.5,
        ),
      ),
      child: Icon(
        Icons.music_note,
        color: colorScheme.onPrimaryContainer,
        size: 24,
      ),
    );
  }
}

/// Placeholder spacing for mini player in landscape layout.
class MiniPlayerSpacer extends StatelessWidget {
  /// Creates the spacer.
  const MiniPlayerSpacer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayerViewState>(
      buildWhen: (previous, current) =>
          (previous.currentTrack == null) != (current.currentTrack == null),
      builder: (context, state) {
        if (state.currentTrack == null) {
          return const SizedBox.shrink();
        }
        final isGlass = AdaptiveSurface.isGlassActive(context);
        return SizedBox(height: isGlass ? 80.0 : 68.0);
      },
    );
  }
}
