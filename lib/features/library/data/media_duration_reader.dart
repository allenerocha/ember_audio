// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:ember_audio/core/domain/lyric.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/features/remote/data/services/remote_audio_tag_prober.dart';
import 'package:injectable/injectable.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path/path.dart' as p;

class MetadataResult {
  const MetadataResult({
    required this.duration,
    this.title,
    this.artist,
    this.album,
    this.albumArtist,
    this.artistNames = const [],
    this.albumArtistNames = const [],
    this.musicBrainzId,
    this.artistMusicBrainzId,
    this.albumMusicBrainzId,
    this.albumArtistMusicBrainzId,
    this.isCompilation = false,
    this.trackNumber,
    this.discNumber,
    this.year,
    this.genre,
    this.genres = const [],
    this.isExplicit = false,
    this.rawTags = const {},
    this.bitrate,
    this.sampleRate,
    this.isCorrupted = false,
  });

  final Duration duration;
  final String? title;
  final String? artist;
  final String? album;
  final String? albumArtist;
  final List<String> artistNames;
  final List<String> albumArtistNames;
  final String? musicBrainzId;
  final String? artistMusicBrainzId;
  final String? albumMusicBrainzId;
  final String? albumArtistMusicBrainzId;
  final bool isCompilation;
  final int? trackNumber;
  final int? discNumber;
  final int? year;
  final String? genre;
  final List<String> genres;
  final bool isExplicit;
  final bool isCorrupted;

  /// Bitrate in kbps.
  final int? bitrate;

  /// Sample rate in Hz.
  final int? sampleRate;

  /// All raw tag key-value pairs as reported for this file.
  final Map<String, String> rawTags;
}

/// Reads media duration and tags from file headers or a short media_kit probe.
@injectable
class MediaDurationReader {
  /// Creates a duration reader.
  const MediaDurationReader();

  /// Strips null characters (`\0` / `\u0000`) and trims leading/trailing whitespace.
  static String sanitizeTagValue(String value) {
    return value.replaceAll('\u0000', '').trim();
  }

  /// Extracts a 4-digit release year (1600–2999) from [tags], prioritizing
  /// release-year fields over original-release-year fields so remasters keep
  /// their release year.
  static int? parseReleaseYear(
    Map<String, String> tags, {
    DateTime? fallbackYear,
  }) {
    final upper = <String, String>{};
    for (final entry in tags.entries) {
      final k = sanitizeTagValue(entry.key).toUpperCase();
      final v = sanitizeTagValue(entry.value);
      if (k.isNotEmpty && v.isNotEmpty) {
        upper[k] = v;
      }
    }
    const primaryKeys = ['YEAR', 'DATE', 'TYER', 'RELEASEDATE', 'RELEASE_DATE'];
    for (final key in primaryKeys) {
      final parsed = _extractFourDigitYear(upper[key]);
      if (parsed != null) return parsed;
    }
    if (fallbackYear != null &&
        fallbackYear.year >= 1600 &&
        fallbackYear.year <= 2999) {
      return fallbackYear.year;
    }
    const fallbackKeys = ['ORIGINALYEAR', 'ORIGINALDATE', 'ORIGDATE'];
    for (final key in fallbackKeys) {
      final parsed = _extractFourDigitYear(upper[key]);
      if (parsed != null) return parsed;
    }
    return null;
  }

  static int? _extractFourDigitYear(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final match = RegExp(r'\b(1[6-9]\d{2}|2\d{3})\b').firstMatch(raw);
    return match != null ? int.tryParse(match.group(1)!) : null;
  }

  /// Extracts a MusicBrainz Release ID (album MBID) from [tags], excluding
  /// release-group IDs which are shared across different pressings/years.
  static String? extractAlbumMusicBrainzId(Map<String, String> tags) {
    final upper = <String, String>{};
    for (final entry in tags.entries) {
      final k = sanitizeTagValue(entry.key).toUpperCase();
      final v = sanitizeTagValue(entry.value);
      if (k.isNotEmpty && v.isNotEmpty) {
        upper[k] = v;
      }
    }
    const keys = [
      'MUSICBRAINZ_ALBUMID',
      'MUSICBRAINZ_ALBUM_ID',
      'MUSICBRAINZ ALBUM ID',
      'MUSICBRAINZ_RELEASEID',
      'MUSICBRAINZ RELEASE ID',
    ];
    for (final key in keys) {
      final val = upper[key];
      if (val != null && val.isNotEmpty) return val;
    }
    return null;
  }

