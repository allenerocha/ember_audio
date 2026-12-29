// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';
import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:home_widget/home_widget.dart';
import 'package:injectable/injectable.dart';

/// Pushes playback state and theme colors to native home screen widgets.
@lazySingleton
class HomeWidgetSyncService {
  /// Creates the sync service.
  HomeWidgetSyncService();

  bool _initialized = false;
  AppThemePalette _palette = AppThemePalette.of(.ember);

  String? _lastTitle;
  String? _lastArtist;
  bool? _lastIsPlaying;
  int? _lastPositionMs;
  int? _lastDurationMs;
  bool? _lastIsExplicit;
  bool? _lastIsHighQuality;
  String? _lastArtworkPath;
  String? _lastQueueFingerprint;
  String? _lastThemeFingerprint;

  Future<void>? _inFlight;
  _PendingHomeWidgetSync? _pending;

  /// Ensures App Group / widget channel is configured.
  Future<void> ensureInitialized({AppThemePalette? initialPalette}) async {
    if (_initialized) {
      return;
    }
    await HomeWidget.setAppGroupId(AppConstants.appGroupId);
    _initialized = true;
    if (initialPalette != null) {
      _palette = initialPalette;
    }
    final wroteTheme = await _writeThemeIfChanged(_palette);
    if (wroteTheme) {
      await _updateWidget();
    }
  }

  /// Persists theme color tokens for native widget rendering.
  Future<void> syncTheme(AppThemePalette palette) async {
    _palette = palette;
    await ensureInitialized(initialPalette: palette);
    final wroteTheme = await _writeThemeIfChanged(palette);
    if (wroteTheme) {
      await _updateWidget();
    }
  }

  /// Writes playback metadata and requests a widget redraw.
  ///
  /// When [includePosition] is false, position/duration ticks are skipped so
  /// background audio does not thrash App Group I/O and `updateWidget`.
  Future<void> sync({
    required Track? track,
    required bool isPlaying,
    required Duration position,
    required Duration duration,
    List<Track>? queue,
    bool includePosition = true,
  }) {
    _pending = _PendingHomeWidgetSync(
      track: track,
      isPlaying: isPlaying,
      position: position,
      duration: duration,
      queue: queue,
      includePosition: includePosition,
    );
    return _drain();
  }

  Future<void> _drain() async {
    if (_inFlight != null) {
      return _inFlight!;
    }
    final done = Completer<void>();
    _inFlight = done.future;
    try {
      while (_pending != null) {
        final next = _pending!;
        _pending = null;
        await _syncOnce(next);
      }
    } finally {
      _inFlight = null;
      done.complete();
    }
  }

