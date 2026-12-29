// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart' hide Track;
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/enums.dart' as enums;
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/library/data/repositories/library_repository_impl.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/pages/album_tracks_page.dart';
import 'package:ember_audio/features/library/presentation/pages/artist_albums_page.dart';
import 'package:ember_audio/features/library/presentation/pages/library_page.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/data/mood_playlist_service.dart';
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
import 'package:shared_preferences/shared_preferences.dart';

class MockArtworkThumbnailService extends Mock
    implements ArtworkThumbnailService {}

class MockTrackTagRepository extends Mock implements TrackTagRepository {}

class MockMoodPlaylistService extends Mock implements MoodPlaylistService {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final showcase = ShowcaseService();
    showcase.setPreferencesForTesting(prefs);
    await showcase.markSeen(AppShowcaseKeys.library);
    await showcase.markSeen(AppShowcaseKeys.artistAlbums);
    await showcase.markSeen(AppShowcaseKeys.albumTracks);

    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    getIt.registerSingleton<ShowcaseService>(showcase);
  });

  group('LibraryRepository & LibraryBloc downloadedOnly', () {
    late AppDatabase db;
    late LibraryRepositoryImpl repository;
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('library_dl_filter_');

      const channel = MethodChannel('plugins.flutter.io/path_provider');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
            return tempDir.path;
          });

      db = AppDatabase(NativeDatabase.memory());
      repository = LibraryRepositoryImpl(
        db,
        MockArtworkThumbnailService(),
        MockTrackTagRepository(),
        MockMoodPlaylistService(),
      );

      if (getIt.isRegistered<AppDatabase>()) {
        getIt.unregister<AppDatabase>();
      }
      if (getIt.isRegistered<LibraryRepository>()) {
        getIt.unregister<LibraryRepository>();
      }
      getIt.registerSingleton<AppDatabase>(db);
      getIt.registerSingleton<LibraryRepository>(repository);

      final now = DateTime.now().millisecondsSinceEpoch;

      await db
          .into(db.artists)
          .insert(
            ArtistsCompanion.insert(id: 'artist_mixed', name: 'Mixed Artist'),
          );
      await db
          .into(db.artists)
          .insert(
            ArtistsCompanion.insert(
              id: 'artist_remote',
              name: 'Remote Only Artist',
            ),
          );

      await db
          .into(db.albums)
          .insert(
            AlbumsCompanion.insert(
              id: 'album_downloaded',
              title: 'Downloaded Album',
              artistId: const Value('artist_mixed'),
            ),
          );
      await db
          .into(db.albums)
          .insert(
            AlbumsCompanion.insert(
              id: 'album_streaming',
              title: 'Streaming Album',
              artistId: const Value('artist_mixed'),
            ),
          );
      await db
          .into(db.albums)
          .insert(
            AlbumsCompanion.insert(
              id: 'album_remote_only',
              title: 'Remote Only Album',
              artistId: const Value('artist_remote'),
            ),
          );

      // Pure local track on album_downloaded
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_local',
              path: '${tempDir.path}/local.flac',
              title: 'Local Track',
              format: 'flac',
              source: TrackSource.local,
              createdAtMs: now,
              artistId: const Value('artist_mixed'),
              albumId: const Value('album_downloaded'),
              durationMs: const Value(180000),
              trackNumber: const Value(1),
              discNumber: const Value(1),
            ),
          );
      // Downloaded remote track on album_downloaded
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_dl_remote',
              path: '${tempDir.path}/dl_remote.flac',
              remotePath: const Value('id:10'),
              title: 'Downloaded Remote Track',
              format: 'flac',
              source: TrackSource.local,
              createdAtMs: now,
              artistId: const Value('artist_mixed'),
              albumId: const Value('album_downloaded'),
              durationMs: const Value(190000),
              trackNumber: const Value(2),
              discNumber: const Value(1),
            ),
          );
      // Undownloaded remote track on album_downloaded
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_stream_same_album',
              path: 'remote://srv1/id:15',
              remotePath: const Value('id:15'),
              title: 'Streaming Track Same Album',
              format: 'flac',
              source: TrackSource.remote,
              createdAtMs: now,
              artistId: const Value('artist_mixed'),
              albumId: const Value('album_downloaded'),
              durationMs: const Value(200000),
              trackNumber: const Value(3),
              discNumber: const Value(1),
            ),
          );
      // Undownloaded remote track on album_streaming
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_stream_other_album',
              path: 'remote://srv1/id:20',
              remotePath: const Value('id:20'),
              title: 'Streaming Track Other Album',
              format: 'flac',
              source: TrackSource.remote,
              createdAtMs: now,
              artistId: const Value('artist_mixed'),
              albumId: const Value('album_streaming'),
              durationMs: const Value(210000),
              trackNumber: const Value(1),
              discNumber: const Value(1),
            ),
          );
      // Undownloaded remote track on remote-only artist
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_remote_only',
              path: 'remote://srv1/id:30',
              remotePath: const Value('id:30'),
              title: 'Remote Only Track',
              format: 'mp3',
              source: TrackSource.remote,
              createdAtMs: now,
              artistId: const Value('artist_remote'),
              albumId: const Value('album_remote_only'),
              durationMs: const Value(220000),
              trackNumber: const Value(1),
              discNumber: const Value(1),
            ),
          );

      await File('${tempDir.path}/local.flac').writeAsBytes(const [0]);
      await File('${tempDir.path}/dl_remote.flac').writeAsBytes(const [0]);
    });

    tearDown(() async {
      await db.close();
      if (getIt.isRegistered<AppDatabase>()) {
        getIt.unregister<AppDatabase>();
      }
      if (getIt.isRegistered<LibraryRepository>()) {
        getIt.unregister<LibraryRepository>();
      }
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'getArtistOverviews filters out non-downloaded tracks and adjusts counts',
      () async {
        final allRes = await repository.getArtistOverviews();
        final all = (allRes as Success<List<ArtistOverview>>).value;
        expect(all.map((a) => a.name), ['Mixed Artist', 'Remote Only Artist']);
        expect(all.first.albumCount, 2);
        expect(all.first.trackCount, 4);

        final dlRes = await repository.getArtistOverviews(downloadedOnly: true);
        final dl = (dlRes as Success<List<ArtistOverview>>).value;
        expect(dl.map((a) => a.name), ['Mixed Artist']);
        expect(dl.first.albumCount, 1);
        expect(dl.first.trackCount, 2);

        final albumArtistRes = await repository.getArtistOverviews(
          groupBy: enums.LibraryGroupingMode.albumArtist,
          downloadedOnly: true,
        );
        final albumArtists =
            (albumArtistRes as Success<List<ArtistOverview>>).value;
        expect(albumArtists.map((a) => a.name), ['Mixed Artist']);
        expect(albumArtists.first.albumCount, 1);
        expect(albumArtists.first.trackCount, 2);
      },
    );

    test(
      'getAlbumOverviews and getAlbumOverviewsForArtist filter non-downloaded tracks',
      () async {
        final allAlbums =
            (await repository.getAlbumOverviews()
                    as Success<List<AlbumOverview>>)
                .value;
        expect(allAlbums.length, 3);

        final dlAlbums =
            (await repository.getAlbumOverviews(downloadedOnly: true)
                    as Success<List<AlbumOverview>>)
                .value;
        expect(dlAlbums.map((a) => a.title), ['Downloaded Album']);
        expect(dlAlbums.first.trackCount, 2);

        final artistDlAlbums =
            (await repository.getAlbumOverviewsForArtist(
                      'artist_mixed',
                      downloadedOnly: true,
                    )
                    as Success<List<AlbumOverview>>)
                .value;
        expect(artistDlAlbums.map((a) => a.title), ['Downloaded Album']);
        expect(artistDlAlbums.first.trackCount, 2);
      },
    );

    test(
      'toggling LibraryDownloadedOnlyChanged reactively filters artist and album overviews',
      () async {
        final bloc = LibraryBloc(repository);
        addTearDown(bloc.close);

        bloc.add(const LibraryStarted());
        await bloc.stream.firstWhere(
          (s) => !s.isLoading && s.artistOverviews.length == 2,
        );

        expect(bloc.state.downloadedOnly, isFalse);
        expect(bloc.state.albumOverviews.length, 3);

        bloc.add(const LibraryDownloadedOnlyChanged(true));
        final filteredState = await bloc.stream.firstWhere(
          (s) => s.downloadedOnly && s.artistOverviews.length == 1,
        );
        expect(filteredState.artistOverviews.single.name, 'Mixed Artist');
        expect(filteredState.artistOverviews.single.trackCount, 2);
        expect(filteredState.albumOverviews.single.title, 'Downloaded Album');

        bloc.add(const LibraryDownloadedOnlyChanged(false));
        final restoredState = await bloc.stream.firstWhere(
          (s) => !s.downloadedOnly && s.artistOverviews.length == 2,
        );
        expect(restoredState.albumOverviews.length, 3);
      },
    );
  });

  group('Library UI filter & clear button', () {
    late AppDatabase db;
    late MockLibraryRepository mockRepo;
    late MockPlayerBloc playerBloc;
    late MockSettingsBloc settingsBloc;
    late MockPlaylistBloc playlistBloc;
    late MockRssFeedBloc rssFeedBloc;
    late MockMixtapeBloc mixtapeBloc;
    late MockRemoteBloc remoteBloc;

    setUp(() {
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
            return '.';
          });

      db = AppDatabase(NativeDatabase.memory());
      mockRepo = MockLibraryRepository();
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
      getIt.registerSingleton<LibraryRepository>(mockRepo);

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
        initialState: const SettingsState(
          settings: PlayerSettingsEntity.defaults,
          isLoading: false,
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

    void stubOverviewStreams({
      List<ArtistOverview> allArtists = const [
        ArtistOverview(
          id: 'artist_mixed',
          name: 'Mixed Artist',
          albumCount: 2,
          trackCount: 4,
        ),
        ArtistOverview(
          id: 'artist_remote',
          name: 'Remote Only Artist',
          albumCount: 1,
          trackCount: 1,
        ),
      ],
      List<ArtistOverview> downloadedArtists = const [
        ArtistOverview(
          id: 'artist_mixed',
          name: 'Mixed Artist',
          albumCount: 1,
          trackCount: 2,
        ),
      ],
      List<AlbumOverview> allAlbums = const [
        AlbumOverview(
          id: 'album_downloaded',
          title: 'Downloaded Album',
          artistName: 'Mixed Artist',
          artistId: 'artist_mixed',
          trackCount: 3,
        ),
        AlbumOverview(
          id: 'album_streaming',
          title: 'Streaming Album',
          artistName: 'Mixed Artist',
          artistId: 'artist_mixed',
          trackCount: 1,
        ),
      ],
      List<AlbumOverview> downloadedAlbums = const [
        AlbumOverview(
          id: 'album_downloaded',
          title: 'Downloaded Album',
          artistName: 'Mixed Artist',
          artistId: 'artist_mixed',
          trackCount: 2,
        ),
      ],
    }) {
      when(
        () => mockRepo.watchArtistOverviews(downloadedOnly: false),
      ).thenAnswer((_) => Stream.value(allArtists));
      when(
        () => mockRepo.watchArtistOverviews(downloadedOnly: true),
      ).thenAnswer((_) => Stream.value(downloadedArtists));
      when(
        () => mockRepo.watchAlbumOverviews(downloadedOnly: false),
      ).thenAnswer((_) => Stream.value(allAlbums));
      when(
        () => mockRepo.watchAlbumOverviews(downloadedOnly: true),
      ).thenAnswer((_) => Stream.value(downloadedAlbums));
    }

    Widget wrapApp(Widget home, {required LibraryBloc libraryBloc}) {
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
          child: home,
        ),
      );
    }

    testWidgets(
      'LibraryPage clearing search text with X removes text from TextField and restores list',
      (tester) async {
        stubOverviewStreams();
        final bloc = LibraryBloc(mockRepo)..add(const LibraryStarted());

        await tester.pumpWidget(
          wrapApp(const LibraryPage(), libraryBloc: bloc),
        );
        await tester.pumpAndSettle();

        expect(find.text('Mixed Artist'), findsOneWidget);
        expect(find.text('Remote Only Artist'), findsOneWidget);

        // Open filter bar
        await tester.tap(find.byIcon(Icons.filter_alt));
        await tester.pumpAndSettle();

        // Enter text into the filter TextField
        final textFieldFinder = find.byType(TextField);
        await tester.enterText(textFieldFinder, 'Mixed');
        await tester.pumpAndSettle();

        expect(find.text('Mixed Artist'), findsOneWidget);
        expect(find.text('Remote Only Artist'), findsNothing);
        expect(
          tester.widget<TextField>(textFieldFinder).controller?.text,
          'Mixed',
        );

        // Tap the clear ("x") button
        await tester.tap(find.byIcon(Icons.clear));
        await tester.pumpAndSettle();

        // Both the TextField contents and the list filter must be cleared
        expect(
          tester.widget<TextField>(textFieldFinder).controller?.text,
          isEmpty,
        );
        expect(find.byIcon(Icons.clear), findsNothing);
        expect(find.text('Mixed Artist'), findsOneWidget);
        expect(find.text('Remote Only Artist'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await tester.runAsync(bloc.close);
      },
    );

    testWidgets(
      'LibraryPage toggling Downloaded filter chip hides non-downloaded artists and updates counts',
      (tester) async {
        stubOverviewStreams();
        final bloc = LibraryBloc(mockRepo)..add(const LibraryStarted());

        await tester.pumpWidget(
          wrapApp(const LibraryPage(), libraryBloc: bloc),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.filter_alt));
        await tester.pumpAndSettle();

        final chipFinder = find.byKey(
          const Key('library_downloaded_filter_chip'),
        );
        expect(chipFinder, findsOneWidget);
        expect(tester.widget<FilterChip>(chipFinder).selected, isFalse);

        // Toggle Downloaded filter ON
        await tester.tap(chipFinder);
        await tester.pumpAndSettle();

        expect(tester.widget<FilterChip>(chipFinder).selected, isTrue);
        expect(find.text('Mixed Artist'), findsOneWidget);
        expect(find.text('Remote Only Artist'), findsNothing);
        expect(find.text('1 album · 2 songs'), findsOneWidget);

        // Toggle Downloaded filter OFF
        await tester.tap(chipFinder);
        await tester.pumpAndSettle();

        expect(tester.widget<FilterChip>(chipFinder).selected, isFalse);
        expect(find.text('Remote Only Artist'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await tester.runAsync(bloc.close);
      },
    );

    testWidgets(
      'LibraryPage keeps filter chip accessible when downloadedOnly produces 0 results',
      (tester) async {
        stubOverviewStreams(
          downloadedArtists: const [],
          downloadedAlbums: const [],
        );
        final bloc = LibraryBloc(mockRepo)..add(const LibraryStarted());

        await tester.pumpWidget(
          wrapApp(const LibraryPage(), libraryBloc: bloc),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.filter_alt));
        await tester.pumpAndSettle();

        final chipFinder = find.byKey(
          const Key('library_downloaded_filter_chip'),
        );
        await tester.tap(chipFinder);
        await tester.pumpAndSettle();

        // Filter chip must still be shown so the user can turn it off
        expect(chipFinder, findsOneWidget);
        expect(find.text('No artists match your filter'), findsOneWidget);
        expect(find.text('Import Files'), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await tester.runAsync(bloc.close);
      },
    );

    testWidgets(
      'LibraryPage does not flash emptyLibrary message when toggling Downloaded filter off with 0 downloaded tracks',
      (tester) async {
        final remoteArtists = const [
          ArtistOverview(
            id: 'artist_remote',
            name: 'Remote Only Artist',
            albumCount: 1,
            trackCount: 3,
          ),
        ];
        final remoteAlbums = const [
          AlbumOverview(
            id: 'album_remote',
            title: 'Remote Album',
            artistName: 'Remote Only Artist',
            artistId: 'artist_remote',
            trackCount: 3,
          ),
        ];

        var unfilteredCalls = 0;
        final delayedArtistsController =
            StreamController<List<ArtistOverview>>();
        final delayedAlbumsController = StreamController<List<AlbumOverview>>();
        addTearDown(delayedArtistsController.close);
        addTearDown(delayedAlbumsController.close);

        when(
          () => mockRepo.watchArtistOverviews(downloadedOnly: false),
        ).thenAnswer((_) {
          unfilteredCalls++;
          if (unfilteredCalls == 1) {
            return Stream.value(remoteArtists);
          }
          return delayedArtistsController.stream;
        });
        when(
          () => mockRepo.watchAlbumOverviews(downloadedOnly: false),
        ).thenAnswer((_) {
          if (unfilteredCalls == 1) {
            return Stream.value(remoteAlbums);
          }
          return delayedAlbumsController.stream;
        });
        when(
          () => mockRepo.watchArtistOverviews(downloadedOnly: true),
        ).thenAnswer((_) => Stream.value(const []));
        when(
          () => mockRepo.watchAlbumOverviews(downloadedOnly: true),
        ).thenAnswer((_) => Stream.value(const []));

        final bloc = LibraryBloc(mockRepo)..add(const LibraryStarted());

        await tester.pumpWidget(
          wrapApp(const LibraryPage(), libraryBloc: bloc),
        );
        await tester.pumpAndSettle();
        expect(find.text('Remote Only Artist'), findsOneWidget);

        // Open filter bar and toggle Downloaded ON (0 downloaded tracks)
        await tester.tap(find.byIcon(Icons.filter_alt));
        await tester.pumpAndSettle();

        final chipFinder = find.byKey(
          const Key('library_downloaded_filter_chip'),
        );
        await tester.tap(chipFinder);
        await tester.pumpAndSettle();
        expect(find.text('No artists match your filter'), findsOneWidget);

        // Toggle Downloaded OFF while unfiltered query is still in flight
        await tester.tap(chipFinder);
        await tester.pump();

        // Must NOT flash the empty library / Import Files view while loading
        expect(
          find.text(
            'No tracks yet. Import media or download from remote server.',
          ),
          findsNothing,
        );
        expect(find.text('Import Files'), findsNothing);
        expect(chipFinder, findsOneWidget);
        expect(tester.widget<FilterChip>(chipFinder).selected, isFalse);

        // Once the unfiltered query emits, remote artists appear
        delayedArtistsController.add(remoteArtists);
        delayedAlbumsController.add(remoteAlbums);
        await tester.pumpAndSettle();
        expect(find.text('Remote Only Artist'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await tester.runAsync(bloc.close);
      },
    );

    testWidgets(
      'ArtistAlbumsPage clears search TextField with X and filters downloaded albums',
      (tester) async {
        final allAlbums = const [
          AlbumOverview(
            id: 'album_downloaded',
            title: 'Downloaded Album',
            artistName: 'Mixed Artist',
            artistId: 'artist_mixed',
            trackCount: 3,
          ),
          AlbumOverview(
            id: 'album_streaming',
            title: 'Streaming Album',
            artistName: 'Mixed Artist',
            artistId: 'artist_mixed',
            trackCount: 1,
          ),
        ];
        final downloadedAlbums = const [
          AlbumOverview(
            id: 'album_downloaded',
            title: 'Downloaded Album',
            artistName: 'Mixed Artist',
            artistId: 'artist_mixed',
            trackCount: 2,
          ),
        ];
        when(() => mockRepo.watchTracksForArtist('artist_mixed')).thenAnswer(
          (_) => Stream.value([
            Track(
              id: 't1',
              path: '/docs/local.flac',
              title: 'Local Track',
              artist: 'Mixed Artist',
              album: 'Downloaded Album',
              durationMs: 180000,
              format: 'flac',
              source: enums.TrackSource.local,
              createdAt: DateTime.utc(2026),
            ),
            Track(
              id: 't2',
              path: 'remote://srv/id:20',
              remotePath: 'id:20',
              title: 'Streaming Track',
              artist: 'Mixed Artist',
              album: 'Streaming Album',
              durationMs: 200000,
              format: 'flac',
              source: enums.TrackSource.remote,
              createdAt: DateTime.utc(2026),
            ),
          ]),
        );
        when(
          () => mockRepo.watchAlbumOverviewsForArtist('artist_mixed'),
        ).thenAnswer((_) => Stream.value(allAlbums));
        when(
          () => mockRepo.watchAlbumOverviewsForArtist(
            'artist_mixed',
            downloadedOnly: true,
          ),
        ).thenAnswer((_) => Stream.value(downloadedAlbums));
        when(
          () => mockRepo.watchAppearsOnAlbumOverviewsForArtist('artist_mixed'),
        ).thenAnswer((_) => Stream.value(const []));
        when(
          () => mockRepo.watchAppearsOnAlbumOverviewsForArtist(
            'artist_mixed',
            downloadedOnly: true,
          ),
        ).thenAnswer((_) => Stream.value(const []));

        final bloc = LibraryBloc(mockRepo);
        addTearDown(bloc.close);

        await tester.pumpWidget(
          wrapApp(
            const ArtistAlbumsPage(
              artistLabel: 'Mixed Artist',
              artistId: 'artist_mixed',
            ),
            libraryBloc: bloc,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Downloaded Album'), findsOneWidget);
        expect(find.text('Streaming Album'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.filter_alt));
        await tester.pumpAndSettle();

        final textFieldFinder = find.byType(TextField);
        await tester.enterText(textFieldFinder, 'Streaming');
        await tester.pumpAndSettle();
        expect(find.text('Downloaded Album'), findsNothing);
        expect(find.text('Streaming Album'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.clear));
        await tester.pumpAndSettle();
        expect(
          tester.widget<TextField>(textFieldFinder).controller?.text,
          isEmpty,
        );
        expect(find.text('Downloaded Album'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('artist_albums_downloaded_filter_chip')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Downloaded Album'), findsOneWidget);
        expect(find.text('Streaming Album'), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 50));
      },
    );

    testWidgets(
      'AlbumTracksPage clears search TextField with X and hides undownloaded tracks when downloadedOnly is enabled',
      (tester) async {
        when(
          () => mockRepo.watchAlbumFavorite(any()),
        ).thenAnswer((_) => Stream.value(false));
        when(
          () => mockRepo.watchTrackOverviewsForAlbum(
            'artist_mixed',
            'album_downloaded',
          ),
        ).thenAnswer(
          (_) => Stream.value(const [
            TrackOverview(
              id: 't1',
              title: 'Local Track',
              artist: 'Mixed Artist',
              album: 'Downloaded Album',
              durationMs: 180000,
              format: 'flac',
              source: enums.TrackSource.local,
              path: '/docs/local.flac',
              trackNumber: 1,
              discNumber: 1,
            ),
            TrackOverview(
              id: 't2',
              title: 'Downloaded Remote Track',
              artist: 'Mixed Artist',
              album: 'Downloaded Album',
              durationMs: 190000,
              format: 'flac',
              source: enums.TrackSource.local,
              path: '/docs/dl_remote.flac',
              remotePath: 'id:10',
              trackNumber: 2,
              discNumber: 1,
            ),
            TrackOverview(
              id: 't3',
              title: 'Streaming Track Same Album',
              artist: 'Mixed Artist',
              album: 'Downloaded Album',
              durationMs: 200000,
              format: 'flac',
              source: enums.TrackSource.remote,
              path: 'remote://srv1/id:15',
              remotePath: 'id:15',
              trackNumber: 3,
              discNumber: 1,
            ),
          ]),
        );

        final bloc = LibraryBloc(mockRepo);
        addTearDown(bloc.close);

        await tester.pumpWidget(
          wrapApp(
            const AlbumTracksPage(
              artistLabel: 'Mixed Artist',
              albumLabel: 'Downloaded Album',
              artistId: 'artist_mixed',
              albumId: 'album_downloaded',
              downloadedOnly: true,
            ),
            libraryBloc: bloc,
          ),
        );
        await tester.pumpAndSettle();

        // Only downloaded tracks visible initially because downloadedOnly=true
        expect(find.text('Local Track'), findsOneWidget);
        expect(find.text('Downloaded Remote Track'), findsOneWidget);
        expect(find.text('Streaming Track Same Album'), findsNothing);

        // Open filters and verify Downloaded chip is selected
        await tester.tap(find.byIcon(Icons.filter_alt));
        await tester.pumpAndSettle();

        final chipFinder = find.byKey(
          const Key('album_tracks_downloaded_filter_chip'),
        );
        expect(tester.widget<FilterChip>(chipFinder).selected, isTrue);

        // Turn off Downloaded filter to reveal streaming track
        await tester.tap(chipFinder);
        await tester.pumpAndSettle();
        expect(find.text('Streaming Track Same Album'), findsOneWidget);

        // Test search TextField clear button
        final textFieldFinder = find.byType(TextField);
        await tester.enterText(textFieldFinder, 'Local');
        await tester.pumpAndSettle();
        expect(find.text('Local Track'), findsOneWidget);
        expect(find.text('Streaming Track Same Album'), findsNothing);

        await tester.tap(find.byIcon(Icons.clear));
        await tester.pumpAndSettle();
        expect(
          tester.widget<TextField>(textFieldFinder).controller?.text,
          isEmpty,
        );
        expect(find.text('Streaming Track Same Album'), findsOneWidget);
      },
    );
  });
}
