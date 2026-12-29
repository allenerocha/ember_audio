// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/core/utils/media_sort_key.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Wraps a scrollable list with an interactive index scrollbar track.
/// In idle state, it displays a single circular bubble showing the current active letter.
/// When dragged (or tapped to expand), it shows a vertical stack of circular bubbles
/// (large for current letter, smaller for 2 letters above and below).
/// Only dragging the track scrolls the list; taps never jump.
/// Automatically fades out after 3 seconds of stationarity when not scrolling.
class AlphabetScrollWrapper<T> extends StatefulWidget {
  /// Creates an alphabet scroll wrapper.
  const AlphabetScrollWrapper({
    super.key,
    required this.items,
    required this.getItemName,
    required this.scrollController,
    required this.child,
    this.getSectionLetterForItem,
    this.itemHeight = 72.0,
    this.separatorHeight = 0.0,
    this.headerHeight = 0.0,
    this.bottomPadding = 0.0,
    this.trackBottomPadding,
    this.crossAxisCount = 1,
    this.enabled = true,
  });

  /// The list of items being rendered.
  final List<T> items;

  /// Extractor function returning the string name/title for an item.
  final String Function(T item) getItemName;

  /// Optional override for section letter extraction (e.g. server-provided index).
  /// When null, [getSectionLetter] is applied to [getItemName].
  final String Function(T item)? getSectionLetterForItem;

  /// The scroll controller of the list.
  final ScrollController scrollController;

  /// The list child widget.
  final Widget child;

  /// Fallback height of each list item (or grid row) before metrics are available.
  final double itemHeight;

  /// Height of separators between items (e.g. `Divider(height: 1)` in
  /// [ListView.separated]).
  final double separatorHeight;

  /// Height offset of any header widget rendered above the items.
  ///
  /// When the header is itself a [ListView.separated] child, the trailing
  /// separator after that header is added automatically via [separatorHeight].
  final double headerHeight;

  /// Bottom padding of the scroll view (must match the child's padding).
  /// Used with scroll metrics to derive the true row extent.
  final double bottomPadding;

  /// Optional explicit bottom padding for the fast scrollbar track.
  /// When omitted, aligns flush to the MiniPlayer or NavigationBar.
  final double? trackBottomPadding;

  /// Number of items per row (1 for lists, >1 for grids).
  final int crossAxisCount;

  /// Whether the fast scrollbar track is enabled.
  final bool enabled;

  /// Extracts the uppercase section letter for a given text string.
  static String getSectionLetter(String text) =>
      _AlphabetScrollWrapperState.getSectionLetter(text);

  /// Shortens long server index labels for the scrollbar bubble.
  static String normalizeSectionLetter(String letter) =>
      _AlphabetScrollWrapperState.normalizeSectionLetter(letter);

  @override
  State<AlphabetScrollWrapper<T>> createState() =>
      _AlphabetScrollWrapperState<T>();
}

class _AlphabetScrollWrapperState<T> extends State<AlphabetScrollWrapper<T>> {
  final ValueNotifier<bool> _isDraggingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isScrollActiveNotifier = ValueNotifier<bool>(
    false,
  );
  final ValueNotifier<int> _activeSectionIndexNotifier = ValueNotifier<int>(0);
  Timer? _fadeTimer;
  Timer? _inactivityTimer;
  double _lastResolvedBottomPadding = 0.0;
  int _lastActivityMs = 0;
  double? _cachedDerivedRowExtent;
  double _lastMaxScrollExtent = -1.0;

  // Ordered list of unique section letters present in items.
  List<String> _sectionLetters = [];

  // Map of section letter -> first item index in widget.items.
  Map<String, int> _sectionItemIndices = {};

  // Map of item index -> section letter index in _sectionLetters.
  List<int> _itemSectionIndices = [];

