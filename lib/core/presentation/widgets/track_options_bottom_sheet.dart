// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/shell/app_shell.dart';
import 'package:ember_audio/core/presentation/track_offload_helper.dart';
import 'package:ember_audio/core/presentation/widgets/adaptive_surface.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/lyrics_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/widgets/edit_tags_modal.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_visibility_service.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/player/presentation/pages/manual_lyrics_editor_page.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/widgets/playlist_reorder_bottom_sheet.dart';
import 'package:ember_audio/features/playlists/presentation/widgets/playlist_select_sheet.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Actions available for one or more tracks in both the unselected track
/// options bottom sheet and the multi-select `more_vert` popup menu.
enum TrackOptionAction {
  /// Toggles favorite status on the target track(s).
  favorite,

  /// Inserts the target track(s) next in the playback queue.
  addToQueue,

  /// Opens the playlist selector sheet for the target track(s).
  addToPlaylist,

  /// Enqueues remote download(s) for remote tracks not already active or done.
  download,

  /// Removes local copies of downloaded remote track(s), reverting to remote.
  offload,

  /// Opens the metadata tag editor for the target track(s).
  editTags,

  /// Lets the user pick an external `.lrc`/`.txt` lyrics file (single track).
  setLyricsFile,

  /// Opens the manual lyrics editor page (single track).
  setLyricsManually,

  /// Removes the target track(s) from the active playlist (playlist pages only).
  removeFromPlaylist,

  /// Toggles whether the target track(s) are hidden from guest Mixtape searches.
  toggleMixtapeVisibility,

  /// Soft-deletes (moves to trash) the target track(s).
  hide,

  /// Permanently deletes the target track(s) from disk after confirmation.
  delete,

  /// Opens the playlist reorder sheet (playlist pages only).
  reorder,

  /// Navigates to the track's album page (playlist pages, single track).
  goToAlbum,

  /// Navigates to the track's artist page (playlist pages, single track).
  goToArtist,
}

/// Resolves the ordered list of [TrackOptionAction]s to display for a page.
///
/// Both [showTrackOptionsMenu] (unselected track bottom sheet) and
/// [TrackMultiSelectMenuButton] (selection mode `more_vert` popup menu) use
/// this single source of truth so their options stay consistent per page and
/// playlist-only options never appear on non-playlist pages.
List<TrackOptionAction> resolveTrackOptionActions({
  required bool hasNonCorrupted,
  required bool isSingleTrack,
  required bool canDownload,
  required bool canOffload,
  required bool isPlaylistDetail,
  required bool canRemoveFromPlaylist,
  required bool canReorder,
}) {
  return [
    if (hasNonCorrupted) ...[
      TrackOptionAction.favorite,
      TrackOptionAction.addToQueue,
      TrackOptionAction.addToPlaylist,
      if (canDownload) TrackOptionAction.download,
      if (canOffload) TrackOptionAction.offload,
      TrackOptionAction.editTags,
      if (isSingleTrack) TrackOptionAction.setLyricsFile,
      if (isSingleTrack) TrackOptionAction.setLyricsManually,
    ],
    if (canRemoveFromPlaylist) TrackOptionAction.removeFromPlaylist,
    TrackOptionAction.toggleMixtapeVisibility,
    TrackOptionAction.hide,
    TrackOptionAction.delete,
    if (isPlaylistDetail) ...[
      if (canReorder) TrackOptionAction.reorder,
      if (isSingleTrack) TrackOptionAction.goToAlbum,
      if (isSingleTrack) TrackOptionAction.goToArtist,
    ],
  ];
}

/// Returns `true` when [remoteDetails] represents a remote track that does not
/// already have a queued, running, or completed download job in [remoteJobs].
bool isRemoteTrackDownloadable(
  (String, String)? remoteDetails,
  List<DownloadJob> remoteJobs,
) {
  if (remoteDetails == null) return false;
  return !remoteJobs.any(
    (j) =>
        j.serverId == remoteDetails.$1 &&
        j.remotePath == remoteDetails.$2 &&
        (j.status == DownloadStatus.queued ||
            j.status == DownloadStatus.running ||
            j.status == DownloadStatus.completed),
  );
}

