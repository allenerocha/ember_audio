// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_permissions.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_session.dart';

/// Repository interface for Mixtape session lifecycle and collaborative operations.
abstract class MixtapeRepository {
  /// Stream emitting real-time session state updates.
  Stream<MixtapeSession?> get sessionStream;

  /// Stream emitting session errors or notification messages.
  Stream<String> get errorStream;

  /// Current session snapshot, if any.
  MixtapeSession? get currentSession;

  /// Current local participant snapshot, if any.
  MixtapeParticipant? get localParticipant;

  /// Starts hosting an embedded Mixtape server on the local network or Cloudflare relay.
  Future<MixtapeSession> startHosting({
    required String nickname,
    int? avatarColor,
    int port = 8080,
    bool isCloud = false,
    String? customRelayHost,
  });

  /// Shuts down the local server and closes all active participant connections.
  Future<void> stopHosting();

  /// Connects to a host device as a guest.
  Future<MixtapeSession> joinSession({
    required String hostIp,
    required int port,
    required String roomPin,
    required String nickname,
    int? avatarColor,
  });

  /// Disconnects from the current session.
  Future<void> leaveSession();

  /// Adds a track from the host's catalog into the collaborative queue.
  Future<void> addTrackToQueue({
    required String trackId,
    required String title,
    required String artist,
    required String album,
    required int durationMs,
    bool playNext = false,
  });

  /// Removes a track from the collaborative queue.
  Future<void> removeTrackFromQueue(String trackId);

  /// Moves an item in the queue from [oldIndex] to [newIndex].
  Future<void> reorderQueue(int oldIndex, int newIndex);

  /// Casts an upvote or removes a vote on a queued track.
  Future<void> voteTrack({required String trackId, required bool isUpvote});

  /// Sends a playback transport command (play, pause, next, prev, seek).
  Future<void> sendTransportCommand({
    required String command,
    int? seekPositionMs,
  });

  /// Updates host permissions for guests.
  Future<void> updatePermissions(MixtapePermissions permissions);

  /// Kicks a participant from the session.
  Future<void> kickParticipant(String participantId);

  /// Searches the host's indexed tracks for matches.
  Future<List<Map<String, dynamic>>> searchHostCatalog(String query);

  /// Renames a participant in the current session.
  Future<void> renameParticipant({
    required String participantId,
    required String newNickname,
  });

  /// Locks or unlocks a participant's nickname from editing (host only).
  Future<void> setParticipantNameLock({
    required String participantId,
    required bool isLocked,
  });

  /// Verifies and recovers a local Wi-Fi host session (re-binding the HTTP
  /// server and re-advertising mDNS if needed) after app resume.
  Future<void> recoverLocalSessionOnResume();

  /// Disposes resources, closes streams and sockets.
  void dispose();
}
