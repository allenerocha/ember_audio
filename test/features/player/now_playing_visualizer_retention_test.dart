// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/widgets/audio_visualizer.dart';
import 'package:ember_audio/features/player/presentation/widgets/now_playing_surface.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerBloc extends Mock implements PlayerBloc {}

void main() {
  late MockPlayerBloc playerBloc;

  setUp(() {
    playerBloc = MockPlayerBloc();
    when(() => playerBloc.state).thenReturn(const PlayerViewState());
    when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());
  });

  Track createTrack({
    required String id,
    required String title,
    String? artwork,
  }) {
    return Track(
      id: id,
      path: '/path/$id.mp3',
      title: title,
      artist: 'Artist',
      album: 'Album',
      durationMs: 200000,
      format: 'mp3',
      source: .local,
      createdAt: DateTime.utc(2026),
      artworkPath: artwork,
    );
  }

  Widget buildWidget(PlayerViewState state) {
    return BlocProvider<PlayerBloc>.value(
      value: playerBloc,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 400,
            child: NowPlayingSurface(state: state),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'NowPlayingSurface displays Bars visualizer when visualizerStyle is bars and preserves it when track changes',
    (tester) async {
      final track1 = createTrack(
        id: '1',
        title: 'Track 1',
        artwork: '/art1.jpg',
      );
      final track2 = createTrack(
        id: '2',
        title: 'Track 2',
        artwork: '/art2.jpg',
      );

      final state1 = PlayerViewState(
        currentTrack: track1,
        queue: [track1, track2],
        displayMode: NowPlayingDisplayMode.visualizer,
        visualizerStyle: VisualizerStyle.bars,
      );

      await tester.pumpWidget(buildWidget(state1));
      await tester.pumpAndSettle();

      // Visualizer is rendered with style bars
      expect(find.byType(AudioVisualizer), findsOneWidget);
      final visualizerWidget = tester.widget<AudioVisualizer>(
        find.byType(AudioVisualizer),
      );
      expect(visualizerWidget.style, VisualizerStyle.bars);

      // Now track changes to track2 while keeping displayMode.visualizer
      final state2 = PlayerViewState(
        currentTrack: track2,
        queue: [track1, track2],
        displayMode: NowPlayingDisplayMode.visualizer,
        visualizerStyle: VisualizerStyle.bars,
      );

      await tester.pumpWidget(buildWidget(state2));
      await tester.pumpAndSettle();

      // The visualizer remains open on bars for track2
      expect(find.byType(AudioVisualizer), findsOneWidget);
      final visualizerWidgetAfter = tester.widget<AudioVisualizer>(
        find.byType(AudioVisualizer),
      );
      expect(visualizerWidgetAfter.style, VisualizerStyle.bars);
    },
  );

  testWidgets(
    'NowPlayingSurface displays Waveform visualizer when visualizerStyle is waveform and preserves it when track changes',
    (tester) async {
      final track1 = createTrack(
        id: '1',
        title: 'Track 1',
        artwork: '/art1.jpg',
      );
      final track2 = createTrack(
        id: '2',
        title: 'Track 2',
        artwork: '/art2.jpg',
      );

      final state1 = PlayerViewState(
        currentTrack: track1,
        queue: [track1, track2],
        displayMode: NowPlayingDisplayMode.visualizer,
        visualizerStyle: VisualizerStyle.waveform,
      );

      await tester.pumpWidget(buildWidget(state1));
      await tester.pumpAndSettle();

      expect(find.byType(AudioVisualizer), findsOneWidget);
      final visualizerWidget = tester.widget<AudioVisualizer>(
        find.byType(AudioVisualizer),
      );
      expect(visualizerWidget.style, VisualizerStyle.waveform);

      final state2 = PlayerViewState(
        currentTrack: track2,
        queue: [track1, track2],
        displayMode: NowPlayingDisplayMode.visualizer,
        visualizerStyle: VisualizerStyle.waveform,
      );

      await tester.pumpWidget(buildWidget(state2));
      await tester.pumpAndSettle();

      expect(find.byType(AudioVisualizer), findsOneWidget);
      final visualizerWidgetAfter = tester.widget<AudioVisualizer>(
        find.byType(AudioVisualizer),
      );
      expect(visualizerWidgetAfter.style, VisualizerStyle.waveform);
    },
  );

  testWidgets(
    'NowPlayingSurface displays Album Art Bars visualizer (page 1) when visualizerStyle is albumArtBars and preserves it when track changes',
    (tester) async {
      final track1 = createTrack(
        id: '1',
        title: 'Track 1',
        artwork: '/art1.jpg',
      );
      final track2 = createTrack(
        id: '2',
        title: 'Track 2',
        artwork: '/art2.jpg',
      );

      final state1 = PlayerViewState(
        currentTrack: track1,
        queue: [track1, track2],
        displayMode: NowPlayingDisplayMode.visualizer,
        visualizerStyle: VisualizerStyle.albumArtBars,
      );

      await tester.pumpWidget(buildWidget(state1));
      await tester.pumpAndSettle();

      expect(find.byType(AudioVisualizer), findsOneWidget);
      final visualizerWidget = tester.widget<AudioVisualizer>(
        find.byType(AudioVisualizer),
      );
      expect(visualizerWidget.style, VisualizerStyle.albumArtBars);

      final state2 = PlayerViewState(
        currentTrack: track2,
        queue: [track1, track2],
        displayMode: NowPlayingDisplayMode.visualizer,
        visualizerStyle: VisualizerStyle.albumArtBars,
      );

      await tester.pumpWidget(buildWidget(state2));
      await tester.pumpAndSettle();

      expect(find.byType(AudioVisualizer), findsOneWidget);
      final visualizerWidgetAfter = tester.widget<AudioVisualizer>(
        find.byType(AudioVisualizer),
      );
      expect(visualizerWidgetAfter.style, VisualizerStyle.albumArtBars);
    },
  );
}
