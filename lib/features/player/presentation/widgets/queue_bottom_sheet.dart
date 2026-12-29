// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/mixtape/presentation/pages/mixtape_action_page.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';

/// Modal bottom sheet displaying the play queue with reordering, play order indicators, and swipe-to-play-next.
class QueueBottomSheet extends StatelessWidget {
  /// Creates the queue bottom sheet.
  const QueueBottomSheet({super.key, this.isSideSheet = false});

  /// Whether this is rendered as a right side sheet.
  final bool isSideSheet;

  /// Whether Lottie animations should run.
  /// Set to false in tests to prevent infinite looping tickers during pumpAndSettle.
  @visibleForTesting
  static bool enableAnimations = true;

  /// Shows the queue bottom/side sheet modal.
  static Future<void> show(BuildContext context) {
    final playerBloc = context.read<PlayerBloc>();
    final mixtapeBloc = context.read<MixtapeBloc>();
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    if (isLandscape) {
      final l10n = AppLocalizations.of(context);
      return showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: l10n.queue,
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (context, animation, secondaryAnimation) {
          return Align(
            alignment: Alignment.centerRight,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(animation),
              child: Material(
                elevation: 8,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(16),
                ),
                child: SizedBox(
                  width: 360,
                  child: MultiBlocProvider(
                    providers: [
                      BlocProvider.value(value: playerBloc),
                      BlocProvider.value(value: mixtapeBloc),
                    ],
                    child: const QueueBottomSheet(isSideSheet: true),
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      // shape: const RoundedRectangleBorder(
      //   borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      // ),
      builder: (sheetContext) {
        return MultiBlocProvider(
          providers: [
            BlocProvider.value(value: playerBloc),
            BlocProvider.value(value: mixtapeBloc),
          ],
          child: const QueueBottomSheet(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return BlocBuilder<PlayerBloc, PlayerViewState>(
      builder: (context, state) {
        final queue = state.queue;
        final currentTrack = state.currentTrack;
        final currentIndex = currentTrack != null
            ? queue.indexWhere((t) => t.id == currentTrack.id)
            : -1;

        Widget buildContent(ScrollController? scrollController) {
          return Column(
            children: [
              if (!isSideSheet) ...[
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.4,
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ).scaled(context),
                child: Row(
                  children: [
                    Icon(Icons.queue_music, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.queue,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            // ignore: avoid_hardcoded_text
                            '${currentIndex >= 0 ? queue.length - currentIndex : queue.length} ${l10n.tracks}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    BlocBuilder<MixtapeBloc, MixtapeState>(
                      builder: (context, mixtapeState) {
                        final isInSession = mixtapeState.isInSession;
                        final isLargeScale =
                            MediaQuery.textScalerOf(context).scale(1.0) > 1.2;
                        final label = isInSession
                            ? l10n.mixtapeLive
                            : l10n.mixtape;
                        final icon = Icon(
                          isInSession
                              ? Icons.connect_without_contact
                              : Icons.connect_without_contact_outlined,
                          size: 18,
                        );

                        if (isLargeScale) {
                          return IconButton(
                            tooltip: label,
                            icon: icon,
                            onPressed: () => MixtapeActionPage.show(context),
                          );
                        }

                        return TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: isInSession
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                            backgroundColor: isInSession
                                ? theme.colorScheme.primary.withValues(
                                    alpha: 0.12,
                                  )
                                : null,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                          ),
                          icon: icon,
                          label: Text(
                            label,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onPressed: () => MixtapeActionPage.show(context),
                        );
                      },
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: l10n.close,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              // const Divider(height: 1),
              Expanded(
                child:
                    (currentIndex >= 0
                            ? queue.length - currentIndex
                            : queue.length) <=
                        0
                    ? Center(
                        child: Text(
                          l10n.queueIsEmpty,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : Builder(
                        builder: (context) {
                          final textScale = MediaQuery.textScalerOf(
                            context,
                          ).scale(1.0).clamp(1.0, 2.5);
                          final itemExtent =
                              (72.0 * (1.0 + (textScale - 1.0) * 0.65))
                                  .ceilToDouble();
                          final reduceMotion = MediaQuery.disableAnimationsOf(
                            context,
                          );
                          final widgetsL10n = WidgetsLocalizations.of(context);
                          final visibleCount = currentIndex >= 0
                              ? queue.length - currentIndex
                              : queue.length;

                          return ReorderableListView.builder(
                            scrollController: scrollController,
                            itemExtent: itemExtent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                              vertical: 4.0,
                            ).copyWith(bottom: 24),
                            proxyDecorator: (child, index, animation) {
                              return AnimatedBuilder(
                                animation: animation,
                                builder: (context, child) {
                                  final animValue = Curves.easeInOut.transform(
                                    animation.value,
                                  );
                                  final elevation = animValue * 6.0;
                                  return Material(
                                    elevation: elevation,
                                    shadowColor: Colors.black.withValues(
                                      alpha: 0.4,
                                    ),
                                    color: theme
                                        .colorScheme
                                        .surfaceContainerHighest
                                        .withValues(alpha: 0.95),
                                    borderRadius: BorderRadius.circular(12),
                                    clipBehavior: Clip.antiAlias,
                                    child: child,
                                  );
                                },
                                child: child,
                              );
                            },
                            itemCount: visibleCount,
                            onReorderItem: (oldIndex, newIndex) {
                              final offset = currentIndex >= 0
                                  ? currentIndex
                                  : 0;
                              context.read<PlayerBloc>().add(
                                PlayerQueueReordered(
                                  oldIndex + offset,
                                  newIndex + offset,
                                ),
                              );
                            },
                            itemBuilder: (context, index) {
                              final actualIndex =
                                  index +
                                  (currentIndex >= 0 ? currentIndex : 0);
                              final isCurrent = actualIndex == currentIndex;
                              final rawItem = queue[actualIndex];
                              final item =
                                  (isCurrent && state.currentTrack != null)
                                  ? state.currentTrack!
                                  : rawItem;
                              final isAfterCurrent =
                                  currentIndex >= 0 &&
                                  actualIndex > currentIndex;
                              final playOrderNumber = isAfterCurrent
                                  ? (actualIndex - currentIndex)
                                  : null;

                              final currentBadgeSize = (24.0 * textScale).clamp(
                                24.0,
                                32.0,
                              );
                              final orderBadgeSize = (22.0 * textScale).clamp(
                                22.0,
                                30.0,
                              );

                              // Build the status badge overlaid on album art.
                              Widget statusBadge;
                              if (isCurrent) {
                                statusBadge = Container(
                                  width: currentBadgeSize,
                                  height: currentBadgeSize,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: theme.colorScheme.primaryContainer
                                        .withValues(alpha: 0.92),
                                  ),
                                  child: Center(
                                    child: ColorFiltered(
                                      colorFilter: ColorFilter.mode(
                                        theme.colorScheme.onPrimaryContainer,
                                        BlendMode.srcIn,
                                      ),
                                      child: ExcludeSemantics(
                                        child: Lottie.asset(
                                          AppAssets.nowPlaying,
                                          animate:
                                              enableAnimations && !reduceMotion,
                                          width: 14,
                                          height: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              } else if (isAfterCurrent) {
                                statusBadge = Container(
                                  width: orderBadgeSize,
                                  height: orderBadgeSize,
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: theme
                                        .colorScheme
                                        .surfaceContainerHigh
                                        .withValues(alpha: 0.92),
                                  ),
                                  child: Center(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        // ignore: avoid_hardcoded_text
                                        '$playOrderNumber',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              } else {
                                statusBadge = Container(
                                  width: orderBadgeSize,
                                  height: orderBadgeSize,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: theme
                                        .colorScheme
                                        .surfaceContainerHigh
                                        .withValues(alpha: 0.75),
                                  ),
                                  child: Center(
                                    child: Icon(
                                      Icons.history,
                                      size: 13,
                                      color: theme.colorScheme.outline,
                                    ),
                                  ),
                                );
                              }

                              // Square album art with the status badge in the
                              // bottom-right corner.
                              final leadingWidget = SizedBox(
                                width: 48,
                                height: 48,
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: TrackCoverArt(
                                        smallPath: item.smallArtworkPath,
                                        mediumPath: item.mediumArtworkPath,
                                        largePath: item.largeArtworkPath,
                                        artworkPath: item.artworkPath,
                                        fallbackIcon: Icons.music_note,
                                      ),
                                    ),
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: statusBadge,
                                    ),
                                  ],
                                ),
                              );

                              final isRtl =
                                  Directionality.of(context) ==
                                  TextDirection.rtl;

                              final swipeBackground = Container(
                                color: theme.colorScheme.primary,
                                alignment: isRtl
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: Row(
                                  mainAxisAlignment: isRtl
                                      ? MainAxisAlignment.end
                                      : MainAxisAlignment.start,
                                  children: isRtl
                                      ? [
                                          Text(
                                            l10n.playNext,
                                            style: TextStyle(
                                              color:
                                                  theme.colorScheme.onPrimary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Icon(
                                            Icons.playlist_play,
                                            color: theme.colorScheme.onPrimary,
                                          ),
                                        ]
                                      : [
                                          Icon(
                                            Icons.playlist_play,
                                            color: theme.colorScheme.onPrimary,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            l10n.playNext,
                                            style: TextStyle(
                                              color:
                                                  theme.colorScheme.onPrimary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                ),
                              );

                              final swipeSecondaryBackground = Container(
                                color: theme.colorScheme.error,
                                alignment: isRtl
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: Row(
                                  mainAxisAlignment: isRtl
                                      ? MainAxisAlignment.start
                                      : MainAxisAlignment.end,
                                  children: isRtl
                                      ? [
                                          Icon(
                                            Icons.delete_outline,
                                            color: theme.colorScheme.onError,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            l10n.remove,
                                            style: TextStyle(
                                              color: theme.colorScheme.onError,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ]
                                      : [
                                          Text(
                                            l10n.remove,
                                            style: TextStyle(
                                              color: theme.colorScheme.onError,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Icon(
                                            Icons.remove_circle,
                                            color: theme.colorScheme.onError,
                                          ),
                                        ],
                                ),
                              );

                              final customActions =
                                  <CustomSemanticsAction, VoidCallback>{};
                              if (!isCurrent) {
                                customActions[CustomSemanticsAction(
                                  label: l10n.playNext,
                                )] = () {
                                  final targetIndex = currentIndex >= 0
                                      ? currentIndex + 1
                                      : 0;
                                  context.read<PlayerBloc>().add(
                                    PlayerQueueReordered(
                                      actualIndex,
                                      targetIndex,
                                    ),
                                  );
                                };
                                customActions[CustomSemanticsAction(
                                  label: l10n.remove,
                                )] = () {
                                  context.read<PlayerBloc>().add(
                                    PlayerQueueItemRemoved(actualIndex),
                                  );
                                };
                              }
                              if (index > 0) {
                                customActions[CustomSemanticsAction(
                                  label: widgetsL10n.reorderItemUp,
                                )] = () {
                                  context.read<PlayerBloc>().add(
                                    PlayerQueueReordered(
                                      actualIndex,
                                      actualIndex - 1,
                                    ),
                                  );
                                };
                              }
                              if (index < visibleCount - 1) {
                                customActions[CustomSemanticsAction(
                                  label: widgetsL10n.reorderItemDown,
                                )] = () {
                                  context.read<PlayerBloc>().add(
                                    PlayerQueueReordered(
                                      actualIndex,
                                      actualIndex + 1,
                                    ),
                                  );
                                };
                              }

                              return Semantics(
                                key: ValueKey(
                                  'queue_item_${item.id}_$actualIndex',
                                ),
                                customSemanticsActions: customActions,
                                child: Dismissible(
                                  key: ValueKey(
                                    'queue_dismiss_${item.id}_$actualIndex',
                                  ),
                                  direction: isCurrent
                                      ? DismissDirection.none
                                      : DismissDirection.horizontal,
                                  background: swipeBackground,
                                  secondaryBackground: swipeSecondaryBackground,
                                  confirmDismiss: (direction) async {
                                    final isRemove = isRtl
                                        ? direction ==
                                              DismissDirection.startToEnd
                                        : direction ==
                                              DismissDirection.endToStart;

                                    if (isRemove) {
                                      context.read<PlayerBloc>().add(
                                        PlayerQueueItemRemoved(actualIndex),
                                      );
                                      return false;
                                    } else {
                                      final targetIndex = currentIndex >= 0
                                          ? currentIndex + 1
                                          : 0;
                                      context.read<PlayerBloc>().add(
                                        PlayerQueueReordered(
                                          actualIndex,
                                          targetIndex,
                                        ),
                                      );
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            l10n.playingNextTrack(
                                              item.title.isEmpty
                                                  ? l10n.unknownTitle
                                                  : item.title,
                                            ),
                                          ),
                                          duration: const Duration(seconds: 1),
                                        ),
                                      );
                                      return false;
                                    }
                                  },
                                  child: ListTile(
                                    key: ValueKey(
                                      'tile_${item.id}_$actualIndex',
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16.0,
                                      vertical: 4.0,
                                    ),
                                    selected: isCurrent,
                                    leading: leadingWidget,
                                    title: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            item.title.isEmpty
                                                ? l10n.unknownTitle
                                                : item.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: item.isCorrupted
                                                ? TextStyle(
                                                    color: Theme.of(
                                                      context,
                                                    ).disabledColor,
                                                  )
                                                : null,
                                          ),
                                        ),
                                        if (isCurrent &&
                                            !item.isCorrupted &&
                                            !item.isPodcast) ...[
                                          const SizedBox(width: 4),
                                          Tooltip(
                                            message: item.qualityTooltip,
                                            child: item.isHighQuality
                                                ? Icon(
                                                    Icons.high_quality,
                                                    size: 16,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  )
                                                : SvgPicture.asset(
                                                    AppAssets.highQualityOff,
                                                    width: 16,
                                                    height: 16,
                                                    colorFilter:
                                                        ColorFilter.mode(
                                                          Theme.of(context)
                                                              .colorScheme
                                                              .onSurfaceVariant,
                                                          BlendMode.srcIn,
                                                        ),
                                                  ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    subtitle: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (item.isExplicit &&
                                            !item.isCorrupted) ...[
                                          Icon(
                                            Icons.explicit,
                                            size: 14,
                                            semanticLabel: l10n.explicitContent,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 4),
                                        ],
                                        Expanded(
                                          child: Text(
                                            item.artist.isEmpty
                                                ? l10n.unknownArtist
                                                : item.artist,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: item.isCorrupted
                                                ? TextStyle(
                                                    color: Theme.of(
                                                      context,
                                                    ).disabledColor,
                                                  )
                                                : null,
                                          ),
                                        ),
                                        BlocBuilder<MixtapeBloc, MixtapeState>(
                                          builder: (context, mixtapeState) {
                                            final sessionItem = mixtapeState
                                                .session
                                                ?.queue
                                                .where(
                                                  (q) => q.trackId == item.id,
                                                )
                                                .firstOrNull;
                                            if (sessionItem == null) {
                                              return const SizedBox.shrink();
                                            }
                                            return Container(
                                              margin: const EdgeInsets.only(
                                                left: 6,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 1,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Color(
                                                  sessionItem
                                                      .queuedBy
                                                      .avatarColor,
                                                ).withValues(alpha: 0.18),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                l10n.addedByParticipant(
                                                  sessionItem.queuedBy.nickname,
                                                ),
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(
                                                    sessionItem
                                                        .queuedBy
                                                        .avatarColor,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (item.isCorrupted) ...[
                                          Tooltip(
                                            message: l10n
                                                .failedToRecognizeFileFormat,
                                            child: Icon(
                                              Icons.info_outline,
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.error,
                                            ),
                                          ),
                                        ],
                                        BlocBuilder<MixtapeBloc, MixtapeState>(
                                          builder: (context, mixtapeState) {
                                            final sessionItem = mixtapeState
                                                .session
                                                ?.queue
                                                .where(
                                                  (q) => q.trackId == item.id,
                                                )
                                                .firstOrNull;
                                            if (sessionItem == null) {
                                              return const SizedBox.shrink();
                                            }
                                            final myId =
                                                mixtapeState.session?.isHost ??
                                                    false
                                                ? mixtapeState
                                                      .session
                                                      ?.hostParticipant
                                                      .id
                                                : (context
                                                      .read<MixtapeBloc>()
                                                      .state
                                                      .session
                                                      ?.participants
                                                      .where((p) => !p.isHost)
                                                      .firstOrNull
                                                      ?.id);
                                            final hasVoted =
                                                myId != null &&
                                                sessionItem.voterIds.contains(
                                                  myId,
                                                );

                                            return InkWell(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              onTap: () {
                                                context.read<MixtapeBloc>().add(
                                                  MixtapeTrackVoteRequested(
                                                    trackId: item.id,
                                                    isUpvote: !hasVoted,
                                                  ),
                                                );
                                              },
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 4,
                                                    ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      hasVoted
                                                          ? Icons.thumb_up
                                                          : Icons
                                                                .thumb_up_alt_outlined,
                                                      size: 14,
                                                      color: hasVoted
                                                          ? theme
                                                                .colorScheme
                                                                .primary
                                                          : theme
                                                                .colorScheme
                                                                .outline,
                                                    ),
                                                    if (sessionItem.voteCount >
                                                        0) ...[
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        '${sessionItem.voteCount}',
                                                        style: TextStyle(
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: hasVoted
                                                              ? theme
                                                                    .colorScheme
                                                                    .primary
                                                              : theme
                                                                    .colorScheme
                                                                    .outline,
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        ReorderableDelayedDragStartListener(
                                          index: index,
                                          child: const Padding(
                                            padding: EdgeInsets.all(8.0),
                                            child: Icon(Icons.drag_handle),
                                          ),
                                        ),
                                      ],
                                    ),
                                    onTap: item.isCorrupted
                                        ? null
                                        : () {
                                            context.read<PlayerBloc>().add(
                                              PlayerPlayTracks(
                                                queue,
                                                startIndex: actualIndex,
                                                updateQueueOrigin: false,
                                              ),
                                            );
                                          },
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        }

        if (isSideSheet) {
          return Scaffold(body: SafeArea(child: buildContent(null)));
        }

        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return buildContent(scrollController);
          },
        );
      },
    );
  }
}

/// Preview of QueueBottomSheet content.
@ComponentPreview(name: 'QueueBottomSheet - Empty Queue')
Widget queueBottomSheetEmptyPreview() {
  return const SizedBox(
    height: 400,
    child: QueueBottomSheet(isSideSheet: true),
  );
}
