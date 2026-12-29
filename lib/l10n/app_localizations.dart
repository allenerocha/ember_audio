import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('en', 'US'),
    Locale('en', 'CA'),
    Locale('es'),
    Locale('es', 'US'),
    Locale('es', 'MX'),
    Locale('fr'),
    Locale('fr', 'CA'),
    Locale('de'),
    Locale('de', 'DE'),
    Locale('ja'),
    Locale('ja', 'JP'),
    Locale('ru'),
    Locale('zh'),
    Locale('zh', 'CN'),
    Locale('zh', 'TW'),
    Locale('zh', 'HK'),
    Locale('ko'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Ember'**
  String get appTitle;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @tabMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get tabMusic;

  /// No description provided for @tabRssFeeds.
  ///
  /// In en, this message translates to:
  /// **'RSS Feeds'**
  String get tabRssFeeds;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navPlaylists.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get navPlaylists;

  /// No description provided for @navRemote.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get navRemote;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @nowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Now Playing'**
  String get nowPlaying;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @skipNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get skipNext;

  /// No description provided for @skipPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get skipPrevious;

  /// No description provided for @shuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get shuffle;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @queue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get queue;

  /// No description provided for @emptyLibrary.
  ///
  /// In en, this message translates to:
  /// **'No tracks yet. Import media or download from remote server.'**
  String get emptyLibrary;

  /// No description provided for @importMedia.
  ///
  /// In en, this message translates to:
  /// **'Import media'**
  String get importMedia;

  /// No description provided for @scanLibrary.
  ///
  /// In en, this message translates to:
  /// **'Scan library'**
  String get scanLibrary;

  /// No description provided for @unknownArtist.
  ///
  /// In en, this message translates to:
  /// **'Unknown artist'**
  String get unknownArtist;

  /// No description provided for @unknownAlbum.
  ///
  /// In en, this message translates to:
  /// **'Unknown album'**
  String get unknownAlbum;

  /// No description provided for @unknownTitle.
  ///
  /// In en, this message translates to:
  /// **'Unknown title'**
  String get unknownTitle;

  /// No description provided for @artists.
  ///
  /// In en, this message translates to:
  /// **'Artists'**
  String get artists;

  /// No description provided for @albums.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get albums;

  /// No description provided for @appearsOn.
  ///
  /// In en, this message translates to:
  /// **'Appears On'**
  String get appearsOn;

  /// No description provided for @songs.
  ///
  /// In en, this message translates to:
  /// **'Songs'**
  String get songs;

  /// No description provided for @artistCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 artist} other{{count} artists}}'**
  String artistCount(int count);

  /// No description provided for @albumCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 album} other{{count} albums}}'**
  String albumCount(int count);

  /// No description provided for @songCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 song} other{{count} songs}}'**
  String songCount(int count);

  /// No description provided for @createPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Create playlist'**
  String get createPlaylist;

  /// No description provided for @generateMoodPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Generate mood-based playlist'**
  String get generateMoodPlaylist;

  /// No description provided for @importRemotePlaylist.
  ///
  /// In en, this message translates to:
  /// **'Import from server'**
  String get importRemotePlaylist;

  /// No description provided for @selectServer.
  ///
  /// In en, this message translates to:
  /// **'Select server'**
  String get selectServer;

  /// No description provided for @noRemotePlaylistsFound.
  ///
  /// In en, this message translates to:
  /// **'No playlists found on this server.'**
  String get noRemotePlaylistsFound;

  /// No description provided for @noRemoteServersConfigured.
  ///
  /// In en, this message translates to:
  /// **'No remote servers configured.'**
  String get noRemoteServersConfigured;

  /// No description provided for @configureServerInRemote.
  ///
  /// In en, this message translates to:
  /// **'Add a server in the Remote tab to import playlists.'**
  String get configureServerInRemote;

  /// No description provided for @importPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Import playlist'**
  String get importPlaylist;

  /// No description provided for @importingPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Importing playlist...'**
  String get importingPlaylist;

  /// No description provided for @importedPlaylistSuccess.
  ///
  /// In en, this message translates to:
  /// **'Imported playlist \"{name}\" ({count, plural, =1{1 track} other{{count} tracks}})'**
  String importedPlaylistSuccess(String name, int count);

  /// No description provided for @selectMood.
  ///
  /// In en, this message translates to:
  /// **'Select mood'**
  String get selectMood;

  /// No description provided for @regeneratePlaylist.
  ///
  /// In en, this message translates to:
  /// **'Regenerate playlist'**
  String get regeneratePlaylist;

  /// No description provided for @renamePlaylist.
  ///
  /// In en, this message translates to:
  /// **'Rename playlist'**
  String get renamePlaylist;

  /// No description provided for @deletePlaylist.
  ///
  /// In en, this message translates to:
  /// **'Delete playlist'**
  String get deletePlaylist;

  /// No description provided for @playlistName.
  ///
  /// In en, this message translates to:
  /// **'Playlist name'**
  String get playlistName;

  /// No description provided for @addToPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Add to playlist'**
  String get addToPlaylist;

  /// No description provided for @removeFromPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Remove from Playlist'**
  String get removeFromPlaylist;

  /// No description provided for @emptyPlaylist.
  ///
  /// In en, this message translates to:
  /// **'This playlist is empty.'**
  String get emptyPlaylist;

  /// No description provided for @remoteServers.
  ///
  /// In en, this message translates to:
  /// **'Remote servers'**
  String get remoteServers;

  /// No description provided for @addServer.
  ///
  /// In en, this message translates to:
  /// **'Add server'**
  String get addServer;

  /// No description provided for @serverType.
  ///
  /// In en, this message translates to:
  /// **'Server type'**
  String get serverType;

  /// No description provided for @token.
  ///
  /// In en, this message translates to:
  /// **'Token'**
  String get token;

  /// No description provided for @editServer.
  ///
  /// In en, this message translates to:
  /// **'Edit server'**
  String get editServer;

  /// No description provided for @host.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get host;

  /// No description provided for @port.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get port;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @remoteRoot.
  ///
  /// In en, this message translates to:
  /// **'Remote root'**
  String get remoteRoot;

  /// No description provided for @testConnection.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get testConnection;

  /// No description provided for @connectionSuccess.
  ///
  /// In en, this message translates to:
  /// **'Connected successfully'**
  String get connectionSuccess;

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get connectionFailed;

  /// No description provided for @browse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get browse;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @downloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloads;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @visualizer.
  ///
  /// In en, this message translates to:
  /// **'Visualizer'**
  String get visualizer;

  /// No description provided for @visualizerBars.
  ///
  /// In en, this message translates to:
  /// **'Bars'**
  String get visualizerBars;

  /// No description provided for @visualizerWaveform.
  ///
  /// In en, this message translates to:
  /// **'Waveform'**
  String get visualizerWaveform;

  /// No description provided for @visualizerCircular.
  ///
  /// In en, this message translates to:
  /// **'Circular'**
  String get visualizerCircular;

  /// No description provided for @visualizerAlbumArtBars.
  ///
  /// In en, this message translates to:
  /// **'Album Art Bars'**
  String get visualizerAlbumArtBars;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @colorScheme.
  ///
  /// In en, this message translates to:
  /// **'Color scheme'**
  String get colorScheme;

  /// No description provided for @playback.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get playback;

  /// Label for playback speed selector
  ///
  /// In en, this message translates to:
  /// **'Playback Speed'**
  String get playbackSpeed;

  /// No description provided for @streamingQuality.
  ///
  /// In en, this message translates to:
  /// **'Streaming Quality'**
  String get streamingQuality;

  /// No description provided for @downloadQuality.
  ///
  /// In en, this message translates to:
  /// **'Download Quality'**
  String get downloadQuality;

  /// No description provided for @audioQualityLow.
  ///
  /// In en, this message translates to:
  /// **'Low (96 kbps)'**
  String get audioQualityLow;

  /// No description provided for @audioQualityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium (160 kbps)'**
  String get audioQualityMedium;

  /// No description provided for @audioQualityHigh.
  ///
  /// In en, this message translates to:
  /// **'High (320 kbps)'**
  String get audioQualityHigh;

  /// No description provided for @audioQualityLossless.
  ///
  /// In en, this message translates to:
  /// **'Lossless'**
  String get audioQualityLossless;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGeneric;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this?'**
  String get confirmDelete;

  /// No description provided for @noServers.
  ///
  /// In en, this message translates to:
  /// **'No servers configured.'**
  String get noServers;

  /// No description provided for @downloadQueued.
  ///
  /// In en, this message translates to:
  /// **'Download queued'**
  String get downloadQueued;

  /// No description provided for @downloadComplete.
  ///
  /// In en, this message translates to:
  /// **'Download complete'**
  String get downloadComplete;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get downloadFailed;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @tracks.
  ///
  /// In en, this message translates to:
  /// **'Tracks'**
  String get tracks;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @resumePlayback.
  ///
  /// In en, this message translates to:
  /// **'Resume Playback'**
  String get resumePlayback;

  /// No description provided for @crossfade.
  ///
  /// In en, this message translates to:
  /// **'Crossfade'**
  String get crossfade;

  /// No description provided for @normalizeVolume.
  ///
  /// In en, this message translates to:
  /// **'Normalize Volume'**
  String get normalizeVolume;

  /// No description provided for @normalizeVolumeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set the same volume level for all tracks'**
  String get normalizeVolumeSubtitle;

  /// No description provided for @volumeLevel.
  ///
  /// In en, this message translates to:
  /// **'Volume Level'**
  String get volumeLevel;

  /// No description provided for @volumeLevelQuiet.
  ///
  /// In en, this message translates to:
  /// **'Quiet (-19 LUFS)'**
  String get volumeLevelQuiet;

  /// No description provided for @volumeLevelQuietDesc.
  ///
  /// In en, this message translates to:
  /// **'Maximum dynamic range; ideal for quiet listening environments'**
  String get volumeLevelQuietDesc;

  /// No description provided for @volumeLevelNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal (-14 LUFS)'**
  String get volumeLevelNormal;

  /// No description provided for @volumeLevelNormalDesc.
  ///
  /// In en, this message translates to:
  /// **'Standard; balanced dynamic range and loudness'**
  String get volumeLevelNormalDesc;

  /// No description provided for @volumeLevelLoud.
  ///
  /// In en, this message translates to:
  /// **'Loud (-11 LUFS)'**
  String get volumeLevelLoud;

  /// No description provided for @volumeLevelLoudDesc.
  ///
  /// In en, this message translates to:
  /// **'Higher volume with peak limiter; ideal for noisy environments'**
  String get volumeLevelLoudDesc;

  /// No description provided for @autoRegenerateMoodPlaylists.
  ///
  /// In en, this message translates to:
  /// **'Auto-regenerate mood playlists'**
  String get autoRegenerateMoodPlaylists;

  /// No description provided for @downloadOverWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Download over Wi-Fi only'**
  String get downloadOverWifiOnly;

  /// No description provided for @downloadOverWifiOnlyDesc.
  ///
  /// In en, this message translates to:
  /// **'Restrict background downloads and automatic update checks to Wi-Fi'**
  String get downloadOverWifiOnlyDesc;

  /// No description provided for @downloadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Download Notifications'**
  String get downloadNotifications;

  /// No description provided for @downloadNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Show download progress outside the app'**
  String get downloadNotificationsDesc;

  /// No description provided for @downloadNotificationStyle.
  ///
  /// In en, this message translates to:
  /// **'Download Progress Display'**
  String get downloadNotificationStyle;

  /// No description provided for @downloadNotificationStyleDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose how download progress is displayed outside the app'**
  String get downloadNotificationStyleDesc;

  /// No description provided for @downloadNotificationStyleNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get downloadNotificationStyleNotifications;

  /// No description provided for @downloadNotificationStyleLiveActivities.
  ///
  /// In en, this message translates to:
  /// **'Live Activities'**
  String get downloadNotificationStyleLiveActivities;

  /// No description provided for @maxConcurrentDownloads.
  ///
  /// In en, this message translates to:
  /// **'Concurrent downloads limit'**
  String get maxConcurrentDownloads;

  /// No description provided for @hideIncompatibleFiles.
  ///
  /// In en, this message translates to:
  /// **'Hide Incompatible Files'**
  String get hideIncompatibleFiles;

  /// No description provided for @hideIncompatibleFilesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Filters out files in the remote browser that the app cannot play'**
  String get hideIncompatibleFilesSubtitle;

  /// No description provided for @incompatibleFile.
  ///
  /// In en, this message translates to:
  /// **'Incompatible file'**
  String get incompatibleFile;

  /// No description provided for @libraryAndPerformance.
  ///
  /// In en, this message translates to:
  /// **'Library & Performance'**
  String get libraryAndPerformance;

  /// No description provided for @regenerateArtworkThumbnails.
  ///
  /// In en, this message translates to:
  /// **'Regenerate Artwork Thumbnails'**
  String get regenerateArtworkThumbnails;

  /// No description provided for @regenerateThumbnailsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Creates small (128x128), medium (512x512), and large (2048x2048) optimized thumbnails for all tracks'**
  String get regenerateThumbnailsSubtitle;

  /// No description provided for @regeneratingThumbnails.
  ///
  /// In en, this message translates to:
  /// **'Regenerating artwork thumbnails in background...'**
  String get regeneratingThumbnails;

  /// No description provided for @regeneratedThumbnailsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Regenerated thumbnails for 1 track} other{Regenerated thumbnails for {count} tracks}}'**
  String regeneratedThumbnailsCount(int count);

  /// No description provided for @downloadingTab.
  ///
  /// In en, this message translates to:
  /// **'Downloading ({count})'**
  String downloadingTab(int count);

  /// No description provided for @queuedTab.
  ///
  /// In en, this message translates to:
  /// **'Queued ({count})'**
  String queuedTab(int count);

  /// No description provided for @completedTab.
  ///
  /// In en, this message translates to:
  /// **'Completed ({count})'**
  String completedTab(int count);

  /// No description provided for @clearDownloadCache.
  ///
  /// In en, this message translates to:
  /// **'Clear Download Cache'**
  String get clearDownloadCache;

  /// No description provided for @clearDownloadCacheSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Deletes all completed download records from the database'**
  String get clearDownloadCacheSubtitle;

  /// No description provided for @downloadCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Download cache cleared'**
  String get downloadCacheCleared;

  /// No description provided for @queuedTracksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Queued 1 track} other{Queued {count} tracks}}'**
  String queuedTracksCount(int count);

  /// No description provided for @deleteTracks.
  ///
  /// In en, this message translates to:
  /// **'Delete Tracks'**
  String get deleteTracks;

  /// No description provided for @confirmDeleteTracksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Are you sure you want to permanently delete this track from disk?} other{Are you sure you want to permanently delete these {count} tracks from disk?}}'**
  String confirmDeleteTracksCount(int count);

  /// No description provided for @editTags.
  ///
  /// In en, this message translates to:
  /// **'Edit Tags'**
  String get editTags;

  /// No description provided for @musicBrainzInfo.
  ///
  /// In en, this message translates to:
  /// **'MusicBrainz Info'**
  String get musicBrainzInfo;

  /// No description provided for @toggleFilter.
  ///
  /// In en, this message translates to:
  /// **'Toggle Filter'**
  String get toggleFilter;

  /// No description provided for @searchSongHint.
  ///
  /// In en, this message translates to:
  /// **'Search Song...'**
  String get searchSongHint;

  /// No description provided for @genres.
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get genres;

  /// No description provided for @noTracksMatchFilter.
  ///
  /// In en, this message translates to:
  /// **'No tracks match your filter'**
  String get noTracksMatchFilter;

  /// No description provided for @discNumber.
  ///
  /// In en, this message translates to:
  /// **'Disc {number}'**
  String discNumber(int number);

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @trackInfo.
  ///
  /// In en, this message translates to:
  /// **'Track Info'**
  String get trackInfo;

  /// No description provided for @musicBrainzEnterArtistAlbum.
  ///
  /// In en, this message translates to:
  /// **'Please enter an Artist and Album name to auto-fill from MusicBrainz.'**
  String get musicBrainzEnterArtistAlbum;

  /// No description provided for @musicBrainzNoReleaseFound.
  ///
  /// In en, this message translates to:
  /// **'No release found on MusicBrainz for \"{artist} - {album}\".'**
  String musicBrainzNoReleaseFound(String artist, String album);

  /// No description provided for @selectRelease.
  ///
  /// In en, this message translates to:
  /// **'Select Release'**
  String get selectRelease;

  /// No description provided for @tracksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 track} other{{count} tracks}}'**
  String tracksCount(int count);

  /// No description provided for @musicBrainzNoTracksFound.
  ///
  /// In en, this message translates to:
  /// **'No release tracks found on MusicBrainz for \"{artist} - {album}\".'**
  String musicBrainzNoTracksFound(String artist, String album);

  /// No description provided for @musicBrainzAutoFilledCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Auto-filled metadata from MusicBrainz (1 track matched)} other{Auto-filled metadata from MusicBrainz ({count} tracks matched)}}'**
  String musicBrainzAutoFilledCount(int count);

  /// No description provided for @musicBrainzConnectionError.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to MusicBrainz. Please check your internet connection.'**
  String get musicBrainzConnectionError;

  /// No description provided for @musicBrainzFetchFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch MusicBrainz data: {error}'**
  String musicBrainzFetchFailed(String error);

  /// No description provided for @editTrackTags.
  ///
  /// In en, this message translates to:
  /// **'Edit Track Tags'**
  String get editTrackTags;

  /// No description provided for @editTagsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Edit Tags (1 Track)} other{Edit Tags ({count} Tracks)}}'**
  String editTagsCount(int count);

  /// No description provided for @autoFill.
  ///
  /// In en, this message translates to:
  /// **'Auto-Fill'**
  String get autoFill;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @titleCannotBeEditedMulti.
  ///
  /// In en, this message translates to:
  /// **'Title cannot be edited for multiple tracks'**
  String get titleCannotBeEditedMulti;

  /// No description provided for @artist.
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get artist;

  /// No description provided for @album.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get album;

  /// No description provided for @trackNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Track #'**
  String get trackNumberLabel;

  /// No description provided for @notApplicableMultiSelect.
  ///
  /// In en, this message translates to:
  /// **'N/A for multi-select'**
  String get notApplicableMultiSelect;

  /// No description provided for @discNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Disc #'**
  String get discNumberLabel;

  /// No description provided for @genre.
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get genre;

  /// No description provided for @explicitContent.
  ///
  /// In en, this message translates to:
  /// **'Explicit Content'**
  String get explicitContent;

  /// No description provided for @updatedTagsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Updated tags for 1 track} other{Updated tags for {count} tracks}}'**
  String updatedTagsCount(int count);

  /// No description provided for @addToQueue.
  ///
  /// In en, this message translates to:
  /// **'Add to Queue'**
  String get addToQueue;

  /// No description provided for @failedToRecognizeFileFormat.
  ///
  /// In en, this message translates to:
  /// **'Failed to recognize file format'**
  String get failedToRecognizeFileFormat;

  /// No description provided for @addedToQueue.
  ///
  /// In en, this message translates to:
  /// **'Added \"{title}\" to queue'**
  String addedToQueue(String title);

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @trackHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden \"{title}\"'**
  String trackHidden(String title);

  /// No description provided for @reorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get reorder;

  /// No description provided for @goToAlbum.
  ///
  /// In en, this message translates to:
  /// **'Go to Album'**
  String get goToAlbum;

  /// No description provided for @goToArtist.
  ///
  /// In en, this message translates to:
  /// **'Go to Artist'**
  String get goToArtist;

  /// No description provided for @saveToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Save to Library'**
  String get saveToLibrary;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @countryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country: {country}'**
  String countryLabel(String country);

  /// No description provided for @noMusicBrainzData.
  ///
  /// In en, this message translates to:
  /// **'No MusicBrainz data found.'**
  String get noMusicBrainzData;

  /// No description provided for @artistInfo.
  ///
  /// In en, this message translates to:
  /// **'Artist Info'**
  String get artistInfo;

  /// No description provided for @albumInfo.
  ///
  /// In en, this message translates to:
  /// **'Album Info'**
  String get albumInfo;

  /// No description provided for @lengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Length: {length}'**
  String lengthLabel(String length);

  /// No description provided for @releasedLabel.
  ///
  /// In en, this message translates to:
  /// **'Released: {date}'**
  String releasedLabel(String date);

  /// No description provided for @enqueuedFilesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Enqueued 1 file for download} other{Enqueued {count} files for download}}'**
  String enqueuedFilesCount(int count);

  /// Action button to disconnect account
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @confirmDisconnectServer.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to disconnect from this remote server?'**
  String get confirmDisconnectServer;

  /// No description provided for @filePickerTimeout.
  ///
  /// In en, this message translates to:
  /// **'File picker timed out or could not access files. Please ensure files are stored locally on your device.'**
  String get filePickerTimeout;

  /// No description provided for @filePickerInaccessible.
  ///
  /// In en, this message translates to:
  /// **'Selected files could not be accessed. Please ensure the files are stored locally on your device.'**
  String get filePickerInaccessible;

  /// No description provided for @importingFilesSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Importing 1 file ({skipped} inaccessible file skipped)} other{Importing {count} files ({skipped, plural, =1{1 inaccessible file} other{{skipped} inaccessible files}} skipped)}}'**
  String importingFilesSkipped(int count, int skipped);

  /// No description provided for @importingFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Importing 1 file...} other{Importing {count} files...}}'**
  String importingFiles(int count);

  /// No description provided for @filePickerError.
  ///
  /// In en, this message translates to:
  /// **'File picker error: {error}'**
  String filePickerError(String error);

  /// No description provided for @importingMusic.
  ///
  /// In en, this message translates to:
  /// **'Importing Music'**
  String get importingMusic;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @deselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect All'**
  String get deselectAll;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get selectAll;

  /// No description provided for @trash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trash;

  /// No description provided for @queueIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Queue is empty'**
  String get queueIsEmpty;

  /// No description provided for @playNext.
  ///
  /// In en, this message translates to:
  /// **'Play Next'**
  String get playNext;

  /// No description provided for @playingNextTrack.
  ///
  /// In en, this message translates to:
  /// **'Playing next: {title}'**
  String playingNextTrack(String title);

  /// No description provided for @uploadImage.
  ///
  /// In en, this message translates to:
  /// **'Upload Image'**
  String get uploadImage;

  /// No description provided for @removeImage.
  ///
  /// In en, this message translates to:
  /// **'Remove Image'**
  String get removeImage;

  /// No description provided for @playlistImageUploaded.
  ///
  /// In en, this message translates to:
  /// **'Playlist image uploaded successfully'**
  String get playlistImageUploaded;

  /// No description provided for @failedToUploadImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload image: {error}'**
  String failedToUploadImage(String error);

  /// No description provided for @playlistImageRemoved.
  ///
  /// In en, this message translates to:
  /// **'Playlist image removed'**
  String get playlistImageRemoved;

  /// No description provided for @failedToRemoveImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove image: {error}'**
  String failedToRemoveImage(String error);

  /// No description provided for @coverImage.
  ///
  /// In en, this message translates to:
  /// **'Cover Image'**
  String get coverImage;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @containerBgImage.
  ///
  /// In en, this message translates to:
  /// **'Container Background Image'**
  String get containerBgImage;

  /// No description provided for @reorderPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Reorder Playlist'**
  String get reorderPlaylist;

  /// No description provided for @noTracksInPlaylist.
  ///
  /// In en, this message translates to:
  /// **'No tracks in playlist'**
  String get noTracksInPlaylist;

  /// No description provided for @addedTracksToPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Added {count} tracks to {name}'**
  String addedTracksToPlaylist(int count, String name);

  /// No description provided for @noActiveDownloads.
  ///
  /// In en, this message translates to:
  /// **'No active downloads'**
  String get noActiveDownloads;

  /// No description provided for @noQueuedDownloads.
  ///
  /// In en, this message translates to:
  /// **'No queued downloads'**
  String get noQueuedDownloads;

  /// No description provided for @waitingInQueue.
  ///
  /// In en, this message translates to:
  /// **'Waiting in queue...'**
  String get waitingInQueue;

  /// No description provided for @noCompletedDownloads.
  ///
  /// In en, this message translates to:
  /// **'No completed downloads'**
  String get noCompletedDownloads;

  /// No description provided for @completedTapToPlay.
  ///
  /// In en, this message translates to:
  /// **'Completed · Tap to play'**
  String get completedTapToPlay;

  /// No description provided for @playingFile.
  ///
  /// In en, this message translates to:
  /// **'Playing {fileName}'**
  String playingFile(String fileName);

  /// No description provided for @songFileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Song file not found in library'**
  String get songFileNotFound;

  /// No description provided for @importingMedia.
  ///
  /// In en, this message translates to:
  /// **'Importing media...'**
  String get importingMedia;

  /// No description provided for @importFiles.
  ///
  /// In en, this message translates to:
  /// **'Import Files'**
  String get importFiles;

  /// No description provided for @queuedTracks.
  ///
  /// In en, this message translates to:
  /// **'Queued {count} tracks'**
  String queuedTracks(int count);

  /// No description provided for @trashedTracks.
  ///
  /// In en, this message translates to:
  /// **'Trashed {count} tracks'**
  String trashedTracks(int count);

  /// No description provided for @deletedTracksFromDisk.
  ///
  /// In en, this message translates to:
  /// **'Deleted {count} tracks from disk'**
  String deletedTracksFromDisk(int count);

  /// No description provided for @searchArtistHint.
  ///
  /// In en, this message translates to:
  /// **'Search Artist...'**
  String get searchArtistHint;

  /// No description provided for @noArtistsMatchFilter.
  ///
  /// In en, this message translates to:
  /// **'No artists match your filter'**
  String get noArtistsMatchFilter;

  /// No description provided for @noAlbumsMatchFilter.
  ///
  /// In en, this message translates to:
  /// **'No albums match your filter'**
  String get noAlbumsMatchFilter;

  /// No description provided for @editArtistInfo.
  ///
  /// In en, this message translates to:
  /// **'Edit Artist Info'**
  String get editArtistInfo;

  /// No description provided for @biography.
  ///
  /// In en, this message translates to:
  /// **'Biography'**
  String get biography;

  /// No description provided for @profilePicture.
  ///
  /// In en, this message translates to:
  /// **'Profile Picture'**
  String get profilePicture;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @setCover.
  ///
  /// In en, this message translates to:
  /// **'Set Cover'**
  String get setCover;

  /// No description provided for @setBackground.
  ///
  /// In en, this message translates to:
  /// **'Set Background'**
  String get setBackground;

  /// No description provided for @suggestedBandcampSquare.
  ///
  /// In en, this message translates to:
  /// **'Suggested Bandcamp Photos (Square first)'**
  String get suggestedBandcampSquare;

  /// No description provided for @suggestedBandcampRect.
  ///
  /// In en, this message translates to:
  /// **'Suggested Bandcamp Photos (Rectangular first)'**
  String get suggestedBandcampRect;

  /// No description provided for @suggestedPhotos.
  ///
  /// In en, this message translates to:
  /// **'Suggested Photos'**
  String get suggestedPhotos;

  /// No description provided for @artistImageUploaded.
  ///
  /// In en, this message translates to:
  /// **'Artist image uploaded successfully for {artist}'**
  String artistImageUploaded(String artist);

  /// No description provided for @artistImageRemoved.
  ///
  /// In en, this message translates to:
  /// **'Artist image removed for {artist}'**
  String artistImageRemoved(String artist);

  /// No description provided for @queueArtist.
  ///
  /// In en, this message translates to:
  /// **'Queue Artist'**
  String get queueArtist;

  /// No description provided for @uploadArtistImage.
  ///
  /// In en, this message translates to:
  /// **'Upload Artist Image'**
  String get uploadArtistImage;

  /// No description provided for @removeArtistImage.
  ///
  /// In en, this message translates to:
  /// **'Remove Artist Image'**
  String get removeArtistImage;

  /// No description provided for @changeLinkedWebsite.
  ///
  /// In en, this message translates to:
  /// **'Change Linked Website'**
  String get changeLinkedWebsite;

  /// No description provided for @linkArtistWebsite.
  ///
  /// In en, this message translates to:
  /// **'Link Artist Website'**
  String get linkArtistWebsite;

  /// No description provided for @refreshArtistInfo.
  ///
  /// In en, this message translates to:
  /// **'Refresh Artist Info'**
  String get refreshArtistInfo;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @trashTracks.
  ///
  /// In en, this message translates to:
  /// **'Trash Tracks'**
  String get trashTracks;

  /// No description provided for @linkArtistTitle.
  ///
  /// In en, this message translates to:
  /// **'Link {artist}'**
  String linkArtistTitle(String artist);

  /// No description provided for @linkArtistPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter a MusicBrainz URL/MBID or Bandcamp URL to link with this artist:'**
  String get linkArtistPrompt;

  /// No description provided for @urlOrMbidLabel.
  ///
  /// In en, this message translates to:
  /// **'URL or MBID'**
  String get urlOrMbidLabel;

  /// No description provided for @urlOrMbidHint.
  ///
  /// In en, this message translates to:
  /// **'https://musicbrainz.org/artist/... or MBID or Bandcamp URL'**
  String get urlOrMbidHint;

  /// No description provided for @linkingArtistInfo.
  ///
  /// In en, this message translates to:
  /// **'Linking and scraping artist info...'**
  String get linkingArtistInfo;

  /// No description provided for @errorLinkingArtist.
  ///
  /// In en, this message translates to:
  /// **'Error linking artist: {error}'**
  String errorLinkingArtist(String error);

  /// No description provided for @successfullyLinkedArtist.
  ///
  /// In en, this message translates to:
  /// **'Successfully linked artist'**
  String get successfullyLinkedArtist;

  /// No description provided for @link.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get link;

  /// No description provided for @refreshingArtistInfo.
  ///
  /// In en, this message translates to:
  /// **'Refreshing artist info...'**
  String get refreshingArtistInfo;

  /// No description provided for @errorRefreshingArtist.
  ///
  /// In en, this message translates to:
  /// **'Error refreshing artist: {error}'**
  String errorRefreshingArtist(String error);

  /// No description provided for @successfullyRefreshedArtist.
  ///
  /// In en, this message translates to:
  /// **'Successfully refreshed artist info'**
  String get successfullyRefreshedArtist;

  /// No description provided for @importCompleted.
  ///
  /// In en, this message translates to:
  /// **'Import completed successfully'**
  String get importCompleted;

  /// No description provided for @tracksWithDuration.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 track} other{{count} tracks}}{hasDuration, select, true{ • {duration}} other{}}'**
  String tracksWithDuration(int count, String hasDuration, String duration);

  /// No description provided for @downloadProgressPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% · Downloading'**
  String downloadProgressPercent(String percent);

  /// No description provided for @newestAdded.
  ///
  /// In en, this message translates to:
  /// **'Newest Added'**
  String get newestAdded;

  /// No description provided for @oldestAdded.
  ///
  /// In en, this message translates to:
  /// **'Oldest Added'**
  String get oldestAdded;

  /// No description provided for @sortPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Sort Playlist'**
  String get sortPlaylist;

  /// No description provided for @votes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Vote} other{Votes}}'**
  String votes(int count);

  /// No description provided for @musicBrainzReturnedMultipleGenres.
  ///
  /// In en, this message translates to:
  /// **'MusicBrainz returned multiple genres. Select a primary genre for the track tags:'**
  String get musicBrainzReturnedMultipleGenres;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @multipleArtworksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Artwork} other{{count} Artworks}}'**
  String multipleArtworksCount(int count);

  /// No description provided for @allTags.
  ///
  /// In en, this message translates to:
  /// **'All Tags'**
  String get allTags;

  /// No description provided for @addTag.
  ///
  /// In en, this message translates to:
  /// **'Add Tag'**
  String get addTag;

  /// No description provided for @tagName.
  ///
  /// In en, this message translates to:
  /// **'Tag Name'**
  String get tagName;

  /// No description provided for @tagHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. COMMENT'**
  String get tagHint;

  /// No description provided for @value.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get value;

  /// No description provided for @savedLocally.
  ///
  /// In en, this message translates to:
  /// **'Saved on device'**
  String get savedLocally;

  /// No description provided for @remoteLocation.
  ///
  /// In en, this message translates to:
  /// **'Stored on remote server'**
  String get remoteLocation;

  /// No description provided for @addToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Add to library'**
  String get addToLibrary;

  /// No description provided for @addedToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Added to library'**
  String get addedToLibrary;

  /// No description provided for @queued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get queued;

  /// No description provided for @noDownloads.
  ///
  /// In en, this message translates to:
  /// **'No downloads'**
  String get noDownloads;

  /// No description provided for @currentDirectory.
  ///
  /// In en, this message translates to:
  /// **'Current directory'**
  String get currentDirectory;

  /// No description provided for @crashReporting.
  ///
  /// In en, this message translates to:
  /// **'Crash Reporting'**
  String get crashReporting;

  /// No description provided for @crashReportingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send anonymous crash reports to help identify and fix app issues. No user identity is recorded.'**
  String get crashReportingSubtitle;

  /// No description provided for @crashReportingDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Help us improve Ember Audio by sharing anonymous crash reports when something goes wrong. No user identity or personal data is logged. You can change this preference anytime in Settings.'**
  String get crashReportingDialogMessage;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @cropPositionProfilePicture.
  ///
  /// In en, this message translates to:
  /// **'Position Profile Picture'**
  String get cropPositionProfilePicture;

  /// No description provided for @cropPositionImage.
  ///
  /// In en, this message translates to:
  /// **'Position Image'**
  String get cropPositionImage;

  /// No description provided for @cropPositionContainerBackground.
  ///
  /// In en, this message translates to:
  /// **'Position Container Background'**
  String get cropPositionContainerBackground;

  /// No description provided for @customTag.
  ///
  /// In en, this message translates to:
  /// **'Custom tag'**
  String get customTag;

  /// No description provided for @removeTag.
  ///
  /// In en, this message translates to:
  /// **'Remove tag'**
  String get removeTag;

  /// No description provided for @playlistDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get playlistDescription;

  /// No description provided for @statusRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get statusRunning;

  /// No description provided for @statusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get statusQueued;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @serverTypeSftp.
  ///
  /// In en, this message translates to:
  /// **'SFTP'**
  String get serverTypeSftp;

  /// No description provided for @serverTypeSubsonic.
  ///
  /// In en, this message translates to:
  /// **'Subsonic / Navidrome'**
  String get serverTypeSubsonic;

  /// No description provided for @serverTypePlex.
  ///
  /// In en, this message translates to:
  /// **'Plex Media Server'**
  String get serverTypePlex;

  /// No description provided for @plexTokenHint.
  ///
  /// In en, this message translates to:
  /// **'X-Plex-Token'**
  String get plexTokenHint;

  /// No description provided for @colorMode.
  ///
  /// In en, this message translates to:
  /// **'Color mode'**
  String get colorMode;

  /// No description provided for @layoutMode.
  ///
  /// In en, this message translates to:
  /// **'Layout mode'**
  String get layoutMode;

  /// No description provided for @layoutList.
  ///
  /// In en, this message translates to:
  /// **'List layout'**
  String get layoutList;

  /// No description provided for @layoutTile.
  ///
  /// In en, this message translates to:
  /// **'Tile layout'**
  String get layoutTile;

  /// No description provided for @density.
  ///
  /// In en, this message translates to:
  /// **'Density'**
  String get density;

  /// No description provided for @densitySpacious.
  ///
  /// In en, this message translates to:
  /// **'Spacious'**
  String get densitySpacious;

  /// No description provided for @densitySpaciousSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plenty of room between Inputs, Icons and Text. Good for large displays.'**
  String get densitySpaciousSubtitle;

  /// No description provided for @densityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get densityNormal;

  /// No description provided for @densityNormalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Inputs, Icons and Text and enough room to be discernible. Good for medium displays.'**
  String get densityNormalSubtitle;

  /// No description provided for @densityCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get densityCompact;

  /// No description provided for @densityCompactSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Very little amount of space between Inputs, Icons and Text. Artist, Album, and Track art will not be displayed in lists. Good for small displays.'**
  String get densityCompactSubtitle;

  /// No description provided for @privacyAndDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Diagnostics'**
  String get privacyAndDiagnostics;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back.'**
  String get welcomeBack;

  /// No description provided for @splashWarmingUp.
  ///
  /// In en, this message translates to:
  /// **'Please wait while the app warms up...'**
  String get splashWarmingUp;

  /// No description provided for @highQualityAudio.
  ///
  /// In en, this message translates to:
  /// **'High Quality Audio'**
  String get highQualityAudio;

  /// No description provided for @errorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error'**
  String get errorUnexpected;

  /// No description provided for @errorDatabase.
  ///
  /// In en, this message translates to:
  /// **'Database error'**
  String get errorDatabase;

  /// No description provided for @errorFile.
  ///
  /// In en, this message translates to:
  /// **'File error'**
  String get errorFile;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error'**
  String get errorNetwork;

  /// No description provided for @errorRemote.
  ///
  /// In en, this message translates to:
  /// **'Remote error'**
  String get errorRemote;

  /// No description provided for @errorPlayback.
  ///
  /// In en, this message translates to:
  /// **'Playback error'**
  String get errorPlayback;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Validation error'**
  String get errorValidation;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get errorNotFound;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy & Data Rights'**
  String get privacyPolicyTitle;

  /// No description provided for @privacyPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'View GDPR, CCPA disclosures & offline data rights'**
  String get privacyPolicySubtitle;

  /// No description provided for @privacyPolicyOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Privacy & Offline-First Design'**
  String get privacyPolicyOfflineTitle;

  /// No description provided for @privacyPolicyOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Ember Audio is designed as an offline-first music player. Your media library, play counts, playlists, and settings are stored locally on your device in an encrypted SQLite database.'**
  String get privacyPolicyOfflineBody;

  /// No description provided for @privacyPolicyGdprTitle.
  ///
  /// In en, this message translates to:
  /// **'GDPR & CCPA Compliance'**
  String get privacyPolicyGdprTitle;

  /// No description provided for @privacyPolicyGdprBody.
  ///
  /// In en, this message translates to:
  /// **'• Data Ownership: We do not sell, rent, or monetize any user data.\n• Telemetry & Crash Logs: Diagnostic crash reporting via Firebase Crashlytics is strictly opt-in/opt-out. You can toggle this setting anytime under Settings > Privacy & Diagnostics.\n• Right to Erasure: Clearing local app data immediately deletes stored media files and cached data from your device, while \"Clear Download Cache\" in Settings removes downloaded file records from the database.'**
  String get privacyPolicyGdprBody;

  /// No description provided for @privacyPolicySafeHarborTitle.
  ///
  /// In en, this message translates to:
  /// **'Copyright Safe Harbor & Remote Sync Terms'**
  String get privacyPolicySafeHarborTitle;

  /// No description provided for @privacyPolicySafeHarborBody.
  ///
  /// In en, this message translates to:
  /// **'Ember Audio is a client media player utility. Remote connection features (SFTP, Subsonic, Plex) are designed exclusively for streaming and managing your private home servers (NAS) and legally acquired media libraries. Ember Audio does not host, index, or distribute copyrighted content, and users are solely responsible for ensuring lawful access rights to connected remote files.'**
  String get privacyPolicySafeHarborBody;

  /// No description provided for @privacyPolicyThirdPartyTitle.
  ///
  /// In en, this message translates to:
  /// **'Third-Party Services & Metadata'**
  String get privacyPolicyThirdPartyTitle;

  /// No description provided for @privacyPolicyThirdPartyBody.
  ///
  /// In en, this message translates to:
  /// **'Artist and album metadata lookups are processed through authorized public REST APIs (MusicBrainz & Cover Art Archive). MetaBrainz Foundation trademarks and open metadata are credited under CC0 / Creative Commons licenses.'**
  String get privacyPolicyThirdPartyBody;

  /// No description provided for @aboutAndLegalTitle.
  ///
  /// In en, this message translates to:
  /// **'About Ember & Trademarks'**
  String get aboutAndLegalTitle;

  /// No description provided for @aboutAndLegalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Data credits, trademark notices & open source licenses'**
  String get aboutAndLegalSubtitle;

  /// No description provided for @aboutMetadataCreditsTitle.
  ///
  /// In en, this message translates to:
  /// **'Music Metadata & Data Credits'**
  String get aboutMetadataCreditsTitle;

  /// No description provided for @aboutMetadataCreditsBody.
  ///
  /// In en, this message translates to:
  /// **'Artist, album, and track metadata provided by MusicBrainz / MetaBrainz Foundation under Creative Commons CC0 licenses.'**
  String get aboutMetadataCreditsBody;

  /// No description provided for @aboutTrademarkNoticesTitle.
  ///
  /// In en, this message translates to:
  /// **'Trademark Notices'**
  String get aboutTrademarkNoticesTitle;

  /// No description provided for @aboutTrademarkNoticesBody.
  ///
  /// In en, this message translates to:
  /// **'• Apple CarPlay is a trademark of Apple Inc., registered in the U.S. and other countries.\n• Android Auto is a trademark of Google LLC.\n• MusicBrainz and MetaBrainz are registered trademarks of MetaBrainz Foundation Inc.\n• FFmpeg is a trademark of Fabrice Bellard, originator of the FFmpeg project.'**
  String get aboutTrademarkNoticesBody;

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get openSourceLicenses;

  /// No description provided for @remoteServerNotice.
  ///
  /// In en, this message translates to:
  /// **'Notice: Remote connections (SFTP, Subsonic, Plex) are intended exclusively for streaming from your personal home servers (NAS) and authorized media libraries.'**
  String get remoteServerNotice;

  /// No description provided for @importTracksPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Tracks to Library?'**
  String get importTracksPromptTitle;

  /// No description provided for @importTracksPromptBody.
  ///
  /// In en, this message translates to:
  /// **'Do you wish to import all found tracks from this remote server into your library?'**
  String get importTracksPromptBody;

  /// No description provided for @importTracksButton.
  ///
  /// In en, this message translates to:
  /// **'Import Tracks'**
  String get importTracksButton;

  /// No description provided for @importTracksNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not Now'**
  String get importTracksNotNow;

  /// No description provided for @importFoundTracks.
  ///
  /// In en, this message translates to:
  /// **'Import Found Tracks'**
  String get importFoundTracks;

  /// No description provided for @tracksImportedSuccess.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Successfully imported 1 track} other{Successfully imported {count} tracks}}'**
  String tracksImportedSuccess(int count);

  /// No description provided for @remoteImports.
  ///
  /// In en, this message translates to:
  /// **'Imports'**
  String get remoteImports;

  /// No description provided for @noImports.
  ///
  /// In en, this message translates to:
  /// **'No imports yet'**
  String get noImports;

  /// No description provided for @clearImportHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear completed imports'**
  String get clearImportHistory;

  /// No description provided for @importProgress.
  ///
  /// In en, this message translates to:
  /// **'{processed} of {total} tracks imported'**
  String importProgress(int processed, int total);

  /// No description provided for @importingServer.
  ///
  /// In en, this message translates to:
  /// **'Indexing server...'**
  String get importingServer;

  /// No description provided for @importErrors.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 error} other{{count} errors}}'**
  String importErrors(int count);

  /// No description provided for @viewImportProgress.
  ///
  /// In en, this message translates to:
  /// **'View Progress'**
  String get viewImportProgress;

  /// No description provided for @importStarted.
  ///
  /// In en, this message translates to:
  /// **'Import started for {serverName}'**
  String importStarted(String serverName);

  /// No description provided for @resumeImport.
  ///
  /// In en, this message translates to:
  /// **'Resume Import'**
  String get resumeImport;

  /// No description provided for @importCancelled.
  ///
  /// In en, this message translates to:
  /// **'Import cancelled'**
  String get importCancelled;

  /// No description provided for @skippingExistingTracks.
  ///
  /// In en, this message translates to:
  /// **'Skipping already imported tracks...'**
  String get skippingExistingTracks;

  /// No description provided for @unsubscribePodcast.
  ///
  /// In en, this message translates to:
  /// **'Unsubscribe Podcast'**
  String get unsubscribePodcast;

  /// No description provided for @confirmUnsubscribePodcast.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to unsubscribe from \"{title}\"?'**
  String confirmUnsubscribePodcast(String title);

  /// No description provided for @unsubscribe.
  ///
  /// In en, this message translates to:
  /// **'Unsubscribe'**
  String get unsubscribe;

  /// No description provided for @deleteDownload.
  ///
  /// In en, this message translates to:
  /// **'Delete Download'**
  String get deleteDownload;

  /// No description provided for @markAsPlayed.
  ///
  /// In en, this message translates to:
  /// **'Mark as Played'**
  String get markAsPlayed;

  /// No description provided for @unhide.
  ///
  /// In en, this message translates to:
  /// **'Unhide'**
  String get unhide;

  /// No description provided for @unsubscribeRssFeed.
  ///
  /// In en, this message translates to:
  /// **'Unsubscribe RSS Feed'**
  String get unsubscribeRssFeed;

  /// No description provided for @sortEpisodes.
  ///
  /// In en, this message translates to:
  /// **'Sort episodes'**
  String get sortEpisodes;

  /// No description provided for @sortNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest First'**
  String get sortNewestFirst;

  /// No description provided for @sortOldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest First'**
  String get sortOldestFirst;

  /// No description provided for @noEpisodesInFeed.
  ///
  /// In en, this message translates to:
  /// **'No episodes found in this RSS feed.'**
  String get noEpisodesInFeed;

  /// No description provided for @addRssPodcastFeed.
  ///
  /// In en, this message translates to:
  /// **'Add RSS Podcast Feed'**
  String get addRssPodcastFeed;

  /// No description provided for @enterRssFeedUrlDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter an RSS feed URL to subscribe to a podcast channel:'**
  String get enterRssFeedUrlDescription;

  /// No description provided for @feedUrl.
  ///
  /// In en, this message translates to:
  /// **'Feed URL'**
  String get feedUrl;

  /// No description provided for @orPickPopularFeed.
  ///
  /// In en, this message translates to:
  /// **'Or pick a popular feed:'**
  String get orPickPopularFeed;

  /// No description provided for @subscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscribe;

  /// No description provided for @playLatestEpisode.
  ///
  /// In en, this message translates to:
  /// **'Play Latest Episode'**
  String get playLatestEpisode;

  /// No description provided for @addRssFeed.
  ///
  /// In en, this message translates to:
  /// **'Add RSS Feed'**
  String get addRssFeed;

  /// No description provided for @noRssFeedsSubscribed.
  ///
  /// In en, this message translates to:
  /// **'No RSS Feeds Subscribed'**
  String get noRssFeedsSubscribed;

  /// No description provided for @subscribeRssFeedsDescription.
  ///
  /// In en, this message translates to:
  /// **'Subscribe to podcast RSS feeds to stream episodes directly in Ember Audio.'**
  String get subscribeRssFeedsDescription;

  /// No description provided for @subscribedPodcasts.
  ///
  /// In en, this message translates to:
  /// **'Subscribed Podcasts'**
  String get subscribedPodcasts;

  /// No description provided for @subscribedPodcastsCount.
  ///
  /// In en, this message translates to:
  /// **'Subscribed Podcasts ({count})'**
  String subscribedPodcastsCount(int count);

  /// No description provided for @refreshAllFeeds.
  ///
  /// In en, this message translates to:
  /// **'Refresh All Feeds'**
  String get refreshAllFeeds;

  /// No description provided for @podcast.
  ///
  /// In en, this message translates to:
  /// **'Podcast'**
  String get podcast;

  /// No description provided for @episodeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 episode} other{{count} episodes}}'**
  String episodeCount(int count);

  /// No description provided for @episodes.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get episodes;

  /// No description provided for @rssCheckNewEpisodes.
  ///
  /// In en, this message translates to:
  /// **'Check for new episodes in background'**
  String get rssCheckNewEpisodes;

  /// No description provided for @rssCheckNewEpisodesDesc.
  ///
  /// In en, this message translates to:
  /// **'Periodically check subscribed feeds for new episodes in the background'**
  String get rssCheckNewEpisodesDesc;

  /// No description provided for @rssCheckFrequency.
  ///
  /// In en, this message translates to:
  /// **'Check Frequency'**
  String get rssCheckFrequency;

  /// No description provided for @rssCheckFrequencyDesc.
  ///
  /// In en, this message translates to:
  /// **'How often to check for new episodes in the background'**
  String get rssCheckFrequencyDesc;

  /// No description provided for @rssInterval15Min.
  ///
  /// In en, this message translates to:
  /// **'15 min'**
  String get rssInterval15Min;

  /// No description provided for @rssInterval30Min.
  ///
  /// In en, this message translates to:
  /// **'30 min'**
  String get rssInterval30Min;

  /// No description provided for @rssInterval1Hour.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get rssInterval1Hour;

  /// No description provided for @rssInterval4Hours.
  ///
  /// In en, this message translates to:
  /// **'4 hours'**
  String get rssInterval4Hours;

  /// No description provided for @rssInterval6Hours.
  ///
  /// In en, this message translates to:
  /// **'6 hours'**
  String get rssInterval6Hours;

  /// No description provided for @rssInterval12Hours.
  ///
  /// In en, this message translates to:
  /// **'12 hours'**
  String get rssInterval12Hours;

  /// No description provided for @rssIntervalOncePerDay.
  ///
  /// In en, this message translates to:
  /// **'Once per day'**
  String get rssIntervalOncePerDay;

  /// No description provided for @rssShowNotification.
  ///
  /// In en, this message translates to:
  /// **'Show notification for new episodes'**
  String get rssShowNotification;

  /// No description provided for @rssShowNotificationDesc.
  ///
  /// In en, this message translates to:
  /// **'Notify when a new episode is published on a subscribed feed'**
  String get rssShowNotificationDesc;

  /// No description provided for @rssAutoDownload.
  ///
  /// In en, this message translates to:
  /// **'Automatically download new episodes'**
  String get rssAutoDownload;

  /// No description provided for @rssAutoDownloadDesc.
  ///
  /// In en, this message translates to:
  /// **'Download audio files for new episodes when found on subscribed feeds'**
  String get rssAutoDownloadDesc;

  /// No description provided for @deleteCompletedPodcastDownloads.
  ///
  /// In en, this message translates to:
  /// **'Delete completed podcast episodes'**
  String get deleteCompletedPodcastDownloads;

  /// No description provided for @deleteCompletedPodcastDownloadsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Remove local audio files from device when played; episodes remain in your feed for streaming.'**
  String get deleteCompletedPodcastDownloadsSubtitle;

  /// No description provided for @lyrics.
  ///
  /// In en, this message translates to:
  /// **'Lyrics'**
  String get lyrics;

  /// No description provided for @lyricsSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get lyricsSynced;

  /// No description provided for @lyricsUnsynced.
  ///
  /// In en, this message translates to:
  /// **'Unsynced'**
  String get lyricsUnsynced;

  /// No description provided for @noLyricsFound.
  ///
  /// In en, this message translates to:
  /// **'No lyrics found'**
  String get noLyricsFound;

  /// No description provided for @selectLrcFile.
  ///
  /// In en, this message translates to:
  /// **'Select .lrc File'**
  String get selectLrcFile;

  /// No description provided for @backToPlayer.
  ///
  /// In en, this message translates to:
  /// **'Back to player'**
  String get backToPlayer;

  /// No description provided for @setLyricsManually.
  ///
  /// In en, this message translates to:
  /// **'Set lyrics (manually)'**
  String get setLyricsManually;

  /// No description provided for @setLyricsFile.
  ///
  /// In en, this message translates to:
  /// **'Set lyrics file (Unsynced/Synced *.lrc)'**
  String get setLyricsFile;

  /// No description provided for @lyricsFileLoadedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Lyrics file loaded successfully'**
  String get lyricsFileLoadedSuccess;

  /// No description provided for @failedToLoadLyrics.
  ///
  /// In en, this message translates to:
  /// **'Failed to load lyrics: {error}'**
  String failedToLoadLyrics(String error);

  /// No description provided for @assignLyricsToTrack.
  ///
  /// In en, this message translates to:
  /// **'Assign Lyrics to Track'**
  String get assignLyricsToTrack;

  /// No description provided for @searchTracksHint.
  ///
  /// In en, this message translates to:
  /// **'Search tracks...'**
  String get searchTracksHint;

  /// No description provided for @lyricsAssignedToTrack.
  ///
  /// In en, this message translates to:
  /// **'Lyrics assigned to \"{title}\"'**
  String lyricsAssignedToTrack(String title);

  /// No description provided for @failedToAssignLyrics.
  ///
  /// In en, this message translates to:
  /// **'Failed to assign lyrics: {error}'**
  String failedToAssignLyrics(String error);

  /// No description provided for @failedToLoadTracks.
  ///
  /// In en, this message translates to:
  /// **'Failed to load tracks: {error}'**
  String failedToLoadTracks(String error);

  /// No description provided for @unexpectedErrorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred'**
  String get unexpectedErrorOccurred;

  /// No description provided for @lyricsSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Lyrics saved successfully'**
  String get lyricsSavedSuccess;

  /// No description provided for @failedToSaveLyrics.
  ///
  /// In en, this message translates to:
  /// **'Failed to save lyrics: {error}'**
  String failedToSaveLyrics(String error);

  /// No description provided for @editLyricsTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Lyrics - {title}'**
  String editLyricsTitle(String title);

  /// No description provided for @addLyricLine.
  ///
  /// In en, this message translates to:
  /// **'Add Lyric Line'**
  String get addLyricLine;

  /// No description provided for @saveLyrics.
  ///
  /// In en, this message translates to:
  /// **'Save Lyrics'**
  String get saveLyrics;

  /// No description provided for @setCurrentScrubberTime.
  ///
  /// In en, this message translates to:
  /// **'Set current scrubber time'**
  String get setCurrentScrubberTime;

  /// No description provided for @lyricLineTextHint.
  ///
  /// In en, this message translates to:
  /// **'Lyric line text...'**
  String get lyricLineTextHint;

  /// No description provided for @deleteLine.
  ///
  /// In en, this message translates to:
  /// **'Delete line'**
  String get deleteLine;

  /// No description provided for @notAvailableOffline.
  ///
  /// In en, this message translates to:
  /// **'Not available offline'**
  String get notAvailableOffline;

  /// No description provided for @trackCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 track} other{{count} tracks}}'**
  String trackCount(int count);

  /// Instruction subtitle in track picker when assigning an LRC file to a track
  ///
  /// In en, this message translates to:
  /// **'Select a track to assign these lyrics'**
  String get selectTrackToAssignLyrics;

  /// Relative time indicator for very recent items (under 10 minutes)
  ///
  /// In en, this message translates to:
  /// **'Just Now'**
  String get justNow;

  /// Relative time in minutes
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String minutesAgo(int count);

  /// Relative time in hours
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String hoursAgo(int count);

  /// Relative date indicator for yesterday
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @offloadUnusedDownloads.
  ///
  /// In en, this message translates to:
  /// **'Offload Unused Downloads'**
  String get offloadUnusedDownloads;

  /// No description provided for @offloadUnusedDownloadsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically offload downloaded tracks and podcasts if they haven\'t been listened to in a while'**
  String get offloadUnusedDownloadsSubtitle;

  /// No description provided for @libraryGrouping.
  ///
  /// In en, this message translates to:
  /// **'Library Grouping'**
  String get libraryGrouping;

  /// No description provided for @libraryGroupingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Group artists in the library by track artist or album artist'**
  String get libraryGroupingSubtitle;

  /// No description provided for @libraryGroupArtist.
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get libraryGroupArtist;

  /// No description provided for @libraryGroupAlbumArtist.
  ///
  /// In en, this message translates to:
  /// **'Album Artist'**
  String get libraryGroupAlbumArtist;

  /// No description provided for @offloadNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get offloadNever;

  /// No description provided for @offload1Week.
  ///
  /// In en, this message translates to:
  /// **'1 Week'**
  String get offload1Week;

  /// No description provided for @offload1Month.
  ///
  /// In en, this message translates to:
  /// **'1 Month'**
  String get offload1Month;

  /// No description provided for @offload6Months.
  ///
  /// In en, this message translates to:
  /// **'6 Months'**
  String get offload6Months;

  /// No description provided for @offload1Year.
  ///
  /// In en, this message translates to:
  /// **'1+ Years'**
  String get offload1Year;

  /// No description provided for @viewTrash.
  ///
  /// In en, this message translates to:
  /// **'View Trash'**
  String get viewTrash;

  /// No description provided for @viewTrashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View and manage tracks marked for deletion'**
  String get viewTrashSubtitle;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restoreTracks.
  ///
  /// In en, this message translates to:
  /// **'Restore Tracks'**
  String get restoreTracks;

  /// No description provided for @restoredTracks.
  ///
  /// In en, this message translates to:
  /// **'Restored {count, plural, =1{1 track} other{{count} tracks}}'**
  String restoredTracks(int count);

  /// No description provided for @deletePermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete Permanently'**
  String get deletePermanently;

  /// No description provided for @trashEmpty.
  ///
  /// In en, this message translates to:
  /// **'Trash is Empty'**
  String get trashEmpty;

  /// No description provided for @trashEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tracks marked for trash will appear here for 7 days before permanent deletion'**
  String get trashEmptySubtitle;

  /// No description provided for @trashDaysRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day remaining} other{{count} days remaining}}'**
  String trashDaysRemaining(int count);

  /// No description provided for @trashHoursRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour remaining} other{{count} hours remaining}}'**
  String trashHoursRemaining(int count);

  /// No description provided for @trashMinutesRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute remaining} other{{count} minutes remaining}}'**
  String trashMinutesRemaining(int count);

  /// No description provided for @trashDeletingSoon.
  ///
  /// In en, this message translates to:
  /// **'Deleting soon'**
  String get trashDeletingSoon;

  /// No description provided for @showcaseSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get showcaseSkip;

  /// No description provided for @showcaseNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get showcaseNext;

  /// No description provided for @showcaseLibraryTabsDesc.
  ///
  /// In en, this message translates to:
  /// **'Switch between your music library and subscribed podcast RSS feeds.'**
  String get showcaseLibraryTabsDesc;

  /// No description provided for @showcaseFilterDesc.
  ///
  /// In en, this message translates to:
  /// **'Filter and search artists in your library.'**
  String get showcaseFilterDesc;

  /// No description provided for @showcaseLibraryMixtapeDesc.
  ///
  /// In en, this message translates to:
  /// **'Start or join a collaborative Mixtape listening session to sync playback with friends.'**
  String get showcaseLibraryMixtapeDesc;

  /// No description provided for @showcaseImportMediaDesc.
  ///
  /// In en, this message translates to:
  /// **'Scan device folders or remote servers to add audio tracks.'**
  String get showcaseImportMediaDesc;

  /// No description provided for @showcaseSearchDesc.
  ///
  /// In en, this message translates to:
  /// **'Search tracks, albums, and artists across your entire music collection.'**
  String get showcaseSearchDesc;

  /// No description provided for @showcaseArtistHeaderDesc.
  ///
  /// In en, this message translates to:
  /// **'Play all artist songs, shuffle discography, or edit artist details.'**
  String get showcaseArtistHeaderDesc;

  /// No description provided for @showcaseArtistAlbumsFilterDesc.
  ///
  /// In en, this message translates to:
  /// **'Quickly filter the artist albums list.'**
  String get showcaseArtistAlbumsFilterDesc;

  /// No description provided for @showcaseAlbumHeaderDesc.
  ///
  /// In en, this message translates to:
  /// **'Play all album tracks, shuffle, or edit album metadata tags.'**
  String get showcaseAlbumHeaderDesc;

  /// No description provided for @showcaseAlbumTracksFilterDesc.
  ///
  /// In en, this message translates to:
  /// **'Quickly filter tracks within this album.'**
  String get showcaseAlbumTracksFilterDesc;

  /// No description provided for @showcaseTrashDesc.
  ///
  /// In en, this message translates to:
  /// **'Select trashed tracks to restore them back to your library or delete permanently.'**
  String get showcaseTrashDesc;

  /// No description provided for @showcasePlaylistsAddDesc.
  ///
  /// In en, this message translates to:
  /// **'Create standard playlists, generate smart mood playlists, or import remote server playlists.'**
  String get showcasePlaylistsAddDesc;

  /// No description provided for @showcasePlaylistHeaderDesc.
  ///
  /// In en, this message translates to:
  /// **'Play, shuffle, edit playlist details, or reorder and sort tracks.'**
  String get showcasePlaylistHeaderDesc;

  /// No description provided for @showcasePlaylistFilterDesc.
  ///
  /// In en, this message translates to:
  /// **'Search and reorder tracks within this playlist.'**
  String get showcasePlaylistFilterDesc;

  /// No description provided for @showcaseNowPlayingScrubberDesc.
  ///
  /// In en, this message translates to:
  /// **'Seek playback position and view track duration progress.'**
  String get showcaseNowPlayingScrubberDesc;

  /// No description provided for @showcaseNowPlayingControlsDesc.
  ///
  /// In en, this message translates to:
  /// **'Play, pause, skip tracks, and toggle shuffle or repeat modes.'**
  String get showcaseNowPlayingControlsDesc;

  /// No description provided for @showcaseNowPlayingQueueDesc.
  ///
  /// In en, this message translates to:
  /// **'Open the play queue to view, rearrange, and manage upcoming tracks.'**
  String get showcaseNowPlayingQueueDesc;

  /// No description provided for @showcaseNowPlayingLyricsDesc.
  ///
  /// In en, this message translates to:
  /// **'Toggle synchronized lyrics view for songs or view podcast episode notes.'**
  String get showcaseNowPlayingLyricsDesc;

  /// No description provided for @showcaseNowPlayingSleepTimerDesc.
  ///
  /// In en, this message translates to:
  /// **'Set a sleep timer to pause playback after a duration or at the end of track.'**
  String get showcaseNowPlayingSleepTimerDesc;

  /// No description provided for @showcaseLrcTrackPickerDesc.
  ///
  /// In en, this message translates to:
  /// **'Search for a library track to link this LRC lyrics file to.'**
  String get showcaseLrcTrackPickerDesc;

  /// No description provided for @showcaseLyricsSaveDesc.
  ///
  /// In en, this message translates to:
  /// **'Save synchronized LRC timestamps to audio tags or file.'**
  String get showcaseLyricsSaveDesc;

  /// No description provided for @showcaseLyricsWaveformDesc.
  ///
  /// In en, this message translates to:
  /// **'Scrub through audio waveform to fine-tune timestamp accuracy.'**
  String get showcaseLyricsWaveformDesc;

  /// No description provided for @showcaseLyricsLinesDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap lines to synchronize lyrics with audio playback in real-time.'**
  String get showcaseLyricsLinesDesc;

  /// No description provided for @showcaseRemoteAddServerDesc.
  ///
  /// In en, this message translates to:
  /// **'Add new SFTP, Subsonic, or Plex remote streaming servers.'**
  String get showcaseRemoteAddServerDesc;

  /// No description provided for @showcaseRemoteServersDesc.
  ///
  /// In en, this message translates to:
  /// **'Browse remote music libraries, stream audio, or download tracks offline.'**
  String get showcaseRemoteServersDesc;

  /// No description provided for @showcaseRemoteServerTypeDesc.
  ///
  /// In en, this message translates to:
  /// **'Select your server protocol: SFTP for direct SSH file access, Subsonic, or Plex.'**
  String get showcaseRemoteServerTypeDesc;

  /// No description provided for @showcaseRemoteBrowsePathDesc.
  ///
  /// In en, this message translates to:
  /// **'Current remote directory path and server name.'**
  String get showcaseRemoteBrowsePathDesc;

  /// No description provided for @showcaseRemoteBrowseActionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Import remote audio files to library or view active downloads.'**
  String get showcaseRemoteBrowseActionsDesc;

  /// No description provided for @showcaseRemoteDownloadsDesc.
  ///
  /// In en, this message translates to:
  /// **'Monitor active, queued, failed, and completed remote music downloads.'**
  String get showcaseRemoteDownloadsDesc;

  /// No description provided for @showcaseRemoteImportsDesc.
  ///
  /// In en, this message translates to:
  /// **'Track background library sync, metadata extraction, and remote track indexing progress.'**
  String get showcaseRemoteImportsDesc;

  /// No description provided for @showcaseRssFeedHeaderDesc.
  ///
  /// In en, this message translates to:
  /// **'View podcast details, play the latest episode, or update feed metadata.'**
  String get showcaseRssFeedHeaderDesc;

  /// No description provided for @showcaseRssFeedSearchDesc.
  ///
  /// In en, this message translates to:
  /// **'Search through episode titles and sort by release date.'**
  String get showcaseRssFeedSearchDesc;

  /// No description provided for @showcaseAppearanceThemeDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose between dynamic System theme, Light mode, or Dark mode.'**
  String get showcaseAppearanceThemeDesc;

  /// No description provided for @showcaseAppearanceLayoutDesc.
  ///
  /// In en, this message translates to:
  /// **'Switch between compact vertical List layout and rich Media Tile grid layout.'**
  String get showcaseAppearanceLayoutDesc;

  /// No description provided for @showcaseColorSchemeDesc.
  ///
  /// In en, this message translates to:
  /// **'Pick an accent palette to theme all buttons, sliders, and highlights across Ember Audio.'**
  String get showcaseColorSchemeDesc;

  /// No description provided for @showcaseVisualizerStyleDesc.
  ///
  /// In en, this message translates to:
  /// **'Select dynamic audio visualizer render styles: Bars, Waveform, Circular spectrum, or Album Art Bars.'**
  String get showcaseVisualizerStyleDesc;

  /// No description provided for @showcasePlaybackQualityDesc.
  ///
  /// In en, this message translates to:
  /// **'Set default audio bitrate and streaming format for remote playback.'**
  String get showcasePlaybackQualityDesc;

  /// No description provided for @showcasePlaybackBehaviorDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable seamless playback position restore and crossfade transitions between tracks.'**
  String get showcasePlaybackBehaviorDesc;

  /// No description provided for @showcaseDownloadsQualityDesc.
  ///
  /// In en, this message translates to:
  /// **'Select offline audio format and bitrate quality for offline storage.'**
  String get showcaseDownloadsQualityDesc;

  /// No description provided for @showcaseDownloadsConcurrencyDesc.
  ///
  /// In en, this message translates to:
  /// **'Limit parallel background download tasks to balance bandwidth and battery usage.'**
  String get showcaseDownloadsConcurrencyDesc;

  /// No description provided for @showcaseRssAutoCheckDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically scan subscribed podcast feeds for new episodes in the background.'**
  String get showcaseRssAutoCheckDesc;

  /// No description provided for @showcaseRssAutoDownloadDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically download new episodes to local storage when published.'**
  String get showcaseRssAutoDownloadDesc;

  /// No description provided for @showcaseOffloadDownloadsDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically remove downloaded media after a period of inactivity to free local disk space.'**
  String get showcaseOffloadDownloadsDesc;

  /// No description provided for @showcaseTrashBinDesc.
  ///
  /// In en, this message translates to:
  /// **'Manage soft-deleted songs, restore tracks, or empty the trash bin permanently.'**
  String get showcaseTrashBinDesc;

  /// No description provided for @showcaseCrashReportingDesc.
  ///
  /// In en, this message translates to:
  /// **'Toggle anonymous diagnostic error telemetry and crash reporting.'**
  String get showcaseCrashReportingDesc;

  /// No description provided for @showcaseMixtapeHostDesc.
  ///
  /// In en, this message translates to:
  /// **'Host a collaborative listening session to broadcast music and synchronize playback with friends.'**
  String get showcaseMixtapeHostDesc;

  /// No description provided for @showcaseMixtapeJoinDesc.
  ///
  /// In en, this message translates to:
  /// **'Join an active Mixtape session via a 6-digit PIN code or QR code to listen together in real-time.'**
  String get showcaseMixtapeJoinDesc;

  /// No description provided for @showcaseEqualizerEnableDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable or disable custom audio equalization and DSP sound processing.'**
  String get showcaseEqualizerEnableDesc;

  /// No description provided for @showcaseEqualizerPresetsDesc.
  ///
  /// In en, this message translates to:
  /// **'Select from tuned sound presets like Bass Boost, Vocal, or Rock, or save your own custom preset.'**
  String get showcaseEqualizerPresetsDesc;

  /// No description provided for @showcaseEqualizerBandsDesc.
  ///
  /// In en, this message translates to:
  /// **'Fine-tune individual frequency sliders to shape the sound output to your preference.'**
  String get showcaseEqualizerBandsDesc;

  /// No description provided for @showcaseScrobblingLastFmDesc.
  ///
  /// In en, this message translates to:
  /// **'Connect your Last.fm account to automatically log tracks you listen to and sync listening history.'**
  String get showcaseScrobblingLastFmDesc;

  /// No description provided for @showcaseScrobblingListenBrainzDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter your ListenBrainz user token to submit open listening data and discover music insights.'**
  String get showcaseScrobblingListenBrainzDesc;

  /// No description provided for @showcaseNowPlayingSpeedDesc.
  ///
  /// In en, this message translates to:
  /// **'Adjust audio playback rate from 0.5x to 2.0x speed.'**
  String get showcaseNowPlayingSpeedDesc;

  /// No description provided for @showcaseAppearanceDensityDesc.
  ///
  /// In en, this message translates to:
  /// **'Configure information density and visual spacing throughout lists and controls.'**
  String get showcaseAppearanceDensityDesc;

  /// No description provided for @showcasePlaybackCrossfadeDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable smooth audio fading transitions between consecutively playing tracks.'**
  String get showcasePlaybackCrossfadeDesc;

  /// No description provided for @showcasePlaybackNormalizeDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically balance audio loudness to prevent sudden volume spikes across different albums.'**
  String get showcasePlaybackNormalizeDesc;

  /// No description provided for @showcasePlaybackMoodPlaylistDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically refresh dynamic mood-based playlists as your listening habits evolve.'**
  String get showcasePlaybackMoodPlaylistDesc;

  /// No description provided for @showcasePlaybackOfflineOnlyDesc.
  ///
  /// In en, this message translates to:
  /// **'Restrict audio playback to locally downloaded tracks when not connected to Wi-Fi.'**
  String get showcasePlaybackOfflineOnlyDesc;

  /// No description provided for @showcasePlaybackEqualizerDesc.
  ///
  /// In en, this message translates to:
  /// **'Open graphic equalizer to configure frequencies, sound presets, and bass boost.'**
  String get showcasePlaybackEqualizerDesc;

  /// No description provided for @showcaseDownloadsWifiOnlyDesc.
  ///
  /// In en, this message translates to:
  /// **'Prevent cellular data consumption by allowing downloads and update checks only over Wi-Fi.'**
  String get showcaseDownloadsWifiOnlyDesc;

  /// No description provided for @showcaseDownloadsNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Receive notifications or system live activities tracking download progress.'**
  String get showcaseDownloadsNotificationsDesc;

  /// No description provided for @showcaseDownloadsIncompatibleDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically filter out media files unsupported by the player from server browsing.'**
  String get showcaseDownloadsIncompatibleDesc;

  /// No description provided for @showcaseDownloadsDeleteCompletedDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically delete downloaded podcast episode audio files once finished playing.'**
  String get showcaseDownloadsDeleteCompletedDesc;

  /// No description provided for @showcaseDownloadsClearCacheDesc.
  ///
  /// In en, this message translates to:
  /// **'Clean up cached and completed audio downloads to free up device storage.'**
  String get showcaseDownloadsClearCacheDesc;

  /// No description provided for @showcaseRssFrequencyDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose how often the app polls podcast feeds for newly released episodes.'**
  String get showcaseRssFrequencyDesc;

  /// No description provided for @showcaseRssNotificationDesc.
  ///
  /// In en, this message translates to:
  /// **'Receive system push notifications whenever newly checked podcast episodes are available.'**
  String get showcaseRssNotificationDesc;

  /// No description provided for @showcaseLibraryGroupingDesc.
  ///
  /// In en, this message translates to:
  /// **'Select whether artists are categorized primarily by track artist or album artist.'**
  String get showcaseLibraryGroupingDesc;

  /// No description provided for @showcaseRegenerateThumbnailsDesc.
  ///
  /// In en, this message translates to:
  /// **'Rebuild all cached album artwork thumbnails to improve library loading performance.'**
  String get showcaseRegenerateThumbnailsDesc;

  /// No description provided for @showcasePrivacyPolicyDesc.
  ///
  /// In en, this message translates to:
  /// **'Review our transparent privacy policy and information regarding your data security.'**
  String get showcasePrivacyPolicyDesc;

  /// No description provided for @showcaseTermsOfUseDesc.
  ///
  /// In en, this message translates to:
  /// **'View the Standard Apple End User License Agreement (EULA) and legal terms.'**
  String get showcaseTermsOfUseDesc;

  /// No description provided for @showcaseAboutLegalDesc.
  ///
  /// In en, this message translates to:
  /// **'View app version details, open-source library licenses, and project legal disclosures.'**
  String get showcaseAboutLegalDesc;

  /// No description provided for @showcaseExportDiagnosticsDesc.
  ///
  /// In en, this message translates to:
  /// **'Generate and export diagnostic logs and device state to assist with troubleshooting.'**
  String get showcaseExportDiagnosticsDesc;

  /// No description provided for @showcaseResetToursDesc.
  ///
  /// In en, this message translates to:
  /// **'Reset all walkthrough onboarding tours to experience feature guides again.'**
  String get showcaseResetToursDesc;

  /// No description provided for @showcaseScrobblePrefsDesc.
  ///
  /// In en, this message translates to:
  /// **'Manage scrobbling preferences for podcast playback and restrict scrobbling to Wi-Fi.'**
  String get showcaseScrobblePrefsDesc;

  /// No description provided for @showcaseScrobbleQueueDesc.
  ///
  /// In en, this message translates to:
  /// **'View cached scrobbles waiting to be synced and flush pending scrobbles immediately.'**
  String get showcaseScrobbleQueueDesc;

  /// No description provided for @showcaseEqualizerToneDesc.
  ///
  /// In en, this message translates to:
  /// **'Boost bass response or brighten high frequencies with dedicated tone sliders.'**
  String get showcaseEqualizerToneDesc;

  /// No description provided for @showcaseMiniPlayerFavoriteDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart icon to quickly add or remove this track from your favorites.'**
  String get showcaseMiniPlayerFavoriteDesc;

  /// No description provided for @showcaseAlbumFavoriteDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart icon to quickly add or remove this album from your favorites.'**
  String get showcaseAlbumFavoriteDesc;

  /// No description provided for @resetFeatureTours.
  ///
  /// In en, this message translates to:
  /// **'Reset Feature Tours'**
  String get resetFeatureTours;

  /// No description provided for @resetFeatureToursSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Re-enable in-app feature onboarding tours across all pages'**
  String get resetFeatureToursSubtitle;

  /// No description provided for @featureToursResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Feature tours reset. They will show again on each page.'**
  String get featureToursResetSuccess;

  /// No description provided for @pauseEpisode.
  ///
  /// In en, this message translates to:
  /// **'Pause Episode'**
  String get pauseEpisode;

  /// No description provided for @noEpisodesMatching.
  ///
  /// In en, this message translates to:
  /// **'No episodes matching \"{query}\"'**
  String noEpisodesMatching(String query);

  /// No description provided for @podcastEpisodeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 episode} other{{count} episodes}}'**
  String podcastEpisodeCount(int count);

  /// No description provided for @pullDownToRefreshFeed.
  ///
  /// In en, this message translates to:
  /// **'Pull down to refresh the feed'**
  String get pullDownToRefreshFeed;

  /// No description provided for @episodeDescription.
  ///
  /// In en, this message translates to:
  /// **'Episode description'**
  String get episodeDescription;

  /// No description provided for @noDescriptionAvailable.
  ///
  /// In en, this message translates to:
  /// **'No description available for this episode.'**
  String get noDescriptionAvailable;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enableNotifications;

  /// No description provided for @disableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Disable Notifications'**
  String get disableNotifications;

  /// No description provided for @enableAutoDownload.
  ///
  /// In en, this message translates to:
  /// **'Enable Auto-download'**
  String get enableAutoDownload;

  /// No description provided for @disableAutoDownload.
  ///
  /// In en, this message translates to:
  /// **'Disable Auto-download'**
  String get disableAutoDownload;

  /// No description provided for @viewDescription.
  ///
  /// In en, this message translates to:
  /// **'View Description'**
  String get viewDescription;

  /// No description provided for @viewDownloaded.
  ///
  /// In en, this message translates to:
  /// **'View Downloaded'**
  String get viewDownloaded;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloaded;

  /// No description provided for @noDownloadedEpisodes.
  ///
  /// In en, this message translates to:
  /// **'No downloaded episodes'**
  String get noDownloadedEpisodes;

  /// No description provided for @proUnlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'🔥 Welcome to Ember Pro! Cloud Mixtapes unlocked.'**
  String get proUnlockedTitle;

  /// No description provided for @emberPro.
  ///
  /// In en, this message translates to:
  /// **'EMBER PRO'**
  String get emberPro;

  /// No description provided for @emberProActivated.
  ///
  /// In en, this message translates to:
  /// **'All premium features are now unlocked. Jam with friends over cloud relay!'**
  String get emberProActivated;

  /// No description provided for @proPaywallHeadline.
  ///
  /// In en, this message translates to:
  /// **'Host Cloud Mixtapes\nFrom Anywhere'**
  String get proPaywallHeadline;

  /// No description provided for @proPaywallSubheadline.
  ///
  /// In en, this message translates to:
  /// **'Jam with friends across different Wi-Fi and cellular networks with zero configuration.'**
  String get proPaywallSubheadline;

  /// No description provided for @proFeatureCrossNetworkRelayTitle.
  ///
  /// In en, this message translates to:
  /// **'Cross-Network Relay'**
  String get proFeatureCrossNetworkRelayTitle;

  /// No description provided for @proFeatureCrossNetworkRelayDesc.
  ///
  /// In en, this message translates to:
  /// **'Guests join instantly with a 6-letter room code from any network.'**
  String get proFeatureCrossNetworkRelayDesc;

  /// No description provided for @proFeatureSyncPlaybackTitle.
  ///
  /// In en, this message translates to:
  /// **'Sub-50ms Synchronized Playback'**
  String get proFeatureSyncPlaybackTitle;

  /// No description provided for @proFeatureSyncPlaybackDesc.
  ///
  /// In en, this message translates to:
  /// **'Powered by Cloudflare Durable Objects for zero lag queueing & voting.'**
  String get proFeatureSyncPlaybackDesc;

  /// No description provided for @proFeatureArtworkStreamingTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Album Artwork Streaming'**
  String get proFeatureArtworkStreamingTitle;

  /// No description provided for @proFeatureArtworkStreamingDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically encodes and serves high-res album thumbnails to guests.'**
  String get proFeatureArtworkStreamingDesc;

  /// No description provided for @proFeatureUnlimitedFriendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlimited Friends'**
  String get proFeatureUnlimitedFriendsTitle;

  /// No description provided for @proFeatureUnlimitedFriendsDesc.
  ///
  /// In en, this message translates to:
  /// **'Only the host needs Pro — all your friends join for free.'**
  String get proFeatureUnlimitedFriendsDesc;

  /// No description provided for @proPlanAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get proPlanAnnual;

  /// No description provided for @proPlanAnnualBadge.
  ///
  /// In en, this message translates to:
  /// **'BEST VALUE • SAVE 68%'**
  String get proPlanAnnualBadge;

  /// No description provided for @proPlanMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get proPlanMonthly;

  /// No description provided for @proPlanMonthlyBadge.
  ///
  /// In en, this message translates to:
  /// **'SAVE 30%'**
  String get proPlanMonthlyBadge;

  /// No description provided for @proPlanWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get proPlanWeekly;

  /// No description provided for @proPlanWeeklySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Flexible, cancel anytime'**
  String get proPlanWeeklySubtitle;

  /// No description provided for @proConnectingToStore.
  ///
  /// In en, this message translates to:
  /// **'Connecting to store... (Configure StoreKit IAP in App Store Connect)'**
  String get proConnectingToStore;

  /// No description provided for @proContinueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue with Ember Pro'**
  String get proContinueButton;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get restorePurchases;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not Now'**
  String get notNow;

  /// No description provided for @proSubscriptionDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Subscription auto-renews. Cancel anytime in Apple App Store or Google Play Settings.'**
  String get proSubscriptionDisclaimer;

  /// No description provided for @termsOfUseEula.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use (EULA)'**
  String get termsOfUseEula;

  /// No description provided for @cloudRelayServer.
  ///
  /// In en, this message translates to:
  /// **'Cloud Relay Server'**
  String get cloudRelayServer;

  /// No description provided for @cloudRelayServerNotice.
  ///
  /// In en, this message translates to:
  /// **'The official relay (api.emberaud.io) requires an Ember Pro subscription. If you cloned the repo and deployed your own server on Cloudflare or a VPS, enter your server domain here to host for free at your own expense.'**
  String get cloudRelayServerNotice;

  /// No description provided for @customServerDomain.
  ///
  /// In en, this message translates to:
  /// **'Custom Server Domain'**
  String get customServerDomain;

  /// No description provided for @customServerDomainHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. mixtape.yourdomain.com'**
  String get customServerDomainHint;

  /// No description provided for @resetToDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset to Default'**
  String get resetToDefault;

  /// No description provided for @mixtapeSessions.
  ///
  /// In en, this message translates to:
  /// **'Mixtape Sessions'**
  String get mixtapeSessions;

  /// No description provided for @collaborativeListening.
  ///
  /// In en, this message translates to:
  /// **'Collaborative Listening'**
  String get collaborativeListening;

  /// No description provided for @collaborativeListeningSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Jam together over cloud or local Wi-Fi with zero accounts required.'**
  String get collaborativeListeningSubtitle;

  /// No description provided for @startMixtape.
  ///
  /// In en, this message translates to:
  /// **'Start a Mixtape'**
  String get startMixtape;

  /// No description provided for @startMixtapeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Host music playback and let friends queue & vote on tracks'**
  String get startMixtapeSubtitle;

  /// No description provided for @hostDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Host Display Name'**
  String get hostDisplayName;

  /// No description provided for @hostDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Alex'**
  String get hostDisplayNameHint;

  /// No description provided for @cloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get cloud;

  /// No description provided for @selfHostedBadge.
  ///
  /// In en, this message translates to:
  /// **'SELF-HOSTED'**
  String get selfHostedBadge;

  /// No description provided for @localWiFi.
  ///
  /// In en, this message translates to:
  /// **'Local Wi-Fi'**
  String get localWiFi;

  /// No description provided for @startMixtapeButton.
  ///
  /// In en, this message translates to:
  /// **'Start Mixtape'**
  String get startMixtapeButton;

  /// No description provided for @joinMixtape.
  ///
  /// In en, this message translates to:
  /// **'Join a Mixtape'**
  String get joinMixtape;

  /// No description provided for @joinMixtapeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to a nearby session or enter a PIN'**
  String get joinMixtapeSubtitle;

  /// No description provided for @findAndJoinSessions.
  ///
  /// In en, this message translates to:
  /// **'Find & Join Sessions'**
  String get findAndJoinSessions;

  /// No description provided for @addedToMixtapeTrack.
  ///
  /// In en, this message translates to:
  /// **'Added to Mixtape: {title}'**
  String addedToMixtapeTrack(String title);

  /// No description provided for @typeAboveToSearchHost.
  ///
  /// In en, this message translates to:
  /// **'Type above to search the host library'**
  String get typeAboveToSearchHost;

  /// No description provided for @noTracksFoundMatching.
  ///
  /// In en, this message translates to:
  /// **'No tracks found matching \"{query}\"'**
  String noTracksFoundMatching(String query);

  /// No description provided for @changeYourNickname.
  ///
  /// In en, this message translates to:
  /// **'Change Your Nickname'**
  String get changeYourNickname;

  /// No description provided for @nickname.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get nickname;

  /// No description provided for @enterYourNickname.
  ///
  /// In en, this message translates to:
  /// **'Enter your nickname'**
  String get enterYourNickname;

  /// No description provided for @mixtapeSession.
  ///
  /// In en, this message translates to:
  /// **'Mixtape Session'**
  String get mixtapeSession;

  /// No description provided for @notConnectedToMixtape.
  ///
  /// In en, this message translates to:
  /// **'Not connected to a Mixtape session'**
  String get notConnectedToMixtape;

  /// No description provided for @hostMixtapeTitle.
  ///
  /// In en, this message translates to:
  /// **'{nickname}\'s Mixtape'**
  String hostMixtapeTitle(String nickname);

  /// No description provided for @searchHostLibraryAndAdd.
  ///
  /// In en, this message translates to:
  /// **'Search Host Library & Add Songs'**
  String get searchHostLibraryAndAdd;

  /// No description provided for @nowPlayingOnHost.
  ///
  /// In en, this message translates to:
  /// **'NOW PLAYING ON HOST'**
  String get nowPlayingOnHost;

  /// No description provided for @noTrackPlaying.
  ///
  /// In en, this message translates to:
  /// **'No Track Playing'**
  String get noTrackPlaying;

  /// No description provided for @waitingForHostMusic.
  ///
  /// In en, this message translates to:
  /// **'Waiting for host to play music...'**
  String get waitingForHostMusic;

  /// No description provided for @yourIdentity.
  ///
  /// In en, this message translates to:
  /// **'YOUR IDENTITY'**
  String get yourIdentity;

  /// No description provided for @nameLockedByHost.
  ///
  /// In en, this message translates to:
  /// **'Name locked by host'**
  String get nameLockedByHost;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get locked;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @lockedByHost.
  ///
  /// In en, this message translates to:
  /// **'Locked by host'**
  String get lockedByHost;

  /// No description provided for @participantsHeaderCount.
  ///
  /// In en, this message translates to:
  /// **'PARTICIPANTS ({count})'**
  String participantsHeaderCount(int count);

  /// No description provided for @youBadge.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youBadge;

  /// No description provided for @hostBadge.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get hostBadge;

  /// No description provided for @renameYourself.
  ///
  /// In en, this message translates to:
  /// **'Rename yourself'**
  String get renameYourself;

  /// No description provided for @leaveMixtape.
  ///
  /// In en, this message translates to:
  /// **'Leave Mixtape'**
  String get leaveMixtape;

  /// No description provided for @manageGuest.
  ///
  /// In en, this message translates to:
  /// **'Manage Guest'**
  String get manageGuest;

  /// No description provided for @guestNickname.
  ///
  /// In en, this message translates to:
  /// **'Guest Nickname'**
  String get guestNickname;

  /// No description provided for @enterNewNickname.
  ///
  /// In en, this message translates to:
  /// **'Enter new nickname'**
  String get enterNewNickname;

  /// No description provided for @lockName.
  ///
  /// In en, this message translates to:
  /// **'Lock Name'**
  String get lockName;

  /// No description provided for @preventGuestRenaming.
  ///
  /// In en, this message translates to:
  /// **'Prevent guest from renaming themselves'**
  String get preventGuestRenaming;

  /// No description provided for @mixtapeHost.
  ///
  /// In en, this message translates to:
  /// **'Mixtape Host'**
  String get mixtapeHost;

  /// No description provided for @noActiveHostSession.
  ///
  /// In en, this message translates to:
  /// **'No active host session'**
  String get noActiveHostSession;

  /// No description provided for @cloudHostingBadge.
  ///
  /// In en, this message translates to:
  /// **'CLOUD HOSTING'**
  String get cloudHostingBadge;

  /// No description provided for @hostingBadge.
  ///
  /// In en, this message translates to:
  /// **'HOSTING'**
  String get hostingBadge;

  /// No description provided for @roomCodeHeader.
  ///
  /// In en, this message translates to:
  /// **'ROOM CODE'**
  String get roomCodeHeader;

  /// No description provided for @roomPinHeader.
  ///
  /// In en, this message translates to:
  /// **'ROOM PIN'**
  String get roomPinHeader;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy Code'**
  String get copyCode;

  /// No description provided for @copyPin.
  ///
  /// In en, this message translates to:
  /// **'Copy PIN'**
  String get copyPin;

  /// No description provided for @roomCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Room code copied to clipboard'**
  String get roomCodeCopied;

  /// No description provided for @roomPinCopied.
  ///
  /// In en, this message translates to:
  /// **'Room PIN copied to clipboard'**
  String get roomPinCopied;

  /// No description provided for @scanToJoinCloud.
  ///
  /// In en, this message translates to:
  /// **'Scan or open the link from anywhere to join'**
  String get scanToJoinCloud;

  /// No description provided for @scanToJoinLocal.
  ///
  /// In en, this message translates to:
  /// **'Scan with Ember Audio to join the session'**
  String get scanToJoinLocal;

  /// No description provided for @directJoinLink.
  ///
  /// In en, this message translates to:
  /// **'Direct Join Link'**
  String get directJoinLink;

  /// No description provided for @webCompanion.
  ///
  /// In en, this message translates to:
  /// **'Web Companion'**
  String get webCompanion;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get copyLink;

  /// No description provided for @joinLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Join link copied'**
  String get joinLinkCopied;

  /// No description provided for @sessionPermissions.
  ///
  /// In en, this message translates to:
  /// **'SESSION PERMISSIONS'**
  String get sessionPermissions;

  /// No description provided for @guestPlaybackControls.
  ///
  /// In en, this message translates to:
  /// **'Guest playback controls'**
  String get guestPlaybackControls;

  /// No description provided for @allowGuestsToControlPlayback.
  ///
  /// In en, this message translates to:
  /// **'Allow guests to pause, play, and skip songs'**
  String get allowGuestsToControlPlayback;

  /// No description provided for @queueReordering.
  ///
  /// In en, this message translates to:
  /// **'Queue reordering'**
  String get queueReordering;

  /// No description provided for @allowGuestsToReorderQueue.
  ///
  /// In en, this message translates to:
  /// **'Allow guests to change the play order'**
  String get allowGuestsToReorderQueue;

  /// No description provided for @guestTrackSubmissions.
  ///
  /// In en, this message translates to:
  /// **'Guest track submissions'**
  String get guestTrackSubmissions;

  /// No description provided for @allowGuestsToSubmitTracks.
  ///
  /// In en, this message translates to:
  /// **'Allow guests to search and add songs'**
  String get allowGuestsToSubmitTracks;

  /// No description provided for @nameLocked.
  ///
  /// In en, this message translates to:
  /// **'Name locked'**
  String get nameLocked;

  /// No description provided for @unlockGuestName.
  ///
  /// In en, this message translates to:
  /// **'Unlock guest name'**
  String get unlockGuestName;

  /// No description provided for @lockGuestName.
  ///
  /// In en, this message translates to:
  /// **'Lock guest name'**
  String get lockGuestName;

  /// No description provided for @renameGuest.
  ///
  /// In en, this message translates to:
  /// **'Rename guest'**
  String get renameGuest;

  /// No description provided for @removeParticipant.
  ///
  /// In en, this message translates to:
  /// **'Remove Participant'**
  String get removeParticipant;

  /// No description provided for @endMixtapeSession.
  ///
  /// In en, this message translates to:
  /// **'End Mixtape Session'**
  String get endMixtapeSession;

  /// No description provided for @invalidMixtapeQrCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid Mixtape QR Code'**
  String get invalidMixtapeQrCode;

  /// No description provided for @cloudCodeTab.
  ///
  /// In en, this message translates to:
  /// **'Cloud Code'**
  String get cloudCodeTab;

  /// No description provided for @nearbyWifiTab.
  ///
  /// In en, this message translates to:
  /// **'Nearby Wi-Fi'**
  String get nearbyWifiTab;

  /// No description provided for @manualIpTab.
  ///
  /// In en, this message translates to:
  /// **'Manual IP'**
  String get manualIpTab;

  /// No description provided for @yourNicknameOptional.
  ///
  /// In en, this message translates to:
  /// **'Your Nickname (Optional)'**
  String get yourNicknameOptional;

  /// No description provided for @nicknameNatoHint.
  ///
  /// In en, this message translates to:
  /// **'Defaults to NATO letter (e.g. Alfa)'**
  String get nicknameNatoHint;

  /// No description provided for @scanQrCodeToJoin.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code to Join'**
  String get scanQrCodeToJoin;

  /// No description provided for @cloudRoomCodeHeader.
  ///
  /// In en, this message translates to:
  /// **'CLOUD ROOM CODE'**
  String get cloudRoomCodeHeader;

  /// No description provided for @enterRoomCodePrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-letter room code provided by the host.'**
  String get enterRoomCodePrompt;

  /// No description provided for @sixLetterRoomCode.
  ///
  /// In en, this message translates to:
  /// **'6-Letter Room Code'**
  String get sixLetterRoomCode;

  /// No description provided for @pleaseEnterValidRoomCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid 6-letter room code'**
  String get pleaseEnterValidRoomCode;

  /// No description provided for @joinCloudMixtape.
  ///
  /// In en, this message translates to:
  /// **'Join Cloud Mixtape'**
  String get joinCloudMixtape;

  /// No description provided for @scanningLocalWifiForMixtapes.
  ///
  /// In en, this message translates to:
  /// **'Scanning local Wi-Fi for Mixtapes...'**
  String get scanningLocalWifiForMixtapes;

  /// No description provided for @foundSessionsHeader.
  ///
  /// In en, this message translates to:
  /// **'FOUND SESSIONS'**
  String get foundSessionsHeader;

  /// No description provided for @directWifiHeader.
  ///
  /// In en, this message translates to:
  /// **'DIRECT WI-FI CONNECTION'**
  String get directWifiHeader;

  /// No description provided for @hostIpAddress.
  ///
  /// In en, this message translates to:
  /// **'Host IP Address'**
  String get hostIpAddress;

  /// No description provided for @hostIpHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 192.168.1.45'**
  String get hostIpHint;

  /// No description provided for @fourDigitRoomPin.
  ///
  /// In en, this message translates to:
  /// **'4-Digit Room PIN'**
  String get fourDigitRoomPin;

  /// No description provided for @roomPinHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 7842'**
  String get roomPinHint;

  /// No description provided for @pleaseEnterHostIpAndPin.
  ///
  /// In en, this message translates to:
  /// **'Please enter Host IP and PIN'**
  String get pleaseEnterHostIpAndPin;

  /// No description provided for @connectToSession.
  ///
  /// In en, this message translates to:
  /// **'Connect to Session'**
  String get connectToSession;

  /// No description provided for @mixtapeLive.
  ///
  /// In en, this message translates to:
  /// **'Mixtape Live'**
  String get mixtapeLive;

  /// No description provided for @mixtapeActive.
  ///
  /// In en, this message translates to:
  /// **'Mixtape Active'**
  String get mixtapeActive;

  /// No description provided for @mixtape.
  ///
  /// In en, this message translates to:
  /// **'Mixtape'**
  String get mixtape;

  /// No description provided for @addedByParticipant.
  ///
  /// In en, this message translates to:
  /// **'Added by {nickname}'**
  String addedByParticipant(String nickname);

  /// No description provided for @replay10s.
  ///
  /// In en, this message translates to:
  /// **'Replay 10s'**
  String get replay10s;

  /// No description provided for @forward10s.
  ///
  /// In en, this message translates to:
  /// **'Forward 10s'**
  String get forward10s;

  /// No description provided for @noTracksInLibrary.
  ///
  /// In en, this message translates to:
  /// **'No tracks in library'**
  String get noTracksInLibrary;

  /// No description provided for @importSomeMusicFirst.
  ///
  /// In en, this message translates to:
  /// **'Import some music first'**
  String get importSomeMusicFirst;

  /// No description provided for @noTracksMatchingQuery.
  ///
  /// In en, this message translates to:
  /// **'No tracks match \"{query}\"'**
  String noTracksMatchingQuery(String query);

  /// No description provided for @cannotPlayWithoutInternet.
  ///
  /// In en, this message translates to:
  /// **'Cannot play \"{title}\" without an internet connection.'**
  String cannotPlayWithoutInternet(String title);

  /// No description provided for @viewTracks.
  ///
  /// In en, this message translates to:
  /// **'View tracks'**
  String get viewTracks;

  /// No description provided for @inLibrary.
  ///
  /// In en, this message translates to:
  /// **'In library'**
  String get inLibrary;

  /// No description provided for @statusPlayed.
  ///
  /// In en, this message translates to:
  /// **'Played'**
  String get statusPlayed;

  /// No description provided for @versionWithBuild.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String versionWithBuild(String version, String build);

  /// No description provided for @versionWithoutBuild.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionWithoutBuild(String version);

  /// No description provided for @madeWithLove.
  ///
  /// In en, this message translates to:
  /// **'Made with ❤️ by humans.'**
  String get madeWithLove;

  /// No description provided for @searchSongsArtistsAlbumsHint.
  ///
  /// In en, this message translates to:
  /// **'Search songs, artists, albums...'**
  String get searchSongsArtistsAlbumsHint;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @mixtapeConnectedSelfHostedRelay.
  ///
  /// In en, this message translates to:
  /// **'Connected to your self-hosted relay at {host}.'**
  String mixtapeConnectedSelfHostedRelay(String host);

  /// No description provided for @mixtapeCloudGuestsInfo.
  ///
  /// In en, this message translates to:
  /// **'Guests can join from cellular data or any Wi-Fi using a 6-letter room code.'**
  String get mixtapeCloudGuestsInfo;

  /// No description provided for @mixtapeLocalWifiGuestsInfo.
  ///
  /// In en, this message translates to:
  /// **'Guests must be on the same local Wi-Fi network.'**
  String get mixtapeLocalWifiGuestsInfo;

  /// No description provided for @mixtapeCustomRelayStatus.
  ///
  /// In en, this message translates to:
  /// **'Relay: {host} (Custom Free)'**
  String mixtapeCustomRelayStatus(String host);

  /// No description provided for @mixtapeOfficialRelayStatus.
  ///
  /// In en, this message translates to:
  /// **'Relay: api.emberaud.io (Official)'**
  String get mixtapeOfficialRelayStatus;

  /// No description provided for @sleepTimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep Timer'**
  String get sleepTimer;

  /// No description provided for @sleepTimerTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn Off Timer'**
  String get sleepTimerTurnOff;

  /// No description provided for @sleepTimerEndOfTrack.
  ///
  /// In en, this message translates to:
  /// **'End of current track'**
  String get sleepTimerEndOfTrack;

  /// No description provided for @sleepTimerEndOfEpisode.
  ///
  /// In en, this message translates to:
  /// **'End of current episode'**
  String get sleepTimerEndOfEpisode;

  /// No description provided for @sleepTimerFadeOut.
  ///
  /// In en, this message translates to:
  /// **'Fade out audio'**
  String get sleepTimerFadeOut;

  /// No description provided for @sleepTimerFadeOutDesc.
  ///
  /// In en, this message translates to:
  /// **'Gradually lowers volume over the final 30 seconds'**
  String get sleepTimerFadeOutDesc;

  /// No description provided for @sleepTimerCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom time'**
  String get sleepTimerCustom;

  /// No description provided for @sleepTimerAdd5Min.
  ///
  /// In en, this message translates to:
  /// **'+5 min'**
  String get sleepTimerAdd5Min;

  /// No description provided for @sleepTimerAdd15Min.
  ///
  /// In en, this message translates to:
  /// **'+15 min'**
  String get sleepTimerAdd15Min;

  /// No description provided for @sleepTimerCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer turned off'**
  String get sleepTimerCancelled;

  /// No description provided for @sleepTimerSetFor.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer set for {time}'**
  String sleepTimerSetFor(String time);

  /// No description provided for @sleepTimerActive.
  ///
  /// In en, this message translates to:
  /// **'Sleep Timer: {time}'**
  String sleepTimerActive(String time);

  /// No description provided for @sleepTimerMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String sleepTimerMinutes(int count);

  /// Title for Equalizer screen and settings
  ///
  /// In en, this message translates to:
  /// **'Equalizer'**
  String get equalizer;

  /// Toggle to enable or disable audio equalizer
  ///
  /// In en, this message translates to:
  /// **'Enable Equalizer'**
  String get equalizerEnable;

  /// Subtitle describing equalizer features in settings
  ///
  /// In en, this message translates to:
  /// **'Adjust 10-band frequency response and tone controls'**
  String get equalizerDescription;

  /// Label for equalizer presets section
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get equalizerPresets;

  /// Label for single equalizer preset
  ///
  /// In en, this message translates to:
  /// **'Preset'**
  String get equalizerPreset;

  /// Button to reset equalizer to flat
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get equalizerReset;

  /// Button to save current equalizer as custom preset
  ///
  /// In en, this message translates to:
  /// **'Save Preset'**
  String get equalizerSavePreset;

  /// Input field label for custom preset name
  ///
  /// In en, this message translates to:
  /// **'Preset Name'**
  String get equalizerPresetName;

  /// Button or dialog title to delete custom preset
  ///
  /// In en, this message translates to:
  /// **'Delete Preset'**
  String get equalizerDeletePreset;

  /// Label indicating custom user-adjusted equalizer setting
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get equalizerCustom;

  /// Label for tone controls section adjusting bass boost and treble
  ///
  /// In en, this message translates to:
  /// **'Tone Controls'**
  String get equalizerToneControls;

  /// Label for bass boost tone slider
  ///
  /// In en, this message translates to:
  /// **'Bass Boost'**
  String get equalizerBassBoost;

  /// Label for treble tone slider
  ///
  /// In en, this message translates to:
  /// **'Treble'**
  String get equalizerTrebleBoost;

  /// Equalizer preset name: Flat
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get equalizerPresetFlat;

  /// Equalizer preset name: Acoustic
  ///
  /// In en, this message translates to:
  /// **'Acoustic'**
  String get equalizerPresetAcoustic;

  /// Equalizer preset name: Bass Booster
  ///
  /// In en, this message translates to:
  /// **'Bass Booster'**
  String get equalizerPresetBassBooster;

  /// Equalizer preset name: Bass Reducer
  ///
  /// In en, this message translates to:
  /// **'Bass Reducer'**
  String get equalizerPresetBassReducer;

  /// Equalizer preset name: Classical
  ///
  /// In en, this message translates to:
  /// **'Classical'**
  String get equalizerPresetClassical;

  /// Equalizer preset name: Electronic
  ///
  /// In en, this message translates to:
  /// **'Electronic'**
  String get equalizerPresetElectronic;

  /// Equalizer preset name: Hip-Hop
  ///
  /// In en, this message translates to:
  /// **'Hip-Hop'**
  String get equalizerPresetHipHop;

  /// Equalizer preset name: Pop
  ///
  /// In en, this message translates to:
  /// **'Pop'**
  String get equalizerPresetPop;

  /// Equalizer preset name: Rock
  ///
  /// In en, this message translates to:
  /// **'Rock'**
  String get equalizerPresetRock;

  /// Equalizer preset name: Vocal Boost
  ///
  /// In en, this message translates to:
  /// **'Vocal Boost'**
  String get equalizerPresetVocalBoost;

  /// Toast message after saving custom preset
  ///
  /// In en, this message translates to:
  /// **'Preset \"{name}\" saved'**
  String equalizerPresetSaved(String name);

  /// Toast message after deleting custom preset
  ///
  /// In en, this message translates to:
  /// **'Preset \"{name}\" deleted'**
  String equalizerPresetDeleted(String name);

  /// Title for favorites smart playlist and section
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// Label for favorite action or state
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favorite;

  /// Tooltip or menu item to add track to favorites
  ///
  /// In en, this message translates to:
  /// **'Add to Favorites'**
  String get addToFavorites;

  /// Tooltip or menu item to remove track from favorites
  ///
  /// In en, this message translates to:
  /// **'Remove from Favorites'**
  String get removeFromFavorites;

  /// Snackbar message when a track is added to favorites
  ///
  /// In en, this message translates to:
  /// **'Added to Favorites'**
  String get addedToFavorites;

  /// Snackbar message when a track is removed from favorites
  ///
  /// In en, this message translates to:
  /// **'Removed from Favorites'**
  String get removedFromFavorites;

  /// Description subtitle for favorites playlist
  ///
  /// In en, this message translates to:
  /// **'Your favorite tracks'**
  String get favoritesDescription;

  /// Empty state title when no favorites are saved
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavoritesYet;

  /// Empty state subtitle with instructions to add favorites
  ///
  /// In en, this message translates to:
  /// **'Tap the heart icon on any song to save it to your favorites'**
  String get noFavoritesYetDesc;

  /// Header title for audio routing bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Audio Output'**
  String get audioOutput;

  /// Label indicating output is wireless
  ///
  /// In en, this message translates to:
  /// **'Wireless Audio'**
  String get wirelessAudio;

  /// Label indicating standard wired or device speaker output
  ///
  /// In en, this message translates to:
  /// **'Built-in / Wired Output'**
  String get standardAudioOutput;

  /// Audio output device name for phone speaker
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get speaker;

  /// Audio output device name for wired headphones
  ///
  /// In en, this message translates to:
  /// **'Headphones'**
  String get headphones;

  /// Audio output device name for Bluetooth
  ///
  /// In en, this message translates to:
  /// **'Bluetooth'**
  String get bluetooth;

  /// Audio output device name for Apple AirPlay
  ///
  /// In en, this message translates to:
  /// **'AirPlay'**
  String get airPlay;

  /// Audio output device name for Cast audio
  ///
  /// In en, this message translates to:
  /// **'Cast / Wireless Audio'**
  String get castAudio;

  /// Status text showing currently connected audio device
  ///
  /// In en, this message translates to:
  /// **'Connected to {device}'**
  String connectedTo(String device);

  /// Action button text to open native iOS AirPlay route picker
  ///
  /// In en, this message translates to:
  /// **'AirPlay & Bluetooth'**
  String get airPlayOrBluetooth;

  /// Action button text to switch audio device
  ///
  /// In en, this message translates to:
  /// **'Switch Audio Device'**
  String get switchAudioDevice;

  /// Badge indicating the current active audio route
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeRoute;

  /// Setting title for offline playback enforcement off Wi-Fi or in airplane mode
  ///
  /// In en, this message translates to:
  /// **'Only Play Downloaded Content Off Wi-Fi / Airplane Mode'**
  String get offlineOnlyWhenNoWifi;

  /// Setting description for offline playback enforcement
  ///
  /// In en, this message translates to:
  /// **'Prevents streaming remote files when in Airplane Mode or disconnected from Wi-Fi.'**
  String get offlineOnlyWhenNoWifiDesc;

  /// Prompt when remote track cannot be played due to offline enforcement
  ///
  /// In en, this message translates to:
  /// **'Track not downloaded for offline playback.'**
  String get trackNotDownloadedForOfflinePlayback;

  /// Navigation title and section header for music scrobbling
  ///
  /// In en, this message translates to:
  /// **'Scrobbling'**
  String get scrobbling;

  /// Switch tile title to enable Last.fm scrobbling
  ///
  /// In en, this message translates to:
  /// **'Enable Last.fm'**
  String get enableLastFm;

  /// Switch tile title to enable ListenBrainz scrobbling
  ///
  /// In en, this message translates to:
  /// **'Enable ListenBrainz'**
  String get enableListenBrainz;

  /// Platform title for Last.fm
  ///
  /// In en, this message translates to:
  /// **'Last.fm'**
  String get lastFm;

  /// Account configuration tile title for Last.fm
  ///
  /// In en, this message translates to:
  /// **'Last.fm Account'**
  String get lastFmAccount;

  /// Privacy notice in Last.fm login dialog stating credentials are only shared with Last.fm
  ///
  /// In en, this message translates to:
  /// **'Your credentials are only shared with Last.fm and are never shared with anyone else.'**
  String get lastFmCredentialsNotice;

  /// Platform title for ListenBrainz
  ///
  /// In en, this message translates to:
  /// **'ListenBrainz'**
  String get listenBrainz;

  /// Account configuration tile title for ListenBrainz
  ///
  /// In en, this message translates to:
  /// **'ListenBrainz Account'**
  String get listenBrainzAccount;

  /// Privacy notice in ListenBrainz login dialog stating token is only shared with ListenBrainz
  ///
  /// In en, this message translates to:
  /// **'Your token is only shared with ListenBrainz and is never shared with anyone else.'**
  String get listenBrainzCredentialsNotice;

  /// Prompt to log into Last.fm
  ///
  /// In en, this message translates to:
  /// **'Log in to scrobble your music history'**
  String get logInToScrobble;

  /// Prompt to enter ListenBrainz user token
  ///
  /// In en, this message translates to:
  /// **'Enter user token from ListenBrainz profile'**
  String get enterUserToken;

  /// Status text showing connected username
  ///
  /// In en, this message translates to:
  /// **'Connected as {username}'**
  String authenticatedAs(String username);

  /// Account status when disconnected
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get notConnected;

  /// Action button to connect account
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// Label for API token input
  ///
  /// In en, this message translates to:
  /// **'User Token'**
  String get userToken;

  /// Setting title to scrobble podcast episodes
  ///
  /// In en, this message translates to:
  /// **'Scrobble Podcasts'**
  String get scrobblePodcasts;

  /// Setting description to scrobble podcast episodes
  ///
  /// In en, this message translates to:
  /// **'Submit playback history for podcast episodes'**
  String get scrobblePodcastsDesc;

  /// Setting title to restrict scrobbling to Wi-Fi
  ///
  /// In en, this message translates to:
  /// **'Only Scrobble on Wi-Fi'**
  String get scrobbleWifiOnly;

  /// Setting description to restrict scrobbling to Wi-Fi
  ///
  /// In en, this message translates to:
  /// **'Queue scrobbles while on cellular and submit when connected to Wi-Fi'**
  String get scrobbleWifiOnlyDesc;

  /// Section header for queued offline scrobbles
  ///
  /// In en, this message translates to:
  /// **'Pending Scrobbles'**
  String get pendingScrobbles;

  /// Pending scrobble queue count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No pending scrobbles} =1{1 pending scrobble} other{{count} pending scrobbles}}'**
  String pendingScrobblesCount(num count);

  /// Description of offline scrobble queue auto-sync
  ///
  /// In en, this message translates to:
  /// **'Offline scrobbles sync automatically when reconnected'**
  String get offlineQueueSyncDesc;

  /// Button to immediately flush pending offline scrobbles
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get flushScrobblesNow;

  /// Notification message when pending scrobbles are submitted
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No pending scrobbles to sync} =1{Synced 1 scrobble} other{Synced {count} scrobbles}}'**
  String scrobblesFlushed(num count);

  /// Title of tile to export an anonymized diagnostic report
  ///
  /// In en, this message translates to:
  /// **'Export Diagnostic Report'**
  String get exportDiagnosticReport;

  /// Subtitle describing the diagnostic report export
  ///
  /// In en, this message translates to:
  /// **'Generate and share an anonymized report for troubleshooting'**
  String get exportDiagnosticReportSubtitle;

  /// Subtitle for Terms of Use linking to Apple EULA
  ///
  /// In en, this message translates to:
  /// **'Apple Standard EULA (App Store distribution; source is AGPL-3.0)'**
  String get termsOfUseSubtitle;

  /// Button to view online documentation or legal policies
  ///
  /// In en, this message translates to:
  /// **'View Online'**
  String get viewOnline;

  /// Menu action to delete a locally downloaded remote track and revert it to stream from its remote source
  ///
  /// In en, this message translates to:
  /// **'Offload'**
  String get offload;

  /// No description provided for @trackOffloaded.
  ///
  /// In en, this message translates to:
  /// **'Offloaded \"{title}\"'**
  String trackOffloaded(String title);

  /// No description provided for @offloadedTracksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Offloaded 1 track} other{Offloaded {count} tracks}}'**
  String offloadedTracksCount(int count);

  /// No description provided for @offloadingTracksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Offloading 1 track...} other{Offloading {count} tracks...}}'**
  String offloadingTracksCount(int count);

  /// No description provided for @tracksRemainingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 left ({duration} left)} other{{count} left ({duration} left)}}'**
  String tracksRemainingSubtitle(int count, String duration);

  /// Option to group library by album
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get libraryGroupAlbum;

  /// Label for selecting how long offline-only off Wi-Fi mode stays enabled
  ///
  /// In en, this message translates to:
  /// **'Keep Enabled For'**
  String get offlineOnlyDuration;

  /// Option to keep offline-only off Wi-Fi mode enabled until manually turned off
  ///
  /// In en, this message translates to:
  /// **'Until turned off'**
  String get offlineOnlyDurationUntilTurnedOff;

  /// Description when offline-only off Wi-Fi mode has no automatic turn-off timer
  ///
  /// In en, this message translates to:
  /// **'Remains active until you turn this setting off.'**
  String get offlineOnlyDurationUntilTurnedOffDesc;

  /// 30 minutes duration option for offline-only off Wi-Fi mode
  ///
  /// In en, this message translates to:
  /// **'30 minutes'**
  String get offlineOnlyDuration30Min;

  /// 1 hour duration option for offline-only off Wi-Fi mode
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get offlineOnlyDuration1Hour;

  /// 2 hours duration option for offline-only off Wi-Fi mode
  ///
  /// In en, this message translates to:
  /// **'2 hours'**
  String get offlineOnlyDuration2Hours;

  /// 4 hours duration option for offline-only off Wi-Fi mode
  ///
  /// In en, this message translates to:
  /// **'4 hours'**
  String get offlineOnlyDuration4Hours;

  /// 8 hours duration option for offline-only off Wi-Fi mode
  ///
  /// In en, this message translates to:
  /// **'8 hours'**
  String get offlineOnlyDuration8Hours;

  /// 12 hours duration option for offline-only off Wi-Fi mode
  ///
  /// In en, this message translates to:
  /// **'12 hours'**
  String get offlineOnlyDuration12Hours;

  /// 24 hours duration option for offline-only off Wi-Fi mode
  ///
  /// In en, this message translates to:
  /// **'24 hours'**
  String get offlineOnlyDuration24Hours;

  /// Subtitle showing when timed offline-only off Wi-Fi mode will automatically turn off today
  ///
  /// In en, this message translates to:
  /// **'Automatically turns off at {time}.'**
  String offlineOnlyTurnsOffAt(String time);

  /// Subtitle showing when timed offline-only off Wi-Fi mode will automatically turn off tomorrow
  ///
  /// In en, this message translates to:
  /// **'Automatically turns off tomorrow at {time}.'**
  String offlineOnlyTurnsOffTomorrowAt(String time);

  /// Action to download all remote tracks in a playlist for offline playback
  ///
  /// In en, this message translates to:
  /// **'Download all tracks'**
  String get downloadAllTracks;

  /// Title of dialog asking whether to start a new queue or use the current queue when starting a Mixtape session
  ///
  /// In en, this message translates to:
  /// **'Mixtape Queue'**
  String get mixtapeQueueDialogTitle;

  /// Body message asking whether to start a new queue or keep using the current queue for the Mixtape session
  ///
  /// In en, this message translates to:
  /// **'You currently have {count, plural, =1{1 upcoming track} other{{count} upcoming tracks}} in your queue. Would you like to start a new queue or use your current queue for this Mixtape session?'**
  String mixtapeQueueDialogMessage(int count);

  /// Button label to clear upcoming tracks and start a fresh queue for the Mixtape session
  ///
  /// In en, this message translates to:
  /// **'Start New Queue'**
  String get startNewQueue;

  /// Button label to keep the existing queue for the Mixtape session
  ///
  /// In en, this message translates to:
  /// **'Use Current Queue'**
  String get useCurrentQueue;

  /// Prompt text asking the user to enter the 4-digit room PIN for a discovered nearby Mixtape session
  ///
  /// In en, this message translates to:
  /// **'Enter the 4-digit PIN shown on the host device to join {sessionName}.'**
  String enterRoomPinPrompt(String sessionName);

  /// Dialog title asking the user to confirm connecting to a non-official host from a scanned QR code
  ///
  /// In en, this message translates to:
  /// **'Connect to Host?'**
  String get confirmExternalHostTitle;

  /// Dialog body warning the user of the target host before joining via QR code
  ///
  /// In en, this message translates to:
  /// **'This QR code points to {host}. Only join Mixtape sessions hosted by people you trust.'**
  String confirmExternalHostMessage(String host);

  /// No description provided for @hideFromMixtapeSearch.
  ///
  /// In en, this message translates to:
  /// **'Hide from Mixtape Search'**
  String get hideFromMixtapeSearch;

  /// No description provided for @unhideFromMixtapeSearch.
  ///
  /// In en, this message translates to:
  /// **'Unhide from Mixtape Search'**
  String get unhideFromMixtapeSearch;

  /// No description provided for @hiddenFromMixtapeSearch.
  ///
  /// In en, this message translates to:
  /// **'Hidden from Mixtape search'**
  String get hiddenFromMixtapeSearch;

  /// No description provided for @unhiddenFromMixtapeSearch.
  ///
  /// In en, this message translates to:
  /// **'Visible in Mixtape search'**
  String get unhiddenFromMixtapeSearch;

  /// No description provided for @mixtapeLocalIdleKeepOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Keep Ember open or start playing a track so guests on Wi-Fi can stay connected and search.'**
  String get mixtapeLocalIdleKeepOpenHint;

  /// No description provided for @keepScreenOn.
  ///
  /// In en, this message translates to:
  /// **'Keep Screen On'**
  String get keepScreenOn;

  /// No description provided for @keepScreenOnWhileHostingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Prevent the display from auto-locking during this Mixtape session'**
  String get keepScreenOnWhileHostingSubtitle;

  /// No description provided for @keepScreenOnDefaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically keep the screen awake while hosting a Mixtape'**
  String get keepScreenOnDefaultSubtitle;

  /// No description provided for @mixtapeSectionGuestSearch.
  ///
  /// In en, this message translates to:
  /// **'Guest Search & Content'**
  String get mixtapeSectionGuestSearch;

  /// No description provided for @mixtapeSectionHostingDefaults.
  ///
  /// In en, this message translates to:
  /// **'Hosting Defaults'**
  String get mixtapeSectionHostingDefaults;

  /// No description provided for @mixtapeSectionDefaultPermissions.
  ///
  /// In en, this message translates to:
  /// **'Default Session Permissions'**
  String get mixtapeSectionDefaultPermissions;

  /// No description provided for @mixtapeSectionSessionLimits.
  ///
  /// In en, this message translates to:
  /// **'Session Limits'**
  String get mixtapeSectionSessionLimits;

  /// No description provided for @mixtapeSectionNetworkRelay.
  ///
  /// In en, this message translates to:
  /// **'Network & Relay'**
  String get mixtapeSectionNetworkRelay;

  /// No description provided for @mixtapeHiddenItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hidden from Mixtape Search'**
  String get mixtapeHiddenItemsTitle;

  /// No description provided for @mixtapeHiddenItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} hidden'**
  String mixtapeHiddenItemsCount(int count);

  /// No description provided for @mixtapeHiddenItemsNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get mixtapeHiddenItemsNone;

  /// No description provided for @mixtapeHiddenItemsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tracks, albums, or artists are hidden from Mixtape guest search.'**
  String get mixtapeHiddenItemsEmpty;

  /// No description provided for @mixtapeUnhideAll.
  ///
  /// In en, this message translates to:
  /// **'Unhide All'**
  String get mixtapeUnhideAll;

  /// No description provided for @mixtapeUnhideAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Make all hidden tracks, albums, and artists visible in guest Mixtape searches again?'**
  String get mixtapeUnhideAllConfirm;

  /// No description provided for @mixtapeHideExplicit.
  ///
  /// In en, this message translates to:
  /// **'Hide Explicit Tracks'**
  String get mixtapeHideExplicit;

  /// No description provided for @mixtapeHideExplicitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exclude explicit tracks from guest Mixtape searches and requests'**
  String get mixtapeHideExplicitSubtitle;

  /// No description provided for @mixtapeDefaultHostNickname.
  ///
  /// In en, this message translates to:
  /// **'Default Host Nickname'**
  String get mixtapeDefaultHostNickname;

  /// No description provided for @mixtapeDefaultHostingMode.
  ///
  /// In en, this message translates to:
  /// **'Default Hosting Mode'**
  String get mixtapeDefaultHostingMode;

  /// No description provided for @mixtapeQueueStartBehavior.
  ///
  /// In en, this message translates to:
  /// **'Queue Behavior on Start'**
  String get mixtapeQueueStartBehavior;

  /// No description provided for @mixtapeQueueBehaviorAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask every time'**
  String get mixtapeQueueBehaviorAsk;

  /// No description provided for @mixtapeQueueBehaviorStartNew.
  ///
  /// In en, this message translates to:
  /// **'Always start new queue'**
  String get mixtapeQueueBehaviorStartNew;

  /// No description provided for @mixtapeQueueBehaviorUseCurrent.
  ///
  /// In en, this message translates to:
  /// **'Always use current queue'**
  String get mixtapeQueueBehaviorUseCurrent;

  /// No description provided for @guestTrackRemoval.
  ///
  /// In en, this message translates to:
  /// **'Guest Track Removal'**
  String get guestTrackRemoval;

  /// No description provided for @allowGuestsToRemoveTracks.
  ///
  /// In en, this message translates to:
  /// **'Allow guests to remove any track from the queue'**
  String get allowGuestsToRemoveTracks;

  /// No description provided for @lockGuestNicknamesByDefault.
  ///
  /// In en, this message translates to:
  /// **'Lock Guest Nicknames by Default'**
  String get lockGuestNicknamesByDefault;

  /// No description provided for @lockGuestNicknamesByDefaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep assigned guest nicknames locked unless unlocked by host'**
  String get lockGuestNicknamesByDefaultSubtitle;

  /// No description provided for @mixtapeMaxGuests.
  ///
  /// In en, this message translates to:
  /// **'Max Guests'**
  String get mixtapeMaxGuests;

  /// No description provided for @mixtapeMaxQueueLength.
  ///
  /// In en, this message translates to:
  /// **'Max Queue Length'**
  String get mixtapeMaxQueueLength;

  /// No description provided for @mixtapeLocalServerPort.
  ///
  /// In en, this message translates to:
  /// **'Local Wi-Fi Server Port'**
  String get mixtapeLocalServerPort;

  /// No description provided for @mixtapeLocalServerPortHint.
  ///
  /// In en, this message translates to:
  /// **'1024 – 65535 (default 8080)'**
  String get mixtapeLocalServerPortHint;

  /// No description provided for @mixtapeInvalidPortRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a port between 1024 and 65535.'**
  String get mixtapeInvalidPortRange;

  /// No description provided for @screenOrientation.
  ///
  /// In en, this message translates to:
  /// **'Screen orientation'**
  String get screenOrientation;

  /// No description provided for @orientationSystem.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get orientationSystem;

  /// No description provided for @orientationSystemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follow device rotation.'**
  String get orientationSystemSubtitle;

  /// No description provided for @orientationPortrait.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get orientationPortrait;

  /// No description provided for @orientationPortraitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lock the app in vertical orientation.'**
  String get orientationPortraitSubtitle;

  /// No description provided for @orientationLandscape.
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get orientationLandscape;

  /// No description provided for @orientationLandscapeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lock the app in horizontal orientation.'**
  String get orientationLandscapeSubtitle;

  /// No description provided for @showcaseAppearanceOrientationDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose whether the app rotates automatically or stays locked in portrait or landscape mode.'**
  String get showcaseAppearanceOrientationDesc;

  /// Settings tile title linking to the AGPL-3.0 source repository
  ///
  /// In en, this message translates to:
  /// **'Source Code & License (AGPL-3.0)'**
  String get sourceCodeAndLicenseTitle;

  /// Settings tile subtitle for AGPL-3.0 source code
  ///
  /// In en, this message translates to:
  /// **'Free software under GNU AGPL-3.0 · View source on GitHub'**
  String get sourceCodeAndLicenseSubtitle;

  /// Showcase tooltip description for Source Code & License tile
  ///
  /// In en, this message translates to:
  /// **'View Ember Audio\'s public source code repository and GNU AGPL-3.0 license.'**
  String get showcaseSourceCodeDesc;

  /// Section title for AGPL-3.0 license notice in About dialog
  ///
  /// In en, this message translates to:
  /// **'License & Source Code'**
  String get aboutLicenseTitle;

  /// AGPL-3.0 Appropriate Legal Notice (copyright, license, no warranty)
  ///
  /// In en, this message translates to:
  /// **'Copyright © 2026 Morning Light Development LLC.\nEmber Audio is free software licensed under the GNU Affero General Public License v3.0 or later (AGPL-3.0-or-later), with Section 7 exceptions for app store distribution and platform SDKs. You may convey and modify it under AGPL-3.0. This program comes with ABSOLUTELY NO WARRANTY.'**
  String get aboutLicenseBody;

  /// LGPL attribution notice for FFmpeg and libmpv
  ///
  /// In en, this message translates to:
  /// **'Audio playback dynamically links FFmpeg (GNU LGPL-3.0+) and libmpv (GNU LGPL-2.1+) via media_kit_libs_audio. Open Source Licenses below contains the full AGPL-3.0, LGPL-3.0, LGPL-2.1, and third-party notices.'**
  String get aboutMediaEngineCreditsBody;

  /// Button label to open the GitHub source repository
  ///
  /// In en, this message translates to:
  /// **'Source Code (GitHub)'**
  String get sourceCodeGithub;

  /// Compact legal link label for AGPL-3.0 license on paywall
  ///
  /// In en, this message translates to:
  /// **'License (AGPL-3.0)'**
  String get licenseAgplLabel;

  /// Setting title for maximum local storage budget for downloaded audio
  ///
  /// In en, this message translates to:
  /// **'Download Storage Limit'**
  String get downloadStorageLimit;

  /// Setting subtitle explaining the download storage cap and 500 MB device free-space safety buffer
  ///
  /// In en, this message translates to:
  /// **'Maximum storage for downloaded audio. At least 500 MB of device space is always kept free.'**
  String get downloadStorageLimitDesc;

  /// Dropdown option meaning no app-imposed download storage cap
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get downloadStorageLimitUnlimited;

  /// Dropdown option showing a download storage cap in gigabytes
  ///
  /// In en, this message translates to:
  /// **'{gb} GB'**
  String downloadStorageLimitGb(int gb);

  /// Status text showing current downloaded audio storage used
  ///
  /// In en, this message translates to:
  /// **'Using {used}'**
  String downloadStorageUsage(String used);

  /// Status text showing current downloaded audio storage used out of configured limit
  ///
  /// In en, this message translates to:
  /// **'Using {used} of {limit}'**
  String downloadStorageUsageOfLimit(String used, String limit);

  /// Showcase tooltip description for Download Storage Limit setting
  ///
  /// In en, this message translates to:
  /// **'Cap how much local storage downloaded tracks and podcasts can use. At least 500 MB of device space is always kept free.'**
  String get showcaseDownloadsStorageLimitDesc;

  /// Tooltip for button that collapses the full-screen now playing view
  ///
  /// In en, this message translates to:
  /// **'Collapse player'**
  String get collapsePlayer;

  /// Semantic label announced while audio playback is buffering
  ///
  /// In en, this message translates to:
  /// **'Buffering'**
  String get buffering;

  /// Semantic label for the audio playback seekbar slider
  ///
  /// In en, this message translates to:
  /// **'Playback position'**
  String get playbackPosition;

  /// Tooltip for button that clears a text or search field
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// Tooltip or label for button that confirms and closes a panel
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Tooltip for button that edits an item
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Tooltip for button that zooms in on an image
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// Tooltip for button that zooms out on an image
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// Semantic action to switch the now playing display to the audio visualizer
  ///
  /// In en, this message translates to:
  /// **'Switch to visualizer'**
  String get switchToVisualizer;

  /// Semantic action to switch the now playing display to album artwork
  ///
  /// In en, this message translates to:
  /// **'Switch to artwork'**
  String get switchToArtwork;

  /// Tooltip and semantic label when shuffle playback is enabled
  ///
  /// In en, this message translates to:
  /// **'Shuffle: On'**
  String get shuffleOn;

  /// Tooltip and semantic label when shuffle playback is disabled
  ///
  /// In en, this message translates to:
  /// **'Shuffle: Off'**
  String get shuffleOff;

  /// Tooltip and semantic label when repeat mode is off
  ///
  /// In en, this message translates to:
  /// **'Repeat: Off'**
  String get repeatOff;

  /// Tooltip and semantic label when repeat all mode is active
  ///
  /// In en, this message translates to:
  /// **'Repeat: All'**
  String get repeatAll;

  /// Tooltip and semantic label when repeat one track mode is active
  ///
  /// In en, this message translates to:
  /// **'Repeat: One'**
  String get repeatOne;

  /// Semantic status label indicating audio is currently playing
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get playbackStatusPlaying;

  /// Semantic status label indicating audio is currently paused
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get playbackStatusPaused;

  /// Label for the remote server name text field
  ///
  /// In en, this message translates to:
  /// **'Server name'**
  String get serverName;

  /// Validation error shown when a required form field is empty
  ///
  /// In en, this message translates to:
  /// **'{field} is required'**
  String fieldRequired(String field);

  /// Validation error shown when a server port is outside 1 to 65535
  ///
  /// In en, this message translates to:
  /// **'Enter a valid port (1–65535)'**
  String get invalidPortRange;

  /// Validation error shown when a server URL uses an unsupported scheme
  ///
  /// In en, this message translates to:
  /// **'URL must start with http:// or https://'**
  String get invalidServerUrlScheme;

  /// Tooltip for button that reveals an obscured password or token field
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// Tooltip for button that hides a visible password or token field
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// Tooltip and semantic action to flip album artwork back to the front cover
  ///
  /// In en, this message translates to:
  /// **'Show front cover'**
  String get showFrontCover;

  /// Tooltip and semantic action to flip album artwork to the back cover
  ///
  /// In en, this message translates to:
  /// **'Show back cover'**
  String get showBackCover;

  /// Status text showing file count and percentage during library import
  ///
  /// In en, this message translates to:
  /// **'Processing {current} of {total} files ({percent}%)'**
  String importProcessingFilesProgress(int current, int total, int percent);

  /// Indeterminate status text during library import when total file count is unknown
  ///
  /// In en, this message translates to:
  /// **'Processing library files...'**
  String get importProcessingLibraryFiles;

  /// Primary CTA button text after unlocking Ember Pro
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// Error snackbar shown when in-app purchase products fail to load
  ///
  /// In en, this message translates to:
  /// **'Subscription plans could not be loaded from the store. Please try again.'**
  String get proPlansLoadFailed;

  /// Billing cadence fragment inserted into auto-renewal terms for weekly plan
  ///
  /// In en, this message translates to:
  /// **'week at {price}'**
  String proRateWeekly(String price);

  /// Billing cadence fragment inserted into auto-renewal terms for monthly plan
  ///
  /// In en, this message translates to:
  /// **'month at {price}'**
  String proRateMonthly(String price);

  /// Billing cadence fragment inserted into auto-renewal terms for annual plan
  ///
  /// In en, this message translates to:
  /// **'year at {price}'**
  String proRateAnnual(String price);

  /// Apple App Store auto-renewal disclosure text on the Ember Pro paywall
  ///
  /// In en, this message translates to:
  /// **'Payment will be charged to your App Store account at confirmation of purchase. Subscription automatically renews each {rate} until you cancel anytime in App Store Account Settings at least 24 hours before the end of the current period. You can manage or cancel your subscription anytime in your Apple ID account settings. By tapping Continue, you agree to this auto-renewal, our Terms of Use (EULA), and Privacy Policy.'**
  String proAutoRenewalTermsApple(String rate);

  /// Google Play auto-renewal disclosure text on the Ember Pro paywall
  ///
  /// In en, this message translates to:
  /// **'Payment will be charged to your Google Play account at confirmation of purchase. Subscription automatically renews each {rate} until you cancel anytime in Google Play Subscriptions before the end of the current period. Ember Audio source code is licensed under GNU AGPL-3.0; your subscription unlocks the hosted Cloud Mixtape relay.'**
  String proAutoRenewalTermsGoogle(String rate);

  /// Semantic label announced while content is loading
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @rssPreferSkipRewindControls.
  ///
  /// In en, this message translates to:
  /// **'Prefer 10-second skip & rewind controls'**
  String get rssPreferSkipRewindControls;

  /// No description provided for @rssPreferSkipRewindControlsDesc.
  ///
  /// In en, this message translates to:
  /// **'Show 10-second skip forward and rewind buttons instead of previous and next on the lock screen and media center'**
  String get rssPreferSkipRewindControlsDesc;

  /// No description provided for @showcaseRssPreferSkipRewindDesc.
  ///
  /// In en, this message translates to:
  /// **'Show 10-second rewind and skip forward controls instead of previous and next on the lock screen and media center when playing podcast episodes.'**
  String get showcaseRssPreferSkipRewindDesc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'ja',
    'ko',
    'ru',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'de':
      {
        switch (locale.countryCode) {
          case 'DE':
            return AppLocalizationsDeDe();
        }
        break;
      }
    case 'en':
      {
        switch (locale.countryCode) {
          case 'CA':
            return AppLocalizationsEnCa();
          case 'US':
            return AppLocalizationsEnUs();
        }
        break;
      }
    case 'es':
      {
        switch (locale.countryCode) {
          case 'MX':
            return AppLocalizationsEsMx();
          case 'US':
            return AppLocalizationsEsUs();
        }
        break;
      }
    case 'fr':
      {
        switch (locale.countryCode) {
          case 'CA':
            return AppLocalizationsFrCa();
        }
        break;
      }
    case 'ja':
      {
        switch (locale.countryCode) {
          case 'JP':
            return AppLocalizationsJaJp();
        }
        break;
      }
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'CN':
            return AppLocalizationsZhCn();
          case 'HK':
            return AppLocalizationsZhHk();
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
