// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';

import 'package:ember_audio/features/player/domain/entities/equalizer_preset.dart';
import 'package:ember_audio/l10n/app_localizations.dart';

/// Service providing audio equalizer presets, validation, serialization,
/// and MPV audio filter string formatting for hardware/software DSP.
class AudioEqualizerService {
  const AudioEqualizerService._();

  /// The standard 10 ISO octave center frequencies in Hertz.
  static const List<int> kFrequencies = [
    32,
    64,
    125,
    250,
    500,
    1000,
    2000,
    4000,
    8000,
    16000,
  ];

  /// Minimum permitted gain in dB.
  static const double minGain = -12.0;

  /// Maximum permitted gain in dB.
  static const double maxGain = 12.0;

  /// Formats a frequency in Hz for user-friendly display (e.g. 1000 -> "1k").
  static String formatFrequency(int freqHz) {
    if (freqHz >= 1000) {
      final k = freqHz ~/ 1000;
      return '${k}k';
    }
    return '$freqHz';
  }

  /// Returns localized display name for a preset id.
  static String getPresetDisplayName(AppLocalizations l10n, String presetId) {
    return switch (presetId) {
      'flat' => l10n.equalizerPresetFlat,
      'acoustic' => l10n.equalizerPresetAcoustic,
      'bass_booster' => l10n.equalizerPresetBassBooster,
      'bass_reducer' => l10n.equalizerPresetBassReducer,
      'classical' => l10n.equalizerPresetClassical,
      'electronic' => l10n.equalizerPresetElectronic,
      'hip_hop' => l10n.equalizerPresetHipHop,
      'pop' => l10n.equalizerPresetPop,
      'rock' => l10n.equalizerPresetRock,
      'vocal_boost' => l10n.equalizerPresetVocalBoost,
      'custom' => l10n.equalizerCustom,
      _ => presetId,
    };
  }

  /// Default flat band map where all gains are 0.0 dB.
  static Map<int, double> get flatBands => {
    for (final freq in kFrequencies) freq: 0.0,
  };

  /// Built-in standard equalizer presets.
  static final Map<String, EqualizerPreset> kBuiltInPresets = {
    'flat': EqualizerPreset(
      id: 'flat',
      name: 'Flat',
      bands: flatBands,
      bassBoost: 0.0,
      trebleBoost: 0.0,
    ),
    'acoustic': EqualizerPreset(
      id: 'acoustic',
      name: 'Acoustic',
      bands: {
        32: 3.5,
        64: 3.0,
        125: 2.0,
        250: 1.0,
        500: 1.5,
        1000: 1.5,
        2000: 3.0,
        4000: 3.5,
        8000: 3.0,
        16000: 2.0,
      },
      bassBoost: 1.0,
      trebleBoost: 1.5,
    ),
    'bass_booster': EqualizerPreset(
      id: 'bass_booster',
      name: 'Bass Booster',
      bands: {
        32: 7.0,
        64: 6.0,
        125: 5.0,
        250: 3.0,
        500: 1.0,
        1000: 0.0,
        2000: 0.0,
        4000: 0.0,
        8000: 0.0,
        16000: 0.0,
      },
      bassBoost: 5.0,
      trebleBoost: 0.0,
    ),
    'bass_reducer': EqualizerPreset(
      id: 'bass_reducer',
      name: 'Bass Reducer',
      bands: {
        32: -6.0,
        64: -5.0,
        125: -4.0,
        250: -2.0,
        500: 0.0,
        1000: 0.0,
        2000: 0.0,
        4000: 0.0,
        8000: 0.0,
        16000: 0.0,
      },
      bassBoost: 0.0,
      trebleBoost: 0.0,
    ),
    'classical': EqualizerPreset(
      id: 'classical',
      name: 'Classical',
      bands: {
        32: 5.0,
        64: 4.0,
        125: 3.0,
        250: 2.5,
        500: -1.5,
        1000: -1.5,
        2000: 0.0,
        4000: 2.5,
        8000: 3.5,
        16000: 4.0,
      },
      bassBoost: 2.0,
      trebleBoost: 2.0,
    ),
    'electronic': EqualizerPreset(
      id: 'electronic',
      name: 'Electronic',
      bands: {
        32: 4.5,
        64: 4.0,
        125: 1.5,
        250: 0.0,
        500: -2.0,
        1000: 2.0,
        2000: 1.0,
        4000: 2.0,
        8000: 4.0,
        16000: 4.5,
      },
      bassBoost: 3.0,
      trebleBoost: 2.5,
    ),
    'hip_hop': EqualizerPreset(
      id: 'hip_hop',
      name: 'Hip-Hop',
      bands: {
        32: 6.0,
        64: 5.0,
        125: 2.0,
        250: 1.5,
        500: -1.0,
        1000: -1.0,
        2000: 1.0,
        4000: -1.0,
        8000: 2.5,
        16000: 3.0,
      },
      bassBoost: 4.5,
      trebleBoost: 1.0,
    ),
    'pop': EqualizerPreset(
      id: 'pop',
      name: 'Pop',
      bands: {
        32: -1.5,
        64: -1.0,
        125: 1.0,
        250: 2.5,
        500: 4.0,
        1000: 3.5,
        2000: 1.5,
        4000: -1.0,
        8000: -1.5,
        16000: -2.0,
      },
      bassBoost: 1.0,
      trebleBoost: 0.0,
    ),
    'rock': EqualizerPreset(
      id: 'rock',
      name: 'Rock',
      bands: {
        32: 5.0,
        64: 3.5,
        125: -1.5,
        250: -3.0,
        500: -1.0,
        1000: 1.5,
        2000: 3.5,
        4000: 4.5,
        8000: 4.0,
        16000: 4.0,
      },
      bassBoost: 3.0,
      trebleBoost: 3.0,
    ),
    'vocal_boost': EqualizerPreset(
      id: 'vocal_boost',
      name: 'Vocal Boost',
      bands: {
        32: -2.0,
        64: -3.0,
        125: -2.0,
        250: 1.5,
        500: 4.0,
        1000: 4.0,
        2000: 3.5,
        4000: 2.0,
        8000: 0.0,
        16000: -1.5,
      },
      bassBoost: 0.0,
      trebleBoost: 1.0,
    ),
  };

