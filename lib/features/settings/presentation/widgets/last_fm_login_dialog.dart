// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/features/scrobbling/data/services/lastfm_client.dart';
import 'package:ember_audio/features/scrobbling/data/services/scrobble_credential_store.dart';
import 'package:ember_audio/features/scrobbling/domain/entities/scrobble_credential.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Modal dialog prompting user to authenticate their Last.fm account.
class LastFmLoginDialog extends StatefulWidget {
  /// Creates the Last.fm login dialog.
  const LastFmLoginDialog({super.key, this.client, this.credentialStore});

  /// Optional Last.fm client override (e.g. for testing).
  final LastFmClient? client;

  /// Optional credential store override (e.g. for testing).
  final ScrobbleCredentialStore? credentialStore;

  /// Displays the Last.fm login dialog.
  static Future<LastFmCredential?> show(
    BuildContext context, {
    LastFmClient? client,
    ScrobbleCredentialStore? credentialStore,
  }) {
    return showDialog<LastFmCredential>(
      context: context,
      builder: (context) =>
          LastFmLoginDialog(client: client, credentialStore: credentialStore),
    );
  }

  @override
  State<LastFmLoginDialog> createState() => _LastFmLoginDialogState();
}

class _LastFmLoginDialogState extends State<LastFmLoginDialog> {
  final _userController = TextEditingController();
  final _passController = TextEditingController();
  bool _isAuthenticating = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l10n) async {
    final user = _userController.text.trim();
    final pass = _passController.text.trim();
    if (user.isEmpty || pass.isEmpty) return;

    setState(() {
      _isAuthenticating = true;
      _errorMessage = null;
    });

    try {
      final client = widget.client ?? getIt<LastFmClient>();
      final store = widget.credentialStore ?? getIt<ScrobbleCredentialStore>();

      final session = await client.getMobileSession(
        username: user,
        password: pass,
      );
      final cred = LastFmCredential(
        username: session['name'] ?? user,
        sessionKey: session['key'] ?? '',
      );
      await store.saveLastFmCredential(cred);

      if (mounted) {
        Navigator.of(context).pop(cred);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isAuthenticating = false;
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
      title: Text(l10n.lastFmAccount),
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
                    l10n.lastFmCredentialsNotice,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _userController,
              decoration: InputDecoration(
                label: Text(l10n.username, softWrap: true),
                prefixIcon: const Icon(Icons.person_outline),
              ),
              autofillHints: const [AutofillHints.username],
              autocorrect: false,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passController,
              decoration: InputDecoration(
                label: Text(l10n.password, softWrap: true),
                prefixIcon: const Icon(Icons.lock_outline),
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
              textInputAction: TextInputAction.done,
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
          onPressed: _isAuthenticating
              ? null
              : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _isAuthenticating ? null : () => _submit(l10n),
          child: _isAuthenticating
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
