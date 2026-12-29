// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/mixtape/data/services/mixtape_discovery_service.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_session.dart';
import 'package:equatable/equatable.dart';

/// State of the Mixtape collaborative session.
class MixtapeState extends Equatable {
  const MixtapeState({
    this.session,
    this.localParticipant,
    this.discoveredServices = const [],
    this.isConnecting = false,
    this.isScanning = false,
    this.errorMessage,
    this.searchResults = const [],
    this.isSearching = false,
  });

  /// Currently active session, if any.
  final MixtapeSession? session;

  /// Identity of the local device's participant within this session.
  final MixtapeParticipant? localParticipant;

  /// Discovered nearby sessions on the local network.
  final List<DiscoveredMixtapeService> discoveredServices;

  /// Whether a connection attempt is in progress.
  final bool isConnecting;

  /// Whether mDNS scan is currently running.
  final bool isScanning;

  /// User-facing error message.
  final String? errorMessage;

  /// Results from searching the host catalog.
  final List<Map<String, dynamic>> searchResults;

  /// Whether a catalog search query is executing.
  final bool isSearching;

  /// Whether this client is hosting the session.
  bool get isHosting => session?.isHost ?? false;

  /// Whether this client is a joined guest.
  bool get isJoined => session != null && !session!.isHost;

  /// Whether currently part of any active session.
  bool get isInSession => session != null;

  /// Creates a copy with optionally updated fields.
  MixtapeState copyWith({
    MixtapeSession? session,
    bool clearSession = false,
    MixtapeParticipant? localParticipant,
    bool clearLocalParticipant = false,
    List<DiscoveredMixtapeService>? discoveredServices,
    bool? isConnecting,
    bool? isScanning,
    String? errorMessage,
    bool clearError = false,
    List<Map<String, dynamic>>? searchResults,
    bool? isSearching,
  }) {
    return MixtapeState(
      session: clearSession ? null : (session ?? this.session),
      localParticipant: clearLocalParticipant
          ? null
          : (localParticipant ?? this.localParticipant),
      discoveredServices: discoveredServices ?? this.discoveredServices,
      isConnecting: isConnecting ?? this.isConnecting,
      isScanning: isScanning ?? this.isScanning,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      searchResults: searchResults ?? this.searchResults,
      isSearching: isSearching ?? this.isSearching,
    );
  }

  @override
  List<Object?> get props => [
    session,
    localParticipant,
    discoveredServices,
    isConnecting,
    isScanning,
    errorMessage,
    searchResults,
    isSearching,
  ];
}
