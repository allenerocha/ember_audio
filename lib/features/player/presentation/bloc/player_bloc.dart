// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/lyric.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/playback_power_mode.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/lyrics_repository.dart';
import 'package:ember_audio/features/player/data/audio_routing_service.dart';
import 'package:ember_audio/features/player/data/playback_origin_store.dart';
import 'package:ember_audio/features/player/domain/entities/audio_route_info.dart';
import 'package:ember_audio/features/player/domain/entities/sleep_timer.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

/// Player events.
sealed class PlayerEvent extends Equatable {
  const PlayerEvent();

  @override
  List<Object?> get props => [];
}

/// Starts listening to player streams.
final class PlayerStarted extends PlayerEvent {
  /// Creates the event.
  const PlayerStarted();
}

/// Internal event dispatched when an error stream message arrives.
final class _PlayerErrorReceived extends PlayerEvent {
  const _PlayerErrorReceived(this.error);
  final String error;

  @override
  List<Object?> get props => [error];
}

/// Requests lyrics to be loaded for the current track.
final class PlayerLyricsRequested extends PlayerEvent {
  /// Creates the event.
  const PlayerLyricsRequested();
}

/// Sets lyrics from a user-selected .lrc file path.
final class PlayerLyricsFileSelected extends PlayerEvent {
  /// Creates the event with target [filePath].
  const PlayerLyricsFileSelected(this.filePath);

  /// Target .lrc file path.
  final String filePath;

  @override
  List<Object?> get props => [filePath];
}

/// Saves lyrics text directly to track metadata tags.
final class PlayerLyricsSaved extends PlayerEvent {
  /// Creates the event with [lyricsText].
  const PlayerLyricsSaved(this.lyricsText);

  /// Raw lyrics content.
  final String lyricsText;

  @override
  List<Object?> get props => [lyricsText];
}

/// Plays a queue starting at [startIndex].
final class PlayerPlayTracks extends PlayerEvent {
  /// Creates the event.
  const PlayerPlayTracks(
    this.tracks, {
    this.startIndex = 0,
    this.activePlaylistId,
    this.activePlaylistName,
    this.activeAlbumArtistKey,
    this.activeAlbumKey,
    this.activeArtistKey,
    this.preservePlayback = false,
    this.updateQueueOrigin = true,
  });

  /// Queue tracks.
  final List<Track> tracks;

  /// Start index.
  final int startIndex;

  /// Playlist id when playback is bound to a playlist.
  final String? activePlaylistId;

  /// Name of playlist if queue is played from a playlist.
  final String? activePlaylistName;

  /// Artist key when playback is bound to an album (`artistId ?? artistLabel`).
  final String? activeAlbumArtistKey;

  /// Album key when playback is bound to an album (`albumId ?? albumLabel`).
  final String? activeAlbumKey;

  /// Artist key when playback is bound to an artist (`artistId ?? artistLabel`).
  final String? activeArtistKey;

  /// When true, keep current playback if the start track is already active.
  final bool preservePlayback;

  /// When true, replace the queue-origin binding from this event.
  ///
  /// Set to false for in-queue jumps (now playing / queue sheet) so the
  /// playlist/album sync subscription stays active.
  final bool updateQueueOrigin;

  @override
  List<Object?> get props => [
    tracks,
    startIndex,
    activePlaylistId,
    activePlaylistName,
    activeAlbumArtistKey,
    activeAlbumKey,
    activeArtistKey,
    preservePlayback,
    updateQueueOrigin,
  ];
}

/// Internal: source playlist/album membership changed; sync the live queue.
final class _PlayerSourceQueueSyncRequested extends PlayerEvent {
  const _PlayerSourceQueueSyncRequested(this.tracks);

  final List<Track> tracks;

  @override
  List<Object?> get props => [tracks];
}

/// Queues tracks to play next.
final class PlayerPlayNext extends PlayerEvent {
  /// Creates the event.
  const PlayerPlayNext(this.tracks);

  /// Tracks to play next.
  final List<Track> tracks;

  @override
  List<Object?> get props => [tracks];
}

/// Appends tracks to the end of the active queue.
final class PlayerAppendTracks extends PlayerEvent {
  /// Creates the event.
  const PlayerAppendTracks(this.tracks);

  /// Tracks to append.
  final List<Track> tracks;

  @override
  List<Object?> get props => [tracks];
}

/// Updates metadata of existing tracks in the active queue and current track.
final class PlayerTracksUpdated extends PlayerEvent {
  /// Creates the event.
  const PlayerTracksUpdated(this.tracks);

  /// Updated tracks.
  final List<Track> tracks;

  @override
  List<Object?> get props => [tracks];
}

/// Updates player state to mirror an external session (such as a Mixtape guest session).
final class PlayerRemoteSessionUpdated extends PlayerEvent {
  /// Creates the event.
  const PlayerRemoteSessionUpdated({
    required this.currentTrack,
    required this.queue,
    required this.isPlaying,
    required this.position,
    required this.duration,
  });

  /// Remote currently playing track.
  final Track? currentTrack;

  /// Remote active queue.
  final List<Track> queue;

  /// Whether remote host is playing.
  final bool isPlaying;

  /// Remote current position.
  final Duration position;

  /// Remote track duration.
  final Duration duration;

  @override
  List<Object?> get props => [
    currentTrack,
    queue,
    isPlaying,
    position,
    duration,
  ];
}

/// Clears remote session mirror and returns to local player state.
final class PlayerRemoteSessionCleared extends PlayerEvent {
  /// Creates the event.
  const PlayerRemoteSessionCleared();
}

/// Reorders queue items.
final class PlayerQueueReordered extends PlayerEvent {
  /// Creates the event.
  const PlayerQueueReordered(this.oldIndex, this.newIndex);

  /// Original index.
  final int oldIndex;

  /// New target index.
  final int newIndex;

  @override
  List<Object?> get props => [oldIndex, newIndex];
}

/// Removes an item at [index] from the queue.
final class PlayerQueueItemRemoved extends PlayerEvent {
  /// Creates the event.
  const PlayerQueueItemRemoved(this.index);

  /// Target queue index to remove.
  final int index;

  @override
  List<Object?> get props => [index];
}

/// Clears the entire play queue and resets the active queue origin.
final class PlayerQueueCleared extends PlayerEvent {
  /// Creates the event.
  const PlayerQueueCleared();
}

