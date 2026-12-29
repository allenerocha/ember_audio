// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:material_ui/material_ui.dart';

/// Renders a composite pie/grid cover widget for playlists or albums
/// using at most 4 distinct artwork images.
class ArtworkPie extends StatelessWidget {
  /// Creates an artwork pie widget.
  const ArtworkPie({
    super.key,
    required this.artworkPaths,
    this.size,
    this.fallbackIcon = Icons.queue_music,
    this.borderRadius = 8.0,
    this.isCircle = false,
    this.cacheMultiplier = 2.0,
  });

  /// In-memory cache for fast synchronous existence checks without repeating OS syscalls.
  static final Map<String, bool> _existenceCache = {};

  /// Clears the in-memory file existence cache.
  static void clearCache() => _existenceCache.clear();

  /// Evicts a specific path from the existence cache.
  static void evict(String path) => _existenceCache.remove(path);

  static bool _cachedExists(String path) {
    final cached = _existenceCache[path];
    if (cached != null) return cached;
    if (_existenceCache.length > 500) {
      _existenceCache.clear();
    }
    final exists = File(path).existsSync();
    _existenceCache[path] = exists;
    return exists;
  }

  /// Returns true when [path] is an HTTP(S) network image URL.
  static bool isNetworkUrl(String path) =>
      path.startsWith('http://') || path.startsWith('https://');