  /// Returns the best-effort duration and tags for [path], or zero duration on failure.
  Future<MetadataResult> read(
    String path, {
    bool allowMediaKitFallback = true,
  }) async {
    final file = File(path);
    if (!file.existsSync()) {
      return const MetadataResult(duration: Duration.zero, isCorrupted: true);
    }
    final extension = p.extension(path).toLowerCase();
    if (extension == '.wav') {
      final fromHeader = await readWavDuration(file);
      if (fromHeader != null && fromHeader > Duration.zero) {
        return MetadataResult(duration: fromHeader);
      }
    }

    // Try reading metadata and duration with pure Dart audio_metadata_reader first.
    // This avoids creating media_kit Player instances in background operations,
    // preventing AVAudioSession interruption events on iOS that pause music.
    try {
      final metadata = readMetadata(file, getImage: false);
      final duration = metadata.duration;
      if (duration != null && duration > Duration.zero) {
        var title = metadata.title != null
            ? sanitizeTagValue(metadata.title!)
            : null;
        var artist = metadata.artist != null
            ? sanitizeTagValue(metadata.artist!)
            : null;
        var album = metadata.album != null
            ? sanitizeTagValue(metadata.album!)
            : null;
        final trackNumber = metadata.trackNumber;
        final discNumber = metadata.discNumber;
        final parsedInitialGenres = splitGenreList(null, metadata.genres);
        var genre = parsedInitialGenres.isNotEmpty
            ? parsedInitialGenres.first
            : (metadata.genres.isNotEmpty
                  ? sanitizeTagValue(metadata.genres.first)
                  : null);
        final sampleRate = metadata.sampleRate;
        final bitrate = metadata.bitrate;

        final rawTags = <String, String>{};
        if (title != null && title.isNotEmpty) rawTags['TITLE'] = title;
        if (artist != null && artist.isNotEmpty) rawTags['ARTIST'] = artist;
        if (album != null && album.isNotEmpty) rawTags['ALBUM'] = album;
        if (metadata.lyrics != null &&
            sanitizeTagValue(metadata.lyrics!).isNotEmpty) {
          final lyricsVal = sanitizeTagValue(metadata.lyrics!);
          rawTags['LYRICS'] = lyricsVal;
          if (LrcParser.parse(lyricsVal).isSynced) {
            rawTags.putIfAbsent('SYNCEDLYRICS', () => lyricsVal);
          } else {
            rawTags.putIfAbsent('UNSYNCEDLYRICS', () => lyricsVal);
          }
        }
        if (parsedInitialGenres.isNotEmpty) {
          final cleanedGenres = parsedInitialGenres.join(', ');
          if (cleanedGenres.isNotEmpty) {
            rawTags['GENRE'] = cleanedGenres;
          }
        } else if (metadata.genres.isNotEmpty) {
          final cleanedGenres = metadata.genres
              .map(sanitizeTagValue)
              .where((g) => g.isNotEmpty)
              .join(', ');
          if (cleanedGenres.isNotEmpty) {
            rawTags['GENRE'] = cleanedGenres;
          }
        }
        if (trackNumber != null) rawTags['TRACK'] = trackNumber.toString();
        if (discNumber != null) rawTags['DISC'] = discNumber.toString();
        if (metadata.year != null) {
          rawTags['YEAR'] = metadata.year!.year.toString();
        }

        String? albumArtist;
        final flacMultiTags = <String, List<String>>{};
        // For FLAC files, read the Vorbis Comment block directly to ensure
        // ALBUMARTIST, ARTIST, and all custom tags are cleanly preserved.
        if (extension == '.flac') {
          final flacTags = await _readFlacVorbisComments(file, flacMultiTags);
          if (flacTags.isNotEmpty) {
            rawTags.addAll(flacTags);
            final flacAlbumArtist =
                flacTags['ALBUMARTIST'] ??
                flacTags['ALBUM ARTIST'] ??
                flacTags['ALBUM_ARTIST'] ??
                flacTags['ENSEMBLE'] ??
                flacTags['BAND'];
            if (flacAlbumArtist != null && flacAlbumArtist.trim().isNotEmpty) {
              rawTags['ALBUMARTIST'] = flacAlbumArtist.trim();
              albumArtist = flacAlbumArtist.trim();
            }
            if (flacTags['ARTIST'] != null &&
                flacTags['ARTIST']!.trim().isNotEmpty) {
              rawTags['ARTIST'] = flacTags['ARTIST']!.trim();
              artist = flacTags['ARTIST']!.trim();
            }
            if (flacTags['GENRE'] != null &&
                flacTags['GENRE']!.trim().isNotEmpty) {
              rawTags['GENRE'] = flacTags['GENRE']!.trim();
              final flacGenres = splitGenreList(
                flacTags['GENRE'],
                flacMultiTags['GENRE'],
              );
              if (flacGenres.isNotEmpty) {
                genre = flacGenres.first;
              }
            }
          }
        } else if (extension == '.opus' || extension == '.ogg') {
          final oggTags = await _readOggOpusVorbisComments(file, flacMultiTags);
          if (oggTags.isNotEmpty) {
            rawTags.addAll(oggTags);
            final oggAlbumArtist =
                oggTags['ALBUMARTIST'] ??
                oggTags['ALBUM ARTIST'] ??
                oggTags['ALBUM_ARTIST'] ??
                oggTags['ENSEMBLE'] ??
                oggTags['BAND'];
            if (oggAlbumArtist != null && oggAlbumArtist.trim().isNotEmpty) {
              rawTags['ALBUMARTIST'] = oggAlbumArtist.trim();
              albumArtist = oggAlbumArtist.trim();
            }
            if (oggTags['ARTIST'] != null &&
                oggTags['ARTIST']!.trim().isNotEmpty) {
              rawTags['ARTIST'] = oggTags['ARTIST']!.trim();
              artist = oggTags['ARTIST']!.trim();
            }
            if (oggTags['TITLE'] != null &&
                oggTags['TITLE']!.trim().isNotEmpty) {
              rawTags['TITLE'] = oggTags['TITLE']!.trim();
              title = oggTags['TITLE']!.trim();
            }
            if (oggTags['ALBUM'] != null &&
                oggTags['ALBUM']!.trim().isNotEmpty) {
              rawTags['ALBUM'] = oggTags['ALBUM']!.trim();
              album = oggTags['ALBUM']!.trim();
            }
            if (oggTags['GENRE'] != null &&
                oggTags['GENRE']!.trim().isNotEmpty) {
              rawTags['GENRE'] = oggTags['GENRE']!.trim();
              final oggGenres = splitGenreList(
                oggTags['GENRE'],
                flacMultiTags['GENRE'],
              );
              if (oggGenres.isNotEmpty) {
                genre = oggGenres.first;
              }
            }
          }
        }

        // Check for Album Artist in other format-specific tags
        try {
          final allMeta = readAllMetadata(file, getImage: false);
          if (allMeta is VorbisMetadata) {
            allMeta.unknowns.forEach((k, v) {
              final upperK = sanitizeTagValue(k).toUpperCase();
              final cleanV = sanitizeTagValue(v);
              if (upperK.isNotEmpty && cleanV.isNotEmpty) {
                rawTags[upperK] = cleanV;
              }
              final norm = upperK
                  .replaceAll(' ', '')
                  .replaceAll('_', '')
                  .replaceAll('-', '');
              if (norm == 'SYNCEDLYRICS') {
                rawTags['SYNCEDLYRICS'] = cleanV;
                rawTags.putIfAbsent('LYRICS', () => cleanV);
              } else if (norm == 'UNSYNCEDLYRICS') {
                rawTags['UNSYNCEDLYRICS'] = cleanV;
                rawTags.putIfAbsent('LYRICS', () => cleanV);
              } else if (norm == 'LYRICS') {
                rawTags['LYRICS'] = cleanV;
                if (LrcParser.parse(cleanV).isSynced) {
                  rawTags.putIfAbsent('SYNCEDLYRICS', () => cleanV);
                } else {
                  rawTags.putIfAbsent('UNSYNCEDLYRICS', () => cleanV);
                }
              } else if (upperK == 'ALBUMARTIST' ||
                  upperK == 'ALBUM ARTIST' ||
                  upperK == 'ALBUM_ARTIST' ||
                  upperK == 'ENSEMBLE' ||
                  upperK == 'BAND') {
                albumArtist ??= cleanV;
              }
            });
            if (allMeta.performer.isNotEmpty) {
              rawTags['PERFORMER'] = allMeta.performer
                  .map(sanitizeTagValue)
                  .where((p) => p.isNotEmpty)
                  .join(', ');
            }
          } else if (allMeta is Mp3Metadata) {
            if (allMeta.bandOrOrchestra != null &&
                sanitizeTagValue(allMeta.bandOrOrchestra!).isNotEmpty) {
              final band = sanitizeTagValue(allMeta.bandOrOrchestra!);
              albumArtist ??= band;
              rawTags['ALBUMARTIST'] = band;
            }
            allMeta.customMetadata.forEach((k, v) {
              final upperK = sanitizeTagValue(k).toUpperCase();
              final cleanV = sanitizeTagValue(v);
              if (upperK.isNotEmpty && cleanV.isNotEmpty) {
                rawTags[upperK] = cleanV;
              }
              final norm = upperK
                  .replaceAll(' ', '')
                  .replaceAll('_', '')
                  .replaceAll('-', '');
              if (norm == 'SYNCEDLYRICS' || norm == 'SYLT') {
                rawTags['SYNCEDLYRICS'] = cleanV;
                rawTags.putIfAbsent('LYRICS', () => cleanV);
              } else if (norm == 'UNSYNCEDLYRICS' || norm == 'USLT') {
                rawTags['UNSYNCEDLYRICS'] = cleanV;
                rawTags.putIfAbsent('LYRICS', () => cleanV);
              } else if (norm == 'LYRICS') {
                rawTags['LYRICS'] = cleanV;
                if (LrcParser.parse(cleanV).isSynced) {
                  rawTags.putIfAbsent('SYNCEDLYRICS', () => cleanV);
                } else {
                  rawTags.putIfAbsent('UNSYNCEDLYRICS', () => cleanV);
                }
              } else if (upperK == 'ALBUMARTIST' ||
                  upperK == 'ALBUM ARTIST' ||
                  upperK == 'ALBUM_ARTIST' ||
                  upperK == 'TPE2') {
                albumArtist ??= cleanV;
              }
            });
          } else if (allMeta is Mp4Metadata) {
            if (allMeta.lyrics != null &&
                sanitizeTagValue(allMeta.lyrics!).isNotEmpty) {
              final lyricsVal = sanitizeTagValue(allMeta.lyrics!);
              rawTags['LYRICS'] = lyricsVal;
              if (LrcParser.parse(lyricsVal).isSynced) {
                rawTags.putIfAbsent('SYNCEDLYRICS', () => lyricsVal);
              } else {
                rawTags.putIfAbsent('UNSYNCEDLYRICS', () => lyricsVal);
              }
            }
            try {
              final file = File(path);
              if (file.existsSync()) {
                final raf = await file.open(mode: FileMode.read);
                try {
                  final length = await raf.length();
                  final headerBytes = await raf.read(
                    math.min(length, 512 * 1024),
                  );
                  final probe = const RemoteAudioTagProber().parseTagBytes(
                    headerBytes,
                  );
                  if (probe.isExplicit) {
                    rawTags['ITUNESADVISORY'] = '1';
                  }
                } finally {
                  await raf.close();
                }
              }
            } catch (_) {}
          } else if (allMeta is ApeMetadata) {
            if (allMeta.albumArtist != null &&
                sanitizeTagValue(allMeta.albumArtist!).isNotEmpty) {
              final aArtist = sanitizeTagValue(allMeta.albumArtist!);
              albumArtist ??= aArtist;
              rawTags['ALBUMARTIST'] = aArtist;
            }
            allMeta.unknowns.forEach((k, v) {
              final upperK = sanitizeTagValue(k).toUpperCase();
              final cleanV = sanitizeTagValue(v);
              if (upperK.isNotEmpty && cleanV.isNotEmpty) {
                rawTags[upperK] = cleanV;
              }
              final norm = upperK
                  .replaceAll(' ', '')
                  .replaceAll('_', '')
                  .replaceAll('-', '');
              if (norm == 'SYNCEDLYRICS') {
                rawTags['SYNCEDLYRICS'] = cleanV;
                rawTags.putIfAbsent('LYRICS', () => cleanV);
              } else if (norm == 'UNSYNCEDLYRICS') {
                rawTags['UNSYNCEDLYRICS'] = cleanV;
                rawTags.putIfAbsent('LYRICS', () => cleanV);
              } else if (norm == 'LYRICS') {
                rawTags['LYRICS'] = cleanV;
                if (LrcParser.parse(cleanV).isSynced) {
                  rawTags.putIfAbsent('SYNCEDLYRICS', () => cleanV);
                } else {
                  rawTags.putIfAbsent('UNSYNCEDLYRICS', () => cleanV);
                }
              } else if (upperK == 'ALBUMARTIST' ||
                  upperK == 'ALBUM ARTIST' ||
                  upperK == 'ALBUM_ARTIST') {
                albumArtist ??= cleanV;
              }
            });
          }

          if (albumArtist != null && albumArtist!.trim().isNotEmpty) {
            rawTags['ALBUMARTIST'] = albumArtist!.trim();
          }
        } catch (_) {}

        final isCompilation = isCompilationFromTags(rawTags);
        if (isCompilation &&
            (albumArtist == null || albumArtist!.trim().isEmpty)) {
          albumArtist = 'Various Artists';
        }
        if (albumArtist != null) {
          final trimmed = albumArtist!.trim();
          if (trimmed.toLowerCase() == 'various' ||
              trimmed.toLowerCase() == 'various artists') {
            albumArtist = 'Various Artists';
          }
        }

        final mbzTrackId =
            rawTags['MUSICBRAINZ_TRACKID'] ??
            rawTags['MUSICBRAINZ TRACK ID'] ??
            rawTags['MUSICBRAINZ_RECORDINGID'];
        final mbzArtistId =
            rawTags['MUSICBRAINZ_ARTISTID'] ?? rawTags['MUSICBRAINZ ARTIST ID'];
        final mbzAlbumId = extractAlbumMusicBrainzId(rawTags);
        final mbzAlbumArtistId =
            rawTags['MUSICBRAINZ_ALBUMARTISTID'] ??
            rawTags['MUSICBRAINZ ALBUM ARTIST ID'];

        final isExplicit = isExplicitFromTags(rawTags);

        final parsedArtistNames = splitArtistList(
          artist,
          flacMultiTags['ARTIST'] ??
              (rawTags['ARTISTS'] != null ? [rawTags['ARTISTS']!] : null),
        );
        final parsedAlbumArtistNames = splitArtistList(
          albumArtist,
          flacMultiTags['ALBUMARTIST'] ??
              flacMultiTags['ALBUM ARTIST'] ??
              (rawTags['ALBUMARTISTS'] != null
                  ? [rawTags['ALBUMARTISTS']!]
                  : null),
        );
        final parsedGenres = splitGenreList(
          genre,
          flacMultiTags['GENRE'] ??
              (rawTags['GENRE'] != null
                  ? [rawTags['GENRE']!]
                  : (metadata.genres.isNotEmpty ? metadata.genres : null)),
        );
        final primaryGenre = parsedGenres.isNotEmpty
            ? parsedGenres.first
            : (genre != null ? sanitizeTagValue(genre) : null);

        final sanitizedRawTags = <String, String>{};
        for (final entry in rawTags.entries) {
          final cleanKey = sanitizeTagValue(entry.key).toUpperCase();
          final cleanVal = sanitizeTagValue(entry.value);
          if (cleanKey.isNotEmpty && cleanVal.isNotEmpty) {
            sanitizedRawTags[cleanKey] = cleanVal;
          }
        }

        final parsedYear = parseReleaseYear(
          sanitizedRawTags,
          fallbackYear: metadata.year,
        );

        return MetadataResult(
          duration: duration,
          title: title,
          artist: artist,
          album: album,
          albumArtist: albumArtist,
          artistNames: parsedArtistNames,
          albumArtistNames: parsedAlbumArtistNames,
          musicBrainzId: mbzTrackId != null
              ? sanitizeTagValue(mbzTrackId)
              : null,
          artistMusicBrainzId: mbzArtistId != null
              ? sanitizeTagValue(mbzArtistId)
              : null,
          albumMusicBrainzId: mbzAlbumId != null
              ? sanitizeTagValue(mbzAlbumId)
              : null,
          albumArtistMusicBrainzId: mbzAlbumArtistId != null
              ? sanitizeTagValue(mbzAlbumArtistId)
              : null,
          isCompilation: isCompilation,
          trackNumber: trackNumber,
          discNumber: discNumber,
          year: parsedYear,
          genre: primaryGenre,
          genres: parsedGenres,
          isExplicit: isExplicit,
          rawTags: sanitizedRawTags,
          bitrate: bitrate,
          sampleRate: sampleRate,
        );
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'audio_metadata_reader probe failed ($path)',
      );
    }

    if (!allowMediaKitFallback) {
      return const MetadataResult(duration: Duration.zero);
    }

    return _probeWithMediaKit(path);
  }

