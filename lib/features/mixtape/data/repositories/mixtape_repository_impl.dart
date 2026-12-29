// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_client_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_discovery_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_keep_alive_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_server_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_settings_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_visibility_service.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_permissions.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_queue_item.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_session.dart';
import 'package:ember_audio/features/mixtape/domain/repositories/mixtape_repository.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_status.dart';
import 'package:ember_audio/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

@LazySingleton(as: MixtapeRepository)
class MixtapeRepositoryImpl implements MixtapeRepository {
  MixtapeRepositoryImpl({
    required LibraryRepository libraryRepository,
    required MixtapeServerService serverService,
    required MixtapeClientService clientService,
    required MixtapeDiscoveryService discoveryService,
    required SubscriptionRepository subscriptionRepository,
  }) : _libraryRepository = libraryRepository,
       _serverService = serverService,
       _clientService = clientService,
       _discoveryService = discoveryService,
       _subscriptionRepository = subscriptionRepository {
    _initStreams();
  }

  final LibraryRepository _libraryRepository;
  final MixtapeServerService _serverService;
  final MixtapeClientService _clientService;
  final MixtapeDiscoveryService _discoveryService;
  final SubscriptionRepository _subscriptionRepository;

  final BehaviorSubject<MixtapeSession?> _sessionSubject =
      BehaviorSubject<MixtapeSession?>.seeded(null);
  final PublishSubject<String> _errorSubject = PublishSubject<String>();

  StreamSubscription<MixtapeSession>? _serverSub;
  StreamSubscription<MixtapeSession?>? _clientSub;
  StreamSubscription<String>? _clientErrorSub;

  void _initStreams() {
    _serverSub = _serverService.sessionStream.listen(
      (session) => _sessionSubject.add(session),
      onError: (err) => _errorSubject.add(err.toString()),
    );

    _clientSub = _clientService.sessionStream.listen(
      (session) => _sessionSubject.add(session),
      onError: (err) => _errorSubject.add(err.toString()),
    );

    _clientErrorSub = _clientService.errorStream.listen(
      (err) => _errorSubject.add(err),
    );
  }

  @override
  Stream<MixtapeSession?> get sessionStream => _sessionSubject.stream;

  @override
  Stream<String> get errorStream => _errorSubject.stream;

  @override
  MixtapeSession? get currentSession =>
      _serverService.currentSession ?? _clientService.currentSession;

  @override
  MixtapeParticipant? get localParticipant {
    final session = currentSession;
    if (session == null) return null;
    if (session.isHost) return session.hostParticipant;
    final guest = _clientService.localParticipant;
    if (guest == null) return null;
    return session.participants.where((p) => p.id == guest.id).firstOrNull ??
        guest;
  }

  /// Exposes the discovery service for scanning nearby hosts.
  MixtapeDiscoveryService get discoveryService => _discoveryService;

  /// Exposes the server service for player integration on the host device.
  MixtapeServerService get serverService => _serverService;

