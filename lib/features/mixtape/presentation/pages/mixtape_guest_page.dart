// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_queue_item.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/mixtape/presentation/pages/mixtape_catalog_search_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Screen for guests to view session info, search music, and leave.
class MixtapeGuestPage extends StatefulWidget {
  const MixtapeGuestPage({super.key});

  /// Displays the guest screen.
  static Future<void> show(BuildContext context) {
    return Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const MixtapeGuestPage()));
  }

  @override
  State<MixtapeGuestPage> createState() => _MixtapeGuestPageState();
}

class _MixtapeGuestPageState extends State<MixtapeGuestPage> {
  bool _isExiting = false;

  void _onLeaveSession() {
    if (_isExiting) return;
    _isExiting = true;
    context.read<MixtapeBloc>().add(const MixtapeLeaveRequested());
    if (mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _showRenameSelfDialog(
    BuildContext context,
    MixtapeParticipant me,
  ) async {
    final controller = TextEditingController(text: me.nickname);
    final bloc = context.read<MixtapeBloc>();
    final l10n = AppLocalizations.of(context);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.changeYourNickname),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.nickname,
                hintText: l10n.enterYourNickname,
                prefixIcon: const Icon(Icons.person_outline),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onSubmitted: (val) {
                final trimmed = val.trim();
                if (trimmed.isNotEmpty && trimmed != me.nickname) {
                  bloc.add(
                    MixtapeParticipantRenameRequested(
                      participantId: me.id,
                      newNickname: trimmed,
                    ),
                  );
                }
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              final trimmed = controller.text.trim();
              if (trimmed.isNotEmpty && trimmed != me.nickname) {
                bloc.add(
                  MixtapeParticipantRenameRequested(
                    participantId: me.id,
                    newNickname: trimmed,
                  ),
                );
              }
              Navigator.of(ctx).pop();
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          _isExiting = true;
        }
      },
      child: BlocConsumer<MixtapeBloc, MixtapeState>(
        listenWhen: (prev, curr) => prev.isJoined && !curr.isJoined,
        listener: (context, state) {
          if (!state.isJoined && !_isExiting) {
            _isExiting = true;
            final route = ModalRoute.of(context);
            if (mounted &&
                route != null &&
                route.isCurrent &&
                Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          }
        },
        builder: (context, state) {
          final session = state.session;
          if (session == null || session.isHost) {
            return Scaffold(
              appBar: AppBar(
                title: Text(l10n.mixtapeSession),
                leading: const BackButton(),
              ),
              body: Center(child: Text(l10n.notConnectedToMixtape)),
            );
          }

          final currentTrack = session.currentTrack;
          final permissions = session.permissions;

          return Scaffold(
            appBar: AppBar(
              title: Text(
                l10n.hostMixtapeTitle(session.hostParticipant.nickname),
              ),
              leading: const BackButton(),
              actions: [
                Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (session.isCloud) ...[
                        Icon(
                          Icons.cloud_done_rounded,
                          size: 14,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'CLOUD',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ] else ...[
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'CONNECTED',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: [
                  // Big Action Button: Search & Add Tracks
                  if (permissions.allowGuestSubmissions) ...[
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.search),
                      label: Text(
                        l10n.searchHostLibraryAndAdd,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      onPressed: () => MixtapeCatalogSearchPage.show(context),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Now Playing Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant.withValues(
                          alpha: 0.4,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.nowPlayingOnHost,
                            style: theme.textTheme.labelSmall?.copyWith(
                              letterSpacing: 1.2,
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(
                                width: 52,
                                height: 52,
                                child: TrackCoverArt(
                                  artworkPath: currentTrack != null
                                      ? MixtapeQueueItem.resolveSafeArtworkUrl(
                                          trackId: currentTrack.trackId,
                                          hostIp: session.hostIp,
                                          port: session.port,
                                          roomPin: session.roomPin,
                                          isCloud: session.isCloud,
                                        )
                                      : null,
                                  fallbackIcon: Icons.music_note,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    currentTrack?.title ?? l10n.noTrackPlaying,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    currentTrack?.artist ??
                                        l10n.waitingForHostMusic,
                                    style: TextStyle(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontSize: 13,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (permissions.guestsCanControlPlayback) ...[
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                tooltip: l10n.skipPrevious,
                                icon: const Icon(Icons.skip_previous),
                                onPressed: () {
                                  context.read<MixtapeBloc>().add(
                                    const MixtapeTransportCommandRequested(
                                      command: 'previous',
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 8),
                              IconButton.filled(
                                tooltip: session.isPlaying
                                    ? l10n.pause
                                    : l10n.play,
                                icon: Icon(
                                  session.isPlaying
                                      ? Icons.pause
                                      : Icons.play_arrow,
                                ),
                                onPressed: () {
                                  context.read<MixtapeBloc>().add(
                                    const MixtapeTransportCommandRequested(
                                      command: 'toggle',
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                tooltip: l10n.skipNext,
                                icon: const Icon(Icons.skip_next),
                                onPressed: () {
                                  context.read<MixtapeBloc>().add(
                                    const MixtapeTransportCommandRequested(
                                      command: 'next',
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Mixtape Queue Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.queue,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Text(
                        '${session.queue.length} ${l10n.tracks}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (session.queue.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(
                          l10n.queueIsEmpty,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  else
                    ...session.queue.map((item) {
                      final itemArt = MixtapeQueueItem.resolveSafeArtworkUrl(
                        trackId: item.trackId,
                        hostIp: session.hostIp,
                        port: session.port,
                        roomPin: session.roomPin,
                        isCloud: session.isCloud,
                      );
                      final isMyItem =
                          state.localParticipant != null &&
                          item.queuedBy.id == state.localParticipant!.id;
                      final canRemove =
                          permissions.guestsCanRemoveTracks || isMyItem;

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: TrackCoverArt(
                              artworkPath: itemArt,
                              fallbackIcon: Icons.music_note,
                            ),
                          ),
                        ),
                        title: Text(
                          item.title.isEmpty ? l10n.unknownTitle : item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Row(
                          children: [
                            Flexible(
                              child: Text(
                                item.artist.isEmpty
                                    ? l10n.unknownArtist
                                    : item.artist,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: Color(
                                  item.queuedBy.avatarColor,
                                ).withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                isMyItem
                                    ? l10n.youBadge
                                    : l10n.addedByParticipant(
                                        item.queuedBy.nickname,
                                      ),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(item.queuedBy.avatarColor),
                                ),
                              ),
                            ),
                          ],
                        ),
                        trailing: canRemove
                            ? IconButton(
                                icon: const Icon(
                                  Icons.remove_circle_outline,
                                  size: 20,
                                ),
                                color: Colors.redAccent,
                                tooltip: l10n.remove,
                                onPressed: () {
                                  context.read<MixtapeBloc>().add(
                                    MixtapeTrackRemoveRequested(item.trackId),
                                  );
                                },
                              )
                            : null,
                      );
                    }),
                  const SizedBox(height: 24),

                  // Local Guest Profile Card
                  if (state.localParticipant != null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: Color(
                              state.localParticipant!.avatarColor,
                            ),
                            child: Text(
                              state.localParticipant!.nickname.isNotEmpty
                                  ? state.localParticipant!.nickname[0]
                                        .toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    l10n.yourIdentity,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        state.localParticipant!.nickname,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (state
                                        .localParticipant!
                                        .isNameLocked) ...[
                                      const SizedBox(width: 6),
                                      Tooltip(
                                        message: l10n.nameLockedByHost,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: theme
                                                .colorScheme
                                                .surfaceContainerHighest,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            border: Border.all(
                                              color: theme
                                                  .colorScheme
                                                  .outlineVariant,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.lock,
                                                size: 11,
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                l10n.locked,
                                                style: theme
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: theme
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                      fontSize: 10,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (!state.localParticipant!.isNameLocked)
                            FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              icon: const Icon(Icons.edit_outlined, size: 16),
                              label: Text(l10n.rename),
                              onPressed: () => _showRenameSelfDialog(
                                context,
                                state.localParticipant!,
                              ),
                            )
                          else
                            Text(
                              l10n.lockedByHost,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Participants List
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.participantsHeaderCount(session.participants.length),
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  ...session.participants.map((participant) {
                    final isMe =
                        state.localParticipant != null &&
                        participant.id == state.localParticipant!.id;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: Color(participant.avatarColor),
                        child: Text(
                          participant.nickname.isNotEmpty
                              ? participant.nickname[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              participant.nickname,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isMe) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(
                                  alpha: 0.15,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                l10n.youBadge,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                          if (participant.isNameLocked) ...[
                            const SizedBox(width: 6),
                            Tooltip(
                              message: l10n.nameLockedByHost,
                              child: Icon(
                                Icons.lock,
                                size: 14,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                      trailing: participant.isHost
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                l10n.hostBadge,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          : (isMe && !participant.isNameLocked
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 20,
                                    ),
                                    tooltip: l10n.renameYourself,
                                    onPressed: () => _showRenameSelfDialog(
                                      context,
                                      participant,
                                    ),
                                  )
                                : (participant.isNameLocked
                                      ? const Padding(
                                          padding: EdgeInsets.only(right: 12),
                                          child: Icon(
                                            Icons.lock_outline,
                                            size: 18,
                                            color: Colors.grey,
                                          ),
                                        )
                                      : null)),
                      onTap: isMe && !participant.isNameLocked
                          ? () => _showRenameSelfDialog(context, participant)
                          : null,
                    );
                  }),

                  const SizedBox(height: 32),

                  // Leave Session Button
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      side: BorderSide(color: theme.colorScheme.error),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.logout),
                    label: Text(
                      l10n.leaveMixtape,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: _onLeaveSession,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