/// Toggles play/pause.
final class PlayerPlayPauseToggled extends PlayerEvent {
  /// Creates the event.
  const PlayerPlayPauseToggled();
}

/// Seeks to [position].
final class PlayerSeeked extends PlayerEvent {
  /// Creates the event.
  const PlayerSeeked(this.position);

  /// Target position.
  final Duration position;

  @override
  List<Object?> get props => [position];
}

/// Skips to the next track.
final class PlayerNextRequested extends PlayerEvent {
  /// Creates the event.
  const PlayerNextRequested();
}

/// Skips to the previous track.
final class PlayerPreviousRequested extends PlayerEvent {
  /// Creates the event.
  const PlayerPreviousRequested();
}

/// Toggles shuffle mode.
final class PlayerShuffleToggled extends PlayerEvent {
  /// Creates the event.
  const PlayerShuffleToggled();
}

/// Cycles repeat mode.
final class PlayerRepeatCycled extends PlayerEvent {
  /// Creates the event.
  const PlayerRepeatCycled();
}

/// Internal: realtime visualizer amplitudes arrived.
final class _PlayerAmplitudesReceived extends PlayerEvent {
  const _PlayerAmplitudesReceived(this.amplitudes);
  final List<double> amplitudes;

  @override
  List<Object?> get props => [amplitudes];
}

/// Changes visualizer style.
final class PlayerVisualizerChanged extends PlayerEvent {
  /// Creates the event.
  const PlayerVisualizerChanged(this.style);

  /// Target style.
  final VisualizerStyle style;

  @override
  List<Object?> get props => [style];
}

/// Changes display mode.
final class PlayerDisplayModeChanged extends PlayerEvent {
  /// Creates the event.
  const PlayerDisplayModeChanged(this.displayMode);

  /// Target display mode.
  final NowPlayingDisplayMode displayMode;

  @override
  List<Object?> get props => [displayMode];
}

/// Reports whether Now Playing is currently showing a visualizer page.
///
/// Used to stop FFT work when the user is on artwork/lyrics or has left
/// the now-playing surface entirely.
final class PlayerVisualizerViewportChanged extends PlayerEvent {
  /// Creates the event.
  const PlayerVisualizerViewportChanged(this.isVisible);

  /// Whether a visualizer page is visible on screen.
  final bool isVisible;

  @override
  List<Object?> get props => [isVisible];
}

/// Updates playback speed multiplier.
final class PlayerPlaybackSpeedChanged extends PlayerEvent {
  /// Creates the event.
  const PlayerPlaybackSpeedChanged(this.speed);

  /// Playback speed multiplier (e.g. 0.25, 1.0, 2.0).
  final double speed;

  @override
  List<Object?> get props => [speed];
}

/// Starts a duration-based sleep timer.
final class PlayerSleepTimerStarted extends PlayerEvent {
  /// Creates the event.
  const PlayerSleepTimerStarted({required this.duration, this.fadeOut = true});

  /// Target countdown duration.
  final Duration duration;

  /// Whether to smoothly fade out audio volume before stopping.
  final bool fadeOut;

  @override
  List<Object?> get props => [duration, fadeOut];
}

/// Starts an end-of-track sleep timer.
final class PlayerSleepTimerEndOfTrackStarted extends PlayerEvent {
  /// Creates the event.
  const PlayerSleepTimerEndOfTrackStarted({this.fadeOut = true});

  /// Whether to smoothly fade out audio volume before stopping.
  final bool fadeOut;

  @override
  List<Object?> get props => [fadeOut];
}

/// Cancels the active sleep timer.
final class PlayerSleepTimerCancelled extends PlayerEvent {
  /// Creates the event.
  const PlayerSleepTimerCancelled();
}

/// Extends an active sleep timer.
final class PlayerSleepTimerExtended extends PlayerEvent {
  /// Creates the event.
  const PlayerSleepTimerExtended(this.extension);

  /// Additional duration to add to the timer.
  final Duration extension;

  @override
  List<Object?> get props => [extension];
}

/// Toggles the favorite / liked status of a track.
final class PlayerTrackFavoriteToggled extends PlayerEvent {
  /// Creates the event.
  const PlayerTrackFavoriteToggled([this.trackId]);

  /// Optional specific track id. If null, operates on `currentTrack`.
  final String? trackId;

  @override
  List<Object?> get props => [trackId];
}

/// Internal event dispatched when sleep timer ticks or changes state.
final class _PlayerSleepTimerUpdated extends PlayerEvent {
  const _PlayerSleepTimerUpdated(this.sleepTimer);

  final SleepTimerState sleepTimer;

  @override
  List<Object?> get props => [sleepTimer];
}

/// Internal event dispatched when audio output route changes.
final class _PlayerAudioRouteUpdated extends PlayerEvent {
  const _PlayerAudioRouteUpdated(this.audioRoute);

  final AudioRouteInfo audioRoute;

  @override
  List<Object?> get props => [audioRoute];
}

/// Internal event dispatched when an external playback surface updates queue origin.
final class _PlayerOriginUpdated extends PlayerEvent {
  const _PlayerOriginUpdated(this.origin);

  final PlaybackOrigin origin;

  @override
  List<Object?> get props => [origin];
}

/// Player state.
final class PlayerViewState extends Equatable {
  /// Creates player state.
  const PlayerViewState({
    this.currentTrack,
    this.queue = const [],
    this.isPlaying = false,
    this.isBuffering = false,
    this.position = Duration.zero,
    this.bufferedPosition = Duration.zero,
    this.duration = Duration.zero,
    this.amplitudes = const [],
    this.shuffleEnabled = false,
    this.repeatMode = .off,
    this.visualizerStyle = .bars,
    this.displayMode = .artwork,
    this.activePlaylistId,
    this.activePlaylistName,
    this.activeAlbumArtistKey,
    this.activeAlbumKey,
    this.activeArtistKey,
    this.errorMessage,
    this.lyrics,
    this.isLoadingLyrics = false,
    this.playbackSpeed = 1.0,
    this.sleepTimer = const SleepTimerState(),
    this.audioRoute = AudioRouteInfo.defaultSpeaker,
  });

  /// Currently active track.
  final Track? currentTrack;

  /// Play queue.
  final List<Track> queue;

  /// Playback status.
  final bool isPlaying;

