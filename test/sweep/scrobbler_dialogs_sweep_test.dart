// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/features/scrobbling/data/services/lastfm_client.dart';
import 'package:ember_audio/features/scrobbling/data/services/listenbrainz_client.dart';
import 'package:ember_audio/features/scrobbling/data/services/scrobble_credential_store.dart';
import 'package:ember_audio/features/settings/presentation/widgets/last_fm_login_dialog.dart';
import 'package:ember_audio/features/settings/presentation/widgets/listen_brainz_token_dialog.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locale_sweep/locale_sweep.dart';
import 'package:mocktail/mocktail.dart';

class MockLastFmClient extends Mock implements LastFmClient {}

class MockListenBrainzClient extends Mock implements ListenBrainzClient {}

class MockScrobbleCredentialStore extends Mock
    implements ScrobbleCredentialStore {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockLastFmClient mockLastFm;
  late MockListenBrainzClient mockListenBrainz;
  late MockScrobbleCredentialStore mockCredentialStore;

  setUp(() {
    mockLastFm = MockLastFmClient();
    mockListenBrainz = MockListenBrainzClient();
    mockCredentialStore = MockScrobbleCredentialStore();

    if (!getIt.isRegistered<LastFmClient>()) {
      getIt.registerLazySingleton<LastFmClient>(() => mockLastFm);
    }
    if (!getIt.isRegistered<ListenBrainzClient>()) {
      getIt.registerLazySingleton<ListenBrainzClient>(() => mockListenBrainz);
    }
    if (!getIt.isRegistered<ScrobbleCredentialStore>()) {
      getIt.registerLazySingleton<ScrobbleCredentialStore>(
        () => mockCredentialStore,
      );
    }
  });

  tearDown(() {
    if (getIt.isRegistered<LastFmClient>()) {
      getIt.unregister<LastFmClient>();
    }
    if (getIt.isRegistered<ListenBrainzClient>()) {
      getIt.unregister<ListenBrainzClient>();
    }
    if (getIt.isRegistered<ScrobbleCredentialStore>()) {
      getIt.unregister<ScrobbleCredentialStore>();
    }
  });

  Widget wrapInOverlay(Widget child) {
    return Overlay(
      initialEntries: [
        OverlayEntry(
          builder: (context) => Material(child: Center(child: child)),
        ),
      ],
    );
  }

  sweepTest(
    'last_fm_login_dialog',
    builder: () => wrapInOverlay(
      LastFmLoginDialog(
        client: mockLastFm,
        credentialStore: mockCredentialStore,
      ),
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
    'listen_brainz_token_dialog',
    builder: () => wrapInOverlay(
      ListenBrainzTokenDialog(
        client: mockListenBrainz,
        credentialStore: mockCredentialStore,
      ),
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
}
