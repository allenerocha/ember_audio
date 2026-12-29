// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/presentation/widgets/track_options_bottom_sheet.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    hide GlassButton, GlassButtonStyle;
import 'package:mocktail/mocktail.dart';

class MockPlayerBloc extends Mock implements PlayerBloc {}

class MockLibraryBloc extends Mock implements LibraryBloc {}

class MockPlaylistBloc extends Mock implements PlaylistBloc {}

class MockRemoteBloc extends Mock implements RemoteBloc {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

void main() {
  late MockPlayerBloc playerBloc;
  late MockLibraryBloc libraryBloc;
  late MockPlaylistBloc playlistBloc;
  late MockRemoteBloc remoteBloc;

  setUp(() {
    playerBloc = MockPlayerBloc();
    libraryBloc = MockLibraryBloc();
    playlistBloc = MockPlaylistBloc();
    remoteBloc = MockRemoteBloc();

    when(() => playerBloc.state).thenReturn(const PlayerViewState());
    when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());

    when(
      () => libraryBloc.state,
    ).thenReturn(const LibraryState(isLoading: false));
    when(() => libraryBloc.stream).thenAnswer((_) => const Stream.empty());

    when(() => playlistBloc.state).thenReturn(const PlaylistState());
    when(() => playlistBloc.stream).thenAnswer((_) => const Stream.empty());

    when(() => remoteBloc.state).thenReturn(const RemoteState());
    when(() => remoteBloc.stream).thenAnswer((_) => const Stream.empty());
  });

  tearDown(() {
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
  });

