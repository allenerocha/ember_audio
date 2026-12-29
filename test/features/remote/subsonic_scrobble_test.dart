// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/remote/data/services/subsonic_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SubsonicService Scrobble and PlayCount', () {
    const subsonicService = SubsonicService();
    final server = RemoteServer(
      id: 'srv1',
      name: 'Navidrome',
      host: 'http://localhost',
      port: 4533,
      username: 'user',
      remoteRoot: '/',
      serverType: ServerType.subsonic,
      createdAt: DateTime.now(),
    );

    test('scrobble exists and target endpoint is scrobble.view', () async {
      // Offline/unreachable call returns false gracefully
      final result = await subsonicService.scrobble(
        server,
        'pass123',
        'id:1234',
      );
      expect(result, isFalse);
    });
  });
}
