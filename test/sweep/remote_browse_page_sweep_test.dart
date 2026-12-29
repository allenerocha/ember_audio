// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/remote/domain/repositories/remote_repository.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/remote/presentation/pages/remote_browse_page.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locale_sweep/locale_sweep.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockRemoteBloc extends Mock implements RemoteBloc {}

class MockSettingsBloc extends Mock implements SettingsBloc {}

class MockPlayerBloc extends Mock implements PlayerBloc {}

class MockRemoteRepository extends Mock implements RemoteRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockRemoteBloc directoryRemoteBloc;
  late MockRemoteBloc tracksRemoteBloc;
  late MockSettingsBloc mockSettingsBloc;
  late MockPlayerBloc mockPlayerBloc;
  late MockRemoteRepository mockRemoteRepository;

  final testServer = RemoteServer(
    id: 'srv_1',
    name: 'Navidrome Server',
    host: 'https://demo.navidrome.org',
    port: 443,
    username: 'user',
    remoteRoot: '/',
    createdAt: DateTime(2026, 1, 1),
    serverType: ServerType.subsonic,
  );

  final sampleDirectories = [
    const RemoteEntry(
      name: 'Electronic',
      path: 'id:dir_electronic',
      isDirectory: true,
    ),
    const RemoteEntry(
      name: 'Industrial Metal',
      path: 'id:dir_industrial',
      isDirectory: true,
    ),
    const RemoteEntry(
      name: 'Synthwave Classics',
      path: 'id:dir_synthwave',
      isDirectory: true,
    ),
  ];

  final sampleTracks = [
    const RemoteEntry(
      name: '01 - The Fall.flac',
      path: 'id:track_1.flac',
      isDirectory: false,
      format: 'flac',
      bitDepth: 24,
      sampleRate: 96000,
      bitrate: 2840,
      size: 48500000,
    ),
    const RemoteEntry(
      name: '02 - Metawar.mp3',
      path: 'id:track_2.mp3',
      isDirectory: false,
      format: 'mp3',
      bitrate: 320,
      size: 11200000,
    ),
    const RemoteEntry(
      name: '03 - Pumped Up Kicks (Explicit).m4a',
      path: 'id:track_3.m4a',
      isDirectory: false,
      format: 'aac',
      bitrate: 256,
      size: 8400000,
    ),
  ];

  setUpAll(() async {
    registerFallbackValue(PlayerSettingsEntity.defaults);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final showcase = ShowcaseService();
    showcase.setPreferencesForTesting(prefs);
    await showcase.markSeen(AppShowcaseKeys.remoteBrowse);

    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    getIt.registerSingleton<ShowcaseService>(showcase);
  });

  setUp(() {
    mockRemoteRepository = MockRemoteRepository();
    when(
      () => mockRemoteRepository.watchLibraryRemotePaths(any()),
    ).thenAnswer((_) => Stream.value(const <String>{}));
    when(
      () => mockRemoteRepository.watchDownloadedRemotePaths(any()),
    ).thenAnswer((_) => Stream.value(const <String>{}));

    if (getIt.isRegistered<RemoteRepository>()) {
      getIt.unregister<RemoteRepository>();
    }
    getIt.registerLazySingleton<RemoteRepository>(() => mockRemoteRepository);

    mockSettingsBloc = MockSettingsBloc();
    when(() => mockSettingsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockSettingsBloc.state).thenReturn(
      const SettingsState(
        settings: PlayerSettingsEntity.defaults,
        isLoading: false,
      ),
    );

    mockPlayerBloc = MockPlayerBloc();
    when(() => mockPlayerBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockPlayerBloc.state).thenReturn(const PlayerViewState());

    directoryRemoteBloc = MockRemoteBloc();
    when(
      () => directoryRemoteBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => directoryRemoteBloc.state).thenReturn(
      RemoteState(
        currentPath: 'id:root',
        currentPathLabel: 'Music',
        browseEntries: sampleDirectories,
        pathHistory: const [],
        isLoading: false,
        isBrowsing: false,
      ),
    );

    tracksRemoteBloc = MockRemoteBloc();
    when(() => tracksRemoteBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => tracksRemoteBloc.state).thenReturn(
      RemoteState(
        currentPath: 'id:album_1',
        currentPathLabel: 'Metawar Album',
        browseEntries: sampleTracks,
        pathHistory: const ['id:root'],
        isLoading: false,
        isBrowsing: false,
      ),
    );
  });

  tearDown(() {
    if (getIt.isRegistered<RemoteRepository>()) {
      getIt.unregister<RemoteRepository>();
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

  group('RemoteBrowsePage', () {
    sweepTest(
      'remote_browse_page_directories',
      builder: () => MultiBlocProvider(
        providers: [
          BlocProvider<RemoteBloc>.value(value: directoryRemoteBloc),
          BlocProvider<SettingsBloc>.value(value: mockSettingsBloc),
          BlocProvider<PlayerBloc>.value(value: mockPlayerBloc),
        ],
        child: wrapInOverlay(RemoteBrowsePage(server: testServer)),
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      locales: ['en', 'de', 'es', 'fr', 'ja', 'ko', 'ru', 'zh'],
      textScales: [1.0, 1.5, 2.0],
      viewports: [ViewportPreset.phone, ViewportPreset.tablet],
      darkMode: true,
      compareScreenshots: false,
      captureScreenshots: false,
      arbDir: 'lib/l10n',
      // Dynamic remote server/directory names intentionally ellipsis-truncate.
      ignoreTruncation: [
        TruncationIgnores.byText(
          RegExp(
            r'^(Electronic|Industrial Metal|Navidrome Server|Synthwave Classics)$',
          ),
        ),
      ],
    );

    sweepTest(
      'remote_browse_page_tracks',
      builder: () => MultiBlocProvider(
        providers: [
          BlocProvider<RemoteBloc>.value(value: tracksRemoteBloc),
          BlocProvider<SettingsBloc>.value(value: mockSettingsBloc),
          BlocProvider<PlayerBloc>.value(value: mockPlayerBloc),
        ],
        child: wrapInOverlay(RemoteBrowsePage(server: testServer)),
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      locales: ['en', 'de', 'es', 'fr', 'ja', 'ko', 'ru', 'zh'],
      textScales: [1.0, 1.5, 2.0],
      viewports: [ViewportPreset.phone, ViewportPreset.tablet],
      darkMode: true,
      compareScreenshots: false,
      captureScreenshots: false,
      arbDir: 'lib/l10n',
      // Dynamic remote filenames, file sizes, and server name intentionally
      // ellipsis-truncate in single-line list rows.
      ignoreTruncation: [
        TruncationIgnores.byText(
          RegExp(
            r'^(01 - The Fall\.flac|02 - Metawar\.mp3|03 - Pumped Up Kicks \(Explicit\)\.m4a|10\.7 MB|46\.3 MB|8\.01 MB|Navidrome Server)$',
          ),
        ),
      ],
    );
  });
}
