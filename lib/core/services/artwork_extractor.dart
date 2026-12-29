// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:ember_audio/core/database/app_database.dart' hide Track;
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:ember_audio/features/remote/domain/repositories/remote_repository.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Utility for discovering companion directory images and extracting embedded artwork.
abstract final class ArtworkExtractor {
  /// Resolves artwork for an audio file by extracting embedded artwork or searching companion folder images.
  /// Saves extracted image files into [targetDir] (e.g. `<app_docs>/arts/`).
  static Future<String?> resolveArtwork(
    File destinationAudioFile,
    Directory targetDir,
    String trackId, {
    File? originalSourceFile,
    Directory? libraryDir,
  }) async {
    try {
      // 1. Try extracting embedded artwork from the destination file
      final embeddedBytes = await extractEmbeddedArtwork(destinationAudioFile);
      if (embeddedBytes != null && embeddedBytes.isNotEmpty) {
        return await saveArtworkBytes(
          embeddedBytes,
          '.jpg',
          suffix: '',
          targetDir: targetDir,
        );
      }

      // 2. Try extracting embedded artwork from original source file if different
      if (originalSourceFile != null &&
          p.normalize(originalSourceFile.path) !=
              p.normalize(destinationAudioFile.path) &&
          await originalSourceFile.exists()) {
        final srcBytes = await extractEmbeddedArtwork(originalSourceFile);
        if (srcBytes != null && srcBytes.isNotEmpty) {
          return await saveArtworkBytes(
            srcBytes,
            '.jpg',
            suffix: '',
            targetDir: targetDir,
          );
        }
      }

      // 3. Try finding companion image in folder (excluding root libraryDir)
      final folderImage = await findFolderArtwork(
        destinationAudioFile,
        libraryDir: libraryDir ?? targetDir,
        sourceFile: originalSourceFile,
      );
      if (folderImage != null && await folderImage.exists()) {
        final bytes = await folderImage.readAsBytes();
        if (bytes.isNotEmpty) {
          final ext = p.extension(folderImage.path).toLowerCase();
          return await saveArtworkBytes(
            bytes,
            ext.isEmpty ? '.jpg' : ext,
            suffix: '',
            targetDir: targetDir,
          );
        }
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'resolveArtwork failed',
      );
    }
    return null;
  }

  /// Finds companion image file in the directory of [audioFile] or [sourceFile], excluding [libraryDir].
  static Future<File?> findFolderArtwork(
    File audioFile, {
    required Directory libraryDir,
    File? sourceFile,
  }) async {
    final normLibraryPath = p.normalize(libraryDir.path);
    final dirsToCheck = <Directory>[];

    if (sourceFile != null && await sourceFile.parent.exists()) {
      final normSourceParent = p.normalize(sourceFile.parent.path);
      if (normSourceParent != normLibraryPath) {
        dirsToCheck.add(sourceFile.parent);
      }
    }

    if (await audioFile.parent.exists()) {
      final normAudioParent = p.normalize(audioFile.parent.path);
      if (normAudioParent != normLibraryPath &&
          !dirsToCheck.any((d) => p.normalize(d.path) == normAudioParent)) {
        dirsToCheck.add(audioFile.parent);
      }
    }

    if (dirsToCheck.isEmpty) return null;

    final priorityNames = [
      'cover',
      'folder',
      'front',
      'art',
      'album',
      'artwork',
      '900x900',
      'image',
    ];

    final validExtensions = ['.jpg', '.jpeg', '.png', '.webp'];

    for (final dir in dirsToCheck) {
      try {
        final imageFiles = <File>[];
        await for (final entity in dir.list(followLinks: false)) {
          if (entity is File) {
            final ext = p.extension(entity.path).toLowerCase();
            if (validExtensions.contains(ext)) {
              imageFiles.add(entity);
            }
          }
        }

        if (imageFiles.isEmpty) continue;

        // Exclude companion files matching back/rear cover keywords
        final frontCandidates = imageFiles.where((img) {
          final baseName = p
              .basenameWithoutExtension(img.path)
              .toLowerCase()
              .trim();
          return !backKeywordRegex.hasMatch(baseName);
        }).toList();

        if (frontCandidates.isEmpty) continue;

        // Check if there is an image with exact same base name as the audio file
        final audioBaseName = p
            .basenameWithoutExtension(sourceFile?.path ?? audioFile.path)
            .toLowerCase();

        for (final img in frontCandidates) {
          final imgBaseName = p
              .basenameWithoutExtension(img.path)
              .toLowerCase();
          if (imgBaseName == audioBaseName) {
            return img;
          }
        }

        // Check for priority name match
        for (final img in frontCandidates) {
          final baseName = p.basenameWithoutExtension(img.path).toLowerCase();
          if (priorityNames.any((pName) => baseName.contains(pName))) {
            return img;
          }
        }

        // Return first non-back image file in directory
        return frontCandidates.first;
      } catch (_) {}
    }

    return null;
  }

  /// Extracts embedded artwork bytes from audio file asynchronously.
  static Future<Uint8List?> extractEmbeddedArtwork(File audioFile) async {
    if (!audioFile.existsSync()) return null;
    final ext = p.extension(audioFile.path).replaceFirst('.', '').toLowerCase();

    if (ext == 'flac') {
      final bytes = await FlacArtworkExtractor.extract(
        audioFile,
        targetPictureType: 3,
      );
      if (bytes != null && bytes.isNotEmpty && isValidImageBytes(bytes)) {
        return bytes;
      }
    }

    // Try ID3v2 APIC extraction
    final id3Bytes = await Id3ArtworkExtractor.extract(
      audioFile,
      targetPictureType: 3,
    );
    if (id3Bytes != null &&
        id3Bytes.isNotEmpty &&
        isValidImageBytes(id3Bytes)) {
      return id3Bytes;
    }

    // Fallback: audio_metadata_reader for other audio container formats (e.g. M4A/MP4, OGG)
    try {
      final metadata = readMetadata(audioFile, getImage: true);
      for (final pic in metadata.pictures) {
        if (pic.pictureType == PictureType.coverFront &&
            pic.bytes.isNotEmpty &&
            isValidImageBytes(pic.bytes)) {
          return pic.bytes;
        }
      }
      if (metadata.pictures.isNotEmpty &&
          metadata.pictures.first.bytes.isNotEmpty &&
          isValidImageBytes(metadata.pictures.first.bytes)) {
        return metadata.pictures.first.bytes;
      }
    } catch (_) {}

    return null;
  }

  /// Priority names for back cover companion images.
  static const priorityBackNames = [
    'back',
    'rear',
    'back_cover',
    'cover_back',
    'case_back',
    'tray',
    'inlay',
    'reverse',
    'backcover',
    'coverback',
    'album_back',
    'back_art',
    'artwork_back',
  ];

  static final Map<String, String?> _backArtCache = {};

  /// Clears in-memory back artwork cache.
  static void clearBackArtCache() {
    _backArtCache.clear();
  }

  /// Returns the in-memory cached back artwork path for [trackId] if already resolved, or `null`.
  static String? getCachedBackArtwork(String? trackId) {
    if (trackId == null) return null;
    return _backArtCache[trackId];
  }

