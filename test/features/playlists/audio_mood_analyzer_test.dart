// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:ember_audio/core/database/genre_mood_seeds.dart';
import 'package:ember_audio/features/playlists/data/audio_mood_analyzer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AudioMoodAnalyzer', () {
    const sampleRate = AudioMoodAnalyzer.kAnalysisSampleRate; // 11025 Hz

    Float32List generateSineWave({
      required double frequency,
      required double durationSeconds,
      required double amplitude,
    }) {
      final sampleCount = (sampleRate * durationSeconds).round();
      final samples = Float32List(sampleCount);
      for (var i = 0; i < sampleCount; i++) {
        final t = i / sampleRate;
        samples[i] = amplitude * math.sin(2 * math.pi * frequency * t);
      }
      return samples;
    }

    Float32List generateEnergeticNoisyWave({
      required double durationSeconds,
      required double amplitude,
    }) {
      final sampleCount = (sampleRate * durationSeconds).round();
      final samples = Float32List(sampleCount);
      final random = math.Random(42);
      for (var i = 0; i < sampleCount; i++) {
        // High frequency + bursts of noise + heavy amplitude
        final t = i / sampleRate;
        final base = amplitude * math.sin(2 * math.pi * 800.0 * t);
        final noise = (random.nextDouble() * 2 - 1) * amplitude * 0.8;
        // Rhythm pulses every 0.5s (~120 bpm)
        final pulse = (i % (sampleRate ~/ 2) < (sampleRate ~/ 8)) ? 1.5 : 0.5;
        samples[i] = (base + noise) * pulse;
      }
      return samples;
    }

    test(
      'returns empty scores for empty samples to prevent playlist poisoning',
      () {
        final scores = AudioMoodAnalyzer.analyzeSamples(
          Float32List(0),
          sampleRate,
        );
        expect(scores.isEmpty, isTrue);
      },
    );

    test('zeroMoodScores assigns 0.0 to all moods', () {
      final scores = AudioMoodAnalyzer.zeroMoodScores();
      expect(scores.length, equals(kMoods.length));
      for (final mood in kMoods) {
        expect(scores[mood], equals(0.0));
      }
    });

    test(
      'calm low-frequency sine wave scores higher on Relaxing/Focus than Aggressive',
      () {
        // 2 seconds of a gentle 220 Hz sine wave with moderate amplitude (0.15)
        final calmSamples = generateSineWave(
          frequency: 220.0,
          durationSeconds: 2.0,
          amplitude: 0.15,
        );

        final scores = AudioMoodAnalyzer.analyzeSamples(
          calmSamples,
          sampleRate,
        );

        expect(scores.keys, containsAll(kMoods));
        // Relaxing and Focus should easily beat Aggressive for a pure calm tone
        expect(scores['Relaxing']!, greaterThan(scores['Aggressive']!));
        expect(scores['Focus']!, greaterThan(scores['Aggressive']!));
        expect(scores['Aggressive']!, lessThan(0.35));
      },
    );

    test('loud noisy pulsing wave scores high on Aggressive and Energetic', () {
      final intenseSamples = generateEnergeticNoisyWave(
        durationSeconds: 2.0,
        amplitude: 0.85,
      );

      final scores = AudioMoodAnalyzer.analyzeSamples(
        intenseSamples,
        sampleRate,
      );

      expect(scores.keys, containsAll(kMoods));
      expect(scores['Energetic']!, greaterThan(0.5));
      expect(scores['Aggressive']!, greaterThan(0.4));
      // Relaxing should score significantly lower on a loud noisy signal
      expect(scores['Relaxing']!, lessThan(scores['Energetic']!));
    });

    test('all returned scores are bounded between 0.0 and 1.0', () {
      final samples = generateEnergeticNoisyWave(
        durationSeconds: 1.0,
        amplitude: 0.5,
      );
      final scores = AudioMoodAnalyzer.analyzeSamples(samples, sampleRate);

      for (final entry in scores.entries) {
        expect(entry.value, greaterThanOrEqualTo(0.0));
        expect(entry.value, lessThanOrEqualTo(1.0));
      }
    });

    test('extractFeatures correctly measures acoustic properties', () {
      final samples = generateSineWave(
        frequency: 440.0,
        durationSeconds: 1.0,
        amplitude: 0.3,
      );

      final features = AudioMoodAnalyzer.extractFeatures(samples, sampleRate);

      expect(features.rms, greaterThan(0.0));
      expect(features.zcr, greaterThan(0.0));
      expect(features.arousal, inInclusiveRange(0.0, 1.0));
      expect(features.valence, inInclusiveRange(0.0, 1.0));
    });
  });
}
