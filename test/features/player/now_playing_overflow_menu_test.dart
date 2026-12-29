// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/pages/album_tracks_page.dart';
import 'package:ember_audio/features/library/presentation/pages/artist_albums_page.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/pages/now_playing_page.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerRepository extends Mock implements PlayerRepository {}

class MockPlaylistRepository extends Mock implements PlaylistRepository {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

class MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

class MockLibraryBloc extends MockBloc<LibraryEvent, LibraryState>
    implements LibraryBloc {}

class MockPlaylistBloc extends MockBloc<PlaylistEvent, PlaylistState>
    implements PlaylistBloc {}

class MockRemoteBloc extends MockBloc<RemoteEvent, RemoteState>
    implements RemoteBloc {}

void main() {
  late MockPlayerRepository playerRepository;
  late MockLibraryRepository libraryRepository;
  late MockPlayerBloc playerBloc;
  late MockSettingsBloc settingsBloc;
  late MockLibraryBloc libraryBloc;
  late MockPlaylistBloc playlistBloc;
  late MockRemoteBloc remoteBloc;

  setUp(() {
    playerRepository = MockPlayerRepository();
    libraryRepository = MockLibraryRepository();
    playerBloc = MockPlayerBloc();
    settingsBloc = MockSettingsBloc();
    libraryBloc = MockLibraryBloc();
    playlistBloc = MockPlaylistBloc();
    remoteBloc = MockRemoteBloc();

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
    when(() => remoteBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => remoteBloc.state).thenReturn(const RemoteState());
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
    String? activePlaylistId,
  }) {
    when(() => playerBloc.state).thenReturn(
      PlayerViewState(
        currentTrack: track,
        isPlaying: true,
        activePlaylistId: activePlaylistId,
      ),
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider<PlayerBloc>.value(value: playerBloc),
        BlocProvider<SettingsBloc>.value(value: settingsBloc),
        BlocProvider<LibraryBloc>.value(value: libraryBloc),
        BlocProvider<PlaylistBloc>.value(value: playlistBloc),
        BlocProvider<RemoteBloc>.value(value: remoteBloc),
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

  group('NowPlaying Overflow Dropdown Menu', () {
    testWidgets(
      'shows overflow menu icon button and displays all 6 options when opened',
      (tester) async {
        final track = createSampleTrack();

        await tester.pumpWidget(
          buildTestWidget(track: track, onCollapse: () {}),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final menuButton = find.byKey(const Key('now_playing_overflow_menu'));
        expect(menuButton, findsOneWidget);

        await tester.tap(menuButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(
          find.byKey(const Key('now_playing_menu_add_to_playlist')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('now_playing_menu_download')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('now_playing_menu_hide')), findsOneWidget);
        expect(
          find.byKey(const Key('now_playing_menu_go_to_album')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('now_playing_menu_go_to_artist')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('now_playing_menu_edit_tags')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'selecting "Go to Album" navigates to AlbumTracksPage and collapses',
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

        final menuButton = find.byKey(const Key('now_playing_overflow_menu'));
        await tester.tap(menuButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        final goToAlbumItem = find.byKey(
          const Key('now_playing_menu_go_to_album'),
        );
        await tester.tap(goToAlbumItem);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(collapsed, isTrue);
        expect(find.byType(AlbumTracksPage), findsOneWidget);
      },
    );

    testWidgets(
      'selecting "Go to Artist" navigates to ArtistAlbumsPage and collapses',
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

        final menuButton = find.byKey(const Key('now_playing_overflow_menu'));
        await tester.tap(menuButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        final goToArtistItem = find.byKey(
          const Key('now_playing_menu_go_to_artist'),
        );
        await tester.tap(goToArtistItem);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(collapsed, isTrue);
        expect(find.byType(ArtistAlbumsPage), findsOneWidget);
      },
    );

    testWidgets('selecting "Hide" trashes track and requests next track', (
      tester,
    ) async {
      final track = createSampleTrack();
      when(
        () => libraryRepository.trashTrack(track.id),
      ).thenAnswer((_) async => const Success(null));

      await tester.pumpWidget(buildTestWidget(track: track, onCollapse: () {}));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final menuButton = find.byKey(const Key('now_playing_overflow_menu'));
      await tester.tap(menuButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      final hideItem = find.byKey(const Key('now_playing_menu_hide'));
      await tester.tap(hideItem);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      verify(() => libraryRepository.trashTrack(track.id)).called(1);
      verify(() => playerBloc.add(const PlayerNextRequested())).called(1);
    });

    testWidgets(
      'does not show "Remove from Playlist" when not playing from a playlist',
      (tester) async {
        final track = createSampleTrack();

        await tester.pumpWidget(
          buildTestWidget(track: track, onCollapse: () {}),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final menuButton = find.byKey(const Key('now_playing_overflow_menu'));
        await tester.tap(menuButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(
          find.byKey(const Key('now_playing_menu_remove_from_playlist')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'shows "Remove from Playlist" and dispatches event when playing from a playlist',
      (tester) async {
        final track = createSampleTrack();

        await tester.pumpWidget(
          buildTestWidget(
            track: track,
            onCollapse: () {},
            activePlaylistId: 'playlist-123',
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final menuButton = find.byKey(const Key('now_playing_overflow_menu'));
        await tester.tap(menuButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        final removeItem = find.byKey(
          const Key('now_playing_menu_remove_from_playlist'),
        );
        expect(removeItem, findsOneWidget);
        expect(find.text('Remove from Playlist'), findsOneWidget);

        await tester.tap(removeItem);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        verify(
          () => playlistBloc.add(
            const PlaylistRemoveTracksRequested(
              playlistId: 'playlist-123',
              trackIds: ['track-1'],
            ),
          ),
        ).called(1);
        expect(find.byType(SnackBar), findsOneWidget);
      },
    );

    testWidgets(
      'falls back to PlaylistRepository when PlaylistBloc is not in context',
      (tester) async {
        final playlistRepository = MockPlaylistRepository();
        getIt.registerSingleton<PlaylistRepository>(playlistRepository);
        when(
          () => playlistRepository.removeTracksFromPlaylist(any(), any()),
        ).thenAnswer((_) async => const Success(null));

        final track = createSampleTrack();
        when(() => playerBloc.state).thenReturn(
          PlayerViewState(
            currentTrack: track,
            isPlaying: true,
            activePlaylistId: 'playlist-123',
          ),
        );

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<PlayerBloc>.value(value: playerBloc),
              BlocProvider<SettingsBloc>.value(value: settingsBloc),
              BlocProvider<LibraryBloc>.value(value: libraryBloc),
              BlocProvider<RemoteBloc>.value(value: remoteBloc),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: MediaQuery(
                data: const MediaQueryData(size: Size(400, 800)),
                child: Scaffold(
                  body: SizedBox(
                    width: 400,
                    height: 800,
                    child: NowPlayingPage(
                      playerRepository: playerRepository,
                      onCollapse: () {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final menuButton = find.byKey(const Key('now_playing_overflow_menu'));
        await tester.tap(menuButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        final removeItem = find.byKey(
          const Key('now_playing_menu_remove_from_playlist'),
        );
        await tester.tap(removeItem);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        verify(
          () => playlistRepository.removeTracksFromPlaylist('playlist-123', [
            'track-1',
          ]),
        ).called(1);
        expect(find.byType(SnackBar), findsOneWidget);

        getIt.unregister<PlaylistRepository>();
      },
    );

    testWidgets('does not show Offload for pure local track', (tester) async {
      final track = createSampleTrack();

      await tester.pumpWidget(buildTestWidget(track: track, onCollapse: () {}));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.byKey(const Key('now_playing_overflow_menu')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byKey(const Key('now_playing_menu_offload')), findsNothing);
    });

    testWidgets(
      'shows Offload instead of Download for downloaded remote track and offloads on tap',
      (tester) async {
        final track = Track(
          id: 'remote-dl-1',
          path: '/docs/library/remote-dl-1.flac',
          remotePath: 'id:777',
          title: 'Downloaded Remote Track',
          artist: 'Queen',
          album: 'A Night at the Opera',
          albumId: 'album-1',
          artistId: 'artist-1',
          durationMs: 354000,
          format: 'flac',
          source: TrackSource.local,
          createdAt: DateTime.utc(2026, 1, 1),
        );
        final reverted = track.copyWith(
          path: 'remote://srv-1/id:777',
          source: TrackSource.remote,
        );

        when(
          () => libraryRepository.offloadTracks(['remote-dl-1']),
        ).thenAnswer((_) async => Success([reverted]));

        await tester.pumpWidget(
          buildTestWidget(track: track, onCollapse: () {}),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        await tester.tap(find.byKey(const Key('now_playing_overflow_menu')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(
          find.byKey(const Key('now_playing_menu_download')),
          findsNothing,
        );
        final offloadItem = find.byKey(const Key('now_playing_menu_offload'));
        expect(offloadItem, findsOneWidget);

        await tester.tap(offloadItem);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        verify(
          () => libraryRepository.offloadTracks(['remote-dl-1']),
        ).called(1);
        verify(() => playerBloc.add(PlayerTracksUpdated([reverted]))).called(1);
        expect(find.byType(SnackBar), findsOneWidget);
      },
    );
  });
}