  /// Resolves back artwork for a [Track] entity.
  /// Checks SQLite database, remote server repository (for remote tracks),
  /// memory cache, folder companion back art, and embedded back art.
  static Future<String?> resolveBackArtworkForTrack(
    Track track, {
    String? frontArtworkPath,
    Directory? targetDir,
  }) async {
    if (track.isPodcast || track.path.isEmpty) {
      return null;
    }

    if (_backArtCache.containsKey(track.id)) {
      final cached = _backArtCache[track.id];
      if (cached == null || File(cached).existsSync()) {
        return cached;
      }
      _backArtCache.remove(track.id);
    }

    // 1. Try checking database first using track.id
    if (getIt.isRegistered<AppDatabase>()) {
      try {
        final database = getIt<AppDatabase>();
        final backArt = await database.getTrackArtwork(
          track.id,
          type: PictureType.coverBack,
        );
        if (backArt != null) {
          // Guard against cross-album contamination:
          if (backArt.id.startsWith('art_4_')) {
            final originalTrackId = backArt.id.substring(6);
            if (originalTrackId != track.id) {
              final originalRow = await (database.select(
                database.tracks,
              )..where((t) => t.id.equals(originalTrackId))).getSingleOrNull();
              if (originalRow == null ||
                  track.albumId == null ||
                  originalRow.albumId != track.albumId) {
                // Delete invalid cross-album association from earlier bug
                await (database.delete(database.trackArtworks)..where(
                      (ta) =>
                          ta.trackId.equals(track.id) &
                          ta.type.equalsValue(PictureType.coverBack),
                    ))
                    .go();
                _backArtCache[track.id] = null;
                return null;
              }
            }
          }

          final artPath =
              backArt.largePath ?? backArt.mediumPath ?? backArt.sourcePath;
          final resolved = AppPathResolver.resolve(artPath);
          if (File(resolved).existsSync()) {
            if (frontArtworkPath != null && frontArtworkPath.isNotEmpty) {
              final resolvedFront = AppPathResolver.resolve(frontArtworkPath);
              if (resolvedFront == resolved) {
                return null;
              }
              final frontFile = File(resolvedFront);
              final backFile = File(resolved);
              if (frontFile.existsSync() &&
                  frontFile.lengthSync() > 0 &&
                  frontFile.lengthSync() == backFile.lengthSync()) {
                if (areBytesIdentical(
                  frontFile.readAsBytesSync(),
                  backFile.readAsBytesSync(),
                )) {
                  return null;
                }
              }
            }
            _backArtCache[track.id] = resolved;
            return resolved;
          }
        }

        // 1b. Fallback: check if any other track in the same album has a verified back cover
        if (track.albumId != null) {
          final albumBackRow =
              await (database.select(database.trackArtworks).join([
                      innerJoin(
                        database.artworks,
                        database.artworks.id.equalsExp(
                          database.trackArtworks.artworkId,
                        ),
                      ),
                      innerJoin(
                        database.tracks,
                        database.tracks.id.equalsExp(
                          database.trackArtworks.trackId,
                        ),
                      ),
                    ])
                    ..where(
                      database.tracks.albumId.equals(track.albumId!) &
                          database.trackArtworks.type.equalsValue(
                            PictureType.coverBack,
                          ) &
                          database.tracks.deleteAtMs.isNull(),
                    )
                    ..limit(1))
                  .getSingleOrNull();

          if (albumBackRow != null) {
            final art = albumBackRow.readTable(database.artworks);
            final artPath = art.largePath ?? art.mediumPath ?? art.sourcePath;
            final resolved = AppPathResolver.resolve(artPath);
            if (File(resolved).existsSync()) {
              if (frontArtworkPath != null && frontArtworkPath.isNotEmpty) {
                final resolvedFront = AppPathResolver.resolve(frontArtworkPath);
                if (resolvedFront == resolved) {
                  return null;
                }
              }
              _backArtCache[track.id] = resolved;
              // Associate with this track as well so subsequent lookups are immediate
              unawaited(
                database
                    .into(database.trackArtworks)
                    .insert(
                      TrackArtworksCompanion.insert(
                        trackId: track.id,
                        artworkId: art.id,
                        type: const Value(PictureType.coverBack),
                      ),
                      mode: InsertMode.insertOrIgnore,
                    ),
              );
              return resolved;
            }
          }
        }
      } catch (_) {}
    }

    // 2. If it's a remote track, delegate to RemoteRepository
    if (track.isRemote) {
      if (getIt.isRegistered<RemoteRepository>()) {
        try {
          final remoteRepo = getIt<RemoteRepository>();
          final resolved = await remoteRepo.resolveRemoteBackArtwork(track);
          if (resolved != null && File(resolved).existsSync()) {
            if (frontArtworkPath != null && frontArtworkPath.isNotEmpty) {
              final resolvedFront = AppPathResolver.resolve(frontArtworkPath);
              if (resolvedFront == resolved) {
                _backArtCache[track.id] = null;
                return null;
              }
            }
            _backArtCache[track.id] = resolved;
            return resolved;
          }
        } catch (_) {}
      }
      _backArtCache[track.id] = null;
      return null;
    }

    // 3. For local tracks, resolve from disk
    final resolvedTrackPath = AppPathResolver.resolve(track.path);
    final audioFile = File(resolvedTrackPath);

    final resolvedBack = await resolveBackArtwork(
      audioFile,
      trackId: track.id,
      targetDir: targetDir,
      album: track.album,
      albumId: track.albumId,
      frontArtworkPath:
          frontArtworkPath ?? track.largeArtworkPath ?? track.artworkPath,
      cacheKey: track.id,
    );
    if (resolvedBack != null &&
        frontArtworkPath != null &&
        frontArtworkPath.isNotEmpty) {
      final resolvedFront = AppPathResolver.resolve(frontArtworkPath);
      if (resolvedFront == resolvedBack) {
        _backArtCache[track.id] = null;
        return null;
      }
    }
    _backArtCache[track.id] = resolvedBack;
    return resolvedBack;
  }

  /// Checks whether [bytes] represents a valid image file (JPEG, PNG, WebP, or GIF)
  /// by validating binary magic numbers, headers, and structure.
  static bool isValidImageBytes(Uint8List bytes) {
    if (bytes.length < 4) return false;
    return _isValidJpegBytes(bytes) ||
        _isValidPngBytes(bytes) ||
        _isValidWebpBytes(bytes) ||
        _isValidGifBytes(bytes);
  }

  static bool _isValidJpegBytes(Uint8List bytes) {
    if (bytes.length < 100) return false;
    if (bytes[0] != 0xFF || bytes[1] != 0xD8) return false;

    // Must end with EOI (0xFF, 0xD9), allowing trailing zeroes or padding
    var end = bytes.length;
    while (end > 2 && (bytes[end - 1] == 0x00 || bytes[end - 1] == 0xFF)) {
      end--;
    }
    if (end < 4 || bytes[end - 2] != 0xFF || bytes[end - 1] != 0xD9) {
      return false;
    }

    // Walk marker segments to verify structure and presence of SOF marker
    int offset = 2;
    bool foundSof = false;
    while (offset + 4 <= end) {
      if (bytes[offset] != 0xFF) {
        return false;
      }
      while (offset < end && bytes[offset] == 0xFF) {
        offset++;
      }
      if (offset >= end) break;
      final marker = bytes[offset++];
      if (marker == 0xD8 ||
          marker == 0xD9 ||
          (marker >= 0xD0 && marker <= 0xD7)) {
        continue;
      }
      if (marker == 0xDA) {
        return foundSof;
      }
      if (offset + 2 > end) return false;
      final segmentLength = (bytes[offset] << 8) | bytes[offset + 1];
      if (segmentLength < 2 || offset + segmentLength > end) {
        return false;
      }
      if ((marker >= 0xC0 && marker <= 0xCF) &&
          marker != 0xC4 &&
          marker != 0xC8 &&
          marker != 0xCC) {
        foundSof = true;
      }
      offset += segmentLength;
    }
    return foundSof;
  }

