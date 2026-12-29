// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:equatable/equatable.dart';

/// Credentials for Last.fm Audioscrobbler.
class LastFmCredential extends Equatable {
  /// Creates Last.fm credentials.
  const LastFmCredential({required this.username, required this.sessionKey});

  /// Last.fm username.
  final String username;

  /// 32-character session key.
  final String sessionKey;

  @override
  List<Object?> get props => [username, sessionKey];
}

/// Credentials for ListenBrainz.
class ListenBrainzCredential extends Equatable {
  /// Creates ListenBrainz credentials.
  const ListenBrainzCredential({required this.username, required this.token});

  /// ListenBrainz username.
  final String username;

  /// ListenBrainz user token.
  final String token;

  @override
  List<Object?> get props => [username, token];
}