  /// Parses all Vorbis comments directly from a FLAC file's metadata blocks.
  static Future<Map<String, String>> _readFlacVorbisComments(
    File file, [
    Map<String, List<String>>? multiTags,
  ]) async {
    RandomAccessFile? raf;
    try {
      raf = await file.open(mode: FileMode.read);
      final length = await raf.length();
      if (length < 4) return const {};
      final header = await raf.read(4);
      if (header.length < 4 ||
          header[0] != 0x66 ||
          header[1] != 0x4C ||
          header[2] != 0x61 ||
          header[3] != 0x43) {
        return const {}; // Not 'fLaC'
      }

      final tags = <String, String>{};
      bool isLast = false;
      while (!isLast) {
        final blockHeader = await raf.read(4);
        if (blockHeader.length < 4) break;
        isLast = (blockHeader[0] & 0x80) != 0;
        final blockType = blockHeader[0] & 0x7F;
        final blockSize =
            (blockHeader[1] << 16) | (blockHeader[2] << 8) | blockHeader[3];

        if (blockType == 4) {
          // VORBIS_COMMENT block
          final data = await raf.read(blockSize);
          if (data.length < blockSize) break;
          int pos = 0;
          if (data.length < 4) break;
          final vendorLen = ByteData.sublistView(
            data,
            pos,
            pos + 4,
          ).getUint32(0, Endian.little);
          pos += 4 + vendorLen;
          if (pos + 4 > data.length) break;
          final count = ByteData.sublistView(
            data,
            pos,
            pos + 4,
          ).getUint32(0, Endian.little);
          pos += 4;
          for (int i = 0; i < count; i++) {
            if (pos + 4 > data.length) break;
            final commentLen = ByteData.sublistView(
              data,
              pos,
              pos + 4,
            ).getUint32(0, Endian.little);
            pos += 4;
            if (pos + commentLen > data.length) break;
            final commentBytes = data.sublist(pos, pos + commentLen);
            pos += commentLen;
            final eqIdx = commentBytes.indexOf(0x3D); // '='
            if (eqIdx != -1) {
              final key = sanitizeTagValue(
                utf8.decode(
                  commentBytes.sublist(0, eqIdx),
                  allowMalformed: true,
                ),
              ).toUpperCase();
              final value = sanitizeTagValue(
                utf8.decode(
                  commentBytes.sublist(eqIdx + 1),
                  allowMalformed: true,
                ),
              );
              if (key.isNotEmpty && value.isNotEmpty) {
                if (tags.containsKey(key)) {
                  tags[key] = '${tags[key]} / $value';
                } else {
                  tags[key] = value;
                }
                multiTags?.putIfAbsent(key, () => []).add(value);
              }
            }
          }
          break; // Vorbis comment block parsed, done.
        } else {
          final curPos = await raf.position();
          if (curPos + blockSize > length) break;
          await raf.setPosition(curPos + blockSize);
        }
      }
      return tags;
    } catch (_) {
      return const {};
    } finally {
      try {
        await raf?.close();
      } catch (_) {}
    }
  }

