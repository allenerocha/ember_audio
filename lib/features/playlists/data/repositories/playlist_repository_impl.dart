// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:ember_audio/core/database/app_database.dart' as db;
import 'package:ember_audio/core/database/entity_mappers.dart';
import 'package:ember_audio/core/database/tracks_with_details_query.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/failure.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/presentation/widgets/artwork_pie.dart';
import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/services/playlist_format_service.dart';
import 'package:ember_audio/core/utils/locale_collator.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:flutter/painting.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Drift-backed [PlaylistRepository] implementation.
@LazySingleton(as: PlaylistRepository)
class PlaylistRepositoryImpl implements PlaylistRepository {
  /// Creates a playlist repository.
  PlaylistRepositoryImpl(this._database);

  final db.AppDatabase _database;
  final Uuid _uuid = const Uuid();

  @override
  Stream<List<Playlist>> watchPlaylists() {
    return _database
        .customSelect(
          'SELECT 1',
          readsFrom: {
            _database.playlists,
            _database.tracks,
            _database.playlistItems,
          },
        )
        .watch()
        .asyncMap((_) async {
          final rows = await _database.select(_database.playlists).get();
          final userRows = rows
              .where((r) => r.id != PlaylistRepository.kFavoritesPlaylistId)
              .toList();
          final playlistIds = userRows.map((r) => r.id).toList();

          final countMap = <String, int>{};
          if (playlistIds.isNotEmpty) {
            // Join to tracks so that trashed tracks (delete_at_ms IS NOT NULL) are
            // not counted — the detail page already excludes them via
            // getTracksWithDetailsByIds, so the counts must agree.
            final countQuery = _database.selectOnly(_database.playlistItems)
              ..addColumns([
                _database.playlistItems.playlistId,
                _database.playlistItems.trackId.count(),
              ])
              ..where(
                _database.playlistItems.playlistId.isIn(playlistIds) &
                    existsQuery(
                      _database.selectOnly(_database.tracks)
                        ..addColumns([_database.tracks.id])
                        ..where(
                          _database.tracks.id.equalsExp(
                                _database.playlistItems.trackId,
                              ) &
                              _database.tracks.deleteAtMs.isNull(),
                        ),
                    ),
              )
              ..groupBy([_database.playlistItems.playlistId]);

            final countRows = await countQuery.get();
            for (final r in countRows) {
              final pid = r.read(_database.playlistItems.playlistId);
              if (pid != null) {
                countMap[pid] =
                    r.read(_database.playlistItems.trackId.count()) ?? 0;
              }
            }
          }

          final playlists = userRows.map((row) {
            final count = countMap[row.id] ?? 0;
            return EntityMappers.playlistFromRow(row, trackCount: count);
          }).toList();

          LocaleCollator.current().sortByMedia(playlists, (p) => p.name);

          // Pinned virtual Favorites system playlist
          final favCountQuery = _database.selectOnly(_database.tracks)
            ..addColumns([_database.tracks.id.count()])
            ..where(
              _database.tracks.isFavorite.equals(true) &
                  _database.tracks.deleteAtMs.isNull(),
            );
          final favCountRow = await favCountQuery.getSingleOrNull();
          final favCount = favCountRow?.read(_database.tracks.id.count()) ?? 0;

          final favRow = rows
              .where((r) => r.id == PlaylistRepository.kFavoritesPlaylistId)
              .firstOrNull;

          final favoritesPlaylist = Playlist(
            id: PlaylistRepository.kFavoritesPlaylistId,
            name: 'Favorites',
            description: 'Your favorite tracks',
            isSystem: true,
            createdAt: favRow != null
                ? DateTime.fromMillisecondsSinceEpoch(
                    favRow.createdAtMs,
                    isUtc: true,
                  )
                : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
            updatedAt: favRow != null
                ? DateTime.fromMillisecondsSinceEpoch(
                    favRow.updatedAtMs,
                    isUtc: true,
                  )
                : DateTime.now().toUtc(),
            trackCount: favCount,
            sortBy: favRow?.sortBy ?? PlaylistSortOption.dateAddedAsc,
          );

          return [favoritesPlaylist, ...playlists];
        });
  }

