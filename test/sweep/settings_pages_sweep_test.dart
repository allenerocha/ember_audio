// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/features/scrobbling/data/services/scrobble_credential_store.dart';
import 'package:ember_audio/features/scrobbling/data/services/scrobble_service.dart';
import 'package:ember_audio/features/scrobbling/domain/entities/scrobble_credential.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/appearance_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/library_performance_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/playback_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/scrobbling_settings_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locale_sweep/locale_sweep.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockSettingsBloc extends Mock implements SettingsBloc {}

class MockScrobbleCredentialStore extends Mock
    implements ScrobbleCredentialStore {}

class MockScrobbleService extends Mock implements ScrobbleService {}

class MockArtworkThumbnailService extends Mock
    implements ArtworkThumbnailService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockSettingsBloc defaultPlaybackSettingsBloc;
  late MockSettingsBloc normalizedPlaybackSettingsBloc;
  late MockSettingsBloc scrobblingSettingsBloc;
  late MockSettingsBloc libraryPerformanceSettingsBloc;
  late MockScrobbleCredentialStore mockCredentialStoreDisconnected;
  late MockScrobbleCredentialStore mockCredentialStoreConnected;
  late MockScrobbleService mockScrobbleService;
  late MockArtworkThumbnailService mockThumbnailService;

  setUpAll(() async {
    registerFallbackValue(PlayerSettingsEntity.defaults);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final showcase = ShowcaseService();
    showcase.setPreferencesForTesting(prefs);
    await showcase.markSeen(AppShowcaseKeys.appearanceSettings);
    await showcase.markSeen(AppShowcaseKeys.libraryPerformanceSettings);
    await showcase.markSeen(AppShowcaseKeys.playbackSettings);
    await showcase.markSeen(AppShowcaseKeys.scrobblingSettings);
    await showcase.markSeen(AppShowcaseKeys.miniPlayer);

    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    getIt.registerSingleton<ShowcaseService>(showcase);
  });

  setUp(() {
    defaultPlaybackSettingsBloc = MockSettingsBloc();
    when(
      () => defaultPlaybackSettingsBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => defaultPlaybackSettingsBloc.state).thenReturn(
      SettingsState(
        settings: PlayerSettingsEntity.defaults.copyWith(
          normalizeVolume: false,
        ),
        isLoading: false,
      ),
    );

    normalizedPlaybackSettingsBloc = MockSettingsBloc();
    when(
      () => normalizedPlaybackSettingsBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => normalizedPlaybackSettingsBloc.state).thenReturn(
      SettingsState(
        settings: PlayerSettingsEntity.defaults.copyWith(
          normalizeVolume: true,
          normalizationLevel: NormalizationLevel.loud,
          offlineOnlyWhenNoWifi: true,
          offlineOnlyDuration: OfflineOnlyDuration.untilTurnedOff,
        ),
        isLoading: false,
      ),
    );

    scrobblingSettingsBloc = MockSettingsBloc();
    when(
      () => scrobblingSettingsBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => scrobblingSettingsBloc.state).thenReturn(
      SettingsState(
        settings: PlayerSettingsEntity.defaults.copyWith(
          lastFmEnabled: true,
          listenBrainzEnabled: true,
        ),
        isLoading: false,
      ),
    );

    libraryPerformanceSettingsBloc = MockSettingsBloc();
    when(
      () => libraryPerformanceSettingsBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => libraryPerformanceSettingsBloc.state).thenReturn(
      const SettingsState(
        settings: PlayerSettingsEntity.defaults,
        isLoading: false,
      ),
    );
    mockThumbnailService = MockArtworkThumbnailService();

    mockCredentialStoreDisconnected = MockScrobbleCredentialStore();
    when(
      () => mockCredentialStoreDisconnected.getLastFmCredential(),
    ).thenAnswer((_) async => null);
    when(
      () => mockCredentialStoreDisconnected.getListenBrainzCredential(),
    ).thenAnswer((_) async => null);

    mockCredentialStoreConnected = MockScrobbleCredentialStore();
    when(() => mockCredentialStoreConnected.getLastFmCredential()).thenAnswer(
      (_) async => const LastFmCredential(
        username: 'scrobbler_user',
        sessionKey: 'key12345',
      ),
    );
    when(
      () => mockCredentialStoreConnected.getListenBrainzCredential(),
    ).thenAnswer(
      (_) async => const ListenBrainzCredential(
        username: 'listenbrainz_user',
        token: 'token12345',
      ),
    );

    mockScrobbleService = MockScrobbleService();
    when(
      () => mockScrobbleService.watchPendingCount(),
    ).thenAnswer((_) => Stream.value(3));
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

  group('AppearanceSettingsPage', () {
    sweepTest(
      'appearance_settings_page',
      builder: () => BlocProvider<SettingsBloc>.value(
        value: libraryPerformanceSettingsBloc,
        child: wrapInOverlay(const AppearanceSettingsPage()),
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

  group('PlaybackSettingsPage', () {
    sweepTest(
      'playback_settings_page_default',
      builder: () => BlocProvider<SettingsBloc>.value(
        value: defaultPlaybackSettingsBloc,
        child: wrapInOverlay(const PlaybackSettingsPage()),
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

    sweepTest(
      'playback_settings_page_normalized',
      builder: () => BlocProvider<SettingsBloc>.value(
        value: normalizedPlaybackSettingsBloc,
        child: wrapInOverlay(const PlaybackSettingsPage()),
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

  group('ScrobblingSettingsPage', () {
    setUp(() {
      if (getIt.isRegistered<ScrobbleService>()) {
        getIt.unregister<ScrobbleService>();
      }
      getIt.registerLazySingleton<ScrobbleService>(() => mockScrobbleService);
    });

    tearDown(() {
      if (getIt.isRegistered<ScrobbleService>()) {
        getIt.unregister<ScrobbleService>();
      }
      if (getIt.isRegistered<ScrobbleCredentialStore>()) {
        getIt.unregister<ScrobbleCredentialStore>();
      }
    });

    sweepTest(
      'scrobbling_settings_page_disconnected',
      builder: () {
        if (getIt.isRegistered<ScrobbleCredentialStore>()) {
          getIt.unregister<ScrobbleCredentialStore>();
        }
        getIt.registerLazySingleton<ScrobbleCredentialStore>(
          () => mockCredentialStoreDisconnected,
        );

        return BlocProvider<SettingsBloc>.value(
          value: scrobblingSettingsBloc,
          child: wrapInOverlay(const ScrobblingSettingsPage()),
        );
      },
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      locales: ['en', 'de', 'es', 'fr', 'ja', 'ko', 'ru', 'zh'],
      textScales: [1.0, 1.5, 2.0],
      viewports: [ViewportPreset.phone, ViewportPreset.tablet],
      darkMode: true,
      compareScreenshots: false,
      captureScreenshots: false,
      arbDir: 'lib/l10n',
    );

    sweepTest(
      'scrobbling_settings_page_connected',
      builder: () {
        if (getIt.isRegistered<ScrobbleCredentialStore>()) {
          getIt.unregister<ScrobbleCredentialStore>();
        }
        getIt.registerLazySingleton<ScrobbleCredentialStore>(
          () => mockCredentialStoreConnected,
        );

        return BlocProvider<SettingsBloc>.value(
          value: scrobblingSettingsBloc,
          child: wrapInOverlay(const ScrobblingSettingsPage()),
        );
      },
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

  group('LibraryPerformanceSettingsPage', () {
    setUp(() {
      if (getIt.isRegistered<ArtworkThumbnailService>()) {
        getIt.unregister<ArtworkThumbnailService>();
      }
      getIt.registerLazySingleton<ArtworkThumbnailService>(
        () => mockThumbnailService,
      );
    });

    tearDown(() {
      if (getIt.isRegistered<ArtworkThumbnailService>()) {
        getIt.unregister<ArtworkThumbnailService>();
      }
    });

    sweepTest(
      'library_performance_settings_page',
      builder: () => BlocProvider<SettingsBloc>.value(
        value: libraryPerformanceSettingsBloc,
        child: wrapInOverlay(const LibraryPerformanceSettingsPage()),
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
