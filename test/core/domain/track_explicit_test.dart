// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:flutter_test/flutter_test.dart';
import 'package:ember_audio/core/domain/entities.dart';

void main() {
  group('Track explicit detection', () {
    test('Track.isTitleExplicit detects various explicit notations', () {
      expect(Track.isTitleExplicit('Song Title (Explicit)'), isTrue);
      expect(Track.isTitleExplicit('Song Title [Explicit]'), isTrue);
      expect(Track.isTitleExplicit('Song Title - Explicit'), isTrue);
      expect(Track.isTitleExplicit('Song Title (Explicit Version)'), isTrue);
      expect(Track.isTitleExplicit('Song Title [Explicit Version]'), isTrue);
      expect(Track.isTitleExplicit('Song Title 【Explicit】'), isTrue);
      expect(Track.isTitleExplicit('Song Title （Explicit）'), isTrue);
      expect(Track.isTitleExplicit('Song Title (explicit)'), isTrue);
      expect(Track.isTitleExplicit('Song Title (EXPLICIT)'), isTrue);

      expect(Track.isTitleExplicit('Clean Song Title'), isFalse);
      expect(Track.isTitleExplicit('Explicitly Good'), isFalse);
      expect(Track.isTitleExplicit(null), isFalse);
      expect(Track.isTitleExplicit(''), isFalse);
    });

    test(
      'Track constructor automatically sets isExplicit if title is explicit',
      () {
        final explicitTrack = Track(
          id: '1',
          title: 'Wild Thoughts (Explicit)',
          artist: 'DJ Khaled',
          album: 'Grateful',
          durationMs: 180000,
          format: 'mp3',
          source: .remote,
          createdAt: DateTime.now(),
          path: 'subsonic://track/1',
          isExplicit: false,
        );
        expect(explicitTrack.isExplicit, isTrue);

        final normalTrack = Track(
          id: '2',
          title: 'Wild Thoughts',
          artist: 'DJ Khaled',
          album: 'Grateful',
          durationMs: 180000,
          format: 'mp3',
          source: .remote,
          createdAt: DateTime.now(),
          path: 'subsonic://track/2',
          isExplicit: false,
        );
        expect(normalTrack.isExplicit, isFalse);

        final taggedTrack = Track(
          id: '3',
          title: 'Wild Thoughts',
          artist: 'DJ Khaled',
          album: 'Grateful',
          durationMs: 180000,
          format: 'mp3',
          source: .remote,
          createdAt: DateTime.now(),
          path: 'subsonic://track/3',
          isExplicit: true,
        );
        expect(taggedTrack.isExplicit, isTrue);
      },
    );

    test('TrackOverview getter automatically resolves isExplicit', () {
      const explicitOverview = TrackOverview(
        id: '1',
        title: 'Rap God [Explicit]',
        artist: 'Eminem',
        album: 'The Marshall Mathers LP2',
        durationMs: 360000,
        format: 'mp3',
        isExplicit: false,
      );
      expect(explicitOverview.isExplicit, isTrue);

      const cleanOverview = TrackOverview(
        id: '2',
        title: 'Rap God',
        artist: 'Eminem',
        album: 'The Marshall Mathers LP2',
        durationMs: 360000,
        format: 'mp3',
        isExplicit: false,
      );
      expect(cleanOverview.isExplicit, isFalse);

      const taggedOverview = TrackOverview(
        id: '3',
        title: 'Rap God',
        artist: 'Eminem',
        album: 'The Marshall Mathers LP2',
        durationMs: 360000,
        format: 'mp3',
        isExplicit: true,
      );
      expect(taggedOverview.isExplicit, isTrue);
    });
  });
}
