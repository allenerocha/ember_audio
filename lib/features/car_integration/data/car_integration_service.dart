// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:audio_service/audio_service.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:ember_audio/core/database/app_database.dart' show AppDatabase;
import 'package:ember_audio/core/di/injection.dart';
import 'package:ember_audio/core/domain/entities.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/theme/app_theme.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:ember_audio/features/library/domain/repositories/library_repository.dart';
import 'package:ember_audio/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:ember_audio/features/rss_feeds/domain/repositories/rss_feed_repository.dart';
import 'package:ember_audio/features/settings/domain/repositories/settings_repository.dart';
import 'package:ember_audio/features/player/data/media_kit_audio_handler.dart';
import 'package:ember_audio/features/player/data/playback_origin_store.dart';
import 'package:ember_audio/features/car_integration/data/car_play_localization.dart';
import 'package:ember_audio/features/assistant/data/assistant_media_search_service.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

/// Bridges library, playlist, RSS feed hierarchy, and layout settings into native iOS CarPlay.
///
/// Android Auto browsing is provided by `audio_service` / MediaBrowser.
@lazySingleton
class CarIntegrationService {
  /// Creates the car integration service.
  CarIntegrationService(
    this._libraryRepository,
    this._playlistRepository,
    this._rssFeedRepository,
    this._settingsRepository,
    this._audioHandler, [
    this._assistantMediaSearchService,
  ]) {
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  final LibraryRepository _libraryRepository;
  final PlaylistRepository _playlistRepository;
  final RssFeedRepository _rssFeedRepository;
  final SettingsRepository _settingsRepository;
  final MediaKitAudioHandler _audioHandler;
  final AssistantMediaSearchService? _assistantMediaSearchService;

  AssistantMediaSearchService? get _searchService =>
      _assistantMediaSearchService ?? _audioHandler.assistantMediaSearchService;

  static const MethodChannel _channel = MethodChannel(
    'com.emberaudio.ember/carplay',
  );

  StreamSubscription<List<Track>>? _librarySub;
  StreamSubscription<List<Playlist>>? _playlistSub;
  StreamSubscription<List<RssFeed>>? _rssSub;
  StreamSubscription<dynamic>? _settingsSub;
  StreamSubscription<PlaybackState>? _playbackStateSub;
  StreamSubscription<List<Track>>? _queueSub;
  StreamSubscription<Track?>? _currentTrackSub;
  Timer? _syncDebounceTimer;
  Timer? _queueDebounceTimer;
  bool? _lastShuffleEnabled;
  String? _lastRepeatMode;
  bool _isCarPlayConnected = false;

  List<Track> _tracks = [];
  List<Playlist> _playlists = [];
  List<RssFeed> _rssFeeds = [];
  PlayerSettingsEntity? _settings;
  AppThemePalette _palette = AppThemePalette.of(.ember);
  final Map<String, String> _fileYearCache = {};

  void _scheduleSyncCarData() {
    _syncDebounceTimer?.cancel();
    _syncDebounceTimer = Timer(const Duration(milliseconds: 1000), () {
      unawaited(_syncCarData());
    });
  }

  void _scheduleSyncQueue() {
    _queueDebounceTimer?.cancel();
    _queueDebounceTimer = Timer(const Duration(milliseconds: 50), () {
      unawaited(_syncQueue());
    });
  }

  /// Initializes CarPlay listeners and syncs lightweight playback state to iOS.
  ///
  /// Heavy library/playlist/RSS subscriptions (which load the entire track
  /// catalog into memory) are deferred until a CarPlay scene is actually
  /// connected so non-CarPlay playback is not impacted on large libraries.
  Future<void> initialize() async {
    if (!Platform.isIOS) {
      return;
    }

    final settingsResult = await _settingsRepository.getSettings();
    settingsResult.fold(
      onFailure: (_) {},
      onSuccess: (s) {
        _settings = s;
      },
    );
    // Listen to settings changes to keep CarPlay UI in sync with locale changes.
    // Shuffle and repeat state updates are driven by _audioHandler.playbackState
    // (which also observes settings) so CarPlay has a single source of truth.
    _settingsSub = _settingsRepository.watchSettings().listen((settings) {
      final localeChanged =
          _settings?.localeOverride != settings.localeOverride;
      _settings = settings;
      if (localeChanged && _isCarPlayConnected) {
        _scheduleSyncCarData();
      }
    });

    _playbackStateSub = _audioHandler.playbackState.listen((state) {
      unawaited(_syncPlayerState(state));
    });

    _queueSub = _audioHandler.trackQueueSubject.listen((_) {
      if (_isCarPlayConnected) {
        _scheduleSyncQueue();
      }
    });

    _currentTrackSub = _audioHandler.currentTrackSubject.listen((_) {
      if (_isCarPlayConnected) {
        _scheduleSyncQueue();
      }
    });

    unawaited(_syncPlayerState(_audioHandler.playbackState.value));

    try {
      final connected =
          await _channel.invokeMethod<bool>('isCarPlayConnected') ?? false;
      CrashlyticsService.log(
        '[CarPlayDart] initialize: isCarPlayConnected=$connected, '
        'lifecycle=${CrashlyticsService.currentLifecycleState()}',
      );
      if (connected) {
        _startCarPlayDataSync();
      }
    } on MissingPluginException catch (_) {
      // Ignored in test environment
    } on PlatformException catch (_) {
      // Ignored
    } catch (_) {
      // Ignored
    }
  }

  /// Starts full library/playlist/RSS sync when a CarPlay scene connects.
  void _startCarPlayDataSync() {
    if (_isCarPlayConnected && _librarySub != null) {
      return;
    }
    _isCarPlayConnected = true;

    _librarySub?.cancel();
    _librarySub = _libraryRepository.watchTracks().listen((tracks) {
      final changed = !_sameTrackIdentity(_tracks, tracks);
      _tracks = tracks;
      if (changed) {
        _scheduleSyncCarData();
      }
    });

    _playlistSub?.cancel();
    _playlistSub = _playlistRepository.watchPlaylists().listen((playlists) {
      final changed = !_samePlaylistIdentity(_playlists, playlists);
      _playlists = playlists;
      if (changed) {
        _scheduleSyncCarData();
      }
    });

    _rssSub?.cancel();
    _rssSub = _rssFeedRepository.watchSubscribedFeeds().listen((feeds) {
      final changed = !_sameRssIdentity(_rssFeeds, feeds);
      _rssFeeds = feeds;
      if (changed) {
        _scheduleSyncCarData();
      }
    });

    _syncDebounceTimer?.cancel();
    unawaited(_syncCarData());
    unawaited(_syncPlayerState(_audioHandler.playbackState.value));
    unawaited(_syncQueue());
  }

  /// Stops library/playlist/RSS watchers and releases cached catalog memory
  /// when the CarPlay scene disconnects.
  void _stopCarPlayDataSync() {
    _isCarPlayConnected = false;
    _syncDebounceTimer?.cancel();
    _queueDebounceTimer?.cancel();
    unawaited(_librarySub?.cancel());
    _librarySub = null;
    unawaited(_playlistSub?.cancel());
    _playlistSub = null;
    unawaited(_rssSub?.cancel());
    _rssSub = null;
    _tracks = [];
    _playlists = [];
    _rssFeeds = [];
  }

  static bool _sameTrackIdentity(List<Track> oldList, List<Track> newList) {
    if (oldList.length != newList.length) return false;
    for (var i = 0; i < oldList.length; i++) {
      if (oldList[i].id != newList[i].id ||
          oldList[i].title != newList[i].title ||
          oldList[i].artist != newList[i].artist ||
          oldList[i].albumArtist != newList[i].albumArtist ||
          oldList[i].album != newList[i].album ||
          oldList[i].isExplicit != newList[i].isExplicit) {
        return false;
      }
    }
    return true;
  }

  static bool _samePlaylistIdentity(
    List<Playlist> oldList,
    List<Playlist> newList,
  ) {
    if (oldList.length != newList.length) return false;
    for (var i = 0; i < oldList.length; i++) {
      if (oldList[i].id != newList[i].id ||
          oldList[i].name != newList[i].name ||
          oldList[i].trackCount != newList[i].trackCount ||
          oldList[i].updatedAt != newList[i].updatedAt) {
        return false;
      }
    }
    return true;
  }

  static bool _sameRssIdentity(List<RssFeed> oldList, List<RssFeed> newList) {
    if (oldList.length != newList.length) return false;
    for (var i = 0; i < oldList.length; i++) {
      if (oldList[i].id != newList[i].id ||
          oldList[i].title != newList[i].title ||
          oldList[i].episodeCount != newList[i].episodeCount) {
        return false;
      }
    }
    return true;
  }

  /// Applies [palette] and refreshes car templates if CarPlay is connected.
  Future<void> applyTheme(AppThemePalette palette) async {
    _palette = palette;
    if (_isCarPlayConnected) {
      await _syncCarData();
    }
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'playTrackQueue':
        final args = call.arguments as Map<dynamic, dynamic>?;
        final trackMaps = (args?['tracks'] as List<dynamic>?) ?? [];
        final startIndex = (args?['startIndex'] as int?) ?? 0;
        final tracksToPlay = _parseTrackMaps(trackMaps);
        if (tracksToPlay.isNotEmpty) {
          final firstIdx = startIndex.clamp(0, tracksToPlay.length - 1);
          final firstTrack = tracksToPlay[firstIdx];
          CrashlyticsService.log(
            '[CarPlayDart] playTrackQueue: count=${tracksToPlay.length}, '
            'startIndex=$startIndex, firstTrackId=${firstTrack.id}, '
            'firstIsRemote=${firstTrack.isRemote}, '
            'lifecycle=${CrashlyticsService.currentLifecycleState()}',
          );
          await _audioHandler.setTrackQueue(
            tracksToPlay,
            startIndex: startIndex,
          );
          await _audioHandler.play();
        }
        break;

      case 'skipToQueueItem':
        final args = call.arguments as Map<dynamic, dynamic>?;
        final index = (args?['index'] as int?) ?? 0;
        await _audioHandler.skipToQueueItem(index);
        break;

      case 'playPlaylist':
        final args = call.arguments as Map<dynamic, dynamic>?;
        final playlistId = args?['playlistId'] as String?;
        final shuffle = (args?['shuffle'] as bool?) ?? false;
        if (playlistId != null) {
          final result = await _playlistRepository.getPlaylistTracks(
            playlistId,
          );
          await result.fold(
            onFailure: (_) async {},
            onSuccess: (tracks) async {
              if (tracks.isNotEmpty) {
                CrashlyticsService.log(
                  '[CarPlayDart] playPlaylist: playlistId=$playlistId, '
                  'count=${tracks.length}, shuffle=$shuffle, '
                  'remoteCount=${tracks.where((t) => t.isRemote).length}, '
                  'lifecycle=${CrashlyticsService.currentLifecycleState()}',
                );
                if (shuffle) {
                  final shuffled = List<Track>.from(tracks)..shuffle();
                  await _audioHandler.setShuffleMode(
                    AudioServiceShuffleMode.all,
                  );
                  await _audioHandler.setTrackQueue(shuffled);
                } else {
                  await _audioHandler.setShuffleMode(
                    AudioServiceShuffleMode.none,
                  );
                  await _audioHandler.setTrackQueue(tracks);
                }
                final playlistName = _playlists
                    .where((p) => p.id == playlistId)
                    .map((p) => p.name)
                    .firstOrNull;
                unawaited(
                  PlaybackOriginStore.shared.save(
                    PlaybackOrigin(
                      playlistId: playlistId,
                      playlistName: playlistName,
                    ),
                  ),
                );
                await _audioHandler.play();
                await _syncPlayerState(_audioHandler.playbackState.value);
              }
            },
          );
        }
        break;

      case 'playAlbum':
        final args = call.arguments as Map<dynamic, dynamic>?;
        final albumId = args?['albumId'] as String?;
        final shuffle = (args?['shuffle'] as bool?) ?? false;
        if (albumId != null) {
          final albumTracks =
              _tracks
                  .where(
                    (t) =>
                        (t.albumId ?? t.album) == albumId || t.album == albumId,
                  )
                  .toList()
                ..sort(_compareAlbumTracks);
          if (albumTracks.isNotEmpty) {
            CrashlyticsService.log(
              '[CarPlayDart] playAlbum: albumId=$albumId, '
              'count=${albumTracks.length}, shuffle=$shuffle, '
              'remoteCount=${albumTracks.where((t) => t.isRemote).length}, '
              'lifecycle=${CrashlyticsService.currentLifecycleState()}',
            );
            if (shuffle) {
              final shuffled = List<Track>.from(albumTracks)..shuffle();
              await _audioHandler.setShuffleMode(AudioServiceShuffleMode.all);
              await _audioHandler.setTrackQueue(shuffled);
            } else {
              await _audioHandler.setShuffleMode(AudioServiceShuffleMode.none);
              await _audioHandler.setTrackQueue(albumTracks);
            }
            final first = albumTracks.first;
            unawaited(
              PlaybackOriginStore.shared.save(
                PlaybackOrigin(
                  albumArtistKey: first.artistId ?? _albumArtistLabel(first),
                  albumKey: first.albumId ?? first.album,
                ),
              ),
            );
            await _audioHandler.play();
            await _syncPlayerState(_audioHandler.playbackState.value);
          }
        }
        break;

      case 'playArtist':
        final args = call.arguments as Map<dynamic, dynamic>?;
        final artistName = args?['artistName'] as String?;
        final shuffle = (args?['shuffle'] as bool?) ?? false;
        if (artistName != null) {
          final artistTracks = _tracks
              .where((t) => _albumArtistLabel(t) == artistName)
              .toList();
          if (artistTracks.isNotEmpty) {
            CrashlyticsService.log(
              '[CarPlayDart] playArtist: count=${artistTracks.length}, '
              'shuffle=$shuffle, '
              'remoteCount=${artistTracks.where((t) => t.isRemote).length}, '
              'lifecycle=${CrashlyticsService.currentLifecycleState()}',
            );
            if (shuffle) {
              final shuffled = List<Track>.from(artistTracks)..shuffle();
              await _audioHandler.setShuffleMode(AudioServiceShuffleMode.all);
              await _audioHandler.setTrackQueue(shuffled);
            } else {
              await _audioHandler.setShuffleMode(AudioServiceShuffleMode.none);
              await _audioHandler.setTrackQueue(artistTracks);
            }
            unawaited(
              PlaybackOriginStore.shared.save(
                PlaybackOrigin(artistKey: artistName),
              ),
            );
            await _audioHandler.play();
            await _syncPlayerState(_audioHandler.playbackState.value);
          }
        }
        break;

      case 'playRssEpisode':
        final args = call.arguments as Map<dynamic, dynamic>?;
        final audioUrl = args?['audioUrl'] as String?;
        final title = args?['title'] as String? ?? 'Podcast Episode';
        final episodeId = args?['episodeId'] as String? ?? '';
        final durationMs = (args?['durationMs'] as int?) ?? 0;
        if (audioUrl != null && audioUrl.isNotEmpty) {
          Track? matchedTrack;
          for (final feed in _rssFeeds) {
            for (final ep in feed.episodes) {
              if ((episodeId.isNotEmpty && ep.id == episodeId) ||
                  ep.audioUrl == audioUrl) {
                matchedTrack = ep.toTrack(feed);
                break;
              }
            }
            if (matchedTrack != null) break;
          }

          final episodeTrack =
              matchedTrack ??
              Track(
                id: episodeId.isEmpty ? audioUrl : episodeId,
                path: audioUrl,
                title: title,
                artist: 'Podcast',
                album: 'RSS Feed',
                durationMs: durationMs,
                format: 'audio/mpeg',
                source: TrackSource.remote,
                createdAt: DateTime.now(),
              );
          await _audioHandler.setTrackQueue([episodeTrack]);
          unawaited(PlaybackOriginStore.shared.save(const PlaybackOrigin()));
          await _audioHandler.play();
        }
        break;

      case 'toggleShuffle':
        final currentShuffle =
            _audioHandler.playbackState.value.shuffleMode ==
            AudioServiceShuffleMode.all;
        await _audioHandler.setShuffleMode(
          currentShuffle
              ? AudioServiceShuffleMode.none
              : AudioServiceShuffleMode.all,
        );
        await _syncPlayerState(_audioHandler.playbackState.value);
        break;

      case 'toggleRepeat':
        final currentRepeat = _audioHandler.playbackState.value.repeatMode;
        final nextRepeat = switch (currentRepeat) {
          AudioServiceRepeatMode.none => AudioServiceRepeatMode.all,
          AudioServiceRepeatMode.all => AudioServiceRepeatMode.one,
          _ => AudioServiceRepeatMode.none,
        };
        await _audioHandler.setRepeatMode(nextRepeat);
        await _syncPlayerState(_audioHandler.playbackState.value);
        break;

      case 'pausePlayback':
        await _audioHandler.pause();
        await _syncPlayerState(_audioHandler.playbackState.value);
        return true;

      case 'carPlayConnected':
        CrashlyticsService.log(
          '[CarPlayDart] carPlayConnected received '
          '(lifecycle=${CrashlyticsService.currentLifecycleState()})',
        );
        _startCarPlayDataSync();
        return true;

      case 'carPlayDisconnected':
        CrashlyticsService.log(
          '[CarPlayDart] carPlayDisconnected received '
          '(lifecycle=${CrashlyticsService.currentLifecycleState()})',
        );
        _stopCarPlayDataSync();
        await _audioHandler.handleCarPlayDisconnected();
        await _syncPlayerState(_audioHandler.playbackState.value);
        return true;

      case 'resumePlayback':
        final current = _audioHandler.currentTrack;
        CrashlyticsService.log(
          '[CarPlayDart] resumePlayback: currentTrackId=${current?.id}, '
          'isRemote=${current?.isRemote}, '
          'lifecycle=${CrashlyticsService.currentLifecycleState()}',
        );
        await _audioHandler.play();
        await _syncPlayerState(_audioHandler.playbackState.value);
        return true;

      case 'playFromVoiceSearch':
        final args = call.arguments as Map<dynamic, dynamic>?;
        final query = (args?['query'] as String?) ?? '';
        if (query.trim().isEmpty) return false;
        final searchService = _searchService;
        if (searchService != null) {
          return await searchService.playFromSearch(query: query);
        }
        return false;
    }
  }

