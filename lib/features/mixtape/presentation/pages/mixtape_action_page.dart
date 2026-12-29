// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_settings_service.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_bloc.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_event.dart';
import 'package:ember_audio/features/mixtape/presentation/bloc/mixtape_state.dart';
import 'package:ember_audio/features/mixtape/presentation/pages/mixtape_guest_page.dart';
import 'package:ember_audio/features/mixtape/presentation/pages/mixtape_host_page.dart';
import 'package:ember_audio/features/mixtape/presentation/pages/mixtape_join_page.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:ember_audio/features/subscription/presentation/widgets/pro_paywall_sheet.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';

/// Primary launcher screen for the Mixtape collaborative listening experience.
class MixtapeActionPage extends StatefulWidget {
  const MixtapeActionPage({super.key});

  /// Opens the appropriate Mixtape screen based on current session status.
  static Future<void> show(BuildContext context) {
    final state = context.read<MixtapeBloc>().state;
    if (state.isHosting) {
      return MixtapeHostPage.show(context);
    } else if (state.isJoined) {
      return MixtapeGuestPage.show(context);
    }

    return Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const MixtapeActionPage()));
  }

  @override
  State<MixtapeActionPage> createState() => _MixtapeActionPageState();
}

class _MixtapeActionPageState extends State<MixtapeActionPage> {
  late final TextEditingController _nicknameController;
  bool _isCloud = true;
  String? _customRelayHost;
  final GlobalKey _hostCardKey = GlobalKey();
  final GlobalKey _joinCardKey = GlobalKey();

  bool get _isSelfHosted =>
      _customRelayHost != null &&
      _customRelayHost!.trim().isNotEmpty &&
      _customRelayHost!.trim() != 'api.emberaud.io';

