// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';

import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_permissions.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_session.dart';
import 'package:equatable/equatable.dart';

/// Base class for all WebSocket messages in a Mixtape session.
sealed class MixtapeMessage extends Equatable {
  const MixtapeMessage();

  /// Converts the message into a JSON string for network transport.
  String encode() => jsonEncode(toJson());

  /// Serializes message to a JSON map including the `type` tag.
  Map<String, dynamic> toJson();

  /// Deserializes a raw JSON string into the appropriate [MixtapeMessage] subtype.
  static MixtapeMessage decode(String text) {
    final map = jsonDecode(text) as Map<String, dynamic>;
    final type = map['type'] as String?;

    return switch (type) {
      'handshake' => MixtapeHandshakeMessage.fromJson(map),
      'session_sync' => MixtapeSessionSyncMessage.fromJson(map),
      'playback_state' => MixtapePlaybackStateMessage.fromJson(map),
      'queue_add' => MixtapeQueueAddMessage.fromJson(map),
      'queue_remove' => MixtapeQueueRemoveMessage.fromJson(map),
      'queue_reorder' => MixtapeQueueReorderMessage.fromJson(map),
      'vote_track' => MixtapeVoteTrackMessage.fromJson(map),
      'transport_cmd' => MixtapeTransportCommandMessage.fromJson(map),
      'permissions_update' => MixtapePermissionsUpdateMessage.fromJson(map),
      'kick_user' => MixtapeKickUserMessage.fromJson(map),
      'session_ended' => MixtapeSessionEndedMessage.fromJson(map),
      'catalog_search_request' => MixtapeCatalogSearchRequestMessage.fromJson(
        map,
      ),
      'catalog_search_response' => MixtapeCatalogSearchResponseMessage.fromJson(
        map,
      ),
      'participant_rename' => MixtapeParticipantRenameMessage.fromJson(map),
      'participant_lock' => MixtapeParticipantLockMessage.fromJson(map),
      'error' => MixtapeErrorMessage.fromJson(map),
      _ => throw FormatException('Unknown MixtapeMessage type: $type'),
    };
  }
}

/// Handshake message sent by a client upon establishing a WebSocket connection.
final class MixtapeHandshakeMessage extends MixtapeMessage {
  const MixtapeHandshakeMessage({
    required this.participant,
    required this.roomPin,
  });

  factory MixtapeHandshakeMessage.fromJson(Map<String, dynamic> json) {
    return MixtapeHandshakeMessage(
      participant: MixtapeParticipant.fromJson(
        json['participant'] as Map<String, dynamic>,
      ),
      roomPin: json['roomPin'] as String,
    );
  }

  final MixtapeParticipant participant;
  final String roomPin;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'handshake',
    'participant': participant.toJson(),
    'roomPin': roomPin,
  };

  @override
  List<Object?> get props => [participant, roomPin];
}

/// Full state synchronization broadcast from host to participants.
final class MixtapeSessionSyncMessage extends MixtapeMessage {
  const MixtapeSessionSyncMessage(this.session);

  factory MixtapeSessionSyncMessage.fromJson(Map<String, dynamic> json) {
    return MixtapeSessionSyncMessage(
      MixtapeSession.fromJson(json['session'] as Map<String, dynamic>),
    );
  }

  final MixtapeSession session;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'session_sync',
    'session': session.toJson(),
  };

  @override
  List<Object?> get props => [session];
}

/// High-frequency playback tick broadcast from host.
final class MixtapePlaybackStateMessage extends MixtapeMessage {
  const MixtapePlaybackStateMessage({
    required this.isPlaying,
    required this.positionMs,
    required this.durationMs,
    this.currentTrackId,
  });

  factory MixtapePlaybackStateMessage.fromJson(Map<String, dynamic> json) {
    return MixtapePlaybackStateMessage(
      isPlaying: json['isPlaying'] as bool? ?? false,
      positionMs: json['positionMs'] as int? ?? 0,
      durationMs: json['durationMs'] as int? ?? 0,
      currentTrackId: json['currentTrackId'] as String?,
    );
  }

  final bool isPlaying;
  final int positionMs;
  final int durationMs;
  final String? currentTrackId;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'playback_state',
    'isPlaying': isPlaying,
    'positionMs': positionMs,
    'durationMs': durationMs,
    if (currentTrackId != null) 'currentTrackId': currentTrackId,
  };

  @override
  List<Object?> get props => [
    isPlaying,
    positionMs,
    durationMs,
    currentTrackId,
  ];
}

/// Request to add a track to the shared queue.
final class MixtapeQueueAddMessage extends MixtapeMessage {
  const MixtapeQueueAddMessage({
    required this.trackId,
    required this.title,
    required this.artist,
    required this.album,
    required this.durationMs,
    required this.queuedBy,
    this.playNext = false,
  });

