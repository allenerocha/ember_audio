// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppPathResolver', () {
    const activeDocs =
        '/var/mobile/Containers/Data/Application/NEW_CONTAINER_UUID/Documents';

    setUp(() {
      AppPathResolver.setDocsPath(activeDocs);
    });

    test('re-anchors sandbox target path when file does not exist yet', () {
      const staleSandboxPath =
          '/var/mobile/Containers/Data/Application/D9FF2149-35FD-4F11-B363-0E5BAA1C2966/Documents/podcasts/rss_ep_722ad439-634b-59d5-8ca8-3e3f50e42bfc.mp3';

      final resolved = AppPathResolver.resolve(
        staleSandboxPath,
        docsPath: activeDocs,
      );

      expect(
        resolved,
        '/var/mobile/Containers/Data/Application/NEW_CONTAINER_UUID/Documents/podcasts/rss_ep_722ad439-634b-59d5-8ca8-3e3f50e42bfc.mp3',
      );
    });

    test('re-anchors private var mobile sandbox container paths', () {
      const stalePrivatePath =
          '/private/var/mobile/Containers/Data/Application/OLD_UUID/Documents/library/song.mp3';

      final resolved = AppPathResolver.resolve(
        stalePrivatePath,
        docsPath: activeDocs,
      );

      expect(
        resolved,
        '/var/mobile/Containers/Data/Application/NEW_CONTAINER_UUID/Documents/library/song.mp3',
      );
    });

    test('re-anchors Library and tmp paths', () {
      const staleLibPath =
          '/var/mobile/Containers/Data/Application/OLD_UUID/Library/Caches/artwork.jpg';

      final resolvedLib = AppPathResolver.resolve(
        staleLibPath,
        docsPath: activeDocs,
      );

      expect(
        resolvedLib,
        '/var/mobile/Containers/Data/Application/NEW_CONTAINER_UUID/Library/Caches/artwork.jpg',
      );

      const staleTmpPath =
          '/var/mobile/Containers/Data/Application/OLD_UUID/tmp/ember_dl/temp.mp3';

      final resolvedTmp = AppPathResolver.resolve(
        staleTmpPath,
        docsPath: activeDocs,
      );

      expect(
        resolvedTmp,
        '/var/mobile/Containers/Data/Application/NEW_CONTAINER_UUID/tmp/ember_dl/temp.mp3',
      );
    });

    test(
      'leaves non-sandbox non-existing paths untouched when no marker matches',
      () {
        const customPath = '/custom/nonexistent/storage/music/track.mp3';
        final resolved = AppPathResolver.resolve(
          customPath,
          docsPath: activeDocs,
        );
        expect(resolved, customPath);
      },
    );

    test('returns remote and network URIs immediately without disk stat', () {
      const remoteUri = 'remote://server-123/music/flac/track.flac';
      const httpUri = 'https://subsonic.example.com/rest/stream?id=456';
      const sftpUri = 'sftp://user@host:22/music/track.mp3';

      expect(AppPathResolver.resolve(remoteUri), remoteUri);
      expect(AppPathResolver.resolve(httpUri), httpUri);
      expect(AppPathResolver.resolve(sftpUri), sftpUri);

      expect(AppPathResolver.fileExists(remoteUri), isFalse);
      expect(AppPathResolver.fileExists(httpUri), isFalse);
    });

    group('safeArtistName', () {
      test(
        'preserves Unicode and Kanji characters without filename collisions',
        () {
          final ohmura = AppPathResolver.safeArtistName('大村孝佳');
          final matsumoto = AppPathResolver.safeArtistName('松本孝弘');

          expect(ohmura, equals('大村孝佳'));
          expect(matsumoto, equals('松本孝弘'));
          expect(ohmura, isNot(equals(matsumoto)));
        },
      );

      test('sanitizes illegal path and filesystem characters', () {
        expect(AppPathResolver.safeArtistName('AC/DC'), equals('AC_DC'));
        expect(
          AppPathResolver.safeArtistName('Artist: Subtitle'),
          equals('Artist_ Subtitle'),
        );
        expect(AppPathResolver.safeArtistName('Who?'), equals('Who_'));
        expect(
          AppPathResolver.safeArtistName('Trailing Dot.'),
          equals('Trailing Dot'),
        );
      });

      test('handles empty and whitespace strings gracefully', () {
        expect(AppPathResolver.safeArtistName(''), equals('unknown_artist'));
        expect(AppPathResolver.safeArtistName('   '), equals('unknown_artist'));
      });
    });
  });
}