  static final Map<String, String> _diacriticMap = {
    'À': 'A',
    'Á': 'A',
    'Â': 'A',
    'Ã': 'A',
    'Ä': 'A',
    'Å': 'A',
    'Æ': 'A',
    'Ā': 'A',
    'Ă': 'A',
    'Ą': 'A',
    'Ç': 'C',
    'Ć': 'C',
    'Ĉ': 'C',
    'Ċ': 'C',
    'Č': 'C',
    'Ď': 'D',
    'Đ': 'D',
    'È': 'E',
    'É': 'E',
    'Ê': 'E',
    'Ë': 'E',
    'Ē': 'E',
    'Ĕ': 'E',
    'Ė': 'E',
    'Ę': 'E',
    'Ě': 'E',
    'Ĝ': 'G',
    'Ğ': 'G',
    'Ġ': 'G',
    'Ģ': 'G',
    'Ĥ': 'H',
    'Ħ': 'H',
    'Ì': 'I',
    'Í': 'I',
    'Î': 'I',
    'Ï': 'I',
    'Ĩ': 'I',
    'Ī': 'I',
    'Ĭ': 'I',
    'Į': 'I',
    'İ': 'I',
    'Ĵ': 'J',
    'Ķ': 'K',
    'Ĺ': 'L',
    'Ļ': 'L',
    'Ľ': 'L',
    'Ŀ': 'L',
    'Ł': 'L',
    'Ñ': 'N',
    'Ń': 'N',
    'Ņ': 'N',
    'Ň': 'N',
    'Ò': 'O',
    'Ó': 'O',
    'Ô': 'O',
    'Õ': 'O',
    'Ö': 'O',
    'Ø': 'O',
    'Ō': 'O',
    'Ŏ': 'O',
    'Ő': 'O',
    'Ŕ': 'R',
    'Ŗ': 'R',
    'Ř': 'R',
    'Ś': 'S',
    'Ŝ': 'S',
    'Ş': 'S',
    'Š': 'S',
    'Ș': 'S',
    'Ť': 'T',
    'Ţ': 'T',
    'Ț': 'T',
    'Ù': 'U',
    'Ú': 'U',
    'Û': 'U',
    'Ü': 'U',
    'Ũ': 'U',
    'Ū': 'U',
    'Ŭ': 'U',
    'Ů': 'U',
    'Ű': 'U',
    'Ų': 'U',
    'Ŵ': 'W',
    'Ý': 'Y',
    'Ŷ': 'Y',
    'Ÿ': 'Y',
    'Ź': 'Z',
    'Ż': 'Z',
    'Ž': 'Z',
  };

