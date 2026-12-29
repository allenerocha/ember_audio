// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/adaptive_surface.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/remote/domain/repositories/remote_repository.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet allowing users to browse and import playlists from a remote server.
class RemotePlaylistImportSheet extends StatefulWidget {
  /// Creates the sheet.
  const RemotePlaylistImportSheet({super.key});

  /// Displays the remote playlist import bottom sheet.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (_) => const RemotePlaylistImportSheet(),
    );
  }

  @override
  State<RemotePlaylistImportSheet> createState() =>
      _RemotePlaylistImportSheetState();
}

class _RemotePlaylistImportSheetState extends State<RemotePlaylistImportSheet> {
  RemoteServer? _selectedServer;
  bool _isLoadingPlaylists = false;
  String? _playlistsError;
  List<RemotePlaylist> _playlists = const [];

  String? _importingPlaylistId;
  int _importProcessed = 0;
  int _importTotal = 0;
  String? _importCurrentTrack;

  String? _expandedPlaylistId;
  final Map<String, List<RemotePlaylistTrack>> _tracksCache = {};
  final Set<String> _loadingTracks = {};
  Set<String> _existingLibraryPaths = const {};
  Set<String> _existingPlaylistNames = const {};
  Set<String> _existingRemotePlaylistIds = const {};

  StreamSubscription<List<RemoteServer>>? _serversSub;
  List<RemoteServer> _servers = const [];

