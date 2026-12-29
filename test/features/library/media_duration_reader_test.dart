// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ember_audio/features/library/data/media_duration_reader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test(
    'readWavDuration computes length from byte rate and data size',
    () async {
      final file = File(
        '${Directory.systemTemp.path}/ember_wav_duration_test.wav',
      );
      // 16-bit mono PCM @ 44.1 kHz → byteRate = 88200
      // 1.25s of audio → dataSize = 110250
      file.writeAsBytesSync(_buildPcmWav(sampleRate: 44100, durationMs: 1250));
      addTearDown(() {
        if (file.existsSync()) {
          file.deleteSync();
        }
      });

      final duration = await readWavDuration(file);

      expect(duration, isNotNull);
      expect(duration!.inMilliseconds, closeTo(1250, 2));
    },
  );

  test('readWavDuration returns null for non-wav bytes', () async {
    final file = File(
      '${Directory.systemTemp.path}/ember_not_wav_duration_test.bin',
    );
    file.writeAsBytesSync(List<int>.filled(64, 0));
    addTearDown(() {
      if (file.existsSync()) {
        file.deleteSync();
      }
    });

    expect(await readWavDuration(file), isNull);
  });

  test('read on FLAC file extracts both ARTIST and ALBUMARTIST', () async {
    final tempDir = Directory.systemTemp.createTempSync('flac_test');
    final file = File(
      p.join(tempDir.path, 'monstercat_013_awakening_28_alliance.flac'),
    );
    file.writeAsBytesSync(
      _buildFlac(
        sampleRate: 44100,
        totalSamples: 44100 * 2, // 2 seconds
        comments: [
          'TITLE=Alliance',
          'ARTIST=Televisor',
          'ALBUMARTIST=Monstercat',
          'ALBUM=Monstercat 013 – Awakening',
          'TRACKNUMBER=28',
        ],
      ),
    );
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    const reader = MediaDurationReader();
    final result = await reader.read(file.path, allowMediaKitFallback: false);

    expect(result.title, 'Alliance');
    expect(result.artist, 'Televisor');
    expect(result.albumArtist, 'Monstercat');
    expect(result.album, 'Monstercat 013 – Awakening');
    expect(result.trackNumber, 28);
    expect(result.rawTags['ALBUMARTIST'], 'Monstercat');
    expect(result.rawTags['ARTIST'], 'Televisor');
  });

  test('isExplicitFromTags detects standard explicit tags', () {
    expect(
      MediaDurationReader.isExplicitFromTags({'ITUNESADVISORY': '1'}),
      isTrue,
    );
    expect(
      MediaDurationReader.isExplicitFromTags({'EXPLICIT': 'true'}),
      isTrue,
    );
    expect(
      MediaDurationReader.isExplicitFromTags({'ALBUMARTIST': 'Monstercat'}),
      isFalse,
    );
  });

  test('sanitizeTagValue strips null characters and trims whitespace', () {
    expect(MediaDurationReader.sanitizeTagValue('Test\u0000'), 'Test');
    expect(
      MediaDurationReader.sanitizeTagValue('\u0000Artist Name\u0000'),
      'Artist Name',
    );
    expect(
      MediaDurationReader.sanitizeTagValue(
        '  Value with null\u0000 and spaces  ',
      ),
      'Value with null and spaces',
    );
    expect(MediaDurationReader.sanitizeTagValue('\u0000'), '');
    expect(MediaDurationReader.sanitizeTagValue(''), '');
  });

  test('read on FLAC file strips null characters from tags', () async {
    final tempDir = Directory.systemTemp.createTempSync('flac_null_test');
    final file = File(p.join(tempDir.path, 'null_tagged_track.flac'));
    file.writeAsBytesSync(
      _buildFlac(
        sampleRate: 44100,
        totalSamples: 44100,
        comments: [
          'TITLE=Test Title\u0000',
          'ARTIST=Test Artist\u0000',
          'ALBUMARTIST=Label\u0000',
          'ALBUM=Test Album\u0000',
          'GENRE=Electronic\u0000',
          'COMMENT=Some comment\u0000',
        ],
      ),
    );
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    const reader = MediaDurationReader();
    final result = await reader.read(file.path, allowMediaKitFallback: false);

    expect(result.title, 'Test Title');
    expect(result.artist, 'Test Artist');
    expect(result.albumArtist, 'Label');
    expect(result.album, 'Test Album');
    expect(result.rawTags['TITLE'], 'Test Title');
    expect(result.rawTags['ARTIST'], 'Test Artist');
    expect(result.rawTags['ALBUMARTIST'], 'Label');
    expect(result.rawTags['ALBUM'], 'Test Album');
    expect(result.rawTags['GENRE'], 'Electronic');
    expect(result.rawTags['COMMENT'], 'Some comment');
  });

  group('splitGenreList', () {
    test('splits genres concatenated by commas', () {
      expect(MediaDurationReader.splitGenreList('Rock, Pop, Alternative'), [
        'Rock',
        'Pop',
        'Alternative',
      ]);
      expect(MediaDurationReader.splitGenreList('Rock,Pop'), ['Rock', 'Pop']);
    });

    test('splits genres concatenated by pipes', () {
      expect(
        MediaDurationReader.splitGenreList('Electronic | Ambient | Downtempo'),
        ['Electronic', 'Ambient', 'Downtempo'],
      );
      expect(MediaDurationReader.splitGenreList('Metal|Rock'), [
        'Metal',
        'Rock',
      ]);
    });

    test('splits genres concatenated by both commas and pipes', () {
      expect(
        MediaDurationReader.splitGenreList(
          'Rock, Pop | Indie | Alternative, Folk',
        ),
        ['Rock', 'Pop', 'Indie', 'Alternative', 'Folk'],
      );
    });

    test('splits genres with slashes, semicolons, and backslashes', () {
      expect(MediaDurationReader.splitGenreList('Rock / Pop; Indie \\ Folk'), [
        'Rock',
        'Pop',
        'Indie',
        'Folk',
      ]);
    });

    test('splits multiple tags in rawList and removes duplicates', () {
      expect(
        MediaDurationReader.splitGenreList(null, [
          'Rock, Pop',
          'Pop | Jazz',
          'Blues',
        ]),
        ['Rock', 'Pop', 'Jazz', 'Blues'],
      );
    });

    test('handles empty, null, and whitespace inputs', () {
      expect(MediaDurationReader.splitGenreList(null), isEmpty);
      expect(MediaDurationReader.splitGenreList(''), isEmpty);
      expect(MediaDurationReader.splitGenreList('   '), isEmpty);
      expect(MediaDurationReader.splitGenreList(null, []), isEmpty);
      expect(MediaDurationReader.splitGenreList(null, ['', '  ']), isEmpty);
    });

    test('strips null bytes from genre strings', () {
      expect(MediaDurationReader.splitGenreList('Rock\u0000, Pop\u0000'), [
        'Rock',
        'Pop',
      ]);
    });
  });

  test(
    'read on FLAC file splits concatenated genres by comma and pipe',
    () async {
      final tempDir = Directory.systemTemp.createTempSync('flac_genre_test');
      final file = File(p.join(tempDir.path, 'multi_genre_track.flac'));
      file.writeAsBytesSync(
        _buildFlac(
          sampleRate: 44100,
          totalSamples: 44100,
          comments: [
            'TITLE=Genre Test Track',
            'ARTIST=Genre Artist',
            'ALBUM=Genre Album',
            'GENRE=Rock, Pop | Synthwave',
          ],
        ),
      );
      addTearDown(() {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      });

      const reader = MediaDurationReader();
      final result = await reader.read(file.path, allowMediaKitFallback: false);

      expect(result.genre, 'Rock');
      expect(result.genres, ['Rock', 'Pop', 'Synthwave']);
      expect(result.rawTags['GENRE'], 'Rock, Pop | Synthwave');
    },
  );
}