  @override
  void initState() {
    super.initState();
    final initial = MixtapeSettingsService.shared.settings;
    _nicknameController = TextEditingController(
      text: initial.defaultHostNickname,
    );
    _isCloud = initial.defaultIsCloud;
    _customRelayHost = initial.customRelayHost;
    MixtapeSettingsService.shared.ensureInitialized().then((_) {
      if (!mounted) return;
      final loaded = MixtapeSettingsService.shared.settings;
      setState(() {
        if (_nicknameController.text == initial.defaultHostNickname) {
          _nicknameController.text = loaded.defaultHostNickname;
        }
        _isCloud = loaded.defaultIsCloud;
        _customRelayHost = loaded.customRelayHost;
      });
    });
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  /// Prompts the host to choose between starting a new queue or keeping the
  /// current upcoming tracks when the player already has upcoming items queued.
  ///
  /// Returns `true` to start a new queue, `false` to keep the current queue,
  /// or `null` if the user cancelled.
  Future<bool?> _confirmQueueMode(BuildContext context) async {
    PlayerBloc? playerBloc;
    try {
      playerBloc = context.read<PlayerBloc>();
    } catch (_) {
      return false;
    }

    final playerState = playerBloc.state;
    final queue = playerState.queue;
    final currentTrack = playerState.currentTrack;
    final int upcomingCount;
    if (currentTrack != null) {
      final currentIndex = queue.indexWhere((t) => t.id == currentTrack.id);
      upcomingCount = currentIndex >= 0
          ? (queue.length - currentIndex - 1)
          : queue.length;
    } else {
      upcomingCount = queue.length;
    }

    if (upcomingCount <= 0) {
      return false;
    }

    final behavior = MixtapeSettingsService.shared.settings.queueStartBehavior;
    if (behavior == MixtapeQueueStartBehavior.startNew) {
      return true;
    }
    if (behavior == MixtapeQueueStartBehavior.useCurrent) {
      return false;
    }

    final l10n = AppLocalizations.of(context);
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.mixtapeQueueDialogTitle),
        content: Text(l10n.mixtapeQueueDialogMessage(upcomingCount)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.startNewQueue),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.useCurrentQueue),
          ),
        ],
      ),
    );
  }

  Future<void> _showCustomRelayDialog() async {
    final controller = TextEditingController(text: _customRelayHost ?? '');
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.cloudRelayServer),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.cloudRelayServerNotice,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: l10n.customServerDomain,
                hintText: l10n.customServerDomainHint,
                prefixIcon: const Icon(Icons.dns_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await MixtapeSettingsService.shared.setCustomRelayHost(null);
              if (mounted) {
                setState(() => _customRelayHost = null);
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(l10n.resetToDefault),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              await MixtapeSettingsService.shared.setCustomRelayHost(
                controller.text,
              );
              if (mounted) {
                setState(
                  () => _customRelayHost =
                      MixtapeSettingsService.shared.settings.customRelayHost,
                );
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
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

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.mixtape,
      showcaseKeys: [_hostCardKey, _joinCardKey],
      builder: (showcaseContext) => BlocConsumer<MixtapeBloc, MixtapeState>(
        listenWhen: (prev, curr) =>
            (!prev.isHosting && curr.isHosting) ||
            (prev.errorMessage != curr.errorMessage &&
                curr.errorMessage != null),
        listener: (context, state) {
          if (state.isHosting && (ModalRoute.of(context)?.isCurrent ?? false)) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const MixtapeHostPage()),
            );
          } else if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: theme.colorScheme.error,
              ),
            );
            context.read<MixtapeBloc>().add(const MixtapeClearError());
          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.mixtapeSessions),
              leading: const BackButton(),
            ),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: [
                  // Header Hero
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ExcludeSemantics(
                          child: Lottie.asset(
                            AppAssets.nowPlaying,
                            animate: !MediaQuery.disableAnimationsOf(context),
                            width: 32,
                            height: 32,
                            delegates: LottieDelegates(
                              values: [
                                ValueDelegate.color(const [
                                  '**',
                                ], value: theme.colorScheme.onPrimaryContainer),
                                ValueDelegate.strokeColor(const [
                                  '**',
                                ], value: theme.colorScheme.onPrimaryContainer),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.collaborativeListening,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.collaborativeListeningSubtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Option 1: Start a Mixtape (Host)
                  AppShowcase(
                    showcaseKey: _hostCardKey,
                    title: l10n.startMixtape,
                    description: l10n.showcaseMixtapeHostDesc,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withValues(
                                    alpha: 0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.podcasts,
                                  color: theme.colorScheme.primary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.startMixtape,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Text(
                                      l10n.startMixtapeSubtitle,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          TextField(
                            controller: _nicknameController,
                            decoration: InputDecoration(
                              labelText: l10n.hostDisplayName,
                              hintText: l10n.hostDisplayNameHint,
                              prefixIcon: const Icon(Icons.badge_outlined),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<bool>(
                              style: const ButtonStyle(
                                visualDensity: VisualDensity.compact,
                                padding: WidgetStatePropertyAll(
                                  EdgeInsets.symmetric(horizontal: 6),
                                ),
                              ),
                              segments: [
                                ButtonSegment<bool>(
                                  value: true,
                                  icon: const Icon(Icons.cloud_outlined),
                                  label: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(l10n.cloud),
                                        const SizedBox(width: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 5,
                                            vertical: 1.5,
                                          ),
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: _isSelfHosted
                                                  ? const [
                                                      Color(0xFF00B4D8),
                                                      Color(0xFF0077B6),
                                                    ]
                                                  : const [
                                                      Color(0xFFFF5722),
                                                      Color(0xFFFF9800),
                                                    ],
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              5,
                                            ),
                                          ),
                                          child: Text(
                                            _isSelfHosted
                                                ? l10n.selfHostedBadge
                                                : l10n.emberPro,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 8.5,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                ButtonSegment<bool>(
                                  value: false,
                                  icon: const Icon(Icons.wifi),
                                  label: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(l10n.localWiFi),
                                  ),
                                ),
                              ],
                              selected: {_isCloud},
                              onSelectionChanged: (newSelection) {
                                setState(() {
                                  _isCloud = newSelection.first;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isCloud
                                ? (_isSelfHosted
                                      ? l10n.mixtapeConnectedSelfHostedRelay(
                                          _customRelayHost ?? '',
                                        )
                                      : l10n.mixtapeCloudGuestsInfo)
                                : l10n.mixtapeLocalWifiGuestsInfo,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          if (_isCloud) ...[
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: _showCustomRelayDialog,
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                  horizontal: 4,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _isSelfHosted
                                          ? Icons.dns_outlined
                                          : Icons.cloud_done_outlined,
                                      size: 14,
                                      color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        _isSelfHosted
                                            ? l10n.mixtapeCustomRelayStatus(
                                                _customRelayHost ?? '',
                                              )
                                            : l10n.mixtapeOfficialRelayStatus,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: theme.colorScheme.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.edit_outlined,
                                      size: 12,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: state.isConnecting
                                  ? null
                                  : () async {
                                      // Official cloud requires Ember Pro; Self-hosted is free!
                                      if (_isCloud && !_isSelfHosted) {
                                        final subStatus = context
                                            .read<SubscriptionBloc>()
                                            .state
                                            .status;
                                        final hasValidPro =
                                            subStatus.hasActiveEntitlement &&
                                            subStatus.purchaseToken?.trim() !=
                                                'pro_subscriber';
                                        if (!hasValidPro) {
                                          final upgraded =
                                              await ProPaywallSheet.show(
                                                context,
                                              );
                                          if (!upgraded) return;
                                        }
                                      }

                                      if (!context.mounted) return;

                                      final startNewQueue =
                                          await _confirmQueueMode(context);
                                      if (startNewQueue == null ||
                                          !context.mounted) {
                                        return;
                                      }

                                      final name =
                                          _nicknameController.text
                                              .trim()
                                              .isEmpty
                                          ? l10n.hostBadge
                                          : _nicknameController.text.trim();
                                      final savedPort = MixtapeSettingsService
                                          .shared
                                          .settings
                                          .localServerPort;
                                      context.read<MixtapeBloc>().add(
                                        MixtapeHostRequested(
                                          nickname: name,
                                          port: savedPort,
                                          isCloud: _isCloud,
                                          customRelayHost: _isSelfHosted
                                              ? _customRelayHost
                                              : null,
                                          startNewQueue: startNewQueue,
                                        ),
                                      );
                                    },
                              child: state.isConnecting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      l10n.startMixtapeButton,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Option 2: Join a Mixtape (Guest)
                  AppShowcase(
                    showcaseKey: _joinCardKey,
                    title: l10n.joinMixtape,
                    description: l10n.showcaseMixtapeJoinDesc,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.3,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.secondaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.group_add_outlined,
                                  color: theme.colorScheme.onSecondaryContainer,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.joinMixtape,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Text(
                                      l10n.joinMixtapeSubtitle,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.wifi_tethering),
                              label: Text(
                                l10n.findAndJoinSessions,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onPressed: () => MixtapeJoinPage.show(context),
                            ),
                          ),
                        ],
                      ),
                    ),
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
