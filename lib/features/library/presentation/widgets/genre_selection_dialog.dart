// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/services/musicbrainz_service.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:material_ui/material_ui.dart';

/// Dialog allowing the user to select a primary genre when MusicBrainz returns multiple genres.
class GenreSelectionDialog extends StatelessWidget {
  /// List of genre options returned from MusicBrainz.
  final List<MusicBrainzGenre> genres;

  const GenreSelectionDialog({super.key, required this.genres});

  /// Displays the dialog and returns the selected genre string (or null if dismissed).
  static Future<String?> show(
    BuildContext context, {
    required List<MusicBrainzGenre> genres,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => GenreSelectionDialog(genres: genres),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.genres),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0).scaled(context),
              child: Text(
                l10n.musicBrainzReturnedMultipleGenres,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: genres.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final g = genres[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 2.0,
                    ),
                    title: Text(
                      g.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: g.count > 0
                        ? Chip(
                            label: Text(
                              l10n.votes(g.count),
                              style: const TextStyle(fontSize: 11),
                            ),
                            visualDensity: VisualDensity.compact,
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(g.name),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}

/// Preview of GenreSelectionDialog.
@ComponentPreview(name: 'GenreSelectionDialog')
Widget genreSelectionDialogPreview() {
  const dummyGenres = [
    MusicBrainzGenre(name: 'Synthwave', count: 12),
    MusicBrainzGenre(name: 'Electronic', count: 8),
    MusicBrainzGenre(name: 'Ambient', count: 3),
  ];
  return const GenreSelectionDialog(genres: dummyGenres);
}
