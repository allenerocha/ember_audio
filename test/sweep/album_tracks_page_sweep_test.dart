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
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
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
import 'package:locale_sweep/locale_sweep.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockLibraryBloc extends MockBloc<LibraryEvent, LibraryState>
    implements LibraryBloc {}

class MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

class MockRemoteBloc extends MockBloc<RemoteEvent, RemoteState>
    implements RemoteBloc {}

class MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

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
  late MockRemoteBloc remoteBloc;
  late MockSettingsBloc settingsBloc;
  late StreamController<List<TrackOverview>> tracksController;

  const sampleAlbum = 'Drive Soundtrack (Original Motion Picture Soundtrack)';
  const sampleArtist = 'Various Artists';

  final trackOverviews = [
    const TrackOverview(
      id: 't1',
      title: 'Nightcall (Drive OST)',
      artist: 'Kavinsky',
      album: sampleAlbum,
      durationMs: 240000,
      format: 'flac',
      trackNumber: 1,
      discNumber: 1,
    ),
    const TrackOverview(
      id: 't2',
      title: 'Under Your Spell',
      artist: 'Desire',
      album: sampleAlbum,
      durationMs: 232000,
      format: 'mp3',
      trackNumber: 2,
      discNumber: 1,
    ),
    const TrackOverview(
      id: 't3',
      title: 'A Real Hero',
      artist: 'College & Electric Youth',
      album: sampleAlbum,
      durationMs: 267000,
      format: 'aac',
      trackNumber: 3,
      discNumber: 1,
    ),
  ];

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final showcase = ShowcaseService();
    showcase.setPreferencesForTesting(prefs);
    await showcase.markSeen(AppShowcaseKeys.albumTracks);

    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    getIt.registerSingleton<ShowcaseService>(showcase);
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    libraryRepository = MockLibraryRepository();
    libraryBloc = MockLibraryBloc();
    playerBloc = MockPlayerBloc();
    remoteBloc = MockRemoteBloc();
    settingsBloc = MockSettingsBloc();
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
    ).thenAnswer((_) => Stream.value(trackOverviews));

    when(
      () => libraryRepository.getTracksByIds(any()),
    ).thenAnswer((_) async => const Success(<Track>[]));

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
    await tracksController.close();
    await db.close();
    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
  });

  Widget wrapInOverlay(Widget child) {
    return ScaffoldMessenger(
      child: Overlay(
        initialEntries: [
          OverlayEntry(builder: (context) => Material(child: child)),
        ],
      ),
    );
  }

  group('AlbumTracksPage', () {
    sweepTest(
      'album_tracks_page_populated',
      builder: () => MultiBlocProvider(
        providers: [
          BlocProvider<LibraryBloc>.value(value: libraryBloc),
          BlocProvider<PlayerBloc>.value(value: playerBloc),
          BlocProvider<RemoteBloc>.value(value: remoteBloc),
          BlocProvider<SettingsBloc>.value(value: settingsBloc),
        ],
        child: wrapInOverlay(
          const AlbumTracksPage(
            artistLabel: sampleArtist,
            albumLabel: sampleAlbum,
            year: '2011',
          ),
        ),
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      locales: ['en', 'de', 'es', 'fr', 'ja', 'ko', 'ru', 'zh'],
      textScales: [1.0, 1.5, 2.0],
      viewports: [ViewportPreset.phone, ViewportPreset.tablet],
      darkMode: true,
      compareScreenshots: false,
      captureScreenshots: false,
      arbDir: 'lib/l10n',
      // Dynamic user media metadata (track titles, artist names, album title)
      // intentionally truncates with ellipsis in single-line list rows.
      ignoreTruncation: [
        TruncationIgnores.byText(
          RegExp(
            r'^(A Real Hero|College & Electric Youth|Desire|Drive Soundtrack.*|Kavinsky|Nightcall \(Drive OST\)|Under Your Spell)$',
          ),
        ),
      ],
    );
  });
}
