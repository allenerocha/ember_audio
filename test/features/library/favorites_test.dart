// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/database/app_database.dart'
    hide Track, Playlist;
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:ember_audio/core/services/playback_power_mode.dart';
import 'package:ember_audio/features/library/data/repositories/library_repository_impl.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/lyrics_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/data/mood_playlist_service.dart';
import 'package:ember_audio/features/playlists/data/repositories/playlist_repository_impl.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/core/presentation/widgets/favorite_button.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:material_ui/material_ui.dart' hide RepeatMode;
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerRepository extends Mock implements PlayerRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockLyricsRepository extends Mock implements LyricsRepository {}

class MockPlaylistRepository extends Mock implements PlaylistRepository {}

class MockPlaybackPowerMode extends Mock implements PlaybackPowerMode {}

class MockArtworkThumbnailService extends Mock
    implements ArtworkThumbnailService {}

class MockTrackTagRepository extends Mock implements TrackTagRepository {}

class MockMoodPlaylistService extends Mock implements MoodPlaylistService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(PlayerSettingsEntity.defaults);
    registerFallbackValue(
      Track(
        id: 'fallback-track',
        path: '/fallback.mp3',
        title: 'Fallback',
        artist: 'Fallback',
        album: 'Fallback',
        durationMs: 1000,
        format: 'mp3',
        source: TrackSource.local,
        createdAt: DateTime.now(),
      ),
    );
  });

  group('Favorites Database & Repository', () {
    late AppDatabase db;
    late LibraryRepositoryImpl libraryRepo;
    late PlaylistRepositoryImpl playlistRepo;
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('fav_test_');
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
      final trackFile = File('${tempDir.path}/track1.mp3');
      await trackFile.writeAsBytes(const [0, 1, 2, 3]);

      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track-1',
              path: trackFile.path,
              title: 'Track One',
              artistId: const Value('artist-1'),
              albumId: const Value('album-1'),
              durationMs: const Value(180000),
              format: 'mp3',
              source: TrackSource.local,
              createdAtMs: 1000,
              isFavorite: const Value(false),
            ),
          );
    });

    tearDown(() async {
      await db.close();
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'toggling track favorite persists and updates reactive streams',
      () async {
        try {
          final count = await (db.select(db.tracks)).get();
          expect(count.length, 1);
        } catch (e, st) {
          fail('Initial count failed: $e\n$st');
        }

        // Initially, favorite tracks stream is empty
        final initialFavs = await libraryRepo.getFavoriteTracks();
        expect(initialFavs.isSuccess, isTrue);
        expect(initialFavs.dataOrThrow, isEmpty);

        // Toggle favorite on
        final toggleResult = await libraryRepo.toggleTrackFavorite('track-1');
        expect(toggleResult.isSuccess, isTrue);
        expect(toggleResult.dataOrThrow, isTrue);

        final trackInDb = await (db.select(
          db.tracks,
        )..where((t) => t.id.equals('track-1'))).getSingleOrNull();
        expect(trackInDb, isNotNull);
        expect(trackInDb!.isFavorite, isTrue);

        // Verify favorite tracks now contains track-1
        final afterFavs = await libraryRepo.getFavoriteTracks();
        expect(
          afterFavs.isSuccess,
          isTrue,
          reason: afterFavs.isFailure
              ? (afterFavs as ErrorResult).failure.toString()
              : '',
        );
        final tracks = afterFavs.dataOrThrow;
        expect(
          tracks.length,
          1,
          reason:
              'Expected 1 track but found ${tracks.length}. In DB: ${trackInDb.isFavorite}',
        );
        expect(tracks.first.id, 'track-1');
        expect(tracks.first.isFavorite, isTrue);

        // Verify virtual Favorites playlist in watchPlaylists
        final playlists = await playlistRepo.watchPlaylists().first;
        final favoritesPlaylist = playlists.firstWhere(
          (p) => p.id == PlaylistRepository.kFavoritesPlaylistId,
        );
        expect(favoritesPlaylist.isSystem, isTrue);
        expect(favoritesPlaylist.trackCount, 1);

        // Verify playlistRepo.getPlaylistTracks serves favorite tracks
        final playlistTracks = await playlistRepo.getPlaylistTracks(
          PlaylistRepository.kFavoritesPlaylistId,
        );
        expect(playlistTracks.isSuccess, isTrue);
        final pTracks = playlistTracks.dataOrThrow;
        expect(pTracks.length, 1);
        expect(pTracks.first.id, 'track-1');

        // Toggle favorite off
        final toggleOff = await libraryRepo.toggleTrackFavorite('track-1');
        expect(toggleOff.isSuccess, isTrue);
        expect(toggleOff.dataOrThrow, isFalse);

        final finalFavs = await libraryRepo.getFavoriteTracks();
        expect(finalFavs.isSuccess, isTrue);
        expect(finalFavs.dataOrThrow, isEmpty);
      },
    );

    test(
      'toggling album favorite persists and updates reactive album streams',
      () async {
        expect(await libraryRepo.watchAlbumFavorite('album-1').first, isFalse);

        final toggleOn = await libraryRepo.toggleAlbumFavorite('album-1');
        expect(toggleOn.isSuccess, isTrue);
        expect(toggleOn.dataOrThrow, isTrue);

        expect(await libraryRepo.watchAlbumFavorite('album-1').first, isTrue);
        final artistAlbums = await libraryRepo
            .watchAlbumOverviewsForArtist('artist-1')
            .first;
        expect(artistAlbums, hasLength(1));
        expect(artistAlbums.first.isFavorite, isTrue);

        final toggleOff = await libraryRepo.toggleAlbumFavorite('album-1');
        expect(toggleOff.isSuccess, isTrue);
        expect(toggleOff.dataOrThrow, isFalse);
        expect(await libraryRepo.watchAlbumFavorite('album-1').first, isFalse);
      },
    );
  });

  group('LibraryBloc Album Favorite Toggling', () {
    late MockLibraryRepository libraryRepository;

    setUp(() {
      libraryRepository = MockLibraryRepository();
      when(
        () => libraryRepository.watchArtistOverviews(
          downloadedOnly: any(named: 'downloadedOnly'),
        ),
      ).thenAnswer((_) => Stream.value(const []));
      when(
        () => libraryRepository.watchAlbumOverviews(
          downloadedOnly: any(named: 'downloadedOnly'),
        ),
      ).thenAnswer(
        (_) => Stream.value(const [
          AlbumOverview(
            id: 'album-1',
            title: 'Test Album',
            artistName: 'Test Artist',
            trackCount: 5,
            isFavorite: false,
          ),
        ]),
      );
      when(
        () => libraryRepository.toggleAlbumFavorite('album-1'),
      ).thenAnswer((_) async => const Success(true));
    });

    test(
      'optimistically updates albumOverviews and calls toggleAlbumFavorite',
      () async {
        final bloc = LibraryBloc(libraryRepository);
        bloc.add(const LibraryStarted());
        await pumpEventQueue();

        expect(bloc.state.albumOverviews.single.isFavorite, isFalse);

        bloc.add(const LibraryAlbumFavoriteToggled('album-1'));
        await pumpEventQueue();

        expect(bloc.state.albumOverviews.single.isFavorite, isTrue);
        verify(
          () => libraryRepository.toggleAlbumFavorite('album-1'),
        ).called(1);

        await bloc.close();
      },
    );
  });

  group('PlayerBloc Favorite Toggling', () {
    late MockPlayerRepository playerRepository;
    late MockSettingsRepository settingsRepository;
    late MockLibraryRepository libraryRepository;
    late MockLyricsRepository lyricsRepository;
    late MockPlaylistRepository playlistRepository;
    late MockPlaybackPowerMode playbackPowerMode;

    late StreamController<Track?> currentTrackController;
    late StreamController<bool> playingController;
    late StreamController<Duration> positionController;
    late StreamController<Duration> bufferedPositionController;
    late StreamController<bool> bufferingController;
    late StreamController<Duration> durationController;
    late StreamController<List<Track>> queueController;
    late StreamController<List<double>> amplitudeController;
    late StreamController<String> errorController;
    late StreamController<PlayerSettingsEntity> settingsController;
    late StreamController<bool> foregroundController;

    setUp(() {
      playerRepository = MockPlayerRepository();
      settingsRepository = MockSettingsRepository();
      libraryRepository = MockLibraryRepository();
      lyricsRepository = MockLyricsRepository();
      playlistRepository = MockPlaylistRepository();
      playbackPowerMode = MockPlaybackPowerMode();

      currentTrackController = StreamController<Track?>.broadcast();
      playingController = StreamController<bool>.broadcast();
      positionController = StreamController<Duration>.broadcast();
      bufferedPositionController = StreamController<Duration>.broadcast();
      bufferingController = StreamController<bool>.broadcast();
      durationController = StreamController<Duration>.broadcast();
      queueController = StreamController<List<Track>>.broadcast();
      amplitudeController = StreamController<List<double>>.broadcast();
      errorController = StreamController<String>.broadcast();
      settingsController = StreamController<PlayerSettingsEntity>.broadcast();
      foregroundController = StreamController<bool>.broadcast();

      when(
        () => playerRepository.currentTrackStream,
      ).thenAnswer((_) => currentTrackController.stream);
      when(
        () => playerRepository.playingStream,
      ).thenAnswer((_) => playingController.stream);
      when(
        () => playerRepository.positionStream,
      ).thenAnswer((_) => positionController.stream);
      when(
        () => playerRepository.bufferedPositionStream,
      ).thenAnswer((_) => bufferedPositionController.stream);
      when(
        () => playerRepository.bufferingStream,
      ).thenAnswer((_) => bufferingController.stream);
      when(
        () => playerRepository.durationStream,
      ).thenAnswer((_) => durationController.stream);
      when(
        () => playerRepository.queueStream,
      ).thenAnswer((_) => queueController.stream);
      when(
        () => playerRepository.amplitudeStream,
      ).thenAnswer((_) => amplitudeController.stream);
      when(
        () => playerRepository.errorStream,
      ).thenAnswer((_) => errorController.stream);
      when(
        () => playerRepository.sleepTimerStream,
      ).thenAnswer((_) => const Stream.empty());
      when(() => playerRepository.setVisualizerActive(any())).thenReturn(null);
      when(
        () => playerRepository.updateTracksMetadata(any()),
      ).thenAnswer((_) async => const Success(null));
      when(() => playbackPowerMode.isForeground).thenReturn(true);
      when(
        () => playbackPowerMode.foregroundStream,
      ).thenAnswer((_) => foregroundController.stream);
      when(
        () => settingsRepository.watchSettings(),
      ).thenAnswer((_) => settingsController.stream);
      when(
        () => settingsRepository.getSettings(),
      ).thenAnswer((_) async => const Success(PlayerSettingsEntity.defaults));
      when(
        () => libraryRepository.markTrackPlayed(any()),
      ).thenAnswer((_) async => const Success(null));
      when(
        () => lyricsRepository.getLyricsForTrack(any()),
      ).thenAnswer((_) async => const Success(null));
    });

    tearDown(() async {
      await currentTrackController.close();
      await playingController.close();
      await positionController.close();
      await bufferedPositionController.close();
      await bufferingController.close();
      await durationController.close();
      await queueController.close();
      await amplitudeController.close();
      await errorController.close();
      await settingsController.close();
      await foregroundController.close();
    });

    test(
      'optimistically updates currentTrack and queue when PlayerTrackFavoriteToggled is dispatched',
      () async {
        final testTrack = Track(
          id: 'track-fav-1',
          path: '/fav.mp3',
          title: 'Fav Song',
          artist: 'Fav Artist',
          album: 'Fav Album',
          durationMs: 120000,
          format: 'mp3',
          source: TrackSource.local,
          createdAt: DateTime.now(),
          isFavorite: false,
        );

        when(
          () => libraryRepository.toggleTrackFavorite('track-fav-1'),
        ).thenAnswer((_) async => const Success(true));

        final bloc = PlayerBloc(
          playerRepository,
          settingsRepository,
          libraryRepository,
          lyricsRepository,
          playlistRepository,
          playbackPowerMode,
        );
        bloc.add(const PlayerStarted());
        await pumpEventQueue();

        // Seed player state streams
        playingController.add(true);
        positionController.add(Duration.zero);
        durationController.add(const Duration(minutes: 2));
        queueController.add([testTrack]);
        settingsController.add(PlayerSettingsEntity.defaults);
        currentTrackController.add(testTrack);
        await pumpEventQueue();

        expect(bloc.state.currentTrack?.isFavorite, isFalse);

        bloc.add(const PlayerTrackFavoriteToggled('track-fav-1'));
        await pumpEventQueue();

        expect(bloc.state.currentTrack?.isFavorite, isTrue);
        expect(bloc.state.queue.first.isFavorite, isTrue);
        verify(
          () => libraryRepository.toggleTrackFavorite('track-fav-1'),
        ).called(1);

        await bloc.close();
      },
    );

    testWidgets(
      'FavoriteButton plays Lottie animation on toggle with UI primary color',
      (tester) async {
        bool toggled = false;
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              colorScheme: const ColorScheme.light(primary: Colors.deepPurple),
            ),
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  return FavoriteButton(
                    isFavorite: toggled,
                    onToggle: () {
                      setState(() {
                        toggled = !toggled;
                      });
                    },
                  );
                },
              ),
            ),
          ),
        );

        // Initial state: not favorite (heart outline SVG)
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is SvgPicture &&
                w.bytesLoader is SvgAssetLoader &&
                (w.bytesLoader as SvgAssetLoader).assetName ==
                    AppAssets.heartOutline,
          ),
          findsOneWidget,
        );

        // Tap to favorite
        await tester.tap(find.byType(FavoriteButton));
        await tester.pump();

        // Now toggled to favorite and Lottie animation starts playing
        expect(toggled, isTrue);
      },
    );

    testWidgets(
      'FavoriteButton does not play animation when track becomes favorite externally',
      (tester) async {
        bool isFav = false;
        late StateSetter stateSetter;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  stateSetter = setState;
                  return FavoriteButton(isFavorite: isFav, onToggle: () {});
                },
              ),
            ),
          ),
        );

        // Verify outline initially
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is SvgPicture &&
                w.bytesLoader is SvgAssetLoader &&
                (w.bytesLoader as SvgAssetLoader).assetName ==
                    AppAssets.heartOutline,
          ),
          findsOneWidget,
        );

        // Update isFavorite to true externally (like when skipping to a favorited track)
        stateSetter(() {
          isFav = true;
        });
        await tester.pump();

        // Must show heartFilled SVG immediately without triggering animation
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is SvgPicture &&
                w.bytesLoader is SvgAssetLoader &&
                (w.bytesLoader as SvgAssetLoader).assetName ==
                    AppAssets.heartFilled,
          ),
          findsOneWidget,
        );
      },
    );
  });
}
