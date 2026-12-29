// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/domain/entities.dart' as entities;
import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:ember_audio/features/library/data/repositories/library_repository_impl.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/playlists/data/mood_playlist_service.dart';
import 'package:ember_audio/features/playlists/data/repositories/playlist_repository_impl.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockArtworkThumbnailService extends Mock
    implements ArtworkThumbnailService {}

class MockTrackTagRepository extends Mock implements TrackTagRepository {}

class MockMoodPlaylistService extends Mock implements MoodPlaylistService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late LibraryRepositoryImpl libraryRepo;
  late PlaylistRepositoryImpl playlistRepo;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('fav_sort_test_');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          if (methodCall.method == 'getApplicationDocumentsDirectory') {
            return tempDir.path;
          }
          return null;
        });

    db = AppDatabase(NativeDatabase.memory());
    libraryRepo = LibraryRepositoryImpl(
      db,
      MockArtworkThumbnailService(),
      MockTrackTagRepository(),
      MockMoodPlaylistService(),
    );
    playlistRepo = PlaylistRepositoryImpl(db);

    await db
        .into(db.artists)
        .insert(ArtistsCompanion.insert(id: 'artist-1', name: 'Test Artist'));
    await db
        .into(db.albums)
        .insert(
          AlbumsCompanion.insert(
            id: 'album-1',
            title: 'Test Album',
            artistId: const Value('artist-1'),
          ),
        );

    // Insert 3 favorite tracks with distinct createdAtMs (oldest to newest)
    for (var i = 1; i <= 3; i++) {
      final file = File('${tempDir.path}/track$i.mp3');
      await file.writeAsBytes([i]);
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track-$i',
              path: file.path,
              title: 'Track $i',
              artistId: const Value('artist-1'),
              albumId: const Value('album-1'),
              durationMs: const Value(180000),
              format: 'mp3',
              source: TrackSource.local,
              createdAtMs: i * 1000,
              isFavorite: const Value(true),
            ),
          );
    }
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('Favorites Playlist Sorting and Playback', () {
    test(
      'tracks in favorites playlist stay in order when a track ends playback',
      () async {
        // 1. Sort by oldest added (track-1, track-2, track-3)
        final reorderResult = await playlistRepo.reorderTracks(
          PlaylistRepository.kFavoritesPlaylistId,
          ['track-1', 'track-2', 'track-3'],
          sortBy: PlaylistSortOption.dateAddedAsc,
        );
        expect(reorderResult.isSuccess, isTrue);

        // Verify initial order
        var overviews = await playlistRepo
            .watchPlaylistTrackOverviews(
              PlaylistRepository.kFavoritesPlaylistId,
            )
            .first;
        expect(overviews.map((t) => t.id).toList(), [
          'track-1',
          'track-2',
          'track-3',
        ]);

        // Also verify Playlist entity reflects dateAddedAsc sortBy
        final playlists = await playlistRepo.watchPlaylists().first;
        final favPlaylist = playlists.firstWhere(
          (p) => p.id == PlaylistRepository.kFavoritesPlaylistId,
        );
        expect(favPlaylist.sortBy, PlaylistSortOption.dateAddedAsc);

        // 2. Simulate track-2 finishing playback (incrementPlayCount updates last_played_at_ms to now)
        await libraryRepo.incrementPlayCount('track-2');

        // 3. Verify track-2 does NOT jump to index 0 or change position
        overviews = await playlistRepo
            .watchPlaylistTrackOverviews(
              PlaylistRepository.kFavoritesPlaylistId,
            )
            .first;
        expect(
          overviews.map((t) => t.id).toList(),
          ['track-1', 'track-2', 'track-3'],
          reason:
              'Track must stay at index 1 and not jump to top on playback finish',
        );

        final fullTracks = await playlistRepo
            .watchPlaylistTracks(PlaylistRepository.kFavoritesPlaylistId)
            .first;
        expect(fullTracks.map((t) => t.id).toList(), [
          'track-1',
          'track-2',
          'track-3',
        ]);

        // Simulate track-3 finishing playback
        await libraryRepo.incrementPlayCount('track-3');
        final getTracksResult = await playlistRepo.getPlaylistTracks(
          PlaylistRepository.kFavoritesPlaylistId,
        );
        expect(getTracksResult.dataOrThrow.map((t) => t.id).toList(), [
          'track-1',
          'track-2',
          'track-3',
        ]);
      },
    );

    test(
      'reordering favorites playlist persists custom and newest-added sort',
      () async {
        // Sort by newest added (track-3, track-2, track-1)
        final reorderResult = await playlistRepo.reorderTracks(
          PlaylistRepository.kFavoritesPlaylistId,
          ['track-3', 'track-2', 'track-1'],
          sortBy: PlaylistSortOption.dateAddedDesc,
        );
        expect(reorderResult.isSuccess, isTrue);

        // Verify watchPlaylists preserves dateAddedDesc
        final playlists = await playlistRepo.watchPlaylists().first;
        final favPlaylist = playlists.firstWhere(
          (p) => p.id == PlaylistRepository.kFavoritesPlaylistId,
        );
        expect(favPlaylist.sortBy, PlaylistSortOption.dateAddedDesc);

        // Verify tracks order
        var overviews = await playlistRepo
            .watchPlaylistTrackOverviews(
              PlaylistRepository.kFavoritesPlaylistId,
            )
            .first;
        expect(overviews.map((t) => t.id).toList(), [
          'track-3',
          'track-2',
          'track-1',
        ]);

        // Play track-1 (now at the bottom of the list)
        await libraryRepo.incrementPlayCount('track-1');

        overviews = await playlistRepo
            .watchPlaylistTrackOverviews(
              PlaylistRepository.kFavoritesPlaylistId,
            )
            .first;
        expect(overviews.map((t) => t.id).toList(), [
          'track-3',
          'track-2',
          'track-1',
        ], reason: 'track-1 must remain at bottom and not jump to top');
      },
    );

    test('un-favoriting a track removes it from favorites playlist', () async {
      await playlistRepo.reorderTracks(
        PlaylistRepository.kFavoritesPlaylistId,
        ['track-1', 'track-2', 'track-3'],
        sortBy: PlaylistSortOption.dateAddedAsc,
      );

      // Un-favorite track-2
      final toggleResult = await libraryRepo.toggleTrackFavorite('track-2');
      expect(toggleResult.isSuccess, isTrue);
      expect(toggleResult.dataOrThrow, isFalse);

      final overviews = await playlistRepo
          .watchPlaylistTrackOverviews(PlaylistRepository.kFavoritesPlaylistId)
          .first;
      expect(overviews.map((t) => t.id).toList(), ['track-1', 'track-3']);
    });
  });
}