  @override
  Future<MixtapeSession> startHosting({
    required String nickname,
    int? avatarColor,
    int port = 8080,
    bool isCloud = false,
    String? customRelayHost,
  }) async {
    await leaveSession();
    await stopHosting();

    String ip;
    int effectivePort;
    String randomPin;
    String? cloudHostToken;

    if (isCloud) {
      final effectiveRelay =
          (customRelayHost != null && customRelayHost.trim().isNotEmpty)
          ? customRelayHost
                .trim()
                .replaceAll('https://', '')
                .replaceAll('http://', '')
                .split('/')[0]
          : 'api.emberaud.io';

      final headers = <String, String>{
        'Content-Type': 'application/json',
        'x-platform': Platform.isAndroid ? 'android' : 'ios',
      };

      String? extractCleanToken(SubscriptionStatus status) {
        if (!status.hasActiveEntitlement) return null;
        final rawToken = status.purchaseToken;
        if (rawToken == null) return null;
        final cleaned = rawToken
            .replaceAll('\r', '')
            .replaceAll('\n', '')
            .trim();
        if (cleaned.isEmpty || cleaned == 'pro_subscriber') return null;
        return cleaned;
      }

      Future<http.Response> postCreateRoom(String? token) {
        final requestHeaders = Map<String, String>.from(headers);
        if (token != null) {
          requestHeaders['Authorization'] = 'Bearer $token';
        }
        return http.post(
          Uri.parse('https://$effectiveRelay/api/v1/rooms'),
          headers: requestHeaders,
          body: token != null ? jsonEncode({'receipt': token}) : null,
        );
      }

      // Only send official Pro purchase tokens to the official Ember relay;
      // never expose purchase receipts to third-party self-hosted relays.
      String? cleanToken;
      if (effectiveRelay == 'api.emberaud.io') {
        var subscription = _subscriptionRepository.currentStatus;
        cleanToken = extractCleanToken(subscription);
        if (cleanToken == null) {
          await _subscriptionRepository.refreshStatus();
          subscription = _subscriptionRepository.currentStatus;
          cleanToken = extractCleanToken(subscription);
        }
        if (cleanToken == null) {
          throw Exception(
            'Unable to verify an active Ember Pro subscription. Please purchase or restore Ember Pro and try again.',
          );
        }
      }

      var response = await postCreateRoom(cleanToken);
      if (response.statusCode == 403 && effectiveRelay == 'api.emberaud.io') {
        // Cached receipts can expire or be superseded by a renewal; query the
        // store once for a newer active token before failing.
        final syncedStatus = await _subscriptionRepository
            .syncEntitlementsFromStore(downgradeIfUnchanged: true);
        final refreshedToken = extractCleanToken(syncedStatus);
        if (refreshedToken != null && refreshedToken != cleanToken) {
          cleanToken = refreshedToken;
          response = await postCreateRoom(cleanToken);
        }
      }

      if (response.statusCode == 403) {
        if (effectiveRelay == 'api.emberaud.io') {
          await _subscriptionRepository.updateStatus(SubscriptionStatus.free);
        }
        String msg =
            'An active Ember Pro subscription is required to host a Cloud Mixtape on the official relay.';
        try {
          final bodyJson = jsonDecode(response.body) as Map<String, dynamic>;
          if (bodyJson.containsKey('message')) {
            msg = bodyJson['message'] as String;
          }
        } catch (_) {}
        throw Exception(msg);
      }
      if (response.statusCode != 200) {
        throw Exception(
          'Failed to create Cloud Mixtape room on $effectiveRelay: ${response.statusCode}',
        );
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      randomPin = (data['roomCode'] as String).toUpperCase();
      final rawHostToken = (data['hostToken'] as String?)?.trim();
      cloudHostToken = rawHostToken != null && rawHostToken.isNotEmpty
          ? rawHostToken
          : null;
      ip = effectiveRelay;
      effectivePort = 443;
    } else {
      ip = await MixtapeDiscoveryService.getLocalIpAddress() ?? '127.0.0.1';
      effectivePort = port;
      randomPin = (1000 + Random.secure().nextInt(9000)).toString();
    }

    await MixtapeSettingsService.shared.ensureInitialized();
    final savedSettings = MixtapeSettingsService.shared.settings;

    final session = await _serverService.startServer(
      hostIp: ip,
      roomPin: randomPin,
      hostNickname: nickname,
      hostAvatarColor: avatarColor,
      port: effectivePort,
      isCloud: isCloud,
      cloudHostToken: cloudHostToken,
      initialPermissions: savedSettings.defaultPermissions,
      maxGuests: savedSettings.maxGuests,
      lockGuestNicknamesByDefault: savedSettings.lockGuestNicknamesByDefault,
      onSearchTracks: (query) async {
        await MixtapeSettingsService.shared.ensureInitialized();
        await MixtapeVisibilityService.shared.ensureInitialized();
        final results = await _libraryRepository.searchLibrary(query);
        return results.tracks
            .where(
              (t) => !MixtapeVisibilityService.shared.isTrackOverviewHidden(t),
            )
            .map((t) {
              return {
                'id': t.id,
                'title': t.title,
                'artist': t.artist,
                'album': t.album,
                'durationMs': t.durationMs,
              };
            })
            .toList();
      },
      onResolveArtwork: (trackId) async {
        final result = await _libraryRepository.getTrackById(trackId);
        final track = result.dataOrNull;
        if (track?.artworkPath != null && track!.artworkPath!.isNotEmpty) {
          final file = File(track.artworkPath!);
          if (await file.exists()) return file;
        }
        return null;
      },
    );

    if (!isCloud) {
      await _discoveryService.startAdvertising(
        sessionName: "$nickname's Mixtape",
        port: port,
        roomPin: randomPin,
      );
      await MixtapeKeepAliveService.shared.acquireAndroidHostForeground(
        title: 'Mixtape Hosting Active',
        body: 'Local Wi-Fi server is running for guests',
      );
    }

    return session;
  }

  @override
  Future<void> stopHosting() async {
    await MixtapeKeepAliveService.shared.releaseAndroidHostForeground();
    await _discoveryService.stopAdvertising();
    await _serverService.stopServer();
    if (_sessionSubject.value?.isHost ?? false) {
      _sessionSubject.add(null);
    }
  }

  @override
  Future<void> recoverLocalSessionOnResume() async {
    final session = currentSession;
    if (session == null || !session.isHost) return;

    if (session.isCloud) {
      await _serverService.ensureCloudRelayAlive();
      return;
    }

    final latestIp = await MixtapeDiscoveryService.getLocalIpAddress();
    await _serverService.ensureLocalServerAlive(refreshedHostIp: latestIp);
    final updated = _serverService.currentSession ?? session;
    await _discoveryService.startAdvertising(
      sessionName: "${updated.hostParticipant.nickname}'s Mixtape",
      port: updated.port,
      roomPin: updated.roomPin,
    );
  }

  @override
  Future<MixtapeSession> joinSession({
    required String hostIp,
    required int port,
    required String roomPin,
    required String nickname,
    int? avatarColor,
  }) async {
    await stopHosting();
    final cleanPin = roomPin.trim().toUpperCase();
    final isCloudCode =
        cleanPin.length >= 6 ||
        hostIp == 'api.emberaud.io' ||
        hostIp.trim().isEmpty;

    final effectiveHostIp = isCloudCode ? 'api.emberaud.io' : hostIp.trim();
    final effectivePort = isCloudCode ? 443 : port;

    return _clientService.connect(
      hostIp: effectiveHostIp,
      port: effectivePort,
      roomPin: cleanPin,
      nickname: nickname,
      avatarColor: avatarColor,
    );
  }

  @override
  Future<void> leaveSession() async {
    await _clientService.disconnect();
    if (!(_sessionSubject.value?.isHost ?? false)) {
      _sessionSubject.add(null);
    }
  }

  @override
  Future<void> addTrackToQueue({
    required String trackId,
    required String title,
    required String artist,
    required String album,
    required int durationMs,
    bool playNext = false,
  }) async {
    final session = currentSession;
    if (session == null) return;

    if (session.isHost) {
      // Host adds directly to queue
      final isCloud = session.isCloud;
      final encodedTrack = Uri.encodeComponent(trackId);
      final artworkUrl = isCloud
          ? 'https://${session.hostIp}/artworks/${Uri.encodeComponent(session.roomPin)}/$encodedTrack'
          : 'http://${session.hostIp}:${session.port}/api/v1/artworks/$encodedTrack?pin=${Uri.encodeQueryComponent(session.roomPin)}';

      final newItem = MixtapeQueueItem(
        trackId: trackId,
        title: title,
        artist: artist,
        album: album,
        durationMs: durationMs,
        artworkUrl: artworkUrl,
        queuedBy: session.hostParticipant,
      );

      final updatedQueue = playNext
          ? [newItem, ...session.queue]
          : [...session.queue, newItem];

      _serverService.updateSessionState(session.copyWith(queue: updatedQueue));
      if (isCloud) {
        unawaited(_serverService.uploadArtworkToCloud(trackId));
      }
    } else {
      _clientService.queueTrack(
        trackId: trackId,
        title: title,
        artist: artist,
        album: album,
        durationMs: durationMs,
        playNext: playNext,
      );
    }
  }

  @override
  Future<void> removeTrackFromQueue(String trackId) async {
    final session = currentSession;
    if (session == null) return;

    if (session.isHost) {
      final updatedQueue = List<MixtapeQueueItem>.from(session.queue);
      final idx = updatedQueue.indexWhere((item) => item.trackId == trackId);
      if (idx >= 0) {
        updatedQueue.removeAt(idx);
        _serverService.updateSessionState(
          session.copyWith(queue: updatedQueue),
        );
      }
    } else {
      _clientService.removeTrack(trackId);
    }
  }

  @override
  Future<void> reorderQueue(int oldIndex, int newIndex) async {
    final session = currentSession;
    if (session == null) return;

    if (session.isHost) {
      final queue = List<MixtapeQueueItem>.from(session.queue);
      if (oldIndex < 0 || oldIndex >= queue.length) return;
      final target = newIndex.clamp(0, queue.length - 1);
      if (oldIndex == target) return;
      final item = queue.removeAt(oldIndex);
      queue.insert(target, item);

      _serverService.updateSessionState(session.copyWith(queue: queue));
    } else {
      _clientService.reorderQueue(oldIndex, newIndex);
    }
  }

  @override
  Future<void> voteTrack({
    required String trackId,
    required bool isUpvote,
  }) async {
    final session = currentSession;
    if (session == null) return;

    if (session.isHost) {
      final voterId = session.hostParticipant.id;
      final updatedQueue = session.queue.map((item) {
        if (item.trackId == trackId) {
          final newVoters = Set<String>.from(item.voterIds);
          int newVoteCount = item.voteCount;
          if (isUpvote) {
            if (newVoters.add(voterId)) {
              newVoteCount += 1;
            }
          } else {
            if (newVoters.remove(voterId)) {
              newVoteCount -= 1;
            }
          }
          return item.copyWith(voteCount: newVoteCount, voterIds: newVoters);
        }
        return item;
      }).toList();

      // Sort democratically by vote count descending
      updatedQueue.sort((a, b) => b.voteCount.compareTo(a.voteCount));

      _serverService.updateSessionState(session.copyWith(queue: updatedQueue));
    } else {
      _clientService.voteTrack(trackId: trackId, isUpvote: isUpvote);
    }
  }

  @override
  Future<void> sendTransportCommand({
    required String command,
    int? seekPositionMs,
  }) async {
    if (currentSession?.isHost ?? false) {
      // Local host handles transport directly in player bloc
      return;
    }
    _clientService.sendTransportCommand(
      command: command,
      seekPositionMs: seekPositionMs,
    );
  }

  @override
  Future<void> updatePermissions(MixtapePermissions permissions) async {
    final session = currentSession;
    if (session == null || !session.isHost) return;

    _serverService.updateSessionState(
      session.copyWith(permissions: permissions),
    );
  }

  @override
  Future<void> kickParticipant(String participantId) async {
    final session = currentSession;
    if (session == null || !session.isHost) return;

    _serverService.kickParticipant(participantId);
  }

  @override
  Future<List<Map<String, dynamic>>> searchHostCatalog(String query) async {
    final session = currentSession;
    if (session == null) return [];

    if (session.isHost) {
      final results = await _libraryRepository.searchLibrary(query);
      return results.tracks.map((t) {
        return {
          'id': t.id,
          'title': t.title,
          'artist': t.artist,
          'album': t.album,
          'durationMs': t.durationMs,
        };
      }).toList();
    } else {
      return _clientService.searchHostTracks(query);
    }
  }

  @override
  Future<void> renameParticipant({
    required String participantId,
    required String newNickname,
  }) async {
    final session = currentSession;
    if (session == null) return;

    if (session.isHost) {
      _serverService.renameParticipant(
        participantId: participantId,
        newNickname: newNickname,
        requesterId: session.hostParticipant.id,
      );
    } else {
      _clientService.renameSelf(newNickname);
    }
  }

  @override
  Future<void> setParticipantNameLock({
    required String participantId,
    required bool isLocked,
  }) async {
    final session = currentSession;
    if (session == null || !session.isHost) return;

    _serverService.setParticipantNameLock(
      participantId: participantId,
      isLocked: isLocked,
    );
  }

  @override
  void dispose() {
    _serverSub?.cancel();
    _clientSub?.cancel();
    _clientErrorSub?.cancel();
    _serverService.dispose();
    _clientService.dispose();
    _discoveryService.dispose();
    _sessionSubject.close();
    _errorSubject.close();
  }
}
