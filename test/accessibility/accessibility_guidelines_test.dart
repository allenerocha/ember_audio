// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/widgets/favorite_button.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/pages/now_playing_page.dart';
import 'package:ember_audio/features/player/presentation/widgets/mini_player_bar.dart';
import 'package:ember_audio/features/player/presentation/widgets/queue_bottom_sheet.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/equalizer_page.dart';
import 'package:ember_audio/features/subscription/domain/entities/subscription_status.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:ember_audio/features/subscription/presentation/widgets/pro_paywall_sheet.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockPlayerRepository extends Mock implements PlayerRepository {}

class _MockPlayerBloc extends Mock implements PlayerBloc {}

class _MockSettingsBloc extends Mock implements SettingsBloc {}

class _MockMixtapeBloc extends MockBloc<MixtapeEvent, MixtapeState>
    implements MixtapeBloc {}

class _MockSubscriptionBloc
    extends MockBloc<SubscriptionEvent, SubscriptionState>
    implements SubscriptionBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    BouncingMarqueeText.enableAnimation = false;
    QueueBottomSheet.enableAnimations = false;
  });

  tearDownAll(() {
    BouncingMarqueeText.enableAnimation = true;
    QueueBottomSheet.enableAnimations = true;
  });

  final sampleTracks = [
    Track(
      id: 'track_1',
      title: 'The Fall',
      artist: '3TEETH',
      album: 'Metawar',
      durationMs: 243000,
      format: 'flac',
      bitrate: 1045,
      isExplicit: true,
      isFavorite: true,
      source: TrackSource.local,
      createdAt: DateTime(2026, 1, 1),
      path: '/music/the_fall.flac',
    ),
    Track(
      id: 'track_2',
      title: 'Affluenza',
      artist: '3TEETH',
      album: 'Metawar',
      durationMs: 217000,
      format: 'flac',
      source: TrackSource.local,
      createdAt: DateTime(2026, 1, 1),
      path: '/music/affluenza.flac',
    ),
    Track(
      id: 'track_3',
      title: 'EXXOST',
      artist: '3TEETH',
      album: 'Metawar',
      durationMs: 191000,
      format: 'flac',
      source: TrackSource.local,
      createdAt: DateTime(2026, 1, 1),
      path: '/music/exxost.flac',
    ),
  ];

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
      description: 'Yearly access to Ember Pro',
      price: r'$49.99',
      rawPrice: 49.99,
      currencyCode: 'USD',
    ),
  ];

  Widget buildApp({required ThemeData theme, required Widget home}) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );
  }

  Future<void> expectAllGuidelines(WidgetTester tester) async {
    final handle = tester.ensureSemantics();
    try {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    } finally {
      handle.dispose();
    }
  }

  final themeVariants = <(String, ThemeData)>[
    ('Light Ember', AppTheme.light(.ember)),
    ('Dark Ember', AppTheme.dark(.ember)),
  ];

  group('Accessibility Guidelines', () {
    for (final (themeName, theme) in themeVariants) {
      group(themeName, () {
        testWidgets('NowPlayingPage meets guidelines', (tester) async {
          tester.view.physicalSize = const Size(430 * 3, 932 * 3);
          tester.view.devicePixelRatio = 3.0;
          addTearDown(tester.view.reset);

          final playerRepository = _MockPlayerRepository();
          final playerBloc = _MockPlayerBloc();
          final settingsBloc = _MockSettingsBloc();

          when(
            () => settingsBloc.stream,
          ).thenAnswer((_) => const Stream.empty());
          when(() => settingsBloc.state).thenReturn(const SettingsState());

          when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());
          when(() => playerBloc.state).thenReturn(
            PlayerViewState(
              currentTrack: sampleTracks.first,
              queue: sampleTracks,
              isPlaying: true,
              position: const Duration(seconds: 42),
              duration: const Duration(seconds: 243),
            ),
          );

          await tester.pumpWidget(
            buildApp(
              theme: theme,
              home: MultiBlocProvider(
                providers: [
                  BlocProvider<PlayerBloc>.value(value: playerBloc),
                  BlocProvider<SettingsBloc>.value(value: settingsBloc),
                ],
                child: NowPlayingPage(
                  playerRepository: playerRepository,
                  onCollapse: () {},
                  autoStartShowcase: false,
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          await expectAllGuidelines(tester);
        });

        testWidgets('MiniPlayerBar meets guidelines', (tester) async {
          tester.view.physicalSize = const Size(430 * 3, 932 * 3);
          tester.view.devicePixelRatio = 3.0;
          addTearDown(tester.view.reset);

          final playerBloc = _MockPlayerBloc();
          when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());
          when(() => playerBloc.state).thenReturn(
            PlayerViewState(
              currentTrack: sampleTracks.first,
              queue: sampleTracks,
              isPlaying: true,
              position: const Duration(seconds: 45),
              duration: const Duration(seconds: 243),
            ),
          );

          await tester.pumpWidget(
            buildApp(
              theme: theme,
              home: BlocProvider<PlayerBloc>.value(
                value: playerBloc,
                child: Scaffold(
                  bottomNavigationBar: MiniPlayerBar(onTap: () {}),
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          await expectAllGuidelines(tester);
        });

        testWidgets('EqualizerPage meets guidelines', (tester) async {
          tester.view.physicalSize = const Size(430 * 3, 932 * 3);
          tester.view.devicePixelRatio = 3.0;
          addTearDown(tester.view.reset);

          final settingsBloc = _MockSettingsBloc();
          when(
            () => settingsBloc.stream,
          ).thenAnswer((_) => const Stream.empty());
          when(() => settingsBloc.state).thenReturn(
            SettingsState(
              settings: PlayerSettingsEntity.defaults.copyWith(
                equalizerEnabled: true,
                equalizerPreset: 'rock',
                bassBoost: 3.5,
                trebleBoost: -1.5,
              ),
              isLoading: false,
            ),
          );

          await tester.pumpWidget(
            buildApp(
              theme: theme,
              home: BlocProvider<SettingsBloc>.value(
                value: settingsBloc,
                child: const EqualizerPage(),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          await expectAllGuidelines(tester);
        });

        testWidgets('ProPaywallSheet meets guidelines', (tester) async {
          tester.view.physicalSize = const Size(430 * 3, 932 * 3);
          tester.view.devicePixelRatio = 3.0;
          addTearDown(tester.view.reset);

          final subscriptionBloc = _MockSubscriptionBloc();
          when(
            () => subscriptionBloc.stream,
          ).thenAnswer((_) => const Stream.empty());
          when(() => subscriptionBloc.state).thenReturn(
            SubscriptionState(
              status: SubscriptionStatus.free,
              products: sampleProducts,
              isLoading: false,
            ),
          );

          await tester.pumpWidget(
            buildApp(
              theme: theme,
              home: BlocProvider<SubscriptionBloc>.value(
                value: subscriptionBloc,
                child: const Scaffold(body: ProPaywallSheet()),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          await expectAllGuidelines(tester);
        });

        testWidgets('QueueBottomSheet meets guidelines', (tester) async {
          tester.view.physicalSize = const Size(430 * 3, 932 * 3);
          tester.view.devicePixelRatio = 3.0;
          addTearDown(tester.view.reset);

          final playerBloc = _MockPlayerBloc();
          final mixtapeBloc = _MockMixtapeBloc();

          when(
            () => mixtapeBloc.stream,
          ).thenAnswer((_) => const Stream.empty());
          when(() => mixtapeBloc.state).thenReturn(const MixtapeState());

          when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());
          when(() => playerBloc.state).thenReturn(
            PlayerViewState(
              currentTrack: sampleTracks.first,
              queue: sampleTracks,
              isPlaying: true,
            ),
          );

          await tester.pumpWidget(
            buildApp(
              theme: theme,
              home: MultiBlocProvider(
                providers: [
                  BlocProvider<PlayerBloc>.value(value: playerBloc),
                  BlocProvider<MixtapeBloc>.value(value: mixtapeBloc),
                ],
                child: const Scaffold(body: QueueBottomSheet()),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          await expectAllGuidelines(tester);
        });

        testWidgets(
          'FavoriteButton (favorite & non-favorite) meets guidelines',
          (tester) async {
            await tester.pumpWidget(
              buildApp(
                theme: theme,
                home: Scaffold(
                  body: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FavoriteButton(isFavorite: true, onToggle: () {}),
                        const SizedBox(width: 16),
                        FavoriteButton(isFavorite: false, onToggle: () {}),
                      ],
                    ),
                  ),
                ),
              ),
            );
            await tester.pump();

            await expectAllGuidelines(tester);
          },
        );
      });
    }

    for (final (themeName, theme) in [
      ('Light Coffee', AppTheme.light(.coffee)),
      ('Dark Dracula', AppTheme.dark(.dracula)),
    ]) {
      testWidgets('$themeName EqualizerPage meets guidelines', (tester) async {
        tester.view.physicalSize = const Size(430 * 3, 932 * 3);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.reset);

        final settingsBloc = _MockSettingsBloc();
        when(() => settingsBloc.stream).thenAnswer((_) => const Stream.empty());
        when(() => settingsBloc.state).thenReturn(
          SettingsState(
            settings: PlayerSettingsEntity.defaults.copyWith(
              equalizerEnabled: true,
              equalizerPreset: 'rock',
            ),
            isLoading: false,
          ),
        );

        await tester.pumpWidget(
          buildApp(
            theme: theme,
            home: BlocProvider<SettingsBloc>.value(
              value: settingsBloc,
              child: const EqualizerPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        await expectAllGuidelines(tester);
      });
    }
  });
}
