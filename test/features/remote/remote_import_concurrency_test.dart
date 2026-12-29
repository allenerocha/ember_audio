// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/remote/domain/repositories/remote_repository.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemoteRepository extends Mock implements RemoteRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const RemoteEntry(name: 'test', path: 'test', isDirectory: false),
    );
  });

  group('RemoteImportServerTracksRequested Event', () {
    test('supports value equality and includes maxConcurrent in props', () {
      const event1 = RemoteImportServerTracksRequested(
        serverId: 'srv_1',
        maxConcurrent: 3,
      );
      const event2 = RemoteImportServerTracksRequested(
        serverId: 'srv_1',
        maxConcurrent: 3,
      );
      const event3 = RemoteImportServerTracksRequested(
        serverId: 'srv_1',
        maxConcurrent: 4,
      );
      const event4 = RemoteImportServerTracksRequested(serverId: 'srv_1');

      expect(event1, equals(event2));
      expect(event1, isNot(equals(event3)));
      expect(event1, isNot(equals(event4)));
      expect(event1.props, contains(3));
      expect(event4.maxConcurrent, isNull);
    });
  });

  group('RemoteBloc importServerTracks with concurrency', () {
    late MockRemoteRepository repository;

    setUp(() {
      repository = MockRemoteRepository();
      when(
        () => repository.watchServers(),
      ).thenAnswer((_) => const Stream.empty());
      when(
        () => repository.watchJobs(),
      ).thenAnswer((_) => const Stream.empty());
    });

    blocTest<RemoteBloc, RemoteState>(
      'forwards maxConcurrent option to repository.importServerTracks',
      setUp: () {
        when(
          () => repository.importServerTracks(
            'srv_1',
            maxConcurrent: 4,
            isCancelled: any(named: 'isCancelled'),
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((_) async => const Success(10));
      },
      build: () => RemoteBloc(repository),
      seed: () => RemoteState(
        servers: [
          RemoteServer(
            id: 'srv_1',
            name: 'Plex Server',
            serverType: ServerType.plex,
            host: '127.0.0.1',
            port: 32400,
            username: 'user',
            remoteRoot: '/',
            createdAt: DateTime.now(),
          ),
        ],
      ),
      act: (bloc) => bloc.add(
        const RemoteImportServerTracksRequested(
          serverId: 'srv_1',
          maxConcurrent: 4,
        ),
      ),
      verify: (_) {
        verify(
          () => repository.importServerTracks(
            'srv_1',
            maxConcurrent: 4,
            isCancelled: any(named: 'isCancelled'),
            onProgress: any(named: 'onProgress'),
          ),
        ).called(1);
      },
    );

    test('concurrent worker pool does not exceed maxConcurrency', () async {
      // Simulate the worker pool logic used in RemoteRepositoryImpl
      final items = [1, 2, 3, 4, 5, 6];
      const maxConcurrent = 3;
      var currentActive = 0;
      var peakActive = 0;
      final completed = <int>[];

      Future<void> runConcurrent<T>(
        List<T> list,
        int concurrency,
        Future<void> Function(T item) worker,
      ) async {
        final effectiveConcurrency = concurrency.clamp(1, list.length);
        var index = 0;

        Future<void> runWorker() async {
          while (true) {
            if (index >= list.length) return;
            final item = list[index++];
            await worker(item);
          }
        }

        final workers = List.generate(effectiveConcurrency, (_) => runWorker());

        await Future.wait(workers);
      }

      await runConcurrent<int>(items, maxConcurrent, (item) async {
        currentActive++;
        if (currentActive > peakActive) {
          peakActive = currentActive;
        }
        // Small delay to simulate work
        await Future<void>.delayed(const Duration(milliseconds: 10));
        completed.add(item);
        currentActive--;
      });

      expect(peakActive, lessThanOrEqualTo(maxConcurrent));
      expect(completed.length, equals(items.length));
    });

    test('RemoteImportJob maintains activeTracks and supports copyWith', () {
      final now = DateTime.now();
      final job = RemoteImportJob(
        id: 'job_1',
        serverId: 'srv_1',
        serverName: 'Plex',
        status: RemoteImportStatus.running,
        processedItems: 0,
        totalItems: 10,
        currentPhase: 'Importing...',
        errors: const [],
        createdAt: now,
        updatedAt: now,
        activeTracks: const ['Song 1', 'Song 2'],
      );

      expect(job.activeTracks, equals(['Song 1', 'Song 2']));

      final updated = job.copyWith(activeTracks: ['Song 2', 'Song 3']);
      expect(updated.activeTracks, equals(['Song 2', 'Song 3']));
      expect(job.activeTracks, equals(['Song 1', 'Song 2']));
    });
  });
}
