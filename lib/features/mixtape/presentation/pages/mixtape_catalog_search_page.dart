// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Screen allowing guests to search the host's music catalog and add tracks to the live session queue.
class MixtapeCatalogSearchPage extends StatefulWidget {
  const MixtapeCatalogSearchPage({super.key});

  /// Displays the search screen.
  static Future<void> show(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const MixtapeCatalogSearchPage()),
    );
  }

  @override
  State<MixtapeCatalogSearchPage> createState() =>
      _MixtapeCatalogSearchPageState();
}

class _MixtapeCatalogSearchPageState extends State<MixtapeCatalogSearchPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    context.read<MixtapeBloc>().add(MixtapeCatalogSearchRequested(val));
  }

  void _queueTrack(Map<String, dynamic> track, {bool playNext = false}) {
    context.read<MixtapeBloc>().add(
      MixtapeTrackAddRequested(
        trackId: track['id'] as String,
        title: track['title'] as String,
        artist: track['artist'] as String,
        album: track['album'] as String? ?? '',
        durationMs: track['durationMs'] as int? ?? 0,
        playNext: playNext,
      ),
    );

    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          playNext
              ? l10n.playingNextTrack(track['title'] as String)
              : l10n.addedToMixtapeTrack(track['title'] as String),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        titleSpacing: 0,
        title: TextField(
          controller: _searchController,
          autofocus: true,
          onChanged: _onSearchChanged,
          decoration: InputDecoration(
            hintText: l10n.searchSongsArtistsAlbumsHint,
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    tooltip: l10n.clear,
                    onPressed: () {
                      _searchController.clear();
                      _onSearchChanged('');
                    },
                  )
                : null,
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.4,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: const [SizedBox(width: 12)],
      ),
      body: SafeArea(
        child: BlocBuilder<MixtapeBloc, MixtapeState>(
          builder: (context, state) {
            if (state.isSearching) {
              return const Center(child: CircularProgressIndicator.adaptive());
            }

            if (state.searchResults.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search,
                        size: 48,
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _searchController.text.isEmpty
                            ? l10n.typeAboveToSearchHost
                            : l10n.noTracksFoundMatching(
                                _searchController.text,
                              ),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: state.searchResults.length,
              itemBuilder: (context, index) {
                final track = state.searchResults[index];
                final title = track['title'] as String? ?? l10n.unknownTitle;
                final artist = track['artist'] as String? ?? l10n.unknownArtist;
                final album = track['album'] as String? ?? '';

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.music_note, size: 22),
                  ),
                  title: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    album.isNotEmpty ? '$artist • $album' : artist,
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    color: theme.colorScheme.primary,
                    tooltip: l10n.addToQueue,
                    onPressed: () => _queueTrack(track),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
