// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/pages/now_playing_page.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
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

void main() {
  late MockPlayerRepository playerRepository;
  late MockLibraryRepository libraryRepository;
  late MockPlayerBloc playerBloc;
  late MockSettingsBloc settingsBloc;
  late MockLibraryBloc libraryBloc;
  late MockPlaylistBloc playlistBloc;

  setUp(() {
    playerRepository = MockPlayerRepository();
    libraryRepository = MockLibraryRepository();
    playerBloc = MockPlayerBloc();
    settingsBloc = MockSettingsBloc();
    libraryBloc = MockLibraryBloc();
    playlistBloc = MockPlaylistBloc();

    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    getIt.registerSingleton<LibraryRepository>(libraryRepository);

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
    when(() => settingsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => settingsBloc.state).thenReturn(const SettingsState());
    when(() => libraryBloc.stream).thenAnswer((_) => const Stream.empty());
    when(
      () => libraryBloc.state,
    ).thenReturn(const LibraryState(isLoading: false));
    when(() => playlistBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => playlistBloc.state).thenReturn(const PlaylistState());
  });

  tearDown(() {
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
  });

  Track sampleTrack() {
    return Track(
      id: 'track-1',
      path: '/music/song.mp3',
      title: 'Song',
      artist: 'Artist',
      album: 'Album',
      albumId: 'album-1',
      artistId: 'artist-1',
      durationMs: 240000,
      format: 'mp3',
      source: TrackSource.local,
      createdAt: DateTime.utc(2026, 1, 1),
    );
  }

  Widget buildWidget({required TargetPlatform platform}) {
    when(() => playerBloc.state).thenReturn(
      PlayerViewState(
        currentTrack: sampleTrack(),
        isPlaying: true,
        position: const Duration(seconds: 30),
        duration: const Duration(seconds: 240),
      ),
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider<PlayerBloc>.value(value: playerBloc),
        BlocProvider<SettingsBloc>.value(value: settingsBloc),
        BlocProvider<LibraryBloc>.value(value: libraryBloc),
        BlocProvider<PlaylistBloc>.value(value: playlistBloc),
      ],
      child: MaterialApp(
        theme: ThemeData(platform: platform),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: NowPlayingPage(
            playerRepository: playerRepository,
            onCollapse: () {},
            autoStartShowcase: false,
          ),
        ),
      ),
    );
  }

  group('NowPlayingPage Adaptive Controls', () {
    testWidgets(
      'renders borderless Liquid Glass controls on iOS without background plates',
      (tester) async {
        await tester.pumpWidget(buildWidget(platform: TargetPlatform.iOS));
        await tester.pumpAndSettle();

        // On iOS, media controls do not have filled button backgrounds
        expect(find.byType(FilledButton), findsNothing);

        // Play/pause is a clean, borderless IconButton
        final playPauseIcon = find.byIcon(Icons.pause);
        expect(playPauseIcon, findsOneWidget);

        await tester.tap(playPauseIcon);
        verify(() => playerBloc.add(const PlayerPlayPauseToggled())).called(1);
      },
    );

    testWidgets('renders standard Material 3 FilledButton on Android', (
      tester,
    ) async {
      await tester.pumpWidget(buildWidget(platform: TargetPlatform.android));
      await tester.pumpAndSettle();

      expect(find.byType(FilledButton), findsOneWidget);

      await tester.tap(find.byType(FilledButton));
      verify(() => playerBloc.add(const PlayerPlayPauseToggled())).called(1);
    });
  });
}
