// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:drift/drift.dart';
import 'package:ember_audio/core/database/app_database.dart' as db;
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/failure.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/playlists/data/mood_scoring_service.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:injectable/injectable.dart';

/// Maximum tracks included in a mood-generated playlist.
const int kMoodPlaylistTrackCap = 50;

/// Minimum mood score (0–1) required for inclusion.
const double kMoodPlaylistMinScore = 0.40;

/// Scores library tracks using on-device ML audio analysis and manages mood playlists.
@lazySingleton
class MoodPlaylistService {
  /// Creates a mood playlist service.
  MoodPlaylistService(
    this._database,
    this._playlistRepository, [
    this._moodScoringService,
  ]);

  final db.AppDatabase _database;
  final PlaylistRepository _playlistRepository;
  final MoodScoringService? _moodScoringService;

  /// Creates a mood playlist for [mood], or regenerates the existing one.
  Future<Result<Playlist>> createOrRegenerateForMood(String mood) async {
    // Proactively score a batch of unanalyzed tracks if present.
    if (_moodScoringService != null) {
      final hasPending = await _moodScoringService.hasUnanalyzedTracks();
      if (hasPending) {
        await _moodScoringService.analyzeUnanalyzedTracks(limit: 50);
      }
    }

    final existingResult = await _playlistRepository.findPlaylistByMood(mood);
    if (existingResult.isFailure) {
      return ErrorResult((existingResult as ErrorResult<Playlist?>).failure);
    }
    final existing = (existingResult as Success<Playlist?>).value;

    if (existing != null) {
      final regen = await _replaceWithScoredTracks(existing.id, mood);
      if (regen.isFailure) {
        return ErrorResult((regen as ErrorResult<void>).failure);
      }
      return Success(existing);
    }

    final createResult = await _playlistRepository.createPlaylist(
      mood,
      mood: mood,
    );
    if (createResult.isFailure) {
      return ErrorResult((createResult as ErrorResult<Playlist>).failure);
    }
    final playlist = (createResult as Success<Playlist>).value;

    final replaceResult = await _replaceWithScoredTracks(playlist.id, mood);
    if (replaceResult.isFailure) {
      return ErrorResult((replaceResult as ErrorResult<void>).failure);
    }
    return Success(playlist);
  }

  /// Regenerates tracks for an existing mood playlist.
  Future<Result<void>> regenerate(String playlistId) async {
    try {
      final row = await (_database.select(
        _database.playlists,
      )..where((p) => p.id.equals(playlistId))).getSingleOrNull();
      if (row == null) {
        return const ErrorResult(NotFoundFailure('Playlist not found'));
      }
      final mood = row.mood;
      if (mood == null || mood.isEmpty) {
        return const ErrorResult(
          ValidationFailure('Playlist is not mood-generated'),
        );
      }
      return await _replaceWithScoredTracks(playlistId, mood);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  /// Regenerates every mood-generated playlist.
  Future<Result<void>> regenerateAll() async {
    final listResult = await _playlistRepository.getMoodPlaylists();
    if (listResult.isFailure) {
      return ErrorResult((listResult as ErrorResult<List<Playlist>>).failure);
    }
    final playlists = (listResult as Success<List<Playlist>>).value;
    for (final playlist in playlists) {
      final mood = playlist.mood;
      if (mood == null) continue;
      final result = await _replaceWithScoredTracks(playlist.id, mood);
      if (result.isFailure) return result;
    }
    return const Success(null);
  }

  Future<Result<void>> _replaceWithScoredTracks(
    String playlistId,
    String mood,
  ) async {
    final trackIdsResult = await scoreTrackIdsForMood(mood);
    if (trackIdsResult.isFailure) {
      return ErrorResult((trackIdsResult as ErrorResult<List<String>>).failure);
    }
    final trackIds = (trackIdsResult as Success<List<String>>).value;
    return _playlistRepository.replaceTracks(playlistId, trackIds);
  }

  /// Returns up to [kMoodPlaylistTrackCap] track IDs ranked for [mood].
  ///
  /// Uses on-device ML mood scores from [track_mood_scores]; only tracks with
  /// score above [kMoodPlaylistMinScore] are included. Ties are randomized so
  /// playlist regeneration varies.
  Future<Result<List<String>>> scoreTrackIdsForMood(String mood) async {
    try {
      final rows = await _database
          .customSelect(
            '''
            SELECT
              t.id AS track_id,
              t.title,
              tms.score AS mood_score
            FROM tracks t
            JOIN track_mood_scores tms ON t.id = tms.track_id
            WHERE tms.mood = ?
              AND t.delete_at_ms IS NULL
              AND tms.score >= ?
            ORDER BY tms.score DESC, RANDOM()
            LIMIT ?
            ''',
            variables: [
              Variable.withString(mood),
              Variable.withReal(kMoodPlaylistMinScore),
              Variable.withInt(kMoodPlaylistTrackCap),
            ],
            readsFrom: {_database.tracks, _database.trackMoodScores},
          )
          .get();

      return Success(
        rows.map((r) => r.read<String>('track_id')).toList(growable: false),
      );
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }
}
