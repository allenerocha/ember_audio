// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/playlists/presentation/widgets/remote_playlist_import_sheet.dart';
import 'package:ember_audio/features/remote/domain/repositories/remote_repository.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemoteRepository extends Mock implements RemoteRepository {}

class MockPlaylistRepository extends Mock implements PlaylistRepository {}

class FakeRemotePlaylist extends Fake implements RemotePlaylist {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(FakeRemotePlaylist());
  });

  late MockRemoteRepository remoteRepository;
  late StreamController<List<RemoteServer>> serversController;

  final testServer = RemoteServer(
    id: 'srv_1',
    name: 'Home Navidrome',
    host: 'http://192.168.1.100',
    port: 4533,
    username: 'admin',
    remoteRoot: '/',
    createdAt: DateTime.now(),
    serverType: ServerType.subsonic,
  );

  const playlist1 = RemotePlaylist(
    id: 'r_pl_1',
    name: 'Road Trip Favorites',
    comment: 'Great driving tracks',
    trackCount: 2,
    durationSec: 420,
  );

  const playlistTrack1 = RemotePlaylistTrack(
    entry: RemoteEntry(name: 'Song A', path: 'id:1.mp3', isDirectory: false),
    title: 'Song A',
    artist: 'Artist One',
    durationMs: 180000,
  );

  const playlistTrack2 = RemotePlaylistTrack(
    entry: RemoteEntry(name: 'Song B', path: 'id:2.flac', isDirectory: false),
    title: 'Song B',
    artist: 'Artist Two',
    durationMs: 240000,
  );

  setUp(() {
    remoteRepository = MockRemoteRepository();
    serversController = StreamController<List<RemoteServer>>.broadcast();

    if (getIt.isRegistered<RemoteRepository>()) {
      getIt.unregister<RemoteRepository>();
    }
    getIt.registerSingleton<RemoteRepository>(remoteRepository);

    when(
      () => remoteRepository.watchServers(),
    ).thenAnswer((_) => serversController.stream);

    when(
      () => remoteRepository.getExistingRemotePaths(any()),
    ).thenAnswer((_) async => {'id:1.mp3'});

    when(
      () => remoteRepository.getRemotePlaylists(any()),
    ).thenAnswer((_) async => const Success([playlist1]));

    when(
      () => remoteRepository.getRemotePlaylistTracks(any(), any()),
    ).thenAnswer((_) async => const Success([playlistTrack1, playlistTrack2]));
  });

  tearDown(() {
    serversController.close();
    if (getIt.isRegistered<RemoteRepository>()) {
      getIt.unregister<RemoteRepository>();
    }
  });

  Widget buildTestWidget() {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () => RemotePlaylistImportSheet.show(context),
              child: const Text('Open Import Sheet'),
            );
          },
        ),
      ),
    );
  }

  testWidgets('displays empty state when no servers are configured', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget());

    // Open sheet
    await tester.tap(find.text('Open Import Sheet'));
    await tester.pumpAndSettle();

    // Emit empty servers
    serversController.add([]);
    await tester.pumpAndSettle();

    expect(find.text('No remote servers configured.'), findsOneWidget);
    expect(
      find.text('Add a server in the Remote tab to import playlists.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'displays server dropdown and playlists when servers are configured',
    (tester) async {
      await tester.pumpWidget(buildTestWidget());

      // Open sheet
      await tester.tap(find.text('Open Import Sheet'));
      await tester.pumpAndSettle();

      // Emit server
      serversController.add([testServer]);
      await tester.pumpAndSettle();

      // Server should be visible in dropdown
      expect(find.text('Home Navidrome (SUBSONIC)'), findsOneWidget);

      // Playlist should be listed
      expect(find.text('Road Trip Favorites'), findsOneWidget);
      expect(find.textContaining('2 tracks'), findsOneWidget);
      expect(find.textContaining('Great driving tracks'), findsOneWidget);
    },
  );

  testWidgets('expands playlist to view tracks and shows In library badge', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget());

    // Open sheet
    await tester.tap(find.text('Open Import Sheet'));
    await tester.pumpAndSettle();

    serversController.add([testServer]);
    await tester.pumpAndSettle();

    // Tap to expand tracks
    await tester.tap(find.byTooltip('View tracks'));
    await tester.pumpAndSettle();

    // Track names should be displayed
    expect(find.text('Song A'), findsOneWidget);
    expect(find.text('Song B'), findsOneWidget);
    expect(find.text('Artist One'), findsOneWidget);
    expect(find.text('Artist Two'), findsOneWidget);

    // Song A has path 'id:1.mp3' which was in getExistingRemotePaths, so 'In library' badge is shown
    expect(find.text('In library'), findsOneWidget);
  });

  testWidgets(
    'tapping import calls importRemotePlaylist and shows success message',
    (tester) async {
      final importedPlaylist = Playlist(
        id: 'local_pl_imported',
        name: 'Road Trip Favorites',
        trackCount: 2,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      when(
        () => remoteRepository.importRemotePlaylist(
          any(),
          any(),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async => Success(importedPlaylist));

      await tester.pumpWidget(buildTestWidget());

      // Open sheet
      await tester.tap(find.text('Open Import Sheet'));
      await tester.pumpAndSettle();

      serversController.add([testServer]);
      await tester.pumpAndSettle();

      // Tap Import button
      await tester.tap(find.widgetWithText(FilledButton, 'Import playlist'));
      await tester.pumpAndSettle();

      // Verify import was called
      verify(
        () => remoteRepository.importRemotePlaylist(
          'srv_1',
          playlist1,
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);

      // Verify success snackbar is shown
      expect(find.textContaining('Road Trip Favorites'), findsOneWidget);
    },
  );

  testWidgets(
    'shows In library badge on playlist when already in local library',
    (tester) async {
      final playlistRepo = MockPlaylistRepository();
      getIt.registerSingleton<PlaylistRepository>(playlistRepo);

      final localPlaylist = Playlist(
        id: 'local_1',
        name: 'Road Trip Favorites',
        trackCount: 2,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        remoteServerId: 'srv_1',
        remotePlaylistId: 'r_pl_1',
      );

      when(
        () => playlistRepo.watchPlaylists(),
      ).thenAnswer((_) => Stream.value([localPlaylist]));

      try {
        await tester.pumpWidget(buildTestWidget());

        // Open sheet
        await tester.tap(find.text('Open Import Sheet'));
        await tester.pumpAndSettle();

        serversController.add([testServer]);
        await tester.pumpAndSettle();

        // The 'In library' badge should be visible on the playlist
        expect(find.text('In library'), findsOneWidget);
      } finally {
        getIt.unregister<PlaylistRepository>();
      }
    },
  );
}
