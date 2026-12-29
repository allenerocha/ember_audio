// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/subscription/domain/entities/subscription_status.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_tier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SubscriptionTier', () {
    test('correctly identifies pro entitlement and defaults', () {
      expect(SubscriptionTier.free.isPro, false);
      expect(SubscriptionTier.proWeekly.isPro, true);
      expect(SubscriptionTier.proMonthly.isPro, true);
      expect(SubscriptionTier.proAnnual.isPro, true);

      expect(SubscriptionTier.free.defaultProductId, isNull);
      expect(
        SubscriptionTier.proWeekly.defaultProductId,
        'audio.ember.pro.weekly',
      );
      expect(
        SubscriptionTier.proMonthly.defaultProductId,
        'audio.ember.pro.monthly',
      );
      expect(
        SubscriptionTier.proAnnual.defaultProductId,
        'audio.ember.pro.annual',
      );
    });

    test('resolves tier from store product ID strings', () {
      expect(
        SubscriptionTier.fromProductId('audio.ember.pro.weekly'),
        SubscriptionTier.proWeekly,
      );
      expect(
        SubscriptionTier.fromProductId('audio.ember.pro.monthly'),
        SubscriptionTier.proMonthly,
      );
      expect(
        SubscriptionTier.fromProductId('audio.ember.pro.annual'),
        SubscriptionTier.proAnnual,
      );
      expect(
        SubscriptionTier.fromProductId('audio.ember.yearly'),
        SubscriptionTier.proAnnual,
      );
      expect(
        SubscriptionTier.fromProductId('unknown_id'),
        SubscriptionTier.free,
      );
      expect(SubscriptionTier.fromProductId(null), SubscriptionTier.free);
    });
  });

  group('SubscriptionStatus', () {
    test('serializes and deserializes correctly', () {
      final now = DateTime.now();
      final status = SubscriptionStatus(
        isPro: true,
        tier: SubscriptionTier.proMonthly,
        activeProductId: 'audio.ember.pro.monthly',
        expirationDate: now,
        isAutoRenewing: true,
        purchaseToken: 'sample_receipt_token_abc',
      );

      final json = status.toJson();
      final restored = SubscriptionStatus.fromJson(json);

      expect(restored.isPro, true);
      expect(restored.tier, SubscriptionTier.proMonthly);
      expect(restored.activeProductId, 'audio.ember.pro.monthly');
      expect(restored.isAutoRenewing, true);
      expect(restored.purchaseToken, 'sample_receipt_token_abc');
      expect(restored.expirationDate?.toIso8601String(), now.toIso8601String());
    });

    test('free status constant is not pro', () {
      expect(SubscriptionStatus.free.isPro, false);
      expect(SubscriptionStatus.free.tier, SubscriptionTier.free);
      expect(SubscriptionStatus.free.purchaseToken, isNull);
    });

    test('copyWith updates properties as expected', () {
      const initial = SubscriptionStatus.free;
      final upgraded = initial.copyWith(
        isPro: true,
        tier: SubscriptionTier.proAnnual,
      );

      expect(upgraded.isPro, true);
      expect(upgraded.tier, SubscriptionTier.proAnnual);
    });

    test('isExpired and hasActiveEntitlement reflect expirationDate', () {
      final expired = SubscriptionStatus(
        isPro: true,
        tier: SubscriptionTier.proMonthly,
        expirationDate: DateTime.now().subtract(const Duration(minutes: 5)),
      );
      final active = SubscriptionStatus(
        isPro: true,
        tier: SubscriptionTier.proMonthly,
        expirationDate: DateTime.now().add(const Duration(days: 7)),
      );
      const unknownExpiry = SubscriptionStatus(
        isPro: true,
        tier: SubscriptionTier.proAnnual,
      );

      expect(expired.isExpired, isTrue);
      expect(expired.hasActiveEntitlement, isFalse);
      expect(active.isExpired, isFalse);
      expect(active.hasActiveEntitlement, isTrue);
      expect(unknownExpiry.isExpired, isFalse);
      expect(unknownExpiry.hasActiveEntitlement, isTrue);
      expect(SubscriptionStatus.free.hasActiveEntitlement, isFalse);
    });
  });
}
