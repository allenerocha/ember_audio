// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/enums.dart' as enums;
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/pages/playlist_detail_page.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter/services.dart';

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
  late MockLibraryRepository libraryRepository;
  late MockPlaylistRepository playlistRepository;

  final playlist = Playlist(
    id: 'pl_1',
    name: 'My Test Playlist',
    trackCount: 2,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  final trackOverviews = [
    const TrackOverview(
      id: 't1',
      title: 'Song One',
      artist: 'Artist A',
      album: 'Album A',
      durationMs: 180000,
      format: 'mp3',
    ),
    const TrackOverview(
      id: 't2',
      title: 'Song Two',
      artist: 'Artist B',
      album: 'Album B',
      durationMs: 200000,
      format: 'mp3',
    ),
  ];

  setUpAll(() {
    registerFallbackValue(const PlayerSeeked(Duration.zero));
  });

  setUp(() {
    libraryBloc = MockLibraryBloc();
    playlistBloc = MockPlaylistBloc();
    remoteBloc = MockRemoteBloc();
    playerBloc = MockPlayerBloc();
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
      playlistBloc,
      const Stream<PlaylistState>.empty(),
      initialState: PlaylistState(
        playlists: [playlist],
        selectedPlaylistId: 'pl_1',
        selectedTrackOverviews: trackOverviews,
      ),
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
  });

  tearDown(() {
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    if (getIt.isRegistered<PlaylistRepository>()) {
      getIt.unregister<PlaylistRepository>();
    }
  });

  testWidgets('switching from Tile + Compact to List + Normal does not crash', (
    tester,
  ) async {
    final settingsController = StreamController<SettingsState>.broadcast();
    addTearDown(settingsController.close);

    final mockSettingsBloc = MockSettingsBloc();
    whenListen(
      mockSettingsBloc,
      settingsController.stream,
      initialState: const SettingsState(
        settings: PlayerSettingsEntity(
          visualizerStyle: enums.VisualizerStyle.bars,
          shuffleEnabled: false,
          repeatMode: enums.RepeatMode.off,
          themePreference: ThemePreference.system,
          themeScheme: enums.AppThemeScheme.ember,
          layoutMode: LayoutMode.tile,
          density: AppDensity.compact,
        ),
      ),
    );

    Widget buildSubject(SettingsState settingsState) {
      final themeData = AppTheme.light(
        enums.AppThemeScheme.ember,
        density: settingsState.settings.density,
      );

      return MultiBlocProvider(
        providers: [
          BlocProvider<SettingsBloc>.value(value: mockSettingsBloc),
          BlocProvider<LibraryBloc>.value(value: libraryBloc),
          BlocProvider<PlaylistBloc>.value(value: playlistBloc),
          BlocProvider<RemoteBloc>.value(value: remoteBloc),
          BlocProvider<PlayerBloc>.value(value: playerBloc),
        ],
        child: MaterialApp(
          theme: themeData,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PlaylistDetailPage(playlist: playlist),
        ),
      );
    }

    await tester.pumpWidget(
      buildSubject(
        const SettingsState(
          settings: PlayerSettingsEntity(
            visualizerStyle: enums.VisualizerStyle.bars,
            shuffleEnabled: false,
            repeatMode: enums.RepeatMode.off,
            themePreference: ThemePreference.system,
            themeScheme: enums.AppThemeScheme.ember,
            layoutMode: LayoutMode.tile,
            density: AppDensity.compact,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Test Playlist'), findsOneWidget);
    expect(find.text('Song One'), findsOneWidget);

    // Now emit List + Normal
    final newState = const SettingsState(
      settings: PlayerSettingsEntity(
        visualizerStyle: enums.VisualizerStyle.bars,
        shuffleEnabled: false,
        repeatMode: enums.RepeatMode.off,
        themePreference: ThemePreference.system,
        themeScheme: enums.AppThemeScheme.ember,
        layoutMode: LayoutMode.list,
        density: AppDensity.normal,
      ),
    );
    settingsController.add(newState);

    await tester.pumpWidget(buildSubject(newState));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Song One'), findsOneWidget);
  });

  testWidgets(
    'Tile layout renders playlist tracks as a vertical list and options menu shows remove from playlist option',
    (tester) async {
      final mockSettingsBloc = MockSettingsBloc();
      whenListen(
        mockSettingsBloc,
        const Stream<SettingsState>.empty(),
        initialState: const SettingsState(
          settings: PlayerSettingsEntity(
            visualizerStyle: enums.VisualizerStyle.bars,
            shuffleEnabled: false,
            repeatMode: enums.RepeatMode.off,
            themePreference: ThemePreference.system,
            themeScheme: enums.AppThemeScheme.ember,
            layoutMode: LayoutMode.tile,
            density: AppDensity.normal,
          ),
        ),
      );

      final track = Track(
        id: 't1',
        title: 'Song One',
        artist: 'Artist A',
        album: 'Album A',
        path: '/test.mp3',
        format: 'mp3',
        source: enums.TrackSource.local,
        durationMs: 180000,
        createdAt: DateTime.now(),
      );

      when(
        () => libraryRepository.getTrackById('t1'),
      ).thenAnswer((_) async => Success(track));
      when(
        () => playlistRepository.getPlaylistItemIdForTrack('pl_1', 't1'),
      ).thenAnswer((_) async => 'item_1');

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<SettingsBloc>.value(value: mockSettingsBloc),
            BlocProvider<LibraryBloc>.value(value: libraryBloc),
            BlocProvider<PlaylistBloc>.value(value: playlistBloc),
            BlocProvider<RemoteBloc>.value(value: remoteBloc),
            BlocProvider<PlayerBloc>.value(value: playerBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.light(enums.AppThemeScheme.ember),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PlaylistDetailPage(playlist: playlist),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SliverList), findsOneWidget);
      expect(find.byType(ListTile), findsNWidgets(trackOverviews.length));
      expect(find.byType(MediaTileCard), findsNothing);
      expect(find.byType(SliverGrid), findsNothing);

      final moreBtn = find.byIcon(Icons.more_vert).first;
      expect(moreBtn, findsOneWidget);
      await tester.tap(moreBtn);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.remove_circle_outline), findsOneWidget);
    },
  );

  testWidgets(
    'Dragging horizontally on playing playlist track list item shows progress without scrubbing',
    (tester) async {
      final mockSettingsBloc = MockSettingsBloc();
      whenListen(
        mockSettingsBloc,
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

      final playingTrack = Track(
        id: 't1',
        title: 'Song One',
        artist: 'Artist A',
        album: 'Album A',
        path: '/test.mp3',
        format: 'mp3',
        source: enums.TrackSource.local,
        durationMs: 180000,
        createdAt: DateTime.now(),
      );

      whenListen(
        playerBloc,
        const Stream<PlayerViewState>.empty(),
        initialState: PlayerViewState(
          currentTrack: playingTrack,
          isPlaying: true,
          position: const Duration(seconds: 60),
          duration: const Duration(seconds: 180),
        ),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<SettingsBloc>.value(value: mockSettingsBloc),
            BlocProvider<LibraryBloc>.value(value: libraryBloc),
            BlocProvider<PlaylistBloc>.value(value: playlistBloc),
            BlocProvider<RemoteBloc>.value(value: remoteBloc),
            BlocProvider<PlayerBloc>.value(value: playerBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.light(enums.AppThemeScheme.ember),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PlaylistDetailPage(playlist: playlist),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(AnimatedFractionallySizedBox), findsOneWidget);

      await tester.drag(find.text('Song One'), const Offset(120, 0));
      await tester.pump();

      verifyNever(() => playerBloc.add(any(that: isA<PlayerSeeked>())));
    },
  );

  testWidgets(
    'Long-pressing a track in compact density shows selection checkboxes and renders dividers between tracks',
    (tester) async {
      final mockSettingsBloc = MockSettingsBloc();
      whenListen(
        mockSettingsBloc,
        const Stream<SettingsState>.empty(),
        initialState: const SettingsState(
          settings: PlayerSettingsEntity(
            visualizerStyle: enums.VisualizerStyle.bars,
            shuffleEnabled: false,
            repeatMode: enums.RepeatMode.off,
            themePreference: ThemePreference.system,
            themeScheme: enums.AppThemeScheme.ember,
            layoutMode: LayoutMode.list,
            density: AppDensity.compact,
          ),
        ),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<SettingsBloc>.value(value: mockSettingsBloc),
            BlocProvider<LibraryBloc>.value(value: libraryBloc),
            BlocProvider<PlaylistBloc>.value(value: playlistBloc),
            BlocProvider<RemoteBloc>.value(value: remoteBloc),
            BlocProvider<PlayerBloc>.value(value: playerBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.light(
              enums.AppThemeScheme.ember,
              density: AppDensity.compact,
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PlaylistDetailPage(playlist: playlist),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Dividers should separate the 2 tracks (N - 1 dividers)
      expect(find.byType(Divider), findsNWidgets(trackOverviews.length - 1));
      expect(find.byType(Checkbox), findsNothing);

      // Long-press the first track to enter selection mode
      await tester.longPress(find.text('Song One'));
      await tester.pumpAndSettle();

      final checkboxes = tester
          .widgetList<Checkbox>(find.byType(Checkbox))
          .toList();
      expect(checkboxes, hasLength(trackOverviews.length));
      expect(checkboxes[0].value, isTrue);
      expect(checkboxes[1].value, isFalse);

      // Tap the second track to select it too
      await tester.tap(find.text('Song Two'));
      await tester.pumpAndSettle();

      final updatedCheckboxes = tester
          .widgetList<Checkbox>(find.byType(Checkbox))
          .toList();
      expect(updatedCheckboxes[0].value, isTrue);
      expect(updatedCheckboxes[1].value, isTrue);
    },
  );
}
