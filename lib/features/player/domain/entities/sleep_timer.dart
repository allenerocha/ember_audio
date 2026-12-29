// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:equatable/equatable.dart';

/// Supported modes for the sleep timer.
enum SleepTimerMode {
  /// Stops playback after a specific duration has elapsed.
  duration,

  /// Stops playback when the currently active track/episode finishes playing.
  endOfTrack,
}

/// Represents the active state and remaining time of the playback sleep timer.
class SleepTimerState extends Equatable {
  /// Creates a sleep timer state.
  const SleepTimerState({
    this.isActive = false,
    this.mode = SleepTimerMode.duration,
    this.targetTime,
    this.remaining = Duration.zero,
    this.initialDuration = Duration.zero,
    this.fadeOut = true,
  });

  /// Whether the sleep timer is currently active and counting down.
  final bool isActive;

  /// Mode determining whether playback stops by duration or end of track.
  final SleepTimerMode mode;

  /// Absolute wall-clock target time when playback will be stopped.
  final DateTime? targetTime;

  /// Remaining duration before playback is stopped.
  final Duration remaining;

  /// Original duration set when the timer was started.
  final Duration initialDuration;

  /// Whether audio volume should smoothly fade out over the final 30 seconds.
  final bool fadeOut;

  /// Formatted remaining time string (e.g. "14:20" or "1:02:15").
  String get formattedRemaining {
    if (!isActive) return '';
    if (mode == SleepTimerMode.endOfTrack) return 'End of Track';

    final hours = remaining.inHours;
    final minutes = remaining.inMinutes.remainder(60);
    final seconds = remaining.inSeconds.remainder(60);

    final minSec =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    if (hours > 0) {
      return '$hours:$minSec';
    }
    return minSec;
  }

  /// Creates a copy with optionally modified values.
  SleepTimerState copyWith({
    bool? isActive,
    SleepTimerMode? mode,
    DateTime? targetTime,
    Duration? remaining,
    Duration? initialDuration,
    bool? fadeOut,
  }) {
    return SleepTimerState(
      isActive: isActive ?? this.isActive,
      mode: mode ?? this.mode,
      targetTime: targetTime ?? this.targetTime,
      remaining: remaining ?? this.remaining,
      initialDuration: initialDuration ?? this.initialDuration,
      fadeOut: fadeOut ?? this.fadeOut,
    );
  }

  @override
  List<Object?> get props => [
    isActive,
    mode,
    targetTime,
    remaining,
    initialDuration,
    fadeOut,
  ];
}
