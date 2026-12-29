// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';

import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/mixtape/data/repositories/mixtape_repository_impl.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_client_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_discovery_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_server_service.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_permissions.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_session.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_status.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_tier.dart';
import 'package:ember_audio/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository {}

class _MockMixtapeServerService extends Mock implements MixtapeServerService {}

class _MockMixtapeClientService extends Mock implements MixtapeClientService {}

class _MockMixtapeDiscoveryService extends Mock
    implements MixtapeDiscoveryService {}

class _MockSubscriptionRepository extends Mock
    implements SubscriptionRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockLibraryRepository libraryRepository;
  late _MockMixtapeServerService serverService;
  late _MockMixtapeClientService clientService;
  late _MockMixtapeDiscoveryService discoveryService;
  late _MockSubscriptionRepository subscriptionRepository;
  late MixtapeRepositoryImpl repository;

  final dummySession = MixtapeSession(
    sessionId: 'session_1',
    roomPin: 'ABCDEF',
    hostIp: 'api.emberaud.io',
    port: 443,
    hostParticipant: MixtapeParticipant(
      id: 'host_1',
      nickname: 'Host',
      avatarColor: 0xFFFF0000,
      isHost: true,
    ),
    participants: const [],
    queue: const [],
    permissions: const MixtapePermissions(),
  );

  setUpAll(() {
    registerFallbackValue(SubscriptionStatus.free);
    registerFallbackValue(const MixtapePermissions());
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    libraryRepository = _MockLibraryRepository();
    serverService = _MockMixtapeServerService();
    clientService = _MockMixtapeClientService();
    discoveryService = _MockMixtapeDiscoveryService();
    subscriptionRepository = _MockSubscriptionRepository();

    when(
      () => serverService.sessionStream,
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => clientService.sessionStream,
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => clientService.errorStream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => serverService.currentSession).thenReturn(null);
    when(() => clientService.currentSession).thenReturn(null);
    when(() => clientService.disconnect()).thenAnswer((_) async {});
    when(() => serverService.stopServer()).thenAnswer((_) async {});
    when(() => discoveryService.stopAdvertising()).thenAnswer((_) async {});
    when(
      () => serverService.startServer(
        hostIp: any(named: 'hostIp'),
        roomPin: any(named: 'roomPin'),
        hostNickname: any(named: 'hostNickname'),
        hostAvatarColor: any(named: 'hostAvatarColor'),
        port: any(named: 'port'),
        isCloud: any(named: 'isCloud'),
        cloudHostToken: any(named: 'cloudHostToken'),
        initialPermissions: any(named: 'initialPermissions'),
        maxGuests: any(named: 'maxGuests'),
        lockGuestNicknamesByDefault: any(named: 'lockGuestNicknamesByDefault'),
        onSearchTracks: any(named: 'onSearchTracks'),
        onResolveArtwork: any(named: 'onResolveArtwork'),
      ),
    ).thenAnswer((_) async => dummySession);
    when(
      () => subscriptionRepository.updateStatus(any()),
    ).thenAnswer((_) async {});
    when(() => subscriptionRepository.refreshStatus()).thenAnswer((_) async {});

    repository = MixtapeRepositoryImpl(
      libraryRepository: libraryRepository,
      serverService: serverService,
      clientService: clientService,
      discoveryService: discoveryService,
      subscriptionRepository: subscriptionRepository,
    );
  });

  tearDown(() {
    repository.dispose();
  });

  test(
    'retries room creation once after 403 when store sync yields a newer token',
    () async {
      final staleStatus = SubscriptionStatus(
        isPro: true,
        tier: SubscriptionTier.proMonthly,
        purchaseToken: 'stale_token_1',
        expirationDate: DateTime.now().add(const Duration(hours: 1)),
      );
      final renewedStatus = SubscriptionStatus(
        isPro: true,
        tier: SubscriptionTier.proMonthly,
        purchaseToken: 'renewed_token_2',
        expirationDate: DateTime.now().add(const Duration(days: 30)),
      );

      when(() => subscriptionRepository.currentStatus).thenReturn(staleStatus);
      when(
        () => subscriptionRepository.syncEntitlementsFromStore(
          downgradeIfUnchanged: true,
        ),
      ).thenAnswer((_) async => renewedStatus);

      final sentAuthHeaders = <String?>[];
      final mockClient = MockClient((request) async {
        sentAuthHeaders.add(request.headers['Authorization']);
        if (request.headers['Authorization'] == 'Bearer stale_token_1') {
          return http.Response(
            jsonEncode({
              'error': 'Invalid subscription',
              'message': 'Unable to verify an active Ember Pro subscription.',
            }),
            403,
          );
        }
        return http.Response(
          jsonEncode({'roomCode': 'ABCDEF', 'hostToken': 'host-secret'}),
          200,
        );
      });

      final session = await http.runWithClient(
        () => repository.startHosting(nickname: 'Host', isCloud: true),
        () => mockClient,
      );

      expect(session.roomPin, equals('ABCDEF'));
      expect(
        sentAuthHeaders,
        equals(['Bearer stale_token_1', 'Bearer renewed_token_2']),
      );
      verifyNever(
        () => subscriptionRepository.updateStatus(SubscriptionStatus.free),
      );
    },
  );

  test(
    'downgrades subscription to free after 403 when store sync has no newer token',
    () async {
      final staleStatus = SubscriptionStatus(
        isPro: true,
        tier: SubscriptionTier.proMonthly,
        purchaseToken: 'expired_token_1',
        expirationDate: DateTime.now().add(const Duration(minutes: 1)),
      );

      when(() => subscriptionRepository.currentStatus).thenReturn(staleStatus);
      when(
        () => subscriptionRepository.syncEntitlementsFromStore(
          downgradeIfUnchanged: true,
        ),
      ).thenAnswer((_) async => SubscriptionStatus.free);

      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': 'Invalid subscription',
            'message': 'Unable to verify an active Ember Pro subscription.',
          }),
          403,
        );
      });

      await expectLater(
        http.runWithClient(
          () => repository.startHosting(nickname: 'Host', isCloud: true),
          () => mockClient,
        ),
        throwsA(
          predicate<Object>(
            (e) => e.toString().contains(
              'Unable to verify an active Ember Pro subscription.',
            ),
          ),
        ),
      );

      verify(
        () => subscriptionRepository.syncEntitlementsFromStore(
          downgradeIfUnchanged: true,
        ),
      ).called(1);
      verify(
        () => subscriptionRepository.updateStatus(SubscriptionStatus.free),
      ).called(1);
    },
  );

  test(
    'does not downgrade subscription on 403 from a custom self-hosted relay',
    () async {
      final mockClient = MockClient((request) async {
        return http.Response(jsonEncode({'message': 'Forbidden'}), 403);
      });

      await expectLater(
        http.runWithClient(
          () => repository.startHosting(
            nickname: 'Host',
            isCloud: true,
            customRelayHost: 'relay.example.com',
          ),
          () => mockClient,
        ),
        throwsA(isA<Exception>()),
      );

      verifyNever(
        () => subscriptionRepository.syncEntitlementsFromStore(
          downgradeIfUnchanged: any(named: 'downgradeIfUnchanged'),
        ),
      );
      verifyNever(() => subscriptionRepository.updateStatus(any()));
    },
  );
}
