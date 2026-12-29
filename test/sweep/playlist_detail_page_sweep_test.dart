// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/failure.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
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
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locale_sweep/locale_sweep.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    description: 'Best retro electronic beats for nighttime drives',
    trackCount: 3,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 2),
  );

  final trackOverviews = [
    const TrackOverview(
      id: 't1',
      title: 'Nightcall (Drive OST)',
      artist: 'Kavinsky',
      album: 'Drive Soundtrack',
      durationMs: 240000,
      format: 'flac',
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
      format: 'aac',
    ),
  ];

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final showcase = ShowcaseService();
    showcase.setPreferencesForTesting(prefs);
    await showcase.markSeen(AppShowcaseKeys.playlistDetail);

    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    getIt.registerSingleton<ShowcaseService>(showcase);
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
    whenListen(
      settingsBloc,
      const Stream<SettingsState>.empty(),
      initialState: const SettingsState(
        settings: PlayerSettingsEntity.defaults,
        isLoading: false,
      ),
    );

    when(
      () => libraryRepository.getTracksByIds(any()),
    ).thenAnswer((_) async => const Success(<Track>[]));
    when(
      () => libraryRepository.getTrackById(any()),
    ).thenAnswer((_) async => const ErrorResult(NotFoundFailure('Not found')));
  });

  tearDown(() {
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    if (getIt.isRegistered<PlaylistRepository>()) {
      getIt.unregister<PlaylistRepository>();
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

  group('PlaylistDetailPage', () {
    sweepTest(
      'playlist_detail_page_populated',
      builder: () => MultiBlocProvider(
        providers: [
          BlocProvider<LibraryBloc>.value(value: libraryBloc),
          BlocProvider<PlaylistBloc>.value(value: playlistBloc),
          BlocProvider<RemoteBloc>.value(value: remoteBloc),
          BlocProvider<PlayerBloc>.value(value: playerBloc),
          BlocProvider<SettingsBloc>.value(value: settingsBloc),
        ],
        child: wrapInOverlay(PlaylistDetailPage(playlist: playlist)),
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      locales: ['en', 'de', 'es', 'fr', 'ja', 'ko', 'ru', 'zh'],
      textScales: [1.0, 1.5, 2.0],
      viewports: [ViewportPreset.phone, ViewportPreset.tablet],
      darkMode: true,
      compareScreenshots: false,
      captureScreenshots: false,
      arbDir: 'lib/l10n',
      // Dynamic user media metadata (track titles & artist names) intentionally
      // truncates with ellipsis in single-line list rows.
      ignoreTruncation: [
        TruncationIgnores.byText(
          RegExp(
            r'^(HOME|Kavinsky|M83|Midnight City|Nightcall \(Drive OST\)|Resonance)$',
          ),
        ),
      ],
    );
  });
}
