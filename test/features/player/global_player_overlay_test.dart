// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/player/presentation/widgets/mini_player_bar.dart';
import 'package:ember_audio/core/presentation/widgets/track_options_bottom_sheet.dart';
import 'package:ember_audio/core/services/share_intent_service.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/widgets/global_player_overlay.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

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
  late MockPlayerRepository playerRepository;
  late MockLibraryRepository libraryRepository;
  late MockShareIntentService shareIntentService;
  late MockPlayerBloc playerBloc;
  late MockSettingsBloc settingsBloc;
  late MockLibraryBloc libraryBloc;
  late MockPlaylistBloc playlistBloc;
  late MockRemoteBloc remoteBloc;

  late StreamController<PlayerViewState> playerBlocController;

  setUp(() {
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

  testWidgets(
    'App starts with null track, plays track, miniplayer appears and modal bottom sheet renders on top',
    (tester) async {
      // Start with track = null
      when(() => playerBloc.state).thenReturn(const PlayerViewState());

      await tester.pumpWidget(
        MultiBlocProvider(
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
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MiniPlayerBar), findsNothing);

      // Track starts playing!
      final track = Track(
        id: 'track_1',
        title: 'Active Track Title',
        artist: 'Active Artist',
        album: 'Active Album',
        path: '/track.mp3',
        format: 'mp3',
        source: TrackSource.local,
        durationMs: 200000,
        createdAt: DateTime.now(),
      );

      final newState = PlayerViewState(
        currentTrack: track,
        isPlaying: true,
        queue: [track],
      );
      when(() => playerBloc.state).thenReturn(newState);
      playerBlocController.add(newState);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byType(MiniPlayerBar), findsOneWidget);
      expect(find.text('Active Track Title'), findsOneWidget);

      // Open track options bottom sheet with useRootNavigator: true
      final context = tester.element(find.text('Home Page'));
      showTrackOptionsMenu(context: context, track: track);
      await tester.pumpAndSettle();

      // Verify bottom sheet title is visible
      expect(find.text('Active Track Title'), findsWidgets);
      // Verify modal barrier is in front
      expect(find.byType(ModalBarrier), findsWidgets);

      // Dismiss bottom sheet
      Navigator.of(tester.element(find.text('Active Track Title').last)).pop();
      await tester.pumpAndSettle();

      // Verify MiniPlayer is still visible after bottom sheet dismiss
      expect(find.byType(MiniPlayerBar), findsOneWidget);
    },
  );
}
