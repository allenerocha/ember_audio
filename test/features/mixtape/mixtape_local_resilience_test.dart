// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/mixtape/data/repositories/mixtape_repository_impl.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_client_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_discovery_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_keep_alive_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_server_service.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_permissions.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_session.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/mixtape/presentation/pages/mixtape_host_page.dart';
import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart';
import 'package:ember_audio/features/settings/presentation/pages/mixtape_settings_page.dart';
import 'package:ember_audio/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository {}

class _MockDiscoveryService extends Mock implements MixtapeDiscoveryService {}

class _MockSubscriptionRepository extends Mock
    implements SubscriptionRepository {}

class _MockDownloadKeepAliveService extends Mock
    implements DownloadKeepAliveService {}

class _MockMixtapeBloc extends MockBloc<MixtapeEvent, MixtapeState>
    implements MixtapeBloc {}

class _PassthroughHttpOverrides extends HttpOverrides {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const keepAliveChannel = MethodChannel('com.emberaudio.ember/keep_alive');
  late List<bool> screenOnCalls;

  setUp(() async {
    screenOnCalls = <bool>[];
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    MixtapeKeepAliveService.shared.setPreferencesForTesting(prefs);
    MixtapeKeepAliveService.debugOverrideIsAndroid = null;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(keepAliveChannel, (call) async {
          if (call.method == 'setKeepScreenOn') {
            screenOnCalls.add(call.arguments as bool);
            return true;
          }
          return null;
        });
  });

  tearDown(() {
    MixtapeKeepAliveService.debugOverrideIsAndroid = null;
    MixtapeKeepAliveService.shared.resetForTesting();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(keepAliveChannel, null);
  });

