// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:math' as math;

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/lyric.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/features/library/domain/repositories/lyrics_repository.dart';
import 'package:ember_audio/features/player/data/playback_audio_analyzer.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/remote/domain/repositories/remote_repository.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:media_kit/media_kit.dart' hide Track;

/// A single item entry in the manual lyrics editor.
class ManualLyricItem {
  /// Creates a [ManualLyricItem].
  ManualLyricItem({String timeTag = '', String text = ''})
    : timeController = TextEditingController(text: timeTag),
      textController = TextEditingController(text: text),
      timeFocusNode = FocusNode(),
      textFocusNode = FocusNode();

  /// Controller for LRC timestamp tag (e.g. `[00:12.34]`).
  final TextEditingController timeController;

  /// Controller for lyric line text.
  final TextEditingController textController;

  /// Focus node for time field.
  final FocusNode timeFocusNode;

  /// Focus node for text field.
  final FocusNode textFocusNode;

  /// Disposes controllers and focus nodes.
  void dispose() {
    timeController.dispose();
    textController.dispose();
    timeFocusNode.dispose();
    textFocusNode.dispose();
  }
}

/// Full screen manual lyrics editor with waveform scrubbing and multi-line paste splitting.
class ManualLyricsEditorPage extends StatefulWidget {
  /// Creates a [ManualLyricsEditorPage].
  const ManualLyricsEditorPage({super.key, required this.track});

  /// Target track to edit lyrics for.
  final Track track;

  @override
  State<ManualLyricsEditorPage> createState() => _ManualLyricsEditorPageState();
}

class _ManualLyricsEditorPageState extends State<ManualLyricsEditorPage> {
  late final Player _player;
  late final PlaybackAudioAnalyzer _analyzer;

  final List<ManualLyricItem> _items = [];
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration>? _durationSub;
  StreamSubscription<bool>? _playingSub;

  final GlobalKey _lyricsWaveformKey = GlobalKey();
  final GlobalKey _lyricsLinesKey = GlobalKey();
  final GlobalKey _lyricsSaveKey = GlobalKey();

  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;
  bool _isPlaying = false;
  bool _isLoading = true;
  int? _focusedItemIndex;

  @override
  void initState() {
    super.initState();
    _player = Player();
    _analyzer = PlaybackAudioAnalyzer();

    _initAudioAndLyrics();
  }

  Future<void> _initAudioAndLyrics() async {
    _positionSub = _player.stream.position.listen((pos) {
      if (mounted) {
        setState(() {
          _currentPosition = pos;
          if (_focusedItemIndex != null && _focusedItemIndex! < _items.length) {
            final activeItem = _items[_focusedItemIndex!];
            if (activeItem.timeFocusNode.hasFocus ||
                activeItem.textFocusNode.hasFocus) {
              activeItem.timeController.text = _formatDurationToTag(pos);
            }
          }
        });
      }
    });

    _durationSub = _player.stream.duration.listen((dur) {
      if (mounted && dur > Duration.zero) {
        setState(() {
          _totalDuration = dur;
        });
      }
    });

    _playingSub = _player.stream.playing.listen((playing) {
      if (mounted) {
        setState(() {
          _isPlaying = playing;
        });
      }
    });

    String mediaPath = widget.track.path;
    if (widget.track.isRemote &&
        !widget.track.path.startsWith('http://') &&
        !widget.track.path.startsWith('https://')) {
      final uriRes = await getIt<RemoteRepository>().getPlayableUri(
        widget.track,
      );
      if (!mounted) return;
      uriRes.fold(
        onSuccess: (uri) => mediaPath = uri,
        onFailure: (failure) {
          CrashlyticsService.recordNonFatal(
            Exception(failure.message),
            StackTrace.current,
            reason:
                'ManualLyricsEditorPage getPlayableUri failed for ${widget.track.id}',
          );
        },
      );
    }

    if (!mounted) return;

    try {
      final isHttp =
          mediaPath.startsWith('http://') || mediaPath.startsWith('https://');
      await _player.open(
        Media(
          mediaPath,
          httpHeaders: isHttp ? const {'User-Agent': 'EmberAudio/1.0'} : null,
        ),
        play: false,
      );
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'ManualLyricsEditorPage._player.open failed',
      );
    }

    // Waveform decode is non-critical — run it in the background so the editor
    // UI is unblocked immediately. The painter falls back to an animated
    // placeholder while PCM is loading and repaints once it is ready.
    if (!mediaPath.startsWith('http://') && !mediaPath.startsWith('https://')) {
      _analyzer
          .prepare(mediaPath)
          .then((_) {
            if (mounted) setState(() {});
          })
          .catchError((error, stack) {
            CrashlyticsService.recordNonFatal(
              error,
              stack,
              reason: 'ManualLyricsEditorPage._analyzer.prepare failed',
            );
          });
    }

