// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';

import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/widgets/layout_insets.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_keep_alive_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_settings_service.dart';
import 'package:ember_audio/features/mixtape/data/services/mixtape_visibility_service.dart';
import 'package:ember_audio/features/player/presentation/bloc/player_bloc.dart';
import 'package:ember_audio/features/settings/presentation/pages/mixtape_hidden_items_page.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Settings page for collaborative Mixtape hosting, guest search filtering,
/// default permissions, limits, and network configuration.
class MixtapeSettingsPage extends StatefulWidget {
  /// Creates the Mixtape settings page.
  const MixtapeSettingsPage({super.key});

  @override
  State<MixtapeSettingsPage> createState() => _MixtapeSettingsPageState();
}

class _MixtapeSettingsPageState extends State<MixtapeSettingsPage> {
  @override
  void initState() {
    super.initState();
    unawaited(MixtapeKeepAliveService.shared.ensureInitialized());
    unawaited(MixtapeSettingsService.shared.ensureInitialized());
    unawaited(MixtapeVisibilityService.shared.ensureInitialized());
  }

  String _queueBehaviorLabel(
    AppLocalizations l10n,
    MixtapeQueueStartBehavior behavior,
  ) {
    return switch (behavior) {
      MixtapeQueueStartBehavior.ask => l10n.mixtapeQueueBehaviorAsk,
      MixtapeQueueStartBehavior.startNew => l10n.mixtapeQueueBehaviorStartNew,
      MixtapeQueueStartBehavior.useCurrent =>
        l10n.mixtapeQueueBehaviorUseCurrent,
    };
  }

