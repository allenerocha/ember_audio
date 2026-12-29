// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_message.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_permissions.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_queue_item.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_session.dart';
import 'package:ember_audio/features/mixtape/domain/entities/nato_phonetic_alphabet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:injectable/injectable.dart';

/// Downscales and JPEG-compresses oversized album art in a background isolate
/// so Cloud Mixtape artwork frames stay well below Cloudflare's 1 MiB limit.
Uint8List? _compressArtworkForCloud(Uint8List rawBytes) {
  final decoded = img.decodeImage(rawBytes);
  if (decoded == null) return null;
  const maxDimension = 512;
  final resized = decoded.width > maxDimension || decoded.height > maxDimension
      ? img.copyResize(
          decoded,
          width: decoded.width >= decoded.height ? maxDimension : null,
          height: decoded.height > decoded.width ? maxDimension : null,
          maintainAspect: true,
        )
      : decoded;
  return Uint8List.fromList(img.encodeJpg(resized, quality: 80));
}

/// Authenticated inbound message delivered from a connected guest to the host.
class MixtapeInboundMessage {
  /// Creates a [MixtapeInboundMessage].
  const MixtapeInboundMessage({
    required this.message,
    required this.senderId,
    this.isFromCloudRelay = false,
  });

  /// Decoded protocol message.
  final MixtapeMessage message;

  /// Server-verified participant ID for local WebSocket sockets, or `null` for
  /// shared cloud relay messages where sender identity is validated against the
  /// active participant roster.
  final String? senderId;

  /// Whether this message arrived via the shared cloud relay socket.
  final bool isFromCloudRelay;
}

/// Embedded HTTP and WebSocket server running on the host device.
@lazySingleton
class MixtapeServerService {
  static const int _maxGuests = 32;
  static const int _maxMessageBytes = 16384;
  static const int _maxNicknameLength = 32;
  static const int _maxParticipantIdLength = 64;
  static const int _maxSearchQueryLength = 128;
  static const int _maxTrackIdLength = 256;
  static const int _maxFailedPinAttempts = 5;
  static const Duration _failedPinWindow = Duration(seconds: 60);
  static const int _maxWsMessagesPerWindow = 25;
  static const int _maxHttpSearchesPerWindow = 20;
  static const Duration _rateLimitWindow = Duration(seconds: 10);
  static const Duration _handshakeTimeout = Duration(seconds: 10);
  // Cloudflare Workers enforces a hard 1 MiB WebSocket message limit; keep
  // outbound cloud frames comfortably under that ceiling so the host socket is
  // never terminated with close code 1009 (Message Too Big).
  static const int _maxCloudFrameBytes = 900 * 1024;
  static const int _maxRawCloudArtworkBytes = 500 * 1024;
  static const int _maxFinalCloudArtworkBytes = 650 * 1024;
  static const Duration _cloudResyncCooldown = Duration(seconds: 2);
  static const int _maxCloudSearchesPerWindow = 20;

  final Random _secureRandom = Random.secure();
  HttpServer? _server;
  WebSocket? _cloudRelaySocket;
  String? _cloudHostToken;
  Timer? _cloudReconnectTimer;
  int _cloudReconnectAttempts = 0;
  bool _isConnectingCloudRelay = false;
  bool _isStoppingServer = false;
  final Set<String> _uploadedCloudArtworkIds = {};
  final Set<String> _uploadingCloudArtworkIds = {};
  final Map<String, DateTime> _cloudResyncLastSent = {};
  final List<DateTime> _cloudSearchTimestamps = [];
  MixtapeSession? _currentSession;
  String? _webAuthToken;
  String? _cachedIconSvg;
  int _activeMaxGuests = _maxGuests;
  bool _lockGuestNicknamesByDefault = false;
  final Map<String, WebSocket> _clients = {};
  final Set<WebSocket> _pendingSockets = {};
  final Map<String, List<DateTime>> _failedPinAttemptsByIp = {};
  final Map<String, List<DateTime>> _searchRequestsByIp = {};

  final StreamController<MixtapeSession> _sessionStreamController =
      StreamController<MixtapeSession>.broadcast();
  final StreamController<MixtapeInboundMessage> _inboundMessageController =
      StreamController<MixtapeInboundMessage>.broadcast();

  /// Stream of session state updates.
  Stream<MixtapeSession> get sessionStream => _sessionStreamController.stream;

  /// Stream of incoming authenticated actions from guests.
  Stream<MixtapeInboundMessage> get inboundMessages =>
      _inboundMessageController.stream;

  /// Current session snapshot.
  MixtapeSession? get currentSession => _currentSession;

  Future<List<Map<String, dynamic>>> Function(String query)? _onSearchTracks;
  Future<File?> Function(String trackId)? _onResolveArtwork;

  /// Generates a cryptographically random lowercase hex token.
  String _secureHexToken(int byteLength) {
    final buffer = StringBuffer();
    for (var i = 0; i < byteLength; i++) {
      buffer.write(
        _secureRandom.nextInt(256).toRadixString(16).padLeft(2, '0'),
      );
    }
    return buffer.toString();
  }

