// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/mixtape/data/services/mixtape_discovery_service.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_permissions.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_session.dart';
import 'package:equatable/equatable.dart';

/// Events for the Mixtape collaborative session BLoC.
sealed class MixtapeEvent extends Equatable {
  const MixtapeEvent();

  @override
  List<Object?> get props => [];
}

/// Initializes Mixtape listeners.
final class MixtapeStarted extends MixtapeEvent {
  const MixtapeStarted();
}

/// Starts hosting a Mixtape server on the local network.
final class MixtapeHostRequested extends MixtapeEvent {
  const MixtapeHostRequested({
    required this.nickname,
    this.avatarColor,
    this.port = 8080,
    this.isCloud = false,
    this.customRelayHost,
    this.startNewQueue = false,
  });

  final String nickname;
  final int? avatarColor;
  final int port;
  final bool isCloud;
  final String? customRelayHost;

  /// Whether to clear upcoming tracks in the host's current queue and start a
  /// fresh Mixtape queue (keeping the currently playing track if any).
  final bool startNewQueue;

  @override
  List<Object?> get props => [
    nickname,
    avatarColor,
    port,
    isCloud,
    customRelayHost,
    startNewQueue,
  ];
}

/// Stops hosting the active session.
final class MixtapeStopHostRequested extends MixtapeEvent {
  const MixtapeStopHostRequested();
}

/// Connects as a guest to a host device.
final class MixtapeJoinRequested extends MixtapeEvent {
  const MixtapeJoinRequested({
    required this.hostIp,
    required this.port,
    required this.roomPin,
    required this.nickname,
    this.avatarColor,
  });

  final String hostIp;
  final int port;
  final String roomPin;
  final String nickname;
  final int? avatarColor;

  @override
  List<Object?> get props => [hostIp, port, roomPin, nickname, avatarColor];
}

/// Leaves the currently joined session.
final class MixtapeLeaveRequested extends MixtapeEvent {
  const MixtapeLeaveRequested();
}

/// Queues a track into the Mixtape session.
final class MixtapeTrackAddRequested extends MixtapeEvent {
  const MixtapeTrackAddRequested({
    required this.trackId,
    required this.title,
    required this.artist,
    required this.album,
    required this.durationMs,
    this.playNext = false,
  });

  final String trackId;
  final String title;
  final String artist;
  final String album;
  final int durationMs;
  final bool playNext;

  @override
  List<Object?> get props => [
    trackId,
    title,
    artist,
    album,
    durationMs,
    playNext,
  ];
}

/// Removes a track from the queue.
final class MixtapeTrackRemoveRequested extends MixtapeEvent {
  const MixtapeTrackRemoveRequested(this.trackId);

  final String trackId;

  @override
  List<Object?> get props => [trackId];
}

/// Reorders items in the queue.
final class MixtapeQueueReorderRequested extends MixtapeEvent {
  const MixtapeQueueReorderRequested(this.oldIndex, this.newIndex);

  final int oldIndex;
  final int newIndex;

  @override
  List<Object?> get props => [oldIndex, newIndex];
}

/// Casts or removes an upvote for a track.
final class MixtapeTrackVoteRequested extends MixtapeEvent {
  const MixtapeTrackVoteRequested({
    required this.trackId,
    required this.isUpvote,
  });

  final String trackId;
  final bool isUpvote;

  @override
  List<Object?> get props => [trackId, isUpvote];
}

/// Updates host permissions for guests.
final class MixtapePermissionsChanged extends MixtapeEvent {
  const MixtapePermissionsChanged(this.permissions);

  final MixtapePermissions permissions;

  @override
  List<Object?> get props => [permissions];
}

/// Kicks a participant.
final class MixtapeParticipantKicked extends MixtapeEvent {
  const MixtapeParticipantKicked(this.participantId);

  final String participantId;

  @override
  List<Object?> get props => [participantId];
}

/// Renames a participant in the active session.
final class MixtapeParticipantRenameRequested extends MixtapeEvent {
  const MixtapeParticipantRenameRequested({
    required this.participantId,
    required this.newNickname,
  });

  final String participantId;
  final String newNickname;

  @override
  List<Object?> get props => [participantId, newNickname];
}

/// Locks or unlocks a participant's nickname from editing (host only).
final class MixtapeParticipantNameLockToggled extends MixtapeEvent {
  const MixtapeParticipantNameLockToggled({
    required this.participantId,
    required this.isLocked,
  });

  final String participantId;
  final bool isLocked;

  @override
  List<Object?> get props => [participantId, isLocked];
}

/// Sends a playback transport command.
final class MixtapeTransportCommandRequested extends MixtapeEvent {
  const MixtapeTransportCommandRequested({
    required this.command,
    this.seekPositionMs,
  });

  final String command;
  final int? seekPositionMs;

  @override
  List<Object?> get props => [command, seekPositionMs];
}

/// Starts scanning for nearby Mixtape sessions on the Wi-Fi.
final class MixtapeDiscoveryStarted extends MixtapeEvent {
  const MixtapeDiscoveryStarted();
}

/// Stops scanning for nearby sessions.
final class MixtapeDiscoveryStopped extends MixtapeEvent {
  const MixtapeDiscoveryStopped();
}

/// Searches host's catalog for tracks.
final class MixtapeCatalogSearchRequested extends MixtapeEvent {
  const MixtapeCatalogSearchRequested(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Clears active error notification.
final class MixtapeClearError extends MixtapeEvent {
  const MixtapeClearError();
}

/// Internal: session updated stream tick.
final class MixtapeSessionUpdated extends MixtapeEvent {
  const MixtapeSessionUpdated(this.session);

  final MixtapeSession? session;

  @override
  List<Object?> get props => [session];
}

/// Internal: discovered services updated.
final class MixtapeDiscoveredServicesUpdated extends MixtapeEvent {
  const MixtapeDiscoveredServicesUpdated(this.services);

  final List<DiscoveredMixtapeService> services;

  @override
  List<Object?> get props => [services];
}

/// Internal: error received from stream.
final class MixtapeErrorOccurred extends MixtapeEvent {
  const MixtapeErrorOccurred(this.error);

  final String error;

  @override
  List<Object?> get props => [error];
}
