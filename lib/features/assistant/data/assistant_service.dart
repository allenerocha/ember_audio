// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:ember_audio/features/assistant/data/assistant_media_search_service.dart';

/// Platform bridge service that listens for native Siri and Google Assistant
/// commands over [MethodChannel] and dispatches them to [AssistantMediaSearchService].
///
/// **Inputs**:
/// - MethodChannel calls (`playFromSearch`) with query parameters.
///
/// **Outputs**:
/// - Returns `bool` success state to native platform callers.
@lazySingleton
class AssistantService {
  /// Creates the platform assistant service.
  AssistantService(this._searchService);

  final AssistantMediaSearchService _searchService;
  static const MethodChannel _channel = MethodChannel(
    'com.emberaudio.ember/assistant',
  );

  /// Registers the method channel handler.
  void start() {
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'playFromSearch':
        final args = call.arguments as Map<dynamic, dynamic>? ?? {};
        final query = (args['query'] as String?) ?? '';
        final mediaType = args['mediaType'] as String?;
        final artist = args['artist'] as String?;
        final album = args['album'] as String?;
        final playlist = args['playlist'] as String?;
        final title = args['title'] as String?;

        return await _searchService.playFromSearch(
          query: query,
          mediaType: mediaType,
          artist: artist,
          album: album,
          playlist: playlist,
          title: title,
        );
      default:
        throw MissingPluginException('Unimplemented method ${call.method}');
    }
  }
}
