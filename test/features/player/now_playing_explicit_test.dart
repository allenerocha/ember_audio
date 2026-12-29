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

  testWidgets('NowPlayingPage shows explicit icon for explicit remote track', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final track = Track(
      id: 'remote_1',
      title: 'Explicit Song',
      artist: 'Explicit Artist',
      album: 'Explicit Album',
      durationMs: 180000,
      format: 'flac',
      source: TrackSource.remote,
      path: 'remote://server1/song.flac',
      createdAt: DateTime.now(),
      isExplicit: true,
    );

    await tester.pumpWidget(buildPage(track));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byIcon(Icons.explicit), findsOneWidget);
  });
}