  Future<void> _syncOnce(_PendingHomeWidgetSync request) async {
    await ensureInitialized();
    var changed = false;
    // Position-only dirty flag — writing position is fine, but alone it should
    // not force a full widget redraw while the home screen is not visible.
    var positionOnlyChanged = false;

    final track = request.track;
    final title = track?.title ?? '';
    final artist = track?.artist ?? '';
    final positionMs = request.position.inMilliseconds;
    final durationMs = request.duration.inMilliseconds;
    final isExplicit = track?.isExplicit ?? false;
    final isHighQuality = track?.isHighQuality ?? false;
    final rawArtPath = track?.artworkPath != null
        ? AppPathResolver.resolve(track!.artworkPath!)
        : '';
    final artPath = (rawArtPath.isNotEmpty && File(rawArtPath).existsSync())
        ? rawArtPath
        : '';

    if (_lastTitle != title) {
      await HomeWidget.saveWidgetData<String>('title', title);
      _lastTitle = title;
      changed = true;
    }
    if (_lastArtist != artist) {
      await HomeWidget.saveWidgetData<String>('artist', artist);
      _lastArtist = artist;
      changed = true;
    }
    if (_lastIsPlaying != request.isPlaying) {
      await HomeWidget.saveWidgetData<bool>('isPlaying', request.isPlaying);
      _lastIsPlaying = request.isPlaying;
      changed = true;
    }
    if (request.includePosition) {
      if (_lastPositionMs != positionMs) {
        await HomeWidget.saveWidgetData<int>('positionMs', positionMs);
        _lastPositionMs = positionMs;
        positionOnlyChanged = true;
      }
      if (_lastDurationMs != durationMs) {
        await HomeWidget.saveWidgetData<int>('durationMs', durationMs);
        _lastDurationMs = durationMs;
        changed = true;
      }
    }
    if (_lastIsExplicit != isExplicit) {
      await HomeWidget.saveWidgetData<bool>('isExplicit', isExplicit);
      _lastIsExplicit = isExplicit;
      changed = true;
    }
    if (_lastIsHighQuality != isHighQuality) {
      await HomeWidget.saveWidgetData<bool>('isHighQuality', isHighQuality);
      _lastIsHighQuality = isHighQuality;
      changed = true;
    }

    if (changed) {
      try {
        await HomeWidget.saveWidgetData<String>(
          'explicitPath',
          'assets/png/explicit.png',
        );
        await HomeWidget.saveWidgetData<String>(
          'highQualityPath',
          'assets/png/high_quality.png',
        );
      } catch (error, stack) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'HomeWidget asset path save failed',
        );
      }
    }

    if (_lastArtworkPath != artPath) {
      await HomeWidget.saveWidgetData<String>('artworkPath', artPath);
      _lastArtworkPath = artPath;
      changed = true;
    }

    // Only rewrite queue keys when a queue snapshot is provided. Callers that
    // omit it (e.g. theme-only sync) must not clear an already-written queue.
    final queue = request.queue;
    if (queue != null) {
      final upcoming = queue;
      final count = upcoming.length > 3 ? 3 : upcoming.length;
      final queueFingerprint = StringBuffer('$count');
      for (var i = 0; i < count; i++) {
        final item = upcoming[i];
        queueFingerprint.write(
          '|${item.id}:${item.title}:${item.artist}:${item.isExplicit}:${item.isHighQuality}',
        );
      }
      final queueKey = queueFingerprint.toString();
      if (_lastQueueFingerprint != queueKey) {
        await HomeWidget.saveWidgetData<int>('queueLength', count);
        for (var i = 0; i < count; i++) {
          final item = upcoming[i];
          await HomeWidget.saveWidgetData<String>(
            'queue_${i}_title',
            item.title,
          );
          await HomeWidget.saveWidgetData<String>(
            'queue_${i}_artist',
            item.artist,
          );
          await HomeWidget.saveWidgetData<bool>(
            'queue_${i}_isExplicit',
            item.isExplicit,
          );
          await HomeWidget.saveWidgetData<bool>(
            'queue_${i}_isHighQuality',
            item.isHighQuality,
          );
        }
        _lastQueueFingerprint = queueKey;
        changed = true;
      }
    }

    final wroteTheme = await _writeThemeIfChanged(_palette);
    if (wroteTheme) {
      changed = true;
    }

    // Redraw for metadata, artwork, playing state, theme, or position changes.
    if (changed || positionOnlyChanged) {
      await _updateWidget();
    }
  }

  Future<void> _updateWidget() async {
    try {
      await HomeWidget.updateWidget(
        name: AppConstants.homeWidgetName,
        iOSName: AppConstants.homeWidgetName,
        androidName: AppConstants.homeWidgetName,
        qualifiedAndroidName: AppConstants.homeWidgetAndroidQualifiedName,
      );
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'HomeWidget updateWidget failed',
      );
    }
  }

  Future<bool> _writeThemeIfChanged(AppThemePalette palette) async {
    final fingerprint =
        '${palette.scheme.name}|${palette.primaryHex}|${palette.secondaryHex}|'
        '${palette.accentHex}|${palette.backgroundHex}|${palette.surfaceHex}|'
        '${palette.onSurfaceHex}';
    if (_lastThemeFingerprint == fingerprint) {
      return false;
    }
    await HomeWidget.saveWidgetData<String>('themeScheme', palette.scheme.name);
    await HomeWidget.saveWidgetData<String>('themePrimary', palette.primaryHex);
    await HomeWidget.saveWidgetData<String>(
      'themeSecondary',
      palette.secondaryHex,
    );
    await HomeWidget.saveWidgetData<String>('themeAccent', palette.accentHex);
    await HomeWidget.saveWidgetData<String>(
      'themeBackground',
      palette.backgroundHex,
    );
    await HomeWidget.saveWidgetData<String>('themeSurface', palette.surfaceHex);
    await HomeWidget.saveWidgetData<String>(
      'themeOnSurface',
      palette.onSurfaceHex,
    );
    _lastThemeFingerprint = fingerprint;
    return true;
  }
}

class _PendingHomeWidgetSync {
  const _PendingHomeWidgetSync({
    required this.track,
    required this.isPlaying,
    required this.position,
    required this.duration,
    required this.queue,
    required this.includePosition,
  });

  final Track? track;
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final List<Track>? queue;
  final bool includePosition;
}
