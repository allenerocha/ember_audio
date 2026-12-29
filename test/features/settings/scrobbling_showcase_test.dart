// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/features/scrobbling/data/services/scrobble_credential_store.dart';
import 'package:ember_audio/features/scrobbling/data/services/scrobble_service.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/scrobbling_settings_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockScrobbleCredentialStore extends Mock
    implements ScrobbleCredentialStore {}

class _MockScrobbleService extends Mock implements ScrobbleService {}

class _MockSettingsBloc extends Mock implements SettingsBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ShowcaseService showcaseService;
  late _MockScrobbleCredentialStore mockCredentialStore;
  late _MockScrobbleService mockScrobbleService;
  late _MockSettingsBloc mockSettingsBloc;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    showcaseService = ShowcaseService();
    showcaseService.setPreferencesForTesting(prefs);

    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    getIt.registerSingleton<ShowcaseService>(showcaseService);

    mockCredentialStore = _MockScrobbleCredentialStore();
    mockScrobbleService = _MockScrobbleService();
    mockSettingsBloc = _MockSettingsBloc();

    if (getIt.isRegistered<ScrobbleCredentialStore>()) {
      getIt.unregister<ScrobbleCredentialStore>();
    }
    getIt.registerSingleton<ScrobbleCredentialStore>(mockCredentialStore);

    if (getIt.isRegistered<ScrobbleService>()) {
      getIt.unregister<ScrobbleService>();
    }
    getIt.registerSingleton<ScrobbleService>(mockScrobbleService);

    when(
      () => mockCredentialStore.getLastFmCredential(),
    ).thenAnswer((_) async => null);
    when(
      () => mockCredentialStore.getListenBrainzCredential(),
    ).thenAnswer((_) async => null);
    when(
      () => mockScrobbleService.watchPendingCount(),
    ).thenAnswer((_) => Stream.value(0));
    when(() => mockSettingsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockSettingsBloc.state).thenReturn(
      const SettingsState(
        settings: PlayerSettingsEntity.defaults,
        isLoading: false,
      ),
    );
  });

  tearDown(() {
    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    if (getIt.isRegistered<ScrobbleCredentialStore>()) {
      getIt.unregister<ScrobbleCredentialStore>();
    }
    if (getIt.isRegistered<ScrobbleService>()) {
      getIt.unregister<ScrobbleService>();
    }
  });

  testWidgets(
    'ScrobblingSettingsPage renders AppShowcaseWrapper and AppShowcase targets',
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
          home: BlocProvider<SettingsBloc>.value(
            value: mockSettingsBloc,
            child: const ScrobblingSettingsPage(),
          ),
        ),
      );

      await tester.pump();
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(AppShowcaseWrapper), findsOneWidget);
      expect(find.byType(AppShowcase), findsWidgets);
    },
  );
}
