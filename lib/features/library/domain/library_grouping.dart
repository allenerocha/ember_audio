// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/utils/locale_collator.dart';

/// Groups library [tracks] into Artists → Albums → Songs.
class LibraryGrouping {
  /// Creates grouping helpers.
  const LibraryGrouping();

  /// Sorted unique artist names (empty artist uses [unknownArtist]).
  List<String> artists(
    List<Track> tracks, {
    required String unknownArtist,
    LocaleCollator? collator,
    LibraryGroupingMode mode = LibraryGroupingMode.artist,
  }) {
    final compare = (collator ?? LocaleCollator.current()).compareMedia;
    final names =
        tracks
            .map(
              (track) => _label(
                mode == LibraryGroupingMode.albumArtist
                    ? track.effectiveAlbumArtist
                    : track.artist,
                unknownArtist,
              ),
            )
            .toSet()
            .toList()
          ..sort(compare);
    return names;
  }

  /// Tracks belonging to [artistLabel] as Album Artist or Track Artist.
  List<Track> tracksForArtist(
    List<Track> tracks,
    String artistLabel, {
    required String unknownArtist,
    LibraryGroupingMode mode = LibraryGroupingMode.artist,
  }) {
    return tracks
        .where(
          (track) =>
              _label(
                mode == LibraryGroupingMode.albumArtist
                    ? track.effectiveAlbumArtist
                    : track.artist,
                unknownArtist,
              ) ==
              artistLabel,
        )
        .toList();
  }

  /// Sorted album names for an artist.
  List<String> albumsForArtist(
    List<Track> tracks,
    String artistLabel, {
    required String unknownArtist,
    required String unknownAlbum,
    LocaleCollator? collator,
  }) {
    final compare = (collator ?? LocaleCollator.current()).compareMedia;
    final artistTracks = tracksForArtist(
      tracks,
      artistLabel,
      unknownArtist: unknownArtist,
    );
    final names =
        artistTracks
            .map((track) => _label(track.album, unknownAlbum))
            .toSet()
            .toList()
          ..sort(compare);
    return names;
  }

  /// Sorted unique album names across all tracks.
  List<String> albums(
    List<Track> tracks, {
    required String unknownAlbum,
    LocaleCollator? collator,
  }) {
    final compare = (collator ?? LocaleCollator.current()).compareMedia;
    final names =
        tracks
            .map((track) => _label(track.album, unknownAlbum))
            .toSet()
            .toList()
          ..sort(compare);
    return names;
  }

  /// Sorted album names where [artistLabel] appears as a guest or contributor, but is not the album artist.
  List<String> appearsOnAlbumsForArtist(
    List<Track> tracks,
    String artistLabel, {
    required String unknownArtist,
    required String unknownAlbum,
    LocaleCollator? collator,
  }) {
    final compare = (collator ?? LocaleCollator.current()).compareMedia;
    final appearsOnTracks = tracks.where((track) {
      final isTrackArtist = _label(track.artist, unknownArtist) == artistLabel;
      final isAlbumArtist =
          _label(track.effectiveAlbumArtist, unknownArtist) == artistLabel;
      return isTrackArtist && !isAlbumArtist;
    });
    final names =
        appearsOnTracks
            .map((track) => _label(track.album, unknownAlbum))
            .toSet()
            .toList()
          ..sort(compare);
    return names;
  }

  /// Tracks for [artistLabel] + [albumLabel], sorted by disc number then track number.
  List<Track> tracksForAlbum(
    List<Track> tracks, {
    required String artistLabel,
    required String albumLabel,
    required String unknownArtist,
    required String unknownAlbum,
    LocaleCollator? collator,
  }) {
    final compare = (collator ?? LocaleCollator.current()).compareMedia;
    final albumTracks =
        tracks.where((track) {
          final matchesAlbum = _label(track.album, unknownAlbum) == albumLabel;
          final matchesArtist =
              _label(track.effectiveAlbumArtist, unknownArtist) ==
                  artistLabel ||
              _label(track.artist, unknownArtist) == artistLabel;
          return matchesAlbum && matchesArtist;
        }).toList()..sort((a, b) {
          final aDisc = a.discNumber ?? 1;
          final bDisc = b.discNumber ?? 1;
          if (aDisc != bDisc) {
            return aDisc.compareTo(bDisc);
          }
          final aTrack = a.trackNumber ?? 999;
          final bTrack = b.trackNumber ?? 999;
          if (aTrack != bTrack) {
            return aTrack.compareTo(bTrack);
          }
          return compare(a.title, b.title);
        });
    return albumTracks;
  }

  /// Album count for an artist.
  int albumCount(
    List<Track> tracks,
    String artistLabel, {
    required String unknownArtist,
    required String unknownAlbum,
  }) {
    return albumsForArtist(
      tracks,
      artistLabel,
      unknownArtist: unknownArtist,
      unknownAlbum: unknownAlbum,
    ).length;
  }

  String _label(String value, String fallback) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? fallback : trimmed;
  }
}
