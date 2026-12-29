// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';
import 'package:ember_audio/features/subscription/data/repositories/subscription_repository_impl.dart';
import 'package:ember_audio/features/subscription/data/services/in_app_purchase_service.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_status.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_tier.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class MockInAppPurchaseService extends Mock implements InAppPurchaseService {}

String _buildTestJws(Map<String, dynamic> payload) {
  final header = base64Url
      .encode(utf8.encode(jsonEncode({'alg': 'ES256', 'x5c': []})))
      .replaceAll('=', '');
  final body = base64Url
      .encode(utf8.encode(jsonEncode(payload)))
      .replaceAll('=', '');
  final sig = base64Url.encode(utf8.encode('test-sig')).replaceAll('=', '');
  return '$header.$body.$sig';
}

PurchaseDetails _buildPurchase({
  required String productId,
  required String receipt,
  PurchaseStatus status = PurchaseStatus.purchased,
}) {
  return PurchaseDetails(
    purchaseID: 'tx_${productId}_${receipt.hashCode}',
    productID: productId,
    verificationData: PurchaseVerificationData(
      localVerificationData: receipt,
      serverVerificationData: receipt,
      source: 'app_store',
    ),
    transactionDate: DateTime.now().millisecondsSinceEpoch.toString(),
    status: status,
  )..pendingCompletePurchase = true;
}

