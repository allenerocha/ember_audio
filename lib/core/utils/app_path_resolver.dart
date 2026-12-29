// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Utility to resolve file paths across iOS app sandbox container shifts.
abstract final class AppPathResolver {
  static String? _cachedDocsPath;

  /// Retrieves and caches the Application Documents Directory path.
  static Future<String> getDocsPath() async {
    if (_cachedDocsPath != null) return _cachedDocsPath!;
    final dir = await getApplicationDocumentsDirectory();
    _cachedDocsPath = dir.path;
    return _cachedDocsPath!;
  }

  static final Map<String, String> _resolvedPathCache = {};

  /// Sets the cached Documents Directory path directly.
  static void setDocsPath(String path) {
    _cachedDocsPath = path;
    _resolvedPathCache.clear();
  }

  /// Synchronously returns the cached Documents Directory path, if available.
  static String? get cachedDocsPath => _cachedDocsPath;

  /// Generates a filesystem-safe filename for an artist, preserving Unicode characters
  /// (such as Japanese, Chinese, Cyrillic, or accented letters) while stripping characters
  /// that are illegal or problematic in filesystem path names across iOS, macOS, Android, Windows, and Linux.
  static String safeArtistName(String artistName) {
    final sanitized = artistName
        .trim()
        .replaceAll(RegExp(r'[/\\:*?"<>|\x00-\x1F]'), '_')
        .replaceAll(RegExp(r'[\. ]+$'), '');
    return sanitized.isEmpty ? 'unknown_artist' : sanitized;
  }

  static bool _isUriScheme(String path) {
    return path.startsWith('remote://') ||
        path.startsWith('http://') ||
        path.startsWith('https://') ||
        path.startsWith('sftp://') ||
        path.startsWith('content://') ||
        path.startsWith('asset://');
  }

  /// Resolves an absolute file path, auto-correcting iOS sandbox container UUID shifts.
  ///
  /// On iOS, the sandbox container UUID changes between builds and re-installs:
  /// e.g. `/var/mobile/Containers/Data/Application/<OLD_UUID>/Documents/library/song.mp3`
  /// becomes `/var/mobile/Containers/Data/Application/<NEW_UUID>/Documents/library/song.mp3`.
  ///
  /// This operation performs pure in-memory string re-anchoring with zero disk I/O,
  /// keeping repository streams and UI frames completely non-blocking.
  static String resolve(String rawPath, {String? docsPath}) {
    if (rawPath.isEmpty) return rawPath;

    // Fast-path: Skip URI schemes to avoid any path operations on remote tracks
    if (_isUriScheme(rawPath)) return rawPath;

    final activeDocs = docsPath ?? _cachedDocsPath;
    if (activeDocs == null || activeDocs.isEmpty) return rawPath;

    // Fast-path: Check memoized cache
    if (docsPath == null) {
      final cached = _resolvedPathCache[rawPath];
      if (cached != null) return cached;
    }

    // Fast-path: If the path already points to activeDocs, return immediately
    if (rawPath.startsWith(activeDocs)) {
      if (docsPath == null) {
        if (_resolvedPathCache.length > 5000) _resolvedPathCache.clear();
        _resolvedPathCache[rawPath] = rawPath;
      }
      return rawPath;
    }

    // Resolve Documents path shift using POSIX joining for mobile sandbox paths
    const docsMarker = '/Documents/';
    final docsIndex = rawPath.indexOf(docsMarker);
    if (docsIndex != -1 &&
        (_isSandboxPath(rawPath) || !p.isAbsolute(rawPath))) {
      final relativePath = rawPath.substring(docsIndex + docsMarker.length);
      final reanchored = p.posix.join(activeDocs, relativePath);
      if (docsPath == null) {
        if (_resolvedPathCache.length > 5000) _resolvedPathCache.clear();
        _resolvedPathCache[rawPath] = reanchored;
      }
      return reanchored;
    }

    // Resolve Library path shift (e.g. Caches or Application Support)
    const libMarker = '/Library/';
    final libIndex = rawPath.indexOf(libMarker);
    if (libIndex != -1 && _isSandboxPath(rawPath)) {
      final parentDir = Directory(activeDocs).parent.path.replaceAll('\\', '/');
      final relativePath = rawPath.substring(libIndex + libMarker.length);
      final reanchored = p.posix.join(parentDir, 'Library', relativePath);
      if (docsPath == null) {
        if (_resolvedPathCache.length > 5000) _resolvedPathCache.clear();
        _resolvedPathCache[rawPath] = reanchored;
      }
      return reanchored;
    }

    // Resolve tmp / Caches shift
    const tmpMarker = '/tmp/';
    final tmpIndex = rawPath.indexOf(tmpMarker);
    if (tmpIndex != -1 && _isSandboxPath(rawPath)) {
      final parentDir = Directory(activeDocs).parent.path.replaceAll('\\', '/');
      final relativePath = rawPath.substring(tmpIndex + tmpMarker.length);
      final reanchored = p.posix.join(parentDir, 'tmp', relativePath);
      if (docsPath == null) {
        if (_resolvedPathCache.length > 5000) _resolvedPathCache.clear();
        _resolvedPathCache[rawPath] = reanchored;
      }
      return reanchored;
    }

    if (docsPath == null) {
      if (_resolvedPathCache.length > 5000) _resolvedPathCache.clear();
      _resolvedPathCache[rawPath] = rawPath;
    }
    return rawPath;
  }

  static bool _isSandboxPath(String path) {
    return path.contains('/Containers/Data/Application/') ||
        path.contains('/var/mobile/Containers/') ||
        path.contains('/private/var/mobile/Containers/') ||
        path.contains('/Containers/Shared/AppGroup/') ||
        path.contains('/data/user/') ||
        path.contains('/data/data/');
  }

  /// Checks if a file exists on disk, resolving iOS container UUID shifts if necessary.
  static bool fileExists(String rawPath, {String? docsPath}) {
    if (rawPath.isEmpty || _isUriScheme(rawPath)) return false;
    final resolved = resolve(rawPath, docsPath: docsPath);
    return File(resolved).existsSync();
  }
}
