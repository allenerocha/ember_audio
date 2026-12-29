// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'dart:math' as math;

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/shell/app_shell.dart';
import 'package:ember_audio/core/presentation/track_offload_helper.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/adaptive_surface.dart';
import 'package:ember_audio/core/presentation/widgets/favorite_button.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/widgets/edit_tags_modal.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_visibility_service.dart';
import 'package:ember_audio/features/player/domain/entities/sleep_timer.dart';
import 'package:ember_audio/features/player/domain/repositories/player_repository.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/widgets/audio_route_bottom_sheet.dart';
import 'package:ember_audio/features/player/presentation/widgets/now_playing_surface.dart';
import 'package:ember_audio/features/player/presentation/widgets/queue_bottom_sheet.dart';
import 'package:ember_audio/features/player/presentation/widgets/sleep_timer_bottom_sheet.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/widgets/playlist_select_sheet.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/equalizer_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart' hide RepeatMode;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:lottie/lottie.dart';

/// Full-screen now playing experience.
class NowPlayingPage extends StatefulWidget {
  /// Creates the now playing page.
  const NowPlayingPage({
    super.key,
    required this.playerRepository,
    required this.onCollapse,
    this.autoStartShowcase = true,
    this.onDragStart,
    this.onDragUpdate,
    this.onDragEnd,
    this.onDragCancel,
  });

  /// Player repository providing the video controller.
  final PlayerRepository playerRepository;

  /// Collapse callback.
  final VoidCallback onCollapse;

  /// Whether to automatically start the showcase tour if unseen.
  final bool autoStartShowcase;

  /// Optional drag handlers for global overlay dragging.
  final GestureDragStartCallback? onDragStart;
  final GestureDragUpdateCallback? onDragUpdate;
  final GestureDragEndCallback? onDragEnd;
  final VoidCallback? onDragCancel;

  /// Resets the duration toggle state for testing purposes.
  @visibleForTesting
  static void resetDurationToggleForTesting() {
    _SeekBarBodyState.resetRemainingTimeForTesting();
  }

