// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_episode.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_feed.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import 'package:xml/xml.dart';

/// Parsed RSS feed payload containing feed entity, extracted episodes, and caching headers.
class ParsedRssFeed {
  /// Creates parsed feed container.
  const ParsedRssFeed({
    required this.feed,
    required this.episodes,
    this.etag,
    this.lastModified,
    this.isNotModified = false,
  });

  /// Factory for 304 Not Modified response.
  factory ParsedRssFeed.notModified({
    required String feedUrl,
    String? etag,
    String? lastModified,
  }) {
    final now = DateTime.now();
    return ParsedRssFeed(
      feed: RssFeed(
        id: '',
        title: '',
        url: feedUrl,
        createdAt: now,
        lastFetchedAt: now,
        etag: etag,
        lastModified: lastModified,
      ),
      episodes: const [],
      etag: etag,
      lastModified: lastModified,
      isNotModified: true,
    );
  }

  /// Channel feed metadata.
  final RssFeed feed;

  /// Episode list extracted from feed.
  final List<RssEpisode> episodes;

  /// HTTP ETag response header.
  final String? etag;

  /// HTTP Last-Modified response header.
  final String? lastModified;

  /// Whether the remote server returned HTTP 304 (Not Modified).
  final bool isNotModified;
}

/// Service for fetching and parsing RSS podcast XML feeds.
@lazySingleton
class RssParserService {
  /// Creates the RSS parser service.
  const RssParserService();

  static const _uuid = Uuid();

