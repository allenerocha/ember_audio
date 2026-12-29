// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:ember_audio/features/scrobbling/data/services/lastfm_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uri.parse('https://ws.audioscrobbler.com/2.0/'));
  });

  late MockHttpClient mockHttpClient;
  late LastFmClient client;

  setUp(() {
    mockHttpClient = MockHttpClient();
    client = LastFmClient(
      httpClient: mockHttpClient,
      apiKey: 'test_api_key',
      apiSecret: 'test_api_secret',
    );
  });

  group('LastFmClient', () {
    test('generateApiSig correctly sorts parameters and computes MD5 hash', () {
      final params = {
        'method': 'track.scrobble',
        'track': 'Closer',
        'artist': 'Nine Inch Nails',
        'timestamp': '1699999999',
        'api_key': 'test_api_key',
        'sk': 'test_session_key',
        'format': 'json', // Should be excluded from signature
      };

      final sig = client.generateApiSig(params);

      // Expected sorted concat:
      // api_keytest_api_keyartistNine Inch Nailsmethodtrack.scrobblesktest_session_keytimestamp1699999999trackClosertest_api_secret
      final expectedString =
          'api_keytest_api_keyartistNine Inch Nailsmethodtrack.scrobblesktest_session_keytimestamp1699999999trackClosertest_api_secret';
      final expectedSig = md5.convert(utf8.encode(expectedString)).toString();

      expect(sig, equals(expectedSig));
    });

    test(
      'getMobileSession returns username and session key on success',
      () async {
        when(
          () => mockHttpClient.post(any(), body: any(named: 'body')),
        ).thenAnswer(
          (_) async => http.Response(
            jsonEncode({
              'session': {
                'name': 'trent_reznor',
                'key': 'session_key_12345',
                'subscriber': 0,
              },
            }),
            200,
          ),
        );

        final result = await client.getMobileSession(
          username: 'trent_reznor',
          password: 'secret_password',
        );

        expect(result['name'], equals('trent_reznor'));
        expect(result['key'], equals('session_key_12345'));

        final captured = verify(
          () => mockHttpClient.post(any(), body: captureAny(named: 'body')),
        ).captured;

        final body = captured.first as Map<String, String>;
        expect(body['method'], equals('auth.getMobileSession'));
        expect(body['username'], equals('trent_reznor'));
        expect(body['api_key'], equals('test_api_key'));
        expect(body['format'], equals('json'));
        expect(body['api_sig'], isNotEmpty);
      },
    );

    test(
      'getMobileSession throws descriptive exception on API error',
      () async {
        when(
          () => mockHttpClient.post(any(), body: any(named: 'body')),
        ).thenAnswer(
          (_) async => http.Response(
            jsonEncode({'error': 4, 'message': 'Invalid authentication token'}),
            200,
          ),
        );

        expect(
          () => client.getMobileSession(
            username: 'wrong_user',
            password: 'wrong_password',
          ),
          throwsA(
            isA<Exception>().having(
              (e) => e.toString(),
              'message',
              contains('Invalid authentication token'),
            ),
          ),
        );
      },
    );

    test('updateNowPlaying sends correct Audioscrobbler 2.0 payload', () async {
      when(
        () => mockHttpClient.post(any(), body: any(named: 'body')),
      ).thenAnswer(
        (_) async => http.Response(
          jsonEncode({
            'nowplaying': {
              'track': {'#text': 'Hurt'},
              'artist': {'#text': 'Nine Inch Nails'},
            },
          }),
          200,
        ),
      );

      await client.updateNowPlaying(
        artist: 'Nine Inch Nails',
        track: 'Hurt',
        album: 'The Downward Spiral',
        sessionKey: 'test_session_key',
      );

      final captured = verify(
        () => mockHttpClient.post(any(), body: captureAny(named: 'body')),
      ).captured;

      final body = captured.first as Map<String, String>;
      expect(body['method'], equals('track.updateNowPlaying'));
      expect(body['artist'], equals('Nine Inch Nails'));
      expect(body['track'], equals('Hurt'));
      expect(body['album'], equals('The Downward Spiral'));
      expect(body['sk'], equals('test_session_key'));
      expect(body['api_key'], equals('test_api_key'));
      expect(body['api_sig'], isNotEmpty);
    });

    test('scrobble sends full payload with timestamp and duration', () async {
      when(
        () => mockHttpClient.post(any(), body: any(named: 'body')),
      ).thenAnswer(
        (_) async => http.Response(
          jsonEncode({
            'scrobbles': {
              '@attr': {'accepted': 1, 'ignored': 0},
            },
          }),
          200,
        ),
      );

      await client.scrobble(
        artist: 'Nine Inch Nails',
        track: 'March of the Pigs',
        album: 'The Downward Spiral',
        timestampSeconds: 1699999999,
        durationSeconds: 178,
        sessionKey: 'test_session_key',
      );

      final captured = verify(
        () => mockHttpClient.post(any(), body: captureAny(named: 'body')),
      ).captured;

      final body = captured.first as Map<String, String>;
      expect(body['method'], equals('track.scrobble'));
      expect(body['artist'], equals('Nine Inch Nails'));
      expect(body['track'], equals('March of the Pigs'));
      expect(body['album'], equals('The Downward Spiral'));
      expect(body['timestamp'], equals('1699999999'));
      expect(body['duration'], equals('178'));
      expect(body['sk'], equals('test_session_key'));
      expect(body['api_key'], equals('test_api_key'));
      expect(body['api_sig'], isNotEmpty);
    });
    test(
      'unconfigured client throws on getMobileSession and skips update/scrobble',
      () async {
        final unconfiguredClient = LastFmClient(
          httpClient: mockHttpClient,
          apiKey: '',
          apiSecret: '',
        );
        expect(unconfiguredClient.isConfigured, isFalse);

        expect(
          () => unconfiguredClient.getMobileSession(
            username: 'user',
            password: 'pass',
          ),
          throwsException,
        );

        await unconfiguredClient.updateNowPlaying(
          artist: 'Artist',
          track: 'Track',
          sessionKey: 'sk',
        );
        await unconfiguredClient.scrobble(
          artist: 'Artist',
          track: 'Track',
          timestampSeconds: 12345,
          sessionKey: 'sk',
        );

        verifyNever(() => mockHttpClient.post(any(), body: any(named: 'body')));
      },
    );
  });
}