  Future<void> _showNicknameDialog(String currentNickname) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _TextSettingDialog(
        title: AppLocalizations.of(context).mixtapeDefaultHostNickname,
        initialValue: currentNickname,
        hintText: MixtapeSettings.defaultNickname,
        prefixIcon: Icons.person_outline,
        maxLength: 32,
      ),
    );
    if (result != null) {
      await MixtapeSettingsService.shared.setDefaultHostNickname(result);
    }
  }

  Future<void> _showRelayDialog(String? currentHost) async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<_RelayDialogResult>(
      context: context,
      builder: (_) => _RelayServerDialog(
        initialHost: currentHost ?? '',
        title: l10n.cloudRelayServer,
        notice: l10n.cloudRelayServerNotice,
        labelText: l10n.customServerDomain,
        hintText: l10n.customServerDomainHint,
      ),
    );
    if (result != null) {
      await MixtapeSettingsService.shared.setCustomRelayHost(
        result.resetToDefault ? null : result.host,
      );
    }
  }

  Future<void> _showPortDialog(int currentPort) async {
    final result = await showDialog<int>(
      context: context,
      builder: (_) => _PortSettingDialog(initialPort: currentPort),
    );
    if (result != null) {
      await MixtapeSettingsService.shared.setLocalServerPort(result);
    }
  }

  Widget _buildSectionHeader(BuildContext context, String label) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Text(
        label.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildDropdownTile<T>({
    required BuildContext context,
    required Key dropdownKey,
    required String title,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    final isLargeText = MediaQuery.textScalerOf(context).scale(1.0) > 1.2;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: isLargeText
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 6),
                DropdownButton<T>(
                  key: dropdownKey,
                  isExpanded: true,
                  value: value,
                  items: items,
                  onChanged: onChanged,
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<T>(
                  key: dropdownKey,
                  value: value,
                  items: items,
                  onChanged: onChanged,
                ),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    var hasActiveTrack = false;
    try {
      hasActiveTrack = context.select<PlayerBloc, bool>(
        (b) => b.state.currentTrack != null,
      );
    } catch (_) {}
    final bottomPadding = context.bottomBarSpacing(
      hasActiveTrack: hasActiveTrack,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mixtape)),
      body: ValueListenableBuilder<MixtapeSettings>(
        valueListenable: MixtapeSettingsService.shared.settingsNotifier,
        builder: (context, settings, _) {
          final permissions = settings.defaultPermissions;
          final maxGuestValues = {
            ...MixtapeSettings.maxGuestsOptions,
            settings.maxGuests,
          }.toList()..sort();
          final maxQueueValues = {
            ...MixtapeSettings.maxQueueLengthOptions,
            settings.maxQueueLength,
          }.toList()..sort();

          return ListView(
            padding: EdgeInsets.only(bottom: bottomPadding),
            children: [
              // 1. Guest Search & Content
              _buildSectionHeader(context, l10n.mixtapeSectionGuestSearch),
              ValueListenableBuilder<int>(
                valueListenable: MixtapeVisibilityService.shared.version,
                builder: (context, _, _) {
                  final hiddenCount =
                      MixtapeVisibilityService.shared.totalHiddenCount;
                  return ListTile(
                    key: const Key('settings_mixtape_hidden_items_tile'),
                    title: Text(l10n.mixtapeHiddenItemsTitle),
                    subtitle: Text(
                      hiddenCount > 0
                          ? l10n.mixtapeHiddenItemsCount(hiddenCount)
                          : l10n.mixtapeHiddenItemsNone,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MixtapeHiddenItemsPage(),
                        ),
                      );
                    },
                  );
                },
              ),
              SwitchListTile(
                key: const Key('settings_mixtape_hide_explicit_switch'),
                title: Text(l10n.mixtapeHideExplicit),
                subtitle: Text(l10n.mixtapeHideExplicitSubtitle),
                value: settings.hideExplicitFromGuests,
                onChanged: (value) {
                  unawaited(
                    MixtapeSettingsService.shared.setHideExplicitFromGuests(
                      value,
                    ),
                  );
                },
              ),

              const Divider(),

              // 2. Hosting Defaults
              _buildSectionHeader(context, l10n.mixtapeSectionHostingDefaults),
              ValueListenableBuilder<bool>(
                valueListenable:
                    MixtapeKeepAliveService.shared.keepScreenOnDefaultNotifier,
                builder: (context, keepScreenOnDefault, _) {
                  return SwitchListTile(
                    key: const Key('settings_mixtape_keep_screen_on_switch'),
                    title: Text(l10n.keepScreenOn),
                    subtitle: Text(l10n.keepScreenOnDefaultSubtitle),
                    value: keepScreenOnDefault,
                    onChanged: (value) {
                      unawaited(
                        MixtapeKeepAliveService.shared.setKeepScreenOnDefault(
                          value,
                        ),
                      );
                    },
                  );
                },
              ),
              ListTile(
                key: const Key('settings_mixtape_default_nickname_tile'),
                title: Text(l10n.mixtapeDefaultHostNickname),
                subtitle: Text(settings.defaultHostNickname),
                trailing: const Icon(Icons.edit_outlined, size: 20),
                onTap: () => _showNicknameDialog(settings.defaultHostNickname),
              ),
              _buildDropdownTile<bool>(
                context: context,
                dropdownKey: const Key(
                  'settings_mixtape_default_mode_dropdown',
                ),
                title: l10n.mixtapeDefaultHostingMode,
                value: settings.defaultIsCloud,
                items: [
                  DropdownMenuItem<bool>(value: true, child: Text(l10n.cloud)),
                  DropdownMenuItem<bool>(
                    value: false,
                    child: Text(l10n.localWiFi),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    unawaited(
                      MixtapeSettingsService.shared.setDefaultIsCloud(value),
                    );
                  }
                },
              ),
              _buildDropdownTile<MixtapeQueueStartBehavior>(
                context: context,
                dropdownKey: const Key(
                  'settings_mixtape_queue_behavior_dropdown',
                ),
                title: l10n.mixtapeQueueStartBehavior,
                value: settings.queueStartBehavior,
                items: MixtapeQueueStartBehavior.values
                    .map(
                      (b) => DropdownMenuItem<MixtapeQueueStartBehavior>(
                        value: b,
                        child: Text(
                          _queueBehaviorLabel(l10n, b),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (value) {
                  if (value != null) {
                    unawaited(
                      MixtapeSettingsService.shared.setQueueStartBehavior(
                        value,
                      ),
                    );
                  }
                },
              ),

              const Divider(),

              // 3. Default Session Permissions
              _buildSectionHeader(
                context,
                l10n.mixtapeSectionDefaultPermissions,
              ),
              SwitchListTile(
                key: const Key('settings_mixtape_perm_playback_switch'),
                title: Text(l10n.guestPlaybackControls),
                subtitle: Text(l10n.allowGuestsToControlPlayback),
                value: permissions.guestsCanControlPlayback,
                onChanged: (value) {
                  unawaited(
                    MixtapeSettingsService.shared.setDefaultPermissions(
                      permissions.copyWith(guestsCanControlPlayback: value),
                    ),
                  );
                },
              ),
              SwitchListTile(
                key: const Key('settings_mixtape_perm_reorder_switch'),
                title: Text(l10n.queueReordering),
                subtitle: Text(l10n.allowGuestsToReorderQueue),
                value: permissions.guestsCanReorderQueue,
                onChanged: (value) {
                  unawaited(
                    MixtapeSettingsService.shared.setDefaultPermissions(
                      permissions.copyWith(guestsCanReorderQueue: value),
                    ),
                  );
                },
              ),
              SwitchListTile(
                key: const Key('settings_mixtape_perm_submissions_switch'),
                title: Text(l10n.guestTrackSubmissions),
                subtitle: Text(l10n.allowGuestsToSubmitTracks),
                value: permissions.allowGuestSubmissions,
                onChanged: (value) {
                  unawaited(
                    MixtapeSettingsService.shared.setDefaultPermissions(
                      permissions.copyWith(allowGuestSubmissions: value),
                    ),
                  );
                },
              ),
              SwitchListTile(
                key: const Key('settings_mixtape_perm_remove_switch'),
                title: Text(l10n.guestTrackRemoval),
                subtitle: Text(l10n.allowGuestsToRemoveTracks),
                value: permissions.guestsCanRemoveTracks,
                onChanged: (value) {
                  unawaited(
                    MixtapeSettingsService.shared.setDefaultPermissions(
                      permissions.copyWith(guestsCanRemoveTracks: value),
                    ),
                  );
                },
              ),
              SwitchListTile(
                key: const Key('settings_mixtape_lock_nicknames_switch'),
                title: Text(l10n.lockGuestNicknamesByDefault),
                subtitle: Text(l10n.lockGuestNicknamesByDefaultSubtitle),
                value: settings.lockGuestNicknamesByDefault,
                onChanged: (value) {
                  unawaited(
                    MixtapeSettingsService.shared
                        .setLockGuestNicknamesByDefault(value),
                  );
                },
              ),

              const Divider(),

              // 4. Session Limits
              _buildSectionHeader(context, l10n.mixtapeSectionSessionLimits),
              _buildDropdownTile<int>(
                context: context,
                dropdownKey: const Key('settings_mixtape_max_guests_dropdown'),
                title: l10n.mixtapeMaxGuests,
                value: settings.maxGuests,
                items: maxGuestValues
                    .map(
                      (count) => DropdownMenuItem<int>(
                        value: count,
                        child: Text('$count'),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (value) {
                  if (value != null) {
                    unawaited(
                      MixtapeSettingsService.shared.setMaxGuests(value),
                    );
                  }
                },
              ),
              _buildDropdownTile<int>(
                context: context,
                dropdownKey: const Key('settings_mixtape_max_queue_dropdown'),
                title: l10n.mixtapeMaxQueueLength,
                value: settings.maxQueueLength,
                items: maxQueueValues
                    .map(
                      (count) => DropdownMenuItem<int>(
                        value: count,
                        child: Text('$count'),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (value) {
                  if (value != null) {
                    unawaited(
                      MixtapeSettingsService.shared.setMaxQueueLength(value),
                    );
                  }
                },
              ),

              const Divider(),

              // 5. Network & Relay
              _buildSectionHeader(context, l10n.mixtapeSectionNetworkRelay),
              ListTile(
                key: const Key('settings_mixtape_custom_relay_tile'),
                title: Text(l10n.cloudRelayServer),
                subtitle: Text(
                  settings.hasCustomRelay
                      ? settings.customRelayHost!
                      : l10n.mixtapeOfficialRelayStatus,
                ),
                trailing: const Icon(Icons.edit_outlined, size: 20),
                onTap: () => _showRelayDialog(settings.customRelayHost),
              ),
              ListTile(
                key: const Key('settings_mixtape_local_port_tile'),
                title: Text(l10n.mixtapeLocalServerPort),
                subtitle: Text('${settings.localServerPort}'),
                trailing: const Icon(Icons.edit_outlined, size: 20),
                onTap: () => _showPortDialog(settings.localServerPort),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TextSettingDialog extends StatefulWidget {
  const _TextSettingDialog({
    required this.title,
    required this.initialValue,
    required this.hintText,
    required this.prefixIcon,
    required this.maxLength,
  });

  final String title;
  final String initialValue;
  final String hintText;
  final IconData prefixIcon;
  final int maxLength;

  @override
  State<_TextSettingDialog> createState() => _TextSettingDialogState();
}

class _TextSettingDialogState extends State<_TextSettingDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: widget.maxLength,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          hintText: widget.hintText,
          prefixIcon: Icon(widget.prefixIcon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onSubmitted: (val) => Navigator.of(context).pop(val),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _RelayDialogResult {
  const _RelayDialogResult({this.host, this.resetToDefault = false});
  final String? host;
  final bool resetToDefault;
}

class _RelayServerDialog extends StatefulWidget {
  const _RelayServerDialog({
    required this.initialHost,
    required this.title,
    required this.notice,
    required this.labelText,
    required this.hintText,
  });

  final String initialHost;
  final String title;
  final String notice;
  final String labelText;
  final String hintText;

  @override
  State<_RelayServerDialog> createState() => _RelayServerDialogState();
}

class _RelayServerDialogState extends State<_RelayServerDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialHost);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.notice,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: widget.labelText,
              hintText: widget.hintText,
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
          onPressed: () => Navigator.of(
            context,
          ).pop(const _RelayDialogResult(resetToDefault: true)),
          child: Text(l10n.resetToDefault),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(
            context,
          ).pop(_RelayDialogResult(host: _controller.text)),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _PortSettingDialog extends StatefulWidget {
  const _PortSettingDialog({required this.initialPort});

  final int initialPort;

  @override
  State<_PortSettingDialog> createState() => _PortSettingDialogState();
}

class _PortSettingDialogState extends State<_PortSettingDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialPort}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == null || parsed < 1024 || parsed > 65535) {
      setState(() {
        _errorText = l10n.mixtapeInvalidPortRange;
      });
      return;
    }
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.mixtapeLocalServerPort),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          hintText: l10n.mixtapeLocalServerPortHint,
          errorText: _errorText,
          prefixIcon: const Icon(Icons.settings_ethernet),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(MixtapeSettings.defaultLocalPort),
          child: Text(l10n.resetToDefault),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.save)),
      ],
    );
  }
}

/// Preview of MixtapeSettingsPage UI structure.
@PagePreview(name: 'MixtapeSettingsPage Preview')
Widget mixtapeSettingsPagePreview() {
  return const MixtapeSettingsPage();
}
