// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:ember_audio/core/database/app_database.dart' as db;
import 'package:ember_audio/core/database/entity_mappers.dart';
import 'package:ember_audio/core/database/genre_mood_seeds.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/failure.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/connectivity_service.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/features/playlists/data/audio_mood_analyzer.dart';
import 'package:ember_audio/features/playlists/data/mood_background_service.dart';
import 'package:ember_audio/features/remote/data/services/remote_cache_manager.dart';
import 'package:ember_audio/features/remote/domain/repositories/remote_repository.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

/// Preset mapping for canonical genres to mood weight distributions.
const Map<String, Map<String, double>> kGenreMoodPresets = {
  'ambient': {
    'Focus': 0.85,
    'Relaxing': 0.90,
    'Melancholy': 0.40,
    'Aggressive': 0.05,
    'Energetic': 0.10,
    'Joyful': 0.30,
    'Romantic': 0.35,
    'Sad': 0.30,
  },
  'classical': {
    'Focus': 0.85,
    'Relaxing': 0.85,
    'Romantic': 0.60,
    'Melancholy': 0.40,
    'Aggressive': 0.10,
    'Energetic': 0.30,
    'Joyful': 0.45,
    'Sad': 0.35,
  },
  'lo-fi': {
    'Focus': 0.90,
    'Relaxing': 0.85,
    'Melancholy': 0.50,
    'Aggressive': 0.05,
    'Energetic': 0.20,
    'Joyful': 0.35,
    'Romantic': 0.45,
    'Sad': 0.35,
  },
  'downtempo': {
    'Focus': 0.80,
    'Relaxing': 0.85,
    'Melancholy': 0.50,
    'Aggressive': 0.05,
    'Energetic': 0.25,
    'Joyful': 0.30,
    'Romantic': 0.40,
    'Sad': 0.30,
  },
  'acoustic': {
    'Relaxing': 0.80,
    'Romantic': 0.70,
    'Melancholy': 0.50,
    'Focus': 0.65,
    'Aggressive': 0.05,
    'Energetic': 0.25,
    'Joyful': 0.50,
    'Sad': 0.45,
  },
  'metal': {
    'Aggressive': 0.90,
    'Energetic': 0.85,
    'Relaxing': 0.05,
    'Focus': 0.15,
    'Joyful': 0.15,
    'Melancholy': 0.30,
    'Romantic': 0.05,
    'Sad': 0.20,
  },
  'heavy metal': {
    'Aggressive': 0.95,
    'Energetic': 0.90,
    'Relaxing': 0.05,
    'Focus': 0.10,
    'Joyful': 0.10,
    'Melancholy': 0.25,
    'Romantic': 0.05,
    'Sad': 0.20,
  },
  'hard rock': {
    'Aggressive': 0.85,
    'Energetic': 0.85,
    'Relaxing': 0.10,
    'Focus': 0.20,
    'Joyful': 0.30,
    'Melancholy': 0.20,
    'Romantic': 0.15,
    'Sad': 0.15,
  },
  'punk': {
    'Aggressive': 0.90,
    'Energetic': 0.90,
    'Relaxing': 0.05,
    'Focus': 0.10,
    'Joyful': 0.30,
    'Melancholy': 0.15,
    'Romantic': 0.05,
    'Sad': 0.15,
  },
  'grunge': {
    'Aggressive': 0.85,
    'Energetic': 0.75,
    'Melancholy': 0.70,
    'Sad': 0.55,
    'Relaxing': 0.10,
    'Focus': 0.20,
    'Joyful': 0.15,
    'Romantic': 0.10,
  },
  'rock': {
    'Energetic': 0.75,
    'Aggressive': 0.60,
    'Joyful': 0.45,
    'Focus': 0.35,
    'Relaxing': 0.20,
    'Melancholy': 0.30,
    'Romantic': 0.25,
    'Sad': 0.20,
  },
  'alternative': {
    'Melancholy': 0.60,
    'Energetic': 0.60,
    'Focus': 0.50,
    'Aggressive': 0.45,
    'Relaxing': 0.35,
    'Joyful': 0.40,
    'Romantic': 0.30,
    'Sad': 0.40,
  },
  'dance': {
    'Energetic': 0.90,
    'Joyful': 0.80,
    'Aggressive': 0.30,
    'Relaxing': 0.10,
    'Focus': 0.25,
    'Melancholy': 0.10,
    'Romantic': 0.30,
    'Sad': 0.05,
  },
  'disco': {
    'Joyful': 0.85,
    'Energetic': 0.85,
    'Relaxing': 0.20,
    'Romantic': 0.50,
    'Aggressive': 0.10,
    'Focus': 0.20,
    'Melancholy': 0.10,
    'Sad': 0.05,
  },
  'electronic': {
    'Energetic': 0.80,
    'Focus': 0.60,
    'Joyful': 0.60,
    'Aggressive': 0.35,
    'Relaxing': 0.30,
    'Melancholy': 0.25,
    'Romantic': 0.25,
    'Sad': 0.15,
  },
  'techno': {
    'Energetic': 0.85,
    'Focus': 0.65,
    'Aggressive': 0.50,
    'Relaxing': 0.15,
    'Joyful': 0.40,
    'Melancholy': 0.20,
    'Romantic': 0.15,
    'Sad': 0.10,
  },
  'house': {
    'Energetic': 0.85,
    'Joyful': 0.75,
    'Focus': 0.55,
    'Relaxing': 0.25,
    'Aggressive': 0.25,
    'Melancholy': 0.15,
    'Romantic': 0.40,
    'Sad': 0.10,
  },
  'hip hop': {
    'Energetic': 0.75,
    'Aggressive': 0.60,
    'Focus': 0.45,
    'Joyful': 0.50,
    'Relaxing': 0.30,
    'Romantic': 0.35,
    'Melancholy': 0.30,
    'Sad': 0.20,
  },
  'trap': {
    'Aggressive': 0.75,
    'Energetic': 0.80,
    'Focus': 0.40,
    'Relaxing': 0.15,
    'Joyful': 0.30,
    'Melancholy': 0.25,
    'Romantic': 0.15,
    'Sad': 0.20,
  },
  'pop': {
    'Joyful': 0.80,
    'Energetic': 0.75,
    'Romantic': 0.60,
    'Relaxing': 0.30,
    'Focus': 0.35,
    'Melancholy': 0.25,
    'Aggressive': 0.15,
    'Sad': 0.20,
  },
  'jazz': {
    'Relaxing': 0.80,
    'Romantic': 0.75,
    'Focus': 0.70,
    'Joyful': 0.50,
    'Melancholy': 0.40,
    'Energetic': 0.35,
    'Aggressive': 0.05,
    'Sad': 0.25,
  },
  'blues': {
    'Melancholy': 0.75,
    'Sad': 0.70,
    'Relaxing': 0.60,
    'Romantic': 0.50,
    'Energetic': 0.40,
    'Focus': 0.45,
    'Joyful': 0.30,
    'Aggressive': 0.20,
  },
  'soul': {
    'Romantic': 0.80,
    'Joyful': 0.65,
    'Relaxing': 0.65,
    'Melancholy': 0.50,
    'Sad': 0.45,
    'Energetic': 0.50,
    'Focus': 0.45,
    'Aggressive': 0.05,
  },
  'r&b': {
    'Romantic': 0.85,
    'Relaxing': 0.65,
    'Joyful': 0.60,
    'Energetic': 0.55,
    'Melancholy': 0.45,
    'Sad': 0.40,
    'Focus': 0.45,
    'Aggressive': 0.10,
  },
  'reggae': {
    'Relaxing': 0.85,
    'Joyful': 0.75,
    'Energetic': 0.55,
    'Romantic': 0.50,
    'Focus': 0.50,
    'Melancholy': 0.20,
    'Aggressive': 0.10,
    'Sad': 0.15,
  },
  'folk': {
    'Relaxing': 0.75,
    'Melancholy': 0.60,
    'Sad': 0.55,
    'Romantic': 0.55,
    'Focus': 0.60,
    'Joyful': 0.45,
    'Energetic': 0.30,
    'Aggressive': 0.05,
  },
};