    // Load existing lyrics
    final lyricsResult = await getIt<LyricsRepository>().getLyricsForTrack(
      widget.track,
    );

    if (mounted) {
      lyricsResult.fold(
        onSuccess: (lyrics) {
          if (lyrics != null && lyrics.lines.isNotEmpty) {
            for (final line in lyrics.lines) {
              final timeTag = line.timestamp != null
                  ? _formatDurationToTag(line.timestamp!)
                  : '';
              _addItem(timeTag: timeTag, text: line.text, notify: false);
            }
          } else {
            _addItem(notify: false);
          }
        },
        onFailure: (_) {
          _addItem(notify: false);
        },
      );

      setState(() {
        _isLoading = false;
        if (_totalDuration == Duration.zero && widget.track.durationMs > 0) {
          _totalDuration = Duration(milliseconds: widget.track.durationMs);
        }
      });
    }
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    _playingSub?.cancel();
    _analyzer.clear();
    _player.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  String _formatDurationToTag(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hundredths = (duration.inMilliseconds.remainder(1000) ~/ 10)
        .toString()
        .padLeft(2, '0');
    return '[$minutes:$seconds.$hundredths]';
  }

  String _formatSpokenDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (duration.inHours > 0) {
      return '${duration.inHours}:$minutes:$seconds';
    }
    return '${duration.inMinutes}:$seconds';
  }

  void _addItem({
    String timeTag = '',
    String text = '',
    int? index,
    bool notify = true,
  }) {
    final newItem = ManualLyricItem(timeTag: timeTag, text: text);
    final targetIndex = index ?? _items.length;

    newItem.timeFocusNode.addListener(() {
      if (newItem.timeFocusNode.hasFocus) {
        setState(() {
          _focusedItemIndex = _items.indexOf(newItem);
        });
      }
    });

    newItem.textFocusNode.addListener(() {
      if (newItem.textFocusNode.hasFocus) {
        setState(() {
          _focusedItemIndex = _items.indexOf(newItem);
        });
      }
    });

    if (targetIndex >= 0 && targetIndex <= _items.length) {
      _items.insert(targetIndex, newItem);
    } else {
      _items.add(newItem);
    }

    if (notify && mounted) {
      setState(() {});
    }
  }

  void _removeItem(int index) {
    if (index < 0 || index >= _items.length) return;
    final item = _items.removeAt(index);
    item.dispose();
    if (_focusedItemIndex == index) {
      _focusedItemIndex = null;
    } else if (_focusedItemIndex != null && _focusedItemIndex! > index) {
      _focusedItemIndex = _focusedItemIndex! - 1;
    }
    setState(() {});
  }

  // Matches the opening of any LRC timestamp tag, e.g. `[01:23`.
  // Used in [_handleTextChange] to detect inline bulk-paste content.
  static final RegExp _lrcTagStart = RegExp(r'\[\d{1,3}:\d{2}');

  /// Handles text field changes.
  ///
  /// When a multi-line paste is detected, the entire value is handed off to
  /// [LrcParser.parse] so that LRC timestamp extraction, metadata header
  /// filtering (`[ar:]`, `[ti:]`, etc.), and blank-line skipping are all
  /// handled by the shared parser rather than reimplemented here.
  ///
  /// The item at [index] is replaced with the first parsed line; every
  /// subsequent line is inserted after it in order.
  ///
  /// Triggers on:
  /// - Multi-line paste (`\n` present)
  /// - Inline single-line LRC paste (2+ timestamp tags, no newlines)
  void _handleTextChange(int index, String val) {
    final hasNewline = val.contains('\n');
    // Inline LRC: all timestamps concatenated on one line with no newlines,
    // e.g. `[00:52.01]text1[00:54.54]text2…`  Require >1 tags so that a user
    // manually typing a single timestamp in the time field is not affected.
    final hasInlineLrc = !hasNewline && _lrcTagStart.allMatches(val).length > 1;
    if (!hasNewline && !hasInlineLrc) return;

    // Hand the entire paste to LrcParser — it handles timestamps, metadata
    // headers, blank lines, plain text, and multi-timestamp lines generically.
    final parsed = LrcParser.parse(val);
    if (parsed.lines.isEmpty) return;

    // Overwrite the current row with the first parsed line.
    final first = parsed.lines.first;
    _items[index].textController.text = first.text;
    _items[index].timeController.text = first.timestamp != null
        ? _formatDurationToTag(first.timestamp!)
        : '';

    // Insert each remaining line as a new editor row directly after [index].
    for (int i = 1; i < parsed.lines.length; i++) {
      final line = parsed.lines[i];
      _addItem(
        timeTag: line.timestamp != null
            ? _formatDurationToTag(line.timestamp!)
            : '',
        text: line.text,
        index: index + i,
        notify: false,
      );
    }

    setState(() {});
  }

  Future<void> _saveLyrics() async {
    final buffer = StringBuffer();
    for (final item in _items) {
      final time = item.timeController.text.trim();
      final text = item.textController.text.trim();
      if (text.isEmpty && time.isEmpty) continue;

      if (time.isNotEmpty) {
        final formattedTime = time.startsWith('[') ? time : '[$time]';
        buffer.writeln('$formattedTime $text');
      } else {
        buffer.writeln(text);
      }
    }

    final compiledLrc = buffer.toString();
    final res = await getIt<LyricsRepository>().saveLyricsTagForTrack(
      widget.track,
      compiledLrc,
    );

    if (!mounted) return;

    final l10n = AppLocalizations.of(context);
    res.fold(
      onSuccess: (lyrics) {
        context.read<PlayerBloc>().add(PlayerLyricsSaved(compiledLrc));
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.lyricsSavedSuccess)));
        Navigator.pop(context);
      },
      onFailure: (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToSaveLyrics(failure.message))),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final hasActiveTrack = context.select<PlayerBloc, bool>(
      (b) => b.state.currentTrack != null,
    );

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.manualLyricsEditor,
      showcaseKeys: [_lyricsWaveformKey, _lyricsLinesKey, _lyricsSaveKey],
      builder: (showcaseContext) => Scaffold(
        appBar: AppBar(
          title: Text(l10n.editLyricsTitle(widget.track.title)),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: l10n.addLyricLine,
              onPressed: () => _addItem(),
            ),
            AppShowcase(
              showcaseKey: _lyricsSaveKey,
              title: l10n.saveLyrics,
              description: l10n.showcaseLyricsSaveDesc,
              child: IconButton(
                icon: const Icon(Icons.check),
                tooltip: l10n.saveLyrics,
                onPressed: _saveLyrics,
              ),
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Waveform Scrubber & Player Control Section
                  AppShowcase(
                    showcaseKey: _lyricsWaveformKey,
                    title: l10n.visualizerWaveform,
                    description: l10n.showcaseLyricsWaveformDesc,
                    child: Container(
                      color: colorScheme.surfaceContainerHighest,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              IconButton(
                                tooltip: _isPlaying ? l10n.pause : l10n.play,
                                icon: Icon(
                                  _isPlaying
                                      ? Icons.pause_circle_filled
                                      : Icons.play_circle_filled,
                                  size: 40,
                                  color: colorScheme.primary,
                                ),
                                onPressed: () {
                                  _player.playOrPause();
                                },
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  children: [
                                    SizedBox(
                                      height: 40,
                                      child: CustomPaint(
                                        painter: _WaveformScrubberPainter(
                                          colorScheme: colorScheme,
                                          position: _currentPosition,
                                          duration: _totalDuration,
                                          samples: _analyzer.waveformAt(
                                            _currentPosition,
                                          ),
                                        ),
                                        child: const SizedBox.expand(),
                                      ),
                                    ),
                                    Semantics(
                                      label: l10n.playbackPosition,
                                      child: Slider(
                                        value: _currentPosition.inMilliseconds
                                            .toDouble()
                                            .clamp(
                                              0.0,
                                              math.max(
                                                1.0,
                                                _totalDuration.inMilliseconds
                                                    .toDouble(),
                                              ),
                                            ),
                                        max: math.max(
                                          1.0,
                                          _totalDuration.inMilliseconds
                                              .toDouble(),
                                        ),
                                        semanticFormatterCallback: (val) {
                                          final current = Duration(
                                            milliseconds: val.round(),
                                          );
                                          return '${_formatSpokenDuration(current)} / ${_formatSpokenDuration(_totalDuration)}';
                                        },
                                        onChanged: (val) {
                                          final target = Duration(
                                            milliseconds: val.round(),
                                          );
                                          _player.seek(target);
                                          setState(() {
                                            _currentPosition = target;
                                            if (_focusedItemIndex != null &&
                                                _focusedItemIndex! <
                                                    _items.length) {
                                              _items[_focusedItemIndex!]
                                                  .timeController
                                                  .text = _formatDurationToTag(
                                                target,
                                              );
                                            }
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatDurationToTag(_currentPosition),
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(
                                        color: colorScheme.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                Text(
                                  _formatDurationToTag(_totalDuration),
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Divider(height: 1),

                  // Lyric Items Editor List
                  Expanded(
                    child: AppShowcase(
                      showcaseKey: _lyricsLinesKey,
                      title: l10n.lyrics,
                      description: l10n.showcaseLyricsLinesDesc,
                      child: ReorderableListView.builder(
                        padding: EdgeInsets.only(
                          bottom: context.bottomBarSpacing(
                            hasActiveTrack: hasActiveTrack,
                          ),
                        ),
                        itemCount: _items.length,
                        onReorderItem: (oldIndex, newIndex) {
                          setState(() {
                            final item = _items.removeAt(oldIndex);
                            _items.insert(newIndex, item);
                          });
                        },
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          final isFocused = index == _focusedItemIndex;

                          return Container(
                            key: ValueKey(item),
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isFocused
                                  ? colorScheme.primaryContainer.withValues(
                                      alpha: 0.3,
                                    )
                                  : colorScheme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isFocused
                                    ? colorScheme.primary
                                    : colorScheme.outlineVariant,
                                width: isFocused ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                ReorderableDragStartListener(
                                  index: index,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minWidth: kMinInteractiveDimension,
                                      minHeight: kMinInteractiveDimension,
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.drag_handle,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),

                                // Timestamp Tag Field
                                SizedBox(
                                  width:
                                      (110.0 *
                                              MediaQuery.textScalerOf(
                                                context,
                                              ).scale(1.0).clamp(1.0, 1.65))
                                          .ceilToDouble(),
                                  child: TextField(
                                    controller: item.timeController,
                                    focusNode: item.timeFocusNode,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.primary,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: '[00:00.00]',
                                      isDense: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 8,
                                          ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),

                                IconButton(
                                  icon: const Icon(Icons.my_location, size: 18),
                                  tooltip: l10n.setCurrentScrubberTime,
                                  onPressed: () {
                                    item.timeController.text =
                                        _formatDurationToTag(_currentPosition);
                                    setState(() {
                                      _focusedItemIndex = index;
                                    });
                                  },
                                ),

                                const SizedBox(width: 4),

                                // Lyric Text Field
                                Expanded(
                                  child: TextField(
                                    controller: item.textController,
                                    focusNode: item.textFocusNode,
                                    onChanged: (val) =>
                                        _handleTextChange(index, val),
                                    decoration: InputDecoration(
                                      hintText: l10n.lyricLineTextHint,
                                      isDense: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 10,
                                          ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),

                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 20,
                                  ),
                                  tooltip: l10n.deleteLine,
                                  onPressed: () => _removeItem(index),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _WaveformScrubberPainter extends CustomPainter {
  _WaveformScrubberPainter({
    required this.colorScheme,
    required this.position,
    required this.duration,
    required this.samples,
  });

  final ColorScheme colorScheme;
  final Duration position;
  final Duration duration;
  final List<double> samples;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final paint = Paint()
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    final barCount = samples.length;
    if (barCount == 0) return;

    final barWidth = size.width / barCount;
    final progress = duration.inMilliseconds > 0
        ? (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;
    final progressX = progress * size.width;

    for (int i = 0; i < barCount; i++) {
      final x = i * barWidth + barWidth / 2;
      final amp = samples[i].clamp(0.05, 1.0);
      final barHeight = math.max(4.0, amp * size.height);
      final top = (size.height - barHeight) / 2;

      paint.color = x <= progressX
          ? colorScheme.primary
          : colorScheme.onSurfaceVariant.withValues(alpha: 0.3);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            i * barWidth + 1,
            top,
            math.max(1.5, barWidth - 2),
            barHeight,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformScrubberPainter oldDelegate) {
    return oldDelegate.position != position ||
        oldDelegate.duration != duration ||
        oldDelegate.samples != samples;
  }
}

/// Preview of ManualLyricsEditorPage layout structure.
@PagePreview(name: 'ManualLyricsEditorPage Preview')
Widget manualLyricsEditorPagePreview() {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Edit Lyrics'),
      actions: [IconButton(icon: const Icon(Icons.save), onPressed: () {})],
    ),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                flex: 1,
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'Time (e.g. 00:12)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                flex: 2,
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'Lyric Line Text',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Add Line'),
            onPressed: () {},
          ),
        ],
      ),
    ),
  );
}
