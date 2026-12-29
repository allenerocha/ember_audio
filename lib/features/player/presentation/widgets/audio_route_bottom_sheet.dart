// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/features/player/data/audio_routing_service.dart';
import 'package:ember_audio/features/player/domain/entities/audio_route_info.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Modal bottom sheet displaying active audio output route and options to switch devices.
class AudioRouteBottomSheet extends StatelessWidget {
  /// Creates the audio route bottom sheet.
  const AudioRouteBottomSheet({super.key});

  /// Displays the audio route sheet.
  static Future<void> show(BuildContext context) {
    final playerBloc = context.read<PlayerBloc>();
    if (getIt.isRegistered<AudioRoutingService>()) {
      unawaited(getIt<AudioRoutingService>().refreshRoute());
    }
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
          child: const AudioRouteBottomSheet(),
        );
      },
    );
  }

  IconData _getRouteIcon(AudioRouteInfo route) {
    switch (route.type) {
      case AudioRouteType.airPlay:
        return Icons.airplay;
      case AudioRouteType.carPlay:
        return Icons.directions_car_rounded;
      case AudioRouteType.bluetooth:
        final name = route.name.toLowerCase();
        if (name.contains('airpod') ||
            name.contains('headphone') ||
            name.contains('buds')) {
          return Icons.headphones;
        }
        return Icons.bluetooth_audio;
      case AudioRouteType.cast:
        return Icons.cast_connected;
      case AudioRouteType.wired:
        return Icons.headphones;
      case AudioRouteType.speaker:
      default:
        return Icons.volume_up;
    }
  }

  String _getLocalizedRouteName(
    BuildContext context,
    AudioRouteInfo route,
    AppLocalizations l10n,
  ) {
    if (route.name.isNotEmpty &&
        route.name != 'Speaker' &&
        route.name != 'iPhone Speaker' &&
        route.name != 'Headphones' &&
        route.name != 'AirPlay' &&
        route.name != 'Bluetooth' &&
        route.name != 'Audio Output') {
      return route.name;
    }

    switch (route.type) {
      case AudioRouteType.airPlay:
        return l10n.airPlay;
      case AudioRouteType.bluetooth:
        return l10n.bluetooth;
      case AudioRouteType.carPlay:
        return route.name.isNotEmpty ? route.name : 'CarPlay';
      case AudioRouteType.cast:
        return l10n.castAudio;
      case AudioRouteType.wired:
        return l10n.headphones;
      case AudioRouteType.speaker:
      default:
        return l10n.speaker;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<PlayerBloc, PlayerViewState>(
      builder: (context, state) {
        final currentRoute = state.audioRoute;
        final routeName = _getLocalizedRouteName(context, currentRoute, l10n);
        final routeIcon = _getRouteIcon(currentRoute);

        final bool isApple = !kIsWeb && (Platform.isIOS || Platform.isMacOS);

        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 16,
            bottom: MediaQuery.paddingOf(context).bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(Icons.cast, color: theme.colorScheme.primary, size: 26),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.audioOutput,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(
                          alpha: 0.15,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        routeIcon,
                        color: theme.colorScheme.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.connectedTo(routeName),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            currentRoute.isWireless
                                ? l10n.wirelessAudio
                                : l10n.standardAudioOutput,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (currentRoute.isWireless)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          l10n.activeRoute,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('audio_routing_switch_device_button'),
                icon: Icon(isApple ? Icons.airplay : Icons.devices),
                label: Text(
                  isApple ? l10n.airPlayOrBluetooth : l10n.switchAudioDevice,
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  Navigator.of(context).pop();
                  final service = getIt<AudioRoutingService>();
                  await service.showRoutePicker();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
