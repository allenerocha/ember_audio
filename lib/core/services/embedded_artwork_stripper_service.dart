// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:injectable/injectable.dart';

/// Service previously responsible for stripping embedded artwork from audio files.
///
/// NOTE: Stripping embedded artwork mutates binary audio files on disk, which can corrupt
/// ID3 frame headers, FLAC seektables, or container metadata, causing playback offset issues
/// or stream decoding errors. Embedded artwork stripping is disabled to preserve binary file integrity.
@LazySingleton()
class EmbeddedArtworkStripperService {
  /// No-op to preserve binary audio file integrity.
  Future<int> stripEmbeddedArtworks() async {
    return 0;
  }
}
