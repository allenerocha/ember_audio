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
import 'package:locale_sweep/locale_sweep.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerBloc extends Mock implements PlayerBloc {}

class MockMixtapeBloc extends Mock implements MixtapeBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    QueueBottomSheet.enableAnimations = false;
  });

  tearDownAll(() {
    QueueBottomSheet.enableAnimations = true;
  });

  late MockPlayerBloc populatedPlayerBloc;
  late MockPlayerBloc emptyPlayerBloc;
  late MockMixtapeBloc mixtapeBloc;

  final sampleTracks = [
    Track(
      id: 'track_1',
      title: 'The Fall',
      artist: '3TEETH',
      album: 'Metawar',
      durationMs: 243000,
      format: 'flac',
      source: TrackSource.local,
      createdAt: DateTime(2026, 1, 1),
      path: '/music/the_fall.flac',
    ),
    Track(
      id: 'track_2',
      title: 'Affluenza',
      artist: '3TEETH',
      album: 'Metawar',
      durationMs: 217000,
      format: 'flac',
      source: TrackSource.local,
      createdAt: DateTime(2026, 1, 1),
      path: '/music/affluenza.flac',
    ),
    Track(
      id: 'track_3',
      title: 'EXXOST',
      artist: '3TEETH',
      album: 'Metawar',
      durationMs: 191000,
      format: 'flac',
      source: TrackSource.local,
      createdAt: DateTime(2026, 1, 1),
      path: '/music/exxost.flac',
    ),
  ];

  setUp(() {
    mixtapeBloc = MockMixtapeBloc();
    when(() => mixtapeBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => mixtapeBloc.state).thenReturn(const MixtapeState());

    populatedPlayerBloc = MockPlayerBloc();
    when(
      () => populatedPlayerBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => populatedPlayerBloc.state).thenReturn(
      PlayerViewState(
        currentTrack: sampleTracks.first,
        queue: sampleTracks,
        isPlaying: true,
      ),
    );

    emptyPlayerBloc = MockPlayerBloc();
    when(() => emptyPlayerBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => emptyPlayerBloc.state).thenReturn(
      const PlayerViewState(currentTrack: null, queue: [], isPlaying: false),
    );
  });

  Widget wrapInOverlay(Widget child) {
    return Overlay(
      initialEntries: [
        OverlayEntry(builder: (context) => Material(child: child)),
      ],
    );
  }

  sweepTest(
    'queue_bottom_sheet_populated',
    builder: () => MultiBlocProvider(
      providers: [
        BlocProvider<PlayerBloc>.value(value: populatedPlayerBloc),
        BlocProvider<MixtapeBloc>.value(value: mixtapeBloc),
      ],
      child: wrapInOverlay(const QueueBottomSheet()),
    ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    locales: ['en', 'de', 'es', 'fr', 'ja', 'ko', 'ru', 'zh'],
    textScales: [1.0, 1.5, 2.0],
    viewports: [ViewportPreset.phone, ViewportPreset.tablet],
    darkMode: true,
    compareScreenshots: false,
    captureScreenshots: false,
    arbDir: 'lib/l10n',
    // Dynamic track titles intentionally ellipsis-truncate in queue rows.
    ignoreTruncation: [
      TruncationIgnores.byText(RegExp(r'^(The Fall|Affluenza|EXXOST)$')),
    ],
  );

  sweepTest(
    'queue_bottom_sheet_empty',
    builder: () => MultiBlocProvider(
      providers: [
        BlocProvider<PlayerBloc>.value(value: emptyPlayerBloc),
        BlocProvider<MixtapeBloc>.value(value: mixtapeBloc),
      ],
      child: wrapInOverlay(const QueueBottomSheet()),
    ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    locales: ['en', 'de', 'es', 'fr', 'ja', 'ko', 'ru', 'zh'],
    textScales: [1.0, 1.5, 2.0],
    viewports: [ViewportPreset.phone, ViewportPreset.tablet],
    darkMode: true,
    compareScreenshots: false,
    captureScreenshots: false,
    arbDir: 'lib/l10n',
  );
}
