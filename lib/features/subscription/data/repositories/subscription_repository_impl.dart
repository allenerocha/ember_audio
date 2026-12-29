// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';

import 'package:ember_audio/features/subscription/data/services/in_app_purchase_service.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_status.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_tier.dart';
import 'package:ember_audio/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

/// Decoded timing and revocation claims from an Apple StoreKit 2 JWS token.
@visibleForTesting
class StoreKit2JwsMetadata {
  const StoreKit2JwsMetadata({this.expiresDate, this.isRevoked = false});

  /// Subscription period expiration timestamp (UTC), if present in payload.
  final DateTime? expiresDate;

  /// Whether the transaction payload carries a `revocationDate`.
  final bool isRevoked;
}

@LazySingleton(as: SubscriptionRepository)
class SubscriptionRepositoryImpl implements SubscriptionRepository {
  SubscriptionRepositoryImpl(this._secureStorage, this._iapService) {
    _init();
  }

  final FlutterSecureStorage _secureStorage;
  final InAppPurchaseService _iapService;

  static const String _storageKey = 'ember_subscription_status_v1';
  static const String _placeholderToken = 'pro_subscriber';
  static final RegExp _base64UrlSegmentPattern = RegExp(r'^[A-Za-z0-9_-]+$');

  /// Maximum time to wait for StoreKit / Play Billing to deliver a restored
  /// entitlement after calling `restorePurchases()`.
  @visibleForTesting
  Duration storeSyncTimeout = const Duration(milliseconds: 1200);

  static bool _isPlaceholderToken(String? token) {
    final trimmed = token?.trim() ?? '';
    return trimmed.isEmpty || trimmed == _placeholderToken;
  }

  /// Extracts `expiresDate` and `revocationDate` from a StoreKit 2 JWS token.
  ///
  /// Returns `null` for non-JWS tokens (such as Android Play Billing tokens or
  /// legacy StoreKit 1 base64 receipts) or malformed payloads.
  @visibleForTesting
  static StoreKit2JwsMetadata? parseStoreKit2JwsMetadata(String? token) {
    final trimmed = token?.trim() ?? '';
    if (trimmed.isEmpty) return null;

    final parts = trimmed.split('.');
    if (parts.length != 3 ||
        parts.any(
          (part) => part.isEmpty || !_base64UrlSegmentPattern.hasMatch(part),
        )) {
      return null;
    }

    try {
      final decoded = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final json = jsonDecode(decoded);
      if (json is! Map<String, dynamic>) return null;

      final rawExpires = json['expiresDate'];
      final expiresDate = rawExpires is num
          ? DateTime.fromMillisecondsSinceEpoch(rawExpires.toInt(), isUtc: true)
          : null;
      final isRevoked = json['revocationDate'] != null;

      return StoreKit2JwsMetadata(
        expiresDate: expiresDate,
        isRevoked: isRevoked,
      );
    } catch (_) {
      return null;
    }
  }

  final _statusSubject = BehaviorSubject<SubscriptionStatus>.seeded(
    SubscriptionStatus.free,
  );
  final _purchaseUpdatesSubject = PublishSubject<PurchaseDetails>();
  final List<Completer<SubscriptionStatus?>> _pendingStoreSyncCompleters = [];
  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;

  @override
  Stream<SubscriptionStatus> get statusStream => _statusSubject.stream;

  @override
  Stream<PurchaseDetails> get purchaseUpdates => _purchaseUpdatesSubject.stream;

  @override
  SubscriptionStatus get currentStatus => _statusSubject.value;

  void _init() {
    _iapService.initialize();
    _purchaseSub = _iapService.purchaseStream.listen(
      _handlePurchaseUpdates,
      onError: (err) {
        debugPrint('[SubscriptionRepository] Stream error: $err');
      },
    );
    unawaited(refreshStatus());
  }

  @override
  Future<void> refreshStatus() async {
    try {
      final raw = await _secureStorage.read(key: _storageKey);
      if (raw != null) {
        final Map<String, dynamic> json = jsonDecode(raw);
        final status = SubscriptionStatus.fromJson(json);

        // Backfill expiration from cached StoreKit 2 JWS tokens that were saved
        // before expirationDate extraction existed.
        final jwsMeta = parseStoreKit2JwsMetadata(status.purchaseToken);
        final effectiveExpiration =
            status.expirationDate ?? jwsMeta?.expiresDate;
        final normalizedStatus =
            (status.expirationDate == null && effectiveExpiration != null)
            ? status.copyWith(expirationDate: effectiveExpiration)
            : status;

        final isRevoked = jwsMeta?.isRevoked ?? false;
        final hasInvalidProToken =
            normalizedStatus.isPro &&
            _isPlaceholderToken(normalizedStatus.purchaseToken);

        if (isRevoked || hasInvalidProToken) {
          await _updateStatus(SubscriptionStatus.free);
        } else if (normalizedStatus.isPro && normalizedStatus.isExpired) {
          // Cached entitlement expired; check the store for an auto-renewal
          // before downgrading to free.
          await syncEntitlementsFromStore(downgradeIfUnchanged: true);
        } else if (normalizedStatus.isExpired) {
          await _updateStatus(SubscriptionStatus.free);
        } else if (normalizedStatus != status) {
          await _updateStatus(normalizedStatus);
        } else {
          _statusSubject.add(normalizedStatus);
        }
      }
    } catch (e) {
      debugPrint('[SubscriptionRepository] Failed to read cached status: $e');
    }
  }