  @override
  Stream<List<Track>> watchPlaylistTracks(String playlistId) {
    final Selectable<QueryRow> playlistItemsQuery;
    if (playlistId == PlaylistRepository.kFavoritesPlaylistId) {
      playlistItemsQuery = _database.customSelect(
        'SELECT t.id AS track_id '
        'FROM tracks t '
        'LEFT JOIN playlist_items pi ON pi.track_id = t.id AND pi.playlist_id = ? '
        'WHERE t.is_favorite = 1 AND t.delete_at_ms IS NULL '
        'ORDER BY CASE WHEN pi.position IS NOT NULL THEN 0 ELSE 1 END ASC, '
        'pi.position ASC, t.created_at_ms ASC',
        variables: [Variable.withString(playlistId)],
        readsFrom: {_database.tracks, _database.playlistItems},
      );
    } else {
      playlistItemsQuery = _database.customSelect(
        'SELECT pi.track_id AS track_id FROM playlist_items pi '
        'WHERE pi.playlist_id = ? '
        'ORDER BY pi.position ASC',
        variables: [Variable.withString(playlistId)],
        readsFrom: {_database.playlistItems, _database.tracks},
      );
    }

    return playlistItemsQuery.watch().asyncMap((rows) async {
      if (rows.isEmpty) return const [];
      final trackIds = rows.map((r) => r.read<String>('track_id')).toList();
      final details = await _database.getTracksWithDetailsByIds(trackIds);
      final detailsMap = {for (final d in details) d.id: d};

      final tracks = <Track>[];
      for (final trackId in trackIds) {
        final d = detailsMap[trackId];
        if (d != null) {
          tracks.add(EntityMappers.trackFromView(d));
        }
      }
      return tracks;
    });
  }

  @override
  Stream<List<TrackOverview>> watchPlaylistTrackOverviews(String playlistId) {
    final Selectable<QueryRow> playlistItemsQuery;
    if (playlistId == PlaylistRepository.kFavoritesPlaylistId) {
      playlistItemsQuery = _database.customSelect(
        'SELECT t.id AS track_id '
        'FROM tracks t '
        'LEFT JOIN playlist_items pi ON pi.track_id = t.id AND pi.playlist_id = ? '
        'WHERE t.is_favorite = 1 AND t.delete_at_ms IS NULL '
        'ORDER BY CASE WHEN pi.position IS NOT NULL THEN 0 ELSE 1 END ASC, '
        'pi.position ASC, t.created_at_ms ASC',
        variables: [Variable.withString(playlistId)],
        readsFrom: {_database.tracks, _database.playlistItems},
      );
    } else {
      playlistItemsQuery = _database.customSelect(
        'SELECT pi.track_id AS track_id FROM playlist_items pi '
        'WHERE pi.playlist_id = ? '
        'ORDER BY pi.position ASC',
        variables: [Variable.withString(playlistId)],
        readsFrom: {_database.playlistItems, _database.tracks},
      );
    }

    return playlistItemsQuery.watch().asyncMap((rows) async {
      if (rows.isEmpty) return const [];
      final trackIds = rows.map((r) => r.read<String>('track_id')).toList();
      final details = await _database.getTracksWithDetailsByIds(trackIds);
      final detailsMap = {for (final d in details) d.id: d};

      final overviews = <TrackOverview>[];
      for (final trackId in trackIds) {
        final d = detailsMap[trackId];
        if (d != null) {
          overviews.add(EntityMappers.trackOverviewFromView(d));
        }
      }
      return overviews;
    });
  }

