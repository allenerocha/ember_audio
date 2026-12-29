// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/enums.dart' as enums;
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/presentation/widgets/artwork_pie.dart';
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
  late MockSettingsBloc settingsBloc;
  late MockLibraryRepository libraryRepository;
  late MockPlaylistRepository playlistRepository;

  final playlist = Playlist(
    id: 'pl_test',
    name: 'Synthwave Essentials',
    description: 'Best retro beats',
    trackCount: 3,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  final trackOverviews = [
    const TrackOverview(
      id: 't1',
      title: 'Nightcall',
      artist: 'Kavinsky',
      album: 'Drive',
      durationMs: 240000,
      format: 'mp3',
    ),
    const TrackOverview(
      id: 't2',
      title: 'Resonance',
      artist: 'HOME',
      album: 'Odyssey',
      durationMs: 212000,
      format: 'mp3',
    ),
    const TrackOverview(
      id: 't3',
      title: 'Midnight City',
      artist: 'M83',
      album: 'Hurry Up, We\'re Dreaming',
      durationMs: 243000,
      format: 'mp3',
    ),
  ];

  setUpAll(() {
    registerFallbackValue(
      const RemoteEnqueueDownloadRequested(serverId: '', remotePath: ''),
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
      playlistBloc,
      const Stream<PlaylistState>.empty(),
      initialState: PlaylistState(
        playlists: [playlist],
        selectedPlaylistId: 'pl_test',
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

  Widget buildSubject({LayoutMode layoutMode = LayoutMode.list}) {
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
          density: AppDensity.normal,
        ),
      ),
    );

    final themeData = AppTheme.light(
      enums.AppThemeScheme.ember,
      density: AppDensity.normal,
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
        theme: themeData,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PlaylistDetailPage(playlist: playlist),
      ),
    );
  }

  testWidgets(
    'Header container options row contains shuffle, play, reorder, and sort options, while AppBar has no more_vert at top',
    (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      final appbarFinder = find.byType(AppBar);

      // At top (offset 0), AppBar does not have more_vert icon
      final initialMoreVertInAppBar = find.descendant(
        of: appbarFinder,
        matching: find.byIcon(Icons.more_vert),
      );
      expect(initialMoreVertInAppBar, findsNothing);

      // Header container has shuffle, play, reorder, and sort buttons
      expect(find.byIcon(Icons.shuffle), findsOneWidget);
      expect(find.byIcon(Icons.play_circle_filled), findsOneWidget);
      expect(find.byIcon(Icons.reorder), findsOneWidget);
      expect(find.byIcon(Icons.sort), findsOneWidget);
    },
  );

  testWidgets(
    'In tile mode, ArtworkPie uses rounded rectangle (borderRadius 12)',
    (tester) async {
      await tester.pumpWidget(buildSubject(layoutMode: LayoutMode.tile));
      await tester.pumpAndSettle();

      final artworkPieFinder = find.byType(ArtworkPie);
      expect(artworkPieFinder, findsOneWidget);

      final artworkPie = tester.widget<ArtworkPie>(artworkPieFinder);
      expect(artworkPie.borderRadius, 12);
      expect(artworkPie.isCircle, isFalse);
    },
  );

  testWidgets('In list mode, ArtworkPie is circular', (tester) async {
    await tester.pumpWidget(buildSubject(layoutMode: LayoutMode.list));
    await tester.pumpAndSettle();

    final artworkPieFinder = find.byType(ArtworkPie);
    expect(artworkPieFinder, findsOneWidget);

    final artworkPie = tester.widget<ArtworkPie>(artworkPieFinder);
    expect(artworkPie.isCircle, isTrue);
  });

  testWidgets(
    'Scrolling past header brings playlist title, thumbnail, shuffle, play button, and more_vert into AppBar',
    (tester) async {
      final manyTracks = List.generate(
        30,
        (i) => TrackOverview(
          id: 't_$i',
          title: 'Track $i',
          artist: 'Artist $i',
          album: 'Album $i',
          durationMs: 200000,
          format: 'mp3',
          artworkPath: 'path/to/art_$i.jpg',
        ),
      );

      final stateWithManyTracks = PlaylistState(
        playlists: [playlist],
        selectedPlaylistId: 'pl_test',
        selectedTrackOverviews: manyTracks,
      );

      whenListen(
        playlistBloc,
        Stream.value(stateWithManyTracks),
        initialState: stateWithManyTracks,
      );
      when(() => playlistBloc.state).thenReturn(stateWithManyTracks);

      await tester.pumpWidget(buildSubject(layoutMode: LayoutMode.list));
      await tester.pumpAndSettle();

      final appbarFinder = find.byType(AppBar);

      // At initial scroll (offset 0), AppBar title and animated buttons are hidden
      final initialTitleInAppBar = find.descendant(
        of: appbarFinder,
        matching: find.text('Synthwave Essentials'),
      );
      expect(initialTitleInAppBar, findsNothing);

      final initialThumbnailInAppBar = find.descendant(
        of: appbarFinder,
        matching: find.byType(ArtworkPie),
      );
      expect(initialThumbnailInAppBar, findsNothing);

      final initialMoreVertInAppBar = find.descendant(
        of: appbarFinder,
        matching: find.byIcon(Icons.more_vert),
      );
      expect(initialMoreVertInAppBar, findsNothing);

      // Now scroll down past the header container
      final csvFinder = find.byType(CustomScrollView);
      expect(csvFinder, findsOneWidget);
      await tester.drag(csvFinder, const Offset(0, -400));
      await tester.pumpAndSettle();

      // After scrolling past header:
      // 1. Title appears in AppBar
      final scrolledTitleInAppBar = find.descendant(
        of: appbarFinder,
        matching: find.text('Synthwave Essentials'),
      );
      expect(scrolledTitleInAppBar, findsOneWidget);

      // 2. Thumbnail appears in AppBar
      final scrolledThumbnailInAppBar = find.descendant(
        of: appbarFinder,
        matching: find.byType(ArtworkPie),
      );
      expect(scrolledThumbnailInAppBar, findsOneWidget);

      // 3. Shuffle button appears in AppBar
      final scrolledShuffleInAppBar = find.descendant(
        of: appbarFinder,
        matching: find.byIcon(Icons.shuffle),
      );
      expect(scrolledShuffleInAppBar, findsOneWidget);

      // 4. Play button appears in AppBar
      final scrolledPlayInAppBar = find.descendant(
        of: appbarFinder,
        matching: find.byIcon(Icons.play_circle_filled),
      );
      expect(scrolledPlayInAppBar, findsOneWidget);

      // 5. more_vert button appears in AppBar
      final scrolledMoreVertInAppBar = find.descendant(
        of: appbarFinder,
        matching: find.byIcon(Icons.more_vert),
      );
      expect(scrolledMoreVertInAppBar, findsOneWidget);

      // Tap more_vert to confirm collapsed options appear
      await tester.tap(scrolledMoreVertInAppBar);
      await tester.pumpAndSettle();

      expect(find.text('Reorder'), findsOneWidget);
      expect(find.text('Sort'), findsOneWidget);
      expect(find.text('Rename playlist'), findsOneWidget);
      expect(find.text('Delete playlist'), findsOneWidget);
    },
  );

  testWidgets(
    'Playlist header displays remaining tracks according to queue order',
    (tester) async {
      final track1 = Track(
        id: 't1',
        title: 'Nightcall',
        artist: 'Kavinsky',
        album: 'Drive',
        path: '/path/t1.mp3',
        durationMs: 240000,
        format: 'mp3',
        source: enums.TrackSource.local,
        createdAt: DateTime.now(),
      );
      final track2 = Track(
        id: 't2',
        title: 'Resonance',
        artist: 'HOME',
        album: 'Odyssey',
        path: '/path/t2.mp3',
        durationMs: 212000,
        format: 'mp3',
        source: enums.TrackSource.local,
        createdAt: DateTime.now(),
      );
      final track3 = Track(
        id: 't3',
        title: 'Midnight City',
        artist: 'M83',
        album: 'Hurry Up, We\'re Dreaming',
        path: '/path/t3.mp3',
        durationMs: 243000,
        format: 'mp3',
        source: enums.TrackSource.local,
        createdAt: DateTime.now(),
      );

      // Shuffled queue order: t3 (last in playlist) is playing first!
      whenListen(
        playerBloc,
        const Stream<PlayerViewState>.empty(),
        initialState: PlayerViewState(
          currentTrack: track3,
          queue: [track3, track1, track2],
          isPlaying: true,
          activePlaylistId: playlist.id,
          activePlaylistName: playlist.name,
          position: const Duration(seconds: 43),
          duration: const Duration(seconds: 243),
        ),
      );

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      // In playlist order, t3 is index 2 of 3 (0 left previously).
      // In queue order, t3 is index 0 of 3, so 2 tracks remain!
      expect(find.textContaining('2 left'), findsOneWidget);
      expect(find.textContaining('0 left'), findsNothing);
    },
  );

  testWidgets('Header download all button is hidden for local-only playlists', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('playlist_header_download_all_button')),
      findsNothing,
    );
  });

  testWidgets(
    'Header download all button enqueues only downloadable remote tracks and skips active/duplicate ones',
    (tester) async {
      final now = DateTime(2026, 1, 1);
      final mixedTracks = [
        const TrackOverview(
          id: 'local_1',
          title: 'Local Track',
          artist: 'Artist',
          album: 'Album',
          durationMs: 180000,
          format: 'mp3',
          path: '/local/track.mp3',
          source: enums.TrackSource.local,
        ),
        const TrackOverview(
          id: 'remote_1',
          title: 'Remote One',
          artist: 'Artist',
          album: 'Album',
          durationMs: 180000,
          format: 'flac',
          path: 'remote://srv1/music/one.flac',
          remotePath: '/music/one.flac',
          source: enums.TrackSource.remote,
        ),
        const TrackOverview(
          id: 'remote_1_dup',
          title: 'Remote One Duplicate',
          artist: 'Artist',
          album: 'Album',
          durationMs: 180000,
          format: 'flac',
          path: 'remote://srv1/music/one.flac',
          remotePath: '/music/one.flac',
          source: enums.TrackSource.remote,
        ),
        const TrackOverview(
          id: 'remote_failed',
          title: 'Remote Retry',
          artist: 'Artist',
          album: 'Album',
          durationMs: 180000,
          format: 'flac',
          path: 'remote://srv1/music/retry.flac',
          remotePath: '/music/retry.flac',
          source: enums.TrackSource.remote,
        ),
        const TrackOverview(
          id: 'remote_queued',
          title: 'Remote Queued',
          artist: 'Artist',
          album: 'Album',
          durationMs: 180000,
          format: 'flac',
          path: 'remote://srv1/music/queued.flac',
          remotePath: '/music/queued.flac',
          source: enums.TrackSource.remote,
        ),
      ];

      final playlistState = PlaylistState(
        playlists: [playlist],
        selectedPlaylistId: 'pl_test',
        selectedTrackOverviews: mixedTracks,
      );
      whenListen(
        playlistBloc,
        Stream.value(playlistState),
        initialState: playlistState,
      );
      when(() => playlistBloc.state).thenReturn(playlistState);

      final remoteState = RemoteState(
        jobs: [
          DownloadJob(
            id: 'j1',
            serverId: 'srv1',
            remotePath: '/music/queued.flac',
            localPath: '/downloads/queued.flac',
            status: enums.DownloadStatus.queued,
            progress: 0,
            retryCount: 0,
            createdAt: now,
            updatedAt: now,
          ),
          DownloadJob(
            id: 'j2',
            serverId: 'srv1',
            remotePath: '/music/retry.flac',
            localPath: '/downloads/retry.flac',
            status: enums.DownloadStatus.failed,
            progress: 0,
            retryCount: 1,
            createdAt: now,
            updatedAt: now,
          ),
        ],
      );
      whenListen(
        remoteBloc,
        Stream.value(remoteState),
        initialState: remoteState,
      );
      when(() => remoteBloc.state).thenReturn(remoteState);

      await tester.pumpWidget(buildSubject());
      // Use bounded pumps because the queued track renders an indeterminate spinner.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final downloadBtnFinder = find.byKey(
        const Key('playlist_header_download_all_button'),
      );
      expect(downloadBtnFinder, findsOneWidget);
      final downloadBtn = tester.widget<IconButton>(downloadBtnFinder);
      expect(downloadBtn.onPressed, isNotNull);

      await tester.tap(downloadBtnFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      verify(
        () => remoteBloc.add(
          const RemoteEnqueueDownloadRequested(
            serverId: 'srv1',
            remotePath: '/music/one.flac',
            displayName: 'Remote One',
          ),
        ),
      ).called(1);
      verify(
        () => remoteBloc.add(
          const RemoteEnqueueDownloadRequested(
            serverId: 'srv1',
            remotePath: '/music/retry.flac',
            displayName: 'Remote Retry',
          ),
        ),
      ).called(1);
      verifyNever(
        () => remoteBloc.add(
          const RemoteEnqueueDownloadRequested(
            serverId: 'srv1',
            remotePath: '/music/queued.flac',
            displayName: 'Remote Queued',
          ),
        ),
      );
      expect(find.text('Enqueued 2 files for download'), findsOneWidget);
    },
  );

  testWidgets(
    'Header download all button is disabled when all remote tracks are already queued or running',
    (tester) async {
      final now = DateTime(2026, 1, 1);
      final remoteTracks = [
        const TrackOverview(
          id: 'remote_1',
          title: 'Remote One',
          artist: 'Artist',
          album: 'Album',
          durationMs: 180000,
          format: 'flac',
          path: 'remote://srv1/music/one.flac',
          remotePath: '/music/one.flac',
          source: enums.TrackSource.remote,
        ),
      ];

      final playlistState = PlaylistState(
        playlists: [playlist],
        selectedPlaylistId: 'pl_test',
        selectedTrackOverviews: remoteTracks,
      );
      whenListen(
        playlistBloc,
        Stream.value(playlistState),
        initialState: playlistState,
      );
      when(() => playlistBloc.state).thenReturn(playlistState);

      final remoteState = RemoteState(
        jobs: [
          DownloadJob(
            id: 'j1',
            serverId: 'srv1',
            remotePath: '/music/one.flac',
            localPath: '/downloads/one.flac',
            status: enums.DownloadStatus.running,
            progress: 0.5,
            retryCount: 0,
            createdAt: now,
            updatedAt: now,
          ),
        ],
      );
      whenListen(
        remoteBloc,
        Stream.value(remoteState),
        initialState: remoteState,
      );
      when(() => remoteBloc.state).thenReturn(remoteState);

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      final downloadBtnFinder = find.byKey(
        const Key('playlist_header_download_all_button'),
      );
      expect(downloadBtnFinder, findsOneWidget);
      final downloadBtn = tester.widget<IconButton>(downloadBtnFinder);
      expect(downloadBtn.onPressed, isNull);
    },
  );

  testWidgets(
    'Scrolled AppBar more options menu includes Download all tracks for remote tracks and enqueues them',
    (tester) async {
      final manyRemoteTracks = List.generate(
        25,
        (i) => TrackOverview(
          id: 't_$i',
          title: 'Remote Track $i',
          artist: 'Artist $i',
          album: 'Album $i',
          durationMs: 200000,
          format: 'flac',
          path: i < 2 ? 'remote://srv1/music/track_$i.flac' : '/local/t_$i.mp3',
          remotePath: i < 2 ? '/music/track_$i.flac' : null,
          source: i < 2 ? enums.TrackSource.remote : enums.TrackSource.local,
        ),
      );

      final playlistState = PlaylistState(
        playlists: [playlist],
        selectedPlaylistId: 'pl_test',
        selectedTrackOverviews: manyRemoteTracks,
      );
      whenListen(
        playlistBloc,
        Stream.value(playlistState),
        initialState: playlistState,
      );
      when(() => playlistBloc.state).thenReturn(playlistState);

      await tester.pumpWidget(buildSubject(layoutMode: LayoutMode.list));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
      await tester.pumpAndSettle();

      final moreVertInAppBar = find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.more_vert),
      );
      expect(moreVertInAppBar, findsOneWidget);

      await tester.tap(moreVertInAppBar);
      await tester.pumpAndSettle();

      final downloadAllItem = find.byKey(
        const Key('playlist_menu_download_all'),
      );
      expect(downloadAllItem, findsOneWidget);
      expect(find.text('Download all tracks'), findsOneWidget);

      await tester.tap(downloadAllItem);
      await tester.pumpAndSettle();

      verify(
        () => remoteBloc.add(
          const RemoteEnqueueDownloadRequested(
            serverId: 'srv1',
            remotePath: '/music/track_0.flac',
            displayName: 'Remote Track 0',
          ),
        ),
      ).called(1);
      verify(
        () => remoteBloc.add(
          const RemoteEnqueueDownloadRequested(
            serverId: 'srv1',
            remotePath: '/music/track_1.flac',
            displayName: 'Remote Track 1',
          ),
        ),
      ).called(1);
      expect(find.text('Enqueued 2 files for download'), findsOneWidget);
    },
  );

  testWidgets(
    'Playlist header uses compact vertical padding for bottom buttons and gives more space to description',
    (tester) async {
      final longDescription = List.filled(
        12,
        'Late night synthwave tracks curated for coding sessions and highway drives.',
      ).join(' ');

      final playlistWithLongDesc = Playlist(
        id: 'pl_long_desc',
        name: 'Long Description Playlist',
        description: longDescription,
        trackCount: trackOverviews.length,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final playlistState = PlaylistState(
        playlists: [playlistWithLongDesc],
        selectedPlaylistId: playlistWithLongDesc.id,
        selectedTrackOverviews: trackOverviews,
      );
      whenListen(
        playlistBloc,
        Stream.value(playlistState),
        initialState: playlistState,
      );
      when(() => playlistBloc.state).thenReturn(playlistState);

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

      await tester.pumpWidget(
        MultiBlocProvider(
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
              density: AppDensity.normal,
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PlaylistDetailPage(playlist: playlistWithLongDesc),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final descScrollFinder = find.ancestor(
        of: find.text(longDescription),
        matching: find.byType(SingleChildScrollView),
      );
      expect(descScrollFinder, findsOneWidget);
      final descRect = tester.getRect(descScrollFinder);
      expect(descRect.height, greaterThan(80.0));
      expect(descRect.height, lessThanOrEqualTo(120.0));

      final playButtonFinder = find.ancestor(
        of: find.byIcon(Icons.play_circle_filled),
        matching: find.byType(IconButton),
      );
      final shuffleButtonFinder = find.ancestor(
        of: find.byIcon(Icons.shuffle),
        matching: find.byType(IconButton),
      );
      final sortButtonFinder = find.ancestor(
        of: find.byIcon(Icons.sort),
        matching: find.byType(IconButton),
      );
      expect(playButtonFinder, findsOneWidget);
      expect(shuffleButtonFinder, findsOneWidget);
      expect(sortButtonFinder, findsOneWidget);

      final playRect = tester.getRect(playButtonFinder);
      final shuffleRect = tester.getRect(shuffleButtonFinder);
      final sortRect = tester.getRect(sortButtonFinder);
      expect(playRect.height, lessThanOrEqualTo(kMinInteractiveDimension));
      expect(shuffleRect.height, lessThanOrEqualTo(kMinInteractiveDimension));
      expect(sortRect.height, lessThanOrEqualTo(kMinInteractiveDimension));

      final headerFinder = find.byKey(
        ValueKey('header_container_${playlistWithLongDesc.id}_0'),
      );
      expect(headerFinder, findsOneWidget);
      final headerCardFinder = find.descendant(
        of: headerFinder,
        matching: find.byType(DecoratedBox),
      );
      expect(headerCardFinder, findsAtLeastNWidgets(1));
      final headerCardRect = tester.getRect(headerCardFinder.first);

      // Vertical gap above and below the bottom play button inside the card is narrow (8px).
      expect(playRect.top - descRect.bottom, closeTo(8.0, 0.5));
      expect(headerCardRect.bottom - playRect.bottom, closeTo(8.0, 0.5));
    },
  );
}
