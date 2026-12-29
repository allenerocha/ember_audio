// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// A reusable AppBar for selection/edit mode.
class MultiSelectAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// Creates the multi-select AppBar.
  const MultiSelectAppBar({
    super.key,
    required this.selectedCount,
    required this.onClose,
    required this.onToggleSelectAll,
    required this.isAllSelected,
    required this.actions,
  });

  /// Number of currently selected items.
  final int selectedCount;

  /// Callback to exit selection mode.
  final VoidCallback onClose;

  /// Callback to toggle select all / deselect all.
  final VoidCallback onToggleSelectAll;

  /// Whether all items are currently selected.
  final bool isAllSelected;

  /// Actions to display (e.g., trash, delete, queue).
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.close),
        tooltip: l10n.close,
        onPressed: onClose,
      ),
      title: Semantics(
        container: true,
        liveRegion: true,
        child: Text(l10n.selectedCount(selectedCount)),
      ),
      actions: [
        IconButton(
          icon: Icon(isAllSelected ? Icons.deselect : Icons.select_all),
          onPressed: onToggleSelectAll,
          tooltip: isAllSelected ? l10n.deselectAll : l10n.selectAll,
        ),
        ...actions,
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Preview of MultiSelectAppBar.
@ComponentPreview(name: 'MultiSelectAppBar - 3 Selected')
Widget multiSelectAppBarPreview() {
  return MultiSelectAppBar(
    selectedCount: 3,
    onClose: () {},
    onToggleSelectAll: () {},
    isAllSelected: false,
    actions: [IconButton(icon: const Icon(Icons.delete), onPressed: () {})],
  );
}
