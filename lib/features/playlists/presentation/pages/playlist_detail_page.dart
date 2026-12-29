// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/services/connectivity_service.dart';
import 'package:ember_audio/features/remote/data/services/remote_cache_manager.dart';

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/haptic_long_press.dart';
import 'package:ember_audio/core/presentation/widgets/alphabet_scroll_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/core/presentation/widgets/artwork_pie.dart';
import 'package:ember_audio/core/presentation/widgets/favorites_artwork.dart';
import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
import 'package:ember_audio/core/presentation/widgets/surface_dimmed.dart';
import 'package:ember_audio/core/presentation/widgets/track_download_status_icon.dart';
import 'package:ember_audio/core/presentation/widgets/track_options_bottom_sheet.dart';
import 'package:ember_audio/core/utils/locale_collator.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/widgets/multi_select_app_bar.dart';
import 'package:ember_audio/features/library/presentation/widgets/slidable_tile.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/widgets/playlist_add_tracks_sheet.dart';
import 'package:ember_audio/features/playlists/presentation/widgets/playlist_edit_dialog.dart';
import 'package:ember_audio/features/playlists/presentation/widgets/playlist_reorder_bottom_sheet.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

Future<List<Track>> _hydrateTracksByIds(List<String> ids) async {
  if (ids.isEmpty) return const [];
  final result = await getIt<LibraryRepository>().getTracksByIds(ids);
  return result.fold(onFailure: (_) => const <Track>[], onSuccess: (t) => t);
}

Future<List<Track>> _hydrateOverviews(List<TrackOverview> overviews) {
  return _hydrateTracksByIds(
    overviews.map((o) => o.id).toList(growable: false),
  );
}

Future<Track?> _hydrateTrack(String id) async {
  final result = await getIt<LibraryRepository>().getTrackById(id);
  return result.fold(onFailure: (_) => null, onSuccess: (t) => t);
}

/// Collects `(serverId, remotePath)` pairs for jobs that are already queued,
/// running, or completed so they are not enqueued again.
Set<(String, String)> _activeOrCompletedRemoteKeys(
  List<DownloadJob> remoteJobs,
) {
  final activeKeys = <(String, String)>{};
  for (final job in remoteJobs) {
    if (job.status == DownloadStatus.queued ||
        job.status == DownloadStatus.running ||
        job.status == DownloadStatus.completed) {
      activeKeys.add((job.serverId, job.remotePath));
    }
  }
  return activeKeys;
}

/// Returns `true` when at least one track in [tracks] is a remote track that
/// does not already have an active or completed download job in [remoteJobs].
bool _hasDownloadableTracks(
  List<TrackOverview> tracks,
  List<DownloadJob> remoteJobs,
) {
  Set<(String, String)>? activeKeys;
  for (final track in tracks) {
    final details = track.remoteDetails;
    if (details == null) continue;
    activeKeys ??= _activeOrCompletedRemoteKeys(remoteJobs);
    if (!activeKeys.contains(details)) {
      return true;
    }
  }
  return false;
}

/// Starts [selected] immediately, then expands to the full playlist queue
/// without restarting the already-playing track.
Future<void> _playPlaylistFromOverviews(
  BuildContext context, {
  required List<TrackOverview> overviews,
  required int startIndex,
  required String playlistId,
  required String playlistName,
}) async {
  if (overviews.isEmpty) return;
  final safeIndex = startIndex.clamp(0, overviews.length - 1);
  final selected = await _hydrateTrack(overviews[safeIndex].id);
  if (selected == null || !context.mounted) return;

  context.read<PlayerBloc>().add(
    PlayerPlayTracks(
      [selected],
      startIndex: 0,
      activePlaylistId: playlistId,
      activePlaylistName: playlistName,
    ),
  );

  final fullTracks = await _hydrateOverviews(overviews);
  if (!context.mounted || fullTracks.isEmpty) return;

  final fullIndex = fullTracks.indexWhere((t) => t.id == selected.id);
  context.read<PlayerBloc>().add(
    PlayerPlayTracks(
      fullTracks,
      startIndex: fullIndex >= 0 ? fullIndex : 0,
      activePlaylistId: playlistId,
      activePlaylistName: playlistName,
      preservePlayback: true,
    ),
  );
}

/// Playlist detail with reorderable track list and play action.
class PlaylistDetailPage extends StatefulWidget {
  /// Creates the playlist detail page.
  const PlaylistDetailPage({super.key, required this.playlist});

  /// Playlist being viewed.
  final Playlist playlist;

  @override
  State<PlaylistDetailPage> createState() => _PlaylistDetailPageState();
}

class _PlaylistDetailPageState extends State<PlaylistDetailPage> {
  final ScrollController _scrollController = ScrollController();
  bool _isSelectionMode = false;
  final Set<String> _selectedTrackIds = {};

  final GlobalKey _playlistHeaderKey = GlobalKey();
  File? _playlistCoverFile;
  File? _playlistBgFile;
  int _imageVersion = 0;

  String? _getAlphaScrollField(PlaylistSortOption sortBy) {
    return switch (sortBy) {
      PlaylistSortOption.title => 'title',
      PlaylistSortOption.artist => 'artist',
      PlaylistSortOption.album => 'album',
      PlaylistSortOption.dateAddedAsc ||
      PlaylistSortOption.dateAddedDesc ||
      PlaylistSortOption.custom => null,
    };
  }

  String _alphaScrollName(TrackOverview track, String? alphaScrollField) {
    switch (alphaScrollField) {
      case 'artist':
        return track.artist;
      case 'album':
        return track.album;
      default:
        return track.title;
    }
  }