  static bool _isValidPngBytes(Uint8List bytes) {
    if (bytes.length < 24) return false;
    return bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A;
  }

  static bool _isValidWebpBytes(Uint8List bytes) {
    return bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50;
  }

  static bool _isValidGifBytes(Uint8List bytes) {
    return bytes.length >= 6 &&
        bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x38 &&
        (bytes[4] == 0x37 || bytes[4] == 0x39) &&
        bytes[5] == 0x61;
  }

  /// Saves raw image [bytes] to the target arts directory deduplicated by SHA-256 hash.
  /// Offloads hashing and file I/O to a background isolate so the UI thread is never blocked.
  /// Returns the saved absolute file path, or `null` if [bytes] is empty.
  static Future<String?> saveArtworkBytes(
    Uint8List bytes,
    String fallbackExt, {
    String suffix = '_back',
    Directory? targetDir,
  }) async {
    if (bytes.isEmpty) return null;
    final targetDirPath =
        targetDir?.path ?? await _getDefaultArtsDirectoryPath();
    return Isolate.run(
      () => _persistArtworkBytesSync(bytes, targetDirPath, fallbackExt, suffix),
    );
  }

  static String? _persistArtworkBytesSync(
    Uint8List bytes,
    String targetDirPath,
    String fallbackExt,
    String suffix,
  ) {
    if (bytes.isEmpty) return null;
    final dir = Directory(targetDirPath);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    final hash = sha256.convert(bytes).toString();
    final ext = fallbackExt.startsWith('.') ? fallbackExt : '.$fallbackExt';
    final destArt = File(p.join(targetDirPath, '$hash$suffix$ext'));
    if (!destArt.existsSync() || destArt.lengthSync() == 0) {
      // Omit flush: true to prevent blocking fsync pauses; the OS flushes asynchronously.
      destArt.writeAsBytesSync(bytes);
    }
    return destArt.path;
  }

  /// Extracts embedded picture bytes from [bytes] matching [targetPictureType] (default: 3 = front cover).
  static Uint8List? extractEmbeddedArtworkFromBytes(
    Uint8List bytes, {
    int targetPictureType = 3,
  }) {
    if (bytes.length < 4) return null;

    // Check FLAC
    if (bytes[0] == 0x66 &&
        bytes[1] == 0x4c &&
        bytes[2] == 0x61 &&
        bytes[3] == 0x43) {
      return FlacArtworkExtractor.extractFromBytes(
        bytes,
        targetPictureType: targetPictureType,
      );
    }

    // Check ID3v2
    if (bytes.length >= 10 &&
        bytes[0] == 0x49 &&
        bytes[1] == 0x44 &&
        bytes[2] == 0x33) {
      return Id3ArtworkExtractor.extractFromBytes(
        bytes,
        targetPictureType: targetPictureType,
      );
    }

    return null;
  }

  /// Extracts embedded front cover (type 3) artwork from audio header [bytes].
  static Uint8List? extractEmbeddedFrontArtworkFromBytes(Uint8List bytes) =>
      extractEmbeddedArtworkFromBytes(bytes, targetPictureType: 3);

  /// Extracts embedded back cover (type 4) artwork from audio header [bytes].
  static Uint8List? extractEmbeddedBackArtworkFromBytes(Uint8List bytes) =>
      extractEmbeddedArtworkFromBytes(bytes, targetPictureType: 4);

  /// Checks whether [bytes] has exceeded the audio file's metadata header block.
  /// Used by streaming probes to terminate early when an audio file has no back cover.
  static bool hasExceededAudioMetadata(Uint8List bytes) {
    if (bytes.length < 4) return false;

    // Check FLAC
    if (bytes[0] == 0x66 &&
        bytes[1] == 0x4c &&
        bytes[2] == 0x61 &&
        bytes[3] == 0x43) {
      int offset = 4;
      while (offset + 4 <= bytes.length) {
        final isLast = (bytes[offset] & 0x80) != 0;
        final bodyLength =
            (bytes[offset + 1] << 16) |
            (bytes[offset + 2] << 8) |
            bytes[offset + 3];
        offset += 4 + bodyLength;
        if (isLast) {
          return bytes.length >= offset;
        }
      }
      return false;
    }

    // Check ID3v2
    if (bytes.length >= 10 &&
        bytes[0] == 0x49 &&
        bytes[1] == 0x44 &&
        bytes[2] == 0x33) {
      final flags = bytes[5];
      final tagSize =
          ((bytes[6] & 0x7F) << 21) |
          ((bytes[7] & 0x7F) << 14) |
          ((bytes[8] & 0x7F) << 7) |
          (bytes[9] & 0x7F);
      final hasFooter = (flags & 0x10) != 0;
      final totalHeaderSize = 10 + tagSize + (hasFooter ? 10 : 0);
      return bytes.length >= totalHeaderSize;
    }

    return false;
  }

  /// Resolves back artwork for an audio file by searching SQLite database, companion folder images
  /// (e.g. back.jpg, rear.png) or extracting embedded back cover artwork.
  static Future<String?> resolveBackArtwork(
    File destinationAudioFile, {
    String? trackId,
    Directory? targetDir,
    File? originalSourceFile,
    Directory? libraryDir,
    String? frontArtworkPath,
    String? cacheKey,
    String? album,
    String? albumId,
  }) async {
    final key = cacheKey ?? destinationAudioFile.path;
    if (_backArtCache.containsKey(key)) {
      final cached = _backArtCache[key];
      if (cached == null || File(cached).existsSync()) {
        return cached;
      }
      _backArtCache.remove(key);
    }

    // 1. Try checking database if trackId is provided
    if (trackId != null) {
      try {
        if (getIt.isRegistered<AppDatabase>()) {
          final database = getIt<AppDatabase>();
          final backArt = await database.getTrackArtwork(
            trackId,
            type: PictureType.coverBack,
          );
          if (backArt != null) {
            final artPath =
                backArt.largePath ?? backArt.mediumPath ?? backArt.sourcePath;
            final resolved = AppPathResolver.resolve(artPath);
            if (File(resolved).existsSync()) {
              _backArtCache[key] = resolved;
              return resolved;
            }
          }
        }
      } catch (_) {}
    }

    try {
      // 2. Try finding companion back image in folder
      final folderBackImage = await findFolderBackArtwork(
        destinationAudioFile,
        libraryDir: libraryDir,
        sourceFile: originalSourceFile,
        frontArtworkPath: frontArtworkPath,
        album: album,
        albumId: albumId,
      );
      if (folderBackImage != null && await folderBackImage.exists()) {
        _backArtCache[key] = folderBackImage.path;
        if (trackId != null) {
          unawaited(
            saveTrackArtworkToDatabase(
              trackId: trackId,
              artworkPath: folderBackImage.path,
              pictureType: PictureType.coverBack,
              albumId: albumId,
            ),
          );
        }
        return folderBackImage.path;
      }

      // 3. Try extracting embedded back artwork from destination audio file
      if (await destinationAudioFile.exists()) {
        final embeddedBytes = await extractEmbeddedBackArtwork(
          destinationAudioFile,
        );
        if (embeddedBytes != null && embeddedBytes.isNotEmpty) {
          final saved = await saveArtworkBytes(
            embeddedBytes,
            '.jpg',
            suffix: '_back',
            targetDir: targetDir,
          );
          if (saved != null) {
            _backArtCache[key] = saved;
            if (trackId != null) {
              unawaited(
                saveTrackArtworkToDatabase(
                  trackId: trackId,
                  artworkPath: saved,
                  pictureType: PictureType.coverBack,
                  albumId: albumId,
                ),
              );
            }
            return saved;
          }
        }
      }

      // 4. Try extracting embedded back artwork from original source file if different
      if (originalSourceFile != null &&
          p.normalize(originalSourceFile.path) !=
              p.normalize(destinationAudioFile.path) &&
          await originalSourceFile.exists()) {
        final srcBytes = await extractEmbeddedBackArtwork(originalSourceFile);
        if (srcBytes != null && srcBytes.isNotEmpty) {
          final saved = await saveArtworkBytes(
            srcBytes,
            '.jpg',
            suffix: '_back',
            targetDir: targetDir,
          );
          if (saved != null) {
            _backArtCache[key] = saved;
            if (trackId != null) {
              unawaited(
                saveTrackArtworkToDatabase(
                  trackId: trackId,
                  artworkPath: saved,
                  pictureType: PictureType.coverBack,
                  albumId: albumId,
                ),
              );
            }
            return saved;
          }
        }
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'resolveBackArtwork failed',
      );
    }

    _backArtCache[key] = null;
    return null;
  }

