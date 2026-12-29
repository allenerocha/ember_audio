// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/presentation/widgets/track_download_status_icon.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_episode.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_feed.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_bloc.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_event.dart';
import 'package:ember_audio/features/rss_feeds/presentation/widgets/rss_sliver_refresh_control.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Modal bottom sheet displaying podcast feed metadata and episode list.
class RssFeedDetailSheet extends StatelessWidget {
  const RssFeedDetailSheet({super.key, required this.feed});

  final RssFeed feed;

  /// Displays the feed detail modal sheet.
  static void show(BuildContext context, RssFeed feed) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (_) => RssFeedDetailSheet(feed: feed),
    );
  }

  void _playEpisode(BuildContext context, RssEpisode episode, int index) {
    final episodes = feed.episodes.where((e) => !e.isHidden).toList();
    final effectiveEpisodes = episodes.isNotEmpty ? episodes : [episode];
    final targetIndex = effectiveEpisodes.indexWhere((e) => e.id == episode.id);
    final tracks = effectiveEpisodes.map((ep) => ep.toTrack(feed)).toList();
    context.read<PlayerBloc>().add(
      PlayerPlayTracks(
        tracks,
        startIndex: targetIndex >= 0 ? targetIndex : 0,
        activeAlbumKey: feed.title,
        activeArtistKey: feed.author ?? feed.title,
      ),
    );
  }

  String _formatDuration(int durationMs) {
    if (durationMs <= 0) return '';
    final duration = Duration(milliseconds: durationMs);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  String? _formatPublishDate(BuildContext context, DateTime? pubDate) {
    if (pubDate == null) return null;
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final localDate = pubDate.toLocal();
    final diff = now.difference(localDate);

    if (diff.inMinutes <= 10) {
      return l10n.justNow;
    }
    if (diff.inHours < 1) {
      return l10n.minutesAgo(diff.inMinutes);
    }
    if (diff.inHours < 24) {
      return l10n.hoursAgo(diff.inHours);
    }
    if (diff.inDays < 2) {
      return l10n.yesterday;
    }
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.yMMMd(locale).format(localDate);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final episodes = feed.episodes;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Scaffold(
          body: CustomScrollView(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              RssSliverRefreshControl(
                onRefresh: () async {
                  context.read<RssFeedBloc>().add(
                    RssFeedRefreshRequested(feedId: feed.id),
                  );
                  try {
                    await context
                        .read<RssFeedBloc>()
                        .stream
                        .firstWhere((state) => !state.isFeedUpdating(feed.id))
                        .timeout(const Duration(seconds: 15));
                  } catch (_) {}
                },
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child:
                                feed.imageUrl != null &&
                                    feed.imageUrl!.isNotEmpty
                                ? Image.network(
                                    feed.imageUrl!,
                                    width: 80,
                                    height: 80,
                                    cacheWidth: 240,
                                    cacheHeight: 240,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        _buildFallbackArtwork(theme),
                                  )
                                : _buildFallbackArtwork(theme),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  feed.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (feed.author != null &&
                                    feed.author!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    feed.author!,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                                const SizedBox(height: 4),
                                Text(
                                  l10n.episodeCount(feed.episodeCount),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (feed.description != null &&
                          feed.description!.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          feed.description!,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          if (episodes.isNotEmpty)
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () =>
                                    _playEpisode(context, episodes.first, 0),
                                icon: const Icon(Icons.play_arrow),
                                label: Text(l10n.playLatestEpisode),
                              ),
                            ),
                          const SizedBox(width: 8),
                          IconButton.outlined(
                            tooltip: l10n.unsubscribeRssFeed,
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              context.read<RssFeedBloc>().add(
                                RssFeedRemoveRequested(feed.id),
                              );
                            },
                          ),
                        ],
                      ),
                      const Divider(height: 32),
                      Text(
                        l10n.episodes,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              if (episodes.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(child: Text(l10n.noEpisodesInFeed)),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final episode = episodes[index];

                    final pubDateStr = _formatPublishDate(
                      context,
                      episode.pubDate,
                    );
                    final durStr = _formatDuration(episode.durationMs);

                    return ListTile(
                      leading: SizedBox(
                        width: kMinInteractiveDimension,
                        height: kMinInteractiveDimension,
                        child: IconButton(
                          tooltip: l10n.play,
                          padding: EdgeInsets.zero,
                          icon: CircleAvatar(
                            backgroundColor: theme.colorScheme.primaryContainer,
                            child: Icon(
                              Icons.play_arrow,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          onPressed: () =>
                              _playEpisode(context, episode, index),
                        ),
                      ),
                      title: Text(
                        episode.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            if (pubDateStr != null) ...[
                              Text(
                                pubDateStr,
                                style: const TextStyle(fontSize: 12),
                              ),
                              if (durStr.isNotEmpty)
                                const ExcludeSemantics(
                                  child: Text(
                                    ' • ',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                            ],
                            if (durStr.isNotEmpty)
                              Text(
                                durStr,
                                style: const TextStyle(fontSize: 12),
                              ),
                            if (episode.isNew && !episode.isHidden) ...[
                              const ExcludeSemantics(
                                child: Text(
                                  ' • ',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                              Icon(
                                Icons.fiber_new,
                                size: 14,
                                color: theme.colorScheme.primary,
                              ),
                            ],
                            if (!episode.isHidden) ...[
                              const ExcludeSemantics(
                                child: Text(
                                  ' • ',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                              TrackDownloadStatusIcon(
                                isRemote: !episode.isDownloaded,
                                jobId: 'rss_dl_${episode.id}',
                                size: 14,
                              ),
                            ],
                          ],
                        ),
                      ),
                      onTap: () => _playEpisode(context, episode, index),
                    );
                  }, childCount: episodes.length),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFallbackArtwork(ThemeData theme) {
    return Container(
      width: 100,
      height: 100,
      color: theme.colorScheme.secondaryContainer,
      child: Icon(
        Icons.rss_feed,
        size: 48,
        color: theme.colorScheme.onSecondaryContainer,
      ),
    );
  }
}
