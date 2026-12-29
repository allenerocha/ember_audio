// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/player/presentation/widgets/mini_player_bar.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerBloc extends Mock implements PlayerBloc {}

void main() {
  late MockPlayerBloc playerBloc;

  setUp(() {
    playerBloc = MockPlayerBloc();
    when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());
  });

  Widget buildMiniPlayer({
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
        body: BlocProvider<PlayerBloc>.value(
          value: playerBloc,
          child: const MiniPlayerBar(),
        ),
      ),
    );
  }

  testWidgets(
    'shows highQualityOff badge in miniplayer when streaming transcoded 320kbps MP3',
    (tester) async {
      // Original remote track in library/queue is FLAC (isHighQuality = true)
      final queueTrack = Track(
        id: 'remote_1',
        title: 'Lossless Remote Track',
        artist: 'Test Artist',
        album: 'Test Album',
        path: 'remote://server1/music/track.flac',
        format: 'flac',
        source: TrackSource.remote,
        durationMs: 180000,
        createdAt: DateTime.now(),
      );

      // Current playing track reflects server-side 320kbps MP3 transcoding (isHighQuality = false)
      final transcodedTrack = queueTrack.copyWith(format: 'mp3', bitrate: 320);

      await tester.pumpWidget(
        buildMiniPlayer(currentTrack: transcodedTrack, queue: [queueTrack]),
      );
      await tester.pump();

      // Miniplayer should reflect the transcoded stream quality (highQualityOff), not the raw queue FLAC format
      expect(find.byIcon(Icons.high_quality), findsNothing);
      expect(find.byType(SvgPicture), findsWidgets);
      final tooltipFinder = find.byTooltip('320 kbps');
      expect(tooltipFinder, findsOneWidget);
    },
  );

  testWidgets(
    'shows high_quality icon in miniplayer when streaming lossless FLAC',
    (tester) async {
      final losslessTrack = Track(
        id: 'remote_2',
        title: 'Lossless Track',
        artist: 'Test Artist',
        album: 'Test Album',
        path: 'remote://server1/music/track.flac',
        format: 'flac',
        source: TrackSource.remote,
        durationMs: 180000,
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(
        buildMiniPlayer(currentTrack: losslessTrack, queue: [losslessTrack]),
      );
      await tester.pump();

      expect(find.byIcon(Icons.high_quality), findsOneWidget);
    },
  );
}
