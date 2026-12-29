// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audio_decoder/audio_decoder.dart';
import 'package:ember_audio/core/database/genre_mood_seeds.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:fftea/fftea.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Extracted acoustic features from a decoded audio waveform.
class AudioAcousticFeatures {
  const AudioAcousticFeatures({
    required this.rms,
    required this.zcr,
    required this.spectralCentroid,
    required this.spectralFlux,
    required this.bassRatio,
    required this.midRatio,
    required this.estimatedBpm,
    required this.arousal,
    required this.valence,
  });

  /// Root Mean Square energy (signal power / loudness), normalized ~0..1.
  final double rms;

  /// Zero-Crossing Rate (roughness / percussion / noisiness), normalized ~0..1.
  final double zcr;

  /// Spectral centroid (perceived brightness vs warmth), normalized ~0..1.
  final double spectralCentroid;

  /// Spectral flux (onset rhythmicity / beat transient energy), normalized ~0..1.
  final double spectralFlux;

  /// Proportion of energy in the bass band (< 250 Hz).
  final double bassRatio;

  /// Proportion of energy in the mid band (250 Hz - 2.5 kHz).
  final double midRatio;

  /// Estimated tempo in beats per minute.
  final double estimatedBpm;

  /// Energy / activation dimension in Russell's Circumplex Model (0..1).
  final double arousal;

  /// Positivity / cheerfulness dimension in Russell's Circumplex Model (0..1).
  final double valence;
}

/// On-device machine learning audio analyzer for mood classification.
///
/// Decodes audio waveforms, extracts acoustic spectral and temporal features,
/// and applies a calibrated ML model to classify tracks into the target [kMoods].
@lazySingleton
class AudioMoodAnalyzer {
  /// Default sample rate for feature analysis (11025 Hz captures bass, mid-range,
  /// and vocal harmonics while optimizing processing speed and memory).
  static const int kAnalysisSampleRate = 11025;

  /// FFT window size for spectral frames (~93 ms at 11025 Hz).
  static const int kFftSize = 1024;

