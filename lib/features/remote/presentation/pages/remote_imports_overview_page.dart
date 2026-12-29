// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

/// Overview page showing live remote import tracks, progress, and completed items.
class RemoteImportsOverviewPage extends StatefulWidget {
  /// Creates the page.
  const RemoteImportsOverviewPage({super.key});

  @override
  State<RemoteImportsOverviewPage> createState() =>
      _RemoteImportsOverviewPageState();
}

class _RemoteImportsOverviewPageState extends State<RemoteImportsOverviewPage> {
  final GlobalKey _importsStatusKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.remoteImports,
      showcaseKeys: [_importsStatusKey],
      builder: (showcaseContext) => BlocBuilder<RemoteBloc, RemoteState>(
        builder: (context, state) {
          final runningJobs = state.importJobs
              .where((j) => j.status == RemoteImportStatus.running)
              .toList();

          // Collect all completed tracks across all jobs
          final completedItems = <_TrackItem>[];
          for (final job in state.importJobs) {
            for (final trackName in job.completedTracks) {
              completedItems.add(
                _TrackItem(title: trackName, serverName: job.serverName),
              );
            }
          }

          // Collect all failed errors / tracks across all jobs
          final failedItems = <_TrackItem>[];
          for (final job in state.importJobs) {
            if (job.status == RemoteImportStatus.failed) {
              failedItems.add(
                _TrackItem(title: job.currentPhase, serverName: job.serverName),
              );
            }
            for (final error in job.errors) {
              failedItems.add(
                _TrackItem(title: error, serverName: job.serverName),
              );
            }
          }

          final hasItems =
              runningJobs.isNotEmpty ||
              completedItems.isNotEmpty ||
              failedItems.isNotEmpty;

          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.remoteImports),
              actions: [
                if (completedItems.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear_all),
                    tooltip: l10n.clearImportHistory,
                    onPressed: () {
                      context.read<RemoteBloc>().add(
                        const RemoteClearCompletedImportsRequested(),
                      );
                    },
                  ),
              ],
            ),
            body: AppShowcase(
              showcaseKey: _importsStatusKey,
              title: l10n.remoteImports,
              description: l10n.showcaseRemoteImportsDesc,
              child: !hasItems
                  ? Center(child: Text(l10n.noImports))
                  : ListView(
                      children: [
                        if (runningJobs.isNotEmpty) ...[
                          _HeaderTile(
                            title: l10n.statusRunning,
                            count: runningJobs.fold(
                              0,
                              (sum, j) =>
                                  sum +
                                  (j.activeTracks.isNotEmpty
                                      ? j.activeTracks.length
                                      : (j.currentTrack != null ? 1 : 0)),
                            ),
                          ),
                          ...runningJobs.map(
                            (job) => _RunningServerSection(job: job),
                          ),
                        ],
                        if (failedItems.isNotEmpty) ...[
                          _HeaderTile(
                            title: l10n.statusFailed,
                            count: failedItems.length,
                          ),
                          ...failedItems.map(
                            (item) => ListTile(
                              dense: true,
                              leading: Icon(
                                Icons.error_outline,
                                color: theme.colorScheme.error,
                              ),
                              title: Text(item.title),
                              subtitle: Text(item.serverName),
                            ),
                          ),
                        ],
                        if (completedItems.isNotEmpty) ...[
                          _HeaderTile(
                            title: l10n.statusCompleted,
                            count: completedItems.length,
                          ),
                          ...completedItems.map(
                            (item) => ListTile(
                              dense: true,
                              leading: Icon(
                                Icons.check_circle,
                                color: theme.colorScheme.primary,
                              ),
                              title: Text(item.title),
                              subtitle: Text(item.serverName),
                            ),
                          ),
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
      child: Text(
        '$title ($count)',
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
  }
}

class _RunningServerSection extends StatelessWidget {
  const _RunningServerSection({required this.job});

  final RemoteImportJob job;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    final progressText = job.totalItems > 0
        ? l10n.importProgress(job.processedItems, job.totalItems)
        : l10n.importingServer;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.serverName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        progressText,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.cancel_outlined),
                  tooltip: l10n.cancel,
                  onPressed: () {
                    context.read<RemoteBloc>().add(
                      RemoteCancelImportRequested(job.id),
                    );
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: LinearProgressIndicator(
              value: job.totalItems > 0 ? job.progress : null,
            ),
          ),
          if (job.activeTracks.isNotEmpty)
            ...job.activeTracks.map(
              (track) => ListTile(
                dense: true,
                leading: const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                title: Text(
                  track,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Text(job.currentPhase),
              ),
            )
          else if (job.currentTrack != null && job.currentTrack!.isNotEmpty)
            ListTile(
              dense: true,
              leading: const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              title: Text(
                job.currentTrack!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Text(job.currentPhase),
            )
          else
            ListTile(
              dense: true,
              leading: const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              title: Text(job.currentPhase),
            ),
        ],
      ),
    );
  }
}

class _TrackItem {
  const _TrackItem({required this.title, required this.serverName});

  final String title;
  final String serverName;
}
