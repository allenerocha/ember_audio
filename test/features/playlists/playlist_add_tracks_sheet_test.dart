// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/enums.dart' as enums;
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/presentation/widgets/artwork_pie.dart';
import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/pages/playlist_detail_page.dart';
import 'package:ember_audio/features/playlists/presentation/widgets/playlist_add_tracks_sheet.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLibraryBloc extends MockBloc<LibraryEvent, LibraryState>
    implements LibraryBloc {}

class MockPlaylistBloc extends MockBloc<PlaylistEvent, PlaylistState>
    implements PlaylistBloc {}

class MockRemoteBloc extends MockBloc<RemoteEvent, RemoteState>
    implements RemoteBloc {}

class MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

class MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockPlaylistRepository extends Mock implements PlaylistRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.flutter.io/path_provider');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        return '.';
      });

  late MockLibraryBloc libraryBloc;
  late MockPlaylistBloc playlistBloc;
  late MockRemoteBloc remoteBloc;
  late MockPlayerBloc playerBloc;
  late MockSettingsBloc settingsBloc;
  late MockLibraryRepository libraryRepository;
  late MockPlaylistRepository playlistRepository;

  final playlist = Playlist(
    id: 'pl_1',
    name: 'Road Trip',
    trackCount: 1,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  final moodPlaylist = Playlist(
    id: 'pl_mood',
    name: 'Energetic Mix',
    mood: 'energetic',
    trackCount: 1,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  const artistMatch = ArtistOverview(
    id: 'art_1',
    name: 'Kavinsky',
    picturePath: '/tmp/artist_kavinsky.jpg',
    albumCount: 1,
    trackCount: 2,
  );

  const albumMatch = AlbumOverview(
    id: 'alb_1',
    title: 'OutRun',
    artistId: 'art_1',
    artistName: 'Kavinsky',
    artworkPath: '/tmp/album_outrun.jpg',
    trackCount: 2,
  );

  const trackExisting = TrackOverview(
    id: 't1',
    title: 'Nightcall',
    artist: 'Kavinsky',
    album: 'OutRun',
    artworkPath: '/tmp/track_nightcall.jpg',
    durationMs: 258000,
    format: 'mp3',
  );

  const trackNew = TrackOverview(
    id: 't2',
    title: 'Testarossa Autodrive',
    artist: 'Kavinsky',
    album: 'OutRun',
    artworkPath: '/tmp/track_testarossa.jpg',
    durationMs: 217000,
    format: 'mp3',
  );

  final artistTracks = [
    Track(
      id: 't1',
      title: 'Nightcall',
      artist: 'Kavinsky',
      album: 'OutRun',
      path: '/music/t1.mp3',
      durationMs: 258000,
      format: 'mp3',
      source: enums.TrackSource.local,
      createdAt: DateTime(2026),
    ),
    Track(
      id: 't2',
      title: 'Testarossa Autodrive',
      artist: 'Kavinsky',
      album: 'OutRun',
      path: '/music/t2.mp3',
      durationMs: 217000,
      format: 'mp3',
      source: enums.TrackSource.local,
      createdAt: DateTime(2026),
    ),
  ];

  setUpAll(() {
    registerFallbackValue(
      const PlaylistAddTracksRequested(playlistId: '', trackIds: []),
    );
  });

  setUp(() {
    libraryBloc = MockLibraryBloc();
    playlistBloc = MockPlaylistBloc();
    remoteBloc = MockRemoteBloc();
    playerBloc = MockPlayerBloc();
    settingsBloc = MockSettingsBloc();
    libraryRepository = MockLibraryRepository();
    playlistRepository = MockPlaylistRepository();

    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    if (getIt.isRegistered<PlaylistRepository>()) {
      getIt.unregister<PlaylistRepository>();
    }
    getIt.registerSingleton<LibraryRepository>(libraryRepository);
    getIt.registerSingleton<PlaylistRepository>(playlistRepository);

    whenListen(
      libraryBloc,
      const Stream<LibraryState>.empty(),
      initialState: const LibraryState(),
    );
    whenListen(
      remoteBloc,
      const Stream<RemoteState>.empty(),
      initialState: const RemoteState(),
    );
    whenListen(
      playerBloc,
      const Stream<PlayerViewState>.empty(),
      initialState: const PlayerViewState(),
    );
    whenListen(
      settingsBloc,
      const Stream<SettingsState>.empty(),
      initialState: const SettingsState(
        settings: PlayerSettingsEntity(
          visualizerStyle: enums.VisualizerStyle.bars,
          shuffleEnabled: false,
          repeatMode: enums.RepeatMode.off,
          themePreference: ThemePreference.system,
          themeScheme: enums.AppThemeScheme.ember,
          density: enums.AppDensity.normal,
          layoutMode: enums.LayoutMode.list,
        ),
      ),
    );
  });

  tearDown(() {
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    if (getIt.isRegistered<PlaylistRepository>()) {
      getIt.unregister<PlaylistRepository>();
    }
  });

  Widget buildDetailPage(
    Playlist targetPlaylist, {
    List<TrackOverview> initialTracks = const [trackExisting],
  }) {
    whenListen(
      playlistBloc,
      const Stream<PlaylistState>.empty(),
      initialState: PlaylistState(
        playlists: [targetPlaylist],
        selectedPlaylistId: targetPlaylist.id,
        selectedTrackOverviews: initialTracks,
      ),
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsBloc>.value(value: settingsBloc),
        BlocProvider<LibraryBloc>.value(value: libraryBloc),
        BlocProvider<PlaylistBloc>.value(value: playlistBloc),
        BlocProvider<RemoteBloc>.value(value: remoteBloc),
        BlocProvider<PlayerBloc>.value(value: playerBloc),
      ],
      child: MaterialApp(
        theme: AppTheme.light(
          enums.AppThemeScheme.ember,
          density: enums.AppDensity.normal,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PlaylistDetailPage(playlist: targetPlaylist),
      ),
    );
  }

  Widget buildSheetHost({Set<String> initialTrackIds = const {'t1'}}) {
    whenListen(
      playlistBloc,
      const Stream<PlaylistState>.empty(),
      initialState: PlaylistState(
        playlists: [playlist],
        selectedPlaylistId: playlist.id,
        selectedTrackOverviews: initialTrackIds.contains('t1')
            ? const [trackExisting]
            : const [],
      ),
    );

    return BlocProvider<PlaylistBloc>.value(
      value: playlistBloc,
      child: MaterialApp(
        theme: AppTheme.light(
          enums.AppThemeScheme.ember,
          density: enums.AppDensity.normal,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                PlaylistAddTracksSheet.show(
                  context,
                  playlist: playlist,
                  initialTrackIds: initialTrackIds,
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'AppBar shows playlist_add button and opens search sheet on tap',
    (tester) async {
      await tester.pumpWidget(buildDetailPage(playlist));
      await tester.pumpAndSettle();

      final addButton = find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.playlist_add),
      );
      expect(addButton, findsOneWidget);

      await tester.tap(addButton);
      await tester.pumpAndSettle();

      expect(find.byType(PlaylistAddTracksSheet), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    },
  );

  testWidgets('AppBar hides playlist_add button for mood-generated playlists', (
    tester,
  ) async {
    await tester.pumpWidget(buildDetailPage(moodPlaylist));
    await tester.pumpAndSettle();

    final addButton = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(Icons.playlist_add),
    );
    expect(addButton, findsNothing);
  });

  testWidgets(
    'Searches artists, albums, and tracks, displays artwork, and marks added items with check_circle',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      when(
        () => libraryRepository.searchLibrary('kavinsky', titleOnly: true),
      ).thenAnswer(
        (_) async => const LibrarySearchResults(
          artists: [artistMatch],
          albums: [albumMatch],
          tracks: [trackExisting, trackNew],
        ),
      );
      when(
        () => libraryRepository.getTracksForArtist('Kavinsky'),
      ).thenAnswer((_) async => Success(artistTracks));
      when(
        () => libraryRepository.getTrackOverviewsForAlbum('Kavinsky', 'OutRun'),
      ).thenAnswer((_) async => const Success([trackExisting, trackNew]));

      await tester.pumpWidget(buildSheetHost(initialTrackIds: const {'t1'}));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'kavinsky');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // Sections and items are displayed
      expect(find.text('Artists'), findsOneWidget);
      expect(find.text('Albums'), findsOneWidget);
      expect(find.text('Tracks'), findsOneWidget);
      expect(find.text('Kavinsky'), findsOneWidget);
      expect(find.text('OutRun'), findsOneWidget);
      expect(find.text('Nightcall'), findsOneWidget);
      expect(find.text('Testarossa Autodrive'), findsOneWidget);

      // Artist picture (ClipOval), Album picture (ArtworkPie), Track picture (TrackCoverArt)
      final artistTile = find.ancestor(
        of: find.text('Kavinsky'),
        matching: find.byType(ListTile),
      );
      expect(
        find.descendant(of: artistTile, matching: find.byType(ClipOval)),
        findsOneWidget,
      );

      final albumTile = find.ancestor(
        of: find.text('OutRun'),
        matching: find.byType(ListTile),
      );
      expect(
        find.descendant(of: albumTile, matching: find.byType(ArtworkPie)),
        findsOneWidget,
      );

      final newTrackTile = find.ancestor(
        of: find.text('Testarossa Autodrive'),
        matching: find.byType(ListTile),
      );
      expect(
        find.descendant(of: newTrackTile, matching: find.byType(TrackCoverArt)),
        findsOneWidget,
      );

      // Existing track already shows check_circle; new track shows add
      final existingTrackTile = find.ancestor(
        of: find.text('Nightcall'),
        matching: find.byType(ListTile),
      );
      expect(
        find.descendant(
          of: existingTrackTile,
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: newTrackTile, matching: find.byIcon(Icons.add)),
        findsOneWidget,
      );

      // Tap add icon on the new track
      await tester.tap(
        find.descendant(of: newTrackTile, matching: find.byIcon(Icons.add)),
      );
      await tester.pumpAndSettle();

      verify(
        () => playlistBloc.add(
          const PlaylistAddTracksRequested(
            playlistId: 'pl_1',
            trackIds: ['t2'],
          ),
        ),
      ).called(1);

      // All items (track, album, artist) now have all tracks in playlist -> check_circle
      expect(
        find.descendant(
          of: newTrackTile,
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: albumTile,
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: artistTile,
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('Tapping add icon on an album adds all missing album tracks', (
    tester,
  ) async {
    when(
      () => libraryRepository.searchLibrary('outrun', titleOnly: true),
    ).thenAnswer((_) async => const LibrarySearchResults(albums: [albumMatch]));
    when(
      () => libraryRepository.getTrackOverviewsForAlbum('Kavinsky', 'OutRun'),
    ).thenAnswer((_) async => const Success([trackExisting, trackNew]));

    await tester.pumpWidget(buildSheetHost(initialTrackIds: const {'t1'}));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'outrun');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    final albumTile = find.ancestor(
      of: find.text('OutRun'),
      matching: find.byType(ListTile),
    );
    await tester.tap(
      find.descendant(of: albumTile, matching: find.byIcon(Icons.add)),
    );
    await tester.pumpAndSettle();

    verify(
      () => playlistBloc.add(
        const PlaylistAddTracksRequested(playlistId: 'pl_1', trackIds: ['t2']),
      ),
    ).called(1);
    expect(
      find.descendant(of: albumTile, matching: find.byIcon(Icons.check_circle)),
      findsOneWidget,
    );
  });

  testWidgets('Tapping add icon on an artist adds all missing artist tracks', (
    tester,
  ) async {
    when(
      () => libraryRepository.searchLibrary('kavinsky', titleOnly: true),
    ).thenAnswer(
      (_) async => const LibrarySearchResults(artists: [artistMatch]),
    );
    when(
      () => libraryRepository.getTracksForArtist('Kavinsky'),
    ).thenAnswer((_) async => Success(artistTracks));

    await tester.pumpWidget(buildSheetHost(initialTrackIds: const {}));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'kavinsky');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    final artistTile = find.ancestor(
      of: find.text('Kavinsky'),
      matching: find.byType(ListTile),
    );
    await tester.tap(
      find.descendant(of: artistTile, matching: find.byIcon(Icons.add)),
    );
    await tester.pumpAndSettle();

    verify(
      () => playlistBloc.add(
        const PlaylistAddTracksRequested(
          playlistId: 'pl_1',
          trackIds: ['t1', 't2'],
        ),
      ),
    ).called(1);
    expect(
      find.descendant(
        of: artistTile,
        matching: find.byIcon(Icons.check_circle),
      ),
      findsOneWidget,
    );
  });
}
