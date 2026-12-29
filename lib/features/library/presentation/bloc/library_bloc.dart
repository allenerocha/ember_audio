// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

/// Library screen events.
sealed class LibraryEvent extends Equatable {
  const LibraryEvent();

  @override
  List<Object?> get props => [];
}

/// Subscribes to library updates.
final class LibraryStarted extends LibraryEvent {
  /// Creates the event.
  const LibraryStarted();
}

/// Imports files from [paths].
final class LibraryImportRequested extends LibraryEvent {
  /// Creates the event.
  const LibraryImportRequested(this.paths);

  /// Absolute file paths.
  final List<String> paths;

  @override
  List<Object?> get props => [paths];
}

/// Scans a directory for media.
final class LibraryScanRequested extends LibraryEvent {
  /// Creates the event.
  const LibraryScanRequested(this.directoryPath);

  /// Directory to scan.
  final String directoryPath;

  @override
  List<Object?> get props => [directoryPath];
}

/// Trashes tracks.
final class LibraryTracksTrashed extends LibraryEvent {
  const LibraryTracksTrashed(this.ids);
  final List<String> ids;
  @override
  List<Object?> get props => [ids];
}

/// Deletes tracks immediately.
final class LibraryTracksDeleted extends LibraryEvent {
  const LibraryTracksDeleted(this.ids, {this.completer});
  final List<String> ids;
  final Completer<Result<void>>? completer;
  @override
  List<Object?> get props => [ids];
}

/// Offloads downloaded remote tracks back to remote streaming.
final class LibraryTracksOffloaded extends LibraryEvent {
  const LibraryTracksOffloaded(this.ids);
  final List<String> ids;
  @override
  List<Object?> get props => [ids];
}

/// Restores trashed tracks.
final class LibraryTracksRestored extends LibraryEvent {
  const LibraryTracksRestored(this.ids);
  final List<String> ids;
  @override
  List<Object?> get props => [ids];
}

/// Toggles favorite status of a track.
final class LibraryTrackFavoriteToggled extends LibraryEvent {
  const LibraryTrackFavoriteToggled(this.trackId);
  final String trackId;
  @override
  List<Object?> get props => [trackId];
}

/// Toggles favorite status of an album.
final class LibraryAlbumFavoriteToggled extends LibraryEvent {
  /// Creates the event.
  const LibraryAlbumFavoriteToggled(this.albumId);

  /// Canonical album identifier.
  final String albumId;

  @override
  List<Object?> get props => [albumId];
}

/// Event triggered when library import progress advances.
final class LibraryImportProgressUpdated extends LibraryEvent {
  /// Creates the progress event.
  const LibraryImportProgressUpdated(this.current, this.total);

  /// Current imported count.
  final int current;

  /// Total count to import.
  final int total;

  @override
  List<Object?> get props => [current, total];
}

/// Toggles whether the library hides tracks that are not downloaded locally.
final class LibraryDownloadedOnlyChanged extends LibraryEvent {
  /// Creates the filter event.
  const LibraryDownloadedOnlyChanged(this.downloadedOnly);

  /// Whether to include only locally available / downloaded tracks.
  final bool downloadedOnly;

  @override
  List<Object?> get props => [downloadedOnly];
}

final class _LibraryOverviewsUpdated extends LibraryEvent {
  const _LibraryOverviewsUpdated(
    this.artists,
    this.albums, {
    required this.generation,
  });

  final List<ArtistOverview> artists;
  final List<AlbumOverview> albums;
  final int generation;

  @override
  List<Object?> get props => [artists, albums, generation];
}

final class _LibraryOverviewsFailed extends LibraryEvent {
  const _LibraryOverviewsFailed(this.errorMessage, {required this.generation});

  final String errorMessage;
  final int generation;

  @override
  List<Object?> get props => [errorMessage, generation];
}

