// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/library/data/repositories/lyrics_repository_impl.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;

class MockTrackTagRepository extends Mock implements TrackTagRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockTrackTagRepository trackTagRepository;
  late LyricsRepositoryImpl lyricsRepository;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lyrics_test');

    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          if (methodCall.method == 'getApplicationDocumentsDirectory') {
            return tempDir.path;
          }
          return null;
        });

    trackTagRepository = MockTrackTagRepository();
    lyricsRepository = LyricsRepositoryImpl(trackTagRepository);

    when(
      () => trackTagRepository.getTagsForTrack(any()),
    ).thenAnswer((_) async => const Success([]));
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Track createTestTrack(String path, {String id = 'test-track-1'}) {
    return Track(
      id: id,
      path: path,
      title: 'Test Song',
      artist: 'Test Artist',
      album: 'Test Album',
      durationMs: 180000,
      format: 'mp3',
      source: .local,
      createdAt: DateTime.now(),
    );
  }

  group('LyricsRepositoryImpl', () {
    test('getLyricsForTrack reads sidecar .lrc file if present', () async {
      final audioFile = File('${tempDir.path}/song.mp3');
      await audioFile.writeAsString('fake audio data');
      final lrcFile = File('${tempDir.path}/song.lrc');
      await lrcFile.writeAsString('[00:10.00]Sidecar lyric');

      final track = createTestTrack(audioFile.path);

      final result = await lyricsRepository.getLyricsForTrack(track);

      expect(result.isSuccess, isTrue);
      final lyrics = (result as Success).value;
      expect(lyrics, isNotNull);
      expect(lyrics!.isSynced, isTrue);
      expect(lyrics.lines.first.text, equals('Sidecar lyric'));
    });

    test(
      'getLyricsForTrack reads DB tags (LYRICS/UNSYNCEDLYRICS/SYNCEDLYRICS)',
      () async {
        final audioFile = File('${tempDir.path}/song2.mp3');
        await audioFile.writeAsString('fake audio data');

        final track = createTestTrack(audioFile.path, id: 'test-track-2');

        when(() => trackTagRepository.getTagsForTrack(track.id)).thenAnswer(
          (_) async => const Success([
            TrackTagEntry(
              tagTypeId: 'SYNCEDLYRICS',
              displayName: 'Synced Lyrics',
              isStandard: true,
              value: '[00:05.00]Tag lyric line',
            ),
          ]),
        );

        final result = await lyricsRepository.getLyricsForTrack(track);

        expect(result.isSuccess, isTrue);
        final lyrics = (result as Success).value;
        expect(lyrics, isNotNull);
        expect(lyrics!.isSynced, isTrue);
        expect(lyrics.lines.first.text, equals('Tag lyric line'));
      },
    );

    test(
      'saveLyricsTagForTrack writes both LYRICS and SYNCEDLYRICS tags for synced lyrics',
      () async {
        final audioFile = File('${tempDir.path}/song3.mp3');
        await audioFile.writeAsString('fake audio data');

        final track = createTestTrack(audioFile.path, id: 'test-track-3');

        when(
          () => trackTagRepository.upsertTags(track.id, {
            'LYRICS': '[00:20.00]Updated lyrics',
            'SYNCEDLYRICS': '[00:20.00]Updated lyrics',
          }),
        ).thenAnswer((_) async => const Success(null));

        final result = await lyricsRepository.saveLyricsTagForTrack(
          track,
          '[00:20.00]Updated lyrics',
        );

        expect(result.isSuccess, isTrue);
        final lyrics = (result as Success).value;
        expect(lyrics.isSynced, isTrue);
        expect(lyrics.lines.first.text, equals('Updated lyrics'));

        final expectedLrcFile = File(
          p.join(tempDir.path, 'lyrics', 'test-track-3.lrc'),
        );
        expect(await expectedLrcFile.exists(), isTrue);
        expect(
          await expectedLrcFile.readAsString(),
          equals('[00:20.00]Updated lyrics'),
        );
      },
    );

    test(
      'getLyricsForTrack parses LYRICS tag as synced when timestamps exist',
      () async {
        final audioFile = File('${tempDir.path}/song4.mp3');
        await audioFile.writeAsString('fake audio data');

        final track = createTestTrack(audioFile.path, id: 'test-track-4');

        when(() => trackTagRepository.getTagsForTrack(track.id)).thenAnswer(
          (_) async => const Success([
            TrackTagEntry(
              tagTypeId: 'LYRICS',
              displayName: 'Lyrics',
              isStandard: true,
              value: '[01:15.50]Line 1\n[01:20.00]Line 2',
            ),
          ]),
        );

        final result = await lyricsRepository.getLyricsForTrack(track);

        expect(result.isSuccess, isTrue);
        final lyrics = (result as Success).value;
        expect(lyrics, isNotNull);
        expect(lyrics!.isSynced, isTrue);
        expect(lyrics.lines.length, equals(2));
        expect(lyrics.lines[0].text, equals('Line 1'));
        expect(
          lyrics.lines[0].timestamp,
          equals(const Duration(minutes: 1, seconds: 15, milliseconds: 500)),
        );
        expect(lyrics.lines[1].text, equals('Line 2'));
      },
    );

    test(
      'getLyricsForTrack parses LYRICS tag as unsynced when no timestamps exist',
      () async {
        final audioFile = File('${tempDir.path}/song5.mp3');
        await audioFile.writeAsString('fake audio data');

        final track = createTestTrack(audioFile.path, id: 'test-track-5');

        when(() => trackTagRepository.getTagsForTrack(track.id)).thenAnswer(
          (_) async => const Success([
            TrackTagEntry(
              tagTypeId: 'LYRICS',
              displayName: 'Lyrics',
              isStandard: true,
              value:
                  'Plain unsynced lyrics line 1\nPlain unsynced lyrics line 2',
            ),
          ]),
        );

        final result = await lyricsRepository.getLyricsForTrack(track);

        expect(result.isSuccess, isTrue);
        final lyrics = (result as Success).value;
        expect(lyrics, isNotNull);
        expect(lyrics!.isSynced, isFalse);
        expect(lyrics.lines.length, equals(2));
        expect(lyrics.lines[0].text, equals('Plain unsynced lyrics line 1'));
        expect(lyrics.lines[0].timestamp, isNull);
      },
    );

    test(
      'getLyricsForTrack prefers SYNCEDLYRICS over unsynced LYRICS tag',
      () async {
        final audioFile = File('${tempDir.path}/song6.mp3');
        await audioFile.writeAsString('fake audio data');

        final track = createTestTrack(audioFile.path, id: 'test-track-6');

        when(() => trackTagRepository.getTagsForTrack(track.id)).thenAnswer(
          (_) async => const Success([
            TrackTagEntry(
              tagTypeId: 'LYRICS',
              displayName: 'Lyrics',
              isStandard: true,
              value: 'Plain unsynced text',
            ),
            TrackTagEntry(
              tagTypeId: 'SYNCEDLYRICS',
              displayName: 'Synced Lyrics',
              isStandard: true,
              value: '[00:30.00]Synced lyric line',
            ),
          ]),
        );

        final result = await lyricsRepository.getLyricsForTrack(track);

        expect(result.isSuccess, isTrue);
        final lyrics = (result as Success).value;
        expect(lyrics, isNotNull);
        expect(lyrics!.isSynced, isTrue);
        expect(lyrics.lines.first.text, equals('Synced lyric line'));
      },
    );

    test(
      'saveLyricsTagForTrack writes UNSYNCEDLYRICS for plain lyrics',
      () async {
        final audioFile = File('${tempDir.path}/song7.mp3');
        await audioFile.writeAsString('fake audio data');

        final track = createTestTrack(audioFile.path, id: 'test-track-7');

        when(
          () => trackTagRepository.upsertTags(track.id, {
            'LYRICS': 'Just some plain text',
            'UNSYNCEDLYRICS': 'Just some plain text',
          }),
        ).thenAnswer((_) async => const Success(null));

        final result = await lyricsRepository.saveLyricsTagForTrack(
          track,
          'Just some plain text',
        );

        expect(result.isSuccess, isTrue);
        final lyrics = (result as Success).value;
        expect(lyrics.isSynced, isFalse);
        expect(lyrics.lines.first.text, equals('Just some plain text'));
      },
    );
  });
}
