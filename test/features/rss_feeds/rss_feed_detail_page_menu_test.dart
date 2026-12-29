// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_episode.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_feed.dart';
import 'package:ember_audio/features/rss_feeds/domain/repositories/rss_feed_repository.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_bloc.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_event.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_state.dart';
import 'package:ember_audio/features/rss_feeds/presentation/pages/rss_feed_detail_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRssFeedRepository extends Mock implements RssFeedRepository {}

class MockRssFeedBloc extends MockBloc<RssFeedEvent, RssFeedState>
    implements RssFeedBloc {}

class MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

class MockRemoteBloc extends MockBloc<RemoteEvent, RemoteState>
    implements RemoteBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockRssFeedRepository mockRssRepository;
  late MockRssFeedBloc mockRssFeedBloc;
  late MockPlayerBloc mockPlayerBloc;
  late MockRemoteBloc mockRemoteBloc;

  setUp(() {
    mockRssRepository = MockRssFeedRepository();
    mockRssFeedBloc = MockRssFeedBloc();
    mockPlayerBloc = MockPlayerBloc();
    mockRemoteBloc = MockRemoteBloc();

    if (getIt.isRegistered<RssFeedRepository>()) {
      getIt.unregister<RssFeedRepository>();
    }
    getIt.registerSingleton<RssFeedRepository>(mockRssRepository);

    when(() => mockPlayerBloc.state).thenReturn(const PlayerViewState());
    when(() => mockRemoteBloc.state).thenReturn(const RemoteState());
  });

  tearDown(() {
    if (getIt.isRegistered<RssFeedRepository>()) {
      getIt.unregister<RssFeedRepository>();
    }
  });

  Widget buildTestWidget(RssFeed feed) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<RssFeedBloc>.value(value: mockRssFeedBloc),
        BlocProvider<PlayerBloc>.value(value: mockPlayerBloc),
        BlocProvider<RemoteBloc>.value(value: mockRemoteBloc),
      ],
      child: MaterialApp(
        theme: AppTheme.light(.ember),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RssFeedDetailPage(feed: feed),
      ),
    );
  }

  testWidgets(
    'RssFeedDetailPage dropdown shows Disable Auto-download when feed has autoDownloadEnabled = true',
    (tester) async {
      final feed = RssFeed(
        id: 'test_feed',
        title: 'Test Podcast',
        url: 'https://example.com/rss.xml',
        createdAt: DateTime.now(),
        autoDownloadEnabled: true,
      );

      when(
        () => mockRssRepository.watchFeed('test_feed'),
      ).thenAnswer((_) => Stream.value(feed));
      when(() => mockRssFeedBloc.state).thenReturn(RssFeedState(feeds: [feed]));

      await tester.pumpWidget(buildTestWidget(feed));
      await tester.pumpAndSettle();

      // Open the popup menu (Icons.more_vert)
      final menuButton = find.byIcon(Icons.more_vert);
      expect(menuButton, findsOneWidget);
      await tester.tap(menuButton);
      await tester.pumpAndSettle();

      // Verify "Disable Auto-download" is present
      final disableOption = find.text('Disable Auto-download');
      expect(disableOption, findsOneWidget);

      // Tap Disable Auto-download
      await tester.tap(disableOption);
      await tester.pumpAndSettle();

      // Verify event added
      verify(
        () => mockRssFeedBloc.add(
          const RssFeedAutoDownloadToggled(feedId: 'test_feed', enabled: false),
        ),
      ).called(1);
    },
  );

  testWidgets(
    'RssFeedDetailPage renders episode item with vertically centered leading widget',
    (tester) async {
      final now = DateTime.now();
      final episode = RssEpisode(
        id: 'ep_1',
        feedId: 'test_feed',
        title: 'Episode 1 Title',
        description: 'First line description of episode',
        audioUrl: 'https://example.com/ep1.mp3',
        pubDate: now.subtract(const Duration(hours: 3)),
        durationMs: 1800000,
        createdAt: now,
      );

      final feed = RssFeed(
        id: 'test_feed',
        title: 'Test Podcast',
        url: 'https://example.com/rss.xml',
        createdAt: now,
        episodes: [episode],
      );

      when(
        () => mockRssRepository.watchFeed('test_feed'),
      ).thenAnswer((_) => Stream.value(feed));
      when(() => mockRssFeedBloc.state).thenReturn(RssFeedState(feeds: [feed]));

      await tester.pumpWidget(buildTestWidget(feed));
      await tester.pumpAndSettle();

      final tileFinder = find.byKey(const ValueKey('rss_ep_ep_1'));
      expect(tileFinder, findsOneWidget);

      final tileRect = tester.getRect(tileFinder);
      expect(tileRect.height, 78.0);

      // In normal mode, find CircleAvatar play button
      final avatarFinder = find.byType(CircleAvatar);
      expect(avatarFinder, findsOneWidget);
      final avatarRect = tester.getRect(avatarFinder);

      // Verify vertical centering of avatar in 78px tile
      final topAvatarGap = avatarRect.top - tileRect.top;
      final bottomAvatarGap = tileRect.bottom - avatarRect.bottom;
      expect(topAvatarGap, equals(bottomAvatarGap));
      expect(topAvatarGap, 20.0);

      // Long press to enter selection mode
      await tester.longPress(tileFinder);
      await tester.pumpAndSettle();

      // Verify checkbox is centered
      final checkboxFinder = find.byType(Checkbox);
      expect(checkboxFinder, findsOneWidget);
      final checkboxRect = tester.getRect(checkboxFinder);
      final topCheckboxGap = checkboxRect.top - tileRect.top;
      final bottomCheckboxGap = tileRect.bottom - checkboxRect.bottom;
      expect(
        (topCheckboxGap - bottomCheckboxGap).abs(),
        lessThanOrEqualTo(1.0),
      );
    },
  );

  testWidgets(
    'RssFeedDetailPage dropdown shows Enable Auto-download when feed has autoDownloadEnabled = false',
    (tester) async {
      final feed = RssFeed(
        id: 'test_feed',
        title: 'Test Podcast',
        url: 'https://example.com/rss.xml',
        createdAt: DateTime.now(),
        autoDownloadEnabled: false,
      );

      when(
        () => mockRssRepository.watchFeed('test_feed'),
      ).thenAnswer((_) => Stream.value(feed));
      when(() => mockRssFeedBloc.state).thenReturn(RssFeedState(feeds: [feed]));

      await tester.pumpWidget(buildTestWidget(feed));
      await tester.pumpAndSettle();

      // Open the popup menu (Icons.more_vert)
      final menuButton = find.byIcon(Icons.more_vert);
      expect(menuButton, findsOneWidget);
      await tester.tap(menuButton);
      await tester.pumpAndSettle();

      // Verify "Enable Auto-download" is present
      final enableOption = find.text('Enable Auto-download');
      expect(enableOption, findsOneWidget);

      // Tap Enable Auto-download
      await tester.tap(enableOption);
      await tester.pumpAndSettle();

      // Verify event added
      verify(
        () => mockRssFeedBloc.add(
          const RssFeedAutoDownloadToggled(feedId: 'test_feed', enabled: true),
        ),
      ).called(1);
    },
  );

  testWidgets(
    'RssFeedDetailPage dropdown shows View Downloaded with filled download_for_offline icon and filters episodes on tap',
    (tester) async {
      final now = DateTime.now();
      final downloadedEp = RssEpisode(
        id: 'ep_downloaded',
        feedId: 'test_feed',
        title: 'Downloaded Episode',
        description: 'Description 1',
        audioUrl: 'https://example.com/ep1.mp3',
        createdAt: now,
        isDownloaded: true,
      );
      final remoteEp = RssEpisode(
        id: 'ep_remote',
        feedId: 'test_feed',
        title: 'Remote Episode',
        description: 'Description 2',
        audioUrl: 'https://example.com/ep2.mp3',
        createdAt: now,
        isDownloaded: false,
      );

      final feed = RssFeed(
        id: 'test_feed',
        title: 'Test Podcast',
        url: 'https://example.com/rss.xml',
        createdAt: now,
        episodes: [downloadedEp, remoteEp],
      );

      when(
        () => mockRssRepository.watchFeed('test_feed'),
      ).thenAnswer((_) => Stream.value(feed));
      when(() => mockRssFeedBloc.state).thenReturn(RssFeedState(feeds: [feed]));

      await tester.pumpWidget(buildTestWidget(feed));
      await tester.pumpAndSettle();

      // Initially both episodes are shown
      expect(
        find.byKey(const ValueKey('rss_ep_ep_downloaded')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('rss_ep_ep_remote')), findsOneWidget);

      // Open popup menu
      final menuButton = find.byKey(const ValueKey('rss_feed_menu_button'));
      expect(menuButton, findsOneWidget);
      await tester.tap(menuButton);
      await tester.pumpAndSettle();

      // Verify "View Downloaded" is present with download_for_offline icon
      final viewDownloadedFinder = find.text('View Downloaded');
      expect(viewDownloadedFinder, findsOneWidget);
      expect(find.byIcon(Icons.download_for_offline), findsWidgets);

      // Tap "View Downloaded"
      await tester.tap(viewDownloadedFinder);
      await tester.pumpAndSettle();

      // Now only the downloaded episode should be shown
      expect(
        find.byKey(const ValueKey('rss_ep_ep_downloaded')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('rss_ep_ep_remote')), findsNothing);

      // Verify "Downloaded" chip is present
      expect(find.text('Downloaded'), findsOneWidget);

      // Open menu again - should show "View All"
      await tester.tap(find.byKey(const ValueKey('rss_feed_menu_button')));
      await tester.pumpAndSettle();

      final viewAllFinder = find.text('View All');
      expect(viewAllFinder, findsOneWidget);

      // Tap "View All"
      await tester.tap(viewAllFinder);
      await tester.pumpAndSettle();

      // Both episodes are shown again
      expect(
        find.byKey(const ValueKey('rss_ep_ep_downloaded')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('rss_ep_ep_remote')), findsOneWidget);
    },
  );

  testWidgets(
    'RssFeedDetailPage shows empty state when View Downloaded is active and no episodes are downloaded',
    (tester) async {
      final now = DateTime.now();
      final remoteEp = RssEpisode(
        id: 'ep_remote',
        feedId: 'test_feed',
        title: 'Remote Episode',
        description: 'Description 2',
        audioUrl: 'https://example.com/ep2.mp3',
        createdAt: now,
        isDownloaded: false,
      );

      final feed = RssFeed(
        id: 'test_feed',
        title: 'Test Podcast',
        url: 'https://example.com/rss.xml',
        createdAt: now,
        episodes: [remoteEp],
      );

      when(
        () => mockRssRepository.watchFeed('test_feed'),
      ).thenAnswer((_) => Stream.value(feed));
      when(() => mockRssFeedBloc.state).thenReturn(RssFeedState(feeds: [feed]));

      await tester.pumpWidget(buildTestWidget(feed));
      await tester.pumpAndSettle();

      // Open popup menu and tap "View Downloaded"
      final menuButton = find.byKey(const ValueKey('rss_feed_menu_button'));
      await tester.tap(menuButton);
      await tester.pumpAndSettle();

      await tester.tap(find.text('View Downloaded'));
      await tester.pumpAndSettle();

      // Should show no downloaded episodes empty state
      expect(find.text('No downloaded episodes'), findsOneWidget);
      expect(find.byIcon(Icons.download_for_offline_outlined), findsOneWidget);

      // Tapping "View All" in the empty state resets the filter
      final viewAllBtn = find.widgetWithText(TextButton, 'View All');
      expect(viewAllBtn, findsOneWidget);
      await tester.tap(viewAllBtn);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('rss_ep_ep_remote')), findsOneWidget);
    },
  );
}
