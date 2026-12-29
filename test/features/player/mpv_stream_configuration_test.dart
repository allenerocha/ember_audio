// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:ember_audio/features/player/data/media_kit_audio_handler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MediaKitAudioHandler mpv stream configuration', () {
    test('does not enable reconnect_streamed or overwrite demuxer-lavf-o', () {
      const props = MediaKitAudioHandler.mpvStreamProperties;

      expect(props.containsKey('demuxer-lavf-o'), isFalse);
      final streamLavf = props['stream-lavf-o'] ?? '';
      expect(streamLavf, contains('reconnect=1'));
      expect(streamLavf, contains('reconnect_on_network_error=1'));
      expect(streamLavf, contains('reconnect_delay_max=5'));
      expect(streamLavf, isNot(contains('reconnect_streamed')));
    });

    test('buffers long remote tracks and enables cache-pause', () {
      const props = MediaKitAudioHandler.mpvStreamProperties;

      expect(props['cache'], 'yes');
      expect(props['cache-pause'], 'yes');
      expect(props['cache-pause-initial'], 'no');
      expect(int.parse(props['cache-secs']!), greaterThanOrEqualTo(600));
      expect(
        int.parse(props['demuxer-readahead-secs']!),
        greaterThanOrEqualTo(600),
      );
      expect(props['keep-open'], 'yes');
      expect(int.parse(props['network-timeout']!), greaterThanOrEqualTo(15));
    });

    test(
      'applyMpvConfiguration sets all properties and continues on error',
      () async {
        final applied = <String, String>{};

        await MediaKitAudioHandler.applyMpvConfiguration((key, value) async {
          if (key == 'cache') {
            throw StateError('Simulated unsupported property');
          }
          applied[key] = value;
        }, audioFilter: 'lavfi=[equalizer=f=100:t=q:w=1:g=2]');

        for (final entry in MediaKitAudioHandler.mpvStreamProperties.entries) {
          if (entry.key == 'cache') {
            expect(applied.containsKey('cache'), isFalse);
          } else {
            expect(applied[entry.key], entry.value);
          }
        }
        expect(applied['af'], 'lavfi=[equalizer=f=100:t=q:w=1:g=2]');
      },
    );
  });

  group('MediaKitAudioHandler local vs network buffering state', () {
    test('isNetworkStreamUri detects HTTP/HTTPS streams only', () {
      expect(
        MediaKitAudioHandler.isNetworkStreamUri('https://example.com/stream'),
        isTrue,
      );
      expect(
        MediaKitAudioHandler.isNetworkStreamUri('http://192.168.1.10:4533/s'),
        isTrue,
      );
      expect(
        MediaKitAudioHandler.isNetworkStreamUri('/Users/me/Music/track.flac'),
        isFalse,
      );
      expect(
        MediaKitAudioHandler.isNetworkStreamUri(
          '/var/mobile/Library/Caches/remote_cache/srv_track.mp3',
        ),
        isFalse,
      );
    });

    test(
      'resolveBufferingState suppresses buffering for local/downloaded files',
      () {
        final resolved = MediaKitAudioHandler.resolveBufferingState(
          isNetworkStream: false,
          buffering: true,
          buffer: const Duration(seconds: 45),
        );

        expect(resolved.processingState, AudioProcessingState.ready);
        expect(resolved.bufferedPosition, Duration.zero);
      },
    );

    test(
      'resolveBufferingState preserves buffering for remote HTTP streams',
      () {
        final bufferingState = MediaKitAudioHandler.resolveBufferingState(
          isNetworkStream: true,
          buffering: true,
          buffer: const Duration(seconds: 30),
        );
        expect(bufferingState.processingState, AudioProcessingState.buffering);
        expect(bufferingState.bufferedPosition, const Duration(seconds: 30));

        final readyState = MediaKitAudioHandler.resolveBufferingState(
          isNetworkStream: true,
          buffering: false,
          buffer: const Duration(seconds: 120),
        );
        expect(readyState.processingState, AudioProcessingState.ready);
        expect(readyState.bufferedPosition, const Duration(seconds: 120));
      },
    );

    test(
      'shouldClearBufferingOnPositionTick clears stuck spinner when playing advances',
      () {
        expect(
          MediaKitAudioHandler.shouldClearBufferingOnPositionTick(
            currentProcessingState: AudioProcessingState.buffering,
            isPlaying: true,
            playerBuffering: true,
            position: Duration.zero,
            previousPosition: null,
          ),
          isFalse,
        );

        expect(
          MediaKitAudioHandler.shouldClearBufferingOnPositionTick(
            currentProcessingState: AudioProcessingState.buffering,
            isPlaying: true,
            playerBuffering: true,
            position: const Duration(milliseconds: 250),
            previousPosition: Duration.zero,
          ),
          isTrue,
        );

        expect(
          MediaKitAudioHandler.shouldClearBufferingOnPositionTick(
            currentProcessingState: AudioProcessingState.buffering,
            isPlaying: true,
            playerBuffering: true,
            position: const Duration(seconds: 10),
            previousPosition: const Duration(seconds: 10),
          ),
          isFalse,
        );

        expect(
          MediaKitAudioHandler.shouldClearBufferingOnPositionTick(
            currentProcessingState: AudioProcessingState.buffering,
            isPlaying: true,
            playerBuffering: false,
            position: Duration.zero,
            previousPosition: null,
          ),
          isTrue,
        );

        expect(
          MediaKitAudioHandler.shouldClearBufferingOnPositionTick(
            currentProcessingState: AudioProcessingState.buffering,
            isPlaying: false,
            playerBuffering: false,
            position: const Duration(seconds: 5),
            previousPosition: const Duration(seconds: 4),
          ),
          isFalse,
        );
      },
    );
  });

  group('MediaKitAudioHandler audio session & lock-screen controls', () {
    test(
      'defaultSystemActions always includes playback and transport controls',
      () {
        expect(
          MediaKitAudioHandler.defaultSystemActions,
          containsAll([
            MediaAction.play,
            MediaAction.pause,
            MediaAction.playPause,
            MediaAction.skipToNext,
            MediaAction.skipToPrevious,
            MediaAction.seek,
          ]),
        );
      },
    );

    test(
      'shouldUseSkipRewindControls is enabled only for podcasts when preference is on',
      () {
        expect(
          MediaKitAudioHandler.shouldUseSkipRewindControls(
            isPodcast: true,
            preferSkipRewindControls: true,
          ),
          isTrue,
        );
        expect(
          MediaKitAudioHandler.shouldUseSkipRewindControls(
            isPodcast: true,
            preferSkipRewindControls: false,
          ),
          isFalse,
        );
        expect(
          MediaKitAudioHandler.shouldUseSkipRewindControls(
            isPodcast: false,
            preferSkipRewindControls: true,
          ),
          isFalse,
        );
        expect(
          MediaKitAudioHandler.shouldUseSkipRewindControls(
            isPodcast: false,
            preferSkipRewindControls: false,
          ),
          isFalse,
        );
      },
    );

    test(
      'resolveMediaControls switches between 10s rewind/forward and previous/next',
      () {
        final podcastPlaying = MediaKitAudioHandler.resolveMediaControls(
          playing: true,
          useSkipRewindControls: true,
        );
        expect(podcastPlaying, [
          MediaKitAudioHandler.rewind10Control,
          MediaControl.pause,
          MediaKitAudioHandler.forward10Control,
        ]);

        final podcastPaused = MediaKitAudioHandler.resolveMediaControls(
          playing: false,
          useSkipRewindControls: true,
        );
        expect(podcastPaused, [
          MediaKitAudioHandler.rewind10Control,
          MediaControl.play,
          MediaKitAudioHandler.forward10Control,
        ]);

        final musicPlaying = MediaKitAudioHandler.resolveMediaControls(
          playing: true,
          useSkipRewindControls: false,
        );
        expect(musicPlaying, [
          MediaControl.skipToPrevious,
          MediaControl.pause,
          MediaControl.skipToNext,
        ]);
      },
    );

    test(
      'resolveSystemActions omits skipToPrevious/skipToNext when 10s controls are active',
      () {
        final skipRewindActions = MediaKitAudioHandler.resolveSystemActions(
          useSkipRewindControls: true,
        );
        expect(
          skipRewindActions,
          containsAll([
            MediaAction.play,
            MediaAction.pause,
            MediaAction.playPause,
            MediaAction.rewind,
            MediaAction.fastForward,
            MediaAction.seek,
          ]),
        );
        expect(skipRewindActions, isNot(contains(MediaAction.skipToPrevious)));
        expect(skipRewindActions, isNot(contains(MediaAction.skipToNext)));

        final defaultActions = MediaKitAudioHandler.resolveSystemActions(
          useSkipRewindControls: false,
        );
        expect(
          defaultActions,
          equals(MediaKitAudioHandler.defaultSystemActions),
        );
      },
    );

    test(
      'resolveRelativeSeekTarget clamps bounds and allows forward seek with unknown duration',
      () {
        expect(
          MediaKitAudioHandler.resolveRelativeSeekTarget(
            currentPosition: const Duration(seconds: 25),
            offset: const Duration(seconds: 10),
            totalDuration: const Duration(minutes: 10),
          ),
          const Duration(seconds: 35),
        );
        expect(
          MediaKitAudioHandler.resolveRelativeSeekTarget(
            currentPosition: const Duration(seconds: 5),
            offset: const Duration(seconds: -10),
            totalDuration: const Duration(minutes: 10),
          ),
          Duration.zero,
        );
        expect(
          MediaKitAudioHandler.resolveRelativeSeekTarget(
            currentPosition: const Duration(seconds: 55),
            offset: const Duration(seconds: 10),
            totalDuration: const Duration(minutes: 1),
          ),
          const Duration(minutes: 1),
        );
        expect(
          MediaKitAudioHandler.resolveRelativeSeekTarget(
            currentPosition: const Duration(seconds: 30),
            offset: const Duration(seconds: 10),
            totalDuration: Duration.zero,
          ),
          const Duration(seconds: 40),
        );
      },
    );

    test(
      'shouldResumeAfterInterruption only resumes for transient pause interruptions',
      () {
        // Ended without shouldResume (e.g. CarPlay disconnect followed by headphone connect)
        expect(
          MediaKitAudioHandler.shouldResumeAfterInterruption(
            wasPlayingBeforeInterruption: true,
            isBegin: false,
            type: AudioInterruptionType.unknown,
          ),
          isFalse,
        );

        // Ended with shouldResume (e.g. phone call ended)
        expect(
          MediaKitAudioHandler.shouldResumeAfterInterruption(
            wasPlayingBeforeInterruption: true,
            isBegin: false,
            type: AudioInterruptionType.pause,
          ),
          isTrue,
        );

        // Was not playing before interruption
        expect(
          MediaKitAudioHandler.shouldResumeAfterInterruption(
            wasPlayingBeforeInterruption: false,
            isBegin: false,
            type: AudioInterruptionType.pause,
          ),
          isFalse,
        );

        // Interruption began
        expect(
          MediaKitAudioHandler.shouldResumeAfterInterruption(
            wasPlayingBeforeInterruption: true,
            isBegin: true,
            type: AudioInterruptionType.pause,
          ),
          isFalse,
        );
      },
    );
  });

  group('MediaKitAudioHandler crossfade volume calculations', () {
    test(
      'computes smooth inverse fade curves at start, midpoint, and completion',
      () {
        final start = MediaKitAudioHandler.computeCrossfadeVolumes(
          startVolume: 100.0,
          targetVolume: 80.0,
          progress: 0.0,
        );
        expect(start.outgoingVolume, equals(100.0));
        expect(start.incomingVolume, equals(0.0));

        final mid = MediaKitAudioHandler.computeCrossfadeVolumes(
          startVolume: 100.0,
          targetVolume: 80.0,
          progress: 0.5,
        );
        expect(mid.outgoingVolume, closeTo(50.0, 0.001));
        expect(mid.incomingVolume, closeTo(40.0, 0.001));

        final end = MediaKitAudioHandler.computeCrossfadeVolumes(
          startVolume: 100.0,
          targetVolume: 80.0,
          progress: 1.0,
        );
        expect(end.outgoingVolume, equals(0.0));
        expect(end.incomingVolume, equals(80.0));
      },
    );

    test('clamps progress below 0.0 and above 1.0 safely', () {
      final underflow = MediaKitAudioHandler.computeCrossfadeVolumes(
        startVolume: 100.0,
        targetVolume: 100.0,
        progress: -0.2,
      );
      expect(underflow.outgoingVolume, equals(100.0));
      expect(underflow.incomingVolume, equals(0.0));

      final overflow = MediaKitAudioHandler.computeCrossfadeVolumes(
        startVolume: 100.0,
        targetVolume: 100.0,
        progress: 1.5,
      );
      expect(overflow.outgoingVolume, equals(0.0));
      expect(overflow.incomingVolume, equals(100.0));
    });
  });

  group('MediaKitAudioHandler audio device initialization error handling', () {
    test(
      'isAudioDeviceInitializationError detects audio device failure messages',
      () {
        expect(
          MediaKitAudioHandler.isAudioDeviceInitializationError(
            'Could not open/initialize audio device -> no sound.',
          ),
          isTrue,
        );
        expect(
          MediaKitAudioHandler.isAudioDeviceInitializationError(
            'could not open/initialize audio device',
          ),
          isTrue,
        );
        expect(
          MediaKitAudioHandler.isAudioDeviceInitializationError(
            'Audio device -> no sound',
          ),
          isTrue,
        );
        expect(
          MediaKitAudioHandler.isAudioDeviceInitializationError(
            'Failed to open audio device',
          ),
          isTrue,
        );
        expect(
          MediaKitAudioHandler.isAudioDeviceInitializationError(
            'audio device removed',
          ),
          isTrue,
        );
        expect(
          MediaKitAudioHandler.isAudioDeviceInitializationError(
            'audio device unavailable',
          ),
          isTrue,
        );
        expect(
          MediaKitAudioHandler.isAudioDeviceInitializationError(
            'Audio output device error',
          ),
          isTrue,
        );
        expect(
          MediaKitAudioHandler.isAudioDeviceInitializationError(
            'audio output failed',
          ),
          isTrue,
        );
        expect(
          MediaKitAudioHandler.isAudioDeviceInitializationError(
            'Cannot seek in this stream',
          ),
          isFalse,
        );
        expect(
          MediaKitAudioHandler.isAudioDeviceInitializationError(
            'Failed to recognize file format',
          ),
          isFalse,
        );
        expect(
          MediaKitAudioHandler.isAudioDeviceInitializationError(
            'tcp: ffurl_read failed',
          ),
          isFalse,
        );
      },
    );
  });

  group('MediaKitAudioHandler Android Auto & browse tree', () {
    test(
      'parseBrowseArtUri maps local file paths to content URIs on Android and preserves remote/content URIs',
      () {
        // On Android, local paths are mapped to ArtworkContentProvider content URIs for cross-process loading.
        expect(
          MediaKitAudioHandler.parseBrowseArtUri(
            '/data/user/0/dev.morninglight.ember_audio/app_flutter/thumbnails/art.jpg',
            forceAndroid: true,
          ),
          Uri.parse(
            'content://dev.morninglight.ember_audio.artwork/data/user/0/dev.morninglight.ember_audio/app_flutter/thumbnails/art.jpg',
          ),
        );
        expect(
          MediaKitAudioHandler.parseBrowseArtUri(
            'file:///data/user/0/dev.morninglight.ember_audio/app_flutter/thumbnails/art.jpg',
            forceAndroid: true,
          ),
          Uri.parse(
            'content://dev.morninglight.ember_audio.artwork/data/user/0/dev.morninglight.ember_audio/app_flutter/thumbnails/art.jpg',
          ),
        );
        expect(MediaKitAudioHandler.parseBrowseArtUri(null), isNull);
        expect(MediaKitAudioHandler.parseBrowseArtUri(''), isNull);

        // HTTP, HTTPS, and content URIs must be preserved.
        expect(
          MediaKitAudioHandler.parseBrowseArtUri(
            'https://example.com/cover.jpg',
          ),
          Uri.parse('https://example.com/cover.jpg'),
        );
        expect(
          MediaKitAudioHandler.parseBrowseArtUri(
            'http://192.168.1.100/art.png',
          ),
          Uri.parse('http://192.168.1.100/art.png'),
        );
        expect(
          MediaKitAudioHandler.parseBrowseArtUri(
            'content://media/external/audio/albumart/1',
          ),
          Uri.parse('content://media/external/audio/albumart/1'),
        );
        expect(
          MediaKitAudioHandler.parseBrowseArtUri(
            'android.resource://dev.morninglight.ember_audio/drawable/ic_tab_library',
          ),
          Uri.parse(
            'android.resource://dev.morninglight.ember_audio/drawable/ic_tab_library',
          ),
        );
      },
    );

    test(
      'formatArtistShuffleSubtitle matches CarPlay artist header formatting',
      () {
        expect(
          MediaKitAudioHandler.formatArtistShuffleSubtitle(
            albumCount: 1,
            totalTracks: 9,
            genre: 'Goth Rock',
          ),
          equals('1 album · 9 tracks · Goth Rock'),
        );

        expect(
          MediaKitAudioHandler.formatArtistShuffleSubtitle(
            albumCount: 3,
            totalTracks: 34,
            genre: 'Heavy Metal',
          ),
          equals('3 albums · 34 tracks · Heavy Metal'),
        );

        expect(
          MediaKitAudioHandler.formatArtistShuffleSubtitle(
            albumCount: 2,
            totalTracks: 12,
            genre: null,
          ),
          equals('2 albums · 12 tracks'),
        );
      },
    );

    test('formatAlbumSubtitle formats album release year and track count', () {
      // Same artist as current artist: show release year and song count
      expect(
        MediaKitAudioHandler.formatAlbumSubtitle(
          albumArtist: 'The 69 Eyes',
          currentArtist: 'The 69 Eyes',
          year: 2001,
          trackCount: 9,
        ),
        equals('2001 · 9 songs'),
      );

      // Same artist, no year: fallback to song count
      expect(
        MediaKitAudioHandler.formatAlbumSubtitle(
          albumArtist: 'The 69 Eyes',
          currentArtist: 'The 69 Eyes',
          year: null,
          trackCount: 9,
        ),
        equals('9 songs'),
      );

      // Different artist (compilation / featured): show artist name, year, and songs
      expect(
        MediaKitAudioHandler.formatAlbumSubtitle(
          albumArtist: 'Various Artists',
          currentArtist: 'The 69 Eyes',
          year: 2005,
          trackCount: 15,
        ),
        equals('Various Artists · 2005 · 15 songs'),
      );
    });

    test(
      'formatAlbumShuffleSubtitle matches CarPlay album header formatting',
      () {
        expect(
          MediaKitAudioHandler.formatAlbumShuffleSubtitle(
            artistName: 'The 69 Eyes',
            genre: 'Goth Rock',
            year: 2001,
          ),
          equals('The 69 Eyes · Goth Rock · 2001'),
        );

        expect(
          MediaKitAudioHandler.formatAlbumShuffleSubtitle(
            artistName: 'The Cure',
            genre: 'Post-Punk',
            year: null,
          ),
          equals('The Cure · Post-Punk'),
        );
      },
    );
  });
}