  @override
  void initState() {
    super.initState();
    _rebuildSections();
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant AlphabetScrollWrapper<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_onScroll);
      widget.scrollController.addListener(_onScroll);
    }
    if (oldWidget.items != widget.items ||
        oldWidget.enabled != widget.enabled) {
      _cachedDerivedRowExtent = null;
      _lastMaxScrollExtent = -1.0;
      _rebuildSections();
      if (_activeSectionIndexNotifier.value >= _sectionLetters.length) {
        _activeSectionIndexNotifier.value = 0;
      }
      setState(() {});
    } else if (oldWidget.bottomPadding != widget.bottomPadding ||
        oldWidget.headerHeight != widget.headerHeight) {
      _cachedDerivedRowExtent = null;
      _lastMaxScrollExtent = -1.0;
      setState(() {});
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    _fadeTimer?.cancel();
    _inactivityTimer?.cancel();
    _isDraggingNotifier.dispose();
    _isScrollActiveNotifier.dispose();
    _activeSectionIndexNotifier.dispose();
    super.dispose();
  }

  void _triggerActivity() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!_isScrollActiveNotifier.value && mounted) {
      _isScrollActiveNotifier.value = true;
    }
    // Throttle resetting the inactivity timer to once every 500ms while active
    if (now - _lastActivityMs < 500) {
      return;
    }
    _lastActivityMs = now;
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && !_isDraggingNotifier.value) {
        _isScrollActiveNotifier.value = false;
      }
    });
  }

  /// Pixels from list start to the first data item (header + its trailing separator).
  double get _leadingExtent {
    if (widget.headerHeight <= 0) return 0;
    return widget.headerHeight + widget.separatorHeight;
  }

  /// Fallback pixels per data row (item + following separator).
  double get _fallbackRowExtent => widget.itemHeight + widget.separatorHeight;

  int get _rowCount {
    final crossAxisCount = widget.crossAxisCount.clamp(1, 100);
    if (widget.items.isEmpty) return 0;
    return (widget.items.length / crossAxisCount).ceil();
  }

  /// Safe accessor for the single attached scroll position.
  ///
  /// Prevents assertions during rapid transitions / widget reconciliations
  /// where the controller may momentarily be attached to multiple scroll views.
  ScrollPosition? get _safePosition {
    final controller = widget.scrollController;
    if (!controller.hasClients) return null;
    final positions = controller.positions;
    if (positions.length == 1) {
      return positions.first;
    }
    return null;
  }

  /// True average row extent from the scrollable's laid-out metrics.
  ///
  /// Avoids drift from wrong ListTile / density / divider assumptions by
  /// solving: contentHeight = leading + rows*extent + bottomPadding.
  double _resolvedRowExtent() {
    final fallback = _fallbackRowExtent <= 0
        ? widget.itemHeight
        : _fallbackRowExtent;
    final rows = _rowCount;
    final position = _safePosition;
    if (rows <= 0 || position == null) {
      return fallback;
    }

    // Before the first layout pass maxScrollExtent can be 0.
    if (!position.hasContentDimensions) {
      return fallback;
    }

    final maxScroll = position.maxScrollExtent;
    if (maxScroll == _lastMaxScrollExtent && _cachedDerivedRowExtent != null) {
      return _cachedDerivedRowExtent!;
    }

    final contentHeight = maxScroll + position.viewportDimension;
    final pad = widget.bottomPadding > 0.0
        ? widget.bottomPadding
        : (_lastResolvedBottomPadding > 0.0 ? _lastResolvedBottomPadding : 0.0);
    final rowsHeight = contentHeight - _leadingExtent - pad;
    if (rowsHeight <= 0) {
      return fallback;
    }

    final derived = rowsHeight / rows;
    // Ignore pathological values while the list is still settling.
    if (derived < fallback * 0.5 || derived > fallback * 3.0) {
      return fallback;
    }
    _lastMaxScrollExtent = maxScroll;
    _cachedDerivedRowExtent = derived;
    return derived;
  }

  int _itemIndexForOffset(double offset) {
    final crossAxisCount = widget.crossAxisCount.clamp(1, 100);
    final rowExtent = _resolvedRowExtent();
    final contentOffset = offset - _leadingExtent;
    final rowIndex = rowExtent <= 0 ? 0 : (contentOffset / rowExtent).floor();
    return (rowIndex * crossAxisCount).clamp(0, widget.items.length - 1);
  }

  double _offsetForItemIndex(int itemIndex) {
    if (itemIndex <= 0) return 0.0;
    final crossAxisCount = widget.crossAxisCount.clamp(1, 100);
    final rowIndex = (itemIndex / crossAxisCount).floor();
    return _leadingExtent + rowIndex * _resolvedRowExtent();
  }

  void _onScroll() {
    _triggerActivity();
    final position = _safePosition;
    if (_isDraggingNotifier.value || position == null || widget.items.isEmpty) {
      return;
    }

    final itemIdx = _itemIndexForOffset(position.pixels);
    final secIdx = itemIdx < _itemSectionIndices.length
        ? _itemSectionIndices[itemIdx]
        : 0;

    if (secIdx != _activeSectionIndexNotifier.value) {
      _activeSectionIndexNotifier.value = secIdx;
    }
  }

  /// Thumb position along the track from the active section (0–1).
  ///
  /// Always derived from the active section index so releasing a scrub never
  /// snaps between "finger fraction" and "content scroll fraction".
  double _sectionThumbRatio(int activeSectionIndex) {
    if (_sectionLetters.length <= 1) return 0;
    return (activeSectionIndex / (_sectionLetters.length - 1)).clamp(0.0, 1.0);
  }

  static const double _idleBubbleSize = 36;
  static const double _currentBubbleSize = 44;

  /// Max height of the scrub stack (5 bubbles + padding). Used so the thumb
  /// container is always center-anchored and does not jump on release.
  static const double _thumbSlotHeight =
      22 + 4 + 32 + 4 + 44 + 4 + 32 + 4 + 22; // 168

  /// [AnimatedPositioned.top] for a fixed-height slot whose midpoint is [centerY].
  double _thumbSlotTop(double centerY) => centerY - _thumbSlotHeight / 2;

  /// Shortens server index labels so they fit the scrollbar bubble.
  ///
  /// Navidrome's default `[Unknown]([)` index would otherwise render as
  /// `[Unknown]` (or the full `[Unknown Artist]` name) in the circle.
  static String normalizeSectionLetter(String letter) {
    final trimmed = letter.trim();
    if (trimmed.isEmpty) return '#';
    if (trimmed.startsWith('[Unknown') || trimmed.startsWith('[')) {
      return '[';
    }
    return trimmed;
  }

  /// Extracts the uppercase section letter for a given text string.
  ///
  /// Only ASCII A–Z are used as section letters (after [mediaSortKey] strips
  /// leading articles / punctuation and folding common Latin diacritics).
  /// Digits, symbols, and non-Latin scripts map to `#`.
  static String getSectionLetter(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return '#';

    // Bracketed placeholders (e.g. [Unknown Artist]) keep '[' as the section.
    if (trimmed.startsWith('[')) {
      return '[';
    }

    final cleanText = mediaSortKey(trimmed);
    if (cleanText.isEmpty) return '#';

    var firstChar = String.fromCharCode(cleanText.runes.first).toUpperCase();

    if (_diacriticMap.containsKey(firstChar)) {
      firstChar = _diacriticMap[firstChar]!;
    }

    // Only basic Latin A–Z form scrollbar sections; everything else is '#'.
    if (firstChar.length == 1) {
      final code = firstChar.codeUnitAt(0);
      if (code >= 0x41 && code <= 0x5A) {
        return firstChar;
      }
    }
    return '#';
  }

  String _sectionLetterFor(T item) {
    final override = widget.getSectionLetterForItem;
    final raw = override != null
        ? override(item)
        : getSectionLetter(widget.getItemName(item));
    return normalizeSectionLetter(raw);
  }

  void _rebuildSections() {
    if (!widget.enabled || widget.items.isEmpty) {
      _sectionLetters = [];
      _sectionItemIndices = {};
      _itemSectionIndices = [];
      return;
    }

    final Map<String, int> firstIndices = {};
    final List<String> orderedLetters = [];

    final List<String> rawItemLetters = [];
    for (int i = 0; i < widget.items.length; i++) {
      final letter = _sectionLetterFor(widget.items[i]);
      rawItemLetters.add(letter);
      if (!firstIndices.containsKey(letter)) {
        firstIndices[letter] = i;
        orderedLetters.add(letter);
      }
    }

    // Keep sections in list appearance order so the scrollbar matches how the
    // list was built (e.g. Subsonic `#` block with non-Latin names before A).
    // Do not re-sort into Latin alphabetical order.

    final Map<String, int> letterToSecIndex = {
      for (int i = 0; i < orderedLetters.length; i++) orderedLetters[i]: i,
    };

    _itemSectionIndices = rawItemLetters
        .map((letter) => letterToSecIndex[letter] ?? 0)
        .toList();

    _sectionLetters = orderedLetters;
    _sectionItemIndices = firstIndices;
  }

  void _onDragUpdate(Offset globalPosition, BuildContext trackContext) {
    _triggerActivity();
    final RenderBox? renderBox = trackContext.findRenderObject() as RenderBox?;
    if (renderBox == null || _sectionLetters.isEmpty) return;

    final localPosition = renderBox.globalToLocal(globalPosition);
    final trackHeight = renderBox.size.height;
    if (trackHeight <= 0) return;

    final fraction = (localPosition.dy / trackHeight).clamp(0.0, 1.0);
    final index = (fraction * (_sectionLetters.length - 1)).round().clamp(
      0,
      _sectionLetters.length - 1,
    );

    final newLetter = _sectionLetters[index];
    if (index != _activeSectionIndexNotifier.value ||
        !_isDraggingNotifier.value) {
      HapticFeedback.selectionClick();
      _activeSectionIndexNotifier.value = index;
      _isDraggingNotifier.value = true;
      // Jump while scrubbing so the list tracks the finger without lag.
      _scrollToSection(newLetter);
    }

    _resetFadeTimer();
  }

  void _scrollToSection(String letter) {
    final itemIndex = _sectionItemIndices[letter];
    final position = _safePosition;
    if (itemIndex == null || position == null) return;

    final targetOffset = _offsetForItemIndex(
      itemIndex,
    ).clamp(0.0, position.maxScrollExtent);

    widget.scrollController.jumpTo(targetOffset);
  }

  void _resetFadeTimer() {
    _fadeTimer?.cancel();
    _fadeTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) {
        _isDraggingNotifier.value = false;
        _triggerActivity();
      }
    });
  }

  double _resolveBottomPadding(BuildContext context) {
    if (widget.bottomPadding > 0.0) {
      return widget.bottomPadding;
    }
    try {
      final hasActiveTrack = context.select<PlayerBloc, bool>(
        (bloc) => bloc.state.currentTrack != null,
      );
      return context.bottomBarSpacing(hasActiveTrack: hasActiveTrack);
    } catch (_) {
      return 24.0;
    }
  }

  double _resolveTrackBottomPadding(BuildContext context) {
    if (widget.trackBottomPadding != null) {
      return widget.trackBottomPadding!;
    }
    try {
      final hasActiveTrack = context.select<PlayerBloc, bool>(
        (bloc) => bloc.state.currentTrack != null,
      );
      return context.bottomBarSpacing(
        hasActiveTrack: hasActiveTrack,
        extraPadding: 0.0,
      );
    } catch (_) {
      if (widget.bottomPadding > 0.0) {
        return widget.bottomPadding;
      }
      return 24.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || _sectionLetters.length <= 10) {
      return widget.child;
    }

    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final effectiveBottom = _resolveBottomPadding(context);
    final trackBottom = _resolveTrackBottomPadding(context);
    _lastResolvedBottomPadding = effectiveBottom;

    return Stack(
      children: [
        MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: MediaQuery.of(
              context,
            ).padding.copyWith(bottom: effectiveBottom),
          ),
          child: widget.child,
        ),

        // Interactive Fast Scrollbar Track on Edge
        AnimatedPositioned(
          key: const ValueKey('alphabet_scroll_track_positioned'),
          duration: _isDraggingNotifier.value
              ? Duration.zero
              : const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          top: 8,
          bottom: trackBottom,
          right: isRtl ? null : 6,
          left: isRtl ? 6 : null,
          child: RepaintBoundary(
            child: ListenableBuilder(
              listenable: Listenable.merge([
                _activeSectionIndexNotifier,
                _isDraggingNotifier,
                _isScrollActiveNotifier,
              ]),
              builder: (context, _) {
                final isScrollActive = _isScrollActiveNotifier.value;
                final isDragging = _isDraggingNotifier.value;
                final activeSectionIndex = _activeSectionIndexNotifier.value;
                final currentLetter =
                    _sectionLetters[activeSectionIndex.clamp(
                      0,
                      _sectionLetters.length - 1,
                    )];

                final excludeScrubberSemantics =
                    MediaQuery.accessibleNavigationOf(context) ||
                    (!isScrollActive && !isDragging);

                return ExcludeSemantics(
                  excluding: excludeScrubberSemantics,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    opacity: (isScrollActive || isDragging) ? 1.0 : 0.0,
                    child: IgnorePointer(
                      ignoring: !isScrollActive && !isDragging,
                      child: LayoutBuilder(
                        builder: (trackContext, constraints) {
                          final trackHeight = constraints.maxHeight;
                          // Center of the active letter along the track (section-based).
                          final travel = (trackHeight - _currentBubbleSize)
                              .clamp(0.0, trackHeight);
                          final centerY =
                              _sectionThumbRatio(activeSectionIndex) * travel +
                              _currentBubbleSize / 2;
                          final topPos = _thumbSlotTop(centerY);

                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onVerticalDragStart: (details) {
                              _fadeTimer?.cancel();
                              _onDragUpdate(
                                details.globalPosition,
                                trackContext,
                              );
                            },
                            onVerticalDragUpdate: (details) {
                              _onDragUpdate(
                                details.globalPosition,
                                trackContext,
                              );
                            },
                            onVerticalDragEnd: (_) => _resetFadeTimer(),
                            // Taps expand / keep the bubble stack visible but never
                            // scrub — only vertical drags move the list.
                            onTapUp: (_) {
                              _fadeTimer?.cancel();
                              if (!_isDraggingNotifier.value) {
                                HapticFeedback.selectionClick();
                                _isDraggingNotifier.value = true;
                              }
                              _resetFadeTimer();
                            },
                            child: SizedBox(
                              width: 44,
                              height: trackHeight,
                              child: Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.topCenter,
                                children: [
                                  // Fixed-height slot centered on the track position so
                                  // stack ↔ idle never shifts the active letter.
                                  AnimatedPositioned(
                                    duration: isDragging
                                        ? Duration.zero
                                        : const Duration(milliseconds: 180),
                                    curve: Curves.easeOutCubic,
                                    top: topPos,
                                    child: SizedBox(
                                      width: 44,
                                      height: _thumbSlotHeight,
                                      child: Center(
                                        child: AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 150,
                                          ),
                                          transitionBuilder:
                                              (child, animation) =>
                                                  ScaleTransition(
                                                    scale: animation,
                                                    child: child,
                                                  ),
                                          child: isDragging
                                              ? _buildCircularBubbleStack(
                                                  activeSectionIndex,
                                                )
                                              : _buildIdleSingleCircleBubble(
                                                  currentLetter,
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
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
  }

  Widget _buildIdleSingleCircleBubble(String letter) {
    return Container(
      key: const ValueKey('idle_circle_bubble'),
      width: _idleBubbleSize,
      height: _idleBubbleSize,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          letter,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }

  Widget _buildCircularBubbleStack(int curIdx) {
    // Absolute Y centers within the fixed [_thumbSlotHeight] slot so the
    // current letter stays on the track even when neighbors are missing.
    const Map<int, double> sizeByAbs = {0: 44, 1: 32, 2: 22};
    // Offsets from slot center to each bubble's center.
    // Gap between bubble edges is 4 (2px padding on each side).
    const Map<int, double> centerOffsetByRel = {
      -2: -(22 / 2 + 4 + 32 + 4 + 44 / 2), // -73
      -1: -(32 / 2 + 4 + 44 / 2), // -42
      0: 0,
      1: 32 / 2 + 4 + 44 / 2, // 42
      2: 22 / 2 + 4 + 32 + 4 + 44 / 2, // 73
    };

    final List<Widget> children = [];
    for (int offset = -2; offset <= 2; offset++) {
      final targetIdx = curIdx + offset;
      if (targetIdx < 0 || targetIdx >= _sectionLetters.length) continue;

      final letter = _sectionLetters[targetIdx];
      final isCurrent = offset == 0;
      final absOffset = offset.abs();
      final size = sizeByAbs[absOffset]!;
      final fontSize = isCurrent ? 18.0 : (absOffset == 1 ? 13.0 : 10.0);
      final opacity = isCurrent ? 1.0 : (absOffset == 1 ? 0.75 : 0.45);
      final centerY = _thumbSlotHeight / 2 + centerOffsetByRel[offset]!;

      children.add(
        Positioned(
          top: centerY - size / 2,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: isCurrent
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Theme.of(
                        context,
                      ).colorScheme.primaryContainer.withValues(alpha: opacity),
                shape: BoxShape.circle,
                boxShadow: isCurrent
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  letter,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                    color: isCurrent
                        ? Theme.of(context).colorScheme.onPrimaryContainer
                        : Theme.of(context).colorScheme.onPrimaryContainer
                              .withValues(alpha: opacity),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      key: const ValueKey('bubble_stack'),
      width: 44,
      height: _thumbSlotHeight,
      child: Stack(clipBehavior: Clip.none, children: children),
    );
  }
}

/// Preview of AlphabetScrollWrapper.
@ComponentPreview(name: 'AlphabetScrollWrapper')
Widget alphabetScrollWrapperPreview() {
  final sampleItems = List.generate(26, (i) => String.fromCharCode(65 + i));
  final controller = ScrollController();
  return AlphabetScrollWrapper<String>(
    items: sampleItems,
    getItemName: (item) => item,
    scrollController: controller,
    child: ListView.builder(
      controller: controller,
      itemCount: sampleItems.length,
      itemBuilder: (context, index) =>
          ListTile(title: Text('Artist ${sampleItems[index]}')),
    ),
  );
}
