// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart'
    hide Track, DownloadJob;
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/enums.dart' as enums;
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/pages/artist_albums_page.dart';
import 'package:ember_audio/features/library/presentation/widgets/multi_select_app_bar.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/widgets/playlist_select_sheet.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockLibraryBloc extends MockBloc<LibraryEvent, LibraryState>
    implements LibraryBloc {}

class MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

class MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

class MockPlaylistBloc extends MockBloc<PlaylistEvent, PlaylistState>
    implements PlaylistBloc {}

class MockRemoteBloc extends MockBloc<RemoteEvent, RemoteState>
    implements RemoteBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(const LibraryTracksDeleted([]));
    registerFallbackValue(
      const RemoteEnqueueDownloadRequested(
        serverId: '',
        remotePath: '',
        displayName: '',
      ),
    );
  });

  const channel = MethodChannel('plugins.flutter.io/path_provider');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        return '.';
      });

  late AppDatabase db;
  late MockLibraryRepository libraryRepository;
  late MockLibraryBloc libraryBloc;
  late MockPlayerBloc playerBloc;
  late MockSettingsBloc settingsBloc;
  late MockPlaylistBloc playlistBloc;
  late MockRemoteBloc remoteBloc;

  late StreamController<List<Track>> tracksController;
  late StreamController<List<AlbumOverview>> albumsController;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    libraryRepository = MockLibraryRepository();
    libraryBloc = MockLibraryBloc();
    playerBloc = MockPlayerBloc();
    settingsBloc = MockSettingsBloc();
    playlistBloc = MockPlaylistBloc();
    remoteBloc = MockRemoteBloc();

    tracksController = StreamController<List<Track>>.broadcast();
    albumsController = StreamController<List<AlbumOverview>>.broadcast();

    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    getIt.registerSingleton<AppDatabase>(db);
    getIt.registerSingleton<LibraryRepository>(libraryRepository);

    when(
      () => libraryRepository.watchTracksForArtist(any()),
    ).thenAnswer((_) => tracksController.stream);
    when(
      () => libraryRepository.watchAlbumOverviewsForArtist(any()),
    ).thenAnswer((_) => albumsController.stream);
    when(
      () => libraryRepository.watchAppearsOnAlbumOverviewsForArtist(any()),
    ).thenAnswer((_) => Stream.value(const <AlbumOverview>[]));

    whenListen(
      libraryBloc,
      const Stream<LibraryState>.empty(),
      initialState: const LibraryState(),
    );
    whenListen(
      playerBloc,
      const Stream<PlayerViewState>.empty(),
      initialState: const PlayerViewState(),
    );
    whenListen(
      playlistBloc,
      const Stream<PlaylistState>.empty(),
      initialState: const PlaylistState(isLoading: false),
    );
    whenListen(
      remoteBloc,
      const Stream<RemoteState>.empty(),
      initialState: const RemoteState(),
    );
    whenListen(
      settingsBloc,
      const Stream<SettingsState>.empty(),
      initialState: SettingsState(
        settings: PlayerSettingsEntity(
          visualizerStyle: enums.VisualizerStyle.bars,
          shuffleEnabled: false,
          repeatMode: enums.RepeatMode.off,
          themePreference: ThemePreference.system,
          themeScheme: enums.AppThemeScheme.ember,
          layoutMode: enums.LayoutMode.list,
          density: enums.AppDensity.normal,
        ),
      ),
    );
  });

  tearDown(() async {
    await tracksController.close();
    await albumsController.close();
    await db.close();
    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
  });

  Widget buildTestApp() {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(
        enums.AppThemeScheme.ember,
        density: enums.AppDensity.normal,
      ),
      home: MultiBlocProvider(
        providers: [
          BlocProvider<LibraryBloc>.value(value: libraryBloc),
          BlocProvider<PlayerBloc>.value(value: playerBloc),
          BlocProvider<SettingsBloc>.value(value: settingsBloc),
          BlocProvider<PlaylistBloc>.value(value: playlistBloc),
          BlocProvider<RemoteBloc>.value(value: remoteBloc),
        ],
        child: const ArtistAlbumsPage(artistLabel: 'Test Artist'),
      ),
    );
  }

  testWidgets(
    'uses kebab menu in MultiSelectAppBar instead of inline buttons and supports Offload',
    (tester) async {
      final downloadedRemoteTrack = Track(
        id: 't_dl',
        path: '/docs/library/t_dl.flac',
        remotePath: 'id:100',
        title: 'Downloaded Remote',
        artist: 'Test Artist',
        album: 'Downloaded Album',
        durationMs: 200000,
        format: 'flac',
        source: enums.TrackSource.local,
        createdAt: DateTime.utc(2026, 1, 1),
      );
      final revertedTrack = downloadedRemoteTrack.copyWith(
        path: 'remote://srv_1/id:100',
        source: enums.TrackSource.remote,
      );

      when(
        () => libraryRepository.getTracksForAlbum('Test Artist', 'alb_1'),
      ).thenAnswer((_) async => Success([downloadedRemoteTrack]));
      when(
        () => libraryRepository.offloadTracks(['t_dl']),
      ).thenAnswer((_) async => Success([revertedTrack]));

      await tester.pumpWidget(buildTestApp());
      albumsController.add(const [
        AlbumOverview(
          id: 'alb_1',
          title: 'Downloaded Album',
          artistName: 'Test Artist',
          trackCount: 1,
        ),
      ]);
      tracksController.add([downloadedRemoteTrack]);
      await tester.pumpAndSettle();

      // Long-press album to enter selection mode.
      await tester.longPress(find.text('Downloaded Album'));
      await tester.pumpAndSettle();

      final multiSelectAppBar = find.byType(MultiSelectAppBar);
      expect(multiSelectAppBar, findsOneWidget);
      expect(
        find.byKey(const Key('artist_albums_multi_select_menu')),
        findsOneWidget,
      );

      // Should not display inline action IconButtons in the app bar.
      expect(
        find.descendant(
          of: multiSelectAppBar,
          matching: find.byIcon(Icons.queue_play_next),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: multiSelectAppBar,
          matching: find.byIcon(Icons.playlist_add),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: multiSelectAppBar,
          matching: find.byIcon(Icons.delete_outline),
        ),
        findsNothing,
      );

      // Open kebab menu and verify options.
      await tester.tap(
        find.byKey(const Key('artist_albums_multi_select_menu')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Offload'), findsOneWidget);
      expect(find.text('Download'), findsNothing);
      expect(find.text('Queue'), findsOneWidget);
      expect(find.text('Add to playlist'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);

      await tester.tap(find.text('Offload'));
      await tester.pumpAndSettle();

      verify(() => libraryRepository.offloadTracks(['t_dl'])).called(1);
      verify(
        () => playerBloc.add(PlayerTracksUpdated([revertedTrack])),
      ).called(1);
      expect(find.byType(MultiSelectAppBar), findsNothing);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    },
  );

  testWidgets(
    'shows Download option for remote albums and enqueues downloads skipping active/completed jobs',
    (tester) async {
      final remoteTrack1 = Track(
        id: 't_r1',
        path: 'remote://srv_1/id:1',
        remotePath: 'id:1',
        title: 'Remote Song 1',
        artist: 'Test Artist',
        album: 'Remote Album',
        durationMs: 180000,
        format: 'mp3',
        source: enums.TrackSource.remote,
        createdAt: DateTime.utc(2026, 1, 1),
      );
      final remoteTrack2 = Track(
        id: 't_r2',
        path: 'remote://srv_1/id:2',
        remotePath: 'id:2',
        title: 'Remote Song 2',
        artist: 'Test Artist',
        album: 'Remote Album',
        durationMs: 210000,
        format: 'mp3',
        source: enums.TrackSource.remote,
        createdAt: DateTime.utc(2026, 1, 1),
      );

      whenListen(
        remoteBloc,
        const Stream<RemoteState>.empty(),
        initialState: RemoteState(
          jobs: [
            DownloadJob(
              id: 'job_1',
              serverId: 'srv_1',
              remotePath: 'id:2',
              localPath: '',
              displayName: 'Remote Song 2',
              status: DownloadStatus.queued,
              progress: 0,
              retryCount: 0,
              createdAt: DateTime.utc(2026, 1, 1),
              updatedAt: DateTime.utc(2026, 1, 1),
            ),
          ],
        ),
      );
      when(
        () => libraryRepository.getTracksForAlbum('Test Artist', 'alb_r'),
      ).thenAnswer((_) async => Success([remoteTrack1, remoteTrack2]));

      await tester.pumpWidget(buildTestApp());
      albumsController.add(const [
        AlbumOverview(
          id: 'alb_r',
          title: 'Remote Album',
          artistName: 'Test Artist',
          trackCount: 2,
        ),
      ]);
      tracksController.add([remoteTrack1, remoteTrack2]);
      await tester.pumpAndSettle();

      await tester.longPress(find.text('Remote Album'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('artist_albums_multi_select_menu')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Download'), findsOneWidget);
      expect(find.text('Offload'), findsNothing);
      expect(find.text('Queue'), findsOneWidget);
      expect(find.text('Add to playlist'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);

      await tester.tap(find.text('Download'));
      await tester.pumpAndSettle();

      verify(
        () => remoteBloc.add(
          const RemoteEnqueueDownloadRequested(
            serverId: 'srv_1',
            remotePath: 'id:1',
            displayName: 'Remote Song 1',
          ),
        ),
      ).called(1);
      verifyNever(
        () => remoteBloc.add(
          const RemoteEnqueueDownloadRequested(
            serverId: 'srv_1',
            remotePath: 'id:2',
            displayName: 'Remote Song 2',
          ),
        ),
      );
      expect(find.byType(MultiSelectAppBar), findsNothing);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    },
  );

  testWidgets(
    'hides Download and Offload for pure local albums and supports Queue and Delete',
    (tester) async {
      final localTrack = Track(
        id: 't_local',
        path: '/docs/library/t_local.mp3',
        title: 'Local Song',
        artist: 'Test Artist',
        album: 'Local Album',
        durationMs: 180000,
        format: 'mp3',
        source: enums.TrackSource.local,
        createdAt: DateTime.utc(2026, 1, 1),
      );

      when(
        () => libraryRepository.getTracksForAlbum('Test Artist', 'alb_local'),
      ).thenAnswer((_) async => Success([localTrack]));
      when(() => libraryBloc.add(any())).thenAnswer((invocation) {
        final event = invocation.positionalArguments.first;
        if (event is LibraryTracksDeleted) {
          event.completer?.complete(const Success(null));
        }
      });

      await tester.pumpWidget(buildTestApp());
      albumsController.add(const [
        AlbumOverview(
          id: 'alb_local',
          title: 'Local Album',
          artistName: 'Test Artist',
          trackCount: 1,
        ),
      ]);
      tracksController.add([localTrack]);
      await tester.pumpAndSettle();

      // Enter selection mode and test Queue.
      await tester.longPress(find.text('Local Album'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('artist_albums_multi_select_menu')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Download'), findsNothing);
      expect(find.text('Offload'), findsNothing);
      expect(find.text('Queue'), findsOneWidget);
      expect(find.text('Add to playlist'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);

      await tester.tap(find.text('Queue'));
      await tester.pumpAndSettle();

      verify(() => playerBloc.add(PlayerPlayNext([localTrack]))).called(1);
      expect(find.byType(MultiSelectAppBar), findsNothing);

      // Re-enter selection mode and test Add to playlist.
      await tester.longPress(find.text('Local Album'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('artist_albums_multi_select_menu')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add to playlist'));
      await tester.pumpAndSettle();

      expect(find.byType(MultiSelectAppBar), findsNothing);
      final sheetFinder = find.byType(PlaylistSelectSheet);
      expect(sheetFinder, findsOneWidget);
      expect(tester.widget<PlaylistSelectSheet>(sheetFinder).trackIds, [
        't_local',
      ]);
      Navigator.of(tester.element(sheetFinder)).pop();
      await tester.pumpAndSettle();

      // Re-enter selection mode and test Delete.
      await tester.longPress(find.text('Local Album'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('artist_albums_multi_select_menu')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Confirm deletion dialog.
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      verify(
        () => libraryBloc.add(
          any(
            that: isA<LibraryTracksDeleted>().having((e) => e.ids, 'ids', [
              't_local',
            ]),
          ),
        ),
      ).called(1);
      expect(find.byType(MultiSelectAppBar), findsNothing);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    },
  );

  testWidgets(
    'shows both Download and Offload when selected albums have both remote and downloaded tracks',
    (tester) async {
      final remoteTrack = Track(
        id: 't_r',
        path: 'remote://srv_1/id:10',
        remotePath: 'id:10',
        title: 'Remote Song',
        artist: 'Test Artist',
        album: 'Album A',
        durationMs: 180000,
        format: 'mp3',
        source: enums.TrackSource.remote,
        createdAt: DateTime.utc(2026, 1, 1),
      );
      final downloadedTrack = Track(
        id: 't_d',
        path: '/docs/library/t_d.flac',
        remotePath: 'id:11',
        title: 'Downloaded Song',
        artist: 'Test Artist',
        album: 'Album B',
        durationMs: 200000,
        format: 'flac',
        source: enums.TrackSource.local,
        createdAt: DateTime.utc(2026, 1, 1),
      );

      when(
        () => libraryRepository.getTracksForAlbum('Test Artist', 'alb_a'),
      ).thenAnswer((_) async => Success([remoteTrack]));
      when(
        () => libraryRepository.getTracksForAlbum('Test Artist', 'alb_b'),
      ).thenAnswer((_) async => Success([downloadedTrack]));

      await tester.pumpWidget(buildTestApp());
      albumsController.add(const [
        AlbumOverview(
          id: 'alb_a',
          title: 'Album A',
          artistName: 'Test Artist',
          trackCount: 1,
        ),
        AlbumOverview(
          id: 'alb_b',
          title: 'Album B',
          artistName: 'Test Artist',
          trackCount: 1,
        ),
      ]);
      tracksController.add([remoteTrack, downloadedTrack]);
      await tester.pumpAndSettle();

      // Long-press Album A, then tap Album B to select both.
      await tester.longPress(find.text('Album A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Album B'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('artist_albums_multi_select_menu')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Download'), findsOneWidget);
      expect(find.text('Offload'), findsOneWidget);
      expect(find.text('Queue'), findsOneWidget);
      expect(find.text('Add to playlist'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    },
  );

  testWidgets(
    'multi-select dropdown toggles album favorites for single, all-favorited, and mixed selections',
    (tester) async {
      when(
        () => libraryRepository.getTracksForAlbum(any(), any()),
      ).thenAnswer((_) async => const Success(<Track>[]));

      await tester.pumpWidget(buildTestApp());
      albumsController.add(const [
        AlbumOverview(
          id: 'alb_1',
          title: 'Album One',
          artistName: 'Test Artist',
          trackCount: 3,
          isFavorite: false,
        ),
        AlbumOverview(
          id: 'alb_2',
          title: 'Album Two',
          artistName: 'Test Artist',
          trackCount: 4,
          isFavorite: true,
        ),
      ]);
      tracksController.add(const []);
      await tester.pumpAndSettle();

      // 1. Select unfavorited Album One -> shows "Add to Favorites" and toggles alb_1
      await tester.longPress(find.text('Album One'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('artist_albums_multi_select_menu')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('artist_albums_menu_favorite')),
        findsOneWidget,
      );
      expect(find.text('Add to Favorites'), findsOneWidget);

      await tester.tap(find.byKey(const Key('artist_albums_menu_favorite')));
      await tester.pumpAndSettle();

      verify(
        () => libraryBloc.add(const LibraryAlbumFavoriteToggled('alb_1')),
      ).called(1);
      expect(find.byType(MultiSelectAppBar), findsNothing);

      // 2. Select favorited Album Two -> shows "Remove from Favorites" and toggles alb_2
      await tester.longPress(find.text('Album Two'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('artist_albums_multi_select_menu')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Remove from Favorites'), findsOneWidget);

      await tester.tap(find.byKey(const Key('artist_albums_menu_favorite')));
      await tester.pumpAndSettle();

      verify(
        () => libraryBloc.add(const LibraryAlbumFavoriteToggled('alb_2')),
      ).called(1);

      // 3. Mixed selection (Album One unfavorited + Album Two favorited) -> only toggles alb_1
      clearInteractions(libraryBloc);
      await tester.longPress(find.text('Album One'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Album Two'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('artist_albums_multi_select_menu')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Add to Favorites'), findsOneWidget);
      await tester.tap(find.byKey(const Key('artist_albums_menu_favorite')));
      await tester.pumpAndSettle();

      verify(
        () => libraryBloc.add(const LibraryAlbumFavoriteToggled('alb_1')),
      ).called(1);
      verifyNever(
        () => libraryBloc.add(const LibraryAlbumFavoriteToggled('alb_2')),
      );

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    },
  );

  testWidgets(
    'displays distinct years for same-title albums and selects/queues only the tapped edition by albumId',
    (tester) async {
      final track2005 = Track(
        id: 'wt_2005',
        path: '/docs/library/wt_2005.flac',
        title: 'All The Love In The World',
        artist: 'Test Artist',
        album: 'With Teeth',
        albumId: 'alb_wt_2005',
        year: 2005,
        durationMs: 315000,
        format: 'flac',
        source: enums.TrackSource.local,
        createdAt: DateTime.utc(2026, 1, 1),
      );
      final track2019 = Track(
        id: 'wt_2019',
        path: '/docs/library/wt_2019.flac',
        title: 'Home',
        artist: 'Test Artist',
        album: 'With Teeth',
        albumId: 'alb_wt_2019',
        year: 2019,
        durationMs: 194000,
        format: 'flac',
        source: enums.TrackSource.local,
        createdAt: DateTime.utc(2026, 1, 1),
      );

      when(
        () => libraryRepository.getTracksForAlbum('Test Artist', 'alb_wt_2005'),
      ).thenAnswer((_) async => Success([track2005]));
      when(
        () => libraryRepository.getTracksForAlbum('Test Artist', 'alb_wt_2019'),
      ).thenAnswer((_) async => Success([track2019]));

      await tester.pumpWidget(buildTestApp());
      albumsController.add(const [
        AlbumOverview(
          id: 'alb_wt_2019',
          title: 'With Teeth',
          artistName: 'Test Artist',
          year: 2019,
          trackCount: 14,
        ),
        AlbumOverview(
          id: 'alb_wt_2005',
          title: 'With Teeth',
          artistName: 'Test Artist',
          year: 2005,
          trackCount: 13,
        ),
      ]);
      tracksController.add([track2005, track2019]);
      await tester.pumpAndSettle();

      // Both editions render with their release years in subtitles.
      expect(find.text('With Teeth'), findsNWidgets(2));
      expect(find.text('2005 • 13 songs'), findsOneWidget);
      expect(find.text('2019 • 14 songs'), findsOneWidget);

      // Long-press the 2005 edition -> only 1 album selected, not both.
      await tester.longPress(find.text('2005 • 13 songs'));
      await tester.pumpAndSettle();

      final checkboxes = tester
          .widgetList<Checkbox>(find.byType(Checkbox))
          .toList();
      expect(checkboxes.length, equals(2));
      expect(checkboxes.where((cb) => cb.value == true).length, equals(1));

      await tester.tap(
        find.byKey(const Key('artist_albums_multi_select_menu')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Queue'));
      await tester.pumpAndSettle();

      verify(() => playerBloc.add(PlayerPlayNext([track2005]))).called(1);
      verifyNever(
        () => libraryRepository.getTracksForAlbum('Test Artist', 'alb_wt_2019'),
      );

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    },
  );
}
