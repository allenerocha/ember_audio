// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/presentation/widgets/media_tile_card.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_keep_alive_service.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_participant.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_queue_item.dart';
import 'package:ember_audio/features/mixtape/domain/entities/mixtape_session.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Screen for the host to manage a live Mixtape session.
class MixtapeHostPage extends StatefulWidget {
  const MixtapeHostPage({super.key});

  /// Displays the host screen.
  static Future<void> show(BuildContext context) {
    return Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const MixtapeHostPage()));
  }

  @override
  State<MixtapeHostPage> createState() => _MixtapeHostPageState();
}

class _MixtapeHostPageState extends State<MixtapeHostPage> {
  static const int _maxUnboundedQueueItems = 6;
  static const double _maxQueueContainerHeight = 320;

  final ScrollController _queueScrollController = ScrollController();
  bool _isExiting = false;
  late bool _keepScreenOn;

  @override
  void initState() {
    super.initState();
    _keepScreenOn = MixtapeKeepAliveService.shared.keepScreenOnDefault;
    unawaited(MixtapeKeepAliveService.shared.setKeepScreenOn(_keepScreenOn));
  }

  @override
  void dispose() {
    unawaited(MixtapeKeepAliveService.shared.setKeepScreenOn(false));
    _queueScrollController.dispose();
    super.dispose();
  }

