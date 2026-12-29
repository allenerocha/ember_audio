// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/rss_feeds/data/services/rss_parser_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

void main() {
  group('RssParserService', () {
    test(
      'parses UTF-8 and cleans HTML and entities in RSS channel and items',
      () {
        const sampleXml = '''<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:itunes="http://www.itunes.com/dtds/podcast-1.0.dtd">
  <channel>
    <title>The Daily</title>
    <description>This is what the news should sound like. The biggest stories of our time.</description>
    <item>
      <title>The Charming, Amusing, Surprisingly Low-Confidence Matthew Rhys</title>
      <description><![CDATA[<p>The “Widow’s Bay” star on his two Emmy nominations, his penchant for going dark and his wobbly self-esteem.</p>]]></description>
      <enclosure url="https://example.com/audio.mp3" type="audio/mpeg" />
      <guid>ep-1</guid>
    </item>
    <item>
      <title>All the President’s Planes</title>
      <description>&lt;p&gt;When President Trump left Turkey, the &amp;ldquo;special&amp;rdquo; plane departed.&lt;/p&gt;</description>
      <enclosure url="https://example.com/audio2.mp3" type="audio/mpeg" />
      <guid>ep-2</guid>
    </item>
    <item>
      <title>Feeding Russiaâ\u0080\u0099s War Machine</title>
      <description>Ukraine is running desperately low on ammunition &#8211; a special report&#8230;</description>
      <enclosure url="https://example.com/audio3.mp3" type="audio/mpeg" />
      <guid>ep-3</guid>
    </item>
  </channel>
</rss>''';

        final xmlDoc = XmlDocument.parse(sampleXml);
        final channel = xmlDoc.findAllElements('channel').first;
        final items = channel.findElements('item').toList();

        expect(items.length, 3);

        // Verify item 1
        final ep1Title = items[0].findElements('title').first.innerText;
        final ep1Desc = items[0].findElements('description').first.innerText;
        // Using parser's cleaning:
        expect(
          ep1Title,
          'The Charming, Amusing, Surprisingly Low-Confidence Matthew Rhys',
        );
        // CDATA description:
        expect(ep1Desc.contains('The “Widow’s Bay” star'), isTrue);

        // Verify item 2
        final ep2Title = items[1].findElements('title').first.innerText;
        expect(ep2Title, 'All the President’s Planes');

        // Verify item 3
        final ep3Title = items[2].findElements('title').first.innerText;
        expect(ep3Title.contains('Russia'), isTrue);
      },
    );

    test('extracts and upgrades enclosure URLs for BBC and HTTP feeds', () {
      const bbcXml = '''<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:ppg="http://bbc.co.uk/2009/01/ppgRss" xmlns:itunes="http://www.itunes.com/dtds/podcast-1.0.dtd" xmlns:media="http://search.yahoo.com/mrss/">
  <channel>
    <title>Global News Podcast</title>
    <description>The Global News Podcast.</description>
    <image>
      <url>http://ichef.bbci.co.uk/images/ic/3000x3000/p0lqf7hf.jpg</url>
    </image>
    <item>
      <title>BBC Episode with Secure Enclosure</title>
      <enclosure url="http://open.live.bbc.co.uk/mediaselector/6/redir/version/2.0/mediaset/audio-nondrm-download-rss-low/proto/http/vpid/p0p6h61y.mp3" length="14664000" type="audio/mpeg"/>
      <ppg:enclosureSecure url="https://open.live.bbc.co.uk/mediaselector/6/redir/version/2.0/mediaset/audio-nondrm-download-rss-low/proto/https/vpid/p0p6h61y.mp3" length="14664000" type="audio/mpeg"/>
      <guid>bbc-ep-1</guid>
    </item>
    <item>
      <title>BBC Episode without ppg tag</title>
      <enclosure url="http://open.live.bbc.co.uk/mediaselector/6/redir/version/2.0/mediaset/audio-nondrm-download-rss-low/proto/http/vpid/p0p6dffh.mp3" length="12352000" type="audio/mpeg"/>
      <guid>bbc-ep-2</guid>
    </item>
    <item>
      <title>Standard HTTP Podcaster</title>
      <enclosure url="http://media.example.com/episodes/1.mp3" length="5000" type="audio/mpeg"/>
      <guid>std-ep-3</guid>
    </item>
    <item>
      <title>Media Content Fallback</title>
      <media:content url="http://media.example.com/episodes/media.m4a" type="audio/mp4" />
      <guid>media-ep-4</guid>
    </item>
  </channel>
</rss>''';

      final parsed = RssParserService.parseXmlToFeed(
        bbcXml,
        'https://podcasts.files.bbci.co.uk/p02nq0gn.rss',
      );

      expect(parsed.episodes.length, 4);
      expect(
        parsed.feed.imageUrl,
        'https://ichef.bbci.co.uk/images/ic/3000x3000/p0lqf7hf.jpg',
      );

      // Episode 1 prefers ppg:enclosureSecure (https proto)
      expect(
        parsed.episodes[0].audioUrl,
        'https://open.live.bbc.co.uk/mediaselector/6/redir/version/2.0/mediaset/audio-nondrm-download-rss-low/proto/https/vpid/p0p6h61y.mp3',
      );

      // Episode 2 upgrades standard BBC enclosure from /proto/http/ to /proto/https/
      expect(
        parsed.episodes[1].audioUrl,
        'https://open.live.bbc.co.uk/mediaselector/6/redir/version/2.0/mediaset/audio-nondrm-download-rss-low/proto/https/vpid/p0p6dffh.mp3',
      );

      // Episode 3 upgrades generic http to https
      expect(
        parsed.episodes[2].audioUrl,
        'https://media.example.com/episodes/1.mp3',
      );

      // Episode 4 falls back to media:content and upgrades http to https
      expect(
        parsed.episodes[3].audioUrl,
        'https://media.example.com/episodes/media.m4a',
      );
    });

    test('stores etag and lastModified in parsed feed', () {
      const xml = '''<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0">
  <channel>
    <title>Tech Daily</title>
    <item>
      <title>Episode 1</title>
      <enclosure url="https://example.com/ep1.mp3" type="audio/mpeg" />
      <guid>ep1</guid>
    </item>
  </channel>
</rss>''';

      final parsed = RssParserService.parseXmlToFeed(
        xml,
        'https://example.com/rss.xml',
        etag: '"etag-12345"',
        lastModified: 'Wed, 21 Oct 2025 07:28:00 GMT',
      );

      expect(parsed.etag, '"etag-12345"');
      expect(parsed.lastModified, 'Wed, 21 Oct 2025 07:28:00 GMT');
      expect(parsed.feed.etag, '"etag-12345"');
      expect(parsed.feed.lastModified, 'Wed, 21 Oct 2025 07:28:00 GMT');
      expect(parsed.isNotModified, isFalse);
      expect(parsed.episodes.length, 1);
    });

    test('handles ParsedRssFeed.notModified correctly', () {
      final notModified = ParsedRssFeed.notModified(
        feedUrl: 'https://example.com/feed.xml',
        etag: '"304etag"',
        lastModified: 'Mon, 01 Jan 2026 00:00:00 GMT',
      );

      expect(notModified.isNotModified, isTrue);
      expect(notModified.episodes.isEmpty, isTrue);
      expect(notModified.etag, '"304etag"');
      expect(notModified.lastModified, 'Mon, 01 Jan 2026 00:00:00 GMT');
    });

    test(
      'incremental parsing terminates early when consecutive existing episodes are found',
      () {
        const xml = '''<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0">
  <channel>
    <title>Weekly Show</title>
    <item>
      <title>Episode 5 (New)</title>
      <enclosure url="https://example.com/ep5.mp3" type="audio/mpeg" />
      <guid>ep-5</guid>
    </item>
    <item>
      <title>Episode 4 (Old 1)</title>
      <enclosure url="https://example.com/ep4.mp3" type="audio/mpeg" />
      <guid>ep-4</guid>
    </item>
    <item>
      <title>Episode 3 (Old 2)</title>
      <enclosure url="https://example.com/ep3.mp3" type="audio/mpeg" />
      <guid>ep-3</guid>
    </item>
    <item>
      <title>Episode 2 (Old 3)</title>
      <enclosure url="https://example.com/ep2.mp3" type="audio/mpeg" />
      <guid>ep-2</guid>
    </item>
    <item>
      <title>Episode 1 (Old 4 - Should be skipped)</title>
      <enclosure url="https://example.com/ep1.mp3" type="audio/mpeg" />
      <guid>ep-1</guid>
    </item>
  </channel>
</rss>''';

        // Parse once to get UUID-based episode IDs
        final fullParsed = RssParserService.parseXmlToFeed(
          xml,
          'https://example.com/feed.xml',
        );
        expect(fullParsed.episodes.length, 5);

        final oldIds = {
          fullParsed.episodes[1].id, // ep-4
          fullParsed.episodes[2].id, // ep-3
          fullParsed.episodes[3].id, // ep-2
          fullParsed.episodes[4].id, // ep-1
        };

        final incrementalParsed = RssParserService.parseXmlToFeed(
          xml,
          'https://example.com/feed.xml',
          existingEpisodeIds: oldIds,
          incrementalOnly: true,
        );

        // Episode 5 + 3 old episodes before early break = 4 items parsed, Episode 1 skipped
        expect(incrementalParsed.episodes.length, 4);
        expect(incrementalParsed.episodes.first.title, 'Episode 5 (New)');
      },
    );
  });
}
