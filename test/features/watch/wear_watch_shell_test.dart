// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/utils/device_form_factor.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/watch/presentation/widgets/wear_watch_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

class MockLibraryBloc extends MockBloc<LibraryEvent, LibraryState>
    implements LibraryBloc {}

void main() {
  group('DeviceFormFactor', () {
    testWidgets('isWatch returns true for smartwatch screen viewports', (
      tester,
    ) async {
      bool? isWatch;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(227, 227)),
          child: Builder(
            builder: (context) {
              isWatch = DeviceFormFactor.isWatch(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(isWatch, isTrue);
    });

    testWidgets('isWatch returns false for mobile phone screen viewports', (
      tester,
    ) async {
      bool? isWatch;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: Builder(
            builder: (context) {
              isWatch = DeviceFormFactor.isWatch(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(isWatch, isFalse);
    });
  });

  group('WearWatchShell', () {
    late MockPlayerBloc playerBloc;
    late MockLibraryBloc libraryBloc;

    final testTrack = Track(
      id: 'track-1',
      title: 'Solar Echoes',
      artist: 'Lunar Pulse',
      album: 'Cosmic Journey',
      path: '/music/solar_echoes.mp3',
      format: 'mp3',
      source: TrackSource.local,
      durationMs: 210000,
      createdAt: DateTime.now(),
    );

    setUp(() {
      playerBloc = MockPlayerBloc();
      libraryBloc = MockLibraryBloc();

      when(() => libraryBloc.state).thenReturn(const LibraryState());
    });

    testWidgets('renders track title, artist, progress, and controls', (
      tester,
    ) async {
      when(() => playerBloc.state).thenReturn(
        PlayerViewState(
          currentTrack: testTrack,
          isPlaying: true,
          position: const Duration(minutes: 1, seconds: 15),
          duration: const Duration(minutes: 3, seconds: 30),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MultiBlocProvider(
            providers: [
              BlocProvider<PlayerBloc>.value(value: playerBloc),
              BlocProvider<LibraryBloc>.value(value: libraryBloc),
            ],
            child: const MediaQuery(
              data: MediaQueryData(size: Size(227, 227)),
              child: WearWatchShell(),
            ),
          ),
        ),
      );

      // Verify Ember Branding
      expect(find.text('EMBER'), findsOneWidget);
      expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);

      // Verify Track Info
      expect(find.text('Solar Echoes'), findsOneWidget);
      expect(find.text('Lunar Pulse'), findsOneWidget);

      // Verify Formatted Position and Duration
      expect(find.text('1:15'), findsOneWidget);
      expect(find.text('3:30'), findsOneWidget);

      // Verify Controls
      expect(find.byIcon(Icons.skip_previous_rounded), findsOneWidget);
      expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
      expect(find.byIcon(Icons.skip_next_rounded), findsOneWidget);
    });

    testWidgets('taps trigger corresponding PlayerBloc events', (tester) async {
      when(() => playerBloc.state).thenReturn(
        PlayerViewState(
          currentTrack: testTrack,
          isPlaying: false,
          position: Duration.zero,
          duration: const Duration(minutes: 3, seconds: 30),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MultiBlocProvider(
            providers: [
              BlocProvider<PlayerBloc>.value(value: playerBloc),
              BlocProvider<LibraryBloc>.value(value: libraryBloc),
            ],
            child: const MediaQuery(
              data: MediaQueryData(size: Size(227, 227)),
              child: WearWatchShell(),
            ),
          ),
        ),
      );

      // Tap Play
      await tester.tap(find.byIcon(Icons.play_arrow_rounded));
      verify(() => playerBloc.add(const PlayerPlayPauseToggled())).called(1);

      // Tap Previous
      await tester.tap(find.byIcon(Icons.skip_previous_rounded));
      verify(() => playerBloc.add(const PlayerPreviousRequested())).called(1);

      // Tap Next
      await tester.tap(find.byIcon(Icons.skip_next_rounded));
      verify(() => playerBloc.add(const PlayerNextRequested())).called(1);
    });
  });
}
