// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/services/diagnostic_report_service.dart';
import 'package:ember_audio/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

class _PendingNonFatal {
  const _PendingNonFatal({
    required this.error,
    required this.stackTrace,
    required this.reason,
    required this.information,
    required this.timestampUtc,
  });

  final Object error;
  final StackTrace? stackTrace;
  final String? reason;
  final List<Object> information;
  final String timestampUtc;
}

/// Service managing Firebase Crashlytics collection, breadcrumbs, and error reporting.
@lazySingleton
class CrashlyticsService {
  static const int _maxPendingLogs = 100;
  static const int _maxPendingNonFatals = 30;

  static final List<String> _pendingLogs = <String>[];
  static final Map<String, Object> _pendingCustomKeys = <String, Object>{};
  static final List<_PendingNonFatal> _pendingNonFatals = <_PendingNonFatal>[];

  bool _initialized = false;

  /// Whether Crashlytics is supported and initialized on the current platform.
  bool get isInitialized => _initialized;

  /// Returns `true` when [CrashlyticsService] is registered and initialized.
  static bool get isReady {
    try {
      return getIt.isRegistered<CrashlyticsService>() &&
          getIt<CrashlyticsService>().isInitialized;
    } catch (_) {
      return false;
    }
  }

  /// Safely reads the current Flutter [AppLifecycleState] name without throwing
  /// when bindings are not yet initialized.
  static String currentLifecycleState() {
    try {
      return WidgetsBinding.instance.lifecycleState?.name ?? 'null';
    } catch (_) {
      return 'unavailable';
    }
  }

  /// Formats an error with extra structured detail for [PlatformException]s
  /// (such as iOS Keychain OSStatus error codes) without exposing secrets.
  static String describeError(Object error) {
    if (error is PlatformException) {
      return 'PlatformException(code=${error.code}, '
          'message=${error.message}, details=${error.details})';
    }
    return '${error.runtimeType}: $error';
  }

  /// Initializes Firebase and Crashlytics according to user opt-in status.
  ///
  /// **Purpose**: Configures Firebase Crashlytics, registers global error
  /// handlers, and flushes any cold-boot breadcrumbs, custom keys, or
  /// non-fatal errors recorded before initialization completed.
  ///
  /// **Inputs**:
  /// - [crashlyticsEnabled]: Whether the user opted in to crash reporting.
  /// - [crashlyticsPrompted]: Whether the user has been prompted for opt-in.
  ///
  /// **Outputs**: Completes when Crashlytics initialization finishes.
  ///
  /// **Side effects**: Initializes Firebase if needed, sets Crashlytics
  /// collection state, installs `FlutterError.onError` and
  /// `PlatformDispatcher.instance.onError`, and flushes buffered startup logs.
  Future<void> initialize({
    required bool crashlyticsEnabled,
    required bool crashlyticsPrompted,
  }) async {
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }

