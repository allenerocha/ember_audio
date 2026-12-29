// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/mixtape/data/repositories/mixtape_repository_impl.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_server_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_settings_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_visibility_service.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_message.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_queue_item.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_session.dart';
import 'package:ember_audio/features/mixtape/domain/repositories/mixtape_repository.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class MixtapeBloc extends Bloc<MixtapeEvent, MixtapeState> {
  MixtapeBloc(
    this._mixtapeRepository,
    this._playerBloc,
    this._libraryRepository,
  ) : super(const MixtapeState()) {
    on<MixtapeStarted>(_onStarted);
    on<MixtapeHostRequested>(_onHostRequested);
    on<MixtapeStopHostRequested>(_onStopHostRequested);
    on<MixtapeJoinRequested>(_onJoinRequested);
    on<MixtapeLeaveRequested>(_onLeaveRequested);
    on<MixtapeTrackAddRequested>(_onTrackAddRequested);
    on<MixtapeTrackRemoveRequested>(_onTrackRemoveRequested);
    on<MixtapeQueueReorderRequested>(_onQueueReorderRequested);
    on<MixtapeTrackVoteRequested>(_onTrackVoteRequested);
    on<MixtapePermissionsChanged>(_onPermissionsChanged);
    on<MixtapeParticipantKicked>(_onParticipantKicked);
    on<MixtapeParticipantRenameRequested>(_onParticipantRenameRequested);
    on<MixtapeParticipantNameLockToggled>(_onParticipantNameLockToggled);
    on<MixtapeTransportCommandRequested>(_onTransportCommandRequested);
    on<MixtapeDiscoveryStarted>(_onDiscoveryStarted);
    on<MixtapeDiscoveryStopped>(_onDiscoveryStopped);
    on<MixtapeCatalogSearchRequested>(_onCatalogSearchRequested);
    on<MixtapeClearError>(_onClearError);
    on<MixtapeSessionUpdated>(_onSessionUpdated);
    on<MixtapeDiscoveredServicesUpdated>(_onDiscoveredServicesUpdated);
    on<MixtapeErrorOccurred>(_onErrorOccurred);
  }

  final MixtapeRepository _mixtapeRepository;
  final PlayerBloc _playerBloc;
  final LibraryRepository _libraryRepository;

  StreamSubscription<MixtapeSession?>? _sessionSub;
  StreamSubscription<String>? _errorSub;
  StreamSubscription<dynamic>? _discoverySub;
  StreamSubscription<PlayerViewState>? _playerSub;
  StreamSubscription<MixtapeInboundMessage>? _inboundSub;
  bool _isGuestBridgeActive = false;
  String? _lastSyncedPlayerTrackId;
  List<String>? _lastSyncedPlayerUpcomingIds;
  bool _awaitingNewQueueClear = false;
  final Map<String, List<MixtapeQueueItem>> _pendingQueueMetadata = {};
  _MixtapeHostLifecycleObserver? _hostLifecycleObserver;

  void _onStarted(MixtapeStarted event, Emitter<MixtapeState> emit) {
    _sessionSub?.cancel();
    _sessionSub = _mixtapeRepository.sessionStream.listen(
      (session) => add(MixtapeSessionUpdated(session)),
    );

    _errorSub?.cancel();
    _errorSub = _mixtapeRepository.errorStream.listen(
      (err) => add(MixtapeErrorOccurred(err)),
    );

    final repo = _mixtapeRepository;
    if (repo is MixtapeRepositoryImpl) {
      _discoverySub?.cancel();
      _discoverySub = repo.discoveryService.discoveredServices.listen(
        (services) => add(MixtapeDiscoveredServicesUpdated(services)),
      );
    }
  }

  Future<void> _onHostRequested(
    MixtapeHostRequested event,
    Emitter<MixtapeState> emit,
  ) async {
    emit(state.copyWith(isConnecting: true, clearError: true));
    try {
      final session = await _mixtapeRepository.startHosting(
        nickname: event.nickname,
        avatarColor: event.avatarColor,
        port: event.port,
        isCloud: event.isCloud,
        customRelayHost: event.customRelayHost,
      );

      var awaitingClear = false;
      if (event.startNewQueue) {
        final playerState = _playerBloc.state;
        final currentTrack = playerState.currentTrack;
        if (currentTrack != null && !currentTrack.isCorrupted) {
          if (_upcomingPlayerTracks(playerState).isNotEmpty ||
              playerState.queue.length > 1) {
            awaitingClear = true;
            _playerBloc.add(
              PlayerPlayTracks(
                [currentTrack],
                startIndex: 0,
                preservePlayback: true,
              ),
            );
          }
        } else if (playerState.queue.isNotEmpty) {
          awaitingClear = true;
          _playerBloc.add(const PlayerQueueCleared());
        }
      }

      _bindHostPlayerBridge(awaitingNewQueueClear: awaitingClear);
      final activeSession = _mixtapeRepository.currentSession ?? session;
      emit(
        state.copyWith(
          session: activeSession,
          localParticipant: _mixtapeRepository.localParticipant,
          isConnecting: false,
        ),
      );
    } catch (e) {
      final cleanMessage = e.toString().replaceFirst('Exception: ', '');
      emit(state.copyWith(isConnecting: false, errorMessage: cleanMessage));
    }
  }

  Future<void> _onStopHostRequested(
    MixtapeStopHostRequested event,
    Emitter<MixtapeState> emit,
  ) async {
    _unbindHostPlayerBridge();
    _clearGuestSessionFromPlayer();
    await _mixtapeRepository.stopHosting();
    emit(state.copyWith(clearSession: true, clearLocalParticipant: true));
  }

  Future<void> _onJoinRequested(
    MixtapeJoinRequested event,
    Emitter<MixtapeState> emit,
  ) async {
    emit(state.copyWith(isConnecting: true, clearError: true));
    try {
      final session = await _mixtapeRepository.joinSession(
        hostIp: event.hostIp,
        port: event.port,
        roomPin: event.roomPin,
        nickname: event.nickname,
        avatarColor: event.avatarColor,
      );
      _syncGuestSessionToPlayer(session);
      emit(
        state.copyWith(
          session: session,
          localParticipant: _mixtapeRepository.localParticipant,
          isConnecting: false,
        ),
      );
    } catch (e) {
      final cleanMessage = e.toString().replaceFirst('Exception: ', '');
      emit(state.copyWith(isConnecting: false, errorMessage: cleanMessage));
    }
  }

  Future<void> _onLeaveRequested(
    MixtapeLeaveRequested event,
    Emitter<MixtapeState> emit,
  ) async {
    _clearGuestSessionFromPlayer();
    await _mixtapeRepository.leaveSession();
    emit(state.copyWith(clearSession: true, clearLocalParticipant: true));
  }

  Future<void> _onTrackAddRequested(
    MixtapeTrackAddRequested event,
    Emitter<MixtapeState> emit,
  ) async {
    final session = state.session;
    if (session != null && session.isHost) {
      _awaitingNewQueueClear = false;
      final trackResult = await _libraryRepository.getTrackById(event.trackId);
      final track = trackResult.dataOrNull;
      if (track != null) {
        final isStartingPlayback = _playerBloc.state.currentTrack == null;
        if (isStartingPlayback) {
          _playerBloc.add(PlayerPlayTracks([track]));
          return;
        } else if (event.playNext) {
          _playerBloc.add(PlayerPlayNext([track]));
        } else {
          _playerBloc.add(PlayerAppendTracks([track]));
        }
      }
    }

    await _mixtapeRepository.addTrackToQueue(
      trackId: event.trackId,
      title: event.title,
      artist: event.artist,
      album: event.album,
      durationMs: event.durationMs,
      playNext: event.playNext,
    );
  }

  Future<void> _onTrackRemoveRequested(
    MixtapeTrackRemoveRequested event,
    Emitter<MixtapeState> emit,
  ) async {
    final session = state.session;
    if (session != null && session.isHost) {
      final offset = _upcomingQueueOffset(_playerBloc.state);
      final playerIndex = _playerBloc.state.queue.indexWhere(
        (t) => t.id == event.trackId,
        offset,
      );
      if (playerIndex >= 0) {
        _playerBloc.add(PlayerQueueItemRemoved(playerIndex));
      }
    }
    await _mixtapeRepository.removeTrackFromQueue(event.trackId);
  }

  Future<void> _onQueueReorderRequested(
    MixtapeQueueReorderRequested event,
    Emitter<MixtapeState> emit,
  ) async {
    final session = state.session;
    if (session != null &&
        session.isHost &&
        event.oldIndex >= 0 &&
        event.oldIndex < session.queue.length) {
      final target = event.newIndex.clamp(0, session.queue.length - 1);
      if (event.oldIndex == target) return;
      await _mixtapeRepository.reorderQueue(event.oldIndex, target);
      _reorderHostPlayerQueue(event.oldIndex, target);
      return;
    }
    await _mixtapeRepository.reorderQueue(event.oldIndex, event.newIndex);
  }

  Future<void> _onTrackVoteRequested(
    MixtapeTrackVoteRequested event,
    Emitter<MixtapeState> emit,
  ) async {
    final session = state.session;
    final oldIdx = (session != null && session.isHost)
        ? session.queue.indexWhere((i) => i.trackId == event.trackId)
        : -1;
    await _mixtapeRepository.voteTrack(
      trackId: event.trackId,
      isUpvote: event.isUpvote,
    );
    if (session != null && session.isHost && oldIdx >= 0) {
      final updatedSession = _mixtapeRepository.currentSession;
      final newIdx =
          updatedSession?.queue.indexWhere((i) => i.trackId == event.trackId) ??
          -1;
      if (newIdx >= 0 && newIdx != oldIdx) {
        _reorderHostPlayerQueue(oldIdx, newIdx);
      }
    }
  }

  Future<void> _onPermissionsChanged(
    MixtapePermissionsChanged event,
    Emitter<MixtapeState> emit,
  ) async {
    await _mixtapeRepository.updatePermissions(event.permissions);
  }

  Future<void> _onParticipantKicked(
    MixtapeParticipantKicked event,
    Emitter<MixtapeState> emit,
  ) async {
    await _mixtapeRepository.kickParticipant(event.participantId);
  }

  Future<void> _onParticipantRenameRequested(
    MixtapeParticipantRenameRequested event,
    Emitter<MixtapeState> emit,
  ) async {
    await _mixtapeRepository.renameParticipant(
      participantId: event.participantId,
      newNickname: event.newNickname,
    );
  }

  Future<void> _onParticipantNameLockToggled(
    MixtapeParticipantNameLockToggled event,
    Emitter<MixtapeState> emit,
  ) async {
    await _mixtapeRepository.setParticipantNameLock(
      participantId: event.participantId,
      isLocked: event.isLocked,
    );
  }

  Future<void> _onTransportCommandRequested(
    MixtapeTransportCommandRequested event,
    Emitter<MixtapeState> emit,
  ) async {
    await _mixtapeRepository.sendTransportCommand(
      command: event.command,
      seekPositionMs: event.seekPositionMs,
    );
  }

  Future<void> _onDiscoveryStarted(
    MixtapeDiscoveryStarted event,
    Emitter<MixtapeState> emit,
  ) async {
    final repo = _mixtapeRepository;
    if (repo is MixtapeRepositoryImpl) {
      await repo.discoveryService.startDiscovery();
      emit(state.copyWith(isScanning: true));
    }
  }

  Future<void> _onDiscoveryStopped(
    MixtapeDiscoveryStopped event,
    Emitter<MixtapeState> emit,
  ) async {
    final repo = _mixtapeRepository;
    if (repo is MixtapeRepositoryImpl) {
      await repo.discoveryService.stopDiscovery();
      emit(state.copyWith(isScanning: false));
    }
  }

  Future<void> _onCatalogSearchRequested(
    MixtapeCatalogSearchRequested event,
    Emitter<MixtapeState> emit,
  ) async {
    if (event.query.trim().isEmpty) {
      emit(state.copyWith(searchResults: const [], isSearching: false));
      return;
    }

    emit(state.copyWith(isSearching: true));
    try {
      final results = await _mixtapeRepository.searchHostCatalog(
        event.query.trim(),
      );
      emit(state.copyWith(searchResults: results, isSearching: false));
    } catch (e) {
      emit(state.copyWith(searchResults: const [], isSearching: false));
    }
  }

  void _onClearError(MixtapeClearError event, Emitter<MixtapeState> emit) {
    emit(state.copyWith(clearError: true));
  }

  void _onSessionUpdated(
    MixtapeSessionUpdated event,
    Emitter<MixtapeState> emit,
  ) {
    emit(
      state.copyWith(
        session: event.session,
        localParticipant: _mixtapeRepository.localParticipant,
      ),
    );
    _syncGuestSessionToPlayer(event.session);
  }

  void _onDiscoveredServicesUpdated(
    MixtapeDiscoveredServicesUpdated event,
    Emitter<MixtapeState> emit,
  ) {
    emit(state.copyWith(discoveredServices: event.services));
  }

  void _onErrorOccurred(
    MixtapeErrorOccurred event,
    Emitter<MixtapeState> emit,
  ) {
    emit(state.copyWith(errorMessage: event.error));
  }

  /// Bridges host's PlayerBloc with the embedded server.
  void _bindHostPlayerBridge({bool awaitingNewQueueClear = false}) {
    _unbindHostPlayerBridge();
    final repo = _mixtapeRepository;
    if (repo is! MixtapeRepositoryImpl) return;
    final server = repo.serverService;
    _awaitingNewQueueClear = awaitingNewQueueClear;

    // Observe app resume while hosting so local Wi-Fi sockets/Bonjour or
    // Cloud relay WebSockets recover automatically when returning to foreground.
    if (server.currentSession != null) {
      _attachHostLifecycleObserver();
    }

    // 1. Sync initial player state to host server
    _syncPlayerStateToServer(_playerBloc.state, server);

    // 2. Listen to player changes and broadcast to all connected guests
    _playerSub = _playerBloc.stream.listen((playerState) {
      _syncPlayerStateToServer(playerState, server);
    });

    // 3. Listen to incoming authenticated guest actions on the host
    _inboundSub = server.inboundMessages.listen((inbound) async {
      final session = server.currentSession;
      if (session == null) return;
      final message = inbound.message;

      switch (message) {
        case MixtapeQueueAddMessage(
          :final trackId,
          :final queuedBy,
          :final playNext,
        ):
          if (!session.permissions.allowGuestSubmissions) return;
          final sender = _resolveVerifiedGuest(session, inbound, queuedBy.id);
          if (sender == null) return;
          await MixtapeSettingsService.shared.ensureInitialized();
          final maxQueueLen =
              MixtapeSettingsService.shared.settings.maxQueueLength;
          if (session.queue.length >= maxQueueLen) return;
          _awaitingNewQueueClear = false;

          // Fetch local track for host playback and authoritative metadata
          await MixtapeVisibilityService.shared.ensureInitialized();
          final trackResult = await _libraryRepository.getTrackById(trackId);
          final track = trackResult.dataOrNull;
          if (track == null ||
              track.isCorrupted ||
              track.isHidden ||
              MixtapeVisibilityService.shared.isTrackEntityHidden(track)) {
            return;
          }

          final activeSession = server.currentSession ?? session;
          if (activeSession.queue.length >= maxQueueLen) return;
          final artworkUrl = _trackArtworkUrl(activeSession, track.id);

          if (activeSession.isCloud) {
            unawaited(server.uploadArtworkToCloud(track.id));
          }

          final queueItem = MixtapeQueueItem(
            trackId: track.id,
            title: track.title,
            artist: track.artist,
            album: track.album,
            durationMs: track.durationMs,
            artworkUrl: artworkUrl,
            queuedBy: sender,
          );

          final isStartingPlayback = _playerBloc.state.currentTrack == null;
          if (isStartingPlayback) {
            _pendingQueueMetadata
                .putIfAbsent(track.id, () => [])
                .add(queueItem);
            _playerBloc.add(PlayerPlayTracks([track]));
            server.updateSessionState(
              activeSession.copyWith(currentTrack: queueItem),
            );
            return;
          }

          _pendingQueueMetadata.putIfAbsent(track.id, () => []).add(queueItem);

          // Prevent guests from jumping the queue via playNext when reordering
          // is disabled by the host.
          final effectivePlayNext =
              playNext && activeSession.permissions.guestsCanReorderQueue;

          if (effectivePlayNext) {
            _playerBloc.add(PlayerPlayNext([track]));
          } else {
            _playerBloc.add(PlayerAppendTracks([track]));
          }

          final updatedSessionQueue = effectivePlayNext
              ? [queueItem, ...activeSession.queue]
              : [...activeSession.queue, queueItem];

          server.updateSessionState(
            activeSession.copyWith(queue: updatedSessionQueue),
          );

        case MixtapeTransportCommandMessage(
          :final command,
          :final requesterId,
          :final seekPositionMs,
        ):
          if (!session.permissions.guestsCanControlPlayback) return;
          if (_resolveVerifiedGuest(session, inbound, requesterId) == null) {
            return;
          }
          switch (command) {
            case 'play' || 'pause' || 'toggle':
              _playerBloc.add(const PlayerPlayPauseToggled());
            case 'next':
              _playerBloc.add(const PlayerNextRequested());
            case 'previous':
              _playerBloc.add(const PlayerPreviousRequested());
            case 'seek':
              if (seekPositionMs != null && seekPositionMs >= 0) {
                _playerBloc.add(
                  PlayerSeeked(Duration(milliseconds: seekPositionMs)),
                );
              }
          }

        case MixtapeVoteTrackMessage(
          :final trackId,
          :final participantId,
          :final isUpvote,
        ):
          final sender = _resolveVerifiedGuest(session, inbound, participantId);
          if (sender == null) return;
          final oldIdx = session.queue.indexWhere((i) => i.trackId == trackId);
          final updatedQueue = session.queue.map((item) {
            if (item.trackId == trackId) {
              final newVoters = Set<String>.from(item.voterIds);
              int newVotes = item.voteCount;
              if (isUpvote) {
                if (newVoters.add(sender.id)) newVotes += 1;
              } else {
                if (newVoters.remove(sender.id)) newVotes -= 1;
              }
              return item.copyWith(voteCount: newVotes, voterIds: newVoters);
            }
            return item;
          }).toList();

          updatedQueue.sort((a, b) => b.voteCount.compareTo(a.voteCount));
          server.updateSessionState(session.copyWith(queue: updatedQueue));
          final newIdx = updatedQueue.indexWhere((i) => i.trackId == trackId);
          if (oldIdx >= 0 && newIdx >= 0 && oldIdx != newIdx) {
            _reorderHostPlayerQueue(oldIdx, newIdx);
          }

        case MixtapeQueueReorderMessage(
          :final oldIndex,
          :final newIndex,
          :final requesterId,
        ):
          if (!session.permissions.guestsCanReorderQueue) return;
          if (_resolveVerifiedGuest(session, inbound, requesterId) == null) {
            return;
          }
          if (oldIndex >= 0 && oldIndex < session.queue.length) {
            final queue = List<MixtapeQueueItem>.from(session.queue);
            final target = newIndex.clamp(0, queue.length - 1);
            if (oldIndex == target) return;
            final item = queue.removeAt(oldIndex);
            queue.insert(target, item);
            server.updateSessionState(session.copyWith(queue: queue));
            _reorderHostPlayerQueue(oldIndex, target);
          }

        case MixtapeQueueRemoveMessage(:final trackId, :final requesterId):
          final sender = _resolveVerifiedGuest(session, inbound, requesterId);
          if (sender == null) return;
          final itemIdx = session.queue.indexWhere((i) => i.trackId == trackId);
          if (itemIdx >= 0) {
            final item = session.queue[itemIdx];
            final canRemove =
                session.permissions.guestsCanRemoveTracks ||
                item.queuedBy.id == sender.id;
            if (canRemove) {
              final offset = _upcomingQueueOffset(_playerBloc.state);
              final playerIndex = _playerBloc.state.queue.indexWhere(
                (t) => t.id == trackId,
                offset,
              );
              final updatedQueue = List<MixtapeQueueItem>.from(session.queue)
                ..removeAt(itemIdx);
              server.updateSessionState(session.copyWith(queue: updatedQueue));
              if (playerIndex >= 0) {
                _playerBloc.add(PlayerQueueItemRemoved(playerIndex));
              }
            }
          }

        case MixtapeParticipantRenameMessage(
          :final newNickname,
          :final requesterId,
        ):
          final sender = _resolveVerifiedGuest(session, inbound, requesterId);
          if (sender == null) return;
          // Guests may only rename themselves; never another participant or host.
          server.renameParticipant(
            participantId: sender.id,
            newNickname: newNickname,
            requesterId: sender.id,
          );

        case MixtapeParticipantLockMessage():
          // Host-only operation; never accepted from remote guest sockets.
          break;

        default:
          break;
      }
    });
  }

  /// Resolves the authenticated non-host guest participant for [inbound].
  ///
  /// For local WebSocket connections, the server-bound [inbound.senderId] is
  /// authoritative and [claimedId] is ignored. For shared cloud relay messages,
  /// [claimedId] must match an active non-host participant in [session].
  MixtapeParticipant? _resolveVerifiedGuest(
    MixtapeSession session,
    MixtapeInboundMessage inbound,
    String? claimedId,
  ) {
    final effectiveId = inbound.isFromCloudRelay ? claimedId : inbound.senderId;
    if (effectiveId == null ||
        effectiveId.isEmpty ||
        effectiveId == session.hostParticipant.id) {
      return null;
    }
    return session.participants
        .where((p) => p.id == effectiveId && !p.isHost)
        .firstOrNull;
  }

  /// Returns the index in [PlayerViewState.queue] where upcoming tracks begin.
  int _upcomingQueueOffset(PlayerViewState playerState) {
    final currentTrack = playerState.currentTrack;
    if (currentTrack == null) return 0;
    final currentIndex = playerState.queue.indexWhere(
      (t) => t.id == currentTrack.id,
    );
    return currentIndex >= 0 ? currentIndex + 1 : 0;
  }

  /// Returns the host's upcoming tracks (those after the currently playing track).
  List<Track> _upcomingPlayerTracks(PlayerViewState playerState) {
    final queue = playerState.queue;
    if (queue.isEmpty) return const [];
    final offset = _upcomingQueueOffset(playerState);
    if (offset >= queue.length) return const [];
    return queue.sublist(offset);
  }

  String _trackArtworkUrl(MixtapeSession session, String trackId) {
    final encodedTrack = Uri.encodeComponent(trackId);
    return session.isCloud
        ? 'https://${session.hostIp}/artworks/${Uri.encodeComponent(session.roomPin)}/$encodedTrack'
        : 'http://${session.hostIp}:${session.port}/api/v1/artworks/$encodedTrack?pin=${Uri.encodeQueryComponent(session.roomPin)}';
  }

  /// Dispatches a reorder on the host's [PlayerBloc] using upcoming-queue indices.
  void _reorderHostPlayerQueue(int sessionOldIndex, int sessionNewIndex) {
    final playerState = _playerBloc.state;
    final offset = _upcomingQueueOffset(playerState);
    final playerOldIndex = sessionOldIndex + offset;
    final playerNewIndex = sessionNewIndex + offset;
    if (playerOldIndex >= 0 &&
        playerOldIndex < playerState.queue.length &&
        playerNewIndex >= 0 &&
        playerNewIndex < playerState.queue.length &&
        playerOldIndex != playerNewIndex) {
      _playerBloc.add(PlayerQueueReordered(playerOldIndex, playerNewIndex));
    }
  }

  /// Maps host upcoming player tracks into [MixtapeQueueItem]s while preserving
  /// guest attribution and vote metadata for tracks already in the session.
  List<MixtapeQueueItem> _buildSyncedSessionQueue(
    List<Track> upcomingTracks,
    MixtapeSession session,
  ) {
    final existingByTrackId = <String, List<MixtapeQueueItem>>{};
    for (final item in session.queue) {
      existingByTrackId.putIfAbsent(item.trackId, () => []).add(item);
    }

    final synced = <MixtapeQueueItem>[];
    for (final track in upcomingTracks) {
      final existingList = existingByTrackId[track.id];
      if (existingList != null && existingList.isNotEmpty) {
        synced.add(existingList.removeAt(0));
        final pendingList = _pendingQueueMetadata[track.id];
        if (pendingList != null && pendingList.isNotEmpty) {
          pendingList.removeAt(0);
          if (pendingList.isEmpty) _pendingQueueMetadata.remove(track.id);
        }
        continue;
      }

      final pendingList = _pendingQueueMetadata[track.id];
      if (pendingList != null && pendingList.isNotEmpty) {
        synced.add(pendingList.removeAt(0));
        if (pendingList.isEmpty) _pendingQueueMetadata.remove(track.id);
        continue;
      }

      synced.add(
        MixtapeQueueItem(
          trackId: track.id,
          title: track.title,
          artist: track.artist,
          album: track.album,
          durationMs: track.durationMs,
          artworkUrl: _trackArtworkUrl(session, track.id),
          queuedBy: session.hostParticipant,
        ),
      );
    }
    return synced;
  }

  static bool _sameIdList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _syncPlayerStateToServer(
    PlayerViewState playerState,
    MixtapeServerService server,
  ) {
    final track = playerState.currentTrack;
    final session = server.currentSession;
    if (session == null) return;

    final upcomingTracks = _upcomingPlayerTracks(playerState);
    final upcomingIds = upcomingTracks.map((t) => t.id).toList(growable: false);

    // Wait for a requested new-queue clear to propagate before syncing
    // upcoming tracks so stale pre-clear tracks do not flash in the session.
    var ignoreUpcomingForClear = false;
    if (_awaitingNewQueueClear) {
      if (upcomingTracks.isEmpty) {
        _awaitingNewQueueClear = false;
      } else {
        ignoreUpcomingForClear = true;
      }
    }

    MixtapeQueueItem? currentMixtapeTrack;
    final trackChanged = session.currentTrack?.trackId != track?.id;
    if (track != null) {
      final artworkUrl = _trackArtworkUrl(session, track.id);

      if (session.isCloud && trackChanged) {
        unawaited(server.uploadArtworkToCloud(track.id));
      }

      final existingAttribution = session.currentTrack?.trackId == track.id
          ? session.currentTrack!.queuedBy
          : (session.queue
                    .where((q) => q.trackId == track.id)
                    .firstOrNull
                    ?.queuedBy ??
                _pendingQueueMetadata[track.id]?.firstOrNull?.queuedBy ??
                session.hostParticipant);

      currentMixtapeTrack = MixtapeQueueItem(
        trackId: track.id,
        title: track.title,
        artist: track.artist,
        album: track.album,
        durationMs: track.durationMs,
        artworkUrl: artworkUrl,
        queuedBy: existingAttribution,
      );
    }

    server.broadcastPlaybackTick(
      isPlaying: playerState.isPlaying,
      positionMs: playerState.position.inMilliseconds,
      durationMs: playerState.duration.inMilliseconds,
      currentTrackId: track?.id,
    );

    final playingChanged = session.isPlaying != playerState.isPlaying;
    final playerQueueChanged =
        !ignoreUpcomingForClear &&
        (_lastSyncedPlayerTrackId != track?.id ||
            _lastSyncedPlayerUpcomingIds == null ||
            !_sameIdList(_lastSyncedPlayerUpcomingIds!, upcomingIds));

    if (playerQueueChanged) {
      _lastSyncedPlayerTrackId = track?.id;
      _lastSyncedPlayerUpcomingIds = upcomingIds;
    }

    final sessionQueueIds = session.queue
        .map((q) => q.trackId)
        .toList(growable: false);
    final queueNeedsSync =
        playerQueueChanged && !_sameIdList(sessionQueueIds, upcomingIds);

    if (trackChanged || playingChanged || queueNeedsSync) {
      final updatedQueue = ignoreUpcomingForClear
          ? session.queue
          : (queueNeedsSync || trackChanged
                ? _buildSyncedSessionQueue(upcomingTracks, session)
                : session.queue);

      server.updateSessionState(
        session.copyWith(
          currentTrack: currentMixtapeTrack,
          clearCurrentTrack: track == null,
          queue: updatedQueue,
          isPlaying: playerState.isPlaying,
          positionMs: playerState.position.inMilliseconds,
          durationMs: playerState.duration.inMilliseconds,
        ),
      );
    }
  }

  void _attachHostLifecycleObserver() {
    _detachHostLifecycleObserver();
    try {
      final observer = _MixtapeHostLifecycleObserver(
        onResumed: () {
          unawaited(_mixtapeRepository.recoverLocalSessionOnResume());
        },
      );
      WidgetsBinding.instance.addObserver(observer);
      _hostLifecycleObserver = observer;
    } catch (_) {
      // WidgetsBinding may be uninitialized in pure Dart unit tests.
    }
  }

  void _detachHostLifecycleObserver() {
    final observer = _hostLifecycleObserver;
    if (observer == null) return;
    _hostLifecycleObserver = null;
    try {
      WidgetsBinding.instance.removeObserver(observer);
    } catch (_) {}
  }

  void _unbindHostPlayerBridge() {
    _detachHostLifecycleObserver();
    _playerSub?.cancel();
    _playerSub = null;
    _inboundSub?.cancel();
    _inboundSub = null;
    _lastSyncedPlayerTrackId = null;
    _lastSyncedPlayerUpcomingIds = null;
    _awaitingNewQueueClear = false;
    _pendingQueueMetadata.clear();
  }

  /// Synchronizes a guest's player view with the host's active playback and queue.
  void _syncGuestSessionToPlayer(MixtapeSession? session) {
    if (session == null || session.isHost) {
      if (_isGuestBridgeActive) {
        _clearGuestSessionFromPlayer();
      }
      return;
    }

    _bindGuestPlayerBridge();

    final currentTrack = session.currentTrack?.toTrack(
      hostIp: session.hostIp,
      port: session.port,
      roomPin: session.roomPin,
    );

    final queueTracks = [
      ?currentTrack,
      ...session.queue.map(
        (item) => item.toTrack(
          hostIp: session.hostIp,
          port: session.port,
          roomPin: session.roomPin,
        ),
      ),
    ];

    _playerBloc.add(
      PlayerRemoteSessionUpdated(
        currentTrack: currentTrack,
        queue: queueTracks,
        isPlaying: session.isPlaying,
        position: Duration(milliseconds: session.positionMs),
        duration: Duration(milliseconds: session.durationMs),
      ),
    );
  }

  /// Registers action handlers on PlayerBloc to route guest controls to the host.
  void _bindGuestPlayerBridge() {
    if (_isGuestBridgeActive) return;
    _isGuestBridgeActive = true;

    _playerBloc.setRemoteActionHandler((event) {
      final session = state.session;
      if (session == null || session.isHost) return;

      switch (event) {
        case PlayerPlayPauseToggled():
          add(const MixtapeTransportCommandRequested(command: 'toggle'));
        case PlayerNextRequested():
          add(const MixtapeTransportCommandRequested(command: 'next'));
        case PlayerPreviousRequested():
          add(const MixtapeTransportCommandRequested(command: 'previous'));
        case PlayerSeeked(:final position):
          add(
            MixtapeTransportCommandRequested(
              command: 'seek',
              seekPositionMs: position.inMilliseconds,
            ),
          );
        case PlayerQueueReordered(:final oldIndex, :final newIndex):
          final offset = session.currentTrack != null ? 1 : 0;
          final sessionOldIndex = oldIndex - offset;
          final target = newIndex - offset;
          if (sessionOldIndex >= 0 && sessionOldIndex < session.queue.length) {
            final sessionNewIndex = target.clamp(0, session.queue.length - 1);
            add(MixtapeQueueReorderRequested(sessionOldIndex, sessionNewIndex));
          }
        case PlayerQueueItemRemoved(:final index):
          final offset = session.currentTrack != null ? 1 : 0;
          final sessionIndex = index - offset;
          if (sessionIndex >= 0 && sessionIndex < session.queue.length) {
            final item = session.queue[sessionIndex];
            add(MixtapeTrackRemoveRequested(item.trackId));
          }
        case PlayerPlayTracks(:final startIndex):
          final offset = session.currentTrack != null ? 1 : 0;
          final sessionIndex = startIndex - offset;
          if (sessionIndex >= 0 && sessionIndex < session.queue.length) {
            add(MixtapeQueueReorderRequested(sessionIndex, 0));
            add(const MixtapeTransportCommandRequested(command: 'next'));
          }
        default:
          break;
      }
    });
  }

  /// Removes guest remote handlers and restores the player to its local state.
  void _clearGuestSessionFromPlayer() {
    if (!_isGuestBridgeActive) return;
    _isGuestBridgeActive = false;
    _playerBloc.setRemoteActionHandler(null);
    _playerBloc.add(const PlayerRemoteSessionCleared());
  }

  @override
  Future<void> close() {
    _unbindHostPlayerBridge();
    _clearGuestSessionFromPlayer();
    _sessionSub?.cancel();
    _errorSub?.cancel();
    _discoverySub?.cancel();
    return super.close();
  }
}

class _MixtapeHostLifecycleObserver with WidgetsBindingObserver {
  _MixtapeHostLifecycleObserver({required this.onResumed});

  final VoidCallback onResumed;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      onResumed();
    }
  }
}
