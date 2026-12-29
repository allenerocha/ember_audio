// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/remote/data/services/subsonic_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SubsonicService Artist Artwork', () {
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

    test('buildCoverArtUrl builds valid URL for artistId', () {
      final url = subsonicService.buildCoverArtUrl(
        server,
        'pass123',
        '7peI1UuLec7upxJti9qxKM',
      );
      expect(url, contains('/rest/getCoverArt.view'));
      expect(url, contains('id=7peI1UuLec7upxJti9qxKM'));
      expect(url, contains('size=512'));
      expect(url, contains('u=user'));
    });
  });
}