  /// Sanitizes a participant nickname by removing control characters, trimming
  /// whitespace, and capping length to [_maxNicknameLength].
  static String sanitizeNickname(String raw) {
    final cleaned = raw
        .replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.length <= _maxNicknameLength) {
      return cleaned;
    }
    return cleaned.substring(0, _maxNicknameLength).trim();
  }

  /// Compares two strings in constant time with respect to matching lengths.
  static bool _constantTimeEquals(String a, String b) {
    final aBytes = utf8.encode(a);
    final bBytes = utf8.encode(b);
    var diff = aBytes.length ^ bBytes.length;
    final len = aBytes.length < bBytes.length ? aBytes.length : bBytes.length;
    for (var i = 0; i < len; i++) {
      diff |= aBytes[i] ^ bBytes[i];
    }
    return diff == 0;
  }

  bool _isPinValid(String? candidate) {
    final session = _currentSession;
    if (session == null || candidate == null) return false;
    final trimmed = candidate.trim();
    if (trimmed.isEmpty) return false;
    return _constantTimeEquals(trimmed, session.roomPin.trim());
  }

  bool _hasValidSessionCookie(HttpRequest request) {
    final token = _webAuthToken;
    if (token == null || token.isEmpty) return false;
    for (final cookie in request.cookies) {
      if (cookie.name == 'mixtape_session' &&
          _constantTimeEquals(cookie.value, token)) {
        return true;
      }
    }
    return false;
  }

  bool _isHttpRequestAuthorized(
    HttpRequest request, {
    bool allowCookie = true,
  }) {
    if (allowCookie && _hasValidSessionCookie(request)) {
      return true;
    }
    final headerPin = request.headers.value('x-mixtape-pin');
    if (headerPin != null && _isPinValid(headerPin)) {
      return true;
    }
    final queryPin = request.uri.queryParameters['pin'];
    return _isPinValid(queryPin);
  }

  /// Authorizes an HTTP request while sharing the per-IP failed-PIN lockout
  /// bucket with WebSocket handshakes.
  bool _authorizeHttpRequest(
    HttpRequest request,
    String remoteIp, {
    bool allowCookie = true,
    bool jsonErrors = true,
  }) {
    if (_isWindowExceeded(
      _failedPinAttemptsByIp,
      remoteIp,
      _maxFailedPinAttempts,
      _failedPinWindow,
      recordNow: false,
    )) {
      request.response.statusCode = HttpStatus.tooManyRequests;
      if (jsonErrors) {
        request.response.headers.contentType = ContentType.json;
        request.response.write(
          jsonEncode({'error': 'Too many failed attempts'}),
        );
      }
      request.response.close();
      return false;
    }

    if (_isHttpRequestAuthorized(request, allowCookie: allowCookie)) {
      return true;
    }

    _recordFailedPinAttempt(remoteIp);
    request.response.statusCode = HttpStatus.unauthorized;
    if (jsonErrors) {
      request.response.headers.contentType = ContentType.json;
      request.response.write(jsonEncode({'error': 'Unauthorized'}));
    }
    request.response.close();
    return false;
  }

  void _applyBaseSecurityHeaders(HttpResponse response) {
    response.headers.set('X-Content-Type-Options', 'nosniff');
    response.headers.set('Referrer-Policy', 'no-referrer');
  }

  /// Validates browser `Origin` headers on WebSocket upgrade and auth requests
  /// to prevent Cross-Site WebSocket Hijacking (CSWSH).
  bool _isAllowedWebSocketOrigin(HttpRequest request) {
    final origin = request.headers.value('origin');
    // Native clients (non-browser WebSocket.connect) do not send an Origin header.
    if (origin == null || origin.trim().isEmpty) {
      return true;
    }
    final parsed = Uri.tryParse(origin.trim());
    if (parsed == null ||
        (parsed.scheme != 'http' && parsed.scheme != 'https') ||
        parsed.host.isEmpty) {
      return false;
    }

    final boundPort = _server?.port ?? _currentSession?.port ?? 8080;
    final originPort = parsed.hasPort
        ? parsed.port
        : (parsed.scheme == 'https' ? 443 : 80);
    if (originPort != boundPort) {
      return false;
    }

    final allowedHosts = <String>{
      '127.0.0.1',
      'localhost',
      if (_currentSession != null && _currentSession!.hostIp.isNotEmpty)
        _currentSession!.hostIp.toLowerCase(),
    };

    return allowedHosts.contains(parsed.host.toLowerCase());
  }

  bool _isWindowExceeded(
    Map<String, List<DateTime>> buckets,
    String key,
    int maxCount,
    Duration window, {
    bool recordNow = true,
  }) {
    final now = DateTime.now();
    final cutoff = now.subtract(window);
    final entries = buckets.putIfAbsent(key, () => []);
    entries.removeWhere((t) => t.isBefore(cutoff));
    if (entries.length >= maxCount) {
      return true;
    }
    if (recordNow) {
      entries.add(now);
    }
    return false;
  }

  void _recordFailedPinAttempt(String remoteIp) {
    final now = DateTime.now();
    final cutoff = now.subtract(_failedPinWindow);
    final entries = _failedPinAttemptsByIp.putIfAbsent(remoteIp, () => []);
    entries.removeWhere((t) => t.isBefore(cutoff));
    entries.add(now);
  }

  void _emitInbound(MixtapeInboundMessage inbound) {
    if (!_inboundMessageController.isClosed) {
      _inboundMessageController.add(inbound);
    }
  }

  /// Starts the embedded server or connects to the Cloudflare relay.
  Future<MixtapeSession> startServer({
    required String hostIp,
    required String roomPin,
    required String hostNickname,
    int? hostAvatarColor,
    int port = 8080,
    bool isCloud = false,
    String? cloudHostToken,
    MixtapePermissions? initialPermissions,
    int? maxGuests,
    bool lockGuestNicknamesByDefault = false,
    required Future<List<Map<String, dynamic>>> Function(String query)
    onSearchTracks,
    required Future<File?> Function(String trackId) onResolveArtwork,
  }) async {
    await stopServer();
    _isStoppingServer = false;
    _cloudHostToken = cloudHostToken != null && cloudHostToken.trim().isNotEmpty
        ? cloudHostToken.trim()
        : null;
    _onSearchTracks = onSearchTracks;
    _onResolveArtwork = onResolveArtwork;
    _activeMaxGuests = (maxGuests ?? _maxGuests).clamp(1, 64);
    _lockGuestNicknamesByDefault = lockGuestNicknamesByDefault;

    final safeHostNickname = sanitizeNickname(hostNickname);
    final hostParticipant = MixtapeParticipant(
      id: 'host_${_secureHexToken(8)}',
      nickname: safeHostNickname.isEmpty ? 'Host' : safeHostNickname,
      avatarColor: hostAvatarColor ?? 0xFFE05A47,
      isHost: true,
    );

    final hostSecret = 'secret_${_secureHexToken(16)}';
    _webAuthToken = _secureHexToken(24);

    _currentSession = MixtapeSession(
      sessionId: 'session_${_secureHexToken(12)}',
      roomPin: roomPin,
      hostIp: hostIp,
      port: port,
      hostParticipant: hostParticipant,
      participants: [hostParticipant],
      permissions: initialPermissions ?? const MixtapePermissions(),
      hostSecret: hostSecret,
    );

    if (isCloud) {
      await _connectCloudRelay(hostIp: hostIp, roomPin: roomPin);
    } else {
      await _bindLocalHttpServer(port);
    }

    _notifySessionUpdated();
    return _currentSession!;
  }

  /// Connects (or reconnects) the host WebSocket to the Cloud Mixtape relay.
  Future<void> _connectCloudRelay({
    required String hostIp,
    required String roomPin,
    bool isReconnect = false,
  }) async {
    if (_isStoppingServer || _isConnectingCloudRelay) return;
    _isConnectingCloudRelay = true;
    _cloudReconnectTimer?.cancel();
    _cloudReconnectTimer = null;

    try {
      final cloudUri = Uri.parse('wss://$hostIp/ws/$roomPin?role=host');
      final headers = _cloudHostToken != null
          ? <String, dynamic>{'X-Mixtape-Host-Token': _cloudHostToken!}
          : null;
      final socket = await WebSocket.connect(
        cloudUri.toString(),
        headers: headers,
      ).timeout(const Duration(seconds: 10));

      if (_isStoppingServer || _currentSession?.roomPin != roomPin) {
        try {
          await socket.close();
        } catch (_) {}
        return;
      }

      // Close any previous socket before replacing the reference.
      final previous = _cloudRelaySocket;
      _cloudRelaySocket = socket;
      if (previous != null && previous != socket) {
        try {
          unawaited(previous.close());
        } catch (_) {}
      }

      _cloudReconnectAttempts = 0;
      _uploadedCloudArtworkIds.clear();
      _uploadingCloudArtworkIds.clear();

      // Keep the TCP connection alive across NAT/mobile networks while idle
      // without waking hibernated Durable Objects (RFC 6455 control pings).
      socket.pingInterval = const Duration(seconds: 30);

      socket.listen(
        (data) async {
          try {
            final raw = data.toString();
            if (utf8.encode(raw).length > _maxMessageBytes) {
              debugPrint('[MixtapeServer] Dropped oversized cloud relay frame');
              return;
            }
            final message = MixtapeMessage.decode(raw);
            if (message is MixtapeHandshakeMessage) {
              _registerCloudParticipant(message);
              return;
            }
            if (message is MixtapeCatalogSearchRequestMessage) {
              if (_onSearchTracks != null && !_isCloudSearchRateLimited()) {
                final safeQuery = message.query.trim();
                final clampedQuery = safeQuery.length > _maxSearchQueryLength
                    ? safeQuery.substring(0, _maxSearchQueryLength)
                    : safeQuery;
                final results = await _onSearchTracks!(clampedQuery);
                _sendToCloudRelay(
                  MixtapeCatalogSearchResponseMessage(
                    requestId: message.requestId,
                    tracks: results,
                  ).encode(),
                );
              }
              return;
            }
            if (message is MixtapeParticipantLockMessage) {
              // Guests may never lock or unlock nicknames over the relay.
              return;
            }
            _emitInbound(
              MixtapeInboundMessage(
                message: message,
                senderId: null,
                isFromCloudRelay: true,
              ),
            );
          } catch (e) {
            debugPrint(
              '[MixtapeServer] Error handling cloud relay message: $e',
            );
          }
        },
        onDone: () {
          debugPrint(
            '[MixtapeServer] Cloud relay disconnected '
            '(code=${socket.closeCode}, reason=${socket.closeReason})',
          );
          if (_cloudRelaySocket == socket) {
            _cloudRelaySocket = null;
            _scheduleCloudReconnect();
          }
        },
        onError: (err) {
          debugPrint('[MixtapeServer] Cloud relay error: $err');
          if (_cloudRelaySocket == socket) {
            _cloudRelaySocket = null;
            _scheduleCloudReconnect();
          }
        },
      );

      // Sync current session state and cover art to the relay immediately.
      if (_currentSession != null) {
        _sendToCloudRelay(MixtapeSessionSyncMessage(_currentSession!).encode());
        final currentTrackId = _currentSession!.currentTrack?.trackId;
        if (currentTrackId != null && currentTrackId.isNotEmpty) {
          unawaited(uploadArtworkToCloud(currentTrackId));
        }
      }
      debugPrint(
        '[MixtapeServer] ${isReconnect ? 'Reconnected' : 'Connected'} '
        'to Cloudflare relay for room $roomPin',
      );
    } catch (e, stack) {
      debugPrint(
        '[MixtapeServer] Failed to ${isReconnect ? 'reconnect' : 'connect'} '
        'to Cloudflare relay: $e\n$stack',
      );
      if (!isReconnect) {
        rethrow;
      }
      _scheduleCloudReconnect();
    } finally {
      _isConnectingCloudRelay = false;
    }
  }

  /// Schedules an exponential-backoff reconnect for an active Cloud Mixtape
  /// host session whose WebSocket dropped (e.g., network switch, mobile
  /// backgrounding, or relay restart).
  void _scheduleCloudReconnect() {
    final session = _currentSession;
    if (_isStoppingServer || session == null || !session.isCloud) return;
    if (_cloudReconnectTimer?.isActive ?? false) return;

    const backoffSeconds = [1, 2, 4, 8, 15];
    final delaySec =
        backoffSeconds[_cloudReconnectAttempts.clamp(
          0,
          backoffSeconds.length - 1,
        )];
    _cloudReconnectAttempts++;

    debugPrint(
      '[MixtapeServer] Scheduling cloud relay reconnect in ${delaySec}s '
      'for room ${session.roomPin}',
    );
    _cloudReconnectTimer = Timer(Duration(seconds: delaySec), () {
      final active = _currentSession;
      if (_isStoppingServer || active == null || !active.isCloud) return;
      unawaited(
        _connectCloudRelay(
          hostIp: active.hostIp,
          roomPin: active.roomPin,
          isReconnect: true,
        ),
      );
    });
  }

  /// Ensures an active Cloud Mixtape host still has an open relay WebSocket,
  /// reconnecting immediately if iOS/Android closed the socket while suspended.
  Future<bool> ensureCloudRelayAlive() async {
    final session = _currentSession;
    if (_isStoppingServer || session == null || !session.isCloud) return false;
    if (_cloudRelaySocket != null &&
        _cloudRelaySocket!.readyState == WebSocket.open) {
      return true;
    }

    _cloudReconnectTimer?.cancel();
    _cloudReconnectTimer = null;
    _cloudReconnectAttempts = 0;

    await _connectCloudRelay(
      hostIp: session.hostIp,
      roomPin: session.roomPin,
      isReconnect: true,
    );
    return _cloudRelaySocket != null &&
        _cloudRelaySocket!.readyState == WebSocket.open;
  }

  /// Sends a text frame over the Cloud Mixtape relay with size validation so
  /// oversized payloads can never trigger a Cloudflare 1009 disconnect.
  void _sendToCloudRelay(String payload) {
    final socket = _cloudRelaySocket;
    if (socket == null || socket.readyState != WebSocket.open) return;

    if (utf8.encode(payload).length > _maxCloudFrameBytes) {
      debugPrint(
        '[MixtapeServer] Skipped oversized cloud relay frame '
        '(${payload.length} chars)',
      );
      return;
    }

    try {
      socket.add(payload);
    } catch (e) {
      debugPrint('[MixtapeServer] Cloud relay send error: $e');
      if (_cloudRelaySocket == socket) {
        _cloudRelaySocket = null;
        _scheduleCloudReconnect();
      }
    }
  }

  Future<void> _bindLocalHttpServer(int port) async {
    try {
      _server = await HttpServer.bind(InternetAddress.anyIPv4, port);
      debugPrint('[MixtapeServer] Bound to port ${_server!.port}');

      _server!.listen((HttpRequest request) {
        _handleHttpRequest(request).catchError((err, stack) {
          debugPrint('[MixtapeServer] Request error: $err');
          try {
            request.response
              ..statusCode = HttpStatus.internalServerError
              ..close();
          } catch (_) {}
        });
      });
    } catch (e, stack) {
      debugPrint('[MixtapeServer] Failed to bind server: $e\n$stack');
      rethrow;
    }
  }

  /// Verifies that the local Wi-Fi HTTP/WebSocket server is still listening
  /// after an app suspend/resume cycle (for example, after iOS reclaims an idle
  /// listening socket) and re-binds it if needed while preserving the active
  /// session, PIN, and web auth token.
  ///
  /// Returns `true` if the server was re-bound or the host IP changed.
  Future<bool> ensureLocalServerAlive({String? refreshedHostIp}) async {
    final session = _currentSession;
    if (session == null || session.isCloud) return false;

    var changed = false;
    final cleanIp = refreshedHostIp?.trim();
    if (cleanIp != null && cleanIp.isNotEmpty && cleanIp != session.hostIp) {
      _currentSession = session.copyWith(hostIp: cleanIp);
      changed = true;
    }

    var isReachable = false;
    if (_server != null) {
      Socket? probe;
      try {
        probe = await Socket.connect(
          InternetAddress.loopbackIPv4,
          session.port,
          timeout: const Duration(milliseconds: 500),
        );
        isReachable = true;
      } catch (_) {
        isReachable = false;
      } finally {
        probe?.destroy();
      }
    }

    if (!isReachable) {
      debugPrint(
        '[MixtapeServer] Local server unreachable on port ${session.port}; re-binding...',
      );
      try {
        await _server?.close(force: true);
      } catch (_) {}
      _server = null;
      await _bindLocalHttpServer(session.port);
      changed = true;
    }

    if (changed) {
      broadcastSessionSync();
      _notifySessionUpdated();
    }
    return changed;
  }

  /// Closes only the underlying [HttpServer] without ending the session,
  /// simulating OS socket reclamation during background suspension in tests.
  @visibleForTesting
  Future<void> closeHttpServerOnlyForTesting() async {
    try {
      await _server?.close(force: true);
    } catch (_) {}
    _server = null;
  }

  /// Handles incoming HTTP and WebSocket upgrade requests.
  Future<void> _handleHttpRequest(HttpRequest request) async {
    final path = request.uri.path;
    final remoteIp = request.connectionInfo?.remoteAddress.address ?? 'unknown';
    _applyBaseSecurityHeaders(request.response);

    // 1. WebSocket endpoint for real-time collaboration
    if (path == '/ws') {
      if (!_isAllowedWebSocketOrigin(request)) {
        request.response
          ..statusCode = HttpStatus.forbidden
          ..write('Forbidden origin')
          ..close();
        return;
      }
      if (_clients.length + _pendingSockets.length >= _activeMaxGuests + 8) {
        request.response
          ..statusCode = HttpStatus.serviceUnavailable
          ..write('Server busy')
          ..close();
        return;
      }
      if (WebSocketTransformer.isUpgradeRequest(request)) {
        try {
          final socket = await WebSocketTransformer.upgrade(request);
          _handleClientSocket(socket, remoteIp: remoteIp);
        } catch (e) {
          debugPrint('[MixtapeServer] Error upgrading websocket: $e');
        }
      } else {
        request.response
          ..statusCode = HttpStatus.badRequest
          ..write('Expected WebSocket upgrade')
          ..close();
      }
      return;
    }

    // 2. Web Companion Session Cookie Exchange (avoids keeping PIN in URLs)
    if (path == '/api/v1/auth' && request.method == 'POST') {
      if (!_isAllowedWebSocketOrigin(request)) {
        request.response
          ..statusCode = HttpStatus.forbidden
          ..close();
        return;
      }
      if (!_authorizeHttpRequest(request, remoteIp, allowCookie: false)) {
        return;
      }
      final token = _webAuthToken;
      if (token != null && token.isNotEmpty) {
        request.response.headers.add(
          'Set-Cookie',
          'mixtape_session=$token; HttpOnly; SameSite=Strict; Path=/',
        );
      }
      request.response
        ..statusCode = HttpStatus.noContent
        ..close();
      return;
    }

    // 3. Track Search API (requires valid session cookie or room PIN)
    if (path == '/api/v1/tracks' && request.method == 'GET') {
      if (!_authorizeHttpRequest(request, remoteIp)) {
        return;
      }
      if (_isWindowExceeded(
        _searchRequestsByIp,
        remoteIp,
        _maxHttpSearchesPerWindow,
        _rateLimitWindow,
      )) {
        request.response
          ..statusCode = HttpStatus.tooManyRequests
          ..headers.contentType = ContentType.json
          ..write(jsonEncode({'error': 'Too many requests'}))
          ..close();
        return;
      }

      final rawQuery = (request.uri.queryParameters['q'] ?? '').trim();
      final query = rawQuery.length > _maxSearchQueryLength
          ? rawQuery.substring(0, _maxSearchQueryLength)
          : rawQuery;
      try {
        final results = _onSearchTracks != null
            ? await _onSearchTracks!(query)
            : <Map<String, dynamic>>[];
        request.response
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(results))
          ..close();
      } catch (e) {
        debugPrint('[MixtapeServer] Track search error: $e');
        request.response
          ..statusCode = HttpStatus.internalServerError
          ..headers.contentType = ContentType.json
          ..write(jsonEncode({'error': 'Search failed'}))
          ..close();
      }
      return;
    }

    // 4. Artwork image streaming endpoint (requires valid session cookie or PIN)
    if (path.startsWith('/api/v1/artworks/') && request.method == 'GET') {
      if (!_authorizeHttpRequest(request, remoteIp, jsonErrors: false)) {
        return;
      }
      final rawTrackId = path.replaceFirst('/api/v1/artworks/', '');
      String trackId;
      try {
        trackId = Uri.decodeComponent(rawTrackId);
      } catch (_) {
        request.response
          ..statusCode = HttpStatus.badRequest
          ..close();
        return;
      }
      if (trackId.isEmpty || trackId.length > _maxTrackIdLength) {
        request.response
          ..statusCode = HttpStatus.badRequest
          ..close();
        return;
      }
      try {
        final file = _onResolveArtwork != null
            ? await _onResolveArtwork!(trackId)
            : null;
        if (file != null && await file.exists()) {
          request.response.headers.contentType = ContentType('image', 'jpeg');
          request.response.headers.set('Cache-Control', 'private, max-age=300');
          await request.response.addStream(file.openRead());
          await request.response.close();
          return;
        }
      } catch (e) {
        debugPrint('[MixtapeServer] Artwork streaming error: $e');
      }
      request.response
        ..statusCode = HttpStatus.notFound
        ..close();
      return;
    }

    // 5. App brand SVG icon for the web companion header and favicon
    if (path == '/icon.svg' && request.method == 'GET') {
      final svg = await _loadAppIconSvg();
      if (svg != null) {
        request.response
          ..headers.contentType = ContentType(
            'image',
            'svg+xml',
            charset: 'utf-8',
          )
          ..headers.set('Cache-Control', 'public, max-age=3600')
          ..headers.set('Content-Security-Policy', 'sandbox')
          ..write(svg)
          ..close();
        return;
      }
      request.response
        ..statusCode = HttpStatus.notFound
        ..close();
      return;
    }

    // 6. Web Companion Page (Allows browser guests to search & queue)
    if (path == '/' || path == '/index.html') {
      request.response
        ..headers.contentType = ContentType.html
        ..headers.set('Cache-Control', 'no-store')
        ..headers.set('X-Frame-Options', 'DENY')
        ..headers.set(
          'Content-Security-Policy',
          "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; connect-src 'self' ws: wss:; frame-ancestors 'none'; base-uri 'none'; form-action 'self'",
        )
        ..write(_buildWebCompanionHtml())
        ..close();
      return;
    }

    request.response
      ..statusCode = HttpStatus.notFound
      ..close();
  }

  /// Handles an individual connected guest WebSocket.
  void _handleClientSocket(WebSocket socket, {required String remoteIp}) {
    // Detect dead LAN sockets and prune disconnected participants promptly.
    socket.pingInterval = const Duration(seconds: 30);
    String? authenticatedParticipantId;
    final messageTimestamps = <DateTime>[];
    _pendingSockets.add(socket);

    final handshakeTimer = Timer(_handshakeTimeout, () {
      if (authenticatedParticipantId == null) {
        _pendingSockets.remove(socket);
        try {
          socket.add(
            const MixtapeErrorMessage(
              code: 'UNAUTHORIZED',
              message: 'Authentication timed out.',
            ).encode(),
          );
          socket.close(WebSocketStatus.policyViolation);
        } catch (_) {}
      }
    });

    socket.listen(
      (data) async {
        try {
          final raw = data.toString();
          if (utf8.encode(raw).length > _maxMessageBytes) {
            socket.add(
              const MixtapeErrorMessage(
                code: 'PAYLOAD_TOO_LARGE',
                message: 'Message exceeds maximum allowed size.',
              ).encode(),
            );
            return;
          }

          final now = DateTime.now();
          final cutoff = now.subtract(_rateLimitWindow);
          messageTimestamps.removeWhere((t) => t.isBefore(cutoff));
          if (messageTimestamps.length >= _maxWsMessagesPerWindow) {
            socket.add(
              const MixtapeErrorMessage(
                code: 'RATE_LIMITED',
                message: 'Too many requests. Please slow down.',
              ).encode(),
            );
            return;
          }
          messageTimestamps.add(now);

          final message = MixtapeMessage.decode(raw);

          // Enforce mandatory authentication before processing any other message
          if (authenticatedParticipantId == null) {
            if (message is! MixtapeHandshakeMessage) {
              socket.add(
                const MixtapeErrorMessage(
                  code: 'UNAUTHORIZED',
                  message: 'Authentication required.',
                ).encode(),
              );
              await socket.close(WebSocketStatus.policyViolation);
              return;
            }

            if (_isWindowExceeded(
              _failedPinAttemptsByIp,
              remoteIp,
              _maxFailedPinAttempts,
              _failedPinWindow,
              recordNow: false,
            )) {
              socket.add(
                const MixtapeErrorMessage(
                  code: 'RATE_LIMITED',
                  message: 'Too many failed PIN attempts. Try again later.',
                ).encode(),
              );
              await socket.close(WebSocketStatus.policyViolation);
              return;
            }

            if (!_isPinValid(message.roomPin)) {
              _recordFailedPinAttempt(remoteIp);
              socket.add(
                const MixtapeErrorMessage(
                  code: 'INVALID_PIN',
                  message: 'The room PIN is incorrect.',
                ).encode(),
              );
              await socket.close(WebSocketStatus.policyViolation);
              return;
            }

            if (_clients.length >= _activeMaxGuests) {
              socket.add(
                const MixtapeErrorMessage(
                  code: 'ROOM_FULL',
                  message: 'This Mixtape session is full.',
                ).encode(),
              );
              await socket.close(WebSocketStatus.policyViolation);
              return;
            }

            final requestedId = message.participant.id.trim();
            final session = _currentSession!;
            final idCollision =
                requestedId.isEmpty ||
                requestedId.length > _maxParticipantIdLength ||
                requestedId == session.hostParticipant.id ||
                _clients.containsKey(requestedId) ||
                session.participants.any((p) => p.id == requestedId);
            if (idCollision) {
              socket.add(
                const MixtapeErrorMessage(
                  code: 'INVALID_PARTICIPANT',
                  message: 'Invalid or duplicate participant ID.',
                ).encode(),
              );
              await socket.close(WebSocketStatus.policyViolation);
              return;
            }

            handshakeTimer.cancel();
            _pendingSockets.remove(socket);
            authenticatedParticipantId = requestedId;
            _clients[requestedId] = socket;

            var nickname = sanitizeNickname(message.participant.nickname);
            if (nickname.isEmpty ||
                nickname == 'Guest' ||
                nickname == 'Web Guest' ||
                nickname == 'Anonymous Listener') {
              nickname = NatoPhoneticAlphabet.assignNextName(
                session.participants.map((p) => p.nickname),
              );
            }
            final participantToUse = message.participant.copyWith(
              id: requestedId,
              nickname: nickname,
              isHost: false,
              isNameLocked: _lockGuestNicknamesByDefault,
            );
            _currentSession = session.copyWith(
              participants: [...session.participants, participantToUse],
            );

            // Immediately send full state sync to this new client
            socket.add(MixtapeSessionSyncMessage(_currentSession!).encode());

            // Broadcast updated participant list to everyone
            broadcastSessionSync();
            _notifySessionUpdated();
            return;
          }

          // Ignore redundant handshakes after authentication
          if (message is MixtapeHandshakeMessage) {
            return;
          }

          // Guests may never lock or unlock nicknames
          if (message is MixtapeParticipantLockMessage) {
            return;
          }

          if (message is MixtapeCatalogSearchRequestMessage) {
            if (_onSearchTracks != null) {
              final rawQuery = message.query.trim();
              final query = rawQuery.length > _maxSearchQueryLength
                  ? rawQuery.substring(0, _maxSearchQueryLength)
                  : rawQuery;
              try {
                final results = await _onSearchTracks!(query);
                socket.add(
                  MixtapeCatalogSearchResponseMessage(
                    requestId: message.requestId,
                    tracks: results,
                  ).encode(),
                );
              } catch (e) {
                debugPrint('[MixtapeServer] Search error for guest: $e');
                socket.add(
                  MixtapeCatalogSearchResponseMessage(
                    requestId: message.requestId,
                    tracks: const [],
                  ).encode(),
                );
              }
            }
            return;
          }

          // Forward authenticated guest message stamped with socket-bound ID
          _emitInbound(
            MixtapeInboundMessage(
              message: message,
              senderId: authenticatedParticipantId,
            ),
          );
        } catch (e) {
          debugPrint('[MixtapeServer] Error handling message: $e');
        }
      },
      onDone: () {
        handshakeTimer.cancel();
        _pendingSockets.remove(socket);
        if (authenticatedParticipantId != null) {
          _clients.remove(authenticatedParticipantId);
          if (_currentSession != null) {
            _currentSession = _currentSession!.copyWith(
              participants: _currentSession!.participants
                  .where((p) => p.id != authenticatedParticipantId)
                  .toList(),
            );
            broadcastSessionSync();
            _notifySessionUpdated();
          }
        }
      },
      onError: (err) {
        debugPrint('[MixtapeServer] Socket error: $err');
      },
    );
  }

  /// Broadcasts full session state to all connected guests.
  void broadcastSessionSync() {
    if (_currentSession == null) return;
    final message = MixtapeSessionSyncMessage(_currentSession!).encode();
    for (final client in _clients.values) {
      if (client.readyState == WebSocket.open) {
        client.add(message);
      }
    }
    _sendToCloudRelay(message);
  }

  /// Broadcasts playback tick updates.
  void broadcastPlaybackTick({
    required bool isPlaying,
    required int positionMs,
    required int durationMs,
    String? currentTrackId,
  }) {
    if (_currentSession == null) return;
    _currentSession = _currentSession!.copyWith(
      isPlaying: isPlaying,
      positionMs: positionMs,
      durationMs: durationMs,
    );

    final msg = MixtapePlaybackStateMessage(
      isPlaying: isPlaying,
      positionMs: positionMs,
      durationMs: durationMs,
      currentTrackId: currentTrackId,
    ).encode();

    for (final client in _clients.values) {
      if (client.readyState == WebSocket.open) {
        client.add(msg);
      }
    }
    _sendToCloudRelay(msg);
  }

  /// Uploads cover art to the Cloudflare relay cache so remote guests can display it.
  ///
  /// Deduplicates per track ID for the lifetime of the active relay connection
  /// and compresses oversized artwork so WebSocket frames never exceed
  /// Cloudflare's 1 MiB message limit.
  Future<void> uploadArtworkToCloud(String trackId) async {
    if (_uploadedCloudArtworkIds.contains(trackId) ||
        _uploadingCloudArtworkIds.contains(trackId)) {
      return;
    }
    if (_cloudRelaySocket == null ||
        _cloudRelaySocket!.readyState != WebSocket.open ||
        _onResolveArtwork == null) {
      return;
    }

    _uploadingCloudArtworkIds.add(trackId);
    try {
      final file = await _onResolveArtwork!(trackId);
      if (file == null || !await file.exists()) {
        return;
      }

      Uint8List bytes = await file.readAsBytes();
      if (bytes.isEmpty) return;

      if (bytes.length > _maxRawCloudArtworkBytes) {
        final compressed = await compute(_compressArtworkForCloud, bytes);
        if (compressed == null || compressed.isEmpty) {
          _uploadedCloudArtworkIds.add(trackId);
          return;
        }
        bytes = compressed;
      }

      if (bytes.length > _maxFinalCloudArtworkBytes) {
        debugPrint(
          '[MixtapeServer] Skipped cloud artwork upload for $trackId '
          '(${bytes.length} bytes exceeds safe WebSocket frame size)',
        );
        _uploadedCloudArtworkIds.add(trackId);
        return;
      }

      final base64String = base64Encode(bytes);
      _sendToCloudRelay(
        jsonEncode({
          'type': 'artwork_upload',
          'trackId': trackId,
          'base64': base64String,
        }),
      );
      _uploadedCloudArtworkIds.add(trackId);
    } catch (e) {
      debugPrint('[MixtapeServer] Error uploading artwork to cloud relay: $e');
    } finally {
      _uploadingCloudArtworkIds.remove(trackId);
    }
  }

  /// Updates host's current session and syncs to all clients.
  void updateSessionState(MixtapeSession session) {
    _currentSession = session;
    broadcastSessionSync();
    _notifySessionUpdated();
  }

  /// Updates current track and queue.
  void updateQueueAndTrack({
    MixtapeQueueItem? currentTrack,
    required List<MixtapeQueueItem> queue,
    required bool isPlaying,
  }) {
    if (_currentSession == null) return;
    _currentSession = _currentSession!.copyWith(
      currentTrack: currentTrack,
      queue: queue,
      isPlaying: isPlaying,
    );
    broadcastSessionSync();
    _notifySessionUpdated();
  }

  /// Kicks a participant and closes their socket.
  void kickParticipant(String participantId) {
    final socket = _clients.remove(participantId);
    if (socket != null) {
      socket.add(
        MixtapeKickUserMessage(targetParticipantId: participantId).encode(),
      );
      socket.close();
    }
    if (_currentSession != null) {
      _currentSession = _currentSession!.copyWith(
        participants: _currentSession!.participants
            .where((p) => p.id != participantId)
            .toList(),
      );
      broadcastSessionSync();
      _notifySessionUpdated();
    }
  }

  /// Renames a participant in the active session.
  ///
  /// Guests may only rename themselves and only if their name is not locked.
  /// Hosts may rename any participant regardless of lock status.
  void renameParticipant({
    required String participantId,
    required String newNickname,
    required String requesterId,
  }) {
    if (_currentSession == null) return;
    final trimmed = sanitizeNickname(newNickname);
    if (trimmed.isEmpty) return;

    final target = _currentSession!.participants
        .where((p) => p.id == participantId)
        .firstOrNull;
    if (target == null) return;

    final isHostRequest = requesterId == _currentSession!.hostParticipant.id;
    final isSelfRequest = requesterId == participantId;

    if (!isHostRequest && (!isSelfRequest || target.isHost)) return;

    if (!isHostRequest && target.isNameLocked) {
      final clientSocket = _clients[requesterId];
      clientSocket?.add(
        const MixtapeErrorMessage(
          code: 'NAME_LOCKED',
          message: 'Your name has been locked by the host.',
        ).encode(),
      );
      return;
    }

    final updatedParticipants = _currentSession!.participants.map((p) {
      if (p.id == participantId) {
        return p.copyWith(nickname: trimmed);
      }
      return p;
    }).toList();

    // Also update any queued tracks submitted by this participant
    final updatedQueue = _currentSession!.queue.map((item) {
      if (item.queuedBy.id == participantId) {
        return item.copyWith(
          queuedBy: item.queuedBy.copyWith(nickname: trimmed),
        );
      }
      return item;
    }).toList();

    updateSessionState(
      _currentSession!.copyWith(
        participants: updatedParticipants,
        queue: updatedQueue,
      ),
    );
  }

  /// Locks or unlocks a participant's nickname from editing (host only).
  void setParticipantNameLock({
    required String participantId,
    required bool isLocked,
  }) {
    if (_currentSession == null) return;
    final updatedParticipants = _currentSession!.participants.map((p) {
      if (p.id == participantId && !p.isHost) {
        return p.copyWith(isNameLocked: isLocked);
      }
      return p;
    }).toList();

    updateSessionState(
      _currentSession!.copyWith(participants: updatedParticipants),
    );
  }

  bool _isCloudSearchRateLimited() {
    final now = DateTime.now();
    final cutoff = now.subtract(_rateLimitWindow);
    _cloudSearchTimestamps.removeWhere((t) => t.isBefore(cutoff));
    if (_cloudSearchTimestamps.length >= _maxCloudSearchesPerWindow) {
      return true;
    }
    _cloudSearchTimestamps.add(now);
    return false;
  }

  void _registerCloudParticipant(MixtapeHandshakeMessage message) {
    final session = _currentSession;
    if (session == null) return;

    final participantId = message.participant.id.trim();
    if (participantId.isEmpty ||
        participantId.length > _maxParticipantIdLength ||
        participantId == session.hostParticipant.id ||
        participantId.toLowerCase().startsWith('host_')) {
      return;
    }

    final existingIndex = session.participants.indexWhere(
      (p) => p.id == participantId,
    );
    if (existingIndex == -1) {
      if (session.participants.length >= _activeMaxGuests + 1) return;
      var nickname = sanitizeNickname(message.participant.nickname);
      if (nickname.isEmpty ||
          nickname == 'Guest' ||
          nickname == 'Web Guest' ||
          nickname == 'Anonymous Listener') {
        nickname = NatoPhoneticAlphabet.assignNextName(
          session.participants.map((p) => p.nickname),
        );
      }
      final participantToUse = message.participant.copyWith(
        id: participantId,
        nickname: nickname,
        isHost: false,
        isNameLocked: _lockGuestNicknamesByDefault,
      );
      _currentSession = session.copyWith(
        participants: [...session.participants, participantToUse],
      );
      broadcastSessionSync();
      _notifySessionUpdated();
    } else {
      // Re-sync state when an existing guest reconnects, throttled to prevent
      // handshake broadcast amplification.
      final now = DateTime.now();
      final lastSent = _cloudResyncLastSent[participantId];
      if (lastSent != null && now.difference(lastSent) < _cloudResyncCooldown) {
        return;
      }
      _cloudResyncLastSent[participantId] = now;
      broadcastSessionSync();
    }
  }

  /// Stops server and closes all sockets.
  Future<void> stopServer() async {
    _isStoppingServer = true;
    _cloudHostToken = null;
    _cloudReconnectTimer?.cancel();
    _cloudReconnectTimer = null;
    _cloudReconnectAttempts = 0;
    _uploadedCloudArtworkIds.clear();
    _uploadingCloudArtworkIds.clear();
    _cloudResyncLastSent.clear();
    _cloudSearchTimestamps.clear();

    for (final client in _clients.values) {
      try {
        client.add(const MixtapeSessionEndedMessage().encode());
        await client.close();
      } catch (_) {}
    }
    _clients.clear();

    for (final pending in _pendingSockets.toList()) {
      try {
        await pending.close();
      } catch (_) {}
    }
    _pendingSockets.clear();
    _failedPinAttemptsByIp.clear();
    _searchRequestsByIp.clear();

    if (_cloudRelaySocket != null) {
      try {
        _cloudRelaySocket!.add(
          const MixtapeSessionEndedMessage(
            reason: 'Host stopped the Mixtape session.',
          ).encode(),
        );
        await _cloudRelaySocket!.close();
      } catch (_) {}
      _cloudRelaySocket = null;
    }

    if (_server != null) {
      try {
        await _server!.close(force: true);
        debugPrint('[MixtapeServer] Server closed');
      } catch (e) {
        debugPrint('[MixtapeServer] Error closing server: $e');
      } finally {
        _server = null;
      }
    }

    _onSearchTracks = null;
    _onResolveArtwork = null;
    _currentSession = null;
    _webAuthToken = null;
  }

  void _notifySessionUpdated() {
    if (_currentSession != null && !_sessionStreamController.isClosed) {
      _sessionStreamController.add(_currentSession!);
    }
  }

  void dispose() {
    stopServer();
    _sessionStreamController.close();
    _inboundMessageController.close();
  }

  /// Loads and caches the bundled Ember SVG icon for the web companion.
  Future<String?> _loadAppIconSvg() async {
    if (_cachedIconSvg != null) return _cachedIconSvg;
    try {
      _cachedIconSvg = await rootBundle.loadString(AppAssets.appIcon);
      return _cachedIconSvg;
    } catch (e) {
      debugPrint('[MixtapeServer] Failed to load app icon SVG: $e');
      return null;
    }
  }

  /// Serves the browser web companion app without embedding the room PIN.
  String _buildWebCompanionHtml() => _webCompanionHtmlTemplate;

  static const String _webCompanionHtmlTemplate = r'''<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Ember Mixtape</title>
  <link rel="icon" type="image/svg+xml" href="/icon.svg">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
    body { background: #121214; color: #f0f0f0; padding: 16px 16px 40px; max-width: 540px; margin: 0 auto; }
    header { text-align: center; margin-bottom: 18px; }
    h1 { color: #E05A47; font-size: 24px; font-weight: 700; display: flex; align-items: center; justify-content: center; gap: 8px; }
    .brand-icon { height: 28px; width: auto; display: block; flex-shrink: 0; }
    .badge { background: #26262a; padding: 4px 12px; border-radius: 12px; font-size: 12px; color: #aaa; display: inline-flex; align-items: center; gap: 6px; margin-top: 6px; }
    .status-dot { width: 8px; height: 8px; border-radius: 50%; background: #4caf50; display: inline-block; }
    .status-dot.disconnected { background: #e57373; }
    .card { background: #1c1c20; border-radius: 16px; padding: 16px; margin-bottom: 14px; border: 1px solid #2a2a30; }
    .section-header { display: flex; align-items: center; justify-content: space-between; gap: 8px; margin-bottom: 10px; }
    .section-label { font-size: 12px; color: #888; text-transform: uppercase; letter-spacing: 0.8px; font-weight: 700; }
    .section-meta { font-size: 11px; color: #E05A47; background: rgba(224, 90, 71, 0.14); padding: 3px 8px; border-radius: 999px; font-weight: 600; }
    .now-playing { display: flex; align-items: center; gap: 12px; }
    .art-box { width: 48px; height: 48px; border-radius: 8px; background: #2c2c32; display: flex; align-items: center; justify-content: center; font-size: 20px; overflow: hidden; flex-shrink: 0; position: relative; }
    .art-box.sm { width: 40px; height: 40px; font-size: 16px; }
    .art-box img { width: 100%; height: 100%; object-fit: cover; display: block; }
    .track-meta { min-width: 0; flex: 1; }
    .title { font-weight: 600; font-size: 14px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
    .artist { font-size: 12px; color: #9a9aa2; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; margin-top: 2px; }
    .added-by { font-size: 11px; color: #E05A47; margin-left: 4px; font-weight: 600; }
    .tabs { display: grid; grid-template-columns: 1fr 1fr; gap: 6px; background: #1c1c20; padding: 4px; border-radius: 14px; border: 1px solid #2a2a30; margin-bottom: 14px; }
    .tab-btn { background: transparent; border: none; color: #aaa; padding: 10px 12px; border-radius: 10px; font-size: 14px; font-weight: 600; cursor: pointer; display: flex; align-items: center; justify-content: center; gap: 6px; transition: background 0.15s, color 0.15s; }
    .tab-btn.active { background: #E05A47; color: #fff; }
    .tab-pill { background: rgba(255,255,255,0.14); padding: 1px 7px; border-radius: 999px; font-size: 12px; font-weight: 700; }
    .tab-btn.active .tab-pill { background: rgba(0,0,0,0.22); }
    .tab-panel { display: none; }
    .tab-panel.active { display: block; }
    input[type="text"] { width: 100%; padding: 12px 14px; border-radius: 12px; border: 1px solid #333; background: #18181c; color: #fff; font-size: 15px; margin-bottom: 10px; outline: none; }
    input[type="text"]:focus { border-color: #E05A47; }
    input[type="text"]:disabled { opacity: 0.65; cursor: not-allowed; }
    .search-wrap { position: relative; }
    .btn-clear { position: absolute; right: 10px; top: 10px; background: #2c2c32; color: #ccc; border: none; width: 26px; height: 26px; border-radius: 50%; cursor: pointer; font-size: 14px; display: none; align-items: center; justify-content: center; }
    .btn-clear.visible { display: flex; }
    .notice { background: rgba(224, 90, 71, 0.12); border: 1px solid rgba(224, 90, 71, 0.35); color: #f2a195; border-radius: 12px; padding: 10px 12px; font-size: 13px; margin-bottom: 12px; display: none; }
    .host-notice { background: rgba(224, 90, 71, 0.14); border: 1px solid rgba(224, 90, 71, 0.45); color: #f6c4bc; border-radius: 12px; padding: 10px 12px; font-size: 13px; margin-bottom: 14px; display: none; align-items: center; justify-content: space-between; gap: 10px; line-height: 1.35; }
    .host-notice.visible { display: flex; }
    .host-notice-close { background: transparent; border: none; color: #f6c4bc; font-size: 18px; line-height: 1; cursor: pointer; padding: 2px 4px; flex-shrink: 0; opacity: 0.8; }
    .host-notice-close:hover { opacity: 1; }
    .track-item { display: flex; align-items: center; gap: 10px; padding: 10px 6px; border-bottom: 1px solid #26262c; border-radius: 10px; transition: background 0.15s, opacity 0.15s; }
    .track-item:last-child { border-bottom: none; }
    .track-item.dragging { opacity: 0.45; background: #26262e; }
    .track-item.drag-over { border-top: 2px solid #E05A47; background: rgba(224, 90, 71, 0.08); }
    .pos-num { width: 22px; text-align: center; font-size: 12px; font-weight: 700; color: #7a7a85; flex-shrink: 0; }
    .drag-handle { color: #7a7a85; cursor: grab; padding: 6px 4px; font-size: 16px; user-select: none; touch-action: none; flex-shrink: 0; line-height: 1; }
    .drag-handle:active { cursor: grabbing; color: #E05A47; }
    .actions { display: flex; align-items: center; gap: 6px; flex-shrink: 0; }
    .btn-icon { background: #26262c; color: #e5e5ea; border: 1px solid #34343c; width: 32px; height: 32px; border-radius: 8px; font-size: 14px; cursor: pointer; display: inline-flex; align-items: center; justify-content: center; }
    .btn-icon:hover:not(:disabled) { border-color: #E05A47; color: #fff; }
    .btn-icon:active:not(:disabled) { transform: scale(0.92); }
    .btn-icon:disabled { opacity: 0.3; cursor: not-allowed; }
    .btn-icon.danger { color: #ef5350; }
    .btn-add { background: #E05A47; color: #fff; border: none; height: 34px; min-width: 34px; padding: 0 10px; border-radius: 999px; font-size: 18px; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; justify-content: center; }
    .btn-add.secondary { background: #282830; color: #f0f0f0; border: 1px solid #3a3a44; font-size: 12px; font-weight: 600; }
    .btn-add:active { transform: scale(0.94); }
    .btn-link { width: 100%; margin-top: 10px; padding: 10px; border-radius: 10px; border: 1px solid #32323a; background: #24242a; color: #f0f0f0; font-size: 13px; font-weight: 600; cursor: pointer; }
    .btn-link:hover { border-color: #E05A47; }
    .empty-state { text-align: center; padding: 20px 12px; color: #888; font-size: 13px; }
    .agpl-footer { text-align: center; margin-top: 20px; padding-top: 12px; border-top: 1px solid #24242a; color: #7a7a85; font-size: 11px; line-height: 1.5; }
    .agpl-footer a { color: #E05A47; text-decoration: none; font-weight: 600; }
    .agpl-footer a:hover { text-decoration: underline; }
    .toast { position: fixed; bottom: 20px; left: 50%; transform: translateX(-50%); background: #2e7d32; color: #fff; padding: 10px 20px; border-radius: 20px; font-size: 14px; opacity: 0; transition: opacity 0.25s; pointer-events: none; z-index: 100; max-width: 90vw; text-align: center; }
  </style>
</head>
<body>
  <header>
    <h1><img class="brand-icon" src="/icon.svg" alt="">Ember Mixtape</h1>
    <div class="badge" id="status-badge">
      <span class="status-dot" id="status-dot"></span>
      <span id="status-text">Connecting to Host...</span>
    </div>
  </header>

  <div class="card" id="pin-gate" style="display:none;">
    <div class="section-header">
      <div class="section-label">Enter Room PIN</div>
    </div>
    <p style="font-size:13px; color:#aaa; margin-bottom:12px;">Enter the 4-digit PIN displayed on the host device to join this Mixtape.</p>
    <form id="pin-form" style="display:flex; gap:8px; align-items:stretch;">
      <input type="text" id="pin-input" inputmode="numeric" maxlength="8" placeholder="Room PIN" aria-label="Room PIN" autocomplete="one-time-code" style="margin-bottom:0; flex:1; letter-spacing:3px; text-align:center; font-weight:700;">
      <button type="submit" class="btn-add" style="border-radius:12px; height:auto; padding:0 18px; font-size:14px;">Join</button>
    </form>
    <div id="pin-error" style="display:none; color:#ef5350; font-size:12px; margin-top:8px;"></div>
  </div>

  <div id="session-ui">
  <div class="card">
    <div class="section-header">
      <div class="section-label">Now Playing</div>
      <span class="section-meta" id="np-status" style="display:none;">Playing</span>
    </div>
    <div class="now-playing">
      <div class="art-box" id="np-art">🎵</div>
      <div class="track-meta">
        <div class="title" id="np-title">Listening...</div>
        <div class="artist" id="np-artist">Mixtape Session</div>
      </div>
    </div>
  </div>

  <div id="host-notice" class="host-notice" role="status" aria-live="polite">
    <span id="host-notice-text"></span>
    <button type="button" id="host-notice-dismiss" class="host-notice-close" aria-label="Dismiss notification">×</button>
  </div>

  <div class="tabs" role="tablist" aria-label="Mixtape views">
    <button type="button" class="tab-btn active" id="tab-add" role="tab" aria-selected="true" aria-controls="panel-add">
      Search &amp; Add
    </button>
    <button type="button" class="tab-btn" id="tab-queue" role="tab" aria-selected="false" aria-controls="panel-queue">
      Queue <span class="tab-pill" id="tab-queue-count">0</span>
    </button>
  </div>

  <section id="panel-add" class="tab-panel active" role="tabpanel" aria-labelledby="tab-add">
    <input type="text" id="nickname" maxlength="32" placeholder="Your Nickname (defaults to NATO letter)" aria-label="Your Nickname" value="">
    <div id="lock-badge" style="display:none; font-size:12px; color:#E05A47; margin-top:-6px; margin-bottom:10px;">🔒 Nickname locked by host</div>

    <div id="submissions-disabled" class="notice">Host has paused guest track submissions.</div>

    <div class="search-wrap">
      <input type="text" id="search" maxlength="128" placeholder="Search host's music..." aria-label="Search host's music">
      <button type="button" id="search-clear" class="btn-clear" aria-label="Clear search">×</button>
    </div>

    <div id="results"></div>

    <div class="card" id="preview-queue-card">
      <div class="section-header">
        <div class="section-label">Up Next (<span id="preview-queue-count">0</span>)</div>
        <span class="section-meta" id="preview-reorder-badge" style="display:none;">Reorderable</span>
      </div>
      <div id="preview-queue-items"></div>
      <button type="button" class="btn-link" id="view-full-queue-btn" style="display:none;">View entire queue</button>
    </div>
  </section>

  <section id="panel-queue" class="tab-panel" role="tabpanel" aria-labelledby="tab-queue">
    <div class="card" id="full-queue-card">
      <div class="section-header">
        <div class="section-label">Full Queue (<span id="full-queue-count">0</span>)</div>
        <span class="section-meta" id="full-reorder-badge" style="display:none;">Drag or use arrows</span>
      </div>
      <div id="full-queue-items"></div>
    </div>
  </section>
  </div>

  <footer class="agpl-footer" role="contentinfo">
    Ember Audio &middot; Free software licensed under
    <a href="https://github.com/Morning-Light-Development-LLC/ember_audio/blob/main/LICENSE.md" target="_blank" rel="noopener noreferrer">GNU AGPL-3.0</a>
    &middot;
    <a href="https://github.com/Morning-Light-Development-LLC/ember_audio" target="_blank" rel="noopener noreferrer">Source Code</a>
  </footer>

  <div id="toast" class="toast" role="status" aria-live="polite">Added to queue!</div>

  <script>
    let ws;
    let activePin = (new URLSearchParams(window.location.search).get('pin') || '').trim();
    if (window.location.search && window.history && typeof window.history.replaceState === 'function') {
      const cleanParams = new URLSearchParams(window.location.search);
      if (cleanParams.has('pin')) {
        cleanParams.delete('pin');
        const nextQuery = cleanParams.toString();
        window.history.replaceState({}, document.title, window.location.pathname + (nextQuery ? '?' + nextQuery : ''));
      }
    }
    function generateClientId() {
      if (window.crypto && typeof window.crypto.randomUUID === 'function') {
        return 'web_' + window.crypto.randomUUID();
      }
      if (window.crypto && typeof window.crypto.getRandomValues === 'function') {
        const bytes = new Uint8Array(12);
        window.crypto.getRandomValues(bytes);
        return 'web_' + Array.from(bytes, b => b.toString(16).padStart(2, '0')).join('');
      }
      return 'web_' + Date.now() + '_' + Math.floor(Math.random() * 1e9);
    }
    const myId = generateClientId();
    let myNickname = '';
    let pendingSelfRename = null;
    let currentSession = null;
    let currentSearchResults = {};
    let sessionEnded = false;
    let awaitingPin = false;
    let reconnectTimer = null;
    let hostNoticeTimer = null;
    let lastHostNoticeAt = 0;
    let activeHostNoticeMessages = [];
    let dragSourceIndex = null;
    let touchDragState = null;

    const pinGate = document.getElementById('pin-gate');
    const pinForm = document.getElementById('pin-form');
    const pinInput = document.getElementById('pin-input');
    const pinError = document.getElementById('pin-error');
    const sessionUi = document.getElementById('session-ui');
    const hostNotice = document.getElementById('host-notice');
    const hostNoticeText = document.getElementById('host-notice-text');
    const hostNoticeDismiss = document.getElementById('host-notice-dismiss');
    const resultsContainer = document.getElementById('results');
    const searchInput = document.getElementById('search');
    const searchClearBtn = document.getElementById('search-clear');
    const nicknameInput = document.getElementById('nickname');
    const lockBadge = document.getElementById('lock-badge');
    const submissionsDisabled = document.getElementById('submissions-disabled');
    const statusDot = document.getElementById('status-dot');
    const statusText = document.getElementById('status-text');
    const tabAdd = document.getElementById('tab-add');
    const tabQueue = document.getElementById('tab-queue');
    const panelAdd = document.getElementById('panel-add');
    const panelQueue = document.getElementById('panel-queue');
    const viewFullQueueBtn = document.getElementById('view-full-queue-btn');

    function showPinGate(errorMessage) {
      awaitingPin = true;
      pinGate.style.display = 'block';
      sessionUi.style.display = 'none';
      if (errorMessage) {
        pinError.innerText = errorMessage;
        pinError.style.display = 'block';
      } else {
        pinError.style.display = 'none';
      }
      setConnectionStatus(false, 'PIN Required');
      pinInput.focus();
    }

    function hidePinGate() {
      awaitingPin = false;
      pinGate.style.display = 'none';
      pinError.style.display = 'none';
      sessionUi.style.display = 'block';
    }

    function establishWebSessionCookie() {
      if (!activePin) return Promise.resolve(false);
      return fetch('/api/v1/auth', {
        method: 'POST',
        credentials: 'same-origin',
        headers: { 'X-Mixtape-Pin': activePin }
      }).then(r => r.ok).catch(() => false);
    }

    pinForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const entered = pinInput.value.trim();
      if (!entered) {
        pinError.innerText = 'Please enter the room PIN.';
        pinError.style.display = 'block';
        return;
      }
      activePin = entered;
      sessionEnded = false;
      hidePinGate();
      establishWebSessionCookie().finally(connectWs);
    });

    function escapeHtml(str) {
      return String(str == null ? '' : str)
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&#39;');
    }

    function setActiveTab(tabName) {
      const isQueue = tabName === 'queue';
      tabAdd.classList.toggle('active', !isQueue);
      tabQueue.classList.toggle('active', isQueue);
      tabAdd.setAttribute('aria-selected', String(!isQueue));
      tabQueue.setAttribute('aria-selected', String(isQueue));
      panelAdd.classList.toggle('active', !isQueue);
      panelQueue.classList.toggle('active', isQueue);
    }

    tabAdd.addEventListener('click', () => setActiveTab('add'));
    tabQueue.addEventListener('click', () => setActiveTab('queue'));
    viewFullQueueBtn.addEventListener('click', () => setActiveTab('queue'));

    function setConnectionStatus(connected, label) {
      statusDot.classList.toggle('disconnected', !connected);
      statusText.innerText = label;
    }

    document.addEventListener('error', (e) => {
      const target = e.target;
      if (target && target.tagName === 'IMG' && target.parentNode) {
        const parent = target.parentNode;
        target.remove();
        parent.textContent = '🎵';
      }
    }, true);

    function artworkSrc(trackId) {
      return '/api/v1/artworks/' + encodeURIComponent(trackId);
    }

    function renderArtHtml(trackId, sm) {
      const cls = sm ? 'art-box sm' : 'art-box';
      if (!trackId) return '<div class="' + cls + '">🎵</div>';
      const src = artworkSrc(trackId);
      return '<div class="' + cls + '"><img src="' + src + '" alt="" loading="lazy"></div>';
    }

    function canReorder() {
      return !!(currentSession && currentSession.permissions && currentSession.permissions.guestsCanReorderQueue);
    }

    function canSubmit() {
      return !currentSession || !currentSession.permissions || currentSession.permissions.allowGuestSubmissions !== false;
    }

    function canRemoveItem(item) {
      if (!currentSession || !item) return false;
      const perms = currentSession.permissions || {};
      return !!perms.guestsCanRemoveTracks || (item.queuedBy && item.queuedBy.id === myId);
    }

    function renderQueueList(container, items, totalCount) {
      if (!items || items.length === 0) {
        container.innerHTML = '<div class="empty-state">Queue is empty. Search tracks to add them!</div>';
        return;
      }
      const reorderAllowed = canReorder();
      container.innerHTML = items.map((item, index) => {
        const addedBy = item.queuedBy && item.queuedBy.nickname ? item.queuedBy.nickname : 'Guest';
        const showRemove = canRemoveItem(item);
        const upDisabled = index === 0 ? ' disabled' : '';
        const downDisabled = index === totalCount - 1 ? ' disabled' : '';
        return (
          '<div class="track-item" data-queue-index="' + index + '"' + (reorderAllowed ? ' draggable="true"' : '') + '>' +
            (reorderAllowed ? '<span class="drag-handle" data-drag-handle="' + index + '" title="Drag to reorder" aria-hidden="true">⋮⋮</span>' : '') +
            '<span class="pos-num">' + (index + 1) + '</span>' +
            renderArtHtml(item.trackId, true) +
            '<div class="track-meta">' +
              '<div class="title">' + escapeHtml(item.title || 'Unknown Title') + '</div>' +
              '<div class="artist">' + escapeHtml(item.artist || 'Unknown Artist') +
                '<span class="added-by">• ' + escapeHtml(addedBy) + '</span>' +
              '</div>' +
            '</div>' +
            '<div class="actions">' +
              (reorderAllowed
                ? '<button type="button" class="btn-icon" data-action="move-up" data-index="' + index + '" aria-label="Move ' + escapeHtml(item.title || 'track') + ' up"' + upDisabled + '>↑</button>' +
                  '<button type="button" class="btn-icon" data-action="move-down" data-index="' + index + '" aria-label="Move ' + escapeHtml(item.title || 'track') + ' down"' + downDisabled + '>↓</button>'
                : '') +
              (showRemove
                ? '<button type="button" class="btn-icon danger" data-action="remove" data-track-id="' + escapeHtml(item.trackId) + '" aria-label="Remove ' + escapeHtml(item.title || 'track') + '">×</button>'
                : '') +
            '</div>' +
          '</div>'
        );
      }).join('');
    }

    function renderSession(session) {
      currentSession = session;
      const npTitle = document.getElementById('np-title');
      const npArtist = document.getElementById('np-artist');
      const npArt = document.getElementById('np-art');
      const npStatus = document.getElementById('np-status');

      if (session.currentTrack) {
        npTitle.innerText = session.currentTrack.title || 'Unknown Title';
        npArtist.innerText = session.currentTrack.artist || 'Unknown Artist';
        const artUrl = artworkSrc(session.currentTrack.trackId || '');
        npArt.innerHTML = '<img src="' + artUrl + '" alt="">';
        npStatus.style.display = 'inline-block';
        npStatus.innerText = session.isPlaying ? 'Playing' : 'Paused';
      } else {
        npTitle.innerText = 'Nothing playing';
        npArtist.innerText = 'Add a track to start listening';
        npArt.textContent = '🎵';
        npStatus.style.display = 'none';
      }

      const queue = Array.isArray(session.queue) ? session.queue : [];
      document.getElementById('tab-queue-count').innerText = queue.length;
      document.getElementById('preview-queue-count').innerText = queue.length;
      document.getElementById('full-queue-count').innerText = queue.length;

      const reorderEnabled = canReorder();
      document.getElementById('preview-reorder-badge').style.display = reorderEnabled && queue.length > 1 ? 'inline-block' : 'none';
      document.getElementById('full-reorder-badge').style.display = reorderEnabled && queue.length > 1 ? 'inline-block' : 'none';
      resultsContainer.querySelectorAll('button[data-add-next]').forEach(btn => {
        btn.style.display = reorderEnabled ? 'inline-flex' : 'none';
      });

      const previewLimit = 5;
      const previewSlice = queue.slice(0, previewLimit);
      renderQueueList(document.getElementById('preview-queue-items'), previewSlice, queue.length);
      renderQueueList(document.getElementById('full-queue-items'), queue, queue.length);

      if (queue.length > previewLimit) {
        viewFullQueueBtn.style.display = 'block';
        viewFullQueueBtn.innerText = 'View entire queue (' + queue.length + ' tracks) →';
      } else {
        viewFullQueueBtn.style.display = 'none';
      }

      const allowSub = canSubmit();
      submissionsDisabled.style.display = allowSub ? 'none' : 'block';
      searchInput.disabled = !allowSub;
      if (!allowSub) {
        resultsContainer.innerHTML = '';
      }

      if (session.participants) {
        const me = session.participants.find(p => p.id === myId);
        if (me) {
          myNickname = me.nickname;
          if (document.activeElement !== nicknameInput) {
            nicknameInput.value = me.nickname;
          }
          nicknameInput.disabled = !!me.isNameLocked;
          lockBadge.style.display = me.isNameLocked ? 'block' : 'none';
        }
      }
    }

    function hideHostNotice() {
      clearTimeout(hostNoticeTimer);
      activeHostNoticeMessages = [];
      hostNotice.classList.remove('visible');
    }

    hostNoticeDismiss.addEventListener('click', hideHostNotice);

    function showHostNotice(messages) {
      if (!Array.isArray(messages) || messages.length === 0) return;
      const now = Date.now();
      const mergeWithCurrent = hostNotice.classList.contains('visible') && (now - lastHostNoticeAt) < 1500;
      const combined = mergeWithCurrent ? activeHostNoticeMessages.slice() : [];
      messages.forEach((msg) => {
        if (combined.indexOf(msg) === -1) {
          combined.push(msg);
        }
      });
      activeHostNoticeMessages = combined;
      lastHostNoticeAt = now;
      const summary = combined.join(' • ');
      hostNoticeText.textContent = summary;
      hostNotice.classList.add('visible');
      clearTimeout(hostNoticeTimer);
      hostNoticeTimer = setTimeout(hideHostNotice, 6000);
      showToast(summary, '#E05A47', 3500);
    }

    function detectHostChanges(prevSession, nextSession) {
      if (!prevSession || !nextSession) return;
      const changes = [];

      const prevParticipants = Array.isArray(prevSession.participants) ? prevSession.participants : [];
      const nextParticipants = Array.isArray(nextSession.participants) ? nextSession.participants : [];
      const prevMe = prevParticipants.find(p => p.id === myId);
      const nextMe = nextParticipants.find(p => p.id === myId);

      if (prevMe && nextMe) {
        if (nextMe.nickname !== prevMe.nickname) {
          if (pendingSelfRename && nextMe.nickname === pendingSelfRename) {
            pendingSelfRename = null;
          } else {
            pendingSelfRename = null;
            nicknameInput.value = nextMe.nickname;
            changes.push('Host changed your nickname to "' + nextMe.nickname + '"');
          }
        }
        if (!!nextMe.isNameLocked !== !!prevMe.isNameLocked) {
          changes.push(nextMe.isNameLocked ? 'Host locked your nickname' : 'Host unlocked your nickname');
        }
      }

      const prevPerms = prevSession.permissions || {};
      const nextPerms = nextSession.permissions || {};
      if (prevSession.permissions && nextSession.permissions) {
        if ((prevPerms.allowGuestSubmissions !== false) !== (nextPerms.allowGuestSubmissions !== false)) {
          changes.push(
            nextPerms.allowGuestSubmissions !== false
              ? 'Host enabled guest track submissions'
              : 'Host paused guest track submissions'
          );
        }
        if (!!prevPerms.guestsCanReorderQueue !== !!nextPerms.guestsCanReorderQueue) {
          changes.push(
            nextPerms.guestsCanReorderQueue
              ? 'Host enabled queue reordering'
              : 'Host disabled queue reordering'
          );
        }
        if (!!prevPerms.guestsCanControlPlayback !== !!nextPerms.guestsCanControlPlayback) {
          changes.push(
            nextPerms.guestsCanControlPlayback
              ? 'Host enabled guest playback controls'
              : 'Host disabled guest playback controls'
          );
        }
        if (!!prevPerms.guestsCanRemoveTracks !== !!nextPerms.guestsCanRemoveTracks) {
          changes.push(
            nextPerms.guestsCanRemoveTracks
              ? 'Host enabled track removal for guests'
              : 'Host disabled track removal for guests'
          );
        }
      }

      if (changes.length > 0) {
        showHostNotice(changes);
      }
    }

    function sendReorder(oldIndex, newIndex) {
      if (!canReorder()) return;
      if (!currentSession || !Array.isArray(currentSession.queue)) return;
      if (oldIndex === newIndex || oldIndex < 0 || newIndex < 0 || oldIndex >= currentSession.queue.length || newIndex >= currentSession.queue.length) return;
      if (!ws || ws.readyState !== WebSocket.OPEN) {
        showToast('Reconnecting to host...', '#c62828');
        connectWs();
        return;
      }

      const updated = currentSession.queue.slice();
      const [moved] = updated.splice(oldIndex, 1);
      updated.splice(newIndex, 0, moved);
      renderSession(Object.assign({}, currentSession, { queue: updated }));

      ws.send(JSON.stringify({
        type: 'queue_reorder',
        oldIndex: oldIndex,
        newIndex: newIndex,
        requesterId: myId
      }));
    }

    function sendRemove(trackId) {
      if (!ws || ws.readyState !== WebSocket.OPEN) {
        showToast('Reconnecting to host...', '#c62828');
        connectWs();
        return;
      }
      ws.send(JSON.stringify({
        type: 'queue_remove',
        trackId: trackId,
        requesterId: myId
      }));
      showToast('Removed from queue', '#444');
    }

    function attachQueueInteractions(container) {
      container.addEventListener('click', (e) => {
        const btn = e.target.closest('button[data-action]');
        if (!btn) return;
        const action = btn.getAttribute('data-action');
        if (action === 'move-up') {
          const idx = parseInt(btn.getAttribute('data-index'), 10);
          sendReorder(idx, idx - 1);
        } else if (action === 'move-down') {
          const idx = parseInt(btn.getAttribute('data-index'), 10);
          sendReorder(idx, idx + 1);
        } else if (action === 'remove') {
          const trackId = btn.getAttribute('data-track-id');
          if (trackId) sendRemove(trackId);
        }
      });

      container.addEventListener('dragstart', (e) => {
        if (!canReorder()) { e.preventDefault(); return; }
        const row = e.target.closest('.track-item[data-queue-index]');
        if (!row) return;
        dragSourceIndex = parseInt(row.getAttribute('data-queue-index'), 10);
        row.classList.add('dragging');
        if (e.dataTransfer) {
          e.dataTransfer.effectAllowed = 'move';
          e.dataTransfer.setData('text/plain', String(dragSourceIndex));
        }
      });

      container.addEventListener('dragover', (e) => {
        if (!canReorder() || dragSourceIndex === null) return;
        const row = e.target.closest('.track-item[data-queue-index]');
        if (!row) return;
        e.preventDefault();
        container.querySelectorAll('.drag-over').forEach(el => el.classList.remove('drag-over'));
        row.classList.add('drag-over');
      });

      container.addEventListener('dragleave', (e) => {
        const row = e.target.closest('.track-item[data-queue-index]');
        if (row) row.classList.remove('drag-over');
      });

      container.addEventListener('drop', (e) => {
        if (!canReorder() || dragSourceIndex === null) return;
        e.preventDefault();
        const row = e.target.closest('.track-item[data-queue-index]');
        container.querySelectorAll('.dragging, .drag-over').forEach(el => {
          el.classList.remove('dragging');
          el.classList.remove('drag-over');
        });
        if (!row) { dragSourceIndex = null; return; }
        const targetIndex = parseInt(row.getAttribute('data-queue-index'), 10);
        const fromIndex = dragSourceIndex;
        dragSourceIndex = null;
        sendReorder(fromIndex, targetIndex);
      });

      container.addEventListener('dragend', () => {
        dragSourceIndex = null;
        container.querySelectorAll('.dragging, .drag-over').forEach(el => {
          el.classList.remove('dragging');
          el.classList.remove('drag-over');
        });
      });

      container.addEventListener('touchstart', (e) => {
        if (!canReorder()) return;
        const handle = e.target.closest('[data-drag-handle]');
        if (!handle) return;
        const row = handle.closest('.track-item[data-queue-index]');
        if (!row) return;
        const fromIndex = parseInt(row.getAttribute('data-queue-index'), 10);
        touchDragState = { container, fromIndex, targetIndex: fromIndex, row };
        row.classList.add('dragging');
      }, { passive: true });

      container.addEventListener('touchmove', (e) => {
        if (!touchDragState || touchDragState.container !== container) return;
        e.preventDefault();
        const touch = e.touches[0];
        const el = document.elementFromPoint(touch.clientX, touch.clientY);
        const row = el ? el.closest('.track-item[data-queue-index]') : null;
        container.querySelectorAll('.drag-over').forEach(r => r.classList.remove('drag-over'));
        if (row && container.contains(row)) {
          row.classList.add('drag-over');
          touchDragState.targetIndex = parseInt(row.getAttribute('data-queue-index'), 10);
        }
      }, { passive: false });

      container.addEventListener('touchend', () => {
        if (!touchDragState || touchDragState.container !== container) return;
        const { fromIndex, targetIndex } = touchDragState;
        touchDragState = null;
        container.querySelectorAll('.dragging, .drag-over').forEach(r => {
          r.classList.remove('dragging');
          r.classList.remove('drag-over');
        });
        if (fromIndex !== targetIndex) {
          sendReorder(fromIndex, targetIndex);
        }
      });
    }

    attachQueueInteractions(document.getElementById('preview-queue-items'));
    attachQueueInteractions(document.getElementById('full-queue-items'));

    function connectWs() {
      if (sessionEnded) return;
      if (!activePin) {
        showPinGate('');
        return;
      }
      clearTimeout(reconnectTimer);
      setConnectionStatus(false, 'Connecting to Host...');
      const loc = window.location;
      const wsUri = (loc.protocol === 'https:' ? 'wss://' : 'ws://') + loc.host + '/ws';
      ws = new WebSocket(wsUri);
      ws.onopen = () => {
        ws.send(JSON.stringify({
          type: 'handshake',
          participant: { id: myId, nickname: nicknameInput.value.trim() || '', avatarColor: 0xFFE05A47 },
          roomPin: activePin
        }));
      };
      ws.onmessage = (e) => {
        const data = JSON.parse(e.data);
        if (data.type === 'session_sync' && data.session) {
          const prevSession = currentSession;
          hidePinGate();
          setConnectionStatus(true, 'Connected to Host');
          renderSession(data.session);
          detectHostChanges(prevSession, data.session);
        } else if (data.type === 'playback_state' && currentSession) {
          currentSession.isPlaying = !!data.isPlaying;
          const npStatus = document.getElementById('np-status');
          if (currentSession.currentTrack) {
            npStatus.style.display = 'inline-block';
            npStatus.innerText = currentSession.isPlaying ? 'Playing' : 'Paused';
          }
        } else if (data.type === 'session_ended') {
          sessionEnded = true;
          setConnectionStatus(false, 'Session Ended');
          showToast(data.reason || 'Host ended the session', '#c62828');
        } else if (data.type === 'kick_user' && data.targetParticipantId === myId) {
          sessionEnded = true;
          setConnectionStatus(false, 'Removed from Session');
          showToast('You were removed by the host', '#c62828');
        } else if (data.type === 'error') {
          showToast(data.message || 'Session error', '#c62828');
          if (data.code === 'INVALID_PIN' || data.code === 'UNAUTHORIZED') {
            activePin = '';
            pinInput.value = '';
            showPinGate(data.message || 'The room PIN is incorrect.');
          } else if (data.code === 'RATE_LIMITED' || data.code === 'ROOM_FULL') {
            showPinGate(data.message || 'Unable to join right now.');
          }
        }
      };
      ws.onclose = () => {
        if (!sessionEnded && !awaitingPin) {
          setConnectionStatus(false, 'Disconnected — Reconnecting...');
          reconnectTimer = setTimeout(connectWs, 2500);
        }
      };
      ws.onerror = () => {
        setConnectionStatus(false, 'Connection error');
      };
    }
    if (activePin) {
      establishWebSessionCookie().finally(connectWs);
    } else {
      showPinGate('');
    }

    let renameDebounce;
    nicknameInput.addEventListener('input', (e) => {
      clearTimeout(renameDebounce);
      const newName = e.target.value.trim();
      if (!newName) return;
      renameDebounce = setTimeout(() => {
        if (ws && ws.readyState === WebSocket.OPEN) {
          pendingSelfRename = newName;
          ws.send(JSON.stringify({
            type: 'participant_rename',
            participantId: myId,
            newNickname: newName,
            requesterId: myId
          }));
        }
      }, 500);
    });

    let debounceTimer;
    searchInput.addEventListener('input', (e) => {
      clearTimeout(debounceTimer);
      const q = e.target.value.trim();
      searchClearBtn.classList.toggle('visible', q.length > 0);
      if (!q) { resultsContainer.innerHTML = ''; return; }
      debounceTimer = setTimeout(() => {
        fetch('/api/v1/tracks?q=' + encodeURIComponent(q), {
          credentials: 'same-origin',
          headers: { 'X-Mixtape-Pin': activePin }
        })
          .then(r => {
            if (!r.ok) throw new Error('HTTP ' + r.status);
            return r.json();
          })
          .then(tracks => {
            currentSearchResults = {};
            if (!Array.isArray(tracks) || tracks.length === 0) {
              resultsContainer.innerHTML = '<div class="card"><div class="empty-state">No tracks found.</div></div>';
              return;
            }
            tracks.forEach(t => { currentSearchResults[t.id] = t; });
            const showPlayNext = canReorder();
            resultsContainer.innerHTML = '<div class="card">' + tracks.map(t => (
              '<div class="track-item">' +
                renderArtHtml(t.id, true) +
                '<div class="track-meta">' +
                  '<div class="title">' + escapeHtml(t.title || 'Unknown Title') + '</div>' +
                  '<div class="artist">' + escapeHtml(t.artist || 'Unknown Artist') + '</div>' +
                '</div>' +
                '<div class="actions">' +
                  '<button type="button" class="btn-add secondary" data-add-next="' + escapeHtml(t.id) + '" aria-label="Play ' + escapeHtml(t.title || 'track') + ' next"' + (showPlayNext ? '' : ' style="display:none;"') + '>Next</button>' +
                  '<button type="button" class="btn-add" data-add-id="' + escapeHtml(t.id) + '" aria-label="Add ' + escapeHtml(t.title || 'track') + ' to queue">+</button>' +
                '</div>' +
              '</div>'
            )).join('') + '</div>';
          })
          .catch(() => {
            showToast('Failed to search tracks', '#c62828');
          });
      }, 300);
    });

    searchClearBtn.addEventListener('click', () => {
      searchInput.value = '';
      searchClearBtn.classList.remove('visible');
      resultsContainer.innerHTML = '';
      searchInput.focus();
    });

    resultsContainer.addEventListener('click', (e) => {
      const nextBtn = e.target.closest('button[data-add-next]');
      if (nextBtn) {
        window.queueTrackById(nextBtn.getAttribute('data-add-next'), true);
        return;
      }
      const addBtn = e.target.closest('button[data-add-id]');
      if (addBtn) {
        window.queueTrackById(addBtn.getAttribute('data-add-id'), false);
      }
    });

    window.queueTrackById = function(id, playNext) {
      const t = currentSearchResults[id];
      if (!t) return;
      window.queueTrack(t.id, t.title, t.artist, t.album || '', t.durationMs || 0, !!playNext);
    };

    window.queueTrack = function(id, title, artist, album, duration, playNext) {
      if (!canSubmit()) {
        showToast('Host paused guest submissions', '#c62828');
        return;
      }
      if (!ws || ws.readyState !== WebSocket.OPEN) {
        showToast('Connecting to host...', '#c62828');
        connectWs();
        return;
      }
      ws.send(JSON.stringify({
        type: 'queue_add',
        trackId: id,
        title: title,
        artist: artist,
        album: album,
        durationMs: duration,
        playNext: !!playNext,
        queuedBy: { id: myId, nickname: myNickname || nicknameInput.value || 'Guest', avatarColor: 0xFFE05A47 }
      }));
      showToast(playNext ? 'Playing next!' : 'Added to queue!', '#2e7d32');
    };

    let toastTimer;
    function showToast(msg, bg, durationMs) {
      const t = document.getElementById('toast');
      t.innerText = msg;
      t.style.background = bg || '#2e7d32';
      t.style.opacity = '1';
      clearTimeout(toastTimer);
      toastTimer = setTimeout(() => t.style.opacity = '0', durationMs || 2200);
    }
  </script>
</body>
</html>''';
}