  /// Parses Vorbis comments directly from Ogg Opus (`OpusTags`) or Ogg Vorbis streams.
  ///
  /// Avoids crashes when full metadata parsing fails seeking EOS pages on large files.
  static Future<Map<String, String>> _readOggOpusVorbisComments(
    File file, [
    Map<String, List<String>>? multiTags,
  ]) async {
    RandomAccessFile? raf;
    try {
      raf = await file.open(mode: FileMode.read);
      final length = await raf.length();
      // Vorbis comments are located at the beginning of the file (typically within first 64KB - 128KB)
      final headerSize = math.min(length, 128 * 1024);
      final bytes = await raf.read(headerSize);

      int tagOffset = -1;
      int payloadStart = -1;

      // Look for OpusTags magic: 'OpusTags' (8 bytes)
      final opusMagic = [0x4F, 0x70, 0x75, 0x73, 0x54, 0x61, 0x67, 0x73];
      for (int i = 0; i <= bytes.length - 8; i++) {
        bool match = true;
        for (int j = 0; j < 8; j++) {
          if (bytes[i + j] != opusMagic[j]) {
            match = false;
            break;
          }
        }
        if (match) {
          tagOffset = i;
          payloadStart = i + 8;
          break;
        }
      }

      // If not Opus, look for Vorbis comment header: \x03vorbis (7 bytes)
      if (tagOffset == -1) {
        final vorbisMagic = [0x03, 0x76, 0x6F, 0x72, 0x62, 0x69, 0x73];
        for (int i = 0; i <= bytes.length - 7; i++) {
          bool match = true;
          for (int j = 0; j < 7; j++) {
            if (bytes[i + j] != vorbisMagic[j]) {
              match = false;
              break;
            }
          }
          if (match) {
            tagOffset = i;
            payloadStart = i + 7;
            break;
          }
        }
      }

      if (tagOffset == -1 || payloadStart == -1) {
        return const {};
      }

      final tags = <String, String>{};
      final bd = ByteData.sublistView(bytes);
      int pos = payloadStart;

      if (pos + 4 > bytes.length) return const {};
      final vendorLen = bd.getUint32(pos, Endian.little);
      pos += 4 + vendorLen;

      if (pos + 4 > bytes.length) return const {};
      final commentCount = bd.getUint32(pos, Endian.little);
      pos += 4;

      for (int i = 0; i < commentCount; i++) {
        if (pos + 4 > bytes.length) break;
        final commentLen = bd.getUint32(pos, Endian.little);
        pos += 4;
        if (pos + commentLen > bytes.length) break;
        final commentBytes = bytes.sublist(pos, pos + commentLen);
        pos += commentLen;

        final eqIdx = commentBytes.indexOf(0x3D); // '='
        if (eqIdx != -1) {
          final key = sanitizeTagValue(
            utf8.decode(commentBytes.sublist(0, eqIdx), allowMalformed: true),
          ).toUpperCase();
          final value = sanitizeTagValue(
            utf8.decode(commentBytes.sublist(eqIdx + 1), allowMalformed: true),
          );
          if (key.isNotEmpty && value.isNotEmpty) {
            if (tags.containsKey(key)) {
              tags[key] = '${tags[key]} / $value';
            } else {
              tags[key] = value;
            }
            multiTags?.putIfAbsent(key, () => []).add(value);
          }
        }
      }
      return tags;
    } catch (_) {
      return const {};
    } finally {
      try {
        await raf?.close();
      } catch (_) {}
    }
  }

