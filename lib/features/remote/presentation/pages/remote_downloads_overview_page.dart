// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

class RemoteDownloadsOverviewPage extends StatefulWidget {
  const RemoteDownloadsOverviewPage({super.key});

  @override
  State<RemoteDownloadsOverviewPage> createState() =>
      _RemoteDownloadsOverviewPageState();
}

class _RemoteDownloadsOverviewPageState
    extends State<RemoteDownloadsOverviewPage> {
  final GlobalKey _downloadsStatusKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.remoteDownloads,
      showcaseKeys: [_downloadsStatusKey],
      builder: (showcaseContext) => BlocBuilder<RemoteBloc, RemoteState>(
        builder: (context, state) {
          final runningJobs = state.jobs
              .where((j) => j.status == .running)
              .toList();
          final queuedJobs = state.jobs
              .where((j) => j.status == .queued)
              .toList();
          final failedJobs = state.jobs
              .where((j) => j.status == .failed)
              .toList();
          final completedJobs = state.jobs
              .where((j) => j.status == .completed)
              .toList();

          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.downloads),
              actions: [
                if (completedJobs.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear_all),
                    tooltip: l10n.clearDownloadCache,
                    onPressed: () {
                      context.read<RemoteBloc>().add(
                        const RemoteClearCompletedDownloadsRequested(),
                      );
                    },
                  ),
              ],
            ),
            body: AppShowcase(
              showcaseKey: _downloadsStatusKey,
              title: l10n.downloads,
              description: l10n.showcaseRemoteDownloadsDesc,
              child: state.jobs.isEmpty
                  ? Center(child: Text(l10n.noDownloads))
                  : ListView(
                      children: [
                        if (runningJobs.isNotEmpty) ...[
                          _HeaderTile(
                            title: l10n.statusRunning,
                            count: runningJobs.length,
                          ),
                          ...runningJobs.map((j) => _JobTile(job: j)),
                        ],
                        if (queuedJobs.isNotEmpty) ...[
                          _HeaderTile(
                            title: l10n.statusQueued,
                            count: queuedJobs.length,
                          ),
                          ...queuedJobs.map((j) => _JobTile(job: j)),
                        ],
                        if (failedJobs.isNotEmpty) ...[
                          _HeaderTile(
                            title: l10n.statusFailed,
                            count: failedJobs.length,
                          ),
                          ...failedJobs.map((j) => _JobTile(job: j)),
                        ],
                        if (completedJobs.isNotEmpty) ...[
                          _HeaderTile(
                            title: l10n.statusCompleted,
                            count: completedJobs.length,
                          ),
                          ...completedJobs.map((j) => _JobTile(job: j)),
                        ],
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}

class _HeaderTile extends StatelessWidget {
  const _HeaderTile({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Semantics(
        header: true,
        child: Text(
          // ignore: avoid_hardcoded_text
          '$title ($count)',
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
    );
  }
}

class _JobTile extends StatelessWidget {
  const _JobTile({required this.job});

  final DownloadJob job;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filename = job.title;

    Widget trailing;
    if (job.status == .running || job.status == .queued) {
      trailing = IconButton(
        icon: const Icon(Icons.cancel_outlined),
        tooltip: l10n.cancel,
        onPressed: () {
          context.read<RemoteBloc>().add(RemoteCancelDownloadRequested(job.id));
        },
      );
    } else if (job.status == .failed) {
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.retry,
            onPressed: () {
              context.read<RemoteBloc>().add(
                RemoteRetryDownloadRequested(job.id),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: l10n.delete,
            onPressed: () {
              context.read<RemoteBloc>().add(
                RemoteCancelDownloadRequested(job.id),
              );
            },
          ),
        ],
      );
    } else {
      trailing = Icon(
        Icons.check_circle_outline,
        color: Colors.green,
        semanticLabel: l10n.downloadComplete,
      );
    }

    return ListTile(
      title: Text(filename),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (job.status == .running) ...[
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: job.progress > 0 ? job.progress : null,
            ),
            const SizedBox(height: 4),
            // ignore: avoid_hardcoded_text
            Text(job.progress > 0 ? '${(job.progress * 100).toInt()}%' : '…'),
          ] else if (job.status == .failed && job.errorMessage != null) ...[
            Text(
              job.errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      trailing: trailing,
    );
  }
}

/// Preview of RemoteDownloadsOverviewPage UI.
@PagePreview(name: 'RemoteDownloadsOverviewPage Preview')
Widget remoteDownloadsOverviewPagePreview() {
  return Scaffold(
    appBar: AppBar(title: const Text('Downloads')),
    body: ListView(
      children: const [
        ListTile(
          title: Text('Track01.flac'),
          subtitle: Text('Completed'),
          trailing: Icon(Icons.check_circle, color: Colors.green),
        ),
        ListTile(
          title: Text('Track02.flac'),
          subtitle: Text('Downloading 65%'),
          trailing: Icon(Icons.pause),
        ),
      ],
    ),
  );
}