  @override
  Future<SubscriptionStatus> syncEntitlementsFromStore({
    bool downgradeIfUnchanged = false,
  }) async {
    final activationCompleter = Completer<SubscriptionStatus?>();
    _pendingStoreSyncCompleters.add(activationCompleter);

    try {
      await _iapService.restorePurchases();
      final refreshed = await activationCompleter.future.timeout(
        storeSyncTimeout,
        onTimeout: () => null,
      );
      if (refreshed != null &&
          refreshed.hasActiveEntitlement &&
          !_isPlaceholderToken(refreshed.purchaseToken)) {
        return refreshed;
      }
    } catch (e) {
      debugPrint(
        '[SubscriptionRepository] Failed to sync entitlements from store: $e',
      );
    } finally {
      _pendingStoreSyncCompleters.remove(activationCompleter);
    }

    if (downgradeIfUnchanged) {
      await _updateStatus(SubscriptionStatus.free);
    }
    return currentStatus;
  }

  @override
  Future<void> updateStatus(SubscriptionStatus newStatus) async {
    await _updateStatus(newStatus);
  }

  Future<void> _updateStatus(SubscriptionStatus newStatus) async {
    _statusSubject.add(newStatus);
    try {
      await _secureStorage.write(
        key: _storageKey,
        value: jsonEncode(newStatus.toJson()),
      );
    } catch (e) {
      debugPrint('[SubscriptionRepository] Failed to cache status: $e');
    }
  }

  void _notifyPendingStoreSyncs(SubscriptionStatus status) {
    if (_pendingStoreSyncCompleters.isEmpty) return;
    final pending = List<Completer<SubscriptionStatus?>>.from(
      _pendingStoreSyncCompleters,
    );
    for (final completer in pending) {
      if (!completer.isCompleted) {
        completer.complete(status);
      }
    }
  }

  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      _purchaseUpdatesSubject.add(purchase);
      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          final tier = SubscriptionTier.fromProductId(purchase.productID);
          final rawReceipt =
              purchase.verificationData.serverVerificationData.isNotEmpty
              ? purchase.verificationData.serverVerificationData
              : purchase.verificationData.localVerificationData;
          final receipt = rawReceipt
              .replaceAll('\r', '')
              .replaceAll('\n', '')
              .trim();

          if (_isPlaceholderToken(receipt)) {
            debugPrint(
              '[SubscriptionRepository] Purchase delivered empty verification receipt; skipping Pro activation.',
            );
            await _iapService.completePurchase(purchase);
            break;
          }

          final jwsMeta = parseStoreKit2JwsMetadata(receipt);
          if (jwsMeta != null) {
            if (jwsMeta.isRevoked) {
              debugPrint(
                '[SubscriptionRepository] Ignoring revoked StoreKit 2 transaction.',
              );
              await _iapService.completePurchase(purchase);
              break;
            }
            if (jwsMeta.expiresDate != null &&
                !jwsMeta.expiresDate!.isAfter(DateTime.now())) {
              debugPrint(
                '[SubscriptionRepository] Ignoring expired StoreKit 2 transaction (expired ${jwsMeta.expiresDate!.toIso8601String()}).',
              );
              await _iapService.completePurchase(purchase);
              break;
            }
            final currentExpiry = currentStatus.expirationDate;
            if (currentStatus.hasActiveEntitlement &&
                jwsMeta.expiresDate != null &&
                currentExpiry != null &&
                jwsMeta.expiresDate!.isBefore(currentExpiry)) {
              await _iapService.completePurchase(purchase);
              break;
            }
          }

          final updatedStatus = SubscriptionStatus(
            isPro: true,
            tier: tier,
            activeProductId: purchase.productID,
            expirationDate: jwsMeta?.expiresDate,
            purchaseToken: receipt,
            isAutoRenewing: true,
          );

          await _updateStatus(updatedStatus);
          _notifyPendingStoreSyncs(updatedStatus);
          await _iapService.completePurchase(purchase);

        case PurchaseStatus.error:
          debugPrint(
            '[SubscriptionRepository] Purchase error: ${purchase.error?.message}',
          );
          await _iapService.completePurchase(purchase);

        case PurchaseStatus.canceled:
          debugPrint('[SubscriptionRepository] Purchase canceled by user');

        case PurchaseStatus.pending:
          debugPrint(
            '[SubscriptionRepository] Purchase pending confirmation...',
          );
      }
    }
  }

  @override
  Future<List<ProductDetails>> loadProducts({Set<String>? productIds}) async {
    return _iapService.queryProducts(productIds: productIds);
  }

  @override
  Future<bool> purchaseSubscription(ProductDetails product) async {
    return _iapService.buyNonConsumable(product);
  }

  @override
  Future<void> restorePurchases() async {
    await _iapService.restorePurchases();
  }

  /// Testing helper to set subscriber status directly in development.
  @visibleForTesting
  Future<void> setDebugStatus(SubscriptionStatus status) async {
    await _updateStatus(status);
  }

  void dispose() {
    for (final completer in _pendingStoreSyncCompleters) {
      if (!completer.isCompleted) {
        completer.complete(null);
      }
    }
    _pendingStoreSyncCompleters.clear();
    _purchaseSub?.cancel();
    _purchaseSub = null;
    _statusSubject.close();
    _purchaseUpdatesSubject.close();
    _iapService.dispose();
  }
}
