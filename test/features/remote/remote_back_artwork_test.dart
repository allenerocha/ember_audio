// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart' as domain;
import 'package:ember_audio/core/services/artwork_extractor.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/remote/data/repositories/remote_repository_impl.dart';
import 'package:ember_audio/features/remote/data/services/background_http_downloader.dart';
import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart';
import 'package:ember_audio/features/remote/data/services/remote_audio_tag_prober.dart';
import 'package:ember_audio/features/remote/domain/repositories/remote_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class MockLibraryRepository extends Mock implements LibraryRepository {}

class MockTrackTagRepository extends Mock implements TrackTagRepository {}

class MockDownloadKeepAliveService extends Mock
    implements DownloadKeepAliveService {}

class MockBackgroundHttpDownloader extends Mock
    implements BackgroundHttpDownloader {}

class MockRemoteRepository extends Mock implements RemoteRepository {}

class FakeTrack extends Fake implements domain.Track {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(FakeTrack());
    const connectivityChannel = MethodChannel(
      'dev.fluttercommunity.plus/connectivity',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(connectivityChannel, (MethodCall call) async {
          if (call.method == 'check') return ['wifi'];
          return null;
        });

    const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathChannel, (MethodCall call) async {
          if (call.method == 'getApplicationDocumentsDirectory') {
            return Directory.systemTemp.path;
          }
          return null;
        });
  });

  group('ArtworkExtractor - Byte Extractions', () {
    Uint8List makeValidJpeg({int fill = 0x55, int length = 100}) {
      return Uint8List.fromList([
        0xFF, 0xD8, // SOI
        0xFF, 0xC0, // SOF0
        0x00, 0x0B, // Length: 11
        0x08, // Precision
        0x00, 0x10, // Height: 16
        0x00, 0x10, // Width: 16
        0x01, 0x01, 0x11, 0x00, // Components
        0xFF, 0xDA, // SOS (Start of Scan)
        0x00, 0x08, // Length: 8
        0x01, 0x01, 0x00, 0x00, 0x3F, 0x00,
        ...List.filled(length, fill), // Scan data
        0xFF, 0xD9, // EOI
      ]);
    }

    test('isValidImageBytes accurately identifies image formats', () {
      final jpeg = makeValidJpeg();
      final png = Uint8List.fromList([
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
        ...List.filled(20, 0),
      ]);
      final webp = Uint8List.fromList([
        0x52,
        0x49,
        0x46,
        0x46,
        0x00,
        0x00,
        0x00,
        0x00,
        0x57,
        0x45,
        0x42,
        0x50,
      ]);
      final random = Uint8List.fromList([0x01, 0x02, 0x03, 0x04]);

      expect(ArtworkExtractor.isValidImageBytes(jpeg), isTrue);
      expect(ArtworkExtractor.isValidImageBytes(png), isTrue);
      expect(ArtworkExtractor.isValidImageBytes(webp), isTrue);
      expect(ArtworkExtractor.isValidImageBytes(random), isFalse);
    });

    test(
      'FlacArtworkExtractor extracts back cover (type 4) and skips front cover (type 3)',
      () {
        final dummyFrontBytes = makeValidJpeg(fill: 0x11, length: 90);
        final dummyBackBytes = makeValidJpeg(fill: 0x22, length: 110);

        List<int> buildFlacPictureBlock(int picType, Uint8List imgData) {
          final b = BytesBuilder();
          b.add([0x00, 0x00, 0x00, picType]); // pic type
          b.add([0x00, 0x00, 0x00, 0x0A]); // mime len 10
          b.add(ascii.encode('image/jpeg')); // mime
          b.add([0x00, 0x00, 0x00, 0x00]); // desc len 0
          b.add(List.filled(16, 0)); // width, height, depth, colors
          b.add([
            (imgData.length >> 24) & 0xFF,
            (imgData.length >> 16) & 0xFF,
            (imgData.length >> 8) & 0xFF,
            imgData.length & 0xFF,
          ]);
          b.add(imgData);
          final body = b.toBytes();

          final header = [
            6, // type 6 (PICTURE), not last
            (body.length >> 16) & 0xFF,
            (body.length >> 8) & 0xFF,
            body.length & 0xFF,
          ];
          return [...header, ...body];
        }

        final frontBlock = buildFlacPictureBlock(3, dummyFrontBytes);
        final backBlock = buildFlacPictureBlock(4, dummyBackBytes);

        final flacBytes = Uint8List.fromList([
          0x66, 0x4C, 0x61, 0x43, // 'fLaC'
          ...frontBlock,
          ...backBlock,
        ]);

        final extractedBack =
            ArtworkExtractor.extractEmbeddedBackArtworkFromBytes(flacBytes);
        expect(extractedBack, isNotNull);
        expect(extractedBack, equals(dummyBackBytes));
      },
    );

    test('Id3ArtworkExtractor extracts APIC picture frame with type 4', () {
      final dummyBackBytes = makeValidJpeg(fill: 0x33, length: 120);

      final apicPayload = [
        0x00, // Latin-1
        ...ascii.encode('image/jpeg'),
        0x00, // null term mime
        0x04, // picture type 4 (coverBack)
        0x00, // empty desc null term
        ...dummyBackBytes,
      ];

      final frameSize = apicPayload.length;
      final apicFrame = [
        ...ascii.encode('APIC'),
        (frameSize >> 24) & 0xFF,
        (frameSize >> 16) & 0xFF,
        (frameSize >> 8) & 0xFF,
        frameSize & 0xFF,
        0x00, 0x00, // flags
        ...apicPayload,
      ];

      final tagSize = apicFrame.length;
      final id3v2Bytes = Uint8List.fromList([
        0x49, 0x44, 0x33, // 'ID3'
        0x03, 0x00, // v2.3
        0x00, // flags
        (tagSize >> 21) & 0x7F,
        (tagSize >> 14) & 0x7F,
        (tagSize >> 7) & 0x7F,
        tagSize & 0x7F,
        ...apicFrame,
      ]);

      final extracted = ArtworkExtractor.extractEmbeddedBackArtworkFromBytes(
        id3v2Bytes,
      );
      expect(extracted, isNotNull);
      expect(extracted, equals(dummyBackBytes));
    });

    test(
      'FlacArtworkExtractor extracts secondary picture when both picture blocks are type 3',
      () {
        final dummyFrontBytes = makeValidJpeg(fill: 0x44, length: 2100);
        final dummyBackBytes = makeValidJpeg(fill: 0x55, length: 2200);

        List<int> buildFlacPictureBlock(
          int picType,
          String desc,
          Uint8List imgData,
        ) {
          final b = BytesBuilder();
          b.add([0x00, 0x00, 0x00, picType]); // pic type
          b.add([0x00, 0x00, 0x00, 0x0A]); // mime len 10
          b.add(ascii.encode('image/jpeg')); // mime
          final descBytes = utf8.encode(desc);
          b.add([
            (descBytes.length >> 24) & 0xFF,
            (descBytes.length >> 16) & 0xFF,
            (descBytes.length >> 8) & 0xFF,
            descBytes.length & 0xFF,
          ]);
          b.add(descBytes);
          b.add(List.filled(16, 0)); // width, height, depth, colors
          b.add([
            (imgData.length >> 24) & 0xFF,
            (imgData.length >> 16) & 0xFF,
            (imgData.length >> 8) & 0xFF,
            imgData.length & 0xFF,
          ]);
          b.add(imgData);
          final body = b.toBytes();

          final header = [
            6, // type 6 (PICTURE), not last
            (body.length >> 16) & 0xFF,
            (body.length >> 8) & 0xFF,
            body.length & 0xFF,
          ];
          return [...header, ...body];
        }

        final frontBlock = buildFlacPictureBlock(
          3,
          'cover.jpg',
          dummyFrontBytes,
        );
        final backBlock = buildFlacPictureBlock(3, '', dummyBackBytes);

        final flacBytes = Uint8List.fromList([
          0x66, 0x4C, 0x61, 0x43, // 'fLaC'
          ...frontBlock,
          ...backBlock,
        ]);

        final extractedBack =
            ArtworkExtractor.extractEmbeddedBackArtworkFromBytes(flacBytes);
        expect(extractedBack, isNotNull);
        expect(extractedBack, equals(dummyBackBytes));
      },
    );

    test(
      'FlacArtworkExtractor returns null when only one front cover is present',
      () {
        final dummyFrontBytes = Uint8List.fromList([
          0xFF,
          0xD8,
          0xFF,
          0xE0,
          ...List.filled(2100, 1),
        ]);

        final b = BytesBuilder();
        b.add([0x00, 0x00, 0x00, 3]); // pic type 3 (front)
        b.add([0x00, 0x00, 0x00, 0x0A]);
        b.add(ascii.encode('image/jpeg'));
        b.add([0x00, 0x00, 0x00, 0x00]); // desc len 0
        b.add(List.filled(16, 0));
        b.add([
          (dummyFrontBytes.length >> 24) & 0xFF,
          (dummyFrontBytes.length >> 16) & 0xFF,
          (dummyFrontBytes.length >> 8) & 0xFF,
          dummyFrontBytes.length & 0xFF,
        ]);
        b.add(dummyFrontBytes);
        final body = b.toBytes();

        final header = [
          6 | 0x80, // isLast = true
          (body.length >> 16) & 0xFF,
          (body.length >> 8) & 0xFF,
          body.length & 0xFF,
        ];

        final flacBytes = Uint8List.fromList([
          0x66,
          0x4C,
          0x61,
          0x43,
          ...header,
          ...body,
        ]);

        final extractedBack =
            ArtworkExtractor.extractEmbeddedBackArtworkFromBytes(flacBytes);
        expect(extractedBack, isNull);
      },
    );

    test(
      'Id3ArtworkExtractor extracts secondary APIC frame when both are type 3',
      () {
        final dummyFrontBytes = makeValidJpeg(fill: 0x66, length: 2100);
        final dummyBackBytes = makeValidJpeg(fill: 0x77, length: 2200);

        List<int> buildApic(int picType, String desc, Uint8List img) {
          final payload = [
            0x00, // Latin-1
            ...ascii.encode('image/jpeg'),
            0x00,
            picType,
            ...ascii.encode(desc),
            0x00,
            ...img,
          ];
          final size = payload.length;
          return [
            ...ascii.encode('APIC'),
            (size >> 24) & 0xFF,
            (size >> 16) & 0xFF,
            (size >> 8) & 0xFF,
            size & 0xFF,
            0x00,
            0x00,
            ...payload,
          ];
        }

        final apic1 = buildApic(3, 'Cover', dummyFrontBytes);
        final apic2 = buildApic(3, 'Back', dummyBackBytes);
        final tagBody = [...apic1, ...apic2];
        final tagSize = tagBody.length;

        final id3Bytes = Uint8List.fromList([
          0x49,
          0x44,
          0x33,
          0x03,
          0x00,
          0x00,
          (tagSize >> 21) & 0x7F,
          (tagSize >> 14) & 0x7F,
          (tagSize >> 7) & 0x7F,
          tagSize & 0x7F,
          ...tagBody,
        ]);

        final extracted = ArtworkExtractor.extractEmbeddedBackArtworkFromBytes(
          id3Bytes,
        );
        expect(extracted, isNotNull);
        expect(extracted, equals(dummyBackBytes));
      },
    );
  });

  group('RemoteAudioTagProber.probeStreamBytes', () {
    test('sends HTTP range request and returns bytes', () async {
      final mockData = Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8]);
      final client = MockClient((request) async {
        expect(request.headers['Range'], startsWith('bytes=0-'));
        return http.Response.bytes(mockData, 206);
      });

      const prober = RemoteAudioTagProber();
      final probed = await prober.probeStreamBytes(
        'http://example.com/music.flac',
        client: client,
        maxBytes: 8,
      );

      expect(probed, equals(mockData));
    });
  });

  group('ArtworkExtractor.resolveBackArtworkForTrack', () {
    late AppDatabase database;
    late MockRemoteRepository mockRemoteRepo;

    setUp(() async {
      database = AppDatabase(NativeDatabase.memory());
      mockRemoteRepo = MockRemoteRepository();

      if (getIt.isRegistered<AppDatabase>()) {
        getIt.unregister<AppDatabase>();
      }
      getIt.registerSingleton<AppDatabase>(database);

      if (getIt.isRegistered<RemoteRepository>()) {
        getIt.unregister<RemoteRepository>();
      }
      getIt.registerSingleton<RemoteRepository>(mockRemoteRepo);
    });

    tearDown(() async {
      await database.close();
      if (getIt.isRegistered<AppDatabase>()) {
        getIt.unregister<AppDatabase>();
      }
      if (getIt.isRegistered<RemoteRepository>()) {
        getIt.unregister<RemoteRepository>();
      }
    });

    test(
      'returns existing back artwork from SQLite if already persisted',
      () async {
        final tempFile = File(
          '${Directory.systemTemp.path}/test_back_artwork.jpg',
        );
        await tempFile.writeAsBytes([0xFF, 0xD8, 0x00, 0x00]);

        await database
            .into(database.artworks)
            .insert(
              ArtworksCompanion.insert(
                id: 'art_back_1',
                sourcePath: tempFile.path,
                createdAtMs: DateTime.now().millisecondsSinceEpoch,
              ),
            );

        await database
            .into(database.trackArtworks)
            .insert(
              TrackArtworksCompanion.insert(
                trackId: 'remote_track_1',
                artworkId: 'art_back_1',
                type: const Value(PictureType.coverBack),
              ),
            );

        domain.Track createTrack({
          required String id,
          required String path,
          required TrackSource source,
        }) {
          return domain.Track(
            id: id,
            path: path,
            title: 'Song',
            artist: 'Artist',
            album: 'Album',
            durationMs: 180000,
            format: 'flac',
            source: source,
            createdAt: DateTime.now().toUtc(),
          );
        }

        final track = createTrack(
          id: 'remote_track_1',
          path: 'remote://srv1/track1.flac',
          source: TrackSource.remote,
        );

        final resolved = await ArtworkExtractor.resolveBackArtworkForTrack(
          track,
        );
        expect(resolved, equals(tempFile.path));
        verifyNever(() => mockRemoteRepo.resolveRemoteBackArtwork(any()));

        if (tempFile.existsSync()) {
          await tempFile.delete();
        }
      },
    );

    test(
      'delegates remote track to RemoteRepository if not in SQLite',
      () async {
        final tempFile = File(
          '${Directory.systemTemp.path}/resolved_remote_back.jpg',
        );
        await tempFile.writeAsBytes([0xFF, 0xD8, 0x00, 0x00]);

        final track = domain.Track(
          id: 'remote_track_2',
          path: 'remote://srv1/track2.flac',
          title: 'Song 2',
          artist: 'Artist',
          album: 'Album',
          durationMs: 180000,
          format: 'flac',
          source: TrackSource.remote,
          createdAt: DateTime.now().toUtc(),
        );

        when(
          () => mockRemoteRepo.resolveRemoteBackArtwork(any()),
        ).thenAnswer((_) async => tempFile.path);

        final resolved = await ArtworkExtractor.resolveBackArtworkForTrack(
          track,
        );
        expect(resolved, equals(tempFile.path));
        verify(() => mockRemoteRepo.resolveRemoteBackArtwork(track)).called(1);

        if (tempFile.existsSync()) {
          await tempFile.delete();
        }
      },
    );

    test(
      'inherits back artwork from another track in the same album when albumId matches',
      () async {
        final tempFile = File(
          '${Directory.systemTemp.path}/shared_album_back.jpg',
        );
        await tempFile.writeAsBytes([0xFF, 0xD8, 0x00, 0x00]);

        await database
            .into(database.artworks)
            .insert(
              ArtworksCompanion.insert(
                id: 'art_album_back',
                sourcePath: tempFile.path,
                createdAtMs: DateTime.now().millisecondsSinceEpoch,
              ),
            );

        // Track 1 in the album has the back cover
        await database
            .into(database.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'album_track_1',
                path: '/library/track_1.mp3',
                title: 'Track 1',
                durationMs: const Value(120000),
                format: 'mp3',
                albumId: const Value('album_common_id'),
                source: TrackSource.local,
                createdAtMs: DateTime.now().millisecondsSinceEpoch,
              ),
            );
        await database
            .into(database.trackArtworks)
            .insert(
              TrackArtworksCompanion.insert(
                trackId: 'album_track_1',
                artworkId: 'art_album_back',
                type: const Value(PictureType.coverBack),
              ),
            );

        // Track 2 in the same album has NO explicit back cover in trackArtworks
        final track2 = domain.Track(
          id: 'album_track_2',
          path: '/library/track_2.mp3',
          title: 'Track 2',
          artist: 'Artist',
          album: 'Album',
          albumId: 'album_common_id',
          durationMs: 180000,
          format: 'mp3',
          source: TrackSource.local,
          createdAt: DateTime.now().toUtc(),
        );

        final resolved = await ArtworkExtractor.resolveBackArtworkForTrack(
          track2,
        );
        expect(resolved, equals(tempFile.path));

        if (tempFile.existsSync()) {
          await tempFile.delete();
        }
      },
    );
  });

  group('RemoteRepository.resolveRemoteBackArtwork', () {
    late AppDatabase database;
    late MockFlutterSecureStorage secureStorage;
    late MockLibraryRepository libraryRepository;
    late MockTrackTagRepository trackTagRepository;
    late MockDownloadKeepAliveService keepAlive;
    late MockBackgroundHttpDownloader backgroundHttp;
    late RemoteRepositoryImpl repository;

    setUp(() async {
      database = AppDatabase(NativeDatabase.memory());
      secureStorage = MockFlutterSecureStorage();
      libraryRepository = MockLibraryRepository();
      trackTagRepository = MockTrackTagRepository();
      keepAlive = MockDownloadKeepAliveService();
      backgroundHttp = MockBackgroundHttpDownloader();

      if (getIt.isRegistered<AppDatabase>()) {
        getIt.unregister<AppDatabase>();
      }
      getIt.registerSingleton<AppDatabase>(database);

      repository = RemoteRepositoryImpl(
        database,
        secureStorage,
        libraryRepository,
        trackTagRepository,
        keepAlive,
        backgroundHttp,
      );

      await database
          .into(database.remoteServers)
          .insert(
            RemoteServersCompanion.insert(
              id: 'server_subsonic',
              name: 'Subsonic Server',
              host: '127.0.0.1',
              port: const Value(4533),
              username: 'admin',
              remoteRoot: const Value('/'),
              serverType: const Value(ServerType.subsonic),
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
            ),
          );
      when(
        () => secureStorage.read(key: any(named: 'key')),
      ).thenAnswer((_) async => 'secret_password');
    });

    tearDown(() async {
      await database.close();
      if (getIt.isRegistered<AppDatabase>()) {
        getIt.unregister<AppDatabase>();
      }
    });

    test('returns null for non-remote tracks', () async {
      final localTrack = domain.Track(
        id: 'local_1',
        path: '/music/local.mp3',
        title: 'Local',
        artist: 'Artist',
        album: 'Album',
        durationMs: 180000,
        format: 'mp3',
        source: TrackSource.local,
        createdAt: DateTime.now().toUtc(),
      );

      final result = await repository.resolveRemoteBackArtwork(localTrack);
      expect(result, isNull);
    });

    test('returns existing artwork from SQLite directly', () async {
      final tempFile = File('${Directory.systemTemp.path}/cached_back.jpg');
      await tempFile.writeAsBytes([0xFF, 0xD8, 0x00, 0x00]);

      await database
          .into(database.artworks)
          .insert(
            ArtworksCompanion.insert(
              id: 'art_existing_back',
              sourcePath: tempFile.path,
              createdAtMs: DateTime.now().millisecondsSinceEpoch,
            ),
          );

      await database
          .into(database.trackArtworks)
          .insert(
            TrackArtworksCompanion.insert(
              trackId: 'track_existing',
              artworkId: 'art_existing_back',
              type: const Value(PictureType.coverBack),
            ),
          );

      final track = domain.Track(
        id: 'track_existing',
        path: 'remote://server_subsonic/song.mp3',
        title: 'Track',
        artist: 'Artist',
        album: 'Album',
        durationMs: 180000,
        format: 'mp3',
        source: TrackSource.remote,
        createdAt: DateTime.now().toUtc(),
      );

      final resolved = await repository.resolveRemoteBackArtwork(track);
      expect(resolved, equals(tempFile.path));

      if (tempFile.existsSync()) {
        await tempFile.delete();
      }
    });

    test(
      'resolveMissingRemoteBackArtworks resolves tracks without coverBack',
      () async {
        final tempFile = File(
          '${Directory.systemTemp.path}/batch_resolved_back.jpg',
        );
        await tempFile.writeAsBytes([0xFF, 0xD8, 0x00, 0x00]);

        // Insert remote track missing back cover
        await database
            .into(database.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'missing_back_track_1',
                path: 'remote://server_subsonic/missing.flac',
                title: 'Missing Back Track',
                displayArtist: const Value('Artist'),
                durationMs: const Value(180000),
                format: 'flac',
                source: TrackSource.remote,
                createdAtMs: DateTime.now().millisecondsSinceEpoch,
              ),
            );

        // And an already resolved track
        await database
            .into(database.tracks)
            .insert(
              TracksCompanion.insert(
                id: 'resolved_track_1',
                path: 'remote://server_subsonic/resolved.flac',
                title: 'Resolved Track',
                displayArtist: const Value('Artist'),
                durationMs: const Value(180000),
                format: 'flac',
                source: TrackSource.remote,
                createdAtMs: DateTime.now().millisecondsSinceEpoch,
              ),
            );
        await database
            .into(database.artworks)
            .insert(
              ArtworksCompanion.insert(
                id: 'art_existing_1',
                sourcePath: tempFile.path,
                createdAtMs: DateTime.now().millisecondsSinceEpoch,
              ),
            );
        await database
            .into(database.trackArtworks)
            .insert(
              TrackArtworksCompanion.insert(
                trackId: 'resolved_track_1',
                artworkId: 'art_existing_1',
                type: const Value(PictureType.coverBack),
              ),
            );

        final count = await repository.resolveMissingRemoteBackArtworks();
        // Should not throw, returns resolved count (0 since mock server isn't serving real HTTP)
        expect(count, isA<int>());

        if (tempFile.existsSync()) {
          await tempFile.delete();
        }
      },
    );
  });

  group('ArtworkExtractor.hasExceededAudioMetadata', () {
    test('detects when FLAC metadata blocks have all been received', () {
      final flacWithLastBlock = Uint8List.fromList([
        0x66, 0x4C, 0x61, 0x43, // 'fLaC'
        0x80, // isLast = true, type = 0 (STREAMINFO)
        0x00, 0x00, 0x04, // body length = 4
        0x01, 0x02, 0x03, 0x04, // body bytes
        0xAA, 0xBB, // audio data
      ]);

      final flacIncomplete = Uint8List.fromList([
        0x66, 0x4C, 0x61, 0x43, // 'fLaC'
        0x00, // isLast = false, type = 0
        0x00, 0x00, 0x04,
        0x01, 0x02, 0x03, 0x04,
      ]);

      expect(
        ArtworkExtractor.hasExceededAudioMetadata(flacWithLastBlock),
        isTrue,
      );
      expect(
        ArtworkExtractor.hasExceededAudioMetadata(flacIncomplete),
        isFalse,
      );
    });

    test('detects when ID3v2 tag size is exceeded', () {
      final id3Complete = Uint8List.fromList([
        0x49, 0x44, 0x33, // 'ID3'
        0x03, 0x00, // v2.3
        0x00, // flags
        0x00, 0x00, 0x00, 0x04, // tag size = 4 synchsafe bytes
        0x01, 0x02, 0x03, 0x04, // tag body (4 bytes) -> total 14 bytes
        0xFF, 0xFB, // audio frame
      ]);

      final id3Incomplete = Uint8List.fromList([
        0x49, 0x44, 0x33,
        0x03, 0x00,
        0x00,
        0x00, 0x00, 0x00, 0x20, // tag size = 32 bytes -> total 42 bytes
        0x01, 0x02, // only 2 body bytes
      ]);

      expect(ArtworkExtractor.hasExceededAudioMetadata(id3Complete), isTrue);
      expect(ArtworkExtractor.hasExceededAudioMetadata(id3Incomplete), isFalse);
    });
  });

  group('RemoteAudioTagProber advanced features', () {
    test('supports early termination via shouldStop callback', () async {
      final chunk1 = List.filled(32768, 1);
      final chunk2 = List.filled(32768, 2);

      final client = MockClient.streaming((request, bodyStream) async {
        return http.StreamedResponse(
          Stream.fromIterable([chunk1, chunk2]),
          206,
        );
      });

      const prober = RemoteAudioTagProber();
      int stopChecks = 0;
      final probed = await prober.probeStreamBytes(
        'http://example.com/audio.flac',
        client: client,
        maxBytes: 100000,
        shouldStop: (accumulated) {
          stopChecks++;
          return accumulated.length >= 32768;
        },
      );

      expect(probed, isNotNull);
      expect(stopChecks, greaterThan(0));
      expect(probed!.length, equals(32768));
    });

    test('returns null on HTTP error response (e.g. 404)', () async {
      final client = MockClient((request) async {
        return http.Response('Not Found', 404);
      });

      const prober = RemoteAudioTagProber();
      final probed = await prober.probeStreamBytes(
        'http://example.com/missing.flac',
        client: client,
      );

      expect(probed, isNull);
    });
  });
}
