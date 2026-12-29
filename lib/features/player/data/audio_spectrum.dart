// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fftea/fftea.dart';

/// Builds log-spaced frequency bands from a mono PCM window using FFT.
class AudioSpectrum {
  /// Creates a spectrum analyzer for [fftSize] sample windows.
  AudioSpectrum({this.fftSize = 2048, this.bandCount = 32})
    : _fft = FFT(fftSize),
      _window = Window.hanning(fftSize),
      _input = Float64List(fftSize);

  /// FFT window size (power of two recommended).
  final int fftSize;

  /// Number of visualizer bands to emit.
  final int bandCount;

  final FFT _fft;
  final Float64List _window;
  final Float64List _input;
  final List<double> _smoothed = [];
  double _peakMax = 1.0;

  /// Analyzes mono PCM around [sampleIndex] and returns [bandCount] values in `0..1`.
  List<double> bandsAt({
    required Float32List mono,
    required int sampleRate,
    required int sampleIndex,
  }) {
    if (mono.isEmpty || sampleRate <= 0) {
      return List<double>.filled(bandCount, 0);
    }

    final start = sampleIndex - (fftSize ~/ 2);
    for (var i = 0; i < fftSize; i++) {
      final index = start + i;
      final sample = (index < 0 || index >= mono.length) ? 0.0 : mono[index];
      _input[i] = sample * _window[i];
    }

    final frequencies = _fft.realFft(_input).discardConjugates().magnitudes();
    final bands = magnitudesToLogBands(
      magnitudes: frequencies,
      bandCount: bandCount,
      currentPeakMax: _peakMax,
    );
    _peakMax = bands.peakMax;
    return _smooth(bands.values);
  }

  /// Time-domain amplitudes from the PCM window (for waveform style).
  List<double> waveformAt({
    required Float32List mono,
    required int sampleIndex,
    int points = 64,
  }) {
    if (mono.isEmpty) {
      return List<double>.filled(points, 0);
    }
    final maxStart = mono.isEmpty ? 0 : mono.length - 1;
    final start = sampleIndex.clamp(0, maxStart);
    final end = math.min(mono.length, start + fftSize);
    final length = math.max(1, end - start);
    final result = List<double>.filled(points, 0);
    for (var i = 0; i < points; i++) {
      final from = start + ((i * length) ~/ points);
      final to = math.min(end, start + (((i + 1) * length) ~/ points));
      final segmentEnd = to <= from ? from + 1 : to;
      var peak = 0.0;
      for (var j = from; j < segmentEnd && j < mono.length; j++) {
        final value = mono[j].abs();
        if (value > peak) {
          peak = value;
        }
      }
      result[i] = peak.clamp(0.0, 1.0);
    }
    return _smooth(result);
  }

  List<double> _smooth(List<double> next) {
    if (_smoothed.length != next.length) {
      _smoothed
        ..clear()
        ..addAll(next);
      return List<double>.from(_smoothed);
    }
    const alpha = 0.45;
    for (var i = 0; i < next.length; i++) {
      _smoothed[i] = (_smoothed[i] * (1 - alpha)) + (next[i] * alpha);
    }
    return List<double>.from(_smoothed);
  }

  /// Resets smoothing and dynamic normalization peak state (call when switching tracks).
  void reset() {
    _smoothed.clear();
    _peakMax = 1.0;
  }
}

/// Container for computed log bands and peak history.
class LogBandsResult {
  const LogBandsResult(this.values, this.peakMax);
  final List<double> values;
  final double peakMax;
}

/// Converts FFT magnitudes into [bandCount] log-spaced bands normalized to `0..1`.
LogBandsResult magnitudesToLogBands({
  required Float64List magnitudes,
  required int bandCount,
  double currentPeakMax = 1.0,
}) {
  if (magnitudes.isEmpty || bandCount <= 0) {
    return LogBandsResult(List<double>.filled(bandCount, 0), currentPeakMax);
  }

  // Skip DC bin.
  final usable = math.max(1, magnitudes.length - 1);
  final bands = List<double>.filled(bandCount, 0);
  for (var i = 0; i < bandCount; i++) {
    final startRatio = i / bandCount;
    final endRatio = (i + 1) / bandCount;
    // Logarithmic spacing across usable bins.
    final start = (1 + math.pow(usable, startRatio).floor()).clamp(
      1,
      magnitudes.length - 1,
    );
    var end = (1 + math.pow(usable, endRatio).floor()).clamp(
      start + 1,
      magnitudes.length,
    );
    if (end <= start) {
      end = math.min(magnitudes.length, start + 1);
    }
    var energy = 0.0;
    final count = end - start;
    for (var j = start; j < end; j++) {
      energy += magnitudes[j] * magnitudes[j];
    }
    final rms = math.sqrt(energy / math.max(count, 1));
    // Compress dynamic range for display.
    bands[i] = math.sqrt(rms).clamp(0.0, 1.0);
  }

  var peak = 0.0;
  for (final value in bands) {
    if (value > peak) {
      peak = value;
    }
  }

  // Dynamic peak normalization inspired by VLC visualization normalization.
  // Smoothly tracks peak amplitudes using an exponential decay to preserve
  // dynamic nuances while preventing clipping/maxing out during loud passages.
  final updatedPeakMax = math.max(currentPeakMax * 0.96, peak);
  final scale = updatedPeakMax > 0.01 ? updatedPeakMax : 1.0;

  for (var i = 0; i < bands.length; i++) {
    final norm = (bands[i] / scale).clamp(0.0, 1.5);
    // Soft saturation curve: norm / sqrt(1 + norm^2) compresses high values smoothly
    bands[i] = (norm / math.sqrt(1.0 + norm * norm)).clamp(0.0, 1.0);
  }
  return LogBandsResult(bands, updatedPeakMax);
}
