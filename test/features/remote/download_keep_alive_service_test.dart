// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/remote/data/services/download_keep_alive_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DownloadKeepAliveService service;
  late List<MethodCall> keepAliveChannelCalls;

  setUp(() {
    DownloadKeepAliveService.debugOverrideSupportsKeepAlive = true;
    DownloadKeepAliveService.debugOverrideIsIOS = true;

    keepAliveChannelCalls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.emberaudio.ember/keep_alive'),
          (call) async {
            keepAliveChannelCalls.add(call);
            return true;
          },
        );

    service = DownloadKeepAliveService();
  });

  tearDown(() {
    DownloadKeepAliveService.debugOverrideSupportsKeepAlive = null;
    DownloadKeepAliveService.debugOverrideIsIOS = null;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.emberaudio.ember/keep_alive'),
          null,
        );
  });

  test(
    'acquire invokes beginBackgroundTask on iOS and keeps alive across rapid acquire/release',
    () async {
      await service.acquire(title: 'Song 1', body: 'Progress');
      expect(
        keepAliveChannelCalls.where((c) => c.method == 'beginBackgroundTask'),
        isNotEmpty,
      );

      // Release after Song 1 finishes
      await service.release();
      // endBackgroundTask should not be called immediately due to 3-second grace period
      expect(
        keepAliveChannelCalls.where((c) => c.method == 'endBackgroundTask'),
        isEmpty,
      );

      // Acquire next song within grace period
      await service.acquire(title: 'Song 2', body: 'Progress');
      // Still not ended
      expect(
        keepAliveChannelCalls.where((c) => c.method == 'endBackgroundTask'),
        isEmpty,
      );
    },
  );
}
