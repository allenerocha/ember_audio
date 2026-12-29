// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

// ignore_for_file: experimental_member_use

import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/player/data/audio_routing_service.dart';
import 'package:ember_audio/features/player/domain/entities/audio_route_info.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/pages/now_playing_page.dart';
import 'package:ember_audio/features/player/presentation/widgets/audio_route_bottom_sheet.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAudioSession extends Mock implements AudioSession {}

class MockPlayerRepository extends Mock implements PlayerRepository {}

class MockPlayerBloc extends Mock implements PlayerBloc {}

class MockSettingsBloc extends Mock implements SettingsBloc {}

class MockPlaylistBloc extends Mock implements PlaylistBloc {}

class MockRemoteBloc extends Mock implements RemoteBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StreamController<Set<AudioDevice>> devicesController;
  late MockAudioSession mockAudioSession;

  setUp(() {
    devicesController = StreamController<Set<AudioDevice>>.broadcast();
    mockAudioSession = MockAudioSession();
    when(
      () => mockAudioSession.devicesStream,
    ).thenAnswer((_) => devicesController.stream);
    when(
      () => mockAudioSession.getDevices(),
    ).thenAnswer((_) async => <AudioDevice>{});
  });

  tearDown(() async {
    await devicesController.close();
    if (getIt.isRegistered<AudioRoutingService>()) {
      getIt.unregister<AudioRoutingService>();
    }
  });

  group('AudioRouteInfo Entity', () {
    test('props equality and defaults', () {
      const defaultRoute = AudioRouteInfo.defaultSpeaker;
      expect(defaultRoute.name, 'Speaker');
      expect(defaultRoute.type, AudioRouteType.speaker);
      expect(defaultRoute.isWireless, false);

      const airplayRoute = AudioRouteInfo(
        name: 'HomePod',
        type: AudioRouteType.airPlay,
        isWireless: true,
      );
      expect(airplayRoute.isWireless, true);
      expect(
        airplayRoute ==
            const AudioRouteInfo(
              name: 'HomePod',
              type: AudioRouteType.airPlay,
              isWireless: true,
            ),
        true,
      );
    });
  });

  group('AudioRoutingService', () {
    test('emits speaker route when device set is empty', () async {
      final service = AudioRoutingService(audioSession: mockAudioSession);

      expect(service.currentRoute, AudioRouteInfo.defaultSpeaker);
      service.dispose();
    });

    test('maps AirPlay device to wireless route', () async {
      final service = AudioRoutingService(audioSession: mockAudioSession);

      final airplayDevice = AudioDevice(
        id: 'airplay-1',
        name: 'Living Room Apple TV',
        type: AudioDeviceType.airPlay,
        isInput: false,
        isOutput: true,
      );

      final expectation = expectLater(
        service.currentRouteStream,
        emitsInOrder([
          AudioRouteInfo.defaultSpeaker,
          const AudioRouteInfo(
            name: 'Living Room Apple TV',
            type: AudioRouteType.airPlay,
            isWireless: true,
          ),
        ]),
      );

      devicesController.add({airplayDevice});
      await expectation;
      service.dispose();
    });

    test('maps Bluetooth A2DP device to wireless route', () async {
      final service = AudioRoutingService(audioSession: mockAudioSession);

      final btDevice = AudioDevice(
        id: 'bt-1',
        name: 'AirPods Pro',
        type: AudioDeviceType.bluetoothA2dp,
        isInput: false,
        isOutput: true,
      );

      final expectation = expectLater(
        service.currentRouteStream,
        emitsInOrder([
          AudioRouteInfo.defaultSpeaker,
          const AudioRouteInfo(
            name: 'AirPods Pro',
            type: AudioRouteType.bluetooth,
            isWireless: true,
          ),
        ]),
      );

      devicesController.add({btDevice});
      await expectation;
      service.dispose();
    });

    test('maps wired headphones device to non-wireless route', () async {
      final service = AudioRoutingService(audioSession: mockAudioSession);

      final wiredDevice = AudioDevice(
        id: 'wired-1',
        name: 'Headphones',
        type: AudioDeviceType.wiredHeadphones,
        isInput: false,
        isOutput: true,
      );

      final expectation = expectLater(
        service.currentRouteStream,
        emitsInOrder([
          AudioRouteInfo.defaultSpeaker,
          const AudioRouteInfo(
            name: 'Headphones',
            type: AudioRouteType.wired,
            isWireless: false,
          ),
        ]),
      );

      devicesController.add({wiredDevice});
      await expectation;
      service.dispose();
    });

    test('maps CarPlay device to wireless route', () async {
      final service = AudioRoutingService(audioSession: mockAudioSession);

      final carDevice = AudioDevice(
        id: 'car-1',
        name: 'CarPlay',
        type: AudioDeviceType.carAudio,
        isInput: false,
        isOutput: true,
      );

      final expectation = expectLater(
        service.currentRouteStream,
        emitsInOrder([
          AudioRouteInfo.defaultSpeaker,
          const AudioRouteInfo(
            name: 'CarPlay',
            type: AudioRouteType.carPlay,
            isWireless: true,
          ),
        ]),
      );

      devicesController.add({carDevice});
      await expectation;
      service.dispose();
    });

    test('handles native onRouteChanged for CarPlay and AirPods', () async {
      final service = AudioRoutingService(audioSession: mockAudioSession);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            'com.emberaudio.ember/audio_routing',
            const StandardMethodCodec().encodeMethodCall(
              const MethodCall('onRouteChanged', {
                'name': 'CarPlay',
                'type': 'carPlay',
                'isWireless': true,
              }),
            ),
            (ByteData? data) {},
          );

      expect(
        service.currentRoute,
        const AudioRouteInfo(
          name: 'CarPlay',
          type: AudioRouteType.carPlay,
          isWireless: true,
        ),
      );

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            'com.emberaudio.ember/audio_routing',
            const StandardMethodCodec().encodeMethodCall(
              const MethodCall('onRouteChanged', {
                'name': 'AirPods Pro',
                'type': 'bluetooth',
                'isWireless': true,
              }),
            ),
            (ByteData? data) {},
          );

      expect(
        service.currentRoute,
        const AudioRouteInfo(
          name: 'AirPods Pro',
          type: AudioRouteType.bluetooth,
          isWireless: true,
        ),
      );

      service.dispose();
    });

    test(
      'emits deviceDisconnectedStream when Bluetooth device is disconnected',
      () async {
        final service = AudioRoutingService(audioSession: mockAudioSession);

        final btDevice = AudioDevice(
          id: 'bt-1',
          name: 'Bluetooth Speaker',
          type: AudioDeviceType.bluetoothA2dp,
          isInput: false,
          isOutput: true,
        );

        devicesController.add({btDevice});
        await Future<void>.delayed(Duration.zero);
        expect(service.currentRoute.type, AudioRouteType.bluetooth);

        bool disconnectedFired = false;
        final sub = service.deviceDisconnectedStream.listen((_) {
          disconnectedFired = true;
        });

        // Disconnect bluetooth speaker (devices becomes empty or speaker only)
        devicesController.add({});
        await Future<void>.delayed(Duration.zero);

        expect(disconnectedFired, isTrue);
        expect(service.currentRoute.type, AudioRouteType.speaker);
        await sub.cancel();
        service.dispose();
      },
    );

    test(
      'emits deviceDisconnectedStream on native oldDeviceUnavailable',
      () async {
        final service = AudioRoutingService(audioSession: mockAudioSession);

        bool disconnectedFired = false;
        final sub = service.deviceDisconnectedStream.listen((_) {
          disconnectedFired = true;
        });

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .handlePlatformMessage(
              'com.emberaudio.ember/audio_routing',
              const StandardMethodCodec().encodeMethodCall(
                const MethodCall('onRouteChanged', {
                  'name': 'Speaker',
                  'type': 'speaker',
                  'isWireless': false,
                  'oldDeviceUnavailable': true,
                }),
              ),
              (ByteData? data) {},
            );

        await Future<void>.delayed(Duration.zero);

        expect(disconnectedFired, isTrue);
        await sub.cancel();
        service.dispose();
      },
    );
  });

  group('NowPlayingPage Cast & Wireless UI', () {
    late MockPlayerRepository playerRepo;
    late MockSettingsBloc settingsBloc;
    late MockPlaylistBloc playlistBloc;
    late MockRemoteBloc remoteBloc;
    late PlayerViewState baseState;

    setUp(() {
      playerRepo = MockPlayerRepository();
      settingsBloc = MockSettingsBloc();
      playlistBloc = MockPlaylistBloc();
      remoteBloc = MockRemoteBloc();

      when(() => settingsBloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => settingsBloc.state).thenReturn(const SettingsState());
      when(() => playlistBloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => playlistBloc.state).thenReturn(const PlaylistState());
      when(() => remoteBloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => remoteBloc.state).thenReturn(const RemoteState());
      when(
        () => playerRepo.currentTrackStream,
      ).thenAnswer((_) => const Stream.empty());
      when(
        () => playerRepo.playingStream,
      ).thenAnswer((_) => Stream.value(false));
      when(
        () => playerRepo.positionStream,
      ).thenAnswer((_) => Stream.value(Duration.zero));
      when(
        () => playerRepo.durationStream,
      ).thenAnswer((_) => Stream.value(Duration.zero));
      when(
        () => playerRepo.bufferedPositionStream,
      ).thenAnswer((_) => Stream.value(Duration.zero));
      when(
        () => playerRepo.bufferingStream,
      ).thenAnswer((_) => Stream.value(false));
      when(() => playerRepo.queueStream).thenAnswer((_) => Stream.value([]));
      when(
        () => playerRepo.amplitudeStream,
      ).thenAnswer((_) => Stream.value([]));
      when(
        () => playerRepo.sleepTimerStream,
      ).thenAnswer((_) => const Stream.empty());
      when(() => playerRepo.currentTrack).thenReturn(null);
      when(() => playerRepo.queue).thenReturn([]);
      when(() => playerRepo.setVisualizerActive(any())).thenReturn(null);

      baseState = PlayerViewState(
        currentTrack: Track(
          id: 'test-track',
          title: 'Test Track',
          artist: 'Test Artist',
          album: 'Test Album',
          albumId: 'album-1',
          artistId: 'artist-1',
          durationMs: 180000,
          path: '/path/test.mp3',
          format: 'mp3',
          source: TrackSource.local,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
        isPlaying: true,
        audioRoute: AudioRouteInfo.defaultSpeaker,
      );

      if (!getIt.isRegistered<AudioRoutingService>()) {
        getIt.registerLazySingleton<AudioRoutingService>(
          () => AudioRoutingService(audioSession: mockAudioSession),
        );
      }
    });

    Widget createWidget(PlayerViewState state) {
      final mockBloc = MockPlayerBloc();
      when(() => mockBloc.state).thenReturn(state);
      when(() => mockBloc.stream).thenAnswer((_) => Stream.value(state));

      return MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(size: Size(400, 800)),
          child: MultiBlocProvider(
            providers: [
              BlocProvider<PlayerBloc>.value(value: mockBloc),
              BlocProvider<SettingsBloc>.value(value: settingsBloc),
              BlocProvider<PlaylistBloc>.value(value: playlistBloc),
              BlocProvider<RemoteBloc>.value(value: remoteBloc),
            ],
            child: Scaffold(
              body: SizedBox(
                width: 400,
                height: 800,
                child: NowPlayingPage(
                  playerRepository: playerRepo,
                  onCollapse: () {},
                  autoStartShowcase: false,
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('renders cast icon button in NowPlayingPage top bar', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget(baseState));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final castBtn = find.byKey(const Key('now_playing_cast_button'));
      expect(castBtn, findsOneWidget);

      final iconWidget = tester.widget<Icon>(
        find.descendant(of: castBtn, matching: find.byType(Icon)),
      );
      expect(iconWidget.icon, Icons.cast);
    });

    testWidgets(
      'renders cast_connected icon when wireless audio route is active',
      (tester) async {
        final wirelessState = baseState.copyWith(
          audioRoute: const AudioRouteInfo(
            name: 'Living Room Apple TV',
            type: AudioRouteType.airPlay,
            isWireless: true,
          ),
        );

        await tester.pumpWidget(createWidget(wirelessState));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final castBtn = find.byKey(const Key('now_playing_cast_button'));
        expect(castBtn, findsOneWidget);

        final iconWidget = tester.widget<Icon>(
          find.descendant(of: castBtn, matching: find.byType(Icon)),
        );
        expect(iconWidget.icon, Icons.cast_connected);
      },
    );

    testWidgets('tapping cast button opens AudioRouteBottomSheet', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget(baseState));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final castBtn = find.byKey(const Key('now_playing_cast_button'));
      await tester.tap(castBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(AudioRouteBottomSheet), findsOneWidget);
      expect(
        find.byKey(const Key('audio_routing_switch_device_button')),
        findsOneWidget,
      );
    });

    testWidgets(
      'AudioRouteBottomSheet renders CarPlay information and car icon',
      (tester) async {
        final carPlayState = baseState.copyWith(
          audioRoute: const AudioRouteInfo(
            name: 'CarPlay',
            type: AudioRouteType.carPlay,
            isWireless: true,
          ),
        );

        await tester.pumpWidget(createWidget(carPlayState));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final castBtn = find.byKey(const Key('now_playing_cast_button'));
        await tester.tap(castBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(AudioRouteBottomSheet), findsOneWidget);
        expect(find.textContaining('CarPlay'), findsWidgets);
        expect(find.byIcon(Icons.directions_car_rounded), findsOneWidget);
      },
    );

    testWidgets(
      'AudioRouteBottomSheet renders AirPods name and headphones icon',
      (tester) async {
        final airpodsState = baseState.copyWith(
          audioRoute: const AudioRouteInfo(
            name: 'AirPods Pro',
            type: AudioRouteType.bluetooth,
            isWireless: true,
          ),
        );

        await tester.pumpWidget(createWidget(airpodsState));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final castBtn = find.byKey(const Key('now_playing_cast_button'));
        await tester.tap(castBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(AudioRouteBottomSheet), findsOneWidget);
        expect(find.textContaining('AirPods Pro'), findsWidgets);
        expect(find.byIcon(Icons.headphones), findsWidgets);
      },
    );
  });
}
