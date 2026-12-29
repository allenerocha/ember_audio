// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/lyric.dart';
import 'package:ember_audio/core/error/failure.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/services/download_storage_guard.dart';
import 'package:ember_audio/features/library/data/media_duration_reader.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

/// Client service for communicating with Subsonic / OpenSubsonic / Navidrome REST servers.
class SubsonicService {
  const SubsonicService();

  static const String clientName = 'EmberAudio';
  static const String apiVersion = '1.16.1';

  static bool _isNetworkOrTimeoutError(Object error) {
    return error is TimeoutException ||
        error is SocketException ||
        error is http.ClientException ||
        error is HandshakeException ||
        error is HttpException;
  }

  /// Generates Subsonic authentication parameters (token `t` and salt `s`, or legacy `p`).
  Map<String, String> _buildAuthParams(String username, String password) {
    if (password.isEmpty) {
      return {'u': username, 'v': apiVersion, 'c': clientName, 'f': 'json'};
    }
    // OpenSubsonic token authentication: t = md5(password + salt)
    final salt = DateTime.now().millisecondsSinceEpoch.toString();
    final token = md5.convert(utf8.encode('$password$salt')).toString();
    return {
      'u': username,
      't': token,
      's': salt,
      'v': apiVersion,
      'c': clientName,
      'f': 'json',
    };
  }

  /// Builds a normalized base URI string.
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
        : (port > 0 ? port : (scheme == 'https' ? 443 : 80));
    final path = uri.path.endsWith('/')
        ? uri.path.substring(0, uri.path.length - 1)
        : uri.path;

