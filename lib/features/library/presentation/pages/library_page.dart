// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';
import 'package:collection/collection.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/core/presentation/widgets/crop_position_dialog.dart';
import 'package:ember_audio/core/presentation/widgets/track_options_bottom_sheet.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:ember_audio/core/presentation/haptic_long_press.dart';
import 'package:ember_audio/core/presentation/track_offload_helper.dart';
import 'package:ember_audio/core/presentation/widgets/alphabet_scroll_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:ember_audio/core/utils/locale_collator.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/pages/artist_albums_page.dart';
import 'package:ember_audio/features/library/presentation/pages/album_tracks_page.dart';
import 'package:ember_audio/features/library/presentation/widgets/library_import_progress_banner.dart';
import 'package:ember_audio/features/library/presentation/widgets/multi_select_app_bar.dart';
import 'package:ember_audio/features/library/presentation/widgets/slidable_tile.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/widgets/playlist_select_sheet.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_visibility_service.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/mixtape/presentation/pages/mixtape_action_page.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/database/app_database.dart'
    hide Track, Playlist, DownloadJob;
import 'package:ember_audio/features/library/data/artist_metadata_sync.dart';

import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/playlists/presentation/pages/playlist_detail_page.dart';
import 'package:ember_audio/core/presentation/widgets/favorites_artwork.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_bloc.dart';
import 'package:ember_audio/features/rss_feeds/presentation/bloc/rss_feed_event.dart';
import 'package:ember_audio/features/rss_feeds/presentation/widgets/add_rss_feed_dialog.dart';
import 'package:ember_audio/features/rss_feeds/presentation/widgets/rss_feeds_tab_view.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

/// Library browser: Artists → Albums → Songs.
class LibraryPage extends StatefulWidget {
  /// Creates the library page.
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage>
    with SingleTickerProviderStateMixin {
  bool _isSelectionMode = false;
  bool _isPickingFile = false;
  final Set<String> _selectedArtists = {};
  final Set<String> _selectedAlbums = {};
  List<AlbumOverview> _lastFilteredAlbums = const [];
  List<Track> _selectedArtistTracks = const [];
  int _selectionQueryId = 0;
  String _artistQuery = '';
  bool _showFilters = false;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ScrollController _rssScrollController = ScrollController();
  final Map<String, int> _artistImageVersions = {};
  late final TabController _tabController;

  final GlobalKey _libraryTabsKey = GlobalKey();
  final GlobalKey _libraryFilterKey = GlobalKey();
  final GlobalKey _libraryMixtapeKey = GlobalKey();
  final GlobalKey _libraryImportKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    _scrollController.dispose();
    _rssScrollController.dispose();
    super.dispose();
  }

  Future<void> _addRssFeed(BuildContext context) async {
    final result = await AddRssFeedDialog.show(context);
    if (result != null && result.url.isNotEmpty && context.mounted) {
      context.read<RssFeedBloc>().add(
        RssFeedAddRequested(
          result.url,
          autoDownloadEnabled: result.autoDownloadEnabled,
          notificationsEnabled: result.notificationsEnabled,
        ),
      );
    }
  }

  void _exitSelectionMode() {
    _selectionQueryId++;
    setState(() {
      _isSelectionMode = false;
      _selectedArtists.clear();
      _selectedAlbums.clear();
      _selectedArtistTracks = const [];
    });
  }

  void _toggleSelection(String artist) {
    setState(() {
      if (_selectedArtists.contains(artist)) {
        _selectedArtists.remove(artist);
        if (_selectedArtists.isEmpty) {
          _isSelectionMode = false;
          _selectedArtistTracks = const [];
        }
      } else {
        _selectedArtists.add(artist);
      }
    });
    _refreshSelectedArtistTracks();
  }

