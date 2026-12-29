// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/widgets/crop_position_dialog.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Data result returned from the playlist edit bottom sheet.
class PlaylistEditResult {
  /// Creates the result object.
  const PlaylistEditResult({
    required this.name,
    required this.description,
    this.newCoverFile,
    this.removeCover = false,
    this.newBgFile,
    this.removeBg = false,
  });

  /// Updated playlist name.
  final String name;

  /// Updated playlist description.
  final String description;

  /// Optional newly selected cover image file.
  final File? newCoverFile;

  /// Whether to remove existing cover image.
  final bool removeCover;

  /// Optional newly selected container background image file.
  final File? newBgFile;

  /// Whether to remove existing container background image.
  final bool removeBg;
}

/// Bottom sheet for creating or editing a playlist's name, description,
/// cover image, and container background image.
class PlaylistEditDialog extends StatefulWidget {
  /// Creates the edit bottom sheet content widget.
  const PlaylistEditDialog({
    super.key,
    this.playlist,
    this.existingCoverFile,
    this.existingBgFile,
  });

  /// Playlist being edited (null when creating a new playlist).
  final Playlist? playlist;

  /// Currently active cover image file, if any.
  final File? existingCoverFile;

  /// Currently active background image file, if any.
  final File? existingBgFile;

  /// Shows the playlist edit bottom sheet and returns a [PlaylistEditResult].
  ///
  /// Drop-in replacement for the previous [showDialog] call – all callers
  /// remain unchanged.
  static Future<PlaylistEditResult?> show(
    BuildContext context, {
    Playlist? playlist,
    File? existingCoverFile,
    File? existingBgFile,
  }) {
    return showModalBottomSheet<PlaylistEditResult>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      // Avoids the sheet going behind the system status bar.
      useSafeArea: true,
      // shape: const RoundedRectangleBorder(
      //   borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      // ),
      builder: (context) => PlaylistEditDialog(
        playlist: playlist,
        existingCoverFile: existingCoverFile,
        existingBgFile: existingBgFile,
      ),
    );
  }

  @override
  State<PlaylistEditDialog> createState() => _PlaylistEditDialogState();
}

