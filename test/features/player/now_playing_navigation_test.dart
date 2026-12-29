// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/pages/album_tracks_page.dart';
import 'package:ember_audio/features/library/presentation/pages/artist_albums_page.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/pages/now_playing_page.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerRepository extends Mock implements PlayerRepository {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

class MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

class MockLibraryBloc extends MockBloc<LibraryEvent, LibraryState>
    implements LibraryBloc {}

class MockPlaylistBloc extends MockBloc<PlaylistEvent, PlaylistState>
    implements PlaylistBloc {}

void main() {
  late MockPlayerRepository playerRepository;
  late MockLibraryRepository libraryRepository;
  late MockPlayerBloc playerBloc;
  late MockSettingsBloc settingsBloc;
  late MockLibraryBloc libraryBloc;
  late MockPlaylistBloc playlistBloc;

  setUp(() {
    playerRepository = MockPlayerRepository();
    libraryRepository = MockLibraryRepository();
    playerBloc = MockPlayerBloc();
    settingsBloc = MockSettingsBloc();
    libraryBloc = MockLibraryBloc();
    playlistBloc = MockPlaylistBloc();

    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    getIt.registerSingleton<LibraryRepository>(libraryRepository);

    when(
      () => libraryRepository.watchTrackOverviewsForAlbum(any(), any()),
    ).thenAnswer((_) => Stream.value([]));
    when(
      () => libraryRepository.watchAlbumFavorite(any()),
    ).thenAnswer((_) => Stream.value(false));
    when(
      () => libraryRepository.watchTracksForArtist(any()),
    ).thenAnswer((_) => Stream.value([]));
    when(
      () => libraryRepository.watchAlbumOverviewsForArtist(any()),
    ).thenAnswer((_) => Stream.value([]));
    when(
      () => libraryRepository.watchAppearsOnAlbumOverviewsForArtist(any()),
    ).thenAnswer((_) => Stream.value([]));

    when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => settingsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => settingsBloc.state).thenReturn(const SettingsState());
    when(() => libraryBloc.stream).thenAnswer((_) => const Stream.empty());
    when(
      () => libraryBloc.state,
    ).thenReturn(const LibraryState(isLoading: false));
    when(() => playlistBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => playlistBloc.state).thenReturn(const PlaylistState());
  });

  tearDown(() {
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
  });

  Track createSampleTrack({
    String title = 'Bohemian Rhapsody',
    String artist = 'Queen',
    String album = 'A Night at the Opera',
  }) {
    return Track(
      id: 'track-1',
      path: '/music/bohemian.mp3',
      title: title,
      artist: artist,
      album: album,
      albumId: 'album-1',
      artistId: 'artist-1',
      durationMs: 354000,
      format: 'mp3',
      source: TrackSource.local,
      createdAt: DateTime.utc(2026, 1, 1),
    );
  }

  Widget buildTestWidget({
    required Track track,
    required VoidCallback onCollapse,
    Size size = const Size(400, 800),
  }) {
    when(
      () => playerBloc.state,
    ).thenReturn(PlayerViewState(currentTrack: track, isPlaying: true));

    return MultiBlocProvider(
      providers: [
        BlocProvider<PlayerBloc>.value(value: playerBloc),
        BlocProvider<SettingsBloc>.value(value: settingsBloc),
        BlocProvider<LibraryBloc>.value(value: libraryBloc),
        BlocProvider<PlaylistBloc>.value(value: playlistBloc),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(size: size),
          child: Scaffold(
            body: SizedBox(
              width: size.width,
              height: size.height,
              child: NowPlayingPage(
                playerRepository: playerRepository,
                onCollapse: onCollapse,
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'tapping track title triggers onCollapse and navigates to AlbumTracksPage',
    (tester) async {
      bool collapsed = false;
      final track = createSampleTrack();

      await tester.pumpWidget(
        buildTestWidget(
          track: track,
          onCollapse: () {
            collapsed = true;
          },
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final titleFinder = find.text('Bohemian Rhapsody');
      expect(titleFinder, findsOneWidget);

      await tester.tap(titleFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(collapsed, isTrue);
      expect(find.byType(AlbumTracksPage), findsOneWidget);
    },
  );

  testWidgets(
    'tapping artist triggers onCollapse and navigates to ArtistAlbumsPage',
    (tester) async {
      bool collapsed = false;
      final track = createSampleTrack();

      await tester.pumpWidget(
        buildTestWidget(
          track: track,
          onCollapse: () {
            collapsed = true;
          },
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final artistFinder = find.text('Queen');
      expect(artistFinder, findsOneWidget);

      await tester.tap(artistFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(collapsed, isTrue);
      expect(find.byType(ArtistAlbumsPage), findsOneWidget);
    },
  );

  testWidgets(
    'tapping track title in landscape mode navigates to AlbumTracksPage',
    (tester) async {
      tester.view.physicalSize = const Size(800, 400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool collapsed = false;
      final track = createSampleTrack();

      await tester.pumpWidget(
        buildTestWidget(
          track: track,
          size: const Size(800, 400),
          onCollapse: () {
            collapsed = true;
          },
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final titleFinder = find.text('Bohemian Rhapsody');
      expect(titleFinder, findsOneWidget);

      await tester.tap(titleFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(collapsed, isTrue);
      expect(find.byType(AlbumTracksPage), findsOneWidget);
    },
  );

  testWidgets(
    'tapping artist in landscape mode navigates to ArtistAlbumsPage',
    (tester) async {
      tester.view.physicalSize = const Size(800, 400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool collapsed = false;
      final track = createSampleTrack();

      await tester.pumpWidget(
        buildTestWidget(
          track: track,
          size: const Size(800, 400),
          onCollapse: () {
            collapsed = true;
          },
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final artistFinder = find.text('Queen');
      expect(artistFinder, findsOneWidget);

      await tester.tap(artistFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(collapsed, isTrue);
      expect(find.byType(ArtistAlbumsPage), findsOneWidget);
    },
  );
}