  /// Splits an artist string or multi-tag list into individual artists.
  static List<String> splitArtistList(
    String? primary, [
    List<String>? rawList,
  ]) {
    final result = <String>[];
    if (rawList != null && rawList.isNotEmpty) {
      for (final item in rawList) {
        final parts = splitArtistList(item);
        for (final p in parts) {
          if (!result.contains(p)) result.add(p);
        }
      }
      if (result.isNotEmpty) return result;
    }
    if (primary == null || primary.trim().isEmpty) return const [];
    final trimmed = primary.trim();
    final parts = trimmed.split(RegExp(r'\s*[/;\\]\s*|\s+(?:feat\.|ft\.)\s+'));
    for (final p in parts) {
      final t = p.trim();
      if (t.isNotEmpty && !result.contains(t)) {
        result.add(t);
      }
    }
    return result.isEmpty ? [trimmed] : result;
  }

  /// Splits a genre string or multi-tag list into individual genres.
  ///
  /// Splits concatenated genre values by `,`, `|`, `/`, `;`, and `\`
  /// (e.g. "Rock, Pop", "Rock|Pop", "Rock / Pop").
  static List<String> splitGenreList(String? primary, [List<String>? rawList]) {
    final result = <String>[];
    if (rawList != null && rawList.isNotEmpty) {
      for (final item in rawList) {
        final parts = splitGenreList(item);
        for (final p in parts) {
          if (!result.contains(p)) result.add(p);
        }
      }
      if (result.isNotEmpty) return result;
    }
    if (primary == null || primary.trim().isEmpty) return const [];
    final trimmed = sanitizeTagValue(primary);
    final parts = trimmed.split(RegExp(r'\s*[,|/;\\\u0000]\s*'));
    for (final p in parts) {
      final t = sanitizeTagValue(p);
      if (t.isNotEmpty && !result.contains(t)) {
        result.add(t);
      }
    }
    return result.isEmpty
        ? (trimmed.isNotEmpty ? [trimmed] : const [])
        : result;
  }

