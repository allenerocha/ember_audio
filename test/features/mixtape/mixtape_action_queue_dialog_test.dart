// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/mixtape/presentation/pages/mixtape_action_page.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_status.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_tier.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockMixtapeBloc extends MockBloc<MixtapeEvent, MixtapeState>
    implements MixtapeBloc {}

class _MockSubscriptionBloc
    extends MockBloc<SubscriptionEvent, SubscriptionState>
    implements SubscriptionBloc {}

class _MockPlayerBloc extends MockBloc<PlayerEvent, PlayerViewState>
    implements PlayerBloc {}

Track _track(String id, String title) => Track(
  id: id,
  path: '/music/$id.flac',
  title: title,
  artist: 'Artist',
  album: 'Album',
  durationMs: 180000,
  format: 'flac',
  source: TrackSource.local,
  createdAt: DateTime(2026),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockMixtapeBloc mockMixtapeBloc;
  late _MockSubscriptionBloc mockSubscriptionBloc;
  late _MockPlayerBloc mockPlayerBloc;

  setUpAll(() {
    registerFallbackValue(const MixtapeHostRequested(nickname: 'Host'));
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final showcaseService = ShowcaseService()..setPreferencesForTesting(prefs);
    await showcaseService.markSeen(AppShowcaseKeys.mixtape);

    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    getIt.registerSingleton<ShowcaseService>(showcaseService);

    mockMixtapeBloc = _MockMixtapeBloc();
    mockSubscriptionBloc = _MockSubscriptionBloc();
    mockPlayerBloc = _MockPlayerBloc();

    when(() => mockMixtapeBloc.state).thenReturn(const MixtapeState());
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

  Widget buildPage(PlayerViewState playerState) {
    when(() => mockPlayerBloc.state).thenReturn(playerState);
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MultiBlocProvider(
        providers: [
          BlocProvider<MixtapeBloc>.value(value: mockMixtapeBloc),
          BlocProvider<SubscriptionBloc>.value(value: mockSubscriptionBloc),
          BlocProvider<PlayerBloc>.value(value: mockPlayerBloc),
        ],
        child: const MixtapeActionPage(),
      ),
    );
  }

  Future<void> pumpUi(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> tapStartMixtape(WidgetTester tester) async {
    final startButton = find.text('Start Mixtape');
    await tester.ensureVisible(startButton);
    await pumpUi(tester);
    await tester.tap(startButton);
    await pumpUi(tester);
  }

  testWidgets(
    'shows queue choice dialog when upcoming tracks exist and starts a new queue when selected',
    (tester) async {
      final t1 = _track('1', 'Now Playing');
      final t2 = _track('2', 'Up Next 1');
      final t3 = _track('3', 'Up Next 2');

      await tester.pumpWidget(
        buildPage(PlayerViewState(currentTrack: t1, queue: [t1, t2, t3])),
      );
      await pumpUi(tester);

      await tapStartMixtape(tester);

      expect(find.text('Mixtape Queue'), findsOneWidget);
      expect(find.text('Start New Queue'), findsOneWidget);
      expect(find.text('Use Current Queue'), findsOneWidget);

      await tester.tap(find.text('Start New Queue'));
      await pumpUi(tester);

      verify(
        () => mockMixtapeBloc.add(
          const MixtapeHostRequested(
            nickname: 'Host',
            isCloud: true,
            startNewQueue: true,
          ),
        ),
      ).called(1);
    },
  );

  testWidgets(
    'uses current queue when Use Current Queue is tapped in the dialog',
    (tester) async {
      final t1 = _track('1', 'Now Playing');
      final t2 = _track('2', 'Up Next 1');

      await tester.pumpWidget(
        buildPage(PlayerViewState(currentTrack: t1, queue: [t1, t2])),
      );
      await pumpUi(tester);

      await tapStartMixtape(tester);
      expect(find.text('Mixtape Queue'), findsOneWidget);

      await tester.tap(find.text('Use Current Queue'));
      await pumpUi(tester);

      verify(
        () => mockMixtapeBloc.add(
          const MixtapeHostRequested(
            nickname: 'Host',
            isCloud: true,
            startNewQueue: false,
          ),
        ),
      ).called(1);
    },
  );

  testWidgets('cancelling the queue choice dialog does not start hosting', (
    tester,
  ) async {
    final t1 = _track('1', 'Now Playing');
    final t2 = _track('2', 'Up Next 1');

    await tester.pumpWidget(
      buildPage(PlayerViewState(currentTrack: t1, queue: [t1, t2])),
    );
    await pumpUi(tester);

    await tapStartMixtape(tester);
    expect(find.text('Mixtape Queue'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await pumpUi(tester);

    verifyNever(() => mockMixtapeBloc.add(any()));
  });

  testWidgets(
    'skips dialog and starts directly when there are no upcoming tracks',
    (tester) async {
      final t1 = _track('1', 'Only Current');

      await tester.pumpWidget(
        buildPage(PlayerViewState(currentTrack: t1, queue: [t1])),
      );
      await pumpUi(tester);

      await tapStartMixtape(tester);

      expect(find.text('Mixtape Queue'), findsNothing);
      verify(
        () => mockMixtapeBloc.add(
          const MixtapeHostRequested(
            nickname: 'Host',
            isCloud: true,
            startNewQueue: false,
          ),
        ),
      ).called(1);
    },
  );

  testWidgets(
    'shows SnackBar and clears error when MixtapeBloc emits a host errorMessage',
    (tester) async {
      final controller = StreamController<MixtapeState>.broadcast();
      whenListen(
        mockMixtapeBloc,
        controller.stream,
        initialState: const MixtapeState(),
      );

      await tester.pumpWidget(buildPage(const PlayerViewState()));
      await pumpUi(tester);

      controller.add(
        const MixtapeState(
          errorMessage: 'Unable to verify an active Ember Pro subscription.',
        ),
      );
      await pumpUi(tester);

      expect(
        find.text('Unable to verify an active Ember Pro subscription.'),
        findsOneWidget,
      );
      verify(() => mockMixtapeBloc.add(const MixtapeClearError())).called(1);

      await controller.close();
    },
  );
}
