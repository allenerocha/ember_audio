// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audio_decoder/audio_decoder.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Calculation outcome of an on-device loudness analysis conforming to ITU-R BS.1770-4 / EBU R128.
class LoudnessMeasurement {
  /// Creates a loudness measurement.
  const LoudnessMeasurement({
    required this.integratedLufs,
    required this.peakLinear,
  });

  /// Integrated loudness in LUFS (LKFS) using K-weighting with absolute and relative gating.
  final double integratedLufs;

  /// Maximum absolute sample peak amplitude (1.0 = 0 dBFS).
  final double peakLinear;

  /// Peak amplitude expressed in decibels relative to digital full scale (dBFS).
  double get peakDbfs =>
      peakLinear > 0 ? (20.0 * math.log(peakLinear) / math.ln10) : -100.0;

  /// Standard ReplayGain 2.0 gain offset in decibels relative to -18.0 dB LUFS reference.
  double get replayGainDb => -18.0 - integratedLufs;

  @override
  String toString() =>
      'LoudnessMeasurement(integratedLufs: ${integratedLufs.toStringAsFixed(2)} LUFS, '
      'peakLinear: ${peakLinear.toStringAsFixed(4)} (${peakDbfs.toStringAsFixed(2)} dBFS), '
      'replayGainDb: ${replayGainDb.toStringAsFixed(2)} dB)';
}

/// On-device audio loudness analyzer conforming to ITU-R BS.1770-4 and EBU R128.
///
/// Features:
/// - Real-time on-device measurement of integrated loudness (LUFS) and true sample peak.
/// - Two-stage K-weighting IIR biquad filtering (high-shelf pre-filter + RLB high-pass).
/// - Dynamic bilinear transform to calibrate filter coefficients for any sample rate.
/// - Dual gating according to ITU-R BS.1770-4: absolute gate (-70 LKFS) and relative gate (-10 LU).
/// - Fast native decoding via [AudioDecoder] running isolated background processing.
/// - Direct persistence of measured loudness to [TrackTagRepository].
@lazySingleton
class AudioLoudnessAnalyzer {
  /// Creates an on-device loudness analyzer.
  const AudioLoudnessAnalyzer();

  /// Default analysis sample rate (22050 Hz captures all K-weighted auditory energy while minimizing memory & CPU).
  static const int kAnalysisSampleRate = 22050;

