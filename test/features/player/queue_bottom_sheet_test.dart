// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/widgets/queue_bottom_sheet.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerBloc extends Mock implements PlayerBloc {}

class MockMixtapeBloc extends Mock implements MixtapeBloc {}

void main() {
  late MockPlayerBloc playerBloc;
  late MockMixtapeBloc mixtapeBloc;

  setUpAll(() {
    registerFallbackValue(const PlayerQueueItemRemoved(0));
    registerFallbackValue(const PlayerQueueReordered(0, 0));
  });

  setUp(() {
    playerBloc = MockPlayerBloc();
    when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());
    mixtapeBloc = MockMixtapeBloc();
    when(() => mixtapeBloc.state).thenReturn(const MixtapeState());
    when(() => mixtapeBloc.stream).thenAnswer((_) => const Stream.empty());
  });

  final track1 = Track(
    id: 'track_1',
    title: 'Track One',
    artist: 'Artist One',
    album: 'Album One',
    path: 'remote://server1/track1.flac',
    format: 'flac',
    source: TrackSource.remote,
    durationMs: 180000,
    createdAt: DateTime.now(),
  );

  final track2 = Track(
    id: 'track_2',
    title: 'Track Two',
    artist: 'Artist Two',
    album: 'Album Two',
    path: 'remote://server1/track2.flac',
    format: 'flac',
    source: TrackSource.remote,
    durationMs: 200000,
    createdAt: DateTime.now(),
  );

  final track3 = Track(
    id: 'track_3',
    title: 'Track Three',
    artist: 'Artist Three',
    album: 'Album Three',
    path: 'remote://server1/track3.mp3',
    format: 'mp3',
    bitrate: 128,
    source: TrackSource.remote,
    durationMs: 220000,
    createdAt: DateTime.now(),
  );

  Widget buildQueueSheet({
    required Track currentTrack,
    required List<Track> queue,
  }) {
    when(() => playerBloc.state).thenReturn(
      PlayerViewState(
        currentTrack: currentTrack,
        queue: queue,
        isPlaying: true,
      ),
    );

    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: MultiBlocProvider(
          providers: [
            BlocProvider<PlayerBloc>.value(value: playerBloc),
            BlocProvider<MixtapeBloc>.value(value: mixtapeBloc),
          ],
          child: const QueueBottomSheet(isSideSheet: true),
        ),
      ),
    );
  }

  testWidgets(
    'uses ReorderableDelayedDragStartListener for drag reordering in the queue',
    (tester) async {
      await tester.pumpWidget(
        buildQueueSheet(currentTrack: track1, queue: [track1, track2, track3]),
      );
      await tester.pump();

      // Should find ReorderableDelayedDragStartListener widgets (not ReorderableDragStartListener)
      expect(find.byType(ReorderableDelayedDragStartListener), findsWidgets);
      expect(
        find.byWidgetPredicate(
          (w) => w.runtimeType == ReorderableDragStartListener,
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'shows high_quality icon only on current track and hides it on other tracks in queue',
    (tester) async {
      await tester.pumpWidget(
        buildQueueSheet(currentTrack: track1, queue: [track1, track2, track3]),
      );
      await tester.pump();

      // track1 is currentTrack (FLAC -> isHighQuality = true)
      // track2 is also FLAC, but not currentTrack -> quality icon must be hidden
      // track3 is 128kbps MP3 (isHighQuality = false) -> highQualityOff must be hidden
      expect(find.byIcon(Icons.high_quality), findsOneWidget);
    },
  );

  testWidgets('swiping right-to-left dispatches PlayerQueueItemRemoved', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildQueueSheet(currentTrack: track1, queue: [track1, track2, track3]),
    );
    await tester.pump();

    // Swipe track2 (index 1 in queue, non-current) from right to left
    final track2Finder = find.text('Track Two');
    expect(track2Finder, findsOneWidget);

    await tester.drag(track2Finder, const Offset(-500, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    verify(() => playerBloc.add(const PlayerQueueItemRemoved(1))).called(1);
  });

  testWidgets(
    'swiping left-to-right dispatches PlayerQueueReordered (to top of queue)',
    (tester) async {
      await tester.pumpWidget(
        buildQueueSheet(currentTrack: track1, queue: [track1, track2, track3]),
      );
      await tester.pump();

      // Swipe track3 (index 2 in queue, non-current) from left to right
      final track3Finder = find.text('Track Three');
      expect(track3Finder, findsOneWidget);

      await tester.drag(track3Finder, const Offset(500, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Target index for play next is currentIndex + 1 = 1
      verify(() => playerBloc.add(const PlayerQueueReordered(2, 1))).called(1);
    },
  );
}
