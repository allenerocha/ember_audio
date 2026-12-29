// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/core/theme/theme_sync_service.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/playback_settings_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockThemeSyncService extends Mock implements ThemeSyncService {}

class MockCrashlyticsService extends Mock implements CrashlyticsService {}

class MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(PlayerSettingsEntity.defaults);
    registerFallbackValue(const SettingsOfflineOnlyWhenNoWifiChanged(true));
    registerFallbackValue(
      const SettingsOfflineOnlyDurationChanged(
        OfflineOnlyDuration.untilTurnedOff,
      ),
    );
  });

  late MockSettingsRepository mockSettingsRepository;
  late MockThemeSyncService mockThemeSyncService;
  late MockCrashlyticsService mockCrashlyticsService;
  late StreamController<PlayerSettingsEntity> settingsStreamController;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final showcase = ShowcaseService();
    showcase.setPreferencesForTesting(prefs);
    await showcase.markSeen(AppShowcaseKeys.playbackSettings);

    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    getIt.registerSingleton<ShowcaseService>(showcase);

    mockSettingsRepository = MockSettingsRepository();
    mockThemeSyncService = MockThemeSyncService();
    mockCrashlyticsService = MockCrashlyticsService();
    settingsStreamController =
        StreamController<PlayerSettingsEntity>.broadcast();

    when(
      () => mockSettingsRepository.watchSettings(),
    ).thenAnswer((_) => settingsStreamController.stream);
    when(() => mockSettingsRepository.updateSettings(any())).thenAnswer((
      invocation,
    ) async {
      final s = invocation.positionalArguments.first as PlayerSettingsEntity;
      return Success(s);
    });
  });

  tearDown(() async {
    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    await settingsStreamController.close();
  });

  group('Offline Only Playback Enforcement', () {
    test(
      'SettingsOfflineOnlyWhenNoWifiChanged updates offlineOnlyWhenNoWifi setting',
      () async {
        final bloc = SettingsBloc(
          mockSettingsRepository,
          mockThemeSyncService,
          mockCrashlyticsService,
          PlayerSettingsEntity.defaults,
        );

        expect(bloc.state.settings.offlineOnlyWhenNoWifi, isFalse);

        bloc.add(const SettingsOfflineOnlyWhenNoWifiChanged(true));
        await Future<void>.delayed(Duration.zero);

        verify(
          () => mockSettingsRepository.updateSettings(
            any(
              that: isA<PlayerSettingsEntity>().having(
                (s) => s.offlineOnlyWhenNoWifi,
                'offlineOnlyWhenNoWifi',
                isTrue,
              ),
            ),
          ),
        ).called(1);

        await bloc.close();
      },
    );

    testWidgets(
      'PlaybackSettingsPage renders offline only switch and dispatches event',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final mockSettingsBloc = MockSettingsBloc();
        when(() => mockSettingsBloc.state).thenReturn(
          SettingsState(
            settings: PlayerSettingsEntity.defaults.copyWith(
              offlineOnlyWhenNoWifi: false,
            ),
            isLoading: false,
          ),
        );
        whenListen(mockSettingsBloc, const Stream<SettingsState>.empty());

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocProvider<SettingsBloc>.value(
              value: mockSettingsBloc,
              child: const PlaybackSettingsPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Verify the tile is rendered
        final tileFinder = find.byKey(
          const Key('playback_settings_offline_only_tile'),
        );
        expect(tileFinder, findsOneWidget);

        // Verify text
        expect(
          find.text('Only Play Downloaded Content Off Wi-Fi / Airplane Mode'),
          findsOneWidget,
        );
        expect(
          find.text(
            'Prevents streaming remote files when in Airplane Mode or disconnected from Wi-Fi.',
          ),
          findsOneWidget,
        );

        // Tap the switch
        await tester.tap(tileFinder);
        await tester.pump();

        verify(
          () => mockSettingsBloc.add(
            const SettingsOfflineOnlyWhenNoWifiChanged(true),
          ),
        ).called(1);

        // Duration selector is hidden when disabled
        expect(
          find.byKey(
            const Key('playback_settings_offline_only_duration_dropdown'),
          ),
          findsNothing,
        );
      },
    );

    test(
      'SettingsOfflineOnlyDurationChanged sets expiration timestamp when enabled and clears for untilTurnedOff',
      () async {
        final fixedNow = DateTime.utc(2026, 12, 1, 12, 0, 0);
        final bloc = SettingsBloc(
          mockSettingsRepository,
          mockThemeSyncService,
          mockCrashlyticsService,
          PlayerSettingsEntity.defaults.copyWith(offlineOnlyWhenNoWifi: true),
        )..nowUtc = () => fixedNow;

        bloc.add(
          const SettingsOfflineOnlyDurationChanged(
            OfflineOnlyDuration.twoHours,
          ),
        );
        await Future<void>.delayed(Duration.zero);

        final expectedExpiryMs = fixedNow
            .add(const Duration(hours: 2))
            .millisecondsSinceEpoch;
        expect(
          bloc.state.settings.offlineOnlyDuration,
          OfflineOnlyDuration.twoHours,
        );
        expect(bloc.state.settings.offlineOnlyExpiresAtMs, expectedExpiryMs);

        // Switching back to Until turned off clears expiration
        bloc.add(
          const SettingsOfflineOnlyDurationChanged(
            OfflineOnlyDuration.untilTurnedOff,
          ),
        );
        await Future<void>.delayed(Duration.zero);

        expect(
          bloc.state.settings.offlineOnlyDuration,
          OfflineOnlyDuration.untilTurnedOff,
        );
        expect(bloc.state.settings.offlineOnlyExpiresAtMs, isNull);

        await bloc.close();
      },
    );

    test(
      'Disabling clears expiration while preserving duration, and re-enabling starts fresh countdown',
      () async {
        var currentNow = DateTime.utc(2026, 12, 1, 12, 0, 0);
        final bloc = SettingsBloc(
          mockSettingsRepository,
          mockThemeSyncService,
          mockCrashlyticsService,
          PlayerSettingsEntity.defaults.copyWith(
            offlineOnlyWhenNoWifi: true,
            offlineOnlyDuration: OfflineOnlyDuration.oneHour,
            offlineOnlyExpiresAtMs: currentNow
                .add(const Duration(hours: 1))
                .millisecondsSinceEpoch,
          ),
        )..nowUtc = () => currentNow;

        // Turn off
        bloc.add(const SettingsOfflineOnlyWhenNoWifiChanged(false));
        await Future<void>.delayed(Duration.zero);

        expect(bloc.state.settings.offlineOnlyWhenNoWifi, isFalse);
        expect(bloc.state.settings.offlineOnlyExpiresAtMs, isNull);
        expect(
          bloc.state.settings.offlineOnlyDuration,
          OfflineOnlyDuration.oneHour,
        );

        // Turn back on 15 minutes later -> fresh 1-hour expiry
        currentNow = currentNow.add(const Duration(minutes: 15));
        bloc.add(const SettingsOfflineOnlyWhenNoWifiChanged(true));
        await Future<void>.delayed(Duration.zero);

        expect(bloc.state.settings.offlineOnlyWhenNoWifi, isTrue);
        expect(
          bloc.state.settings.offlineOnlyExpiresAtMs,
          currentNow.add(const Duration(hours: 1)).millisecondsSinceEpoch,
        );

        await bloc.close();
      },
    );

    test(
      'SettingsOfflineOnlyExpirationChecked disables setting once expired',
      () async {
        var currentNow = DateTime.utc(2026, 12, 1, 12, 0, 0);
        final expiresAtMs = currentNow
            .add(const Duration(minutes: 30))
            .millisecondsSinceEpoch;
        final bloc = SettingsBloc(
          mockSettingsRepository,
          mockThemeSyncService,
          mockCrashlyticsService,
          PlayerSettingsEntity.defaults.copyWith(
            offlineOnlyWhenNoWifi: true,
            offlineOnlyDuration: OfflineOnlyDuration.thirtyMinutes,
            offlineOnlyExpiresAtMs: expiresAtMs,
          ),
        )..nowUtc = () => currentNow;

        // Before expiry: remains enabled
        bloc.add(const SettingsOfflineOnlyExpirationChecked());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.settings.offlineOnlyWhenNoWifi, isTrue);

        // Past expiry: turns off and clears expiry timestamp
        currentNow = currentNow.add(const Duration(minutes: 31));
        bloc.add(const SettingsOfflineOnlyExpirationChecked());
        await Future<void>.delayed(Duration.zero);

        expect(bloc.state.settings.offlineOnlyWhenNoWifi, isFalse);
        expect(bloc.state.settings.offlineOnlyExpiresAtMs, isNull);
        expect(
          bloc.state.settings.offlineOnlyDuration,
          OfflineOnlyDuration.thirtyMinutes,
        );

        await bloc.close();
      },
    );

    test(
      'auto-expiry timer turns off setting when remaining time elapses',
      () async {
        final soonExpiryMs = DateTime.now()
            .toUtc()
            .add(const Duration(milliseconds: 40))
            .millisecondsSinceEpoch;
        final bloc = SettingsBloc(
          mockSettingsRepository,
          mockThemeSyncService,
          mockCrashlyticsService,
          PlayerSettingsEntity.defaults.copyWith(
            offlineOnlyWhenNoWifi: true,
            offlineOnlyDuration: OfflineOnlyDuration.thirtyMinutes,
            offlineOnlyExpiresAtMs: soonExpiryMs,
          ),
        );

        bloc.add(const SettingsStarted());
        await Future<void>.delayed(const Duration(milliseconds: 120));

        expect(bloc.state.settings.offlineOnlyWhenNoWifi, isFalse);
        expect(bloc.state.settings.offlineOnlyExpiresAtMs, isNull);

        await bloc.close();
      },
    );

    test('PlayerSettingsEntity.isOfflineOnlyActiveAt respects expiration', () {
      final now = DateTime.utc(2026, 12, 1, 12, 0, 0);
      final untilTurnedOff = PlayerSettingsEntity.defaults.copyWith(
        offlineOnlyWhenNoWifi: true,
        offlineOnlyDuration: OfflineOnlyDuration.untilTurnedOff,
      );
      expect(untilTurnedOff.isOfflineOnlyActiveAt(now), isTrue);

      final timedActive = PlayerSettingsEntity.defaults.copyWith(
        offlineOnlyWhenNoWifi: true,
        offlineOnlyDuration: OfflineOnlyDuration.oneHour,
        offlineOnlyExpiresAtMs: now
            .add(const Duration(minutes: 10))
            .millisecondsSinceEpoch,
      );
      expect(timedActive.isOfflineOnlyActiveAt(now), isTrue);
      expect(
        timedActive.isOfflineOnlyActiveAt(now.add(const Duration(minutes: 10))),
        isFalse,
      );
    });

    testWidgets(
      'PlaybackSettingsPage shows duration selector when enabled and dispatches duration change',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final mockSettingsBloc = MockSettingsBloc();
        when(() => mockSettingsBloc.state).thenReturn(
          SettingsState(
            settings: PlayerSettingsEntity.defaults.copyWith(
              offlineOnlyWhenNoWifi: true,
              offlineOnlyDuration: OfflineOnlyDuration.untilTurnedOff,
            ),
            isLoading: false,
          ),
        );
        whenListen(mockSettingsBloc, const Stream<SettingsState>.empty());

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocProvider<SettingsBloc>.value(
              value: mockSettingsBloc,
              child: const PlaybackSettingsPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final dropdownFinder = find.byKey(
          const Key('playback_settings_offline_only_duration_dropdown'),
        );
        expect(dropdownFinder, findsOneWidget);
        expect(find.text('Keep Enabled For'), findsOneWidget);
        expect(find.text('Until turned off'), findsOneWidget);
        expect(
          find.text('Remains active until you turn this setting off.'),
          findsOneWidget,
        );

        await tester.tap(dropdownFinder);
        await tester.pumpAndSettle();

        expect(find.text('30 minutes').last, findsOneWidget);
        expect(find.text('2 hours').last, findsOneWidget);
        expect(find.text('24 hours').last, findsOneWidget);

        await tester.tap(find.text('2 hours').last);
        await tester.pumpAndSettle();

        verify(
          () => mockSettingsBloc.add(
            const SettingsOfflineOnlyDurationChanged(
              OfflineOnlyDuration.twoHours,
            ),
          ),
        ).called(1);
      },
    );
  });
}
