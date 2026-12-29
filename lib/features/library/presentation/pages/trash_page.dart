// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/library/presentation/widgets/multi_select_app_bar.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

/// Page displaying tracks marked for trash with time remaining before permanent deletion.
class TrashPage extends StatefulWidget {
  /// Creates the trash page.
  const TrashPage({super.key});

  @override
  State<TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends State<TrashPage> {
  final Set<String> _selectedTrackIds = {};
  bool _isSelectionMode = false;

  final GlobalKey _trashSelectKey = GlobalKey();

  void _exitSelectionMode() {
    setState(() {
      _selectedTrackIds.clear();
      _isSelectionMode = false;
    });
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
        _isSelectionMode = true;
      }
    });
  }

  String _formatRemainingTime(DateTime? deleteAt, AppLocalizations l10n) {
    if (deleteAt == null) return l10n.trashDeletingSoon;
    final now = DateTime.now().toUtc();
    final difference = deleteAt.toUtc().difference(now);
    if (difference.isNegative || difference.inMinutes <= 0) {
      return l10n.trashDeletingSoon;
    }
    if (difference.inDays >= 1) {
      return l10n.trashDaysRemaining(difference.inDays);
    }
    if (difference.inHours >= 1) {
      return l10n.trashHoursRemaining(difference.inHours);
    }
    return l10n.trashMinutesRemaining(difference.inMinutes);
  }

  Future<void> _restoreTracks(
    BuildContext context,
    List<String> trackIds,
  ) async {
    if (trackIds.isEmpty) return;
    context.read<LibraryBloc>().add(LibraryTracksRestored(trackIds));
    final l10n = AppLocalizations.of(context);
    final count = trackIds.length;
    _exitSelectionMode();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.restoredTracks(count))));
  }

  Future<void> _deleteTracksPermanently(
    BuildContext context,
    List<String> trackIds,
  ) async {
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
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final count = trackIds.length;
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
      context.read<LibraryBloc>().add(
        LibraryTracksDeleted(trackIds, completer: completer),
      );
      await completer.future;

      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        _exitSelectionMode();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.deletedTracksFromDisk(count))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.trash,
      showcaseKeys: [_trashSelectKey],
      builder: (showcaseContext) => StreamBuilder<List<Track>>(
        stream: getIt<LibraryRepository>().watchTrashedTracks(),
        builder: (context, snapshot) {
          final tracks = snapshot.data ?? const [];
          bool hasActiveTrack = false;
          try {
            hasActiveTrack = context.select<PlayerBloc, bool>(
              (b) => b.state.currentTrack != null,
            );
          } on ProviderNotFoundException {
            hasActiveTrack = false;
          }
          final isAllSelected =
              tracks.isNotEmpty && _selectedTrackIds.length == tracks.length;

          final PreferredSizeWidget appBar = _isSelectionMode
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
                    IconButton(
                      tooltip: l10n.restore,
                      icon: const Icon(Icons.restore_from_trash),
                      onPressed: _selectedTrackIds.isEmpty
                          ? null
                          : () => _restoreTracks(
                              context,
                              _selectedTrackIds.toList(),
                            ),
                    ),
                    IconButton(
                      tooltip: l10n.deletePermanently,
                      icon: const Icon(Icons.delete_forever),
                      onPressed: _selectedTrackIds.isEmpty
                          ? null
                          : () => _deleteTracksPermanently(
                              context,
                              _selectedTrackIds.toList(),
                            ),
                    ),
                  ],
                )
              : AppBar(
                  title: Text(l10n.viewTrash),
                  actions: [
                    AppShowcase(
                      showcaseKey: _trashSelectKey,
                      title: l10n.viewTrash,
                      description: l10n.showcaseTrashDesc,
                      child: IconButton(
                        tooltip: l10n.select,
                        icon: const Icon(Icons.checklist),
                        onPressed: () {
                          setState(() {
                            _isSelectionMode = true;
                          });
                        },
                      ),
                    ),
                  ],
                );

          Widget body;
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            body = const Center(child: CircularProgressIndicator());
          } else if (tracks.isEmpty) {
            body = Center(
              child: Padding(
                padding: const EdgeInsets.all(32).scaled(context),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.delete_outline,
                      size: 64,
                      color: colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.trashEmpty,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.trashEmptySubtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          } else {
            body = ListView.builder(
              itemCount: tracks.length,
              padding: EdgeInsets.only(
                bottom: context.bottomBarSpacing(
                  hasActiveTrack: hasActiveTrack,
                  extraPadding: _isSelectionMode && _selectedTrackIds.isNotEmpty
                      ? 48.0
                      : 16.0,
                ),
              ),
              itemBuilder: (context, index) {
                final track = tracks[index];
                final isSelected = _selectedTrackIds.contains(track.id);
                final remainingText = _formatRemainingTime(
                  track.deleteAt,
                  l10n,
                );

                return ListTile(
                  selected: isSelected,
                  selectedTileColor: colorScheme.secondaryContainer.withValues(
                    alpha: 0.45,
                  ),
                  leading: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isSelectionMode) ...[
                        Checkbox(
                          value: isSelected,
                          onChanged: (_) => _toggleSelection(track.id),
                        ),
                        const SizedBox(width: 4),
                      ],
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: TrackCoverArt(
                            smallPath: track.smallArtworkPath,
                            mediumPath: track.mediumArtworkPath,
                            largePath: track.largeArtworkPath,
                            artworkPath: track.artworkPath,
                          ),
                        ),
                      ),
                    ],
                  ),
                  title: Text(
                    track.title.isEmpty ? l10n.unknownTitle : track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            if (track.isExplicit) ...[
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 4.0),
                                  child: Icon(
                                    Icons.explicit,
                                    size: 14,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                            TextSpan(
                              text: track.artist.isNotEmpty
                                  ? (track.album.isNotEmpty
                                        ? '${track.artist} · ${track.album}'
                                        : track.artist)
                                  : (track.album.isNotEmpty
                                        ? track.album
                                        : l10n.unknownArtist),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 13,
                            color: colorScheme.error,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            remainingText,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.error,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: _isSelectionMode
                      ? null
                      : PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert),
                          onSelected: (value) {
                            if (value == 'restore') {
                              _restoreTracks(context, [track.id]);
                            } else if (value == 'delete') {
                              _deleteTracksPermanently(context, [track.id]);
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'restore',
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.restore_from_trash,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(l10n.restore),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_forever,
                                    size: 20,
                                    color: colorScheme.error,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    l10n.deletePermanently,
                                    style: TextStyle(color: colorScheme.error),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                  onTap: () {
                    _toggleSelection(track.id);
                  },
                  onLongPress: () {
                    _toggleSelection(track.id);
                  },
                );
              },
            );
          }

          return Scaffold(
            appBar: appBar,
            body: body,
            bottomNavigationBar:
                _isSelectionMode && _selectedTrackIds.isNotEmpty
                ? SafeArea(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ).scaled(context),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainer,
                        border: Border(
                          top: BorderSide(
                            color: colorScheme.outlineVariant.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.restore_from_trash),
                              label: Text(l10n.restoreTracks),
                              onPressed: () => _restoreTracks(
                                context,
                                _selectedTrackIds.toList(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: colorScheme.error,
                                foregroundColor: colorScheme.onError,
                              ),
                              icon: const Icon(Icons.delete_forever),
                              label: Text(l10n.deletePermanently),
                              onPressed: () => _deleteTracksPermanently(
                                context,
                                _selectedTrackIds.toList(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : null,
          );
        },
      ),
    );
  }
}

/// Preview of TrashPage.
@PagePreview(name: 'TrashPage Preview')
Widget trashPagePreview() {
  return const TrashPage();
}
