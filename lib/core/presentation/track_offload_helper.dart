// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Returns `true` if a track with [path], [remotePath], and [isPodcast] was
/// downloaded from a remote source and can be offloaded back to remote streaming.
bool canOffloadTrack({
  required String path,
  required String? remotePath,
  required bool isPodcast,
  required List<DownloadJob> jobs,
}) {
  if (isPodcast ||
      path.isEmpty ||
      path.startsWith('remote://') ||
      path.startsWith('http://') ||
      path.startsWith('https://')) {
    return false;
  }
  if (remotePath != null && remotePath.isNotEmpty) {
    return true;
  }
  return jobs.any(
    (j) => j.status == DownloadStatus.completed && j.localPath == path,
  );
}

/// Offloads [trackIds] via [LibraryRepository] (or [LibraryBloc] fallback),
/// updates active player/playlist state, and displays a confirmation snackbar.
Future<void> offloadTracksWithFeedback(
  BuildContext context, {
  required List<String> trackIds,
  String? singleTrackTitle,
  String? playlistId,
}) async {
  if (trackIds.isEmpty) return;

  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  PlayerBloc? playerBloc;
  LibraryBloc? libraryBloc;
  PlaylistBloc? playlistBloc;
  try {
    playerBloc = context.read<PlayerBloc>();
  } catch (_) {}
  try {
    libraryBloc = context.read<LibraryBloc>();
  } catch (_) {}
  if (playlistId != null && playlistId.isNotEmpty) {
    try {
      playlistBloc = context.read<PlaylistBloc>();
    } catch (_) {}
  }

  if (getIt.isRegistered<LibraryRepository>()) {
    final showProgressSnackBar = trackIds.length > 10;
    if (showProgressSnackBar) {
      messenger?.hideCurrentSnackBar();
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.offloadingTracksCount(trackIds.length))),
      );
    }
    final result = await getIt<LibraryRepository>().offloadTracks(trackIds);
    result.fold(
      onSuccess: (offloadedTracks) {
        if (showProgressSnackBar) {
          messenger?.hideCurrentSnackBar();
        }
        if (offloadedTracks.isEmpty) return;
        playerBloc?.add(PlayerTracksUpdated(offloadedTracks));
        if (playlistId != null && playlistId.isNotEmpty) {
          playlistBloc?.add(PlaylistWatchTracks(playlistId));
        }
        final message =
            (singleTrackTitle != null && offloadedTracks.length == 1)
            ? l10n.trackOffloaded(singleTrackTitle)
            : l10n.offloadedTracksCount(offloadedTracks.length);
        messenger?.showSnackBar(SnackBar(content: Text(message)));
      },
      onFailure: (failure) {
        if (showProgressSnackBar) {
          messenger?.hideCurrentSnackBar();
        }
        messenger?.showSnackBar(SnackBar(content: Text(failure.message)));
      },
    );
  } else {
    libraryBloc?.add(LibraryTracksOffloaded(trackIds));
    final message = (singleTrackTitle != null && trackIds.length == 1)
        ? l10n.trackOffloaded(singleTrackTitle)
        : l10n.offloadedTracksCount(trackIds.length);
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }
}
