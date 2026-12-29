// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart' hide Track;
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/enums.dart' as enums;
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/widgets/artwork_pie.dart';
import 'package:ember_audio/core/presentation/widgets/favorite_button.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/pages/album_tracks_page.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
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

class MockRemoteBloc extends MockBloc<RemoteEvent, RemoteState>
    implements RemoteBloc {}

TrackOverview _createTrackOverview({
  required String id,
  required String title,
  String? artworkPath,
}) {
  return TrackOverview(
    id: id,
    title: title,
    artist: 'Test Artist',
    album: 'Test Album',
    durationMs: 180000,
    format: 'mp3',
    source: TrackSource.local,
    artworkPath: artworkPath,
  );
}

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
  late MockRemoteBloc remoteBloc;
  late StreamController<List<TrackOverview>> tracksController;
  late Directory tempDir;
  late File artFile1;
  late File artFile2;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('album_header_test');
    artFile1 = File('${tempDir.path}/art1.jpg')..writeAsBytesSync([1, 2, 3]);
    artFile2 = File('${tempDir.path}/art2.jpg')..writeAsBytesSync([4, 5, 6]);

    db = AppDatabase(NativeDatabase.memory());
    libraryRepository = MockLibraryRepository();
    libraryBloc = MockLibraryBloc();
    playerBloc = MockPlayerBloc();
    settingsBloc = MockSettingsBloc();
    remoteBloc = MockRemoteBloc();
    tracksController = StreamController<List<TrackOverview>>.broadcast();

    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    getIt.registerSingleton<AppDatabase>(db);
    getIt.registerSingleton<LibraryRepository>(libraryRepository);

    when(
      () => libraryRepository.watchTrackOverviewsForAlbum(any(), any()),
    ).thenAnswer((_) => tracksController.stream);
    when(
      () => libraryRepository.watchAlbumFavorite(any()),
    ).thenAnswer((_) => Stream.value(false));

    whenListen(
      playerBloc,
      const Stream<PlayerViewState>.empty(),
      initialState: const PlayerViewState(),
    );
    whenListen(
      remoteBloc,
      const Stream<RemoteState>.empty(),
      initialState: const RemoteState(),
    );
  });

  tearDown(() async {
    await tracksController.close();
    await db.close();
    try {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    } catch (_) {}
    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
  });

  Widget buildTestApp({
    enums.LayoutMode layoutMode = enums.LayoutMode.list,
    String? year,
    String? albumId,
  }) {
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
          density: enums.AppDensity.normal,
          layoutMode: layoutMode,
        ),
      ),
    );

    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(
        enums.AppThemeScheme.ember,
        density: enums.AppDensity.normal,
      ),
      home: MultiBlocProvider(
        providers: [
          BlocProvider<SettingsBloc>.value(value: settingsBloc),
          BlocProvider<PlayerBloc>.value(value: playerBloc),
          BlocProvider<LibraryBloc>.value(value: libraryBloc),
          BlocProvider<RemoteBloc>.value(value: remoteBloc),
        ],
        child: Scaffold(
          body: AlbumTracksPage(
            artistLabel: 'Test Artist',
            albumLabel: 'Test Album',
            albumId: albumId,
            year: year,
          ),
        ),
      ),
    );
  }

  testWidgets(
    'Album header has background when all tracks share the same artwork',
    (tester) async {
      final tracks = [
        _createTrackOverview(
          id: '1',
          title: 'Track 1',
          artworkPath: artFile1.path,
        ),
        _createTrackOverview(
          id: '2',
          title: 'Track 2',
          artworkPath: artFile1.path,
        ),
      ];

      await tester.pumpWidget(buildTestApp());
      tracksController.add(tracks);
      await tester.pumpAndSettle();

      // Find the header container
      final headerContainers = tester
          .widgetList<Container>(find.byType(Container))
          .where((c) {
            final dec = c.decoration;
            return dec is BoxDecoration &&
                dec.borderRadius == BorderRadius.circular(16);
          })
          .toList();

      expect(headerContainers.isNotEmpty, isTrue);
      final headerBox = headerContainers.first.decoration as BoxDecoration;
      expect(headerBox.image, isNotNull);
      expect((headerBox.image!.image as FileImage).file.path, artFile1.path);
    },
  );

  testWidgets(
    'Album header does not have background when tracks have different artworks',
    (tester) async {
      final tracks = [
        _createTrackOverview(
          id: '1',
          title: 'Track 1',
          artworkPath: artFile1.path,
        ),
        _createTrackOverview(
          id: '2',
          title: 'Track 2',
          artworkPath: artFile2.path,
        ),
      ];

      await tester.pumpWidget(buildTestApp());
      tracksController.add(tracks);
      await tester.pumpAndSettle();

      final headerContainers = tester
          .widgetList<Container>(find.byType(Container))
          .where((c) {
            final dec = c.decoration;
            return dec is BoxDecoration &&
                dec.borderRadius == BorderRadius.circular(16);
          })
          .toList();

      expect(headerContainers.isNotEmpty, isTrue);
      final headerBox = headerContainers.first.decoration as BoxDecoration;
      expect(headerBox.image, isNull);
    },
  );

  testWidgets(
    'Album header does not have background when tracks have no artwork',
    (tester) async {
      final tracks = [
        _createTrackOverview(id: '1', title: 'Track 1', artworkPath: null),
        _createTrackOverview(id: '2', title: 'Track 2', artworkPath: null),
      ];

      await tester.pumpWidget(buildTestApp());
      tracksController.add(tracks);
      await tester.pumpAndSettle();

      final headerContainers = tester
          .widgetList<Container>(find.byType(Container))
          .where((c) {
            final dec = c.decoration;
            return dec is BoxDecoration &&
                dec.borderRadius == BorderRadius.circular(16);
          })
          .toList();

      expect(headerContainers.isNotEmpty, isTrue);
      final headerBox = headerContainers.first.decoration as BoxDecoration;
      expect(headerBox.image, isNull);
    },
  );

  testWidgets(
    'Album header populates network background and single ArtworkPie cover for remote Subsonic URLs with different salts',
    (tester) async {
      const url1 =
          'https://nav.example.com/rest/getCoverArt.view?u=username&t=aaa&s=1001&id=al-42&size=512';
      const url2 =
          'https://nav.example.com/rest/getCoverArt.view?u=username&t=bbb&s=1002&id=al-42&size=512';

      final tracks = [
        _createTrackOverview(id: '1', title: 'Track 1', artworkPath: url1),
        _createTrackOverview(id: '2', title: 'Track 2', artworkPath: url2),
      ];

      await tester.pumpWidget(buildTestApp());
      tracksController.add(tracks);
      await tester.pump();

      final headerContainers = tester
          .widgetList<Container>(find.byType(Container))
          .where((c) {
            final dec = c.decoration;
            return dec is BoxDecoration &&
                dec.borderRadius == BorderRadius.circular(16);
          })
          .toList();

      expect(headerContainers.isNotEmpty, isTrue);
      final headerBox = headerContainers.first.decoration as BoxDecoration;
      expect(headerBox.image, isNotNull);
      expect(headerBox.image!.image, isA<NetworkImage>());
      expect((headerBox.image!.image as NetworkImage).url, url1);

      final pie = tester.widget<ArtworkPie>(find.byType(ArtworkPie).first);
      expect(pie.artworkPaths, equals([url1]));
    },
  );

  testWidgets(
    'Album header does not have background when tracks have different remote cover IDs',
    (tester) async {
      final tracks = [
        _createTrackOverview(
          id: '1',
          title: 'Track 1',
          artworkPath:
              'https://nav.example.com/rest/getCoverArt.view?u=username&t=aaa&s=1001&id=al-1&size=512',
        ),
        _createTrackOverview(
          id: '2',
          title: 'Track 2',
          artworkPath:
              'https://nav.example.com/rest/getCoverArt.view?u=username&t=bbb&s=1002&id=al-2&size=512',
        ),
      ];

      await tester.pumpWidget(buildTestApp());
      tracksController.add(tracks);
      await tester.pump();

      final headerContainers = tester
          .widgetList<Container>(find.byType(Container))
          .where((c) {
            final dec = c.decoration;
            return dec is BoxDecoration &&
                dec.borderRadius == BorderRadius.circular(16);
          })
          .toList();

      expect(headerContainers.isNotEmpty, isTrue);
      final headerBox = headerContainers.first.decoration as BoxDecoration;
      expect(headerBox.image, isNull);
    },
  );

  testWidgets('Appbar thumbnail smoothly transitions in when scrolling past header', (
    tester,
  ) async {
    final tracks = List.generate(
      30,
      (i) => _createTrackOverview(
        id: '$i',
        title: 'Long Album Track $i',
        artworkPath: artFile1.path,
      ),
    );

    await tester.pumpWidget(buildTestApp());
    tracksController.add(tracks);
    await tester.pumpAndSettle();

    // At top of scroll, thumbnail should not be visible in appbar
    final appbarFinder = find.byType(AppBar);
    expect(appbarFinder, findsOneWidget);

    // Initial state: ArtworkPie thumbnail in AppBar should either be nonexistent or 0 opacity
    final initialThumbnails = find.descendant(
      of: appbarFinder,
      matching: find.byType(ArtworkPie),
    );
    expect(initialThumbnails, findsNothing);

    // Initial state: shuffle and play icons in AppBar should not be visible
    expect(
      find.descendant(of: appbarFinder, matching: find.byIcon(Icons.shuffle)),
      findsNothing,
    );
    expect(
      find.descendant(
        of: appbarFinder,
        matching: find.byIcon(Icons.play_circle_filled),
      ),
      findsNothing,
    );

    // Scroll down 300px past the header
    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();

    // After scrolling past header, thumbnail and album title in AppBar center are visible
    final scrolledThumbnails = find.descendant(
      of: appbarFinder,
      matching: find.byType(ArtworkPie),
    );
    expect(scrolledThumbnails, findsOneWidget);

    final scrolledTitleFinder = find.descendant(
      of: appbarFinder,
      matching: find.text('Test Album'),
    );
    expect(scrolledTitleFinder, findsOneWidget);

    final titleTextWidget = tester.widget<Text>(scrolledTitleFinder);
    expect(titleTextWidget.maxLines, 1);
    expect(titleTextWidget.overflow, TextOverflow.ellipsis);

    final opacityWidget = tester.widget<Opacity>(
      find
          .ancestor(of: scrolledThumbnails, matching: find.byType(Opacity))
          .first,
    );
    expect(opacityWidget.opacity, greaterThan(0.9));

    // After scrolling past header, shuffle and play buttons in AppBar are visible
    final scrolledShuffleFinder = find.descendant(
      of: appbarFinder,
      matching: find.byIcon(Icons.shuffle),
    );
    expect(scrolledShuffleFinder, findsOneWidget);

    final scrolledPlayFinder = find.descendant(
      of: appbarFinder,
      matching: find.byIcon(Icons.play_circle_filled),
    );
    expect(scrolledPlayFinder, findsOneWidget);
  });

  testWidgets(
    'Album header displays album name appended with year separated by bullet when year is provided',
    (tester) async {
      final tracks = [_createTrackOverview(id: '1', title: 'Track 1')];

      await tester.pumpWidget(buildTestApp(year: '2023'));
      tracksController.add(tracks);
      await tester.pumpAndSettle();

      expect(find.text('Test Album'), findsWidgets);
      expect(find.text('•'), findsOneWidget);
      expect(find.text('2023'), findsOneWidget);
    },
  );

  testWidgets(
    'Album header renders year synchronously on first build frame when tracks arrive',
    (tester) async {
      final tracks = [_createTrackOverview(id: '1', title: 'Track 1')];

      await tester.pumpWidget(buildTestApp(year: '2023'));
      tracksController.add(tracks);
      // Single pump: verify year renders on frame 0 synchronously without waiting for async DB tasks
      await tester.pump();

      expect(find.text('•'), findsOneWidget);
      expect(find.text('2023'), findsOneWidget);
    },
  );

  testWidgets(
    'Album header resolves year from track_tags database when year is not directly provided',
    (tester) async {
      final tracks = [_createTrackOverview(id: 'track-123', title: 'Track 1')];

      await db.customInsert(
        "INSERT INTO track_tags (track_id, tag_type_id, value) VALUES ('track-123', 'YEAR', '2019-04-12')",
      );

      await tester.pumpWidget(buildTestApp());
      tracksController.add(tracks);
      await tester.pumpAndSettle();

      expect(find.text('Test Album'), findsWidgets);
      expect(find.text('•'), findsOneWidget);
      expect(find.text('2019'), findsOneWidget);
    },
  );

  testWidgets(
    'Album header displays only album name when year is not available',
    (tester) async {
      final tracks = [_createTrackOverview(id: '1', title: 'Track 1')];

      await tester.pumpWidget(buildTestApp());
      tracksController.add(tracks);
      await tester.pumpAndSettle();

      expect(find.text('Test Album'), findsWidgets);
      expect(find.textContaining('Test Album •'), findsNothing);
    },
  );

  testWidgets(
    'Album header does NOT display remaining tracks or countdown when track is playing from another source like playlist',
    (tester) async {
      final tracks = [
        _createTrackOverview(id: 't1', title: 'Track 1'),
        _createTrackOverview(id: 't2', title: 'Track 2'),
      ];

      final playingTrack = Track(
        id: 't1',
        title: 'Track 1',
        artist: 'Test Artist',
        album: 'Test Album',
        path: '/path/to/t1.mp3',
        durationMs: 180000,
        format: 'mp3',
        source: enums.TrackSource.local,
        createdAt: DateTime.now(),
      );

      whenListen(
        playerBloc,
        const Stream<PlayerViewState>.empty(),
        initialState: PlayerViewState(
          currentTrack: playingTrack,
          isPlaying: true,
          activePlaylistName: 'My Playlist',
          activeAlbumKey: null,
          position: const Duration(seconds: 30),
          duration: const Duration(seconds: 180),
        ),
      );

      await tester.pumpWidget(buildTestApp());
      tracksController.add(tracks);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.textContaining('left'), findsNothing);
    },
  );

  testWidgets(
    'Album header displays remaining tracks and countdown when album is playing',
    (tester) async {
      final tracks = [
        _createTrackOverview(id: 't1', title: 'Track 1'),
        _createTrackOverview(id: 't2', title: 'Track 2'),
      ];

      final playingTrack = Track(
        id: 't1',
        title: 'Track 1',
        artist: 'Test Artist',
        album: 'Test Album',
        path: '/path/to/t1.mp3',
        durationMs: 180000,
        format: 'mp3',
        source: enums.TrackSource.local,
        createdAt: DateTime.now(),
      );

      whenListen(
        playerBloc,
        const Stream<PlayerViewState>.empty(),
        initialState: PlayerViewState(
          currentTrack: playingTrack,
          isPlaying: true,
          activeAlbumArtistKey: 'Test Artist',
          activeAlbumKey: 'Test Album',
          position: const Duration(seconds: 30),
          duration: const Duration(seconds: 180),
        ),
      );

      await tester.pumpWidget(buildTestApp());
      tracksController.add(tracks);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.textContaining('1 left'), findsOneWidget);
    },
  );

  testWidgets(
    'Album header displays remaining tracks according to queue order rather than track number',
    (tester) async {
      // Album track order: t1 (Track 1), t2 (Track 2)
      final tracks = [
        _createTrackOverview(id: 't1', title: 'Track 1'),
        _createTrackOverview(id: 't2', title: 'Track 2'),
      ];

      final track1 = Track(
        id: 't1',
        title: 'Track 1',
        artist: 'Test Artist',
        album: 'Test Album',
        path: '/path/to/t1.mp3',
        durationMs: 180000,
        format: 'mp3',
        source: enums.TrackSource.local,
        createdAt: DateTime.now(),
      );

      final track2 = Track(
        id: 't2',
        title: 'Track 2',
        artist: 'Test Artist',
        album: 'Test Album',
        path: '/path/to/t2.mp3',
        durationMs: 180000,
        format: 'mp3',
        source: enums.TrackSource.local,
        createdAt: DateTime.now(),
      );

      // Shuffled queue order: t2 plays first, then t1
      whenListen(
        playerBloc,
        const Stream<PlayerViewState>.empty(),
        initialState: PlayerViewState(
          currentTrack: track2,
          queue: [track2, track1],
          isPlaying: true,
          activeAlbumArtistKey: 'Test Artist',
          activeAlbumKey: 'Test Album',
          position: const Duration(seconds: 30),
          duration: const Duration(seconds: 180),
        ),
      );

      await tester.pumpWidget(buildTestApp());
      tracksController.add(tracks);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // In track order, t2 was the last track (index 1 of 2 -> 0 left previously).
      // But in queue order, t2 is index 0 of 2, so 1 track remains!
      expect(find.textContaining('1 left'), findsOneWidget);
      expect(find.textContaining('0 left'), findsNothing);
    },
  );

  testWidgets(
    'Album header FavoriteButton and overflow menu reflect favorite stream and dispatch LibraryAlbumFavoriteToggled',
    (tester) async {
      final favController = StreamController<bool>.broadcast();
      addTearDown(favController.close);
      when(
        () => libraryRepository.watchAlbumFavorite('alb-42'),
      ).thenAnswer((_) => favController.stream);

      final tracks = [_createTrackOverview(id: 't1', title: 'Track 1')];

      await tester.pumpWidget(buildTestApp(albumId: 'alb-42'));
      tracksController.add(tracks);
      favController.add(false);
      await tester.pumpAndSettle();

      final favButtonFinder = find.byKey(
        const Key('album_header_favorite_button'),
      );
      expect(favButtonFinder, findsOneWidget);
      expect(
        tester.widget<FavoriteButton>(favButtonFinder).isFavorite,
        isFalse,
      );

      // Tap header FavoriteButton -> dispatches LibraryAlbumFavoriteToggled
      await tester.tap(favButtonFinder);
      await tester.pump();
      verify(
        () => libraryBloc.add(const LibraryAlbumFavoriteToggled('alb-42')),
      ).called(1);

      // Emit favorited state from repository stream -> header & overflow menu update
      favController.add(true);
      await tester.pumpAndSettle();
      expect(tester.widget<FavoriteButton>(favButtonFinder).isFavorite, isTrue);

      await tester.tap(find.byKey(const Key('album_page_overflow_menu')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('album_page_menu_favorite')), findsOneWidget);
      expect(find.text('Remove from Favorites'), findsOneWidget);

      await tester.tap(find.byKey(const Key('album_page_menu_favorite')));
      await tester.pumpAndSettle();
      verify(
        () => libraryBloc.add(const LibraryAlbumFavoriteToggled('alb-42')),
      ).called(1);
    },
  );

  testWidgets(
    'Album header wraps FavoriteButton in an AppShowcase with localized title and description',
    (tester) async {
      final tracks = [_createTrackOverview(id: 't1', title: 'Track 1')];

      await tester.pumpWidget(buildTestApp(albumId: 'alb-showcase'));
      tracksController.add(tracks);
      await tester.pumpAndSettle();

      final favButtonFinder = find.byKey(
        const Key('album_header_favorite_button'),
      );
      expect(favButtonFinder, findsOneWidget);

      final showcaseFinder = find.ancestor(
        of: favButtonFinder,
        matching: find.byType(AppShowcase),
      );
      expect(showcaseFinder, findsWidgets);

      final favoriteShowcase = tester.widget<AppShowcase>(showcaseFinder.first);
      expect(favoriteShowcase.title, 'Favorite');
      expect(
        favoriteShowcase.description,
        'Tap the heart icon to quickly add or remove this album from your favorites.',
      );
    },
  );
}