  /// Persists a track artwork link and artwork entry into the SQLite database.
  ///
  /// **Purpose**: Links [trackId] (and its album for front covers) to an
  /// artwork row for [artworkPath]. When upgrading a track's front cover from a
  /// shared non-probed artwork (such as a server-fetched cover), sibling tracks
  /// in the same album that still reference that exact previous artwork are
  /// updated too so the album retains uniform artwork across all tracks.
  ///
  /// **Inputs**:
  /// - [trackId]: Track identifier to associate with the artwork.
  /// - [artworkPath]: Local file path of the saved artwork image.
  /// - [pictureType]: Artwork slot (defaults to [PictureType.coverBack]).
  /// - [albumId]: Optional album identifier; resolved from `tracks` when omitted
  ///   for front covers.
  /// - [isProbedEmbedded]: Whether [artworkPath] was extracted from embedded
  ///   audio metadata (`true`) rather than fetched as a server fallback cover
  ///   (`false`). Server fallback covers never overwrite an existing valid probed
  ///   embedded front cover (`art_3_*`) and use a non-`art_3_` ID so later
  ///   embedded probes can still upgrade the album uniformly.
  ///
  /// **Outputs**: Completes when database updates finish.
  ///
  /// **Side effects**: Inserts or updates rows in `artworks`, `track_artworks`,
  /// and `album_artworks`.
  static Future<void> saveTrackArtworkToDatabase({
    required String trackId,
    required String artworkPath,
    PictureType pictureType = PictureType.coverBack,
    String? albumId,
    bool isProbedEmbedded = true,
  }) async {
    try {
      if (!getIt.isRegistered<AppDatabase>()) return;
      final database = getIt<AppDatabase>();
      final resolvedPath = AppPathResolver.resolve(artworkPath);
      final file = File(resolvedPath);
      if (!file.existsSync() || file.lengthSync() == 0) return;

      String? effectiveAlbumId = albumId;
      if (effectiveAlbumId == null && pictureType == PictureType.coverFront) {
        final trackRow =
            await (database.select(database.tracks)
                  ..where((t) => t.id.equals(trackId))
                  ..limit(1))
                .getSingleOrNull();
        effectiveAlbumId = trackRow?.albumId;
      }

      String? previousTrackArtworkId;
      if (pictureType == PictureType.coverFront) {
        final prevRow =
            await (database.select(database.trackArtworks)
                  ..where(
                    (ta) =>
                        ta.trackId.equals(trackId) &
                        ta.type.equalsValue(PictureType.coverFront),
                  )
                  ..limit(1))
                .getSingleOrNull();
        previousTrackArtworkId = prevRow?.artworkId;

        if (!isProbedEmbedded &&
            previousTrackArtworkId != null &&
            previousTrackArtworkId.startsWith('art_3_')) {
          final prevArt =
              await (database.select(database.artworks)
                    ..where((a) => a.id.equals(previousTrackArtworkId!))
                    ..limit(1))
                  .getSingleOrNull();
          if (prevArt != null) {
            final prevResolved = AppPathResolver.resolve(prevArt.sourcePath);
            final prevFile = File(prevResolved);
            if (prevFile.existsSync() && prevFile.lengthSync() > 0) {
              return;
            }
          }
        }
      }

      final existing =
          await (database.select(database.artworks)
                ..where(
                  (a) =>
                      a.sourcePath.equals(artworkPath) |
                      a.sourcePath.equals(resolvedPath),
                )
                ..limit(1))
              .getSingleOrNull();

      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      final String artworkId;

      if (existing != null) {
        if (effectiveAlbumId != null && existing.id.startsWith('art_4_')) {
          final originalTrackId = existing.id.substring(6);
          if (originalTrackId != trackId) {
            final originalTrack = await (database.select(
              database.tracks,
            )..where((t) => t.id.equals(originalTrackId))).getSingleOrNull();
            if (originalTrack != null &&
                originalTrack.albumId != effectiveAlbumId) {
              // Never associate a track with back art from a different album!
              return;
            }
          }
        }
        artworkId = existing.id;
      } else {
        final idPrefix = isProbedEmbedded ? 'art' : 'srv';
        artworkId = '${idPrefix}_${pictureType.index}_$trackId';
        await database
            .into(database.artworks)
            .insertOnConflictUpdate(
              ArtworksCompanion.insert(
                id: artworkId,
                sourcePath: artworkPath,
                largePath: Value(artworkPath),
                mediumPath: Value(artworkPath),
                createdAtMs: nowMs,
              ),
            );
      }

      await database
          .into(database.trackArtworks)
          .insertOnConflictUpdate(
            TrackArtworksCompanion.insert(
              trackId: trackId,
              artworkId: artworkId,
              type: Value(pictureType),
            ),
          );

      if (effectiveAlbumId != null && pictureType == PictureType.coverFront) {
        await database
            .into(database.albumArtworks)
            .insertOnConflictUpdate(
              AlbumArtworksCompanion.insert(
                albumId: effectiveAlbumId,
                artworkId: artworkId,
              ),
            );

        // Keep sibling tracks in the album in sync when replacing a shared
        // pre-probe artwork (e.g. a server cover), while leaving tracks with
        // distinct covers or previously probed embedded art untouched.
        if (previousTrackArtworkId != null &&
            previousTrackArtworkId != artworkId &&
            !previousTrackArtworkId.startsWith('art_3_')) {
          await database.customStatement(
            '''
            UPDATE track_artworks
            SET artwork_id = ?
            WHERE type = ?
              AND artwork_id = ?
              AND track_id IN (
                SELECT id FROM tracks WHERE album_id = ?
              )
            ''',
            [
              artworkId,
              PictureType.coverFront.index,
              previousTrackArtworkId,
              effectiveAlbumId,
            ],
          );
        }
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'saveTrackArtworkToDatabase failed',
      );
    }
  }

