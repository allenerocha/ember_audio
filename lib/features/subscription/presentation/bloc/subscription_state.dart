// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/subscription/domain/entities/subscription_status.dart';
import 'package:equatable/equatable.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class SubscriptionState extends Equatable {
  const SubscriptionState({
    this.status = SubscriptionStatus.free,
    this.products = const [],
    this.isLoading = false,
    this.isPurchasing = false,
    this.errorMessage,
    this.successMessage,
  });

  /// The active user subscription status.
  final SubscriptionStatus status;

  /// Available products fetched from StoreKit / Google Play.
  final List<ProductDetails> products;

  /// True when querying products or restoring purchases.
  final bool isLoading;

  /// True during an active purchase transaction.
  final bool isPurchasing;

  /// Error message if an operation failed.
  final String? errorMessage;

  /// Success message (e.g. 'Ember Pro activated!').
  final String? successMessage;

  /// Convenient getter indicating whether the user is an active Pro subscriber.
  bool get isPro => status.hasActiveEntitlement;

  SubscriptionState copyWith({
    SubscriptionStatus? status,
    List<ProductDetails>? products,
    bool? isLoading,
    bool? isPurchasing,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return SubscriptionState(
      status: status ?? this.status,
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      isPurchasing: isPurchasing ?? this.isPurchasing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess
          ? null
          : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    products,
    isLoading,
    isPurchasing,
    errorMessage,
    successMessage,
  ];
}