Key _tileKeyForAction(TrackOptionAction action) {
  return switch (action) {
    TrackOptionAction.favorite => const Key('track_options_favorite_tile'),
    TrackOptionAction.addToQueue => const Key('track_options_queue_tile'),
    TrackOptionAction.addToPlaylist => const Key(
      'track_options_add_to_playlist_tile',
    ),
    TrackOptionAction.download => const Key('track_options_download_tile'),
    TrackOptionAction.offload => const Key('track_options_offload_tile'),
    TrackOptionAction.editTags => const Key('track_options_edit_tags_tile'),
    TrackOptionAction.setLyricsFile => const Key(
      'track_options_lyrics_file_tile',
    ),
    TrackOptionAction.setLyricsManually => const Key(
      'track_options_lyrics_manual_tile',
    ),
    TrackOptionAction.removeFromPlaylist => const Key(
      'track_options_remove_from_playlist_tile',
    ),
    TrackOptionAction.toggleMixtapeVisibility => const Key(
      'track_options_mixtape_visibility_tile',
    ),
    TrackOptionAction.hide => const Key('track_options_hide_tile'),
    TrackOptionAction.delete => const Key('track_options_delete_tile'),
    TrackOptionAction.reorder => const Key('track_options_reorder_tile'),
    TrackOptionAction.goToAlbum => const Key('track_options_go_to_album_tile'),
    TrackOptionAction.goToArtist => const Key(
      'track_options_go_to_artist_tile',
    ),
  };
}

String _labelForAction(
  TrackOptionAction action,
  AppLocalizations l10n, {
  required bool isAllFavorite,
  required bool isHiddenFromMixtape,
}) {
  return switch (action) {
    TrackOptionAction.favorite =>
      isAllFavorite ? l10n.removeFromFavorites : l10n.addToFavorites,
    TrackOptionAction.addToQueue => l10n.addToQueue,
    TrackOptionAction.addToPlaylist => l10n.addToPlaylist,
    TrackOptionAction.download => l10n.download,
    TrackOptionAction.offload => l10n.offload,
    TrackOptionAction.editTags => l10n.editTags,
    TrackOptionAction.setLyricsFile => l10n.setLyricsFile,
    TrackOptionAction.setLyricsManually => l10n.setLyricsManually,
    TrackOptionAction.removeFromPlaylist => l10n.removeFromPlaylist,
    TrackOptionAction.toggleMixtapeVisibility =>
      isHiddenFromMixtape
          ? l10n.unhideFromMixtapeSearch
          : l10n.hideFromMixtapeSearch,
    TrackOptionAction.hide => l10n.hide,
    TrackOptionAction.delete => l10n.delete,
    TrackOptionAction.reorder => l10n.reorder,
    TrackOptionAction.goToAlbum => l10n.goToAlbum,
    TrackOptionAction.goToArtist => l10n.goToArtist,
  };
}

Widget _iconForAction(
  BuildContext context,
  TrackOptionAction action, {
  required bool isAllFavorite,
  required bool isHiddenFromMixtape,
}) {
  return switch (action) {
    TrackOptionAction.favorite => SvgPicture.asset(
      isAllFavorite ? AppAssets.heartFilled : AppAssets.heartOutline,
      width: 24,
      height: 24,
      colorFilter: ColorFilter.mode(
        Theme.of(context).colorScheme.primary,
        BlendMode.srcIn,
      ),
    ),
    TrackOptionAction.addToQueue => const Icon(Icons.queue_music),
    TrackOptionAction.addToPlaylist => const Icon(Icons.playlist_add),
    TrackOptionAction.download => const Icon(Icons.cloud_download),
    TrackOptionAction.offload => const Icon(Icons.file_download_off_outlined),
    TrackOptionAction.editTags => const Icon(Icons.edit_note),
    TrackOptionAction.setLyricsFile => const Icon(Icons.file_open_outlined),
    TrackOptionAction.setLyricsManually => const Icon(Icons.lyrics_outlined),
    TrackOptionAction.removeFromPlaylist => const Icon(
      Icons.remove_circle_outline,
    ),
    TrackOptionAction.toggleMixtapeVisibility => Icon(
      isHiddenFromMixtape
          ? Icons.visibility_outlined
          : Icons.visibility_off_outlined,
    ),
    TrackOptionAction.hide => const Icon(Icons.block),
    TrackOptionAction.delete => const Icon(
      Icons.delete_outline,
      color: Colors.red,
    ),
    TrackOptionAction.reorder => const Icon(Icons.reorder),
    TrackOptionAction.goToAlbum => const Icon(Icons.album),
    TrackOptionAction.goToArtist => const Icon(Icons.groups),
  };
}

