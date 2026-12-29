// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/remote/data/services/subsonic_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Remote URL Normalization and Error Handling', () {
    const subsonicService = SubsonicService();

    test(
      'throws FormatException when invalid scheme like httpa is provided',
      () {
        final server = RemoteServer(
          id: 'srv1',
          name: 'Navidrome',
          host: 'httpa://media.example.invalid',
          port: 443,
          username: 'user',
          remoteRoot: '/',
          serverType: ServerType.subsonic,
          createdAt: DateTime.now(),
        );

        expect(
          () => subsonicService.buildStreamUrl(server, 'pass', '123'),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              contains('Invalid URL scheme "httpa"'),
            ),
          ),
        );
      },
    );

    test('listEntries rethrows when host has invalid scheme', () async {
      final server = RemoteServer(
        id: 'srv1',
        name: 'Navidrome',
        host: 'httpa://media.example.invalid',
        port: 443,
        username: 'user',
        remoteRoot: '/',
        serverType: ServerType.subsonic,
        createdAt: DateTime.now(),
      );

      expect(
        () => subsonicService.listEntries(server, 'pass', '/'),
        throwsA(isA<FormatException>()),
      );
    });

    test('ping rethrows when host has invalid scheme', () async {
      final server = RemoteServer(
        id: 'srv1',
        name: 'Navidrome',
        host: 'httpa://media.example.invalid',
        port: 443,
        username: 'user',
        remoteRoot: '/',
        serverType: ServerType.subsonic,
        createdAt: DateTime.now(),
      );

      expect(
        () => subsonicService.ping(server, 'pass'),
        throwsA(isA<FormatException>()),
      );
    });

    test('normalizes valid URL without scheme using port 443 as https', () {
      final server = RemoteServer(
        id: 'srv1',
        name: 'Navidrome',
        host: 'media.example.invalid',
        port: 443,
        username: 'user',
        remoteRoot: '/',
        serverType: ServerType.subsonic,
        createdAt: DateTime.now(),
      );

      final url = subsonicService.buildStreamUrl(server, 'pass', '123');
      expect(url, startsWith('https://media.example.invalid/rest/stream.view'));
    });

    test(
      'normalizes valid URL without scheme using port 4533 as http with port',
      () {
        final server = RemoteServer(
          id: 'srv1',
          name: 'Navidrome',
          host: '192.168.1.100',
          port: 4533,
          username: 'user',
          remoteRoot: '/',
          serverType: ServerType.subsonic,
          createdAt: DateTime.now(),
        );

        final url = subsonicService.buildStreamUrl(server, 'pass', '123');
        expect(url, startsWith('http://192.168.1.100:4533/rest/stream.view'));
      },
    );
  });
}
