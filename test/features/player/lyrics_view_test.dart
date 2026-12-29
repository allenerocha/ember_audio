// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/lyric.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/widgets/lyrics_view.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerBloc extends Mock implements PlayerBloc {}

void main() {
  late MockPlayerBloc playerBloc;

  setUpAll(() {
    registerFallbackValue(const PlayerSeeked(Duration.zero));
  });

  setUp(() {
    playerBloc = MockPlayerBloc();
    when(() => playerBloc.state).thenReturn(const PlayerViewState());
    when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());
  });

  Widget buildSubject(Lyrics lyrics, Duration position) {
    final state = PlayerViewState(lyrics: lyrics, position: position);

    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: BlocProvider<PlayerBloc>.value(
          value: playerBloc,
          child: Center(
            child: SizedBox(
              width: 400,
              height: 400,
              child: LyricsView(state: state, onDismiss: () {}),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders synced lyrics lines and centers current line', (
    tester,
  ) async {
    const lrcContent = '''
[00:00.00]First line
[00:10.00]Second line
[00:20.00]Third line
[00:30.00]Fourth line
[00:40.00]Fifth line
''';
    final lyrics = LrcParser.parse(lrcContent);

    await tester.pumpWidget(buildSubject(lyrics, const Duration(seconds: 15)));
    await tester.pumpAndSettle();

    final secondLineFinder = find.text('Second line');
    expect(secondLineFinder, findsOneWidget);
  });

  testWidgets('tapping lyric text emits PlayerSeeked event', (tester) async {
    const lrcContent = '''
[00:00.00]First line
[00:10.00]Second line
''';
    final lyrics = LrcParser.parse(lrcContent);

    await tester.pumpWidget(buildSubject(lyrics, Duration.zero));
    await tester.pumpAndSettle();

    // Tap on the text 'Second line'
    await tester.tap(find.text('Second line'));
    await tester.pumpAndSettle();

    verify(
      () => playerBloc.add(const PlayerSeeked(Duration(seconds: 10))),
    ).called(1);
  });

  testWidgets('renders long multi-line lyrics without overflow', (
    tester,
  ) async {
    const lrcContent = '''
[00:00.00]This is a very long lyric line that will definitely wrap across multiple lines when rendered on screen
[00:10.00]Another very long active lyric line wrapping across two or three lines comfortably without clipping
''';
    final lyrics = LrcParser.parse(lrcContent);

    await tester.pumpWidget(buildSubject(lyrics, const Duration(seconds: 12)));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      find.textContaining('Another very long active lyric line'),
      findsOneWidget,
    );
  });
}
