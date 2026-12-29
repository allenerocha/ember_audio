// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart' hide Track;
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/enums.dart' as enums;
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/pages/artist_albums_page.dart';
import 'package:ember_audio/features/library/presentation/pages/library_page.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_bloc.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_event.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_state.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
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

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    libraryRepository = MockLibraryRepository();
    libraryBloc = MockLibraryBloc();
    playerBloc = MockPlayerBloc();
    settingsBloc = MockSettingsBloc();
    playlistBloc = MockPlaylistBloc();
    rssFeedBloc = MockRssFeedBloc();
    mixtapeBloc = MockMixtapeBloc();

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

  Widget buildTestApp({
    required Widget child,
    enums.LayoutMode layoutMode = enums.LayoutMode.list,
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
          layoutMode: layoutMode,
          density: enums.AppDensity.compact,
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
          BlocProvider<LibraryBloc>.value(value: libraryBloc),
          BlocProvider<PlayerBloc>.value(value: playerBloc),
          BlocProvider<SettingsBloc>.value(value: settingsBloc),
          BlocProvider<PlaylistBloc>.value(value: playlistBloc),
          BlocProvider<RssFeedBloc>.value(value: rssFeedBloc),
          BlocProvider<MixtapeBloc>.value(value: mixtapeBloc),
        ],
        child: child,
      ),
    );
  }

  group('LibraryPage artist count footer', () {
    testWidgets('shows total number of artists at bottom in list mode', (
      tester,
    ) async {
      final artists = [
        const ArtistOverview(
          id: '1',
          name: 'The Beatles',
          albumCount: 13,
          trackCount: 213,
        ),
        const ArtistOverview(
          id: '2',
          name: 'Pink Floyd',
          albumCount: 15,
          trackCount: 165,
        ),
      ];

      whenListen(
        libraryBloc,
        const Stream<LibraryState>.empty(),
        initialState: LibraryState(artistOverviews: artists, isLoading: false),
      );

      await tester.pumpWidget(
        buildTestApp(
          child: const LibraryPage(),
          layoutMode: enums.LayoutMode.list,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('The Beatles'), findsOneWidget);
      expect(find.text('Pink Floyd'), findsOneWidget);
      expect(find.text('2 artists'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('shows singular artist count for single artist in list mode', (
      tester,
    ) async {
      final artists = [
        const ArtistOverview(
          id: '1',
          name: 'Solo Artist',
          albumCount: 1,
          trackCount: 10,
        ),
      ];

      whenListen(
        libraryBloc,
        const Stream<LibraryState>.empty(),
        initialState: LibraryState(artistOverviews: artists, isLoading: false),
      );

      await tester.pumpWidget(
        buildTestApp(
          child: const LibraryPage(),
          layoutMode: enums.LayoutMode.list,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Solo Artist'), findsOneWidget);
      expect(find.text('1 artist'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('shows total number of artists at bottom in tile mode', (
      tester,
    ) async {
      final artists = [
        const ArtistOverview(
          id: '1',
          name: 'Radiohead',
          albumCount: 9,
          trackCount: 100,
        ),
        const ArtistOverview(
          id: '2',
          name: 'Daft Punk',
          albumCount: 4,
          trackCount: 50,
        ),
      ];

      whenListen(
        libraryBloc,
        const Stream<LibraryState>.empty(),
        initialState: LibraryState(artistOverviews: artists, isLoading: false),
      );

      await tester.pumpWidget(
        buildTestApp(
          child: const LibraryPage(),
          layoutMode: enums.LayoutMode.tile,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Radiohead'), findsOneWidget);
      expect(find.text('Daft Punk'), findsOneWidget);
      expect(find.text('2 artists'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
    });
  });

  group('ArtistAlbumsPage album count footer', () {
    late StreamController<List<Track>> tracksController;
    late StreamController<List<AlbumOverview>> albumsController;

    setUp(() {
      tracksController = StreamController<List<Track>>.broadcast();
      albumsController = StreamController<List<AlbumOverview>>.broadcast();

      when(
        () => libraryRepository.watchTracksForArtist(any()),
      ).thenAnswer((_) => tracksController.stream);
      when(
        () => libraryRepository.watchAlbumOverviewsForArtist(any()),
      ).thenAnswer((_) => albumsController.stream);
      when(
        () => libraryRepository.watchAppearsOnAlbumOverviewsForArtist(any()),
      ).thenAnswer((_) => Stream.value(<AlbumOverview>[]));
    });

    tearDown(() async {
      await tracksController.close();
      await albumsController.close();
    });

    testWidgets('shows total number of albums at bottom in list mode', (
      tester,
    ) async {
      final albums = <AlbumOverview>[
        const AlbumOverview(
          id: 'a1',
          title: 'Abbey Road',
          artistName: 'The Beatles',
          trackCount: 17,
        ),
        const AlbumOverview(
          id: 'a2',
          title: 'Revolver',
          artistName: 'The Beatles',
          trackCount: 14,
        ),
      ];

      await tester.pumpWidget(
        buildTestApp(
          child: const ArtistAlbumsPage(artistLabel: 'The Beatles'),
          layoutMode: enums.LayoutMode.list,
        ),
      );
      tracksController.add([]);
      albumsController.add(albums);
      await tester.pump();
      await tester.pump();

      expect(find.text('Abbey Road'), findsOneWidget);
      expect(find.text('Revolver'), findsOneWidget);
      expect(find.text('2 albums'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('shows singular album count for single album in list mode', (
      tester,
    ) async {
      final albums = <AlbumOverview>[
        const AlbumOverview(
          id: 'a1',
          title: 'Only Album',
          artistName: 'Solo Artist',
          trackCount: 8,
        ),
      ];

      await tester.pumpWidget(
        buildTestApp(
          child: const ArtistAlbumsPage(artistLabel: 'Solo Artist'),
          layoutMode: enums.LayoutMode.list,
        ),
      );
      tracksController.add([]);
      albumsController.add(albums);
      await tester.pump();
      await tester.pump();

      expect(find.text('Only Album'), findsOneWidget);
      expect(find.text('1 album'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('shows total number of albums at bottom in tile mode', (
      tester,
    ) async {
      final albums = <AlbumOverview>[
        const AlbumOverview(
          id: 'a1',
          title: 'Discovery',
          artistName: 'Daft Punk',
          trackCount: 14,
        ),
        const AlbumOverview(
          id: 'a2',
          title: 'Homework',
          artistName: 'Daft Punk',
          trackCount: 16,
        ),
      ];

      await tester.pumpWidget(
        buildTestApp(
          child: const ArtistAlbumsPage(artistLabel: 'Daft Punk'),
          layoutMode: enums.LayoutMode.tile,
        ),
      );
      tracksController.add([]);
      albumsController.add(albums);
      await tester.pump();
      await tester.pump();

      expect(find.text('Discovery'), findsOneWidget);
      expect(find.text('Homework'), findsOneWidget);
      expect(find.text('2 albums'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 4));
    });
  });
}
