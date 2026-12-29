// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/presentation/haptic_long_press.dart';
import 'package:ember_audio/core/presentation/widgets/alphabet_scroll_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/core/utils/locale_collator.dart';
import 'package:ember_audio/features/library/presentation/widgets/multi_select_app_bar.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/remote/domain/repositories/remote_repository.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/features/remote/presentation/pages/remote_downloads_overview_page.dart';
import 'package:ember_audio/features/remote/presentation/pages/remote_imports_overview_page.dart';

import 'package:ember_audio/features/remote/presentation/widgets/remote_download_queue.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:path/path.dart' as p;
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

/// Browses a remote directory and enqueues downloads.
class RemoteBrowsePage extends StatefulWidget {
  /// Creates the browse page.
  const RemoteBrowsePage({super.key, required this.server});

  /// Server being browsed.
  final RemoteServer server;

  @override
  State<RemoteBrowsePage> createState() => _RemoteBrowsePageState();
}

class _RemoteBrowsePageState extends State<RemoteBrowsePage> {
  bool _isSelectionMode = false;
  final Set<String> _selectedPaths = {};
  final ScrollController _scrollController = ScrollController();
  final Map<String, double> _scrollOffsets = {};
  String? _trackedPath;

  StreamSubscription<Set<String>>? _libraryPathsSub;
  StreamSubscription<Set<String>>? _downloadedPathsSub;
  Set<String> _libraryRemotePaths = const {};
  Set<String> _downloadedRemotePaths = const {};

  final GlobalKey _browseBreadcrumbKey = GlobalKey();
  final GlobalKey _browseActionsKey = GlobalKey();

  List<RemoteEntry>? _cachedRawEntries;
  bool? _cachedHideIncompatible;
  Locale? _cachedLocale;
  List<RemoteEntry> _cachedVisibleEntries = const [];
  List<RemoteEntry> _cachedCompatibleFiles = const [];

  (List<RemoteEntry>, List<RemoteEntry>) _getVisibleAndCompatibleEntries(
    List<RemoteEntry> rawEntries,
    bool hideIncompatible,
    Locale locale,
  ) {
    if (identical(_cachedRawEntries, rawEntries) &&
        _cachedHideIncompatible == hideIncompatible &&
        _cachedLocale == locale) {
      return (_cachedVisibleEntries, _cachedCompatibleFiles);
    }

    final collator = LocaleCollator.forLocale(locale);
    final dirs = <RemoteEntry>[];
    final files = <RemoteEntry>[];

    for (final e in rawEntries) {
      if (!hideIncompatible || e.isCompatible) {
        if (e.isDirectory) {
          dirs.add(e);
        } else {
          files.add(e);
        }
      }
    }

    void sortEntries(List<RemoteEntry> list) {
      final hasSectionIndexes = list.any((e) => e.sectionIndex != null);
      if (hasSectionIndexes) {
        // Preserve the server's index bucket order (e.g. Subsonic `#` with non-Latin
        // names before A), but sort entries within each bucket by media name.
        final bucketOrder = <String>[];
        final buckets = <String, List<RemoteEntry>>{};
        final unsectioned = <RemoteEntry>[];

        for (final e in list) {
          final sec = e.sectionIndex;
          if (sec != null) {
            if (!buckets.containsKey(sec)) {
              bucketOrder.add(sec);
              buckets[sec] = [];
            }
            buckets[sec]!.add(e);
          } else {
            unsectioned.add(e);
          }
        }

        list.clear();
        for (final sec in bucketOrder) {
          final bucket = buckets[sec]!;
          collator.sortByMedia(bucket, (e) => e.name);
          list.addAll(bucket);
        }
        if (unsectioned.isNotEmpty) {
          collator.sortByMedia(unsectioned, (e) => e.name);
          list.addAll(unsectioned);
        }
      } else {
        collator.sortByMedia(list, (e) => e.name);
      }
    }

    sortEntries(dirs);
    sortEntries(files);

    final visible = [...dirs, ...files];
    final compatible = files.where((e) => e.isCompatible).toList();

    _cachedRawEntries = rawEntries;
    _cachedHideIncompatible = hideIncompatible;
    _cachedLocale = locale;
    _cachedVisibleEntries = visible;
    _cachedCompatibleFiles = compatible;

    return (visible, compatible);
  }

