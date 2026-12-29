// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'package:ember_audio/features/scrobbling/data/services/listenbrainz_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      Uri.parse('https://api.listenbrainz.org/1/submit-listens'),
    );
  });

  late MockHttpClient mockHttpClient;
  late ListenBrainzClient client;

  setUp(() {
    mockHttpClient = MockHttpClient();
    client = ListenBrainzClient(httpClient: mockHttpClient);
  });

  group('ListenBrainzClient', () {
    test('validateToken returns username when token is valid', () async {
      when(() => mockHttpClient.get(any())).thenAnswer(
        (_) async => http.Response(
          jsonEncode({
            'code': 200,
            'message': 'Token valid.',
            'user_name': 'audiophile_user',
            'valid': true,
          }),
          200,
        ),
      );

      final username = await client.validateToken('my_user_token_123');
      expect(username, equals('audiophile_user'));

      final captured = verify(() => mockHttpClient.get(captureAny())).captured;
      final uri = captured.first as Uri;
      expect(uri.host, equals('api.listenbrainz.org'));
      expect(uri.path, equals('/1/validate-token'));
      expect(uri.queryParameters['token'], equals('my_user_token_123'));
    });

    test('validateToken throws when token is invalid', () async {
      when(() => mockHttpClient.get(any())).thenAnswer(
        (_) async => http.Response(
          jsonEncode({
            'code': 401,
            'message': 'Token is invalid',
            'valid': false,
          }),
          200,
        ),
      );

      expect(
        () => client.validateToken('invalid_token'),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Token is invalid'),
          ),
        ),
      );
    });

    test(
      'submitPlayingNow formats payload conforming to ListenBrainz spec',
      () async {
        when(
          () => mockHttpClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          ),
        ).thenAnswer(
          (_) async => http.Response(jsonEncode({'status': 'ok'}), 200),
        );

        await client.submitPlayingNow(
          artist: 'Radiohead',
          track: 'Paranoid Android',
          album: 'OK Computer',
          userToken: 'token_abc',
        );

        final captured = verify(
          () => mockHttpClient.post(
            any(),
            headers: captureAny(named: 'headers'),
            body: captureAny(named: 'body'),
          ),
        ).captured;

        final headers = captured[0] as Map<String, String>;
        final body = jsonDecode(captured[1] as String) as Map<String, dynamic>;

        expect(headers['Authorization'], equals('Token token_abc'));
        expect(headers['Content-Type'], equals('application/json'));

        expect(body['listen_type'], equals('playing_now'));
        final payload = (body['payload'] as List).first as Map<String, dynamic>;
        final metadata = payload['track_metadata'] as Map<String, dynamic>;
        expect(metadata['artist_name'], equals('Radiohead'));
        expect(metadata['track_name'], equals('Paranoid Android'));
        expect(metadata['release_name'], equals('OK Computer'));
        final info = metadata['additional_info'] as Map<String, dynamic>;
        expect(info['submission_client'], equals('Ember Audio'));
      },
    );

    test(
      'submitSingle formats completed scrobble with timestamp and duration',
      () async {
        when(
          () => mockHttpClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          ),
        ).thenAnswer(
          (_) async => http.Response(jsonEncode({'status': 'ok'}), 200),
        );

        await client.submitSingle(
          artist: 'Radiohead',
          track: 'Karma Police',
          album: 'OK Computer',
          listenedAtSeconds: 1699999999,
          durationMs: 261000,
          userToken: 'token_abc',
        );

        final captured = verify(
          () => mockHttpClient.post(
            any(),
            headers: captureAny(named: 'headers'),
            body: captureAny(named: 'body'),
          ),
        ).captured;

        final body = jsonDecode(captured[1] as String) as Map<String, dynamic>;
        expect(body['listen_type'], equals('single'));

        final payload = (body['payload'] as List).first as Map<String, dynamic>;
        expect(payload['listened_at'], equals(1699999999));

        final metadata = payload['track_metadata'] as Map<String, dynamic>;
        expect(metadata['artist_name'], equals('Radiohead'));
        expect(metadata['track_name'], equals('Karma Police'));
        expect(metadata['release_name'], equals('OK Computer'));

        final info = metadata['additional_info'] as Map<String, dynamic>;
        expect(info['duration_ms'], equals(261000));
        expect(info['submission_client'], equals('Ember Audio'));
      },
    );
  });
}
