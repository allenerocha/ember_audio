// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';
import 'package:ember_audio/features/scrobbling/data/services/scrobble_credential_store.dart';
import 'package:ember_audio/features/scrobbling/data/services/scrobble_service.dart';
import 'package:ember_audio/features/scrobbling/domain/entities/scrobble_credential.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/widgets/last_fm_login_dialog.dart';
import 'package:ember_audio/features/settings/presentation/widgets/listen_brainz_token_dialog.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Scrobbling preferences and platform accounts configuration page.
class ScrobblingSettingsPage extends StatefulWidget {
  /// Creates the scrobbling settings page.
  const ScrobblingSettingsPage({super.key});

  @override
  State<ScrobblingSettingsPage> createState() => _ScrobblingSettingsPageState();
}

class _ScrobblingSettingsPageState extends State<ScrobblingSettingsPage> {
  LastFmCredential? _lastFmCred;
  ListenBrainzCredential? _lbCred;
  bool _isLoadingAccounts = true;
  bool _isFlushing = false;
  final GlobalKey _lastFmKey = GlobalKey();
  final GlobalKey _listenBrainzKey = GlobalKey();
  final GlobalKey _scrobblePrefsKey = GlobalKey();
  final GlobalKey _scrobbleQueueKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadCredentials();
  }

  Future<void> _loadCredentials() async {
    final store = getIt<ScrobbleCredentialStore>();
    final lastFm = await store.getLastFmCredential();
    final lb = await store.getListenBrainzCredential();
    if (mounted) {
      setState(() {
        _lastFmCred = lastFm;
        _lbCred = lb;
        _isLoadingAccounts = false;
      });
    }
  }

  Future<void> _showLastFmLoginDialog(BuildContext context) async {
    final bloc = context.read<SettingsBloc>();
    final cred = await LastFmLoginDialog.show(context);
    if (cred != null && mounted) {
      setState(() {
        _lastFmCred = cred;
      });
      bloc.add(const SettingsLastFmEnabledChanged(true));
    }
  }

  Future<void> _showListenBrainzTokenDialog(BuildContext context) async {
    final bloc = context.read<SettingsBloc>();
    final cred = await ListenBrainzTokenDialog.show(context);
    if (cred != null && mounted) {
      setState(() {
        _lbCred = cred;
      });
      bloc.add(const SettingsListenBrainzEnabledChanged(true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.scrobblingSettings,
      showcaseKeys: [
        _lastFmKey,
        _listenBrainzKey,
        _scrobblePrefsKey,
        _scrobbleQueueKey,
      ],
      builder: (showcaseContext) => Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.scrobbling,
            softWrap: true,
            overflow: TextOverflow.clip,
          ),
        ),
        body: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            if (state.isLoading || _isLoadingAccounts) {
              return const Center(child: CircularProgressIndicator());
            }

            final settings = state.settings;
            final bloc = context.read<SettingsBloc>();

            return ListView(
              children: [
                // Last.fm Section
                AppShowcase(
                  showcaseKey: _lastFmKey,
                  title: l10n.lastFm,
                  description: l10n.showcaseScrobblingLastFmDesc,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Text(
                          l10n.lastFm,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SwitchListTile(
                        title: Text(l10n.enableLastFm),
                        subtitle: Text(
                          _lastFmCred != null
                              ? l10n.authenticatedAs(_lastFmCred!.username)
                              : l10n.notConnected,
                        ),
                        value: settings.lastFmEnabled && _lastFmCred != null,
                        onChanged: _lastFmCred != null
                            ? (value) =>
                                  bloc.add(SettingsLastFmEnabledChanged(value))
                            : null,
                      ),
                      ListTile(
                        leading: Icon(
                          _lastFmCred != null
                              ? Icons.check_circle
                              : Icons.account_circle_outlined,
                          color: _lastFmCred != null
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        title: Text(l10n.lastFmAccount),
                        subtitle: Text(
                          _lastFmCred != null
                              ? _lastFmCred!.username
                              : l10n.logInToScrobble,
                        ),
                        trailing: _lastFmCred != null
                            ? TextButton(
                                onPressed: () async {
                                  await getIt<ScrobbleCredentialStore>()
                                      .deleteLastFmCredential();
                                  setState(() {
                                    _lastFmCred = null;
                                  });
                                  bloc.add(
                                    const SettingsLastFmEnabledChanged(false),
                                  );
                                },
                                child: Text(l10n.disconnect),
                              )
                            : FilledButton.tonal(
                                onPressed: () =>
                                    _showLastFmLoginDialog(context),
                                child: Text(l10n.connect),
                              ),
                      ),
                    ],
                  ),
                ),
                const Divider(),

                // ListenBrainz Section
                AppShowcase(
                  showcaseKey: _listenBrainzKey,
                  title: l10n.listenBrainz,
                  description: l10n.showcaseScrobblingListenBrainzDesc,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Text(
                          l10n.listenBrainz,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SwitchListTile(
                        title: Text(l10n.enableListenBrainz),
                        subtitle: Text(
                          _lbCred != null
                              ? l10n.authenticatedAs(_lbCred!.username)
                              : l10n.notConnected,
                        ),
                        value: settings.listenBrainzEnabled && _lbCred != null,
                        onChanged: _lbCred != null
                            ? (value) => bloc.add(
                                SettingsListenBrainzEnabledChanged(value),
                              )
                            : null,
                      ),
                      ListTile(
                        leading: Icon(
                          _lbCred != null
                              ? Icons.check_circle
                              : Icons.account_circle_outlined,
                          color: _lbCred != null
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        title: Text(l10n.listenBrainzAccount),
                        subtitle: Text(
                          _lbCred != null
                              ? _lbCred!.username
                              : l10n.enterUserToken,
                        ),
                        trailing: _lbCred != null
                            ? TextButton(
                                onPressed: () async {
                                  await getIt<ScrobbleCredentialStore>()
                                      .deleteListenBrainzCredential();
                                  setState(() {
                                    _lbCred = null;
                                  });
                                  bloc.add(
                                    const SettingsListenBrainzEnabledChanged(
                                      false,
                                    ),
                                  );
                                },
                                child: Text(l10n.disconnect),
                              )
                            : FilledButton.tonal(
                                onPressed: () =>
                                    _showListenBrainzTokenDialog(context),
                                child: Text(l10n.connect),
                              ),
                      ),
                    ],
                  ),
                ),
                const Divider(),

                // Preferences Section
                AppShowcase(
                  showcaseKey: _scrobblePrefsKey,
                  title: l10n.playback,
                  description: l10n.showcaseScrobblePrefsDesc,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Text(
                          l10n.playback,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SwitchListTile(
                        title: Text(l10n.scrobblePodcasts),
                        subtitle: Text(l10n.scrobblePodcastsDesc),
                        value: settings.scrobblePodcasts,
                        onChanged: (value) =>
                            bloc.add(SettingsScrobblePodcastsChanged(value)),
                      ),
                      SwitchListTile(
                        title: Text(l10n.scrobbleWifiOnly),
                        subtitle: Text(l10n.scrobbleWifiOnlyDesc),
                        value: settings.scrobbleWifiOnly,
                        onChanged: (value) =>
                            bloc.add(SettingsScrobbleWifiOnlyChanged(value)),
                      ),
                    ],
                  ),
                ),
                const Divider(),

                // Offline Queue Status
                AppShowcase(
                  showcaseKey: _scrobbleQueueKey,
                  title: l10n.pendingScrobbles,
                  description: l10n.showcaseScrobbleQueueDesc,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Text(
                          l10n.pendingScrobbles,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      StreamBuilder<int>(
                        stream: getIt<ScrobbleService>().watchPendingCount(),
                        builder: (context, snapshot) {
                          final pendingCount = snapshot.data ?? 0;
                          final messenger = ScaffoldMessenger.of(context);
                          final isCompact =
                              MediaQuery.textScalerOf(context).scale(1.0) >
                                  1.0 ||
                              l10n.flushScrobblesNow.length > 8;

                          final onFlush = (_isFlushing || pendingCount == 0)
                              ? null
                              : () async {
                                  setState(() {
                                    _isFlushing = true;
                                  });
                                  final flushed = await getIt<ScrobbleService>()
                                      .flushQueue();
                                  if (mounted) {
                                    setState(() {
                                      _isFlushing = false;
                                    });
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          l10n.scrobblesFlushed(flushed),
                                        ),
                                      ),
                                    );
                                  }
                                };

                          final syncIcon = _isFlushing
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.sync, size: 16);

                          return ListTile(
                            leading: const Icon(Icons.cloud_queue),
                            title: Text(
                              l10n.pendingScrobblesCount(pendingCount),
                            ),
                            subtitle: Text(l10n.offlineQueueSyncDesc),
                            trailing: isCompact
                                ? IconButton.filledTonal(
                                    tooltip: l10n.flushScrobblesNow,
                                    icon: syncIcon,
                                    onPressed: onFlush,
                                  )
                                : FilledButton.tonalIcon(
                                    icon: syncIcon,
                                    label: Text(l10n.flushScrobblesNow),
                                    onPressed: onFlush,
                                  ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 80),
              ],
            );
          },
        ),
      ),
    );
  }
}
