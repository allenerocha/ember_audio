// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';
import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:share_handler/share_handler.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:injectable/injectable.dart';

/// Extensions recognized as LRC lyrics files.
const Set<String> _lrcExtensions = {'lrc', 'txt'};

/// Returns `true` when [path] has a lyrics file extension.
bool isLrcFile(String path) {
  final ext = p.extension(path).toLowerCase().replaceFirst('.', '');
  return _lrcExtensions.contains(ext);
}

/// Handles shared media intents from other apps.
///
/// Audio files are imported into the library and played.
/// LRC lyrics files are staged and emitted on [pendingLrcFileStream] so the
/// UI can present a track picker for assignment.
@lazySingleton
class ShareIntentService {
  ShareIntentService(this._libraryRepository, this._playerBloc);

  final LibraryRepository _libraryRepository;
  final PlayerBloc _playerBloc;
  StreamSubscription<SharedMedia>? _intentSub;

  final StreamController<String> _pendingLrcController =
      StreamController<String>.broadcast();

  /// Emits the staged LRC file path when a lyrics file is shared from another
  /// app. The UI layer listens to this stream to push the track picker page.
  Stream<String> get pendingLrcFileStream => _pendingLrcController.stream;

  void start() {
    final handler = ShareHandler.instance;

    _intentSub = handler.sharedMediaStream.listen(
      (media) => _handleSharedMedia(media),
      onError: (error, stack) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'ShareIntentService stream error',
        );
      },
    );

    handler.getInitialSharedMedia().then((media) {
      if (media != null) {
        _handleSharedMedia(media);
        handler.resetInitialSharedMedia();
      }
    });
  }

  Future<void> _handleSharedMedia(SharedMedia media) async {
    final attachments = media.attachments;
    if (attachments == null || attachments.isEmpty) return;

    final audioPaths = <String>[];
    try {
      final docs = await getApplicationDocumentsDirectory();
      final shareDir = Directory(p.join(docs.path, 'shares'));
      if (!shareDir.existsSync()) {
        await shareDir.create(recursive: true);
      }

      for (final attachment in attachments) {
        final path = attachment?.path;
        if (path == null || path.isEmpty) continue;

        final sourceFile = File(Uri.decodeComponent(Uri.parse(path).path));
        if (!sourceFile.existsSync()) continue;

        final destPath = p.join(shareDir.path, p.basename(sourceFile.path));
        final destFile = File(destPath);
        if (destFile.existsSync()) {
          await destFile.delete();
        }

        await sourceFile.copy(destPath);

        if (isLrcFile(destPath)) {
          _pendingLrcController.add(destPath);
        } else if (MediaFormats.isSupported(p.extension(destPath))) {
          audioPaths.add(destPath);
        }
      }

      if (audioPaths.isNotEmpty) {
        final result = await _libraryRepository.importPaths(audioPaths);
        result.fold(
          onFailure: (_) {},
          onSuccess: (tracks) {
            if (tracks.isNotEmpty) {
              _playerBloc.add(PlayerPlayTracks(tracks));
            }
          },
        );
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: '_handleSharedMedia failed',
      );
    }
  }

  void dispose() {
    _intentSub?.cancel();
    _pendingLrcController.close();
  }
}
