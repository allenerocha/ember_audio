// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:ember_audio/core/domain/lyric.dart';
import 'package:path/path.dart' as p;

/// Reads embedded lyrics from an audio file.
///
/// Prioritizes synchronized lyrics (`SYNCEDLYRICS` tag or `LYRICS` tag containing
/// LRC timestamps) over unsynchronized lyrics.
String? readEmbeddedLyrics(File trackFile) {
  final tags = readEmbeddedLyricsMap(trackFile);
  return selectBestLyricsFromMap(tags);
}

/// Extracts all embedded lyrics tags into a key-value map.
///
/// Keys are normalized to `SYNCEDLYRICS`, `LYRICS`, and/or `UNSYNCEDLYRICS`.
Map<String, String> readEmbeddedLyricsMap(File trackFile) {
  final ext = p.extension(trackFile.path).toLowerCase();
  if (ext == '.flac') {
    return _readFlacLyricsMap(trackFile);
  }

  final outTags = <String, String>{};

  try {
    final metadata = readMetadata(trackFile, getImage: false);
    if (metadata.lyrics != null && metadata.lyrics!.trim().isNotEmpty) {
      final val = metadata.lyrics!.trim();
      outTags['LYRICS'] = val;
      if (LrcParser.parse(val).isSynced) {
        outTags['SYNCEDLYRICS'] = val;
      } else {
        outTags['UNSYNCEDLYRICS'] = val;
      }
    }
  } catch (_) {}

  // Check format-specific extended metadata
  try {
    final allMeta = readAllMetadata(trackFile, getImage: false);
    if (allMeta is Mp3Metadata) {
      for (final entry in allMeta.customMetadata.entries) {
        final norm = entry.key
            .toUpperCase()
            .replaceAll(' ', '')
            .replaceAll('_', '')
            .replaceAll('-', '');
        final val = entry.value.trim();
        if (val.isEmpty) continue;
        if (norm == 'SYNCEDLYRICS' || norm == 'SYLT') {
          outTags['SYNCEDLYRICS'] = val;
        } else if (norm == 'LYRICS') {
          outTags['LYRICS'] = val;
        } else if (norm == 'UNSYNCEDLYRICS' || norm == 'USLT') {
          outTags['UNSYNCEDLYRICS'] = val;
        }
      }
    } else if (allMeta is Mp4Metadata) {
      if (allMeta.lyrics != null && allMeta.lyrics!.trim().isNotEmpty) {
        final val = allMeta.lyrics!.trim();
        outTags['LYRICS'] = val;
        if (LrcParser.parse(val).isSynced) {
          outTags.putIfAbsent('SYNCEDLYRICS', () => val);
        } else {
          outTags.putIfAbsent('UNSYNCEDLYRICS', () => val);
        }
      }
    } else if (allMeta is VorbisMetadata) {
      for (final entry in allMeta.unknowns.entries) {
        final norm = entry.key
            .toUpperCase()
            .replaceAll(' ', '')
            .replaceAll('_', '')
            .replaceAll('-', '');
        final val = entry.value.trim();
        if (val.isEmpty) continue;
        if (norm == 'SYNCEDLYRICS') {
          outTags['SYNCEDLYRICS'] = val;
        } else if (norm == 'LYRICS') {
          outTags['LYRICS'] = val;
        } else if (norm == 'UNSYNCEDLYRICS') {
          outTags['UNSYNCEDLYRICS'] = val;
        }
      }
    }
  } catch (_) {}

  return outTags;
}