  static Future<String> _getDefaultArtsDirectoryPath() async {
    final docs = await getApplicationDocumentsDirectory();
    return p.join(docs.path, 'arts');
  }

  /// Finds companion back cover image file in the directory of [audioFile],
  /// [sourceFile], or [frontArtworkPath].
  static Future<File?> findFolderBackArtwork(
    File audioFile, {
    Directory? libraryDir,
    File? sourceFile,
    String? frontArtworkPath,
    String? album,
    String? albumId,
  }) async {
    final normLibraryPath = libraryDir != null
        ? p.normalize(libraryDir.path)
        : null;
    final cachedDocs = AppPathResolver.cachedDocsPath;
    String? normDocsPath;
    if (cachedDocs != null) {
      normDocsPath = p.normalize(cachedDocs);
    } else {
      try {
        final docs = await AppPathResolver.getDocsPath();
        normDocsPath = p.normalize(docs);
      } catch (_) {}
    }
    final dirsToCheck = <Directory>[];

    void addDirIfValid(Directory? dir) {
      if (dir == null || !dir.existsSync()) return;
      final norm = p.normalize(dir.path);
      if (normLibraryPath != null && norm == normLibraryPath) return;

      // Never search inside application internal cache or documents storage
      // (e.g. arts/, thumbnails/, remote_cache/) for folder companion artwork.
      if (normDocsPath != null &&
          (norm == normDocsPath || norm.startsWith(normDocsPath))) {
        return;
      }
      if (norm.contains('${p.separator}arts') ||
          norm.contains('${p.separator}thumbnails') ||
          norm.contains('${p.separator}remote_cache')) {
        return;
      }

      if (!dirsToCheck.any((d) => p.normalize(d.path) == norm)) {
        dirsToCheck.add(dir);
      }
    }

    final cleanAudioPath = audioFile.path.startsWith('file://')
        ? (Uri.tryParse(audioFile.path)?.toFilePath() ?? audioFile.path)
        : audioFile.path;
    final cleanAudioFile = File(cleanAudioPath);

    File? cleanSourceFile;
    if (sourceFile != null) {
      final cleanSrcPath = sourceFile.path.startsWith('file://')
          ? (Uri.tryParse(sourceFile.path)?.toFilePath() ?? sourceFile.path)
          : sourceFile.path;
      cleanSourceFile = File(cleanSrcPath);
    }

    if (cleanSourceFile != null) {
      addDirIfValid(cleanSourceFile.parent);
    }
    addDirIfValid(cleanAudioFile.parent);

    if (frontArtworkPath != null && frontArtworkPath.isNotEmpty) {
      final resolvedFront = AppPathResolver.resolve(frontArtworkPath);
      final frontFile = File(resolvedFront);
      addDirIfValid(frontFile.parent);
    }

    if (dirsToCheck.isEmpty) return null;

    final validExtensions = ['.jpg', '.jpeg', '.png', '.webp'];
    final backRegex = backKeywordRegex;

    for (final dir in dirsToCheck) {
      try {
        final imageFiles = <File>[];
        await for (final entity in dir.list(followLinks: false)) {
          if (entity is File) {
            final ext = p.extension(entity.path).toLowerCase();
            if (validExtensions.contains(ext)) {
              imageFiles.add(entity);
            }
          }
        }

        if (imageFiles.isEmpty) continue;

        bool isMultiAlbumDir = false;
        if (getIt.isRegistered<AppDatabase>()) {
          try {
            final db = getIt<AppDatabase>();
            final dirNorm = p.normalize(dir.path);
            final albumCountRow = await db
                .customSelect(
                  'SELECT COUNT(DISTINCT album_id) as cnt FROM tracks '
                  'WHERE path LIKE ? AND delete_at_ms IS NULL',
                  variables: [Variable.withString('$dirNorm%')],
                )
                .getSingleOrNull();
            final cnt = albumCountRow?.read<int>('cnt') ?? 0;
            if (cnt > 1) {
              isMultiAlbumDir = true;
            }
          } catch (_) {}
        }

        // 1. Check for audio file base name + back suffix (e.g. '01-track_back')
        final audioBaseName = p
            .basenameWithoutExtension(sourceFile?.path ?? audioFile.path)
            .toLowerCase()
            .trim();
        if (audioBaseName.isNotEmpty) {
          for (final img in imageFiles) {
            final imgBase = p
                .basenameWithoutExtension(img.path)
                .toLowerCase()
                .trim();
            if (imgBase == '${audioBaseName}_back' ||
                imgBase == '$audioBaseName-back' ||
                imgBase == '$audioBaseName back') {
              return img;
            }
          }
        }

        // 2. Check for album name + back suffix (e.g. 'The Downward Spiral_back')
        if (album != null && album.trim().isNotEmpty) {
          final cleanAlbum = album.toLowerCase().trim();
          for (final img in imageFiles) {
            final imgBase = p
                .basenameWithoutExtension(img.path)
                .toLowerCase()
                .trim();
            if (imgBase.contains(cleanAlbum) && backRegex.hasMatch(imgBase)) {
              return img;
            }
          }
        }

        // In a multi-album or flat directory, generic filenames like 'back.jpg'
        // or 'rear.png' MUST NOT be matched to avoid assigning one album's back art
        // to other unrelated albums in the same folder.
        if (isMultiAlbumDir) {
          continue;
        }

        // 3. For single-album folders, check for priority back names
        for (final pName in priorityBackNames) {
          for (final img in imageFiles) {
            final baseName = p
                .basenameWithoutExtension(img.path)
                .toLowerCase()
                .trim();
            if (baseName == pName) {
              return img;
            }
          }
        }

        // 4. For single-album folders, check for word-bounded regex match
        for (final img in imageFiles) {
          final baseName = p
              .basenameWithoutExtension(img.path)
              .toLowerCase()
              .trim();
          if (backRegex.hasMatch(baseName)) {
            return img;
          }
        }
      } catch (_) {}
    }

    return null;
  }

  /// Regular expression matching back/rear cover keywords in filenames and tag descriptions.
  static final backKeywordRegex = RegExp(
    r'(^|[_\-\s.])(back|rear|tray|inlay|reverse)($|[_\-\s.])',
    caseSensitive: false,
  );

