// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/remote/presentation/pages/remote_browse_page.dart';
import 'package:ember_audio/features/remote/presentation/pages/remote_imports_overview_page.dart';
import 'package:ember_audio/features/remote/presentation/pages/remote_server_form_page.dart';

import 'package:ember_audio/features/remote/presentation/widgets/remote_download_queue.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

/// Remote server list and download jobs overview page.
class RemotePage extends StatefulWidget {
  /// Creates the Remote page.
  const RemotePage({super.key});

  @override
  State<RemotePage> createState() => _RemotePageState();
}

class _RemotePageState extends State<RemotePage> {
  final GlobalKey _addServerKey = GlobalKey();
  final GlobalKey _serversListKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasActiveTrack = context.select<PlayerBloc, bool>(
      (b) => b.state.currentTrack != null,
    );

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.remote,
      showcaseKeys: [_addServerKey, _serversListKey],
      builder: (showcaseContext) => Scaffold(
        appBar: AppBar(
          title: Text(l10n.navRemote),
          actions: [
            AppShowcase(
              showcaseKey: _addServerKey,
              title: l10n.addServer,
              description: l10n.showcaseRemoteAddServerDesc,
              child: IconButton(
                icon: const Icon(Icons.add),
                tooltip: l10n.addServer,
                onPressed: () => _openForm(context),
              ),
            ),
          ],
        ),
        body: BlocConsumer<RemoteBloc, RemoteState>(
          listenWhen: (previous, current) =>
              (previous.message != current.message &&
                  current.message != null) ||
              (previous.errorMessage != current.errorMessage &&
                  current.errorMessage != null),
          listener: (context, state) {
            if (state.message == 'ok') {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.connectionSuccess)));
            } else if (state.errorMessage != null &&
                state.errorMessage!.isNotEmpty) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage!),
                    backgroundColor: Theme.of(context).colorScheme.error,
                  ),
                );
            }
          },
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: AppShowcase(
                    showcaseKey: _serversListKey,
                    title: l10n.remoteServers,
                    description: l10n.showcaseRemoteServersDesc,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        16,
                        16,
                        8,
                      ).scaled(context),
                      child: Semantics(
                        header: true,
                        child: Text(
                          l10n.remoteServers,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ),
                  ),
                ),
                if (state.servers.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24).scaled(context),
                      child: Text(l10n.noServers),
                    ),
                  )
                else
                  SliverList.separated(
                    itemCount: state.servers.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final server = state.servers[index];
                      return _ServerTile(server: server, l10n: l10n);
                    },
                  ),
                if (state.importJobs.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        24,
                        16,
                        8,
                      ).scaled(context),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.remoteImports,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => BlocProvider.value(
                                    value: context.read<RemoteBloc>(),
                                    child: const RemoteImportsOverviewPage(),
                                  ),
                                ),
                              );
                            },
                            child: Text(l10n.viewImportProgress),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverList.builder(
                    itemCount: state.importJobs.length > 3
                        ? 3
                        : state.importJobs.length,
                    itemBuilder: (context, index) {
                      final job = state.importJobs[index];
                      return _RemoteImportJobSummaryTile(job: job, l10n: l10n);
                    },
                  ),
                ],
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      24,
                      16,
                      8,
                    ).scaled(context),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              l10n.downloads,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ),
                        if (state.jobs.any((j) => j.status == .completed))
                          IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            tooltip: l10n.clearDownloadCache,
                            onPressed: () {
                              context.read<RemoteBloc>().add(
                                const RemoteClearCompletedDownloadsRequested(),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                SliverList.builder(
                  itemCount: state.jobs.length,
                  itemBuilder: (context, index) {
                    final job = state.jobs[index];
                    return RemoteDownloadJobTile(job: job, l10n: l10n);
                  },
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: context.bottomBarSpacing(
                      hasActiveTrack: hasActiveTrack,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _openForm(BuildContext context, {RemoteServer? server}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: context.read<RemoteBloc>(),
          child: RemoteServerFormPage(server: server),
        ),
      ),
    );
  }
}

class _RemoteImportJobSummaryTile extends StatelessWidget {
  const _RemoteImportJobSummaryTile({required this.job, required this.l10n});