  /// Buffering status.
  final bool isBuffering;

  /// Current position.
  final Duration position;

  /// Buffered position.
  final Duration bufferedPosition;

  /// Total duration.
  final Duration duration;

  /// Realtime spectrum band amplitudes (normalized 0.0 - 1.0).
  final List<double> amplitudes;

  /// Shuffle mode active.
  final bool shuffleEnabled;

  /// Current repeat mode.
  final RepeatMode repeatMode;

  /// Current visualizer style.
  final VisualizerStyle visualizerStyle;

  /// Current now-playing surface display mode.
  final NowPlayingDisplayMode displayMode;

  /// Playlist id when the queue is bound to a playlist.
  final String? activePlaylistId;

  /// Name of the currently active playlist (if playback was started from a playlist).
  final String? activePlaylistName;

  /// Artist key when the queue is bound to an album.
  final String? activeAlbumArtistKey;

  /// Album key when the queue is bound to an album.
  final String? activeAlbumKey;

  /// Artist key when the queue is bound to an artist.
  final String? activeArtistKey;

  /// Error message when non-null.
  final String? errorMessage;

  /// Currently loaded lyrics for active track.
  final Lyrics? lyrics;

  /// Whether lyrics are actively being parsed/loaded.
  final bool isLoadingLyrics;

  /// Current playback speed multiplier.
  final double playbackSpeed;

  /// Playback sleep timer status and countdown.
  final SleepTimerState sleepTimer;

  /// Active audio output route.
  final AudioRouteInfo audioRoute;

  /// Copies state with overrides.
  PlayerViewState copyWith({
    Track? currentTrack,
    bool clearTrack = false,
    List<Track>? queue,
    bool? isPlaying,
    bool? isBuffering,
    Duration? position,
    Duration? bufferedPosition,
    Duration? duration,
    List<double>? amplitudes,
    bool? shuffleEnabled,
    RepeatMode? repeatMode,
    VisualizerStyle? visualizerStyle,
    NowPlayingDisplayMode? displayMode,
    String? activePlaylistId,
    String? activePlaylistName,
    bool clearActivePlaylist = false,
    String? activeAlbumArtistKey,
    String? activeAlbumKey,
    bool clearActiveAlbum = false,
    String? activeArtistKey,
    bool clearActiveArtist = false,
    String? errorMessage,
    bool clearError = false,
    Lyrics? lyrics,
    bool clearLyrics = false,
    bool? isLoadingLyrics,
    double? playbackSpeed,
    SleepTimerState? sleepTimer,
    AudioRouteInfo? audioRoute,
  }) {
    return PlayerViewState(
      currentTrack: clearTrack ? null : (currentTrack ?? this.currentTrack),
      queue: queue ?? this.queue,
      isPlaying: isPlaying ?? this.isPlaying,
      isBuffering: isBuffering ?? this.isBuffering,
      position: position ?? this.position,
      bufferedPosition: bufferedPosition ?? this.bufferedPosition,
      duration: duration ?? this.duration,
      amplitudes: amplitudes ?? this.amplitudes,
      shuffleEnabled: shuffleEnabled ?? this.shuffleEnabled,
      repeatMode: repeatMode ?? this.repeatMode,
      visualizerStyle: visualizerStyle ?? this.visualizerStyle,
      displayMode: displayMode ?? this.displayMode,
      activePlaylistId: clearActivePlaylist
          ? null
          : (activePlaylistId ?? this.activePlaylistId),
      activePlaylistName: clearActivePlaylist
          ? null
          : (activePlaylistName ?? this.activePlaylistName),
      activeAlbumArtistKey: clearActiveAlbum
          ? null
          : (activeAlbumArtistKey ?? this.activeAlbumArtistKey),
      activeAlbumKey: clearActiveAlbum
          ? null
          : (activeAlbumKey ?? this.activeAlbumKey),
      activeArtistKey: clearActiveArtist
          ? null
          : (activeArtistKey ?? this.activeArtistKey),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lyrics: clearLyrics ? null : (lyrics ?? this.lyrics),
      isLoadingLyrics: isLoadingLyrics ?? this.isLoadingLyrics,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      sleepTimer: sleepTimer ?? this.sleepTimer,
      audioRoute: audioRoute ?? this.audioRoute,
    );
  }

  @override
  List<Object?> get props => [
    currentTrack,
    queue,
    isPlaying,
    isBuffering,
    position,
    bufferedPosition,
    duration,
    amplitudes,
    shuffleEnabled,
    repeatMode,
    visualizerStyle,
    displayMode,
    activePlaylistId,
    activePlaylistName,
    activeAlbumArtistKey,
    activeAlbumKey,
    activeArtistKey,
    errorMessage,
    lyrics,
    isLoadingLyrics,
    playbackSpeed,
    sleepTimer,
    audioRoute,
  ];
}

abstract class PlayerState {}

final class PlayerInitial extends PlayerState {}

