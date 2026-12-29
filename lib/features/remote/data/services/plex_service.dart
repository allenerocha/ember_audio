// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/services/download_storage_guard.dart';
import 'package:ember_audio/features/library/data/media_duration_reader.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:ember_audio/features/remote/data/services/subsonic_service.dart';

/// Client service for communicating with Plex Media Server REST APIs.
class PlexService {
  const PlexService();

  static const String clientName = 'EmberAudio';

  /// Normalizes server URL.
  String _normalizeUrl(String host, int port) {
    var url = host.trim();
    if (url.contains('://')) {
      final schemeEnd = url.indexOf('://');
      final scheme = url.substring(0, schemeEnd).toLowerCase();
      if (scheme != 'http' && scheme != 'https') {
        throw FormatException(
          'Invalid URL scheme "$scheme". Server address must start with http:// or https://',
        );
      }
    } else {
      final defaultScheme = port == 443 ? 'https' : 'http';
      url = '$defaultScheme://$url';
    }
    final uri = Uri.parse(url);
    final scheme = uri.scheme;
    final hostname = uri.host;
    if (hostname.isEmpty) {
      throw const FormatException('Invalid server address: missing hostname');
    }
    final effectivePort = (uri.hasPort && uri.port != 80 && uri.port != 443)
        ? uri.port
        : (port > 0 ? port : 32400);
    final path = uri.path.endsWith('/')
        ? uri.path.substring(0, uri.path.length - 1)
        : uri.path;

    if (effectivePort == 80 || effectivePort == 443) {
      return '$scheme://$hostname$path';
    }
    return '$scheme://$hostname:$effectivePort$path';
  }

  /// Builds standard Plex headers.
  Map<String, String> _headers(String token) {
    return {
      'Accept': 'application/json',
      'X-Plex-Token': token.trim(),
      'X-Plex-Client-Identifier': 'ember_audio_mobile',
      'X-Plex-Product': clientName,
    };
  }

  /// Public download headers (token + client identity).
  Map<String, String> downloadHeaders(String token) => _headers(token);