  final RemoteImportJob job;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isRunning = job.status == RemoteImportStatus.running;

    final progressText = job.totalItems > 0
        ? l10n.importProgress(job.processedItems, job.totalItems)
        : l10n.importingServer;

    return ListTile(
      leading: Icon(
        isRunning
            ? Icons.sync
            : (job.status == RemoteImportStatus.failed
                  ? Icons.error_outline
                  : Icons.cloud_done),
        color: isRunning
            ? theme.colorScheme.primary
            : (job.status == RemoteImportStatus.failed
                  ? theme.colorScheme.error
                  : theme.colorScheme.primary),
      ),
      title: Text(job.serverName),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(progressText),
          if (isRunning) ...[
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: job.totalItems > 0 ? job.progress : null,
            ),
          ],
        ],
      ),
      trailing:
          (job.status == RemoteImportStatus.failed ||
              job.status == RemoteImportStatus.cancelled)
          ? IconButton(
              icon: const Icon(Icons.play_arrow),
              tooltip: l10n.resumeImport,
              onPressed: () {
                context.read<RemoteBloc>().add(
                  RemoteResumeImportRequested(jobId: job.id),
                );
              },
            )
          : null,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => BlocProvider.value(
              value: context.read<RemoteBloc>(),
              child: const RemoteImportsOverviewPage(),
            ),
          ),
        );
      },
    );
  }
}

class _ServerTile extends StatelessWidget {
  const _ServerTile({required this.server, required this.l10n});

  final RemoteServer server;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    String typeLabel = 'SFTP';
    if (server.serverType == .subsonic) {
      typeLabel = 'Subsonic';
    } else if (server.serverType == .plex) {
      typeLabel = 'Plex';
    }

    return ListTile(
      leading: Icon(
        server.serverType == .sftp
            ? Icons.dns_outlined
            : (server.serverType == .subsonic
                  ? Icons.cloud_outlined
                  : Icons.live_tv_outlined),
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Row(
        children: [
          Expanded(child: Text(server.name)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              typeLabel,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
      // ignore: avoid_hardcoded_text
      subtitle: Text('${server.host}:${server.port}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: l10n.flushScrobblesNow,
            onPressed: () {
              context.read<RemoteBloc>().add(
                RemoteImportServerTracksRequested(serverId: server.id),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.importStarted(server.name))),
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _onMenu(context, value),
            itemBuilder: (context) => [
              PopupMenuItem(value: 'browse', child: Text(l10n.browse)),
              PopupMenuItem(value: 'sync', child: Text(l10n.flushScrobblesNow)),
              PopupMenuItem(value: 'test', child: Text(l10n.testConnection)),
              PopupMenuItem(value: 'edit', child: Text(l10n.editServer)),
              PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
            ],
          ),
        ],
      ),
      onTap: () => _openBrowse(context),
    );
  }

  void _onMenu(BuildContext context, String value) {
    final bloc = context.read<RemoteBloc>();
    switch (value) {
      case 'browse':
        _openBrowse(context);
      case 'sync':
        bloc.add(RemoteImportServerTracksRequested(serverId: server.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.importStarted(server.name))),
        );
      case 'test':
        bloc.add(RemoteTestConnectionRequested(server.id));
      case 'edit':
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => BlocProvider.value(
              value: bloc,
              child: RemoteServerFormPage(server: server),
            ),
          ),
        );
      case 'delete':
        bloc.add(RemoteDeleteServerRequested(server.id));
    }
  }

  void _openBrowse(BuildContext context) {
    final bloc = context.read<RemoteBloc>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: RemoteBrowsePage(server: server),
        ),
      ),
    );
  }
}

/// Preview of RemotePage UI structure.
@PagePreview(name: 'RemotePage Preview')
Widget remotePagePreview() {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Remote Servers'),
      actions: [IconButton(icon: const Icon(Icons.add), onPressed: () {})],
    ),
    body: ListView(
      children: const [
        ListTile(
          leading: Icon(Icons.dns),
          title: Text('Home Media SFTP Server'),
          subtitle: Text('192.168.1.100:22'),
          trailing: Icon(Icons.chevron_right),
        ),
      ],
    ),
  );
}
