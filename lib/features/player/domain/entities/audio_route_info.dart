// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:equatable/equatable.dart';

/// Output route categorization.
enum AudioRouteType {
  /// Internal built-in speaker or earpiece.
  speaker,

  /// Wired headphones, headset, or aux line.
  wired,

  /// Bluetooth headphones, earbuds, car audio, or speaker (A2DP / BLE).
  bluetooth,

  /// Apple AirPlay route (Apple TV, HomePod, AirPlay 2 receiver).
  airPlay,

  /// Apple CarPlay or automotive route.
  carPlay,

  /// Cast / remote streaming speaker.
  cast,

  /// Other or unknown audio output.
  other,
}

/// Represents an active or detected audio output route.
class AudioRouteInfo extends Equatable {
  /// Creates an audio route representation.
  const AudioRouteInfo({
    required this.name,
    required this.type,
    this.isWireless = false,
  });

  /// Default speaker route.
  static const AudioRouteInfo defaultSpeaker = AudioRouteInfo(
    name: 'Speaker',
    type: AudioRouteType.speaker,
    isWireless: false,
  );

  /// Human-readable route or device name (e.g. "AirPlay • Living Room", "AirPods Pro").
  final String name;

  /// Semantic output category.
  final AudioRouteType type;

  /// True when audio output is routed over a wireless connection (AirPlay, Bluetooth, Cast).
  final bool isWireless;

  @override
  List<Object?> get props => [name, type, isWireless];
}
