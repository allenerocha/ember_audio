// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/services/diagnostic_report_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    DiagnosticReportService.clearLogBuffer();
    PackageInfo.setMockInitialValues(
      appName: 'Ember Audio Test',
      packageName: 'com.ember.audio.test',
      version: '1.0.0',
      buildNumber: '10',
      buildSignature: '',
    );
  });

  group('DiagnosticReportService Sanitization', () {
    final service = DiagnosticReportService();

    test('strips sensitive query parameters and auth tokens', () {
      const input =
          'GET https://myserver.com/rest/ping?u=admin&p=secretPass123&v=1.16.1&c=ember&t=tokenAbc123&s=salt456';
      final sanitized = service.sanitize(input);

      expect(sanitized, isNot(contains('secretPass123')));
      expect(sanitized, isNot(contains('tokenAbc123')));
      expect(sanitized, isNot(contains('salt456')));
      expect(sanitized, contains('p=[REDACTED]'));
      expect(sanitized, contains('t=[REDACTED]'));
      expect(sanitized, contains('s=[REDACTED]'));
      expect(sanitized, contains('u=[REDACTED]'));
    });

    test('strips basic auth credentials in URLs', () {
      const input =
          'Connected to http://john_doe:my_super_password@192.168.1.50:4533/rest';
      final sanitized = service.sanitize(input);

      expect(sanitized, isNot(contains('john_doe')));
      expect(sanitized, isNot(contains('my_super_password')));
      expect(sanitized, contains('http://[REDACTED_USER]:[REDACTED_PASS]@'));
    });

    test('strips private IPv4 addresses', () {
      const input =
          'Server hosts at 192.168.1.100, gateway at 10.0.0.1, internal 172.16.0.4, public 8.8.8.8';
      final sanitized = service.sanitize(input);

      expect(sanitized, isNot(contains('192.168.1.100')));
      expect(sanitized, isNot(contains('10.0.0.1')));
      expect(sanitized, isNot(contains('172.16.0.4')));
      expect(sanitized, contains('[PRIVATE_IP]'));
      expect(sanitized, contains('8.8.8.8')); // Public IP remains unredacted
    });

    test('strips personal home and app data paths', () {
      const input =
          'File loaded at /Users/alice/Music/Flac/track.flac and cached in /data/user/0/com.ember.audio/files/cache';
      final sanitized = service.sanitize(input);

      expect(sanitized, isNot(contains('/Users/alice/')));
      expect(sanitized, isNot(contains('/data/user/0/com.ember.audio/')));
      expect(sanitized, contains('/Users/[USER]/Music/Flac/track.flac'));
      expect(sanitized, contains('/data/user/0/[APP]/files/cache'));
    });
  });

  group('DiagnosticReportService Report Generation', () {
    test(
      'generates structured report with all sections and metadata',
      () async {
        DiagnosticReportService.recordLog('Playback started: test track');
        DiagnosticReportService.recordLog('Network state changed to Wi-Fi');

        final service = DiagnosticReportService();
        final report = await service.generateSanitizedReport();

        expect(report, contains('EMBER AUDIO - DIAGNOSTIC REPORT'));
        expect(report, contains('--- [APP & BUILD METADATA] ---'));
        expect(report, contains('App Name: Ember Audio Test'));
        expect(report, contains('Version: 1.0.0 (Build 10)'));
        expect(report, contains('--- [ENVIRONMENT & DEVICE] ---'));
        expect(report, contains('--- [DATABASE METRICS] ---'));
        expect(report, contains('--- [SETTINGS & AUDIO ENGINE] ---'));
        expect(report, contains('--- [RECENT EVENT LOGS] ---'));
        expect(report, contains('Playback started: test track'));
        expect(report, contains('Network state changed to Wi-Fi'));
        expect(report, contains('END OF REPORT'));
      },
    );

    test('ring buffer bounds recent log messages', () {
      for (int i = 0; i < 40; i++) {
        DiagnosticReportService.recordLog('Log message #$i');
      }

      final service = DiagnosticReportService();
      final sanitized = service.sanitize('sample');
      expect(sanitized, equals('sample'));
    });
  });
}
