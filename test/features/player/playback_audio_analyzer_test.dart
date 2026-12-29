// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:ember_audio/features/player/data/audio_spectrum.dart';
import 'package:ember_audio/features/player/data/playback_audio_analyzer.dart';
import 'package:flutter_test/flutter_test.dart';

/// Writes a valid 16-bit PCM WAV file with optional tone burst at [toneStart].
File _writePcm16Wav(
  Directory dir,
  String name, {
  required int sampleRate,
  required int channels,
  required Duration totalDuration,
  Duration? toneStart,
  Duration? toneDuration,
  double toneFreqHz = 220.0,
}) {
  final totalFrames = (totalDuration.inSeconds * sampleRate);
  final bytesPerFrame = channels * 2;
  final dataSize = totalFrames * bytesPerFrame;
  final fileSize = 44 + dataSize;

  final bytes = Uint8List(fileSize);
  final bd = ByteData.sublistView(bytes);

  // RIFF header
  bytes.setRange(0, 4, 'RIFF'.codeUnits);
  bd.setUint32(4, fileSize - 8, Endian.little);
  bytes.setRange(8, 12, 'WAVE'.codeUnits);

  // fmt chunk
  bytes.setRange(12, 16, 'fmt '.codeUnits);
  bd.setUint32(16, 16, Endian.little); // PCM fmt chunk size
  bd.setUint16(20, 1, Endian.little); // PCM format
  bd.setUint16(22, channels, Endian.little);
  bd.setUint32(24, sampleRate, Endian.little);
  bd.setUint32(28, sampleRate * bytesPerFrame, Endian.little);
  bd.setUint16(32, bytesPerFrame, Endian.little);
  bd.setUint16(34, 16, Endian.little);

  // data chunk
  bytes.setRange(36, 40, 'data'.codeUnits);
  bd.setUint32(40, dataSize, Endian.little);

  if (toneStart != null && toneDuration != null) {
    final startFrame = (toneStart.inMicroseconds * sampleRate) ~/ 1000000;
    final endFrame = math.min(
      totalFrames,
      ((toneStart + toneDuration).inMicroseconds * sampleRate) ~/ 1000000,
    );
    for (var frame = startFrame; frame < endFrame; frame++) {
      final sample =
          (math.sin(2 * math.pi * toneFreqHz * frame / sampleRate) * 28000)
              .round()
              .clamp(-32768, 32767);
      final frameOffset = 44 + frame * bytesPerFrame;
      for (var ch = 0; ch < channels; ch++) {
        bd.setInt16(frameOffset + ch * 2, sample, Endian.little);
      }
    }
  }

  final file = File('${dir.path}/$name');
  file.writeAsBytesSync(bytes, flush: true);
  return file;
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'playback_audio_analyzer_test_',
    );
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'analyzes audio beyond the former 15-minute cap for long tracks and podcasts',
    () async {
      // 20-minute mono WAV with silence early on and a loud tone at 18:00.
      final wav = _writePcm16Wav(
        tempDir,
        'long_episode.wav',
        sampleRate: 2000,
        channels: 1,
        totalDuration: const Duration(minutes: 20),
        toneStart: const Duration(minutes: 18),
        toneDuration: const Duration(seconds: 5),
        toneFreqHz: 220.0,
      );

      final analyzer = PlaybackAudioAnalyzer(
        spectrum: AudioSpectrum(fftSize: 512, bandCount: 32),
      );
      addTearDown(analyzer.clear);

      await analyzer.prepare(wav.path);
      expect(analyzer.isReady, isTrue);

      // Minute 5 is silent in the PCM (not the non-zero synthetic fallback).
      final silentBands = analyzer.spectrumAt(const Duration(minutes: 5));
      expect(silentBands.reduce(math.max), lessThan(0.01));

      final silentWave = analyzer.waveformAt(const Duration(minutes: 5));
      expect(silentWave.reduce(math.max), lessThan(0.01));

      // Minute 18 (past the old 15-minute cap) contains the real sine tone.
      final activeBands = analyzer.spectrumAt(
        const Duration(minutes: 18, seconds: 2),
      );
      expect(activeBands.reduce(math.max), greaterThan(0.2));

      final activeWave = analyzer.waveformAt(
        const Duration(minutes: 18, seconds: 2),
      );
      expect(activeWave.reduce(math.max), greaterThan(0.3));
    },
  );

  test('reads stereo 16-bit PCM WAV directly and downmixes to mono', () async {
    final wav = _writePcm16Wav(
      tempDir,
      'stereo.wav',
      sampleRate: 4000,
      channels: 2,
      totalDuration: const Duration(seconds: 4),
      toneStart: const Duration(seconds: 1),
      toneDuration: const Duration(seconds: 2),
      toneFreqHz: 440.0,
    );

    final analyzer = PlaybackAudioAnalyzer(
      spectrum: AudioSpectrum(fftSize: 512, bandCount: 16),
    );
    addTearDown(analyzer.clear);

    await analyzer.prepare(wav.path);
    expect(analyzer.isReady, isTrue);

    final activeBands = analyzer.spectrumAt(
      const Duration(seconds: 1, milliseconds: 500),
    );
    expect(activeBands.reduce(math.max), greaterThan(0.2));
  });

  test(
    'handles positions beyond track duration and clear() releases resources',
    () async {
      final wav = _writePcm16Wav(
        tempDir,
        'short.wav',
        sampleRate: 4000,
        channels: 1,
        totalDuration: const Duration(seconds: 2),
        toneStart: Duration.zero,
        toneDuration: const Duration(seconds: 1),
      );

      final analyzer = PlaybackAudioAnalyzer(
        spectrum: AudioSpectrum(fftSize: 512, bandCount: 16),
      );

      await analyzer.prepare(wav.path);
      expect(analyzer.isReady, isTrue);

      // Querying past the end of the file should not throw.
      final pastEndBands = analyzer.spectrumAt(const Duration(minutes: 10));
      expect(pastEndBands, hasLength(16));
      final pastEndWave = analyzer.waveformAt(const Duration(minutes: 10));
      expect(pastEndWave, isNotEmpty);

      analyzer.clear();
      expect(analyzer.isReady, isFalse);

      // After clear(), fallback spectrum is returned.
      final fallback = analyzer.spectrumAt(const Duration(seconds: 1));
      expect(fallback.reduce(math.max), greaterThan(0.05));
    },
  );
}