  @override
  void didUpdateWidget(covariant PlaylistDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playlist.id != widget.playlist.id) {
      _loadImages();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadImages();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<PlaylistBloc>().add(PlaylistWatchTracks(widget.playlist.id));
    });
  }

  Future<void> _loadImages({bool evict = false}) async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final coverFile = File(
        p.join(docs.path, 'playlists', '${widget.playlist.id}.jpg'),
      );
      final bgFile = File(
        p.join(docs.path, 'playlists', '${widget.playlist.id}_bg.jpg'),
      );

      final hasCover = await coverFile.exists() && await coverFile.length() > 0;
      final hasBg = await bgFile.exists() && await bgFile.length() > 0;

      if (evict) {
        ArtworkPie.clearCache();
        MediaTileMetrics.clearCache();

        if (await coverFile.exists()) {
          await FileImage(coverFile).evict();
          if (!hasCover) {
            try {
              await coverFile.delete();
            } catch (_) {}
          }
        }
        if (await bgFile.exists()) {
          await FileImage(bgFile).evict();
          if (!hasBg) {
            try {
              await bgFile.delete();
            } catch (_) {}
          }
        }
      }

      if (mounted) {
        final newCover = hasCover ? coverFile : null;
        final newBg = hasBg ? bgFile : null;
        final changed =
            _playlistCoverFile?.path != newCover?.path ||
            _playlistBgFile?.path != newBg?.path ||
            evict;

        if (changed) {
          setState(() {
            _playlistCoverFile = newCover;
            _playlistBgFile = newBg;
            if (evict) {
              _imageVersion++;
            }
          });
        }
      }
    } catch (_) {}
  }

  double _getScrollProgress() {
    if (!_scrollController.hasClients ||
        _scrollController.positions.length != 1) {
      return 0.0;
    }
    final offset = _scrollController.offset;
    double headerHeight = 220.0;
    final renderBox = _playlistHeaderKey.currentContext?.findRenderObject();
    if (renderBox is RenderBox && renderBox.hasSize) {
      headerHeight = renderBox.size.height + 16.0;
    }
    final startOffset = (headerHeight - 70.0).clamp(20.0, 400.0);
    final endOffset = headerHeight + 10.0;
    final progress = ((offset - startOffset) / (endOffset - startOffset)).clamp(
      0.0,
      1.0,
    );
    return Curves.easeOutCubic.transform(progress);
  }

  Widget _buildAppBarTitle(
    BuildContext context,
    Playlist playlist,
    List<TrackOverview> tracks,
  ) {
    final l10n = AppLocalizations.of(context);
    return AnimatedBuilder(
      animation: _scrollController,
      builder: (context, _) {
        final curveVal = _getScrollProgress();
        if (curveVal <= 0.0) {
          return const SizedBox.shrink();
        }

        final trackArtworkPaths = tracks
            .map((t) => t.smallArtworkPath ?? t.artworkPath)
            .whereType<String>()
            .where(
              (p) =>
                  p.isNotEmpty &&
                  !p.startsWith('remote://') &&
                  !p.startsWith('http'),
            )
            .toSet()
            .toList();

        final layoutMode = context.select<SettingsBloc, LayoutMode>(
          (b) => b.state.settings.layoutMode,
        );
        final isTile = layoutMode == LayoutMode.tile;

        return Opacity(
          opacity: curveVal,
          child: Transform.scale(
            scale: 0.75 + (0.25 * curveVal),
            child: GestureDetector(
              onTap: () {
                if (_scrollController.hasClients) {
                  _scrollController.animateTo(
                    0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                  );
                }
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: isTile ? BoxShape.rectangle : BoxShape.circle,
                      borderRadius: isTile ? BorderRadius.circular(6) : null,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: 0.25 * curveVal,
                          ),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: widget.playlist.isSystem
                        ? FavoritesArtwork(
                            size: 32,
                            isCircle: !isTile,
                            borderRadius: isTile
                                ? BorderRadius.circular(6)
                                : null,
                          )
                        : isTile
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: _playlistCoverFile != null
                                ? Image.file(
                                    _playlistCoverFile!,
                                    key: ValueKey(
                                      'appbar_cover_${widget.playlist.id}_$_imageVersion',
                                    ),
                                    width: 32,
                                    height: 32,
                                    fit: BoxFit.cover,
                                    gaplessPlayback: true,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            ArtworkPie(
                                              artworkPaths: trackArtworkPaths,
                                              size: 32,
                                              borderRadius: 6,
                                              fallbackIcon: Icons.queue_music,
                                            ),
                                  )
                                : ArtworkPie(
                                    artworkPaths: trackArtworkPaths,
                                    size: 32,
                                    borderRadius: 6,
                                    fallbackIcon: Icons.queue_music,
                                  ),
                          )
                        : (_playlistCoverFile != null
                              ? CircleAvatar(
                                  key: ValueKey(
                                    'appbar_avatar_${widget.playlist.id}_$_imageVersion',
                                  ),
                                  radius: 16,
                                  backgroundImage: FileImage(
                                    _playlistCoverFile!,
                                  ),
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.tertiaryContainer,
                                )
                              : ArtworkPie(
                                  artworkPaths: trackArtworkPaths,
                                  size: 32,
                                  isCircle: true,
                                  fallbackIcon: Icons.queue_music,
                                )),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      widget.playlist.isSystem ? l10n.favorites : playlist.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildAppBarActions(
    BuildContext context,
    Playlist playlist,
    List<TrackOverview> tracks,
    AppLocalizations l10n,
  ) {
    final isPlaying = context.select<PlayerBloc, bool>(
      (b) => b.state.isPlaying,
    );
    final isPlaylistPlaying = context.select<PlayerBloc, bool>(
      (b) => b.state.activePlaylistName == playlist.name,
    );
    final shuffleEnabled = context.select<PlayerBloc, bool>(
      (b) => b.state.shuffleEnabled,
    );

    return [
      if (!playlist.isMoodGenerated)
        IconButton(
          tooltip: l10n.addToPlaylist,
          icon: const Icon(Icons.playlist_add),
          onPressed: () {
            PlaylistAddTracksSheet.show(
              context,
              playlist: playlist,
              initialTrackIds: tracks.map((t) => t.id).toSet(),
            );
          },
        ),
      AnimatedBuilder(
        animation: _scrollController,
        builder: (context, _) {
          final curveVal = _getScrollProgress();
          if (curveVal <= 0.0) {
            return const SizedBox.shrink();
          }

          return ClipRect(
            child: Align(
              alignment: Alignment.centerRight,
              widthFactor: curveVal,
              child: Opacity(
                opacity: curveVal,
                child: Transform.scale(
                  scale: 0.75 + (0.25 * curveVal),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: l10n.shuffle,
                        icon: Icon(
                          Icons.shuffle,
                          color: shuffleEnabled
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                        onPressed: () {
                          context.read<PlayerBloc>().add(
                            const PlayerShuffleToggled(),
                          );
                        },
                      ),
                      IconButton(
                        tooltip: (isPlaying && isPlaylistPlaying)
                            ? l10n.pause
                            : l10n.play,
                        icon: Icon(
                          (isPlaying && isPlaylistPlaying)
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_filled,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        onPressed: tracks.isEmpty
                            ? null
                            : () async {
                                if (isPlaylistPlaying) {
                                  context.read<PlayerBloc>().add(
                                    const PlayerPlayPauseToggled(),
                                  );
                                  return;
                                }
                                final fullTracks = await _hydrateOverviews(
                                  tracks,
                                );
                                if (!context.mounted || fullTracks.isEmpty) {
                                  return;
                                }
                                final isShuffle = context
                                    .read<PlayerBloc>()
                                    .state
                                    .shuffleEnabled;
                                if (isShuffle) {
                                  final shuffled = List<Track>.from(fullTracks)
                                    ..shuffle();
                                  context.read<PlayerBloc>().add(
                                    PlayerPlayTracks(
                                      shuffled,
                                      activePlaylistId: playlist.id,
                                      activePlaylistName: playlist.name,
                                    ),
                                  );
                                } else {
                                  await _playPlaylistFromOverviews(
                                    context,
                                    overviews: tracks,
                                    startIndex: 0,
                                    playlistId: playlist.id,
                                    playlistName: playlist.name,
                                  );
                                }
                              },
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert),
                        onSelected: (value) async {
                          if (value == 'reorder') {
                            showPlaylistReorderBottomSheet(
                              context,
                              playlistId: playlist.id,
                            );
                          } else if (value == 'sort') {
                            _showSortDialog(context, playlist, tracks);
                          } else if (value == 'download_all') {
                            _enqueueTrackDownloads(context, tracks);
                          } else if (value == 'edit') {
                            _showEditDialog(context, playlist);
                          } else if (value == 'regenerate') {
                            context.read<PlaylistBloc>().add(
                              PlaylistRegenerateRequested(playlist.id),
                            );
                          } else if (value == 'delete') {
                            _confirmDeletePlaylist(context, playlist);
                          }
                        },
                        itemBuilder: (context) {
                          final canReorder =
                              tracks.length > 1 && !playlist.isMoodGenerated;
                          final canSort = tracks.isNotEmpty;
                          List<DownloadJob> remoteJobs = const [];
                          try {
                            remoteJobs = context.read<RemoteBloc>().state.jobs;
                          } catch (_) {}
                          final canDownloadAll = _hasDownloadableTracks(
                            tracks,
                            remoteJobs,
                          );
                          return [
                            if (canReorder)
                              PopupMenuItem(
                                value: 'reorder',
                                child: Row(
                                  children: [
                                    const Icon(Icons.reorder),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        l10n.reorder,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (canSort)
                              PopupMenuItem(
                                value: 'sort',
                                child: Row(
                                  children: [
                                    const Icon(Icons.sort),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        l10n.sort,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (canDownloadAll)
                              PopupMenuItem(
                                key: const Key('playlist_menu_download_all'),
                                value: 'download_all',
                                child: Row(
                                  children: [
                                    const Icon(Icons.cloud_download),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        l10n.downloadAllTracks,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (!playlist.isSystem)
                              PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    const Icon(Icons.edit),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        l10n.renamePlaylist,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (playlist.isMoodGenerated)
                              PopupMenuItem(
                                value: 'regenerate',
                                child: Row(
                                  children: [
                                    const Icon(Icons.refresh),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        l10n.regeneratePlaylist,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (!playlist.isSystem)
                              PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    const Icon(Icons.delete_outline),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        l10n.deletePlaylist,
                                        overflow: TextOverflow.ellipsis,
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
                ),
              ),
            ),
          );
        },
      ),
    ];
  }

  void _showSortDialog(
    BuildContext context,
    Playlist playlist,
    List<TrackOverview> tracks,
  ) {
    final l10n = AppLocalizations.of(context);
    final collator = LocaleCollator.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.sortPlaylist),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(l10n.tracks),
                onTap: () {
                  Navigator.pop(dialogContext);
                  _sortOverviewTracks(
                    context,
                    playlist.id,
                    tracks,
                    (a, b) => collator.compareMedia(a.title, b.title),
                    PlaylistSortOption.title,
                  );
                },
              ),
              ListTile(
                title: Text(l10n.artist),
                onTap: () {
                  Navigator.pop(dialogContext);
                  _sortOverviewTracks(
                    context,
                    playlist.id,
                    tracks,
                    (a, b) => collator.compareMedia(a.artist, b.artist),
                    PlaylistSortOption.artist,
                  );
                },
              ),
              ListTile(
                title: Text(l10n.albums),
                onTap: () {
                  Navigator.pop(dialogContext);
                  _sortFullTracks(
                    context,
                    playlist.id,
                    tracks,
                    (a, b) => collator.compareMedia(a.album, b.album),
                    PlaylistSortOption.album,
                  );
                },
              ),
              ListTile(
                title: Text(l10n.oldestAdded),
                onTap: () {
                  Navigator.pop(dialogContext);
                  _sortFullTracks(
                    context,
                    playlist.id,
                    tracks,
                    (a, b) => a.createdAt.compareTo(b.createdAt),
                    PlaylistSortOption.dateAddedAsc,
                  );
                },
              ),
              ListTile(
                title: Text(l10n.newestAdded),
                onTap: () {
                  Navigator.pop(dialogContext);
                  _sortFullTracks(
                    context,
                    playlist.id,
                    tracks,
                    (a, b) => b.createdAt.compareTo(a.createdAt),
                    PlaylistSortOption.dateAddedDesc,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _sortOverviewTracks(
    BuildContext context,
    String playlistId,
    List<TrackOverview> tracks,
    int Function(TrackOverview a, TrackOverview b) comparator,
    PlaylistSortOption sortBy,
  ) {
    if (tracks.isEmpty) return;
    final sorted = List<TrackOverview>.from(tracks)..sort(comparator);
    context.read<PlaylistBloc>().add(
      PlaylistReorderRequested(
        playlistId: playlistId,
        orderedTrackIds: sorted.map((t) => t.id).toList(),
        sortBy: sortBy,
      ),
    );
  }

  Future<void> _sortFullTracks(
    BuildContext context,
    String playlistId,
    List<TrackOverview> tracks,
    int Function(Track a, Track b) comparator,
    PlaylistSortOption sortBy,
  ) async {
    if (tracks.isEmpty) return;
    final fullTracks = await _hydrateOverviews(tracks);
    if (!context.mounted || fullTracks.isEmpty) return;
    final sorted = List<Track>.from(fullTracks)..sort(comparator);
    context.read<PlaylistBloc>().add(
      PlaylistReorderRequested(
        playlistId: playlistId,
        orderedTrackIds: sorted.map((t) => t.id).toList(),
        sortBy: sortBy,
      ),
    );
  }

  Future<void> _showEditDialog(BuildContext context, Playlist playlist) async {
    final result = await PlaylistEditDialog.show(
      context,
      playlist: playlist,
      existingCoverFile: _playlistCoverFile,
      existingBgFile: _playlistBgFile,
    );

    if (result == null || result.name.isEmpty || !context.mounted) {
      return;
    }

    final bloc = context.read<PlaylistBloc>();
    final updateFuture = bloc.stream
        .firstWhere((s) => !s.isMutating)
        .timeout(const Duration(seconds: 5), onTimeout: () => bloc.state);

    bloc.add(
      PlaylistUpdateRequested(
        id: playlist.id,
        name: result.name,
        description: result.description,
        coverFile: result.newCoverFile,
        removeCover: result.removeCover,
        bgFile: result.newBgFile,
        removeBg: result.removeBg,
      ),
    );
    await updateFuture;
    await _loadImages(evict: true);
  }

  Future<void> _confirmDeletePlaylist(
    BuildContext context,
    Playlist playlist,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.deletePlaylist),
          content: Text(l10n.confirmDelete),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      context.read<PlaylistBloc>().add(PlaylistDeleteRequested(playlist.id));
      Navigator.of(context).pop();
    }
  }

  void _toggleSelection(String trackId) {
    setState(() {
      if (_selectedTrackIds.contains(trackId)) {
        _selectedTrackIds.remove(trackId);
        if (_selectedTrackIds.isEmpty) {
          _isSelectionMode = false;
        }
      } else {
        _selectedTrackIds.add(trackId);
      }
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _selectedTrackIds.clear();
      _isSelectionMode = false;
    });
  }

  /// Enqueues downloads for all downloadable remote tracks in [targetTracks],
  /// skipping tracks already queued, running, or completed, and displays a
  /// snackbar with the enqueued file count.
  int _enqueueTrackDownloads(
    BuildContext context,
    List<TrackOverview> targetTracks,
  ) {
    RemoteBloc? remoteBloc;
    try {
      remoteBloc = context.read<RemoteBloc>();
    } catch (_) {
      return 0;
    }

    final activeOrCompletedKeys = _activeOrCompletedRemoteKeys(
      remoteBloc.state.jobs,
    );
    var count = 0;
    for (final overview in targetTracks) {
      final details = overview.remoteDetails;
      if (details == null || !activeOrCompletedKeys.add(details)) {
        continue;
      }
      remoteBloc.add(
        RemoteEnqueueDownloadRequested(
          serverId: details.$1,
          remotePath: details.$2,
          displayName: overview.title,
        ),
      );
      count++;
    }

    if (mounted && count > 0) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.enqueuedFilesCount(count))));
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasActiveTrack = context.select<PlayerBloc, bool>(
      (b) => b.state.currentTrack != null,
    );

    return PrimaryScrollController(
      controller: _scrollController,
      child: AppShowcaseWrapper(
        pageKey: AppShowcaseKeys.playlistDetail,
        showcaseKeys: [_playlistHeaderKey],
        builder: (showcaseContext) => BlocBuilder<PlaylistBloc, PlaylistState>(
          builder: (context, state) {
            final currentPlaylist = state.playlists.firstWhere(
              (p) => p.id == widget.playlist.id,
              orElse: () => widget.playlist,
            );
            final alphaScrollField = _getAlphaScrollField(
              currentPlaylist.sortBy,
            );
            final tracks = state.selectedPlaylistId == currentPlaylist.id
                ? state.selectedTrackOverviews
                : const <TrackOverview>[];
            final isAllSelected =
                tracks.isNotEmpty && _selectedTrackIds.length == tracks.length;

            final headerWidget = AppShowcase(
              showcaseKey: _playlistHeaderKey,
              title: currentPlaylist.name,
              description: l10n.showcasePlaylistHeaderDesc,
              child: _PlaylistHeader(
                key: ValueKey('header_${currentPlaylist.id}_$_imageVersion'),
                playlist: currentPlaylist,
                tracks: tracks,
                coverFile: _playlistCoverFile,
                bgFile: _playlistBgFile,
                imageVersion: _imageVersion,
                onEdit: currentPlaylist.isSystem
                    ? null
                    : () => _showEditDialog(context, currentPlaylist),
                onSort: () => _showSortDialog(context, currentPlaylist, tracks),
                onDownloadAll: () => _enqueueTrackDownloads(context, tracks),
              ),
            );

            final appBar = _isSelectionMode
                ? MultiSelectAppBar(
                    selectedCount: _selectedTrackIds.length,
                    onClose: _exitSelectionMode,
                    isAllSelected: isAllSelected,
                    onToggleSelectAll: () {
                      setState(() {
                        if (isAllSelected) {
                          _selectedTrackIds.clear();
                          _isSelectionMode = false;
                        } else {
                          _selectedTrackIds.addAll(tracks.map((t) => t.id));
                        }
                      });
                    },
                    actions: [
                      TrackMultiSelectMenuButton(
                        key: const Key('playlist_detail_multi_select_menu'),
                        selectedOverviews: tracks
                            .where((t) => _selectedTrackIds.contains(t.id))
                            .toList(growable: false),
                        onExitSelectionMode: _exitSelectionMode,
                        isPlaylistDetail: true,
                        playlistId: currentPlaylist.id,
                        canReorder:
                            tracks.length > 1 &&
                            !currentPlaylist.isMoodGenerated,
                      ),
                    ],
                  )
                : AppBar(
                    centerTitle: true,
                    title: _buildAppBarTitle(context, currentPlaylist, tracks),
                    actions: _buildAppBarActions(
                      context,
                      currentPlaylist,
                      tracks,
                      l10n,
                    ),
                  );

            return Scaffold(
              appBar: appBar,
              body: tracks.isEmpty
                  ? Column(
                      children: [
                        headerWidget,
                        Expanded(
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (currentPlaylist.isSystem)
                                  SvgPicture.asset(
                                    AppAssets.heartOutline,
                                    width: 48,
                                    height: 48,
                                    colorFilter: ColorFilter.mode(
                                      Theme.of(context).colorScheme.primary,
                                      BlendMode.srcIn,
                                    ),
                                  )
                                else
                                  Icon(
                                    Icons.queue_music,
                                    size: 48,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.4),
                                  ),
                                const SizedBox(height: 16),
                                Text(
                                  currentPlaylist.isSystem
                                      ? l10n.noFavoritesYet
                                      : l10n.emptyPlaylist,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                if (currentPlaylist.isSystem) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.noFavoritesYetDesc,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurfaceVariant,
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : AlphabetScrollWrapper<TrackOverview>(
                      items: tracks,
                      getItemName: (track) =>
                          _alphaScrollName(track, alphaScrollField),
                      scrollController: _scrollController,
                      headerHeight: 220.0,
                      itemHeight: 72.0,
                      separatorHeight: 1.0,
                      bottomPadding: context.bottomBarSpacing(
                        hasActiveTrack: hasActiveTrack,
                      ),
                      enabled: alphaScrollField != null,
                      child: CustomScrollView(
                        controller: _scrollController,
                        slivers: [
                          SliverToBoxAdapter(child: headerWidget),
                          SliverPadding(
                            padding: EdgeInsets.only(
                              bottom: context.bottomBarSpacing(
                                hasActiveTrack: hasActiveTrack,
                              ),
                            ),
                            sliver: SliverList.separated(
                              itemCount: tracks.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, trackIndex) {
                                final track = tracks[trackIndex];
                                final artwork =
                                    track.smallArtworkPath ?? track.artworkPath;
                                final hasArt =
                                    artwork != null &&
                                    artwork.isNotEmpty &&
                                    !artwork.startsWith('remote://') &&
                                    !artwork.startsWith('http://') &&
                                    !artwork.startsWith('https://');

                                final isSpacious =
                                    context.appDensity == AppDensity.spacious;
                                final artSize = isSpacious ? 56.0 : 40.0;
                                final radius = artSize / 2;

                                Widget leadingWidget;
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
                                      gaplessPlayback: true,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              CircleAvatar(
                                                radius: radius,
                                                backgroundColor: Theme.of(
                                                  context,
                                                ).colorScheme.primaryContainer,
                                                child: Icon(
                                                  Icons.music_note,
                                                  size: isSpacious ? 28 : 24,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onPrimaryContainer,
                                                ),
                                              ),
                                    ),
                                  );
                                } else {
                                  leadingWidget = CircleAvatar(
                                    radius: radius,
                                    backgroundColor: Theme.of(
                                      context,
                                    ).colorScheme.primaryContainer,
                                    child: Icon(
                                      Icons.music_note,
                                      size: isSpacious ? 28 : 24,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onPrimaryContainer,
                                    ),
                                  );
                                }

                                return _PlaylistTrackTileItem(
                                  key: ValueKey(track.id),
                                  track: track,
                                  trackIndex: trackIndex,
                                  playlistTracks: tracks,
                                  currentPlaylist: currentPlaylist,
                                  leadingWidget: leadingWidget,
                                  l10n: l10n,
                                  isSelected: _selectedTrackIds.contains(
                                    track.id,
                                  ),
                                  isSelectionMode: _isSelectionMode,
                                  onToggleSelection: _toggleSelection,
                                  onEnterSelectionMode: () {
                                    setState(() {
                                      _isSelectionMode = true;
                                      _toggleSelection(track.id);
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }
}

class _PlaylistHeader extends StatefulWidget {
  const _PlaylistHeader({
    super.key,
    required this.playlist,
    required this.tracks,
    this.coverFile,
    this.bgFile,
    this.imageVersion = 0,
    this.onEdit,
    this.onSort,
    this.onDownloadAll,
  });

  final Playlist playlist;
  final List<TrackOverview> tracks;
  final File? coverFile;
  final File? bgFile;
  final int imageVersion;
  final VoidCallback? onEdit;
  final VoidCallback? onSort;
  final VoidCallback? onDownloadAll;

  @override
  State<_PlaylistHeader> createState() => _PlaylistHeaderState();
}

class _PlaylistHeaderState extends State<_PlaylistHeader> {
  bool _hasBgError = false;
  bool _hasCoverError = false;

  @override
  void didUpdateWidget(covariant _PlaylistHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bgFile != widget.bgFile ||
        oldWidget.coverFile != widget.coverFile ||
        oldWidget.imageVersion != widget.imageVersion) {
      _hasBgError = false;
      _hasCoverError = false;
    }
  }

  static String? _getTrackArtworkKey(TrackOverview t) {
    final p =
        t.artworkPath ??
        t.largeArtworkPath ??
        t.mediumArtworkPath ??
        t.smallArtworkPath;
    if (p == null) return null;
    final trimmed = p.trim();
    if (trimmed.isEmpty ||
        trimmed.startsWith('remote://') ||
        trimmed.startsWith('http://') ||
        trimmed.startsWith('https://')) {
      return null;
    }
    return trimmed;
  }

  static File? _getUniformArtworkFile(List<TrackOverview> tracks) {
    if (tracks.isEmpty) return null;

    final firstKey = _getTrackArtworkKey(tracks.first);
    if (firstKey == null) return null;

    for (final t in tracks) {
      final key = _getTrackArtworkKey(t);
      if (key == null || key != firstKey) {
        return null;
      }
    }

    final candidates = [
      tracks.first.largeArtworkPath,
      tracks.first.artworkPath,
      tracks.first.mediumArtworkPath,
      tracks.first.smallArtworkPath,
    ];

    for (final path in candidates) {
      if (path != null && path.trim().isNotEmpty) {
        final trimmed = path.trim();
        if (!trimmed.startsWith('remote://') &&
            !trimmed.startsWith('http://') &&
            !trimmed.startsWith('https://')) {
          final file = File(trimmed);
          if (file.existsSync() && file.lengthSync() > 0) {
            return file;
          }
        }
      }
    }

    return null;
  }

  String _formatTotalDuration(List<TrackOverview> tracks) {
    final totalMs = tracks.fold<int>(0, (sum, t) => sum + t.durationMs);
    final duration = Duration(milliseconds: totalMs);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final playlist = widget.playlist;
    final playlistTitle = playlist.isSystem ? l10n.favorites : playlist.name;
    final playlistDesc = playlist.isSystem
        ? l10n.favoritesDescription
        : playlist.description;
    final hasDescription =
        playlistDesc != null && playlistDesc.trim().isNotEmpty;

    final effectiveBg =
        widget.bgFile ??
        widget.coverFile ??
        _getUniformArtworkFile(widget.tracks);
    final hasBgImage = !_hasBgError && effectiveBg != null;

    final textColor = hasBgImage
        ? Colors.white
        : Theme.of(context).colorScheme.onSurface;
    final subtextColor = hasBgImage
        ? Colors.white70
        : Theme.of(context).colorScheme.onSurfaceVariant;

    final showArtwork = context.select<SettingsBloc, bool>(
      (b) => b.state.settings.showListArtwork,
    );
    final layoutMode = context.select<SettingsBloc, LayoutMode>(
      (b) => b.state.settings.layoutMode,
    );
    final isTile = layoutMode == LayoutMode.tile;

    Widget avatarChild;
    if (widget.playlist.isSystem) {
      avatarChild = FavoritesArtwork(
        size: 80,
        isCircle: !isTile,
        borderRadius: isTile ? BorderRadius.circular(12) : null,
      );
    } else if (showArtwork && widget.coverFile != null && !_hasCoverError) {
      if (isTile) {
        avatarChild = ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            widget.coverFile!,
            key: ValueKey(
              'header_cover_${widget.playlist.id}_${widget.imageVersion}',
            ),
            width: 80,
            height: 80,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (context, error, stackTrace) => ArtworkPie(
              artworkPaths: widget.tracks
                  .map((t) => t.smallArtworkPath ?? t.artworkPath ?? '')
                  .where(
                    (p) =>
                        p.isNotEmpty &&
                        !p.startsWith('remote://') &&
                        !p.startsWith('http'),
                  )
                  .toSet()
                  .toList(),
              size: 80,
              borderRadius: 12,
              fallbackIcon: Icons.queue_music,
            ),
          ),
        );
      } else {
        avatarChild = CircleAvatar(
          key: ValueKey(
            'header_avatar_${widget.playlist.id}_${widget.imageVersion}',
          ),
          radius: 40,
          backgroundImage: FileImage(widget.coverFile!),
          onBackgroundImageError: (exception, stackTrace) {
            if (mounted) {
              setState(() {
                _hasCoverError = true;
              });
            }
          },
          backgroundColor: hasBgImage
              ? Colors.grey.shade800
              : Theme.of(context).colorScheme.tertiaryContainer,
        );
      }
    } else if (showArtwork) {
      final artworkPaths = widget.tracks
          .map((t) => t.smallArtworkPath ?? t.artworkPath ?? '')
          .where(
            (p) =>
                p.isNotEmpty &&
                !p.startsWith('remote://') &&
                !p.startsWith('http'),
          )
          .toSet()
          .toList();
      avatarChild = isTile
          ? ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ArtworkPie(
                artworkPaths: artworkPaths,
                size: 80,
                borderRadius: 12,
                fallbackIcon: Icons.queue_music,
              ),
            )
          : ArtworkPie(
              artworkPaths: artworkPaths,
              size: 80,
              isCircle: true,
              fallbackIcon: Icons.queue_music,
            );
    } else {
      avatarChild = const SizedBox.shrink();
    }

    if (hasBgImage && showArtwork) {
      avatarChild = Container(
        decoration: BoxDecoration(
          shape: isTile ? BoxShape.rectangle : BoxShape.circle,
          borderRadius: isTile ? BorderRadius.circular(12) : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: avatarChild,
      );
    }

    return Container(
      key: ValueKey(
        'header_container_${widget.playlist.id}_${widget.imageVersion}',
      ),
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8).scaled(context),
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ).scaled(context),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        image: hasBgImage
            ? DecorationImage(
                image: FileImage(effectiveBg),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withValues(alpha: 0.65),
                  BlendMode.darken,
                ),
                onError: (exception, stackTrace) {
                  if (mounted) {
                    setState(() {
                      _hasBgError = true;
                    });
                  }
                },
              )
            : null,
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showArtwork) ...[avatarChild, const SizedBox(width: 16)],
                  Expanded(
                    child: Padding(
                      padding: showArtwork
                          ? const EdgeInsets.only(right: 28)
                          : const EdgeInsets.all(0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            playlistTitle,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                  shadows: hasBgImage
                                      ? [
                                          Shadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.5,
                                            ),
                                            blurRadius: 4,
                                          ),
                                        ]
                                      : null,
                                ),
                          ),
                          const SizedBox(height: 4),
                          BlocBuilder<PlayerBloc, PlayerViewState>(
                            buildWhen: (prev, curr) {
                              return prev.currentTrack?.id !=
                                      curr.currentTrack?.id ||
                                  prev.activePlaylistName !=
                                      curr.activePlaylistName ||
                                  prev.activePlaylistId !=
                                      curr.activePlaylistId ||
                                  prev.queue != curr.queue ||
                                  prev.duration != curr.duration ||
                                  (curr.currentTrack != null &&
                                      prev.position.inSeconds !=
                                          curr.position.inSeconds);
                            },
                            builder: (context, playerState) {
                              final currentId = playerState.currentTrack?.id;
                              final isPlaylistActive =
                                  (playerState.activePlaylistId != null &&
                                      playerState.activePlaylistId ==
                                          playlist.id) ||
                                  playerState.activePlaylistName ==
                                      playlist.name;
                              final hasQueue = playerState.queue.isNotEmpty;
                              final queueCount = hasQueue
                                  ? playerState.queue.length
                                  : widget.tracks.length;
                              final playingIndex =
                                  isPlaylistActive && currentId != null
                                  ? (hasQueue
                                        ? playerState.queue.indexWhere(
                                            (t) => t.id == currentId,
                                          )
                                        : widget.tracks.indexWhere(
                                            (t) => t.id == currentId,
                                          ))
                                  : -1;

                              var subtitle = l10n.tracksWithDuration(
                                widget.tracks.length,
                                widget.tracks.isNotEmpty ? 'true' : 'false',
                                widget.tracks.isNotEmpty
                                    ? _formatTotalDuration(widget.tracks)
                                    : '',
                              );

                              if (playingIndex != -1) {
                                final remainingCount =
                                    queueCount - 1 - playingIndex;
                                int remainingMs = 0;
                                if (hasQueue) {
                                  for (
                                    int i = playingIndex + 1;
                                    i < playerState.queue.length;
                                    i++
                                  ) {
                                    remainingMs +=
                                        playerState.queue[i].durationMs;
                                  }
                                } else {
                                  for (
                                    int i = playingIndex + 1;
                                    i < widget.tracks.length;
                                    i++
                                  ) {
                                    remainingMs += widget.tracks[i].durationMs;
                                  }
                                }
                                final fallbackDurationMs = hasQueue
                                    ? playerState.queue[playingIndex].durationMs
                                    : widget.tracks[playingIndex].durationMs;
                                final currentTotal =
                                    playerState.duration.inMilliseconds > 0
                                    ? playerState.duration.inMilliseconds
                                    : fallbackDurationMs;
                                remainingMs +=
                                    (currentTotal -
                                            playerState.position.inMilliseconds)
                                        .clamp(0, currentTotal);

                                final d = Duration(milliseconds: remainingMs);
                                final hours = d.inHours;
                                final minutes = d.inMinutes.remainder(60);
                                final seconds = d.inSeconds.remainder(60);
                                final remStr = hours > 0
                                    ? '${hours}h ${minutes}m'
                                    : minutes > 0
                                    ? '${minutes}m ${seconds}s'
                                    : '${seconds}s';

                                subtitle +=
                                    ' • ${l10n.tracksRemainingSubtitle(remainingCount, remStr)}';
                              }

                              return Text(
                                subtitle,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: subtextColor),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (hasDescription) ...[
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 120),
                  child: SingleChildScrollView(
                    primary: false,
                    child: Text(
                      playlistDesc,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: subtextColor),
                    ),
                  ),
                ),
              ],
              SizedBox(height: showArtwork || hasDescription ? 8 : 4),
              _PlaylistOptionsRow(
                playlist: playlist,
                tracks: widget.tracks,
                textColor: textColor,
                onSort: widget.onSort,
                onDownloadAll: widget.onDownloadAll,
              ),
            ],
          ),
          if (widget.onEdit != null)
            Positioned(
              top: -8,
              right: -8,
              child: IconButton(
                tooltip: l10n.edit,
                icon: Icon(
                  Icons.edit,
                  size: 20,
                  color: hasBgImage ? Colors.white70 : null,
                ),
                onPressed: widget.onEdit,
              ),
            ),
        ],
      ),
    );
  }
}

/// Options row inside playlist container header.
class _PlaylistOptionsRow extends StatelessWidget {
  const _PlaylistOptionsRow({
    required this.playlist,
    required this.tracks,
    required this.textColor,
    this.onSort,
    this.onDownloadAll,
  });

  final Playlist playlist;
  final List<TrackOverview> tracks;
  final Color textColor;
  final VoidCallback? onSort;
  final VoidCallback? onDownloadAll;

  @override
  Widget build(BuildContext context) {
    final shuffleEnabled = context.select<PlayerBloc, bool>(
      (b) => b.state.shuffleEnabled,
    );
    final isPlaying = context.select<PlayerBloc, bool>(
      (b) => b.state.isPlaying,
    );
    final isPlaylistPlaying = context.select<PlayerBloc, bool>(
      (b) => b.state.activePlaylistName == playlist.name,
    );
    final l10n = AppLocalizations.of(context);
    final canReorder = tracks.length > 1 && !playlist.isMoodGenerated;
    final canSort = tracks.isNotEmpty;
    final hasRemoteTracks = tracks.any((t) => t.remoteDetails != null);
    bool canDownloadAll = false;
    try {
      canDownloadAll = context.select<RemoteBloc, bool>(
        (b) => hasRemoteTracks && _hasDownloadableTracks(tracks, b.state.jobs),
      );
    } catch (_) {
      canDownloadAll = false;
    }

    final actionButtonStyle = IconButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      minimumSize: const Size(
        kMinInteractiveDimension,
        kMinInteractiveDimension,
      ),
      visualDensity: VisualDensity.standard,
    );
    final playButtonStyle = IconButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      minimumSize: const Size(
        kMinInteractiveDimension,
        kMinInteractiveDimension,
      ),
      visualDensity: VisualDensity.standard,
    );

    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // Shuffle Toggle
          IconButton(
            style: actionButtonStyle,
            tooltip: l10n.shuffle,
            icon: Icon(
              Icons.shuffle,
              color: shuffleEnabled
                  ? Theme.of(context).colorScheme.primary
                  : textColor.withValues(alpha: 0.6),
            ),
            onPressed: () {
              context.read<PlayerBloc>().add(const PlayerShuffleToggled());
            },
          ),

          // Play / Pause Playlist
          IconButton(
            style: playButtonStyle,
            iconSize: 44,
            tooltip: (isPlaying && isPlaylistPlaying) ? l10n.pause : l10n.play,
            icon: Icon(
              (isPlaying && isPlaylistPlaying)
                  ? Icons.pause_circle_filled
                  : Icons.play_circle_filled,
              color: Theme.of(context).colorScheme.primary,
            ),
            onPressed: tracks.isEmpty
                ? null
                : () async {
                    if (isPlaylistPlaying) {
                      context.read<PlayerBloc>().add(
                        const PlayerPlayPauseToggled(),
                      );
                      return;
                    }
                    final fullTracks = await _hydrateOverviews(tracks);
                    if (!context.mounted || fullTracks.isEmpty) return;
                    final isShuffle = context
                        .read<PlayerBloc>()
                        .state
                        .shuffleEnabled;
                    if (isShuffle) {
                      final shuffled = List<Track>.from(fullTracks)..shuffle();
                      context.read<PlayerBloc>().add(
                        PlayerPlayTracks(
                          shuffled,
                          activePlaylistId: playlist.id,
                          activePlaylistName: playlist.name,
                        ),
                      );
                    } else {
                      await _playPlaylistFromOverviews(
                        context,
                        overviews: tracks,
                        startIndex: 0,
                        playlistId: playlist.id,
                        playlistName: playlist.name,
                      );
                    }
                  },
          ),

          // Reorder Sheet
          IconButton(
            style: actionButtonStyle,
            tooltip: l10n.reorder,
            icon: Icon(
              Icons.reorder,
              color: canReorder ? textColor : textColor.withValues(alpha: 0.38),
            ),
            onPressed: canReorder
                ? () {
                    showPlaylistReorderBottomSheet(
                      context,
                      playlistId: playlist.id,
                    );
                  }
                : null,
          ),

          // Sort Dialog
          IconButton(
            style: actionButtonStyle,
            tooltip: l10n.sort,
            icon: Icon(
              Icons.sort,
              color: canSort ? textColor : textColor.withValues(alpha: 0.38),
            ),
            onPressed: canSort ? onSort : null,
          ),

          // Download All Tracks
          if (hasRemoteTracks)
            IconButton(
              key: const Key('playlist_header_download_all_button'),
              style: actionButtonStyle,
              tooltip: l10n.downloadAllTracks,
              icon: Icon(
                Icons.cloud_download,
                color: canDownloadAll
                    ? textColor
                    : textColor.withValues(alpha: 0.38),
              ),
              onPressed: canDownloadAll ? onDownloadAll : null,
            ),

          if (playlist.isMoodGenerated)
            IconButton(
              style: actionButtonStyle,
              tooltip: l10n.regeneratePlaylist,
              icon: Icon(Icons.refresh, color: textColor),
              onPressed: () {
                context.read<PlaylistBloc>().add(
                  PlaylistRegenerateRequested(playlist.id),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _PlaylistTrackTileItem extends StatefulWidget {
  const _PlaylistTrackTileItem({
    super.key,
    required this.track,
    required this.trackIndex,
    required this.playlistTracks,
    required this.currentPlaylist,
    required this.leadingWidget,
    required this.l10n,
    required this.isSelected,
    required this.isSelectionMode,
    required this.onToggleSelection,
    required this.onEnterSelectionMode,
  });

  final TrackOverview track;
  final int trackIndex;
  final List<TrackOverview> playlistTracks;
  final Playlist currentPlaylist;
  final Widget leadingWidget;
  final AppLocalizations l10n;
  final bool isSelected;
  final bool isSelectionMode;
  final ValueChanged<String> onToggleSelection;
  final VoidCallback onEnterSelectionMode;

  @override
  State<_PlaylistTrackTileItem> createState() => _PlaylistTrackTileItemState();
}

class _PlaylistTrackTileItemState extends State<_PlaylistTrackTileItem> {
  bool _isCached = false;
  bool _isOffline = ConnectivityService().isOffline;
  StreamSubscription<bool>? _connectivitySub;

  @override
  void initState() {
    super.initState();
    _checkCacheStatus();
    _connectivitySub = ConnectivityService().onConnectivityChanged.listen((
      offline,
    ) {
      if (mounted) {
        setState(() {
          _isOffline = offline;
        });
        if (offline) {
          _checkCacheStatus();
        }
      }
    });
  }

  @override
  void didUpdateWidget(covariant _PlaylistTrackTileItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.track != widget.track) {
      _checkCacheStatus();
    }
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }

  void _checkCacheStatus() {
    final isRemote =
        widget.track.source == .remote ||
        widget.track.source == .sftp ||
        widget.track.path.startsWith('remote://');
    if (!isRemote) {
      _isCached = true;
      return;
    }
    // Only check cache when offline, since remote tracks are playable over network
    // and offline availability indicators are only visible when offline.
    if (!_isOffline) {
      return;
    }
    const RemoteCacheManager().isTrackCached(widget.track).then((cached) {
      if (mounted) {
        setState(() {
          _isCached = cached;
        });
      }
    });
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final showListArtwork = context.select<SettingsBloc, bool>(
      (b) => b.state.settings.showListArtwork,
    );

    final isRemoteTrack =
        widget.track.source == .remote ||
        widget.track.source == .sftp ||
        widget.track.path.startsWith('remote://');
    final offlineOnlyWhenNoWifi = context.select<SettingsBloc, bool>(
      (b) => b.state.settings.isOfflineOnlyActive,
    );
    final isOfflineEnforced =
        offlineOnlyWhenNoWifi && !ConnectivityService().isWifi;
    final isUnavailableOffline =
        (_isOffline || isOfflineEnforced) && isRemoteTrack && !_isCached;

    final Widget? leading = widget.isSelectionMode
        ? SizedBox(
            width: context.appDensity == AppDensity.spacious ? 56.0 : 40.0,
            height: context.appDensity == AppDensity.spacious ? 56.0 : 40.0,
            child: Center(
              child: Checkbox(
                value: widget.isSelected,
                onChanged: (_) => widget.onToggleSelection(widget.track.id),
              ),
            ),
          )
        : (showListArtwork
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 24,
                      child: Text(
                        // ignore: avoid_hardcoded_text
                        '${widget.trackIndex + 1}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    widget.leadingWidget,
                  ],
                )
              : null);

    final listTile = BlocBuilder<PlayerBloc, PlayerViewState>(
      key: ValueKey(widget.track.id),
      buildWhen: (prev, curr) {
        final wasCurrent = prev.currentTrack?.id == widget.track.id;
        final isCurrent = curr.currentTrack?.id == widget.track.id;
        if (wasCurrent != isCurrent) return true;
        if (isCurrent) {
          return prev.position != curr.position ||
              prev.duration != curr.duration ||
              prev.isPlaying != curr.isPlaying;
        }
        return false;
      },
      builder: (context, playerState) {
        final isCurrentTrack = playerState.currentTrack?.id == widget.track.id;

        double progress = 0.0;
        int totalMs = 0;
        if (isCurrentTrack) {
          totalMs = playerState.duration.inMilliseconds > 0
              ? playerState.duration.inMilliseconds
              : widget.track.durationMs;
          if (totalMs > 0) {
            progress = (playerState.position.inMilliseconds / totalMs).clamp(
              0.0,
              1.0,
            );
          }
        }

        final tile = ListTile(
          // Avoid Flutter's iOS long-press SystemSound click, which ducks music.
          enableFeedback: false,
          leading: leading,
          title: Text(
            widget.track.title.isEmpty
                ? widget.l10n.unknownTitle
                : widget.track.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text.rich(
            TextSpan(
              children: [
                if (widget.track.isExplicit) ...[
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 4.0),
                      child: Icon(
                        Icons.explicit,
                        size: 14,
                        semanticLabel: widget.l10n.explicitContent,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
                TextSpan(
                  text: widget.track.artist.isEmpty
                      ? widget.l10n.unknownArtist
                      : widget.track.artist,
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: widget.isSelectionMode
              ? null
              : (widget.track.isCorrupted
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Tooltip(
                            message: widget.l10n.failedToRecognizeFileFormat,
                            child: Icon(
                              Icons.info_outline,
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.more_vert),
                            tooltip: widget.l10n.options,
                            onPressed: () async {
                              final fullTrack = await _hydrateTrack(
                                widget.track.id,
                              );
                              final playlistItemId =
                                  await getIt<PlaylistRepository>()
                                      .getPlaylistItemIdForTrack(
                                        widget.currentPlaylist.id,
                                        widget.track.id,
                                      );
                              if (fullTrack == null || !context.mounted) {
                                return;
                              }
                              showTrackOptionsMenu(
                                context: context,
                                track: fullTrack,
                                isPlaylistDetail: true,
                                playlistId: widget.currentPlaylist.id,
                                playlistItemId: playlistItemId,
                                canReorder:
                                    widget.playlistTracks.length > 1 &&
                                    !widget.currentPlaylist.isMoodGenerated,
                              );
                            },
                          ),
                        ],
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TrackDownloadStatusIcon(
                            isRemote: isRemoteTrack,
                            isUnavailableOffline: isUnavailableOffline,
                            remoteDetails: widget.track.remoteDetails,
                            trackId: widget.track.id,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Tooltip(
                            message: widget.track.qualityTooltip,
                            child: widget.track.isHighQuality
                                ? Icon(
                                    widget.track.isHighQuality
                                        ? Icons.high_quality
                                        : Icons.high_quality_outlined,
                                    size: 16,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  )
                                : SvgPicture.asset(
                                    AppAssets.highQualityOff,
                                    width: 16,
                                    height: 16,
                                    colorFilter: ColorFilter.mode(
                                      Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDuration(widget.track.duration),
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          IconButton(
                            icon: const Icon(Icons.more_vert),
                            tooltip: widget.l10n.options,
                            onPressed: () async {
                              final fullTrack = await _hydrateTrack(
                                widget.track.id,
                              );
                              final playlistItemId =
                                  await getIt<PlaylistRepository>()
                                      .getPlaylistItemIdForTrack(
                                        widget.currentPlaylist.id,
                                        widget.track.id,
                                      );
                              if (fullTrack == null || !context.mounted) {
                                return;
                              }
                              showTrackOptionsMenu(
                                context: context,
                                track: fullTrack,
                                isPlaylistDetail: true,
                                playlistId: widget.currentPlaylist.id,
                                playlistItemId: playlistItemId,
                                canReorder:
                                    widget.playlistTracks.length > 1 &&
                                    !widget.currentPlaylist.isMoodGenerated,
                              );
                            },
                          ),
                        ],
                      )),
          onTap: widget.isSelectionMode
              ? () => widget.onToggleSelection(widget.track.id)
              : (widget.track.isCorrupted
                    ? null
                    : (isUnavailableOffline
                          ? () {
                              final message = isOfflineEnforced
                                  ? widget
                                        .l10n
                                        .trackNotDownloadedForOfflinePlayback
                                  : widget.l10n.cannotPlayWithoutInternet(
                                      widget.track.title.isEmpty
                                          ? widget.l10n.unknownTitle
                                          : widget.track.title,
                                    );
                              ScaffoldMessenger.of(
                                context,
                              ).showSnackBar(SnackBar(content: Text(message)));
                            }
                          : () async {
                              await _playPlaylistFromOverviews(
                                context,
                                overviews: widget.playlistTracks,
                                startIndex: widget.trackIndex,
                                playlistId: widget.currentPlaylist.id,
                                playlistName: widget.currentPlaylist.name,
                              );
                            })),
          onLongPress: hapticLongPress(widget.onEnterSelectionMode),
        );

        final tileWidget = (widget.track.isCorrupted || isUnavailableOffline)
            ? SurfaceDimmed(child: tile)
            : tile;

        if (!isCurrentTrack || progress <= 0) {
          return tileWidget;
        }

        return Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.linear,
                  alignment: Alignment.centerLeft,
                  widthFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.15),
                      border: Border(
                        right: BorderSide(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.6),
                          width: 2.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            tileWidget,
          ],
        );
      },
    );

    return widget.isSelectionMode
        ? listTile
        : SlidableTile(
            onPlayNext: () async {
              final fullTrack = await _hydrateTrack(widget.track.id);
              if (fullTrack == null || !context.mounted) return;
              context.read<PlayerBloc>().add(PlayerPlayNext([fullTrack]));
            },
            onTrash: () async {
              final itemId = await getIt<PlaylistRepository>()
                  .getPlaylistItemIdForTrack(
                    widget.currentPlaylist.id,
                    widget.track.id,
                  );
              if (itemId != null && context.mounted) {
                await getIt<PlaylistRepository>().removeTrack(itemId);
                if (context.mounted) {
                  context.read<PlaylistBloc>().add(
                    PlaylistWatchTracks(widget.currentPlaylist.id),
                  );
                }
              }
            },
            onDelete: () {
              context.read<LibraryBloc>().add(
                LibraryTracksDeleted([widget.track.id]),
              );
            },
            child: listTile,
          );
  }
}

/// Preview of PlaylistDetailPage UI structure.
@PagePreview(name: 'PlaylistDetailPage Preview')
Widget playlistDetailPagePreview() {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Playlist: Synthwave Faves'),
      actions: [
        IconButton(icon: const Icon(Icons.play_arrow), onPressed: () {}),
        IconButton(icon: const Icon(Icons.shuffle), onPressed: () {}),
      ],
    ),
    body: ListView.builder(
      itemCount: 3,
      itemBuilder: (context, index) => ListTile(
        leading: CircleAvatar(child: Text('${index + 1}')),
        title: Text('Playlist Song ${index + 1}'),
        subtitle: const Text('Synthwave Artist'),
        trailing: const Text('4:12'),
      ),
    ),
  );
}
