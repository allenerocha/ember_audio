// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/widgets/mini_player_bar.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locale_sweep/locale_sweep.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerBloc extends Mock implements PlayerBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockPlayerBloc playingPlayerBloc;
  late MockPlayerBloc pausedPlayerBloc;

  final sampleTrack = Track(
    id: 'track_1',
    title: 'The Fall',
    artist: '3TEETH',
    album: 'Metawar',
    durationMs: 243000,
    format: 'flac',
    bitrate: 1045,
    isExplicit: true,
    isFavorite: true,
    source: TrackSource.local,
    createdAt: DateTime(2026, 1, 1),
    path: '/music/the_fall.flac',
  );

  setUp(() {
    playingPlayerBloc = MockPlayerBloc();
    when(
      () => playingPlayerBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => playingPlayerBloc.state).thenReturn(
      PlayerViewState(
        currentTrack: sampleTrack,
        queue: [sampleTrack],
        isPlaying: true,
        position: const Duration(seconds: 45),
        duration: const Duration(seconds: 243),
      ),
    );

    pausedPlayerBloc = MockPlayerBloc();
    when(() => pausedPlayerBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => pausedPlayerBloc.state).thenReturn(
      PlayerViewState(
        currentTrack: sampleTrack.copyWith(
          isExplicit: false,
          isFavorite: false,
        ),
        queue: [sampleTrack],
        isPlaying: false,
        position: Duration.zero,
        duration: const Duration(seconds: 243),
      ),
    );
  });

  Widget wrapInOverlay(Widget child) {
    return Overlay(
      initialEntries: [
        OverlayEntry(
          builder: (context) =>
              Material(child: Scaffold(bottomNavigationBar: child)),
        ),
      ],
    );
  }

  sweepTest(
    'mini_player_bar_playing',
    builder: () => BlocProvider<PlayerBloc>.value(
      value: playingPlayerBloc,
      child: wrapInOverlay(const MiniPlayerBar(onTap: _noop)),
    ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    locales: ['en', 'de', 'es', 'fr', 'ja', 'ko', 'ru', 'zh'],
    textScales: [1.0, 1.5, 2.0],
    viewports: [ViewportPreset.phone, ViewportPreset.tablet],
    darkMode: true,
    compareScreenshots: false,
    captureScreenshots: false,
    arbDir: 'lib/l10n',
    // Dynamic track title & artist intentionally ellipsis-truncate in MiniPlayerBar.
    ignoreTruncation: [
      TruncationIgnores.byText(RegExp(r'^(The Fall|3TEETH)$')),
    ],
  );

  sweepTest(
    'mini_player_bar_paused',
    builder: () => BlocProvider<PlayerBloc>.value(
      value: pausedPlayerBloc,
      child: wrapInOverlay(const MiniPlayerBar(onTap: _noop)),
    ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    locales: ['en', 'de', 'es', 'fr', 'ja', 'ko', 'ru', 'zh'],
    textScales: [1.0, 1.5, 2.0],
    viewports: [ViewportPreset.phone, ViewportPreset.tablet],
    darkMode: true,
    compareScreenshots: false,
    captureScreenshots: false,
    arbDir: 'lib/l10n',
    // Dynamic track title & artist intentionally ellipsis-truncate in MiniPlayerBar.
    ignoreTruncation: [
      TruncationIgnores.byText(RegExp(r'^(The Fall|3TEETH)$')),
    ],
  );
}

void _noop() {}
