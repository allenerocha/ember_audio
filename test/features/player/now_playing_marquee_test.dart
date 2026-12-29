// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/pages/now_playing_page.dart';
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

  Widget buildPage(Track track, {double width = 400, double height = 800}) {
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

  testWidgets('BouncingMarqueeText isolated test - short text does not marquee', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            child: BouncingMarqueeText(
              text: 'Queen',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // When text does not overflow, it renders simple Text widget without SingleChildScrollView
    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.text('Queen'), findsOneWidget);
  });

  testWidgets('BouncingMarqueeText isolated test - long text marquees', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 100,
            child: BouncingMarqueeText(
              text: 'A very long text that definitely overflows 100 pixels',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // When text overflows, it renders SingleChildScrollView for scrolling
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('BouncingMarqueeText does not crash when updated with new text', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 100,
            child: BouncingMarqueeText(
              text:
                  'Initial very long text that definitely overflows 100 pixels',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Update with new long text to test re-creation of animation
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 100,
            child: BouncingMarqueeText(
              text:
                  'Second very long track title that also overflows and recreates ticker',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('NowPlayingPage with long title and short artist', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final track = Track(
      id: '1',
      title:
          'A Very Long Track Title That Definitely Exceeds The Maximum Screen Width And Needs Marquee',
      artist: 'Queen',
      album: 'A Night at the Opera',
      durationMs: 240000,
      format: 'mp3',
      source: TrackSource.local,
      createdAt: DateTime.now(),
      path: '/path/to/song.mp3',
    );

    await tester.pumpWidget(buildPage(track));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Find all BouncingMarqueeText widgets
    final artistMarquee = find.ancestor(
      of: find.text('Queen'),
      matching: find.byType(BouncingMarqueeText),
    );
    expect(artistMarquee, findsOneWidget);

    // Artist text does not overflow and therefore has no descendant SingleChildScrollView
    final artistScroller = find.descendant(
      of: artistMarquee,
      matching: find.byType(SingleChildScrollView),
    );
    expect(artistScroller, findsNothing);
  });

  testWidgets('NowPlayingPage landscape mode centers title and artist', (
    tester,
  ) async {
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

    final titleFinder = find.text('Bohemian Rhapsody');
    final artistFinder = find.text('Queen');

    expect(titleFinder, findsOneWidget);
    expect(artistFinder, findsOneWidget);

    // Verify title and artist rows are inside Center widgets
    final titleCenter = find.ancestor(
      of: titleFinder,
      matching: find.byType(Center),
    );
    expect(titleCenter, findsWidgets);

    final artistCenter = find.ancestor(
      of: artistFinder,
      matching: find.byType(Center),
    );
    expect(artistCenter, findsWidgets);
  });
}
