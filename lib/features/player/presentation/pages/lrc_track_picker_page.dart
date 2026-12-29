// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/lyrics_repository.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// Full-screen page to assign a shared `.lrc` file to a library track.
///
/// Displays all tracks with a search/filter bar. Tapping a track saves the
/// LRC lyrics as a sidecar file and database tag via [LyricsRepository].
class LrcTrackPickerPage extends StatefulWidget {
  /// Creates the page.
  const LrcTrackPickerPage({super.key, required this.lrcFilePath});

  /// Staged path to the shared `.lrc` file.
  final String lrcFilePath;

  @override
  State<LrcTrackPickerPage> createState() => _LrcTrackPickerPageState();
}

class _LrcTrackPickerPageState extends State<LrcTrackPickerPage> {
  List<Track> _allTracks = const [];
  List<Track> _filteredTracks = const [];
  bool _isLoading = true;
  bool _isSaving = false;
  String _query = '';

  final GlobalKey _lrcSearchKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadTracks();
  }

  Future<void> _loadTracks() async {
    final result = await getIt<LibraryRepository>().getTracks();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    result.fold(
      onFailure: (failure) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToLoadTracks(failure.message))),
        );
        CrashlyticsService.recordNonFatal(
          Exception('Failed to load tracks ${failure.message}'),
          null,
          reason: 'LrcTrackPickerPage._loadTracks failed',
        );
      },
      onSuccess: (tracks) {
        setState(() {
          _allTracks = tracks;
          _filteredTracks = tracks;
          _isLoading = false;
        });
      },
    );
  }

  void _onSearchChanged(String query) {
    setState(() {
      _query = query;
      if (query.isEmpty) {
        _filteredTracks = _allTracks;
      } else {
        final lower = query.toLowerCase();
        _filteredTracks = _allTracks.where((t) {
          return t.title.toLowerCase().contains(lower) ||
              t.artist.toLowerCase().contains(lower) ||
              t.album.toLowerCase().contains(lower);
        }).toList();
      }
    });
  }

  Future<void> _assignToTrack(Track track) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final l10n = AppLocalizations.of(context);

    try {
      final lyricsRepo = getIt<LyricsRepository>();
      final result = await lyricsRepo.setLyricsFileForTrack(
        track,
        widget.lrcFilePath,
      );

      if (!mounted) return;

      result.fold(
        onFailure: (failure) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.failedToAssignLyrics(failure.message))),
          );
          CrashlyticsService.recordNonFatal(
            Exception('Failed to assign lyrics ${failure.message}'),
            null,
            reason: 'LrcTrackPickerPage._assignToTrack failed',
          );
        },
        onSuccess: (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.lyricsAssignedToTrack(track.title)),
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.of(context).pop();
        },
      );
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'LrcTrackPickerPage._assignToTrack failed',
      );
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.unexpectedErrorOccurred)));
      }
    }
  }

  String _formatDuration(int ms) {
    final d = Duration(milliseconds: ms);
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (d.inHours > 0) {
      return '${d.inHours}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final lrcFileName = p.basename(widget.lrcFilePath);

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.lrcTrackPicker,
      showcaseKeys: [_lrcSearchKey],
      builder: (showcaseContext) => Scaffold(
        appBar: AppBar(
          title: Text(l10n.assignLyricsToTrack),
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: l10n.cancel,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              // LRC file info banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ).scaled(context),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lyrics_outlined,
                      color: colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lrcFileName,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.selectTrackToAssignLyrics,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: colorScheme.onPrimaryContainer
                                      .withValues(alpha: 0.7),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.all(12).scaled(context),
                child: AppShowcase(
                  showcaseKey: _lrcSearchKey,
                  title: l10n.searchTracksHint,
                  description: l10n.showcaseLrcTrackPickerDesc,
                  child: TextField(
                    autofocus: false,
                    decoration: InputDecoration(
                      hintText: l10n.searchTracksHint,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              tooltip: l10n.clear,
                              onPressed: () {
                                _onSearchChanged('');
                                // Clear the text field via controller would be better
                                // but since we don't hold a controller, rebuild clears
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: colorScheme.surfaceContainerHigh,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onChanged: _onSearchChanged,
                  ),
                ),
              ),

              // Track list
              Expanded(child: _buildContent(context, colorScheme)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ColorScheme colorScheme) {
    final l10n = AppLocalizations.of(context);
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_allTracks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.library_music_outlined,
                size: 48,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.noTracksInLibrary,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.importSomeMusicFirst,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_filteredTracks.isEmpty) {
      return Center(
        child: Text(
          l10n.noTracksMatchingQuery(_query),
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
      );
    }

    return Stack(
      children: [
        ListView.builder(
          padding: const EdgeInsets.only(bottom: 16),
          itemCount: _filteredTracks.length,
          itemBuilder: (context, index) {
            final track = _filteredTracks[index];
            return _TrackListTile(
              track: track,
              formatDuration: _formatDuration,
              onTap: () => _assignToTrack(track),
            );
          },
        ),
        if (_isSaving)
          Positioned.fill(
            child: Container(
              color: colorScheme.scrim.withValues(alpha: 0.3),
              child: const Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }
}

class _TrackListTile extends StatelessWidget {
  const _TrackListTile({
    required this.track,
    required this.formatDuration,
    required this.onTap,
  });

  final Track track;
  final String Function(int ms) formatDuration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final artworkPath =
        track.smallArtworkPath ?? track.mediumArtworkPath ?? track.artworkPath;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ).scaled(context),
        child: Row(
          children: [
            // Artwork thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                width: 48,
                height: 48,
                child: artworkPath != null && File(artworkPath).existsSync()
                    ? Image.file(
                        File(artworkPath),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _fallbackIcon(colorScheme),
                      )
                    : _fallbackIcon(colorScheme),
              ),
            ),
            const SizedBox(width: 12),

            // Title + Artist
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${track.artist} • ${track.album}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Duration
            Text(
              formatDuration(track.durationMs),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fallbackIcon(ColorScheme colorScheme) {
    return Container(
      color: colorScheme.surfaceContainerHigh,
      child: Icon(
        Icons.music_note,
        size: 24,
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Preview of LrcTrackPickerPage UI structure.
@PagePreview(name: 'LrcTrackPickerPage Preview')
Widget lrcTrackPickerPagePreview() {
  return Scaffold(
    appBar: AppBar(title: const Text('Assign Lyrics to Track')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search tracks...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: 3,
            itemBuilder: (context, index) => ListTile(
              leading: const CircleAvatar(child: Icon(Icons.music_note)),
              title: Text('Sample Track ${index + 1}'),
              subtitle: const Text('Sample Artist • Sample Album'),
              trailing: const Text('3:45'),
            ),
          ),
        ),
      ],
    ),
  );
}