  static int _compareAlbumTracks(Track a, Track b) {
    final discCmp = (a.discNumber ?? 1).compareTo(b.discNumber ?? 1);
    if (discCmp != 0) return discCmp;
    final trackCmp = (a.trackNumber ?? 999).compareTo(b.trackNumber ?? 999);
    if (trackCmp != 0) return trackCmp;
    return a.title.toLowerCase().compareTo(b.title.toLowerCase());
  }

  /// Artist label used to group the CarPlay Artists tab.
  ///
  /// Mirrors the in-app library grouping, which keys on album artist so that
  /// featured/compilation tracks roll up under the album's primary artist
  /// instead of creating a separate artist entry per track artist.
  static String _albumArtistLabel(Track track) {
    final albumArtist = track.effectiveAlbumArtist;
    return albumArtist.isEmpty ? 'Unknown Artist' : albumArtist;
  }

  Future<void> _syncPlayerState(PlaybackState state) async {
    final shuffleEnabled = state.shuffleMode == AudioServiceShuffleMode.all;
    final repeatMode = switch (state.repeatMode) {
      AudioServiceRepeatMode.one => 'one',
      AudioServiceRepeatMode.all => 'all',
      _ => 'off',
    };
    await _sendPlayerStateUpdate(
      shuffleEnabled: shuffleEnabled,
      repeatMode: repeatMode,
    );
  }

