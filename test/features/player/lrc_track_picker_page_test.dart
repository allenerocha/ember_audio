// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/lyric.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/lyrics_repository.dart';
import 'package:ember_audio/features/player/presentation/pages/lrc_track_picker_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockLyricsRepository extends Mock implements LyricsRepository {}

Track _makeTrack({
  required String id,
  required String title,
  required String artist,
  String album = 'Album',
  int durationMs = 240000,
}) {
  return Track(
    id: id,
    path: '/music/$title.mp3',
    title: title,
    artist: artist,
    album: album,
    durationMs: durationMs,
    format: 'mp3',
    source: .local,
    createdAt: DateTime(2024),
  );
}

void main() {
  late MockLibraryRepository libraryRepository;
  late MockLyricsRepository lyricsRepository;

  final testTracks = [
    _makeTrack(id: '1', title: 'Fire Song', artist: 'Artist A'),
    _makeTrack(id: '2', title: 'Water Dream', artist: 'Artist B'),
    _makeTrack(id: '3', title: 'Earth Beat', artist: 'Artist C'),
  ];

  setUpAll(() {
    registerFallbackValue(
      _makeTrack(id: 'fb', title: 'Fallback', artist: 'Fallback'),
    );
  });

  setUp(() {
    libraryRepository = MockLibraryRepository();
    lyricsRepository = MockLyricsRepository();

    // Reset GetIt and register mocks
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    if (getIt.isRegistered<LyricsRepository>()) {
      getIt.unregister<LyricsRepository>();
    }
    getIt.registerSingleton<LibraryRepository>(libraryRepository);
    getIt.registerSingleton<LyricsRepository>(lyricsRepository);

    when(
      () => libraryRepository.getTracks(),
    ).thenAnswer((_) async => Success(testTracks));
  });

  tearDown(() {
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    if (getIt.isRegistered<LyricsRepository>()) {
      getIt.unregister<LyricsRepository>();
    }
  });

  Widget buildSubject() {
    return const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: LrcTrackPickerPage(lrcFilePath: '/tmp/test.lrc'),
    );
  }

  testWidgets('renders file name and all tracks', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    // LRC file name is displayed
    expect(find.text('test.lrc'), findsOneWidget);

    // All tracks are listed
    expect(find.text('Fire Song'), findsOneWidget);
    expect(find.text('Water Dream'), findsOneWidget);
    expect(find.text('Earth Beat'), findsOneWidget);
  });

  testWidgets('search filters tracks by title', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    // Type a search query
    await tester.enterText(find.byType(TextField), 'Fire');
    await tester.pumpAndSettle();

    // Only matching track should be visible
    expect(find.text('Fire Song'), findsOneWidget);
    expect(find.text('Water Dream'), findsNothing);
    expect(find.text('Earth Beat'), findsNothing);
  });

  testWidgets('search filters tracks by artist', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Artist B');
    await tester.pumpAndSettle();

    expect(find.text('Fire Song'), findsNothing);
    expect(find.text('Water Dream'), findsOneWidget);
    expect(find.text('Earth Beat'), findsNothing);
  });

  testWidgets('tapping a track calls setLyricsFileForTrack and pops', (
    tester,
  ) async {
    final parsedLyrics = LrcParser.parse('[00:00.00]Test line');
    when(
      () => lyricsRepository.setLyricsFileForTrack(any(), any()),
    ).thenAnswer((_) async => Success(parsedLyrics));

    // Wrap in a Navigator so pop works
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        const LrcTrackPickerPage(lrcFilePath: '/tmp/test.lrc'),
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    // Navigate to the picker
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    // Tap the first track
    await tester.tap(find.text('Fire Song'));
    await tester.pumpAndSettle();

    verify(
      () => lyricsRepository.setLyricsFileForTrack(
        any(that: predicate<Track>((t) => t.id == '1')),
        '/tmp/test.lrc',
      ),
    ).called(1);

    // Verify we popped back
    expect(find.text('Fire Song'), findsNothing);
    expect(find.text('Open'), findsOneWidget);
  });

  testWidgets('shows empty state when no tracks in library', (tester) async {
    when(
      () => libraryRepository.getTracks(),
    ).thenAnswer((_) async => const Success([]));

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('No tracks in library'), findsOneWidget);
  });

  testWidgets('shows no-match message when search has no results', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'zzz_nonexistent');
    await tester.pumpAndSettle();

    expect(find.textContaining('No tracks match'), findsOneWidget);
  });
}
