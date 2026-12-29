// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/presentation/widgets/artwork_pie.dart';
import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
import 'package:ember_audio/core/services/playback_power_mode.dart';
import 'package:ember_audio/core/theme/dynamic_theme_service.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/lyrics_repository.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerRepository extends Mock implements PlayerRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockLyricsRepository extends Mock implements LyricsRepository {}

class MockPlaylistRepository extends Mock implements PlaylistRepository {}

class MockPlaybackPowerMode extends Mock implements PlaybackPowerMode {}

class FakeTrack extends Fake implements Track {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(FakeTrack());
  });

  group('Track Artwork Update & Cache Invalidation', () {
    test('ArtworkPie and MediaTileMetrics clearCache run without error', () {
      ArtworkPie.clearCache();
      ArtworkPie.evict('/non/existent/path.jpg');
      MediaTileMetrics.clearCache();
      expect(true, isTrue);
    });

    test('DynamicThemeService invalidate and clearCache', () {
      final service = DynamicThemeService();
      service.invalidate('track_123');
      service.clearCache();
      expect(true, isTrue);
    });

    test(
      'PlayerBloc immediately reflects updated artwork on PlayerTracksUpdated',
      () async {
        final playerRepository = MockPlayerRepository();
        final settingsRepository = MockSettingsRepository();
        final libraryRepository = MockLibraryRepository();
        final lyricsRepository = MockLyricsRepository();
        final playlistRepository = MockPlaylistRepository();
        final playbackPowerMode = MockPlaybackPowerMode();

        final currentTrackController = StreamController<Track?>.broadcast();
        final playingController = StreamController<bool>.broadcast();
        final positionController = StreamController<Duration>.broadcast();
        final durationController = StreamController<Duration>.broadcast();
        final queueController = StreamController<List<Track>>.broadcast();
        final amplitudeController = StreamController<List<double>>.broadcast();
        final errorController = StreamController<String>.broadcast();
        final settingsController =
            StreamController<PlayerSettingsEntity>.broadcast();
        final foregroundController = StreamController<bool>.broadcast();

        when(
          () => playerRepository.currentTrackStream,
        ).thenAnswer((_) => currentTrackController.stream);
        when(
          () => playerRepository.playingStream,
        ).thenAnswer((_) => playingController.stream);
        when(
          () => playerRepository.positionStream,
        ).thenAnswer((_) => positionController.stream);
        when(
          () => playerRepository.bufferedPositionStream,
        ).thenAnswer((_) => Stream.value(Duration.zero));
        when(
          () => playerRepository.bufferingStream,
        ).thenAnswer((_) => Stream.value(false));
        when(
          () => playerRepository.durationStream,
        ).thenAnswer((_) => durationController.stream);
        when(
          () => playerRepository.queueStream,
        ).thenAnswer((_) => queueController.stream);
        when(
          () => playerRepository.amplitudeStream,
        ).thenAnswer((_) => amplitudeController.stream);
        when(
          () => playerRepository.errorStream,
        ).thenAnswer((_) => errorController.stream);
        when(
          () => playerRepository.sleepTimerStream,
        ).thenAnswer((_) => const Stream.empty());
        when(
          () => playerRepository.setVisualizerActive(any()),
        ).thenReturn(null);
        when(() => playbackPowerMode.isForeground).thenReturn(true);
        when(
          () => playbackPowerMode.foregroundStream,
        ).thenAnswer((_) => foregroundController.stream);
        when(
          () => settingsRepository.watchSettings(),
        ).thenAnswer((_) => settingsController.stream);
        when(
          () => settingsRepository.getSettings(),
        ).thenAnswer((_) async => const Success(PlayerSettingsEntity.defaults));
        when(
          () => libraryRepository.markTrackPlayed(any()),
        ).thenAnswer((_) async => const Success(null));
        when(
          () => lyricsRepository.getLyricsForTrack(any()),
        ).thenAnswer((_) async => const Success(null));
        when(
          () => playerRepository.updateTracksMetadata(any()),
        ).thenAnswer((_) async => const Success(null));

        final bloc = PlayerBloc(
          playerRepository,
          settingsRepository,
          libraryRepository,
          lyricsRepository,
          playlistRepository,
          playbackPowerMode,
        );
        bloc.add(const PlayerStarted());
        await pumpEventQueue();

        final initialTrack = Track(
          id: 'track_1',
          title: 'Original Title',
          artist: 'Artist',
          album: 'Album',
          durationMs: 120000,
          path: '/music/track_1.mp3',
          format: 'mp3',
          source: TrackSource.local,
          createdAt: DateTime(2025, 1, 1),
          artworkPath: '/arts/old_art.jpg',
          smallArtworkPath: '/arts/old_art_128.jpg',
          mediumArtworkPath: '/arts/old_art_512.jpg',
          largeArtworkPath: '/arts/old_art_2048.jpg',
        );

        // Simulate initial playback state loaded across combined streams
        playingController.add(true);
        positionController.add(Duration.zero);
        durationController.add(const Duration(seconds: 120));
        queueController.add([initialTrack]);
        settingsController.add(PlayerSettingsEntity.defaults);
        currentTrackController.add(initialTrack);
        await pumpEventQueue();

        expect(
          bloc.state.currentTrack?.artworkPath,
          equals('/arts/old_art.jpg'),
        );

        final updatedTrack = initialTrack.copyWith(
          artworkPath: '/arts/new_art.jpg',
          smallArtworkPath: '/thumbnails/hash_128.jpg',
          mediumArtworkPath: '/thumbnails/hash_512.jpg',
          largeArtworkPath: '/thumbnails/hash_2048.jpg',
        );

        bloc.add(PlayerTracksUpdated([updatedTrack]));
        await pumpEventQueue();

        expect(
          bloc.state.currentTrack?.artworkPath,
          equals('/arts/new_art.jpg'),
        );
        expect(
          bloc.state.currentTrack?.smallArtworkPath,
          equals('/thumbnails/hash_128.jpg'),
        );
        expect(
          bloc.state.currentTrack?.mediumArtworkPath,
          equals('/thumbnails/hash_512.jpg'),
        );
        expect(
          bloc.state.currentTrack?.largeArtworkPath,
          equals('/thumbnails/hash_2048.jpg'),
        );

        verify(
          () => playerRepository.updateTracksMetadata([updatedTrack]),
        ).called(1);

        await bloc.close();
        await currentTrackController.close();
        await playingController.close();
        await positionController.close();
        await durationController.close();
        await queueController.close();
        await amplitudeController.close();
        await errorController.close();
        await settingsController.close();
        await foregroundController.close();
      },
    );
  });
}