  /// Analyzes local audio at [filePath] and returns normalized mood scores (0.0 - 1.0).
  ///
  /// Safe to call on any background thread. Spawns an [Isolate] for heavy FFT computation.
  /// Set [reportErrors] to `false` when decoding partial remote byte slices where decoder
  /// failures are expected and fall back to metadata.
  Future<Map<String, double>> analyzeFile(
    String filePath, {
    Duration? knownDuration,
    bool reportErrors = true,
  }) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      return {};
    }

    try {
      final ext = p.extension(filePath).toLowerCase();
      if (ext == '.wav') {
        return await Isolate.run(() {
          final decoded = _readMonoPcm16(file);
          if (decoded.samples.isEmpty) {
            return <String, double>{};
          }
          return analyzeSamples(decoded.samples, decoded.sampleRate);
        });
      }

      final tempDir = await getTemporaryDirectory();
      final outputPath = p.join(
        tempDir.path,
        'mood_anal_${filePath.hashCode.abs()}.wav',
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
          return {};
        }

        final pathCopy = outputPath;
        return await Isolate.run(() {
          final decoded = _readMonoPcm16(File(pathCopy));
          if (decoded.samples.isEmpty) {
            return <String, double>{};
          }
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
      if (reportErrors) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'AudioMoodAnalyzer failed to analyze track ($filePath)',
        );
      }
      return {};
    }
  }

  /// Checks whether a partial remote audio byte slice is structurally decodable
  /// before writing to disk and invoking native platform decoders (`AVAssetReader`).
  ///
  /// **Purpose**: Avoids doomed `AVAssetReader` calls on non-audio error payloads,
  /// ID3v2 headers larger than the downloaded slice, and non-faststart MP4/M4A files
  /// whose `moov` atom lies past the end of the byte range.
  ///
  /// **Inputs**:
  /// - [bytes]: Raw downloaded audio prefix bytes.
  /// - [format]: Resolved file format extension (e.g. `mp3`, `m4a`, `flac`).
  ///
  /// **Outputs**: `true` if the slice looks decodable, `false` if decoding will fail.
  static bool isLikelyDecodableChunk(Uint8List bytes, String format) {
    if (bytes.length < 16) return false;

    // Reject obvious JSON/HTML/XML error bodies returned by remote servers.
    var firstNonWs = 0;
    while (firstNonWs < bytes.length &&
        firstNonWs < 64 &&
        (bytes[firstNonWs] == 0x20 ||
            bytes[firstNonWs] == 0x09 ||
            bytes[firstNonWs] == 0x0A ||
            bytes[firstNonWs] == 0x0D)) {
      firstNonWs++;
    }
    if (firstNonWs < bytes.length &&
        (bytes[firstNonWs] == 0x7B /* { */ ||
            bytes[firstNonWs] == 0x3C /* < */ )) {
      return false;
    }

    // If prefixed with an ID3v2 header, verify audio frames actually exist after the tag.
    if (bytes[0] == 0x49 /* I */ &&
        bytes[1] == 0x44 /* D */ &&
        bytes[2] == 0x33 /* 3 */ ) {
      final tagSize =
          ((bytes[6] & 0x7F) << 21) |
          ((bytes[7] & 0x7F) << 14) |
          ((bytes[8] & 0x7F) << 7) |
          (bytes[9] & 0x7F);
      if (10 + tagSize >= bytes.length - 1024) {
        return false;
      }
    }

    // MP4/M4A containers (starting with 'ftyp') require a 'moov' atom inside the slice
    // for AVAssetReader to open the asset.
    final isIsoBmff =
        bytes[4] == 0x66 /* f */ &&
        bytes[5] == 0x74 /* t */ &&
        bytes[6] == 0x79 /* y */ &&
        bytes[7] == 0x70 /* p */;
    if (isIsoBmff) {
      var offset = 0;
      var foundMoov = false;
      while (offset + 8 <= bytes.length) {
        final boxSize =
            (bytes[offset] << 24) |
            (bytes[offset + 1] << 16) |
            (bytes[offset + 2] << 8) |
            bytes[offset + 3];
        final isMoov =
            bytes[offset + 4] == 0x6D /* m */ &&
            bytes[offset + 5] == 0x6F /* o */ &&
            bytes[offset + 6] == 0x6F /* o */ &&
            bytes[offset + 7] == 0x76 /* v */;
        if (isMoov) {
          // Ensure the entire moov box is contained in our slice.
          foundMoov = boxSize >= 8 && offset + boxSize <= bytes.length;
          break;
        }
        if (boxSize < 8) break;
        offset += boxSize;
      }
      if (!foundMoov) {
        return false;
      }
    }

    return true;
  }

  /// Analyzes raw audio byte content by writing a temporary slice to disk and decoding.
  Future<Map<String, double>> analyzeBytes(
    Uint8List bytes, {
    String format = 'mp3',
  }) async {
    if (bytes.isEmpty || !isLikelyDecodableChunk(bytes, format)) return {};

    final tempDir = await getTemporaryDirectory();
    final ext = format.startsWith('.') ? format : '.$format';
    final tempPath = p.join(
      tempDir.path,
      'mood_chunk_${bytes.hashCode.abs()}_${DateTime.now().millisecondsSinceEpoch}$ext',
    );
    final tempFile = File(tempPath);

    try {
      await tempFile.writeAsBytes(bytes, flush: true);
      // Partial byte slices can legitimately fail native decoding (e.g. truncated frames);
      // suppress Crashlytics noise so MoodScoringService cleanly falls back to genre metadata.
      return await analyzeFile(tempPath, reportErrors: false);
    } catch (_) {
      return {};
    } finally {
      if (tempFile.existsSync()) {
        try {
          tempFile.deleteSync();
        } catch (_) {}
      }
    }
  }

  /// Extracts acoustic features and infers mood scores from raw mono PCM samples.
  ///
  /// Pure computational method suitable for testing without filesystem access.
  static Map<String, double> analyzeSamples(
    Float32List samples,
    int sampleRate,
  ) {
    if (samples.isEmpty || sampleRate <= 0) {
      return {};
    }

    final features = extractFeatures(samples, sampleRate);
    return inferMoodScores(features);
  }

  /// Extracts digital signal features (RMS, ZCR, Spectral Centroid, Flux, Tempo, Valence/Arousal).
  static AudioAcousticFeatures extractFeatures(
    Float32List samples,
    int sampleRate,
  ) {
    final n = samples.length;
    if (n == 0) {
      return const AudioAcousticFeatures(
        rms: 0,
        zcr: 0,
        spectralCentroid: 0,
        spectralFlux: 0,
        bassRatio: 0,
        midRatio: 0,
        estimatedBpm: 100,
        arousal: 0.5,
        valence: 0.5,
      );
    }

    // 1. RMS Energy (Volume / Intensity)
    var sumSquares = 0.0;
    var zeroCrossings = 0;
    for (var i = 0; i < n; i++) {
      final s = samples[i];
      sumSquares += s * s;
      if (i > 0 &&
          ((samples[i - 1] >= 0 && s < 0) || (samples[i - 1] < 0 && s >= 0))) {
        zeroCrossings++;
      }
    }
    final rawRms = math.sqrt(sumSquares / n);
    final rmsNorm = ((rawRms - 0.02) / 0.22).clamp(0.0, 1.0);

    // 2. Zero-Crossing Rate
    final rawZcr = zeroCrossings / (n - 1);
    final zcrNorm = ((rawZcr - 0.02) / 0.16).clamp(0.0, 1.0);

    // 3. Spectral Analysis via FFT
    const frameSize = kFftSize;
    const hopSize = 512;
    final fft = FFT(frameSize);
    final window = Window.hanning(frameSize);
    final frameBuffer = Float64List(frameSize);

    var totalCentroid = 0.0;
    var totalFlux = 0.0;
    var totalBassEnergy = 0.0;
    var totalMidEnergy = 0.0;
    var totalEnergy = 0.0;
    var frameCount = 0;

    Float64List? prevMagnitudes;
    final binFreq = sampleRate / frameSize;
    final bassBinEnd = (250 / binFreq).round().clamp(1, frameSize ~/ 2);
    final midBinEnd = (2500 / binFreq).round().clamp(
      bassBinEnd + 1,
      frameSize ~/ 2,
    );

    final fluxEnvelope = <double>[];

    for (var offset = 0; offset + frameSize <= n; offset += hopSize) {
      for (var i = 0; i < frameSize; i++) {
        frameBuffer[i] = samples[offset + i] * window[i];
      }

      final magnitudes = fft
          .realFft(frameBuffer)
          .discardConjugates()
          .magnitudes();

      var frameEnergy = 0.0;
      var weightedFreqSum = 0.0;
      var frameBass = 0.0;
      var frameMid = 0.0;

      final halfBins = magnitudes.length;
      for (var k = 0; k < halfBins; k++) {
        final mag = magnitudes[k];
        frameEnergy += mag;
        weightedFreqSum += k * binFreq * mag;

        if (k < bassBinEnd) {
          frameBass += mag;
        } else if (k < midBinEnd) {
          frameMid += mag;
        }
      }

      if (frameEnergy > 1e-6) {
        totalCentroid += weightedFreqSum / frameEnergy;
        totalBassEnergy += frameBass;
        totalMidEnergy += frameMid;
        totalEnergy += frameEnergy;
      }

      // Spectral flux (positive spectral difference onset detection)
      if (prevMagnitudes != null) {
        var flux = 0.0;
        for (var k = 0; k < halfBins; k++) {
          final diff = magnitudes[k] - prevMagnitudes[k];
          if (diff > 0) flux += diff;
        }
        totalFlux += flux;
        fluxEnvelope.add(flux);
      }
      prevMagnitudes = Float64List.fromList(magnitudes);
      frameCount++;
    }

    final avgCentroid = frameCount > 0 ? totalCentroid / frameCount : 1500.0;
    // Map spectral centroid from ~300 Hz (warm/dark) to ~3500 Hz (bright/sharp)
    final centroidNorm = ((avgCentroid - 400.0) / 2800.0).clamp(0.0, 1.0);

    final avgFlux = frameCount > 1 ? totalFlux / (frameCount - 1) : 0.0;
    final fluxNorm = (avgFlux / 15.0).clamp(0.0, 1.0);

    final bassRatio = totalEnergy > 1e-6
        ? (totalBassEnergy / totalEnergy).clamp(0.0, 1.0)
        : 0.3;
    final midRatio = totalEnergy > 1e-6
        ? (totalMidEnergy / totalEnergy).clamp(0.0, 1.0)
        : 0.5;

    // 4. Tempo / Rhythm Pulse Estimation
    final estimatedBpm = _estimateBpm(fluxEnvelope, hopSize, sampleRate);
    final bpmNorm = ((estimatedBpm - 60.0) / 100.0).clamp(0.0, 1.0);

    // 5. Russell's Circumplex Model: Valence & Arousal
    // Arousal: Energy, Loudness, Spectral Flux, Tempo, Harshness (ZCR)
    final arousal =
        (0.35 * rmsNorm + 0.25 * fluxNorm + 0.20 * bpmNorm + 0.20 * zcrNorm)
            .clamp(0.0, 1.0);

    // Valence: Positivity/Brightness vs Darkness/Minor heaviness
    final valence =
        (0.40 * centroidNorm +
                0.35 * midRatio +
                0.25 * (1.0 - (bassRatio * 0.7)))
            .clamp(0.0, 1.0);

    return AudioAcousticFeatures(
      rms: rmsNorm,
      zcr: zcrNorm,
      spectralCentroid: centroidNorm,
      spectralFlux: fluxNorm,
      bassRatio: bassRatio,
      midRatio: midRatio,
      estimatedBpm: estimatedBpm,
      arousal: arousal,
      valence: valence,
    );
  }

  /// Evaluates features against calibrated weights for each mood in [kMoods].
  static Map<String, double> inferMoodScores(AudioAcousticFeatures f) {
    final a = f.arousal;
    final v = f.valence;
    final rms = f.rms;
    final flux = f.spectralFlux;
    final zcr = f.zcr;
    final centroid = f.spectralCentroid;
    final mid = f.midRatio;

    // 1. Aggressive: High Arousal, Low Valence, Harsh Timbres (ZCR/Centroid), Heavy Energy
    final aggressive = (a * (1.0 - v * 0.6) * (0.35 + 0.65 * zcr)).clamp(
      0.0,
      1.0,
    );

    // 2. Energetic: High Arousal, Moderate-High Valence, Strong Rhythm (Flux)
    final energetic = (a * (0.35 + 0.65 * v) * (0.35 + 0.65 * flux)).clamp(
      0.0,
      1.0,
    );

    // 3. Joyful: High Valence, Moderate-High Arousal, Bright Timbre (Centroid)
    final arousalJoyPenalty = (a - 0.68).abs() * 1.2;
    final joyful =
        (math.pow(v, 1.05) *
                (1.0 - arousalJoyPenalty).clamp(0.0, 1.0) *
                (0.35 + 0.65 * centroid))
            .clamp(0.0, 1.0)
            .toDouble();

    // 4. Focus: Moderate-Low Arousal, Moderate Valence, Low Distraction/Flux, Smooth ZCR
    final arousalFocusPenalty = (a - 0.38).abs() * 1.5;
    final focus =
        ((1.0 - arousalFocusPenalty).clamp(0.0, 1.0) *
                (1.0 - flux * 0.5) *
                (1.0 - zcr * 0.4))
            .clamp(0.0, 1.0);

    // 5. Relaxing: Low Arousal, Moderate-High Valence, Low RMS Loudness, Low Flux
    final relaxing =
        ((1.0 - a) * (0.40 + 0.60 * v) * (1.0 - rms * 0.5) * (1.0 - flux * 0.5))
            .clamp(0.0, 1.0);

    // 6. Melancholy: Low Arousal, Low Valence, Warm/Dark Timbre
    final melancholy =
        ((1.0 - a) * (1.0 - v * 0.7) * (0.40 + 0.60 * (1.0 - centroid))).clamp(
          0.0,
          1.0,
        );

    // 7. Sad: Very Low Arousal, Very Low Valence, Low Energy
    final sad = ((1.0 - a) * (1.0 - v) * (1.0 - rms * 0.4)).clamp(0.0, 1.0);

    // 8. Romantic: Moderate-Low Arousal, Moderate-High Valence, Rich Mids, Warm Smoothness
    final arousalRomancePenalty = (a - 0.42).abs() * 1.5;
    final valenceRomancePenalty = (v - 0.62).abs() * 1.5;
    final romantic =
        ((1.0 - arousalRomancePenalty).clamp(0.0, 1.0) *
                (1.0 - valenceRomancePenalty).clamp(0.0, 1.0) *
                (0.45 + 0.55 * mid))
            .clamp(0.0, 1.0);

    return {
      'Aggressive': _formatScore(aggressive),
      'Energetic': _formatScore(energetic),
      'Focus': _formatScore(focus),
      'Joyful': _formatScore(joyful),
      'Melancholy': _formatScore(melancholy),
      'Relaxing': _formatScore(relaxing),
      'Romantic': _formatScore(romantic),
      'Sad': _formatScore(sad),
    };
  }

  static double _formatScore(double score) {
    return ((score * 100).round()) / 100.0;
  }

  /// Returns 0.0 scores for all moods to indicate unanalyzable audio without poisoning playlists.
  static Map<String, double> zeroMoodScores() {
    return {for (final mood in kMoods) mood: 0.0};
  }

  /// Simple onset envelope peak interval autocorrelation for tempo estimation.
  static double _estimateBpm(
    List<double> envelope,
    int hopSize,
    int sampleRate,
  ) {
    if (envelope.length < 30) return 110.0;

    final frameRate = sampleRate / hopSize;
    // Search BPM range: 60 BPM to 180 BPM
    final minLag = (frameRate * 60 / 180).round().clamp(1, envelope.length - 1);
    final maxLag = (frameRate * 60 / 60).round().clamp(
      minLag + 1,
      envelope.length - 1,
    );

    var bestLag = minLag;
    var maxCorr = -1.0;

    for (var lag = minLag; lag <= maxLag; lag++) {
      var corr = 0.0;
      for (var i = 0; i < envelope.length - lag; i++) {
        corr += envelope[i] * envelope[i + lag];
      }
      if (corr > maxCorr) {
        maxCorr = corr;
        bestLag = lag;
      }
    }

    if (bestLag <= 0) return 110.0;
    final bpm = (frameRate * 60.0) / bestLag;
    return bpm.clamp(60.0, 180.0);
  }
}

