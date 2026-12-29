// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart' hide Playlist;
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/playlists/data/mood_playlist_service.dart';
import 'package:ember_audio/features/playlists/data/mood_scoring_service.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPlaylistRepository extends Mock implements PlaylistRepository {}

class MockMoodScoringService extends Mock implements MoodScoringService {}

void main() {
  group('MoodPlaylistService', () {
    late AppDatabase db;
    late MockPlaylistRepository mockRepo;
    late MockMoodScoringService mockScoringService;
    late MoodPlaylistService service;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      mockRepo = MockPlaylistRepository();
      mockScoringService = MockMoodScoringService();
      service = MoodPlaylistService(db, mockRepo, mockScoringService);

      when(
        () => mockScoringService.hasUnanalyzedTracks(),
      ).thenAnswer((_) async => false);
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'scoreTrackIdsForMood returns tracks meeting minimum score in descending order',
      () async {
        final now = DateTime.now().millisecondsSinceEpoch;

        // Track 1: Highly energetic (0.9)
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'track-1',
                path: '/t1.mp3',
                title: 'High Energy',
                durationMs: const Value(120000),
                format: 'mp3',
                source: TrackSource.local,
                createdAtMs: now,
              ),
            );
        await db
            .into(db.trackMoodScores)
            .insert(
              TrackMoodScoresCompanion.insert(
                trackId: 'track-1',
                mood: 'Energetic',
                score: 0.9,
                analyzedAtMs: now,
              ),
            );

        // Track 2: Moderately energetic (0.65)
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'track-2',
                path: '/t2.mp3',
                title: 'Mid Energy',
                durationMs: const Value(120000),
                format: 'mp3',
                source: TrackSource.local,
                createdAtMs: now,
              ),
            );
        await db
            .into(db.trackMoodScores)
            .insert(
              TrackMoodScoresCompanion.insert(
                trackId: 'track-2',
                mood: 'Energetic',
                score: 0.65,
                analyzedAtMs: now,
              ),
            );

        // Track 3: Below threshold (0.3)
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'track-3',
                path: '/t3.mp3',
                title: 'Low Energy',
                durationMs: const Value(120000),
                format: 'mp3',
                source: TrackSource.local,
                createdAtMs: now,
              ),
            );
        await db
            .into(db.trackMoodScores)
            .insert(
              TrackMoodScoresCompanion.insert(
                trackId: 'track-3',
                mood: 'Energetic',
                score: 0.3,
                analyzedAtMs: now,
              ),
            );

        // Track 4: Trashed track (delete_at_ms is set)
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'track-4',
                path: '/t4.mp3',
                title: 'Deleted High Energy',
                durationMs: const Value(120000),
                format: 'mp3',
                source: TrackSource.local,
                createdAtMs: now,
                deleteAtMs: Value(now + 10000),
              ),
            );
        await db
            .into(db.trackMoodScores)
            .insert(
              TrackMoodScoresCompanion.insert(
                trackId: 'track-4',
                mood: 'Energetic',
                score: 0.95,
                analyzedAtMs: now,
              ),
            );

        final result = await service.scoreTrackIdsForMood('Energetic');
        expect(result.isSuccess, isTrue);

        final trackIds = (result as Success<List<String>>).value;
        // Only track-1 and track-2 should be included
        expect(trackIds, containsAllInOrder(['track-1', 'track-2']));
        expect(trackIds, isNot(contains('track-3')));
        expect(trackIds, isNot(contains('track-4')));
      },
    );

    test(
      'createOrRegenerateForMood creates playlist and replaces tracks',
      () async {
        final now = DateTime.now().millisecondsSinceEpoch;
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'track-focus',
                path: '/focus.mp3',
                title: 'Deep Focus',
                durationMs: const Value(180000),
                format: 'mp3',
                source: TrackSource.local,
                createdAtMs: now,
              ),
            );
        await db
            .into(db.trackMoodScores)
            .insert(
              TrackMoodScoresCompanion.insert(
                trackId: 'track-focus',
                mood: 'Focus',
                score: 0.85,
                analyzedAtMs: now,
              ),
            );

        final nowDt = DateTime.now();
        final playlist = Playlist(
          id: 'pl-focus',
          name: 'Focus',
          mood: 'Focus',
          createdAt: nowDt,
          updatedAt: nowDt,
        );

        when(
          () => mockRepo.findPlaylistByMood('Focus'),
        ).thenAnswer((_) async => const Success(null));
        when(
          () => mockRepo.createPlaylist('Focus', mood: 'Focus'),
        ).thenAnswer((_) async => Success(playlist));
        when(
          () => mockRepo.replaceTracks('pl-focus', ['track-focus']),
        ).thenAnswer((_) async => const Success(null));

        final result = await service.createOrRegenerateForMood('Focus');
        expect(result.isSuccess, isTrue);

        verify(() => mockRepo.createPlaylist('Focus', mood: 'Focus')).called(1);
        verify(
          () => mockRepo.replaceTracks('pl-focus', ['track-focus']),
        ).called(1);
      },
    );
  });
}
