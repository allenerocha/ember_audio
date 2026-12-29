// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:audio_service/audio_service.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/failure.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/features/player/data/media_kit_audio_handler.dart';
import 'package:ember_audio/features/player/domain/entities/sleep_timer.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:injectable/injectable.dart';

/// [PlayerRepository] facade over [MediaKitAudioHandler].
@LazySingleton(as: PlayerRepository)
class PlayerRepositoryImpl implements PlayerRepository {
  /// Creates a player repository.
  PlayerRepositoryImpl(this._handler);

  final MediaKitAudioHandler _handler;

  @override
  Stream<Track?> get currentTrackStream => _handler.currentTrackSubject.stream;

  @override
  Stream<bool> get playingStream =>
      _handler.playbackState.map((state) => state.playing).distinct();

  @override
  Stream<Duration> get positionStream =>
      _handler.playbackState.map((state) => state.updatePosition).distinct();

  @override
  Stream<Duration> get durationStream => _handler.mediaItem
      .map((item) => item?.duration ?? Duration.zero)
      .distinct();

  @override
  Stream<Duration> get bufferedPositionStream =>
      _handler.playbackState.map((state) => state.bufferedPosition).distinct();

  @override
  Stream<bool> get bufferingStream => _handler.playbackState
      .map((state) => state.processingState == AudioProcessingState.buffering)
      .distinct();

  @override
  Stream<List<Track>> get queueStream => _handler.trackQueueSubject.stream;

  @override
  Stream<List<double>> get amplitudeStream => _handler.amplitudeSubject.stream;

  @override
  Stream<SleepTimerState> get sleepTimerStream => _handler.sleepTimerStream;

  @override
  void setVisualizerActive(bool active) => _handler.setVisualizerActive(active);

  @override
  Stream<String> get errorStream => _handler.errorSubject.stream;

  @override
  Track? get currentTrack => _handler.currentTrack;

  @override
  bool get isPlaying => _handler.isPlaying;

  @override
  List<Track> get queue => _handler.trackQueue;

  @override
  SleepTimerState get sleepTimer => _handler.sleepTimer;

  @override
  Future<Result<void>> setSleepTimer(
    Duration duration, {
    bool fadeOut = true,
  }) async {
    try {
      await _handler.setSleepTimer(duration, fadeOut: fadeOut);
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'setSleepTimer failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> setSleepTimerEndOfTrack({bool fadeOut = true}) async {
    try {
      await _handler.setSleepTimerEndOfTrack(fadeOut: fadeOut);
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'setSleepTimerEndOfTrack failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> cancelSleepTimer() async {
    try {
      await _handler.cancelSleepTimer();
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'cancelSleepTimer failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> extendSleepTimer(Duration extension) async {
    try {
      await _handler.extendSleepTimer(extension);
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'extendSleepTimer failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> setQueue(
    List<Track> tracks, {
    int startIndex = 0,
    bool preservePlayback = false,
  }) async {
    try {
      await _handler.setTrackQueue(
        tracks,
        startIndex: startIndex,
        preservePlayback: preservePlayback,
      );
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'setQueue failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> syncQueueFromSource(List<Track> sourceTracks) async {
    try {
      await _handler.syncQueueFromSource(sourceTracks);
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'syncQueueFromSource failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> updateTracksMetadata(List<Track> tracks) async {
    try {
      await _handler.updateTracksMetadata(tracks);
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'updateTracksMetadata failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> playNext(List<Track> tracks) async {
    try {
      await _handler.playNext(tracks);
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'playNext failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> appendToQueue(List<Track> tracks) async {
    try {
      await _handler.appendToQueue(tracks);
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'appendToQueue failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> reorderQueue(int oldIndex, int newIndex) async {
    try {
      await _handler.reorderQueue(oldIndex, newIndex);
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'reorderQueue failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> removeQueueItemAt(int index) async {
    try {
      await _handler.removeQueueItemAt(index);
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'removeQueueItemAt failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> play() async {
    try {
      await _handler.play();
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack, reason: 'play failed');
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> pause() async {
    try {
      await _handler.pause();
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack, reason: 'pause failed');
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> togglePlayPause() async {
    if (_handler.isPlaying) {
      return pause();
    }
    return play();
  }

  @override
  Future<Result<void>> seek(Duration position) async {
    try {
      await _handler.seek(position);
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(error, stack, reason: 'seek failed');
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> skipToNext() async {
    try {
      await _handler.skipToNext();
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'skipToNext failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> skipToPrevious() async {
    try {
      await _handler.skipToPrevious();
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'skipToPrevious failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> skipToIndex(int index) async {
    try {
      await _handler.skipToQueueItem(index);
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'skipToIndex failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> setShuffle(bool enabled) async {
    try {
      await _handler.setShuffleEnabled(enabled);
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'setShuffle failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> setRepeatMode(RepeatMode mode) async {
    try {
      await _handler.setRepeat(mode);
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'setRepeatMode failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> setSpeed(double speed) async {
    try {
      await _handler.setSpeed(speed);
      return const Success(null);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'setSpeed failed',
      );
      return ErrorResult(PlaybackFailure(error.toString()));
    }
  }

  @override
  Future<void> dispose() => _handler.release();
}
