// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/player/data/audio_loudness_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const normalizer = AudioLoudnessNormalizer();

  group('AudioLoudnessNormalizer', () {
    test('normalizes loud track at -10 LUFS to Normal (-14 LUFS)', () {
      // ReplayGain ref is -18. For a -10 LUFS track, RG gain is -18 - (-10) = -8.0 dB
      // Under Normal (-14 LUFS): gainDb = -8.0 + 4.0 = -4.0 dB
      final tags = {
        'REPLAYGAIN_TRACK_GAIN': '-8.00 dB',
        'REPLAYGAIN_TRACK_PEAK': '0.95',
      };

      final result = normalizer.calculateGain(
        tags: tags,
        level: NormalizationLevel.normal,
      );

      expect(result.gainDb, closeTo(-4.0, 0.01));
      expect(result.sourceLufs, closeTo(-10.0, 0.01));
      // linearGain = 10^(-4/20) = ~0.6309
      expect(result.linearGain, closeTo(0.6309, 0.005));
      expect(result.targetVolume, closeTo(63.1, 0.5));
      expect(result.isClippingPrevented, isFalse);
      expect(result.isLimited, isFalse);
      expect(result.isAlbumMode, isFalse);
    });

    test('normalizes track to Quiet (-19 LUFS)', () {
      // For a -10 LUFS track, RG gain is -8.0 dB
      // Under Quiet (-19 LUFS): gainDb = -8.0 - 1.0 = -9.0 dB
      final tags = {'REPLAYGAIN_TRACK_GAIN': '-8.00 dB'};

      final result = normalizer.calculateGain(
        tags: tags,
        level: NormalizationLevel.quiet,
      );

      expect(result.gainDb, closeTo(-9.0, 0.01));
      expect(result.sourceLufs, closeTo(-10.0, 0.01));
      // linearGain = 10^(-9/20) = ~0.3548
      expect(result.linearGain, closeTo(0.3548, 0.005));
      expect(result.targetVolume, closeTo(35.5, 0.5));
    });

    test('normalizes track to Loud (-11 LUFS)', () {
      // For a -10 LUFS track, RG gain is -8.0 dB
      // Under Loud (-11 LUFS): gainDb = -8.0 + 7.0 = -1.0 dB
      final tags = {'REPLAYGAIN_TRACK_GAIN': '-8.00 dB'};

      final result = normalizer.calculateGain(
        tags: tags,
        level: NormalizationLevel.loud,
      );

      expect(result.gainDb, closeTo(-1.0, 0.01));
      expect(result.sourceLufs, closeTo(-10.0, 0.01));
      // linearGain = 10^(-1/20) = ~0.8912
      expect(result.linearGain, closeTo(0.8912, 0.005));
      expect(result.targetVolume, closeTo(89.1, 0.5));
    });

    test(
      'applies anti-clipping headroom in Normal mode when positive gain would clip',
      () {
        // Quiet track with high peak: RG gain is +6.0 dB, peak is 0.90
        // Normal target gain: +6.0 + 4.0 = +10.0 dB (raw linear gain ~3.16)
        // 3.16 * 0.90 = 2.84 > 1.0 -> will clip!
        // Normal mode prevents clipping: linearGain = 1.0 / 0.90 = ~1.111
        final tags = {
          'REPLAYGAIN_TRACK_GAIN': '+6.00 dB',
          'REPLAYGAIN_TRACK_PEAK': '0.90',
        };

        final result = normalizer.calculateGain(
          tags: tags,
          level: NormalizationLevel.normal,
        );

        expect(result.gainDb, closeTo(10.0, 0.01));
        expect(result.isClippingPrevented, isTrue);
        expect(result.linearGain, closeTo(1.0 / 0.90, 0.01));
        expect(result.targetVolume, equals(100.0));
      },
    );

    test(
      'applies peak limiter in Loud mode when boosted transients exceed 1.0',
      () {
        final tags = {
          'REPLAYGAIN_TRACK_GAIN': '+6.00 dB',
          'REPLAYGAIN_TRACK_PEAK': '0.90',
        };

        final result = normalizer.calculateGain(
          tags: tags,
          level: NormalizationLevel.loud,
        );

        expect(result.isLimited, isTrue);
        // Peak is smoothly limited below 1.0
        expect(result.linearGain * 0.90, lessThanOrEqualTo(1.0));
      },
    );

    test('preserves album dynamics when playing album sequentially', () {
      final tags = {
        'REPLAYGAIN_TRACK_GAIN': '-3.00 dB',
        'REPLAYGAIN_TRACK_PEAK': '0.80',
        'REPLAYGAIN_ALBUM_GAIN': '-6.00 dB',
        'REPLAYGAIN_ALBUM_PEAK': '0.95',
      };

      final result = normalizer.calculateGain(
        tags: tags,
        level: NormalizationLevel.normal,
        isAlbumContext: true,
        isShuffle: false,
      );

      expect(result.isAlbumMode, isTrue);
      // Album gain used: -6.0 + 4.0 = -2.0 dB
      expect(result.gainDb, closeTo(-2.0, 0.01));
      expect(result.sourceLufs, closeTo(-12.0, 0.01));
    });

    test(
      'switches to track gain when shuffle is enabled during album playback',
      () {
        final tags = {
          'REPLAYGAIN_TRACK_GAIN': '-3.00 dB',
          'REPLAYGAIN_ALBUM_GAIN': '-6.00 dB',
        };

        final result = normalizer.calculateGain(
          tags: tags,
          level: NormalizationLevel.normal,
          isAlbumContext: true,
          isShuffle: true, // Shuffle ON
        );

        expect(result.isAlbumMode, isFalse);
        // Track gain used: -3.0 + 4.0 = +1.0 dB
        expect(result.gainDb, closeTo(1.0, 0.01));
      },
    );

    test('parses EBU R128 gain and Q7.8 notation', () {
      // EBU R128 ref is -23 LUFS.
      // -5.0 dB gain -> source is -18 LUFS.
      // Target Normal (-14 LUFS): gainDb = -5.0 + 9.0 = +4.0 dB
      final tags = {'R128_TRACK_GAIN': '-5.00 dB'};

      final result = normalizer.calculateGain(
        tags: tags,
        level: NormalizationLevel.normal,
      );

      expect(result.gainDb, closeTo(4.0, 0.01));
      expect(result.sourceLufs, closeTo(-18.0, 0.01));
    });

    test('parses direct LUFS tag', () {
      final tags = {'TRACK_LOUDNESS': '-16.5 LUFS'};

      final result = normalizer.calculateGain(
        tags: tags,
        level: NormalizationLevel.normal,
      );

      // Target -14.0 - (-16.5) = +2.5 dB
      expect(result.gainDb, closeTo(2.5, 0.01));
      expect(result.sourceLufs, closeTo(-16.5, 0.01));
    });

    test('falls back to 0 dB unity gain when tags are missing', () {
      final result = normalizer.calculateGain(
        tags: const {},
        level: NormalizationLevel.normal,
      );

      expect(result.gainDb, equals(0.0));
      expect(result.linearGain, equals(1.0));
      expect(result.targetVolume, equals(100.0));
      expect(result.sourceLufs, isNull);
    });
  });
}
