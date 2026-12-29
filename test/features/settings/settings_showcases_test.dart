// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/appearance_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/downloads_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/library_performance_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/playback_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/privacy_diagnostics_settings_page.dart';
import 'package:ember_audio/features/settings/presentation/pages/rss_feeds_settings_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockSettingsBloc extends Mock implements SettingsBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ShowcaseService showcaseService;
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

    mockSettingsBloc = _MockSettingsBloc();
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
  });

  Widget buildTestWidget(Widget child) {
    return MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<SettingsBloc>.value(
        value: mockSettingsBloc,
        child: child,
      ),
    );
  }

  testWidgets(
    'AppearanceSettingsPage mounts AppShowcaseWrapper and showcases',
    (tester) async {
      await tester.pumpWidget(buildTestWidget(const AppearanceSettingsPage()));
      await tester.pump();

      expect(find.byType(AppShowcaseWrapper), findsOneWidget);
      expect(find.byType(AppShowcase), findsWidgets);
    },
  );

  testWidgets('PlaybackSettingsPage mounts AppShowcaseWrapper and showcases', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget(const PlaybackSettingsPage()));
    await tester.pump();

    expect(find.byType(AppShowcaseWrapper), findsOneWidget);
    expect(find.byType(AppShowcase), findsWidgets);
  });

  testWidgets('DownloadsSettingsPage mounts AppShowcaseWrapper and showcases', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget(const DownloadsSettingsPage()));
    await tester.pump();

    expect(find.byType(AppShowcaseWrapper), findsOneWidget);
    expect(find.byType(AppShowcase), findsWidgets);
  });

  testWidgets('RssFeedsSettingsPage mounts AppShowcaseWrapper and showcases', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget(const RssFeedsSettingsPage()));
    await tester.pump();

    expect(find.byType(AppShowcaseWrapper), findsOneWidget);
    expect(find.byType(AppShowcase), findsWidgets);
  });

  testWidgets(
    'LibraryPerformanceSettingsPage mounts AppShowcaseWrapper and showcases',
    (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const LibraryPerformanceSettingsPage()),
      );
      await tester.pump();

      expect(find.byType(AppShowcaseWrapper), findsOneWidget);
      expect(find.byType(AppShowcase), findsWidgets);
    },
  );

  testWidgets(
    'PrivacyDiagnosticsSettingsPage mounts AppShowcaseWrapper and showcases',
    (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const PrivacyDiagnosticsSettingsPage()),
      );
      await tester.pump();

      expect(find.byType(AppShowcaseWrapper), findsOneWidget);
      expect(find.byType(AppShowcase), findsWidgets);
    },
  );
}
