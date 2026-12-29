// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

/// Client for Last.fm Audioscrobbler 2.0 API.
class LastFmClient {
  /// Creates a Last.fm client.
  LastFmClient({http.Client? httpClient, String? apiKey, String? apiSecret})
    : apiKey = apiKey ?? const String.fromEnvironment('LASTFM_API_KEY'),
      apiSecret =
          apiSecret ?? const String.fromEnvironment('LASTFM_API_SECRET'),
      _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  /// Last.fm API Key.
  final String apiKey;

  /// Last.fm Shared Secret.
  final String apiSecret;

  /// Whether both API key and secret are configured via environment variables.
  bool get isConfigured => apiKey.isNotEmpty && apiSecret.isNotEmpty;

  static const String _endpoint = 'https://ws.audioscrobbler.com/2.0/';

  /// Computes the MD5 `api_sig` parameter according to Last.fm spec.
  String generateApiSig(Map<String, String> params) {
    final sortedKeys =
        params.keys.where((k) => k != 'format' && k != 'api_sig').toList()
          ..sort();
    final buffer = StringBuffer();
    for (final key in sortedKeys) {
      buffer.write(key);
      buffer.write(params[key]);
    }
    buffer.write(apiSecret);
    return md5.convert(utf8.encode(buffer.toString())).toString();
  }

  /// Authenticates using username and password via `auth.getMobileSession`.
  /// Returns a map with `name` and `key` (session key).
  Future<Map<String, String>> getMobileSession({
    required String username,
    required String password,
  }) async {
    if (!isConfigured) {
      throw Exception(
        'Last.fm API key and secret are not configured. Pass LASTFM_API_KEY and LASTFM_API_SECRET via --dart-define.',
      );
    }
    final params = <String, String>{
      'method': 'auth.getMobileSession',
      'username': username,
      'password': password,
      'api_key': apiKey,
    };
    params['api_sig'] = generateApiSig(params);
    params['format'] = 'json';

    final response = await _httpClient.post(Uri.parse(_endpoint), body: params);

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data.containsKey('error')) {
      final code = data['error'];
      final message = data['message'] ?? 'Authentication failed';
      throw Exception('Last.fm error ($code): $message');
    }

    final session = data['session'] as Map<String, dynamic>?;
    if (session == null || session['key'] == null) {
      throw Exception('Invalid session response from Last.fm');
    }

    return {
      'name': session['name']?.toString() ?? username,
      'key': session['key']?.toString() ?? '',
    };
  }

  /// Sends a "Now Playing" update to Last.fm.
  Future<void> updateNowPlaying({
    required String artist,
    required String track,
    String? album,
    required String sessionKey,
  }) async {
    if (!isConfigured) return;
    final params = <String, String>{
      'method': 'track.updateNowPlaying',
      'artist': artist,
      'track': track,
      'sk': sessionKey,
      'api_key': apiKey,
    };
    if (album != null && album.trim().isNotEmpty) {
      params['album'] = album.trim();
    }
    params['api_sig'] = generateApiSig(params);
    params['format'] = 'json';

    final response = await _httpClient.post(Uri.parse(_endpoint), body: params);

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data.containsKey('error')) {
      final code = data['error'];
      final message = data['message'] ?? 'Failed to update now playing';
      throw Exception('Last.fm error ($code): $message');
    }
  }

  /// Submits a completed scrobble to Last.fm.
  Future<void> scrobble({
    required String artist,
    required String track,
    String? album,
    required int timestampSeconds,
    int? durationSeconds,
    required String sessionKey,
  }) async {
    if (!isConfigured) return;
    final params = <String, String>{
      'method': 'track.scrobble',
      'artist': artist,
      'track': track,
      'timestamp': timestampSeconds.toString(),
      'sk': sessionKey,
      'api_key': apiKey,
    };
    if (album != null && album.trim().isNotEmpty) {
      params['album'] = album.trim();
    }
    if (durationSeconds != null && durationSeconds > 0) {
      params['duration'] = durationSeconds.toString();
    }
    params['api_sig'] = generateApiSig(params);
    params['format'] = 'json';

    final response = await _httpClient.post(Uri.parse(_endpoint), body: params);

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data.containsKey('error')) {
      final code = data['error'];
      final message = data['message'] ?? 'Failed to scrobble track';
      throw Exception('Last.fm error ($code): $message');
    }
  }
}