  factory MixtapeQueueAddMessage.fromJson(Map<String, dynamic> json) {
    return MixtapeQueueAddMessage(
      trackId: json['trackId'] as String,
      title: json['title'] as String,
      artist: json['artist'] as String,
      album: json['album'] as String? ?? '',
      durationMs: json['durationMs'] as int? ?? 0,
      queuedBy: MixtapeParticipant.fromJson(
        json['queuedBy'] as Map<String, dynamic>,
      ),
      playNext: json['playNext'] as bool? ?? false,
    );
  }

  final String trackId;
  final String title;
  final String artist;
  final String album;
  final int durationMs;
  final MixtapeParticipant queuedBy;
  final bool playNext;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'queue_add',
    'trackId': trackId,
    'title': title,
    'artist': artist,
    'album': album,
    'durationMs': durationMs,
    'queuedBy': queuedBy.toJson(),
    'playNext': playNext,
  };

  @override
  List<Object?> get props => [
    trackId,
    title,
    artist,
    album,
    durationMs,
    queuedBy,
    playNext,
  ];
}

/// Request to remove a track from the queue.
final class MixtapeQueueRemoveMessage extends MixtapeMessage {
  const MixtapeQueueRemoveMessage({
    required this.trackId,
    required this.requesterId,
  });

  factory MixtapeQueueRemoveMessage.fromJson(Map<String, dynamic> json) {
    return MixtapeQueueRemoveMessage(
      trackId: json['trackId'] as String,
      requesterId: json['requesterId'] as String,
    );
  }

  final String trackId;
  final String requesterId;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'queue_remove',
    'trackId': trackId,
    'requesterId': requesterId,
  };

  @override
  List<Object?> get props => [trackId, requesterId];
}

/// Request to reorder an item in the queue.
final class MixtapeQueueReorderMessage extends MixtapeMessage {
  const MixtapeQueueReorderMessage({
    required this.oldIndex,
    required this.newIndex,
    required this.requesterId,
  });

  factory MixtapeQueueReorderMessage.fromJson(Map<String, dynamic> json) {
    return MixtapeQueueReorderMessage(
      oldIndex: json['oldIndex'] as int,
      newIndex: json['newIndex'] as int,
      requesterId: json['requesterId'] as String,
    );
  }

  final int oldIndex;
  final int newIndex;
  final String requesterId;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'queue_reorder',
    'oldIndex': oldIndex,
    'newIndex': newIndex,
    'requesterId': requesterId,
  };

  @override
  List<Object?> get props => [oldIndex, newIndex, requesterId];
}

/// Upvote or remove vote for a queued track.
final class MixtapeVoteTrackMessage extends MixtapeMessage {
  const MixtapeVoteTrackMessage({
    required this.trackId,
    required this.participantId,
    required this.isUpvote,
  });

  factory MixtapeVoteTrackMessage.fromJson(Map<String, dynamic> json) {
    return MixtapeVoteTrackMessage(
      trackId: json['trackId'] as String,
      participantId: json['participantId'] as String,
      isUpvote: json['isUpvote'] as bool? ?? true,
    );
  }

  final String trackId;
  final String participantId;
  final bool isUpvote;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'vote_track',
    'trackId': trackId,
    'participantId': participantId,
    'isUpvote': isUpvote,
  };

  @override
  List<Object?> get props => [trackId, participantId, isUpvote];
}

/// Remote playback transport command (play, pause, next, prev, seek).
final class MixtapeTransportCommandMessage extends MixtapeMessage {
  const MixtapeTransportCommandMessage({
    required this.command,
    required this.requesterId,
    this.seekPositionMs,
  });

  factory MixtapeTransportCommandMessage.fromJson(Map<String, dynamic> json) {
    return MixtapeTransportCommandMessage(
      command: json['command'] as String,
      requesterId: json['requesterId'] as String,
      seekPositionMs: json['seekPositionMs'] as int?,
    );
  }

  final String command;
  final String requesterId;
  final int? seekPositionMs;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'transport_cmd',
    'command': command,
    'requesterId': requesterId,
    if (seekPositionMs != null) 'seekPositionMs': seekPositionMs,
  };

  @override
  List<Object?> get props => [command, requesterId, seekPositionMs];
}

/// Host updates guest permissions.
final class MixtapePermissionsUpdateMessage extends MixtapeMessage {
  const MixtapePermissionsUpdateMessage(this.permissions);

  factory MixtapePermissionsUpdateMessage.fromJson(Map<String, dynamic> json) {
    return MixtapePermissionsUpdateMessage(
      MixtapePermissions.fromJson(json['permissions'] as Map<String, dynamic>),
    );
  }

