// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/player/data/playback_session_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('PlaybackSessionStore', () {
    test('returns null when no session is saved', () async {
      final store = PlaybackSessionStore();
      expect(await store.load(), isNull);
    });

    test('round-trips a session', () async {
      final store = PlaybackSessionStore();
      const session = PlaybackSession(
        queueTrackIds: ['a', 'b', 'c'],
        originalQueueTrackIds: ['c', 'a', 'b'],
        queueIndex: 1,
        positionMs: 42000,
      );

      await store.save(session);
      final loaded = await store.load();

      expect(loaded, isNotNull);
      expect(loaded!.queueTrackIds, ['a', 'b', 'c']);
      expect(loaded.originalQueueTrackIds, ['c', 'a', 'b']);
      expect(loaded.queueIndex, 1);
      expect(loaded.positionMs, 42000);
    });

    test('clear removes the session', () async {
      final store = PlaybackSessionStore();
      await store.save(
        const PlaybackSession(
          queueTrackIds: ['a'],
          originalQueueTrackIds: ['a'],
          queueIndex: 0,
          positionMs: 10,
        ),
      );
      await store.clear();
      expect(await store.load(), isNull);
    });

    test('saving an empty queue clears the session', () async {
      final store = PlaybackSessionStore();
      await store.save(
        const PlaybackSession(
          queueTrackIds: ['a'],
          originalQueueTrackIds: ['a'],
          queueIndex: 0,
          positionMs: 10,
        ),
      );
      await store.save(
        const PlaybackSession(
          queueTrackIds: [],
          originalQueueTrackIds: [],
          queueIndex: 0,
          positionMs: 0,
        ),
      );
      expect(await store.load(), isNull);
    });
    test('round-trips a session with podcast episode ids', () async {
      final store = PlaybackSessionStore();
      const session = PlaybackSession(
        queueTrackIds: ['rss_ep_123', 'rss_ep_456'],
        originalQueueTrackIds: ['rss_ep_123', 'rss_ep_456'],
        queueIndex: 0,
        positionMs: 125000,
      );

      await store.save(session);
      final loaded = await store.load();

      expect(loaded, isNotNull);
      expect(loaded!.queueTrackIds, ['rss_ep_123', 'rss_ep_456']);
      expect(loaded.originalQueueTrackIds, ['rss_ep_123', 'rss_ep_456']);
      expect(loaded.queueIndex, 0);
      expect(loaded.positionMs, 125000);
    });
  });
}
