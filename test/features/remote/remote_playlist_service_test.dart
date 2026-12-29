// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/remote/data/services/plex_service.dart';
import 'package:ember_audio/features/remote/data/services/subsonic_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('SubsonicService Playlist parsing', () {
    final server = RemoteServer(
      id: 'sub_1',
      name: 'My Subsonic',
      host: 'http://subsonic.local',
      port: 4533,
      username: 'admin',
      remoteRoot: '/',
      createdAt: DateTime(2023, 1, 1),
      serverType: ServerType.subsonic,
    );

    test(
      'getPlaylists parses list of playlists from getPlaylists.view response',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.url.path, '/rest/getPlaylists.view');
          final responseBody = json.encode({
            'subsonic-response': {
              'status': 'ok',
              'version': '1.16.1',
              'playlists': {
                'playlist': [
                  {
                    'id': 'pl_101',
                    'name': 'Road Trip',
                    'comment': 'Awesome driving tracks',
                    'songCount': 25,
                    'duration': 5400,
                    'coverArt': 'pl-art-101',
                  },
                  {
                    'id': 'pl_102',
                    'name': 'Late Night Study',
                    'songCount': 10,
                    'duration': 1800,
                  },
                ],
              },
            },
          });
          return http.Response(responseBody, 200);
        });

        await http.runWithClient(() async {
          const service = SubsonicService();
          final playlists = await service.getPlaylists(server, 'password123');

          expect(playlists.length, 2);
          expect(playlists[0].id, 'pl_101');
          expect(playlists[0].name, 'Road Trip');
          expect(playlists[0].comment, 'Awesome driving tracks');
          expect(playlists[0].trackCount, 25);
          expect(playlists[0].durationSec, 5400);
          expect(playlists[0].coverArt, 'pl-art-101');

          expect(playlists[1].id, 'pl_102');
          expect(playlists[1].name, 'Late Night Study');
          expect(playlists[1].trackCount, 10);
        }, () => mockClient);
      },
    );

    test(
      'getPlaylistTracks parses entry items into RemotePlaylistTrack',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.url.path, '/rest/getPlaylist.view');
          expect(request.url.queryParameters['id'], 'pl_101');
          final responseBody = json.encode({
            'subsonic-response': {
              'status': 'ok',
              'version': '1.16.1',
              'playlist': {
                'id': 'pl_101',
                'name': 'Road Trip',
                'songCount': 2,
                'entry': [
                  {
                    'id': 'song_1',
                    'title': 'Highway Star',
                    'artist': 'Deep Purple',
                    'album': 'Machine Head',
                    'duration': 365,
                    'suffix': 'flac',
                    'path': 'Deep Purple/Machine Head/Highway Star.flac',
                    'size': 45000000,
                  },
                  {
                    'id': 'song_2',
                    'title': 'Born to Run',
                    'artist': 'Bruce Springsteen',
                    'album': 'Born to Run',
                    'duration': 270,
                    'suffix': 'mp3',
                    'path': 'Bruce Springsteen/Born to Run/Born to Run.mp3',
                    'size': 12000000,
                  },
                ],
              },
            },
          });
          return http.Response(responseBody, 200);
        });

        await http.runWithClient(() async {
          const service = SubsonicService();
          final tracks = await service.getPlaylistTracks(
            server,
            'password123',
            'pl_101',
          );

          expect(tracks.length, 2);
          expect(tracks[0].entry.path, 'id:song_1.flac');
          expect(tracks[0].title, 'Highway Star');
          expect(tracks[0].artist, 'Deep Purple');
          expect(tracks[0].durationMs, 365000);
          expect(tracks[0].metadata?['album'], 'Machine Head');

          expect(tracks[1].entry.path, 'id:song_2.mp3');
          expect(tracks[1].title, 'Born to Run');
          expect(tracks[1].artist, 'Bruce Springsteen');
          expect(tracks[1].durationMs, 270000);
        }, () => mockClient);
      },
    );
  });

  group('PlexService Playlist parsing', () {
    final server = RemoteServer(
      id: 'plex_1',
      name: 'My Plex',
      host: 'http://plex.local',
      port: 32400,
      username: 'user',
      remoteRoot: '/',
      createdAt: DateTime(2023, 1, 1),
      serverType: ServerType.plex,
    );

    test(
      'getPlaylists filters for audio playlists and parses metadata',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.url.path, '/playlists');
          final responseBody = json.encode({
            'MediaContainer': {
              'size': 2,
              'Metadata': [
                {
                  'ratingKey': '201',
                  'title': 'Acoustic Morning',
                  'summary': 'Chill acoustic songs',
                  'playlistType': 'audio',
                  'leafCount': 14,
                  'duration': 3120000,
                  'composite': '/playlists/201/composite',
                },
                {
                  'ratingKey': '202',
                  'title': 'Favorite Movies',
                  'playlistType': 'video',
                  'leafCount': 5,
                },
              ],
            },
          });
          return http.Response(responseBody, 200);
        });

        await http.runWithClient(() async {
          const service = PlexService();
          final playlists = await service.getPlaylists(server, 'token_xyz');

          expect(playlists.length, 1);
          expect(playlists[0].id, '201');
          expect(playlists[0].name, 'Acoustic Morning');
          expect(playlists[0].comment, 'Chill acoustic songs');
          expect(playlists[0].trackCount, 14);
          expect(playlists[0].durationSec, 3120);
          expect(playlists[0].coverArt, '/playlists/201/composite');
        }, () => mockClient);
      },
    );

    test(
      'getPlaylistTracks parses plex playlist items into RemotePlaylistTrack',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.url.path, '/playlists/201/items');
          final responseBody = json.encode({
            'MediaContainer': {
              'size': 1,
              'Metadata': [
                {
                  'ratingKey': '501',
                  'title': 'Dust in the Wind',
                  'originalTitle': 'Kansas',
                  'parentTitle': 'Point of Know Return',
                  'duration': 206000,
                  'Media': [
                    {
                      'container': 'flac',
                      'Part': [
                        {'file': '/music/Kansas/Dust.flac', 'size': 25000000},
                      ],
                    },
                  ],
                },
              ],
            },
          });
          return http.Response(responseBody, 200);
        });

        await http.runWithClient(() async {
          const service = PlexService();
          final tracks = await service.getPlaylistTracks(
            server,
            'token_xyz',
            '201',
          );

          expect(tracks.length, 1);
          expect(tracks[0].entry.path, 'item:501.flac');
          expect(tracks[0].title, 'Dust in the Wind');
          expect(tracks[0].artist, 'Kansas');
          expect(tracks[0].durationMs, 206000);
        }, () => mockClient);
      },
    );
  });
}
