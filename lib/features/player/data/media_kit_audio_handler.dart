// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

// ignore_for_file: experimental_member_use

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:ember_audio/core/config/app_config.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/connectivity_service.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/services/playback_power_mode.dart';
import 'package:ember_audio/features/assistant/data/assistant_media_search_service.dart';
import 'package:ember_audio/features/home_widgets/data/home_widget_sync_service.dart';
import 'package:ember_audio/features/library/data/media_duration_reader.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/player/data/audio_equalizer_service.dart';
import 'package:ember_audio/features/player/data/audio_loudness_analyzer.dart';
import 'package:ember_audio/features/player/data/audio_loudness_normalizer.dart';
import 'package:ember_audio/features/player/data/audio_routing_service.dart';
import 'package:ember_audio/features/player/data/playback_audio_analyzer.dart';
import 'package:ember_audio/features/player/data/playback_session_store.dart';
import 'package:ember_audio/features/player/domain/entities/sleep_timer.dart';
import 'package:ember_audio/features/playlists/data/mood_background_service.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/remote/data/services/remote_audio_tag_prober.dart';
import 'package:ember_audio/features/remote/data/services/remote_cache_manager.dart';
import 'package:ember_audio/features/remote/domain/repositories/remote_repository.dart';
import 'package:ember_audio/features/rss_feeds/domain/repositories/rss_feed_repository.dart';
import 'package:ember_audio/features/scrobbling/data/services/scrobble_service.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:get_it/get_it.dart';
import 'package:media_kit/media_kit.dart' hide Track;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:rxdart/rxdart.dart';