  Future<void> _sendPlayerStateUpdate({
    required bool shuffleEnabled,
    required String repeatMode,
  }) async {
    if (!Platform.isIOS) return;

    if (_lastShuffleEnabled == shuffleEnabled &&
        _lastRepeatMode == repeatMode) {
      return;
    }
    _lastShuffleEnabled = shuffleEnabled;
    _lastRepeatMode = repeatMode;

    try {
      await _channel.invokeMethod('updatePlayerState', {
        'shuffleEnabled': shuffleEnabled,
        'repeatMode': repeatMode,
      });
    } on MissingPluginException catch (_) {
      // Ignored
    } on PlatformException catch (_) {
      // Ignored
    } catch (_) {
      // Ignored
    }
  }

  List<Track> _parseTrackMaps(List<dynamic> trackMaps) {
    final parsed = <Track>[];
    for (final raw in trackMaps) {
      if (raw is Map) {
        final id = raw['id'] as String?;
        if (id != null) {
          final found = _tracks.firstWhere(
            (t) => t.id == id,
            orElse: () => Track(
              id: id,
              title: (raw['title'] as String?) ?? 'Unknown Title',
              artist: (raw['artist'] as String?) ?? '',
              album: (raw['album'] as String?) ?? '',
              durationMs: (raw['durationMs'] as int?) ?? 0,
              path: '',
              format: '',
              source: TrackSource.local,
              createdAt: DateTime.now(),
            ),
          );
          parsed.add(found);
        }
      }
    }
    return parsed;
  }

