// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:math';
import 'package:drift/drift.dart';
import 'package:ember_audio/core/database/app_database.dart' hide Track;
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/connectivity_service.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/features/scrobbling/data/services/lastfm_client.dart';
import 'package:ember_audio/features/scrobbling/data/services/listenbrainz_client.dart';
import 'package:ember_audio/features/scrobbling/data/services/scrobble_credential_store.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:uuid/uuid.dart';

/// Central coordinator for Last.fm and ListenBrainz scrobbling.
class ScrobbleService {
  /// Creates the scrobble service.
  ScrobbleService(
    this._database,
    this._credentialStore,
    this._lastFmClient,
    this._listenBrainzClient,
    this._connectivityService,
    SettingsRepository settingsRepository,
  ) {
    _settingsSub = settingsRepository.watchSettings().listen((s) {
      _settings = s;
    });
    _connectivitySub = _connectivityService.onConnectivityChanged.listen((
      offline,
    ) {
      if (!offline) {
        unawaited(flushQueue());
      }
    });
  }

  final AppDatabase _database;
  final ScrobbleCredentialStore _credentialStore;
  final LastFmClient _lastFmClient;
  final ListenBrainzClient _listenBrainzClient;
  final ConnectivityService _connectivityService;

  PlayerSettingsEntity _settings = PlayerSettingsEntity.defaults;
  StreamSubscription<PlayerSettingsEntity>? _settingsSub;
  StreamSubscription<bool>? _connectivitySub;

  String? _currentTrackId;
  int _playbackStartSeconds = 0;
  bool _hasScrobbledCurrentTrack = false;
  bool _isFlushing = false;

  static const _uuid = Uuid();

  /// Updates current settings entity.
  void updateSettings(PlayerSettingsEntity settings) {
    _settings = settings;
  }

  /// Evaluates whether network conditions allow immediate transmission.
  bool _isNetworkAllowed() {
    if (_connectivityService.isOffline) return false;
    if (_settings.scrobbleWifiOnly && !_connectivityService.isWifi) {
      return false;
    }
    return true;
  }

  /// Disposes active subscriptions.
  void dispose() {
    _settingsSub?.cancel();
    _connectivitySub?.cancel();
  }

  /// Called when a track begins playing.
  Future<void> onTrackPlaybackStarted(Track track) async {
    _currentTrackId = track.id;
    _playbackStartSeconds =
        DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    _hasScrobbledCurrentTrack = false;

    // Skip podcasts if user preference disables podcast scrobbling
    if (track.isPodcast && !_settings.scrobblePodcasts) {
      return;
    }

    if (!_isNetworkAllowed()) {
      return;
    }

    final artist = track.artist.trim();
    final title = track.title.trim();
    final album = track.album.trim();

    if (artist.isEmpty || title.isEmpty) return;

    if (_settings.lastFmEnabled) {
      unawaited(() async {
        try {
          final cred = await _credentialStore.getLastFmCredential();
          if (cred != null) {
            await _lastFmClient.updateNowPlaying(
              artist: artist,
              track: title,
              album: album.isNotEmpty ? album : null,
              sessionKey: cred.sessionKey,
            );
          }
        } catch (error, stack) {
          CrashlyticsService.recordNonFatal(
            error,
            stack,
            reason: 'Last.fm updateNowPlaying failed',
          );
        }
      }());
    }

    if (_settings.listenBrainzEnabled) {
      unawaited(() async {
        try {
          final cred = await _credentialStore.getListenBrainzCredential();
          if (cred != null && cred.token.isNotEmpty) {
            await _listenBrainzClient.submitPlayingNow(
              artist: artist,
              track: title,
              album: album.isNotEmpty ? album : null,
              userToken: cred.token,
            );
          }
        } catch (error, stack) {
          CrashlyticsService.recordNonFatal(
            error,
            stack,
            reason: 'ListenBrainz submitPlayingNow failed',
          );
        }
      }());
    }
  }

  /// Evaluates elapsed progress and triggers scrobble when threshold reached.
  Future<void> onTrackPlaybackProgress(Track track, Duration position) async {
    if (_currentTrackId != track.id || _hasScrobbledCurrentTrack) {
      return;
    }

    // Minimum track duration required for scrobbling is 30 seconds
    if (track.durationMs < 30000) {
      return;
    }

    // Check podcast preference
    if (track.isPodcast && !_settings.scrobblePodcasts) {
      return;
    }

    // Neither service enabled
    if (!_settings.lastFmEnabled && !_settings.listenBrainzEnabled) {
      return;
    }

    // 50% of track length or 240 seconds (4 minutes), whichever is shorter
    final thresholdMs = min(track.durationMs ~/ 2, 240000);
    if (position.inMilliseconds >= thresholdMs) {
      _hasScrobbledCurrentTrack = true;
      await _scrobbleTrack(track, _playbackStartSeconds);
    }
  }

