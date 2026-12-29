// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/download_storage_guard.dart';
import 'package:ember_audio/features/remote/domain/repositories/remote_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;

/// Remote server feature events.
sealed class RemoteEvent extends Equatable {
  /// Creates a remote event.
  const RemoteEvent();

  @override
  List<Object?> get props => [];
}

/// Subscribes to configured servers.
final class RemoteStarted extends RemoteEvent {
  /// Creates the event.
  const RemoteStarted();
}

/// Creates or updates a server configuration.
final class RemoteSaveServerRequested extends RemoteEvent {
  /// Creates the event.
  const RemoteSaveServerRequested({
    this.id,
    required this.name,
    required this.host,
    required this.port,
    required this.username,
    required this.password,
    required this.remoteRoot,
    this.serverType = .sftp,
  });

  /// Existing id when updating.
  final String? id;

  /// Display name.
  final String name;

  /// Hostname.
  final String host;

  /// Port.
  final int port;

  /// Username.
  final String username;

  /// Password (stored securely).
  final String password;

  /// Remote root path.
  final String remoteRoot;

  /// Server type.
  final ServerType serverType;

  @override
  List<Object?> get props => [
    id,
    name,
    host,
    port,
    username,
    password,
    remoteRoot,
    serverType,
  ];
}

/// Deletes server [id].
final class RemoteDeleteServerRequested extends RemoteEvent {
  /// Creates the event.
  const RemoteDeleteServerRequested(this.id);

  /// Server id.
  final String id;

  @override
  List<Object?> get props => [id];
}

/// Tests connectivity for [serverId].
final class RemoteTestConnectionRequested extends RemoteEvent {
  /// Creates the event.
  const RemoteTestConnectionRequested(this.serverId);

  /// Server id.
  final String serverId;

  @override
  List<Object?> get props => [serverId];
}

/// Lists remote entries at [remotePath] for [serverId].
final class RemoteBrowseRequested extends RemoteEvent {
  /// Creates the event.
  const RemoteBrowseRequested({
    required this.serverId,
    required this.remotePath,
    this.displayName,
  });

  /// Server id.
  final String serverId;

  /// Remote directory path.
  final String remotePath;

  /// Human-readable name for [remotePath] (e.g. artist/album for Subsonic).
  final String? displayName;

  @override
  List<Object?> get props => [serverId, remotePath, displayName];
}

/// Navigates back to the parent remote path for [serverId].
final class RemoteNavigateBackRequested extends RemoteEvent {
  /// Creates the event.
  const RemoteNavigateBackRequested({required this.serverId});

  /// Server id.
  final String serverId;

  @override
  List<Object?> get props => [serverId];
}

/// Adds a remote entry to the local library without downloading.
final class RemoteAddToLibraryRequested extends RemoteEvent {
  /// Creates the event.
  const RemoteAddToLibraryRequested({
    required this.serverId,
    required this.entry,
  });

  /// Server id.
  final String serverId;

  /// Remote entry.
  final RemoteEntry entry;

  @override
  List<Object?> get props => [serverId, entry];
}

/// Indexes and imports all remote tracks on [serverId] to local library.
final class RemoteImportServerTracksRequested extends RemoteEvent {
  /// Creates the event.
  const RemoteImportServerTracksRequested({
    required this.serverId,
    this.maxConcurrent,
  });

  /// Server id.
  final String serverId;

  /// Optional maximum concurrent import jobs.
  final int? maxConcurrent;

  @override
  List<Object?> get props => [serverId, maxConcurrent];
}

/// Updates progress for a remote import job.
final class RemoteImportProgressUpdated extends RemoteEvent {
  /// Creates the event.
  const RemoteImportProgressUpdated({required this.job});

  /// Import job entity.
  final RemoteImportJob job;

  @override
  List<Object?> get props => [job];
}

/// Clears completed import job records.
final class RemoteClearCompletedImportsRequested extends RemoteEvent {
  /// Creates the event.
  const RemoteClearCompletedImportsRequested();

  @override
  List<Object?> get props => [];
}

