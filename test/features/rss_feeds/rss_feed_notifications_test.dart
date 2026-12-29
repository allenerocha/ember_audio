// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_feed.dart';
import 'package:ember_audio/features/rss_feeds/domain/repositories/rss_feed_repository.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_bloc.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_event.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRssFeedRepository extends Mock implements RssFeedRepository {}

void main() {
  group('RssFeed notificationsEnabled', () {
    test('defaults to true', () {
      final feed = RssFeed(
        id: 'test_feed',
        title: 'Test Podcast',
        url: 'https://example.com/rss.xml',
        createdAt: DateTime.now(),
      );

      expect(feed.notificationsEnabled, isTrue);
    });

    test('copyWith updates notificationsEnabled correctly', () {
      final feed = RssFeed(
        id: 'test_feed',
        title: 'Test Podcast',
        url: 'https://example.com/rss.xml',
        createdAt: DateTime.now(),
        notificationsEnabled: true,
      );

      final updated = feed.copyWith(notificationsEnabled: false);
      expect(updated.notificationsEnabled, isFalse);

      final reEnabled = updated.copyWith(notificationsEnabled: true);
      expect(reEnabled.notificationsEnabled, isTrue);
    });
  });

  group('RssFeed autoDownloadEnabled', () {
    test('defaults to false', () {
      final feed = RssFeed(
        id: 'test_feed',
        title: 'Test Podcast',
        url: 'https://example.com/rss.xml',
        createdAt: DateTime.now(),
      );

      expect(feed.autoDownloadEnabled, isFalse);
    });

    test('copyWith updates autoDownloadEnabled correctly', () {
      final feed = RssFeed(
        id: 'test_feed',
        title: 'Test Podcast',
        url: 'https://example.com/rss.xml',
        createdAt: DateTime.now(),
        autoDownloadEnabled: false,
      );

      final updated = feed.copyWith(autoDownloadEnabled: true);
      expect(updated.autoDownloadEnabled, isTrue);

      final reDisabled = updated.copyWith(autoDownloadEnabled: false);
      expect(reDisabled.autoDownloadEnabled, isFalse);
    });
  });

  group('RssFeedBloc notifications toggle', () {
    late MockRssFeedRepository mockRepository;

    setUp(() {
      mockRepository = MockRssFeedRepository();
    });

    blocTest<RssFeedBloc, RssFeedState>(
      'calls setFeedNotificationsEnabled on repository when RssFeedNotificationsToggled is added',
      build: () {
        when(
          () => mockRepository.setFeedNotificationsEnabled(
            feedId: any(named: 'feedId'),
            enabled: any(named: 'enabled'),
          ),
        ).thenAnswer((_) async => const Success(null));
        return RssFeedBloc(mockRepository);
      },
      act: (bloc) => bloc.add(
        const RssFeedNotificationsToggled(feedId: 'test_feed', enabled: false),
      ),
      verify: (_) {
        verify(
          () => mockRepository.setFeedNotificationsEnabled(
            feedId: 'test_feed',
            enabled: false,
          ),
        ).called(1);
      },
    );
  });

  group('RssFeedBloc auto-download toggle', () {
    late MockRssFeedRepository mockRepository;

    setUp(() {
      mockRepository = MockRssFeedRepository();
    });

    blocTest<RssFeedBloc, RssFeedState>(
      'calls setFeedAutoDownloadEnabled on repository when RssFeedAutoDownloadToggled is added',
      build: () {
        when(
          () => mockRepository.setFeedAutoDownloadEnabled(
            feedId: any(named: 'feedId'),
            enabled: any(named: 'enabled'),
          ),
        ).thenAnswer((_) async => const Success(null));
        return RssFeedBloc(mockRepository);
      },
      act: (bloc) => bloc.add(
        const RssFeedAutoDownloadToggled(feedId: 'test_feed', enabled: true),
      ),
      verify: (_) {
        verify(
          () => mockRepository.setFeedAutoDownloadEnabled(
            feedId: 'test_feed',
            enabled: true,
          ),
        ).called(1);
      },
    );

    blocTest<RssFeedBloc, RssFeedState>(
      'passes autoDownloadEnabled and notificationsEnabled when RssFeedAddRequested is added',
      build: () {
        when(
          () => mockRepository.addFeed(
            any(),
            autoDownloadEnabled: any(named: 'autoDownloadEnabled'),
            notificationsEnabled: any(named: 'notificationsEnabled'),
          ),
        ).thenAnswer(
          (_) async => Success(
            RssFeed(
              id: 'test_feed',
              title: 'Test',
              url: 'https://example.com/rss.xml',
              createdAt: DateTime.now(),
              autoDownloadEnabled: true,
              notificationsEnabled: true,
            ),
          ),
        );
        when(
          () => mockRepository.getSubscribedFeeds(),
        ).thenAnswer((_) async => const Success([]));
        return RssFeedBloc(mockRepository);
      },
      act: (bloc) => bloc.add(
        const RssFeedAddRequested(
          'https://example.com/rss.xml',
          autoDownloadEnabled: true,
          notificationsEnabled: true,
        ),
      ),
      verify: (_) {
        verify(
          () => mockRepository.addFeed(
            'https://example.com/rss.xml',
            autoDownloadEnabled: true,
            notificationsEnabled: true,
          ),
        ).called(1);
      },
    );
  });
}
