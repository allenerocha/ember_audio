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
import 'package:mocktail/mocktail.dart';

class MockSubscriptionBloc
    extends MockBloc<SubscriptionEvent, SubscriptionState>
    implements SubscriptionBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockSubscriptionBloc subscriptionBloc;

  setUp(() {
    subscriptionBloc = MockSubscriptionBloc();
    when(() => subscriptionBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => subscriptionBloc.state).thenReturn(
      const SubscriptionState(status: SubscriptionStatus.free, products: []),
    );
  });

  testWidgets(
    'ProPaywallSheet renders StoreKit auto-renewal compliance and legal links on iOS',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: BlocProvider<SubscriptionBloc>.value(
              value: subscriptionBloc,
              child: const ProPaywallSheet(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify legal buttons are present on iOS
      expect(find.text('Terms of Use (EULA)'), findsOneWidget);
      expect(find.text('License (AGPL-3.0)'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('Restore Purchases'), findsOneWidget);

      // Verify Apple StoreKit Auto-Renewal compliance copy
      expect(
        find.textContaining(
          'Payment will be charged to your App Store account',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('Terms of Use (EULA), and Privacy Policy'),
        findsOneWidget,
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'ProPaywallSheet renders Google Play terms and AGPL license without Apple EULA on Android',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: BlocProvider<SubscriptionBloc>.value(
              value: subscriptionBloc,
              child: const ProPaywallSheet(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Terms of Use (EULA)'), findsNothing);
      expect(find.text('License (AGPL-3.0)'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('Restore Purchases'), findsOneWidget);
      expect(
        find.textContaining(
          'Payment will be charged to your Google Play account',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('GNU AGPL-3.0'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
