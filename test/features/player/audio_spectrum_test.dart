// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:ember_audio/features/player/data/audio_spectrum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('magnitudesToLogBands normalizes and keeps band count', () {
    final magnitudes = Float64List.fromList(
      List<double>.generate(513, (i) => i == 40 ? 8.0 : 0.1),
    );

    final bands = magnitudesToLogBands(
      magnitudes: magnitudes,
      bandCount: 32,
    ).values;

    expect(bands, hasLength(32));
    expect(bands.every((value) => value >= 0 && value <= 1), isTrue);
    expect(bands.reduce(math.max), greaterThan(0.5));
  });

  test('AudioSpectrum.bandsAt reacts to a loud sine in the PCM window', () {
    const sampleRate = 22050;
    const fftSize = 2048;
    final mono = Float32List(sampleRate);
    // 440 Hz tone for the first half-second.
    for (var i = 0; i < mono.length ~/ 2; i++) {
      mono[i] = math.sin(2 * math.pi * 440 * i / sampleRate);
    }

    final spectrum = AudioSpectrum(fftSize: fftSize, bandCount: 32);
    final active = spectrum.bandsAt(
      mono: mono,
      sampleRate: sampleRate,
      sampleIndex: fftSize,
    );
    spectrum.reset();
    final silent = spectrum.bandsAt(
      mono: mono,
      sampleRate: sampleRate,
      sampleIndex: (mono.length * 0.75).round(),
    );

    expect(active.reduce(math.max), greaterThan(0.2));
    expect(silent.reduce(math.max), lessThan(active.reduce(math.max)));
  });
}
