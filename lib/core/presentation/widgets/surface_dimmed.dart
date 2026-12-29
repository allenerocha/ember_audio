// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:material_ui/material_ui.dart';

/// Dims [child] without [Opacity]'s offscreen buffer.
///
/// [Opacity] with values other than 0.0 or 1.0 saves a layer and rasterizes
/// the child. Blending a translucent [ColorScheme.surface] overlay achieves a
/// similar faded look at far lower cost — important for list tiles.
class SurfaceDimmed extends StatelessWidget {
  const SurfaceDimmed({super.key, required this.child, this.factor = 0.45});

  final Widget child;

  /// How much of the child remains visible (same idea as [Opacity.opacity]).
  final double factor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: ColoredBox(
              color: Theme.of(
                context,
              ).colorScheme.surface.withValues(alpha: 1.0 - factor),
            ),
          ),
        ),
      ],
    );
  }
}

/// Preview of SurfaceDimmed widget.
@ComponentPreview(name: 'SurfaceDimmed - 45% Factor')
Widget surfaceDimmedPreview() {
  return SurfaceDimmed(
    factor: 0.45,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.blur_on, size: 48),
            SizedBox(height: 8),
            Text('Dimmed Card Content'),
          ],
        ),
      ),
    ),
  );
}
