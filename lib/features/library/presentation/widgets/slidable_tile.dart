// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:math' as math;

import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// A tile that can be swiped left to reveal trash and delete buttons,
/// or swiped right to trigger a "play next" gesture.
class SlidableTile extends StatefulWidget {
  const SlidableTile({
    super.key,
    required this.child,
    required this.onPlayNext,
    required this.onTrash,
    required this.onDelete,
    this.playNextLabel = 'Play Next',
  });

  final Widget child;
  final VoidCallback onPlayNext;
  final VoidCallback onTrash;
  final VoidCallback onDelete;
  final String playNextLabel;

  @override
  State<SlidableTile> createState() => _SlidableTileState();
}

class _SlidableTileState extends State<SlidableTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curvedAnimation;
  Animation<double>? _snapAnimation;
  double _dragExtent = 0.0;
  bool _isDragging = false;

  // Constants for gesture behavior
  static const double _actionWidth = 80.0;
  static const double _totalRightActionsWidth = _actionWidth * 2; // 160
  static const double _swipeRightThreshold = 100.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _controller.addListener(_handleSnapTick);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleSnapTick);
    _curvedAnimation.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleSnapTick() {
    final animation = _snapAnimation;
    if (animation == null) return;
    setState(() {
      _dragExtent = animation.value;
    });
  }

  void _handleDragStart(DragStartDetails details) {
    _isDragging = true;
    if (_controller.isAnimating) {
      _controller.stop();
    }
    _snapAnimation = null;
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (_controller.isAnimating) {
      _controller.stop();
    }
    _snapAnimation = null;
    setState(() {
      _dragExtent += details.delta.dx;
      // Clamp values:
      // Can drag right up to _swipeRightThreshold + 40
      // Can drag left up to -_totalRightActionsWidth - 40
      if (_dragExtent > 0) {
        _dragExtent = _dragExtent.clamp(0.0, _swipeRightThreshold + 40);
      } else {
        _dragExtent = _dragExtent.clamp(-_totalRightActionsWidth - 40, 0.0);
      }
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    _isDragging = false;
    _settleAfterDrag();
  }

  void _handleDragCancel() {
    if (!_isDragging) return;
    _isDragging = false;
    _settleAfterDrag();
  }

  void _settleAfterDrag() {
    if (_dragExtent > _swipeRightThreshold) {
      // Trigger Play Next
      widget.onPlayNext();
      // Snap back
      _snapTo(0.0);
    } else if (_dragExtent > 0) {
      // Snap back if didn't reach threshold
      _snapTo(0.0);
    } else if (_dragExtent < -_totalRightActionsWidth / 2) {
      // Snap open to show action buttons
      _snapTo(-_totalRightActionsWidth);
    } else {
      // Snap closed
      _snapTo(0.0);
    }
  }

  void _snapTo(double target) {
    _snapAnimation = Tween<double>(
      begin: _dragExtent,
      end: target,
    ).animate(_curvedAnimation);
    _controller.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: widget.playNextLabel): widget.onPlayNext,
        CustomSemanticsAction(label: l10n.trash): widget.onTrash,
        CustomSemanticsAction(label: l10n.delete): widget.onDelete,
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background Actions Layer (only mounted when actively dragged)
          if (_dragExtent != 0.0)
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      // Left Background (revealed on swiping right: "Play Next")
                      if (_dragExtent > 0)
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          width: _dragExtent,
                          child: ClipRect(
                            child: OverflowBox(
                              maxWidth: math.max(
                                constraints.maxWidth,
                                _swipeRightThreshold + 40,
                              ),
                              minWidth: _swipeRightThreshold + 40,
                              alignment: Alignment.centerLeft,
                              child: Container(
                                color: const Color(0xFF15803D),
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.only(left: 20),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.queue_music,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        widget.playNextLabel,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha:
                                                (_dragExtent /
                                                        _swipeRightThreshold)
                                                    .clamp(0.0, 1.0),
                                          ),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                      // Right Background (revealed on swiping left: "Trash" & "Delete")
                      if (_dragExtent < 0)
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          width: -_dragExtent,
                          child: ClipRect(
                            child: OverflowBox(
                              maxWidth: _totalRightActionsWidth,
                              minWidth: _totalRightActionsWidth,
                              alignment: Alignment.centerRight,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  // Trash Button
                                  Semantics(
                                    button: true,
                                    label: l10n.trash,
                                    child: Material(
                                      color: const Color(0xFFC2410C),
                                      child: InkWell(
                                        onTap: () {
                                          _snapTo(0.0);
                                          widget.onTrash();
                                        },
                                        child: SizedBox(
                                          width: _actionWidth,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(
                                                Icons.delete_outline,
                                                color: Colors.white,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                l10n.trash,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Delete Button
                                  Semantics(
                                    button: true,
                                    label: l10n.delete,
                                    child: Material(
                                      color: const Color(0xFFB91C1C),
                                      child: InkWell(
                                        onTap: () {
                                          _snapTo(0.0);
                                          widget.onDelete();
                                        },
                                        child: SizedBox(
                                          width: _actionWidth,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(
                                                Icons.delete_forever,
                                                color: Colors.white,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                l10n.delete,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),

          // Foreground Main Content — keep the same Transform/GestureDetector
          // subtree across _dragExtent == 0.0 and != 0.0 so the active drag
          // recognizer is not unmounted mid-gesture.
          Transform.translate(
            key: const ValueKey('slidable_foreground'),
            offset: Offset(_dragExtent, 0.0),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: _handleDragStart,
              onHorizontalDragUpdate: _handleDragUpdate,
              onHorizontalDragEnd: _handleDragEnd,
              onHorizontalDragCancel: _handleDragCancel,
              child: Material(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: widget.child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Preview of SlidableTile.
@ComponentPreview(name: 'SlidableTile')
Widget slidableTilePreview() {
  return SlidableTile(
    onPlayNext: () {},
    onTrash: () {},
    onDelete: () {},
    child: const ListTile(
      leading: Icon(Icons.music_note),
      title: Text('Swipable Track Item'),
      subtitle: Text('Swipe left for actions or right for play next'),
    ),
  );
}