/// Cancels an active remote import job.
final class RemoteCancelImportRequested extends RemoteEvent {
  /// Creates the event.
  const RemoteCancelImportRequested(this.jobId);

  /// Job id.
  final String jobId;

  @override
  List<Object?> get props => [jobId];
}

/// Resumes an interrupted or cancelled import job.
final class RemoteResumeImportRequested extends RemoteEvent {
  /// Creates the event.
  const RemoteResumeImportRequested({required this.jobId});

  /// Import job id.
  final String jobId;

  @override
  List<Object?> get props => [jobId];
}

/// Enqueues a download of [remotePath] from [serverId].
final class RemoteEnqueueDownloadRequested extends RemoteEvent {
  /// Creates the event.
  const RemoteEnqueueDownloadRequested({
    required this.serverId,
    required this.remotePath,
    this.displayName,
  });

  /// Server id.
  final String serverId;

  /// Remote file path.
  final String remotePath;

  /// Human-readable name when [remotePath] is an opaque id.
  final String? displayName;

  @override
  List<Object?> get props => [serverId, remotePath, displayName];
}

/// Cancels download [jobId].
final class RemoteCancelDownloadRequested extends RemoteEvent {
  /// Creates the event.
  const RemoteCancelDownloadRequested(this.jobId);

  /// Job id.
  final String jobId;

  @override
  List<Object?> get props => [jobId];
}

/// Retries failed download [jobId].
final class RemoteRetryDownloadRequested extends RemoteEvent {
  /// Creates the event.
  const RemoteRetryDownloadRequested(this.jobId);

  /// Job id.
  final String jobId;

  @override
  List<Object?> get props => [jobId];
}

/// Subscribes to download job updates.
final class RemoteWatchJobs extends RemoteEvent {
  /// Creates the event.
  const RemoteWatchJobs();
}

/// Clears completed download jobs from database.
final class RemoteClearCompletedDownloadsRequested extends RemoteEvent {
  /// Creates the event.
  const RemoteClearCompletedDownloadsRequested();
}

/// Remote feature state.
class RemoteState extends Equatable {
  /// Creates Remote state.
  const RemoteState({
    this.servers = const [],
    this.jobs = const [],
    this.importJobs = const [],
    this.browseEntries = const [],
    this.currentPath = '/',
    this.currentPathLabel = '/',
    this.pathHistory = const [],
    this.pathLabelHistory = const [],
    this.activeServerId,
    this.isLoading = true,
    this.isBrowsing = false,
    this.isBusy = false,
    this.message,
    this.errorMessage,
  });

  /// Configured servers.
  final List<RemoteServer> servers;

  /// Download jobs.
  final List<DownloadJob> jobs;

  /// Track import jobs.
  final List<RemoteImportJob> importJobs;

  /// Current browse listing.
  final List<RemoteEntry> browseEntries;

  /// Current remote path.
  final String currentPath;

  /// Display label for [currentPath] (name for id-based servers).
  final String currentPathLabel;

  /// History of remote paths visited in current server browsing session.
  final List<String> pathHistory;

  /// Display labels parallel to [pathHistory].
  final List<String> pathLabelHistory;

  /// Server used for browsing.
  final String? activeServerId;

  /// Initial server load flag.
  final bool isLoading;

  /// Browse in progress.
  final bool isBrowsing;

  /// Mutation / test in progress.
  final bool isBusy;

  /// Informational status message.
  final String? message;

  /// Error message.
  final String? errorMessage;

