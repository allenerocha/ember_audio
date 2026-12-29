// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/remote/data/services/remote_stream_resolver.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('remote_stream_test_');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          if (methodCall.method == 'getApplicationCacheDirectory' ||
              methodCall.method == 'getApplicationDocumentsDirectory' ||
              methodCall.method == 'getTemporaryDirectory') {
            return tempDir.path;
          }
          return null;
        });
  });

  tearDown(() async {
    try {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    } catch (_) {}
  });

  group('RemoteStreamResolver credential validations', () {
    const resolver = RemoteStreamResolver();

    final testTrack = Track(
      id: 'track_1',
      path: 'remote://server_1/music/song.flac',
      title: 'Song',
      artist: 'Artist',
      album: 'Album',
      durationMs: 180000,
      format: 'flac',
      source: TrackSource.remote,
      createdAt: DateTime(2025, 1, 1),
    );

    final subsonicServerWithUser = RemoteServer(
      id: 'server_1',
      name: 'My Subsonic',
      host: 'https://music.example.com',
      port: 443,
      username: 'testuser',
      remoteRoot: '/',
      serverType: ServerType.subsonic,
      createdAt: DateTime(2025, 1, 1),
    );

    final plexServerWithUser = RemoteServer(
      id: 'server_2',
      name: 'My Plex',
      host: 'https://plex.example.com',
      port: 32400,
      username: 'testuser',
      remoteRoot: '/',
      serverType: ServerType.plex,
      createdAt: DateTime(2025, 1, 1),
    );

    test(
      'throws StateError when resolving Subsonic URI with empty password and non-empty username',
      () async {
        expect(
          () => resolver.resolvePlayableUri(
            track: testTrack,
            server: subsonicServerWithUser,
            password: '',
          ),
          throwsA(isA<StateError>()),
        );
      },
    );

    test(
      'throws StateError when resolving Plex URI with empty token and non-empty username',
      () async {
        expect(
          () => resolver.resolvePlayableUri(
            track: testTrack,
            server: plexServerWithUser,
            password: '',
          ),
          throwsA(isA<StateError>()),
        );
      },
    );

    test(
      'constructs valid authenticated Subsonic URL when password is provided',
      () async {
        final uri = await resolver.resolvePlayableUri(
          track: testTrack,
          server: subsonicServerWithUser,
          password: 'valid_password',
        );
        expect(uri, contains('https://music.example.com/rest/stream.view'));
        expect(uri, contains('u=testuser'));
        expect(uri, contains('t='));
        expect(uri, contains('s='));
      },
    );

    test(
      'constructs valid authenticated Plex URL when token is provided',
      () async {
        final uri = await resolver.resolvePlayableUri(
          track: testTrack,
          server: plexServerWithUser,
          password: 'plex_token_123',
        );
        expect(uri, contains('/library/parts/'));
        expect(uri, contains('X-Plex-Token=plex_token_123'));
      },
    );
  });
}
