// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/shell/app_shell.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
import 'package:ember_audio/core/presentation/widgets/surface_dimmed.dart';
import 'package:ember_audio/core/presentation/widgets/track_options_bottom_sheet.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/pages/artist_albums_page.dart';
import 'package:ember_audio/features/library/presentation/widgets/slidable_tile.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

Future<List<Track>> _hydrateTracks(List<String> ids) async {
  if (ids.isEmpty) return const [];
  final result = await getIt<LibraryRepository>().getTracksByIds(ids);
  return result.fold(onFailure: (_) => <Track>[], onSuccess: (t) => t);
}

/// Flat list row for list-mode search results.
sealed class _SearchRow {
  const _SearchRow();
}

class _SearchHeaderRow extends _SearchRow {
  const _SearchHeaderRow(this.label, {this.showAlbumIcon = false});

  final String label;
  final bool showAlbumIcon;
}

class _SearchArtistRow extends _SearchRow {
  const _SearchArtistRow(this.artist);

  final ArtistOverview artist;
}

class _SearchAlbumRow extends _SearchRow {
  const _SearchAlbumRow(this.album);

  final AlbumOverview album;
}

class _SearchTrackRow extends _SearchRow {
  const _SearchTrackRow(this.track);

  final TrackOverview track;
}

/// Full library search page for artists, albums, and tracks.
class SearchPage extends StatefulWidget {
  /// Creates the search page.
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  final Map<String, int> _artistImageVersions = {};

  final GlobalKey _searchInputKey = GlobalKey();