/// Picks a `.lrc`/`.txt` lyrics file and associates it with [track].
Future<void> _pickAndSetLyricsFile(
  BuildContext context, {
  required Track track,
  required PlayerBloc playerBloc,
  required AppLocalizations l10n,
}) async {
  try {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['lrc', 'txt'],
    );
    if (result != null && result.files.single.path != null) {
      final filePath = result.files.single.path!;
      final lyricsRepo = getIt<LyricsRepository>();
      final res = await lyricsRepo.setLyricsFileForTrack(track, filePath);
      if (!context.mounted) return;
      res.fold(
        onSuccess: (_) {
          playerBloc.add(PlayerLyricsFileSelected(filePath));
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.lyricsFileLoadedSuccess)));
        },
        onFailure: (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.failedToLoadLyrics(failure.message))),
          );
        },
      );
    }
  } catch (_) {}
}

/// Prompts the user to confirm permanent deletion and deletes [trackIds].
///
/// Side effects: displays a confirmation dialog, a modal progress indicator,
/// dispatches [LibraryTracksDeleted], invokes [onDeleted], and shows a snackbar.
Future<void> confirmAndDeleteTracks(
  BuildContext context, {
  required List<String> trackIds,
  required LibraryBloc libraryBloc,
  VoidCallback? onDeleted,
}) async {
  if (trackIds.isEmpty) return;
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.deleteTracks),
      content: Text(l10n.confirmDeleteTracksCount(trackIds.length)),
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
    ),
  );
  if (confirmed != true || !context.mounted) return;

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => const Center(
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: CircularProgressIndicator(),
        ),
      ),
    ),
  );

  final completer = Completer<Result<void>>();
  libraryBloc.add(LibraryTracksDeleted(trackIds, completer: completer));
  await completer.future;

  if (!context.mounted) return;
  Navigator.of(context, rootNavigator: true).pop();
  onDeleted?.call();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(l10n.deletedTracksFromDisk(trackIds.length))),
  );
}

