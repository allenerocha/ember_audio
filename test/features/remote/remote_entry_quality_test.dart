// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/remote/presentation/pages/remote_browse_page.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class MockRemoteBloc extends MockBloc<RemoteEvent, RemoteState>
    implements RemoteBloc {}

class MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

class MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

void main() {
  group('RemoteEntry qualityLabel & qualityTooltip', () {
    test('returns null for directories', () {
      const entry = RemoteEntry(
        name: 'Rock',
        path: 'id:123',
        isDirectory: true,
        format: 'flac',
        bitDepth: 24,
        sampleRate: 96000,
      );
      expect(entry.qualityLabel, isNull);
      expect(entry.qualityTooltip, isNull);
    });

    test('formats hi-res lossless FLAC 24/96 correctly', () {
      const entry = RemoteEntry(
        name: 'Track.flac',
        path: 'id:101.flac',
        isDirectory: false,
        format: 'flac',
        bitDepth: 24,
        sampleRate: 96000,
        bitrate: 2840,
      );
      expect(entry.qualityLabel, 'FLAC 24/96');
      expect(entry.qualityTooltip, '24-bit • 96 kHz • 2840 kbps • FLAC');
    });

    test('formats standard CD-quality FLAC 16/44.1 correctly', () {
      const entry = RemoteEntry(
        name: 'Track.flac',
        path: 'id:102.flac',
        isDirectory: false,
        format: 'flac',
        bitDepth: 16,
        sampleRate: 44100,
        bitrate: 850,
      );
      expect(entry.qualityLabel, 'FLAC 16/44.1');
      expect(entry.qualityTooltip, '16-bit • 44.1 kHz • 850 kbps • FLAC');
    });

    test('formats ALAC and WAV with bit depth and sample rate', () {
      const alac = RemoteEntry(
        name: 'Track.m4a',
        path: 'id:103.m4a',
        isDirectory: false,
        format: 'alac',
        bitDepth: 24,
        sampleRate: 48000,
      );
      expect(alac.qualityLabel, 'ALAC 24/48');

      const wav = RemoteEntry(
        name: 'Track.wav',
        path: 'id:104.wav',
        isDirectory: false,
        format: 'wav',
        bitDepth: 16,
        sampleRate: 44100,
      );
      expect(wav.qualityLabel, 'WAV 16/44.1');
    });

    test('formats DSD/DSF tracks correctly', () {
      // DSD64 via sample rate (2.8224 MHz)
      const dsd64 = RemoteEntry(
        name: 'Ashes.dsf',
        path: 'id:201.dsf',
        isDirectory: false,
        format: 'dsf',
        sampleRate: 2822400,
      );
      expect(dsd64.qualityLabel, 'DSD64');
      expect(dsd64.qualityTooltip, '2.8 MHz • DSF');

      // DSD128 via bitrate (~11290 kbps, like in Ghost Prequelle)
      const dsd128 = RemoteEntry(
        name: 'Rats.dsf',
        path: 'id:202.dsf',
        isDirectory: false,
        format: 'dsf',
        bitrate: 11290,
      );
      expect(dsd128.qualityLabel, 'DSD128');
      expect(dsd128.qualityTooltip, '11290 kbps • DSF');
    });

    test('formats lossy MP3 and AAC with bitrate similar to Navidrome', () {
      const mp3 = RemoteEntry(
        name: 'Song.mp3',
        path: 'id:301.mp3',
        isDirectory: false,
        format: 'mp3',
        bitrate: 320,
        sampleRate: 44100,
      );
      expect(mp3.qualityLabel, 'MP3 320');
      expect(mp3.qualityTooltip, '44.1 kHz • 320 kbps • MP3');

      const aac = RemoteEntry(
        name: 'Song.m4a',
        path: 'id:302.m4a',
        isDirectory: false,
        format: 'aac',
        bitrate: 256,
      );
      expect(aac.qualityLabel, 'AAC 256');
    });

    test(
      'falls back gracefully to extension format when bitrate is unavailable',
      () {
        const flacFallback = RemoteEntry(
          name: 'Audio.flac',
          path: 'id:401.flac',
          isDirectory: false,
        );
        expect(flacFallback.qualityLabel, 'FLAC');
        expect(flacFallback.qualityTooltip, 'FLAC');

        const mp3Fallback = RemoteEntry(
          name: 'Audio.mp3',
          path: 'id:402.mp3',
          isDirectory: false,
        );
        expect(mp3Fallback.qualityLabel, 'MP3');
        expect(mp3Fallback.qualityTooltip, 'MP3');
      },
    );
  });

  group('RemoteBrowsePage Quality Column UI', () {
    late MockRemoteBloc remoteBloc;
    late MockSettingsBloc settingsBloc;
    late MockPlayerBloc playerBloc;

    final testServer = RemoteServer(
      id: 'srv_1',
      name: 'Navidrome Server',
      host: 'https://demo.navidrome.org',
      port: 443,
      username: 'user',
      remoteRoot: '/',
      createdAt: DateTime.now(),
      serverType: .subsonic,
    );

    setUp(() {
      remoteBloc = MockRemoteBloc();
      settingsBloc = MockSettingsBloc();
      playerBloc = MockPlayerBloc();

      whenListen(
        settingsBloc,
        const Stream<SettingsState>.empty(),
        initialState: const SettingsState(),
      );
      whenListen(
        playerBloc,
        const Stream<PlayerViewState>.empty(),
        initialState: const PlayerViewState(),
      );
    });

    testWidgets('renders quality badge before import and download action icons', (
      tester,
    ) async {
      const entries = [
        RemoteEntry(
          name: 'Track 1 - Hi-Res.flac',
          path: 'id:1.flac',
          isDirectory: false,
          format: 'flac',
          bitDepth: 24,
          sampleRate: 96000,
          bitrate: 2840,
        ),
        RemoteEntry(
          name: 'Track 2 - MP3.mp3',
          path: 'id:2.mp3',
          isDirectory: false,
          format: 'mp3',
          bitrate: 320,
        ),
      ];

      whenListen(
        remoteBloc,
        const Stream<RemoteState>.empty(),
        initialState: const RemoteState(
          currentPath: 'id:album_1',
          currentPathLabel: 'Sample Album',
          browseEntries: entries,
          pathHistory: ['id:root'],
          isLoading: false,
          isBrowsing: false,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MultiBlocProvider(
            providers: [
              BlocProvider<RemoteBloc>.value(value: remoteBloc),
              BlocProvider<SettingsBloc>.value(value: settingsBloc),
              BlocProvider<PlayerBloc>.value(value: playerBloc),
            ],
            child: RemoteBrowsePage(server: testServer),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify quality badges are rendered
      expect(find.text('FLAC 24/96'), findsOneWidget);
      expect(find.text('MP3 320'), findsOneWidget);

      // Verify import (library_add) and download icons are rendered
      expect(find.byIcon(Icons.library_add), findsNWidgets(2));
      expect(find.byIcon(Icons.download), findsNWidgets(2));

      // Verify horizontal ordering: quality badge is located to the left of the download icon
      final qualityBadgeOffset = tester.getTopLeft(find.text('FLAC 24/96'));
      final downloadIconOffset = tester.getTopLeft(
        find.byIcon(Icons.download).first,
      );
      expect(qualityBadgeOffset.dx, lessThan(downloadIconOffset.dx));
    });
  });
}
