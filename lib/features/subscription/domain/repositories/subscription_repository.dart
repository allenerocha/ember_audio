// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/subscription/domain/entities/subscription_status.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Contract for managing user subscriptions and store purchases.
abstract class SubscriptionRepository {
  /// Stream of active subscription status changes.
  Stream<SubscriptionStatus> get statusStream;

  /// Stream of raw store purchase updates (errors, cancellations, completions).
  Stream<PurchaseDetails> get purchaseUpdates;

  /// Current synchronous snapshot of the user's subscription status.
  SubscriptionStatus get currentStatus;

  /// Loads available subscription products from StoreKit / Google Play.
  Future<List<ProductDetails>> loadProducts({Set<String>? productIds});

  /// Initiates the native purchase sheet for [product].
  Future<bool> purchaseSubscription(ProductDetails product);

  /// Restores previous purchases from the user's App Store / Google Play account.
  Future<void> restorePurchases();

  /// Refreshes and verifies the local subscription status.
  Future<void> refreshStatus();

  /// Queries the store for active entitlements to pick up renewals or confirm
  /// expiration, updating the cached status accordingly.
  Future<SubscriptionStatus> syncEntitlementsFromStore({
    bool downgradeIfUnchanged = false,
  });

  /// Updates and caches the user's active subscription status.
  Future<void> updateStatus(SubscriptionStatus status);
}
