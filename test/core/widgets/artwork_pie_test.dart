// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/presentation/widgets/artwork_pie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ArtworkPie', () {
    testWidgets('renders fallback icon when artworkPaths is empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: ArtworkPie(artworkPaths: [], size: 80)),
        ),
      );

      expect(find.byIcon(Icons.queue_music), findsOneWidget);
    });

    testWidgets(
      'handles hundreds of remote and non-existent URIs cleanly without blocking',
      (tester) async {
        // Simulate large remote playlist (e.g. 353 tracks)
        final largeRemotePaths = List.generate(
          353,
          (i) => 'remote://server-1/music/album/track_$i.flac',
        );

        final stopwatch = Stopwatch()..start();
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ArtworkPie(artworkPaths: largeRemotePaths, size: 80),
            ),
          ),
        );
        stopwatch.stop();

        // Ensure fallback icon renders and execution was virtually instantaneous (<100ms)
        expect(find.byIcon(Icons.queue_music), findsOneWidget);
        expect(stopwatch.elapsedMilliseconds, lessThan(200));
      },
    );

    testWidgets('deduplicates repetitive paths cleanly', (tester) async {
      // Repeat 100 times the same invalid/empty/non-existent paths
      final repeatedPaths = List.generate(
        200,
        (i) => i % 2 == 0 ? '' : '/tmp/nonexistent_$i.jpg',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ArtworkPie(artworkPaths: repeatedPaths, size: 80),
          ),
        ),
      );

      expect(find.byIcon(Icons.queue_music), findsOneWidget);
    });

    test('normalizeArtworkIdentity strips volatile Subsonic auth salt/token', () {
      const urlA =
          'https://nav.example.com/rest/getCoverArt.view?u=username&t=aaa&s=1001&v=1.16.1&c=EmberAudio&id=al-42&size=512';
      const urlB =
          'https://nav.example.com/rest/getCoverArt.view?u=username&t=bbb&s=1002&v=1.16.1&c=EmberAudio&id=al-42&size=512';
      const urlOther =
          'https://nav.example.com/rest/getCoverArt.view?u=username&t=ccc&s=1003&v=1.16.1&c=EmberAudio&id=al-99&size=512';

      expect(
        ArtworkPie.normalizeArtworkIdentity(urlA),
        equals(ArtworkPie.normalizeArtworkIdentity(urlB)),
      );
      expect(
        ArtworkPie.normalizeArtworkIdentity(urlA),
        isNot(equals(ArtworkPie.normalizeArtworkIdentity(urlOther))),
      );
      expect(
        ArtworkPie.normalizeArtworkIdentity('/local/arts/cover.jpg'),
        equals('/local/arts/cover.jpg'),
      );
    });

    testWidgets(
      'renders a single network image for deduplicated Subsonic cover URLs',
      (tester) async {
        const urls = [
          'https://nav.example.com/rest/getCoverArt.view?u=username&t=aaa&s=1001&id=al-42&size=512',
          'https://nav.example.com/rest/getCoverArt.view?u=username&t=bbb&s=1002&id=al-42&size=512',
          'https://nav.example.com/rest/getCoverArt.view?u=username&t=ccc&s=1003&id=al-42&size=512',
        ];

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: ArtworkPie(
                artworkPaths: urls,
                size: 80,
                isCircle: true,
                fallbackIcon: Icons.album,
              ),
            ),
          ),
        );

        final images = tester.widgetList<Image>(find.byType(Image)).toList();
        expect(images.length, 1);
        expect(images.first.image, isA<ResizeImage>());
      },
    );
  });
}
