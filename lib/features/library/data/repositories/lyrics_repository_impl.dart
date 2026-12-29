// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/lyric.dart';
import 'package:ember_audio/core/error/failure.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/features/library/data/embedded_lyrics_reader.dart';
import 'package:ember_audio/features/library/domain/repositories/lyrics_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/remote/data/services/remote_audio_tag_prober.dart';
import 'package:ember_audio/features/remote/data/services/remote_cache_manager.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Drift and filesystem-backed implementation of [LyricsRepository].
@LazySingleton(as: LyricsRepository)
class LyricsRepositoryImpl implements LyricsRepository {
  /// Creates a [LyricsRepositoryImpl].
  const LyricsRepositoryImpl(this._trackTagRepository);

  final TrackTagRepository _trackTagRepository;

  Future<Directory> _getLyricsDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'lyrics'));
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<String> _getLyricsFilePath(Track track) async {
    final lyricsDir = await _getLyricsDirectory();
    return p.join(lyricsDir.path, '${track.id}.lrc');
  }

  String _getLegacySidecarLrcPath(String trackPath) {
    final dir = p.dirname(trackPath);
    final basenameWithoutExt = p.basenameWithoutExtension(trackPath);
    return p.join(dir, '$basenameWithoutExt.lrc');
  }

  @override
  Future<Result<Lyrics?>> getLyricsForTrack(Track track) async {
    try {
      // 1. Check dedicated lyrics directory file (<app_docs>/lyrics/<track_id>.lrc)
      final lyricsPath = await _getLyricsFilePath(track);
      final lyricsFile = File(lyricsPath);
      if (await lyricsFile.exists()) {
        final content = await lyricsFile.readAsString();
        final parsed = LrcParser.parse(content, sourcePath: lyricsPath);
        if (!parsed.isEmpty) {
          return Success(parsed);
        }
      }

      // 1b. Check dedicated lyrics directory with track basename (<app_docs>/lyrics/<basename>.lrc)
      final lyricsDir = await _getLyricsDirectory();
      final basenameLrcPath = p.join(
        lyricsDir.path,
        '${p.basenameWithoutExtension(track.path)}.lrc',
      );
      final basenameLrcFile = File(basenameLrcPath);
      if (await basenameLrcFile.exists()) {
        final content = await basenameLrcFile.readAsString();
        final parsed = LrcParser.parse(content, sourcePath: basenameLrcPath);
        if (!parsed.isEmpty) {
          return Success(parsed);
        }
      }

      // 1c. Check legacy sidecar .lrc file next to track file
      final legacySidecarPath = _getLegacySidecarLrcPath(track.path);
      final legacySidecarFile = File(legacySidecarPath);
      if (await legacySidecarFile.exists()) {
        final content = await legacySidecarFile.readAsString();
        final parsed = LrcParser.parse(content, sourcePath: legacySidecarPath);
        if (!parsed.isEmpty) {
          return Success(parsed);
        }
      }

      // 2. Check DB track tags via TrackTagRepository
      final tagsResult = await _trackTagRepository.getTagsForTrack(track.id);
      if (tagsResult is Success<List<TrackTagEntry>>) {
        final tags = tagsResult.value;
        TrackTagEntry? syncedTag;
        TrackTagEntry? lyricsTag;
        TrackTagEntry? unsyncedTag;

        for (final t in tags) {
          final norm = t.tagTypeId
              .toUpperCase()
              .replaceAll(' ', '')
              .replaceAll('_', '')
              .replaceAll('-', '');
          if (norm == 'SYNCEDLYRICS' || norm == 'SYLT') {
            if (t.value.trim().isNotEmpty) syncedTag ??= t;
          } else if (norm == 'LYRICS') {
            if (t.value.trim().isNotEmpty) lyricsTag ??= t;
          } else if (norm == 'UNSYNCEDLYRICS' || norm == 'USLT') {
            if (t.value.trim().isNotEmpty) unsyncedTag ??= t;
          }
        }

        // Check for synced lyrics first:
        // 1) Explicit SYNCEDLYRICS / SYLT tag
        if (syncedTag != null) {
          final parsed = LrcParser.parse(syncedTag.value);
          if (!parsed.isEmpty) {
            return Success(parsed);
          }
        }

        // 2) LYRICS tag (can be synced if it contains timestamps, or unsynced)
        Lyrics? unsyncedFromLyrics;
        if (lyricsTag != null) {
          final parsed = LrcParser.parse(lyricsTag.value);
          if (!parsed.isEmpty) {
            if (parsed.isSynced) {
              return Success(parsed);
            }
            unsyncedFromLyrics = parsed;
          }
        }

        // Fallback to unsynced lyrics:
        if (unsyncedFromLyrics != null) {
          return Success(unsyncedFromLyrics);
        }

        // 3) UNSYNCEDLYRICS tag
        if (unsyncedTag != null) {
          final parsed = LrcParser.parse(unsyncedTag.value);
          if (!parsed.isEmpty) {
            return Success(parsed);
          }
        }
      }

      // 3. Fallback: check audio file native tags
      var trackFile = File(track.path);

      if (!await trackFile.exists() && track.isRemote) {
        final details = track.remoteDetails;
        if (details != null) {
          final cached = await const RemoteCacheManager().getCacheFile(
            details.$1,
            details.$2,
          );
          if (await cached.exists()) {
            trackFile = cached;
          }
        }
      }

      if (await trackFile.exists()) {
        final lowerPath = trackFile.path.toLowerCase();
        final isSupported = supportedFileExtensions.any(lowerPath.endsWith);
        if (isSupported) {
          try {
            final lyricsMap = readEmbeddedLyricsMap(trackFile);
            if (lyricsMap.isNotEmpty) {
              await _trackTagRepository.upsertTags(track.id, lyricsMap);
              final best = selectBestLyricsFromMap(lyricsMap);
              if (best != null && best.isNotEmpty) {
                final parsed = LrcParser.parse(best);
                if (!parsed.isEmpty) {
                  return Success(parsed);
                }
              }
            }
          } catch (error, stack) {
            CrashlyticsService.recordNonFatal(
              error,
              stack,
              reason: 'Embedded lyrics read failed for ${track.id}',
            );
          }
        }
      }

      // 4. Fallback for remote streaming tracks via stream probing
      if (track.path.startsWith('http://') ||
          track.path.startsWith('https://')) {
        try {
          final probeResult = await const RemoteAudioTagProber().probeStream(
            track.path,
          );
          if (probeResult.rawTags.isNotEmpty) {
            final lyricsTags = <String, String>{};
            for (final entry in probeResult.rawTags.entries) {
              final norm = entry.key
                  .toUpperCase()
                  .replaceAll(' ', '')
                  .replaceAll('_', '')
                  .replaceAll('-', '');
              if (norm == 'SYNCEDLYRICS' ||
                  norm == 'LYRICS' ||
                  norm == 'UNSYNCEDLYRICS') {
                lyricsTags[norm] = entry.value;
              }
            }
            if (lyricsTags.isNotEmpty) {
              await _trackTagRepository.upsertTags(track.id, lyricsTags);
              final best = selectBestLyricsFromMap(lyricsTags);
              if (best != null && best.isNotEmpty) {
                final parsed = LrcParser.parse(best);
                if (!parsed.isEmpty) {
                  return Success(parsed);
                }
              }
            }
          }
        } catch (_) {}
      }

      return const Success(null);
    } on Object catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'getLyricsForTrack failed for ${track.id}',
      );
      return ErrorResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<Lyrics>> setLyricsFileForTrack(
    Track track,
    String lrcFilePath,
  ) async {
    try {
      final sourceFile = File(lrcFilePath);
      if (!await sourceFile.exists()) {
        return ErrorResult(
          const FileFailure('Selected .lrc file does not exist'),
        );
      }

      final content = await sourceFile.readAsString();
      final destinationPath = await _getLyricsFilePath(track);

      if (sourceFile.path != destinationPath) {
        await sourceFile.copy(destinationPath);
      }

      final parsed = LrcParser.parse(content, sourcePath: destinationPath);
      final tagsToSave = <String, String>{'LYRICS': content};
      if (parsed.isSynced) {
        tagsToSave['SYNCEDLYRICS'] = content;
      } else {
        tagsToSave['UNSYNCEDLYRICS'] = content;
      }
      await _trackTagRepository.upsertTags(track.id, tagsToSave);

      return Success(parsed);
    } on Object catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'setLyricsFileForTrack failed for ${track.id}',
      );
      return ErrorResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<Lyrics>> saveLyricsTagForTrack(
    Track track,
    String lyricsText,
  ) async {
    try {
      final parsed = LrcParser.parse(lyricsText);
      final tagsToSave = <String, String>{'LYRICS': lyricsText};
      if (parsed.isSynced) {
        tagsToSave['SYNCEDLYRICS'] = lyricsText;
      } else {
        tagsToSave['UNSYNCEDLYRICS'] = lyricsText;
      }
      await _trackTagRepository.upsertTags(track.id, tagsToSave);

      final destinationPath = await _getLyricsFilePath(track);
      final lyricsFile = File(destinationPath);
      await lyricsFile.writeAsString(lyricsText);

      return Success(LrcParser.parse(lyricsText, sourcePath: destinationPath));
    } on Object catch (e, stack) {
      CrashlyticsService.recordNonFatal(
        e,
        stack,
        reason: 'saveLyricsTagForTrack failed for ${track.id}',
      );
      return ErrorResult(DatabaseFailure(e.toString()));
    }
  }
}
