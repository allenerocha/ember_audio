// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart';
import 'package:ember_audio/features/remote/data/services/download_progress_service.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository {}

class _MockDownloadKeepAliveService extends Mock
    implements DownloadKeepAliveService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockSettingsRepository settingsRepository;
  late _MockDownloadKeepAliveService keepAliveService;
  late List<MethodCall> channelCalls;

  setUp(() {
    settingsRepository = _MockSettingsRepository();
    keepAliveService = _MockDownloadKeepAliveService();
    channelCalls = [];

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.emberaudio.ember/download_activity'),
          (call) async {
            channelCalls.add(call);
            return true;
          },
        );

    when(
      () => keepAliveService.updateNotification(
        title: any(named: 'title'),
        body: any(named: 'body'),
      ),
    ).thenAnswer((_) async {});

    when(
      () => settingsRepository.getSettings(),
    ).thenAnswer((_) async => const Success(PlayerSettingsEntity.defaults));
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.emberaudio.ember/download_activity'),
          null,
        );
  });

  test(
    'notifications mode updates keepAlive notification with progress',
    () async {
      when(() => settingsRepository.watchSettings()).thenAnswer(
        (_) => Stream.value(
          PlayerSettingsEntity.defaults.copyWith(
            downloadNotificationsEnabled: true,
            downloadNotificationStyle: DownloadNotificationStyle.notifications,
          ),
        ),
      );

      final service = DownloadProgressService(
        settingsRepository,
        keepAliveService,
      );
      await Future<void>.delayed(Duration.zero);

      await service.updateProgress(
        id: 'job_1',
        title: 'My Song',
        progress: 0.45,
      );

      verify(
        () => keepAliveService.updateNotification(
          title: 'Downloading My Song',
          body: '45%',
        ),
      ).called(1);
      expect(channelCalls, isEmpty);
    },
  );

  test(
    'liveActivities mode dispatches method channel update with progress',
    () async {
      when(() => settingsRepository.watchSettings()).thenAnswer(
        (_) => Stream.value(
          PlayerSettingsEntity.defaults.copyWith(
            downloadNotificationsEnabled: true,
            downloadNotificationStyle: DownloadNotificationStyle.liveActivities,
          ),
        ),
      );

      final service = DownloadProgressService(
        settingsRepository,
        keepAliveService,
      );
      await Future<void>.delayed(Duration.zero);

      await service.updateProgress(
        id: 'job_2',
        title: 'Live Song',
        progress: 0.75,
      );

      expect(channelCalls, hasLength(1));
      expect(channelCalls.first.method, 'update');
      expect(channelCalls.first.arguments, {
        'id': 'job_2',
        'title': 'Live Song',
        'progress': 0.75,
        'status': '75% · Downloading',
      });

      await service.endProgress(id: 'job_2');
      expect(channelCalls, hasLength(2));
      expect(channelCalls.last.method, 'stop');
      expect(channelCalls.last.arguments, {'id': 'job_2'});
    },
  );

  test(
    'disabled notifications suppresses both notifications and live activities',
    () async {
      when(() => settingsRepository.watchSettings()).thenAnswer(
        (_) => Stream.value(
          PlayerSettingsEntity.defaults.copyWith(
            downloadNotificationsEnabled: false,
          ),
        ),
      );

      final service = DownloadProgressService(
        settingsRepository,
        keepAliveService,
      );
      await Future<void>.delayed(Duration.zero);

      await service.updateProgress(
        id: 'job_3',
        title: 'Silent Song',
        progress: 0.3,
      );

      verifyNever(
        () => keepAliveService.updateNotification(
          title: any(named: 'title'),
          body: any(named: 'body'),
        ),
      );
      expect(channelCalls, isEmpty);
    },
  );
}
