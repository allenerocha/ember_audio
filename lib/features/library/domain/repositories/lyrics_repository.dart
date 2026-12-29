// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/lyric.dart';
import 'package:ember_audio/core/error/result.dart';

/// Contract for managing track lyrics.
abstract class LyricsRepository {
  /// Fetches lyrics for [track] from sidecar `.lrc` file, database tags, or audio file.
  Future<Result<Lyrics?>> getLyricsForTrack(Track track);

  /// Copies or links a `.lrc` file to the track's directory as a sidecar `.lrc` file.
  Future<Result<Lyrics>> setLyricsFileForTrack(Track track, String lrcFilePath);

  /// Saves raw lyrics content directly into [track]'s metadata tags.
  Future<Result<Lyrics>> saveLyricsTagForTrack(Track track, String lyricsText);
}
