// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ember_audio/features/library/data/embedded_lyrics_reader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('embedded_lyrics_test');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('readEmbeddedLyrics reads FLAC LYRICS without choking on DATE=year', () {
    final flacPath = p.join(tempDir.path, 'track.flac');
    File(flacPath).writeAsBytesSync(
      _buildMinimalFlac(
        comments: const {
          'DATE': '1970',
          'TITLE': 'Test',
          'LYRICS': '[00:01.00]Hello from flac',
        },
      ),
    );

    final lyrics = readEmbeddedLyrics(File(flacPath));

    expect(lyrics, equals('[00:01.00]Hello from flac'));
  });

  test('readEmbeddedLyrics returns null when FLAC has no lyrics', () {
    final flacPath = p.join(tempDir.path, 'no_lyrics.flac');
    File(flacPath).writeAsBytesSync(
      _buildMinimalFlac(comments: const {'DATE': '1970', 'TITLE': 'Test'}),
    );

    expect(readEmbeddedLyrics(File(flacPath)), isNull);
  });
}

/// Builds a tiny valid-enough FLAC with STREAMINFO + VORBIS_COMMENT blocks.
Uint8List _buildMinimalFlac({required Map<String, String> comments}) {
  final builder = BytesBuilder();
  builder.add(ascii.encode('fLaC'));

  // STREAMINFO (type 0), not last, length 34 — zeros are fine for this reader.
  builder.add([0x00, 0x00, 0x00, 0x22]);
  builder.add(Uint8List(34));

  final commentBlock = _buildVorbisCommentBlock(comments);
  // VORBIS_COMMENT (type 4), last block
  final length = commentBlock.length;
  builder.add([
    0x84, // last=1, type=4
    (length >> 16) & 0xFF,
    (length >> 8) & 0xFF,
    length & 0xFF,
  ]);
  builder.add(commentBlock);

  return builder.toBytes();
}

Uint8List _buildVorbisCommentBlock(Map<String, String> comments) {
  final builder = BytesBuilder();
  const vendor = 'ember_test';
  final vendorBytes = utf8.encode(vendor);
  builder.add(_uint32LE(vendorBytes.length));
  builder.add(vendorBytes);
  builder.add(_uint32LE(comments.length));
  for (final entry in comments.entries) {
    final comment = utf8.encode('${entry.key}=${entry.value}');
    builder.add(_uint32LE(comment.length));
    builder.add(comment);
  }
  return builder.toBytes();
}

Uint8List _uint32LE(int value) {
  return Uint8List.fromList([
    value & 0xFF,
    (value >> 8) & 0xFF,
    (value >> 16) & 0xFF,
    (value >> 24) & 0xFF,
  ]);
}
