// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';
import 'package:ember_audio/core/services/connectivity_service.dart';
import 'package:ember_audio/features/remote/data/services/remote_cache_manager.dart';
import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/presentation/haptic_long_press.dart';
import 'package:ember_audio/core/presentation/widgets/alphabet_scroll_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/core/presentation/widgets/surface_dimmed.dart';
import 'package:audio_metadata_reader/audio_metadata_reader.dart'
    show readMetadata;
import 'package:drift/drift.dart' show Variable;
import 'package:ember_audio/core/database/app_database.dart' show AppDatabase;
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/widgets/multi_select_app_bar.dart';
import 'package:ember_audio/features/library/presentation/widgets/slidable_tile.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_visibility_service.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/core/presentation/widgets/artwork_pie.dart';
import 'package:ember_audio/core/presentation/widgets/favorite_button.dart';
import 'package:ember_audio/core/presentation/widgets/track_download_status_icon.dart';
import 'package:ember_audio/core/presentation/widgets/track_options_bottom_sheet.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';
import 'package:lottie/lottie.dart';

Future<List<Track>> _hydrate(List<TrackOverview> overviews) async {
  final result = await getIt<LibraryRepository>().getTracksByIds(
    overviews.map((o) => o.id).toList(),
  );
  return result.fold(onFailure: (_) => <Track>[], onSuccess: (t) => t);
}

/// Lists songs for a single album.
class AlbumTracksPage extends StatefulWidget {
  /// Creates the album tracks page.
  const AlbumTracksPage({
    super.key,
    required this.artistLabel,
    required this.albumLabel,
    this.artistId,
    this.albumId,
    this.year,
    this.downloadedOnly = false,
  });

  /// Display name of the artist.
  final String artistLabel;

  /// Display name of the album.
  final String albumLabel;

  /// Optional canonical artist identifier.
  final String? artistId;

  /// Optional canonical album identifier.
  final String? albumId;

  /// Optional album release year.
  final String? year;

  /// Whether to hide tracks that are not downloaded locally.
  final bool downloadedOnly;

  @override
  State<AlbumTracksPage> createState() => _AlbumTracksPageState();
}

