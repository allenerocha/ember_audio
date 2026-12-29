// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_status.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_tier.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:ember_audio/features/subscription/presentation/widgets/pro_paywall_sheet.dart';
import 'package:ember_audio/features/subscription/presentation/widgets/subscription_success_dialog.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:mocktail/mocktail.dart';

class MockSubscriptionBloc
    extends MockBloc<SubscriptionEvent, SubscriptionState>
    implements SubscriptionBloc {}

void main() {
  late MockSubscriptionBloc mockSubscriptionBloc;

  setUp(() {
    mockSubscriptionBloc = MockSubscriptionBloc();
  });

  Widget buildTestWidget(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(.ember),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<SubscriptionBloc>.value(
        value: mockSubscriptionBloc,
        child: Scaffold(body: child),
      ),
    );
  }

  group('SubscriptionSuccessDialog', () {
    testWidgets('renders celebratory animated icon and title', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const SubscriptionSuccessDialog()),
      );
      await tester.pump(const Duration(milliseconds: 100));

      // Verifies the success confetti animation is present
      final lottieFinder = find.byWidgetPredicate(
        (widget) =>
            widget is LottieBuilder &&
            widget.lottie is AssetLottie &&
            (widget.lottie as AssetLottie).assetName ==
                AppAssets.successConfetti &&
            widget.delegates != null,
      );
      expect(lottieFinder, findsOneWidget);

      // Verifies pro title and get started button
      expect(find.text('EMBER PRO'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
    });
  });

  group('ProPaywallSheet celebration', () {
    testWidgets('renders paywall options initially when free', (tester) async {
      when(() => mockSubscriptionBloc.state).thenReturn(
        const SubscriptionState(
          status: SubscriptionStatus(isPro: false, tier: SubscriptionTier.free),
        ),
      );

      await tester.pumpWidget(buildTestWidget(const ProPaywallSheet()));
      await tester.pump();

      expect(find.byKey(const ValueKey('paywall_content')), findsOneWidget);
      expect(find.byKey(const ValueKey('celebration_content')), findsNothing);
    });

    testWidgets(
      'plays AppAssets.successConfetti when subscription completes with isPro: true',
      (tester) async {
        when(() => mockSubscriptionBloc.state).thenReturn(
          const SubscriptionState(
            status: SubscriptionStatus(
              isPro: true,
              tier: SubscriptionTier.proAnnual,
            ),
          ),
        );

        await tester.pumpWidget(buildTestWidget(const ProPaywallSheet()));
        await tester.pump();

        expect(
          find.byKey(const ValueKey('celebration_content')),
          findsOneWidget,
        );

        // Verifies AppAssets.successConfetti is playing with delegates
        final lottieFinder = find.byWidgetPredicate(
          (widget) =>
              widget is LottieBuilder &&
              widget.lottie is AssetLottie &&
              (widget.lottie as AssetLottie).assetName ==
                  AppAssets.successConfetti &&
              widget.delegates != null,
        );
        expect(lottieFinder, findsOneWidget);

        // Verifies Get Started button
        expect(find.text('Get Started', skipOffstage: false), findsOneWidget);
      },
    );
  });
}
