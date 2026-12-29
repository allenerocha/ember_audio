// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart'
    hide Track, Playlist;
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/enums.dart' as enums;
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/presentation/widgets/track_options_bottom_sheet.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/pages/album_tracks_page.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/pages/playlist_detail_page.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockPlaylistRepository extends Mock implements PlaylistRepository {}

class MockLibraryBloc extends MockBloc<LibraryEvent, LibraryState>
    implements LibraryBloc {}

class MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

class MockPlaylistBloc extends MockBloc<PlaylistEvent, PlaylistState>
    implements PlaylistBloc {}

class MockRemoteBloc extends MockBloc<RemoteEvent, RemoteState>
    implements RemoteBloc {}

class MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

List<String> _extractBottomSheetOptionLabels(WidgetTester tester) {
  final tiles = tester.widgetList<ListTile>(find.byType(ListTile));
  final labels = <String>[];
  for (final tile in tiles) {
    final key = tile.key;
    if (key is ValueKey<String> && key.value.startsWith('track_options_')) {
      final title = tile.title;
      if (title is Text && title.data != null) {
        labels.add(title.data!);
      }
    }
  }
  return labels;
}

List<String> _extractPopupMenuOptionLabels(WidgetTester tester) {
  final items = tester.widgetList<PopupMenuItem<TrackOptionAction>>(
    find.byType(PopupMenuItem<TrackOptionAction>),
  );
  final labels = <String>[];
  for (final item in items) {
    final textFinder = find.descendant(
      of: find.byWidget(item),
      matching: find.byType(Text),
    );
    final textWidget = tester.widget<Text>(textFinder.first);
    if (textWidget.data != null) {
      labels.add(textWidget.data!);
    }
  }
  return labels;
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
  late MockPlaylistRepository playlistRepository;
  late MockLibraryBloc libraryBloc;
  late MockPlayerBloc playerBloc;
  late MockPlaylistBloc playlistBloc;
  late MockRemoteBloc remoteBloc;
  late MockSettingsBloc settingsBloc;

  final trackOverview1 = const TrackOverview(
    id: 't1',
    title: 'Track One',
    artist: 'Test Artist',
    album: 'Test Album',
    durationMs: 180000,
    format: 'flac',
    source: enums.TrackSource.local,
    path: '/docs/library/t1.flac',
    remotePath: 'id:101',
    trackNumber: 1,
    discNumber: 1,
  );
  final trackOverview2 = const TrackOverview(
    id: 't2',
    title: 'Track Two',
    artist: 'Test Artist',
    album: 'Test Album',
    durationMs: 200000,
    format: 'mp3',
    source: enums.TrackSource.local,
    path: '/docs/library/t2.mp3',
    trackNumber: 2,
    discNumber: 1,
  );
  final fullTrack1 = Track(
    id: 't1',
    title: 'Track One',
    artist: 'Test Artist',
    album: 'Test Album',
    durationMs: 180000,
    format: 'flac',
    source: enums.TrackSource.local,
    path: '/docs/library/t1.flac',
    remotePath: 'id:101',
    createdAt: DateTime.utc(2026, 1, 1),
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    libraryRepository = MockLibraryRepository();
    playlistRepository = MockPlaylistRepository();
    libraryBloc = MockLibraryBloc();
    playerBloc = MockPlayerBloc();
    playlistBloc = MockPlaylistBloc();
    remoteBloc = MockRemoteBloc();
    settingsBloc = MockSettingsBloc();

    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    if (getIt.isRegistered<PlaylistRepository>()) {
      getIt.unregister<PlaylistRepository>();
    }
    getIt.registerSingleton<AppDatabase>(db);
    getIt.registerSingleton<LibraryRepository>(libraryRepository);
    getIt.registerSingleton<PlaylistRepository>(playlistRepository);

    when(
      () => libraryRepository.watchTrackOverviewsForAlbum(any(), any()),
    ).thenAnswer((_) => Stream.value([trackOverview1, trackOverview2]));
    when(
      () => libraryRepository.watchAlbumFavorite(any()),
    ).thenAnswer((_) => Stream.value(false));
    when(
      () => libraryRepository.getTracksByIds(['t1']),
    ).thenAnswer((_) async => Success([fullTrack1]));
    when(
      () => libraryRepository.getTrackById('t1'),
    ).thenAnswer((_) async => Success(fullTrack1));
    when(
      () => playlistRepository.getPlaylistItemIdForTrack('pl_1', 't1'),
    ).thenAnswer((_) async => 'item_1');

    whenListen(
      libraryBloc,
      const Stream<LibraryState>.empty(),
      initialState: const LibraryState(isLoading: false),
    );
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
          layoutMode: LayoutMode.list,
          density: AppDensity.normal,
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
    if (getIt.isRegistered<PlaylistRepository>()) {
      getIt.unregister<PlaylistRepository>();
    }
  });

  Widget wrapPage(Widget page) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(enums.AppThemeScheme.ember),
      home: MultiBlocProvider(
        providers: [
          BlocProvider<LibraryBloc>.value(value: libraryBloc),
          BlocProvider<PlayerBloc>.value(value: playerBloc),
          BlocProvider<PlaylistBloc>.value(value: playlistBloc),
          BlocProvider<RemoteBloc>.value(value: remoteBloc),
          BlocProvider<SettingsBloc>.value(value: settingsBloc),
        ],
        child: page,
      ),
    );
  }

  testWidgets(
    'AlbumTracksPage unselected track sheet and multi-select more_vert show the exact same non-playlist options',
    (tester) async {
      whenListen(
        playlistBloc,
        const Stream<PlaylistState>.empty(),
        initialState: const PlaylistState(),
      );

      await tester.pumpWidget(
        wrapPage(
          const AlbumTracksPage(
            artistLabel: 'Test Artist',
            albumLabel: 'Test Album',
            albumId: 'alb_1',
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Open unselected track more_vert sheet for Track One.
      await tester.tap(find.byIcon(Icons.more_vert).first);
      await tester.pumpAndSettle();

      final sheetLabels = _extractBottomSheetOptionLabels(tester);
      expect(sheetLabels, isNotEmpty);
      expect(sheetLabels, isNot(contains('Remove from Playlist')));
      expect(sheetLabels, isNot(contains('Reorder')));
      expect(sheetLabels, isNot(contains('Go to Album')));
      expect(sheetLabels, isNot(contains('Go to Artist')));
      expect(sheetLabels, contains('Offload'));
      expect(sheetLabels, contains('Edit Tags'));
      expect(sheetLabels, contains('Hide'));
      expect(sheetLabels, contains('Delete'));

      // Close bottom sheet.
      Navigator.of(
        tester.element(find.byKey(const Key('track_options_favorite_tile'))),
      ).pop();
      await tester.pumpAndSettle();

      // 2. Long-press Track One to select it and open MultiSelectAppBar more_vert.
      await tester.longPress(find.text('Track One'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('album_tracks_multi_select_menu')));
      await tester.pumpAndSettle();

      final menuLabels = _extractPopupMenuOptionLabels(tester);
      expect(menuLabels, equals(sheetLabels));
    },
  );

  testWidgets(
    'PlaylistDetailPage unselected track sheet and multi-select more_vert show the exact same playlist options',
    (tester) async {
      final playlist = Playlist(
        id: 'pl_1',
        name: 'My Playlist',
        trackCount: 2,
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
      );
      whenListen(
        playlistBloc,
        const Stream<PlaylistState>.empty(),
        initialState: PlaylistState(
          playlists: [playlist],
          selectedPlaylistId: 'pl_1',
          selectedTrackOverviews: [trackOverview1, trackOverview2],
        ),
      );

      await tester.pumpWidget(wrapPage(PlaylistDetailPage(playlist: playlist)));
      await tester.pumpAndSettle();

      // 1. Open unselected track more_vert sheet for Track One.
      await tester.tap(find.byIcon(Icons.more_vert).first);
      await tester.pumpAndSettle();

      final sheetLabels = _extractBottomSheetOptionLabels(tester);
      expect(sheetLabels, contains('Remove from Playlist'));
      expect(sheetLabels, contains('Reorder'));
      expect(sheetLabels, contains('Go to Album'));
      expect(sheetLabels, contains('Go to Artist'));
      expect(sheetLabels, contains('Offload'));
      expect(sheetLabels, contains('Edit Tags'));
      expect(sheetLabels, contains('Hide'));
      expect(sheetLabels, contains('Delete'));

      // Close bottom sheet.
      Navigator.of(
        tester.element(find.byKey(const Key('track_options_favorite_tile'))),
      ).pop();
      await tester.pumpAndSettle();

      // 2. Long-press Track One to select it and open MultiSelectAppBar more_vert.
      await tester.longPress(find.text('Track One'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('playlist_detail_multi_select_menu')),
      );
      await tester.pumpAndSettle();

      final menuLabels = _extractPopupMenuOptionLabels(tester);
      expect(menuLabels, equals(sheetLabels));
    },
  );
}
