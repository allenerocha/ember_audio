// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:equatable/equatable.dart';

/// Represents an anonymous participant in a Mixtape session.
class MixtapeParticipant extends Equatable {
  /// Creates a [MixtapeParticipant].
  MixtapeParticipant({
    required this.id,
    required this.nickname,
    required this.avatarColor,
    this.isHost = false,
    this.isNameLocked = false,
    DateTime? joinedAt,
  }) : joinedAt = joinedAt ?? DateTime.now();

  /// Creates a [MixtapeParticipant] from a JSON map.
  factory MixtapeParticipant.fromJson(Map<String, dynamic> json) {
    return MixtapeParticipant(
      id: json['id'] as String,
      nickname: json['nickname'] as String? ?? 'Anonymous Listener',
      avatarColor: json['avatarColor'] as int? ?? 0xFFE05A47,
      isHost: json['isHost'] as bool? ?? false,
      isNameLocked: json['isNameLocked'] as bool? ?? false,
      joinedAt: json['joinedAt'] != null
          ? DateTime.tryParse(json['joinedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  /// Unique client UUID.
  final String id;

  /// User-chosen or generated nickname.
  final String nickname;

  /// Hex integer color representation for avatars and pills.
  final int avatarColor;

  /// Whether this participant is the master host.
  final bool isHost;

  /// Whether the host has locked this participant's nickname from guest edits.
  final bool isNameLocked;

  /// Timestamp when the participant joined the session.
  final DateTime joinedAt;

  /// Serializes to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nickname': nickname,
      'avatarColor': avatarColor,
      'isHost': isHost,
      'isNameLocked': isNameLocked,
      'joinedAt': joinedAt.toIso8601String(),
    };
  }

  /// Creates a copy with optionally updated fields.
  MixtapeParticipant copyWith({
    String? id,
    String? nickname,
    int? avatarColor,
    bool? isHost,
    bool? isNameLocked,
    DateTime? joinedAt,
  }) {
    return MixtapeParticipant(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      avatarColor: avatarColor ?? this.avatarColor,
      isHost: isHost ?? this.isHost,
      isNameLocked: isNameLocked ?? this.isNameLocked,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    nickname,
    avatarColor,
    isHost,
    isNameLocked,
    joinedAt,
  ];
}
