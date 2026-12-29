// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Service responsible for collecting, sanitizing, and exporting diagnostic reports.
///
/// Strips personal paths, passwords, auth tokens, and private network IPs.
class DiagnosticReportService {
  DiagnosticReportService({
    AppDatabase? database,
    SettingsRepository? settingsRepository,
  }) : _database =
           database ??
           (getIt.isRegistered<AppDatabase>() ? getIt<AppDatabase>() : null),
       _settingsRepository =
           settingsRepository ??
           (getIt.isRegistered<SettingsRepository>()
               ? getIt<SettingsRepository>()
               : null);

  final AppDatabase? _database;
  final SettingsRepository? _settingsRepository;

  static final List<String> _errorBuffer = <String>[];
  static const int _maxBufferSize = 30;

  /// Appends a non-fatal event, log, or breadcrumb to the circular in-memory buffer.
  static void recordLog(String message) {
    final timestamp = DateTime.now().toUtc().toIso8601String();
    if (_errorBuffer.length >= _maxBufferSize) {
      _errorBuffer.removeAt(0);
    }
    _errorBuffer.add('[$timestamp] $message');
  }

  /// Clears the recorded log buffer (e.g. for testing).
  static void clearLogBuffer() {
    _errorBuffer.clear();
  }

  /// Sanitizes text by stripping tokens, passwords, private IPs, and personal home paths.
  String sanitize(String raw) {
    var text = raw;

    // 1. Scrub credentials and tokens from query parameters and headers
    text = text.replaceAllMapped(
      RegExp(
        r'([?&]|\b)(password|passwd|token|u|p|s|t|auth|secret|key|access_token|refresh_token)=([^& \n\r\t]+)',
        caseSensitive: false,
      ),
      (m) => '${m[1]}${m[2]}=[REDACTED]',
    );

    // 2. Scrub Basic Auth credentials in URLs (e.g. https://user:pass@host)
    text = text.replaceAllMapped(
      RegExp(r'(https?://)([^:@\s]+):([^@\s]+)@', caseSensitive: false),
      (m) => '${m[1]}[REDACTED_USER]:[REDACTED_PASS]@',
    );

    // 3. Scrub private IP addresses (IPv4: 10.x.x.x, 192.168.x.x, 172.16-31.x.x)
    text = text.replaceAll(
      RegExp(
        r'\b(192\.168\.\d{1,3}\.\d{1,3}|10\.\d{1,3}\.\d{1,3}\.\d{1,3}|172\.(1[6-9]|2\d|3[0-1])\.\d{1,3}\.\d{1,3})\b',
      ),
      '[PRIVATE_IP]',
    );

    // 4. Scrub user directories (macOS / Linux / iOS / Android)
    text = text.replaceAllMapped(
      RegExp(r'/(Users|home)/[^/\s]+'),
      (m) => '/${m[1]}/[USER]',
    );
    text = text.replaceAll(
      RegExp(r'/data/user/\d+/[^/\s]+'),
      '/data/user/0/[APP]',
    );
    text = text.replaceAll(
      RegExp(r'/private/var/mobile/Containers/Data/Application/[^/\s]+'),
      '[APP_CONTAINER]',
    );

    return text;
  }

