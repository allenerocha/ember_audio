// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/player/domain/entities/sleep_timer.dart';

/// Playback contract used by presentation and system integrations.
abstract class PlayerRepository {
  /// Stream of the current track.
  Stream<Track?> get currentTrackStream;

  /// Stream of playing/paused state.
  Stream<bool> get playingStream;

  /// Stream of playback position.
  Stream<Duration> get positionStream;

  /// Stream of duration.
  Stream<Duration> get durationStream;

  /// Stream of buffered position.
  Stream<Duration> get bufferedPositionStream;

  /// Stream of buffering state.
  Stream<bool> get bufferingStream;

  /// Stream of queue.
  Stream<List<Track>> get queueStream;

  /// Stream of amplitude samples for visualizers (0..1 values).
  Stream<List<double>> get amplitudeStream;

  /// Stream of sleep timer state changes and countdown ticks.
  Stream<SleepTimerState> get sleepTimerStream;

  /// Enables or disables the visualizer FFT/waveform pipeline.
  ///
  /// Pass `true` only when a visible visualizer needs samples. Playback is
  /// unaffected. When disabled (or the app is backgrounded), CPU/FFT work stops.
  void setVisualizerActive(bool active);

  /// Stream of playback engine error messages.
  Stream<String> get errorStream;

  /// Current track snapshot.
  Track? get currentTrack;

  /// Whether playback is active.
  bool get isPlaying;

  /// Current queue snapshot.
  List<Track> get queue;

  /// Current sleep timer snapshot.
  SleepTimerState get sleepTimer;

  /// Sets a duration-based sleep timer that stops playback after [duration].
  Future<Result<void>> setSleepTimer(Duration duration, {bool fadeOut = true});

  /// Sets a sleep timer that stops playback when the current track/episode ends.
  Future<Result<void>> setSleepTimerEndOfTrack({bool fadeOut = true});

  /// Cancels the active sleep timer and restores volume if faded.
  Future<Result<void>> cancelSleepTimer();

  /// Extends an active duration sleep timer by [extension].
  Future<Result<void>> extendSleepTimer(Duration extension);

  /// Replaces the queue and optionally starts at [startIndex].
  ///
  /// When [preservePlayback] is true and the target track is already current,
  /// audio is not re-opened (queue is expanded under the hood).
  Future<Result<void>> setQueue(
    List<Track> tracks, {
    int startIndex = 0,
    bool preservePlayback = false,
  });

  /// Syncs the live queue to [sourceTracks] without restarting playback.
  ///
  /// Used when the bound playlist/album membership changes mid-session.
  Future<Result<void>> syncQueueFromSource(List<Track> sourceTracks);

  /// Updates metadata of existing tracks in the active queue and current track.
  Future<Result<void>> updateTracksMetadata(List<Track> tracks);

  /// Queues tracks to play next.
  Future<Result<void>> playNext(List<Track> tracks);

  /// Appends tracks to the end of the queue without restarting playback.
  Future<Result<void>> appendToQueue(List<Track> tracks);

  /// Reorders queue items.
  Future<Result<void>> reorderQueue(int oldIndex, int newIndex);

  /// Removes the track at [index] from the queue.
  Future<Result<void>> removeQueueItemAt(int index);

  /// Plays the current item.
  Future<Result<void>> play();

  /// Pauses playback.
  Future<Result<void>> pause();

  /// Toggles play/pause.
  Future<Result<void>> togglePlayPause();

  /// Seeks to [position].
  Future<Result<void>> seek(Duration position);

  /// Skips to the next track.
  Future<Result<void>> skipToNext();

  /// Skips to the previous track.
  Future<Result<void>> skipToPrevious();

  /// Jumps to queue index.
  Future<Result<void>> skipToIndex(int index);

  /// Updates shuffle mode.
  Future<Result<void>> setShuffle(bool enabled);

  /// Updates repeat mode.
  Future<Result<void>> setRepeatMode(RepeatMode mode);

  /// Updates playback speed multiplier.
  Future<Result<void>> setSpeed(double speed);

  /// Releases resources.
  Future<void> dispose();
}
