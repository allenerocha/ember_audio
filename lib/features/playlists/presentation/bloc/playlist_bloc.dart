// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/playlists/data/mood_playlist_service.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

/// Playlist feature events.
sealed class PlaylistEvent extends Equatable {
  /// Creates a playlist event.
  const PlaylistEvent();

  @override
  List<Object?> get props => [];
}

/// Subscribes to playlist list updates.
final class PlaylistStarted extends PlaylistEvent {
  /// Creates the event.
  const PlaylistStarted();
}

/// Creates a playlist with [name], optional [description], and images.
final class PlaylistCreateRequested extends PlaylistEvent {
  /// Creates the event.
  const PlaylistCreateRequested(
    this.name, {
    this.description,
    this.coverFile,
    this.bgFile,
  });

  /// Playlist display name.
  final String name;

  /// Optional playlist description.
  final String? description;

  /// Optional cover image file.
  final File? coverFile;

  /// Optional background image file.
  final File? bgFile;

  @override
  List<Object?> get props => [name, description, coverFile, bgFile];
}

/// Updates playlist [id] with [name], optional [description], and images.
final class PlaylistUpdateRequested extends PlaylistEvent {
  /// Creates the event.
  const PlaylistUpdateRequested({
    required this.id,
    required this.name,
    this.description,
    this.coverFile,
    this.removeCover = false,
    this.bgFile,
    this.removeBg = false,
  });

  /// Playlist id.
  final String id;

  /// New name.
  final String name;

  /// Optional new description.
  final String? description;

  /// Optional new cover image file.
  final File? coverFile;

  /// Whether to remove existing cover image.
  final bool removeCover;

  /// Optional new container background image file.
  final File? bgFile;

  /// Whether to remove existing background image.
  final bool removeBg;

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    coverFile,
    removeCover,
    bgFile,
    removeBg,
  ];
}

/// Renames playlist [id] to [name].
final class PlaylistRenameRequested extends PlaylistEvent {
  /// Creates the event.
  const PlaylistRenameRequested({required this.id, required this.name});

  /// Playlist id.
  final String id;

  /// New name.
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// Deletes playlist [id].
final class PlaylistDeleteRequested extends PlaylistEvent {
  /// Creates the event.
  const PlaylistDeleteRequested(this.id);

  /// Playlist id.
  final String id;

  @override
  List<Object?> get props => [id];
}

/// Adds [trackId] to [playlistId].
final class PlaylistAddTrackRequested extends PlaylistEvent {
  /// Creates the event.
  const PlaylistAddTrackRequested({
    required this.playlistId,
    required this.trackId,
  });

  /// Target playlist.
  final String playlistId;

  /// Track to add.
  final String trackId;

  @override
  List<Object?> get props => [playlistId, trackId];
}

/// Generates or regenerates a mood-based playlist for [mood].
final class PlaylistMoodGenerateRequested extends PlaylistEvent {
  /// Creates the event.
  const PlaylistMoodGenerateRequested(this.mood);

  /// Mood identifier (e.g. Energetic).
  final String mood;

  @override
  List<Object?> get props => [mood];
}

/// Regenerates tracks for an existing mood playlist.
final class PlaylistRegenerateRequested extends PlaylistEvent {
  /// Creates the event.
  const PlaylistRegenerateRequested(this.playlistId);

  /// Playlist id.
  final String playlistId;

  @override
  List<Object?> get props => [playlistId];
}

/// Adds multiple tracks to [playlistId].
final class PlaylistAddTracksRequested extends PlaylistEvent {
  /// Creates the event.
  const PlaylistAddTracksRequested({
    required this.playlistId,
    required this.trackIds,
  });

  /// Target playlist.
  final String playlistId;

  /// Tracks to add.
  final List<String> trackIds;

  @override
  List<Object?> get props => [playlistId, trackIds];
}

/// Removes multiple tracks from [playlistId].
final class PlaylistRemoveTracksRequested extends PlaylistEvent {
  /// Creates the event.
  const PlaylistRemoveTracksRequested({
    required this.playlistId,
    required this.trackIds,
  });

  /// Target playlist.
  final String playlistId;

  /// Tracks to remove.
  final List<String> trackIds;

  @override
  List<Object?> get props => [playlistId, trackIds];
}

/// Reorders tracks in [playlistId] to [orderedTrackIds].
final class PlaylistReorderRequested extends PlaylistEvent {
  /// Creates the event.
  const PlaylistReorderRequested({
    required this.playlistId,
    required this.orderedTrackIds,
    this.sortBy,
  });

  /// Playlist id.
  final String playlistId;

  /// Track ids in desired order.
  final List<String> orderedTrackIds;

  /// Optional sort option selected for the playlist.
  final PlaylistSortOption? sortBy;

