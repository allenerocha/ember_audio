// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/mixtape/domain/entities/mixtape_message.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_permissions.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_queue_item.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_session.dart';
import 'package:ember_audio/features/mixtape/domain/entities/nato_phonetic_alphabet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MixtapeParticipant', () {
    test('serializes and deserializes correctly', () {
      final participant = MixtapeParticipant(
        id: 'user_123',
        nickname: 'Groovy DJ',
        avatarColor: 0xFF123456,
        isHost: true,
      );

      final json = participant.toJson();
      final restored = MixtapeParticipant.fromJson(json);

      expect(restored.id, 'user_123');
      expect(restored.nickname, 'Groovy DJ');
      expect(restored.avatarColor, 0xFF123456);
      expect(restored.isHost, true);
      expect(restored.isNameLocked, false);
    });

    test('serializes and deserializes isNameLocked correctly', () {
      final locked = MixtapeParticipant(
        id: 'guest_locked',
        nickname: 'Bravo',
        avatarColor: 0xFF4A90E2,
        isNameLocked: true,
      );

      final restored = MixtapeParticipant.fromJson(locked.toJson());
      expect(restored.isNameLocked, true);
      expect(restored.copyWith(isNameLocked: false).isNameLocked, false);
    });
  });

  group('MixtapePermissions', () {
    test('defaults and copyWith work as expected', () {
      const perms = MixtapePermissions();
      expect(perms.guestsCanControlPlayback, false);
      expect(perms.guestsCanReorderQueue, true);
      expect(perms.guestsCanRemoveTracks, false);
      expect(perms.allowGuestSubmissions, true);

      final updated = perms.copyWith(guestsCanControlPlayback: true);
      expect(updated.guestsCanControlPlayback, true);
      expect(updated.guestsCanReorderQueue, true);
    });
  });

  group('MixtapeQueueItem', () {
    test('handles voting and voter set updates', () {
      final participant = MixtapeParticipant(
        id: 'p1',
        nickname: 'Alice',
        avatarColor: 0xFFE05A47,
      );

      final item = MixtapeQueueItem(
        trackId: 'track_1',
        title: 'Song Title',
        artist: 'Artist Name',
        album: 'Album Name',
        durationMs: 180000,
        queuedBy: participant,
      );

      expect(item.voteCount, 0);
      expect(item.voterIds, isEmpty);

      final upvoted = item.copyWith(
        voteCount: item.voteCount + 1,
        voterIds: {'user_a'},
      );

      expect(upvoted.voteCount, 1);
      expect(upvoted.voterIds.contains('user_a'), true);
    });
  });

  group('MixtapeSession', () {
    test('constructs valid joinUri and webSocketUrl for local session', () {
      final host = MixtapeParticipant(
        id: 'h1',
        nickname: 'HostUser',
        avatarColor: 0xFFE05A47,
        isHost: true,
      );

      final session = MixtapeSession(
        sessionId: 'sess_1',
        roomPin: '4291',
        hostIp: '192.168.1.100',
        port: 8080,
        hostParticipant: host,
        participants: [host],
        hostSecret: 'top_secret',
      );

      expect(session.isHost, true);
      expect(session.isCloud, false);
      expect(session.webSocketUrl, 'ws://192.168.1.100:8080/ws');
      expect(
        session.joinUri,
        'ember://mixtape/join?ip=192.168.1.100&port=8080&pin=4291',
      );

      // Verify that toJson omits hostSecret by default
      final publicJson = session.toJson();
      expect(publicJson.containsKey('hostSecret'), false);
    });

    test('constructs valid cloud joinUri and wss URL for cloud session', () {
      final host = MixtapeParticipant(
        id: 'h_cloud',
        nickname: 'CloudHost',
        avatarColor: 0xFF123456,
        isHost: true,
      );

      final session = MixtapeSession(
        sessionId: 'sess_cloud',
        roomPin: 'EJ6SZF',
        hostIp: 'api.emberaud.io',
        port: 443,
        hostParticipant: host,
        participants: [host],
      );

      expect(session.isCloud, true);
      expect(session.webSocketUrl, 'wss://api.emberaud.io/ws/EJ6SZF');
      expect(session.joinUri, 'https://emberaud.io/m/EJ6SZF');
    });

    test(
      'constructs valid cloud joinUri and wss URL for self-hosted custom domain',
      () {
        final host = MixtapeParticipant(
          id: 'h_self',
          nickname: 'SelfHost',
          avatarColor: 0xFF123456,
          isHost: true,
        );

        final session = MixtapeSession(
          sessionId: 'sess_self',
          roomPin: 'CUSTOM',
          hostIp: 'mixtape.mycustomdomain.com',
          port: 443,
          hostParticipant: host,
          participants: [host],
        );

        expect(session.isCloud, true);
        expect(
          session.webSocketUrl,
          'wss://mixtape.mycustomdomain.com/ws/CUSTOM',
        );
        expect(session.joinUri, 'https://mixtape.mycustomdomain.com/m/CUSTOM');
      },
    );

    test(
      'MixtapeQueueItem toTrack generates correct cloud artwork fallback',
      () {
        final participant = MixtapeParticipant(
          id: 'p1',
          nickname: 'Alice',
          avatarColor: 0xFFE05A47,
        );

        final item = MixtapeQueueItem(
          trackId: 'track_99',
          title: 'Cloud Song',
          artist: 'Cloud Artist',
          album: 'Cloud Album',
          durationMs: 200000,
          queuedBy: participant,
        );

        final track = item.toTrack(
          hostIp: 'api.emberaud.io',
          port: 443,
          roomPin: 'EJ6SZF',
        );

        expect(
          track.artworkPath,
          'https://api.emberaud.io/artworks/EJ6SZF/track_99',
        );
      },
    );
  });

  group('MixtapeMessage protocol encode / decode', () {
    test('roundtrips Handshake message', () {
      final participant = MixtapeParticipant(
        id: 'guest_1',
        nickname: 'Bob',
        avatarColor: 0xFF4A90E2,
      );

      final msg = MixtapeHandshakeMessage(
        participant: participant,
        roomPin: '9999',
      );

      final encoded = msg.encode();
      final decoded = MixtapeMessage.decode(encoded);

      expect(decoded, isA<MixtapeHandshakeMessage>());
      final handshake = decoded as MixtapeHandshakeMessage;
      expect(handshake.roomPin, '9999');
      expect(handshake.participant.nickname, 'Bob');
    });

    test('roundtrips PlaybackState message', () {
      const msg = MixtapePlaybackStateMessage(
        isPlaying: true,
        positionMs: 45000,
        durationMs: 240000,
        currentTrackId: 'track_abc',
      );

      final encoded = msg.encode();
      final decoded = MixtapeMessage.decode(encoded);

      expect(decoded, isA<MixtapePlaybackStateMessage>());
      final playback = decoded as MixtapePlaybackStateMessage;
      expect(playback.isPlaying, true);
      expect(playback.positionMs, 45000);
      expect(playback.currentTrackId, 'track_abc');
    });

    test('roundtrips QueueAdd message', () {
      final participant = MixtapeParticipant(
        id: 'p1',
        nickname: 'Sam',
        avatarColor: 0xFF00FF00,
      );

      final msg = MixtapeQueueAddMessage(
        trackId: 't1',
        title: 'Bohemian Rhapsody',
        artist: 'Queen',
        album: 'A Night at the Opera',
        durationMs: 354000,
        queuedBy: participant,
        playNext: true,
      );

      final encoded = msg.encode();
      final decoded = MixtapeMessage.decode(encoded);

      expect(decoded, isA<MixtapeQueueAddMessage>());
      final add = decoded as MixtapeQueueAddMessage;
      expect(add.trackId, 't1');
      expect(add.title, 'Bohemian Rhapsody');
      expect(add.playNext, true);
    });

    test('roundtrips TransportCommand message', () {
      const msg = MixtapeTransportCommandMessage(
        command: 'seek',
        requesterId: 'guest_9',
        seekPositionMs: 120000,
      );

      final encoded = msg.encode();
      final decoded = MixtapeMessage.decode(encoded);

      expect(decoded, isA<MixtapeTransportCommandMessage>());
      final cmd = decoded as MixtapeTransportCommandMessage;
      expect(cmd.command, 'seek');
      expect(cmd.seekPositionMs, 120000);
    });

    test('roundtrips VoteTrack message', () {
      const msg = MixtapeVoteTrackMessage(
        trackId: 'track_x',
        participantId: 'user_y',
        isUpvote: true,
      );

      final encoded = msg.encode();
      final decoded = MixtapeMessage.decode(encoded);

      expect(decoded, isA<MixtapeVoteTrackMessage>());
      final vote = decoded as MixtapeVoteTrackMessage;
      expect(vote.trackId, 'track_x');
      expect(vote.isUpvote, true);
    });

    test('roundtrips Error message', () {
      const msg = MixtapeErrorMessage(
        code: 'INVALID_PIN',
        message: 'The room PIN does not match',
      );

      final encoded = msg.encode();
      final decoded = MixtapeMessage.decode(encoded);

      expect(decoded, isA<MixtapeErrorMessage>());
      final err = decoded as MixtapeErrorMessage;
      expect(err.code, 'INVALID_PIN');
    });

    test('roundtrips CatalogSearchRequest message', () {
      const msg = MixtapeCatalogSearchRequestMessage(
        requestId: 'req_123',
        query: 'Yellow',
      );

      final encoded = msg.encode();
      final decoded = MixtapeMessage.decode(encoded);

      expect(decoded, isA<MixtapeCatalogSearchRequestMessage>());
      final searchReq = decoded as MixtapeCatalogSearchRequestMessage;
      expect(searchReq.requestId, 'req_123');
      expect(searchReq.query, 'Yellow');
    });

    test('roundtrips CatalogSearchResponse message', () {
      const msg = MixtapeCatalogSearchResponseMessage(
        requestId: 'req_123',
        tracks: [
          {'id': 't_1', 'title': 'Yellow', 'artist': 'Coldplay'},
        ],
      );

      final encoded = msg.encode();
      final decoded = MixtapeMessage.decode(encoded);

      expect(decoded, isA<MixtapeCatalogSearchResponseMessage>());
      final searchResp = decoded as MixtapeCatalogSearchResponseMessage;
      expect(searchResp.requestId, 'req_123');
      expect(searchResp.tracks.length, 1);
      expect(searchResp.tracks.first['title'], 'Yellow');
    });

    test('roundtrips ParticipantRename message', () {
      const msg = MixtapeParticipantRenameMessage(
        participantId: 'guest_1',
        newNickname: 'Maverick',
        requesterId: 'guest_1',
      );

      final encoded = msg.encode();
      final decoded = MixtapeMessage.decode(encoded);

      expect(decoded, isA<MixtapeParticipantRenameMessage>());
      final rename = decoded as MixtapeParticipantRenameMessage;
      expect(rename.participantId, 'guest_1');
      expect(rename.newNickname, 'Maverick');
      expect(rename.requesterId, 'guest_1');
    });

    test('roundtrips ParticipantLock message', () {
      const msg = MixtapeParticipantLockMessage(
        participantId: 'guest_1',
        isLocked: true,
      );

      final encoded = msg.encode();
      final decoded = MixtapeMessage.decode(encoded);

      expect(decoded, isA<MixtapeParticipantLockMessage>());
      final lockMsg = decoded as MixtapeParticipantLockMessage;
      expect(lockMsg.participantId, 'guest_1');
      expect(lockMsg.isLocked, true);
    });
  });

  group('NatoPhoneticAlphabet', () {
    test('contains all 26 official NATO phonetic words', () {
      expect(NatoPhoneticAlphabet.words.length, 26);
      expect(NatoPhoneticAlphabet.words.first, 'Alfa');
      expect(NatoPhoneticAlphabet.words.last, 'Zulu');
      expect(NatoPhoneticAlphabet.words.contains('Bravo'), true);
      expect(NatoPhoneticAlphabet.words.contains('Charlie'), true);
    });

    test('assigns Alfa when no participants exist', () {
      final name = NatoPhoneticAlphabet.assignNextName([]);
      expect(name, 'Alfa');
    });

    test('assigns sequential NATO names based on existing participants', () {
      final name1 = NatoPhoneticAlphabet.assignNextName(['Host']);
      expect(name1, 'Alfa');

      final name2 = NatoPhoneticAlphabet.assignNextName(['Host', 'Alfa']);
      expect(name2, 'Bravo');

      final name3 = NatoPhoneticAlphabet.assignNextName([
        'Host',
        'Alfa',
        'Bravo',
      ]);
      expect(name3, 'Charlie');
    });

    test('reuses freed NATO letter name if a guest renames themselves', () {
      // Guest 1 was Alfa, but renamed to 'Alex'
      final nextName = NatoPhoneticAlphabet.assignNextName([
        'Host',
        'Alex',
        'Bravo',
      ]);
      expect(nextName, 'Alfa');
    });

    test('cycles with numeric suffix after 26 names are used', () {
      final all26 = List<String>.from(NatoPhoneticAlphabet.words);
      final name27 = NatoPhoneticAlphabet.assignNextName(all26);
      expect(name27, 'Alfa 2');

      all26.add('Alfa 2');
      final name28 = NatoPhoneticAlphabet.assignNextName(all26);
      expect(name28, 'Bravo 2');
    });

    test('handles case-insensitivity when assigning names', () {
      final name = NatoPhoneticAlphabet.assignNextName(['alfa', 'BRAVO']);
      expect(name, 'Charlie');
    });
  });
}
