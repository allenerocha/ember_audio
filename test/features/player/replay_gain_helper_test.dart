// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/player/data/replay_gain_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReplayGainHelper', () {
    test('parseGain parses various dB string and num formats', () {
      expect(ReplayGainHelper.parseGain('-14.00 dB'), closeTo(-14.0, 0.001));
      expect(ReplayGainHelper.parseGain('-14.0 dB'), closeTo(-14.0, 0.001));
      expect(ReplayGainHelper.parseGain('-14 dB'), closeTo(-14.0, 0.001));
      expect(ReplayGainHelper.parseGain('-14'), closeTo(-14.0, 0.001));
      expect(ReplayGainHelper.parseGain(-14.0), closeTo(-14.0, 0.001));
      expect(ReplayGainHelper.parseGain(-14), closeTo(-14.0, 0.001));
      expect(ReplayGainHelper.parseGain('+2.50 dB'), closeTo(2.5, 0.001));
      expect(ReplayGainHelper.parseGain('2.5 dB'), closeTo(2.5, 0.001));
      expect(ReplayGainHelper.parseGain('-6.20 LUFS'), closeTo(-6.2, 0.001));
      expect(ReplayGainHelper.parseGain('0 dB'), closeTo(0.0, 0.001));
      expect(ReplayGainHelper.parseGain(null), isNull);
      expect(ReplayGainHelper.parseGain(''), isNull);
      expect(ReplayGainHelper.parseGain('invalid'), isNull);

      // Q8 fixed point: -3584 / 256 = -14.0
      expect(ReplayGainHelper.parseGain('-3584'), closeTo(-14.0, 0.001));
      expect(ReplayGainHelper.parseGain(-3584), closeTo(-14.0, 0.001));
    });

    test('parsePeak parses various peak formats', () {
      expect(ReplayGainHelper.parsePeak('0.98822'), closeTo(0.98822, 0.0001));
      expect(ReplayGainHelper.parsePeak('1.000000'), closeTo(1.0, 0.0001));
      expect(ReplayGainHelper.parsePeak(1.0), closeTo(1.0, 0.0001));
      expect(ReplayGainHelper.parsePeak(0.95), closeTo(0.95, 0.0001));
      expect(ReplayGainHelper.parsePeak(null), isNull);
      expect(ReplayGainHelper.parsePeak(''), isNull);
      expect(ReplayGainHelper.parsePeak('-1.0'), isNull);

      // 16-bit PCM integer peak: 32768 / 32768.0 = 1.0
      expect(ReplayGainHelper.parsePeak('32768'), closeTo(1.0, 0.0001));
    });

    test('extractReplayGain prioritizes track gain over album gain', () {
      final tags = {
        'REPLAYGAIN_TRACK_GAIN': '-14.0 dB',
        'REPLAYGAIN_ALBUM_GAIN': '-10.0 dB',
        'REPLAYGAIN_TRACK_PEAK': '0.98',
      };
      final rg = ReplayGainHelper.extractReplayGain(tags);
      expect(rg.gainDb, closeTo(-14.0, 0.001));
      expect(rg.peak, closeTo(0.98, 0.001));
    });

    test(
      'extractReplayGain falls back to album gain when track gain is absent',
      () {
        final tags = {
          'REPLAYGAIN_ALBUM_GAIN': '-8.0 dB',
          'REPLAYGAIN_ALBUM_PEAK': '0.90',
        };
        final rg = ReplayGainHelper.extractReplayGain(tags);
        expect(rg.gainDb, closeTo(-8.0, 0.001));
        expect(rg.peak, closeTo(0.90, 0.001));
      },
    );

    test('extractReplayGain aligns R128 track gain with +5.0 dB offset', () {
      final tags = {'R128_TRACK_GAIN': '-19.0 dB'};
      final rg = ReplayGainHelper.extractReplayGain(tags);
      // -19.0 + 5.0 = -14.0 dB
      expect(rg.gainDb, closeTo(-14.0, 0.001));
    });

    test('calculateTargetVolume returns 100.0 when normalize is disabled', () {
      final tags = {'REPLAYGAIN_TRACK_GAIN': '-14.0 dB'};
      expect(
        ReplayGainHelper.calculateTargetVolume(normalize: false, tags: tags),
        equals(100.0),
      );
    });

    test(
      'calculateTargetVolume returns fallback 80.0 when tags are missing or empty',
      () {
        expect(
          ReplayGainHelper.calculateTargetVolume(normalize: true, tags: null),
          equals(80.0),
        );
        expect(
          ReplayGainHelper.calculateTargetVolume(
            normalize: true,
            tags: const {},
          ),
          equals(80.0),
        );
        expect(
          ReplayGainHelper.calculateTargetVolume(
            normalize: true,
            tags: {'TITLE': 'Some Song'},
          ),
          equals(80.0),
        );
      },
    );

    test(
      'calculateTargetVolume normalizes tracks with different gains to matching loudness',
      () {
        // Track 1: loud track with -14 dB gain
        final track1Tags = {
          'REPLAYGAIN_TRACK_GAIN': '-14.0 dB',
          'REPLAYGAIN_TRACK_PEAK': '0.99',
        };
        // Track 2: quiet track with -2 dB gain
        final track2Tags = {
          'REPLAYGAIN_TRACK_GAIN': '-2.0 dB',
          'REPLAYGAIN_TRACK_PEAK': '0.85',
        };

        final vol1 = ReplayGainHelper.calculateTargetVolume(
          normalize: true,
          tags: track1Tags,
        );
        final vol2 = ReplayGainHelper.calculateTargetVolume(
          normalize: true,
          tags: track2Tags,
        );

        // vol1 = 80.0 * 10^(-14/20) = 80.0 * 0.199526 = 15.96
        expect(vol1, closeTo(15.96, 0.1));
        // vol2 = 80.0 * 10^(-2/20) = 80.0 * 0.794328 = 63.55
        expect(vol2, closeTo(63.55, 0.1));

        // The ratio of volumes offsets the 12 dB difference in original loudness
        // 20 * log10(vol2 / vol1) ~= 12 dB
        // vol2 / vol1 ~= 3.98, exactly 12 dB
        expect(vol2 / vol1, closeTo(3.98, 0.05));
      },
    );

    test(
      'calculateTargetVolume protects against digital clipping when peak > 1.0',
      () {
        final tags = {
          'REPLAYGAIN_TRACK_GAIN': '+3.0 dB',
          'REPLAYGAIN_TRACK_PEAK': '1.2',
        };
        final vol = ReplayGainHelper.calculateTargetVolume(
          normalize: true,
          tags: tags,
        );
        // Multiplier would be 10^(3/20) = 1.4125
        // Peak is 1.2, so max multiplier is 1.0 / 1.2 = 0.8333
        // target = 80.0 * 0.8333 = 66.67
        expect(vol, closeTo(66.67, 0.2));
      },
    );
  });
}
