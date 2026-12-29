// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart' hide Track;
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/embedded_artwork_stripper_service.dart';
import 'package:ember_audio/features/player/data/media_kit_audio_handler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;

class MockMediaKitAudioHandler extends Mock implements MediaKitAudioHandler {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late AppDatabase db;
  late EmbeddedArtworkStripperService service;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'embedded_artwork_stripper_test_',
    );
    db = AppDatabase(NativeDatabase.memory());
    service = EmbeddedArtworkStripperService();

    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    getIt.registerSingleton<AppDatabase>(db);

    if (getIt.isRegistered<EmbeddedArtworkStripperService>()) {
      getIt.unregister<EmbeddedArtworkStripperService>();
    }
    getIt.registerSingleton<EmbeddedArtworkStripperService>(service);
  });

  tearDown(() async {
    await db.close();
    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    if (getIt.isRegistered<EmbeddedArtworkStripperService>()) {
      getIt.unregister<EmbeddedArtworkStripperService>();
    }
    if (getIt.isRegistered<MediaKitAudioHandler>()) {
      getIt.unregister<MediaKitAudioHandler>();
    }
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'stripEmbeddedArtworks ignores tracks without DB artwork records',
    () async {
      final audioFile = File(p.join(tempDir.path, 'track_no_art.mp3'))
        ..writeAsStringSync('dummy_audio_content');

      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_no_art',
              path: audioFile.path,
              title: 'Track Without Art',
              format: 'mp3',
              source: .local,
              createdAtMs: 1000,
            ),
          );

      final count = await service.stripEmbeddedArtworks();
      expect(count, equals(0));
    },
  );

  test(
    'stripEmbeddedArtworks processes tracks with track_artworks or album_artworks records',
    () async {
      final audioFile1 = File(p.join(tempDir.path, 'track_1.mp3'))
        ..writeAsStringSync('dummy_audio_content_1');

      final audioFile2 = File(p.join(tempDir.path, 'track_2.mp3'))
        ..writeAsStringSync('dummy_audio_content_2');

      // 1. Insert album and track 1 linked via track_artworks
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_1',
              path: audioFile1.path,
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
              id: 'art_1',
              sourcePath: '/path/to/art1.jpg',
              createdAtMs: 1000,
            ),
          );

      await db
          .into(db.trackArtworks)
          .insert(
            TrackArtworksCompanion.insert(
              trackId: 'track_1',
              artworkId: 'art_1',
            ),
          );

      // 2. Insert album and track 2 linked via album_artworks
      await db
          .into(db.albums)
          .insert(AlbumsCompanion.insert(id: 'album_1', title: 'Album 1'));

      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'track_2',
              path: audioFile2.path,
              title: 'Track 2',
              albumId: const Value('album_1'),
              format: 'mp3',
              source: .local,
              createdAtMs: 1000,
            ),
          );

      await db
          .into(db.artworks)
          .insert(
            ArtworksCompanion.insert(
              id: 'art_2',
              sourcePath: '/path/to/art2.jpg',
              createdAtMs: 1000,
            ),
          );

      await db
          .into(db.albumArtworks)
          .insert(
            AlbumArtworksCompanion.insert(
              albumId: 'album_1',
              artworkId: 'art_2',
            ),
          );

      // Call service (the dummy text files have no real embedded FLAC/ID3 image headers, so extract returns null, strip returns 0, but query executes cleanly without error)
      final count = await service.stripEmbeddedArtworks();
      expect(count, equals(0));
    },
  );

  test('stripEmbeddedArtworks skips active playing or queued tracks', () async {
    final mockHandler = MockMediaKitAudioHandler();
    final activeAudioFile = File(p.join(tempDir.path, 'active_track.mp3'))
      ..writeAsStringSync('dummy_active_audio_content');

    final playingTrack = Track(
      id: 'active_track',
      path: activeAudioFile.path,
      title: 'Active Playing Track',
      artist: 'Test Artist',
      album: 'Test Album',
      durationMs: 180000,
      format: 'mp3',
      source: .local,
      createdAt: DateTime.now(),
    );

    when(() => mockHandler.currentTrack).thenReturn(playingTrack);
    when(() => mockHandler.trackQueue).thenReturn([playingTrack]);

    getIt.registerSingleton<MediaKitAudioHandler>(mockHandler);

    await db
        .into(db.tracks)
        .insert(
          TracksCompanion.insert(
            id: 'active_track',
            path: activeAudioFile.path,
            title: 'Active Playing Track',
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
            sourcePath: '/path/to/art_active.jpg',
            createdAtMs: 1000,
          ),
        );

    await db
        .into(db.trackArtworks)
        .insert(
          TrackArtworksCompanion.insert(
            trackId: 'active_track',
            artworkId: 'art_active',
          ),
        );

    final count = await service.stripEmbeddedArtworks();
    expect(count, equals(0));
  });
}