  Widget buildAppWithButton(TargetPlatform platform) {
    final track = Track(
      id: 'test_1',
      title: 'Test Track',
      artist: 'Test Artist',
      album: 'Test Album',
      path: '/test.mp3',
      format: 'mp3',
      source: TrackSource.local,
      durationMs: 120000,
      createdAt: DateTime.now(),
    );

    return MaterialApp(
      theme: ThemeData(platform: platform),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MultiBlocProvider(
        providers: [
          BlocProvider<PlayerBloc>.value(value: playerBloc),
          BlocProvider<LibraryBloc>.value(value: libraryBloc),
          BlocProvider<PlaylistBloc>.value(value: playlistBloc),
          BlocProvider<RemoteBloc>.value(value: remoteBloc),
        ],
        child: Builder(
          builder: (context) {
            return Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  showTrackOptionsMenu(context: context, track: track);
                },
                child: const Text('Open Options'),
              ),
            );
          },
        ),
      ),
    );
  }

  testWidgets('opens track options bottom sheet on Android', (tester) async {
    await tester.pumpWidget(buildAppWithButton(TargetPlatform.android));
    await tester.tap(find.text('Open Options'));
    await tester.pumpAndSettle();

    expect(find.text('Test Track'), findsOneWidget);
    expect(find.byType(GlassContainer), findsNothing);
  });

  testWidgets(
    'opens track options bottom sheet on iOS with Liquid Glass blur',
    (tester) async {
      await tester.pumpWidget(buildAppWithButton(TargetPlatform.iOS));
      await tester.tap(find.text('Open Options'));
      await tester.pumpAndSettle();

      expect(find.text('Test Track'), findsOneWidget);
      expect(find.byType(GlassContainer), findsOneWidget);
    },
  );

  testWidgets('pushes to root navigator when opened from nested navigator', (
    tester,
  ) async {
    final track = Track(
      id: 'test_1',
      title: 'Test Track',
      artist: 'Test Artist',
      album: 'Test Album',
      path: '/test.mp3',
      format: 'mp3',
      source: TrackSource.local,
      durationMs: 120000,
      createdAt: DateTime.now(),
    );

    final rootNavigatorKey = GlobalKey<NavigatorState>();
    final tabNavigatorKey = GlobalKey<NavigatorState>();

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: rootNavigatorKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<PlayerBloc>.value(value: playerBloc),
            BlocProvider<LibraryBloc>.value(value: libraryBloc),
            BlocProvider<PlaylistBloc>.value(value: playlistBloc),
            BlocProvider<RemoteBloc>.value(value: remoteBloc),
          ],
          child: Navigator(
            key: tabNavigatorKey,
            onGenerateRoute: (_) => MaterialPageRoute(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () {
                    showTrackOptionsMenu(context: context, track: track);
                  },
                  child: const Text('Open Options'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Options'));
    await tester.pumpAndSettle();

    // Verify modal bottom sheet is pushed onto the root navigator, not the nested tab navigator
    final bottomSheetRoute = ModalRoute.of(
      tester.element(find.text('Test Track')),
    );
    expect(bottomSheetRoute?.navigator, equals(rootNavigatorKey.currentState));
  });

  group('Download and Offload options', () {
    Widget buildForTrack(Track track) {
      return MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<PlayerBloc>.value(value: playerBloc),
            BlocProvider<LibraryBloc>.value(value: libraryBloc),
            BlocProvider<PlaylistBloc>.value(value: playlistBloc),
            BlocProvider<RemoteBloc>.value(value: remoteBloc),
          ],
          child: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () =>
                    showTrackOptionsMenu(context: context, track: track),
                child: const Text('Open Options'),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets(
      'shows Download and not Offload for non-downloaded remote track',
      (tester) async {
        final remoteTrack = Track(
          id: 'remote_1',
          title: 'Remote Song',
          artist: 'Artist',
          album: 'Album',
          path: 'remote://srv_1/id:42',
          remotePath: 'id:42',
          format: 'flac',
          source: TrackSource.remote,
          durationMs: 180000,
          createdAt: DateTime.now(),
        );

        await tester.pumpWidget(buildForTrack(remoteTrack));
        await tester.tap(find.text('Open Options'));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('track_options_download_tile')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('track_options_offload_tile')),
          findsNothing,
        );
      },
    );

    testWidgets('shows neither Download nor Offload for pure local track', (
      tester,
    ) async {
      final localTrack = Track(
        id: 'local_1',
        title: 'Local Song',
        artist: 'Artist',
        album: 'Album',
        path: '/music/local_song.mp3',
        format: 'mp3',
        source: TrackSource.local,
        durationMs: 180000,
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(buildForTrack(localTrack));
      await tester.tap(find.text('Open Options'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('track_options_download_tile')),
        findsNothing,
      );
      expect(find.byKey(const Key('track_options_offload_tile')), findsNothing);
    });

    testWidgets(
      'shows Offload and not Download for downloaded remote track and offloads on tap',
      (tester) async {
        final mockRepo = MockLibraryRepository();
        getIt.registerSingleton<LibraryRepository>(mockRepo);

        final downloadedTrack = Track(
          id: 'dl_1',
          title: 'Downloaded Remote Song',
          artist: 'Artist',
          album: 'Album',
          path: '/docs/library/dl_1.flac',
          remotePath: 'id:42',
          format: 'flac',
          source: TrackSource.local,
          durationMs: 180000,
          createdAt: DateTime.now(),
        );
        final revertedTrack = downloadedTrack.copyWith(
          path: 'remote://srv_1/id:42',
          source: TrackSource.remote,
        );

        when(
          () => mockRepo.offloadTracks(['dl_1']),
        ).thenAnswer((_) async => Success([revertedTrack]));

        await tester.pumpWidget(buildForTrack(downloadedTrack));
        await tester.tap(find.text('Open Options'));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('track_options_download_tile')),
          findsNothing,
        );
        final offloadTile = find.byKey(const Key('track_options_offload_tile'));
        expect(offloadTile, findsOneWidget);

        await tester.tap(offloadTile);
        await tester.pumpAndSettle();

        verify(() => mockRepo.offloadTracks(['dl_1'])).called(1);
        verify(
          () => playerBloc.add(PlayerTracksUpdated([revertedTrack])),
        ).called(1);
      },
    );
  });

  group('Page-scoped option consistency', () {
    test(
      'resolveTrackOptionActions excludes playlist options on non-playlist pages',
      () {
        final actions = resolveTrackOptionActions(
          hasNonCorrupted: true,
          isSingleTrack: true,
          canDownload: false,
          canOffload: false,
          isPlaylistDetail: false,
          canRemoveFromPlaylist: false,
          canReorder: false,
        );

        expect(
          actions,
          equals([
            TrackOptionAction.favorite,
            TrackOptionAction.addToQueue,
            TrackOptionAction.addToPlaylist,
            TrackOptionAction.editTags,
            TrackOptionAction.setLyricsFile,
            TrackOptionAction.setLyricsManually,
            TrackOptionAction.toggleMixtapeVisibility,
            TrackOptionAction.hide,
            TrackOptionAction.delete,
          ]),
        );
        expect(actions, isNot(contains(TrackOptionAction.removeFromPlaylist)));
        expect(actions, isNot(contains(TrackOptionAction.reorder)));
        expect(actions, isNot(contains(TrackOptionAction.goToAlbum)));
        expect(actions, isNot(contains(TrackOptionAction.goToArtist)));
      },
    );

    test(
      'resolveTrackOptionActions includes playlist options on playlist pages',
      () {
        final actions = resolveTrackOptionActions(
          hasNonCorrupted: true,
          isSingleTrack: true,
          canDownload: true,
          canOffload: true,
          isPlaylistDetail: true,
          canRemoveFromPlaylist: true,
          canReorder: true,
        );

        expect(
          actions,
          equals([
            TrackOptionAction.favorite,
            TrackOptionAction.addToQueue,
            TrackOptionAction.addToPlaylist,
            TrackOptionAction.download,
            TrackOptionAction.offload,
            TrackOptionAction.editTags,
            TrackOptionAction.setLyricsFile,
            TrackOptionAction.setLyricsManually,
            TrackOptionAction.removeFromPlaylist,
            TrackOptionAction.toggleMixtapeVisibility,
            TrackOptionAction.hide,
            TrackOptionAction.delete,
            TrackOptionAction.reorder,
            TrackOptionAction.goToAlbum,
            TrackOptionAction.goToArtist,
          ]),
        );
      },
    );

    test(
      'resolveTrackOptionActions omits single-track-only actions for multi-selection',
      () {
        final actions = resolveTrackOptionActions(
          hasNonCorrupted: true,
          isSingleTrack: false,
          canDownload: false,
          canOffload: false,
          isPlaylistDetail: true,
          canRemoveFromPlaylist: true,
          canReorder: true,
        );

        expect(actions, isNot(contains(TrackOptionAction.setLyricsFile)));
        expect(actions, isNot(contains(TrackOptionAction.setLyricsManually)));
        expect(actions, isNot(contains(TrackOptionAction.goToAlbum)));
        expect(actions, isNot(contains(TrackOptionAction.goToArtist)));
        expect(actions, contains(TrackOptionAction.removeFromPlaylist));
        expect(actions, contains(TrackOptionAction.reorder));
        expect(actions, contains(TrackOptionAction.editTags));
        expect(actions, contains(TrackOptionAction.hide));
        expect(actions, contains(TrackOptionAction.delete));
      },
    );

    testWidgets(
      'non-playlist sheet shows Edit Tags and Delete and hides playlist options',
      (tester) async {
        final track = Track(
          id: 't_album',
          title: 'Album Song',
          artist: 'Artist',
          album: 'Album',
          path: '/music/song.mp3',
          format: 'mp3',
          source: TrackSource.local,
          durationMs: 180000,
          createdAt: DateTime.now(),
        );

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MultiBlocProvider(
              providers: [
                BlocProvider<PlayerBloc>.value(value: playerBloc),
                BlocProvider<LibraryBloc>.value(value: libraryBloc),
                BlocProvider<PlaylistBloc>.value(value: playlistBloc),
                BlocProvider<RemoteBloc>.value(value: remoteBloc),
              ],
              child: Builder(
                builder: (context) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () => showTrackOptionsMenu(
                      context: context,
                      track: track,
                      isPlaylistDetail: false,
                    ),
                    child: const Text('Open Options'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Options'));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('track_options_favorite_tile')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('track_options_queue_tile')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('track_options_add_to_playlist_tile')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('track_options_edit_tags_tile')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('track_options_hide_tile')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('track_options_delete_tile')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('track_options_remove_from_playlist_tile')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('track_options_reorder_tile')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('track_options_go_to_album_tile')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('track_options_go_to_artist_tile')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'playlist sheet shows playlist options and respects canReorder',
      (tester) async {
        final track = Track(
          id: 't_pl',
          title: 'Playlist Song',
          artist: 'Artist',
          album: 'Album',
          path: '/music/song.mp3',
          format: 'mp3',
          source: TrackSource.local,
          durationMs: 180000,
          createdAt: DateTime.now(),
        );

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MultiBlocProvider(
              providers: [
                BlocProvider<PlayerBloc>.value(value: playerBloc),
                BlocProvider<LibraryBloc>.value(value: libraryBloc),
                BlocProvider<PlaylistBloc>.value(value: playlistBloc),
                BlocProvider<RemoteBloc>.value(value: remoteBloc),
              ],
              child: Builder(
                builder: (context) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () => showTrackOptionsMenu(
                      context: context,
                      track: track,
                      isPlaylistDetail: true,
                      playlistId: 'pl_1',
                      playlistItemId: 'item_1',
                      canReorder: false,
                    ),
                    child: const Text('Open Options'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Options'));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('track_options_remove_from_playlist_tile')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('track_options_edit_tags_tile')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('track_options_delete_tile')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('track_options_go_to_album_tile')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('track_options_go_to_artist_tile')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('track_options_reorder_tile')),
          findsNothing,
        );
      },
    );
  });
}
