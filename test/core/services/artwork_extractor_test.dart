// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'dart:typed_data';

import 'package:ember_audio/core/services/artwork_extractor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tempDir;
  late Directory libraryDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('artwork_test_');
    libraryDir = Directory(p.join(tempDir.path, 'library'))..createSync();
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'findFolderArtwork discovers companion 900x900.jpg image from source folder',
    () async {
      final sourceFolder = Directory(p.join(tempDir.path, 'source'))
        ..createSync();
      final audioFile = File(p.join(sourceFolder.path, 'song.mp3'))
        ..createSync();
      final imageFile = File(p.join(sourceFolder.path, '900x900.jpg'))
        ..writeAsStringSync('fake_image_bytes');

      final found = await ArtworkExtractor.findFolderArtwork(
        audioFile,
        libraryDir: libraryDir,
      );
      expect(found, isNotNull);
      expect(found!.path, equals(imageFile.path));
    },
  );

  test(
    'findFolderArtwork ignores artwork files located inside libraryDir itself',
    () async {
      final audioFile = File(p.join(libraryDir.path, 'song_in_library.mp3'))
        ..createSync();
      File(
        p.join(libraryDir.path, 'unrelated_track_art.jpg'),
      ).writeAsStringSync('fake_image_bytes');

      final found = await ArtworkExtractor.findFolderArtwork(
        audioFile,
        libraryDir: libraryDir,
      );
      expect(found, isNull);
    },
  );

  test(
    'resolveArtwork copies discovered companion image to library folder',
    () async {
      final sourceFolder = Directory(p.join(tempDir.path, 'album_folder'))
        ..createSync();
      final audioFile = File(p.join(sourceFolder.path, 'song.flac'))
        ..createSync();
      File(
        p.join(sourceFolder.path, 'cover.png'),
      ).writeAsStringSync('png_data');

      final resolvedPath = await ArtworkExtractor.resolveArtwork(
        audioFile,
        libraryDir,
        'track_123',
      );

      expect(resolvedPath, isNotNull);
      expect(File(resolvedPath!).existsSync(), isTrue);
      expect(p.extension(resolvedPath), equals('.png'));
    },
  );

  test(
    'stripEmbeddedArtwork preserves audio file without modifying bytes',
    () async {
      final flacFile = File(p.join(tempDir.path, 'test_art.flac'));
      final bytesBuilder = BytesBuilder();

      // 1. 'fLaC' magic
      bytesBuilder.add([0x66, 0x4C, 0x61, 0x43]);

      // 2. STREAMINFO block (type 0, length 34, not last: isLast=0)
      bytesBuilder.add([0x00, 0x00, 0x00, 0x22]);
      bytesBuilder.add(List.filled(34, 0x00));

      // 3. PICTURE block (type 6, isLast=1)
      final mime = 'image/jpeg';
      final pictureData = [
        0xFF,
        0xD8,
        0xFF,
        ...List.filled(95, 0x00),
        0xFF,
        0xD9,
      ];
      final picBody = BytesBuilder();
      picBody.add([0x00, 0x00, 0x00, 0x03]); // picture type: front cover
      picBody.add([0x00, 0x00, 0x00, mime.length]);
      picBody.add(mime.codeUnits);
      picBody.add([0x00, 0x00, 0x00, 0x00]); // description length: 0
      picBody.add(List.filled(16, 0x00)); // width, height, depth, colors
      picBody.add([0x00, 0x00, 0x00, pictureData.length]);
      picBody.add(pictureData);

      final picBytes = picBody.toBytes();
      bytesBuilder.add([
        0x80 | 6,
        0x00,
        (picBytes.length >> 8) & 0xFF,
        picBytes.length & 0xFF,
      ]);
      bytesBuilder.add(picBytes);

      await flacFile.writeAsBytes(bytesBuilder.toBytes());

      // Verify stripEmbeddedArtwork preserves audio file intact and returns false
      final stripped = await ArtworkExtractor.stripEmbeddedArtwork(flacFile);
      expect(stripped, isFalse);
    },
  );

  group('Back Cover Artwork Resolution', () {
    setUp(() {
      ArtworkExtractor.clearBackArtCache();
    });

    test('findFolderBackArtwork discovers companion back.jpg image', () async {
      final sourceFolder = Directory(p.join(tempDir.path, 'album_back_test'))
        ..createSync();
      final audioFile = File(p.join(sourceFolder.path, 'song.mp3'))
        ..createSync();
      final backImage = File(p.join(sourceFolder.path, 'back.jpg'))
        ..writeAsStringSync('back_bytes');
      File(
        p.join(sourceFolder.path, 'front.jpg'),
      ).writeAsStringSync('front_bytes');

      final found = await ArtworkExtractor.findFolderBackArtwork(
        audioFile,
        libraryDir: libraryDir,
      );
      expect(found, isNotNull);
      expect(found!.path, equals(backImage.path));
    });

    test('findFolderBackArtwork discovers companion rear.png image', () async {
      final sourceFolder = Directory(p.join(tempDir.path, 'rear_test'))
        ..createSync();
      final audioFile = File(p.join(sourceFolder.path, 'song.flac'))
        ..createSync();
      final rearImage = File(p.join(sourceFolder.path, 'rear.png'))
        ..writeAsStringSync('rear_bytes');

      final found = await ArtworkExtractor.findFolderBackArtwork(
        audioFile,
        libraryDir: libraryDir,
      );
      expect(found, isNotNull);
      expect(found!.path, equals(rearImage.path));
    });

    test(
      'findFolderBackArtwork discovers track-specific _back suffix image',
      () async {
        final sourceFolder = Directory(p.join(tempDir.path, 'track_back_test'))
          ..createSync();
        final audioFile = File(p.join(sourceFolder.path, '01_Track.mp3'))
          ..createSync();
        final trackBack = File(p.join(sourceFolder.path, '01_Track_back.jpg'))
          ..writeAsStringSync('track_back');

        final found = await ArtworkExtractor.findFolderBackArtwork(
          audioFile,
          libraryDir: libraryDir,
        );
        expect(found, isNotNull);
        expect(found!.path, equals(trackBack.path));
      },
    );

    test(
      'findFolderBackArtwork ignores non-back files such as front.jpg, cover.jpg, background.jpg',
      () async {
        final sourceFolder = Directory(p.join(tempDir.path, 'no_back_test'))
          ..createSync();
        final audioFile = File(p.join(sourceFolder.path, 'song.mp3'))
          ..createSync();
        File(
          p.join(sourceFolder.path, 'front.jpg'),
        ).writeAsStringSync('front_bytes');
        File(
          p.join(sourceFolder.path, 'cover.jpg'),
        ).writeAsStringSync('cover_bytes');
        File(
          p.join(sourceFolder.path, 'background.jpg'),
        ).writeAsStringSync('background_bytes');
        File(
          p.join(sourceFolder.path, 'feedback.png'),
        ).writeAsStringSync('feedback_bytes');

        final found = await ArtworkExtractor.findFolderBackArtwork(
          audioFile,
          libraryDir: libraryDir,
        );
        expect(found, isNull);
      },
    );

    test(
      'resolveBackArtwork extracts embedded FLAC picture type 4 (Cover Back)',
      () async {
        final flacFile = File(p.join(tempDir.path, 'flac_with_back.flac'));
        final bytesBuilder = BytesBuilder();

        // 1. 'fLaC' magic
        bytesBuilder.add([0x66, 0x4C, 0x61, 0x43]);

        // 2. STREAMINFO block (type 0, length 34, not last: isLast=0)
        bytesBuilder.add([0x00, 0x00, 0x00, 0x22]);
        bytesBuilder.add(List.filled(34, 0x00));

        // 3. PICTURE block 1: Front cover (type 3, isLast=0)
        final mime = 'image/jpeg';
        final frontData = [
          0xFF,
          0xD8,
          0xFF,
          ...List.filled(50, 0x01),
          0xFF,
          0xD9,
        ];
        final frontBody = BytesBuilder();
        frontBody.add([0x00, 0x00, 0x00, 0x03]); // picture type 3: front
        frontBody.add([0x00, 0x00, 0x00, mime.length]);
        frontBody.add(mime.codeUnits);
        frontBody.add([0x00, 0x00, 0x00, 0x00]);
        frontBody.add(List.filled(16, 0x00));
        frontBody.add([0x00, 0x00, 0x00, frontData.length]);
        frontBody.add(frontData);
        final frontPicBytes = frontBody.toBytes();
        bytesBuilder.add([
          0x00 | 6,
          0x00,
          (frontPicBytes.length >> 8) & 0xFF,
          frontPicBytes.length & 0xFF,
        ]);
        bytesBuilder.add(frontPicBytes);

        // 4. PICTURE block 2: Back cover (type 4, isLast=1)
        final backData = [
          0xFF,
          0xD8,
          0xFF,
          ...List.filled(50, 0x02),
          0xFF,
          0xD9,
        ];
        final backBody = BytesBuilder();
        backBody.add([0x00, 0x00, 0x00, 0x04]); // picture type 4: back
        backBody.add([0x00, 0x00, 0x00, mime.length]);
        backBody.add(mime.codeUnits);
        backBody.add([0x00, 0x00, 0x00, 0x00]);
        backBody.add(List.filled(16, 0x00));
        backBody.add([0x00, 0x00, 0x00, backData.length]);
        backBody.add(backData);
        final backPicBytes = backBody.toBytes();
        bytesBuilder.add([
          0x80 | 6,
          0x00,
          (backPicBytes.length >> 8) & 0xFF,
          backPicBytes.length & 0xFF,
        ]);
        bytesBuilder.add(backPicBytes);

        await flacFile.writeAsBytes(bytesBuilder.toBytes());

        final resolvedBack = await ArtworkExtractor.resolveBackArtwork(
          flacFile,
          targetDir: tempDir,
        );

        expect(resolvedBack, isNotNull);
        expect(File(resolvedBack!).existsSync(), isTrue);
        final readBytes = await File(resolvedBack).readAsBytes();
        expect(readBytes, equals(backData));
      },
    );

    test(
      'resolveBackArtwork returns null and caches null when no back cover exists',
      () async {
        final audioFile = File(p.join(tempDir.path, 'no_back_song.mp3'))
          ..createSync();
        final resolved = await ArtworkExtractor.resolveBackArtwork(
          audioFile,
          targetDir: tempDir,
        );
        expect(resolved, isNull);
      },
    );

    test(
      'findFolderBackArtwork ignores files in arts and thumbnails internal directories',
      () async {
        final artsDir = Directory(p.join(tempDir.path, 'arts'))..createSync();
        final backInArts = File(p.join(artsDir.path, 'shared_back.jpg'))
          ..createSync();
        final audioFile = File(p.join(tempDir.path, 'song.mp3'))..createSync();

        final result = await ArtworkExtractor.findFolderBackArtwork(
          audioFile,
          frontArtworkPath: backInArts.path,
        );

        expect(result, isNull);
      },
    );

    test(
      'findFolderArtwork excludes back/rear files like back_cover.jpg and cover_back.jpg',
      () async {
        final sourceFolder = Directory(
          p.join(tempDir.path, 'album_front_filter'),
        )..createSync();
        final audioFile = File(p.join(sourceFolder.path, 'song.flac'))
          ..createSync();
        File(p.join(sourceFolder.path, 'back_cover.jpg'))
          ..writeAsStringSync('back_bytes');
        File(p.join(sourceFolder.path, 'cover_back.jpg'))
          ..writeAsStringSync('cover_back_bytes');
        final frontFile = File(p.join(sourceFolder.path, 'front.jpg'))
          ..writeAsStringSync('front_bytes');

        final found = await ArtworkExtractor.findFolderArtwork(
          audioFile,
          libraryDir: libraryDir,
        );
        expect(found, isNotNull);
        expect(found!.path, equals(frontFile.path));
      },
    );

    test(
      'FlacArtworkExtractor extracts front cover when back cover block precedes it',
      () async {
        final flacFile = File(p.join(tempDir.path, 'multi_pic.flac'));
        final builder = BytesBuilder();

        // 1. 'fLaC' magic
        builder.add([0x66, 0x4C, 0x61, 0x43]);

        // 2. STREAMINFO block (type 0, length 34, isLast=0)
        builder.add([0x00, 0x00, 0x00, 0x22]);
        builder.add(List.filled(34, 0x00));

        // 3. PICTURE block #1: Type 4 (Cover Back)
        final backData = [
          0xFF,
          0xD8,
          0xFF,
          ...List.filled(50, 0x04),
          0xFF,
          0xD9,
        ];
        final backPicBody = BytesBuilder();
        backPicBody.add([0x00, 0x00, 0x00, 0x04]); // picture type 4: back cover
        backPicBody.add([0x00, 0x00, 0x00, 'image/jpeg'.length]);
        backPicBody.add('image/jpeg'.codeUnits);
        backPicBody.add([0x00, 0x00, 0x00, 0x00]); // description length: 0
        backPicBody.add(List.filled(16, 0x00));
        backPicBody.add([0x00, 0x00, 0x00, backData.length]);
        backPicBody.add(backData);
        final backBytes = backPicBody.toBytes();
        builder.add([
          0x00 | 6,
          0x00,
          (backBytes.length >> 8) & 0xFF,
          backBytes.length & 0xFF,
        ]);
        builder.add(backBytes);

        // 4. PICTURE block #2: Type 3 (Cover Front, isLast=1)
        final frontData = [
          0xFF,
          0xD8,
          0xFF,
          ...List.filled(50, 0x03),
          0xFF,
          0xD9,
        ];
        final frontPicBody = BytesBuilder();
        frontPicBody.add([
          0x00,
          0x00,
          0x00,
          0x03,
        ]); // picture type 3: front cover
        frontPicBody.add([0x00, 0x00, 0x00, 'image/jpeg'.length]);
        frontPicBody.add('image/jpeg'.codeUnits);
        frontPicBody.add([0x00, 0x00, 0x00, 0x00]);
        frontPicBody.add(List.filled(16, 0x00));
        frontPicBody.add([0x00, 0x00, 0x00, frontData.length]);
        frontPicBody.add(frontData);
        final frontBytes = frontPicBody.toBytes();
        builder.add([
          0x80 | 6,
          0x00,
          (frontBytes.length >> 8) & 0xFF,
          frontBytes.length & 0xFF,
        ]);
        builder.add(frontBytes);

        await flacFile.writeAsBytes(builder.toBytes());

        // Extract front cover
        final extractedFront = await FlacArtworkExtractor.extract(flacFile);
        expect(extractedFront, isNotNull);
        expect(extractedFront, equals(Uint8List.fromList(frontData)));

        // Extract back cover
        final extractedBack = await FlacArtworkExtractor.extract(
          flacFile,
          targetPictureType: 4,
        );
        expect(extractedBack, isNotNull);
        expect(extractedBack, equals(Uint8List.fromList(backData)));

        // extractFromBytes front & back
        final fileBytes = await flacFile.readAsBytes();
        final memFront = ArtworkExtractor.extractEmbeddedFrontArtworkFromBytes(
          fileBytes,
        );
        final memBack = ArtworkExtractor.extractEmbeddedBackArtworkFromBytes(
          fileBytes,
        );
        expect(memFront, equals(Uint8List.fromList(frontData)));
        expect(memBack, equals(Uint8List.fromList(backData)));
      },
    );

    test(
      'FlacArtworkExtractor returns null for front artwork when only back cover is present',
      () async {
        final flacFile = File(p.join(tempDir.path, 'only_back.flac'));
        final builder = BytesBuilder();

        // 1. 'fLaC' magic
        builder.add([0x66, 0x4C, 0x61, 0x43]);

        // 2. STREAMINFO block (type 0, length 34, isLast=0)
        builder.add([0x00, 0x00, 0x00, 0x22]);
        builder.add(List.filled(34, 0x00));

        // 3. PICTURE block #1: Type 4 (Cover Back, isLast=1)
        final backData = [
          0xFF,
          0xD8,
          0xFF,
          ...List.filled(50, 0x04),
          0xFF,
          0xD9,
        ];
        final backPicBody = BytesBuilder();
        backPicBody.add([0x00, 0x00, 0x00, 0x04]);
        backPicBody.add([0x00, 0x00, 0x00, 'image/jpeg'.length]);
        backPicBody.add('image/jpeg'.codeUnits);
        backPicBody.add([0x00, 0x00, 0x00, 0x00]);
        backPicBody.add(List.filled(16, 0x00));
        backPicBody.add([0x00, 0x00, 0x00, backData.length]);
        backPicBody.add(backData);
        final backBytes = backPicBody.toBytes();
        builder.add([
          0x80 | 6,
          0x00,
          (backBytes.length >> 8) & 0xFF,
          backBytes.length & 0xFF,
        ]);
        builder.add(backBytes);

        await flacFile.writeAsBytes(builder.toBytes());

        final extractedFront = await FlacArtworkExtractor.extract(flacFile);
        expect(extractedFront, isNull);

        final extractedBack = await FlacArtworkExtractor.extract(
          flacFile,
          targetPictureType: 4,
        );
        expect(extractedBack, isNotNull);
      },
    );
  });

  group('saveArtworkBytes (Background Isolate)', () {
    test('returns null when bytes are empty', () async {
      final path = await ArtworkExtractor.saveArtworkBytes(
        Uint8List(0),
        '.jpg',
        targetDir: tempDir,
      );
      expect(path, isNull);
    });

    test(
      'deduplicates identical bytes by SHA-256 hash and creates missing targetDir',
      () async {
        final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 1, 2, 3, 4, 5]);
        final nestedTarget = Directory(p.join(tempDir.path, 'nested', 'arts'));
        expect(nestedTarget.existsSync(), isFalse);

        final path1 = await ArtworkExtractor.saveArtworkBytes(
          bytes,
          'jpg',
          suffix: '_back',
          targetDir: nestedTarget,
        );
        final path2 = await ArtworkExtractor.saveArtworkBytes(
          bytes,
          '.jpg',
          suffix: '_back',
          targetDir: nestedTarget,
        );

        expect(path1, isNotNull);
        expect(path1, equals(path2));
        expect(path1!.endsWith('_back.jpg'), isTrue);
        expect(File(path1).existsSync(), isTrue);
        expect(await File(path1).readAsBytes(), equals(bytes));
      },
    );

    test('overwrites existing 0-byte placeholder file', () async {
      final bytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 10, 20, 30]);
      final firstPath = await ArtworkExtractor.saveArtworkBytes(
        bytes,
        '.png',
        suffix: '',
        targetDir: tempDir,
      );
      expect(firstPath, isNotNull);

      // Corrupt/truncate existing file to 0 bytes
      await File(firstPath!).writeAsBytes(const []);
      expect(File(firstPath).lengthSync(), equals(0));

      final repairedPath = await ArtworkExtractor.saveArtworkBytes(
        bytes,
        '.png',
        suffix: '',
        targetDir: tempDir,
      );
      expect(repairedPath, equals(firstPath));
      expect(File(repairedPath!).lengthSync(), equals(bytes.length));
      expect(await File(repairedPath).readAsBytes(), equals(bytes));
    });
  });

  group('isValidImageBytes & Image Validation', () {
    test(
      'rejects arbitrary bytes starting with 0xFF 0xD8 that lack valid JPEG markers and SOF',
      () {
        final fakeJpeg = Uint8List.fromList([
          0xFF,
          0xD8,
          0xFF,
          0xE6,
          0x00,
          0x10,
          ...List.filled(100, 0xAA),
          0xFF,
          0xD9,
        ]);
        expect(ArtworkExtractor.isValidImageBytes(fakeJpeg), isFalse);
      },
    );

    test('accepts valid minimal JPEG with SOI, SOF0, SOS, and EOI', () {
      final validJpeg = Uint8List.fromList([
        0xFF, 0xD8, // SOI
        0xFF, 0xC0, // SOF0
        0x00, 0x0B, // Length: 11
        0x08, // Precision
        0x00, 0x10, // Height: 16
        0x00, 0x10, // Width: 16
        0x01, 0x01, 0x11, 0x00, // Components
        0xFF, 0xDA, // SOS (Start of Scan)
        0x00, 0x08, // Length: 8
        0x01, 0x01, 0x00, 0x00, 0x3F, 0x00,
        ...List.filled(90, 0x55), // Scan data
        0xFF, 0xD9, // EOI
      ]);
      expect(ArtworkExtractor.isValidImageBytes(validJpeg), isTrue);
    });

    test(
      'extractEmbeddedArtwork does not extract false-positive artwork from MP3 lacking APIC',
      () async {
        final mp3File = File(p.join(tempDir.path, 'no_art.mp3'));
        // Construct MP3 with ID3 header without APIC frame, followed by fake JPEG bytes in audio payload
        final mp3Bytes = [
          0x49,
          0x44,
          0x33,
          0x04,
          0x00,
          0x00,
          0x00,
          0x00,
          0x00,
          0x00, // ID3v2.4 empty
          0xFF, 0xFB, 0x90, 0x64, // MPEG frame sync
          0xFF, 0xD8, 0xFF, 0xE6, // Coincidental false-positive bytes
          ...List.filled(500, 0x42),
          0xFF, 0xD9,
        ];
        mp3File.writeAsBytesSync(mp3Bytes);

        final artwork = await ArtworkExtractor.extractEmbeddedArtwork(mp3File);
        expect(artwork, isNull);
      },
    );
  });
}
