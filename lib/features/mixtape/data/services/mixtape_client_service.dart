// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:ember_audio/features/mixtape/domain/entities/mixtape_message.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_session.dart';
import 'package:ember_audio/features/mixtape/domain/entities/nato_phonetic_alphabet.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

/// WebSocket and REST client for guests participating in a Mixtape session.
@lazySingleton
class MixtapeClientService {
  final Random _secureRandom = Random.secure();
  WebSocket? _socket;
  MixtapeSession? _currentSession;
  MixtapeParticipant? _localParticipant;
  Timer? _heartbeatTimer;
  String? _connectedHostIp;
  int? _connectedPort;
  String? _connectedRoomPin;
  final Map<String, Completer<List<Map<String, dynamic>>>> _searchCompleters =
      {};

  String _generateGuestId() {
    final buffer = StringBuffer('guest_');
    for (var i = 0; i < 12; i++) {
      buffer.write(
        _secureRandom.nextInt(256).toRadixString(16).padLeft(2, '0'),
      );
    }
    return buffer.toString();
  }

  String _generateGuestToken() {
    final buffer = StringBuffer('gt_');
    for (var i = 0; i < 16; i++) {
      buffer.write(
        _secureRandom.nextInt(256).toRadixString(16).padLeft(2, '0'),
      );
    }
    return buffer.toString();
  }

  final StreamController<MixtapeSession?> _sessionStreamController =
      StreamController<MixtapeSession?>.broadcast();
  final StreamController<String> _errorStreamController =
      StreamController<String>.broadcast();

  /// Stream emitting real-time synchronized session states.
  Stream<MixtapeSession?> get sessionStream => _sessionStreamController.stream;

  /// Stream emitting error or disconnection alerts.
  Stream<String> get errorStream => _errorStreamController.stream;

  /// Current session state snapshot.
  MixtapeSession? get currentSession => _currentSession;

  /// Local participant identity.
  MixtapeParticipant? get localParticipant => _localParticipant;

