// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'dart:isolate';

import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:image/image.dart' as img;
import 'package:injectable/injectable.dart';

class _CompositeIsolateInput {
  final List<String> artworkPaths;
  final String targetPath;

  _CompositeIsolateInput({
    required this.artworkPaths,
    required this.targetPath,
  });
}

/// Service for generating a composite cover image file (at most 4 distinct pictures)
/// for playlists or albums.
@LazySingleton()
class CompositeArtworkService {
  /// Generates a composite cover file at [targetPath] from up to 4 distinct artwork paths.
  Future<File?> generateCompositeCover({
    required List<String> artworkPaths,
    required String targetPath,
  }) async {
    // Filter and limit to at most 4 distinct artwork file paths
    final validPaths = <String>[];
    for (final path in artworkPaths) {
      final trimmed = path.trim();
      if (trimmed.isNotEmpty &&
          !validPaths.contains(trimmed) &&
          File(trimmed).existsSync()) {
        validPaths.add(trimmed);
        if (validPaths.length == 4) {
          // Strictly cap at at most 4 different pictures
          break;
        }
      }
    }

    if (validPaths.isEmpty) {
      return null;
    }

    // If only 1 picture, copy/resize to targetPath in isolate
    if (validPaths.length == 1) {
      try {
        final sourcePath = validPaths.first;
        await Isolate.run(() {
          final sourceFile = File(sourcePath);
          if (!sourceFile.existsSync()) return;
          final bytes = sourceFile.readAsBytesSync();
          final decoded = img.decodeImage(bytes);
          if (decoded != null) {
            final resized = img.copyResize(
              decoded,
              width: 512,
              height: 512,
              interpolation: img.Interpolation.average,
            );
            final jpgBytes = img.encodeJpg(resized, quality: 85);
            File(targetPath).writeAsBytesSync(jpgBytes);
          }
        });
        final destFile = File(targetPath);
        if (destFile.existsSync() && destFile.lengthSync() > 0) {
          return destFile;
        }
      } catch (error, stack) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'generateCompositeCover single image resize failed',
        );
      }
      return null;
    }

    // 2 to 4 distinct pictures: Render 2x2 composite in isolate
    try {
      await Isolate.run(
        () => _createCompositeImage(
          _CompositeIsolateInput(
            artworkPaths: validPaths,
            targetPath: targetPath,
          ),
        ),
      );

      final targetFile = File(targetPath);
      if (targetFile.existsSync() && targetFile.lengthSync() > 0) {
        return targetFile;
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'generateCompositeCover 2x2 composite failed',
      );
    }

    return null;
  }

  static void _createCompositeImage(_CompositeIsolateInput input) {
    final paths = input.artworkPaths;
    if (paths.isEmpty) {
      return;
    }

    // 2 to 4 unique pictures -> map to 4 quadrants (256x256 each)
    final q0Path = paths[0];
    final q1Path = paths[1];
    final q2Path = paths.length > 2 ? paths[2] : paths[0];
    final q3Path = paths.length > 3 ? paths[3] : paths[1];

    final quadPaths = [q0Path, q1Path, q2Path, q3Path];

    final composite = img.Image(width: 512, height: 512);
    // Fill with default background color
    img.fill(composite, color: img.ColorRgb8(30, 30, 30));

    final quadCoords = [
      const Point(0, 0),
      const Point(256, 0),
      const Point(0, 256),
      const Point(256, 256),
    ];

    for (var i = 0; i < 4; i++) {
      try {
        final bytes = File(quadPaths[i]).readAsBytesSync();
        final decoded = img.decodeImage(bytes);
        if (decoded != null) {
          final quadResized = img.copyResize(
            decoded,
            width: 256,
            height: 256,
            interpolation: img.Interpolation.average,
          );
          img.compositeImage(
            composite,
            quadResized,
            dstX: quadCoords[i].x,
            dstY: quadCoords[i].y,
          );
        }
      } catch (_) {}
    }

    final jpgBytes = img.encodeJpg(composite, quality: 85);
    File(input.targetPath).writeAsBytesSync(jpgBytes);
  }
}

class Point {
  final int x;
  final int y;
  const Point(this.x, this.y);
}
