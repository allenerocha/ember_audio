// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

/// Defines the available subscription tiers in Ember Audio.
enum SubscriptionTier {
  free,
  proWeekly,
  proMonthly,
  proAnnual;

  /// Whether this tier grants Ember Pro benefits.
  bool get isPro => this != SubscriptionTier.free;

  /// User-facing display name.
  String get displayName => switch (this) {
    SubscriptionTier.free => 'Free',
    SubscriptionTier.proWeekly => 'Ember Pro Weekly',
    SubscriptionTier.proMonthly => 'Ember Pro Monthly',
    SubscriptionTier.proAnnual => 'Ember Pro Annual',
  };

  /// Default Product Identifier mapped to StoreKit / Google Play.
  String? get defaultProductId => switch (this) {
    SubscriptionTier.free => null,
    SubscriptionTier.proWeekly => 'audio.ember.pro.weekly',
    SubscriptionTier.proMonthly => 'audio.ember.pro.monthly',
    SubscriptionTier.proAnnual => 'audio.ember.pro.annual',
  };

  /// Resolves a tier from a store product identifier.
  static SubscriptionTier fromProductId(String? productId) {
    if (productId == null) return SubscriptionTier.free;
    if (productId.contains('annual') || productId.contains('yearly')) {
      return SubscriptionTier.proAnnual;
    }
    if (productId.contains('monthly')) {
      return SubscriptionTier.proMonthly;
    }
    if (productId.contains('weekly')) {
      return SubscriptionTier.proWeekly;
    }
    if (productId.contains('pro')) {
      return SubscriptionTier.proMonthly;
    }
    return SubscriptionTier.free;
  }
}
