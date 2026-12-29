// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:path/path.dart' as p;
import 'package:ember_audio/core/domain/entities.dart';

/// Supported playlist formats.
enum PlaylistFormat { m3u, m3u8, xspf }

/// Data representation of an item inside a playlist.
class ParsedPlaylistItem {
  const ParsedPlaylistItem({
    required this.location,
    this.title,
    this.artist,
    this.album,
    this.durationMs,
  });

  final String location;
  final String? title;
  final String? artist;
  final String? album;
  final int? durationMs;
}

/// Data representation of a parsed playlist document.
class ParsedPlaylist {
  const ParsedPlaylist({required this.title, required this.items});

  final String title;
  final List<ParsedPlaylistItem> items;
}

/// Utility for parsing and serializing playlists in M3U, M3U8, and XSPF formats.
class PlaylistFormatService {
  const PlaylistFormatService._();

  /// Parses a playlist file and detects format based on file extension.
  static Future<ParsedPlaylist> parseFile(File file) async {
    final extension = p.extension(file.path).toLowerCase();
    final content = await file.readAsString();
    final baseDir = file.parent.path;
    final defaultTitle = p.basenameWithoutExtension(file.path);

    if (extension == '.xspf') {
      return parseXspf(content, baseDir: baseDir, defaultTitle: defaultTitle);
    } else {
      return parseM3u(content, baseDir: baseDir, defaultTitle: defaultTitle);
    }
  }

  /// Parses M3U or M3U8 text content.
  static ParsedPlaylist parseM3u(
    String content, {
    String? baseDir,
    String defaultTitle = 'Untitled Playlist',
  }) {
    final lines = content.split(RegExp(r'\r?\n'));
    String title = defaultTitle;
    final items = <ParsedPlaylistItem>[];

    String? pendingTitle;
    String? pendingArtist;
    int? pendingDurationMs;

    for (var rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      if (line.startsWith('#PLAYLIST:')) {
        title = line.substring('#PLAYLIST:'.length).trim();
      } else if (line.startsWith('#EXTINF:')) {
        final extInfo = line.substring('#EXTINF:'.length).trim();
        final commaIdx = extInfo.indexOf(',');
        if (commaIdx != -1) {
          final durationStr = extInfo.substring(0, commaIdx).trim();
          final metaStr = extInfo.substring(commaIdx + 1).trim();
          final durationSec = int.tryParse(durationStr);
          if (durationSec != null && durationSec > 0) {
            pendingDurationMs = durationSec * 1000;
          }

          if (metaStr.contains(' - ')) {
            final parts = metaStr.split(' - ');
            pendingArtist = parts.first.trim();
            pendingTitle = parts.sublist(1).join(' - ').trim();
          } else {
            pendingTitle = metaStr;
          }
        }
      } else if (!line.startsWith('#')) {
        String location = line;
        if (location.startsWith('file://')) {
          try {
            location = Uri.parse(location).toFilePath();
          } catch (error, stack) {
            CrashlyticsService.recordNonFatal(
              error,
              stack,
              reason: 'playlist M3U file:// parse failed ($location)',
            );
            location = location.replaceFirst('file://', '');
          }
        }

        if (baseDir != null &&
            !p.isAbsolute(location) &&
            !location.contains('://')) {
          location = p.normalize(p.join(baseDir, location));
        }

        items.add(
          ParsedPlaylistItem(
            location: location,
            title: pendingTitle,
            artist: pendingArtist,
            durationMs: pendingDurationMs,
          ),
        );

        pendingTitle = null;
        pendingArtist = null;
        pendingDurationMs = null;
      }
    }

    return ParsedPlaylist(title: title, items: items);
  }

