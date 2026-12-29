// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:equatable/equatable.dart';

/// Represents a single line of lyrics with an optional timestamp.
class LyricLine extends Equatable {
  /// Creates a [LyricLine].
  const LyricLine({this.timestamp, required this.text});

  /// Timestamp for synced lyrics line (null if unsynced).
  final Duration? timestamp;

  /// Text content of the lyric line.
  final String text;

  @override
  List<Object?> get props => [timestamp, text];
}

/// Represents the complete lyrics data for a track.
class Lyrics extends Equatable {
  /// Creates a [Lyrics] instance.
  const Lyrics({required this.lines, this.rawText, this.sourcePath});

  /// All lyric lines.
  final List<LyricLine> lines;

  /// Unparsed raw string content.
  final String? rawText;

  /// Source file path if loaded from a `.lrc` file.
  final String? sourcePath;

  /// Indicates whether the lyrics contain timestamp sync points.
  bool get isSynced => lines.any((line) => line.timestamp != null);

  /// Indicates whether there are no lyric lines.
  bool get isEmpty => lines.isEmpty;

  @override
  List<Object?> get props => [lines, rawText, sourcePath];
}

/// Parser for LRC format synced/unsynced lyrics strings.
abstract final class LrcParser {
  static final RegExp _timestampRegExp = RegExp(
    r'\[(\d{1,3}):(\d{2})(?:[.:](\d{2,3}))?\]',
  );

  /// Parses raw LRC/text content into a [Lyrics] object.
  static Lyrics parse(String content, {String? sourcePath}) {
    if (content.trim().isEmpty) {
      return Lyrics(lines: const [], rawText: content, sourcePath: sourcePath);
    }

    final rawLines = content.split(RegExp(r'\r?\n'));
    final parsedLines = <LyricLine>[];
    int offsetMs = 0;

    for (final rawLine in rawLines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      // Check for [offset: +/-ms] header tag
      final offsetMatch = RegExp(
        r'\[offset:\s*([+-]?\d+)\]',
        caseSensitive: false,
      ).firstMatch(line);
      if (offsetMatch != null) {
        offsetMs = int.tryParse(offsetMatch.group(1)!) ?? 0;
        continue;
      }

      // Filter out metadata header tags like [ar: Artist], [ti: Title], etc.
      if (RegExp(r'^\[[a-zA-Z]{2,6}:.*\]$').hasMatch(line)) {
        continue;
      }

      final matches = _timestampRegExp.allMatches(line).toList();
      if (matches.isNotEmpty) {
        for (int mi = 0; mi < matches.length; mi++) {
          final match = matches[mi];
          final minutes = int.parse(match.group(1)!);
          final seconds = int.parse(match.group(2)!);
          final subStr = match.group(3);

          int ms = 0;
          if (subStr != null) {
            if (subStr.length == 1) {
              ms = int.parse(subStr) * 100;
            } else if (subStr.length == 2) {
              ms = int.parse(subStr) * 10;
            } else if (subStr.length >= 3) {
              ms = int.parse(subStr.substring(0, 3));
            }
          }

          var totalMs = minutes * 60 * 1000 + seconds * 1000 + ms + offsetMs;
          if (totalMs < 0) totalMs = 0;

          // Extract text between this timestamp tag and the next one (or end
          // of line). Supports both the traditional one-timestamp-per-line
          // format and the inline format where all timestamps and lyrics are
          // concatenated on a single line: [mm:ss]text1[mm:ss]text2…
          final textStart = match.end;
          final textEnd = mi + 1 < matches.length
              ? matches[mi + 1].start
              : line.length;
          var text = line.substring(textStart, textEnd).trim();
          if (text.isEmpty && matches.last.end < line.length) {
            text = line.substring(matches.last.end).trim();
          }

          parsedLines.add(
            LyricLine(
              timestamp: Duration(milliseconds: totalMs),
              text: text,
            ),
          );
        }
      } else {
        // Unsynced plain text line
        parsedLines.add(LyricLine(timestamp: null, text: line));
      }
    }

    // Sort synced lines chronologically if timestamps are present
    if (parsedLines.any((line) => line.timestamp != null)) {
      parsedLines.sort((a, b) {
        if (a.timestamp == null && b.timestamp == null) return 0;
        if (a.timestamp == null) return 1;
        if (b.timestamp == null) return -1;
        return a.timestamp!.compareTo(b.timestamp!);
      });
    }

    return Lyrics(lines: parsedLines, rawText: content, sourcePath: sourcePath);
  }
}