  /// Returns `true` if [title] contains explicit indicators such as
  /// "[Explicit]", "(Explicit)", "[Explicit Version]", etc.
  static bool isExplicitFromTitle(String? title) {
    if (title == null || title.isEmpty) return false;
    final lower = title.toLowerCase().trim();
    if (lower == 'explicit') return true;
    return lower.contains('(explicit') ||
        lower.contains('[explicit') ||
        lower.contains('【explicit') ||
        lower.contains('（explicit') ||
        lower.contains(' - explicit') ||
        lower.contains('· explicit') ||
        lower.contains('• explicit');
  }

  /// Returns `true` if [tags] contain an advisory/explicit tag with an explicit value.
  ///
  /// Matches standard tags across MP3 (ID3v2 `ITUNESADVISORY`, `ITUNADVISORY`),
  /// FLAC/Vorbis (`EXPLICIT`, `ADVISORY`, `ITUNESADVISORY`), MP4, and APE.
  static bool isExplicitFromTags(Map<String, String> tags) {
    if (tags.isEmpty) return false;
    for (final entry in tags.entries) {
      final key = entry.key
          .toUpperCase()
          .replaceAll(' ', '')
          .replaceAll('_', '')
          .replaceAll('-', '');
      if (key == 'ITUNESADVISORY' ||
          key == 'ITUNADVISORY' ||
          key == 'ITUNESEXPLICIT' ||
          key == 'EXPLICIT' ||
          key == 'ADVISORY' ||
          key == 'CONTENTADVISORY' ||
          key == 'PARENTALADVISORY' ||
          key == 'RATING') {
        final val = entry.value.trim().toLowerCase();
        if (val == '1' ||
            val == 'true' ||
            val == 'yes' ||
            val == 'explicit' ||
            val == 'ex' ||
            val.contains('explicit')) {
          return true;
        }
      }
    }
    return false;
  }

  /// Returns `true` if [tags] contain a compilation flag indicating Various Artists.
  static bool isCompilationFromTags(Map<String, String> tags) {
    if (tags.isEmpty) return false;
    for (final entry in tags.entries) {
      final key = entry.key
          .toUpperCase()
          .replaceAll(' ', '')
          .replaceAll('_', '')
          .replaceAll('-', '');
      if (key == 'COMPILATION' || key == 'TCMP' || key == 'CPIL') {
        final val = entry.value.trim().toLowerCase();
        if (val == '1' || val == 'true' || val == 'yes') {
          return true;
        }
      }
    }
    return false;
  }

