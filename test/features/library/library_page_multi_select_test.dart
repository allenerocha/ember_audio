// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart' hide Track;
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/enums.dart' as enums;
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/pages/library_page.dart';
import 'package:ember_audio/features/library/presentation/widgets/multi_select_app_bar.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_bloc.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_event.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_state.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLibraryBloc extends MockBloc<LibraryEvent, LibraryState>
    implements LibraryBloc {}

class MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

class MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

class MockPlaylistBloc extends MockBloc<PlaylistEvent, PlaylistState>
    implements PlaylistBloc {}

class MockRssFeedBloc extends MockBloc<RssFeedEvent, RssFeedState>
    implements RssFeedBloc {}

class MockMixtapeBloc extends MockBloc<MixtapeEvent, MixtapeState>
    implements MixtapeBloc {}

class MockRemoteBloc extends MockBloc<RemoteEvent, RemoteState>
    implements RemoteBloc {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
  late MockRssFeedBloc rssFeedBloc;
  late MockMixtapeBloc mixtapeBloc;
  late MockRemoteBloc remoteBloc;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    libraryRepository = MockLibraryRepository();
    libraryBloc = MockLibraryBloc();
    playerBloc = MockPlayerBloc();
    settingsBloc = MockSettingsBloc();
    playlistBloc = MockPlaylistBloc();
    rssFeedBloc = MockRssFeedBloc();
    mixtapeBloc = MockMixtapeBloc();
    remoteBloc = MockRemoteBloc();

    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    getIt.registerSingleton<AppDatabase>(db);
    getIt.registerSingleton<LibraryRepository>(libraryRepository);

    whenListen(
      playerBloc,
      const Stream<PlayerViewState>.empty(),
      initialState: const PlayerViewState(),
    );
    whenListen(
      playlistBloc,
      const Stream<PlaylistState>.empty(),
      initialState: const PlaylistState(),
    );
    whenListen(
      rssFeedBloc,
      const Stream<RssFeedState>.empty(),
      initialState: const RssFeedState(),
    );
    whenListen(
      mixtapeBloc,
      const Stream<MixtapeState>.empty(),
      initialState: const MixtapeState(),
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
          density: enums.AppDensity.compact,
        ),
      ),
    );
  });

  tearDown(() async {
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
          BlocProvider<RssFeedBloc>.value(value: rssFeedBloc),
          BlocProvider<MixtapeBloc>.value(value: mixtapeBloc),
          BlocProvider<RemoteBloc>.value(value: remoteBloc),
        ],
        child: const LibraryPage(),
      ),
    );
  }

  testWidgets(
    'uses more_vert menu in MultiSelectAppBar instead of inline action buttons and supports Offload for downloaded remote tracks',
    (tester) async {
      final downloadedRemoteTrack = Track(
        id: 't_dl',
        path: '/docs/library/t_dl.flac',
        remotePath: 'id:100',
        title: 'Downloaded Remote',
        artist: 'Remote Artist',
        album: 'Album',
        durationMs: 200000,
        format: 'flac',
        source: enums.TrackSource.local,
        createdAt: DateTime.utc(2026, 1, 1),
      );
      final revertedTrack = downloadedRemoteTrack.copyWith(
        path: 'remote://srv_1/id:100',
        source: enums.TrackSource.remote,
      );

      whenListen(
        libraryBloc,
        const Stream<LibraryState>.empty(),
        initialState: LibraryState(
          artistOverviews: const [
            ArtistOverview(
              id: 'a_1',
              name: 'Remote Artist',
              albumCount: 1,
              trackCount: 1,
            ),
          ],
          isLoading: false,
        ),
      );
      when(
        () => libraryRepository.getTracksForArtists(['Remote Artist']),
      ).thenAnswer((_) async => Success([downloadedRemoteTrack]));
      when(
        () => libraryRepository.offloadTracks(['t_dl']),
      ).thenAnswer((_) async => Success([revertedTrack]));

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Long-press artist and tap Select to enter selection mode.
      await tester.longPress(find.text('Remote Artist'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Select'));
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();

      final multiSelectAppBar = find.byType(MultiSelectAppBar);
      expect(multiSelectAppBar, findsOneWidget);
      expect(
        find.byKey(const Key('library_multi_select_menu')),
        findsOneWidget,
      );

      // Should not clutter the app bar with inline action IconButtons.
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
          matching: find.byIcon(Icons.delete_forever),
        ),
        findsNothing,
      );

      // Open more_vert menu and verify options including Offload (not Download).
      await tester.tap(find.byKey(const Key('library_multi_select_menu')));
      await tester.pumpAndSettle();

      expect(find.text('Offload'), findsOneWidget);
      expect(find.text('Download'), findsNothing);
      expect(find.text('Queue'), findsOneWidget);
      expect(find.text('Add to playlist'), findsOneWidget);
      expect(find.text('Trash'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);

      await tester.tap(find.text('Offload'));
      await tester.pumpAndSettle();

      verify(() => libraryRepository.offloadTracks(['t_dl'])).called(1);
      verify(
        () => playerBloc.add(PlayerTracksUpdated([revertedTrack])),
      ).called(1);

      await tester.pump(const Duration(seconds: 4));
    },
  );

  testWidgets(
    'more_vert menu hides Download and Offload when selected artist only has pure local tracks',
    (tester) async {
      final localTrack = Track(
        id: 't_local',
        path: '/docs/library/t_local.mp3',
        title: 'Local Song',
        artist: 'Local Artist',
        album: 'Album',
        durationMs: 200000,
        format: 'mp3',
        source: enums.TrackSource.local,
        createdAt: DateTime.utc(2026, 1, 1),
      );

      whenListen(
        libraryBloc,
        const Stream<LibraryState>.empty(),
        initialState: LibraryState(
          artistOverviews: const [
            ArtistOverview(
              id: 'a_2',
              name: 'Local Artist',
              albumCount: 1,
              trackCount: 1,
            ),
          ],
          isLoading: false,
        ),
      );
      when(
        () => libraryRepository.getTracksForArtists(['Local Artist']),
      ).thenAnswer((_) async => Success([localTrack]));

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.longPress(find.text('Local Artist'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Select'));
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('library_multi_select_menu')));
      await tester.pumpAndSettle();

      expect(find.text('Offload'), findsNothing);
      expect(find.text('Download'), findsNothing);
      expect(find.text('Queue'), findsOneWidget);
      expect(find.text('Add to playlist'), findsOneWidget);
      expect(find.text('Trash'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
    },
  );

  testWidgets(
    'shows immediate progress snackbar when offloading more than 10 tracks and replaces it on completion',
    (tester) async {
      final tracks = List.generate(
        11,
        (i) => Track(
          id: 't_$i',
          path: '/docs/library/t_$i.flac',
          remotePath: 'id:$i',
          title: 'Track $i',
          artist: 'Large Artist',
          album: 'Album',
          durationMs: 200000,
          format: 'flac',
          source: enums.TrackSource.local,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );
      final reverted = tracks
          .map(
            (t) => t.copyWith(
              path: 'remote://srv_1/${t.remotePath}',
              source: enums.TrackSource.remote,
            ),
          )
          .toList();

      final completer = Completer<Result<List<Track>>>();

      whenListen(
        libraryBloc,
        const Stream<LibraryState>.empty(),
        initialState: LibraryState(
          artistOverviews: const [
            ArtistOverview(
              id: 'a_large',
              name: 'Large Artist',
              albumCount: 1,
              trackCount: 11,
            ),
          ],
          isLoading: false,
        ),
      );
      when(
        () => libraryRepository.getTracksForArtists(['Large Artist']),
      ).thenAnswer((_) async => Success(tracks));
      when(
        () => libraryRepository.offloadTracks(any()),
      ).thenAnswer((_) => completer.future);

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.longPress(find.text('Large Artist'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Select'));
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('library_multi_select_menu')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Offload'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Offloading 11 tracks...'), findsOneWidget);
      expect(find.text('Offloaded 11 tracks'), findsNothing);

      completer.complete(Success(reverted));
      await tester.pumpAndSettle();

      expect(find.text('Offloading 11 tracks...'), findsNothing);
      expect(find.text('Offloaded 11 tracks'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
    },
  );

  testWidgets(
    'does not show progress snackbar when offloading 10 or fewer tracks',
    (tester) async {
      final tracks = List.generate(
        10,
        (i) => Track(
          id: 't10_$i',
          path: '/docs/library/t10_$i.flac',
          remotePath: 'id:$i',
          title: 'Track $i',
          artist: 'Ten Track Artist',
          album: 'Album',
          durationMs: 200000,
          format: 'flac',
          source: enums.TrackSource.local,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );
      final reverted = tracks
          .map(
            (t) => t.copyWith(
              path: 'remote://srv_1/${t.remotePath}',
              source: enums.TrackSource.remote,
            ),
          )
          .toList();

      final completer = Completer<Result<List<Track>>>();

      whenListen(
        libraryBloc,
        const Stream<LibraryState>.empty(),
        initialState: LibraryState(
          artistOverviews: const [
            ArtistOverview(
              id: 'a_ten',
              name: 'Ten Track Artist',
              albumCount: 1,
              trackCount: 10,
            ),
          ],
          isLoading: false,
        ),
      );
      when(
        () => libraryRepository.getTracksForArtists(['Ten Track Artist']),
      ).thenAnswer((_) async => Success(tracks));
      when(
        () => libraryRepository.offloadTracks(any()),
      ).thenAnswer((_) => completer.future);

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.longPress(find.text('Ten Track Artist'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Select'));
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('library_multi_select_menu')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Offload'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Offloading 10 tracks...'), findsNothing);
      expect(find.text('Offloaded 10 tracks'), findsNothing);

      completer.complete(Success(reverted));
      await tester.pumpAndSettle();

      expect(find.text('Offloaded 10 tracks'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
    },
  );

  testWidgets(
    'unselected artist options sheet shows Offload, Trash Tracks, and Delete matching multi-select menu',
    (tester) async {
      final downloadedRemoteTrack = Track(
        id: 't_dl_sheet',
        path: '/docs/library/t_dl_sheet.flac',
        remotePath: 'id:200',
        title: 'Downloaded Remote',
        artist: 'Sheet Artist',
        album: 'Album',
        durationMs: 200000,
        format: 'flac',
        source: enums.TrackSource.local,
        createdAt: DateTime.utc(2026, 1, 1),
      );

      whenListen(
        libraryBloc,
        const Stream<LibraryState>.empty(),
        initialState: const LibraryState(
          artistOverviews: [
            ArtistOverview(
              id: 'a_sheet',
              name: 'Sheet Artist',
              albumCount: 1,
              trackCount: 1,
            ),
          ],
          isLoading: false,
        ),
      );
      when(
        () => libraryRepository.getTracksForArtists(['Sheet Artist']),
      ).thenAnswer((_) async => Success([downloadedRemoteTrack]));

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.longPress(find.text('Sheet Artist'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Offload'), findsOneWidget);
      expect(find.text('Download'), findsNothing);
      expect(find.text('Add to playlist'), findsOneWidget);
      expect(find.text('Trash Tracks'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('Remove from Playlist'), findsNothing);
      expect(find.text('Reorder'), findsNothing);
    },
  );

  testWidgets(
    'album-grouped multi-select menu toggles album favorites and dispatches LibraryAlbumFavoriteToggled',
    (tester) async {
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
            density: enums.AppDensity.compact,
            libraryGrouping: LibraryGroupingMode.album,
          ),
        ),
      );
      whenListen(
        libraryBloc,
        const Stream<LibraryState>.empty(),
        initialState: const LibraryState(
          albumOverviews: [
            AlbumOverview(
              id: 'lib_alb_1',
              title: 'Library Album One',
              artistName: 'Artist A',
              trackCount: 2,
              isFavorite: false,
            ),
          ],
          isLoading: false,
        ),
      );
      when(
        () => libraryRepository.getTracksForAlbum(any(), any()),
      ).thenAnswer((_) async => const Success(<Track>[]));

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.longPress(find.text('Library Album One'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('library_multi_select_menu')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('library_albums_menu_favorite')),
        findsOneWidget,
      );
      expect(find.text('Add to Favorites'), findsOneWidget);

      await tester.tap(find.byKey(const Key('library_albums_menu_favorite')));
      await tester.pumpAndSettle();

      verify(
        () => libraryBloc.add(const LibraryAlbumFavoriteToggled('lib_alb_1')),
      ).called(1);
    },
  );
}
