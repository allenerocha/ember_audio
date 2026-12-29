// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/rss_feeds_settings_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockSettingsBloc extends Mock implements SettingsBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockSettingsBloc mockSettingsBloc;

  setUpAll(() {
    registerFallbackValue(
      const SettingsRssPreferSkipRewindControlsChanged(true),
    );
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final showcaseService = ShowcaseService();
    showcaseService.setPreferencesForTesting(prefs);
    await showcaseService.markSeen(AppShowcaseKeys.rssFeedsSettings);

    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
    getIt.registerSingleton<ShowcaseService>(showcaseService);

    mockSettingsBloc = _MockSettingsBloc();
    when(() => mockSettingsBloc.stream).thenAnswer((_) => const Stream.empty());
  });

  tearDown(() {
    if (getIt.isRegistered<ShowcaseService>()) {
      getIt.unregister<ShowcaseService>();
    }
  });

  Widget buildTestWidget() {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<SettingsBloc>.value(
        value: mockSettingsBloc,
        child: const RssFeedsSettingsPage(),
      ),
    );
  }

  testWidgets(
    'prefer 10-second skip & rewind option is checked and interactive by default',
    (tester) async {
      when(() => mockSettingsBloc.state).thenReturn(
        const SettingsState(
          settings: PlayerSettingsEntity.defaults,
          isLoading: false,
        ),
      );

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final tileFinder = find.widgetWithText(
        CheckboxListTile,
        'Prefer 10-second skip & rewind controls',
      );
      expect(tileFinder, findsOneWidget);

      final tile = tester.widget<CheckboxListTile>(tileFinder);
      expect(tile.value, isTrue);
      expect(tile.onChanged, isNotNull);

      await tester.tap(tileFinder);
      await tester.pump();

      verify(
        () => mockSettingsBloc.add(
          const SettingsRssPreferSkipRewindControlsChanged(false),
        ),
      ).called(1);
    },
  );

  testWidgets('tapping unchecked prefer skip & rewind option enables it', (
    tester,
  ) async {
    when(() => mockSettingsBloc.state).thenReturn(
      SettingsState(
        settings: PlayerSettingsEntity.defaults.copyWith(
          rssPreferSkipRewindControls: false,
        ),
        isLoading: false,
      ),
    );

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    final tileFinder = find.widgetWithText(
      CheckboxListTile,
      'Prefer 10-second skip & rewind controls',
    );
    final tile = tester.widget<CheckboxListTile>(tileFinder);
    expect(tile.value, isFalse);

    await tester.tap(tileFinder);
    await tester.pump();

    verify(
      () => mockSettingsBloc.add(
        const SettingsRssPreferSkipRewindControlsChanged(true),
      ),
    ).called(1);
  });
}
