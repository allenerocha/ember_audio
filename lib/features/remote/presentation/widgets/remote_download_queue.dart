// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Bottom (or inline) download queue using the same [LinearProgressIndicator]
/// style as remote directory navigation.
class RemoteDownloadQueue extends StatelessWidget {
  /// Creates a download queue for [jobs].
  const RemoteDownloadQueue({
    super.key,
    required this.jobs,
    this.compact = false,
  });

  /// Jobs to display.
  final List<DownloadJob> jobs;

  /// When true, caps height for use as a bottom sheet-style panel.
  final bool compact;

  /// Active / failed jobs suitable for a live queue panel.
  static List<DownloadJob> activeJobs(List<DownloadJob> jobs) {
    return jobs
        .where(
          (j) =>
              j.status == .running ||
              j.status == .queued ||
              j.status == .failed,
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final list = activeJobs(jobs);
    if (list.isEmpty) {
      return const SizedBox.shrink();
    }

    final content = ListView.separated(
      shrinkWrap: compact,
      physics: compact ? const NeverScrollableScrollPhysics() : null,
      itemCount: list.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        return RemoteDownloadJobTile(job: list[index], l10n: l10n);
      },
    );

    if (compact) {
      return Container(
        constraints: const BoxConstraints(maxHeight: 220),
        child: SingleChildScrollView(child: content),
      );
    }

    return content;
  }
}

/// Single tile showing a download job.
class RemoteDownloadJobTile extends StatelessWidget {
  /// Creates a tile for [job].
  const RemoteDownloadJobTile({
    super.key,
    required this.job,
    required this.l10n,
  });

  /// The job.
  final DownloadJob job;

  /// Localization.
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RemoteBloc>();
    final title = job.title;

    return ListTile(
      dense: true,
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (job.status == .running) ...[
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: job.progress > 0 ? job.progress.clamp(0.0, 1.0) : null,
            ),
            const SizedBox(height: 2),
            Text(
              // ignore: avoid_hardcoded_text
              job.progress > 0 ? '${(job.progress * 100).round()}%' : '…',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ] else if (job.status == .queued)
            Text(l10n.queued, style: Theme.of(context).textTheme.labelSmall)
          else if (job.status == .completed)
            Text(
              l10n.statusCompleted,
              style: Theme.of(context).textTheme.labelSmall,
            )
          else if (job.status == .failed)
            Text(
              job.errorMessage ?? l10n.statusFailed,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (job.status == .failed)
            IconButton(
              icon: const Icon(Icons.refresh, size: 20),
              tooltip: l10n.retry,
              onPressed: () => bloc.add(RemoteRetryDownloadRequested(job.id)),
            ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            tooltip: l10n.cancel,
            onPressed: () => bloc.add(RemoteCancelDownloadRequested(job.id)),
          ),
        ],
      ),
    );
  }
}

/// Preview of RemoteDownloadQueue with mock download jobs.
@ComponentPreview(name: 'RemoteDownloadQueue Preview')
Widget remoteDownloadQueuePreview() {
  final now = DateTime.now();
  final mockJobs = [
    DownloadJob(
      id: 'j1',
      serverId: 'srv1',
      remotePath: '/music/album1/track1.flac',
      localPath: '/local/track1.flac',
      status: DownloadStatus.running,
      progress: 0.5,
      retryCount: 0,
      createdAt: now,
      updatedAt: now,
    ),
    DownloadJob(
      id: 'j2',
      serverId: 'srv1',
      remotePath: '/music/album1/track2.flac',
      localPath: '/local/track2.flac',
      status: DownloadStatus.queued,
      progress: 0.0,
      retryCount: 0,
      createdAt: now,
      updatedAt: now,
    ),
  ];
  return SizedBox(
    height: 240,
    child: RemoteDownloadQueue(jobs: mockJobs, compact: true),
  );
}
