// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/services/artwork_extractor.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:ember_audio/features/library/data/repositories/library_repository_impl.dart';
import 'package:ember_audio/features/library/data/repositories/track_tag_repository_impl.dart';
import 'package:ember_audio/features/playlists/data/mood_playlist_service.dart';
import 'package:ember_audio/features/remote/data/repositories/remote_repository_impl.dart';
import 'package:ember_audio/features/remote/data/services/background_http_downloader.dart';
import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;

class _MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class _MockDownloadKeepAliveService extends Mock
    implements DownloadKeepAliveService {}

class _MockBackgroundHttpDownloader extends Mock
    implements BackgroundHttpDownloader {}

class _MockMoodPlaylistService extends Mock implements MoodPlaylistService {}

class _MockArtworkThumbnailService extends Mock
    implements ArtworkThumbnailService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    const connectivityChannel = MethodChannel(
      'dev.fluttercommunity.plus/connectivity',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(connectivityChannel, (
          MethodCall methodCall,
        ) async {
          if (methodCall.method == 'check') {
            return ['wifi'];
          }
          return null;
        });
  });

  late AppDatabase db;
  late Directory tempDir;

  Future<void> seedArtistAndAlbum({
    required String artistId,
    required String albumId,
    required String albumTitle,
  }) async {
    await db
        .into(db.artists)
        .insertOnConflictUpdate(
          ArtistsCompanion.insert(id: artistId, name: 'BABYMETAL'),
        );
    await db
        .into(db.albums)
        .insertOnConflictUpdate(
          AlbumsCompanion.insert(
            id: albumId,
            title: albumTitle,
            artistId: Value(artistId),
          ),
        );
  }

  Future<void> seedTrack({
    required String id,
    required String albumId,
    required String artistId,
    required String title,
  }) async {
    await db
        .into(db.tracks)
        .insert(
          TracksCompanion.insert(
            id: id,
            path: 'remote://srv/$id.flac',
            title: title,
            artistId: Value(artistId),
            albumId: Value(albumId),
            format: 'flac',
            source: TrackSource.remote,
            createdAtMs: 1700000000000,
          ),
        );
  }

  Future<void> seedArtwork({
    required String id,
    required String sourcePath,
  }) async {
    await db
        .into(db.artworks)
        .insert(
          ArtworksCompanion.insert(
            id: id,
            sourcePath: sourcePath,
            mediumPath: Value(sourcePath),
            largePath: Value(sourcePath),
            createdAtMs: 1700000000000,
          ),
        );
  }

  Future<void> linkTrackFrontArt(String trackId, String artworkId) async {
    await db
        .into(db.trackArtworks)
        .insertOnConflictUpdate(
          TrackArtworksCompanion.insert(
            trackId: trackId,
            artworkId: artworkId,
            type: const Value(PictureType.coverFront),
          ),
        );
  }

  Future<void> linkAlbumArt(String albumId, String artworkId) async {
    await db
        .into(db.albumArtworks)
        .insertOnConflictUpdate(
          AlbumArtworksCompanion.insert(albumId: albumId, artworkId: artworkId),
        );
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('split_album_art_test_');
    db = AppDatabase(NativeDatabase.memory());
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
      tempDir.deleteSync(recursive: true);
    }
  });

  group('ArtworkExtractor.saveTrackArtworkToDatabase front cover propagation', () {
    test(
      'propagates embedded front cover upgrade to sibling tracks sharing the same pre-probe cover',
      () async {
        const artistId = 'artist-1';
        const albumId = 'album-babymetal';
        await seedArtistAndAlbum(
          artistId: artistId,
          albumId: albumId,
          albumTitle: 'BABYMETAL',
        );
        await seedTrack(
          id: 't1',
          albumId: albumId,
          artistId: artistId,
          title: 'Gimme Chocolate!!',
        );
        await seedTrack(
          id: 't2',
          albumId: albumId,
          artistId: artistId,
          title: 'Catch me if you can',
        );
        await seedTrack(
          id: 't3',
          albumId: albumId,
          artistId: artistId,
          title: 'Akatsuki',
        );

        final oldCover = File(p.join(tempDir.path, 'subsonic_cover.jpg'))
          ..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0x01]);
        final newCover = File(p.join(tempDir.path, 'embedded_cover.jpg'))
          ..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0x02]);

        await seedArtwork(id: 'uuid-server-cover', sourcePath: oldCover.path);
        await linkTrackFrontArt('t1', 'uuid-server-cover');
        await linkTrackFrontArt('t2', 'uuid-server-cover');
        await linkTrackFrontArt('t3', 'uuid-server-cover');
        await linkAlbumArt(albumId, 'uuid-server-cover');

        await ArtworkExtractor.saveTrackArtworkToDatabase(
          trackId: 't2',
          artworkPath: newCover.path,
          pictureType: PictureType.coverFront,
          albumId: albumId,
        );

        final t1Art = await db.getTrackArtwork('t1');
        final t2Art = await db.getTrackArtwork('t2');
        final t3Art = await db.getTrackArtwork('t3');
        final albumArt = await (db.select(
          db.albumArtworks,
        )..where((a) => a.albumId.equals(albumId))).getSingle();

        expect(t2Art?.id, equals('art_3_t2'));
        expect(t1Art?.id, equals('art_3_t2'));
        expect(t3Art?.id, equals('art_3_t2'));
        expect(albumArt.artworkId, equals('art_3_t2'));
      },
    );

    test(
      'resolves albumId from tracks table when omitted and propagates to siblings',
      () async {
        const artistId = 'artist-1';
        const albumId = 'album-metal-forth';
        await seedArtistAndAlbum(
          artistId: artistId,
          albumId: albumId,
          albumTitle: 'METAL FORTH',
        );
        await seedTrack(
          id: 't1',
          albumId: albumId,
          artistId: artistId,
          title: 'from me to u',
        );
        await seedTrack(
          id: 't2',
          albumId: albumId,
          artistId: artistId,
          title: 'White Flame',
        );

        final oldCover = File(p.join(tempDir.path, 'server.jpg'))
          ..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0x01]);
        final newCover = File(p.join(tempDir.path, 'embedded.jpg'))
          ..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0x02]);

        await seedArtwork(id: 'uuid-old', sourcePath: oldCover.path);
        await linkTrackFrontArt('t1', 'uuid-old');
        await linkTrackFrontArt('t2', 'uuid-old');
        await linkAlbumArt(albumId, 'uuid-old');

        await ArtworkExtractor.saveTrackArtworkToDatabase(
          trackId: 't2',
          artworkPath: newCover.path,
          pictureType: PictureType.coverFront,
        );

        expect((await db.getTrackArtwork('t1'))?.id, equals('art_3_t2'));
        expect((await db.getTrackArtwork('t2'))?.id, equals('art_3_t2'));
        final albumArt = await (db.select(
          db.albumArtworks,
        )..where((a) => a.albumId.equals(albumId))).getSingle();
        expect(albumArt.artworkId, equals('art_3_t2'));
      },
    );

    test(
      'does not overwrite sibling tracks with distinct covers or previously probed embedded art',
      () async {
        const artistId = 'artist-1';
        const albumId = 'album-multi';
        await seedArtistAndAlbum(
          artistId: artistId,
          albumId: albumId,
          albumTitle: 'Multi Cover Album',
        );
        await seedTrack(
          id: 't1',
          albumId: albumId,
          artistId: artistId,
          title: 'Disc 1 Track 1',
        );
        await seedTrack(
          id: 't2',
          albumId: albumId,
          artistId: artistId,
          title: 'Disc 2 Track 1',
        );
        await seedTrack(
          id: 't3',
          albumId: albumId,
          artistId: artistId,
          title: 'Guest Single',
        );

        final coverA = File(p.join(tempDir.path, 'cover_a.jpg'))
          ..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0x0A]);
        final coverB = File(p.join(tempDir.path, 'cover_b.jpg'))
          ..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0x0B]);
        final disc1Embedded = File(p.join(tempDir.path, 'disc1_embedded.jpg'))
          ..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0x0C]);
        final disc2Embedded = File(p.join(tempDir.path, 'disc2_embedded.jpg'))
          ..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0x0D]);

        await seedArtwork(id: 'uuid-a', sourcePath: coverA.path);
        await seedArtwork(id: 'uuid-b', sourcePath: coverB.path);
        await linkTrackFrontArt('t1', 'uuid-a');
        await linkTrackFrontArt('t2', 'uuid-a');
        await linkTrackFrontArt('t3', 'uuid-b');

        // Probe Disc 1: t1 & t2 shared uuid-a, so both upgrade; t3 has uuid-b so untouched.
        await ArtworkExtractor.saveTrackArtworkToDatabase(
          trackId: 't1',
          artworkPath: disc1Embedded.path,
          pictureType: PictureType.coverFront,
          albumId: albumId,
        );
        expect((await db.getTrackArtwork('t1'))?.id, equals('art_3_t1'));
        expect((await db.getTrackArtwork('t2'))?.id, equals('art_3_t1'));
        expect((await db.getTrackArtwork('t3'))?.id, equals('uuid-b'));

        // Probe Disc 2: t2 currently has art_3_t1 (probed), so t1 must NOT be overwritten.
        await ArtworkExtractor.saveTrackArtworkToDatabase(
          trackId: 't2',
          artworkPath: disc2Embedded.path,
          pictureType: PictureType.coverFront,
          albumId: albumId,
        );
        expect((await db.getTrackArtwork('t1'))?.id, equals('art_3_t1'));
        expect((await db.getTrackArtwork('t2'))?.id, equals('art_3_t2'));
        expect((await db.getTrackArtwork('t3'))?.id, equals('uuid-b'));
      },
    );

    test(
      'server fallback cover (isProbedEmbedded: false) does not downgrade probed art_3 cover or split album artwork',
      () async {
        const artistId = 'artist-ohmura';
        const albumId = 'album-emotions-in-motion';
        await seedArtistAndAlbum(
          artistId: artistId,
          albumId: albumId,
          albumTitle: 'Emotions In Motion',
        );
        await seedTrack(
          id: 't1',
          albumId: albumId,
          artistId: artistId,
          title: 'Distant Thunder',
        );
        await seedTrack(
          id: 't2',
          albumId: albumId,
          artistId: artistId,
          title: 'Stay Away',
        );
        await seedTrack(
          id: 't3',
          albumId: albumId,
          artistId: artistId,
          title: 'Tell Me Why',
        );

        final serverCover = File(p.join(tempDir.path, 'subsonic_512.jpg'))
          ..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0x10]);
        final embeddedCover = File(p.join(tempDir.path, 'embedded_full.jpg'))
          ..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0x20]);

        // Initial import attached server cover, then remote probe upgraded whole album to art_3_t1.
        await seedArtwork(id: 'uuid-server-512', sourcePath: serverCover.path);
        await seedArtwork(id: 'art_3_t1', sourcePath: embeddedCover.path);
        await linkTrackFrontArt('t1', 'art_3_t1');
        await linkTrackFrontArt('t2', 'art_3_t1');
        await linkTrackFrontArt('t3', 'art_3_t1');
        await linkAlbumArt(albumId, 'art_3_t1');

        // Downloading Stay Away attempts to attach server fallback cover.
        await ArtworkExtractor.saveTrackArtworkToDatabase(
          trackId: 't2',
          artworkPath: serverCover.path,
          pictureType: PictureType.coverFront,
          albumId: albumId,
          isProbedEmbedded: false,
        );

        // Stay Away and all siblings must remain uniformly on art_3_t1.
        expect((await db.getTrackArtwork('t1'))?.id, equals('art_3_t1'));
        expect((await db.getTrackArtwork('t2'))?.id, equals('art_3_t1'));
        expect((await db.getTrackArtwork('t3'))?.id, equals('art_3_t1'));
        final albumArt = await (db.select(
          db.albumArtworks,
        )..where((a) => a.albumId.equals(albumId))).getSingle();
        expect(albumArt.artworkId, equals('art_3_t1'));
      },
    );

    test(
      'server fallback cover (isProbedEmbedded: false) caches network URLs with non-art_3 id so later embedded probe still upgrades album uniformly',
      () async {
        const artistId = 'artist-ohmura';
        const albumId = 'album-emotions-url';
        await seedArtistAndAlbum(
          artistId: artistId,
          albumId: albumId,
          albumTitle: 'Emotions In Motion',
        );
        await seedTrack(
          id: 't1',
          albumId: albumId,
          artistId: artistId,
          title: 'Distant Thunder',
        );
        await seedTrack(
          id: 't2',
          albumId: albumId,
          artistId: artistId,
          title: 'Stay Away',
        );

        final cachedServerCover = File(p.join(tempDir.path, 'cached_512.jpg'))
          ..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0x30]);
        final embeddedCover = File(p.join(tempDir.path, 'embedded_full.jpg'))
          ..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0x40]);

        await seedArtwork(
          id: 'uuid-url',
          sourcePath: 'https://nav.example.com/rest/getCoverArt.view?id=al-1',
        );
        await linkTrackFrontArt('t1', 'uuid-url');
        await linkTrackFrontArt('t2', 'uuid-url');
        await linkAlbumArt(albumId, 'uuid-url');

        // Fallback server cache replaces the network URL for t2 and sibling t1.
        await ArtworkExtractor.saveTrackArtworkToDatabase(
          trackId: 't2',
          artworkPath: cachedServerCover.path,
          pictureType: PictureType.coverFront,
          albumId: albumId,
          isProbedEmbedded: false,
        );

        expect((await db.getTrackArtwork('t1'))?.id, equals('srv_3_t2'));
        expect((await db.getTrackArtwork('t2'))?.id, equals('srv_3_t2'));

        // Later embedded probe on t1 still upgrades both tracks uniformly.
        await ArtworkExtractor.saveTrackArtworkToDatabase(
          trackId: 't1',
          artworkPath: embeddedCover.path,
          pictureType: PictureType.coverFront,
          albumId: albumId,
          isProbedEmbedded: true,
        );

        expect((await db.getTrackArtwork('t1'))?.id, equals('art_3_t1'));
        expect((await db.getTrackArtwork('t2'))?.id, equals('art_3_t1'));
      },
    );
  });

  group('RemoteRepositoryImpl.hasValidLocalFrontArtwork', () {
    test(
      'returns true only for existing non-empty local front cover files',
      () async {
        const artistId = 'artist-ohmura';
        const albumId = 'album-eim';
        await seedArtistAndAlbum(
          artistId: artistId,
          albumId: albumId,
          albumTitle: 'Emotions In Motion',
        );
        await seedTrack(
          id: 't_local',
          albumId: albumId,
          artistId: artistId,
          title: 'Stay Away',
        );
        await seedTrack(
          id: 't_url',
          albumId: albumId,
          artistId: artistId,
          title: 'Network Cover',
        );
        await seedTrack(
          id: 't_missing',
          albumId: albumId,
          artistId: artistId,
          title: 'Missing File',
        );
        await seedTrack(
          id: 't_empty',
          albumId: albumId,
          artistId: artistId,
          title: 'Empty File',
        );
        await seedTrack(
          id: 't_none',
          albumId: albumId,
          artistId: artistId,
          title: 'No Artwork',
        );

        final validFile = File(p.join(tempDir.path, 'valid.jpg'))
          ..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0xE0]);
        final emptyFile = File(p.join(tempDir.path, 'empty.jpg'))
          ..writeAsBytesSync(const []);
        final missingPath = p.join(tempDir.path, 'does_not_exist.jpg');

        await seedArtwork(id: 'art_3_t_local', sourcePath: validFile.path);
        await seedArtwork(
          id: 'uuid-url',
          sourcePath: 'https://nav.example.com/rest/getCoverArt.view?id=1',
        );
        await seedArtwork(id: 'uuid-missing', sourcePath: missingPath);
        await seedArtwork(id: 'uuid-empty', sourcePath: emptyFile.path);

        await linkTrackFrontArt('t_local', 'art_3_t_local');
        await linkTrackFrontArt('t_url', 'uuid-url');
        await linkTrackFrontArt('t_missing', 'uuid-missing');
        await linkTrackFrontArt('t_empty', 'uuid-empty');

        final trackTagRepo = TrackTagRepositoryImpl(db);
        final libraryRepo = LibraryRepositoryImpl(
          db,
          _MockArtworkThumbnailService(),
          trackTagRepo,
          _MockMoodPlaylistService(),
        );
        final remoteRepo = RemoteRepositoryImpl(
          db,
          _MockFlutterSecureStorage(),
          libraryRepo,
          trackTagRepo,
          _MockDownloadKeepAliveService(),
          _MockBackgroundHttpDownloader(),
        );

        expect(await remoteRepo.hasValidLocalFrontArtwork('t_local'), isTrue);
        expect(await remoteRepo.hasValidLocalFrontArtwork('t_url'), isFalse);
        expect(
          await remoteRepo.hasValidLocalFrontArtwork('t_missing'),
          isFalse,
        );
        expect(await remoteRepo.hasValidLocalFrontArtwork('t_empty'), isFalse);
        expect(await remoteRepo.hasValidLocalFrontArtwork('t_none'), isFalse);
      },
    );
  });

  group('AppDatabase.healSplitAlbumArtworks', () {
    test(
      'unifies albums split between one art_3 cover and one pre-probe cover',
      () async {
        const artistId = 'artist-bm';
        const album1 = 'album-babymetal';
        const album2 = 'album-american-idiot';
        await seedArtistAndAlbum(
          artistId: artistId,
          albumId: album1,
          albumTitle: 'BABYMETAL',
        );
        await seedArtistAndAlbum(
          artistId: artistId,
          albumId: album2,
          albumTitle: 'American Idiot',
        );

        // Album 1: album_artworks already points to art_3_b2, 1 track has art_3_b2, 2 have uuid-bm
        await seedTrack(
          id: 'b1',
          albumId: album1,
          artistId: artistId,
          title: 'T1',
        );
        await seedTrack(
          id: 'b2',
          albumId: album1,
          artistId: artistId,
          title: 'T2',
        );
        await seedTrack(
          id: 'b3',
          albumId: album1,
          artistId: artistId,
          title: 'T3',
        );
        await seedArtwork(id: 'uuid-bm', sourcePath: '/arts/bm_server.jpg');
        await seedArtwork(id: 'art_3_b2', sourcePath: '/arts/bm_embedded.jpg');
        await linkTrackFrontArt('b1', 'uuid-bm');
        await linkTrackFrontArt('b2', 'art_3_b2');
        await linkTrackFrontArt('b3', 'uuid-bm');
        await linkAlbumArt(album1, 'art_3_b2');

        // Album 2: album_artworks still points to uuid-ai, 1 track has art_3_a1, 1 has uuid-ai
        await seedTrack(
          id: 'a1',
          albumId: album2,
          artistId: artistId,
          title: 'A1',
        );
        await seedTrack(
          id: 'a2',
          albumId: album2,
          artistId: artistId,
          title: 'A2',
        );
        await seedArtwork(id: 'uuid-ai', sourcePath: '/arts/ai_server.jpg');
        await seedArtwork(id: 'art_3_a1', sourcePath: '/arts/ai_embedded.jpg');
        await linkTrackFrontArt('a1', 'art_3_a1');
        await linkTrackFrontArt('a2', 'uuid-ai');
        await linkAlbumArt(album2, 'uuid-ai');

        await db.healSplitAlbumArtworks();

        // Album 1 unified on art_3_b2
        expect((await db.getTrackArtwork('b1'))?.id, equals('art_3_b2'));
        expect((await db.getTrackArtwork('b2'))?.id, equals('art_3_b2'));
        expect((await db.getTrackArtwork('b3'))?.id, equals('art_3_b2'));
        final album1Art = await (db.select(
          db.albumArtworks,
        )..where((a) => a.albumId.equals(album1))).getSingle();
        expect(album1Art.artworkId, equals('art_3_b2'));

        // Album 2 unified on art_3_a1 (including album_artworks)
        expect((await db.getTrackArtwork('a1'))?.id, equals('art_3_a1'));
        expect((await db.getTrackArtwork('a2'))?.id, equals('art_3_a1'));
        final album2Art = await (db.select(
          db.albumArtworks,
        )..where((a) => a.albumId.equals(album2))).getSingle();
        expect(album2Art.artworkId, equals('art_3_a1'));

        // Calling again is a no-op
        await db.healSplitAlbumArtworks();
        expect((await db.getTrackArtwork('b1'))?.id, equals('art_3_b2'));
      },
    );

    test(
      'does not alter albums with genuinely distinct multi-track or multi-disc covers',
      () async {
        const artistId = 'artist-x';
        const multiUuidAlbum = 'album-compilation';
        const multiDiscProbedAlbum = 'album-blast-tyrant';
        await seedArtistAndAlbum(
          artistId: artistId,
          albumId: multiUuidAlbum,
          albumTitle: 'Compilation',
        );
        await seedArtistAndAlbum(
          artistId: artistId,
          albumId: multiDiscProbedAlbum,
          albumTitle: 'Blast Tyrant',
        );

        // Two distinct non-art_3 covers
        await seedTrack(
          id: 'c1',
          albumId: multiUuidAlbum,
          artistId: artistId,
          title: 'C1',
        );
        await seedTrack(
          id: 'c2',
          albumId: multiUuidAlbum,
          artistId: artistId,
          title: 'C2',
        );
        await seedArtwork(id: 'uuid-1', sourcePath: '/arts/comp1.jpg');
        await seedArtwork(id: 'uuid-2', sourcePath: '/arts/comp2.jpg');
        await linkTrackFrontArt('c1', 'uuid-1');
        await linkTrackFrontArt('c2', 'uuid-2');

        // Two distinct art_3 covers + one pre-probe cover
        await seedTrack(
          id: 'd1',
          albumId: multiDiscProbedAlbum,
          artistId: artistId,
          title: 'D1',
        );
        await seedTrack(
          id: 'd2',
          albumId: multiDiscProbedAlbum,
          artistId: artistId,
          title: 'D2',
        );
        await seedTrack(
          id: 'd3',
          albumId: multiDiscProbedAlbum,
          artistId: artistId,
          title: 'D3',
        );
        await seedArtwork(id: 'art_3_d1', sourcePath: '/arts/disc1.jpg');
        await seedArtwork(id: 'art_3_d2', sourcePath: '/arts/disc2.jpg');
        await seedArtwork(id: 'uuid-orig', sourcePath: '/arts/orig.jpg');
        await linkTrackFrontArt('d1', 'art_3_d1');
        await linkTrackFrontArt('d2', 'art_3_d2');
        await linkTrackFrontArt('d3', 'uuid-orig');

        await db.healSplitAlbumArtworks();

        expect((await db.getTrackArtwork('c1'))?.id, equals('uuid-1'));
        expect((await db.getTrackArtwork('c2'))?.id, equals('uuid-2'));
        expect((await db.getTrackArtwork('d1'))?.id, equals('art_3_d1'));
        expect((await db.getTrackArtwork('d2'))?.id, equals('art_3_d2'));
        expect((await db.getTrackArtwork('d3'))?.id, equals('uuid-orig'));
      },
    );
  });
}
