// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart' as domain;
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:ember_audio/features/library/data/media_duration_reader.dart';
import 'package:ember_audio/features/library/data/repositories/library_repository_impl.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/playlists/data/mood_playlist_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockArtworkThumbnailService extends Mock
    implements ArtworkThumbnailService {}

class MockTrackTagRepository extends Mock implements TrackTagRepository {}

class MockMoodPlaylistService extends Mock implements MoodPlaylistService {}

class MockMediaDurationReader extends Mock implements MediaDurationReader {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late LibraryRepositoryImpl repository;
  late Directory tempDir;
  late MockArtworkThumbnailService mockThumbnailService;
  late MockTrackTagRepository mockTrackTagRepository;
  late MockMoodPlaylistService mockMoodPlaylistService;

  String createDummyTrackFile(String name) {
    final file = File('${tempDir.path}/$name');
    file.writeAsStringSync('dummy audio content');
    return file.path;
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('navidrome_test_');

    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          if (methodCall.method == 'getApplicationDocumentsDirectory') {
            return tempDir.path;
          }
          return null;
        });

    db = AppDatabase(NativeDatabase.memory());
    mockThumbnailService = MockArtworkThumbnailService();
    mockTrackTagRepository = MockTrackTagRepository();
    mockMoodPlaylistService = MockMoodPlaylistService();

    when(
      () => mockThumbnailService.generateThumbnails(any()),
    ).thenAnswer((_) async => null);

    repository = LibraryRepositoryImpl(
      db,
      mockThumbnailService,
      mockTrackTagRepository,
      mockMoodPlaylistService,
    );

    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    getIt.registerSingleton<AppDatabase>(db);
  });

  tearDown(() async {
    await db.close();
    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('Navidrome Grouping & Appears On', () {
    test(
      'groups tracks into single album under Album Artist, and lists all artists in main artists catalog',
      () async {
        // Track 1: Daft Punk feat. Panda Bear - Doin' it Right (Disc 1)
        final t1 = domain.Track(
          id: 't1',
          path: createDummyTrackFile('t1.flac'),
          title: "Doin' It Right",
          artist: 'Daft Punk feat. Panda Bear',
          albumArtist: 'Daft Punk',
          album: 'Random Access Memories',
          discNumber: 1,
          trackNumber: 1,
          durationMs: 250000,
          format: 'flac',
          source: TrackSource.local,
          createdAt: DateTime.now(),
        );

        // Track 2: Daft Punk feat. Julian Casablancas - Instant Crush (Disc 2)
        final t2 = domain.Track(
          id: 't2',
          path: createDummyTrackFile('t2.flac'),
          title: 'Instant Crush',
          artist: 'Daft Punk feat. Julian Casablancas',
          albumArtist: 'Daft Punk',
          album: 'Random Access Memories',
          discNumber: 2,
          trackNumber: 1,
          durationMs: 320000,
          format: 'flac',
          source: TrackSource.local,
          createdAt: DateTime.now(),
        );

        await repository.upsertTrack(t1);
        await repository.upsertTrack(t2);

        // 1. Check main artist catalog: Lists "Daft Punk", "Panda Bear", and "Julian Casablancas"
        final artistsResult = await repository.getArtistOverviews();
        expect(artistsResult.isSuccess, isTrue);
        final artists = artistsResult.dataOrThrow;
        expect(artists.length, equals(3));
        final artistNames = artists.map((a) => a.name).toSet();
        expect(
          artistNames,
          equals({'Daft Punk', 'Panda Bear', 'Julian Casablancas'}),
        );

        final daftPunk = artists.firstWhere((a) => a.name == 'Daft Punk');
        expect(daftPunk.trackCount, equals(2));

        // 1b. Check grouping by Album Artist: Only "Daft Punk" appears
        final albumArtistsResult = await repository.getArtistOverviews(
          groupBy: domain.LibraryGroupingMode.albumArtist,
        );
        expect(albumArtistsResult.isSuccess, isTrue);
        final albumArtists = albumArtistsResult.dataOrThrow;
        expect(albumArtists.length, equals(1));
        expect(albumArtists.first.name, equals('Daft Punk'));
        expect(albumArtists.first.trackCount, equals(2));

        // 2. Check albums for "Daft Punk": Multi-disc tracks merged into 1 album
        final albumsResult = await repository.getAlbumOverviewsForArtist(
          'Daft Punk',
        );
        expect(albumsResult.isSuccess, isTrue);
        final albums = albumsResult.dataOrThrow;
        expect(albums.length, equals(1));
        expect(albums.first.title, equals('Random Access Memories'));
        expect(albums.first.trackCount, equals(2));

        // 3. Check Appears On for guest artist "Panda Bear"
        final pandaAppearsOn = await repository
            .getAppearsOnAlbumOverviewsForArtist('Panda Bear');
        expect(pandaAppearsOn.isSuccess, isTrue);
        expect(pandaAppearsOn.dataOrThrow.length, equals(1));
        expect(
          pandaAppearsOn.dataOrThrow.first.title,
          equals('Random Access Memories'),
        );
        expect(
          pandaAppearsOn.dataOrThrow.first.artistName,
          equals('Daft Punk'),
        );

        // 4. Primary artist "Daft Punk" should NOT have "Random Access Memories" in Appears On
        final daftPunkAppearsOn = await repository
            .getAppearsOnAlbumOverviewsForArtist('Daft Punk');
        expect(daftPunkAppearsOn.isSuccess, isTrue);
        expect(daftPunkAppearsOn.dataOrThrow, isEmpty);

        // 5. Album tracks preserve individual track artists
        final albumTracksResult = await repository.getTracksForAlbum(
          'Daft Punk',
          'Random Access Memories',
        );
        expect(albumTracksResult.isSuccess, isTrue);
        final albumTracks = albumTracksResult.dataOrThrow;
        expect(albumTracks.length, equals(2));
        expect(albumTracks[0].artist, equals('Daft Punk feat. Panda Bear'));
        expect(
          albumTracks[1].artist,
          equals('Daft Punk feat. Julian Casablancas'),
        );
      },
    );

    test('merges albums sharing the same MusicBrainz Album ID', () async {
      const mbid = '83b9c1d0-1c32-4d04-8b5e-04f76269b626';

      final t1 = domain.Track(
        id: 'mb-1',
        path: createDummyTrackFile('mb1.flac'),
        title: 'Song A',
        artist: 'Radiohead',
        albumArtist: 'Radiohead',
        album: 'OK Computer (Disc 1)',
        albumMusicBrainzId: mbid,
        durationMs: 200000,
        format: 'flac',
        source: TrackSource.local,
        createdAt: DateTime.now(),
      );

      final t2 = domain.Track(
        id: 'mb-2',
        path: createDummyTrackFile('mb2.flac'),
        title: 'Song B',
        artist: 'Radiohead',
        albumArtist: 'Radiohead',
        album: 'OK Computer - Collector Edition',
        albumMusicBrainzId: mbid,
        durationMs: 210000,
        format: 'flac',
        source: TrackSource.local,
        createdAt: DateTime.now(),
      );

      await repository.upsertTrack(t1);
      await repository.upsertTrack(t2);

      final albums = (await repository.getAlbumOverviewsForArtist(
        'Radiohead',
      )).dataOrThrow;
      expect(albums.length, equals(1));
      expect(albums.first.trackCount, equals(2));
    });

    test(
      'compilations group under Various Artists and show on contributors Appears On',
      () async {
        final t1 = domain.Track(
          id: 'comp-1',
          path: createDummyTrackFile('comp1.flac'),
          title: 'Nightcall',
          artist: 'Kavinsky',
          albumArtist: 'Various Artists',
          album: 'Drive (Original Soundtrack)',
          durationMs: 250000,
          format: 'flac',
          source: TrackSource.local,
          createdAt: DateTime.now(),
        );

        final t2 = domain.Track(
          id: 'comp-2',
          path: createDummyTrackFile('comp2.flac'),
          title: 'A Real Hero',
          artist: 'College',
          albumArtist: 'Various Artists',
          album: 'Drive (Original Soundtrack)',
          durationMs: 270000,
          format: 'flac',
          source: TrackSource.local,
          createdAt: DateTime.now(),
        );

        await repository.upsertTrack(t1);
        await repository.upsertTrack(t2);

        // Main artists catalog lists all artists: Various Artists, Kavinsky, and College
        final artists = (await repository.getArtistOverviews()).dataOrThrow;
        expect(artists.length, equals(3));
        final names = artists.map((a) => a.name).toSet();
        expect(names, equals({'Various Artists', 'Kavinsky', 'College'}));

        // Both Kavinsky and College have "Drive (Original Soundtrack)" under Appears On
        final kavinskyAppearsOn =
            (await repository.getAppearsOnAlbumOverviewsForArtist(
              'Kavinsky',
            )).dataOrThrow;
        expect(kavinskyAppearsOn.length, equals(1));
        expect(
          kavinskyAppearsOn.first.title,
          equals('Drive (Original Soundtrack)'),
        );
        expect(kavinskyAppearsOn.first.artistName, equals('Various Artists'));

        final collegeAppearsOn =
            (await repository.getAppearsOnAlbumOverviewsForArtist(
              'College',
            )).dataOrThrow;
        expect(collegeAppearsOn.length, equals(1));
        expect(
          collegeAppearsOn.first.title,
          equals('Drive (Original Soundtrack)'),
        );
      },
    );

    test('remote tracks follow identical grouping logic', () async {
      final remoteTrack = domain.Track(
        id: 'remote-1',
        path: 'remote://subsonic/track-123',
        title: 'Feel Good Inc.',
        artist: 'Gorillaz feat. De La Soul',
        albumArtist: 'Gorillaz',
        album: 'Demon Days',
        durationMs: 220000,
        format: 'mp3',
        source: TrackSource.remote,
        createdAt: DateTime.now(),
      );

      await repository.upsertTrack(remoteTrack);

      final artists = (await repository.getArtistOverviews()).dataOrThrow;
      expect(artists.length, equals(2));
      final names = artists.map((a) => a.name).toSet();
      expect(names, equals({'Gorillaz', 'De La Soul'}));

      final appearsOn = (await repository.getAppearsOnAlbumOverviewsForArtist(
        'De La Soul',
      )).dataOrThrow;
      expect(appearsOn.length, equals(1));
      expect(appearsOn.first.title, equals('Demon Days'));
      expect(appearsOn.first.artistName, equals('Gorillaz'));
    });

    test(
      'multi-artist tracks display separate artists in catalog while preserving credit and linking album',
      () async {
        final multiArtistTrack = domain.Track(
          id: 'XtheuPPTb7xp1Wi6mATjeW',
          path: 'remote://subsonic/track-ye-pump',
          title: 'I Love It',
          artist: 'Ye & Lil Pump',
          albumArtist: 'Ye & Lil Pump',
          album: 'I Love It',
          artistNames: const ['Ye', 'Lil Pump'],
          albumArtistNames: const ['Ye', 'Lil Pump'],
          durationMs: 127000,
          format: 'flac',
          source: TrackSource.remote,
          createdAt: DateTime.now(),
        );

        await repository.upsertTrack(multiArtistTrack);

        // 1. Check main artist catalog: Must return "Ye" and "Lil Pump" as separate artists.
        // There should NOT be any combined "Ye & Lil Pump" artist.
        final artists = (await repository.getArtistOverviews()).dataOrThrow;
        expect(artists.length, equals(2));
        final artistNames = artists.map((a) => a.name).toSet();
        expect(artistNames, equals({'Ye', 'Lil Pump'}));
        expect(artistNames.contains('Ye & Lil Pump'), isFalse);

        final yeOverview = artists.firstWhere((a) => a.name == 'Ye');
        expect(yeOverview.albumCount, equals(1));
        expect(yeOverview.trackCount, equals(1));

        final pumpOverview = artists.firstWhere((a) => a.name == 'Lil Pump');
        expect(pumpOverview.albumCount, equals(1));
        expect(pumpOverview.trackCount, equals(1));

        // 2. Albums for "Ye" must include "I Love It" with display artist "Ye & Lil Pump"
        final yeAlbums = (await repository.getAlbumOverviewsForArtist(
          'Ye',
        )).dataOrThrow;
        expect(yeAlbums.length, equals(1));
        expect(yeAlbums.first.title, equals('I Love It'));
        expect(yeAlbums.first.artistName, equals('Ye & Lil Pump'));
        expect(yeAlbums.first.trackCount, equals(1));

        // 3. Albums for "Lil Pump" must also include "I Love It" with display artist "Ye & Lil Pump"
        final pumpAlbums = (await repository.getAlbumOverviewsForArtist(
          'Lil Pump',
        )).dataOrThrow;
        expect(pumpAlbums.length, equals(1));
        expect(pumpAlbums.first.title, equals('I Love It'));
        expect(pumpAlbums.first.artistName, equals('Ye & Lil Pump'));
        expect(pumpAlbums.first.trackCount, equals(1));

        // 4. Tracks for "Ye" and "Lil Pump" return the track, preserving display artist
        final yeTracks = (await repository.getTracksForArtist(
          'Ye',
        )).dataOrThrow;
        expect(yeTracks.length, equals(1));
        expect(yeTracks.first.title, equals('I Love It'));
        expect(yeTracks.first.artist, equals('Ye & Lil Pump'));

        final pumpTracks = (await repository.getTracksForArtist(
          'Lil Pump',
        )).dataOrThrow;
        expect(pumpTracks.length, equals(1));
        expect(pumpTracks.first.title, equals('I Love It'));
        expect(pumpTracks.first.artist, equals('Ye & Lil Pump'));

        // 5. Tracks for album "I Love It" preserves "Ye & Lil Pump"
        final albumTracks = (await repository.getTracksForAlbum(
          'Ye',
          'I Love It',
        )).dataOrThrow;
        expect(albumTracks.length, equals(1));
        expect(albumTracks.first.title, equals('I Love It'));
        expect(albumTracks.first.artist, equals('Ye & Lil Pump'));
      },
    );

    test(
      'guest and multi-artist collaborators appear in catalog and link to album',
      () async {
        final foreverTrack = domain.Track(
          id: 'track-forever',
          path: 'remote://subsonic/track-forever',
          title: 'Forever',
          artist: 'Drake, Ye, Lil Wayne & Eminem',
          albumArtist: 'Eminem',
          album: 'Relapse: Refill',
          artistNames: const ['Drake', 'Ye', 'Lil Wayne', 'Eminem'],
          albumArtistNames: const ['Eminem'],
          durationMs: 357000,
          format: 'flac',
          source: TrackSource.remote,
          createdAt: DateTime.now(),
        );

        await repository.upsertTrack(foreverTrack);

        // 1. All 4 artists must appear in the main artists catalog
        final artists = (await repository.getArtistOverviews()).dataOrThrow;
        expect(artists.length, equals(4));
        final artistNames = artists.map((a) => a.name).toSet();
        expect(artistNames, equals({'Drake', 'Ye', 'Lil Wayne', 'Eminem'}));

        // 2. Eminem has Relapse: Refill as an album
        final eminemAlbums = (await repository.getAlbumOverviewsForArtist(
          'Eminem',
        )).dataOrThrow;
        expect(eminemAlbums.length, equals(1));
        expect(eminemAlbums.first.title, equals('Relapse: Refill'));

        // 3. Drake, Ye, and Lil Wayne have Relapse: Refill under Appears On
        for (final guest in ['Drake', 'Ye', 'Lil Wayne']) {
          final appearsOn =
              (await repository.getAppearsOnAlbumOverviewsForArtist(
                guest,
              )).dataOrThrow;
          expect(
            appearsOn.length,
            equals(1),
            reason: '$guest should have 1 appears on album',
          );
          expect(appearsOn.first.title, equals('Relapse: Refill'));
          expect(appearsOn.first.artistName, equals('Eminem'));

          // Querying tracks for album under guest artist returns Forever
          final albumTracks = (await repository.getTracksForAlbum(
            guest,
            'Relapse: Refill',
          )).dataOrThrow;
          expect(
            albumTracks.length,
            equals(1),
            reason: '$guest should have Forever track',
          );
          expect(albumTracks.first.title, equals('Forever'));
        }
      },
    );

    test(
      'upsertTrack does not collide on artists.id when artist name changes on existing track',
      () async {
        const existingArtistId = 'a2276084-1892-4e40-b089-f24061f31195';
        final initialTrack = domain.Track(
          id: 'end-of-you-1',
          path: 'remote://srv1/id:end-of-you.mp3',
          title: 'End of You',
          artist: 'Poppy, Amy Lee & Courtney LaPlante',
          album: 'End of You',
          artistId: existingArtistId,
          artistNames: const ['Poppy', 'Amy Lee', 'Courtney LaPlante'],
          albumArtistNames: const ['Poppy', 'Amy Lee', 'Courtney LaPlante'],
          artistMusicBrainzId: '4ad8190b-d2fd-46f8-a3d9-c0f55c034976',
          durationMs: 210000,
          format: 'mp3',
          source: TrackSource.remote,
          remotePath: 'id:end-of-you.mp3',
          createdAt: DateTime.now().toUtc(),
        );

        final firstResult = await repository.upsertTrack(initialTrack);
        expect(firstResult.isSuccess, isTrue);

        // Simulate re-upserting the same track (carrying Poppy's artistId)
        // with an unsplit combined artist name.
        final updatedInput = firstResult.dataOrThrow.copyWith(
          artistNames: const ['Poppy, Amy Lee & Courtney LaPlante'],
        );
        final secondResult = await repository.upsertTrack(updatedInput);
        expect(secondResult.isSuccess, isTrue);

        final saved = secondResult.dataOrThrow;
        expect(saved.artistId, isNotNull);
        expect(saved.artistId, isNot(equals(existingArtistId)));

        final allArtists = await db.select(db.artists).get();
        final byId = {for (final a in allArtists) a.id: a};
        expect(byId[existingArtistId]?.name, equals('Poppy'));
        expect(
          byId[saved.artistId]?.name,
          equals('Poppy, Amy Lee & Courtney LaPlante'),
        );
      },
    );

    test(
      'importPaths converts remote multi-artist placeholder without artists.id collision and preserves track_artists',
      () async {
        final mockDurationReader = MockMediaDurationReader();
        when(() => mockDurationReader.read(any())).thenAnswer(
          (_) async => const MetadataResult(
            duration: Duration(milliseconds: 210000),
            title: 'End of You',
            artist: 'Poppy, Amy Lee & Courtney LaPlante',
            album: 'End of You',
            artistNames: ['Poppy, Amy Lee & Courtney LaPlante'],
            artistMusicBrainzId: '4ad8190b-d2fd-46f8-a3d9-c0f55c034976',
          ),
        );
        final importRepo = LibraryRepositoryImpl(
          db,
          mockThumbnailService,
          mockTrackTagRepository,
          mockMoodPlaylistService,
          durationReader: mockDurationReader,
        );

        const existingArtistId = 'a2276084-1892-4e40-b089-f24061f31195';
        final placeholder = domain.Track(
          id: 'end-of-you-remote',
          path: 'remote://srv1/id:end-of-you.mp3',
          title: 'End of You',
          artist: 'Poppy, Amy Lee & Courtney LaPlante',
          album: 'End of You',
          artistId: existingArtistId,
          artistNames: const ['Poppy', 'Amy Lee', 'Courtney LaPlante'],
          albumArtistNames: const ['Poppy', 'Amy Lee', 'Courtney LaPlante'],
          artistMusicBrainzId: '4ad8190b-d2fd-46f8-a3d9-c0f55c034976',
          durationMs: 210000,
          format: 'mp3',
          source: TrackSource.remote,
          remotePath: 'id:end-of-you.mp3',
          createdAt: DateTime.now().toUtc(),
        );
        expect((await importRepo.upsertTrack(placeholder)).isSuccess, isTrue);

        final downloadedDir = Directory('${tempDir.path}/downloads')
          ..createSync(recursive: true);
        final downloadedFile = File('${downloadedDir.path}/End of You.mp3')
          ..writeAsStringSync('dummy audio content');

        final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
        await db
            .into(db.downloadJobs)
            .insert(
              DownloadJobsCompanion.insert(
                id: 'job-end-of-you',
                serverId: 'srv1',
                remotePath: 'id:end-of-you.mp3',
                localPath: downloadedFile.path,
                status: DownloadStatus.running,
                createdAtMs: nowMs,
                updatedAtMs: nowMs,
              ),
            );

        final importRes = await importRepo.importPaths([downloadedFile.path]);
        expect(
          importRes.isSuccess,
          isTrue,
          reason: importRes.fold(
            onSuccess: (_) => '',
            onFailure: (f) => f.message,
          ),
        );
        final imported = importRes.dataOrThrow;
        expect(imported, hasLength(1));
        expect(imported.first.id, equals('end-of-you-remote'));
        expect(imported.first.source, equals(TrackSource.local));
        expect(
          imported.first.artistNames,
          equals(['Poppy', 'Amy Lee', 'Courtney LaPlante']),
        );
        expect(imported.first.artistId, equals(existingArtistId));
      },
    );

    test(
      'separates same-title albums with different years via upsertTrack and scopes album tracks by albumId',
      () async {
        final t2005 = domain.Track(
          id: 'wt-2005-1',
          path: createDummyTrackFile('wt2005.flac'),
          title: 'All The Love In The World',
          artist: 'Nine Inch Nails',
          albumArtist: 'Nine Inch Nails',
          album: 'With Teeth',
          year: 2005,
          trackNumber: 1,
          durationMs: 315000,
          format: 'flac',
          source: TrackSource.local,
          createdAt: DateTime.now().toUtc(),
        );
        final t2019 = domain.Track(
          id: 'wt-2019-1',
          path: createDummyTrackFile('wt2019.flac'),
          title: 'All the Love in the World',
          artist: 'Nine Inch Nails',
          albumArtist: 'Nine Inch Nails',
          album: 'With Teeth',
          year: 2019,
          trackNumber: 1,
          durationMs: 314000,
          format: 'flac',
          source: TrackSource.local,
          createdAt: DateTime.now().toUtc(),
        );

        await repository.upsertTrack(t2005);
        await repository.upsertTrack(t2019);

        final albums = (await repository.getAlbumOverviewsForArtist(
          'Nine Inch Nails',
        )).dataOrThrow;
        expect(albums.length, equals(2));
        expect(albums.map((a) => a.title).toList(), [
          'With Teeth',
          'With Teeth',
        ]);
        expect(albums.map((a) => a.year).toList(), [2005, 2019]);
        expect(albums[0].trackCount, equals(1));
        expect(albums[1].trackCount, equals(1));

        final tracks2005 = (await repository.getTracksForAlbum(
          'Nine Inch Nails',
          albums[0].id,
        )).dataOrThrow;
        final tracks2019 = (await repository.getTracksForAlbum(
          'Nine Inch Nails',
          albums[1].id,
        )).dataOrThrow;
        expect(tracks2005.map((t) => t.id).toList(), ['wt-2005-1']);
        expect(tracks2019.map((t) => t.id).toList(), ['wt-2019-1']);
      },
    );

    test(
      'batchUpsertTracks separates different years and conflicting MB Release IDs while keeping partial-MBID albums unified',
      () async {
        when(
          () => mockTrackTagRepository.batchUpsertTags(any()),
        ).thenAnswer((_) async => const Success(null));

        final batchTracks = [
          domain.Track(
            id: 'nin-05',
            path: 'remote://srv/id:1.flac',
            title: 'Sunspots',
            artist: 'Nine Inch Nails',
            albumArtist: 'Nine Inch Nails',
            album: 'With Teeth',
            year: 2005,
            durationMs: 243000,
            format: 'flac',
            source: TrackSource.remote,
            createdAt: DateTime.now().toUtc(),
          ),
          domain.Track(
            id: 'nin-19',
            path: 'remote://srv/id:2.flac',
            title: 'Sunspots',
            artist: 'Nine Inch Nails',
            albumArtist: 'Nine Inch Nails',
            album: 'With Teeth',
            year: 2019,
            durationMs: 243000,
            format: 'flac',
            source: TrackSource.remote,
            createdAt: DateTime.now().toUtc(),
          ),
          // Same title and year, distinct MusicBrainz Release IDs
          domain.Track(
            id: 'mb-us',
            path: 'remote://srv/id:3.flac',
            title: 'Track US',
            artist: 'Radiohead',
            albumArtist: 'Radiohead',
            album: 'In Rainbows',
            year: 2007,
            albumMusicBrainzId: 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
            durationMs: 200000,
            format: 'flac',
            source: TrackSource.remote,
            createdAt: DateTime.now().toUtc(),
          ),
          domain.Track(
            id: 'mb-jp',
            path: 'remote://srv/id:4.flac',
            title: 'Track JP',
            artist: 'Radiohead',
            albumArtist: 'Radiohead',
            album: 'In Rainbows',
            year: 2007,
            albumMusicBrainzId: 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
            durationMs: 200000,
            format: 'flac',
            source: TrackSource.remote,
            createdAt: DateTime.now().toUtc(),
          ),
          // Partial MBID on same title/artist/year -> must unify
          domain.Track(
            id: 'tox-remote',
            path: 'remote://srv/id:5.flac',
            title: 'Prison Song',
            artist: 'System of a Down',
            albumArtist: 'System of a Down',
            album: 'Toxicity',
            year: 2001,
            durationMs: 201000,
            format: 'flac',
            source: TrackSource.remote,
            createdAt: DateTime.now().toUtc(),
          ),
          domain.Track(
            id: 'tox-local',
            path: createDummyTrackFile('tox_local.flac'),
            title: 'Chop Suey!',
            artist: 'System of a Down',
            albumArtist: 'System of a Down',
            album: 'Toxicity',
            year: 2001,
            albumMusicBrainzId: '6ccd6705-2f8e-4394-a2c7-68c7ec20fcb2',
            durationMs: 210000,
            format: 'flac',
            source: TrackSource.local,
            createdAt: DateTime.now().toUtc(),
          ),
        ];

        final res = await repository.batchUpsertTracks(batchTracks);
        expect(res.isSuccess, isTrue);

        final ninAlbums = (await repository.getAlbumOverviewsForArtist(
          'Nine Inch Nails',
        )).dataOrThrow;
        expect(ninAlbums.length, equals(2));
        expect(ninAlbums.map((a) => a.year).toList(), [2005, 2019]);

        final rhAlbums = (await repository.getAlbumOverviewsForArtist(
          'Radiohead',
        )).dataOrThrow;
        expect(rhAlbums.length, equals(2));
        expect(
          rhAlbums.map((a) => a.musicBrainzId).toSet(),
          equals({
            'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
            'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
          }),
        );

        final soadAlbums = (await repository.getAlbumOverviewsForArtist(
          'System of a Down',
        )).dataOrThrow;
        expect(soadAlbums.length, equals(1));
        expect(soadAlbums.first.trackCount, equals(2));
        expect(
          soadAlbums.first.musicBrainzId,
          equals('6ccd6705-2f8e-4394-a2c7-68c7ec20fcb2'),
        );
      },
    );
  });
}
