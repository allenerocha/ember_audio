// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/services/share_intent_service.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/widgets/global_player_overlay.dart';
import 'package:ember_audio/features/player/presentation/widgets/mini_player_bar.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockShareIntentService extends Mock implements ShareIntentService {}

class MockPlayerRepository extends Mock implements PlayerRepository {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

class MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

class MockLibraryBloc extends MockBloc<LibraryEvent, LibraryState>
    implements LibraryBloc {}

class MockPlaylistBloc extends MockBloc<PlaylistEvent, PlaylistState>
    implements PlaylistBloc {}

class MockRemoteBloc extends MockBloc<RemoteEvent, RemoteState>
    implements RemoteBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ShowcaseService showcaseService;
  late MockPlayerRepository playerRepository;
  late MockLibraryRepository libraryRepository;
  late MockShareIntentService shareIntentService;
  late MockPlayerBloc playerBloc;
  late MockSettingsBloc settingsBloc;
  late MockLibraryBloc libraryBloc;
  late MockPlaylistBloc playlistBloc;
  late MockRemoteBloc remoteBloc;
  late StreamController<PlayerViewState> playerBlocController;

  final sampleTrack = Track(
    id: 'track_1',
    title: 'Test Song',
    artist: 'Test Artist',
    album: 'Test Album',
    path: '/track.mp3',
    format: 'mp3',
    source: TrackSource.local,
    durationMs: 200000,
    createdAt: DateTime.now(),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    showcaseService = ShowcaseService();
    showcaseService.setPreferencesForTesting(prefs);

    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    getIt.registerSingleton<ShowcaseService>(showcaseService);

    playerBlocController = StreamController<PlayerViewState>.broadcast();
    playerRepository = MockPlayerRepository();
    libraryRepository = MockLibraryRepository();
    shareIntentService = MockShareIntentService();
    playerBloc = MockPlayerBloc();
    settingsBloc = MockSettingsBloc();
    libraryBloc = MockLibraryBloc();
    playlistBloc = MockPlaylistBloc();
    remoteBloc = MockRemoteBloc();

    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    getIt.registerSingleton<LibraryRepository>(libraryRepository);

    if (getIt.isRegistered<PlayerRepository>()) {
      getIt.unregister<PlayerRepository>();
    }
    getIt.registerSingleton<PlayerRepository>(playerRepository);

    if (getIt.isRegistered<ShareIntentService>()) {
      getIt.unregister<ShareIntentService>();
    }
    getIt.registerSingleton<ShareIntentService>(shareIntentService);

    when(
      () => shareIntentService.pendingLrcFileStream,
    ).thenAnswer((_) => const Stream.empty());

    when(
      () => playerBloc.stream,
    ).thenAnswer((_) => playerBlocController.stream);
    when(() => playerBloc.state).thenReturn(const PlayerViewState());
    when(() => settingsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => settingsBloc.state).thenReturn(const SettingsState());
    when(() => libraryBloc.stream).thenAnswer((_) => const Stream.empty());
    when(
      () => libraryBloc.state,
    ).thenReturn(const LibraryState(isLoading: false));
    when(() => playlistBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => playlistBloc.state).thenReturn(const PlaylistState());
    when(() => remoteBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => remoteBloc.state).thenReturn(const RemoteState());
  });

  tearDown(() {
    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    if (getIt.isRegistered<PlayerRepository>()) {
      getIt.unregister<PlayerRepository>();
    }
    if (getIt.isRegistered<ShareIntentService>()) {
      getIt.unregister<ShareIntentService>();
    }
  });

  Widget buildOverlay() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<PlayerBloc>.value(value: playerBloc),
        BlocProvider<SettingsBloc>.value(value: settingsBloc),
        BlocProvider<LibraryBloc>.value(value: libraryBloc),
        BlocProvider<PlaylistBloc>.value(value: playlistBloc),
        BlocProvider<RemoteBloc>.value(value: remoteBloc),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) =>
            GlobalPlayerOverlay(child: child ?? const SizedBox.shrink()),
        home: const Scaffold(body: Text('Home Page')),
      ),
    );
  }

  testWidgets('Miniplayer showcase does not trigger when track is null', (
    tester,
  ) async {
    when(() => playerBloc.state).thenReturn(const PlayerViewState());

    await tester.pumpWidget(buildOverlay());
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(MiniPlayerBar), findsNothing);
    expect(showcaseService.hasSeen(AppShowcaseKeys.miniPlayer), isFalse);
  });

  testWidgets(
    'Miniplayer showcase wraps favorite button and triggers when track is active',
    (tester) async {
      when(
        () => playerBloc.state,
      ).thenReturn(PlayerViewState(currentTrack: sampleTrack, isPlaying: true));

      await tester.pumpWidget(buildOverlay());
      await tester.pump();

      // MiniPlayer should be visible
      expect(find.byType(MiniPlayerBar), findsOneWidget);

      // Verify AppShowcase for the favorite icon is mounted
      expect(find.byType(AppShowcase), findsWidgets);

      // Settle showcase timer
      await tester.pump(const Duration(milliseconds: 600));

      // Showcase should now be marked seen
      expect(showcaseService.hasSeen(AppShowcaseKeys.miniPlayer), isTrue);
    },
  );
}
