// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart' hide Track;
import 'package:ember_audio/core/database/library_fts.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:ember_audio/features/library/data/repositories/library_repository_impl.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/playlists/data/mood_playlist_service.dart';
import 'package:ember_audio/features/player/data/playback_audio_analyzer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockArtworkThumbnailService extends Mock
    implements ArtworkThumbnailService {}

class MockTrackTagRepository extends Mock implements TrackTagRepository {}

class MockMoodPlaylistService extends Mock implements MoodPlaylistService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late LibraryRepositoryImpl repository;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('library_perf_test_');

    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          if (methodCall.method == 'getApplicationDocumentsDirectory') {
            return tempDir.path;
          }
          return null;
        });

    db = AppDatabase(NativeDatabase.memory());
    repository = LibraryRepositoryImpl(
      db,
      MockArtworkThumbnailService(),
      MockTrackTagRepository(),
      MockMoodPlaylistService(),
    );

    if (getIt.isRegistered<AppDatabase>()) {
      getIt.unregister<AppDatabase>();
    }
    getIt.registerSingleton<AppDatabase>(db);

    await db
        .into(db.artists)
        .insert(ArtistsCompanion.insert(id: 'artist_1', name: 'Alpha Artist'));
    await db
        .into(db.albums)
        .insert(
          AlbumsCompanion.insert(
            id: 'album_1',
            title: 'Beta Album',
            artistId: const Value('artist_1'),
          ),
        );
    await db
        .into(db.tracks)
        .insert(
          TracksCompanion.insert(
            id: 'track_1',
            path: '${tempDir.path}/track_1.flac',
            title: 'Gamma Song',
            format: 'flac',
            source: TrackSource.local,
            createdAtMs: DateTime.now().millisecondsSinceEpoch,
            artistId: const Value('artist_1'),
            albumId: const Value('album_1'),
            durationMs: const Value(180000),
            trackNumber: const Value(1),
            discNumber: const Value(1),
          ),
        );
    await db
        .into(db.tracks)
        .insert(
          TracksCompanion.insert(
            id: 'track_2',
            path: '${tempDir.path}/track_2.flac',
            title: 'Delta Song',
            format: 'flac',
            source: TrackSource.local,
            createdAtMs: DateTime.now().millisecondsSinceEpoch,
            artistId: const Value('artist_1'),
            albumId: const Value('album_1'),
            durationMs: const Value(200000),
            trackNumber: const Value(2),
            discNumber: const Value(1),
          ),
        );
    await File('${tempDir.path}/track_1.flac').writeAsBytes(const [0]);
    await File('${tempDir.path}/track_2.flac').writeAsBytes(const [0]);
    await db.rebuildLibraryFts();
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

  test(
    'getTrackById returns scoped track without requiring full library scan',
    () async {
      final result = await repository.getTrackById('track_1');
      expect(result.isSuccess, isTrue);
      final track = result.dataOrThrow;
      expect(track.title, 'Gamma Song');
      expect(track.artist, 'Alpha Artist');
      expect(track.album, 'Beta Album');
    },
  );

  test('getTracksByIds preserves order and skips missing ids', () async {
    final result = await repository.getTracksByIds([
      'track_2',
      'missing',
      'track_1',
    ]);
    expect(result.isSuccess, isTrue);
    final tracks = result.dataOrThrow;
    expect(tracks.map((t) => t.id), ['track_2', 'track_1']);
  });

  test('getTracksForAlbum returns only matching album tracks', () async {
    final result = await repository.getTracksForAlbum(
      'Alpha Artist',
      'Beta Album',
    );
    expect(result.isSuccess, isTrue);
    final tracks = result.dataOrThrow;
    expect(tracks.length, 2);
    expect(tracks.map((t) => t.id).toSet(), {'track_1', 'track_2'});
  });

  test('watchTrackOverviewsForAlbum emits overview rows', () async {
    final overviews = await repository
        .watchTrackOverviewsForAlbum('Alpha Artist', 'Beta Album')
        .first;
    expect(overviews.length, 2);
    expect(overviews.first.album, 'Beta Album');
    expect(overviews.first.artist, 'Alpha Artist');
  });

  test('searchLibrary finds tracks artists and albums via FTS', () async {
    final byTitle = await repository.searchLibrary('Gamma');
    expect(byTitle.tracks.any((t) => t.id == 'track_1'), isTrue);

    final byArtist = await repository.searchLibrary('Alpha');
    expect(byArtist.artists.isNotEmpty || byArtist.tracks.isNotEmpty, isTrue);

    final byAlbum = await repository.searchLibrary('Beta');
    expect(byAlbum.albums.isNotEmpty || byAlbum.tracks.isNotEmpty, isTrue);
  });

  test('trashTracks removes track from FTS results', () async {
    await repository.trashTracks(['track_1']);
    final results = await repository.searchLibrary('Gamma');
    expect(results.tracks.any((t) => t.id == 'track_1'), isFalse);
  });

  test(
    'PlaybackAudioAnalyzer falls back cleanly on invalid WAV data',
    () async {
      final analyzer = PlaybackAudioAnalyzer();
      final file = File('${tempDir.path}/viz.wav');
      await file.writeAsBytes(Uint8List(64));

      await analyzer.prepare(file.path);

      expect(analyzer.isReady, isFalse);
      final bands = analyzer.spectrumAt(Duration.zero);
      expect(bands, isNotEmpty);
      analyzer.clear();
    },
  );

  test(
    'artist album and track CTE queries resolve by UUID and case-insensitive name',
    () async {
      final albumsById = (await repository.getAlbumOverviewsForArtist(
        'artist_1',
      )).dataOrThrow;
      expect(albumsById.length, 1);
      expect(albumsById.first.title, 'Beta Album');
      expect(albumsById.first.trackCount, 2);

      final albumsByName = (await repository.getAlbumOverviewsForArtist(
        'alpha artist',
      )).dataOrThrow;
      expect(albumsByName.length, 1);
      expect(albumsByName.first.title, 'Beta Album');

      final tracksById = (await repository.getTracksForArtist(
        'artist_1',
      )).dataOrThrow;
      expect(tracksById.length, 2);

      final appearsOnById =
          (await repository.getAppearsOnAlbumOverviewsForArtist(
            'artist_1',
          )).dataOrThrow;
      expect(appearsOnById, isEmpty);
    },
  );

  test(
    'searchLibrary with titleOnly matches only entity names/titles, not subtitles',
    () async {
      await db
          .into(db.artists)
          .insert(ArtistsCompanion.insert(id: 'art_bm', name: 'BABYMETAL'));
      await db
          .into(db.albums)
          .insert(
            AlbumsCompanion.insert(
              id: 'alb_bm_1',
              title: 'BABYMETAL',
              artistId: const Value('art_bm'),
            ),
          );
      await db
          .into(db.albums)
          .insert(
            AlbumsCompanion.insert(
              id: 'alb_bm_2',
              title: 'METAL RESISTANCE',
              artistId: const Value('art_bm'),
            ),
          );
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'tr_bm_1',
              path: '${tempDir.path}/gimme.flac',
              title: 'Gimme Chocolate!!',
              format: 'flac',
              source: TrackSource.local,
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
              artistId: const Value('art_bm'),
              albumId: const Value('alb_bm_1'),
            ),
          );
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'tr_bm_2',
              path: '${tempDir.path}/karate.flac',
              title: 'KARATE',
              format: 'flac',
              source: TrackSource.local,
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
              artistId: const Value('art_bm'),
              albumId: const Value('alb_bm_2'),
            ),
          );
      await File('${tempDir.path}/gimme.flac').writeAsBytes(const [0]);
      await File('${tempDir.path}/karate.flac').writeAsBytes(const [0]);
      await db.rebuildLibraryFts();

      final titleOnly = await repository.searchLibrary(
        'babymetal',
        titleOnly: true,
      );
      expect(titleOnly.artists.map((a) => a.name).toList(), ['BABYMETAL']);
      expect(titleOnly.albums.map((a) => a.title).toList(), ['BABYMETAL']);
      expect(titleOnly.tracks, isEmpty);

      final fullSearch = await repository.searchLibrary('babymetal');
      expect(fullSearch.tracks.length, 2);
      expect(fullSearch.albums.length, 2);
    },
  );

  test(
    'searchLibrary deduplicates duplicate FTS album entries and same-title albums',
    () async {
      await db
          .into(db.artists)
          .insert(ArtistsCompanion.insert(id: 'art_bm', name: 'BABYMETAL'));
      await db
          .into(db.albums)
          .insert(
            AlbumsCompanion.insert(
              id: 'alb_mr_1',
              title: 'METAL RESISTANCE',
              artistId: const Value('art_bm'),
            ),
          );
      await db
          .into(db.albums)
          .insert(
            AlbumsCompanion.insert(
              id: 'alb_mr_2',
              title: 'METAL RESISTANCE',
              artistId: const Value('art_bm'),
            ),
          );
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'tr_mr_1',
              path: '${tempDir.path}/mr1.flac',
              title: 'Road of Resistance',
              format: 'flac',
              source: TrackSource.local,
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
              artistId: const Value('art_bm'),
              albumId: const Value('alb_mr_1'),
            ),
          );
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'tr_mr_2',
              path: '${tempDir.path}/mr2.flac',
              title: 'KARATE',
              format: 'flac',
              source: TrackSource.local,
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
              artistId: const Value('art_bm'),
              albumId: const Value('alb_mr_2'),
            ),
          );
      await File('${tempDir.path}/mr1.flac').writeAsBytes(const [0]);
      await File('${tempDir.path}/mr2.flac').writeAsBytes(const [0]);
      await db.rebuildLibraryFts();
      await db.customStatement(
        'INSERT INTO library_fts(entity_type, entity_id, title, subtitle) '
        'VALUES (?, ?, ?, ?)',
        ['album', 'alb_mr_1', 'METAL RESISTANCE', 'BABYMETAL'],
      );

      final results = await repository.searchLibrary(
        'metal resistance',
        titleOnly: true,
      );
      expect(results.albums.length, 1);
      expect(results.albums.first.title, 'METAL RESISTANCE');
      expect(results.albums.first.trackCount, 2);
    },
  );

  test(
    'searchLibrary and getTracksForAlbum keep same-title editions separate by year and MB Release ID',
    () async {
      await db
          .into(db.artists)
          .insert(
            ArtistsCompanion.insert(id: 'art_nin', name: 'Nine Inch Nails'),
          );
      await db
          .into(db.albums)
          .insert(
            AlbumsCompanion.insert(
              id: 'alb_wt_2005',
              title: 'With Teeth',
              artistId: const Value('art_nin'),
              year: const Value(2005),
              musicBrainzId: const Value('mb-wt-2005'),
            ),
          );
      await db
          .into(db.albums)
          .insert(
            AlbumsCompanion.insert(
              id: 'alb_wt_2019',
              title: 'With Teeth',
              artistId: const Value('art_nin'),
              year: const Value(2019),
              musicBrainzId: const Value('mb-wt-2019'),
            ),
          );
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'tr_wt_2005',
              path: '${tempDir.path}/wt2005.flac',
              title: 'The Hand That Feeds',
              format: 'flac',
              source: TrackSource.local,
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
              artistId: const Value('art_nin'),
              albumId: const Value('alb_wt_2005'),
            ),
          );
      await db
          .into(db.tracks)
          .insert(
            TracksCompanion.insert(
              id: 'tr_wt_2019',
              path: '${tempDir.path}/wt2019.flac',
              title: 'Home',
              format: 'flac',
              source: TrackSource.local,
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
              artistId: const Value('art_nin'),
              albumId: const Value('alb_wt_2019'),
            ),
          );
      await File('${tempDir.path}/wt2005.flac').writeAsBytes(const [0]);
      await File('${tempDir.path}/wt2019.flac').writeAsBytes(const [0]);
      await db.rebuildLibraryFts();

      final results = await repository.searchLibrary(
        'with teeth',
        titleOnly: true,
      );
      expect(results.albums.length, 2);
      expect(results.albums.map((a) => a.year).toSet(), {2005, 2019});

      final tracks2005 = (await repository.getTracksForAlbum(
        'Nine Inch Nails',
        'alb_wt_2005',
      )).dataOrThrow;
      final tracks2019 = (await repository.getTracksForAlbum(
        'Nine Inch Nails',
        'alb_wt_2019',
      )).dataOrThrow;
      expect(tracks2005.map((t) => t.id).toList(), ['tr_wt_2005']);
      expect(tracks2019.map((t) => t.id).toList(), ['tr_wt_2019']);
    },
  );
}
