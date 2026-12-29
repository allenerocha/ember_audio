// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/pages/trash_page.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/library_performance_settings_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockSettingsBloc extends Mock implements SettingsBloc {}

Track _makeTrashedTrack({
  required String id,
  required String title,
  required String artist,
  String album = 'Test Album',
  required DateTime deleteAt,
}) {
  return Track(
    id: id,
    path: '/mock/$id.mp3',
    title: title,
    artist: artist,
    album: album,
    durationMs: 200000,
    format: 'mp3',
    source: TrackSource.local,
    createdAt: DateTime.now(),
    deleteAt: deleteAt,
  );
}

void main() {
  late MockLibraryRepository libraryRepository;
  late StreamController<List<Track>> trashedTracksController;

  setUp(() {
    libraryRepository = MockLibraryRepository();
    trashedTracksController = StreamController<List<Track>>.broadcast();

    when(
      () => libraryRepository.watchTrashedTracks(),
    ).thenAnswer((_) => trashedTracksController.stream);
    when(
      () => libraryRepository.restoreTracks(any()),
    ).thenAnswer((_) async => const Success(null));
    when(
      () => libraryRepository.deleteTracks(any()),
    ).thenAnswer((_) async => const Success(null));

    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
    getIt.registerSingleton<LibraryRepository>(libraryRepository);
  });

  tearDown(() async {
    await trashedTracksController.close();
    if (getIt.isRegistered<LibraryRepository>()) {
      getIt.unregister<LibraryRepository>();
    }
  });

  Widget createWidgetUnderTest(Widget child) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider(
        create: (_) => LibraryBloc(libraryRepository),
        child: child,
      ),
    );
  }

  testWidgets('renders empty state when trash has no tracks', (tester) async {
    await tester.pumpWidget(createWidgetUnderTest(const TrashPage()));
    trashedTracksController.add([]);
    await tester.pumpAndSettle();

    expect(find.text('View Trash'), findsOneWidget);
    expect(find.text('Trash is Empty'), findsOneWidget);
    expect(
      find.text(
        'Tracks marked for trash will appear here for 7 days before permanent deletion',
      ),
      findsOneWidget,
    );
  });

  testWidgets('renders trashed tracks with title, artist, and remaining time', (
    tester,
  ) async {
    final track = _makeTrashedTrack(
      id: 't1',
      title: 'Trashed Song',
      artist: 'Trashed Artist',
      deleteAt: DateTime.now().add(const Duration(days: 6, hours: 2)),
    );

    await tester.pumpWidget(createWidgetUnderTest(const TrashPage()));
    trashedTracksController.add([track]);
    await tester.pumpAndSettle();

    expect(find.text('Trashed Song'), findsOneWidget);
    expect(find.text('Trashed Artist · Test Album'), findsOneWidget);
    expect(find.text('6 days remaining'), findsOneWidget);
  });

  testWidgets('tapping track enters selection mode and restores track', (
    tester,
  ) async {
    final track = _makeTrashedTrack(
      id: 't1',
      title: 'Trashed Song',
      artist: 'Trashed Artist',
      deleteAt: DateTime.now().add(const Duration(days: 5)),
    );

    await tester.pumpWidget(createWidgetUnderTest(const TrashPage()));
    trashedTracksController.add([track]);
    await tester.pumpAndSettle();

    // Tap track tile to select it
    await tester.tap(find.text('Trashed Song'));
    await tester.pumpAndSettle();

    expect(find.text('1 selected'), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);

    // Tap Restore button
    await tester.tap(find.byIcon(Icons.restore_from_trash).first);
    await tester.pumpAndSettle();

    verify(() => libraryRepository.restoreTracks(['t1'])).called(1);
    expect(find.text('Restored 1 track'), findsOneWidget);
  });

  testWidgets('LibraryPerformanceSettingsPage contains View Trash option', (
    tester,
  ) async {
    final mockSettingsBloc = MockSettingsBloc();
    when(
      () => mockSettingsBloc.state,
    ).thenReturn(const SettingsState(settings: PlayerSettingsEntity.defaults));
    when(() => mockSettingsBloc.stream).thenAnswer(
      (_) => Stream.value(
        const SettingsState(settings: PlayerSettingsEntity.defaults),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<SettingsBloc>.value(
          value: mockSettingsBloc,
          child: const LibraryPerformanceSettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('View Trash'), findsOneWidget);
    expect(
      find.text('View and manage tracks marked for deletion'),
      findsOneWidget,
    );
  });
}
