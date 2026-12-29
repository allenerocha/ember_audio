// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showcaseview/showcaseview.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ShowcaseService showcaseService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    showcaseService = ShowcaseService();
    showcaseService.setPreferencesForTesting(prefs);

    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    getIt.registerSingleton<ShowcaseService>(showcaseService);
  });

  tearDown(() async {
    try {
      ShowcaseView.get().dismiss();
    } catch (_) {}
    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
  });

  group('AppShowcase & AppShowcaseWrapper Widget Tests', () {
    testWidgets('AppShowcase renders child widget correctly', (tester) async {
      final key = GlobalKey();

      await tester.pumpWidget(
        ShowCaseWidget(
          builder: (context) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: AppShowcase(
                showcaseKey: key,
                title: 'Test Title',
                description: 'Test Description',
                child: const Text('Showcase Target Content'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Showcase Target Content'), findsOneWidget);
    });

    testWidgets('AppShowcaseWrapper renders wrapped widget content', (
      tester,
    ) async {
      final targetKey = GlobalKey();

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppShowcaseWrapper(
            pageKey: AppShowcaseKeys.library,
            showcaseKeys: [targetKey],
            builder: (context) => Scaffold(
              body: AppShowcase(
                showcaseKey: targetKey,
                title: 'Library Title',
                description: 'Library Description',
                child: const Text('Library Target'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Library Target'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 600));
    });

    testWidgets('AppShowcaseWrapper marks tour as seen after initialization', (
      tester,
    ) async {
      final targetKey = GlobalKey();

      expect(showcaseService.hasSeen(AppShowcaseKeys.playlists), isFalse);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppShowcaseWrapper(
            pageKey: AppShowcaseKeys.playlists,
            showcaseKeys: [targetKey],
            builder: (context) => Scaffold(
              body: AppShowcase(
                showcaseKey: targetKey,
                title: 'Playlists Title',
                description: 'Playlists Description',
                child: const Text('Playlists Target'),
              ),
            ),
          ),
        ),
      );

      // Advance clock past the post-frame delay to trigger showcase and mark seen
      await tester.pump(const Duration(milliseconds: 600));

      expect(showcaseService.hasSeen(AppShowcaseKeys.playlists), isTrue);
    });

    testWidgets(
      'AppShowcaseWrapper does not trigger or mark seen when autoStart is false',
      (tester) async {
        final targetKey = GlobalKey();

        expect(showcaseService.hasSeen(AppShowcaseKeys.nowPlaying), isFalse);

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AppShowcaseWrapper(
              pageKey: AppShowcaseKeys.nowPlaying,
              autoStart: false,
              showcaseKeys: [targetKey],
              builder: (context) => Scaffold(
                body: AppShowcase(
                  showcaseKey: targetKey,
                  title: 'Now Playing Title',
                  description: 'Now Playing Description',
                  child: const Text('Now Playing Target'),
                ),
              ),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 600));
        expect(showcaseService.hasSeen(AppShowcaseKeys.nowPlaying), isFalse);
      },
    );

    testWidgets(
      'AppShowcaseWrapper triggers and marks seen when autoStart changes from false to true',
      (tester) async {
        final targetKey = GlobalKey();
        bool autoStart = false;

        expect(showcaseService.hasSeen(AppShowcaseKeys.nowPlaying), isFalse);

        late StateSetter setState;
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: StatefulBuilder(
              builder: (context, set) {
                setState = set;
                return AppShowcaseWrapper(
                  pageKey: AppShowcaseKeys.nowPlaying,
                  autoStart: autoStart,
                  showcaseKeys: [targetKey],
                  builder: (context) => Scaffold(
                    body: AppShowcase(
                      showcaseKey: targetKey,
                      title: 'Now Playing Title',
                      description: 'Now Playing Description',
                      child: const Text('Now Playing Target'),
                    ),
                  ),
                );
              },
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 600));
        expect(showcaseService.hasSeen(AppShowcaseKeys.nowPlaying), isFalse);

        setState(() {
          autoStart = true;
        });
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        expect(showcaseService.hasSeen(AppShowcaseKeys.nowPlaying), isTrue);
      },
    );

    testWidgets(
      'AppShowcaseWrapper does not trigger when inside disabled TickerMode / Offstage',
      (tester) async {
        final targetKey = GlobalKey();

        expect(showcaseService.hasSeen(AppShowcaseKeys.search), isFalse);

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Offstage(
              offstage: true,
              child: TickerMode(
                enabled: false,
                child: AppShowcaseWrapper(
                  pageKey: AppShowcaseKeys.search,
                  showcaseKeys: [targetKey],
                  builder: (context) => Scaffold(
                    body: AppShowcase(
                      showcaseKey: targetKey,
                      title: 'Search Title',
                      description: 'Search Description',
                      child: const Text('Search Target'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 600));
        expect(showcaseService.hasSeen(AppShowcaseKeys.search), isFalse);
      },
    );

    testWidgets(
      'IndexedStack tabs with TickerMode only trigger showcase when tab is active',
      (tester) async {
        final libraryKey = GlobalKey();
        final remoteKey = GlobalKey();
        int activeIndex = 0;

        expect(showcaseService.hasSeen(AppShowcaseKeys.library), isFalse);
        expect(showcaseService.hasSeen(AppShowcaseKeys.remote), isFalse);

        late StateSetter setState;
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: StatefulBuilder(
              builder: (context, set) {
                setState = set;
                final pages = [
                  AppShowcaseWrapper(
                    pageKey: AppShowcaseKeys.library,
                    showcaseKeys: [libraryKey],
                    builder: (context) => Scaffold(
                      body: AppShowcase(
                        showcaseKey: libraryKey,
                        title: 'Library',
                        description: 'Library Desc',
                        child: const Text('Library Content'),
                      ),
                    ),
                  ),
                  AppShowcaseWrapper(
                    pageKey: AppShowcaseKeys.remote,
                    showcaseKeys: [remoteKey],
                    builder: (context) => Scaffold(
                      body: AppShowcase(
                        showcaseKey: remoteKey,
                        title: 'Remote',
                        description: 'Remote Desc',
                        child: const Text('Remote Content'),
                      ),
                    ),
                  ),
                ];

                return Scaffold(
                  body: IndexedStack(
                    index: activeIndex,
                    children: [
                      for (int i = 0; i < pages.length; i++)
                        TickerMode(enabled: activeIndex == i, child: pages[i]),
                    ],
                  ),
                );
              },
            ),
          ),
        );

        // On initial launch (tab 0 active), wait for 600ms
        await tester.pump(const Duration(milliseconds: 600));

        // Library tour has run and marked seen, but Remote tour has NOT
        expect(showcaseService.hasSeen(AppShowcaseKeys.library), isTrue);
        expect(showcaseService.hasSeen(AppShowcaseKeys.remote), isFalse);

        // Dismiss the active Library tour before switching to Remote tab
        ShowcaseView.get().dismiss();
        await tester.pump();

        // Switch to Remote tab (tab 1 active)
        setState(() {
          activeIndex = 1;
        });
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        // Now Remote tour has run and marked seen
        expect(showcaseService.hasSeen(AppShowcaseKeys.remote), isTrue);
      },
    );

    testWidgets(
      'New showcase keys (mixtape, equalizer, scrobblingSettings) start and mark seen',
      (tester) async {
        final key1 = GlobalKey();
        final key2 = GlobalKey();

        for (final pageKey in [
          AppShowcaseKeys.mixtape,
          AppShowcaseKeys.equalizer,
          AppShowcaseKeys.scrobblingSettings,
        ]) {
          expect(showcaseService.hasSeen(pageKey), isFalse);

          await tester.pumpWidget(
            MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: AppShowcaseWrapper(
                pageKey: pageKey,
                showcaseKeys: [key1, key2],
                builder: (context) => Scaffold(
                  body: Column(
                    children: [
                      AppShowcase(
                        showcaseKey: key1,
                        title: '$pageKey Step 1',
                        description: 'Desc 1',
                        child: const Text('Target 1'),
                      ),
                      AppShowcase(
                        showcaseKey: key2,
                        title: '$pageKey Step 2',
                        description: 'Desc 2',
                        child: const Text('Target 2'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );

          await tester.pump(const Duration(milliseconds: 600));
          expect(showcaseService.hasSeen(pageKey), isTrue);
          ShowcaseView.get().dismiss();
          await tester.pump();
        }
      },
    );
  });
}