  Future<void> _syncCarData() async {
    if (!Platform.isIOS) return;

    // Group tracks by Artists and Albums for CarPlay hierarchy
    final artistMap = <String, Map<String, List<Track>>>{};
    final albumMap = <String, List<Track>>{};

    for (final track in _tracks) {
      final artist = _albumArtistLabel(track);
      final album = track.album.isEmpty ? 'Unknown Album' : track.album;
      final albumKey = track.albumId ?? album;

      artistMap.putIfAbsent(artist, () => {});
      artistMap[artist]!.putIfAbsent(albumKey, () => []);
      artistMap[artist]![albumKey]!.add(track);

      albumMap.putIfAbsent(albumKey, () => []);
      albumMap[albumKey]!.add(track);
    }

    String findArtwork(List<Track> tracks) {
      for (final t in tracks) {
        final art =
            t.smallArtworkPath ??
            t.mediumArtworkPath ??
            t.artworkPath ??
            t.largeArtworkPath;
        if (art != null && art.isNotEmpty) return art;
      }
      return '';
    }

    // CarPlay template limits display items to CPListTemplate.maximumItemCount (typically capped at 500).
    // Avoid serializing tens of thousands of tracks, artists, and albums across the platform channel.
    const maxCarPlayItems = 500;
    const maxAlbumTracks = 100;
    const maxArtistAlbums = 50;

    final carPlayTracks = _tracks.length > maxCarPlayItems
        ? _tracks.take(maxCarPlayItems).toList()
        : _tracks;

    final relevantTrackIds = <String>{};
    for (final t in carPlayTracks) {
      relevantTrackIds.add(t.id);
    }
    for (final entry in albumMap.entries.take(maxCarPlayItems)) {
      if (entry.value.isNotEmpty) {
        relevantTrackIds.add(entry.value.first.id);
      }
    }

    // Resolve album release years from track_tags DB or file headers (scoped to relevant tracks)
    final yearMap = <String, String>{};
    if (getIt.isRegistered<AppDatabase>() && relevantTrackIds.isNotEmpty) {
      try {
        final db = getIt<AppDatabase>();
        final idList = relevantTrackIds.toList();
        final yearRegex = RegExp(r'\b(19\d{2}|20\d{2})\b');
        for (var i = 0; i < idList.length; i += 500) {
          final chunk = idList.sublist(i, math.min(i + 500, idList.length));
          final placeholders = List.filled(chunk.length, '?').join(',');
          final rows = await db
              .customSelect(
                "SELECT track_id, value FROM track_tags WHERE track_id IN ($placeholders) AND tag_type_id IN ('YEAR', 'DATE', 'ORIGINALYEAR', 'ORIGINALDATE', 'RELEASEDATE')",
                variables: chunk.map((id) => Variable.withString(id)).toList(),
              )
              .get();
          for (final row in rows) {
            final tid = row.read<String>('track_id');
            if (yearMap.containsKey(tid)) continue;
            final rawVal = row.read<String>('value');
            final match = yearRegex.firstMatch(rawVal);
            if (match != null) {
              yearMap[tid] = match.group(1)!;
            }
          }
        }
      } catch (_) {}
    }

    String resolveAlbumYear(List<Track> albumTracks) {
      for (final t in albumTracks) {
        if (yearMap.containsKey(t.id)) {
          return yearMap[t.id]!;
        }
      }
      for (final t in albumTracks) {
        if (_fileYearCache.containsKey(t.path)) {
          return _fileYearCache[t.path]!;
        }
        if (t.path.isNotEmpty &&
            !t.path.startsWith('remote://') &&
            !t.path.startsWith('http://') &&
            !t.path.startsWith('https://') &&
            File(t.path).existsSync()) {
          try {
            final meta = readMetadata(File(t.path), getImage: false);
            if (meta.year != null) {
              final y = meta.year!.year.toString();
              _fileYearCache[t.path] = y;
              return y;
            }
          } catch (_) {}
        }
      }
      return '';
    }

    String resolveAlbumGenre(List<Track> albumTracks) {
      for (final t in albumTracks) {
        if (t.genres.isNotEmpty && t.genres.first.trim().isNotEmpty) {
          return t.genres.first.trim();
        }
        if (t.genre != null && t.genre!.trim().isNotEmpty) {
          return t.genre!.trim();
        }
      }
      return '';
    }

    final artistPictureMap = <String, String>{};
    try {
      final artistOverviewsResult = await _libraryRepository
          .getArtistOverviews();
      artistOverviewsResult.fold(
        onFailure: (_) {},
        onSuccess: (overviews) {
          for (final o in overviews) {
            if (o.picturePath != null && o.picturePath!.isNotEmpty) {
              artistPictureMap[o.name.toLowerCase()] = o.picturePath!;
            }
          }
        },
      );
    } catch (_) {}

    final artistsPayload = <Map<String, dynamic>>[];
    for (final entry in artistMap.entries.take(maxCarPlayItems)) {
      final artistName = entry.key;
      final albumsPayload = <Map<String, dynamic>>[];

      for (final albumEntry in entry.value.entries.take(maxArtistAlbums)) {
        final albumTracks = List<Track>.from(albumEntry.value)
          ..sort(_compareAlbumTracks);
        final albumTitle = albumTracks.first.album.isEmpty
            ? 'Unknown Album'
            : albumTracks.first.album;
        final albumGenre = resolveAlbumGenre(albumTracks);
        final albumYear = resolveAlbumYear(albumTracks);
        albumsPayload.add({
          'id': albumEntry.key,
          'title': albumTitle,
          'artist': artistName,
          'genre': albumGenre,
          'year': albumYear,
          'artworkPath': findArtwork(albumTracks),
          'tracks': albumTracks
              .take(maxAlbumTracks)
              .map((t) => _trackToMap(t, yearMap[t.id] ?? albumYear))
              .toList(),
        });
      }

      final allArtistTracks = entry.value.values
          .expand((element) => element)
          .toList();
      final artistPic = artistPictureMap[artistName.toLowerCase()];
      artistsPayload.add({
        'name': artistName,
        'artworkPath': (artistPic != null && artistPic.isNotEmpty)
            ? artistPic
            : findArtwork(allArtistTracks),
        'albums': albumsPayload,
      });
    }

    final albumsPayload = <Map<String, dynamic>>[];
    for (final entry in albumMap.entries.take(maxCarPlayItems)) {
      final albumTracks = List<Track>.from(entry.value)
        ..sort(_compareAlbumTracks);
      final albumTitle = albumTracks.first.album.isEmpty
          ? 'Unknown Album'
          : albumTracks.first.album;
      final artistName = _albumArtistLabel(albumTracks.first);
      final albumGenre = resolveAlbumGenre(albumTracks);
      final albumYear = resolveAlbumYear(albumTracks);
      albumsPayload.add({
        'id': entry.key,
        'title': albumTitle,
        'artist': artistName,
        'genre': albumGenre,
        'year': albumYear,
        'artworkPath': findArtwork(albumTracks),
        'tracks': albumTracks
            .take(maxAlbumTracks)
            .map((t) => _trackToMap(t, yearMap[t.id] ?? albumYear))
            .toList(),
      });
    }

    // Playlists with track listings
    final docsPath = await AppPathResolver.getDocsPath();
    final playlistsPayload = <Map<String, dynamic>>[];
    for (final playlist in _playlists) {
      final result = await _playlistRepository.getPlaylistTracks(playlist.id);
      final tracks = result.fold(
        onFailure: (_) => <Track>[],
        onSuccess: (t) => t,
      );
      final customCoverFile = File('$docsPath/playlists/${playlist.id}.jpg');
      final String playlistArt;
      if (customCoverFile.existsSync() && customCoverFile.lengthSync() > 0) {
        playlistArt = customCoverFile.path;
      } else {
        playlistArt = findArtwork(tracks);
      }
      playlistsPayload.add({
        'id': playlist.id,
        'name': playlist.name,
        'trackCount': playlist.trackCount,
        'artworkPath': playlistArt,
        'tracks': tracks.map((t) => _trackToMap(t, yearMap[t.id])).toList(),
      });
    }

    // RSS feeds with episode listings (capped to top 24 for CarPlay template limit)
    final rssFeedsPayload = <Map<String, dynamic>>[];
    for (final feed in _rssFeeds) {
      List<RssEpisode> episodes = feed.episodes;
      if (episodes.isEmpty) {
        final epRes = await _rssFeedRepository.getEpisodesForFeed(
          feed.id,
          limit: 24,
        );
        episodes = epRes.fold(
          onFailure: (_) => const [],
          onSuccess: (eps) => eps,
        );
      }
      rssFeedsPayload.add({
        'id': feed.id,
        'title': feed.title,
        'author': feed.author ?? '',
        'imageUrl': feed.imageUrl ?? '',
        'episodeCount': feed.episodeCount,
        'episodes': episodes
            .take(24)
            .map(
              (ep) => {
                'id': ep.id,
                'title': ep.title,
                'audioUrl': ep.audioUrl,
                'durationMs': ep.durationMs,
                'imageUrl': ep.imageUrl ?? feed.imageUrl ?? '',
                'pubDate': ep.pubDate != null
                    ? '${ep.pubDate!.year}-${ep.pubDate!.month.toString().padLeft(2, '0')}-${ep.pubDate!.day.toString().padLeft(2, '0')}'
                    : '',
              },
            )
            .toList(),
      });
    }

    final layoutModeStr = _settings?.layoutMode == LayoutMode.tile
        ? 'grid'
        : 'list';

    final payload = <String, dynamic>{
      'themeLabel': _palette.displayName,
      'primaryHex': _palette.primaryHex,
      'layoutMode': layoutModeStr,
      'artists': artistsPayload,
      'albums': albumsPayload,
      'tracks': carPlayTracks
          .map((t) => _trackToMap(t, yearMap[t.id]))
          .toList(),
      'playlists': playlistsPayload,
      'rssFeeds': rssFeedsPayload,
      'strings': CarPlayLocalization.resolve(_settings?.localeOverride),
    };

    try {
      await _channel.invokeMethod('updateCarData', payload);
    } on MissingPluginException catch (_) {
      // Ignored in test environment
    } on PlatformException catch (_) {
      // Session not ready
    }
  }

