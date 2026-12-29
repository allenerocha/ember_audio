// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Snapshot of an active (`running` or `queued`) download for a track or episode.
typedef ActiveTrackDownload = ({DownloadStatus status, double progress});

/// Canonicalizes typed remote paths (`id:...` / `item:...`) by stripping trailing
/// file extensions so transcoded downloads match their remote placeholder tracks.
String _canonicalRemotePathKey(String remotePath) {
  final trimmed = remotePath.trim();
  if (trimmed.startsWith('id:') || trimmed.startsWith('item:')) {
    final dotIdx = trimmed.lastIndexOf('.');
    if (dotIdx > trimmed.indexOf(':')) {
      return trimmed.substring(0, dotIdx);
    }
  }
  return trimmed;
}

/// Resolves the active (`running` or `queued`) download snapshot for a track or
/// podcast episode from [jobs].
///
/// **Purpose**: Maps a track's remote server path or RSS episode identifier to
/// its active download progress so track lists can replace the cloud icon with
/// a determinate or indeterminate progress spinner.
///
/// **Inputs**:
/// - [jobs]: Current list of [DownloadJob]s from [RemoteState].
/// - [remoteDetails]: Optional `(serverId, remotePath)` tuple for remote tracks.
/// - [trackId]: Optional track ID (if prefixed with `rss_ep_`, also matches
///   `rss_dl_<episodeId>` jobs).
/// - [jobId]: Optional explicit [DownloadJob.id] (e.g. `rss_dl_<episodeId>`).
///
/// **Outputs**: An [ActiveTrackDownload] record when a matching `running` or
/// `queued` job exists, or `null` otherwise. Prefers `running` over `queued`
/// and forces `progress: 0.0` for `queued` jobs so queued spinners always spin
/// indefinitely.
ActiveTrackDownload? findActiveDownloadForTrack(
  List<DownloadJob> jobs, {
  (String, String)? remoteDetails,
  String? trackId,
  String? jobId,
}) {
  final String? resolvedJobId;
  if (jobId != null && jobId.isNotEmpty) {
    resolvedJobId = jobId;
  } else if (trackId != null && trackId.startsWith('rss_ep_')) {
    resolvedJobId = 'rss_dl_${trackId.substring('rss_ep_'.length)}';
  } else {
    resolvedJobId = null;
  }

  if (remoteDetails == null && resolvedJobId == null) {
    return null;
  }

  final String? serverId = remoteDetails?.$1;
  final String? remotePath = remoteDetails?.$2;
  final String? canonicalRemoteKey = remotePath != null
      ? _canonicalRemotePathKey(remotePath)
      : null;
  final bool hasTypedRemoteKey =
      canonicalRemoteKey != null &&
      (canonicalRemoteKey.startsWith('id:') ||
          canonicalRemoteKey.startsWith('item:'));

  var hasQueuedMatch = false;

  for (final job in jobs) {
    if (job.status != DownloadStatus.running &&
        job.status != DownloadStatus.queued) {
      continue;
    }

    final matchesJobId = resolvedJobId != null && job.id == resolvedJobId;
    final matchesRemotePath =
        serverId != null &&
        remotePath != null &&
        job.serverId == serverId &&
        (job.remotePath == remotePath ||
            (hasTypedRemoteKey &&
                _canonicalRemotePathKey(job.remotePath) == canonicalRemoteKey));

    if (!matchesJobId && !matchesRemotePath) {
      continue;
    }

    if (job.status == DownloadStatus.running) {
      return (
        status: DownloadStatus.running,
        progress: job.progress.clamp(0.0, 1.0),
      );
    }

    hasQueuedMatch = true;
  }

  if (hasQueuedMatch) {
    return (status: DownloadStatus.queued, progress: 0.0);
  }

  return null;
}

/// Displays a track or episode's storage/download status icon in list rows.
///
/// Replaces the remote cloud icon with a [CircularProgressIndicator] while the
/// item is actively downloading (determinate progress when known) or queued
/// (indeterminate spinner). Uses [BlocSelector] scoped to this leaf widget so
/// only the actively downloading row rebuilds on progress updates.
class TrackDownloadStatusIcon extends StatelessWidget {
  /// Creates a download status icon for a track or podcast episode.
  const TrackDownloadStatusIcon({
    super.key,
    required this.isRemote,
    this.isUnavailableOffline = false,
    this.remoteDetails,
    this.trackId,
    this.jobId,
    this.size = 16.0,
    this.strokeWidth = 2.0,
  });

  /// Whether the track/episode is currently remote-only (not saved locally).
  final bool isRemote;

  /// Whether the remote track is currently unavailable because the device is
  /// offline (or restricted to offline-only playback) and the track is uncached.
  final bool isUnavailableOffline;

  /// Optional `(serverId, remotePath)` tuple identifying a remote track.
  final (String, String)? remoteDetails;

  /// Optional track ID (used to match RSS episode tracks in playlists).
  final String? trackId;

