// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart'
    hide Track, Playlist;
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/enums.dart' as enums;
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/pages/library_page.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_bloc.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_event.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_state.dart';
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

  final sampleArtistOverviews = [
    const ArtistOverview(
      id: 'a1',
      name: 'Daft Punk',
      albumCount: 4,
      trackCount: 48,
    ),
    const ArtistOverview(
      id: 'a2',
      name: 'Kavinsky',
      albumCount: 2,
      trackCount: 24,
    ),
    const ArtistOverview(
      id: 'a3',
      name: 'The Midnight',
      albumCount: 5,
      trackCount: 52,
    ),
  ];

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final showcase = ShowcaseService();
    showcase.setPreferencesForTesting(prefs);
    await showcase.markSeen(AppShowcaseKeys.library);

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
      libraryBloc,
      const Stream<LibraryState>.empty(),
      initialState: LibraryState(
        artistOverviews: sampleArtistOverviews,
        isLoading: false,
      ),
    );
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

  Widget wrapInOverlay(Widget child) {
    return ScaffoldMessenger(
      child: Overlay(
        initialEntries: [
          OverlayEntry(builder: (context) => Material(child: child)),
        ],
      ),
    );
  }

  group('LibraryPage', () {
    sweepTest(
      'library_page_tabs_and_artists',
      builder: () => MultiBlocProvider(
        providers: [
          BlocProvider<LibraryBloc>.value(value: libraryBloc),
          BlocProvider<PlayerBloc>.value(value: playerBloc),
          BlocProvider<SettingsBloc>.value(value: settingsBloc),
          BlocProvider<PlaylistBloc>.value(value: playlistBloc),
          BlocProvider<RssFeedBloc>.value(value: rssFeedBloc),
          BlocProvider<MixtapeBloc>.value(value: mixtapeBloc),
        ],
        child: wrapInOverlay(const LibraryPage()),
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      locales: ['en', 'de', 'es', 'fr', 'ja', 'ko', 'ru', 'zh'],
      textScales: [1.0, 1.5, 2.0],
      viewports: [ViewportPreset.phone, ViewportPreset.tablet],
      darkMode: true,
      compareScreenshots: false,
      captureScreenshots: false,
      arbDir: 'lib/l10n',
    );
  });
}
