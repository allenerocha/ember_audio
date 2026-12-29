// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/features/scrobbling/data/services/listenbrainz_client.dart';
import 'package:ember_audio/features/scrobbling/data/services/scrobble_credential_store.dart';
import 'package:ember_audio/features/scrobbling/domain/entities/scrobble_credential.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Modal dialog prompting user to authenticate their ListenBrainz account via user token.
class ListenBrainzTokenDialog extends StatefulWidget {
  /// Creates the ListenBrainz token dialog.
  const ListenBrainzTokenDialog({super.key, this.client, this.credentialStore});

  /// Optional ListenBrainz client override (e.g. for testing).
  final ListenBrainzClient? client;

  /// Optional credential store override (e.g. for testing).
  final ScrobbleCredentialStore? credentialStore;

  /// Displays the ListenBrainz token dialog.
  static Future<ListenBrainzCredential?> show(
    BuildContext context, {
    ListenBrainzClient? client,
    ScrobbleCredentialStore? credentialStore,
  }) {
    return showDialog<ListenBrainzCredential>(
      context: context,
      builder: (context) => ListenBrainzTokenDialog(
        client: client,
        credentialStore: credentialStore,
      ),
    );
  }

  @override
  State<ListenBrainzTokenDialog> createState() =>
      _ListenBrainzTokenDialogState();
}

class _ListenBrainzTokenDialogState extends State<ListenBrainzTokenDialog> {
  final _tokenController = TextEditingController();
  bool _isValidating = false;
  String? _errorMessage;

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l10n) async {
    final token = _tokenController.text.trim();
    if (token.isEmpty) return;

    setState(() {
      _isValidating = true;
      _errorMessage = null;
    });

    try {
      final client = widget.client ?? getIt<ListenBrainzClient>();
      final store = widget.credentialStore ?? getIt<ScrobbleCredentialStore>();

      final username = await client.validateToken(token);
      final cred = ListenBrainzCredential(username: username, token: token);
      await store.saveListenBrainzCredential(cred);

      if (mounted) {
        Navigator.of(context).pop(cred);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isValidating = false;
          _errorMessage = error.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.listenBrainzAccount),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.lock_outline,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.listenBrainzCredentialsNotice,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _tokenController,
              decoration: InputDecoration(
                label: Text(l10n.userToken, softWrap: true),
                helper: Text(
                  'e.g. 52c9381e-8bc3...',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  softWrap: true,
                  overflow: TextOverflow.clip,
                ),
                prefixIcon: const Icon(Icons.key_outlined),
              ),
              autocorrect: false,
              onSubmitted: (_) => _submit(l10n),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Semantics(
                container: true,
                liveRegion: true,
                child: Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isValidating ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _isValidating ? null : () => _submit(l10n),
          child: _isValidating
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.connect),
        ),
      ],
    );
  }
}