  /// Optional explicit [DownloadJob.id] (e.g. `rss_dl_<episodeId>`).
  final String? jobId;

  /// Icon and spinner width/height in logical pixels.
  final double size;

  /// Stroke width for the progress indicator.
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    if (!isRemote) {
      return _TrackDownloadStatusGraphic(
        isRemote: false,
        isUnavailableOffline: false,
        activeDownload: null,
        size: size,
        strokeWidth: strokeWidth,
      );
    }

    RemoteBloc? remoteBloc;
    try {
      remoteBloc = BlocProvider.of<RemoteBloc>(context, listen: false);
    } on Object {
      remoteBloc = null;
    }

    if (remoteBloc == null) {
      return _TrackDownloadStatusGraphic(
        isRemote: true,
        isUnavailableOffline: isUnavailableOffline,
        activeDownload: null,
        size: size,
        strokeWidth: strokeWidth,
      );
    }

    return BlocSelector<RemoteBloc, RemoteState, ActiveTrackDownload?>(
      bloc: remoteBloc,
      selector: (state) => findActiveDownloadForTrack(
        state.jobs,
        remoteDetails: remoteDetails,
        trackId: trackId,
        jobId: jobId,
      ),
      builder: (context, activeDownload) {
        return _TrackDownloadStatusGraphic(
          isRemote: true,
          isUnavailableOffline: isUnavailableOffline,
          activeDownload: activeDownload,
          size: size,
          strokeWidth: strokeWidth,
        );
      },
    );
  }
}

class _TrackDownloadStatusGraphic extends StatelessWidget {
  const _TrackDownloadStatusGraphic({
    required this.isRemote,
    required this.isUnavailableOffline,
    required this.activeDownload,
    required this.size,
    required this.strokeWidth,
  });

  final bool isRemote;
  final bool isUnavailableOffline;
  final ActiveTrackDownload? activeDownload;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final colorScheme = Theme.of(context).colorScheme;

    final download = activeDownload;
    if (download != null) {
      if (download.status == DownloadStatus.running) {
        final clamped = download.progress.clamp(0.0, 1.0);
        // Servers such as Subsonic may omit Content-Length; keep spinning
        // indefinitely until real byte progress arrives.
        final isDeterminate = clamped > 0.0;
        final percent = (clamped * 100).round();
        final tooltipMessage =
            l10n?.downloadProgressPercent('$percent') ??
            '$percent% · Downloading';

        return Tooltip(
          message: tooltipMessage,
          child: SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: isDeterminate ? clamped : null,
              strokeWidth: strokeWidth,
              semanticsLabel: tooltipMessage,
              semanticsValue: isDeterminate ? '$percent%' : null,
            ),
          ),
        );
      }

      final queuedLabel = l10n?.queued ?? 'Queued';
      return Tooltip(
        message: queuedLabel,
        child: SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            value: null,
            strokeWidth: strokeWidth,
            semanticsLabel: queuedLabel,
          ),
        ),
      );
    }

    if (isUnavailableOffline) {
      return Tooltip(
        message: l10n?.notAvailableOffline ?? 'Not available offline',
        child: Icon(Icons.cloud_off, size: size, color: Colors.redAccent),
      );
    }

    if (isRemote) {
      return Tooltip(
        message: l10n?.remoteLocation ?? 'Stored on remote server',
        child: Icon(
          Icons.cloud,
          size: size,
          color: colorScheme.onSurfaceVariant,
        ),
      );
    }

    return Tooltip(
      message: l10n?.savedLocally ?? 'Saved on device',
      child: Icon(
        Icons.download_for_offline,
        size: size,
        color: colorScheme.primary,
      ),
    );
  }
}

/// Preview of [TrackDownloadStatusIcon] across its storage and download states.
@ComponentPreview(name: 'TrackDownloadStatusIcon - States')
Widget trackDownloadStatusIconStatesPreview() {
  return const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _TrackDownloadStatusGraphic(
        isRemote: false,
        isUnavailableOffline: false,
        activeDownload: null,
        size: 16,
        strokeWidth: 2,
      ),
      SizedBox(width: 12),
      _TrackDownloadStatusGraphic(
        isRemote: true,
        isUnavailableOffline: false,
        activeDownload: null,
        size: 16,
        strokeWidth: 2,
      ),
      SizedBox(width: 12),
      _TrackDownloadStatusGraphic(
        isRemote: true,
        isUnavailableOffline: true,
        activeDownload: null,
        size: 16,
        strokeWidth: 2,
      ),
      SizedBox(width: 12),
      _TrackDownloadStatusGraphic(
        isRemote: true,
        isUnavailableOffline: false,
        activeDownload: (status: DownloadStatus.queued, progress: 0.0),
        size: 16,
        strokeWidth: 2,
      ),
      SizedBox(width: 12),
      _TrackDownloadStatusGraphic(
        isRemote: true,
        isUnavailableOffline: false,
        activeDownload: (status: DownloadStatus.running, progress: 0.65),
        size: 16,
        strokeWidth: 2,
      ),
    ],
  );
}
