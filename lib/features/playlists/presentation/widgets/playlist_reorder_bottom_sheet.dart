// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';

/// Shows a modal bottom sheet allowing the user to drag and reorder playlist tracks.
void showPlaylistReorderBottomSheet(
  BuildContext context, {
  required String playlistId,
}) {
  final playlistBloc = context.read<PlaylistBloc>();

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    // shape: const RoundedRectangleBorder(
    //   borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    // ),
    builder: (sheetContext) {
      return BlocProvider.value(
        value: playlistBloc,
        child: DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return BlocBuilder<PlaylistBloc, PlaylistState>(
              builder: (context, state) {
                final l10n = AppLocalizations.of(context);
                final tracks = state.selectedPlaylistId == playlistId
                    ? state.selectedTrackOverviews
                    : const <TrackOverview>[];

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ).scaled(context),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.reorderPlaylist,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.check),
                            tooltip: l10n.done,
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: tracks.isEmpty
                          ? Center(child: Text(l10n.noTracksInPlaylist))
                          : ReorderableListView.builder(
                              scrollController: scrollController,
                              padding: const EdgeInsets.only(bottom: 24),
                              itemCount: tracks.length,
                              onReorderItem: (oldIndex, newIndex) {
                                final reordered = List<TrackOverview>.of(
                                  tracks,
                                );
                                final item = reordered.removeAt(oldIndex);
                                reordered.insert(newIndex, item);
                                context.read<PlaylistBloc>().add(
                                  PlaylistReorderRequested(
                                    playlistId: playlistId,
                                    orderedTrackIds: reordered
                                        .map((t) => t.id)
                                        .toList(),
                                  ),
                                );
                              },

                              itemBuilder: (context, index) {
                                final track = tracks[index];
                                final textScale = MediaQuery.textScalerOf(
                                  context,
                                ).scale(1.0).clamp(1.0, 2.5);
                                final widgetsL10n = WidgetsLocalizations.of(
                                  context,
                                );

                                void moveTrack(int from, int to) {
                                  final reordered = List<TrackOverview>.of(
                                    tracks,
                                  );
                                  final moved = reordered.removeAt(from);
                                  reordered.insert(to, moved);
                                  context.read<PlaylistBloc>().add(
                                    PlaylistReorderRequested(
                                      playlistId: playlistId,
                                      orderedTrackIds: reordered
                                          .map((t) => t.id)
                                          .toList(),
                                    ),
                                  );
                                }

                                final customActions =
                                    <CustomSemanticsAction, VoidCallback>{};
                                if (index > 0) {
                                  customActions[CustomSemanticsAction(
                                    label: widgetsL10n.reorderItemUp,
                                  )] = () =>
                                      moveTrack(index, index - 1);
                                }
                                if (index < tracks.length - 1) {
                                  customActions[CustomSemanticsAction(
                                    label: widgetsL10n.reorderItemDown,
                                  )] = () =>
                                      moveTrack(index, index + 1);
                                }

                                return Semantics(
                                  key: ValueKey(track.id),
                                  customSemanticsActions: customActions,
                                  child: ListTile(
                                    leading: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minWidth: (24.0 * textScale)
                                            .ceilToDouble(),
                                      ),
                                      child: Text(
                                        // ignore: avoid_hardcoded_text
                                        '${index + 1}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                    title: Text(
                                      track.title.isEmpty
                                          ? l10n.unknownTitle
                                          : track.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      track.artist.isEmpty
                                          ? l10n.unknownArtist
                                          : track.artist,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    trailing: const Icon(Icons.drag_handle),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      );
    },
  );
}
