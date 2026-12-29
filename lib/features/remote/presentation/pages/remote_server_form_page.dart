// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/features/remote/presentation/bloc/remote_bloc.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';

/// Form for creating or editing a Remote server.
class RemoteServerFormPage extends StatefulWidget {
  /// Creates the server form page.
  const RemoteServerFormPage({super.key, this.server});

  /// Existing server when editing.
  final RemoteServer? server;

  @override
  State<RemoteServerFormPage> createState() => _RemoteServerFormPageState();
}

class _RemoteServerFormPageState extends State<RemoteServerFormPage> {
  final _formKey = GlobalKey<FormState>();
  final GlobalKey _serverTypeKey = GlobalKey();
  late final TextEditingController _name;
  late final TextEditingController _host;
  late final TextEditingController _port;
  late final TextEditingController _username;
  late final TextEditingController _password;
  late final TextEditingController _remoteRoot;
  late ServerType _serverType;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    final server = widget.server;
    _serverType = server?.serverType ?? .sftp;
    _name = TextEditingController(text: server?.name ?? '');
    _host = TextEditingController(text: server?.host ?? '');
    _port = TextEditingController(
      text:
          '${server?.port ?? (_serverType == .plex ? 32400 : (_serverType == .subsonic ? 443 : AppConstants.defaultSftpPort))}',
    );
    _username = TextEditingController(text: server?.username ?? '');
    _password = TextEditingController();
    _remoteRoot = TextEditingController(text: server?.remoteRoot ?? '/');
  }

  @override
  void dispose() {
    _name.dispose();
    _host.dispose();
    _port.dispose();
    _username.dispose();
    _password.dispose();
    _remoteRoot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEdit = widget.server != null;

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.remoteServerForm,
      showcaseKeys: [_serverTypeKey],
      builder: (showcaseContext) => Scaffold(
        appBar: AppBar(title: Text(isEdit ? l10n.editServer : l10n.addServer)),
        body: BlocListener<RemoteBloc, RemoteState>(
          listenWhen: (previous, current) => previous.isBusy && !current.isBusy,
          listener: (context, state) async {
            if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage!),
                    backgroundColor: Theme.of(context).colorScheme.error,
                  ),
                );
              return;
            }

            final isNewServer = widget.server == null;
            final newlyAddedServer = state.servers.lastOrNull;
            final bloc = context.read<RemoteBloc>();

            if (isNewServer &&
                newlyAddedServer != null &&
                newlyAddedServer.serverType != .sftp) {
              final importTracks = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l10n.importTracksPromptTitle),
                  content: Text(l10n.importTracksPromptBody),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: Text(l10n.importTracksNotNow),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: Text(l10n.importTracksButton),
                    ),
                  ],
                ),
              );

              if (importTracks == true) {
                bloc.add(
                  RemoteImportServerTracksRequested(
                    serverId: newlyAddedServer.id,
                  ),
                );
              }
            }

            if (context.mounted) {
              Navigator.of(context).pop();
            }
          },

          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16).scaled(context),
              children: [
                AppShowcase(
                  showcaseKey: _serverTypeKey,
                  title: l10n.serverType,
                  description: l10n.showcaseRemoteServerTypeDesc,
                  child: DropdownButtonFormField<ServerType>(
                    initialValue: _serverType,
                    decoration: InputDecoration(labelText: l10n.serverType),
                    items: [
                      DropdownMenuItem(
                        value: .sftp,
                        child: Text(l10n.serverTypeSftp),
                      ),
                      DropdownMenuItem(
                        value: .subsonic,
                        child: Text(l10n.serverTypeSubsonic),
                      ),
                      DropdownMenuItem(
                        value: .plex,
                        child: Text(l10n.serverTypePlex),
                      ),
                    ],
                    onChanged: widget.server != null
                        ? null
                        : (val) {
                            if (val != null) {
                              setState(() {
                                _serverType = val;
                                if (val == .plex) {
                                  _port.text = '32400';
                                } else if (val == .subsonic) {
                                  _port.text = '443';
                                } else {
                                  _port.text =
                                      '${AppConstants.defaultSftpPort}';
                                }
                              });
                            }
                          },
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _name,
                  decoration: InputDecoration(labelText: l10n.serverName),
                  validator: (val) => _required(val, l10n.serverName),
                ),
                TextFormField(
                  controller: _host,
                  decoration: InputDecoration(
                    labelText: l10n.host,
                    hintText: _serverType == .sftp
                        ? 'xxx.xxx.xx.xxx'
                        : (_serverType == .subsonic
                              ? 'https://navidrome.example.com'
                              : 'https://plex.example.com'),
                  ),
                  validator: _validateHost,
                ),
                TextFormField(
                  controller: _port,
                  decoration: InputDecoration(labelText: l10n.port),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.fieldRequired(l10n.port);
                    }
                    final port = int.tryParse(value.trim());
                    if (port == null || port < 1 || port > 65535) {
                      return l10n.invalidPortRange;
                    }
                    return null;
                  },
                ),
                if (_serverType != .plex) ...[
                  TextFormField(
                    controller: _username,
                    decoration: InputDecoration(labelText: l10n.username),
                    autofillHints: const [AutofillHints.username],
                    autocorrect: false,
                    validator: (val) => _required(val, l10n.username),
                  ),
                  TextFormField(
                    controller: _password,
                    decoration: InputDecoration(
                      labelText: l10n.password,
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword
                            ? l10n.showPassword
                            : l10n.hidePassword,
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    obscureText: _obscurePassword,
                    autofillHints: const [AutofillHints.password],
                    autocorrect: false,
                    validator: (val) => (isEdit && (val == null || val.isEmpty))
                        ? null
                        : _required(val, l10n.password),
                  ),
                ] else ...[
                  TextFormField(
                    controller: _password,
                    decoration: InputDecoration(
                      labelText: l10n.token,
                      hintText: l10n.plexTokenHint,
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword
                            ? l10n.showPassword
                            : l10n.hidePassword,
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    obscureText: _obscurePassword,
                    autofillHints: const [AutofillHints.password],
                    autocorrect: false,
                    validator: (val) => (isEdit && (val == null || val.isEmpty))
                        ? null
                        : _required(val, l10n.token),
                  ),
                ],
                if (_serverType == .sftp)
                  TextFormField(
                    controller: _remoteRoot,
                    decoration: InputDecoration(labelText: l10n.remoteRoot),
                    validator: (val) => _required(val, l10n.remoteRoot),
                  ),
                const SizedBox(height: 24),
                BlocBuilder<RemoteBloc, RemoteState>(
                  builder: (context, state) {
                    return FilledButton(
                      onPressed: state.isBusy ? null : _save,
                      child: state.isBusy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.save),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    l10n.remoteServerNotice,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _required(String? value, String fieldLabel) {
    if (value == null || value.trim().isEmpty) {
      return AppLocalizations.of(context).fieldRequired(fieldLabel);
    }
    return null;
  }

  String? _validateHost(String? value) {
    final l10n = AppLocalizations.of(context);
    final req = _required(value, l10n.host);
    if (req != null) return req;
    final host = value!.trim();
    if (_serverType == .subsonic || _serverType == .plex) {
      if (host.contains('://')) {
        final schemeEnd = host.indexOf('://');
        final scheme = host.substring(0, schemeEnd).toLowerCase();
        if (scheme != 'http' && scheme != 'https') {
          return l10n.invalidServerUrlScheme;
        }
      }
      final uri = Uri.tryParse(host.contains('://') ? host : 'http://$host');
      if (uri == null || uri.host.isEmpty) {
        return l10n.errorValidation;
      }
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    context.read<RemoteBloc>().add(
      RemoteSaveServerRequested(
        id: widget.server?.id,
        name: _name.text.trim(),
        host: _host.text.trim(),
        port: int.parse(_port.text.trim()),
        username: _username.text.trim(),
        password: _password.text,
        remoteRoot: _remoteRoot.text.trim().isEmpty
            ? '/'
            : _remoteRoot.text.trim(),
        serverType: _serverType,
      ),
    );
  }
}

/// Preview of RemoteServerFormPage.
@PagePreview(name: 'RemoteServerFormPage Preview')
Widget remoteServerFormPagePreview() {
  return const RemoteServerFormPage();
}
