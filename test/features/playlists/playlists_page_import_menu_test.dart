// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/pages/playlists_page.dart';
import 'package:ember_audio/features/playlists/presentation/widgets/remote_playlist_import_sheet.dart';
import 'package:ember_audio/features/remote/domain/repositories/remote_repository.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPlaylistBloc extends MockBloc<PlaylistEvent, PlaylistState>
    implements PlaylistBloc {}

class MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

class MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

class MockRemoteRepository extends Mock implements RemoteRepository {}

class MockPlaylistRepository extends Mock implements PlaylistRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.flutter.io/path_provider');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        return '.';
      });

  late MockPlaylistBloc playlistBloc;
  late MockPlayerBloc playerBloc;
  late MockSettingsBloc settingsBloc;
  late MockRemoteRepository remoteRepository;
  late MockPlaylistRepository playlistRepository;

  setUp(() {
    playlistBloc = MockPlaylistBloc();
    playerBloc = MockPlayerBloc();
    settingsBloc = MockSettingsBloc();
    remoteRepository = MockRemoteRepository();
    playlistRepository = MockPlaylistRepository();

    if (getIt.isRegistered<RemoteRepository>()) {
      getIt.unregister<RemoteRepository>();
    }
    getIt.registerSingleton<RemoteRepository>(remoteRepository);

    if (getIt.isRegistered<PlaylistRepository>()) {
      getIt.unregister<PlaylistRepository>();
    }
    getIt.registerSingleton<PlaylistRepository>(playlistRepository);

    when(
      () => remoteRepository.watchServers(),
    ).thenAnswer((_) => Stream.value([]));

    whenListen(
      playlistBloc,
      const Stream<PlaylistState>.empty(),
      initialState: const PlaylistState(playlists: [], isLoading: false),
    );

    whenListen(
      playerBloc,
      const Stream<PlayerViewState>.empty(),
      initialState: const PlayerViewState(),
    );

    whenListen(
      settingsBloc,
      const Stream<SettingsState>.empty(),
      initialState: const SettingsState(),
    );
  });

  tearDown(() {
    if (getIt.isRegistered<RemoteRepository>()) {
      getIt.unregister<RemoteRepository>();
    }
    if (getIt.isRegistered<PlaylistRepository>()) {
      getIt.unregister<PlaylistRepository>();
    }
  });

  testWidgets('PlaylistsPage popup menu has Import from server option', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PlaylistBloc>.value(value: playlistBloc),
          BlocProvider<PlayerBloc>.value(value: playerBloc),
          BlocProvider<SettingsBloc>.value(value: settingsBloc),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PlaylistsPage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Find and tap the + icon button in AppBar
    final addIcon = find.byIcon(Icons.add);
    expect(addIcon, findsOneWidget);
    await tester.tap(addIcon);
    await tester.pumpAndSettle();

    // Verify popup menu options
    expect(find.text('Create playlist'), findsOneWidget);
    expect(find.text('Generate mood-based playlist'), findsOneWidget);
    expect(find.text('Import from server'), findsOneWidget);

    // Tap "Import from server"
    await tester.tap(find.text('Import from server'));
    await tester.pumpAndSettle();

    // Verify RemotePlaylistImportSheet is displayed
    expect(find.byType(RemotePlaylistImportSheet), findsOneWidget);
  });
}
