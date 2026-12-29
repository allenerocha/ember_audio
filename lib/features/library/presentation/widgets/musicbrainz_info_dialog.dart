// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/musicbrainz_service.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Modal dialog displaying MusicBrainz information for an artist, album, or track.
class MusicBrainzInfoDialog extends StatefulWidget {
  /// Artist name for lookup.
  final String? artistName;

  /// Album name for lookup.
  final String? albumName;

  /// Track title for lookup.
  final String? trackTitle;

  /// Optional track database ID.
  final String? trackId;

  /// Optional album database ID.
  final String? albumId;

  /// Optional artist database ID.
  final String? artistId;

  /// Optional local audio file path.
  final String? filePath;

  /// Optional MusicBrainz Track/Recording MBID.
  final String? trackMbid;

  /// Optional MusicBrainz Release/Album MBID.
  final String? albumMbid;

  /// Optional MusicBrainz Artist MBID.
  final String? artistMbid;

  /// Optional full Track domain entity.
  final Track? track;

  /// Optional list of tracks for the album.
  final List<TrackOverview>? tracks;

  const MusicBrainzInfoDialog({
    super.key,
    this.artistName,
    this.albumName,
    this.trackTitle,
    this.trackId,
    this.albumId,
    this.artistId,
    this.filePath,
    this.trackMbid,
    this.albumMbid,
    this.artistMbid,
    this.track,
    this.tracks,
  });

  /// Shows the dialog for artist info.
  static Future<void> showForArtist(
    BuildContext context,
    String artistName, {
    String? artistId,
    String? artistMbid,
  }) {
    return showDialog(
      context: context,
      builder: (_) => MusicBrainzInfoDialog(
        artistName: artistName,
        artistId: artistId,
        artistMbid: artistMbid,
      ),
    );
  }

  /// Shows the dialog for album info.
  static Future<void> showForAlbum(
    BuildContext context,
    String artistName,
    String albumName, {
    String? albumId,
    String? albumMbid,
    String? artistId,
    List<TrackOverview>? tracks,
  }) {
    return showDialog(
      context: context,
      builder: (_) => MusicBrainzInfoDialog(
        artistName: artistName,
        albumName: albumName,
        albumId: albumId,
        albumMbid: albumMbid,
        artistId: artistId,
        tracks: tracks,
      ),
    );
  }

  /// Shows the dialog for track info.
  static Future<void> showForTrack(
    BuildContext context,
    String artistName,
    String trackTitle, {
    String? albumName,
    String? trackId,
    String? filePath,
    String? trackMbid,
    Track? track,
  }) {
    return showDialog(
      context: context,
      builder: (_) => MusicBrainzInfoDialog(
        artistName: artistName,
        trackTitle: trackTitle,
        albumName: albumName,
        trackId: trackId,
        filePath: filePath,
        trackMbid: trackMbid,
        track: track,
      ),
    );
  }

  @override
  State<MusicBrainzInfoDialog> createState() => _MusicBrainzInfoDialogState();
}