  /// Collects and aggregates system, database, and audio state into a sanitized report.
  Future<String> generateSanitizedReport({BuildContext? context}) async {
    final buffer = StringBuffer();
    final nowUtc = DateTime.now().toUtc().toIso8601String();

    buffer.writeln('========================================');
    buffer.writeln('EMBER AUDIO - DIAGNOSTIC REPORT');
    buffer.writeln('Generated at (UTC): $nowUtc');
    buffer.writeln('========================================\n');

    // Section 1: App & Build Metadata
    buffer.writeln('--- [APP & BUILD METADATA] ---');
    try {
      final info = await PackageInfo.fromPlatform();
      buffer.writeln('App Name: ${info.appName}');
      buffer.writeln('Package: ${info.packageName}');
      buffer.writeln('Version: ${info.version} (Build ${info.buildNumber})');
    } catch (_) {
      buffer.writeln('App Version: Unavailable');
    }
    final mode = kReleaseMode
        ? 'Release'
        : (kProfileMode ? 'Profile' : 'Debug');
    buffer.writeln('Build Mode: $mode');
    buffer.writeln('Target Platform: ${defaultTargetPlatform.name}');
    buffer.writeln();

    // Section 2: Environment & Device Details
    buffer.writeln('--- [ENVIRONMENT & DEVICE] ---');
    try {
      buffer.writeln(
        'OS: ${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
      );
    } catch (_) {
      buffer.writeln('OS: Unknown');
    }
    final locale = PlatformDispatcher.instance.locale.toLanguageTag();
    buffer.writeln('Device Locale: $locale');
    if (context != null && context.mounted) {
      final mq = MediaQuery.maybeOf(context);
      if (mq != null) {
        buffer.writeln(
          'Screen Size: ${mq.size.width.toInt()}x${mq.size.height.toInt()}',
        );
        buffer.writeln('Device Pixel Ratio: ${mq.devicePixelRatio}');
        buffer.writeln(
          'Text Scale Factor: ${mq.textScaler.scale(1.0).toStringAsFixed(2)}',
        );
      }
    }
    buffer.writeln();

    // Section 3: Database & Local Storage Metrics
    buffer.writeln('--- [DATABASE METRICS] ---');
    if (_database != null) {
      buffer.writeln('Schema Version: ${_database.schemaVersion}');
      try {
        final counts = await _getDatabaseRecordCounts();
        counts.forEach((key, count) {
          buffer.writeln('$key: $count');
        });
      } catch (e) {
        buffer.writeln('Record counts query: Error (${e.runtimeType})');
      }
    } else {
      buffer.writeln('Database: Not registered or unavailable');
    }
    buffer.writeln();

    // Section 4: Settings & Audio Configuration
    buffer.writeln('--- [SETTINGS & AUDIO ENGINE] ---');
    if (_settingsRepository != null) {
      try {
        final result = await _settingsRepository.getSettings();
        final settings = result.dataOrNull;
        if (settings != null) {
          buffer.writeln('Theme Preference: ${settings.themePreference.name}');
          buffer.writeln('Theme Scheme: ${settings.themeScheme.name}');
          buffer.writeln('Orientation Lock: ${settings.orientationLock.name}');
          buffer.writeln('Normalize Volume: ${settings.normalizeVolume}');
          buffer.writeln(
            'Normalization Level: ${settings.normalizationLevel.name}',
          );
          buffer.writeln('Equalizer Enabled: ${settings.equalizerEnabled}');
          buffer.writeln('Equalizer Preset: ${settings.equalizerPreset}');
          buffer.writeln(
            'Offline Only When No Wi-Fi: ${settings.isOfflineOnlyActive}',
          );
          buffer.writeln(
            'Offline Only Duration: ${settings.offlineOnlyDuration.name}',
          );
          buffer.writeln('Scrobble Last.fm: ${settings.lastFmEnabled}');
          buffer.writeln(
            'Scrobble ListenBrainz: ${settings.listenBrainzEnabled}',
          );
          buffer.writeln('Crashlytics Opt-In: ${settings.crashlyticsEnabled}');
        } else {
          buffer.writeln('Settings: Could not retrieve');
        }
      } catch (_) {
        buffer.writeln('Settings: Unavailable');
      }
    } else {
      buffer.writeln('Settings Repository: Not registered');
    }
    buffer.writeln();

    // Section 5: Recent Non-Fatal Logs Buffer
    buffer.writeln('--- [RECENT EVENT LOGS] ---');
    if (_errorBuffer.isEmpty) {
      buffer.writeln('No recent non-fatal errors or events recorded.');
    } else {
      for (final entry in _errorBuffer) {
        buffer.writeln(sanitize(entry));
      }
    }
    buffer.writeln('\n========================================');
    buffer.writeln('END OF REPORT');
    buffer.writeln('========================================');

    return sanitize(buffer.toString());
  }

  /// Exports the sanitized report to a temporary text file and opens the system share sheet.
  Future<void> shareReport({BuildContext? context}) async {
    final report = await generateSanitizedReport(context: context);
    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final file = File(
      p.join(tempDir.path, 'ember_diagnostic_report_$timestamp.txt'),
    );
    await file.writeAsString(report);

    Rect? shareOrigin;
    if (context != null && context.mounted) {
      final box = context.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        shareOrigin = box.localToGlobal(Offset.zero) & box.size;
      }
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(
            file.path,
            mimeType: 'text/plain',
            name: 'ember_diagnostic_report.txt',
          ),
        ],
        subject: 'Ember Audio Diagnostic Report',
        sharePositionOrigin: shareOrigin,
      ),
    );
  }

  Future<Map<String, int>> _getDatabaseRecordCounts() async {
    if (_database == null) return const {};
    final counts = <String, int>{};
    final tables = [
      'tracks',
      'albums',
      'artists',
      'playlists',
      'rss_feeds',
      'remote_servers',
      'pending_scrobbles',
    ];

    for (final table in tables) {
      try {
        final row = await _database
            .customSelect('SELECT count(*) as c FROM $table;')
            .getSingle();
        counts[table] = row.read<int>('c');
      } catch (_) {
        // Table may not exist in current schema or is inaccessible.
      }
    }
    return counts;
  }
}
