// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/database/app_database.dart'
    show VisualizerStyle;
import 'package:ember_audio/features/player/presentation/widgets/audio_visualizer.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_episode.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_feed.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RssEpisode.toTrack artwork resolution', () {
    final now = DateTime.utc(2026, 1, 1);
    final feed = RssFeed(
      id: 'feed_1',
      url: 'https://example.com/feed.xml',
      title: 'Podcast Show',
      author: 'Host',
      imageUrl: 'https://example.com/feed_art.jpg',
      createdAt: now,
    );

    test('uses episode imageUrl when non-empty', () {
      final ep = RssEpisode(
        id: 'ep_1',
        feedId: 'feed_1',
        title: 'Episode 1',
        audioUrl: 'https://example.com/ep1.mp3',
        imageUrl: 'https://example.com/ep1_art.jpg',
        createdAt: now,
      );

      final track = ep.toTrack(feed);
      expect(track.artworkPath, 'https://example.com/ep1_art.jpg');
      expect(track.smallArtworkPath, 'https://example.com/ep1_art.jpg');
      expect(track.mediumArtworkPath, 'https://example.com/ep1_art.jpg');
      expect(track.largeArtworkPath, 'https://example.com/ep1_art.jpg');
    });

    test(
      'falls back to feed imageUrl when episode imageUrl is empty or whitespace',
      () {
        final ep = RssEpisode(
          id: 'ep_2',
          feedId: 'feed_1',
          title: 'Episode 2',
          audioUrl: 'https://example.com/ep2.mp3',
          imageUrl: '   ',
          createdAt: now,
        );

        final track = ep.toTrack(feed);
        expect(track.artworkPath, 'https://example.com/feed_art.jpg');
        expect(track.smallArtworkPath, 'https://example.com/feed_art.jpg');
        expect(track.mediumArtworkPath, 'https://example.com/feed_art.jpg');
        expect(track.largeArtworkPath, 'https://example.com/feed_art.jpg');
      },
    );

    test('falls back to feed imageUrl when episode imageUrl is null', () {
      final ep = RssEpisode(
        id: 'ep_3',
        feedId: 'feed_1',
        title: 'Episode 3',
        audioUrl: 'https://example.com/ep3.mp3',
        imageUrl: null,
        createdAt: now,
      );

      final track = ep.toTrack(feed);
      expect(track.artworkPath, 'https://example.com/feed_art.jpg');
    });
  });

  group('AudioVisualizer widget', () {
    testWidgets(
      'mounts and renders albumArtBars with network artworkPath without error',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: const Scaffold(
              body: SizedBox(
                width: 300,
                height: 300,
                child: AudioVisualizer(
                  style: VisualizerStyle.albumArtBars,
                  amplitudes: [0.1, 0.4, 0.8, 0.5, 0.2],
                  artworkPath: 'https://example.com/art.jpg',
                ),
              ),
            ),
          ),
        );

        expect(find.byType(AudioVisualizer), findsOneWidget);
        expect(find.byType(CustomPaint), findsWidgets);
      },
    );
  });
}
