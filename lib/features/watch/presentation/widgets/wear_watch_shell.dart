// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Wear OS and smartwatch companion shell.
///
/// Designed in accordance with Google's Wear OS Media and Design Recommendations
/// (developer.android.com/design/ui/wear) and maintaining visual parity with the
/// Apple Watch companion app.
class WearWatchShell extends StatelessWidget {
  /// Creates the watch shell.
  const WearWatchShell({super.key});

  static const Color _emberOrange = Color(0xFFF97316);
  static const Color _bgDark = Color(0xFF0F172A);
  static const Color _textSecondary = Color(0xFF94A3B8);
  static const Color _textTertiary = Color(0xFF94A3B8);

  String _formatDuration(Duration duration) {
    final totalSeconds = duration.inSeconds;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    return Scaffold(
      backgroundColor: _bgDark,
      body: BlocBuilder<PlayerBloc, PlayerViewState>(
        builder: (context, playerState) {
          final track = playerState.currentTrack;
          final isPlaying = playerState.isPlaying;
          final position = playerState.position;
          final duration = playerState.duration;

          final progress = (duration.inMilliseconds > 0)
              ? (position.inMilliseconds / duration.inMilliseconds).clamp(
                  0.0,
                  1.0,
                )
              : 0.0;

          return SizedBox.expand(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Header: Flame icon + EMBER branding + Active playback dot
                      _WatchHeader(isPlaying: isPlaying),

                      const SizedBox(height: 6.0),

                      // Track & Artist Info with circular safe margins
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              track?.title.isNotEmpty == true
                                  ? track!.title
                                  : (l10n?.noTrackPlaying ??
                                        'No Track Playing'),
                              style: const TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                height: 1.2,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 2.0),
                            Text(
                              track?.artist.isNotEmpty == true
                                  ? track!.artist
                                  : 'Ember Audio',
                              style: const TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w500,
                                color: _textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      // Progress Bar & Duration
                      if (track != null && duration.inMilliseconds > 0) ...[
                        const SizedBox(height: 6.0),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(2.0),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 4.0,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        _emberOrange,
                                      ),
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.15,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 3.0),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatDuration(position),
                                    style: const TextStyle(
                                      fontSize: 9.0,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: 'monospace',
                                      color: _textTertiary,
                                    ),
                                  ),
                                  Text(
                                    _formatDuration(duration),
                                    style: const TextStyle(
                                      fontSize: 9.0,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: 'monospace',
                                      color: _textTertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 8.0),
                      ],

                      const SizedBox(height: 8.0),

                      // Playback Controls Row: Symmetrically centered
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Previous Button
                          _WatchIconButton(
                            size: 38.0,
                            hitTargetSize: 48.0,
                            iconSize: 20.0,
                            icon: Icons.skip_previous_rounded,
                            semanticLabel: l10n?.skipPrevious ?? 'Previous',
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              context.read<PlayerBloc>().add(
                                const PlayerPreviousRequested(),
                              );
                            },
                          ),

                          const SizedBox(width: 8.0),

                          // Play / Pause Hero Button (Gradient Circle)
                          _WatchPlayPauseButton(
                            size: 50.0,
                            iconSize: 26.0,
                            isPlaying: isPlaying,
                            semanticLabel: isPlaying
                                ? (l10n?.pause ?? 'Pause')
                                : (l10n?.play ?? 'Play'),
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              if (track != null) {
                                context.read<PlayerBloc>().add(
                                  const PlayerPlayPauseToggled(),
                                );
                              } else {
                                final libraryState = context
                                    .read<LibraryBloc>()
                                    .state;
                                final tracks = libraryState.tracks;
                                if (tracks.isNotEmpty) {
                                  context.read<PlayerBloc>().add(
                                    PlayerPlayTracks(tracks, startIndex: 0),
                                  );
                                }
                              }
                            },
                          ),

                          const SizedBox(width: 8.0),

                          // Next Button
                          _WatchIconButton(
                            size: 38.0,
                            hitTargetSize: 48.0,
                            iconSize: 20.0,
                            icon: Icons.skip_next_rounded,
                            semanticLabel: l10n?.skipNext ?? 'Next',
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              context.read<PlayerBloc>().add(
                                const PlayerNextRequested(),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WatchHeader extends StatelessWidget {
  const _WatchHeader({required this.isPlaying});

  final bool isPlaying;

  @override
  Widget build(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final statusLabel = isPlaying
        ? (l10n?.playbackStatusPlaying ?? 'Playing')
        : (l10n?.playbackStatusPaused ?? 'Paused');

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const ExcludeSemantics(
          child: Icon(
            Icons.local_fire_department_rounded,
            size: 14.0,
            color: Color(0xFFF97316),
          ),
        ),
        const SizedBox(width: 4.0),
        const Text(
          'EMBER',
          style: TextStyle(
            fontSize: 10.0,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
            color: Colors.white70,
          ),
        ),
        const SizedBox(width: 4.0),
        Semantics(
          label: statusLabel,
          child: Icon(
            isPlaying
                ? Icons.graphic_eq_rounded
                : Icons.pause_circle_outline_rounded,
            size: 14.0,
            color: isPlaying
                ? const Color(0xFF4ADE80)
                : const Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }
}

class _WatchIconButton extends StatelessWidget {
  const _WatchIconButton({
    required this.size,
    this.hitTargetSize = 48.0,
    required this.iconSize,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  final double size;
  final double hitTargetSize;
  final double iconSize;
  final IconData icon;
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: SizedBox(
        width: hitTargetSize,
        height: hitTargetSize,
        child: Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Center(
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: ExcludeSemantics(
                    child: Icon(icon, size: iconSize, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WatchPlayPauseButton extends StatelessWidget {
  const _WatchPlayPauseButton({
    required this.size,
    required this.iconSize,
    required this.isPlaying,
    required this.semanticLabel,
    required this.onPressed,
  });

  final double size;
  final double iconSize;
  final bool isPlaying;
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFFF97316), Color(0xFFEF4444)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF97316).withValues(alpha: 0.4),
              blurRadius: 8.0,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Center(
              child: ExcludeSemantics(
                child: Transform.translate(
                  // Optical alignment: right-pointing play triangle shifted by +1.5dp to appear dead center
                  offset: Offset(isPlaying ? 0.0 : 1.5, 0.0),
                  child: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: iconSize,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
