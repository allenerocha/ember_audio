// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/rss_feeds/domain/repositories/rss_feed_repository.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_bloc.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_event.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_state.dart';
import 'package:ember_audio/features/rss_feeds/presentation/pages/rss_feed_detail_page.dart';
import 'package:ember_audio/features/rss_feeds/presentation/widgets/rss_feeds_tab_view.dart';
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

  final activeTrack = Track(
    id: 'active_track',
    title: 'Active Episode',
    artist: 'Test Podcast',
    album: 'Test Podcast',
    path: '/active.mp3',
    format: 'mp3',
    source: TrackSource.local,
    durationMs: 180000,
    createdAt: DateTime(2026),
  );

  setUp(() {
    mockRssRepository = MockRssFeedRepository();
    mockRssFeedBloc = MockRssFeedBloc();
    mockPlayerBloc = MockPlayerBloc();
    mockRemoteBloc = MockRemoteBloc();

    if (getIt.isRegistered<RssFeedRepository>()) {
      getIt.unregister<RssFeedRepository>();
    }
    getIt.registerSingleton<RssFeedRepository>(mockRssRepository);

    when(
      () => mockPlayerBloc.state,
    ).thenReturn(PlayerViewState(currentTrack: activeTrack, isPlaying: true));
    when(() => mockRemoteBloc.state).thenReturn(const RemoteState());
  });

  tearDown(() {
    if (getIt.isRegistered<RssFeedRepository>()) {
      getIt.unregister<RssFeedRepository>();
    }
  });

  testWidgets(
    'RssFeedDetailPage scrolls last episode clear of MiniPlayer and bottom bar',
    (tester) async {
      tester.view.physicalSize = const Size(600 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3.0;
      tester.view.padding = const FakeViewPadding(bottom: 34 * 3);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);

      final baseDate = DateTime(2026, 1, 30);
      final episodes = List.generate(
        20,
        (i) => RssEpisode(
          id: 'ep_$i',
          feedId: 'feed_1',
          title: 'Episode ${i + 1}',
          description: 'Description ${i + 1}',
          audioUrl: 'https://example.com/ep_$i.mp3',
          pubDate: baseDate.subtract(Duration(days: i)),
          durationMs: 1800000,
          createdAt: baseDate.subtract(Duration(days: i)),
        ),
      );
      final feed = RssFeed(
        id: 'feed_1',
        title: 'Test Podcast',
        url: 'https://example.com/rss.xml',
        createdAt: baseDate,
        episodes: episodes,
      );

      when(
        () => mockRssRepository.watchFeed('feed_1'),
      ).thenAnswer((_) => Stream.value(feed));
      when(() => mockRssFeedBloc.state).thenReturn(RssFeedState(feeds: [feed]));

      late double expectedSpacing;
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<RssFeedBloc>.value(value: mockRssFeedBloc),
            BlocProvider<PlayerBloc>.value(value: mockPlayerBloc),
            BlocProvider<RemoteBloc>.value(value: mockRemoteBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.light(
              AppThemeScheme.ember,
            ).copyWith(platform: TargetPlatform.iOS),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) {
                expectedSpacing = context.bottomBarSpacing(
                  hasActiveTrack: true,
                );
                return RssFeedDetailPage(feed: feed);
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
      scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
      await tester.pumpAndSettle();

      final lastTileFinder = find.byKey(const ValueKey('rss_ep_ep_19'));
      expect(lastTileFinder, findsOneWidget);

      final lastTileRect = tester.getRect(lastTileFinder);
      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(
        lastTileRect.bottom,
        lessThanOrEqualTo(screenHeight - expectedSpacing + 0.5),
      );
    },
  );

  testWidgets(
    'RssFeedsTabView scrolls last feed clear of MiniPlayer and bottom bar',
    (tester) async {
      tester.view.physicalSize = const Size(600 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3.0;
      tester.view.padding = const FakeViewPadding(bottom: 34 * 3);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);

      final baseDate = DateTime(2026, 1, 30);
      final feeds = List.generate(
        20,
        (i) => RssFeed(
          id: 'feed_$i',
          title: 'Podcast Feed ${i + 1}',
          url: 'https://example.com/rss_$i.xml',
          createdAt: baseDate,
        ),
      );

      when(
        () => mockRssFeedBloc.state,
      ).thenReturn(RssFeedState(status: RssFeedStatus.loaded, feeds: feeds));

      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);

      late double expectedSpacing;
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<RssFeedBloc>.value(value: mockRssFeedBloc),
            BlocProvider<PlayerBloc>.value(value: mockPlayerBloc),
            BlocProvider<RemoteBloc>.value(value: mockRemoteBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.light(
              AppThemeScheme.ember,
            ).copyWith(platform: TargetPlatform.iOS),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) {
                expectedSpacing = context.bottomBarSpacing(
                  hasActiveTrack: true,
                );
                return RssFeedsTabView(scrollController: scrollController);
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      scrollController.jumpTo(scrollController.position.maxScrollExtent);
      await tester.pumpAndSettle();

      final lastFeedFinder = find.text('Podcast Feed 20');
      expect(lastFeedFinder, findsOneWidget);

      final lastFeedTileRect = tester.getRect(
        find.ancestor(of: lastFeedFinder, matching: find.byType(ListTile)),
      );
      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(
        lastFeedTileRect.bottom,
        lessThanOrEqualTo(screenHeight - expectedSpacing + 0.5),
      );
    },
  );
}
