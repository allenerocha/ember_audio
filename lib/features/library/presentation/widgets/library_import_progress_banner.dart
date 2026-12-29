// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:material_ui/material_ui.dart';

/// Banner displaying progress overview when importing media into the library.
class LibraryImportProgressBanner extends StatelessWidget {
  /// Creates the import progress banner.
  const LibraryImportProgressBanner({
    super.key,
    required this.current,
    required this.total,
  });

  /// Current number of files processed.
  final int current;

  /// Total number of files to process.
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hasTotal = total > 0;
    final progress = hasTotal ? (current / total).clamp(0.0, 1.0) : null;
    final percent = hasTotal ? (progress! * 100).toInt() : null;

    final subtitleText = hasTotal
        ? l10n.importProcessingFilesProgress(current, total, percent!)
        : l10n.importProcessingLibraryFiles;

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ).scaled(context),
        padding: const EdgeInsets.all(16).scaled(context),

        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.primary.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    value: progress,
                    color: theme.colorScheme.primary,
                    semanticsLabel: l10n.importingMusic,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.importingMusic,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                if (percent != null)
                  Text(
                    // ignore: avoid_hardcoded_text
                    '$percent%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: 0.15,
                ),
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitleText,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer.withValues(
                  alpha: 0.8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Preview of LibraryImportProgressBanner.
@ComponentPreview(name: 'LibraryImportProgressBanner - 65%')
Widget libraryImportProgressBannerPreview() {
  return const LibraryImportProgressBanner(current: 65, total: 100);
}