  /// Compares two byte buffers for exact content equality.
  static bool areBytesIdentical(Uint8List a, Uint8List b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Extracts embedded back cover artwork bytes from an audio file.
  static Future<Uint8List?> extractEmbeddedBackArtwork(File audioFile) async {
    if (!audioFile.existsSync()) return null;
    final ext = p.extension(audioFile.path).replaceFirst('.', '').toLowerCase();

    if (ext == 'flac') {
      final bytes = await FlacArtworkExtractor.extract(
        audioFile,
        targetPictureType: 4, // PictureType 4 is Cover (back)
      );
      if (bytes != null && bytes.isNotEmpty) return bytes;
    }

    try {
      final metadata = readMetadata(audioFile, getImage: true);
      // 1. Explicit coverBack (type 4)
      for (final pic in metadata.pictures) {
        if (pic.pictureType == PictureType.coverBack && pic.bytes.isNotEmpty) {
          return pic.bytes;
        }
      }

      // 2. Fallback for files with multiple pictures (e.g. Front + Back both tagged as type 3 or 0)
      if (metadata.pictures.length >= 2) {
        final frontPic = metadata.pictures.firstWhere(
          (p) => p.pictureType == PictureType.coverFront,
          orElse: () => metadata.pictures.first,
        );
        for (final candidate in metadata.pictures) {
          if (identical(candidate, frontPic)) continue;
          if (candidate.pictureType == PictureType.fileIcon32x32 ||
              candidate.pictureType == PictureType.otherFileIcon ||
              candidate.pictureType == PictureType.leadArtist ||
              candidate.pictureType == PictureType.artistPerformer) {
            continue;
          }
          if (candidate.bytes.length > 2048 &&
              !areBytesIdentical(candidate.bytes, frontPic.bytes) &&
              isValidImageBytes(candidate.bytes)) {
            return candidate.bytes;
          }
        }
      }
    } catch (_) {
      // Audio metadata parsing exception - not all containers have valid ID3 tags
    }

    return null;
  }

  /// Strips embedded artwork (FLAC picture blocks, ID3 APIC frames) from [audioFile].
  ///
  /// NOTE: Modifying binary audio files directly on disk can corrupt ID3 frame structures,
  /// FLAC seektables, MP3 headers, or container metadata, leading to playback position offsets
  /// or decoding errors. Audio track files on disk are preserved as original.
  static Future<bool> stripEmbeddedArtwork(File audioFile) async {
    return false;
  }
}

/// Parsed picture block/frame from audio metadata.
class _ParsedPictureBlock {
  final int picType;
  final String description;
  final Uint8List bytes;

  const _ParsedPictureBlock({
    required this.picType,
    required this.description,
    required this.bytes,
  });
}

/// Helper to select back cover artwork from a list of parsed picture blocks.
Uint8List? _selectBackArtwork(
  List<_ParsedPictureBlock> parsedPictures, {
  bool hasIncompletePictureBlock = false,
}) {
  if (parsedPictures.isEmpty) return null;

  // 1. Explicit pictureType == 4 (Cover back)
  for (final pic in parsedPictures) {
    if (pic.picType == 4) return pic.bytes;
  }

  // If an incomplete picture block is still being streamed, wait for it before fallback
  if (hasIncompletePictureBlock) return null;

  // 2. Picture description matches back cover keywords
  for (final pic in parsedPictures) {
    if (pic.description.isNotEmpty &&
        ArtworkExtractor.backKeywordRegex.hasMatch(pic.description)) {
      return pic.bytes;
    }
  }

  // 3. Fallback for files with multiple embedded pictures (e.g. Front + Back both tagged as type 3 or 0)
  if (parsedPictures.length >= 2) {
    final frontPic = parsedPictures.firstWhere(
      (p) => p.picType == 3,
      orElse: () => parsedPictures.first,
    );
    for (final pic in parsedPictures) {
      if (identical(pic, frontPic)) continue;
      if (pic.picType == 1 || pic.picType == 2) continue; // Skip icons
      if (pic.picType >= 7 && pic.picType <= 15) continue; // Skip artist photos
      if (pic.bytes.length > 2048 &&
          !ArtworkExtractor.areBytesIdentical(pic.bytes, frontPic.bytes) &&
          ArtworkExtractor.isValidImageBytes(pic.bytes)) {
        return pic.bytes;
      }
    }
  }

  return null;
}

/// Helper to select front cover artwork from a list of parsed picture blocks.
Uint8List? _selectFrontArtwork(
  List<_ParsedPictureBlock> parsedPictures, {
  bool hasIncompletePictureBlock = false,
}) {
  if (parsedPictures.isEmpty) return null;

  // 1. Explicit pictureType == 3 (Cover front)
  for (final pic in parsedPictures) {
    if (pic.picType == 3 && pic.bytes.isNotEmpty) return pic.bytes;
  }

  if (hasIncompletePictureBlock) return null;

  // 2. Picture description matches front/cover keywords (and does NOT match back keywords)
  for (final pic in parsedPictures) {
    if (pic.description.isNotEmpty &&
        !ArtworkExtractor.backKeywordRegex.hasMatch(pic.description) &&
        (pic.description.toLowerCase().contains('front') ||
            pic.description.toLowerCase().contains('cover'))) {
      if (pic.picType != 4 && pic.bytes.isNotEmpty) return pic.bytes;
    }
  }

  // 3. Fallback to first image that is NOT explicitly a back cover (type 4) or icon (type 1 or 2)
  for (final pic in parsedPictures) {
    if (pic.picType != 4 &&
        pic.picType != 1 &&
        pic.picType != 2 &&
        !ArtworkExtractor.backKeywordRegex.hasMatch(pic.description) &&
        pic.bytes.isNotEmpty) {
      return pic.bytes;
    }
  }

  return null;
}

/// Decodes text bytes according to ID3 encoding flag.
String _decodeId3Text(Uint8List bytes, int encoding) {
  if (bytes.isEmpty) return '';
  try {
    switch (encoding) {
      case 0:
        return latin1.decode(bytes, allowInvalid: true);
      case 1:
        if (bytes.length >= 2) {
          final isBE = bytes[0] == 0xFE && bytes[1] == 0xFF;
          final isLE = bytes[0] == 0xFF && bytes[1] == 0xFE;
          final start = (isBE || isLE) ? 2 : 0;
          final bigEndian = isBE;
          final codeUnits = <int>[];
          for (int i = start; i + 1 < bytes.length; i += 2) {
            final code = bigEndian
                ? ((bytes[i] << 8) | bytes[i + 1])
                : (bytes[i] | (bytes[i + 1] << 8));
            if (code == 0) break;
            codeUnits.add(code);
          }
          return String.fromCharCodes(codeUnits);
        }
        return '';
      case 2:
        final codeUnits = <int>[];
        for (int i = 0; i + 1 < bytes.length; i += 2) {
          final code = (bytes[i] << 8) | bytes[i + 1];
          if (code == 0) break;
          codeUnits.add(code);
        }
        return String.fromCharCodes(codeUnits);
      case 3:
      default:
        return utf8.decode(bytes, allowMalformed: true);
    }
  } catch (_) {
    return latin1.decode(bytes, allowInvalid: true);
  }
}

/// Extractor for embedded FLAC picture metadata blocks.
abstract final class FlacArtworkExtractor {
  /// Extracts embedded picture bytes from a FLAC file.
  /// [targetPictureType] specifies the FLAC/ID3v2 picture type:
  /// 3 = front cover, 4 = back cover. If null, returns the first picture block.
  static Future<Uint8List?> extract(File file, {int? targetPictureType}) async {
    try {
      final raf = await file.open();
      try {
        final length = await raf.length();
        if (length < 4) return null;

        final magic = await raf.read(4);
        if (magic[0] != 0x66 ||
            magic[1] != 0x4c ||
            magic[2] != 0x61 ||
            magic[3] != 0x43) {
          // 'fLaC'
          return null;
        }

        final parsedPictures = <_ParsedPictureBlock>[];
        bool isLast = false;
        while (!isLast) {
          final header = await raf.read(4);
          if (header.length < 4) break;

          isLast = (header[0] & 0x80) != 0;
          final type = header[0] & 0x7F;
          final bodyLength = (header[1] << 16) | (header[2] << 8) | header[3];

          if (type == 6) {
            // PICTURE block
            final body = await raf.read(bodyLength);
            if (body.length < bodyLength) break;

            if (body.length >= 32) {
              final view = ByteData.sublistView(body);
              final picType = view.getUint32(0, Endian.big);

              var innerOffset = 4; // Skip picture type
              if (innerOffset + 4 <= body.length) {
                final mimeLength = view.getUint32(innerOffset, Endian.big);
                innerOffset += 4 + mimeLength;
                if (innerOffset + 4 <= body.length) {
                  final descLength = view.getUint32(innerOffset, Endian.big);
                  var desc = '';
                  if (descLength > 0 &&
                      innerOffset + 4 + descLength <= body.length) {
                    try {
                      desc = utf8.decode(
                        body.sublist(
                          innerOffset + 4,
                          innerOffset + 4 + descLength,
                        ),
                        allowMalformed: true,
                      );
                    } catch (_) {}
                  }
                  innerOffset += 4 + descLength;
                  innerOffset += 16; // Skip width, height, depth, colors
                  if (innerOffset + 4 <= body.length) {
                    final dataLength = view.getUint32(innerOffset, Endian.big);
                    innerOffset += 4;
                    if (innerOffset + dataLength <= body.length) {
                      final imgBytes = body.sublist(
                        innerOffset,
                        innerOffset + dataLength,
                      );
                      if (targetPictureType != null &&
                          targetPictureType != 4 &&
                          picType == targetPictureType) {
                        return imgBytes;
                      }
                      if (targetPictureType == 4 && picType == 4) {
                        return imgBytes;
                      }
                      parsedPictures.add(
                        _ParsedPictureBlock(
                          picType: picType,
                          description: desc,
                          bytes: imgBytes,
                        ),
                      );
                    }
                  }
                }
              }
            }
          } else {
            await raf.setPosition(await raf.position() + bodyLength);
          }
        }

        if (parsedPictures.isEmpty) return null;

        if (targetPictureType == 4) {
          return _selectBackArtwork(parsedPictures);
        }

        return _selectFrontArtwork(parsedPictures);
      } finally {
        await raf.close();
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'FlacArtworkExtractor.extract failed',
      );
    }
    return null;
  }

