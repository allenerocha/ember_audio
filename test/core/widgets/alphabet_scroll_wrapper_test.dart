// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/widgets/alphabet_scroll_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerBloc extends Mock implements PlayerBloc {}

void main() {
  group('AlphabetScrollWrapper.getSectionLetter', () {
    test('extracts basic initial letter', () {
      expect(AlphabetScrollWrapper.getSectionLetter('AC/DC'), equals('A'));
      expect(AlphabetScrollWrapper.getSectionLetter('Beach Boys'), equals('B'));
      expect(AlphabetScrollWrapper.getSectionLetter('Coldplay'), equals('C'));
    });

    test('strips leading articles (The, A, An) case-insensitively', () {
      expect(
        AlphabetScrollWrapper.getSectionLetter('The Beatles'),
        equals('B'),
      );
      expect(
        AlphabetScrollWrapper.getSectionLetter('the beatles'),
        equals('B'),
      );
      expect(
        AlphabetScrollWrapper.getSectionLetter('A Tribe Called Quest'),
        equals('T'),
      );
      expect(
        AlphabetScrollWrapper.getSectionLetter('An Emotional Fish'),
        equals('E'),
      );
      expect(AlphabetScrollWrapper.getSectionLetter('The The'), equals('T'));
      expect(AlphabetScrollWrapper.getSectionLetter('A'), equals('A'));
    });

    test('strips leading non-alphanumeric symbols before finding letter', () {
      expect(
        AlphabetScrollWrapper.getSectionLetter('"The Beatles"'),
        equals('B'),
      );
      expect(AlphabetScrollWrapper.getSectionLetter('(Artist)'), equals('A'));
    });

    test('maps bracketed unknown placeholders to [', () {
      expect(
        AlphabetScrollWrapper.getSectionLetter('[Unknown Artist]'),
        equals('['),
      );
      expect(AlphabetScrollWrapper.getSectionLetter('[Band]'), equals('['));
      expect(
        AlphabetScrollWrapper.normalizeSectionLetter('[Unknown]'),
        equals('['),
      );
      expect(
        AlphabetScrollWrapper.normalizeSectionLetter('[Unknown Artist]'),
        equals('['),
      );
    });

    test('maps numbers and special symbols to #', () {
      expect(AlphabetScrollWrapper.getSectionLetter('100 gecs'), equals('#'));
      expect(AlphabetScrollWrapper.getSectionLetter('2Pac'), equals('#'));
      expect(AlphabetScrollWrapper.getSectionLetter('!!!'), equals('#'));
      expect(AlphabetScrollWrapper.getSectionLetter(''), equals('#'));
    });

    test('maps non-Latin scripts to #', () {
      expect(AlphabetScrollWrapper.getSectionLetter('あいみょん'), equals('#'));
      expect(
        AlphabetScrollWrapper.getSectionLetter('Молчат дома'),
        equals('#'),
      );
      expect(
        AlphabetScrollWrapper.getSectionLetter('κυριάκος σφέτσας'),
        equals('#'),
      );
      expect(AlphabetScrollWrapper.getSectionLetter('中川翔子'), equals('#'));
      expect(AlphabetScrollWrapper.getSectionLetter('２８１４'), equals('#'));
    });

    test('normalizes diacritics', () {
      expect(AlphabetScrollWrapper.getSectionLetter('Àbba'), equals('A'));
      expect(AlphabetScrollWrapper.getSectionLetter('Österreich'), equals('O'));
      expect(AlphabetScrollWrapper.getSectionLetter('Édith Piaf'), equals('E'));
    });
  });

  group('AlphabetScrollWrapper layout & bottom clearance', () {
    testWidgets('positions track above bottomPadding when provided', (
      tester,
    ) async {
      final sampleItems = List.generate(26, (i) => String.fromCharCode(65 + i));
      final controller = ScrollController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AlphabetScrollWrapper<String>(
              items: sampleItems,
              getItemName: (item) => item,
              scrollController: controller,
              bottomPadding: 180.0,
              child: ListView.builder(
                controller: controller,
                itemCount: sampleItems.length,
                itemBuilder: (context, index) =>
                    Text('Item ${sampleItems[index]}'),
              ),
            ),
          ),
        ),
      );

      final positionedFinder = find.byKey(
        const ValueKey('alphabet_scroll_track_positioned'),
      );
      expect(positionedFinder, findsOneWidget);
      final animatedPositioned = tester.widget<AnimatedPositioned>(
        positionedFinder,
      );
      expect(animatedPositioned.bottom, equals(180.0));
    });

    testWidgets(
      'updates track bottom position dynamically when bottomPadding changes',
      (tester) async {
        final sampleItems = List.generate(
          26,
          (i) => String.fromCharCode(65 + i),
        );
        final controller = ScrollController();

        // 1. Initial state: inactive mini player (nav bar clearance only = 100.0)
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AlphabetScrollWrapper<String>(
                items: sampleItems,
                getItemName: (item) => item,
                scrollController: controller,
                bottomPadding: 100.0,
                child: ListView.builder(
                  controller: controller,
                  itemCount: sampleItems.length,
                  itemBuilder: (context, index) =>
                      Text('Item ${sampleItems[index]}'),
                ),
              ),
            ),
          ),
        );

        var positionedFinder = find.byKey(
          const ValueKey('alphabet_scroll_track_positioned'),
        );
        expect(positionedFinder, findsOneWidget);
        var animatedPositioned = tester.widget<AnimatedPositioned>(
          positionedFinder,
        );
        expect(animatedPositioned.bottom, equals(100.0));

        // 2. Playback starts: active mini player clearance (180.0)
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AlphabetScrollWrapper<String>(
                items: sampleItems,
                getItemName: (item) => item,
                scrollController: controller,
                bottomPadding: 180.0,
                child: ListView.builder(
                  controller: controller,
                  itemCount: sampleItems.length,
                  itemBuilder: (context, index) =>
                      Text('Item ${sampleItems[index]}'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        positionedFinder = find.byKey(
          const ValueKey('alphabet_scroll_track_positioned'),
        );
        expect(positionedFinder, findsOneWidget);
        animatedPositioned = tester.widget<AnimatedPositioned>(
          positionedFinder,
        );
        expect(animatedPositioned.bottom, equals(180.0));
      },
    );

    testWidgets('falls back to 24.0 when no bottomPadding or PlayerBloc', (
      tester,
    ) async {
      final sampleItems = List.generate(26, (i) => String.fromCharCode(65 + i));
      final controller = ScrollController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AlphabetScrollWrapper<String>(
              items: sampleItems,
              getItemName: (item) => item,
              scrollController: controller,
              child: ListView.builder(
                controller: controller,
                itemCount: sampleItems.length,
                itemBuilder: (context, index) =>
                    Text('Item ${sampleItems[index]}'),
              ),
            ),
          ),
        ),
      );

      final positionedFinder = find.byKey(
        const ValueKey('alphabet_scroll_track_positioned'),
      );
      expect(positionedFinder, findsOneWidget);
      final animatedPositioned = tester.widget<AnimatedPositioned>(
        positionedFinder,
      );
      expect(animatedPositioned.bottom, equals(24.0));
    });

    testWidgets(
      'positions track top at 8.0 even when headerHeight is provided',
      (tester) async {
        final sampleItems = List.generate(
          26,
          (i) => String.fromCharCode(65 + i),
        );
        final controller = ScrollController();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AlphabetScrollWrapper<String>(
                items: sampleItems,
                getItemName: (item) => item,
                scrollController: controller,
                headerHeight: 220.0,
                bottomPadding: 100.0,
                child: ListView.builder(
                  controller: controller,
                  itemCount: sampleItems.length,
                  itemBuilder: (context, index) =>
                      Text('Item ${sampleItems[index]}'),
                ),
              ),
            ),
          ),
        );

        final positionedFinder = find.byKey(
          const ValueKey('alphabet_scroll_track_positioned'),
        );
        expect(positionedFinder, findsOneWidget);
        final animatedPositioned = tester.widget<AnimatedPositioned>(
          positionedFinder,
        );
        expect(animatedPositioned.top, equals(8.0));
      },
    );

    testWidgets(
      'positions track flush to mini player when PlayerBloc is active',
      (tester) async {
        final mockPlayerBloc = MockPlayerBloc();
        final dummyTrack = Track(
          id: 'test_1',
          path: '/test.mp3',
          title: 'Track',
          artist: 'Artist',
          album: 'Album',
          durationMs: 120000,
          format: 'mp3',
          source: TrackSource.local,
          createdAt: DateTime.now(),
        );

        when(() => mockPlayerBloc.state).thenReturn(
          PlayerViewState(currentTrack: dummyTrack, queue: [dummyTrack]),
        );
        when(
          () => mockPlayerBloc.stream,
        ).thenAnswer((_) => const Stream.empty());

        final sampleItems = List.generate(
          26,
          (i) => String.fromCharCode(65 + i),
        );
        final controller = ScrollController();

        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider<PlayerBloc>.value(
              value: mockPlayerBloc,
              child: Builder(
                builder: (context) {
                  return Scaffold(
                    body: AlphabetScrollWrapper<String>(
                      items: sampleItems,
                      getItemName: (item) => item,
                      scrollController: controller,
                      child: ListView.builder(
                        controller: controller,
                        itemCount: sampleItems.length,
                        itemBuilder: (context, index) =>
                            Text('Item ${sampleItems[index]}'),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );

        final positionedFinder = find.byKey(
          const ValueKey('alphabet_scroll_track_positioned'),
        );
        expect(positionedFinder, findsOneWidget);
        final animatedPositioned = tester.widget<AnimatedPositioned>(
          positionedFinder,
        );

        // When PlayerBloc has an active track, bottom is computed with extraPadding = 0.0 (flush clearance)
        final element = tester.element(find.byType(Scaffold));
        final expectedFlushBottom = element.bottomBarSpacing(
          hasActiveTrack: true,
          extraPadding: 0.0,
        );
        expect(animatedPositioned.bottom, equals(expectedFlushBottom));
      },
    );

    testWidgets(
      'Android Material 3: positions track flush to mini player without double-counting nav bar',
      (tester) async {
        tester.view.physicalSize = const Size(472, 1024);
        tester.view.devicePixelRatio = 1.0;
        tester.view.padding = const FakeViewPadding(bottom: 83.0, top: 40.0);
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          tester.view.resetPadding();
        });

        final mockPlayerBloc = MockPlayerBloc();
        final dummyTrack = Track(
          id: 'test_1',
          path: '/test.mp3',
          title: 'Track',
          artist: 'Artist',
          album: 'Album',
          durationMs: 120000,
          format: 'mp3',
          source: TrackSource.local,
          createdAt: DateTime.now(),
        );

        when(() => mockPlayerBloc.state).thenReturn(
          PlayerViewState(currentTrack: dummyTrack, queue: [dummyTrack]),
        );
        when(
          () => mockPlayerBloc.stream,
        ).thenAnswer((_) => const Stream.empty());

        final sampleItems = List.generate(
          26,
          (i) => String.fromCharCode(65 + i),
        );
        final controller = ScrollController();

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(platform: TargetPlatform.android),
            home: BlocProvider<PlayerBloc>.value(
              value: mockPlayerBloc,
              child: Scaffold(
                extendBody: true,
                body: Builder(
                  builder: (context) {
                    return Scaffold(
                      appBar: AppBar(title: const Text('emver')),
                      body: Column(
                        children: [
                          Container(height: 30, color: Colors.grey),
                          Expanded(
                            child: Builder(
                              builder: (innerContext) {
                                return AlphabetScrollWrapper<String>(
                                  items: sampleItems,
                                  getItemName: (item) => item,
                                  scrollController: controller,
                                  bottomPadding: innerContext.bottomBarSpacing(
                                    hasActiveTrack: true,
                                  ),
                                  child: ListView.builder(
                                    controller: controller,
                                    itemCount: sampleItems.length,
                                    itemBuilder: (context, index) =>
                                        Text(sampleItems[index]),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                bottomNavigationBar: NavigationBar(
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.settings),
                      label: 'Settings',
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        final trackFinder = find.byKey(
          const ValueKey('alphabet_scroll_track_positioned'),
        );
        final trackBox = tester.renderObject<RenderBox>(trackFinder);
        final trackBottomRight = trackBox.localToGlobal(
          Offset(trackBox.size.width, trackBox.size.height),
        );

        // Total screen height: 1024.
        // Navigation bar: 80.0 + system padding (83.0) = 163.0.
        // Mini player: 68.0.
        // Mini player top: 1024 - (163 + 68) = 793.0.
        // Track bottom must align flush to mini player top (793.0), not 713.0.
        expect(trackBottomRight.dy, equals(793.0));

        // Activate fast scrollbar and drag to bottom section
        controller.jumpTo(10);
        await tester.pumpAndSettle();

        final gesture = await tester.startGesture(
          Offset(trackBottomRight.dx - 10, trackBottomRight.dy - 50),
        );
        await gesture.moveBy(const Offset(0, 40));
        await tester.pump();

        final textFinder = find.descendant(
          of: find.byKey(const ValueKey('bubble_stack')),
          matching: find.text('Z'),
        );
        expect(textFinder, findsOneWidget);
        final textBox = tester.renderObject<RenderBox>(textFinder);
        final textPos = textBox.localToGlobal(Offset.zero);

        // The active bubble at the bottom of the alphabet sits right above the mini player
        expect(textPos.dy + textBox.size.height, lessThanOrEqualTo(798.0));
        await gesture.up();
      },
    );
  });
}
