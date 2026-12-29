// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:equatable/equatable.dart';

/// Permissions configured by the host for guests in a Mixtape session.
class MixtapePermissions extends Equatable {
  /// Creates a [MixtapePermissions] instance.
  const MixtapePermissions({
    this.guestsCanControlPlayback = false,
    this.guestsCanReorderQueue = true,
    this.guestsCanRemoveTracks = false,
    this.allowGuestSubmissions = true,
  });

  /// Creates a [MixtapePermissions] instance from a JSON map.
  factory MixtapePermissions.fromJson(Map<String, dynamic> json) {
    return MixtapePermissions(
      guestsCanControlPlayback:
          json['guestsCanControlPlayback'] as bool? ?? false,
      guestsCanReorderQueue: json['guestsCanReorderQueue'] as bool? ?? true,
      guestsCanRemoveTracks: json['guestsCanRemoveTracks'] as bool? ?? false,
      allowGuestSubmissions: json['allowGuestSubmissions'] as bool? ?? true,
    );
  }

  /// Whether guests can pause, play, or skip tracks on the host device.
  final bool guestsCanControlPlayback;

  /// Whether guests can reorder tracks in the shared queue.
  final bool guestsCanReorderQueue;

  /// Whether guests can delete items from the shared queue.
  final bool guestsCanRemoveTracks;

  /// Whether guests are allowed to add new tracks to the queue.
  final bool allowGuestSubmissions;

  /// Serializes to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'guestsCanControlPlayback': guestsCanControlPlayback,
      'guestsCanReorderQueue': guestsCanReorderQueue,
      'guestsCanRemoveTracks': guestsCanRemoveTracks,
      'allowGuestSubmissions': allowGuestSubmissions,
    };
  }

  /// Creates a copy with optionally updated fields.
  MixtapePermissions copyWith({
    bool? guestsCanControlPlayback,
    bool? guestsCanReorderQueue,
    bool? guestsCanRemoveTracks,
    bool? allowGuestSubmissions,
  }) {
    return MixtapePermissions(
      guestsCanControlPlayback:
          guestsCanControlPlayback ?? this.guestsCanControlPlayback,
      guestsCanReorderQueue:
          guestsCanReorderQueue ?? this.guestsCanReorderQueue,
      guestsCanRemoveTracks:
          guestsCanRemoveTracks ?? this.guestsCanRemoveTracks,
      allowGuestSubmissions:
          allowGuestSubmissions ?? this.allowGuestSubmissions,
    );
  }

  @override
  List<Object?> get props => [
    guestsCanControlPlayback,
    guestsCanReorderQueue,
    guestsCanRemoveTracks,
    allowGuestSubmissions,
  ];
}
