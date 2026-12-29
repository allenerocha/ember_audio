// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late AppDatabase db;
  late ArtworkThumbnailService service;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('artwork_cleanup_test_');

    // Mock path_provider method channel
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          if (methodCall.method == 'getApplicationDocumentsDirectory') {
            return tempDir.path;
          }
          return null;
        });

    db = AppDatabase(NativeDatabase.memory());
    service = ArtworkThumbnailService();

    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    getIt.registerSingleton<AppDatabase>(db);

    if (getIt.isRegistered<ArtworkThumbnailService>()) {
      getIt.unregister<ArtworkThumbnailService>();
    }
    getIt.registerSingleton<ArtworkThumbnailService>(service);
  });

  tearDown(() async {
    await db.close();
    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    if (getIt.isRegistered<ArtworkThumbnailService>()) {
      getIt.unregister<ArtworkThumbnailService>();
    }
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'cleanUnusedArtworkFiles deletes orphaned DB artwork records and unreferenced files',
    () async {
      final libraryDir = Directory(p.join(tempDir.path, 'library'))
        ..createSync();
      final artsDir = Directory(p.join(tempDir.path, 'arts'))..createSync();
      final thumbDir = Directory(p.join(tempDir.path, 'thumbnails'))
        ..createSync();
      final playlistsDir = Directory(p.join(tempDir.path, 'playlists'))
        ..createSync();

      // Active track residing in library directory & its artwork
      final trackAudioFile = File(p.join(libraryDir.path, 'track_2.mp3'))
        ..writeAsStringSync('audio_bytes');
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_2',
              path: trackAudioFile.path,
              title: 'Track 2',
              format: 'mp3',
              source: .local,
              createdAtMs: 1000,
            ),
          );

      // Active track & artwork
      final activeArtFile = File(p.join(artsDir.path, 'active_art.jpg'))
        ..writeAsStringSync('active_bytes');
      final activeThumbFile = File(p.join(thumbDir.path, 'active_art_128.jpg'))
        ..writeAsStringSync('active_thumb_bytes');

      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_1',
              path: '/music/track_1.mp3',
              title: 'Track 1',
              format: 'mp3',
              source: .local,
              createdAtMs: 1000,
            ),
          );

      await db
          .into(db.artworks)
          .insert(
            ArtworksCompanion.insert(
              id: 'art_active',
              sourcePath: activeArtFile.path,
              smallPath: Value(activeThumbFile.path),
              createdAtMs: 1000,
            ),
          );

      await db
          .into(db.trackArtworks)
          .insert(
            TrackArtworksCompanion.insert(
              trackId: 'track_1',
              artworkId: 'art_active',
            ),
          );

      // Orphaned artwork in DB (no references in trackArtworks/albumArtworks/artistArtworks/playlistArtworks)
      final orphanArtFile = File(p.join(artsDir.path, 'orphan_art.jpg'))
        ..writeAsStringSync('orphan_bytes');
      final orphanThumbFile = File(p.join(thumbDir.path, 'orphan_art_128.jpg'))
        ..writeAsStringSync('orphan_thumb_bytes');

      await db
          .into(db.artworks)
          .insert(
            ArtworksCompanion.insert(
              id: 'art_orphan',
              sourcePath: orphanArtFile.path,
              smallPath: Value(orphanThumbFile.path),
              createdAtMs: 1000,
            ),
          );

      // Completely unreferenced file on disk (not in DB at all)
      final staleUnreferencedFile = File(
        p.join(playlistsDir.path, 'old_deleted_playlist.jpg'),
      )..writeAsStringSync('stale_bytes');

      expect(trackAudioFile.existsSync(), isTrue);
      expect(activeArtFile.existsSync(), isTrue);
      expect(activeThumbFile.existsSync(), isTrue);
      expect(orphanArtFile.existsSync(), isTrue);
      expect(orphanThumbFile.existsSync(), isTrue);
      expect(staleUnreferencedFile.existsSync(), isTrue);

      final deletedCount = await service.cleanUnusedArtworkFiles();

      expect(
        deletedCount,
        equals(3),
      ); // orphanArtFile, orphanThumbFile, staleUnreferencedFile

      // Audio track file in library dir must remain intact
      expect(trackAudioFile.existsSync(), isTrue);

      // Active artwork files must remain
      expect(activeArtFile.existsSync(), isTrue);
      expect(activeThumbFile.existsSync(), isTrue);

      // Unused files must be deleted
      expect(orphanArtFile.existsSync(), isFalse);
      expect(orphanThumbFile.existsSync(), isFalse);
      expect(staleUnreferencedFile.existsSync(), isFalse);

      // Orphaned DB record must be deleted
      final orphanDbRecord = await (db.select(
        db.artworks,
      )..where((a) => a.id.equals('art_orphan'))).getSingleOrNull();
      expect(orphanDbRecord, isNull);

      // Active DB record must remain
      final activeDbRecord = await (db.select(
        db.artworks,
      )..where((a) => a.id.equals('art_active'))).getSingleOrNull();
      expect(activeDbRecord, isNotNull);
    },
  );

  test(
    'cleanUnusedArtworkFiles cleans up artworks, empty albums, and empty artists when tracks are removed',
    () async {
      final artsDir = Directory(p.join(tempDir.path, 'arts'))..createSync();
      final thumbDir = Directory(p.join(tempDir.path, 'thumbnails'))
        ..createSync();
      final artistsDir = Directory(p.join(tempDir.path, 'artists'))
        ..createSync();

      // 1. Create an artist with 0 tracks & artist photo
      final artistPhotoFile = File(p.join(artistsDir.path, 'Old_Artist.jpg'))
        ..writeAsStringSync('artist_photo');
      final artistArtFile = File(p.join(artsDir.path, 'artist_cover.jpg'))
        ..writeAsStringSync('artist_cover_bytes');
      await db
          .into(db.artists)
          .insert(
            ArtistsCompanion.insert(id: 'artist_empty', name: 'Old Artist'),
          );
      await db
          .into(db.artworks)
          .insert(
            ArtworksCompanion.insert(
              id: 'art_artist_empty',
              sourcePath: artistArtFile.path,
              createdAtMs: 1000,
            ),
          );
      await db
          .into(db.artistArtworks)
          .insert(
            ArtistArtworksCompanion.insert(
              artistId: 'artist_empty',
              artworkId: 'art_artist_empty',
            ),
          );

      // 2. Create an album with 0 tracks & album cover
      final albumArtFile = File(p.join(artsDir.path, 'album_cover.jpg'))
        ..writeAsStringSync('album_cover_bytes');
      final albumThumbFile = File(p.join(thumbDir.path, 'album_cover_128.jpg'))
        ..writeAsStringSync('album_thumb_bytes');
      await db
          .into(db.albums)
          .insert(
            AlbumsCompanion.insert(id: 'album_empty', title: 'Old Album'),
          );
      await db
          .into(db.artworks)
          .insert(
            ArtworksCompanion.insert(
              id: 'art_album_empty',
              sourcePath: albumArtFile.path,
              smallPath: Value(albumThumbFile.path),
              createdAtMs: 1000,
            ),
          );
      await db
          .into(db.albumArtworks)
          .insert(
            AlbumArtworksCompanion.insert(
              albumId: 'album_empty',
              artworkId: 'art_album_empty',
            ),
          );

      // 3. Create stale track artwork for a non-existent track
      final staleTrackArtFile = File(p.join(artsDir.path, 'deleted_track.jpg'))
        ..writeAsStringSync('deleted_track_bytes');
      await db
          .into(db.artworks)
          .insert(
            ArtworksCompanion.insert(
              id: 'art_deleted_track',
              sourcePath: staleTrackArtFile.path,
              createdAtMs: 1000,
            ),
          );
      await db
          .into(db.trackArtworks)
          .insert(
            TrackArtworksCompanion.insert(
              trackId: 'non_existent_track',
              artworkId: 'art_deleted_track',
            ),
          );

      expect(artistPhotoFile.existsSync(), isTrue);
      expect(artistArtFile.existsSync(), isTrue);
      expect(albumArtFile.existsSync(), isTrue);
      expect(albumThumbFile.existsSync(), isTrue);
      expect(staleTrackArtFile.existsSync(), isTrue);

      final deletedCount = await service.cleanUnusedArtworkFiles();

      expect(deletedCount, equals(5));

      expect(artistPhotoFile.existsSync(), isFalse);
      expect(artistArtFile.existsSync(), isFalse);
      expect(albumArtFile.existsSync(), isFalse);
      expect(albumThumbFile.existsSync(), isFalse);
      expect(staleTrackArtFile.existsSync(), isFalse);

      // Empty albums and artists should be removed from database
      final emptyAlbum = await (db.select(
        db.albums,
      )..where((a) => a.id.equals('album_empty'))).getSingleOrNull();
      expect(emptyAlbum, isNull);

      final emptyArtist = await (db.select(
        db.artists,
      )..where((a) => a.id.equals('artist_empty'))).getSingleOrNull();
      expect(emptyArtist, isNull);

      // DB Artworks should be removed
      final emptyAlbumArt = await (db.select(
        db.artworks,
      )..where((a) => a.id.equals('art_album_empty'))).getSingleOrNull();
      expect(emptyAlbumArt, isNull);
    },
  );

  test(
    'cleanUnusedArtworkFiles throttles consecutive runs unless force is true',
    () async {
      final artsDir = Directory(p.join(tempDir.path, 'arts'))..createSync();
      final orphanArtFile = File(p.join(artsDir.path, 'orphan.jpg'))
        ..writeAsStringSync('orphan');

      await db
          .into(db.artworks)
          .insert(
            ArtworksCompanion.insert(
              id: 'art_orphan',
              sourcePath: orphanArtFile.path,
              createdAtMs: 1000,
            ),
          );

      // First call cleans the file
      final count1 = await service.cleanUnusedArtworkFiles();
      expect(count1, equals(1));
      expect(orphanArtFile.existsSync(), isFalse);

      // Create another unreferenced file immediately
      final orphanArtFile2 = File(p.join(artsDir.path, 'orphan2.jpg'))
        ..writeAsStringSync('orphan2');
      await db
          .into(db.artworks)
          .insert(
            ArtworksCompanion.insert(
              id: 'art_orphan2',
              sourcePath: orphanArtFile2.path,
              createdAtMs: 1000,
            ),
          );

      // Second call without force within 24h is throttled and returns 0
      final count2 = await service.cleanUnusedArtworkFiles(force: false);
      expect(count2, equals(0));
      expect(orphanArtFile2.existsSync(), isTrue);

      // Third call with force: true runs cleanup
      final count3 = await service.cleanUnusedArtworkFiles(force: true);
      expect(count3, equals(1));
      expect(orphanArtFile2.existsSync(), isFalse);
    },
  );

  test(
    'cleanUnusedArtworkFiles preserves artist_artworks for artists only linked via album_artists or track_artists',
    () async {
      final artsDir = Directory(p.join(tempDir.path, 'arts'))..createSync();

      // 1. Create a track with a primary artist
      await db
          .into(db.artists)
          .insert(
            ArtistsCompanion.insert(
              id: 'artist_primary',
              name: 'Primary Artist',
            ),
          );
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_1',
              title: 'Collab Track',
              path: '/dummy/path/track1.flac',
              format: 'flac',
              source: TrackSource.local,
              createdAtMs: 1000,
              artistId: const Value('artist_primary'),
            ),
          );

      // 2. Create a featured/co-album artist linked only via album_artists / track_artists
      await db
          .into(db.artists)
          .insert(
            ArtistsCompanion.insert(
              id: 'artist_feature',
              name: 'Feature Artist',
            ),
          );
      await db
          .into(db.trackArtists)
          .insert(
            TrackArtistsCompanion.insert(
              trackId: 'track_1',
              artistId: 'artist_feature',
            ),
          );

      // 3. Associate dedicated artist artwork with the featured artist
      final featureArtistArtFile = File(
        p.join(artsDir.path, 'feature_artist_art.jpg'),
      )..writeAsStringSync('feature_art');
      await db
          .into(db.artworks)
          .insert(
            ArtworksCompanion.insert(
              id: 'art_feature_artist',
              sourcePath: featureArtistArtFile.path,
              createdAtMs: 1000,
            ),
          );
      await db
          .into(db.artistArtworks)
          .insert(
            ArtistArtworksCompanion.insert(
              artistId: 'artist_feature',
              artworkId: 'art_feature_artist',
              primary: const Value(true),
            ),
          );

      // Run cleanup
      await service.cleanUnusedArtworkFiles(force: true);

      // Verify artist artwork for featured artist was NOT deleted
      final preservedArtwork = await (db.select(
        db.artistArtworks,
      )..where((aa) => aa.artistId.equals('artist_feature'))).getSingleOrNull();
      expect(preservedArtwork, isNotNull);
      expect(preservedArtwork?.artworkId, equals('art_feature_artist'));
      expect(featureArtistArtFile.existsSync(), isTrue);
    },
  );

  test(
    'cleanUnusedArtworkFiles heals stale primary artist artwork when newer dedicated photo exists',
    () async {
      final artsDir = Directory(p.join(tempDir.path, 'arts'))..createSync();

      // 1. Create artist and an older track artwork falsely marked primary
      await db
          .into(db.artists)
          .insert(
            ArtistsCompanion.insert(id: 'artist_courtney', name: 'Courtney'),
          );
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_courtney',
              title: 'Song',
              path: '/dummy/courtney.flac',
              format: 'flac',
              source: TrackSource.local,
              createdAtMs: 1000,
              artistId: const Value('artist_courtney'),
            ),
          );
      final oldTrackArt = File(p.join(artsDir.path, 'old_track.jpg'))
        ..writeAsStringSync('old_track');
      await db
          .into(db.artworks)
          .insert(
            ArtworksCompanion.insert(
              id: 'art_old_track',
              sourcePath: oldTrackArt.path,
              createdAtMs: 1000,
            ),
          );
      await db
          .into(db.artistArtworks)
          .insert(
            ArtistArtworksCompanion.insert(
              artistId: 'artist_courtney',
              artworkId: 'art_old_track',
              primary: const Value(true),
            ),
          );

      // 2. Add newer dedicated artist artwork marked as non-primary
      final newServerArt = File(p.join(artsDir.path, 'new_server.jpg'))
        ..writeAsStringSync('new_server');
      await db
          .into(db.artworks)
          .insert(
            ArtworksCompanion.insert(
              id: 'art_new_server',
              sourcePath: newServerArt.path,
              createdAtMs: 2000,
            ),
          );
      await db
          .into(db.artistArtworks)
          .insert(
            ArtistArtworksCompanion.insert(
              artistId: 'artist_courtney',
              artworkId: 'art_new_server',
              primary: const Value(false),
            ),
          );

      // Run cleanup / healing
      await service.cleanUnusedArtworkFiles(force: true);

      // Verify newer dedicated artwork became primary
      final newArtLink =
          await (db.select(db.artistArtworks)..where(
                (aa) =>
                    aa.artistId.equals('artist_courtney') &
                    aa.artworkId.equals('art_new_server'),
              ))
              .getSingle();
      final oldArtLink =
          await (db.select(db.artistArtworks)..where(
                (aa) =>
                    aa.artistId.equals('artist_courtney') &
                    aa.artworkId.equals('art_old_track'),
              ))
              .getSingle();

      expect(newArtLink.primary, isTrue);
      expect(oldArtLink.primary, isFalse);
    },
  );
}