  @override
  List<Object?> get props => [playlistId, orderedTrackIds, sortBy];
}

/// Watches tracks for [playlistId].
final class PlaylistWatchTracks extends PlaylistEvent {
  /// Creates the event.
  const PlaylistWatchTracks(this.playlistId);

  /// Playlist to observe.
  final String playlistId;

  @override
  List<Object?> get props => [playlistId];
}

/// Playlist feature state.
class PlaylistState extends Equatable {
  /// Creates playlist state.
  const PlaylistState({
    this.playlists = const [],
    this.selectedPlaylistId,
    this.selectedTracks = const [],
    this.selectedTrackOverviews = const [],
    this.isLoading = true,
    this.isMutating = false,
    this.errorMessage,
  });

  /// All playlists.
  final List<Playlist> playlists;

  /// Currently observed playlist id.
  final String? selectedPlaylistId;

  /// Tracks in the selected playlist.
  final List<Track> selectedTracks;

  /// Lightweight track overviews in the selected playlist.
  final List<TrackOverview> selectedTrackOverviews;

  /// Initial load flag.
  final bool isLoading;

  /// Mutation in progress.
  final bool isMutating;

  /// Optional error message.
  final String? errorMessage;

  /// Copies with overrides.
  PlaylistState copyWith({
    List<Playlist>? playlists,
    String? selectedPlaylistId,
    bool clearSelectedPlaylist = false,
    List<Track>? selectedTracks,
    List<TrackOverview>? selectedTrackOverviews,
    bool? isLoading,
    bool? isMutating,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PlaylistState(
      playlists: playlists ?? this.playlists,
      selectedPlaylistId: clearSelectedPlaylist
          ? null
          : (selectedPlaylistId ?? this.selectedPlaylistId),
      selectedTracks: selectedTracks ?? this.selectedTracks,
      selectedTrackOverviews:
          selectedTrackOverviews ?? this.selectedTrackOverviews,
      isLoading: isLoading ?? this.isLoading,
      isMutating: isMutating ?? this.isMutating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    playlists,
    selectedPlaylistId,
    selectedTracks,
    selectedTrackOverviews,
    isLoading,
    isMutating,
    errorMessage,
  ];
}

/// Bloc for playlist list and detail management.
@injectable
class PlaylistBloc extends Bloc<PlaylistEvent, PlaylistState> {
  /// Creates the bloc.
  PlaylistBloc(this._repository, this._moodPlaylistService)
    : super(const PlaylistState()) {
    on<PlaylistStarted>(_onStarted);
    on<PlaylistCreateRequested>(_onCreate);
    on<PlaylistUpdateRequested>(_onUpdate);
    on<PlaylistRenameRequested>(_onRename);
    on<PlaylistDeleteRequested>(_onDelete);
    on<PlaylistAddTrackRequested>(_onAddTrack);
    on<PlaylistAddTracksRequested>(_onAddTracks);
    on<PlaylistRemoveTracksRequested>(_onRemoveTracks);
    on<PlaylistReorderRequested>(_onReorder);
    on<PlaylistWatchTracks>(_onWatchTracks, transformer: _restartable());
    on<PlaylistMoodGenerateRequested>(_onMoodGenerate);
    on<PlaylistRegenerateRequested>(_onRegenerate);
  }

  static EventTransformer<E> _restartable<E>() {
    return (events, mapper) => events.switchMap(mapper);
  }

  final PlaylistRepository _repository;
  final MoodPlaylistService _moodPlaylistService;

  Future<void> _onStarted(
    PlaylistStarted event,
    Emitter<PlaylistState> emit,
  ) async {
    await emit.forEach<List<Playlist>>(
      _repository.watchPlaylists(),
      onData: (playlists) => state.copyWith(
        playlists: playlists,
        isLoading: false,
        clearError: true,
      ),
      onError: (error, _) =>
          state.copyWith(isLoading: false, errorMessage: error.toString()),
    );
  }

  Future<void> _onCreate(
    PlaylistCreateRequested event,
    Emitter<PlaylistState> emit,
  ) async {
    emit(state.copyWith(isMutating: true, clearError: true));
    final result = await _repository.createPlaylist(
      event.name,
      description: event.description,
      coverFile: event.coverFile,
      bgFile: event.bgFile,
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isMutating: false, errorMessage: failure.message),
      ),
      onSuccess: (_) => emit(state.copyWith(isMutating: false)),
    );
  }

