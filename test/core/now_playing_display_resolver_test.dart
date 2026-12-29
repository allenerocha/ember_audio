// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NowPlayingDisplayResolver', () {
    Track track({String? artworkPath}) {
      return Track(
        id: '1',
        path: '/tmp/a.mp3',
        title: 'Song',
        artist: 'Artist',
        album: 'Album',
        durationMs: 1000,
        format: 'mp3',
        artworkPath: artworkPath,
        source: .local,
        createdAt: DateTime.utc(2026),
      );
    }

    test('uses artwork when available', () {
      expect(
        NowPlayingDisplayResolver.resolve(track(artworkPath: '/tmp/cover.jpg')),
        NowPlayingDisplayMode.artwork,
      );
    });

    test('falls back to visualizer when no artwork', () {
      expect(
        NowPlayingDisplayResolver.resolve(track()),
        NowPlayingDisplayMode.visualizer,
      );
    });

    test('uses visualizer when track is null', () {
      expect(
        NowPlayingDisplayResolver.resolve(null),
        NowPlayingDisplayMode.visualizer,
      );
    });

    test('preserves visualizer display mode when track has artwork', () {
      expect(
        NowPlayingDisplayResolver.resolve(
          track(artworkPath: '/tmp/cover.jpg'),
          currentMode: NowPlayingDisplayMode.visualizer,
        ),
        NowPlayingDisplayMode.visualizer,
      );
    });

    test('preserves visualizer display mode when track has no artwork', () {
      expect(
        NowPlayingDisplayResolver.resolve(
          track(),
          currentMode: NowPlayingDisplayMode.visualizer,
        ),
        NowPlayingDisplayMode.visualizer,
      );
    });

    test('uses artwork when currentMode is artwork and track has artwork', () {
      expect(
        NowPlayingDisplayResolver.resolve(
          track(artworkPath: '/tmp/cover.jpg'),
          currentMode: NowPlayingDisplayMode.artwork,
        ),
        NowPlayingDisplayMode.artwork,
      );
    });

    test(
      'falls back to visualizer when currentMode is artwork and track has no artwork',
      () {
        expect(
          NowPlayingDisplayResolver.resolve(
            track(),
            currentMode: NowPlayingDisplayMode.artwork,
          ),
          NowPlayingDisplayMode.visualizer,
        );
      },
    );
  });
}