  Future<MetadataResult> _probeWithMediaKit(String path) async {
    final player = Player();
    try {
      await player
          .open(Media(path), play: false)
          .timeout(
            const Duration(seconds: 8),
            onTimeout: () {
              throw TimeoutException('media_kit open timed out for $path');
            },
          );
      Duration known = player.state.duration;
      if (known <= Duration.zero) {
        known = await player.stream.duration
            .firstWhere((duration) => duration > Duration.zero)
            .timeout(
              const Duration(seconds: 4),
              onTimeout: () => player.state.duration,
            );
      }

      String? title;
      String? artist;
      String? albumArtist;
      String? album;
      int? trackNumber;
      int? discNumber;
      String? genre;
      bool isExplicit = false;
      bool isCompilation = false;
      Map<String, String> rawTags = const {};
      int? sampleRate = player.state.audioParams.sampleRate;
      int? bitrate;

      try {
        final platform = player.platform;
        final b =
            await (platform as dynamic).getProperty('audio-bitrate') ??
            await (platform as dynamic).getProperty('demux-bitrate') ??
            await (platform as dynamic).getProperty('bitrate');
        if (b != null) {
          final parsed = int.tryParse(b.toString());
          if (parsed != null && parsed > 0) {
            bitrate = parsed > 10000 ? (parsed ~/ 1000) : parsed;
          }
        }
      } catch (error, stack) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'MediaDurationReader bitrate property probe failed ($path)',
        );
      }

      if (bitrate == null && known > Duration.zero) {
        final file = File(path);
        if (file.existsSync()) {
          final sizeInBytes = file.lengthSync();
          final durationSec = known.inMilliseconds / 1000.0;
          if (durationSec > 0) {
            bitrate = ((sizeInBytes * 8) / (durationSec * 1000)).round();
          }
        }
      }

      try {
        final platform = player.platform;
        final value = await (platform as dynamic).getProperty('metadata');
        if (value != null && value is String && value.isNotEmpty) {
          final Map<String, dynamic> rawMeta = json.decode(value);
          final meta = rawMeta.map(
            (k, v) => MapEntry(k.toLowerCase(), v.toString()),
          );
          title = meta['title'];
          final rawAlbumArtist =
              meta['album_artist'] ??
              meta['albumartist'] ??
              meta['album artist'] ??
              meta['album-artist'] ??
              meta['performer'];
          final trackArtist = meta['artist'] ?? meta['composer'];

          artist = (trackArtist != null && trackArtist.trim().isNotEmpty)
              ? trackArtist.trim()
              : rawAlbumArtist?.trim();
          albumArtist = rawAlbumArtist?.trim();
          album = meta['album'];
          genre = meta['genre'];

          final rawTrack = meta['track'];
          if (rawTrack != null) {
            final slashIdx = rawTrack.indexOf('/');
            final trackStr = slashIdx != -1
                ? rawTrack.substring(0, slashIdx)
                : rawTrack;
            trackNumber = int.tryParse(trackStr.trim());
          }

          final rawDisc = meta['disc'];
          if (rawDisc != null) {
            final slashIdx = rawDisc.indexOf('/');
            final discStr = slashIdx != -1
                ? rawDisc.substring(0, slashIdx)
                : rawDisc;
            discNumber = int.tryParse(discStr.trim());
          }

          // Capture the complete raw tag map with UPPER_SNAKE_CASE keys.
          final Map<String, String> tagsMap = meta.map(
            (k, v) => MapEntry(k.toUpperCase(), v),
          );
          if (albumArtist != null && albumArtist.isNotEmpty) {
            tagsMap['ALBUMARTIST'] = albumArtist;
          }
          if (trackArtist != null && trackArtist.trim().isNotEmpty) {
            tagsMap['ARTIST'] = trackArtist.trim();
          }
          final rawLyrics =
              tagsMap['LYRICS'] ??
              tagsMap['SYNCEDLYRICS'] ??
              tagsMap['UNSYNCEDLYRICS'];
          if (rawLyrics != null && rawLyrics.trim().isNotEmpty) {
            final trimmedLyrics = rawLyrics.trim();
            tagsMap['LYRICS'] = trimmedLyrics;
            if (LrcParser.parse(trimmedLyrics).isSynced) {
              tagsMap.putIfAbsent('SYNCEDLYRICS', () => trimmedLyrics);
            } else {
              tagsMap.putIfAbsent('UNSYNCEDLYRICS', () => trimmedLyrics);
            }
          }
          rawTags = tagsMap;
          isExplicit = isExplicitFromTags(rawTags);
          isCompilation = isCompilationFromTags(rawTags);
          if (isCompilation && (albumArtist == null || albumArtist.isEmpty)) {
            albumArtist = 'Various Artists';
          }
          if (albumArtist != null) {
            final trimmed = albumArtist.trim();
            if (trimmed.toLowerCase() == 'various' ||
                trimmed.toLowerCase() == 'various artists') {
              albumArtist = 'Various Artists';
            }
          }
        }
      } catch (error, stack) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'MediaDurationReader metadata parse failed ($path)',
        );
      }

      final ext = p.extension(path).toLowerCase();
      if (ext == '.opus' || ext == '.ogg') {
        final oggTags = await _readOggOpusVorbisComments(File(path));
        if (oggTags.isNotEmpty) {
          final merged = Map<String, String>.from(oggTags)..addAll(rawTags);
          rawTags = merged;
          title ??= oggTags['TITLE'];
          artist ??= oggTags['ARTIST'];
          album ??= oggTags['ALBUM'];
          final oggAlbumArtist =
              oggTags['ALBUMARTIST'] ?? oggTags['ALBUM ARTIST'];
          if (oggAlbumArtist != null && oggAlbumArtist.trim().isNotEmpty) {
            albumArtist ??= oggAlbumArtist.trim();
          }
        }
      }

      final mbzTrackId =
          rawTags['MUSICBRAINZ_TRACKID'] ??
          rawTags['MUSICBRAINZ TRACK ID'] ??
          rawTags['MUSICBRAINZ_RECORDINGID'];
      final mbzArtistId =
          rawTags['MUSICBRAINZ_ARTISTID'] ?? rawTags['MUSICBRAINZ ARTIST ID'];
      final mbzAlbumId = extractAlbumMusicBrainzId(rawTags);
      final mbzAlbumArtistId =
          rawTags['MUSICBRAINZ_ALBUMARTISTID'] ??
          rawTags['MUSICBRAINZ ALBUM ARTIST ID'];

      final sanitizedRawTags = <String, String>{};
      for (final entry in rawTags.entries) {
        final cleanKey = sanitizeTagValue(entry.key).toUpperCase();
        final cleanVal = sanitizeTagValue(entry.value);
        if (cleanKey.isNotEmpty && cleanVal.isNotEmpty) {
          sanitizedRawTags[cleanKey] = cleanVal;
        }
      }

      final parsedGenres = splitGenreList(
        genre,
        rawTags['GENRE'] != null ? [rawTags['GENRE']!] : null,
      );
      final primaryGenre = parsedGenres.isNotEmpty
          ? parsedGenres.first
          : (genre != null ? sanitizeTagValue(genre) : null);

      final parsedYear = parseReleaseYear(sanitizedRawTags);

      return MetadataResult(
        duration: known,
        title: title != null ? sanitizeTagValue(title) : null,
        artist: artist != null ? sanitizeTagValue(artist) : null,
        album: album != null ? sanitizeTagValue(album) : null,
        albumArtist: albumArtist != null ? sanitizeTagValue(albumArtist) : null,
        musicBrainzId: mbzTrackId != null ? sanitizeTagValue(mbzTrackId) : null,
        artistMusicBrainzId: mbzArtistId != null
            ? sanitizeTagValue(mbzArtistId)
            : null,
        albumMusicBrainzId: mbzAlbumId != null
            ? sanitizeTagValue(mbzAlbumId)
            : null,
        albumArtistMusicBrainzId: mbzAlbumArtistId != null
            ? sanitizeTagValue(mbzAlbumArtistId)
            : null,
        isCompilation: isCompilation,
        trackNumber: trackNumber,
        discNumber: discNumber,
        year: parsedYear,
        genre: primaryGenre,
        genres: parsedGenres,
        isExplicit: isExplicit,
        rawTags: sanitizedRawTags,
        bitrate: bitrate,
        sampleRate: sampleRate,
      );
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: '_probeWithMediaKit failed for $path',
      );
      return const MetadataResult(duration: Duration.zero, isCorrupted: true);
    } finally {
      await player.dispose();
    }
  }
}

