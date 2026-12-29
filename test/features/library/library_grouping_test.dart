// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/library/domain/library_grouping.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const grouping = LibraryGrouping();
  final now = DateTime.utc(2026, 1, 1);

  Track track({
    required String id,
    required String artist,
    required String album,
    required String title,
  }) {
    return Track(
      id: id,
      path: '/$id.mp3',
      title: title,
      artist: artist,
      album: album,
      durationMs: 1000,
      format: 'mp3',
      source: .local,
      createdAt: now,
    );
  }

  final tracks = [
    track(id: '1', artist: 'B Artist', album: 'Z Album', title: 'Song 2'),
    track(id: '2', artist: 'A Artist', album: 'A Album', title: 'Song 1'),
    track(id: '3', artist: 'A Artist', album: 'B Album', title: 'Song 3'),
    track(id: '4', artist: '', album: '', title: 'Loose'),
  ];

  test('artists are sorted and unknown fallback applied', () {
    final artists = grouping.artists(tracks, unknownArtist: 'Unknown artist');
    expect(artists, ['A Artist', 'B Artist', 'Unknown artist']);
  });

  test('albums are scoped to artist and sorted', () {
    final albums = grouping.albumsForArtist(
      tracks,
      'A Artist',
      unknownArtist: 'Unknown artist',
      unknownAlbum: 'Unknown album',
    );
    expect(albums, ['A Album', 'B Album']);
  });

  test('songs are scoped to album and sorted by title', () {
    final songs = grouping.tracksForAlbum(
      tracks,
      artistLabel: 'B Artist',
      albumLabel: 'Z Album',
      unknownArtist: 'Unknown artist',
      unknownAlbum: 'Unknown album',
    );
    expect(songs.map((t) => t.title), ['Song 2']);
  });

  test('artists grouping respects LibraryGroupingMode', () {
    final multiArtistTracks = [
      Track(
        id: '1',
        path: '/1.mp3',
        title: 'Track 1',
        artist: 'Guest Artist',
        albumArtist: 'Main Album Artist',
        album: 'Album 1',
        durationMs: 1000,
        format: 'mp3',
        source: .local,
        createdAt: now,
      ),
      Track(
        id: '2',
        path: '/2.mp3',
        title: 'Track 2',
        artist: 'Main Album Artist',
        albumArtist: 'Main Album Artist',
        album: 'Album 1',
        durationMs: 1000,
        format: 'mp3',
        source: .local,
        createdAt: now,
      ),
    ];

    final byArtist = grouping.artists(
      multiArtistTracks,
      unknownArtist: 'Unknown',
      mode: LibraryGroupingMode.artist,
    );
    expect(byArtist, ['Guest Artist', 'Main Album Artist']);

    final byAlbumArtist = grouping.artists(
      multiArtistTracks,
      unknownArtist: 'Unknown',
      mode: LibraryGroupingMode.albumArtist,
    );
    expect(byAlbumArtist, ['Main Album Artist']);
  });
}