  /// Analyzes local audio at [filePath] and returns its [LoudnessMeasurement].
  ///
  /// Decodes audio to PCM in a background task and computes ITU-R BS.1770 loudness in an [Isolate].
  Future<LoudnessMeasurement?> analyzeFile(
    String filePath, {
    Duration? knownDuration,
  }) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      return null;
    }

    try {
      final ext = p.extension(filePath).toLowerCase();

      // Fast-path for uncompressed WAV files: read PCM directly without transcoding.
      if (ext == '.wav') {
        final pathCopy = filePath;
        return await Isolate.run(() {
          final decoded = _readMonoPcm16(File(pathCopy));
          if (decoded.samples.isEmpty) return null;
          return analyzeSamples(decoded.samples, decoded.sampleRate);
        });
      }

      final tempDir = await getTemporaryDirectory();
      final outputPath = p.join(
        tempDir.path,
        'ember_loud_${filePath.hashCode.abs()}.wav',
      );
      final outputFile = File(outputPath);

      try {
        await AudioDecoder.convertToWav(
          filePath,
          outputPath,
          sampleRate: kAnalysisSampleRate,
          channels: 1,
          bitDepth: 16,
        );

        if (!outputFile.existsSync()) {
          return null;
        }

        final pathCopy = outputPath;
        return await Isolate.run(() {
          final decoded = _readMonoPcm16(File(pathCopy));
          if (decoded.samples.isEmpty) return null;
          return analyzeSamples(decoded.samples, decoded.sampleRate);
        });
      } finally {
        if (outputFile.existsSync()) {
          try {
            outputFile.deleteSync();
          } catch (_) {}
        }
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'AudioLoudnessAnalyzer failed to analyze track ($filePath)',
      );
      return null;
    }
  }

  /// Analyzes a [track] and persists the measured loudness metadata into [tagRepository].
  ///
  /// Returns the computed [LoudnessMeasurement], or `null` if analysis failed.
  Future<LoudnessMeasurement?> analyzeTrack({
    required Track track,
    required TrackTagRepository tagRepository,
  }) async {
    final measurement = await analyzeFile(track.path);
    if (measurement == null) return null;

    final tags = {
      'LUFS': '${measurement.integratedLufs.toStringAsFixed(2)} LUFS',
      'TRACK_LOUDNESS': '${measurement.integratedLufs.toStringAsFixed(2)} LUFS',
      'REPLAYGAIN_TRACK_GAIN':
          '${measurement.replayGainDb.toStringAsFixed(2)} dB',
      'REPLAYGAIN_TRACK_PEAK': measurement.peakLinear.toStringAsFixed(4),
    };

    try {
      await tagRepository.upsertTags(track.id, tags);
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason:
            'Failed to save analyzed loudness tags for track ${track.id} (${track.path})',
      );
    }

    return measurement;
  }

  /// Computes integrated loudness and peak from raw audio [samples] using ITU-R BS.1770-4.
  ///
  /// Safe to call synchronously inside an [Isolate].
  static LoudnessMeasurement analyzeSamples(
    Float32List samples,
    int sampleRate,
  ) {
    if (samples.isEmpty || sampleRate <= 0) {
      return const LoudnessMeasurement(integratedLufs: -70.0, peakLinear: 0.0);
    }

    // 1. Calculate sample peak amplitude.
    double peak = 0.0;
    for (int i = 0; i < samples.length; i++) {
      final abs = samples[i].abs();
      if (abs > peak) {
        peak = abs;
      }
    }

    // 2. Apply ITU-R BS.1770 K-weighting filter.
    // Stage 1: High-shelf pre-filter (simulating acoustic head response).
    final stage1 = _BiquadFilter.kWeightingPreFilter(sampleRate.toDouble());
    final preFiltered = Float32List(samples.length);
    for (int i = 0; i < samples.length; i++) {
      preFiltered[i] = stage1.process(samples[i]);
    }

    // Stage 2: RLB high-pass filter (simulating human hearing low-end roll-off).
    final stage2 = _BiquadFilter.kWeightingRlbFilter(sampleRate.toDouble());
    final kWeighted = Float32List(samples.length);
    for (int i = 0; i < samples.length; i++) {
      kWeighted[i] = stage2.process(preFiltered[i]);
    }

    // 3. Block energy calculation (400 ms rectangular window, 75% overlap / 100 ms hop).
    final windowSize = (0.400 * sampleRate).round();
    final hopSize = (0.100 * sampleRate).round();

    if (kWeighted.length < windowSize) {
      // Audio is shorter than 400 ms: calculate un-gated mean square over all available samples.
      double sumSq = 0.0;
      for (int i = 0; i < kWeighted.length; i++) {
        sumSq += kWeighted[i] * kWeighted[i];
      }
      final meanSq = sumSq / kWeighted.length;
      final lufs = meanSq > 1e-12
          ? -0.691 + (10.0 * math.log(meanSq) / math.ln10)
          : -70.0;
      return LoudnessMeasurement(
        integratedLufs: lufs.clamp(-70.0, 10.0),
        peakLinear: peak,
      );
    }

    final blockCount = ((kWeighted.length - windowSize) ~/ hopSize) + 1;
    final blockEnergies = Float64List(blockCount);
    final blockLoudnesses = Float64List(blockCount);

    for (int j = 0; j < blockCount; j++) {
      final start = j * hopSize;
      final end = start + windowSize;
      double sumSq = 0.0;
      for (int i = start; i < end; i++) {
        sumSq += kWeighted[i] * kWeighted[i];
      }
      final energy = sumSq / windowSize;
      blockEnergies[j] = energy;
      blockLoudnesses[j] = energy > 1e-12
          ? -0.691 + (10.0 * math.log(energy) / math.ln10)
          : -100.0;
    }

    // 4. Absolute threshold gating (-70.0 LKFS).
    double absSumEnergy = 0.0;
    int absCount = 0;
    for (int j = 0; j < blockCount; j++) {
      if (blockLoudnesses[j] > -70.0) {
        absSumEnergy += blockEnergies[j];
        absCount++;
      }
    }

    if (absCount == 0) {
      return LoudnessMeasurement(integratedLufs: -70.0, peakLinear: peak);
    }

    // 5. Relative threshold gating: 10 LU below the un-gated absolute energy average.
    final absAvgEnergy = absSumEnergy / absCount;
    final relThreshold =
        -0.691 + (10.0 * math.log(absAvgEnergy) / math.ln10) - 10.0;

    double relSumEnergy = 0.0;
    int relCount = 0;
    for (int j = 0; j < blockCount; j++) {
      if (blockLoudnesses[j] > -70.0 && blockLoudnesses[j] > relThreshold) {
        relSumEnergy += blockEnergies[j];
        relCount++;
      }
    }

    if (relCount == 0) {
      return LoudnessMeasurement(integratedLufs: -70.0, peakLinear: peak);
    }

    final finalEnergy = relSumEnergy / relCount;
    final integratedLufs = finalEnergy > 1e-12
        ? -0.691 + (10.0 * math.log(finalEnergy) / math.ln10)
        : -70.0;

    return LoudnessMeasurement(
      integratedLufs: integratedLufs.clamp(-70.0, 10.0),
      peakLinear: peak,
    );
  }
}

