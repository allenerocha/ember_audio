// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:ember_audio/core/services/audio_checksum_calculator.dart';

void main() {
  group('AudioChecksumCalculator', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('checksum_test_');
    });

    tearDown(() async {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('extractAudioPayload strips ID3v2 header tag at start', () {
      final audioData = Uint8List.fromList(List.generate(100, (i) => i % 256));

      // Construct ID3v2 tag: "ID3", ver=3.0, flags=0, synchsafe size 10 -> total header + payload = 20
      final id3Header = Uint8List.fromList([
        0x49, 0x44, 0x33, // 'I', 'D', '3'
        0x03, 0x00, // v2.3
        0x00, // flags
        0x00, 0x00, 0x00, 0x0A, // size 10 (synchsafe)
        ...List.filled(10, 0xFF), // 10 bytes ID3 payload
      ]);

      final fileWithTag = Uint8List.fromList([...id3Header, ...audioData]);
      final extracted = AudioChecksumCalculator.extractAudioPayload(
        fileWithTag,
      );

      expect(extracted, equals(audioData));
    });

    test('extractAudioPayload strips ID3v1 footer tag at end', () {
      final audioData = Uint8List.fromList(List.generate(200, (i) => i % 256));
      final id3v1Footer = Uint8List.fromList([
        0x54, 0x41, 0x47, // 'T', 'A', 'G'
        ...List.filled(125, 0xAA), // 125 bytes tag data
      ]);

      final fileWithTag = Uint8List.fromList([...audioData, ...id3v1Footer]);
      final extracted = AudioChecksumCalculator.extractAudioPayload(
        fileWithTag,
      );

      expect(extracted, equals(audioData));
    });

    test('computeChecksum yields same hash regardless of ID3 tags', () async {
      final rawAudio = Uint8List.fromList(
        List.generate(300, (i) => (i * 7) % 256),
      );

      final file1Path = '${tempDir.path}/raw.mp3';
      await File(file1Path).writeAsBytes(rawAudio);

      final id3Header = Uint8List.fromList([
        0x49, 0x44, 0x33, 0x04, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x08, // size 8
        ...List.filled(8, 0x77),
      ]);
      final file2Path = '${tempDir.path}/tagged.mp3';
      await File(file2Path).writeAsBytes([...id3Header, ...rawAudio]);

      final checksum1 = await AudioChecksumCalculator.computeChecksum(
        file1Path,
      );
      final checksum2 = await AudioChecksumCalculator.computeChecksum(
        file2Path,
      );

      expect(checksum1, isNotNull);
      expect(checksum2, isNotNull);
      expect(checksum1, equals(checksum2));
    });

    test('extractAudioPayload handles WAV RIFF data chunk', () {
      final pcmSamples = Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8]);
      final wavFile = Uint8List.fromList([
        0x52, 0x49, 0x46, 0x46, // RIFF
        0x24, 0x00, 0x00, 0x00, // size
        0x57, 0x41, 0x56, 0x45, // WAVE
        0x66, 0x6D, 0x74, 0x20, // fmt
        0x10, 0x00, 0x00, 0x00, // size 16
        ...List.filled(16, 0x00),
        0x64, 0x61, 0x74, 0x61, // data
        0x08, 0x00, 0x00, 0x00, // size 8
        ...pcmSamples,
      ]);

      final extracted = AudioChecksumCalculator.extractAudioPayload(wavFile);
      expect(extracted, equals(pcmSamples));
    });
  });
}
