// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Service responsible for tracking network connectivity status.
class ConnectivityService {
  factory ConnectivityService() => _instance;
  ConnectivityService._internal() {
    _init();
  }

  static final ConnectivityService _instance = ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  final StreamController<bool> _offlineController =
      StreamController<bool>.broadcast();
  bool _isOffline = false;
  bool _isWifi = false;

  /// Returns true if the device is currently offline (no Wi-Fi/mobile network).
  bool get isOffline => _isOffline;

  /// Returns true if the device is currently online.
  bool get isOnline => !_isOffline;

  /// Returns true if the device is currently connected via Wi-Fi or Ethernet.
  bool get isWifi => _isWifi;

  /// Stream of offline state changes (emits true when entering offline mode).
  Stream<bool> get onConnectivityChanged => _offlineController.stream;

  void _init() {
    _connectivity.checkConnectivity().then(_updateStatus);
    _connectivity.onConnectivityChanged.listen(_updateStatus);
  }

  void _updateStatus(List<ConnectivityResult> results) {
    final offline =
        results.isEmpty || results.every((r) => r == ConnectivityResult.none);
    _isWifi =
        results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet);
    if (_isOffline != offline) {
      _isOffline = offline;
      _offlineController.add(_isOffline);
    }
  }

  /// Manually checks current connectivity state.
  Future<bool> checkOffline() async {
    final results = await _connectivity.checkConnectivity();
    _isOffline =
        results.isEmpty || results.every((r) => r == ConnectivityResult.none);
    _isWifi =
        results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet);
    return _isOffline;
  }

  /// Checks if device is currently connected via Wi-Fi or Ethernet.
  Future<bool> isWifiConnection() async {
    final results = await _connectivity.checkConnectivity();
    _isWifi =
        results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet);
    return _isWifi;
  }
}