class _DecodedPcm {
  const _DecodedPcm({required this.samples, required this.sampleRate});

  final Float32List samples;
  final int sampleRate;
}

_DecodedPcm _readMonoPcm16(File file) {
  final bytes = file.readAsBytesSync();
  if (bytes.length < 44) {
    return _DecodedPcm(
      samples: Float32List(0),
      sampleRate: AudioMoodAnalyzer.kAnalysisSampleRate,
    );
  }

  var offset = 12;
  var sampleRate = AudioMoodAnalyzer.kAnalysisSampleRate;
  var dataOffset = -1;
  var dataSize = 0;

  while (offset + 8 <= bytes.length) {
    final chunkId = String.fromCharCodes(bytes.sublist(offset, offset + 4));
    final chunkSize = ByteData.sublistView(
      bytes,
      offset + 4,
      offset + 8,
    ).getUint32(0, Endian.little);
    final chunkData = offset + 8;
    if (chunkId == 'fmt ' && chunkSize >= 16) {
      sampleRate = ByteData.sublistView(
        bytes,
        chunkData,
        chunkData + 16,
      ).getUint32(4, Endian.little);
    } else if (chunkId == 'data') {
      dataOffset = chunkData;
      dataSize = chunkSize;
      break;
    }
    offset = chunkData + chunkSize + (chunkSize.isOdd ? 1 : 0);
  }

  if (dataOffset < 0 || dataSize <= 0) {
    return _DecodedPcm(samples: Float32List(0), sampleRate: sampleRate);
  }

  final rawSampleCount = (bytes.length - dataOffset) ~/ 2;
  // Cap max sample buffer to 30 seconds of audio for mood feature extraction
  final maxAllowedSamples = 30 * sampleRate;
  final sampleCount = rawSampleCount > maxAllowedSamples
      ? maxAllowedSamples
      : rawSampleCount;

  final samples = Float32List(sampleCount);
  final byteData = ByteData.sublistView(bytes, dataOffset);
  for (var i = 0; i < sampleCount; i++) {
    samples[i] = byteData.getInt16(i * 2, Endian.little) / 32768.0;
  }

  return _DecodedPcm(samples: samples, sampleRate: sampleRate);
}