  @override
  void didUpdateWidget(RemoteBrowsePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.server.id != widget.server.id) {
      _subscribePathStatus(widget.server.id);
    }
  }

  void _subscribePathStatus(String serverId) {
    _libraryPathsSub?.cancel();
    _downloadedPathsSub?.cancel();
    if (getIt.isRegistered<RemoteRepository>()) {
      final remoteRepo = getIt<RemoteRepository>();
      _libraryPathsSub = remoteRepo.watchLibraryRemotePaths(serverId).listen((
        paths,
      ) {
        if (mounted) {
          setState(() {
            _libraryRemotePaths = paths;
          });
        }
      });
      _downloadedPathsSub = remoteRepo
          .watchDownloadedRemotePaths(serverId)
          .listen((paths) {
            if (mounted) {
              setState(() {
                _downloadedRemotePaths = paths;
              });
            }
          });
    }
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedPaths.clear();
    });
  }

  void _toggleSelection(String path) {
    setState(() {
      if (_selectedPaths.contains(path)) {
        _selectedPaths.remove(path);
        if (_selectedPaths.isEmpty) {
          _isSelectionMode = false;
        }
      } else {
        _selectedPaths.add(path);
      }
    });
  }

  void _saveScrollOffset(String path) {
    if (_scrollController.hasClients) {
      _scrollOffsets[path] = _scrollController.offset;
    }
  }

  void _restoreScrollOffset(String path) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }
      final offset = _scrollOffsets[path] ?? 0.0;
      final max = _scrollController.position.maxScrollExtent;
      _scrollController.jumpTo(offset.clamp(0.0, max));
    });
  }

  String _displayPath(RemoteState state) {
    if (widget.server.serverType == ServerType.sftp) {
      return state.currentPath;
    }
    final parts = [
      ...state.pathLabelHistory,
      state.currentPathLabel,
    ].where((label) => label.isNotEmpty && label != '/').toList();
    if (parts.isEmpty) {
      return '/';
    }
    return parts.join(' / ');
  }

  String _displayParentPath(RemoteState state, String? parentPath) {
    if (parentPath == null) {
      return '';
    }
    if (widget.server.serverType == ServerType.sftp) {
      return parentPath;
    }
    if (state.pathLabelHistory.isNotEmpty) {
      return state.pathLabelHistory.last;
    }
    return parentPath;
  }

  @override
  void dispose() {
    _libraryPathsSub?.cancel();
    _downloadedPathsSub?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _subscribePathStatus(widget.server.id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final root = widget.server.remoteRoot;
      context.read<RemoteBloc>().add(
        RemoteBrowseRequested(
          serverId: widget.server.id,
          remotePath: root,
          displayName: root.isEmpty || root == '/' ? '/' : root,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasActiveTrack = context.select<PlayerBloc, bool>(
      (b) => b.state.currentTrack != null,
    );
    final hideIncompatible = context.select<SettingsBloc, bool>(
      (b) => b.state.settings.hideIncompatibleRemoteFiles,
    );

    return PrimaryScrollController(
      controller: _scrollController,
      child: AppShowcaseWrapper(
        pageKey: AppShowcaseKeys.remoteBrowse,
        showcaseKeys: [_browseBreadcrumbKey, _browseActionsKey],
        builder: (showcaseContext) => Scaffold(
          primary: false,
          body: BlocConsumer<RemoteBloc, RemoteState>(
            listenWhen: (previous, current) =>
                previous.currentPath != current.currentPath ||
                (previous.isBrowsing &&
                    !current.isBrowsing &&
                    previous.currentPath == current.currentPath) ||
                (previous.message != current.message &&
                    current.message != null) ||
                (previous.errorMessage != current.errorMessage &&
                    current.errorMessage != null),
            listener: (context, state) {
              if (state.errorMessage != null &&
                  state.errorMessage!.isNotEmpty) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage!),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
              }
              if (state.message != null &&
                  state.message!.startsWith('imported:')) {
                final countStr = state.message!.split(':').last;
                final count = int.tryParse(countStr) ?? 0;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.tracksImportedSuccess(count)),
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
              final previousPath = _trackedPath;
              if (previousPath != null && previousPath != state.currentPath) {
                _saveScrollOffset(previousPath);
                _exitSelectionMode();
              }
              _trackedPath = state.currentPath;
              if (!state.isBrowsing) {
                _restoreScrollOffset(state.currentPath);
              }
            },

            builder: (context, state) {
              final queueJobs = RemoteDownloadQueue.activeJobs(state.jobs);
              final (
                visibleEntries,
                compatibleFiles,
              ) = _getVisibleAndCompatibleEntries(
                state.browseEntries,
                hideIncompatible,
                Localizations.localeOf(context),
              );
              final allDirectories =
                  visibleEntries.isNotEmpty &&
                  visibleEntries.every((e) => e.isDirectory);
              final isAllSelected =
                  compatibleFiles.isNotEmpty &&
                  _selectedPaths.length == compatibleFiles.length;

              String? getParentPath(String currentPath, List<String> history) {
                if (history.isNotEmpty) {
                  return history.last;
                }
                final dir = p.dirname(currentPath);
                if (dir != currentPath && dir != '.' && dir.isNotEmpty) {
                  return dir;
                }
                return null;
              }

              // Determine parent path and if we can navigate up
              final currentPath = state.currentPath;
              final parentPath = getParentPath(currentPath, state.pathHistory);
              final hasParent = parentPath != null;
              final displayCurrentPath = _displayPath(state);
              final displayParentPath = _displayParentPath(state, parentPath);

              final appBar = _isSelectionMode
                  ? MultiSelectAppBar(
                      selectedCount: _selectedPaths.length,
                      onClose: _exitSelectionMode,
                      isAllSelected: isAllSelected,
                      onToggleSelectAll: () {
                        setState(() {
                          if (isAllSelected) {
                            _selectedPaths.clear();
                            _isSelectionMode = false;
                          } else {
                            _selectedPaths.addAll(
                              compatibleFiles.map((f) => f.path),
                            );
                          }
                        });
                      },
                      actions: [
                        IconButton(
                          tooltip: l10n.addToLibrary,
                          icon: const Icon(Icons.library_add),
                          onPressed: () {
                            final bloc = context.read<RemoteBloc>();
                            final entriesToAdd = visibleEntries
                                .where(
                                  (e) =>
                                      _selectedPaths.contains(e.path) &&
                                      !_libraryRemotePaths.contains(e.path) &&
                                      !_downloadedRemotePaths.contains(e.path),
                                )
                                .toList();
                            for (final entry in entriesToAdd) {
                              bloc.add(
                                RemoteAddToLibraryRequested(
                                  serverId: widget.server.id,
                                  entry: entry,
                                ),
                              );
                            }
                            final count = entriesToAdd.length;
                            _exitSelectionMode();
                            if (mounted && count > 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.addedToLibrary),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                        ),
                        IconButton(
                          tooltip: l10n.download,
                          icon: const Icon(Icons.download),
                          onPressed: () {
                            final activeJobPaths = state.jobs
                                .where(
                                  (j) =>
                                      j.serverId == widget.server.id &&
                                      (j.status == DownloadStatus.queued ||
                                          j.status == DownloadStatus.running ||
                                          j.status == DownloadStatus.completed),
                                )
                                .map((j) => j.remotePath)
                                .toSet();

                            final pathsToDownload = _selectedPaths
                                .where(
                                  (p) =>
                                      !_downloadedRemotePaths.contains(p) &&
                                      !activeJobPaths.contains(p),
                                )
                                .toList();

                            final count = pathsToDownload.length;
                            final bloc = context.read<RemoteBloc>();
                            for (final path in pathsToDownload) {
                              final entry = visibleEntries
                                  .where((e) => e.path == path)
                                  .firstOrNull;
                              bloc.add(
                                RemoteEnqueueDownloadRequested(
                                  serverId: widget.server.id,
                                  remotePath: path,
                                  displayName: entry?.name,
                                ),
                              );
                            }
                            _exitSelectionMode();
                            if (mounted && count > 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.enqueuedFilesCount(count)),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    )
                  : AppBar(
                      leading: IconButton(
                        icon: const Icon(Icons.arrow_back),
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).backButtonTooltip,
                        onPressed: () {
                          if (_isSelectionMode) {
                            _exitSelectionMode();
                          } else if (hasParent) {
                            context.read<RemoteBloc>().add(
                              RemoteNavigateBackRequested(
                                serverId: widget.server.id,
                              ),
                            );
                          } else {
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                      title: AppShowcase(
                        showcaseKey: _browseBreadcrumbKey,
                        title: widget.server.name,
                        description: l10n.showcaseRemoteBrowsePathDesc,
                        child: Text(widget.server.name),
                      ),
                      actions: [
                        AppShowcase(
                          showcaseKey: _browseActionsKey,
                          title: l10n.downloads,
                          description: l10n.showcaseRemoteBrowseActionsDesc,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!hasParent)
                                Builder(
                                  builder: (context) {
                                    final isImporting = state.importJobs.any(
                                      (j) =>
                                          j.serverId == widget.server.id &&
                                          j.status ==
                                              RemoteImportStatus.running,
                                    );

                                    return IconButton(
                                      tooltip: isImporting
                                          ? l10n.viewImportProgress
                                          : l10n.flushScrobblesNow,
                                      icon: isImporting
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Icon(Icons.sync),
                                      onPressed: () {
                                        if (isImporting) {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) => BlocProvider.value(
                                                value: context
                                                    .read<RemoteBloc>(),
                                                child:
                                                    const RemoteImportsOverviewPage(),
                                              ),
                                            ),
                                          );
                                        } else {
                                          context.read<RemoteBloc>().add(
                                            RemoteImportServerTracksRequested(
                                              serverId: widget.server.id,
                                            ),
                                          );
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                l10n.importStarted(
                                                  widget.server.name,
                                                ),
                                              ),
                                              action: SnackBarAction(
                                                label: l10n.viewImportProgress,
                                                onPressed: () {
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute<void>(
                                                      builder: (_) =>
                                                          BlocProvider.value(
                                                            value: context
                                                                .read<
                                                                  RemoteBloc
                                                                >(),
                                                            child:
                                                                const RemoteImportsOverviewPage(),
                                                          ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                    );
                                  },
                                ),

                              BlocBuilder<RemoteBloc, RemoteState>(
                                builder: (context, remoteState) {
                                  final activeJobs = remoteState.jobs
                                      .where(
                                        (j) =>
                                            j.status == .running ||
                                            j.status == .queued,
                                      )
                                      .toList();

                                  if (remoteState.jobs.isEmpty) {
                                    return const SizedBox.shrink();
                                  }

                                  final isDownloading = activeJobs.isNotEmpty;
                                  final runningJobs = remoteState.jobs
                                      .where((j) => j.status == .running)
                                      .toList();
                                  double? progress;
                                  if (runningJobs.isNotEmpty) {
                                    final sum = runningJobs
                                        .map((j) => j.progress)
                                        .reduce((a, b) => a + b);
                                    progress = sum / runningJobs.length;
                                  }

                                  final button = IconButton(
                                    tooltip: l10n.downloads,
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const RemoteDownloadsOverviewPage(),
                                        ),
                                      );
                                    },
                                    icon: Icon(
                                      isDownloading
                                          ? Icons.downloading
                                          : Icons.download_done,
                                      color: isDownloading
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                          : null,
                                    ),
                                  );

                                  if (isDownloading) {
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        right: 8.0,
                                      ),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          SizedBox(
                                            width: 32,
                                            height: 32,
                                            child: CircularProgressIndicator(
                                              value: progress,
                                              strokeWidth: 2,
                                            ),
                                          ),
                                          button,
                                        ],
                                      ),
                                    );
                                  }

                                  return button;
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    );

              Widget body;
              if (state.isBrowsing && visibleEntries.isEmpty && !hasParent) {
                body = Column(
                  children: [
                    const Expanded(
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    if (queueJobs.isNotEmpty)
                      RemoteDownloadQueue(jobs: queueJobs, compact: true),
                  ],
                );
              } else if (state.errorMessage != null &&
                  visibleEntries.isEmpty &&
                  !hasParent) {
                body = Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.cloud_off_outlined,
                                size: 56,
                                color: Theme.of(context).colorScheme.error,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                state.errorMessage!,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 24),
                              FilledButton.tonalIcon(
                                icon: const Icon(Icons.refresh),
                                label: Text(l10n.retry),
                                onPressed: () {
                                  context.read<RemoteBloc>().add(
                                    RemoteBrowseRequested(
                                      serverId: widget.server.id,
                                      remotePath: state.currentPath,
                                      displayName: state.currentPathLabel,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (queueJobs.isNotEmpty)
                      RemoteDownloadQueue(jobs: queueJobs, compact: true),
                  ],
                );
              } else {
                body = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Material(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      child: ListTile(
                        dense: true,
                        title: Text(
                          l10n.currentDirectory,
                          style: const TextStyle(fontSize: 12),
                        ),
                        subtitle: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Text(
                                displayCurrentPath,
                                overflow: TextOverflow.ellipsis,
                                textDirection: TextDirection
                                    .rtl, // Forces truncation at the start
                                textAlign: TextAlign
                                    .left, // Keeps text visually on the left side
                              ),
                            ],
                          ),
                        ),
                        onTap: hasParent
                            ? () {
                                context.read<RemoteBloc>().add(
                                  RemoteNavigateBackRequested(
                                    serverId: widget.server.id,
                                  ),
                                );
                              }
                            : null,
                      ),
                    ),

                    if (state.isBrowsing) const LinearProgressIndicator(),
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          if (state.errorMessage != null &&
                              visibleEntries.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.cloud_off_outlined,
                                      size: 56,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.error,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      state.errorMessage!,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                    const SizedBox(height: 24),
                                    FilledButton.tonalIcon(
                                      icon: const Icon(Icons.refresh),
                                      label: Text(l10n.retry),
                                      onPressed: () {
                                        context.read<RemoteBloc>().add(
                                          RemoteBrowseRequested(
                                            serverId: widget.server.id,
                                            remotePath: state.currentPath,
                                            displayName: state.currentPathLabel,
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                          if (!state.isBrowsing && visibleEntries.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.folder_open_outlined,
                                      size: 56,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      l10n.emptyLibrary,
                                      textAlign: TextAlign.center,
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
                            );
                          }
                          final bottomPad = context.bottomBarSpacing(
                            hasActiveTrack: hasActiveTrack,
                          );
                          // Lock row height so alphabet mapping cannot drift.
                          const tileHeight = 56.0;
                          const dividerHeight = 1.0;
                          const rowExtent = tileHeight + dividerHeight;

                          return AlphabetScrollWrapper<RemoteEntry>(
                            items: visibleEntries,
                            getItemName: (entry) => entry.name,
                            // Preserve server index buckets (e.g. Subsonic `#` block)
                            // when present; fallback to deriving letter from name.
                            getSectionLetterForItem: (entry) =>
                                (entry.sectionIndex != null &&
                                    entry.sectionIndex!.isNotEmpty)
                                ? entry.sectionIndex!
                                : AlphabetScrollWrapper.getSectionLetter(
                                    entry.name,
                                  ),
                            scrollController: _scrollController,
                            headerHeight: hasParent ? tileHeight : 0.0,
                            itemHeight: tileHeight,
                            separatorHeight: dividerHeight,
                            bottomPadding: bottomPad,
                            // Alphabet jump only makes sense for directory indexes.
                            enabled: allDirectories,
                            child: ListView.builder(
                              controller: _scrollController,
                              itemExtent: allDirectories ? rowExtent : null,
                              padding: EdgeInsets.only(bottom: bottomPad),
                              itemCount:
                                  visibleEntries.length + (hasParent ? 1 : 0),
                              itemBuilder: (context, index) {
                                late final Widget tile;
                                // Render the "Up/Back" directory as the very first item
                                if (hasParent && index == 0) {
                                  tile = _RemoteEntryTile(
                                    leading: const Icon(
                                      Icons.drive_file_move_rtl,
                                    ),
                                    title: Text(
                                      displayParentPath,
                                      overflow: TextOverflow.ellipsis,
                                      textDirection: TextDirection
                                          .rtl, // Forces truncation at the start
                                      textAlign: TextAlign
                                          .left, // Keeps text visually on the left
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge,
                                    ),
                                    onTap: () {
                                      context.read<RemoteBloc>().add(
                                        RemoteNavigateBackRequested(
                                          serverId: widget.server.id,
                                        ),
                                      );
                                    },
                                  );
                                } else {
                                  // Shift the index for actual directory entries
                                  final entryIndex = hasParent
                                      ? index - 1
                                      : index;
                                  final entry = visibleEntries[entryIndex];
                                  final isCompatible = entry.isCompatible;
                                  final isSelected = _selectedPaths.contains(
                                    entry.path,
                                  );

                                  tile = _RemoteEntryTile(
                                    enabled: isCompatible,
                                    leading:
                                        _isSelectionMode && !entry.isDirectory
                                        ? Checkbox(
                                            value: isSelected,
                                            onChanged: isCompatible
                                                ? (_) => _toggleSelection(
                                                    entry.path,
                                                  )
                                                : null,
                                          )
                                        : Icon(
                                            entry.isDirectory
                                                ? Icons.folder_outlined
                                                : Icons
                                                      .insert_drive_file_outlined,
                                          ),
                                    title: Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            entry.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: isCompatible
                                                ? Theme.of(
                                                    context,
                                                  ).textTheme.bodyLarge
                                                : TextStyle(
                                                    color: Theme.of(
                                                      context,
                                                    ).disabledColor,
                                                  ),
                                          ),
                                        ),
                                        if (!entry.isDirectory &&
                                            Track.isTitleExplicit(
                                              entry.name,
                                            )) ...[
                                          const SizedBox(width: 4),
                                          Icon(
                                            Icons.explicit,
                                            size: 14,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                        ],
                                      ],
                                    ),
                                    subtitle: entry.size != null
                                        ? Text(
                                            _formatFileSize(entry.size!),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                          )
                                        : null,
                                    trailing: () {
                                      if (_isSelectionMode) return null;
                                      if (entry.isDirectory) {
                                        return const Icon(Icons.chevron_right);
                                      }
                                      final jobs = state.jobs
                                          .where(
                                            (j) =>
                                                j.remotePath == entry.path &&
                                                j.serverId == widget.server.id,
                                          )
                                          .toList();
                                      final job = jobs.isNotEmpty
                                          ? jobs.first
                                          : null;

                                      final isDownloaded =
                                          (job != null &&
                                              job.status == .completed) ||
                                          _downloadedRemotePaths.contains(
                                            entry.path,
                                          );

                                      final isInLibrary =
                                          isDownloaded ||
                                          _libraryRemotePaths.contains(
                                            entry.path,
                                          );

                                      late final Widget actionWidget;
                                      if (job != null &&
                                          (job.status == .running ||
                                              job.status == .queued)) {
                                        final double progress = job.progress;
                                        final percent = (progress * 100)
                                            .toInt();
                                        // Subsonic often omits Content-Length; show an
                                        // indeterminate spinner until real progress arrives.
                                        final showDeterminate =
                                            job.status == .running &&
                                            progress > 0;
                                        actionWidget = SizedBox(
                                          width: 48,
                                          height: 48,
                                          child: Center(
                                            child: Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                SizedBox(
                                                  width: 24,
                                                  height: 24,
                                                  child:
                                                      CircularProgressIndicator(
                                                        value: showDeterminate
                                                            ? progress.clamp(
                                                                0.0,
                                                                1.0,
                                                              )
                                                            : null,
                                                        strokeWidth: 2,
                                                      ),
                                                ),
                                                if (showDeterminate)
                                                  Text(
                                                    // ignore: avoid_hardcoded_text
                                                    '$percent%',
                                                    style: const TextStyle(
                                                      fontSize: 8,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        );
                                      } else if (isDownloaded) {
                                        actionWidget = SizedBox(
                                          width: 48,
                                          height: 48,
                                          child: Icon(
                                            Icons.check_circle,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                          ),
                                        );
                                      } else {
                                        actionWidget = Row(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            if (isInLibrary)
                                              IconButton(
                                                tooltip: l10n.addedToLibrary,
                                                icon: Icon(
                                                  Icons.library_add_check,
                                                  color: Theme.of(
                                                    context,
                                                  ).colorScheme.primary,
                                                ),
                                                onPressed: null,
                                              )
                                            else
                                              IconButton(
                                                tooltip: l10n.addToLibrary,
                                                onPressed: isCompatible
                                                    ? () {
                                                        context
                                                            .read<RemoteBloc>()
                                                            .add(
                                                              RemoteAddToLibraryRequested(
                                                                serverId: widget
                                                                    .server
                                                                    .id,
                                                                entry: entry,
                                                              ),
                                                            );
                                                        if (context.mounted) {
                                                          ScaffoldMessenger.of(
                                                            context,
                                                          ).showSnackBar(
                                                            SnackBar(
                                                              content: Text(
                                                                l10n.addedToLibrary,
                                                              ),
                                                              duration:
                                                                  const Duration(
                                                                    seconds: 2,
                                                                  ),
                                                            ),
                                                          );
                                                        }
                                                      }
                                                    : null,
                                                icon: const Icon(
                                                  Icons.library_add,
                                                ),
                                              ),
                                            IconButton(
                                              tooltip: isCompatible
                                                  ? l10n.download
                                                  : l10n.incompatibleFile,
                                              onPressed: isCompatible
                                                  ? () {
                                                      context
                                                          .read<RemoteBloc>()
                                                          .add(
                                                            RemoteEnqueueDownloadRequested(
                                                              serverId: widget
                                                                  .server
                                                                  .id,
                                                              remotePath:
                                                                  entry.path,
                                                              displayName:
                                                                  entry.name,
                                                            ),
                                                          );
                                                    }
                                                  : null,
                                              icon: const Icon(Icons.download),
                                            ),
                                          ],
                                        );
                                      }

                                      final qualityStr = entry.qualityLabel;
                                      if (qualityStr != null &&
                                          qualityStr.isNotEmpty) {
                                        return Row(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            _QualityBadge(
                                              quality: qualityStr,
                                              tooltip: entry.qualityTooltip,
                                            ),
                                            const SizedBox(width: 4),
                                            actionWidget,
                                          ],
                                        );
                                      }

                                      return actionWidget;
                                    }(),
                                    onTap: entry.isDirectory
                                        ? () {
                                            context.read<RemoteBloc>().add(
                                              RemoteBrowseRequested(
                                                serverId: widget.server.id,
                                                remotePath: entry.path,
                                                displayName: entry.name,
                                              ),
                                            );
                                          }
                                        : (isCompatible
                                              ? (_isSelectionMode
                                                    ? () => _toggleSelection(
                                                        entry.path,
                                                      )
                                                    : null)
                                              : null),
                                    onLongPress: hapticLongPress(
                                      (!entry.isDirectory && isCompatible)
                                          ? () {
                                              setState(() {
                                                _isSelectionMode = true;
                                                _toggleSelection(entry.path);
                                              });
                                            }
                                          : null,
                                    ),
                                  );
                                }

                                return Column(
                                  children: [
                                    allDirectories
                                        ? SizedBox(
                                            height: tileHeight,
                                            child: tile,
                                          )
                                        : ConstrainedBox(
                                            constraints: const BoxConstraints(
                                              minHeight: tileHeight,
                                            ),
                                            child: tile,
                                          ),
                                    const Divider(height: dividerHeight),
                                  ],
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              }

              return PopScope(
                canPop: !_isSelectionMode && !hasParent,
                onPopInvokedWithResult: (didPop, result) {
                  if (didPop) return;
                  if (_isSelectionMode) {
                    _exitSelectionMode();
                    return;
                  }
                  if (hasParent) {
                    context.read<RemoteBloc>().add(
                      RemoteNavigateBackRequested(serverId: widget.server.id),
                    );
                  }
                },
                child: Scaffold(appBar: appBar, body: body),
              );
            },
          ),
        ),
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes >= 1024 * 1024 * 1024) {
      final gb = bytes / (1024 * 1024 * 1024);
      return '${gb.toStringAsFixed(gb < 10 ? 2 : 1).replaceAll(RegExp(r'\.?0+$'), '')} GB';
    }
    if (bytes >= 1024 * 1024) {
      final mb = bytes / (1024 * 1024);
      return '${mb.toStringAsFixed(mb < 10 ? 2 : 1).replaceAll(RegExp(r'\.?0+$'), '')} MB';
    }
    if (bytes >= 1024) {
      final kb = bytes / 1024;
      return '${kb.toStringAsFixed(kb < 10 ? 2 : 1).replaceAll(RegExp(r'\.?0+$'), '')} KB';
    }
    return '$bytes B';
  }
}

/// Vertically centered row tile for remote directory and track entries.
class _RemoteEntryTile extends StatelessWidget {
  const _RemoteEntryTile({
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.enabled = true,
  });

  final Widget leading;
  final Widget title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      enableFeedback: false,
      onTap: enabled ? onTap : null,
      onLongPress: enabled ? onLongPress : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              leading,
              const SizedBox(width: 16.0),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title,
                    if (subtitle != null) ...[
                      const SizedBox(height: 2.0),
                      subtitle!,
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8.0), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact quality column badge similar to Navidrome (e.g. 'FLAC 24/96', 'MP3 320', 'DSD64').
class _QualityBadge extends StatelessWidget {
  const _QualityBadge({required this.quality, this.tooltip});

  final String quality;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badge = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Container(
        constraints: const BoxConstraints(minWidth: 54),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.7,
          ),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            width: 0.8,
          ),
        ),
        child: Text(
          quality,
          maxLines: 1,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, preferBelow: false, child: badge);
    }
    return badge;
  }
}

/// Preview of RemoteBrowsePage UI structure.
@PagePreview(name: 'RemoteBrowsePage Preview')
Widget remoteBrowsePagePreview() {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Browse SFTP / Music'),
      actions: [IconButton(icon: const Icon(Icons.download), onPressed: () {})],
    ),
    body: ListView(
      children: const [
        ListTile(
          leading: Icon(Icons.folder, color: Colors.amber),
          title: Text('Rock Collection'),
          subtitle: Text('Folder'),
        ),
        ListTile(
          leading: Icon(Icons.audiotrack, color: Colors.deepOrange),
          title: Text('Track01.flac'),
          subtitle: Text('32.4 MB'),
          trailing: Icon(Icons.download),
        ),
      ],
    ),
  );
}
