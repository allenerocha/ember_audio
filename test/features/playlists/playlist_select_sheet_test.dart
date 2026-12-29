// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/widgets/playlist_select_sheet.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPlaylistBloc extends MockBloc<PlaylistEvent, PlaylistState>
    implements PlaylistBloc {}

class MockPlaylistRepository extends Mock implements PlaylistRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockPlaylistBloc playlistBloc;
  late MockPlaylistRepository playlistRepository;

  final playlist1 = Playlist(
    id: 'pl_1',
    name: 'Chill Vibes',
    trackCount: 5,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  final playlist2 = Playlist(
    id: 'pl_2',
    name: 'Workout Hits',
    trackCount: 12,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  setUp(() {
    playlistBloc = MockPlaylistBloc();
    playlistRepository = MockPlaylistRepository();

    if (getIt.isRegistered<PlaylistRepository>()) {
      getIt.unregister<PlaylistRepository>();
    }
    getIt.registerSingleton<PlaylistRepository>(playlistRepository);

    when(
      () => playlistRepository.getExistingTrackIdsByPlaylist(any(), any()),
    ).thenAnswer((invocation) async {
      final pIds = invocation.positionalArguments[0] as List<String>;
      final tIds = invocation.positionalArguments[1] as List<String>;
      // pl_1 already contains 'track_1'
      return {
        if (pIds.contains('pl_1') && tIds.contains('track_1'))
          'pl_1': {'track_1'},
      };
    });
  });

  tearDown(() {
    if (getIt.isRegistered<PlaylistRepository>()) {
      getIt.unregister<PlaylistRepository>();
    }
  });

  Widget buildTestWidget({
    List<Playlist> playlists = const [],
    List<String> trackIds = const ['track_1'],
  }) {
    whenListen(
      playlistBloc,
      const Stream<PlaylistState>.empty(),
      initialState: PlaylistState(playlists: playlists, isLoading: false),
    );

    return BlocProvider<PlaylistBloc>.value(
      value: playlistBloc,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  PlaylistSelectSheet.show(context, trackIds);
                },
                child: const Text('Open Sheet'),
              );
            },
          ),
        ),
      ),
    );
  }

  testWidgets('renders sheet header, create button, and filter field', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget(playlists: [playlist1, playlist2]));

    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();

    expect(find.text('Add to playlist'), findsOneWidget);
    expect(find.text('Create playlist'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Chill Vibes'), findsOneWidget);
    expect(find.text('Workout Hits'), findsOneWidget);
  });

  testWidgets(
    'shows checkmark indicator for playlist already containing the track and add button for other',
    (tester) async {
      await tester.pumpWidget(
        buildTestWidget(playlists: [playlist1, playlist2]),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      // pl_1 has track_1 -> checkmark icon indicator
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      // pl_2 does not have track_1 -> add icon button to the right
      expect(
        find.byIcon(Icons.add),
        findsWidgets,
      ); // create button + pl_2 add button
    },
  );

  testWidgets('filters playlists in real-time and clears filter', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget(playlists: [playlist1, playlist2]));

    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();

    expect(find.text('Chill Vibes'), findsOneWidget);
    expect(find.text('Workout Hits'), findsOneWidget);

    // Enter query 'work'
    await tester.enterText(find.byType(TextField), 'work');
    await tester.pumpAndSettle();

    expect(find.text('Chill Vibes'), findsNothing);
    expect(find.text('Workout Hits'), findsOneWidget);

    // Clear filter via suffix icon
    await tester.tap(find.byIcon(Icons.clear));
    await tester.pumpAndSettle();

    expect(find.text('Chill Vibes'), findsOneWidget);
    expect(find.text('Workout Hits'), findsOneWidget);
  });

  testWidgets('adding a track does not dismiss the sheet and updates indicator', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget(playlists: [playlist1, playlist2]));

    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();

    // Find the add icon button on playlist 2 (last add icon button)
    final addIcons = find.byIcon(Icons.add);
    // Tap the add icon button on Workout Hits (second add button, after Create Playlist button)
    await tester.tap(addIcons.last);
    await tester.pump();

    // Verify PlaylistAddTracksRequested is dispatched
    verify(
      () => playlistBloc.add(
        const PlaylistAddTracksRequested(
          playlistId: 'pl_2',
          trackIds: ['track_1'],
        ),
      ),
    ).called(1);

    // Sheet should STILL be open
    expect(find.text('Add to playlist'), findsOneWidget);
    expect(find.text('Workout Hits'), findsOneWidget);

    // Both should now show checkmark indicator
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
  });

  testWidgets(
    'tapping checkmark icon button removes track from playlist and dispatches PlaylistRemoveTracksRequested',
    (tester) async {
      await tester.pumpWidget(
        buildTestWidget(playlists: [playlist1, playlist2]),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      // pl_1 initially has track_1 -> checkmark icon button
      final checkmarkIcon = find.byIcon(Icons.check_circle);
      expect(checkmarkIcon, findsOneWidget);

      // Tap checkmark on pl_1 (Chill Vibes)
      await tester.tap(checkmarkIcon);
      await tester.pump();

      // Verify PlaylistRemoveTracksRequested is dispatched
      verify(
        () => playlistBloc.add(
          const PlaylistRemoveTracksRequested(
            playlistId: 'pl_1',
            trackIds: ['track_1'],
          ),
        ),
      ).called(1);

      // Sheet remains open and checkmark toggles to add icon
      expect(find.text('Add to playlist'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsNothing);
    },
  );

  testWidgets('manually dismisses sheet via close icon button', (tester) async {
    await tester.pumpWidget(buildTestWidget(playlists: [playlist1, playlist2]));

    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();

    expect(find.text('Add to playlist'), findsOneWidget);

    // Tap the close button
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    // Sheet should be dismissed
    expect(find.text('Add to playlist'), findsNothing);
  });

  testWidgets(
    'create playlist button triggers dialog and adds track on creation',
    (tester) async {
      final streamController = StreamController<PlaylistState>.broadcast();
      whenListen(
        playlistBloc,
        streamController.stream,
        initialState: PlaylistState(playlists: [playlist1], isLoading: false),
      );

      await tester.pumpWidget(
        BlocProvider<PlaylistBloc>.value(
          value: playlistBloc,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () {
                      PlaylistSelectSheet.show(context, const ['track_1']);
                    },
                    child: const Text('Open Sheet'),
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      // Tap 'Create playlist' button in sheet
      await tester.tap(find.text('Create playlist'));
      await tester.pumpAndSettle();

      // Dialog should appear with TextField
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'New Rock Mix',
      );
      await tester.pumpAndSettle();

      // Tap Save
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // Verify PlaylistCreateRequested was dispatched
      verify(
        () => playlistBloc.add(const PlaylistCreateRequested('New Rock Mix')),
      ).called(1);

      // Simulate PlaylistBloc state update with the newly created playlist
      final newPlaylist = Playlist(
        id: 'pl_new',
        name: 'New Rock Mix',
        trackCount: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      when(() => playlistBloc.state).thenReturn(
        PlaylistState(playlists: [playlist1, newPlaylist], isLoading: false),
      );
      streamController.add(
        PlaylistState(playlists: [playlist1, newPlaylist], isLoading: false),
      );
      await tester.pumpAndSettle();

      // Verify track was added to the new playlist
      verify(
        () => playlistBloc.add(
          const PlaylistAddTracksRequested(
            playlistId: 'pl_new',
            trackIds: ['track_1'],
          ),
        ),
      ).called(1);

      // Sheet should still be open
      expect(find.text('Add to playlist'), findsOneWidget);
      expect(find.text('New Rock Mix'), findsOneWidget);

      await streamController.close();
    },
  );
}
