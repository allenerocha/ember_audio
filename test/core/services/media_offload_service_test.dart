// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/services/media_offload_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AutoOffloadDuration', () {
    test('duration mapping is correct for all enum entries', () {
      expect(AutoOffloadDuration.never.duration, isNull);
      expect(AutoOffloadDuration.oneWeek.duration, const Duration(days: 7));
      expect(AutoOffloadDuration.oneMonth.duration, const Duration(days: 30));
      expect(AutoOffloadDuration.sixMonths.duration, const Duration(days: 180));
      expect(AutoOffloadDuration.oneYear.duration, const Duration(days: 365));
    });
  });

  group('MediaOffloadService', () {
    late Directory tempDir;
    late AppDatabase db;
    late MediaOffloadService service;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('media_offload_test_');

      const channel = MethodChannel('plugins.flutter.io/path_provider');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
            if (methodCall.method == 'getApplicationDocumentsDirectory') {
              return tempDir.path;
            }
            if (methodCall.method == 'getApplicationCacheDirectory') {
              return tempDir.path;
            }
            return null;
          });

      db = AppDatabase(NativeDatabase.memory());
      service = MediaOffloadService(db);

      // Configure player settings default row
      await db
          .into(db.playerSettings)
          .insertOnConflictUpdate(
            const PlayerSettingsCompanion(
              id: Value('default'),
              autoOffloadDuration: Value(AutoOffloadDuration.oneWeek),
            ),
          );
    });

    tearDown(() async {
      await db.close();
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('returns 0 when autoOffloadDuration is set to never', () async {
      await (db.update(
        db.playerSettings,
      )..where((s) => s.id.equals('default'))).write(
        const PlayerSettingsCompanion(
          autoOffloadDuration: Value(AutoOffloadDuration.never),
        ),
      );

      final count = await service.performOffloadCheck();
      expect(count, 0);
    });

    test(
      'offloads old downloaded podcast episodes but keeps recently listened ones',
      () async {
        final podcastsDir = Directory(p.join(tempDir.path, 'podcasts'))
          ..createSync(recursive: true);

        final oldEpisodeFile = File(
          p.join(podcastsDir.path, 'rss_ep_old_ep.mp3'),
        )..writeAsStringSync('old audio content');
        final recentEpisodeFile = File(
          p.join(podcastsDir.path, 'rss_ep_recent_ep.mp3'),
        )..writeAsStringSync('recent audio content');

        final now = DateTime.now().toUtc();
        final tenDaysAgo = now
            .subtract(const Duration(days: 10))
            .millisecondsSinceEpoch;
        final twoDaysAgo = now
            .subtract(const Duration(days: 2))
            .millisecondsSinceEpoch;

        // Seed RSS feed
        await db
            .into(db.rssFeeds)
            .insert(
              RssFeedsCompanion.insert(
                id: 'feed_1',
                url: 'https://example.com/feed.xml',
                title: 'Test Podcast',
                createdAtMs: tenDaysAgo,
              ),
            );

        // Seed old episode (listened 10 days ago)
        await db
            .into(db.rssEpisodes)
            .insert(
              RssEpisodesCompanion.insert(
                id: 'old_ep',
                feedId: 'feed_1',
                title: 'Old Episode',
                audioUrl: 'https://example.com/old.mp3',
                isDownloaded: const Value(true),
                lastListenedAtMs: Value(tenDaysAgo),
                createdAtMs: tenDaysAgo,
              ),
            );

        // Seed recent episode (listened 2 days ago)
        await db
            .into(db.rssEpisodes)
            .insert(
              RssEpisodesCompanion.insert(
                id: 'recent_ep',
                feedId: 'feed_1',
                title: 'Recent Episode',
                audioUrl: 'https://example.com/recent.mp3',
                isDownloaded: const Value(true),
                lastListenedAtMs: Value(twoDaysAgo),
                createdAtMs: twoDaysAgo,
              ),
            );

        final offloaded = await service.performOffloadCheck();
        expect(offloaded, 1);

        // Old episode file should be deleted and isDownloaded set to false
        expect(oldEpisodeFile.existsSync(), isFalse);
        final oldEpDb = await (db.select(
          db.rssEpisodes,
        )..where((e) => e.id.equals('old_ep'))).getSingle();
        expect(oldEpDb.isDownloaded, isFalse);

        // Recent episode file should still exist and remain downloaded
        expect(recentEpisodeFile.existsSync(), isTrue);
        final recentEpDb = await (db.select(
          db.rssEpisodes,
        )..where((e) => e.id.equals('recent_ep'))).getSingle();
        expect(recentEpDb.isDownloaded, isTrue);
      },
    );

    test(
      'offloads old downloaded remote tracks and reverts track path to remote:// URI',
      () async {
        final libraryDir = Directory(p.join(tempDir.path, 'library'))
          ..createSync(recursive: true);

        final oldTrackFile = File(p.join(libraryDir.path, 'track_old.mp3'))
          ..writeAsStringSync('old track audio');
        final recentTrackFile = File(
          p.join(libraryDir.path, 'track_recent.mp3'),
        )..writeAsStringSync('recent track audio');

        final now = DateTime.now().toUtc();
        final tenDaysAgo = now
            .subtract(const Duration(days: 10))
            .millisecondsSinceEpoch;
        final twoDaysAgo = now
            .subtract(const Duration(days: 2))
            .millisecondsSinceEpoch;

        // Seed old downloaded track & completed job
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'track_1',
                path: oldTrackFile.path,
                title: 'Old Song',
                format: 'mp3',
                source: TrackSource.remote,
                remotePath: const Value('music/old_song.mp3'),
                lastPlayedAtMs: Value(tenDaysAgo),
                createdAtMs: tenDaysAgo,
              ),
            );
        await db
            .into(db.downloadJobs)
            .insert(
              DownloadJobsCompanion.insert(
                id: 'job_1',
                serverId: 'subsonic_1',
                remotePath: 'music/old_song.mp3',
                displayName: const Value('Old Song'),
                localPath: oldTrackFile.path,
                status: DownloadStatus.completed,
                createdAtMs: tenDaysAgo,
                updatedAtMs: tenDaysAgo,
              ),
            );

        // Seed recent downloaded track & completed job
        await db
            .into(db.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'track_2',
                path: recentTrackFile.path,
                title: 'Recent Song',
                format: 'mp3',
                source: TrackSource.remote,
                remotePath: const Value('music/recent_song.mp3'),
                lastPlayedAtMs: Value(twoDaysAgo),
                createdAtMs: twoDaysAgo,
              ),
            );
        await db
            .into(db.downloadJobs)
            .insert(
              DownloadJobsCompanion.insert(
                id: 'job_2',
                serverId: 'subsonic_1',
                remotePath: 'music/recent_song.mp3',
                displayName: const Value('Recent Song'),
                localPath: recentTrackFile.path,
                status: DownloadStatus.completed,
                createdAtMs: twoDaysAgo,
                updatedAtMs: twoDaysAgo,
              ),
            );

        final offloaded = await service.performOffloadCheck();
        expect(offloaded, 1);

        // Old track file deleted, job removed, track path reverted to remote://
        expect(oldTrackFile.existsSync(), isFalse);
        final job1 = await (db.select(
          db.downloadJobs,
        )..where((j) => j.id.equals('job_1'))).getSingleOrNull();
        expect(job1, isNull);
        final track1 = await (db.select(
          db.tracks,
        )..where((t) => t.id.equals('track_1'))).getSingle();
        expect(track1.path, 'remote://subsonic_1/music/old_song.mp3');

        // Recent track file retained, job remains
        expect(recentTrackFile.existsSync(), isTrue);
        final job2 = await (db.select(
          db.downloadJobs,
        )..where((j) => j.id.equals('job_2'))).getSingleOrNull();
        expect(job2, isNotNull);
        final track2 = await (db.select(
          db.tracks,
        )..where((t) => t.id.equals('track_2'))).getSingle();
        expect(track2.path, recentTrackFile.path);
      },
    );

    group('offloadTrackRow', () {
      test(
        'offloads a downloaded remote track, deletes file and .tmp, removes job, and reverts to remote://',
        () async {
          final libraryDir = Directory(p.join(tempDir.path, 'library'))
            ..createSync(recursive: true);
          final localFile = File(p.join(libraryDir.path, 'dl_1.flac'))
            ..writeAsStringSync('downloaded flac audio');
          final tmpFile = File('${localFile.path}.tmp')
            ..writeAsStringSync('partial');

          final now = DateTime.now().toUtc().millisecondsSinceEpoch;
          await db
              .into(db.tracks)
              .insert(
                TracksCompanion.insert(
                  id: 'dl_1',
                  path: localFile.path,
                  title: 'Downloaded Remote Song',
                  format: 'flac',
                  source: TrackSource.local,
                  remotePath: const Value('id:999'),
                  createdAtMs: now,
                ),
              );
          await db
              .into(db.downloadJobs)
              .insert(
                DownloadJobsCompanion.insert(
                  id: 'job_dl_1',
                  serverId: 'srv_subsonic',
                  remotePath: 'id:999',
                  localPath: localFile.path,
                  status: DownloadStatus.completed,
                  createdAtMs: now,
                  updatedAtMs: now,
                ),
              );

          final row = await (db.select(
            db.tracks,
          )..where((t) => t.id.equals('dl_1'))).getSingle();

          final updated = await MediaOffloadService.offloadTrackRow(
            db,
            row,
            docsPath: tempDir.path,
          );

          expect(updated, isNotNull);
          expect(updated!.path, 'remote://srv_subsonic/id:999');
          expect(updated.source, TrackSource.remote);
          expect(updated.remotePath, 'id:999');
          expect(localFile.existsSync(), isFalse);
          expect(tmpFile.existsSync(), isFalse);

          final remainingJob = await (db.select(
            db.downloadJobs,
          )..where((j) => j.id.equals('job_dl_1'))).getSingleOrNull();
          expect(remainingJob, isNull);
        },
      );

      test(
        'resolves single matching server when download job was previously cleared',
        () async {
          final libraryDir = Directory(p.join(tempDir.path, 'library'))
            ..createSync(recursive: true);
          final localFile = File(p.join(libraryDir.path, 'dl_2.mp3'))
            ..writeAsStringSync('audio');
          final now = DateTime.now().toUtc().millisecondsSinceEpoch;

          await db
              .into(db.remoteServers)
              .insert(
                RemoteServersCompanion.insert(
                  id: 'srv_single',
                  name: 'Navidrome',
                  host: 'https://music.example.com',
                  username: 'user',
                  serverType: const Value(ServerType.subsonic),
                  createdAtMs: now,
                ),
              );
          await db
              .into(db.tracks)
              .insert(
                TracksCompanion.insert(
                  id: 'dl_2',
                  path: localFile.path,
                  title: 'Cleared Job Track',
                  format: 'mp3',
                  source: TrackSource.local,
                  remotePath: const Value('id:555'),
                  createdAtMs: now,
                ),
              );

          final row = await (db.select(
            db.tracks,
          )..where((t) => t.id.equals('dl_2'))).getSingle();

          final updated = await MediaOffloadService.offloadTrackRow(
            db,
            row,
            docsPath: tempDir.path,
          );

          expect(updated, isNotNull);
          expect(updated!.path, 'remote://srv_single/id:555');
          expect(updated.source, TrackSource.remote);
          expect(localFile.existsSync(), isFalse);
        },
      );

      test(
        'does NOT offload a pure local track without a remote source',
        () async {
          final libraryDir = Directory(p.join(tempDir.path, 'library'))
            ..createSync(recursive: true);
          final localFile = File(p.join(libraryDir.path, 'local_only.mp3'))
            ..writeAsStringSync('local audio');
          final now = DateTime.now().toUtc().millisecondsSinceEpoch;

          await db
              .into(db.tracks)
              .insert(
                TracksCompanion.insert(
                  id: 'local_only',
                  path: localFile.path,
                  title: 'Local Track',
                  format: 'mp3',
                  source: TrackSource.local,
                  createdAtMs: now,
                ),
              );

          final row = await (db.select(
            db.tracks,
          )..where((t) => t.id.equals('local_only'))).getSingle();

          final updated = await MediaOffloadService.offloadTrackRow(
            db,
            row,
            docsPath: tempDir.path,
          );

          expect(updated, isNull);
          expect(localFile.existsSync(), isTrue);
          final persisted = await (db.select(
            db.tracks,
          )..where((t) => t.id.equals('local_only'))).getSingle();
          expect(persisted.path, localFile.path);
          expect(persisted.source, TrackSource.local);
        },
      );

      test(
        'returns null for already-remote track and podcast episode',
        () async {
          final now = DateTime.now().toUtc().millisecondsSinceEpoch;
          await db
              .into(db.tracks)
              .insert(
                TracksCompanion.insert(
                  id: 'remote_1',
                  path: 'remote://srv/id:1',
                  title: 'Streaming Track',
                  format: 'flac',
                  source: TrackSource.remote,
                  remotePath: const Value('id:1'),
                  createdAtMs: now,
                ),
              );
          await db
              .into(db.tracks)
              .insert(
                TracksCompanion.insert(
                  id: 'rss_ep_1',
                  path: p.join(tempDir.path, 'podcasts', 'rss_ep_1.mp3'),
                  title: 'Podcast Ep',
                  format: 'mp3',
                  source: TrackSource.local,
                  remotePath: const Value('https://example.com/ep.mp3'),
                  createdAtMs: now,
                ),
              );

          final remoteRow = await (db.select(
            db.tracks,
          )..where((t) => t.id.equals('remote_1'))).getSingle();
          final podRow = await (db.select(
            db.tracks,
          )..where((t) => t.id.equals('rss_ep_1'))).getSingle();

          expect(
            await MediaOffloadService.offloadTrackRow(db, remoteRow),
            isNull,
          );
          expect(await MediaOffloadService.offloadTrackRow(db, podRow), isNull);
        },
      );
    });
  });
}
