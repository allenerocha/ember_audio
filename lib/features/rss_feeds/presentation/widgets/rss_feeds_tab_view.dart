// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_feed.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_bloc.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_event.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_state.dart';
import 'package:ember_audio/features/rss_feeds/presentation/pages/rss_feed_detail_page.dart';
import 'package:ember_audio/features/rss_feeds/presentation/widgets/add_rss_feed_dialog.dart';
import 'package:ember_audio/features/rss_feeds/presentation/widgets/rss_sliver_refresh_control.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Tab view displaying subscribed RSS podcast feeds.
class RssFeedsTabView extends StatefulWidget {
  const RssFeedsTabView({super.key, this.scrollController});

  /// Optional scroll controller passed down from parent.
  final ScrollController? scrollController;

  @override
  State<RssFeedsTabView> createState() => _RssFeedsTabViewState();
}

class _RssFeedsTabViewState extends State<RssFeedsTabView> {
  @override
  void initState() {
    super.initState();
    context.read<RssFeedBloc>().add(const RssFeedLoadRequested());
  }

  Future<void> _openAddDialog(BuildContext context) async {
    final result = await AddRssFeedDialog.show(context);
    if (result != null && result.url.isNotEmpty && context.mounted) {
      context.read<RssFeedBloc>().add(
        RssFeedAddRequested(
          result.url,
          autoDownloadEnabled: result.autoDownloadEnabled,
          notificationsEnabled: result.notificationsEnabled,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hasActiveTrack = context.select<PlayerBloc, bool>(
      (b) => b.state.currentTrack != null,
    );
    final bottomSpacing = context.bottomBarSpacing(
      hasActiveTrack: hasActiveTrack,
    );

    return BlocConsumer<RssFeedBloc, RssFeedState>(
      listener: (context, state) {
        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: theme.colorScheme.error,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state.status == RssFeedStatus.loading && state.feeds.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.feeds.isEmpty && !state.isAdding) {
          return CustomScrollView(
            controller: widget.scrollController,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              RssSliverRefreshControl(
                onRefresh: () async {
                  context.read<RssFeedBloc>().add(
                    const RssFeedRefreshRequested(),
                  );
                  try {
                    await context
                        .read<RssFeedBloc>()
                        .stream
                        .firstWhere((s) => !s.isRefreshing)
                        .timeout(const Duration(seconds: 20));
                  } catch (_) {}
                },
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(32, 32, 32, 32 + bottomSpacing),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 32),
                      Icon(
                        Icons.rss_feed,
                        size: 72,
                        color: theme.colorScheme.primary.withValues(alpha: 0.7),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.noRssFeedsSubscribed,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.subscribeRssFeedsDescription,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => _openAddDialog(context),
                        icon: const Icon(Icons.add),
                        label: Text(l10n.addRssFeed),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }

        return Scaffold(
          primary: false,
          body: CustomScrollView(
            controller: widget.scrollController,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              RssSliverRefreshControl(
                onRefresh: () async {
                  context.read<RssFeedBloc>().add(
                    const RssFeedRefreshRequested(),
                  );
                  try {
                    await context
                        .read<RssFeedBloc>()
                        .stream
                        .firstWhere((s) => !s.isRefreshing)
                        .timeout(const Duration(seconds: 20));
                  } catch (_) {}
                },
              ),
              if (state.isAdding)
                const SliverToBoxAdapter(child: LinearProgressIndicator()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.subscribedPodcastsCount(state.feeds.length),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.refreshAllFeeds,
                        icon: state.isRefreshing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.refresh),
                        onPressed: () {
                          context.read<RssFeedBloc>().add(
                            const RssFeedRefreshRequested(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: Divider(height: 1)),
              SliverList.separated(
                itemCount: state.feeds.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final feed = state.feeds[index];
                  final isUpdating = state.isFeedUpdating(feed.id);
                  return Builder(
                    builder: (context) =>
                        _buildFeedTile(context, feed, isUpdating),
                  );
                },
              ),
              SliverToBoxAdapter(child: SizedBox(height: bottomSpacing)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeedTile(BuildContext context, RssFeed feed, bool isUpdating) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hasNewEpisodes = feed.hasNewEpisodes;
    final isFeedDownloading = context.select<RemoteBloc, bool>((bloc) {
      return bloc.state.jobs.any(
        (j) =>
            (j.status == DownloadStatus.running ||
                j.status == DownloadStatus.queued) &&
            (j.serverId == feed.id ||
                (j.id.startsWith('rss_dl_') &&
                    feed.episodes.any((ep) => j.id == 'rss_dl_${ep.id}'))),
      );
    });

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              alignment: Alignment.center,
              children: [
                feed.imageUrl != null && feed.imageUrl!.isNotEmpty
                    ? Image.network(
                        feed.imageUrl!,
                        width: 48,
                        height: 48,
                        cacheWidth: 144,
                        cacheHeight: 144,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            _buildFallbackThumbnail(theme),
                      )
                    : _buildFallbackThumbnail(theme),
                if (isUpdating)
                  Container(
                    width: 48,
                    height: 48,
                    color: Colors.black.withValues(alpha: 0.5),
                    alignment: Alignment.center,
                    child: const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      title: Text(
        feed.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            Flexible(
              child: Text(
                '${feed.author ?? l10n.podcast} • ${l10n.episodeCount(feed.episodeCount)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ),
            if (hasNewEpisodes) ...[
              const Text(' • ', style: TextStyle(fontSize: 12)),
              Icon(Icons.fiber_new, size: 14, color: theme.colorScheme.primary),
            ],
            if (isFeedDownloading) ...[
              const Text(' • ', style: TextStyle(fontSize: 12)),
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ],
          ],
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => RssFeedDetailPage(feed: feed),
          ),
        );
      },
    );
  }

  Widget _buildFallbackThumbnail(ThemeData theme) {
    return Container(
      width: 48,
      height: 48,
      color: theme.colorScheme.primaryContainer,
      child: Icon(
        Icons.rss_feed,
        size: 24,
        color: theme.colorScheme.onPrimaryContainer,
      ),
    );
  }
}
