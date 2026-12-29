// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_permissions.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_queue_item.dart';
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

  setUpAll(() {
    registerFallbackValue(const MixtapeTrackRemoveRequested(''));
  });

  setUp(() {
    mockMixtapeBloc = MockMixtapeBloc();
  });

  Widget buildTestHostPage(MixtapeState state) {
    when(() => mockMixtapeBloc.state).thenReturn(state);
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<MixtapeBloc>.value(
        value: mockMixtapeBloc,
        child: const MixtapeHostPage(),
      ),
    );
  }

  testWidgets(
    'MixtapeHostPage displays queued track added by guest with contributor badge',
    (tester) async {
      final host = MixtapeParticipant(
        id: 'host_1',
        nickname: 'DJ Host',
        avatarColor: 0xFFE05A47,
        isHost: true,
      );

      final guest = MixtapeParticipant(
        id: 'guest_1',
        nickname: 'SlayerFan',
        avatarColor: 0xFF4A90E2,
      );

      final queueItem = MixtapeQueueItem(
        trackId: 'track_slayer_1',
        title: 'Raining Blood',
        artist: 'Slayer',
        album: 'Reign in Blood',
        durationMs: 254000,
        queuedBy: guest,
      );

      final session = MixtapeSession(
        sessionId: 'sess_123',
        roomPin: '5678',
        hostIp: '192.168.1.10',
        port: 8080,
        hostParticipant: host,
        participants: [host, guest],
        queue: [queueItem],
        permissions: const MixtapePermissions(),
        hostSecret: 'secret_123',
      );

      final state = MixtapeState(session: session, localParticipant: host);

      await tester.pumpWidget(buildTestHostPage(state));
      await tester.pumpAndSettle();

      // Scroll to the queue section (below PIN, QR, URL, and idle hint)
      await tester.scrollUntilVisible(
        find.text('Raining Blood'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      // Verify track information appears on the host screen
      expect(find.text('Raining Blood'), findsOneWidget);
      expect(find.text('Slayer'), findsOneWidget);
      expect(find.text('Added by SlayerFan'), findsOneWidget);

      // Verify host can remove the track from the queue
      final removeBtn = find.byKey(
        const Key('remove_mixtape_track_track_slayer_1'),
      );
      await tester.ensureVisible(removeBtn);
      await tester.pumpAndSettle();
      expect(removeBtn, findsOneWidget);

      await tester.tap(removeBtn);
      await tester.pump();

      verify(
        () => mockMixtapeBloc.add(
          const MixtapeTrackRemoveRequested('track_slayer_1'),
        ),
      ).called(1);
    },
  );

  testWidgets(
    'MixtapeHostPage bounds queue height for large queues so permissions and end button remain accessible',
    (tester) async {
      final host = MixtapeParticipant(
        id: 'host_1',
        nickname: 'DJ Host',
        avatarColor: 0xFFE05A47,
        isHost: true,
      );

      final largeQueue = List.generate(
        181,
        (i) => MixtapeQueueItem(
          trackId: 'track_$i',
          title: 'Track ${i + 1}',
          artist: 'Artist ${i + 1}',
          album: 'Album',
          durationMs: 180000,
          queuedBy: host,
        ),
      );

      final session = MixtapeSession(
        sessionId: 'sess_large',
        roomPin: '1234',
        hostIp: '192.168.1.10',
        port: 8080,
        hostParticipant: host,
        participants: [host],
        queue: largeQueue,
        permissions: const MixtapePermissions(),
        hostSecret: 'secret_large',
      );

      await tester.pumpWidget(
        buildTestHostPage(
          MixtapeState(session: session, localParticipant: host),
        ),
      );
      await tester.pumpAndSettle();

      // Scroll outer ListView slightly to bring queue container into view
      final outerListView = find.byType(ListView).first;
      await tester.scrollUntilVisible(
        find.byKey(const Key('host_queue_container')),
        200,
        scrollable: find
            .descendant(of: outerListView, matching: find.byType(Scrollable))
            .first,
      );
      await tester.pumpAndSettle();

      final queueBoxSize = tester.getSize(
        find.byKey(const Key('host_queue_container')),
      );
      expect(queueBoxSize.height, lessThanOrEqualTo(330));

      // Session permissions and End Session should be reachable with minimal scrolling
      // Drag from the top margin outside the inner queue box so the outer ListView scrolls.
      for (
        var i = 0;
        i < 6 && find.text('End Mixtape Session').evaluate().isEmpty;
        i++
      ) {
        await tester.dragFrom(const Offset(16, 120), const Offset(0, -300));
        await tester.pumpAndSettle();
      }

      expect(find.text('End Mixtape Session'), findsOneWidget);
    },
  );
}