    if (effectivePort == 80 || effectivePort == 443) {
      return '$scheme://$hostname$path';
    }
    return '$scheme://$hostname:$effectivePort$path';
  }

  /// Tests connection to Subsonic server via `ping.view`.
  Future<bool> ping(RemoteServer server, String password) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final params = _buildAuthParams(server.username, password);
      final uri = Uri.parse(
        '$baseUrl/rest/ping.view',
      ).replace(queryParameters: params);
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final subResponse = data['subsonic-response'];
        if (subResponse != null && subResponse['status'] == 'failed') {
          final error = subResponse['error'];
          final message =
              error?['message']?.toString() ?? 'Authentication or server error';
          throw RemoteFailure(message);
        }
        return subResponse != null && subResponse['status'] == 'ok';
      }
      throw HttpException(
        'HTTP ${response.statusCode}: ${response.reasonPhrase ?? 'Error'}',
      );
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Subsonic ping failed for ${server.host}',
      );
      rethrow;
    }
  }

  static final _audioExtRegex = RegExp(
    r'\.(mp3|flac|m4a|aac|ogg|wav|opus|wma|alac|aiff|dsf|dff)$',
    caseSensitive: false,
  );

  String _cleanTrackId(String trackId) {
    var clean = trackId.startsWith('id:') ? trackId.substring(3) : trackId;
    if (_audioExtRegex.hasMatch(clean)) {
      clean = clean.replaceFirst(_audioExtRegex, '');
    } else if (clean.contains('.')) {
      clean = clean.substring(0, clean.indexOf('.'));
    }
    return clean;
  }

  /// Lists entries in a directory / folder / artist.
  Future<List<RemoteEntry>> listEntries(
    RemoteServer server,
    String password,
    String? remotePath,
  ) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final params = _buildAuthParams(server.username, password);

      // If remotePath is null, root, or empty, fetch music folders / indexes.
      if (remotePath == null || remotePath.isEmpty || remotePath == '/') {
        final uri = Uri.parse(
          '$baseUrl/rest/getIndexes.view',
        ).replace(queryParameters: params);
        final response = await http
            .get(uri)
            .timeout(const Duration(seconds: 15));
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final subResponse = data['subsonic-response'];
          if (subResponse != null && subResponse['status'] == 'failed') {
            final error = subResponse['error'];
            final message =
                error?['message']?.toString() ?? 'Subsonic API error';
            throw RemoteFailure(message);
          }
          final indexes = subResponse?['indexes'];
          final entries = <RemoteEntry>[];

          if (indexes != null) {
            final indexList = indexes['index'] as List?;
            if (indexList != null) {
              for (final idx in indexList) {
                final indexName = idx['name']?.toString().trim();
                final sectionIndex = (indexName == null || indexName.isEmpty)
                    ? '#'
                    : indexName;
                final artistList = idx['artist'] as List?;
                if (artistList != null) {
                  for (final artist in artistList) {
                    final name = artist['name']?.toString() ?? 'Unknown Artist';
                    final id = artist['id']?.toString() ?? '';
                    entries.add(
                      RemoteEntry(
                        name: name,
                        path: 'id:$id',
                        isDirectory: true,
                        sectionIndex: sectionIndex,
                      ),
                    );
                  }
                }
              }
            }
          }
          return entries;
        }
        throw HttpException(
          'HTTP ${response.statusCode}: ${response.reasonPhrase ?? 'Error'}',
        );
      }

      // Fetch children for a specific ID (e.g. `id:105` or numeric ID)
      final cleanId = _cleanTrackId(remotePath);
      params['id'] = cleanId;
      final uri = Uri.parse(
        '$baseUrl/rest/getMusicDirectory.view',
      ).replace(queryParameters: params);
      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final subResponse = data['subsonic-response'];
        if (subResponse != null && subResponse['status'] == 'failed') {
          final error = subResponse['error'];
          final message = error?['message']?.toString() ?? 'Subsonic API error';
          throw RemoteFailure(message);
        }
        final directory = subResponse?['directory'];
        final children = (directory?['child'] ?? directory?['song']) as List?;
        final entries = <RemoteEntry>[];

        if (children != null) {
          for (final child in children) {
            final isDir = child['isDir'] == true;
            final title =
                child['title']?.toString() ??
                child['name']?.toString() ??
                'Unknown';
            final childId = child['id']?.toString() ?? '';
            final size = child['size'] != null
                ? int.tryParse(child['size'].toString())
                : null;

            String path = 'id:$childId';
            String? format;
            if (!isDir) {
              final suffix = child['suffix']?.toString() ?? '';
              final rawPath = child['path']?.toString() ?? '';
              final extFromRaw = p.extension(rawPath).replaceFirst('.', '');
              final ext = suffix.isNotEmpty
                  ? suffix
                  : (extFromRaw.isNotEmpty ? extFromRaw : 'mp3');
              path = 'id:$childId.$ext';
              format = ext;
            }

            final bitRate = child['bitRate'] is num
                ? (child['bitRate'] as num).toInt()
                : (child['bitRate'] != null
                      ? int.tryParse(child['bitRate'].toString())
                      : null);
            final sr = child['samplingRate'] ?? child['sampleRate'];
            final sampleRate = sr is num
                ? sr.toInt()
                : (sr != null ? int.tryParse(sr.toString()) : null);
            final bd = child['bitDepth'];
            final bitDepth = bd is num
                ? bd.toInt()
                : (bd != null ? int.tryParse(bd.toString()) : null);

            entries.add(
              RemoteEntry(
                name: title,
                path: path,
                isDirectory: isDir,
                size: size,
                bitrate: bitRate,
                sampleRate: sampleRate,
                bitDepth: bitDepth,
                format: format,
              ),
            );
          }
        }
        return entries;
      }
      throw HttpException(
        'HTTP ${response.statusCode}: ${response.reasonPhrase ?? 'Error'}',
      );
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Subsonic listEntries failed ($remotePath)',
      );
      rethrow;
    }
  }

  /// Builds direct stream URL for a given track ID (playback / transcoding).
  ///
  /// When [quality] is lossy, requests server-side transcoding via `maxBitRate`
  /// and `format=mp3`.
  String buildStreamUrl(
    RemoteServer server,
    String password,
    String trackId, {
    AudioQuality quality = AudioQuality.lossless,
  }) {
    final baseUrl = _normalizeUrl(server.host, server.port);
    final params = _buildAuthParams(server.username, password);
    final cleanId = _cleanTrackId(trackId);
    params['id'] = cleanId;
    final maxBitRate = quality.maxBitRateKbps;
    if (maxBitRate != null) {
      params['maxBitRate'] = '$maxBitRate';
      params['format'] = 'mp3';
    }
    return Uri.parse(
      '$baseUrl/rest/stream.view',
    ).replace(queryParameters: params).toString();
  }

  /// Builds download URL for the original track file (offline library downloads).
  String buildDownloadUrl(
    RemoteServer server,
    String password,
    String trackId,
  ) {
    final baseUrl = _normalizeUrl(server.host, server.port);
    final params = _buildAuthParams(server.username, password);
    final cleanId = _cleanTrackId(trackId);
    params['id'] = cleanId;
    return Uri.parse(
      '$baseUrl/rest/download.view',
    ).replace(queryParameters: params).toString();
  }

  /// Ordered URLs to try when transferring a track at [quality].
  ///
  /// Lossless prefers the original file (`download.view`) then unlimited
  /// `stream.view`. Lossy uses only bitrate-capped `stream.view`.
  List<String> buildTransferUrls(
    RemoteServer server,
    String password,
    String trackId, {
    AudioQuality quality = AudioQuality.lossless,
  }) {
    if (quality.isLossy) {
      return [buildStreamUrl(server, password, trackId, quality: quality)];
    }
    return [
      buildDownloadUrl(server, password, trackId),
      buildStreamUrl(server, password, trackId),
    ];
  }

  /// Streams track file content directly to disk at [targetFilePath].
  ///
  /// Lossless prefers `download.view` (original file + Content-Length), then
  /// falls back to unlimited `stream.view`. Lossy uses only bitrate-capped
  /// `stream.view`. Rejects Subsonic JSON/XML error bodies. Applies an idle
  /// timeout so stalled mobile connections fail instead of hanging at 0%.
  ///
  /// When [client] is provided, the caller owns its lifecycle (e.g. for cancel).
  /// [onProgress] receives a 0.0–1.0 fraction when content-length is known.
  Future<bool> downloadTrackToFile(
    RemoteServer server,
    String password,
    String trackId,
    String targetFilePath, {
    AudioQuality quality = AudioQuality.lossless,
    http.Client? client,
    void Function(double progress)? onProgress,
    DownloadStorageGuard? storageGuard,
    String? jobId,
  }) async {
    final ownsClient = client == null;
    final httpClient = client ?? http.Client();
    try {
      final urls = buildTransferUrls(
        server,
        password,
        trackId,
        quality: quality,
      );
      for (final url in urls) {
        final ok = await _downloadUrlToFile(
          httpClient,
          url,
          targetFilePath,
          onProgress: onProgress,
          storageGuard: storageGuard,
          jobId: jobId,
        );
        if (ok) return true;
      }
      return false;
    } on InsufficientStorageException {
      rethrow;
    } catch (error, stack) {
      if (DownloadStorageGuard.isOutOfSpaceError(error)) {
        throw DownloadStorageGuard.diskFullException(error);
      }
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Subsonic downloadTrackToFile failed ($trackId)',
      );
      return false;
    } finally {
      if (ownsClient) {
        httpClient.close();
      }
    }
  }

  Future<bool> _downloadUrlToFile(
    http.Client httpClient,
    String url,
    String targetFilePath, {
    void Function(double progress)? onProgress,
    DownloadStorageGuard? storageGuard,
    String? jobId,
  }) async {
    IOSink? sink;
    final file = File(targetFilePath);
    try {
      final request = http.Request('GET', Uri.parse(url));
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

      final contentType = (response.headers['content-type'] ?? '')
          .toLowerCase();
      final looksLikeApiError =
          contentType.contains('json') ||
          contentType.contains('xml') ||
          contentType.contains('text/');

      if (file.existsSync()) {
        try {
          await file.delete();
        } catch (_) {}
      }
      await file.parent.create(recursive: true);
      final ioSink = file.openWrite();
      sink = ioSink;

      var received = 0;
      var bytesSinceStorageCheck = 0;
      const storageCheckIntervalBytes = 1024 * 1024;
      var checkedBody = false;

      await for (final chunk in response.stream.timeout(
        const Duration(seconds: 45),
        onTimeout: (eventSink) {
          eventSink.addError(
            TimeoutException('Subsonic download stalled (no data for 45s)'),
          );
          eventSink.close();
        },
      )) {
        if (!checkedBody) {
          checkedBody = true;
          final preview = utf8.decode(
            chunk.take(96).toList(),
            allowMalformed: true,
          );
          final isSubsonicError =
              preview.contains('subsonic-response') ||
              preview.contains('<subsonic-response');
          if (looksLikeApiError || isSubsonicError) {
            await ioSink.close();
            sink = null;
            if (file.existsSync()) {
              try {
                await file.delete();
              } catch (_) {}
            }
            return false;
          }
        }

        received += chunk.length;
        bytesSinceStorageCheck += chunk.length;
        if (storageGuard != null) {
          final maxAllowed = storageStatus?.maxAllowedDownloadBytes;
          if ((maxAllowed != null && received > maxAllowed) ||
              (total <= 0 &&
                  bytesSinceStorageCheck >= storageCheckIntervalBytes)) {
            bytesSinceStorageCheck = 0;
            await ioSink.flush();
            storageStatus = await storageGuard.ensureCanDownload(
              expectedBytes: total > received ? total - received : 0,
              targetPath: targetFilePath,
              jobId: jobId,
            );
          }
        }

        ioSink.add(chunk);
        if (total > 0) {
          onProgress?.call((received / total).clamp(0.0, 1.0));
        }
      }
      await ioSink.close();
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
        reason: 'Subsonic _downloadUrlToFile failed ($url)',
      );
      return false;
    } finally {
      try {
        await sink?.close();
      } catch (_) {}
    }
  }

  /// Downloads track file content bytes (legacy in-memory wrapper).
  Future<List<int>?> downloadTrackBytes(
    RemoteServer server,
    String password,
    String trackId, {
    AudioQuality quality = AudioQuality.lossless,
  }) async {
    try {
      final url = buildStreamUrl(server, password, trackId, quality: quality);
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(minutes: 5));
      if (response.statusCode == 200) {
        return response.bodyBytes;
      }
      return null;
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'Subsonic downloadTrackBytes failed ($trackId)',
      );
      return null;
    }
  }

  /// Formats an OpenSubsonic / Navidrome date value into an ISO-like date string.
  /// Handles Maps (e.g. `{"year": 2021, "month": 5, "day": 12}`), Strings, and numbers.
  static String? _formatDateValue(dynamic val) {
    if (val == null) return null;
    if (val is Map) {
      final y = val['year']?.toString().trim();
      final m = val['month']?.toString().trim();
      final d = val['day']?.toString().trim();
      if (y != null && y.isNotEmpty) {
        if (m != null && m.isNotEmpty && m != '0' && m != '00') {
          final mPad = m.padLeft(2, '0');
          if (d != null && d.isNotEmpty && d != '0' && d != '00') {
            final dPad = d.padLeft(2, '0');
            return '$y-$mPad-$dPad';
          }
          return '$y-$mPad';
        }
        return y;
      }
    } else if (val is String) {
      final trimmed = val.trim();
      if (trimmed.isNotEmpty) {
        if (trimmed.contains('T')) {
          final datePart = trimmed.split('T').first.trim();
          if (datePart.isNotEmpty) return datePart;
        }
        return trimmed;
      }
    } else if (val is num) {
      return val.toInt().toString();
    }
    return null;
  }

  /// Extracts multiple person/entity names from a string or List of objects/strings.
  static String? _formatPeopleList(dynamic val) {
    if (val == null) return null;
    if (val is List) {
      final names = <String>[];
      for (final item in val) {
        if (item is Map) {
          final n = item['name']?.toString().trim();
          if (n != null && n.isNotEmpty && !names.contains(n)) {
            names.add(n);
          }
        } else if (item != null) {
          final n = item.toString().trim();
          if (n.isNotEmpty && !names.contains(n)) {
            names.add(n);
          }
        }
      }
      if (names.isNotEmpty) return names.join('; ');
    } else if (val is String) {
      final s = val.trim();
      if (s.isNotEmpty) return s;
    }
    return null;
  }

  /// Parses a Subsonic/OpenSubsonic `AlbumID3` JSON map (from `getAlbumList2.view`
  /// or `getAlbum.view`) into [SubsonicAlbumMetadata].
  ///
  /// **Purpose**: Extracts album-level `musicBrainzId` (MusicBrainz Release ID)
  /// and release `year` that OpenSubsonic omits from `search3.view` song objects.
  ///
  /// **Inputs**:
  /// - [album]: Decoded `AlbumID3` JSON object.
  ///
  /// **Outputs**: Parsed [SubsonicAlbumMetadata], or `null` if `id` is missing.
  SubsonicAlbumMetadata? parseAlbumMetadata(Map<String, dynamic> album) {
    final id = album['id']?.toString().trim();
    if (id == null || id.isEmpty) return null;

    final rawMb =
        (album['musicBrainzId'] ??
                album['musicBrainzID'] ??
                album['mbzAlbumId'] ??
                album['mbzAlbumID'] ??
                album['mbzReleaseId'] ??
                album['mbzReleaseID'])
            ?.toString()
            .trim();
    final musicBrainzId = (rawMb != null && rawMb.isNotEmpty) ? rawMb : null;

    final releaseDateVal = _formatDateValue(album['releaseDate']);
    final yearCandidate =
        album['year']?.toString().trim() ??
        album['releaseYear']?.toString().trim() ??
        releaseDateVal;
    int? year;
    if (yearCandidate != null && yearCandidate.isNotEmpty) {
      final match = RegExp(
        r'\b(1[6-9]\d{2}|2\d{3})\b',
      ).firstMatch(yearCandidate);
      if (match != null) {
        year = int.tryParse(match.group(1)!);
      }
    }

    return SubsonicAlbumMetadata(
      id: id,
      musicBrainzId: musicBrainzId,
      year: year,
    );
  }

  /// Parses a Subsonic song JSON map (from `getSong.view` or `search3.view`) into a normalized metadata map.
  ///
  /// Optional [albumMetadata] (fetched from `getAlbumList2.view` or `getAlbum.view`)
  /// supplies album-level `musicBrainzId` and fallback `year` when omitted from
  /// song objects.
  Map<String, dynamic> parseSongMetadata(
    Map<String, dynamic> song, {
    SubsonicAlbumMetadata? albumMetadata,
  }) {
    final genreList = <String>[];
    final genresRaw = song['genres'];
    if (genresRaw is List) {
      for (final g in genresRaw) {
        final name = (g as Map<String, dynamic>)['name']?.toString();
        if (name != null &&
            name.isNotEmpty &&
            name.toLowerCase() != 'unknown') {
          for (final part in MediaDurationReader.splitGenreList(name)) {
            if (!genreList.contains(part)) {
              genreList.add(part);
            }
          }
        }
      }
    }
    final genreStr = song['genre']?.toString();
    if (genreList.isEmpty &&
        genreStr != null &&
        genreStr.isNotEmpty &&
        genreStr.toLowerCase() != 'unknown') {
      for (final part in MediaDurationReader.splitGenreList(genreStr)) {
        if (!genreList.contains(part)) {
          genreList.add(part);
        }
      }
    }

    final durationSec = song['duration'];
    final durationMs = durationSec != null
        ? ((durationSec is num
                      ? durationSec.toDouble()
                      : double.tryParse(durationSec.toString()) ?? 0) *
                  1000)
              .round()
        : 0;

    final mbzRecId =
        song['mbzRecordingID']?.toString() ??
        song['mbzRecordingId']?.toString();
    final songMbzAlbId =
        (song['mbzAlbumId'] ??
                song['mbzAlbumID'] ??
                song['mbzReleaseId'] ??
                song['mbzReleaseID'])
            ?.toString()
            .trim();
    final mbzAlbId = (songMbzAlbId != null && songMbzAlbId.isNotEmpty)
        ? songMbzAlbId
        : albumMetadata?.musicBrainzId;
    final mbzArtId =
        song['mbzArtistId']?.toString() ?? song['mbzArtistID']?.toString();
    final mbzAlbArtId =
        song['mbzAlbumArtistId']?.toString() ??
        song['mbzAlbumArtistID']?.toString();

    final songArtists = <String>[];
    final songArtistsRaw = song['artists'];
    final artistRemoteIds = <String, String>{};
    if (songArtistsRaw is List) {
      for (final a in songArtistsRaw) {
        if (a is Map) {
          final n = a['name']?.toString().trim();
          final id = a['id']?.toString().trim();
          if (n != null && n.isNotEmpty && !songArtists.contains(n)) {
            songArtists.add(n);
          }
          if (n != null && n.isNotEmpty && id != null && id.isNotEmpty) {
            artistRemoteIds[n] = id;
          }
        }
      }
    }

    final songAlbumArtists = <String>[];
    final songAlbumArtistsRaw = song['albumArtists'];
    if (songAlbumArtistsRaw is List) {
      for (final a in songAlbumArtistsRaw) {
        if (a is Map) {
          final n = a['name']?.toString().trim();
          final id = a['id']?.toString().trim();
          if (n != null && n.isNotEmpty && !songAlbumArtists.contains(n)) {
            songAlbumArtists.add(n);
          }
          if (n != null && n.isNotEmpty && id != null && id.isNotEmpty) {
            artistRemoteIds.putIfAbsent(n, () => id);
          }
        }
      }
    }

    final albumArtist =
        song['displayAlbumArtist']?.toString() ??
        song['albumArtist']?.toString() ??
        ((song['albumArtists'] is List &&
                (song['albumArtists'] as List).isNotEmpty)
            ? (song['albumArtists'] as List).first['name']?.toString()
            : null);
    final trackArtist =
        song['displayArtist']?.toString() ??
        song['artist']?.toString() ??
        ((song['artists'] is List && (song['artists'] as List).isNotEmpty)
            ? (song['artists'] as List).first['name']?.toString()
            : null);

    final resolvedArtist =
        (albumArtist != null && albumArtist.trim().isNotEmpty)
        ? albumArtist.trim()
        : (trackArtist != null && trackArtist.trim().isNotEmpty
              ? trackArtist.trim()
              : null);

    final albumArtistId =
        song['albumArtistId']?.toString() ??
        ((song['albumArtists'] is List &&
                (song['albumArtists'] as List).isNotEmpty)
            ? (song['albumArtists'] as List).first['id']?.toString()
            : null);

    final rawTags = <String, String>{};

    // 1. Title & Subtitle
    final songTitle = song['title']?.toString().trim();
    if (songTitle != null && songTitle.isNotEmpty) {
      rawTags['TITLE'] = songTitle;
    }
    final titleSort =
        (song['titleSort'] ?? song['sortName'] ?? song['titlesort'])
            ?.toString()
            .trim();
    if (titleSort != null && titleSort.isNotEmpty) {
      rawTags['TITLESORT'] = titleSort;
    }
    final subtitle = (song['subtitle'] ?? song['subTitle'])?.toString().trim();
    if (subtitle != null && subtitle.isNotEmpty) {
      rawTags['SUBTITLE'] = subtitle;
    }

    // 2. Artists & Sorting
    if (trackArtist != null && trackArtist.trim().isNotEmpty) {
      rawTags['ARTIST'] = trackArtist.trim();
    } else if (resolvedArtist != null && resolvedArtist.isNotEmpty) {
      rawTags['ARTIST'] = resolvedArtist;
    }
    final artistSort = (song['artistSort'] ?? song['artistsort'])
        ?.toString()
        .trim();
    if (artistSort != null && artistSort.isNotEmpty) {
      rawTags['ARTISTSORT'] = artistSort;
    }
    if (songArtists.length > 1) {
      rawTags['ARTISTS'] = songArtists.join('; ');
    }

    // 3. Album Artist & Sorting
    if (albumArtist != null && albumArtist.trim().isNotEmpty) {
      rawTags['ALBUMARTIST'] = albumArtist.trim();
    }
    final albumArtistSort = (song['albumArtistSort'] ?? song['albumartistsort'])
        ?.toString()
        .trim();
    if (albumArtistSort != null && albumArtistSort.isNotEmpty) {
      rawTags['ALBUMARTISTSORT'] = albumArtistSort;
    }
    if (songAlbumArtists.length > 1) {
      rawTags['ALBUMARTISTS'] = songAlbumArtists.join('; ');
    }

    // 4. Album & Sorting
    final albumName = song['album']?.toString().trim();
    if (albumName != null && albumName.isNotEmpty) {
      rawTags['ALBUM'] = albumName;
    }
    final albumSort = (song['albumSort'] ?? song['albumsort'])
        ?.toString()
        .trim();
    if (albumSort != null && albumSort.isNotEmpty) {
      rawTags['ALBUMSORT'] = albumSort;
    }

    // 5. Track & Disc Number
    final trackNum = song['track']?.toString().trim();
    if (trackNum != null && trackNum.isNotEmpty) {
      rawTags['TRACK'] = trackNum;
    }
    final discNum = (song['discNumber'] ?? song['disc'])?.toString().trim();
    if (discNum != null && discNum.isNotEmpty) {
      rawTags['DISCNUMBER'] = discNum;
    }
    final discSubtitle =
        (song['discSubtitle'] ??
                song['discsubtitle'] ??
                song['setSubtitle'] ??
                song['setsubtitle'])
            ?.toString()
            .trim();
    if (discSubtitle != null && discSubtitle.isNotEmpty) {
      rawTags['DISCSUBTITLE'] = discSubtitle;
    }

    // 6. Year & Date
    final releaseDateVal = _formatDateValue(song['releaseDate']);
    final dateVal = _formatDateValue(song['date']) ?? releaseDateVal;
    var yearVal =
        song['year']?.toString().trim() ??
        song['releaseYear']?.toString().trim();

    if (yearVal == null || yearVal.isEmpty) {
      if (dateVal != null) {
        final match = RegExp(r'\b(1[6-9]\d{2}|2\d{3})\b').firstMatch(dateVal);
        if (match != null) {
          yearVal = match.group(0);
        }
      }
    }
    if ((yearVal == null || yearVal.isEmpty) && albumMetadata?.year != null) {
      yearVal = albumMetadata!.year.toString();
    }

    if (yearVal != null && yearVal.isNotEmpty) {
      rawTags['YEAR'] = yearVal;
    }
    if (dateVal != null && dateVal.isNotEmpty) {
      rawTags['DATE'] = dateVal;
    } else if (yearVal != null && yearVal.isNotEmpty) {
      rawTags['DATE'] = yearVal;
    }
    if (releaseDateVal != null && releaseDateVal.isNotEmpty) {
      rawTags['RELEASEDATE'] = releaseDateVal;
    }

    // Original Release Date / Year
    final origReleaseDateVal = _formatDateValue(song['originalReleaseDate']);
    final origDateVal =
        _formatDateValue(song['originalDate']) ?? origReleaseDateVal;
    var origYearVal = song['originalYear']?.toString().trim();
    if (origYearVal == null || origYearVal.isEmpty) {
      if (origDateVal != null) {
        final match = RegExp(r'\b(19\d\d|20\d\d)\b').firstMatch(origDateVal);
        if (match != null) {
          origYearVal = match.group(0);
        }
      }
    }
    if (origYearVal != null && origYearVal.isNotEmpty) {
      rawTags['ORIGINALYEAR'] = origYearVal;
    }
    if (origDateVal != null && origDateVal.isNotEmpty) {
      rawTags['ORIGINALDATE'] = origDateVal;
    } else if (origYearVal != null && origYearVal.isNotEmpty) {
      rawTags['ORIGINALDATE'] = origYearVal;
    }

    // 7. Genre
    if (genreList.isNotEmpty) {
      rawTags['GENRE'] = genreList.join(', ');
    } else if (genreStr != null &&
        genreStr.trim().isNotEmpty &&
        genreStr.toLowerCase() != 'unknown') {
      rawTags['GENRE'] = genreStr.trim();
    }

    // 8. Comment & Description
    if (song['comment'] != null) {
      final c = song['comment'].toString().trim();
      if (c.isNotEmpty) rawTags['COMMENT'] = c;
    }
    final description = song['description']?.toString().trim();
    if (description != null && description.isNotEmpty) {
      rawTags['DESCRIPTION'] = description;
    }

    // 9. Lyrics
    final songLyrics = song['lyrics']?.toString().trim();
    final songSyncedLyrics = (song['syncedLyrics'] ?? song['synced_lyrics'])
        ?.toString()
        .trim();
    final songUnsyncedLyrics =
        (song['unsyncedLyrics'] ?? song['unsynced_lyrics'])?.toString().trim();

    if (songSyncedLyrics != null && songSyncedLyrics.isNotEmpty) {
      rawTags['SYNCEDLYRICS'] = songSyncedLyrics;
      rawTags.putIfAbsent('LYRICS', () => songSyncedLyrics);
    }
    if (songUnsyncedLyrics != null && songUnsyncedLyrics.isNotEmpty) {
      rawTags['UNSYNCEDLYRICS'] = songUnsyncedLyrics;
      rawTags.putIfAbsent('LYRICS', () => songUnsyncedLyrics);
    }
    if (songLyrics != null && songLyrics.isNotEmpty) {
      rawTags['LYRICS'] = songLyrics;
      if (LrcParser.parse(songLyrics).isSynced) {
        rawTags.putIfAbsent('SYNCEDLYRICS', () => songLyrics);
      } else {
        rawTags.putIfAbsent('UNSYNCEDLYRICS', () => songLyrics);
      }
    }

    // 10. Credits & Personnel
    final composer =
        _formatPeopleList(song['composers']) ??
        song['composer']?.toString().trim();
    if (composer != null && composer.isNotEmpty) {
      rawTags['COMPOSER'] = composer;
    }
    final composerSort = (song['composerSort'] ?? song['composersort'])
        ?.toString()
        .trim();
    if (composerSort != null && composerSort.isNotEmpty) {
      rawTags['COMPOSERSORT'] = composerSort;
    }
    final conductor =
        _formatPeopleList(song['conductors']) ??
        song['conductor']?.toString().trim();
    if (conductor != null && conductor.isNotEmpty) {
      rawTags['CONDUCTOR'] = conductor;
    }
    final lyricist =
        _formatPeopleList(song['lyricists']) ??
        song['lyricist']?.toString().trim();
    if (lyricist != null && lyricist.isNotEmpty) {
      rawTags['LYRICIST'] = lyricist;
    }
    final arranger =
        _formatPeopleList(song['arrangers']) ??
        song['arranger']?.toString().trim();
    if (arranger != null && arranger.isNotEmpty) {
      rawTags['ARRANGER'] = arranger;
    }
    final performer =
        _formatPeopleList(song['performers']) ??
        song['performer']?.toString().trim();
    if (performer != null && performer.isNotEmpty) {
      rawTags['PERFORMER'] = performer;
    }

    // 11. Musical & Publishing Properties
    final bpm = song['bpm']?.toString().trim();
    if (bpm != null && bpm.isNotEmpty) {
      rawTags['BPM'] = bpm;
    }
    final initialKey = (song['initialKey'] ?? song['key'])?.toString().trim();
    if (initialKey != null && initialKey.isNotEmpty) {
      rawTags['INITIALKEY'] = initialKey;
    }
    final mood =
        _formatPeopleList(song['moods']) ?? song['mood']?.toString().trim();
    if (mood != null && mood.isNotEmpty) {
      rawTags['MOOD'] = mood;
    }
    final contentGroup = (song['contentGroup'] ?? song['grouping'])
        ?.toString()
        .trim();
    if (contentGroup != null && contentGroup.isNotEmpty) {
      rawTags['CONTENTGROUP'] = contentGroup;
    }

    final catalogNum =
        (song['catalogNum'] ?? song['catalogNumber'] ?? song['catalognumber'])
            ?.toString()
            .trim();
    if (catalogNum != null && catalogNum.isNotEmpty) {
      rawTags['CATALOGNUMBER'] = catalogNum;
    }
    final label =
        _formatPeopleList(song['recordLabels']) ??
        (song['recordLabel'] ?? song['label'])?.toString().trim();
    if (label != null && label.isNotEmpty) {
      rawTags['LABEL'] = label;
    }
    final publisher = song['publisher']?.toString().trim();
    if (publisher != null && publisher.isNotEmpty) {
      rawTags['PUBLISHER'] = publisher;
    } else if (label != null && label.isNotEmpty) {
      rawTags.putIfAbsent('PUBLISHER', () => label);
    }
    final barcode = song['barcode']?.toString().trim();
    if (barcode != null && barcode.isNotEmpty) {
      rawTags['BARCODE'] = barcode;
    }
    final isrc = song['isrc']?.toString().trim();
    if (isrc != null && isrc.isNotEmpty) {
      rawTags['ISRC'] = isrc;
    }
    final asin = song['asin']?.toString().trim();
    if (asin != null && asin.isNotEmpty) {
      rawTags['ASIN'] = asin;
    }
    final copyright = song['copyright']?.toString().trim();
    if (copyright != null && copyright.isNotEmpty) {
      rawTags['COPYRIGHT'] = copyright;
    }
    final media = song['media']?.toString().trim();
    if (media != null && media.isNotEmpty) {
      rawTags['MEDIA'] = media;
    }
    final language = song['language']?.toString().trim();
    if (language != null && language.isNotEmpty) {
      rawTags['LANGUAGE'] = language;
    }
    if (durationMs > 0) {
      rawTags['LENGTH'] = (durationMs ~/ 1000).toString();
    }

    // 12. ReplayGain & Loudness
    final replayGainObj = song['replayGain'];
    final rgTrackGain =
        song['rgTrackGain'] ??
        (replayGainObj is Map ? replayGainObj['trackGain'] : null);
    final rgAlbumGain =
        song['rgAlbumGain'] ??
        (replayGainObj is Map ? replayGainObj['albumGain'] : null);
    final rgTrackPeak =
        song['rgTrackPeak'] ??
        (replayGainObj is Map ? replayGainObj['trackPeak'] : null);
    final rgAlbumPeak =
        song['rgAlbumPeak'] ??
        (replayGainObj is Map ? replayGainObj['albumPeak'] : null);

    if (rgTrackGain != null && !rawTags.containsKey('REPLAYGAIN_TRACK_GAIN')) {
      final cleanGain = rgTrackGain
          .toString()
          .replaceAll('dB', '')
          .replaceAll(' ', '')
          .trim();
      final gainVal = double.tryParse(cleanGain);
      rawTags['REPLAYGAIN_TRACK_GAIN'] = gainVal != null
          ? '${gainVal.toStringAsFixed(2)} dB'
          : '$cleanGain dB';
      if (gainVal != null) {
        final lufs = (-18.0 - gainVal).toStringAsFixed(2);
        rawTags['LUFS'] = '$lufs LUFS';
        rawTags['TRACK_LOUDNESS'] = '$lufs LUFS';
      }
    }
    if (rgAlbumGain != null && !rawTags.containsKey('REPLAYGAIN_ALBUM_GAIN')) {
      final cleanGain = rgAlbumGain
          .toString()
          .replaceAll('dB', '')
          .replaceAll(' ', '')
          .trim();
      final gainVal = double.tryParse(cleanGain);
      rawTags['REPLAYGAIN_ALBUM_GAIN'] = gainVal != null
          ? '${gainVal.toStringAsFixed(2)} dB'
          : '$cleanGain dB';
      if (gainVal != null) {
        final lufs = (-18.0 - gainVal).toStringAsFixed(2);
        rawTags['ALBUM_LOUDNESS'] = '$lufs LUFS';
      }
    }
    if (rgTrackPeak != null && !rawTags.containsKey('REPLAYGAIN_TRACK_PEAK')) {
      rawTags['REPLAYGAIN_TRACK_PEAK'] = rgTrackPeak.toString();
    }
    if (rgAlbumPeak != null && !rawTags.containsKey('REPLAYGAIN_ALBUM_PEAK')) {
      rawTags['REPLAYGAIN_ALBUM_PEAK'] = rgAlbumPeak.toString();
    }
    final r128TrackGain = song['r128TrackGain']?.toString().trim();
    if (r128TrackGain != null && r128TrackGain.isNotEmpty) {
      rawTags['R128_TRACK_GAIN'] = r128TrackGain;
    }
    final r128AlbumGain = song['r128AlbumGain']?.toString().trim();
    if (r128AlbumGain != null && r128AlbumGain.isNotEmpty) {
      rawTags['R128_ALBUM_GAIN'] = r128AlbumGain;
    }

    // 13. MusicBrainz
    if (mbzRecId != null && mbzRecId.isNotEmpty) {
      rawTags['MUSICBRAINZ_TRACKID'] = mbzRecId;
    }
    if (mbzAlbId != null && mbzAlbId.isNotEmpty) {
      rawTags['MUSICBRAINZ_ALBUMID'] = mbzAlbId;
    }
    if (mbzArtId != null && mbzArtId.isNotEmpty) {
      rawTags['MUSICBRAINZ_ARTISTID'] = mbzArtId;
    }
    if (mbzAlbArtId != null && mbzAlbArtId.isNotEmpty) {
      rawTags['MUSICBRAINZ_ALBUMARTISTID'] = mbzAlbArtId;
    }
    final mbzRelGroup = (song['mbzReleaseGroupId'] ?? song['mbzReleaseGroupID'])
        ?.toString()
        .trim();
    if (mbzRelGroup != null && mbzRelGroup.isNotEmpty) {
      rawTags['MUSICBRAINZ_RELEASEGROUPID'] = mbzRelGroup;
    }
    final mbzRelTrack = (song['mbzTrackId'] ?? song['mbzTrackID'])
        ?.toString()
        .trim();
    if (mbzRelTrack != null && mbzRelTrack.isNotEmpty) {
      rawTags['MUSICBRAINZ_RELEASETRACKID'] = mbzRelTrack;
    }
    final mbzDisc = (song['mbzDiscId'] ?? song['mbzDiscID'])?.toString().trim();
    if (mbzDisc != null && mbzDisc.isNotEmpty) {
      rawTags['MUSICBRAINZ_DISCID'] = mbzDisc;
    }
    final mbzWork = (song['mbzWorkId'] ?? song['mbzWorkID'])?.toString().trim();
    if (mbzWork != null && mbzWork.isNotEmpty) {
      rawTags['MUSICBRAINZ_WORKID'] = mbzWork;
    }
    final mbzOrigAlb =
        (song['mbzOriginalAlbumId'] ??
                song['mbzOriginalReleaseId'] ??
                song['mbzOriginalAlbumID'] ??
                song['mbzOriginalReleaseID'])
            ?.toString()
            .trim();
    if (mbzOrigAlb != null && mbzOrigAlb.isNotEmpty) {
      rawTags['MUSICBRAINZ_ORIGINALALBUMID'] = mbzOrigAlb;
    }
    final mbzOrigArt =
        (song['mbzOriginalArtistId'] ?? song['mbzOriginalArtistID'])
            ?.toString()
            .trim();
    if (mbzOrigArt != null && mbzOrigArt.isNotEmpty) {
      rawTags['MUSICBRAINZ_ORIGINALARTISTID'] = mbzOrigArt;
    }

    // 14. Custom Tags collection from OpenSubsonic / Navidrome
    void addCustomTag(String key, dynamic val) {
      if (val == null) return;
      final cleanKey = key.toUpperCase().replaceAll('\u0000', '').trim();
      if (cleanKey.isEmpty) return;
      final rawVal = (val is List && val.isNotEmpty)
          ? val
                .map((e) => e?.toString().trim())
                .where((s) => s != null && s.isNotEmpty)
                .join('; ')
          : val.toString();
      final cleanVal = rawVal.replaceAll('\u0000', '').trim();
      if (cleanVal.isNotEmpty) {
        rawTags[cleanKey] = cleanVal;
      }
    }

    final tagsCandidate = song['tags'] ?? song['customTags'] ?? song['tag'];
    if (tagsCandidate is Map) {
      tagsCandidate.forEach((k, v) => addCustomTag(k.toString(), v));
    } else if (tagsCandidate is List) {
      for (final item in tagsCandidate) {
        if (item is Map) {
          final name = (item['name'] ?? item['key'] ?? item['tag'])?.toString();
          final val = item['value'] ?? item['val'];
          if (name != null) addCustomTag(name, val);
        }
      }
    }

    // 15. Dynamic / Unmapped Top-Level Attributes
    const ignoredKeys = {
      'id',
      'parent',
      'isdir',
      'coverart',
      'size',
      'contenttype',
      'suffix',
      'transcodedcontenttype',
      'transcodedsuffix',
      'duration',
      'bitrate',
      'path',
      'isvideo',
      'userrating',
      'averagerating',
      'playcount',
      'created',
      'albumid',
      'artistid',
      'type',
      'bookmarkposition',
      'originalwidth',
      'originalheight',
      'starred',
      'albumartists',
      'artists',
      'genres',
      'moods',
      'composers',
      'conductors',
      'lyricists',
      'arrangers',
      'performers',
      'recordlabels',
      'replaygain',
      'tags',
      'customtags',
      'tag',
      'displayartist',
      'displayalbumartist',
      'channelcount',
      'samplingrate',
      'samplerate',
      'bitdepth',
      'lyrics',
      'syncedlyrics',
      'synced_lyrics',
      'unsyncedlyrics',
      'unsynced_lyrics',
      'rgtrackgain',
      'rgalbumgain',
      'rgtrackpeak',
      'rgalbumpeak',
      'r128trackgain',
      'r128albumgain',
      'mbzrecordingid',
      'mbzrecording_id',
      'mbzalbumid',
      'mbzalbum_id',
      'mbzartistid',
      'mbzartist_id',
      'mbzalbumartistid',
      'mbzalbumartist_id',
      'mbzreleasegroupid',
      'mbzreleasegroup_id',
      'mbztrackid',
      'mbztrack_id',
      'mbzdiscid',
      'mbzdisc_id',
      'mbzworkid',
      'mbzwork_id',
      'mbzoriginalalbumid',
      'mbzoriginalalbum_id',
      'mbzoriginalreleaseid',
      'mbzoriginalrelease_id',
      'mbzoriginalartistid',
      'mbzoriginalartist_id',
    };

    song.forEach((key, val) {
      final lowerKey = key.toLowerCase();
      if (!ignoredKeys.contains(lowerKey)) {
        if (val is String || val is num || val is bool) {
          final cleanVal = val.toString().replaceAll('\u0000', '').trim();
          final cleanKey = key
              .toUpperCase()
              .replaceAll('\u0000', '')
              .replaceAll('_', '')
              .trim();
          if (cleanKey.isNotEmpty && cleanVal.isNotEmpty) {
            rawTags.putIfAbsent(cleanKey, () => cleanVal);
          }
        }
      }
    });

    // Derive LUFS if REPLAYGAIN_TRACK_GAIN came from tagsObj or elsewhere
    if (rawTags.containsKey('REPLAYGAIN_TRACK_GAIN') &&
        !rawTags.containsKey('LUFS')) {
      final clean = rawTags['REPLAYGAIN_TRACK_GAIN']!
          .replaceAll('dB', '')
          .replaceAll(' ', '')
          .trim();
      final gainVal = double.tryParse(clean);
      if (gainVal != null) {
        final lufs = (-18.0 - gainVal).toStringAsFixed(2);
        rawTags['LUFS'] = '$lufs LUFS';
        rawTags['TRACK_LOUDNESS'] = '$lufs LUFS';
      }
    }
    if (rawTags.containsKey('REPLAYGAIN_ALBUM_GAIN') &&
        !rawTags.containsKey('ALBUM_LOUDNESS')) {
      final clean = rawTags['REPLAYGAIN_ALBUM_GAIN']!
          .replaceAll('dB', '')
          .replaceAll(' ', '')
          .trim();
      final gainVal = double.tryParse(clean);
      if (gainVal != null) {
        rawTags['ALBUM_LOUDNESS'] =
            '${(-18.0 - gainVal).toStringAsFixed(2)} LUFS';
      }
    }

    var effectiveAlbumArtist = albumArtist?.trim();
    final isCompilation =
        song['compilation'] == true ||
        song['compilation'] == 1 ||
        song['compilation'] == '1' ||
        song['compilation']?.toString().toLowerCase() == 'true' ||
        rawTags['COMPILATION'] == '1' ||
        rawTags['COMPILATION']?.toLowerCase() == 'true' ||
        rawTags['TCMP'] == '1' ||
        rawTags['CPIL'] == '1';

    if (isCompilation &&
        (effectiveAlbumArtist == null || effectiveAlbumArtist.isEmpty)) {
      effectiveAlbumArtist = 'Various Artists';
    }
    if (effectiveAlbumArtist != null) {
      final trimmed = effectiveAlbumArtist.trim();
      if (trimmed.toLowerCase() == 'various' ||
          trimmed.toLowerCase() == 'various artists') {
        effectiveAlbumArtist = 'Various Artists';
      }
    }

    final explicitVal =
        song['explicit'] ??
        song['isExplicit'] ??
        song['itunesadvisory'] ??
        song['itunesAdvisory'] ??
        song['itunadvisory'] ??
        song['itunAdvisory'] ??
        song['advisory'] ??
        song['contentRating'] ??
        song['parentalRating'] ??
        song['rating'];
    final explicitValStr = explicitVal?.toString().toLowerCase();
    final isExplicitFromSong =
        explicitVal == true ||
        explicitVal == 1 ||
        explicitVal == '1' ||
        explicitValStr == 'true' ||
        explicitValStr == 'yes' ||
        explicitValStr == 'explicit' ||
        explicitValStr == 'ex' ||
        (explicitValStr != null && explicitValStr.contains('explicit')) ||
        (song['comment']?.toString().toLowerCase().contains('explicit') ??
            false) ||
        MediaDurationReader.isExplicitFromTitle(song['title']?.toString());

    final isExplicit =
        isExplicitFromSong || MediaDurationReader.isExplicitFromTags(rawTags);

    if (isCompilation) {
      rawTags['COMPILATION'] = '1';
    }
    if (isExplicit) {
      rawTags['ITUNESADVISORY'] = '1';
    }

    return {
      'title': song['title']?.toString(),
      'artist': resolvedArtist,
      'trackArtist': trackArtist,
      'albumArtist': effectiveAlbumArtist,
      'artistNames': songArtists,
      'albumArtistNames': songAlbumArtists,
      'artistRemoteIds': artistRemoteIds,
      'isCompilation': isCompilation,
      'album': song['album']?.toString(),
      'durationMs': durationMs,
      'trackNumber': song['track'] is num
          ? (song['track'] as num).toInt()
          : null,
      'discNumber': song['discNumber'] is num
          ? (song['discNumber'] as num).toInt()
          : null,
      'year': () {
        final candidate = (yearVal != null && yearVal.isNotEmpty)
            ? yearVal
            : origYearVal;
        if (candidate == null || candidate.isEmpty) return null;
        final match = RegExp(r'\b(1[6-9]\d{2}|2\d{3})\b').firstMatch(candidate);
        return match != null ? int.tryParse(match.group(1)!) : null;
      }(),
      'bitrate': song['bitRate'] is num
          ? (song['bitRate'] as num).toInt()
          : null,
      'sampleRate': song['sampleRate'] is num
          ? (song['sampleRate'] as num).toInt()
          : null,
      'genres': genreList,
      'mbzRecordingId': mbzRecId,
      'mbzArtistId': mbzArtId,
      'mbzAlbumId': mbzAlbId,
      'mbzAlbumArtistId': mbzAlbArtId,
      'suffix': song['suffix']?.toString(),
      'hasCoverArt':
          song['hasCoverArt'] == true ||
          (song['coverArt'] != null && song['coverArt'].toString().isNotEmpty),
      'coverArtId': song['coverArt']?.toString() ?? song['id']?.toString(),
      'albumId': song['albumId']?.toString(),
      'artistId':
          albumArtistId ??
          song['artistId']?.toString() ??
          ((song['artists'] is List && (song['artists'] as List).isNotEmpty)
              ? (song['artists'] as List).first['id']?.toString()
              : null),
      'rawTags': Map<String, String>.fromEntries(
        rawTags.entries
            .map(
              (e) => MapEntry(
                e.key.toUpperCase().replaceAll('\u0000', '').trim(),
                e.value.replaceAll('\u0000', '').trim(),
              ),
            )
            .where((e) => e.key.isNotEmpty && e.value.isNotEmpty),
      ),
      'isExplicit': isExplicit,
      'isFavorite': song['starred'] != null,
      'playCount': song['playCount'] is num
          ? (song['playCount'] as num).toInt()
          : null,
    };
  }

  /// Fetches all tracks from Subsonic/Navidrome server via `search3.view` using paginated requests.
  ///
  /// Delegates to [getAllTracksViaSearch3WithStatus] and returns the collected song maps.
  Future<List<Map<String, dynamic>>> getAllTracksViaSearch3(
    RemoteServer server,
    String password, {
    void Function(int fetched, String status)? onProgress,
    bool Function()? isCancelled,
  }) async {
    final result = await getAllTracksViaSearch3WithStatus(
      server,
      password,
      onProgress: onProgress,
      isCancelled: isCancelled,
    );
    return result.songs;
  }

  /// Fetches all tracks from a Subsonic/Navidrome server via `search3.view` and reports
  /// whether pagination completed cleanly.
  ///
  /// **Purpose**: Paginates through the entire server song catalog with HTTP keep-alive and
  /// per-page retry so transient errors never silently truncate the library and trigger
  /// accidental differential pruning.
  ///
  /// **Inputs**:
  /// - [server]: Remote Subsonic/Navidrome server instance.
  /// - [password]: Plaintext server credential.
  /// - [onProgress]: Optional callback receiving `(fetchedCount, statusMessage)`.
  /// - [isCancelled]: Optional callback checked before each page request.
  ///
  /// **Outputs**: A record with `songs`, `isComplete` (`true` only when pagination reached
  /// the end of the server catalog without errors or cancellation), and optional `error`.
  ///
  /// **Side effects**: Performs paginated HTTP GET requests to `search3.view` and decodes JSON
  /// in a background isolate.
  Future<({List<Map<String, dynamic>> songs, bool isComplete, String? error})>
  getAllTracksViaSearch3WithStatus(
    RemoteServer server,
    String password, {
    void Function(int fetched, String status)? onProgress,
    bool Function()? isCancelled,
  }) async {
    final baseUrl = _normalizeUrl(server.host, server.port);
    final allSongs = <Map<String, dynamic>>[];
    final seenSongIds = <String>{};
    const limit = 1000;
    const maxPageAttempts = 3;
    int offset = 0;

    final client = http.Client();
    try {
      while (true) {
        if (isCancelled?.call() == true) {
          return (songs: allSongs, isComplete: false, error: 'Cancelled');
        }

        http.Response? response;
        Object? lastError;
        StackTrace? lastStack;

        for (var attempt = 1; attempt <= maxPageAttempts; attempt++) {
          if (isCancelled?.call() == true) {
            return (songs: allSongs, isComplete: false, error: 'Cancelled');
          }
          try {
            final params = _buildAuthParams(server.username, password);
            params['query'] = '';
            params['songCount'] = '$limit';
            params['songOffset'] = '$offset';
            params['albumCount'] = '0';
            params['artistCount'] = '0';

            final uri = Uri.parse(
              '$baseUrl/rest/search3.view',
            ).replace(queryParameters: params);
            final candidate = await client
                .get(uri)
                .timeout(const Duration(seconds: 30));

            if (candidate.statusCode == 200) {
              response = candidate;
              break;
            }

            // Retry transient 5xx / 429 errors; abort immediately on 4xx client errors.
            final isRetryableStatus =
                candidate.statusCode >= 500 || candidate.statusCode == 429;
            lastError = HttpException(
              'HTTP ${candidate.statusCode}: ${candidate.reasonPhrase ?? 'Error'}',
            );
            if (!isRetryableStatus || attempt == maxPageAttempts) {
              break;
            }
          } catch (error, stack) {
            lastError = error;
            lastStack = stack;
            if (attempt == maxPageAttempts) {
              break;
            }
          }

          await Future<void>.delayed(Duration(milliseconds: 500 * attempt));
        }

        if (response == null) {
          if (lastError != null && !_isNetworkOrTimeoutError(lastError)) {
            CrashlyticsService.recordNonFatal(
              lastError,
              lastStack ?? StackTrace.current,
              reason:
                  'Subsonic getAllTracksViaSearch3 failed at offset $offset for ${server.host}',
            );
          }
          return (
            songs: allSongs,
            isComplete: false,
            error:
                lastError?.toString() ?? 'Failed to fetch tracks from server',
          );
        }

        final body = response.body;
        final decoded = await Isolate.run(() => json.decode(body));
        if (decoded is! Map<String, dynamic>) {
          return (
            songs: allSongs,
            isComplete: false,
            error: 'Invalid JSON response from server at offset $offset',
          );
        }

        final subResponse = decoded['subsonic-response'];
        if (subResponse is! Map || subResponse['status'] != 'ok') {
          final errObj = subResponse is Map ? subResponse['error'] : null;
          final apiMsg =
              (errObj is Map ? errObj['message']?.toString() : null) ??
              'Subsonic API returned non-ok status';
          return (songs: allSongs, isComplete: false, error: apiMsg);
        }

        final searchResult = subResponse['searchResult3'];
        final songs = searchResult is Map
            ? searchResult['song'] as List?
            : null;
        if (songs == null || songs.isEmpty) {
          return (songs: allSongs, isComplete: true, error: null);
        }

        var addedOnPage = 0;
        for (final song in songs) {
          if (song is Map<String, dynamic>) {
            final songId = song['id']?.toString() ?? '';
            if (songId.isEmpty || seenSongIds.add(songId)) {
              allSongs.add(song);
              addedOnPage++;
            }
          }
        }

        onProgress?.call(
          allSongs.length,
          'Fetched ${allSongs.length} tracks from Subsonic server...',
        );

        // Guard against servers that ignore songOffset and repeat the first page.
        if (addedOnPage == 0) {
          return (songs: allSongs, isComplete: true, error: null);
        }

        // Advance by the actual page size returned by the server and continue until
        // an empty page is returned (never assume a fixed page ceiling).
        offset += songs.length;
      }
    } catch (error, stack) {
      if (!_isNetworkOrTimeoutError(error)) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'Subsonic getAllTracksViaSearch3 failed for ${server.host}',
        );
      }
      return (songs: allSongs, isComplete: false, error: error.toString());
    } finally {
      client.close();
    }
  }

  /// Fetches album-level metadata (`musicBrainzId`, `year`) for all albums on a
  /// Subsonic/Navidrome server via paginated `getAlbumList2.view` requests.
  ///
  /// **Purpose**: OpenSubsonic `search3.view` song objects do not include the
  /// album's MusicBrainz Release ID; `getAlbumList2.view` returns `AlbumID3`
  /// objects keyed by the same `albumId` referenced by songs.
  ///
  /// **Inputs**:
  /// - [server]: Target Subsonic/Navidrome server.
  /// - [password]: Plaintext server credential.
  /// - [client]: Optional HTTP client (for connection reuse or test injection).
  /// - [isCancelled]: Optional cancellation predicate checked before each page.
  ///
  /// **Outputs**: Map of `remoteAlbumId -> SubsonicAlbumMetadata`. Best-effort:
  /// returns collected entries (or an empty map) on error so sync never aborts.
  ///
  /// **Side effects**: Performs paginated HTTP GET requests to `getAlbumList2.view`.
  Future<Map<String, SubsonicAlbumMetadata>> getAllAlbumMetadata(
    RemoteServer server,
    String password, {
    http.Client? client,
    bool Function()? isCancelled,
  }) async {
    final baseUrl = _normalizeUrl(server.host, server.port);
    final result = <String, SubsonicAlbumMetadata>{};
    const pageSize = 500;
    const maxPageAttempts = 3;
    var offset = 0;

    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      while (true) {
        if (isCancelled?.call() == true) {
          return result;
        }

        http.Response? response;
        for (var attempt = 1; attempt <= maxPageAttempts; attempt++) {
          if (isCancelled?.call() == true) {
            return result;
          }
          try {
            final params = _buildAuthParams(server.username, password);
            params['type'] = 'alphabeticalByName';
            params['size'] = '$pageSize';
            params['offset'] = '$offset';

            final uri = Uri.parse(
              '$baseUrl/rest/getAlbumList2.view',
            ).replace(queryParameters: params);
            final candidate = await httpClient
                .get(uri)
                .timeout(const Duration(seconds: 20));
            if (candidate.statusCode == 200) {
              response = candidate;
              break;
            }
            final isRetryable =
                candidate.statusCode >= 500 || candidate.statusCode == 429;
            if (!isRetryable || attempt == maxPageAttempts) {
              break;
            }
          } catch (_) {
            if (attempt == maxPageAttempts) {
              break;
            }
          }
          await Future<void>.delayed(Duration(milliseconds: 400 * attempt));
        }

        if (response == null) {
          return result;
        }

        final body = response.body;
        final decoded = await Isolate.run(() => json.decode(body));
        if (decoded is! Map<String, dynamic>) {
          return result;
        }

        final subResponse = decoded['subsonic-response'];
        if (subResponse is! Map || subResponse['status'] != 'ok') {
          return result;
        }

        final albumList2 = subResponse['albumList2'];
        final rawAlbums = albumList2 is Map ? albumList2['album'] : null;
        final albums = rawAlbums is List
            ? rawAlbums
            : (rawAlbums is Map ? [rawAlbums] : const []);
        if (albums.isEmpty) {
          return result;
        }

        var addedOnPage = 0;
        for (final item in albums) {
          if (item is Map<String, dynamic>) {
            final parsed = parseAlbumMetadata(item);
            if (parsed != null && !result.containsKey(parsed.id)) {
              result[parsed.id] = parsed;
              addedOnPage++;
            }
          }
        }

        // Guard against servers that ignore offset and repeat page 1.
        if (addedOnPage == 0) {
          return result;
        }

        offset += albums.length;
      }
    } catch (_) {
      return result;
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  /// Fetches album-level metadata for a single album via `getAlbum.view`.
  ///
  /// Best-effort: returns `null` if the request fails or the album is missing.
  Future<SubsonicAlbumMetadata?> getAlbumMetadata(
    RemoteServer server,
    String password,
    String albumId, {
    http.Client? client,
  }) async {
    final cleanAlbumId = _cleanTrackId(albumId);
    if (cleanAlbumId.isEmpty) return null;

    final baseUrl = _normalizeUrl(server.host, server.port);
    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final params = _buildAuthParams(server.username, password);
      params['id'] = cleanAlbumId;
      final uri = Uri.parse(
        '$baseUrl/rest/getAlbum.view',
      ).replace(queryParameters: params);
      final response = await httpClient
          .get(uri)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;

      final data = json.decode(response.body);
      final subResponse = data is Map ? data['subsonic-response'] : null;
      if (subResponse is! Map || subResponse['status'] != 'ok') return null;

      final album = subResponse['album'];
      if (album is! Map<String, dynamic>) return null;
      return parseAlbumMetadata(album);
    } catch (_) {
      return null;
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  /// Fetches the server library scan status from `getScanStatus.view`.
  ///
  /// Returns a map with `scanning: bool`, `count: int?`, and `lastScan: String?`
  /// or null if unsupported or network fails.
  Future<Map<String, dynamic>?> getScanStatus(
    RemoteServer server,
    String password,
  ) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final params = _buildAuthParams(server.username, password);
      final uri = Uri.parse(
        '$baseUrl/rest/getScanStatus.view',
      ).replace(queryParameters: params);
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;

      final data = json.decode(response.body);
      final subResponse = data['subsonic-response'];
      if (subResponse == null || subResponse['status'] != 'ok') return null;

      final scanStatus = subResponse['scanStatus'];
      if (scanStatus is Map<String, dynamic>) {
        return scanStatus;
      }
      return null;
    } catch (error, stack) {
      if (!_isNetworkOrTimeoutError(error)) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'Subsonic getScanStatus failed for ${server.host}',
        );
      }
      return null;
    }
  }

  /// Searches for a song on the server by title and optional artist/album/duration.
  ///
  /// Useful for self-healing/reconciliation when track IDs change after a server rescan.
  Future<Map<String, dynamic>?> searchSong({
    required RemoteServer server,
    required String password,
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
      final durationSeconds = durationMs != null && durationMs > 0
          ? durationMs ~/ 1000
          : 0;

      final baseUrl = _normalizeUrl(server.host, server.port);

      Future<List<Map<String, dynamic>>> executeQuery(String q) async {
        final params = _buildAuthParams(server.username, password);
        params['query'] = q;
        params['songCount'] = '20';
        params['albumCount'] = '0';
        params['artistCount'] = '0';

        final uri = Uri.parse(
          '$baseUrl/rest/search3.view',
        ).replace(queryParameters: params);
        final response = await http
            .get(uri)
            .timeout(const Duration(seconds: 10));

        if (response.statusCode != 200) return const [];

        final data = json.decode(response.body);
        final subResponse = data['subsonic-response'];
        if (subResponse == null || subResponse['status'] != 'ok') {
          return const [];
        }

        final searchResult =
            subResponse['searchResult3'] as Map<String, dynamic>?;
        final songs = searchResult?['song'] as List?;
        if (songs == null) return const [];
        return songs.whereType<Map<String, dynamic>>().toList();
      }

      var songs = <Map<String, dynamic>>[];
      if (cleanArtist.isNotEmpty && cleanArtist != 'unknown artist') {
        songs = await executeQuery('$cleanArtist ${title.trim()}');
      }
      if (songs.isEmpty) {
        songs = await executeQuery(title.trim());
      }
      if (songs.isEmpty) return null;

      Map<String, dynamic>? bestMatch;
      int bestScore = -1;

      for (final s in songs) {
        final sTitle = (s['title']?.toString() ?? '').trim().toLowerCase();
        if (sTitle != cleanTitle) continue;

        final sArtist = (s['artist']?.toString() ?? '').trim().toLowerCase();
        final sAlbum = (s['album']?.toString() ?? '').trim().toLowerCase();
        final sDuration = (s['duration'] as num?)?.toInt() ?? 0;

        final candidateArtists = <String>{if (sArtist.isNotEmpty) sArtist};
        final displayArtist = (s['displayArtist']?.toString() ?? '')
            .trim()
            .toLowerCase();
        if (displayArtist.isNotEmpty) candidateArtists.add(displayArtist);
        final albumArtist = (s['albumArtist']?.toString() ?? '')
            .trim()
            .toLowerCase();
        if (albumArtist.isNotEmpty) candidateArtists.add(albumArtist);

        final artistsList = s['artists'] as List?;
        if (artistsList != null) {
          for (final a in artistsList) {
            if (a is Map) {
              final aName = (a['name']?.toString() ?? '').trim().toLowerCase();
              if (aName.isNotEmpty) candidateArtists.add(aName);
            }
          }
        }
        final albumArtistsList = s['albumArtists'] as List?;
        if (albumArtistsList != null) {
          for (final a in albumArtistsList) {
            if (a is Map) {
              final aName = (a['name']?.toString() ?? '').trim().toLowerCase();
              if (aName.isNotEmpty) candidateArtists.add(aName);
            }
          }
        }

        var artistMatches = false;
        if (cleanArtist.isNotEmpty && cleanArtist != 'unknown artist') {
          for (final ca in candidateArtists) {
            if (ca == cleanArtist ||
                ca.contains(cleanArtist) ||
                cleanArtist.contains(ca)) {
              artistMatches = true;
              break;
            }
          }
        }

        var albumMatches = false;
        if (cleanAlbum.isNotEmpty && cleanAlbum != 'unknown album') {
          if (sAlbum == cleanAlbum ||
              sAlbum.contains(cleanAlbum) ||
              cleanAlbum.contains(sAlbum)) {
            albumMatches = true;
          }
        }

        var durationMatches = false;
        if (durationSeconds > 0 && sDuration > 0) {
          if ((durationSeconds - sDuration).abs() <= 4) {
            durationMatches = true;
          }
        }

        // STRICT REJECTION: If artist is known, we MUST match artist OR album!
        // Never map to a completely different artist with the same title.
        if (cleanArtist.isNotEmpty && cleanArtist != 'unknown artist') {
          if (!artistMatches && !albumMatches) {
            continue;
          }
        }

        var score = 0;
        if (artistMatches) score += 10;
        if (albumMatches) score += 5;
        if (durationMatches) score += 3;

        if (score > bestScore) {
          bestScore = score;
          bestMatch = s;
        }
      }

      return bestMatch;
    } catch (_) {
      return null;
    }
  }

  /// Fetches rich song metadata from `getSong.view` for a given track ID.
  ///
  /// Returns a map with normalized fields that can be used to populate a [Track]:
  /// `title`, `artist`, `album`, `durationMs`, `trackNumber`, `discNumber`,
  /// `bitrate`, `sampleRate`, `genres`, `mbzRecordingId`, `mbzArtistId`,
  /// `mbzAlbumId`, `suffix`, `hasCoverArt`, `albumId`, `artistId`.
  Future<Map<String, dynamic>?> getSongMetadata(
    RemoteServer server,
    String password,
    String trackId, {
    http.Client? client,
  }) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final params = _buildAuthParams(server.username, password);
      final cleanId = _cleanTrackId(trackId);
      params['id'] = cleanId;
      final uri = Uri.parse(
        '$baseUrl/rest/getSong.view',
      ).replace(queryParameters: params);
      final httpClient = client ?? http.Client();
      final shouldClose = client == null;
      try {
        final response = await httpClient
            .get(uri)
            .timeout(const Duration(seconds: 10));
        if (response.statusCode != 200) return null;

        final data = json.decode(response.body);
        final subResponse = data['subsonic-response'];
        if (subResponse == null || subResponse['status'] != 'ok') return null;

        final song = subResponse['song'] as Map<String, dynamic>?;
        if (song == null) return null;

        final initial = parseSongMetadata(song);
        final existingMb = (initial['mbzAlbumId'] as String?)?.trim();
        final albumId = (initial['albumId'] as String?)?.trim();
        if ((existingMb == null || existingMb.isEmpty) &&
            albumId != null &&
            albumId.isNotEmpty) {
          final albumMeta = await getAlbumMetadata(
            server,
            password,
            albumId,
            client: httpClient,
          );
          if (albumMeta != null &&
              (albumMeta.musicBrainzId != null || albumMeta.year != null)) {
            return parseSongMetadata(song, albumMetadata: albumMeta);
          }
        }
        return initial;
      } finally {
        if (shouldClose) httpClient.close();
      }
    } catch (error, stack) {
      if (!_isNetworkOrTimeoutError(error)) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'Subsonic getSongMetadata failed ($trackId)',
        );
      }
      return null;
    }
  }

  /// Scrobbles a track play to Subsonic / OpenSubsonic / Navidrome server (`scrobble.view`).
  ///
  /// Set [submission] to `true` (default) to register a completed play count increment on the server.
  Future<bool> scrobble(
    RemoteServer server,
    String password,
    String trackId, {
    bool submission = true,
  }) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final params = _buildAuthParams(server.username, password);
      final cleanId = _cleanTrackId(trackId);
      params['id'] = cleanId;
      params['submission'] = submission ? 'true' : 'false';
      final uri = Uri.parse(
        '$baseUrl/rest/scrobble.view',
      ).replace(queryParameters: params);
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final subResponse = data['subsonic-response'];
        return subResponse != null && subResponse['status'] == 'ok';
      }
      return false;
    } catch (error, stack) {
      if (!_isNetworkOrTimeoutError(error)) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'Subsonic scrobble failed ($trackId)',
        );
      }
      return false;
    }
  }

  /// Stars a track, album, or artist on Subsonic / OpenSubsonic / Navidrome server (`star.view`).
  Future<bool> star(
    RemoteServer server,
    String password, {
    String? trackId,
    String? id,
    String? albumId,
    String? artistId,
    http.Client? client,
  }) async {
    return _setStarred(
      server: server,
      password: password,
      endpoint: 'star.view',
      trackId: trackId ?? id,
      albumId: albumId,
      artistId: artistId,
      client: client,
    );
  }

  /// Removes a star from a track, album, or artist on Subsonic / OpenSubsonic / Navidrome server (`unstar.view`).
  Future<bool> unstar(
    RemoteServer server,
    String password, {
    String? trackId,
    String? id,
    String? albumId,
    String? artistId,
    http.Client? client,
  }) async {
    return _setStarred(
      server: server,
      password: password,
      endpoint: 'unstar.view',
      trackId: trackId ?? id,
      albumId: albumId,
      artistId: artistId,
      client: client,
    );
  }

  /// Fetches starred ID3 album IDs from a Subsonic / OpenSubsonic / Navidrome server (`getStarred2.view`).
  ///
  /// Returns `null` if the request fails so callers avoid overwriting local favorite state on error.
  Future<Set<String>?> getStarredAlbumIds(
    RemoteServer server,
    String password, {
    http.Client? client,
  }) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final params = _buildAuthParams(server.username, password);
      final uri = Uri.parse(
        '$baseUrl/rest/getStarred2.view',
      ).replace(queryParameters: params);
      final httpClient = client ?? http.Client();
      final shouldClose = client == null;
      try {
        final response = await httpClient
            .get(uri)
            .timeout(const Duration(seconds: 15));
        if (response.statusCode != 200) return null;

        final data = json.decode(response.body);
        final subResponse = data['subsonic-response'];
        if (subResponse == null || subResponse['status'] != 'ok') return null;

        final starred2 = subResponse['starred2'];
        if (starred2 is! Map) return <String>{};

        final rawAlbums = starred2['album'];
        final albumList = rawAlbums is List
            ? rawAlbums
            : (rawAlbums is Map ? [rawAlbums] : const []);

        final ids = <String>{};
        for (final item in albumList) {
          if (item is Map) {
            final id = item['id']?.toString().trim();
            if (id != null && id.isNotEmpty) {
              ids.add(id);
            }
          }
        }
        return ids;
      } finally {
        if (shouldClose) httpClient.close();
      }
    } catch (error, stack) {
      if (!_isNetworkOrTimeoutError(error)) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'Subsonic getStarredAlbumIds failed',
        );
      }
      return null;
    }
  }

  Future<bool> _setStarred({
    required RemoteServer server,
    required String password,
    required String endpoint,
    String? trackId,
    String? albumId,
    String? artistId,
    http.Client? client,
  }) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final params = _buildAuthParams(server.username, password);
      if (trackId != null && trackId.isNotEmpty) {
        params['id'] = _cleanTrackId(trackId);
      }
      if (albumId != null && albumId.isNotEmpty) {
        params['albumId'] = _cleanTrackId(albumId);
      }
      if (artistId != null && artistId.isNotEmpty) {
        params['artistId'] = _cleanTrackId(artistId);
      }
      final uri = Uri.parse(
        '$baseUrl/rest/$endpoint',
      ).replace(queryParameters: params);
      final httpClient = client ?? http.Client();
      final shouldClose = client == null;
      try {
        final response = await httpClient
            .get(uri)
            .timeout(const Duration(seconds: 10));

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final subResponse = data['subsonic-response'];
          final isOk = subResponse != null && subResponse['status'] == 'ok';
          if (!isOk) {
            final error = subResponse?['error'];
            debugPrint(
              'Subsonic $endpoint failed: status=${subResponse?['status']}, '
              'error=${error?['message']} (code=${error?['code']}) for URI: $uri',
            );
          }
          return isOk;
        } else {
          debugPrint(
            'Subsonic $endpoint failed: HTTP ${response.statusCode} (${response.reasonPhrase}) for URI: $uri',
          );
          return false;
        }
      } finally {
        if (shouldClose) httpClient.close();
      }
    } catch (error, stack) {
      debugPrint('Subsonic $endpoint exception: $error\n$stack');
      if (!_isNetworkOrTimeoutError(error)) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason:
              'Subsonic $endpoint failed (track: $trackId, album: $albumId, artist: $artistId)',
        );
      }
      return false;
    }
  }

  /// Builds a direct URL to the cover art image for a given ID.
  String buildCoverArtUrl(
    RemoteServer server,
    String password,
    String coverArtId,
  ) {
    final baseUrl = _normalizeUrl(server.host, server.port);
    final params = _buildAuthParams(server.username, password);
    params.remove(
      'f',
    ); // Remove f=json parameter so server returns raw image binary
    params['id'] = coverArtId;
    params['size'] = '512';
    return Uri.parse(
      '$baseUrl/rest/getCoverArt.view',
    ).replace(queryParameters: params).toString();
  }

  /// Fetches all artists and their cover art references in a single `getArtists.view` call.
  ///
  /// **Purpose**: Retrieves artist IDs, names, `coverArt` IDs, and `artistImageUrl` values
  /// in bulk so quick sync can populate artist pictures without N separate `getArtist.view` calls.
  ///
  /// **Inputs**:
  /// - [server]: Remote Subsonic/Navidrome server instance.
  /// - [password]: Plaintext server credential.
  ///
  /// **Outputs**: A list of artist records containing `id`, `name`, `coverArtId`, and `artistImageUrl`,
  /// or an empty list if unreachable or unsupported.
  ///
  /// **Side effects**: Performs one HTTP GET request to `getArtists.view` and decodes JSON in a background isolate.
  Future<
    List<({String id, String name, String? coverArtId, String? artistImageUrl})>
  >
  getAllArtistCoverArt(RemoteServer server, String password) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final params = _buildAuthParams(server.username, password);
      final uri = Uri.parse(
        '$baseUrl/rest/getArtists.view',
      ).replace(queryParameters: params);
      final response = await http.get(uri).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return const [];

      final body = response.body;
      final data = await Isolate.run(
        () => json.decode(body) as Map<String, dynamic>,
      );
      return parseArtistsCoverArtResponse(data);
    } catch (error, stack) {
      if (!_isNetworkOrTimeoutError(error)) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'Subsonic getAllArtistCoverArt failed for ${server.host}',
        );
      }
      return const [];
    }
  }

  /// Parses the decoded JSON response from `getArtists.view` into artist artwork entries.
  ///
  /// **Purpose**: Extracts artist `id`, `name`, `coverArt`, and `artistImageUrl` from Subsonic's
  /// indexed `artists` payload.
  ///
  /// **Inputs**:
  /// - [data]: Decoded JSON map returned by `getArtists.view`.
  ///
  /// **Outputs**: List of parsed artist artwork records.
  static List<
    ({String id, String name, String? coverArtId, String? artistImageUrl})
  >
  parseArtistsCoverArtResponse(Map<String, dynamic> data) {
    final subResponse = data['subsonic-response'];
    if (subResponse is! Map || subResponse['status'] != 'ok') {
      return const [];
    }
    final artistsObj = subResponse['artists'];
    if (artistsObj is! Map) return const [];

    final indexList = artistsObj['index'];
    if (indexList is! List) return const [];

    final results =
        <
          ({String id, String name, String? coverArtId, String? artistImageUrl})
        >[];
    for (final idx in indexList) {
      if (idx is! Map) continue;
      final artistList = idx['artist'];
      if (artistList is! List) continue;
      for (final artist in artistList) {
        if (artist is! Map) continue;
        final id = artist['id']?.toString().trim() ?? '';
        final name = artist['name']?.toString().trim() ?? '';
        if (name.isEmpty) continue;
        final coverArt = artist['coverArt']?.toString().trim();
        final artistImageUrl = artist['artistImageUrl']?.toString().trim();
        results.add((
          id: id,
          name: name,
          coverArtId: (coverArt != null && coverArt.isNotEmpty)
              ? coverArt
              : null,
          artistImageUrl: (artistImageUrl != null && artistImageUrl.isNotEmpty)
              ? artistImageUrl
              : null,
        ));
      }
    }
    return results;
  }

  /// Fetches artist info from `getArtist.view` for a given artist ID.
  /// Returns coverArt ID for the artist, or artistImageUrl if available.
  Future<String?> getArtistCoverArtId(
    RemoteServer server,
    String password,
    String artistId,
  ) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final params = _buildAuthParams(server.username, password);
      final cleanId = _cleanTrackId(artistId);
      params['id'] = cleanId;
      final uri = Uri.parse(
        '$baseUrl/rest/getArtist.view',
      ).replace(queryParameters: params);
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;

      final data = json.decode(response.body);
      final subResponse = data['subsonic-response'];
      if (subResponse == null || subResponse['status'] != 'ok') return null;

      final artist = subResponse['artist'] as Map<String, dynamic>?;
      if (artist == null) return null;

      final coverArt = artist['coverArt']?.toString();
      if (coverArt != null && coverArt.isNotEmpty) {
        return coverArt;
      }
      final artistImageUrl = artist['artistImageUrl']?.toString();
      if (artistImageUrl != null && artistImageUrl.isNotEmpty) {
        return artistImageUrl;
      }
      return null;
    } catch (error, stack) {
      if (!_isNetworkOrTimeoutError(error)) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'Subsonic getArtistCoverArtId failed ($artistId)',
        );
      }
      return null;
    }
  }

  /// Cleans up raw biography text received from external metadata providers (e.g. Last.fm/Deezer).
  ///
  /// **Purpose**: Strips HTML tags, unescapes entities, and removes trailing boilerplate license text.
  ///
  /// **Inputs**:
  /// - [rawBio]: Raw biography string, possibly containing HTML markup.
  ///
  /// **Outputs**: Cleaned plain text biography, or `null` if empty.
  static String? cleanBiography(String? rawBio) {
    if (rawBio == null) return null;
    var bio = rawBio.trim();
    if (bio.isEmpty) return null;

    // Replace line break and paragraph tags with newlines
    bio = bio.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
    bio = bio.replaceAll(RegExp(r'</p\s*>', caseSensitive: false), '\n\n');

    // Remove Last.fm "Read more on Last.fm" links
    bio = bio.replaceAll(
      RegExp(r'<a\s+[^>]*>Read more on Last\.fm</a>\.?', caseSensitive: false),
      '',
    );

    // Strip remaining HTML tags
    bio = bio.replaceAll(RegExp(r'<[^>]*>'), '');

    // Unescape common HTML entities
    bio = bio
        .replaceAll('&quot;', '"')
        .replaceAll('&apos;', "'")
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&ndash;', '–')
        .replaceAll('&mdash;', '—')
        .replaceAll('&amp;', '&');

    // Remove common Last.fm Creative Commons license footer
    bio = bio.replaceAll(
      RegExp(
        r'User-contributed text is available under the Creative Commons By-SA License[^\n]*\.',
        caseSensitive: false,
      ),
      '',
    );

    // Normalize multiple consecutive blank lines
    bio = bio.replaceAll(RegExp(r'\n{3,}'), '\n\n');

    bio = bio.trim();
    return bio.isEmpty ? null : bio;
  }

  /// Fetches artist info from `getArtistInfo2.view` (or falls back to `getArtistInfo.view`).
  ///
  /// **Purpose**: Retrieves extended artist metadata from Navidrome/Subsonic, including biography,
  /// external URLs, MusicBrainz ID, and artist images.
  ///
  /// **Inputs**:
  /// - [server]: Remote Subsonic server instance.
  /// - [password]: Plaintext server credential.
  /// - [artistId]: Unique Subsonic artist identifier.
  ///
  /// **Outputs**: A [SubsonicArtistInfo] instance if found, or `null` if unreachable/empty.
  ///
  /// **Side effects**: Performs HTTP GET request to the remote Subsonic server.
  Future<SubsonicArtistInfo?> getArtistInfo(
    RemoteServer server,
    String password,
    String artistId,
  ) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final params = _buildAuthParams(server.username, password);
      final cleanId = _cleanTrackId(artistId);
      params['id'] = cleanId;

      Map<String, dynamic>? subResponse;
      try {
        final uri = Uri.parse(
          '$baseUrl/rest/getArtistInfo2.view',
        ).replace(queryParameters: params);
        final response = await http
            .get(uri)
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          if (data is Map<String, dynamic>) {
            final res = data['subsonic-response'] as Map<String, dynamic>?;
            if (res != null && res['status'] == 'ok') {
              subResponse = res;
            }
          }
        }
      } catch (_) {
        // Fallback to getArtistInfo.view below
      }

      if (subResponse == null) {
        final uri = Uri.parse(
          '$baseUrl/rest/getArtistInfo.view',
        ).replace(queryParameters: params);
        final response = await http
            .get(uri)
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          if (data is Map<String, dynamic>) {
            final res = data['subsonic-response'] as Map<String, dynamic>?;
            if (res != null && res['status'] == 'ok') {
              subResponse = res;
            }
          }
        }
      }

      if (subResponse == null) return null;

      final info =
          (subResponse['artistInfo2'] ?? subResponse['artistInfo'])
              as Map<String, dynamic>?;
      if (info == null) return null;

      return SubsonicArtistInfo(
        biography: info['biography']?.toString(),
        musicBrainzId: info['musicBrainzId']?.toString(),
        lastFmUrl: info['lastFmUrl']?.toString(),
        smallImageUrl: info['smallImageUrl']?.toString(),
        mediumImageUrl: info['mediumImageUrl']?.toString(),
        largeImageUrl: info['largeImageUrl']?.toString(),
      );
    } catch (error, stack) {
      if (!_isNetworkOrTimeoutError(error)) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'Subsonic getArtistInfo failed ($artistId)',
        );
      }
      return null;
    }
  }

  /// Fetches all playlists available on [server] via `getPlaylists.view`.
  Future<List<RemotePlaylist>> getPlaylists(
    RemoteServer server,
    String password,
  ) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final params = _buildAuthParams(server.username, password);
      final uri = Uri.parse(
        '$baseUrl/rest/getPlaylists.view',
      ).replace(queryParameters: params);
      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final subResponse = data['subsonic-response'];
        if (subResponse != null && subResponse['status'] == 'failed') {
          final error = subResponse['error'];
          throw RemoteFailure(
            error?['message']?.toString() ?? 'Subsonic getPlaylists failed',
          );
        }
        final playlistsObj = subResponse?['playlists'];
        final playlistRaw = playlistsObj?['playlist'];
        final playlistList = playlistRaw is List
            ? playlistRaw
            : (playlistRaw is Map<String, dynamic> ? [playlistRaw] : const []);

        final result = <RemotePlaylist>[];
        for (final item in playlistList) {
          if (item is Map<String, dynamic>) {
            final id = item['id']?.toString() ?? '';
            final name = item['name']?.toString() ?? 'Unnamed Playlist';
            final comment = item['comment']?.toString();
            final songCount =
                int.tryParse(item['songCount']?.toString() ?? '') ?? 0;
            final duration =
                int.tryParse(item['duration']?.toString() ?? '') ?? 0;
            final coverArt = item['coverArt']?.toString();
            if (id.isNotEmpty) {
              result.add(
                RemotePlaylist(
                  id: id,
                  name: name,
                  comment: comment,
                  trackCount: songCount,
                  durationSec: duration,
                  coverArt: coverArt,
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
        reason: 'Subsonic getPlaylists failed',
      );
      rethrow;
    }
  }

  /// Fetches all tracks for [playlistId] via `getPlaylist.view`.
  Future<List<RemotePlaylistTrack>> getPlaylistTracks(
    RemoteServer server,
    String password,
    String playlistId,
  ) async {
    try {
      final baseUrl = _normalizeUrl(server.host, server.port);
      final params = _buildAuthParams(server.username, password);
      final cleanId = _cleanTrackId(playlistId);
      params['id'] = cleanId;
      final uri = Uri.parse(
        '$baseUrl/rest/getPlaylist.view',
      ).replace(queryParameters: params);
      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final subResponse = data['subsonic-response'];
        if (subResponse != null && subResponse['status'] == 'failed') {
          final error = subResponse['error'];
          throw RemoteFailure(
            error?['message']?.toString() ?? 'Subsonic getPlaylist failed',
          );
        }
        final playlistObj = subResponse?['playlist'];
        final entryRaw = playlistObj?['entry'];
        final entryList = entryRaw is List
            ? entryRaw
            : (entryRaw is Map<String, dynamic> ? [entryRaw] : const []);

        final result = <RemotePlaylistTrack>[];
        for (final song in entryList) {
          if (song is Map<String, dynamic>) {
            final childId = song['id']?.toString() ?? '';
            final suffix = song['suffix']?.toString() ?? '';
            final rawPath = song['path']?.toString() ?? '';
            final extFromRaw = p.extension(rawPath).replaceFirst('.', '');
            final ext = suffix.isNotEmpty
                ? suffix
                : (extFromRaw.isNotEmpty ? extFromRaw : 'mp3');
            final path = 'id:$childId.$ext';
            final title =
                song['title']?.toString() ??
                song['name']?.toString() ??
                'Unknown Track';
            final artist = song['artist']?.toString();
            final durationSec = song['duration'];
            final durationMs = durationSec != null
                ? ((durationSec is num
                              ? durationSec.toDouble()
                              : double.tryParse(durationSec.toString()) ?? 0) *
                          1000)
                      .round()
                : 0;
            final size = song['size'] != null
                ? int.tryParse(song['size'].toString())
                : null;
            final bitRate = song['bitRate'] is num
                ? (song['bitRate'] as num).toInt()
                : (song['bitRate'] != null
                      ? int.tryParse(song['bitRate'].toString())
                      : null);
            final sr = song['samplingRate'] ?? song['sampleRate'];
            final sampleRate = sr is num
                ? sr.toInt()
                : (sr != null ? int.tryParse(sr.toString()) : null);
            final bd = song['bitDepth'];
            final bitDepth = bd is num
                ? bd.toInt()
                : (bd != null ? int.tryParse(bd.toString()) : null);

            final entry = RemoteEntry(
              name: title,
              path: path,
              isDirectory: false,
              size: size,
              bitrate: bitRate,
              sampleRate: sampleRate,
              bitDepth: bitDepth,
              format: ext,
            );
            final metadata = parseSongMetadata(song);

            result.add(
              RemotePlaylistTrack(
                entry: entry,
                title: title,
                artist: artist,
                durationMs: durationMs,
                metadata: metadata,
              ),
            );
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
        reason: 'Subsonic getPlaylistTracks failed ($playlistId)',
      );
      rethrow;
    }
  }
}

/// Album-level metadata retrieved from Subsonic / OpenSubsonic `AlbumID3`
/// endpoints (`getAlbumList2.view` and `getAlbum.view`).
class SubsonicAlbumMetadata {
  /// Creates a Subsonic album metadata record.
  const SubsonicAlbumMetadata({
    required this.id,
    this.musicBrainzId,
    this.year,
  });

  /// Server-side album identifier matching `song['albumId']`.
  final String id;

  /// MusicBrainz Release ID when provided by the server.
  final String? musicBrainzId;

  /// Album release year when provided by the server.
  final int? year;
}

/// Artist information retrieved from Subsonic / OpenSubsonic `getArtistInfo2.view` / `getArtistInfo.view`.
class SubsonicArtistInfo {
  /// Creates a Subsonic artist info object.
  const SubsonicArtistInfo({
    this.biography,
    this.musicBrainzId,
    this.lastFmUrl,
    this.smallImageUrl,
    this.mediumImageUrl,
    this.largeImageUrl,
  });

  /// Biography text (from Last.fm or Deezer).
  final String? biography;

  /// MusicBrainz Artist ID (MBID).
  final String? musicBrainzId;

  /// External Last.fm URL.
  final String? lastFmUrl;

  /// Direct URL to small artist photo.
  final String? smallImageUrl;

  /// Direct URL to medium artist photo.
  final String? mediumImageUrl;

  /// Direct URL to large artist photo.
  final String? largeImageUrl;
}