class _AlbumTracksPageState extends State<AlbumTracksPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSelectionMode = false;
  final Set<String> _selectedTrackIds = {};
  String _filterQuery = '';
  bool _showFilters = false;
  late bool _downloadedOnly;
  Set<String>? _selectedGenres;
  Set<String> _previousAllGenres = {};

  final Set<int> _collapsedDiscs = {};

  final GlobalKey _albumHeaderKey = GlobalKey();
  final GlobalKey _albumFavoriteKey = GlobalKey();
  final GlobalKey _albumFilterKey = GlobalKey();

  late Stream<List<TrackOverview>> _tracksStream;
  String? _watchedAlbumId;
  Stream<bool>? _albumFavoriteStream;

  @override
  void initState() {
    super.initState();
    _downloadedOnly = widget.downloadedOnly;
    _initStream();
    _ensureAlbumFavoriteStream(_resolveAlbumId(const []));
  }

  void _initStream() {
    _tracksStream = getIt<LibraryRepository>().watchTrackOverviewsForAlbum(
      widget.artistId ?? widget.artistLabel,
      widget.albumId ?? widget.albumLabel,
    );
  }

  String? _resolveAlbumId(List<TrackOverview> songs) {
    final explicit = widget.albumId?.trim();
    if (explicit != null && explicit.isNotEmpty && explicit != 'unknown') {
      return explicit;
    }
    for (final song in songs) {
      final candidate = song.albumId?.trim();
      if (candidate != null && candidate.isNotEmpty && candidate != 'unknown') {
        return candidate;
      }
    }
    return null;
  }

  void _ensureAlbumFavoriteStream(
    String? albumId, {
    bool notifyParent = false,
  }) {
    if (albumId == _watchedAlbumId) return;
    final hadAlbumId = _watchedAlbumId != null;
    _watchedAlbumId = albumId;
    _albumFavoriteStream = albumId != null
        ? getIt<LibraryRepository>().watchAlbumFavorite(albumId)
        : null;
    if (notifyParent && hadAlbumId != (_watchedAlbumId != null)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void didUpdateWidget(covariant AlbumTracksPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.artistId != widget.artistId ||
        oldWidget.artistLabel != widget.artistLabel ||
        oldWidget.albumId != widget.albumId ||
        oldWidget.albumLabel != widget.albumLabel ||
        oldWidget.downloadedOnly != widget.downloadedOnly) {
      setState(() {
        if (oldWidget.downloadedOnly != widget.downloadedOnly) {
          _downloadedOnly = widget.downloadedOnly;
        }
        _initStream();
        _watchedAlbumId = null;
        _albumFavoriteStream = null;
        _ensureAlbumFavoriteStream(_resolveAlbumId(const []));
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleDiscCollapse(int disc) {
    setState(() {
      if (_collapsedDiscs.contains(disc)) {
        _collapsedDiscs.remove(disc);
      } else {
        _collapsedDiscs.add(disc);
      }
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedTrackIds.clear();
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
      }
    });
  }

  String get _albumArtistKey => widget.artistId ?? widget.artistLabel;

  String get _albumKey => widget.albumId ?? widget.albumLabel;

  List<TrackOverview> _tracksForSelected(List<TrackOverview> songs) {
    return songs.where((t) => _selectedTrackIds.contains(t.id)).toList();
  }

  double _getScrollProgress() {
    if (!_scrollController.hasClients) return 0.0;
    final offset = _scrollController.offset;

    // Calculate the height of the _AlbumHeader to know when it has been scrolled past.
    double headerHeight = 188.0;
    final renderBox = _albumHeaderKey.currentContext?.findRenderObject();
    if (renderBox is RenderBox && renderBox.hasSize) {
      headerHeight = renderBox.size.height + 16.0;
    }

    // Start transitioning as the header scrolls out, fully visible once past header.
    final startOffset = (headerHeight - 70.0).clamp(20.0, 300.0);
    final endOffset = headerHeight + 10.0;

    final progress = ((offset - startOffset) / (endOffset - startOffset)).clamp(
      0.0,
      1.0,
    );
    return Curves.easeOutCubic.transform(progress);
  }

  Widget _buildAppBarTitle(BuildContext context, List<TrackOverview> songs) {
    final seenArtKeys = <String>{};
    final artworkPaths = <String>[];
    for (final t in songs) {
      final raw =
          (t.smallArtworkPath ?? t.mediumArtworkPath ?? t.artworkPath ?? '')
              .trim();
      if (raw.isEmpty ||
          raw.startsWith('remote://') ||
          raw.startsWith('sftp://') ||
          raw.startsWith('content://')) {
        continue;
      }
      if (seenArtKeys.add(ArtworkPie.normalizeArtworkIdentity(raw))) {
        artworkPaths.add(raw);
      }
    }

    if (artworkPaths.isEmpty) {
      return const SizedBox.shrink();
    }

    return AnimatedBuilder(
      animation: _scrollController,
      builder: (context, _) {
        final curveVal = _getScrollProgress();
        if (curveVal <= 0.0) {
          return const SizedBox.shrink();
        }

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
                      borderRadius: BorderRadius.circular(6),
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
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: ArtworkPie(
                        artworkPaths: artworkPaths,
                        size: 32,
                        borderRadius: 6,
                        fallbackIcon: Icons.album,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      widget.albumLabel,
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
    List<TrackOverview> songs,
    AppLocalizations l10n, {
    String? albumId,
    bool isAlbumFavorite = false,
  }) {
    final isPlaying = context.select<PlayerBloc, bool>(
      (b) => b.state.isPlaying,
    );
    final isAlbumPlaying = context.select<PlayerBloc, bool>(
      (b) =>
          b.state.activeAlbumArtistKey == _albumArtistKey &&
          b.state.activeAlbumKey == _albumKey,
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
                        tooltip: (isPlaying && isAlbumPlaying)
                            ? l10n.pause
                            : l10n.play,
                        icon: Icon(
                          (isPlaying && isAlbumPlaying)
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_filled,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        onPressed: songs.isEmpty
                            ? null
                            : () async {
                                if (isAlbumPlaying) {
                                  context.read<PlayerBloc>().add(
                                    const PlayerPlayPauseToggled(),
                                  );
                                  return;
                                }
                                final fullTracks = await _hydrate(songs);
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
                                      activeAlbumArtistKey: _albumArtistKey,
                                      activeAlbumKey: _albumKey,
                                    ),
                                  );
                                } else {
                                  context.read<PlayerBloc>().add(
                                    PlayerPlayTracks(
                                      fullTracks,
                                      startIndex: 0,
                                      activeAlbumArtistKey: _albumArtistKey,
                                      activeAlbumKey: _albumKey,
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
        showcaseKey: _albumFilterKey,
        title: l10n.toggleFilter,
        description: l10n.showcaseAlbumTracksFilterDesc,
        child: IconButton(
          tooltip: l10n.toggleFilter,
          onPressed: () {
            setState(() {
              _showFilters = !_showFilters;
            });
          },
          icon: Icon(
            _showFilters ? Icons.filter_alt_off : Icons.filter_alt,
            color: !_showFilters && (_filterQuery.isNotEmpty || _downloadedOnly)
                ? Theme.of(context).colorScheme.primary
                : null,
          ),
        ),
      ),
      PopupMenuButton<String>(
        key: const Key('album_page_overflow_menu'),
        icon: const Icon(Icons.more_vert),
        tooltip: l10n.options,
        onSelected: (value) async {
          if (value == 'favorite' && albumId != null) {
            HapticFeedback.lightImpact();
            context.read<LibraryBloc>().add(
              LibraryAlbumFavoriteToggled(albumId),
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  isAlbumFavorite
                      ? l10n.removedFromFavorites
                      : l10n.addedToFavorites,
                ),
              ),
            );
          } else if (value == 'toggle_mixtape_visibility') {
            final nowHidden = await MixtapeVisibilityService.shared
                .toggleAlbumHidden(
                  artist: widget.artistLabel,
                  album: widget.albumLabel,
                );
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
          final isHidden = MixtapeVisibilityService.shared.isAlbumHidden(
            artist: widget.artistLabel,
            album: widget.albumLabel,
          );
          return [
            if (albumId != null)
              PopupMenuItem<String>(
                key: const Key('album_page_menu_favorite'),
                value: 'favorite',
                child: Row(
                  children: [
                    SvgPicture.asset(
                      isAlbumFavorite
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
                        isAlbumFavorite
                            ? l10n.removeFromFavorites
                            : l10n.addToFavorites,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            PopupMenuItem<String>(
              key: const Key('album_page_menu_mixtape_visibility'),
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PrimaryScrollController(
      controller: _scrollController,
      child: AppShowcaseWrapper(
        pageKey: AppShowcaseKeys.albumTracks,
        showcaseKeys: [
          _albumHeaderKey,
          if (_watchedAlbumId != null) _albumFavoriteKey,
          _albumFilterKey,
        ],
        builder: (showcaseContext) => StreamBuilder<List<TrackOverview>>(
          stream: _tracksStream,
          builder: (context, snapshot) {
            if (!snapshot.hasData &&
                snapshot.connectionState == ConnectionState.waiting) {
              return Scaffold(
                appBar: AppBar(title: Text(widget.albumLabel)),
                body: const Center(child: CircularProgressIndicator()),
              );
            }

            final songs = snapshot.data ?? [];
            final hasActiveTrack = context.select<PlayerBloc, bool>(
              (b) => b.state.currentTrack != null,
            );

            if (songs.isEmpty) {
              return Scaffold(
                appBar: AppBar(title: Text(widget.albumLabel)),
                body: Center(child: Text(l10n.emptyLibrary)),
              );
            }

            final allGenres = songs
                .map((s) => s.genre?.trim() ?? '')
                .where((g) => g.isNotEmpty)
                .toSet();
            if (_selectedGenres == null) {
              _selectedGenres = Set<String>.from(allGenres);
              _previousAllGenres = Set<String>.from(allGenres);
            } else {
              final newGenres = allGenres.difference(_previousAllGenres);
              if (newGenres.isNotEmpty) {
                _selectedGenres!.addAll(newGenres);
                _previousAllGenres.addAll(newGenres);
              }
            }

            // Apply filters
            var filteredSongs = songs;
            if (_downloadedOnly) {
              filteredSongs = filteredSongs.where((s) => !s.isRemote).toList();
            }
            if (_filterQuery.isNotEmpty) {
              final query = _filterQuery.toLowerCase();
              filteredSongs = filteredSongs
                  .where((s) => s.title.toLowerCase().contains(query))
                  .toList();
            }
            if (_selectedGenres != null) {
              filteredSongs = filteredSongs.where((s) {
                final g = s.genre?.trim() ?? '';
                if (g.isEmpty) return true;
                return _selectedGenres!.contains(g);
              }).toList();
            }

            // Ensure tracks are grouped strictly by disc number then track number
            filteredSongs.sort((a, b) {
              final aDisc = a.discNumber ?? 1;
              final bDisc = b.discNumber ?? 1;
              if (aDisc != bDisc) {
                return aDisc.compareTo(bDisc);
              }
              final aTrack = a.trackNumber ?? 999;
              final bTrack = b.trackNumber ?? 999;
              if (aTrack != bTrack) {
                return aTrack.compareTo(bTrack);
              }
              return a.title.toLowerCase().compareTo(b.title.toLowerCase());
            });

            final discs = filteredSongs.map((s) => s.discNumber ?? 1).toSet();
            final hasMultipleDiscs = discs.length > 1;

            final List<dynamic> listItems = [];
            if (hasMultipleDiscs) {
              int? currentDisc;
              for (final song in filteredSongs) {
                final disc = song.discNumber ?? 1;
                if (currentDisc != disc) {
                  currentDisc = disc;
                  listItems.add(disc);
                }
                if (!_collapsedDiscs.contains(disc)) {
                  listItems.add(song);
                }
              }
            } else {
              listItems.addAll(filteredSongs);
            }

            final isAllSelected =
                _selectedTrackIds.length == filteredSongs.length;

            final resolvedAlbumId = _resolveAlbumId(songs);
            _ensureAlbumFavoriteStream(resolvedAlbumId, notifyParent: true);

            return StreamBuilder<bool>(
              stream: _albumFavoriteStream,
              initialData: false,
              builder: (context, favSnapshot) {
                final isAlbumFavorite = favSnapshot.data ?? false;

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
                              _selectedTrackIds.addAll(
                                filteredSongs.map((s) => s.id),
                              );
                            }
                          });
                        },
                        actions: [
                          TrackMultiSelectMenuButton(
                            key: const Key('album_tracks_multi_select_menu'),
                            selectedOverviews: _tracksForSelected(
                              filteredSongs,
                            ),
                            onExitSelectionMode: _exitSelectionMode,
                            isPlaylistDetail: false,
                            albumId: resolvedAlbumId ?? widget.albumId,
                          ),
                        ],
                      )
                    : AppBar(
                        centerTitle: true,
                        title: _buildAppBarTitle(context, filteredSongs),
                        actions: _buildAppBarActions(
                          context,
                          filteredSongs,
                          l10n,
                          albumId: resolvedAlbumId,
                          isAlbumFavorite: isAlbumFavorite,
                        ),
                      );

                final filterWidget = _showFilters
                    ? Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: _searchController,
                              onChanged: (val) =>
                                  setState(() => _filterQuery = val),
                              decoration: InputDecoration(
                                hintText: l10n.searchSongHint,
                                prefixIcon: const Icon(Icons.search),
                                suffixIcon: _filterQuery.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear),
                                        tooltip: l10n.clear,
                                        onPressed: () {
                                          _searchController.clear();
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
                                    'album_tracks_downloaded_filter_chip',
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
                                    });
                                  },
                                ),
                              ],
                            ),
                            if (allGenres.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(
                                l10n.genres,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8.0,
                                runSpacing: 4.0,
                                children: allGenres.map((genre) {
                                  final isSelected =
                                      _selectedGenres?.contains(genre) ?? true;
                                  return FilterChip(
                                    label: Text(genre),
                                    selected: isSelected,
                                    onSelected: (selected) {
                                      setState(() {
                                        if (selected) {
                                          _selectedGenres?.add(genre);
                                        } else {
                                          _selectedGenres?.remove(genre);
                                        }
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                            ],
                          ],
                        ),
                      )
                    : const SizedBox.shrink();

                return Scaffold(
                  appBar: appBar,
                  body: filteredSongs.isEmpty
                      ? ListView(
                          controller: _scrollController,
                          padding: EdgeInsets.only(
                            bottom: context.bottomBarSpacing(
                              hasActiveTrack: hasActiveTrack,
                            ),
                          ),
                          children: [
                            _AlbumHeader(
                              albumLabel: widget.albumLabel,
                              artistLabel: widget.artistLabel,
                              albumArtistKey: _albumArtistKey,
                              albumKey: _albumKey,
                              albumId: resolvedAlbumId,
                              isFavorite: isAlbumFavorite,
                              tracks: filteredSongs,
                              year: widget.year,
                            ),
                            filterWidget,
                            const Divider(height: 1),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 48),
                              child: Center(
                                child: Text(l10n.noTracksMatchFilter),
                              ),
                            ),
                          ],
                        )
                      : AlphabetScrollWrapper<TrackOverview>(
                          items: filteredSongs,
                          getItemName: (song) => song.title,
                          scrollController: _scrollController,
                          headerHeight: 250.0,
                          itemHeight: 56.0,
                          // Album tracks are ordered by disc/track number, not title.
                          enabled: false,
                          bottomPadding: context.bottomBarSpacing(
                            hasActiveTrack: hasActiveTrack,
                          ),
                          child: ListView.builder(
                            controller: _scrollController,
                            addRepaintBoundaries: true,
                            padding: EdgeInsets.only(
                              bottom: context.bottomBarSpacing(
                                hasActiveTrack: hasActiveTrack,
                              ),
                            ),
                            itemCount: listItems.length + 1,
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppShowcase(
                                      showcaseKey: _albumHeaderKey,
                                      title: widget.albumLabel,
                                      description: l10n.showcaseAlbumHeaderDesc,
                                      child: _AlbumHeader(
                                        albumLabel: widget.albumLabel,
                                        artistLabel: widget.artistLabel,
                                        albumArtistKey: _albumArtistKey,
                                        albumKey: _albumKey,
                                        albumId: resolvedAlbumId,
                                        isFavorite: isAlbumFavorite,
                                        favoriteShowcaseKey: _albumFavoriteKey,
                                        tracks: filteredSongs,
                                        year: widget.year,
                                      ),
                                    ),
                                    filterWidget,
                                    const Divider(height: 1),
                                  ],
                                );
                              }

                              final itemIndex = index - 1;
                              final item = listItems[itemIndex];

                              if (item is int) {
                                final discNum = item;
                                final isCollapsed = _collapsedDiscs.contains(
                                  discNum,
                                );
                                return _buildDiscHeader(
                                  context: context,
                                  l10n: l10n,
                                  discNum: discNum,
                                  isCollapsed: isCollapsed,
                                  showTopDivider:
                                      itemIndex > 0 &&
                                      listItems[itemIndex - 1] is! int,
                                );
                              }

                              final track = item as TrackOverview;
                              final isSelected = _selectedTrackIds.contains(
                                track.id,
                              );

                              final itemWidget = _AlbumTrackTileItem(
                                key: ValueKey(track.id),
                                track: track,
                                filteredSongs: filteredSongs,
                                isSelected: isSelected,
                                isSelectionMode: _isSelectionMode,
                                artistLabel: widget.artistLabel,
                                albumArtistKey: _albumArtistKey,
                                albumKey: _albumKey,
                                albumId: resolvedAlbumId ?? widget.albumId,
                                onToggleSelection: _toggleSelection,
                                onEnterSelectionMode: () {
                                  setState(() {
                                    _isSelectionMode = true;
                                    _toggleSelection(track.id);
                                  });
                                },
                              );

                              final discNum = track.discNumber ?? 1;
                              final isDiscCollapsed = _collapsedDiscs.contains(
                                discNum,
                              );

                              return AnimatedSize(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeInOut,
                                alignment: Alignment.topCenter,
                                child: isDiscCollapsed
                                    ? const SizedBox(
                                        width: double.infinity,
                                        height: 0,
                                      )
                                    : Column(
                                        children: [
                                          itemWidget,
                                          if (itemIndex <
                                                  listItems.length - 1 &&
                                              listItems[itemIndex + 1] is! int)
                                            const Divider(height: 1),
                                        ],
                                      ),
                              );
                            },
                          ),
                        ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildDiscHeader({
    required BuildContext context,
    required AppLocalizations l10n,
    required int discNum,
    required bool isCollapsed,
    bool showTopDivider = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showTopDivider) const Divider(height: 1),
        InkWell(
          onTap: () => _toggleDiscCollapse(discNum),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  Icons.album_outlined,
                  size: 20,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.discNumber(discNum),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.secondary,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: isCollapsed ? 0.0 : 0.5,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  child: Icon(
                    Icons.expand_more,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}

class _PulsingWrapper extends StatefulWidget {
  const _PulsingWrapper({required this.child});
  final Widget child;

  @override
  State<_PulsingWrapper> createState() => _PulsingWrapperState();
}

class _PulsingWrapperState extends State<_PulsingWrapper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 40 + (16 * _controller.value),
              height: 40 + (16 * _controller.value),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: color.withValues(alpha: 1.0 - _controller.value),
                  width: 2.0,
                ),
              ),
            ),
            child!,
          ],
        );
      },
      child: widget.child,
    );
  }
}

class _AlbumTrackTileItem extends StatefulWidget {
  const _AlbumTrackTileItem({
    super.key,
    required this.track,
    required this.filteredSongs,
    required this.isSelected,
    required this.isSelectionMode,
    required this.artistLabel,
    required this.albumArtistKey,
    required this.albumKey,
    this.albumId,
    required this.onToggleSelection,
    required this.onEnterSelectionMode,
  });

  final TrackOverview track;
  final List<TrackOverview> filteredSongs;
  final bool isSelected;
  final bool isSelectionMode;
  final String artistLabel;
  final String albumArtistKey;
  final String albumKey;
  final String? albumId;
  final ValueChanged<String> onToggleSelection;
  final VoidCallback onEnterSelectionMode;

  @override
  State<_AlbumTrackTileItem> createState() => _AlbumTrackTileItemState();
}

class _AlbumTrackTileItemState extends State<_AlbumTrackTileItem> {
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
  void didUpdateWidget(covariant _AlbumTrackTileItem oldWidget) {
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
    final l10n = AppLocalizations.of(context);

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

    final listTile = BlocBuilder<PlayerBloc, PlayerViewState>(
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
        final isPlaying = isCurrentTrack && playerState.isPlaying;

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

        final artwork =
            (widget.track.smallArtworkPath ?? widget.track.artworkPath)?.trim();
        final isNetworkArt =
            artwork != null && ArtworkPie.isNetworkUrl(artwork);
        final hasLocalArt =
            artwork != null &&
            artwork.isNotEmpty &&
            !isNetworkArt &&
            !artwork.startsWith('remote://') &&
            !artwork.startsWith('sftp://') &&
            !artwork.startsWith('content://');

        final isSpacious = context.appDensity == AppDensity.spacious;
        final artSize = isSpacious ? 56.0 : 40.0;
        final radius = artSize / 2;

        Widget fallbackAvatar() => CircleAvatar(
          radius: radius,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            Icons.music_note,
            size: isSpacious ? 28 : 24,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        );

        Widget avatarChild;
        if (hasLocalArt) {
          avatarChild = ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Image.file(
              File(artwork),
              width: artSize,
              height: artSize,
              cacheWidth: (artSize * 3).toInt(),
              cacheHeight: (artSize * 3).toInt(),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => fallbackAvatar(),
            ),
          );
        } else if (isNetworkArt) {
          avatarChild = ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Image.network(
              artwork,
              width: artSize,
              height: artSize,
              cacheWidth: (artSize * 3).toInt(),
              cacheHeight: (artSize * 3).toInt(),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => fallbackAvatar(),
            ),
          );
        } else {
          avatarChild = fallbackAvatar();
        }

        Widget leadingChild = avatarChild;
        if (isPlaying) {
          leadingChild = _PulsingWrapper(child: avatarChild);
        }

        final showListArtwork = context.select<SettingsBloc, bool>(
          (b) => b.state.settings.showListArtwork,
        );

        final tile = ListTile(
          // Avoid Flutter's iOS long-press SystemSound click, which ducks music.
          enableFeedback: false,
          leading: widget.isSelectionMode
              ? SizedBox(
                  width: 56,
                  height: 56,
                  child: Center(
                    child: Checkbox(
                      value: widget.isSelected,
                      onChanged: (_) =>
                          widget.onToggleSelection(widget.track.id),
                    ),
                  ),
                )
              : (showListArtwork
                    ? SizedBox(
                        width: 56,
                        height: 56,
                        child: Center(child: leadingChild),
                      )
                    : (isPlaying
                          ? Lottie.asset(
                              AppAssets.nowPlaying,
                              animate: !MediaQuery.disableAnimationsOf(context),
                              width: 32,
                              height: 32,
                              delegates: LottieDelegates(
                                values: [
                                  ValueDelegate.color(
                                    const ['**'],
                                    value: Theme.of(
                                      context,
                                    ).colorScheme.onPrimaryContainer,
                                  ),
                                  ValueDelegate.strokeColor(
                                    const ['**'],
                                    value: Theme.of(
                                      context,
                                    ).colorScheme.onPrimaryContainer,
                                  ),
                                ],
                              ),
                            )
                          : null)),
          title: Text(
            // ignore: avoid_hardcoded_text
            widget.track.title.isEmpty ? l10n.unknownTitle : widget.track.title,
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
                        semanticLabel: l10n.explicitContent,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
                TextSpan(
                  text: widget.track.artist.trim().isNotEmpty
                      ? widget.track.artist
                      : widget.artistLabel,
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
                            message: l10n.failedToRecognizeFileFormat,
                            child: Icon(
                              Icons.info_outline,
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.pending_outlined),
                            tooltip: l10n.options,
                            onPressed: () async {
                              final fullTracks = await _hydrate([widget.track]);
                              if (!context.mounted || fullTracks.isEmpty) {
                                return;
                              }
                              showTrackOptionsMenu(
                                context: context,
                                track: fullTracks.first,
                                isPlaylistDetail: false,
                                albumId: widget.albumId,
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
                          if (!widget.track.isRemote) ...[
                            if (widget.track.isHighQuality)
                              Tooltip(
                                message: widget.track.qualityTooltip,
                                child: Icon(
                                  Icons.high_quality,
                                  size: 16,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                              )
                            else
                              Tooltip(
                                message: widget.track.qualityTooltip,
                                child: widget.track.isHighQuality
                                    ? Icon(
                                        Icons.high_quality,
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
                          ],
                          Text(
                            _formatDuration(widget.track.duration),
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          IconButton(
                            icon: const Icon(Icons.more_vert),
                            tooltip: l10n.options,
                            onPressed: () async {
                              final fullTracks = await _hydrate([widget.track]);
                              if (!context.mounted || fullTracks.isEmpty) {
                                return;
                              }
                              showTrackOptionsMenu(
                                context: context,
                                track: fullTracks.first,
                                isPlaylistDetail: false,
                                albumId: widget.albumId,
                              );
                            },
                          ),
                          // IconButton(
                          //   icon: SvgPicture.asset(
                          //     AppAssets.metaBrainzLogoNoTextSvg,
                          //     width: 18,
                          //     height: 18,
                          //   ),
                          //   padding: const EdgeInsets.only(left: 4),
                          //   constraints: const BoxConstraints(),
                          //   tooltip: l10n.trackInfo,
                          //   onPressed: () {
                          //     MusicBrainzInfoDialog.showForTrack(
                          //       context,
                          //       widget.track.artist.trim().isNotEmpty
                          //           ? widget.track.artist
                          //           : widget.artistLabel,
                          //       widget.track.title,
                          //       albumName: widget.track.album.isNotEmpty
                          //           ? widget.track.album
                          //           : null,
                          //       trackId: widget.track.id,
                          //       filePath: widget.track.path,
                          //     );
                          //   },
                          // ),
                        ],
                      )),
          onTap: widget.isSelectionMode
              ? () => widget.onToggleSelection(widget.track.id)
              : (widget.track.isCorrupted
                    ? null
                    : (isUnavailableOffline
                          ? () {
                              final message = isOfflineEnforced
                                  ? l10n.trackNotDownloadedForOfflinePlayback
                                  : l10n.cannotPlayWithoutInternet(
                                      widget.track.title.isEmpty
                                          ? l10n.unknownTitle
                                          : widget.track.title,
                                    );
                              ScaffoldMessenger.of(
                                context,
                              ).showSnackBar(SnackBar(content: Text(message)));
                            }
                          : () async {
                              final fullTracks = await _hydrate(
                                widget.filteredSongs,
                              );
                              if (!context.mounted || fullTracks.isEmpty) {
                                return;
                              }
                              final startIndex = fullTracks.indexWhere(
                                (t) => t.id == widget.track.id,
                              );
                              context.read<PlayerBloc>().add(
                                PlayerPlayTracks(
                                  fullTracks,
                                  startIndex: startIndex < 0 ? 0 : startIndex,
                                  activeAlbumArtistKey: widget.albumArtistKey,
                                  activeAlbumKey: widget.albumKey,
                                ),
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
            onPlayNext: widget.track.isCorrupted
                ? () {}
                : () async {
                    final fullTracks = await _hydrate([widget.track]);
                    if (!context.mounted || fullTracks.isEmpty) return;
                    context.read<PlayerBloc>().add(PlayerPlayNext(fullTracks));
                  },
            onTrash: () {
              context.read<LibraryBloc>().add(
                LibraryTracksTrashed([widget.track.id]),
              );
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

class _AlbumHeader extends StatefulWidget {
  const _AlbumHeader({
    required this.albumLabel,
    required this.artistLabel,
    required this.albumArtistKey,
    required this.albumKey,
    required this.tracks,
    this.albumId,
    this.isFavorite = false,
    this.favoriteShowcaseKey,
    this.year,
  });

  final String albumLabel;
  final String artistLabel;
  final String albumArtistKey;
  final String albumKey;
  final String? albumId;
  final bool isFavorite;
  final GlobalKey? favoriteShowcaseKey;
  final List<TrackOverview> tracks;
  final String? year;

  @override
  State<_AlbumHeader> createState() => _AlbumHeaderState();
}

class _AlbumHeaderState extends State<_AlbumHeader> {
  File? _bgFile;
  String? _bgNetworkUrl;
  bool _hasError = false;
  String? _year;

  @override
  void initState() {
    super.initState();
    _year = _parseYear(widget.year);
    _resolveBackground();
    if (_year == null) {
      _resolveYear();
    }
  }

  @override
  void didUpdateWidget(covariant _AlbumHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tracks != widget.tracks) {
      _resolveBackground();
    }
    if (oldWidget.year != widget.year) {
      final parsed = _parseYear(widget.year);
      if (parsed != null) {
        _year = parsed;
      }
    }
    if (_year == null &&
        (oldWidget.tracks != widget.tracks || oldWidget.year != widget.year)) {
      _resolveYear();
    }
  }

  void _resolveBackground() {
    final resolved = _getUniformArtwork(widget.tracks);
    _bgFile = resolved.file;
    _bgNetworkUrl = resolved.networkUrl;
    _hasError = false;
  }

  static String? _parseYear(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final match = RegExp(r'\b(1[6-9]\d{2}|20\d{2})\b').firstMatch(trimmed);
    return match != null ? match.group(1) : trimmed;
  }

  Future<void> _resolveYear() async {
    if (widget.year != null && widget.year!.trim().isNotEmpty) {
      final parsed = _parseYear(widget.year);
      if (parsed != null) {
        if (mounted && _year != parsed) {
          setState(() {
            _year = parsed;
          });
        }
        return;
      }
    }

    final yearRegex = RegExp(r'\b(1[6-9]\d{2}|20\d{2})\b');

    final trackIds = widget.tracks
        .map((t) => t.id)
        .where((id) => id.isNotEmpty)
        .toList();

    if (getIt.isRegistered<AppDatabase>()) {
      try {
        final db = getIt<AppDatabase>();
        final explicitAlbumId = widget.albumId?.trim();
        if (explicitAlbumId != null &&
            explicitAlbumId.isNotEmpty &&
            explicitAlbumId != 'unknown') {
          final albumRows = await db
              .customSelect(
                'SELECT year FROM albums WHERE id = ? LIMIT 1',
                variables: [Variable.withString(explicitAlbumId)],
              )
              .get();
          if (albumRows.isNotEmpty) {
            final dbYear = albumRows.first.readNullable<int>('year');
            if (dbYear != null && dbYear > 0) {
              if (mounted) {
                setState(() {
                  _year = dbYear.toString();
                });
              }
              return;
            }
          }
        }

        if (trackIds.isNotEmpty) {
          final sampleTrackIds = trackIds.take(20).toList();
          final placeholders = List.filled(
            sampleTrackIds.length,
            '?',
          ).join(',');
          final rows = await db.customSelect(
            '''
                SELECT value FROM track_tags
                WHERE track_id IN ($placeholders)
                  AND UPPER(tag_type_id) IN ('YEAR', 'DATE', 'TYER', 'RELEASEDATE', 'RELEASE_DATE', 'ORIGINALYEAR', 'ORIGINALDATE')
                ORDER BY CASE UPPER(tag_type_id)
                  WHEN 'YEAR' THEN 0
                  WHEN 'DATE' THEN 1
                  WHEN 'TYER' THEN 2
                  WHEN 'RELEASEDATE' THEN 3
                  WHEN 'RELEASE_DATE' THEN 4
                  WHEN 'ORIGINALYEAR' THEN 5
                  WHEN 'ORIGINALDATE' THEN 6
                  ELSE 7
                END ASC
                ''',
            variables: sampleTrackIds
                .map((id) => Variable.withString(id))
                .toList(),
          ).get();

          for (final row in rows) {
            final val = row.read<String>('value');
            final match = yearRegex.firstMatch(val);
            if (match != null) {
              if (mounted) {
                setState(() {
                  _year = match.group(1);
                });
              }
              return;
            }
          }
        } else {
          final rows = await db
              .customSelect(
                '''
                SELECT tt.value FROM track_tags tt
                JOIN tracks t ON t.id = tt.track_id
                LEFT JOIN albums al ON al.id = t.album_id
                WHERE (al.id = ? OR al.title = ? OR t.album_id = ?)
                AND UPPER(tt.tag_type_id) IN ('YEAR', 'DATE', 'TYER', 'RELEASEDATE', 'RELEASE_DATE', 'ORIGINALYEAR', 'ORIGINALDATE')
                ORDER BY CASE UPPER(tt.tag_type_id)
                  WHEN 'YEAR' THEN 0
                  WHEN 'DATE' THEN 1
                  WHEN 'TYER' THEN 2
                  WHEN 'RELEASEDATE' THEN 3
                  WHEN 'RELEASE_DATE' THEN 4
                  WHEN 'ORIGINALYEAR' THEN 5
                  WHEN 'ORIGINALDATE' THEN 6
                  ELSE 7
                END ASC
                LIMIT 5
                ''',
                variables: [
                  Variable.withString(widget.albumKey),
                  Variable.withString(widget.albumLabel),
                  Variable.withString(widget.albumKey),
                ],
              )
              .get();

          for (final row in rows) {
            final val = row.read<String>('value');
            final match = yearRegex.firstMatch(val);
            if (match != null) {
              if (mounted) {
                setState(() {
                  _year = match.group(1);
                });
              }
              return;
            }
          }
        }
      } catch (_) {}
    }

    for (final t in widget.tracks) {
      if (t.path.isNotEmpty && File(t.path).existsSync()) {
        try {
          final meta = readMetadata(File(t.path), getImage: false);
          if (meta.year != null) {
            final y = meta.year!.year.toString();
            if (mounted) {
              setState(() {
                _year = y;
              });
            }
            return;
          }
        } catch (_) {}
      }
    }

    if (mounted && _year != null && widget.tracks.isNotEmpty) {
      setState(() {
        _year = null;
      });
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
        trimmed.startsWith('sftp://') ||
        trimmed.startsWith('content://')) {
      return null;
    }
    return ArtworkPie.normalizeArtworkIdentity(trimmed);
  }

  static ({File? file, String? networkUrl}) _getUniformArtwork(
    List<TrackOverview> tracks,
  ) {
    if (tracks.isEmpty) return (file: null, networkUrl: null);

    final firstKey = _getTrackArtworkKey(tracks.first);
    if (firstKey == null) return (file: null, networkUrl: null);

    for (final t in tracks) {
      final key = _getTrackArtworkKey(t);
      if (key == null || key != firstKey) {
        return (file: null, networkUrl: null);
      }
    }

    final candidates = [
      tracks.first.largeArtworkPath,
      tracks.first.artworkPath,
      tracks.first.mediumArtworkPath,
      tracks.first.smallArtworkPath,
    ];

    String? firstNetworkUrl;
    for (final path in candidates) {
      if (path != null && path.trim().isNotEmpty) {
        final trimmed = path.trim();
        if (ArtworkPie.isNetworkUrl(trimmed)) {
          firstNetworkUrl ??= trimmed;
        } else if (!trimmed.startsWith('remote://') &&
            !trimmed.startsWith('sftp://') &&
            !trimmed.startsWith('content://')) {
          final file = File(trimmed);
          if (file.existsSync() && file.lengthSync() > 0) {
            return (file: file, networkUrl: null);
          }
        }
      }
    }

    if (firstNetworkUrl != null) {
      return (file: null, networkUrl: firstNetworkUrl);
    }

    return (file: null, networkUrl: null);
  }

  String _formatTotalDuration(List<TrackOverview> tracks) {
    final totalMs = tracks.fold<int>(0, (sum, t) => sum + t.durationMs);
    final d = Duration(milliseconds: totalMs);
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ImageProvider? bgImageProvider = _hasError
        ? null
        : (_bgFile != null
              ? FileImage(_bgFile!)
              : (_bgNetworkUrl != null ? NetworkImage(_bgNetworkUrl!) : null));
    final hasBgImage = bgImageProvider != null;
    final textColor = hasBgImage
        ? Colors.white
        : Theme.of(context).colorScheme.onSurface;
    final subtextColor = hasBgImage
        ? Colors.white70
        : Theme.of(context).colorScheme.onSurfaceVariant;

    final seenArtKeys = <String>{};
    final artworkPaths = <String>[];
    for (final t in widget.tracks) {
      final raw = (t.mediumArtworkPath ?? t.artworkPath ?? '').trim();
      if (raw.isEmpty ||
          raw.startsWith('remote://') ||
          raw.startsWith('sftp://') ||
          raw.startsWith('content://')) {
        continue;
      }
      if (seenArtKeys.add(ArtworkPie.normalizeArtworkIdentity(raw))) {
        artworkPaths.add(raw);
      }
    }

    Widget avatarChild = ArtworkPie(
      artworkPaths: artworkPaths,
      size: 80,
      isCircle: true,
      fallbackIcon: Icons.album,
    );

    if (hasBgImage) {
      avatarChild = Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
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

    final showArtwork = context.select<SettingsBloc, bool>(
      (b) => b.state.settings.showListArtwork,
    );

    final displayYear = _parseYear(widget.year) ?? _year;
    final albumTitle = widget.albumLabel;
    final titleLargeTextStyle = Theme.of(context).textTheme.titleLarge
        ?.copyWith(
          fontWeight: FontWeight.bold,
          color: textColor,
          shadows: hasBgImage
              ? [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 4,
                  ),
                ]
              : null,
        );

    return Container(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(16).scaled(context),
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ).scaled(context),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        image: bgImageProvider != null
            ? DecorationImage(
                image: bgImageProvider,
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withValues(alpha: 0.65),
                  BlendMode.darken,
                ),
                onError: (exception, stackTrace) {
                  if (mounted) {
                    setState(() {
                      _hasError = true;
                    });
                  }
                },
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showArtwork) ...[avatarChild, const SizedBox(width: 16)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            albumTitle,
                            style: titleLargeTextStyle,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (displayYear != null && displayYear.isNotEmpty) ...[
                          const SizedBox(width: 4),
                          Text('•', style: titleLargeTextStyle),
                          const SizedBox(width: 4),
                          Text(
                            displayYear,
                            style: titleLargeTextStyle?.copyWith(
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.artistLabel,
                      style: Theme.of(
                        context,
                      ).textTheme.titleSmall?.copyWith(color: subtextColor),
                    ),
                    const SizedBox(height: 4),
                    BlocBuilder<PlayerBloc, PlayerViewState>(
                      buildWhen: (prev, curr) {
                        return prev.currentTrack?.id != curr.currentTrack?.id ||
                            prev.activeAlbumKey != curr.activeAlbumKey ||
                            prev.activeAlbumArtistKey !=
                                curr.activeAlbumArtistKey ||
                            prev.queue != curr.queue ||
                            prev.duration != curr.duration ||
                            (curr.currentTrack != null &&
                                prev.position.inSeconds !=
                                    curr.position.inSeconds);
                      },
                      builder: (context, playerState) {
                        final isAlbumPlaying =
                            playerState.activeAlbumKey == widget.albumKey &&
                            (playerState.activeAlbumArtistKey == null ||
                                widget.albumArtistKey.isEmpty ||
                                playerState.activeAlbumArtistKey ==
                                    widget.albumArtistKey);
                        final currentId = playerState.currentTrack?.id;
                        final hasQueue = playerState.queue.isNotEmpty;
                        final queueCount = hasQueue
                            ? playerState.queue.length
                            : widget.tracks.length;
                        final playingIndex = isAlbumPlaying && currentId != null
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
                          final remainingCount = queueCount - 1 - playingIndex;
                          int remainingMs = 0;
                          if (hasQueue) {
                            for (
                              int i = playingIndex + 1;
                              i < playerState.queue.length;
                              i++
                            ) {
                              remainingMs += playerState.queue[i].durationMs;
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
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: subtextColor),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _AlbumOptionsRow(
            tracks: widget.tracks,
            textColor: textColor,
            albumArtistKey: widget.albumArtistKey,
            albumKey: widget.albumKey,
            albumId: widget.albumId,
            isFavorite: widget.isFavorite,
            favoriteShowcaseKey: widget.favoriteShowcaseKey,
          ),
        ],
      ),
    );
  }
}

class _AlbumOptionsRow extends StatelessWidget {
  const _AlbumOptionsRow({
    required this.tracks,
    required this.textColor,
    required this.albumArtistKey,
    required this.albumKey,
    this.albumId,
    this.isFavorite = false,
    this.favoriteShowcaseKey,
  });

  final List<TrackOverview> tracks;
  final Color textColor;
  final String albumArtistKey;
  final String albumKey;
  final String? albumId;
  final bool isFavorite;
  final GlobalKey? favoriteShowcaseKey;

  @override
  Widget build(BuildContext context) {
    final isPlaying = context.select<PlayerBloc, bool>(
      (b) => b.state.isPlaying,
    );
    final shuffleEnabled = context.select<PlayerBloc, bool>(
      (b) => b.state.shuffleEnabled,
    );
    final isAlbumPlaying = context.select<PlayerBloc, bool>(
      (b) =>
          b.state.activeAlbumArtistKey == albumArtistKey &&
          b.state.activeAlbumKey == albumKey,
    );
    final l10n = AppLocalizations.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Shuffle Toggle
        IconButton(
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

        // Play / Pause Album
        IconButton(
          iconSize: 44,
          tooltip: (isPlaying && isAlbumPlaying) ? l10n.pause : l10n.play,
          icon: Icon(
            (isPlaying && isAlbumPlaying)
                ? Icons.pause_circle_filled
                : Icons.play_circle_filled,
            color: Theme.of(context).colorScheme.primary,
          ),
          onPressed: tracks.isEmpty
              ? null
              : () async {
                  if (isAlbumPlaying) {
                    context.read<PlayerBloc>().add(
                      const PlayerPlayPauseToggled(),
                    );
                    return;
                  }
                  final fullTracks = await _hydrate(tracks);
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
                        activeAlbumArtistKey: albumArtistKey,
                        activeAlbumKey: albumKey,
                      ),
                    );
                  } else {
                    context.read<PlayerBloc>().add(
                      PlayerPlayTracks(
                        fullTracks,
                        startIndex: 0,
                        activeAlbumArtistKey: albumArtistKey,
                        activeAlbumKey: albumKey,
                      ),
                    );
                  }
                },
        ),

        // Favorite Album Toggle
        if (albumId != null)
          () {
            final favButton = FavoriteButton(
              key: const Key('album_header_favorite_button'),
              isFavorite: isFavorite,
              unselectedColor: textColor.withValues(alpha: 0.6),
              tooltip: isFavorite
                  ? l10n.removeFromFavorites
                  : l10n.addToFavorites,
              onToggle: () {
                context.read<LibraryBloc>().add(
                  LibraryAlbumFavoriteToggled(albumId!),
                );
              },
            );
            if (favoriteShowcaseKey == null) return favButton;
            return AppShowcase(
              showcaseKey: favoriteShowcaseKey!,
              title: l10n.favorite,
              description: l10n.showcaseAlbumFavoriteDesc,
              child: favButton,
            );
          }(),
      ],
    );
  }
}

/// Preview of AlbumTracksPage UI structure.
@PagePreview(name: 'AlbumTracksPage Preview')
Widget albumTracksPagePreview() {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Album: Midnight City'),
      actions: [
        IconButton(icon: const Icon(Icons.play_arrow), onPressed: () {}),
        IconButton(icon: const Icon(Icons.shuffle), onPressed: () {}),
      ],
    ),
    body: ListView.builder(
      itemCount: 4,
      itemBuilder: (context, index) => ListTile(
        leading: Text(
          '${index + 1}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        title: Text('Track ${index + 1} Title'),
        subtitle: const Text('M83'),
        trailing: const Text('3:45'),
      ),
    ),
  );
}
