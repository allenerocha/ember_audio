// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class MockAppShell extends StatefulWidget {
  const MockAppShell({super.key});

  static void openArtist(BuildContext context, {required String artistLabel}) {
    final state =
        context.findAncestorStateOfType<_MockAppShellState>() ??
        _MockAppShellState.activeState;
    if (state != null) {
      state.openArtist(artistLabel);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              Scaffold(appBar: AppBar(title: Text('Artist: $artistLabel'))),
        ),
      );
    }
  }

  static void openAlbum(
    BuildContext context, {
    required String artistLabel,
    required String albumLabel,
  }) {
    final state =
        context.findAncestorStateOfType<_MockAppShellState>() ??
        _MockAppShellState.activeState;
    if (state != null) {
      state.openAlbum(artistLabel, albumLabel);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text('Album: $albumLabel ($artistLabel)')),
          ),
        ),
      );
    }
  }

  @override
  State<MockAppShell> createState() => _MockAppShellState();
}

class _MockAppShellState extends State<MockAppShell> {
  static _MockAppShellState? _activeState;

  static _MockAppShellState? get activeState {
    if (_activeState != null && !_activeState!.mounted) {
      _activeState = null;
    }
    return _activeState;
  }

  int _index = 0;
  final _libraryKey = GlobalKey<NavigatorState>();
  final _searchKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _activeState = this;
  }

  @override
  void dispose() {
    if (_activeState == this) {
      _activeState = null;
    }
    super.dispose();
  }

  void openArtist(String artistLabel) {
    setState(() => _index = 0);
    _libraryKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) =>
            Scaffold(appBar: AppBar(title: Text('Artist: $artistLabel'))),
      ),
    );
  }

  void openAlbum(String artistLabel, String albumLabel) {
    setState(() => _index = 0);
    _libraryKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text('Album: $albumLabel ($artistLabel)')),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          Navigator(
            key: _libraryKey,
            onGenerateRoute: (settings) => MaterialPageRoute(
              builder: (libContext) => Scaffold(
                appBar: AppBar(title: const Text('Library Root')),
                body: ElevatedButton(
                  onPressed: () {
                    MockAppShell.openArtist(
                      libContext,
                      artistLabel: 'Library Artist',
                    );
                  },
                  child: const Text('Open Library Artist'),
                ),
              ),
            ),
          ),
          Navigator(
            key: _searchKey,
            onGenerateRoute: (settings) => MaterialPageRoute(
              builder: (searchContext) => Scaffold(
                appBar: AppBar(title: const Text('Search Root')),
                body: Column(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        MockAppShell.openArtist(
                          searchContext,
                          artistLabel: 'Search Artist',
                        );
                      },
                      child: const Text('Open Search Artist'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        MockAppShell.openAlbum(
                          searchContext,
                          artistLabel: 'Search Artist',
                          albumLabel: 'Search Album',
                        );
                      },
                      child: const Text('Open Search Album'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (index) {
          if (index == _index) {
            final state = index == 0
                ? _libraryKey.currentState
                : _searchKey.currentState;
            if (state != null && state.canPop()) {
              state.popUntil((route) => route.isFirst);
            }
          } else {
            setState(() => _index = index);
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.library_music),
            label: 'Library',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
        ],
      ),
    );
  }
}

void main() {
  testWidgets(
    'AppShell openArtist navigates to Library tab and preserves stack when switching tabs',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: MockAppShell()));

      // 1. Initially at Library Root
      expect(find.text('Library Root'), findsOneWidget);

      // 2. Go to Search tab
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      expect(find.text('Search Root'), findsOneWidget);

      // 3. Tap 'Open Search Artist' (simulates selecting artist in search or track options)
      await tester.tap(find.text('Open Search Artist'));
      await tester.pumpAndSettle();
      expect(find.text('Artist: Search Artist'), findsOneWidget);

      // 4. Navigate to Search tab
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      expect(find.text('Search Root'), findsOneWidget);

      // 5. Tap Library bottom nav option
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();

      // 6. Verify that it returns the user back to the Artist page they were on, NOT Library Root!
      expect(find.text('Artist: Search Artist'), findsOneWidget);
      expect(find.text('Library Root'), findsNothing);
    },
  );

  testWidgets(
    'AppShell openAlbum navigates to Library tab and preserves stack when switching tabs',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: MockAppShell()));

      // 1. Go to Search tab
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();

      // 2. Open Search Album
      await tester.tap(find.text('Open Search Album'));
      await tester.pumpAndSettle();
      expect(find.text('Album: Search Album (Search Artist)'), findsOneWidget);

      // 3. Navigate away to Search tab
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      expect(find.text('Search Root'), findsOneWidget);

      // 4. Tap Library bottom nav option
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();

      // 5. Verify Album page is preserved
      expect(find.text('Album: Search Album (Search Artist)'), findsOneWidget);
    },
  );

  testWidgets(
    'Tapping Library tab again while already on Library tab pops back to Library root',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: MockAppShell()));

      // 1. Open Library Artist
      await tester.tap(find.text('Open Library Artist'));
      await tester.pumpAndSettle();
      expect(find.text('Artist: Library Artist'), findsOneWidget);

      // 2. Navigate away to Search tab
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();

      // 3. Tap Library tab (returns to Artist page)
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();
      expect(find.text('Artist: Library Artist'), findsOneWidget);

      // 4. Tap Library tab AGAIN (pops to Library Root)
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();
      expect(find.text('Library Root'), findsOneWidget);
      expect(find.text('Artist: Library Artist'), findsNothing);
    },
  );

  testWidgets(
    'MockAppShell openArtist from overlay context routes to Library tab and keeps bottom nav bar visible',
    (tester) async {
      BuildContext? overlayContext;

      await tester.pumpWidget(
        MaterialApp(
          home: Stack(
            children: [
              const MockAppShell(),
              Builder(
                builder: (ctx) {
                  overlayContext = ctx;
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      );

      // Switch to Search tab
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      expect(find.text('Search Root'), findsOneWidget);

      // Call openArtist from overlayContext (sibling of MockAppShell, like NowPlaying in GlobalPlayerOverlay)
      expect(overlayContext, isNotNull);
      MockAppShell.openArtist(overlayContext!, artistLabel: 'Overlay Artist');
      await tester.pumpAndSettle();

      // Verify it pushed to Library tab, and BottomNavigationBar is still visible
      expect(find.text('Artist: Overlay Artist'), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsOneWidget);
    },
  );

  testWidgets(
    'MockAppShell openAlbum from overlay context routes to Library tab and keeps bottom nav bar visible',
    (tester) async {
      BuildContext? overlayContext;

      await tester.pumpWidget(
        MaterialApp(
          home: Stack(
            children: [
              const MockAppShell(),
              Builder(
                builder: (ctx) {
                  overlayContext = ctx;
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      );

      // Call openAlbum from overlayContext
      expect(overlayContext, isNotNull);
      MockAppShell.openAlbum(
        overlayContext!,
        artistLabel: 'Overlay Artist',
        albumLabel: 'Overlay Album',
      );
      await tester.pumpAndSettle();

      // Verify it pushed to Library tab, and BottomNavigationBar is still visible
      expect(
        find.text('Album: Overlay Album (Overlay Artist)'),
        findsOneWidget,
      );
      expect(find.byType(BottomNavigationBar), findsOneWidget);
    },
  );
}