  @override
  Future<Result<Playlist>> createPlaylist(
    String name, {
    String? description,
    String? mood,
    File? coverFile,
    File? bgFile,
    String? remoteServerId,
    String? remotePlaylistId,
  }) async {
    try {
      final trimmed = name.trim();
      if (trimmed.isEmpty) {
        return const ErrorResult(ValidationFailure('Playlist name required'));
      }
      final trimmedDesc = description?.trim();
      final descValue = (trimmedDesc != null && trimmedDesc.isNotEmpty)
          ? trimmedDesc
          : null;
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;
      final id = _uuid.v4();
      await _database
          .into(_database.playlists)
          .insert(
            db.PlaylistsCompanion.insert(
              id: id,
              name: trimmed,
              description: Value(descValue),
              mood: Value(mood),
              createdAtMs: now,
              updatedAtMs: now,
              remoteServerId: Value(remoteServerId),
              remotePlaylistId: Value(remotePlaylistId),
            ),
          );

      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(docs.path, 'playlists'));
      if (!dir.existsSync()) {
        await dir.create(recursive: true);
      }

      if (coverFile != null) {
        final dest = File(p.join(dir.path, '$id.jpg'));
        await coverFile.copy(dest.path);
        final artId = 'pl_cover_$id';
        await _database
            .into(_database.artworks)
            .insertOnConflictUpdate(
              db.ArtworksCompanion.insert(
                id: artId,
                sourcePath: dest.path,
                createdAtMs: now,
              ),
            );
        await _database
            .into(_database.playlistArtworks)
            .insertOnConflictUpdate(
              db.PlaylistArtworksCompanion.insert(
                playlistId: id,
                artworkId: artId,
              ),
            );
      }

      if (bgFile != null) {
        final dest = File(p.join(dir.path, '${id}_bg.jpg'));
        await bgFile.copy(dest.path);
        final artId = 'pl_bg_$id';
        await _database
            .into(_database.artworks)
            .insertOnConflictUpdate(
              db.ArtworksCompanion.insert(
                id: artId,
                sourcePath: dest.path,
                createdAtMs: now,
              ),
            );
        await _database
            .into(_database.playlistArtworks)
            .insertOnConflictUpdate(
              db.PlaylistArtworksCompanion.insert(
                playlistId: id,
                artworkId: artId,
              ),
            );
      }

      if (coverFile != null || bgFile != null) {
        try {
          PaintingBinding.instance.imageCache.clear();
          PaintingBinding.instance.imageCache.clearLiveImages();
        } catch (_) {}
        ArtworkPie.clearCache();
        MediaTileMetrics.clearCache();
      }

      return Success(
        Playlist(
          id: id,
          name: trimmed,
          description: descValue,
          mood: mood,
          createdAt: DateTime.fromMillisecondsSinceEpoch(now, isUtc: true),
          updatedAt: DateTime.fromMillisecondsSinceEpoch(now, isUtc: true),
        ),
      );
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<Playlist>> updatePlaylist(
    String id, {
    required String name,
    String? description,
    File? coverFile,
    bool removeCover = false,
    File? bgFile,
    bool removeBg = false,
  }) async {
    if (id == PlaylistRepository.kFavoritesPlaylistId) {
      return const ErrorResult(DatabaseFailure('Cannot edit system playlist'));
    }
    try {
      final trimmed = name.trim();
      if (trimmed.isEmpty) {
        return const ErrorResult(ValidationFailure('Playlist name required'));
      }
      final trimmedDesc = description?.trim();
      final descValue = (trimmedDesc != null && trimmedDesc.isNotEmpty)
          ? trimmedDesc
          : null;
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;
      final updated =
          await (_database.update(
            _database.playlists,
          )..where((p) => p.id.equals(id))).write(
            db.PlaylistsCompanion(
              name: Value(trimmed),
              description: Value(descValue),
              updatedAtMs: Value(now),
            ),
          );
      if (updated == 0) {
        return const ErrorResult(NotFoundFailure('Playlist not found'));
      }

      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(docs.path, 'playlists'));
      if (!dir.existsSync()) {
        await dir.create(recursive: true);
      }

      final destCover = File(p.join(dir.path, '$id.jpg'));
      if (removeCover) {
        if (destCover.existsSync()) {
          await FileImage(destCover).evict();
          await destCover.delete();
        }
        await (_database.delete(
          _database.artworks,
        )..where((a) => a.id.equals('pl_cover_$id'))).go();
        await (_database.delete(_database.playlistArtworks)..where(
              (pa) =>
                  pa.playlistId.equals(id) &
                  pa.artworkId.equals('pl_cover_$id'),
            ))
            .go();
      } else if (coverFile != null) {
        if (destCover.existsSync()) {
          await FileImage(destCover).evict();
        }
        await coverFile.copy(destCover.path);
        await FileImage(destCover).evict();
        final artId = 'pl_cover_$id';
        await _database
            .into(_database.artworks)
            .insertOnConflictUpdate(
              db.ArtworksCompanion.insert(
                id: artId,
                sourcePath: destCover.path,
                createdAtMs: now,
              ),
            );
        await _database
            .into(_database.playlistArtworks)
            .insertOnConflictUpdate(
              db.PlaylistArtworksCompanion.insert(
                playlistId: id,
                artworkId: artId,
              ),
            );
      }

      final destBg = File(p.join(dir.path, '${id}_bg.jpg'));
      if (removeBg) {
        if (destBg.existsSync()) {
          await FileImage(destBg).evict();
          await destBg.delete();
        }
        await (_database.delete(
          _database.artworks,
        )..where((a) => a.id.equals('pl_bg_$id'))).go();
        await (_database.delete(_database.playlistArtworks)..where(
              (pa) =>
                  pa.playlistId.equals(id) & pa.artworkId.equals('pl_bg_$id'),
            ))
            .go();
      } else if (bgFile != null) {
        if (destBg.existsSync()) {
          await FileImage(destBg).evict();
        }
        await bgFile.copy(destBg.path);
        await FileImage(destBg).evict();
        final artId = 'pl_bg_$id';
        await _database
            .into(_database.artworks)
            .insertOnConflictUpdate(
              db.ArtworksCompanion.insert(
                id: artId,
                sourcePath: destBg.path,
                createdAtMs: now,
              ),
            );
        await _database
            .into(_database.playlistArtworks)
            .insertOnConflictUpdate(
              db.PlaylistArtworksCompanion.insert(
                playlistId: id,
                artworkId: artId,
              ),
            );
      }

      if (coverFile != null || removeCover || bgFile != null || removeBg) {
        try {
          PaintingBinding.instance.imageCache.clear();
          PaintingBinding.instance.imageCache.clearLiveImages();
        } catch (_) {}
        ArtworkPie.clearCache();
        MediaTileMetrics.clearCache();
      }

      final row = await (_database.select(
        _database.playlists,
      )..where((p) => p.id.equals(id))).getSingle();
      return Success(EntityMappers.playlistFromRow(row));
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'updatePlaylist failed for $id',
      );
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<Playlist>> renamePlaylist(String id, String name) async {
    return updatePlaylist(id, name: name);
  }

  @override
  Future<Result<void>> deletePlaylist(String id) async {
    if (id == PlaylistRepository.kFavoritesPlaylistId) {
      return const ErrorResult(
        DatabaseFailure('Cannot delete system playlist'),
      );
    }
    try {
      final docs = await getApplicationDocumentsDirectory();
      final cover = File(p.join(docs.path, 'playlists', '$id.jpg'));
      if (cover.existsSync()) {
        try {
          await FileImage(cover).evict();
          await cover.delete();
        } catch (_) {}
      }
      final bg = File(p.join(docs.path, 'playlists', '${id}_bg.jpg'));
      if (bg.existsSync()) {
        try {
          await FileImage(bg).evict();
          await bg.delete();
        } catch (_) {}
      }
      await (_database.delete(_database.artworks)..where(
            (a) => a.id.equals('pl_cover_$id') | a.id.equals('pl_bg_$id'),
          ))
          .go();
      await (_database.delete(
        _database.playlistArtworks,
      )..where((pa) => pa.playlistId.equals(id))).go();
      await (_database.delete(
        _database.playlistItems,
      )..where((i) => i.playlistId.equals(id))).go();
      await (_database.delete(
        _database.playlists,
      )..where((p) => p.id.equals(id))).go();
      try {
        PaintingBinding.instance.imageCache.clear();
        PaintingBinding.instance.imageCache.clearLiveImages();
      } catch (_) {}
      ArtworkPie.clearCache();
      MediaTileMetrics.clearCache();
      return const Success(null);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> addTrack(String playlistId, String trackId) async {
    try {
      if (playlistId == PlaylistRepository.kFavoritesPlaylistId) {
        await (_database.update(_database.tracks)
              ..where((t) => t.id.equals(trackId)))
            .write(const db.TracksCompanion(isFavorite: Value(true)));
      }
      final existingId = await getPlaylistItemIdForTrack(playlistId, trackId);
      if (existingId != null) {
        return const Success(null);
      }
      final count = await _countItems(playlistId);
      await _database
          .into(_database.playlistItems)
          .insert(
            db.PlaylistItemsCompanion.insert(
              id: _uuid.v4(),
              playlistId: playlistId,
              trackId: trackId,
              position: count,
            ),
          );
      await _touchPlaylist(playlistId);
      return const Success(null);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<int>> addTracks(
    String playlistId,
    List<String> trackIds,
  ) async {
    try {
      final uniqueTrackIds = <String>[];
      final seen = <String>{};
      for (final trackId in trackIds) {
        if (seen.add(trackId)) {
          uniqueTrackIds.add(trackId);
        }
      }

      final existing = await getExistingTrackIds(playlistId, uniqueTrackIds);
      final toAdd = uniqueTrackIds
          .where((trackId) => !existing.contains(trackId))
          .toList();

      if (toAdd.isEmpty) {
        return const Success(0);
      }

      if (playlistId == PlaylistRepository.kFavoritesPlaylistId) {
        await (_database.update(_database.tracks)
              ..where((t) => t.id.isIn(toAdd)))
            .write(const db.TracksCompanion(isFavorite: Value(true)));
      }

      await _database.transaction(() async {
        var count = await _countItems(playlistId);
        for (final trackId in toAdd) {
          await _database
              .into(_database.playlistItems)
              .insert(
                db.PlaylistItemsCompanion.insert(
                  id: _uuid.v4(),
                  playlistId: playlistId,
                  trackId: trackId,
                  position: count++,
                ),
              );
        }
      });
      await _touchPlaylist(playlistId);
      return Success(toAdd.length);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Set<String>> getExistingTrackIds(
    String playlistId,
    Iterable<String> trackIds,
  ) async {
    final ids = trackIds.toList();
    if (ids.isEmpty) {
      return {};
    }
    final rows =
        await (_database.select(_database.playlistItems)..where(
              (i) => i.playlistId.equals(playlistId) & i.trackId.isIn(ids),
            ))
            .get();
    return rows.map((row) => row.trackId).toSet();
  }

  @override
  Future<Map<String, Set<String>>> getExistingTrackIdsByPlaylist(
    Iterable<String> playlistIds,
    Iterable<String> trackIds,
  ) async {
    final pIds = playlistIds.toList();
    final tIds = trackIds.toList();
    if (pIds.isEmpty || tIds.isEmpty) {
      return {};
    }
    final rows = await (_database.select(
      _database.playlistItems,
    )..where((i) => i.playlistId.isIn(pIds) & i.trackId.isIn(tIds))).get();
    final result = <String, Set<String>>{};
    for (final row in rows) {
      result.putIfAbsent(row.playlistId, () => <String>{}).add(row.trackId);
    }
    return result;
  }

  @override
  Future<Result<void>> replaceTracks(
    String playlistId,
    List<String> trackIds,
  ) async {
    try {
      await _database.transaction(() async {
        await (_database.delete(
          _database.playlistItems,
        )..where((i) => i.playlistId.equals(playlistId))).go();
        for (var index = 0; index < trackIds.length; index++) {
          await _database
              .into(_database.playlistItems)
              .insert(
                db.PlaylistItemsCompanion.insert(
                  id: _uuid.v4(),
                  playlistId: playlistId,
                  trackId: trackIds[index],
                  position: index,
                ),
              );
        }
      });
      await _touchPlaylist(playlistId);
      return const Success(null);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<Playlist?>> findPlaylistByMood(String mood) async {
    try {
      final row = await (_database.select(
        _database.playlists,
      )..where((p) => p.mood.equals(mood))).getSingleOrNull();
      if (row == null) return const Success(null);
      final count = await _countItems(row.id);
      return Success(EntityMappers.playlistFromRow(row, trackCount: count));
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<List<Playlist>>> getMoodPlaylists() async {
    try {
      final rows = await (_database.select(
        _database.playlists,
      )..where((p) => p.mood.isNotNull())).get();
      final playlists = <Playlist>[];
      for (final row in rows) {
        final count = await _countItems(row.id);
        playlists.add(EntityMappers.playlistFromRow(row, trackCount: count));
      }
      return Success(playlists);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> removeTrack(String playlistItemId) async {
    try {
      final item = await (_database.select(
        _database.playlistItems,
      )..where((i) => i.id.equals(playlistItemId))).getSingleOrNull();
      if (item == null) {
        return const ErrorResult(NotFoundFailure('Playlist item not found'));
      }
      if (item.playlistId == PlaylistRepository.kFavoritesPlaylistId) {
        await (_database.update(_database.tracks)
              ..where((t) => t.id.equals(item.trackId)))
            .write(const db.TracksCompanion(isFavorite: Value(false)));
      }
      await (_database.delete(
        _database.playlistItems,
      )..where((i) => i.id.equals(playlistItemId))).go();
      await _normalizePositions(item.playlistId);
      await _touchPlaylist(item.playlistId);
      return const Success(null);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> removeTracksFromPlaylist(
    String playlistId,
    List<String> trackIds,
  ) async {
    if (trackIds.isEmpty) return const Success(null);
    try {
      if (playlistId == PlaylistRepository.kFavoritesPlaylistId) {
        await (_database.update(_database.tracks)
              ..where((t) => t.id.isIn(trackIds)))
            .write(const db.TracksCompanion(isFavorite: Value(false)));
        await (_database.delete(_database.playlistItems)..where(
              (i) => i.playlistId.equals(playlistId) & i.trackId.isIn(trackIds),
            ))
            .go();
        await _normalizePositions(playlistId);
        await _touchPlaylist(playlistId);
        return const Success(null);
      }
      await _database.transaction(() async {
        await (_database.delete(_database.playlistItems)..where(
              (i) => i.playlistId.equals(playlistId) & i.trackId.isIn(trackIds),
            ))
            .go();
        await _normalizePositions(playlistId);
        await _touchPlaylist(playlistId);
      });
      return const Success(null);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> reorderTracks(
    String playlistId,
    List<String> orderedTrackIds, {
    PlaylistSortOption? sortBy,
  }) async {
    try {
      final existingItems = await (_database.select(
        _database.playlistItems,
      )..where((i) => i.playlistId.equals(playlistId))).get();
      final existingTrackIds = existingItems.map((i) => i.trackId).toSet();

      if (playlistId != PlaylistRepository.kFavoritesPlaylistId &&
          existingTrackIds.isNotEmpty &&
          orderedTrackIds.isNotEmpty &&
          !orderedTrackIds.any(existingTrackIds.contains)) {
        return const ErrorResult(
          ValidationFailure('Cannot reorder tracks from a different playlist'),
        );
      }

      await _database.transaction(() async {
        await (_database.delete(
          _database.playlistItems,
        )..where((i) => i.playlistId.equals(playlistId))).go();
        for (var index = 0; index < orderedTrackIds.length; index++) {
          await _database
              .into(_database.playlistItems)
              .insert(
                db.PlaylistItemsCompanion.insert(
                  id: _uuid.v4(),
                  playlistId: playlistId,
                  trackId: orderedTrackIds[index],
                  position: index,
                ),
              );
        }
        if (playlistId == PlaylistRepository.kFavoritesPlaylistId) {
          await _database
              .into(_database.playlists)
              .insertOnConflictUpdate(
                db.PlaylistsCompanion.insert(
                  id: PlaylistRepository.kFavoritesPlaylistId,
                  name: 'Favorites',
                  description: const Value('Your favorite tracks'),
                  isSystem: const Value(true),
                  createdAtMs: 0,
                  updatedAtMs: DateTime.now().toUtc().millisecondsSinceEpoch,
                  sortBy: Value(sortBy ?? PlaylistSortOption.custom),
                ),
              );
        } else {
          await (_database.update(
            _database.playlists,
          )..where((p) => p.id.equals(playlistId))).write(
            db.PlaylistsCompanion(
              sortBy: Value(sortBy ?? PlaylistSortOption.custom),
              updatedAtMs: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
            ),
          );
        }
      });
      return const Success(null);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<List<Track>>> getPlaylistTracks(String playlistId) async {
    try {
      final List<QueryRow> rows;
      if (playlistId == PlaylistRepository.kFavoritesPlaylistId) {
        rows = await _database
            .customSelect(
              'SELECT t.id AS track_id '
              'FROM tracks t '
              'LEFT JOIN playlist_items pi ON pi.track_id = t.id AND pi.playlist_id = ? '
              'WHERE t.is_favorite = 1 AND t.delete_at_ms IS NULL '
              'ORDER BY CASE WHEN pi.position IS NOT NULL THEN 0 ELSE 1 END ASC, '
              'pi.position ASC, t.created_at_ms ASC',
              variables: [Variable.withString(playlistId)],
              readsFrom: {_database.tracks, _database.playlistItems},
            )
            .get();
      } else {
        rows = await _database
            .customSelect(
              'SELECT pi.track_id AS track_id FROM playlist_items pi '
              'WHERE pi.playlist_id = ? '
              'ORDER BY pi.position ASC',
              variables: [Variable.withString(playlistId)],
              readsFrom: {_database.playlistItems, _database.tracks},
            )
            .get();
      }

      if (rows.isEmpty) return const Success([]);
      final trackIds = rows.map((r) => r.read<String>('track_id')).toList();
      final details = await _database.getTracksWithDetailsByIds(trackIds);
      final detailsMap = {for (final d in details) d.id: d};

      final tracks = <Track>[];
      for (final trackId in trackIds) {
        final d = detailsMap[trackId];
        if (d != null) {
          tracks.add(EntityMappers.trackFromView(d));
        }
      }
      return Success(tracks);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<String?> getPlaylistItemIdForTrack(
    String playlistId,
    String trackId,
  ) async {
    final item =
        await (_database.select(_database.playlistItems)
              ..where(
                (i) =>
                    i.playlistId.equals(playlistId) & i.trackId.equals(trackId),
              )
              ..limit(1))
            .getSingleOrNull();
    return item?.id;
  }

  @override
  Future<Result<Playlist>> importPlaylist(File playlistFile) async {
    try {
      if (!await playlistFile.exists()) {
        return const ErrorResult(FileFailure('Playlist file not found.'));
      }

      final parsed = await PlaylistFormatService.parseFile(playlistFile);
      final createResult = await createPlaylist(parsed.title);
      if (createResult is ErrorResult<Playlist>) {
        return createResult;
      }

      final playlist = createResult.dataOrThrow;
      if (parsed.items.isEmpty) {
        return Success(playlist);
      }

      final matchedTrackIds = <String>[];
      for (final item in parsed.items) {
        String? matchedId;
        final normLoc = p.normalize(item.location);

        final byPath = await _database.selectTracksWithDetailsWhere(
          't.delete_at_ms IS NULL AND (t.path = ? OR t.remote_path = ?)',
          [
            Variable.withString(item.location),
            Variable.withString(item.location),
          ],
        ).get();
        for (final t in byPath) {
          if (p.normalize(t.path) == normLoc || t.remotePath == item.location) {
            matchedId = t.id;
            break;
          }
        }

        if (matchedId == null && item.title != null) {
          final tTitle = item.title!.trim();
          final tArtist = item.artist?.trim();
          final byMeta = tArtist == null || tArtist.isEmpty
              ? await _database.selectTracksWithDetailsWhere(
                  't.delete_at_ms IS NULL AND LOWER(t.title) = LOWER(?)',
                  [Variable.withString(tTitle)],
                ).get()
              : await _database
                    .selectTracksWithDetailsWhere(
                      '''
                      t.delete_at_ms IS NULL
                      AND LOWER(t.title) = LOWER(?)
                      AND LOWER(COALESCE(a.name, '')) = LOWER(?)
                      ''',
                      [
                        Variable.withString(tTitle),
                        Variable.withString(tArtist),
                      ],
                    )
                    .get();
          if (byMeta.isNotEmpty) {
            matchedId = byMeta.first.id;
          }
        }

        if (matchedId != null) {
          matchedTrackIds.add(matchedId);
        }
      }

      if (matchedTrackIds.isNotEmpty) {
        await addTracks(playlist.id, matchedTrackIds);
      }

      final updatedPlaylists = await watchPlaylists().first;
      final importedPlaylist = updatedPlaylists.firstWhere(
        (p) => p.id == playlist.id,
        orElse: () => playlist,
      );

      return Success(importedPlaylist);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'importPlaylistFromFile failed',
      );
      return ErrorResult(FileFailure(error.toString()));
    }
  }

  @override
  Future<Result<File>> exportPlaylist(
    String playlistId,
    String targetFilePath,
    PlaylistFormat format,
  ) async {
    try {
      final String playlistName;
      if (playlistId == PlaylistRepository.kFavoritesPlaylistId) {
        playlistName = 'Favorites';
      } else {
        final playlistRow = await (_database.select(
          _database.playlists,
        )..where((p) => p.id.equals(playlistId))).getSingleOrNull();
        if (playlistRow == null) {
          return const ErrorResult(DatabaseFailure('Playlist not found.'));
        }
        playlistName = playlistRow.name;
      }

      final tracksResult = await getPlaylistTracks(playlistId);
      final List<Track> tracks;
      switch (tracksResult) {
        case Success(value: final list):
          tracks = list;
        case ErrorResult(failure: final failure):
          return ErrorResult(failure);
      }

      final exportedFile = await PlaylistFormatService.exportToFile(
        playlistName,
        tracks,
        targetFilePath,
        format,
      );

      return Success(exportedFile);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'exportPlaylist failed for $playlistId',
      );
      return ErrorResult(FileFailure(error.toString()));
    }
  }

  Future<int> _countItems(String playlistId) async {
    if (playlistId == PlaylistRepository.kFavoritesPlaylistId) {
      final favCountQuery = _database.selectOnly(_database.tracks)
        ..addColumns([_database.tracks.id.count()])
        ..where(
          _database.tracks.isFavorite.equals(true) &
              _database.tracks.deleteAtMs.isNull(),
        );
      final favCountRow = await favCountQuery.getSingleOrNull();
      return favCountRow?.read(_database.tracks.id.count()) ?? 0;
    }

    // Exclude trashed tracks (delete_at_ms IS NOT NULL) so this count matches
    // what watchPlaylistTrackOverviews renders in the detail page.
    final count = await _database
        .customSelect(
          'SELECT COUNT(*) AS c FROM playlist_items pi '
          'INNER JOIN tracks t ON t.id = pi.track_id '
          'WHERE pi.playlist_id = ? AND t.delete_at_ms IS NULL',
          variables: [Variable.withString(playlistId)],
          readsFrom: {_database.playlistItems, _database.tracks},
        )
        .getSingle();
    return count.read<int>('c');
  }

  Future<void> _touchPlaylist(String playlistId) async {
    if (playlistId == PlaylistRepository.kFavoritesPlaylistId) {
      await _database
          .into(_database.playlists)
          .insertOnConflictUpdate(
            db.PlaylistsCompanion.insert(
              id: PlaylistRepository.kFavoritesPlaylistId,
              name: 'Favorites',
              description: const Value('Your favorite tracks'),
              isSystem: const Value(true),
              createdAtMs: 0,
              updatedAtMs: DateTime.now().toUtc().millisecondsSinceEpoch,
            ),
          );
      return;
    }
    await (_database.update(
      _database.playlists,
    )..where((p) => p.id.equals(playlistId))).write(
      db.PlaylistsCompanion(
        updatedAtMs: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> _normalizePositions(String playlistId) async {
    final items =
        await (_database.select(_database.playlistItems)
              ..where((i) => i.playlistId.equals(playlistId))
              ..orderBy([(i) => OrderingTerm.asc(i.position)]))
            .get();
    for (var index = 0; index < items.length; index++) {
      await (_database.update(_database.playlistItems)
            ..where((i) => i.id.equals(items[index].id)))
          .write(db.PlaylistItemsCompanion(position: Value(index)));
    }
  }
}
