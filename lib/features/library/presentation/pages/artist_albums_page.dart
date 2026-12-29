// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:ember_audio/core/presentation/haptic_long_press.dart';
import 'package:ember_audio/core/presentation/track_offload_helper.dart';
import 'package:ember_audio/core/presentation/widgets/alphabet_scroll_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/core/presentation/widgets/artwork_pie.dart';
import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
import 'package:ember_audio/core/presentation/widgets/crop_position_dialog.dart';
import 'package:ember_audio/core/utils/locale_collator.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/pages/album_tracks_page.dart';
import 'package:ember_audio/features/library/presentation/widgets/multi_select_app_bar.dart';
import 'package:ember_audio/features/library/presentation/widgets/slidable_tile.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_visibility_service.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/widgets/playlist_select_sheet.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:rxdart/rxdart.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/database/app_database.dart'
    hide Track, DownloadJob;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:collection/collection.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:uuid/uuid.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

/// Lists albums for a single artist.
class ArtistAlbumsPage extends StatefulWidget {
  /// Creates the albums page.
  const ArtistAlbumsPage({
    super.key,
    required this.artistLabel,
    this.artistId,
    this.downloadedOnly = false,
  });

  /// Display name of the artist (may be localized "Unknown artist").
  final String artistLabel;

  /// Optional canonical artist identifier.
  final String? artistId;

  /// Whether to hide tracks that are not downloaded locally.
  final bool downloadedOnly;

  @override
  State<ArtistAlbumsPage> createState() => _ArtistAlbumsPageState();
}

class _ArtistAlbumsData {
  const _ArtistAlbumsData({
    required this.tracks,
    required this.albums,
    required this.appearsOn,
    required this.generation,
  });

  final List<Track> tracks;
  final List<AlbumOverview> albums;
  final List<AlbumOverview> appearsOn;
  final int generation;
}

sealed class _ArtistAlbumListItem {}

class _ArtistAlbumSectionHeaderItem extends _ArtistAlbumListItem {
  _ArtistAlbumSectionHeaderItem(this.title);
  final String title;
}

class _ArtistAlbumEntryItem extends _ArtistAlbumListItem {
  _ArtistAlbumEntryItem(this.album, {required this.isAppearsOn});
  final AlbumOverview album;
  final bool isAppearsOn;
}

class _ArtistAlbumCountItem extends _ArtistAlbumListItem {
  _ArtistAlbumCountItem(this.count);
  final int count;
}

