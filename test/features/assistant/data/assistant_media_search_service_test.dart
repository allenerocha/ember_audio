// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/assistant/data/assistant_media_search_service.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/player/data/media_kit_audio_handler.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockPlaylistRepository extends Mock implements PlaylistRepository {}

class MockMediaKitAudioHandler extends Mock implements MediaKitAudioHandler {}

void main() {
  late MockLibraryRepository mockLibraryRepository;
  late MockPlaylistRepository mockPlaylistRepository;
  late MockMediaKitAudioHandler mockAudioHandler;
  late AssistantMediaSearchService service;

  final sampleTrack = Track(
    id: 'track-1',
    title: 'Bohemian Rhapsody',
    artist: 'Queen',
    album: 'A Night at the Opera',
    path: '/path/to/song.mp3',
    durationMs: 354000,
    format: 'mp3',
    source: TrackSource.local,
    createdAt: DateTime.now(),
  );

  final sampleArtist = const ArtistOverview(
    id: 'queen-id',
    name: 'Queen',
    trackCount: 1,
    albumCount: 1,
  );

  final sampleAlbum = const AlbumOverview(
    id: 'album-id',
    artistName: 'Queen',
    title: 'A Night at the Opera',
    trackCount: 1,
  );

  final samplePlaylist = Playlist(
    id: 'playlist-1',
    name: 'Rock Classics',
    trackCount: 1,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  setUp(() {
    mockLibraryRepository = MockLibraryRepository();
    mockPlaylistRepository = MockPlaylistRepository();
    mockAudioHandler = MockMediaKitAudioHandler();

    when(
      () => mockPlaylistRepository.watchPlaylists(),
    ).thenAnswer((_) => Stream.value([samplePlaylist]));

    when(
      () => mockPlaylistRepository.getPlaylistTracks('playlist-1'),
    ).thenAnswer((_) async => Success([sampleTrack]));

    when(
      () => mockLibraryRepository.getArtistOverviews(),
    ).thenAnswer((_) async => Success([sampleArtist]));

    when(
      () => mockLibraryRepository.getTracksForArtist('Queen'),
    ).thenAnswer((_) async => Success([sampleTrack]));

    when(() => mockLibraryRepository.searchLibrary(any())).thenAnswer(
      (_) async => LibrarySearchResults(
        artists: [sampleArtist],
        albums: [sampleAlbum],
        tracks: [
          TrackOverview(
            id: sampleTrack.id,
            title: sampleTrack.title,
            artist: sampleTrack.artist,
            album: sampleTrack.album,
            durationMs: sampleTrack.durationMs,
            format: sampleTrack.format,
          ),
        ],
      ),
    );

    when(
      () => mockLibraryRepository.getTracksForAlbum('Queen', 'album-id'),
    ).thenAnswer((_) async => Success([sampleTrack]));

    when(
      () => mockLibraryRepository.getTracks(),
    ).thenAnswer((_) async => Success([sampleTrack]));

    when(() => mockAudioHandler.trackQueue).thenReturn([]);
    when(
      () => mockAudioHandler.setTrackQueue(
        any(),
        startIndex: any(named: 'startIndex'),
      ),
    ).thenAnswer((_) async {});

    service = AssistantMediaSearchService(
      libraryRepository: mockLibraryRepository,
      playlistRepository: mockPlaylistRepository,
      audioHandler: mockAudioHandler,
    );
  });

  test('playFromSearch handles explicit playlist mediaType request', () async {
    final result = await service.playFromSearch(
      query: 'Rock Classics',
      mediaType: 'playlist',
    );

    expect(result, isTrue);
    verify(
      () => mockPlaylistRepository.getPlaylistTracks('playlist-1'),
    ).called(1);
    verify(() => mockAudioHandler.setTrackQueue([sampleTrack])).called(1);
  });

  test('playFromSearch handles explicit artist mediaType request', () async {
    final result = await service.playFromSearch(
      query: 'Queen',
      mediaType: 'artist',
    );

    expect(result, isTrue);
    verify(() => mockLibraryRepository.getTracksForArtist('Queen')).called(1);
    verify(() => mockAudioHandler.setTrackQueue([sampleTrack])).called(1);
  });

  test('playFromSearch handles explicit album mediaType request', () async {
    final result = await service.playFromSearch(
      query: 'A Night at the Opera',
      mediaType: 'album',
    );

    expect(result, isTrue);
    verify(
      () => mockLibraryRepository.getTracksForAlbum('Queen', 'album-id'),
    ).called(1);
    verify(() => mockAudioHandler.setTrackQueue([sampleTrack])).called(1);
  });

  test('playFromSearch handles explicit track mediaType request', () async {
    final result = await service.playFromSearch(
      query: 'Bohemian Rhapsody',
      mediaType: 'track',
    );

    expect(result, isTrue);
    verify(() => mockLibraryRepository.getTracks()).called(1);
    verify(
      () => mockAudioHandler.setTrackQueue([sampleTrack], startIndex: 0),
    ).called(1);
  });

  test(
    'playFromSearch handles spoken playlist command "play playlist Rock Classics"',
    () async {
      final result = await service.playFromSearch(
        query: 'play playlist Rock Classics',
      );

      expect(result, isTrue);
      verify(
        () => mockPlaylistRepository.getPlaylistTracks('playlist-1'),
      ).called(1);
      verify(() => mockAudioHandler.setTrackQueue([sampleTrack])).called(1);
    },
  );

  test(
    'playFromSearch handles spoken artist command "play artist Queen"',
    () async {
      final result = await service.playFromSearch(query: 'play artist Queen');

      expect(result, isTrue);
      verify(() => mockLibraryRepository.getTracksForArtist('Queen')).called(1);
      verify(() => mockAudioHandler.setTrackQueue([sampleTrack])).called(1);
    },
  );

  test(
    'playFromSearch handles spoken album command "play album A Night at the Opera"',
    () async {
      final result = await service.playFromSearch(
        query: 'play album A Night at the Opera',
      );

      expect(result, isTrue);
      verify(
        () => mockLibraryRepository.getTracksForAlbum('Queen', 'album-id'),
      ).called(1);
      verify(() => mockAudioHandler.setTrackQueue([sampleTrack])).called(1);
    },
  );

  test(
    'playFromSearch handles spoken track command "play track Bohemian Rhapsody"',
    () async {
      final result = await service.playFromSearch(
        query: 'play track Bohemian Rhapsody',
      );

      expect(result, isTrue);
      verify(() => mockLibraryRepository.getTracks()).called(1);
      verify(
        () => mockAudioHandler.setTrackQueue([sampleTrack], startIndex: 0),
      ).called(1);
    },
  );

  test(
    'playFromSearch handles conversational "play Bohemian Rhapsody" without explicit type',
    () async {
      final result = await service.playFromSearch(
        query: 'play Bohemian Rhapsody',
      );

      expect(result, isTrue);
      verify(
        () => mockAudioHandler.setTrackQueue([sampleTrack], startIndex: 0),
      ).called(1);
    },
  );
}
