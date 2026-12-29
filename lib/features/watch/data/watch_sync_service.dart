// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/playback/playback_info.dart';
import 'package:ember_audio/features/player/data/media_kit_audio_handler.dart';
import 'package:ember_audio/watch/watch_bridge.dart';
import 'package:injectable/injectable.dart';

/// Synchronizes playback state with Apple Watch (watchOS) and Wear OS apps,
/// and handles incoming playback control commands from watch devices.
@lazySingleton
class WatchSyncService {
  /// Creates the watch sync service.
  WatchSyncService(this._audioHandler);

  final MediaKitAudioHandler _audioHandler;
  StreamSubscription<Track?>? _trackSub;
  StreamSubscription<PlaybackState>? _playbackSub;
  String? _lastTrackId;
  bool? _lastIsPlaying;
  int? _lastPositionMs;
  int? _lastDurationMs;
  DateTime? _lastSyncTime;

  /// Starts listening for incoming commands and playback changes.
  Future<void> initialize() async {
    WatchBridge.setMethodCallHandler(_handleWatchCommand);

    _trackSub = _audioHandler.currentTrackSubject.listen((track) {
      _syncCurrentState(track: track);
    });

    _playbackSub = _audioHandler.playbackState.listen((state) {
      _syncCurrentState(state: state);
    });

    _syncCurrentState();
  }

  void _syncCurrentState({Track? track, PlaybackState? state}) {
    final currentTrack = track ?? _audioHandler.currentTrack;
    final currentState = state ?? _audioHandler.playbackState.valueOrNull;
    final isPlaying = currentState?.playing ?? _audioHandler.isPlaying;
    final position = currentState?.position ?? Duration.zero;
    final duration = currentTrack?.duration ?? Duration.zero;

    final durationMs = duration.inMilliseconds;
    final positionMs = position.inMilliseconds;
    final trackId = currentTrack?.id ?? '';
    final now = DateTime.now();

    final trackChanged = _lastTrackId != trackId;
    final playStateChanged = _lastIsPlaying != isPlaying;
    final durationChanged = _lastDurationMs != durationMs;

    // Detect seeking or non-linear timeline jumps (> 3 seconds drift)
    final bool seekDiscontinuity;
    if (_lastSyncTime != null &&
        _lastPositionMs != null &&
        _lastIsPlaying == true &&
        isPlaying) {
      final elapsedSinceSync = now.difference(_lastSyncTime!).inMilliseconds;
      final expectedPosition = _lastPositionMs! + elapsedSinceSync;
      seekDiscontinuity = (positionMs - expectedPosition).abs() > 3000;
    } else {
      seekDiscontinuity = false;
    }

    // Periodic anchor to compensate for slight playback speed variance
    final periodicAnchorDue =
        _lastSyncTime == null ||
        now.difference(_lastSyncTime!) >= const Duration(seconds: 15);

    final shouldSync =
        trackChanged ||
        playStateChanged ||
        durationChanged ||
        seekDiscontinuity ||
        periodicAnchorDue;

    if (!shouldSync) {
      return;
    }

    _lastTrackId = trackId;
    _lastIsPlaying = isPlaying;
    _lastPositionMs = positionMs;
    _lastDurationMs = durationMs;
    _lastSyncTime = now;

    final info = PlaybackInfo(
      trackId: trackId,
      title: currentTrack?.title ?? 'No Track',
      artist: currentTrack?.artist ?? '',
      positionMs: positionMs,
      durationMs: durationMs,
      isPlaying: isPlaying,
      updatedAtMs: now.millisecondsSinceEpoch,
    );

    unawaited(WatchBridge.sendPlaybackInfo(info));
  }

  Future<void> _handleWatchCommand(String command) async {
    switch (command) {
      case 'play':
        await _audioHandler.play();
      case 'pause':
        await _audioHandler.pause();
      case 'playpause':
      case 'toggle':
        if (_audioHandler.isPlaying) {
          await _audioHandler.pause();
        } else {
          await _audioHandler.play();
        }
      case 'next':
        await _audioHandler.skipToNext();
      case 'previous':
        await _audioHandler.skipToPrevious();
    }
  }

  /// Cancels subscriptions when disposed.
  Future<void> dispose() async {
    await _trackSub?.cancel();
    await _playbackSub?.cancel();
  }
}
