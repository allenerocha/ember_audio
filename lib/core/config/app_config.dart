// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

/// Application flavor identifiers.
enum AppFlavor {
  /// Production environment.
  prod,
}

/// Runtime configuration for the active flavor.
class AppConfig {
  /// Creates flavor configuration.
  const AppConfig({
    required this.flavor,
    required this.appName,
    required this.applicationIdSuffix,
  });

  /// Active flavor.
  final AppFlavor flavor;

  /// Display name for the flavor.
  final String appName;

  /// Android/iOS application id suffix.
  final String applicationIdSuffix;

  /// Production configuration.
  static const AppConfig prod = AppConfig(
    flavor: .prod,
    appName: 'Ember',
    applicationIdSuffix: '',
  );
}
