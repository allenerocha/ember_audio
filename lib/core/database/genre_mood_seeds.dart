// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

/// Fixed mood identifiers used by on-device ML mood classification and mood playlists.
const List<String> kMoods = [
  'Aggressive',
  'Energetic',
  'Focus',
  'Joyful',
  'Melancholy',
  'Relaxing',
  'Romantic',
  'Sad',
];

/// Canonical musical genres used for tag suggestions and autocomplete.
const List<String> kCanonicalGenres = [
  'Acoustic',
  'Alternative',
  'Alternative Rock',
  'Ambient',
  'Blues',
  'Classical',
  'Country',
  'Dance',
  'Disco',
  'Downtempo',
  'Drum & Bass',
  'Dubstep',
  'Electronic',
  'Experimental',
  'Folk',
  'Funk',
  'Grunge',
  'Hard Rock',
  'Heavy Metal',
  'Hip Hop',
  'House',
  'Indie',
  'Indie Pop',
  'Indie Rock',
  'Instrumental',
  'Jazz',
  'Latin',
  'Lo-Fi',
  'Metal',
  'New Age',
  'Orchestral',
  'Pop',
  'Post-Rock',
  'Progressive Rock',
  'Psychedelic',
  'Punk',
  'R&B',
  'Reggae',
  'Rock',
  'Shoegaze',
  'Ska',
  'Soul',
  'Soundtrack',
  'Synthpop',
  'Techno',
  'Trance',
  'Trap',
  'Trip Hop',
  'World',
];

/// Deprecated: replaced by on-device ML audio analysis.
@Deprecated('Use on-device ML audio analysis instead of static seeds.')
const List<({String genreName, String mood, double weight})>
kGenreMoodWeightSeeds = [];
