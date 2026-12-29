// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/remote/presentation/pages/remote_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemoteBloc extends Mock implements RemoteBloc {}

class _MockPlayerBloc extends Mock implements PlayerBloc {}

void main() {
  late _MockRemoteBloc remoteBloc;
  late _MockPlayerBloc playerBloc;

  setUpAll(() {
    registerFallbackValue(const RemoteClearCompletedDownloadsRequested());
  });

  setUp(() {
    remoteBloc = _MockRemoteBloc();
    playerBloc = _MockPlayerBloc();

    when(() => remoteBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => playerBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => playerBloc.state).thenReturn(const PlayerViewState());
  });

  Widget createSubject(RemoteState state) {
    when(() => remoteBloc.state).thenReturn(state);

    return MaterialApp(
      theme: AppTheme.light(.ember),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MultiBlocProvider(
        providers: [
          BlocProvider<RemoteBloc>.value(value: remoteBloc),
          BlocProvider<PlayerBloc>.value(value: playerBloc),
        ],
        child: const RemotePage(),
      ),
    );
  }

  DownloadJob makeJob(String id, DownloadStatus status) {
    final now = DateTime(2026);
    return DownloadJob(
      id: id,
      serverId: 'srv-1',
      remotePath: '/music/$id.flac',
      localPath: '/local/$id.flac',
      status: status,
      progress: status == .completed ? 1.0 : 0.5,
      retryCount: 0,
      createdAt: now,
      updatedAt: now,
    );
  }

  testWidgets(
    'hides clear completed downloads close icon when no completed jobs exist',
    (tester) async {
      await tester.pumpWidget(
        createSubject(
          RemoteState(isLoading: false, jobs: [makeJob('j1', .running)]),
        ),
      );
      await tester.pump();

      final downloadsHeader = find.ancestor(
        of: find.text('Downloads'),
        matching: find.byType(Row),
      );
      expect(downloadsHeader, findsOneWidget);
      expect(
        find.descendant(
          of: downloadsHeader,
          matching: find.byIcon(Icons.close),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'shows close icon across from Downloads and dispatches RemoteClearCompletedDownloadsRequested when tapped',
    (tester) async {
      await tester.pumpWidget(
        createSubject(
          RemoteState(
            isLoading: false,
            jobs: [makeJob('j1', .completed), makeJob('j2', .completed)],
          ),
        ),
      );
      await tester.pump();

      final downloadsHeader = find.ancestor(
        of: find.text('Downloads'),
        matching: find.byType(Row),
      );
      expect(downloadsHeader, findsOneWidget);

      final closeButton = find.descendant(
        of: downloadsHeader,
        matching: find.byIcon(Icons.close),
      );
      expect(closeButton, findsOneWidget);

      await tester.tap(closeButton);
      await tester.pump();

      verify(
        () => remoteBloc.add(const RemoteClearCompletedDownloadsRequested()),
      ).called(1);
    },
  );
}