  /// Connects to a host device.
  Future<MixtapeSession> connect({
    required String hostIp,
    required int port,
    required String roomPin,
    required String nickname,
    int? avatarColor,
  }) async {
    await disconnect();
    _connectedHostIp = hostIp;
    _connectedPort = port;
    _connectedRoomPin = roomPin.trim();

    final isDefaultOrEmpty =
        nickname.trim().isEmpty || nickname.trim() == 'Guest';
    final initialNickname = isDefaultOrEmpty
        ? NatoPhoneticAlphabet.words.first
        : nickname.trim();

    _localParticipant = MixtapeParticipant(
      id: _generateGuestId(),
      nickname: initialNickname,
      avatarColor: avatarColor ?? 0xFF4A90E2,
      isHost: false,
    );

    final completer = Completer<MixtapeSession>();
    final isWss = port == 443 || hostIp == 'api.emberaud.io';
    final guestToken = _generateGuestToken();
    final uri = isWss
        ? Uri.parse(
            'wss://$hostIp/ws/$roomPin'
            '?participantId=${Uri.encodeQueryComponent(_localParticipant!.id)}'
            '&guestToken=${Uri.encodeQueryComponent(guestToken)}',
          )
        : Uri.parse('ws://$hostIp:$port/ws');

    try {
      _socket = await WebSocket.connect(
        uri.toString(),
      ).timeout(const Duration(seconds: 8));
      // Keep the WebSocket alive across idle periods and detect half-open drops.
      _socket!.pingInterval = const Duration(seconds: 30);

      // Send initial handshake with empty nickname if default, allowing host to assign unique NATO letter
      final handshakeNickname = isDefaultOrEmpty ? '' : nickname.trim();
      final handshake = MixtapeHandshakeMessage(
        participant: _localParticipant!.copyWith(nickname: handshakeNickname),
        roomPin: roomPin,
      );
      _socket!.add(handshake.encode());

      _socket!.listen(
        (data) {
          try {
            final message = MixtapeMessage.decode(data.toString());
            _handleIncomingMessage(message, completer);
          } catch (e) {
            debugPrint('[MixtapeClient] Error parsing message: $e');
          }
        },
        onDone: () {
          debugPrint('[MixtapeClient] Socket closed');
          _currentSession = null;
          _sessionStreamController.add(null);
          _stopHeartbeat();
        },
        onError: (err) {
          debugPrint('[MixtapeClient] Socket error: $err');
          _errorStreamController.add('Connection error: $err');
          _stopHeartbeat();
        },
      );

      _startHeartbeat();
      return await completer.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          disconnect();
          throw TimeoutException('Timed out waiting for session handshake');
        },
      );
    } catch (e) {
      disconnect();
      debugPrint('[MixtapeClient] Failed to connect: $e');
      rethrow;
    }
  }

  void _handleIncomingMessage(
    MixtapeMessage message,
    Completer<MixtapeSession> handshakeCompleter,
  ) {
    switch (message) {
      case MixtapeSessionSyncMessage(:final session):
        final effectiveSession = session.copyWith(
          hostIp: _connectedHostIp ?? session.hostIp,
          port: _connectedPort ?? session.port,
        );
        _currentSession = effectiveSession;
        if (_localParticipant != null) {
          final updated = effectiveSession.participants
              .where((p) => p.id == _localParticipant!.id)
              .firstOrNull;
          if (updated != null) {
            _localParticipant = updated;
          }
        }
        _sessionStreamController.add(_currentSession);
        if (!handshakeCompleter.isCompleted) {
          handshakeCompleter.complete(effectiveSession);
        }

      case MixtapeCatalogSearchResponseMessage(:final requestId, :final tracks):
        final completer = _searchCompleters.remove(requestId);
        if (completer != null && !completer.isCompleted) {
          completer.complete(tracks);
        }

      case MixtapePlaybackStateMessage(
        :final isPlaying,
        :final positionMs,
        :final durationMs,
      ):
        if (_currentSession != null) {
          _currentSession = _currentSession!.copyWith(
            isPlaying: isPlaying,
            positionMs: positionMs,
            durationMs: durationMs,
          );
          _sessionStreamController.add(_currentSession);
        }

      case MixtapeErrorMessage(:final message):
        _errorStreamController.add(message);
        if (!handshakeCompleter.isCompleted) {
          handshakeCompleter.completeError(Exception(message));
        }

      case MixtapeKickUserMessage(:final targetParticipantId):
        if (_localParticipant?.id == targetParticipantId) {
          _errorStreamController.add('You have been removed from the Mixtape.');
          disconnect();
        }

      case MixtapeSessionEndedMessage(:final reason):
        _errorStreamController.add(reason);
        disconnect();

      default:
        break;
    }
  }

  /// Sends a raw message to the host.
  void sendMessage(MixtapeMessage message) {
    if (_socket != null && _socket!.readyState == WebSocket.open) {
      _socket!.add(message.encode());
    }
  }

  /// Searches the host's music library.
  /// Uses the active real-time WebSocket channel for instant response.
  /// Falls back to HTTP if the socket is closed or times out.
  Future<List<Map<String, dynamic>>> searchHostTracks(String query) async {
    final effectiveHostIp = _connectedHostIp ?? _currentSession?.hostIp;
    final effectivePort = _connectedPort ?? _currentSession?.port ?? 8080;

    // 1. Instant WebSocket fast-path
    if (_socket != null && _socket!.readyState == WebSocket.open) {
      final requestId =
          'search_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(10000)}';
      final completer = Completer<List<Map<String, dynamic>>>();
      _searchCompleters[requestId] = completer;

      try {
        sendMessage(
          MixtapeCatalogSearchRequestMessage(
            requestId: requestId,
            query: query,
          ),
        );

        return await completer.future.timeout(
          const Duration(seconds: 4),
          onTimeout: () {
            _searchCompleters.remove(requestId);
            debugPrint(
              '[MixtapeClient] WebSocket search timed out, falling back to HTTP',
            );
            throw TimeoutException('WebSocket search timeout');
          },
        );
      } catch (e) {
        _searchCompleters.remove(requestId);
      }
    }

    // 2. HTTP fallback
    if (effectiveHostIp == null || effectiveHostIp.isEmpty) return [];
    final isHttps =
        effectivePort == 443 || effectiveHostIp == 'api.emberaud.io';
    final url = isHttps
        ? Uri.https(effectiveHostIp, '/api/v1/tracks', {'q': query})
        : Uri.http('$effectiveHostIp:$effectivePort', '/api/v1/tracks', {
            'q': query,
          });

    final headers = <String, String>{};
    final pin = _connectedRoomPin ?? _currentSession?.roomPin;
    if (pin != null && pin.isNotEmpty) {
      headers['X-Mixtape-Pin'] = pin;
    }

    try {
      final response = await http
          .get(url, headers: headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List<dynamic>;
        return data.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      debugPrint('[MixtapeClient] Error querying host catalog: $e');
    }
    return [];
  }

  /// Adds a track to the host's queue.
  void queueTrack({
    required String trackId,
    required String title,
    required String artist,
    required String album,
    required int durationMs,
    bool playNext = false,
  }) {
    if (_localParticipant == null) return;
    sendMessage(
      MixtapeQueueAddMessage(
        trackId: trackId,
        title: title,
        artist: artist,
        album: album,
        durationMs: durationMs,
        queuedBy: _localParticipant!,
        playNext: playNext,
      ),
    );
  }

  /// Casts an upvote or removes a vote.
  void voteTrack({required String trackId, required bool isUpvote}) {
    if (_localParticipant == null) return;
    sendMessage(
      MixtapeVoteTrackMessage(
        trackId: trackId,
        participantId: _localParticipant!.id,
        isUpvote: isUpvote,
      ),
    );
  }

  /// Sends a playback control transport command.
  void sendTransportCommand({required String command, int? seekPositionMs}) {
    if (_localParticipant == null) return;
    sendMessage(
      MixtapeTransportCommandMessage(
        command: command,
        requesterId: _localParticipant!.id,
        seekPositionMs: seekPositionMs,
      ),
    );
  }

  /// Requests queue reorder.
  void reorderQueue(int oldIndex, int newIndex) {
    if (_localParticipant == null) return;
    sendMessage(
      MixtapeQueueReorderMessage(
        oldIndex: oldIndex,
        newIndex: newIndex,
        requesterId: _localParticipant!.id,
      ),
    );
  }

  /// Requests removing a track from queue.
  void removeTrack(String trackId) {
    if (_localParticipant == null) return;
    sendMessage(
      MixtapeQueueRemoveMessage(
        trackId: trackId,
        requesterId: _localParticipant!.id,
      ),
    );
  }

  /// Renames the local guest participant if their name is not locked.
  void renameSelf(String newNickname) {
    if (_localParticipant == null) return;
    if (_localParticipant!.isNameLocked) {
      _errorStreamController.add('Your name has been locked by the host.');
      return;
    }
    final trimmed = newNickname.trim();
    if (trimmed.isEmpty) return;

    sendMessage(
      MixtapeParticipantRenameMessage(
        participantId: _localParticipant!.id,
        newNickname: trimmed,
        requesterId: _localParticipant!.id,
      ),
    );
  }

  void _startHeartbeat() {
    _stopHeartbeat();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (_socket != null && _socket!.readyState == WebSocket.open) {
        _socket!.pingInterval = const Duration(seconds: 5);
      }
    });
  }

  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  /// Closes the socket connection.
  Future<void> disconnect() async {
    _stopHeartbeat();
    _connectedHostIp = null;
    _connectedPort = null;
    _connectedRoomPin = null;
    for (final completer in _searchCompleters.values) {
      if (!completer.isCompleted) {
        completer.complete([]);
      }
    }
    _searchCompleters.clear();

    if (_socket != null) {
      try {
        await _socket!.close();
      } catch (_) {}
      _socket = null;
    }
    _currentSession = null;
    _sessionStreamController.add(null);
  }

  void dispose() {
    disconnect();
    _sessionStreamController.close();
    _errorStreamController.close();
  }
}
