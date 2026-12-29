// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/library_performance_settings_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSettingsBloc extends Mock implements SettingsBloc {}

class _MockArtworkThumbnailService extends Mock
    implements ArtworkThumbnailService {}

void main() {
  late _MockSettingsBloc settingsBloc;
  late _MockArtworkThumbnailService thumbnailService;

  setUpAll(() {
    registerFallbackValue(
      const SettingsLibraryGroupingChanged(LibraryGroupingMode.albumArtist),
    );
  });

  setUp(() {
    settingsBloc = _MockSettingsBloc();
    thumbnailService = _MockArtworkThumbnailService();

    when(() => settingsBloc.stream).thenAnswer((_) => const Stream.empty());

    if (getIt.isRegistered<ArtworkThumbnailService>()) {
      getIt.unregister<ArtworkThumbnailService>();
    }
    getIt.registerSingleton<ArtworkThumbnailService>(thumbnailService);
  });

  tearDown(() {
    if (getIt.isRegistered<ArtworkThumbnailService>()) {
      getIt.unregister<ArtworkThumbnailService>();
    }
  });

  Widget createSubject(PlayerSettingsEntity settings) {
    when(
      () => settingsBloc.state,
    ).thenReturn(SettingsState(settings: settings, isLoading: false));

    return MaterialApp(
      theme: AppTheme.light(.ember),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<SettingsBloc>.value(
        value: settingsBloc,
        child: const LibraryPerformanceSettingsPage(),
      ),
    );
  }

  testWidgets('renders Library Grouping option with current setting', (
    tester,
  ) async {
    await tester.pumpWidget(createSubject(PlayerSettingsEntity.defaults));
    await tester.pumpAndSettle();

    expect(find.text('Library Grouping'), findsOneWidget);
    expect(
      find.text('Group artists in the library by track artist or album artist'),
      findsOneWidget,
    );
    expect(find.text('Artist'), findsOneWidget);
  });

  testWidgets(
    'changing library grouping dispatches SettingsLibraryGroupingChanged',
    (tester) async {
      await tester.pumpWidget(createSubject(PlayerSettingsEntity.defaults));
      await tester.pumpAndSettle();

      // Tap the dropdown to open it
      await tester.tap(find.text('Artist'));
      await tester.pumpAndSettle();

      // Tap Album Artist from the menu
      await tester.tap(find.text('Album Artist').last);
      await tester.pumpAndSettle();

      verify(
        () => settingsBloc.add(
          const SettingsLibraryGroupingChanged(LibraryGroupingMode.albumArtist),
        ),
      ).called(1);
    },
  );

  testWidgets(
    'changing library grouping to album dispatches SettingsLibraryGroupingChanged',
    (tester) async {
      await tester.pumpWidget(createSubject(PlayerSettingsEntity.defaults));
      await tester.pumpAndSettle();

      // Tap the dropdown to open it
      await tester.tap(find.text('Artist'));
      await tester.pumpAndSettle();

      // Tap Album from the menu
      await tester.tap(find.text('Album').last);
      await tester.pumpAndSettle();

      verify(
        () => settingsBloc.add(
          const SettingsLibraryGroupingChanged(LibraryGroupingMode.album),
        ),
      ).called(1);
    },
  );
}