  /// Extracts embedded picture bytes from in-memory FLAC [bytes].
  /// [targetPictureType] specifies the FLAC/ID3v2 picture type:
  /// 3 = front cover, 4 = back cover. If null, returns the first picture block.
  static Uint8List? extractFromBytes(
    Uint8List bytes, {
    int? targetPictureType,
  }) {
    try {
      if (bytes.length < 4) return null;
      if (bytes[0] != 0x66 ||
          bytes[1] != 0x4c ||
          bytes[2] != 0x61 ||
          bytes[3] != 0x43) {
        return null; // 'fLaC'
      }

      int offset = 4;
      var isLast = false;
      final parsedPictures = <_ParsedPictureBlock>[];
      var hasIncompletePictureBlock = false;

      while (!isLast && offset + 4 <= bytes.length) {
        final header0 = bytes[offset];
        isLast = (header0 & 0x80) != 0;
        final type = header0 & 0x7F;
        final bodyLength =
            (bytes[offset + 1] << 16) |
            (bytes[offset + 2] << 8) |
            bytes[offset + 3];
        offset += 4;

        if (type == 6) {
          // PICTURE block
          if (offset + bodyLength > bytes.length) {
            hasIncompletePictureBlock = true;
            break;
          }

          final body = bytes.sublist(offset, offset + bodyLength);
          if (body.length >= 32) {
            final view = ByteData.sublistView(body);
            final picType = view.getUint32(0, Endian.big);

            var innerOffset = 4; // Skip picture type
            if (innerOffset + 4 <= body.length) {
              final mimeLength = view.getUint32(innerOffset, Endian.big);
              innerOffset += 4 + mimeLength;
              if (innerOffset + 4 <= body.length) {
                final descLength = view.getUint32(innerOffset, Endian.big);
                var desc = '';
                if (descLength > 0 &&
                    innerOffset + 4 + descLength <= body.length) {
                  try {
                    desc = utf8.decode(
                      body.sublist(
                        innerOffset + 4,
                        innerOffset + 4 + descLength,
                      ),
                      allowMalformed: true,
                    );
                  } catch (_) {}
                }
                innerOffset += 4 + descLength;
                innerOffset += 16; // Skip width, height, depth, colors
                if (innerOffset + 4 <= body.length) {
                  final dataLength = view.getUint32(innerOffset, Endian.big);
                  innerOffset += 4;
                  if (innerOffset + dataLength <= body.length) {
                    final imgBytes = body.sublist(
                      innerOffset,
                      innerOffset + dataLength,
                    );
                    if (targetPictureType != null &&
                        targetPictureType != 4 &&
                        picType == targetPictureType) {
                      return imgBytes;
                    }
                    if (targetPictureType == 4 && picType == 4) {
                      return imgBytes;
                    }
                    parsedPictures.add(
                      _ParsedPictureBlock(
                        picType: picType,
                        description: desc,
                        bytes: imgBytes,
                      ),
                    );
                  }
                }
              }
            }
          }
        }

        offset += bodyLength;
      }

      if (parsedPictures.isEmpty) return null;

      if (targetPictureType == 4) {
        return _selectBackArtwork(
          parsedPictures,
          hasIncompletePictureBlock: hasIncompletePictureBlock,
        );
      }

      return _selectFrontArtwork(
        parsedPictures,
        hasIncompletePictureBlock: hasIncompletePictureBlock,
      );
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'FlacArtworkExtractor.extractFromBytes failed',
      );
    }
    return null;
  }
}

/// Extractor for embedded ID3v2 APIC picture frames.
abstract final class Id3ArtworkExtractor {
  /// Extracts embedded picture bytes directly from an audio [File] containing ID3v2 metadata.
  static Future<Uint8List?> extract(
    File audioFile, {
    int? targetPictureType,
  }) async {
    try {
      if (!audioFile.existsSync()) return null;
      final raf = await audioFile.open();
      try {
        final length = await raf.length();
        if (length < 10) return null;
        final header = await raf.read(10);
        if (header.length < 10 ||
            header[0] != 0x49 ||
            header[1] != 0x44 ||
            header[2] != 0x33) {
          return null; // Not ID3
        }

        final tagSize =
            ((header[6] & 0x7F) << 21) |
            ((header[7] & 0x7F) << 14) |
            ((header[8] & 0x7F) << 7) |
            (header[9] & 0x7F);

        final fullTagLength = 10 + tagSize;
        await raf.setPosition(0);
        final readLen = math.min(
          length,
          math.min(fullTagLength, 20 * 1024 * 1024),
        );
        final tagBytes = await raf.read(readLen);
        return extractFromBytes(tagBytes, targetPictureType: targetPictureType);
      } finally {
        await raf.close();
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Id3ArtworkExtractor.extract failed',
      );
    }
    return null;
  }

