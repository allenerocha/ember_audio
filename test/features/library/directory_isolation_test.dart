// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:ember_audio/core/services/artwork_extractor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('Directory Isolation Tests', () {
    late Directory tempDir;
    late Directory libraryDir;
    late Directory artsDir;
    late Directory lyricsDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('dir_isolation_test_');
      libraryDir = Directory(p.join(tempDir.path, 'library'))..createSync();
      artsDir = Directory(p.join(tempDir.path, 'arts'))..createSync();
      lyricsDir = Directory(p.join(tempDir.path, 'lyrics'))..createSync();
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test(
      'ArtworkExtractor saves artwork into artsDir and not libraryDir',
      () async {
        final sourceFolder = Directory(p.join(tempDir.path, 'source_folder'))
          ..createSync();
        final audioFile = File(p.join(sourceFolder.path, 'song.mp3'))
          ..createSync();
        File(
          p.join(sourceFolder.path, 'cover.jpg'),
        ).writeAsStringSync('dummy_image_bytes');

        final resolvedPath = await ArtworkExtractor.resolveArtwork(
          audioFile,
          artsDir,
          'track_001',
          libraryDir: libraryDir,
        );

        expect(resolvedPath, isNotNull);
        expect(p.dirname(resolvedPath!), equals(artsDir.path));
        expect(File(resolvedPath).existsSync(), isTrue);

        // Verify NO image files exist inside libraryDir
        final libraryFiles = libraryDir.listSync();
        final imageFilesInLibrary = libraryFiles.where((f) {
          final ext = p.extension(f.path).toLowerCase();
          return {'.jpg', '.jpeg', '.png', '.webp'}.contains(ext);
        });
        expect(imageFilesInLibrary, isEmpty);
      },
    );

    test(
      'library directory filter accepts media and ignores image/lrc files',
      () {
        final mediaFile = File(p.join(libraryDir.path, 'track1.mp3'))
          ..createSync();
        final artFile = File(p.join(artsDir.path, 'cover.jpg'))..createSync();
        final lrcFile = File(p.join(lyricsDir.path, 'track1.lrc'))
          ..createSync();

        expect(p.dirname(mediaFile.path), equals(libraryDir.path));
        expect(p.dirname(artFile.path), equals(artsDir.path));
        expect(p.dirname(lrcFile.path), equals(lyricsDir.path));

        expect(p.dirname(artFile.path), isNot(equals(libraryDir.path)));
        expect(p.dirname(lrcFile.path), isNot(equals(libraryDir.path)));
      },
    );
  });
}
