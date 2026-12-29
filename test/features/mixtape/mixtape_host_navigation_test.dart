// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/presentation/shell/app_shell.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_session.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/mixtape/presentation/pages/mixtape_host_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockMixtapeBloc extends MockBloc<MixtapeEvent, MixtapeState>
    implements MixtapeBloc {}

void main() {
  late MockMixtapeBloc mockMixtapeBloc;

  setUp(() {
    mockMixtapeBloc = MockMixtapeBloc();
  });

  testWidgets(
    'TabNavigator protects root route from being popped by rogue pop calls',
    (tester) async {
      final navKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TabNavigator(
              navigatorKey: navKey,
              child: const Text('Root Library Screen'),
            ),
          ),
        ),
      );

      expect(find.text('Root Library Screen'), findsOneWidget);

      // Attempt to pop the root route imperatively
      navKey.currentState!.pop();
      await tester.pumpAndSettle();

      // Root screen must still be visible and not popped to black
      expect(find.text('Root Library Screen'), findsOneWidget);
    },
  );

  testWidgets(
    'Ending MixtapeHostPage pops host page exactly once without popping underlying screen',
    (tester) async {
      final hostParticipant = MixtapeParticipant(
        id: 'host_id',
        nickname: 'Host',
        avatarColor: 0xFF2196F3,
        isHost: true,
      );

      final hostingSession = MixtapeSession(
        sessionId: 'session_123',
        roomPin: '1234',
        hostIp: '192.168.1.100',
        port: 8080,
        hostSecret: 'host_secret',
        hostParticipant: hostParticipant,
        participants: [hostParticipant],
      );

      final hostingState = MixtapeState(
        session: hostingSession,
        isConnecting: false,
      );

      final stoppedState = const MixtapeState(
        session: null,
        isConnecting: false,
      );

      final stateController = StreamController<MixtapeState>.broadcast();
      when(() => mockMixtapeBloc.state).thenReturn(hostingState);
      whenListen(
        mockMixtapeBloc,
        stateController.stream,
        initialState: hostingState,
      );

      final navKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        BlocProvider<MixtapeBloc>.value(
          value: mockMixtapeBloc,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: TabNavigator(
                navigatorKey: navKey,
                child: const Scaffold(
                  body: Center(child: Text('Underlying Library Screen')),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Underlying Library Screen'), findsOneWidget);

      // Push MixtapeHostPage on top of TabNavigator
      navKey.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const MixtapeHostPage()),
      );
      await tester.pumpAndSettle();

      // MixtapeHostPage is visible
      expect(find.text('ROOM PIN'), findsOneWidget);

      final endButton = find.text('End Mixtape Session');
      await tester.scrollUntilVisible(endButton, 200);
      expect(endButton, findsOneWidget);

      // Tap End Mixtape Session
      await tester.tap(endButton);
      // Emit stopped state from BLoC to simulate backend stopping host
      when(() => mockMixtapeBloc.state).thenReturn(stoppedState);
      stateController.add(stoppedState);
      await tester.pumpAndSettle();

      // Host page is popped, but underlying Library Screen is intact!
      expect(find.text('Underlying Library Screen'), findsOneWidget);
      expect(find.text('End Mixtape Session'), findsNothing);

      await stateController.close();
    },
  );
}
