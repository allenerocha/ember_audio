// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:math' as math;

import 'package:ember_audio/core/domain/lyric.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Interactive glassmorphic lyrics pane for Now Playing surface.
///
/// Supports auto-scrolling synced lyrics and scrub-on-release seeking.
class LyricsView extends StatefulWidget {
  /// Creates a [LyricsView] pane.
  const LyricsView({super.key, required this.state, required this.onDismiss});

  /// Current player view state.
  final PlayerViewState state;

  /// Callback when user taps top close button or empty dismiss trigger.
  final VoidCallback onDismiss;

  @override
  State<LyricsView> createState() => _LyricsViewState();
}

class _LyricsViewState extends State<LyricsView> {
  late final ScrollController _scrollController;

  /// Base height allocated per lyric line item at 1.0x text scale.
  static const double _kItemHeight = 72.0;

  double _scaledItemHeight(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(
      context,
    ).scale(1.0).clamp(1.0, 2.5);
    return (_kItemHeight * textScale).ceilToDouble();
  }

  bool _isUserScrolling = false;
  Timer? _dragIdleTimer;

  int _lastActiveIndex = -1;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    if (widget.state.lyrics == null && !widget.state.isLoadingLyrics) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<PlayerBloc>().add(const PlayerLyricsRequested());
        }
      });
    }
  }

  @override
  void dispose() {
    _dragIdleTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant LyricsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.lyrics != widget.state.lyrics) {
      _lastActiveIndex = -1;
    }
    if (widget.state.lyrics == null &&
        !widget.state.isLoadingLyrics &&
        oldWidget.state.currentTrack?.id != widget.state.currentTrack?.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<PlayerBloc>().add(const PlayerLyricsRequested());
        }
      });
    }
  }

  int _getActiveLineIndex(Lyrics lyrics, Duration position) {
    if (!lyrics.isSynced || lyrics.lines.isEmpty) return -1;

    int active = -1;
    for (int i = 0; i < lyrics.lines.length; i++) {
      final lineTs = lyrics.lines[i].timestamp;
      if (lineTs != null && lineTs <= position) {
        active = i;
      } else if (lineTs != null && lineTs > position) {
        break;
      }
    }
    return active;
  }

  void _scrollToActiveLine(int index, double itemHeight) {
    if (index < 0 || !_scrollController.hasClients) return;

    final targetOffset = (index * itemHeight).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );

    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> _pickLrcFile(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['lrc', 'txt'],
      );
      if (result != null && result.files.single.path != null) {
        if (context.mounted) {
          context.read<PlayerBloc>().add(
            PlayerLyricsFileSelected(result.files.single.path!),
          );
        }
      }
    } catch (_) {
      // Handled gracefully via BLoC error state if file access fails
    }
  }

  void _handleScrollRelease(Lyrics lyrics, double itemHeight) {
    if (!lyrics.isSynced ||
        lyrics.lines.isEmpty ||
        !_scrollController.hasClients) {
      return;
    }

    final targetIndex = (_scrollController.offset / itemHeight).round().clamp(
      0,
      lyrics.lines.length - 1,
    );

    final targetLine = lyrics.lines[targetIndex];
    if (targetLine.timestamp != null) {
      context.read<PlayerBloc>().add(PlayerSeeked(targetLine.timestamp!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayerViewState>(
      buildWhen: (previous, current) =>
          previous.position != current.position ||
          previous.lyrics != current.lyrics,
      builder: (context, liveState) {
        final effectiveState = liveState.lyrics != null
            ? liveState
            : widget.state;
        return _buildLyricsPane(context, effectiveState);
      },
    );
  }

  Widget _buildLyricsPane(BuildContext context, PlayerViewState liveState) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final lyrics = liveState.lyrics;
    final activeIndex = lyrics != null
        ? _getActiveLineIndex(lyrics, liveState.position)
        : -1;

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
            child: LayoutBuilder(
              builder: (context, constraints) {
                final viewportHeight = constraints.maxHeight;
                final itemHeight = _scaledItemHeight(context);

                // Auto-scroll when active line changes and user is not scrolling
                if (lyrics != null &&
                    lyrics.isSynced &&
                    !_isUserScrolling &&
                    activeIndex != -1 &&
                    activeIndex != _lastActiveIndex) {
                  _lastActiveIndex = activeIndex;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _scrollToActiveLine(activeIndex, itemHeight);
                  });
                }

                return Column(
                  children: [
                    // Top Header Bar
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back),
                            tooltip: l10n.backToPlayer,
                            onPressed: widget.onDismiss,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.lyrics,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          if (lyrics != null && !lyrics.isEmpty) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: lyrics.isSynced
                                    ? colorScheme.primaryContainer
                                    : colorScheme.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                lyrics.isSynced
                                    ? l10n.lyricsSynced
                                    : l10n.lyricsUnsynced,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: lyrics.isSynced
                                          ? colorScheme.onPrimaryContainer
                                          : colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.file_open_outlined),
                            tooltip: l10n.selectLrcFile,
                            onPressed: () => _pickLrcFile(context),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),

                    // Content Area
                    Expanded(
                      child: widget.state.isLoadingLyrics
                          ? const Center(child: CircularProgressIndicator())
                          : (lyrics == null || lyrics.isEmpty)
                          ? _buildEmptyState(context, colorScheme)
                          : NotificationListener<ScrollNotification>(
                              onNotification: (notification) {
                                if (notification is ScrollStartNotification) {
                                  if (notification.dragDetails != null) {
                                    _isUserScrolling = true;
                                    _dragIdleTimer?.cancel();
                                  }
                                } else if (notification
                                    is UserScrollNotification) {
                                  if (notification.direction !=
                                      ScrollDirection.idle) {
                                    _isUserScrolling = true;
                                    _dragIdleTimer?.cancel();
                                  }
                                } else if (notification
                                    is ScrollEndNotification) {
                                  if (_isUserScrolling) {
                                    _dragIdleTimer?.cancel();
                                    _dragIdleTimer = Timer(
                                      const Duration(milliseconds: 150),
                                      () {
                                        if (mounted) {
                                          _handleScrollRelease(
                                            lyrics,
                                            itemHeight,
                                          );
                                          setState(() {
                                            _isUserScrolling = false;
                                          });
                                        }
                                      },
                                    );
                                  }
                                }
                                return false;
                              },
                              child: ListView.builder(
                                controller: _scrollController,
                                itemExtent: itemHeight,
                                padding: EdgeInsets.symmetric(
                                  vertical: math.max(
                                    0.0,
                                    (viewportHeight - itemHeight) / 2,
                                  ),
                                  horizontal: 16,
                                ),
                                itemCount: lyrics.lines.length,
                                itemBuilder: (context, index) {
                                  final line = lyrics.lines[index];
                                  final isActive = index == activeIndex;

                                  return Semantics(
                                    selected: isActive,
                                    child: Container(
                                      height: itemHeight,
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(8),
                                        onTap:
                                            (lyrics.isSynced &&
                                                line.timestamp != null)
                                            ? () {
                                                context.read<PlayerBloc>().add(
                                                  PlayerSeeked(line.timestamp!),
                                                );
                                              }
                                            : null,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 4,
                                          ),
                                          child: Text(
                                            line.text,
                                            textAlign: TextAlign.center,
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: isActive ? 18 : 15,
                                              height: 1.2,
                                              fontWeight: isActive
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                              color: isActive
                                                  ? colorScheme.primary
                                                  : colorScheme
                                                        .onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, ColorScheme colorScheme) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lyrics_outlined,
              size: 48,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.noLyricsFound,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.file_open_outlined, size: 18),
              label: Text(l10n.selectLrcFile),
              onPressed: () => _pickLrcFile(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// Preview of LyricsView pane.
@ComponentPreview(name: 'LyricsView - Synced Lyrics')
Widget lyricsViewPreview() {
  const syncedLyrics = Lyrics(
    lines: [
      LyricLine(
        timestamp: Duration(seconds: 5),
        text: 'First line of the lyrics',
      ),
      LyricLine(
        timestamp: Duration(seconds: 12),
        text: 'Second line of the lyrics',
      ),
      LyricLine(
        timestamp: Duration(seconds: 20),
        text: 'Chorus starts here...',
      ),
    ],
  );
  final mockState = PlayerViewState(
    lyrics: syncedLyrics,
    position: const Duration(seconds: 13),
  );
  return SizedBox(
    height: 400,
    width: 340,
    child: LyricsView(state: mockState, onDismiss: () {}),
  );
}