  String _searchQuery = '';
  LibrarySearchResults _results = const LibrarySearchResults();
  bool _isLoading = false;
  int _searchGeneration = 0;
  Timer? _debounceTimer;

  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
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
    _controller.clear();
    setState(() {
      _searchQuery = '';
      _results = const LibrarySearchResults();
      _isLoading = false;
    });
  }

  Future<void> _performSearch(String query) async {
    final generation = ++_searchGeneration;
    setState(() => _isLoading = true);

    final results = await getIt<LibraryRepository>().searchLibrary(query);
    if (!mounted || generation != _searchGeneration) return;

    setState(() {
      _results = results;
      _isLoading = false;
    });
  }

  List<_SearchRow> _buildFlatRows({
    required AppLocalizations l10n,
    required List<ArtistOverview> artists,
    required List<AlbumOverview> albums,
    required List<TrackOverview> tracks,
  }) {
    return [
      if (artists.isNotEmpty) ...[
        _SearchHeaderRow(l10n.artists),
        ...artists.map(_SearchArtistRow.new),
      ],
      if (albums.isNotEmpty) ...[
        _SearchHeaderRow(l10n.albums, showAlbumIcon: true),
        ...albums.map(_SearchAlbumRow.new),
      ],
      if (tracks.isNotEmpty) ...[
        _SearchHeaderRow(l10n.tracks),
        ...tracks.map(_SearchTrackRow.new),
      ],
    ];
  }

  Future<void> _playTrackOverviews(
    BuildContext context,
    List<TrackOverview> overviews, {
    required int startIndex,
  }) async {
    final tracks = await _hydrateTracks(overviews.map((o) => o.id).toList());
    if (!context.mounted || tracks.isEmpty) return;

    final startId = startIndex >= 0 && startIndex < overviews.length
        ? overviews[startIndex].id
        : null;
    final resolvedIndex = startId == null
        ? 0
        : tracks.indexWhere((t) => t.id == startId);

    context.read<PlayerBloc>().add(
      PlayerPlayTracks(
        tracks,
        startIndex: resolvedIndex >= 0 ? resolvedIndex : 0,
      ),
    );
  }

  Future<void> _playNextOverview(
    BuildContext context,
    TrackOverview overview,
  ) async {
    final tracks = await _hydrateTracks([overview.id]);
    if (!context.mounted || tracks.isEmpty) return;
    context.read<PlayerBloc>().add(PlayerPlayNext(tracks));
  }

  Future<void> _showOptionsForOverview(
    BuildContext context,
    TrackOverview overview,
  ) async {
    final tracks = await _hydrateTracks([overview.id]);
    if (!context.mounted || tracks.isEmpty) return;
    showTrackOptionsMenu(context: context, track: tracks.first);
  }

  void _openArtist(BuildContext context, ArtistOverview artistOverview) {
    AppShell.openArtist(
      context,
      artistLabel: artistOverview.name,
      artistId: artistOverview.id,
    );
  }

  String _formatAlbumSubtitle(AlbumOverview album, AppLocalizations l10n) {
    final parts = <String>[];
    if (album.artistName.isNotEmpty) {
      parts.add(album.artistName);
    }
    if (album.year != null) {
      parts.add('${album.year}');
    }
    parts.add(l10n.songCount(album.trackCount));
    return parts.join(' · ');
  }

  void _openAlbum(BuildContext context, AlbumOverview albumOverview) {
    AppShell.openAlbum(
      context,
      artistLabel: albumOverview.artistName,
      albumLabel: albumOverview.title,
      artistId: albumOverview.artistId,
      albumId: albumOverview.id,
      year: albumOverview.year?.toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = _searchQuery.trim();
    final matchedArtists = _results.artists;
    final matchedAlbums = _results.albums;
    final matchedTracks = _results.tracks;

    final hasActiveTrack = context.select<PlayerBloc, bool>(
      (b) => b.state.currentTrack != null,
    );
    final showListArtwork = context.select<SettingsBloc, bool>(
      (b) => b.state.settings.showListArtwork,
    );
    final layoutMode = context.select<SettingsBloc, LayoutMode>(
      (b) => b.state.settings.layoutMode,
    );
    final currentTrackId = context.select<PlayerBloc, String?>(
      (b) => b.state.currentTrack?.id,
    );

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.search,
      showcaseKeys: [_searchInputKey],
      builder: (showcaseContext) => Scaffold(
        appBar: AppBar(title: Text(l10n.search)),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0).scaled(context),
              child: AppShowcase(
                showcaseKey: _searchInputKey,
                title: l10n.navSearch,
                description: l10n.showcaseSearchDesc,
                child: TextField(
                  controller: _controller,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: l10n.search,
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
            ),
            const Divider(height: 1),
            Expanded(
              child: query.isEmpty
                  ? Center(
                      child: Text(
                        l10n.search,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : (_isLoading && _results.isEmpty)
                  ? const Center(child: CircularProgressIndicator.adaptive())
                  : _results.isEmpty
                  ? Center(child: Text(l10n.noTracksMatchFilter))
                  : layoutMode == LayoutMode.tile
                  ? _buildSearchTileResults(
                      context: context,
                      l10n: l10n,
                      matchedArtists: matchedArtists,
                      matchedAlbums: matchedAlbums,
                      matchedTracks: matchedTracks,
                      hasActiveTrack: hasActiveTrack,
                    )
                  : _buildSearchListResults(
                      context: context,
                      l10n: l10n,
                      matchedArtists: matchedArtists,
                      matchedAlbums: matchedAlbums,
                      matchedTracks: matchedTracks,
                      hasActiveTrack: hasActiveTrack,
                      showListArtwork: showListArtwork,
                      currentTrackId: currentTrackId,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchListResults({
    required BuildContext context,
    required AppLocalizations l10n,
    required List<ArtistOverview> matchedArtists,
    required List<AlbumOverview> matchedAlbums,
    required List<TrackOverview> matchedTracks,
    required bool hasActiveTrack,
    required bool showListArtwork,
    required String? currentTrackId,
  }) {
    final rows = _buildFlatRows(
      l10n: l10n,
      artists: matchedArtists,
      albums: matchedAlbums,
      tracks: matchedTracks,
    );

    return ListView.builder(
      padding: EdgeInsets.only(
        bottom: context.bottomBarSpacing(hasActiveTrack: hasActiveTrack),
      ),
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        return switch (row) {
          _SearchHeaderRow(:final label, :final showAlbumIcon) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8).scaled(context),
            child: Semantics(
              header: true,
              child: showAlbumIcon
                  ? Row(
                      children: [
                        const ExcludeSemantics(child: Icon(Icons.album)),
                        Text(
                          label,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ],
                    )
                  : Text(
                      label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
            ),
          ),
          _SearchArtistRow(:final artist) => Column(
            children: [
              ListTile(
                leading: showListArtwork
                    ? _ArtistAvatar(
                        key: ValueKey(
                          '${artist.name}_${_artistImageVersions[artist.name] ?? 0}',
                        ),
                        artist: artist.name,
                        picturePath: artist.picturePath,
                      )
                    : null,
                title: Text(artist.name),
                subtitle: Text(
                  // ignore: avoid_hardcoded_text
                  '${l10n.albumCount(artist.albumCount)} · ${l10n.songCount(artist.trackCount)}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openArtist(context, artist),
              ),
              const Divider(height: 1),
            ],
          ),
          _SearchAlbumRow(:final album) => Column(
            children: [
              ListTile(
                leading: showListArtwork
                    ? AlbumPieArt(
                        artworkPaths: album.artworkPath != null
                            ? [album.artworkPath!]
                            : const <String>[],
                      )
                    : null,
                title: Text(album.title),
                subtitle: Text(_formatAlbumSubtitle(album, l10n)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openAlbum(context, album),
              ),
              const Divider(height: 1),
            ],
          ),
          _SearchTrackRow(:final track) => _buildTrackListRow(
            context: context,
            l10n: l10n,
            track: track,
            matchedTracks: matchedTracks,
            showListArtwork: showListArtwork,
            isCurrentPlaying: currentTrackId == track.id,
          ),
        };
      },
    );
  }

  Widget _buildTrackListRow({
    required BuildContext context,
    required AppLocalizations l10n,
    required TrackOverview track,
    required List<TrackOverview> matchedTracks,
    required bool showListArtwork,
    required bool isCurrentPlaying,
  }) {
    final resolvedTrackArt = track.artworkPath != null
        ? AppPathResolver.resolve(track.artworkPath!)
        : null;
    final isSpacious = context.appDensity == AppDensity.spacious;
    final artSize = isSpacious ? 56.0 : 40.0;
    final cornerRadius = isSpacious ? 8.0 : 6.0;

    final listTile = ListTile(
      leading: showListArtwork
          ? (resolvedTrackArt != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(cornerRadius),
                    child: Image.file(
                      File(resolvedTrackArt),
                      width: artSize,
                      height: artSize,
                      cacheWidth: (artSize * 3).toInt(),
                      cacheHeight: (artSize * 3).toInt(),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: artSize,
                        height: artSize,
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(cornerRadius),
                        ),
                        child: Icon(
                          Icons.music_note,
                          size: isSpacious ? 28 : 20,
                        ),
                      ),
                    ),
                  )
                : Container(
                    width: artSize,
                    height: artSize,
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(cornerRadius),
                    ),
                    child: Icon(Icons.music_note, size: isSpacious ? 28 : 20),
                  ))
          : (isCurrentPlaying
                ? Icon(
                    Icons.volume_up,
                    color: Theme.of(context).colorScheme.primary,
                  )
                : null),
      title: Text(
        track.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: isCurrentPlaying ? FontWeight.bold : FontWeight.normal,
          color: isCurrentPlaying
              ? Theme.of(context).colorScheme.primary
              : null,
        ),
      ),
      subtitle: Text.rich(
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
                    semanticLabel: l10n.explicitContent,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
            TextSpan(
              // ignore: avoid_hardcoded_text
              text: '${track.artist} · ${track.album}',
            ),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (track.isCorrupted) ...[
            Tooltip(
              message: l10n.failedToRecognizeFileFormat,
              child: Icon(
                Icons.info_outline,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ] else ...[
            Text(
              _formatDuration(track.duration),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          IconButton(
            icon: const Icon(Icons.more_vert),
            tooltip: l10n.options,
            onPressed: () {
              unawaited(_showOptionsForOverview(context, track));
            },
          ),
        ],
      ),
      onTap: track.isCorrupted
          ? null
          : () {
              final index = matchedTracks.indexWhere((t) => t.id == track.id);
              unawaited(
                _playTrackOverviews(
                  context,
                  matchedTracks,
                  startIndex: index >= 0 ? index : 0,
                ),
              );
            },
    );

    final tileWidget = track.isCorrupted
        ? SurfaceDimmed(factor: 0.5, child: listTile)
        : listTile;

    return Column(
      key: ValueKey('search_track_${track.id}'),
      children: [
        SlidableTile(
          onPlayNext: track.isCorrupted
              ? () {}
              : () {
                  unawaited(_playNextOverview(context, track));
                },
          onTrash: () {
            context.read<LibraryBloc>().add(LibraryTracksTrashed([track.id]));
          },
          onDelete: () {
            context.read<LibraryBloc>().add(LibraryTracksDeleted([track.id]));
          },
          child: tileWidget,
        ),
        const Divider(height: 1),
      ],
    );
  }

  Widget _buildSearchTileResults({
    required BuildContext context,
    required AppLocalizations l10n,
    required List<ArtistOverview> matchedArtists,
    required List<AlbumOverview> matchedAlbums,
    required List<TrackOverview> matchedTracks,
    required bool hasActiveTrack,
  }) {
    final metrics = MediaTileMetrics.of(context);
    final bottom = context.bottomBarSpacing(hasActiveTrack: hasActiveTrack);

    return CustomScrollView(
      slivers: [
        if (matchedArtists.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8).scaled(context),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.artists,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              metrics.padding,
              0,
              metrics.padding,
              metrics.padding,
            ),
            sliver: SliverGrid(
              gridDelegate: metrics.gridDelegate,
              delegate: SliverChildBuilderDelegate((context, index) {
                final artistOverview = matchedArtists[index];
                final artist = artistOverview.name;
                return MediaTileCard(
                  title: artist,
                  // ignore: avoid_hardcoded_text
                  subtitle:
                      '${l10n.albumCount(artistOverview.albumCount)} · ${l10n.songCount(artistOverview.trackCount)}',
                  artwork: _ArtistAvatar(
                    key: ValueKey(
                      '${artist}_${_artistImageVersions[artist] ?? 0}',
                    ),
                    artist: artist,
                    picturePath: artistOverview.picturePath,
                    expand: true,
                  ),
                  onTap: () => _openArtist(context, artistOverview),
                );
              }, childCount: matchedArtists.length),
            ),
          ),
        ],
        if (matchedAlbums.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8).scaled(context),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.albums,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              metrics.padding,
              0,
              metrics.padding,
              metrics.padding,
            ),
            sliver: SliverGrid(
              gridDelegate: metrics.gridDelegate,
              delegate: SliverChildBuilderDelegate((context, index) {
                final albumOverview = matchedAlbums[index];
                final artworkPaths = albumOverview.artworkPath != null
                    ? [albumOverview.artworkPath!]
                    : <String>[];
                return MediaTileCard(
                  title: albumOverview.title,
                  subtitle: _formatAlbumSubtitle(albumOverview, l10n),
                  artwork: AlbumPieArt(
                    artworkPaths: artworkPaths,
                    expand: true,
                  ),
                  onTap: () => _openAlbum(context, albumOverview),
                );
              }, childCount: matchedAlbums.length),
            ),
          ),
        ],
        if (matchedTracks.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8).scaled(context),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.tracks,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              metrics.padding,
              0,
              metrics.padding,
              bottom,
            ),
            sliver: SliverGrid(
              gridDelegate: metrics.gridDelegate,
              delegate: SliverChildBuilderDelegate((context, index) {
                final track = matchedTracks[index];
                return MediaTileCard(
                  title: track.title,
                  // ignore: avoid_hardcoded_text
                  subtitle: '${track.artist} · ${track.album}',
                  isExplicit: track.isExplicit,
                  artwork: TrackCoverArt(
                    smallPath: track.smallArtworkPath,
                    mediumPath: track.mediumArtworkPath,
                    largePath: track.largeArtworkPath,
                    artworkPath: track.artworkPath,
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.more_vert),
                    tooltip: l10n.options,
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      unawaited(_showOptionsForOverview(context, track));
                    },
                  ),
                  onTap: track.isCorrupted
                      ? null
                      : () {
                          unawaited(
                            _playTrackOverviews(
                              context,
                              matchedTracks,
                              startIndex: index,
                            ),
                          );
                        },
                );
              }, childCount: matchedTracks.length),
            ),
          ),
        ],
        SliverToBoxAdapter(
          child: SizedBox(height: matchedTracks.isEmpty ? bottom : 0),
        ),
      ],
    );
  }
}

