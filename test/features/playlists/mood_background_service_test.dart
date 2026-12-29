// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/playlists/data/mood_background_service.dart';
import 'package:ember_audio/features/playlists/data/mood_scoring_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockMoodScoringService extends Mock implements MoodScoringService {}

void main() {
  group('MoodBackgroundService', () {
    late MockMoodScoringService mockScoringService;
    late MoodBackgroundService service;

    setUp(() {
      mockScoringService = MockMoodScoringService();
      service = MoodBackgroundService(mockScoringService);
    });

    tearDown(() {
      service.setStreamingActive(false);
      service.dispose();
    });

    test('trigger processes queue while hasUnanalyzedTracks is true', () async {
      var callCount = 0;
      when(() => mockScoringService.hasUnanalyzedTracks()).thenAnswer((
        _,
      ) async {
        callCount++;
        return callCount <= 2;
      });

      when(
        () => mockScoringService.analyzeUnanalyzedTracks(
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => const Success(10));

      service.trigger();

      // Wait for debounce (500ms) + processing cycle
      await Future<void>.delayed(const Duration(milliseconds: 800));

      verify(
        () => mockScoringService.analyzeUnanalyzedTracks(limit: 20),
      ).called(2);
    });

    test(
      'trigger stops when analyzeUnanalyzedTracks returns 0 (e.g. deferred on cellular)',
      () async {
        when(
          () => mockScoringService.hasUnanalyzedTracks(),
        ).thenAnswer((_) async => true);
        when(
          () => mockScoringService.analyzeUnanalyzedTracks(
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => const Success(0));

        service.trigger();

        await Future<void>.delayed(const Duration(milliseconds: 700));

        verify(
          () => mockScoringService.analyzeUnanalyzedTracks(limit: 20),
        ).called(1);
      },
    );

    test('dispose cancels timers', () {
      service.init();
      service.trigger();
      expect(() => service.dispose(), returnsNormally);
    });

    test(
      'setStreamingActive(true) pauses background mood processing',
      () async {
        when(
          () => mockScoringService.hasUnanalyzedTracks(),
        ).thenAnswer((_) async => true);
        when(
          () => mockScoringService.analyzeUnanalyzedTracks(
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => const Success(5));

        service.setStreamingActive(true);
        service.trigger();

        await Future<void>.delayed(const Duration(milliseconds: 700));

        verifyNever(
          () => mockScoringService.analyzeUnanalyzedTracks(
            limit: any(named: 'limit'),
          ),
        );
      },
    );
  });
}