void main() {
  late MockFlutterSecureStorage mockSecureStorage;
  late MockInAppPurchaseService mockIapService;

  setUpAll(() {
    registerFallbackValue(
      _buildPurchase(productId: 'audio.ember.pro.monthly', receipt: 'dummy'),
    );
  });

  setUp(() {
    mockSecureStorage = MockFlutterSecureStorage();
    mockIapService = MockInAppPurchaseService();

    when(() => mockIapService.initialize()).thenAnswer((_) async {});
    when(
      () => mockIapService.purchaseStream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => mockIapService.restorePurchases()).thenAnswer((_) async {});
    when(() => mockIapService.completePurchase(any())).thenAnswer((_) async {});
    when(
      () => mockSecureStorage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => null);
    when(
      () => mockSecureStorage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});
  });

  group('SubscriptionRepositoryImpl', () {
    test(
      'updateStatus updates currentStatus and writes to secure storage',
      () async {
        final repo = SubscriptionRepositoryImpl(
          mockSecureStorage,
          mockIapService,
        );

        expect(repo.currentStatus.isPro, false);

        const proStatus = SubscriptionStatus(
          isPro: true,
          tier: SubscriptionTier.proAnnual,
          purchaseToken: 'pro_subscriber',
          isAutoRenewing: true,
        );

        await repo.updateStatus(proStatus);

        expect(repo.currentStatus.isPro, true);
        expect(repo.currentStatus.tier, SubscriptionTier.proAnnual);
        expect(repo.currentStatus.purchaseToken, 'pro_subscriber');

        verify(
          () => mockSecureStorage.write(
            key: 'ember_subscription_status_v1',
            value: jsonEncode(proStatus.toJson()),
          ),
        ).called(1);

        repo.dispose();
      },
    );

    test(
      'refreshStatus resets cached pro_subscriber placeholder to free',
      () async {
        const stalePro = SubscriptionStatus(
          isPro: true,
          tier: SubscriptionTier.proAnnual,
          purchaseToken: 'pro_subscriber',
          isAutoRenewing: true,
        );
        when(
          () => mockSecureStorage.read(key: 'ember_subscription_status_v1'),
        ).thenAnswer((_) async => jsonEncode(stalePro.toJson()));

        final repo = SubscriptionRepositoryImpl(
          mockSecureStorage,
          mockIapService,
        );
        await pumpEventQueue();

        expect(repo.currentStatus, equals(SubscriptionStatus.free));
        verify(
          () => mockSecureStorage.write(
            key: 'ember_subscription_status_v1',
            value: jsonEncode(SubscriptionStatus.free.toJson()),
          ),
        ).called(1);

        repo.dispose();
      },
    );

    test(
      'refreshStatus preserves cached Pro status with a real receipt token',
      () async {
        const validPro = SubscriptionStatus(
          isPro: true,
          tier: SubscriptionTier.proAnnual,
          purchaseToken: 'MIIRealStoreKitReceiptBase64==',
          isAutoRenewing: true,
        );
        when(
          () => mockSecureStorage.read(key: 'ember_subscription_status_v1'),
        ).thenAnswer((_) async => jsonEncode(validPro.toJson()));

        final repo = SubscriptionRepositoryImpl(
          mockSecureStorage,
          mockIapService,
        );
        await pumpEventQueue();

        expect(repo.currentStatus.isPro, isTrue);
        expect(
          repo.currentStatus.purchaseToken,
          equals('MIIRealStoreKitReceiptBase64=='),
        );

        repo.dispose();
      },
    );

    test(
      'parseStoreKit2JwsMetadata decodes expiresDate and revocationDate',
      () {
        final expiryMs = DateTime.utc(2027, 1, 15, 12).millisecondsSinceEpoch;
        final validJws = _buildTestJws({'expiresDate': expiryMs});
        final revokedJws = _buildTestJws({
          'expiresDate': expiryMs,
          'revocationDate': DateTime.utc(2026, 12, 1).millisecondsSinceEpoch,
        });

        final validMeta = SubscriptionRepositoryImpl.parseStoreKit2JwsMetadata(
          validJws,
        );
        expect(
          validMeta?.expiresDate,
          equals(DateTime.fromMillisecondsSinceEpoch(expiryMs, isUtc: true)),
        );
        expect(validMeta?.isRevoked, isFalse);

        final revokedMeta =
            SubscriptionRepositoryImpl.parseStoreKit2JwsMetadata(revokedJws);
        expect(revokedMeta?.isRevoked, isTrue);

        expect(
          SubscriptionRepositoryImpl.parseStoreKit2JwsMetadata(
            'MIIRealStoreKitReceiptBase64==',
          ),
          isNull,
        );
      },
    );

    test(
      'purchase updates extract StoreKit 2 JWS expirationDate and ignore expired transactions',
      () async {
        final purchaseController =
            StreamController<List<PurchaseDetails>>.broadcast();
        when(
          () => mockIapService.purchaseStream,
        ).thenAnswer((_) => purchaseController.stream);

        final repo = SubscriptionRepositoryImpl(
          mockSecureStorage,
          mockIapService,
        );

        final expiredMs = DateTime.now()
            .toUtc()
            .subtract(const Duration(minutes: 10))
            .millisecondsSinceEpoch;
        final expiredJws = _buildTestJws({'expiresDate': expiredMs});
        purchaseController.add([
          _buildPurchase(
            productId: 'audio.ember.pro.monthly',
            receipt: expiredJws,
          ),
        ]);
        await pumpEventQueue();

        expect(repo.currentStatus.isPro, isFalse);

        final futureMs = DateTime.now()
            .toUtc()
            .add(const Duration(days: 30))
            .millisecondsSinceEpoch;
        final activeJws = _buildTestJws({'expiresDate': futureMs});
        purchaseController.add([
          _buildPurchase(
            productId: 'audio.ember.pro.monthly',
            receipt: activeJws,
          ),
        ]);
        await pumpEventQueue();

        expect(repo.currentStatus.isPro, isTrue);
        expect(repo.currentStatus.hasActiveEntitlement, isTrue);
        expect(repo.currentStatus.purchaseToken, equals(activeJws));
        expect(
          repo.currentStatus.expirationDate,
          equals(DateTime.fromMillisecondsSinceEpoch(futureMs, isUtc: true)),
        );

        await purchaseController.close();
        repo.dispose();
      },
    );

    test(
      'refreshStatus downgrades cached expired StoreKit 2 JWS without expirationDate when store returns no renewal',
      () async {
        final expiredMs = DateTime.now()
            .toUtc()
            .subtract(const Duration(hours: 2))
            .millisecondsSinceEpoch;
        final expiredJws = _buildTestJws({'expiresDate': expiredMs});
        final legacyCachedPro = SubscriptionStatus(
          isPro: true,
          tier: SubscriptionTier.proMonthly,
          purchaseToken: expiredJws,
          isAutoRenewing: true,
        );
        when(
          () => mockSecureStorage.read(key: 'ember_subscription_status_v1'),
        ).thenAnswer((_) async => jsonEncode(legacyCachedPro.toJson()));

        final repo = SubscriptionRepositoryImpl(
          mockSecureStorage,
          mockIapService,
        )..storeSyncTimeout = const Duration(milliseconds: 30);

        await repo.refreshStatus();

        expect(repo.currentStatus, equals(SubscriptionStatus.free));
        verify(() => mockIapService.restorePurchases()).called(greaterThan(0));
        verify(
          () => mockSecureStorage.write(
            key: 'ember_subscription_status_v1',
            value: jsonEncode(SubscriptionStatus.free.toJson()),
          ),
        ).called(greaterThan(0));

        repo.dispose();
      },
    );

    test(
      'refreshStatus replaces expired StoreKit 2 JWS when store delivers an active renewal',
      () async {
        final purchaseController =
            StreamController<List<PurchaseDetails>>.broadcast();
        when(
          () => mockIapService.purchaseStream,
        ).thenAnswer((_) => purchaseController.stream);

        final expiredMs = DateTime.now()
            .toUtc()
            .subtract(const Duration(hours: 1))
            .millisecondsSinceEpoch;
        final renewedMs = DateTime.now()
            .toUtc()
            .add(const Duration(days: 30))
            .millisecondsSinceEpoch;
        final expiredJws = _buildTestJws({'expiresDate': expiredMs});
        final renewedJws = _buildTestJws({'expiresDate': renewedMs});

        final legacyCachedPro = SubscriptionStatus(
          isPro: true,
          tier: SubscriptionTier.proMonthly,
          purchaseToken: expiredJws,
          isAutoRenewing: true,
        );
        when(
          () => mockSecureStorage.read(key: 'ember_subscription_status_v1'),
        ).thenAnswer((_) async => jsonEncode(legacyCachedPro.toJson()));

        when(() => mockIapService.restorePurchases()).thenAnswer((_) async {
          scheduleMicrotask(() {
            purchaseController.add([
              _buildPurchase(
                productId: 'audio.ember.pro.monthly',
                receipt: renewedJws,
                status: PurchaseStatus.restored,
              ),
            ]);
          });
        });

        final repo = SubscriptionRepositoryImpl(
          mockSecureStorage,
          mockIapService,
        )..storeSyncTimeout = const Duration(milliseconds: 200);

        await repo.refreshStatus();

        expect(repo.currentStatus.isPro, isTrue);
        expect(repo.currentStatus.hasActiveEntitlement, isTrue);
        expect(repo.currentStatus.purchaseToken, equals(renewedJws));
        expect(
          repo.currentStatus.expirationDate,
          equals(DateTime.fromMillisecondsSinceEpoch(renewedMs, isUtc: true)),
        );

        await purchaseController.close();
        repo.dispose();
      },
    );

    test(
      'refreshStatus backfills expirationDate for cached active StoreKit 2 JWS',
      () async {
        final futureMs = DateTime.now()
            .toUtc()
            .add(const Duration(days: 14))
            .millisecondsSinceEpoch;
        final activeJws = _buildTestJws({'expiresDate': futureMs});
        final legacyCachedPro = SubscriptionStatus(
          isPro: true,
          tier: SubscriptionTier.proAnnual,
          purchaseToken: activeJws,
          isAutoRenewing: true,
        );
        when(
          () => mockSecureStorage.read(key: 'ember_subscription_status_v1'),
        ).thenAnswer((_) async => jsonEncode(legacyCachedPro.toJson()));

        final repo = SubscriptionRepositoryImpl(
          mockSecureStorage,
          mockIapService,
        );
        await repo.refreshStatus();

        expect(repo.currentStatus.isPro, isTrue);
        expect(repo.currentStatus.hasActiveEntitlement, isTrue);
        expect(
          repo.currentStatus.expirationDate,
          equals(DateTime.fromMillisecondsSinceEpoch(futureMs, isUtc: true)),
        );
        verifyNever(() => mockIapService.restorePurchases());

        repo.dispose();
      },
    );
  });

  group('SubscriptionBloc integration with repository', () {
    test(
      'updating status in SubscriptionBloc propagates to repository',
      () async {
        final repo = SubscriptionRepositoryImpl(
          mockSecureStorage,
          mockIapService,
        );
        final bloc = SubscriptionBloc(repo);

        const targetStatus = SubscriptionStatus(
          isPro: true,
          tier: SubscriptionTier.proWeekly,
          purchaseToken: 'pro_subscriber',
          isAutoRenewing: true,
        );

        bloc.add(const SubscriptionStatusUpdated(targetStatus));
        await pumpEventQueue();

        expect(bloc.state.isPro, true);
        expect(repo.currentStatus.isPro, true);
        expect(repo.currentStatus.purchaseToken, 'pro_subscriber');

        bloc.close();
        repo.dispose();
      },
    );
  });
}