/// Orchestrates background and on-demand ML audio mood analysis for tracks.
///
/// Supports local files, cached remote files, and lightweight byte-range streaming
/// for uncached remote tracks. Persists computed mood scores to [db.AppDatabase.trackMoodScores].
@lazySingleton
class MoodScoringService {
  /// Creates a mood scoring service with core database and analyzer dependencies.
  MoodScoringService(this._database, this._analyzer)
    : _remoteRepository = null,
      _remoteCacheManager = null,
      _settingsRepository = null,
      _connectivityService = null,
      _httpClient = null;

  /// Test constructor allowing explicit injection of optional mocks.
  @visibleForTesting
  MoodScoringService.forTesting(
    this._database,
    this._analyzer, {
    RemoteRepository? remoteRepository,
    RemoteCacheManager? remoteCacheManager,
    SettingsRepository? settingsRepository,
    ConnectivityService? connectivityService,
    http.Client? httpClient,
  }) : _remoteRepository = remoteRepository,
       _remoteCacheManager = remoteCacheManager,
       _settingsRepository = settingsRepository,
       _connectivityService = connectivityService,
       _httpClient = httpClient;

  final db.AppDatabase _database;
  final AudioMoodAnalyzer _analyzer;
  final RemoteRepository? _remoteRepository;
  final RemoteCacheManager? _remoteCacheManager;
  final SettingsRepository? _settingsRepository;
  final ConnectivityService? _connectivityService;
  final http.Client? _httpClient;

