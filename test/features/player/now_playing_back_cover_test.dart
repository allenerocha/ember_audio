// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/widgets/fade_widget.dart';

import 'package:ember_audio/core/services/artwork_extractor.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/widgets/now_playing_surface.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;

class MockPlayerBloc extends Mock implements PlayerBloc {}

void main() {
  late MockPlayerBloc playerBloc;
  late Directory tempDir;

  setUp(() async {
    playerBloc = MockPlayerBloc();
    when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());
    tempDir = await Directory.systemTemp.createTemp('now_playing_back_art_');
    ArtworkExtractor.clearBackArtCache();
  });

  tearDown(() async {
    ArtworkExtractor.clearBackArtCache();
    if (tempDir.existsSync()) {
      try {
        await tempDir.delete(recursive: true);
      } catch (_) {}
    }
  });

  Widget buildWidget(PlayerViewState state) {
    when(() => playerBloc.state).thenReturn(state);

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
    'renders front cover without flip badge when no back cover exists',
    (tester) async {
      final frontFile = File(p.join(tempDir.path, 'front.jpg'))
        ..writeAsStringSync('front');
      final audioFile = File(p.join(tempDir.path, 'song.mp3'))..createSync();

      final track = Track(
        id: 'track_no_back',
        title: 'Solo Front',
        artist: 'Artist',
        album: 'Album',
        durationMs: 180000,
        format: 'mp3',
        source: TrackSource.local,
        createdAt: DateTime.now(),
        path: audioFile.path,
        artworkPath: frontFile.path,
      );

      final state = PlayerViewState(
        currentTrack: track,
        displayMode: NowPlayingDisplayMode.artwork,
      );

      await tester.pumpWidget(buildWidget(state));
      await tester.pumpAndSettle();

      expect(find.byType(NowPlayingSurface), findsOneWidget);
      // No flip badge should be shown
      expect(find.byIcon(Icons.flip_to_back_rounded), findsNothing);
      expect(find.byIcon(Icons.flip_to_front_rounded), findsNothing);

      // Tapping should not crash or trigger animation
      await tester.tap(find.byType(NowPlayingSurface));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.flip_to_front_rounded), findsNothing);
    },
  );

  testWidgets(
    'taps front cover art to flip to back cover and back to front when back cover exists',
    (tester) async {
      final albumDir = Directory(p.join(tempDir.path, 'album_with_back'))
        ..createSync();
      final frontFile = File(p.join(albumDir.path, 'front.jpg'))
        ..writeAsStringSync('front_bytes');
      File(p.join(albumDir.path, 'back.jpg')).writeAsStringSync('back_bytes');
      final audioFile = File(p.join(albumDir.path, '01_song.mp3'))
        ..createSync();

      final track = Track(
        id: 'track_with_back',
        title: 'Full Package',
        artist: 'Great Artist',
        album: 'Double Sided Album',
        durationMs: 200000,
        format: 'mp3',
        source: TrackSource.local,
        createdAt: DateTime.now(),
        path: audioFile.path,
        artworkPath: frontFile.path,
      );

      final state = PlayerViewState(
        currentTrack: track,
        displayMode: NowPlayingDisplayMode.artwork,
      );

      await tester.runAsync(() async {
        await tester.pumpWidget(buildWidget(state));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();

      // Flip to back badge should appear
      final flipToBackFinder = find.byIcon(Icons.flip_to_back_rounded);
      expect(flipToBackFinder, findsOneWidget);

      // Tap the cover art to flip
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      // Now showing back cover, badge should show flip_to_front
      final flipToFrontFinder = find.byIcon(Icons.flip_to_front_rounded);
      expect(flipToFrontFinder, findsOneWidget);

      // Tap again to flip back to front cover
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      // Back to front cover
      expect(find.byIcon(Icons.flip_to_back_rounded), findsOneWidget);
    },
  );

  testWidgets('tapping the flip badge directly flips to back cover', (
    tester,
  ) async {
    final albumDir = Directory(p.join(tempDir.path, 'badge_flip_album'))
      ..createSync();
    final frontFile = File(p.join(albumDir.path, 'cover.png'))
      ..writeAsStringSync('front');
    File(p.join(albumDir.path, 'rear.png')).writeAsStringSync('rear');
    final audioFile = File(p.join(albumDir.path, 'track.flac'))..createSync();

    final track = Track(
      id: 'track_badge_flip',
      title: 'Badge Flip Track',
      artist: 'Artist',
      album: 'Album',
      durationMs: 150000,
      format: 'flac',
      source: TrackSource.local,
      createdAt: DateTime.now(),
      path: audioFile.path,
      artworkPath: frontFile.path,
    );

    final state = PlayerViewState(
      currentTrack: track,
      displayMode: NowPlayingDisplayMode.artwork,
    );

    await tester.runAsync(() async {
      await tester.pumpWidget(buildWidget(state));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    final badgeFinder = find.byIcon(Icons.flip_to_back_rounded);
    expect(badgeFinder, findsOneWidget);

    // Tap directly on the badge icon
    await tester.tap(badgeFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.flip_to_front_rounded), findsOneWidget);
  });

  testWidgets('resets flip state to front cover when current track changes', (
    tester,
  ) async {
    final albumDir = Directory(p.join(tempDir.path, 'track_change_album'))
      ..createSync();
    final frontFile = File(p.join(albumDir.path, 'front.jpg'))
      ..writeAsStringSync('front');
    File(p.join(albumDir.path, 'back.jpg')).writeAsStringSync('back');
    final audioFile1 = File(p.join(albumDir.path, 'song1.mp3'))..createSync();
    final audioFile2 = File(p.join(tempDir.path, 'song2.mp3'))..createSync();
    final frontFile2 = File(p.join(tempDir.path, 'front2.jpg'))
      ..writeAsStringSync('front2');

    final track1 = Track(
      id: 'track_1',
      title: 'Track 1',
      artist: 'Artist',
      album: 'Album',
      durationMs: 120000,
      format: 'mp3',
      source: TrackSource.local,
      createdAt: DateTime.now(),
      path: audioFile1.path,
      artworkPath: frontFile.path,
    );

    final track2 = Track(
      id: 'track_2',
      title: 'Track 2',
      artist: 'Artist',
      album: 'Album',
      durationMs: 140000,
      format: 'mp3',
      source: TrackSource.local,
      createdAt: DateTime.now(),
      path: audioFile2.path,
      artworkPath: frontFile2.path,
    );

    final state1 = PlayerViewState(
      currentTrack: track1,
      displayMode: NowPlayingDisplayMode.artwork,
    );

    await tester.runAsync(() async {
      await tester.pumpWidget(buildWidget(state1));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    // Flip to back
    await tester.tap(find.byIcon(Icons.flip_to_back_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.flip_to_front_rounded), findsOneWidget);

    // Now switch to track 2
    final state2 = PlayerViewState(
      currentTrack: track2,
      displayMode: NowPlayingDisplayMode.artwork,
    );

    await tester.runAsync(() async {
      await tester.pumpWidget(buildWidget(state2));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    // Should reset to front cover (and since track2 has no back art, no flip badge)
    expect(find.byIcon(Icons.flip_to_front_rounded), findsNothing);
    expect(find.byIcon(Icons.flip_to_back_rounded), findsNothing);
  });
  testWidgets(
    'flip badge fades away after 5 seconds but artwork remains flippable',
    (tester) async {
      final albumDir = Directory(p.join(tempDir.path, 'album_fade'))
        ..createSync();
      final frontFile = File(p.join(albumDir.path, 'front.jpg'))
        ..writeAsStringSync('front_bytes');
      File(p.join(albumDir.path, 'back.jpg')).writeAsStringSync('back_bytes');
      final audioFile = File(p.join(albumDir.path, 'song.mp3'))..createSync();

      final track = Track(
        id: 'track_fade',
        title: 'Fade Track',
        artist: 'Artist',
        album: 'Album',
        durationMs: 200000,
        format: 'mp3',
        source: TrackSource.local,
        createdAt: DateTime.now(),
        path: audioFile.path,
        artworkPath: frontFile.path,
      );

      final state = PlayerViewState(
        currentTrack: track,
        displayMode: NowPlayingDisplayMode.artwork,
      );

      await tester.runAsync(() async {
        await tester.pumpWidget(buildWidget(state));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();

      // Verify flip badge is initially present and full opacity
      expect(find.byType(FadeWidget), findsOneWidget);
      final initialOpacity = tester.widget<AnimatedOpacity>(
        find.descendant(
          of: find.byType(FadeWidget),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(initialOpacity.opacity, 1.0);

      // Fast-forward 5 seconds + 1 second fade duration
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));

      // Badge should now be faded out to opacity 0.0
      final fadedOpacity = tester.widget<AnimatedOpacity>(
        find.descendant(
          of: find.byType(FadeWidget),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(fadedOpacity.opacity, 0.0);

      // Tapping the artwork still triggers flip
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      // After flipping to back cover, badge is visible again
      final backOpacity = tester.widget<AnimatedOpacity>(
        find.descendant(
          of: find.byType(FadeWidget),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(backOpacity.opacity, 1.0);
      expect(find.byIcon(Icons.flip_to_front_rounded), findsOneWidget);
    },
  );
}
