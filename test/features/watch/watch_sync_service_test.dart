// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:audio_service/audio_service.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/player/data/media_kit_audio_handler.dart';
import 'package:ember_audio/features/watch/data/watch_sync_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';

class MockMediaKitAudioHandler extends Mock implements MediaKitAudioHandler {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockMediaKitAudioHandler audioHandler;
  late WatchSyncService service;
  late BehaviorSubject<Track?> currentTrackSubject;
  late BehaviorSubject<PlaybackState> playbackStateSubject;
  late List<MethodCall> channelCalls;

  const channel = MethodChannel('com.emberaudio/watch');

  final sampleTrack1 = Track(
    id: 'track_1',
    title: 'First Song',
    artist: 'First Artist',
    album: 'First Album',
    path: '/path/1.mp3',
    format: 'mp3',
    durationMs: 200000,
    source: TrackSource.local,
    createdAt: DateTime.now(),
  );

  final sampleTrack2 = Track(
    id: 'track_2',
    title: 'Second Song',
    artist: 'Second Artist',
    album: 'Second Album',
    path: '/path/2.mp3',
    format: 'mp3',
    durationMs: 180000,
    source: TrackSource.local,
    createdAt: DateTime.now(),
  );

  setUp(() {
    audioHandler = MockMediaKitAudioHandler();
    currentTrackSubject = BehaviorSubject<Track?>.seeded(sampleTrack1);
    playbackStateSubject = BehaviorSubject<PlaybackState>.seeded(
      PlaybackState(playing: true, updatePosition: Duration.zero),
    );

    channelCalls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          channelCalls.add(call);
          return null;
        });

    when(
      () => audioHandler.currentTrackSubject,
    ).thenAnswer((_) => currentTrackSubject);
    when(
      () => audioHandler.playbackState,
    ).thenAnswer((_) => playbackStateSubject);
    when(() => audioHandler.currentTrack).thenReturn(sampleTrack1);
    when(() => audioHandler.isPlaying).thenReturn(true);

    service = WatchSyncService(audioHandler);
  });

  tearDown(() async {
    await service.dispose();
    await currentTrackSubject.close();
    await playbackStateSubject.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('initial sync sends playback info once', () async {
    await service.initialize();
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(channelCalls.length, equals(1));
    expect(channelCalls.first.method, equals('updatePlayback'));
    expect(channelCalls.first.arguments, contains('First Song'));
    expect(channelCalls.first.arguments, contains('First Artist'));
  });

  test('does not spam watch bridge on regular linear position ticks', () async {
    await service.initialize();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(channelCalls.length, equals(1));

    // Simulate 10 linear position ticks 200ms apart
    for (var i = 1; i <= 10; i++) {
      playbackStateSubject.add(
        PlaybackState(
          playing: true,
          updatePosition: Duration(milliseconds: i * 200),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }

    // Still only the 1 initial call, no channel flood
    expect(channelCalls.length, equals(1));
  });

  test('syncs immediately when play/pause state toggles', () async {
    await service.initialize();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(channelCalls.length, equals(1));

    // Pause playback
    playbackStateSubject.add(
      PlaybackState(
        playing: false,
        updatePosition: const Duration(seconds: 12),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(channelCalls.length, equals(2));
    expect(channelCalls.last.arguments, contains('"isPlaying":false'));

    // Resume playback
    playbackStateSubject.add(
      PlaybackState(playing: true, updatePosition: const Duration(seconds: 12)),
    );
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(channelCalls.length, equals(3));
    expect(channelCalls.last.arguments, contains('"isPlaying":true'));
  });

  test('syncs immediately when current track changes', () async {
    await service.initialize();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(channelCalls.length, equals(1));

    currentTrackSubject.add(sampleTrack2);
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(channelCalls.length, equals(2));
    expect(channelCalls.last.arguments, contains('Second Song'));
  });

  test(
    'syncs immediately on seek discontinuity greater than 3 seconds',
    () async {
      await service.initialize();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(channelCalls.length, equals(1));

      // Seek to 90 seconds (discontinuity > 3s)
      playbackStateSubject.add(
        PlaybackState(
          playing: true,
          updatePosition: const Duration(seconds: 90),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(channelCalls.length, equals(2));
      expect(channelCalls.last.arguments, contains('"positionMs":90000'));
    },
  );
}
