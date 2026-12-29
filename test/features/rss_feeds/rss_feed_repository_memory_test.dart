// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/features/remote/data/services/background_http_downloader.dart';
import 'package:ember_audio/features/rss_feeds/data/repositories/rss_feed_repository_impl.dart';
import 'package:ember_audio/features/rss_feeds/data/services/rss_parser_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRssParserService extends Mock implements RssParserService {}

class MockBackgroundHttpDownloader extends Mock
    implements BackgroundHttpDownloader {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late MockRssParserService mockParser;
  late MockBackgroundHttpDownloader mockDownloader;
  late RssFeedRepositoryImpl repository;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    mockParser = MockRssParserService();
    mockDownloader = MockBackgroundHttpDownloader();
    repository = RssFeedRepositoryImpl(db, mockParser, mockDownloader);

    // Seed 2 feeds
    await db
        .into(db.rssFeeds)
        .insert(
          RssFeedsCompanion.insert(
            id: 'feed_1',
            title: 'Tech Daily',
            url: 'https://example.com/feed1.xml',
            createdAtMs: 1000,
          ),
        );

    await db
        .into(db.rssFeeds)
        .insert(
          RssFeedsCompanion.insert(
            id: 'feed_2',
            title: 'Science Weekly',
            url: 'https://example.com/feed2.xml',
            createdAtMs: 2000,
          ),
        );

    // Seed 50 episodes for feed_1 (one is new)
    for (var i = 1; i <= 50; i++) {
      await db
          .into(db.rssEpisodes)
          .insert(
            RssEpisodesCompanion.insert(
              id: 'ep_1_$i',
              feedId: 'feed_1',
              title: 'Tech Episode $i',
              audioUrl: 'https://example.com/audio/1_$i.mp3',
              pubDateMs: Value(10000 + i * 1000),
              createdAtMs: 10000 + i * 1000,
              isNew: Value(i == 50),
            ),
          );
    }

    // Seed 30 episodes for feed_2 (none are new)
    for (var i = 1; i <= 30; i++) {
      await db
          .into(db.rssEpisodes)
          .insert(
            RssEpisodesCompanion.insert(
              id: 'ep_2_$i',
              feedId: 'feed_2',
              title: 'Science Episode $i',
              audioUrl: 'https://example.com/audio/2_$i.mp3',
              pubDateMs: Value(20000 + i * 1000),
              createdAtMs: 20000 + i * 1000,
              isNew: const Value(false),
            ),
          );
    }
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'getSubscribedFeeds with includeAllEpisodes=false loads zero episodes but accurate counts',
    () async {
      final result = await repository.getSubscribedFeeds(
        includeAllEpisodes: false,
      );
      expect(result.isSuccess, isTrue);

      final feeds = result.dataOrThrow;
      expect(feeds.length, equals(2));

      final feed1 = feeds.firstWhere((f) => f.id == 'feed_1');
      final feed2 = feeds.firstWhere((f) => f.id == 'feed_2');

      // Episodes list is empty to prevent massive heap consumption
      expect(feed1.episodes, isEmpty);
      expect(feed2.episodes, isEmpty);

      // Counts and indicators are accurately populated from fast SQL aggregates
      expect(feed1.episodeCount, equals(50));
      expect(feed1.hasNewEpisodes, isTrue);

      expect(feed2.episodeCount, equals(30));
      expect(feed2.hasNewEpisodes, isFalse);
    },
  );

  test(
    'getSubscribedFeeds with includeAllEpisodes=true loads full episode entities when requested',
    () async {
      final result = await repository.getSubscribedFeeds(
        includeAllEpisodes: true,
      );
      expect(result.isSuccess, isTrue);

      final feeds = result.dataOrThrow;
      final feed1 = feeds.firstWhere((f) => f.id == 'feed_1');
      final feed2 = feeds.firstWhere((f) => f.id == 'feed_2');

      expect(feed1.episodes.length, equals(50));
      expect(feed2.episodes.length, equals(30));
      expect(feed1.episodeCount, equals(50));
      expect(feed2.episodeCount, equals(30));
    },
  );

  test(
    'getEpisodesForFeed returns paginated episodes ordered by pubDate descending',
    () async {
      final result = await repository.getEpisodesForFeed(
        'feed_1',
        limit: 10,
        offset: 0,
      );
      expect(result.isSuccess, isTrue);

      final episodes = result.dataOrThrow;
      expect(episodes.length, equals(10));
      // Most recent episode was episode 50
      expect(episodes.first.id, equals('ep_1_50'));
      expect(episodes.last.id, equals('ep_1_41'));
    },
  );

  test(
    'watchSubscribedFeeds stream emits lightweight feeds with zero episode allocations',
    () async {
      final firstEmission = await repository.watchSubscribedFeeds().first;
      expect(firstEmission.length, equals(2));

      final feed1 = firstEmission.firstWhere((f) => f.id == 'feed_1');
      expect(feed1.episodes, isEmpty);
      expect(feed1.episodeCount, equals(50));
      expect(feed1.hasNewEpisodes, isTrue);
    },
  );

  test(
    'watchSubscribedFeeds reacts to tableUpdates in rss_episodes and rss_feeds',
    () async {
      final emissions = <List<dynamic>>[];
      final sub = repository.watchSubscribedFeeds().listen(emissions.add);

      // Wait for initial emission (100ms debounce)
      await Future<void>.delayed(const Duration(milliseconds: 250));
      expect(emissions.length, equals(1));
      expect(
        emissions.last.firstWhere((f) => f.id == 'feed_2').episodeCount,
        equals(30),
      );
      expect(
        emissions.last.firstWhere((f) => f.id == 'feed_2').hasNewEpisodes,
        isFalse,
      );

      // Insert a new episode into feed_2 -> triggers tableUpdates on rss_episodes
      await db
          .into(db.rssEpisodes)
          .insert(
            RssEpisodesCompanion.insert(
              id: 'ep_2_31',
              feedId: 'feed_2',
              title: 'Science Episode 31',
              audioUrl: 'https://example.com/audio/2_31.mp3',
              pubDateMs: const Value(99000),
              createdAtMs: 99000,
              isNew: const Value(true),
            ),
          );

      await Future<void>.delayed(const Duration(milliseconds: 250));
      expect(emissions.length, equals(2));
      final updatedFeed2 = emissions.last.firstWhere((f) => f.id == 'feed_2');
      expect(updatedFeed2.episodes, isEmpty);
      expect(updatedFeed2.episodeCount, equals(31));
      expect(updatedFeed2.hasNewEpisodes, isTrue);

      await sub.cancel();
    },
  );
}
