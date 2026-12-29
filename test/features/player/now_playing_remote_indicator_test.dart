// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Track.isRemote and remote indicator logic', () {
    test('Track with remote source is recognized as remote', () {
      final remoteTrack = Track(
        id: 't_remote_1',
        title: 'Remote Song',
        artist: 'Nine Inch Nails',
        album: 'The Downward Spiral',
        durationMs: 240000,
        format: 'flac',
        source: TrackSource.remote,
        path: 'remote://srv_1/music/nin/song.flac',
        createdAt: DateTime.now(),
      );

      expect(remoteTrack.isRemote, isTrue);
    });

    test('Track with sftp source is recognized as remote', () {
      final sftpTrack = Track(
        id: 't_sftp_1',
        title: 'SFTP Song',
        artist: 'Nine Inch Nails',
        album: 'The Downward Spiral',
        durationMs: 240000,
        format: 'flac',
        source: TrackSource.sftp,
        path: 'remote://srv_sftp/music/song.flac',
        createdAt: DateTime.now(),
      );

      expect(sftpTrack.isRemote, isTrue);
    });

    test('Local track is not recognized as remote', () {
      final localTrack = Track(
        id: 't_local_1',
        title: 'Local Song',
        artist: 'Nine Inch Nails',
        album: 'The Downward Spiral',
        durationMs: 240000,
        format: 'flac',
        source: TrackSource.local,
        path: '/storage/music/song.flac',
        createdAt: DateTime.now(),
      );

      expect(localTrack.isRemote, isFalse);
    });
  });
}
