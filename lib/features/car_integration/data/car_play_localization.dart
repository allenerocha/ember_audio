// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:ember_audio/l10n/app_localizations_en.dart';

/// Resolves localized strings for Apple CarPlay dynamically from Flutter's
/// generated [AppLocalizations], eliminating hardcoded translation maps.
class CarPlayLocalization {
  CarPlayLocalization._();

  /// Resolves the localized string dictionary for the given [localeOverride].
  ///
  /// If [localeOverride] is null or empty, it falls back to the device's
  /// platform locale via [ui.PlatformDispatcher.instance.locale].
  /// If the resolved locale is unsupported, it falls back to English ([AppLocalizationsEn]).
  static Map<String, String> resolve(String? localeOverride) {
    final locale = _parseLocale(localeOverride);
    final l10n = _lookupLocalizations(locale);

    return {
      'library': l10n.navLibrary,
      'artists': l10n.artists,
      'albums': l10n.albums,
      'allTracks': l10n.tracks,
      'playlists': l10n.navPlaylists,
      'rssFeeds': l10n.tabRssFeeds,
      'queue': l10n.queue,
      'nowPlaying': l10n.nowPlaying,
      'upNext': l10n.playNext,
      'play': l10n.play,
      'shuffle': l10n.shuffle,
      'queueIsEmpty': l10n.queueIsEmpty,
      'noArtistsFound': l10n.noArtistsMatchFilter,
      'noAlbumsFound': l10n.noAlbumsMatchFilter,
      'noTracksFound': l10n.noTracksMatchFilter,
      'noPlaylistsFound': l10n.emptyPlaylist,
      'noEpisodesAvailable': l10n.noEpisodesInFeed,
      'goToAlbum': l10n.goToAlbum,
      'goToArtist': l10n.goToArtist,
      'unknownAlbum': l10n.unknownAlbum,
      'unknownArtist': l10n.unknownArtist,
      'cancel': l10n.cancel,

      'albumSingular': _cleanCountUnit(
        l10n.albumCount(1),
        1,
        fallback: 'album',
      ),
      'albumPlural': _cleanCountUnit(l10n.albumCount(2), 2, fallback: 'albums'),
      'trackSingular': _cleanCountUnit(
        l10n.tracksCount(1),
        1,
        fallback: 'track',
      ),
      'trackPlural': _cleanCountUnit(
        l10n.tracksCount(2),
        2,
        fallback: 'tracks',
      ),
      'episodeSingular': _cleanCountUnit(
        l10n.episodeCount(1),
        1,
        fallback: 'episode',
      ),
      'episodePlural': _cleanCountUnit(
        l10n.episodeCount(2),
        2,
        fallback: 'episodes',
      ),
      'episodeShort': l10n.episodes,
      'voiceCommand': l10n.search,
      'voiceSearch': l10n.search,
      'voiceListeningPrompt':
          'Listening... Say a track, album, artist, or playlist',
      'voiceListening': 'Listening...',
      'voiceProcessing': 'Searching...',
      'voicePlayingResult': l10n.play,
      'voiceNoMatches': l10n.noTracksMatchFilter,
    };
  }

  static Locale _parseLocale(String? localeOverride) {
    if (localeOverride != null && localeOverride.isNotEmpty) {
      final parts = localeOverride.split(RegExp(r'[_-]'));
      if (parts.length >= 2) {
        return Locale(parts[0], parts[1].toUpperCase());
      }
      return Locale(parts[0]);
    }
    try {
      return ui.PlatformDispatcher.instance.locale;
    } catch (_) {
      return const Locale('en');
    }
  }

  static AppLocalizations _lookupLocalizations(Locale locale) {
    try {
      return lookupAppLocalizations(locale);
    } catch (_) {
      try {
        return lookupAppLocalizations(Locale(locale.languageCode));
      } catch (_) {
        return AppLocalizationsEn();
      }
    }
  }

  static String _cleanCountUnit(
    String formattedCount,
    int count, {
    required String fallback,
  }) {
    final cleaned = formattedCount
        .replaceAll('$count', '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return cleaned.isNotEmpty ? cleaned : fallback;
  }
}