  /// Submits scrobble to active services or persists to offline queue.
  Future<void> _scrobbleTrack(Track track, int timestampSeconds) async {
    final artist = track.artist.trim();
    final title = track.title.trim();
    final album = track.album.trim();
    final durationMs = track.durationMs;

    if (artist.isEmpty || title.isEmpty) return;

    final networkAllowed = _isNetworkAllowed();

    // Last.fm
    if (_settings.lastFmEnabled) {
      final cred = await _credentialStore.getLastFmCredential();
      if (cred != null) {
        if (networkAllowed) {
          try {
            await _lastFmClient.scrobble(
              artist: artist,
              track: title,
              album: album.isNotEmpty ? album : null,
              timestampSeconds: timestampSeconds,
              durationSeconds: durationMs > 0 ? durationMs ~/ 1000 : null,
              sessionKey: cred.sessionKey,
            );
          } catch (error) {
            // On failure, cache to offline queue
            await _queuePendingScrobble(
              service: 'lastfm',
              trackTitle: title,
              artistName: artist,
              albumName: album.isNotEmpty ? album : null,
              durationMs: durationMs,
              timestampMs: timestampSeconds * 1000,
            );
          }
        } else {
          await _queuePendingScrobble(
            service: 'lastfm',
            trackTitle: title,
            artistName: artist,
            albumName: album.isNotEmpty ? album : null,
            durationMs: durationMs,
            timestampMs: timestampSeconds * 1000,
          );
        }
      }
    }

    // ListenBrainz
    if (_settings.listenBrainzEnabled) {
      final cred = await _credentialStore.getListenBrainzCredential();
      if (cred != null && cred.token.isNotEmpty) {
        if (networkAllowed) {
          try {
            await _listenBrainzClient.submitSingle(
              artist: artist,
              track: title,
              album: album.isNotEmpty ? album : null,
              listenedAtSeconds: timestampSeconds,
              durationMs: durationMs,
              userToken: cred.token,
            );
          } catch (error) {
            // On failure, cache to offline queue
            await _queuePendingScrobble(
              service: 'listenbrainz',
              trackTitle: title,
              artistName: artist,
              albumName: album.isNotEmpty ? album : null,
              durationMs: durationMs,
              timestampMs: timestampSeconds * 1000,
            );
          }
        } else {
          await _queuePendingScrobble(
            service: 'listenbrainz',
            trackTitle: title,
            artistName: artist,
            albumName: album.isNotEmpty ? album : null,
            durationMs: durationMs,
            timestampMs: timestampSeconds * 1000,
          );
        }
      }
    }
  }

  /// Inserts a pending scrobble entry into local database.
  Future<void> _queuePendingScrobble({
    required String service,
    required String trackTitle,
    required String artistName,
    String? albumName,
    required int durationMs,
    required int timestampMs,
  }) async {
    try {
      final id = 'scrobble_${_uuid.v4()}';
      await _database.insertPendingScrobble(
        PendingScrobblesCompanion.insert(
          id: id,
          service: service,
          trackTitle: trackTitle,
          artistName: artistName,
          albumName: Value(albumName),
          durationMs: durationMs,
          timestampMs: timestampMs,
          createdAtMs: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Failed to queue pending scrobble',
      );
    }
  }

  /// Flushes pending offline scrobbles to their respective remote services.
  /// Returns the count of successfully submitted scrobbles.
  Future<int> flushQueue() async {
    if (_isFlushing || !_isNetworkAllowed()) return 0;
    _isFlushing = true;
    int flushedCount = 0;

    try {
      final pendingList = await _database.getPendingScrobbles();
      if (pendingList.isEmpty) return 0;

      final lastFmCred = await _credentialStore.getLastFmCredential();
      final lbCred = await _credentialStore.getListenBrainzCredential();

      for (final item in pendingList) {
        if (!_isNetworkAllowed()) break;

        bool success = false;
        try {
          if (item.service == 'lastfm' &&
              _settings.lastFmEnabled &&
              lastFmCred != null) {
            await _lastFmClient.scrobble(
              artist: item.artistName,
              track: item.trackTitle,
              album: item.albumName,
              timestampSeconds: item.timestampMs ~/ 1000,
              durationSeconds: item.durationMs ~/ 1000,
              sessionKey: lastFmCred.sessionKey,
            );
            success = true;
          } else if (item.service == 'listenbrainz' &&
              _settings.listenBrainzEnabled &&
              lbCred != null &&
              lbCred.token.isNotEmpty) {
            await _listenBrainzClient.submitSingle(
              artist: item.artistName,
              track: item.trackTitle,
              album: item.albumName,
              listenedAtSeconds: item.timestampMs ~/ 1000,
              durationMs: item.durationMs,
              userToken: lbCred.token,
            );
            success = true;
          }
        } catch (_) {
          await _database.incrementPendingScrobbleRetry(item.id);
        }

        if (success) {
          await _database.deletePendingScrobble(item.id);
          flushedCount++;
        }
      }
    } finally {
      _isFlushing = false;
    }

    return flushedCount;
  }

  /// Stream of pending offline scrobbles count.
  Stream<int> watchPendingCount() => _database.watchPendingScrobblesCount();
}