/// Direct Form II Transposed biquad filter.
class _BiquadFilter {
  _BiquadFilter({
    required this.b0,
    required this.b1,
    required this.b2,
    required this.a1,
    required this.a2,
  });

  /// Factory constructing the ITU-R BS.1770 Stage 1 High-Shelf pre-filter.
  ///
  /// Target parameters: f0 = 1681.97 Hz, Gain = +3.9998 dB, Q = 0.7071.
  factory _BiquadFilter.kWeightingPreFilter(double sampleRate) {
    const f0 = 1681.974447;
    const gainDb = 3.9998438;

    final v0 = math.pow(10.0, gainDb / 20.0).toDouble();
    final omega0 = 2.0 * math.pi * f0 / sampleRate;
    final k = math.tan(omega0 / 2.0);
    final k2 = k * k;

    final a0 = 1.0 + (math.sqrt(2.0) * k) + k2;
    final b0 = (v0 + (math.sqrt(2.0 * v0) * k) + k2) / a0;
    final b1 = (2.0 * (k2 - v0)) / a0;
    final b2 = (v0 - (math.sqrt(2.0 * v0) * k) + k2) / a0;
    final a1 = (2.0 * (k2 - 1.0)) / a0;
    final a2 = (1.0 - (math.sqrt(2.0) * k) + k2) / a0;

    return _BiquadFilter(b0: b0, b1: b1, b2: b2, a1: a1, a2: a2);
  }

  /// Factory constructing the ITU-R BS.1770 Stage 2 RLB High-Pass filter.
  ///
  /// Target parameters: f0 = 38.135 Hz, Q = 0.5003.
  factory _BiquadFilter.kWeightingRlbFilter(double sampleRate) {
    const f0 = 38.13547;
    const q = 0.5003270373253953;

    final omega0 = 2.0 * math.pi * f0 / sampleRate;
    final k = math.tan(omega0 / 2.0);
    final k2 = k * k;

    final a0 = 1.0 + (k / q) + k2;
    final b0 = 1.0 / a0;
    final b1 = -2.0 / a0;
    final b2 = 1.0 / a0;
    final a1 = (2.0 * (k2 - 1.0)) / a0;
    final a2 = (1.0 - (k / q) + k2) / a0;

    return _BiquadFilter(b0: b0, b1: b1, b2: b2, a1: a1, a2: a2);
  }