/// Implementation of PlayerBloc.
@lazySingleton
class PlayerBloc extends Bloc<PlayerEvent, PlayerViewState> {
  PlayerBloc(
    this._playerRepository,
    this._settingsRepository,
    this._libraryRepository,
    this._lyricsRepository,
    this._playlistRepository,
    this._playbackPowerMode, [
    this._audioRoutingService,
    PlaybackOriginStore? originStore,
  ]) : _originStore = originStore ?? PlaybackOriginStore.shared,
       super(const PlayerViewState()) {
    on<PlayerStarted>(_onStarted);
    on<_PlayerErrorReceived>(_onPlayerErrorReceived);
    on<_PlayerAmplitudesReceived>(_onAmplitudesReceived);
    on<PlayerPlayTracks>(_onPlayTracks);
    on<_PlayerSourceQueueSyncRequested>(_onSourceQueueSyncRequested);
    on<PlayerPlayNext>(_onPlayNext);
    on<PlayerAppendTracks>(_onAppendTracks);
    on<PlayerTracksUpdated>(_onTracksUpdated);
    on<PlayerRemoteSessionUpdated>(_onRemoteSessionUpdated);
    on<PlayerRemoteSessionCleared>(_onRemoteSessionCleared);
    on<PlayerQueueReordered>(_onQueueReordered);
    on<PlayerQueueItemRemoved>(_onQueueItemRemoved);
    on<PlayerQueueCleared>(_onQueueCleared);
    on<PlayerPlayPauseToggled>(_onToggle);
    on<PlayerSeeked>(_onSeek);
    on<PlayerNextRequested>(_onNext);
    on<PlayerPreviousRequested>(_onPrevious);
    on<PlayerShuffleToggled>(_onShuffle);
    on<PlayerRepeatCycled>(_onRepeat);
    on<PlayerVisualizerChanged>(_onVisualizer);
    on<PlayerDisplayModeChanged>(_onDisplayMode);
    on<PlayerVisualizerViewportChanged>(_onVisualizerViewportChanged);
    on<PlayerLyricsRequested>(_onLyricsRequested);
    on<PlayerLyricsFileSelected>(_onLyricsFileSelected);
    on<PlayerLyricsSaved>(_onLyricsSaved);
    on<PlayerPlaybackSpeedChanged>(_onPlaybackSpeedChanged);
    on<PlayerSleepTimerStarted>(_onSleepTimerStarted);
    on<PlayerSleepTimerEndOfTrackStarted>(_onSleepTimerEndOfTrackStarted);
    on<PlayerSleepTimerCancelled>(_onSleepTimerCancelled);
    on<PlayerSleepTimerExtended>(_onSleepTimerExtended);
    on<_PlayerSleepTimerUpdated>(_onSleepTimerUpdated);
    on<_PlayerAudioRouteUpdated>(_onAudioRouteUpdated);
    on<_PlayerOriginUpdated>(_onOriginUpdated);
    on<PlayerTrackFavoriteToggled>(_onTrackFavoriteToggled);
  }

  final PlayerRepository _playerRepository;
  final SettingsRepository _settingsRepository;
  final LibraryRepository _libraryRepository;
  final LyricsRepository _lyricsRepository;
  final PlaylistRepository _playlistRepository;
  final PlaybackPowerMode _playbackPowerMode;
  final AudioRoutingService? _audioRoutingService;

  StreamSubscription<String>? _errorSubscription;
  StreamSubscription<SleepTimerState>? _sleepTimerSubscription;
  StreamSubscription<AudioRouteInfo>? _audioRouteSubscription;
  StreamSubscription<List<Track>>? _sourceQueueSubscription;
  StreamSubscription<List<double>>? _amplitudeSubscription;
  StreamSubscription<bool>? _powerModeSubscription;
  StreamSubscription<PlaybackOrigin>? _originSubscription;
  List<String> _lastSyncedSourceIds = const [];
  final PlaybackOriginStore _originStore;
  final Set<String> _markedPlayedTrackIds = {};
  bool _started = false;
  bool _visualizerViewportVisible = false;
  bool _isRemoteSessionActive = false;
  void Function(PlayerEvent event)? _remoteActionHandler;

  /// Sets a remote action handler when mirrored to an external session.
  void setRemoteActionHandler(void Function(PlayerEvent event)? handler) {
    _remoteActionHandler = handler;
  }

  Future<void> _onQueueReordered(
    PlayerQueueReordered event,
    Emitter<PlayerViewState> emit,
  ) {
    if (_isRemoteSessionActive) {
      _remoteActionHandler?.call(event);
      return Future.value();
    }
    return _emitResult(
      emit,
      () => _playerRepository.reorderQueue(event.oldIndex, event.newIndex),
    );
  }

  Future<void> _onQueueItemRemoved(
    PlayerQueueItemRemoved event,
    Emitter<PlayerViewState> emit,
  ) {
    if (_isRemoteSessionActive) {
      _remoteActionHandler?.call(event);
      return Future.value();
    }
    return _emitResult(
      emit,
      () => _playerRepository.removeQueueItemAt(event.index),
    );
  }

  Future<void> _onQueueCleared(
    PlayerQueueCleared event,
    Emitter<PlayerViewState> emit,
  ) async {
    if (_isRemoteSessionActive) {
      return;
    }
    await _emitResult(
      emit,
      () => _playerRepository.setQueue(const []),
      onSuccess: (current) => current.copyWith(
        clearTrack: true,
        queue: const [],
        clearActivePlaylist: true,
        clearActiveAlbum: true,
        clearActiveArtist: true,
        clearError: true,
      ),
    );
    _rebindSourceWatch();
    unawaited(_originStore.save(const PlaybackOrigin(), notify: false));
  }