/// media_kit-backed [AudioHandler] for system media sessions and car surfaces.
class MediaKitAudioHandler extends BaseAudioHandler
    with QueueHandler, SeekHandler {
  /// Creates the playback handler.
  MediaKitAudioHandler({
    required LibraryRepository libraryRepository,
    required SettingsRepository settingsRepository,
    required PlaylistRepository playlistRepository,
    required HomeWidgetSyncService homeWidgetSyncService,
    required TrackTagRepository trackTagRepository,
    required RemoteRepository remoteRepository,
    required PlaybackSessionStore playbackSessionStore,
    required PlaybackPowerMode playbackPowerMode,
    AudioRoutingService? audioRoutingService,
    PlaybackAudioAnalyzer? audioAnalyzer,
    RemoteAudioTagProber? remoteAudioTagProber,
    AudioLoudnessAnalyzer? loudnessAnalyzer,
    ScrobbleService? scrobbleService,
  }) : _libraryRepository = libraryRepository,
       _settingsRepository = settingsRepository,
       _playlistRepository = playlistRepository,
       _homeWidgetSyncService = homeWidgetSyncService,
       _trackTagRepository = trackTagRepository,
       _remoteRepository = remoteRepository,
       _playbackSessionStore = playbackSessionStore,
       _playbackPowerMode = playbackPowerMode,
       _audioRoutingService =
           audioRoutingService ??
           (GetIt.I.isRegistered<AudioRoutingService>()
               ? GetIt.I<AudioRoutingService>()
               : null),
       _audioAnalyzer = audioAnalyzer ?? PlaybackAudioAnalyzer(),
       _remoteAudioTagProber =
           remoteAudioTagProber ?? const RemoteAudioTagProber(),
       _loudnessAnalyzer = loudnessAnalyzer ?? const AudioLoudnessAnalyzer(),
       _scrobbleService =
           scrobbleService ??
           (GetIt.I.isRegistered<ScrobbleService>()
               ? GetIt.I<ScrobbleService>()
               : null),
       _playerA = Player(
         configuration: const PlayerConfiguration(
           bufferSize: 128 * 1024 * 1024,
           logLevel: MPVLogLevel.error,
         ),
       ) {
    _restoringSession = true;
    _activePlayer = _playerA;
    _bindStreamsForPlayer(_playerA);
    _isForeground = _playbackPowerMode.isForeground;
    _powerModeSub = _playbackPowerMode.foregroundStream.listen((foreground) {
      _isForeground = foreground;
      _refreshVisualizerPipeline();
      if (!foreground && _hasRestoredSession && !_restoringSession) {
        // Snapshot queue/position once when leaving the UI; skip continuous
        // position-debounced saves while backgrounded.
        _scheduleSessionSave(immediate: true);
      }
    });
    _routeDisconnectedSub = _audioRoutingService?.deviceDisconnectedStream
        .listen((_) {
          if (isPlaying) {
            _audioDeviceFailedWhilePaused = true;
            _wasPlayingBeforeInterruption = false;
            unawaited(_pauseInternal(clearInterruptionResume: true));
          }
        });
    _initAudioSession();
    unawaited(_loadSettingsAndRestoreSession());
    // Register after construction so we can close over `this` and search the
    // in-memory queue to resolve a file path to a track ID.  This is only
    // invoked when the audio decoder explicitly reports "No audio track" —
    // meaning the file is definitively unplayable rather than a transient error.
    _audioAnalyzer.onUnreadableFile = _onAnalyzerUnreadableFile;
  }

  final LibraryRepository _libraryRepository;
  final SettingsRepository _settingsRepository;
  final PlaylistRepository _playlistRepository;
  final HomeWidgetSyncService _homeWidgetSyncService;
  final TrackTagRepository _trackTagRepository;
  final RemoteRepository _remoteRepository;
  final PlaybackSessionStore _playbackSessionStore;
  final PlaybackPowerMode _playbackPowerMode;
  final PlaybackAudioAnalyzer _audioAnalyzer;
  final RemoteAudioTagProber _remoteAudioTagProber;
  final AudioRoutingService? _audioRoutingService;
  Player _playerA;
  Player? _playerB;

  final BehaviorSubject<Track?> currentTrackSubject =
      BehaviorSubject<Track?>.seeded(null);
  final BehaviorSubject<List<Track>> trackQueueSubject =
      BehaviorSubject<List<Track>>.seeded(const []);
  late final BehaviorSubject<List<double>> amplitudeSubject =
      BehaviorSubject<List<double>>.seeded(
        List<double>.filled(32, 0.05),
        onListen: _refreshVisualizerPipeline,
        onCancel: () {
          _amplitudeTimer?.cancel();
        },
      );
  final PublishSubject<String> errorSubject = PublishSubject<String>();
  final BehaviorSubject<SleepTimerState> _sleepTimerSubject =
      BehaviorSubject<SleepTimerState>.seeded(const SleepTimerState());

  /// Stream of sleep timer state and countdown updates.
  Stream<SleepTimerState> get sleepTimerStream => _sleepTimerSubject.stream;

  /// Current sleep timer snapshot.
  SleepTimerState get sleepTimer => _sleepTimerSubject.value;

  Timer? _sleepTimerCountdown;
  bool _sleepTimerFadeActive = false;

  List<Track> _trackQueue = [];
  List<Track> _originalQueue = [];
  int _index = 0;
  bool _shuffle = false;
  RepeatMode _repeatMode = .off;
  VisualizerStyle _visualizerStyle = .bars;
  Timer? _amplitudeTimer;
  Timer? _fadeTimer;
  bool _audioDeviceFailedWhilePaused = false;

  /// Whether mpv failed to open the audio output device while paused/staging.
  @visibleForTesting
  bool get audioDeviceFailedWhilePaused => _audioDeviceFailedWhilePaused;

  void _emitTrackQueue() {
    trackQueueSubject.add(List<Track>.unmodifiable(_trackQueue));
  }

  bool _isFading = false;
  bool _crossfade = false;
  bool _normalizeVolume = false;
  NormalizationLevel _normalizationLevel = NormalizationLevel.normal;
  double _currentTrackTargetVolume = 100.0;
  NormalizationResult? _currentNormalizationResult;
  final AudioLoudnessNormalizer _normalizer = const AudioLoudnessNormalizer();
  final AudioLoudnessAnalyzer _loudnessAnalyzer;
  final Set<String> _analyzingTrackIds = {};
  final ScrobbleService? _scrobbleService;
  PlayerSettingsEntity _settings = PlayerSettingsEntity.defaults;
  bool _resumePlayback = true;
  AudioQuality _streamingQuality = .lossless;
  bool _visualizerActive = false;
  bool _isForeground = true;
  final Random _random = Random();
  StreamSubscription<PlayerSettingsEntity>? _settingsSub;
  StreamSubscription<AudioInterruptionEvent>? _interruptionSub;
  StreamSubscription<void>? _becomingNoisySub;
  StreamSubscription<AudioDevicesChangedEvent>? _devicesChangedSub;
  StreamSubscription<void>? _routeDisconnectedSub;
  StreamSubscription<bool>? _powerModeSub;
  final Map<Player, List<StreamSubscription<dynamic>>> _playerSubs = {};
  final Map<Player, Future<void>> _playerConfigFutures = {};
  DateTime _lastExternalSync = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastSessionSave = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastPositionBroadcast = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _sessionSaveTimer;
  Timer? _durationDebounceTimer;
  Timer? _prefetchTimer;
  final Set<String> _prefetchedTrackIds = {};
  bool _restoringSession = true;
  bool _hasRestoredSession = false;
  bool _externalSyncInFlight = false;
  bool _externalSyncQueued = false;
  bool _wasPlayingBeforeInterruption = false;

  bool _hasScrubbedOrSkipped = false;
  bool _isCurrentMediaNetworkStream = false;
  Duration? _lastAdvancingPosition;
  String? _trackedTrackId;
  String? _pendingAnalyzerPath;
  Duration? _pendingResumePosition;
  String? _reconcilingTrackId;

  /// Optional assistant media search service for Siri / Google Assistant requests.
  AssistantMediaSearchService? assistantMediaSearchService;

  static const _amplitudeInterval = Duration(milliseconds: 100);
  static const _positionBroadcastInterval = Duration(milliseconds: 250);

  int _prematureEndRetryCount = 0;
  Duration _lastPrematurePosition = Duration.zero;
  String? _prematureTrackId;

  void _resetPlaybackTracking(String? trackId) {
    if (_trackedTrackId != trackId) {
      _reconcilingTrackId = null;
      _prematureEndRetryCount = 0;
      _lastPrematurePosition = Duration.zero;
      _prematureTrackId = trackId;
    }
    _trackedTrackId = trackId;
    _hasScrubbedOrSkipped = false;
    _lastAdvancingPosition = null;
  }

  /// Called by [PlaybackAudioAnalyzer] when the audio decoder reports that a
  /// file contains no audio track (i.e. the import succeeded at the file level
  /// but the codec found nothing playable).  We persist this as corrupted so
  /// the UI can surface it correctly on the next library load.
  void _onAnalyzerUnreadableFile(String path) {
    final track = _trackQueue
        .where(
          (t) =>
              t.path == path ||
              (_pendingAnalyzerPath == path && t.id == currentTrack?.id),
        )
        .firstOrNull;
    if (track == null) return;
    unawaited(_libraryRepository.markTrackCorrupted(track.id));
  }

  /// Target playback volume based on loudness normalization (0.0 to 100.0).
  double get _targetVolume =>
      _normalizeVolume ? _currentTrackTargetVolume : 100.0;

  /// Exposes the active track's loudness normalization result.
  NormalizationResult? get currentNormalizationResult =>
      _currentNormalizationResult;

  /// Re-evaluates and applies loudness normalization for [track].
  Future<void> _updateNormalizationForTrack(
    Track? track, {
    String? mediaPath,
    Map<String, String>? rawTags,
    bool applyImmediately = true,
    bool allowNetworkProbe = true,
  }) async {
    if (track == null || !_normalizeVolume) {
      _currentTrackTargetVolume = 100.0;
      _currentNormalizationResult = null;
      if (applyImmediately && !_isFading) {
        _player.setVolume(100.0);
      }
      return;
    }

    try {
      Map<String, String> tags = rawTags ?? {};
      if (tags.isEmpty) {
        final tagsResult = await _trackTagRepository.getTagsForTrack(track.id);
        tags = tagsResult.fold(
          onSuccess: (list) => {for (final e in list) e.tagTypeId: e.value},
          onFailure: (_) => const <String, String>{},
        );

        final path = mediaPath ?? track.path;
        if (allowNetworkProbe &&
            tags.isEmpty &&
            (path.startsWith('http://') || path.startsWith('https://'))) {
          try {
            final probeResult = await _remoteAudioTagProber.probeStream(
              path,
              timeout: const Duration(milliseconds: 1500),
            );
            if (probeResult.rawTags.isNotEmpty) {
              tags = probeResult.rawTags;
              unawaited(
                _trackTagRepository.syncTagsFromFile(
                  track.id,
                  track.path,
                  probeResult.rawTags,
                ),
              );
            }
          } catch (_) {}
        }
      }

      final isAlbumContext = _isAlbumQueueContext();

      final result = _normalizer.calculateGain(
        tags: tags,
        level: _normalizationLevel,
        isAlbumContext: isAlbumContext,
        isShuffle: _shuffle,
      );

      _currentNormalizationResult = result;
      _currentTrackTargetVolume = result.targetVolume;

      if (applyImmediately && !_isFading) {
        _player.setVolume(_currentTrackTargetVolume);
      }

      if (result.sourceLufs != null && !tags.containsKey('LUFS')) {
        final lufsStr = '${result.sourceLufs!.toStringAsFixed(2)} LUFS';
        unawaited(
          _trackTagRepository.upsertTags(track.id, {
            'LUFS': lufsStr,
            'TRACK_LOUDNESS': lufsStr,
          }),
        );
      }

      // If the track lacks loudness metadata and is a local file, trigger on-device loudness analysis.
      if (result.sourceLufs == null && !track.isRemote) {
        _triggerOnDeviceLoudnessAnalysis(track);
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Normalization failed for track ${track.id}',
      );
      _currentTrackTargetVolume = 100.0;
      if (applyImmediately && !_isFading) {
        _player.setVolume(100.0);
      }
    }
  }

  /// Triggers background on-device loudness analysis for untagged local [track].
  void _triggerOnDeviceLoudnessAnalysis(Track track) {
    if (track.isRemote || _analyzingTrackIds.contains(track.id)) return;
    final file = File(track.path);
    if (!file.existsSync()) return;

    _analyzingTrackIds.add(track.id);

    unawaited(() async {
      try {
        final measurement = await _loudnessAnalyzer.analyzeTrack(
          track: track,
          tagRepository: _trackTagRepository,
        );

        if (measurement != null) {
          // If this track is still currently playing and normalization is on,
          // smoothly update player volume to the calculated target volume.
          final current = currentTrack;
          if (current != null && current.id == track.id && _normalizeVolume) {
            final isAlbumContext = _isAlbumQueueContext();
            final updatedResult = _normalizer.calculateGain(
              tags: {
                'LUFS': '${measurement.integratedLufs.toStringAsFixed(2)} LUFS',
                'TRACK_LOUDNESS':
                    '${measurement.integratedLufs.toStringAsFixed(2)} LUFS',
                'REPLAYGAIN_TRACK_GAIN':
                    '${measurement.replayGainDb.toStringAsFixed(2)} dB',
                'REPLAYGAIN_TRACK_PEAK': measurement.peakLinear.toStringAsFixed(
                  4,
                ),
              },
              level: _normalizationLevel,
              isAlbumContext: isAlbumContext,
              isShuffle: _shuffle,
              analyzedPeak: measurement.peakLinear,
              analyzedLufs: measurement.integratedLufs,
            );

            _currentNormalizationResult = updatedResult;
            _currentTrackTargetVolume = updatedResult.targetVolume;
            if (!_isFading) {
              _player.setVolume(_currentTrackTargetVolume);
            }
          }
        }
      } catch (error, stack) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'Background loudness analysis failed for track ${track.id}',
        );
      } finally {
        _analyzingTrackIds.remove(track.id);
      }
    }());
  }

  Track? _resolveUpcomingTrack() {
    if (_trackQueue.isEmpty) return null;
    final nextIndex = _index + 1;
    if (nextIndex < _trackQueue.length) {
      return _trackQueue[nextIndex];
    }
    if (_repeatMode == .all && _trackQueue.length > 1) {
      return _trackQueue[0];
    }
    return null;
  }

  /// Pre-analyzes upcoming local tracks in the queue so loudness metadata
  /// is already available before playback begins.
  void _preloadUpcomingTrackLoudness() {
    if (!_normalizeVolume || _trackQueue.isEmpty) return;
    final nextTrack = _resolveUpcomingTrack();
    if (nextTrack == null) return;
    if (nextTrack.isRemote || _analyzingTrackIds.contains(nextTrack.id)) return;

    unawaited(() async {
      try {
        final tagsResult = await _trackTagRepository.getTagsForTrack(
          nextTrack.id,
        );

        var hasLoudnessTag = false;
        if (tagsResult is Success<List<TrackTagEntry>>) {
          hasLoudnessTag = tagsResult.value.any((entry) {
            final upper = entry.tagTypeId.toUpperCase();
            return upper.contains('GAIN') ||
                upper.contains('LUFS') ||
                upper.contains('LOUDNESS');
          });
        }
        if (!hasLoudnessTag) {
          _triggerOnDeviceLoudnessAnalysis(nextTrack);
        }
      } catch (_) {}
    }());
  }

  void _preloadUpcomingTrack() {
    _preloadUpcomingTrackLoudness();
    _scheduleUpcomingTrackPrefetch();
  }

  void _scheduleUpcomingTrackPrefetch({bool immediate = false}) {
    _prefetchTimer?.cancel();
    final nextTrack = _resolveUpcomingTrack();
    if (nextTrack == null) return;
    if (nextTrack.isPodcast) return;
    if (_prefetchedTrackIds.contains(nextTrack.id)) return;

    if (immediate) {
      _runPrefetchFor(nextTrack);
    } else {
      _prefetchTimer = Timer(const Duration(seconds: 6), () {
        _runPrefetchFor(nextTrack);
      });
    }
  }

  void _triggerImmediatePrefetchIfPending() {
    final nextTrack = _resolveUpcomingTrack();
    if (nextTrack == null) return;
    if (_prefetchedTrackIds.contains(nextTrack.id)) return;
    _scheduleUpcomingTrackPrefetch(immediate: true);
  }

  void _runPrefetchFor(Track nextTrack) {
    if (nextTrack.isPodcast) return;
    final currentNext = _resolveUpcomingTrack();
    if (currentNext == null || currentNext.id != nextTrack.id) return;
    if (_prefetchedTrackIds.contains(nextTrack.id)) return;

    if (_prefetchedTrackIds.length > 200) {
      _prefetchedTrackIds.clear();
    }
    _prefetchedTrackIds.add(nextTrack.id);
    unawaited(() async {
      try {
        final res = await _remoteRepository.prefetchTrack(nextTrack);
        if (res is Success<String>) {
          _preloadUpcomingTrackLoudness();
        } else {
          // Allow retry on transient failures (e.g. brief network hiccup).
          _prefetchedTrackIds.remove(nextTrack.id);
        }
      } catch (_) {
        _prefetchedTrackIds.remove(nextTrack.id);
      }
    }());
  }

  void _setMoodStreamingActive(bool active) {
    if (GetIt.I.isRegistered<MoodBackgroundService>()) {
      GetIt.I<MoodBackgroundService>().setStreamingActive(active);
    }
  }

  /// Determines if the current playback queue constitutes an album listening session.
  bool _isAlbumQueueContext() {
    if (_shuffle || _trackQueue.isEmpty) return false;
    final current =
        currentTrack ??
        (_index < _trackQueue.length ? _trackQueue[_index] : null);
    if (current == null) return false;
    final currentAlbum = current.album.trim();
    if (currentAlbum.isEmpty) return false;

    var sameAlbumCount = 0;
    for (final t in _trackQueue) {
      if (t.album.trim().toLowerCase() == currentAlbum.toLowerCase()) {
        sameAlbumCount++;
      }
    }
    return sameAlbumCount >= 2;
  }

  /// Current domain track.
  Track? get currentTrack => currentTrackSubject.valueOrNull;

  /// Whether audio is playing.
  bool get isPlaying => playbackState.valueOrNull?.playing ?? false;

  /// Domain queue snapshot.
  List<Track> get trackQueue => List.unmodifiable(_trackQueue);

  /// Exposes the underlying active media_kit player for advanced callers.
  Player get mediaPlayer => _player;

  /// Primary active player.
  late Player _activePlayer;

  /// Secondary player used for crossfading (null until crossfade needs it).
  Player? _fadePlayer;

  /// Returns the current active player.
  Player get _player => _activePlayer;

  /// Whether the visualizer pipeline is allowed to run (UI-visible visualizer).
  bool get _shouldRunVisualizer =>
      _visualizerActive &&
      _isForeground &&
      isPlaying &&
      amplitudeSubject.hasListener;

  /// Enables or disables the visualizer FFT/waveform pipeline.
  ///
  /// Call with `true` only when Now Playing is showing the visualizer and the
  /// app is able to display it. Audio playback is unaffected.
  void setVisualizerActive(bool active) {
    if (_visualizerActive == active) {
      return;
    }
    _visualizerActive = active;
    _refreshVisualizerPipeline();
  }

  void _refreshVisualizerPipeline() {
    if (_shouldRunVisualizer) {
      _ensureAnalyzerPrepared();
      _startAmplitudeTicker();
    } else {
      _amplitudeTimer?.cancel();
      // Drop large PCM only when UI cannot show the visualizer (background or
      // visualizer mode off). Keep it across pause so resume stays snappy.
      if (!_isForeground || !_visualizerActive) {
        _audioAnalyzer.clear();
      }
    }
  }

  void _ensureAnalyzerPrepared() {
    final path = _pendingAnalyzerPath ?? currentTrack?.path;
    if (path == null || path.isEmpty) {
      return;
    }
    if (path.startsWith('remote://') ||
        path.startsWith('http://') ||
        path.startsWith('https://')) {
      _audioAnalyzer.clear();
      return;
    }
    unawaited(_audioAnalyzer.prepare(path));
  }

  /// Current in-memory playback speed (reset on app launch).
  double _speed = 1.0;

  /// Current playback speed.
  double get speed => _speed;

  Future<void> _ensureFadePlayer() async {
    if (_fadePlayer != null) {
      return;
    }
    final secondary = Player(
      configuration: const PlayerConfiguration(
        bufferSize: 128 * 1024 * 1024,
        logLevel: MPVLogLevel.error,
      ),
    );
    _playerB = secondary;
    _fadePlayer = secondary;
    _bindStreamsForPlayer(secondary);
    if (_speed != 1.0) {
      await secondary.setRate(_speed);
    }
  }

  Future<void> _releaseSecondaryPlayer() async {
    if (_isFading) {
      return;
    }
    final secondary = _fadePlayer;
    if (secondary == null) {
      return;
    }
    if (_activePlayer == secondary) {
      return;
    }
    _fadePlayer = null;
    if (_playerA == secondary) {
      // Active media lives on _playerB — promote it to _playerA.
      _playerA = _activePlayer;
      _playerB = null;
    } else {
      _playerB = null;
    }
    await _cancelPlayerSubs(secondary);
    try {
      await secondary.stop();
    } catch (_) {}
    await secondary.dispose();
  }

  Future<void> _cancelPlayerSubs(Player player) async {
    _playerConfigFutures.remove(player);
    final subs = _playerSubs.remove(player);
    if (subs == null) return;
    for (final sub in subs) {
      await sub.cancel();
    }
  }

  /// Skip/rewind step duration used for RSS podcast lock-screen and media
  /// center transport controls.
  static const Duration podcastSkipInterval = Duration(seconds: 10);

  /// Media control for rewinding 10 seconds in system lock-screen and media
  /// center surfaces.
  static const MediaControl rewind10Control = MediaControl(
    androidIcon: 'drawable/ic_replay_10',
    label: 'Rewind 10s',
    action: MediaAction.rewind,
  );

  /// Media control for skipping forward 10 seconds in system lock-screen and
  /// media center surfaces.
  static const MediaControl forward10Control = MediaControl(
    androidIcon: 'drawable/ic_forward_10',
    label: 'Forward 10s',
    action: MediaAction.fastForward,
  );

  /// Default system actions published to iOS/Android media sessions.
  ///
  /// Includes `play`, `pause`, and `playPause` so lock-screen and external
  /// remote command centers keep the Play button enabled across pauses and
  /// audio-route transitions (such as CarPlay disconnects).
  @visibleForTesting
  static const Set<MediaAction> defaultSystemActions = {
    MediaAction.play,
    MediaAction.pause,
    MediaAction.playPause,
    MediaAction.skipToNext,
    MediaAction.skipToPrevious,
    MediaAction.seek,
    MediaAction.seekForward,
    MediaAction.seekBackward,
    MediaAction.setShuffleMode,
    MediaAction.setRepeatMode,
  };

  /// System actions published when 10-second rewind/skip-forward controls are
  /// preferred over previous/next track controls.
  ///
  /// Omits [MediaAction.skipToPrevious] and [MediaAction.skipToNext] so iOS
  /// `MPRemoteCommandCenter` and Android 13+ MediaStyle notifications display
  /// the 10-second rewind and skip-forward buttons in the primary flanking
  /// transport slots instead of previous/next.
  @visibleForTesting
  static const Set<MediaAction> skipRewindSystemActions = {
    MediaAction.play,
    MediaAction.pause,
    MediaAction.playPause,
    MediaAction.rewind,
    MediaAction.fastForward,
    MediaAction.seek,
    MediaAction.seekForward,
    MediaAction.seekBackward,
    MediaAction.setShuffleMode,
    MediaAction.setRepeatMode,
  };

  /// Returns `true` when system lock-screen and media center surfaces should
  /// show 10-second rewind/skip-forward controls instead of previous/next.
  @visibleForTesting
  static bool shouldUseSkipRewindControls({
    required bool isPodcast,
    required bool preferSkipRewindControls,
  }) => isPodcast && preferSkipRewindControls;

  /// Resolves the transport [MediaControl] list for the current playback state.
  @visibleForTesting
  static List<MediaControl> resolveMediaControls({
    required bool playing,
    required bool useSkipRewindControls,
  }) {
    final playPause = playing ? MediaControl.pause : MediaControl.play;
    if (useSkipRewindControls) {
      return [rewind10Control, playPause, forward10Control];
    }
    return [MediaControl.skipToPrevious, playPause, MediaControl.skipToNext];
  }

  /// Resolves the [MediaAction] set for the current playback state.
  @visibleForTesting
  static Set<MediaAction> resolveSystemActions({
    required bool useSkipRewindControls,
  }) => useSkipRewindControls ? skipRewindSystemActions : defaultSystemActions;

  /// Computes a clamped relative seek target for [currentPosition] + [offset].
  ///
  /// Only clamps to [totalDuration] when a positive duration is known so
  /// podcasts with unprobed zero duration still seek forward cleanly.
  @visibleForTesting
  static Duration resolveRelativeSeekTarget({
    required Duration currentPosition,
    required Duration offset,
    required Duration totalDuration,
  }) {
    var target = currentPosition + offset;
    if (target < Duration.zero) {
      return Duration.zero;
    }
    if (totalDuration > Duration.zero && target > totalDuration) {
      return totalDuration;
    }
    return target;
  }

  bool get _useSkipRewindControls => shouldUseSkipRewindControls(
    isPodcast: currentTrack?.isPodcast ?? false,
    preferSkipRewindControls: _settings.rssPreferSkipRewindControls,
  );

  List<MediaControl> _currentControls({required bool playing}) =>
      resolveMediaControls(
        playing: playing,
        useSkipRewindControls: _useSkipRewindControls,
      );

  Set<MediaAction> get _currentSystemActions =>
      resolveSystemActions(useSkipRewindControls: _useSkipRewindControls);

  /// Default mpv properties applied to every player instance for remote streaming.
  ///
  /// Deliberately omits `reconnect_streamed=1` and leaves `demuxer-lavf-o` at
  /// `media_kit`'s defaults: forcing FFmpeg to reconnect on non-seekable or
  /// transcoded HTTP streams causes the server to resend from byte 0 into the
  /// active demuxer, making audio loop back to 0:00 while `time-pos` keeps
  /// advancing.
  @visibleForTesting
  static const Map<String, String> mpvStreamProperties = {
    'stream-lavf-o':
        'reconnect=1,reconnect_delay_max=5,reconnect_on_network_error=1',
    'network-timeout': '15',
    'cache': 'yes',
    'cache-pause': 'yes',
    'cache-pause-initial': 'no',
    'demuxer-readahead-secs': '600',
    'cache-secs': '600',
    'demuxer-max-bytes': '134217728',
    'demuxer-max-back-bytes': '33554432',
    'keep-open': 'yes',
  };

  /// Applies [mpvStreamProperties] and [audioFilter] via [setProperty].
  @visibleForTesting
  static Future<void> applyMpvConfiguration(
    Future<void> Function(String key, String value) setProperty, {
    String audioFilter = '',
  }) async {
    for (final entry in mpvStreamProperties.entries) {
      try {
        await setProperty(entry.key, entry.value);
      } catch (_) {}
    }
    try {
      await setProperty('af', audioFilter);
    } catch (_) {}
  }

  Future<void> _configureMpvPlayer(Player player) async {
    final dynamic platform = player.platform;
    if (platform == null) return;
    await applyMpvConfiguration((key, value) async {
      await platform.setProperty(key, value);
    }, audioFilter: _currentEqualizerAf);
  }

  /// Returns `true` when [uri] is streamed over HTTP/HTTPS rather than read
  /// from a local, downloaded, or cached file.
  @visibleForTesting
  static bool isNetworkStreamUri(String uri) =>
      uri.startsWith('http://') || uri.startsWith('https://');

  /// Computes the [AudioProcessingState] and `bufferedPosition` to publish for
  /// a playback update, suppressing buffering indicators for local/downloaded
  /// files.
  @visibleForTesting
  static ({AudioProcessingState processingState, Duration bufferedPosition})
  resolveBufferingState({
    required bool isNetworkStream,
    required bool buffering,
    required Duration buffer,
  }) {
    if (!isNetworkStream) {
      return (
        processingState: AudioProcessingState.ready,
        bufferedPosition: Duration.zero,
      );
    }
    return (
      processingState: buffering
          ? AudioProcessingState.buffering
          : AudioProcessingState.ready,
      bufferedPosition: buffer,
    );
  }

  /// Returns `true` when [currentProcessingState] is `buffering` even though
  /// playback is active (either `playerBuffering` already cleared or playback
  /// position has advanced past [previousPosition]).
  @visibleForTesting
  static bool shouldClearBufferingOnPositionTick({
    required AudioProcessingState currentProcessingState,
    required bool isPlaying,
    required bool playerBuffering,
    required Duration position,
    required Duration? previousPosition,
  }) {
    if (currentProcessingState != AudioProcessingState.buffering ||
        !isPlaying) {
      return false;
    }
    if (!playerBuffering) {
      return true;
    }
    return previousPosition != null && position > previousPosition;
  }

  /// Returns `true` when [error] represents a benign audio output device notice
  /// from mpv (such as CoreAudio/AudioUnit failing to initialize while AVAudioSession
  /// is inactive prior to active playback, or an output route disconnecting).
  @visibleForTesting
  static bool isAudioDeviceInitializationError(String error) {
    final lower = error.toLowerCase();
    return lower.contains('could not open/initialize audio device') ||
        lower.contains('audio device -> no sound') ||
        (lower.contains('audio device') && lower.contains('no sound')) ||
        lower.contains('failed to open audio device') ||
        lower.contains('audio device removed') ||
        lower.contains('audio device unavailable') ||
        lower.contains('audio output device error') ||
        lower.contains('audio output failed');
  }

  void _bindStreamsForPlayer(Player player) {
    _playerConfigFutures[player] = _configureMpvPlayer(player);
    final subs = <StreamSubscription<dynamic>>[];
    _playerSubs[player] = subs;

    subs.add(
      player.stream.buffering.listen((buffering) {
        if (player != _activePlayer) return;
        if (buffering) {
          _lastAdvancingPosition = null;
        }
        final current = playbackState.value;
        if (current.processingState == AudioProcessingState.error) return;
        final resolved = resolveBufferingState(
          isNetworkStream: _isCurrentMediaNetworkStream,
          buffering: buffering,
          buffer: player.state.buffer,
        );
        if (current.processingState != resolved.processingState ||
            current.bufferedPosition != resolved.bufferedPosition) {
          playbackState.add(
            current.copyWith(
              processingState: resolved.processingState,
              bufferedPosition: resolved.bufferedPosition,
            ),
          );
        }
      }),
    );

    subs.add(
      player.stream.buffer.listen((buffer) {
        if (player != _activePlayer) return;
        final current = playbackState.value;
        final effectiveBuffer = _isCurrentMediaNetworkStream
            ? buffer
            : Duration.zero;
        if (current.bufferedPosition != effectiveBuffer) {
          playbackState.add(
            current.copyWith(bufferedPosition: effectiveBuffer),
          );
        }
      }),
    );

    subs.add(
      player.stream.playing.listen((playing) {
        if (player != _activePlayer) return;
        final resolved = resolveBufferingState(
          isNetworkStream: _isCurrentMediaNetworkStream,
          buffering: player.state.buffering && _lastAdvancingPosition == null,
          buffer: player.state.buffer,
        );
        playbackState.add(
          playbackState.value.copyWith(
            playing: playing,
            controls: _currentControls(playing: playing),
            systemActions: _currentSystemActions,
            shuffleMode: _audioServiceShuffleMode,
            repeatMode: _audioServiceRepeatMode,
            processingState: resolved.processingState,
            bufferedPosition: resolved.bufferedPosition,
            updatePosition: player.state.position,
            // Tells Android Auto which queue row to highlight and scroll to.
            queueIndex: _index,
          ),
        );
        _syncExternalSurfaces();
        _refreshVisualizerPipeline();
      }),
    );

    subs.add(
      player.stream.position.listen((position) {
        if (player != _activePlayer) return;
        final pending = _pendingResumePosition;
        if (pending != null) {
          if (position >= pending - const Duration(seconds: 1)) {
            _pendingResumePosition = null;
          } else if (!_player.state.playing) {
            // Position tick emitted while still buffering/opening in paused state;
            // do not let a premature 0-tick overwrite the restored position in UI or storage.
            return;
          }
        }
        final previousPosition = _lastAdvancingPosition;
        _lastAdvancingPosition = position;

        var currentState = playbackState.value;
        final shouldPromoteToReady =
            (currentState.processingState == AudioProcessingState.error &&
                player.state.playing) ||
            shouldClearBufferingOnPositionTick(
              currentProcessingState: currentState.processingState,
              isPlaying: player.state.playing,
              playerBuffering: player.state.buffering,
              position: position,
              previousPosition: previousPosition,
            );
        if (shouldPromoteToReady) {
          currentState = currentState.copyWith(
            processingState: AudioProcessingState.ready,
            queueIndex: _index,
            updatePosition: position,
          );
          playbackState.add(currentState);
          _lastPositionBroadcast = DateTime.now();
        } else {
          final now = DateTime.now();
          if (now.difference(_lastPositionBroadcast) >=
              _positionBroadcastInterval) {
            // Throttle system/UI position fan-out; threshold checks stay per-tick.
            playbackState.add(currentState.copyWith(updatePosition: position));
            _lastPositionBroadcast = now;
          }
        }
        _checkNaturalEndFadeOut(position);
        final dur = player.state.duration;
        if (dur > Duration.zero &&
            position >= dur - const Duration(seconds: 25)) {
          _triggerImmediatePrefetchIfPending();
        }
        _scheduleSessionSave();
        _syncExternalSurfaces(throttle: true);
        final curTrack = currentTrack;
        if (curTrack != null) {
          if (curTrack.isPodcast) {
            _updatePodcastProgress(curTrack, position);
          }
          unawaited(
            _scrobbleService?.onTrackPlaybackProgress(curTrack, position),
          );
        }
      }),
    );

    subs.add(
      player.stream.duration.listen((duration) {
        if (player != _activePlayer) return;
        if (duration <= Duration.zero) return;

        final track = currentTrack;
        final isRemote =
            track != null &&
            (track.source == TrackSource.remote ||
                track.source == TrackSource.sftp ||
                track.path.startsWith('remote://') ||
                track.path.startsWith('http://') ||
                track.path.startsWith('https://'));

        if (track != null && track.durationMs > 0) {
          final knownDuration = Duration(milliseconds: track.durationMs);
          // When streaming a remote track, mpv progressively buffers packets
          // and reports increasing durations (e.g. 2s, 5s... up to total length).
          // Ignore any duration <= knownDuration to avoid overwriting the known
          // duration and causing CarPlay shuffle/repeat icons to blink.
          if (duration <= knownDuration) {
            return;
          }

          // If the player discovers a significantly longer duration (> 3s longer),
          // debounce the update if remote so we don't spam while buffering.
          if ((duration - knownDuration) > const Duration(seconds: 3)) {
            if (isRemote) {
              _durationDebounceTimer?.cancel();
              _durationDebounceTimer = Timer(
                const Duration(milliseconds: 1200),
                () {
                  if (player != _activePlayer || currentTrack?.id != track.id) {
                    return;
                  }
                  final item = mediaItem.valueOrNull;
                  if (item != null) {
                    mediaItem.add(item.copyWith(duration: duration));
                  }
                  unawaited(_persistDurationIfMissing(duration));
                },
              );
            } else {
              final item = mediaItem.valueOrNull;
              if (item != null) {
                mediaItem.add(item.copyWith(duration: duration));
              }
              unawaited(_persistDurationIfMissing(duration));
            }
          }
          return;
        }

        // When track has no known duration (durationMs <= 0):
        if (isRemote) {
          // For remote streams without initial duration metadata, mpv reports
          // progressively increasing durations on every demuxed chunk. Debounce
          // updates until duration stabilizes at the maximum length.
          _durationDebounceTimer?.cancel();
          _durationDebounceTimer = Timer(
            const Duration(milliseconds: 1200),
            () {
              if (player != _activePlayer || currentTrack?.id != track.id) {
                return;
              }
              final item = mediaItem.valueOrNull;
              if (item != null) {
                mediaItem.add(item.copyWith(duration: duration));
              }
              unawaited(_persistDurationIfMissing(duration));
            },
          );
        } else {
          // Local files without duration: apply probed duration directly.
          final item = mediaItem.valueOrNull;
          if (item != null) {
            mediaItem.add(item.copyWith(duration: duration));
          }
          unawaited(_persistDurationIfMissing(duration));
        }
      }),
    );

    subs.add(
      player.stream.completed.listen((completed) async {
        _durationDebounceTimer?.cancel();
        _durationDebounceTimer = null;
        if (!completed || player != _activePlayer) {
          return;
        }

        final current = currentTrack;

        if (_sleepTimerSubject.value.isActive &&
            _sleepTimerSubject.value.mode == SleepTimerMode.endOfTrack) {
          await cancelSleepTimer();
          if (current != null) {
            unawaited(_libraryRepository.incrementPlayCount(current.id));
          }
          await pause();
          return;
        }
        final position = player.state.position;
        final trackDurationMs = current?.durationMs ?? 0;
        final playerDurationMs = player.state.duration.inMilliseconds;
        final effectiveDurationMs = trackDurationMs > 0
            ? trackDurationMs
            : playerDurationMs;

        final isRemoteTrack =
            current != null &&
            (current.source == TrackSource.remote ||
                current.source == TrackSource.sftp ||
                current.path.startsWith('remote://') ||
                current.path.startsWith('http://') ||
                current.path.startsWith('https://'));

        // Guard against premature stream EOF from remote servers (e.g. Navidrome dropped connection).
        // If a remote track fires completed with significant time remaining, resume playback
        // from the current position instead of prematurely advancing to the next track.
        if (isRemoteTrack && effectiveDurationMs > 5000) {
          final remainingMs = effectiveDurationMs - position.inMilliseconds;
          if (remainingMs > 4000) {
            if (_prematureTrackId == current.id &&
                (position - _lastPrematurePosition).inSeconds.abs() > 5) {
              _prematureEndRetryCount = 0;
            }
            _prematureTrackId = current.id;
            _lastPrematurePosition = position;

            if (_prematureEndRetryCount < 3) {
              _prematureEndRetryCount++;
              CrashlyticsService.recordNonFatal(
                StateError(
                  'Premature remote stream EOF for "${current.title}" at '
                  '${position.inSeconds}s/${effectiveDurationMs ~/ 1000}s '
                  '($remainingMs ms remaining). Resuming stream (attempt $_prematureEndRetryCount/3).',
                ),
                StackTrace.current,
                reason: 'Remote stream premature completion recovery',
              );
              await Future<void>.delayed(
                Duration(milliseconds: 350 * _prematureEndRetryCount),
              );
              if (player != _activePlayer || currentTrack?.id != current.id) {
                return;
              }
              await _loadIndex(
                _index,
                autoplay: true,
                initialPosition: position,
                isNaturalEnd: false,
              );
              return;
            } else {
              CrashlyticsService.recordNonFatal(
                StateError(
                  'Premature remote stream EOF retries exhausted for "${current.title}" '
                  'at ${position.inSeconds}s/${effectiveDurationMs ~/ 1000}s.',
                ),
                StackTrace.current,
                reason: 'Remote stream premature completion retries exhausted',
              );
              errorSubject.add(
                'Streaming connection interrupted for "${current.title}".',
              );
              playbackState.add(
                playbackState.value.copyWith(
                  processingState: AudioProcessingState.error,
                  queueIndex: _index,
                ),
              );
              await pause();
              return;
            }
          }
        }

        if (_repeatMode == .one) {
          if (current != null) {
            unawaited(_libraryRepository.incrementPlayCount(current.id));
          }
          _resetPlaybackTracking(currentTrack?.id);
          if (isRemoteTrack) {
            await _loadIndex(_index, autoplay: true, isNaturalEnd: false);
          } else {
            await seek(Duration.zero);
            await play();
          }
          return;
        }
        if (_index < _trackQueue.length - 1) {
          await _loadIndex(_index + 1, autoplay: true, isNaturalEnd: true);
        } else if (_repeatMode == .all && _trackQueue.isNotEmpty) {
          await _loadIndex(0, autoplay: true, isNaturalEnd: true);
        } else {
          if (current != null) {
            unawaited(_libraryRepository.incrementPlayCount(current.id));
          }
          await pause();
        }
      }),
    );

    subs.add(
      player.stream.error.listen((error) {
        if (player != _activePlayer) return;

        final errorStr = error.toString();
        final errorLower = errorStr.toLowerCase();

        final isSeekWarning =
            errorLower.contains('cannot seek in this stream') ||
            errorLower.contains('stream is not seekable') ||
            errorLower.contains('cannot seek');

        if (isSeekWarning) {
          // Benign stream capability notice (e.g. unseekable live or progressive transcoded streams).
          // Clear any pending resume position so subsequent pause/position ticks stay aligned,
          // and do not report to Crashlytics or transition to error state.
          _pendingResumePosition = null;
          return;
        }

        if (isAudioDeviceInitializationError(errorLower)) {
          _audioDeviceFailedWhilePaused = true;
          if (!player.state.playing) {
            // Benign hardware notice when staging paused media before iOS
            // AVAudioSession has been activated. Mark flag so play() cleanly
            // re-stages the track with the active session instead of playing silently,
            // and do not report to Crashlytics or transition to error state.
            return;
          }
          // Audio output device was lost while actively playing (e.g. bluetooth
          // speaker turned off or disconnected). mpv drops to 'no sound' output.
          // Pause playback immediately so the UI reflects paused state and does
          // not continue playing silently.
          unawaited(_pauseInternal(clearInterruptionResume: true));
          return;
        }

        if (errorLower.contains('audio filter')) {
          _currentEqualizerAf = '';
          unawaited(_setPlayerAudioFilter(player, ''));
          if (!player.state.playing) {
            unawaited(player.play());
          }
          return;
        }

        final isNetworkStreamError =
            errorLower.contains('tcp: ffurl_read') ||
            errorLower.contains('connection reset') ||
            errorLower.contains('broken pipe') ||
            errorLower.contains('failed to open http') ||
            errorLower.contains('server returned 40') ||
            errorLower.contains('server returned 50');

        final isFormatError =
            errorLower.contains('failed to recognize file format') ||
            errorLower.contains('cannot recognize file format') ||
            errorLower.contains('could not recognize file format');

        final current = currentTrack;
        final isRemoteTrack =
            current != null &&
            (current.source == TrackSource.remote ||
                current.source == TrackSource.sftp ||
                current.path.startsWith('remote://') ||
                current.path.startsWith('http://') ||
                current.path.startsWith('https://'));

        // Do not report format errors on remote tracks to Crashlytics, as they
        // indicate server-side JSON/HTTP error responses (e.g. data not found, code 70)
        // rather than app crashes.
        if (!isNetworkStreamError && (!isFormatError || !isRemoteTrack)) {
          CrashlyticsService.recordNonFatal(
            error,
            StackTrace.current,
            reason:
                'MediaKit Player stream error (playing: ${player.state.playing})',
          );
        }

        if (isFormatError) {
          if (current != null) {
            if (!isRemoteTrack) {
              unawaited(_libraryRepository.markTrackCorrupted(current.id));
            } else {
              // Remote track format error: attempt reconciliation with source server
              if (_reconcilingTrackId != current.id) {
                _reconcilingTrackId = current.id;
                unawaited(() async {
                  final result = await _remoteRepository.reconcileRemoteTrack(
                    current,
                  );
                  if (player != _activePlayer) return;
                  if (result is Success<Track>) {
                    final reconciled = result.value;
                    if (_index >= 0 && _index < _trackQueue.length) {
                      _trackQueue[_index] = reconciled;
                      _emitTrackQueue();
                    }
                    currentTrackSubject.add(reconciled);
                    mediaItem.add(_toMediaItem(reconciled));
                    await _loadIndex(
                      _index,
                      autoplay: true,
                      isNaturalEnd: false,
                    );
                    return;
                  }

                  // Reconciliation failed - surface clear error and skip
                  errorSubject.add(
                    'Cannot play "${current.title}": track not found on server.',
                  );
                  if (!player.state.playing) {
                    playbackState.add(
                      playbackState.value.copyWith(
                        processingState: AudioProcessingState.error,
                        queueIndex: _index,
                      ),
                    );
                    if (_index < _trackQueue.length - 1) {
                      await Future.delayed(const Duration(milliseconds: 600));
                      if (player != _activePlayer) return;
                      if (!player.state.playing && _trackQueue.isNotEmpty) {
                        await _loadIndex(
                          _index + 1,
                          autoplay: true,
                          isNaturalEnd: false,
                        );
                      }
                    }
                  }
                }());
                return;
              }
            }
          }
          errorSubject.add(errorStr);
          if (!player.state.playing) {
            playbackState.add(
              playbackState.value.copyWith(
                processingState: AudioProcessingState.error,
                queueIndex: _index,
              ),
            );
            if (_index < _trackQueue.length - 1) {
              unawaited(
                Future.delayed(const Duration(milliseconds: 300), () {
                  if (player != _activePlayer) return;
                  if (!player.state.playing && _trackQueue.isNotEmpty) {
                    _loadIndex(_index + 1, autoplay: true, isNaturalEnd: false);
                  }
                }),
              );
            }
          }
          return;
        }

        // Non-fatal stream warnings during active or starting playback
        // should not interrupt the user experience with snackbars if track plays.
        if (!player.state.playing) {
          unawaited(
            Future.delayed(const Duration(milliseconds: 600), () {
              if (player != _activePlayer) return;
              if (!player.state.playing && _trackQueue.isNotEmpty) {
                errorSubject.add(errorStr);
                playbackState.add(
                  playbackState.value.copyWith(
                    processingState: AudioProcessingState.error,
                    queueIndex: _index,
                  ),
                );
              }
            }),
          );
        }
      }),
    );
  }

  Future<void> _loadSettingsAndRestoreSession() async {
    _restoringSession = true;
    try {
      final result = await _settingsRepository.getSettings();
      result.fold(
        onFailure: (failure) {
          errorSubject.add(failure.message);
        },
        onSuccess: (settings) {
          _applySettings(settings);
        },
      );
      await _settingsSub?.cancel();
      _settingsSub = _settingsRepository.watchSettings().listen((settings) {
        _applySettings(settings);
      });
      await _restorePlaybackSession();
    } finally {
      _restoringSession = false;
      _hasRestoredSession = true;
    }
  }

  void _applySettings(PlayerSettingsEntity settings) {
    _settings = settings;
    _scrobbleService?.updateSettings(settings);
    _shuffle = settings.shuffleEnabled;
    _repeatMode = settings.repeatMode;
    _visualizerStyle = settings.visualizerStyle;

    final currentState = playbackState.value;
    final desiredControls = _currentControls(playing: currentState.playing);
    final desiredSystemActions = _currentSystemActions;
    if (currentState.shuffleMode != _audioServiceShuffleMode ||
        currentState.repeatMode != _audioServiceRepeatMode ||
        !listEquals(currentState.controls, desiredControls) ||
        !setEquals(currentState.systemActions, desiredSystemActions)) {
      playbackState.add(
        currentState.copyWith(
          controls: desiredControls,
          shuffleMode: _audioServiceShuffleMode,
          repeatMode: _audioServiceRepeatMode,
          systemActions: desiredSystemActions,
        ),
      );
    }

    final oldNormalize = _normalizeVolume;
    final oldNormalizationLevel = _normalizationLevel;
    final oldCrossfade = _crossfade;
    final wasResumeEnabled = _resumePlayback;

    _crossfade = settings.crossfade;
    _normalizeVolume = settings.normalizeVolume;
    _normalizationLevel = settings.normalizationLevel;
    _resumePlayback = settings.resumePlayback;
    _streamingQuality = settings.streamingQuality;

    if (!_crossfade && oldCrossfade) {
      _fadeTimer?.cancel();
      _isFading = false;
      _player.setVolume(_targetVolume);
      unawaited(_releaseSecondaryPlayer());
    } else if (_crossfade && !oldCrossfade) {
      unawaited(_ensureFadePlayer());
    } else if (_normalizeVolume != oldNormalize ||
        _normalizationLevel != oldNormalizationLevel) {
      unawaited(
        _updateNormalizationForTrack(
          currentTrack,
          applyImmediately: !_isFading,
        ),
      );
    }

    if (_hasRestoredSession) {
      if (wasResumeEnabled && !_resumePlayback) {
        unawaited(_playbackSessionStore.clear());
      } else if (!wasResumeEnabled && _resumePlayback) {
        _scheduleSessionSave(immediate: true);
      }
    }

    unawaited(_applyEqualizer(settings));
  }

  String _currentEqualizerAf = '';

  Future<void> _applyEqualizer(PlayerSettingsEntity settings) async {
    final af = AudioEqualizerService.buildMpvAudioFilterString(
      enabled: settings.equalizerEnabled,
      bands: settings.equalizerBands,
      bassBoost: settings.bassBoost,
      trebleBoost: settings.trebleBoost,
    );
    _currentEqualizerAf = af;
    await _setPlayerAudioFilter(_playerA, af);
    final secondary = _playerB;
    if (secondary != null) {
      await _setPlayerAudioFilter(secondary, af);
    }
  }

  Future<void> _setPlayerAudioFilter(Player player, String af) async {
    final dynamic platform = player.platform;
    if (platform != null) {
      try {
        await platform.setProperty('af', af);
      } catch (_) {}
    }
  }

  void _scheduleSessionSave({bool immediate = false}) {
    if (_restoringSession || !_hasRestoredSession || !_resumePlayback) return;
    if (_trackQueue.isEmpty) {
      unawaited(_playbackSessionStore.clear());
      return;
    }

    // While backgrounded, persist on explicit edges or throttle to every 15s
    // so continuous background playback progress is not lost if terminated.
    if (!_isForeground && !immediate) {
      final now = DateTime.now();
      if (now.difference(_lastSessionSave) < const Duration(seconds: 15)) {
        return;
      }
    }

    if (immediate) {
      _sessionSaveTimer?.cancel();
      unawaited(_savePlaybackSession());
      return;
    }

    final now = DateTime.now();
    if (now.difference(_lastSessionSave) < const Duration(seconds: 2)) {
      if (_sessionSaveTimer?.isActive == true) {
        return;
      }
      _sessionSaveTimer = Timer(const Duration(seconds: 2), () {
        _sessionSaveTimer = null;
        unawaited(_savePlaybackSession());
      });
      return;
    }
    _sessionSaveTimer?.cancel();
    _sessionSaveTimer = null;
    unawaited(_savePlaybackSession());
  }

  Future<void> _savePlaybackSession() async {
    if (_restoringSession ||
        !_hasRestoredSession ||
        !_resumePlayback ||
        _trackQueue.isEmpty) {
      return;
    }
    _lastSessionSave = DateTime.now();
    final rawPos = _player.state.position.inMilliseconds;
    final pendingPos = _pendingResumePosition?.inMilliseconds;
    final playbackPos = playbackState.value.position.inMilliseconds;
    final resolvedPos = rawPos > 0
        ? rawPos
        : (pendingPos != null && pendingPos > 0
              ? pendingPos
              : (playbackPos > 0 ? playbackPos : 0));
    await _playbackSessionStore.save(
      PlaybackSession(
        queueTrackIds: _trackQueue.map((t) => t.id).toList(growable: false),
        originalQueueTrackIds: _originalQueue
            .map((t) => t.id)
            .toList(growable: false),
        queueIndex: _index,
        positionMs: resolvedPos,
      ),
    );
  }

  Future<void> _restorePlaybackSession() async {
    if (!_resumePlayback) return;

    final session = await _playbackSessionStore.load();
    if (session == null || session.queueTrackIds.isEmpty) return;

    final allTrackIds = {
      ...session.queueTrackIds,
      ...session.originalQueueTrackIds,
    }.toList();

    final rssEpisodeIds = allTrackIds
        .where((id) => id.startsWith('rss_ep_'))
        .toSet();
    final libraryTrackIds = allTrackIds
        .where((id) => !id.startsWith('rss_ep_'))
        .toList();

    final byId = <String, Track>{};

    if (libraryTrackIds.isNotEmpty) {
      final tracksResult = await _libraryRepository.getTracksByIds(
        libraryTrackIds,
      );
      tracksResult.fold(
        onFailure: (_) {},
        onSuccess: (tracks) {
          for (final track in tracks) {
            byId[track.id] = track;
          }
        },
      );
    }

    if (rssEpisodeIds.isNotEmpty) {
      try {
        final rssRepo = GetIt.I<RssFeedRepository>();
        final cleanIds = rssEpisodeIds
            .map((id) => id.replaceFirst('rss_ep_', ''))
            .toList();
        final tracksResult = await rssRepo.getTracksForEpisodeIds(cleanIds);
        tracksResult.fold(
          onFailure: (_) {},
          onSuccess: (tracks) {
            for (final track in tracks) {
              byId[track.id] = track;
            }
          },
        );
      } catch (_) {}
    }

    if (byId.isEmpty) return;

    final restoredQueue = <Track>[];
    for (final id in session.queueTrackIds) {
      final track = byId[id];
      if (track != null) restoredQueue.add(track);
    }
    if (restoredQueue.isEmpty) {
      await _playbackSessionStore.clear();
      return;
    }

    final restoredOriginal = <Track>[];
    for (final id in session.originalQueueTrackIds) {
      final track = byId[id];
      if (track != null) restoredOriginal.add(track);
    }

    // Map the saved index onto the filtered queue when some tracks were deleted.
    var restoredIndex = 0;
    if (session.queueIndex >= 0 &&
        session.queueIndex < session.queueTrackIds.length) {
      final currentId = session.queueTrackIds[session.queueIndex];
      final found = restoredQueue.indexWhere((t) => t.id == currentId);
      restoredIndex = found >= 0 ? found : 0;
    } else {
      restoredIndex = session.queueIndex.clamp(0, restoredQueue.length - 1);
    }

    _trackQueue = restoredQueue;
    _originalQueue = restoredOriginal.isNotEmpty
        ? restoredOriginal
        : List<Track>.from(restoredQueue);
    _index = restoredIndex;
    _emitTrackQueue();
    queue.add(_trackQueue.map(_toMediaItem).toList());

    final positionMs = session.positionMs;
    Duration? initialPosition;
    if (positionMs > 0) {
      final track = _trackQueue[_index];
      final maxMs = track.durationMs > 0 ? track.durationMs - 1000 : positionMs;
      final seekMs = maxMs > 0 ? positionMs.clamp(0, maxMs) : positionMs;
      if (seekMs > 0) {
        initialPosition = Duration(milliseconds: seekMs);
      }
    }
    await _loadIndex(_index, autoplay: false, initialPosition: initialPosition);
  }

  /// Replaces the domain queue and starts playback.
  ///
  /// When [preservePlayback] is true and the track at [startIndex] is already
  /// current, the audio engine is not re-opened (used to expand a playlist
  /// queue after an optimistic single-track start).
  Future<void> setTrackQueue(
    List<Track> tracks, {
    int startIndex = 0,
    bool preservePlayback = false,
  }) async {
    _hasRestoredSession = true;
    _restoringSession = false;
    _pendingResumePosition = null;
    final playableTracks = tracks.where((t) => !t.isHidden).toList();
    _originalQueue = List<Track>.from(playableTracks);
    if (playableTracks.isEmpty) {
      _trackQueue = [];
      _index = 0;
      _emitTrackQueue();
      queue.add([]);
      await stop();
      currentTrackSubject.add(null);
      unawaited(_playbackSessionStore.clear());
      return;
    }

    final selectedIndex = startIndex.clamp(0, playableTracks.length - 1);
    final selectedTrack = playableTracks[selectedIndex];
    final alreadyPlaying =
        preservePlayback && currentTrack?.id == selectedTrack.id;

    if (_shuffle && !preservePlayback) {
      final remaining = List<Track>.from(playableTracks)
        ..removeAt(selectedIndex);
      remaining.shuffle(_random);
      _trackQueue = [selectedTrack, ...remaining];
      _index = 0;
    } else if (_shuffle && preservePlayback) {
      // Keep the already-playing track at the current index; shuffle the rest.
      final remaining = List<Track>.from(playableTracks)
        ..removeWhere((t) => t.id == selectedTrack.id);
      remaining.shuffle(_random);
      _trackQueue = [selectedTrack, ...remaining];
      _index = 0;
    } else {
      _trackQueue = List<Track>.from(playableTracks);
      _index = selectedIndex;
    }

    // Publish domain queue immediately so UI can update, but start audio
    // before building the full audio_service MediaItem list (expensive for
    // large playlists).
    _emitTrackQueue();
    if (!alreadyPlaying) {
      mediaItem.add(_toMediaItem(_trackQueue[_index]));
      final loadFuture = _loadIndex(_index, autoplay: true);
      _publishMediaItemQueue();
      await loadFuture;
    } else {
      _publishMediaItemQueue();
      _preloadUpcomingTrack();
    }
    _scheduleSessionSave(immediate: true);
  }

  /// Syncs the live queue to [sourceTracks] without restarting audio.
  ///
  /// Updates [_originalQueue] to source order. With shuffle off, the play
  /// queue matches source order. With shuffle on, existing queue order is
  /// preserved for tracks that remain; newly added tracks are appended after
  /// the current item (shuffled among themselves only).
  ///
  /// If the current track was removed from the source, it stays in the queue
  /// until skip / natural end.
  Future<void> syncQueueFromSource(List<Track> sourceTracks) async {
    final playable = sourceTracks
        .where((t) => !t.isCorrupted && !t.isHidden)
        .toList();
    final current = currentTrack;
    final currentId = current?.id;
    final sourceIds = playable.map((t) => t.id).toSet();

    if (playable.isEmpty) {
      if (current == null) {
        await setTrackQueue(const []);
        return;
      }
      _originalQueue = [current];
      _trackQueue = [current];
      _index = 0;
      _emitTrackQueue();
      _publishMediaItemQueue();
      _scheduleSessionSave(immediate: true);
      return;
    }

    _originalQueue = List<Track>.from(playable);

    if (!_shuffle) {
      if (currentId != null && sourceIds.contains(currentId)) {
        _trackQueue = List<Track>.from(playable);
        _index = _trackQueue.indexWhere((t) => t.id == currentId);
      } else if (current != null) {
        final insertAt = _index.clamp(0, playable.length);
        _trackQueue = List<Track>.from(playable)..insert(insertAt, current);
        _originalQueue = List<Track>.from(playable)..insert(insertAt, current);
        _index = insertAt;
      } else {
        _trackQueue = List<Track>.from(playable);
        _index = 0;
      }
    } else {
      final seen = <String>{};
      final kept = <Track>[];
      for (final track in _trackQueue) {
        final keep =
            sourceIds.contains(track.id) ||
            (currentId != null && track.id == currentId);
        if (keep && seen.add(track.id)) {
          kept.add(track);
        }
      }
      if (current != null && !seen.contains(current.id)) {
        kept.insert(0, current);
        seen.add(current.id);
      }

      final newTracks = playable.where((t) => !seen.contains(t.id)).toList()
        ..shuffle(_random);

      if (currentId != null && kept.any((t) => t.id == currentId)) {
        final curIdx = kept.indexWhere((t) => t.id == currentId);
        _trackQueue = [
          ...kept.sublist(0, curIdx + 1),
          ...newTracks,
          ...kept.sublist(curIdx + 1),
        ];
        _index = curIdx;
      } else {
        _trackQueue = [...kept, ...newTracks];
        _index = 0;
      }

      // Keep removed-but-still-playing track in the original queue snapshot.
      if (current != null && !sourceIds.contains(current.id)) {
        final insertAt = _index.clamp(0, _originalQueue.length);
        _originalQueue = List<Track>.from(_originalQueue)
          ..insert(insertAt, current);
      }
    }

    _emitTrackQueue();
    _publishMediaItemQueue();
    _preloadUpcomingTrack();
    _scheduleSessionSave(immediate: true);
  }

  /// Updates domain metadata for existing tracks in the active queue and current track.
  Future<void> updateTracksMetadata(List<Track> tracks) async {
    if (tracks.isEmpty) return;
    final byId = {for (final t in tracks) t.id: t};

    for (var i = 0; i < _originalQueue.length; i++) {
      final updated = byId[_originalQueue[i].id];
      if (updated != null) {
        _originalQueue[i] = _originalQueue[i].copyWith(
          path: updated.path,
          source: updated.source,
          remotePath: updated.remotePath,
          title: updated.title,
          artist: updated.artist,
          album: updated.album,
          albumArtist: updated.albumArtist,
          artistNames: updated.artistNames,
          albumArtistNames: updated.albumArtistNames,
          trackNumber: updated.trackNumber,
          discNumber: updated.discNumber,
          genres: updated.genres,
          isExplicit: updated.isExplicit,
          artworkPath: updated.artworkPath,
          smallArtworkPath: updated.smallArtworkPath,
          mediumArtworkPath: updated.mediumArtworkPath,
          largeArtworkPath: updated.largeArtworkPath,
          isFavorite: updated.isFavorite,
        );
      }
    }

    bool queueChanged = false;
    for (var i = 0; i < _trackQueue.length; i++) {
      final updated = byId[_trackQueue[i].id];
      if (updated != null) {
        _trackQueue[i] = _trackQueue[i].copyWith(
          path: updated.path,
          source: updated.source,
          remotePath: updated.remotePath,
          title: updated.title,
          artist: updated.artist,
          album: updated.album,
          albumArtist: updated.albumArtist,
          artistNames: updated.artistNames,
          albumArtistNames: updated.albumArtistNames,
          trackNumber: updated.trackNumber,
          discNumber: updated.discNumber,
          genres: updated.genres,
          isExplicit: updated.isExplicit,
          artworkPath: updated.artworkPath,
          smallArtworkPath: updated.smallArtworkPath,
          mediumArtworkPath: updated.mediumArtworkPath,
          largeArtworkPath: updated.largeArtworkPath,
          isFavorite: updated.isFavorite,
        );
        queueChanged = true;
      }
    }

    if (queueChanged) {
      _emitTrackQueue();
      queue.add(_trackQueue.map(_toMediaItem).toList());
    }

    final current = currentTrack;
    if (current != null) {
      final updated = byId[current.id];
      if (updated != null) {
        final displayTrack = (updated.isRemote && _streamingQuality.isLossy)
            ? updated.copyWith(
                format: 'mp3',
                bitrate: _streamingQuality.maxBitRateKbps,
              )
            : updated;
        currentTrackSubject.add(displayTrack);
        mediaItem.add(_toMediaItem(displayTrack));
        _syncExternalSurfaces();
      }
    }
  }

  void _publishMediaItemQueue() {
    final tracks = _trackQueue;
    // Build off the current synchronous call stack so open() can start first.
    scheduleMicrotask(() {
      if (!identical(tracks, _trackQueue)) return;
      queue.add(tracks.map(_toMediaItem).toList(growable: false));
    });
  }

  /// Queues tracks to play next in the active and original queue.
  Future<void> playNext(List<Track> tracks) async {
    if (tracks.isEmpty) {
      return;
    }
    if (_trackQueue.isEmpty) {
      await setTrackQueue(tracks);
      return;
    }

    final currentId = currentTrack?.id;
    int insertIndex = _index + 1;

    _trackQueue.insertAll(insertIndex, tracks);

    if (currentId != null) {
      final origIndex = _originalQueue.indexWhere((t) => t.id == currentId);
      if (origIndex >= 0) {
        _originalQueue.insertAll(origIndex + 1, tracks);
      } else {
        _originalQueue.addAll(tracks);
      }
    } else {
      _originalQueue.addAll(tracks);
    }

    _emitTrackQueue();
    queue.add(_trackQueue.map(_toMediaItem).toList());
    _preloadUpcomingTrack();
    _scheduleSessionSave(immediate: true);
  }

  /// Appends tracks to the end of the active and original queue without
  /// interrupting the currently playing track.
  Future<void> appendToQueue(List<Track> tracks) async {
    final playable = tracks
        .where((t) => !t.isCorrupted && !t.isHidden)
        .toList();
    if (playable.isEmpty) {
      return;
    }
    if (_trackQueue.isEmpty) {
      await setTrackQueue(playable);
      return;
    }

    _trackQueue.addAll(playable);
    _originalQueue.addAll(playable);

    _emitTrackQueue();
    queue.add(_trackQueue.map(_toMediaItem).toList());
    _preloadUpcomingTrack();
    _scheduleSessionSave(immediate: true);
  }

  @override
  Future<void> addQueueItem(MediaItem mediaItem) async {
    final trackResult = await _libraryRepository.getTrackById(mediaItem.id);
    final track = trackResult.dataOrNull;
    if (track != null) {
      await appendToQueue([track]);
    }
  }

  @override
  Future<void> addQueueItems(List<MediaItem> mediaItems) async {
    final tracks = <Track>[];
    for (final item in mediaItems) {
      final trackResult = await _libraryRepository.getTrackById(item.id);
      final track = trackResult.dataOrNull;
      if (track != null) {
        tracks.add(track);
      }
    }
    if (tracks.isNotEmpty) {
      await appendToQueue(tracks);
    }
  }

  /// Reorders queue items from [oldIndex] to [newIndex].
  Future<void> reorderQueue(int oldIndex, int newIndex) async {
    if (oldIndex < 0 || oldIndex >= _trackQueue.length) return;
    if (newIndex < 0 || newIndex >= _trackQueue.length) return;
    if (oldIndex == newIndex) return;

    final currentTrackId = currentTrack?.id;

    final item = _trackQueue.removeAt(oldIndex);
    _trackQueue.insert(newIndex, item);

    if (currentTrackId != null) {
      final newCurrentIndex = _trackQueue.indexWhere(
        (t) => t.id == currentTrackId,
      );
      if (newCurrentIndex >= 0) {
        _index = newCurrentIndex;
      }
    }

    _emitTrackQueue();
    queue.add(_trackQueue.map(_toMediaItem).toList());
    _preloadUpcomingTrack();
    _scheduleSessionSave(immediate: true);
  }

  @override
  Future<void> removeQueueItemAt(int index) async {
    if (index < 0 || index >= _trackQueue.length) return;

    final currentTrackId = currentTrack?.id;
    final isRemovingCurrent = index == _index;
    final item = _trackQueue.removeAt(index);
    _originalQueue.remove(item);

    if (_trackQueue.isEmpty) {
      _index = 0;
      currentTrackSubject.add(null);
      await stop();
      unawaited(_playbackSessionStore.clear());
    } else if (isRemovingCurrent) {
      if (_index >= _trackQueue.length) {
        _index = _trackQueue.length - 1;
      }
      final nextTrack = _trackQueue[_index];
      mediaItem.add(_toMediaItem(nextTrack));
      await _loadIndex(_index, autoplay: _player.state.playing);
    } else if (currentTrackId != null) {
      final newCurrentIndex = _trackQueue.indexWhere(
        (t) => t.id == currentTrackId,
      );
      if (newCurrentIndex >= 0) {
        _index = newCurrentIndex;
      }
    }

    _emitTrackQueue();
    queue.add(_trackQueue.map(_toMediaItem).toList());
    if (!isRemovingCurrent && _trackQueue.isNotEmpty) {
      _preloadUpcomingTrack();
    }
    _scheduleSessionSave(immediate: true);
  }

  @override
  Future<void> removeQueueItem(MediaItem mediaItem) async {
    final index = _trackQueue.indexWhere((t) => t.id == mediaItem.id);
    if (index >= 0) {
      await removeQueueItemAt(index);
    }
  }

  @override
  Future<void> play() async {
    try {
      final session = await AudioSession.instance;
      final activated = await session.setActive(true);
      if (activated) {
        _wasPlayingBeforeInterruption = false;
        final resumePos = _pendingResumePosition;
        final currentPos = (_player.state.position > Duration.zero)
            ? _player.state.position
            : (resumePos ?? playbackState.value.position);

        if (_audioDeviceFailedWhilePaused &&
            _trackQueue.isNotEmpty &&
            _index >= 0 &&
            _index < _trackQueue.length) {
          _audioDeviceFailedWhilePaused = false;
          await _loadIndex(_index, autoplay: true, initialPosition: currentPos);
          return;
        }

        playbackState.add(
          playbackState.value.copyWith(
            playing: true,
            controls: _currentControls(playing: true),
            systemActions: _currentSystemActions,
            shuffleMode: _audioServiceShuffleMode,
            repeatMode: _audioServiceRepeatMode,
            processingState: AudioProcessingState.ready,
            updatePosition: currentPos,
            queueIndex: _index,
          ),
        );
        await _player.play();
        final cur = currentTrack;
        if (cur != null) {
          final curIsRemote =
              cur.source == .remote ||
              cur.source == .sftp ||
              cur.path.startsWith('remote://') ||
              cur.path.startsWith('http://') ||
              cur.path.startsWith('https://');
          _setMoodStreamingActive(curIsRemote);
          unawaited(_scrobbleService?.onTrackPlaybackStarted(cur));
        }
        if (resumePos != null &&
            _player.state.position < resumePos - const Duration(seconds: 1)) {
          unawaited(_player.seek(resumePos));
        }
      } else {
        if (_player.state.playing) {
          await _player.pause();
        }
        playbackState.add(
          playbackState.value.copyWith(
            playing: false,
            controls: _currentControls(playing: false),
            systemActions: _currentSystemActions,
          ),
        );
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'play() AudioSession/Player failed',
      );
      if (_player.state.playing) {
        await _player.pause();
      }
      playbackState.add(
        playbackState.value.copyWith(
          playing: false,
          controls: _currentControls(playing: false),
          systemActions: _currentSystemActions,
        ),
      );
    }
    _scheduleSessionSave(immediate: true);
  }

  @override
  Future<void> pause() => _pauseInternal(clearInterruptionResume: true);

  /// Pauses playback when CarPlay or another external output route disconnects,
  /// clearing any pending interruption auto-resume and ensuring lock-screen
  /// Play controls remain enabled.
  Future<void> handleCarPlayDisconnected() {
    _audioDeviceFailedWhilePaused = true;
    return _pauseInternal(clearInterruptionResume: true);
  }

  Future<void> _pauseInternal({required bool clearInterruptionResume}) async {
    if (clearInterruptionResume) {
      _wasPlayingBeforeInterruption = false;
    }
    if (_isFading) {
      _fadeTimer?.cancel();
      _isFading = false;
      _player.setVolume(_targetVolume);
      _fadePlayer?.setVolume(0.0);
      unawaited(_fadePlayer?.pause());
    }
    playbackState.add(
      playbackState.value.copyWith(
        playing: false,
        controls: _currentControls(playing: false),
        systemActions: _currentSystemActions,
        shuffleMode: _audioServiceShuffleMode,
        repeatMode: _audioServiceRepeatMode,
        processingState: AudioProcessingState.ready,
        updatePosition: _player.state.position,
        queueIndex: _index,
      ),
    );
    await _player.pause();
    _setMoodStreamingActive(false);
    _scheduleSessionSave(immediate: true);
  }

  @override
  Future<void> playFromSearch(
    String query, [
    Map<String, dynamic>? extras,
  ]) async {
    final mediaType =
        extras?['mediaType'] as String? ??
        extras?['android.intent.extra.focus'] as String?;
    final artist =
        extras?['artist'] as String? ??
        extras?['android.intent.extra.artist'] as String?;
    final album =
        extras?['album'] as String? ??
        extras?['android.intent.extra.album'] as String?;
    final playlist =
        extras?['playlist'] as String? ??
        extras?['android.intent.extra.playlist'] as String?;
    final title =
        extras?['title'] as String? ??
        extras?['android.intent.extra.title'] as String?;

    if (assistantMediaSearchService != null) {
      await assistantMediaSearchService!.playFromSearch(
        query: query,
        mediaType: mediaType,
        artist: artist,
        album: album,
        playlist: playlist,
        title: title,
      );
    }
  }

  @override
  Future<void> setSpeed(double speed) async {
    _speed = speed;
    await _player.setRate(speed);
    if (_fadePlayer != null) {
      await _fadePlayer!.setRate(speed);
    }
    playbackState.add(
      playbackState.value.copyWith(
        speed: speed,
        updatePosition: _player.state.position,
      ),
    );
    _syncExternalSurfaces();
  }

  /// Sets a duration-based sleep timer that stops playback after [duration].
  Future<void> setSleepTimer(Duration duration, {bool fadeOut = true}) async {
    await cancelSleepTimer();
    if (duration <= Duration.zero) return;

    final targetTime = DateTime.now().add(duration);
    final state = SleepTimerState(
      isActive: true,
      mode: SleepTimerMode.duration,
      targetTime: targetTime,
      remaining: duration,
      initialDuration: duration,
      fadeOut: fadeOut,
    );
    _sleepTimerSubject.add(state);

    _sleepTimerCountdown = Timer.periodic(const Duration(seconds: 1), (
      timer,
    ) async {
      final now = DateTime.now();
      final diff = targetTime.difference(now);
      if (diff <= Duration.zero) {
        timer.cancel();
        _sleepTimerCountdown = null;
        await _onSleepTimerExpired();
      } else {
        if (fadeOut) {
          final fadeWindowSeconds = min(30, duration.inSeconds);
          if (fadeWindowSeconds > 0 && diff.inSeconds <= fadeWindowSeconds) {
            _sleepTimerFadeActive = true;
            final progress = diff.inMilliseconds / (fadeWindowSeconds * 1000.0);
            final duckedVolume = _targetVolume * progress.clamp(0.0, 1.0);
            _player.setVolume(duckedVolume);
          }
        }
        _sleepTimerSubject.add(state.copyWith(remaining: diff));
      }
    });
  }

  /// Sets a sleep timer that stops playback when the current track finishes.
  Future<void> setSleepTimerEndOfTrack({bool fadeOut = true}) async {
    await cancelSleepTimer();
    final state = SleepTimerState(
      isActive: true,
      mode: SleepTimerMode.endOfTrack,
      fadeOut: fadeOut,
    );
    _sleepTimerSubject.add(state);
  }

  /// Cancels any active sleep timer and restores volume if ducked.
  Future<void> cancelSleepTimer() async {
    _sleepTimerCountdown?.cancel();
    _sleepTimerCountdown = null;
    if (_sleepTimerFadeActive) {
      _sleepTimerFadeActive = false;
      _player.setVolume(_targetVolume);
    }
    _sleepTimerSubject.add(const SleepTimerState());
  }

  /// Extends an active duration sleep timer by [extension].
  Future<void> extendSleepTimer(Duration extension) async {
    final current = _sleepTimerSubject.value;
    if (!current.isActive ||
        current.mode != SleepTimerMode.duration ||
        current.targetTime == null) {
      return;
    }
    final newTarget = current.targetTime!.add(extension);
    final newInitial = current.initialDuration + extension;
    final newRemaining = newTarget.difference(DateTime.now());

    if (_sleepTimerFadeActive) {
      _sleepTimerFadeActive = false;
      _player.setVolume(_targetVolume);
    }

    _sleepTimerSubject.add(
      current.copyWith(
        targetTime: newTarget,
        initialDuration: newInitial,
        remaining: newRemaining,
      ),
    );
  }

  Future<void> _onSleepTimerExpired() async {
    _sleepTimerCountdown?.cancel();
    _sleepTimerCountdown = null;
    _sleepTimerFadeActive = false;
    _sleepTimerSubject.add(const SleepTimerState());
    await pause();
    _player.setVolume(_targetVolume);
  }

  @override
  Future<void> seek(Duration position) =>
      _seekInternal(position, fromUser: true);

  @override
  Future<void> fastForward() => _seekRelativeBy(podcastSkipInterval);

  @override
  Future<void> rewind() => _seekRelativeBy(-podcastSkipInterval);

  Future<void> _seekRelativeBy(Duration offset) async {
    final currentPos = (_player.state.position > Duration.zero)
        ? _player.state.position
        : (_pendingResumePosition ?? playbackState.value.position);
    final playerDurMs = _player.state.duration.inMilliseconds;
    final itemDurMs = mediaItem.value?.duration?.inMilliseconds ?? 0;
    final trackDurMs = currentTrack?.durationMs ?? 0;
    final totalDuration = Duration(
      milliseconds: max(playerDurMs, max(itemDurMs, trackDurMs)),
    );
    final target = resolveRelativeSeekTarget(
      currentPosition: currentPos,
      offset: offset,
      totalDuration: totalDuration,
    );
    await seek(target);
  }

  Future<void> _seekInternal(Duration position, {required bool fromUser}) {
    _lastAdvancingPosition = null;
    if (fromUser) {
      _hasScrubbedOrSkipped = true;
      _pendingResumePosition = null;
      if (_isFading) {
        _fadeTimer?.cancel();
        _isFading = false;
        _player.setVolume(_targetVolume);
        _fadePlayer?.setVolume(0.0);
        unawaited(_fadePlayer?.pause());
      }
    }
    playbackState.add(
      playbackState.value.copyWith(
        updatePosition: position,
        queueIndex: _index,
      ),
    );
    _lastPositionBroadcast = DateTime.now();
    final future = _player.seek(position);
    if (fromUser) {
      _scheduleSessionSave(immediate: true);
    }
    return future;
  }

  void _checkNaturalEndFadeOut(Duration position) {
    final timerState = _sleepTimerSubject.value;
    if (timerState.isActive && timerState.mode == SleepTimerMode.endOfTrack) {
      if (timerState.fadeOut) {
        final trackDurMs = currentTrack?.durationMs ?? 0;
        final playerDurMs = _player.state.duration.inMilliseconds;
        final totalDurationMs = trackDurMs > 0
            ? max(trackDurMs, playerDurMs)
            : playerDurMs;
        if (totalDurationMs > 5000) {
          final remainingMs = totalDurationMs - position.inMilliseconds;
          if (remainingMs > 0 && remainingMs <= 30000) {
            _sleepTimerFadeActive = true;
            final progress = remainingMs / 30000.0;
            _player.setVolume(_targetVolume * progress.clamp(0.0, 1.0));
          }
        }
      }
      return;
    }

    if (!_crossfade || !isPlaying || _hasScrubbedOrSkipped || _isFading) {
      return;
    }
    final trackDurMs = currentTrack?.durationMs ?? 0;
    final playerDurMs = _player.state.duration.inMilliseconds;
    final totalDurationMs = trackDurMs > 0
        ? max(trackDurMs, playerDurMs)
        : playerDurMs;
    if (totalDurationMs <= 5000) return;

    final remainingMs = totalDurationMs - position.inMilliseconds;
    if (remainingMs > 0 && remainingMs <= 3000) {
      // Trigger early transition to next track so audio overlaps smoothly
      _isFading = true;
      if (_index < _trackQueue.length - 1) {
        unawaited(_loadIndex(_index + 1, autoplay: true, isNaturalEnd: true));
      } else if (_repeatMode == .all && _trackQueue.isNotEmpty) {
        unawaited(_loadIndex(0, autoplay: true, isNaturalEnd: true));
      }
    }
  }

  @override
  Future<void> skipToNext() async {
    if (_trackQueue.isEmpty) {
      return;
    }
    if (_index >= _trackQueue.length - 1) {
      if (_repeatMode == .all) {
        await skipToQueueItem(0);
      }
      return;
    }
    await skipToQueueItem(_index + 1);
  }

  @override
  Future<void> skipToPrevious() async {
    if (_trackQueue.isEmpty) {
      return;
    }
    if (_player.state.position > const Duration(seconds: 3)) {
      await seek(Duration.zero);
      return;
    }
    if (_index <= 0) {
      if (_repeatMode == .all) {
        await skipToQueueItem(_trackQueue.length - 1);
      } else {
        await seek(Duration.zero);
      }
      return;
    }
    await skipToQueueItem(_index - 1);
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= _trackQueue.length) {
      return;
    }
    _pendingResumePosition = null;
    await _loadIndex(index, autoplay: true);
  }

  /// Updates shuffle and persists preference.
  Future<void> setShuffleEnabled(bool enabled) async {
    _shuffle = enabled;
    if (_normalizeVolume) {
      unawaited(
        _updateNormalizationForTrack(
          currentTrack,
          applyImmediately: !_isFading,
        ),
      );
    }
    if (enabled) {
      _applyShuffle(keepCurrent: true);
    } else {
      final currentId = currentTrack?.id;
      _trackQueue = List<Track>.from(_originalQueue);
      if (currentId != null) {
        final found = _trackQueue.indexWhere((t) => t.id == currentId);
        _index = found >= 0 ? found : 0;
      }
    }
    _emitTrackQueue();
    _publishMediaItemQueue();
    _preloadUpcomingTrack();
    playbackState.add(
      playbackState.value.copyWith(
        shuffleMode: _audioServiceShuffleMode,
        repeatMode: _audioServiceRepeatMode,
        systemActions: _currentSystemActions,
        queueIndex: _index,
      ),
    );
    final settings = await _settingsRepository.getSettings();
    await settings.fold(
      onFailure: (failure) async {
        throw Exception(failure.message);
      },
      onSuccess: (value) async {
        final update = await _settingsRepository.updateSettings(
          value.copyWith(shuffleEnabled: _shuffle, repeatMode: _repeatMode),
        );
        await update.fold(
          onFailure: (failure) async {
            throw Exception(failure.message);
          },
          onSuccess: (_) async {},
        );
      },
    );
    _scheduleSessionSave(immediate: true);
  }

  /// Updates repeat mode and persists preference.
  Future<void> setRepeat(RepeatMode mode) async {
    _repeatMode = mode;
    playbackState.add(
      playbackState.value.copyWith(
        repeatMode: _audioServiceRepeatMode,
        shuffleMode: _audioServiceShuffleMode,
        systemActions: _currentSystemActions,
      ),
    );
    final settings = await _settingsRepository.getSettings();
    await settings.fold(
      onFailure: (failure) async {
        throw Exception(failure.message);
      },
      onSuccess: (value) async {
        final update = await _settingsRepository.updateSettings(
          value.copyWith(repeatMode: _repeatMode, shuffleEnabled: _shuffle),
        );
        await update.fold(
          onFailure: (failure) async {
            throw Exception(failure.message);
          },
          onSuccess: (_) async {},
        );
      },
    );
  }

  AudioServiceShuffleMode get _audioServiceShuffleMode =>
      _shuffle ? AudioServiceShuffleMode.all : AudioServiceShuffleMode.none;

  AudioServiceRepeatMode get _audioServiceRepeatMode => switch (_repeatMode) {
    RepeatMode.off => AudioServiceRepeatMode.none,
    RepeatMode.one => AudioServiceRepeatMode.one,
    RepeatMode.all => AudioServiceRepeatMode.all,
  };

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    final enabled = shuffleMode != AudioServiceShuffleMode.none;
    await setShuffleEnabled(enabled);
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    final mode = switch (repeatMode) {
      AudioServiceRepeatMode.one => RepeatMode.one,
      AudioServiceRepeatMode.all => RepeatMode.all,
      AudioServiceRepeatMode.none ||
      AudioServiceRepeatMode.group => RepeatMode.off,
    };
    await setRepeat(mode);
  }

  @override
  Future<void> stop() async {
    _fadeTimer?.cancel();
    _isFading = false;
    _durationDebounceTimer?.cancel();
    _durationDebounceTimer = null;
    _isCurrentMediaNetworkStream = false;
    _pendingAnalyzerPath = null;
    _audioAnalyzer.clear();
    _setMoodStreamingActive(false);
    unawaited(_player.stop());
    unawaited(_fadePlayer?.stop());
    await super.stop();
  }

  /// Backfills library duration when import stored 0 but playback knows better.
  Future<void> _persistDurationIfMissing(Duration duration) async {
    final track = currentTrack;
    if (track == null ||
        duration <= Duration.zero ||
        track.durationMs > 0 ||
        _index < 0 ||
        _index >= _trackQueue.length) {
      return;
    }
    await _replaceCurrentTrack(
      Track(
        id: track.id,
        path: track.path,
        title: track.title,
        artist: track.artist,
        album: track.album,
        durationMs: duration.inMilliseconds,
        format: track.format,
        artworkPath: track.artworkPath,
        source: track.source,
        remotePath: track.remotePath,
        checksum: track.checksum,
        createdAt: track.createdAt,
        isExplicit: track.isExplicit,
      ),
    );
  }

  Future<void> _replaceCurrentTrack(Track updated) async {
    final upsert = await _libraryRepository.upsertTrack(updated);
    upsert.fold(
      onFailure: (failure) {
        throw Exception(failure.message);
      },
      onSuccess: (_) {},
    );
    _trackQueue[_index] = updated;
    currentTrackSubject.add(updated);
    mediaItem.add(_toMediaItem(updated));
  }

  Future<int?> _findNextPlayableIndex(int startIndex) async {
    if (_trackQueue.isEmpty) return null;
    final isOfflineEnforced =
        _settings.isOfflineOnlyActive && !ConnectivityService().isWifi;
    final isOffline = ConnectivityService().isOffline;
    final offlineRestricted = isOffline || isOfflineEnforced;

    for (int i = 0; i < _trackQueue.length; i++) {
      final idx = (startIndex + i) % _trackQueue.length;
      if (idx == _index && i > 0) break;
      final t = _trackQueue[idx];
      if (t.isCorrupted || t.isHidden) continue;
      final isRemote =
          t.source == TrackSource.remote ||
          t.source == TrackSource.sftp ||
          t.path.startsWith('remote://');
      if (!isRemote) return idx;
      if (offlineRestricted) {
        final isCached = await const RemoteCacheManager().isTrackCached(t);
        if (isCached) return idx;
      } else {
        return idx;
      }
    }
    return null;
  }

  Future<void> _loadIndex(
    int index, {
    required bool autoplay,
    bool isNaturalEnd = false,
    Duration? initialPosition,
  }) async {
    _audioDeviceFailedWhilePaused = false;
    _durationDebounceTimer?.cancel();
    _durationDebounceTimer = null;
    if (isNaturalEnd && currentTrack != null) {
      unawaited(_libraryRepository.incrementPlayCount(currentTrack!.id));
    }
    if (!isNaturalEnd &&
        currentTrack != null &&
        (index >= _trackQueue.length ||
            _trackQueue[index].id != currentTrack!.id)) {
      final prevTrack = currentTrack!;
      final posMs = _player.state.position.inMilliseconds;
      final durMs = prevTrack.durationMs > 0
          ? max(prevTrack.durationMs, _player.state.duration.inMilliseconds)
          : _player.state.duration.inMilliseconds;
      if (durMs > 0 && posMs < (durMs * 0.10).round()) {
        unawaited(_libraryRepository.incrementSkipCount(prevTrack.id));
      }
    }

    _index = index;
    playbackState.add(
      playbackState.value.copyWith(
        processingState: AudioProcessingState.ready,
        queueIndex: index,
      ),
    );
    // Only re-publish queue if it has not yet been populated or length changed.
    if (queue.value.length != _trackQueue.length) {
      queue.add(_trackQueue.map(_toMediaItem).toList());
    }
    var track = _trackQueue[index];
    if (track.isCorrupted || track.isHidden) {
      final nextPlayableIndex = await _findNextPlayableIndex(_index + 1);
      if (nextPlayableIndex != null) {
        await _loadIndex(
          nextPlayableIndex,
          autoplay: autoplay,
          isNaturalEnd: false,
        );
      } else {
        await stop();
      }
      return;
    }

    final isRemote =
        track.source == .remote ||
        track.source == .sftp ||
        track.path.startsWith('remote://');

    final isOfflineEnforced =
        _settings.isOfflineOnlyActive && !ConnectivityService().isWifi;

    if (isRemote && (ConnectivityService().isOffline || isOfflineEnforced)) {
      final isCached = await const RemoteCacheManager().isTrackCached(track);
      if (!isCached) {
        final message = isOfflineEnforced
            ? 'Track not downloaded for offline playback.'
            : 'Cannot play "${track.title}" without an internet connection.';
        errorSubject.add(message);
        final nextPlayableIndex = await _findNextPlayableIndex(_index + 1);
        if (nextPlayableIndex != null) {
          await _loadIndex(
            nextPlayableIndex,
            autoplay: autoplay,
            isNaturalEnd: false,
          );
        } else {
          await stop();
        }
        return;
      }
    }
    _resetPlaybackTracking(track.id);
    _isCurrentMediaNetworkStream = false;
    _setMoodStreamingActive(isRemote && autoplay);
    // When streaming a remote track at reduced quality, reflect the transcoded
    // format so the UI does not show the high-quality badge for an MP3 stream.
    var rawTrack = _originalQueue.firstWhere(
      (t) => t.id == track.id,
      orElse: () => track,
    );
    if (!rawTrack.isExplicit) {
      // Refresh explicit status from DB asynchronously so track transitions
      // never block on a multi-table SQLite lookup before opening audio.
      final targetTrackId = track.id;
      unawaited(() async {
        final dbTrackResult = await _libraryRepository.getTrackById(
          targetTrackId,
        );
        dbTrackResult.fold(
          onFailure: (_) {},
          onSuccess: (dbTrack) {
            if (dbTrack.isExplicit && _trackedTrackId == targetTrackId) {
              _onTrackExplicitStatusUpdated(targetTrackId, true);
            }
          },
        );
      }());
    }
    final displayTrack =
        (rawTrack.source == .remote ||
                rawTrack.source == .sftp ||
                rawTrack.path.startsWith('remote://')) &&
            _streamingQuality.isLossy
        ? rawTrack.copyWith(
            format: 'mp3',
            bitrate: _streamingQuality.maxBitRateKbps,
          )
        : rawTrack;
    final startPosition =
        initialPosition ??
        ((track.isPodcast && track.playPositionMs >= 5000 && !track.isListened)
            ? Duration(milliseconds: track.playPositionMs)
            : null);
    _pendingResumePosition = startPosition;
    if (index >= 0 && index < _trackQueue.length) {
      _trackQueue[index] = displayTrack;
      _emitTrackQueue();
    }
    currentTrackSubject.add(displayTrack);
    mediaItem.add(_toMediaItem(displayTrack));
    // Reset progress position immediately alongside the new track metadata so
    // the seek bar never lingers at the previous track's ending timestamp
    // while the next stream URI is being resolved.
    playbackState.add(
      playbackState.value.copyWith(
        controls: _currentControls(playing: playbackState.value.playing),
        systemActions: _currentSystemActions,
        bufferedPosition: Duration.zero,
        updatePosition: startPosition ?? Duration.zero,
        queueIndex: _index,
      ),
    );
    _pendingAnalyzerPath = track.path;
    if (_shouldRunVisualizer) {
      _ensureAnalyzerPrepared();
    }

    if (autoplay) {
      try {
        final session = await AudioSession.instance;
        await session.setActive(true);
      } catch (error, stack) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'AudioSession.setActive failed',
        );
      }
    }

    String mediaPath = track.path;
    if (track.id.startsWith('rss_ep_')) {
      try {
        final episodeId = track.id.replaceFirst('rss_ep_', '');
        final safeEpId = episodeId.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
        final docs = await getApplicationDocumentsDirectory();
        final candidates = [
          p.join(docs.path, 'podcasts', 'rss_ep_$safeEpId.mp3'),
          p.join(docs.path, 'podcasts', 'rss_ep_$episodeId.mp3'),
          p.join(docs.path, 'podcasts', '$safeEpId.mp3'),
          p.join(docs.path, 'podcasts', '$episodeId.mp3'),
        ];
        for (final candidate in candidates) {
          if (File(candidate).existsSync()) {
            mediaPath = candidate;
            break;
          }
        }
      } catch (_) {}
    }
    if ((track.source == .remote ||
            track.source == .sftp ||
            track.path.startsWith('remote://')) &&
        !track.path.startsWith('http://') &&
        !track.path.startsWith('https://')) {
      CrashlyticsService.log(
        '[PlaybackRemote] Resolving remote track URI: trackId=${track.id}, '
        'source=${track.source.name}, autoplay=$autoplay, '
        'isForeground=$_isForeground, '
        'lifecycle=${CrashlyticsService.currentLifecycleState()}',
      );
      final uriRes = await _remoteRepository.getPlayableUri(track);
      String? failureMessage;
      uriRes.fold(
        onFailure: (failure) {
          failureMessage = failure.message;
          CrashlyticsService.log(
            '[PlaybackRemote] getPlayableUri FAILED: trackId=${track.id}, '
            'failure="${failure.message}", isForeground=$_isForeground, '
            'lifecycle=${CrashlyticsService.currentLifecycleState()}',
          );
          errorSubject.add('Cannot play "${track.title}": ${failure.message}');
        },
        onSuccess: (uri) {
          mediaPath = uri;
          CrashlyticsService.log(
            '[PlaybackRemote] getPlayableUri SUCCESS: trackId=${track.id}, '
            'isHttp=${uri.startsWith('http://') || uri.startsWith('https://')}',
          );
        },
      );
      // If URI resolution failed, mediaPath is still the raw remote://
      // scheme which media_kit cannot open. Skip to the next track.
      if (mediaPath == track.path && track.path.startsWith('remote://')) {
        // If credentials are unavailable for this remote server, avoid a
        // runaway skipping cascade that blows through the entire album in
        // milliseconds. Stop playback cleanly.
        if (failureMessage != null &&
            failureMessage!.toLowerCase().contains('credential')) {
          CrashlyticsService.log(
            '[PlaybackRemote] Stopping playback due to credential failure: '
            'trackId=${track.id}, failure="$failureMessage", '
            'isForeground=$_isForeground, '
            'lifecycle=${CrashlyticsService.currentLifecycleState()}',
          );
          CrashlyticsService.recordNonFatal(
            StateError('Playback stopped due to remote credential failure'),
            StackTrace.current,
            reason:
                'MediaKitAudioHandler stopped remote track ${track.id}: '
                '$failureMessage',
            information: [
              'trackId=${track.id}',
              'source=${track.source.name}',
              'failureMessage=$failureMessage',
              'autoplay=$autoplay',
              'isForeground=$_isForeground',
              'lifecycle=${CrashlyticsService.currentLifecycleState()}',
            ],
          );
          await stop();
          return;
        }

        final nextPlayableIndex = await _findNextPlayableIndex(_index + 1);
        if (nextPlayableIndex != null) {
          await _loadIndex(
            nextPlayableIndex,
            autoplay: autoplay,
            isNaturalEnd: false,
          );
        } else {
          await stop();
        }
        return;
      }
    }

    if (_trackedTrackId != track.id) return;

    if (mediaPath != track.path) {
      _pendingAnalyzerPath = mediaPath;
      if (_shouldRunVisualizer) {
        _ensureAnalyzerPrepared();
      }
    }

    // Debounced remote server sync: if track is from a remote source, query the source
    // server for track and tag updates and apply them (only on initial load, not resumes).
    if (isRemote && initialPosition == null) {
      unawaited(
        Future.delayed(const Duration(milliseconds: 500), () async {
          // Guard: only proceed if the same track is still active.
          if (_trackedTrackId != track.id) return;
          await _syncRemoteTrack(rawTrack);
        }),
      );
    }

    // Debounced background sync: re-read raw file/stream tags and update DB if changed.
    // Skip while backgrounded or when resuming mid-track — PCM/tag I/O is wasted.
    if (_isForeground && initialPosition == null) {
      final resolvedMediaPath = mediaPath;
      unawaited(
        Future.delayed(const Duration(milliseconds: 500), () async {
          // Guard: only sync if the same track is still active and still foreground.
          if (_trackedTrackId != track.id || !_isForeground) return;
          try {
            Map<String, String> rawTags = const {};
            bool isExplicit = rawTrack.isExplicit;

            if (resolvedMediaPath.startsWith('http://') ||
                resolvedMediaPath.startsWith('https://')) {
              // Remote stream: probe stream header via HTTP Range request
              final probeResult = await _remoteAudioTagProber.probeStream(
                resolvedMediaPath,
                maxBytes: 1048576,
              );
              rawTags = probeResult.rawTags;
              if (probeResult.isExplicit) {
                isExplicit = true;
              }
            } else {
              // Local file or cached remote file
              final result = await const MediaDurationReader().read(
                resolvedMediaPath,
                allowMediaKitFallback: false,
              );
              rawTags = result.rawTags;
              if (result.isExplicit) {
                isExplicit = true;
              }
            }

            if (isExplicit) {
              rawTags = Map<String, String>.from(rawTags);
              rawTags['ITUNESADVISORY'] = '1';
            }

            if (rawTags.isNotEmpty) {
              final enrichedTags = Map<String, String>.from(rawTags);
              final rgTrackGain = enrichedTags['REPLAYGAIN_TRACK_GAIN'];
              if (rgTrackGain != null && !enrichedTags.containsKey('LUFS')) {
                final clean = rgTrackGain
                    .replaceAll('dB', '')
                    .replaceAll(' ', '')
                    .replaceAll('\u0000', '')
                    .trim();
                final dbVal = double.tryParse(clean);
                if (dbVal != null) {
                  final lufsStr = '${(-18.0 - dbVal).toStringAsFixed(2)} LUFS';

                  enrichedTags['LUFS'] = lufsStr;
                  enrichedTags['TRACK_LOUDNESS'] = lufsStr;
                }
              }
              final rgAlbumGain = enrichedTags['REPLAYGAIN_ALBUM_GAIN'];
              if (rgAlbumGain != null &&
                  !enrichedTags.containsKey('ALBUM_LOUDNESS')) {
                final clean = rgAlbumGain
                    .replaceAll('dB', '')
                    .replaceAll(' ', '')
                    .replaceAll('\u0000', '')
                    .trim();
                final dbVal = double.tryParse(clean);
                if (dbVal != null) {
                  enrichedTags['ALBUM_LOUDNESS'] =
                      '${(-18.0 - dbVal).toStringAsFixed(2)} LUFS';
                }
              }

              await _trackTagRepository.syncTagsFromFile(
                track.id,
                track.path,
                enrichedTags,
              );
              if (_trackedTrackId == track.id && _normalizeVolume) {
                await _updateNormalizationForTrack(
                  track,
                  rawTags: enrichedTags,
                  applyImmediately: !_isFading,
                );
              }
            }

            final currentExplicit =
                currentTrack?.isExplicit ?? rawTrack.isExplicit;
            if ((isExplicit != rawTrack.isExplicit ||
                    isExplicit != currentExplicit) &&
                _trackedTrackId == track.id) {
              _onTrackExplicitStatusUpdated(track.id, isExplicit);
            }
            if (track.isRemote) {
              unawaited(_remoteRepository.resolveRemoteBackArtwork(track));
            }
          } catch (error, stack) {
            CrashlyticsService.recordNonFatal(
              error,
              stack,
              reason: 'Background tag sync failed for ${track.id}',
            );
          }
        }),
      );
    }

    _isCurrentMediaNetworkStream = isNetworkStreamUri(mediaPath);
    playbackState.add(
      playbackState.value.copyWith(
        controls: _currentControls(playing: playbackState.value.playing),
        systemActions: _currentSystemActions,
        processingState: _isCurrentMediaNetworkStream
            ? AudioProcessingState.buffering
            : AudioProcessingState.ready,
        bufferedPosition: Duration.zero,
        updatePosition: startPosition ?? Duration.zero,
        queueIndex: _index,
      ),
    );

    await _updateNormalizationForTrack(
      track,
      mediaPath: mediaPath,
      applyImmediately: false,
      allowNetworkProbe: false,
    );

    if (_crossfade && isNaturalEnd && autoplay && _activePlayer.state.playing) {
      await _ensureFadePlayer();
      final outgoingPlayer = _activePlayer;
      final incomingPlayer = _fadePlayer!;

      _activePlayer = incomingPlayer;
      _fadePlayer = outgoingPlayer;

      incomingPlayer.setVolume(0.0);
      await (_playerConfigFutures[incomingPlayer] ?? Future<void>.value());
      await incomingPlayer.open(
        _createMedia(mediaPath, start: startPosition),
        play: autoplay,
      );
      if (_speed != 1.0) {
        await incomingPlayer.setRate(_speed);
      }
      if (autoplay) {
        try {
          final session = await AudioSession.instance;
          await session.setActive(true);
          if (!incomingPlayer.state.playing) {
            await incomingPlayer.play();
          }
        } catch (_) {}
      }

      _fadeTimer?.cancel();
      _isFading = true;

      const fadeDurationMs = 3000;
      const steps = 30;
      final intervalMs = fadeDurationMs ~/ steps;
      int currentStep = 0;

      final startVolume = outgoingPlayer.state.volume > 0.0
          ? outgoingPlayer.state.volume
          : _targetVolume;

      _fadeTimer = Timer.periodic(Duration(milliseconds: intervalMs), (timer) {
        currentStep++;
        final volumes = computeCrossfadeVolumes(
          startVolume: startVolume,
          targetVolume: _targetVolume,
          progress: currentStep / steps,
        );

        outgoingPlayer.setVolume(volumes.outgoingVolume);
        incomingPlayer.setVolume(volumes.incomingVolume);

        if (currentStep >= steps) {
          timer.cancel();
          _isFading = false;
          incomingPlayer.setVolume(_targetVolume);
          outgoingPlayer.setVolume(0.0);
          unawaited(() async {
            try {
              await outgoingPlayer.pause();
            } catch (_) {}
            try {
              final session = await AudioSession.instance;
              await session.setActive(true);
              if (!incomingPlayer.state.playing) {
                await incomingPlayer.play();
              }
            } catch (_) {}
          }());
        }
      });
    } else {
      _fadeTimer?.cancel();
      _isFading = false;
      _player.setVolume(_targetVolume);
      await (_playerConfigFutures[_player] ?? Future<void>.value());
      await _player.open(
        _createMedia(mediaPath, start: startPosition),
        play: autoplay,
      );
      if (_speed != 1.0) {
        await _player.setRate(_speed);
      }
      if (autoplay) {
        try {
          final session = await AudioSession.instance;
          await session.setActive(true);
          if (!_player.state.playing) {
            await _player.play();
          }
        } catch (error, stack) {
          CrashlyticsService.recordNonFatal(
            error,
            stack,
            reason: '_player.play failed after open',
          );
        }
      }
      _fadePlayer?.setVolume(0.0);
      unawaited(_fadePlayer?.pause());
    }

    _preloadUpcomingTrack();

    if (autoplay) {
      unawaited(_scrobbleService?.onTrackPlaybackStarted(track));
    }

    if (track.isPodcast && track.id.startsWith('rss_ep_')) {
      final episodeId = track.id.replaceFirst('rss_ep_', '');
      try {
        final repo = GetIt.I<RssFeedRepository>();
        unawaited(
          repo.updateEpisodeProgress(
            episodeId: episodeId,
            positionMs: track.playPositionMs,
            isListened: track.isListened,
            isNew: false,
          ),
        );
      } catch (_) {}
    }

    await Future<void>.delayed(const Duration(milliseconds: 250));
    _syncExternalSurfaces();
    _refreshVisualizerPipeline();
    if (!_restoringSession) {
      _scheduleSessionSave(immediate: true);
    }
  }

  Media _createMedia(String path, {Duration? start}) {
    final isHttp = path.startsWith('http://') || path.startsWith('https://');
    return Media(
      path,
      start: start,
      httpHeaders: isHttp ? const {'User-Agent': 'EmberAudio/1.0'} : null,
    );
  }

  void _updatePodcastProgress(Track track, Duration position) {
    if (!track.id.startsWith('rss_ep_')) return;
    final episodeId = track.id.replaceFirst('rss_ep_', '');
    final posMs = position.inMilliseconds;
    final durMs = track.durationMs;
    final isListened = durMs > 0 && posMs >= durMs - 5000;

    // Ignore transient initial positions under 5 seconds so saved progress isn't overwritten
    if (posMs < 5000 && !isListened) {
      return;
    }

    try {
      final repo = GetIt.I<RssFeedRepository>();
      unawaited(
        repo.updateEpisodeProgress(
          episodeId: episodeId,
          positionMs: posMs,
          isListened: isListened,
          isNew: false,
        ),
      );
    } catch (_) {}
  }

  // ── Android Auto browse tree ──────────────────────────────────────────

  /// Media ID prefixes for the browse hierarchy.
  static const _browseLibrary = 'ember:library';
  static const _browseArtists = 'ember:artists';
  static const _browseArtistPrefix = 'ember:artist:';
  static const _browseAlbumPrefix = 'ember:album:';
  static const _browsePlaylists = 'ember:playlists';
  static const _browsePlaylistPrefix = 'ember:playlist:';
  static const _browseRss = 'ember:rss';
  static const _browseRssFeedPrefix = 'ember:rss_feed:';
  static const _browseShuffleArtistPrefix = 'ember:shuffle_artist:';
  static const _browseShuffleAlbumPrefix = 'ember:shuffle_album:';
  static const _browseShufflePlaylistPrefix = 'ember:shuffle_playlist:';

  /// Provides the browse tree that Android Auto queries via MediaBrowser.
  ///
  /// Hierarchy:
  /// ```
  /// Root
  ///  ├─ Library
  ///  │   └─ Artists
  ///  │       └─ Albums
  ///  │           └─ Tracks (playable)
  ///  ├─ Playlists
  ///  │   └─ Playlist
  ///  │       └─ Tracks (playable)
  ///  └─ RSS
  ///      └─ Podcast Feed
  ///          └─ Episodes (playable)
  /// ```
  @override
  Future<List<MediaItem>> getChildren(
    String parentMediaId, [
    Map<String, dynamic>? options,
  ]) async {
    switch (parentMediaId) {
      case AudioService.browsableRootId:
        return _getRootItems();
      case AudioService.recentRootId:
        final cur = currentTrack;
        if (cur != null) {
          return [_toMediaItem(cur, forBrowse: true)];
        }
        if (_trackQueue.isNotEmpty) {
          return [_toMediaItem(_trackQueue.first, forBrowse: true)];
        }
        return [];
      case _browseLibrary:
      case _browseArtists:
        return _getArtistItems();
      case _browsePlaylists:
        return _getPlaylistItems();
      case _browseRss:
        return _getRssFeedItems();
      default:
        if (parentMediaId.startsWith(_browseArtistPrefix)) {
          final artistName = parentMediaId.substring(
            _browseArtistPrefix.length,
          );
          return _getAlbumItemsForArtist(artistName);
        }
        if (parentMediaId.startsWith(_browseAlbumPrefix)) {
          // Format: ember:album:<artistName>/<albumName>
          final parts = parentMediaId.substring(_browseAlbumPrefix.length);
          final separatorIndex = parts.indexOf('/');
          if (separatorIndex > 0) {
            final artistName = parts.substring(0, separatorIndex);
            final albumName = parts.substring(separatorIndex + 1);
            return _getTrackItemsForAlbum(artistName, albumName);
          }
        }
        if (parentMediaId.startsWith(_browsePlaylistPrefix)) {
          final playlistId = parentMediaId.substring(
            _browsePlaylistPrefix.length,
          );
          return _getPlaylistTrackItems(playlistId);
        }
        if (parentMediaId.startsWith(_browseRssFeedPrefix)) {
          final feedId = parentMediaId.substring(_browseRssFeedPrefix.length);
          return _getRssEpisodeItems(feedId);
        }
        return [];
    }
  }

  List<MediaItem> _getRootItems() {
    return [
      MediaItem(
        id: _browseLibrary,
        title: 'Library',
        playable: false,
        artUri: Uri.parse(
          'android.resource://dev.morninglight.ember_audio/drawable/ic_tab_library',
        ),
        extras: const {
          'android.support.v4.media.CONTENT_STYLE_BROWSABLE_HINT': 1,
          'android.support.v4.media.CONTENT_STYLE_PLAYABLE_HINT': 1,
        },
      ),
      MediaItem(
        id: _browsePlaylists,
        title: 'Playlists',
        playable: false,
        artUri: Uri.parse(
          'android.resource://dev.morninglight.ember_audio/drawable/ic_tab_playlists',
        ),
        extras: const {
          'android.support.v4.media.CONTENT_STYLE_BROWSABLE_HINT': 1,
          'android.support.v4.media.CONTENT_STYLE_PLAYABLE_HINT': 1,
        },
      ),
      MediaItem(
        id: _browseRss,
        title: 'RSS',
        playable: false,
        artUri: Uri.parse(
          'android.resource://dev.morninglight.ember_audio/drawable/ic_tab_rss',
        ),
        extras: const {
          'android.support.v4.media.CONTENT_STYLE_BROWSABLE_HINT': 1,
          'android.support.v4.media.CONTENT_STYLE_PLAYABLE_HINT': 1,
        },
      ),
    ];
  }

  Future<List<MediaItem>> _getArtistItems() async {
    try {
      final result = await _libraryRepository.getArtistOverviews().timeout(
        const Duration(seconds: 2),
      );
      final artists = result.dataOrNull;
      if (artists == null) return [];
      return artists
          .map(
            (a) => MediaItem(
              id: '$_browseArtistPrefix${a.name}',
              title: a.name,
              playable: false,
              extras: {
                'trackCount': a.trackCount,
                'albumCount': a.albumCount,
                'android.support.v4.media.CONTENT_STYLE_BROWSABLE_HINT': 1,
              },
              artUri: _toContentOrRemoteArtUri(a.picturePath),
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<MediaItem>> _getAlbumItemsForArtist(String artistName) async {
    try {
      final result = await _libraryRepository
          .getAlbumOverviewsForArtist(artistName)
          .timeout(const Duration(seconds: 2));
      final albums = result.dataOrNull;
      if (albums == null || albums.isEmpty) return [];

      // Query ArtistOverview to retrieve the artist picture, album count, and track count.
      ArtistOverview? artistOverview;
      try {
        final artistsResult = await _libraryRepository
            .getArtistOverviews()
            .timeout(const Duration(seconds: 1));
        final artists = artistsResult.dataOrNull;
        if (artists != null && artists.isNotEmpty) {
          artistOverview = artists.firstWhere(
            (a) => a.name.toLowerCase() == artistName.toLowerCase(),
            orElse: () => artists.first,
          );
        }
      } catch (_) {}

      // Resolve artist genre from tracks if possible.
      String? resolvedGenre;
      try {
        final tracksResult = await _libraryRepository
            .getTracksForArtist(artistName)
            .timeout(const Duration(seconds: 1));
        final artistTracks = tracksResult.dataOrNull;
        if (artistTracks != null && artistTracks.isNotEmpty) {
          resolvedGenre = artistTracks
              .map((t) => t.genre?.trim())
              .firstWhere((g) => g != null && g.isNotEmpty, orElse: () => null);
        }
      } catch (_) {}

      final albumCount = artistOverview?.albumCount ?? albums.length;
      final totalTracks =
          artistOverview?.trackCount ??
          albums.fold<int>(0, (sum, a) => sum + a.trackCount);

      final artistShuffleSubtitle = formatArtistShuffleSubtitle(
        albumCount: albumCount,
        totalTracks: totalTracks,
        genre: resolvedGenre,
      );

      // Prioritize the artist's profile picture, falling back to first album art or vector shuffle.
      final artistPicturePath =
          artistOverview?.picturePath ?? albums.first.artworkPath;
      final artistArtUri =
          _toContentOrRemoteArtUri(artistPicturePath) ??
          Uri.parse(
            'android.resource://dev.morninglight.ember_audio/drawable/ic_shuffle',
          );

      final shuffleItem = MediaItem(
        id: '$_browseShuffleArtistPrefix$artistName',
        title: 'Shuffle',
        displayTitle: 'Shuffle',
        artist: artistShuffleSubtitle.isNotEmpty ? artistShuffleSubtitle : null,
        displaySubtitle: artistShuffleSubtitle.isNotEmpty
            ? artistShuffleSubtitle
            : null,
        playable: true,
        artUri: artistArtUri,
        extras: const {
          'android.support.v4.media.CONTENT_STYLE_PLAYABLE_HINT': 1,
        },
      );

      final albumItems = albums.map((a) {
        final displaySubtitle = formatAlbumSubtitle(
          albumArtist: a.artistName,
          currentArtist: artistName,
          year: a.year,
          trackCount: a.trackCount,
        );

        final albumKey = (a.id.isNotEmpty && a.id != 'unknown')
            ? a.id
            : a.title;
        return MediaItem(
          id: '$_browseAlbumPrefix$artistName/$albumKey',
          title: a.title,
          displayTitle: a.title,
          artist: displaySubtitle,
          displaySubtitle: displaySubtitle,
          playable: false,
          artUri: _toContentOrRemoteArtUri(a.artworkPath),
          extras: {
            'trackCount': a.trackCount,
            'android.support.v4.media.CONTENT_STYLE_PLAYABLE_HINT': 1,
          },
        );
      }).toList();

      return [shuffleItem, ...albumItems];
    } catch (_) {
      return [];
    }
  }

  Future<List<MediaItem>> _getTrackItemsForAlbum(
    String artistName,
    String albumName,
  ) async {
    try {
      final result = await _libraryRepository
          .getTracksForAlbum(artistName, albumName)
          .timeout(const Duration(seconds: 2));
      final tracks = result.dataOrNull;
      if (tracks == null || tracks.isEmpty) return [];

      final resolvedGenre = tracks
          .map((t) => t.genre?.trim())
          .firstWhere((g) => g != null && g.isNotEmpty, orElse: () => null);

      int? resolvedYear;
      String? albumArtworkPath;
      try {
        final albumsResult = await _libraryRepository
            .getAlbumOverviewsForArtist(artistName)
            .timeout(const Duration(seconds: 1));
        final albums = albumsResult.dataOrNull;
        if (albums != null && albums.isNotEmpty) {
          final matchedAlbum = albums.firstWhere(
            (a) =>
                a.id == albumName ||
                a.title.toLowerCase() == albumName.toLowerCase(),
            orElse: () => albums.first,
          );
          resolvedYear = matchedAlbum.year;
          albumArtworkPath = matchedAlbum.artworkPath;
        }
      } catch (_) {}

      albumArtworkPath ??=
          tracks.first.artworkPath ??
          tracks.first.largeArtworkPath ??
          tracks.first.mediumArtworkPath ??
          tracks.first.smallArtworkPath;

      final albumShuffleSubtitle = formatAlbumShuffleSubtitle(
        artistName: artistName,
        genre: resolvedGenre,
        year: resolvedYear,
      );

      final albumArtUri =
          _toContentOrRemoteArtUri(albumArtworkPath) ??
          Uri.parse(
            'android.resource://dev.morninglight.ember_audio/drawable/ic_shuffle',
          );

      final shuffleItem = MediaItem(
        id: '$_browseShuffleAlbumPrefix$artistName/$albumName',
        title: 'Shuffle',
        displayTitle: 'Shuffle',
        artist: albumShuffleSubtitle.isNotEmpty ? albumShuffleSubtitle : null,
        displaySubtitle: albumShuffleSubtitle.isNotEmpty
            ? albumShuffleSubtitle
            : null,
        playable: true,
        artUri: albumArtUri,
        extras: const {
          'android.support.v4.media.CONTENT_STYLE_PLAYABLE_HINT': 1,
        },
      );

      final trackItems = tracks.map((t) {
        final title = t.isExplicit ? '${t.title} 🅴' : t.title;
        final isDifferentArtist =
            t.artist.isNotEmpty &&
            t.artist.toLowerCase() != artistName.toLowerCase();
        final displaySubtitle = isDifferentArtist ? t.artist : null;

        return MediaItem(
          id: t.id,
          title: title,
          artist: isDifferentArtist ? t.artist : null,
          album: albumName,
          duration: t.duration,
          artUri: null,
          displayTitle: title,
          displaySubtitle: displaySubtitle,
          extras: {
            'path': t.path,
            'isHighQuality': t.isHighQuality,
            'format': t.format,
            'bitrate': t.bitrate,
            'sampleRate': t.sampleRate,
            'android.support.v4.media.CONTENT_STYLE_PLAYABLE_HINT': 1,
          },
          genre: t.genre,
        );
      }).toList();

      return [shuffleItem, ...trackItems];
    } catch (_) {
      return [];
    }
  }

  /// Formats the contextual subtitle for the artist shuffle action, mirroring CarPlay.
  @visibleForTesting
  static String formatArtistShuffleSubtitle({
    required int albumCount,
    required int totalTracks,
    String? genre,
  }) {
    final albumUnit = albumCount == 1 ? 'album' : 'albums';
    final trackUnit = totalTracks == 1 ? 'track' : 'tracks';
    final parts = <String>['$albumCount $albumUnit'];
    if (totalTracks > 0) {
      parts.add('$totalTracks $trackUnit');
    }
    if (genre != null && genre.trim().isNotEmpty) {
      parts.add(genre.trim());
    }
    return parts.join(' · ');
  }

  /// Formats the album row subtitle in the artist view, mirroring CarPlay.
  @visibleForTesting
  static String? formatAlbumSubtitle({
    required String albumArtist,
    required String currentArtist,
    int? year,
    required int trackCount,
  }) {
    final parts = <String>[];
    if (albumArtist.isNotEmpty &&
        albumArtist.toLowerCase() != currentArtist.toLowerCase()) {
      parts.add(albumArtist);
    }
    if (year != null && year > 0) {
      parts.add('$year');
    }
    if (trackCount > 0) {
      parts.add('$trackCount ${trackCount == 1 ? 'song' : 'songs'}');
    }
    return parts.isNotEmpty ? parts.join(' · ') : null;
  }

  /// Formats the contextual subtitle for the album shuffle action, mirroring CarPlay.
  @visibleForTesting
  static String formatAlbumShuffleSubtitle({
    required String artistName,
    String? genre,
    int? year,
  }) {
    final parts = <String>[];
    final trimmedArtist = artistName.trim();
    if (trimmedArtist.isNotEmpty) {
      parts.add(trimmedArtist);
    }
    if (genre != null && genre.trim().isNotEmpty) {
      parts.add(genre.trim());
    }
    if (year != null && year > 0) {
      parts.add('$year');
    }
    return parts.join(' · ');
  }

  Future<List<MediaItem>> _getPlaylistItems() async {
    try {
      // Take a single snapshot with a timeout instead of waiting indefinitely.
      final playlists = await _playlistRepository
          .watchPlaylists()
          .first
          .timeout(const Duration(seconds: 2), onTimeout: () => []);
      return playlists
          .map(
            (p) => MediaItem(
              id: '$_browsePlaylistPrefix${p.id}',
              title: p.name,
              playable: false,
              extras: {
                'trackCount': p.trackCount,
                'android.support.v4.media.CONTENT_STYLE_PLAYABLE_HINT': 1,
              },
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<MediaItem>> _getPlaylistTrackItems(String playlistId) async {
    try {
      final result = await _playlistRepository
          .getPlaylistTracks(playlistId)
          .timeout(const Duration(seconds: 2));
      final tracks = result.dataOrNull;
      if (tracks == null || tracks.isEmpty) return [];

      final shuffleItem = MediaItem(
        id: '$_browseShufflePlaylistPrefix$playlistId',
        title: 'Shuffle',
        displaySubtitle:
            '${tracks.length} ${tracks.length == 1 ? 'track' : 'tracks'}',
        playable: true,
        artUri: Uri.parse(
          'android.resource://dev.morninglight.ember_audio/drawable/ic_shuffle',
        ),
        extras: const {
          'android.support.v4.media.CONTENT_STYLE_PLAYABLE_HINT': 1,
        },
      );

      final trackItems = tracks
          .map((t) => _toMediaItem(t, forBrowse: true))
          .toList();
      return [shuffleItem, ...trackItems];
    } catch (_) {
      return [];
    }
  }

  Future<List<MediaItem>> _getRssFeedItems() async {
    try {
      final repo = GetIt.I<RssFeedRepository>();
      final result = await repo.getSubscribedFeeds().timeout(
        const Duration(seconds: 2),
      );
      final feeds = result.dataOrNull;
      if (feeds == null || feeds.isEmpty) return [];
      return feeds
          .map(
            (feed) => MediaItem(
              id: '$_browseRssFeedPrefix${feed.id}',
              title: feed.title,
              artist: feed.author,
              playable: false,
              artUri: _parseBrowseArtUri(feed.imageUrl),
              extras: {
                'trackCount': feed.episodeCount,
                'android.support.v4.media.CONTENT_STYLE_BROWSABLE_HINT': 1,
              },
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<MediaItem>> _getRssEpisodeItems(String feedId) async {
    try {
      final repo = GetIt.I<RssFeedRepository>();
      final feedsResult = await repo.getSubscribedFeeds();
      final feeds = feedsResult.dataOrNull ?? [];
      final feed = feeds.firstWhere(
        (f) => f.id == feedId,
        orElse: () => RssFeed(
          id: feedId,
          url: '',
          title: 'Podcast',
          createdAt: DateTime.now(),
        ),
      );

      final result = await repo
          .getEpisodesForFeed(feedId)
          .timeout(const Duration(seconds: 2));
      final episodes = result.dataOrNull;
      if (episodes == null || episodes.isEmpty) return [];
      return episodes
          .where((e) => !e.isHidden)
          .map((ep) => _toMediaItem(ep.toTrack(feed), forBrowse: true))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Starts playback when a user selects a track from the Android Auto browse
  /// tree. If the tapped track is already in the active queue it jumps to it;
  /// otherwise it loads the containing album/playlist as a new queue.
  @override
  Future<void> playFromMediaId(
    String mediaId, [
    Map<String, dynamic>? extras,
  ]) async {
    // Handle Shuffle actions from Android Auto browse tree.
    if (mediaId.startsWith(_browseShuffleArtistPrefix)) {
      final artistName = mediaId.substring(_browseShuffleArtistPrefix.length);
      try {
        final tracksResult = await _libraryRepository.getTracksForArtist(
          artistName,
        );
        final tracks = tracksResult.dataOrNull;
        if (tracks != null && tracks.isNotEmpty) {
          final shuffled = List<Track>.from(tracks)..shuffle();
          await setShuffleMode(AudioServiceShuffleMode.all);
          await setTrackQueue(shuffled, startIndex: 0);
          await play();
        }
      } catch (_) {}
      return;
    }

    if (mediaId.startsWith(_browseShuffleAlbumPrefix)) {
      final parts = mediaId.substring(_browseShuffleAlbumPrefix.length);
      final separatorIndex = parts.indexOf('/');
      if (separatorIndex > 0) {
        final artistName = parts.substring(0, separatorIndex);
        final albumName = parts.substring(separatorIndex + 1);
        try {
          final tracksResult = await _libraryRepository.getTracksForAlbum(
            artistName,
            albumName,
          );
          final tracks = tracksResult.dataOrNull;
          if (tracks != null && tracks.isNotEmpty) {
            final shuffled = List<Track>.from(tracks)..shuffle();
            await setShuffleMode(AudioServiceShuffleMode.all);
            await setTrackQueue(shuffled, startIndex: 0);
            await play();
          }
        } catch (_) {}
      }
      return;
    }

    if (mediaId.startsWith(_browseShufflePlaylistPrefix)) {
      final playlistId = mediaId.substring(_browseShufflePlaylistPrefix.length);
      try {
        final tracksResult = await _playlistRepository.getPlaylistTracks(
          playlistId,
        );
        final tracks = tracksResult.dataOrNull;
        if (tracks != null && tracks.isNotEmpty) {
          final shuffled = List<Track>.from(tracks)..shuffle();
          await setShuffleMode(AudioServiceShuffleMode.all);
          await setTrackQueue(shuffled, startIndex: 0);
          await play();
        }
      } catch (_) {}
      return;
    }

    // Check whether the track is already in the active queue.
    final queueIndex = _trackQueue.indexWhere((t) => t.id == mediaId);
    if (queueIndex >= 0) {
      await skipToQueueItem(queueIndex);
      return;
    }

    // Handle RSS podcast episodes.
    if (mediaId.startsWith('rss_ep_')) {
      final episodeId = mediaId.replaceFirst('rss_ep_', '');
      try {
        final repo = GetIt.I<RssFeedRepository>();
        final feedIdRes = await repo.getFeedIdForEpisode(episodeId);
        final feedId = feedIdRes.dataOrNull;
        if (feedId != null) {
          final feedRes = await repo.getFeedWithEpisodes(feedId);
          final feed = feedRes.dataOrNull;
          if (feed != null) {
            final tracks = feed.episodes
                .where((e) => !e.isHidden)
                .map((e) => e.toTrack(feed))
                .toList();
            final startIndex = tracks.indexWhere((t) => t.id == mediaId);
            await setTrackQueue(
              tracks,
              startIndex: startIndex >= 0 ? startIndex : 0,
            );
            return;
          }
        }
      } catch (_) {}
      return;
    }

    // Look up the track from the library to build a new queue.
    final result = await _libraryRepository.getTrackById(mediaId);
    await result.fold(
      onFailure: (_) async {},
      onSuccess: (track) async {
        // Try to load all tracks for the same album as a natural queue.
        final albumKey =
            (track.albumId != null &&
                track.albumId!.isNotEmpty &&
                track.albumId != 'unknown')
            ? track.albumId!
            : track.album;
        final albumResult = await _libraryRepository.getTracksForAlbum(
          track.artist,
          albumKey,
        );
        await albumResult.fold(
          onFailure: (_) async {
            await setTrackQueue([track]);
          },
          onSuccess: (albumTracks) async {
            if (albumTracks.isEmpty) {
              await setTrackQueue([track]);
              return;
            }
            final startIndex = albumTracks.indexWhere((t) => t.id == mediaId);
            await setTrackQueue(
              albumTracks,
              startIndex: startIndex < 0 ? 0 : startIndex,
            );
          },
        );
      },
    );
  }

  Future<void> _syncRemoteTrack(Track track) async {
    try {
      final syncRes = await _remoteRepository.syncTrackMetadata(track);
      await syncRes.fold(
        onFailure: (failure) async {},
        onSuccess: (updatedTrack) async {
          final isExplicitConfirmed =
              track.isExplicit ||
              currentTrack?.isExplicit == true ||
              updatedTrack.isExplicit;
          final effectiveTrack = isExplicitConfirmed && !updatedTrack.isExplicit
              ? updatedTrack.copyWith(isExplicit: true)
              : updatedTrack;
          final trackChanged =
              effectiveTrack.id == track.id && effectiveTrack != track;
          if (trackChanged) {
            final origIdx = _originalQueue.indexWhere((t) => t.id == track.id);
            if (origIdx != -1) {
              _originalQueue[origIdx] = effectiveTrack;
            }

            final qIdx = _trackQueue.indexWhere((t) => t.id == track.id);
            if (qIdx != -1) {
              _trackQueue[qIdx] = effectiveTrack;
              _emitTrackQueue();
              queue.add(_trackQueue.map(_toMediaItem).toList());
            }

            if (_trackedTrackId == track.id) {
              final displayTrack =
                  (effectiveTrack.isRemote && _streamingQuality.isLossy)
                  ? effectiveTrack.copyWith(
                      format: 'mp3',
                      bitrate: _streamingQuality.maxBitRateKbps,
                    )
                  : effectiveTrack;
              currentTrackSubject.add(displayTrack);
              mediaItem.add(_toMediaItem(displayTrack));
            }
          }

          if (_trackedTrackId == track.id && _normalizeVolume) {
            await _updateNormalizationForTrack(
              trackChanged ? updatedTrack : track,
              applyImmediately: !_isFading,
            );
          }
        },
      );
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Sync remote track metadata failed for ${track.id}',
      );
    }
  }

  void _onTrackExplicitStatusUpdated(String trackId, bool isExplicit) {
    final origIdx = _originalQueue.indexWhere((t) => t.id == trackId);
    if (origIdx != -1) {
      _originalQueue[origIdx] = _originalQueue[origIdx].copyWith(
        isExplicit: isExplicit,
      );
    }

    final current = currentTrack;
    if (current != null && current.id == trackId) {
      final updated = current.copyWith(isExplicit: isExplicit);
      currentTrackSubject.add(updated);
      mediaItem.add(_toMediaItem(updated));
      unawaited(_libraryRepository.upsertTrack(updated));
    }

    final qIdx = _trackQueue.indexWhere((t) => t.id == trackId);
    if (qIdx != -1) {
      _trackQueue[qIdx] = _trackQueue[qIdx].copyWith(isExplicit: isExplicit);
      _emitTrackQueue();
      if (current == null || current.id != trackId) {
        unawaited(_libraryRepository.upsertTrack(_trackQueue[qIdx]));
      }
    }
  }

  // ── MediaItem conversion ────────────────────────────────────────────

  MediaItem _toMediaItem(Track track, {bool forBrowse = false}) {
    final title = track.isExplicit ? '${track.title} 🅴' : track.title;

    final String? displaySubtitle = track.artist.isNotEmpty
        ? track.artist
        : null;

    final artPath =
        track.largeArtworkPath ??
        track.artworkPath ??
        track.mediumArtworkPath ??
        track.smallArtworkPath;

    final localFilePath = _resolveLocalFilePath(artPath);
    final Uri? artUri = _toContentOrRemoteArtUri(artPath);

    return MediaItem(
      id: track.id,
      title: title,
      artist: track.artist.isEmpty ? null : track.artist,
      album: track.album.isEmpty ? null : track.album,
      duration: track.duration,
      artUri: artUri,
      displayTitle: title,
      displaySubtitle: displaySubtitle,
      displayDescription: null,
      extras: {
        'path': track.path,
        'isHighQuality': track.isHighQuality,
        'format': track.format,
        'bitrate': track.bitrate,
        'sampleRate': track.sampleRate,
        'artCacheFile': ?localFilePath,
        if (forBrowse)
          'android.support.v4.media.CONTENT_STYLE_PLAYABLE_HINT': 1,
      },
      genre: track.genre,
    );
  }

  static String? _resolveLocalFilePath(String? pathOrUrl) {
    if (pathOrUrl == null || pathOrUrl.isEmpty) return null;
    final trimmed = pathOrUrl.trim();
    if (trimmed.startsWith('file://')) {
      return Uri.tryParse(trimmed)?.toFilePath();
    }
    if (trimmed.startsWith('/')) {
      return trimmed;
    }
    return null;
  }

  /// Converts a local file path or remote URL to a URI that can be safely loaded
  /// across processes by Android Auto and MediaBrowser clients.
  ///
  /// On Android, internal local files (`/data/user/0/...`) cannot be opened directly
  /// by external process UIDs. They are mapped to secure `content://<authority>.artwork/...`
  /// URIs backed by [ArtworkContentProvider].
  static Uri? _toContentOrRemoteArtUri(
    String? pathOrUrl, {
    bool? forceAndroid,
  }) {
    if (pathOrUrl == null || pathOrUrl.isEmpty) return null;
    final trimmed = pathOrUrl.trim();
    if (trimmed.startsWith('http://') ||
        trimmed.startsWith('https://') ||
        trimmed.startsWith('content://') ||
        trimmed.startsWith('android.resource://')) {
      return Uri.tryParse(trimmed);
    }

    final isAndroid =
        forceAndroid ?? (defaultTargetPlatform == TargetPlatform.android);
    final filePath = trimmed.startsWith('file://')
        ? (Uri.tryParse(trimmed)?.toFilePath() ?? trimmed)
        : trimmed;

    if (filePath.startsWith('/') && isAndroid) {
      final config = GetIt.I.isRegistered<AppConfig>()
          ? GetIt.I<AppConfig>()
          : null;
      final authority =
          'dev.morninglight.ember_audio${config?.applicationIdSuffix ?? ''}.artwork';
      return Uri(scheme: 'content', host: authority, path: filePath);
    }
    return _parseArtUri(trimmed);
  }

  static Uri? _parseArtUri(String? pathOrUrl) {
    if (pathOrUrl == null || pathOrUrl.isEmpty) return null;
    final trimmed = pathOrUrl.trim();
    if (trimmed.startsWith('http://') ||
        trimmed.startsWith('https://') ||
        trimmed.startsWith('content://') ||
        trimmed.startsWith('android.resource://') ||
        trimmed.startsWith('file://')) {
      return Uri.tryParse(trimmed);
    }
    return Uri.file(trimmed);
  }

  /// Sanitizes art URIs for external MediaBrowser clients (e.g. Android Auto).
  static Uri? _parseBrowseArtUri(String? pathOrUrl) {
    final uri = _toContentOrRemoteArtUri(pathOrUrl);
    if (uri == null) return null;
    if (uri.scheme == 'http' ||
        uri.scheme == 'https' ||
        uri.scheme == 'content' ||
        uri.scheme == 'android.resource') {
      return uri;
    }
    return null;
  }

  /// Exposed for testing art URI resolution across platforms and external clients.
  @visibleForTesting
  static Uri? parseBrowseArtUri(String? pathOrUrl, {bool? forceAndroid}) =>
      _toContentOrRemoteArtUri(pathOrUrl, forceAndroid: forceAndroid);

  void _applyShuffle({required bool keepCurrent}) {
    final current = keepCurrent ? currentTrack : null;
    final shuffled = List<Track>.from(_originalQueue)..shuffle(_random);
    if (current != null) {
      shuffled.removeWhere((t) => t.id == current.id);
      shuffled.insert(0, current);
      _index = 0;
    }
    _trackQueue = shuffled;
  }

  void _syncExternalSurfaces({bool throttle = false}) {
    final foreground = _isForeground;

    if (throttle &&
        DateTime.now().difference(_lastExternalSync) <
            const Duration(milliseconds: 800)) {
      return;
    }
    _lastExternalSync = DateTime.now();

    if (_externalSyncInFlight) {
      _externalSyncQueued = true;
      return;
    }
    unawaited(_runExternalSync(foreground: foreground));
  }

  Future<void> _runExternalSync({required bool foreground}) async {
    _externalSyncInFlight = true;
    try {
      do {
        _externalSyncQueued = false;
        final track = currentTrack;
        final position = _player.state.position;
        final duration = (track != null && track.durationMs > 0)
            ? Duration(milliseconds: track.durationMs)
            : _player.state.duration;
        final playing = isPlaying;
        // Widget only shows the next 3 upcoming tracks.
        final upcomingStart = min(_index + 1, _trackQueue.length);
        final upcomingEnd = min(upcomingStart + 3, _trackQueue.length);
        final upcoming = upcomingStart < upcomingEnd
            ? _trackQueue.sublist(upcomingStart, upcomingEnd)
            : const <Track>[];

        try {
          await _homeWidgetSyncService.sync(
            track: track,
            isPlaying: playing,
            position: position,
            duration: duration,
            queue: upcoming,
            includePosition: true,
          );
        } on Object catch (error, stack) {
          CrashlyticsService.recordNonFatal(
            error,
            stack,
            reason: '_homeWidgetSyncService sync failed',
          );
        }
      } while (_externalSyncQueued);
    } finally {
      _externalSyncInFlight = false;
    }
  }

  void _startAmplitudeTicker() {
    _amplitudeTimer?.cancel();
    if (!_shouldRunVisualizer) return;
    _amplitudeTimer = Timer.periodic(_amplitudeInterval, (_) {
      if (!_shouldRunVisualizer) {
        _amplitudeTimer?.cancel();
        return;
      }
      final position = _player.state.position;
      final samples = _visualizerStyle == .waveform
          ? _audioAnalyzer.waveformAt(position)
          : _audioAnalyzer.spectrumAt(position);
      amplitudeSubject.add(samples);
    });
  }

  /// Computes outgoing and incoming volumes for crossfade progression [0.0..1.0].
  @visibleForTesting
  static ({double outgoingVolume, double incomingVolume})
  computeCrossfadeVolumes({
    required double startVolume,
    required double targetVolume,
    required double progress,
  }) {
    final clampedProgress = progress.clamp(0.0, 1.0);
    final outgoingVol = startVolume * (1.0 - clampedProgress);
    final incomingVol = targetVolume * clampedProgress;
    return (outgoingVolume: outgoingVol, incomingVolume: incomingVol);
  }

  /// Returns `true` when playback should automatically resume after an audio
  /// interruption ends.
  ///
  /// Only resumes for transient pause interruptions where the OS indicates
  /// playback should resume ([AudioInterruptionType.pause]), preventing
  /// accidental auto-play when connecting headphones after a route disconnect
  /// such as turning off CarPlay.
  @visibleForTesting
  static bool shouldResumeAfterInterruption({
    required bool wasPlayingBeforeInterruption,
    required bool isBegin,
    required AudioInterruptionType type,
  }) {
    return !isBegin &&
        wasPlayingBeforeInterruption &&
        type == AudioInterruptionType.pause;
  }

  Future<void> _initAudioSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(
        const AudioSessionConfiguration.music().copyWith(
          avAudioSessionCategoryOptions:
              AVAudioSessionCategoryOptions.allowAirPlay |
              AVAudioSessionCategoryOptions.allowBluetooth |
              AVAudioSessionCategoryOptions.allowBluetoothA2dp,
        ),
      );

      _interruptionSub = session.interruptionEventStream.listen((event) {
        if (event.begin) {
          _wasPlayingBeforeInterruption = isPlaying;
          unawaited(_pauseInternal(clearInterruptionResume: false));
        } else {
          final shouldResume = shouldResumeAfterInterruption(
            wasPlayingBeforeInterruption: _wasPlayingBeforeInterruption,
            isBegin: event.begin,
            type: event.type,
          );
          _wasPlayingBeforeInterruption = false;
          if (shouldResume) {
            unawaited(play());
          }
        }
      });

      _devicesChangedSub = session.devicesChangedEventStream.listen((event) {
        final hadExternalOutputRemoved = event.devicesRemoved.any(
          (d) =>
              d.isOutput &&
              (d.type == AudioDeviceType.bluetoothA2dp ||
                  d.type == AudioDeviceType.bluetoothLe ||
                  d.type == AudioDeviceType.bluetoothSco ||
                  d.type == AudioDeviceType.hearingAid ||
                  d.type == AudioDeviceType.wiredHeadphones ||
                  d.type == AudioDeviceType.wiredHeadset ||
                  d.type == AudioDeviceType.usbAudio ||
                  d.type == AudioDeviceType.auxLine ||
                  d.type == AudioDeviceType.lineAnalog ||
                  d.type == AudioDeviceType.lineDigital ||
                  d.type == AudioDeviceType.airPlay ||
                  d.type == AudioDeviceType.carAudio),
        );
        if (hadExternalOutputRemoved && isPlaying) {
          _audioDeviceFailedWhilePaused = true;
          _wasPlayingBeforeInterruption = false;
          unawaited(_pauseInternal(clearInterruptionResume: true));
        }
      });

      _becomingNoisySub = session.becomingNoisyEventStream.listen((_) {
        _audioDeviceFailedWhilePaused = true;
        _wasPlayingBeforeInterruption = false;
        unawaited(_pauseInternal(clearInterruptionResume: true));
      });
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: '_initAudioSession failed',
      );
    }
  }

  /// Releases player resources.
  Future<void> release() async {
    _sleepTimerCountdown?.cancel();
    _sleepTimerCountdown = null;
    _sessionSaveTimer?.cancel();
    await _savePlaybackSession();
    _amplitudeTimer?.cancel();
    _fadeTimer?.cancel();
    _prefetchTimer?.cancel();
    _prefetchTimer = null;
    _setMoodStreamingActive(false);
    await _settingsSub?.cancel();
    _durationDebounceTimer?.cancel();
    _durationDebounceTimer = null;
    await _interruptionSub?.cancel();
    await _becomingNoisySub?.cancel();
    await _devicesChangedSub?.cancel();
    await _routeDisconnectedSub?.cancel();
    await _powerModeSub?.cancel();
    for (final player in _playerSubs.keys.toList(growable: false)) {
      await _cancelPlayerSubs(player);
    }
    _audioAnalyzer.clear();
    await currentTrackSubject.close();
    await trackQueueSubject.close();
    await amplitudeSubject.close();
    await errorSubject.close();
    await _sleepTimerSubject.close();
    await _playerA.dispose();
    final secondary = _playerB;
    if (secondary != null && !identical(secondary, _playerA)) {
      await secondary.dispose();
    }
    _playerB = null;
    _fadePlayer = null;
  }
}