  /// Parses XSPF XML text content.
  static ParsedPlaylist parseXspf(
    String content, {
    String? baseDir,
    String defaultTitle = 'Untitled Playlist',
  }) {
    String title = defaultTitle;

    final titleMatch = RegExp(
      r'<playlist[^>]*>[\s\S]*?<title>([^<]+)</title>',
      caseSensitive: false,
    ).firstMatch(content);
    if (titleMatch != null && titleMatch.group(1) != null) {
      title = _unescapeXml(titleMatch.group(1)!.trim());
    }

    final items = <ParsedPlaylistItem>[];
    final trackRegex = RegExp(
      r'<track>([\s\S]*?)</track>',
      caseSensitive: false,
    );
    final matches = trackRegex.allMatches(content);

    for (final match in matches) {
      final trackBlock = match.group(1) ?? '';
      final locMatch = RegExp(
        r'<location>([^<]+)</location>',
        caseSensitive: false,
      ).firstMatch(trackBlock);
      if (locMatch == null || locMatch.group(1) == null) continue;

      String location = _unescapeXml(locMatch.group(1)!.trim());
      if (location.startsWith('file://')) {
        try {
          location = Uri.parse(location).toFilePath();
        } catch (error, stack) {
          CrashlyticsService.recordNonFatal(
            error,
            stack,
            reason: 'playlist XSPF file:// parse failed ($location)',
          );
          location = location.replaceFirst('file://', '');
        }
      }

      if (baseDir != null &&
          !p.isAbsolute(location) &&
          !location.contains('://')) {
        location = p.normalize(p.join(baseDir, location));
      }

      final tMatch = RegExp(
        r'<title>([^<]+)</title>',
        caseSensitive: false,
      ).firstMatch(trackBlock);
      final cMatch = RegExp(
        r'<creator>([^<]+)</creator>',
        caseSensitive: false,
      ).firstMatch(trackBlock);
      final aMatch = RegExp(
        r'<album>([^<]+)</album>',
        caseSensitive: false,
      ).firstMatch(trackBlock);
      final dMatch = RegExp(
        r'<duration>([^<]+)</duration>',
        caseSensitive: false,
      ).firstMatch(trackBlock);

      final trackTitle = tMatch?.group(1) != null
          ? _unescapeXml(tMatch!.group(1)!.trim())
          : null;
      final artist = cMatch?.group(1) != null
          ? _unescapeXml(cMatch!.group(1)!.trim())
          : null;
      final album = aMatch?.group(1) != null
          ? _unescapeXml(aMatch!.group(1)!.trim())
          : null;
      final durationMs = dMatch?.group(1) != null
          ? int.tryParse(dMatch!.group(1)!.trim())
          : null;

      items.add(
        ParsedPlaylistItem(
          location: location,
          title: trackTitle,
          artist: artist,
          album: album,
          durationMs: durationMs,
        ),
      );
    }

    return ParsedPlaylist(title: title, items: items);
  }

  /// Serializes playlist and tracks into specified [PlaylistFormat].
  static String serialize(
    String playlistTitle,
    List<Track> tracks,
    PlaylistFormat format,
  ) {
    switch (format) {
      case PlaylistFormat.m3u:
      case PlaylistFormat.m3u8:
        return serializeM3u(playlistTitle, tracks);
      case PlaylistFormat.xspf:
        return serializeXspf(playlistTitle, tracks);
    }
  }

  /// Serializes tracks into M3U / M3U8 text.
  static String serializeM3u(String playlistTitle, List<Track> tracks) {
    final buffer = StringBuffer();
    buffer.writeln('#EXTM3U');
    buffer.writeln('#PLAYLIST:$playlistTitle');

    for (final track in tracks) {
      final sec = (track.durationMs / 1000).round();
      final artistStr = track.artist.isNotEmpty ? '${track.artist} - ' : '';
      buffer.writeln('#EXTINF:$sec,$artistStr${track.title}');
      buffer.writeln(track.path);
    }

    return buffer.toString();
  }

  /// Serializes tracks into XSPF XML text.
  static String serializeXspf(String playlistTitle, List<Track> tracks) {
    final buffer = StringBuffer();
    buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    buffer.writeln('<playlist version="1" xmlns="http://xspf.org/ns/0/">');
    buffer.writeln('  <title>${_escapeXml(playlistTitle)}</title>');
    buffer.writeln('  <trackList>');

    for (final track in tracks) {
      buffer.writeln('    <track>');
      final uri = Uri.file(track.path).toString();
      buffer.writeln('      <location>${_escapeXml(uri)}</location>');
      if (track.title.isNotEmpty) {
        buffer.writeln('      <title>${_escapeXml(track.title)}</title>');
      }
      if (track.artist.isNotEmpty) {
        buffer.writeln('      <creator>${_escapeXml(track.artist)}</creator>');
      }
      if (track.album.isNotEmpty) {
        buffer.writeln('      <album>${_escapeXml(track.album)}</album>');
      }
      if (track.durationMs > 0) {
        buffer.writeln('      <duration>${track.durationMs}</duration>');
      }
      buffer.writeln('    </track>');
    }

    buffer.writeln('  </trackList>');
    buffer.writeln('</playlist>');

    return buffer.toString();
  }

  /// Serializes and writes playlist to [targetFilePath].
  static Future<File> exportToFile(
    String playlistTitle,
    List<Track> tracks,
    String targetFilePath,
    PlaylistFormat format,
  ) async {
    final file = File(targetFilePath);
    await file.parent.create(recursive: true);
    final content = serialize(playlistTitle, tracks, format);
    await file.writeAsString(content);
    return file;
  }

  static String _escapeXml(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  static String _unescapeXml(String input) {
    return input
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&apos;', "'");
  }
}