  /// Copies with overrides.
  RemoteState copyWith({
    List<RemoteServer>? servers,
    List<DownloadJob>? jobs,
    List<RemoteImportJob>? importJobs,
    List<RemoteEntry>? browseEntries,
    String? currentPath,
    String? currentPathLabel,
    List<String>? pathHistory,
    List<String>? pathLabelHistory,
    String? activeServerId,
    bool? isLoading,
    bool? isBrowsing,
    bool? isBusy,
    String? message,
    bool clearMessage = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RemoteState(
      servers: servers ?? this.servers,
      jobs: jobs ?? this.jobs,
      importJobs: importJobs ?? this.importJobs,
      browseEntries: browseEntries ?? this.browseEntries,
      currentPath: currentPath ?? this.currentPath,
      currentPathLabel: currentPathLabel ?? this.currentPathLabel,
      pathHistory: pathHistory ?? this.pathHistory,
      pathLabelHistory: pathLabelHistory ?? this.pathLabelHistory,
      activeServerId: activeServerId ?? this.activeServerId,
      isLoading: isLoading ?? this.isLoading,
      isBrowsing: isBrowsing ?? this.isBrowsing,
      isBusy: isBusy ?? this.isBusy,
      message: clearMessage ? null : (message ?? this.message),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    servers,
    jobs,
    importJobs,
    browseEntries,
    currentPath,
    currentPathLabel,
    pathHistory,
    pathLabelHistory,
    activeServerId,
    isLoading,
    isBrowsing,
    isBusy,
    message,
    errorMessage,
  ];
}

/// Bloc for Remote servers, browsing, and downloads.
@injectable
class RemoteBloc extends Bloc<RemoteEvent, RemoteState> {
  /// Creates the bloc.
  RemoteBloc(this._repository) : super(const RemoteState()) {
    on<RemoteStarted>(_onStarted);
    on<RemoteSaveServerRequested>(_onSaveServer);
    on<RemoteDeleteServerRequested>(_onDeleteServer);
    on<RemoteTestConnectionRequested>(_onTestConnection);
    on<RemoteBrowseRequested>(_onBrowse);
    on<RemoteNavigateBackRequested>(_onNavigateBack);
    on<RemoteEnqueueDownloadRequested>(_onEnqueue);
    on<RemoteAddToLibraryRequested>(_onAddToLibrary);
    on<RemoteImportServerTracksRequested>(_onImportServerTracks);
    on<RemoteImportProgressUpdated>(_onImportProgressUpdated);
    on<RemoteClearCompletedImportsRequested>(_onClearCompletedImports);
    on<RemoteCancelImportRequested>(_onCancelImport);
    on<RemoteResumeImportRequested>(_onResumeImport);
    on<RemoteCancelDownloadRequested>(_onCancel);

    on<RemoteRetryDownloadRequested>(_onRetry);
    on<RemoteWatchJobs>(_onWatchJobs);
    on<RemoteClearCompletedDownloadsRequested>(_onClearCompletedDownloads);
  }

  final RemoteRepository _repository;

  Future<void> _onStarted(
    RemoteStarted event,
    Emitter<RemoteState> emit,
  ) async {
    await emit.forEach<List<RemoteServer>>(
      _repository.watchServers(),
      onData: (servers) =>
          state.copyWith(servers: servers, isLoading: false, clearError: true),
      onError: (error, _) =>
          state.copyWith(isLoading: false, errorMessage: error.toString()),
    );
  }

  Future<void> _onSaveServer(
    RemoteSaveServerRequested event,
    Emitter<RemoteState> emit,
  ) async {
    emit(state.copyWith(isBusy: true, clearError: true, clearMessage: true));
    final result = await _repository.saveServer(
      id: event.id,
      name: event.name,
      host: event.host,
      port: event.port,
      username: event.username,
      password: event.password,
      remoteRoot: event.remoteRoot,
      serverType: event.serverType,
    );
    _emitBusy(emit, result);
  }

  Future<void> _onDeleteServer(
    RemoteDeleteServerRequested event,
    Emitter<RemoteState> emit,
  ) async {
    emit(state.copyWith(isBusy: true, clearError: true));
    _emitBusy(emit, await _repository.deleteServer(event.id));
  }

  Future<void> _onTestConnection(
    RemoteTestConnectionRequested event,
    Emitter<RemoteState> emit,
  ) async {
    emit(state.copyWith(isBusy: true, clearError: true, clearMessage: true));
    final result = await _repository.testConnection(event.serverId);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(isBusy: false, errorMessage: failure.message)),
      onSuccess: (_) => emit(state.copyWith(isBusy: false, message: 'ok')),
    );
  }

