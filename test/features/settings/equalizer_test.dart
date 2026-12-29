// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/core/theme/theme_sync_service.dart';
import 'package:ember_audio/features/player/data/audio_equalizer_service.dart';
import 'package:ember_audio/features/player/domain/entities/equalizer_preset.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/equalizer_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository {}

class _MockThemeSyncService extends Mock implements ThemeSyncService {}

class _MockCrashlyticsService extends Mock implements CrashlyticsService {}

void main() {
  setUpAll(() {
    registerFallbackValue(PlayerSettingsEntity.defaults);
    registerFallbackValue(AppThemePalette.of(.ember));
  });

  group('AudioEqualizerService', () {
    test('standard ISO frequencies count is 10 and ordered', () {
      expect(AudioEqualizerService.kFrequencies.length, 10);
      expect(
        AudioEqualizerService.kFrequencies,
        equals([32, 64, 125, 250, 500, 1000, 2000, 4000, 8000, 16000]),
      );
    });

    test('formatFrequency formats Hz and kHz correctly', () {
      expect(AudioEqualizerService.formatFrequency(32), '32');
      expect(AudioEqualizerService.formatFrequency(500), '500');
      expect(AudioEqualizerService.formatFrequency(1000), '1k');
      expect(AudioEqualizerService.formatFrequency(4000), '4k');
      expect(AudioEqualizerService.formatFrequency(16000), '16k');
    });

    test('built-in presets all provide 10 frequency bands', () {
      expect(AudioEqualizerService.kBuiltInPresets.length, 10);
      for (final entry in AudioEqualizerService.kBuiltInPresets.entries) {
        expect(entry.value.bands.length, 10);
        for (final freq in AudioEqualizerService.kFrequencies) {
          expect(entry.value.bands.containsKey(freq), isTrue);
          final gain = entry.value.bands[freq]!;
          expect(gain >= AudioEqualizerService.minGain, isTrue);
          expect(gain <= AudioEqualizerService.maxGain, isTrue);
        }
      }
    });

    test('buildMpvAudioFilterString returns empty string when disabled', () {
      final filter = AudioEqualizerService.buildMpvAudioFilterString(
        enabled: false,
        bands: {32: 6.0, 1000: 4.0},
        bassBoost: 3.0,
      );
      expect(filter, '');
    });

    test(
      'buildMpvAudioFilterString returns empty string when all gains are zero',
      () {
        final filter = AudioEqualizerService.buildMpvAudioFilterString(
          enabled: true,
          bands: AudioEqualizerService.flatBands,
          bassBoost: 0.0,
          trebleBoost: 0.0,
        );
        expect(filter, '');
      },
    );

    test(
      'buildMpvAudioFilterString formats peaking EQ, bass, and treble properly',
      () {
        final filter = AudioEqualizerService.buildMpvAudioFilterString(
          enabled: true,
          bands: {32: 3.0, 1000: -2.5},
          bassBoost: 4.0,
          trebleBoost: 2.0,
        );

        expect(filter.startsWith('lavfi=['), isTrue);
        expect(filter.endsWith(']'), isTrue);
        expect(
          filter.contains('equalizer=f=60:width_type=o:w=1.5:g=4.0'),
          isTrue,
        );
        expect(
          filter.contains('equalizer=f=10000:width_type=o:w=1.5:g=2.0'),
          isTrue,
        );
        expect(
          filter.contains('equalizer=f=32:width_type=o:w=1:g=3.0'),
          isTrue,
        );
        expect(
          filter.contains('equalizer=f=1000:width_type=o:w=1:g=-2.5'),
          isTrue,
        );
      },
    );

    test('bands serialization round-trip', () {
      final original = {32: 3.5, 64: -4.0, 125: 0.0, 250: 12.0, 500: -12.0};

      final json = AudioEqualizerService.bandsToJson(original);
      final restored = AudioEqualizerService.bandsFromJson(json);

      expect(restored[32], 3.5);
      expect(restored[64], -4.0);
      expect(restored[250], 12.0);
      expect(restored[500], -12.0);
    });

    test('custom presets serialization round-trip', () {
      final original = {
        'My Profile': {32: 5.0, 1000: -3.0},
      };

      final json = AudioEqualizerService.customPresetsToJson(original);
      final restored = AudioEqualizerService.customPresetsFromJson(json);

      expect(restored.containsKey('My Profile'), isTrue);
      expect(restored['My Profile']?[32], 5.0);
      expect(restored['My Profile']?[1000], -3.0);
    });
  });

  group('SettingsBloc Equalizer Events', () {
    late _MockSettingsRepository repository;
    late _MockThemeSyncService themeSync;
    late _MockCrashlyticsService crashlyticsService;

    setUp(() {
      repository = _MockSettingsRepository();
      themeSync = _MockThemeSyncService();
      crashlyticsService = _MockCrashlyticsService();

      when(
        () => repository.watchSettings(),
      ).thenAnswer((_) => Stream.value(PlayerSettingsEntity.defaults));
      when(() => repository.updateSettings(any())).thenAnswer(
        (inv) async =>
            Success(inv.positionalArguments.first as PlayerSettingsEntity),
      );
      when(() => themeSync.apply(any())).thenAnswer((_) async {});
    });

    blocTest<SettingsBloc, SettingsState>(
      'SettingsEqualizerToggled updates equalizerEnabled',
      build: () => SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults,
      ),
      act: (bloc) => bloc.add(const SettingsEqualizerToggled(true)),
      expect: () => [
        predicate<SettingsState>(
          (state) => state.settings.equalizerEnabled == true,
        ),
      ],
      verify: (_) {
        verify(
          () => repository.updateSettings(
            any(
              that: predicate<PlayerSettingsEntity>(
                (s) => s.equalizerEnabled == true,
              ),
            ),
          ),
        ).called(1);
      },
    );

    blocTest<SettingsBloc, SettingsState>(
      'SettingsEqualizerPresetSelected applies preset band gains and tone values',
      build: () => SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults.copyWith(equalizerEnabled: true),
      ),
      act: (bloc) => bloc.add(const SettingsEqualizerPresetSelected('rock')),
      expect: () => [
        predicate<SettingsState>(
          (state) =>
              state.settings.equalizerPreset == 'rock' &&
              state.settings.equalizerBands[32] == 5.0 &&
              state.settings.bassBoost == 3.0,
        ),
      ],
    );

    blocTest<SettingsBloc, SettingsState>(
      'SettingsEqualizerBandChanged updates single band and marks preset as custom',
      build: () => SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults.copyWith(
          equalizerEnabled: true,
          equalizerPreset: 'flat',
        ),
      ),
      act: (bloc) => bloc.add(
        const SettingsEqualizerBandChanged(frequency: 1000, gain: 4.5),
      ),
      expect: () => [
        predicate<SettingsState>(
          (state) =>
              state.settings.equalizerPreset == 'custom' &&
              state.settings.equalizerBands[1000] == 4.5,
        ),
      ],
    );

    blocTest<SettingsBloc, SettingsState>(
      'SettingsEqualizerBassBoostChanged updates bass boost and marks preset as custom',
      build: () => SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults.copyWith(equalizerEnabled: true),
      ),
      act: (bloc) => bloc.add(const SettingsEqualizerBassBoostChanged(6.0)),
      expect: () => [
        predicate<SettingsState>(
          (state) =>
              state.settings.equalizerPreset == 'custom' &&
              state.settings.bassBoost == 6.0,
        ),
      ],
    );

    blocTest<SettingsBloc, SettingsState>(
      'SettingsEqualizerCustomPresetSaved saves and selects custom profile',
      build: () => SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults.copyWith(equalizerEnabled: true),
      ),
      act: (bloc) => bloc.add(
        const SettingsEqualizerCustomPresetSaved(
          name: 'Studio Master',
          bands: {32: 2.0, 1000: 3.0},
          bass: 1.5,
          treble: 2.0,
        ),
      ),
      expect: () => [
        predicate<SettingsState>(
          (state) =>
              state.settings.equalizerPreset == 'Studio Master' &&
              state.settings.customEqualizerPresets.containsKey(
                'Studio Master',
              ) &&
              state.settings.bassBoost == 1.5 &&
              state.settings.trebleBoost == 2.0,
        ),
      ],
    );

    blocTest<SettingsBloc, SettingsState>(
      'SettingsEqualizerCustomPresetDeleted removes custom preset and falls back to flat',
      build: () => SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults.copyWith(
          equalizerEnabled: true,
          equalizerPreset: 'Studio Master',
          customEqualizerPresets: {
            'Studio Master': {32: 2.0},
          },
        ),
      ),
      act: (bloc) =>
          bloc.add(const SettingsEqualizerCustomPresetDeleted('Studio Master')),
      expect: () => [
        predicate<SettingsState>(
          (state) =>
              state.settings.equalizerPreset == 'flat' &&
              !state.settings.customEqualizerPresets.containsKey(
                'Studio Master',
              ),
        ),
      ],
    );

    blocTest<SettingsBloc, SettingsState>(
      'SettingsEqualizerReset restores flat preset and 0 dB tone boosts',
      build: () => SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults.copyWith(
          equalizerEnabled: true,
          equalizerPreset: 'rock',
          bassBoost: 4.0,
          trebleBoost: 3.0,
        ),
      ),
      act: (bloc) => bloc.add(const SettingsEqualizerReset()),
      expect: () => [
        predicate<SettingsState>(
          (state) =>
              state.settings.equalizerPreset == 'flat' &&
              state.settings.bassBoost == 0.0 &&
              state.settings.trebleBoost == 0.0,
        ),
      ],
    );
  });

  group('EqualizerPage Widget Tests', () {
    late _MockSettingsRepository repository;
    late _MockThemeSyncService themeSync;
    late _MockCrashlyticsService crashlyticsService;
    late SettingsBloc settingsBloc;

    setUp(() {
      repository = _MockSettingsRepository();
      themeSync = _MockThemeSyncService();
      crashlyticsService = _MockCrashlyticsService();

      when(
        () => repository.watchSettings(),
      ).thenAnswer((_) => Stream.value(PlayerSettingsEntity.defaults));
      when(() => repository.updateSettings(any())).thenAnswer(
        (inv) async =>
            Success(inv.positionalArguments.first as PlayerSettingsEntity),
      );
      when(() => themeSync.apply(any())).thenAnswer((_) async {});

      settingsBloc = SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults.copyWith(equalizerEnabled: true),
      );
    });

    tearDown(() {
      settingsBloc.close();
    });

    Widget buildTestWidget() {
      return MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<SettingsBloc>.value(
          value: settingsBloc,
          child: const EqualizerPage(),
        ),
      );
    }

    testWidgets(
      'renders all controls: enable switch, presets, 10 band sliders, and tone sliders',
      (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        // Enable switch
        expect(
          find.byKey(const Key('equalizer_enable_switch')),
          findsOneWidget,
        );

        // Reset & Save preset buttons
        expect(find.byKey(const Key('equalizer_reset_button')), findsOneWidget);
        expect(
          find.byKey(const Key('equalizer_save_preset_button')),
          findsOneWidget,
        );

        // Preset chips
        expect(
          find.byKey(const Key('equalizer_preset_chip_flat')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('equalizer_preset_chip_rock')),
          findsOneWidget,
        );

        // All 10 Frequency Band Sliders exist
        for (final freq in AudioEqualizerService.kFrequencies) {
          expect(
            find.byKey(Key('equalizer_band_slider_$freq')),
            findsOneWidget,
          );
        }

        // Bass boost and Treble sliders
        expect(
          find.byKey(const Key('equalizer_bass_boost_slider')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('equalizer_treble_slider')),
          findsOneWidget,
        );
      },
    );

    testWidgets('tapping preset chip selects preset', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final rockChipFinder = find.byKey(
        const Key('equalizer_preset_chip_rock'),
      );
      await tester.ensureVisible(rockChipFinder);
      await tester.pumpAndSettle();

      await tester.tap(rockChipFinder);
      await tester.pumpAndSettle();

      expect(settingsBloc.state.settings.equalizerPreset, 'rock');
      expect(settingsBloc.state.settings.bassBoost, 3.0);
    });

    testWidgets('tapping reset button resets back to flat preset', (
      tester,
    ) async {
      settingsBloc.emit(
        settingsBloc.state.copyWith(
          settings: settingsBloc.state.settings.copyWith(
            equalizerPreset: 'electronic',
            bassBoost: 3.0,
          ),
        ),
      );

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('equalizer_reset_button')));
      await tester.pumpAndSettle();

      expect(settingsBloc.state.settings.equalizerPreset, 'flat');
      expect(settingsBloc.state.settings.bassBoost, 0.0);
    });

    testWidgets('tapping save preset opens dialog and saves custom preset', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('equalizer_save_preset_button')));
      await tester.pumpAndSettle();

      // Dialog is open
      expect(
        find.byKey(const Key('equalizer_save_preset_textfield')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('equalizer_save_preset_textfield')),
        'My Cool Bass',
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('equalizer_save_preset_confirm_button')),
      );
      await tester.pumpAndSettle();

      expect(settingsBloc.state.settings.equalizerPreset, 'My Cool Bass');
      expect(
        settingsBloc.state.settings.customEqualizerPresets.containsKey(
          'My Cool Bass',
        ),
        isTrue,
      );
    });

    testWidgets(
      'renders AppShowcaseWrapper and AppShowcase targets for equalizer tour',
      (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        expect(find.byType(AppShowcaseWrapper), findsOneWidget);
        expect(find.byType(AppShowcase), findsWidgets);
      },
    );
  });
}
