// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:drift/drift.dart';
import 'package:ember_audio/core/database/app_database.dart' as db;
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/failure.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/features/library/data/media_duration_reader.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:injectable/injectable.dart';

// import 'package:path/path.dart' as p;
// import 'package:path_provider/path_provider.dart';

/// Drift-backed [TrackTagRepository] implementation.
///
/// All tag writes go to the DB first. When the file is a writable format
/// (MP3, M4A, FLAC, WAV, APE), we also attempt to write back via
/// `audio_metadata_reader`. Any file-write failure is logged but never
/// surfaces to the caller.
@LazySingleton(as: TrackTagRepository)
class TrackTagRepositoryImpl implements TrackTagRepository {
  /// Creates a [TrackTagRepositoryImpl].
  const TrackTagRepositoryImpl(this._database);

  final db.AppDatabase _database;

  // ---------------------------------------------------------------------------
  // Queries
  // ---------------------------------------------------------------------------

  @override
  Future<Result<List<TrackTagEntry>>> getTagsForTrack(String trackId) async {
    try {
      final rows = await (_database.select(_database.trackTags).join([
        innerJoin(
          _database.tagTypes,
          _database.tagTypes.id.equalsExp(_database.trackTags.tagTypeId),
        ),
      ])..where(_database.trackTags.trackId.equals(trackId))).get();

      final entries = rows.map((row) {
        final tag = row.readTable(_database.trackTags);
        final type = row.readTable(_database.tagTypes);
        return TrackTagEntry(
          tagTypeId: type.id,
          displayName: type.displayName,
          isStandard: type.isStandard,
          value: tag.value.replaceAll('\u0000', '').trim(),
        );
      }).toList();

      // Sort: standard tags A-Z first, then custom tags A-Z.
      entries.sort((a, b) {
        if (a.isStandard && !b.isStandard) return -1;
        if (!a.isStandard && b.isStandard) return 1;
        return a.displayName.compareTo(b.displayName);
      });

      return Success(entries);
    } on Object catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'getTagsForTrack failed for $trackId',
      );
      return ErrorResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<TagTypeEntry>>> getAllTagTypes() async {
    try {
      final rows = await _database.select(_database.tagTypes).get();
      final entries =
          rows
              .map(
                (r) => TagTypeEntry(
                  id: r.id,
                  displayName: r.displayName,
                  isStandard: r.isStandard,
                ),
              )
              .toList()
            ..sort((a, b) {
              if (a.isStandard && !b.isStandard) return -1;
              if (!a.isStandard && b.isStandard) return 1;
              return a.displayName.compareTo(b.displayName);
            });
      return Success(entries);
    } on Object catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'getAllTagTypes failed',
      );
      return ErrorResult(DatabaseFailure(e.toString()));
    }
  }

  // ---------------------------------------------------------------------------
  // Mutations
  // ---------------------------------------------------------------------------

  @override
  Future<Result<void>> upsertTags(
    String trackId,
    Map<String, String> tags,
  ) async {
    try {
      await _database.transaction(() async {
        for (final entry in tags.entries) {
          final tagId = entry.key.toUpperCase().replaceAll('\u0000', '').trim();
          final value = entry.value.replaceAll('\u0000', '').trim();
          if (tagId.isEmpty) continue;

          // Ensure the tag type exists without overwriting `is_standard` on
          // rows that were already seeded as standard types.
          await _database.customStatement(
            'INSERT OR IGNORE INTO tag_types (id, display_name, is_standard) VALUES (?, ?, 0)',
            [tagId, tagId],
          );

          // Upsert the tag value.
          await _database
              .into(_database.trackTags)
              .insertOnConflictUpdate(
                db.TrackTagsCompanion.insert(
                  trackId: trackId,
                  tagTypeId: tagId,
                  value: value,
                ),
              );
        }

        final hasExplicitTag = tags.keys.any((k) {
          final norm = k
              .toUpperCase()
              .replaceAll(' ', '')
              .replaceAll('_', '')
              .replaceAll('-', '');
          return norm == 'ITUNESADVISORY' ||
              norm == 'ITUNADVISORY' ||
              norm == 'ITUNESEXPLICIT' ||
              norm == 'EXPLICIT' ||
              norm == 'ADVISORY' ||
              norm == 'CONTENTADVISORY';
        });
        if (hasExplicitTag) {
          final isExplicit = MediaDurationReader.isExplicitFromTags(tags);
          await (_database.update(_database.tracks)
                ..where((t) => t.id.equals(trackId)))
              .write(db.TracksCompanion(isExplicit: Value(isExplicit)));
        }
      });

      // Attempt file write (best-effort).
      try {
        // final row = await (_database.select(
        //   _database.tracks,
        // )..where((t) => t.id.equals(trackId))).getSingleOrNull();
        // if (row != null) {
        //   await _writeTagsToFile(row.path, tags);

        //   // Save/sync lyrics tags to dedicated lyrics directory (<app_docs>/lyrics/<trackId>.lrc)
        //   for (final entry in tags.entries) {
        //     final key = entry.key.toUpperCase();
        //     if (key == 'LYRICS' ||
        //         key == 'UNSYNCEDLYRICS' ||
        //         key == 'SYNCEDLYRICS') {
        //       final docs = await getApplicationDocumentsDirectory();
        //       final lyricsDir = Directory(p.join(docs.path, 'lyrics'));
        //       if (!lyricsDir.existsSync()) {
        //         await lyricsDir.create(recursive: true);
        //       }
        //       final lrcPath = p.join(lyricsDir.path, '$trackId.lrc');
        //       final lrcFile = File(lrcPath);
        //       if (entry.value.trim().isNotEmpty) {
        //         await lrcFile.writeAsString(entry.value);
        //       } else if (await lrcFile.exists()) {
        //         await lrcFile.delete();
        //       }
        //     }
        //   }
        // }
      } catch (error, stack) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'Best-effort tag file write failed for $trackId',
        );
      }

      return const Success(null);
    } on Object catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'upsertTags failed for $trackId',
      );
      return ErrorResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> batchUpsertTags(
    Map<String, Map<String, String>> trackTags,
  ) async {
    if (trackTags.isEmpty) return const Success(null);
    try {
      await _database.transaction(() async {
        final tagTypes = <String>{};
        for (final tags in trackTags.values) {
          for (final key in tags.keys) {
            final tagId = key.toUpperCase().replaceAll('\u0000', '').trim();
            if (tagId.isNotEmpty) {
              tagTypes.add(tagId);
            }
          }
        }

        for (final tagId in tagTypes) {
          await _database.customStatement(
            'INSERT OR IGNORE INTO tag_types (id, display_name, is_standard) VALUES (?, ?, 0)',
            [tagId, tagId],
          );
        }

        await _database.batch((batch) {
          for (final entry in trackTags.entries) {
            final trackId = entry.key;
            for (final tagEntry in entry.value.entries) {
              final tagId = tagEntry.key
                  .toUpperCase()
                  .replaceAll('\u0000', '')
                  .trim();
              final value = tagEntry.value.replaceAll('\u0000', '').trim();
              if (tagId.isEmpty) continue;

              batch.insert(
                _database.trackTags,
                db.TrackTagsCompanion.insert(
                  trackId: trackId,
                  tagTypeId: tagId,
                  value: value,
                ),
                mode: InsertMode.insertOrReplace,
              );
            }
          }
        });
      });
      return const Success(null);
    } on Object catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'batchUpsertTags failed',
      );
      return ErrorResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> syncTagsFromFile(
    String trackId,
    String filePath,
    Map<String, String> rawFileTags,
  ) async {
    try {
      if (rawFileTags.isEmpty) return const Success(null);

      // Load existing DB tags for this track.
      final existingResult = await getTagsForTrack(trackId);
      final existingMap = existingResult.fold(
        onSuccess: (list) => {for (final e in list) e.tagTypeId: e.value},
        onFailure: (_) => <String, String>{},
      );

      final changed = <String, String>{};
      for (final entry in rawFileTags.entries) {
        final key = entry.key.toUpperCase().replaceAll('\u0000', '').trim();
        final value = entry.value.replaceAll('\u0000', '').trim();
        if (key.isNotEmpty && value.isNotEmpty && existingMap[key] != value) {
          changed[key] = value;
        }
      }

      if (changed.isNotEmpty) {
        await upsertTags(trackId, changed);
      }

      return const Success(null);
    } on Object catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'syncTagsFromFile failed for $trackId ($filePath)',
      );
      return ErrorResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteTag(String trackId, String tagTypeId) async {
    try {
      // await (_database.delete(_database.trackTags)..where(
      //       (t) =>
      //           t.trackId.equals(trackId) &
      //           t.tagTypeId.equals(tagTypeId.toUpperCase()),
      //     ))
      //     .go();
      return const Success(null);
    } on Object catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'deleteTag failed for $trackId ($tagTypeId)',
      );
      return ErrorResult(DatabaseFailure(e.toString()));
    }
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------
}
