// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:math' as math;

import 'package:ember_audio/core/domain/entities.dart';

/// Calculation outcome for audio loudness normalization.
class NormalizationResult {
  /// Creates a normalization result.
  const NormalizationResult({
    required this.gainDb,
    required this.linearGain,
    required this.targetVolume,
    required this.isAlbumMode,
    required this.isClippingPrevented,
    required this.isLimited,
    this.sourceLufs,
    this.peakLinear,
  });

  /// The calculated gain adjustment in decibels (dB).
  final double gainDb;

  /// The linear gain factor applied to the audio signal.
  final double linearGain;

  /// Scaled player volume for playback engines (0.0 to 100.0).
  final double targetVolume;

  /// Whether album normalization was used instead of track normalization.
  final bool isAlbumMode;

  /// Whether positive gain was attenuated to prevent digital clipping (Quiet/Normal modes).
  final bool isClippingPrevented;

  /// Whether peak limiting was engaged on loud transients (Loud mode).
  final bool isLimited;

  /// The measured or derived integrated loudness of the source track in LUFS.
  final double? sourceLufs;

  /// Peak amplitude detected or parsed from metadata (1.0 = 0 dBFS).
  final double? peakLinear;

  @override
  String toString() =>
      'NormalizationResult(gainDb: ${gainDb.toStringAsFixed(2)} dB, '
      'linearGain: ${linearGain.toStringAsFixed(3)}, '
      'targetVolume: ${targetVolume.toStringAsFixed(1)}, '
      'isAlbumMode: $isAlbumMode, '
      'isClippingPrevented: $isClippingPrevented, '
      'isLimited: $isLimited)';
}

/// Standard audio loudness normalization engine conforming to ITU-R BS.1770 / EBU R128.
///
/// Features:
/// - Three loudness presets: Quiet (-19 dB LUFS), Normal (-14 dB LUFS, default), Loud (-11 dB LUFS).
/// - Dynamic album preservation: uses album gain when listening to an album without shuffle,
///   preserving intra-album dynamic contrast.
/// - Anti-clipping headroom: in Normal & Quiet modes, positive gain is attenuated if it would cause
///   the peak to exceed 0 dBFS (1.0), preserving dynamic range without compression artifacts.
/// - Peak limiter: in Loud mode, a smooth limiter is engaged to prevent clipping distortion on boosted peaks.
/// - Multi-standard tag parser: supports ReplayGain 1.0/2.0 (-18 LUFS ref), EBU R128 (-23 LUFS ref),
///   Opus Q7.8 tags, and direct LUFS tags.
/// - Safe neutral fallback: plays at unity gain (0.0 dB) if loudness tags are absent.
class AudioLoudnessNormalizer {
  const AudioLoudnessNormalizer();

  /// Standard reference loudness for ReplayGain 1.0/2.0 (89 dB SPL).
  static const double replayGainReferenceLufs = -18.0;

  /// Standard reference loudness for EBU R128.
  static const double r128ReferenceLufs = -23.0;

  /// Maximum peak amplitude before digital clipping (0 dBFS = 1.0).
  static const double digitalFullScalePeak = 1.0;