class _ArtistAlbumsPageState extends State<ArtistAlbumsPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSelectionMode = false;
  final Set<String> _selectedAlbums = {};
  List<AlbumOverview> _lastFilteredAlbums = const [];
  List<Track> _selectedAlbumTracks = const [];
  bool _selectedTracksReady = false;
  int _selectionQueryId = 0;
  String _albumQuery = '';
  bool _showFilters = false;
  late bool _downloadedOnly;
  int _streamGeneration = 0;

  final GlobalKey _artistHeaderKey = GlobalKey();
  final GlobalKey _artistFilterKey = GlobalKey();

  late Stream<_ArtistAlbumsData> _dataStream;

  File? _artistImageFile;

  @override
  void initState() {
    super.initState();
    _downloadedOnly = widget.downloadedOnly;
    _initStreams();
    _loadArtistImage();
  }

  void _initStreams() {
    final generation = ++_streamGeneration;
    final targetArtist = widget.artistId ?? widget.artistLabel;
    final repo = getIt<LibraryRepository>();
    final downloadedOnly = _downloadedOnly;
    // Seed tracks and appearsOn with empty lists so the page renders immediately
    // as soon as the artist's primary albums emit instead of waiting on all three queries.
    final tracksStream = downloadedOnly
        ? repo
              .watchTracksForArtist(targetArtist)
              .map((tracks) => tracks.where((t) => !t.isRemote).toList())
        : repo.watchTracksForArtist(targetArtist);
    final albumsStream = downloadedOnly
        ? repo.watchAlbumOverviewsForArtist(targetArtist, downloadedOnly: true)
        : repo.watchAlbumOverviewsForArtist(targetArtist);
    final appearsOnStream = downloadedOnly
        ? repo.watchAppearsOnAlbumOverviewsForArtist(
            targetArtist,
            downloadedOnly: true,
          )
        : repo.watchAppearsOnAlbumOverviewsForArtist(targetArtist);
    _dataStream = Rx.combineLatest3(
      tracksStream.startWith(const []),
      albumsStream,
      appearsOnStream.startWith(const []),
      (tracks, albums, appearsOn) => _ArtistAlbumsData(
        tracks: tracks,
        albums: albums,
        appearsOn: appearsOn,
        generation: generation,
      ),
    );
  }

  Future<void> _loadArtistImage() async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final safeName = AppPathResolver.safeArtistName(widget.artistLabel);
      final file = File(p.join(docs.path, 'artists', '$safeName.jpg'));

      File? primaryDbFile;
      if (getIt.isRegistered<AppDatabase>()) {
        final db = getIt<AppDatabase>();
        final targetArtist = widget.artistId ?? widget.artistLabel;
        final artistRows =
            await (db.select(db.artists)..where(
                  (a) => targetArtist.isNotEmpty
                      ? (a.name.equals(widget.artistLabel) |
                            a.id.equals(targetArtist))
                      : a.name.equals(widget.artistLabel),
                ))
                .get();

        if (artistRows.isNotEmpty) {
          final artistId = artistRows.first.id;
          final artRows = await (db
              .customSelect(
                '''
            SELECT aw.large_path, aw.medium_path, aw.source_path
            FROM artist_artworks aa
            JOIN artworks aw ON aw.id = aa.artwork_id
            LEFT JOIN album_artworks ala ON ala.artwork_id = aw.id
            LEFT JOIN track_artworks ta ON ta.artwork_id = aw.id
            WHERE aa.artist_id = ?
            ORDER BY (CASE WHEN ala.album_id IS NULL AND ta.track_id IS NULL THEN 0 ELSE 1 END) ASC, aa."primary" DESC, aw.created_at_ms DESC
            LIMIT 1
            ''',
                variables: [Variable.withString(artistId)],
                readsFrom: {db.artistArtworks, db.artworks},
              )
              .get());

          if (artRows.isNotEmpty) {
            final r = artRows.first;
            final pth =
                r.readNullable<String>('large_path') ??
                r.readNullable<String>('medium_path') ??
                r.readNullable<String>('source_path');
            if (pth != null &&
                File(pth).existsSync() &&
                File(pth).lengthSync() > 0) {
              primaryDbFile = File(pth);
            }
          }
        }
      }

      if (mounted) {
        setState(() {
          _artistImageFile =
              (file.existsSync() && file.lengthSync() > 0 ? file : null) ??
              primaryDbFile;
        });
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
    final renderBox = _artistHeaderKey.currentContext?.findRenderObject();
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

  Widget _buildAppBarTitle(BuildContext context, List<AlbumOverview> albums) {
    return AnimatedBuilder(
      animation: _scrollController,
      builder: (context, _) {
        final curveVal = _getScrollProgress();
        if (curveVal <= 0.0) {
          return const SizedBox.shrink();
        }

        final albumArtworkPaths = albums
            .map((a) => a.artworkPath)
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
                if (_scrollController.hasClients &&
                    _scrollController.positions.length == 1) {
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
                    child: isTile
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: _artistImageFile != null
                                ? Image.file(
                                    _artistImageFile!,
                                    width: 32,
                                    height: 32,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            ArtworkPie(
                                              artworkPaths: albumArtworkPaths,
                                              size: 32,
                                              borderRadius: 6,
                                              fallbackIcon:
                                                  Icons.person_outline,
                                            ),
                                  )
                                : ArtworkPie(
                                    artworkPaths: albumArtworkPaths,
                                    size: 32,
                                    borderRadius: 6,
                                    fallbackIcon: Icons.person_outline,
                                  ),
                          )
                        : (_artistImageFile != null
                              ? CircleAvatar(
                                  radius: 16,
                                  backgroundImage: FileImage(_artistImageFile!),
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.tertiaryContainer,
                                )
                              : ArtworkPie(
                                  artworkPaths: albumArtworkPaths,
                                  size: 32,
                                  isCircle: true,
                                  fallbackIcon: Icons.person_outline,
                                )),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      widget.artistLabel,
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
    List<AlbumOverview> albums,
    List<Track> artistTracks,
    String targetArtist,
    AppLocalizations l10n,
  ) {
    final isPlaying = context.select<PlayerBloc, bool>(
      (b) => b.state.isPlaying,
    );
    final isArtistPlaying = context.select<PlayerBloc, bool>(
      (b) => b.state.activeArtistKey == targetArtist,
    );
    final shuffleEnabled = context.select<PlayerBloc, bool>(
      (b) => b.state.shuffleEnabled,
    );

    return [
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
                        tooltip: (isPlaying && isArtistPlaying)
                            ? l10n.pause
                            : l10n.play,
                        icon: Icon(
                          (isPlaying && isArtistPlaying)
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_filled,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        onPressed: albums.isEmpty || artistTracks.isEmpty
                            ? null
                            : () {
                                if (isArtistPlaying) {
                                  context.read<PlayerBloc>().add(
                                    const PlayerPlayPauseToggled(),
                                  );
                                  return;
                                }
                                final isShuffle = context
                                    .read<PlayerBloc>()
                                    .state
                                    .shuffleEnabled;
                                if (isShuffle) {
                                  final shuffled = List<Track>.from(
                                    artistTracks,
                                  )..shuffle();
                                  context.read<PlayerBloc>().add(
                                    PlayerPlayTracks(
                                      shuffled,
                                      activeArtistKey: targetArtist,
                                    ),
                                  );
                                } else {
                                  context.read<PlayerBloc>().add(
                                    PlayerPlayTracks(
                                      artistTracks,
                                      startIndex: 0,
                                      activeArtistKey: targetArtist,
                                    ),
                                  );
                                }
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
      AppShowcase(
        showcaseKey: _artistFilterKey,
        title: l10n.toggleFilter,
        description: l10n.showcaseArtistAlbumsFilterDesc,
        child: IconButton(
          tooltip: l10n.toggleFilter,
          onPressed: () {
            setState(() {
              _showFilters = !_showFilters;
            });
          },
          icon: Icon(
            _showFilters ? Icons.filter_alt_off : Icons.filter_alt,
            color: !_showFilters && (_albumQuery.isNotEmpty || _downloadedOnly)
                ? Theme.of(context).colorScheme.primary
                : null,
          ),
        ),
      ),
      PopupMenuButton<String>(
        key: const Key('artist_page_overflow_menu'),
        icon: const Icon(Icons.more_vert),
        tooltip: l10n.options,
        onSelected: (value) async {
          if (value == 'toggle_mixtape_visibility') {
            final nowHidden = await MixtapeVisibilityService.shared
                .toggleArtistHidden(widget.artistLabel);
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
          }
        },
        itemBuilder: (context) {
          final isHidden = MixtapeVisibilityService.shared.isArtistHidden(
            widget.artistLabel,
          );
          return [
            PopupMenuItem<String>(
              key: const Key('artist_page_menu_mixtape_visibility'),
              value: 'toggle_mixtape_visibility',
              child: Row(
                children: [
                  Icon(
                    isHidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isHidden
                          ? l10n.unhideFromMixtapeSearch
                          : l10n.hideFromMixtapeSearch,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ];
        },
      ),
    ];
  }

  @override
  void didUpdateWidget(covariant ArtistAlbumsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.artistId != widget.artistId ||
        oldWidget.artistLabel != widget.artistLabel ||
        oldWidget.downloadedOnly != widget.downloadedOnly) {
      setState(() {
        if (oldWidget.downloadedOnly != widget.downloadedOnly) {
          _downloadedOnly = widget.downloadedOnly;
        }
        _initStreams();
        _loadArtistImage();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _exitSelectionMode() {
    _selectionQueryId++;
    setState(() {
      _isSelectionMode = false;
      _selectedAlbums.clear();
      _selectedAlbumTracks = const [];
      _selectedTracksReady = false;
    });
  }

  String _albumSelectionKey(AlbumOverview album) {
    final id = album.id.trim();
    return (id.isNotEmpty && id != 'unknown') ? id : album.title;
  }

  String _formatAlbumSubtitle(
    AlbumOverview album,
    AppLocalizations l10n, {
    required bool isAppearsOn,
  }) {
    final parts = <String>[];
    if (isAppearsOn && album.artistName.isNotEmpty) {
      parts.add(album.artistName);
    }
    if (album.year != null) {
      parts.add('${album.year}');
    }
    parts.add(l10n.songCount(album.trackCount));
    return parts.join(' • ');
  }

  void _toggleSelection(String albumKey) {
    setState(() {
      _selectedTracksReady = false;
      if (_selectedAlbums.contains(albumKey)) {
        _selectedAlbums.remove(albumKey);
        if (_selectedAlbums.isEmpty) {
          _isSelectionMode = false;
          _selectedAlbumTracks = const [];
        }
      } else {
        _selectedAlbums.add(albumKey);
      }
    });
    _refreshSelectedAlbumTracks();
  }

  Future<void> _refreshSelectedAlbumTracks() async {
    final queryId = ++_selectionQueryId;
    if (_selectedAlbums.isEmpty) {
      if (mounted) {
        setState(() {
          _selectedAlbumTracks = const [];
          _selectedTracksReady = false;
        });
      }
      return;
    }
    try {
      final tracks = await _tracksForSelected(_lastFilteredAlbums);
      if (!mounted || queryId != _selectionQueryId) return;
      setState(() {
        _selectedAlbumTracks = tracks;
        _selectedTracksReady = true;
      });
    } catch (_) {}
  }

  List<Track> _applyDownloadedFilter(List<Track> tracks) {
    if (!_downloadedOnly) return tracks;
    return tracks.where((t) => !t.isRemote).toList();
  }

  Future<List<Track>> _tracksForSelected(List<AlbumOverview> allAlbums) async {
    final repo = getIt<LibraryRepository>();
    final allTracks = <Track>[];
    for (final albumKey in _selectedAlbums) {
      final overview = allAlbums.firstWhereOrNull(
        (a) => _albumSelectionKey(a) == albumKey,
      );
      final artist = overview?.artistName.isNotEmpty == true
          ? overview!.artistName
          : (widget.artistId ?? widget.artistLabel);
      final queryAlbum = overview != null
          ? _albumSelectionKey(overview)
          : albumKey;
      final res = await repo.getTracksForAlbum(artist, queryAlbum);
      res.fold(
        onFailure: (_) {},
        onSuccess: (tracks) => allTracks.addAll(_applyDownloadedFilter(tracks)),
      );
    }
    return allTracks;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final targetArtist = widget.artistId ?? widget.artistLabel;

    return PrimaryScrollController(
      controller: _scrollController,
      child: AppShowcaseWrapper(
        pageKey: AppShowcaseKeys.artistAlbums,
        showcaseKeys: [_artistHeaderKey, _artistFilterKey],
        builder: (showcaseContext) => StreamBuilder<_ArtistAlbumsData>(
          stream: _dataStream,
          builder: (context, snapshot) {
            if (!snapshot.hasData &&
                (snapshot.connectionState == ConnectionState.waiting)) {
              return Scaffold(
                appBar: AppBar(title: Text(widget.artistLabel)),
                body: const Center(child: CircularProgressIndicator()),
              );
            }

            final data = snapshot.data;
            final isFilterUpdating =
                data == null || data.generation != _streamGeneration;
            final artistTracks = data?.tracks ?? [];
            final albums = data?.albums ?? [];
            final appearsOn = data?.appearsOn ?? [];

            final hasActiveTrack = context.select<PlayerBloc, bool>(
              (b) => b.state.currentTrack != null,
            );
            final showArtwork = context.select<SettingsBloc, bool>(
              (b) => b.state.settings.showListArtwork,
            );
            final layoutMode = context.select<SettingsBloc, LayoutMode>(
              (b) => b.state.settings.layoutMode,
            );

            if (!_downloadedOnly &&
                !isFilterUpdating &&
                albums.isEmpty &&
                appearsOn.isEmpty) {
              return Scaffold(
                appBar: AppBar(title: Text(widget.artistLabel)),
                body: Center(child: Text(l10n.emptyLibrary)),
              );
            }

            final collator = LocaleCollator.of(context);

            bool matchesQuery(AlbumOverview albumOverview) {
              if (_albumQuery.isEmpty) return true;
              final query = _albumQuery.toLowerCase();
              final matchesAlbum = albumOverview.title.toLowerCase().contains(
                query,
              );
              final matchesArtist = albumOverview.artistName
                  .toLowerCase()
                  .contains(query);
              final matchesTrack = artistTracks.any((t) {
                final hasValidAlbumId =
                    albumOverview.id.isNotEmpty &&
                    albumOverview.id != 'unknown';
                final inAlbum = hasValidAlbumId
                    ? t.albumId == albumOverview.id
                    : t.album == albumOverview.title;
                return inAlbum && t.title.toLowerCase().contains(query);
              });
              return matchesAlbum || matchesArtist || matchesTrack;
            }

            int compareAlbums(AlbumOverview a, AlbumOverview b) {
              final titleCmp = collator.compareMedia(a.title, b.title);
              if (titleCmp != 0) return titleCmp;
              final yearCmp = (a.year ?? 9999).compareTo(b.year ?? 9999);
              if (yearCmp != 0) return yearCmp;
              final mbCmp = (a.musicBrainzId ?? '').compareTo(
                b.musicBrainzId ?? '',
              );
              if (mbCmp != 0) return mbCmp;
              return a.id.compareTo(b.id);
            }

            final filteredAlbums = albums.where(matchesQuery).toList()
              ..sort(compareAlbums);

            final filteredAppearsOn = appearsOn.where(matchesQuery).toList()
              ..sort(compareAlbums);

            final allFiltered = [...filteredAlbums, ...filteredAppearsOn];
            _lastFilteredAlbums = allFiltered;
            final allAlbums = [...albums, ...appearsOn];
            final hasBothSections =
                filteredAlbums.isNotEmpty && filteredAppearsOn.isNotEmpty;

            final isAllSelected =
                allFiltered.isNotEmpty &&
                _selectedAlbums.length == allFiltered.length;

            final appBar = _isSelectionMode
                ? MultiSelectAppBar(
                    selectedCount: _selectedAlbums.length,
                    onClose: _exitSelectionMode,
                    isAllSelected: isAllSelected,
                    onToggleSelectAll: () {
                      setState(() {
                        _selectedTracksReady = false;
                        if (isAllSelected) {
                          _selectedAlbums.clear();
                          _isSelectionMode = false;
                          _selectedAlbumTracks = const [];
                        } else {
                          _selectedAlbums.addAll(
                            allFiltered.map(_albumSelectionKey),
                          );
                        }
                      });
                      _refreshSelectedAlbumTracks();
                    },
                    actions: [
                      PopupMenuButton<String>(
                        key: const Key('artist_albums_multi_select_menu'),
                        icon: const Icon(Icons.more_vert),
                        onSelected: (value) async {
                          if (value == 'favorite') {
                            final selectedValidAlbums = allFiltered
                                .where(
                                  (a) =>
                                      _selectedAlbums.contains(
                                        _albumSelectionKey(a),
                                      ) &&
                                      a.id.isNotEmpty &&
                                      a.id != 'unknown',
                                )
                                .toList(growable: false);
                            if (selectedValidAlbums.isEmpty) return;
                            HapticFeedback.lightImpact();
                            final libraryBloc = context.read<LibraryBloc>();
                            final isAllFavorite = selectedValidAlbums.every(
                              (a) => a.isFavorite,
                            );
                            final toToggle = isAllFavorite
                                ? selectedValidAlbums
                                : selectedValidAlbums
                                      .where((a) => !a.isFavorite)
                                      .toList(growable: false);
                            for (final album in toToggle) {
                              libraryBloc.add(
                                LibraryAlbumFavoriteToggled(album.id),
                              );
                            }
                            _exitSelectionMode();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isAllFavorite
                                        ? l10n.removedFromFavorites
                                        : l10n.addedToFavorites,
                                  ),
                                ),
                              );
                            }
                          } else if (value == 'download') {
                            final tracks = _selectedTracksReady
                                ? _selectedAlbumTracks
                                : await _tracksForSelected(allFiltered);
                            if (!context.mounted) return;
                            RemoteBloc? remoteBloc;
                            try {
                              remoteBloc = context.read<RemoteBloc>();
                            } catch (_) {}
                            if (remoteBloc == null) {
                              _exitSelectionMode();
                              return;
                            }
                            final remoteJobs = remoteBloc.state.jobs;
                            int count = 0;
                            for (final track in tracks) {
                              final details = track.remoteDetails;
                              if (details != null) {
                                final isAlreadyActiveOrDone = remoteJobs.any(
                                  (j) =>
                                      j.serverId == details.$1 &&
                                      j.remotePath == details.$2 &&
                                      (j.status == DownloadStatus.queued ||
                                          j.status == DownloadStatus.running ||
                                          j.status == DownloadStatus.completed),
                                );
                                if (isAlreadyActiveOrDone) continue;
                                remoteBloc.add(
                                  RemoteEnqueueDownloadRequested(
                                    serverId: details.$1,
                                    remotePath: details.$2,
                                    displayName: track.title,
                                  ),
                                );
                                count++;
                              }
                            }
                            _exitSelectionMode();
                            if (mounted && count > 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.enqueuedFilesCount(count)),
                                ),
                              );
                            }
                          } else if (value == 'offload') {
                            final tracks = _selectedTracksReady
                                ? _selectedAlbumTracks
                                : await _tracksForSelected(allFiltered);
                            if (!context.mounted) return;
                            List<DownloadJob> remoteJobs = const [];
                            try {
                              remoteJobs = context
                                  .read<RemoteBloc>()
                                  .state
                                  .jobs;
                            } catch (_) {}
                            final offloadIds = tracks
                                .where(
                                  (t) => canOffloadTrack(
                                    path: t.path,
                                    remotePath: t.remotePath,
                                    isPodcast: t.isPodcast,
                                    jobs: remoteJobs,
                                  ),
                                )
                                .map((t) => t.id)
                                .toList();
                            _exitSelectionMode();
                            if (offloadIds.isNotEmpty) {
                              await offloadTracksWithFeedback(
                                context,
                                trackIds: offloadIds,
                              );
                            }
                          } else if (value == 'queue') {
                            final tracks = await _tracksForSelected(
                              allFiltered,
                            );
                            if (context.mounted) {
                              context.read<PlayerBloc>().add(
                                PlayerPlayNext(tracks),
                              );
                              _exitSelectionMode();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    l10n.queuedTracks(tracks.length),
                                  ),
                                ),
                              );
                            }
                          } else if (value == 'playlist') {
                            final tracks = await _tracksForSelected(
                              allFiltered,
                            );
                            if (context.mounted) {
                              PlaylistSelectSheet.show(
                                context,
                                tracks.map((t) => t.id).toList(),
                              );
                              _exitSelectionMode();
                            }
                          } else if (value == 'toggle_mixtape_visibility') {
                            final selectedEntries = allFiltered
                                .where(
                                  (a) => _selectedAlbums.contains(
                                    _albumSelectionKey(a),
                                  ),
                                )
                                .map(
                                  (a) => (
                                    artist: a.artistName.isNotEmpty
                                        ? a.artistName
                                        : widget.artistLabel,
                                    album: a.title,
                                  ),
                                )
                                .toList(growable: false);
                            final allHidden =
                                selectedEntries.isNotEmpty &&
                                selectedEntries.every(
                                  (e) => MixtapeVisibilityService.shared
                                      .isAlbumHidden(
                                        artist: e.artist,
                                        album: e.album,
                                      ),
                                );
                            final nextHidden = !allHidden;
                            await MixtapeVisibilityService.shared
                                .setAlbumsHidden(
                                  selectedEntries,
                                  hidden: nextHidden,
                                );
                            _exitSelectionMode();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    nextHidden
                                        ? l10n.hiddenFromMixtapeSearch
                                        : l10n.unhiddenFromMixtapeSearch,
                                  ),
                                ),
                              );
                            }
                          } else if (value == 'delete') {
                            // Show the confirmation dialog immediately to avoid
                            // the perceived delay caused by awaiting the DB fetch
                            // (one query per selected album) before the dialog appears.
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                title: Text(l10n.deleteTracks),
                                content: Text(l10n.confirmDelete),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(dialogContext).pop(false),
                                    child: Text(l10n.cancel),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.of(dialogContext).pop(true),
                                    child: Text(l10n.delete),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed != true || !context.mounted) return;
                            final tracks = await _tracksForSelected(
                              allFiltered,
                            );
                            if (!context.mounted || tracks.isEmpty) {
                              _exitSelectionMode();
                              return;
                            }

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
                              LibraryTracksDeleted(
                                tracks.map((t) => t.id).toList(),
                                completer: completer,
                              ),
                            );
                            await completer.future;

                            if (context.mounted) {
                              Navigator.of(context, rootNavigator: true).pop();
                              _exitSelectionMode();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    l10n.deletedTracksFromDisk(tracks.length),
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        itemBuilder: (context) {
                          final selectedAlbumIds = allFiltered
                              .where(
                                (a) => _selectedAlbums.contains(
                                  _albumSelectionKey(a),
                                ),
                              )
                              .map((a) => a.id)
                              .where((id) => id.isNotEmpty && id != 'unknown')
                              .toSet();
                          final selectedUnknownAlbumTitles = allFiltered
                              .where(
                                (a) =>
                                    _selectedAlbums.contains(
                                      _albumSelectionKey(a),
                                    ) &&
                                    (a.id.isEmpty || a.id == 'unknown'),
                              )
                              .map((a) => a.title)
                              .toSet();
                          final selectedTracks = _selectedTracksReady
                              ? _selectedAlbumTracks
                              : artistTracks
                                    .where(
                                      (t) =>
                                          (t.albumId != null &&
                                              selectedAlbumIds.contains(
                                                t.albumId,
                                              )) ||
                                          selectedUnknownAlbumTitles.contains(
                                            t.album,
                                          ),
                                    )
                                    .toList();
                          final hasRemoteTracks = selectedTracks.any(
                            (t) => t.remoteDetails != null,
                          );
                          List<DownloadJob> remoteJobs = const [];
                          try {
                            remoteJobs = context.read<RemoteBloc>().state.jobs;
                          } catch (_) {}
                          final hasOffloadableTracks = selectedTracks.any(
                            (t) => canOffloadTrack(
                              path: t.path,
                              remotePath: t.remotePath,
                              isPodcast: t.isPodcast,
                              jobs: remoteJobs,
                            ),
                          );
                          final selectedValidAlbums = allFiltered
                              .where(
                                (a) =>
                                    _selectedAlbums.contains(
                                      _albumSelectionKey(a),
                                    ) &&
                                    a.id.isNotEmpty &&
                                    a.id != 'unknown',
                              )
                              .toList(growable: false);
                          final isAllFavorite =
                              selectedValidAlbums.isNotEmpty &&
                              selectedValidAlbums.every((a) => a.isFavorite);
                          final selectedAlbumEntries = allFiltered
                              .where(
                                (a) => _selectedAlbums.contains(
                                  _albumSelectionKey(a),
                                ),
                              )
                              .map(
                                (a) => (
                                  artist: a.artistName.isNotEmpty
                                      ? a.artistName
                                      : widget.artistLabel,
                                  album: a.title,
                                ),
                              )
                              .toList(growable: false);
                          final isAllHiddenFromMixtape =
                              selectedAlbumEntries.isNotEmpty &&
                              selectedAlbumEntries.every(
                                (e) => MixtapeVisibilityService.shared
                                    .isAlbumHidden(
                                      artist: e.artist,
                                      album: e.album,
                                    ),
                              );
                          return [
                            if (selectedValidAlbums.isNotEmpty)
                              PopupMenuItem<String>(
                                key: const Key('artist_albums_menu_favorite'),
                                value: 'favorite',
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                      isAllFavorite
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
                                        isAllFavorite
                                            ? l10n.removeFromFavorites
                                            : l10n.addToFavorites,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (hasRemoteTracks)
                              PopupMenuItem(
                                value: 'download',
                                child: Row(
                                  children: [
                                    const Icon(Icons.cloud_download),
                                    const SizedBox(width: 12),
                                    Text(l10n.download),
                                  ],
                                ),
                              ),
                            if (hasOffloadableTracks)
                              PopupMenuItem(
                                value: 'offload',
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.file_download_off_outlined,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(l10n.offload),
                                  ],
                                ),
                              ),
                            PopupMenuItem(
                              value: 'queue',
                              child: Row(
                                children: [
                                  const Icon(Icons.queue_music),
                                  const SizedBox(width: 12),
                                  Text(l10n.queue),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'playlist',
                              child: Row(
                                children: [
                                  const Icon(Icons.playlist_add),
                                  const SizedBox(width: 12),
                                  Text(l10n.addToPlaylist),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'toggle_mixtape_visibility',
                              child: Row(
                                children: [
                                  Icon(
                                    isAllHiddenFromMixtape
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      isAllHiddenFromMixtape
                                          ? l10n.unhideFromMixtapeSearch
                                          : l10n.hideFromMixtapeSearch,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    l10n.delete,
                                    style: const TextStyle(color: Colors.red),
                                  ),
                                ],
                              ),
                            ),
                          ];
                        },
                      ),
                    ],
                  )
                : AppBar(
                    title: _buildAppBarTitle(context, allAlbums),
                    actions: _buildAppBarActions(
                      context,
                      allAlbums,
                      artistTracks,
                      targetArtist,
                      l10n,
                    ),
                  );

            final listItems = <_ArtistAlbumListItem>[];
            if (filteredAlbums.isNotEmpty) {
              if (hasBothSections) {
                listItems.add(_ArtistAlbumSectionHeaderItem(l10n.albums));
              }
              for (final album in filteredAlbums) {
                listItems.add(_ArtistAlbumEntryItem(album, isAppearsOn: false));
              }
            }
            if (filteredAppearsOn.isNotEmpty) {
              listItems.add(_ArtistAlbumSectionHeaderItem(l10n.appearsOn));
              for (final album in filteredAppearsOn) {
                listItems.add(_ArtistAlbumEntryItem(album, isAppearsOn: true));
              }
            }
            listItems.add(_ArtistAlbumCountItem(allFiltered.length));

            final filterWidget = _showFilters
                ? Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _searchController,
                          onChanged: (val) => setState(() => _albumQuery = val),
                          decoration: InputDecoration(
                            hintText: l10n.search,
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _albumQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    tooltip: l10n.clear,
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {
                                        _albumQuery = '';
                                      });
                                    },
                                  )
                                : null,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8.0,
                          runSpacing: 4.0,
                          children: [
                            FilterChip(
                              key: const Key(
                                'artist_albums_downloaded_filter_chip',
                              ),
                              avatar: _downloadedOnly
                                  ? null
                                  : const Icon(
                                      Icons.download_for_offline_outlined,
                                      size: 18,
                                    ),
                              label: Text(l10n.downloaded),
                              selected: _downloadedOnly,
                              onSelected: (selected) {
                                if (_isSelectionMode) {
                                  _exitSelectionMode();
                                }
                                setState(() {
                                  _downloadedOnly = selected;
                                  _initStreams();
                                });
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink();

            final headerWidget = Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppShowcase(
                  showcaseKey: _artistHeaderKey,
                  title: widget.artistLabel,
                  description: l10n.showcaseArtistHeaderDesc,
                  child: _ArtistHeader(
                    artist: widget.artistLabel,
                    artistKey: targetArtist,
                    albums: allAlbums,
                    artistTracks: artistTracks,
                    onImageChanged: (file) {
                      if (_artistImageFile != file) {
                        setState(() => _artistImageFile = file);
                      }
                    },
                  ),
                ),
                if (_showFilters) filterWidget,
                const Divider(height: 1),
              ],
            );

            return Scaffold(
              appBar: appBar,
              body: allFiltered.isEmpty
                  ? ListView(
                      controller: _scrollController,
                      padding: EdgeInsets.only(
                        bottom: context.bottomBarSpacing(
                          hasActiveTrack: hasActiveTrack,
                        ),
                      ),
                      children: [
                        headerWidget,
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: isFilterUpdating
                                ? const CircularProgressIndicator()
                                : Text(l10n.noAlbumsMatchFilter),
                          ),
                        ),
                      ],
                    )
                  : layoutMode == LayoutMode.tile
                  ? _buildAlbumTileGrid(
                      context: context,
                      l10n: l10n,
                      filteredAlbums: filteredAlbums,
                      filteredAppearsOn: filteredAppearsOn,
                      hasActiveTrack: hasActiveTrack,
                      headerWidget: headerWidget,
                    )
                  : AlphabetScrollWrapper<AlbumOverview>(
                      items: allFiltered,
                      getItemName: (album) => album.title,
                      scrollController: _scrollController,
                      itemHeight: 72.0,
                      separatorHeight: 1.0,
                      headerHeight: 250.0 + (_showFilters ? 80.0 : 0.0),
                      bottomPadding: context.bottomBarSpacing(
                        hasActiveTrack: hasActiveTrack,
                      ),
                      enabled: !hasBothSections,
                      child: ListView.separated(
                        controller: _scrollController,
                        padding: EdgeInsets.only(
                          bottom: context.bottomBarSpacing(
                            hasActiveTrack: hasActiveTrack,
                          ),
                        ),
                        itemCount: listItems.length + 1,
                        separatorBuilder: (context, index) {
                          if (index == 0) return const SizedBox.shrink();
                          final current = listItems[index - 1];
                          final next = index < listItems.length
                              ? listItems[index]
                              : null;
                          if (current is _ArtistAlbumSectionHeaderItem ||
                              next is _ArtistAlbumSectionHeaderItem ||
                              current is _ArtistAlbumCountItem) {
                            return const SizedBox.shrink();
                          }
                          return const Divider(height: 1);
                        },
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return headerWidget;
                          }
                          final item = listItems[index - 1];
                          switch (item) {
                            case _ArtistAlbumSectionHeaderItem(:final title):
                              return Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  16,
                                  16,
                                  8,
                                ).scaled(context),
                                child: Text(
                                  title,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                      ),
                                ),
                              );
                            case _ArtistAlbumCountItem(:final count):
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 24,
                                ).scaled(context),
                                child: Center(
                                  child: Text(
                                    l10n.albumCount(count),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                ),
                              );
                            case _ArtistAlbumEntryItem(
                              :final album,
                              :final isAppearsOn,
                            ):
                              final albumOverview = album;
                              final albumTitle = albumOverview.title;
                              final albumKey = _albumSelectionKey(
                                albumOverview,
                              );

                              final artworkPaths =
                                  albumOverview.artworkPath != null
                                  ? [albumOverview.artworkPath!]
                                  : <String>[];

                              final isSelected = _selectedAlbums.contains(
                                albumKey,
                              );
                              final subtitle = _formatAlbumSubtitle(
                                albumOverview,
                                l10n,
                                isAppearsOn: isAppearsOn,
                              );

                              final listTile = ListTile(
                                // Avoid Flutter's iOS long-press SystemSound click, which ducks music.
                                enableFeedback: false,
                                leading: _isSelectionMode
                                    ? Checkbox(
                                        value: isSelected,
                                        onChanged: (_) =>
                                            _toggleSelection(albumKey),
                                      )
                                    : (showArtwork
                                          ? AlbumPieArt(
                                              artworkPaths: artworkPaths,
                                            )
                                          : null),
                                title: Text(albumTitle),
                                subtitle: Text(subtitle),
                                trailing: _isSelectionMode
                                    ? null
                                    : const Icon(Icons.chevron_right),
                                onTap: _isSelectionMode
                                    ? () => _toggleSelection(albumKey)
                                    : () => _openAlbum(context, albumOverview),
                                onLongPress: hapticLongPress(() {
                                  setState(() {
                                    _isSelectionMode = true;
                                    _toggleSelection(albumKey);
                                  });
                                }),
                              );

                              if (_isSelectionMode) {
                                return listTile;
                              }

                              final effectiveArtist =
                                  albumOverview.artistName.isNotEmpty
                                  ? albumOverview.artistName
                                  : widget.artistLabel;

                              return SlidableTile(
                                onPlayNext: () async {
                                  final res = await getIt<LibraryRepository>()
                                      .getTracksForAlbum(
                                        effectiveArtist,
                                        albumKey,
                                      );
                                  res.fold(
                                    onFailure: (_) {},
                                    onSuccess: (tracks) {
                                      final filtered = _applyDownloadedFilter(
                                        tracks,
                                      );
                                      if (context.mounted &&
                                          filtered.isNotEmpty) {
                                        context.read<PlayerBloc>().add(
                                          PlayerPlayNext(filtered),
                                        );
                                      }
                                    },
                                  );
                                },
                                onTrash: () async {
                                  final res = await getIt<LibraryRepository>()
                                      .getTracksForAlbum(
                                        effectiveArtist,
                                        albumKey,
                                      );
                                  res.fold(
                                    onFailure: (_) {},
                                    onSuccess: (tracks) {
                                      final filtered = _applyDownloadedFilter(
                                        tracks,
                                      );
                                      if (context.mounted &&
                                          filtered.isNotEmpty) {
                                        final ids = filtered
                                            .map((t) => t.id)
                                            .toList();
                                        context.read<LibraryBloc>().add(
                                          LibraryTracksTrashed(ids),
                                        );
                                      }
                                    },
                                  );
                                },
                                onDelete: () async {
                                  final res = await getIt<LibraryRepository>()
                                      .getTracksForAlbum(
                                        effectiveArtist,
                                        albumKey,
                                      );
                                  res.fold(
                                    onFailure: (_) {},
                                    onSuccess: (tracks) {
                                      final filtered = _applyDownloadedFilter(
                                        tracks,
                                      );
                                      if (context.mounted &&
                                          filtered.isNotEmpty) {
                                        final ids = filtered
                                            .map((t) => t.id)
                                            .toList();
                                        context.read<LibraryBloc>().add(
                                          LibraryTracksDeleted(ids),
                                        );
                                      }
                                    },
                                  );
                                },
                                child: listTile,
                              );
                          }
                        },
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }

  void _openAlbum(BuildContext context, AlbumOverview albumOverview) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<LibraryBloc>()),
            BlocProvider.value(value: context.read<PlayerBloc>()),
            BlocProvider.value(value: context.read<PlaylistBloc>()),
          ],
          child: AlbumTracksPage(
            artistLabel: albumOverview.artistName.isNotEmpty
                ? albumOverview.artistName
                : widget.artistLabel,
            albumLabel: albumOverview.title,
            artistId: albumOverview.artistId ?? widget.artistId,
            albumId: albumOverview.id,
            year: albumOverview.year?.toString(),
            downloadedOnly: _downloadedOnly,
          ),
        ),
      ),
    );
  }

  Widget _buildAlbumTileGrid({
    required BuildContext context,
    required AppLocalizations l10n,
    required List<AlbumOverview> filteredAlbums,
    required List<AlbumOverview> filteredAppearsOn,
    required bool hasActiveTrack,
    required Widget headerWidget,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final metrics = MediaTileMetrics.of(context, constraints.maxWidth);
        final hasBothSections =
            filteredAlbums.isNotEmpty && filteredAppearsOn.isNotEmpty;
        final totalCount = filteredAlbums.length + filteredAppearsOn.length;
        final allItems = [...filteredAlbums, ...filteredAppearsOn];

        Widget buildTile(
          AlbumOverview albumOverview, {
          required bool isAppearsOn,
        }) {
          final albumTitle = albumOverview.title;
          final albumKey = _albumSelectionKey(albumOverview);
          final artworkPaths = albumOverview.artworkPath != null
              ? [albumOverview.artworkPath!]
              : <String>[];
          final isSelected = _selectedAlbums.contains(albumKey);
          final subtitle = _formatAlbumSubtitle(
            albumOverview,
            l10n,
            isAppearsOn: isAppearsOn,
          );

          return MediaTileCard(
            title: albumTitle,
            subtitle: subtitle,
            selected: isSelected,
            showSelection: _isSelectionMode,
            artwork: AlbumPieArt(artworkPaths: artworkPaths, expand: true),
            onTap: _isSelectionMode
                ? () => _toggleSelection(albumKey)
                : () => _openAlbum(context, albumOverview),
            onLongPress: () {
              setState(() {
                _isSelectionMode = true;
                _toggleSelection(albumKey);
              });
            },
          );
        }

        return AlphabetScrollWrapper<AlbumOverview>(
          items: allItems,
          getItemName: (album) => album.title,
          scrollController: _scrollController,
          itemHeight: metrics.rowExtentFor(constraints.maxWidth),
          crossAxisCount: metrics.crossAxisCount,
          enabled: !hasBothSections,
          headerHeight: 250.0 + (_showFilters ? 80.0 : 0.0),
          bottomPadding: context.bottomBarSpacing(
            hasActiveTrack: hasActiveTrack,
          ),
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(child: headerWidget),
              if (filteredAlbums.isNotEmpty) ...[
                if (hasBothSections)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        16,
                        16,
                        8,
                      ).scaled(context),
                      child: Text(
                        l10n.albums,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    metrics.padding,
                    hasBothSections ? 0 : metrics.padding,
                    metrics.padding,
                    hasBothSections ? 16 : 0,
                  ),
                  sliver: SliverGrid(
                    gridDelegate: metrics.gridDelegate,
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          buildTile(filteredAlbums[index], isAppearsOn: false),
                      childCount: filteredAlbums.length,
                    ),
                  ),
                ),
              ],
              if (filteredAppearsOn.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      16,
                      16,
                      8,
                    ).scaled(context),
                    child: Text(
                      l10n.appearsOn,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    metrics.padding,
                    0,
                    metrics.padding,
                    0,
                  ),
                  sliver: SliverGrid(
                    gridDelegate: metrics.gridDelegate,
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => buildTile(
                        filteredAppearsOn[index],
                        isAppearsOn: true,
                      ),
                      childCount: filteredAppearsOn.length,
                    ),
                  ),
                ),
              ],
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: 16,
                    bottom: context.bottomBarSpacing(
                      hasActiveTrack: hasActiveTrack,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      l10n.albumCount(totalCount),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class AlbumPieArt extends StatelessWidget {
  const AlbumPieArt({
    super.key,
    required this.artworkPaths,
    this.expand = false,
  });
  final List<String> artworkPaths;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    if (expand) {
      final density = context.appDensity;
      final upgraded = artworkPaths
          .map((p) => MediaTileMetrics.upgradePath(p, density) ?? p)
          .where((p) => p.trim().isNotEmpty)
          .toList();

      // Single cover: decode like library/track tiles (no ArtworkPie downsample).
      if (upgraded.length <= 1) {
        return TrackCoverArt(
          artworkPath: upgraded.isEmpty ? null : upgraded.first,
          fallbackIcon: Icons.album_outlined,
        );
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest.shortestSide;
          final dpr = MediaQuery.devicePixelRatioOf(context);
          return ArtworkPie(
            artworkPaths: upgraded,
            size: size.isFinite && size > 0 ? size : null,
            borderRadius: 0,
            fallbackIcon: Icons.album_outlined,
            cacheMultiplier: dpr,
          );
        },
      );
    }
    final isSpacious = context.appDensity == AppDensity.spacious;
    return ArtworkPie(
      artworkPaths: artworkPaths,
      size: isSpacious ? 56 : 40,
      isCircle: true,
      fallbackIcon: Icons.album_outlined,
    );
  }
}

