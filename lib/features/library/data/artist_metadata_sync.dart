// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/services/musicbrainz_service.dart';

/// Utility service for fetching artist metadata exclusively via authorized MusicBrainz lookups.
class ArtistMetadataSync {
  /// Links an artist to a MusicBrainz URL or MBID, or queries MusicBrainz by name.
  static Future<String?> linkArtist(String artist, String url) async {
    return getIt<MusicBrainzService>().syncArtistMetadata(
      artist,
      urlOrMbid: url,
    );
  }

  /// Refreshes artist metadata via MusicBrainz.
  static Future<String?> refreshArtist(
    String artist, {
    String? artistId,
  }) async {
    final db = getIt<AppDatabase>();
    final meta = await (db.select(
      db.artistMetadata,
    )..where((t) => t.artistName.equals(artist))).getSingleOrNull();

    return getIt<MusicBrainzService>().syncArtistMetadata(
      artist,
      urlOrMbid: meta?.linkUrl,
      artistId: artistId,
    );
  }
}
