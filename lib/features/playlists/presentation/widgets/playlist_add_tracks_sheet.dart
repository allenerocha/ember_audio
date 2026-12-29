// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/widgets/adaptive_surface.dart';
import 'package:ember_audio/core/presentation/widgets/artwork_pie.dart';
import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Flat list row for search results inside [PlaylistAddTracksSheet].
sealed class _AddSearchRow {
  const _AddSearchRow();
}

class _AddSearchHeaderRow extends _AddSearchRow {
  const _AddSearchHeaderRow(this.label);

  final String label;
}

class _AddSearchArtistRow extends _AddSearchRow {
  const _AddSearchArtistRow(this.artist);

  final ArtistOverview artist;
}

class _AddSearchAlbumRow extends _AddSearchRow {
  const _AddSearchAlbumRow(this.album);

  final AlbumOverview album;
}

class _AddSearchTrackRow extends _AddSearchRow {
  const _AddSearchTrackRow(this.track);

  final TrackOverview track;
}

/// A modal bottom sheet allowing the user to search artists, albums, and tracks
/// and add them directly to a [playlist].
class PlaylistAddTracksSheet extends StatefulWidget {
  /// Creates the add-tracks search sheet.
  const PlaylistAddTracksSheet({
    super.key,
    required this.playlist,
    this.initialTrackIds = const {},
  });

  /// The destination playlist.
  final Playlist playlist;

  /// Track IDs already present in [playlist] when the sheet opens.
  final Set<String> initialTrackIds;

  /// Displays the add-tracks search bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required Playlist playlist,
    Set<String> initialTrackIds = const {},
  }) {
    final playlistBloc = context.read<PlaylistBloc>();

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (sheetContext) {
        return BlocProvider.value(
          value: playlistBloc,
          child: PlaylistAddTracksSheet(
            playlist: playlist,
            initialTrackIds: initialTrackIds,
          ),
        );
      },
    );
  }

  @override
  State<PlaylistAddTracksSheet> createState() => _PlaylistAddTracksSheetState();
}