class _MusicBrainzInfoDialogState extends State<MusicBrainzInfoDialog> {
  bool _isLoading = true;
  String? _errorMessage;
  MusicBrainzArtist? _artist;
  MusicBrainzAlbum? _album;
  MusicBrainzTrack? _track;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadMetadata();
      }
    });
  }

  Future<void> _loadMetadata() async {
    final l10n = AppLocalizations.of(context);
    final mbService = getIt<MusicBrainzService>();
    try {
      if (widget.trackTitle != null && widget.artistName != null) {
        _track = await mbService.fetchTrackInfo(
          widget.artistName!,
          widget.trackTitle!,
          albumName: widget.albumName ?? widget.track?.album,
          trackMbid: widget.trackMbid ?? widget.track?.musicBrainzId,
          trackId: widget.trackId ?? widget.track?.id,
          filePath: widget.filePath ?? widget.track?.path,
        );
      } else if (widget.albumName != null && widget.artistName != null) {
        _album = await mbService.fetchAlbumInfo(
          widget.artistName!,
          widget.albumName!,
          albumMbid: widget.albumMbid,
          albumId: widget.albumId,
          trackId: (widget.tracks != null && widget.tracks!.isNotEmpty)
              ? widget.tracks!.first.id
              : null,
          trackIds: widget.tracks?.map((t) => t.id).toList(),
          filePath: (widget.tracks != null && widget.tracks!.isNotEmpty)
              ? widget.tracks!.first.path
              : null,
        );
      } else if (widget.artistName != null) {
        _artist = await mbService.fetchArtistInfo(
          widget.artistName!,
          artistMbid: widget.artistMbid,
          artistId: widget.artistId,
        );
      }

      if (_artist == null && _album == null && _track == null) {
        _errorMessage = l10n.noMusicBrainzData;
      }
    } on SocketException catch (_) {
      _errorMessage = l10n.musicBrainzConnectionError;
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Failed host lookup')) {
        _errorMessage = l10n.musicBrainzConnectionError;
      } else {
        _errorMessage = l10n.musicBrainzFetchFailed(e.toString());
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String title = l10n.musicBrainzInfo;
    if (widget.trackTitle != null) {
      title = l10n.trackInfo;
    } else if (widget.albumName != null) {
      title = l10n.albumInfo;
    } else if (widget.artistName != null) {
      title = l10n.artistInfo;
    }

    return AlertDialog(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            AppAssets.metaBrainzLogoNoTextSvg,
            width: 24,
            height: 24,
          ),
          const SizedBox(width: 10),
          Flexible(child: Text(title)),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: _isLoading
            ? const SizedBox(
                height: 150,
                child: Center(child: CircularProgressIndicator()),
              )
            : _errorMessage != null
            ? Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                ).scaled(context),
                child: Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_artist != null) _buildArtistContent(_artist!),
                    if (_album != null) _buildAlbumContent(_album!),
                    if (_track != null) _buildTrackContent(_track!),
                  ],
                ),
              ),
      ),
      actions: [
        if (_artist != null)
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final mbService = getIt<MusicBrainzService>();
              await mbService.syncArtistMetadata(
                _artist!.name,
                urlOrMbid: _artist!.mbid,
              );
            },
            child: Text(l10n.saveToLibrary),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.close),
        ),
      ],
    );
  }

  Widget _buildArtistContent(MusicBrainzArtist artist) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (artist.imageUrl != null)
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                artist.imageUrl!,
                height: 140,
                width: 140,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const SizedBox(),
              ),
            ),
          ),
        if (artist.imageUrl != null) const SizedBox(height: 12),
        Text(
          artist.name,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (artist.type != null ||
            artist.country != null ||
            artist.lifeSpan != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              [
                if (artist.type != null) artist.type,
                if (artist.country != null) l10n.countryLabel(artist.country!),
                if (artist.lifeSpan != null) artist.lifeSpan,
              ].join(' • '),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(
                  context,
                ).textTheme.bodySmall?.color?.withValues(alpha: 0.8),
              ),
            ),
          ),
        if (artist.bio != null && artist.bio!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(artist.bio!, style: Theme.of(context).textTheme.bodyMedium),
        ],
        if (artist.genres.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: artist.genres
                .map(
                  (g) => Chip(
                    label: Text(
                      g,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                )
                .toList(),
          ),
        ],
        const SizedBox(height: 12),
        SelectableText(
          'MBID: ${artist.mbid}',
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }

  Widget _buildAlbumContent(MusicBrainzAlbum album) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              album.coverArtUrl!,
              height: 150,
              width: 150,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 100,
                width: 100,
                color: Colors.grey.withValues(alpha: 0.2),
                child: const Icon(Icons.album, size: 48),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          album.title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (album.artistName != null)
          Text(
            album.artistName!,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        const SizedBox(height: 4),
        Text(
          [
            if (album.primaryType != null) album.primaryType,
            if (album.firstReleaseDate != null)
              l10n.releasedLabel(album.firstReleaseDate!),
          ].join(' • '),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (album.genres.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: album.genres
                .map(
                  (g) => Chip(
                    label: Text(
                      g,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                )
                .toList(),
          ),
        ],
        const SizedBox(height: 12),
        SelectableText(
          'MBID: ${album.mbid}',
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }

  Widget _buildTrackContent(MusicBrainzTrack track) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          track.title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (track.artistName != null)
          Text(
            track.artistName!,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        if (track.albumName != null)
          Text(
            // ignore: avoid_hardcoded_text
            '${l10n.album}: ${track.albumName}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        const SizedBox(height: 4),
        Text(
          [
            if (track.formattedDuration != null)
              l10n.lengthLabel(track.formattedDuration!),
            if (track.firstReleaseDate != null)
              l10n.releasedLabel(track.firstReleaseDate!),
          ].join(' • '),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (track.isrcs.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            // ignore: avoid_hardcoded_text
            'ISRC: ${track.isrcs.join(", ")}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        if (track.genres.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: track.genres
                .map(
                  (g) => Chip(
                    label: Text(
                      g.count > 0 ? '${g.name} (${g.count})' : g.name,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                )
                .toList(),
          ),
        ],
        const SizedBox(height: 12),
        SelectableText(
          'MBID: ${track.mbid}',
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}

/// Preview of MusicBrainzInfoDialog.
@ComponentPreview(name: 'MusicBrainzInfoDialog - Artist Lookup')
Widget musicBrainzInfoDialogPreview() {
  return const MusicBrainzInfoDialog(artistName: 'M83');
}