  Future<void> _emitResult(
    Emitter<PlayerViewState> emit,
    Future<Result<void>> Function() action, {
    PlayerViewState Function(PlayerViewState current)? onSuccess,
  }) async {
    final result = await action();
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (_) {
        final next = onSuccess?.call(state) ?? state.copyWith(clearError: true);
        emit(next);
      },
    );
  }

  void _onPlayerErrorReceived(
    _PlayerErrorReceived event,
    Emitter<PlayerViewState> emit,
  ) {
    emit(state.copyWith(errorMessage: event.error));
  }

  @override
  Future<void> close() {
    _errorSubscription?.cancel();
    _sleepTimerSubscription?.cancel();
    _audioRouteSubscription?.cancel();
    _sourceQueueSubscription?.cancel();
    _amplitudeSubscription?.cancel();
    _powerModeSubscription?.cancel();
    _originSubscription?.cancel();
    _playerRepository.setVisualizerActive(false);
    return super.close();
  }

  void _onAmplitudesReceived(
    _PlayerAmplitudesReceived event,
    Emitter<PlayerViewState> emit,
  ) {
    if (state.displayMode != NowPlayingDisplayMode.visualizer ||
        !_visualizerViewportVisible) {
      return;
    }
    emit(state.copyWith(amplitudes: event.amplitudes));
  }

  void _syncVisualizerPipeline({PlayerViewState? forState}) {
    final current = forState ?? state;
    final want =
        current.displayMode == NowPlayingDisplayMode.visualizer &&
        _visualizerViewportVisible &&
        _playbackPowerMode.isForeground;
    _playerRepository.setVisualizerActive(want);
    if (want) {
      _amplitudeSubscription ??= _playerRepository.amplitudeStream.listen((
        samples,
      ) {
        add(_PlayerAmplitudesReceived(samples));
      });
    } else {
      _amplitudeSubscription?.cancel();
      _amplitudeSubscription = null;
    }
  }

  void _onVisualizerViewportChanged(
    PlayerVisualizerViewportChanged event,
    Emitter<PlayerViewState> emit,
  ) {
    _visualizerViewportVisible = event.isVisible;
    _syncVisualizerPipeline();
  }

  void _rebindSourceWatch() {
    _sourceQueueSubscription?.cancel();
    _sourceQueueSubscription = null;
    _lastSyncedSourceIds = const [];

    final playlistId = state.activePlaylistId;
    final albumArtistKey = state.activeAlbumArtistKey;
    final albumKey = state.activeAlbumKey;
    final artistKey = state.activeArtistKey;

    final Stream<List<Track>>? sourceStream;
    if (playlistId != null) {
      sourceStream = _playlistRepository.watchPlaylistTracks(playlistId);
    } else if (albumArtistKey != null && albumKey != null) {
      sourceStream = _libraryRepository.watchTracksForAlbum(
        albumArtistKey,
        albumKey,
      );
    } else if (artistKey != null) {
      sourceStream = _libraryRepository.watchTracksForArtist(artistKey);
    } else {
      sourceStream = null;
    }

    if (sourceStream == null) {
      return;
    }

    var isFirstEmission = true;
    _sourceQueueSubscription = sourceStream.listen((tracks) {
      final ids = tracks.map((t) => t.id).toList(growable: false);
      if (isFirstEmission) {
        isFirstEmission = false;
        _lastSyncedSourceIds = ids;
        return;
      }
      if (_sameIdSequence(ids, _lastSyncedSourceIds)) {
        return;
      }
      add(_PlayerSourceQueueSyncRequested(tracks));
    });
  }

  static bool _sameIdSequence(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  Future<void> _onSourceQueueSyncRequested(
    _PlayerSourceQueueSyncRequested event,
    Emitter<PlayerViewState> emit,
  ) async {
    final ids = event.tracks.map((t) => t.id).toList(growable: false);
    if (_sameIdSequence(ids, _lastSyncedSourceIds)) {
      return;
    }
    await _emitResult(
      emit,
      () => _playerRepository.syncQueueFromSource(event.tracks),
      onSuccess: (current) {
        _lastSyncedSourceIds = ids;
        return current.copyWith(clearError: true);
      },
    );
  }

  Future<void> _onStarted(
    PlayerStarted event,
    Emitter<PlayerViewState> emit,
  ) async {
    final settings = await _settingsRepository.getSettings();
    settings.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (value) {
        emit(
          state.copyWith(
            shuffleEnabled: value.shuffleEnabled,
            repeatMode: value.repeatMode,
            visualizerStyle: value.visualizerStyle,
            clearError: true,
          ),
        );
      },
    );

    // Restore which playlist/album/artist the resumed queue came from so
    // Now Playing and browse pages preserve the origin after a restart,
    // regardless of whether the audio queue already finished restoring.
    final hasActiveOrigin =
        state.activePlaylistId != null ||
        state.activeAlbumKey != null ||
        state.activeArtistKey != null;
    final savedOrigin = await _originStore.load();
    if (savedOrigin != null && !hasActiveOrigin) {
      var resolvedPlaylistName = savedOrigin.playlistName;
      if (savedOrigin.playlistId != null &&
          (resolvedPlaylistName == null ||
              resolvedPlaylistName.trim().isEmpty)) {
        try {
          final playlists = await _playlistRepository
              .watchPlaylists()
              .first
              .timeout(const Duration(seconds: 2));
          for (final playlist in playlists) {
            if (playlist.id == savedOrigin.playlistId &&
                playlist.name.trim().isNotEmpty) {
              resolvedPlaylistName = playlist.name;
              break;
            }
          }
        } catch (_) {}
      }
      emit(
        state.copyWith(
          activePlaylistId: savedOrigin.playlistId,
          activePlaylistName: resolvedPlaylistName,
          activeAlbumArtistKey: savedOrigin.albumArtistKey,
          activeAlbumKey: savedOrigin.albumKey,
          activeArtistKey: savedOrigin.artistKey,
        ),
      );
      _rebindSourceWatch();
    }

    if (_started) {
      return;
    }
    _started = true;

    _originSubscription?.cancel();
    _originSubscription = _originStore.originStream.listen((origin) {
      add(_PlayerOriginUpdated(origin));
    });

    _errorSubscription?.cancel();
    _errorSubscription = _playerRepository.errorStream.listen((error) {
      if (error.isNotEmpty) {
        add(_PlayerErrorReceived(error));
      }
    });

    _sleepTimerSubscription?.cancel();
    _sleepTimerSubscription = _playerRepository.sleepTimerStream.listen((
      timerState,
    ) {
      add(_PlayerSleepTimerUpdated(timerState));
    });

    _audioRouteSubscription?.cancel();
    if (_audioRoutingService != null) {
      _audioRouteSubscription = _audioRoutingService.currentRouteStream.listen((
        routeInfo,
      ) {
        add(_PlayerAudioRouteUpdated(routeInfo));
      });
    }

    _powerModeSubscription?.cancel();
    _powerModeSubscription = _playbackPowerMode.foregroundStream.listen((_) {
      _syncVisualizerPipeline();
    });
    _syncVisualizerPipeline();

    final throttledPositionStream = _playerRepository.positionStream
        .throttleTime(
          const Duration(milliseconds: 250),
          leading: true,
          trailing: true,
        );

    // Drop position ticks while backgrounded so PlayerBloc does not emit ~4 Hz
    // UI updates. Re-push the latest position when returning to foreground.
    final gatedPositionStream = Rx.merge<Duration>([
      throttledPositionStream.where((_) => _playbackPowerMode.isForeground),
      _playbackPowerMode.foregroundStream
          .where((foreground) => foreground)
          .withLatestFrom(
            throttledPositionStream,
            (_, Duration position) => position,
          ),
    ]);

    final combined =
        Rx.combineLatest8<
          Track?,
          bool,
          Duration,
          Duration,
          List<Track>,
          PlayerSettingsEntity,
          Duration,
          bool,
          _CombinedData
        >(
          _playerRepository.currentTrackStream,
          _playerRepository.playingStream,
          gatedPositionStream.startWith(Duration.zero),
          _playerRepository.durationStream.startWith(Duration.zero),
          _playerRepository.queueStream,
          _settingsRepository.watchSettings(),
          _playerRepository.bufferedPositionStream.startWith(Duration.zero),
          _playerRepository.bufferingStream.startWith(false),
          (
            track,
            playing,
            position,
            duration,
            queue,
            settings,
            bufferedPosition,
            isBuffering,
          ) {
            return _CombinedData(
              track: track,
              playing: playing,
              position: position,
              duration: duration,
              queue: queue,
              settings: settings,
              bufferedPosition: bufferedPosition,
              isBuffering: isBuffering,
            );
          },
        );

    await emit.forEach(
      combined.map((_CombinedData data) {
        if (_isRemoteSessionActive) {
          return state.copyWith(
            shuffleEnabled: data.settings.shuffleEnabled,
            repeatMode: data.settings.repeatMode,
            visualizerStyle: data.settings.visualizerStyle,
          );
        }

        final displayMode = (data.track?.id != state.currentTrack?.id)
            ? NowPlayingDisplayResolver.resolve(
                data.track,
                currentMode: state.displayMode,
              )
            : state.displayMode;

        return state.copyWith(
          currentTrack: data.track,
          clearTrack: data.track == null,
          isPlaying: data.playing,
          isBuffering: data.isBuffering,
          position: data.position,
          bufferedPosition: data.bufferedPosition,
          duration: data.duration,
          queue: data.queue,
          displayMode: displayMode,
          shuffleEnabled: data.settings.shuffleEnabled,
          repeatMode: data.settings.repeatMode,
          visualizerStyle: data.settings.visualizerStyle,
        );
      }),
      onData: (value) {
        if (value.currentTrack?.id != state.currentTrack?.id) {
          add(const PlayerLyricsRequested());
        }
        final currentTrack = value.currentTrack;
        if (currentTrack != null &&
            currentTrack.isNew &&
            _markedPlayedTrackIds.add(currentTrack.id)) {
          _libraryRepository.markTrackPlayed(currentTrack.id);
        }
        if (value.displayMode != state.displayMode) {
          _syncVisualizerPipeline(forState: value);
        }
        return value;
      },
    );
  }

  Future<void> _onPlayTracks(
    PlayerPlayTracks event,
    Emitter<PlayerViewState> emit,
  ) async {
    if (_isRemoteSessionActive && event.updateQueueOrigin) {
      _isRemoteSessionActive = false;
      _remoteActionHandler = null;
    } else if (_isRemoteSessionActive) {
      _remoteActionHandler?.call(event);
      return;
    }

    final playableTracks = event.tracks.where((t) => !t.isCorrupted).toList();
    if (playableTracks.isEmpty) {
      return;
    }
    final targetTrack =
        (event.startIndex >= 0 && event.startIndex < event.tracks.length)
        ? event.tracks[event.startIndex]
        : null;
    int targetIndex = 0;
    if (targetTrack != null && !targetTrack.isCorrupted) {
      targetIndex = playableTracks.indexOf(targetTrack);
      if (targetIndex < 0) targetIndex = 0;
    }
    await _emitResult(
      emit,
      () => _playerRepository.setQueue(
        playableTracks,
        startIndex: targetIndex,
        preservePlayback: event.preservePlayback,
      ),
      onSuccess: (current) {
        if (!event.updateQueueOrigin) {
          return current.copyWith(clearError: true);
        }
        if (event.activePlaylistId != null) {
          return current.copyWith(
            activePlaylistId: event.activePlaylistId,
            activePlaylistName: event.activePlaylistName,
            clearActiveAlbum: true,
            clearActiveArtist: true,
            clearError: true,
          );
        }
        if (event.activeAlbumArtistKey != null &&
            event.activeAlbumKey != null) {
          return current.copyWith(
            activeAlbumArtistKey: event.activeAlbumArtistKey,
            activeAlbumKey: event.activeAlbumKey,
            clearActivePlaylist: true,
            clearActiveArtist: true,
            clearError: true,
          );
        }
        if (event.activeArtistKey != null) {
          return current.copyWith(
            activeArtistKey: event.activeArtistKey,
            clearActivePlaylist: true,
            clearActiveAlbum: true,
            clearError: true,
          );
        }
        return current.copyWith(
          clearActivePlaylist: true,
          clearActiveAlbum: true,
          clearActiveArtist: true,
          clearError: true,
        );
      },
    );
    if (event.updateQueueOrigin) {
      _rebindSourceWatch();
      unawaited(
        _originStore.save(
          PlaybackOrigin(
            playlistId: state.activePlaylistId,
            playlistName: state.activePlaylistName,
            albumArtistKey: state.activeAlbumArtistKey,
            albumKey: state.activeAlbumKey,
            artistKey: state.activeArtistKey,
          ),
          notify: false,
        ),
      );
    }
  }

  Future<void> _onPlayNext(
    PlayerPlayNext event,
    Emitter<PlayerViewState> emit,
  ) async {
    final playableTracks = event.tracks.where((t) => !t.isCorrupted).toList();
    if (playableTracks.isEmpty) {
      return;
    }
    await _emitResult(emit, () => _playerRepository.playNext(playableTracks));
  }

  Future<void> _onAppendTracks(
    PlayerAppendTracks event,
    Emitter<PlayerViewState> emit,
  ) async {
    final playableTracks = event.tracks.where((t) => !t.isCorrupted).toList();
    if (playableTracks.isEmpty) {
      return;
    }
    if (state.currentTrack == null) {
      await _emitResult(emit, () => _playerRepository.setQueue(playableTracks));
    } else {
      await _emitResult(
        emit,
        () => _playerRepository.appendToQueue(playableTracks),
      );
    }
  }

  Future<void> _onTracksUpdated(
    PlayerTracksUpdated event,
    Emitter<PlayerViewState> emit,
  ) async {
    if (event.tracks.isEmpty) return;
    await _emitResult(
      emit,
      () => _playerRepository.updateTracksMetadata(event.tracks),
      onSuccess: (currentState) {
        final current = currentState.currentTrack;
        if (current == null) return currentState;
        for (final t in event.tracks) {
          if (t.id == current.id) {
            return currentState.copyWith(currentTrack: t, clearError: true);
          }
        }
        return currentState.copyWith(clearError: true);
      },
    );
  }

  Future<void> _onToggle(
    PlayerPlayPauseToggled event,
    Emitter<PlayerViewState> emit,
  ) async {
    if (_isRemoteSessionActive) {
      _remoteActionHandler?.call(event);
      return;
    }
    await _emitResult(emit, _playerRepository.togglePlayPause);
  }

  Future<void> _onSeek(
    PlayerSeeked event,
    Emitter<PlayerViewState> emit,
  ) async {
    if (_isRemoteSessionActive) {
      _remoteActionHandler?.call(event);
      return;
    }
    await _emitResult(emit, () => _playerRepository.seek(event.position));
  }

  Future<void> _onNext(
    PlayerNextRequested event,
    Emitter<PlayerViewState> emit,
  ) async {
    if (_isRemoteSessionActive) {
      _remoteActionHandler?.call(event);
      return;
    }
    await _emitResult(emit, _playerRepository.skipToNext);
  }

  Future<void> _onPrevious(
    PlayerPreviousRequested event,
    Emitter<PlayerViewState> emit,
  ) async {
    if (_isRemoteSessionActive) {
      _remoteActionHandler?.call(event);
      return;
    }
    await _emitResult(emit, _playerRepository.skipToPrevious);
  }

  void _onRemoteSessionUpdated(
    PlayerRemoteSessionUpdated event,
    Emitter<PlayerViewState> emit,
  ) {
    _isRemoteSessionActive = true;
    final displayMode = (event.currentTrack?.id != state.currentTrack?.id)
        ? NowPlayingDisplayResolver.resolve(
            event.currentTrack,
            currentMode: state.displayMode,
          )
        : state.displayMode;

    emit(
      state.copyWith(
        currentTrack: event.currentTrack,
        clearTrack: event.currentTrack == null,
        queue: event.queue,
        isPlaying: event.isPlaying,
        position: event.position,
        duration: event.duration,
        displayMode: displayMode,
        clearError: true,
      ),
    );
  }

  void _onRemoteSessionCleared(
    PlayerRemoteSessionCleared event,
    Emitter<PlayerViewState> emit,
  ) {
    _isRemoteSessionActive = false;
    _remoteActionHandler = null;
    final localTrack = _playerRepository.currentTrack;
    emit(
      state.copyWith(
        currentTrack: localTrack,
        clearTrack: localTrack == null,
        queue: _playerRepository.queue,
        isPlaying: _playerRepository.isPlaying,
        clearError: true,
      ),
    );
  }

  Future<void> _onPlaybackSpeedChanged(
    PlayerPlaybackSpeedChanged event,
    Emitter<PlayerViewState> emit,
  ) async {
    emit(state.copyWith(playbackSpeed: event.speed));
    await _emitResult(emit, () => _playerRepository.setSpeed(event.speed));
  }

  void _onSleepTimerUpdated(
    _PlayerSleepTimerUpdated event,
    Emitter<PlayerViewState> emit,
  ) {
    emit(state.copyWith(sleepTimer: event.sleepTimer));
  }

  void _onAudioRouteUpdated(
    _PlayerAudioRouteUpdated event,
    Emitter<PlayerViewState> emit,
  ) {
    emit(state.copyWith(audioRoute: event.audioRoute));
  }

  void _onOriginUpdated(
    _PlayerOriginUpdated event,
    Emitter<PlayerViewState> emit,
  ) {
    final origin = event.origin;
    if (origin.playlistId != null) {
      emit(
        state.copyWith(
          activePlaylistId: origin.playlistId,
          activePlaylistName: origin.playlistName,
          clearActiveAlbum: true,
          clearActiveArtist: true,
        ),
      );
    } else if (origin.albumArtistKey != null && origin.albumKey != null) {
      emit(
        state.copyWith(
          activeAlbumArtistKey: origin.albumArtistKey,
          activeAlbumKey: origin.albumKey,
          clearActivePlaylist: true,
          clearActiveArtist: true,
        ),
      );
    } else if (origin.artistKey != null) {
      emit(
        state.copyWith(
          activeArtistKey: origin.artistKey,
          clearActivePlaylist: true,
          clearActiveAlbum: true,
        ),
      );
    } else {
      emit(
        state.copyWith(
          clearActivePlaylist: true,
          clearActiveAlbum: true,
          clearActiveArtist: true,
        ),
      );
    }
    _rebindSourceWatch();
  }

  Future<void> _onSleepTimerStarted(
    PlayerSleepTimerStarted event,
    Emitter<PlayerViewState> emit,
  ) async {
    await _emitResult(
      emit,
      () => _playerRepository.setSleepTimer(
        event.duration,
        fadeOut: event.fadeOut,
      ),
    );
  }

  Future<void> _onSleepTimerEndOfTrackStarted(
    PlayerSleepTimerEndOfTrackStarted event,
    Emitter<PlayerViewState> emit,
  ) async {
    await _emitResult(
      emit,
      () => _playerRepository.setSleepTimerEndOfTrack(fadeOut: event.fadeOut),
    );
  }

  Future<void> _onSleepTimerCancelled(
    PlayerSleepTimerCancelled event,
    Emitter<PlayerViewState> emit,
  ) async {
    await _emitResult(emit, () => _playerRepository.cancelSleepTimer());
  }

  Future<void> _onSleepTimerExtended(
    PlayerSleepTimerExtended event,
    Emitter<PlayerViewState> emit,
  ) async {
    await _emitResult(
      emit,
      () => _playerRepository.extendSleepTimer(event.extension),
    );
  }

  Future<void> _onTrackFavoriteToggled(
    PlayerTrackFavoriteToggled event,
    Emitter<PlayerViewState> emit,
  ) async {
    final targetId = event.trackId ?? state.currentTrack?.id;
    if (targetId == null) return;

    // Optimistic update
    Track? updatedCurrentTrack = state.currentTrack;
    if (state.currentTrack?.id == targetId) {
      updatedCurrentTrack = state.currentTrack!.copyWith(
        isFavorite: !state.currentTrack!.isFavorite,
      );
    }

    final updatedQueue = state.queue.map((t) {
      if (t.id == targetId) {
        return t.copyWith(isFavorite: !t.isFavorite);
      }
      return t;
    }).toList();

    emit(
      state.copyWith(currentTrack: updatedCurrentTrack, queue: updatedQueue),
    );

    final tracksToSync = <Track>[];
    if (updatedCurrentTrack != null && updatedCurrentTrack.id == targetId) {
      tracksToSync.add(updatedCurrentTrack);
    }
    for (final t in updatedQueue) {
      if (t.id == targetId && !tracksToSync.any((item) => item.id == t.id)) {
        tracksToSync.add(t);
      }
    }
    if (tracksToSync.isNotEmpty) {
      await _playerRepository.updateTracksMetadata(tracksToSync);
    }

    final result = await _libraryRepository.toggleTrackFavorite(targetId);
    result.fold(
      onFailure: (failure) {
        debugPrint(
          'toggleTrackFavorite failed for $targetId: ${failure.message}',
        );
        // Rollback optimistic update
        Track? rolledBackCurrent = state.currentTrack;
        if (state.currentTrack?.id == targetId) {
          rolledBackCurrent = state.currentTrack!.copyWith(
            isFavorite: !state.currentTrack!.isFavorite,
          );
        }
        final rolledBackQueue = state.queue.map((t) {
          if (t.id == targetId) {
            return t.copyWith(isFavorite: !t.isFavorite);
          }
          return t;
        }).toList();
        emit(
          state.copyWith(
            currentTrack: rolledBackCurrent,
            queue: rolledBackQueue,
          ),
        );
        final rolledBackTracks = <Track>[];
        if (rolledBackCurrent != null && rolledBackCurrent.id == targetId) {
          rolledBackTracks.add(rolledBackCurrent);
        }
        for (final t in rolledBackQueue) {
          if (t.id == targetId &&
              !rolledBackTracks.any((item) => item.id == t.id)) {
            rolledBackTracks.add(t);
          }
        }
        if (rolledBackTracks.isNotEmpty) {
          unawaited(_playerRepository.updateTracksMetadata(rolledBackTracks));
        }
      },
      onSuccess: (_) {},
    );
  }

  Future<void> _onShuffle(
    PlayerShuffleToggled event,
    Emitter<PlayerViewState> emit,
  ) async {
    final next = !state.shuffleEnabled;
    final result = await _playerRepository.setShuffle(next);
    // Shuffle is applied in the engine before settings persist.
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(shuffleEnabled: next, errorMessage: failure.message),
      ),
      onSuccess: (_) =>
          emit(state.copyWith(shuffleEnabled: next, clearError: true)),
    );
  }

  Future<void> _onRepeat(
    PlayerRepeatCycled event,
    Emitter<PlayerViewState> emit,
  ) async {
    final next = switch (state.repeatMode) {
      .off => RepeatMode.all,
      .all => RepeatMode.one,
      .one => RepeatMode.off,
    };
    final result = await _playerRepository.setRepeatMode(next);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(repeatMode: next, errorMessage: failure.message)),
      onSuccess: (_) =>
          emit(state.copyWith(repeatMode: next, clearError: true)),
    );
  }

  Future<void> _onVisualizer(
    PlayerVisualizerChanged event,
    Emitter<PlayerViewState> emit,
  ) async {
    final settings = await _settingsRepository.getSettings();
    await settings.fold(
      onFailure: (failure) async {
        emit(state.copyWith(errorMessage: failure.message));
      },
      onSuccess: (value) async {
        final result = await _settingsRepository.updateSettings(
          value.copyWith(visualizerStyle: event.style),
        );
        result.fold(
          onFailure: (failure) =>
              emit(state.copyWith(errorMessage: failure.message)),
          onSuccess: (_) => emit(
            state.copyWith(visualizerStyle: event.style, clearError: true),
          ),
        );
      },
    );
  }

  void _onDisplayMode(
    PlayerDisplayModeChanged event,
    Emitter<PlayerViewState> emit,
  ) {
    final next = state.copyWith(displayMode: event.displayMode);
    emit(next);
    _syncVisualizerPipeline(forState: next);
    if (event.displayMode == NowPlayingDisplayMode.lyrics &&
        state.lyrics == null &&
        !state.isLoadingLyrics &&
        state.currentTrack != null) {
      add(const PlayerLyricsRequested());
    }
  }

  Future<void> _onLyricsRequested(
    PlayerLyricsRequested event,
    Emitter<PlayerViewState> emit,
  ) async {
    final track = state.currentTrack;
    if (track == null) {
      emit(state.copyWith(clearLyrics: true, isLoadingLyrics: false));
      return;
    }

    emit(state.copyWith(isLoadingLyrics: true));
    final result = await _lyricsRepository.getLyricsForTrack(track);
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isLoadingLyrics: false, errorMessage: failure.message),
      ),
      onSuccess: (lyrics) => emit(
        state.copyWith(
          lyrics: lyrics,
          clearLyrics: lyrics == null,
          isLoadingLyrics: false,
        ),
      ),
    );
  }

  Future<void> _onLyricsFileSelected(
    PlayerLyricsFileSelected event,
    Emitter<PlayerViewState> emit,
  ) async {
    final track = state.currentTrack;
    if (track == null) return;

    emit(state.copyWith(isLoadingLyrics: true));
    final result = await _lyricsRepository.setLyricsFileForTrack(
      track,
      event.filePath,
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isLoadingLyrics: false, errorMessage: failure.message),
      ),
      onSuccess: (lyrics) {
        final next = state.copyWith(
          lyrics: lyrics,
          isLoadingLyrics: false,
          displayMode: .lyrics,
          clearError: true,
        );
        emit(next);
        _syncVisualizerPipeline(forState: next);
      },
    );
  }

  Future<void> _onLyricsSaved(
    PlayerLyricsSaved event,
    Emitter<PlayerViewState> emit,
  ) async {
    final track = state.currentTrack;
    if (track == null) return;

    emit(state.copyWith(isLoadingLyrics: true));
    final result = await _lyricsRepository.saveLyricsTagForTrack(
      track,
      event.lyricsText,
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isLoadingLyrics: false, errorMessage: failure.message),
      ),
      onSuccess: (lyrics) {
        final next = state.copyWith(
          lyrics: lyrics,
          isLoadingLyrics: false,
          displayMode: .lyrics,
          clearError: true,
        );
        emit(next);
        _syncVisualizerPipeline(forState: next);
      },
    );
  }
}

class _CombinedData {
  const _CombinedData({
    required this.track,
    required this.playing,
    required this.position,
    required this.duration,
    required this.queue,
    required this.settings,
    required this.bufferedPosition,
    required this.isBuffering,
  });

  final Track? track;
  final bool playing;
  final Duration position;
  final Duration duration;
  final List<Track> queue;
  final PlayerSettingsEntity settings;
  final Duration bufferedPosition;
  final bool isBuffering;
}