class _ArtistAvatar extends StatelessWidget {
  const _ArtistAvatar({
    super.key,
    required this.artist,
    this.picturePath,
    this.expand = false,
  });

  final String artist;
  final String? picturePath;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final resolvedPath = (picturePath != null && picturePath!.isNotEmpty)
        ? AppPathResolver.resolve(picturePath!)
        : null;

    if (resolvedPath == null) {
      return _placeholder(context);
    }

    final file = File(resolvedPath);

    if (expand) {
      final metrics = MediaTileMetrics.of(context);
      final cacheSize =
          (metrics.tileWidth * MediaQuery.devicePixelRatioOf(context))
              .ceil()
              .clamp(128, 512);
      return Image.file(
        file,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        cacheWidth: cacheSize,
        errorBuilder: (context, error, stackTrace) => _placeholder(context),
      );
    }

    final isSpacious = context.appDensity == AppDensity.spacious;
    final avatarRadius = isSpacious ? 28.0 : 20.0;
    final diameter = avatarRadius * 2;
    final cacheSize = (diameter * MediaQuery.devicePixelRatioOf(context))
        .round();

    return ClipOval(
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: Image.file(
          file,
          fit: BoxFit.cover,
          cacheWidth: cacheSize,
          errorBuilder: (context, error, stackTrace) => _placeholder(context),
        ),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    if (expand) {
      return ColoredBox(
        color: colorScheme.primaryContainer,
        child: Center(
          child: Icon(
            Icons.person_outline,
            color: colorScheme.onPrimaryContainer,
            size: 48,
          ),
        ),
      );
    }
    final isSpacious = context.appDensity == AppDensity.spacious;
    final avatarRadius = isSpacious ? 28.0 : 20.0;
    return CircleAvatar(
      radius: avatarRadius,
      backgroundColor: colorScheme.primaryContainer,
      child: Icon(
        Icons.person_outline,
        color: colorScheme.onPrimaryContainer,
        size: isSpacious ? 28 : 20,
      ),
    );
  }
}

/// Preview of SearchPage UI.
@PagePreview(name: 'SearchPage Preview')
Widget searchPagePreview() {
  return Scaffold(
    appBar: AppBar(
      title: TextField(
        decoration: InputDecoration(
          hintText: 'Search songs, artists, albums...',
          border: InputBorder.none,
          prefixIcon: const Icon(Icons.search),
        ),
      ),
    ),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            children: const [
              FilterChip(label: Text('All'), selected: true, onSelected: null),
              FilterChip(
                label: Text('Tracks'),
                selected: false,
                onSelected: null,
              ),
              FilterChip(
                label: Text('Artists'),
                selected: false,
                onSelected: null,
              ),
              FilterChip(
                label: Text('Albums'),
                selected: false,
                onSelected: null,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const ListTile(
            leading: CircleAvatar(child: Icon(Icons.music_note)),
            title: Text('Sample Search Result'),
            subtitle: Text('Artist • Album'),
          ),
        ],
      ),
    ),
  );
}
