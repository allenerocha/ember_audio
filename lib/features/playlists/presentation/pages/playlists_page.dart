// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'package:collection/collection.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ember_audio/core/database/genre_mood_seeds.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/presentation/widgets/alphabet_scroll_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/widgets/artwork_pie.dart';
import 'package:ember_audio/core/presentation/widgets/favorites_artwork.dart';
import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
import 'package:ember_audio/core/utils/locale_collator.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:ember_audio/features/playlists/presentation/pages/playlist_detail_page.dart';
import 'package:ember_audio/features/playlists/presentation/widgets/playlist_edit_dialog.dart';
import 'package:ember_audio/features/playlists/presentation/widgets/remote_playlist_import_sheet.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

/// Lists user playlists and supports create / rename / delete / image upload.
class PlaylistsPage extends StatefulWidget {
  /// Creates the playlists page.
  const PlaylistsPage({super.key});

  @override
  State<PlaylistsPage> createState() => _PlaylistsPageState();
}

class _PlaylistsPageState extends State<PlaylistsPage> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, int> _playlistImageVersions = {};
  Directory? _docsDir;

  final GlobalKey _addPlaylistKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    getApplicationDocumentsDirectory().then((dir) {
      if (mounted) {
        setState(() {
          _docsDir = dir;
        });
      }
    });
  }

  Future<void> _uploadPlaylistImage(
    BuildContext context,
    Playlist playlist,
  ) async {
    final l10n = AppLocalizations.of(context);
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result == null || result.files.single.path == null) {
      return;
    }
    try {
      final source = File(result.files.single.path!);
      if (!context.mounted) return;
      context.read<PlaylistBloc>().add(
        PlaylistUpdateRequested(
          id: playlist.id,
          name: playlist.name,
          description: playlist.description,
          coverFile: source,
        ),
      );
      setState(() {
        _playlistImageVersions[playlist.id] =
            (_playlistImageVersions[playlist.id] ?? 0) + 1;
      });
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.playlistImageUploaded)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToUploadImage(e.toString()))),
        );
      }
    }
  }

  Future<void> _removePlaylistImage(
    BuildContext context,
    Playlist playlist,
  ) async {
    final l10n = AppLocalizations.of(context);
    try {
      if (!context.mounted) return;
      context.read<PlaylistBloc>().add(
        PlaylistUpdateRequested(
          id: playlist.id,
          name: playlist.name,
          description: playlist.description,
          removeCover: true,
        ),
      );
      setState(() {
        _playlistImageVersions[playlist.id] =
            (_playlistImageVersions[playlist.id] ?? 0) + 1;
      });
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.playlistImageRemoved)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToRemoveImage(e.toString()))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasActiveTrack = context.select<PlayerBloc, bool>(
      (b) => b.state.currentTrack != null,
    );

    final showArtwork = context.select<SettingsBloc, bool>(
      (b) => b.state.settings.showListArtwork,
    );
    final layoutMode = context.select<SettingsBloc, LayoutMode>(
      (b) => b.state.settings.layoutMode,
    );

    return PrimaryScrollController(
      controller: _scrollController,
      child: AppShowcaseWrapper(
        pageKey: AppShowcaseKeys.playlists,
        showcaseKeys: [_addPlaylistKey],
        builder: (showcaseContext) => Scaffold(
          appBar: AppBar(
            title: Text(l10n.navPlaylists),
            actions: [
              AppShowcase(
                showcaseKey: _addPlaylistKey,
                title: l10n.createPlaylist,
                description: l10n.showcasePlaylistsAddDesc,
                child: PopupMenuButton<_AddPlaylistAction>(
                  icon: const Icon(Icons.add),
                  tooltip: l10n.createPlaylist,
                  onSelected: (action) {
                    switch (action) {
                      case _AddPlaylistAction.newPlaylist:
                        _showNameDialog(context, l10n);
                      case _AddPlaylistAction.moodPlaylist:
                        _showMoodPicker(context, l10n);
                      case _AddPlaylistAction.importRemote:
                        RemotePlaylistImportSheet.show(context);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: _AddPlaylistAction.newPlaylist,
                      child: Text(l10n.createPlaylist),
                    ),
                    PopupMenuItem(
                      value: _AddPlaylistAction.moodPlaylist,
                      child: Text(l10n.generateMoodPlaylist),
                    ),
                    PopupMenuItem(
                      value: _AddPlaylistAction.importRemote,
                      child: Text(l10n.importRemotePlaylist),
                    ),
                  ],
                ),
              ),
            ],
          ),
          body: BlocListener<PlaylistBloc, PlaylistState>(
            listenWhen: (prev, curr) =>
                (prev.isMutating && !curr.isMutating) ||
                !const ListEquality().equals(prev.playlists, curr.playlists),
            listener: (context, state) {
              bool anyVersionChanged = false;
              for (final p in state.playlists) {
                final newVersion = p.updatedAt.millisecondsSinceEpoch;
                if (_playlistImageVersions[p.id] != newVersion) {
                  _playlistImageVersions[p.id] = newVersion;
                  anyVersionChanged = true;
                }
              }
              if (anyVersionChanged) {
                ArtworkPie.clearCache();
                MediaTileMetrics.clearCache();
                setState(() {});
              }
            },
            child: BlocBuilder<PlaylistBloc, PlaylistState>(
              builder: (context, state) {
                if (state.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.playlists.isEmpty) {
                  return Center(
                    child: Text(
                      l10n.emptyPlaylist,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  );
                }

                final playlists = LocaleCollator.of(
                  context,
                ).sortedByMedia(state.playlists, (p) => p.name);

                return layoutMode == LayoutMode.tile
                    ? _buildPlaylistTileGrid(
                        context: context,
                        l10n: l10n,
                        playlists: playlists,
                        hasActiveTrack: hasActiveTrack,
                      )
                    : AlphabetScrollWrapper<Playlist>(
                        items: playlists,
                        getItemName: (p) => p.name,
                        scrollController: _scrollController,
                        itemHeight: 72.0,
                        separatorHeight: 1.0,
                        bottomPadding: context.bottomBarSpacing(
                          hasActiveTrack: hasActiveTrack,
                        ),
                        child: ListView.separated(
                          controller: _scrollController,
                          padding: EdgeInsets.only(
                            bottom: context.bottomBarSpacing(
                              hasActiveTrack: hasActiveTrack,
                            ),
                          ),
                          itemCount: playlists.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final playlist = playlists[index];
                            final hasImage =
                                _docsDir != null &&
                                File(
                                  p.join(
                                    _docsDir!.path,
                                    'playlists',
                                    '${playlist.id}.jpg',
                                  ),
                                ).existsSync();

                            return ListTile(
                              leading: showArtwork
                                  ? _PlaylistAvatar(
                                      key: ValueKey(
                                        '${playlist.id}_${playlist.updatedAt.millisecondsSinceEpoch}_${_playlistImageVersions[playlist.id] ?? 0}',
                                      ),
                                      playlistId: playlist.id,
                                      imageVersion: playlist
                                          .updatedAt
                                          .millisecondsSinceEpoch,
                                    )
                                  : null,
                              title: Text(
                                playlist.isSystem
                                    ? l10n.favorites
                                    : playlist.name,
                              ),
                              subtitle: Text(
                                l10n.trackCount(playlist.trackCount),
                              ),
                              trailing: playlist.isSystem
                                  ? const Icon(Icons.chevron_right)
                                  : PopupMenuButton<_PlaylistAction>(
                                      onSelected: (action) => _onAction(
                                        context,
                                        l10n,
                                        playlist,
                                        action,
                                      ),
                                      itemBuilder: (context) =>
                                          _playlistMenuItems(
                                            l10n,
                                            hasImage,
                                            isMoodGenerated:
                                                playlist.isMoodGenerated,
                                          ),
                                    ),
                              onTap: () => _openPlaylist(context, playlist),
                            );
                          },
                        ),
                      );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _openPlaylist(BuildContext context, Playlist playlist) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<PlaylistBloc>()),
            BlocProvider.value(value: context.read<PlayerBloc>()),
          ],
          child: PlaylistDetailPage(playlist: playlist),
        ),
      ),
    );
  }

  List<PopupMenuEntry<_PlaylistAction>> _playlistMenuItems(
    AppLocalizations l10n,
    bool hasImage, {
    bool isMoodGenerated = false,
  }) {
    return [
      if (isMoodGenerated)
        PopupMenuItem(
          value: _PlaylistAction.regenerate,
          child: Text(l10n.regeneratePlaylist),
        ),
      PopupMenuItem(
        value: _PlaylistAction.rename,
        child: Text(l10n.renamePlaylist),
      ),
      PopupMenuItem(
        value: _PlaylistAction.uploadImage,
        child: Text(l10n.uploadImage),
      ),
      if (hasImage)
        PopupMenuItem(
          value: _PlaylistAction.removeImage,
          child: Text(l10n.removeImage),
        ),
      PopupMenuItem(
        value: _PlaylistAction.delete,
        child: Text(l10n.deletePlaylist),
      ),
    ];
  }

  Widget _buildPlaylistTileGrid({
    required BuildContext context,
    required AppLocalizations l10n,
    required List<Playlist> playlists,
    required bool hasActiveTrack,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final metrics = MediaTileMetrics.of(context, constraints.maxWidth);

        return AlphabetScrollWrapper<Playlist>(
          items: playlists,
          getItemName: (p) => p.name,
          scrollController: _scrollController,
          itemHeight: metrics.rowExtentFor(constraints.maxWidth),
          crossAxisCount: metrics.crossAxisCount,
          bottomPadding: context.bottomBarSpacing(
            hasActiveTrack: hasActiveTrack,
          ),
          child: GridView.builder(
            controller: _scrollController,
            padding: EdgeInsets.fromLTRB(
              metrics.padding,
              metrics.padding,
              metrics.padding,
              context.bottomBarSpacing(hasActiveTrack: hasActiveTrack),
            ),
            gridDelegate: metrics.gridDelegate,
            itemCount: playlists.length,
            itemBuilder: (context, index) {
              final playlist = playlists[index];
              final hasImage =
                  _docsDir != null &&
                  File(
                    p.join(_docsDir!.path, 'playlists', '${playlist.id}.jpg'),
                  ).existsSync();

              return MediaTileCard(
                title: playlist.isSystem ? l10n.favorites : playlist.name,
                subtitle: l10n.trackCount(playlist.trackCount),
                artwork: _PlaylistAvatar(
                  key: ValueKey(
                    '${playlist.id}_${playlist.updatedAt.millisecondsSinceEpoch}_${_playlistImageVersions[playlist.id] ?? 0}',
                  ),
                  playlistId: playlist.id,
                  imageVersion: playlist.updatedAt.millisecondsSinceEpoch,
                  expand: true,
                ),
                trailing: playlist.isSystem
                    ? null
                    : PopupMenuButton<_PlaylistAction>(
                        padding: EdgeInsets.zero,
                        onSelected: (action) =>
                            _onAction(context, l10n, playlist, action),
                        itemBuilder: (context) => _playlistMenuItems(
                          l10n,
                          hasImage,
                          isMoodGenerated: playlist.isMoodGenerated,
                        ),
                      ),
                onTap: () => _openPlaylist(context, playlist),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _showMoodPicker(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final mood = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: Text(l10n.selectMood),
          children: [
            for (final mood in kMoods)
              SimpleDialogOption(
                onPressed: () => Navigator.of(dialogContext).pop(mood),
                child: Text(mood),
              ),
          ],
        );
      },
    );
    if (mood == null || !context.mounted) return;
    context.read<PlaylistBloc>().add(PlaylistMoodGenerateRequested(mood));
  }

  Future<void> _showNameDialog(
    BuildContext context,
    AppLocalizations l10n, {
    Playlist? playlist,
  }) async {
    File? coverFile;
    File? bgFile;
    if (playlist != null) {
      final docs = _docsDir ?? await getApplicationDocumentsDirectory();
      final cover = File(p.join(docs.path, 'playlists', '${playlist.id}.jpg'));
      if (cover.existsSync()) coverFile = cover;
      final bg = File(p.join(docs.path, 'playlists', '${playlist.id}_bg.jpg'));
      if (bg.existsSync()) bgFile = bg;
    }

    if (!context.mounted) return;

    final result = await PlaylistEditDialog.show(
      context,
      playlist: playlist,
      existingCoverFile: coverFile,
      existingBgFile: bgFile,
    );

    if (result == null || result.name.isEmpty || !context.mounted) {
      return;
    }

    final bloc = context.read<PlaylistBloc>();
    if (playlist == null) {
      bloc.add(
        PlaylistCreateRequested(
          result.name,
          description: result.description,
          coverFile: result.newCoverFile,
          bgFile: result.newBgFile,
        ),
      );
    } else {
      bloc.add(
        PlaylistUpdateRequested(
          id: playlist.id,
          name: result.name,
          description: result.description,
          coverFile: result.newCoverFile,
          removeCover: result.removeCover,
          bgFile: result.newBgFile,
          removeBg: result.removeBg,
        ),
      );
      setState(() {
        _playlistImageVersions[playlist.id] =
            (_playlistImageVersions[playlist.id] ?? 0) + 1;
      });
    }
  }

  Future<void> _onAction(
    BuildContext context,
    AppLocalizations l10n,
    Playlist playlist,
    _PlaylistAction action,
  ) async {
    switch (action) {
      case _PlaylistAction.regenerate:
        context.read<PlaylistBloc>().add(
          PlaylistRegenerateRequested(playlist.id),
        );
      case _PlaylistAction.rename:
        await _showNameDialog(context, l10n, playlist: playlist);
      case _PlaylistAction.uploadImage:
        if (context.mounted) {
          await _uploadPlaylistImage(context, playlist);
        }
      case _PlaylistAction.removeImage:
        if (context.mounted) {
          await _removePlaylistImage(context, playlist);
        }
      case _PlaylistAction.delete:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: Text(l10n.deletePlaylist),
              content: Text(l10n.confirmDelete),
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
            );
          },
        );
        if (confirmed == true && context.mounted) {
          context.read<PlaylistBloc>().add(
            PlaylistDeleteRequested(playlist.id),
          );
        }
    }
  }
}

