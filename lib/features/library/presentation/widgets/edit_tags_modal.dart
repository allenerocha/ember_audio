// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/database/app_database.dart' show AppDatabase;
import 'package:ember_audio/core/database/genre_mood_seeds.dart';
import 'package:ember_audio/core/database/tag_type_seeds.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/musicbrainz_service.dart';
import 'package:ember_audio/features/library/data/media_duration_reader.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/library/domain/repositories/track_tag_repository.dart';
import 'package:ember_audio/features/library/presentation/bloc/library_bloc.dart';
import 'package:ember_audio/features/library/presentation/widgets/genre_selection_dialog.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ember_audio/core/presentation/widgets/artwork_pie.dart';
import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
import 'package:ember_audio/core/theme/dynamic_theme_service.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Shows a bottom sheet modal to edit tags of one or multiple [tracks].
Future<void> showEditTagsModal(
  BuildContext context,
  List<Track> tracks, {
  String? albumId,
}) async {
  if (tracks.isEmpty) return;

  final isSingle = tracks.length == 1;
  final first = tracks.first;

  final artworkPaths = tracks
      .map((t) => t.artworkPath)
      .where((p) => p != null && p.isNotEmpty)
      .toSet();

  File? newArtworkFile;
  bool removeArtwork = false;

  final titleController = TextEditingController(
    text: isSingle ? first.title.replaceAll('\u0000', '').trim() : '',
  );
  final artistController = TextEditingController(
    text: tracks.every((t) => t.artist == first.artist)
        ? first.artist.replaceAll('\u0000', '').trim()
        : '',
  );
  final albumController = TextEditingController(
    text: tracks.every((t) => t.album == first.album)
        ? first.album.replaceAll('\u0000', '').trim()
        : '',
  );
  final trackNumController = TextEditingController(
    text: isSingle ? (first.trackNumber?.toString() ?? '') : '',
  );
  final discNumController = TextEditingController(
    text: tracks.every((t) => t.discNumber == first.discNumber)
        ? (first.discNumber?.toString() ?? '')
        : '',
  );
  final genreController = TextEditingController(
    text: tracks.every((t) => t.genre == first.genre)
        ? (first.genre?.replaceAll('\u0000', '').trim() ?? '')
        : '',
  );
  final bool hasExplicit = tracks.any((t) => t.isExplicit);
  final bool hasNonExplicit = tracks.any((t) => !t.isExplicit);
  bool? isExplicit = (hasExplicit && hasNonExplicit) ? null : first.isExplicit;
  Map<String, MusicBrainzReleaseTrack>? perTrackMatches;
  bool isFetchingMusicBrainz = false;
  bool isSaving = false;

  // ---------------------------------------------------------------------------
  // Extended raw tags (single-track only).
  // Keyed by UPPER_SNAKE_CASE tag type ID (e.g. 'COMMENT', 'BPM').
  // The fixed fields handled by the main controllers above are excluded.
  // ---------------------------------------------------------------------------
  const fixedTagKeys = {
    'TITLE',
    'ARTIST',
    'ALBUM',
    'ALBUMARTIST',
    'ALBUM_ARTIST',
    'TRACK',
    'TRACKNUMBER',
    'DISCNUMBER',
    'DISC',
    'GENRE',
  };
  // Controllers for extended raw tags.
  final Map<String, TextEditingController> customTagControllers = {};
  // Tags to delete (user cleared the value and wants it removed).
  final Set<String> customTagsToDelete = {};
  List<TrackTagEntry> loadedRawTags = [];
  bool isLoadingTags = true;

  // Load existing tags from DB when opening modal for a single track.
  if (isSingle) {
    final tagRepo = getIt<TrackTagRepository>();
    final result = await tagRepo.getTagsForTrack(first.id);
    result.fold(
      onSuccess: (tags) {
        loadedRawTags = tags;
        for (final tag in tags) {
          if (!fixedTagKeys.contains(tag.tagTypeId)) {
            customTagControllers[tag.tagTypeId] = TextEditingController(
              text: tag.value.replaceAll('\u0000', '').trim(),
            );
          }
        }
      },
      onFailure: (_) {},
    );
  }
  isLoadingTags = false;

  // Combine standard canonical genres and database genres for autocomplete.
  final genreSet = kCanonicalGenres.toSet();
  try {
    final db = getIt<AppDatabase>();
    final genreRows = await db
        .customSelect('SELECT DISTINCT name FROM genres WHERE TRIM(name) != ""')
        .get();
    genreSet.addAll(genreRows.map((r) => r.read<String>('name')));
  } catch (_) {}

  final availableGenres = genreSet.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

  // Guard: ensure context is still valid after the async tag load.
  if (!context.mounted) return;

  try {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext);
        return StatefulBuilder(
          builder: (context, setModalState) {
            String normalize(String text) =>
                text.toLowerCase().replaceAll(RegExp(r'[^\w]'), '');

            Future<void> autoFillFromMusicBrainz() async {
              final artistName = artistController.text.trim().isNotEmpty
                  ? artistController.text.trim()
                  : (first.artist.isNotEmpty ? first.artist : '');
              final albumName = albumController.text.trim().isNotEmpty
                  ? albumController.text.trim()
                  : (first.album.isNotEmpty ? first.album : '');

              if (artistName.isEmpty || albumName.isEmpty) {
                ScaffoldMessenger.of(sheetContext).showSnackBar(
                  SnackBar(content: Text(l10n.musicBrainzEnterArtistAlbum)),
                );
                return;
              }

              setModalState(() => isFetchingMusicBrainz = true);

              try {
                final mbService = getIt<MusicBrainzService>();
                List<MusicBrainzReleaseTrack>? mbTracks;

                // 1. First check for MusicBrainz id tags in audio file and database
                String? releaseMbid;
                if (isSingle) {
                  for (final entry in loadedRawTags) {
                    final key = entry.tagTypeId.toUpperCase();
                    if (key == 'MUSICBRAINZ_ALBUMID' ||
                        key == 'MUSICBRAINZ_RELEASEID' ||
                        key == 'MUSICBRAINZ_RELEASEGROUPID' ||
                        key == 'MUSICBRAINZ ALBUM ID' ||
                        key == 'MUSICBRAINZ RELEASE ID' ||
                        key == 'MUSICBRAINZ RELEASE GROUP ID') {
                      final parsed = mbService.parseMbid(entry.value);
                      if (parsed != null) {
                        releaseMbid = parsed;
                        break;
                      }
                    }
                  }
                  if (releaseMbid == null) {
                    for (final entry in customTagControllers.entries) {
                      final key = entry.key.toUpperCase();
                      if (key == 'MUSICBRAINZ_ALBUMID' ||
                          key == 'MUSICBRAINZ_RELEASEID' ||
                          key == 'MUSICBRAINZ_RELEASEGROUPID' ||
                          key == 'MUSICBRAINZ ALBUM ID' ||
                          key == 'MUSICBRAINZ RELEASE ID' ||
                          key == 'MUSICBRAINZ RELEASE GROUP ID') {
                        final parsed = mbService.parseMbid(entry.value.text);
                        if (parsed != null) {
                          releaseMbid = parsed;
                          break;
                        }
                      }
                    }
                  }
                }

                releaseMbid ??= await mbService.resolveAlbumMbid(
                  albumId: isSingle
                      ? first.albumId
                      : (albumId ?? first.albumId),
                  trackId: first.id,
                  trackIds: tracks.map((t) => t.id).toList(),
                  filePath: first.path,
                  albumTitle: albumName,
                  artistName: artistName,
                );

                if (releaseMbid != null) {
                  mbTracks = await mbService.fetchReleaseTracksById(
                    releaseMbid,
                    artistName: artistName,
                    albumName: albumName,
                  );
                }

                // If still null and editing a single track, check for track recording MBID
                if (mbTracks == null && isSingle) {
                  String? trackMbid;
                  for (final entry in loadedRawTags) {
                    final key = entry.tagTypeId.toUpperCase();
                    if (key == 'MUSICBRAINZ_TRACKID' ||
                        key == 'MUSICBRAINZ_RECORDINGID' ||
                        key == 'MUSICBRAINZ TRACK ID' ||
                        key == 'MUSICBRAINZ RECORDING ID') {
                      final parsed = mbService.parseMbid(entry.value);
                      if (parsed != null) {
                        trackMbid = parsed;
                        break;
                      }
                    }
                  }
                  if (trackMbid == null) {
                    for (final entry in customTagControllers.entries) {
                      final key = entry.key.toUpperCase();
                      if (key == 'MUSICBRAINZ_TRACKID' ||
                          key == 'MUSICBRAINZ_RECORDINGID' ||
                          key == 'MUSICBRAINZ TRACK ID' ||
                          key == 'MUSICBRAINZ RECORDING ID') {
                        final parsed = mbService.parseMbid(entry.value.text);
                        if (parsed != null) {
                          trackMbid = parsed;
                          break;
                        }
                      }
                    }
                  }
                  trackMbid ??= await mbService.resolveTrackMbid(
                    trackId: first.id,
                    filePath: first.path,
                    trackTitle: first.title,
                    artistName: artistName,
                  );
                  if (trackMbid != null) {
                    final singleMbTrack = await mbService.lookupTrackByMbid(
                      trackMbid,
                    );
                    if (singleMbTrack != null) {
                      mbTracks = [
                        MusicBrainzReleaseTrack(
                          title: singleMbTrack.title,
                          artistName: singleMbTrack.artistName,
                          albumName: singleMbTrack.albumName,
                          genre: singleMbTrack.genres.isNotEmpty
                              ? singleMbTrack.genres.first.name
                              : null,
                          genres: singleMbTrack.genres,
                          mbid: singleMbTrack.mbid,
                        ),
                      ];
                    }
                  }
                }

                // 2. Otherwise fall back to track name, artist, and album
                if (mbTracks == null || mbTracks.isEmpty) {
                  if (artistName.isEmpty || albumName.isEmpty) {
                    if (sheetContext.mounted) {
                      ScaffoldMessenger.of(sheetContext).showSnackBar(
                        SnackBar(
                          content: Text(l10n.musicBrainzEnterArtistAlbum),
                        ),
                      );
                    }
                    return;
                  }

                  final candidates = await mbService.searchReleases(
                    artistName,
                    albumName,
                  );

                  if (candidates == null || candidates.isEmpty) {
                    if (sheetContext.mounted) {
                      ScaffoldMessenger.of(sheetContext).showSnackBar(
                        SnackBar(
                          content: Text(
                            l10n.musicBrainzNoReleaseFound(
                              artistName,
                              albumName,
                            ),
                          ),
                        ),
                      );
                    }
                    return;
                  }

                  MusicBrainzReleaseCandidate? selectedRelease;
                  for (final c in candidates) {
                    if (c.title.trim().toLowerCase() ==
                        albumName.trim().toLowerCase()) {
                      selectedRelease = c;
                      break;
                    }
                  }

                  if (selectedRelease == null) {
                    if (candidates.length > 1) {
                      if (sheetContext.mounted) {
                        selectedRelease =
                            await showDialog<MusicBrainzReleaseCandidate>(
                              context: sheetContext,
                              builder: (dialogContext) => AlertDialog(
                                title: Text(l10n.selectRelease),
                                content: SizedBox(
                                  width: double.maxFinite,
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    itemCount: candidates.length,
                                    separatorBuilder: (context, index) =>
                                        const Divider(),
                                    itemBuilder: (context, idx) {
                                      final c = candidates[idx];
                                      final subtitleParts = <String>[];
                                      if (c.artist != null) {
                                        subtitleParts.add(c.artist!);
                                      }
                                      if (c.date != null) {
                                        subtitleParts.add(c.date!);
                                      }
                                      if (c.trackCount != null) {
                                        subtitleParts.add(
                                          l10n.tracksCount(c.trackCount!),
                                        );
                                      }
                                      if (c.status != null) {
                                        subtitleParts.add(c.status!);
                                      }
                                      return ListTile(
                                        title: Text(c.title),
                                        subtitle: Text(
                                          subtitleParts.join(' · '),
                                        ),
                                        onTap: () =>
                                            Navigator.of(dialogContext).pop(c),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            );
                      }
                    } else {
                      selectedRelease = candidates.first;
                    }
                  }

                  if (selectedRelease == null) {
                    // User cancelled selection
                    return;
                  }

                  mbTracks = await mbService.fetchReleaseTracksById(
                    selectedRelease.id,
                    artistName: artistName,
                    albumName: albumName,
                  );

                  if (mbTracks == null || mbTracks.isEmpty) {
                    if (sheetContext.mounted) {
                      ScaffoldMessenger.of(sheetContext).showSnackBar(
                        SnackBar(
                          content: Text(
                            l10n.musicBrainzNoTracksFound(
                              artistName,
                              albumName,
                            ),
                          ),
                        ),
                      );
                    }
                    return;
                  }
                }

                final matches = <String, MusicBrainzReleaseTrack>{};
                // int matchCount = 0;

                // Set common fields from first MB track / release metadata only if they are empty
                if (artistController.text.trim().isEmpty &&
                    mbTracks.first.artistName != null &&
                    mbTracks.first.artistName!.isNotEmpty) {
                  artistController.text = mbTracks.first.artistName!;
                }
                if (albumController.text.trim().isEmpty &&
                    mbTracks.first.albumName != null &&
                    mbTracks.first.albumName!.isNotEmpty) {
                  albumController.text = mbTracks.first.albumName!;
                }
                final allMbGenresMap = <String, MusicBrainzGenre>{};
                for (final t in mbTracks) {
                  for (final g in t.genres) {
                    if (g.name.trim().isNotEmpty &&
                        !allMbGenresMap.containsKey(g.name.toLowerCase())) {
                      allMbGenresMap[g.name.toLowerCase()] = g;
                    }
                  }
                }
                final allMbGenres = allMbGenresMap.values.toList();
                if (allMbGenres.length > 1) {
                  if (sheetContext.mounted) {
                    final selectedGenre = await GenreSelectionDialog.show(
                      sheetContext,
                      genres: allMbGenres,
                    );
                    if (selectedGenre != null && selectedGenre.isNotEmpty) {
                      genreController.text = selectedGenre;
                    }
                  }
                } else if (allMbGenres.length == 1) {
                  if (genreController.text.trim().isEmpty) {
                    genreController.text = allMbGenres.first.name;
                  }
                }

                if (isSingle) {
                  final localNorm = normalize(first.title);
                  final matchedMb = mbTracks.firstWhere(
                    (m) =>
                        (first.musicBrainzId != null &&
                            first.musicBrainzId!.isNotEmpty &&
                            m.mbid == first.musicBrainzId) ||
                        normalize(m.title) == localNorm ||
                        (first.trackNumber != null &&
                            m.position == first.trackNumber),
                    orElse: () => mbTracks!.first,
                  );

                  if (titleController.text.trim().isEmpty) {
                    titleController.text = matchedMb.title;
                  }
                  if (trackNumController.text.trim().isEmpty &&
                      matchedMb.position != null) {
                    trackNumController.text = matchedMb.position.toString();
                  }
                  if (discNumController.text.trim().isEmpty &&
                      matchedMb.discNumber != null) {
                    discNumController.text = matchedMb.discNumber.toString();
                  }
                  if (artistController.text.trim().isEmpty &&
                      matchedMb.artistName != null &&
                      matchedMb.artistName!.isNotEmpty) {
                    artistController.text = matchedMb.artistName!;
                  }
                  if (albumController.text.trim().isEmpty &&
                      matchedMb.albumName != null &&
                      matchedMb.albumName!.isNotEmpty) {
                    albumController.text = matchedMb.albumName!;
                  }
                  if (genreController.text.trim().isEmpty &&
                      matchedMb.genre != null &&
                      matchedMb.genre!.isNotEmpty) {
                    genreController.text = matchedMb.genre!;
                  }
                  matches[first.id] = matchedMb;
                  // matchCount = 1;
                } else {
                  final remainingMb = List<MusicBrainzReleaseTrack>.from(
                    mbTracks,
                  );

                  for (int i = 0; i < tracks.length; i++) {
                    final localTrack = tracks[i];
                    final localNorm = normalize(localTrack.title);

                    // 0) MBID match
                    if (localTrack.musicBrainzId != null &&
                        localTrack.musicBrainzId!.isNotEmpty) {
                      int idx = remainingMb.indexWhere(
                        (m) => m.mbid == localTrack.musicBrainzId,
                      );
                      if (idx != -1) {
                        matches[localTrack.id] = remainingMb.removeAt(idx);
                        // matchCount++;
                        continue;
                      }
                    }

                    // 1) Title match
                    int idx = remainingMb.indexWhere(
                      (m) => normalize(m.title) == localNorm,
                    );
                    if (idx != -1) {
                      matches[localTrack.id] = remainingMb.removeAt(idx);
                      // matchCount++;
                      continue;
                    }

                    // 2) Track number match
                    if (localTrack.trackNumber != null) {
                      idx = remainingMb.indexWhere(
                        (m) => m.position == localTrack.trackNumber,
                      );
                      if (idx != -1) {
                        matches[localTrack.id] = remainingMb.removeAt(idx);
                        // matchCount++;
                        continue;
                      }
                    }

                    // 3) Index position match
                    if (i < mbTracks.length) {
                      matches[localTrack.id] = mbTracks[i];
                      // matchCount++;
                    }
                  }
                }

                perTrackMatches = matches;

                // if (sheetContext.mounted) {
                //   ScaffoldMessenger.of(sheetContext).showSnackBar(
                //     SnackBar(
                //       content: Text(
                //         l10n.musicBrainzAutoFilledCount(matchCount),
                //       ),
                //     ),
                //   );
                // }
              } catch (e) {
                if (sheetContext.mounted) {
                  ScaffoldMessenger.of(sheetContext).showSnackBar(
                    SnackBar(
                      content: Text(
                        e.toString().contains('SocketException') ||
                                e.toString().contains('Failed host lookup')
                            ? l10n.musicBrainzConnectionError
                            : l10n.musicBrainzFetchFailed(e.toString()),
                      ),
                    ),
                  );
                }
              } finally {
                setModalState(() => isFetchingMusicBrainz = false);
              }
            }

            Future<void> pickArtwork() async {
              try {
                final result = await FilePicker.platform.pickFiles(
                  type: FileType.image,
                );
                if (result != null && result.files.single.path != null) {
                  if (!sheetContext.mounted) return;
                  final picked = File(result.files.single.path!);
                  setModalState(() {
                    newArtworkFile = picked;
                    removeArtwork = false;
                  });
                }
              } on PlatformException catch (e) {
                if (e.code != 'already_active') rethrow;
              }
            }

            final bool hasCurrentArtwork =
                !removeArtwork &&
                (newArtworkFile != null || artworkPaths.isNotEmpty);

            final mediaQuery = MediaQuery.of(sheetContext);
            final bottomInset = mediaQuery.viewInsets.bottom;

            return AnimatedPadding(
              padding: EdgeInsets.only(bottom: bottomInset),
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
                      maxHeight: mediaQuery.size.height * 0.85,
                    ),
                    child: GestureDetector(
                      onTap: () => FocusScope.of(sheetContext).unfocus(),
                      behavior: HitTestBehavior.translucent,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Center(
                            child: Container(
                              margin: const EdgeInsets.only(top: 12, bottom: 4),
                              width: 36,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant
                                    .withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          isSingle
                                              ? l10n.editTrackTags
                                              : l10n.editTagsCount(
                                                  tracks.length,
                                                ),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleLarge,
                                        ),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed:
                                            (isFetchingMusicBrainz || isSaving)
                                            ? null
                                            : autoFillFromMusicBrainz,
                                        icon: isFetchingMusicBrainz
                                            ? const SizedBox(
                                                width: 16,
                                                height: 16,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                              )
                                            : SvgPicture.asset(
                                                AppAssets
                                                    .metaBrainzLogoNoTextSvg,
                                                width: 18,
                                                height: 18,
                                              ),
                                        label: Text(l10n.autoFill),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Center(
                                    child: Column(
                                      children: [
                                        InkWell(
                                          onTap:
                                              (isSaving ||
                                                  isFetchingMusicBrainz)
                                              ? null
                                              : pickArtwork,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                child: Builder(
                                                  builder: (context) {
                                                    if (newArtworkFile !=
                                                        null) {
                                                      return Image.file(
                                                        newArtworkFile!,
                                                        width: 120,
                                                        height: 120,
                                                        cacheWidth: 360,
                                                        cacheHeight: 360,
                                                        fit: BoxFit.cover,
                                                      );
                                                    }
                                                    if (!removeArtwork &&
                                                        artworkPaths
                                                            .isNotEmpty) {
                                                      return Image.file(
                                                        File(
                                                          artworkPaths.first!,
                                                        ),
                                                        width: 120,
                                                        height: 120,
                                                        cacheWidth: 360,
                                                        cacheHeight: 360,
                                                        fit: BoxFit.cover,
                                                      );
                                                    }
                                                    return Container(
                                                      width: 120,
                                                      height: 120,
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .surfaceContainerHighest,
                                                      child: Icon(
                                                        Icons
                                                            .add_a_photo_outlined,
                                                        size: 40,
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                              if (newArtworkFile == null &&
                                                  !removeArtwork &&
                                                  artworkPaths.length > 1) ...[
                                                Container(
                                                  width: 120,
                                                  height: 120,
                                                  decoration: BoxDecoration(
                                                    color: Colors.black
                                                        .withValues(alpha: 0.5),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12,
                                                        ),
                                                  ),
                                                ),
                                                Text(
                                                  l10n.multipleArtworksCount(
                                                    artworkPaths.length,
                                                  ),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleMedium
                                                      ?.copyWith(
                                                        color: Colors.white,
                                                      ),
                                                ),
                                              ] else ...[
                                                Container(
                                                  width: 120,
                                                  height: 120,
                                                  decoration: BoxDecoration(
                                                    color: Colors.black
                                                        .withValues(
                                                          alpha: 0.25,
                                                        ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12,
                                                        ),
                                                  ),
                                                  child: const Center(
                                                    child: Icon(
                                                      Icons.edit_outlined,
                                                      color: Colors.white,
                                                      size: 28,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            OutlinedButton.icon(
                                              onPressed:
                                                  (isSaving ||
                                                      isFetchingMusicBrainz)
                                                  ? null
                                                  : pickArtwork,
                                              icon: const Icon(
                                                Icons.image,
                                                size: 18,
                                              ),
                                              label: Text(
                                                hasCurrentArtwork
                                                    ? l10n.change
                                                    : l10n.setCover,
                                              ),
                                            ),
                                            if (hasCurrentArtwork) ...[
                                              const SizedBox(width: 8),
                                              TextButton(
                                                onPressed:
                                                    (isSaving ||
                                                        isFetchingMusicBrainz)
                                                    ? null
                                                    : () {
                                                        setModalState(() {
                                                          newArtworkFile = null;
                                                          removeArtwork = true;
                                                        });
                                                      },
                                                child: Text(
                                                  l10n.remove,
                                                  style: TextStyle(
                                                    color: Theme.of(
                                                      context,
                                                    ).colorScheme.error,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  TextField(
                                    controller: titleController,
                                    enabled: isSingle,
                                    decoration: InputDecoration(
                                      labelText: l10n.title,
                                      border: const OutlineInputBorder(),
                                      helperText: isSingle
                                          ? null
                                          : l10n.titleCannotBeEditedMulti,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: artistController,
                                    decoration: InputDecoration(
                                      labelText: l10n.artist,
                                      border: const OutlineInputBorder(),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: albumController,
                                    decoration: InputDecoration(
                                      labelText: l10n.album,
                                      border: const OutlineInputBorder(),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: trackNumController,
                                          enabled: isSingle,
                                          keyboardType: TextInputType.number,
                                          decoration: InputDecoration(
                                            labelText: l10n.trackNumberLabel,
                                            border: const OutlineInputBorder(),
                                            helperText: isSingle
                                                ? null
                                                : l10n.notApplicableMultiSelect,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: TextField(
                                          controller: discNumController,
                                          keyboardType: TextInputType.number,
                                          decoration: InputDecoration(
                                            labelText: l10n.discNumberLabel,
                                            border: const OutlineInputBorder(),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: genreController,
                                    decoration: InputDecoration(
                                      labelText: l10n.genre,
                                      border: const OutlineInputBorder(),
                                    ),
                                    onChanged: (val) {
                                      setModalState(() {});
                                    },
                                  ),
                                  if (genreController.text
                                      .trim()
                                      .isNotEmpty) ...[
                                    Builder(
                                      builder: (context) {
                                        final query = genreController.text
                                            .trim()
                                            .toLowerCase();
                                        final matches = availableGenres
                                            .where(
                                              (g) => g.toLowerCase().contains(
                                                query,
                                              ),
                                            )
                                            .take(8)
                                            .toList();
                                        final isExactMatch =
                                            matches.length == 1 &&
                                            matches.first.toLowerCase() ==
                                                query;

                                        if (matches.isEmpty || isExactMatch) {
                                          return const SizedBox.shrink();
                                        }

                                        return Container(
                                          margin: const EdgeInsets.only(
                                            top: 4.0,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.surfaceContainerHigh,
                                            borderRadius: BorderRadius.circular(
                                              8.0,
                                            ),
                                            border: Border.all(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.outlineVariant,
                                            ),
                                          ),
                                          constraints: const BoxConstraints(
                                            maxHeight: 180,
                                          ),
                                          child: ListView.separated(
                                            padding: EdgeInsets.zero,
                                            shrinkWrap: true,
                                            itemCount: matches.length,
                                            separatorBuilder:
                                                (context, index) =>
                                                    const Divider(height: 1),
                                            itemBuilder: (context, index) {
                                              final match = matches[index];
                                              return ListTile(
                                                dense: true,
                                                title: Text(
                                                  match,
                                                  style: Theme.of(
                                                    context,
                                                  ).textTheme.bodyMedium,
                                                ),
                                                onTap: () {
                                                  genreController.text = match;
                                                  setModalState(() {});
                                                },
                                              );
                                            },
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  CheckboxListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(l10n.explicitContent),
                                    tristate: true,
                                    value: isExplicit,
                                    onChanged: (val) {
                                      setModalState(() => isExplicit = val);
                                    },
                                  ),

                                  // -------------------------------------------------------
                                  // Extended raw tags section (single-track only)
                                  // -------------------------------------------------------
                                  if (isSingle) ...[
                                    const SizedBox(height: 16),
                                    const Divider(),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            l10n.allTags,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleSmall,
                                          ),
                                        ),
                                        TextButton.icon(
                                          icon: const Icon(Icons.add, size: 16),
                                          label: Text(l10n.addTag),
                                          onPressed:
                                              (isSaving ||
                                                  isFetchingMusicBrainz)
                                              ? null
                                              : () async {
                                                  // Show dialog to add a new custom tag.
                                                  final tagKeyController =
                                                      TextEditingController();
                                                  final tagValueController =
                                                      TextEditingController();

                                                  final confirmed = await showDialog<bool>(
                                                    context: sheetContext,
                                                    builder: (ctx) => AlertDialog(
                                                      title: Text(l10n.addTag),
                                                      content: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Autocomplete<String>(
                                                            optionsBuilder:
                                                                (
                                                                  TextEditingValue
                                                                  textEditingValue,
                                                                ) {
                                                                  final query =
                                                                      textEditingValue
                                                                          .text
                                                                          .trim()
                                                                          .toUpperCase();
                                                                  final suggestions =
                                                                      kStandardTagTypes
                                                                          .map(
                                                                            (
                                                                              t,
                                                                            ) =>
                                                                                t.id,
                                                                          )
                                                                          .toList();
                                                                  if (query
                                                                      .isEmpty) {
                                                                    return suggestions;
                                                                  }
                                                                  return suggestions.where(
                                                                    (id) => id
                                                                        .contains(
                                                                          query,
                                                                        ),
                                                                  );
                                                                },
                                                            onSelected:
                                                                (
                                                                  String
                                                                  selection,
                                                                ) {
                                                                  tagKeyController
                                                                          .text =
                                                                      selection;
                                                                },
                                                            fieldViewBuilder:
                                                                (
                                                                  context,
                                                                  fieldController,
                                                                  focusNode,
                                                                  onFieldSubmitted,
                                                                ) {
                                                                  return TextField(
                                                                    controller:
                                                                        fieldController,
                                                                    focusNode:
                                                                        focusNode,
                                                                    onChanged: (val) {
                                                                      tagKeyController
                                                                              .text =
                                                                          val;
                                                                    },
                                                                    decoration: InputDecoration(
                                                                      labelText:
                                                                          l10n.tagName,
                                                                      hintText:
                                                                          l10n.tagHint,
                                                                      border:
                                                                          const OutlineInputBorder(),
                                                                    ),
                                                                    textCapitalization:
                                                                        TextCapitalization
                                                                            .characters,
                                                                    onSubmitted:
                                                                        (
                                                                          value,
                                                                        ) =>
                                                                            onFieldSubmitted(),
                                                                  );
                                                                },
                                                          ),
                                                          const SizedBox(
                                                            height: 12,
                                                          ),
                                                          TextField(
                                                            controller:
                                                                tagValueController,
                                                            decoration:
                                                                InputDecoration(
                                                                  labelText:
                                                                      l10n.value,
                                                                  border:
                                                                      const OutlineInputBorder(),
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                      actions: [
                                                        TextButton(
                                                          onPressed: () =>
                                                              Navigator.pop(
                                                                ctx,
                                                                false,
                                                              ),
                                                          child: Text(
                                                            l10n.cancel,
                                                          ),
                                                        ),
                                                        FilledButton(
                                                          onPressed: () =>
                                                              Navigator.pop(
                                                                ctx,
                                                                true,
                                                              ),
                                                          child: Text(
                                                            l10n.save,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );

                                                  final key = tagKeyController
                                                      .text
                                                      .replaceAll('\u0000', '')
                                                      .trim()
                                                      .toUpperCase();
                                                  final value =
                                                      tagValueController.text
                                                          .replaceAll(
                                                            '\u0000',
                                                            '',
                                                          )
                                                          .trim();
                                                  tagKeyController.dispose();
                                                  tagValueController.dispose();

                                                  if (confirmed == true) {
                                                    if (key.isNotEmpty) {
                                                      setModalState(() {
                                                        customTagControllers[key] =
                                                            TextEditingController(
                                                              text: value,
                                                            );
                                                        customTagsToDelete
                                                            .remove(key);
                                                      });
                                                    }
                                                  }
                                                },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    if (isLoadingTags)
                                      const Center(
                                        child: Padding(
                                          padding: EdgeInsets.all(8),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      )
                                    else
                                      ...customTagControllers.entries.map((
                                        entry,
                                      ) {
                                        final tagId = entry.key;
                                        final ctrl = entry.value;
                                        // Find display name from loaded tags or use key.
                                        final loadedEntry = loadedRawTags
                                            .where((t) => t.tagTypeId == tagId)
                                            .firstOrNull;
                                        final displayName =
                                            loadedEntry?.displayName ?? tagId;
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: TextField(
                                                  controller: ctrl,
                                                  decoration: InputDecoration(
                                                    labelText: displayName,
                                                    border:
                                                        const OutlineInputBorder(),
                                                    suffixIcon:
                                                        loadedEntry
                                                                ?.isStandard ==
                                                            false
                                                        ? Tooltip(
                                                            message:
                                                                l10n.customTag,
                                                            child: const Icon(
                                                              Icons
                                                                  .label_important_outline,
                                                              size: 16,
                                                            ),
                                                          )
                                                        : null,
                                                  ),
                                                  enabled:
                                                      !isSaving &&
                                                      !isFetchingMusicBrainz,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              IconButton(
                                                icon: const Icon(
                                                  Icons.delete_outline,
                                                ),
                                                tooltip: l10n.removeTag,
                                                onPressed:
                                                    (isSaving ||
                                                        isFetchingMusicBrainz)
                                                    ? null
                                                    : () {
                                                        setModalState(() {
                                                          customTagControllers
                                                              .remove(tagId);
                                                          customTagsToDelete
                                                              .add(tagId);
                                                        });
                                                      },
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                  ],
                                  const SizedBox(height: 24),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              border: Border(
                                top: BorderSide(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.outlineVariant,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: (isSaving || isFetchingMusicBrainz)
                                      ? null
                                      : () => Navigator.pop(sheetContext),
                                  child: Text(l10n.cancel),
                                ),
                                const SizedBox(width: 8),
                                FilledButton(
                                  onPressed: (isSaving || isFetchingMusicBrainz)
                                      ? null
                                      : () async {
                                          setModalState(() => isSaving = true);
                                          try {
                                            final libraryRepo =
                                                getIt<LibraryRepository>();
                                            final newArtist = artistController
                                                .text
                                                .trim();
                                            final newAlbum = albumController
                                                .text
                                                .trim();
                                            final newGenre = genreController
                                                .text
                                                .trim();
                                            final newDiscNum = int.tryParse(
                                              discNumController.text.trim(),
                                            );
                                            final editedCustomTags =
                                                <String, String>{};
                                            if (isSingle) {
                                              for (final entry
                                                  in customTagControllers
                                                      .entries) {
                                                final value = entry.value.text
                                                    .replaceAll('\u0000', '')
                                                    .trim();
                                                if (value.isNotEmpty) {
                                                  editedCustomTags[entry.key] =
                                                      value;
                                                }
                                              }
                                            }
                                            final editedYear = isSingle
                                                ? MediaDurationReader.parseReleaseYear(
                                                    editedCustomTags,
                                                  )
                                                : null;
                                            final editedAlbumMbid = isSingle
                                                ? MediaDurationReader.extractAlbumMusicBrainzId(
                                                    editedCustomTags,
                                                  )
                                                : null;
                                            final updatedTracks = <Track>[];
                                            final artworkChanged =
                                                newArtworkFile != null ||
                                                removeArtwork;
                                            for (final t in tracks) {
                                              final matchedMb =
                                                  perTrackMatches?[t.id];
                                              final String? updatedArtworkPath =
                                                  newArtworkFile != null
                                                  ? newArtworkFile!.path
                                                  : (removeArtwork
                                                        ? ''
                                                        : t.artworkPath);

                                              final updatedTrack = t.copyWith(
                                                artworkPath: updatedArtworkPath,
                                                smallArtworkPath: artworkChanged
                                                    ? ''
                                                    : t.smallArtworkPath,
                                                mediumArtworkPath:
                                                    artworkChanged
                                                    ? ''
                                                    : t.mediumArtworkPath,
                                                largeArtworkPath: artworkChanged
                                                    ? ''
                                                    : t.largeArtworkPath,
                                                title: isSingle
                                                    ? titleController.text
                                                          .trim()
                                                    : (t.title.trim().isEmpty
                                                          ? (matchedMb?.title ??
                                                                t.title)
                                                          : t.title),
                                                artist: newArtist.isNotEmpty
                                                    ? newArtist
                                                    : (t.artist.trim().isEmpty
                                                          ? (matchedMb
                                                                    ?.artistName ??
                                                                t.artist)
                                                          : t.artist),
                                                album: newAlbum.isNotEmpty
                                                    ? newAlbum
                                                    : (t.album.trim().isEmpty
                                                          ? (matchedMb
                                                                    ?.albumName ??
                                                                t.album)
                                                          : t.album),
                                                musicBrainzId:
                                                    matchedMb?.mbid ??
                                                    t.musicBrainzId,
                                                albumMusicBrainzId:
                                                    editedAlbumMbid ??
                                                    t.albumMusicBrainzId,
                                                year: editedYear ?? t.year,
                                                trackNumber: isSingle
                                                    ? int.tryParse(
                                                        trackNumController.text
                                                            .trim(),
                                                      )
                                                    : (t.trackNumber == null ||
                                                              t.trackNumber == 0
                                                          ? (matchedMb
                                                                    ?.position ??
                                                                t.trackNumber)
                                                          : t.trackNumber),
                                                discNumber:
                                                    t.discNumber == null ||
                                                        t.discNumber == 0
                                                    ? (matchedMb?.discNumber ??
                                                          (newDiscNum ??
                                                              t.discNumber))
                                                    : t.discNumber,
                                                genre: newGenre.isNotEmpty
                                                    ? newGenre
                                                    : ((t.genre == null ||
                                                              t.genre!
                                                                  .trim()
                                                                  .isEmpty)
                                                          ? (matchedMb?.genre ??
                                                                t.genre)
                                                          : t.genre),
                                                genres: () {
                                                  final set = <String>{};
                                                  if (newGenre.isNotEmpty) {
                                                    set.add(newGenre);
                                                  }
                                                  if (matchedMb != null) {
                                                    for (final g
                                                        in matchedMb.genres) {
                                                      if (g.name
                                                          .trim()
                                                          .isNotEmpty) {
                                                        set.add(g.name.trim());
                                                      }
                                                    }
                                                  }
                                                  if (set.isEmpty) {
                                                    set.addAll(t.genres);
                                                  }
                                                  return set.toList();
                                                }(),
                                                isExplicit:
                                                    isExplicit ?? t.isExplicit,
                                              );
                                              updatedTracks.add(updatedTrack);
                                            }

                                            final savedTracks = <Track>[];
                                            for (final updatedTrack
                                                in updatedTracks) {
                                              final res = await libraryRepo
                                                  .upsertTrack(updatedTrack);
                                              res.fold(
                                                onSuccess: (saved) =>
                                                    savedTracks.add(saved),
                                                onFailure: (_) => savedTracks
                                                    .add(updatedTrack),
                                              );
                                            }

                                            if (artworkChanged) {
                                              try {
                                                PaintingBinding
                                                    .instance
                                                    .imageCache
                                                    .clear();
                                                PaintingBinding
                                                    .instance
                                                    .imageCache
                                                    .clearLiveImages();
                                              } catch (_) {}
                                              ArtworkPie.clearCache();
                                              MediaTileMetrics.clearCache();
                                              try {
                                                final dynamicTheme =
                                                    getIt<
                                                      DynamicThemeService
                                                    >();
                                                for (final t in savedTracks) {
                                                  dynamicTheme.invalidate(t.id);
                                                }
                                              } catch (_) {}
                                            }

                                            // Also write all custom tag changes
                                            // to the TrackTags table (single-track).
                                            if (isSingle) {
                                              final tagRepo =
                                                  getIt<TrackTagRepository>();

                                              // Collect changed/added tags.
                                              final changedTags =
                                                  <String, String>{};
                                              for (final entry
                                                  in customTagControllers
                                                      .entries) {
                                                final value = entry.value.text
                                                    .replaceAll('\u0000', '')
                                                    .trim();
                                                if (value.isNotEmpty) {
                                                  changedTags[entry.key] =
                                                      value;
                                                } else {
                                                  customTagsToDelete.add(
                                                    entry.key,
                                                  );
                                                }
                                              }

                                              if (changedTags.isNotEmpty) {
                                                await tagRepo.upsertTags(
                                                  first.id,
                                                  changedTags,
                                                );
                                              }

                                              // Delete removed tags.
                                              for (final key
                                                  in customTagsToDelete) {
                                                await tagRepo.deleteTag(
                                                  first.id,
                                                  key,
                                                );
                                              }
                                            }

                                            if (context.mounted) {
                                              context.read<LibraryBloc>().add(
                                                const LibraryStarted(),
                                              );
                                              if (savedTracks.isNotEmpty) {
                                                context.read<PlayerBloc>().add(
                                                  PlayerTracksUpdated(
                                                    savedTracks,
                                                  ),
                                                );
                                              }
                                              Navigator.pop(sheetContext);
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    l10n.updatedTagsCount(
                                                      tracks.length,
                                                    ),
                                                  ),
                                                ),
                                              );
                                            }
                                          } finally {
                                            if (sheetContext.mounted) {
                                              setModalState(
                                                () => isSaving = false,
                                              );
                                            }
                                          }
                                        },
                                  child: isSaving
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Text(l10n.save),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  } finally {
    titleController.dispose();
    artistController.dispose();
    albumController.dispose();
    trackNumController.dispose();
    discNumController.dispose();
    genreController.dispose();
    for (final ctrl in customTagControllers.values) {
      ctrl.dispose();
    }
  }
}
