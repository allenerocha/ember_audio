// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'dart:typed_data';

import 'package:ember_audio/features/remote/data/services/remote_audio_tag_prober.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const prober = RemoteAudioTagProber();

  group('RemoteAudioTagProber - ID3v2', () {
    Uint8List buildId3v2Tag({
      required int version, // 3 or 4
      required List<int> frames,
    }) {
      final size = frames.length;
      // Synchsafe integer conversion
      final s0 = (size >> 21) & 0x7F;
      final s1 = (size >> 14) & 0x7F;
      final s2 = (size >> 7) & 0x7F;
      final s3 = size & 0x7F;

      return Uint8List.fromList([
        0x49, 0x44, 0x33, // "ID3"
        version, 0x00, // Version
        0x00, // Flags
        s0, s1, s2, s3,
        ...frames,
      ]);
    }

    Uint8List buildTxxxFrame({
      required int version,
      required String description,
      required String value,
    }) {
      final payload = [
        0x00, // ISO-8859-1 encoding
        ...latin1.encode(description),
        0x00, // null delimiter
        ...latin1.encode(value),
      ];
      final size = payload.length;

      final List<int> sizeBytes;
      if (version == 4) {
        sizeBytes = [
          (size >> 21) & 0x7F,
          (size >> 14) & 0x7F,
          (size >> 7) & 0x7F,
          size & 0x7F,
        ];
      } else {
        sizeBytes = [
          (size >> 24) & 0xFF,
          (size >> 16) & 0xFF,
          (size >> 8) & 0xFF,
          size & 0xFF,
        ];
      }

      return Uint8List.fromList([
        ...ascii.encode('TXXX'),
        ...sizeBytes,
        0x00, 0x00, // flags
        ...payload,
      ]);
    }

    Uint8List buildTextFrame({
      required String frameId,
      required int version,
      required String text,
    }) {
      final payload = [
        0x03, // UTF-8 encoding
        ...utf8.encode(text),
      ];
      final size = payload.length;

      final List<int> sizeBytes;
      if (version == 4) {
        sizeBytes = [
          (size >> 21) & 0x7F,
          (size >> 14) & 0x7F,
          (size >> 7) & 0x7F,
          size & 0x7F,
        ];
      } else {
        sizeBytes = [
          (size >> 24) & 0xFF,
          (size >> 16) & 0xFF,
          (size >> 8) & 0xFF,
          size & 0xFF,
        ];
      }

      return Uint8List.fromList([
        ...ascii.encode(frameId),
        ...sizeBytes,
        0x00,
        0x00,
        ...payload,
      ]);
    }

    test('detects explicit tag from ID3v2.3 TXXX ITUNESADVISORY=1', () {
      final frame = buildTxxxFrame(
        version: 3,
        description: 'ITUNESADVISORY',
        value: '1',
      );
      final bytes = buildId3v2Tag(version: 3, frames: frame);

      final result = prober.parseTagBytes(bytes);
      expect(result.isExplicit, isTrue);
      expect(result.rawTags['ITUNESADVISORY'], equals('1'));
    });

    test('detects explicit tag from ID3v2.4 TXXX EXPLICIT=true', () {
      final frame = buildTxxxFrame(
        version: 4,
        description: 'EXPLICIT',
        value: 'true',
      );
      final bytes = buildId3v2Tag(version: 4, frames: frame);

      final result = prober.parseTagBytes(bytes);
      expect(result.isExplicit, isTrue);
      expect(result.rawTags['EXPLICIT'], equals('true'));
    });

    test('parses standard metadata frames (TIT2, TPE1, TALB)', () {
      final titleFrame = buildTextFrame(
        frameId: 'TIT2',
        version: 3,
        text: 'Song Title',
      );
      final artistFrame = buildTextFrame(
        frameId: 'TPE1',
        version: 3,
        text: 'Artist Name',
      );
      final bytes = buildId3v2Tag(
        version: 3,
        frames: [...titleFrame, ...artistFrame],
      );

      final result = prober.parseTagBytes(bytes);
      expect(result.isExplicit, isFalse);
      expect(result.rawTags['TITLE'], equals('Song Title'));
      expect(result.rawTags['ARTIST'], equals('Artist Name'));
    });

    test('returns isExplicit=false when advisory is 0 or 2 (clean/none)', () {
      final frame = buildTxxxFrame(
        version: 3,
        description: 'ITUNESADVISORY',
        value: '2',
      );
      final bytes = buildId3v2Tag(version: 3, frames: frame);

      final result = prober.parseTagBytes(bytes);
      expect(result.isExplicit, isFalse);
      expect(result.rawTags['ITUNESADVISORY'], equals('2'));
    });

    test(
      'parses USLT unsynchronized lyrics into LYRICS and UNSYNCEDLYRICS',
      () {
        final payload = [
          0x00, // ISO-8859-1
          ...ascii.encode('eng'),
          0x00, // descriptor delimiter
          ...latin1.encode('Hello unsynced lyric line'),
        ];
        final size = payload.length;
        final frame = Uint8List.fromList([
          ...ascii.encode('USLT'),
          (size >> 24) & 0xFF,
          (size >> 16) & 0xFF,
          (size >> 8) & 0xFF,
          size & 0xFF,
          0x00,
          0x00,
          ...payload,
        ]);
        final bytes = buildId3v2Tag(version: 3, frames: frame);
        final result = prober.parseTagBytes(bytes);
        expect(result.rawTags['LYRICS'], equals('Hello unsynced lyric line'));
        expect(
          result.rawTags['UNSYNCEDLYRICS'],
          equals('Hello unsynced lyric line'),
        );
      },
    );

    test('parses SYLT synchronized lyrics into LYRICS and SYNCEDLYRICS', () {
      final lineBytes = latin1.encode('Line 1');
      final payload = [
        0x00, // ISO-8859-1
        ...ascii.encode('eng'),
        0x02, // milliseconds
        0x01, // lyrics
        0x00, // descriptor delimiter
        ...lineBytes,
        0x00, // line delimiter
        0x00, 0x00, 0x07, 0xD0, // 2000 ms
      ];
      final size = payload.length;
      final frame = Uint8List.fromList([
        ...ascii.encode('SYLT'),
        (size >> 24) & 0xFF,
        (size >> 16) & 0xFF,
        (size >> 8) & 0xFF,
        size & 0xFF,
        0x00,
        0x00,
        ...payload,
      ]);
      final bytes = buildId3v2Tag(version: 3, frames: frame);
      final result = prober.parseTagBytes(bytes);
      expect(result.rawTags['SYNCEDLYRICS'], equals('[00:02.00] Line 1'));
      expect(result.rawTags['LYRICS'], equals('[00:02.00] Line 1'));
    });
  });

  group('RemoteAudioTagProber - FLAC', () {
    Uint8List buildFlacVorbisBlock({required List<String> comments}) {
      final vendor = utf8.encode('reference libFLAC 1.4.0');
      final vendorBytes = [
        vendor.length & 0xFF,
        (vendor.length >> 8) & 0xFF,
        (vendor.length >> 16) & 0xFF,
        (vendor.length >> 24) & 0xFF,
        ...vendor,
      ];

      final commentPayload = <int>[];
      for (final c in comments) {
        final encoded = utf8.encode(c);
        commentPayload.addAll([
          encoded.length & 0xFF,
          (encoded.length >> 8) & 0xFF,
          (encoded.length >> 16) & 0xFF,
          (encoded.length >> 24) & 0xFF,
          ...encoded,
        ]);
      }

      final vorbisBytes = [
        ...vendorBytes,
        comments.length & 0xFF,
        (comments.length >> 8) & 0xFF,
        (comments.length >> 16) & 0xFF,
        (comments.length >> 24) & 0xFF,
        ...commentPayload,
      ];

      final blockLen = vorbisBytes.length;
      return Uint8List.fromList([
        0x66, 0x4C, 0x61, 0x43, // "fLaC"
        0x84, // isLast=true, type=4 (Vorbis comment)
        (blockLen >> 16) & 0xFF,
        (blockLen >> 8) & 0xFF,
        blockLen & 0xFF,
        ...vorbisBytes,
      ]);
    }

    test('detects explicit tag from FLAC Vorbis comment EXPLICIT=1', () {
      final bytes = buildFlacVorbisBlock(
        comments: ['TITLE=My Song', 'ARTIST=Sample Artist', 'EXPLICIT=1'],
      );

      final result = prober.parseTagBytes(bytes);
      expect(result.isExplicit, isTrue);
      expect(result.rawTags['EXPLICIT'], equals('1'));
      expect(result.rawTags['TITLE'], equals('My Song'));
      expect(result.rawTags['ARTIST'], equals('Sample Artist'));
    });

    test('detects explicit tag from FLAC Vorbis comment ITUNESADVISORY=1', () {
      final bytes = buildFlacVorbisBlock(
        comments: ['ITUNESADVISORY=1', 'LYRICS=These are lyrics'],
      );

      final result = prober.parseTagBytes(bytes);
      expect(result.isExplicit, isTrue);
      expect(result.rawTags['ITUNESADVISORY'], equals('1'));
      expect(result.rawTags['LYRICS'], equals('These are lyrics'));
      expect(result.rawTags['UNSYNCEDLYRICS'], equals('These are lyrics'));
    });

    test('detects SYNCEDLYRICS from FLAC Vorbis comment', () {
      final bytes = buildFlacVorbisBlock(
        comments: [
          'TITLE=Test Song',
          'SYNCEDLYRICS=[00:15.00]FLAC Synced Lyric',
        ],
      );
      final result = prober.parseTagBytes(bytes);
      expect(
        result.rawTags['SYNCEDLYRICS'],
        equals('[00:15.00]FLAC Synced Lyric'),
      );
      expect(result.rawTags['LYRICS'], equals('[00:15.00]FLAC Synced Lyric'));
    });
  });

  group('RemoteAudioTagProber - MP4 / M4A', () {
    test('detects explicit tag from MP4 rtng rating atom', () {
      // Structure: [size][ftyp][size][moov] ... [size][rtng][size][data][4 flags][4 locale][1 rating byte]
      final dataAtom = [
        0x00, 0x00, 0x00, 0x11, // size: 17 bytes
        0x64, 0x61, 0x74, 0x61, // "data"
        0x00, 0x00, 0x00, 0x15, // type flags
        0x00, 0x00, 0x00, 0x00, // locale
        0x01, // rating: 1 = explicit
      ];
      final rtngAtom = [
        0x00, 0x00, 0x00, 0x19, // size: 25 bytes
        0x72, 0x74, 0x6E, 0x67, // "rtng"
        ...dataAtom,
      ];
      final bytes = Uint8List.fromList([
        0x00, 0x00, 0x00, 0x14, // size: 20
        0x66, 0x74, 0x79, 0x70, // "ftyp"
        0x4D, 0x34, 0x41, 0x20, // "M4A "
        0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00,
        ...rtngAtom,
      ]);

      final result = prober.parseTagBytes(bytes);
      expect(result.isExplicit, isTrue);
      expect(result.rawTags['ITUNESADVISORY'], equals('1'));
    });

    test('detects lyrics tag from MP4 ©lyr atom', () {
      const lyricsStr = '[00:05.00]MP4 Synced Lyric';
      final lyricsBytes = utf8.encode(lyricsStr);
      final dataSize = 16 + lyricsBytes.length;
      final lyrSize = 8 + dataSize;
      final bytes = Uint8List.fromList([
        0x00, 0x00, 0x00, 0x14, // size: 20
        0x66, 0x74, 0x79, 0x70, // "ftyp"
        0x4D, 0x34, 0x41, 0x20, // "M4A "
        0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00,
        // ©lyr atom
        (lyrSize >> 24) & 0xFF,
        (lyrSize >> 16) & 0xFF,
        (lyrSize >> 8) & 0xFF,
        lyrSize & 0xFF,
        0xA9, 0x6C, 0x79, 0x72, // '©lyr'
        // 'data' atom
        (dataSize >> 24) & 0xFF,
        (dataSize >> 16) & 0xFF,
        (dataSize >> 8) & 0xFF,
        dataSize & 0xFF,
        0x64, 0x61, 0x74, 0x61, // 'data'
        0x00, 0x00, 0x00, 0x01, // flags / type UTF-8
        0x00, 0x00, 0x00, 0x00, // locale
        ...lyricsBytes,
      ]);

      final result = prober.parseTagBytes(bytes);
      expect(result.rawTags['LYRICS'], equals(lyricsStr));
      expect(result.rawTags['SYNCEDLYRICS'], equals(lyricsStr));
    });
  });

  group('RemoteAudioTagProber - HTTP Stream Probing', () {
    test('probes stream with Range header and parses 206 response', () async {
      // Build a sample ID3 tag with explicit frame
      final payload = [
        0x00,
        ...latin1.encode('ITUNESADVISORY'),
        0x00,
        ...latin1.encode('1'),
      ];
      final size = payload.length;
      final frame = [
        ...ascii.encode('TXXX'),
        (size >> 24) & 0xFF,
        (size >> 16) & 0xFF,
        (size >> 8) & 0xFF,
        size & 0xFF,
        0x00,
        0x00,
        ...payload,
      ];
      final totalSize = frame.length;
      final fakeAudio = Uint8List.fromList([
        0x49, 0x44, 0x33,
        0x03, 0x00,
        0x00,
        (totalSize >> 21) & 0x7F,
        (totalSize >> 14) & 0x7F,
        (totalSize >> 7) & 0x7F,
        totalSize & 0x7F,
        ...frame,
        ...List.filled(200, 0xFF), // audio payload
      ]);

      final mockClient = MockClient((request) async {
        expect(request.headers['Range'], equals('bytes=0-131071'));
        return http.Response.bytes(
          fakeAudio,
          206,
          headers: {'content-range': 'bytes 0-${fakeAudio.length - 1}/1000000'},
        );
      });

      final result = await prober.probeStream(
        'https://example.com/rest/stream?id=123',
        client: mockClient,
      );

      expect(result.isExplicit, isTrue);
      expect(result.rawTags['ITUNESADVISORY'], equals('1'));
    });

    test('gracefully handles network error', () async {
      final mockClient = MockClient((request) async {
        throw http.ClientException('Connection reset');
      });

      final result = await prober.probeStream(
        'https://example.com/rest/stream?id=fail',
        client: mockClient,
      );

      expect(result.isExplicit, isFalse);
      expect(result.rawTags, isEmpty);
    });
  });
}