  @override
  void initState() {
    super.initState();
    _serversSub = getIt<RemoteRepository>().watchServers().listen((servers) {
      if (!mounted) return;
      setState(() {
        _servers = servers;
        if (_selectedServer == null && servers.isNotEmpty) {
          _selectedServer = servers.first;
          _loadPlaylists(servers.first.id);
        } else if (_selectedServer != null &&
            !servers.any((s) => s.id == _selectedServer!.id)) {
          _selectedServer = servers.isNotEmpty ? servers.first : null;
          if (_selectedServer != null) {
            _loadPlaylists(_selectedServer!.id);
          } else {
            _playlists = const [];
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _serversSub?.cancel();
    super.dispose();
  }

  Future<void> _loadPlaylists(String serverId) async {
    setState(() {
      _isLoadingPlaylists = true;
      _playlistsError = null;
      _playlists = const [];
      _expandedPlaylistId = null;
    });

    final repo = getIt<RemoteRepository>();

    // Load existing library paths for deduplication awareness in UI
    unawaited(
      repo.getExistingRemotePaths(serverId).then((paths) {
        if (mounted) {
          setState(() {
            _existingLibraryPaths = paths;
          });
        }
      }),
    );

    // Load existing playlists for deduplication awareness in UI
    if (getIt.isRegistered<PlaylistRepository>()) {
      unawaited(
        getIt<PlaylistRepository>().watchPlaylists().first.then((playlists) {
          if (mounted) {
            setState(() {
              _existingRemotePlaylistIds = playlists
                  .where(
                    (p) =>
                        p.remoteServerId == serverId &&
                        p.remotePlaylistId != null,
                  )
                  .map((p) => p.remotePlaylistId!)
                  .toSet();
              _existingPlaylistNames = playlists
                  .where((p) => !p.isSystem)
                  .map((p) => p.name.trim().toLowerCase())
                  .toSet();
            });
          }
        }),
      );
    }

    final result = await repo.getRemotePlaylists(serverId);
    if (!mounted) return;

    setState(() {
      _isLoadingPlaylists = false;
      result.fold(
        onFailure: (err) {
          _playlistsError = err.message;
        },
        onSuccess: (list) {
          _playlists = list;
        },
      );
    });
  }

  Future<void> _toggleExpand(RemotePlaylist playlist) async {
    final isExpanding = _expandedPlaylistId != playlist.id;
    setState(() {
      _expandedPlaylistId = isExpanding ? playlist.id : null;
    });

    if (isExpanding &&
        !_tracksCache.containsKey(playlist.id) &&
        _selectedServer != null) {
      setState(() {
        _loadingTracks.add(playlist.id);
      });
      final repo = getIt<RemoteRepository>();
      final result = await repo.getRemotePlaylistTracks(
        _selectedServer!.id,
        playlist.id,
      );
      if (!mounted) return;
      setState(() {
        _loadingTracks.remove(playlist.id);
        result.fold(
          onFailure: (_) {},
          onSuccess: (tracks) {
            _tracksCache[playlist.id] = tracks;
          },
        );
      });
    }
  }

  Future<void> _importPlaylist(
    BuildContext context,
    AppLocalizations l10n,
    RemotePlaylist playlist,
  ) async {
    if (_selectedServer == null || _importingPlaylistId != null) return;

    setState(() {
      _importingPlaylistId = playlist.id;
      _importProcessed = 0;
      _importTotal = playlist.trackCount;
      _importCurrentTrack = null;
    });

    final repo = getIt<RemoteRepository>();
    final result = await repo.importRemotePlaylist(
      _selectedServer!.id,
      playlist,
      onProgress: (processed, total, trackName) {
        if (!mounted) return;
        setState(() {
          _importProcessed = processed;
          _importTotal = total;
          _importCurrentTrack = trackName;
        });
      },
    );

    if (!mounted) return;

    setState(() {
      _importingPlaylistId = null;
      _importProcessed = 0;
      _importTotal = 0;
      _importCurrentTrack = null;
    });

    result.fold(
      onFailure: (err) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(err.message),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      },
      onSuccess: (imported) {
        if (mounted) {
          setState(() {
            _existingRemotePlaylistIds = {
              ..._existingRemotePlaylistIds,
              playlist.id,
            };
            _existingPlaylistNames = {
              ..._existingPlaylistNames,
              playlist.name.trim().toLowerCase(),
            };
          });
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.importedPlaylistSuccess(imported.name, imported.trackCount),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
        Navigator.of(context).pop();
      },
    );
  }

  String _formatDuration(int seconds) {
    if (seconds <= 0) return '';
    final minutes = seconds ~/ 60;
    final remainingSecs = seconds % 60;
    if (minutes >= 60) {
      final hours = minutes ~/ 60;
      final remMinutes = minutes % 60;
      return '${hours}h ${remMinutes}m';
    }
    return '$minutes:${remainingSecs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isGlass = AdaptiveSurface.isGlassActive(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.45,
        maxChildSize: 0.95,
        expand: false,
        builder: (sheetContext, scrollController) {
          Widget content = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    const Icon(Icons.cloud_download_outlined, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.importRemotePlaylist,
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

              // ── Server Selector ───────────────────────────────────────
              if (_servers.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    8,
                  ).scaled(context),
                  child: DropdownButtonFormField<RemoteServer>(
                    initialValue: _selectedServer,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.selectServer,
                      prefixIcon: const Icon(Icons.dns_outlined),
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    items: _servers.map((s) {
                      return DropdownMenuItem(
                        value: s,
                        child: Text(
                          '${s.name} (${s.serverType.name.toUpperCase()})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (server) {
                      if (server != null && server != _selectedServer) {
                        setState(() {
                          _selectedServer = server;
                        });
                        _loadPlaylists(server.id);
                      }
                    },
                  ),
                ),

              const Divider(height: 1),

              // ── Content Area ──────────────────────────────────────────
              Expanded(
                child: _buildBody(sheetContext, scrollController, l10n, theme),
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
    );
  }

  Widget _buildBody(
    BuildContext context,
    ScrollController scrollController,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    if (_servers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32).scaled(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_outlined,
                size: 48,
                color: theme.colorScheme.outline,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.noRemoteServersConfigured,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.configureServerInRemote,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    if (_isLoadingPlaylists) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_playlistsError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24).scaled(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                _playlistsError!,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: _selectedServer != null
                    ? () => _loadPlaylists(_selectedServer!.id)
                    : null,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.testConnection),
              ),
            ],
          ),
        ),
      );
    }

    if (_playlists.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32).scaled(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.playlist_remove_outlined,
                size: 48,
                color: theme.colorScheme.outline,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.noRemotePlaylistsFound,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _playlists.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final playlist = _playlists[index];
        final isImporting = _importingPlaylistId == playlist.id;
        final isExpanded = _expandedPlaylistId == playlist.id;
        final tracks = _tracksCache[playlist.id];
        final isLoadingTracks = _loadingTracks.contains(playlist.id);

        final durationText = _formatDuration(playlist.durationSec);
        final countText = l10n.trackCount(playlist.trackCount);
        final subtitle = durationText.isNotEmpty
            ? '$countText • $durationText'
            : countText;

        final isAlreadyImported =
            _existingRemotePlaylistIds.contains(playlist.id) ||
            _existingPlaylistNames.contains(playlist.name.trim().toLowerCase());

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: const Icon(Icons.queue_music),
              title: Text(
                playlist.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (isAlreadyImported) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            l10n.inLibrary,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (playlist.comment != null &&
                      playlist.comment!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      playlist.comment!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.8,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              trailing: isImporting
                  ? const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : IconButton(
                      icon: Icon(
                        isExpanded ? Icons.expand_less : Icons.expand_more,
                      ),
                      tooltip: l10n.viewTracks,
                      onPressed: () => _toggleExpand(playlist),
                    ),
              onTap: () => _toggleExpand(playlist),
            ),
            if (!isImporting)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FilledButton.tonal(
                      onPressed: _importingPlaylistId == null
                          ? () => _importPlaylist(context, l10n, playlist)
                          : null,
                      child: Text(l10n.importPlaylist),
                    ),
                  ],
                ),
              ),
            if (isImporting)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  12,
                ).scaled(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinearProgressIndicator(
                      value: _importTotal > 0
                          ? _importProcessed / _importTotal
                          : null,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _importTotal > 0
                          ? '$_importProcessed / $_importTotal: ${_importCurrentTrack ?? l10n.importingPlaylist}'
                          : l10n.importingPlaylist,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            if (isExpanded)
              Container(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.35,
                ),
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: isLoadingTracks
                    ? const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      )
                    : (tracks == null || tracks.isEmpty)
                    ? Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          l10n.emptyPlaylist,
                          style: theme.textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      )
                    : Column(
                        children: tracks.map((track) {
                          final trackDuration = _formatDuration(
                            track.durationMs ~/ 1000,
                          );
                          final isInLibrary = _existingLibraryPaths.contains(
                            track.entry.path,
                          );

                          return ListTile(
                            dense: true,
                            leading: Icon(
                              Icons.music_note,
                              size: 18,
                              color: theme.colorScheme.secondary,
                            ),
                            title: Text(
                              track.title ?? track.entry.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: track.artist != null
                                ? Text(
                                    track.artist!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  )
                                : null,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isInLibrary)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      l10n.inLibrary,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onPrimaryContainer,
                                          ),
                                    ),
                                  ),
                                if (trackDuration.isNotEmpty) ...[
                                  const SizedBox(width: 8),
                                  Text(
                                    trackDuration,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),
          ],
        );
      },
    );
  }
}

/// Preview of RemotePlaylistImportSheet.
@ComponentPreview(name: 'RemotePlaylistImportSheet')
Widget remotePlaylistImportSheetPreview() {
  return const RemotePlaylistImportSheet();
}
