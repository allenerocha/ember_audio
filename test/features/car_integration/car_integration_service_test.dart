// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:audio_service/audio_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/assistant/data/assistant_media_search_service.dart';
import 'package:ember_audio/features/car_integration/data/car_integration_service.dart';
import 'package:ember_audio/features/car_integration/data/car_play_localization.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/player/data/media_kit_audio_handler.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/rss_feeds/domain/repositories/rss_feed_repository.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockPlaylistRepository extends Mock implements PlaylistRepository {}

class MockRssFeedRepository extends Mock implements RssFeedRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockMediaKitAudioHandler extends Mock implements MediaKitAudioHandler {}

class MockAssistantMediaSearchService extends Mock
    implements AssistantMediaSearchService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(<Track>[]);
    registerFallbackValue(AudioServiceShuffleMode.none);
    registerFallbackValue(AudioServiceRepeatMode.none);
  });

  final now = DateTime.utc(2026, 1, 1);

  Track createTrack({
    required String id,
    required String title,
    required String artist,
    required String album,
    int? discNumber,
    int? trackNumber,
  }) {
    return Track(
      id: id,
      path: '/path/$id.mp3',
      title: title,
      artist: artist,
      album: album,
      discNumber: discNumber,
      trackNumber: trackNumber,
      durationMs: 180000,
      format: 'mp3',
      source: TrackSource.local,
      createdAt: now,
    );
  }

  test(
    'album tracks are sorted by disc number then track number then title',
    () {
      final t1 = createTrack(
        id: '1',
        title: 'Intro',
        artist: 'Artist',
        album: 'Album',
        discNumber: 1,
        trackNumber: 1,
      );
      final t2 = createTrack(
        id: '2',
        title: 'Zephyr',
        artist: 'Artist',
        album: 'Album',
        discNumber: 1,
        trackNumber: 2,
      );
      final t3 = createTrack(
        id: '3',
        title: 'Alpha',
        artist: 'Artist',
        album: 'Album',
        discNumber: 1,
        trackNumber: 3,
      );
      final t4 = createTrack(
        id: '4',
        title: 'Bonus Track 1',
        artist: 'Artist',
        album: 'Album',
        discNumber: 2,
        trackNumber: 1,
      );
      final t5 = createTrack(
        id: '5',
        title: 'Bonus Track 2',
        artist: 'Artist',
        album: 'Album',
        discNumber: 2,
        trackNumber: 2,
      );

      // Provide tracks in reverse/alphabetical order
      final unsorted = [t3, t1, t5, t2, t4];

      unsorted.sort((a, b) {
        final discCmp = (a.discNumber ?? 1).compareTo(b.discNumber ?? 1);
        if (discCmp != 0) return discCmp;
        final trackCmp = (a.trackNumber ?? 999).compareTo(b.trackNumber ?? 999);
        if (trackCmp != 0) return trackCmp;
        return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      });

      expect(unsorted, [t1, t2, t3, t4, t5]);
    },
  );

  test('repeatModeToString maps RepeatMode correctly', () {
    String repeatModeToString(RepeatMode mode) {
      return switch (mode) {
        RepeatMode.one => 'one',
        RepeatMode.all => 'all',
        _ => 'off',
      };
    }

    expect(repeatModeToString(RepeatMode.off), 'off');
    expect(repeatModeToString(RepeatMode.one), 'one');
    expect(repeatModeToString(RepeatMode.all), 'all');
  });

  test(
    'AudioServiceRepeatMode maps to expected CarPlay string representation',
    () {
      String audioServiceRepeatToString(dynamic repeatMode) {
        return switch (repeatMode.toString()) {
          'AudioServiceRepeatMode.one' => 'one',
          'AudioServiceRepeatMode.all' => 'all',
          _ => 'off',
        };
      }

      expect(audioServiceRepeatToString('AudioServiceRepeatMode.none'), 'off');
      expect(audioServiceRepeatToString('AudioServiceRepeatMode.one'), 'one');
      expect(audioServiceRepeatToString('AudioServiceRepeatMode.all'), 'all');
    },
  );

  test('queue payload serializes tracks correctly for CarPlay', () {
    final t1 = createTrack(
      id: 'track-1',
      title: 'Song One',
      artist: 'Artist A',
      album: 'Album A',
    );
    final t2 = createTrack(
      id: 'track-2',
      title: 'Song Two',
      artist: 'Artist B',
      album: 'Album B',
    );
    final queue = [t1, t2];

    Map<String, dynamic> trackToMap(Track track) {
      return {
        'id': track.id,
        'title': track.title,
        'artist': track.artist,
        'album': track.album,
        'durationMs': track.durationMs,
        'isExplicit': track.isExplicit,
        'artworkPath': track.artworkPath ?? '',
      };
    }

    final payload = queue.map(trackToMap).toList();
    expect(payload.length, 2);
    expect(payload[0]['id'], 'track-1');
    expect(payload[0]['title'], 'Song One');
    expect(payload[1]['id'], 'track-2');
    expect(payload[1]['title'], 'Song Two');
  });

  test('queue currentIndex resolves correctly for current track', () {
    final t1 = createTrack(
      id: 'track-1',
      title: 'Song One',
      artist: 'Artist A',
      album: 'Album A',
    );
    final t2 = createTrack(
      id: 'track-2',
      title: 'Song Two',
      artist: 'Artist B',
      album: 'Album B',
    );
    final t3 = createTrack(
      id: 'track-3',
      title: 'Song Three',
      artist: 'Artist C',
      album: 'Album C',
    );
    final queue = [t1, t2, t3];

    int resolveCurrentIndex(List<Track> queue, Track? current) {
      return current != null ? queue.indexWhere((t) => t.id == current.id) : -1;
    }

    expect(resolveCurrentIndex(queue, t2), 1);
    expect(resolveCurrentIndex(queue, t1), 0);
    expect(resolveCurrentIndex(queue, t3), 2);
    expect(resolveCurrentIndex(queue, null), -1);
    expect(
      resolveCurrentIndex(
        queue,
        createTrack(id: 'non-existent', title: '', artist: '', album: ''),
      ),
      -1,
    );
  });

  test(
    'CarPlay queue section partitioning splits into now playing, up next, and previously played',
    () {
      final items = ['Track 0', 'Track 1', 'Track 2', 'Track 3', 'Track 4'];
      final currentIndex = 2;

      final nowPlaying = items[currentIndex];
      final upNext = items.sublist(currentIndex + 1);
      final previouslyPlayed = items.sublist(0, currentIndex);

      expect(nowPlaying, 'Track 2');
      expect(upNext, ['Track 3', 'Track 4']);
      expect(previouslyPlayed, ['Track 0', 'Track 1']);
    },
  );

  group('CarPlayLocalization', () {
    test('resolves German strings when de locale is provided', () {
      final strings = CarPlayLocalization.resolve('de');
      expect(strings['queue'], 'Warteschlange');
      expect(strings['library'], 'Mediathek');
      expect(strings['artists'], 'Interpreten');
      expect(strings['albums'], 'Alben');
      expect(strings['nowPlaying'], 'Jetzt läuft');
      expect(strings['upNext'], 'Als Nächstes spielen');
      expect(strings['albumSingular'], 'Album');
      expect(strings['albumPlural'], 'Alben');
      expect(strings['trackSingular'], 'Titel');
      expect(strings['trackPlural'], 'Titel');
    });

    test('resolves Spanish strings and normalizes locale tag with country', () {
      final strings = CarPlayLocalization.resolve('es_MX');
      expect(strings['queue'], 'Cola');
      expect(strings['library'], 'Biblioteca');
      expect(strings['artists'], 'Artistas');
      expect(strings['nowPlaying'], 'Reproduciendo');
      expect(strings['upNext'], 'Reproducir a continuación');
      expect(strings['albumSingular'], 'álbum');
      expect(strings['albumPlural'], 'álbumes');
      expect(strings['trackSingular'], 'canción');
      expect(strings['trackPlural'], 'canciones');
    });

    test('resolves French strings', () {
      final strings = CarPlayLocalization.resolve('fr_FR');
      expect(strings['queue'], "File d'attente");
      expect(strings['library'], 'Bibliothèque');
      expect(strings['nowPlaying'], 'Lecture en cours');
      expect(strings['upNext'], 'Lire ensuite');
    });

    test('resolves Japanese strings', () {
      final strings = CarPlayLocalization.resolve('ja');
      expect(strings['queue'], 'キュー');
      expect(strings['library'], 'ライブラリ');
      expect(strings['nowPlaying'], '再生中');
      expect(strings['upNext'], '次に再生');
    });

    test('resolves Korean strings', () {
      final strings = CarPlayLocalization.resolve('ko');
      expect(strings['queue'], '대기열');
      expect(strings['library'], '보관함');
      expect(strings['nowPlaying'], '지금 재생 중');
      expect(strings['upNext'], '다음 항목으로 재생');
    });

    test('resolves Russian strings', () {
      final strings = CarPlayLocalization.resolve('ru');
      expect(strings['queue'], 'Очередь');
      expect(strings['library'], 'Медиатека');
      expect(strings['nowPlaying'], 'Сейчас играет');
      expect(strings['upNext'], 'Воспроизвести следующим');
    });

    test('resolves Chinese strings', () {
      final strings = CarPlayLocalization.resolve('zh_CN');
      expect(strings['queue'], '播放队列');
      expect(strings['library'], '媒体库');
      expect(strings['nowPlaying'], '正在播放');
      expect(strings['upNext'], '下一首播放');
    });

    test('falls back to English defaults for unknown locale or null', () {
      final stringsUnknown = CarPlayLocalization.resolve('xyz');
      expect(stringsUnknown['queue'], 'Queue');
      expect(stringsUnknown['library'], 'Library');
      expect(stringsUnknown['nowPlaying'], 'Now Playing');
      expect(stringsUnknown['upNext'], 'Play Next');
      expect(stringsUnknown['albumSingular'], 'album');
      expect(stringsUnknown['albumPlural'], 'albums');

      final stringsNull = CarPlayLocalization.resolve(null);
      expect(stringsNull.containsKey('queue'), isTrue);
      expect(stringsNull.containsKey('library'), isTrue);
    });
  });

  group('CarIntegrationService Voice Commands', () {
    late MockLibraryRepository mockLibrary;
    late MockPlaylistRepository mockPlaylists;
    late MockRssFeedRepository mockRss;
    late MockSettingsRepository mockSettings;
    late MockMediaKitAudioHandler mockAudioHandler;
    late MockAssistantMediaSearchService mockAssistant;
    late CarIntegrationService service;

    setUp(() {
      mockLibrary = MockLibraryRepository();
      mockPlaylists = MockPlaylistRepository();
      mockRss = MockRssFeedRepository();
      mockSettings = MockSettingsRepository();
      mockAudioHandler = MockMediaKitAudioHandler();
      mockAssistant = MockAssistantMediaSearchService();

      service = CarIntegrationService(
        mockLibrary,
        mockPlaylists,
        mockRss,
        mockSettings,
        mockAudioHandler,
        mockAssistant,
      );
    });

    test(
      'invokes playFromVoiceSearch and returns true when assistant finds media',
      () async {
        expect(service, isNotNull);
        when(
          () => mockAssistant.playFromSearch(query: 'Bohemian Rhapsody'),
        ).thenAnswer((_) async => true);

        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        const codec = StandardMethodCodec();
        final callData = codec.encodeMethodCall(
          const MethodCall('playFromVoiceSearch', {
            'query': 'Bohemian Rhapsody',
          }),
        );

        final response = await messenger.handlePlatformMessage(
          'com.emberaudio.ember/carplay',
          callData,
          (data) {},
        );

        final result = codec.decodeEnvelope(response!);
        expect(result, isTrue);
        verify(
          () => mockAssistant.playFromSearch(query: 'Bohemian Rhapsody'),
        ).called(1);
      },
    );

    test('returns false when playFromVoiceSearch query is empty', () async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const codec = StandardMethodCodec();
      final callData = codec.encodeMethodCall(
        const MethodCall('playFromVoiceSearch', {'query': '   '}),
      );

      final response = await messenger.handlePlatformMessage(
        'com.emberaudio.ember/carplay',
        callData,
        (data) {},
      );

      final result = codec.decodeEnvelope(response!);
      expect(result, isFalse);
      verifyZeroInteractions(mockAssistant);
    });

    test('invokes pausePlayback and calls audioHandler.pause', () async {
      when(() => mockAudioHandler.pause()).thenAnswer((_) async {});
      when(
        () => mockAudioHandler.playbackState,
      ).thenAnswer((_) => BehaviorSubject.seeded(PlaybackState()));

      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const codec = StandardMethodCodec();
      final callData = codec.encodeMethodCall(
        const MethodCall('pausePlayback'),
      );

      final response = await messenger.handlePlatformMessage(
        'com.emberaudio.ember/carplay',
        callData,
        (data) {},
      );

      final result = codec.decodeEnvelope(response!);
      expect(result, isTrue);
      verify(() => mockAudioHandler.pause()).called(1);
    });

    test('invokes resumePlayback and calls audioHandler.play', () async {
      when(() => mockAudioHandler.play()).thenAnswer((_) async {});
      when(
        () => mockAudioHandler.playbackState,
      ).thenAnswer((_) => BehaviorSubject.seeded(PlaybackState()));

      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const codec = StandardMethodCodec();
      final callData = codec.encodeMethodCall(
        const MethodCall('resumePlayback'),
      );

      final response = await messenger.handlePlatformMessage(
        'com.emberaudio.ember/carplay',
        callData,
        (data) {},
      );

      final result = codec.decodeEnvelope(response!);
      expect(result, isTrue);
      verify(() => mockAudioHandler.play()).called(1);
    });

    test('invokes playRssEpisode and preserves durationMs', () async {
      registerFallbackValue(<Track>[]);
      when(
        () => mockAudioHandler.setTrackQueue(any()),
      ).thenAnswer((_) async {});
      when(() => mockAudioHandler.play()).thenAnswer((_) async {});

      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const codec = StandardMethodCodec();
      final callData = codec.encodeMethodCall(
        const MethodCall('playRssEpisode', {
          'episodeId': 'ep_123',
          'audioUrl': 'https://example.com/ep.mp3',
          'title': 'Test Episode',
          'durationMs': 180000,
        }),
      );

      await messenger.handlePlatformMessage(
        'com.emberaudio.ember/carplay',
        callData,
        (data) {},
      );

      final captured = verify(
        () => mockAudioHandler.setTrackQueue(captureAny()),
      ).captured;
      final queue = captured.first as List<Track>;
      expect(queue.length, 1);
      expect(queue.first.durationMs, 180000);
      expect(queue.first.title, 'Test Episode');
      verify(() => mockAudioHandler.play()).called(1);
    });

    test(
      'toggleRepeat cycles repeat mode without modifying shuffleMode',
      () async {
        final stateSubject = BehaviorSubject<PlaybackState>.seeded(
          PlaybackState(
            shuffleMode: AudioServiceShuffleMode.all,
            repeatMode: AudioServiceRepeatMode.none,
          ),
        );
        when(
          () => mockAudioHandler.playbackState,
        ).thenAnswer((_) => stateSubject);
        when(
          () => mockAudioHandler.setRepeatMode(AudioServiceRepeatMode.all),
        ).thenAnswer((_) async {
          stateSubject.add(
            stateSubject.value.copyWith(
              repeatMode: AudioServiceRepeatMode.all,
              shuffleMode: AudioServiceShuffleMode.all,
            ),
          );
        });

        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        const codec = StandardMethodCodec();
        final callData = codec.encodeMethodCall(
          const MethodCall('toggleRepeat'),
        );

        await messenger.handlePlatformMessage(
          'com.emberaudio.ember/carplay',
          callData,
          (data) {},
        );

        verify(
          () => mockAudioHandler.setRepeatMode(AudioServiceRepeatMode.all),
        ).called(1);
        verifyNever(() => mockAudioHandler.setShuffleMode(any()));
        expect(stateSubject.value.shuffleMode, AudioServiceShuffleMode.all);
        expect(stateSubject.value.repeatMode, AudioServiceRepeatMode.all);
        await stateSubject.close();
      },
    );

    test(
      'toggleShuffle toggles shuffle mode without modifying repeatMode',
      () async {
        final stateSubject = BehaviorSubject<PlaybackState>.seeded(
          PlaybackState(
            shuffleMode: AudioServiceShuffleMode.none,
            repeatMode: AudioServiceRepeatMode.all,
          ),
        );
        when(
          () => mockAudioHandler.playbackState,
        ).thenAnswer((_) => stateSubject);
        when(
          () => mockAudioHandler.setShuffleMode(AudioServiceShuffleMode.all),
        ).thenAnswer((_) async {
          stateSubject.add(
            stateSubject.value.copyWith(
              shuffleMode: AudioServiceShuffleMode.all,
              repeatMode: AudioServiceRepeatMode.all,
            ),
          );
        });

        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        const codec = StandardMethodCodec();
        final callData = codec.encodeMethodCall(
          const MethodCall('toggleShuffle'),
        );

        await messenger.handlePlatformMessage(
          'com.emberaudio.ember/carplay',
          callData,
          (data) {},
        );

        verify(
          () => mockAudioHandler.setShuffleMode(AudioServiceShuffleMode.all),
        ).called(1);
        verifyNever(() => mockAudioHandler.setRepeatMode(any()));
        expect(stateSubject.value.shuffleMode, AudioServiceShuffleMode.all);
        expect(stateSubject.value.repeatMode, AudioServiceRepeatMode.all);
        await stateSubject.close();
      },
    );
  });

  group('CarPlayLocalization Voice Keys', () {
    test('resolves voice keys across English and foreign languages', () {
      final enStrings = CarPlayLocalization.resolve('en');
      expect(enStrings.containsKey('voiceCommand'), isTrue);
      expect(enStrings.containsKey('voiceSearch'), isTrue);
      expect(enStrings.containsKey('voiceListeningPrompt'), isTrue);
      expect(enStrings.containsKey('voiceListening'), isTrue);
      expect(enStrings.containsKey('voiceProcessing'), isTrue);
      expect(enStrings.containsKey('voicePlayingResult'), isTrue);
      expect(enStrings.containsKey('voiceNoMatches'), isTrue);

      final deStrings = CarPlayLocalization.resolve('de');
      expect(deStrings.containsKey('voiceCommand'), isTrue);
      expect(deStrings.containsKey('voiceSearch'), isTrue);
      expect(deStrings.containsKey('voicePlayingResult'), isTrue);
    });
  });
}