  /// Computes loudness normalization according to ITU-R BS.1770 / EBU R128.
  ///
  /// **Inputs**:
  /// - [tags]: Metadata map containing audio tags (e.g. `REPLAYGAIN_TRACK_GAIN`).
  /// - [level]: Normalization preset (Quiet, Normal, Loud).
  /// - [isAlbumContext]: True if playing an album sequentially.
  /// - [isShuffle]: True if shuffle mode is active (forces track-level normalization).
  /// - [analyzedPeak]: Optional peak amplitude (1.0 = full scale) measured from audio PCM.
  /// - [analyzedLufs]: Optional integrated loudness measured directly from audio PCM.
  ///
  /// **Outputs**: A [NormalizationResult] containing `gainDb`, `linearGain`, and `targetVolume`.
  NormalizationResult calculateGain({
    required Map<String, String> tags,
    required NormalizationLevel level,
    bool isAlbumContext = false,
    bool isShuffle = false,
    double? analyzedPeak,
    double? analyzedLufs,
  }) {
    final normalizedTags = <String, String>{};
    tags.forEach((k, v) {
      normalizedTags[k.toUpperCase().trim()] = v.trim();
    });

    // 1. Determine whether to use Album Gain or Track Gain.
    // Preserves album dynamics when listening to an album without shuffle.
    final hasAlbumGain = _hasTag(normalizedTags, [
      'REPLAYGAIN_ALBUM_GAIN',
      'R128_ALBUM_GAIN',
      'ALBUM_LOUDNESS',
    ]);
    final useAlbumMode = isAlbumContext && !isShuffle && hasAlbumGain;

    // 2. Extract measured loudness or gain offset.
    final targetLufs = level.targetLufs;
    double? sourceLufs;
    double gainDb = 0.0;

    if (useAlbumMode) {
      final albumParsed = _extractGainFromTags(
        normalizedTags,
        gainKeys: [
          'REPLAYGAIN_ALBUM_GAIN',
          'R128_ALBUM_GAIN',
          'ALBUM_LOUDNESS',
        ],
        targetLufs: targetLufs,
      );
      if (albumParsed != null) {
        gainDb = albumParsed.gainDb;
        sourceLufs = albumParsed.sourceLufs;
      }
    }

    if (sourceLufs == null) {
      final trackParsed = _extractGainFromTags(
        normalizedTags,
        gainKeys: [
          'REPLAYGAIN_TRACK_GAIN',
          'R128_TRACK_GAIN',
          'LUFS',
          'TRACK_LOUDNESS',
          'R128_TRACK_LUFS',
        ],
        targetLufs: targetLufs,
      );
      if (trackParsed != null) {
        gainDb = trackParsed.gainDb;
        sourceLufs = trackParsed.sourceLufs;
      } else if (analyzedLufs != null) {
        // Fallback to on-device analyzed loudness measurement
        sourceLufs = analyzedLufs;
        gainDb = targetLufs - analyzedLufs;
      } else {
        // Fallback: no loudness tags found. Plays at unity gain (0 dB).
        gainDb = 0.0;
      }
    }

    // 3. Extract peak amplitude.
    double? peakLinear;
    if (useAlbumMode) {
      peakLinear = _extractPeakFromTags(normalizedTags, [
        'REPLAYGAIN_ALBUM_PEAK',
        'R128_ALBUM_PEAK',
      ]);
    }
    peakLinear ??= _extractPeakFromTags(normalizedTags, [
      'REPLAYGAIN_TRACK_PEAK',
      'R128_TRACK_PEAK',
      'PEAK',
    ]);
    peakLinear ??= analyzedPeak;
    // If peak is completely unknown, assume 1.0 (full scale) as conservative safety limit.
    final effectivePeak = peakLinear ?? digitalFullScalePeak;

    // 4. Calculate linear gain and apply anti-clipping / limiting.
    var rawLinearGain = math.pow(10.0, gainDb / 20.0).toDouble();
    var effectiveLinearGain = rawLinearGain;
    var isClippingPrevented = false;
    var isLimited = false;

    if (gainDb > 0.0) {
      final expectedPeak = rawLinearGain * effectivePeak;

      if (expectedPeak > digitalFullScalePeak) {
        if (level.limiterEnabled) {
          // Loud Mode: Limiter is active.
          // Smooth saturation limiter curve to avoid digital square-wave clipping.
          final limitedPeak =
              digitalFullScalePeak *
              (1.0 - math.exp(-expectedPeak / digitalFullScalePeak));
          effectiveLinearGain = limitedPeak / effectivePeak;
          isLimited = true;
        } else {
          // Normal & Quiet Modes: No limiter to preserve pure dynamics.
          // Attenuate positive gain just enough to keep peak at digital full scale.
          effectiveLinearGain = digitalFullScalePeak / effectivePeak;
          isClippingPrevented = true;
        }
      }
    } else {
      // Negative gain: turning down volume can never clip.
      effectiveLinearGain = rawLinearGain;
    }

    // 5. Calculate player volume on a 0.0 to 100.0 scale.
    final targetVolume = (100.0 * effectiveLinearGain).clamp(0.0, 100.0);

    return NormalizationResult(
      gainDb: gainDb,
      linearGain: effectiveLinearGain,
      targetVolume: targetVolume,
      isAlbumMode: useAlbumMode,
      isClippingPrevented: isClippingPrevented,
      isLimited: isLimited,
      sourceLufs: sourceLufs,
      peakLinear: peakLinear,
    );
  }