class _PlaylistAvatar extends StatefulWidget {
  const _PlaylistAvatar({
    super.key,
    required this.playlistId,
    this.imageVersion = 0,
    this.expand = false,
  });
  final String playlistId;
  final int imageVersion;
  final bool expand;

  @override
  State<_PlaylistAvatar> createState() => _PlaylistAvatarState();
}

class _PlaylistAvatarState extends State<_PlaylistAvatar> {
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    _loadPlaylistImage();
  }

  @override
  void didUpdateWidget(covariant _PlaylistAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playlistId != widget.playlistId ||
        oldWidget.imageVersion != widget.imageVersion) {
      _loadPlaylistImage();
    }
  }

  Future<void> _loadPlaylistImage() async {
    final docs = await getApplicationDocumentsDirectory();
    final file = File(
      p.join(docs.path, 'playlists', '${widget.playlistId}.jpg'),
    );
    if (await file.exists() && await file.length() > 0) {
      if (mounted) {
        setState(() {
          _imageFile = file;
        });
      }
    } else {
      if (await file.exists()) {
        try {
          await file.delete();
        } catch (_) {}
      }
      if (mounted) {
        setState(() {
          _imageFile = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.playlistId == PlaylistRepository.kFavoritesPlaylistId) {
      if (widget.expand) {
        return const FavoritesArtwork(borderRadius: BorderRadius.zero);
      }
      final isSpacious = context.appDensity == AppDensity.spacious;
      final avatarRadius = isSpacious ? 28.0 : 20.0;
      return FavoritesArtwork(size: avatarRadius * 2, isCircle: true);
    }
    if (_imageFile != null) {
      if (widget.expand) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final side = constraints.biggest.shortestSide;
            final cacheSize = side.isFinite && side > 0
                ? MediaTileMetrics.decodeCacheSize(
                    side,
                    MediaQuery.devicePixelRatioOf(context),
                  )
                : null;
            return Image.file(
              _imageFile!,
              key: ValueKey('${_imageFile!.path}_${widget.imageVersion}'),
              fit: BoxFit.cover,
              gaplessPlayback: true,
              width: double.infinity,
              height: double.infinity,
              cacheWidth: cacheSize,
              cacheHeight: cacheSize,
              errorBuilder: (context, error, stackTrace) {
                try {
                  _imageFile?.delete();
                } catch (_) {}
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    setState(() {
                      _imageFile = null;
                    });
                  }
                });
                return _playlistFallback();
              },
            );
          },
        );
      }
      final isSpacious = context.appDensity == AppDensity.spacious;
      final avatarRadius = isSpacious ? 28.0 : 20.0;
      return CircleAvatar(
        key: ValueKey('${_imageFile!.path}_${widget.imageVersion}'),
        radius: avatarRadius,
        backgroundImage: FileImage(_imageFile!),
        onBackgroundImageError: (exception, stackTrace) {
          try {
            _imageFile?.delete();
          } catch (_) {}
          if (mounted) {
            setState(() {
              _imageFile = null;
            });
          }
        },
      );
    }
    return _playlistFallback();
  }

  Widget _playlistFallback() {
    final isSpacious = context.appDensity == AppDensity.spacious;
    return StreamBuilder<List<Track>>(
      stream: getIt<PlaylistRepository>().watchPlaylistTracks(
        widget.playlistId,
      ),
      builder: (context, snapshot) {
        final tracks = snapshot.data ?? const [];
        final artworkPaths = tracks
            .map(
              (t) =>
                  MediaTileMetrics.resolveArtworkPath(
                    context.appDensity,
                    small: t.smallArtworkPath,
                    medium: t.mediumArtworkPath,
                    large: t.largeArtworkPath,
                    source: t.artworkPath,
                  ) ??
                  '',
            )
            .where(
              (p) =>
                  p.isNotEmpty &&
                  !p.startsWith('remote://') &&
                  !p.startsWith('http'),
            )
            .toSet()
            .toList();
        if (widget.expand) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.biggest.shortestSide;
              final dpr = MediaQuery.devicePixelRatioOf(context);
              return ArtworkPie(
                artworkPaths: artworkPaths,
                size: size.isFinite && size > 0 ? size : null,
                borderRadius: 0,
                fallbackIcon: Icons.queue_music,
                cacheMultiplier: dpr,
              );
            },
          );
        }
        return ArtworkPie(
          artworkPaths: artworkPaths,
          size: isSpacious ? 56 : 40,
          isCircle: true,
          fallbackIcon: Icons.queue_music,
        );
      },
    );
  }
}

enum _PlaylistAction { regenerate, rename, uploadImage, removeImage, delete }

enum _AddPlaylistAction { newPlaylist, moodPlaylist, importRemote }

/// Preview of PlaylistsPage UI structure.
@PagePreview(name: 'PlaylistsPage Preview')
Widget playlistsPagePreview() {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Playlists'),
      actions: [IconButton(icon: const Icon(Icons.add), onPressed: () {})],
    ),
    body: ListView.builder(
      itemCount: 3,
      itemBuilder: (context, index) => ListTile(
        leading: const CircleAvatar(child: Icon(Icons.queue_music)),
        title: Text('Sample Playlist ${index + 1}'),
        subtitle: Text('${(index + 1) * 5} songs'),
        trailing: const Icon(Icons.chevron_right),
      ),
    ),
  );
}