class _PlaylistEditDialogState extends State<PlaylistEditDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descController;

  File? _newCoverFile;
  bool _removeCover = false;
  File? _newBgFile;
  bool _removeBg = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.playlist?.name ?? '');
    _descController = TextEditingController(
      text: widget.playlist?.description ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEditing = widget.playlist != null;

    final hasCover =
        _newCoverFile != null ||
        (widget.existingCoverFile != null && !_removeCover);
    final hasBg =
        _newBgFile != null || (widget.existingBgFile != null && !_removeBg);

    // Bottom inset accounts for the software keyboard so the content stays
    // visible while the user is typing.
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              // ── Drag handle ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // ── Header row ───────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        isEditing ? l10n.renamePlaylist : l10n.createPlaylist,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: l10n.close,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // ── Scrollable body ──────────────────────────────────────────
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    // Name field
                    TextField(
                      controller: _nameController,
                      autofocus: !isEditing,
                      decoration: InputDecoration(labelText: l10n.playlistName),
                    ),
                    const SizedBox(height: 12),

                    // Description field
                    TextField(
                      controller: _descController,
                      decoration: InputDecoration(
                        labelText: l10n.playlistDescription,
                        alignLabelWithHint: true,
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 20),

                    // ── Cover image ────────────────────────────────────────
                    Text(
                      l10n.coverImage,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Semantics(
                          button: hasCover,
                          label: l10n.cropPositionImage,
                          child: Material(
                            type: MaterialType.transparency,
                            shape: const CircleBorder(),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: hasCover
                                  ? () async {
                                      final activeFile =
                                          _newCoverFile ??
                                          (widget.existingCoverFile != null &&
                                                  !_removeCover
                                              ? widget.existingCoverFile
                                              : null);
                                      if (activeFile != null) {
                                        final cropped =
                                            await CropPositionDialog.show(
                                              context,
                                              imageFile: activeFile,
                                              shape: CropShape.circle,
                                            );
                                        if (cropped != null && mounted) {
                                          setState(() {
                                            _newCoverFile = cropped;
                                            _removeCover = false;
                                          });
                                        }
                                      }
                                    }
                                  : null,
                              child: CircleAvatar(
                                radius: 28,
                                backgroundImage: _newCoverFile != null
                                    ? FileImage(_newCoverFile!)
                                    : (widget.existingCoverFile != null &&
                                              !_removeCover
                                          ? FileImage(widget.existingCoverFile!)
                                          : null),
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.primaryContainer,
                                child: !hasCover
                                    ? Icon(
                                        Icons.queue_music,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onPrimaryContainer,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          onPressed: () async {
                            try {
                              final result = await FilePicker.platform
                                  .pickFiles(type: FileType.image);
                              if (result != null &&
                                  result.files.single.path != null) {
                                if (!context.mounted) return;
                                final picked = File(result.files.single.path!);
                                final cropped = await CropPositionDialog.show(
                                  context,
                                  imageFile: picked,
                                  shape: CropShape.circle,
                                );
                                if (mounted) {
                                  setState(() {
                                    _newCoverFile = cropped ?? picked;
                                    _removeCover = false;
                                  });
                                }
                              }
                            } on PlatformException catch (e) {
                              if (e.code != 'already_active') rethrow;
                            }
                          },
                          icon: const Icon(Icons.image, size: 18),
                          label: Text(hasCover ? l10n.change : l10n.setCover),
                        ),
                        if (hasCover) ...[
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _newCoverFile = null;
                                _removeCover = true;
                              });
                            },
                            child: Text(
                              l10n.remove,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Container background image ─────────────────────────
                    Text(
                      l10n.containerBgImage,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Semantics(
                          button: hasBg,
                          label: l10n.cropPositionContainerBackground,
                          child: Material(
                            type: MaterialType.transparency,
                            borderRadius: BorderRadius.circular(8),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: hasBg
                                  ? () async {
                                      final activeFile =
                                          _newBgFile ??
                                          (widget.existingBgFile != null &&
                                                  !_removeBg
                                              ? widget.existingBgFile
                                              : null);
                                      if (activeFile != null) {
                                        final cropped =
                                            await CropPositionDialog.show(
                                              context,
                                              imageFile: activeFile,
                                              shape: CropShape.rectangle,
                                            );
                                        if (cropped != null && mounted) {
                                          setState(() {
                                            _newBgFile = cropped;
                                            _removeBg = false;
                                          });
                                        }
                                      }
                                    }
                                  : null,
                              child: Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.grey.shade400,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.surfaceContainer,
                                  image: _newBgFile != null
                                      ? DecorationImage(
                                          image: FileImage(_newBgFile!),
                                          fit: BoxFit.cover,
                                        )
                                      : (widget.existingBgFile != null &&
                                                !_removeBg
                                            ? DecorationImage(
                                                image: FileImage(
                                                  widget.existingBgFile!,
                                                ),
                                                fit: BoxFit.cover,
                                              )
                                            : null),
                                ),
                                child: !hasBg
                                    ? const Icon(Icons.wallpaper, size: 20)
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final result = await FilePicker.platform.pickFiles(
                              type: FileType.image,
                            );
                            if (result != null &&
                                result.files.single.path != null) {
                              if (!context.mounted) return;
                              final picked = File(result.files.single.path!);
                              final cropped = await CropPositionDialog.show(
                                context,
                                imageFile: picked,
                                shape: CropShape.rectangle,
                              );
                              if (mounted) {
                                setState(() {
                                  _newBgFile = cropped ?? picked;
                                  _removeBg = false;
                                });
                              }
                            }
                          },
                          icon: const Icon(Icons.wallpaper, size: 18),
                          label: Text(hasBg ? l10n.change : l10n.setBackground),
                        ),
                        if (hasBg) ...[
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _newBgFile = null;
                                _removeBg = true;
                              });
                            },
                            child: Text(
                              l10n.remove,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // ── Action buttons ───────────────────────────────────────────
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.cancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        final name = _nameController.text.trim();
                        if (name.isEmpty) return;
                        Navigator.of(context).pop(
                          PlaylistEditResult(
                            name: name,
                            description: _descController.text.trim(),
                            newCoverFile: _newCoverFile,
                            removeCover: _removeCover,
                            newBgFile: _newBgFile,
                            removeBg: _removeBg,
                          ),
                        );
                      },
                      child: Text(l10n.save),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Preview of PlaylistEditDialog in create mode.
@ComponentPreview(name: 'PlaylistEditDialog - Create Mode')
Widget playlistEditDialogCreatePreview() {
  return const PlaylistEditDialog();
}

/// Preview of PlaylistEditDialog in edit mode.
@ComponentPreview(name: 'PlaylistEditDialog - Edit Mode')
Widget playlistEditDialogEditPreview() {
  final mockPlaylist = Playlist(
    id: 'pl_1',
    name: 'Synthwave Faves',
    description: 'Best retro electronic tracks',
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );
  return PlaylistEditDialog(playlist: mockPlaylist);
}
