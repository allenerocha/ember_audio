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
import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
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
  required int discNumber,
  required int trackNumber,
}) {
  return TrackOverview(
    id: id,
    title: title,
    artist: 'Test Artist',
    album: 'Test Album',
    durationMs: 180000,
    format: 'mp3',
    source: TrackSource.local,
    discNumber: discNumber,
    trackNumber: trackNumber,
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

  setUpAll(() {
    registerFallbackValue(const PlayerSeeked(Duration.zero));
  });

  setUp(() {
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
    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
  });

  Widget buildTestApp({enums.LayoutMode layoutMode = enums.LayoutMode.tile}) {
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
        child: const Scaffold(
          body: AlbumTracksPage(
            artistLabel: 'Test Artist',
            albumLabel: 'Test Album',
          ),
        ),
      ),
    );
  }

  final multiDiscTracks = [
    _createTrackOverview(
      id: '1',
      title: 'Disc 1 Track 1',
      discNumber: 1,
      trackNumber: 1,
    ),
    _createTrackOverview(
      id: '2',
      title: 'Disc 1 Track 2',
      discNumber: 1,
      trackNumber: 2,
    ),
    _createTrackOverview(
      id: '3',
      title: 'Disc 2 Track 1',
      discNumber: 2,
      trackNumber: 1,
    ),
  ];

  testWidgets(
    'Tile layout shows disc number headers when album has multiple discs',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestApp(layoutMode: enums.LayoutMode.tile));
      tracksController.add(multiDiscTracks);
      await tester.pumpAndSettle();

      expect(find.text('Disc 1'), findsOneWidget);
      expect(find.text('Disc 2'), findsOneWidget);
      expect(find.text('Disc 1 Track 1'), findsOneWidget);
      expect(find.text('Disc 1 Track 2'), findsOneWidget);
      expect(find.text('Disc 2 Track 1'), findsOneWidget);
    },
  );

  testWidgets('Tile layout toggles disc collapse when disc header is tapped', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(layoutMode: enums.LayoutMode.tile));
    tracksController.add(multiDiscTracks);
    await tester.pumpAndSettle();

    // Disc 1 tracks should initially be visible
    expect(find.text('Disc 1 Track 1'), findsOneWidget);
    expect(find.text('Disc 1 Track 2'), findsOneWidget);

    // Tap Disc 1 header to collapse
    await tester.tap(find.text('Disc 1'));
    await tester.pumpAndSettle();

    // Disc 1 tracks should now be hidden
    expect(find.text('Disc 1 Track 1'), findsNothing);
    expect(find.text('Disc 1 Track 2'), findsNothing);
    // Disc 2 tracks should remain visible
    expect(find.text('Disc 2 Track 1'), findsOneWidget);

    // Tap Disc 1 header again to expand
    await tester.tap(find.text('Disc 1'));
    await tester.pumpAndSettle();

    expect(find.text('Disc 1 Track 1'), findsOneWidget);
    expect(find.text('Disc 1 Track 2'), findsOneWidget);
  });

  testWidgets(
    'Tile layout does not show disc header when album has single disc',
    (tester) async {
      final singleDiscTracks = [
        _createTrackOverview(
          id: '1',
          title: 'Track 1',
          discNumber: 1,
          trackNumber: 1,
        ),
        _createTrackOverview(
          id: '2',
          title: 'Track 2',
          discNumber: 1,
          trackNumber: 2,
        ),
      ];

      await tester.pumpWidget(buildTestApp(layoutMode: enums.LayoutMode.tile));
      tracksController.add(singleDiscTracks);
      await tester.pumpAndSettle();

      expect(find.text('Disc 1'), findsNothing);
      expect(find.text('Track 1'), findsOneWidget);
      expect(find.text('Track 2'), findsOneWidget);
    },
  );

  testWidgets(
    'List layout shows disc number headers when album has multiple discs',
    (tester) async {
      await tester.pumpWidget(buildTestApp(layoutMode: enums.LayoutMode.list));
      tracksController.add(multiDiscTracks);
      await tester.pumpAndSettle();

      expect(find.text('Disc 1'), findsOneWidget);
      expect(find.text('Disc 2'), findsOneWidget);
      expect(find.text('Disc 1 Track 1'), findsOneWidget);
      expect(find.text('Disc 1 Track 2'), findsOneWidget);
      expect(find.text('Disc 2 Track 1'), findsOneWidget);
    },
  );

  testWidgets(
    'Tile layout setting still renders album tracks in a vertical list',
    (tester) async {
      await tester.pumpWidget(buildTestApp(layoutMode: enums.LayoutMode.tile));
      tracksController.add(multiDiscTracks);
      await tester.pumpAndSettle();

      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(ListTile), findsNWidgets(multiDiscTracks.length));
      expect(find.byType(MediaTileCard), findsNothing);
      expect(find.byType(SliverGrid), findsNothing);
    },
  );

  testWidgets(
    'Dragging horizontally on playing track list item shows progress without scrubbing',
    (tester) async {
      final playingTrack = Track(
        id: '1',
        title: 'Disc 1 Track 1',
        artist: 'Test Artist',
        album: 'Test Album',
        path: '/path/to/1.mp3',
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
          position: const Duration(seconds: 60),
          duration: const Duration(seconds: 180),
        ),
      );

      await tester.pumpWidget(buildTestApp(layoutMode: enums.LayoutMode.list));
      tracksController.add(multiDiscTracks);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(AnimatedFractionallySizedBox), findsOneWidget);

      await tester.drag(find.text('Disc 1 Track 1'), const Offset(120, 0));
      await tester.pump();

      verifyNever(() => playerBloc.add(any(that: isA<PlayerSeeked>())));
    },
  );

  testWidgets(
    'List layout shows a divider after every track except the last track',
    (tester) async {
      final tracks = [
        _createTrackOverview(
          id: '1',
          title: 'Track 1',
          discNumber: 1,
          trackNumber: 1,
        ),
        _createTrackOverview(
          id: '2',
          title: 'Track 2',
          discNumber: 1,
          trackNumber: 2,
        ),
        _createTrackOverview(
          id: '3',
          title: 'Track 3',
          discNumber: 1,
          trackNumber: 3,
        ),
      ];

      await tester.pumpWidget(buildTestApp(layoutMode: enums.LayoutMode.list));
      tracksController.add(tracks);
      await tester.pumpAndSettle();

      bool hasTrackDivider(String title) {
        final trackAnimatedSize = find.ancestor(
          of: find.text(title),
          matching: find.byType(AnimatedSize),
        );
        return find
            .descendant(of: trackAnimatedSize, matching: find.byType(Divider))
            .evaluate()
            .isNotEmpty;
      }

      expect(hasTrackDivider('Track 1'), isTrue);
      expect(hasTrackDivider('Track 2'), isTrue);
      expect(hasTrackDivider('Track 3'), isFalse);
    },
  );

  testWidgets(
    'Multi-disc list layout places dividers between tracks without duplicating before disc headers',
    (tester) async {
      final tracks = [
        _createTrackOverview(
          id: '1',
          title: 'Disc 1 Track 1',
          discNumber: 1,
          trackNumber: 1,
        ),
        _createTrackOverview(
          id: '2',
          title: 'Disc 1 Track 2',
          discNumber: 1,
          trackNumber: 2,
        ),
        _createTrackOverview(
          id: '3',
          title: 'Disc 2 Track 1',
          discNumber: 2,
          trackNumber: 1,
        ),
        _createTrackOverview(
          id: '4',
          title: 'Disc 2 Track 2',
          discNumber: 2,
          trackNumber: 2,
        ),
      ];

      await tester.pumpWidget(buildTestApp(layoutMode: enums.LayoutMode.list));
      tracksController.add(tracks);
      await tester.pumpAndSettle();

      bool hasTrackDivider(String title) {
        final trackAnimatedSize = find.ancestor(
          of: find.text(title),
          matching: find.byType(AnimatedSize),
        );
        return find
            .descendant(of: trackAnimatedSize, matching: find.byType(Divider))
            .evaluate()
            .isNotEmpty;
      }

      expect(hasTrackDivider('Disc 1 Track 1'), isTrue);
      expect(hasTrackDivider('Disc 1 Track 2'), isFalse);
      expect(hasTrackDivider('Disc 2 Track 1'), isTrue);
      expect(hasTrackDivider('Disc 2 Track 2'), isFalse);
    },
  );
}
