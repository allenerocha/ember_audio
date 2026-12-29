// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/player/domain/entities/sleep_timer.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Modal bottom sheet allowing users to set, extend, or cancel a playback sleep timer.
class SleepTimerBottomSheet extends StatefulWidget {
  /// Creates the sleep timer bottom sheet.
  const SleepTimerBottomSheet({super.key});

  /// Displays the sleep timer bottom sheet modal.
  static Future<void> show(BuildContext context) {
    final playerBloc = context.read<PlayerBloc>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return BlocProvider.value(
          value: playerBloc,
          child: const SleepTimerBottomSheet(),
        );
      },
    );
  }

  @override
  State<SleepTimerBottomSheet> createState() => _SleepTimerBottomSheetState();
}

class _SleepTimerBottomSheetState extends State<SleepTimerBottomSheet> {
  bool _fadeOut = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<PlayerBloc, PlayerViewState>(
      builder: (context, state) {
        final timerState = state.sleepTimer;
        final currentTrack = state.currentTrack;
        final isPodcast = currentTrack?.isPodcast ?? false;
        final endOfLabel = isPodcast
            ? l10n.sleepTimerEndOfEpisode
            : l10n.sleepTimerEndOfTrack;

        return SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.3,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                ).scaled(context),
                child: Row(
                  children: [
                    Icon(
                      timerState.isActive
                          ? Icons.bedtime
                          : Icons.bedtime_outlined,
                      color: timerState.isActive
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.sleepTimer,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Active Timer Status Card
              if (timerState.isActive) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ).scaled(context),
                  child: Container(
                    padding: const EdgeInsets.all(16).scaled(context),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer.withValues(
                        alpha: 0.5,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: theme.colorScheme.primary.withValues(
                          alpha: 0.25,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.hourglass_top,
                              color: theme.colorScheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                timerState.mode == SleepTimerMode.endOfTrack
                                    ? endOfLabel
                                    : l10n.sleepTimerActive(
                                        timerState.formattedRemaining,
                                      ),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (timerState.mode == SleepTimerMode.duration) ...[
                              OutlinedButton.icon(
                                icon: const Icon(Icons.add, size: 16),
                                label: Text(l10n.sleepTimerAdd5Min),
                                onPressed: () {
                                  context.read<PlayerBloc>().add(
                                    const PlayerSleepTimerExtended(
                                      Duration(minutes: 5),
                                    ),
                                  );
                                },
                              ),
                              OutlinedButton.icon(
                                icon: const Icon(Icons.add, size: 16),
                                label: Text(l10n.sleepTimerAdd15Min),
                                onPressed: () {
                                  context.read<PlayerBloc>().add(
                                    const PlayerSleepTimerExtended(
                                      Duration(minutes: 15),
                                    ),
                                  );
                                },
                              ),
                            ],
                            FilledButton.tonal(
                              style: FilledButton.styleFrom(
                                foregroundColor: theme.colorScheme.error,
                                backgroundColor: theme
                                    .colorScheme
                                    .errorContainer
                                    .withValues(alpha: 0.5),
                              ),
                              onPressed: () {
                                context.read<PlayerBloc>().add(
                                  const PlayerSleepTimerCancelled(),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.sleepTimerCancelled),
                                  ),
                                );
                              },
                              child: Text(l10n.sleepTimerTurnOff),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],

              // Duration Presets
              _buildPresetTile(
                context,
                title: l10n.sleepTimerMinutes(15),
                duration: const Duration(minutes: 15),
              ),
              _buildPresetTile(
                context,
                title: l10n.sleepTimerMinutes(30),
                duration: const Duration(minutes: 30),
              ),
              _buildPresetTile(
                context,
                title: l10n.sleepTimerMinutes(45),
                duration: const Duration(minutes: 45),
              ),
              _buildPresetTile(
                context,
                title: l10n.sleepTimerMinutes(60),
                duration: const Duration(minutes: 60),
              ),
              ListTile(
                leading: const Icon(Icons.skip_next),
                title: Text(endOfLabel),
                onTap: () {
                  context.read<PlayerBloc>().add(
                    PlayerSleepTimerEndOfTrackStarted(fadeOut: _fadeOut),
                  );
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.sleepTimerSetFor(endOfLabel))),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.more_time),
                title: Text(l10n.sleepTimerCustom),
                onTap: () => _showCustomDurationDialog(context, l10n),
              ),

              const Divider(height: 24),

              // Fade Out Switch
              SwitchListTile(
                value: _fadeOut,
                title: Text(l10n.sleepTimerFadeOut),
                subtitle: Text(
                  l10n.sleepTimerFadeOutDesc,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                onChanged: (val) {
                  setState(() => _fadeOut = val);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPresetTile(
    BuildContext context, {
    required String title,
    required Duration duration,
  }) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      leading: const Icon(Icons.timer_outlined),
      title: Text(title),
      onTap: () {
        context.read<PlayerBloc>().add(
          PlayerSleepTimerStarted(duration: duration, fadeOut: _fadeOut),
        );
        Navigator.of(context).pop();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.sleepTimerSetFor(title))));
      },
    );
  }

  Future<void> _showCustomDurationDialog(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final playerBloc = context.read<PlayerBloc>();
    int customMinutes = 20;

    final selectedMinutes = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(l10n.sleepTimerCustom),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.sleepTimerMinutes(customMinutes),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Slider(
                    value: customMinutes.toDouble(),
                    min: 5,
                    max: 180,
                    divisions: 35,
                    label: '$customMinutes m',
                    onChanged: (val) {
                      setDialogState(() => customMinutes = val.round());
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(
                    MaterialLocalizations.of(context).cancelButtonLabel,
                  ),
                ),
                FilledButton(
                  onPressed: () =>
                      Navigator.of(dialogContext).pop(customMinutes),
                  child: Text(MaterialLocalizations.of(context).okButtonLabel),
                ),
              ],
            );
          },
        );
      },
    );

    if (selectedMinutes != null && context.mounted) {
      playerBloc.add(
        PlayerSleepTimerStarted(
          duration: Duration(minutes: selectedMinutes),
          fadeOut: _fadeOut,
        ),
      );
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.sleepTimerSetFor(l10n.sleepTimerMinutes(selectedMinutes)),
          ),
        ),
      );
    }
  }
}
