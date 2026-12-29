// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/features/player/data/audio_equalizer_service.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Graphic equalizer and sound profile adjustments page.
class EqualizerPage extends StatefulWidget {
  /// Creates the equalizer page.
  const EqualizerPage({super.key});

  @override
  State<EqualizerPage> createState() => _EqualizerPageState();
}

class _EqualizerPageState extends State<EqualizerPage> {
  final GlobalKey _equalizerEnableKey = GlobalKey();
  final GlobalKey _equalizerPresetsKey = GlobalKey();
  final GlobalKey _equalizerBandsKey = GlobalKey();
  final GlobalKey _equalizerToneKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.equalizer,
      showcaseKeys: [
        _equalizerEnableKey,
        _equalizerPresetsKey,
        _equalizerBandsKey,
        _equalizerToneKey,
      ],
      builder: (showcaseContext) => Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.equalizer,
            softWrap: true,
            overflow: TextOverflow.clip,
          ),
          actions: [
            BlocBuilder<SettingsBloc, SettingsState>(
              builder: (context, state) {
                final enabled = state.settings.equalizerEnabled;
                final textScaler = MediaQuery.textScalerOf(context);
                final isCompactAction =
                    textScaler.scale(1.0) > 1.2 ||
                    l10n.equalizerReset.length > 6;

                if (isCompactAction) {
                  return IconButton(
                    key: const Key('equalizer_reset_button'),
                    tooltip: l10n.equalizerReset,
                    icon: const Icon(Icons.restart_alt),
                    onPressed: enabled
                        ? () {
                            context.read<SettingsBloc>().add(
                              const SettingsEqualizerReset(),
                            );
                          }
                        : null,
                  );
                }

                return TextButton.icon(
                  key: const Key('equalizer_reset_button'),
                  icon: const Icon(Icons.restart_alt, size: 20),
                  label: Text(l10n.equalizerReset),
                  onPressed: enabled
                      ? () {
                          context.read<SettingsBloc>().add(
                            const SettingsEqualizerReset(),
                          );
                        }
                      : null,
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final settings = state.settings;
            final bloc = context.read<SettingsBloc>();
            final enabled = settings.equalizerEnabled;
            final bands = settings.equalizerBands;

            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 8).scaled(context),
              children: [
                // Master Enable Switch
                AppShowcase(
                  showcaseKey: _equalizerEnableKey,
                  title: l10n.equalizerEnable,
                  description: l10n.showcaseEqualizerEnableDesc,
                  child: SwitchListTile(
                    key: const Key('equalizer_enable_switch'),
                    title: Text(
                      l10n.equalizerEnable,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      l10n.equalizerDescription,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    value: enabled,
                    onChanged: (val) {
                      bloc.add(SettingsEqualizerToggled(val));
                    },
                  ),
                ),
                const Divider(height: 24),

                // Presets Header & Action
                AppShowcase(
                  showcaseKey: _equalizerPresetsKey,
                  title: l10n.equalizerPresets,
                  description: l10n.showcaseEqualizerPresetsDesc,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ).scaled(context),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Text(
                              l10n.equalizerPresets,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            OutlinedButton.icon(
                              key: const Key('equalizer_save_preset_button'),
                              icon: const Icon(
                                Icons.bookmark_add_outlined,
                                size: 18,
                              ),
                              label: Text(l10n.equalizerSavePreset),
                              onPressed: enabled
                                  ? () => _showSavePresetDialog(
                                      context,
                                      bloc,
                                      l10n,
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Presets Horizontal Chip List
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ).scaled(context),
                          child: Row(
                            children: [
                              // Built-in presets
                              ...AudioEqualizerService.kBuiltInPresets.keys.map((
                                presetId,
                              ) {
                                final isSelected =
                                    settings.equalizerPreset == presetId;
                                final label =
                                    AudioEqualizerService.getPresetDisplayName(
                                      l10n,
                                      presetId,
                                    );
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: ChoiceChip(
                                    key: Key('equalizer_preset_chip_$presetId'),
                                    label: Text(label),
                                    selected: isSelected,
                                    onSelected: enabled
                                        ? (selected) {
                                            if (selected) {
                                              bloc.add(
                                                SettingsEqualizerPresetSelected(
                                                  presetId,
                                                ),
                                              );
                                            }
                                          }
                                        : null,
                                  ),
                                );
                              }),

                              // Custom user presets
                              ...settings.customEqualizerPresets.keys.map((
                                customName,
                              ) {
                                final isSelected =
                                    settings.equalizerPreset == customName;
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: InputChip(
                                    key: Key(
                                      'equalizer_custom_preset_chip_$customName',
                                    ),
                                    label: Text(customName),
                                    selected: isSelected,
                                    onSelected: enabled
                                        ? (selected) {
                                            if (selected) {
                                              bloc.add(
                                                SettingsEqualizerPresetSelected(
                                                  customName,
                                                ),
                                              );
                                            }
                                          }
                                        : null,
                                    onDeleted: enabled
                                        ? () => _showDeletePresetDialog(
                                            context,
                                            bloc,
                                            customName,
                                            l10n,
                                          )
                                        : null,
                                    deleteIcon: const Icon(
                                      Icons.close,
                                      size: 16,
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 10-Band Graphic Equalizer Faders
                AppShowcase(
                  showcaseKey: _equalizerBandsKey,
                  title: l10n.equalizer,
                  description: l10n.showcaseEqualizerBandsDesc,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ).scaled(context),
                    child: Card(
                      elevation: 0,
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 8,
                        ).scaled(context),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: AudioEqualizerService.kFrequencies.map((
                              freq,
                            ) {
                              final gain = (bands[freq] ?? 0.0).clamp(
                                AudioEqualizerService.minGain,
                                AudioEqualizerService.maxGain,
                              );
                              final freqLabel =
                                  AudioEqualizerService.formatFrequency(freq);
                              final gainStr = gain > 0
                                  ? '+${gain.toStringAsFixed(1)}'
                                  : gain.toStringAsFixed(1);
                              final textScale = MediaQuery.textScalerOf(
                                context,
                              ).scale(1.0).clamp(1.0, 2.0);
                              final bandWidth =
                                  (54.0 * (1.0 + (textScale - 1.0) * 0.45))
                                      .ceilToDouble();

                              return SizedBox(
                                width: bandWidth,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Gain indicator
                                    Text(
                                      gainStr,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: enabled
                                                ? (gain.abs() > 0.05
                                                      ? theme
                                                            .colorScheme
                                                            .primary
                                                      : theme
                                                            .colorScheme
                                                            .onSurface)
                                                : theme.disabledColor,
                                          ),
                                    ),
                                    const SizedBox(height: 6),

                                    // Vertical Fader Slider
                                    SizedBox(
                                      height: 160,
                                      child: RotatedBox(
                                        quarterTurns: 3,
                                        child: SliderTheme(
                                          data: SliderTheme.of(context).copyWith(
                                            trackHeight: 3,
                                            thumbShape:
                                                const RoundSliderThumbShape(
                                                  enabledThumbRadius: 6,
                                                ),
                                            overlayShape:
                                                const RoundSliderOverlayShape(
                                                  overlayRadius: 24,
                                                ),
                                          ),
                                          child: Semantics(
                                            label: '$freqLabel Hz',
                                            child: Slider(
                                              key: Key(
                                                'equalizer_band_slider_$freq',
                                              ),
                                              value: gain,
                                              min:
                                                  AudioEqualizerService.minGain,
                                              max:
                                                  AudioEqualizerService.maxGain,
                                              divisions: 48, // 0.5 dB steps
                                              semanticFormatterCallback:
                                                  _formatGainSemantics,
                                              onChanged: enabled
                                                  ? (val) {
                                                      bloc.add(
                                                        SettingsEqualizerBandChanged(
                                                          frequency: freq,
                                                          gain: val,
                                                        ),
                                                      );
                                                    }
                                                  : null,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),

                                    // Frequency Label
                                    Text(
                                      freqLabel,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: enabled
                                                ? theme.colorScheme.onSurface
                                                : theme.disabledColor,
                                          ),
                                    ),
                                    Text(
                                      'Hz',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            fontSize: 9,
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Tone Controls (Bass Boost & Treble)
                AppShowcase(
                  showcaseKey: _equalizerToneKey,
                  title: l10n.equalizerToneControls,
                  description: l10n.showcaseEqualizerToneDesc,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ).scaled(context),
                    child: Card(
                      elevation: 0,
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16).scaled(context),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Bass Boost
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.equalizerBassBoost,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '+${settings.bassBoost.toStringAsFixed(1)} dB',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: enabled && settings.bassBoost > 0.05
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            Semantics(
                              label: l10n.equalizerBassBoost,
                              child: Slider(
                                key: const Key('equalizer_bass_boost_slider'),
                                value: settings.bassBoost.clamp(0.0, 12.0),
                                min: 0.0,
                                max: 12.0,
                                divisions: 24,
                                semanticFormatterCallback: _formatGainSemantics,
                                onChanged: enabled
                                    ? (val) {
                                        bloc.add(
                                          SettingsEqualizerBassBoostChanged(
                                            val,
                                          ),
                                        );
                                      }
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Treble
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.equalizerTrebleBoost,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${settings.trebleBoost >= 0 ? '+' : ''}${settings.trebleBoost.toStringAsFixed(1)} dB',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color:
                                        enabled &&
                                            settings.trebleBoost.abs() > 0.05
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            Semantics(
                              label: l10n.equalizerTrebleBoost,
                              child: Slider(
                                key: const Key('equalizer_treble_slider'),
                                value: settings.trebleBoost.clamp(-12.0, 12.0),
                                min: -12.0,
                                max: 12.0,
                                divisions: 48,
                                semanticFormatterCallback: _formatGainSemantics,
                                onChanged: enabled
                                    ? (val) {
                                        bloc.add(
                                          SettingsEqualizerTrebleBoostChanged(
                                            val,
                                          ),
                                        );
                                      }
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 88),
              ],
            );
          },
        ),
      ),
    );
  }

  String _formatGainSemantics(double value) =>
      '${value >= 0 ? '+' : ''}${value.toStringAsFixed(1)} dB';

  void _showSavePresetDialog(
    BuildContext context,
    SettingsBloc bloc,
    AppLocalizations l10n,
  ) {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.equalizerSavePreset),
          content: TextField(
            key: const Key('equalizer_save_preset_textfield'),
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.equalizerPresetName,
              hintText: 'e.g. Warm Vocals',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const Key('equalizer_save_preset_confirm_button'),
              onPressed: () {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  final currentSettings = bloc.state.settings;
                  bloc.add(
                    SettingsEqualizerCustomPresetSaved(
                      name: name,
                      bands: currentSettings.equalizerBands,
                      bass: currentSettings.bassBoost,
                      treble: currentSettings.trebleBoost,
                    ),
                  );
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.equalizerPresetSaved(name))),
                  );
                }
              },
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );
  }

  void _showDeletePresetDialog(
    BuildContext context,
    SettingsBloc bloc,
    String presetName,
    AppLocalizations l10n,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.equalizerDeletePreset),
          content: Text('${l10n.delete} "$presetName"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const Key('equalizer_delete_preset_confirm_button'),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () {
                bloc.add(SettingsEqualizerCustomPresetDeleted(presetName));
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.equalizerPresetDeleted(presetName)),
                  ),
                );
              },
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );
  }
}
