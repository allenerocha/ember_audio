// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'dart:io';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/remote/data/services/subsonic_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SubsonicService.parseSongMetadata', () {
    const service = SubsonicService();

    test(
      'prioritizes displayAlbumArtist and albumArtists for compilation/guest album',
      () {
        final songJson = <String, dynamic>{
          'id': 'xI6cWeA4eZ3MJ1Q5POTWuh',
          'parent': '7kkgI5BoIhCW7Ez5Ty1uQh',
          'isDir': false,
          'title': 'Halcyon',
          'album': 'Monstercat 013 – Awakening',
          'artist': 'Au5 & Fractal',
          'track': 1,
          'year': 2013,
          'genre': 'Drumstep',
          'coverArt': 'mf-xI6cWeA4eZ3MJ1Q5POTWuh_6a81eae7',
          'size': 48726432,
          'contentType': 'audio/flac',
          'suffix': 'flac',
          'duration': 370,
          'bitRate': 1004,
          'discNumber': 1,
          'albumId': '7kkgI5BoIhCW7Ez5Ty1uQh',
          'artistId': '1veqmoZMmpqhtnXfvgO3mr',
          'artists': [
            {'id': '1veqmoZMmpqhtnXfvgO3mr', 'name': 'Au5 & Fractal'},
          ],
          'displayArtist': 'Au5 & Fractal',
          'albumArtists': [
            {'id': '0FsQkmMIifZQN2YOfsKXZO', 'name': 'Monstercat'},
          ],
          'displayAlbumArtist': 'Monstercat',
        };

        final parsed = service.parseSongMetadata(songJson);

        expect(parsed['title'], 'Halcyon');
        expect(parsed['artist'], 'Monstercat');
        expect(parsed['trackArtist'], 'Au5 & Fractal');
        expect(parsed['albumArtist'], 'Monstercat');
        expect(parsed['artistId'], '0FsQkmMIifZQN2YOfsKXZO');
        expect(parsed['album'], 'Monstercat 013 – Awakening');
        expect(parsed['albumId'], '7kkgI5BoIhCW7Ez5Ty1uQh');
        expect(parsed['rawTags']['ALBUMARTIST'], 'Monstercat');
        expect(parsed['rawTags']['ARTIST'], 'Au5 & Fractal');
      },
    );

    test('falls back to track artist when album artist is absent', () {
      final songJson = <String, dynamic>{
        'id': 'abc123',
        'title': 'Single Track',
        'album': 'Single Album',
        'artist': 'Solo Artist',
        'artistId': 'artist-1',
        'duration': 200,
      };

      final parsed = service.parseSongMetadata(songJson);

      expect(parsed['title'], 'Single Track');
      expect(parsed['artist'], 'Solo Artist');
      expect(parsed['trackArtist'], 'Solo Artist');
      expect(parsed['artistId'], 'artist-1');
      expect(parsed['rawTags']['ARTIST'], 'Solo Artist');
      expect(parsed['rawTags']['ALBUMARTIST'], isNull);
      expect(parsed['isExplicit'], false);
    });

    test('extracts isExplicit from ITUNESADVISORY tag in tags map', () {
      final songJson = <String, dynamic>{
        'id': 'hurr123',
        'title': 'Hurricane',
        'album': 'Masterpieces CD2',
        'artist': 'Bob Dylan',
        'duration': 513,
        'tags': {
          'ITUNESADVISORY': ['1'],
        },
      };

      final parsed = service.parseSongMetadata(songJson);

      expect(parsed['title'], 'Hurricane');
      expect(parsed['isExplicit'], true);
      expect(parsed['rawTags']['ITUNESADVISORY'], '1');
    });

    test(
      'extracts isExplicit from song explicit boolean or integer property',
      () {
        final explicitSong = <String, dynamic>{
          'id': 'song1',
          'title': 'Explicit Track',
          'explicit': true,
        };
        expect(service.parseSongMetadata(explicitSong)['isExplicit'], true);

        final itunesAdvisorySong = <String, dynamic>{
          'id': 'song2',
          'title': 'Advisory Track',
          'itunesAdvisory': 1,
        };
        expect(
          service.parseSongMetadata(itunesAdvisorySong)['isExplicit'],
          true,
        );
      },
    );

    test('extracts OpenSubsonic replayGain map and derives LUFS tags', () {
      final songJson = <String, dynamic>{
        'id': 'BuXfQ8LpAr1Fj3mEzGz8Rr',
        'title': 'God Is Dead?',
        'album': '13',
        'artist': 'Black Sabbath',
        'replayGain': {
          'trackGain': 3.11,
          'albumGain': 2.81,
          'trackPeak': 0.316345,
          'albumPeak': 0.547913,
        },
      };

      final parsed = service.parseSongMetadata(songJson);
      final rawTags = parsed['rawTags'] as Map<String, String>;

      expect(rawTags['REPLAYGAIN_TRACK_GAIN'], '3.11 dB');
      expect(rawTags['REPLAYGAIN_ALBUM_GAIN'], '2.81 dB');
      expect(rawTags['REPLAYGAIN_TRACK_PEAK'], '0.316345');
      expect(rawTags['REPLAYGAIN_ALBUM_PEAK'], '0.547913');
      expect(rawTags['LUFS'], '-21.11 LUFS');
      expect(rawTags['TRACK_LOUDNESS'], '-21.11 LUFS');
      expect(rawTags['ALBUM_LOUDNESS'], '-20.81 LUFS');
    });

    test('extracts legacy Subsonic rgTrackGain and derives LUFS', () {
      final songJson = <String, dynamic>{
        'id': 'legacy1',
        'title': 'Legacy Track',
        'rgTrackGain': -6.50,
        'rgAlbumGain': -5.20,
      };

      final parsed = service.parseSongMetadata(songJson);
      final rawTags = parsed['rawTags'] as Map<String, String>;

      expect(rawTags['REPLAYGAIN_TRACK_GAIN'], '-6.50 dB');
      expect(rawTags['REPLAYGAIN_ALBUM_GAIN'], '-5.20 dB');
      expect(rawTags['LUFS'], '-11.50 LUFS');
      expect(rawTags['TRACK_LOUDNESS'], '-11.50 LUFS');
      expect(rawTags['ALBUM_LOUDNESS'], '-12.80 LUFS');
    });

    test(
      'extracts comprehensive audio tags from Navidrome/Subsonic metadata',
      () {
        final songJson = <String, dynamic>{
          'id': 'navi-full-1',
          'title': 'Starlight',
          'titleSort': 'Starlight (Sort)',
          'subtitle': 'Live at Wembley',
          'artist': 'Muse',
          'artistSort': 'Muse, The',
          'album': 'Black Holes and Revelations',
          'albumSort': 'Black Holes and Revelations, The',
          'albumArtist': 'Muse',
          'albumArtistSort': 'Muse, The',
          'track': 2,
          'discNumber': 1,
          'discSubtitle': 'CD 1',
          'year': 2006,
          'date': '2006-07-03',
          'originalYear': 2006,
          'originalDate': '2006-07-03',
          'genre': 'Alternative Rock',
          'comment': 'Official release',
          'description': 'Recorded in 2006',
          'bpm': 130,
          'initialKey': 'A Major',
          'mood': 'Uplifting',
          'contentGroup': 'Rock Hits',
          'catalogNum': 'HEL3001',
          'recordLabel': 'Helium 3',
          'publisher': 'Warner Bros.',
          'barcode': '0825646350927',
          'isrc': 'GBAHT0600123',
          'asin': 'B000G03STC',
          'copyright': '2006 Helium 3',
          'media': 'CD',
          'language': 'eng',
          'composers': [
            {'name': 'Matthew Bellamy'},
          ],
          'conductors': ['Sir George Martin'],
          'lyricists': ['Matthew Bellamy'],
          'arrangers': ['Rich Costey'],
          'performers': ['Dominic Howard'],
          'mbzRecordingId': 'rec-123',
          'mbzAlbumId': 'alb-456',
          'mbzArtistId': 'art-789',
          'mbzAlbumArtistId': 'alb-art-101',
          'mbzReleaseGroupId': 'rel-grp-202',
          'mbzTrackId': 'trk-303',
          'mbzDiscId': 'disc-404',
          'mbzWorkId': 'work-505',
          'compilation': false,
          'explicit': false,
          'duration': 240,
          'CUSTOM_TAG': 'MyCustomValue',
        };

        final parsed = service.parseSongMetadata(songJson);
        final rawTags = parsed['rawTags'] as Map<String, String>;

        expect(rawTags['TITLE'], 'Starlight');
        expect(rawTags['TITLESORT'], 'Starlight (Sort)');
        expect(rawTags['SUBTITLE'], 'Live at Wembley');
        expect(rawTags['ARTIST'], 'Muse');
        expect(rawTags['ARTISTSORT'], 'Muse, The');
        expect(rawTags['ALBUM'], 'Black Holes and Revelations');
        expect(rawTags['ALBUMSORT'], 'Black Holes and Revelations, The');
        expect(rawTags['ALBUMARTIST'], 'Muse');
        expect(rawTags['ALBUMARTISTSORT'], 'Muse, The');
        expect(rawTags['TRACK'], '2');
        expect(rawTags['DISCNUMBER'], '1');
        expect(rawTags['DISCSUBTITLE'], 'CD 1');
        expect(rawTags['YEAR'], '2006');
        expect(rawTags['DATE'], '2006-07-03');
        expect(rawTags['ORIGINALYEAR'], '2006');
        expect(rawTags['ORIGINALDATE'], '2006-07-03');
        expect(rawTags['GENRE'], 'Alternative Rock');
        expect(rawTags['COMMENT'], 'Official release');
        expect(rawTags['DESCRIPTION'], 'Recorded in 2006');
        expect(rawTags['BPM'], '130');
        expect(rawTags['INITIALKEY'], 'A Major');
        expect(rawTags['MOOD'], 'Uplifting');
        expect(rawTags['CONTENTGROUP'], 'Rock Hits');
        expect(rawTags['CATALOGNUMBER'], 'HEL3001');
        expect(rawTags['LABEL'], 'Helium 3');
        expect(rawTags['PUBLISHER'], 'Warner Bros.');
        expect(rawTags['BARCODE'], '0825646350927');
        expect(rawTags['ISRC'], 'GBAHT0600123');
        expect(rawTags['ASIN'], 'B000G03STC');
        expect(rawTags['COPYRIGHT'], '2006 Helium 3');
        expect(rawTags['MEDIA'], 'CD');
        expect(rawTags['LANGUAGE'], 'eng');
        expect(rawTags['COMPOSER'], 'Matthew Bellamy');
        expect(rawTags['CONDUCTOR'], 'Sir George Martin');
        expect(rawTags['LYRICIST'], 'Matthew Bellamy');
        expect(rawTags['ARRANGER'], 'Rich Costey');
        expect(rawTags['PERFORMER'], 'Dominic Howard');
        expect(rawTags['MUSICBRAINZ_TRACKID'], 'rec-123');
        expect(rawTags['MUSICBRAINZ_ALBUMID'], 'alb-456');
        expect(rawTags['MUSICBRAINZ_ARTISTID'], 'art-789');
        expect(rawTags['MUSICBRAINZ_ALBUMARTISTID'], 'alb-art-101');
        expect(rawTags['MUSICBRAINZ_RELEASEGROUPID'], 'rel-grp-202');
        expect(rawTags['MUSICBRAINZ_RELEASETRACKID'], 'trk-303');
        expect(rawTags['MUSICBRAINZ_DISCID'], 'disc-404');
        expect(rawTags['MUSICBRAINZ_WORKID'], 'work-505');
        expect(rawTags['LENGTH'], '240');
        expect(rawTags['CUSTOMTAG'], 'MyCustomValue');
      },
    );

    test('extracts OpenSubsonic releaseDate and originalReleaseDate maps', () {
      final songJson = <String, dynamic>{
        'id': 'navi-date-1',
        'title': 'Test Song',
        'releaseDate': {'year': 2021, 'month': 5, 'day': 12},
        'originalReleaseDate': {'year': 1999, 'month': 11, 'day': 3},
      };

      final parsed = service.parseSongMetadata(songJson);
      final rawTags = parsed['rawTags'] as Map<String, String>;

      expect(rawTags['YEAR'], '2021');
      expect(rawTags['DATE'], '2021-05-12');
      expect(rawTags['RELEASEDATE'], '2021-05-12');
      expect(rawTags['ORIGINALYEAR'], '1999');
      expect(rawTags['ORIGINALDATE'], '1999-11-03');
    });

    test('extracts custom tags from customTags list or map', () {
      final songJson = <String, dynamic>{
        'id': 'navi-custom-1',
        'title': 'Custom Tags Song',
        'customTags': [
          {'name': 'ENCODER', 'value': 'LAME 3.100'},
          {'name': 'SOURCE', 'value': 'Vinyl Rip'},
        ],
      };

      final parsed = service.parseSongMetadata(songJson);
      final rawTags = parsed['rawTags'] as Map<String, String>;

      expect(rawTags['ENCODER'], 'LAME 3.100');
      expect(rawTags['SOURCE'], 'Vinyl Rip');
    });

    test(
      'parseAlbumMetadata extracts id, musicBrainzId, and year (numeric or releaseDate map)',
      () {
        final numericAlbum = service.parseAlbumMetadata({
          'id': 'alb-jp',
          'name': 'METAL GALAXY',
          'year': 2019,
          'musicBrainzId': 'f61b3cc8-1fd2-4f2b-bc9e-96dd05aa07e7',
        });
        expect(numericAlbum, isNotNull);
        expect(numericAlbum!.id, 'alb-jp');
        expect(
          numericAlbum.musicBrainzId,
          'f61b3cc8-1fd2-4f2b-bc9e-96dd05aa07e7',
        );
        expect(numericAlbum.year, 2019);

        final dateMapAlbum = service.parseAlbumMetadata({
          'id': 'alb-intl',
          'name': 'METAL GALAXY',
          'releaseDate': {'year': 2019, 'month': 10, 'day': 11},
          'mbzReleaseId': '11111111-2222-3333-4444-555555555555',
        });
        expect(dateMapAlbum, isNotNull);
        expect(dateMapAlbum!.id, 'alb-intl');
        expect(
          dateMapAlbum.musicBrainzId,
          '11111111-2222-3333-4444-555555555555',
        );
        expect(dateMapAlbum.year, 2019);
      },
    );

    test(
      'parseSongMetadata enriches mbzAlbumId and fallback year from AlbumID3 metadata without overriding explicit song mbzAlbumId',
      () {
        final albumMeta = const SubsonicAlbumMetadata(
          id: 'alb-jp',
          musicBrainzId: 'f61b3cc8-1fd2-4f2b-bc9e-96dd05aa07e7',
          year: 2019,
        );

        final songWithoutMb = <String, dynamic>{
          'id': 's1',
          'title': 'DA DA DANCE',
          'album': 'METAL GALAXY',
          'albumId': 'alb-jp',
          'artist': 'BABYMETAL',
        };
        final enriched = service.parseSongMetadata(
          songWithoutMb,
          albumMetadata: albumMeta,
        );
        expect(enriched['mbzAlbumId'], 'f61b3cc8-1fd2-4f2b-bc9e-96dd05aa07e7');
        expect(enriched['year'], 2019);
        expect(
          (enriched['rawTags'] as Map<String, String>)['MUSICBRAINZ_ALBUMID'],
          'f61b3cc8-1fd2-4f2b-bc9e-96dd05aa07e7',
        );
        expect((enriched['rawTags'] as Map<String, String>)['YEAR'], '2019');

        final songWithExplicitMb = <String, dynamic>{
          'id': 's2',
          'title': 'DA DA DANCE',
          'album': 'METAL GALAXY',
          'albumId': 'alb-jp',
          'artist': 'BABYMETAL',
          'year': 2020,
          'mbzAlbumId': 'explicit-song-mbid',
        };
        final preserved = service.parseSongMetadata(
          songWithExplicitMb,
          albumMetadata: albumMeta,
        );
        expect(preserved['mbzAlbumId'], 'explicit-song-mbid');
        expect(preserved['year'], 2020);
      },
    );

    test(
      'getAllAlbumMetadata paginates getAlbumList2.view, guards repeated pages, and degrades gracefully',
      () async {
        final prevOverrides = HttpOverrides.current;
        HttpOverrides.global = null;
        addTearDown(() => HttpOverrides.global = prevOverrides);

        final mockServer = await HttpServer.bind(
          InternetAddress.loopbackIPv4,
          0,
        );
        addTearDown(() => mockServer.close(force: true));

        mockServer.listen((HttpRequest req) async {
          req.response.headers.contentType = ContentType.json;
          if (req.uri.path.endsWith('/rest/getAlbumList2.view')) {
            final offset =
                int.tryParse(req.uri.queryParameters['offset'] ?? '0') ?? 0;
            final albums = offset == 0
                ? [
                    {
                      'id': 'alb-1',
                      'name': 'METAL GALAXY',
                      'year': 2019,
                      'musicBrainzId': 'f61b3cc8-1fd2-4f2b-bc9e-96dd05aa07e7',
                    },
                  ]
                : offset == 1
                ? [
                    {
                      'id': 'alb-2',
                      'name': 'METAL GALAXY',
                      'year': 2019,
                      'musicBrainzId': 'aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee',
                    },
                  ]
                : <Map<String, dynamic>>[];
            req.response.write(
              json.encode({
                'subsonic-response': {
                  'status': 'ok',
                  'albumList2': {'album': albums},
                },
              }),
            );
          } else if (req.uri.path.endsWith('/rest/getSong.view')) {
            req.response.write(
              json.encode({
                'subsonic-response': {
                  'status': 'ok',
                  'song': {
                    'id': 'song-1',
                    'title': 'DA DA DANCE',
                    'album': 'METAL GALAXY',
                    'albumId': 'alb-1',
                    'artist': 'BABYMETAL',
                    'year': 2019,
                    'suffix': 'flac',
                  },
                },
              }),
            );
          } else if (req.uri.path.endsWith('/rest/getAlbum.view')) {
            req.response.write(
              json.encode({
                'subsonic-response': {
                  'status': 'ok',
                  'album': {
                    'id': 'alb-1',
                    'name': 'METAL GALAXY',
                    'year': 2019,
                    'musicBrainzId': 'f61b3cc8-1fd2-4f2b-bc9e-96dd05aa07e7',
                  },
                },
              }),
            );
          } else {
            req.response.statusCode = 404;
          }
          await req.response.close();
        });

        final server = RemoteServer(
          id: 'srv_sub',
          name: 'Navidrome',
          serverType: ServerType.subsonic,
          host: 'http://127.0.0.1',
          port: mockServer.port,
          username: 'admin',
          remoteRoot: '/',
          createdAt: DateTime.now().toUtc(),
        );

        final allAlbums = await service.getAllAlbumMetadata(server, 'pass');
        expect(allAlbums.length, 2);
        expect(
          allAlbums['alb-1']?.musicBrainzId,
          'f61b3cc8-1fd2-4f2b-bc9e-96dd05aa07e7',
        );
        expect(
          allAlbums['alb-2']?.musicBrainzId,
          'aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee',
        );

        // Single-song fetch enriches mbzAlbumId via getAlbum.view.
        final songMeta = await service.getSongMetadata(
          server,
          'pass',
          'song-1',
        );
        expect(songMeta, isNotNull);
        expect(songMeta!['mbzAlbumId'], 'f61b3cc8-1fd2-4f2b-bc9e-96dd05aa07e7');
        expect(
          (songMeta['rawTags'] as Map<String, String>)['MUSICBRAINZ_ALBUMID'],
          'f61b3cc8-1fd2-4f2b-bc9e-96dd05aa07e7',
        );
      },
    );
  });
}