  Future<void> _onUpdate(
    PlaylistUpdateRequested event,
    Emitter<PlaylistState> emit,
  ) async {
    emit(state.copyWith(isMutating: true, clearError: true));
    final result = await _repository.updatePlaylist(
      event.id,
      name: event.name,
      description: event.description,
      coverFile: event.coverFile,
      removeCover: event.removeCover,
      bgFile: event.bgFile,
      removeBg: event.removeBg,
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isMutating: false, errorMessage: failure.message),
      ),
      onSuccess: (_) => emit(state.copyWith(isMutating: false)),
    );
  }

  Future<void> _onRename(
    PlaylistRenameRequested event,
    Emitter<PlaylistState> emit,
  ) async {
    emit(state.copyWith(isMutating: true, clearError: true));
    final result = await _repository.renamePlaylist(event.id, event.name);
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isMutating: false, errorMessage: failure.message),
      ),
      onSuccess: (_) => emit(state.copyWith(isMutating: false)),
    );
  }

  Future<void> _onDelete(
    PlaylistDeleteRequested event,
    Emitter<PlaylistState> emit,
  ) async {
    emit(state.copyWith(isMutating: true, clearError: true));
    final result = await _repository.deletePlaylist(event.id);
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isMutating: false, errorMessage: failure.message),
      ),
      onSuccess: (_) => emit(
        state.copyWith(
          isMutating: false,
          clearSelectedPlaylist: state.selectedPlaylistId == event.id,
          selectedTracks: state.selectedPlaylistId == event.id
              ? const []
              : null,
        ),
      ),
    );
  }

  Future<void> _onAddTrack(
    PlaylistAddTrackRequested event,
    Emitter<PlaylistState> emit,
  ) async {
    emit(state.copyWith(isMutating: true, clearError: true));
    final result = await _repository.addTrack(event.playlistId, event.trackId);
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isMutating: false, errorMessage: failure.message),
      ),
      onSuccess: (_) => emit(state.copyWith(isMutating: false)),
    );
  }

  Future<void> _onAddTracks(
    PlaylistAddTracksRequested event,
    Emitter<PlaylistState> emit,
  ) async {
    emit(state.copyWith(isMutating: true, clearError: true));
    final result = await _repository.addTracks(
      event.playlistId,
      event.trackIds,
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isMutating: false, errorMessage: failure.message),
      ),
      onSuccess: (_) => emit(state.copyWith(isMutating: false)),
    );
  }

  Future<void> _onRemoveTracks(
    PlaylistRemoveTracksRequested event,
    Emitter<PlaylistState> emit,
  ) async {
    emit(state.copyWith(isMutating: true, clearError: true));
    final result = await _repository.removeTracksFromPlaylist(
      event.playlistId,
      event.trackIds,
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isMutating: false, errorMessage: failure.message),
      ),
      onSuccess: (_) => emit(state.copyWith(isMutating: false)),
    );
  }

  Future<void> _onReorder(
    PlaylistReorderRequested event,
    Emitter<PlaylistState> emit,
  ) async {
    emit(state.copyWith(isMutating: true, clearError: true));
    final result = await _repository.reorderTracks(
      event.playlistId,
      event.orderedTrackIds,
      sortBy: event.sortBy,
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isMutating: false, errorMessage: failure.message),
      ),
      onSuccess: (_) => emit(state.copyWith(isMutating: false)),
    );
  }

  Future<void> _onWatchTracks(
    PlaylistWatchTracks event,
    Emitter<PlaylistState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedPlaylistId: event.playlistId,
        selectedTracks: const [],
        selectedTrackOverviews: const [],
        clearError: true,
      ),
    );
    await emit.forEach<List<TrackOverview>>(
      _repository.watchPlaylistTrackOverviews(event.playlistId),
      onData: (overviews) {
        if (state.selectedPlaylistId != event.playlistId) {
          return state;
        }
        return state.copyWith(
          selectedTrackOverviews: overviews,
          selectedPlaylistId: event.playlistId,
        );
      },
      onError: (error, _) => state.copyWith(errorMessage: error.toString()),
    );
  }

  Future<void> _onMoodGenerate(
    PlaylistMoodGenerateRequested event,
    Emitter<PlaylistState> emit,
  ) async {
    emit(state.copyWith(isMutating: true, clearError: true));
    final result = await _moodPlaylistService.createOrRegenerateForMood(
      event.mood,
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isMutating: false, errorMessage: failure.message),
      ),
      onSuccess: (_) => emit(state.copyWith(isMutating: false)),
    );
  }

  Future<void> _onRegenerate(
    PlaylistRegenerateRequested event,
    Emitter<PlaylistState> emit,
  ) async {
    emit(state.copyWith(isMutating: true, clearError: true));
    final result = await _moodPlaylistService.regenerate(event.playlistId);
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isMutating: false, errorMessage: failure.message),
      ),
      onSuccess: (_) => emit(state.copyWith(isMutating: false)),
    );
  }
}
