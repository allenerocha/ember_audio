// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:injectable/injectable.dart';

/// Wraps the native StoreKit / Google Play Billing platform interface.
@lazySingleton
class InAppPurchaseService {
  InAppPurchaseService() : _iap = InAppPurchase.instance;

  @visibleForTesting
  InAppPurchaseService.withInstance(this._iap);

  final InAppPurchase _iap;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final _purchaseUpdateController =
      StreamController<List<PurchaseDetails>>.broadcast();

  /// Default product IDs offered in Ember Audio.
  static const Set<String> defaultProductIds = {
    'audio.ember.pro.weekly',
    'audio.ember.pro.monthly',
    'audio.ember.pro.annual',
  };

  /// Stream of raw purchase updates from StoreKit / Google Play.
  Stream<List<PurchaseDetails>> get purchaseStream =>
      _purchaseUpdateController.stream;

  /// Initializes the service and begins listening to purchase events.
  void initialize() {
    _subscription?.cancel();
    _subscription = _iap.purchaseStream.listen(
      (purchases) {
        _purchaseUpdateController.add(purchases);
      },
      onError: (error) {
        debugPrint('[InAppPurchaseService] Purchase stream error: $error');
      },
    );
  }

  /// Checks if in-app billing is available on the current device.
  Future<bool> isAvailable() async {
    try {
      return await _iap.isAvailable();
    } catch (e) {
      debugPrint('[InAppPurchaseService] isAvailable error: $e');
      return false;
    }
  }

  /// Queries StoreKit or Google Play for product metadata and localized prices.
  Future<List<ProductDetails>> queryProducts({Set<String>? productIds}) async {
    final ids = productIds ?? defaultProductIds;
    try {
      final available = await isAvailable();
      if (!available) {
        debugPrint(
          '[InAppPurchaseService] Billing is unavailable on this device.',
        );
        return [];
      }

      final response = await _iap.queryProductDetails(ids);
      if (response.error != null) {
        debugPrint(
          '[InAppPurchaseService] queryProductDetails error: ${response.error}',
        );
      }
      return response.productDetails;
    } catch (e) {
      debugPrint('[InAppPurchaseService] Error fetching products: $e');
      return [];
    }
  }

  /// Launches the native subscription checkout sheet.
  Future<bool> buyNonConsumable(ProductDetails product) async {
    try {
      final purchaseParam = PurchaseParam(productDetails: product);
      return await _iap.buyNonConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      debugPrint('[InAppPurchaseService] buyNonConsumable error: $e');
      return false;
    }
  }

  /// Triggers account purchase restoration (e.g. on new device or app reinstall).
  Future<void> restorePurchases() async {
    try {
      await _iap.restorePurchases();
    } catch (e) {
      debugPrint('[InAppPurchaseService] restorePurchases error: $e');
      rethrow;
    }
  }

  /// Completes a delivered purchase transaction with the store.
  Future<void> completePurchase(PurchaseDetails purchase) async {
    if (purchase.pendingCompletePurchase) {
      try {
        await _iap.completePurchase(purchase);
      } catch (e) {
        debugPrint('[InAppPurchaseService] completePurchase error: $e');
      }
    }
  }

  /// Disposes background streams.
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    _purchaseUpdateController.close();
  }
}
