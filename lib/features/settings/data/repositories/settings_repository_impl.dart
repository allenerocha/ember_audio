// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/database/app_database.dart' as db;
import 'package:ember_audio/core/database/entity_mappers.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/error/failure.dart';
import 'package:ember_audio/core/error/result.dart';
import 'package:ember_audio/features/player/data/audio_equalizer_service.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

/// Drift-backed [SettingsRepository] implementation.
@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  /// Creates a settings repository.
  SettingsRepositoryImpl(this._database);

  final db.AppDatabase _database;

  @override
  Stream<PlayerSettingsEntity> watchSettings() {
    return (_database.select(_database.playerSettings)
          ..where((s) => s.id.equals('default')))
        .watchSingle()
        .map(EntityMappers.settingsFromRow);
  }

  @override
  Future<Result<PlayerSettingsEntity>> getSettings() async {
    try {
      final row = await (_database.select(
        _database.playerSettings,
      )..where((s) => s.id.equals('default'))).getSingle();
      return Success(EntityMappers.settingsFromRow(row));
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Result<PlayerSettingsEntity>> updateSettings(
    PlayerSettingsEntity settings,
  ) async {
    try {
      await (_database.update(
        _database.playerSettings,
      )..where((s) => s.id.equals('default'))).write(
        db.PlayerSettingsCompanion(
          visualizerStyle: Value(settings.visualizerStyle),
          shuffleEnabled: Value(settings.shuffleEnabled),
          repeatMode: Value(settings.repeatMode),
          themePreference: Value(settings.themePreference),
          themeScheme: Value(settings.themeScheme),
          density: Value(settings.density),
          layoutMode: Value(settings.layoutMode),
          orientationLock: Value(settings.orientationLock),
          libraryGrouping: Value(settings.libraryGrouping),
          localeOverride: Value(settings.localeOverride),
          maxConcurrentDownloads: Value(settings.maxConcurrentDownloads),
          resumePlayback: Value(settings.resumePlayback),
          crossfade: Value(settings.crossfade),
          normalizeVolume: Value(settings.normalizeVolume),
          normalizationLevel: Value(settings.normalizationLevel),
          hideIncompatibleRemoteFiles: Value(
            settings.hideIncompatibleRemoteFiles,
          ),
          crashlyticsEnabled: Value(settings.crashlyticsEnabled),
          crashlyticsPrompted: Value(settings.crashlyticsPrompted),
          autoRegenerateMoodPlaylists: Value(
            settings.autoRegenerateMoodPlaylists,
          ),
          streamingQuality: Value(settings.streamingQuality),
          downloadQuality: Value(settings.downloadQuality),
          downloadOverWifiOnly: Value(settings.downloadOverWifiOnly),
          downloadNotificationsEnabled: Value(
            settings.downloadNotificationsEnabled,
          ),
          downloadNotificationStyle: Value(settings.downloadNotificationStyle),
          rssAutoCheckEnabled: Value(settings.rssAutoCheckEnabled),
          rssCheckInterval: Value(settings.rssCheckInterval),
          rssNotifyNewEpisodesEnabled: Value(
            settings.rssNotifyNewEpisodesEnabled,
          ),
          rssAutoDownloadNewEpisodesEnabled: Value(
            settings.rssAutoDownloadNewEpisodesEnabled,
          ),
          rssPreferSkipRewindControls: Value(
            settings.rssPreferSkipRewindControls,
          ),
          deleteCompletedPodcastDownloads: Value(
            settings.deleteCompletedPodcastDownloads,
          ),
          autoOffloadDuration: Value(settings.autoOffloadDuration),
          downloadStorageLimit: Value(settings.downloadStorageLimit),
          offlineOnlyWhenNoWifi: Value(settings.offlineOnlyWhenNoWifi),
          offlineOnlyDuration: Value(settings.offlineOnlyDuration),
          offlineOnlyExpiresAtMs: Value(settings.offlineOnlyExpiresAtMs),
          lastFmEnabled: Value(settings.lastFmEnabled),
          listenBrainzEnabled: Value(settings.listenBrainzEnabled),
          scrobblePodcasts: Value(settings.scrobblePodcasts),
          scrobbleWifiOnly: Value(settings.scrobbleWifiOnly),
          equalizerEnabled: Value(settings.equalizerEnabled),
          equalizerPreset: Value(settings.equalizerPreset),
          equalizerBands: Value(
            AudioEqualizerService.bandsToJson(settings.equalizerBands),
          ),
          bassBoost: Value(settings.bassBoost),
          trebleBoost: Value(settings.trebleBoost),
          customEqualizerPresets: Value(
            AudioEqualizerService.customPresetsToJson(
              settings.customEqualizerPresets,
            ),
          ),
        ),
      );
      return Success(settings);
    } on Object catch (error) {
      return ErrorResult(DatabaseFailure(error.toString()));
    }
  }
}
