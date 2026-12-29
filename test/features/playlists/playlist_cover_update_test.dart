// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/playlists/data/repositories/playlist_repository_impl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late PlaylistRepositoryImpl repository;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('playlist_cover_test_');

    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          if (methodCall.method == 'getApplicationDocumentsDirectory') {
            return tempDir.path;
          }
          return null;
        });

    db = AppDatabase(NativeDatabase.memory());
    repository = PlaylistRepositoryImpl(db);
  });

  tearDown(() async {
    await db.close();
    try {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    } catch (_) {}
  });

  test('createPlaylist copies cover and records artwork in database', () async {
    final coverSource = File(p.join(tempDir.path, 'source_cover.jpg'));
    await coverSource.writeAsBytes([1, 2, 3, 4]);

    final createResult = await repository.createPlaylist(
      'Test Playlist',
      coverFile: coverSource,
    );
    expect(createResult, isA<Success>());

    final playlist = (createResult as Success).dataOrThrow;
    final destCover = File(
      p.join(tempDir.path, 'playlists', '${playlist.id}.jpg'),
    );
    expect(destCover.existsSync(), isTrue);
    expect(await destCover.readAsBytes(), [1, 2, 3, 4]);

    final artwork = await (db.select(
      db.artworks,
    )..where((a) => a.id.equals('pl_cover_${playlist.id}'))).getSingleOrNull();
    expect(artwork, isNotNull);
    expect(artwork!.sourcePath, destCover.path);

    final plArtwork = await (db.select(
      db.playlistArtworks,
    )..where((pa) => pa.playlistId.equals(playlist.id))).getSingleOrNull();
    expect(plArtwork, isNotNull);
    expect(plArtwork!.artworkId, 'pl_cover_${playlist.id}');
  });

  test(
    'updatePlaylist updates cover file, updates database, and updates updatedAt',
    () async {
      final initialSource = File(p.join(tempDir.path, 'initial_cover.jpg'));
      await initialSource.writeAsBytes([1, 2, 3]);

      final createResult = await repository.createPlaylist(
        'My Playlist',
        coverFile: initialSource,
      );
      final playlist = (createResult as Success).dataOrThrow;
      final initialUpdatedAt = playlist.updatedAt;

      // Small delay to ensure timestamp advances
      await Future.delayed(const Duration(milliseconds: 10));

      final newCoverSource = File(p.join(tempDir.path, 'new_cover.jpg'));
      await newCoverSource.writeAsBytes([9, 8, 7, 6, 5]);

      final updateResult = await repository.updatePlaylist(
        playlist.id,
        name: 'My Playlist Renamed',
        coverFile: newCoverSource,
      );
      expect(updateResult, isA<Success>());

      final updated = (updateResult as Success).dataOrThrow;
      expect(updated.updatedAt.isAfter(initialUpdatedAt), isTrue);

      final destCover = File(
        p.join(tempDir.path, 'playlists', '${playlist.id}.jpg'),
      );
      expect(destCover.existsSync(), isTrue);
      expect(await destCover.readAsBytes(), [9, 8, 7, 6, 5]);
    },
  );

  test(
    'updatePlaylist removes cover and cleans up database artworks',
    () async {
      final coverSource = File(p.join(tempDir.path, 'source_cover.jpg'));
      await coverSource.writeAsBytes([1, 2, 3]);

      final createResult = await repository.createPlaylist(
        'To Remove Cover',
        coverFile: coverSource,
      );
      final playlist = (createResult as Success).dataOrThrow;
      final destCover = File(
        p.join(tempDir.path, 'playlists', '${playlist.id}.jpg'),
      );
      expect(destCover.existsSync(), isTrue);

      final updateResult = await repository.updatePlaylist(
        playlist.id,
        name: 'To Remove Cover',
        removeCover: true,
      );
      expect(updateResult, isA<Success>());
      expect(destCover.existsSync(), isFalse);

      final artwork =
          await (db.select(db.artworks)
                ..where((a) => a.id.equals('pl_cover_${playlist.id}')))
              .getSingleOrNull();
      expect(artwork, isNull);

      final plArtwork = await (db.select(
        db.playlistArtworks,
      )..where((pa) => pa.playlistId.equals(playlist.id))).getSingleOrNull();
      expect(plArtwork, isNull);
    },
  );

  test('deletePlaylist removes cover and background files from disk', () async {
    final coverSource = File(p.join(tempDir.path, 'cover_to_delete.jpg'));
    await coverSource.writeAsBytes([10, 20]);
    final bgSource = File(p.join(tempDir.path, 'bg_to_delete.jpg'));
    await bgSource.writeAsBytes([30, 40]);

    final createResult = await repository.createPlaylist(
      'Will Delete',
      coverFile: coverSource,
      bgFile: bgSource,
    );
    final playlist = (createResult as Success).dataOrThrow;
    final destCover = File(
      p.join(tempDir.path, 'playlists', '${playlist.id}.jpg'),
    );
    final destBg = File(
      p.join(tempDir.path, 'playlists', '${playlist.id}_bg.jpg'),
    );
    expect(destCover.existsSync(), isTrue);
    expect(destBg.existsSync(), isTrue);

    final deleteResult = await repository.deletePlaylist(playlist.id);
    expect(deleteResult, isA<Success>());
    expect(destCover.existsSync(), isFalse);
    expect(destBg.existsSync(), isFalse);
  });
}
