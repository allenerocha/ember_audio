// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/services/musicbrainz_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MusicBrainzService MBID Resolution Tests', () {
    late AppDatabase db;
    late MusicBrainzService service;
    final getIt = GetIt.instance;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      if (getIt.isRegistered<AppDatabase>()) {
        getIt.unregister<AppDatabase>();
      }
      getIt.registerSingleton<AppDatabase>(db);

      service = MusicBrainzService();
    });

    tearDown(() async {
      if (getIt.isRegistered<AppDatabase>()) {
        getIt.unregister<AppDatabase>();
      }
      await db.close();
    });

    test('parseMbid correctly parses raw UUID and MusicBrainz URLs', () {
      const validUuid = '863a3d53-a75e-4566-8809-5d25435f7f24';
      expect(service.parseMbid(validUuid), equals(validUuid));
      expect(
        service.parseMbid('https://musicbrainz.org/release/$validUuid'),
        equals(validUuid),
      );
      expect(service.parseMbid('   $validUuid   '), equals(validUuid));
      expect(service.parseMbid('not-a-valid-mbid'), isNull);
      expect(service.parseMbid(''), isNull);
    });

    test('resolveTrackMbid checks explicit MBID first', () async {
      const mbid = 'c0282b81-a96c-4860-91a0-9e85e2db8e05';
      final resolved = await service.resolveTrackMbid(
        explicitMbid: mbid,
        trackTitle: 'Some Track',
      );
      expect(resolved, equals(mbid));
    });

    test(
      'resolveTrackMbid resolves from tracks table music_brainz_id',
      () async {
        const trackId = 'track-1';
        const mbid = 'b0b65261-26ec-4c6d-a128-48b4d896ec96';

        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: trackId,
                path: '/music/$trackId.flac',
                title: 'Midnight City',
                displayArtist: const drift.Value('M83'),
                durationMs: const drift.Value(240000),
                format: 'flac',
                source: TrackSource.local,
                createdAtMs: 0,
                musicBrainzId: const drift.Value(mbid),
              ),
            );

        final resolved = await service.resolveTrackMbid(trackId: trackId);
        expect(resolved, equals(mbid));
      },
    );

    test(
      'resolveTrackMbid resolves from track_tags table when column is empty',
      () async {
        const trackId = 'track-2';
        const tagMbid = 'd530aa92-498c-4a37-b4d4-28b971e40544';

        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: trackId,
                path: '/music/$trackId.flac',
                title: 'Reunion',
                displayArtist: const drift.Value('M83'),
                durationMs: const drift.Value(230000),
                format: 'flac',
                source: TrackSource.local,
                createdAtMs: 0,
              ),
            );

        await db
            .into(db.trackTags)
            .insert(
              TrackTagsCompanion.insert(
                trackId: trackId,
                tagTypeId: 'MUSICBRAINZ_TRACKID',
                value: tagMbid,
              ),
            );

        final resolved = await service.resolveTrackMbid(trackId: trackId);
        expect(resolved, equals(tagMbid));
      },
    );

    test(
      'resolveTrackMbid falls back to null when no MBID tags exist',
      () async {
        const trackId = 'track-3';

        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: trackId,
                path: '/music/$trackId.flac',
                title: 'Intro',
                displayArtist: const drift.Value('M83'),
                durationMs: const drift.Value(300000),
                format: 'flac',
                source: TrackSource.local,
                createdAtMs: 0,
              ),
            );

        final resolved = await service.resolveTrackMbid(
          trackId: trackId,
          trackTitle: 'Intro',
        );
        expect(resolved, isNull);
      },
    );

    test(
      'resolveAlbumMbid resolves from albums table and track_tags',
      () async {
        const albumId = 'album-1';
        const albumMbid = 'f5e6a3c9-9eb1-469a-9e1e-f3b14732152a';

        await db
            .into(db.albums)
            .insert(
              AlbumsCompanion.insert(
                id: albumId,
                title: 'Hurry Up, We\'re Dreaming',
                musicBrainzId: const drift.Value(albumMbid),
              ),
            );

        final resolved = await service.resolveAlbumMbid(albumId: albumId);
        expect(resolved, equals(albumMbid));
      },
    );

    test('resolveAlbumMbid resolves from track_tags table for album', () async {
      const albumId = 'album-2';
      const trackId = 'track-4';
      const releaseMbid = '32b6ad2f-5374-4b53-912b-2f3b90df7228';

      await db
          .into(db.albums)
          .insert(AlbumsCompanion.insert(id: albumId, title: 'Discovery'));

      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: trackId,
              path: '/music/$trackId.mp3',
              title: 'One More Time',
              displayArtist: const drift.Value('Daft Punk'),
              durationMs: const drift.Value(320000),
              format: 'mp3',
              source: TrackSource.local,
              createdAtMs: 0,
              albumId: const drift.Value(albumId),
            ),
          );

      await db
          .into(db.trackTags)
          .insert(
            TrackTagsCompanion.insert(
              trackId: trackId,
              tagTypeId: 'MUSICBRAINZ_ALBUMID',
              value: releaseMbid,
            ),
          );

      final resolved = await service.resolveAlbumMbid(albumId: albumId);
      expect(resolved, equals(releaseMbid));
    });

    test(
      'resolveArtistMbid resolves from artists table and track_tags',
      () async {
        const artistId = 'artist-1';
        const artistMbid = '67210ec6-a9cf-42c2-92ca-4a8fb2130221';

        await db
            .into(db.artists)
            .insert(
              ArtistsCompanion.insert(
                id: artistId,
                name: 'M83',
                musicBrainzId: const drift.Value(artistMbid),
              ),
            );

        final resolved = await service.resolveArtistMbid(artistId: artistId);
        expect(resolved, equals(artistMbid));
      },
    );

    test('resolveArtistMbid resolves by artist name from track_tags', () async {
      const artistId = 'artist-2';
      const trackId = 'track-5';
      const artistMbid = 'a74b1b7f-71a5-4011-9441-d0b5e4122711';

      await db
          .into(db.artists)
          .insert(ArtistsCompanion.insert(id: artistId, name: 'Radiohead'));

      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: trackId,
              path: '/music/$trackId.flac',
              title: 'Karma Police',
              displayArtist: const drift.Value('Radiohead'),
              durationMs: const drift.Value(260000),
              format: 'flac',
              source: TrackSource.local,
              createdAtMs: 0,
              artistId: const drift.Value(artistId),
            ),
          );

      await db
          .into(db.trackTags)
          .insert(
            TrackTagsCompanion.insert(
              trackId: trackId,
              tagTypeId: 'MUSICBRAINZ_ARTISTID',
              value: artistMbid,
            ),
          );

      final resolved = await service.resolveArtistMbid(artistName: 'Radiohead');
      expect(resolved, equals(artistMbid));
    });
  });
}