  Future<void> _onBrowse(
    RemoteBrowseRequested event,
    Emitter<RemoteState> emit,
  ) async {
    final isNewServer = state.activeServerId != event.serverId;
    final history = isNewServer
        ? <String>[]
        : List<String>.from(state.pathHistory);
    final labelHistory = isNewServer
        ? <String>[]
        : List<String>.from(state.pathLabelHistory);

    if (state.currentPath != event.remotePath && !isNewServer) {
      history.add(state.currentPath);
      labelHistory.add(state.currentPathLabel);
    }

    emit(
      state.copyWith(
        isBrowsing: true,
        activeServerId: event.serverId,
        currentPath: event.remotePath,
        currentPathLabel:
            event.displayName ?? _fallbackPathLabel(event.remotePath),
        pathHistory: history,
        pathLabelHistory: labelHistory,
        clearError: true,
      ),
    );
    final result = await _repository.listDirectory(
      event.serverId,
      event.remotePath,
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isBrowsing: false, errorMessage: failure.message),
      ),
      onSuccess: (entries) =>
          emit(state.copyWith(isBrowsing: false, browseEntries: entries)),
    );
  }

  Future<void> _onNavigateBack(
    RemoteNavigateBackRequested event,
    Emitter<RemoteState> emit,
  ) async {
    String? targetPath;
    String? targetLabel;
    final history = List<String>.from(state.pathHistory);
    final labelHistory = List<String>.from(state.pathLabelHistory);
    if (history.isNotEmpty) {
      targetPath = history.removeLast();
      targetLabel = labelHistory.isNotEmpty
          ? labelHistory.removeLast()
          : _fallbackPathLabel(targetPath);
    } else {
      final parent = p.dirname(state.currentPath);
      if (parent != state.currentPath && parent != '.' && parent.isNotEmpty) {
        targetPath = parent;
        targetLabel = _fallbackPathLabel(parent);
      }
    }
    if (targetPath == null) return;

    emit(
      state.copyWith(
        isBrowsing: true,
        currentPath: targetPath,
        currentPathLabel: targetLabel ?? _fallbackPathLabel(targetPath),
        pathHistory: history,
        pathLabelHistory: labelHistory,
        clearError: true,
      ),
    );
    final result = await _repository.listDirectory(event.serverId, targetPath);
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(isBrowsing: false, errorMessage: failure.message),
      ),
      onSuccess: (entries) =>
          emit(state.copyWith(isBrowsing: false, browseEntries: entries)),
    );
  }

  String _fallbackPathLabel(String path) {
    if (path.isEmpty || path == '/') {
      return '/';
    }
    return path;
  }

  Future<void> _onEnqueue(
    RemoteEnqueueDownloadRequested event,
    Emitter<RemoteState> emit,
  ) async {
    emit(state.copyWith(isBusy: true, clearError: true, clearMessage: true));
    final result = await _repository.enqueueDownload(
      serverId: event.serverId,
      remotePath: event.remotePath,
      displayName: event.displayName,
    );
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(isBusy: false, errorMessage: failure.message)),
      onSuccess: (_) {
        emit(state.copyWith(isBusy: false, message: 'queued'));
        _repository.processQueue();
      },
    );
  }

  Future<void> _onAddToLibrary(
    RemoteAddToLibraryRequested event,
    Emitter<RemoteState> emit,
  ) async {
    emit(state.copyWith(isBusy: true, clearError: true, clearMessage: true));
    final result = await _repository.addToLibrary(
      serverId: event.serverId,
      entry: event.entry,
    );
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(isBusy: false, errorMessage: failure.message)),
      onSuccess: (_) {
        emit(state.copyWith(isBusy: false, message: 'added'));
      },
    );
  }

  Future<void> _onImportServerTracks(
    RemoteImportServerTracksRequested event,
    Emitter<RemoteState> emit,
  ) async {
    final server = state.servers.firstWhere(
      (s) => s.id == event.serverId,
      orElse: () => RemoteServer(
        id: event.serverId,
        name: 'Remote Server',
        serverType: ServerType.subsonic,
        host: '',
        port: 80,
        username: '',
        remoteRoot: '',
        createdAt: DateTime.now(),
      ),
    );

    final jobId =
        'import_${DateTime.now().millisecondsSinceEpoch}_${event.serverId}';
    final importJob = RemoteImportJob(
      id: jobId,
      serverId: event.serverId,
      serverName: server.name,
      status: RemoteImportStatus.running,
      processedItems: 0,
      totalItems: 0,
      currentPhase: 'Initializing import...',
      errors: const [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final updatedJobs = [importJob, ...state.importJobs];
    emit(
      state.copyWith(
        importJobs: updatedJobs,
        isBusy: true,
        clearError: true,
        clearMessage: true,
      ),
    );

    var lastEmitTime = DateTime.now();

    final result = await _repository.importServerTracks(
      event.serverId,
      maxConcurrent: event.maxConcurrent,
      isCancelled: () {
        final currentJob = state.importJobs.firstWhere(
          (j) => j.id == jobId,
          orElse: () => importJob,
        );
        return currentJob.status == RemoteImportStatus.cancelled;
      },
      onProgress:
          (
            processed,
            total,
            phase,
            error, {
            currentTrack,
            completedTrack,
            failedTrack,
          }) {
            final currentJob = state.importJobs.firstWhere(
              (j) => j.id == jobId,
              orElse: () => importJob,
            );
            final newErrors = error != null && error.isNotEmpty
                ? [...currentJob.errors, error]
                : currentJob.errors;

            final newCompleted =
                (completedTrack != null &&
                    completedTrack.isNotEmpty &&
                    !currentJob.completedTracks.contains(completedTrack))
                ? [...currentJob.completedTracks, completedTrack]
                : currentJob.completedTracks;

            final newActive = [...currentJob.activeTracks];
            if (currentTrack != null && currentTrack.isNotEmpty) {
              if (!newActive.contains(currentTrack)) {
                newActive.add(currentTrack);
              }
            }
            if (completedTrack != null && completedTrack.isNotEmpty) {
              newActive.remove(completedTrack);
            }
            if (failedTrack != null && failedTrack.isNotEmpty) {
              newActive.remove(failedTrack);
            }

            final updated = currentJob.copyWith(
              processedItems: processed,
              totalItems: total,
              currentPhase: phase,
              errors: newErrors,
              completedTracks: newCompleted,
              activeTracks: newActive,
              currentTrack:
                  currentTrack ??
                  (newActive.isNotEmpty
                      ? newActive.last
                      : currentJob.currentTrack),
              updatedAt: DateTime.now(),
            );

            final isDone = processed == total && total > 0;
            final isError = error != null && error.isNotEmpty;
            final now = DateTime.now();
            final shouldEmit =
                isDone ||
                isError ||
                phase != currentJob.currentPhase ||
                now.difference(lastEmitTime).inMilliseconds >= 100;

            if (shouldEmit) {
              lastEmitTime = now;
              add(RemoteImportProgressUpdated(job: updated));
            }
          },
    );

    result.fold(
      onFailure: (failure) {
        final currentJob = state.importJobs.firstWhere(
          (j) => j.id == jobId,
          orElse: () => importJob,
        );
        final finalJob = currentJob.copyWith(
          status: RemoteImportStatus.failed,
          currentPhase: 'Failed: ${failure.message}',
          activeTracks: const [],
          updatedAt: DateTime.now(),
        );
        add(RemoteImportProgressUpdated(job: finalJob));
        emit(state.copyWith(isBusy: false, errorMessage: failure.message));
      },
      onSuccess: (count) {
        final currentJob = state.importJobs.firstWhere(
          (j) => j.id == jobId,
          orElse: () => importJob,
        );

        final isCancelled = currentJob.status == RemoteImportStatus.cancelled;

        final finalJob = currentJob.copyWith(
          status: isCancelled
              ? RemoteImportStatus.cancelled
              : RemoteImportStatus.completed,
          processedItems: count,
          totalItems: count > currentJob.totalItems
              ? count
              : currentJob.totalItems,
          currentPhase: isCancelled
              ? 'Cancelled ($count tracks)'
              : 'Import complete ($count tracks)',
          activeTracks: const [],
          updatedAt: DateTime.now(),
        );
        add(RemoteImportProgressUpdated(job: finalJob));
        emit(state.copyWith(isBusy: false, message: 'imported:$count'));
      },
    );
  }

  Future<void> _onResumeImport(
    RemoteResumeImportRequested event,
    Emitter<RemoteState> emit,
  ) async {
    final existingJob = state.importJobs.firstWhere(
      (j) => j.id == event.jobId,
      orElse: () => RemoteImportJob(
        id: '',
        serverId: '',
        serverName: '',
        status: RemoteImportStatus.failed,
        processedItems: 0,
        totalItems: 0,
        currentPhase: '',
        errors: const [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    if (existingJob.serverId.isNotEmpty) {
      final resumedJob = existingJob.copyWith(
        status: RemoteImportStatus.running,
        currentPhase: 'Resuming import...',
        updatedAt: DateTime.now(),
      );
      add(RemoteImportProgressUpdated(job: resumedJob));
      add(RemoteImportServerTracksRequested(serverId: existingJob.serverId));
    }
  }

  void _onImportProgressUpdated(
    RemoteImportProgressUpdated event,
    Emitter<RemoteState> emit,
  ) {
    final updatedList = state.importJobs.map((j) {
      return j.id == event.job.id ? event.job : j;
    }).toList();
    emit(state.copyWith(importJobs: updatedList));
  }

  void _onClearCompletedImports(
    RemoteClearCompletedImportsRequested event,
    Emitter<RemoteState> emit,
  ) {
    final activeJobs = state.importJobs
        .where((j) => j.status == RemoteImportStatus.running)
        .toList();
    emit(state.copyWith(importJobs: activeJobs));
  }

  void _onCancelImport(
    RemoteCancelImportRequested event,
    Emitter<RemoteState> emit,
  ) {
    final updatedList = state.importJobs.map((j) {
      if (j.id == event.jobId) {
        return j.copyWith(
          status: RemoteImportStatus.cancelled,
          currentPhase: 'Cancelled',
          updatedAt: DateTime.now(),
        );
      }
      return j;
    }).toList();
    emit(state.copyWith(importJobs: updatedList));
  }

  Future<void> _onCancel(
    RemoteCancelDownloadRequested event,
    Emitter<RemoteState> emit,
  ) async {
    final result = await _repository.cancelDownload(event.jobId);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (_) {},
    );
  }

  Future<void> _onRetry(
    RemoteRetryDownloadRequested event,
    Emitter<RemoteState> emit,
  ) async {
    final result = await _repository.retryDownload(event.jobId);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (_) => _repository.processQueue(),
    );
  }

  Future<void> _onWatchJobs(
    RemoteWatchJobs event,
    Emitter<RemoteState> emit,
  ) async {
    await emit.forEach<List<DownloadJob>>(
      _repository.watchJobs(),
      onData: (jobs) {
        final previousFailedIds = state.jobs
            .where((j) => j.status == .failed)
            .map((j) => j.id)
            .toSet();
        String? storageError;
        for (final job in jobs) {
          if (job.status == .failed &&
              !previousFailedIds.contains(job.id) &&
              job.errorMessage != null &&
              DownloadStorageGuard.isOutOfSpaceError(job.errorMessage!)) {
            storageError = job.errorMessage;
            break;
          }
        }
        return state.copyWith(jobs: jobs, errorMessage: storageError);
      },
      onError: (error, _) => state.copyWith(errorMessage: error.toString()),
    );
  }

  Future<void> _onClearCompletedDownloads(
    RemoteClearCompletedDownloadsRequested event,
    Emitter<RemoteState> emit,
  ) async {
    await _repository.clearCompletedDownloads();
  }

  void _emitBusy<T>(Emitter<RemoteState> emit, Result<T> result) {
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(isBusy: false, errorMessage: failure.message)),
      onSuccess: (_) => emit(state.copyWith(isBusy: false)),
    );
  }
}
