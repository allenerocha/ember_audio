// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:ember_audio/features/player/data/audio_loudness_analyzer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AudioLoudnessAnalyzer', () {
    const sampleRate = 22050;

    Float32List generateSineWave({
      required double frequencyHz,
      required double amplitude,
      required double durationSeconds,
      int rate = sampleRate,
    }) {
      final totalSamples = (durationSeconds * rate).round();
      final samples = Float32List(totalSamples);
      for (int i = 0; i < totalSamples; i++) {
        final t = i / rate;
        samples[i] = amplitude * math.sin(2 * math.pi * frequencyHz * t);
      }
      return samples;
    }

    test('analyzes full-scale 1 kHz sine wave accurately close to -3 dB LUFS', () {
      // A 1 kHz full scale sine wave has an RMS of 1/sqrt(2) ≈ 0.7071 (-3.01 dBFS).
      // K-weighting has slight pre-filter boost at 1 kHz (~0.3 dB), bringing it around -3.0 LUFS.
      final sineWave = generateSineWave(
        frequencyHz: 1000.0,
        amplitude: 1.0,
        durationSeconds: 2.0,
      );

      final result = AudioLoudnessAnalyzer.analyzeSamples(sineWave, sampleRate);

      expect(result.peakLinear, closeTo(1.0, 0.01));
      expect(result.peakDbfs, closeTo(0.0, 0.1));
      expect(result.integratedLufs, closeTo(-3.0, 1.0));
      expect(result.replayGainDb, closeTo(-15.0, 1.0));
    });

    test('silence produces minimum -70.0 LUFS and zero peak', () {
      final silence = Float32List(sampleRate * 2);

      final result = AudioLoudnessAnalyzer.analyzeSamples(silence, sampleRate);

      expect(result.integratedLufs, equals(-70.0));
      expect(result.peakLinear, equals(0.0));
      expect(result.peakDbfs, equals(-100.0));
    });

    test(
      'halving amplitude reduces integrated loudness by approximately 6 dB',
      () {
        final fullSine = generateSineWave(
          frequencyHz: 1000.0,
          amplitude: 1.0,
          durationSeconds: 2.0,
        );
        final halfSine = generateSineWave(
          frequencyHz: 1000.0,
          amplitude: 0.5,
          durationSeconds: 2.0,
        );

        final fullResult = AudioLoudnessAnalyzer.analyzeSamples(
          fullSine,
          sampleRate,
        );
        final halfResult = AudioLoudnessAnalyzer.analyzeSamples(
          halfSine,
          sampleRate,
        );

        expect(halfResult.peakLinear, closeTo(0.5, 0.01));
        expect(
          fullResult.integratedLufs - halfResult.integratedLufs,
          closeTo(6.0, 0.5),
        );
      },
    );

    test('ITU-R BS.1770 gating ignores trailing silence', () {
      // 2 seconds of 1 kHz tone followed by 4 seconds of silence
      final tone = generateSineWave(
        frequencyHz: 1000.0,
        amplitude: 0.8,
        durationSeconds: 2.0,
      );
      final combined = Float32List(sampleRate * 6);
      combined.setRange(0, tone.length, tone);

      final toneResult = AudioLoudnessAnalyzer.analyzeSamples(tone, sampleRate);
      final gatedResult = AudioLoudnessAnalyzer.analyzeSamples(
        combined,
        sampleRate,
      );

      // Gating should ensure trailing silence does not drag down the integrated loudness
      expect(
        gatedResult.integratedLufs,
        closeTo(toneResult.integratedLufs, 0.5),
      );
    });

    test(
      'handles short audio (< 400ms window size) gracefully without errors',
      () {
        final shortTone = generateSineWave(
          frequencyHz: 440.0,
          amplitude: 0.5,
          durationSeconds: 0.15, // 150 ms
        );

        final result = AudioLoudnessAnalyzer.analyzeSamples(
          shortTone,
          sampleRate,
        );

        expect(result.peakLinear, closeTo(0.5, 0.01));
        expect(result.integratedLufs, isNot(equals(-70.0)));
      },
    );

    test('handles empty or zero sample rate gracefully', () {
      final emptyResult = AudioLoudnessAnalyzer.analyzeSamples(
        Float32List(0),
        sampleRate,
      );
      expect(emptyResult.integratedLufs, equals(-70.0));
      expect(emptyResult.peakLinear, equals(0.0));

      final zeroRateResult = AudioLoudnessAnalyzer.analyzeSamples(
        Float32List(100),
        0,
      );
      expect(zeroRateResult.integratedLufs, equals(-70.0));
      expect(zeroRateResult.peakLinear, equals(0.0));
    });
  });
}
