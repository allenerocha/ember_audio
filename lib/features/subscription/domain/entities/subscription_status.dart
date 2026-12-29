// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/subscription/domain/entities/subscription_tier.dart';
import 'package:equatable/equatable.dart';

/// Represents the active subscription status and entitlement for Ember Audio.
class SubscriptionStatus extends Equatable {
  const SubscriptionStatus({
    required this.isPro,
    required this.tier,
    this.activeProductId,
    this.expirationDate,
    this.isAutoRenewing = false,
    this.purchaseToken,
  });

  /// Default free tier status.
  static const SubscriptionStatus free = SubscriptionStatus(
    isPro: false,
    tier: SubscriptionTier.free,
  );

  /// Whether the user currently has an active Ember Pro entitlement.
  final bool isPro;

  /// The active subscription tier.
  final SubscriptionTier tier;

  /// Store product identifier (e.g. 'audio.ember.pro.monthly').
  final String? activeProductId;

  /// Date when the current subscription term expires.
  final DateTime? expirationDate;

  /// Whether the subscription will automatically renew.
  final bool isAutoRenewing;

  /// Base64 App Store transaction receipt or Play Billing purchase token.
  final String? purchaseToken;

  /// Whether this subscription's known [expirationDate] has elapsed.
  bool get isExpired =>
      expirationDate != null && !expirationDate!.isAfter(DateTime.now());

  /// Whether this status grants an active (non-expired) Ember Pro entitlement.
  bool get hasActiveEntitlement => isPro && !isExpired;

  /// Creates a copy of this status with optional overrides.
  SubscriptionStatus copyWith({
    bool? isPro,
    SubscriptionTier? tier,
    String? activeProductId,
    DateTime? expirationDate,
    bool? isAutoRenewing,
    String? purchaseToken,
  }) {
    return SubscriptionStatus(
      isPro: isPro ?? this.isPro,
      tier: tier ?? this.tier,
      activeProductId: activeProductId ?? this.activeProductId,
      expirationDate: expirationDate ?? this.expirationDate,
      isAutoRenewing: isAutoRenewing ?? this.isAutoRenewing,
      purchaseToken: purchaseToken ?? this.purchaseToken,
    );
  }

  /// Serializes status for local storage caching.
  Map<String, dynamic> toJson() => {
    'isPro': isPro,
    'tier': tier.name,
    'activeProductId': activeProductId,
    'expirationDate': expirationDate?.toIso8601String(),
    'isAutoRenewing': isAutoRenewing,
    'purchaseToken': purchaseToken,
  };

  /// Deserializes status from cached storage.
  factory SubscriptionStatus.fromJson(Map<String, dynamic> json) {
    final tierName = json['tier'] as String?;
    final tier = SubscriptionTier.values.firstWhere(
      (t) => t.name == tierName,
      orElse: () => SubscriptionTier.free,
    );
    final dateStr = json['expirationDate'] as String?;

    return SubscriptionStatus(
      isPro: json['isPro'] as bool? ?? false,
      tier: tier,
      activeProductId: json['activeProductId'] as String?,
      expirationDate: dateStr != null ? DateTime.tryParse(dateStr) : null,
      isAutoRenewing: json['isAutoRenewing'] as bool? ?? false,
      purchaseToken: json['purchaseToken'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    isPro,
    tier,
    activeProductId,
    expirationDate,
    isAutoRenewing,
    purchaseToken,
  ];
}