  /// Extracts embedded picture bytes from in-memory ID3v2 [bytes].
  /// [targetPictureType] specifies the ID3v2 picture type:
  /// 3 = front cover, 4 = back cover. If null, returns the first picture frame.
  static Uint8List? extractFromBytes(
    Uint8List bytes, {
    int? targetPictureType,
  }) {
    try {
      if (bytes.length < 10) return null;
      if (bytes[0] != 0x49 || bytes[1] != 0x44 || bytes[2] != 0x33) {
        return null; // 'ID3'
      }

      final versionMajor = bytes[3]; // e.g. 2, 3, or 4
      if (versionMajor < 2 || versionMajor > 4) return null;

      final flags = bytes[5];
      final hasExtendedHeader = (flags & 0x40) != 0;

      final tagSize =
          ((bytes[6] & 0x7F) << 21) |
          ((bytes[7] & 0x7F) << 14) |
          ((bytes[8] & 0x7F) << 7) |
          (bytes[9] & 0x7F);

      final maxOffset = math.min(10 + tagSize, bytes.length);
      var offset = 10;
      final parsedPictures = <_ParsedPictureBlock>[];
      var hasIncompletePictureFrame = false;

      if (versionMajor == 2) {
        // ID3v2.2
        while (offset + 6 <= maxOffset) {
          if (offset + 6 > bytes.length) break;
          if (bytes[offset] == 0) break;
          final frameId = String.fromCharCodes(
            bytes.sublist(offset, offset + 3),
          );
          final frameSize =
              (bytes[offset + 3] << 16) |
              (bytes[offset + 4] << 8) |
              bytes[offset + 5];
          if (frameSize <= 0) break;

          final payloadStart = offset + 6;
          final payloadEnd = math.min(payloadStart + frameSize, bytes.length);

          if (frameId == 'PIC' && payloadStart < payloadEnd) {
            if (payloadStart + frameSize > bytes.length) {
              hasIncompletePictureFrame = true;
              break;
            }
            final payload = bytes.sublist(payloadStart, payloadEnd);
            if (payload.length > 5) {
              final picType = payload[4];
              final encoding = payload[0];
              var descEnd = 5;
              final descStart = 5;
              final isUtf16 = encoding == 1 || encoding == 2;
              if (isUtf16) {
                while (descEnd + 1 < payload.length) {
                  if (payload[descEnd] == 0 && payload[descEnd + 1] == 0) {
                    descEnd += 2;
                    break;
                  }
                  descEnd += 2;
                }
              } else {
                while (descEnd < payload.length && payload[descEnd] != 0) {
                  descEnd++;
                }
                if (descEnd < payload.length) descEnd++;
              }
              var desc = '';
              if (descEnd > descStart) {
                final rawDescBytes = payload.sublist(
                  descStart,
                  isUtf16
                      ? math.max(descStart, descEnd - 2)
                      : math.max(descStart, descEnd - 1),
                );
                desc = _decodeId3Text(rawDescBytes, encoding);
              }
              if (descEnd < payload.length) {
                final img = payload.sublist(descEnd);
                if (ArtworkExtractor.isValidImageBytes(img)) {
                  if (targetPictureType != null &&
                      targetPictureType != 4 &&
                      picType == targetPictureType) {
                    return img;
                  }
                  if (targetPictureType == 4 && picType == 4) {
                    return img;
                  }
                  parsedPictures.add(
                    _ParsedPictureBlock(
                      picType: picType,
                      description: desc,
                      bytes: img,
                    ),
                  );
                }
              }
            }
          }
          offset += 6 + frameSize;
        }

        if (parsedPictures.isEmpty) return null;
        if (targetPictureType == 4) {
          return _selectBackArtwork(
            parsedPictures,
            hasIncompletePictureBlock: hasIncompletePictureFrame,
          );
        }
        return _selectFrontArtwork(
          parsedPictures,
          hasIncompletePictureBlock: hasIncompletePictureFrame,
        );
      }

      if (hasExtendedHeader && offset + 4 <= maxOffset) {
        final extHeaderSize = versionMajor == 4
            ? (((bytes[offset] & 0x7F) << 21) |
                  ((bytes[offset + 1] & 0x7F) << 14) |
                  ((bytes[offset + 2] & 0x7F) << 7) |
                  (bytes[offset + 3] & 0x7F))
            : ((bytes[offset] << 24) |
                  (bytes[offset + 1] << 16) |
                  (bytes[offset + 2] << 8) |
                  bytes[offset + 3]);
        offset += extHeaderSize;
      }

      while (offset + 10 <= maxOffset) {
        if (offset + 10 > bytes.length) break;
        if (bytes[offset] == 0) break;
        final frameIdBytes = bytes.sublist(offset, offset + 4);
        final isValidAscii = frameIdBytes.every(
          (b) => (b >= 0x41 && b <= 0x5A) || (b >= 0x30 && b <= 0x39),
        );
        if (!isValidAscii) break;

        final frameId = String.fromCharCodes(frameIdBytes);
        final int frameSize = versionMajor == 4
            ? (((bytes[offset + 4] & 0x7F) << 21) |
                  ((bytes[offset + 5] & 0x7F) << 14) |
                  ((bytes[offset + 6] & 0x7F) << 7) |
                  (bytes[offset + 7] & 0x7F))
            : ((bytes[offset + 4] << 24) |
                  (bytes[offset + 5] << 16) |
                  (bytes[offset + 6] << 8) |
                  bytes[offset + 7]);

        if (frameSize <= 0) break;

        final payloadStart = offset + 10;
        final payloadEnd = math.min(payloadStart + frameSize, bytes.length);

        if (frameId == 'APIC') {
          if (payloadStart + frameSize > bytes.length) {
            hasIncompletePictureFrame = true;
            break;
          }

          if (payloadStart < payloadEnd) {
            final payload = bytes.sublist(payloadStart, payloadEnd);
            if (payload.length > 4) {
              final encoding = payload[0];
              var mimeEnd = 1;
              while (mimeEnd < payload.length && payload[mimeEnd] != 0) {
                mimeEnd++;
              }
              if (mimeEnd + 1 < payload.length) {
                final picType = payload[mimeEnd + 1];
                var descEnd = mimeEnd + 2;
                final descStart = mimeEnd + 2;
                final isUtf16 = encoding == 1 || encoding == 2;
                if (isUtf16) {
                  while (descEnd + 1 < payload.length) {
                    if (payload[descEnd] == 0 && payload[descEnd + 1] == 0) {
                      descEnd += 2;
                      break;
                    }
                    descEnd += 2;
                  }
                } else {
                  while (descEnd < payload.length && payload[descEnd] != 0) {
                    descEnd++;
                  }
                  if (descEnd < payload.length) descEnd++;
                }
                var desc = '';
                if (descEnd > descStart) {
                  final rawDescBytes = payload.sublist(
                    descStart,
                    isUtf16
                        ? math.max(descStart, descEnd - 2)
                        : math.max(descStart, descEnd - 1),
                  );
                  desc = _decodeId3Text(rawDescBytes, encoding);
                }
                if (descEnd < payload.length) {
                  final img = payload.sublist(descEnd);
                  if (ArtworkExtractor.isValidImageBytes(img)) {
                    if (targetPictureType != null &&
                        targetPictureType != 4 &&
                        picType == targetPictureType) {
                      return img;
                    }
                    if (targetPictureType == 4 && picType == 4) {
                      return img;
                    }
                    parsedPictures.add(
                      _ParsedPictureBlock(
                        picType: picType,
                        description: desc,
                        bytes: img,
                      ),
                    );
                  }
                }
              }
            }
          }
        }

        offset += 10 + frameSize;
      }

      if (parsedPictures.isEmpty) return null;
      if (targetPictureType == 4) {
        return _selectBackArtwork(
          parsedPictures,
          hasIncompletePictureBlock: hasIncompletePictureFrame,
        );
      }
      return _selectFrontArtwork(
        parsedPictures,
        hasIncompletePictureBlock: hasIncompletePictureFrame,
      );
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Id3ArtworkExtractor.extractFromBytes failed',
      );
    }
    return null;
  }
}
