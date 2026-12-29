// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/mixtape/presentation/pages/mixtape_action_page.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_status.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_tier.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockMixtapeBloc extends MockBloc<MixtapeEvent, MixtapeState>
    implements MixtapeBloc {}

class _MockSubscriptionBloc
    extends MockBloc<SubscriptionEvent, SubscriptionState>
    implements SubscriptionBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ShowcaseService showcaseService;
  late _MockMixtapeBloc mockMixtapeBloc;
  late _MockSubscriptionBloc mockSubscriptionBloc;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    showcaseService = ShowcaseService();
    showcaseService.setPreferencesForTesting(prefs);

    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    getIt.registerSingleton<ShowcaseService>(showcaseService);

    mockMixtapeBloc = _MockMixtapeBloc();
    mockSubscriptionBloc = _MockSubscriptionBloc();

    when(() => mockMixtapeBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockMixtapeBloc.state).thenReturn(const MixtapeState());

    when(
      () => mockSubscriptionBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => mockSubscriptionBloc.state).thenReturn(
      const SubscriptionState(
        status: SubscriptionStatus(
          isPro: true,
          tier: SubscriptionTier.proAnnual,
        ),
      ),
    );
  });

  tearDown(() {
    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
  });

  testWidgets(
    'MixtapeActionPage mounts AppShowcaseWrapper and AppShowcase host & join targets',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: MultiBlocProvider(
            providers: [
              BlocProvider<MixtapeBloc>.value(value: mockMixtapeBloc),
              BlocProvider<SubscriptionBloc>.value(value: mockSubscriptionBloc),
            ],
            child: const MixtapeActionPage(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(AppShowcaseWrapper), findsOneWidget);
      expect(find.byType(AppShowcase), findsWidgets);
      expect(showcaseService.hasSeen(AppShowcaseKeys.mixtape), isFalse);

      await tester.pump(const Duration(milliseconds: 600));
      expect(showcaseService.hasSeen(AppShowcaseKeys.mixtape), isTrue);
    },
  );
}