class _ArtistHeader extends StatefulWidget {
  const _ArtistHeader({
    required this.artist,
    required this.artistKey,
    required this.albums,
    required this.artistTracks,
    this.onImageChanged,
  });
  final String artist;
  final String artistKey;
  final List<AlbumOverview> albums;
  final List<Track> artistTracks;
  final ValueChanged<File?>? onImageChanged;

  @override
  State<_ArtistHeader> createState() => _ArtistHeaderState();
}

class _ArtistHeaderState extends State<_ArtistHeader> {
  File? _imageFile;
  File? _bgFile;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(covariant _ArtistHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.artist != widget.artist) {
      _loadImage();
    }
  }

  Future<void> _loadImage() async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final safeName = AppPathResolver.safeArtistName(widget.artist);
      final file = File(p.join(docs.path, 'artists', '$safeName.jpg'));
      final bgFile = File(p.join(docs.path, 'artists', '${safeName}_bg.jpg'));

      final db = getIt<AppDatabase>();
      File? primaryDbFile;
      final artistRows =
          await (db.select(db.artists)..where(
                (a) => widget.artistKey.isNotEmpty
                    ? (a.name.equals(widget.artist) |
                          a.id.equals(widget.artistKey))
                    : a.name.equals(widget.artist),
              ))
              .get();

      if (artistRows.isNotEmpty) {
        final artistId = artistRows.first.id;
        final artRows = await (db
            .customSelect(
              '''
          SELECT aw.large_path, aw.medium_path, aw.source_path
          FROM artist_artworks aa
          JOIN artworks aw ON aw.id = aa.artwork_id
          LEFT JOIN album_artworks ala ON ala.artwork_id = aw.id
          LEFT JOIN track_artworks ta ON ta.artwork_id = aw.id
          WHERE aa.artist_id = ?
          ORDER BY (CASE WHEN ala.album_id IS NULL AND ta.track_id IS NULL THEN 0 ELSE 1 END) ASC, aa."primary" DESC, aw.created_at_ms DESC
          LIMIT 1
          ''',
              variables: [Variable.withString(artistId)],
              readsFrom: {db.artistArtworks, db.artworks},
            )
            .get());

        if (artRows.isNotEmpty) {
          final r = artRows.first;
          final pth =
              r.readNullable<String>('large_path') ??
              r.readNullable<String>('medium_path') ??
              r.readNullable<String>('source_path');
          if (pth != null &&
              File(pth).existsSync() &&
              File(pth).lengthSync() > 0) {
            primaryDbFile = File(pth);
          }
        }
      }

      final hasProfile =
          primaryDbFile != null || (file.existsSync() && file.lengthSync() > 0);
      final hasBg = bgFile.existsSync() && bgFile.lengthSync() > 0;

      if (file.existsSync() && !hasProfile) {
        try {
          file.deleteSync();
        } catch (_) {}
      }
      if (bgFile.existsSync() && !hasBg) {
        try {
          bgFile.deleteSync();
        } catch (_) {}
      }

      if (mounted) {
        setState(() {
          _imageFile =
              (file.existsSync() && file.lengthSync() > 0 ? file : null) ??
              primaryDbFile;
          _bgFile = hasBg ? bgFile : null;
        });
        widget.onImageChanged?.call(_imageFile);
      }
    } catch (_) {}
  }

  Future<void> _showEditModal(
    BuildContext context,
    ArtistMetadataData? metadata,
  ) async {
    final docs = await getApplicationDocumentsDirectory();
    final safeName = AppPathResolver.safeArtistName(widget.artist);
    final profilePath = p.join(docs.path, 'artists', '$safeName.jpg');
    final bgPath = p.join(docs.path, 'artists', '${safeName}_bg.jpg');

    final bioController = TextEditingController(text: metadata?.bio ?? '');

    final db = getIt<AppDatabase>();
    final artistRows =
        await (db.select(db.artists)..where(
              (a) => widget.artistKey.isNotEmpty
                  ? (a.name.equals(widget.artist) |
                        a.id.equals(widget.artistKey))
                  : a.name.equals(widget.artist),
            ))
            .get();

    final artistId = artistRows.isNotEmpty ? artistRows.first.id : null;
    final suggestedArtworks =
        <({String artworkId, String path, bool isPrimary})>[];

    if (artistId != null) {
      final artRows = await (db
          .customSelect(
            '''
        SELECT aw.id, aw.medium_path, aw.small_path, aw.large_path, aw.source_path, aa."primary"
        FROM artist_artworks aa
        JOIN artworks aw ON aw.id = aa.artwork_id
        LEFT JOIN album_artworks ala ON ala.artwork_id = aw.id
        LEFT JOIN track_artworks ta ON ta.artwork_id = aw.id
        WHERE aa.artist_id = ?
        ORDER BY (CASE WHEN ala.album_id IS NULL AND ta.track_id IS NULL THEN 0 ELSE 1 END) ASC, aa."primary" DESC, aw.created_at_ms DESC
        ''',
            variables: [Variable.withString(artistId)],
            readsFrom: {db.artistArtworks, db.artworks},
          )
          .get());

      final seenPaths = <String>{};
      for (final r in artRows) {
        final artId = r.read<String>('id');
        final isPrim = r.read<int>('primary') == 1;
        final pth =
            r.readNullable<String>('medium_path') ??
            r.readNullable<String>('small_path') ??
            r.readNullable<String>('large_path') ??
            r.readNullable<String>('source_path');
        if (pth != null &&
            File(pth).existsSync() &&
            File(pth).lengthSync() > 0 &&
            !seenPaths.contains(pth)) {
          seenPaths.add(pth);
          suggestedArtworks.add((
            artworkId: artId,
            path: pth,
            isPrimary: isPrim,
          ));
        }
      }
    }

    String? selectedArtworkId = suggestedArtworks
        .where((a) => a.isPrimary)
        .firstOrNull
        ?.artworkId;

    File? newProfileFile;
    File? newBgFile;
    bool removeProfile = false;
    bool removeBg = false;

    if (!context.mounted) return;

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        useRootNavigator: true,
        builder: (sheetContext) {
          return AnimatedPadding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
            ),
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            child: Material(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              clipBehavior: Clip.antiAlias,
              child: SafeArea(
                top: false,
                child: Container(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(sheetContext).size.height * 0.85,
                  ),
                  child: GestureDetector(
                    onTap: () => FocusScope.of(sheetContext).unfocus(),
                    behavior: HitTestBehavior.translucent,
                    child: StatefulBuilder(
                      builder: (context, setModalState) {
                        final l10n = AppLocalizations.of(context);
                        final chosenArtwork = selectedArtworkId != null
                            ? suggestedArtworks.firstWhereOrNull(
                                (a) => a.artworkId == selectedArtworkId,
                              )
                            : null;
                        final currentProfileFile =
                            newProfileFile ??
                            (chosenArtwork != null
                                ? File(chosenArtwork.path)
                                : (_imageFile != null && !removeProfile
                                      ? _imageFile
                                      : null));
                        final hasProfile =
                            currentProfileFile != null && !removeProfile;
                        final hasBg =
                            newBgFile != null || (_bgFile != null && !removeBg);

                        return SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.editArtistInfo,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: bioController,
                                decoration: InputDecoration(
                                  labelText: l10n.biography,
                                  border: const OutlineInputBorder(),
                                ),
                                maxLines: 4,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.profilePicture,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Semantics(
                                    button: hasProfile,
                                    label: l10n.cropPositionProfilePicture,
                                    child: Material(
                                      type: MaterialType.transparency,
                                      shape: const CircleBorder(),
                                      clipBehavior: Clip.antiAlias,
                                      child: InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: hasProfile
                                            ? () async {
                                                final cropped =
                                                    await CropPositionDialog.show(
                                                      context,
                                                      imageFile:
                                                          currentProfileFile,
                                                      shape: CropShape.circle,
                                                    );
                                                if (cropped != null) {
                                                  setModalState(() {
                                                    newProfileFile = cropped;
                                                    selectedArtworkId = null;
                                                    removeProfile = false;
                                                  });
                                                }
                                              }
                                            : null,
                                        child: Container(
                                          width: 60,
                                          height: 60,
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.grey,
                                            ),
                                            shape: BoxShape.circle,
                                            image: hasProfile
                                                ? DecorationImage(
                                                    image: FileImage(
                                                      currentProfileFile,
                                                    ),
                                                    fit: BoxFit.cover,
                                                  )
                                                : null,
                                          ),
                                          child: !hasProfile
                                              ? const Icon(Icons.person)
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  ElevatedButton(
                                    onPressed: () async {
                                      final result = await FilePicker.platform
                                          .pickFiles(type: FileType.image);
                                      if (result != null &&
                                          result.files.single.path != null) {
                                        if (!context.mounted) return;
                                        final picked = File(
                                          result.files.single.path!,
                                        );
                                        final cropped =
                                            await CropPositionDialog.show(
                                              context,
                                              imageFile: picked,
                                              shape: CropShape.circle,
                                            );
                                        setModalState(() {
                                          newProfileFile = cropped ?? picked;
                                          selectedArtworkId = null;
                                          removeProfile = false;
                                        });
                                      }
                                    },
                                    child: Text(
                                      hasProfile ? l10n.change : l10n.setCover,
                                    ),
                                  ),
                                  if (hasProfile) ...[
                                    const SizedBox(width: 8),
                                    TextButton(
                                      onPressed: () {
                                        setModalState(() {
                                          newProfileFile = null;
                                          selectedArtworkId = null;
                                          removeProfile = true;
                                        });
                                      },
                                      child: Text(
                                        l10n.remove,
                                        style: const TextStyle(
                                          color: Colors.red,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (suggestedArtworks.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Text(
                                  l10n.suggestedPhotos,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 56,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: suggestedArtworks.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(width: 8),
                                    itemBuilder: (context, index) {
                                      final item = suggestedArtworks[index];
                                      final isSelected =
                                          !removeProfile &&
                                          newProfileFile == null &&
                                          (selectedArtworkId ==
                                                  item.artworkId ||
                                              (selectedArtworkId == null &&
                                                  _imageFile?.path ==
                                                      item.path));

                                      return Semantics(
                                        button: true,
                                        selected: isSelected,
                                        label:
                                            '${l10n.suggestedPhotos} ${index + 1}',
                                        child: Material(
                                          type: MaterialType.transparency,
                                          shape: const CircleBorder(),
                                          clipBehavior: Clip.antiAlias,
                                          child: InkWell(
                                            customBorder: const CircleBorder(),
                                            onTap: () {
                                              setModalState(() {
                                                selectedArtworkId =
                                                    item.artworkId;
                                                newProfileFile = null;
                                                removeProfile = false;
                                              });
                                            },
                                            child: Stack(
                                              children: [
                                                Container(
                                                  width: 56,
                                                  height: 56,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                      color: isSelected
                                                          ? Theme.of(context)
                                                                .colorScheme
                                                                .primary
                                                          : Colors
                                                                .grey
                                                                .shade400,
                                                      width: isSelected ? 3 : 1,
                                                    ),
                                                    image: DecorationImage(
                                                      image: FileImage(
                                                        File(item.path),
                                                      ),
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                ),
                                                if (isSelected)
                                                  Positioned(
                                                    right: 0,
                                                    bottom: 0,
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            2,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: Theme.of(
                                                          context,
                                                        ).colorScheme.primary,
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: Icon(
                                                        Icons.check,
                                                        size: 12,
                                                        color: Theme.of(
                                                          context,
                                                        ).colorScheme.onPrimary,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              Text(
                                l10n.containerBgImage,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Semantics(
                                    button: hasBg,
                                    label: l10n.cropPositionContainerBackground,
                                    child: Material(
                                      type: MaterialType.transparency,
                                      borderRadius: BorderRadius.circular(8),
                                      clipBehavior: Clip.antiAlias,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(8),
                                        onTap: hasBg
                                            ? () async {
                                                final activeFile =
                                                    newBgFile ??
                                                    (_bgFile != null &&
                                                            !removeBg
                                                        ? _bgFile
                                                        : null);
                                                if (activeFile != null) {
                                                  final cropped =
                                                      await CropPositionDialog.show(
                                                        context,
                                                        imageFile: activeFile,
                                                        shape:
                                                            CropShape.rectangle,
                                                      );
                                                  if (cropped != null) {
                                                    setModalState(() {
                                                      newBgFile = cropped;
                                                      removeBg = false;
                                                    });
                                                  }
                                                }
                                              }
                                            : null,
                                        child: Container(
                                          width: 60,
                                          height: 60,
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.grey,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            image: newBgFile != null
                                                ? DecorationImage(
                                                    image: FileImage(
                                                      newBgFile!,
                                                    ),
                                                    fit: BoxFit.cover,
                                                  )
                                                : (_bgFile != null && !removeBg
                                                      ? DecorationImage(
                                                          image: FileImage(
                                                            _bgFile!,
                                                          ),
                                                          fit: BoxFit.cover,
                                                        )
                                                      : null),
                                          ),
                                          child: !hasBg
                                              ? const Icon(Icons.image)
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  ElevatedButton(
                                    onPressed: () async {
                                      final result = await FilePicker.platform
                                          .pickFiles(type: FileType.image);
                                      if (result != null &&
                                          result.files.single.path != null) {
                                        if (!context.mounted) return;
                                        final picked = File(
                                          result.files.single.path!,
                                        );
                                        final cropped =
                                            await CropPositionDialog.show(
                                              context,
                                              imageFile: picked,
                                              shape: CropShape.rectangle,
                                            );
                                        setModalState(() {
                                          newBgFile = cropped ?? picked;
                                          removeBg = false;
                                        });
                                      }
                                    },
                                    child: Text(
                                      hasBg ? l10n.change : l10n.setBackground,
                                    ),
                                  ),
                                  if (hasBg) ...[
                                    const SizedBox(width: 8),
                                    TextButton(
                                      onPressed: () {
                                        setModalState(() {
                                          newBgFile = null;
                                          removeBg = true;
                                        });
                                      },
                                      child: Text(
                                        l10n.remove,
                                        style: const TextStyle(
                                          color: Colors.red,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 24),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(sheetContext),
                                    child: Text(l10n.cancel),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton(
                                    onPressed: () async {
                                      // Apply changes
                                      final db = getIt<AppDatabase>();
                                      await db
                                          .into(db.artistMetadata)
                                          .insertOnConflictUpdate(
                                            ArtistMetadataCompanion(
                                              artistName: Value(widget.artist),
                                              bio: Value(
                                                bioController.text.trim(),
                                              ),
                                              linkUrl: Value(
                                                metadata?.linkUrl?.contains(
                                                          'last.fm',
                                                        ) ==
                                                        true
                                                    ? 'https://en.wikipedia.org/wiki/${Uri.encodeComponent(widget.artist.trim().replaceAll(' ', '_'))}'
                                                    : metadata?.linkUrl,
                                              ),
                                            ),
                                          );

                                      // Save profile image & primary artwork
                                      if (removeProfile) {
                                        final f = File(profilePath);
                                        if (f.existsSync()) {
                                          await FileImage(f).evict();
                                          await f.delete();
                                        }
                                        if (artistId != null) {
                                          await (db.update(
                                                db.artistArtworks,
                                              )..where(
                                                (t) =>
                                                    t.artistId.equals(artistId),
                                              ))
                                              .write(
                                                const ArtistArtworksCompanion(
                                                  primary: Value(false),
                                                ),
                                              );
                                        }
                                      } else if (newProfileFile != null) {
                                        final f = File(profilePath);
                                        if (f.existsSync()) {
                                          await FileImage(f).evict();
                                        }
                                        final dir = Directory(
                                          p.dirname(profilePath),
                                        );
                                        if (!dir.existsSync()) {
                                          await dir.create(recursive: true);
                                        }
                                        await newProfileFile!.copy(profilePath);
                                        await FileImage(f).evict();

                                        final thumbs =
                                            await ArtworkThumbnailService()
                                                .generateThumbnails(
                                                  profilePath,
                                                );
                                        final artworkId = const Uuid().v4();
                                        final nowMs = DateTime.now()
                                            .toUtc()
                                            .millisecondsSinceEpoch;
                                        await db
                                            .into(db.artworks)
                                            .insertOnConflictUpdate(
                                              ArtworksCompanion.insert(
                                                id: artworkId,
                                                sourcePath: profilePath,
                                                smallPath: Value(
                                                  thumbs?.smallPath,
                                                ),
                                                mediumPath: Value(
                                                  thumbs?.mediumPath,
                                                ),
                                                largePath: Value(
                                                  thumbs?.largePath,
                                                ),
                                                createdAtMs: nowMs,
                                              ),
                                            );
                                        if (artistId != null) {
                                          await db.setPrimaryArtistArtwork(
                                            artistId,
                                            artworkId,
                                          );
                                        }
                                      } else if (selectedArtworkId != null &&
                                          artistId != null) {
                                        await db.setPrimaryArtistArtwork(
                                          artistId,
                                          selectedArtworkId!,
                                        );
                                        final chosen = suggestedArtworks
                                            .where(
                                              (a) =>
                                                  a.artworkId ==
                                                  selectedArtworkId,
                                            )
                                            .firstOrNull;
                                        if (chosen != null &&
                                            File(chosen.path).existsSync()) {
                                          final f = File(profilePath);
                                          if (f.existsSync()) {
                                            await FileImage(f).evict();
                                          }
                                          final dir = Directory(
                                            p.dirname(profilePath),
                                          );
                                          if (!dir.existsSync()) {
                                            await dir.create(recursive: true);
                                          }
                                          await File(
                                            chosen.path,
                                          ).copy(profilePath);
                                          await FileImage(f).evict();
                                        }
                                      }

                                      // Save background image
                                      if (removeBg) {
                                        final f = File(bgPath);
                                        if (f.existsSync()) {
                                          await FileImage(f).evict();
                                          await f.delete();
                                        }
                                      } else if (newBgFile != null) {
                                        final f = File(bgPath);
                                        if (f.existsSync()) {
                                          await FileImage(f).evict();
                                        }
                                        final dir = Directory(
                                          p.dirname(bgPath),
                                        );
                                        if (!dir.existsSync()) {
                                          await dir.create(recursive: true);
                                        }
                                        await newBgFile!.copy(bgPath);
                                        await FileImage(f).evict();
                                      }

                                      await _loadImage();
                                      if (context.mounted) {
                                        Navigator.pop(sheetContext);
                                      }
                                    },
                                    child: Text(l10n.save),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    } finally {
      bioController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = getIt<AppDatabase>();
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<ArtistMetadataData?>(
      stream: (db.select(
        db.artistMetadata,
      )..where((t) => t.artistName.equals(widget.artist))).watchSingleOrNull(),
      builder: (context, snapshot) {
        final metadata = snapshot.data;
        final hasBio =
            metadata != null &&
            metadata.bio != null &&
            metadata.bio!.trim().isNotEmpty;
        final rawLink = metadata?.linkUrl?.trim();
        final String? displayUrl = () {
          if (rawLink != null && rawLink.isNotEmpty) {
            if (rawLink.contains('last.fm')) {
              final cleanArtist = widget.artist.trim().replaceAll(' ', '_');
              return 'https://en.wikipedia.org/wiki/${Uri.encodeComponent(cleanArtist)}';
            }
            return rawLink;
          }
          if (hasBio &&
              widget.artist.trim().isNotEmpty &&
              widget.artist.trim().toLowerCase() != 'unknown artist') {
            final cleanArtist = widget.artist.trim().replaceAll(' ', '_');
            return 'https://en.wikipedia.org/wiki/${Uri.encodeComponent(cleanArtist)}';
          }
          return null;
        }();
        final hasLink = displayUrl != null && displayUrl.isNotEmpty;

        final effectiveBg = _bgFile ?? _imageFile;
        final hasBgImage = effectiveBg != null;

        final textColor = hasBgImage
            ? Colors.white
            : Theme.of(context).colorScheme.onSurface;
        final subtextColor = hasBgImage
            ? Colors.white70
            : Theme.of(context).colorScheme.onSurfaceVariant;
        final linkColor = hasBgImage
            ? Theme.of(context).colorScheme.primaryContainer
            : Theme.of(context).colorScheme.primary;

        final showArtwork = context.select<SettingsBloc, bool>(
          (b) => b.state.settings.showListArtwork,
        );

        final layoutMode = context.select<SettingsBloc, LayoutMode>(
          (b) => b.state.settings.layoutMode,
        );
        final isTile = layoutMode == LayoutMode.tile;

        Widget avatarChild;
        if (showArtwork && _imageFile != null) {
          if (isTile) {
            avatarChild = ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                _imageFile!,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  if (mounted) {
                    setState(() {
                      _imageFile = null;
                    });
                  }
                  return ArtworkPie(
                    artworkPaths: widget.albums
                        .map((a) => a.artworkPath)
                        .whereType<String>()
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
                    fallbackIcon: Icons.person_outline,
                  );
                },
              ),
            );
          } else {
            avatarChild = CircleAvatar(
              radius: 40,
              backgroundImage: FileImage(_imageFile!),
              onBackgroundImageError: (exception, stackTrace) {
                if (mounted) {
                  setState(() {
                    _imageFile = null;
                  });
                }
              },
              backgroundColor: hasBgImage
                  ? Colors.grey.shade800
                  : Theme.of(context).colorScheme.tertiaryContainer,
            );
          }
        } else if (showArtwork) {
          avatarChild = isTile
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ArtworkPie(
                    artworkPaths: widget.albums
                        .map((a) => a.artworkPath)
                        .whereType<String>()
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
                    fallbackIcon: Icons.person_outline,
                  ),
                )
              : ArtworkPie(
                  artworkPaths: widget.albums
                      .map((a) => a.artworkPath)
                      .whereType<String>()
                      .where(
                        (p) =>
                            p.isNotEmpty &&
                            !p.startsWith('remote://') &&
                            !p.startsWith('http'),
                      )
                      .toSet()
                      .toList(),
                  size: 80,
                  isCircle: true,
                  fallbackIcon: Icons.person_outline,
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

        final albumCount = widget.albums
            .map(
              (a) => a.id.isNotEmpty && a.id != 'unknown'
                  ? a.id
                  : a.title.trim().toLowerCase(),
            )
            .toSet()
            .length;
        final trackCount = widget.artistTracks.isNotEmpty
            ? widget.artistTracks.length
            : widget.albums.fold<int>(0, (sum, a) => sum + a.trackCount);

        return Container(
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
                          if (effectiveBg == _bgFile) {
                            try {
                              _bgFile?.delete();
                            } catch (_) {}
                            _bgFile = null;
                          } else if (effectiveBg == _imageFile) {
                            _imageFile = null;
                          }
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
                      if (showArtwork) ...[
                        avatarChild,
                        const SizedBox(width: 16),
                      ],
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 28),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.artist,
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
                              Text(
                                '${l10n.albumCount(albumCount)} • ${l10n.trackCount(trackCount)}',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: subtextColor,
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
                              if (hasLink) ...[
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () async {
                                    final uri = Uri.tryParse(displayUrl);
                                    if (uri != null &&
                                        await canLaunchUrl(uri)) {
                                      await launchUrl(
                                        uri,
                                        mode: LaunchMode.externalApplication,
                                      );
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(4),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.link,
                                        size: 16,
                                        color: linkColor,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          displayUrl,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: linkColor,
                                                decoration:
                                                    TextDecoration.underline,
                                                decorationColor: linkColor,
                                              ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (hasBio) ...[
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 120),
                      child: SingleChildScrollView(
                        primary: false,
                        child: Text(
                          metadata.bio!,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(color: subtextColor),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  _ArtistOptionsRow(
                    artistKey: widget.artistKey,
                    albums: widget.albums,
                    artistTracks: widget.artistTracks,
                    textColor: textColor,
                  ),
                ],
              ),
              Positioned(
                top: -8,
                right: -8,
                child: IconButton(
                  tooltip: l10n.editArtistInfo,
                  icon: Icon(
                    Icons.edit,
                    size: 20,
                    color: hasBgImage ? Colors.white70 : null,
                  ),
                  onPressed: () => _showEditModal(context, metadata),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ArtistOptionsRow extends StatelessWidget {
  const _ArtistOptionsRow({
    required this.artistKey,
    required this.albums,
    required this.artistTracks,
    required this.textColor,
  });

  final String artistKey;
  final List<AlbumOverview> albums;
  final List<Track> artistTracks;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final isPlaying = context.select<PlayerBloc, bool>(
      (b) => b.state.isPlaying,
    );
    final isArtistPlaying = context.select<PlayerBloc, bool>(
      (b) => b.state.activeArtistKey == artistKey,
    );
    final shuffleEnabled = context.select<PlayerBloc, bool>(
      (b) => b.state.shuffleEnabled,
    );
    final l10n = AppLocalizations.of(context);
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

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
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
        IconButton(
          style: playButtonStyle,
          iconSize: 44,
          tooltip: (isPlaying && isArtistPlaying) ? l10n.pause : l10n.play,
          icon: Icon(
            (isPlaying && isArtistPlaying)
                ? Icons.pause_circle_filled
                : Icons.play_circle_filled,
            color: Theme.of(context).colorScheme.primary,
          ),
          onPressed: albums.isEmpty || artistTracks.isEmpty
              ? null
              : () {
                  if (isArtistPlaying) {
                    context.read<PlayerBloc>().add(
                      const PlayerPlayPauseToggled(),
                    );
                    return;
                  }
                  // artistTracks is already loaded from the live stream —
                  // no DB fetch needed here.
                  final isShuffle = context
                      .read<PlayerBloc>()
                      .state
                      .shuffleEnabled;
                  if (isShuffle) {
                    final shuffled = List<Track>.from(artistTracks)..shuffle();
                    context.read<PlayerBloc>().add(
                      PlayerPlayTracks(shuffled, activeArtistKey: artistKey),
                    );
                  } else {
                    context.read<PlayerBloc>().add(
                      PlayerPlayTracks(
                        artistTracks,
                        startIndex: 0,
                        activeArtistKey: artistKey,
                      ),
                    );
                  }
                },
        ),
      ],
    );
  }
}

/// Preview of ArtistAlbumsPage UI structure.
@PagePreview(name: 'ArtistAlbumsPage Preview')
Widget artistAlbumsPagePreview() {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Artist: M83'),
      actions: [
        IconButton(icon: const Icon(Icons.shuffle), onPressed: () {}),
        IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
      ],
    ),
    body: GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 2,
      itemBuilder: (context, index) => Card(
        child: Column(
          children: [
            Expanded(
              child: Container(
                color: Colors.indigo,
                child: const Center(
                  child: Icon(Icons.album, size: 48, color: Colors.white),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                index == 0 ? 'Hurry Up, We\'re Dreaming' : 'Dead Cities',
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
