// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

// ignore_for_file: experimental_member_use

import 'dart:async';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:ember_audio/features/player/domain/entities/audio_route_info.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:rxdart/rxdart.dart';

/// Service managing audio route monitoring and system wireless output selector dialogs.
class AudioRoutingService {
  /// Creates the audio routing service.
  AudioRoutingService({AudioSession? audioSession, MethodChannel? channel})
    : _audioSessionInstance = audioSession,
      _channel =
          channel ?? const MethodChannel('com.emberaudio.ember/audio_routing') {
    _initRouteMonitoring();
  }

  final AudioSession? _audioSessionInstance;
  final MethodChannel _channel;
  final BehaviorSubject<AudioRouteInfo> _currentRouteSubject =
      BehaviorSubject<AudioRouteInfo>.seeded(AudioRouteInfo.defaultSpeaker);
  final PublishSubject<void> _deviceDisconnectedSubject =
      PublishSubject<void>();

  StreamSubscription<Set<AudioDevice>>? _devicesSubscription;

  /// Observable stream of current audio route.
  Stream<AudioRouteInfo> get currentRouteStream =>
      _currentRouteSubject.stream.distinct();

  /// Observable stream notifying when an external audio device (Bluetooth, headphones,
  /// AirPlay, CarPlay) disconnects and output falls back to the built-in speaker.
  Stream<void> get deviceDisconnectedStream =>
      _deviceDisconnectedSubject.stream;

  /// Current audio route snapshot.
  AudioRouteInfo get currentRoute => _currentRouteSubject.value;

  Future<void> _initRouteMonitoring() async {
    _channel.setMethodCallHandler(_handleNativeMethodCall);

    try {
      final session = _audioSessionInstance ?? await AudioSession.instance;

      // Listen for connected device changes
      _devicesSubscription = session.devicesStream.listen((devices) {
        _updateRouteFromDevices(devices);
      });

      if (!kIsWeb && (Platform.isIOS || Platform.isMacOS)) {
        final synced = await _syncNativeRoute();
        if (!synced && !_currentRouteSubject.isClosed) {
          final initialDevices = await session.getDevices();
          _updateRouteFromDevices(initialDevices);
        }
      } else {
        final initialDevices = await session.getDevices();
        _updateRouteFromDevices(initialDevices);
      }
    } catch (e) {
      debugPrint(
        '[AudioRoutingService] Error initializing route monitoring: $e',
      );
    }
  }

  Future<dynamic> _handleNativeMethodCall(MethodCall call) async {
    if (call.method == 'onRouteChanged') {
      if (call.arguments is Map) {
        final map = Map<String, dynamic>.from(call.arguments as Map);
        _updateRouteFromNative(map);
      }
    }
  }

