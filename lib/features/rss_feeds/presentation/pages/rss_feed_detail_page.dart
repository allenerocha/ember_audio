// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/core/presentation/widgets/track_download_status_icon.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_episode.dart';
import 'package:ember_audio/features/rss_feeds/domain/entities/rss_feed.dart';
import 'package:ember_audio/features/rss_feeds/domain/repositories/rss_feed_repository.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_bloc.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_event.dart';
import 'package:ember_audio/features/rss_feeds/presentation/widgets/rss_sliver_refresh_control.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:intl/intl.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

/// Dedicated page displaying RSS podcast feed metadata and episode list.
class RssFeedDetailPage extends StatefulWidget {
  /// Creates the RSS feed detail page.
  const RssFeedDetailPage({super.key, required this.feed});

  /// Target RSS feed entity.
  final RssFeed feed;

  @override
  State<RssFeedDetailPage> createState() => _RssFeedDetailPageState();
}

class _RssFeedDetailPageState extends State<RssFeedDetailPage>
    with SingleTickerProviderStateMixin {
  final Set<String> _selectedEpisodeIds = {};
  final ScrollController _scrollController = ScrollController();
  bool _isSearchVisible = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';
  late final AnimationController _searchAnimController;
  late final Animation<double> _searchAnimation;

  final GlobalKey _feedHeaderKey = GlobalKey();
  final GlobalKey _feedSearchKey = GlobalKey();

  List<RssEpisode>? _cachedRawEpisodes;
  RssEpisodeSortOption? _cachedSortBy;
  List<RssEpisode> _cachedSortedEpisodes = const [];

  String? _cachedSearchQuery;
  bool _showOnlyDownloaded = false;
  bool? _cachedShowOnlyDownloaded;
  List<RssEpisode>? _cachedFilteredSource;
  List<RssEpisode> _cachedFilteredEpisodes = const [];

  Map<String, int>? _cachedIndexMap;
  List<RssEpisode>? _cachedIndexMapSource;

  late final Stream<RssFeed?> _feedStream;

  bool get _isSelectionMode => _selectedEpisodeIds.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _feedStream = getIt<RssFeedRepository>().watchFeed(widget.feed.id);
    _searchAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _searchAnimation = CurvedAnimation(
      parent: _searchAnimController,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchAnimController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearchVisible = !_isSearchVisible;
      if (!_isSearchVisible) {
        _searchController.clear();
        _searchQuery = '';
        _searchFocusNode.unfocus();
        _searchAnimController.reverse();
      } else {
        _searchAnimController.forward();
      }
    });
  }

  List<RssEpisode> _getSortedEpisodes(
    List<RssEpisode> episodes,
    RssEpisodeSortOption sortBy,
  ) {
    if (identical(_cachedRawEpisodes, episodes) && _cachedSortBy == sortBy) {
      return _cachedSortedEpisodes;
    }
    _cachedRawEpisodes = episodes;
    _cachedSortBy = sortBy;
    _cachedSortedEpisodes = _sortEpisodes(episodes, sortBy);
    return _cachedSortedEpisodes;
  }

  List<RssEpisode> _getFilteredEpisodes(
    List<RssEpisode> sortedEpisodes,
    String query,
    bool showOnlyDownloaded,
  ) {
    if (identical(_cachedFilteredSource, sortedEpisodes) &&
        _cachedSearchQuery == query &&
        _cachedShowOnlyDownloaded == showOnlyDownloaded) {
      return _cachedFilteredEpisodes;
    }
    _cachedFilteredSource = sortedEpisodes;
    _cachedSearchQuery = query;
    _cachedShowOnlyDownloaded = showOnlyDownloaded;

    var result = sortedEpisodes;
    if (showOnlyDownloaded) {
      result = result.where((ep) => ep.isDownloaded).toList(growable: false);
    }
    if (query.isNotEmpty) {
      final lowerQuery = query.toLowerCase();
      result = result
          .where((ep) => ep.title.toLowerCase().contains(lowerQuery))
          .toList(growable: false);
    }
    _cachedFilteredEpisodes = result;
    return _cachedFilteredEpisodes;
  }

  Map<String, int> _getIndexMap(List<RssEpisode> episodes) {
    if (identical(_cachedIndexMapSource, episodes) && _cachedIndexMap != null) {
      return _cachedIndexMap!;
    }
    _cachedIndexMapSource = episodes;
    final map = <String, int>{};
    for (var i = 0; i < episodes.length; i++) {
      map[episodes[i].id] = i;
    }
    _cachedIndexMap = map;
    return map;
  }

  List<RssEpisode> _sortEpisodes(
    List<RssEpisode> episodes,
    RssEpisodeSortOption sortBy,
  ) {
    final sorted = List<RssEpisode>.from(episodes);
    sorted.sort((a, b) {
      final dateA = a.pubDate ?? a.createdAt;
      final dateB = b.pubDate ?? b.createdAt;
      if (sortBy == RssEpisodeSortOption.releaseDateAsc) {
        return dateA.compareTo(dateB);
      } else {
        return dateB.compareTo(dateA);
      }
    });
    return sorted;
  }

  void _playEpisode(
    BuildContext context,
    RssEpisode episode,
    int episodeIndex, {
    RssFeed? feed,
    List<RssEpisode>? allEpisodes,
  }) {
    final currentFeed =
        feed ??
        context
            .read<RssFeedBloc>()
            .state
            .feeds
            .where((f) => f.id == widget.feed.id)
            .firstOrNull ??
        widget.feed;

    final candidateEpisodes =
        allEpisodes ??
        (currentFeed.episodes.isNotEmpty ? currentFeed.episodes : [episode]);

    final episodes = candidateEpisodes.where((e) => !e.isHidden).toList();
    final effectiveEpisodes = episodes.isNotEmpty ? episodes : [episode];
    final targetIndex = effectiveEpisodes.indexWhere((e) => e.id == episode.id);

    final tracks = effectiveEpisodes
        .map((ep) => ep.toTrack(currentFeed))
        .toList();

    context.read<PlayerBloc>().add(
      PlayerPlayTracks(
        tracks,
        startIndex: targetIndex >= 0 ? targetIndex : 0,
        activeAlbumKey: currentFeed.title,
        activeArtistKey: currentFeed.author ?? currentFeed.title,
      ),
    );
  }

  void _confirmUnsubscribe(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.unsubscribePodcast),
        content: Text(l10n.confirmUnsubscribePodcast(widget.feed.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context);
              context.read<RssFeedBloc>().add(
                RssFeedRemoveRequested(widget.feed.id),
              );
            },
            child: Text(l10n.unsubscribe),
          ),
        ],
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

  static final RegExp _htmlTagRegExp = RegExp(r'<[^>]*>');

  static String _getFirstLine(String? text) {
    if (text == null || text.isEmpty) return '';
    final newlineIdx = text.indexOf('\n');
    final firstLine = (newlineIdx >= 0 ? text.substring(0, newlineIdx) : text)
        .trim();
    if (firstLine.isEmpty) return '';
    if (!firstLine.contains('<') && !firstLine.contains('&')) {
      return firstLine;
    }
    return firstLine
        .replaceAll(_htmlTagRegExp, '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .trim();
  }

  static String? _formatPublishDate(
    DateTime? pubDate,
    DateTime now,
    DateFormat dateFormat,
    AppLocalizations l10n,
  ) {
    if (pubDate == null) return null;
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
    return dateFormat.format(localDate);
  }

  void _showEpisodeDescriptionSheet(BuildContext context, RssEpisode episode) {
    final desc = episode.description?.trim();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final l10n = AppLocalizations.of(sheetContext);
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.4,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                episode.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.feed.title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const Divider(height: 24),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(sheetContext).size.height * 0.5,
                ),
                child: SingleChildScrollView(
                  child: (desc != null && desc.isNotEmpty)
                      ? HtmlWidget(
                          desc,
                          buildAsync: true,
                          textStyle: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                            color: theme.colorScheme.onSurface,
                          ),
                        )
                      : Text(
                          l10n.noDescriptionAvailable,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _onSingleEpisodeMenuSelected(
    BuildContext context,
    String action,
    RssEpisode episode,
  ) {
    final bloc = context.read<RssFeedBloc>();
    switch (action) {
      case 'view_description':
        _showEpisodeDescriptionSheet(context, episode);
        break;
      case 'download':
        bloc.add(RssFeedEpisodesDownloadRequested([episode]));
        break;
      case 'cancel_download':
        context.read<RemoteBloc>().add(
          RemoteCancelDownloadRequested('rss_dl_${episode.id}'),
        );
        break;
      case 'delete':
        bloc.add(RssFeedEpisodesDeleteDownloadRequested([episode]));
        break;
      case 'mark_played':
        bloc.add(RssFeedEpisodesMarkPlayedRequested([episode.id]));
        break;
      case 'hide':
        bloc.add(
          RssFeedEpisodesHideToggled(episodeIds: [episode.id], isHidden: true),
        );
        break;
      case 'unhide':
        bloc.add(
          RssFeedEpisodesHideToggled(episodeIds: [episode.id], isHidden: false),
        );
        break;
    }
  }

  void _onMultiSelectMenuSelected(
    BuildContext context,
    String action,
    List<RssEpisode> selectedEpisodes,
  ) {
    final bloc = context.read<RssFeedBloc>();
    switch (action) {
      case 'download':
        final notDownloaded = selectedEpisodes
            .where((e) => !e.isDownloaded)
            .toList();
        if (notDownloaded.isNotEmpty) {
          bloc.add(RssFeedEpisodesDownloadRequested(notDownloaded));
        }
        break;
      case 'delete':
        final downloaded = selectedEpisodes
            .where((e) => e.isDownloaded)
            .toList();
        if (downloaded.isNotEmpty) {
          bloc.add(RssFeedEpisodesDeleteDownloadRequested(downloaded));
        }
        break;
      case 'mark_played':
        bloc.add(
          RssFeedEpisodesMarkPlayedRequested(
            selectedEpisodes.map((e) => e.id).toList(),
          ),
        );
        break;
      case 'hide':
        final notHidden = selectedEpisodes.where((e) => !e.isHidden).toList();
        if (notHidden.isNotEmpty) {
          bloc.add(
            RssFeedEpisodesHideToggled(
              episodeIds: notHidden.map((e) => e.id).toList(),
              isHidden: true,
            ),
          );
        }
        break;
      case 'unhide':
        final hidden = selectedEpisodes.where((e) => e.isHidden).toList();
        if (hidden.isNotEmpty) {
          bloc.add(
            RssFeedEpisodesHideToggled(
              episodeIds: hidden.map((e) => e.id).toList(),
              isHidden: false,
            ),
          );
        }
        break;
    }
    setState(() {
      _selectedEpisodeIds.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final activeTrackId = context.select<PlayerBloc, String?>(
      (b) => b.state.currentTrack?.id,
    );
    final hasActiveTrack = activeTrackId != null;
    final isPlaying = context.select<PlayerBloc, bool>(
      (b) => b.state.isPlaying,
    );
    final isUpdating = context.select<RssFeedBloc, bool>(
      (b) => b.state.isFeedUpdating(widget.feed.id),
    );

    return PrimaryScrollController(
      controller: _scrollController,
      child: AppShowcaseWrapper(
        pageKey: AppShowcaseKeys.rssFeedDetail,
        showcaseKeys: [_feedHeaderKey, _feedSearchKey],
        builder: (showcaseContext) => StreamBuilder<RssFeed?>(
          stream: _feedStream,
          initialData: widget.feed,
          builder: (context, snapshot) {
            final liveFeed = snapshot.data ?? widget.feed;
            final episodes = _getSortedEpisodes(
              liveFeed.episodes,
              liveFeed.sortBy,
            );
            final filteredEpisodes = _getFilteredEpisodes(
              episodes,
              _searchQuery,
              _showOnlyDownloaded,
            );

            final selectedEpisodes = episodes
                .where((ep) => _selectedEpisodeIds.contains(ep.id))
                .toList();

            final firstNonHiddenEp = episodes
                .where((ep) => !ep.isHidden)
                .firstOrNull;
            final isFirstCurrent =
                firstNonHiddenEp != null &&
                activeTrackId == 'rss_ep_${firstNonHiddenEp.id}';
            final isFirstPlaying = isFirstCurrent && isPlaying;

            return AnimatedBuilder(
              animation: _searchAnimation,
              builder: (context, _) {
                return Scaffold(
                  appBar: AppBar(
                    leading: _isSelectionMode
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            tooltip: l10n.close,
                            onPressed: () =>
                                setState(() => _selectedEpisodeIds.clear()),
                          )
                        : null,
                    title: Text(
                      _isSelectionMode
                          ? l10n.selectedCount(_selectedEpisodeIds.length)
                          : liveFeed.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    actions: [
                      if (_isSelectionMode)
                        PopupMenuButton<String>(
                          key: const ValueKey(
                            'rss_feed_multi_select_menu_button',
                          ),
                          icon: const Icon(Icons.more_vert),
                          onSelected: (action) => _onMultiSelectMenuSelected(
                            context,
                            action,
                            selectedEpisodes,
                          ),
                          itemBuilder: (context) {
                            final showDownload = selectedEpisodes.any(
                              (e) => !e.isDownloaded,
                            );
                            final showDelete = selectedEpisodes.any(
                              (e) => e.isDownloaded,
                            );
                            final showHide = selectedEpisodes.any(
                              (e) => !e.isHidden,
                            );
                            final showUnhide = selectedEpisodes.any(
                              (e) => e.isHidden,
                            );

                            return [
                              if (showDownload)
                                PopupMenuItem<String>(
                                  value: 'download',
                                  child: Row(
                                    children: [
                                      const Icon(Icons.download),
                                      const SizedBox(width: 12),
                                      Text(l10n.download),
                                    ],
                                  ),
                                ),
                              if (showDelete)
                                PopupMenuItem<String>(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      const Icon(Icons.delete),
                                      const SizedBox(width: 12),
                                      Text(l10n.deleteDownload),
                                    ],
                                  ),
                                ),
                              PopupMenuItem<String>(
                                value: 'mark_played',
                                child: Row(
                                  children: [
                                    const Icon(Icons.check_circle),
                                    const SizedBox(width: 12),
                                    Text(l10n.markAsPlayed),
                                  ],
                                ),
                              ),
                              if (showHide)
                                PopupMenuItem<String>(
                                  value: 'hide',
                                  child: Row(
                                    children: [
                                      const Icon(Icons.block),
                                      const SizedBox(width: 12),
                                      Text(l10n.hide),
                                    ],
                                  ),
                                ),
                              if (showUnhide)
                                PopupMenuItem<String>(
                                  value: 'unhide',
                                  child: Row(
                                    children: [
                                      const Icon(Icons.block),
                                      const SizedBox(width: 12),
                                      Text(l10n.unhide),
                                    ],
                                  ),
                                ),
                            ];
                          },
                        )
                      else
                        PopupMenuButton<String>(
                          key: const ValueKey('rss_feed_menu_button'),
                          icon: const Icon(Icons.more_vert),
                          onSelected: (action) {
                            if (action == 'view_downloaded') {
                              setState(() {
                                _showOnlyDownloaded = !_showOnlyDownloaded;
                              });
                            } else if (action == 'toggle_notifications') {
                              context.read<RssFeedBloc>().add(
                                RssFeedNotificationsToggled(
                                  feedId: liveFeed.id,
                                  enabled: !liveFeed.notificationsEnabled,
                                ),
                              );
                            } else if (action == 'toggle_auto_download') {
                              context.read<RssFeedBloc>().add(
                                RssFeedAutoDownloadToggled(
                                  feedId: liveFeed.id,
                                  enabled: !liveFeed.autoDownloadEnabled,
                                ),
                              );
                            } else if (action == 'unsubscribe') {
                              _confirmUnsubscribe(context);
                            }
                          },
                          itemBuilder: (context) {
                            final notificationsEnabled =
                                liveFeed.notificationsEnabled;
                            final autoDownloadEnabled =
                                liveFeed.autoDownloadEnabled;
                            return [
                              PopupMenuItem<String>(
                                value: 'view_downloaded',
                                child: Row(
                                  children: [
                                    const Icon(Icons.download_for_offline),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _showOnlyDownloaded
                                            ? l10n.viewAll
                                            : l10n.viewDownloaded,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuItem<String>(
                                value: 'toggle_notifications',
                                child: Row(
                                  children: [
                                    Icon(
                                      notificationsEnabled
                                          ? Icons.notifications_off_outlined
                                          : Icons.notifications_active_outlined,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        notificationsEnabled
                                            ? l10n.disableNotifications
                                            : l10n.enableNotifications,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuItem<String>(
                                value: 'toggle_auto_download',
                                child: Row(
                                  children: [
                                    Icon(
                                      autoDownloadEnabled
                                          ? Icons.file_download_off_outlined
                                          : Icons.file_download_outlined,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        autoDownloadEnabled
                                            ? l10n.disableAutoDownload
                                            : l10n.enableAutoDownload,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuItem<String>(
                                value: 'unsubscribe',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.remove_circle_outline,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.error,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        l10n.unsubscribe,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.error,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ];
                          },
                        ),
                    ],
                  ),
                  body: Scrollbar(
                    controller: _scrollController,
                    thumbVisibility: false,
                    interactive: true,
                    radius: const Radius.circular(8),
                    thickness: 6,
                    child: CustomScrollView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      slivers: [
                        RssSliverRefreshControl(
                          onRefresh: () async {
                            context.read<RssFeedBloc>().add(
                              RssFeedRefreshRequested(feedId: liveFeed.id),
                            );
                            try {
                              await context
                                  .read<RssFeedBloc>()
                                  .stream
                                  .firstWhere(
                                    (state) =>
                                        !state.isFeedUpdating(liveFeed.id),
                                  )
                                  .timeout(const Duration(seconds: 15));
                            } catch (_) {}
                          },
                        ),
                        SliverToBoxAdapter(
                          child: AppShowcase(
                            showcaseKey: _feedHeaderKey,
                            title: liveFeed.title,
                            description: l10n.showcaseRssFeedHeaderDesc,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            liveFeed.imageUrl != null &&
                                                    liveFeed
                                                        .imageUrl!
                                                        .isNotEmpty
                                                ? Image.network(
                                                    liveFeed.imageUrl!,
                                                    width: 100,
                                                    height: 100,
                                                    cacheWidth: 300,
                                                    cacheHeight: 300,
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (_, _, _) =>
                                                        _buildFallbackArtwork(
                                                          theme,
                                                        ),
                                                  )
                                                : _buildFallbackArtwork(theme),
                                            if (isUpdating)
                                              Container(
                                                width: 100,
                                                height: 100,
                                                color: Colors.black.withValues(
                                                  alpha: 0.5,
                                                ),
                                                alignment: Alignment.center,
                                                child: const SizedBox(
                                                  width: 32,
                                                  height: 32,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 3,
                                                        color: Colors.white,
                                                      ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              liveFeed.title,
                                              style: theme.textTheme.titleLarge
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                            if (liveFeed.author != null &&
                                                liveFeed
                                                    .author!
                                                    .isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                liveFeed.author!,
                                                style: theme
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      color: theme
                                                          .colorScheme
                                                          .primary,
                                                    ),
                                              ),
                                            ],
                                            const SizedBox(height: 8),
                                            Text(
                                              l10n.episodeCount(
                                                liveFeed.episodeCount,
                                              ),
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    color: theme
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (liveFeed.description != null &&
                                      liveFeed.description!.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    HtmlWidget(
                                      liveFeed.description!,
                                      buildAsync: true,
                                      textStyle: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      if (episodes.isNotEmpty &&
                                          firstNonHiddenEp != null)
                                        Expanded(
                                          child: FilledButton.icon(
                                            onPressed: () {
                                              if (isFirstCurrent) {
                                                context.read<PlayerBloc>().add(
                                                  const PlayerPlayPauseToggled(),
                                                );
                                              } else {
                                                _playEpisode(
                                                  context,
                                                  firstNonHiddenEp,
                                                  0,
                                                  feed: liveFeed,
                                                  allEpisodes: episodes,
                                                );
                                              }
                                            },
                                            icon: Icon(
                                              isFirstPlaying
                                                  ? Icons.pause
                                                  : Icons.play_arrow,
                                            ),
                                            label: Text(
                                              isFirstPlaying
                                                  ? l10n.pauseEpisode
                                                  : l10n.playLatestEpisode,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Divider(height: 32),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          l10n.episodes,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                        if (_showOnlyDownloaded) ...[
                                          const SizedBox(width: 8),
                                          InkWell(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            onTap: () {
                                              setState(() {
                                                _showOnlyDownloaded = false;
                                              });
                                            },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: theme
                                                    .colorScheme
                                                    .primaryContainer,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.download_for_offline,
                                                    size: 14,
                                                    color: theme
                                                        .colorScheme
                                                        .onPrimaryContainer,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    l10n.downloaded,
                                                    style: theme
                                                        .textTheme
                                                        .labelSmall
                                                        ?.copyWith(
                                                          color: theme
                                                              .colorScheme
                                                              .onPrimaryContainer,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                  const SizedBox(width: 2),
                                                  Icon(
                                                    Icons.close,
                                                    size: 14,
                                                    color: theme
                                                        .colorScheme
                                                        .onPrimaryContainer,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    AppShowcase(
                                      showcaseKey: _feedSearchKey,
                                      title: l10n.search,
                                      description:
                                          l10n.showcaseRssFeedSearchDesc,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            tooltip: l10n.search,
                                            icon: Icon(
                                              _isSearchVisible
                                                  ? Icons.search_off
                                                  : Icons.search,
                                              size: 20,
                                              color: _isSearchVisible
                                                  ? theme.colorScheme.primary
                                                  : theme
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                            ),
                                            onPressed: _toggleSearch,
                                          ),
                                          PopupMenuButton<RssEpisodeSortOption>(
                                            tooltip: l10n.sortEpisodes,
                                            icon: Icon(
                                              Icons.sort,
                                              size: 20,
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                            onSelected: (sortOption) {
                                              context.read<RssFeedBloc>().add(
                                                RssFeedSortOptionUpdated(
                                                  feedId: liveFeed.id,
                                                  sortBy: sortOption,
                                                ),
                                              );
                                            },
                                            itemBuilder: (context) => [
                                              CheckedPopupMenuItem<
                                                RssEpisodeSortOption
                                              >(
                                                value: RssEpisodeSortOption
                                                    .releaseDateDesc,
                                                checked:
                                                    liveFeed.sortBy ==
                                                    RssEpisodeSortOption
                                                        .releaseDateDesc,
                                                child: Text(
                                                  l10n.sortNewestFirst,
                                                ),
                                              ),
                                              CheckedPopupMenuItem<
                                                RssEpisodeSortOption
                                              >(
                                                value: RssEpisodeSortOption
                                                    .releaseDateAsc,
                                                checked:
                                                    liveFeed.sortBy ==
                                                    RssEpisodeSortOption
                                                        .releaseDateAsc,
                                                child: Text(
                                                  l10n.sortOldestFirst,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),
                        ),
                        if (_searchAnimation.value > 0)
                          SliverPersistentHeader(
                            pinned: true,
                            delegate: _PinnedSearchBarDelegate(
                              height: 56.0 * _searchAnimation.value,
                              child: ClipRect(
                                child: SizedBox(
                                  height: 56.0 * _searchAnimation.value,
                                  child: OverflowBox(
                                    minHeight: 0,
                                    maxHeight: 56.0,
                                    alignment: Alignment.topCenter,
                                    child: SizedBox(
                                      height: 56.0,
                                      child: Container(
                                        color: theme.scaffoldBackgroundColor,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 4,
                                        ),
                                        child: TextField(
                                          controller: _searchController,
                                          focusNode: _searchFocusNode,
                                          textInputAction:
                                              TextInputAction.search,
                                          decoration: InputDecoration(
                                            hintText: l10n.search,
                                            prefixIcon: const Icon(
                                              Icons.search,
                                              size: 20,
                                            ),
                                            suffixIcon: _searchQuery.isNotEmpty
                                                ? IconButton(
                                                    icon: const Icon(
                                                      Icons.clear,
                                                      size: 18,
                                                    ),
                                                    tooltip: l10n.clear,
                                                    onPressed: () {
                                                      setState(() {
                                                        _searchController
                                                            .clear();
                                                        _searchQuery = '';
                                                      });
                                                    },
                                                  )
                                                : null,
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide.none,
                                            ),
                                            filled: true,
                                            fillColor: theme
                                                .colorScheme
                                                .surfaceContainerHigh,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                  vertical: 10,
                                                ),
                                            isDense: true,
                                          ),
                                          onChanged: (val) {
                                            setState(() {
                                              _searchQuery = val
                                                  .trim()
                                                  .toLowerCase();
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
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
                        else if (filteredEpisodes.isEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _showOnlyDownloaded &&
                                              _searchQuery.isEmpty
                                          ? Icons.download_for_offline_outlined
                                          : Icons.search_off,
                                      size: 48,
                                      color: theme.colorScheme.onSurfaceVariant
                                          .withValues(alpha: 0.5),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      _showOnlyDownloaded &&
                                              _searchQuery.isEmpty
                                          ? l10n.noDownloadedEpisodes
                                          : l10n.noEpisodesMatching(
                                              _searchQuery,
                                            ),
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                    if (_showOnlyDownloaded &&
                                        _searchQuery.isEmpty) ...[
                                      const SizedBox(height: 12),
                                      TextButton(
                                        onPressed: () {
                                          setState(() {
                                            _showOnlyDownloaded = false;
                                          });
                                        },
                                        child: Text(l10n.viewAll),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          )
                        else
                          Builder(
                            builder: (context) {
                              final locale = Localizations.localeOf(
                                context,
                              ).toString();
                              final dateFormat = DateFormat.yMMMd(locale);
                              final now = DateTime.now();
                              final episodeIndexMap = _getIndexMap(
                                filteredEpisodes,
                              );

                              return SliverFixedExtentList(
                                itemExtent: 78.0,
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    final episode = filteredEpisodes[index];
                                    final isSelected = _selectedEpisodeIds
                                        .contains(episode.id);
                                    final isHidden = episode.isHidden;

                                    final pubDateStr = _formatPublishDate(
                                      episode.pubDate,
                                      now,
                                      dateFormat,
                                      l10n,
                                    );
                                    final durStr = _formatDuration(
                                      episode.durationMs,
                                    );
                                    final firstLineDesc = _getFirstLine(
                                      episode.description,
                                    );

                                    final epTrackId = 'rss_ep_${episode.id}';
                                    final isCurrentEpisode =
                                        activeTrackId == epTrackId;
                                    final isThisPlaying =
                                        isCurrentEpisode && isPlaying;

                                    final isPlayed =
                                        episode.isListened ||
                                        (episode.durationMs > 0 &&
                                            episode.playPositionMs >=
                                                episode.durationMs - 5000);
                                    final progress =
                                        (episode.durationMs > 0 &&
                                            episode.playPositionMs >= 5000)
                                        ? (episode.playPositionMs /
                                                  episode.durationMs)
                                              .clamp(0.0, 1.0)
                                        : 0.0;

                                    final remainingMs =
                                        (episode.durationMs -
                                                episode.playPositionMs)
                                            .clamp(0, episode.durationMs);
                                    final progressStr =
                                        (progress > 0 && !isPlayed)
                                        ? '${_formatDuration(remainingMs)} left'
                                        : null;

                                    final IconData buttonIcon;
                                    if (isThisPlaying) {
                                      buttonIcon = Icons.pause;
                                    } else if (isCurrentEpisode) {
                                      buttonIcon = Icons.play_arrow;
                                    } else if (isPlayed) {
                                      buttonIcon = Icons.replay;
                                    } else {
                                      buttonIcon = Icons.play_arrow;
                                    }

                                    final textStyleColor = isHidden
                                        ? theme.colorScheme.onSurface
                                              .withValues(alpha: 0.38)
                                        : null;

                                    return Material(
                                      key: ValueKey('rss_ep_${episode.id}'),
                                      color: isSelected
                                          ? theme.colorScheme.primaryContainer
                                                .withValues(alpha: 0.2)
                                          : Colors.transparent,
                                      child: InkWell(
                                        onTap: () {
                                          if (_isSelectionMode) {
                                            setState(() {
                                              if (isSelected) {
                                                _selectedEpisodeIds.remove(
                                                  episode.id,
                                                );
                                              } else {
                                                _selectedEpisodeIds.add(
                                                  episode.id,
                                                );
                                              }
                                            });
                                          } else if (!isHidden) {
                                            if (isCurrentEpisode) {
                                              context.read<PlayerBloc>().add(
                                                const PlayerPlayPauseToggled(),
                                              );
                                            } else {
                                              _playEpisode(
                                                context,
                                                episode,
                                                index,
                                                feed: liveFeed,
                                                allEpisodes: episodes,
                                              );
                                            }
                                          }
                                        },
                                        onLongPress: () {
                                          setState(() {
                                            if (isSelected) {
                                              _selectedEpisodeIds.remove(
                                                episode.id,
                                              );
                                            } else {
                                              _selectedEpisodeIds.add(
                                                episode.id,
                                              );
                                            }
                                          });
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              _isSelectionMode
                                                  ? SizedBox(
                                                      width: 38,
                                                      height: 38,
                                                      child: Center(
                                                        child: Checkbox(
                                                          value: isSelected,
                                                          onChanged: (val) {
                                                            setState(() {
                                                              if (val == true) {
                                                                _selectedEpisodeIds
                                                                    .add(
                                                                      episode
                                                                          .id,
                                                                    );
                                                              } else {
                                                                _selectedEpisodeIds
                                                                    .remove(
                                                                      episode
                                                                          .id,
                                                                    );
                                                              }
                                                            });
                                                          },
                                                        ),
                                                      ),
                                                    )
                                                  : SizedBox(
                                                      width:
                                                          kMinInteractiveDimension,
                                                      height:
                                                          kMinInteractiveDimension,
                                                      child: IconButton(
                                                        tooltip: isThisPlaying
                                                            ? l10n.pauseEpisode
                                                            : l10n.play,
                                                        padding:
                                                            EdgeInsets.zero,
                                                        icon: SizedBox(
                                                          width: 38,
                                                          height: 38,
                                                          child: CircleAvatar(
                                                            backgroundColor:
                                                                isHidden
                                                                ? theme
                                                                      .colorScheme
                                                                      .surfaceContainerHighest
                                                                : theme
                                                                      .colorScheme
                                                                      .primaryContainer,
                                                            child: Icon(
                                                              buttonIcon,
                                                              size: 20,
                                                              color: isHidden
                                                                  ? theme
                                                                        .colorScheme
                                                                        .onSurface
                                                                        .withValues(
                                                                          alpha:
                                                                              0.38,
                                                                        )
                                                                  : theme
                                                                        .colorScheme
                                                                        .onPrimaryContainer,
                                                            ),
                                                          ),
                                                        ),
                                                        onPressed: isHidden
                                                            ? null
                                                            : () {
                                                                if (isCurrentEpisode) {
                                                                  context
                                                                      .read<
                                                                        PlayerBloc
                                                                      >()
                                                                      .add(
                                                                        const PlayerPlayPauseToggled(),
                                                                      );
                                                                } else {
                                                                  _playEpisode(
                                                                    context,
                                                                    episode,
                                                                    index,
                                                                    feed:
                                                                        liveFeed,
                                                                    allEpisodes:
                                                                        episodes,
                                                                  );
                                                                }
                                                              },
                                                      ),
                                                    ),
                                              const SizedBox(width: 16),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: Text(
                                                            episode.title,
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color:
                                                                  textStyleColor,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    if (firstLineDesc
                                                        .isNotEmpty) ...[
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        firstLineDesc,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: theme.textTheme.bodySmall?.copyWith(
                                                          color: isHidden
                                                              ? theme
                                                                    .colorScheme
                                                                    .onSurface
                                                                    .withValues(
                                                                      alpha:
                                                                          0.38,
                                                                    )
                                                              : theme
                                                                    .colorScheme
                                                                    .onSurfaceVariant,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                    ] else ...[
                                                      const SizedBox(height: 4),
                                                    ],
                                                    Row(
                                                      children: [
                                                        if (pubDateStr !=
                                                            null) ...[
                                                          Text(
                                                            pubDateStr,
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              color:
                                                                  textStyleColor,
                                                            ),
                                                          ),
                                                          if (durStr.isNotEmpty)
                                                            Text(
                                                              ' • ',
                                                              style: TextStyle(
                                                                fontSize: 12,
                                                                color:
                                                                    textStyleColor,
                                                              ),
                                                            ),
                                                        ],
                                                        if (durStr.isNotEmpty)
                                                          Text(
                                                            durStr,
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              color:
                                                                  textStyleColor,
                                                            ),
                                                          ),
                                                        if (progressStr !=
                                                            null) ...[
                                                          Text(
                                                            ' • ',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              color:
                                                                  textStyleColor,
                                                            ),
                                                          ),
                                                          Text(
                                                            progressStr,
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              color: isHidden
                                                                  ? textStyleColor
                                                                  : theme
                                                                        .colorScheme
                                                                        .primary,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                          ),
                                                        ],
                                                        if (episode
                                                            .isExplicit) ...[
                                                          const Text(
                                                            ' • ',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                          Icon(
                                                            Icons.explicit,
                                                            size: 14,
                                                            color: Theme.of(context)
                                                                .colorScheme
                                                                .onSurfaceVariant,
                                                          ),
                                                        ],
                                                        if (episode.isNew &&
                                                            !isHidden) ...[
                                                          const Text(
                                                            ' • ',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                          Icon(
                                                            Icons.fiber_new,
                                                            size: 14,
                                                            color: theme
                                                                .colorScheme
                                                                .primary,
                                                          ),
                                                        ],
                                                        if (!isHidden) ...[
                                                          const Text(
                                                            ' • ',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                          TrackDownloadStatusIcon(
                                                            isRemote: !episode
                                                                .isDownloaded,
                                                            jobId:
                                                                'rss_dl_${episode.id}',
                                                            size: 14,
                                                          ),
                                                        ],
                                                        if (isPlayed) ...[
                                                          Text(
                                                            ' • ',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              color:
                                                                  textStyleColor,
                                                            ),
                                                          ),
                                                          Icon(
                                                            Icons.check_circle,
                                                            size: 14,
                                                            color: isHidden
                                                                ? textStyleColor
                                                                : theme
                                                                      .colorScheme
                                                                      .primary,
                                                          ),
                                                          const SizedBox(
                                                            width: 2,
                                                          ),
                                                          Text(
                                                            l10n.statusPlayed,
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              color: isHidden
                                                                  ? textStyleColor
                                                                  : theme
                                                                        .colorScheme
                                                                        .primary,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                          ),
                                                        ],
                                                      ],
                                                    ),
                                                    if (progress > 0 &&
                                                        !isPlayed) ...[
                                                      const SizedBox(height: 6),
                                                      ClipRRect(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              2,
                                                            ),
                                                        child: LinearProgressIndicator(
                                                          value: progress,
                                                          minHeight: 3,
                                                          backgroundColor: theme
                                                              .colorScheme
                                                              .primary
                                                              .withValues(
                                                                alpha: 0.15,
                                                              ),
                                                          valueColor: AlwaysStoppedAnimation<Color>(
                                                            isHidden
                                                                ? theme
                                                                      .colorScheme
                                                                      .onSurface
                                                                      .withValues(
                                                                        alpha:
                                                                            0.38,
                                                                      )
                                                                : theme
                                                                      .colorScheme
                                                                      .primary,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                              if (!_isSelectionMode)
                                                SizedBox(
                                                  width: 38,
                                                  height: 38,
                                                  child: PopupMenuButton<String>(
                                                    padding: EdgeInsets.zero,
                                                    icon: const Icon(
                                                      Icons.more_vert,
                                                    ),
                                                    onSelected: (action) =>
                                                        _onSingleEpisodeMenuSelected(
                                                          context,
                                                          action,
                                                          episode,
                                                        ),
                                                    itemBuilder: (context) {
                                                      final l10n =
                                                          AppLocalizations.of(
                                                            context,
                                                          );
                                                      final isDownloading =
                                                          findActiveDownloadForTrack(
                                                            context
                                                                .read<
                                                                  RemoteBloc
                                                                >()
                                                                .state
                                                                .jobs,
                                                            jobId:
                                                                'rss_dl_${episode.id}',
                                                          ) !=
                                                          null;
                                                      return [
                                                        PopupMenuItem<String>(
                                                          value:
                                                              'view_description',
                                                          child: Row(
                                                            children: [
                                                              const Icon(
                                                                Icons
                                                                    .description_outlined,
                                                              ),
                                                              const SizedBox(
                                                                width: 12,
                                                              ),
                                                              Text(
                                                                l10n.viewDescription,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        if (isDownloading)
                                                          PopupMenuItem<String>(
                                                            value:
                                                                'cancel_download',
                                                            child: Row(
                                                              children: [
                                                                const Icon(
                                                                  Icons.close,
                                                                ),
                                                                const SizedBox(
                                                                  width: 12,
                                                                ),
                                                                Text(
                                                                  l10n.cancel,
                                                                ),
                                                              ],
                                                            ),
                                                          )
                                                        else if (!episode
                                                            .isDownloaded)
                                                          PopupMenuItem<String>(
                                                            value: 'download',
                                                            child: Row(
                                                              children: [
                                                                const Icon(
                                                                  Icons
                                                                      .download,
                                                                ),
                                                                const SizedBox(
                                                                  width: 12,
                                                                ),
                                                                Text(
                                                                  l10n.download,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        if (episode
                                                                .isDownloaded &&
                                                            !isDownloading)
                                                          PopupMenuItem<String>(
                                                            value: 'delete',
                                                            child: Row(
                                                              children: [
                                                                const Icon(
                                                                  Icons.delete,
                                                                ),
                                                                const SizedBox(
                                                                  width: 12,
                                                                ),
                                                                Text(
                                                                  l10n.deleteDownload,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        PopupMenuItem<String>(
                                                          value: 'mark_played',
                                                          child: Row(
                                                            children: [
                                                              const Icon(
                                                                Icons
                                                                    .check_circle,
                                                              ),
                                                              const SizedBox(
                                                                width: 12,
                                                              ),
                                                              Text(
                                                                l10n.markAsPlayed,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        if (!episode.isHidden)
                                                          PopupMenuItem<String>(
                                                            value: 'hide',
                                                            child: Row(
                                                              children: [
                                                                const Icon(
                                                                  Icons.block,
                                                                ),
                                                                const SizedBox(
                                                                  width: 12,
                                                                ),
                                                                Text(l10n.hide),
                                                              ],
                                                            ),
                                                          ),
                                                        if (episode.isHidden)
                                                          PopupMenuItem<String>(
                                                            value: 'unhide',
                                                            child: Row(
                                                              children: [
                                                                const Icon(
                                                                  Icons.block,
                                                                ),
                                                                const SizedBox(
                                                                  width: 12,
                                                                ),
                                                                Text(
                                                                  l10n.unhide,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                      ];
                                                    },
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                  childCount: filteredEpisodes.length,
                                  findChildIndexCallback: (Key key) {
                                    if (key is ValueKey<String>) {
                                      final id = key.value.replaceFirst(
                                        'rss_ep_',
                                        '',
                                      );
                                      return episodeIndexMap[id];
                                    }
                                    return null;
                                  },
                                  addAutomaticKeepAlives: false,
                                  addRepaintBoundaries: true,
                                ),
                              );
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
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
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

class _PinnedSearchBarDelegate extends SliverPersistentHeaderDelegate {
  _PinnedSearchBarDelegate({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(covariant _PinnedSearchBarDelegate oldDelegate) {
    return oldDelegate.height != height || oldDelegate.child != child;
  }
}
