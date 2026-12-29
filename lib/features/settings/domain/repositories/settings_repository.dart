// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/result.dart';

/// Contract for player and app settings persistence.
abstract class SettingsRepository {
  /// Watches settings.
  Stream<PlayerSettingsEntity> watchSettings();

  /// Returns current settings.
  Future<Result<PlayerSettingsEntity>> getSettings();

  /// Persists settings.
  Future<Result<PlayerSettingsEntity>> updateSettings(
    PlayerSettingsEntity settings,
  );
}
