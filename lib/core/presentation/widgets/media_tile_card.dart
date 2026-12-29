// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:ember_audio/core/domain/enums.dart';
import 'package:ember_audio/core/presentation/haptic_long_press.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// A square artwork tile with title and optional subtitle for grid layouts.
class MediaTileCard extends StatelessWidget {
  /// Creates a media tile card.
  const MediaTileCard({
    super.key,
    required this.title,
    required this.artwork,
    this.subtitle,
    this.isExplicit = false,
    this.selected = false,
    this.showSelection = false,
    this.onTap,
    this.onLongPress,
    this.trailing,
  });

  /// Primary label under the artwork.
  final String title;

  /// Artwork widget (typically square, fills available width).
  final Widget artwork;

  /// Optional secondary label under [title].
  final String? subtitle;

  /// Whether this item has explicit content.
  final bool isExplicit;

  /// Whether this tile is selected in multi-select mode.
  final bool selected;

  /// Whether to show a selection checkbox overlay.
  final bool showSelection;

  /// Called when the tile is tapped.
  final VoidCallback? onTap;

  /// Called when the tile is long-pressed.
  final VoidCallback? onLongPress;

  /// Optional trailing control under the labels (e.g. overflow menu).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final metrics = MediaTileMetrics.of(context);
    final inset = metrics.tileInset;
    final labelGap = metrics.labelGap;

