// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/mixtape/data/repositories/mixtape_repository_impl.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_client_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_discovery_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_keep_alive_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_server_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_settings_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_visibility_service.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_message.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_permissions.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/mixtape/presentation/pages/mixtape_action_page.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/mixtape_hidden_items_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/mixtape_settings_page.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_status.dart';
import 'package:ember_audio/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository {}

class _MockDiscoveryService extends Mock implements MixtapeDiscoveryService {}

class _MockSubscriptionRepository extends Mock
    implements SubscriptionRepository {}

class _MockMixtapeBloc extends MockBloc<MixtapeEvent, MixtapeState>
    implements MixtapeBloc {}

class _MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

class _MockSubscriptionBloc
    extends MockBloc<SubscriptionEvent, SubscriptionState>
    implements SubscriptionBloc {}

Track _makeTrack(
  String id, {
  String title = 'Song',
  String artist = 'Artist',
  String album = 'Album',
  bool isExplicit = false,
}) {
  return Track(
    id: id,
    title: title,
    artist: artist,
    album: album,
    durationMs: 180000,
    format: 'flac',
    source: TrackSource.local,
    path: '/music/$id.flac',
    createdAt: DateTime(2026),
    isExplicit: isExplicit,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(const MixtapeHostRequested(nickname: 'Host'));
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    MixtapeSettingsService.shared.setPreferencesForTesting(prefs);
    MixtapeVisibilityService.shared.setPreferencesForTesting(prefs);
    MixtapeKeepAliveService.shared.setPreferencesForTesting(prefs);
  });

  tearDown(() async {
    MixtapeSettingsService.shared.resetForTesting();
    await MixtapeVisibilityService.shared.resetForTesting();
    MixtapeKeepAliveService.shared.resetForTesting();
  });

  group('MixtapeSettingsService', () {
    test(
      'defaults match baseline behavior with hideExplicitFromGuests OFF',
      () {
        final settings = MixtapeSettingsService.shared.settings;
        expect(settings.defaultHostNickname, equals('Host'));
        expect(settings.defaultIsCloud, isTrue);
        expect(
          settings.queueStartBehavior,
          equals(MixtapeQueueStartBehavior.ask),
        );
        expect(settings.hideExplicitFromGuests, isFalse);
        expect(settings.defaultPermissions, equals(const MixtapePermissions()));
        expect(settings.lockGuestNicknamesByDefault, isFalse);
        expect(settings.maxGuests, equals(32));
        expect(settings.maxQueueLength, equals(200));
        expect(settings.customRelayHost, isNull);
        expect(settings.localServerPort, equals(8080));
      },
    );

    test(
      'persists, validates, and reloads all settings from SharedPreferences',
      () async {
        final service = MixtapeSettingsService.shared;
        await service.setDefaultHostNickname('  DJ Ember  ');
        await service.setDefaultIsCloud(false);
        await service.setQueueStartBehavior(MixtapeQueueStartBehavior.startNew);
        await service.setHideExplicitFromGuests(true);
        await service.setDefaultPermissions(
          const MixtapePermissions(
            guestsCanControlPlayback: true,
            guestsCanReorderQueue: false,
            guestsCanRemoveTracks: true,
            allowGuestSubmissions: false,
          ),
        );
        await service.setLockGuestNicknamesByDefault(true);
        await service.setMaxGuests(100); // clamped to 64
        await service.setMaxQueueLength(5); // clamped to 10
        await service.setCustomRelayHost('https://mix.example.com/path');
        await service.setLocalServerPort(9090);

        final prefs = await SharedPreferences.getInstance();
        final reloaded = MixtapeSettingsService.forTesting()
          ..setPreferencesForTesting(prefs);
        final s = reloaded.settings;

        expect(s.defaultHostNickname, equals('DJ Ember'));
        expect(s.defaultIsCloud, isFalse);
        expect(
          s.queueStartBehavior,
          equals(MixtapeQueueStartBehavior.startNew),
        );
        expect(s.hideExplicitFromGuests, isTrue);
        expect(s.defaultPermissions.guestsCanControlPlayback, isTrue);
        expect(s.defaultPermissions.guestsCanReorderQueue, isFalse);
        expect(s.defaultPermissions.guestsCanRemoveTracks, isTrue);
        expect(s.defaultPermissions.allowGuestSubmissions, isFalse);
        expect(s.lockGuestNicknamesByDefault, isTrue);
        expect(s.maxGuests, equals(64));
        expect(s.maxQueueLength, equals(10));
        expect(s.customRelayHost, equals('mix.example.com'));
        expect(s.localServerPort, equals(9090));

        // Official relay resets to null; invalid port falls back to 8080
        await reloaded.setCustomRelayHost('api.emberaud.io');
        await reloaded.setLocalServerPort(80);
        expect(reloaded.settings.customRelayHost, isNull);
        expect(reloaded.settings.localServerPort, equals(8080));
      },
    );
  });

  group(
    'Explicit track filtering & hidden labels in MixtapeVisibilityService',
    () {
      test(
        'respects hideExplicitFromGuests toggle (off by default) and preserves display labels',
        () async {
          final explicitOverview = TrackOverview(
            id: 'exp_1',
            title: 'Explicit Song',
            artist: 'Band',
            album: 'Record',
            durationMs: 200000,
            format: 'flac',
            source: TrackSource.local,
            isExplicit: true,
          );
          final explicitTrack = _makeTrack('exp_1', isExplicit: true);
          final cleanTrack = _makeTrack('clean_1', isExplicit: false);

          expect(
            MixtapeVisibilityService.shared.isTrackOverviewHidden(
              explicitOverview,
            ),
            isFalse,
          );
          expect(
            MixtapeVisibilityService.shared.isTrackEntityHidden(explicitTrack),
            isFalse,
          );

          await MixtapeSettingsService.shared.setHideExplicitFromGuests(true);
          expect(
            MixtapeVisibilityService.shared.isTrackOverviewHidden(
              explicitOverview,
            ),
            isTrue,
          );
          expect(
            MixtapeVisibilityService.shared.isTrackEntityHidden(explicitTrack),
            isTrue,
          );
          expect(
            MixtapeVisibilityService.shared.isTrackEntityHidden(cleanTrack),
            isFalse,
          );

          await MixtapeVisibilityService.shared.toggleArtistHidden('Deftones');
          await MixtapeVisibilityService.shared.toggleAlbumHidden(
            artist: 'Tool',
            album: 'Lateralus',
          );
          await MixtapeVisibilityService.shared.toggleTrackHidden('t_99');

          expect(MixtapeVisibilityService.shared.totalHiddenCount, equals(3));
          expect(
            MixtapeVisibilityService.shared.hiddenArtists.first.artist,
            equals('Deftones'),
          );
          expect(
            MixtapeVisibilityService.shared.hiddenAlbums.first.album,
            equals('Lateralus'),
          );

          await MixtapeVisibilityService.shared.unhideAll();
          expect(MixtapeVisibilityService.shared.totalHiddenCount, equals(0));
        },
      );
    },
  );

  group('Runtime server enforcement of saved defaults', () {
    Future<int> findFreePort() async {
      final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final port = socket.port;
      await socket.close();
      return port;
    }

    test(
      'applies defaultPermissions, lockGuestNicknamesByDefault, and maxGuests limit',
      () async {
        await MixtapeSettingsService.shared.setDefaultPermissions(
          const MixtapePermissions(
            guestsCanControlPlayback: true,
            guestsCanReorderQueue: false,
            guestsCanRemoveTracks: true,
            allowGuestSubmissions: true,
          ),
        );
        await MixtapeSettingsService.shared.setLockGuestNicknamesByDefault(
          true,
        );
        await MixtapeSettingsService.shared.setMaxGuests(1);

        final libraryRepo = _MockLibraryRepository();
        final discoveryService = _MockDiscoveryService();
        final subscriptionRepo = _MockSubscriptionRepository();

        when(
          () => discoveryService.startAdvertising(
            sessionName: any(named: 'sessionName'),
            port: any(named: 'port'),
            roomPin: any(named: 'roomPin'),
          ),
        ).thenAnswer((_) async {});
        when(() => discoveryService.stopAdvertising()).thenAnswer((_) async {});
        when(() => discoveryService.dispose()).thenReturn(null);

        final serverService = MixtapeServerService();
        final clientService = MixtapeClientService();
        final repo = MixtapeRepositoryImpl(
          libraryRepository: libraryRepo,
          serverService: serverService,
          clientService: clientService,
          discoveryService: discoveryService,
          subscriptionRepository: subscriptionRepo,
        );

        final port = await findFreePort();
        final session = await repo.startHosting(
          nickname: 'Host',
          port: port,
          isCloud: false,
        );

        expect(session.permissions.guestsCanControlPlayback, isTrue);
        expect(session.permissions.guestsCanReorderQueue, isFalse);
        expect(session.permissions.guestsCanRemoveTracks, isTrue);

        // First guest connects -> accepted with isNameLocked == true
        final ws1 = await WebSocket.connect('ws://127.0.0.1:$port/ws');
        final syncCompleter = Completer<Map<String, dynamic>>();
        ws1.listen((data) {
          final decoded = jsonDecode(data.toString()) as Map<String, dynamic>;
          if (decoded['type'] == 'session_sync' && !syncCompleter.isCompleted) {
            syncCompleter.complete(decoded);
          }
        });
        ws1.add(
          MixtapeHandshakeMessage(
            participant: MixtapeParticipant(
              id: 'g1',
              nickname: 'Guest1',
              avatarColor: 0xFFE05A47,
            ),
            roomPin: session.roomPin,
          ).encode(),
        );
        final syncMsg = await syncCompleter.future.timeout(
          const Duration(seconds: 3),
        );
        final participants =
            (syncMsg['session']['participants'] as List<dynamic>)
                .cast<Map<String, dynamic>>();
        final g1 = participants.firstWhere((p) => p['id'] == 'g1');
        expect(g1['isNameLocked'], isTrue);

        // Second guest exceeds maxGuests == 1 -> rejected with ROOM_FULL
        final ws2 = await WebSocket.connect('ws://127.0.0.1:$port/ws');
        final errCompleter = Completer<Map<String, dynamic>>();
        ws2.listen((data) {
          final decoded = jsonDecode(data.toString()) as Map<String, dynamic>;
          if (decoded['type'] == 'error' && !errCompleter.isCompleted) {
            errCompleter.complete(decoded);
          }
        });
        ws2.add(
          MixtapeHandshakeMessage(
            participant: MixtapeParticipant(
              id: 'g2',
              nickname: 'Guest2',
              avatarColor: 0xFF4A90E2,
            ),
            roomPin: session.roomPin,
          ).encode(),
        );
        final errMsg = await errCompleter.future.timeout(
          const Duration(seconds: 3),
        );
        expect(errMsg['code'], equals('ROOM_FULL'));

        await ws1.close();
        await ws2.close();
        await repo.stopHosting();
        repo.dispose();
      },
    );
  });

  group('MixtapeSettingsPage, MixtapeHiddenItemsPage & MixtapeActionPage UI', () {
    testWidgets(
      'MixtapeSettingsPage toggles hide explicit and updates port with validation',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MixtapeSettingsPage(),
          ),
        );
        await tester.pumpAndSettle();

        // Hide Explicit Tracks is OFF by default
        final explicitSwitch = find.byKey(
          const Key('settings_mixtape_hide_explicit_switch'),
        );
        expect(
          MixtapeSettingsService.shared.settings.hideExplicitFromGuests,
          isFalse,
        );
        await tester.tap(explicitSwitch);
        await tester.pumpAndSettle();
        expect(
          MixtapeSettingsService.shared.settings.hideExplicitFromGuests,
          isTrue,
        );

        // Scroll to Local Wi-Fi Server Port and edit it
        final portTile = find.byKey(
          const Key('settings_mixtape_local_port_tile'),
        );
        await tester.scrollUntilVisible(
          portTile,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(portTile);
        await tester.pumpAndSettle();

        // Invalid port shows error and keeps dialog open
        await tester.enterText(find.byType(TextField), '80');
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(
          find.text('Enter a port between 1024 and 65535.'),
          findsOneWidget,
        );

        // Valid port saves and closes dialog
        await tester.enterText(find.byType(TextField), '8181');
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(
          MixtapeSettingsService.shared.settings.localServerPort,
          equals(8181),
        );
      },
    );

    testWidgets(
      'MixtapeHiddenItemsPage displays hidden artists, albums, hydrated tracks and supports unhide & unhide all',
      (tester) async {
        final mockLibraryRepo = _MockLibraryRepository();
        final hiddenTrack = _makeTrack(
          't_secret',
          title: 'Secret B-Side',
          artist: 'Incubus',
          album: 'Morning View',
        );
        when(
          () => mockLibraryRepo.getTracksByIds(['t_secret']),
        ).thenAnswer((_) async => Success([hiddenTrack]));

        await MixtapeVisibilityService.shared.toggleArtistHidden('Deftones');
        await MixtapeVisibilityService.shared.toggleAlbumHidden(
          artist: 'Tool',
          album: 'Lateralus',
        );
        await MixtapeVisibilityService.shared.toggleTrackHidden('t_secret');

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MixtapeHiddenItemsPage(libraryRepository: mockLibraryRepo),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Deftones'), findsOneWidget);
        expect(find.text('Lateralus'), findsOneWidget);
        expect(find.text('Secret B-Side'), findsOneWidget);

        // Unhide single artist
        await tester.tap(find.byKey(const Key('unhide_artist_deftones')));
        await tester.pumpAndSettle();
        expect(find.text('Deftones'), findsNothing);
        expect(MixtapeVisibilityService.shared.totalHiddenCount, equals(2));

        // Unhide all remaining items
        await tester.tap(find.byKey(const Key('mixtape_unhide_all_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Unhide All'));
        await tester.pumpAndSettle();

        expect(MixtapeVisibilityService.shared.totalHiddenCount, equals(0));
        expect(find.text('Lateralus'), findsNothing);
        expect(find.text('Secret B-Side'), findsNothing);
      },
    );

    testWidgets(
      'MixtapeActionPage applies saved defaults and skips queue prompt when queueStartBehavior is startNew',
      (tester) async {
        final getIt = GetIt.instance;
        if (!getIt.isRegistered<ShowcaseService>()) {
          final showcase = ShowcaseService();
          showcase.setPreferencesForTesting(
            await SharedPreferences.getInstance(),
          );
          await showcase.markSeen(AppShowcaseKeys.mixtape);
          getIt.registerSingleton<ShowcaseService>(showcase);
        } else {
          await getIt<ShowcaseService>().markSeen(AppShowcaseKeys.mixtape);
        }

        await MixtapeSettingsService.shared.setDefaultHostNickname('DJ Saved');
        await MixtapeSettingsService.shared.setDefaultIsCloud(false);
        await MixtapeSettingsService.shared.setQueueStartBehavior(
          MixtapeQueueStartBehavior.startNew,
        );
        await MixtapeSettingsService.shared.setLocalServerPort(8282);

        final mockMixtapeBloc = _MockMixtapeBloc();
        final mockPlayerBloc = _MockPlayerBloc();
        final mockSubBloc = _MockSubscriptionBloc();

        final t1 = _makeTrack('t1');
        final t2 = _makeTrack('t2');
        when(() => mockMixtapeBloc.state).thenReturn(const MixtapeState());
        when(
          () => mockPlayerBloc.state,
        ).thenReturn(PlayerViewState(currentTrack: t1, queue: [t1, t2]));
        when(
          () => mockSubBloc.state,
        ).thenReturn(const SubscriptionState(status: SubscriptionStatus.free));

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MultiBlocProvider(
              providers: [
                BlocProvider<MixtapeBloc>.value(value: mockMixtapeBloc),
                BlocProvider<PlayerBloc>.value(value: mockPlayerBloc),
                BlocProvider<SubscriptionBloc>.value(value: mockSubBloc),
              ],
              child: const MixtapeActionPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('DJ Saved'), findsOneWidget);

        await tester.tap(find.text('Start Mixtape'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // No queue choice dialog shown because queueStartBehavior is startNew
        expect(find.byType(AlertDialog), findsNothing);
        verify(
          () => mockMixtapeBloc.add(
            const MixtapeHostRequested(
              nickname: 'DJ Saved',
              port: 8282,
              isCloud: false,
              startNewQueue: true,
            ),
          ),
        ).called(1);
      },
    );
  });
}
