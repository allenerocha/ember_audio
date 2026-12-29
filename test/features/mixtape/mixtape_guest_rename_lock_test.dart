// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/mixtape/data/services/mixtape_server_service.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_message.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_queue_item.dart';
import 'package:ember_audio/features/mixtape/domain/entities/nato_phonetic_alphabet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Mixtape guest rename and lock logic', () {
    late MixtapeServerService serverService;

    setUp(() {
      serverService = MixtapeServerService();
    });

    tearDown(() async {
      await serverService.stopServer();
      serverService.dispose();
    });

    test(
      'new guests without nickname are assigned NATO phonetic names sequentially',
      () async {
        final session = await serverService.startServer(
          port: 0,
          hostIp: '127.0.0.1',
          roomPin: '1234',
          hostNickname: 'HostUser',
          onSearchTracks: (_) async => [],
          onResolveArtwork: (_) async => null,
        );

        expect(session.participants.length, 1);
        expect(session.participants.first.nickname, 'HostUser');

        // Handshake for Guest 1 with empty nickname
        final g1Handshake = MixtapeHandshakeMessage(
          participant: MixtapeParticipant(
            id: 'g1',
            nickname: '',
            avatarColor: 0xFF111111,
          ),
          roomPin: '1234',
        );

        // Handshake for Guest 2 with default 'Guest'
        final g2Handshake = MixtapeHandshakeMessage(
          participant: MixtapeParticipant(
            id: 'g2',
            nickname: 'Guest',
            avatarColor: 0xFF222222,
          ),
          roomPin: '1234',
        );

        // Handshake for Guest 3 with custom nickname
        final g3Handshake = MixtapeHandshakeMessage(
          participant: MixtapeParticipant(
            id: 'g3',
            nickname: 'CustomVip',
            avatarColor: 0xFF333333,
          ),
          roomPin: '1234',
        );

        // Handshake for Guest 4 with empty nickname
        final g4Handshake = MixtapeHandshakeMessage(
          participant: MixtapeParticipant(
            id: 'g4',
            nickname: '',
            avatarColor: 0xFF444444,
          ),
          roomPin: '1234',
        );

        // Simulate guest joins via internal helper
        serverService.updateSessionState(
          serverService.currentSession!.copyWith(
            participants: [
              ...serverService.currentSession!.participants,
              g1Handshake.participant.copyWith(
                nickname: NatoPhoneticAlphabet.assignNextName(
                  serverService.currentSession!.participants.map(
                    (p) => p.nickname,
                  ),
                ),
              ),
            ],
          ),
        );
        expect(
          serverService.currentSession!.participants.last.nickname,
          'Alfa',
        );

        serverService.updateSessionState(
          serverService.currentSession!.copyWith(
            participants: [
              ...serverService.currentSession!.participants,
              g2Handshake.participant.copyWith(
                nickname: NatoPhoneticAlphabet.assignNextName(
                  serverService.currentSession!.participants.map(
                    (p) => p.nickname,
                  ),
                ),
              ),
            ],
          ),
        );
        expect(
          serverService.currentSession!.participants.last.nickname,
          'Bravo',
        );

        // Custom nickname is preserved
        serverService.updateSessionState(
          serverService.currentSession!.copyWith(
            participants: [
              ...serverService.currentSession!.participants,
              g3Handshake.participant,
            ],
          ),
        );
        expect(
          serverService.currentSession!.participants.last.nickname,
          'CustomVip',
        );

        // Next default guest gets 'Charlie'
        serverService.updateSessionState(
          serverService.currentSession!.copyWith(
            participants: [
              ...serverService.currentSession!.participants,
              g4Handshake.participant.copyWith(
                nickname: NatoPhoneticAlphabet.assignNextName(
                  serverService.currentSession!.participants.map(
                    (p) => p.nickname,
                  ),
                ),
              ),
            ],
          ),
        );
        expect(
          serverService.currentSession!.participants.last.nickname,
          'Charlie',
        );
      },
    );

    test(
      'guests can rename themselves when unlocked and update queued items',
      () async {
        await serverService.startServer(
          port: 0,
          hostIp: '127.0.0.1',
          roomPin: '1234',
          hostNickname: 'HostUser',
          onSearchTracks: (_) async => [],
          onResolveArtwork: (_) async => null,
        );

        final guest = MixtapeParticipant(
          id: 'g1',
          nickname: 'Alfa',
          avatarColor: 0xFF4A90E2,
          isNameLocked: false,
        );

        final queueItem = MixtapeQueueItem(
          trackId: 't1',
          title: 'Song',
          artist: 'Artist',
          album: 'Album',
          durationMs: 1000,
          queuedBy: guest,
        );

        serverService.updateSessionState(
          serverService.currentSession!.copyWith(
            participants: [
              ...serverService.currentSession!.participants,
              guest,
            ],
            queue: [queueItem],
          ),
        );

        // Guest renames themselves to 'SuperGuest'
        serverService.renameParticipant(
          participantId: 'g1',
          newNickname: 'SuperGuest',
          requesterId: 'g1',
        );

        final updatedGuest = serverService.currentSession!.participants
            .firstWhere((p) => p.id == 'g1');
        expect(updatedGuest.nickname, 'SuperGuest');

        // Queued item's queuedBy is also updated
        expect(
          serverService.currentSession!.queue.first.queuedBy.nickname,
          'SuperGuest',
        );
      },
    );

    test('locked guest cannot rename themselves', () async {
      await serverService.startServer(
        port: 0,
        hostIp: '127.0.0.1',
        roomPin: '1234',
        hostNickname: 'HostUser',
        onSearchTracks: (_) async => [],
        onResolveArtwork: (_) async => null,
      );

      final lockedGuest = MixtapeParticipant(
        id: 'g1',
        nickname: 'Bravo',
        avatarColor: 0xFF4A90E2,
        isNameLocked: true,
      );

      serverService.updateSessionState(
        serverService.currentSession!.copyWith(
          participants: [
            ...serverService.currentSession!.participants,
            lockedGuest,
          ],
        ),
      );

      // Guest attempts to rename themselves
      serverService.renameParticipant(
        participantId: 'g1',
        newNickname: 'HackerName',
        requesterId: 'g1',
      );

      // Nickname must remain unchanged
      final guest = serverService.currentSession!.participants.firstWhere(
        (p) => p.id == 'g1',
      );
      expect(guest.nickname, 'Bravo');
    });

    test('host can rename and lock/unlock guest names', () async {
      final session = await serverService.startServer(
        port: 0,
        hostIp: '127.0.0.1',
        roomPin: '1234',
        hostNickname: 'HostUser',
        onSearchTracks: (_) async => [],
        onResolveArtwork: (_) async => null,
      );
      final hostId = session.hostParticipant.id;

      final guest = MixtapeParticipant(
        id: 'g1',
        nickname: 'Charlie',
        avatarColor: 0xFF4A90E2,
        isNameLocked: false,
      );

      serverService.updateSessionState(
        serverService.currentSession!.copyWith(
          participants: [...serverService.currentSession!.participants, guest],
        ),
      );

      // 1. Host locks guest's name
      serverService.setParticipantNameLock(participantId: 'g1', isLocked: true);

      var p = serverService.currentSession!.participants.firstWhere(
        (p) => p.id == 'g1',
      );
      expect(p.isNameLocked, true);

      // 2. Host renames the locked guest
      serverService.renameParticipant(
        participantId: 'g1',
        newNickname: 'Delta Prime',
        requesterId: hostId,
      );

      p = serverService.currentSession!.participants.firstWhere(
        (p) => p.id == 'g1',
      );
      expect(p.nickname, 'Delta Prime');

      // 3. Host unlocks guest's name
      serverService.setParticipantNameLock(
        participantId: 'g1',
        isLocked: false,
      );

      p = serverService.currentSession!.participants.firstWhere(
        (p) => p.id == 'g1',
      );
      expect(p.isNameLocked, false);
    });
  });
}