Uint8List _buildPcmWav({required int sampleRate, required int durationMs}) {
  const channels = 1;
  const bitsPerSample = 16;
  final byteRate = sampleRate * channels * bitsPerSample ~/ 8;
  final blockAlign = channels * bitsPerSample ~/ 8;
  final dataSize = (byteRate * durationMs / 1000).round();
  final fileSizeMinusEight = 36 + dataSize;

  final bytes = BytesBuilder();
  void writeString(String value) => bytes.add(value.codeUnits);
  void writeUint16(int value) {
    final data = ByteData(2)..setUint16(0, value, Endian.little);
    bytes.add(data.buffer.asUint8List());
  }

  void writeUint32(int value) {
    final data = ByteData(4)..setUint32(0, value, Endian.little);
    bytes.add(data.buffer.asUint8List());
  }

  writeString('RIFF');
  writeUint32(fileSizeMinusEight);
  writeString('WAVE');
  writeString('fmt ');
  writeUint32(16);
  writeUint16(1); // PCM
  writeUint16(channels);
  writeUint32(sampleRate);
  writeUint32(byteRate);
  writeUint16(blockAlign);
  writeUint16(bitsPerSample);
  writeString('data');
  writeUint32(dataSize);
  bytes.add(Uint8List(dataSize));
  return bytes.toBytes();
}

Uint8List _buildFlac({
  required int sampleRate,
  required int totalSamples,
  required List<String> comments,
}) {
  final bytes = BytesBuilder();
  // Header: 'fLaC'
  bytes.add([0x66, 0x4C, 0x61, 0x43]);

  // Block 0: STREAMINFO (blockType 0, length 34, isLast = false)
  bytes.add([0x00, 0x00, 0x00, 0x22]); // 0x22 = 34 bytes
  final streamInfo = ByteData(34);
  streamInfo.setUint16(0, 4096, Endian.big); // min block size
  streamInfo.setUint16(2, 4096, Endian.big); // max block size
  // sample rate 44100 = 0x0AC44, 2 channels (1), 16 bits (15)
  final srChanBits = (44100 << 12) | (1 << 9) | (15 << 4);
  streamInfo.setUint32(
    10,
    (srChanBits << 8) | ((totalSamples >> 32) & 0xFF),
    Endian.big,
  );
  streamInfo.setUint32(14, totalSamples & 0xFFFFFFFF, Endian.big);
  bytes.add(streamInfo.buffer.asUint8List());

  // Block 1: VORBIS_COMMENT (blockType 4, isLast = true)
  final commentBytes = BytesBuilder();
  // vendor string len = 0
  final vLen = ByteData(4)..setUint32(0, 0, Endian.little);
  commentBytes.add(vLen.buffer.asUint8List());
  // comment count
  final cCount = ByteData(4)..setUint32(0, comments.length, Endian.little);
  commentBytes.add(cCount.buffer.asUint8List());
  for (final c in comments) {
    final cUtf8 = utf8.encode(c);
    final cLen = ByteData(4)..setUint32(0, cUtf8.length, Endian.little);
    commentBytes.add(cLen.buffer.asUint8List());
    commentBytes.add(cUtf8);
  }
  final commentBlockData = commentBytes.toBytes();
  final commentBlockLen = commentBlockData.length;
  // Block header: isLast=1 (0x80) | blockType=4 (0x04) = 0x84
  bytes.add([
    0x84,
    (commentBlockLen >> 16) & 0xFF,
    (commentBlockLen >> 8) & 0xFF,
    commentBlockLen & 0xFF,
  ]);
  bytes.add(commentBlockData);

  return bytes.toBytes();
}
