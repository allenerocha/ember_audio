// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:nsd/nsd.dart' as nsd;

/// Represents a discovered local Mixtape session on the network.
class DiscoveredMixtapeService {
  const DiscoveredMixtapeService({
    required this.name,
    required this.host,
    required this.port,
    required this.roomPin,
  });

  final String name;
  final String host;
  final int port;
  final String roomPin;
}

/// Manages zero-configuration local network mDNS discovery using NSD / Bonjour.
@lazySingleton
class MixtapeDiscoveryService {
  static const String serviceType = '_ember-mixtape._tcp';

  nsd.Registration? _registration;
  nsd.Discovery? _discovery;
  final StreamController<List<DiscoveredMixtapeService>>
  _discoveredServicesController =
      StreamController<List<DiscoveredMixtapeService>>.broadcast();

  /// Stream of discovered local Mixtape sessions on the same Wi-Fi.
  Stream<List<DiscoveredMixtapeService>> get discoveredServices =>
      _discoveredServicesController.stream;

  /// Broadcasts this device as an active Mixtape host on the local network.
  Future<void> startAdvertising({
    required String sessionName,
    required int port,
    required String roomPin,
  }) async {
    await stopAdvertising();
    try {
      final localIp = await getLocalIpAddress();
      // Do not advertise the room PIN in plaintext mDNS TXT records; guests
      // discovering the session over LAN are prompted to enter the PIN.
      final txt = <String, Uint8List>{};
      if (localIp != null && localIp.isNotEmpty) {
        txt['ip'] = Uint8List.fromList(utf8.encode(localIp));
      }

      final service = nsd.Service(
        name: sessionName,
        type: serviceType,
        port: port,
        txt: txt,
      );
      _registration = await nsd.register(service);
      debugPrint(
        '[MixtapeDiscovery] Registered mDNS service: $sessionName on port $port (ip: $localIp)',
      );
    } catch (e, stack) {
      debugPrint(
        '[MixtapeDiscovery] Failed to register mDNS service: $e\n$stack',
      );
    }
  }

  /// Stops broadcasting this device as a host.
  Future<void> stopAdvertising() async {
    if (_registration != null) {
      try {
        await nsd.unregister(_registration!);
        debugPrint('[MixtapeDiscovery] Unregistered mDNS service');
      } catch (e) {
        debugPrint('[MixtapeDiscovery] Error unregistering service: $e');
      } finally {
        _registration = null;
      }
    }
  }

  /// Starts scanning for nearby Mixtape sessions on the local Wi-Fi.
  Future<void> startDiscovery() async {
    await stopDiscovery();
    try {
      _discovery = await nsd.startDiscovery(serviceType);
      _discovery!.addListener(_onDiscoveryUpdated);
      _onDiscoveryUpdated();
      debugPrint('[MixtapeDiscovery] Started mDNS discovery for $serviceType');
    } catch (e, stack) {
      debugPrint('[MixtapeDiscovery] Failed to start discovery: $e\n$stack');
    }
  }

  void _onDiscoveryUpdated() {
    if (_discovery == null) return;
    final results = <DiscoveredMixtapeService>[];

    for (final service in _discovery!.services) {
      final host = service.host;
      final port = service.port;
      if (host != null && port != null) {
        String pin = '';
        final pinBytes = service.txt?['pin'];
        if (pinBytes != null) {
          pin = utf8.decode(pinBytes);
        }

        String resolvedHost = host;
        final ipBytes = service.txt?['ip'];
        if (ipBytes != null && ipBytes.isNotEmpty) {
          final ipStr = utf8.decode(ipBytes).trim();
          if (ipStr.isNotEmpty) {
            resolvedHost = ipStr;
          }
        }

        results.add(
          DiscoveredMixtapeService(
            name: service.name ?? 'Ember Mixtape',
            host: resolvedHost,
            port: port,
            roomPin: pin,
          ),
        );
      }
    }

    _discoveredServicesController.add(results);
  }

  /// Stops scanning for local sessions.
  Future<void> stopDiscovery() async {
    if (_discovery != null) {
      try {
        _discovery!.removeListener(_onDiscoveryUpdated);
        await nsd.stopDiscovery(_discovery!);
        debugPrint('[MixtapeDiscovery] Stopped mDNS discovery');
      } catch (e) {
        debugPrint('[MixtapeDiscovery] Error stopping discovery: $e');
      } finally {
        _discovery = null;
      }
    }
  }

  /// Resolves the primary local IPv4 address of this device.
  static Future<String?> getLocalIpAddress() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLinkLocal: false,
      );

      // Prioritize standard Wi-Fi, hotspot, and ethernet interfaces
      final sortedInterfaces = List<NetworkInterface>.from(interfaces)
        ..sort((a, b) {
          int priority(String name) {
            final n = name.toLowerCase();
            if (n.startsWith('wlan') ||
                n.startsWith('en0') ||
                n.startsWith('ap')) {
              return 0;
            }
            if (n.startsWith('eth') || n.startsWith('en')) {
              return 1;
            }
            if (n.startsWith('p2p')) {
              return 3;
            }
            if (n.startsWith('rmnet') ||
                n.startsWith('ccmni') ||
                n.startsWith('tun')) {
              return 4;
            }
            return 2;
          }

          return priority(a.name).compareTo(priority(b.name));
        });

      for (final interface in sortedInterfaces) {
        for (final addr in interface.addresses) {
          if (!addr.isLoopback &&
              !addr.address.startsWith('127.') &&
              !addr.address.startsWith('169.254.')) {
            return addr.address;
          }
        }
      }
    } catch (e) {
      debugPrint('[MixtapeDiscovery] Failed to get local IP: $e');
    }
    return null;
  }

  /// Disposes discovery resources.
  void dispose() {
    stopAdvertising();
    stopDiscovery();
    _discoveredServicesController.close();
  }
}
