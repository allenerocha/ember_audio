// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:ember_audio/core/domain/lyric.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/features/library/data/media_duration_reader.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

/// Result of probing a remote audio stream for tag headers.
class RemoteTagProbeResult {
  /// Whether the track was flagged as explicit.
  final bool isExplicit;

  /// Parsed raw tag key-value pairs (e.g. ITUNESADVISORY, LYRICS, EXPLICIT).
  final Map<String, String> rawTags;

  /// Constructor.
  const RemoteTagProbeResult({
    this.isExplicit = false,
    this.rawTags = const {},
  });
}

/// Service that performs lightweight HTTP byte-range probes on remote audio
/// streams to extract ID3v2, FLAC Vorbis comments, and MP4 advisory metadata
/// without downloading the entire audio file.
@LazySingleton()
class RemoteAudioTagProber {
  /// Const constructor.
  const RemoteAudioTagProber();

  static bool _isNetworkOrTimeoutError(Object error) {
    return error is TimeoutException ||
        error is SocketException ||
        error is http.ClientException ||
        error is HandshakeException ||
        error is HttpException;
  }

  /// Default probe range: 128 KB.
  static const int defaultProbeBytes = 131072;

  /// Probes the first [maxBytes] of [streamUrl] via an HTTP Range request
  /// and returns parsed metadata and explicit status.
  Future<RemoteTagProbeResult> probeStream(
    String streamUrl, {
    http.Client? client,
    int maxBytes = defaultProbeBytes,
    Duration timeout = const Duration(seconds: 4),
  }) async {
    final httpClient = client ?? http.Client();
    final shouldCloseClient = client == null;
    try {
      final uri = Uri.parse(streamUrl);
      final request = http.Request('GET', uri)
        ..headers['Range'] = 'bytes=0-${maxBytes - 1}';

      final streamedResponse = await httpClient.send(request).timeout(timeout);

      // Collect up to maxBytes from the response stream efficiently using BytesBuilder
      final builder = BytesBuilder(copy: false);
      await for (final chunk in streamedResponse.stream) {
        builder.add(chunk);
        if (builder.length >= maxBytes) {
          break;
        }
      }

      if (builder.isEmpty) return const RemoteTagProbeResult();
      final fullBytes = builder.takeBytes();
      final bytes = fullBytes.length > maxBytes
          ? Uint8List.sublistView(fullBytes, 0, maxBytes)
          : fullBytes;

      return parseTagBytes(bytes);
    } catch (error, stack) {
      if (!_isNetworkOrTimeoutError(error)) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'RemoteAudioTagProber.probeStream failed ($streamUrl)',
        );
      }
      return const RemoteTagProbeResult();
    } finally {
      if (shouldCloseClient) {
        httpClient.close();
      }
    }
  }

  /// Probes the first [maxBytes] of [streamUrl] via an HTTP Range request
  /// and returns the raw bytes downloaded.
  ///
  /// Supports [headers] (e.g. Plex auth token), early exit via [shouldStop],
  /// and defaults to a 4 MB probe window to capture embedded front + back covers.
  Future<Uint8List?> probeStreamBytes(
    String streamUrl, {
    http.Client? client,
    Map<String, String>? headers,
    int maxBytes = 4194304,
    Duration timeout = const Duration(seconds: 8),
    bool Function(Uint8List accumulated)? shouldStop,
  }) async {
    final httpClient = client ?? http.Client();
    final shouldCloseClient = client == null;
    try {
      final uri = Uri.parse(streamUrl);
      final request = http.Request('GET', uri)
        ..headers['Range'] = 'bytes=0-${maxBytes - 1}';
      if (headers != null && headers.isNotEmpty) {
        request.headers.addAll(headers);
      }

      final streamedResponse = await httpClient.send(request).timeout(timeout);

      // Only read payload if successful HTTP 200 or 206 Partial Content
      if (streamedResponse.statusCode != 200 &&
          streamedResponse.statusCode != 206) {
        return null;
      }

      final builder = BytesBuilder(copy: false);
      int lastCheckBytes = 0;
      await for (final chunk in streamedResponse.stream) {
        builder.add(chunk);
        if (builder.length >= maxBytes) {
          break;
        }
        if (shouldStop != null &&
            builder.length >= 32768 &&
            (builder.length - lastCheckBytes >= 131072 ||
                lastCheckBytes == 0)) {
          lastCheckBytes = builder.length;
          final current = builder.toBytes();
          if (shouldStop(current)) {
            break;
          }
        }
      }

      if (builder.isEmpty) return null;
      final fullBytes = builder.takeBytes();
      return fullBytes.length > maxBytes
          ? Uint8List.sublistView(fullBytes, 0, maxBytes)
          : fullBytes;
    } catch (error, stack) {
      if (!_isNetworkOrTimeoutError(error)) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'RemoteAudioTagProber.probeStreamBytes failed ($streamUrl)',
        );
      }
      return null;
    } finally {
      if (shouldCloseClient) {
        httpClient.close();
      }
    }
  }

  /// Parses tag headers from [bytes] in memory.
  RemoteTagProbeResult parseTagBytes(Uint8List bytes) {
    if (bytes.length < 10) {
      return const RemoteTagProbeResult();
    }

    final rawTags = <String, String>{};
    bool isExplicit = false;

    if (_isId3v2(bytes)) {
      _parseId3v2(bytes, rawTags);
    } else if (_isFlac(bytes)) {
      _parseFlac(bytes, rawTags);
    } else if (_isMp4(bytes)) {
      final mp4Explicit = _parseMp4(bytes, rawTags);
      if (mp4Explicit) {
        isExplicit = true;
      }
    }

    if (!isExplicit) {
      isExplicit =
          MediaDurationReader.isExplicitFromTags(rawTags) ||
          MediaDurationReader.isExplicitFromTitle(rawTags['TITLE']);
    }

    final sanitizedRawTags = Map<String, String>.fromEntries(
      rawTags.entries
          .map(
            (e) => MapEntry(
              e.key.toUpperCase().replaceAll('\u0000', '').trim(),
              e.value.replaceAll('\u0000', '').trim(),
            ),
          )
          .where((e) => e.key.isNotEmpty && e.value.isNotEmpty),
    );

    return RemoteTagProbeResult(
      isExplicit: isExplicit,
      rawTags: sanitizedRawTags,
    );
  }

  // ---------------------------------------------------------------------------
  // ID3v2 Parser
  // ---------------------------------------------------------------------------

  bool _isId3v2(Uint8List bytes) {
    return bytes.length >= 10 &&
        bytes[0] == 0x49 && // 'I'
        bytes[1] == 0x44 && // 'D'
        bytes[2] == 0x33; // '3'
  }

  void _parseId3v2(Uint8List bytes, Map<String, String> outTags) {
    final versionMajor = bytes[3]; // e.g. 3 (v2.3) or 4 (v2.4)
    if (versionMajor != 3 && versionMajor != 4) return;

    final flags = bytes[5];
    final hasExtendedHeader = (flags & 0x40) != 0;

    final tagSize =
        ((bytes[6] & 0x7F) << 21) |
        ((bytes[7] & 0x7F) << 14) |
        ((bytes[8] & 0x7F) << 7) |
        (bytes[9] & 0x7F);

    final maxOffset = math.min(10 + tagSize, bytes.length);
    var offset = 10;

    if (hasExtendedHeader && offset + 4 <= maxOffset) {
      final extHeaderSize = versionMajor == 4
          ? (((bytes[offset] & 0x7F) << 21) |
                ((bytes[offset + 1] & 0x7F) << 14) |
                ((bytes[offset + 2] & 0x7F) << 7) |
                (bytes[offset + 3] & 0x7F))
          : ((bytes[offset] << 24) |
                (bytes[offset + 1] << 16) |
                (bytes[offset + 2] << 8) |
                bytes[offset + 3]);
      offset += extHeaderSize;
    }

    while (offset + 10 <= maxOffset) {
      // Padding check
      if (bytes[offset] == 0) break;

      final frameIdBytes = bytes.sublist(offset, offset + 4);
      final isValidAscii = frameIdBytes.every(
        (b) => (b >= 0x41 && b <= 0x5A) || (b >= 0x30 && b <= 0x39),
      );
      if (!isValidAscii) break;

      final frameId = String.fromCharCodes(frameIdBytes);

      final int frameSize = versionMajor == 4
          ? (((bytes[offset + 4] & 0x7F) << 21) |
                ((bytes[offset + 5] & 0x7F) << 14) |
                ((bytes[offset + 6] & 0x7F) << 7) |
                (bytes[offset + 7] & 0x7F))
          : ((bytes[offset + 4] << 24) |
                (bytes[offset + 5] << 16) |
                (bytes[offset + 6] << 8) |
                bytes[offset + 7]);

      if (frameSize <= 0) break;

      final payloadStart = offset + 10;
      final payloadEnd = math.min(payloadStart + frameSize, bytes.length);

      if (payloadStart < payloadEnd) {
        final payload = bytes.sublist(payloadStart, payloadEnd);
        _handleId3v2Frame(frameId, payload, outTags);
      }

      offset += 10 + frameSize;
    }
  }

  void _handleId3v2Frame(
    String frameId,
    Uint8List payload,
    Map<String, String> outTags,
  ) {
    if (payload.isEmpty) return;

    if (frameId == 'TXXX') {
      // User defined text frame: [encoding][description][0x00][value]
      final encoding = payload[0];
      final content = payload.sublist(1);
      final parts = _splitNullTerminated(content, encoding);
      if (parts.isNotEmpty) {
        final rawDesc = parts[0].trim().toUpperCase();
        final desc = rawDesc.replaceAll(' ', '_');
        final val = parts.length > 1 ? parts[1].trim() : '';
        if (desc.isNotEmpty && val.isNotEmpty) {
          outTags[desc] = val;
          if (desc != rawDesc) {
            outTags[rawDesc] = val;
          }

          final norm = desc
              .replaceAll(' ', '')
              .replaceAll('_', '')
              .replaceAll('-', '');
          if (norm == 'SYNCEDLYRICS' || norm == 'SYLT') {
            outTags['SYNCEDLYRICS'] = val;
            outTags.putIfAbsent('LYRICS', () => val);
          } else if (norm == 'UNSYNCEDLYRICS' || norm == 'USLT') {
            outTags['UNSYNCEDLYRICS'] = val;
            outTags.putIfAbsent('LYRICS', () => val);
          } else if (norm == 'LYRICS') {
            outTags['LYRICS'] = val;
            if (LrcParser.parse(val).isSynced) {
              outTags['SYNCEDLYRICS'] = val;
            } else {
              outTags['UNSYNCEDLYRICS'] = val;
            }
          }
        }
      }
    } else if (frameId == 'RVA2' && payload.length >= 4) {
      // Relative volume adjustment frame (ID3v2.4)
      final nullIdx = payload.indexOf(0);
      if (nullIdx >= 0 && nullIdx + 4 <= payload.length) {
        final idStr = latin1.decode(payload.sublist(0, nullIdx)).toLowerCase();
        final channelType = payload[nullIdx + 1];
        // Channel 1 is Master volume
        if (channelType == 1 && nullIdx + 3 < payload.length) {
          final b0 = payload[nullIdx + 2];
          final b1 = payload[nullIdx + 3];
          var rawAdj = (b0 << 8) | b1;
          if (rawAdj >= 32768) rawAdj -= 65536;
          final gainDb = rawAdj / 512.0;
          final key = idStr.contains('album')
              ? 'REPLAYGAIN_ALBUM_GAIN'
              : 'REPLAYGAIN_TRACK_GAIN';
          outTags[key] = '${gainDb.toStringAsFixed(2)} dB';
        }
      }
    } else if (frameId == 'USLT') {
      // Unsynchronized lyrics: [encoding][language(3)][descriptor][0x00][lyrics]
      if (payload.length > 4) {
        final encoding = payload[0];
        final content = payload.sublist(4);
        final parts = _splitNullTerminated(content, encoding);
        String? lyricsText;
        if (parts.length > 1 && parts[1].trim().isNotEmpty) {
          lyricsText = parts[1].trim();
        } else if (parts.isNotEmpty && parts[0].trim().isNotEmpty) {
          lyricsText = parts[0].trim();
        }
        if (lyricsText != null && lyricsText.isNotEmpty) {
          outTags['LYRICS'] = lyricsText;
          if (LrcParser.parse(lyricsText).isSynced) {
            outTags['SYNCEDLYRICS'] = lyricsText;
          } else {
            outTags['UNSYNCEDLYRICS'] = lyricsText;
          }
        }
      }
    } else if (frameId == 'SYLT') {
      // Synchronized lyrics frame
      _parseSyltFrame(payload, outTags);
    } else if (frameId == 'COMM') {
      // Comments: [encoding][language(3)][short desc][0x00][text]
      if (payload.length > 4) {
        final encoding = payload[0];
        final content = payload.sublist(4);
        final parts = _splitNullTerminated(content, encoding);
        final shortDesc = parts.isNotEmpty ? parts[0].trim().toUpperCase() : '';
        final text = parts.length > 1
            ? parts[1].trim()
            : (parts.isNotEmpty ? parts[0].trim() : '');
        if (shortDesc.isNotEmpty && text.isNotEmpty) {
          outTags[shortDesc] = text;
        }
        if (text.isNotEmpty) {
          outTags['COMMENT'] = text;
        }
      }
    } else if (frameId.startsWith('T')) {
      // Standard text frame
      final encoding = payload[0];
      final text = _decodeText(payload.sublist(1), encoding).trim();
      if (text.isNotEmpty) {
        final mappedKey = switch (frameId) {
          'TIT2' => 'TITLE',
          'TPE1' => 'ARTIST',
          'TALB' => 'ALBUM',
          'TRCK' => 'TRACK',
          'TPOS' => 'DISC',
          'TCON' => 'GENRE',
          _ => frameId,
        };
        outTags[mappedKey] = text;
      }
    }
  }

  void _parseSyltFrame(Uint8List payload, Map<String, String> outTags) {
    if (payload.length < 7) return;
    try {
      final encoding = payload[0];
      // payload[1..3] language, payload[4] timestamp format, payload[5] content type
      final tsFormat = payload[4];
      final isUtf16 = encoding == 1 || encoding == 2;
      final delimLen = isUtf16 ? 2 : 1;

      // Skip descriptor null-terminated string starting at index 6
      int offset = 6;
      while (offset + delimLen <= payload.length) {
        if (isUtf16) {
          if (payload[offset] == 0 && payload[offset + 1] == 0) {
            offset += 2;
            break;
          }
          offset += 2;
        } else {
          if (payload[offset] == 0) {
            offset += 1;
            break;
          }
          offset += 1;
        }
      }

      final buffer = StringBuffer();
      while (offset < payload.length) {
        final textStart = offset;
        while (offset + delimLen <= payload.length) {
          if (isUtf16) {
            if (payload[offset] == 0 && payload[offset + 1] == 0) break;
            offset += 2;
          } else {
            if (payload[offset] == 0) break;
            offset += 1;
          }
        }

        final textBytes = payload.sublist(textStart, offset);
        final lineText = _decodeText(textBytes, encoding).trim();
        offset += delimLen;

        if (offset + 4 <= payload.length) {
          final timeMs =
              (payload[offset] << 24) |
              (payload[offset + 1] << 16) |
              (payload[offset + 2] << 8) |
              payload[offset + 3];
          offset += 4;

          final ms = tsFormat == 1 ? (timeMs * 26).toInt() : timeMs;
          if (ms >= 0) {
            final min = ms ~/ 60000;
            final sec = (ms % 60000) ~/ 1000;
            final cs = (ms % 1000) ~/ 10;
            final tsStr =
                '[${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}.${cs.toString().padLeft(2, '0')}]';
            buffer.writeln('$tsStr $lineText');
          }
        } else {
          break;
        }
      }

      final result = buffer.toString().trim();
      if (result.isNotEmpty) {
        outTags['SYNCEDLYRICS'] = result;
        outTags['LYRICS'] = result;
      }
    } catch (_) {}
  }

  List<String> _splitNullTerminated(Uint8List bytes, int encoding) {
    final isUtf16 = encoding == 1 || encoding == 2;
    int delimiterIndex = -1;

    if (isUtf16) {
      for (int i = 0; i + 1 < bytes.length; i += 2) {
        if (bytes[i] == 0 && bytes[i + 1] == 0) {
          delimiterIndex = i;
          break;
        }
      }
    } else {
      delimiterIndex = bytes.indexOf(0);
    }

    if (delimiterIndex == -1) {
      return [_decodeText(bytes, encoding)];
    }

    final first = _decodeText(bytes.sublist(0, delimiterIndex), encoding);
    final delimiterLength = isUtf16 ? 2 : 1;
    final secondBytes = bytes.sublist(delimiterIndex + delimiterLength);
    final second = _decodeText(secondBytes, encoding);
    return [first, second];
  }

  String _decodeText(Uint8List bytes, int encoding) {
    if (bytes.isEmpty) return '';
    try {
      switch (encoding) {
        case 0:
          return latin1.decode(bytes, allowInvalid: true);
        case 1:
          return _decodeUtf16(bytes);
        case 2:
          return _decodeUtf16(bytes, isBE: true);
        case 3:
        default:
          return utf8.decode(bytes, allowMalformed: true);
      }
    } catch (_) {
      return latin1.decode(bytes, allowInvalid: true);
    }
  }

  String _decodeUtf16(Uint8List bytes, {bool isBE = false}) {
    if (bytes.length < 2) return '';
    int start = 0;
    bool bigEndian = isBE;
    if (bytes[0] == 0xFE && bytes[1] == 0xFF) {
      bigEndian = true;
      start = 2;
    } else if (bytes[0] == 0xFF && bytes[1] == 0xFE) {
      bigEndian = false;
      start = 2;
    }
    final codeUnits = <int>[];
    for (int i = start; i + 1 < bytes.length; i += 2) {
      final code = bigEndian
          ? ((bytes[i] << 8) | bytes[i + 1])
          : (bytes[i] | (bytes[i + 1] << 8));
      if (code == 0) break;
      codeUnits.add(code);
    }
    return String.fromCharCodes(codeUnits);
  }

  // ---------------------------------------------------------------------------
  // FLAC Parser
  // ---------------------------------------------------------------------------

  bool _isFlac(Uint8List bytes) {
    return bytes.length >= 4 &&
        bytes[0] == 0x66 && // 'f'
        bytes[1] == 0x4C && // 'L'
        bytes[2] == 0x61 && // 'a'
        bytes[3] == 0x43; // 'C'
  }

  void _parseFlac(Uint8List bytes, Map<String, String> outTags) {
    int offset = 4;
    var isLast = false;

    while (!isLast && offset + 4 <= bytes.length) {
      final header0 = bytes[offset];
      isLast = (header0 & 0x80) != 0;
      final blockType = header0 & 0x7F;
      final blockLength =
          (bytes[offset + 1] << 16) |
          (bytes[offset + 2] << 8) |
          bytes[offset + 3];
      offset += 4;

      if (blockType == 4) {
        // Vorbis comment block
        final available = math.min(blockLength, bytes.length - offset);
        if (available > 0) {
          _parseVorbisCommentBlock(
            bytes.sublist(offset, offset + available),
            outTags,
          );
        }
        break;
      }

      offset += blockLength;
    }
  }

  void _parseVorbisCommentBlock(Uint8List bytes, Map<String, String> outTags) {
    if (bytes.length < 8) return;

    var offset = 0;
    final vendorLength = _uint32LE(bytes, offset);
    offset += 4 + vendorLength;
    if (offset + 4 > bytes.length) return;

    final commentCount = _uint32LE(bytes, offset);
    offset += 4;

    for (var i = 0; i < commentCount; i++) {
      if (offset + 4 > bytes.length) break;
      final length = _uint32LE(bytes, offset);
      offset += 4;
      if (offset + length > bytes.length) break;

      final comment = utf8.decode(
        bytes.sublist(offset, offset + length),
        allowMalformed: true,
      );
      offset += length;

      final eq = comment.indexOf('=');
      if (eq <= 0) continue;

      final name = comment.substring(0, eq).trim().toUpperCase();
      final value = comment.substring(eq + 1).trim();
      if (name.isNotEmpty && value.isNotEmpty) {
        outTags[name] = value;
        final norm = name
            .replaceAll(' ', '')
            .replaceAll('_', '')
            .replaceAll('-', '');
        if (norm == 'SYNCEDLYRICS') {
          outTags['SYNCEDLYRICS'] = value;
          outTags.putIfAbsent('LYRICS', () => value);
        } else if (norm == 'UNSYNCEDLYRICS') {
          outTags['UNSYNCEDLYRICS'] = value;
          outTags.putIfAbsent('LYRICS', () => value);
        } else if (norm == 'LYRICS') {
          outTags['LYRICS'] = value;
          if (LrcParser.parse(value).isSynced) {
            outTags['SYNCEDLYRICS'] = value;
          } else {
            outTags['UNSYNCEDLYRICS'] = value;
          }
        }
      }
    }
  }

  int _uint32LE(Uint8List bytes, int offset) {
    return bytes[offset] |
        (bytes[offset + 1] << 8) |
        (bytes[offset + 2] << 16) |
        (bytes[offset + 3] << 24);
  }

  // ---------------------------------------------------------------------------
  // MP4 / M4A Parser
  // ---------------------------------------------------------------------------

  bool _isMp4(Uint8List bytes) {
    if (bytes.length < 8) return false;
    final name = String.fromCharCodes(bytes.sublist(4, 8));
    return name == 'ftyp' || name == 'moov';
  }

  bool _parseMp4(Uint8List bytes, Map<String, String> outTags) {
    bool isExplicit = false;
    for (int i = 0; i + 8 <= bytes.length; i++) {
      // Scan for 'rtng' atom
      if (bytes[i] == 0x72 && // 'r'
          bytes[i + 1] == 0x74 && // 't'
          bytes[i + 2] == 0x6E && // 'n'
          bytes[i + 3] == 0x67) {
        // 'g'
        // Within 'rtng', look for 'data' atom within the next 32 bytes
        final maxSearch = math.min(i + 32, bytes.length - 8);
        for (int j = i + 4; j <= maxSearch; j++) {
          if (bytes[j] == 0x64 && // 'd'
              bytes[j + 1] == 0x61 && // 'a'
              bytes[j + 2] == 0x74 && // 't'
              bytes[j + 3] == 0x61) {
            // 'a'
            // 'data' atom header is 8 bytes: [4 size][4 'data'][4 flags][4 locale][value...]
            final valueOffset = j + 12;
            if (valueOffset < bytes.length) {
              final rating = bytes[valueOffset];
              if (rating == 1 || rating == 4) {
                outTags['ITUNESADVISORY'] = '1';
                isExplicit = true;
              }
            }
            break;
          }
        }
      }
      // Scan for '©lyr' atom (0xA9, 0x6C, 0x79, 0x72)
      else if (bytes[i] == 0xA9 &&
          bytes[i + 1] == 0x6C && // 'l'
          bytes[i + 2] == 0x79 && // 'y'
          bytes[i + 3] == 0x72) {
        // 'r'
        final maxSearch = math.min(i + 32, bytes.length - 8);
        for (int j = i + 4; j <= maxSearch; j++) {
          if (bytes[j] == 0x64 && // 'd'
              bytes[j + 1] == 0x61 && // 'a'
              bytes[j + 2] == 0x74 && // 't'
              bytes[j + 3] == 0x61) {
            // 'a'
            int dataSize = 0;
            if (j >= 4) {
              dataSize =
                  (bytes[j - 4] << 24) |
                  (bytes[j - 3] << 16) |
                  (bytes[j - 2] << 8) |
                  bytes[j - 1];
            }
            final valueOffset = j + 12;
            if (valueOffset < bytes.length) {
              final endOffset = dataSize > 16
                  ? math.min(valueOffset + dataSize - 16, bytes.length)
                  : bytes.length;
              if (valueOffset < endOffset) {
                final lyricsBytes = bytes.sublist(valueOffset, endOffset);
                final lyrics = utf8
                    .decode(lyricsBytes, allowMalformed: true)
                    .trim();
                if (lyrics.isNotEmpty) {
                  outTags['LYRICS'] = lyrics;
                  if (LrcParser.parse(lyrics).isSynced) {
                    outTags['SYNCEDLYRICS'] = lyrics;
                  } else {
                    outTags['UNSYNCEDLYRICS'] = lyrics;
                  }
                }
              }
            }
            break;
          }
        }
      }
    }
    return isExplicit;
  }
}