  void _onEndSession() {
    if (_isExiting) return;
    _isExiting = true;
    unawaited(MixtapeKeepAliveService.shared.setKeepScreenOn(false));
    context.read<MixtapeBloc>().add(const MixtapeStopHostRequested());
    if (mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _showManageGuestDialog(
    BuildContext context,
    MixtapeParticipant participant,
  ) async {
    final controller = TextEditingController(text: participant.nickname);
    bool isLocked = participant.isNameLocked;
    final bloc = context.read<MixtapeBloc>();
    final l10n = AppLocalizations.of(context);

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.manageGuest),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.guestNickname,
                  hintText: l10n.enterNewNickname,
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.lockName),
                subtitle: Text(l10n.preventGuestRenaming),
                value: isLocked,
                onChanged: (val) {
                  setDialogState(() {
                    isLocked = val;
                  });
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
                if (trimmed.isNotEmpty && trimmed != participant.nickname) {
                  bloc.add(
                    MixtapeParticipantRenameRequested(
                      participantId: participant.id,
                      newNickname: trimmed,
                    ),
                  );
                }
                if (isLocked != participant.isNameLocked) {
                  bloc.add(
                    MixtapeParticipantNameLockToggled(
                      participantId: participant.id,
                      isLocked: isLocked,
                    ),
                  );
                }
                Navigator.of(ctx).pop();
              },
              child: Text(l10n.save),
            ),
          ],
        ),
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
        listenWhen: (prev, curr) => prev.isHosting && !curr.isHosting,
        listener: (context, state) {
          if (!state.isHosting && !_isExiting) {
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
          if (session == null || !session.isHost) {
            return Scaffold(
              appBar: AppBar(
                title: Text(l10n.mixtapeHost),
                leading: const BackButton(),
              ),
              body: Center(child: Text(l10n.noActiveHostSession)),
            );
          }

          final permissions = session.permissions;
          final browserUrl = session.isCloud
              ? session.joinUri
              : 'http://${session.hostIp}:${session.port}?pin=${session.roomPin}';

          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.mixtapeHost),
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
                          l10n.cloudHostingBadge,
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
                          l10n.hostingBadge,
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
                  // Room PIN / Code Banner
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 18,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          session.isCloud
                              ? l10n.roomCodeHeader
                              : l10n.roomPinHeader,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              session.roomPin,
                              style: theme.textTheme.displaySmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: session.isCloud ? 4.0 : 6.0,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.copy_rounded, size: 20),
                              tooltip: session.isCloud
                                  ? l10n.copyCode
                                  : l10n.copyPin,
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: session.roomPin),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      session.isCloud
                                          ? l10n.roomCodeCopied
                                          : l10n.roomPinCopied,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // QR Code Card
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: QrImageView(
                        data: session.joinUri,
                        version: QrVersions.auto,
                        size: 190,
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      session.isCloud
                          ? l10n.scanToJoinCloud
                          : l10n.scanToJoinLocal,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Web Companion / Join URL card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHigh.withValues(
                        alpha: 0.5,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          session.isCloud ? Icons.link : Icons.language,
                          size: 22,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.isCloud
                                    ? l10n.directJoinLink
                                    : l10n.webCompanion,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                browserUrl,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          tooltip: l10n.copyLink,
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: browserUrl));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.joinLinkCopied)),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  if (!session.isCloud && !session.isPlaying) ...[
                    const SizedBox(height: 12),
                    Container(
                      key: const Key('mixtape_local_idle_hint'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHigh
                            .withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.45,
                          ),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.mixtapeLocalIdleKeepOpenHint,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Now Playing Card (if active)
                  if (session.currentTrack != null) ...[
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
                          Text(
                            l10n.nowPlaying,
                            style: theme.textTheme.labelSmall?.copyWith(
                              letterSpacing: 1.2,
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.bold,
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
                                    artworkPath: session.currentTrack != null
                                        ? MixtapeQueueItem.resolveSafeArtworkUrl(
                                            trackId:
                                                session.currentTrack!.trackId,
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
                                      session.currentTrack?.title ??
                                          l10n.unknownTitle,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      session.currentTrack?.artist ??
                                          l10n.unknownArtist,
                                      style: TextStyle(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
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
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Mixtape Queue Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.queue,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: theme.colorScheme.onSurfaceVariant,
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
                    Container(
                      key: const Key('host_queue_container'),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: session.queue.length > _maxUnboundedQueueItems
                            ? SizedBox(
                                height: _maxQueueContainerHeight,
                                child: Scrollbar(
                                  controller: _queueScrollController,
                                  thumbVisibility: true,
                                  child: ListView.builder(
                                    controller: _queueScrollController,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    itemCount: session.queue.length,
                                    itemBuilder: (context, index) =>
                                        _buildQueueTile(
                                          context,
                                          session,
                                          session.queue[index],
                                          l10n,
                                        ),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                itemCount: session.queue.length,
                                itemBuilder: (context, index) =>
                                    _buildQueueTile(
                                      context,
                                      session,
                                      session.queue[index],
                                      l10n,
                                    ),
                              ),
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Permissions Settings Section
                  Text(
                    l10n.sessionPermissions,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),

                  SwitchListTile(
                    title: Text(l10n.guestPlaybackControls),
                    subtitle: Text(l10n.allowGuestsToControlPlayback),
                    value: permissions.guestsCanControlPlayback,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (val) {
                      context.read<MixtapeBloc>().add(
                        MixtapePermissionsChanged(
                          permissions.copyWith(guestsCanControlPlayback: val),
                        ),
                      );
                    },
                  ),
                  SwitchListTile(
                    title: Text(l10n.queueReordering),
                    subtitle: Text(l10n.allowGuestsToReorderQueue),
                    value: permissions.guestsCanReorderQueue,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (val) {
                      context.read<MixtapeBloc>().add(
                        MixtapePermissionsChanged(
                          permissions.copyWith(guestsCanReorderQueue: val),
                        ),
                      );
                    },
                  ),
                  SwitchListTile(
                    title: Text(l10n.guestTrackSubmissions),
                    subtitle: Text(l10n.allowGuestsToSubmitTracks),
                    value: permissions.allowGuestSubmissions,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (val) {
                      context.read<MixtapeBloc>().add(
                        MixtapePermissionsChanged(
                          permissions.copyWith(allowGuestSubmissions: val),
                        ),
                      );
                    },
                  ),
                  SwitchListTile(
                    key: const Key('host_guest_track_removal_switch'),
                    title: Text(l10n.guestTrackRemoval),
                    subtitle: Text(l10n.allowGuestsToRemoveTracks),
                    value: permissions.guestsCanRemoveTracks,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (val) {
                      context.read<MixtapeBloc>().add(
                        MixtapePermissionsChanged(
                          permissions.copyWith(guestsCanRemoveTracks: val),
                        ),
                      );
                    },
                  ),
                  SwitchListTile(
                    key: const Key('host_keep_screen_on_switch'),
                    title: Text(l10n.keepScreenOn),
                    subtitle: Text(l10n.keepScreenOnWhileHostingSubtitle),
                    value: _keepScreenOn,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (val) {
                      setState(() {
                        _keepScreenOn = val;
                      });
                      unawaited(
                        MixtapeKeepAliveService.shared.setKeepScreenOn(val),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Connected Participants
                  Row(
                    children: [
                      Text(
                        l10n.participantsHeaderCount(
                          session.participants.length,
                        ),
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  ...session.participants.map((participant) {
                    final isLocalHost = participant.isHost;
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
                          if (participant.isNameLocked) ...[
                            const SizedBox(width: 6),
                            Tooltip(
                              message: l10n.nameLocked,
                              child: Icon(
                                Icons.lock,
                                size: 14,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ],
                      ),
                      trailing: isLocalHost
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
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    participant.isNameLocked
                                        ? Icons.lock
                                        : Icons.lock_open_outlined,
                                    size: 20,
                                    color: participant.isNameLocked
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                  tooltip: participant.isNameLocked
                                      ? l10n.unlockGuestName
                                      : l10n.lockGuestName,
                                  onPressed: () {
                                    context.read<MixtapeBloc>().add(
                                      MixtapeParticipantNameLockToggled(
                                        participantId: participant.id,
                                        isLocked: !participant.isNameLocked,
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 20,
                                  ),
                                  tooltip: l10n.renameGuest,
                                  onPressed: () => _showManageGuestDialog(
                                    context,
                                    participant,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                    color: Colors.redAccent,
                                    size: 20,
                                  ),
                                  tooltip: l10n.removeParticipant,
                                  onPressed: () {
                                    context.read<MixtapeBloc>().add(
                                      MixtapeParticipantKicked(participant.id),
                                    );
                                  },
                                ),
                              ],
                            ),
                      onTap: isLocalHost
                          ? null
                          : () => _showManageGuestDialog(context, participant),
                    );
                  }),

                  const SizedBox(height: 32),

                  // End Session Button
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colorScheme.errorContainer,
                      foregroundColor: theme.colorScheme.onErrorContainer,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: Text(
                      l10n.endMixtapeSession,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: _onEndSession,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQueueTile(
    BuildContext context,
    MixtapeSession session,
    MixtapeQueueItem item,
    AppLocalizations l10n,
  ) {
    final itemArt = MixtapeQueueItem.resolveSafeArtworkUrl(
      trackId: item.trackId,
      hostIp: session.hostIp,
      port: session.port,
      roomPin: session.roomPin,
      isCloud: session.isCloud,
    );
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
              item.artist.isEmpty ? l10n.unknownArtist : item.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: Color(item.queuedBy.avatarColor).withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              l10n.addedByParticipant(item.queuedBy.nickname),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(item.queuedBy.avatarColor),
              ),
            ),
          ),
        ],
      ),
      trailing: IconButton(
        key: Key('remove_mixtape_track_${item.trackId}'),
        icon: const Icon(Icons.remove_circle_outline, size: 20),
        color: Colors.redAccent,
        tooltip: l10n.remove,
        onPressed: () {
          context.read<MixtapeBloc>().add(
            MixtapeTrackRemoveRequested(item.trackId),
          );
        },
      ),
    );
  }
}
