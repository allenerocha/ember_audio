// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:equatable/equatable.dart';

/// Represents a track entry in the Mixtape collaborative queue.
class MixtapeQueueItem extends Equatable {
  /// Creates a [MixtapeQueueItem].
  MixtapeQueueItem({
    required this.trackId,
    required this.title,
    required this.artist,
    required this.album,
    required this.durationMs,
    required this.queuedBy,
    this.artworkPath,
    this.artworkUrl,
    DateTime? queuedAt,
    this.voteCount = 0,
    this.voterIds = const {},
  }) : queuedAt = queuedAt ?? DateTime.now();

  /// Creates a [MixtapeQueueItem] from a JSON map.
  factory MixtapeQueueItem.fromJson(Map<String, dynamic> json) {
    return MixtapeQueueItem(
      trackId: json['trackId'] as String,
      title: json['title'] as String,
      artist: json['artist'] as String,
      album: json['album'] as String? ?? '',
      durationMs: json['durationMs'] as int? ?? 0,
      artworkPath: json['artworkPath'] as String?,
      artworkUrl: json['artworkUrl'] as String?,
      queuedBy: MixtapeParticipant.fromJson(
        json['queuedBy'] as Map<String, dynamic>,
      ),
      queuedAt: json['queuedAt'] != null
          ? DateTime.tryParse(json['queuedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      voteCount: json['voteCount'] as int? ?? 0,
      voterIds:
          (json['voterIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toSet() ??
          const {},
    );
  }

  /// Target track ID in the host's database.
  final String trackId;

  /// Track title.
  final String title;

  /// Artist name.
  final String artist;

  /// Album name.
  final String album;

  /// Track duration in milliseconds.
  final int durationMs;

  /// Local path to artwork on the host.
  final String? artworkPath;

  /// HTTP URL to artwork served by the host (for guests).
  final String? artworkUrl;

  /// Participant who queued this track.
  final MixtapeParticipant queuedBy;

  /// Timestamp when the track was added to the queue.
  final DateTime queuedAt;

  /// Current upvote balance.
  final int voteCount;

  /// IDs of participants who voted on this item.
  final Set<String> voterIds;

  /// Serializes to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'trackId': trackId,
      'title': title,
      'artist': artist,
      'album': album,
      'durationMs': durationMs,
      if (artworkPath != null) 'artworkPath': artworkPath,
      if (artworkUrl != null) 'artworkUrl': artworkUrl,
      'queuedBy': queuedBy.toJson(),
      'queuedAt': queuedAt.toIso8601String(),
      'voteCount': voteCount,
      'voterIds': voterIds.toList(),
    };
  }

  /// Creates a copy with optionally updated fields.
  MixtapeQueueItem copyWith({
    String? trackId,
    String? title,
    String? artist,
    String? album,
    int? durationMs,
    String? artworkPath,
    String? artworkUrl,
    MixtapeParticipant? queuedBy,
    DateTime? queuedAt,
    int? voteCount,
    Set<String>? voterIds,
  }) {
    return MixtapeQueueItem(
      trackId: trackId ?? this.trackId,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      durationMs: durationMs ?? this.durationMs,
      artworkPath: artworkPath ?? this.artworkPath,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      queuedBy: queuedBy ?? this.queuedBy,
      queuedAt: queuedAt ?? this.queuedAt,
      voteCount: voteCount ?? this.voteCount,
      voterIds: voterIds ?? this.voterIds,
    );
  }

  @override
  List<Object?> get props => [
    trackId,
    title,
    artist,
    album,
    durationMs,
    artworkPath,
    artworkUrl,
    queuedBy,
    queuedAt,
    voteCount,
    voterIds,
  ];

  /// Constructs a canonical artwork URL bound strictly to the connected
  /// session's host/port/roomPin, ignoring untrusted external URLs or local
  /// filesystem paths that a remote host might inject.
  static String? resolveSafeArtworkUrl({
    required String trackId,
    String? hostIp,
    int? port,
    String? roomPin,
    bool? isCloud,
  }) {
    if (trackId.isEmpty || hostIp == null || hostIp.isEmpty) {
      return null;
    }
    final cloud =
        isCloud ??
        (port == 443 ||
            hostIp == 'api.emberaud.io' ||
            (roomPin != null && roomPin.length >= 6));
    final encodedTrack = Uri.encodeComponent(trackId);
    if (cloud) {
      if (roomPin == null || roomPin.isEmpty) return null;
      return 'https://$hostIp/artworks/${Uri.encodeComponent(roomPin)}/$encodedTrack';
    }
    if (port == null) return null;
    final pinQuery = (roomPin != null && roomPin.isNotEmpty)
        ? '?pin=${Uri.encodeQueryComponent(roomPin)}'
        : '';
    return 'http://$hostIp:$port/api/v1/artworks/$encodedTrack$pinQuery';
  }

  /// Converts this queue item to a domain [Track] for player and UI presentation.
  Track toTrack({String? hostIp, int? port, String? roomPin}) {
    final effectiveArtwork = resolveSafeArtworkUrl(
      trackId: trackId,
      hostIp: hostIp,
      port: port,
      roomPin: roomPin,
    );

    return Track(
      id: trackId,
      path: '',
      title: title,
      artist: artist,
      album: album,
      durationMs: durationMs,
      format: 'remote',
      source: TrackSource.remote,
      createdAt: queuedAt,
      artworkPath: effectiveArtwork,
      smallArtworkPath: effectiveArtwork,
      mediumArtworkPath: effectiveArtwork,
      largeArtworkPath: effectiveArtwork,
    );
  }
}
