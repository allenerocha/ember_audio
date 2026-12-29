// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/features/playlists/data/mood_scoring_service.dart';
// import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Background service that proactively analyzes tracks for mood classification
/// without blocking UI rendering or audio playback.
@lazySingleton
class MoodBackgroundService {
  /// Creates the mood background service.
  MoodBackgroundService(this._moodScoringService);

  final MoodScoringService _moodScoringService;

  static bool _streamingActive = false;

  /// Whether active remote audio streaming is currently in progress.
  ///
  /// Checked by [MoodBackgroundService] and [MoodScoringService] so background
  /// remote chunk probing and SQLite batch writes yield during active playback.
  static bool get isStreamingActive => _streamingActive;

  bool _isRunning = false;
  Timer? _startupTimer;
  Timer? _debounceTimer;
  Timer? _resumeTimer;

  /// Pauses background mood analysis while remote audio is actively streaming,
  /// and resumes it after a brief idle delay once streaming stops.
  void setStreamingActive(bool active) {
    if (_streamingActive == active) return;
    _streamingActive = active;
    _resumeTimer?.cancel();
    _resumeTimer = null;
    if (!active) {
      _resumeTimer = Timer(const Duration(seconds: 5), () {
        if (!_streamingActive) {
          trigger();
        }
      });
    }
  }

  /// Initializes the background worker. Delays initial processing by 5 seconds
  /// so app launch, navigation, and audio playback start smoothly.
  void init() {
    // debugPrint('[MoodService] MoodBackgroundService.init() called. Starting 5s startup delay timer...');
    _startupTimer?.cancel();
    _startupTimer = Timer(const Duration(seconds: 5), () {
      // debugPrint('[MoodService] 5s startup delay elapsed. Triggering mood analysis...');
      trigger();
    });
  }

  /// Triggers a background processing cycle.
  ///
  /// Safe to call multiple times (debounced and guarded against concurrent execution).
  void trigger() {
    // debugPrint('[MoodService] MoodBackgroundService.trigger() called');
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      unawaited(_processQueue());
    });
  }

  Future<void> _processQueue() async {
    if (_isRunning || _streamingActive) {
      // debugPrint('[MoodService] _processQueue() skipped: worker already running');
      return;
    }
    _isRunning = true;
    // debugPrint('[MoodService] _processQueue() started. Checking for unanalyzed tracks...');

    try {
      while (!_streamingActive &&
          await _moodScoringService.hasUnanalyzedTracks()) {
        // debugPrint('[MoodService] Requesting batch of up to 20 tracks...');
        final result = await _moodScoringService.analyzeUnanalyzedTracks(
          limit: 20,
        );
        final processed = result.fold(
          onFailure: (failure) {
            // debugPrint('[MoodService] Batch failed: ${failure.message}');
            return 0;
          },
          onSuccess: (count) {
            // debugPrint('[MoodService] Batch finished: scored $count track(s)');
            return count;
          },
        );

        // If no tracks were processed (e.g., remaining tracks skipped due to cellular/offline policy),
        // pause the worker until triggered again.
        if (processed == 0) {
          // debugPrint('[MoodService] 0 tracks processed in batch. Pausing worker.');
          break;
        }

        // Brief yield between batches to keep device responsive and cool
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      // debugPrint('[MoodService] _processQueue() finished cycle.');
    } catch (error, stack) {
      // debugPrint('[MoodService] _processQueue() ERROR: $error');
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'MoodBackgroundService._processQueue failed',
      );
    } finally {
      _isRunning = false;
    }
  }

  /// Cancels any scheduled background timers.
  void dispose() {
    _startupTimer?.cancel();
    _debounceTimer?.cancel();
    _resumeTimer?.cancel();
  }
}
