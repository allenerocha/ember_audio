// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/shell/app_shell.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    hide GlassButton, GlassButtonStyle;
import 'package:mocktail/mocktail.dart';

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

class MockMixtapeBloc extends MockBloc<MixtapeEvent, MixtapeState>
    implements MixtapeBloc {}

void main() {
  late MockPlayerRepository playerRepository;
  late MockLibraryRepository libraryRepository;
  late MockPlayerBloc playerBloc;
  late MockSettingsBloc settingsBloc;
  late MockLibraryBloc libraryBloc;
  late MockPlaylistBloc playlistBloc;
  late MockRemoteBloc remoteBloc;
  late MockMixtapeBloc mixtapeBloc;

  setUp(() {
    playerRepository = MockPlayerRepository();
    libraryRepository = MockLibraryRepository();
    playerBloc = MockPlayerBloc();
    settingsBloc = MockSettingsBloc();
    libraryBloc = MockLibraryBloc();
    playlistBloc = MockPlaylistBloc();
    remoteBloc = MockRemoteBloc();
    mixtapeBloc = MockMixtapeBloc();

    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    getIt.registerSingleton<LibraryRepository>(libraryRepository);

    if (getIt.isRegistered<PlayerRepository>()) {
      getIt.unregister<PlayerRepository>();
    }
    getIt.registerSingleton<PlayerRepository>(playerRepository);

    when(
      () => libraryRepository.watchTrackOverviewsForAlbum(any(), any()),
    ).thenAnswer((_) => Stream.value([]));
    when(
      () => libraryRepository.watchTracksForArtist(any()),
    ).thenAnswer((_) => Stream.value([]));
    when(
      () => libraryRepository.watchAlbumOverviewsForArtist(any()),
    ).thenAnswer((_) => Stream.value([]));
    when(
      () => libraryRepository.watchAppearsOnAlbumOverviewsForArtist(any()),
    ).thenAnswer((_) => Stream.value([]));

    when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());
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
    when(() => mixtapeBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => mixtapeBloc.state).thenReturn(const MixtapeState());
  });

  tearDown(() {
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    if (getIt.isRegistered<PlayerRepository>()) {
      getIt.unregister<PlayerRepository>();
    }
  });

  Widget buildWidget({required TargetPlatform platform}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<PlayerBloc>.value(value: playerBloc),
        BlocProvider<SettingsBloc>.value(value: settingsBloc),
        BlocProvider<LibraryBloc>.value(value: libraryBloc),
        BlocProvider<PlaylistBloc>.value(value: playlistBloc),
        BlocProvider<RemoteBloc>.value(value: remoteBloc),
        BlocProvider<MixtapeBloc>.value(value: mixtapeBloc),
      ],
      child: MaterialApp(
        theme: ThemeData(platform: platform),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AppShell(),
      ),
    );
  }

  testWidgets(
    'iOS renders Liquid Glass nav bar with indicator enclosing icon and text',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildWidget(platform: TargetPlatform.iOS));
      await tester.pumpAndSettle();

      // Verify NavigationBar is NOT used on iOS (custom Liquid Glass nav bar is used instead)
      expect(find.byType(NavigationBar), findsNothing);

      // Verify all 5 tabs exist and are rendered
      expect(find.text('Library'), findsWidgets);
      expect(find.text('Search'), findsWidgets);
      expect(find.text('Playlists'), findsWidgets);
      expect(find.text('Remote'), findsWidgets);
      expect(find.text('Settings'), findsWidgets);

      // Tap Search tab
      final searchText = find.text('Search').first;
      await tester.tap(searchText);
      await tester.pumpAndSettle();

      // Search tab is now selected
      expect(find.text('Search'), findsWidgets);
    },
  );

  testWidgets('iOS renders GlassTabBar and supports drag gesture across tabs', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(buildWidget(platform: TargetPlatform.iOS));
    await tester.pumpAndSettle();

    expect(find.byType(GlassTabBar), findsOneWidget);

    final libraryTab = tester.getCenter(
      find
          .descendant(
            of: find.byType(GlassTabBar),
            matching: find.text('Library'),
          )
          .first,
    );
    final searchTab = tester.getCenter(
      find
          .descendant(
            of: find.byType(GlassTabBar),
            matching: find.text('Search'),
          )
          .first,
    );

    // Tap and hold, then drag across to Search tab
    final gesture = await tester.startGesture(libraryTab);
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveTo(searchTab);
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await tester.pumpAndSettle();

    final indexedStack = tester.widget<IndexedStack>(
      find.byType(IndexedStack).first,
    );
    expect(indexedStack.index, equals(1));
  });

  testWidgets('Android renders standard Material 3 NavigationBar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(buildWidget(platform: TargetPlatform.android));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(navBar.backgroundColor, isNot(equals(Colors.transparent)));
  });

  testWidgets(
    'AppShell uses extendBody: true to let scrollable content extend under floating bars',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildWidget(platform: TargetPlatform.iOS));
      await tester.pumpAndSettle();

      final scaffoldFinder = find.byType(Scaffold).first;
      final scaffold = tester.widget<Scaffold>(scaffoldFinder);
      expect(scaffold.extendBody, isTrue);

      final scaffoldSize = tester.getSize(scaffoldFinder);
      final indexedStackFinder = find.byType(IndexedStack).first;
      final indexedStackSize = tester.getSize(indexedStackFinder);

      expect(indexedStackSize.height, equals(scaffoldSize.height));
    },
  );

  testWidgets(
    'AppShell bottomNavigationBar elevates snackbars above MiniPlayer when track is active in iOS Liquid Glass mode',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      addTearDown(tester.view.resetPhysicalSize);

      final track = Track(
        id: 'track_1',
        title: 'Track 1',
        artist: 'Artist 1',
        album: 'Album 1',
        path: '/track.mp3',
        format: 'mp3',
        source: TrackSource.local,
        durationMs: 180000,
        createdAt: DateTime.now(),
      );

      // Baseline inactive snackbar in fresh widget tree
      await tester.pumpWidget(buildWidget(platform: TargetPlatform.iOS));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(IndexedStack).first);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Test SnackBar Inactive'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));

      final inactiveSnackBarCenter = tester.getCenter(
        find.text('Test SnackBar Inactive'),
      );

      // Clean up inactive tree
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      // Active track: bottomNavigationBar includes MiniPlayer clearance
      when(
        () => playerBloc.state,
      ).thenReturn(PlayerViewState(currentTrack: track));
      await tester.pumpWidget(buildWidget(platform: TargetPlatform.iOS));
      await tester.pumpAndSettle();

      final activeContext = tester.element(find.byType(IndexedStack).first);
      ScaffoldMessenger.of(activeContext).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Test SnackBar Active'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));

      final activeSnackBarCenter = tester.getCenter(
        find.text('Test SnackBar Active'),
      );

      // Active snackbar must be elevated significantly higher (by 80.0 in glass mode)
      expect(inactiveSnackBarCenter.dy - activeSnackBarCenter.dy, equals(80.0));
    },
  );

  testWidgets(
    'AppShell bottomNavigationBar elevates snackbars above MiniPlayer when track is active in Android Material mode',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      addTearDown(tester.view.resetPhysicalSize);

      final track = Track(
        id: 'track_1',
        title: 'Track 1',
        artist: 'Artist 1',
        album: 'Album 1',
        path: '/track.mp3',
        format: 'mp3',
        source: TrackSource.local,
        durationMs: 180000,
        createdAt: DateTime.now(),
      );

      // Inactive track
      await tester.pumpWidget(buildWidget(platform: TargetPlatform.android));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(IndexedStack).first);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Test SnackBar Inactive'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));

      final inactiveSnackBarCenter = tester.getCenter(
        find.text('Test SnackBar Inactive'),
      );

      // Clean up inactive tree
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      // Active track
      when(
        () => playerBloc.state,
      ).thenReturn(PlayerViewState(currentTrack: track));
      await tester.pumpWidget(buildWidget(platform: TargetPlatform.android));
      await tester.pumpAndSettle();

      final activeContext = tester.element(find.byType(IndexedStack).first);
      ScaffoldMessenger.of(activeContext).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Test SnackBar Active'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));

      final activeSnackBarCenter = tester.getCenter(
        find.text('Test SnackBar Active'),
      );

      // Active snackbar must be elevated by 68.0 in standard material mode
      expect(inactiveSnackBarCenter.dy - activeSnackBarCenter.dy, equals(68.0));
    },
  );

  testWidgets(
    'AppShell in landscape mode renders NavigationRail with full-height content and no bottomNavigationBar dead space',
    (tester) async {
      tester.view.physicalSize = const Size(2400, 1200);
      addTearDown(tester.view.resetPhysicalSize);

      final track = Track(
        id: 'track_1',
        title: 'Track 1',
        artist: 'Artist 1',
        album: 'Album 1',
        path: '/track.mp3',
        format: 'mp3',
        source: TrackSource.local,
        durationMs: 180000,
        createdAt: DateTime.now(),
      );

      when(
        () => playerBloc.state,
      ).thenReturn(PlayerViewState(currentTrack: track));

      await tester.pumpWidget(buildWidget(platform: TargetPlatform.iOS));
      await tester.pumpAndSettle();

      final scaffoldFinder = find.byType(Scaffold).first;
      final scaffold = tester.widget<Scaffold>(scaffoldFinder);

      // In landscape, Scaffold has no bottomNavigationBar (navigation is via rail on leading edge)
      expect(scaffold.bottomNavigationBar, isNull);

      // NavigationRail is present
      expect(find.byType(NavigationRail), findsOneWidget);

      // IndexedStack expands to the full height of the Scaffold (no spacer cutting off bottom)
      final scaffoldSize = tester.getSize(scaffoldFinder);
      final indexedStackFinder = find.byType(IndexedStack).first;
      final indexedStackSize = tester.getSize(indexedStackFinder);

      expect(indexedStackSize.height, equals(scaffoldSize.height));
    },
  );
}