  @override
  State<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends State<NowPlayingPage> {
  late final ScrollController _scrollController;
  final GlobalKey _queueKey = GlobalKey();
  final GlobalKey _nowPlayingScrubberKey = GlobalKey();
  final GlobalKey _nowPlayingControlsKey = GlobalKey();
  final GlobalKey _nowPlayingQueueKey = GlobalKey();
  final GlobalKey _nowPlayingSpeedKey = GlobalKey();
  final GlobalKey _nowPlayingLyricsKey = GlobalKey();
  final GlobalKey _nowPlayingSleepTimerKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _scrollToQueue() {
    final queueContext = _queueKey.currentContext;
    if (queueContext != null) {
      Scrollable.ensureVisible(
        queueContext,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _onTrackTitleTapped(Track? track, AppLocalizations l10n) {
    if (track == null) return;
    widget.onCollapse();
    AppShell.openAlbum(
      context,
      artistLabel: track.artist.isNotEmpty ? track.artist : l10n.unknownArtist,
      albumLabel: track.album.isNotEmpty ? track.album : l10n.unknownAlbum,
      artistId: track.artistId,
      albumId: track.albumId,
    );
  }

  void _onArtistTapped(Track? track, AppLocalizations l10n) {
    if (track == null) return;
    widget.onCollapse();
    AppShell.openArtist(
      context,
      artistLabel: track.artist.isNotEmpty ? track.artist : l10n.unknownArtist,
      artistId: track.artistId,
    );
  }

  Widget _buildTrackOverflowMenu(
    BuildContext context,
    Track track,
    AppLocalizations l10n, {
    String? playlistId,
  }) {
    return PopupMenuButton<String>(
      key: const Key('now_playing_overflow_menu'),
      icon: const Icon(Icons.more_vert),
      tooltip: l10n.options,
      onSelected: (action) async {
        switch (action) {
          case 'add_to_playlist':
            PlaylistSelectSheet.show(context, [track.id]);
            break;
          case 'remove_from_playlist':
            if (playlistId != null && playlistId.isNotEmpty) {
              try {
                context.read<PlaylistBloc>().add(
                  PlaylistRemoveTracksRequested(
                    playlistId: playlistId,
                    trackIds: [track.id],
                  ),
                );
              } catch (_) {
                try {
                  if (getIt.isRegistered<PlaylistRepository>()) {
                    await getIt<PlaylistRepository>().removeTracksFromPlaylist(
                      playlistId,
                      [track.id],
                    );
                  }
                } catch (_) {}
              }
              if (!context.mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.removeFromPlaylist)));
            }
            break;
          case 'download':
            final details = track.remoteDetails;
            if (details != null) {
              try {
                final remoteBloc = context.read<RemoteBloc>();
                final remoteJobs = remoteBloc.state.jobs;
                final isAlreadyActive = remoteJobs.any(
                  (j) =>
                      j.serverId == details.$1 &&
                      j.remotePath == details.$2 &&
                      (j.status == DownloadStatus.queued ||
                          j.status == DownloadStatus.running ||
                          j.status == DownloadStatus.completed),
                );
                if (!isAlreadyActive) {
                  remoteBloc.add(
                    RemoteEnqueueDownloadRequested(
                      serverId: details.$1,
                      remotePath: details.$2,
                      displayName: track.title,
                    ),
                  );
                }
              } catch (_) {}
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.downloadQueued)));
            } else {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.savedLocally)));
            }
            break;
          case 'offload':
            await offloadTracksWithFeedback(
              context,
              trackIds: [track.id],
              singleTrackTitle: track.title,
              playlistId: playlistId,
            );
            break;
          case 'toggle_mixtape_visibility':
            final nowHidden = await MixtapeVisibilityService.shared
                .toggleTrackHidden(track.id);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  nowHidden
                      ? l10n.hiddenFromMixtapeSearch
                      : l10n.unhiddenFromMixtapeSearch,
                ),
              ),
            );
            break;
          case 'hide':
            try {
              if (getIt.isRegistered<LibraryRepository>()) {
                await getIt<LibraryRepository>().trashTrack(track.id);
              }
            } catch (_) {}
            if (!context.mounted) return;
            try {
              context.read<LibraryBloc>().add(const LibraryStarted());
            } catch (_) {}
            try {
              context.read<PlayerBloc>().add(const PlayerNextRequested());
            } catch (_) {}
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.trackHidden(track.title))),
            );
            break;
          case 'go_to_album':
            _onTrackTitleTapped(track, l10n);
            break;
          case 'go_to_artist':
            _onArtistTapped(track, l10n);
            break;
          case 'edit_tags':
            await showEditTagsModal(context, [track]);
            break;
          case 'sleep_timer':
            await SleepTimerBottomSheet.show(context);
            break;
          case 'audio_routing':
            await AudioRouteBottomSheet.show(context);
            break;
          case 'equalizer':
            if (!context.mounted) return;
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const EqualizerPage()),
            );
            break;
          case 'favorite':
            HapticFeedback.lightImpact();
            context.read<PlayerBloc>().add(
              PlayerTrackFavoriteToggled(track.id),
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  track.isFavorite
                      ? l10n.removedFromFavorites
                      : l10n.addedToFavorites,
                ),
              ),
            );
            break;
        }
      },
      itemBuilder: (context) {
        List<DownloadJob> remoteJobs = const [];
        try {
          remoteJobs = context.read<RemoteBloc>().state.jobs;
        } catch (_) {}
        final showOffload = canOffloadTrack(
          path: track.path,
          remotePath: track.remotePath,
          isPodcast: track.isPodcast,
          jobs: remoteJobs,
        );
        final isHiddenFromMixtape = MixtapeVisibilityService.shared
            .isTrackHidden(track.id);
        return [
          PopupMenuItem<String>(
            key: const Key('now_playing_menu_add_to_playlist'),
            value: 'add_to_playlist',
            child: Row(
              children: [
                const Icon(Icons.playlist_add),
                const SizedBox(width: 12),
                Text(l10n.addToPlaylist),
              ],
            ),
          ),
          if (playlistId != null && playlistId.isNotEmpty)
            PopupMenuItem<String>(
              key: const Key('now_playing_menu_remove_from_playlist'),
              value: 'remove_from_playlist',
              child: Row(
                children: [
                  const Icon(Icons.playlist_remove),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.removeFromPlaylist,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          if (showOffload)
            PopupMenuItem<String>(
              key: const Key('now_playing_menu_offload'),
              value: 'offload',
              child: Row(
                children: [
                  const Icon(Icons.file_download_off_outlined),
                  const SizedBox(width: 12),
                  Text(l10n.offload),
                ],
              ),
            )
          else
            PopupMenuItem<String>(
              key: const Key('now_playing_menu_download'),
              value: 'download',
              child: Row(
                children: [
                  const Icon(Icons.cloud_download),
                  const SizedBox(width: 12),
                  Text(l10n.download),
                ],
              ),
            ),
          PopupMenuItem<String>(
            key: const Key('now_playing_menu_mixtape_visibility'),
            value: 'toggle_mixtape_visibility',
            child: Row(
              children: [
                Icon(
                  isHiddenFromMixtape
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isHiddenFromMixtape
                        ? l10n.unhideFromMixtapeSearch
                        : l10n.hideFromMixtapeSearch,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuItem<String>(
            key: const Key('now_playing_menu_hide'),
            value: 'hide',
            child: Row(
              children: [
                const Icon(Icons.block),
                const SizedBox(width: 12),
                Text(l10n.hide),
              ],
            ),
          ),
          PopupMenuItem<String>(
            key: const Key('now_playing_menu_go_to_album'),
            value: 'go_to_album',
            child: Row(
              children: [
                const Icon(Icons.album),
                const SizedBox(width: 12),
                Text(l10n.goToAlbum),
              ],
            ),
          ),
          PopupMenuItem<String>(
            key: const Key('now_playing_menu_go_to_artist'),
            value: 'go_to_artist',
            child: Row(
              children: [
                const Icon(Icons.groups),
                const SizedBox(width: 12),
                Text(l10n.goToArtist),
              ],
            ),
          ),
          PopupMenuItem<String>(
            key: const Key('now_playing_menu_edit_tags'),
            value: 'edit_tags',
            child: Row(
              children: [
                const Icon(Icons.edit_note),
                const SizedBox(width: 12),
                Text(l10n.editTags),
              ],
            ),
          ),
          PopupMenuItem<String>(
            key: const Key('now_playing_menu_sleep_timer'),
            value: 'sleep_timer',
            child: Row(
              children: [
                const Icon(Icons.bedtime_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(l10n.sleepTimer, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
          PopupMenuItem<String>(
            key: const Key('now_playing_menu_audio_routing'),
            value: 'audio_routing',
            child: Row(
              children: [
                const Icon(Icons.cast),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(l10n.castAudio, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
          PopupMenuItem<String>(
            key: const Key('now_playing_menu_equalizer'),
            value: 'equalizer',
            child: Row(
              children: [
                const Icon(Icons.equalizer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(l10n.equalizer, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
          PopupMenuItem<String>(
            key: const Key('now_playing_menu_favorite'),
            value: 'favorite',
            child: Row(
              children: [
                SvgPicture.asset(
                  track.isFavorite
                      ? AppAssets.heartFilled
                      : AppAssets.heartOutline,
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(
                    Theme.of(context).colorScheme.primary,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    track.isFavorite
                        ? l10n.removeFromFavorites
                        : l10n.addToFavorites,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ];
      },
    );
  }

  /// Toggles the now-playing surface between lyrics and artwork/visualizer mode.
  void _toggleLyrics(BuildContext context, PlayerViewState state) {
    if (state.displayMode == NowPlayingDisplayMode.lyrics) {
      // Return to the appropriate non-lyrics mode
      final track = state.currentTrack;
      final hasArtwork =
          track?.artworkPath != null && track!.artworkPath!.isNotEmpty;
      final targetMode = hasArtwork
          ? NowPlayingDisplayMode.artwork
          : NowPlayingDisplayMode.visualizer;
      context.read<PlayerBloc>().add(PlayerDisplayModeChanged(targetMode));
      if (targetMode == NowPlayingDisplayMode.visualizer) {
        context.read<PlayerBloc>().add(
          const PlayerVisualizerViewportChanged(true),
        );
      } else {
        context.read<PlayerBloc>().add(
          const PlayerVisualizerViewportChanged(false),
        );
      }
    } else {
      context.read<PlayerBloc>().add(
        const PlayerDisplayModeChanged(NowPlayingDisplayMode.lyrics),
      );
      context.read<PlayerBloc>().add(
        const PlayerVisualizerViewportChanged(false),
      );
    }
  }

  /// Shows the episode description bottom sheet for podcasts.
  void _showDescriptionSheet(BuildContext context, Track track) {
    final desc = track.description?.trim();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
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
                track.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                track.artist,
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
                          AppLocalizations.of(
                            sheetContext,
                          ).noDescriptionAvailable,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return PrimaryScrollController(
      controller: _scrollController,
      child: AppShowcaseWrapper(
        pageKey: AppShowcaseKeys.nowPlaying,
        autoStart: widget.autoStartShowcase,
        showcaseKeys: [
          _nowPlayingScrubberKey,
          _nowPlayingControlsKey,
          _nowPlayingSpeedKey,
          _nowPlayingQueueKey,
          _nowPlayingLyricsKey,
          _nowPlayingSleepTimerKey,
        ],
        builder: (showcaseContext) => BlocBuilder<PlayerBloc, PlayerViewState>(
          buildWhen: (previous, current) =>
              previous.currentTrack != current.currentTrack ||
              previous.isPlaying != current.isPlaying ||
              previous.isBuffering != current.isBuffering ||
              previous.displayMode != current.displayMode ||
              previous.visualizerStyle != current.visualizerStyle ||
              previous.shuffleEnabled != current.shuffleEnabled ||
              previous.repeatMode != current.repeatMode ||
              previous.playbackSpeed != current.playbackSpeed ||
              previous.activePlaylistId != current.activePlaylistId ||
              previous.activePlaylistName != current.activePlaylistName ||
              previous.lyrics != current.lyrics ||
              previous.errorMessage != current.errorMessage ||
              previous.audioRoute != current.audioRoute ||
              !identical(previous.queue, current.queue),
          builder: (context, state) {
            final track = state.currentTrack;
            final headerTitle =
                (state.activePlaylistName != null &&
                    state.activePlaylistName!.trim().isNotEmpty)
                ? state.activePlaylistName!
                : ((track?.album != null && track!.album.trim().isNotEmpty)
                      ? track.album
                      : l10n.nowPlaying);
            final titleText = track?.title.isNotEmpty == true
                ? track!.title
                : l10n.unknownTitle;
            final artistText = track?.artist.isNotEmpty == true
                ? track!.artist
                : l10n.unknownArtist;

            return ScaffoldMessenger(
              child: Scaffold(
                appBar: isLandscape
                    ? null
                    : PreferredSize(
                        preferredSize: const Size.fromHeight(kToolbarHeight),
                        child: GestureDetector(
                          excludeFromSemantics: true,
                          behavior: HitTestBehavior.opaque,
                          onVerticalDragStart: widget.onDragStart,
                          onVerticalDragUpdate: widget.onDragUpdate,
                          onVerticalDragEnd: widget.onDragEnd,
                          onVerticalDragCancel: widget.onDragCancel,
                          onTap: _scrollToTop,
                          child: AppBar(
                            centerTitle: true,
                            title: BouncingMarqueeText(
                              text: headerTitle,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            leading: IconButton(
                              tooltip: l10n.collapsePlayer,
                              icon: const Icon(Icons.keyboard_arrow_down),
                              onPressed: widget.onCollapse,
                            ),
                            actions: [
                              AppShowcase(
                                showcaseKey: _nowPlayingSleepTimerKey,
                                title: l10n.sleepTimer,
                                description:
                                    l10n.showcaseNowPlayingSleepTimerDesc,
                                child: const _NowPlayingSleepTimerChip(),
                              ),
                              IconButton(
                                key: const Key('now_playing_cast_button'),
                                tooltip: l10n.castAudio,
                                icon: Icon(
                                  state.audioRoute.isWireless
                                      ? Icons.cast_connected
                                      : Icons.cast,
                                  color: state.audioRoute.isWireless
                                      ? Theme.of(context).colorScheme.primary
                                      : null,
                                ),
                                onPressed: () =>
                                    AudioRouteBottomSheet.show(context),
                              ),
                              if (track != null)
                                _buildTrackOverflowMenu(
                                  context,
                                  track,
                                  l10n,
                                  playlistId: state.activePlaylistId,
                                ),
                              const SizedBox(width: 8),
                            ],
                          ),
                        ),
                      ),
                body: SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (isLandscape) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 1,
                                child: LayoutBuilder(
                                  builder: (context, artConstraints) {
                                    final side = math.min(
                                      artConstraints.maxWidth,
                                      artConstraints.maxHeight,
                                    );
                                    if (side <= 0) {
                                      return const SizedBox.shrink();
                                    }
                                    return Center(
                                      child: SizedBox(
                                        width: side,
                                        height: side,
                                        child: NowPlayingSurface(state: state),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 32),
                              Expanded(
                                flex: 1,
                                child: SingleChildScrollView(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          IconButton(
                                            tooltip: l10n.collapsePlayer,
                                            icon: const Icon(
                                              Icons.keyboard_arrow_down,
                                            ),
                                            onPressed: widget.onCollapse,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: BouncingMarqueeText(
                                              text: headerTitle,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ),
                                          const _NowPlayingSleepTimerChip(
                                            isLandscape: true,
                                          ),
                                          IconButton(
                                            key: const Key(
                                              'now_playing_cast_button_landscape',
                                            ),
                                            tooltip: l10n.castAudio,
                                            icon: Icon(
                                              state.audioRoute.isWireless
                                                  ? Icons.cast_connected
                                                  : Icons.cast,
                                              color: state.audioRoute.isWireless
                                                  ? Theme.of(
                                                      context,
                                                    ).colorScheme.primary
                                                  : null,
                                            ),
                                            onPressed: () =>
                                                AudioRouteBottomSheet.show(
                                                  context,
                                                ),
                                          ),
                                          if (track != null) ...[
                                            _buildTrackOverflowMenu(
                                              context,
                                              track,
                                              l10n,
                                              playlistId:
                                                  state.activePlaylistId,
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      Center(
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Flexible(
                                              child: Semantics(
                                                button: true,
                                                label:
                                                    '${l10n.goToAlbum}: $titleText',
                                                child: Material(
                                                  type:
                                                      MaterialType.transparency,
                                                  child: InkWell(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                    onTap: () =>
                                                        _onTrackTitleTapped(
                                                          track,
                                                          l10n,
                                                        ),
                                                    child: ConstrainedBox(
                                                      constraints: const BoxConstraints(
                                                        minWidth:
                                                            kMinInteractiveDimension,
                                                        minHeight:
                                                            kMinInteractiveDimension,
                                                      ),
                                                      child: Align(
                                                        alignment:
                                                            Alignment.center,
                                                        widthFactor: 1.0,
                                                        heightFactor: 1.0,
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 4,
                                                                vertical: 2,
                                                              ),
                                                          child: BouncingMarqueeText(
                                                            text: titleText,
                                                            style:
                                                                Theme.of(
                                                                      context,
                                                                    )
                                                                    .textTheme
                                                                    .headlineSmall,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            if (track?.isExplicit == true) ...[
                                              const SizedBox(width: 6),
                                              Icon(
                                                Icons.explicit,
                                                size: 20,
                                                semanticLabel:
                                                    l10n.explicitContent,
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.onSurfaceVariant,
                                              ),
                                            ],
                                            if (track != null) ...[
                                              ExcludeSemantics(
                                                child: Text(
                                                  // ignore: avoid_hardcoded_text
                                                  ' • ',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodyLarge
                                                      ?.copyWith(
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                ),
                                              ),
                                              if (track.isRemote)
                                                Tooltip(
                                                  message: l10n.remoteLocation,
                                                  child: Icon(
                                                    Icons.cloud,
                                                    size: 20,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                                )
                                              else
                                                Tooltip(
                                                  message: l10n.savedLocally,
                                                  child: Icon(
                                                    Icons.download_for_offline,
                                                    size: 20,
                                                    color: Theme.of(
                                                      context,
                                                    ).colorScheme.primary,
                                                  ),
                                                ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Center(
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Flexible(
                                              child: Semantics(
                                                button: true,
                                                label:
                                                    '${l10n.goToArtist}: $artistText',
                                                child: Material(
                                                  type:
                                                      MaterialType.transparency,
                                                  child: InkWell(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                    onTap: () =>
                                                        _onArtistTapped(
                                                          track,
                                                          l10n,
                                                        ),
                                                    child: ConstrainedBox(
                                                      constraints: const BoxConstraints(
                                                        minWidth:
                                                            kMinInteractiveDimension,
                                                        minHeight:
                                                            kMinInteractiveDimension,
                                                      ),
                                                      child: Align(
                                                        alignment:
                                                            Alignment.center,
                                                        widthFactor: 1.0,
                                                        heightFactor: 1.0,
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 4,
                                                                vertical: 2,
                                                              ),
                                                          child: RepaintBoundary(
                                                            child: BouncingMarqueeText(
                                                              text: artistText,
                                                              style: Theme.of(context)
                                                                  .textTheme
                                                                  .bodyLarge
                                                                  ?.copyWith(
                                                                    color: Theme.of(
                                                                      context,
                                                                    ).colorScheme.onSurfaceVariant,
                                                                  ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            if (track != null) ...[
                                              ExcludeSemantics(
                                                child: Text(
                                                  // ignore: avoid_hardcoded_text
                                                  ' • ',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodyLarge
                                                      ?.copyWith(
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                ),
                                              ),
                                              Tooltip(
                                                message: track.qualityTooltip,
                                                child: track.isHighQuality
                                                    ? Icon(
                                                        Icons.high_quality,
                                                        size: 20,
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurfaceVariant,
                                                      )
                                                    : SvgPicture.asset(
                                                        AppAssets
                                                            .highQualityOff,
                                                        width: 20,
                                                        height: 20,
                                                        colorFilter:
                                                            ColorFilter.mode(
                                                              Theme.of(context)
                                                                  .colorScheme
                                                                  .onSurfaceVariant,
                                                              BlendMode.srcIn,
                                                            ),
                                                      ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      const _SeekBar(),
                                      const SizedBox(height: 16),
                                      _TransportControls(
                                        state: state,
                                        l10n: l10n,
                                      ),
                                      const SizedBox(height: 16),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Align(
                                              alignment: Alignment.centerLeft,
                                              child:
                                                  const _PlaybackSpeedDropdown(),
                                            ),
                                          ),
                                          if (track != null)
                                            FavoriteButton(
                                              key: const Key(
                                                'now_playing_favorite_button',
                                              ),
                                              isFavorite: track.isFavorite,
                                              tooltip: track.isFavorite
                                                  ? l10n.removeFromFavorites
                                                  : l10n.addToFavorites,
                                              onToggle: () {
                                                context.read<PlayerBloc>().add(
                                                  PlayerTrackFavoriteToggled(
                                                    track.id,
                                                  ),
                                                );
                                              },
                                            )
                                          else
                                            const SizedBox(
                                              width: 48,
                                              height: 48,
                                            ),
                                          if (MediaQuery.textScalerOf(
                                                    context,
                                                  ).scale(1.0) <=
                                                  1.0 &&
                                              l10n.queue.length <= 6)
                                            TextButton.icon(
                                              onPressed: () =>
                                                  QueueBottomSheet.show(
                                                    context,
                                                  ),
                                              icon: const Icon(
                                                Icons.queue_music,
                                              ),
                                              label: Text(l10n.queue),
                                            )
                                          else
                                            IconButton(
                                              onPressed: () =>
                                                  QueueBottomSheet.show(
                                                    context,
                                                  ),
                                              tooltip: l10n.queue,
                                              icon: const Icon(
                                                Icons.queue_music,
                                              ),
                                            ),
                                          Expanded(
                                            child: Align(
                                              alignment: Alignment.centerRight,
                                              child: track != null
                                                  ? IconButton(
                                                      icon: Icon(
                                                        track.isPodcast
                                                            ? Icons
                                                                  .article_outlined
                                                            : (state.displayMode ==
                                                                      NowPlayingDisplayMode
                                                                          .lyrics
                                                                  ? Icons.lyrics
                                                                  : Icons
                                                                        .lyrics_outlined),
                                                      ),
                                                      tooltip: track.isPodcast
                                                          ? l10n.episodeDescription
                                                          : l10n.lyrics,
                                                      onPressed: () {
                                                        if (track.isPodcast) {
                                                          _showDescriptionSheet(
                                                            context,
                                                            track,
                                                          );
                                                        } else {
                                                          _toggleLyrics(
                                                            context,
                                                            state,
                                                          );
                                                        }
                                                      },
                                                    )
                                                  : const SizedBox(
                                                      width: 48,
                                                      height: 48,
                                                    ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      // Miniplayer expand animates height from ~68 → full screen, so
                      // this page is laid out at intermediate heights. Let the
                      // portrait player size naturally inside the scroll container
                      // so scaled text is never shrunk back down by FittedBox.
                      const minPortraitPlayerHeight = 520.0;
                      final textScale = MediaQuery.textScalerOf(
                        context,
                      ).scale(1.0);
                      final extraTextHeight = textScale > 1.0
                          ? (textScale - 1.0) * 160.0
                          : 0.0;
                      final designHeight = math.max(
                        constraints.maxHeight,
                        minPortraitPlayerHeight + extraTextHeight,
                      );

                      return PrimaryScrollController(
                        controller: _scrollController,
                        child: SingleChildScrollView(
                          primary: true,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                            ).scaled(context),
                            child: Column(
                              children: [
                                SizedBox(
                                  height: designHeight,
                                  width: double.infinity,
                                  child: Column(
                                    children: [
                                      const SizedBox(height: 8),
                                      Expanded(
                                        child: LayoutBuilder(
                                          builder: (context, artConstraints) {
                                            final side = math.min(
                                              artConstraints.maxWidth,
                                              artConstraints.maxHeight,
                                            );
                                            if (side <= 0) {
                                              return const SizedBox.shrink();
                                            }
                                            return Center(
                                              child: SizedBox(
                                                width: side,
                                                height: side,
                                                child: NowPlayingSurface(
                                                  state: state,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Semantics(
                                              button: true,
                                              label:
                                                  '${l10n.goToAlbum}: $titleText',
                                              child: Material(
                                                type: MaterialType.transparency,
                                                child: InkWell(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  onTap: () =>
                                                      _onTrackTitleTapped(
                                                        track,
                                                        l10n,
                                                      ),
                                                  child: ConstrainedBox(
                                                    constraints: const BoxConstraints(
                                                      minWidth:
                                                          kMinInteractiveDimension,
                                                      minHeight:
                                                          kMinInteractiveDimension,
                                                    ),
                                                    child: Align(
                                                      alignment:
                                                          Alignment.center,
                                                      widthFactor: 1.0,
                                                      heightFactor: 1.0,
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 4,
                                                              vertical: 2,
                                                            ),
                                                        child: BouncingMarqueeText(
                                                          text: titleText,
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .headlineSmall,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          if (track?.isExplicit == true) ...[
                                            const SizedBox(width: 6),
                                            Icon(
                                              Icons.explicit,
                                              size: 20,
                                              semanticLabel:
                                                  l10n.explicitContent,
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.onSurfaceVariant,
                                            ),
                                          ],
                                          if (track != null) ...[
                                            ExcludeSemantics(
                                              child: Text(
                                                // ignore: avoid_hardcoded_text
                                                ' • ',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyLarge
                                                    ?.copyWith(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                            ),
                                            if (track.isRemote)
                                              Tooltip(
                                                message: l10n.remoteLocation,
                                                child: Icon(
                                                  Icons.cloud,
                                                  size: 20,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                              )
                                            else
                                              Tooltip(
                                                message: l10n.savedLocally,
                                                child: Icon(
                                                  Icons.download_for_offline,
                                                  size: 20,
                                                  color: Theme.of(
                                                    context,
                                                  ).colorScheme.primary,
                                                ),
                                              ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Semantics(
                                              button: true,
                                              label:
                                                  '${l10n.goToArtist}: $artistText',
                                              child: Material(
                                                type: MaterialType.transparency,
                                                child: InkWell(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  onTap: () => _onArtistTapped(
                                                    track,
                                                    l10n,
                                                  ),
                                                  child: ConstrainedBox(
                                                    constraints: const BoxConstraints(
                                                      minWidth:
                                                          kMinInteractiveDimension,
                                                      minHeight:
                                                          kMinInteractiveDimension,
                                                    ),
                                                    child: Align(
                                                      alignment:
                                                          Alignment.center,
                                                      widthFactor: 1.0,
                                                      heightFactor: 1.0,
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 4,
                                                              vertical: 2,
                                                            ),
                                                        child: RepaintBoundary(
                                                          child: BouncingMarqueeText(
                                                            text: artistText,
                                                            style: Theme.of(context)
                                                                .textTheme
                                                                .bodyLarge
                                                                ?.copyWith(
                                                                  color: Theme.of(
                                                                    context,
                                                                  ).colorScheme.onSurfaceVariant,
                                                                ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          if (track != null) ...[
                                            ExcludeSemantics(
                                              child: Text(
                                                // ignore: avoid_hardcoded_text
                                                ' • ',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyLarge
                                                    ?.copyWith(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                            ),
                                            Tooltip(
                                              message: track.qualityTooltip,
                                              child: track.isHighQuality
                                                  ? Icon(
                                                      Icons.high_quality,
                                                      size: 20,
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                    )
                                                  : SvgPicture.asset(
                                                      AppAssets.highQualityOff,
                                                      width: 20,
                                                      height: 20,
                                                      colorFilter:
                                                          ColorFilter.mode(
                                                            Theme.of(context)
                                                                .colorScheme
                                                                .onSurfaceVariant,
                                                            BlendMode.srcIn,
                                                          ),
                                                    ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      AppShowcase(
                                        showcaseKey: _nowPlayingScrubberKey,
                                        title: l10n.nowPlaying,
                                        description:
                                            l10n.showcaseNowPlayingScrubberDesc,
                                        child: const _SeekBar(),
                                      ),
                                      const SizedBox(height: 8),
                                      AppShowcase(
                                        showcaseKey: _nowPlayingControlsKey,
                                        title: l10n.playback,
                                        description:
                                            l10n.showcaseNowPlayingControlsDesc,
                                        child: _TransportControls(
                                          state: state,
                                          l10n: l10n,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Align(
                                              alignment: Alignment.centerLeft,
                                              child: AppShowcase(
                                                showcaseKey:
                                                    _nowPlayingSpeedKey,
                                                title: l10n.playbackSpeed,
                                                description: l10n
                                                    .showcaseNowPlayingSpeedDesc,
                                                child:
                                                    const _PlaybackSpeedDropdown(),
                                              ),
                                            ),
                                          ),
                                          AppShowcase(
                                            showcaseKey: _nowPlayingQueueKey,
                                            title: l10n.queue,
                                            description: l10n
                                                .showcaseNowPlayingQueueDesc,
                                            child:
                                                MediaQuery.textScalerOf(
                                                          context,
                                                        ).scale(1.0) <=
                                                        1.0 &&
                                                    l10n.queue.length <= 6
                                                ? TextButton.icon(
                                                    onPressed: _scrollToQueue,
                                                    icon: const Icon(
                                                      Icons.queue_music,
                                                    ),
                                                    label: Text(l10n.queue),
                                                  )
                                                : IconButton(
                                                    onPressed: _scrollToQueue,
                                                    tooltip: l10n.queue,
                                                    icon: const Icon(
                                                      Icons.queue_music,
                                                    ),
                                                  ),
                                          ),
                                          Expanded(
                                            child: Align(
                                              alignment: Alignment.centerRight,
                                              child: AppShowcase(
                                                showcaseKey:
                                                    _nowPlayingLyricsKey,
                                                title: track?.isPodcast == true
                                                    ? l10n.episodeDescription
                                                    : l10n.lyrics,
                                                description: l10n
                                                    .showcaseNowPlayingLyricsDesc,
                                                child: track != null
                                                    ? IconButton(
                                                        icon: Icon(
                                                          track.isPodcast
                                                              ? Icons
                                                                    .article_outlined
                                                              : (state.displayMode ==
                                                                        NowPlayingDisplayMode
                                                                            .lyrics
                                                                    ? Icons
                                                                          .lyrics
                                                                    : Icons
                                                                          .lyrics_outlined),
                                                        ),
                                                        tooltip: track.isPodcast
                                                            ? l10n.episodeDescription
                                                            : l10n.lyrics,
                                                        onPressed: () {
                                                          if (track.isPodcast) {
                                                            _showDescriptionSheet(
                                                              context,
                                                              track,
                                                            );
                                                          } else {
                                                            _toggleLyrics(
                                                              context,
                                                              state,
                                                            );
                                                          }
                                                        },
                                                      )
                                                    : const SizedBox(
                                                        width: 48,
                                                        height: 48,
                                                      ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                    ],
                                  ),
                                ),
                                KeyedSubtree(
                                  key: _queueKey,
                                  child: RepaintBoundary(
                                    child: _InlineQueueSection(l10n: l10n),
                                  ),
                                ),
                                const SizedBox(height: 32),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PlaybackSpeedDropdown extends StatelessWidget {
  const _PlaybackSpeedDropdown();

  static const List<double> _speeds = [
    0.25,
    0.50,
    0.75,
    1.0,
    1.25,
    1.50,
    1.75,
    2.0,
  ];

  static String _speedLabel(double speed) {
    if (speed == 0.25) return '0.25';
    if (speed == 0.50) return '0.50';
    if (speed == 0.75) return '0.75';
    if (speed == 1.0) return '1.0';
    if (speed == 1.25) return '1.25';
    if (speed == 1.50) return '1.50';
    if (speed == 1.75) return '1.75';
    if (speed == 2.0) return '2.0';
    return speed.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocSelector<PlayerBloc, PlayerViewState, double>(
      selector: (state) => state.playbackSpeed,
      builder: (context, speed) {
        final currentSpeed = _speeds.contains(speed) ? speed : 1.0;

        return ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          child: Center(
            widthFactor: 1.0,
            child: DropdownButtonHideUnderline(
              child: DropdownButton<double>(
                key: const ValueKey('now_playing_speed_dropdown'),
                value: currentSpeed,
                isDense: false,
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.arrow_drop_down, size: 20),
                borderRadius: BorderRadius.circular(12),
                dropdownColor: theme.colorScheme.surfaceContainerHighest,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
                selectedItemBuilder: (context) => _speeds.map((s) {
                  final label = _speedLabel(s);
                  return Center(
                    child: Text(
                      label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
                items: _speeds.map((s) {
                  final label = _speedLabel(s);
                  return DropdownMenuItem<double>(
                    key: ValueKey('now_playing_speed_$label'),
                    value: s,
                    child: Text(label),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    context.read<PlayerBloc>().add(
                      PlayerPlaybackSpeedChanged(val),
                    );
                  }
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SeekBar extends StatelessWidget {
  const _SeekBar();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayerViewState>(
      buildWhen: (previous, current) =>
          previous.position != current.position ||
          previous.bufferedPosition != current.bufferedPosition ||
          previous.duration != current.duration,
      builder: (context, state) => _SeekBarBody(state: state),
    );
  }
}

class _SeekBarBody extends StatefulWidget {
  const _SeekBarBody({required this.state});

  final PlayerViewState state;

  @override
  State<_SeekBarBody> createState() => _SeekBarBodyState();
}

class _SeekBarBodyState extends State<_SeekBarBody> {
  static bool _showRemainingTime = false;
  double? _dragValue;

  @visibleForTesting
  static void resetRemainingTimeForTesting() {
    _showRemainingTime = false;
  }

  @override
  Widget build(BuildContext context) {
    final maxMs = widget.state.duration.inMilliseconds
        .toDouble()
        .clamp(1.0, 1e12)
        .toDouble();
    final positionMs = widget.state.position.inMilliseconds
        .toDouble()
        .clamp(0.0, maxMs)
        .toDouble();

    final displayValue = (_dragValue ?? positionMs).clamp(0.0, maxMs);
    final displayPosition = Duration(milliseconds: displayValue.round());
    final remainingDuration = widget.state.duration > displayPosition
        ? widget.state.duration - displayPosition
        : Duration.zero;

    final isGlass = AdaptiveSurface.isGlassActive(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final l10n = AppLocalizations.of(context);
    final bufferedMs = widget.state.bufferedPosition.inMilliseconds
        .toDouble()
        .clamp(0.0, maxMs);

    Widget slider = Semantics(
      label: l10n.playbackPosition,
      child: Slider(
        value: displayValue,
        secondaryTrackValue: bufferedMs > 0 ? bufferedMs : null,
        max: maxMs,
        semanticFormatterCallback: (value) {
          final current = Duration(milliseconds: value.round());
          return '${_format(current)} / ${_format(widget.state.duration)}';
        },
        onChangeStart: (next) {
          setState(() {
            _dragValue = next;
          });
        },
        onChanged: (next) {
          setState(() {
            _dragValue = next;
          });
        },
        onChangeEnd: (next) {
          context.read<PlayerBloc>().add(
            PlayerSeeked(Duration(milliseconds: next.round())),
          );
          setState(() {
            _dragValue = null;
          });
        },
      ),
    );

    final secondaryTrackColor = theme.colorScheme.primary.withValues(
      alpha: isDark ? 0.38 : 0.28,
    );

    if (isGlass) {
      final isDragging = _dragValue != null;
      slider = SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: 5.0,
          trackShape: const RoundedRectSliderTrackShape(),
          activeTrackColor: theme.colorScheme.primary,
          secondaryActiveTrackColor: secondaryTrackColor,
          inactiveTrackColor: (isDark ? Colors.white : Colors.black).withValues(
            alpha: isDark ? 0.16 : 0.10,
          ),
          thumbColor: isDark ? Colors.white : theme.colorScheme.primary,
          thumbShape: RoundSliderThumbShape(
            enabledThumbRadius: isDragging ? 9.0 : 7.0,
            elevation: isDragging ? 4.0 : 2.0,
            pressedElevation: 6.0,
          ),
          overlayColor: theme.colorScheme.primary.withValues(
            alpha: isDragging ? 0.20 : 0.10,
          ),
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 18.0),
        ),
        child: slider,
      );
    } else {
      slider = SliderTheme(
        data: SliderTheme.of(
          context,
        ).copyWith(secondaryActiveTrackColor: secondaryTrackColor),
        child: slider,
      );
    }

    return Column(
      children: [
        slider,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(_format(displayPosition)),
            Semantics(
              button: true,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    setState(() {
                      _showRemainingTime = !_showRemainingTime;
                    });
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: kMinInteractiveDimension,
                      minWidth: kMinInteractiveDimension,
                    ),
                    child: Align(
                      alignment: Alignment.centerRight,
                      widthFactor: 1.0,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 16.0),
                        child: Text(
                          _showRemainingTime
                              ? '-${_format(remainingDuration)}'
                              : _format(widget.state.duration),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final h = d.inHours;
    if (h > 0) {
      return '$h:$m:$s';
    }
    return '${d.inMinutes}:$s';
  }
}

class _TransportControls extends StatelessWidget {
  const _TransportControls({required this.state, required this.l10n});

  final PlayerViewState state;
  final AppLocalizations l10n;

  Widget _buildToggleIcon({
    required IconData icon,
    required bool isActive,
    required ColorScheme colorScheme,
    double? size,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: size, color: isActive ? colorScheme.primary : null),
        const SizedBox(height: 2),
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? colorScheme.primary : Colors.transparent,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PlayerBloc>();
    final colorScheme = Theme.of(context).colorScheme;
    final isGlass = AdaptiveSurface.isGlassActive(context);
    final playPauseLabel = state.isBuffering
        ? l10n.buffering
        : (state.isPlaying ? l10n.pause : l10n.play);
    final shuffleLabel = state.shuffleEnabled
        ? l10n.shuffleOn
        : l10n.shuffleOff;
    final repeatActive = state.repeatMode != .off;
    final repeatLabel = switch (state.repeatMode) {
      .off => l10n.repeatOff,
      .all => l10n.repeatAll,
      .one => l10n.repeatOne,
    };
    final repeatIcon = switch (state.repeatMode) {
      .off => Icons.repeat,
      .all => Icons.repeat,
      .one => Icons.repeat_one,
    };

    if (isGlass) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Semantics(
              toggled: state.shuffleEnabled,
              child: IconButton(
                tooltip: shuffleLabel,
                style: state.shuffleEnabled
                    ? IconButton.styleFrom(
                        backgroundColor: colorScheme.primary.withValues(
                          alpha: 0.14,
                        ),
                      )
                    : null,
                onPressed: () => bloc.add(const PlayerShuffleToggled()),
                icon: _buildToggleIcon(
                  icon: Icons.shuffle,
                  isActive: state.shuffleEnabled,
                  colorScheme: colorScheme,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: l10n.skipPrevious,
              iconSize: 42,
              onPressed: () => bloc.add(const PlayerPreviousRequested()),
              icon: const Icon(Icons.skip_previous),
            ),
            const SizedBox(width: 2),
            IconButton(
              tooltip: l10n.replay10s,
              iconSize: 28,
              onPressed: () {
                final current = bloc.state;
                final newPos = current.position - const Duration(seconds: 10);
                bloc.add(
                  PlayerSeeked(newPos < Duration.zero ? Duration.zero : newPos),
                );
              },
              icon: const Icon(Icons.replay_10),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: playPauseLabel,
              iconSize: 56,
              onPressed: () => bloc.add(const PlayerPlayPauseToggled()),
              icon: state.isBuffering
                  ? SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        semanticsLabel: l10n.buffering,
                      ),
                    )
                  : Icon(state.isPlaying ? Icons.pause : Icons.play_arrow),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: l10n.forward10s,
              iconSize: 28,
              onPressed: () {
                final current = bloc.state;
                final newPos = current.position + const Duration(seconds: 10);
                bloc.add(
                  PlayerSeeked(
                    newPos > current.duration ? current.duration : newPos,
                  ),
                );
              },
              icon: const Icon(Icons.forward_10),
            ),
            const SizedBox(width: 2),
            IconButton(
              tooltip: l10n.skipNext,
              iconSize: 42,
              onPressed: () => bloc.add(const PlayerNextRequested()),
              icon: const Icon(Icons.skip_next),
            ),
            const SizedBox(width: 4),
            Semantics(
              toggled: repeatActive,
              child: IconButton(
                tooltip: repeatLabel,
                style: repeatActive
                    ? IconButton.styleFrom(
                        backgroundColor: colorScheme.primary.withValues(
                          alpha: 0.14,
                        ),
                      )
                    : null,
                onPressed: () => bloc.add(const PlayerRepeatCycled()),
                icon: _buildToggleIcon(
                  icon: repeatIcon,
                  isActive: repeatActive,
                  colorScheme: colorScheme,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Semantics(
            toggled: state.shuffleEnabled,
            child: IconButton(
              tooltip: shuffleLabel,
              style: state.shuffleEnabled
                  ? IconButton.styleFrom(
                      backgroundColor: colorScheme.primary.withValues(
                        alpha: 0.14,
                      ),
                    )
                  : null,
              onPressed: () => bloc.add(const PlayerShuffleToggled()),
              icon: _buildToggleIcon(
                icon: Icons.shuffle,
                isActive: state.shuffleEnabled,
                colorScheme: colorScheme,
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.skipPrevious,
            iconSize: 36,
            onPressed: () => bloc.add(const PlayerPreviousRequested()),
            icon: const Icon(Icons.skip_previous),
          ),
          IconButton(
            tooltip: l10n.replay10s,
            iconSize: 32,
            onPressed: () {
              final current = bloc.state;
              final newPos = current.position - const Duration(seconds: 10);
              bloc.add(
                PlayerSeeked(newPos < Duration.zero ? Duration.zero : newPos),
              );
            },
            icon: const Icon(Icons.replay_10),
          ),
          Tooltip(
            message: playPauseLabel,
            child: FilledButton(
              onPressed: () => bloc.add(const PlayerPlayPauseToggled()),
              style: FilledButton.styleFrom(
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(16),
              ),
              child: Semantics(
                label: playPauseLabel,
                excludeSemantics: true,
                child: state.isBuffering
                    ? SizedBox(
                        width: 36,
                        height: 36,
                        child: CircularProgressIndicator(
                          strokeWidth: 3.0,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            colorScheme.onPrimary,
                          ),
                        ),
                      )
                    : Icon(
                        state.isPlaying ? Icons.pause : Icons.play_arrow,
                        size: 36,
                      ),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.forward10s,
            iconSize: 32,
            onPressed: () {
              final current = bloc.state;
              final newPos = current.position + const Duration(seconds: 10);
              bloc.add(
                PlayerSeeked(
                  newPos > current.duration ? current.duration : newPos,
                ),
              );
            },
            icon: const Icon(Icons.forward_10),
          ),
          IconButton(
            tooltip: l10n.skipNext,
            iconSize: 36,
            onPressed: () => bloc.add(const PlayerNextRequested()),
            icon: const Icon(Icons.skip_next),
          ),
          Semantics(
            toggled: repeatActive,
            child: IconButton(
              tooltip: repeatLabel,
              style: repeatActive
                  ? IconButton.styleFrom(
                      backgroundColor: colorScheme.primary.withValues(
                        alpha: 0.14,
                      ),
                    )
                  : null,
              onPressed: () => bloc.add(const PlayerRepeatCycled()),
              icon: _buildToggleIcon(
                icon: repeatIcon,
                isActive: repeatActive,
                colorScheme: colorScheme,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineQueueSection extends StatelessWidget {
  const _InlineQueueSection({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    // Ignore amplitude/position ticks from the parent Now Playing rebuilds —
    // queue identity is preserved across those copyWith updates.
    return BlocBuilder<PlayerBloc, PlayerViewState>(
      buildWhen: (previous, current) =>
          !identical(previous.queue, current.queue) ||
          previous.currentTrack?.id != current.currentTrack?.id,
      builder: (context, state) {
        return _buildQueue(context, state);
      },
    );
  }

  Widget _buildQueue(BuildContext context, PlayerViewState state) {
    final showListArtwork = context.select<SettingsBloc, bool>(
      (b) => b.state.settings.showListArtwork,
    );
    final theme = Theme.of(context);
    final queue = state.queue;
    final currentTrack = state.currentTrack;
    final currentIndex = currentTrack != null
        ? queue.indexWhere((t) => t.id == currentTrack.id)
        : -1;
    final remainingCount = currentIndex >= 0
        ? queue.length - currentIndex
        : queue.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(Icons.queue_music, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.queue,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    // ignore: avoid_hardcoded_text
                    '$remainingCount ${l10n.tracks}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // const Divider(height: 1),
        const SizedBox(height: 8),
        if (remainingCount <= 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                l10n.queueIsEmpty,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else ...[
          Builder(
            builder: (context) {
              final isSpacious = context.appDensity == AppDensity.spacious;
              final artSize = isSpacious ? 44.0 : 32.0;
              final radius = artSize / 2;
              final queueSize = isSpacious ? 44.0 : 32.0;

              final isRtl = Directionality.of(context) == TextDirection.rtl;

              final swipeBackground = Container(
                color: theme.colorScheme.primary,
                alignment: isRtl ? Alignment.centerRight : Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: isRtl
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  children: isRtl
                      ? [
                          Text(
                            l10n.playNext,
                            style: TextStyle(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.playlist_play,
                            color: theme.colorScheme.onPrimary,
                          ),
                        ]
                      : [
                          Icon(
                            Icons.playlist_play,
                            color: theme.colorScheme.onPrimary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.playNext,
                            style: TextStyle(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                ),
              );

              final swipeSecondaryBackground = Container(
                color: theme.colorScheme.error,
                alignment: isRtl ? Alignment.centerLeft : Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: isRtl
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.end,
                  children: isRtl
                      ? [
                          Icon(
                            Icons.remove_circle,
                            color: theme.colorScheme.onError,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.remove,
                            style: TextStyle(
                              color: theme.colorScheme.onError,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ]
                      : [
                          Text(
                            l10n.remove,
                            style: TextStyle(
                              color: theme.colorScheme.onError,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.remove_circle,
                            color: theme.colorScheme.onError,
                          ),
                        ],
                ),
              );

              final textScale = MediaQuery.textScalerOf(
                context,
              ).scale(1.0).clamp(1.0, 2.5);
              final itemExtent = (72.0 * (1.0 + (textScale - 1.0) * 0.65))
                  .ceilToDouble();
              final reduceMotion = MediaQuery.disableAnimationsOf(context);
              final widgetsL10n = WidgetsLocalizations.of(context);

              return SizedBox(
                height: math.min(
                  MediaQuery.sizeOf(context).height * 0.55,
                  remainingCount * itemExtent,
                ),
                child: ReorderableListView.builder(
                  itemExtent: itemExtent,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  proxyDecorator: (child, index, animation) {
                    return AnimatedBuilder(
                      animation: animation,
                      builder: (context, child) {
                        final animValue = Curves.easeInOut.transform(
                          animation.value,
                        );
                        final elevation = animValue * 6.0;
                        return Material(
                          elevation: elevation,
                          shadowColor: Colors.black.withValues(alpha: 0.4),
                          color: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(12),
                          clipBehavior: Clip.antiAlias,
                          child: child,
                        );
                      },
                      child: child,
                    );
                  },
                  itemCount: remainingCount,
                  onReorderItem: (oldIndex, newIndex) {
                    final offset = currentIndex >= 0 ? currentIndex : 0;
                    context.read<PlayerBloc>().add(
                      PlayerQueueReordered(
                        oldIndex + offset,
                        newIndex + offset,
                      ),
                    );
                  },
                  itemBuilder: (context, index) {
                    final actualIndex =
                        index + (currentIndex >= 0 ? currentIndex : 0);
                    final isCurrent = actualIndex == currentIndex;
                    final rawItem = queue[actualIndex];
                    final item = (isCurrent && currentTrack != null)
                        ? currentTrack
                        : rawItem;
                    final isAfterCurrent =
                        currentIndex >= 0 && actualIndex > currentIndex;

                    Widget leadingWidget;
                    if (isCurrent) {
                      leadingWidget = Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.colorScheme.primaryContainer,
                        ),
                        child: Center(
                          child: ColorFiltered(
                            colorFilter: ColorFilter.mode(
                              theme.colorScheme.onPrimaryContainer,
                              BlendMode.srcIn,
                            ),
                            child: ExcludeSemantics(
                              child: Lottie.asset(
                                AppAssets.nowPlaying,
                                animate: !reduceMotion,
                                width: 20,
                                height: 20,
                              ),
                            ),
                          ),
                        ),
                      );
                    } else if (isAfterCurrent) {
                      final artwork = item.smallArtworkPath ?? item.artworkPath;
                      final hasArt = artwork != null && artwork.isNotEmpty;

                      if (hasArt) {
                        leadingWidget = ClipRRect(
                          borderRadius: BorderRadius.circular(radius),
                          child: Image.file(
                            File(artwork),
                            width: artSize,
                            height: artSize,
                            cacheWidth: (artSize * 3).toInt(),
                            cacheHeight: (artSize * 3).toInt(),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                CircleAvatar(
                                  radius: radius,
                                  backgroundColor:
                                      theme.colorScheme.primaryContainer,
                                  child: Icon(
                                    Icons.music_note,
                                    size: isSpacious ? 22 : 16,
                                    color: theme.colorScheme.onPrimaryContainer,
                                  ),
                                ),
                          ),
                        );
                      } else {
                        leadingWidget = CircleAvatar(
                          radius: radius,
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Icon(
                            Icons.music_note,
                            size: isSpacious ? 22 : 16,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        );
                      }
                    } else {
                      leadingWidget = SizedBox(
                        width: queueSize,
                        height: queueSize,
                        child: Center(
                          child: Icon(
                            Icons.history,
                            size: isSpacious ? 22 : 18,
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      );
                    }

                    final customActions =
                        <CustomSemanticsAction, VoidCallback>{};
                    if (!isCurrent) {
                      customActions[CustomSemanticsAction(
                        label: l10n.playNext,
                      )] = () {
                        final targetIndex = currentIndex >= 0
                            ? currentIndex + 1
                            : 0;
                        context.read<PlayerBloc>().add(
                          PlayerQueueReordered(actualIndex, targetIndex),
                        );
                      };
                      customActions[CustomSemanticsAction(
                        label: l10n.remove,
                      )] = () {
                        context.read<PlayerBloc>().add(
                          PlayerQueueItemRemoved(actualIndex),
                        );
                      };
                    }
                    if (index > 0) {
                      customActions[CustomSemanticsAction(
                        label: widgetsL10n.reorderItemUp,
                      )] = () {
                        context.read<PlayerBloc>().add(
                          PlayerQueueReordered(actualIndex, actualIndex - 1),
                        );
                      };
                    }
                    if (index < remainingCount - 1) {
                      customActions[CustomSemanticsAction(
                        label: widgetsL10n.reorderItemDown,
                      )] = () {
                        context.read<PlayerBloc>().add(
                          PlayerQueueReordered(actualIndex, actualIndex + 1),
                        );
                      };
                    }

                    return Semantics(
                      key: ValueKey('inline_queue_${item.id}_$actualIndex'),
                      customSemanticsActions: customActions,
                      child: Dismissible(
                        key: ValueKey(
                          'inline_queue_dismiss_${item.id}_$actualIndex',
                        ),
                        direction: isCurrent
                            ? DismissDirection.none
                            : DismissDirection.horizontal,
                        background: swipeBackground,
                        secondaryBackground: swipeSecondaryBackground,
                        confirmDismiss: (direction) async {
                          final isRemove = isRtl
                              ? direction == DismissDirection.startToEnd
                              : direction == DismissDirection.endToStart;

                          if (isRemove) {
                            context.read<PlayerBloc>().add(
                              PlayerQueueItemRemoved(actualIndex),
                            );
                            return false;
                          } else {
                            final targetIndex = currentIndex >= 0
                                ? currentIndex + 1
                                : 0;
                            context.read<PlayerBloc>().add(
                              PlayerQueueReordered(actualIndex, targetIndex),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  l10n.playingNextTrack(
                                    item.title.isEmpty
                                        ? l10n.unknownTitle
                                        : item.title,
                                  ),
                                ),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                            return false;
                          }
                        },
                        child: ListTile(
                          key: ValueKey('inline_tile_${item.id}_$actualIndex'),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 4.0,
                          ),
                          selected: isCurrent,
                          leading: showListArtwork ? leadingWidget : null,
                          title: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  item.title.isEmpty
                                      ? l10n.unknownTitle
                                      : item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isCurrent && !item.isPodcast) ...[
                                const SizedBox(width: 4),
                                Tooltip(
                                  message: item.qualityTooltip,
                                  child: item.isHighQuality
                                      ? Icon(
                                          Icons.high_quality,
                                          size: 16,
                                          color: theme
                                              .colorScheme
                                              .onSurfaceVariant,
                                        )
                                      : SvgPicture.asset(
                                          AppAssets.highQualityOff,
                                          width: 16,
                                          height: 16,
                                          colorFilter: ColorFilter.mode(
                                            theme.colorScheme.onSurfaceVariant,
                                            BlendMode.srcIn,
                                          ),
                                        ),
                                ),
                              ],
                            ],
                          ),
                          subtitle: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (item.isExplicit) ...[
                                Icon(
                                  Icons.explicit,
                                  size: 14,
                                  semanticLabel: l10n.explicitContent,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                              ],
                              Expanded(
                                child: Text(
                                  item.artist.isEmpty
                                      ? l10n.unknownArtist
                                      : item.artist,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ReorderableDelayedDragStartListener(
                                index: index,
                                child: const Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Icon(Icons.drag_handle),
                                ),
                              ),
                            ],
                          ),
                          onTap: () {
                            context.read<PlayerBloc>().add(
                              PlayerPlayTracks(
                                queue,
                                startIndex: actualIndex,
                                updateQueueOrigin: false,
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

/// Marquee text widget that scrolls back and forth repeatedly when text overflows single-line container.
class BouncingMarqueeText extends StatefulWidget {
  /// Creates a bouncing marquee text widget.
  const BouncingMarqueeText({
    super.key,
    required this.text,
    required this.style,
    this.textAlign = TextAlign.center,
  });

  /// The text string.
  final String text;

  /// Text style.
  final TextStyle? style;

  /// Text alignment when not scrolling.
  final TextAlign textAlign;

  /// Whether marquee scrolling animations should run.
  /// Set to false in tests to avoid infinite animation loops during pumpAndSettle.
  @visibleForTesting
  static bool enableAnimation = true;

  @override
  State<BouncingMarqueeText> createState() => _BouncingMarqueeTextState();
}

class _BouncingMarqueeTextState extends State<BouncingMarqueeText>
    with TickerProviderStateMixin {
  late ScrollController _scrollController;
  AnimationController? _animController;
  double _lastMaxScroll = -1;
  String? _cachedText;
  TextStyle? _cachedStyle;
  TextDirection? _cachedDirection;
  TextScaler? _cachedTextScaler;
  double? _cachedTextWidth;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void didUpdateWidget(covariant BouncingMarqueeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text || oldWidget.style != widget.style) {
      _stopAnimation();
      _lastMaxScroll = -1;
      _cachedText = null;
      _cachedStyle = null;
      _cachedTextWidth = null;
    }
  }

  void _updateAnimation(double maxScroll) {
    if (!mounted) return;
    if (maxScroll <= 0) {
      if (_animController != null) {
        _stopAnimation();
      }
      _lastMaxScroll = 0;
      return;
    }

    if ((maxScroll - _lastMaxScroll).abs() > 1.0 || _animController == null) {
      _lastMaxScroll = maxScroll;
      _startAnimation(maxScroll);
    }
  }

  void _startAnimation(double maxScroll) {
    if (!BouncingMarqueeText.enableAnimation) return;
    _animController?.dispose();
    final durationMs = (maxScroll * 40).clamp(2500.0, 10000.0).toInt();
    _animController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: durationMs + 2000),
    );

    final animation = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(0), weight: 20),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0,
          end: maxScroll,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 60,
      ),
      TweenSequenceItem(tween: ConstantTween(maxScroll), weight: 20),
    ]).animate(_animController!);

    animation.addListener(() {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(animation.value);
      }
    });

    _animController!.repeat(reverse: true);
  }

  void _stopAnimation() {
    _animController?.dispose();
    _animController = null;
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _animController?.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = widget.style ?? DefaultTextStyle.of(context).style;
    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    if (reduceMotion) {
      if (_animController != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _stopAnimation();
        });
      }
      return Text(
        widget.text,
        style: widget.style,
        textAlign: widget.textAlign,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final double textWidth;
        if (_cachedText == widget.text &&
            _cachedStyle == textStyle &&
            _cachedDirection == textDirection &&
            _cachedTextScaler == textScaler &&
            _cachedTextWidth != null) {
          textWidth = _cachedTextWidth!;
        } else {
          final textPainter = TextPainter(
            text: TextSpan(text: widget.text, style: textStyle),
            maxLines: 1,
            textDirection: textDirection,
            textScaler: textScaler,
          )..layout(maxWidth: double.infinity);
          textWidth = textPainter.width;
          textPainter.dispose();
          _cachedText = widget.text;
          _cachedStyle = textStyle;
          _cachedDirection = textDirection;
          _cachedTextScaler = textScaler;
          _cachedTextWidth = textWidth;
        }

        final maxWidth = constraints.maxWidth;
        final overflows = maxWidth.isFinite && textWidth > maxWidth;

        if (!overflows) {
          if (_animController != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _stopAnimation();
            });
          }
          return Text(
            widget.text,
            style: widget.style,
            textAlign: widget.textAlign,
            maxLines: 1,
          );
        }

        final maxScroll = textWidth - maxWidth;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _updateAnimation(maxScroll);
          }
        });

        final scrollView = SingleChildScrollView(
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          child: Text(widget.text, style: widget.style, maxLines: 1),
        );

        return RepaintBoundary(
          child: AnimatedBuilder(
            animation: _scrollController,
            builder: (context, _) {
              final currentScroll = _scrollController.hasClients
                  ? _scrollController.offset
                  : 0.0;
              final maxScrollExtent = _scrollController.hasClients
                  ? _scrollController.position.maxScrollExtent
                  : maxScroll;

              const fadeDistance = 20.0;
              final leftAlpha = (currentScroll / fadeDistance).clamp(0.0, 1.0);
              final rightAlpha = maxScrollExtent > 0
                  ? ((maxScrollExtent - currentScroll) / fadeDistance).clamp(
                      0.0,
                      1.0,
                    )
                  : 0.0;

              final leftColor = Color.lerp(
                Colors.black,
                Colors.transparent,
                leftAlpha,
              )!;
              final rightColor = Color.lerp(
                Colors.black,
                Colors.transparent,
                rightAlpha,
              )!;

              return ShaderMask(
                shaderCallback: (Rect bounds) {
                  return LinearGradient(
                    colors: [leftColor, Colors.black, Colors.black, rightColor],
                    stops: const [0.0, 0.08, 0.92, 1.0],
                  ).createShader(bounds);
                },
                blendMode: BlendMode.dstIn,
                child: scrollView,
              );
            },
          ),
        );
      },
    );
  }
}

class _NowPlayingSleepTimerChip extends StatelessWidget {
  const _NowPlayingSleepTimerChip({this.isLandscape = false});

  final bool isLandscape;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<PlayerBloc, PlayerViewState, SleepTimerState>(
      selector: (state) => state.sleepTimer,
      builder: (context, sleepTimer) {
        if (!sleepTimer.isActive) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.only(right: 4),
          child: ActionChip(
            key: Key(
              isLandscape
                  ? 'now_playing_sleep_timer_chip_landscape'
                  : 'now_playing_sleep_timer_chip',
            ),
            avatar: const Icon(Icons.bedtime, size: 16),
            label: Text(
              sleepTimer.formattedRemaining,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            onPressed: () => SleepTimerBottomSheet.show(context),
          ),
        );
      },
    );
  }
}

/// Preview of NowPlayingPage layout structure.
@PagePreview(name: 'NowPlayingPage Preview')
Widget nowPlayingPagePreview() {
  final dummyTrack = Track(
    id: 'preview_np',
    title: 'Midnight City',
    artist: 'M83',
    album: 'Hurry Up, We\'re Dreaming',
    durationMs: 243000,
    format: 'mp3',
    source: TrackSource.local,
    createdAt: DateTime.now(),
    path: '/path/to/midnight_city.mp3',
  );
  return Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      leading: IconButton(
        icon: const Icon(Icons.keyboard_arrow_down),
        onPressed: () {},
      ),
      title: const Text('Now Playing'),
      centerTitle: true,
      actions: [
        IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
      ],
    ),
    body: Column(
      children: [
        Expanded(
          child: Center(
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                color: Colors.deepPurple,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.album, size: 96, color: Colors.white),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              Text(
                dummyTrack.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                dummyTrack.artist,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: const Icon(Icons.skip_previous, size: 36),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.play_circle_fill, size: 64),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_next, size: 36),
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
