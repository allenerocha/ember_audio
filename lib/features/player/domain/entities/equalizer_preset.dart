// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:equatable/equatable.dart';

/// Representation of an equalizer preset profile with band gains and tone adjustments.
class EqualizerPreset extends Equatable {
  /// Creates an equalizer preset.
  const EqualizerPreset({
    required this.id,
    required this.name,
    required this.bands,
    this.bassBoost = 0.0,
    this.trebleBoost = 0.0,
    this.isBuiltIn = true,
  });

  /// Unique identifier (e.g. 'flat', 'rock', 'custom_1').
  final String id;

  /// User-facing display name.
  final String name;

  /// Map of frequency in Hz to gain in dB (-12.0 to +12.0).
  final Map<int, double> bands;

  /// Bass boost gain in dB (0.0 to 12.0).
  final double bassBoost;

  /// Treble boost gain in dB (-12.0 to 12.0).
  final double trebleBoost;

  /// Whether this is a system built-in preset.
  final bool isBuiltIn;

  /// Copies preset with overrides.
  EqualizerPreset copyWith({
    String? id,
    String? name,
    Map<int, double>? bands,
    double? bassBoost,
    double? trebleBoost,
    bool? isBuiltIn,
  }) {
    return EqualizerPreset(
      id: id ?? this.id,
      name: name ?? this.name,
      bands: bands ?? Map<int, double>.from(this.bands),
      bassBoost: bassBoost ?? this.bassBoost,
      trebleBoost: trebleBoost ?? this.trebleBoost,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    bands,
    bassBoost,
    trebleBoost,
    isBuiltIn,
  ];
}
