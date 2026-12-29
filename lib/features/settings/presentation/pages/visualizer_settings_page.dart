// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

/// Visualizer style selection settings.
class VisualizerSettingsPage extends StatefulWidget {
  /// Creates the visualizer settings page.
  const VisualizerSettingsPage({super.key});

  @override
  State<VisualizerSettingsPage> createState() => _VisualizerSettingsPageState();
}

class _VisualizerSettingsPageState extends State<VisualizerSettingsPage> {
  final GlobalKey _visualizerStyleKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.visualizerSettings,
      showcaseKeys: [_visualizerStyleKey],
      builder: (showcaseContext) => Scaffold(
        appBar: AppBar(title: Text(l10n.visualizer)),
        body: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final settings = state.settings;
            final bloc = context.read<SettingsBloc>();

            return ListView(
              children: [
                AppShowcase(
                  showcaseKey: _visualizerStyleKey,
                  title: l10n.visualizer,
                  description: l10n.showcaseVisualizerStyleDesc,
                  child: RadioGroup<VisualizerStyle>(
                    groupValue: settings.visualizerStyle,
                    onChanged: (value) {
                      if (value != null) {
                        bloc.add(SettingsVisualizerChanged(value));
                      }
                    },
                    child: Column(
                      children: [
                        RadioListTile<VisualizerStyle>(
                          title: Text(l10n.visualizerBars),
                          value: .bars,
                        ),
                        RadioListTile<VisualizerStyle>(
                          title: Text(l10n.visualizerWaveform),
                          value: .waveform,
                        ),
                        RadioListTile<VisualizerStyle>(
                          title: Text(l10n.visualizerCircular),
                          value: .circular,
                        ),
                        RadioListTile<VisualizerStyle>(
                          title: Text(l10n.visualizerAlbumArtBars),
                          value: .albumArtBars,
                        ),
                      ],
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
}

/// Preview of VisualizerSettingsPage UI structure.
@PagePreview(name: 'VisualizerSettingsPage Preview')
Widget visualizerSettingsPagePreview() {
  return Scaffold(
    appBar: AppBar(title: const Text('Visualizer Settings')),
    body: ListView(
      children: const [
        ListTile(title: Text('Frequency Bars'), leading: Icon(Icons.bar_chart)),
        ListTile(title: Text('Waveform'), leading: Icon(Icons.graphic_eq)),
        ListTile(
          title: Text('Circular Spectrum'),
          leading: Icon(Icons.blur_circular),
        ),
      ],
    ),
  );
}
