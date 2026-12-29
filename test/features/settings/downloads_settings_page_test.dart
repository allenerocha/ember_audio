// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/downloads_settings_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSettingsBloc extends Mock implements SettingsBloc {}

class _MockRemoteBloc extends Mock implements RemoteBloc {}

void main() {
  late _MockSettingsBloc settingsBloc;
  late _MockRemoteBloc remoteBloc;

  setUpAll(() {
    registerFallbackValue(
      const SettingsDownloadNotificationsEnabledChanged(true),
    );
    registerFallbackValue(
      const SettingsDownloadNotificationStyleChanged(
        DownloadNotificationStyle.liveActivities,
      ),
    );
    registerFallbackValue(
      const SettingsDownloadStorageLimitChanged(DownloadStorageLimit.fiveGb),
    );
  });

  setUp(() {
    settingsBloc = _MockSettingsBloc();
    remoteBloc = _MockRemoteBloc();

    when(() => settingsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => remoteBloc.stream).thenAnswer((_) => const Stream.empty());
  });

  Widget createSubject(PlayerSettingsEntity settings) {
    when(
      () => settingsBloc.state,
    ).thenReturn(SettingsState(settings: settings, isLoading: false));

    return MaterialApp(
      theme: AppTheme.light(.ember),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MultiBlocProvider(
        providers: [
          BlocProvider<SettingsBloc>.value(value: settingsBloc),
          BlocProvider<RemoteBloc>.value(value: remoteBloc),
        ],
        child: const DownloadsSettingsPage(),
      ),
    );
  }

  testWidgets(
    'renders Download Notifications enabled by default and shows style option',
    (tester) async {
      await tester.pumpWidget(createSubject(PlayerSettingsEntity.defaults));
      await tester.pumpAndSettle();

      expect(find.text('Download Notifications'), findsOneWidget);
      expect(find.text('Download Progress Display'), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);

      final switchTileFinder = find.widgetWithText(
        SwitchListTile,
        'Download Notifications',
      );
      expect(switchTileFinder, findsOneWidget);
      final switchTile = tester.widget<SwitchListTile>(switchTileFinder);
      expect(switchTile.value, isTrue);
    },
  );

  testWidgets(
    'toggling Download Notifications dispatches SettingsDownloadNotificationsEnabledChanged',
    (tester) async {
      await tester.pumpWidget(createSubject(PlayerSettingsEntity.defaults));
      await tester.pumpAndSettle();

      final switchFinder = find.descendant(
        of: find.widgetWithText(SwitchListTile, 'Download Notifications'),
        matching: find.byType(Switch),
      );
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      verify(
        () => settingsBloc.add(
          const SettingsDownloadNotificationsEnabledChanged(false),
        ),
      ).called(1);
    },
  );

  testWidgets(
    'changing style option dispatches SettingsDownloadNotificationStyleChanged',
    (tester) async {
      await tester.pumpWidget(createSubject(PlayerSettingsEntity.defaults));
      await tester.pumpAndSettle();

      final dropdownFinder = find.byWidgetPredicate(
        (widget) =>
            widget is DropdownButton<DownloadNotificationStyle> &&
            widget.value == DownloadNotificationStyle.notifications,
      );
      expect(dropdownFinder, findsOneWidget);

      await tester.tap(dropdownFinder);
      await tester.pumpAndSettle();

      final liveActivitiesItem = find.text('Live Activities').last;
      await tester.tap(liveActivitiesItem);
      await tester.pumpAndSettle();

      verify(
        () => settingsBloc.add(
          const SettingsDownloadNotificationStyleChanged(
            DownloadNotificationStyle.liveActivities,
          ),
        ),
      ).called(1);
    },
  );

  testWidgets('hides style option when Download Notifications is disabled', (
    tester,
  ) async {
    final disabledSettings = PlayerSettingsEntity.defaults.copyWith(
      downloadNotificationsEnabled: false,
    );

    await tester.pumpWidget(createSubject(disabledSettings));
    await tester.pumpAndSettle();

    expect(find.text('Download Notifications'), findsOneWidget);
    expect(find.text('Download Progress Display'), findsNothing);
  });

  testWidgets(
    'renders Download Storage Limit defaulting to Unlimited and dispatches change',
    (tester) async {
      await tester.pumpWidget(createSubject(PlayerSettingsEntity.defaults));
      await tester.pumpAndSettle();

      expect(find.text('Download Storage Limit'), findsOneWidget);
      expect(find.text('Unlimited'), findsOneWidget);

      final dropdownFinder = find.byWidgetPredicate(
        (widget) =>
            widget is DropdownButton<DownloadStorageLimit> &&
            widget.value == DownloadStorageLimit.unlimited,
      );
      expect(dropdownFinder, findsOneWidget);

      await tester.tap(dropdownFinder);
      await tester.pumpAndSettle();

      await tester.tap(find.text('5 GB').last);
      await tester.pumpAndSettle();

      verify(
        () => settingsBloc.add(
          const SettingsDownloadStorageLimitChanged(
            DownloadStorageLimit.fiveGb,
          ),
        ),
      ).called(1);
    },
  );
}