  group('MixtapeKeepAliveService', () {
    test(
      'persists keepScreenOnDefault and invokes native keep-screen-on channel',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final service = MixtapeKeepAliveService.forTesting()
          ..setPreferencesForTesting(prefs);

        expect(service.keepScreenOnDefault, isTrue);

        await service.setKeepScreenOnDefault(false);
        expect(service.keepScreenOnDefault, isFalse);

        final reloaded = MixtapeKeepAliveService.forTesting()
          ..setPreferencesForTesting(prefs);
        expect(reloaded.keepScreenOnDefault, isFalse);

        await service.setKeepScreenOn(true);
        await service.setKeepScreenOn(false);
        expect(screenOnCalls, equals([true, false]));
      },
    );

    test(
      'acquires and releases Android foreground service only on Android and balances calls',
      () async {
        final mockDownloadKeepAlive = _MockDownloadKeepAliveService();
        when(
          () => mockDownloadKeepAlive.acquire(
            title: any(named: 'title'),
            body: any(named: 'body'),
          ),
        ).thenAnswer((_) async {});
        when(() => mockDownloadKeepAlive.release()).thenAnswer((_) async {});

        final service = MixtapeKeepAliveService.forTesting(
          downloadKeepAliveService: mockDownloadKeepAlive,
        );

        // Non-Android platform -> no-op
        MixtapeKeepAliveService.debugOverrideIsAndroid = false;
        await service.acquireAndroidHostForeground(title: 'Host', body: 'Body');
        expect(service.isAndroidForegroundHeld, isFalse);
        verifyNever(
          () => mockDownloadKeepAlive.acquire(
            title: any(named: 'title'),
            body: any(named: 'body'),
          ),
        );

        // Android platform -> acquires once, ignores duplicate acquire, releases once
        MixtapeKeepAliveService.debugOverrideIsAndroid = true;
        await service.acquireAndroidHostForeground(title: 'Host', body: 'Body');
        await service.acquireAndroidHostForeground(title: 'Host', body: 'Body');
        expect(service.isAndroidForegroundHeld, isTrue);
        verify(
          () => mockDownloadKeepAlive.acquire(title: 'Host', body: 'Body'),
        ).called(1);

        await service.releaseAndroidHostForeground();
        await service.releaseAndroidHostForeground();
        expect(service.isAndroidForegroundHeld, isFalse);
        verify(() => mockDownloadKeepAlive.release()).called(1);
      },
    );
  });

  group('Local Wi-Fi server & mDNS recovery on resume', () {
    Future<int> findFreePort() async {
      final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final port = socket.port;
      await socket.close();
      return port;
    }

    test(
      're-binds reclaimed HttpServer and re-advertises mDNS on recoverLocalSessionOnResume',
      () async {
        final libraryRepo = _MockLibraryRepository();
        final discoveryService = _MockDiscoveryService();
        final subscriptionRepo = _MockSubscriptionRepository();

        when(() => libraryRepo.searchLibrary(any())).thenAnswer(
          (_) async => const LibrarySearchResults(
            tracks: [
              TrackOverview(
                id: 't1',
                title: 'Recovered Track',
                artist: 'Artist',
                album: 'Album',
                durationMs: 180000,
                format: 'flac',
                source: TrackSource.local,
              ),
            ],
          ),
        );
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
          nickname: 'DJ Host',
          port: port,
          isCloud: false,
        );

        // Simulate iOS reclaiming the listening socket while suspended
        await serverService.closeHttpServerOnlyForTesting();

        // Resume recovery must re-bind the port and re-advertise mDNS
        await repo.recoverLocalSessionOnResume();

        verify(
          () => discoveryService.startAdvertising(
            sessionName: "DJ Host's Mixtape",
            port: port,
            roomPin: session.roomPin,
          ),
        ).called(2); // Initial startHosting + recoverLocalSessionOnResume

        await HttpOverrides.runWithHttpOverrides(() async {
          final client = HttpClient();
          final req = await client.getUrl(
            Uri.parse('http://127.0.0.1:$port/api/v1/tracks?q=recovered'),
          );
          req.headers.set('X-Mixtape-Pin', session.roomPin);
          final res = await req.close();
          final body = await utf8.decodeStream(res);
          expect(res.statusCode, equals(HttpStatus.ok));
          final decoded = jsonDecode(body) as List<dynamic>;
          expect(decoded.length, equals(1));
          expect((decoded.first as Map<String, dynamic>)['id'], equals('t1'));
          client.close(force: true);
        }, _PassthroughHttpOverrides());

        await repo.stopHosting();
        repo.dispose();
      },
    );
  });

  group('MixtapeSettingsPage & MixtapeHostPage UI', () {
    testWidgets(
      'MixtapeSettingsPage toggles and persists keepScreenOnDefault',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MixtapeSettingsPage(),
          ),
        );
        await tester.pumpAndSettle();

        final toggle = find.byKey(
          const Key('settings_mixtape_keep_screen_on_switch'),
        );
        expect(toggle, findsOneWidget);
        expect(MixtapeKeepAliveService.shared.keepScreenOnDefault, isTrue);

        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(MixtapeKeepAliveService.shared.keepScreenOnDefault, isFalse);
      },
    );

    testWidgets(
      'MixtapeHostPage shows idle hint only for local idle session and controls runtime Keep Screen On without mutating saved default',
      (tester) async {
        final mockBloc = _MockMixtapeBloc();
        final host = MixtapeParticipant(
          id: 'host_1',
          nickname: 'DJ Host',
          avatarColor: 0xFFE05A47,
          isHost: true,
        );

        MixtapeSession buildSession({
          required bool isCloud,
          required bool isPlaying,
        }) {
          return MixtapeSession(
            sessionId: 'sess_1',
            roomPin: isCloud ? 'ABCDEF' : '4321',
            hostIp: isCloud ? 'api.emberaud.io' : '192.168.1.50',
            port: isCloud ? 443 : 8080,
            hostParticipant: host,
            participants: [host],
            permissions: const MixtapePermissions(),
            hostSecret: 'sec_1',
            isPlaying: isPlaying,
          );
        }

        // 1. Local + idle -> shows idle hint, initializes Keep Screen On from saved default (true)
        when(() => mockBloc.state).thenReturn(
          MixtapeState(
            session: buildSession(isCloud: false, isPlaying: false),
            localParticipant: host,
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocProvider<MixtapeBloc>.value(
              value: mockBloc,
              child: const MixtapeHostPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('mixtape_local_idle_hint')),
          findsOneWidget,
        );
        expect(screenOnCalls, equals([true]));

        // Toggle runtime Keep Screen On off in permissions section
        final runtimeSwitch = find.byKey(
          const Key('host_keep_screen_on_switch'),
        );
        await tester.scrollUntilVisible(
          runtimeSwitch,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(runtimeSwitch);
        await tester.pumpAndSettle();

        expect(screenOnCalls, equals([true, false]));
        // Saved default in Settings remains untouched (true)
        expect(MixtapeKeepAliveService.shared.keepScreenOnDefault, isTrue);

        // 2. Local + playing -> idle hint disappears
        when(() => mockBloc.state).thenReturn(
          MixtapeState(
            session: buildSession(isCloud: false, isPlaying: true),
            localParticipant: host,
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocProvider<MixtapeBloc>.value(
              value: mockBloc,
              child: const MixtapeHostPage(key: ValueKey('playing')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('mixtape_local_idle_hint')), findsNothing);

        // 3. Cloud + idle -> idle hint is not shown
        when(() => mockBloc.state).thenReturn(
          MixtapeState(
            session: buildSession(isCloud: true, isPlaying: false),
            localParticipant: host,
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocProvider<MixtapeBloc>.value(
              value: mockBloc,
              child: const MixtapeHostPage(key: ValueKey('cloud')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('mixtape_local_idle_hint')), findsNothing);

        // Disposing MixtapeHostPage always resets keepScreenOn to false
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        expect(screenOnCalls.last, isFalse);
      },
    );
  });
}
