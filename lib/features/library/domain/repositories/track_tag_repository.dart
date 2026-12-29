// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';

/// Contract for reading and writing per-track raw tags.
abstract class TrackTagRepository {
  /// Returns all [TrackTagEntry] rows for [trackId], ordered with standard
  /// tags first (A-Z), then custom tags (A-Z).
  Future<Result<List<TrackTagEntry>>> getTagsForTrack(String trackId);

  /// Inserts or updates [tags] for [trackId] in the database and, where
  /// supported by the format and platform, writes them to the audio file.
  ///
  /// Any key not already present in `tag_types` is inserted there with
  /// `is_standard = false` before the tag value is stored.
  Future<Result<void>> upsertTags(String trackId, Map<String, String> tags);

  /// Batch inserts or updates tags for multiple tracks.
  /// [trackTags] maps trackId -> {tagKey: tagValue}.
  Future<Result<void>> batchUpsertTags(
    Map<String, Map<String, String>> trackTags,
  );

  /// Reads raw metadata from [filePath] via the media library, compares it
  /// to what is stored in `track_tags` for [trackId], and upserts any changes.
  /// New keys not present in `tag_types` are inserted with `is_standard = false`.
  ///
  /// This is called in the background when a track starts playing, allowing
  /// the DB to stay in sync after external edits.
  Future<Result<void>> syncTagsFromFile(
    String trackId,
    String filePath,
    Map<String, String> rawFileTags,
  );

  /// Returns the full catalogue of available [TagTypeEntry] rows.
  Future<Result<List<TagTypeEntry>>> getAllTagTypes();

  /// Deletes the tag with [tagTypeId] for [trackId] from the database.
  Future<Result<void>> deleteTag(String trackId, String tagTypeId);
}