/// Chooses the highest quality lyrics from [tags], preferring synced over unsynced.
String? selectBestLyricsFromMap(Map<String, String> tags) {
  // 1. Explicit SYNCEDLYRICS
  if (tags.containsKey('SYNCEDLYRICS') &&
      tags['SYNCEDLYRICS']!.trim().isNotEmpty) {
    return tags['SYNCEDLYRICS']!.trim();
  }

  // 2. LYRICS tag with timestamp points
  if (tags.containsKey('LYRICS') && tags['LYRICS']!.trim().isNotEmpty) {
    final val = tags['LYRICS']!.trim();
    if (LrcParser.parse(val).isSynced) {
      return val;
    }
  }

  // 3. Fallback to unsynced LYRICS
  if (tags.containsKey('LYRICS') && tags['LYRICS']!.trim().isNotEmpty) {
    return tags['LYRICS']!.trim();
  }

  // 4. Fallback to UNSYNCEDLYRICS
  if (tags.containsKey('UNSYNCEDLYRICS') &&
      tags['UNSYNCEDLYRICS']!.trim().isNotEmpty) {
    return tags['UNSYNCEDLYRICS']!.trim();
  }

  return null;
}

/// Walks FLAC metadata blocks and returns all lyrics Vorbis comments.
Map<String, String> _readFlacLyricsMap(File file) {
  final raf = file.openSync(mode: FileMode.read);
  try {
    final magic = raf.readSync(4);
    if (!_equalsAscii(magic, 'fLaC')) {
      return const {};
    }

    var isLast = false;
    while (!isLast) {
      final header = raf.readSync(4);
      if (header.length < 4) {
        return const {};
      }

      isLast = (header[0] & 0x80) != 0;
      final type = header[0] & 0x7F;
      final length = (header[1] << 16) | (header[2] << 8) | header[3];

      if (type == 4) {
        // Vorbis comment block
        final block = raf.readSync(length);
        if (block.length < length) {
          return const {};
        }
        return _lyricsFromVorbisCommentBlock(block);
      }

      raf.setPositionSync(raf.positionSync() + length);
    }
  } catch (_) {
    return const {};
  } finally {
    try {
      raf.closeSync();
    } catch (_) {}
  }
  return const {};
}

Map<String, String> _lyricsFromVorbisCommentBlock(Uint8List bytes) {
  final outTags = <String, String>{};
  if (bytes.length < 8) {
    return outTags;
  }

  var offset = 0;
  final vendorLength = _uint32LE(bytes, offset);
  offset += 4 + vendorLength;
  if (offset + 4 > bytes.length) {
    return outTags;
  }

  final commentCount = _uint32LE(bytes, offset);
  offset += 4;

  for (var i = 0; i < commentCount; i++) {
    if (offset + 4 > bytes.length) {
      break;
    }
    final length = _uint32LE(bytes, offset);
    offset += 4;
    if (offset + length > bytes.length) {
      break;
    }

    final comment = utf8.decode(
      bytes.sublist(offset, offset + length),
      allowMalformed: true,
    );
    offset += length;

    final eq = comment.indexOf('=');
    if (eq <= 0) {
      continue;
    }
    final name = comment.substring(0, eq).toUpperCase();
    final value = comment.substring(eq + 1).trim();
    if (value.isEmpty) continue;

    final norm = name
        .replaceAll(' ', '')
        .replaceAll('_', '')
        .replaceAll('-', '');
    if (norm == 'SYNCEDLYRICS') {
      outTags['SYNCEDLYRICS'] = value;
      outTags.putIfAbsent('LYRICS', () => value);
    } else if (norm == 'LYRICS') {
      outTags['LYRICS'] = value;
      if (LrcParser.parse(value).isSynced) {
        outTags.putIfAbsent('SYNCEDLYRICS', () => value);
      } else {
        outTags.putIfAbsent('UNSYNCEDLYRICS', () => value);
      }
    } else if (norm == 'UNSYNCEDLYRICS') {
      outTags['UNSYNCEDLYRICS'] = value;
      outTags.putIfAbsent('LYRICS', () => value);
    }
  }
  return outTags;
}

int _uint32LE(Uint8List bytes, int offset) {
  return bytes[offset] |
      (bytes[offset + 1] << 8) |
      (bytes[offset + 2] << 16) |
      (bytes[offset + 3] << 24);
}

bool _equalsAscii(List<int> bytes, String ascii) {
  if (bytes.length < ascii.length) {
    return false;
  }
  for (var i = 0; i < ascii.length; i++) {
    if (bytes[i] != ascii.codeUnitAt(i)) {
      return false;
    }
  }
  return true;
}