/// Library screen state.
class LibraryState extends Equatable {
  /// Creates library state.
  const LibraryState({
    this.tracks = const [],
    this.artistOverviews = const [],
    this.albumOverviews = const [],
    this.downloadedOnly = false,
    this.isFilterLoading = false,
    this.isLoading = true,
    this.isImporting = false,
    this.importCurrent = 0,
    this.importTotal = 0,
    this.errorMessage,
  });

  /// Tracks in the library.
  final List<Track> tracks;

  /// Lightweight artist overviews.
  final List<ArtistOverview> artistOverviews;

  /// Lightweight album overviews.
  final List<AlbumOverview> albumOverviews;

  /// Whether tracks that are not downloaded are hidden.
  final bool downloadedOnly;

  /// Whether a filter change is currently waiting for refreshed query results.
  final bool isFilterLoading;

  /// Initial load flag.
  final bool isLoading;

  /// Import/scan in progress.
  final bool isImporting;

  /// Number of files processed so far during import.
  final int importCurrent;

  /// Total number of files to process during import.
  final int importTotal;

  /// Optional error.
  final String? errorMessage;

  /// Copies with overrides.
  LibraryState copyWith({
    List<Track>? tracks,
    List<ArtistOverview>? artistOverviews,
    List<AlbumOverview>? albumOverviews,
    bool? downloadedOnly,
    bool? isFilterLoading,
    bool? isLoading,
    bool? isImporting,
    int? importCurrent,
    int? importTotal,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LibraryState(
      tracks: tracks ?? this.tracks,
      artistOverviews: artistOverviews ?? this.artistOverviews,
      albumOverviews: albumOverviews ?? this.albumOverviews,
      downloadedOnly: downloadedOnly ?? this.downloadedOnly,
      isFilterLoading: isFilterLoading ?? this.isFilterLoading,
      isLoading: isLoading ?? this.isLoading,
      isImporting: isImporting ?? this.isImporting,
      importCurrent: importCurrent ?? this.importCurrent,
      importTotal: importTotal ?? this.importTotal,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    tracks,
    artistOverviews,
    albumOverviews,
    downloadedOnly,
    isFilterLoading,
    isLoading,
    isImporting,
    importCurrent,
    importTotal,
    errorMessage,
  ];
}

/// Bloc for the music library feature.
@injectable
class LibraryBloc extends Bloc<LibraryEvent, LibraryState> {
  /// Creates the bloc.
  LibraryBloc(this._repository) : super(const LibraryState()) {
    on<LibraryStarted>(_onStarted);
    on<LibraryImportRequested>(_onImport);
    on<LibraryScanRequested>(_onScan);
    on<LibraryImportProgressUpdated>(
      (event, emit) => emit(
        state.copyWith(importCurrent: event.current, importTotal: event.total),
      ),
    );
    on<LibraryDownloadedOnlyChanged>((event, emit) {
      if (state.downloadedOnly == event.downloadedOnly) return;
      emit(
        state.copyWith(
          downloadedOnly: event.downloadedOnly,
          isFilterLoading: _started,
        ),
      );
      if (_started) {
        _subscribeOverviews(downloadedOnly: event.downloadedOnly);
      }
    });
    on<_LibraryOverviewsUpdated>((event, emit) {
      if (event.generation != _subscriptionGeneration) return;
      emit(
        state.copyWith(
          artistOverviews: event.artists,
          albumOverviews: event.albums,
          isLoading: false,
          isFilterLoading: false,
          clearError: true,
        ),
      );
    });
    on<_LibraryOverviewsFailed>((event, emit) {
      if (event.generation != _subscriptionGeneration) return;
      emit(
        state.copyWith(
          isLoading: false,
          isFilterLoading: false,
          errorMessage: event.errorMessage,
        ),
      );
    });
    on<LibraryTracksTrashed>(
      (event, emit) async => _repository.trashTracks(event.ids),
    );
    on<LibraryTracksDeleted>((event, emit) async {
      final result = await _repository.deleteTracks(event.ids);
      event.completer?.complete(result);
    });
    on<LibraryTracksOffloaded>(
      (event, emit) async => _repository.offloadTracks(event.ids),
    );
    on<LibraryTracksRestored>(
      (event, emit) async => _repository.restoreTracks(event.ids),
    );
    on<LibraryTrackFavoriteToggled>((event, emit) async {
      if (state.tracks.any((t) => t.id == event.trackId)) {
        final updated = state.tracks.map((t) {
          if (t.id == event.trackId) {
            return t.copyWith(isFavorite: !t.isFavorite);
          }
          return t;
        }).toList();
        emit(state.copyWith(tracks: updated));
      }
      await _repository.toggleTrackFavorite(event.trackId);
    });
    on<LibraryAlbumFavoriteToggled>((event, emit) async {
      if (state.albumOverviews.any((a) => a.id == event.albumId)) {
        final updated = state.albumOverviews.map((a) {
          if (a.id == event.albumId) {
            return a.copyWith(isFavorite: !a.isFavorite);
          }
          return a;
        }).toList();
        emit(state.copyWith(albumOverviews: updated));
      }
      await _repository.toggleAlbumFavorite(event.albumId);
    });
  }

  final LibraryRepository _repository;
  StreamSubscription<
    ({List<ArtistOverview> artists, List<AlbumOverview> albums})
  >?
  _overviewSubscription;
  int _subscriptionGeneration = 0;
  bool _started = false;

  void _subscribeOverviews({required bool downloadedOnly}) {
    final generation = ++_subscriptionGeneration;
    _overviewSubscription?.cancel();
    _overviewSubscription =
        Rx.combineLatest2(
          _repository.watchArtistOverviews(downloadedOnly: downloadedOnly),
          _repository.watchAlbumOverviews(downloadedOnly: downloadedOnly),
          (artists, albums) => (artists: artists, albums: albums),
        ).listen(
          (data) {
            if (!isClosed && generation == _subscriptionGeneration) {
              add(
                _LibraryOverviewsUpdated(
                  data.artists,
                  data.albums,
                  generation: generation,
                ),
              );
            }
          },
          onError: (Object error) {
            if (!isClosed && generation == _subscriptionGeneration) {
              add(
                _LibraryOverviewsFailed(
                  error.toString(),
                  generation: generation,
                ),
              );
            }
          },
        );
  }

  @override
  Future<void> close() async {
    await _overviewSubscription?.cancel();
    return super.close();
  }

  void _onStarted(LibraryStarted event, Emitter<LibraryState> emit) {
    _started = true;
    _subscribeOverviews(downloadedOnly: state.downloadedOnly);
  }

  Future<void> _onImport(
    LibraryImportRequested event,
    Emitter<LibraryState> emit,
  ) async {
    emit(
      state.copyWith(
        isImporting: true,
        importCurrent: 0,
        importTotal: event.paths.length,
        clearError: true,
      ),
    );
    final result = await _repository.importPaths(
      event.paths,
      onProgress: (current, total) {
        add(LibraryImportProgressUpdated(current, total));
      },
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isImporting: false, errorMessage: failure.message),
      ),
      onSuccess: (_) => emit(state.copyWith(isImporting: false)),
    );
  }

  Future<void> _onScan(
    LibraryScanRequested event,
    Emitter<LibraryState> emit,
  ) async {
    emit(
      state.copyWith(
        isImporting: true,
        importCurrent: 0,
        importTotal: 0,
        clearError: true,
      ),
    );
    final result = await _repository.scanDirectory(
      event.directoryPath,
      onProgress: (current, total) {
        add(LibraryImportProgressUpdated(current, total));
      },
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isImporting: false, errorMessage: failure.message),
      ),
      onSuccess: (_) => emit(state.copyWith(isImporting: false)),
    );
  }
}