  final MixtapePermissions permissions;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'permissions_update',
    'permissions': permissions.toJson(),
  };

  @override
  List<Object?> get props => [permissions];
}

/// Host kicks a participant from the session.
final class MixtapeKickUserMessage extends MixtapeMessage {
  const MixtapeKickUserMessage({required this.targetParticipantId});

  factory MixtapeKickUserMessage.fromJson(Map<String, dynamic> json) {
    return MixtapeKickUserMessage(
      targetParticipantId: json['targetParticipantId'] as String,
    );
  }

  final String targetParticipantId;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'kick_user',
    'targetParticipantId': targetParticipantId,
  };

  @override
  List<Object?> get props => [targetParticipantId];
}

/// Notifies participants that the session has been closed by the host.
final class MixtapeSessionEndedMessage extends MixtapeMessage {
  const MixtapeSessionEndedMessage({this.reason = 'Session closed by host'});

  factory MixtapeSessionEndedMessage.fromJson(Map<String, dynamic> json) {
    return MixtapeSessionEndedMessage(
      reason: json['reason'] as String? ?? 'Session closed by host',
    );
  }

  final String reason;

  @override
  Map<String, dynamic> toJson() => {'type': 'session_ended', 'reason': reason};

  @override
  List<Object?> get props => [reason];
}

/// Error message sent to a client.
final class MixtapeErrorMessage extends MixtapeMessage {
  const MixtapeErrorMessage({required this.code, required this.message});

  factory MixtapeErrorMessage.fromJson(Map<String, dynamic> json) {
    return MixtapeErrorMessage(
      code: json['code'] as String,
      message: json['message'] as String,
    );
  }

  final String code;
  final String message;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'error',
    'code': code,
    'message': message,
  };

  @override
  List<Object?> get props => [code, message];
}

/// Request to search the host library over the real-time WebSocket connection.
final class MixtapeCatalogSearchRequestMessage extends MixtapeMessage {
  const MixtapeCatalogSearchRequestMessage({
    required this.requestId,
    required this.query,
  });

  factory MixtapeCatalogSearchRequestMessage.fromJson(
    Map<String, dynamic> json,
  ) {
    return MixtapeCatalogSearchRequestMessage(
      requestId: json['requestId'] as String,
      query: json['query'] as String,
    );
  }

  final String requestId;
  final String query;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'catalog_search_request',
    'requestId': requestId,
    'query': query,
  };

  @override
  List<Object?> get props => [requestId, query];
}

/// Response containing search results from the host library.
final class MixtapeCatalogSearchResponseMessage extends MixtapeMessage {
  const MixtapeCatalogSearchResponseMessage({
    required this.requestId,
    required this.tracks,
  });

  factory MixtapeCatalogSearchResponseMessage.fromJson(
    Map<String, dynamic> json,
  ) {
    return MixtapeCatalogSearchResponseMessage(
      requestId: json['requestId'] as String,
      tracks:
          (json['tracks'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          const [],
    );
  }

  final String requestId;
  final List<Map<String, dynamic>> tracks;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'catalog_search_response',
    'requestId': requestId,
    'tracks': tracks,
  };

  @override
  List<Object?> get props => [requestId, tracks];
}

/// Request to rename a participant in the session.
final class MixtapeParticipantRenameMessage extends MixtapeMessage {
  const MixtapeParticipantRenameMessage({
    required this.participantId,
    required this.newNickname,
    required this.requesterId,
  });

  factory MixtapeParticipantRenameMessage.fromJson(Map<String, dynamic> json) {
    return MixtapeParticipantRenameMessage(
      participantId: json['participantId'] as String,
      newNickname: json['newNickname'] as String,
      requesterId: json['requesterId'] as String,
    );
  }

  final String participantId;
  final String newNickname;
  final String requesterId;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'participant_rename',
    'participantId': participantId,
    'newNickname': newNickname,
    'requesterId': requesterId,
  };

  @override
  List<Object?> get props => [participantId, newNickname, requesterId];
}

/// Host locks or unlocks a participant's nickname from editing.
final class MixtapeParticipantLockMessage extends MixtapeMessage {
  const MixtapeParticipantLockMessage({
    required this.participantId,
    required this.isLocked,
  });

  factory MixtapeParticipantLockMessage.fromJson(Map<String, dynamic> json) {
    return MixtapeParticipantLockMessage(
      participantId: json['participantId'] as String,
      isLocked: json['isLocked'] as bool? ?? true,
    );
  }

  final String participantId;
  final bool isLocked;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'participant_lock',
    'participantId': participantId,
    'isLocked': isLocked,
  };

  @override
  List<Object?> get props => [participantId, isLocked];
}