  String _albumSelectionKey(AlbumOverview album) {
    final id = album.id.trim();
    return (id.isNotEmpty && id != 'unknown') ? id : album.title;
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

  void _toggleAlbumSelection(String albumKey) {
    setState(() {
      if (_selectedAlbums.contains(albumKey)) {
        _selectedAlbums.remove(albumKey);
        if (_selectedAlbums.isEmpty) {
          _isSelectionMode = false;
          _selectedArtistTracks = const [];
        }
      } else {
        _selectedAlbums.add(albumKey);
      }
    });
    _refreshSelectedArtistTracks();
  }

  Future<void> _refreshSelectedArtistTracks() async {
    final queryId = ++_selectionQueryId;
    if (_selectedArtists.isEmpty && _selectedAlbums.isEmpty) {
      if (mounted) {
        setState(() {
          _selectedArtistTracks = const [];
        });
      }
      return;
    }
    try {
      final tracks = await _tracksForSelected();
      if (!mounted || queryId != _selectionQueryId) return;
      setState(() {
        _selectedArtistTracks = tracks;
      });
    } catch (_) {}
  }

  List<Track> _applyDownloadedFilter(List<Track> tracks, bool downloadedOnly) {
    if (!downloadedOnly) return tracks;
    return tracks.where((t) => !t.isRemote).toList();
  }

  Future<List<Track>> _tracksForSelected() async {
    final repo = getIt<LibraryRepository>();
    final downloadedOnly =
        mounted && context.read<LibraryBloc>().state.downloadedOnly;
    if (_selectedArtists.isNotEmpty) {
      final res = await repo.getTracksForArtists(_selectedArtists.toList());
      return res.fold(
        onFailure: (_) => const <Track>[],
        onSuccess: (tracks) => _applyDownloadedFilter(tracks, downloadedOnly),
      );
    }
    if (_selectedAlbums.isNotEmpty) {
      final allTracks = <Track>[];
      for (final albumKey in _selectedAlbums) {
        final overview = _lastFilteredAlbums.firstWhereOrNull(
          (a) => _albumSelectionKey(a) == albumKey,
        );
        final artist = overview?.artistName ?? '';
        final queryAlbum = overview != null
            ? _albumSelectionKey(overview)
            : albumKey;
        final res = await repo.getTracksForAlbum(artist, queryAlbum);
        res.fold(
          onFailure: (_) {},
          onSuccess: (tracks) =>
              allTracks.addAll(_applyDownloadedFilter(tracks, downloadedOnly)),
        );
      }
      return allTracks;
    }
    return const [];
  }

  Future<void> _uploadArtistImage(BuildContext context, String artist) async {
    final l10n = AppLocalizations.of(context);
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.image);
      if (result == null || result.files.single.path == null) return;
      final source = File(result.files.single.path!);

      if (!context.mounted) return;
      final cropped = await CropPositionDialog.show(
        context,
        imageFile: source,
        shape: CropShape.circle,
      );
      if (cropped != null) {
        await cropped.copy(source.path);
      }

      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(docs.path, 'artists'));
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final safeName = AppPathResolver.safeArtistName(artist);
      final destFile = File(p.join(dir.path, '$safeName.jpg'));
      if (await destFile.exists()) {
        await FileImage(destFile).evict();
      }
      await source.copy(destFile.path);
      await FileImage(destFile).evict();
      setState(() {
        _artistImageVersions[artist] = (_artistImageVersions[artist] ?? 0) + 1;
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.artistImageUploaded(artist))),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToUploadImage(e.toString()))),
        );
      }
    }
  }

  Future<void> _removeArtistImage(BuildContext context, String artist) async {
    final l10n = AppLocalizations.of(context);
    try {
      final docs = await getApplicationDocumentsDirectory();
      final safeName = AppPathResolver.safeArtistName(artist);
      final destFile = File(p.join(docs.path, 'artists', '$safeName.jpg'));
      if (await destFile.exists()) {
        await FileImage(destFile).evict();
        await destFile.delete();
      }
      setState(() {
        _artistImageVersions[artist] = (_artistImageVersions[artist] ?? 0) + 1;
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.artistImageRemoved(artist))),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToRemoveImage(e.toString()))),
        );
      }
    }
  }

  Future<List<Track>> _tracksForArtistFiltered(
    String artist,
    bool downloadedOnly,
  ) async {
    final repo = getIt<LibraryRepository>();
    try {
      final res = await repo.getTracksForArtists([artist]);
      final tracks = res.fold<List<Track>>(
        onFailure: (_) => const <Track>[],
        onSuccess: (tracks) => _applyDownloadedFilter(tracks, downloadedOnly),
      );
      return tracks;
    } catch (_) {
      try {
        final res = await repo.getTracksForArtist(artist);
        final tracks = res.fold<List<Track>>(
          onFailure: (_) => const <Track>[],
          onSuccess: (tracks) => _applyDownloadedFilter(tracks, downloadedOnly),
        );
        return tracks;
      } catch (_) {
        return const <Track>[];
      }
    }
  }

  void _showArtistOptions(BuildContext context, String artist) async {
    final l10n = AppLocalizations.of(context);
    final downloadedOnly = context.read<LibraryBloc>().state.downloadedOnly;
    final docs = await getApplicationDocumentsDirectory();
    final safeName = AppPathResolver.safeArtistName(artist);
    final destFile = File(p.join(docs.path, 'artists', '$safeName.jpg'));
    final hasCustomImage = await destFile.exists();

    final db = getIt<AppDatabase>();
    final metadata = await (db.select(
      db.artistMetadata,
    )..where((m) => m.artistName.equals(artist))).getSingleOrNull();
    final hasLinkedUrl =
        metadata != null &&
        metadata.linkUrl != null &&
        metadata.linkUrl!.isNotEmpty;

    final artistTracks = await _tracksForArtistFiltered(artist, downloadedOnly);
    if (!context.mounted) return;

    List<DownloadJob> remoteJobs = const [];
    try {
      remoteJobs = context.read<RemoteBloc>().state.jobs;
    } catch (_) {}
    final hasDownloadableTracks = artistTracks.any(
      (t) => isRemoteTrackDownloadable(t.remoteDetails, remoteJobs),
    );
    final hasOffloadableTracks = artistTracks.any(
      (t) => canOffloadTrack(
        path: t.path,
        remotePath: t.remotePath,
        isPodcast: t.isPodcast,
        jobs: remoteJobs,
      ),
    );

    final isArtistHiddenFromMixtape = MixtapeVisibilityService.shared
        .isArtistHidden(artist);

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0).scaled(context),
                  child: Text(
                    artist,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (hasDownloadableTracks)
                  ListTile(
                    leading: const Icon(Icons.cloud_download),
                    title: Text(l10n.download),
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      if (!context.mounted || artistTracks.isEmpty) return;
                      RemoteBloc? remoteBloc;
                      try {
                        remoteBloc = context.read<RemoteBloc>();
                      } catch (_) {}
                      if (remoteBloc == null) return;
                      final jobs = remoteBloc.state.jobs;
                      var count = 0;
                      for (final track in artistTracks) {
                        final details = track.remoteDetails;
                        if (details == null ||
                            !isRemoteTrackDownloadable(details, jobs)) {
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
                      if (context.mounted && count > 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.enqueuedFilesCount(count)),
                          ),
                        );
                      }
                    },
                  ),
                if (hasOffloadableTracks)
                  ListTile(
                    leading: const Icon(Icons.file_download_off_outlined),
                    title: Text(l10n.offload),
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      if (!context.mounted || artistTracks.isEmpty) return;
                      List<DownloadJob> jobs = const [];
                      try {
                        jobs = context.read<RemoteBloc>().state.jobs;
                      } catch (_) {}
                      final offloadIds = artistTracks
                          .where(
                            (t) => canOffloadTrack(
                              path: t.path,
                              remotePath: t.remotePath,
                              isPodcast: t.isPodcast,
                              jobs: jobs,
                            ),
                          )
                          .map((t) => t.id)
                          .toList(growable: false);
                      if (offloadIds.isNotEmpty) {
                        await offloadTracksWithFeedback(
                          context,
                          trackIds: offloadIds,
                        );
                      }
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.queue_music),
                  title: Text(l10n.queueArtist),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final tracks = artistTracks.isNotEmpty
                        ? artistTracks
                        : await _tracksForArtistFiltered(
                            artist,
                            downloadedOnly,
                          );
                    if (context.mounted && tracks.isNotEmpty) {
                      context.read<PlayerBloc>().add(PlayerPlayNext(tracks));
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.playlist_add),
                  title: Text(l10n.addToPlaylist),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final tracks = artistTracks.isNotEmpty
                        ? artistTracks
                        : await _tracksForArtistFiltered(
                            artist,
                            downloadedOnly,
                          );
                    if (context.mounted && tracks.isNotEmpty) {
                      PlaylistSelectSheet.show(
                        context,
                        tracks.map((t) => t.id).toList(),
                      );
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.image_outlined),
                  title: Text(l10n.uploadArtistImage),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await _uploadArtistImage(context, artist);
                  },
                ),
                if (hasCustomImage)
                  ListTile(
                    leading: const Icon(Icons.image_not_supported_outlined),
                    title: Text(l10n.removeArtistImage),
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      await _removeArtistImage(context, artist);
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.link),
                  title: Text(
                    hasLinkedUrl
                        ? l10n.changeLinkedWebsite
                        : l10n.linkArtistWebsite,
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    final effectiveUrl =
                        (metadata?.linkUrl?.contains('last.fm') ?? false)
                        ? 'https://en.wikipedia.org/wiki/${Uri.encodeComponent(artist.trim().replaceAll(' ', '_'))}'
                        : metadata?.linkUrl;
                    _showLinkUrlDialog(
                      context,
                      artist,
                      currentUrl: effectiveUrl,
                    );
                  },
                ),
                if (hasLinkedUrl)
                  ListTile(
                    leading: const Icon(Icons.refresh),
                    title: Text(l10n.refreshArtistInfo),
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      await _refreshArtistInfo(context, artist);
                    },
                  ),
                ListTile(
                  key: const Key('artist_options_mixtape_visibility_tile'),
                  leading: Icon(
                    isArtistHiddenFromMixtape
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  title: Text(
                    isArtistHiddenFromMixtape
                        ? l10n.unhideFromMixtapeSearch
                        : l10n.hideFromMixtapeSearch,
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final nowHidden = await MixtapeVisibilityService.shared
                        .toggleArtistHidden(artist);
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
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.check_box_outlined),
                  title: Text(l10n.select),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() {
                      _isSelectionMode = true;
                      _toggleSelection(artist);
                    });
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: Colors.orange,
                  ),
                  title: Text(
                    l10n.trashTracks,
                    style: const TextStyle(color: Colors.orange),
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final tracks = artistTracks.isNotEmpty
                        ? artistTracks
                        : await _tracksForArtistFiltered(
                            artist,
                            downloadedOnly,
                          );
                    if (context.mounted && tracks.isNotEmpty) {
                      context.read<LibraryBloc>().add(
                        LibraryTracksTrashed(
                          tracks.map((t) => t.id).toList(growable: false),
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.trashedTracks(tracks.length)),
                        ),
                      );
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: Colors.red),
                  title: Text(
                    l10n.delete,
                    style: const TextStyle(color: Colors.red),
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final tracks = artistTracks.isNotEmpty
                        ? artistTracks
                        : await _tracksForArtistFiltered(
                            artist,
                            downloadedOnly,
                          );
                    if (!context.mounted || tracks.isEmpty) return;
                    await confirmAndDeleteTracks(
                      context,
                      trackIds: tracks.map((t) => t.id).toList(growable: false),
                      libraryBloc: context.read<LibraryBloc>(),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLinkUrlDialog(
    BuildContext context,
    String artist, {
    String? currentUrl,
  }) {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: currentUrl);
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.linkArtistTitle(artist)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.linkArtistPrompt),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: l10n.urlOrMbidLabel,
                  hintText: l10n.urlOrMbidHint,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () async {
                final url = controller.text.trim();
                Navigator.pop(dialogContext);
                if (url.isEmpty) return;

                if (!context.mounted) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(l10n.linkingArtistInfo)));

                final error = await ArtistMetadataSync.linkArtist(artist, url);
                if (!context.mounted) return;
                if (error != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.errorLinkingArtist(error))),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.successfullyLinkedArtist)),
                  );
                  setState(() {
                    _artistImageVersions[artist] =
                        (_artistImageVersions[artist] ?? 0) + 1;
                  });
                }
              },
              child: Text(l10n.link),
            ),
          ],
        );
      },
    );
  }

  Future<void> _refreshArtistInfo(BuildContext context, String artist) async {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.refreshingArtistInfo)));
    final error = await ArtistMetadataSync.refreshArtist(artist);
    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorRefreshingArtist(error))),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.successfullyRefreshedArtist)));
      setState(() {
        _artistImageVersions[artist] = (_artistImageVersions[artist] ?? 0) + 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activeScrollController = _tabController.index == 0
        ? _scrollController
        : _rssScrollController;

    return PrimaryScrollController(
      controller: activeScrollController,
      child: AppShowcaseWrapper(
        pageKey: AppShowcaseKeys.library,
        showcaseKeys: [
          _libraryTabsKey,
          _libraryFilterKey,
          _libraryMixtapeKey,
          _libraryImportKey,
        ],
        builder: (showcaseContext) => BlocConsumer<LibraryBloc, LibraryState>(
          listenWhen: (previous, current) =>
              previous.isImporting && !current.isImporting,
          listener: (context, state) {
            if (state.errorMessage == null || state.errorMessage!.isEmpty) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.importCompleted)));
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state.isLoading) {
              return Scaffold(
                appBar: AppBar(title: Text(l10n.navLibrary)),
                body: const Center(child: CircularProgressIndicator()),
              );
            }

            final isAlbumGrouping = context.select<SettingsBloc, bool>(
              (b) =>
                  b.state.settings.libraryGrouping == LibraryGroupingMode.album,
            );
            final artists = state.artistOverviews;
            final albums = state.albumOverviews;

            final hasActiveTrack = context.select<PlayerBloc, bool>(
              (b) => b.state.currentTrack != null,
            );
            final showArtwork = context.select<SettingsBloc, bool>(
              (b) => b.state.settings.showListArtwork,
            );
            final layoutMode = context.select<SettingsBloc, LayoutMode>(
              (b) => b.state.settings.layoutMode,
            );

            // Apply filters, then locale-aware UCA sort for the alphabet scrollbar.
            final collator = LocaleCollator.of(context);
            final filteredArtists = artists.where((artistOverview) {
              if (_artistQuery.isNotEmpty &&
                  !artistOverview.name.toLowerCase().contains(
                    _artistQuery.toLowerCase(),
                  )) {
                return false;
              }
              return true;
            }).toList()..sort((a, b) => collator.compareMedia(a.name, b.name));

            final filteredAlbums =
                albums.where((albumOverview) {
                  if (_artistQuery.isNotEmpty) {
                    final q = _artistQuery.toLowerCase();
                    final matchesTitle = albumOverview.title
                        .toLowerCase()
                        .contains(q);
                    final matchesArtist = albumOverview.artistName
                        .toLowerCase()
                        .contains(q);
                    if (!matchesTitle && !matchesArtist) return false;
                  }
                  return true;
                }).toList()..sort((a, b) {
                  final titleCmp = collator.compareMedia(a.title, b.title);
                  if (titleCmp != 0) return titleCmp;
                  final yearCmp = (a.year ?? 9999).compareTo(b.year ?? 9999);
                  if (yearCmp != 0) return yearCmp;
                  final mbCmp = (a.musicBrainzId ?? '').compareTo(
                    b.musicBrainzId ?? '',
                  );
                  if (mbCmp != 0) return mbCmp;
                  return a.id.compareTo(b.id);
                });

            _lastFilteredAlbums = filteredAlbums;

            final isAllSelected = isAlbumGrouping
                ? (_selectedAlbums.isNotEmpty &&
                      _selectedAlbums.length == filteredAlbums.length)
                : (_selectedArtists.isNotEmpty &&
                      _selectedArtists.length == filteredArtists.length);

            final selectedCount = isAlbumGrouping
                ? _selectedAlbums.length
                : _selectedArtists.length;

            final appBar = _isSelectionMode
                ? MultiSelectAppBar(
                    selectedCount: selectedCount,
                    onClose: _exitSelectionMode,
                    isAllSelected: isAllSelected,
                    onToggleSelectAll: () {
                      setState(() {
                        if (isAlbumGrouping) {
                          if (isAllSelected) {
                            _selectedAlbums.clear();
                            _isSelectionMode = false;
                            _selectedArtistTracks = const [];
                          } else {
                            _selectedAlbums.addAll(
                              filteredAlbums.map(_albumSelectionKey),
                            );
                          }
                        } else {
                          if (isAllSelected) {
                            _selectedArtists.clear();
                            _isSelectionMode = false;
                            _selectedArtistTracks = const [];
                          } else {
                            _selectedArtists.addAll(
                              filteredArtists.map((a) => a.name),
                            );
                          }
                        }
                      });
                      _refreshSelectedArtistTracks();
                    },
                    actions: [
                      PopupMenuButton<String>(
                        key: const Key('library_multi_select_menu'),
                        icon: const Icon(Icons.more_vert),
                        onSelected: (value) async {
                          if (value == 'favorite' && isAlbumGrouping) {
                            final selectedValidAlbums = filteredAlbums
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
                            final tracks = await _tracksForSelected();
                            if (!context.mounted) return;
                            final remoteBloc = context.read<RemoteBloc>();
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
                            final tracks = _selectedArtistTracks.isNotEmpty
                                ? _selectedArtistTracks
                                : await _tracksForSelected();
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
                            final tracks = await _tracksForSelected();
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
                            final tracks = await _tracksForSelected();
                            if (context.mounted) {
                              PlaylistSelectSheet.show(
                                context,
                                tracks.map((t) => t.id).toList(),
                              );
                              _exitSelectionMode();
                            }
                          } else if (value == 'toggle_mixtape_visibility') {
                            if (isAlbumGrouping) {
                              final selectedAlbumsList = filteredAlbums
                                  .where(
                                    (a) => _selectedAlbums.contains(
                                      _albumSelectionKey(a),
                                    ),
                                  )
                                  .map(
                                    (a) =>
                                        (artist: a.artistName, album: a.title),
                                  )
                                  .toList(growable: false);
                              final allHidden =
                                  selectedAlbumsList.isNotEmpty &&
                                  selectedAlbumsList.every(
                                    (a) => MixtapeVisibilityService.shared
                                        .isAlbumHidden(
                                          artist: a.artist,
                                          album: a.album,
                                        ),
                                  );
                              final nextHidden = !allHidden;
                              await MixtapeVisibilityService.shared
                                  .setAlbumsHidden(
                                    selectedAlbumsList,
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
                            } else {
                              final selectedArtistsList = _selectedArtists
                                  .toList(growable: false);
                              final allHidden =
                                  selectedArtistsList.isNotEmpty &&
                                  selectedArtistsList.every(
                                    MixtapeVisibilityService
                                        .shared
                                        .isArtistHidden,
                                  );
                              final nextHidden = !allHidden;
                              await MixtapeVisibilityService.shared
                                  .setArtistsHidden(
                                    selectedArtistsList,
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
                            }
                          } else if (value == 'trash') {
                            final tracks = await _tracksForSelected();
                            if (context.mounted) {
                              context.read<LibraryBloc>().add(
                                LibraryTracksTrashed(
                                  tracks.map((t) => t.id).toList(),
                                ),
                              );
                              _exitSelectionMode();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    l10n.trashedTracks(tracks.length),
                                  ),
                                ),
                              );
                            }
                          } else if (value == 'delete') {
                            // Show the confirmation dialog immediately to avoid
                            // the perceived delay caused by awaiting the DB fetch
                            // before the dialog appears.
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
                            final tracks = await _tracksForSelected();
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
                          List<DownloadJob> remoteJobs = const [];
                          try {
                            remoteJobs = context.read<RemoteBloc>().state.jobs;
                          } catch (_) {}
                          final hasRemoteTracks = _selectedArtistTracks.any(
                            (t) => isRemoteTrackDownloadable(
                              t.remoteDetails,
                              remoteJobs,
                            ),
                          );
                          final hasOffloadableTracks = _selectedArtistTracks
                              .any(
                                (t) => canOffloadTrack(
                                  path: t.path,
                                  remotePath: t.remotePath,
                                  isPodcast: t.isPodcast,
                                  jobs: remoteJobs,
                                ),
                              );
                          final selectedValidAlbums = isAlbumGrouping
                              ? filteredAlbums
                                    .where(
                                      (a) =>
                                          _selectedAlbums.contains(
                                            _albumSelectionKey(a),
                                          ) &&
                                          a.id.isNotEmpty &&
                                          a.id != 'unknown',
                                    )
                                    .toList(growable: false)
                              : const <AlbumOverview>[];
                          final isAllAlbumsFavorite =
                              selectedValidAlbums.isNotEmpty &&
                              selectedValidAlbums.every((a) => a.isFavorite);
                          final isAllHiddenFromMixtape = isAlbumGrouping
                              ? (_selectedAlbums.isNotEmpty &&
                                    filteredAlbums
                                        .where(
                                          (a) => _selectedAlbums.contains(
                                            _albumSelectionKey(a),
                                          ),
                                        )
                                        .every(
                                          (a) => MixtapeVisibilityService.shared
                                              .isAlbumHidden(
                                                artist: a.artistName,
                                                album: a.title,
                                              ),
                                        ))
                              : (_selectedArtists.isNotEmpty &&
                                    _selectedArtists.every(
                                      MixtapeVisibilityService
                                          .shared
                                          .isArtistHidden,
                                    ));
                          return [
                            if (isAlbumGrouping &&
                                selectedValidAlbums.isNotEmpty)
                              PopupMenuItem<String>(
                                key: const Key('library_albums_menu_favorite'),
                                value: 'favorite',
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                      isAllAlbumsFavorite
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
                                        isAllAlbumsFavorite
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
                              value: 'trash',
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.delete_outline,
                                    color: Colors.orange,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    l10n.trash,
                                    style: const TextStyle(
                                      color: Colors.orange,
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
                                    Icons.delete_forever,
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
                    title: Text(
                      l10n.navLibrary,
                      softWrap: true,
                      overflow: TextOverflow.clip,
                    ),
                    bottom: PreferredSize(
                      preferredSize: const Size.fromHeight(kToolbarHeight),
                      child: AppShowcase(
                        showcaseKey: _libraryTabsKey,
                        title: l10n.navLibrary,
                        description: l10n.showcaseLibraryTabsDesc,
                        child: TabBar(
                          controller: _tabController,
                          isScrollable: true,
                          tabAlignment: TabAlignment.center,
                          tabs: [
                            Tab(
                              child: MediaQuery.withClampedTextScaling(
                                maxScaleFactor: 1.25,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(l10n.tabMusic),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.music_note),
                                  ],
                                ),
                              ),
                            ),
                            Tab(
                              child: MediaQuery.withClampedTextScaling(
                                maxScaleFactor: 1.25,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(l10n.tabRssFeeds),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.rss_feed),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    actions: [
                      if (_tabController.index == 0)
                        AppShowcase(
                          showcaseKey: _libraryFilterKey,
                          title: l10n.toggleFilter,
                          description: l10n.showcaseFilterDesc,
                          child: IconButton(
                            tooltip: l10n.toggleFilter,
                            onPressed: () {
                              setState(() {
                                _showFilters = !_showFilters;
                              });
                            },
                            icon: Icon(
                              _showFilters
                                  ? Icons.filter_alt_off
                                  : Icons.filter_alt,
                              color:
                                  !_showFilters &&
                                      (_artistQuery.isNotEmpty ||
                                          state.downloadedOnly)
                                  ? Theme.of(context).colorScheme.primary
                                  : null,
                            ),
                          ),
                        ),
                      BlocBuilder<MixtapeBloc, MixtapeState>(
                        builder: (context, mixtapeState) {
                          final isInSession = mixtapeState.isInSession;
                          return AppShowcase(
                            showcaseKey: _libraryMixtapeKey,
                            title: l10n.mixtape,
                            description: l10n.showcaseLibraryMixtapeDesc,
                            child: IconButton(
                              icon: Icon(
                                isInSession
                                    ? Icons.connect_without_contact
                                    : Icons.connect_without_contact_outlined,
                                color: isInSession
                                    ? Theme.of(context).colorScheme.primary
                                    : null,
                              ),
                              tooltip: isInSession
                                  ? l10n.mixtapeActive
                                  : l10n.mixtape,
                              onPressed: () => MixtapeActionPage.show(context),
                            ),
                          );
                        },
                      ),
                      AppShowcase(
                        showcaseKey: _libraryImportKey,
                        title: _tabController.index == 1
                            ? l10n.addRssFeed
                            : l10n.importMedia,
                        description: l10n.showcaseImportMediaDesc,
                        child: IconButton(
                          tooltip: _tabController.index == 1
                              ? l10n.addRssFeed
                              : l10n.importMedia,
                          icon: Icon(
                            _tabController.index == 1
                                ? Icons.rss_feed
                                : Icons.library_add,
                          ),
                          onPressed: () {
                            if (_tabController.index == 1) {
                              _addRssFeed(context);
                            } else {
                              _importMedia(context);
                            }
                          },
                        ),
                      ),
                    ],
                  );

            return Scaffold(
              appBar: appBar,
              body: TabBarView(
                controller: _tabController,
                children: [
                  // Music Tab
                  (!state.downloadedOnly &&
                          !state.isFilterLoading &&
                          (isAlbumGrouping ? albums.isEmpty : artists.isEmpty))
                      ? Stack(
                          children: [
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.library_music_outlined,
                                      size: 72,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      state.isImporting
                                          ? l10n.importingMedia
                                          : l10n.emptyLibrary,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge,
                                    ),
                                    if (!state.isImporting) ...[
                                      const SizedBox(height: 24),
                                      ElevatedButton.icon(
                                        onPressed: () => _importMedia(context),
                                        icon: const Icon(Icons.library_add),
                                        label: Text(l10n.importFiles),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            if (state.isImporting)
                              Positioned(
                                left: 0,
                                right: 0,
                                top: 0,
                                child: LibraryImportProgressBanner(
                                  current: state.importCurrent,
                                  total: state.importTotal,
                                ),
                              ),
                          ],
                        )
                      : Column(
                          children: [
                            if (state.isImporting)
                              LibraryImportProgressBanner(
                                current: state.importCurrent,
                                total: state.importTotal,
                              ),
                            if (_showFilters)
                              Padding(
                                padding: const EdgeInsets.all(
                                  12.0,
                                ).scaled(context),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextField(
                                      controller: _searchController,
                                      onChanged: (val) =>
                                          setState(() => _artistQuery = val),
                                      decoration: InputDecoration(
                                        hintText: l10n.search,
                                        prefixIcon: const Icon(Icons.search),
                                        suffixIcon: _artistQuery.isNotEmpty
                                            ? IconButton(
                                                icon: const Icon(Icons.clear),
                                                tooltip: l10n.clear,
                                                onPressed: () {
                                                  _searchController.clear();
                                                  setState(() {
                                                    _artistQuery = '';
                                                  });
                                                },
                                              )
                                            : null,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            28,
                                          ),
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 16,
                                            ).scaled(context),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8.0,
                                      runSpacing: 4.0,
                                      children: [
                                        FilterChip(
                                          key: const Key(
                                            'library_downloaded_filter_chip',
                                          ),
                                          avatar: state.downloadedOnly
                                              ? null
                                              : const Icon(
                                                  Icons
                                                      .download_for_offline_outlined,
                                                  size: 18,
                                                ),
                                          label: Text(l10n.downloaded),
                                          selected: state.downloadedOnly,
                                          onSelected: (selected) {
                                            if (_isSelectionMode) {
                                              _exitSelectionMode();
                                            }
                                            context.read<LibraryBloc>().add(
                                              LibraryDownloadedOnlyChanged(
                                                selected,
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            const Divider(height: 1),
                            Expanded(
                              child: Stack(
                                children: [
                                  isAlbumGrouping
                                      ? (filteredAlbums.isEmpty
                                            ? (state.isFilterLoading
                                                  ? const Center(
                                                      child:
                                                          CircularProgressIndicator(),
                                                    )
                                                  : Center(
                                                      child: Text(
                                                        l10n.noAlbumsMatchFilter,
                                                      ),
                                                    ))
                                            : layoutMode == LayoutMode.tile
                                            ? _buildAlbumTileGrid(
                                                context: context,
                                                l10n: l10n,
                                                filteredAlbums: filteredAlbums,
                                                hasActiveTrack: hasActiveTrack,
                                              )
                                            : AlphabetScrollWrapper<
                                                AlbumOverview
                                              >(
                                                items: filteredAlbums,
                                                getItemName: (album) =>
                                                    album.title,
                                                scrollController:
                                                    _scrollController,
                                                itemHeight: 72.0,
                                                separatorHeight: 1.0,
                                                bottomPadding: context
                                                    .bottomBarSpacing(
                                                      hasActiveTrack:
                                                          hasActiveTrack,
                                                    ),
                                                child: ListView.separated(
                                                  controller: _scrollController,
                                                  padding: EdgeInsets.only(
                                                    bottom: context
                                                        .bottomBarSpacing(
                                                          hasActiveTrack:
                                                              hasActiveTrack,
                                                        ),
                                                  ),
                                                  itemCount:
                                                      filteredAlbums.length + 1,
                                                  separatorBuilder: (_, _) =>
                                                      const Divider(height: 1),
                                                  itemBuilder: (context, index) {
                                                    if (index ==
                                                        filteredAlbums.length) {
                                                      return Padding(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              vertical: 24,
                                                            ).scaled(context),
                                                        child: Center(
                                                          child: Text(
                                                            l10n.albumCount(
                                                              filteredAlbums
                                                                  .length,
                                                            ),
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
                                                    }
                                                    final album =
                                                        filteredAlbums[index];
                                                    final albumTitle =
                                                        album.title;
                                                    final albumKey =
                                                        _albumSelectionKey(
                                                          album,
                                                        );
                                                    final isSelected =
                                                        _selectedAlbums
                                                            .contains(albumKey);
                                                    final artworkPaths =
                                                        album.artworkPath !=
                                                            null
                                                        ? [album.artworkPath!]
                                                        : <String>[];
                                                    final subtitle =
                                                        _formatAlbumSubtitle(
                                                          album,
                                                          l10n,
                                                        );

                                                    final listTile = ListTile(
                                                      enableFeedback: false,
                                                      leading: _isSelectionMode
                                                          ? Checkbox(
                                                              value: isSelected,
                                                              onChanged: (_) =>
                                                                  _toggleAlbumSelection(
                                                                    albumKey,
                                                                  ),
                                                            )
                                                          : (showArtwork
                                                                ? AlbumPieArt(
                                                                    artworkPaths:
                                                                        artworkPaths,
                                                                  )
                                                                : null),
                                                      title: Text(albumTitle),
                                                      subtitle: Text(subtitle),
                                                      trailing: _isSelectionMode
                                                          ? null
                                                          : const Icon(
                                                              Icons
                                                                  .chevron_right,
                                                            ),
                                                      onTap: _isSelectionMode
                                                          ? () =>
                                                                _toggleAlbumSelection(
                                                                  albumKey,
                                                                )
                                                          : () => _openAlbum(
                                                              context,
                                                              album,
                                                            ),
                                                      onLongPress:
                                                          hapticLongPress(() {
                                                            setState(() {
                                                              _isSelectionMode =
                                                                  true;
                                                              _toggleAlbumSelection(
                                                                albumKey,
                                                              );
                                                            });
                                                          }),
                                                    );

                                                    if (_isSelectionMode) {
                                                      return listTile;
                                                    }

                                                    return SlidableTile(
                                                      onPlayNext: () async {
                                                        final res =
                                                            await getIt<
                                                                  LibraryRepository
                                                                >()
                                                                .getTracksForAlbum(
                                                                  album
                                                                      .artistName,
                                                                  albumKey,
                                                                );
                                                        res.fold(
                                                          onFailure: (_) {},
                                                          onSuccess: (tracks) {
                                                            final filtered =
                                                                _applyDownloadedFilter(
                                                                  tracks,
                                                                  state
                                                                      .downloadedOnly,
                                                                );
                                                            if (context
                                                                    .mounted &&
                                                                filtered
                                                                    .isNotEmpty) {
                                                              context
                                                                  .read<
                                                                    PlayerBloc
                                                                  >()
                                                                  .add(
                                                                    PlayerPlayNext(
                                                                      filtered,
                                                                    ),
                                                                  );
                                                            }
                                                          },
                                                        );
                                                      },
                                                      onTrash: () async {
                                                        final res =
                                                            await getIt<
                                                                  LibraryRepository
                                                                >()
                                                                .getTracksForAlbum(
                                                                  album
                                                                      .artistName,
                                                                  albumKey,
                                                                );
                                                        res.fold(
                                                          onFailure: (_) {},
                                                          onSuccess: (tracks) {
                                                            final filtered =
                                                                _applyDownloadedFilter(
                                                                  tracks,
                                                                  state
                                                                      .downloadedOnly,
                                                                );
                                                            if (context
                                                                    .mounted &&
                                                                filtered
                                                                    .isNotEmpty) {
                                                              final ids =
                                                                  filtered
                                                                      .map(
                                                                        (t) => t
                                                                            .id,
                                                                      )
                                                                      .toList();
                                                              context
                                                                  .read<
                                                                    LibraryBloc
                                                                  >()
                                                                  .add(
                                                                    LibraryTracksTrashed(
                                                                      ids,
                                                                    ),
                                                                  );
                                                            }
                                                          },
                                                        );
                                                      },
                                                      onDelete: () async {
                                                        final res =
                                                            await getIt<
                                                                  LibraryRepository
                                                                >()
                                                                .getTracksForAlbum(
                                                                  album
                                                                      .artistName,
                                                                  albumKey,
                                                                );
                                                        res.fold(
                                                          onFailure: (_) {},
                                                          onSuccess: (tracks) {
                                                            final filtered =
                                                                _applyDownloadedFilter(
                                                                  tracks,
                                                                  state
                                                                      .downloadedOnly,
                                                                );
                                                            if (context
                                                                    .mounted &&
                                                                filtered
                                                                    .isNotEmpty) {
                                                              final ids =
                                                                  filtered
                                                                      .map(
                                                                        (t) => t
                                                                            .id,
                                                                      )
                                                                      .toList();
                                                              context
                                                                  .read<
                                                                    LibraryBloc
                                                                  >()
                                                                  .add(
                                                                    LibraryTracksDeleted(
                                                                      ids,
                                                                    ),
                                                                  );
                                                            }
                                                          },
                                                        );
                                                      },
                                                      child: listTile,
                                                    );
                                                  },
                                                ),
                                              ))
                                      : (filteredArtists.isEmpty
                                            ? (state.isFilterLoading
                                                  ? const Center(
                                                      child:
                                                          CircularProgressIndicator(),
                                                    )
                                                  : Center(
                                                      child: Text(
                                                        l10n.noArtistsMatchFilter,
                                                      ),
                                                    ))
                                            : layoutMode == LayoutMode.tile
                                            ? _buildArtistTileGrid(
                                                context: context,
                                                l10n: l10n,
                                                filteredArtists:
                                                    filteredArtists,
                                                hasActiveTrack: hasActiveTrack,
                                              )
                                            : AlphabetScrollWrapper<
                                                ArtistOverview
                                              >(
                                                items: filteredArtists,
                                                getItemName: (artist) =>
                                                    artist.name,
                                                scrollController:
                                                    _scrollController,
                                                itemHeight: 72.0,
                                                separatorHeight: 1.0,
                                                bottomPadding: context
                                                    .bottomBarSpacing(
                                                      hasActiveTrack:
                                                          hasActiveTrack,
                                                    ),
                                                child: ListView.separated(
                                                  controller: _scrollController,
                                                  padding: EdgeInsets.only(
                                                    bottom: context
                                                        .bottomBarSpacing(
                                                          hasActiveTrack:
                                                              hasActiveTrack,
                                                        ),
                                                  ),
                                                  itemCount:
                                                      filteredArtists.length +
                                                      1 +
                                                      ((!_isSelectionMode &&
                                                              _artistQuery
                                                                  .isEmpty &&
                                                              !state
                                                                  .downloadedOnly)
                                                          ? 1
                                                          : 0),
                                                  separatorBuilder: (_, _) =>
                                                      const Divider(height: 1),
                                                  itemBuilder: (context, index) {
                                                    final showFavoritesPin =
                                                        !_isSelectionMode &&
                                                        _artistQuery.isEmpty &&
                                                        !state.downloadedOnly;
                                                    if (showFavoritesPin &&
                                                        index == 0) {
                                                      return ListTile(
                                                        leading:
                                                            const FavoritesArtwork(
                                                              size: 40,
                                                              isCircle: true,
                                                            ),
                                                        title: Text(
                                                          l10n.favorites,
                                                          style:
                                                              const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                        ),
                                                        subtitle: Text(
                                                          l10n.favoritesDescription,
                                                        ),
                                                        trailing: const Icon(
                                                          Icons.chevron_right,
                                                        ),
                                                        onTap: () =>
                                                            _openFavoritesPlaylist(
                                                              context,
                                                            ),
                                                      );
                                                    }
                                                    final adjustedIndex =
                                                        showFavoritesPin
                                                        ? index - 1
                                                        : index;

                                                    if (adjustedIndex ==
                                                        filteredArtists
                                                            .length) {
                                                      return Padding(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              vertical: 24,
                                                            ).scaled(context),
                                                        child: Center(
                                                          child: Text(
                                                            l10n.artistCount(
                                                              filteredArtists
                                                                  .length,
                                                            ),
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
                                                    }
                                                    final artistOverview =
                                                        filteredArtists[adjustedIndex];
                                                    final artist =
                                                        artistOverview.name;
                                                    final albumCount =
                                                        artistOverview
                                                            .albumCount;
                                                    final songCount =
                                                        artistOverview
                                                            .trackCount;

                                                    final isSelected =
                                                        _selectedArtists
                                                            .contains(artist);

                                                    final listTile = ListTile(
                                                      enableFeedback: false,
                                                      leading: _isSelectionMode
                                                          ? Checkbox(
                                                              value: isSelected,
                                                              onChanged: (_) =>
                                                                  _toggleSelection(
                                                                    artist,
                                                                  ),
                                                            )
                                                          : (showArtwork
                                                                ? _ArtistAvatar(
                                                                    key: ValueKey(
                                                                      '${artist}_${_artistImageVersions[artist] ?? 0}',
                                                                    ),
                                                                    artist:
                                                                        artist,
                                                                    picturePath:
                                                                        artistOverview
                                                                            .picturePath,
                                                                  )
                                                                : null),
                                                      title: Text(artist),
                                                      subtitle: Text(
                                                        '${l10n.albumCount(albumCount)} · ${l10n.songCount(songCount)}',
                                                      ),
                                                      trailing: _isSelectionMode
                                                          ? null
                                                          : const Icon(
                                                              Icons
                                                                  .chevron_right,
                                                            ),
                                                      onTap: _isSelectionMode
                                                          ? () =>
                                                                _toggleSelection(
                                                                  artist,
                                                                )
                                                          : () => _openArtist(
                                                              context,
                                                              artistOverview,
                                                            ),
                                                      onLongPress:
                                                          hapticLongPress(() {
                                                            _showArtistOptions(
                                                              context,
                                                              artist,
                                                            );
                                                          }),
                                                    );

                                                    if (_isSelectionMode) {
                                                      return listTile;
                                                    }

                                                    return SlidableTile(
                                                      onPlayNext: () async {
                                                        final res =
                                                            await getIt<
                                                                  LibraryRepository
                                                                >()
                                                                .getTracksForArtist(
                                                                  artist,
                                                                );
                                                        res.fold(
                                                          onFailure: (_) {},
                                                          onSuccess: (tracks) {
                                                            final filtered =
                                                                _applyDownloadedFilter(
                                                                  tracks,
                                                                  state
                                                                      .downloadedOnly,
                                                                );
                                                            if (context
                                                                    .mounted &&
                                                                filtered
                                                                    .isNotEmpty) {
                                                              context
                                                                  .read<
                                                                    PlayerBloc
                                                                  >()
                                                                  .add(
                                                                    PlayerPlayNext(
                                                                      filtered,
                                                                    ),
                                                                  );
                                                            }
                                                          },
                                                        );
                                                      },
                                                      onTrash: () async {
                                                        final res =
                                                            await getIt<
                                                                  LibraryRepository
                                                                >()
                                                                .getTracksForArtist(
                                                                  artist,
                                                                );
                                                        res.fold(
                                                          onFailure: (_) {},
                                                          onSuccess: (tracks) {
                                                            final filtered =
                                                                _applyDownloadedFilter(
                                                                  tracks,
                                                                  state
                                                                      .downloadedOnly,
                                                                );
                                                            if (context
                                                                    .mounted &&
                                                                filtered
                                                                    .isNotEmpty) {
                                                              final ids =
                                                                  filtered
                                                                      .map(
                                                                        (t) => t
                                                                            .id,
                                                                      )
                                                                      .toList();
                                                              context
                                                                  .read<
                                                                    LibraryBloc
                                                                  >()
                                                                  .add(
                                                                    LibraryTracksTrashed(
                                                                      ids,
                                                                    ),
                                                                  );
                                                            }
                                                          },
                                                        );
                                                      },
                                                      onDelete: () async {
                                                        final res =
                                                            await getIt<
                                                                  LibraryRepository
                                                                >()
                                                                .getTracksForArtist(
                                                                  artist,
                                                                );
                                                        res.fold(
                                                          onFailure: (_) {},
                                                          onSuccess: (tracks) {
                                                            final filtered =
                                                                _applyDownloadedFilter(
                                                                  tracks,
                                                                  state
                                                                      .downloadedOnly,
                                                                );
                                                            if (context
                                                                    .mounted &&
                                                                filtered
                                                                    .isNotEmpty) {
                                                              final ids =
                                                                  filtered
                                                                      .map(
                                                                        (t) => t
                                                                            .id,
                                                                      )
                                                                      .toList();
                                                              context
                                                                  .read<
                                                                    LibraryBloc
                                                                  >()
                                                                  .add(
                                                                    LibraryTracksDeleted(
                                                                      ids,
                                                                    ),
                                                                  );
                                                            }
                                                          },
                                                        );
                                                      },
                                                      child: listTile,
                                                    );
                                                  },
                                                ),
                                              )),
                                  if (state.isImporting)
                                    const Positioned(
                                      left: 0,
                                      right: 0,
                                      top: 0,
                                      child: LinearProgressIndicator(),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                  // RSS Feeds Tab
                  RssFeedsTabView(scrollController: _rssScrollController),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  DateTime? _lastPickTime;

  void _openAlbum(BuildContext context, AlbumOverview albumOverview) {
    final downloadedOnly = context.read<LibraryBloc>().state.downloadedOnly;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<LibraryBloc>()),
            BlocProvider.value(value: context.read<PlayerBloc>()),
            BlocProvider.value(value: context.read<PlaylistBloc>()),
          ],
          child: AlbumTracksPage(
            artistLabel: albumOverview.artistName,
            albumLabel: albumOverview.title,
            albumId: albumOverview.id,
            year: albumOverview.year?.toString(),
            downloadedOnly: downloadedOnly,
          ),
        ),
      ),
    );
  }

  void _openArtist(BuildContext context, ArtistOverview artistOverview) {
    final downloadedOnly = context.read<LibraryBloc>().state.downloadedOnly;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<LibraryBloc>()),
            BlocProvider.value(value: context.read<PlayerBloc>()),
            BlocProvider.value(value: context.read<PlaylistBloc>()),
          ],
          child: ArtistAlbumsPage(
            artistLabel: artistOverview.name,
            artistId: artistOverview.id,
            downloadedOnly: downloadedOnly,
          ),
        ),
      ),
    );
  }

  void _openFavoritesPlaylist(BuildContext context) {
    final playlistState = context.read<PlaylistBloc>().state;
    final favoritesPlaylist = playlistState.playlists.firstWhere(
      (p) => p.id == PlaylistRepository.kFavoritesPlaylistId,
      orElse: () => Playlist(
        id: PlaylistRepository.kFavoritesPlaylistId,
        name: 'Favorites',
        isSystem: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<PlaylistBloc>()),
            BlocProvider.value(value: context.read<PlayerBloc>()),
          ],
          child: PlaylistDetailPage(playlist: favoritesPlaylist),
        ),
      ),
    );
  }

  Widget _buildArtistTileGrid({
    required BuildContext context,
    required AppLocalizations l10n,
    required List<ArtistOverview> filteredArtists,
    required bool hasActiveTrack,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final metrics = MediaTileMetrics.of(context, constraints.maxWidth);

        return AlphabetScrollWrapper<ArtistOverview>(
          items: filteredArtists,
          getItemName: (artist) => artist.name,
          scrollController: _scrollController,
          itemHeight: metrics.rowExtentFor(constraints.maxWidth),
          crossAxisCount: metrics.crossAxisCount,
          bottomPadding: context.bottomBarSpacing(
            hasActiveTrack: hasActiveTrack,
          ),
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  metrics.padding,
                  metrics.padding,
                  metrics.padding,
                  0,
                ),
                sliver: SliverGrid(
                  gridDelegate: metrics.gridDelegate,
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final artistOverview = filteredArtists[index];
                    final artist = artistOverview.name;
                    final isSelected = _selectedArtists.contains(artist);

                    return MediaTileCard(
                      title: artist,
                      // ignore: avoid_hardcoded_text
                      subtitle:
                          '${l10n.albumCount(artistOverview.albumCount)} · ${l10n.songCount(artistOverview.trackCount)}',
                      selected: isSelected,
                      showSelection: _isSelectionMode,
                      artwork: _ArtistAvatar(
                        key: ValueKey(
                          '${artist}_${_artistImageVersions[artist] ?? 0}',
                        ),
                        artist: artist,
                        picturePath: artistOverview.picturePath,
                        expand: true,
                      ),
                      onTap: _isSelectionMode
                          ? () => _toggleSelection(artist)
                          : () => _openArtist(context, artistOverview),
                      onLongPress: () {
                        if (_isSelectionMode) {
                          _toggleSelection(artist);
                        } else {
                          _showArtistOptions(context, artist);
                        }
                      },
                    );
                  }, childCount: filteredArtists.length),
                ),
              ),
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
                      l10n.artistCount(filteredArtists.length),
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

  Widget _buildAlbumTileGrid({
    required BuildContext context,
    required AppLocalizations l10n,
    required List<AlbumOverview> filteredAlbums,
    required bool hasActiveTrack,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final metrics = MediaTileMetrics.of(context, constraints.maxWidth);

        return AlphabetScrollWrapper<AlbumOverview>(
          items: filteredAlbums,
          getItemName: (album) => album.title,
          scrollController: _scrollController,
          itemHeight: metrics.rowExtentFor(constraints.maxWidth),
          crossAxisCount: metrics.crossAxisCount,
          bottomPadding: context.bottomBarSpacing(
            hasActiveTrack: hasActiveTrack,
          ),
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  metrics.padding,
                  metrics.padding,
                  metrics.padding,
                  0,
                ),
                sliver: SliverGrid(
                  gridDelegate: metrics.gridDelegate,
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final album = filteredAlbums[index];
                    final albumTitle = album.title;
                    final albumKey = _albumSelectionKey(album);
                    final isSelected = _selectedAlbums.contains(albumKey);
                    final artworkPaths = album.artworkPath != null
                        ? [album.artworkPath!]
                        : <String>[];
                    final subtitle = _formatAlbumSubtitle(album, l10n);

                    return MediaTileCard(
                      title: albumTitle,
                      subtitle: subtitle,
                      selected: isSelected,
                      showSelection: _isSelectionMode,
                      artwork: AlbumPieArt(
                        artworkPaths: artworkPaths,
                        expand: true,
                      ),
                      onTap: _isSelectionMode
                          ? () => _toggleAlbumSelection(albumKey)
                          : () => _openAlbum(context, album),
                      onLongPress: () {
                        if (_isSelectionMode) {
                          _toggleAlbumSelection(albumKey);
                        } else {
                          setState(() {
                            _isSelectionMode = true;
                            _toggleAlbumSelection(albumKey);
                          });
                        }
                      },
                    );
                  }, childCount: filteredAlbums.length),
                ),
              ),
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
                      l10n.albumCount(filteredAlbums.length),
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

  Future<void> _importMedia(BuildContext context) async {
    final now = DateTime.now();
    if (_isPickingFile &&
        _lastPickTime != null &&
        now.difference(_lastPickTime!).inSeconds < 10) {
      return;
    }
    _isPickingFile = true;
    _lastPickTime = now;
    final l10n = AppLocalizations.of(context);
    try {
      final messenger = ScaffoldMessenger.of(context);
      final bloc = context.read<LibraryBloc>();
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: MediaFormats.supportedExtensions.toList(),
      );
      if (!context.mounted) return;
      if (result == null) return;
      final totalSelected = result.files.length;
      final validFiles = result.files
          .where((file) => file.path != null && file.path!.isNotEmpty)
          .toList();
      final paths = validFiles.map((file) => file.path!).toList();

      if (paths.isEmpty) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.filePickerInaccessible)),
        );
        return;
      }

      if (validFiles.length < totalSelected) {
        final skipped = totalSelected - validFiles.length;
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.importingFilesSkipped(paths.length, skipped)),
            duration: const Duration(seconds: 4),
          ),
        );
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.importingFiles(paths.length)),
            duration: const Duration(seconds: 2),
          ),
        );
      }

      bloc.add(LibraryImportRequested(paths));
    } on PlatformException catch (e) {
      if (e.code != 'already_active') {
        rethrow;
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.filePickerError(e.toString()))),
        );
      }
    } finally {
      _isPickingFile = false;
    }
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

  /// When true, fills the parent with a square cover image.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final resolvedPath = (picturePath != null && picturePath!.isNotEmpty)
        ? AppPathResolver.resolve(picturePath!)
        : null;

    if (resolvedPath == null) {
      return _artistPlaceholder(context, expanded: expand);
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
        errorBuilder: (context, error, stackTrace) {
          return _artistPlaceholder(context, expanded: true);
        },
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
          errorBuilder: (context, error, stackTrace) {
            return _artistPlaceholder(context, expanded: false);
          },
        ),
      ),
    );
  }

  Widget _artistPlaceholder(BuildContext context, {required bool expanded}) {
    final colorScheme = Theme.of(context).colorScheme;
    if (expanded) {
      return ColoredBox(
        color: colorScheme.tertiaryContainer,
        child: Center(
          child: Icon(
            Icons.person_outline,
            size: 48,
            color: colorScheme.onTertiaryContainer,
          ),
        ),
      );
    }
    final isSpacious = context.appDensity == AppDensity.spacious;
    final avatarRadius = isSpacious ? 28.0 : 20.0;
    return CircleAvatar(
      radius: avatarRadius,
      backgroundColor: colorScheme.tertiaryContainer,
      child: Icon(
        Icons.person_outline,
        size: isSpacious ? 28 : 24,
        color: colorScheme.onTertiaryContainer,
      ),
    );
  }
}

/// Preview of LibraryPage UI structure.
@PagePreview(name: 'LibraryPage Preview')
Widget libraryPagePreview() {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Library'),
      actions: [
        IconButton(icon: const Icon(Icons.tune), onPressed: () {}),
        IconButton(icon: const Icon(Icons.add), onPressed: () {}),
      ],
    ),
    body: GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 4,
      itemBuilder: (context, index) => Card(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(radius: 36, child: Icon(Icons.person, size: 36)),
            const SizedBox(height: 8),
            Text(
              'Artist ${index + 1}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              '${(index + 1) * 2} Albums',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    ),
  );
}