/// Displays a modal bottom sheet with track options for an unselected [track].
///
/// Playlist-specific actions (`Remove from Playlist`, `Reorder`, `Go to Album`,
/// `Go to Artist`) are shown only when [isPlaylistDetail] is `true` (or when
/// [playlistItemId] is explicitly provided).
void showTrackOptionsMenu({
  required BuildContext context,
  required Track track,
  bool isPlaylistDetail = false,
  String? playlistId,
  String? playlistItemId,
  bool canReorder = true,
  String? albumId,
}) {
  final playerBloc = context.read<PlayerBloc>();
  final libraryBloc = context.read<LibraryBloc>();
  RemoteBloc? remoteBloc;
  try {
    remoteBloc = context.read<RemoteBloc>();
  } catch (_) {}

  final isGlass = AdaptiveSurface.isGlassActive(context);

  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final isSheetDark = Theme.of(sheetContext).brightness == Brightness.dark;

      Future<void> handleAction(TrackOptionAction action) async {
        switch (action) {
          case TrackOptionAction.favorite:
            HapticFeedback.lightImpact();
            Navigator.pop(sheetContext);
            playerBloc.add(PlayerTrackFavoriteToggled(track.id));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  track.isFavorite
                      ? l10n.removedFromFavorites
                      : l10n.addedToFavorites,
                ),
              ),
            );
          case TrackOptionAction.addToQueue:
            Navigator.pop(sheetContext);
            playerBloc.add(PlayerPlayNext([track]));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.addedToQueue(track.title))),
            );
          case TrackOptionAction.addToPlaylist:
            Navigator.pop(sheetContext);
            PlaylistSelectSheet.show(context, [track.id]);
          case TrackOptionAction.download:
            Navigator.pop(sheetContext);
            final details = track.remoteDetails;
            if (details != null) {
              remoteBloc?.add(
                RemoteEnqueueDownloadRequested(
                  serverId: details.$1,
                  remotePath: details.$2,
                  displayName: track.title,
                ),
              );
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.downloadQueued)));
            }
          case TrackOptionAction.offload:
            Navigator.pop(sheetContext);
            await offloadTracksWithFeedback(
              context,
              trackIds: [track.id],
              singleTrackTitle: track.title,
              playlistId: isPlaylistDetail ? playlistId : null,
            );
          case TrackOptionAction.editTags:
            Navigator.pop(sheetContext);
            await showEditTagsModal(context, [track], albumId: albumId);
          case TrackOptionAction.setLyricsFile:
            Navigator.pop(sheetContext);
            await _pickAndSetLyricsFile(
              context,
              track: track,
              playerBloc: playerBloc,
              l10n: l10n,
            );
          case TrackOptionAction.setLyricsManually:
            Navigator.pop(sheetContext);
            if (playerBloc.state.isPlaying) {
              playerBloc.add(const PlayerPlayPauseToggled());
            }
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ManualLyricsEditorPage(track: track),
              ),
            );
          case TrackOptionAction.removeFromPlaylist:
            Navigator.pop(sheetContext);
            if (playlistItemId != null) {
              final result = await getIt<PlaylistRepository>().removeTrack(
                playlistItemId,
              );
              if (!context.mounted) return;
              result.fold(
                onSuccess: (_) {
                  context.read<PlaylistBloc>().add(const PlaylistStarted());
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.removeFromPlaylist)),
                  );
                },
                onFailure: (_) {},
              );
            } else if (playlistId != null) {
              context.read<PlaylistBloc>().add(
                PlaylistRemoveTracksRequested(
                  playlistId: playlistId,
                  trackIds: [track.id],
                ),
              );
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.removeFromPlaylist)));
            }
          case TrackOptionAction.toggleMixtapeVisibility:
            Navigator.pop(sheetContext);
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
          case TrackOptionAction.hide:
            Navigator.pop(sheetContext);
            libraryBloc.add(LibraryTracksTrashed([track.id]));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.trackHidden(track.title))),
            );
          case TrackOptionAction.delete:
            Navigator.pop(sheetContext);
            await confirmAndDeleteTracks(
              context,
              trackIds: [track.id],
              libraryBloc: libraryBloc,
            );
          case TrackOptionAction.reorder:
            Navigator.pop(sheetContext);
            if (playlistId != null) {
              showPlaylistReorderBottomSheet(context, playlistId: playlistId);
            }
          case TrackOptionAction.goToAlbum:
            Navigator.pop(sheetContext);
            AppShell.openAlbum(
              context,
              artistLabel: track.artist.isNotEmpty
                  ? track.artist
                  : l10n.unknownArtist,
              albumLabel: track.album.isNotEmpty
                  ? track.album
                  : l10n.unknownAlbum,
              artistId: track.artistId,
              albumId: track.albumId,
            );
          case TrackOptionAction.goToArtist:
            Navigator.pop(sheetContext);
            AppShell.openArtist(
              context,
              artistLabel: track.artist.isNotEmpty
                  ? track.artist
                  : l10n.unknownArtist,
              artistId: track.artistId,
            );
        }
      }

      Widget buildActions(RemoteState remoteState) {
        final actions = resolveTrackOptionActions(
          hasNonCorrupted: !track.isCorrupted,
          isSingleTrack: true,
          canDownload: isRemoteTrackDownloadable(
            track.remoteDetails,
            remoteState.jobs,
          ),
          canOffload: canOffloadTrack(
            path: track.path,
            remotePath: track.remotePath,
            isPodcast: track.isPodcast,
            jobs: remoteState.jobs,
          ),
          isPlaylistDetail: isPlaylistDetail,
          canRemoveFromPlaylist:
              playlistItemId != null ||
              (isPlaylistDetail && playlistId != null),
          canReorder: isPlaylistDetail && playlistId != null && canReorder,
        );

        final isHiddenFromMixtape = MixtapeVisibilityService.shared
            .isTrackHidden(track.id);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final action in actions)
              ListTile(
                key: _tileKeyForAction(action),
                leading: _iconForAction(
                  context,
                  action,
                  isAllFavorite: track.isFavorite,
                  isHiddenFromMixtape: isHiddenFromMixtape,
                ),
                title: Text(
                  _labelForAction(
                    action,
                    l10n,
                    isAllFavorite: track.isFavorite,
                    isHiddenFromMixtape: isHiddenFromMixtape,
                  ),
                  style: action == TrackOptionAction.delete
                      ? const TextStyle(color: Colors.red)
                      : null,
                ),
                onTap: () => handleAction(action),
              ),
          ],
        );
      }

      return AdaptiveSurface(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isGlass) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: 36,
                      height: 5,
                      decoration: BoxDecoration(
                        color: (isSheetDark ? Colors.white : Colors.black)
                            .withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(2.5),
                      ),
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ).scaled(sheetContext),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                track.title,
                                style: Theme.of(sheetContext)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (track.artist.isNotEmpty)
                                Text(
                                  track.artist,
                                  style: Theme.of(sheetContext)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Theme.of(
                                          sheetContext,
                                        ).colorScheme.onSurfaceVariant,
                                      ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  if (remoteBloc == null)
                    buildActions(const RemoteState())
                  else
                    BlocBuilder<RemoteBloc, RemoteState>(
                      bloc: remoteBloc,
                      builder: (_, remoteState) => buildActions(remoteState),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Overflow (`more_vert`) popup menu button for track multi-selection mode.
///
/// Shares [resolveTrackOptionActions], icons, labels, and action handlers with
/// [showTrackOptionsMenu] so selection mode and unselected track menus stay
/// consistent per page.
class TrackMultiSelectMenuButton extends StatelessWidget {
  /// Creates a multi-select track overflow menu button.
  const TrackMultiSelectMenuButton({
    super.key,
    required this.selectedOverviews,
    required this.onExitSelectionMode,
    this.isPlaylistDetail = false,
    this.playlistId,
    this.canReorder = false,
    this.albumId,
  });

  /// Currently selected tracks in the page list.
  final List<TrackOverview> selectedOverviews;

  /// Callback invoked to leave selection mode after an action completes.
  final VoidCallback onExitSelectionMode;

  /// Whether the hosting page is a playlist detail page.
  final bool isPlaylistDetail;

  /// Active playlist identifier when [isPlaylistDetail] is `true`.
  final String? playlistId;

  /// Whether the hosting playlist supports manual reordering.
  final bool canReorder;

  /// Optional album identifier forwarded to the tag editor.
  final String? albumId;

  Future<List<Track>> _hydrateOverviews(List<TrackOverview> overviews) async {
    if (overviews.isEmpty) return const [];
    final result = await getIt<LibraryRepository>().getTracksByIds(
      overviews.map((o) => o.id).toList(growable: false),
    );
    return result.fold(onFailure: (_) => const <Track>[], onSuccess: (t) => t);
  }

  Future<void> _onSelected(
    BuildContext context,
    TrackOptionAction action,
  ) async {
    if (selectedOverviews.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final nonCorrupted = selectedOverviews
        .where((t) => !t.isCorrupted)
        .toList(growable: false);

    switch (action) {
      case TrackOptionAction.favorite:
        if (nonCorrupted.isEmpty) return;
        HapticFeedback.lightImpact();
        final playerBloc = context.read<PlayerBloc>();
        final isAllFavorite = nonCorrupted.every((t) => t.isFavorite);
        final toToggle = isAllFavorite
            ? nonCorrupted
            : nonCorrupted.where((t) => !t.isFavorite).toList(growable: false);
        for (final track in toToggle) {
          playerBloc.add(PlayerTrackFavoriteToggled(track.id));
        }
        onExitSelectionMode();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isAllFavorite ? l10n.removedFromFavorites : l10n.addedToFavorites,
            ),
          ),
        );
      case TrackOptionAction.addToQueue:
        final selectedTracks = await _hydrateOverviews(nonCorrupted);
        if (!context.mounted || selectedTracks.isEmpty) return;
        context.read<PlayerBloc>().add(PlayerPlayNext(selectedTracks));
        onExitSelectionMode();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              selectedTracks.length == 1
                  ? l10n.addedToQueue(selectedTracks.first.title)
                  : l10n.queuedTracksCount(selectedTracks.length),
            ),
          ),
        );
      case TrackOptionAction.addToPlaylist:
        if (nonCorrupted.isEmpty) return;
        PlaylistSelectSheet.show(
          context,
          nonCorrupted.map((t) => t.id).toList(growable: false),
        );
        onExitSelectionMode();
      case TrackOptionAction.download:
        RemoteBloc? remoteBloc;
        try {
          remoteBloc = context.read<RemoteBloc>();
        } catch (_) {}
        if (remoteBloc == null) {
          onExitSelectionMode();
          return;
        }
        final remoteJobs = remoteBloc.state.jobs;
        final enqueuedKeys = <(String, String)>{};
        var count = 0;
        for (final track in nonCorrupted) {
          final details = track.remoteDetails;
          if (details == null ||
              !isRemoteTrackDownloadable(details, remoteJobs) ||
              !enqueuedKeys.add(details)) {
            continue;
          }
          remoteBloc.add(
            RemoteEnqueueDownloadRequested(
              serverId: details.$1,
              remotePath: details.$2,
              displayName: track.title,
            ),
          );
          count++;
        }
        onExitSelectionMode();
        if (context.mounted && count > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                count == 1
                    ? l10n.downloadQueued
                    : l10n.enqueuedFilesCount(count),
              ),
            ),
          );
        }
      case TrackOptionAction.offload:
        List<DownloadJob> remoteJobs = const [];
        try {
          remoteJobs = context.read<RemoteBloc>().state.jobs;
        } catch (_) {}
        final offloadable = nonCorrupted
            .where(
              (t) => canOffloadTrack(
                path: t.path,
                remotePath: t.remotePath,
                isPodcast: t.isPodcast,
                jobs: remoteJobs,
              ),
            )
            .toList(growable: false);
        onExitSelectionMode();
        if (offloadable.isNotEmpty) {
          await offloadTracksWithFeedback(
            context,
            trackIds: offloadable.map((t) => t.id).toList(growable: false),
            singleTrackTitle: offloadable.length == 1
                ? offloadable.first.title
                : null,
            playlistId: isPlaylistDetail ? playlistId : null,
          );
        }
      case TrackOptionAction.editTags:
        final selectedTracks = await _hydrateOverviews(nonCorrupted);
        if (!context.mounted || selectedTracks.isEmpty) return;
        await showEditTagsModal(context, selectedTracks, albumId: albumId);
        onExitSelectionMode();
      case TrackOptionAction.setLyricsFile:
        final selectedTracks = await _hydrateOverviews(nonCorrupted);
        if (!context.mounted || selectedTracks.isEmpty) return;
        final playerBloc = context.read<PlayerBloc>();
        onExitSelectionMode();
        await _pickAndSetLyricsFile(
          context,
          track: selectedTracks.first,
          playerBloc: playerBloc,
          l10n: l10n,
        );
      case TrackOptionAction.setLyricsManually:
        final selectedTracks = await _hydrateOverviews(nonCorrupted);
        if (!context.mounted || selectedTracks.isEmpty) return;
        final playerBloc = context.read<PlayerBloc>();
        if (playerBloc.state.isPlaying) {
          playerBloc.add(const PlayerPlayPauseToggled());
        }
        onExitSelectionMode();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ManualLyricsEditorPage(track: selectedTracks.first),
          ),
        );
      case TrackOptionAction.removeFromPlaylist:
        if (playlistId == null) return;
        final trackIds = selectedOverviews
            .map((t) => t.id)
            .toList(growable: false);
        context.read<PlaylistBloc>().add(
          PlaylistRemoveTracksRequested(
            playlistId: playlistId!,
            trackIds: trackIds,
          ),
        );
        onExitSelectionMode();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.removeFromPlaylist)));
      case TrackOptionAction.toggleMixtapeVisibility:
        final trackIds = selectedOverviews
            .map((t) => t.id)
            .toList(growable: false);
        final allHidden = trackIds.every(
          MixtapeVisibilityService.shared.isTrackHidden,
        );
        final nextHidden = !allHidden;
        await MixtapeVisibilityService.shared.setTracksHidden(
          trackIds,
          hidden: nextHidden,
        );
        onExitSelectionMode();
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              nextHidden
                  ? l10n.hiddenFromMixtapeSearch
                  : l10n.unhiddenFromMixtapeSearch,
            ),
          ),
        );
      case TrackOptionAction.hide:
        final trackIds = selectedOverviews
            .map((t) => t.id)
            .toList(growable: false);
        context.read<LibraryBloc>().add(LibraryTracksTrashed(trackIds));
        onExitSelectionMode();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              selectedOverviews.length == 1
                  ? l10n.trackHidden(selectedOverviews.first.title)
                  : l10n.trashedTracks(trackIds.length),
            ),
          ),
        );
      case TrackOptionAction.delete:
        final trackIds = selectedOverviews
            .map((t) => t.id)
            .toList(growable: false);
        await confirmAndDeleteTracks(
          context,
          trackIds: trackIds,
          libraryBloc: context.read<LibraryBloc>(),
          onDeleted: onExitSelectionMode,
        );
      case TrackOptionAction.reorder:
        onExitSelectionMode();
        if (playlistId != null) {
          showPlaylistReorderBottomSheet(context, playlistId: playlistId!);
        }
      case TrackOptionAction.goToAlbum:
        final track = selectedOverviews.first;
        onExitSelectionMode();
        AppShell.openAlbum(
          context,
          artistLabel: track.artist.isNotEmpty
              ? track.artist
              : l10n.unknownArtist,
          albumLabel: track.album.isNotEmpty ? track.album : l10n.unknownAlbum,
          artistId: track.artistId,
          albumId: track.albumId,
        );
      case TrackOptionAction.goToArtist:
        final track = selectedOverviews.first;
        onExitSelectionMode();
        AppShell.openArtist(
          context,
          artistLabel: track.artist.isNotEmpty
              ? track.artist
              : l10n.unknownArtist,
          artistId: track.artistId,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<TrackOptionAction>(
      icon: const Icon(Icons.more_vert),
      onSelected: (action) => _onSelected(context, action),
      itemBuilder: (context) {
        final nonCorrupted = selectedOverviews
            .where((t) => !t.isCorrupted)
            .toList(growable: false);
        final isAllFavorite =
            nonCorrupted.isNotEmpty && nonCorrupted.every((t) => t.isFavorite);
        List<DownloadJob> remoteJobs = const [];
        try {
          remoteJobs = context.read<RemoteBloc>().state.jobs;
        } catch (_) {}
        final canDownload = nonCorrupted.any(
          (t) => isRemoteTrackDownloadable(t.remoteDetails, remoteJobs),
        );
        final canOffload = nonCorrupted.any(
          (t) => canOffloadTrack(
            path: t.path,
            remotePath: t.remotePath,
            isPodcast: t.isPodcast,
            jobs: remoteJobs,
          ),
        );

        final actions = resolveTrackOptionActions(
          hasNonCorrupted: nonCorrupted.isNotEmpty,
          isSingleTrack: selectedOverviews.length == 1,
          canDownload: canDownload,
          canOffload: canOffload,
          isPlaylistDetail: isPlaylistDetail,
          canRemoveFromPlaylist: isPlaylistDetail && playlistId != null,
          canReorder: isPlaylistDetail && playlistId != null && canReorder,
        );

        final isAllHiddenFromMixtape =
            selectedOverviews.isNotEmpty &&
            selectedOverviews.every(
              (t) => MixtapeVisibilityService.shared.isTrackHidden(t.id),
            );

        return [
          for (final action in actions)
            PopupMenuItem<TrackOptionAction>(
              value: action,
              child: Row(
                children: [
                  _iconForAction(
                    context,
                    action,
                    isAllFavorite: isAllFavorite,
                    isHiddenFromMixtape: isAllHiddenFromMixtape,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _labelForAction(
                        action,
                        l10n,
                        isAllFavorite: isAllFavorite,
                        isHiddenFromMixtape: isAllHiddenFromMixtape,
                      ),
                      overflow: TextOverflow.ellipsis,
                      style: action == TrackOptionAction.delete
                          ? const TextStyle(color: Colors.red)
                          : null,
                    ),
                  ),
                ],
              ),
            ),
        ];
      },
    );
  }
}

/// Preview of TrackOptionsMenu sheet.
@ComponentPreview(name: 'TrackOptionsMenu Sheet')
Widget trackOptionsMenuPreview() {
  final dummyTrack = Track(
    id: 'preview_1',
    title: 'Sample Track Title',
    artist: 'Sample Artist',
    album: 'Sample Album',
    durationMs: 225000,
    format: 'mp3',
    source: TrackSource.local,
    createdAt: DateTime.now(),
    path: '/path/to/file.mp3',
  );
  return Builder(
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        color: Theme.of(context).colorScheme.surface,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.music_note),
              title: Text(dummyTrack.title),
              subtitle: Text(dummyTrack.artist),
            ),
            ListTile(
              leading: const Icon(Icons.playlist_add),
              title: Text(l10n.addToPlaylist),
            ),
            ListTile(
              leading: const Icon(Icons.album),
              title: Text(l10n.goToAlbum),
            ),
            ListTile(
              leading: const Icon(Icons.groups),
              title: Text(l10n.goToArtist),
            ),
          ],
        ),
      );
    },
  );
}
