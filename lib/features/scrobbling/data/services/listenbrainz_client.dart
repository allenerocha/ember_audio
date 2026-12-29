// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'package:http/http.dart' as http;

/// Client for MetaBrainz ListenBrainz API (v1).
class ListenBrainzClient {
  /// Creates a ListenBrainz client.
  ListenBrainzClient({http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  static const String _baseUrl = 'https://api.listenbrainz.org/1';

  /// Validates a user token against ListenBrainz API.
  /// Returns the username associated with the token if valid.
  Future<String> validateToken(String userToken) async {
    final uri = Uri.parse(
      '$_baseUrl/validate-token',
    ).replace(queryParameters: {'token': userToken.trim()});

    final response = await _httpClient.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Server returned status ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final valid = data['valid'] == true;
    if (!valid) {
      final msg = data['message'] ?? 'Invalid token';
      throw Exception(msg);
    }

    return data['user_name']?.toString() ?? '';
  }

  /// Sends a "playing_now" listen update to ListenBrainz.
  Future<void> submitPlayingNow({
    required String artist,
    required String track,
    String? album,
    required String userToken,
  }) async {
    final uri = Uri.parse('$_baseUrl/submit-listens');
    final trackMetadata = <String, dynamic>{
      'artist_name': artist,
      'track_name': track,
      'additional_info': {
        'submission_client': 'Ember Audio',
        'submission_client_version': '1.0.0',
      },
    };
    if (album != null && album.trim().isNotEmpty) {
      trackMetadata['release_name'] = album.trim();
    }

    final body = jsonEncode({
      'listen_type': 'playing_now',
      'payload': [
        {'track_metadata': trackMetadata},
      ],
    });

    final response = await _httpClient.post(
      uri,
      headers: {
        'Authorization': 'Token ${userToken.trim()}',
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'ListenBrainz playing_now failed with status ${response.statusCode}: ${response.body}',
      );
    }
  }

  /// Submits a completed "single" listen to ListenBrainz.
  Future<void> submitSingle({
    required String artist,
    required String track,
    String? album,
    required int listenedAtSeconds,
    required int durationMs,
    required String userToken,
  }) async {
    final uri = Uri.parse('$_baseUrl/submit-listens');
    final additionalInfo = <String, dynamic>{
      'submission_client': 'Ember Audio',
      'submission_client_version': '1.0.0',
    };
    if (durationMs > 0) {
      additionalInfo['duration_ms'] = durationMs;
    }

    final trackMetadata = <String, dynamic>{
      'artist_name': artist,
      'track_name': track,
      'additional_info': additionalInfo,
    };
    if (album != null && album.trim().isNotEmpty) {
      trackMetadata['release_name'] = album.trim();
    }

    final body = jsonEncode({
      'listen_type': 'single',
      'payload': [
        {'listened_at': listenedAtSeconds, 'track_metadata': trackMetadata},
      ],
    });

    final response = await _httpClient.post(
      uri,
      headers: {
        'Authorization': 'Token ${userToken.trim()}',
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'ListenBrainz submit failed with status ${response.statusCode}: ${response.body}',
      );
    }
  }
}
