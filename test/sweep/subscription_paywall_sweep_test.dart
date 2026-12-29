// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_status.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:ember_audio/features/subscription/presentation/widgets/pro_paywall_sheet.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:locale_sweep/locale_sweep.dart';
import 'package:mocktail/mocktail.dart';

class MockSubscriptionBloc
    extends MockBloc<SubscriptionEvent, SubscriptionState>
    implements SubscriptionBloc {}

class MockProductDetails extends Mock implements ProductDetails {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockSubscriptionBloc mockSubscriptionBloc;

  final sampleProducts = [
    ProductDetails(
      id: 'ember_pro_weekly',
      title: 'Ember Pro Weekly',
      description: 'Weekly access to Ember Pro',
      price: r'$2.99',
      rawPrice: 2.99,
      currencyCode: 'USD',
    ),
    ProductDetails(
      id: 'ember_pro_monthly',
      title: 'Ember Pro Monthly',
      description: 'Monthly access to Ember Pro',
      price: r'$8.99',
      rawPrice: 8.99,
      currencyCode: 'USD',
    ),
    ProductDetails(
      id: 'ember_pro_annual',
      title: 'Ember Pro Annual',
      description: 'Yearly access to Ember Pro with 55% discount',
      price: r'$49.99',
      rawPrice: 49.99,
      currencyCode: 'USD',
    ),
  ];

  setUp(() {
    mockSubscriptionBloc = MockSubscriptionBloc();
    when(
      () => mockSubscriptionBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => mockSubscriptionBloc.state).thenReturn(
      SubscriptionState(
        status: SubscriptionStatus.free,
        products: sampleProducts,
        isLoading: false,
      ),
    );
  });

  Widget wrapInOverlay(Widget child) {
    return ScaffoldMessenger(
      child: Overlay(
        initialEntries: [
          OverlayEntry(builder: (context) => Material(child: child)),
        ],
      ),
    );
  }

  group('ProPaywallSheet', () {
    sweepTest(
      'subscription_paywall_sheet',
      builder: () => BlocProvider<SubscriptionBloc>.value(
        value: mockSubscriptionBloc,
        child: wrapInOverlay(const Scaffold(body: ProPaywallSheet())),
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      locales: ['en', 'de', 'es', 'fr', 'ja', 'ko', 'ru', 'zh'],
      textScales: [1.0, 1.5, 2.0],
      viewports: [ViewportPreset.phone, ViewportPreset.tablet],
      darkMode: true,
      compareScreenshots: false,
      captureScreenshots: false,
      arbDir: 'lib/l10n',
    );
  });
}
