// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_permissions.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_queue_item.dart';
import 'package:equatable/equatable.dart';

/// Represents a live Mixtape collaborative listening session.
class MixtapeSession extends Equatable {
  /// Creates a [MixtapeSession].
  const MixtapeSession({
    required this.sessionId,
    required this.roomPin,
    required this.hostIp,
    required this.port,
    required this.hostParticipant,
    this.participants = const [],
    this.permissions = const MixtapePermissions(),
    this.currentTrack,
    this.isPlaying = false,
    this.positionMs = 0,
    this.durationMs = 0,
    this.queue = const [],
    this.hostSecret,
  });

  /// Creates a [MixtapeSession] from a JSON map received over WebSocket.
  factory MixtapeSession.fromJson(Map<String, dynamic> json) {
    return MixtapeSession(
      sessionId: json['sessionId'] as String,
      roomPin: json['roomPin'] as String,
      hostIp: json['hostIp'] as String? ?? '',
      port: json['port'] as int? ?? 8080,
      hostParticipant: MixtapeParticipant.fromJson(
        json['hostParticipant'] as Map<String, dynamic>,
      ),
      participants:
          (json['participants'] as List<dynamic>?)
              ?.map(
                (e) => MixtapeParticipant.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      permissions: json['permissions'] != null
          ? MixtapePermissions.fromJson(
              json['permissions'] as Map<String, dynamic>,
            )
          : const MixtapePermissions(),
      currentTrack: json['currentTrack'] != null
          ? MixtapeQueueItem.fromJson(
              json['currentTrack'] as Map<String, dynamic>,
            )
          : null,
      isPlaying: json['isPlaying'] as bool? ?? false,
      positionMs: json['positionMs'] as int? ?? 0,
      durationMs: json['durationMs'] as int? ?? 0,
      queue:
          (json['queue'] as List<dynamic>?)
              ?.map((e) => MixtapeQueueItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      hostSecret: json['hostSecret'] as String?,
    );
  }

  /// Unique session UUID.
  final String sessionId;

  /// Human-friendly 4-digit room code / PIN.
  final String roomPin;

  /// Local network IP address of the host.
  final String hostIp;

  /// Port on which the host HTTP/WebSocket server is listening.
  final int port;

  /// Host user identity.
  final MixtapeParticipant hostParticipant;

  /// Connected participants (including host).
  final List<MixtapeParticipant> participants;

  /// Active guest permissions for this session.
  final MixtapePermissions permissions;

  /// Currently playing track.
  final MixtapeQueueItem? currentTrack;

  /// Whether playback is running.
  final bool isPlaying;

  /// Current playback position in milliseconds.
  final int positionMs;

  /// Current track duration in milliseconds.
  final int durationMs;

  /// Collaborative play queue.
  final List<MixtapeQueueItem> queue;

  /// Secret token known only by the hosting device.
  final String? hostSecret;

  /// Whether this local device is the session host.
  bool get isHost => hostSecret != null && hostSecret!.isNotEmpty;

  /// Whether this session is hosted via Cloudflare cross-network relay.
  bool get isCloud =>
      port == 443 || hostIp == 'api.emberaud.io' || roomPin.length >= 6;

  /// Constructs the WebSocket URL for connecting to this session.
  String get webSocketUrl =>
      isCloud ? 'wss://$hostIp/ws/$roomPin' : 'ws://$hostIp:$port/ws';

  /// Constructs the deep link / QR payload for joining.
  String get joinUri => isCloud
      ? (hostIp == 'api.emberaud.io'
            ? 'https://emberaud.io/m/$roomPin'
            : 'https://$hostIp/m/$roomPin')
      : 'ember://mixtape/join?ip=$hostIp&port=$port&pin=$roomPin';

  /// Serializes to a JSON map. Omits [hostSecret] for network safety.
  Map<String, dynamic> toJson({bool includeSecret = false}) {
    return {
      'sessionId': sessionId,
      'roomPin': roomPin,
      'hostIp': hostIp,
      'port': port,
      'hostParticipant': hostParticipant.toJson(),
      'participants': participants.map((p) => p.toJson()).toList(),
      'permissions': permissions.toJson(),
      'currentTrack': currentTrack?.toJson(),
      'isPlaying': isPlaying,
      'positionMs': positionMs,
      'durationMs': durationMs,
      'queue': queue.map((item) => item.toJson()).toList(),
      if (includeSecret && hostSecret != null) 'hostSecret': hostSecret,
    };
  }

  /// Creates a copy with optionally updated fields.
  MixtapeSession copyWith({
    String? sessionId,
    String? roomPin,
    String? hostIp,
    int? port,
    MixtapeParticipant? hostParticipant,
    List<MixtapeParticipant>? participants,
    MixtapePermissions? permissions,
    MixtapeQueueItem? currentTrack,
    bool clearCurrentTrack = false,
    bool? isPlaying,
    int? positionMs,
    int? durationMs,
    List<MixtapeQueueItem>? queue,
    String? hostSecret,
  }) {
    return MixtapeSession(
      sessionId: sessionId ?? this.sessionId,
      roomPin: roomPin ?? this.roomPin,
      hostIp: hostIp ?? this.hostIp,
      port: port ?? this.port,
      hostParticipant: hostParticipant ?? this.hostParticipant,
      participants: participants ?? this.participants,
      permissions: permissions ?? this.permissions,
      currentTrack: clearCurrentTrack
          ? null
          : (currentTrack ?? this.currentTrack),
      isPlaying: isPlaying ?? this.isPlaying,
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      queue: queue ?? this.queue,
      hostSecret: hostSecret ?? this.hostSecret,
    );
  }

  @override
  List<Object?> get props => [
    sessionId,
    roomPin,
    hostIp,
    port,
    hostParticipant,
    participants,
    permissions,
    currentTrack,
    isPlaying,
    positionMs,
    durationMs,
    queue,
    hostSecret,
  ];
}
