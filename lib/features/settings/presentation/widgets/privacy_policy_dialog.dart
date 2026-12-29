// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// In-app Privacy Policy, GDPR & CCPA disclosures dialog.
class PrivacyPolicyDialog extends StatelessWidget {
  /// Creates the privacy policy dialog.
  const PrivacyPolicyDialog({super.key});

  /// Displays the privacy policy dialog.
  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => const PrivacyPolicyDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.shield_outlined, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.privacyPolicyTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.privacyPolicyOfflineTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.privacyPolicyOfflineBody,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            Text(
              l10n.privacyPolicyGdprTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(l10n.privacyPolicyGdprBody, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 14),
            Text(
              l10n.privacyPolicySafeHarborTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.privacyPolicySafeHarborBody,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            Text(
              l10n.privacyPolicyThirdPartyTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.privacyPolicyThirdPartyBody,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
      actions: [
        TextButton.icon(
          icon: const Icon(Icons.open_in_new, size: 16),
          label: Text(l10n.viewOnline),
          onPressed: () => launchUrl(
            Uri.parse(AppConstants.privacyPolicyUrl),
            mode: LaunchMode.externalApplication,
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    );
  }
}

/// Preview of PrivacyPolicyDialog.
@ComponentPreview(name: 'PrivacyPolicyDialog')
Widget privacyPolicyDialogPreview() {
  return const PrivacyPolicyDialog();
}