  /// Returns a canonical key for deduplicating artwork paths and URLs.
  ///
  /// Strips volatile Subsonic auth query parameters (`t`, `s`) so multiple
  /// tracks referencing the same remote cover with different per-millisecond
  /// auth salts collapse to a single artwork identity.
  static String normalizeArtworkIdentity(String rawPath) {
    final trimmed = rawPath.trim();
    if (!isNetworkUrl(trimmed)) return trimmed;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasQuery) return trimmed;
    if (!uri.queryParameters.containsKey('t') &&
        !uri.queryParameters.containsKey('s')) {
      return trimmed;
    }
    final filtered = Map<String, String>.from(uri.queryParameters)
      ..remove('t')
      ..remove('s');
    return uri.replace(queryParameters: filtered).toString();
  }

  /// List of candidate artwork file paths or HTTP(S) URLs.
  final List<String> artworkPaths;

  /// Optional square dimension (width and height).
  final double? size;

  /// Fallback icon if no valid artwork paths exist.
  final IconData fallbackIcon;

  /// Corner radius when [isCircle] is false.
  final double borderRadius;

  /// Whether to clip as a circle (e.g. for avatars).
  final bool isCircle;

  /// Multiplier applied to [size] for [Image.file] decode cache.
  /// Use device pixel ratio for sharp tiles; keep ~2 for small list avatars.
  final double cacheMultiplier;

  @override
  Widget build(BuildContext context) {
    // Extract unique local paths and HTTP(S) URLs, filtering non-image URI schemes
    // and capping candidates to avoid UI isolate stalls on large playlists.
    final validPaths = <String>[];
    final seenIdentities = <String>{};
    final localCandidates = <String>[];
    var scannedCandidates = 0;

    for (final rawPath in artworkPaths) {
      final trimmed = rawPath.trim();
      if (trimmed.isEmpty) continue;
      if (trimmed.startsWith('remote://') ||
          trimmed.startsWith('sftp://') ||
          trimmed.startsWith('content://')) {
        continue;
      }
      final identity = normalizeArtworkIdentity(trimmed);
      if (!seenIdentities.add(identity)) continue;
      scannedCandidates++;

      if (isNetworkUrl(trimmed)) {
        validPaths.add(trimmed);
        if (validPaths.length == 4) {
          break;
        }
      } else {
        localCandidates.add(trimmed);
      }

      if (scannedCandidates >= 16) {
        break;
      }
    }

    if (validPaths.length < 4) {
      final resolvedLocalPaths = <String>{};
      for (final rawPath in localCandidates) {
        final resolvedPath = _resolveThumbnailPath(rawPath);
        if (resolvedLocalPaths.add(resolvedPath) &&
            _cachedExists(resolvedPath)) {
          validPaths.add(resolvedPath);
          if (validPaths.length == 4) {
            break;
          }
        }
      }
    }

    Widget content;
    if (validPaths.isEmpty) {
      content = _buildFallback(context);
    } else if (validPaths.length == 1) {
      content = _buildQuad(context, validPaths.first, isSingle: true);
    } else if (validPaths.length == 2) {
      content = Column(
        children: [
          Expanded(child: _buildQuad(context, validPaths[0])),
          Expanded(child: _buildQuad(context, validPaths[1])),
        ],
      );
    } else if (validPaths.length == 3) {
      content = Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(child: _buildQuad(context, validPaths[0])),
                Expanded(child: _buildQuad(context, validPaths[1])),
              ],
            ),
          ),
          Expanded(child: _buildQuad(context, validPaths[2])),
        ],
      );
    } else {
      // Exactly 4 unique pictures in 2x2 grid
      content = Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(child: _buildQuad(context, validPaths[0])),
                Expanded(child: _buildQuad(context, validPaths[1])),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(child: _buildQuad(context, validPaths[2])),
                Expanded(child: _buildQuad(context, validPaths[3])),
              ],
            ),
          ),
        ],
      );
    }

    BorderRadius clipRadius;
    if (isCircle) {
      clipRadius = BorderRadius.circular(size != null ? size! / 2 : 999);
    } else {
      clipRadius = BorderRadius.circular(borderRadius);
    }

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: isCircle ? null : clipRadius,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
      ),
      child: content,
    );
  }

  /// Check if a small or large thumbnail derivative exists for the artwork path to save memory.
  String _resolveThumbnailPath(String originalPath) {
    if (originalPath.contains('_128.jpg') ||
        originalPath.contains('_64.jpg') ||
        originalPath.contains('_512.jpg') ||
        originalPath.contains('_2048.jpg')) {
      return originalPath;
    }
    if (!_cachedExists(originalPath)) return originalPath;

    // Check sibling thumbnails or database thumbnail patterns
    final file = File(originalPath);
    final parentDir = file.parent.path;
    final baseName = file.uri.pathSegments.last;
    final dotIdx = baseName.lastIndexOf('.');
    final nameWithoutExt = dotIdx >= 0
        ? baseName.substring(0, dotIdx)
        : baseName;

    final candidate128 = '$parentDir/${nameWithoutExt}_128.jpg';
    if (_cachedExists(candidate128)) {
      return candidate128;
    }
    final smallCandidate = '$parentDir/${nameWithoutExt}_64.jpg';
    if (_cachedExists(smallCandidate)) {
      return smallCandidate;
    }
    final largeCandidate = '$parentDir/${nameWithoutExt}_512.jpg';
    if (_cachedExists(largeCandidate)) {
      return largeCandidate;
    }

    return originalPath;
  }

  Widget _buildFallback(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Center(
        child: Icon(
          fallbackIcon,
          size: size != null ? size! * 0.5 : 24,
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }

  Widget _buildQuad(
    BuildContext context,
    String path, {
    bool isSingle = false,
  }) {
    final cacheSize = size != null
        ? (size! * cacheMultiplier).ceil().clamp(128, 2048)
        : null;
    Widget onError(BuildContext ctx, Object error, StackTrace? stackTrace) =>
        isSingle
        ? _buildFallback(ctx)
        : Container(color: Theme.of(ctx).colorScheme.surfaceContainerHigh);

    if (isNetworkUrl(path)) {
      return SizedBox.expand(
        child: Image.network(
          path,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          cacheWidth: cacheSize,
          cacheHeight: cacheSize,
          errorBuilder: onError,
        ),
      );
    }

    return SizedBox.expand(
      child: Image.file(
        File(path),
        fit: BoxFit.cover,
        gaplessPlayback: true,
        cacheWidth: cacheSize,
        cacheHeight: cacheSize,
        errorBuilder: onError,
      ),
    );
  }
}

/// Preview of ArtworkPie with fallback icon.
@ComponentPreview(name: 'ArtworkPie - Fallback Icon')
Widget artworkPieFallbackPreview() {
  return const ArtworkPie(artworkPaths: [], size: 160);
}

/// Preview of ArtworkPie with circle avatar shape.
@ComponentPreview(name: 'ArtworkPie - Circle Shape')
Widget artworkPieCirclePreview() {
  return const ArtworkPie(artworkPaths: [], size: 160, isCircle: true);
}
