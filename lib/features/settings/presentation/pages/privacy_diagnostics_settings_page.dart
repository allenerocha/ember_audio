// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_keys.dart';
import 'package:ember_audio/core/presentation/showcase/app_showcase_wrapper.dart';
import 'package:ember_audio/core/services/diagnostic_report_service.dart';
import 'package:ember_audio/core/services/showcase_service.dart';
import 'package:ember_audio/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:ember_audio/features/settings/presentation/widgets/about_and_legal_dialog.dart';
import 'package:ember_audio/features/settings/presentation/widgets/privacy_policy_dialog.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

/// Privacy, crash reporting, and legal settings.
class PrivacyDiagnosticsSettingsPage extends StatefulWidget {
  /// Creates the privacy and diagnostics settings page.
  const PrivacyDiagnosticsSettingsPage({super.key});

  @override
  State<PrivacyDiagnosticsSettingsPage> createState() =>
      _PrivacyDiagnosticsSettingsPageState();
}

class _PrivacyDiagnosticsSettingsPageState
    extends State<PrivacyDiagnosticsSettingsPage> {
  final GlobalKey _privacyCrashKey = GlobalKey();
  final GlobalKey _privacyPolicyKey = GlobalKey();
  final GlobalKey _sourceCodeKey = GlobalKey();
  final GlobalKey _termsOfUseKey = GlobalKey();
  final GlobalKey _aboutLegalKey = GlobalKey();
  final GlobalKey _exportDiagnosticsKey = GlobalKey();
  final GlobalKey _resetToursKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isApplePlatform =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;

    return AppShowcaseWrapper(
      pageKey: AppShowcaseKeys.privacyDiagnosticsSettings,
      showcaseKeys: [
        _privacyCrashKey,
        _privacyPolicyKey,
        _sourceCodeKey,
        if (isApplePlatform) _termsOfUseKey,
        _aboutLegalKey,
        _exportDiagnosticsKey,
        _resetToursKey,
      ],
      builder: (showcaseContext) => Scaffold(
        appBar: AppBar(title: Text(l10n.privacyAndDiagnostics)),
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
                  showcaseKey: _privacyCrashKey,
                  title: l10n.crashReporting,
                  description: l10n.showcaseCrashReportingDesc,
                  child: SwitchListTile(
                    title: Text(l10n.crashReporting),
                    subtitle: Text(l10n.crashReportingSubtitle),
                    value: settings.crashlyticsEnabled,
                    onChanged: (value) {
                      bloc.add(SettingsCrashlyticsOptInChanged(value));
                    },
                  ),
                ),
                AppShowcase(
                  showcaseKey: _privacyPolicyKey,
                  title: l10n.privacyPolicyTitle,
                  description: l10n.showcasePrivacyPolicyDesc,
                  child: ListTile(
                    leading: const Icon(Icons.shield_outlined),
                    title: Text(l10n.privacyPolicyTitle),
                    subtitle: Text(l10n.privacyPolicySubtitle),
                    onTap: () => PrivacyPolicyDialog.show(context),
                  ),
                ),
                AppShowcase(
                  showcaseKey: _sourceCodeKey,
                  title: l10n.sourceCodeAndLicenseTitle,
                  description: l10n.showcaseSourceCodeDesc,
                  child: ListTile(
                    leading: const Icon(Icons.code_outlined),
                    title: Text(l10n.sourceCodeAndLicenseTitle),
                    subtitle: Text(l10n.sourceCodeAndLicenseSubtitle),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => launchUrl(
                      Uri.parse(AppConstants.sourceRepositoryUrl),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ),
                if (isApplePlatform)
                  AppShowcase(
                    showcaseKey: _termsOfUseKey,
                    title: l10n.termsOfUseEula,
                    description: l10n.showcaseTermsOfUseDesc,
                    child: ListTile(
                      leading: const Icon(Icons.description_outlined),
                      title: Text(l10n.termsOfUseEula),
                      subtitle: Text(l10n.termsOfUseSubtitle),
                      trailing: const Icon(Icons.open_in_new, size: 18),
                      onTap: () => launchUrl(
                        Uri.parse(AppConstants.appleStandardEulaUrl),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                  ),
                AppShowcase(
                  showcaseKey: _aboutLegalKey,
                  title: l10n.aboutAndLegalTitle,
                  description: l10n.showcaseAboutLegalDesc,
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(l10n.aboutAndLegalTitle),
                    subtitle: Text(l10n.aboutAndLegalSubtitle),
                    onTap: () => AboutAndLegalDialog.show(context),
                  ),
                ),
                AppShowcase(
                  showcaseKey: _exportDiagnosticsKey,
                  title: l10n.exportDiagnosticReport,
                  description: l10n.showcaseExportDiagnosticsDesc,
                  child: ListTile(
                    leading: const Icon(Icons.ios_share_outlined),
                    title: Text(l10n.exportDiagnosticReport),
                    subtitle: Text(l10n.exportDiagnosticReportSubtitle),
                    onTap: () async {
                      try {
                        if (getIt.isRegistered<DiagnosticReportService>()) {
                          await getIt<DiagnosticReportService>().shareReport(
                            context: context,
                          );
                        } else {
                          await DiagnosticReportService().shareReport(
                            context: context,
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(e.toString())));
                        }
                      }
                    },
                  ),
                ),
                AppShowcase(
                  showcaseKey: _resetToursKey,
                  title: l10n.resetFeatureTours,
                  description: l10n.showcaseResetToursDesc,
                  child: ListTile(
                    leading: const Icon(Icons.restart_alt_outlined),
                    title: Text(l10n.resetFeatureTours),
                    subtitle: Text(l10n.resetFeatureToursSubtitle),
                    onTap: () async {
                      await getIt<ShowcaseService>().resetAll();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.featureToursResetSuccess),
                          ),
                        );
                      }
                    },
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

/// Preview of PrivacyDiagnosticsSettingsPage UI structure.
@PagePreview(name: 'PrivacyDiagnosticsSettingsPage Preview')
Widget privacyDiagnosticsSettingsPagePreview() {
  return Scaffold(
    appBar: AppBar(title: const Text('Privacy & Diagnostics')),
    body: ListView(
      children: const [
        SwitchListTile(
          title: Text('Crash Reporting'),
          subtitle: Text(
            'Help improve app stability by sending anonymous crash reports',
          ),
          value: true,
          onChanged: null,
        ),
        ListTile(
          leading: Icon(Icons.shield_outlined),
          title: Text('Privacy Policy'),
          subtitle: Text('Read our data handling disclosures'),
        ),
        ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('About & Legal'),
          subtitle: Text('App version and third-party notices'),
        ),
      ],
    ),
  );
}
