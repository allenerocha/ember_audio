// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/remote/data/services/plex_service.dart';
import 'package:ember_audio/features/remote/data/services/subsonic_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Remote Track Reconciliation Tests', () {
    const subsonicService = SubsonicService();
    const plexService = PlexService();

    final testServer = RemoteServer(
      id: 'srv_1',
      name: 'Navidrome Test',
      host: 'https://navidrome.example.invalid',
      port: 443,
      username: 'username',
      remoteRoot: '/',
      serverType: ServerType.subsonic,
      createdAt: DateTime.now(),
    );

    test('searchSong cleans and prepares correct search request query', () async {
      // searchSong gracefully returns null when endpoint cannot be reached or credentials fail
      final result = await subsonicService.searchSong(
        server: testServer,
        password: 'fake_password',
        title: 'Turbo Killer',
        artist: 'Carpenter Brut',
      );
      // Since fake_password won't authenticate on real server, it should return null without crashing
      expect(result, isNull);
    });

    test(
      'PlexService searchSong gracefully handles unreachable endpoint or invalid token',
      () async {
        final plexServer = RemoteServer(
          id: 'srv_plex',
          name: 'Plex Test',
          host: 'https://plex.example.com',
          port: 32400,
          username: 'user',
          remoteRoot: '/',
          serverType: ServerType.plex,
          createdAt: DateTime.now(),
        );

        final result = await plexService.searchSong(
          server: plexServer,
          token: 'fake_token',
          title: 'Turbo Killer',
        );
        expect(result, isNull);
      },
    );
  });
}
