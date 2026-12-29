// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_visibility_service.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Management screen showing all artists, albums, and tracks hidden from
/// Mixtape guest search, with individual and bulk unhide actions.
class MixtapeHiddenItemsPage extends StatefulWidget {
  /// Creates the hidden Mixtape items management page.
  const MixtapeHiddenItemsPage({super.key, this.libraryRepository});

  /// Optional repository override for widget testing.
  final LibraryRepository? libraryRepository;

  @override
  State<MixtapeHiddenItemsPage> createState() => _MixtapeHiddenItemsPageState();
}

class _MixtapeHiddenItemsPageState extends State<MixtapeHiddenItemsPage> {
  Map<String, Track> _hydratedTracks = const {};
  List<String> _lastHydratedIds = const [];

  @override
  void initState() {
    super.initState();
    MixtapeVisibilityService.shared.version.addListener(_onVisibilityChanged);
    unawaited(_initAndHydrate());
  }

  @override
  void dispose() {
    MixtapeVisibilityService.shared.version.removeListener(
      _onVisibilityChanged,
    );
    super.dispose();
  }

  Future<void> _initAndHydrate() async {
    await MixtapeVisibilityService.shared.ensureInitialized();
    await _hydrateHiddenTracks();
  }

  void _onVisibilityChanged() {
    unawaited(_hydrateHiddenTracks());
  }

  LibraryRepository? _resolveLibraryRepository() {
    if (widget.libraryRepository != null) return widget.libraryRepository;
    try {
      if (getIt.isRegistered<LibraryRepository>()) {
        return getIt<LibraryRepository>();
      }
    } catch (_) {}
    return null;
  }

  Future<void> _hydrateHiddenTracks() async {
    final trackIds = MixtapeVisibilityService.shared.hiddenTrackIds;
    if (trackIds.isEmpty) {
      if (mounted && _hydratedTracks.isNotEmpty) {
        setState(() {
          _hydratedTracks = const {};
          _lastHydratedIds = const [];
        });
      }
      return;
    }

    if (_sameList(_lastHydratedIds, trackIds)) return;
    _lastHydratedIds = List<String>.from(trackIds);

    final repo = _resolveLibraryRepository();
    if (repo == null) return;

    final result = await repo.getTracksByIds(trackIds);
    if (!mounted) return;
    result.fold(
      onFailure: (_) {},
      onSuccess: (tracks) {
        setState(() {
          _hydratedTracks = {for (final track in tracks) track.id: track};
        });
      },
    );
  }

  bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  Future<void> _confirmUnhideAll() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.mixtapeUnhideAll),
        content: Text(l10n.mixtapeUnhideAllConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.mixtapeUnhideAll),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await MixtapeVisibilityService.shared.unhideAll();
    }
  }

  Widget _buildSectionHeader(BuildContext context, String label) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Text(
        label.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    var hasActiveTrack = false;
    try {
      hasActiveTrack = context.select<PlayerBloc, bool>(
        (b) => b.state.currentTrack != null,
      );
    } catch (_) {}
    final bottomPadding = context.bottomBarSpacing(
      hasActiveTrack: hasActiveTrack,
    );

    return ValueListenableBuilder<int>(
      valueListenable: MixtapeVisibilityService.shared.version,
      builder: (context, _, _) {
        final service = MixtapeVisibilityService.shared;
        final artists = service.hiddenArtists;
        final albums = service.hiddenAlbums;
        final trackIds = service.hiddenTrackIds;
        final hasAny = service.totalHiddenCount > 0;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.mixtapeHiddenItemsTitle),
            actions: [
              if (hasAny)
                TextButton(
                  key: const Key('mixtape_unhide_all_button'),
                  onPressed: _confirmUnhideAll,
                  child: Text(l10n.mixtapeUnhideAll),
                ),
            ],
          ),
          body: !hasAny
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.visibility_outlined,
                          size: 48,
                          color: theme.colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.6,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.mixtapeHiddenItemsEmpty,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: EdgeInsets.only(bottom: bottomPadding),
                  children: [
                    if (artists.isNotEmpty) ...[
                      _buildSectionHeader(context, l10n.artists),
                      for (final entry in artists)
                        ListTile(
                          leading: const Icon(Icons.person_outline),
                          title: Text(
                            entry.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            key: Key('unhide_artist_${entry.key}'),
                            icon: const Icon(Icons.visibility_outlined),
                            tooltip: l10n.unhide,
                            onPressed: () {
                              unawaited(
                                service.setArtistsHidden([
                                  entry.artist,
                                ], hidden: false),
                              );
                            },
                          ),
                        ),
                    ],
                    if (albums.isNotEmpty) ...[
                      _buildSectionHeader(context, l10n.albums),
                      for (final entry in albums)
                        ListTile(
                          leading: const Icon(Icons.album_outlined),
                          title: Text(
                            entry.album,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: entry.artist.isNotEmpty
                              ? Text(
                                  entry.artist,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                )
                              : null,
                          trailing: IconButton(
                            key: Key('unhide_album_${entry.key}'),
                            icon: const Icon(Icons.visibility_outlined),
                            tooltip: l10n.unhide,
                            onPressed: () {
                              unawaited(
                                service.setAlbumsHidden([
                                  (artist: entry.artist, album: entry.album),
                                ], hidden: false),
                              );
                            },
                          ),
                        ),
                    ],
                    if (trackIds.isNotEmpty) ...[
                      _buildSectionHeader(context, l10n.tracks),
                      for (final trackId in trackIds) ...[
                        Builder(
                          builder: (context) {
                            final track = _hydratedTracks[trackId];
                            final title =
                                track != null && track.title.isNotEmpty
                                ? track.title
                                : trackId;
                            final subtitle = track != null
                                ? (track.album.isNotEmpty
                                      ? '${track.artist} · ${track.album}'
                                      : track.artist)
                                : null;
                            return ListTile(
                              leading: const Icon(Icons.music_note_outlined),
                              title: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: subtitle != null && subtitle.isNotEmpty
                                  ? Text(
                                      subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    )
                                  : null,
                              trailing: IconButton(
                                key: Key('unhide_track_$trackId'),
                                icon: const Icon(Icons.visibility_outlined),
                                tooltip: l10n.unhide,
                                onPressed: () {
                                  unawaited(
                                    service.setTracksHidden([
                                      trackId,
                                    ], hidden: false),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ],
                ),
        );
      },
    );
  }
}