  Future<bool> _syncNativeRoute() async {
    try {
      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'getCurrentRoute',
      );
      if (result != null) {
        _updateRouteFromNative(Map<String, dynamic>.from(result));
        return true;
      }
    } catch (e) {
      debugPrint('[AudioRoutingService] Native route query unavailable: $e');
    }
    return false;
  }

  void _updateRouteFromNative(Map<String, dynamic> data) {
    if (_currentRouteSubject.isClosed) return;

    final name = data['name'] as String? ?? 'Speaker';
    final typeStr = data['type'] as String? ?? 'speaker';
    final isWireless = data['isWireless'] as bool? ?? false;
    final isOldDeviceUnavailable =
        data['oldDeviceUnavailable'] as bool? ?? false;

    final type = _parseAudioRouteType(typeStr);
    final route = AudioRouteInfo(
      name: name,
      type: type,
      isWireless: isWireless,
    );

    final previousRoute = _currentRouteSubject.value;
    final isExternalDisconnect =
        isOldDeviceUnavailable ||
        ((previousRoute.isWireless ||
                previousRoute.type == AudioRouteType.bluetooth ||
                previousRoute.type == AudioRouteType.wired ||
                previousRoute.type == AudioRouteType.airPlay ||
                previousRoute.type == AudioRouteType.carPlay) &&
            type == AudioRouteType.speaker);

    if (isExternalDisconnect && !_deviceDisconnectedSubject.isClosed) {
      _deviceDisconnectedSubject.add(null);
    }

    _currentRouteSubject.add(route);
  }

  AudioRouteType _parseAudioRouteType(String typeStr) {
    switch (typeStr) {
      case 'airPlay':
        return AudioRouteType.airPlay;
      case 'carPlay':
        return AudioRouteType.carPlay;
      case 'bluetooth':
        return AudioRouteType.bluetooth;
      case 'wired':
        return AudioRouteType.wired;
      case 'cast':
        return AudioRouteType.cast;
      case 'speaker':
        return AudioRouteType.speaker;
      default:
        return AudioRouteType.other;
    }
  }

  /// Refreshes the active audio route by querying native platform channel or audio session.
  Future<void> refreshRoute() async {
    if (!kIsWeb && (Platform.isIOS || Platform.isMacOS)) {
      final synced = await _syncNativeRoute();
      if (synced) return;
    }

    try {
      final session = _audioSessionInstance ?? await AudioSession.instance;
      final devices = await session.getDevices();
      _updateRouteFromDevices(devices);
    } catch (e) {
      debugPrint('[AudioRoutingService] Failed to refresh route: $e');
    }
  }

  void _updateRouteFromDevices(Set<AudioDevice> devices) {
    if (_currentRouteSubject.isClosed) return;

    if (devices.isEmpty) {
      final previousRoute = _currentRouteSubject.value;
      final isExternalDisconnect =
          previousRoute.isWireless ||
          previousRoute.type == AudioRouteType.bluetooth ||
          previousRoute.type == AudioRouteType.wired ||
          previousRoute.type == AudioRouteType.airPlay ||
          previousRoute.type == AudioRouteType.carPlay;
      if (isExternalDisconnect && !_deviceDisconnectedSubject.isClosed) {
        _deviceDisconnectedSubject.add(null);
      }
      _currentRouteSubject.add(AudioRouteInfo.defaultSpeaker);
      return;
    }

    // Determine highest-priority active output device:
    // AirPlay > CarPlay > Bluetooth > Wired > Speaker
    AudioDevice? selectedDevice;

    for (final device in devices) {
      if (device.type == AudioDeviceType.airPlay) {
        selectedDevice = device;
        break;
      }
    }

    if (selectedDevice == null) {
      for (final device in devices) {
        if (device.type == AudioDeviceType.carAudio) {
          selectedDevice = device;
          break;
        }
      }
    }

    if (selectedDevice == null) {
      for (final device in devices) {
        if (device.type == AudioDeviceType.bluetoothA2dp ||
            device.type == AudioDeviceType.bluetoothLe ||
            device.type == AudioDeviceType.bluetoothSco ||
            device.type == AudioDeviceType.hearingAid) {
          selectedDevice = device;
          break;
        }
      }
    }

    if (selectedDevice == null) {
      for (final device in devices) {
        if (device.type == AudioDeviceType.wiredHeadphones ||
            device.type == AudioDeviceType.wiredHeadset ||
            device.type == AudioDeviceType.auxLine ||
            device.type == AudioDeviceType.lineAnalog ||
            device.type == AudioDeviceType.lineDigital ||
            device.type == AudioDeviceType.usbAudio ||
            device.type == AudioDeviceType.hdmi ||
            device.type == AudioDeviceType.hdmiArc) {
          selectedDevice = device;
          break;
        }
      }
    }

    final previousRoute = _currentRouteSubject.value;
    final AudioRouteInfo route;
    if (selectedDevice != null) {
      route = _mapAudioDeviceToRoute(selectedDevice);
    } else {
      route = AudioRouteInfo.defaultSpeaker;
    }

    final isExternalDisconnect =
        (previousRoute.isWireless ||
            previousRoute.type == AudioRouteType.bluetooth ||
            previousRoute.type == AudioRouteType.wired ||
            previousRoute.type == AudioRouteType.airPlay ||
            previousRoute.type == AudioRouteType.carPlay) &&
        route.type == AudioRouteType.speaker;

    if (isExternalDisconnect && !_deviceDisconnectedSubject.isClosed) {
      _deviceDisconnectedSubject.add(null);
    }

    _currentRouteSubject.add(route);
  }

  AudioRouteInfo _mapAudioDeviceToRoute(AudioDevice device) {
    switch (device.type) {
      case AudioDeviceType.airPlay:
        return AudioRouteInfo(
          name: device.name.isNotEmpty ? device.name : 'AirPlay',
          type: AudioRouteType.airPlay,
          isWireless: true,
        );
      case AudioDeviceType.carAudio:
        return AudioRouteInfo(
          name: device.name.isNotEmpty ? device.name : 'CarPlay',
          type: AudioRouteType.carPlay,
          isWireless: true,
        );
      case AudioDeviceType.bluetoothA2dp:
      case AudioDeviceType.bluetoothLe:
      case AudioDeviceType.bluetoothSco:
      case AudioDeviceType.hearingAid:
        return AudioRouteInfo(
          name: device.name.isNotEmpty ? device.name : 'Bluetooth',
          type: AudioRouteType.bluetooth,
          isWireless: true,
        );
      case AudioDeviceType.wiredHeadphones:
      case AudioDeviceType.wiredHeadset:
      case AudioDeviceType.auxLine:
      case AudioDeviceType.lineAnalog:
      case AudioDeviceType.lineDigital:
      case AudioDeviceType.usbAudio:
      case AudioDeviceType.hdmi:
      case AudioDeviceType.hdmiArc:
        return AudioRouteInfo(
          name: device.name.isNotEmpty ? device.name : 'Headphones',
          type: AudioRouteType.wired,
          isWireless: false,
        );
      case AudioDeviceType.builtInSpeaker:
      case AudioDeviceType.builtInSpeakerSafe:
      case AudioDeviceType.builtInEarpiece:
        return AudioRouteInfo(
          name: device.name.isNotEmpty ? device.name : 'Speaker',
          type: AudioRouteType.speaker,
          isWireless: false,
        );
      default:
        return AudioRouteInfo(
          name: device.name.isNotEmpty ? device.name : 'Audio Output',
          type: AudioRouteType.other,
          isWireless: false,
        );
    }
  }

  /// Triggers the native platform audio route picker:
  /// - On iOS: AirPlay route picker sheet (AVRoutePickerView)
  /// - On Android: System Media Output Switcher / Sound Settings
  Future<bool> showRoutePicker() async {
    try {
      if (kIsWeb) return false;
      if (Platform.isIOS || Platform.isAndroid || Platform.isMacOS) {
        final result = await _channel.invokeMethod<bool>('showRoutePicker');
        if (!kIsWeb && (Platform.isIOS || Platform.isMacOS)) {
          unawaited(
            Future.delayed(const Duration(milliseconds: 500), _syncNativeRoute),
          );
          unawaited(
            Future.delayed(const Duration(seconds: 1), _syncNativeRoute),
          );
          unawaited(
            Future.delayed(const Duration(seconds: 2), _syncNativeRoute),
          );
        }
        return result ?? true;
      }
      return false;
    } catch (e) {
      debugPrint('[AudioRoutingService] Failed to invoke showRoutePicker: $e');
      return false;
    }
  }

  /// Disposes active subscriptions.
  void dispose() {
    _channel.setMethodCallHandler(null);
    _devicesSubscription?.cancel();
    _currentRouteSubject.close();
    _deviceDisconnectedSubject.close();
  }
}
