// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/services/artwork_thumbnail_service.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/library/presentation/pages/trash_page.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

/// Library and performance maintenance settings.
class LibraryPerformanceSettingsPage extends StatefulWidget {
  /// Creates the library and performance settings page.
  const LibraryPerformanceSettingsPage({super.key});

  @override
  State<LibraryPerformanceSettingsPage> createState() =>
      _LibraryPerformanceSettingsPageState();
}

class _LibraryPerformanceSettingsPageState
    extends State<LibraryPerformanceSettingsPage> {
  bool _isRegeneratingArt = false;
  final GlobalKey _libraryGroupingKey = GlobalKey();
  final GlobalKey _autoOffloadKey = GlobalKey();
  final GlobalKey _regenerateThumbnailsKey = GlobalKey();
  final GlobalKey _trashBinKey = GlobalKey();

  String _autoOffloadDurationLabel(
    AppLocalizations l10n,
    AutoOffloadDuration duration,
  ) {
    return switch (duration) {
      .never => l10n.offloadNever,
      .oneWeek => l10n.offload1Week,
      .oneMonth => l10n.offload1Month,
      .sixMonths => l10n.offload6Months,
      .oneYear => l10n.offload1Year,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.libraryPerformanceSettings,
      showcaseKeys: [
        _libraryGroupingKey,
        _autoOffloadKey,
        _regenerateThumbnailsKey,
        _trashBinKey,
      ],
      builder: (showcaseContext) => Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.libraryAndPerformance,
            softWrap: true,
            overflow: TextOverflow.clip,
          ),
        ),
        body: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            final settings = state.settings;
            final bloc = context.read<SettingsBloc>();
            final isLargeText =
                MediaQuery.textScalerOf(context).scale(1.0) > 1.2;

            return ListView(
              children: [
                AppShowcase(
                  showcaseKey: _libraryGroupingKey,
                  title: l10n.libraryGrouping,
                  description: l10n.showcaseLibraryGroupingDesc,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ).scaled(context),
                    child: isLargeText
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.libraryGrouping,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.libraryGroupingSubtitle,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              DropdownButton<LibraryGroupingMode>(
                                isExpanded: true,
                                itemHeight: null,
                                value: settings.libraryGrouping,
                                items: [
                                  DropdownMenuItem(
                                    value: LibraryGroupingMode.artist,
                                    child: Text(
                                      l10n.libraryGroupArtist,
                                      softWrap: true,
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: LibraryGroupingMode.albumArtist,
                                    child: Text(
                                      l10n.libraryGroupAlbumArtist,
                                      softWrap: true,
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: LibraryGroupingMode.album,
                                    child: Text(
                                      l10n.libraryGroupAlbum,
                                      softWrap: true,
                                    ),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    bloc.add(
                                      SettingsLibraryGroupingChanged(value),
                                    );
                                  }
                                },
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      l10n.libraryGrouping,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.libraryGroupingSubtitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              DropdownButton<LibraryGroupingMode>(
                                value: settings.libraryGrouping,
                                items: [
                                  DropdownMenuItem(
                                    value: LibraryGroupingMode.artist,
                                    child: Text(l10n.libraryGroupArtist),
                                  ),
                                  DropdownMenuItem(
                                    value: LibraryGroupingMode.albumArtist,
                                    child: Text(l10n.libraryGroupAlbumArtist),
                                  ),
                                  DropdownMenuItem(
                                    value: LibraryGroupingMode.album,
                                    child: Text(l10n.libraryGroupAlbum),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    bloc.add(
                                      SettingsLibraryGroupingChanged(value),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                  ),
                ),
                const Divider(height: 1),
                AppShowcase(
                  showcaseKey: _autoOffloadKey,
                  title: l10n.offloadUnusedDownloads,
                  description: l10n.showcaseOffloadDownloadsDesc,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ).scaled(context),
                    child: isLargeText
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.offloadUnusedDownloads,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.offloadUnusedDownloadsSubtitle,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              DropdownButton<AutoOffloadDuration>(
                                isExpanded: true,
                                value: settings.autoOffloadDuration,
                                items: AutoOffloadDuration.values
                                    .map(
                                      (d) => DropdownMenuItem(
                                        value: d,
                                        child: Text(
                                          _autoOffloadDurationLabel(l10n, d),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    bloc.add(
                                      SettingsAutoOffloadDurationChanged(value),
                                    );
                                  }
                                },
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      l10n.offloadUnusedDownloads,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.offloadUnusedDownloadsSubtitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              DropdownButton<AutoOffloadDuration>(
                                value: settings.autoOffloadDuration,
                                items: AutoOffloadDuration.values
                                    .map(
                                      (d) => DropdownMenuItem(
                                        value: d,
                                        child: Text(
                                          _autoOffloadDurationLabel(l10n, d),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    bloc.add(
                                      SettingsAutoOffloadDurationChanged(value),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                  ),
                ),
                const Divider(height: 1),
                AppShowcase(
                  showcaseKey: _regenerateThumbnailsKey,
                  title: l10n.regenerateArtworkThumbnails,
                  description: l10n.showcaseRegenerateThumbnailsDesc,
                  child: ListTile(
                    leading: _isRegeneratingArt
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : const Icon(Icons.collections_outlined),
                    title: Text(l10n.regenerateArtworkThumbnails),
                    subtitle: Text(l10n.regenerateThumbnailsSubtitle),
                    enabled: !_isRegeneratingArt,
                    onTap: () async {
                      setState(() {
                        _isRegeneratingArt = true;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.regeneratingThumbnails)),
                      );
                      final updated = await getIt<ArtworkThumbnailService>()
                          .regenerateAllThumbnails();
                      if (mounted && context.mounted) {
                        setState(() {
                          _isRegeneratingArt = false;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              l10n.regeneratedThumbnailsCount(updated),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
                AppShowcase(
                  showcaseKey: _trashBinKey,
                  title: l10n.viewTrash,
                  description: l10n.showcaseTrashBinDesc,
                  child: ListTile(
                    leading: const Icon(Icons.delete_outline),
                    title: Text(l10n.viewTrash),
                    subtitle: Text(l10n.viewTrashSubtitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const TrashPage(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 88),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Preview of LibraryPerformanceSettingsPage UI structure.
@PagePreview(name: 'LibraryPerformanceSettingsPage Preview')
Widget libraryPerformanceSettingsPagePreview() {
  return Scaffold(
    appBar: AppBar(title: const Text('Library & Performance')),
    body: ListView(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Library Grouping'),
                    SizedBox(height: 2),
                    Text(
                      'Group artists in the library by track artist or album artist',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 16),
              Text('Artist'),
            ],
          ),
        ),
        const Divider(height: 1),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Offload Unused Downloads'),
                    SizedBox(height: 2),
                    Text(
                      'Automatically offload downloaded tracks and podcasts if they haven\'t been listened to in a while',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 16),
              Text('Never'),
            ],
          ),
        ),
        const Divider(height: 1),
        const ListTile(
          leading: Icon(Icons.collections_outlined),
          title: Text('Regenerate Artwork Thumbnails'),
          subtitle: Text('Re-encode cover art cache'),
        ),
        const Divider(height: 1),
        const ListTile(
          leading: Icon(Icons.delete_outline),
          title: Text('View Trash'),
          subtitle: Text('View and manage tracks marked for deletion'),
          trailing: Icon(Icons.chevron_right),
        ),
      ],
    ),
  );
}
