// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:collection';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image/image.dart' as img;
import 'package:injectable/injectable.dart';

import 'package:material_color_utilities/material_color_utilities.dart';

class _ExtractSeedInput {
  final Uint8List bytes;
  _ExtractSeedInput(this.bytes);
}

/// Service for extracting dominant seed color from artwork and pre-generating palettes for upcoming tracks in the queue.
@LazySingleton()
class DynamicThemeService {
  static const _maxCacheEntries = 32;

  final LinkedHashMap<String, AppThemePalette> _cache =
      LinkedHashMap<String, AppThemePalette>();

  /// Preloads theme palettes for upcoming tracks in the queue.
  Future<void> preloadQueue(List<Track> queue, Brightness brightness) async {
    for (final track in queue.take(3)) {
      if (!_cache.containsKey(track.id)) {
        await getPaletteForTrack(track, brightness);
      }
    }
  }

  /// Gets or generates theme palette for a track immediately.
  Future<AppThemePalette> getPaletteForTrack(
    Track? track,
    Brightness brightness,
  ) async {
    if (track == null) {
      return _buildFallbackPalette(brightness);
    }

    final cached = _cache.remove(track.id);
    if (cached != null) {
      // Move to MRU position.
      _cache[track.id] = cached;
      return cached;
    }

    final artworkPath =
        track.smallArtworkPath ?? track.mediumArtworkPath ?? track.artworkPath;
    if (artworkPath == null || artworkPath.isEmpty) {
      final fallback = _buildFallbackPalette(brightness);
      _put(track.id, fallback);
      return fallback;
    }

    final file = File(artworkPath);
    if (!file.existsSync()) {
      final fallback = _buildFallbackPalette(brightness);
      _put(track.id, fallback);
      return fallback;
    }

    try {
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        final fallback = _buildFallbackPalette(brightness);
        _put(track.id, fallback);
        return fallback;
      }

      final seedRgb = await Isolate.run(
        () => _extractSeedColorRgb(_ExtractSeedInput(bytes)),
      );
      final seedColor = Color.fromARGB(255, seedRgb[0], seedRgb[1], seedRgb[2]);
      final palette = generatePaletteFromSeed(
        seedColor: seedColor,
        brightness: brightness,
      );
      _put(track.id, palette);
      return palette;
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'getPaletteForTrack failed for ${track.id}',
      );
      final fallback = _buildFallbackPalette(brightness);
      _put(track.id, fallback);
      return fallback;
    }
  }

  /// Evicts the cached theme palette for [trackId].
  void invalidate(String trackId) {
    _cache.remove(trackId);
  }

  /// Clears all cached theme palettes.
  void clearCache() {
    _cache.clear();
  }

  void _put(String id, AppThemePalette palette) {
    _cache.remove(id);
    _cache[id] = palette;
    while (_cache.length > _maxCacheEntries) {
      _cache.remove(_cache.keys.first);
    }
  }

  static Future<List<int>> _extractSeedColorRgb(_ExtractSeedInput input) async {
    final decoded = img.decodeImage(input.bytes);
    if (decoded == null) {
      return [13, 148, 136]; // Default teal
    }

    // Downsample for rapid extraction
    final resized = img.copyResize(decoded, width: 64, height: 64);
    final pixels = <int>[];
    for (final pixel in resized) {
      final r = pixel.r.toInt();
      final g = pixel.g.toInt();
      final b = pixel.b.toInt();
      final a = pixel.a.toInt();
      final argb = (a << 24) | (r << 16) | (g << 8) | b;
      pixels.add(argb);
    }

    final quantizerResult = await QuantizerCelebi().quantize(pixels, 128);
    final rankedColors = Score.score(quantizerResult.colorToCount);
    if (rankedColors.isEmpty) {
      return [13, 148, 136]; // Default teal
    }
    final topColor = rankedColors.first;
    final r = (topColor >> 16) & 0xFF;
    final g = (topColor >> 8) & 0xFF;
    final b = topColor & 0xFF;
    return [r, g, b];
  }

  static AppThemePalette generatePaletteFromSeed({
    required Color seedColor,
    required Brightness brightness,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    return AppThemePalette(
      scheme: .dynamic,
      displayName: 'Dynamic',
      brightness: brightness,
      primary: colorScheme.primary,
      secondary: colorScheme.secondary,
      accent: colorScheme.tertiary,
      background: colorScheme.surface,
      surface: colorScheme.surfaceContainer,
      onSurface: colorScheme.onSurface,
      error: colorScheme.error,
    );
  }

  static AppThemePalette _buildFallbackPalette(Brightness brightness) {
    return generatePaletteFromSeed(
      seedColor: const Color(0xFF0D9488),
      brightness: brightness,
    );
  }
}
