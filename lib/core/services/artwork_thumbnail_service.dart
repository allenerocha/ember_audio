// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/services/artwork_extractor.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:image/image.dart' as img;
import 'package:injectable/injectable.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Container for generated thumbnail file paths.
class ArtworkThumbnails {
  /// Path to 128x128 thumbnail.
  final String smallPath;

  /// Path to 512x512 thumbnail.
  final String mediumPath;

  /// Path to 2048x2048 high-res thumbnail.
  final String largePath;

  const ArtworkThumbnails({
    required this.smallPath,
    required this.mediumPath,
    required this.largePath,
  });
}

class _IsolateInput {
  final Uint8List bytes;
  final String smallPath;
  final String mediumPath;
  final String largePath;

  _IsolateInput({
    required this.bytes,
    required this.smallPath,
    required this.mediumPath,
    required this.largePath,
  });
}

/// Service for generating and deduplicating artwork thumbnails.
@LazySingleton()
class ArtworkThumbnailService {
  DateTime? _lastCleanupTime;
  bool _isCleaningUp = false;

  /// Generates or reuses small (128x128), medium (512x512), and large (2048x2048) artwork thumbnails for a given source artwork file path.
  Future<ArtworkThumbnails?> generateThumbnails(
    String? sourceArtworkPath,
  ) async {
    if (sourceArtworkPath == null || sourceArtworkPath.isEmpty) return null;
    final resolvedPath = AppPathResolver.resolve(sourceArtworkPath);
    final file = File(resolvedPath);
    if (!file.existsSync()) return null;

    try {
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) return null;

      final hash = sha256.convert(bytes).toString();
      final docs = await getApplicationDocumentsDirectory();
      final thumbDir = Directory(p.join(docs.path, 'thumbnails'));
      if (!thumbDir.existsSync()) {
        await thumbDir.create(recursive: true);
      }

      final smallPath = p.join(thumbDir.path, '${hash}_128.jpg');
      final mediumPath = p.join(thumbDir.path, '${hash}_512.jpg');
      final largePath = p.join(thumbDir.path, '${hash}_2048.jpg');

      final smallFile = File(smallPath);
      final mediumFile = File(mediumPath);
      final largeFile = File(largePath);

      if (smallFile.existsSync() &&
          mediumFile.existsSync() &&
          largeFile.existsSync()) {
        return ArtworkThumbnails(
          smallPath: smallPath,
          mediumPath: mediumPath,
          largePath: largePath,
        );
      }

      // Offload resizing to background isolate
      await Isolate.run(
        () => _resizeAndSave(
          _IsolateInput(
            bytes: bytes,
            smallPath: smallPath,
            mediumPath: mediumPath,
            largePath: largePath,
          ),
        ),
      );

      if (File(smallPath).existsSync() &&
          File(mediumPath).existsSync() &&
          File(largePath).existsSync()) {
        return ArtworkThumbnails(
          smallPath: smallPath,
          mediumPath: mediumPath,
          largePath: largePath,
        );
      }
    } catch (_) {}
    return null;
  }

  static void _resizeAndSave(_IsolateInput input) {
    final decoded = img.decodeImage(input.bytes);
    if (decoded == null) return;

    img.Image downscale(img.Image source, int maxDimension) {
      final srcMax = math.max(source.width, source.height);
      if (srcMax <= maxDimension) {
        return source;
      }
      return source.width >= source.height
          ? img.copyResize(
              source,
              width: maxDimension,
              interpolation: img.Interpolation.average,
            )
          : img.copyResize(
              source,
              height: maxDimension,
              interpolation: img.Interpolation.average,
            );
    }

    final srcMax = math.max(decoded.width, decoded.height);

    // 1. Large (2048) downscaled from decoded
    final largeImage = downscale(decoded, 2048);
    if (!File(input.largePath).existsSync()) {
      if (srcMax <= 2048) {
        File(input.largePath).writeAsBytesSync(input.bytes);
      } else {
        File(
          input.largePath,
        ).writeAsBytesSync(img.encodeJpg(largeImage, quality: 85));
      }
    }

    // 2. Medium (512) downscaled from largeImage (max 2048px)
    final mediumImage = downscale(largeImage, 512);
    if (!File(input.mediumPath).existsSync()) {
      if (srcMax <= 512) {
        File(input.mediumPath).writeAsBytesSync(input.bytes);
      } else {
        File(
          input.mediumPath,
        ).writeAsBytesSync(img.encodeJpg(mediumImage, quality: 85));
      }
    }

    // 3. Small (128) downscaled from mediumImage (max 512px)
    final smallImage = downscale(mediumImage, 128);
    if (!File(input.smallPath).existsSync()) {
      if (srcMax <= 128) {
        File(input.smallPath).writeAsBytesSync(input.bytes);
      } else {
        File(
          input.smallPath,
        ).writeAsBytesSync(img.encodeJpg(smallImage, quality: 85));
      }
    }
  }

  /// Scans all tracks in DB and generates missing small/medium/large thumbnails in background.
  Future<int> regenerateAllThumbnails() async {
    final db = getIt<AppDatabase>();
    final allTracks = await db.select(db.tracks).get();
    final docs = await getApplicationDocumentsDirectory();
    final libraryDir = Directory(p.join(docs.path, 'library'));
    final artsDir = Directory(p.join(docs.path, 'arts'));
    if (!artsDir.existsSync()) {
      await artsDir.create(recursive: true);
    }
    int updatedCount = 0;

    const chunkSize = 50;
    for (var i = 0; i < allTracks.length; i += chunkSize) {
      final chunk = allTracks.sublist(
        i,
        math.min(i + chunkSize, allTracks.length),
      );
      final batchEntries = <_ThumbnailDbEntry>[];

      for (final track in chunk) {
        final audioFile = File(track.path);
        if (!audioFile.existsSync()) continue;

        final resolvedArt = await ArtworkExtractor.resolveArtwork(
          audioFile,
          artsDir,
          track.id,
          libraryDir: libraryDir,
        );

        if (resolvedArt != null && File(resolvedArt).existsSync()) {
          final thumbs = await generateThumbnails(resolvedArt);
          if (thumbs != null) {
            final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
            final artworkId = 'art_${track.id}';

            batchEntries.add(
              _ThumbnailDbEntry(
                artwork: ArtworksCompanion.insert(
                  id: artworkId,
                  sourcePath: resolvedArt,
                  smallPath: Value(thumbs.smallPath),
                  mediumPath: Value(thumbs.mediumPath),
                  largePath: Value(thumbs.largePath),
                  createdAtMs: nowMs,
                ),
                trackArtwork: TrackArtworksCompanion.insert(
                  trackId: track.id,
                  artworkId: artworkId,
                  type: const Value(PictureType.coverFront),
                ),
                albumArtwork:
                    (track.albumId != null && track.albumId!.isNotEmpty)
                    ? AlbumArtworksCompanion.insert(
                        albumId: track.albumId!,
                        artworkId: artworkId,
                      )
                    : null,
                artistArtwork:
                    (track.artistId != null && track.artistId!.isNotEmpty)
                    ? ArtistArtworksCompanion.insert(
                        artistId: track.artistId!,
                        artworkId: artworkId,
                      )
                    : null,
              ),
            );
          }
        }

        // Also check and resolve companion/embedded back artwork
        final resolvedBackArt = await ArtworkExtractor.resolveBackArtwork(
          audioFile,
          targetDir: artsDir,
          trackId: track.id,
          frontArtworkPath: resolvedArt,
          libraryDir: libraryDir,
        );

        if (resolvedBackArt != null && File(resolvedBackArt).existsSync()) {
          final backThumbs = await generateThumbnails(resolvedBackArt);
          final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
          final backArtworkId = 'art_back_${track.id}';

          batchEntries.add(
            _ThumbnailDbEntry(
              artwork: ArtworksCompanion.insert(
                id: backArtworkId,
                sourcePath: resolvedBackArt,
                smallPath: Value(backThumbs?.smallPath),
                mediumPath: Value(backThumbs?.mediumPath),
                largePath: Value(backThumbs?.largePath),
                createdAtMs: nowMs,
              ),
              trackArtwork: TrackArtworksCompanion.insert(
                trackId: track.id,
                artworkId: backArtworkId,
                type: const Value(PictureType.coverBack),
              ),
            ),
          );
        }
      }

      if (batchEntries.isNotEmpty) {
        await db.transaction(() async {
          for (final entry in batchEntries) {
            await db.into(db.artworks).insertOnConflictUpdate(entry.artwork);
            await db
                .into(db.trackArtworks)
                .insertOnConflictUpdate(entry.trackArtwork);
            if (entry.albumArtwork != null) {
              await db
                  .into(db.albumArtworks)
                  .insertOnConflictUpdate(entry.albumArtwork!);
            }
            if (entry.artistArtwork != null) {
              await db
                  .into(db.artistArtworks)
                  .insert(
                    entry.artistArtwork!,
                    mode: InsertMode.insertOrIgnore,
                  );
            }
          }
        });
        updatedCount += batchEntries.length;
      }
    }

    await cleanUnusedArtworkFiles(force: true);
    return updatedCount;
  }

  /// Identifies and deletes unused artwork database records, empty albums/artists, and unreferenced artwork files on disk.
  Future<int> cleanUnusedArtworkFiles({bool force = false}) async {
    if (_isCleaningUp) return 0;
    final now = DateTime.now();
    if (!force &&
        _lastCleanupTime != null &&
        now.difference(_lastCleanupTime!) < const Duration(hours: 24)) {
      return 0;
    }
    _isCleaningUp = true;

    final db = getIt<AppDatabase>();
    final docs = await getApplicationDocumentsDirectory();

    try {
      // 1. Prune orphaned records across junction and parent tables in an atomic transaction
      await db.transaction(() async {
        // Delete track_artworks referencing non-existent tracks
        await db.customStatement('''
          DELETE FROM track_artworks 
          WHERE track_id NOT IN (SELECT id FROM tracks);
        ''');

        // Delete playlist_artworks referencing non-existent playlists
        await db.customStatement('''
          DELETE FROM playlist_artworks 
          WHERE playlist_id NOT IN (SELECT id FROM playlists);
        ''');

        // Delete album_artworks & albums with zero tracks
        await db.customStatement('''
          DELETE FROM album_artworks 
          WHERE album_id NOT IN (
            SELECT album_id FROM tracks WHERE album_id IS NOT NULL
          );
        ''');
        await db.customStatement('''
          DELETE FROM albums 
          WHERE id NOT IN (
            SELECT album_id FROM tracks WHERE album_id IS NOT NULL
          );
        ''');

        // Delete orphaned junction entries
        await db.customStatement('''
          DELETE FROM album_artists
          WHERE album_id NOT IN (SELECT id FROM albums);
        ''');
        await db.customStatement('''
          DELETE FROM track_artists
          WHERE track_id NOT IN (SELECT id FROM tracks);
        ''');

        // Delete artist_artworks & artists with zero tracks, albums or junctions
        await db.customStatement('''
          DELETE FROM artist_artworks 
          WHERE artist_id NOT IN (
            SELECT artist_id FROM tracks WHERE artist_id IS NOT NULL
          )
          AND artist_id NOT IN (
            SELECT artist_id FROM albums WHERE artist_id IS NOT NULL
          )
          AND artist_id NOT IN (
            SELECT artist_id FROM album_artists
          )
          AND artist_id NOT IN (
            SELECT artist_id FROM track_artists
          );
        ''');
        await db.customStatement('''
          DELETE FROM artists 
          WHERE id NOT IN (
            SELECT DISTINCT artist_id FROM tracks WHERE artist_id IS NOT NULL
          )
          AND id NOT IN (
            SELECT DISTINCT artist_id FROM albums WHERE artist_id IS NOT NULL
          )
          AND id NOT IN (
            SELECT DISTINCT artist_id FROM album_artists
          )
          AND id NOT IN (
            SELECT DISTINCT artist_id FROM track_artists
          );
        ''');
        await db.customStatement('''
          DELETE FROM artist_metadata 
          WHERE artist_name NOT IN (SELECT name FROM artists);
        ''');

        // Delete orphaned artworks unreferenced across all junction tables
        await db.customStatement('''
          DELETE FROM artworks 
          WHERE id NOT IN (SELECT artwork_id FROM track_artworks)
            AND id NOT IN (SELECT artwork_id FROM album_artworks)
            AND id NOT IN (SELECT artwork_id FROM artist_artworks)
            AND id NOT IN (SELECT artwork_id FROM playlist_artworks);
        ''');

        // Heal stale primary artist artwork references if newer dedicated server photos exist
        await db.healStaleArtistArtworks();
      });

      // 2. Query remaining active Artworks DB records to collect all valid artwork file paths
      final remainingArtworks = await db.select(db.artworks).get();
      final activePaths = <String>{};
      for (final art in remainingArtworks) {
        if (art.sourcePath.isNotEmpty) {
          activePaths.add(p.normalize(AppPathResolver.resolve(art.sourcePath)));
        }
        if (art.smallPath != null && art.smallPath!.isNotEmpty) {
          activePaths.add(p.normalize(AppPathResolver.resolve(art.smallPath!)));
        }
        if (art.mediumPath != null && art.mediumPath!.isNotEmpty) {
          activePaths.add(
            p.normalize(AppPathResolver.resolve(art.mediumPath!)),
          );
        }
        if (art.largePath != null && art.largePath!.isNotEmpty) {
          activePaths.add(p.normalize(AppPathResolver.resolve(art.largePath!)));
        }
      }

      // Also include active track audio file paths so track files in library directory are never deleted
      final tracks = await db.select(db.tracks).get();
      for (final track in tracks) {
        if (track.path.isNotEmpty) {
          activePaths.add(p.normalize(AppPathResolver.resolve(track.path)));
        }
      }

      // Also include active artist photo paths in artists directory for remaining active artists
      final remainingArtists = await db.select(db.artists).get();
      final docsPath = AppPathResolver.cachedDocsPath ?? docs.path;
      final artistsDir = Directory(p.join(docsPath, 'artists'));
      for (final artist in remainingArtists) {
        final safeName = AppPathResolver.safeArtistName(artist.name);
        activePaths.add(p.normalize(p.join(artistsDir.path, '$safeName.jpg')));
        activePaths.add(
          p.normalize(p.join(artistsDir.path, '${safeName}_bg.jpg')),
        );
      }

      // 3. Scan managed artwork directories on disk and delete unreferenced artwork files
      final artworkDirs = [
        Directory(p.join(docsPath, 'arts')),
        Directory(p.join(docsPath, 'thumbnails')),
        Directory(p.join(docsPath, 'playlists')),
        Directory(p.join(docsPath, 'artists')),
      ];

      int deletedCount = 0;
      const imageExtensions = {
        '.jpg',
        '.jpeg',
        '.png',
        '.webp',
        '.gif',
        '.bmp',
      };

      for (final dir in artworkDirs) {
        if (!dir.existsSync()) continue;

        try {
          final entities = dir.listSync(recursive: true, followLinks: false);
          for (final entity in entities) {
            if (entity is File) {
              final normPath = p.normalize(entity.path);
              final ext = p.extension(normPath).toLowerCase();
              // Only clean up unreferenced image files. Never touch audio/video files or other assets.
              if (imageExtensions.contains(ext) &&
                  !activePaths.contains(normPath)) {
                try {
                  entity.deleteSync();
                  try {
                    PaintingBinding.instance.imageCache.evict(
                      FileImage(entity),
                    );
                  } catch (error, stack) {
                    CrashlyticsService.recordNonFatal(
                      error,
                      stack,
                      reason: 'imageCache.evict failed',
                    );
                  }
                  deletedCount++;
                } catch (error, stack) {
                  CrashlyticsService.recordNonFatal(
                    error,
                    stack,
                    reason: 'entity.deleteSync failed during artwork cleanup',
                  );
                }
              }
            }
          }
        } catch (error, stack) {
          CrashlyticsService.recordNonFatal(
            error,
            stack,
            reason: 'dir.listSync failed during artwork cleanup',
          );
        }
      }

      _lastCleanupTime = DateTime.now();
      return deletedCount;
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'cleanUnusedArtworkFiles failed',
      );
      return 0;
    } finally {
      _isCleaningUp = false;
    }
  }
}

class _ThumbnailDbEntry {
  final ArtworksCompanion artwork;
  final TrackArtworksCompanion trackArtwork;
  final AlbumArtworksCompanion? albumArtwork;
  final ArtistArtworksCompanion? artistArtwork;

  _ThumbnailDbEntry({
    required this.artwork,
    required this.trackArtwork,
    this.albumArtwork,
    this.artistArtwork,
  });
}
