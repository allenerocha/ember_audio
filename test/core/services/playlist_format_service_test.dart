// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/playlist_format_service.dart';

void main() {
  group('PlaylistFormatService', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('playlist_test_');
    });

    tearDown(() async {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('parseM3u parses extended M3U content correctly', () {
      const m3uContent = '''
#EXTM3U
#PLAYLIST:My Favorite Jams
#EXTINF:180,Daft Punk - One More Time
/music/daft_punk/one_more_time.mp3
#EXTINF:240,Stardust - Music Sounds Better With You
/music/stardust/music_sounds_better.flac
''';

      final parsed = PlaylistFormatService.parseM3u(
        m3uContent,
        defaultTitle: 'Default',
      );

      expect(parsed.title, equals('My Favorite Jams'));
      expect(parsed.items.length, equals(2));

      expect(parsed.items[0].title, equals('One More Time'));
      expect(parsed.items[0].artist, equals('Daft Punk'));
      expect(parsed.items[0].durationMs, equals(180000));
      expect(
        parsed.items[0].location,
        equals('/music/daft_punk/one_more_time.mp3'),
      );

      expect(parsed.items[1].title, equals('Music Sounds Better With You'));
      expect(parsed.items[1].artist, equals('Stardust'));
      expect(parsed.items[1].durationMs, equals(240000));
      expect(
        parsed.items[1].location,
        equals('/music/stardust/music_sounds_better.flac'),
      );
    });

    test('parseXspf parses XSPF playlist XML correctly', () {
      const xspfContent = '''
<?xml version="1.0" encoding="UTF-8"?>
<playlist version="1" xmlns="http://xspf.org/ns/0/">
  <title>Chill Synthwave</title>
  <trackList>
    <track>
      <location>file:///music/synth/resonance.mp3</location>
      <title>Resonance</title>
      <creator>HOME</creator>
      <album>Odyssey</album>
      <duration>212000</duration>
    </track>
  </trackList>
</playlist>
''';

      final parsed = PlaylistFormatService.parseXspf(xspfContent);

      expect(parsed.title, equals('Chill Synthwave'));
      expect(parsed.items.length, equals(1));
      final track = parsed.items[0];
      expect(track.title, equals('Resonance'));
      expect(track.artist, equals('HOME'));
      expect(track.album, equals('Odyssey'));
      expect(track.durationMs, equals(212000));
    });

    test('serializeM3u and serializeXspf generate valid formats', () {
      final List<Track> tracks = [
        Track(
          id: 't1',
          path: '/music/track1.mp3',
          title: 'Track One',
          artist: 'Artist A',
          album: 'Album X',
          durationMs: 180000,
          format: 'mp3',
          source: .local,
          createdAt: DateTime.now(),
        ),
      ];

      final m3uStr = PlaylistFormatService.serialize(
        'Party Mix',
        tracks,
        PlaylistFormat.m3u8,
      );
      expect(m3uStr, contains('#EXTM3U'));
      expect(m3uStr, contains('#PLAYLIST:Party Mix'));
      expect(m3uStr, contains('#EXTINF:180,Artist A - Track One'));
      expect(m3uStr, contains('/music/track1.mp3'));

      final xspfStr = PlaylistFormatService.serialize(
        'Party Mix',
        tracks,
        PlaylistFormat.xspf,
      );
      expect(xspfStr, contains('<title>Party Mix</title>'));
      expect(xspfStr, contains('<title>Track One</title>'));
      expect(xspfStr, contains('<creator>Artist A</creator>'));
      expect(xspfStr, contains('<duration>180000</duration>'));
    });

    test('exportToFile and parseFile roundtrip works', () async {
      final List<Track> tracks = [
        Track(
          id: 't1',
          path: '/music/song.flac',
          title: 'Song',
          artist: 'Singer',
          album: 'Record',
          durationMs: 200000,
          format: 'flac',
          source: .local,
          createdAt: DateTime.now(),
        ),
      ];

      final file = await PlaylistFormatService.exportToFile(
        'Roundtrip',
        tracks,
        '${tempDir.path}/test.xspf',
        PlaylistFormat.xspf,
      );

      expect(await file.exists(), isTrue);

      final parsed = await PlaylistFormatService.parseFile(file);
      expect(parsed.title, equals('Roundtrip'));
      expect(parsed.items.length, equals(1));
      expect(parsed.items[0].title, equals('Song'));
      expect(parsed.items[0].artist, equals('Singer'));
      expect(parsed.items[0].durationMs, equals(200000));
    });
  });
}