  /// Constructs an MPV-compatible `af` audio filter property string for libmpv.
  ///
  /// Returns empty string `""` when the equalizer is disabled or all gains are zero.
  static String buildMpvAudioFilterString({
    required bool enabled,
    required Map<int, double> bands,
    double bassBoost = 0.0,
    double trebleBoost = 0.0,
  }) {
    if (!enabled) return '';

    final filterList = <String>[];

    // Optional Tone Controls (Bass Boost / Treble) implemented via equalizer peaking filters
    // to ensure 100% compatibility across platforms where FFmpeg only compiles the equalizer filter.
    if (bassBoost > 0.05) {
      filterList.add(
        'equalizer=f=60:width_type=o:w=1.5:g=${bassBoost.toStringAsFixed(1)}',
      );
    }
    if (trebleBoost.abs() > 0.05) {
      filterList.add(
        'equalizer=f=10000:width_type=o:w=1.5:g=${trebleBoost.toStringAsFixed(1)}',
      );
    }

    // 10-Band Graphic Equalizer peaking filters
    for (final freq in kFrequencies) {
      final gain = bands[freq] ?? 0.0;
      if (gain.abs() > 0.05) {
        filterList.add(
          'equalizer=f=$freq:width_type=o:w=1:g=${gain.toStringAsFixed(1)}',
        );
      }
    }

    if (filterList.isEmpty) return '';
    return 'lavfi=[${filterList.join(',')}]';
  }

  /// Serializes band gains map to JSON string.
  static String bandsToJson(Map<int, double> bands) {
    final strKeyMap = {
      for (final entry in bands.entries) entry.key.toString(): entry.value,
    };
    return jsonEncode(strKeyMap);
  }

  /// Deserializes band gains map from JSON string.
  static Map<int, double> bandsFromJson(String? jsonStr) {
    if (jsonStr == null || jsonStr.isEmpty) return flatBands;
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is Map) {
        final result = flatBands;
        for (final entry in decoded.entries) {
          final freq = int.tryParse(entry.key.toString());
          final val = (entry.value as num?)?.toDouble();
          if (freq != null && val != null) {
            result[freq] = val.clamp(minGain, maxGain);
          }
        }
        return result;
      }
    } catch (_) {}
    return flatBands;
  }

  /// Serializes custom presets map to JSON string.
  static String customPresetsToJson(Map<String, Map<int, double>> presets) {
    final encodable = <String, Map<String, double>>{};
    for (final entry in presets.entries) {
      encodable[entry.key] = {
        for (final b in entry.value.entries) b.key.toString(): b.value,
      };
    }
    return jsonEncode(encodable);
  }

  /// Deserializes custom presets map from JSON string.
  static Map<String, Map<int, double>> customPresetsFromJson(String? jsonStr) {
    if (jsonStr == null || jsonStr.isEmpty) return {};
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is Map) {
        final result = <String, Map<int, double>>{};
        for (final entry in decoded.entries) {
          final name = entry.key.toString();
          if (entry.value is Map) {
            final bandMap = flatBands;
            for (final b in (entry.value as Map).entries) {
              final freq = int.tryParse(b.key.toString());
              final val = (b.value as num?)?.toDouble();
              if (freq != null && val != null) {
                bandMap[freq] = val.clamp(minGain, maxGain);
              }
            }
            result[name] = bandMap;
          }
        }
        return result;
      }
    } catch (_) {}
    return {};
  }
}