  Map<String, dynamic> _trackToMap(Track track, [String? year]) {
    final artwork =
        track.smallArtworkPath ??
        track.mediumArtworkPath ??
        track.artworkPath ??
        track.largeArtworkPath ??
        '';
    final genreStr =
        track.genre ?? (track.genres.isNotEmpty ? track.genres.first : '');
    return {
      'id': track.id,
      'title': track.title,
      'artist': track.artist,
      'albumArtist': track.effectiveAlbumArtist,
      'album': track.album,
      'genre': genreStr,
      'genres': track.genres,
      'year': year ?? '',
      'artistId': track.artistId,
      'albumId': track.albumId,
      'durationMs': track.durationMs,
      'isExplicit': track.isExplicit,
      'artworkPath': artwork,
    };
  }

  Future<void> _syncQueue() async {
    if (!Platform.isIOS) return;

    final queue = _audioHandler.trackQueue;
    final current = _audioHandler.currentTrack;
    final currentIndex = current != null
        ? queue.indexWhere((t) => t.id == current.id)
        : -1;

    final queuePayload = queue.map(_trackToMap).toList();

    try {
      await _channel.invokeMethod('updateQueue', {
        'queue': queuePayload,
        'currentIndex': currentIndex,
      });
    } on MissingPluginException catch (_) {
      // Ignored in test environment
    } on PlatformException catch (_) {
      // Session not ready
    } catch (_) {
      // Ignored
    }
  }

  /// Disposes subscriptions.
  Future<void> dispose() async {
    _isCarPlayConnected = false;
    _tracks = [];
    _playlists = [];
    _rssFeeds = [];
    _syncDebounceTimer?.cancel();
    _queueDebounceTimer?.cancel();
    _lastShuffleEnabled = null;
    _lastRepeatMode = null;
    await _librarySub?.cancel();
    await _playlistSub?.cancel();
    await _rssSub?.cancel();
    await _settingsSub?.cancel();
    await _playbackStateSub?.cancel();
    await _queueSub?.cancel();
    await _currentTrackSub?.cancel();
  }
}
