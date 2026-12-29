// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/services/playback_power_mode.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/lyrics_repository.dart';
import 'package:ember_audio/features/mixtape/data/repositories/mixtape_repository_impl.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_client_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_discovery_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_server_service.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_message.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_permissions.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_queue_item.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/mixtape/presentation/pages/mixtape_join_page.dart';
import 'package:ember_audio/features/player/domain/entities/sleep_timer.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:ember_audio/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPlayerRepository extends Mock implements PlayerRepository {}

class _MockSettingsRepository extends Mock implements SettingsRepository {}

class _MockLibraryRepository extends Mock implements LibraryRepository {}

class _MockLyricsRepository extends Mock implements LyricsRepository {}

class _MockPlaylistRepository extends Mock implements PlaylistRepository {}

class _MockPlaybackPowerMode extends Mock implements PlaybackPowerMode {}

class _MockDiscoveryService extends Mock implements MixtapeDiscoveryService {}

class _MockSubscriptionRepository extends Mock
    implements SubscriptionRepository {}

class _MockMixtapeBloc extends MockBloc<MixtapeEvent, MixtapeState>
    implements MixtapeBloc {}

class _PassthroughHttpOverrides extends HttpOverrides {}

Track _makeTrack(String id, String title, {String artist = 'Real Artist'}) {
  return Track(
    id: id,
    path: '/private/users/host/music/$id.flac',
    artworkPath: '/private/users/host/cache/$id.jpg',
    title: title,
    artist: artist,
    album: 'Real Album',
    durationMs: 210000,
    format: 'flac',
    source: TrackSource.local,
    createdAt: DateTime(2026),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(_makeTrack('fallback', 'Fallback'));
    registerFallbackValue(
      const MixtapeJoinRequested(
        hostIp: '127.0.0.1',
        port: 8080,
        roomPin: '1234',
        nickname: '',
      ),
    );
  });

  group('MixtapeServerService & MixtapeBloc security hardening', () {
    late _MockPlayerRepository playerRepository;
    late _MockSettingsRepository settingsRepository;
    late _MockLibraryRepository libraryRepository;
    late _MockLyricsRepository lyricsRepository;
    late _MockPlaylistRepository playlistRepository;
    late _MockPlaybackPowerMode playbackPowerMode;
    late _MockDiscoveryService discoveryService;
    late _MockSubscriptionRepository subscriptionRepository;

    late MixtapeServerService serverService;
    late MixtapeClientService clientService;
    late MixtapeRepositoryImpl mixtapeRepository;

    late StreamController<Track?> currentTrackController;
    late StreamController<bool> playingController;
    late StreamController<Duration> positionController;
    late StreamController<Duration> durationController;
    late StreamController<List<Track>> queueController;
    late StreamController<List<double>> amplitudeController;
    late StreamController<String> playerErrorController;
    late StreamController<PlayerSettingsEntity> settingsController;
    late StreamController<bool> foregroundController;
    late StreamController<SleepTimerState> sleepTimerController;

    late List<Track> liveQueue;
    Track? liveCurrentTrack;

    late PlayerBloc playerBloc;
    late MixtapeBloc mixtapeBloc;
    late int port;
    late String roomPin;
    late String hostId;

    final trackCurrent = _makeTrack('t_cur', 'Host Current Track');
    final trackDb = _makeTrack('t_db', 'Authoritative DB Title');
    final trackSecond = _makeTrack('t_second', 'Second DB Track');

    Future<int> findFreePort() async {
      final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final p = socket.port;
      await socket.close();
      return p;
    }

    void emitPlayerSnapshot() {
      currentTrackController.add(liveCurrentTrack);
      playingController.add(true);
      queueController.add(List<Track>.unmodifiable(liveQueue));
    }

    setUp(() async {
      playerRepository = _MockPlayerRepository();
      settingsRepository = _MockSettingsRepository();
      libraryRepository = _MockLibraryRepository();
      lyricsRepository = _MockLyricsRepository();
      playlistRepository = _MockPlaylistRepository();
      playbackPowerMode = _MockPlaybackPowerMode();
      discoveryService = _MockDiscoveryService();
      subscriptionRepository = _MockSubscriptionRepository();

      currentTrackController = StreamController<Track?>.broadcast();
      playingController = StreamController<bool>.broadcast();
      positionController = StreamController<Duration>.broadcast();
      durationController = StreamController<Duration>.broadcast();
      queueController = StreamController<List<Track>>.broadcast();
      amplitudeController = StreamController<List<double>>.broadcast();
      playerErrorController = StreamController<String>.broadcast();
      settingsController = StreamController<PlayerSettingsEntity>.broadcast();
      foregroundController = StreamController<bool>.broadcast();
      sleepTimerController = StreamController<SleepTimerState>.broadcast();

      liveQueue = [trackCurrent];
      liveCurrentTrack = trackCurrent;

      when(
        () => playerRepository.currentTrackStream,
      ).thenAnswer((_) => currentTrackController.stream);
      when(
        () => playerRepository.playingStream,
      ).thenAnswer((_) => playingController.stream);
      when(
        () => playerRepository.positionStream,
      ).thenAnswer((_) => positionController.stream);
      when(
        () => playerRepository.bufferedPositionStream,
      ).thenAnswer((_) => Stream.value(Duration.zero));
      when(
        () => playerRepository.bufferingStream,
      ).thenAnswer((_) => Stream.value(false));
      when(
        () => playerRepository.durationStream,
      ).thenAnswer((_) => durationController.stream);
      when(
        () => playerRepository.queueStream,
      ).thenAnswer((_) => queueController.stream);
      when(
        () => playerRepository.amplitudeStream,
      ).thenAnswer((_) => amplitudeController.stream);
      when(
        () => playerRepository.errorStream,
      ).thenAnswer((_) => playerErrorController.stream);
      when(
        () => playerRepository.sleepTimerStream,
      ).thenAnswer((_) => sleepTimerController.stream);
      when(() => playerRepository.setVisualizerActive(any())).thenReturn(null);
      when(
        () => playerRepository.currentTrack,
      ).thenAnswer((_) => liveCurrentTrack);
      when(() => playerRepository.queue).thenAnswer((_) => liveQueue);
      when(() => playerRepository.isPlaying).thenReturn(true);

      when(() => playerRepository.appendToQueue(any())).thenAnswer((inv) async {
        final tracks = inv.positionalArguments[0] as List<Track>;
        liveQueue = [...liveQueue, ...tracks];
        emitPlayerSnapshot();
        return const Success(null);
      });
      when(() => playerRepository.removeQueueItemAt(any())).thenAnswer((
        inv,
      ) async {
        final idx = inv.positionalArguments[0] as int;
        final updated = List<Track>.from(liveQueue)..removeAt(idx);
        liveQueue = updated;
        emitPlayerSnapshot();
        return const Success(null);
      });
      when(() => playerRepository.reorderQueue(any(), any())).thenAnswer((
        inv,
      ) async {
        final oldIdx = inv.positionalArguments[0] as int;
        final newIdx = inv.positionalArguments[1] as int;
        final updated = List<Track>.from(liveQueue);
        final item = updated.removeAt(oldIdx);
        updated.insert(newIdx, item);
        liveQueue = updated;
        emitPlayerSnapshot();
        return const Success(null);
      });

      when(() => playbackPowerMode.isForeground).thenReturn(true);
      when(
        () => playbackPowerMode.foregroundStream,
      ).thenAnswer((_) => foregroundController.stream);
      when(
        () => settingsRepository.watchSettings(),
      ).thenAnswer((_) => settingsController.stream);
      when(
        () => settingsRepository.getSettings(),
      ).thenAnswer((_) async => const Success(PlayerSettingsEntity.defaults));
      when(
        () => lyricsRepository.getLyricsForTrack(any()),
      ).thenAnswer((_) async => const Success(null));
      when(
        () => libraryRepository.markTrackPlayed(any()),
      ).thenAnswer((_) async => const Success(null));
      when(
        () => libraryRepository.getTrackById(trackDb.id),
      ).thenAnswer((_) async => Success(trackDb));
      when(
        () => libraryRepository.getTrackById(trackSecond.id),
      ).thenAnswer((_) async => Success(trackSecond));
      when(() => libraryRepository.searchLibrary(any())).thenAnswer(
        (_) async => LibrarySearchResults(
          tracks: [
            TrackOverview(
              id: trackDb.id,
              title: trackDb.title,
              artist: trackDb.artist,
              album: trackDb.album,
              durationMs: trackDb.durationMs,
              artworkPath: '/private/users/host/secret.jpg',
              format: 'flac',
              source: TrackSource.local,
            ),
          ],
        ),
      );

      when(
        () => discoveryService.discoveredServices,
      ).thenAnswer((_) => const Stream.empty());
      when(
        () => discoveryService.startAdvertising(
          sessionName: any(named: 'sessionName'),
          port: any(named: 'port'),
          roomPin: any(named: 'roomPin'),
        ),
      ).thenAnswer((_) async {});
      when(() => discoveryService.stopAdvertising()).thenAnswer((_) async {});
      when(() => discoveryService.dispose()).thenReturn(null);

      serverService = MixtapeServerService();
      clientService = MixtapeClientService();
      mixtapeRepository = MixtapeRepositoryImpl(
        libraryRepository: libraryRepository,
        serverService: serverService,
        clientService: clientService,
        discoveryService: discoveryService,
        subscriptionRepository: subscriptionRepository,
      );

      playerBloc = PlayerBloc(
        playerRepository,
        settingsRepository,
        libraryRepository,
        lyricsRepository,
        playlistRepository,
        playbackPowerMode,
      );
      playerBloc.add(const PlayerStarted());
      await pumpEventQueue();

      settingsController.add(PlayerSettingsEntity.defaults);
      durationController.add(const Duration(milliseconds: 210000));
      positionController.add(Duration.zero);
      emitPlayerSnapshot();
      await pumpEventQueue();

      mixtapeBloc = MixtapeBloc(
        mixtapeRepository,
        playerBloc,
        libraryRepository,
      );
      mixtapeBloc.add(const MixtapeStarted());
      await pumpEventQueue();

      port = await findFreePort();
      mixtapeBloc.add(MixtapeHostRequested(nickname: 'Host', port: port));
      await pumpEventQueue(times: 20);

      roomPin = mixtapeBloc.state.session!.roomPin;
      hostId = mixtapeBloc.state.session!.hostParticipant.id;
    });

    tearDown(() async {
      await mixtapeBloc.close();
      await playerBloc.close();
      mixtapeRepository.dispose();
      await currentTrackController.close();
      await playingController.close();
      await positionController.close();
      await durationController.close();
      await queueController.close();
      await amplitudeController.close();
      await playerErrorController.close();
      await settingsController.close();
      await foregroundController.close();
      await sleepTimerController.close();
    });

    test(
      'rejects unauthenticated WebSocket messages before handshake',
      () async {
        final ws = await WebSocket.connect('ws://127.0.0.1:$port/ws');
        final received = <Map<String, dynamic>>[];
        final closed = Completer<void>();
        ws.listen(
          (data) =>
              received.add(jsonDecode(data.toString()) as Map<String, dynamic>),
          onDone: () {
            if (!closed.isCompleted) closed.complete();
          },
        );

        // Attempt to queue a track without sending a handshake first
        ws.add(
          MixtapeQueueAddMessage(
            trackId: trackDb.id,
            title: 'Sneaky',
            artist: 'Attacker',
            album: '',
            durationMs: 1000,
            queuedBy: MixtapeParticipant(
              id: 'unauth_1',
              nickname: 'Unauth',
              avatarColor: 0xFFE05A47,
            ),
          ).encode(),
        );

        await closed.future.timeout(const Duration(seconds: 3));
        expect(received.any((m) => m['code'] == 'UNAUTHORIZED'), isTrue);
        expect(mixtapeBloc.state.session!.queue, isEmpty);
      },
    );

    test('blocks cross-origin WebSocket upgrade with 403 Forbidden', () async {
      await HttpOverrides.runWithHttpOverrides(() async {
        final client = HttpClient();
        final req = await client.getUrl(Uri.parse('http://127.0.0.1:$port/ws'));
        req.headers
          ..set('Connection', 'Upgrade')
          ..set('Upgrade', 'websocket')
          ..set('Sec-WebSocket-Version', '13')
          ..set('Sec-WebSocket-Key', 'dGhlIHNhbXBsZSBub25jZQ==')
          ..set('Origin', 'https://evil.example.com');
        final res = await req.close();
        await res.drain<void>();
        client.close(force: true);

        expect(res.statusCode, equals(HttpStatus.forbidden));
      }, _PassthroughHttpOverrides());
    });

    test(
      'does not embed PIN in GET /, removes wildcard CORS, authenticates REST endpoints, and strips artworkPath',
      () async {
        await HttpOverrides.runWithHttpOverrides(() async {
          final client = HttpClient();

          // 1. GET / must not contain the room PIN, wildcard CORS, or inline onerror handlers,
          //    and must send defensive security headers.
          final homeReq = await client.getUrl(
            Uri.parse('http://127.0.0.1:$port/'),
          );
          final homeRes = await homeReq.close();
          final homeHtml = await utf8.decodeStream(homeRes);
          expect(homeRes.statusCode, equals(HttpStatus.ok));
          expect(homeRes.headers.value('access-control-allow-origin'), isNull);
          expect(
            homeRes.headers.value('x-content-type-options'),
            equals('nosniff'),
          );
          expect(homeRes.headers.value('x-frame-options'), equals('DENY'));
          expect(
            homeRes.headers.value('referrer-policy'),
            equals('no-referrer'),
          );
          expect(
            homeRes.headers.value('content-security-policy'),
            contains("frame-ancestors 'none'"),
          );
          expect(homeHtml, isNot(contains(roomPin)));
          expect(homeHtml, isNot(contains('onerror=')));
          expect(homeHtml, isNot(contains('🔥')));
          expect(homeHtml, contains('src="/icon.svg"'));
          expect(homeHtml, contains('history.replaceState'));
          expect(homeHtml, contains('id="pin-gate"'));

          // 1b. GET /icon.svg serves the bundled Ember SVG icon with sandbox CSP
          final iconReq = await client.getUrl(
            Uri.parse('http://127.0.0.1:$port/icon.svg'),
          );
          final iconRes = await iconReq.close();
          final iconSvg = await utf8.decodeStream(iconRes);
          expect(iconRes.statusCode, equals(HttpStatus.ok));
          expect(
            iconRes.headers.contentType?.mimeType,
            equals('image/svg+xml'),
          );
          expect(
            iconRes.headers.value('content-security-policy'),
            equals('sandbox'),
          );
          expect(iconSvg, contains('<svg'));

          // 2. POST /api/v1/auth issues HttpOnly SameSite=Strict session cookie
          final authCookieReq = await client.postUrl(
            Uri.parse('http://127.0.0.1:$port/api/v1/auth'),
          );
          authCookieReq.headers.set('X-Mixtape-Pin', roomPin);
          final authCookieRes = await authCookieReq.close();
          await authCookieRes.drain<void>();
          expect(authCookieRes.statusCode, equals(HttpStatus.noContent));
          final setCookie = authCookieRes.headers.value('set-cookie') ?? '';
          expect(setCookie, contains('mixtape_session='));
          expect(setCookie, contains('HttpOnly'));
          expect(setCookie, contains('SameSite=Strict'));
          final cookiePair = setCookie.split(';').first;

          // 3. Session cookie authorizes /api/v1/tracks without ?pin= or X-Mixtape-Pin
          final cookieSearchReq = await client.getUrl(
            Uri.parse('http://127.0.0.1:$port/api/v1/tracks?q=test'),
          );
          cookieSearchReq.headers.set('Cookie', cookiePair);
          final cookieSearchRes = await cookieSearchReq.close();
          final cookieSearchBody = await utf8.decodeStream(cookieSearchRes);
          expect(cookieSearchRes.statusCode, equals(HttpStatus.ok));
          expect(jsonDecode(cookieSearchBody), hasLength(1));

          // 4. GET /api/v1/tracks without PIN or cookie -> 401
          final unauthSearchReq = await client.getUrl(
            Uri.parse('http://127.0.0.1:$port/api/v1/tracks?q=test'),
          );
          final unauthSearchRes = await unauthSearchReq.close();
          await unauthSearchRes.drain<void>();
          expect(unauthSearchRes.statusCode, equals(HttpStatus.unauthorized));

          // 5. GET /api/v1/tracks with X-Mixtape-Pin -> 200 and omits artworkPath
          final authSearchReq = await client.getUrl(
            Uri.parse('http://127.0.0.1:$port/api/v1/tracks?q=test'),
          );
          authSearchReq.headers.set('X-Mixtape-Pin', roomPin);
          final authSearchRes = await authSearchReq.close();
          final searchBody = await utf8.decodeStream(authSearchRes);
          expect(authSearchRes.statusCode, equals(HttpStatus.ok));
          final decoded = jsonDecode(searchBody) as List<dynamic>;
          expect(decoded, hasLength(1));
          final firstTrack = decoded.first as Map<String, dynamic>;
          expect(firstTrack['id'], equals(trackDb.id));
          expect(firstTrack.containsKey('artworkPath'), isFalse);

          // 6. GET /api/v1/artworks/<id> without PIN or cookie -> 401
          final unauthArtReq = await client.getUrl(
            Uri.parse('http://127.0.0.1:$port/api/v1/artworks/${trackDb.id}'),
          );
          final unauthArtRes = await unauthArtReq.close();
          await unauthArtRes.drain<void>();
          expect(unauthArtRes.statusCode, equals(HttpStatus.unauthorized));

          client.close(force: true);
        }, _PassthroughHttpOverrides());
      },
    );

    test(
      'prevents guest identity spoofing, host impersonation, guest lock commands, and uses authoritative DB track metadata',
      () async {
        // Connect Guest A (legitimate) and Guest B (attempting spoofing)
        final wsA = await WebSocket.connect('ws://127.0.0.1:$port/ws');
        final wsB = await WebSocket.connect('ws://127.0.0.1:$port/ws');
        wsA.listen((_) {});
        wsB.listen((_) {});

        final guestA = MixtapeParticipant(
          id: 'guest_a',
          nickname: 'Alice',
          avatarColor: 0xFF112233,
        );
        // Guest B tries to handshake with isHost: true
        final guestB = MixtapeParticipant(
          id: 'guest_b',
          nickname: 'Bob',
          avatarColor: 0xFF445566,
          isHost: true,
        );

        wsA.add(
          MixtapeHandshakeMessage(
            participant: guestA,
            roomPin: roomPin,
          ).encode(),
        );
        wsB.add(
          MixtapeHandshakeMessage(
            participant: guestB,
            roomPin: roomPin,
          ).encode(),
        );
        await pumpEventQueue(times: 20);

        // Server forced isHost: false on Guest B
        final registeredB = mixtapeBloc.state.session!.participants.firstWhere(
          (p) => p.id == 'guest_b',
        );
        expect(registeredB.isHost, isFalse);

        // Guest A queues trackDb with spoofed title & artist; host must use DB metadata and server-bound sender
        wsA.add(
          MixtapeQueueAddMessage(
            trackId: trackDb.id,
            title: 'FAKE SPOOFED TITLE',
            artist: 'FAKE SPOOFED ARTIST',
            album: 'FAKE',
            durationMs: 1,
            queuedBy: MixtapeParticipant(
              id: hostId,
              nickname: 'FakeHost',
              avatarColor: 0xFF000000,
            ),
          ).encode(),
        );
        await pumpEventQueue(times: 20);

        expect(mixtapeBloc.state.session!.queue, hasLength(1));
        final queued = mixtapeBloc.state.session!.queue.first;
        expect(queued.title, equals(trackDb.title));
        expect(queued.artist, equals(trackDb.artist));
        expect(queued.queuedBy.id, equals('guest_a'));
        expect(queued.queuedBy.nickname, equals('Alice'));

        // Guest B tries to lock Alice's name -> must be ignored
        wsB.add(
          const MixtapeParticipantLockMessage(
            participantId: 'guest_a',
            isLocked: true,
          ).encode(),
        );
        await pumpEventQueue(times: 20);
        expect(
          mixtapeBloc.state.session!.participants
              .firstWhere((p) => p.id == 'guest_a')
              .isNameLocked,
          isFalse,
        );

        // Guest B tries to rename Alice by spoofing hostId as requesterId -> must only rename Bob, never Alice
        wsB.add(
          MixtapeParticipantRenameMessage(
            participantId: 'guest_a',
            newNickname: 'Pwned',
            requesterId: hostId,
          ).encode(),
        );
        await pumpEventQueue(times: 20);
        expect(
          mixtapeBloc.state.session!.participants
              .firstWhere((p) => p.id == 'guest_a')
              .nickname,
          equals('Alice'),
        );

        // Guest B tries to remove Alice's track by spoofing guest_a as requesterId -> must be ignored
        wsB.add(
          const MixtapeQueueRemoveMessage(
            trackId: 't_db',
            requesterId: 'guest_a',
          ).encode(),
        );
        await pumpEventQueue(times: 20);
        expect(mixtapeBloc.state.session!.queue, hasLength(1));

        // Guest B tries to vote twice using fabricated participantIds -> only 1 vote under guest_b counted
        wsB.add(
          const MixtapeVoteTrackMessage(
            trackId: 't_db',
            participantId: 'fake_voter_1',
            isUpvote: true,
          ).encode(),
        );
        wsB.add(
          const MixtapeVoteTrackMessage(
            trackId: 't_db',
            participantId: 'fake_voter_2',
            isUpvote: true,
          ).encode(),
        );
        await pumpEventQueue(times: 20);
        expect(mixtapeBloc.state.session!.queue.first.voteCount, equals(1));
        expect(
          mixtapeBloc.state.session!.queue.first.voterIds,
          equals({'guest_b'}),
        );

        await wsA.close();
        await wsB.close();
      },
    );

    test('rate-limits repeated invalid PIN handshake attempts', () async {
      for (var i = 0; i < 5; i++) {
        final ws = await WebSocket.connect('ws://127.0.0.1:$port/ws');
        final errors = <String>[];
        final done = Completer<void>();
        ws.listen(
          (d) {
            final map = jsonDecode(d.toString()) as Map<String, dynamic>;
            if (map['code'] is String) errors.add(map['code'] as String);
          },
          onDone: () {
            if (!done.isCompleted) done.complete();
          },
        );
        ws.add(
          MixtapeHandshakeMessage(
            participant: MixtapeParticipant(
              id: 'bad_$i',
              nickname: 'Bad',
              avatarColor: 0xFF000000,
            ),
            roomPin: '0000',
          ).encode(),
        );
        await done.future.timeout(const Duration(seconds: 3));
        expect(errors, contains('INVALID_PIN'));
      }

      // 6th attempt even with valid PIN must be rate-limited
      final ws6 = await WebSocket.connect('ws://127.0.0.1:$port/ws');
      final errors6 = <String>[];
      final done6 = Completer<void>();
      ws6.listen(
        (d) {
          final map = jsonDecode(d.toString()) as Map<String, dynamic>;
          if (map['code'] is String) errors6.add(map['code'] as String);
        },
        onDone: () {
          if (!done6.isCompleted) done6.complete();
        },
      );
      ws6.add(
        MixtapeHandshakeMessage(
          participant: MixtapeParticipant(
            id: 'bad_6',
            nickname: 'Blocked',
            avatarColor: 0xFF000000,
          ),
          roomPin: roomPin,
        ).encode(),
      );
      await done6.future.timeout(const Duration(seconds: 3));
      expect(errors6, contains('RATE_LIMITED'));
    });

    test(
      'rate-limits repeated invalid PIN attempts over HTTP endpoints',
      () async {
        await HttpOverrides.runWithHttpOverrides(() async {
          final client = HttpClient();
          for (var i = 0; i < 5; i++) {
            final req = await client.getUrl(
              Uri.parse('http://127.0.0.1:$port/api/v1/tracks?q=test'),
            );
            req.headers.set('X-Mixtape-Pin', '0000');
            final res = await req.close();
            await res.drain<void>();
            expect(res.statusCode, equals(HttpStatus.unauthorized));
          }

          // 6th request even with valid PIN is locked out with 429
          final lockedReq = await client.getUrl(
            Uri.parse('http://127.0.0.1:$port/api/v1/tracks?q=test'),
          );
          lockedReq.headers.set('X-Mixtape-Pin', roomPin);
          final lockedRes = await lockedReq.close();
          await lockedRes.drain<void>();
          expect(lockedRes.statusCode, equals(HttpStatus.tooManyRequests));
          client.close(force: true);
        }, _PassthroughHttpOverrides());
      },
    );

    test(
      'playNext: true appends to end when guestsCanReorderQueue is disabled',
      () async {
        mixtapeBloc.add(
          const MixtapePermissionsChanged(
            MixtapePermissions(
              allowGuestSubmissions: true,
              guestsCanReorderQueue: false,
            ),
          ),
        );
        await pumpEventQueue(times: 10);

        final ws = await WebSocket.connect('ws://127.0.0.1:$port/ws');
        ws.listen((_) {});
        final guest = MixtapeParticipant(
          id: 'guest_order',
          nickname: 'Guest',
          avatarColor: 0xFF112233,
        );
        ws.add(
          MixtapeHandshakeMessage(
            participant: guest,
            roomPin: roomPin,
          ).encode(),
        );
        await pumpEventQueue(times: 20);

        // Queue trackDb first
        ws.add(
          MixtapeQueueAddMessage(
            trackId: trackDb.id,
            title: trackDb.title,
            artist: trackDb.artist,
            album: trackDb.album,
            durationMs: trackDb.durationMs,
            queuedBy: guest,
          ).encode(),
        );
        await pumpEventQueue(times: 20);

        // Try to jump ahead with playNext: true while reordering is disabled
        ws.add(
          MixtapeQueueAddMessage(
            trackId: trackSecond.id,
            title: trackSecond.title,
            artist: trackSecond.artist,
            album: trackSecond.album,
            durationMs: trackSecond.durationMs,
            queuedBy: guest,
            playNext: true,
          ).encode(),
        );
        await pumpEventQueue(times: 20);

        // Must be appended at the end, NOT inserted ahead of trackDb
        expect(
          mixtapeBloc.state.session!.queue.map((q) => q.trackId).toList(),
          equals([trackDb.id, trackSecond.id]),
        );

        await ws.close();
      },
    );
  });

  group('MixtapeQueueItem safe artwork URL resolution', () {
    test('ignores spoofed external artworkUrl and local artworkPath', () {
      final item = MixtapeQueueItem(
        trackId: 't_1',
        title: 'Track',
        artist: 'Artist',
        album: 'Album',
        durationMs: 120000,
        artworkUrl: 'https://tracker.evil.example/pixel.png',
        artworkPath: '/etc/passwd',
        queuedBy: MixtapeParticipant(
          id: 'g1',
          nickname: 'Guest',
          avatarColor: 0xFF123456,
        ),
      );

      final track = item.toTrack(
        hostIp: '192.168.1.25',
        port: 8080,
        roomPin: '4321',
      );
      expect(
        track.artworkPath,
        equals('http://192.168.1.25:8080/api/v1/artworks/t_1?pin=4321'),
      );
    });
  });

  group('MixtapeJoinPage security prompts', () {
    testWidgets(
      'prompts for 4-digit PIN when joining a nearby mDNS session without a broadcast PIN',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final mockBloc = _MockMixtapeBloc();
        const service = DiscoveredMixtapeService(
          name: "Host's Mixtape",
          host: '192.168.1.50',
          port: 8080,
          roomPin: '',
        );
        when(
          () => mockBloc.state,
        ).thenReturn(const MixtapeState(discoveredServices: [service]));

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocProvider<MixtapeBloc>.value(
              value: mockBloc,
              child: const MixtapeJoinPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Switch to Nearby Wi-Fi tab
        await tester.tap(find.text('Nearby Wi-Fi'));
        await tester.pumpAndSettle();

        // Tap Join on discovered session
        await tester.tap(find.text('Join'));
        await tester.pumpAndSettle();

        // Verify PIN dialog appeared and MixtapeJoinRequested was not dispatched yet
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(
          find.text(
            "Enter the 4-digit PIN shown on the host device to join Host's Mixtape.",
          ),
          findsOneWidget,
        );
        verifyNever(() => mockBloc.add(any(that: isA<MixtapeJoinRequested>())));

        // Enter PIN and submit
        await tester.enterText(find.byType(TextField).last, '7391');
        await tester.tap(find.text('Join').last);
        await tester.pumpAndSettle();

        verify(
          () => mockBloc.add(
            const MixtapeJoinRequested(
              hostIp: '192.168.1.50',
              port: 8080,
              roomPin: '7391',
              nickname: '',
            ),
          ),
        ).called(1);
      },
    );

    test(
      'MixtapeServerService never exposes cloudHostToken or hostSecret in serialized session state',
      () async {
        final service = MixtapeServerService();
        addTearDown(() => service.stopServer());
        final session = await service.startServer(
          hostIp: '127.0.0.1',
          roomPin: '2468',
          hostNickname: 'Host',
          port: 0,
          isCloud: false,
          cloudHostToken: 'super_secret_cloud_host_token_12345',
          onSearchTracks: (_) async => const [],
          onResolveArtwork: (_) async => null,
        );

        final encoded = jsonEncode(session.toJson());
        expect(encoded, isNot(contains('super_secret_cloud_host_token_12345')));
        expect(encoded, isNot(contains(session.hostSecret!)));
        expect(await service.ensureCloudRelayAlive(), isFalse);
      },
    );

    test(
      'MixtapeServerService web companion serves AGPL-3.0 notice and source link',
      () async {
        final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
        final testPort = socket.port;
        await socket.close();

        final service = MixtapeServerService();
        addTearDown(() => service.stopServer());
        await service.startServer(
          hostIp: '127.0.0.1',
          roomPin: '1357',
          hostNickname: 'Host',
          port: testPort,
          isCloud: false,
          onSearchTracks: (_) async => const [],
          onResolveArtwork: (_) async => null,
        );

        await HttpOverrides.runWithHttpOverrides(() async {
          final client = HttpClient();
          addTearDown(client.close);
          final request = await client.getUrl(
            Uri.parse('http://127.0.0.1:$testPort/'),
          );
          final response = await request.close();
          final body = await utf8.decodeStream(response);

          expect(response.statusCode, HttpStatus.ok);
          expect(body, contains('GNU AGPL-3.0'));
          expect(
            body,
            contains(
              'https://github.com/Morning-Light-Development-LLC/ember_audio',
            ),
          );
        }, _PassthroughHttpOverrides());
      },
    );
  });
}