    final Widget labelColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall,
        ),
        if (subtitle != null || isExplicit) ...[
          const SizedBox(height: 2),
          if (isExplicit)
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 4.0),
                  child: Icon(
                    Icons.explicit,
                    size: 14,
                    semanticLabel: l10n?.explicitContent ?? 'Explicit Content',
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                if (subtitle != null)
                  Expanded(
                    child: Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            )
          else if (subtitle != null)
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ],
    );

    final Widget labelSection = trailing != null
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: labelColumn),
              trailing!,
            ],
          )
        : labelColumn;

    return Semantics(
      selected: showSelection ? selected : null,
      child: Material(
        color: selected
            ? colorScheme.secondaryContainer.withValues(alpha: 0.45)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          // Avoid Flutter's iOS long-press SystemSound click, which ducks music.
          enableFeedback: false,
          onTap: onTap,
          onLongPress: hapticLongPress(onLongPress),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.all(inset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: artwork,
                      ),
                      if (showSelection)
                        Positioned(
                          top: 6,
                          left: 6,
                          child: ExcludeSemantics(
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: colorScheme.surface.withValues(
                                    alpha: 0.85,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Checkbox(
                                  value: selected,
                                  onChanged: onTap == null ? null : (_) {},
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(height: labelGap),
                labelSection,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Density-aware grid metrics for [MediaTileCard] layouts.
class MediaTileMetrics {
  /// Creates tile metrics.
  const MediaTileMetrics({
    required this.crossAxisCount,
    required this.spacing,
    required this.padding,
    required this.childAspectRatio,
    required this.labelBlockHeight,
    required this.tileInset,
    required this.labelGap,
    this.tileWidth = 0.0,
  });

  /// Width of an individual tile cell in pixels.
  final double tileWidth;

  /// Number of tiles per row.
  final int crossAxisCount;

  /// Gap between tiles.
  final double spacing;

  /// Outer grid padding.
  final double padding;

  /// Width / height ratio for each tile cell.
  final double childAspectRatio;

  /// Estimated height reserved for title/subtitle under artwork.
  final double labelBlockHeight;

  /// Inner padding inside each [MediaTileCard].
  final double tileInset;

  /// Vertical gap between artwork and labels inside a card.
  final double labelGap;

  /// Resolves density-aware metrics for the current theme and [width].
  factory MediaTileMetrics.of(BuildContext context, [double? width]) {
    final density = context.appDensity;
    final resolvedWidth = width ?? MediaQuery.sizeOf(context).width;

    final spacing = switch (density) {
      AppDensity.spacious => 16.0,
      AppDensity.normal => 10.0,
      AppDensity.compact => 6.0,
    };
    final padding = switch (density) {
      AppDensity.spacious => 16.0,
      AppDensity.normal => 12.0,
      AppDensity.compact => 8.0,
    };
    final minTileWidth = switch (density) {
      AppDensity.spacious => 168.0,
      AppDensity.normal => 140.0,
      AppDensity.compact => 112.0,
    };
    final maxColumns = switch (density) {
      AppDensity.spacious => 4,
      AppDensity.normal => 5,
      AppDensity.compact => 6,
    };
    final textScale = MediaQuery.textScalerOf(
      context,
    ).scale(1.0).clamp(1.0, 2.0);
    final baseLabelBlockHeight = switch (density) {
      AppDensity.spacious => 64.0,
      AppDensity.normal => 56.0,
      AppDensity.compact => 48.0,
    };
    final labelBlockHeight = (baseLabelBlockHeight * textScale).ceilToDouble();
    final tileInset = switch (density) {
      AppDensity.spacious => 8.0,
      AppDensity.normal => 6.0,
      AppDensity.compact => 4.0,
    };
    final labelGap = switch (density) {
      AppDensity.spacious => 10.0,
      AppDensity.normal => 8.0,
      AppDensity.compact => 6.0,
    };

    final usable = (resolvedWidth - padding * 2).clamp(0.0, double.infinity);
    final crossAxisCount = ((usable + spacing) / (minTileWidth + spacing))
        .floor()
        .clamp(2, maxColumns);

    // Square art + density-scaled label block.
    final tileWidth =
        (usable - spacing * (crossAxisCount - 1)) / crossAxisCount;
    final childAspectRatio =
        tileWidth / (tileWidth + labelBlockHeight + tileInset * 2);

    return MediaTileMetrics(
      crossAxisCount: crossAxisCount,
      spacing: spacing,
      padding: padding,
      childAspectRatio: childAspectRatio,
      labelBlockHeight: labelBlockHeight,
      tileInset: tileInset,
      labelGap: labelGap,
      tileWidth: tileWidth,
    );
  }

  /// Estimated scroll height of one grid row (cell + spacing).
  double get rowExtent {
    // Approximate using aspect ratio against a nominal width is unnecessary;
    // callers that know tile width should prefer [rowExtentFor].
    return labelBlockHeight + 140 + spacing;
  }

  /// Scroll extent for one row given the available grid [width].
  double rowExtentFor(double width) {
    final tileWidth =
        (width - padding * 2 - spacing * (crossAxisCount - 1)) / crossAxisCount;
    final tileHeight = tileWidth / childAspectRatio;
    return tileHeight + spacing;
  }

  /// Grid delegate matching these metrics.
  SliverGridDelegateWithFixedCrossAxisCount get gridDelegate {
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      childAspectRatio: childAspectRatio,
    );
  }

  /// Resolves the best artwork path for tile display at the given [density].
  ///
  /// Prefers large (2048) for spacious, medium (512) otherwise. Falls back
  /// through available derivatives and the original source path.
  static String? resolveArtworkPath(
    AppDensity density, {
    String? small,
    String? medium,
    String? large,
    String? source,
  }) {
    final preferred = switch (density) {
      AppDensity.spacious => [large, medium, source, small],
      AppDensity.normal || AppDensity.compact => [medium, large, source, small],
    };
    for (final rawPath in preferred) {
      if (rawPath != null && rawPath.isNotEmpty) {
        return AppPathResolver.resolve(rawPath);
      }
    }
    return null;
  }

  static final Map<String, String> _upgradedPathCache = {};

  /// Clears the upgraded path cache.
  static void clearCache() => _upgradedPathCache.clear();

  /// Upgrades a single path (e.g. overview `picturePath`) to the preferred
  /// thumbnail size for tiles at [density].
  static String? upgradePath(String? path, AppDensity density) {
    if (path == null || path.isEmpty) return path;

    final cacheKey = '${density.name}_$path';
    final cached = _upgradedPathCache[cacheKey];
    if (cached != null) return cached;

    String swap(String from, String to) => path.replaceFirst(from, to);

    String result = AppPathResolver.resolve(path);
    if (density == AppDensity.spacious) {
      for (final pair in [
        ('_512.jpg', '_2048.jpg'),
        ('_128.jpg', '_2048.jpg'),
        ('_128.jpg', '_512.jpg'),
      ]) {
        if (path.contains(pair.$1)) {
          result = AppPathResolver.resolve(swap(pair.$1, pair.$2));
          break;
        }
      }
    } else {
      if (path.contains('_128.jpg')) {
        result = AppPathResolver.resolve(swap('_128.jpg', '_512.jpg'));
      }
    }
    _upgradedPathCache[cacheKey] = result;
    return result;
  }

  /// Decode cache size for a tile of [logicalSize] at [devicePixelRatio].
  ///
  /// Keeps medium/large source files sharp on-screen without retaining a full
  /// 2048 decode in memory for a ~150–200 logical-pixel tile.
  static int decodeCacheSize(double logicalSize, double devicePixelRatio) {
    return (logicalSize * devicePixelRatio).ceil().clamp(128, 2048);
  }
}

/// Square cover art for tracks in tile layouts.
class TrackCoverArt extends StatelessWidget {
  /// Creates track cover art.
  const TrackCoverArt({
    super.key,
    this.artworkPath,
    this.smallPath,
    this.mediumPath,
    this.largePath,
    this.fallbackIcon = Icons.music_note,
  });

  /// Single path fallback (will be upgraded by density when possible).
  final String? artworkPath;

  /// Explicit small / medium / large thumbnail paths when available.
  final String? smallPath;
  final String? mediumPath;
  final String? largePath;

  /// Icon when no artwork is available.
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final density = context.appDensity;
    final rawResolved =
        MediaTileMetrics.resolveArtworkPath(
          density,
          small: smallPath,
          medium: mediumPath,
          large: largePath,
          source: artworkPath,
        ) ??
        MediaTileMetrics.upgradePath(artworkPath, density);

    final isNetworkUrl =
        rawResolved != null &&
        (rawResolved.startsWith('http://') ||
            rawResolved.startsWith('https://'));
    final colorScheme = Theme.of(context).colorScheme;

    if (isNetworkUrl) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final side = constraints.biggest.shortestSide;
          final cacheSize = side.isFinite && side > 0
              ? MediaTileMetrics.decodeCacheSize(
                  side,
                  MediaQuery.devicePixelRatioOf(context),
                )
              : null;
          return Image.network(
            rawResolved,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            cacheWidth: cacheSize,
            cacheHeight: cacheSize,
            errorBuilder: (context, error, stackTrace) =>
                _placeholder(colorScheme),
          );
        },
      );
    }

    final resolved = rawResolved != null
        ? AppPathResolver.resolve(rawResolved)
        : null;
    if (resolved == null || resolved.isEmpty) {
      return _placeholder(colorScheme);
    }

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
          File(resolved),
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          cacheWidth: cacheSize,
          cacheHeight: cacheSize,
          errorBuilder: (context, error, stackTrace) =>
              _placeholder(colorScheme),
        );
      },
    );
  }

  Widget _placeholder(ColorScheme colorScheme) {
    return ColoredBox(
      color: colorScheme.primaryContainer,
      child: Center(
        child: Icon(
          fallbackIcon,
          size: 48,
          color: colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

/// Preview of standard MediaTileCard.
@ComponentPreview(name: 'MediaTileCard - Standard')
Widget mediaTileCardStandardPreview() {
  return SizedBox(
    width: 160,
    child: MediaTileCard(
      title: 'Midnight City',
      subtitle: 'M83',
      artwork: Container(
        color: Colors.deepPurple,
        child: const Center(
          child: Icon(Icons.music_note, size: 48, color: Colors.white),
        ),
      ),
    ),
  );
}

/// Preview of selected MediaTileCard in multi-select mode.
@ComponentPreview(name: 'MediaTileCard - Selected')
Widget mediaTileCardSelectedPreview() {
  return SizedBox(
    width: 160,
    child: MediaTileCard(
      title: 'Starlight',
      subtitle: 'Muse',
      selected: true,
      showSelection: true,
      artwork: Container(
        color: Colors.amber,
        child: const Center(
          child: Icon(Icons.album, size: 48, color: Colors.white),
        ),
      ),
    ),
  );
}