  /// Fetches and parses an RSS feed from [feedUrl] with optional HTTP caching and incremental parsing.
  Future<ParsedRssFeed> fetchAndParseFeed(
    String feedUrl, {
    String? etag,
    String? lastModified,
    Set<String>? existingEpisodeIds,
    bool incrementalOnly = false,
  }) async {
    final uri = Uri.parse(feedUrl.trim());
    final headers = <String, String>{
      'User-Agent': 'EmberAudio/0.2.0 (Podcast Player)',
      'Accept': 'application/rss+xml, application/xml, text/xml, */*',
      'Accept-Encoding': 'gzip, deflate',
    };
    if (etag != null && etag.trim().isNotEmpty) {
      headers['If-None-Match'] = etag.trim();
    }
    if (lastModified != null && lastModified.trim().isNotEmpty) {
      headers['If-Modified-Since'] = lastModified.trim();
    }

    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 25));

    if (response.statusCode == 304) {
      return ParsedRssFeed.notModified(
        feedUrl: feedUrl,
        etag: etag,
        lastModified: lastModified,
      );
    }

    if (response.statusCode != 200) {
      throw Exception('HTTP error ${response.statusCode} fetching RSS feed');
    }

    final responseEtag = response.headers['etag'];
    final responseLastModified = response.headers['last-modified'];
    final xmlString = _decodeResponseBody(response);

    return Isolate.run(
      () => parseXmlToFeed(
        xmlString,
        feedUrl,
        etag: responseEtag ?? etag,
        lastModified: responseLastModified ?? lastModified,
        existingEpisodeIds: existingEpisodeIds,
        incrementalOnly: incrementalOnly,
      ),
    );
  }

  /// Parses an RSS XML string into a [ParsedRssFeed] with memory-efficient item parsing and optional early stopping.
  static ParsedRssFeed parseXmlToFeed(
    String xmlString,
    String feedUrl, {
    String? etag,
    String? lastModified,
    Set<String>? existingEpisodeIds,
    bool incrementalOnly = false,
  }) {
    final feedId = _uuid.v4();
    final now = DateTime.now();

    final (
      title,
      description,
      link,
      author,
      imageUrl,
      episodeList,
    ) = _parseChannelAndEpisodes(
      xmlString: xmlString,
      feedId: feedId,
      existingEpisodeIds: existingEpisodeIds,
      incrementalOnly: incrementalOnly,
      now: now,
    );

    final feed = RssFeed(
      id: feedId,
      title: title,
      url: feedUrl.trim(),
      description: description,
      imageUrl: imageUrl,
      author: author,
      link: link,
      lastFetchedAt: now,
      createdAt: now,
      episodes: episodeList,
      etag: etag,
      lastModified: lastModified,
    );

    return ParsedRssFeed(
      feed: feed,
      episodes: episodeList,
      etag: etag,
      lastModified: lastModified,
    );
  }

  static (
    String title,
    String description,
    String? link,
    String? author,
    String? imageUrl,
    List<RssEpisode> episodes,
  )
  _parseChannelAndEpisodes({
    required String xmlString,
    required String feedId,
    required Set<String>? existingEpisodeIds,
    required bool incrementalOnly,
    required DateTime now,
  }) {
    final firstItemIndex = xmlString.indexOf(
      RegExp(r'<item[\s>]', caseSensitive: false),
    );

    String title = 'Untitled Podcast';
    String description = '';
    String? link;
    String? author;
    String? imageUrl;

    if (firstItemIndex != -1) {
      final channelHead = xmlString.substring(0, firstItemIndex);
      final closing = channelHead.contains('<channel')
          ? '</channel></rss>'
          : '</rss>';
      try {
        final headDoc = XmlDocument.parse('$channelHead$closing');
        final channel = headDoc.findAllElements('channel').firstOrNull;
        if (channel != null) {
          title = _getTextContent(channel, 'title') ?? 'Untitled Podcast';
          description = _getTextContent(channel, 'description') ?? '';
          link = _getTextContent(channel, 'link');
          author =
              _getTextContent(channel, 'itunes:author') ??
              _getTextContent(channel, 'managingEditor') ??
              _getTextContent(channel, 'dc:creator');

          imageUrl = channel
              .findElements('itunes:image')
              .firstOrNull
              ?.getAttribute('href');
          if (imageUrl == null || imageUrl.isEmpty) {
            final imageElement = channel.findElements('image').firstOrNull;
            if (imageElement != null) {
              imageUrl = _getTextContent(imageElement, 'url');
            }
          }
          if (imageUrl != null && imageUrl.isNotEmpty) {
            imageUrl = _upgradeToHttps(imageUrl.trim());
          }
        }
      } catch (_) {
        // Handled in full document fallback if needed
      }
    }

    final episodeList = <RssEpisode>[];
    final itemPattern = RegExp(
      r'<item[\s>].*?<\/item>',
      caseSensitive: false,
      dotAll: true,
    );
    final matches = itemPattern.allMatches(xmlString);

    if (matches.isEmpty && firstItemIndex == -1) {
      final xmlDoc = XmlDocument.parse(xmlString);
      final channel = xmlDoc.findAllElements('channel').firstOrNull;
      if (channel == null) {
        throw Exception('Invalid RSS feed format: <channel> element missing');
      }

      title = _getTextContent(channel, 'title') ?? 'Untitled Podcast';
      description = _getTextContent(channel, 'description') ?? '';
      link = _getTextContent(channel, 'link');
      author =
          _getTextContent(channel, 'itunes:author') ??
          _getTextContent(channel, 'managingEditor') ??
          _getTextContent(channel, 'dc:creator');

      imageUrl = channel
          .findElements('itunes:image')
          .firstOrNull
          ?.getAttribute('href');
      if (imageUrl == null || imageUrl.isEmpty) {
        final imageElement = channel.findElements('image').firstOrNull;
        if (imageElement != null) {
          imageUrl = _getTextContent(imageElement, 'url');
        }
      }
      if (imageUrl != null && imageUrl.isNotEmpty) {
        imageUrl = _upgradeToHttps(imageUrl.trim());
      }

      for (final item in channel.findElements('item')) {
        final episode = _parseItemElement(item, feedId, imageUrl, now);
        if (episode != null) {
          episodeList.add(episode);
        }
      }
    } else {
      var consecutiveExisting = 0;
      for (final match in matches) {
        final itemXml = match.group(0)!;
        try {
          final itemDoc = XmlDocument.parse(itemXml);
          final item = itemDoc.rootElement;
          final episode = _parseItemElement(item, feedId, imageUrl, now);
          if (episode != null) {
            episodeList.add(episode);
            if (existingEpisodeIds != null &&
                existingEpisodeIds.contains(episode.id)) {
              consecutiveExisting++;
              if (incrementalOnly && consecutiveExisting >= 3) {
                break;
              }
            } else {
              consecutiveExisting = 0;
            }
          }
        } catch (_) {
          continue;
        }
      }
    }

    return (title, description, link, author, imageUrl, episodeList);
  }

  static RssEpisode? _parseItemElement(
    XmlElement item,
    String feedId,
    String? channelImageUrl,
    DateTime now,
  ) {
    final audioUrl = _getEnclosureAudioUrl(item);
    if (audioUrl == null || audioUrl.isEmpty) {
      return null;
    }

    final epTitle = _getTextContent(item, 'title') ?? 'Untitled Episode';
    final epDesc =
        _getTextContent(item, 'description') ??
        _getTextContent(item, 'content:encoded') ??
        _getTextContent(item, 'itunes:summary');

    var epImageUrl = item
        .findElements('itunes:image')
        .firstOrNull
        ?.getAttribute('href');
    if (epImageUrl != null && epImageUrl.isNotEmpty) {
      epImageUrl = _upgradeToHttps(epImageUrl.trim());
    }

    final pubDateStr = _getTextContent(item, 'pubDate');
    final pubDate = _parseRssDate(pubDateStr);

    final durationStr = _getTextContent(item, 'itunes:duration');
    final durationMs = _parseDurationMs(durationStr);

    final explicitStr = _getTextContent(item, 'itunes:explicit')?.toLowerCase();
    final isExplicit =
        explicitStr == 'yes' ||
        explicitStr == 'true' ||
        explicitStr == 'explicit';

    final guid =
        _getTextContent(item, 'guid') ??
        '${audioUrl}_${pubDate?.millisecondsSinceEpoch ?? 0}';

    final epId = _uuid.v5(Namespace.url.value, guid);

    return RssEpisode(
      id: epId,
      feedId: feedId,
      title: epTitle,
      description: epDesc,
      audioUrl: audioUrl,
      pubDate: pubDate,
      durationMs: durationMs,
      imageUrl: (epImageUrl != null && epImageUrl.isNotEmpty)
          ? epImageUrl
          : channelImageUrl,
      isListened: false,
      playPositionMs: 0,
      isExplicit: isExplicit,
      createdAt: now,
    );
  }

  static String? _getTextContent(XmlElement parent, String tagName) {
    final raw = parent.findElements(tagName).firstOrNull?.innerText;
    if (raw == null) return null;
    final cleaned = _cleanText(raw);
    return cleaned.isNotEmpty ? cleaned : null;
  }

  static String _decodeResponseBody(http.Response response) {
    try {
      return utf8.decode(response.bodyBytes);
    } catch (_) {
      try {
        return response.body;
      } catch (_) {
        return utf8.decode(response.bodyBytes, allowMalformed: true);
      }
    }
  }

  static String _cleanText(String input) {
    if (input.isEmpty) return input;

    // 1. Replace <br> and paragraph tags with spaces/newlines before stripping tags
    var text = input
        .replaceAll(RegExp(r'<\s*br\s*/?\s*>', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'<\s*/?\s*p\s*>', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'<[^>]*>'), ' ');

    // 2. Decode numeric entities (decimal: &#1234; and hex: &#x1A2B;)
    text = text.replaceAllMapped(RegExp(r'&#(\d+);'), (match) {
      final code = int.tryParse(match.group(1)!);
      if (code != null && code > 0 && code <= 0x10FFFF) {
        return String.fromCharCode(code);
      }
      return match.group(0)!;
    });

    text = text.replaceAllMapped(
      RegExp(r'&#x([0-9a-fA-F]+);', caseSensitive: false),
      (match) {
        final code = int.tryParse(match.group(1)!, radix: 16);
        if (code != null && code > 0 && code <= 0x10FFFF) {
          return String.fromCharCode(code);
        }
        return match.group(0)!;
      },
    );

    // 3. Decode named HTML/XML entities
    const namedEntities = <String, String>{
      '&quot;': '"',
      '&apos;': "'",
      '&amp;': '&',
      '&lt;': '<',
      '&gt;': '>',
      '&nbsp;': ' ',
      '&iexcl;': '¡',
      '&cent;': '¢',
      '&pound;': '£',
      '&copy;': '©',
      '&reg;': '®',
      '&deg;': '°',
      '&plusmn;': '±',
      '&micro;': 'µ',
      '&middot;': '·',
      '&iquest;': '¿',
      '&lsquo;': '‘',
      '&rsquo;': '’',
      '&sbquo;': '‚',
      '&ldquo;': '“',
      '&rdquo;': '”',
      '&bdquo;': '„',
      '&dagger;': '†',
      '&Dagger;': '‡',
      '&bull;': '•',
      '&hellip;': '…',
      '&prime;': '′',
      '&Prime;': '″',
      '&lsaquo;': '‹',
      '&rsaquo;': '›',
      '&oline;': '‾',
      '&euro;': '€',
      '&trade;': '™',
      '&ndash;': '–',
      '&mdash;': '—',
    };

    namedEntities.forEach((entity, replacement) {
      text = text.replaceAll(entity, replacement);
    });

    // 4. Fix common UTF-8 double-encoding / mojibake artifacts if present
    const mojibakeFixes = <String, String>{
      'â\u0080\u0099': '’',
      'â\u0080\u0098': '‘',
      'â\u0080\u009c': '“',
      'â\u0080\u009d': '”',
      'â\u0080\u0093': '–',
      'â\u0080\u0094': '—',
      'â\u0080\u00a6': '…',
      'â\u0080\u00a2': '•',
      'â€™': '’',
      'â€˜': '‘',
      'â€œ': '“',
      'â€\u009d': '”',
      'â€"': '–',
      'â€”': '—',
      'â€¦': '…',
      'â€¢': '•',
      'Ã©': 'é',
      'Ã¨': 'è',
      'Ãª': 'ê',
      'Ã ': 'à',
      'Ã¢': 'â',
      'Ã¯': 'ï',
      'Ã®': 'î',
      'Ã´': 'ô',
      'Ã¹': 'ù',
      'Ã»': 'û',
      'Ã§': 'ç',
    };

    mojibakeFixes.forEach((bad, good) {
      text = text.replaceAll(bad, good);
    });

    // 5. Collapse excessive whitespace and trim
    return text
        .replaceAll(RegExp(r'[ \t\f\v]+'), ' ')
        .replaceAll(RegExp(r'\r\n|\r|\n'), '\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  static String? _getEnclosureAudioUrl(XmlElement item) {
    // 1. Check for dedicated secure enclosure tags first (e.g. BBC's <ppg:enclosureSecure>)
    for (final secureEnclosure in item.findElements('ppg:enclosureSecure')) {
      final url = secureEnclosure.getAttribute('url');
      if (url != null && url.isNotEmpty) {
        return _upgradeToHttps(url.trim());
      }
    }

    // 2. Standard RSS <enclosure> tags
    for (final enclosure in item.findElements('enclosure')) {
      final url = enclosure.getAttribute('url');
      final type = enclosure.getAttribute('type') ?? '';
      if (url != null && url.isNotEmpty) {
        if (type.contains('audio') || _hasAudioExtension(url)) {
          return _upgradeToHttps(url.trim());
        }
      }
    }

    // 3. Fallback <media:content> tags
    for (final media in item.findElements('media:content')) {
      final url = media.getAttribute('url');
      final medium = media.getAttribute('medium') ?? '';
      final type = media.getAttribute('type') ?? '';
      if (url != null && url.isNotEmpty) {
        if (medium == 'audio' ||
            type.contains('audio') ||
            _hasAudioExtension(url)) {
          return _upgradeToHttps(url.trim());
        }
      }
    }

    return null;
  }

  /// Upgrades plain `http://` URLs to `https://` and normalizes known secure endpoints.
  ///
  /// iOS App Transport Security blocks insecure HTTP requests by default.
  /// Some feeds (e.g. BBC) serve `http://` enclosure URLs with `/proto/http/`
  /// that redirect through HTTP CDNs. Upgrading to HTTPS and correcting protocol
  /// routing segments ensures requests download over secure connections.
  static String _upgradeToHttps(String url) {
    var upgraded = url;
    if (upgraded.startsWith('http://')) {
      upgraded = 'https://${upgraded.substring(7)}';
    }
    if (upgraded.contains('open.live.bbc.co.uk') ||
        upgraded.contains('bbc.co.uk')) {
      upgraded = upgraded.replaceAll('/proto/http/', '/proto/https/');
    }
    return upgraded;
  }

  static bool _hasAudioExtension(String url) {
    final clean = url.toLowerCase().split('?').first;
    return clean.endsWith('.mp3') ||
        clean.endsWith('.m4a') ||
        clean.endsWith('.aac') ||
        clean.endsWith('.ogg') ||
        clean.endsWith('.wav') ||
        clean.endsWith('.flac');
  }

  static final _months = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  static DateTime? _parseRssDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final cleaned = raw.trim();

    // 1. Try ISO 8601
    try {
      return DateTime.parse(cleaned);
    } catch (_) {}

    // 2. Try HttpDate (RFC 1123 / 822 standard format)
    try {
      return HttpDate.parse(cleaned);
    } catch (_) {}

    // 3. Try manual RFC 822 / 2822 parsing (handles day-of-week comma, timezone offsets, etc.)
    try {
      var s = cleaned;
      final commaIndex = s.indexOf(',');
      if (commaIndex != -1) {
        s = s.substring(commaIndex + 1).trim();
      }

      final parts = s.split(RegExp(r'\s+'));
      if (parts.length >= 4) {
        final day = int.parse(parts[0]);
        final monthStr = parts[1].toLowerCase();
        final monthKey = monthStr.length >= 3
            ? monthStr.substring(0, 3)
            : monthStr;
        final month = _months[monthKey];
        final year = int.parse(parts[2]);
        final timeParts = parts[3].split(':');
        final hour = int.parse(timeParts[0]);
        final minute = int.parse(timeParts[1]);
        final second = timeParts.length > 2
            ? int.parse(timeParts[2].split('.').first)
            : 0;

        if (month != null) {
          int offsetMinutes = 0;
          if (parts.length >= 5) {
            final tz = parts[4].toUpperCase();
            if (tz.startsWith('+') || tz.startsWith('-')) {
              final sign = tz.startsWith('+') ? 1 : -1;
              final numStr = tz.substring(1);
              if (numStr.length == 4) {
                final tzH = int.parse(numStr.substring(0, 2));
                final tzM = int.parse(numStr.substring(2, 4));
                offsetMinutes = sign * (tzH * 60 + tzM);
              }
            } else if (tz == 'EST') {
              offsetMinutes = -5 * 60;
            } else if (tz == 'EDT') {
              offsetMinutes = -4 * 60;
            } else if (tz == 'CST') {
              offsetMinutes = -6 * 60;
            } else if (tz == 'CDT') {
              offsetMinutes = -5 * 60;
            } else if (tz == 'MST') {
              offsetMinutes = -7 * 60;
            } else if (tz == 'MDT') {
              offsetMinutes = -6 * 60;
            } else if (tz == 'PST') {
              offsetMinutes = -8 * 60;
            } else if (tz == 'PDT') {
              offsetMinutes = -7 * 60;
            }
          }

          final utcDt = DateTime.utc(year, month, day, hour, minute, second);
          return utcDt.subtract(Duration(minutes: offsetMinutes));
        }
      }
    } catch (_) {}

    return null;
  }

  static int _parseDurationMs(String? raw) {
    if (raw == null || raw.isEmpty) return 0;
    final parts = raw.trim().split(':');
    try {
      if (parts.length == 3) {
        final hours = int.parse(parts[0]);
        final minutes = int.parse(parts[1]);
        final seconds = int.parse(parts[2].split('.').first);
        return (hours * 3600 + minutes * 60 + seconds) * 1000;
      } else if (parts.length == 2) {
        final minutes = int.parse(parts[0]);
        final seconds = int.parse(parts[1].split('.').first);
        return (minutes * 60 + seconds) * 1000;
      } else if (parts.length == 1) {
        final seconds = int.parse(parts[0].split('.').first);
        return seconds * 1000;
      }
    } catch (_) {}
    return 0;
  }
}
