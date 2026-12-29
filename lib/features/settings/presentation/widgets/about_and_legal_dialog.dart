// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Modal dialog presenting app version info, GNU AGPL-3.0 Appropriate Legal
/// Notices, source repository access, LGPL media engine credits, MetaBrainz
/// data attribution, and third-party trademark disclaimers.
class AboutAndLegalDialog extends StatelessWidget {
  /// Creates the about and legal dialog.
  const AboutAndLegalDialog({super.key});

  /// Displays the dialog.
  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => const AboutAndLegalDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final info = snapshot.data;
        final versionText = info != null
            ? (info.buildNumber.isNotEmpty
                  ? 'Version ${info.version} (Build ${info.buildNumber})'
                  : 'Version ${info.version}')
            : '';
        final licenseVersion = info != null
            ? (info.buildNumber.isNotEmpty
                  ? '${info.version}+${info.buildNumber}'
                  : info.version)
            : null;

        return AlertDialog(
          title: Row(
            children: [
              SvgPicture.asset(
                AppAssets.appIcon,
                width: 28,
                height: 28,
                excludeFromSemantics: true,
                placeholderBuilder: (_) => const Icon(Icons.music_note),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Ember Audio',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      versionText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.aboutLicenseTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.aboutLicenseBody,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.aboutMediaEngineCreditsBody,
                  style: theme.textTheme.bodySmall?.copyWith(
                    height: 1.4,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.aboutMetadataCreditsTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    SvgPicture.asset(
                      AppAssets.metaBrainzLogoNoTextSvg,
                      width: 32,
                      height: 32,
                      excludeFromSemantics: true,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.aboutMetadataCreditsBody,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.aboutTrademarkNoticesTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.aboutTrademarkNoticesBody,
                  style: theme.textTheme.bodySmall?.copyWith(
                    height: 1.4,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => launchUrl(
                          Uri.parse(AppConstants.sourceRepositoryUrl),
                          mode: LaunchMode.externalApplication,
                        ),
                        icon: const Icon(Icons.code_outlined, size: 18),
                        label: Text(l10n.sourceCodeGithub),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          showLicensePage(
                            context: context,
                            applicationName: 'Ember Audio',
                            applicationVersion: licenseVersion,
                            applicationLegalese:
                                'Copyright © 2026 Morning Light Development LLC · '
                                'GNU AGPL-3.0-or-later (with Section 7 '
                                'exceptions). Provided WITHOUT ANY WARRANTY.\n'
                                '${AppConstants.sourceRepositoryUrl}',
                            applicationIcon: Padding(
                              padding: const EdgeInsets.all(12),
                              child: SvgPicture.asset(
                                AppAssets.appIcon,
                                width: 48,
                                height: 48,
                                excludeFromSemantics: true,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.article_outlined, size: 18),
                        label: Text(l10n.openSourceLicenses),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.close),
            ),
          ],
        );
      },
    );
  }
}

/// Preview of AboutAndLegalDialog.
@ComponentPreview(name: 'AboutAndLegalDialog')
Widget aboutAndLegalDialogPreview() {
  return const AboutAndLegalDialog();
}
