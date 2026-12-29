// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/scrobbling/domain/entities/scrobble_credential.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// Secure credential store for Last.fm and ListenBrainz authentication tokens.
@lazySingleton
class ScrobbleCredentialStore {
  /// Creates the credential store.
  ScrobbleCredentialStore(this._storage);

  final FlutterSecureStorage _storage;

  static const String _keyLastFmUsername = 'scrobble_lastfm_username';
  static const String _keyLastFmSessionKey = 'scrobble_lastfm_session_key';
  static const String _keyListenBrainzUsername =
      'scrobble_listenbrainz_username';
  static const String _keyListenBrainzToken = 'scrobble_listenbrainz_token';

  /// Loads stored Last.fm credentials or null if not authenticated.
  Future<LastFmCredential?> getLastFmCredential() async {
    final username = await _storage.read(key: _keyLastFmUsername);
    final sessionKey = await _storage.read(key: _keyLastFmSessionKey);
    if (username != null &&
        username.isNotEmpty &&
        sessionKey != null &&
        sessionKey.isNotEmpty) {
      return LastFmCredential(username: username, sessionKey: sessionKey);
    }
    return null;
  }

  /// Saves Last.fm credentials to secure storage.
  Future<void> saveLastFmCredential(LastFmCredential credential) async {
    await _storage.write(key: _keyLastFmUsername, value: credential.username);
    await _storage.write(
      key: _keyLastFmSessionKey,
      value: credential.sessionKey,
    );
  }

  /// Clears stored Last.fm credentials.
  Future<void> deleteLastFmCredential() async {
    await _storage.delete(key: _keyLastFmUsername);
    await _storage.delete(key: _keyLastFmSessionKey);
  }

  /// Loads stored ListenBrainz credentials or null if not authenticated.
  Future<ListenBrainzCredential?> getListenBrainzCredential() async {
    final username = await _storage.read(key: _keyListenBrainzUsername);
    final token = await _storage.read(key: _keyListenBrainzToken);
    if (token != null && token.isNotEmpty) {
      return ListenBrainzCredential(username: username ?? '', token: token);
    }
    return null;
  }

  /// Saves ListenBrainz credentials to secure storage.
  Future<void> saveListenBrainzCredential(
    ListenBrainzCredential credential,
  ) async {
    await _storage.write(
      key: _keyListenBrainzUsername,
      value: credential.username,
    );
    await _storage.write(key: _keyListenBrainzToken, value: credential.token);
  }

  /// Clears stored ListenBrainz credentials.
  Future<void> deleteListenBrainzCredential() async {
    await _storage.delete(key: _keyListenBrainzUsername);
    await _storage.delete(key: _keyListenBrainzToken);
  }
}
