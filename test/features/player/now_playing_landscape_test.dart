// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/pages/now_playing_page.dart';
import 'package:ember_audio/features/player/presentation/widgets/now_playing_surface.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerRepository extends Mock implements PlayerRepository {}

class MockPlayerBloc extends Mock implements PlayerBloc {}

class MockSettingsBloc extends Mock implements SettingsBloc {}

void main() {
  late MockPlayerRepository playerRepository;
  late MockPlayerBloc playerBloc;
  late MockSettingsBloc settingsBloc;

  setUp(() {
    playerRepository = MockPlayerRepository();
    playerBloc = MockPlayerBloc();
    settingsBloc = MockSettingsBloc();
    when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => settingsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => settingsBloc.state).thenReturn(const SettingsState());
  });

  Widget buildPage(Track track, {double width = 800, double height = 400}) {
    when(
      () => playerBloc.state,
    ).thenReturn(PlayerViewState(currentTrack: track, isPlaying: true));

    return MultiBlocProvider(
      providers: [
        BlocProvider<PlayerBloc>.value(value: playerBloc),
        BlocProvider<SettingsBloc>.value(value: settingsBloc),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            width: width,
            height: height,
            child: NowPlayingPage(
              playerRepository: playerRepository,
              onCollapse: () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'NowPlayingPage in landscape mode renders NowPlayingSurface as a square',
    (tester) async {
      tester.view.physicalSize = const Size(800, 400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final track = Track(
        id: '1',
        title: 'Bohemian Rhapsody',
        artist: 'Queen',
        album: 'A Night at the Opera',
        durationMs: 240000,
        format: 'mp3',
        source: TrackSource.local,
        createdAt: DateTime.now(),
        path: '/path/to/song.mp3',
      );

      await tester.pumpWidget(buildPage(track, width: 800, height: 400));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final surfaceFinder = find.byType(NowPlayingSurface);
      expect(surfaceFinder, findsOneWidget);

      final surfaceSize = tester.getSize(surfaceFinder);
      // In landscape mode, NowPlayingSurface must be a square (equal width and height)
      expect(surfaceSize.width, equals(surfaceSize.height));
      expect(surfaceSize.width, isPositive);
    },
  );

  testWidgets(
    'NowPlayingPage in tablet landscape (1024x768) renders square album art',
    (tester) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final track = Track(
        id: '2',
        title: 'Hotel California',
        artist: 'Eagles',
        album: 'Hotel California',
        durationMs: 390000,
        format: 'flac',
        source: TrackSource.local,
        createdAt: DateTime.now(),
        path: '/path/to/hotel.flac',
      );

      await tester.pumpWidget(buildPage(track, width: 1024, height: 768));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final surfaceFinder = find.byType(NowPlayingSurface);
      expect(surfaceFinder, findsOneWidget);

      final surfaceSize = tester.getSize(surfaceFinder);
      expect(surfaceSize.width, equals(surfaceSize.height));
    },
  );
}
