// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/adaptive_surface.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A modal bottom sheet showing available playlists, allowing the user to
/// add the given [trackIds] to one or more playlists or create a new playlist.
class PlaylistSelectSheet extends StatefulWidget {
  /// Creates the sheet.
  const PlaylistSelectSheet({super.key, required this.trackIds});

  /// The tracks to add to the selected playlist.
  final List<String> trackIds;

  /// Displays the playlist selection bottom sheet.
  static Future<void> show(BuildContext context, List<String> trackIds) {
    final playlistBloc = context.read<PlaylistBloc>();
    // final isGlass = AdaptiveSurface.isGlassActive(context);

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      // backgroundColor: isGlass ? Colors.transparent : null,
      // shape: const RoundedRectangleBorder(
      //   borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      // ),
      builder: (sheetContext) {
        return BlocProvider.value(
          value: playlistBloc,
          child: PlaylistSelectSheet(trackIds: trackIds),
        );
      },
    );
  }

  @override
  State<PlaylistSelectSheet> createState() => _PlaylistSelectSheetState();
}

class _PlaylistSelectSheetState extends State<PlaylistSelectSheet> {
  final TextEditingController _filterController = TextEditingController();
  String _filterQuery = '';
  String? _pendingPlaylistName;
  Map<String, Set<String>> _existingByPlaylist = {};
  bool _membershipLoaded = false;
  List<String>? _loadedForPlaylistIds;

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  void _scheduleMembershipLoad(List<Playlist> playlists) {
    final ids = playlists.map((p) => p.id).toList();
    if (_loadedForPlaylistIds != null &&
        listEquals(_loadedForPlaylistIds, ids)) {
      return;
    }
    _loadedForPlaylistIds = ids;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      if (ids.isEmpty || widget.trackIds.isEmpty) {
        setState(() {
          _existingByPlaylist = {};
          _membershipLoaded = true;
        });
        return;
      }

      final map = await getIt<PlaylistRepository>()
          .getExistingTrackIdsByPlaylist(ids, widget.trackIds);
      if (!mounted) return;
      setState(() {
        _existingByPlaylist = map;
        _membershipLoaded = true;
      });
    });
  }

  List<String> _tracksToAdd(Playlist playlist) {
    final existing = _existingByPlaylist[playlist.id] ?? const <String>{};
    final toAdd = <String>[];
    final seen = <String>{};
    for (final trackId in widget.trackIds) {
      if (!existing.contains(trackId) && seen.add(trackId)) {
        toAdd.add(trackId);
      }
    }
    return toAdd;
  }

  List<String> _tracksToRemove(Playlist playlist) {
    final existing = _existingByPlaylist[playlist.id] ?? const <String>{};
    final toRemove = <String>[];
    final seen = <String>{};
    for (final trackId in widget.trackIds) {
      if (existing.contains(trackId) && seen.add(trackId)) {
        toRemove.add(trackId);
      }
    }
    return toRemove;
  }

  bool _isAlreadyInPlaylist(Playlist playlist) {
    if (!_membershipLoaded) {
      return false;
    }
    final requested = widget.trackIds.toSet();
    if (requested.isEmpty) {
      return false;
    }
    final existing = _existingByPlaylist[playlist.id] ?? const <String>{};
    return requested.every(existing.contains);
  }

  void _addTracks(
    BuildContext context,
    AppLocalizations l10n,
    Playlist playlist,
    List<String> trackIds,
  ) {
    if (trackIds.isEmpty) {
      return;
    }
    context.read<PlaylistBloc>().add(
      PlaylistAddTracksRequested(playlistId: playlist.id, trackIds: trackIds),
    );
    setState(() {
      final current = _existingByPlaylist[playlist.id] ?? const <String>{};
      _existingByPlaylist = {
        ..._existingByPlaylist,
        playlist.id: {...current, ...trackIds},
      };
    });
  }

  void _removeTracks(
    BuildContext context,
    AppLocalizations l10n,
    Playlist playlist,
    List<String> trackIds,
  ) {
    if (trackIds.isEmpty) {
      return;
    }
    context.read<PlaylistBloc>().add(
      PlaylistRemoveTracksRequested(
        playlistId: playlist.id,
        trackIds: trackIds,
      ),
    );
    setState(() {
      final current = _existingByPlaylist[playlist.id] ?? const <String>{};
      final updated = Set<String>.from(current)..removeAll(trackIds);
      _existingByPlaylist = {..._existingByPlaylist, playlist.id: updated};
    });
  }

  Future<void> _createNewPlaylist(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.createPlaylist),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(labelText: l10n.playlistName),
            onSubmitted: (value) =>
                Navigator.of(dialogContext).pop(value.trim()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text.trim()),
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );

    if (name == null || name.isEmpty || !context.mounted) {
      return;
    }

    setState(() {
      _pendingPlaylistName = name;
      _filterController.clear();
      _filterQuery = '';
    });

    context.read<PlaylistBloc>().add(PlaylistCreateRequested(name));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isGlass = AdaptiveSurface.isGlassActive(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return BlocListener<PlaylistBloc, PlaylistState>(
      listenWhen: (previous, current) =>
          (previous.playlists != current.playlists &&
              _pendingPlaylistName != null) ||
          (previous.errorMessage != current.errorMessage &&
              current.errorMessage != null),
      listener: (context, state) {
        if (state.errorMessage != null) {
          _pendingPlaylistName = null;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          return;
        }

        // Find the newly created playlist
        final newPlaylist = state.playlists.firstWhere(
          (p) => p.name == _pendingPlaylistName,
          orElse: () => state.playlists.first,
        );
        final trackIds = widget.trackIds.toSet().toList();
        _pendingPlaylistName = null;
        _addTracks(context, l10n, newPlaylist, trackIds);
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          expand: false,
          builder: (sheetContext, scrollController) {
            Widget content = Column(
              children: [
                // ── Drag Handle ───────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.4,
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),

                // ── Header Row ────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ).scaled(context),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.addToPlaylist,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: l10n.cancel,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),

                // ── Create New Playlist Button ────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    6,
                  ).scaled(context),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: () => _createNewPlaylist(context, l10n),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.createPlaylist),
                    ),
                  ),
                ),

                // ── Filter Playlists Field ────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    6,
                    16,
                    12,
                  ).scaled(context),
                  child: TextField(
                    controller: _filterController,
                    onChanged: (val) {
                      setState(() {
                        _filterQuery = val;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: l10n.search,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _filterQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              tooltip: l10n.clear,
                              onPressed: () {
                                _filterController.clear();
                                setState(() {
                                  _filterQuery = '';
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ).scaled(context),
                    ),
                  ),
                ),

                const Divider(height: 1),

                // ── Playlists List ────────────────────────────────────────
                Expanded(
                  child: BlocBuilder<PlaylistBloc, PlaylistState>(
                    builder: (context, state) {
                      if (state.isLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final allPlaylists = state.playlists;
                      _scheduleMembershipLoad(allPlaylists);

                      final query = _filterQuery.trim().toLowerCase();
                      final playlists = query.isEmpty
                          ? allPlaylists
                          : allPlaylists
                                .where(
                                  (p) => p.name.toLowerCase().contains(query),
                                )
                                .toList();

                      if (allPlaylists.isEmpty || playlists.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0).scaled(context),
                            child: Text(
                              l10n.emptyPlaylist,
                              style: theme.textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: playlists.length,
                        itemBuilder: (context, index) {
                          final playlist = playlists[index];
                          final isAlreadyIn = _isAlreadyInPlaylist(playlist);
                          final isMood = playlist.isMoodGenerated;
                          final canAdd =
                              _membershipLoaded && !isAlreadyIn && !isMood;
                          final canRemove =
                              _membershipLoaded && isAlreadyIn && !isMood;

                          final trailing = isAlreadyIn
                              ? IconButton(
                                  icon: const Icon(Icons.check_circle),
                                  color: (isMood || !_membershipLoaded)
                                      ? theme.disabledColor
                                      : theme.colorScheme.primary,
                                  tooltip: l10n.removeFromPlaylist,
                                  onPressed: canRemove
                                      ? () {
                                          final toRemove = _tracksToRemove(
                                            playlist,
                                          );
                                          _removeTracks(
                                            context,
                                            l10n,
                                            playlist,
                                            toRemove,
                                          );
                                        }
                                      : null,
                                )
                              : IconButton(
                                  icon: const Icon(Icons.add),
                                  color: (isMood || !_membershipLoaded)
                                      ? theme.disabledColor
                                      : theme.colorScheme.primary,
                                  tooltip: l10n.addToPlaylist,
                                  onPressed: canAdd
                                      ? () {
                                          final toAdd = _tracksToAdd(playlist);
                                          _addTracks(
                                            context,
                                            l10n,
                                            playlist,
                                            toAdd,
                                          );
                                        }
                                      : null,
                                );

                          return ListTile(
                            leading: Icon(
                              Icons.queue_music,
                              color: isMood
                                  ? theme.disabledColor
                                  : theme.colorScheme.secondary,
                            ),
                            title: Text(playlist.name),
                            subtitle: Text(
                              l10n.trackCount(playlist.trackCount),
                            ),
                            trailing: trailing,
                            onTap: canAdd
                                ? () {
                                    final toAdd = _tracksToAdd(playlist);
                                    _addTracks(context, l10n, playlist, toAdd);
                                  }
                                : (canRemove
                                      ? () {
                                          final toRemove = _tracksToRemove(
                                            playlist,
                                          );
                                          _removeTracks(
                                            context,
                                            l10n,
                                            playlist,
                                            toRemove,
                                          );
                                        }
                                      : null),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            );

            if (isGlass) {
              content = AdaptiveSurface(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                clipBehavior: Clip.antiAlias,
                child: Material(color: Colors.transparent, child: content),
              );
            }

            return content;
          },
        ),
      ),
    );
  }
}

/// Backwards-compatibility alias for [PlaylistSelectSheet].
typedef PlaylistSelectDialog = PlaylistSelectSheet;

/// Preview of PlaylistSelectSheet structure.
@ComponentPreview(name: 'PlaylistSelectSheet')
Widget playlistSelectSheetPreview() {
  return const PlaylistSelectSheet(trackIds: ['t1', 't2']);
}