  String? _findTagValue(Map<String, String> tags, String targetKey) {
    if (tags.containsKey(targetKey)) return tags[targetKey];
    for (final entry in tags.entries) {
      if (entry.key == targetKey ||
          entry.key.endsWith(':$targetKey') ||
          entry.key.endsWith('/$targetKey') ||
          entry.key.endsWith('_$targetKey')) {
        return entry.value;
      }
    }
    return null;
  }

  bool _hasTag(Map<String, String> tags, List<String> keys) {
    return keys.any((k) {
      final val = _findTagValue(tags, k);
      return val != null && val.isNotEmpty;
    });
  }

  ({double gainDb, double sourceLufs})? _extractGainFromTags(
    Map<String, String> tags, {
    required List<String> gainKeys,
    required double targetLufs,
  }) {
    for (final key in gainKeys) {
      final rawValue = _findTagValue(tags, key);
      if (rawValue == null || rawValue.isEmpty) continue;

      // Check if tag is direct LUFS
      if (key.contains('LUFS') || key.contains('LOUDNESS')) {
        final measuredLufs = _parseLufsValue(rawValue);
        if (measuredLufs != null) {
          final gainDb = targetLufs - measuredLufs;
          return (gainDb: gainDb, sourceLufs: measuredLufs);
        }
      }

      // Check if tag is EBU R128 Gain (reference -23 LUFS)
      if (key.contains('R128_')) {
        final r128GainDb = _parseR128Gain(rawValue);
        if (r128GainDb != null) {
          final sourceLufs = r128ReferenceLufs - r128GainDb;
          final gainDb = r128GainDb + (targetLufs - r128ReferenceLufs);
          return (gainDb: gainDb, sourceLufs: sourceLufs);
        }
      }

      // Check if tag is ReplayGain (reference -18 LUFS)
      if (key.contains('REPLAYGAIN_')) {
        final replayGainDb = _parseGainDb(rawValue);
        if (replayGainDb != null) {
          final sourceLufs = replayGainReferenceLufs - replayGainDb;
          final gainDb = replayGainDb + (targetLufs - replayGainReferenceLufs);
          return (gainDb: gainDb, sourceLufs: sourceLufs);
        }
      }
    }
    return null;
  }

  /// Parses a string like "-6.50 dB", "+1.20 dB", "-6.50", "3.2".
  double? _parseGainDb(String value) {
    final clean = value
        .replaceAll('dB', '')
        .replaceAll('db', '')
        .replaceAll('DB', '')
        .replaceAll(' ', '')
        .trim();
    return double.tryParse(clean);
  }

  /// Parses an R128 gain string, supporting both float dB and Q7.8 integer formats.
  double? _parseR128Gain(String value) {
    final clean = value
        .replaceAll('dB', '')
        .replaceAll('db', '')
        .replaceAll('DB', '')
        .replaceAll(' ', '')
        .trim();

    // Check for Q7.8 integer notation (common in Opus/Vorbis R128 tags where 256 = 1 dB)
    if (!clean.contains('.')) {
      final intVal = int.tryParse(clean);
      if (intVal != null && intVal.abs() > 50) {
        return intVal / 256.0;
      }
    }

    return double.tryParse(clean);
  }

  /// Parses a string like "-14.2 LUFS", "-14.2".
  double? _parseLufsValue(String value) {
    final clean = value
        .replaceAll('LUFS', '')
        .replaceAll('lufs', '')
        .replaceAll('LKFS', '')
        .replaceAll('lkfs', '')
        .replaceAll(' ', '')
        .trim();
    return double.tryParse(clean);
  }

  /// Parses peak value as linear amplitude (1.0 = 0 dBFS).
  ///
  /// Supports:
  /// - Float linear amplitude: "0.9854", "1.0500"
  /// - Decibels relative to full scale: "-0.5 dBFS", "-0.1 dB"
  double? _extractPeakFromTags(Map<String, String> tags, List<String> keys) {
    for (final key in keys) {
      final rawValue = _findTagValue(tags, key);
      if (rawValue == null || rawValue.isEmpty) continue;

      final clean = rawValue.replaceAll(' ', '').trim();
      if (clean.toLowerCase().contains('db')) {
        final dbVal = double.tryParse(
          clean.replaceAll(RegExp(r'[a-zA-Z]'), '').trim(),
        );
        if (dbVal != null) {
          return math.pow(10.0, dbVal / 20.0).toDouble();
        }
      }

      final linearVal = double.tryParse(clean);
      if (linearVal != null && linearVal > 0.0) {
        return linearVal;
      }
    }
    return null;
  }
}