class _PlaylistAddTracksSheetState extends State<PlaylistAddTracksSheet> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  LibrarySearchResults _results = const LibrarySearchResults();
  bool _isLoading = false;
  int _searchGeneration = 0;
  Timer? _debounceTimer;

  late Set<String> _playlistTrackIds;
  final Set<String> _optimisticallyAddedTrackIds = {};
  final Map<String, Set<String>> _artistTrackIds = {};
  final Map<String, Set<String>> _albumTrackIds = {};
  final Set<String> _pendingKeys = {};

  @override
  void initState() {
    super.initState();
    final blocState = context.read<PlaylistBloc>().state;
    final fromBloc = blocState.selectedPlaylistId == widget.playlist.id
        ? blocState.selectedTrackOverviews.map((t) => t.id)
        : const <String>[];
    _playlistTrackIds = {...widget.initialTrackIds, ...fromBloc};
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value);
    _debounceTimer?.cancel();

    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _searchGeneration++;
      setState(() {
        _results = const LibrarySearchResults();
        _isLoading = false;
      });
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 250), () {
      unawaited(_performSearch(trimmed));
    });
  }

  void _clearSearch() {
    _debounceTimer?.cancel();
    _searchGeneration++;
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _results = const LibrarySearchResults();
      _isLoading = false;
    });
  }

  Future<void> _performSearch(String query) async {
    final generation = ++_searchGeneration;
    setState(() => _isLoading = true);

    final results = await getIt<LibraryRepository>().searchLibrary(
      query,
      titleOnly: true,
    );
    if (!mounted || generation != _searchGeneration) return;

    setState(() {
      _results = results;
      _isLoading = false;
    });

    if (_playlistTrackIds.isNotEmpty &&
        (results.artists.isNotEmpty || results.albums.isNotEmpty)) {
      unawaited(_preloadGroupMembership(results, generation));
    }
  }

  Future<void> _preloadGroupMembership(
    LibrarySearchResults results,
    int generation,
  ) async {
    final libraryRepo = getIt<LibraryRepository>();
    final updatedArtists = <String, Set<String>>{};
    final updatedAlbums = <String, Set<String>>{};

    await Future.wait([
      for (final artist in results.artists)
        if (!_artistTrackIds.containsKey(artist.id))
          () async {
            try {
              final res = await libraryRepo.getTracksForArtist(artist.name);
              final ids = res.fold(
                onFailure: (_) => const <String>[],
                onSuccess: (tracks) => tracks.map((t) => t.id).toList(),
              );
              if (ids.isNotEmpty) {
                updatedArtists[artist.id] = ids.toSet();
              }
            } catch (_) {}
          }(),
      for (final album in results.albums)
        if (!_albumTrackIds.containsKey(album.id))
          () async {
            try {
              final res = await libraryRepo.getTrackOverviewsForAlbum(
                album.artistName,
                album.title,
              );
              final ids = res.fold(
                onFailure: (_) => const <String>[],
                onSuccess: (tracks) => tracks.map((t) => t.id).toList(),
              );
              if (ids.isNotEmpty) {
                updatedAlbums[album.id] = ids.toSet();
              }
            } catch (_) {}
          }(),
    ]);

    if (!mounted || generation != _searchGeneration) return;
    if (updatedArtists.isEmpty && updatedAlbums.isEmpty) return;

    setState(() {
      _artistTrackIds.addAll(updatedArtists);
      _albumTrackIds.addAll(updatedAlbums);
    });
  }

  bool _isTrackAdded(TrackOverview track) =>
      _playlistTrackIds.contains(track.id);

  bool _isAlbumAdded(AlbumOverview album) {
    final ids = _albumTrackIds[album.id];
    return ids != null &&
        ids.isNotEmpty &&
        ids.every(_playlistTrackIds.contains);
  }

  bool _isArtistAdded(ArtistOverview artist) {
    final ids = _artistTrackIds[artist.id];
    return ids != null &&
        ids.isNotEmpty &&
        ids.every(_playlistTrackIds.contains);
  }

  void _dispatchAddTracks(List<String> trackIds) {
    final toAdd = <String>[];
    final seen = <String>{};
    for (final id in trackIds) {
      if (!_playlistTrackIds.contains(id) && seen.add(id)) {
        toAdd.add(id);
      }
    }
    if (toAdd.isEmpty) return;

    context.read<PlaylistBloc>().add(
      PlaylistAddTracksRequested(
        playlistId: widget.playlist.id,
        trackIds: toAdd,
      ),
    );
    setState(() {
      _optimisticallyAddedTrackIds.addAll(toAdd);
      _playlistTrackIds = {..._playlistTrackIds, ...toAdd};
    });
  }

  void _addTrack(TrackOverview track) {
    if (_isTrackAdded(track)) return;
    _dispatchAddTracks([track.id]);
  }

  Future<void> _addAlbum(AlbumOverview album) async {
    final pendingKey = 'album:${album.id}';
    if (_pendingKeys.contains(pendingKey) || _isAlbumAdded(album)) return;

    final cached = _albumTrackIds[album.id];
    if (cached != null) {
      _dispatchAddTracks(cached.toList());
      return;
    }

    setState(() => _pendingKeys.add(pendingKey));
    try {
      final res = await getIt<LibraryRepository>().getTrackOverviewsForAlbum(
        album.artistName,
        album.title,
      );
      if (!mounted) return;
      final trackIds = res.fold(
        onFailure: (_) => const <String>[],
        onSuccess: (tracks) => tracks.map((t) => t.id).toList(),
      );
      if (trackIds.isNotEmpty) {
        _albumTrackIds[album.id] = trackIds.toSet();
        _dispatchAddTracks(trackIds);
      }
    } finally {
      if (mounted) {
        setState(() => _pendingKeys.remove(pendingKey));
      }
    }
  }

  Future<void> _addArtist(ArtistOverview artist) async {
    final pendingKey = 'artist:${artist.id}';
    if (_pendingKeys.contains(pendingKey) || _isArtistAdded(artist)) return;

    final cached = _artistTrackIds[artist.id];
    if (cached != null) {
      _dispatchAddTracks(cached.toList());
      return;
    }

    setState(() => _pendingKeys.add(pendingKey));
    try {
      final res = await getIt<LibraryRepository>().getTracksForArtist(
        artist.name,
      );
      if (!mounted) return;
      final trackIds = res.fold(
        onFailure: (_) => const <String>[],
        onSuccess: (tracks) => tracks.map((t) => t.id).toList(),
      );
      if (trackIds.isNotEmpty) {
        _artistTrackIds[artist.id] = trackIds.toSet();
        _dispatchAddTracks(trackIds);
      }
    } finally {
      if (mounted) {
        setState(() => _pendingKeys.remove(pendingKey));
      }
    }
  }

  List<_AddSearchRow> _buildFlatRows(AppLocalizations l10n) {
    return [
      if (_results.artists.isNotEmpty) ...[
        _AddSearchHeaderRow(l10n.artists),
        ..._results.artists.map(_AddSearchArtistRow.new),
      ],
      if (_results.albums.isNotEmpty) ...[
        _AddSearchHeaderRow(l10n.albums),
        ..._results.albums.map(_AddSearchAlbumRow.new),
      ],
      if (_results.tracks.isNotEmpty) ...[
        _AddSearchHeaderRow(l10n.tracks),
        ..._results.tracks.map(_AddSearchTrackRow.new),
      ],
    ];
  }

  Widget _buildTrailingAction({
    required ThemeData theme,
    required AppLocalizations l10n,
    required bool isAdded,
    required bool isPending,
    required VoidCallback onAdd,
  }) {
    if (isPending) {
      return const SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (isAdded) {
      return SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: Icon(Icons.check_circle, color: theme.colorScheme.primary),
        ),
      );
    }

    return IconButton(
      icon: const Icon(Icons.add),
      color: theme.colorScheme.primary,
      tooltip: l10n.addToPlaylist,
      onPressed: onAdd,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isGlass = AdaptiveSurface.isGlassActive(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final query = _searchQuery.trim();
    final isSpacious = context.appDensity == AppDensity.spacious;
    final artSize = isSpacious ? 56.0 : 40.0;
    final cornerRadius = isSpacious ? 8.0 : 6.0;

    return BlocListener<PlaylistBloc, PlaylistState>(
      listenWhen: (previous, current) =>
          (current.selectedPlaylistId == widget.playlist.id &&
              previous.selectedTrackOverviews !=
                  current.selectedTrackOverviews) ||
          (previous.errorMessage != current.errorMessage &&
              current.errorMessage != null),
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          return;
        }
        if (state.selectedPlaylistId == widget.playlist.id) {
          setState(() {
            _playlistTrackIds = {
              ...state.selectedTrackOverviews.map((t) => t.id),
              ..._optimisticallyAddedTrackIds,
            };
          });
        }
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          expand: false,
          builder: (sheetContext, scrollController) {
            final rows = _buildFlatRows(l10n);

            Widget listArea;
            if (query.isEmpty) {
              listArea = Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0).scaled(context),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search,
                        size: 40,
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.searchSongsArtistsAlbumsHint,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            } else if (_isLoading && _results.isEmpty) {
              listArea = const Center(
                child: CircularProgressIndicator.adaptive(),
              );
            } else if (rows.isEmpty) {
              listArea = Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0).scaled(context),
                  child: Text(
                    l10n.noTracksMatchFilter,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            } else {
              listArea = ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: rows.length,
                itemBuilder: (context, index) {
                  final row = rows[index];
                  final showDivider =
                      index < rows.length - 1 &&
                      rows[index + 1] is! _AddSearchHeaderRow;

                  return switch (row) {
                    _AddSearchHeaderRow(:final label) => Padding(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        16,
                        16,
                        8,
                      ).scaled(context),
                      child: Text(
                        label,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    _AddSearchArtistRow(:final artist) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: _ArtistSearchAvatar(
                            picturePath: artist.picturePath,
                            size: artSize,
                          ),
                          title: Text(
                            artist.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            // ignore: avoid_hardcoded_text
                            '${l10n.albumCount(artist.albumCount)} · ${l10n.songCount(artist.trackCount)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: _buildTrailingAction(
                            theme: theme,
                            l10n: l10n,
                            isAdded: _isArtistAdded(artist),
                            isPending: _pendingKeys.contains(
                              'artist:${artist.id}',
                            ),
                            onAdd: () => unawaited(_addArtist(artist)),
                          ),
                          onTap: _isArtistAdded(artist)
                              ? null
                              : () => unawaited(_addArtist(artist)),
                        ),
                        if (showDivider) const Divider(height: 1),
                      ],
                    ),
                    _AddSearchAlbumRow(:final album) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: ArtworkPie(
                            artworkPaths:
                                album.artworkPath != null &&
                                    album.artworkPath!.isNotEmpty
                                ? [album.artworkPath!]
                                : const <String>[],
                            size: artSize,
                            isCircle: true,
                            fallbackIcon: Icons.album_outlined,
                          ),
                          title: Text(
                            album.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            // ignore: avoid_hardcoded_text
                            '${album.artistName} · ${l10n.songCount(album.trackCount)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: _buildTrailingAction(
                            theme: theme,
                            l10n: l10n,
                            isAdded: _isAlbumAdded(album),
                            isPending: _pendingKeys.contains(
                              'album:${album.id}',
                            ),
                            onAdd: () => unawaited(_addAlbum(album)),
                          ),
                          onTap: _isAlbumAdded(album)
                              ? null
                              : () => unawaited(_addAlbum(album)),
                        ),
                        if (showDivider) const Divider(height: 1),
                      ],
                    ),
                    _AddSearchTrackRow(:final track) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(cornerRadius),
                            child: SizedBox(
                              width: artSize,
                              height: artSize,
                              child: TrackCoverArt(
                                smallPath: track.smallArtworkPath,
                                mediumPath: track.mediumArtworkPath,
                                largePath: track.largeArtworkPath,
                                artworkPath: track.artworkPath,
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
                          subtitle: Text.rich(
                            TextSpan(
                              children: [
                                if (track.isExplicit) ...[
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 4),
                                      child: Icon(
                                        Icons.explicit,
                                        size: 14,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                                TextSpan(
                                  // ignore: avoid_hardcoded_text
                                  text:
                                      '${track.artist.isEmpty ? l10n.unknownArtist : track.artist} · ${track.album}',
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: _buildTrailingAction(
                            theme: theme,
                            l10n: l10n,
                            isAdded: _isTrackAdded(track),
                            isPending: false,
                            onAdd: () => _addTrack(track),
                          ),
                          onTap: _isTrackAdded(track)
                              ? null
                              : () => _addTrack(track),
                        ),
                        if (showDivider) const Divider(height: 1),
                      ],
                    ),
                  };
                },
              );
            }

            Widget content = Column(
              children: [
                // Drag Handle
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

                // Header Row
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

                // Search Field
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    6,
                    16,
                    12,
                  ).scaled(context),
                  child: TextField(
                    controller: _searchController,
                    autofocus: true,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: l10n.searchSongsArtistsAlbumsHint,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              tooltip: l10n.clear,
                              onPressed: _clearSearch,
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

                // Search Results Area
                Expanded(child: listArea),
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

class _ArtistSearchAvatar extends StatelessWidget {
  const _ArtistSearchAvatar({required this.picturePath, required this.size});

  final String? picturePath;
  final double size;

  @override
  Widget build(BuildContext context) {
    final raw = picturePath?.trim();
    if (raw == null || raw.isEmpty || raw.startsWith('remote://')) {
      return _placeholder(context);
    }

    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheSize = (size * dpr).round();

    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return ClipOval(
        child: SizedBox(
          width: size,
          height: size,
          child: Image.network(
            raw,
            fit: BoxFit.cover,
            cacheWidth: cacheSize,
            errorBuilder: (context, error, stackTrace) => _placeholder(context),
          ),
        ),
      );
    }

    final resolved = AppPathResolver.resolve(raw);
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: Image.file(
          File(resolved),
          fit: BoxFit.cover,
          cacheWidth: cacheSize,
          errorBuilder: (context, error, stackTrace) => _placeholder(context),
        ),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: colorScheme.primaryContainer,
      child: Icon(
        Icons.person_outline,
        color: colorScheme.onPrimaryContainer,
        size: size * 0.5,
      ),
    );
  }
}