  final double b0;
  final double b1;
  final double b2;
  final double a1;
  final double a2;

  double _s1 = 0.0;
  double _s2 = 0.0;

  /// Filters a single sample using Direct Form II Transposed.
  double process(double x) {
    final y = (b0 * x) + _s1;
    _s1 = (b1 * x) - (a1 * y) + _s2;
    _s2 = (b2 * x) - (a2 * y);
    return y;
  }
}

class _DecodedPcm {
  const _DecodedPcm({required this.samples, required this.sampleRate});

  final Float32List samples;
  final int sampleRate;
}

/// Reads uncompressed PCM from a WAV file into normalized float samples (-1.0 to 1.0).
_DecodedPcm _readMonoPcm16(File file) {
  if (!file.existsSync()) {
    return _DecodedPcm(
      samples: Float32List(0),
      sampleRate: AudioLoudnessAnalyzer.kAnalysisSampleRate,
    );
  }

  final bytes = file.readAsBytesSync();
  if (bytes.length < 44) {
    return _DecodedPcm(
      samples: Float32List(0),
      sampleRate: AudioLoudnessAnalyzer.kAnalysisSampleRate,
    );
  }

  var offset = 12;
  var sampleRate = AudioLoudnessAnalyzer.kAnalysisSampleRate;
  var dataOffset = -1;
  var dataSize = 0;
  var channels = 1;
  var bitsPerSample = 16;

  while (offset + 8 <= bytes.length) {
    final chunkId = String.fromCharCodes(bytes.sublist(offset, offset + 4));
    final chunkSize = ByteData.sublistView(
      bytes,
      offset + 4,
      offset + 8,
    ).getUint32(0, Endian.little);
    final chunkData = offset + 8;
    if (chunkId == 'fmt ' && chunkSize >= 16) {
      channels = ByteData.sublistView(
        bytes,
        chunkData + 2,
        chunkData + 4,
      ).getUint16(0, Endian.little);
      sampleRate = ByteData.sublistView(
        bytes,
        chunkData + 4,
        chunkData + 8,
      ).getUint32(0, Endian.little);
      bitsPerSample = ByteData.sublistView(
        bytes,
        chunkData + 14,
        chunkData + 16,
      ).getUint16(0, Endian.little);
    } else if (chunkId == 'data') {
      dataOffset = chunkData;
      dataSize = chunkSize;
      break;
    }
    offset = chunkData + chunkSize;
  }

  if (dataOffset == -1 || bitsPerSample != 16) {
    return _DecodedPcm(samples: Float32List(0), sampleRate: sampleRate);
  }

  final availableBytes = math.min(dataSize, bytes.length - dataOffset);
  final totalSamples = availableBytes ~/ 2;
  final frameCount = totalSamples ~/ math.max(1, channels);
  final out = Float32List(frameCount);

  final byteData = ByteData.sublistView(
    bytes,
    dataOffset,
    dataOffset + (frameCount * channels * 2),
  );
  for (var i = 0; i < frameCount; i++) {
    if (channels == 1) {
      final sampleInt16 = byteData.getInt16(i * 2, Endian.little);
      out[i] = sampleInt16 / 32768.0;
    } else {
      // Average stereo channels to mono
      double sum = 0.0;
      for (var ch = 0; ch < channels; ch++) {
        sum += byteData.getInt16((i * channels + ch) * 2, Endian.little);
      }
      out[i] = (sum / channels) / 32768.0;
    }
  }

  return _DecodedPcm(samples: out, sampleRate: sampleRate);
}
