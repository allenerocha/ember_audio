// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart' hide Track;
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/enums.dart' as enums;
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/pages/artist_albums_page.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockLibraryBloc extends MockBloc<LibraryEvent, LibraryState>
    implements LibraryBloc {}

class MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

class MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

class MockPlaylistBloc extends MockBloc<PlaylistEvent, PlaylistState>
    implements PlaylistBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late AppDatabase db;
  late MockLibraryRepository libraryRepository;
  late MockLibraryBloc libraryBloc;
  late MockPlayerBloc playerBloc;
  late MockSettingsBloc settingsBloc;
  late MockPlaylistBloc playlistBloc;

  late StreamController<List<Track>> tracksController;
  late StreamController<List<AlbumOverview>> albumsController;
  late StreamController<List<AlbumOverview>> appearsOnController;

  late File artistPictureFile;
  late File artistBgFile;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('artist_header_test');

    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          return tempDir.path;
        });

    final artistsDir = Directory(p.join(tempDir.path, 'artists'));
    if (!artistsDir.existsSync()) {
      artistsDir.createSync(recursive: true);
    }
    artistPictureFile = File(p.join(artistsDir.path, 'Test Artist.jpg'))
      ..writeAsBytesSync([1, 2, 3]);
    artistBgFile = File(p.join(artistsDir.path, 'Test Artist_bg.jpg'))
      ..writeAsBytesSync([4, 5, 6]);

    db = AppDatabase(NativeDatabase.memory());
    libraryRepository = MockLibraryRepository();
    libraryBloc = MockLibraryBloc();
    playerBloc = MockPlayerBloc();
    settingsBloc = MockSettingsBloc();
    playlistBloc = MockPlaylistBloc();

    tracksController = StreamController<List<Track>>.broadcast();
    albumsController = StreamController<List<AlbumOverview>>.broadcast();
    appearsOnController = StreamController<List<AlbumOverview>>.broadcast();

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
    ).thenAnswer((_) => Stream.value(<AlbumOverview>[]));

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
  });

  tearDown(() async {
    await tracksController.close();
    await albumsController.close();
    await appearsOnController.close();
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

  Widget buildTestApp({enums.LayoutMode layoutMode = enums.LayoutMode.list}) {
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
          BlocProvider<PlaylistBloc>.value(value: playlistBloc),
        ],
        child: const Scaffold(
          body: ArtistAlbumsPage(artistLabel: 'Test Artist'),
        ),
      ),
    );
  }

  testWidgets(
    'Artist header uses artist picture as container background if custom bg not set',
    (tester) async {
      // Ensure custom bg does not exist
      if (artistBgFile.existsSync()) {
        artistBgFile.deleteSync();
      }

      await tester.pumpWidget(buildTestApp());
      albumsController.add([
        const AlbumOverview(
          id: '1',
          title: 'Album 1',
          artistName: 'Test Artist',
          trackCount: 5,
        ),
      ]);
      tracksController.add([]);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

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
      expect(
        (headerBox.image!.image as FileImage).file.path,
        artistPictureFile.path,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    },
  );

  testWidgets('Artist header uses custom background image when set', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    albumsController.add([
      const AlbumOverview(
        id: '1',
        title: 'Album 1',
        artistName: 'Test Artist',
        trackCount: 5,
      ),
    ]);
    tracksController.add([]);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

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
    expect((headerBox.image!.image as FileImage).file.path, artistBgFile.path);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
  });

  testWidgets(
    'Artist picture, name, shuffle, and play button smoothly transition into app bar on scroll',
    (tester) async {
      final albums = List.generate(
        30,
        (i) => AlbumOverview(
          id: 'a$i',
          title: 'Long Album $i',
          artistName: 'Test Artist',
          trackCount: 10,
        ),
      );

      await tester.pumpWidget(buildTestApp());
      albumsController.add(albums);
      tracksController.add([]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final appbarFinder = find.byType(AppBar);
      expect(appbarFinder, findsOneWidget);

      // At top of scroll, title in AppBar is not visible (curveVal == 0)
      final titleFinder = find.descendant(
        of: appbarFinder,
        matching: find.text('Test Artist'),
      );
      expect(titleFinder, findsNothing);

      // Scroll down past the header
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Now title in AppBar is visible
      final scrolledTitleFinder = find.descendant(
        of: appbarFinder,
        matching: find.text('Test Artist'),
      );
      expect(scrolledTitleFinder, findsOneWidget);

      // Appbar actions contain shuffle and play buttons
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

      // Artist picture thumbnail is visible in appbar
      final avatarFinder = find.descendant(
        of: appbarFinder,
        matching: find.byType(CircleAvatar),
      );
      expect(avatarFinder, findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    },
  );

  testWidgets(
    'In tile layout, artist picture in header and app bar is a rounded square',
    (tester) async {
      final albums = List.generate(
        30,
        (i) => AlbumOverview(
          id: 'a$i',
          title: 'Long Album $i',
          artistName: 'Test Artist',
          trackCount: 10,
        ),
      );

      await tester.pumpWidget(buildTestApp(layoutMode: enums.LayoutMode.tile));
      albumsController.add(albums);
      tracksController.add([]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Header avatar is a rounded square (ClipRRect with radius 12)
      final headerClipRRects = tester
          .widgetList<ClipRRect>(find.byType(ClipRRect))
          .where((r) => r.borderRadius == BorderRadius.circular(12))
          .toList();
      expect(headerClipRRects.isNotEmpty, isTrue);

      // Scroll down past the header in CustomScrollView
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final appbarFinder = find.byType(AppBar);
      expect(appbarFinder, findsOneWidget);

      // App bar thumbnail is a rounded square (ClipRRect with radius 6)
      final appbarThumbnails = tester
          .widgetList<ClipRRect>(
            find.descendant(of: appbarFinder, matching: find.byType(ClipRRect)),
          )
          .where((r) => r.borderRadius == BorderRadius.circular(6))
          .toList();
      expect(appbarThumbnails.isNotEmpty, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    },
  );

  testWidgets(
    'Artist header displays total albums and total track counts under the name',
    (tester) async {
      final albums = [
        const AlbumOverview(
          id: '1',
          title: 'Album 1',
          artistName: 'Test Artist',
          trackCount: 5,
        ),
        const AlbumOverview(
          id: '2',
          title: 'Album 2',
          artistName: 'Test Artist',
          trackCount: 8,
        ),
      ];

      await tester.pumpWidget(buildTestApp());
      albumsController.add(albums);
      tracksController.add([]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('2 albums • 13 tracks'), findsOneWidget);

      final tracks = [
        Track(
          id: 't1',
          title: 'Song 1',
          artist: 'Test Artist',
          album: 'Album 1',
          path: '/path/to/song1.mp3',
          durationMs: 180000,
          format: 'mp3',
          source: enums.TrackSource.local,
          createdAt: DateTime.now(),
        ),
      ];
      tracksController.add(tracks);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('2 albums • 1 track'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    },
  );

  testWidgets(
    'Artist header uses compact vertical padding for bottom buttons and gives more space to bio',
    (tester) async {
      final longBio = List.filled(
        12,
        'An acclaimed artist known for atmospheric soundscapes and rich melodies.',
      ).join(' ');

      await db
          .into(db.artistMetadata)
          .insertOnConflictUpdate(
            ArtistMetadataCompanion(
              artistName: const Value('Test Artist'),
              bio: Value(longBio),
            ),
          );

      await tester.pumpWidget(buildTestApp());
      albumsController.add([
        const AlbumOverview(
          id: '1',
          title: 'Album 1',
          artistName: 'Test Artist',
          trackCount: 5,
        ),
      ]);
      tracksController.add([]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final bioScrollFinder = find.ancestor(
        of: find.text(longBio),
        matching: find.byType(SingleChildScrollView),
      );
      expect(bioScrollFinder, findsOneWidget);
      final bioRect = tester.getRect(bioScrollFinder);
      expect(bioRect.height, greaterThan(80.0));
      expect(bioRect.height, lessThanOrEqualTo(120.0));

      final playButtonFinder = find.ancestor(
        of: find.byIcon(Icons.play_circle_filled),
        matching: find.byType(IconButton),
      );
      final shuffleButtonFinder = find.ancestor(
        of: find.byIcon(Icons.shuffle),
        matching: find.byType(IconButton),
      );
      expect(playButtonFinder, findsOneWidget);
      expect(shuffleButtonFinder, findsOneWidget);

      final playRect = tester.getRect(playButtonFinder);
      final shuffleRect = tester.getRect(shuffleButtonFinder);
      expect(playRect.height, lessThanOrEqualTo(kMinInteractiveDimension));
      expect(shuffleRect.height, lessThanOrEqualTo(kMinInteractiveDimension));

      final headerFinder = find.byWidgetPredicate((w) {
        if (w is! Container) return false;
        final dec = w.decoration;
        return dec is BoxDecoration &&
            dec.borderRadius == BorderRadius.circular(16);
      });
      expect(headerFinder, findsOneWidget);
      final headerCardFinder = find.descendant(
        of: headerFinder,
        matching: find.byType(DecoratedBox),
      );
      expect(headerCardFinder, findsAtLeastNWidgets(1));
      final headerCardRect = tester.getRect(headerCardFinder.first);

      // Vertical gap above and below the bottom play button inside the card is narrow (8px).
      expect(playRect.top - bioRect.bottom, closeTo(8.0, 0.5));
      expect(headerCardRect.bottom - playRect.bottom, closeTo(8.0, 0.5));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    },
  );
}
