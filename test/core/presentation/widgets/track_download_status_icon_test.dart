// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart'
    hide DownloadJob, Playlist, Track;
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/enums.dart' as enums;
import 'package:ember_audio/core/presentation/widgets/track_download_status_icon.dart';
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
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemoteBloc extends MockBloc<RemoteEvent, RemoteState>
    implements RemoteBloc {}

class _MockLibraryBloc extends MockBloc<LibraryEvent, LibraryState>
    implements LibraryBloc {}

class _MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

class _MockPlaylistBloc extends MockBloc<PlaylistEvent, PlaylistState>
    implements PlaylistBloc {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

class _MockLibraryRepository extends Mock implements LibraryRepository {}

class _MockPlaylistRepository extends Mock implements PlaylistRepository {}

DownloadJob _makeJob({
  String id = 'job_1',
  String serverId = 'srv_1',
  String remotePath = '/music/song.flac',
  DownloadStatus status = DownloadStatus.running,
  double progress = 0.5,
}) {
  final now = DateTime(2026, 1, 1);
  return DownloadJob(
    id: id,
    serverId: serverId,
    remotePath: remotePath,
    localPath: '/downloads/song.flac',
    status: status,
    progress: progress,
    retryCount: 0,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(pathProviderChannel, (MethodCall call) async {
        return '.';
      });

  group('findActiveDownloadForTrack', () {
    test('matches exact serverId and remotePath for running job', () {
      final result = findActiveDownloadForTrack(
        [_makeJob(status: DownloadStatus.running, progress: 0.42)],
        remoteDetails: ('srv_1', '/music/song.flac'),
      );

      expect(result, isNotNull);
      expect(result!.status, DownloadStatus.running);
      expect(result.progress, closeTo(0.42, 0.0001));
    });

    test('forces progress to 0.0 for queued job even if job has progress', () {
      final result = findActiveDownloadForTrack(
        [_makeJob(status: DownloadStatus.queued, progress: 0.35)],
        remoteDetails: ('srv_1', '/music/song.flac'),
      );

      expect(result, isNotNull);
      expect(result!.status, DownloadStatus.queued);
      expect(result.progress, 0.0);
    });

    test('matches canonical id:/item: remote keys across extensions', () {
      final subsonicResult = findActiveDownloadForTrack(
        [
          _makeJob(
            remotePath: 'id:42.mp3',
            status: DownloadStatus.running,
            progress: 0.7,
          ),
        ],
        remoteDetails: ('srv_1', 'id:42.flac'),
      );
      expect(subsonicResult?.status, DownloadStatus.running);
      expect(subsonicResult?.progress, closeTo(0.7, 0.0001));

      final plexResult = findActiveDownloadForTrack(
        [
          _makeJob(
            remotePath: 'item:99.mp3',
            status: DownloadStatus.queued,
            progress: 0.0,
          ),
        ],
        remoteDetails: ('srv_1', 'item:99'),
      );
      expect(plexResult?.status, DownloadStatus.queued);
    });

    test('does not strip extensions for regular filesystem paths', () {
      final result = findActiveDownloadForTrack(
        [_makeJob(remotePath: '/music/song.mp3', progress: 0.5)],
        remoteDetails: ('srv_1', '/music/song.flac'),
      );

      expect(result, isNull);
    });

    test('matches RSS jobs via explicit jobId or rss_ep_ trackId', () {
      final jobs = [
        _makeJob(
          id: 'rss_dl_ep_7',
          serverId: 'feed_1',
          remotePath: 'https://example.com/ep7.mp3',
          status: DownloadStatus.running,
          progress: 0.6,
        ),
      ];

      final byJobId = findActiveDownloadForTrack(jobs, jobId: 'rss_dl_ep_7');
      expect(byJobId?.status, DownloadStatus.running);
      expect(byJobId?.progress, closeTo(0.6, 0.0001));

      final byTrackId = findActiveDownloadForTrack(
        jobs,
        trackId: 'rss_ep_ep_7',
      );
      expect(byTrackId?.status, DownloadStatus.running);
      expect(byTrackId?.progress, closeTo(0.6, 0.0001));
    });

    test('prefers running over queued and ignores terminal statuses', () {
      final terminalOnly = findActiveDownloadForTrack(
        [
          _makeJob(id: 'j1', status: DownloadStatus.completed, progress: 1.0),
          _makeJob(id: 'j2', status: DownloadStatus.failed, progress: 0.2),
          _makeJob(id: 'j3', status: DownloadStatus.cancelled, progress: 0.1),
        ],
        remoteDetails: ('srv_1', '/music/song.flac'),
      );
      expect(terminalOnly, isNull);

      final mixed = findActiveDownloadForTrack(
        [
          _makeJob(id: 'j_q', status: DownloadStatus.queued, progress: 0.0),
          _makeJob(id: 'j_r', status: DownloadStatus.running, progress: 0.8),
        ],
        remoteDetails: ('srv_1', '/music/song.flac'),
      );
      expect(mixed?.status, DownloadStatus.running);
      expect(mixed?.progress, closeTo(0.8, 0.0001));
    });
  });

  group('TrackDownloadStatusIcon widget', () {
    late _MockRemoteBloc remoteBloc;

    setUp(() {
      remoteBloc = _MockRemoteBloc();
    });

    Widget wrapWithApp(Widget child, {bool provideRemoteBloc = true}) {
      final body = Scaffold(body: Center(child: child));
      return MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(enums.AppThemeScheme.ember),
        home: provideRemoteBloc
            ? BlocProvider<RemoteBloc>.value(value: remoteBloc, child: body)
            : body,
      );
    }

    testWidgets('shows cloud icon when remote track is not downloading', (
      tester,
    ) async {
      whenListen(
        remoteBloc,
        const Stream<RemoteState>.empty(),
        initialState: const RemoteState(),
      );

      await tester.pumpWidget(
        wrapWithApp(
          const TrackDownloadStatusIcon(
            isRemote: true,
            remoteDetails: ('srv_1', '/music/song.flac'),
          ),
        ),
      );

      expect(find.byIcon(Icons.cloud), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows cloud_off icon when offline and not downloading', (
      tester,
    ) async {
      whenListen(
        remoteBloc,
        const Stream<RemoteState>.empty(),
        initialState: const RemoteState(),
      );

      await tester.pumpWidget(
        wrapWithApp(
          const TrackDownloadStatusIcon(
            isRemote: true,
            isUnavailableOffline: true,
            remoteDetails: ('srv_1', '/music/song.flac'),
          ),
        ),
      );

      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows download_for_offline icon when track is local', (
      tester,
    ) async {
      whenListen(
        remoteBloc,
        const Stream<RemoteState>.empty(),
        initialState: const RemoteState(),
      );

      await tester.pumpWidget(
        wrapWithApp(const TrackDownloadStatusIcon(isRemote: false)),
      );

      expect(find.byIcon(Icons.download_for_offline), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows indeterminate spinner when track is queued', (
      tester,
    ) async {
      final state = RemoteState(
        jobs: [_makeJob(status: DownloadStatus.queued, progress: 0.0)],
      );
      whenListen(
        remoteBloc,
        const Stream<RemoteState>.empty(),
        initialState: state,
      );

      await tester.pumpWidget(
        wrapWithApp(
          const TrackDownloadStatusIcon(
            isRemote: true,
            remoteDetails: ('srv_1', '/music/song.flac'),
          ),
        ),
      );

      expect(find.byIcon(Icons.cloud), findsNothing);
      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(indicator.value, isNull);
      expect(find.byTooltip('Queued'), findsOneWidget);
    });

    testWidgets(
      'shows determinate spinner with current progress when running',
      (tester) async {
        final state = RemoteState(
          jobs: [_makeJob(status: DownloadStatus.running, progress: 0.45)],
        );
        whenListen(
          remoteBloc,
          const Stream<RemoteState>.empty(),
          initialState: state,
        );

        await tester.pumpWidget(
          wrapWithApp(
            const TrackDownloadStatusIcon(
              isRemote: true,
              remoteDetails: ('srv_1', '/music/song.flac'),
            ),
          ),
        );

        expect(find.byIcon(Icons.cloud), findsNothing);
        final indicator = tester.widget<CircularProgressIndicator>(
          find.byType(CircularProgressIndicator),
        );
        expect(indicator.value, closeTo(0.45, 0.0001));
        expect(find.byTooltip('45% · Downloading'), findsOneWidget);
      },
    );

    testWidgets('shows indeterminate spinner when running with 0.0 progress', (
      tester,
    ) async {
      final state = RemoteState(
        jobs: [_makeJob(status: DownloadStatus.running, progress: 0.0)],
      );
      whenListen(
        remoteBloc,
        const Stream<RemoteState>.empty(),
        initialState: state,
      );

      await tester.pumpWidget(
        wrapWithApp(
          const TrackDownloadStatusIcon(
            isRemote: true,
            remoteDetails: ('srv_1', '/music/song.flac'),
          ),
        ),
      );

      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(indicator.value, isNull);
    });

    testWidgets(
      'updates live across idle -> queued -> running -> completed transitions',
      (tester) async {
        final controller = StreamController<RemoteState>.broadcast(sync: true);
        addTearDown(controller.close);

        whenListen(
          remoteBloc,
          controller.stream,
          initialState: const RemoteState(),
        );

        await tester.pumpWidget(
          wrapWithApp(
            const TrackDownloadStatusIcon(
              isRemote: true,
              remoteDetails: ('srv_1', '/music/song.flac'),
            ),
          ),
        );
        expect(find.byIcon(Icons.cloud), findsOneWidget);

        controller.add(
          RemoteState(
            jobs: [_makeJob(status: DownloadStatus.queued, progress: 0.0)],
          ),
        );
        await tester.pump();
        expect(
          tester
              .widget<CircularProgressIndicator>(
                find.byType(CircularProgressIndicator),
              )
              .value,
          isNull,
        );

        controller.add(
          RemoteState(
            jobs: [_makeJob(status: DownloadStatus.running, progress: 0.3)],
          ),
        );
        await tester.pump();
        expect(
          tester
              .widget<CircularProgressIndicator>(
                find.byType(CircularProgressIndicator),
              )
              .value,
          closeTo(0.3, 0.0001),
        );

        controller.add(
          RemoteState(
            jobs: [_makeJob(status: DownloadStatus.running, progress: 0.85)],
          ),
        );
        await tester.pump();
        expect(
          tester
              .widget<CircularProgressIndicator>(
                find.byType(CircularProgressIndicator),
              )
              .value,
          closeTo(0.85, 0.0001),
        );

        controller.add(
          RemoteState(
            jobs: [_makeJob(status: DownloadStatus.completed, progress: 1.0)],
          ),
        );
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byIcon(Icons.cloud), findsOneWidget);
      },
    );

    testWidgets('falls back gracefully when RemoteBloc is not in context', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWithApp(
          const TrackDownloadStatusIcon(
            isRemote: true,
            remoteDetails: ('srv_1', '/music/song.flac'),
          ),
          provideRemoteBloc: false,
        ),
      );

      expect(find.byIcon(Icons.cloud), findsOneWidget);
    });
  });

  group('Track list integration', () {
    late AppDatabase db;
    late _MockLibraryRepository libraryRepository;
    late _MockPlaylistRepository playlistRepository;
    late _MockLibraryBloc libraryBloc;
    late _MockPlayerBloc playerBloc;
    late _MockPlaylistBloc playlistBloc;
    late _MockSettingsBloc settingsBloc;
    late _MockRemoteBloc remoteBloc;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      libraryRepository = _MockLibraryRepository();
      playlistRepository = _MockPlaylistRepository();
      libraryBloc = _MockLibraryBloc();
      playerBloc = _MockPlayerBloc();
      playlistBloc = _MockPlaylistBloc();
      settingsBloc = _MockSettingsBloc();
      remoteBloc = _MockRemoteBloc();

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

    final mixedTracks = [
      const TrackOverview(
        id: 't_running',
        title: 'Downloading Track',
        artist: 'Artist',
        album: 'Album',
        durationMs: 180000,
        format: 'flac',
        source: enums.TrackSource.remote,
        path: 'remote://srv_1/music/running.flac',
        remotePath: '/music/running.flac',
        trackNumber: 1,
      ),
      const TrackOverview(
        id: 't_queued',
        title: 'Queued Track',
        artist: 'Artist',
        album: 'Album',
        durationMs: 180000,
        format: 'flac',
        source: enums.TrackSource.remote,
        path: 'remote://srv_1/music/queued.flac',
        remotePath: '/music/queued.flac',
        trackNumber: 2,
      ),
      const TrackOverview(
        id: 't_idle',
        title: 'Idle Remote Track',
        artist: 'Artist',
        album: 'Album',
        durationMs: 180000,
        format: 'flac',
        source: enums.TrackSource.remote,
        path: 'remote://srv_1/music/idle.flac',
        remotePath: '/music/idle.flac',
        trackNumber: 3,
      ),
      const TrackOverview(
        id: 't_local',
        title: 'Local Track',
        artist: 'Artist',
        album: 'Album',
        durationMs: 180000,
        format: 'flac',
        source: enums.TrackSource.local,
        path: '/storage/local.flac',
        trackNumber: 4,
      ),
    ];

    final activeRemoteState = RemoteState(
      jobs: [
        _makeJob(
          id: 'j_running',
          remotePath: '/music/running.flac',
          status: DownloadStatus.running,
          progress: 0.62,
        ),
        _makeJob(
          id: 'j_queued',
          remotePath: '/music/queued.flac',
          status: DownloadStatus.queued,
          progress: 0.0,
        ),
      ],
    );

    testWidgets(
      'AlbumTracksPage shows determinate and indeterminate spinners for downloading and queued tracks',
      (tester) async {
        final tracksController =
            StreamController<List<TrackOverview>>.broadcast();
        addTearDown(tracksController.close);

        when(
          () => libraryRepository.watchTrackOverviewsForAlbum(any(), any()),
        ).thenAnswer((_) => tracksController.stream);

        whenListen(
          remoteBloc,
          const Stream<RemoteState>.empty(),
          initialState: activeRemoteState,
        );

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.light(enums.AppThemeScheme.ember),
            home: MultiBlocProvider(
              providers: [
                BlocProvider<SettingsBloc>.value(value: settingsBloc),
                BlocProvider<PlayerBloc>.value(value: playerBloc),
                BlocProvider<LibraryBloc>.value(value: libraryBloc),
                BlocProvider<RemoteBloc>.value(value: remoteBloc),
              ],
              child: const AlbumTracksPage(
                artistLabel: 'Artist',
                albumLabel: 'Album',
              ),
            ),
          ),
        );

        tracksController.add(mixedTracks);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final runningTile = find.ancestor(
          of: find.text('Downloading Track'),
          matching: find.byType(ListTile),
        );
        final runningSpinner = tester.widget<CircularProgressIndicator>(
          find.descendant(
            of: runningTile,
            matching: find.byType(CircularProgressIndicator),
          ),
        );
        expect(runningSpinner.value, closeTo(0.62, 0.0001));

        final queuedTile = find.ancestor(
          of: find.text('Queued Track'),
          matching: find.byType(ListTile),
        );
        final queuedSpinner = tester.widget<CircularProgressIndicator>(
          find.descendant(
            of: queuedTile,
            matching: find.byType(CircularProgressIndicator),
          ),
        );
        expect(queuedSpinner.value, isNull);

        final idleTile = find.ancestor(
          of: find.text('Idle Remote Track'),
          matching: find.byType(ListTile),
        );
        expect(
          find.descendant(of: idleTile, matching: find.byIcon(Icons.cloud)),
          findsOneWidget,
        );

        final localTile = find.ancestor(
          of: find.text('Local Track'),
          matching: find.byType(ListTile),
        );
        expect(
          find.descendant(
            of: localTile,
            matching: find.byIcon(Icons.download_for_offline),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'PlaylistDetailPage shows determinate and indeterminate spinners for downloading and queued tracks',
      (tester) async {
        final playlist = Playlist(
          id: 'pl_1',
          name: 'Test Playlist',
          trackCount: mixedTracks.length,
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
        );

        whenListen(
          playlistBloc,
          const Stream<PlaylistState>.empty(),
          initialState: PlaylistState(
            playlists: [playlist],
            selectedPlaylistId: 'pl_1',
            selectedTrackOverviews: mixedTracks,
          ),
        );
        whenListen(
          remoteBloc,
          const Stream<RemoteState>.empty(),
          initialState: activeRemoteState,
        );

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.light(enums.AppThemeScheme.ember),
            home: MultiBlocProvider(
              providers: [
                BlocProvider<SettingsBloc>.value(value: settingsBloc),
                BlocProvider<PlayerBloc>.value(value: playerBloc),
                BlocProvider<LibraryBloc>.value(value: libraryBloc),
                BlocProvider<PlaylistBloc>.value(value: playlistBloc),
                BlocProvider<RemoteBloc>.value(value: remoteBloc),
              ],
              child: PlaylistDetailPage(playlist: playlist),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final runningTile = find.ancestor(
          of: find.text('Downloading Track'),
          matching: find.byType(ListTile),
        );
        final runningSpinner = tester.widget<CircularProgressIndicator>(
          find.descendant(
            of: runningTile,
            matching: find.byType(CircularProgressIndicator),
          ),
        );
        expect(runningSpinner.value, closeTo(0.62, 0.0001));

        final queuedTile = find.ancestor(
          of: find.text('Queued Track'),
          matching: find.byType(ListTile),
        );
        final queuedSpinner = tester.widget<CircularProgressIndicator>(
          find.descendant(
            of: queuedTile,
            matching: find.byType(CircularProgressIndicator),
          ),
        );
        expect(queuedSpinner.value, isNull);

        final idleTile = find.ancestor(
          of: find.text('Idle Remote Track'),
          matching: find.byType(ListTile),
        );
        expect(
          find.descendant(of: idleTile, matching: find.byIcon(Icons.cloud)),
          findsOneWidget,
        );

        final localTile = find.ancestor(
          of: find.text('Local Track'),
          matching: find.byType(ListTile),
        );
        expect(
          find.descendant(
            of: localTile,
            matching: find.byIcon(Icons.download_for_offline),
          ),
          findsOneWidget,
        );
      },
    );
  });
}