      _initialized = true;
      final isEnabled = crashlyticsPrompted && crashlyticsEnabled;

      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
        isEnabled,
      );

      final originalFlutterOnError = FlutterError.onError;
      FlutterError.onError = (errorDetails) {
        FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
        originalFlutterOnError?.call(errorDetails);
      };

      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };

      await _flushPendingDiagnostics(isEnabled: isEnabled);
    } catch (error) {
      // Firebase or Crashlytics is unavailable or unconfigured on this platform.
      _initialized = false;
    }
  }

  Future<void> _flushPendingDiagnostics({required bool isEnabled}) async {
    final queuedLogs = List<String>.from(_pendingLogs);
    final queuedKeys = Map<String, Object>.from(_pendingCustomKeys);
    final queuedNonFatals = List<_PendingNonFatal>.from(_pendingNonFatals);
    _pendingLogs.clear();
    _pendingCustomKeys.clear();
    _pendingNonFatals.clear();

    try {
      final crashlytics = FirebaseCrashlytics.instance;
      for (final entry in queuedKeys.entries) {
        await crashlytics.setCustomKey(entry.key, entry.value);
      }
      for (final entry in queuedLogs) {
        await crashlytics.log(entry);
      }
      await crashlytics.log(
        '[Crashlytics] Initialized (collectionEnabled=$isEnabled, '
        'flushedLogs=${queuedLogs.length}, flushedKeys=${queuedKeys.length}, '
        'flushedNonFatals=${queuedNonFatals.length}, '
        'lifecycle=${currentLifecycleState()})',
      );
      for (final item in queuedNonFatals) {
        await crashlytics.recordError(
          item.error,
          item.stackTrace,
          reason: item.reason,
          information: [
            ...item.information,
            'recordedBeforeCrashlyticsInit=true',
            'recordedAtUtc=${item.timestampUtc}',
          ],
          fatal: false,
        );
      }
    } catch (_) {}
  }

  /// Updates whether Crashlytics collects crash reports dynamically.
  Future<void> setCollectionEnabled(bool enabled) async {
    if (!_initialized) return;
    try {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
        enabled,
      );
    } catch (_) {}
  }

  /// Records a diagnostic breadcrumb to console, local diagnostic buffer,
  /// and Firebase Crashlytics (buffering until initialized on cold boot).
  ///
  /// **Purpose**: Preserves chronological diagnostic logs leading up to
  /// non-fatal errors and crashes in release builds.
  ///
  /// **Inputs**:
  /// - [message]: Sanitized diagnostic message (must never contain secrets).
  ///
  /// **Side effects**: Prints to debug console, appends to
  /// [DiagnosticReportService], and writes to Crashlytics log buffer (or
  /// queues for flush once initialized).
  static void log(String message) {
    debugPrint(message);
    DiagnosticReportService.recordLog(message);
    try {
      if (isReady) {
        unawaited(FirebaseCrashlytics.instance.log(message));
        return;
      }
    } catch (_) {}

    final timestamp = DateTime.now().toUtc().toIso8601String();
    if (_pendingLogs.length >= _maxPendingLogs) {
      _pendingLogs.removeAt(0);
    }
    _pendingLogs.add('[$timestamp] $message');
  }

  /// Attaches a custom key-value attribute to Firebase Crashlytics reports
  /// (buffering until initialized on cold boot).
  ///
  /// **Inputs**:
  /// - [key]: Crashlytics custom key identifier.
  /// - [value]: Primitive value (`String`, `int`, `double`, `bool`); must never
  ///   contain sensitive credentials.
  static void setCustomKey(String key, Object value) {
    try {
      if (isReady) {
        unawaited(FirebaseCrashlytics.instance.setCustomKey(key, value));
        return;
      }
    } catch (_) {}

    _pendingCustomKeys[key] = value;
  }

  /// Safely records a caught non-fatal exception to Crashlytics if initialized,
  /// or buffers it for flush once initialization finishes on cold boot.
  ///
  /// **Inputs**:
  /// - [error]: Error or exception instance.
  /// - [stackTrace]: Associated stack trace, if available.
  /// - [reason]: Human-readable context describing the failing operation.
  /// - [information]: Optional list of extra sanitized diagnostic key-value lines.
  static void recordNonFatal(
    Object error,
    StackTrace? stackTrace, {
    String? reason,
    Iterable<Object> information = const [],
  }) {
    final infoList = information.toList(growable: false);
    DiagnosticReportService.recordLog(
      'Non-fatal exception: ${describeError(error)}'
      '${reason != null ? ' ($reason)' : ''}'
      '${infoList.isNotEmpty ? ' | ${infoList.join(', ')}' : ''}',
    );
    try {
      if (isReady) {
        unawaited(
          FirebaseCrashlytics.instance.recordError(
            error,
            stackTrace,
            reason: reason,
            information: infoList,
            fatal: false,
          ),
        );
        return;
      }
    } catch (_) {}

    if (_pendingNonFatals.length >= _maxPendingNonFatals) {
      _pendingNonFatals.removeAt(0);
    }
    _pendingNonFatals.add(
      _PendingNonFatal(
        error: error,
        stackTrace: stackTrace,
        reason: reason,
        information: infoList,
        timestampUtc: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  /// Clears cold-boot pending buffers (for unit tests only).
  @visibleForTesting
  static void resetPendingBuffers() {
    _pendingLogs.clear();
    _pendingCustomKeys.clear();
    _pendingNonFatals.clear();
  }

  /// Exposes buffered log count prior to initialization (for unit tests only).
  @visibleForTesting
  static List<String> get pendingLogsForTesting =>
      List<String>.unmodifiable(_pendingLogs);

  /// Exposes buffered non-fatal count prior to initialization (for unit tests only).
  @visibleForTesting
  static int get pendingNonFatalCountForTesting => _pendingNonFatals.length;
}