  /// Resolves the media part download URL for [itemKey].
  ///
  /// When [quality] is lossy, returns a Plex music transcode URL targeting
  /// MP3 at the configured bitrate instead of the original part file.
  Future<String?> resolveDownloadUrl(
    RemoteServer server,
    String token,
    String itemKey, {
    AudioQuality quality = AudioQuality.lossless,
    http.Client? client,
  }) async {
    if (quality.isLossy) {
      return buildTranscodeUrl(server, token, itemKey, quality: quality);
    }

    final ownsClient = client == null;
    final httpClient = client ?? http.Client();
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final cleanKey = _cleanRatingKey(itemKey);
      final metaUri = Uri.parse('$baseUrl/library/metadata/$cleanKey');
      final metaResp = await httpClient
          .get(metaUri, headers: _headers(token))
          .timeout(const Duration(seconds: 10));
      if (metaResp.statusCode != 200) {
        return null;
      }

      final data = json.decode(metaResp.body);
      final container = data['MediaContainer'];
      final metadata = (container?['Metadata'] as List?)?.first;
      final mediaList = metadata?['Media'] as List?;
      final partKey = mediaList?.first?['Part']?.first?['key']?.toString();
      if (partKey == null) {
        return null;
      }
      return '$baseUrl$partKey';
    } on Object catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Plex resolveDownloadUrl failed ($itemKey)',
      );
      return null;
    } finally {
      if (ownsClient) {
        httpClient.close();
      }
    }
  }

  /// Tests connection to Plex server via `/identity` or `/library/sections`.
  Future<bool> ping(RemoteServer server, String token) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final uri = Uri.parse('$baseUrl/library/sections');
      final response = await http
          .get(uri, headers: _headers(token))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return true;
      }
      throw HttpException(
        'HTTP ${response.statusCode}: ${response.reasonPhrase ?? 'Error'}',
      );
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Plex ping failed for ${server.host}',
      );
      rethrow;
    }
  }

  /// Lists entries in Plex music libraries / sections / albums.
  Future<List<RemoteEntry>> listEntries(
    RemoteServer server,
    String token,
    String? remotePath,
  ) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);

      // Root level: fetch all music library sections.
      if (remotePath == null || remotePath.isEmpty || remotePath == '/') {
        final uri = Uri.parse('$baseUrl/library/sections');
        final response = await http
            .get(uri, headers: _headers(token))
            .timeout(const Duration(seconds: 15));
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final container = data['MediaContainer'];
          final directories = container?['Directory'] as List?;
          final entries = <RemoteEntry>[];

          if (directories != null) {
            for (final dir in directories) {
              if (dir['type'] == 'artist' || dir['type'] == 'music') {
                final key = dir['key']?.toString() ?? '';
                final title = dir['title']?.toString() ?? 'Music Library';
                entries.add(
                  RemoteEntry(
                    name: title,
                    path: 'section:$key',
                    isDirectory: true,
                  ),
                );
              }
            }
          }
          return entries;
        }
        throw HttpException(
          'HTTP ${response.statusCode}: ${response.reasonPhrase ?? 'Error'}',
        );
      }

      // Section level: `section:1` -> fetch all artists or albums in section.
      if (remotePath.startsWith('section:')) {
        final sectionKey = remotePath.substring(8);
        final uri = Uri.parse(
          '$baseUrl/library/sections/$sectionKey/all?type=10',
        ); // Type 10 = Track
        final response = await http
            .get(uri, headers: _headers(token))
            .timeout(const Duration(seconds: 15));

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final container = data['MediaContainer'];
          final metadata = container?['Metadata'] as List?;
          final entries = <RemoteEntry>[];

          if (metadata != null) {
            for (final item in metadata) {
              final title = item['title']?.toString() ?? 'Unknown';
              final ratingKey = item['ratingKey']?.toString() ?? '';
              final type = item['type']?.toString();
              final isDir = type == 'artist' || type == 'album';

              entries.add(
                RemoteEntry(
                  name: title,
                  path: 'item:$ratingKey',
                  isDirectory: isDir,
                ),
              );
            }
          }
          return entries;
        }
        throw HttpException(
          'HTTP ${response.statusCode}: ${response.reasonPhrase ?? 'Error'}',
        );
      }

      // Item level: `item:1234` -> fetch children / tracks for album/artist.
      if (remotePath.startsWith('item:')) {
        final ratingKey = _cleanRatingKey(remotePath);
        final uri = Uri.parse('$baseUrl/library/metadata/$ratingKey/children');
        final response = await http
            .get(uri, headers: _headers(token))
            .timeout(const Duration(seconds: 15));

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final container = data['MediaContainer'];
          final metadata = container?['Metadata'] as List?;
          final entries = <RemoteEntry>[];

          if (metadata != null) {
            for (final item in metadata) {
              final title = item['title']?.toString() ?? 'Unknown Track';
              final key = item['ratingKey']?.toString() ?? '';
              final type = item['type']?.toString();
              final isDir = type == 'artist' || type == 'album';

              int? size;
              int? bitrate;
              int? sampleRate;
              int? bitDepth;
              String? format;
              String ext = 'mp3';
              final mediaList = item['Media'] as List?;
              if (mediaList != null && mediaList.isNotEmpty) {
                final media = mediaList.first;
                final containerStr = media['container']?.toString() ?? '';
                final audioCodec = media['audioCodec']?.toString() ?? '';
                if (audioCodec.isNotEmpty) {
                  format = audioCodec;
                } else if (containerStr.isNotEmpty) {
                  format = containerStr;
                }
                if (containerStr.isNotEmpty) {
                  ext = containerStr;
                }
                if (media['bitrate'] != null) {
                  bitrate = int.tryParse(media['bitrate'].toString());
                }
                if (media['audioSampleRate'] != null) {
                  sampleRate = int.tryParse(
                    media['audioSampleRate'].toString(),
                  );
                }
                final bd = media['bitDepth'] ?? media['audioBitDepth'];
                if (bd != null) {
                  bitDepth = int.tryParse(bd.toString());
                }
                final partList = media['Part'] as List?;
                if (partList != null && partList.isNotEmpty) {
                  final file =
                      partList.first['file']?.toString() ??
                      partList.first['key']?.toString() ??
                      '';
                  final fileExt = p.extension(file).replaceFirst('.', '');
                  if (fileExt.isNotEmpty) {
                    ext = fileExt;
                    format ??= fileExt;
                  }
                  size = partList.first['size'] != null
                      ? int.tryParse(partList.first['size'].toString())
                      : null;
                }
              }

              final entryPath = isDir ? 'item:$key' : 'item:$key.$ext';

              entries.add(
                RemoteEntry(
                  name: title,
                  path: entryPath,
                  isDirectory: isDir,
                  size: size,
                  bitrate: bitrate,
                  sampleRate: sampleRate,
                  bitDepth: bitDepth,
                  format: isDir ? null : (format ?? ext),
                ),
              );
            }
          }
          return entries;
        }
        throw HttpException(
          'HTTP ${response.statusCode}: ${response.reasonPhrase ?? 'Error'}',
        );
      }

      return [];
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Plex listEntries failed ($remotePath)',
      );
      rethrow;
    }
  }

  String _cleanRatingKey(String key) {
    var clean = key;
    if (clean.startsWith('item:')) {
      clean = clean.substring(5);
    } else if (clean.startsWith('section:')) {
      clean = clean.substring(8);
    } else if (clean.startsWith('/library/metadata/')) {
      clean = clean.substring('/library/metadata/'.length);
    }
    if (clean.contains('.')) {
      clean = clean.substring(0, clean.indexOf('.'));
    }
    return clean;
  }

  /// Rates an item on Plex server via `/:/rate` endpoint.
  ///
  /// [rating] is on a 0.0 - 10.0 scale (where 10.0 = 5 stars / favorite).
  /// Pass `rating = null` or negative value (e.g. -1) to clear/remove the rating (unstar).
  Future<bool> setRating(
    RemoteServer server,
    String token,
    String itemKey, {
    double? rating,
    http.Client? client,
  }) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final cleanKey = _cleanRatingKey(itemKey);
      final rValue = (rating != null && rating >= 0)
          ? (rating == rating.roundToDouble()
                ? rating.toInt().toString()
                : rating.toString())
          : '-1';
      final uri = Uri.parse('$baseUrl/:/rate').replace(
        queryParameters: {
          'key': cleanKey,
          'identifier': 'com.plexapp.plugins.library',
          'rating': rValue,
        },
      );

      final httpClient = client ?? http.Client();
      final shouldClose = client == null;
      try {
        final response = await httpClient
            .put(uri, headers: _headers(token))
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 200) {
          return true;
        }
        debugPrint(
          'Plex setRating failed: HTTP ${response.statusCode} (${response.reasonPhrase}) for URI: $uri',
        );
        return false;
      } finally {
        if (shouldClose) httpClient.close();
      }
    } catch (error, stack) {
      debugPrint('Plex setRating exception: $error\n$stack');
      if (!_isNetworkOrTimeoutError(error)) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'Plex setRating failed ($itemKey)',
        );
      }
      return false;
    }
  }

  /// Stars (favorites) an item on Plex server by setting user rating to 10 (5 stars).
  Future<bool> star(
    RemoteServer server,
    String token,
    String itemKey, {
    http.Client? client,
  }) {
    return setRating(server, token, itemKey, rating: 10.0, client: client);
  }

  /// Unstars (unfavorites) an item on Plex server by resetting its user rating (-1).
  Future<bool> unstar(
    RemoteServer server,
    String token,
    String itemKey, {
    http.Client? client,
  }) {
    return setRating(server, token, itemKey, rating: null, client: client);
  }

  /// Fetches favorited album `ratingKey`s across all Plex music sections (`type=9`, `userRating >= 9.0`).
  ///
  /// Returns `null` if any section request fails so callers avoid overwriting local favorite state on error.
  Future<Set<String>?> getStarredAlbumIds(
    RemoteServer server,
    String token, {
    http.Client? client,
  }) async {
    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final sectionsUri = Uri.parse('$baseUrl/library/sections');
      final response = await httpClient
          .get(sectionsUri, headers: _headers(token))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) return null;

      final data = json.decode(response.body);
      final container = data['MediaContainer'];
      final directories = container?['Directory'] as List?;
      if (directories == null) return <String>{};

      final starredIds = <String>{};
      for (final dir in directories) {
        if (dir['type'] == 'artist' || dir['type'] == 'music') {
          final sectionKey = dir['key']?.toString() ?? '';
          if (sectionKey.isEmpty) continue;
          final albumsUri = Uri.parse(
            '$baseUrl/library/sections/$sectionKey/all?type=9',
          );
          final albumsResp = await httpClient
              .get(albumsUri, headers: _headers(token))
              .timeout(const Duration(seconds: 30));
          if (albumsResp.statusCode != 200) return null;

          final albumsData = json.decode(albumsResp.body);
          final albumsContainer = albumsData['MediaContainer'];
          final metadata = albumsContainer?['Metadata'] as List?;
          if (metadata == null) continue;

          for (final item in metadata) {
            if (item is Map) {
              final rating = item['userRating'] as num?;
              if (rating != null && rating >= 9.0) {
                final ratingKey = item['ratingKey']?.toString().trim();
                if (ratingKey != null && ratingKey.isNotEmpty) {
                  starredIds.add(ratingKey);
                }
              }
            }
          }
        }
      }
      return starredIds;
    } catch (error, stack) {
      if (!_isNetworkOrTimeoutError(error)) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'Plex getStarredAlbumIds failed',
        );
      }
      return null;
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  /// Builds a Plex music MP3 transcode URL for [quality].
  String buildTranscodeUrl(
    RemoteServer server,
    String token,
    String trackKey, {
    required AudioQuality quality,
  }) {
    final baseUrl = _normalizeUrl(server.host, server.port);
    final cleanKey = _cleanRatingKey(trackKey);
    final maxBitRate = quality.maxBitRateKbps ?? 320;
    return Uri.parse('$baseUrl/music/:/transcode/universal/start.mp3')
        .replace(
          queryParameters: {
            'path': '/library/metadata/$cleanKey',
            'maxAudioBitrate': '$maxBitRate',
            'X-Plex-Token': token.trim(),
            'X-Plex-Client-Identifier': 'ember_audio_mobile',
            'X-Plex-Product': clientName,
          },
        )
        .toString();
  }

  /// Builds a playable URL for [trackKey].
  ///
  /// Lossless uses the direct part file URL. Lossy uses server-side MP3
  /// transcoding at the configured bitrate.
  String buildStreamUrl(
    RemoteServer server,
    String token,
    String trackKey, {
    AudioQuality quality = AudioQuality.lossless,
  }) {
    if (quality.isLossy) {
      return buildTranscodeUrl(server, token, trackKey, quality: quality);
    }
    final baseUrl = _normalizeUrl(server.host, server.port);
    final cleanKey = _cleanRatingKey(trackKey);
    return '$baseUrl/library/parts/$cleanKey/file?X-Plex-Token=$token';
  }

  /// Streams track file content directly to disk at [targetFilePath].
  ///
  /// When [client] is provided, the caller owns its lifecycle (e.g. for cancel).
  /// [onProgress] receives a 0.0–1.0 fraction when content-length is known.
  Future<bool> downloadTrackToFile(
    RemoteServer server,
    String token,
    String itemKey,
    String targetFilePath, {
    AudioQuality quality = AudioQuality.lossless,
    http.Client? client,
    void Function(double progress)? onProgress,
    DownloadStorageGuard? storageGuard,
    String? jobId,
  }) async {
    final ownsClient = client == null;
    final httpClient = client ?? http.Client();
    IOSink? sink;
    final file = File(targetFilePath);
    try {
      final downloadUrl = await resolveDownloadUrl(
        server,
        token,
        itemKey,
        quality: quality,
        client: httpClient,
      );
      if (downloadUrl == null) return false;

      final downloadUri = Uri.parse(downloadUrl);
      final request = http.Request('GET', downloadUri);
      request.headers.addAll(_headers(token));
      final response = await httpClient
          .send(request)
          .timeout(const Duration(minutes: 10));

      if (response.statusCode != 200) {
        return false;
      }

      final total = response.contentLength ?? 0;
      StorageStatus? storageStatus;
      if (storageGuard != null) {
        storageStatus = await storageGuard.ensureCanDownload(
          expectedBytes: total,
          targetPath: targetFilePath,
          jobId: jobId,
        );
      }

      await file.parent.create(recursive: true);
      sink = file.openWrite();
      var received = 0;
      var bytesSinceStorageCheck = 0;
      const storageCheckIntervalBytes = 1024 * 1024;
      await for (final chunk in response.stream.timeout(
        const Duration(seconds: 45),
        onTimeout: (eventSink) {
          eventSink.addError(
            TimeoutException('Plex download stalled (no data for 45s)'),
          );
          eventSink.close();
        },
      )) {
        received += chunk.length;
        bytesSinceStorageCheck += chunk.length;
        if (storageGuard != null) {
          final maxAllowed = storageStatus?.maxAllowedDownloadBytes;
          if ((maxAllowed != null && received > maxAllowed) ||
              (total <= 0 &&
                  bytesSinceStorageCheck >= storageCheckIntervalBytes)) {
            bytesSinceStorageCheck = 0;
            await sink.flush();
            storageStatus = await storageGuard.ensureCanDownload(
              expectedBytes: total > received ? total - received : 0,
              targetPath: targetFilePath,
              jobId: jobId,
            );
          }
        }

        sink.add(chunk);
        if (total > 0) {
          onProgress?.call((received / total).clamp(0.0, 1.0));
        }
      }
      await sink.close();
      sink = null;

      if (!file.existsSync() || file.lengthSync() == 0) {
        if (file.existsSync()) {
          try {
            file.deleteSync();
          } catch (_) {}
        }
        return false;
      }
      onProgress?.call(1.0);
      return true;
    } on InsufficientStorageException {
      try {
        await sink?.close();
      } catch (_) {}
      sink = null;
      if (file.existsSync()) {
        try {
          await file.delete();
        } catch (_) {}
      }
      rethrow;
    } catch (error, stack) {
      if (DownloadStorageGuard.isOutOfSpaceError(error)) {
        try {
          await sink?.close();
        } catch (_) {}
        sink = null;
        if (file.existsSync()) {
          try {
            await file.delete();
          } catch (_) {}
        }
        throw DownloadStorageGuard.diskFullException(error);
      }
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Plex downloadTrackToFile failed ($itemKey)',
      );
      return false;
    } finally {
      try {
        await sink?.close();
      } catch (_) {}
      if (ownsClient) {
        httpClient.close();
      }
    }
  }

  /// Downloads track file content bytes from Plex (legacy in-memory wrapper).
  Future<List<int>?> downloadTrackBytes(
    RemoteServer server,
    String token,
    String itemKey, {
    AudioQuality quality = AudioQuality.lossless,
  }) async {
    try {
      final downloadUrl = await resolveDownloadUrl(
        server,
        token,
        itemKey,
        quality: quality,
      );
      if (downloadUrl == null) return null;

      final response = await http
          .get(Uri.parse(downloadUrl), headers: _headers(token))
          .timeout(const Duration(minutes: 5));
      if (response.statusCode == 200) {
        return response.bodyBytes;
      }
      return null;
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Plex downloadTrackBytes failed ($itemKey)',
      );
      return null;
    }
  }

  /// Builds Plex cover art URL for [thumbPath].
  String buildCoverArtUrl(RemoteServer server, String token, String thumbPath) {
    final baseUrl = _normalizeUrl(server.host, server.port);
    final cleanPath = thumbPath.startsWith('/') ? thumbPath : '/$thumbPath';
    return '$baseUrl$cleanPath?X-Plex-Token=${token.trim()}';
  }

  /// Fetches track metadata for Plex ratingKey [itemKey].
  Future<Map<String, dynamic>?> getSongMetadata(
    RemoteServer server,
    String token,
    String itemKey, {
    http.Client? client,
  }) async {
    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final cleanKey = _cleanRatingKey(itemKey);
      final metaUri = Uri.parse('$baseUrl/library/metadata/$cleanKey');
      final response = await httpClient
          .get(metaUri, headers: _headers(token))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;

      final data = json.decode(response.body);
      final container = data['MediaContainer'];
      final metadata = (container?['Metadata'] as List?)?.first;
      if (metadata == null) return null;

      return parseSongMetadata(metadata);
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Plex getSongMetadata failed ($itemKey)',
      );
      return null;
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  /// Parses raw Plex track metadata JSON into a standardized map.
  Map<String, dynamic> parseSongMetadata(Map<String, dynamic> metadata) {
    final title = metadata['title']?.toString() ?? 'Unknown Track';
    final albumArtist = metadata['grandparentTitle']?.toString();
    final trackArtist = metadata['originalTitle']?.toString() ?? albumArtist;
    final artist = trackArtist ?? albumArtist ?? 'Unknown Artist';
    final album = metadata['parentTitle']?.toString() ?? 'Unknown Album';
    final durationMs = (metadata['duration'] as num?)?.toInt() ?? 0;
    final trackNumber = (metadata['index'] as num?)?.toInt();
    final discNumber = (metadata['parentIndex'] as num?)?.toInt();
    final thumb =
        metadata['thumb']?.toString() ??
        metadata['parentThumb']?.toString() ??
        metadata['grandparentThumb']?.toString();
    final artistThumb = metadata['grandparentThumb']?.toString();
    final artistId = metadata['grandparentRatingKey']?.toString();
    final albumId = metadata['parentRatingKey']?.toString();
    final trackId = metadata['ratingKey']?.toString();

    String? mbzRecordingId;
    String? mbzArtistId;
    String? mbzAlbumId;

    final guidStr = metadata['guid']?.toString();
    if (guidStr != null && guidStr.startsWith('mbid://')) {
      mbzRecordingId = guidStr.substring(7);
    }
    final parentGuidStr = metadata['parentGuid']?.toString();
    if (parentGuidStr != null && parentGuidStr.startsWith('mbid://')) {
      mbzAlbumId = parentGuidStr.substring(7);
    }
    final grandparentGuidStr = metadata['grandparentGuid']?.toString();
    if (grandparentGuidStr != null &&
        grandparentGuidStr.startsWith('mbid://')) {
      mbzArtistId = grandparentGuidStr.substring(7);
    }

    final guidList = metadata['Guid'] as List?;
    if (guidList != null) {
      for (final g in guidList) {
        if (g is Map) {
          final idStr = g['id']?.toString();
          if (idStr != null && idStr.startsWith('mbid://')) {
            mbzRecordingId ??= idStr.substring(7);
            break;
          }
        }
      }
    }

    String format = 'mp3';
    int? bitrate;
    final mediaList = metadata['Media'] as List?;
    if (mediaList != null && mediaList.isNotEmpty) {
      final media = mediaList.first;
      final containerStr = media['container']?.toString();
      if (containerStr != null && containerStr.isNotEmpty) {
        format = containerStr.toLowerCase();
      }
      if (media['bitrate'] is num) {
        bitrate = (media['bitrate'] as num).toInt();
      }
    }

    final genreList = <String>[];
    final rawGenres = metadata['Genre'] as List?;
    if (rawGenres != null) {
      for (final g in rawGenres) {
        final tag = (g is Map ? g['tag'] : g)?.toString().trim();
        if (tag != null && tag.isNotEmpty) {
          for (final part in MediaDurationReader.splitGenreList(tag)) {
            if (!genreList.contains(part)) {
              genreList.add(part);
            }
          }
        }
      }
    }

    final contentRating =
        metadata['contentRating']?.toString().toLowerCase() ??
        metadata['parentContentRating']?.toString().toLowerCase() ??
        metadata['grandparentContentRating']?.toString().toLowerCase() ??
        '';
    final isExplicit =
        contentRating.contains('explicit') ||
        contentRating == 'r' ||
        contentRating == 'nc-17' ||
        contentRating == 'tv-ma' ||
        metadata['advisory'] == 1 ||
        metadata['advisory'] == '1' ||
        metadata['advisory'] == true ||
        Track.isTitleExplicit(title);

    final rawTags = <String, String>{};
    if (title.isNotEmpty && title != 'Unknown Track') rawTags['TITLE'] = title;
    if (artist.isNotEmpty && artist != 'Unknown Artist') {
      rawTags['ARTIST'] = artist;
    }
    if (albumArtist != null && albumArtist.isNotEmpty) {
      rawTags['ALBUMARTIST'] = albumArtist;
    }
    if (album.isNotEmpty && album != 'Unknown Album') rawTags['ALBUM'] = album;
    if (trackNumber != null) rawTags['TRACK'] = trackNumber.toString();
    if (discNumber != null) rawTags['DISCNUMBER'] = discNumber.toString();
    if (genreList.isNotEmpty) rawTags['GENRE'] = genreList.join(', ');
    final year = metadata['year']?.toString().trim();
    if (year != null && year.isNotEmpty) {
      rawTags['YEAR'] = year;
      rawTags['DATE'] = year;
    }
    final originallyAvailableAt = metadata['originallyAvailableAt']
        ?.toString()
        .trim();
    if (originallyAvailableAt != null && originallyAvailableAt.isNotEmpty) {
      rawTags['DATE'] = originallyAvailableAt;
      rawTags['ORIGINALDATE'] = originallyAvailableAt;
    }
    if (isExplicit) rawTags['ITUNESADVISORY'] = '1';
    final summary = metadata['summary']?.toString().trim();
    if (summary != null && summary.isNotEmpty) {
      rawTags['COMMENT'] = summary;
    }

    return {
      'title': title,
      'artist': artist,
      'trackArtist': trackArtist,
      'albumArtist': albumArtist,
      'album': album,
      'durationMs': durationMs,
      'trackNumber': trackNumber,
      'discNumber': discNumber,
      'year': () {
        final candidate = (year != null && year.isNotEmpty)
            ? year
            : originallyAvailableAt;
        if (candidate == null || candidate.isEmpty) return null;
        final match = RegExp(r'\b(1[6-9]\d{2}|2\d{3})\b').firstMatch(candidate);
        return match != null ? int.tryParse(match.group(1)!) : null;
      }(),
      'format': format,
      'thumb': thumb,
      'artistThumb': artistThumb,
      'artistId': artistId,
      'albumId': albumId,
      'trackId': trackId,
      'mbzRecordingId': mbzRecordingId,
      'mbzArtistId': mbzArtistId,
      'mbzAlbumId': mbzAlbumId,
      'bitrate': bitrate,
      'genres': genreList,
      'isExplicit': isExplicit,
      'isFavorite':
          (metadata['userRating'] as num?) != null &&
          ((metadata['userRating'] as num) >= 9.0),
      'rawTags': rawTags,
    };
  }

  /// Fetches all music track entries across all sections for [server].
  Future<List<RemoteEntry>> getAllTracks(
    RemoteServer server,
    String token,
  ) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final sectionsUri = Uri.parse('$baseUrl/library/sections');
      final response = await http
          .get(sectionsUri, headers: _headers(token))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) return [];

      final data = json.decode(response.body);
      final container = data['MediaContainer'];
      final directories = container?['Directory'] as List?;
      if (directories == null) return [];

      final allTracks = <RemoteEntry>[];
      for (final dir in directories) {
        if (dir['type'] == 'artist' || dir['type'] == 'music') {
          final sectionKey = dir['key']?.toString() ?? '';
          if (sectionKey.isEmpty) continue;
          final tracksUri = Uri.parse(
            '$baseUrl/library/sections/$sectionKey/all?type=10',
          );
          final tracksResp = await http
              .get(tracksUri, headers: _headers(token))
              .timeout(const Duration(seconds: 30));
          if (tracksResp.statusCode == 200) {
            final tracksData = json.decode(tracksResp.body);
            final tracksContainer = tracksData['MediaContainer'];
            final metadata = tracksContainer?['Metadata'] as List?;
            if (metadata != null) {
              for (final item in metadata) {
                final title = item['title']?.toString() ?? 'Unknown Track';
                final ratingKey = item['ratingKey']?.toString() ?? '';
                if (ratingKey.isEmpty) continue;
                allTracks.add(
                  RemoteEntry(
                    name: title,
                    path: 'item:$ratingKey.mp3',
                    isDirectory: false,
                  ),
                );
              }
            }
          }
        }
      }
      return allTracks;
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Plex getAllTracks failed',
      );
      return [];
    }
  }

  /// Fetches all music track entries across all sections for [server] with full parsed metadata.
  Future<List<Map<String, dynamic>>> getAllTracksWithMetadata(
    RemoteServer server,
    String token, {
    void Function(int fetched, String status)? onProgress,
  }) async {
    final result = await getAllTracksWithMetadataWithStatus(
      server,
      token,
      onProgress: onProgress,
    );
    return result.tracks;
  }

  /// Fetches all music track entries across all Plex sections and reports whether
  /// every music section succeeded so callers never prune on partial/failed fetches.
  Future<({List<Map<String, dynamic>> tracks, bool isComplete, String? error})>
  getAllTracksWithMetadataWithStatus(
    RemoteServer server,
    String token, {
    void Function(int fetched, String status)? onProgress,
  }) async {
    final allTracks = <Map<String, dynamic>>[];
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final sectionsUri = Uri.parse('$baseUrl/library/sections');
      final response = await http
          .get(sectionsUri, headers: _headers(token))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        return (
          tracks: allTracks,
          isComplete: false,
          error: 'HTTP ${response.statusCode} fetching Plex sections',
        );
      }

      final data = json.decode(response.body);
      final container = data['MediaContainer'];
      final directories = container?['Directory'] as List?;
      if (directories == null) {
        return (tracks: allTracks, isComplete: true, error: null);
      }

      for (final dir in directories) {
        if (dir['type'] == 'artist' || dir['type'] == 'music') {
          final sectionKey = dir['key']?.toString() ?? '';
          if (sectionKey.isEmpty) continue;
          final tracksUri = Uri.parse(
            '$baseUrl/library/sections/$sectionKey/all?type=10',
          );
          final tracksResp = await http
              .get(tracksUri, headers: _headers(token))
              .timeout(const Duration(seconds: 60));
          if (tracksResp.statusCode != 200) {
            return (
              tracks: allTracks,
              isComplete: false,
              error:
                  'HTTP ${tracksResp.statusCode} fetching Plex section $sectionKey',
            );
          }
          final tracksData = json.decode(tracksResp.body);
          final tracksContainer = tracksData['MediaContainer'];
          final metadata = tracksContainer?['Metadata'] as List?;
          if (metadata != null) {
            for (final item in metadata) {
              if (item is Map<String, dynamic>) {
                final ratingKey = item['ratingKey']?.toString() ?? '';
                if (ratingKey.isEmpty) continue;
                final parsed = parseSongMetadata(item);
                parsed['remotePath'] = 'item:$ratingKey.mp3';
                allTracks.add(parsed);
              }
            }
            onProgress?.call(
              allTracks.length,
              'Fetched ${allTracks.length} tracks from Plex server...',
            );
          }
        }
      }
      return (tracks: allTracks, isComplete: true, error: null);
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Plex getAllTracksWithMetadata failed',
      );
      return (tracks: allTracks, isComplete: false, error: error.toString());
    }
  }

  /// Fetches audio playlists available on Plex [server].
  Future<List<RemotePlaylist>> getPlaylists(
    RemoteServer server,
    String token,
  ) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final uri = Uri.parse('$baseUrl/playlists?playlistType=audio');
      final response = await http
          .get(uri, headers: _headers(token))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final container = data['MediaContainer'];
        final metadata = container?['Metadata'] as List?;
        final result = <RemotePlaylist>[];

        if (metadata != null) {
          for (final item in metadata) {
            final playlistType = item['playlistType']?.toString();
            if (playlistType != null && playlistType != 'audio') {
              continue;
            }
            final ratingKey = item['ratingKey']?.toString() ?? '';
            final title = item['title']?.toString() ?? 'Unnamed Playlist';
            final summary = item['summary']?.toString();
            final leafCount = (item['leafCount'] as num?)?.toInt() ?? 0;
            final durationMs = (item['duration'] as num?)?.toInt() ?? 0;
            final composite =
                item['composite']?.toString() ?? item['thumb']?.toString();

            if (ratingKey.isNotEmpty) {
              result.add(
                RemotePlaylist(
                  id: ratingKey,
                  name: title,
                  comment: summary,
                  trackCount: leafCount,
                  durationSec: durationMs ~/ 1000,
                  coverArt: composite,
                ),
              );
            }
          }
        }
        return result;
      }
      throw HttpException(
        'HTTP ${response.statusCode}: ${response.reasonPhrase ?? 'Error'}',
      );
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Plex getPlaylists failed',
      );
      rethrow;
    }
  }

  /// Fetches all tracks for Plex playlist [playlistId].
  Future<List<RemotePlaylistTrack>> getPlaylistTracks(
    RemoteServer server,
    String token,
    String playlistId,
  ) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final cleanKey = _cleanRatingKey(playlistId);
      final uri = Uri.parse('$baseUrl/playlists/$cleanKey/items');
      final response = await http
          .get(uri, headers: _headers(token))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final container = data['MediaContainer'];
        final metadata = container?['Metadata'] as List?;
        final result = <RemotePlaylistTrack>[];

        if (metadata != null) {
          for (final item in metadata) {
            if (item is Map<String, dynamic>) {
              final key = item['ratingKey']?.toString() ?? '';
              final title = item['title']?.toString() ?? 'Unknown Track';
              final originalTitle = item['originalTitle']?.toString();
              final grandparentTitle = item['grandparentTitle']?.toString();
              final artist = originalTitle ?? grandparentTitle;
              final durationMs = (item['duration'] as num?)?.toInt() ?? 0;

              int? size;
              int? bitrate;
              int? sampleRate;
              int? bitDepth;
              String? format;
              String ext = 'mp3';
              final mediaList = item['Media'] as List?;
              if (mediaList != null && mediaList.isNotEmpty) {
                final media = mediaList.first;
                final containerStr = media['container']?.toString() ?? '';
                final audioCodec = media['audioCodec']?.toString() ?? '';
                if (audioCodec.isNotEmpty) {
                  format = audioCodec;
                } else if (containerStr.isNotEmpty) {
                  format = containerStr;
                }
                if (containerStr.isNotEmpty) {
                  ext = containerStr;
                }
                if (media['bitrate'] != null) {
                  bitrate = int.tryParse(media['bitrate'].toString());
                }
                if (media['audioSampleRate'] != null) {
                  sampleRate = int.tryParse(
                    media['audioSampleRate'].toString(),
                  );
                }
                final bd = media['bitDepth'] ?? media['audioBitDepth'];
                if (bd != null) {
                  bitDepth = int.tryParse(bd.toString());
                }
                final partList = media['Part'] as List?;
                if (partList != null && partList.isNotEmpty) {
                  final part = partList.first;
                  final file = part['file']?.toString() ?? '';
                  final partExt = p.extension(file).replaceFirst('.', '');
                  if (partExt.isNotEmpty) {
                    ext = partExt;
                    format ??= partExt;
                  }
                  size = part['size'] != null
                      ? int.tryParse(part['size'].toString())
                      : null;
                }
              }

              final entry = RemoteEntry(
                name: title,
                path: 'item:$key.$ext',
                isDirectory: false,
                size: size,
                bitrate: bitrate,
                sampleRate: sampleRate,
                bitDepth: bitDepth,
                format: format ?? ext,
              );
              final meta = parseSongMetadata(item);

              result.add(
                RemotePlaylistTrack(
                  entry: entry,
                  title: title,
                  artist: artist,
                  durationMs: durationMs,
                  metadata: meta,
                ),
              );
            }
          }
        }
        return result;
      }
      throw HttpException(
        'HTTP ${response.statusCode}: ${response.reasonPhrase ?? 'Error'}',
      );
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Plex getPlaylistTracks failed ($playlistId)',
      );
      rethrow;
    }
  }

  /// Fetches artist info (biography, MusicBrainz ID, artwork) from Plex.
  ///
  /// If [artistRatingKey] is provided, looks up `/library/metadata/{ratingKey}` directly.
  /// If [artistRatingKey] is null and [artistName] is provided, queries `/search?type=8&query=...`
  /// to discover the artist rating key and metadata.
  Future<PlexArtistInfo?> getArtistInfo(
    RemoteServer server,
    String token, {
    String? artistRatingKey,
    String? artistName,
  }) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      Map<String, dynamic>? metadata;

      if (artistRatingKey != null && artistRatingKey.isNotEmpty) {
        final cleanKey = _cleanRatingKey(artistRatingKey);
        final uri = Uri.parse('$baseUrl/library/metadata/$cleanKey');
        final response = await http
            .get(uri, headers: _headers(token))
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final container = data['MediaContainer'];
          final list = container?['Metadata'] as List?;
          if (list != null && list.isNotEmpty) {
            metadata = list.first as Map<String, dynamic>;
          }
        }
      }

      if (metadata == null &&
          artistName != null &&
          artistName.trim().isNotEmpty) {
        final queryUri = Uri.parse(
          '$baseUrl/search?type=8&query=${Uri.encodeComponent(artistName.trim())}',
        );
        final response = await http
            .get(queryUri, headers: _headers(token))
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final container = data['MediaContainer'];
          final list = container?['Metadata'] as List?;
          if (list != null && list.isNotEmpty) {
            final targetLower = artistName.trim().toLowerCase();
            for (final item in list) {
              if (item is Map<String, dynamic>) {
                final title = item['title']?.toString().trim().toLowerCase();
                if (title == targetLower) {
                  metadata = item;
                  break;
                }
              }
            }
            if (metadata == null && list.first is Map<String, dynamic>) {
              metadata = list.first as Map<String, dynamic>;
            }
          }
        }
      }

      if (metadata == null) return null;

      return parseArtistInfo(metadata);
    } catch (error, stack) {
      if (!_isNetworkOrTimeoutError(error)) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'Plex getArtistInfo failed ($artistRatingKey / $artistName)',
        );
      }
      return null;
    }
  }

  /// Searches for a track on Plex by title and optional artist/album/duration.
  ///
  /// Useful for self-healing/reconciliation when track/part rating keys change.
  Future<Map<String, dynamic>?> searchSong({
    required RemoteServer server,
    required String token,
    required String title,
    String? artist,
    String? album,
    int? durationMs,
  }) async {
    try {
      final cleanTitle = title.trim().toLowerCase();
      if (cleanTitle.isEmpty) return null;

      final cleanArtist = (artist ?? '').trim().toLowerCase();
      final cleanAlbum = (album ?? '').trim().toLowerCase();

      final baseUrl = _normalizeUrl(server.host, server.port);
      final queryUri = Uri.parse(
        '$baseUrl/search?type=10&query=${Uri.encodeComponent(title.trim())}',
      );
      final response = await http
          .get(queryUri, headers: _headers(token))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      final data = json.decode(response.body);
      final container = data['MediaContainer'];
      final list = container?['Metadata'] as List?;
      if (list == null || list.isEmpty) return null;

      Map<String, dynamic>? bestMatch;
      int bestScore = -1;

      for (final item in list) {
        if (item is Map<String, dynamic>) {
          final itemTitle = item['title']?.toString().trim().toLowerCase();
          if (itemTitle != cleanTitle) continue;

          final itemArtist = (item['grandparentTitle'] ?? item['originalTitle'])
              ?.toString()
              .trim()
              .toLowerCase();
          final itemAlbum = item['parentTitle']
              ?.toString()
              .trim()
              .toLowerCase();
          final itemDuration = (item['duration'] as num?)?.toInt() ?? 0;

          var artistMatches = false;
          if (cleanArtist.isNotEmpty && cleanArtist != 'unknown artist') {
            if (itemArtist != null &&
                (itemArtist == cleanArtist ||
                    itemArtist.contains(cleanArtist) ||
                    cleanArtist.contains(itemArtist))) {
              artistMatches = true;
            }
          }

          var albumMatches = false;
          if (cleanAlbum.isNotEmpty && cleanAlbum != 'unknown album') {
            if (itemAlbum != null &&
                (itemAlbum == cleanAlbum ||
                    itemAlbum.contains(cleanAlbum) ||
                    cleanAlbum.contains(itemAlbum))) {
              albumMatches = true;
            }
          }

          var durationMatches = false;
          if (durationMs != null && durationMs > 0 && itemDuration > 0) {
            if ((durationMs - itemDuration).abs() <= 4000) {
              durationMatches = true;
            }
          }

          // STRICT REJECTION: If artist is known, we MUST match artist OR album!
          if (cleanArtist.isNotEmpty && cleanArtist != 'unknown artist') {
            if (!artistMatches && !albumMatches) {
              continue;
            }
          }

          final mediaList = item['Media'] as List?;
          final firstMedia = mediaList?.firstOrNull as Map<String, dynamic>?;
          final partList = firstMedia?['Part'] as List?;
          final firstPart = partList?.firstOrNull as Map<String, dynamic>?;
          final partKey = firstPart?['key']?.toString();
          if (partKey == null || partKey.isEmpty) continue;

          var score = 0;
          if (artistMatches) score += 10;
          if (albumMatches) score += 5;
          if (durationMatches) score += 3;

          if (score > bestScore) {
            bestScore = score;
            bestMatch = {'partKey': partKey, ...item};
          }
        }
      }
      return bestMatch;
    } catch (_) {
      return null;
    }
  }

  /// Parses raw Plex artist metadata JSON into a [PlexArtistInfo] object.
  PlexArtistInfo parseArtistInfo(Map<String, dynamic> metadata) {
    final rawSummary = metadata['summary']?.toString();
    final biography = SubsonicService.cleanBiography(rawSummary);

    String? mbid;
    final guidStr = metadata['guid']?.toString();
    if (guidStr != null && guidStr.startsWith('mbid://')) {
      mbid = guidStr.substring(7);
    }
    final guidList = metadata['Guid'] as List?;
    if (guidList != null) {
      for (final g in guidList) {
        if (g is Map) {
          final idStr = g['id']?.toString();
          if (idStr != null && idStr.startsWith('mbid://')) {
            mbid = idStr.substring(7);
            break;
          }
        }
      }
    }

    final genreList = <String>[];
    final rawGenres = metadata['Genre'] as List?;
    if (rawGenres != null) {
      for (final g in rawGenres) {
        final tag = (g is Map ? g['tag'] : g)?.toString().trim();
        if (tag != null && tag.isNotEmpty && !genreList.contains(tag)) {
          genreList.add(tag);
        }
      }
    }

    return PlexArtistInfo(
      biography: biography,
      musicBrainzId: mbid,
      thumb: metadata['thumb']?.toString(),
      art: metadata['art']?.toString(),
      genres: genreList,
      country:
          metadata['country']?.toString() ??
          (metadata['Country'] is List &&
                  (metadata['Country'] as List).isNotEmpty
              ? (metadata['Country'] as List).first['tag']?.toString()
              : null),
    );
  }

  static bool _isNetworkOrTimeoutError(Object error) {
    return error is SocketException ||
        error is TimeoutException ||
        error is http.ClientException ||
        error is HandshakeException;
  }
}

/// Artist information retrieved from Plex `/library/metadata/{artistRatingKey}` or `/search`.
class PlexArtistInfo {
  /// Creates a Plex artist info object.
  const PlexArtistInfo({
    this.biography,
    this.musicBrainzId,
    this.thumb,
    this.art,
    this.genres = const [],
    this.country,
  });

  /// Biography text (from summary).
  final String? biography;

  /// MusicBrainz Artist ID (MBID) if found in Plex GUIDs.
  final String? musicBrainzId;

  /// Direct path to artist photo.
  final String? thumb;

  /// Direct path to artist backdrop fanart.
  final String? art;

  /// List of genre tags.
  final List<String> genres;

  /// Country of origin.
  final String? country;
}
