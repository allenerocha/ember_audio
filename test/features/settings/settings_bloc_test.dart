// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/services/orientation_lock_service.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/core/theme/theme_sync_service.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository {}

class _MockThemeSyncService extends Mock implements ThemeSyncService {}

class _MockCrashlyticsService extends Mock implements CrashlyticsService {}

class _MockOrientationLockService extends Mock
    implements OrientationLockService {}

void main() {
  late _MockSettingsRepository repository;
  late _MockThemeSyncService themeSync;
  late _MockCrashlyticsService crashlyticsService;
  late _MockOrientationLockService orientationLockService;

  setUpAll(() {
    registerFallbackValue(PlayerSettingsEntity.defaults);
    registerFallbackValue(AppThemePalette.of(.ember));
    registerFallbackValue(OrientationLock.system);
  });

  setUp(() {
    repository = _MockSettingsRepository();
    themeSync = _MockThemeSyncService();
    crashlyticsService = _MockCrashlyticsService();
    orientationLockService = _MockOrientationLockService();
    when(
      () => repository.watchSettings(),
    ).thenAnswer((_) => Stream.value(PlayerSettingsEntity.defaults));
    when(() => themeSync.apply(any())).thenAnswer((_) async {});
    when(
      () => crashlyticsService.setCollectionEnabled(any()),
    ).thenAnswer((_) async {});
    when(() => orientationLockService.apply(any())).thenAnswer((_) async {});
  });

  blocTest<SettingsBloc, SettingsState>(
    'emits settings from repository on start',
    build: () => SettingsBloc(
      repository,
      themeSync,
      crashlyticsService,
      PlayerSettingsEntity.defaults,
    ),
    act: (bloc) => bloc.add(const SettingsStarted()),
    expect: () => [
      isA<SettingsState>()
          .having((s) => s.isLoading, 'isLoading', false)
          .having(
            (s) => s.settings.themePreference,
            'theme',
            ThemePreference.system,
          ),
    ],
  );

  blocTest<SettingsBloc, SettingsState>(
    'updates theme preference',
    build: () {
      when(() => repository.updateSettings(any())).thenAnswer((
        invocation,
      ) async {
        final settings =
            invocation.positionalArguments.first as PlayerSettingsEntity;
        return Success(settings);
      });
      return SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults,
      );
    },
    seed: () => const SettingsState(
      settings: PlayerSettingsEntity.defaults,
      isLoading: false,
    ),
    act: (bloc) => bloc.add(const SettingsThemeChanged(.dark)),
    expect: () => [
      isA<SettingsState>().having(
        (s) => s.settings.themePreference,
        'theme',
        ThemePreference.dark,
      ),
    ],
  );

  blocTest<SettingsBloc, SettingsState>(
    'updates library grouping mode',
    build: () {
      when(() => repository.updateSettings(any())).thenAnswer((
        invocation,
      ) async {
        final settings =
            invocation.positionalArguments.first as PlayerSettingsEntity;
        return Success(settings);
      });
      return SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults,
      );
    },
    seed: () => const SettingsState(
      settings: PlayerSettingsEntity.defaults,
      isLoading: false,
    ),
    act: (bloc) => bloc.add(
      const SettingsLibraryGroupingChanged(LibraryGroupingMode.albumArtist),
    ),
    expect: () => [
      isA<SettingsState>().having(
        (s) => s.settings.libraryGrouping,
        'libraryGrouping',
        LibraryGroupingMode.albumArtist,
      ),
    ],
  );

  blocTest<SettingsBloc, SettingsState>(
    'updates color scheme and syncs surfaces',
    build: () {
      when(() => repository.updateSettings(any())).thenAnswer((
        invocation,
      ) async {
        final settings =
            invocation.positionalArguments.first as PlayerSettingsEntity;
        return Success(settings);
      });
      return SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults,
      );
    },
    seed: () => const SettingsState(
      settings: PlayerSettingsEntity.defaults,
      isLoading: false,
    ),
    act: (bloc) => bloc.add(const SettingsThemeSchemeChanged(.dracula)),
    expect: () => [
      isA<SettingsState>().having(
        (s) => s.settings.themeScheme,
        'scheme',
        AppThemeScheme.dracula,
      ),
    ],
    verify: (_) {
      verify(() => themeSync.apply(AppThemePalette.of(.dracula))).called(1);
    },
  );

  blocTest<SettingsBloc, SettingsState>(
    'updates crashlytics opt-in status',
    build: () {
      when(() => repository.updateSettings(any())).thenAnswer((
        invocation,
      ) async {
        final settings =
            invocation.positionalArguments.first as PlayerSettingsEntity;
        return Success(settings);
      });
      return SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults,
      );
    },
    seed: () => const SettingsState(
      settings: PlayerSettingsEntity.defaults,
      isLoading: false,
    ),
    act: (bloc) => bloc.add(const SettingsCrashlyticsOptInChanged(true)),
    expect: () => [
      isA<SettingsState>()
          .having(
            (s) => s.settings.crashlyticsEnabled,
            'crashlyticsEnabled',
            true,
          )
          .having(
            (s) => s.settings.crashlyticsPrompted,
            'crashlyticsPrompted',
            true,
          ),
    ],
    verify: (_) {
      verify(() => crashlyticsService.setCollectionEnabled(true)).called(1);
    },
  );

  blocTest<SettingsBloc, SettingsState>(
    'updates auto-offload duration',
    build: () {
      when(() => repository.updateSettings(any())).thenAnswer((
        invocation,
      ) async {
        final settings =
            invocation.positionalArguments.first as PlayerSettingsEntity;
        return Success(settings);
      });
      return SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults,
      );
    },
    seed: () => const SettingsState(
      settings: PlayerSettingsEntity.defaults,
      isLoading: false,
    ),
    act: (bloc) => bloc.add(
      const SettingsAutoOffloadDurationChanged(AutoOffloadDuration.sixMonths),
    ),
    expect: () => [
      isA<SettingsState>().having(
        (s) => s.settings.autoOffloadDuration,
        'autoOffloadDuration',
        AutoOffloadDuration.sixMonths,
      ),
    ],
  );

  blocTest<SettingsBloc, SettingsState>(
    'updates download over Wi-Fi only',
    build: () {
      when(() => repository.updateSettings(any())).thenAnswer((
        invocation,
      ) async {
        final settings =
            invocation.positionalArguments.first as PlayerSettingsEntity;
        return Success(settings);
      });
      return SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults,
      );
    },
    seed: () => const SettingsState(
      settings: PlayerSettingsEntity.defaults,
      isLoading: false,
    ),
    act: (bloc) => bloc.add(const SettingsDownloadOverWifiOnlyChanged(true)),
    expect: () => [
      isA<SettingsState>().having(
        (s) => s.settings.downloadOverWifiOnly,
        'downloadOverWifiOnly',
        true,
      ),
    ],
  );

  blocTest<SettingsBloc, SettingsState>(
    'updates normalize volume setting',
    build: () {
      when(() => repository.updateSettings(any())).thenAnswer((
        invocation,
      ) async {
        final settings =
            invocation.positionalArguments.first as PlayerSettingsEntity;
        return Success(settings);
      });
      return SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults,
      );
    },
    seed: () => const SettingsState(
      settings: PlayerSettingsEntity.defaults,
      isLoading: false,
    ),
    act: (bloc) => bloc.add(const SettingsNormalizeVolumeChanged(true)),
    expect: () => [
      isA<SettingsState>().having(
        (s) => s.settings.normalizeVolume,
        'normalizeVolume',
        true,
      ),
    ],
  );

  blocTest<SettingsBloc, SettingsState>(
    'updates loudness normalization level preset',
    build: () {
      when(() => repository.updateSettings(any())).thenAnswer((
        invocation,
      ) async {
        final settings =
            invocation.positionalArguments.first as PlayerSettingsEntity;
        return Success(settings);
      });
      return SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults,
      );
    },
    seed: () => const SettingsState(
      settings: PlayerSettingsEntity.defaults,
      isLoading: false,
    ),
    act: (bloc) => bloc.add(
      const SettingsNormalizationLevelChanged(NormalizationLevel.quiet),
    ),
    expect: () => [
      isA<SettingsState>().having(
        (s) => s.settings.normalizationLevel,
        'normalizationLevel',
        NormalizationLevel.quiet,
      ),
    ],
  );

  blocTest<SettingsBloc, SettingsState>(
    'updates download notifications enabled',
    build: () {
      when(() => repository.updateSettings(any())).thenAnswer((
        invocation,
      ) async {
        final settings =
            invocation.positionalArguments.first as PlayerSettingsEntity;
        return Success(settings);
      });
      return SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults,
      );
    },
    seed: () => const SettingsState(
      settings: PlayerSettingsEntity.defaults,
      isLoading: false,
    ),
    act: (bloc) =>
        bloc.add(const SettingsDownloadNotificationsEnabledChanged(false)),
    expect: () => [
      isA<SettingsState>().having(
        (s) => s.settings.downloadNotificationsEnabled,
        'downloadNotificationsEnabled',
        false,
      ),
    ],
  );

  blocTest<SettingsBloc, SettingsState>(
    'updates download notification style',
    build: () {
      when(() => repository.updateSettings(any())).thenAnswer((
        invocation,
      ) async {
        final settings =
            invocation.positionalArguments.first as PlayerSettingsEntity;
        return Success(settings);
      });
      return SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults,
      );
    },
    seed: () => const SettingsState(
      settings: PlayerSettingsEntity.defaults,
      isLoading: false,
    ),
    act: (bloc) => bloc.add(
      const SettingsDownloadNotificationStyleChanged(
        DownloadNotificationStyle.liveActivities,
      ),
    ),
    expect: () => [
      isA<SettingsState>().having(
        (s) => s.settings.downloadNotificationStyle,
        'downloadNotificationStyle',
        DownloadNotificationStyle.liveActivities,
      ),
    ],
  );

  blocTest<SettingsBloc, SettingsState>(
    'updates screen orientation lock and applies it',
    build: () {
      when(() => repository.updateSettings(any())).thenAnswer((
        invocation,
      ) async {
        final settings =
            invocation.positionalArguments.first as PlayerSettingsEntity;
        return Success(settings);
      });
      return SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults,
        orientationLockService: orientationLockService,
      );
    },
    seed: () => const SettingsState(
      settings: PlayerSettingsEntity.defaults,
      isLoading: false,
    ),
    act: (bloc) => bloc.add(
      const SettingsOrientationLockChanged(OrientationLock.landscape),
    ),
    expect: () => [
      isA<SettingsState>().having(
        (s) => s.settings.orientationLock,
        'orientationLock',
        OrientationLock.landscape,
      ),
    ],
    verify: (_) {
      verify(
        () => orientationLockService.apply(OrientationLock.landscape),
      ).called(1);
    },
  );

  blocTest<SettingsBloc, SettingsState>(
    'applies orientation lock when watched settings change orientationLock',
    build: () {
      when(() => repository.watchSettings()).thenAnswer(
        (_) => Stream.value(
          PlayerSettingsEntity.defaults.copyWith(
            orientationLock: OrientationLock.portrait,
          ),
        ),
      );
      return SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults,
        orientationLockService: orientationLockService,
      );
    },
    act: (bloc) => bloc.add(const SettingsStarted()),
    expect: () => [
      isA<SettingsState>().having(
        (s) => s.settings.orientationLock,
        'orientationLock',
        OrientationLock.portrait,
      ),
    ],
    verify: (_) {
      verify(
        () => orientationLockService.apply(OrientationLock.portrait),
      ).called(1);
    },
  );

  test('rssPreferSkipRewindControls defaults to true', () {
    expect(PlayerSettingsEntity.defaults.rssPreferSkipRewindControls, isTrue);
  });

  blocTest<SettingsBloc, SettingsState>(
    'updates rssPreferSkipRewindControls preference',
    build: () {
      when(() => repository.updateSettings(any())).thenAnswer((
        invocation,
      ) async {
        final settings =
            invocation.positionalArguments.first as PlayerSettingsEntity;
        return Success(settings);
      });
      return SettingsBloc(
        repository,
        themeSync,
        crashlyticsService,
        PlayerSettingsEntity.defaults,
      );
    },
    seed: () => const SettingsState(
      settings: PlayerSettingsEntity.defaults,
      isLoading: false,
    ),
    act: (bloc) =>
        bloc.add(const SettingsRssPreferSkipRewindControlsChanged(false)),
    expect: () => [
      isA<SettingsState>().having(
        (s) => s.settings.rssPreferSkipRewindControls,
        'rssPreferSkipRewindControls',
        false,
      ),
    ],
  );
}
