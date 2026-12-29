// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:math' as math;

/// Utility class for parsing ReplayGain / R128 tags and calculating
/// loudness-normalized playback volumes.
class ReplayGainHelper {
  const ReplayGainHelper._();

  /// Default reference playback volume (0.0 dB ReplayGain level or untagged fallback).
  ///
  /// Calibrated to 80.0 out of 100.0 to provide ~2 dB of headroom for quieter tracks
  /// requiring positive gain amplification without digital clipping.
  static const double referenceVolume = 80.0;

  /// Full unity volume when volume normalization is disabled.
  static const double unityVolume = 100.0;

  /// Parses a gain string or number in dB (e.g. `"-14.00 dB"`, `"-14"`, `"+1.5 dB"`, `-14.0`).
  ///
  /// Also handles Q8 fixed-point integer values (e.g. -3584 / 256.0 = -14.0 dB).
  static double? parseGain(dynamic raw) {
    if (raw == null) return null;
    if (raw is num) {
      final d = raw.toDouble();
      if (d.isNaN || d.isInfinite) return null;
      if (d.abs() > 100) return d / 256.0;
      return d;
    }
    final str = raw.toString().trim();
    if (str.isEmpty) return null;

    final clean = str.replaceAll(' ', '');
    final match = RegExp(r'^[+-]?\d+(?:\.\d+)?').firstMatch(clean);
    if (match != null) {
      final d = double.tryParse(match.group(0)!);
      if (d != null) {
        if (d.abs() > 100) return d / 256.0;
        return d;
      }
    }

    final matchAny = RegExp(r'[+-]?\d+(?:\.\d+)?').firstMatch(str);
    if (matchAny != null) {
      final d = double.tryParse(matchAny.group(0)!);
      if (d != null) {
        if (d.abs() > 100) return d / 256.0;
        return d;
      }
    }
    return null;
  }

  /// Parses a peak amplitude string or number (e.g. `"0.98822"`, `"1.0"`, `0.95`).
  ///
  /// Also handles 16-bit PCM integer scale values (e.g. 32768 / 32768.0 = 1.0).
  static double? parsePeak(dynamic raw) {
    if (raw == null) return null;
    if (raw is num) {
      final d = raw.toDouble();
      if (d.isNaN || d.isInfinite || d <= 0) return null;
      if (d > 100.0) return d / 32768.0;
      return d;
    }
    final str = raw.toString().trim();
    if (str.isEmpty) return null;

    final match = RegExp(r'^\d+(?:\.\d+)?').firstMatch(str);
    if (match != null) {
      final d = double.tryParse(match.group(0)!);
      if (d != null && d > 0) {
        if (d > 100.0) return d / 32768.0;
        return d;
      }
    }
    return null;
  }

  /// Extracts the effective gain in dB and peak from a tag map.
  ///
  /// Checks track gain first, then R128 track gain (with +5.0 dB offset to align
  /// EBU R128 -23 LUFS with ReplayGain -18 LUFS / 89 dB SPL reference),
  /// then falls back to album gain.
  static ({double? gainDb, double? peak}) extractReplayGain(
    Map<String, String> tags,
  ) {
    String? gainStr;
    bool isR128 = false;

    // 1. Track gain
    gainStr =
        tags['REPLAYGAIN_TRACK_GAIN'] ??
        tags['REPLAYGAIN TRACK GAIN'] ??
        tags['REPLAYGAIN_TRACK_GAIN_DB'];

    if (gainStr == null) {
      gainStr = tags['R128_TRACK_GAIN'] ?? tags['R128 TRACK GAIN'];
      if (gainStr != null) {
        isR128 = true;
      }
    }

    // 2. Album gain fallback
    gainStr ??=
        tags['REPLAYGAIN_ALBUM_GAIN'] ??
        tags['REPLAYGAIN ALBUM GAIN'] ??
        tags['REPLAYGAIN_ALBUM_GAIN_DB'];

    if (gainStr == null) {
      gainStr = tags['R128_ALBUM_GAIN'] ?? tags['R128 ALBUM GAIN'];
      if (gainStr != null) {
        isR128 = true;
      }
    }

    double? parsedGain = parseGain(gainStr);
    if (parsedGain != null && isR128) {
      parsedGain += 5.0; // Align -23 LUFS to -18 LUFS reference
    }

    // Peak
    final peakStr =
        tags['REPLAYGAIN_TRACK_PEAK'] ??
        tags['REPLAYGAIN TRACK PEAK'] ??
        tags['REPLAYGAIN_ALBUM_PEAK'] ??
        tags['REPLAYGAIN ALBUM PEAK'];
    final parsedPeak = parsePeak(peakStr);

    return (gainDb: parsedGain, peak: parsedPeak);
  }

  /// Calculates the target playback volume (0.0 - 100.0) for [tags].
  ///
  /// If [normalize] is false, returns [unityVolume] (100.0).
  /// If [tags] contains ReplayGain, calculates the linear amplitude multiplier:
  /// `multiplier = 10 ^ (gainDb / 20)`.
  /// Protects against digital clipping if peak is known.
  /// Scales [referenceVolume] (80.0) by [multiplier] and clamps to 0.0 - 100.0.
  /// If no ReplayGain tags are present, returns [referenceVolume] (80.0) as fallback.
  static double calculateTargetVolume({
    required bool normalize,
    Map<String, String>? tags,
  }) {
    if (!normalize) return unityVolume;
    if (tags == null || tags.isEmpty) return referenceVolume;

    final rg = extractReplayGain(tags);
    if (rg.gainDb == null) {
      return referenceVolume;
    }

    // Linear multiplier from dB: 10 ^ (gain / 20)
    var multiplier = math.pow(10.0, rg.gainDb! / 20.0).toDouble();

    // Prevent clipping if peak is known
    final peak = rg.peak;
    if (peak != null && peak > 0) {
      final maxMultiplier = 1.0 / peak;
      if (multiplier > maxMultiplier) {
        multiplier = maxMultiplier;
      }
    } else if (multiplier > 1.25) {
      // Headroom safeguard: prevent excessive boost (> ~2 dB) if peak is completely unknown
      multiplier = 1.25;
    }

    final target = referenceVolume * multiplier;
    return target.clamp(0.0, unityVolume);
  }
}
