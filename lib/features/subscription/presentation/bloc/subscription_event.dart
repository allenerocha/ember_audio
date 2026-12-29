// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/subscription/domain/entities/subscription_status.dart';
import 'package:equatable/equatable.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

abstract class SubscriptionEvent extends Equatable {
  const SubscriptionEvent();

  @override
  List<Object?> get props => [];
}

/// Initializes subscription state and streams.
class SubscriptionStarted extends SubscriptionEvent {
  const SubscriptionStarted();
}

/// Requests store products and localized pricing.
class SubscriptionProductsLoadRequested extends SubscriptionEvent {
  const SubscriptionProductsLoadRequested();
}

/// Requests purchase of a specific store product.
class SubscriptionPurchaseRequested extends SubscriptionEvent {
  const SubscriptionPurchaseRequested(this.product);

  final ProductDetails product;

  @override
  List<Object?> get props => [product.id];
}

/// Requests restoring previous purchases from the store account.
class SubscriptionRestoreRequested extends SubscriptionEvent {
  const SubscriptionRestoreRequested();
}

/// Fired internally when repository subscription status updates.
class SubscriptionStatusUpdated extends SubscriptionEvent {
  const SubscriptionStatusUpdated(this.status);

  final SubscriptionStatus status;

  @override
  List<Object?> get props => [status];
}

/// Clears temporary error or notification messages.
class SubscriptionClearMessages extends SubscriptionEvent {
  const SubscriptionClearMessages();
}

/// Fired when an in-app purchase attempt fails or encounters a StoreKit error.
class SubscriptionPurchaseErrorOccurred extends SubscriptionEvent {
  const SubscriptionPurchaseErrorOccurred(this.error);

  final String error;

  @override
  List<Object?> get props => [error];
}

/// Fired when an in-app purchase sheet is dismissed or canceled by the user.
class SubscriptionPurchaseCanceledByUser extends SubscriptionEvent {
  const SubscriptionPurchaseCanceledByUser();
}