  int _consecutiveRemoteNetworkFailures = 0;
  DateTime? _remoteProbeBackoffUntil;

  RemoteRepository? get _effectiveRemoteRepo =>
      _remoteRepository ??
      (getIt.isRegistered<RemoteRepository>()
          ? getIt<RemoteRepository>()
          : null);

  RemoteCacheManager get _effectiveCacheManager =>
      _remoteCacheManager ??
      (getIt.isRegistered<RemoteCacheManager>()
          ? getIt<RemoteCacheManager>()
          : const RemoteCacheManager());

  SettingsRepository? get _effectiveSettingsRepo =>
      _settingsRepository ??
      (getIt.isRegistered<SettingsRepository>()
          ? getIt<SettingsRepository>()
          : null);

  ConnectivityService get _effectiveConnectivity =>
      _connectivityService ??
      (getIt.isRegistered<ConnectivityService>()
          ? getIt<ConnectivityService>()
          : ConnectivityService());

  http.Client get _effectiveHttpClient => _httpClient ?? http.Client();

  /// Analyzes up to [limit] unanalyzed library tracks in the background.
  ///
  /// Returns the count of tracks successfully scored.
  Future<Result<int>> analyzeUnanalyzedTracks({
    int limit = 50,
    void Function(int processed, int total)? onProgress,
  }) async {
    try {
      final unanalyzed = await _database
          .customSelect(
            '''
            SELECT t.*
            FROM tracks t
            LEFT JOIN track_mood_scores tms ON t.id = tms.track_id
            WHERE tms.track_id IS NULL
              AND t.delete_at_ms IS NULL
              AND t.is_corrupted = 0
            LIMIT ?
            ''',
            variables: [Variable.withInt(limit)],
            readsFrom: {_database.tracks, _database.trackMoodScores},
          )
          .get();

      // debugPrint('[MoodService] Query found ${unanalyzed.length} unanalyzed track(s)');
      if (unanalyzed.isEmpty) {
        return const Success(0);
      }

      var processed = 0;
      final total = unanalyzed.length;

      for (final row in unanalyzed) {
        if (MoodBackgroundService.isStreamingActive) {
          break;
        }
        final trackRow = _database.tracks.map(row.data);
        // debugPrint('[MoodService] Analyzing track: "${trackRow.title}" (${trackRow.id})');
        final scores = await _scoreTrack(trackRow);

        if (scores != null && scores.isNotEmpty) {
          final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
          await _database.batch((b) {
            for (final entry in scores.entries) {
              b.customStatement(
                '''
                INSERT OR REPLACE INTO track_mood_scores (track_id, mood, score, analyzed_at_ms)
                VALUES (?, ?, ?, ?)
                ''',
                [trackRow.id, entry.key, entry.value, nowMs],
              );
            }
          });
          processed++;
          // debugPrint('[MoodService] Saved mood scores for "${trackRow.title}": Joyful=${scores['Joyful']?.toStringAsFixed(2)}, Relaxing=${scores['Relaxing']?.toStringAsFixed(2)}, Energetic=${scores['Energetic']?.toStringAsFixed(2)}');
        } else if (scores == null) {
          // debugPrint('[MoodService] Deferred remote track "${trackRow.title}" (network/offline policy)');
        }

        onProgress?.call(processed, total);
        // Yield briefly to event loop so UI rendering and gestures remain smooth
        await Future<void>.delayed(const Duration(milliseconds: 16));
      }

      // debugPrint('[MoodService] Completed batch. Successfully scored $processed / $total track(s)');
      return Success(processed);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'MoodScoringService.analyzeUnanalyzedTracks failed',
      );
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  /// Analyzes and stores mood scores for a single track identified by [trackId].
  Future<Result<Map<String, double>>> analyzeTrack(String trackId) async {
    try {
      final track = await (_database.select(
        _database.tracks,
      )..where((t) => t.id.equals(trackId))).getSingleOrNull();

      if (track == null) {
        return const ErrorResult(NotFoundFailure('Track not found'));
      }

      final scores =
          await _scoreTrack(track) ?? AudioMoodAnalyzer.zeroMoodScores();

      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      await _database.batch((b) {
        for (final entry in scores.entries) {
          b.customStatement(
            '''
            INSERT OR REPLACE INTO track_mood_scores (track_id, mood, score, analyzed_at_ms)
            VALUES (?, ?, ?, ?)
            ''',
            [track.id, entry.key, entry.value, nowMs],
          );
        }
      });

      return Success(scores);
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'MoodScoringService.analyzeTrack failed ($trackId)',
      );
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  /// Returns whether there are non-corrupted library tracks awaiting mood analysis.
  Future<bool> hasUnanalyzedTracks() async {
    try {
      final row = await _database
          .customSelect(
            '''
            SELECT COUNT(*) AS c
            FROM tracks t
            LEFT JOIN track_mood_scores tms ON t.id = tms.track_id
            WHERE tms.track_id IS NULL
              AND t.delete_at_ms IS NULL
              AND t.is_corrupted = 0
            ''',
            readsFrom: {_database.tracks, _database.trackMoodScores},
          )
          .getSingleOrNull();

      return (row?.read<int>('c') ?? 0) > 0;
    } catch (_) {
      return false;
    }
  }

  /// Evaluates and extracts mood scores for a track.
  ///
  /// Returns `null` if analysis should be deferred (e.g. cellular data restriction),
  /// or a valid map of scores (acoustic, genre fallback, or zero scores).
  Future<Map<String, double>?> _scoreTrack(db.Track trackRow) async {
    final path = trackRow.path;
    final isRemote =
        trackRow.source == db.TrackSource.remote ||
        path.startsWith('remote://') ||
        path.startsWith('http://') ||
        path.startsWith('https://');

    // 1. Local Track: direct file analysis
    if (!isRemote) {
      final scores = await _analyzer.analyzeFile(
        path,
        knownDuration: Duration(milliseconds: trackRow.durationMs),
      );
      if (scores.isNotEmpty) return scores;
    } else {
      // 2. Remote Track: check local cache first
      final cacheManager = _effectiveCacheManager;
      final trackEntity = EntityMappers.trackFromRow(trackRow);
      final isCached = await cacheManager.isTrackCached(trackEntity);

      if (isCached) {
        final pathUri = Uri.tryParse(path);
        final serverId = (pathUri != null && pathUri.scheme == 'remote')
            ? pathUri.host
            : '';
        final remotePath =
            trackRow.remotePath ??
            path.replaceFirst(RegExp(r'^remote:\/\/[^\/]+\/'), '');
        final cacheFile = await cacheManager.getCacheFile(serverId, remotePath);
        if (cacheFile.existsSync() && cacheFile.lengthSync() > 0) {
          final scores = await _analyzer.analyzeFile(
            cacheFile.path,
            knownDuration: Duration(milliseconds: trackRow.durationMs),
          );
          if (scores.isNotEmpty) return scores;
        }
      }

      // 3. Remote Track Uncached: Check network policy before byte-range fetching
      final settingsResult = await _effectiveSettingsRepo?.getSettings();
      final settings = settingsResult is Success<PlayerSettingsEntity>
          ? settingsResult.value
          : null;
      final wifiOnly = settings?.downloadOverWifiOnly ?? true;
      final conn = _effectiveConnectivity;

      if (conn.isOffline) {
        return null; // Defer until device is online
      }
      if (wifiOnly && !conn.isWifi) {
        return null; // Defer until connected to Wi-Fi
      }

      // Respect backoff window after repeated server timeouts/network errors
      // so we don't hammer a rate-limited or unreachable remote server.
      if (_remoteProbeBackoffUntil != null &&
          DateTime.now().isBefore(_remoteProbeBackoffUntil!)) {
        return null;
      }

      // Fetch 512 KB chunk over HTTP Range / stream
      final remoteRepo = _effectiveRemoteRepo;
      if (remoteRepo != null) {
        try {
          final uriRes = await remoteRepo.getPlayableUri(trackEntity);
          if (uriRes.isSuccess) {
            final uri = (uriRes as Success<String>).value;
            if (uri.startsWith('http://') || uri.startsWith('https://')) {
              final chunkRes = await _fetchRemoteAudioChunk(uri);
              if (chunkRes.isNetworkError) {
                _consecutiveRemoteNetworkFailures++;
                if (_consecutiveRemoteNetworkFailures >= 3) {
                  _remoteProbeBackoffUntil = DateTime.now().add(
                    const Duration(seconds: 60),
                  );
                  _consecutiveRemoteNetworkFailures = 0;
                }
                return null; // Defer track until server responds normally
              }
              _consecutiveRemoteNetworkFailures = 0;
              final chunkBytes = chunkRes.bytes;
              if (chunkBytes != null && chunkBytes.length >= 8192) {
                final format =
                    chunkRes.detectedFormat ??
                    (trackRow.format.isNotEmpty ? trackRow.format : 'mp3');
                final scores = await _analyzer.analyzeBytes(
                  chunkBytes,
                  format: format,
                );
                if (scores.isNotEmpty) return scores;
              }
            } else if (File(uri).existsSync()) {
              final scores = await _analyzer.analyzeFile(
                uri,
                knownDuration: Duration(milliseconds: trackRow.durationMs),
              );
              if (scores.isNotEmpty) return scores;
            }
          }
        } catch (e, stack) {
          if (!_isNetworkOrTimeoutError(e)) {
            CrashlyticsService.recordNonFatal(
              e,
              stack,
              reason:
                  'MoodScoringService: remote chunk probe failed for ${trackRow.id}',
            );
          }
        }
      }
    }

    // 4. Metadata Fallback: infer moods from assigned genres
    final genres = await _getGenresForTrack(trackRow.id);
    final genreScores = _calculateGenreMoodScores(genres);
    if (genreScores.isNotEmpty) {
      return genreScores;
    }

    // 5. Unanalyzable track: record 0.0 scores so it doesn't loop or poison playlists
    return AudioMoodAnalyzer.zeroMoodScores();
  }

  static bool _isNetworkOrTimeoutError(Object error) {
    return error is TimeoutException ||
        error is SocketException ||
        error is http.ClientException ||
        error is HandshakeException ||
        error is HttpException;
  }

  /// Resolves the actual audio format from HTTP `Content-Type` or stream query parameters
  /// (e.g. Subsonic `format=mp3` transcoding), so transcoded MP3 bytes are never saved as `.m4a`.
  @visibleForTesting
  static String? resolveStreamFormat(Uri uri, String? contentType) {
    final ct = (contentType ?? '').toLowerCase();
    if (ct.contains('audio/mpeg') || ct.contains('audio/mp3')) return 'mp3';
    if (ct.contains('audio/mp4') ||
        ct.contains('audio/x-m4a') ||
        ct.contains('audio/aac')) {
      return 'm4a';
    }
    if (ct.contains('audio/flac') || ct.contains('audio/x-flac')) return 'flac';
    if (ct.contains('audio/ogg')) return 'ogg';
    if (ct.contains('audio/opus')) return 'opus';
    if (ct.contains('audio/wav') || ct.contains('audio/x-wav')) return 'wav';

    final queryFmt = uri.queryParameters['format']?.trim().toLowerCase();
    if (queryFmt != null && queryFmt.isNotEmpty && queryFmt != 'raw') {
      return queryFmt;
    }
    return null;
  }

  /// Downloads the first 512 KB of an audio stream using an HTTP Range header.
  Future<({Uint8List? bytes, String? detectedFormat, bool isNetworkError})>
  _fetchRemoteAudioChunk(String streamUrl) async {
    final client = _effectiveHttpClient;
    final shouldClose = _httpClient == null;
    try {
      final uri = Uri.parse(streamUrl);
      final request = http.Request('GET', uri)
        ..headers['Range'] = 'bytes=0-524287'; // 512 KB (~32s at 128 kbps)
      final streamedResponse = await client
          .send(request)
          .timeout(const Duration(seconds: 8));

      if (streamedResponse.statusCode >= 500 ||
          streamedResponse.statusCode == 429) {
        return (bytes: null, detectedFormat: null, isNetworkError: true);
      }
      if (streamedResponse.statusCode != 200 &&
          streamedResponse.statusCode != 206) {
        return (bytes: null, detectedFormat: null, isNetworkError: false);
      }

      final contentType = streamedResponse.headers['content-type'] ?? '';
      final lowerCt = contentType.toLowerCase();
      if (lowerCt.contains('json') ||
          lowerCt.contains('html') ||
          lowerCt.contains('xml') ||
          lowerCt.startsWith('text/')) {
        return (bytes: null, detectedFormat: null, isNetworkError: false);
      }

      final detectedFormat = resolveStreamFormat(uri, contentType);
      final builder = BytesBuilder(copy: false);
      await for (final chunk in streamedResponse.stream.timeout(
        const Duration(seconds: 8),
      )) {
        builder.add(chunk);
        if (builder.length >= 524288) {
          break;
        }
      }
      final bytes = builder.takeBytes();
      return (
        bytes: bytes.isNotEmpty ? bytes : null,
        detectedFormat: detectedFormat,
        isNetworkError: false,
      );
    } catch (e, stack) {
      final isNet = _isNetworkOrTimeoutError(e);
      if (!isNet) {
        CrashlyticsService.recordNonFatal(
          e,
          stack,
          reason:
              'MoodScoringService._fetchRemoteAudioChunk failed ($streamUrl)',
        );
      }
      return (bytes: null, detectedFormat: null, isNetworkError: isNet);
    } finally {
      if (shouldClose) {
        client.close();
      }
    }
  }

  /// Retrieves canonical genres associated with a track from SQLite.
  Future<List<String>> _getGenresForTrack(String trackId) async {
    try {
      final rows = await _database
          .customSelect(
            '''
            SELECT g.name
            FROM track_genres tg
            JOIN genres g ON g.id = tg.genre_id
            WHERE tg.track_id = ?
            ''',
            variables: [Variable.withString(trackId)],
            readsFrom: {_database.trackGenres, _database.genres},
          )
          .get();
      return rows.map((r) => r.read<String>('name')).toList();
    } catch (_) {
      return const [];
    }
  }

  /// Derives mood scores from canonical musical genres.
  Map<String, double> _calculateGenreMoodScores(List<String> genres) {
    if (genres.isEmpty) return const {};

    final accumulated = <String, double>{};
    final counts = <String, int>{};

    for (final genre in genres) {
      final gLower = genre.trim().toLowerCase();
      for (final entry in kGenreMoodPresets.entries) {
        if (gLower == entry.key || gLower.contains(entry.key)) {
          for (final moodEntry in entry.value.entries) {
            accumulated[moodEntry.key] =
                (accumulated[moodEntry.key] ?? 0.0) + moodEntry.value;
            counts[moodEntry.key] = (counts[moodEntry.key] ?? 0) + 1;
          }
          break;
        }
      }
    }

    if (accumulated.isEmpty) return const {};

    final result = <String, double>{};
    for (final mood in kMoods) {
      final count = counts[mood] ?? 0;
      if (count > 0) {
        final avg = (accumulated[mood] ?? 0.0) / count;
        result[mood] = ((avg * 100).round()) / 100.0;
      } else {
        result[mood] = 0.20;
      }
    }
    return result;
  }
}