/// Parses PCM/WAVE container duration from the RIFF header asynchronously.
///
/// Returns `null` when the file is not a readable WAVE file.
Future<Duration?> readWavDuration(File file) async {
  if (!await file.exists()) {
    return null;
  }

  RandomAccessFile? raf;
  try {
    raf = await file.open(mode: FileMode.read);
    final length = await raf.length();
    if (length < 44) {
      return null;
    }

    final riff = await raf.read(12);
    if (!_equalsAscii(riff, 0, 'RIFF') || !_equalsAscii(riff, 8, 'WAVE')) {
      return null;
    }

    int? byteRate;
    int? dataSize;

    while (await raf.position() + 8 <= length) {
      final chunkHeader = await raf.read(8);
      if (chunkHeader.length < 8) {
        break;
      }
      final chunkId = String.fromCharCodes(chunkHeader.sublist(0, 4));
      final chunkSize = ByteData.sublistView(
        chunkHeader,
      ).getUint32(4, Endian.little);
      final chunkEnd = await raf.position() + chunkSize;
      if (chunkEnd > length) {
        break;
      }

      if (chunkId == 'fmt ' && chunkSize >= 16) {
        final fmt = await raf.read(16);
        byteRate = ByteData.sublistView(fmt).getUint32(8, Endian.little);
        if (chunkSize > 16) {
          await raf.setPosition(await raf.position() + (chunkSize - 16));
        }
      } else if (chunkId == 'data') {
        dataSize = chunkSize;
        await raf.setPosition(chunkEnd);
      } else {
        await raf.setPosition(chunkEnd);
      }

      // RIFF chunks are word-aligned.
      if (chunkSize.isOdd && await raf.position() < length) {
        await raf.setPosition(await raf.position() + 1);
      }

      if (byteRate != null && dataSize != null) {
        break;
      }
    }

    if (byteRate == null ||
        byteRate <= 0 ||
        dataSize == null ||
        dataSize <= 0) {
      return null;
    }

    final millis = ((dataSize * 1000) / byteRate).round();
    return Duration(milliseconds: millis);
  } catch (error, stack) {
    CrashlyticsService.recordNonFatal(
      error,
      stack,
      reason: 'readWavDuration failed for ${file.path}',
    );
    return null;
  } finally {
    await raf?.close();
  }
}

bool _equalsAscii(Uint8List bytes, int offset, String value) {
  if (offset + value.length > bytes.length) {
    return false;
  }
  for (var i = 0; i < value.length; i++) {
    if (bytes[offset + i] != value.codeUnitAt(i)) {
      return false;
    }
  }
  return true;
}
