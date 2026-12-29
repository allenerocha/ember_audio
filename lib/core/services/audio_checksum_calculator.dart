// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';

/// Utility to calculate a content checksum for audio files that excludes tags and metadata.
class AudioChecksumCalculator {
  const AudioChecksumCalculator._();

  /// Computes a hex SHA-256 checksum for the raw audio payload in [filePath].
  /// Excludes ID3v1/ID3v2 tags, APEv2 tags, FLAC metadata blocks, MP4 mdat payloads, and WAV data chunks.
  static Future<String?> computeChecksum(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return null;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) return null;
      final payload = extractAudioPayload(bytes);
      return sha256.convert(payload).toString();
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'computeChecksum failed for $filePath',
      );
      return null;
    }
  }

  /// Extracts raw audio payload from [bytes] by stripping headers, tags, and container metadata blocks.
  static Uint8List extractAudioPayload(Uint8List bytes) {
    if (bytes.length < 10) return bytes;

    // 1. WAV Container check: "RIFF" ... "WAVE"
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x41 &&
        bytes[10] == 0x56 &&
        bytes[11] == 0x45) {
      int offset = 12;
      while (offset + 8 <= bytes.length) {
        final chunkId = String.fromCharCodes(bytes.sublist(offset, offset + 4));
        final chunkSize =
            bytes[offset + 4] |
            (bytes[offset + 5] << 8) |
            (bytes[offset + 6] << 16) |
            (bytes[offset + 7] << 24);
        final dataStart = offset + 8;
        final dataEnd = (dataStart + chunkSize).clamp(dataStart, bytes.length);
        if (chunkId == 'data') {
          return bytes.sublist(dataStart, dataEnd);
        }
        offset = dataEnd + (chunkSize.isOdd ? 1 : 0);
      }
    }

    // 2. MP4 / M4A Container check: Atom box parsing for 'mdat'
    if (bytes.length >= 8) {
      final firstType = String.fromCharCodes(bytes.sublist(4, 8));
      if (firstType == 'ftyp' ||
          firstType == 'moov' ||
          firstType == 'free' ||
          firstType == 'mdat' ||
          firstType == 'wide') {
        int offset = 0;
        while (offset + 8 <= bytes.length) {
          final boxSize =
              (bytes[offset] << 24) |
              (bytes[offset + 1] << 16) |
              (bytes[offset + 2] << 8) |
              bytes[offset + 3];
          final boxType = String.fromCharCodes(
            bytes.sublist(offset + 4, offset + 8),
          );
          int actualSize = boxSize;
          int headerSize = 8;
          if (boxSize == 1 && offset + 16 <= bytes.length) {
            actualSize = 0;
            for (int i = 0; i < 8; i++) {
              actualSize = (actualSize << 8) | bytes[offset + 8 + i];
            }
            headerSize = 16;
          } else if (boxSize == 0) {
            actualSize = bytes.length - offset;
          }
          if (actualSize < headerSize) break;
          final payloadStart = offset + headerSize;
          final payloadEnd = (offset + actualSize).clamp(
            payloadStart,
            bytes.length,
          );

          if (boxType == 'mdat') {
            return bytes.sublist(payloadStart, payloadEnd);
          }
          offset += actualSize;
        }
      }
    }

    // 3. FLAC Container check: "fLaC"
    if (bytes.length >= 4 &&
        bytes[0] == 0x66 &&
        bytes[1] == 0x4C &&
        bytes[2] == 0x61 &&
        bytes[3] == 0x43) {
      int offset = 4;
      while (offset + 4 <= bytes.length) {
        final header = bytes[offset];
        final isLast = (header & 0x80) != 0;
        final blockLen =
            (bytes[offset + 1] << 16) |
            (bytes[offset + 2] << 8) |
            bytes[offset + 3];
        offset += 4 + blockLen;
        if (isLast) break;
      }
      if (offset < bytes.length) {
        return bytes.sublist(offset);
      }
    }

    // 4. General / MP3 / Tag stripping (ID3v2 header, ID3v1 footer, APEv2 tag)
    int start = 0;
    int end = bytes.length;

    // Check ID3v2 header at start: "ID3"
    if (bytes[0] == 0x49 && bytes[1] == 0x44 && bytes[2] == 0x33) {
      final flags = bytes[5];
      final hasFooter = (flags & 0x10) != 0;
      final size =
          ((bytes[6] & 0x7F) << 21) |
          ((bytes[7] & 0x7F) << 14) |
          ((bytes[8] & 0x7F) << 7) |
          (bytes[9] & 0x7F);
      start = (10 + size + (hasFooter ? 10 : 0)).clamp(0, bytes.length);
    }

    // Check ID3v1 footer at end: 128 bytes starting with "TAG"
    if (end - start >= 128) {
      final tagOffset = end - 128;
      if (bytes[tagOffset] == 0x54 &&
          bytes[tagOffset + 1] == 0x41 &&
          bytes[tagOffset + 2] == 0x47) {
        end = tagOffset;
      }
    }

    // Check APEv2 footer before end / ID3v1: 32 bytes starting with "APETAGEX"
    if (end - start >= 32) {
      final apeOffset = end - 32;
      if (bytes[apeOffset] == 0x41 &&
          bytes[apeOffset + 1] == 0x50 &&
          bytes[apeOffset + 2] == 0x45 &&
          bytes[apeOffset + 3] == 0x54 &&
          bytes[apeOffset + 4] == 0x41 &&
          bytes[apeOffset + 5] == 0x47 &&
          bytes[apeOffset + 6] == 0x45 &&
          bytes[apeOffset + 7] == 0x58) {
        final tagSize =
            bytes[apeOffset + 12] |
            (bytes[apeOffset + 13] << 8) |
            (bytes[apeOffset + 14] << 16) |
            (bytes[apeOffset + 15] << 24);
        end = (end - tagSize).clamp(start, end);
      }
    }

    if (start < end) {
      return bytes.sublist(start, end);
    }

    return bytes;
  }
}
