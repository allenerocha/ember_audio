// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => 'Library';

  @override
  String get tabMusic => 'Music';

  @override
  String get tabRssFeeds => 'RSS Feeds';

  @override
  String get navSearch => 'Search';

  @override
  String get navPlaylists => 'Playlists';

  @override
  String get navRemote => 'Remote';

  @override
  String get navSettings => 'Settings';

  @override
  String get nowPlaying => 'Now Playing';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get skipNext => 'Next';

  @override
  String get skipPrevious => 'Previous';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get repeat => 'Repeat';

  @override
  String get queue => 'Queue';

  @override
  String get emptyLibrary =>
      'No tracks yet. Import media or download from remote server.';

  @override
  String get importMedia => 'Import media';

  @override
  String get scanLibrary => 'Scan library';

  @override
  String get unknownArtist => 'Unknown artist';

  @override
  String get unknownAlbum => 'Unknown album';

  @override
  String get unknownTitle => 'Unknown title';

  @override
  String get artists => 'Artists';

  @override
  String get albums => 'Albums';

  @override
  String get appearsOn => 'Appears On';

  @override
  String get songs => 'Songs';

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artists',
      one: '1 artist',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count albums',
      one: '1 album',
    );
    return '$_temp0';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String get createPlaylist => 'Create playlist';

  @override
  String get generateMoodPlaylist => 'Generate mood-based playlist';

  @override
  String get importRemotePlaylist => 'Import from server';

  @override
  String get selectServer => 'Select server';

  @override
  String get noRemotePlaylistsFound => 'No playlists found on this server.';

  @override
  String get noRemoteServersConfigured => 'No remote servers configured.';

  @override
  String get configureServerInRemote =>
      'Add a server in the Remote tab to import playlists.';

  @override
  String get importPlaylist => 'Import playlist';

  @override
  String get importingPlaylist => 'Importing playlist...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return 'Imported playlist \"$name\" ($_temp0)';
  }

  @override
  String get selectMood => 'Select mood';

  @override
  String get regeneratePlaylist => 'Regenerate playlist';

  @override
  String get renamePlaylist => 'Rename playlist';

  @override
  String get deletePlaylist => 'Delete playlist';

  @override
  String get playlistName => 'Playlist name';

  @override
  String get addToPlaylist => 'Add to playlist';

  @override
  String get removeFromPlaylist => 'Remove from Playlist';

  @override
  String get emptyPlaylist => 'This playlist is empty.';

  @override
  String get remoteServers => 'Remote servers';

  @override
  String get addServer => 'Add server';

  @override
  String get serverType => 'Server type';

  @override
  String get token => 'Token';

  @override
  String get editServer => 'Edit server';

  @override
  String get host => 'Host';

  @override
  String get port => 'Port';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get remoteRoot => 'Remote root';

  @override
  String get testConnection => 'Test connection';

  @override
  String get connectionSuccess => 'Connected successfully';

  @override
  String get connectionFailed => 'Connection failed';

  @override
  String get browse => 'Browse';

  @override
  String get download => 'Download';

  @override
  String get downloads => 'Downloads';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get retry => 'Retry';

  @override
  String get visualizer => 'Visualizer';

  @override
  String get visualizerBars => 'Bars';

  @override
  String get visualizerWaveform => 'Waveform';

  @override
  String get visualizerCircular => 'Circular';

  @override
  String get visualizerAlbumArtBars => 'Album Art Bars';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Language';

  @override
  String get appearance => 'Appearance';

  @override
  String get colorScheme => 'Color scheme';

  @override
  String get playback => 'Playback';

  @override
  String get playbackSpeed => 'Playback Speed';

  @override
  String get streamingQuality => 'Streaming Quality';

  @override
  String get downloadQuality => 'Download Quality';

  @override
  String get audioQualityLow => 'Low (96 kbps)';

  @override
  String get audioQualityMedium => 'Medium (160 kbps)';

  @override
  String get audioQualityHigh => 'High (320 kbps)';

  @override
  String get audioQualityLossless => 'Lossless';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get confirmDelete => 'Are you sure you want to delete this?';

  @override
  String get noServers => 'No servers configured.';

  @override
  String get downloadQueued => 'Download queued';

  @override
  String get downloadComplete => 'Download complete';

  @override
  String get downloadFailed => 'Download failed';

  @override
  String get search => 'Search';

  @override
  String get tracks => 'Tracks';

  @override
  String get settings => 'Settings';

  @override
  String get resumePlayback => 'Resume Playback';

  @override
  String get crossfade => 'Crossfade';

  @override
  String get normalizeVolume => 'Normalize Volume';

  @override
  String get normalizeVolumeSubtitle =>
      'Set the same volume level for all tracks';

  @override
  String get volumeLevel => 'Volume Level';

  @override
  String get volumeLevelQuiet => 'Quiet (-19 LUFS)';

  @override
  String get volumeLevelQuietDesc =>
      'Maximum dynamic range; ideal for quiet listening environments';

  @override
  String get volumeLevelNormal => 'Normal (-14 LUFS)';

  @override
  String get volumeLevelNormalDesc =>
      'Standard; balanced dynamic range and loudness';

  @override
  String get volumeLevelLoud => 'Loud (-11 LUFS)';

  @override
  String get volumeLevelLoudDesc =>
      'Higher volume with peak limiter; ideal for noisy environments';

  @override
  String get autoRegenerateMoodPlaylists => 'Auto-regenerate mood playlists';

  @override
  String get downloadOverWifiOnly => 'Download over Wi-Fi only';

  @override
  String get downloadOverWifiOnlyDesc =>
      'Restrict background downloads and automatic update checks to Wi-Fi';

  @override
  String get downloadNotifications => 'Download Notifications';

  @override
  String get downloadNotificationsDesc =>
      'Show download progress outside the app';

  @override
  String get downloadNotificationStyle => 'Download Progress Display';

  @override
  String get downloadNotificationStyleDesc =>
      'Choose how download progress is displayed outside the app';

  @override
  String get downloadNotificationStyleNotifications => 'Notifications';

  @override
  String get downloadNotificationStyleLiveActivities => 'Live Activities';

  @override
  String get maxConcurrentDownloads => 'Concurrent downloads limit';

  @override
  String get hideIncompatibleFiles => 'Hide Incompatible Files';

  @override
  String get hideIncompatibleFilesSubtitle =>
      'Filters out files in the remote browser that the app cannot play';

  @override
  String get incompatibleFile => 'Incompatible file';

  @override
  String get libraryAndPerformance => 'Library & Performance';

  @override
  String get regenerateArtworkThumbnails => 'Regenerate Artwork Thumbnails';

  @override
  String get regenerateThumbnailsSubtitle =>
      'Creates small (128x128), medium (512x512), and large (2048x2048) optimized thumbnails for all tracks';

  @override
  String get regeneratingThumbnails =>
      'Regenerating artwork thumbnails in background...';

  @override
  String regeneratedThumbnailsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Regenerated thumbnails for $count tracks',
      one: 'Regenerated thumbnails for 1 track',
    );
    return '$_temp0';
  }

  @override
  String downloadingTab(int count) {
    return 'Downloading ($count)';
  }

  @override
  String queuedTab(int count) {
    return 'Queued ($count)';
  }

  @override
  String completedTab(int count) {
    return 'Completed ($count)';
  }

  @override
  String get clearDownloadCache => 'Clear Download Cache';

  @override
  String get clearDownloadCacheSubtitle =>
      'Deletes all completed download records from the database';

  @override
  String get downloadCacheCleared => 'Download cache cleared';

  @override
  String queuedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Queued $count tracks',
      one: 'Queued 1 track',
    );
    return '$_temp0';
  }

  @override
  String get deleteTracks => 'Delete Tracks';

  @override
  String confirmDeleteTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Are you sure you want to permanently delete these $count tracks from disk?',
      one: 'Are you sure you want to permanently delete this track from disk?',
    );
    return '$_temp0';
  }

  @override
  String get editTags => 'Edit Tags';

  @override
  String get musicBrainzInfo => 'MusicBrainz Info';

  @override
  String get toggleFilter => 'Toggle Filter';

  @override
  String get searchSongHint => 'Search Song...';

  @override
  String get genres => 'Genres';

  @override
  String get noTracksMatchFilter => 'No tracks match your filter';

  @override
  String discNumber(int number) {
    return 'Disc $number';
  }

  @override
  String get options => 'Options';

  @override
  String get trackInfo => 'Track Info';

  @override
  String get musicBrainzEnterArtistAlbum =>
      'Please enter an Artist and Album name to auto-fill from MusicBrainz.';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return 'No release found on MusicBrainz for \"$artist - $album\".';
  }

  @override
  String get selectRelease => 'Select Release';

  @override
  String tracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return '$_temp0';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return 'No release tracks found on MusicBrainz for \"$artist - $album\".';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Auto-filled metadata from MusicBrainz ($count tracks matched)',
      one: 'Auto-filled metadata from MusicBrainz (1 track matched)',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzConnectionError =>
      'Unable to connect to MusicBrainz. Please check your internet connection.';

  @override
  String musicBrainzFetchFailed(String error) {
    return 'Failed to fetch MusicBrainz data: $error';
  }

  @override
  String get editTrackTags => 'Edit Track Tags';

  @override
  String editTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Edit Tags ($count Tracks)',
      one: 'Edit Tags (1 Track)',
    );
    return '$_temp0';
  }

  @override
  String get autoFill => 'Auto-Fill';

  @override
  String get title => 'Title';

  @override
  String get titleCannotBeEditedMulti =>
      'Title cannot be edited for multiple tracks';

  @override
  String get artist => 'Artist';

  @override
  String get album => 'Album';

  @override
  String get trackNumberLabel => 'Track #';

  @override
  String get notApplicableMultiSelect => 'N/A for multi-select';

  @override
  String get discNumberLabel => 'Disc #';

  @override
  String get genre => 'Genre';

  @override
  String get explicitContent => 'Explicit Content';

  @override
  String updatedTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Updated tags for $count tracks',
      one: 'Updated tags for 1 track',
    );
    return '$_temp0';
  }

  @override
  String get addToQueue => 'Add to Queue';

  @override
  String get failedToRecognizeFileFormat => 'Failed to recognize file format';

  @override
  String addedToQueue(String title) {
    return 'Added \"$title\" to queue';
  }

  @override
  String get hide => 'Hide';

  @override
  String trackHidden(String title) {
    return 'Hidden \"$title\"';
  }

  @override
  String get reorder => 'Reorder';

  @override
  String get goToAlbum => 'Go to Album';

  @override
  String get goToArtist => 'Go to Artist';

  @override
  String get saveToLibrary => 'Save to Library';

  @override
  String get close => 'Close';

  @override
  String countryLabel(String country) {
    return 'Country: $country';
  }

  @override
  String get noMusicBrainzData => 'No MusicBrainz data found.';

  @override
  String get artistInfo => 'Artist Info';

  @override
  String get albumInfo => 'Album Info';

  @override
  String lengthLabel(String length) {
    return 'Length: $length';
  }

  @override
  String releasedLabel(String date) {
    return 'Released: $date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enqueued $count files for download',
      one: 'Enqueued 1 file for download',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => 'Disconnect';

  @override
  String get confirmDisconnectServer =>
      'Are you sure you want to disconnect from this remote server?';

  @override
  String get filePickerTimeout =>
      'File picker timed out or could not access files. Please ensure files are stored locally on your device.';

  @override
  String get filePickerInaccessible =>
      'Selected files could not be accessed. Please ensure the files are stored locally on your device.';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped inaccessible files',
      one: '1 inaccessible file',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importing $count files ($_temp0 skipped)',
      one: 'Importing 1 file ($skipped inaccessible file skipped)',
    );
    return '$_temp1';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importing $count files...',
      one: 'Importing 1 file...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return 'File picker error: $error';
  }

  @override
  String get importingMusic => 'Importing Music';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get deselectAll => 'Deselect All';

  @override
  String get selectAll => 'Select All';

  @override
  String get trash => 'Trash';

  @override
  String get queueIsEmpty => 'Queue is empty';

  @override
  String get playNext => 'Play Next';

  @override
  String playingNextTrack(String title) {
    return 'Playing next: $title';
  }

  @override
  String get uploadImage => 'Upload Image';

  @override
  String get removeImage => 'Remove Image';

  @override
  String get playlistImageUploaded => 'Playlist image uploaded successfully';

  @override
  String failedToUploadImage(String error) {
    return 'Failed to upload image: $error';
  }

  @override
  String get playlistImageRemoved => 'Playlist image removed';

  @override
  String failedToRemoveImage(String error) {
    return 'Failed to remove image: $error';
  }

  @override
  String get coverImage => 'Cover Image';

  @override
  String get remove => 'Remove';

  @override
  String get containerBgImage => 'Container Background Image';

  @override
  String get reorderPlaylist => 'Reorder Playlist';

  @override
  String get noTracksInPlaylist => 'No tracks in playlist';

  @override
  String addedTracksToPlaylist(int count, String name) {
    return 'Added $count tracks to $name';
  }

  @override
  String get noActiveDownloads => 'No active downloads';

  @override
  String get noQueuedDownloads => 'No queued downloads';

  @override
  String get waitingInQueue => 'Waiting in queue...';

  @override
  String get noCompletedDownloads => 'No completed downloads';

  @override
  String get completedTapToPlay => 'Completed · Tap to play';

  @override
  String playingFile(String fileName) {
    return 'Playing $fileName';
  }

  @override
  String get songFileNotFound => 'Song file not found in library';

  @override
  String get importingMedia => 'Importing media...';

  @override
  String get importFiles => 'Import Files';

  @override
  String queuedTracks(int count) {
    return 'Queued $count tracks';
  }

  @override
  String trashedTracks(int count) {
    return 'Trashed $count tracks';
  }

  @override
  String deletedTracksFromDisk(int count) {
    return 'Deleted $count tracks from disk';
  }

  @override
  String get searchArtistHint => 'Search Artist...';

  @override
  String get noArtistsMatchFilter => 'No artists match your filter';

  @override
  String get noAlbumsMatchFilter => 'No albums match your filter';

  @override
  String get editArtistInfo => 'Edit Artist Info';

  @override
  String get biography => 'Biography';

  @override
  String get profilePicture => 'Profile Picture';

  @override
  String get change => 'Change';

  @override
  String get setCover => 'Set Cover';

  @override
  String get setBackground => 'Set Background';

  @override
  String get suggestedBandcampSquare =>
      'Suggested Bandcamp Photos (Square first)';

  @override
  String get suggestedBandcampRect =>
      'Suggested Bandcamp Photos (Rectangular first)';

  @override
  String get suggestedPhotos => 'Suggested Photos';

  @override
  String artistImageUploaded(String artist) {
    return 'Artist image uploaded successfully for $artist';
  }

  @override
  String artistImageRemoved(String artist) {
    return 'Artist image removed for $artist';
  }

  @override
  String get queueArtist => 'Queue Artist';

  @override
  String get uploadArtistImage => 'Upload Artist Image';

  @override
  String get removeArtistImage => 'Remove Artist Image';

  @override
  String get changeLinkedWebsite => 'Change Linked Website';

  @override
  String get linkArtistWebsite => 'Link Artist Website';

  @override
  String get refreshArtistInfo => 'Refresh Artist Info';

  @override
  String get select => 'Select';

  @override
  String get trashTracks => 'Trash Tracks';

  @override
  String linkArtistTitle(String artist) {
    return 'Link $artist';
  }

  @override
  String get linkArtistPrompt =>
      'Enter a MusicBrainz URL/MBID or Bandcamp URL to link with this artist:';

  @override
  String get urlOrMbidLabel => 'URL or MBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... or MBID or Bandcamp URL';

  @override
  String get linkingArtistInfo => 'Linking and scraping artist info...';

  @override
  String errorLinkingArtist(String error) {
    return 'Error linking artist: $error';
  }

  @override
  String get successfullyLinkedArtist => 'Successfully linked artist';

  @override
  String get link => 'Link';

  @override
  String get refreshingArtistInfo => 'Refreshing artist info...';

  @override
  String errorRefreshingArtist(String error) {
    return 'Error refreshing artist: $error';
  }

  @override
  String get successfullyRefreshedArtist =>
      'Successfully refreshed artist info';

  @override
  String get importCompleted => 'Import completed successfully';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · Downloading';
  }

  @override
  String get newestAdded => 'Newest Added';

  @override
  String get oldestAdded => 'Oldest Added';

  @override
  String get sortPlaylist => 'Sort Playlist';

  @override
  String votes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Votes',
      one: 'Vote',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzReturnedMultipleGenres =>
      'MusicBrainz returned multiple genres. Select a primary genre for the track tags:';

  @override
  String get apply => 'Apply';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Artworks',
      one: '1 Artwork',
    );
    return '$_temp0';
  }

  @override
  String get allTags => 'All Tags';

  @override
  String get addTag => 'Add Tag';

  @override
  String get tagName => 'Tag Name';

  @override
  String get tagHint => 'e.g. COMMENT';

  @override
  String get value => 'Value';

  @override
  String get savedLocally => 'Saved on device';

  @override
  String get remoteLocation => 'Stored on remote server';

  @override
  String get addToLibrary => 'Add to library';

  @override
  String get addedToLibrary => 'Added to library';

  @override
  String get queued => 'Queued';

  @override
  String get noDownloads => 'No downloads';

  @override
  String get currentDirectory => 'Current directory';

  @override
  String get crashReporting => 'Crash Reporting';

  @override
  String get crashReportingSubtitle =>
      'Send anonymous crash reports to help identify and fix app issues. No user identity is recorded.';

  @override
  String get crashReportingDialogMessage =>
      'Help us improve Ember Audio by sharing anonymous crash reports when something goes wrong. No user identity or personal data is logged. You can change this preference anytime in Settings.';

  @override
  String get decline => 'Decline';

  @override
  String get accept => 'Accept';

  @override
  String get cropPositionProfilePicture => 'Position Profile Picture';

  @override
  String get cropPositionImage => 'Position Image';

  @override
  String get cropPositionContainerBackground => 'Position Container Background';

  @override
  String get customTag => 'Custom tag';

  @override
  String get removeTag => 'Remove tag';

  @override
  String get playlistDescription => 'Description';

  @override
  String get statusRunning => 'Running';

  @override
  String get statusQueued => 'Queued';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => 'Color mode';

  @override
  String get layoutMode => 'Layout mode';

  @override
  String get layoutList => 'List layout';

  @override
  String get layoutTile => 'Tile layout';

  @override
  String get density => 'Density';

  @override
  String get densitySpacious => 'Spacious';

  @override
  String get densitySpaciousSubtitle =>
      'Plenty of room between Inputs, Icons and Text. Good for large displays.';

  @override
  String get densityNormal => 'Normal';

  @override
  String get densityNormalSubtitle =>
      'Inputs, Icons and Text and enough room to be discernible. Good for medium displays.';

  @override
  String get densityCompact => 'Compact';

  @override
  String get densityCompactSubtitle =>
      'Very little amount of space between Inputs, Icons and Text. Artist, Album, and Track art will not be displayed in lists. Good for small displays.';

  @override
  String get privacyAndDiagnostics => 'Privacy & Diagnostics';

  @override
  String get welcomeBack => 'Welcome back.';

  @override
  String get splashWarmingUp => 'Please wait while the app warms up...';

  @override
  String get highQualityAudio => 'High Quality Audio';

  @override
  String get errorUnexpected => 'Unexpected error';

  @override
  String get errorDatabase => 'Database error';

  @override
  String get errorFile => 'File error';

  @override
  String get errorNetwork => 'Network error';

  @override
  String get errorRemote => 'Remote error';

  @override
  String get errorPlayback => 'Playback error';

  @override
  String get errorValidation => 'Validation error';

  @override
  String get errorNotFound => 'Not found';

  @override
  String get sort => 'Sort';

  @override
  String get privacyPolicyTitle => 'Privacy Policy & Data Rights';

  @override
  String get privacyPolicySubtitle =>
      'View GDPR, CCPA disclosures & offline data rights';

  @override
  String get privacyPolicyOfflineTitle => 'Your Privacy & Offline-First Design';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audio is designed as an offline-first music player. Your media library, play counts, playlists, and settings are stored locally on your device in an encrypted SQLite database.';

  @override
  String get privacyPolicyGdprTitle => 'GDPR & CCPA Compliance';

  @override
  String get privacyPolicyGdprBody =>
      '• Data Ownership: We do not sell, rent, or monetize any user data.\n• Telemetry & Crash Logs: Diagnostic crash reporting via Firebase Crashlytics is strictly opt-in/opt-out. You can toggle this setting anytime under Settings > Privacy & Diagnostics.\n• Right to Erasure: Clearing local app data immediately deletes stored media files and cached data from your device, while \"Clear Download Cache\" in Settings removes downloaded file records from the database.';

  @override
  String get privacyPolicySafeHarborTitle =>
      'Copyright Safe Harbor & Remote Sync Terms';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audio is a client media player utility. Remote connection features (SFTP, Subsonic, Plex) are designed exclusively for streaming and managing your private home servers (NAS) and legally acquired media libraries. Ember Audio does not host, index, or distribute copyrighted content, and users are solely responsible for ensuring lawful access rights to connected remote files.';

  @override
  String get privacyPolicyThirdPartyTitle => 'Third-Party Services & Metadata';

  @override
  String get privacyPolicyThirdPartyBody =>
      'Artist and album metadata lookups are processed through authorized public REST APIs (MusicBrainz & Cover Art Archive). MetaBrainz Foundation trademarks and open metadata are credited under CC0 / Creative Commons licenses.';

  @override
  String get aboutAndLegalTitle => 'About Ember & Trademarks';

  @override
  String get aboutAndLegalSubtitle =>
      'Data credits, trademark notices & open source licenses';

  @override
  String get aboutMetadataCreditsTitle => 'Music Metadata & Data Credits';

  @override
  String get aboutMetadataCreditsBody =>
      'Artist, album, and track metadata provided by MusicBrainz / MetaBrainz Foundation under Creative Commons CC0 licenses.';

  @override
  String get aboutTrademarkNoticesTitle => 'Trademark Notices';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlay is a trademark of Apple Inc., registered in the U.S. and other countries.\n• Android Auto is a trademark of Google LLC.\n• MusicBrainz and MetaBrainz are registered trademarks of MetaBrainz Foundation Inc.\n• FFmpeg is a trademark of Fabrice Bellard, originator of the FFmpeg project.';

  @override
  String get openSourceLicenses => 'Open Source Licenses';

  @override
  String get remoteServerNotice =>
      'Notice: Remote connections (SFTP, Subsonic, Plex) are intended exclusively for streaming from your personal home servers (NAS) and authorized media libraries.';

  @override
  String get importTracksPromptTitle => 'Import Tracks to Library?';

  @override
  String get importTracksPromptBody =>
      'Do you wish to import all found tracks from this remote server into your library?';

  @override
  String get importTracksButton => 'Import Tracks';

  @override
  String get importTracksNotNow => 'Not Now';

  @override
  String get importFoundTracks => 'Import Found Tracks';

  @override
  String tracksImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Successfully imported $count tracks',
      one: 'Successfully imported 1 track',
    );
    return '$_temp0';
  }

  @override
  String get remoteImports => 'Imports';

  @override
  String get noImports => 'No imports yet';

  @override
  String get clearImportHistory => 'Clear completed imports';

  @override
  String importProgress(int processed, int total) {
    return '$processed of $total tracks imported';
  }

  @override
  String get importingServer => 'Indexing server...';

  @override
  String importErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errors',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String get viewImportProgress => 'View Progress';

  @override
  String importStarted(String serverName) {
    return 'Import started for $serverName';
  }

  @override
  String get resumeImport => 'Resume Import';

  @override
  String get importCancelled => 'Import cancelled';

  @override
  String get skippingExistingTracks => 'Skipping already imported tracks...';

  @override
  String get unsubscribePodcast => 'Unsubscribe Podcast';

  @override
  String confirmUnsubscribePodcast(String title) {
    return 'Are you sure you want to unsubscribe from \"$title\"?';
  }

  @override
  String get unsubscribe => 'Unsubscribe';

  @override
  String get deleteDownload => 'Delete Download';

  @override
  String get markAsPlayed => 'Mark as Played';

  @override
  String get unhide => 'Unhide';

  @override
  String get unsubscribeRssFeed => 'Unsubscribe RSS Feed';

  @override
  String get sortEpisodes => 'Sort episodes';

  @override
  String get sortNewestFirst => 'Newest First';

  @override
  String get sortOldestFirst => 'Oldest First';

  @override
  String get noEpisodesInFeed => 'No episodes found in this RSS feed.';

  @override
  String get addRssPodcastFeed => 'Add RSS Podcast Feed';

  @override
  String get enterRssFeedUrlDescription =>
      'Enter an RSS feed URL to subscribe to a podcast channel:';

  @override
  String get feedUrl => 'Feed URL';

  @override
  String get orPickPopularFeed => 'Or pick a popular feed:';

  @override
  String get subscribe => 'Subscribe';

  @override
  String get playLatestEpisode => 'Play Latest Episode';

  @override
  String get addRssFeed => 'Add RSS Feed';

  @override
  String get noRssFeedsSubscribed => 'No RSS Feeds Subscribed';

  @override
  String get subscribeRssFeedsDescription =>
      'Subscribe to podcast RSS feeds to stream episodes directly in Ember Audio.';

  @override
  String get subscribedPodcasts => 'Subscribed Podcasts';

  @override
  String subscribedPodcastsCount(int count) {
    return 'Subscribed Podcasts ($count)';
  }

  @override
  String get refreshAllFeeds => 'Refresh All Feeds';

  @override
  String get podcast => 'Podcast';

  @override
  String episodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes',
      one: '1 episode',
    );
    return '$_temp0';
  }

  @override
  String get episodes => 'Episodes';

  @override
  String get rssCheckNewEpisodes => 'Check for new episodes in background';

  @override
  String get rssCheckNewEpisodesDesc =>
      'Periodically check subscribed feeds for new episodes in the background';

  @override
  String get rssCheckFrequency => 'Check Frequency';

  @override
  String get rssCheckFrequencyDesc =>
      'How often to check for new episodes in the background';

  @override
  String get rssInterval15Min => '15 min';

  @override
  String get rssInterval30Min => '30 min';

  @override
  String get rssInterval1Hour => '1 hour';

  @override
  String get rssInterval4Hours => '4 hours';

  @override
  String get rssInterval6Hours => '6 hours';

  @override
  String get rssInterval12Hours => '12 hours';

  @override
  String get rssIntervalOncePerDay => 'Once per day';

  @override
  String get rssShowNotification => 'Show notification for new episodes';

  @override
  String get rssShowNotificationDesc =>
      'Notify when a new episode is published on a subscribed feed';

  @override
  String get rssAutoDownload => 'Automatically download new episodes';

  @override
  String get rssAutoDownloadDesc =>
      'Download audio files for new episodes when found on subscribed feeds';

  @override
  String get deleteCompletedPodcastDownloads =>
      'Delete completed podcast episodes';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      'Remove local audio files from device when played; episodes remain in your feed for streaming.';

  @override
  String get lyrics => 'Lyrics';

  @override
  String get lyricsSynced => 'Synced';

  @override
  String get lyricsUnsynced => 'Unsynced';

  @override
  String get noLyricsFound => 'No lyrics found';

  @override
  String get selectLrcFile => 'Select .lrc File';

  @override
  String get backToPlayer => 'Back to player';

  @override
  String get setLyricsManually => 'Set lyrics (manually)';

  @override
  String get setLyricsFile => 'Set lyrics file (Unsynced/Synced *.lrc)';

  @override
  String get lyricsFileLoadedSuccess => 'Lyrics file loaded successfully';

  @override
  String failedToLoadLyrics(String error) {
    return 'Failed to load lyrics: $error';
  }

  @override
  String get assignLyricsToTrack => 'Assign Lyrics to Track';

  @override
  String get searchTracksHint => 'Search tracks...';

  @override
  String lyricsAssignedToTrack(String title) {
    return 'Lyrics assigned to \"$title\"';
  }

  @override
  String failedToAssignLyrics(String error) {
    return 'Failed to assign lyrics: $error';
  }

  @override
  String failedToLoadTracks(String error) {
    return 'Failed to load tracks: $error';
  }

  @override
  String get unexpectedErrorOccurred => 'An unexpected error occurred';

  @override
  String get lyricsSavedSuccess => 'Lyrics saved successfully';

  @override
  String failedToSaveLyrics(String error) {
    return 'Failed to save lyrics: $error';
  }

  @override
  String editLyricsTitle(String title) {
    return 'Edit Lyrics - $title';
  }

  @override
  String get addLyricLine => 'Add Lyric Line';

  @override
  String get saveLyrics => 'Save Lyrics';

  @override
  String get setCurrentScrubberTime => 'Set current scrubber time';

  @override
  String get lyricLineTextHint => 'Lyric line text...';

  @override
  String get deleteLine => 'Delete line';

  @override
  String get notAvailableOffline => 'Not available offline';

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return '$_temp0';
  }

  @override
  String get selectTrackToAssignLyrics =>
      'Select a track to assign these lyrics';

  @override
  String get justNow => 'Just Now';

  @override
  String minutesAgo(int count) {
    return '${count}m ago';
  }

  @override
  String hoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String get yesterday => 'Yesterday';

  @override
  String get offloadUnusedDownloads => 'Offload Unused Downloads';

  @override
  String get offloadUnusedDownloadsSubtitle =>
      'Automatically offload downloaded tracks and podcasts if they haven\'t been listened to in a while';

  @override
  String get libraryGrouping => 'Library Grouping';

  @override
  String get libraryGroupingSubtitle =>
      'Group artists in the library by track artist or album artist';

  @override
  String get libraryGroupArtist => 'Artist';

  @override
  String get libraryGroupAlbumArtist => 'Album Artist';

  @override
  String get offloadNever => 'Never';

  @override
  String get offload1Week => '1 Week';

  @override
  String get offload1Month => '1 Month';

  @override
  String get offload6Months => '6 Months';

  @override
  String get offload1Year => '1+ Years';

  @override
  String get viewTrash => 'View Trash';

  @override
  String get viewTrashSubtitle => 'View and manage tracks marked for deletion';

  @override
  String get restore => 'Restore';

  @override
  String get restoreTracks => 'Restore Tracks';

  @override
  String restoredTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return 'Restored $_temp0';
  }

  @override
  String get deletePermanently => 'Delete Permanently';

  @override
  String get trashEmpty => 'Trash is Empty';

  @override
  String get trashEmptySubtitle =>
      'Tracks marked for trash will appear here for 7 days before permanent deletion';

  @override
  String trashDaysRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days remaining',
      one: '1 day remaining',
    );
    return '$_temp0';
  }

  @override
  String trashHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours remaining',
      one: '1 hour remaining',
    );
    return '$_temp0';
  }

  @override
  String trashMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes remaining',
      one: '1 minute remaining',
    );
    return '$_temp0';
  }

  @override
  String get trashDeletingSoon => 'Deleting soon';

  @override
  String get showcaseSkip => 'Skip';

  @override
  String get showcaseNext => 'Next';

  @override
  String get showcaseLibraryTabsDesc =>
      'Switch between your music library and subscribed podcast RSS feeds.';

  @override
  String get showcaseFilterDesc => 'Filter and search artists in your library.';

  @override
  String get showcaseLibraryMixtapeDesc =>
      'Start or join a collaborative Mixtape listening session to sync playback with friends.';

  @override
  String get showcaseImportMediaDesc =>
      'Scan device folders or remote servers to add audio tracks.';

  @override
  String get showcaseSearchDesc =>
      'Search tracks, albums, and artists across your entire music collection.';

  @override
  String get showcaseArtistHeaderDesc =>
      'Play all artist songs, shuffle discography, or edit artist details.';

  @override
  String get showcaseArtistAlbumsFilterDesc =>
      'Quickly filter the artist albums list.';

  @override
  String get showcaseAlbumHeaderDesc =>
      'Play all album tracks, shuffle, or edit album metadata tags.';

  @override
  String get showcaseAlbumTracksFilterDesc =>
      'Quickly filter tracks within this album.';

  @override
  String get showcaseTrashDesc =>
      'Select trashed tracks to restore them back to your library or delete permanently.';

  @override
  String get showcasePlaylistsAddDesc =>
      'Create standard playlists, generate smart mood playlists, or import remote server playlists.';

  @override
  String get showcasePlaylistHeaderDesc =>
      'Play, shuffle, edit playlist details, or reorder and sort tracks.';

  @override
  String get showcasePlaylistFilterDesc =>
      'Search and reorder tracks within this playlist.';

  @override
  String get showcaseNowPlayingScrubberDesc =>
      'Seek playback position and view track duration progress.';

  @override
  String get showcaseNowPlayingControlsDesc =>
      'Play, pause, skip tracks, and toggle shuffle or repeat modes.';

  @override
  String get showcaseNowPlayingQueueDesc =>
      'Open the play queue to view, rearrange, and manage upcoming tracks.';

  @override
  String get showcaseNowPlayingLyricsDesc =>
      'Toggle synchronized lyrics view for songs or view podcast episode notes.';

  @override
  String get showcaseNowPlayingSleepTimerDesc =>
      'Set a sleep timer to pause playback after a duration or at the end of track.';

  @override
  String get showcaseLrcTrackPickerDesc =>
      'Search for a library track to link this LRC lyrics file to.';

  @override
  String get showcaseLyricsSaveDesc =>
      'Save synchronized LRC timestamps to audio tags or file.';

  @override
  String get showcaseLyricsWaveformDesc =>
      'Scrub through audio waveform to fine-tune timestamp accuracy.';

  @override
  String get showcaseLyricsLinesDesc =>
      'Tap lines to synchronize lyrics with audio playback in real-time.';

  @override
  String get showcaseRemoteAddServerDesc =>
      'Add new SFTP, Subsonic, or Plex remote streaming servers.';

  @override
  String get showcaseRemoteServersDesc =>
      'Browse remote music libraries, stream audio, or download tracks offline.';

  @override
  String get showcaseRemoteServerTypeDesc =>
      'Select your server protocol: SFTP for direct SSH file access, Subsonic, or Plex.';

  @override
  String get showcaseRemoteBrowsePathDesc =>
      'Current remote directory path and server name.';

  @override
  String get showcaseRemoteBrowseActionsDesc =>
      'Import remote audio files to library or view active downloads.';

  @override
  String get showcaseRemoteDownloadsDesc =>
      'Monitor active, queued, failed, and completed remote music downloads.';

  @override
  String get showcaseRemoteImportsDesc =>
      'Track background library sync, metadata extraction, and remote track indexing progress.';

  @override
  String get showcaseRssFeedHeaderDesc =>
      'View podcast details, play the latest episode, or update feed metadata.';

  @override
  String get showcaseRssFeedSearchDesc =>
      'Search through episode titles and sort by release date.';

  @override
  String get showcaseAppearanceThemeDesc =>
      'Choose between dynamic System theme, Light mode, or Dark mode.';

  @override
  String get showcaseAppearanceLayoutDesc =>
      'Switch between compact vertical List layout and rich Media Tile grid layout.';

  @override
  String get showcaseColorSchemeDesc =>
      'Pick an accent palette to theme all buttons, sliders, and highlights across Ember Audio.';

  @override
  String get showcaseVisualizerStyleDesc =>
      'Select dynamic audio visualizer render styles: Bars, Waveform, Circular spectrum, or Album Art Bars.';

  @override
  String get showcasePlaybackQualityDesc =>
      'Set default audio bitrate and streaming format for remote playback.';

  @override
  String get showcasePlaybackBehaviorDesc =>
      'Enable seamless playback position restore and crossfade transitions between tracks.';

  @override
  String get showcaseDownloadsQualityDesc =>
      'Select offline audio format and bitrate quality for offline storage.';

  @override
  String get showcaseDownloadsConcurrencyDesc =>
      'Limit parallel background download tasks to balance bandwidth and battery usage.';

  @override
  String get showcaseRssAutoCheckDesc =>
      'Automatically scan subscribed podcast feeds for new episodes in the background.';

  @override
  String get showcaseRssAutoDownloadDesc =>
      'Automatically download new episodes to local storage when published.';

  @override
  String get showcaseOffloadDownloadsDesc =>
      'Automatically remove downloaded media after a period of inactivity to free local disk space.';

  @override
  String get showcaseTrashBinDesc =>
      'Manage soft-deleted songs, restore tracks, or empty the trash bin permanently.';

  @override
  String get showcaseCrashReportingDesc =>
      'Toggle anonymous diagnostic error telemetry and crash reporting.';

  @override
  String get showcaseMixtapeHostDesc =>
      'Host a collaborative listening session to broadcast music and synchronize playback with friends.';

  @override
  String get showcaseMixtapeJoinDesc =>
      'Join an active Mixtape session via a 6-digit PIN code or QR code to listen together in real-time.';

  @override
  String get showcaseEqualizerEnableDesc =>
      'Enable or disable custom audio equalization and DSP sound processing.';

  @override
  String get showcaseEqualizerPresetsDesc =>
      'Select from tuned sound presets like Bass Boost, Vocal, or Rock, or save your own custom preset.';

  @override
  String get showcaseEqualizerBandsDesc =>
      'Fine-tune individual frequency sliders to shape the sound output to your preference.';

  @override
  String get showcaseScrobblingLastFmDesc =>
      'Connect your Last.fm account to automatically log tracks you listen to and sync listening history.';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      'Enter your ListenBrainz user token to submit open listening data and discover music insights.';

  @override
  String get showcaseNowPlayingSpeedDesc =>
      'Adjust audio playback rate from 0.5x to 2.0x speed.';

  @override
  String get showcaseAppearanceDensityDesc =>
      'Configure information density and visual spacing throughout lists and controls.';

  @override
  String get showcasePlaybackCrossfadeDesc =>
      'Enable smooth audio fading transitions between consecutively playing tracks.';

  @override
  String get showcasePlaybackNormalizeDesc =>
      'Automatically balance audio loudness to prevent sudden volume spikes across different albums.';

  @override
  String get showcasePlaybackMoodPlaylistDesc =>
      'Automatically refresh dynamic mood-based playlists as your listening habits evolve.';

  @override
  String get showcasePlaybackOfflineOnlyDesc =>
      'Restrict audio playback to locally downloaded tracks when not connected to Wi-Fi.';

  @override
  String get showcasePlaybackEqualizerDesc =>
      'Open graphic equalizer to configure frequencies, sound presets, and bass boost.';

  @override
  String get showcaseDownloadsWifiOnlyDesc =>
      'Prevent cellular data consumption by allowing downloads and update checks only over Wi-Fi.';

  @override
  String get showcaseDownloadsNotificationsDesc =>
      'Receive notifications or system live activities tracking download progress.';

  @override
  String get showcaseDownloadsIncompatibleDesc =>
      'Automatically filter out media files unsupported by the player from server browsing.';

  @override
  String get showcaseDownloadsDeleteCompletedDesc =>
      'Automatically delete downloaded podcast episode audio files once finished playing.';

  @override
  String get showcaseDownloadsClearCacheDesc =>
      'Clean up cached and completed audio downloads to free up device storage.';

  @override
  String get showcaseRssFrequencyDesc =>
      'Choose how often the app polls podcast feeds for newly released episodes.';

  @override
  String get showcaseRssNotificationDesc =>
      'Receive system push notifications whenever newly checked podcast episodes are available.';

  @override
  String get showcaseLibraryGroupingDesc =>
      'Select whether artists are categorized primarily by track artist or album artist.';

  @override
  String get showcaseRegenerateThumbnailsDesc =>
      'Rebuild all cached album artwork thumbnails to improve library loading performance.';

  @override
  String get showcasePrivacyPolicyDesc =>
      'Review our transparent privacy policy and information regarding your data security.';

  @override
  String get showcaseTermsOfUseDesc =>
      'View the Standard Apple End User License Agreement (EULA) and legal terms.';

  @override
  String get showcaseAboutLegalDesc =>
      'View app version details, open-source library licenses, and project legal disclosures.';

  @override
  String get showcaseExportDiagnosticsDesc =>
      'Generate and export diagnostic logs and device state to assist with troubleshooting.';

  @override
  String get showcaseResetToursDesc =>
      'Reset all walkthrough onboarding tours to experience feature guides again.';

  @override
  String get showcaseScrobblePrefsDesc =>
      'Manage scrobbling preferences for podcast playback and restrict scrobbling to Wi-Fi.';

  @override
  String get showcaseScrobbleQueueDesc =>
      'View cached scrobbles waiting to be synced and flush pending scrobbles immediately.';

  @override
  String get showcaseEqualizerToneDesc =>
      'Boost bass response or brighten high frequencies with dedicated tone sliders.';

  @override
  String get showcaseMiniPlayerFavoriteDesc =>
      'Tap the heart icon to quickly add or remove this track from your favorites.';

  @override
  String get showcaseAlbumFavoriteDesc =>
      'Tap the heart icon to quickly add or remove this album from your favorites.';

  @override
  String get resetFeatureTours => 'Reset Feature Tours';

  @override
  String get resetFeatureToursSubtitle =>
      'Re-enable in-app feature onboarding tours across all pages';

  @override
  String get featureToursResetSuccess =>
      'Feature tours reset. They will show again on each page.';

  @override
  String get pauseEpisode => 'Pause Episode';

  @override
  String noEpisodesMatching(String query) {
    return 'No episodes matching \"$query\"';
  }

  @override
  String podcastEpisodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes',
      one: '1 episode',
    );
    return '$_temp0';
  }

  @override
  String get pullDownToRefreshFeed => 'Pull down to refresh the feed';

  @override
  String get episodeDescription => 'Episode description';

  @override
  String get noDescriptionAvailable =>
      'No description available for this episode.';

  @override
  String get enableNotifications => 'Enable Notifications';

  @override
  String get disableNotifications => 'Disable Notifications';

  @override
  String get enableAutoDownload => 'Enable Auto-download';

  @override
  String get disableAutoDownload => 'Disable Auto-download';

  @override
  String get viewDescription => 'View Description';

  @override
  String get viewDownloaded => 'View Downloaded';

  @override
  String get viewAll => 'View All';

  @override
  String get downloaded => 'Downloaded';

  @override
  String get noDownloadedEpisodes => 'No downloaded episodes';

  @override
  String get proUnlockedTitle =>
      '🔥 Welcome to Ember Pro! Cloud Mixtapes unlocked.';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated =>
      'All premium features are now unlocked. Jam with friends over cloud relay!';

  @override
  String get proPaywallHeadline => 'Host Cloud Mixtapes\nFrom Anywhere';

  @override
  String get proPaywallSubheadline =>
      'Jam with friends across different Wi-Fi and cellular networks with zero configuration.';

  @override
  String get proFeatureCrossNetworkRelayTitle => 'Cross-Network Relay';

  @override
  String get proFeatureCrossNetworkRelayDesc =>
      'Guests join instantly with a 6-letter room code from any network.';

  @override
  String get proFeatureSyncPlaybackTitle => 'Sub-50ms Synchronized Playback';

  @override
  String get proFeatureSyncPlaybackDesc =>
      'Powered by Cloudflare Durable Objects for zero lag queueing & voting.';

  @override
  String get proFeatureArtworkStreamingTitle => 'Live Album Artwork Streaming';

  @override
  String get proFeatureArtworkStreamingDesc =>
      'Automatically encodes and serves high-res album thumbnails to guests.';

  @override
  String get proFeatureUnlimitedFriendsTitle => 'Unlimited Friends';

  @override
  String get proFeatureUnlimitedFriendsDesc =>
      'Only the host needs Pro — all your friends join for free.';

  @override
  String get proPlanAnnual => 'Annual';

  @override
  String get proPlanAnnualBadge => 'BEST VALUE • SAVE 68%';

  @override
  String get proPlanMonthly => 'Monthly';

  @override
  String get proPlanMonthlyBadge => 'SAVE 30%';

  @override
  String get proPlanWeekly => 'Weekly';

  @override
  String get proPlanWeeklySubtitle => 'Flexible, cancel anytime';

  @override
  String get proConnectingToStore =>
      'Connecting to store... (Configure StoreKit IAP in App Store Connect)';

  @override
  String get proContinueButton => 'Continue with Ember Pro';

  @override
  String get restorePurchases => 'Restore Purchases';

  @override
  String get notNow => 'Not Now';

  @override
  String get proSubscriptionDisclaimer =>
      'Subscription auto-renews. Cancel anytime in Apple App Store or Google Play Settings.';

  @override
  String get termsOfUseEula => 'Terms of Use (EULA)';

  @override
  String get cloudRelayServer => 'Cloud Relay Server';

  @override
  String get cloudRelayServerNotice =>
      'The official relay (api.emberaud.io) requires an Ember Pro subscription. If you cloned the repo and deployed your own server on Cloudflare or a VPS, enter your server domain here to host for free at your own expense.';

  @override
  String get customServerDomain => 'Custom Server Domain';

  @override
  String get customServerDomainHint => 'e.g. mixtape.yourdomain.com';

  @override
  String get resetToDefault => 'Reset to Default';

  @override
  String get mixtapeSessions => 'Mixtape Sessions';

  @override
  String get collaborativeListening => 'Collaborative Listening';

  @override
  String get collaborativeListeningSubtitle =>
      'Jam together over cloud or local Wi-Fi with zero accounts required.';

  @override
  String get startMixtape => 'Start a Mixtape';

  @override
  String get startMixtapeSubtitle =>
      'Host music playback and let friends queue & vote on tracks';

  @override
  String get hostDisplayName => 'Host Display Name';

  @override
  String get hostDisplayNameHint => 'e.g. Alex';

  @override
  String get cloud => 'Cloud';

  @override
  String get selfHostedBadge => 'SELF-HOSTED';

  @override
  String get localWiFi => 'Local Wi-Fi';

  @override
  String get startMixtapeButton => 'Start Mixtape';

  @override
  String get joinMixtape => 'Join a Mixtape';

  @override
  String get joinMixtapeSubtitle =>
      'Connect to a nearby session or enter a PIN';

  @override
  String get findAndJoinSessions => 'Find & Join Sessions';

  @override
  String addedToMixtapeTrack(String title) {
    return 'Added to Mixtape: $title';
  }

  @override
  String get typeAboveToSearchHost => 'Type above to search the host library';

  @override
  String noTracksFoundMatching(String query) {
    return 'No tracks found matching \"$query\"';
  }

  @override
  String get changeYourNickname => 'Change Your Nickname';

  @override
  String get nickname => 'Nickname';

  @override
  String get enterYourNickname => 'Enter your nickname';

  @override
  String get mixtapeSession => 'Mixtape Session';

  @override
  String get notConnectedToMixtape => 'Not connected to a Mixtape session';

  @override
  String hostMixtapeTitle(String nickname) {
    return '$nickname\'s Mixtape';
  }

  @override
  String get searchHostLibraryAndAdd => 'Search Host Library & Add Songs';

  @override
  String get nowPlayingOnHost => 'NOW PLAYING ON HOST';

  @override
  String get noTrackPlaying => 'No Track Playing';

  @override
  String get waitingForHostMusic => 'Waiting for host to play music...';

  @override
  String get yourIdentity => 'YOUR IDENTITY';

  @override
  String get nameLockedByHost => 'Name locked by host';

  @override
  String get locked => 'Locked';

  @override
  String get rename => 'Rename';

  @override
  String get lockedByHost => 'Locked by host';

  @override
  String participantsHeaderCount(int count) {
    return 'PARTICIPANTS ($count)';
  }

  @override
  String get youBadge => 'You';

  @override
  String get hostBadge => 'Host';

  @override
  String get renameYourself => 'Rename yourself';

  @override
  String get leaveMixtape => 'Leave Mixtape';

  @override
  String get manageGuest => 'Manage Guest';

  @override
  String get guestNickname => 'Guest Nickname';

  @override
  String get enterNewNickname => 'Enter new nickname';

  @override
  String get lockName => 'Lock Name';

  @override
  String get preventGuestRenaming => 'Prevent guest from renaming themselves';

  @override
  String get mixtapeHost => 'Mixtape Host';

  @override
  String get noActiveHostSession => 'No active host session';

  @override
  String get cloudHostingBadge => 'CLOUD HOSTING';

  @override
  String get hostingBadge => 'HOSTING';

  @override
  String get roomCodeHeader => 'ROOM CODE';

  @override
  String get roomPinHeader => 'ROOM PIN';

  @override
  String get copyCode => 'Copy Code';

  @override
  String get copyPin => 'Copy PIN';

  @override
  String get roomCodeCopied => 'Room code copied to clipboard';

  @override
  String get roomPinCopied => 'Room PIN copied to clipboard';

  @override
  String get scanToJoinCloud => 'Scan or open the link from anywhere to join';

  @override
  String get scanToJoinLocal => 'Scan with Ember Audio to join the session';

  @override
  String get directJoinLink => 'Direct Join Link';

  @override
  String get webCompanion => 'Web Companion';

  @override
  String get copyLink => 'Copy Link';

  @override
  String get joinLinkCopied => 'Join link copied';

  @override
  String get sessionPermissions => 'SESSION PERMISSIONS';

  @override
  String get guestPlaybackControls => 'Guest playback controls';

  @override
  String get allowGuestsToControlPlayback =>
      'Allow guests to pause, play, and skip songs';

  @override
  String get queueReordering => 'Queue reordering';

  @override
  String get allowGuestsToReorderQueue =>
      'Allow guests to change the play order';

  @override
  String get guestTrackSubmissions => 'Guest track submissions';

  @override
  String get allowGuestsToSubmitTracks =>
      'Allow guests to search and add songs';

  @override
  String get nameLocked => 'Name locked';

  @override
  String get unlockGuestName => 'Unlock guest name';

  @override
  String get lockGuestName => 'Lock guest name';

  @override
  String get renameGuest => 'Rename guest';

  @override
  String get removeParticipant => 'Remove Participant';

  @override
  String get endMixtapeSession => 'End Mixtape Session';

  @override
  String get invalidMixtapeQrCode => 'Invalid Mixtape QR Code';

  @override
  String get cloudCodeTab => 'Cloud Code';

  @override
  String get nearbyWifiTab => 'Nearby Wi-Fi';

  @override
  String get manualIpTab => 'Manual IP';

  @override
  String get yourNicknameOptional => 'Your Nickname (Optional)';

  @override
  String get nicknameNatoHint => 'Defaults to NATO letter (e.g. Alfa)';

  @override
  String get scanQrCodeToJoin => 'Scan QR Code to Join';

  @override
  String get cloudRoomCodeHeader => 'CLOUD ROOM CODE';

  @override
  String get enterRoomCodePrompt =>
      'Enter the 6-letter room code provided by the host.';

  @override
  String get sixLetterRoomCode => '6-Letter Room Code';

  @override
  String get pleaseEnterValidRoomCode =>
      'Please enter a valid 6-letter room code';

  @override
  String get joinCloudMixtape => 'Join Cloud Mixtape';

  @override
  String get scanningLocalWifiForMixtapes =>
      'Scanning local Wi-Fi for Mixtapes...';

  @override
  String get foundSessionsHeader => 'FOUND SESSIONS';

  @override
  String get directWifiHeader => 'DIRECT WI-FI CONNECTION';

  @override
  String get hostIpAddress => 'Host IP Address';

  @override
  String get hostIpHint => 'e.g. 192.168.1.45';

  @override
  String get fourDigitRoomPin => '4-Digit Room PIN';

  @override
  String get roomPinHint => 'e.g. 7842';

  @override
  String get pleaseEnterHostIpAndPin => 'Please enter Host IP and PIN';

  @override
  String get connectToSession => 'Connect to Session';

  @override
  String get mixtapeLive => 'Mixtape Live';

  @override
  String get mixtapeActive => 'Mixtape Active';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return 'Added by $nickname';
  }

  @override
  String get replay10s => 'Replay 10s';

  @override
  String get forward10s => 'Forward 10s';

  @override
  String get noTracksInLibrary => 'No tracks in library';

  @override
  String get importSomeMusicFirst => 'Import some music first';

  @override
  String noTracksMatchingQuery(String query) {
    return 'No tracks match \"$query\"';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return 'Cannot play \"$title\" without an internet connection.';
  }

  @override
  String get viewTracks => 'View tracks';

  @override
  String get inLibrary => 'In library';

  @override
  String get statusPlayed => 'Played';

  @override
  String versionWithBuild(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return 'Version $version';
  }

  @override
  String get madeWithLove => 'Made with ❤️ by humans.';

  @override
  String get searchSongsArtistsAlbumsHint => 'Search songs, artists, albums...';

  @override
  String get join => 'Join';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return 'Connected to your self-hosted relay at $host.';
  }

  @override
  String get mixtapeCloudGuestsInfo =>
      'Guests can join from cellular data or any Wi-Fi using a 6-letter room code.';

  @override
  String get mixtapeLocalWifiGuestsInfo =>
      'Guests must be on the same local Wi-Fi network.';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return 'Relay: $host (Custom Free)';
  }

  @override
  String get mixtapeOfficialRelayStatus => 'Relay: api.emberaud.io (Official)';

  @override
  String get sleepTimer => 'Sleep Timer';

  @override
  String get sleepTimerTurnOff => 'Turn Off Timer';

  @override
  String get sleepTimerEndOfTrack => 'End of current track';

  @override
  String get sleepTimerEndOfEpisode => 'End of current episode';

  @override
  String get sleepTimerFadeOut => 'Fade out audio';

  @override
  String get sleepTimerFadeOutDesc =>
      'Gradually lowers volume over the final 30 seconds';

  @override
  String get sleepTimerCustom => 'Custom time';

  @override
  String get sleepTimerAdd5Min => '+5 min';

  @override
  String get sleepTimerAdd15Min => '+15 min';

  @override
  String get sleepTimerCancelled => 'Sleep timer turned off';

  @override
  String sleepTimerSetFor(String time) {
    return 'Sleep timer set for $time';
  }

  @override
  String sleepTimerActive(String time) {
    return 'Sleep Timer: $time';
  }

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get equalizer => 'Equalizer';

  @override
  String get equalizerEnable => 'Enable Equalizer';

  @override
  String get equalizerDescription =>
      'Adjust 10-band frequency response and tone controls';

  @override
  String get equalizerPresets => 'Presets';

  @override
  String get equalizerPreset => 'Preset';

  @override
  String get equalizerReset => 'Reset';

  @override
  String get equalizerSavePreset => 'Save Preset';

  @override
  String get equalizerPresetName => 'Preset Name';

  @override
  String get equalizerDeletePreset => 'Delete Preset';

  @override
  String get equalizerCustom => 'Custom';

  @override
  String get equalizerToneControls => 'Tone Controls';

  @override
  String get equalizerBassBoost => 'Bass Boost';

  @override
  String get equalizerTrebleBoost => 'Treble';

  @override
  String get equalizerPresetFlat => 'Flat';

  @override
  String get equalizerPresetAcoustic => 'Acoustic';

  @override
  String get equalizerPresetBassBooster => 'Bass Booster';

  @override
  String get equalizerPresetBassReducer => 'Bass Reducer';

  @override
  String get equalizerPresetClassical => 'Classical';

  @override
  String get equalizerPresetElectronic => 'Electronic';

  @override
  String get equalizerPresetHipHop => 'Hip-Hop';

  @override
  String get equalizerPresetPop => 'Pop';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetVocalBoost => 'Vocal Boost';

  @override
  String equalizerPresetSaved(String name) {
    return 'Preset \"$name\" saved';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return 'Preset \"$name\" deleted';
  }

  @override
  String get favorites => 'Favorites';

  @override
  String get favorite => 'Favorite';

  @override
  String get addToFavorites => 'Add to Favorites';

  @override
  String get removeFromFavorites => 'Remove from Favorites';

  @override
  String get addedToFavorites => 'Added to Favorites';

  @override
  String get removedFromFavorites => 'Removed from Favorites';

  @override
  String get favoritesDescription => 'Your favorite tracks';

  @override
  String get noFavoritesYet => 'No favorites yet';

  @override
  String get noFavoritesYetDesc =>
      'Tap the heart icon on any song to save it to your favorites';

  @override
  String get audioOutput => 'Audio Output';

  @override
  String get wirelessAudio => 'Wireless Audio';

  @override
  String get standardAudioOutput => 'Built-in / Wired Output';

  @override
  String get speaker => 'Speaker';

  @override
  String get headphones => 'Headphones';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get castAudio => 'Cast / Wireless Audio';

  @override
  String connectedTo(String device) {
    return 'Connected to $device';
  }

  @override
  String get airPlayOrBluetooth => 'AirPlay & Bluetooth';

  @override
  String get switchAudioDevice => 'Switch Audio Device';

  @override
  String get activeRoute => 'Active';

  @override
  String get offlineOnlyWhenNoWifi =>
      'Only Play Downloaded Content Off Wi-Fi / Airplane Mode';

  @override
  String get offlineOnlyWhenNoWifiDesc =>
      'Prevents streaming remote files when in Airplane Mode or disconnected from Wi-Fi.';

  @override
  String get trackNotDownloadedForOfflinePlayback =>
      'Track not downloaded for offline playback.';

  @override
  String get scrobbling => 'Scrobbling';

  @override
  String get enableLastFm => 'Enable Last.fm';

  @override
  String get enableListenBrainz => 'Enable ListenBrainz';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Last.fm Account';

  @override
  String get lastFmCredentialsNotice =>
      'Your credentials are only shared with Last.fm and are never shared with anyone else.';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'ListenBrainz Account';

  @override
  String get listenBrainzCredentialsNotice =>
      'Your token is only shared with ListenBrainz and is never shared with anyone else.';

  @override
  String get logInToScrobble => 'Log in to scrobble your music history';

  @override
  String get enterUserToken => 'Enter user token from ListenBrainz profile';

  @override
  String authenticatedAs(String username) {
    return 'Connected as $username';
  }

  @override
  String get notConnected => 'Not connected';

  @override
  String get connect => 'Connect';

  @override
  String get userToken => 'User Token';

  @override
  String get scrobblePodcasts => 'Scrobble Podcasts';

  @override
  String get scrobblePodcastsDesc =>
      'Submit playback history for podcast episodes';

  @override
  String get scrobbleWifiOnly => 'Only Scrobble on Wi-Fi';

  @override
  String get scrobbleWifiOnlyDesc =>
      'Queue scrobbles while on cellular and submit when connected to Wi-Fi';

  @override
  String get pendingScrobbles => 'Pending Scrobbles';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString pending scrobbles',
      one: '1 pending scrobble',
      zero: 'No pending scrobbles',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc =>
      'Offline scrobbles sync automatically when reconnected';

  @override
  String get flushScrobblesNow => 'Sync Now';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Synced $countString scrobbles',
      one: 'Synced 1 scrobble',
      zero: 'No pending scrobbles to sync',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => 'Export Diagnostic Report';

  @override
  String get exportDiagnosticReportSubtitle =>
      'Generate and share an anonymized report for troubleshooting';

  @override
  String get termsOfUseSubtitle =>
      'Apple Standard EULA (App Store distribution; source is AGPL-3.0)';

  @override
  String get viewOnline => 'View Online';

  @override
  String get offload => 'Offload';

  @override
  String trackOffloaded(String title) {
    return 'Offloaded \"$title\"';
  }

  @override
  String offloadedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Offloaded $count tracks',
      one: 'Offloaded 1 track',
    );
    return '$_temp0';
  }

  @override
  String offloadingTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Offloading $count tracks...',
      one: 'Offloading 1 track...',
    );
    return '$_temp0';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left ($duration left)',
      one: '1 left ($duration left)',
    );
    return '$_temp0';
  }

  @override
  String get libraryGroupAlbum => 'Album';

  @override
  String get offlineOnlyDuration => 'Keep Enabled For';

  @override
  String get offlineOnlyDurationUntilTurnedOff => 'Until turned off';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc =>
      'Remains active until you turn this setting off.';

  @override
  String get offlineOnlyDuration30Min => '30 minutes';

  @override
  String get offlineOnlyDuration1Hour => '1 hour';

  @override
  String get offlineOnlyDuration2Hours => '2 hours';

  @override
  String get offlineOnlyDuration4Hours => '4 hours';

  @override
  String get offlineOnlyDuration8Hours => '8 hours';

  @override
  String get offlineOnlyDuration12Hours => '12 hours';

  @override
  String get offlineOnlyDuration24Hours => '24 hours';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return 'Automatically turns off at $time.';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return 'Automatically turns off tomorrow at $time.';
  }

  @override
  String get downloadAllTracks => 'Download all tracks';

  @override
  String get mixtapeQueueDialogTitle => 'Mixtape Queue';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count upcoming tracks',
      one: '1 upcoming track',
    );
    return 'You currently have $_temp0 in your queue. Would you like to start a new queue or use your current queue for this Mixtape session?';
  }

  @override
  String get startNewQueue => 'Start New Queue';

  @override
  String get useCurrentQueue => 'Use Current Queue';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return 'Enter the 4-digit PIN shown on the host device to join $sessionName.';
  }

  @override
  String get confirmExternalHostTitle => 'Connect to Host?';

  @override
  String confirmExternalHostMessage(String host) {
    return 'This QR code points to $host. Only join Mixtape sessions hosted by people you trust.';
  }

  @override
  String get hideFromMixtapeSearch => 'Hide from Mixtape Search';

  @override
  String get unhideFromMixtapeSearch => 'Unhide from Mixtape Search';

  @override
  String get hiddenFromMixtapeSearch => 'Hidden from Mixtape search';

  @override
  String get unhiddenFromMixtapeSearch => 'Visible in Mixtape search';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      'Keep Ember open or start playing a track so guests on Wi-Fi can stay connected and search.';

  @override
  String get keepScreenOn => 'Keep Screen On';

  @override
  String get keepScreenOnWhileHostingSubtitle =>
      'Prevent the display from auto-locking during this Mixtape session';

  @override
  String get keepScreenOnDefaultSubtitle =>
      'Automatically keep the screen awake while hosting a Mixtape';

  @override
  String get mixtapeSectionGuestSearch => 'Guest Search & Content';

  @override
  String get mixtapeSectionHostingDefaults => 'Hosting Defaults';

  @override
  String get mixtapeSectionDefaultPermissions => 'Default Session Permissions';

  @override
  String get mixtapeSectionSessionLimits => 'Session Limits';

  @override
  String get mixtapeSectionNetworkRelay => 'Network & Relay';

  @override
  String get mixtapeHiddenItemsTitle => 'Hidden from Mixtape Search';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '$count hidden';
  }

  @override
  String get mixtapeHiddenItemsNone => 'None';

  @override
  String get mixtapeHiddenItemsEmpty =>
      'No tracks, albums, or artists are hidden from Mixtape guest search.';

  @override
  String get mixtapeUnhideAll => 'Unhide All';

  @override
  String get mixtapeUnhideAllConfirm =>
      'Make all hidden tracks, albums, and artists visible in guest Mixtape searches again?';

  @override
  String get mixtapeHideExplicit => 'Hide Explicit Tracks';

  @override
  String get mixtapeHideExplicitSubtitle =>
      'Exclude explicit tracks from guest Mixtape searches and requests';

  @override
  String get mixtapeDefaultHostNickname => 'Default Host Nickname';

  @override
  String get mixtapeDefaultHostingMode => 'Default Hosting Mode';

  @override
  String get mixtapeQueueStartBehavior => 'Queue Behavior on Start';

  @override
  String get mixtapeQueueBehaviorAsk => 'Ask every time';

  @override
  String get mixtapeQueueBehaviorStartNew => 'Always start new queue';

  @override
  String get mixtapeQueueBehaviorUseCurrent => 'Always use current queue';

  @override
  String get guestTrackRemoval => 'Guest Track Removal';

  @override
  String get allowGuestsToRemoveTracks =>
      'Allow guests to remove any track from the queue';

  @override
  String get lockGuestNicknamesByDefault => 'Lock Guest Nicknames by Default';

  @override
  String get lockGuestNicknamesByDefaultSubtitle =>
      'Keep assigned guest nicknames locked unless unlocked by host';

  @override
  String get mixtapeMaxGuests => 'Max Guests';

  @override
  String get mixtapeMaxQueueLength => 'Max Queue Length';

  @override
  String get mixtapeLocalServerPort => 'Local Wi-Fi Server Port';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535 (default 8080)';

  @override
  String get mixtapeInvalidPortRange => 'Enter a port between 1024 and 65535.';

  @override
  String get screenOrientation => 'Screen orientation';

  @override
  String get orientationSystem => 'Automatic';

  @override
  String get orientationSystemSubtitle => 'Follow device rotation.';

  @override
  String get orientationPortrait => 'Portrait';

  @override
  String get orientationPortraitSubtitle =>
      'Lock the app in vertical orientation.';

  @override
  String get orientationLandscape => 'Landscape';

  @override
  String get orientationLandscapeSubtitle =>
      'Lock the app in horizontal orientation.';

  @override
  String get showcaseAppearanceOrientationDesc =>
      'Choose whether the app rotates automatically or stays locked in portrait or landscape mode.';

  @override
  String get sourceCodeAndLicenseTitle => 'Source Code & License (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'Free software under GNU AGPL-3.0 · View source on GitHub';

  @override
  String get showcaseSourceCodeDesc =>
      'View Ember Audio\'s public source code repository and GNU AGPL-3.0 license.';

  @override
  String get aboutLicenseTitle => 'License & Source Code';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC.\nEmber Audio is free software licensed under the GNU Affero General Public License v3.0 or later (AGPL-3.0-or-later), with Section 7 exceptions for app store distribution and platform SDKs. You may convey and modify it under AGPL-3.0. This program comes with ABSOLUTELY NO WARRANTY.';

  @override
  String get aboutMediaEngineCreditsBody =>
      'Audio playback dynamically links FFmpeg (GNU LGPL-3.0+) and libmpv (GNU LGPL-2.1+) via media_kit_libs_audio. Open Source Licenses below contains the full AGPL-3.0, LGPL-3.0, LGPL-2.1, and third-party notices.';

  @override
  String get sourceCodeGithub => 'Source Code (GitHub)';

  @override
  String get licenseAgplLabel => 'License (AGPL-3.0)';

  @override
  String get downloadStorageLimit => 'Download Storage Limit';

  @override
  String get downloadStorageLimitDesc =>
      'Maximum storage for downloaded audio. At least 500 MB of device space is always kept free.';

  @override
  String get downloadStorageLimitUnlimited => 'Unlimited';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb GB';
  }

  @override
  String downloadStorageUsage(String used) {
    return 'Using $used';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return 'Using $used of $limit';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      'Cap how much local storage downloaded tracks and podcasts can use. At least 500 MB of device space is always kept free.';

  @override
  String get collapsePlayer => 'Collapse player';

  @override
  String get buffering => 'Buffering';

  @override
  String get playbackPosition => 'Playback position';

  @override
  String get clear => 'Clear';

  @override
  String get done => 'Done';

  @override
  String get edit => 'Edit';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get switchToVisualizer => 'Switch to visualizer';

  @override
  String get switchToArtwork => 'Switch to artwork';

  @override
  String get shuffleOn => 'Shuffle: On';

  @override
  String get shuffleOff => 'Shuffle: Off';

  @override
  String get repeatOff => 'Repeat: Off';

  @override
  String get repeatAll => 'Repeat: All';

  @override
  String get repeatOne => 'Repeat: One';

  @override
  String get playbackStatusPlaying => 'Playing';

  @override
  String get playbackStatusPaused => 'Paused';

  @override
  String get serverName => 'Server name';

  @override
  String fieldRequired(String field) {
    return '$field is required';
  }

  @override
  String get invalidPortRange => 'Enter a valid port (1–65535)';

  @override
  String get invalidServerUrlScheme =>
      'URL must start with http:// or https://';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get showFrontCover => 'Show front cover';

  @override
  String get showBackCover => 'Show back cover';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return 'Processing $current of $total files ($percent%)';
  }

  @override
  String get importProcessingLibraryFiles => 'Processing library files...';

  @override
  String get getStarted => 'Get Started';

  @override
  String get proPlansLoadFailed =>
      'Subscription plans could not be loaded from the store. Please try again.';

  @override
  String proRateWeekly(String price) {
    return 'week at $price';
  }

  @override
  String proRateMonthly(String price) {
    return 'month at $price';
  }

  @override
  String proRateAnnual(String price) {
    return 'year at $price';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return 'Payment will be charged to your App Store account at confirmation of purchase. Subscription automatically renews each $rate until you cancel anytime in App Store Account Settings at least 24 hours before the end of the current period. You can manage or cancel your subscription anytime in your Apple ID account settings. By tapping Continue, you agree to this auto-renewal, our Terms of Use (EULA), and Privacy Policy.';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return 'Payment will be charged to your Google Play account at confirmation of purchase. Subscription automatically renews each $rate until you cancel anytime in Google Play Subscriptions before the end of the current period. Ember Audio source code is licensed under GNU AGPL-3.0; your subscription unlocks the hosted Cloud Mixtape relay.';
  }

  @override
  String get loading => 'Loading';

  @override
  String get rssPreferSkipRewindControls =>
      'Prefer 10-second skip & rewind controls';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      'Show 10-second skip forward and rewind buttons instead of previous and next on the lock screen and media center';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      'Show 10-second rewind and skip forward controls instead of previous and next on the lock screen and media center when playing podcast episodes.';
}

/// The translations for English, as used in Canada (`en_CA`).
class AppLocalizationsEnCa extends AppLocalizationsEn {
  AppLocalizationsEnCa() : super('en_CA');

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => 'Library';

  @override
  String get tabMusic => 'Music';

  @override
  String get tabRssFeeds => 'RSS Feeds';

  @override
  String get navSearch => 'Search';

  @override
  String get navPlaylists => 'Playlists';

  @override
  String get navRemote => 'Remote';

  @override
  String get navSettings => 'Settings';

  @override
  String get nowPlaying => 'Now Playing';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get skipNext => 'Next';

  @override
  String get skipPrevious => 'Previous';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get repeat => 'Repeat';

  @override
  String get queue => 'Queue';

  @override
  String get emptyLibrary =>
      'No tracks yet. Import media or download from remote server.';

  @override
  String get importMedia => 'Import media';

  @override
  String get scanLibrary => 'Scan library';

  @override
  String get unknownArtist => 'Unknown artist';

  @override
  String get unknownAlbum => 'Unknown album';

  @override
  String get unknownTitle => 'Unknown title';

  @override
  String get artists => 'Artists';

  @override
  String get albums => 'Albums';

  @override
  String get songs => 'Songs';

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artists',
      one: '1 artist',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count albums',
      one: '1 album',
    );
    return '$_temp0';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String get createPlaylist => 'Create playlist';

  @override
  String get generateMoodPlaylist => 'Generate mood-based playlist';

  @override
  String get importRemotePlaylist => 'Import from server';

  @override
  String get selectServer => 'Select server';

  @override
  String get noRemotePlaylistsFound => 'No playlists found on this server.';

  @override
  String get noRemoteServersConfigured => 'No remote servers configured.';

  @override
  String get configureServerInRemote =>
      'Add a server in the Remote tab to import playlists.';

  @override
  String get importPlaylist => 'Import playlist';

  @override
  String get importingPlaylist => 'Importing playlist...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return 'Imported playlist \"$name\" ($_temp0)';
  }

  @override
  String get selectMood => 'Select mood';

  @override
  String get regeneratePlaylist => 'Regenerate playlist';

  @override
  String get renamePlaylist => 'Rename playlist';

  @override
  String get deletePlaylist => 'Delete playlist';

  @override
  String get playlistName => 'Playlist name';

  @override
  String get addToPlaylist => 'Add to playlist';

  @override
  String get removeFromPlaylist => 'Remove from Playlist';

  @override
  String get emptyPlaylist => 'This playlist is empty.';

  @override
  String get remoteServers => 'Remote servers';

  @override
  String get addServer => 'Add server';

  @override
  String get serverType => 'Server type';

  @override
  String get token => 'Token';

  @override
  String get editServer => 'Edit server';

  @override
  String get host => 'Host';

  @override
  String get port => 'Port';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get remoteRoot => 'Remote root';

  @override
  String get testConnection => 'Test connection';

  @override
  String get connectionSuccess => 'Connected successfully';

  @override
  String get connectionFailed => 'Connection failed';

  @override
  String get browse => 'Browse';

  @override
  String get download => 'Download';

  @override
  String get downloads => 'Downloads';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get retry => 'Retry';

  @override
  String get visualizer => 'Visualizer';

  @override
  String get visualizerBars => 'Bars';

  @override
  String get visualizerWaveform => 'Waveform';

  @override
  String get visualizerCircular => 'Circular';

  @override
  String get visualizerAlbumArtBars => 'Album Art Bars';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Language';

  @override
  String get appearance => 'Appearance';

  @override
  String get colorScheme => 'Color scheme';

  @override
  String get playback => 'Playback';

  @override
  String get streamingQuality => 'Streaming Quality';

  @override
  String get downloadQuality => 'Download Quality';

  @override
  String get audioQualityLow => 'Low (96 kbps)';

  @override
  String get audioQualityMedium => 'Medium (160 kbps)';

  @override
  String get audioQualityHigh => 'High (320 kbps)';

  @override
  String get audioQualityLossless => 'Lossless';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get confirmDelete => 'Are you sure you want to delete this?';

  @override
  String get noServers => 'No servers configured.';

  @override
  String get downloadQueued => 'Download queued';

  @override
  String get downloadComplete => 'Download complete';

  @override
  String get downloadFailed => 'Download failed';

  @override
  String get search => 'Search';

  @override
  String get tracks => 'Tracks';

  @override
  String get settings => 'Settings';

  @override
  String get resumePlayback => 'Resume Playback';

  @override
  String get crossfade => 'Crossfade';

  @override
  String get normalizeVolume => 'Normalize Volume';

  @override
  String get autoRegenerateMoodPlaylists => 'Auto-regenerate mood playlists';

  @override
  String get downloadOverWifiOnly => 'Download over Wi-Fi only';

  @override
  String get downloadOverWifiOnlyDesc =>
      'Restrict background downloads and automatic update checks to Wi-Fi';

  @override
  String get downloadNotifications => 'Download Notifications';

  @override
  String get downloadNotificationsDesc =>
      'Show download progress outside the app';

  @override
  String get downloadNotificationStyle => 'Download Progress Display';

  @override
  String get downloadNotificationStyleDesc =>
      'Choose how download progress is displayed outside the app';

  @override
  String get downloadNotificationStyleNotifications => 'Notifications';

  @override
  String get downloadNotificationStyleLiveActivities => 'Live Activities';

  @override
  String get maxConcurrentDownloads => 'Concurrent downloads limit';

  @override
  String get hideIncompatibleFiles => 'Hide Incompatible Files';

  @override
  String get hideIncompatibleFilesSubtitle =>
      'Filters out files in the remote browser that the app cannot play';

  @override
  String get incompatibleFile => 'Incompatible file';

  @override
  String get libraryAndPerformance => 'Library & Performance';

  @override
  String get regenerateArtworkThumbnails => 'Regenerate Artwork Thumbnails';

  @override
  String get regenerateThumbnailsSubtitle =>
      'Creates small (128x128), medium (512x512), and large (2048x2048) optimized thumbnails for all tracks';

  @override
  String get regeneratingThumbnails =>
      'Regenerating artwork thumbnails in background...';

  @override
  String regeneratedThumbnailsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Regenerated thumbnails for $count tracks',
      one: 'Regenerated thumbnails for 1 track',
    );
    return '$_temp0';
  }

  @override
  String downloadingTab(int count) {
    return 'Downloading ($count)';
  }

  @override
  String queuedTab(int count) {
    return 'Queued ($count)';
  }

  @override
  String completedTab(int count) {
    return 'Completed ($count)';
  }

  @override
  String get clearDownloadCache => 'Clear Download Cache';

  @override
  String get clearDownloadCacheSubtitle =>
      'Deletes all completed download records from the database';

  @override
  String get downloadCacheCleared => 'Download cache cleared';

  @override
  String queuedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Queued $count tracks',
      one: 'Queued 1 track',
    );
    return '$_temp0';
  }

  @override
  String get deleteTracks => 'Delete Tracks';

  @override
  String confirmDeleteTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Are you sure you want to permanently delete these $count tracks from disk?',
      one: 'Are you sure you want to permanently delete this track from disk?',
    );
    return '$_temp0';
  }

  @override
  String get editTags => 'Edit Tags';

  @override
  String get musicBrainzInfo => 'MusicBrainz Info';

  @override
  String get toggleFilter => 'Toggle Filter';

  @override
  String get searchSongHint => 'Search Song...';

  @override
  String get genres => 'Genres';

  @override
  String get noTracksMatchFilter => 'No tracks match your filter';

  @override
  String discNumber(int number) {
    return 'Disc $number';
  }

  @override
  String get options => 'Options';

  @override
  String get trackInfo => 'Track Info';

  @override
  String get musicBrainzEnterArtistAlbum =>
      'Please enter an Artist and Album name to auto-fill from MusicBrainz.';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return 'No release found on MusicBrainz for \"$artist - $album\".';
  }

  @override
  String get selectRelease => 'Select Release';

  @override
  String tracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return '$_temp0';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return 'No release tracks found on MusicBrainz for \"$artist - $album\".';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Auto-filled metadata from MusicBrainz ($count tracks matched)',
      one: 'Auto-filled metadata from MusicBrainz (1 track matched)',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzConnectionError =>
      'Unable to connect to MusicBrainz. Please check your internet connection.';

  @override
  String musicBrainzFetchFailed(String error) {
    return 'Failed to fetch MusicBrainz data: $error';
  }

  @override
  String get editTrackTags => 'Edit Track Tags';

  @override
  String editTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Edit Tags ($count Tracks)',
      one: 'Edit Tags (1 Track)',
    );
    return '$_temp0';
  }

  @override
  String get autoFill => 'Auto-Fill';

  @override
  String get title => 'Title';

  @override
  String get titleCannotBeEditedMulti =>
      'Title cannot be edited for multiple tracks';

  @override
  String get artist => 'Artist';

  @override
  String get album => 'Album';

  @override
  String get trackNumberLabel => 'Track #';

  @override
  String get notApplicableMultiSelect => 'N/A for multi-select';

  @override
  String get discNumberLabel => 'Disc #';

  @override
  String get genre => 'Genre';

  @override
  String get explicitContent => 'Explicit Content';

  @override
  String updatedTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Updated tags for $count tracks',
      one: 'Updated tags for 1 track',
    );
    return '$_temp0';
  }

  @override
  String get addToQueue => 'Add to Queue';

  @override
  String get failedToRecognizeFileFormat => 'Failed to recognize file format';

  @override
  String addedToQueue(String title) {
    return 'Added \"$title\" to queue';
  }

  @override
  String get hide => 'Hide';

  @override
  String trackHidden(String title) {
    return 'Hidden \"$title\"';
  }

  @override
  String get reorder => 'Reorder';

  @override
  String get goToAlbum => 'Go to Album';

  @override
  String get goToArtist => 'Go to Artist';

  @override
  String get saveToLibrary => 'Save to Library';

  @override
  String get close => 'Close';

  @override
  String countryLabel(String country) {
    return 'Country: $country';
  }

  @override
  String get noMusicBrainzData => 'No MusicBrainz data found.';

  @override
  String get artistInfo => 'Artist Info';

  @override
  String get albumInfo => 'Album Info';

  @override
  String lengthLabel(String length) {
    return 'Length: $length';
  }

  @override
  String releasedLabel(String date) {
    return 'Released: $date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enqueued $count files for download',
      one: 'Enqueued 1 file for download',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => 'Disconnect';

  @override
  String get confirmDisconnectServer =>
      'Are you sure you want to disconnect from this remote server?';

  @override
  String get filePickerTimeout =>
      'File picker timed out or could not access files. Please ensure files are stored locally on your device.';

  @override
  String get filePickerInaccessible =>
      'Selected files could not be accessed. Please ensure the files are stored locally on your device.';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped inaccessible files',
      one: '1 inaccessible file',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importing $count files ($_temp0 skipped)',
      one: 'Importing 1 file ($skipped inaccessible file skipped)',
    );
    return '$_temp1';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importing $count files...',
      one: 'Importing 1 file...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return 'File picker error: $error';
  }

  @override
  String get importingMusic => 'Importing Music';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get deselectAll => 'Deselect All';

  @override
  String get selectAll => 'Select All';

  @override
  String get trash => 'Trash';

  @override
  String get queueIsEmpty => 'Queue is empty';

  @override
  String get playNext => 'Play Next';

  @override
  String playingNextTrack(String title) {
    return 'Playing next: $title';
  }

  @override
  String get uploadImage => 'Upload Image';

  @override
  String get removeImage => 'Remove Image';

  @override
  String get playlistImageUploaded => 'Playlist image uploaded successfully';

  @override
  String failedToUploadImage(String error) {
    return 'Failed to upload image: $error';
  }

  @override
  String get playlistImageRemoved => 'Playlist image removed';

  @override
  String failedToRemoveImage(String error) {
    return 'Failed to remove image: $error';
  }

  @override
  String get coverImage => 'Cover Image';

  @override
  String get remove => 'Remove';

  @override
  String get containerBgImage => 'Container Background Image';

  @override
  String get reorderPlaylist => 'Reorder Playlist';

  @override
  String get noTracksInPlaylist => 'No tracks in playlist';

  @override
  String addedTracksToPlaylist(int count, String name) {
    return 'Added $count tracks to $name';
  }

  @override
  String get noActiveDownloads => 'No active downloads';

  @override
  String get noQueuedDownloads => 'No queued downloads';

  @override
  String get waitingInQueue => 'Waiting in queue...';

  @override
  String get noCompletedDownloads => 'No completed downloads';

  @override
  String get completedTapToPlay => 'Completed · Tap to play';

  @override
  String playingFile(String fileName) {
    return 'Playing $fileName';
  }

  @override
  String get songFileNotFound => 'Song file not found in library';

  @override
  String get importingMedia => 'Importing media...';

  @override
  String get importFiles => 'Import Files';

  @override
  String queuedTracks(int count) {
    return 'Queued $count tracks';
  }

  @override
  String trashedTracks(int count) {
    return 'Trashed $count tracks';
  }

  @override
  String deletedTracksFromDisk(int count) {
    return 'Deleted $count tracks from disk';
  }

  @override
  String get searchArtistHint => 'Search Artist...';

  @override
  String get noArtistsMatchFilter => 'No artists match your filter';

  @override
  String get noAlbumsMatchFilter => 'No albums match your filter';

  @override
  String get editArtistInfo => 'Edit Artist Info';

  @override
  String get biography => 'Biography';

  @override
  String get profilePicture => 'Profile Picture';

  @override
  String get change => 'Change';

  @override
  String get setCover => 'Set Cover';

  @override
  String get setBackground => 'Set Background';

  @override
  String get suggestedBandcampSquare =>
      'Suggested Bandcamp Photos (Square first)';

  @override
  String get suggestedBandcampRect =>
      'Suggested Bandcamp Photos (Rectangular first)';

  @override
  String get suggestedPhotos => 'Suggested Photos';

  @override
  String artistImageUploaded(String artist) {
    return 'Artist image uploaded successfully for $artist';
  }

  @override
  String artistImageRemoved(String artist) {
    return 'Artist image removed for $artist';
  }

  @override
  String get queueArtist => 'Queue Artist';

  @override
  String get uploadArtistImage => 'Upload Artist Image';

  @override
  String get removeArtistImage => 'Remove Artist Image';

  @override
  String get changeLinkedWebsite => 'Change Linked Website';

  @override
  String get linkArtistWebsite => 'Link Artist Website';

  @override
  String get refreshArtistInfo => 'Refresh Artist Info';

  @override
  String get select => 'Select';

  @override
  String get trashTracks => 'Trash Tracks';

  @override
  String linkArtistTitle(String artist) {
    return 'Link $artist';
  }

  @override
  String get linkArtistPrompt =>
      'Enter a MusicBrainz URL/MBID or Bandcamp URL to link with this artist:';

  @override
  String get urlOrMbidLabel => 'URL or MBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... or MBID or Bandcamp URL';

  @override
  String get linkingArtistInfo => 'Linking and scraping artist info...';

  @override
  String errorLinkingArtist(String error) {
    return 'Error linking artist: $error';
  }

  @override
  String get successfullyLinkedArtist => 'Successfully linked artist';

  @override
  String get link => 'Link';

  @override
  String get refreshingArtistInfo => 'Refreshing artist info...';

  @override
  String errorRefreshingArtist(String error) {
    return 'Error refreshing artist: $error';
  }

  @override
  String get successfullyRefreshedArtist =>
      'Successfully refreshed artist info';

  @override
  String get importCompleted => 'Import completed successfully';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · Downloading';
  }

  @override
  String get newestAdded => 'Newest Added';

  @override
  String get oldestAdded => 'Oldest Added';

  @override
  String get sortPlaylist => 'Sort Playlist';

  @override
  String votes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Votes',
      one: 'Vote',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzReturnedMultipleGenres =>
      'MusicBrainz returned multiple genres. Select a primary genre for the track tags:';

  @override
  String get apply => 'Apply';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Artworks',
      one: '1 Artwork',
    );
    return '$_temp0';
  }

  @override
  String get allTags => 'All Tags';

  @override
  String get addTag => 'Add Tag';

  @override
  String get tagName => 'Tag Name';

  @override
  String get tagHint => 'e.g. COMMENT';

  @override
  String get value => 'Value';

  @override
  String get savedLocally => 'Saved on device';

  @override
  String get remoteLocation => 'Stored on remote server';

  @override
  String get addToLibrary => 'Add to library';

  @override
  String get addedToLibrary => 'Added to library';

  @override
  String get queued => 'Queued';

  @override
  String get noDownloads => 'No downloads';

  @override
  String get currentDirectory => 'Current directory';

  @override
  String get crashReporting => 'Crash Reporting';

  @override
  String get crashReportingSubtitle =>
      'Send anonymous crash reports to help identify and fix app issues. No user identity is recorded.';

  @override
  String get crashReportingDialogMessage =>
      'Help us improve Ember Audio by sharing anonymous crash reports when something goes wrong. No user identity or personal data is logged. You can change this preference anytime in Settings.';

  @override
  String get decline => 'Decline';

  @override
  String get accept => 'Accept';

  @override
  String get cropPositionProfilePicture => 'Position Profile Picture';

  @override
  String get cropPositionImage => 'Position Image';

  @override
  String get cropPositionContainerBackground => 'Position Container Background';

  @override
  String get customTag => 'Custom tag';

  @override
  String get removeTag => 'Remove tag';

  @override
  String get playlistDescription => 'Description';

  @override
  String get statusRunning => 'Running';

  @override
  String get statusQueued => 'Queued';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => 'Color mode';

  @override
  String get layoutMode => 'Layout mode';

  @override
  String get layoutList => 'List layout';

  @override
  String get layoutTile => 'Tile layout';

  @override
  String get density => 'Density';

  @override
  String get densitySpacious => 'Spacious';

  @override
  String get densitySpaciousSubtitle =>
      'Plenty of room between Inputs, Icons and Text. Good for large displays.';

  @override
  String get densityNormal => 'Normal';

  @override
  String get densityNormalSubtitle =>
      'Inputs, Icons and Text and enough room to be discernible. Good for medium displays.';

  @override
  String get densityCompact => 'Compact';

  @override
  String get densityCompactSubtitle =>
      'Very little amount of space between Inputs, Icons and Text. Artist, Album, and Track art will not be displayed in lists. Good for small displays.';

  @override
  String get privacyAndDiagnostics => 'Privacy & Diagnostics';

  @override
  String get welcomeBack => 'Welcome back.';

  @override
  String get splashWarmingUp => 'Please wait while the app warms up...';

  @override
  String get highQualityAudio => 'High Quality Audio';

  @override
  String get errorUnexpected => 'Unexpected error';

  @override
  String get errorDatabase => 'Database error';

  @override
  String get errorFile => 'File error';

  @override
  String get errorNetwork => 'Network error';

  @override
  String get errorRemote => 'Remote error';

  @override
  String get errorPlayback => 'Playback error';

  @override
  String get errorValidation => 'Validation error';

  @override
  String get errorNotFound => 'Not found';

  @override
  String get sort => 'Sort';

  @override
  String get privacyPolicyTitle => 'Privacy Policy & Data Rights';

  @override
  String get privacyPolicySubtitle =>
      'View GDPR, CCPA disclosures & offline data rights';

  @override
  String get privacyPolicyOfflineTitle => 'Your Privacy & Offline-First Design';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audio is designed as an offline-first music player. Your media library, play counts, playlists, and settings are stored locally on your device in an encrypted SQLite database.';

  @override
  String get privacyPolicyGdprTitle => 'GDPR & CCPA Compliance';

  @override
  String get privacyPolicyGdprBody =>
      '• Data Ownership: We do not sell, rent, or monetize any user data.\n• Telemetry & Crash Logs: Diagnostic crash reporting via Firebase Crashlytics is strictly opt-in/opt-out. You can toggle this setting anytime under Settings > Privacy & Diagnostics.\n• Right to Erasure: Clearing local app data immediately deletes stored media files and cached data from your device, while \"Clear Download Cache\" in Settings removes downloaded file records from the database.';

  @override
  String get privacyPolicySafeHarborTitle =>
      'Copyright Safe Harbor & Remote Sync Terms';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audio is a client media player utility. Remote connection features (SFTP, Subsonic, Plex) are designed exclusively for streaming and managing your private home servers (NAS) and legally acquired media libraries. Ember Audio does not host, index, or distribute copyrighted content, and users are solely responsible for ensuring lawful access rights to connected remote files.';

  @override
  String get privacyPolicyThirdPartyTitle => 'Third-Party Services & Metadata';

  @override
  String get privacyPolicyThirdPartyBody =>
      'Artist and album metadata lookups are processed through authorized public REST APIs (MusicBrainz & Cover Art Archive). MetaBrainz Foundation trademarks and open metadata are credited under CC0 / Creative Commons licenses.';

  @override
  String get aboutAndLegalTitle => 'About Ember & Trademarks';

  @override
  String get aboutAndLegalSubtitle =>
      'Data credits, trademark notices & open source licenses';

  @override
  String get aboutMetadataCreditsTitle => 'Music Metadata & Data Credits';

  @override
  String get aboutMetadataCreditsBody =>
      'Artist, album, and track metadata provided by MusicBrainz / MetaBrainz Foundation under Creative Commons CC0 licenses.';

  @override
  String get aboutTrademarkNoticesTitle => 'Trademark Notices';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlay is a trademark of Apple Inc., registered in the U.S. and other countries.\n• Android Auto is a trademark of Google LLC.\n• MusicBrainz and MetaBrainz are registered trademarks of MetaBrainz Foundation Inc.\n• FFmpeg is a trademark of Fabrice Bellard, originator of the FFmpeg project.';

  @override
  String get openSourceLicenses => 'Open Source Licenses';

  @override
  String get remoteServerNotice =>
      'Notice: Remote connections (SFTP, Subsonic, Plex) are intended exclusively for streaming from your personal home servers (NAS) and authorized media libraries.';

  @override
  String get importTracksPromptTitle => 'Import Tracks to Library?';

  @override
  String get importTracksPromptBody =>
      'Do you wish to import all found tracks from this remote server into your library?';

  @override
  String get importTracksButton => 'Import Tracks';

  @override
  String get importTracksNotNow => 'Not Now';

  @override
  String get importFoundTracks => 'Import Found Tracks';

  @override
  String tracksImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Successfully imported $count tracks',
      one: 'Successfully imported 1 track',
    );
    return '$_temp0';
  }

  @override
  String get remoteImports => 'Imports';

  @override
  String get noImports => 'No imports yet';

  @override
  String get clearImportHistory => 'Clear completed imports';

  @override
  String importProgress(int processed, int total) {
    return '$processed of $total tracks imported';
  }

  @override
  String get importingServer => 'Indexing server...';

  @override
  String importErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errors',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String get viewImportProgress => 'View Progress';

  @override
  String importStarted(String serverName) {
    return 'Import started for $serverName';
  }

  @override
  String get resumeImport => 'Resume Import';

  @override
  String get importCancelled => 'Import cancelled';

  @override
  String get skippingExistingTracks => 'Skipping already imported tracks...';

  @override
  String get unsubscribePodcast => 'Unsubscribe Podcast';

  @override
  String confirmUnsubscribePodcast(String title) {
    return 'Are you sure you want to unsubscribe from \"$title\"?';
  }

  @override
  String get unsubscribe => 'Unsubscribe';

  @override
  String get deleteDownload => 'Delete Download';

  @override
  String get markAsPlayed => 'Mark as Played';

  @override
  String get unhide => 'Unhide';

  @override
  String get unsubscribeRssFeed => 'Unsubscribe RSS Feed';

  @override
  String get sortEpisodes => 'Sort episodes';

  @override
  String get sortNewestFirst => 'Newest First';

  @override
  String get sortOldestFirst => 'Oldest First';

  @override
  String get noEpisodesInFeed => 'No episodes found in this RSS feed.';

  @override
  String get addRssPodcastFeed => 'Add RSS Podcast Feed';

  @override
  String get enterRssFeedUrlDescription =>
      'Enter an RSS feed URL to subscribe to a podcast channel:';

  @override
  String get feedUrl => 'Feed URL';

  @override
  String get orPickPopularFeed => 'Or pick a popular feed:';

  @override
  String get subscribe => 'Subscribe';

  @override
  String get playLatestEpisode => 'Play Latest Episode';

  @override
  String get addRssFeed => 'Add RSS Feed';

  @override
  String get noRssFeedsSubscribed => 'No RSS Feeds Subscribed';

  @override
  String get subscribeRssFeedsDescription =>
      'Subscribe to podcast RSS feeds to stream episodes directly in Ember Audio.';

  @override
  String get subscribedPodcasts => 'Subscribed Podcasts';

  @override
  String subscribedPodcastsCount(int count) {
    return 'Subscribed Podcasts ($count)';
  }

  @override
  String get refreshAllFeeds => 'Refresh All Feeds';

  @override
  String get podcast => 'Podcast';

  @override
  String episodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes',
      one: '1 episode',
    );
    return '$_temp0';
  }

  @override
  String get episodes => 'Episodes';

  @override
  String get rssCheckNewEpisodes => 'Check for new episodes in background';

  @override
  String get rssCheckNewEpisodesDesc =>
      'Periodically check subscribed feeds for new episodes in the background';

  @override
  String get rssCheckFrequency => 'Check Frequency';

  @override
  String get rssCheckFrequencyDesc =>
      'How often to check for new episodes in the background';

  @override
  String get rssInterval15Min => '15 min';

  @override
  String get rssInterval30Min => '30 min';

  @override
  String get rssInterval1Hour => '1 hour';

  @override
  String get rssInterval4Hours => '4 hours';

  @override
  String get rssInterval6Hours => '6 hours';

  @override
  String get rssInterval12Hours => '12 hours';

  @override
  String get rssIntervalOncePerDay => 'Once per day';

  @override
  String get rssShowNotification => 'Show notification for new episodes';

  @override
  String get rssShowNotificationDesc =>
      'Notify when a new episode is published on a subscribed feed';

  @override
  String get rssAutoDownload => 'Automatically download new episodes';

  @override
  String get rssAutoDownloadDesc =>
      'Download audio files for new episodes when found on subscribed feeds';

  @override
  String get deleteCompletedPodcastDownloads =>
      'Delete completed podcast episodes';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      'Remove local audio files from device when played; episodes remain in your feed for streaming.';

  @override
  String get lyrics => 'Lyrics';

  @override
  String get lyricsSynced => 'Synced';

  @override
  String get lyricsUnsynced => 'Unsynced';

  @override
  String get noLyricsFound => 'No lyrics found';

  @override
  String get selectLrcFile => 'Select .lrc File';

  @override
  String get backToPlayer => 'Back to player';

  @override
  String get setLyricsManually => 'Set lyrics (manually)';

  @override
  String get setLyricsFile => 'Set lyrics file (Unsynced/Synced *.lrc)';

  @override
  String get lyricsFileLoadedSuccess => 'Lyrics file loaded successfully';

  @override
  String failedToLoadLyrics(String error) {
    return 'Failed to load lyrics: $error';
  }

  @override
  String get assignLyricsToTrack => 'Assign Lyrics to Track';

  @override
  String get searchTracksHint => 'Search tracks...';

  @override
  String lyricsAssignedToTrack(String title) {
    return 'Lyrics assigned to \"$title\"';
  }

  @override
  String failedToAssignLyrics(String error) {
    return 'Failed to assign lyrics: $error';
  }

  @override
  String failedToLoadTracks(String error) {
    return 'Failed to load tracks: $error';
  }

  @override
  String get unexpectedErrorOccurred => 'An unexpected error occurred';

  @override
  String get lyricsSavedSuccess => 'Lyrics saved successfully';

  @override
  String failedToSaveLyrics(String error) {
    return 'Failed to save lyrics: $error';
  }

  @override
  String editLyricsTitle(String title) {
    return 'Edit Lyrics - $title';
  }

  @override
  String get addLyricLine => 'Add Lyric Line';

  @override
  String get saveLyrics => 'Save Lyrics';

  @override
  String get setCurrentScrubberTime => 'Set current scrubber time';

  @override
  String get lyricLineTextHint => 'Lyric line text...';

  @override
  String get deleteLine => 'Delete line';

  @override
  String get notAvailableOffline => 'Not available offline';

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return '$_temp0';
  }

  @override
  String get selectTrackToAssignLyrics =>
      'Select a track to assign these lyrics';

  @override
  String get justNow => 'Just Now';

  @override
  String minutesAgo(int count) {
    return '${count}m ago';
  }

  @override
  String hoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String get yesterday => 'Yesterday';

  @override
  String get offloadUnusedDownloads => 'Offload Unused Downloads';

  @override
  String get offloadUnusedDownloadsSubtitle =>
      'Automatically offload downloaded tracks and podcasts if they haven\'t been listened to in a while';

  @override
  String get libraryGrouping => 'Library Grouping';

  @override
  String get libraryGroupingSubtitle =>
      'Group artists in the library by track artist or album artist';

  @override
  String get libraryGroupArtist => 'Artist';

  @override
  String get libraryGroupAlbumArtist => 'Album Artist';

  @override
  String get offloadNever => 'Never';

  @override
  String get offload1Week => '1 Week';

  @override
  String get offload1Month => '1 Month';

  @override
  String get offload6Months => '6 Months';

  @override
  String get offload1Year => '1+ Years';

  @override
  String get viewTrash => 'View Trash';

  @override
  String get viewTrashSubtitle => 'View and manage tracks marked for deletion';

  @override
  String get restore => 'Restore';

  @override
  String get restoreTracks => 'Restore Tracks';

  @override
  String restoredTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return 'Restored $_temp0';
  }

  @override
  String get deletePermanently => 'Delete Permanently';

  @override
  String get trashEmpty => 'Trash is Empty';

  @override
  String get trashEmptySubtitle =>
      'Tracks marked for trash will appear here for 7 days before permanent deletion';

  @override
  String trashDaysRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days remaining',
      one: '1 day remaining',
    );
    return '$_temp0';
  }

  @override
  String trashHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours remaining',
      one: '1 hour remaining',
    );
    return '$_temp0';
  }

  @override
  String trashMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes remaining',
      one: '1 minute remaining',
    );
    return '$_temp0';
  }

  @override
  String get trashDeletingSoon => 'Deleting soon';

  @override
  String get showcaseSkip => 'Skip';

  @override
  String get showcaseNext => 'Next';

  @override
  String get showcaseLibraryTabsDesc =>
      'Switch between your music library and subscribed podcast RSS feeds.';

  @override
  String get showcaseFilterDesc => 'Filter and search artists in your library.';

  @override
  String get showcaseLibraryMixtapeDesc =>
      'Start or join a collaborative Mixtape listening session to sync playback with friends.';

  @override
  String get showcaseImportMediaDesc =>
      'Scan device folders or remote servers to add audio tracks.';

  @override
  String get showcaseSearchDesc =>
      'Search tracks, albums, and artists across your entire music collection.';

  @override
  String get showcaseArtistHeaderDesc =>
      'Play all artist songs, shuffle discography, or edit artist details.';

  @override
  String get showcaseArtistAlbumsFilterDesc =>
      'Quickly filter the artist albums list.';

  @override
  String get showcaseAlbumHeaderDesc =>
      'Play all album tracks, shuffle, or edit album metadata tags.';

  @override
  String get showcaseAlbumTracksFilterDesc =>
      'Quickly filter tracks within this album.';

  @override
  String get showcaseTrashDesc =>
      'Select trashed tracks to restore them back to your library or delete permanently.';

  @override
  String get showcasePlaylistsAddDesc =>
      'Create standard playlists, generate smart mood playlists, or import remote server playlists.';

  @override
  String get showcasePlaylistHeaderDesc =>
      'Play, shuffle, edit playlist details, or reorder and sort tracks.';

  @override
  String get showcasePlaylistFilterDesc =>
      'Search and reorder tracks within this playlist.';

  @override
  String get showcaseNowPlayingScrubberDesc =>
      'Seek playback position and view track duration progress.';

  @override
  String get showcaseNowPlayingControlsDesc =>
      'Play, pause, skip tracks, and toggle shuffle or repeat modes.';

  @override
  String get showcaseNowPlayingQueueDesc =>
      'Open the play queue to view, rearrange, and manage upcoming tracks.';

  @override
  String get showcaseNowPlayingLyricsDesc =>
      'Toggle synchronized lyrics view for songs or view podcast episode notes.';

  @override
  String get showcaseNowPlayingSleepTimerDesc =>
      'Set a sleep timer to pause playback after a duration or at the end of track.';

  @override
  String get showcaseLrcTrackPickerDesc =>
      'Search for a library track to link this LRC lyrics file to.';

  @override
  String get showcaseLyricsSaveDesc =>
      'Save synchronized LRC timestamps to audio tags or file.';

  @override
  String get showcaseLyricsWaveformDesc =>
      'Scrub through audio waveform to fine-tune timestamp accuracy.';

  @override
  String get showcaseLyricsLinesDesc =>
      'Tap lines to synchronize lyrics with audio playback in real-time.';

  @override
  String get showcaseRemoteAddServerDesc =>
      'Add new SFTP, Subsonic, or Plex remote streaming servers.';

  @override
  String get showcaseRemoteServersDesc =>
      'Browse remote music libraries, stream audio, or download tracks offline.';

  @override
  String get showcaseRemoteServerTypeDesc =>
      'Select your server protocol: SFTP for direct SSH file access, Subsonic, or Plex.';

  @override
  String get showcaseRemoteBrowsePathDesc =>
      'Current remote directory path and server name.';

  @override
  String get showcaseRemoteBrowseActionsDesc =>
      'Import remote audio files to library or view active downloads.';

  @override
  String get showcaseRemoteDownloadsDesc =>
      'Monitor active, queued, failed, and completed remote music downloads.';

  @override
  String get showcaseRemoteImportsDesc =>
      'Track background library sync, metadata extraction, and remote track indexing progress.';

  @override
  String get showcaseRssFeedHeaderDesc =>
      'View podcast details, play the latest episode, or update feed metadata.';

  @override
  String get showcaseRssFeedSearchDesc =>
      'Search through episode titles and sort by release date.';

  @override
  String get showcaseAppearanceThemeDesc =>
      'Choose between dynamic System theme, Light mode, or Dark mode.';

  @override
  String get showcaseAppearanceLayoutDesc =>
      'Switch between compact vertical List layout and rich Media Tile grid layout.';

  @override
  String get showcaseColorSchemeDesc =>
      'Pick an accent palette to theme all buttons, sliders, and highlights across Ember Audio.';

  @override
  String get showcaseVisualizerStyleDesc =>
      'Select dynamic audio visualizer render styles: Bars, Waveform, Circular spectrum, or Album Art Bars.';

  @override
  String get showcasePlaybackQualityDesc =>
      'Set default audio bitrate and streaming format for remote playback.';

  @override
  String get showcasePlaybackBehaviorDesc =>
      'Enable seamless playback position restore and crossfade transitions between tracks.';

  @override
  String get showcaseDownloadsQualityDesc =>
      'Select offline audio format and bitrate quality for offline storage.';

  @override
  String get showcaseDownloadsConcurrencyDesc =>
      'Limit parallel background download tasks to balance bandwidth and battery usage.';

  @override
  String get showcaseRssAutoCheckDesc =>
      'Automatically scan subscribed podcast feeds for new episodes in the background.';

  @override
  String get showcaseRssAutoDownloadDesc =>
      'Automatically download new episodes to local storage when published.';

  @override
  String get showcaseOffloadDownloadsDesc =>
      'Automatically remove downloaded media after a period of inactivity to free local disk space.';

  @override
  String get showcaseTrashBinDesc =>
      'Manage soft-deleted songs, restore tracks, or empty the trash bin permanently.';

  @override
  String get showcaseCrashReportingDesc =>
      'Toggle anonymous diagnostic error telemetry and crash reporting.';

  @override
  String get showcaseMixtapeHostDesc =>
      'Host a collaborative listening session to broadcast music and synchronize playback with friends.';

  @override
  String get showcaseMixtapeJoinDesc =>
      'Join an active Mixtape session via a 6-digit PIN code or QR code to listen together in real-time.';

  @override
  String get showcaseEqualizerEnableDesc =>
      'Enable or disable custom audio equalization and DSP sound processing.';

  @override
  String get showcaseEqualizerPresetsDesc =>
      'Select from tuned sound presets like Bass Boost, Vocal, or Rock, or save your own custom preset.';

  @override
  String get showcaseEqualizerBandsDesc =>
      'Fine-tune individual frequency sliders to shape the sound output to your preference.';

  @override
  String get showcaseScrobblingLastFmDesc =>
      'Connect your Last.fm account to automatically log tracks you listen to and sync listening history.';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      'Enter your ListenBrainz user token to submit open listening data and discover music insights.';

  @override
  String get resetFeatureTours => 'Reset Feature Tours';

  @override
  String get resetFeatureToursSubtitle =>
      'Re-enable in-app feature onboarding tours across all pages';

  @override
  String get featureToursResetSuccess =>
      'Feature tours reset. They will show again on each page.';

  @override
  String get pauseEpisode => 'Pause Episode';

  @override
  String noEpisodesMatching(String query) {
    return 'No episodes matching \"$query\"';
  }

  @override
  String podcastEpisodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes',
      one: '1 episode',
    );
    return '$_temp0';
  }

  @override
  String get pullDownToRefreshFeed => 'Pull down to refresh the feed';

  @override
  String get episodeDescription => 'Episode description';

  @override
  String get noDescriptionAvailable =>
      'No description available for this episode.';

  @override
  String get enableNotifications => 'Enable Notifications';

  @override
  String get disableNotifications => 'Disable Notifications';

  @override
  String get enableAutoDownload => 'Enable Auto-download';

  @override
  String get disableAutoDownload => 'Disable Auto-download';

  @override
  String get viewDescription => 'View Description';

  @override
  String get viewDownloaded => 'View Downloaded';

  @override
  String get viewAll => 'View All';

  @override
  String get downloaded => 'Downloaded';

  @override
  String get noDownloadedEpisodes => 'No downloaded episodes';

  @override
  String get proUnlockedTitle =>
      '🔥 Welcome to Ember Pro! Cloud Mixtapes unlocked.';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated =>
      'All premium features are now unlocked. Jam with friends over cloud relay!';

  @override
  String get proPaywallHeadline => 'Host Cloud Mixtapes\nFrom Anywhere';

  @override
  String get proPaywallSubheadline =>
      'Jam with friends across different Wi-Fi and cellular networks with zero configuration.';

  @override
  String get proFeatureCrossNetworkRelayTitle => 'Cross-Network Relay';

  @override
  String get proFeatureCrossNetworkRelayDesc =>
      'Guests join instantly with a 6-letter room code from any network.';

  @override
  String get proFeatureSyncPlaybackTitle => 'Sub-50ms Synchronized Playback';

  @override
  String get proFeatureSyncPlaybackDesc =>
      'Powered by Cloudflare Durable Objects for zero lag queueing & voting.';

  @override
  String get proFeatureArtworkStreamingTitle => 'Live Album Artwork Streaming';

  @override
  String get proFeatureArtworkStreamingDesc =>
      'Automatically encodes and serves high-res album thumbnails to guests.';

  @override
  String get proFeatureUnlimitedFriendsTitle => 'Unlimited Friends';

  @override
  String get proFeatureUnlimitedFriendsDesc =>
      'Only the host needs Pro — all your friends join for free.';

  @override
  String get proPlanAnnual => 'Annual';

  @override
  String get proPlanAnnualBadge => 'BEST VALUE • SAVE 68%';

  @override
  String get proPlanMonthly => 'Monthly';

  @override
  String get proPlanMonthlyBadge => 'SAVE 30%';

  @override
  String get proPlanWeekly => 'Weekly';

  @override
  String get proPlanWeeklySubtitle => 'Flexible, cancel anytime';

  @override
  String get proConnectingToStore =>
      'Connecting to store... (Configure StoreKit IAP in App Store Connect)';

  @override
  String get proContinueButton => 'Continue with Ember Pro';

  @override
  String get restorePurchases => 'Restore Purchases';

  @override
  String get notNow => 'Not Now';

  @override
  String get proSubscriptionDisclaimer =>
      'Subscription auto-renews. Cancel anytime in Apple App Store or Google Play Settings.';

  @override
  String get termsOfUseEula => 'Terms of Use (EULA)';

  @override
  String get cloudRelayServer => 'Cloud Relay Server';

  @override
  String get cloudRelayServerNotice =>
      'The official relay (api.emberaud.io) requires an Ember Pro subscription. If you cloned the repo and deployed your own server on Cloudflare or a VPS, enter your server domain here to host for free at your own expense.';

  @override
  String get customServerDomain => 'Custom Server Domain';

  @override
  String get customServerDomainHint => 'e.g. mixtape.yourdomain.com';

  @override
  String get resetToDefault => 'Reset to Default';

  @override
  String get mixtapeSessions => 'Mixtape Sessions';

  @override
  String get collaborativeListening => 'Collaborative Listening';

  @override
  String get collaborativeListeningSubtitle =>
      'Jam together over cloud or local Wi-Fi with zero accounts required.';

  @override
  String get startMixtape => 'Start a Mixtape';

  @override
  String get startMixtapeSubtitle =>
      'Host music playback and let friends queue & vote on tracks';

  @override
  String get hostDisplayName => 'Host Display Name';

  @override
  String get hostDisplayNameHint => 'e.g. Alex';

  @override
  String get cloud => 'Cloud';

  @override
  String get selfHostedBadge => 'SELF-HOSTED';

  @override
  String get localWiFi => 'Local Wi-Fi';

  @override
  String get startMixtapeButton => 'Start Mixtape';

  @override
  String get joinMixtape => 'Join a Mixtape';

  @override
  String get joinMixtapeSubtitle =>
      'Connect to a nearby session or enter a PIN';

  @override
  String get findAndJoinSessions => 'Find & Join Sessions';

  @override
  String addedToMixtapeTrack(String title) {
    return 'Added to Mixtape: $title';
  }

  @override
  String get typeAboveToSearchHost => 'Type above to search the host library';

  @override
  String noTracksFoundMatching(String query) {
    return 'No tracks found matching \"$query\"';
  }

  @override
  String get changeYourNickname => 'Change Your Nickname';

  @override
  String get nickname => 'Nickname';

  @override
  String get enterYourNickname => 'Enter your nickname';

  @override
  String get mixtapeSession => 'Mixtape Session';

  @override
  String get notConnectedToMixtape => 'Not connected to a Mixtape session';

  @override
  String hostMixtapeTitle(String nickname) {
    return '$nickname\'s Mixtape';
  }

  @override
  String get searchHostLibraryAndAdd => 'Search Host Library & Add Songs';

  @override
  String get nowPlayingOnHost => 'NOW PLAYING ON HOST';

  @override
  String get noTrackPlaying => 'No Track Playing';

  @override
  String get waitingForHostMusic => 'Waiting for host to play music...';

  @override
  String get yourIdentity => 'YOUR IDENTITY';

  @override
  String get nameLockedByHost => 'Name locked by host';

  @override
  String get locked => 'Locked';

  @override
  String get rename => 'Rename';

  @override
  String get lockedByHost => 'Locked by host';

  @override
  String participantsHeaderCount(int count) {
    return 'PARTICIPANTS ($count)';
  }

  @override
  String get youBadge => 'You';

  @override
  String get hostBadge => 'Host';

  @override
  String get renameYourself => 'Rename yourself';

  @override
  String get leaveMixtape => 'Leave Mixtape';

  @override
  String get manageGuest => 'Manage Guest';

  @override
  String get guestNickname => 'Guest Nickname';

  @override
  String get enterNewNickname => 'Enter new nickname';

  @override
  String get lockName => 'Lock Name';

  @override
  String get preventGuestRenaming => 'Prevent guest from renaming themselves';

  @override
  String get mixtapeHost => 'Mixtape Host';

  @override
  String get noActiveHostSession => 'No active host session';

  @override
  String get cloudHostingBadge => 'CLOUD HOSTING';

  @override
  String get hostingBadge => 'HOSTING';

  @override
  String get roomCodeHeader => 'ROOM CODE';

  @override
  String get roomPinHeader => 'ROOM PIN';

  @override
  String get copyCode => 'Copy Code';

  @override
  String get copyPin => 'Copy PIN';

  @override
  String get roomCodeCopied => 'Room code copied to clipboard';

  @override
  String get roomPinCopied => 'Room PIN copied to clipboard';

  @override
  String get scanToJoinCloud => 'Scan or open the link from anywhere to join';

  @override
  String get scanToJoinLocal => 'Scan with Ember Audio to join the session';

  @override
  String get directJoinLink => 'Direct Join Link';

  @override
  String get webCompanion => 'Web Companion';

  @override
  String get copyLink => 'Copy Link';

  @override
  String get joinLinkCopied => 'Join link copied';

  @override
  String get sessionPermissions => 'SESSION PERMISSIONS';

  @override
  String get guestPlaybackControls => 'Guest playback controls';

  @override
  String get allowGuestsToControlPlayback =>
      'Allow guests to pause, play, and skip songs';

  @override
  String get queueReordering => 'Queue reordering';

  @override
  String get allowGuestsToReorderQueue =>
      'Allow guests to change the play order';

  @override
  String get guestTrackSubmissions => 'Guest track submissions';

  @override
  String get allowGuestsToSubmitTracks =>
      'Allow guests to search and add songs';

  @override
  String get nameLocked => 'Name locked';

  @override
  String get unlockGuestName => 'Unlock guest name';

  @override
  String get lockGuestName => 'Lock guest name';

  @override
  String get renameGuest => 'Rename guest';

  @override
  String get removeParticipant => 'Remove Participant';

  @override
  String get endMixtapeSession => 'End Mixtape Session';

  @override
  String get invalidMixtapeQrCode => 'Invalid Mixtape QR Code';

  @override
  String get cloudCodeTab => 'Cloud Code';

  @override
  String get nearbyWifiTab => 'Nearby Wi-Fi';

  @override
  String get manualIpTab => 'Manual IP';

  @override
  String get yourNicknameOptional => 'Your Nickname (Optional)';

  @override
  String get nicknameNatoHint => 'Defaults to NATO letter (e.g. Alfa)';

  @override
  String get scanQrCodeToJoin => 'Scan QR Code to Join';

  @override
  String get cloudRoomCodeHeader => 'CLOUD ROOM CODE';

  @override
  String get enterRoomCodePrompt =>
      'Enter the 6-letter room code provided by the host.';

  @override
  String get sixLetterRoomCode => '6-Letter Room Code';

  @override
  String get pleaseEnterValidRoomCode =>
      'Please enter a valid 6-letter room code';

  @override
  String get joinCloudMixtape => 'Join Cloud Mixtape';

  @override
  String get scanningLocalWifiForMixtapes =>
      'Scanning local Wi-Fi for Mixtapes...';

  @override
  String get foundSessionsHeader => 'FOUND SESSIONS';

  @override
  String get directWifiHeader => 'DIRECT WI-FI CONNECTION';

  @override
  String get hostIpAddress => 'Host IP Address';

  @override
  String get hostIpHint => 'e.g. 192.168.1.45';

  @override
  String get fourDigitRoomPin => '4-Digit Room PIN';

  @override
  String get roomPinHint => 'e.g. 7842';

  @override
  String get pleaseEnterHostIpAndPin => 'Please enter Host IP and PIN';

  @override
  String get connectToSession => 'Connect to Session';

  @override
  String get mixtapeLive => 'Mixtape Live';

  @override
  String get mixtapeActive => 'Mixtape Active';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return 'Added by $nickname';
  }

  @override
  String get replay10s => 'Replay 10s';

  @override
  String get forward10s => 'Forward 10s';

  @override
  String get noTracksInLibrary => 'No tracks in library';

  @override
  String get importSomeMusicFirst => 'Import some music first';

  @override
  String noTracksMatchingQuery(String query) {
    return 'No tracks match \"$query\"';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return 'Cannot play \"$title\" without an internet connection.';
  }

  @override
  String get viewTracks => 'View tracks';

  @override
  String get inLibrary => 'In library';

  @override
  String get statusPlayed => 'Played';

  @override
  String versionWithBuild(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return 'Version $version';
  }

  @override
  String get madeWithLove => 'Made with ❤️ by humans.';

  @override
  String get searchSongsArtistsAlbumsHint => 'Search songs, artists, albums...';

  @override
  String get join => 'Join';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return 'Connected to your self-hosted relay at $host.';
  }

  @override
  String get mixtapeCloudGuestsInfo =>
      'Guests can join from cellular data or any Wi-Fi using a 6-letter room code.';

  @override
  String get mixtapeLocalWifiGuestsInfo =>
      'Guests must be on the same local Wi-Fi network.';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return 'Relay: $host (Custom Free)';
  }

  @override
  String get mixtapeOfficialRelayStatus => 'Relay: api.emberaud.io (Official)';

  @override
  String get sleepTimer => 'Sleep Timer';

  @override
  String get sleepTimerTurnOff => 'Turn Off Timer';

  @override
  String get sleepTimerEndOfTrack => 'End of current track';

  @override
  String get sleepTimerEndOfEpisode => 'End of current episode';

  @override
  String get sleepTimerFadeOut => 'Fade out audio';

  @override
  String get sleepTimerFadeOutDesc =>
      'Gradually lowers volume over the final 30 seconds';

  @override
  String get sleepTimerCustom => 'Custom time';

  @override
  String get sleepTimerAdd5Min => '+5 min';

  @override
  String get sleepTimerAdd15Min => '+15 min';

  @override
  String get sleepTimerCancelled => 'Sleep timer turned off';

  @override
  String sleepTimerSetFor(String time) {
    return 'Sleep timer set for $time';
  }

  @override
  String sleepTimerActive(String time) {
    return 'Sleep Timer: $time';
  }

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get equalizer => 'Equalizer';

  @override
  String get equalizerEnable => 'Enable Equalizer';

  @override
  String get equalizerDescription =>
      'Adjust 10-band frequency response and tone controls';

  @override
  String get equalizerPresets => 'Presets';

  @override
  String get equalizerPreset => 'Preset';

  @override
  String get equalizerReset => 'Reset';

  @override
  String get equalizerSavePreset => 'Save Preset';

  @override
  String get equalizerPresetName => 'Preset Name';

  @override
  String get equalizerDeletePreset => 'Delete Preset';

  @override
  String get equalizerCustom => 'Custom';

  @override
  String get equalizerBassBoost => 'Bass Boost';

  @override
  String get equalizerTrebleBoost => 'Treble';

  @override
  String get equalizerPresetFlat => 'Flat';

  @override
  String get equalizerPresetAcoustic => 'Acoustic';

  @override
  String get equalizerPresetBassBooster => 'Bass Booster';

  @override
  String get equalizerPresetBassReducer => 'Bass Reducer';

  @override
  String get equalizerPresetClassical => 'Classical';

  @override
  String get equalizerPresetElectronic => 'Electronic';

  @override
  String get equalizerPresetHipHop => 'Hip-Hop';

  @override
  String get equalizerPresetPop => 'Pop';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetVocalBoost => 'Vocal Boost';

  @override
  String equalizerPresetSaved(String name) {
    return 'Preset \"$name\" saved';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return 'Preset \"$name\" deleted';
  }

  @override
  String get favorites => 'Favorites';

  @override
  String get favorite => 'Favorite';

  @override
  String get addToFavorites => 'Add to Favorites';

  @override
  String get removeFromFavorites => 'Remove from Favorites';

  @override
  String get addedToFavorites => 'Added to Favorites';

  @override
  String get removedFromFavorites => 'Removed from Favorites';

  @override
  String get favoritesDescription => 'Your favorite tracks';

  @override
  String get noFavoritesYet => 'No favorites yet';

  @override
  String get noFavoritesYetDesc =>
      'Tap the heart icon on any song to save it to your favorites';

  @override
  String get audioOutput => 'Audio Output';

  @override
  String get wirelessAudio => 'Wireless Audio';

  @override
  String get standardAudioOutput => 'Built-in / Wired Output';

  @override
  String get speaker => 'Speaker';

  @override
  String get headphones => 'Headphones';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get castAudio => 'Cast / Wireless Audio';

  @override
  String connectedTo(String device) {
    return 'Connected to $device';
  }

  @override
  String get airPlayOrBluetooth => 'AirPlay & Bluetooth';

  @override
  String get switchAudioDevice => 'Switch Audio Device';

  @override
  String get activeRoute => 'Active';

  @override
  String get offlineOnlyWhenNoWifi =>
      'Only Play Downloaded Content Off Wi-Fi / Airplane Mode';

  @override
  String get offlineOnlyWhenNoWifiDesc =>
      'Prevents streaming remote files when in Airplane Mode or disconnected from Wi-Fi.';

  @override
  String get trackNotDownloadedForOfflinePlayback =>
      'Track not downloaded for offline playback.';

  @override
  String get scrobbling => 'Scrobbling';

  @override
  String get enableLastFm => 'Enable Last.fm';

  @override
  String get enableListenBrainz => 'Enable ListenBrainz';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Last.fm Account';

  @override
  String get lastFmCredentialsNotice =>
      'Your credentials are only shared with Last.fm and are never shared with anyone else.';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'ListenBrainz Account';

  @override
  String get listenBrainzCredentialsNotice =>
      'Your token is only shared with ListenBrainz and is never shared with anyone else.';

  @override
  String get logInToScrobble => 'Log in to scrobble your music history';

  @override
  String get enterUserToken => 'Enter user token from ListenBrainz profile';

  @override
  String authenticatedAs(String username) {
    return 'Connected as $username';
  }

  @override
  String get notConnected => 'Not connected';

  @override
  String get connect => 'Connect';

  @override
  String get userToken => 'User Token';

  @override
  String get scrobblePodcasts => 'Scrobble Podcasts';

  @override
  String get scrobblePodcastsDesc =>
      'Submit playback history for podcast episodes';

  @override
  String get scrobbleWifiOnly => 'Only Scrobble on Wi-Fi';

  @override
  String get scrobbleWifiOnlyDesc =>
      'Queue scrobbles while on cellular and submit when connected to Wi-Fi';

  @override
  String get pendingScrobbles => 'Pending Scrobbles';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString pending scrobbles',
      one: '1 pending scrobble',
      zero: 'No pending scrobbles',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc =>
      'Offline scrobbles sync automatically when reconnected';

  @override
  String get flushScrobblesNow => 'Sync Now';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Synced $countString scrobbles',
      one: 'Synced 1 scrobble',
      zero: 'No pending scrobbles to sync',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => 'Export Diagnostic Report';

  @override
  String get exportDiagnosticReportSubtitle =>
      'Generate and share an anonymized report for troubleshooting';

  @override
  String get termsOfUseSubtitle =>
      'Apple Standard EULA (App Store distribution; source is AGPL-3.0)';

  @override
  String get viewOnline => 'View Online';

  @override
  String get offload => 'Offload';

  @override
  String trackOffloaded(String title) {
    return 'Offloaded \"$title\"';
  }

  @override
  String offloadedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Offloaded $count tracks',
      one: 'Offloaded 1 track',
    );
    return '$_temp0';
  }

  @override
  String offloadingTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Offloading $count tracks...',
      one: 'Offloading 1 track...',
    );
    return '$_temp0';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left ($duration left)',
      one: '1 left ($duration left)',
    );
    return '$_temp0';
  }

  @override
  String get libraryGroupAlbum => 'Album';

  @override
  String get offlineOnlyDuration => 'Keep Enabled For';

  @override
  String get offlineOnlyDurationUntilTurnedOff => 'Until turned off';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc =>
      'Remains active until you turn this setting off.';

  @override
  String get offlineOnlyDuration30Min => '30 minutes';

  @override
  String get offlineOnlyDuration1Hour => '1 hour';

  @override
  String get offlineOnlyDuration2Hours => '2 hours';

  @override
  String get offlineOnlyDuration4Hours => '4 hours';

  @override
  String get offlineOnlyDuration8Hours => '8 hours';

  @override
  String get offlineOnlyDuration12Hours => '12 hours';

  @override
  String get offlineOnlyDuration24Hours => '24 hours';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return 'Automatically turns off at $time.';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return 'Automatically turns off tomorrow at $time.';
  }

  @override
  String get downloadAllTracks => 'Download all tracks';

  @override
  String get mixtapeQueueDialogTitle => 'Mixtape Queue';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count upcoming tracks',
      one: '1 upcoming track',
    );
    return 'You currently have $_temp0 in your queue. Would you like to start a new queue or use your current queue for this Mixtape session?';
  }

  @override
  String get startNewQueue => 'Start New Queue';

  @override
  String get useCurrentQueue => 'Use Current Queue';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return 'Enter the 4-digit PIN shown on the host device to join $sessionName.';
  }

  @override
  String get confirmExternalHostTitle => 'Connect to Host?';

  @override
  String confirmExternalHostMessage(String host) {
    return 'This QR code points to $host. Only join Mixtape sessions hosted by people you trust.';
  }

  @override
  String get hideFromMixtapeSearch => 'Hide from Mixtape Search';

  @override
  String get unhideFromMixtapeSearch => 'Unhide from Mixtape Search';

  @override
  String get hiddenFromMixtapeSearch => 'Hidden from Mixtape search';

  @override
  String get unhiddenFromMixtapeSearch => 'Visible in Mixtape search';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      'Keep Ember open or start playing a track so guests on Wi-Fi can stay connected and search.';

  @override
  String get keepScreenOn => 'Keep Screen On';

  @override
  String get keepScreenOnWhileHostingSubtitle =>
      'Prevent the display from auto-locking during this Mixtape session';

  @override
  String get keepScreenOnDefaultSubtitle =>
      'Automatically keep the screen awake while hosting a Mixtape';

  @override
  String get mixtapeSectionGuestSearch => 'Guest Search & Content';

  @override
  String get mixtapeSectionHostingDefaults => 'Hosting Defaults';

  @override
  String get mixtapeSectionDefaultPermissions => 'Default Session Permissions';

  @override
  String get mixtapeSectionSessionLimits => 'Session Limits';

  @override
  String get mixtapeSectionNetworkRelay => 'Network & Relay';

  @override
  String get mixtapeHiddenItemsTitle => 'Hidden from Mixtape Search';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '$count hidden';
  }

  @override
  String get mixtapeHiddenItemsNone => 'None';

  @override
  String get mixtapeHiddenItemsEmpty =>
      'No tracks, albums, or artists are hidden from Mixtape guest search.';

  @override
  String get mixtapeUnhideAll => 'Unhide All';

  @override
  String get mixtapeUnhideAllConfirm =>
      'Make all hidden tracks, albums, and artists visible in guest Mixtape searches again?';

  @override
  String get mixtapeHideExplicit => 'Hide Explicit Tracks';

  @override
  String get mixtapeHideExplicitSubtitle =>
      'Exclude explicit tracks from guest Mixtape searches and requests';

  @override
  String get mixtapeDefaultHostNickname => 'Default Host Nickname';

  @override
  String get mixtapeDefaultHostingMode => 'Default Hosting Mode';

  @override
  String get mixtapeQueueStartBehavior => 'Queue Behavior on Start';

  @override
  String get mixtapeQueueBehaviorAsk => 'Ask every time';

  @override
  String get mixtapeQueueBehaviorStartNew => 'Always start new queue';

  @override
  String get mixtapeQueueBehaviorUseCurrent => 'Always use current queue';

  @override
  String get guestTrackRemoval => 'Guest Track Removal';

  @override
  String get allowGuestsToRemoveTracks =>
      'Allow guests to remove any track from the queue';

  @override
  String get lockGuestNicknamesByDefault => 'Lock Guest Nicknames by Default';

  @override
  String get lockGuestNicknamesByDefaultSubtitle =>
      'Keep assigned guest nicknames locked unless unlocked by host';

  @override
  String get mixtapeMaxGuests => 'Max Guests';

  @override
  String get mixtapeMaxQueueLength => 'Max Queue Length';

  @override
  String get mixtapeLocalServerPort => 'Local Wi-Fi Server Port';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535 (default 8080)';

  @override
  String get mixtapeInvalidPortRange => 'Enter a port between 1024 and 65535.';

  @override
  String get screenOrientation => 'Screen orientation';

  @override
  String get orientationSystem => 'Automatic';

  @override
  String get orientationSystemSubtitle => 'Follow device rotation.';

  @override
  String get orientationPortrait => 'Portrait';

  @override
  String get orientationPortraitSubtitle =>
      'Lock the app in vertical orientation.';

  @override
  String get orientationLandscape => 'Landscape';

  @override
  String get orientationLandscapeSubtitle =>
      'Lock the app in horizontal orientation.';

  @override
  String get showcaseAppearanceOrientationDesc =>
      'Choose whether the app rotates automatically or stays locked in portrait or landscape mode.';

  @override
  String get sourceCodeAndLicenseTitle => 'Source Code & License (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'Free software under GNU AGPL-3.0 · View source on GitHub';

  @override
  String get showcaseSourceCodeDesc =>
      'View Ember Audio\'s public source code repository and GNU AGPL-3.0 license.';

  @override
  String get aboutLicenseTitle => 'License & Source Code';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC.\nEmber Audio is free software licensed under the GNU Affero General Public License v3.0 or later (AGPL-3.0-or-later), with Section 7 exceptions for app store distribution and platform SDKs. You may convey and modify it under AGPL-3.0. This program comes with ABSOLUTELY NO WARRANTY.';

  @override
  String get aboutMediaEngineCreditsBody =>
      'Audio playback dynamically links FFmpeg (GNU LGPL-3.0+) and libmpv (GNU LGPL-2.1+) via media_kit_libs_audio. Open Source Licenses below contains the full AGPL-3.0, LGPL-3.0, LGPL-2.1, and third-party notices.';

  @override
  String get sourceCodeGithub => 'Source Code (GitHub)';

  @override
  String get licenseAgplLabel => 'License (AGPL-3.0)';

  @override
  String get downloadStorageLimit => 'Download Storage Limit';

  @override
  String get downloadStorageLimitDesc =>
      'Maximum storage for downloaded audio. At least 500 MB of device space is always kept free.';

  @override
  String get downloadStorageLimitUnlimited => 'Unlimited';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb GB';
  }

  @override
  String downloadStorageUsage(String used) {
    return 'Using $used';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return 'Using $used of $limit';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      'Cap how much local storage downloaded tracks and podcasts can use. At least 500 MB of device space is always kept free.';

  @override
  String get collapsePlayer => 'Collapse player';

  @override
  String get buffering => 'Buffering';

  @override
  String get playbackPosition => 'Playback position';

  @override
  String get clear => 'Clear';

  @override
  String get done => 'Done';

  @override
  String get edit => 'Edit';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get switchToVisualizer => 'Switch to visualizer';

  @override
  String get switchToArtwork => 'Switch to artwork';

  @override
  String get shuffleOn => 'Shuffle: On';

  @override
  String get shuffleOff => 'Shuffle: Off';

  @override
  String get repeatOff => 'Repeat: Off';

  @override
  String get repeatAll => 'Repeat: All';

  @override
  String get repeatOne => 'Repeat: One';

  @override
  String get playbackStatusPlaying => 'Playing';

  @override
  String get playbackStatusPaused => 'Paused';

  @override
  String get serverName => 'Server name';

  @override
  String fieldRequired(String field) {
    return '$field is required';
  }

  @override
  String get invalidPortRange => 'Enter a valid port (1–65535)';

  @override
  String get invalidServerUrlScheme =>
      'URL must start with http:// or https://';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get showFrontCover => 'Show front cover';

  @override
  String get showBackCover => 'Show back cover';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return 'Processing $current of $total files ($percent%)';
  }

  @override
  String get importProcessingLibraryFiles => 'Processing library files...';

  @override
  String get getStarted => 'Get Started';

  @override
  String get proPlansLoadFailed =>
      'Subscription plans could not be loaded from the store. Please try again.';

  @override
  String proRateWeekly(String price) {
    return 'week at $price';
  }

  @override
  String proRateMonthly(String price) {
    return 'month at $price';
  }

  @override
  String proRateAnnual(String price) {
    return 'year at $price';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return 'Payment will be charged to your App Store account at confirmation of purchase. Subscription automatically renews each $rate until you cancel anytime in App Store Account Settings at least 24 hours before the end of the current period. You can manage or cancel your subscription anytime in your Apple ID account settings. By tapping Continue, you agree to this auto-renewal, our Terms of Use (EULA), and Privacy Policy.';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return 'Payment will be charged to your Google Play account at confirmation of purchase. Subscription automatically renews each $rate until you cancel anytime in Google Play Subscriptions before the end of the current period. Ember Audio source code is licensed under GNU AGPL-3.0; your subscription unlocks the hosted Cloud Mixtape relay.';
  }

  @override
  String get loading => 'Loading';

  @override
  String get rssPreferSkipRewindControls =>
      'Prefer 10-second skip & rewind controls';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      'Show 10-second skip forward and rewind buttons instead of previous and next on the lock screen and media center';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      'Show 10-second rewind and skip forward controls instead of previous and next on the lock screen and media center when playing podcast episodes.';
}

/// The translations for English, as used in the United States (`en_US`).
class AppLocalizationsEnUs extends AppLocalizationsEn {
  AppLocalizationsEnUs() : super('en_US');

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => 'Library';

  @override
  String get tabMusic => 'Music';

  @override
  String get tabRssFeeds => 'RSS Feeds';

  @override
  String get navSearch => 'Search';

  @override
  String get navPlaylists => 'Playlists';

  @override
  String get navRemote => 'Remote';

  @override
  String get navSettings => 'Settings';

  @override
  String get nowPlaying => 'Now Playing';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get skipNext => 'Next';

  @override
  String get skipPrevious => 'Previous';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get repeat => 'Repeat';

  @override
  String get queue => 'Queue';

  @override
  String get emptyLibrary =>
      'No tracks yet. Import media or download from remote server.';

  @override
  String get importMedia => 'Import media';

  @override
  String get scanLibrary => 'Scan library';

  @override
  String get unknownArtist => 'Unknown artist';

  @override
  String get unknownAlbum => 'Unknown album';

  @override
  String get unknownTitle => 'Unknown title';

  @override
  String get artists => 'Artists';

  @override
  String get albums => 'Albums';

  @override
  String get songs => 'Songs';

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artists',
      one: '1 artist',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count albums',
      one: '1 album',
    );
    return '$_temp0';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String get createPlaylist => 'Create playlist';

  @override
  String get generateMoodPlaylist => 'Generate mood-based playlist';

  @override
  String get importRemotePlaylist => 'Import from server';

  @override
  String get selectServer => 'Select server';

  @override
  String get noRemotePlaylistsFound => 'No playlists found on this server.';

  @override
  String get noRemoteServersConfigured => 'No remote servers configured.';

  @override
  String get configureServerInRemote =>
      'Add a server in the Remote tab to import playlists.';

  @override
  String get importPlaylist => 'Import playlist';

  @override
  String get importingPlaylist => 'Importing playlist...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return 'Imported playlist \"$name\" ($_temp0)';
  }

  @override
  String get selectMood => 'Select mood';

  @override
  String get regeneratePlaylist => 'Regenerate playlist';

  @override
  String get renamePlaylist => 'Rename playlist';

  @override
  String get deletePlaylist => 'Delete playlist';

  @override
  String get playlistName => 'Playlist name';

  @override
  String get addToPlaylist => 'Add to playlist';

  @override
  String get removeFromPlaylist => 'Remove from Playlist';

  @override
  String get emptyPlaylist => 'This playlist is empty.';

  @override
  String get remoteServers => 'Remote servers';

  @override
  String get addServer => 'Add server';

  @override
  String get serverType => 'Server type';

  @override
  String get token => 'Token';

  @override
  String get editServer => 'Edit server';

  @override
  String get host => 'Host';

  @override
  String get port => 'Port';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get remoteRoot => 'Remote root';

  @override
  String get testConnection => 'Test connection';

  @override
  String get connectionSuccess => 'Connected successfully';

  @override
  String get connectionFailed => 'Connection failed';

  @override
  String get browse => 'Browse';

  @override
  String get download => 'Download';

  @override
  String get downloads => 'Downloads';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get retry => 'Retry';

  @override
  String get visualizer => 'Visualizer';

  @override
  String get visualizerBars => 'Bars';

  @override
  String get visualizerWaveform => 'Waveform';

  @override
  String get visualizerCircular => 'Circular';

  @override
  String get visualizerAlbumArtBars => 'Album Art Bars';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Language';

  @override
  String get appearance => 'Appearance';

  @override
  String get colorScheme => 'Color scheme';

  @override
  String get playback => 'Playback';

  @override
  String get streamingQuality => 'Streaming Quality';

  @override
  String get downloadQuality => 'Download Quality';

  @override
  String get audioQualityLow => 'Low (96 kbps)';

  @override
  String get audioQualityMedium => 'Medium (160 kbps)';

  @override
  String get audioQualityHigh => 'High (320 kbps)';

  @override
  String get audioQualityLossless => 'Lossless';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get confirmDelete => 'Are you sure you want to delete this?';

  @override
  String get noServers => 'No servers configured.';

  @override
  String get downloadQueued => 'Download queued';

  @override
  String get downloadComplete => 'Download complete';

  @override
  String get downloadFailed => 'Download failed';

  @override
  String get search => 'Search';

  @override
  String get tracks => 'Tracks';

  @override
  String get settings => 'Settings';

  @override
  String get resumePlayback => 'Resume Playback';

  @override
  String get crossfade => 'Crossfade';

  @override
  String get normalizeVolume => 'Normalize Volume';

  @override
  String get autoRegenerateMoodPlaylists => 'Auto-regenerate mood playlists';

  @override
  String get downloadOverWifiOnly => 'Download over Wi-Fi only';

  @override
  String get downloadOverWifiOnlyDesc =>
      'Restrict background downloads and automatic update checks to Wi-Fi';

  @override
  String get downloadNotifications => 'Download Notifications';

  @override
  String get downloadNotificationsDesc =>
      'Show download progress outside the app';

  @override
  String get downloadNotificationStyle => 'Download Progress Display';

  @override
  String get downloadNotificationStyleDesc =>
      'Choose how download progress is displayed outside the app';

  @override
  String get downloadNotificationStyleNotifications => 'Notifications';

  @override
  String get downloadNotificationStyleLiveActivities => 'Live Activities';

  @override
  String get maxConcurrentDownloads => 'Concurrent downloads limit';

  @override
  String get hideIncompatibleFiles => 'Hide Incompatible Files';

  @override
  String get hideIncompatibleFilesSubtitle =>
      'Filters out files in the remote browser that the app cannot play';

  @override
  String get incompatibleFile => 'Incompatible file';

  @override
  String get libraryAndPerformance => 'Library & Performance';

  @override
  String get regenerateArtworkThumbnails => 'Regenerate Artwork Thumbnails';

  @override
  String get regenerateThumbnailsSubtitle =>
      'Creates small (128x128), medium (512x512), and large (2048x2048) optimized thumbnails for all tracks';

  @override
  String get regeneratingThumbnails =>
      'Regenerating artwork thumbnails in background...';

  @override
  String regeneratedThumbnailsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Regenerated thumbnails for $count tracks',
      one: 'Regenerated thumbnails for 1 track',
    );
    return '$_temp0';
  }

  @override
  String downloadingTab(int count) {
    return 'Downloading ($count)';
  }

  @override
  String queuedTab(int count) {
    return 'Queued ($count)';
  }

  @override
  String completedTab(int count) {
    return 'Completed ($count)';
  }

  @override
  String get clearDownloadCache => 'Clear Download Cache';

  @override
  String get clearDownloadCacheSubtitle =>
      'Deletes all completed download records from the database';

  @override
  String get downloadCacheCleared => 'Download cache cleared';

  @override
  String queuedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Queued $count tracks',
      one: 'Queued 1 track',
    );
    return '$_temp0';
  }

  @override
  String get deleteTracks => 'Delete Tracks';

  @override
  String confirmDeleteTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Are you sure you want to permanently delete these $count tracks from disk?',
      one: 'Are you sure you want to permanently delete this track from disk?',
    );
    return '$_temp0';
  }

  @override
  String get editTags => 'Edit Tags';

  @override
  String get musicBrainzInfo => 'MusicBrainz Info';

  @override
  String get toggleFilter => 'Toggle Filter';

  @override
  String get searchSongHint => 'Search Song...';

  @override
  String get genres => 'Genres';

  @override
  String get noTracksMatchFilter => 'No tracks match your filter';

  @override
  String discNumber(int number) {
    return 'Disc $number';
  }

  @override
  String get options => 'Options';

  @override
  String get trackInfo => 'Track Info';

  @override
  String get musicBrainzEnterArtistAlbum =>
      'Please enter an Artist and Album name to auto-fill from MusicBrainz.';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return 'No release found on MusicBrainz for \"$artist - $album\".';
  }

  @override
  String get selectRelease => 'Select Release';

  @override
  String tracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return '$_temp0';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return 'No release tracks found on MusicBrainz for \"$artist - $album\".';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Auto-filled metadata from MusicBrainz ($count tracks matched)',
      one: 'Auto-filled metadata from MusicBrainz (1 track matched)',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzConnectionError =>
      'Unable to connect to MusicBrainz. Please check your internet connection.';

  @override
  String musicBrainzFetchFailed(String error) {
    return 'Failed to fetch MusicBrainz data: $error';
  }

  @override
  String get editTrackTags => 'Edit Track Tags';

  @override
  String editTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Edit Tags ($count Tracks)',
      one: 'Edit Tags (1 Track)',
    );
    return '$_temp0';
  }

  @override
  String get autoFill => 'Auto-Fill';

  @override
  String get title => 'Title';

  @override
  String get titleCannotBeEditedMulti =>
      'Title cannot be edited for multiple tracks';

  @override
  String get artist => 'Artist';

  @override
  String get album => 'Album';

  @override
  String get trackNumberLabel => 'Track #';

  @override
  String get notApplicableMultiSelect => 'N/A for multi-select';

  @override
  String get discNumberLabel => 'Disc #';

  @override
  String get genre => 'Genre';

  @override
  String get explicitContent => 'Explicit Content';

  @override
  String updatedTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Updated tags for $count tracks',
      one: 'Updated tags for 1 track',
    );
    return '$_temp0';
  }

  @override
  String get addToQueue => 'Add to Queue';

  @override
  String get failedToRecognizeFileFormat => 'Failed to recognize file format';

  @override
  String addedToQueue(String title) {
    return 'Added \"$title\" to queue';
  }

  @override
  String get hide => 'Hide';

  @override
  String trackHidden(String title) {
    return 'Hidden \"$title\"';
  }

  @override
  String get reorder => 'Reorder';

  @override
  String get goToAlbum => 'Go to Album';

  @override
  String get goToArtist => 'Go to Artist';

  @override
  String get saveToLibrary => 'Save to Library';

  @override
  String get close => 'Close';

  @override
  String countryLabel(String country) {
    return 'Country: $country';
  }

  @override
  String get noMusicBrainzData => 'No MusicBrainz data found.';

  @override
  String get artistInfo => 'Artist Info';

  @override
  String get albumInfo => 'Album Info';

  @override
  String lengthLabel(String length) {
    return 'Length: $length';
  }

  @override
  String releasedLabel(String date) {
    return 'Released: $date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enqueued $count files for download',
      one: 'Enqueued 1 file for download',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => 'Disconnect';

  @override
  String get confirmDisconnectServer =>
      'Are you sure you want to disconnect from this remote server?';

  @override
  String get filePickerTimeout =>
      'File picker timed out or could not access files. Please ensure files are stored locally on your device.';

  @override
  String get filePickerInaccessible =>
      'Selected files could not be accessed. Please ensure the files are stored locally on your device.';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped inaccessible files',
      one: '1 inaccessible file',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importing $count files ($_temp0 skipped)',
      one: 'Importing 1 file ($skipped inaccessible file skipped)',
    );
    return '$_temp1';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importing $count files...',
      one: 'Importing 1 file...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return 'File picker error: $error';
  }

  @override
  String get importingMusic => 'Importing Music';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get deselectAll => 'Deselect All';

  @override
  String get selectAll => 'Select All';

  @override
  String get trash => 'Trash';

  @override
  String get queueIsEmpty => 'Queue is empty';

  @override
  String get playNext => 'Play Next';

  @override
  String playingNextTrack(String title) {
    return 'Playing next: $title';
  }

  @override
  String get uploadImage => 'Upload Image';

  @override
  String get removeImage => 'Remove Image';

  @override
  String get playlistImageUploaded => 'Playlist image uploaded successfully';

  @override
  String failedToUploadImage(String error) {
    return 'Failed to upload image: $error';
  }

  @override
  String get playlistImageRemoved => 'Playlist image removed';

  @override
  String failedToRemoveImage(String error) {
    return 'Failed to remove image: $error';
  }

  @override
  String get coverImage => 'Cover Image';

  @override
  String get remove => 'Remove';

  @override
  String get containerBgImage => 'Container Background Image';

  @override
  String get reorderPlaylist => 'Reorder Playlist';

  @override
  String get noTracksInPlaylist => 'No tracks in playlist';

  @override
  String addedTracksToPlaylist(int count, String name) {
    return 'Added $count tracks to $name';
  }

  @override
  String get noActiveDownloads => 'No active downloads';

  @override
  String get noQueuedDownloads => 'No queued downloads';

  @override
  String get waitingInQueue => 'Waiting in queue...';

  @override
  String get noCompletedDownloads => 'No completed downloads';

  @override
  String get completedTapToPlay => 'Completed · Tap to play';

  @override
  String playingFile(String fileName) {
    return 'Playing $fileName';
  }

  @override
  String get songFileNotFound => 'Song file not found in library';

  @override
  String get importingMedia => 'Importing media...';

  @override
  String get importFiles => 'Import Files';

  @override
  String queuedTracks(int count) {
    return 'Queued $count tracks';
  }

  @override
  String trashedTracks(int count) {
    return 'Trashed $count tracks';
  }

  @override
  String deletedTracksFromDisk(int count) {
    return 'Deleted $count tracks from disk';
  }

  @override
  String get searchArtistHint => 'Search Artist...';

  @override
  String get noArtistsMatchFilter => 'No artists match your filter';

  @override
  String get noAlbumsMatchFilter => 'No albums match your filter';

  @override
  String get editArtistInfo => 'Edit Artist Info';

  @override
  String get biography => 'Biography';

  @override
  String get profilePicture => 'Profile Picture';

  @override
  String get change => 'Change';

  @override
  String get setCover => 'Set Cover';

  @override
  String get setBackground => 'Set Background';

  @override
  String get suggestedBandcampSquare =>
      'Suggested Bandcamp Photos (Square first)';

  @override
  String get suggestedBandcampRect =>
      'Suggested Bandcamp Photos (Rectangular first)';

  @override
  String get suggestedPhotos => 'Suggested Photos';

  @override
  String artistImageUploaded(String artist) {
    return 'Artist image uploaded successfully for $artist';
  }

  @override
  String artistImageRemoved(String artist) {
    return 'Artist image removed for $artist';
  }

  @override
  String get queueArtist => 'Queue Artist';

  @override
  String get uploadArtistImage => 'Upload Artist Image';

  @override
  String get removeArtistImage => 'Remove Artist Image';

  @override
  String get changeLinkedWebsite => 'Change Linked Website';

  @override
  String get linkArtistWebsite => 'Link Artist Website';

  @override
  String get refreshArtistInfo => 'Refresh Artist Info';

  @override
  String get select => 'Select';

  @override
  String get trashTracks => 'Trash Tracks';

  @override
  String linkArtistTitle(String artist) {
    return 'Link $artist';
  }

  @override
  String get linkArtistPrompt =>
      'Enter a MusicBrainz URL/MBID or Bandcamp URL to link with this artist:';

  @override
  String get urlOrMbidLabel => 'URL or MBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... or MBID or Bandcamp URL';

  @override
  String get linkingArtistInfo => 'Linking and scraping artist info...';

  @override
  String errorLinkingArtist(String error) {
    return 'Error linking artist: $error';
  }

  @override
  String get successfullyLinkedArtist => 'Successfully linked artist';

  @override
  String get link => 'Link';

  @override
  String get refreshingArtistInfo => 'Refreshing artist info...';

  @override
  String errorRefreshingArtist(String error) {
    return 'Error refreshing artist: $error';
  }

  @override
  String get successfullyRefreshedArtist =>
      'Successfully refreshed artist info';

  @override
  String get importCompleted => 'Import completed successfully';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · Downloading';
  }

  @override
  String get newestAdded => 'Newest Added';

  @override
  String get oldestAdded => 'Oldest Added';

  @override
  String get sortPlaylist => 'Sort Playlist';

  @override
  String votes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Votes',
      one: 'Vote',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzReturnedMultipleGenres =>
      'MusicBrainz returned multiple genres. Select a primary genre for the track tags:';

  @override
  String get apply => 'Apply';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Artworks',
      one: '1 Artwork',
    );
    return '$_temp0';
  }

  @override
  String get allTags => 'All Tags';

  @override
  String get addTag => 'Add Tag';

  @override
  String get tagName => 'Tag Name';

  @override
  String get tagHint => 'e.g. COMMENT';

  @override
  String get value => 'Value';

  @override
  String get savedLocally => 'Saved on device';

  @override
  String get remoteLocation => 'Stored on remote server';

  @override
  String get addToLibrary => 'Add to library';

  @override
  String get addedToLibrary => 'Added to library';

  @override
  String get queued => 'Queued';

  @override
  String get noDownloads => 'No downloads';

  @override
  String get currentDirectory => 'Current directory';

  @override
  String get crashReporting => 'Crash Reporting';

  @override
  String get crashReportingSubtitle =>
      'Send anonymous crash reports to help identify and fix app issues. No user identity is recorded.';

  @override
  String get crashReportingDialogMessage =>
      'Help us improve Ember Audio by sharing anonymous crash reports when something goes wrong. No user identity or personal data is logged. You can change this preference anytime in Settings.';

  @override
  String get decline => 'Decline';

  @override
  String get accept => 'Accept';

  @override
  String get cropPositionProfilePicture => 'Position Profile Picture';

  @override
  String get cropPositionImage => 'Position Image';

  @override
  String get cropPositionContainerBackground => 'Position Container Background';

  @override
  String get customTag => 'Custom tag';

  @override
  String get removeTag => 'Remove tag';

  @override
  String get playlistDescription => 'Description';

  @override
  String get statusRunning => 'Running';

  @override
  String get statusQueued => 'Queued';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => 'Color mode';

  @override
  String get layoutMode => 'Layout mode';

  @override
  String get layoutList => 'List layout';

  @override
  String get layoutTile => 'Tile layout';

  @override
  String get density => 'Density';

  @override
  String get densitySpacious => 'Spacious';

  @override
  String get densitySpaciousSubtitle =>
      'Plenty of room between Inputs, Icons and Text. Good for large displays.';

  @override
  String get densityNormal => 'Normal';

  @override
  String get densityNormalSubtitle =>
      'Inputs, Icons and Text and enough room to be discernible. Good for medium displays.';

  @override
  String get densityCompact => 'Compact';

  @override
  String get densityCompactSubtitle =>
      'Very little amount of space between Inputs, Icons and Text. Artist, Album, and Track art will not be displayed in lists. Good for small displays.';

  @override
  String get privacyAndDiagnostics => 'Privacy & Diagnostics';

  @override
  String get welcomeBack => 'Welcome back.';

  @override
  String get splashWarmingUp => 'Please wait while the app warms up...';

  @override
  String get highQualityAudio => 'High Quality Audio';

  @override
  String get errorUnexpected => 'Unexpected error';

  @override
  String get errorDatabase => 'Database error';

  @override
  String get errorFile => 'File error';

  @override
  String get errorNetwork => 'Network error';

  @override
  String get errorRemote => 'Remote error';

  @override
  String get errorPlayback => 'Playback error';

  @override
  String get errorValidation => 'Validation error';

  @override
  String get errorNotFound => 'Not found';

  @override
  String get sort => 'Sort';

  @override
  String get privacyPolicyTitle => 'Privacy Policy & Data Rights';

  @override
  String get privacyPolicySubtitle =>
      'View GDPR, CCPA disclosures & offline data rights';

  @override
  String get privacyPolicyOfflineTitle => 'Your Privacy & Offline-First Design';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audio is designed as an offline-first music player. Your media library, play counts, playlists, and settings are stored locally on your device in an encrypted SQLite database.';

  @override
  String get privacyPolicyGdprTitle => 'GDPR & CCPA Compliance';

  @override
  String get privacyPolicyGdprBody =>
      '• Data Ownership: We do not sell, rent, or monetize any user data.\n• Telemetry & Crash Logs: Diagnostic crash reporting via Firebase Crashlytics is strictly opt-in/opt-out. You can toggle this setting anytime under Settings > Privacy & Diagnostics.\n• Right to Erasure: Clearing local app data immediately deletes stored media files and cached data from your device, while \"Clear Download Cache\" in Settings removes downloaded file records from the database.';

  @override
  String get privacyPolicySafeHarborTitle =>
      'Copyright Safe Harbor & Remote Sync Terms';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audio is a client media player utility. Remote connection features (SFTP, Subsonic, Plex) are designed exclusively for streaming and managing your private home servers (NAS) and legally acquired media libraries. Ember Audio does not host, index, or distribute copyrighted content, and users are solely responsible for ensuring lawful access rights to connected remote files.';

  @override
  String get privacyPolicyThirdPartyTitle => 'Third-Party Services & Metadata';

  @override
  String get privacyPolicyThirdPartyBody =>
      'Artist and album metadata lookups are processed through authorized public REST APIs (MusicBrainz & Cover Art Archive). MetaBrainz Foundation trademarks and open metadata are credited under CC0 / Creative Commons licenses.';

  @override
  String get aboutAndLegalTitle => 'About Ember & Trademarks';

  @override
  String get aboutAndLegalSubtitle =>
      'Data credits, trademark notices & open source licenses';

  @override
  String get aboutMetadataCreditsTitle => 'Music Metadata & Data Credits';

  @override
  String get aboutMetadataCreditsBody =>
      'Artist, album, and track metadata provided by MusicBrainz / MetaBrainz Foundation under Creative Commons CC0 licenses.';

  @override
  String get aboutTrademarkNoticesTitle => 'Trademark Notices';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlay is a trademark of Apple Inc., registered in the U.S. and other countries.\n• Android Auto is a trademark of Google LLC.\n• MusicBrainz and MetaBrainz are registered trademarks of MetaBrainz Foundation Inc.\n• FFmpeg is a trademark of Fabrice Bellard, originator of the FFmpeg project.';

  @override
  String get openSourceLicenses => 'Open Source Licenses';

  @override
  String get remoteServerNotice =>
      'Notice: Remote connections (SFTP, Subsonic, Plex) are intended exclusively for streaming from your personal home servers (NAS) and authorized media libraries.';

  @override
  String get importTracksPromptTitle => 'Import Tracks to Library?';

  @override
  String get importTracksPromptBody =>
      'Do you wish to import all found tracks from this remote server into your library?';

  @override
  String get importTracksButton => 'Import Tracks';

  @override
  String get importTracksNotNow => 'Not Now';

  @override
  String get importFoundTracks => 'Import Found Tracks';

  @override
  String tracksImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Successfully imported $count tracks',
      one: 'Successfully imported 1 track',
    );
    return '$_temp0';
  }

  @override
  String get remoteImports => 'Imports';

  @override
  String get noImports => 'No imports yet';

  @override
  String get clearImportHistory => 'Clear completed imports';

  @override
  String importProgress(int processed, int total) {
    return '$processed of $total tracks imported';
  }

  @override
  String get importingServer => 'Indexing server...';

  @override
  String importErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errors',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String get viewImportProgress => 'View Progress';

  @override
  String importStarted(String serverName) {
    return 'Import started for $serverName';
  }

  @override
  String get resumeImport => 'Resume Import';

  @override
  String get importCancelled => 'Import cancelled';

  @override
  String get skippingExistingTracks => 'Skipping already imported tracks...';

  @override
  String get unsubscribePodcast => 'Unsubscribe Podcast';

  @override
  String confirmUnsubscribePodcast(String title) {
    return 'Are you sure you want to unsubscribe from \"$title\"?';
  }

  @override
  String get unsubscribe => 'Unsubscribe';

  @override
  String get deleteDownload => 'Delete Download';

  @override
  String get markAsPlayed => 'Mark as Played';

  @override
  String get unhide => 'Unhide';

  @override
  String get unsubscribeRssFeed => 'Unsubscribe RSS Feed';

  @override
  String get sortEpisodes => 'Sort episodes';

  @override
  String get sortNewestFirst => 'Newest First';

  @override
  String get sortOldestFirst => 'Oldest First';

  @override
  String get noEpisodesInFeed => 'No episodes found in this RSS feed.';

  @override
  String get addRssPodcastFeed => 'Add RSS Podcast Feed';

  @override
  String get enterRssFeedUrlDescription =>
      'Enter an RSS feed URL to subscribe to a podcast channel:';

  @override
  String get feedUrl => 'Feed URL';

  @override
  String get orPickPopularFeed => 'Or pick a popular feed:';

  @override
  String get subscribe => 'Subscribe';

  @override
  String get playLatestEpisode => 'Play Latest Episode';

  @override
  String get addRssFeed => 'Add RSS Feed';

  @override
  String get noRssFeedsSubscribed => 'No RSS Feeds Subscribed';

  @override
  String get subscribeRssFeedsDescription =>
      'Subscribe to podcast RSS feeds to stream episodes directly in Ember Audio.';

  @override
  String get subscribedPodcasts => 'Subscribed Podcasts';

  @override
  String subscribedPodcastsCount(int count) {
    return 'Subscribed Podcasts ($count)';
  }

  @override
  String get refreshAllFeeds => 'Refresh All Feeds';

  @override
  String get podcast => 'Podcast';

  @override
  String episodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes',
      one: '1 episode',
    );
    return '$_temp0';
  }

  @override
  String get episodes => 'Episodes';

  @override
  String get rssCheckNewEpisodes => 'Check for new episodes in background';

  @override
  String get rssCheckNewEpisodesDesc =>
      'Periodically check subscribed feeds for new episodes in the background';

  @override
  String get rssCheckFrequency => 'Check Frequency';

  @override
  String get rssCheckFrequencyDesc =>
      'How often to check for new episodes in the background';

  @override
  String get rssInterval15Min => '15 min';

  @override
  String get rssInterval30Min => '30 min';

  @override
  String get rssInterval1Hour => '1 hour';

  @override
  String get rssInterval4Hours => '4 hours';

  @override
  String get rssInterval6Hours => '6 hours';

  @override
  String get rssInterval12Hours => '12 hours';

  @override
  String get rssIntervalOncePerDay => 'Once per day';

  @override
  String get rssShowNotification => 'Show notification for new episodes';

  @override
  String get rssShowNotificationDesc =>
      'Notify when a new episode is published on a subscribed feed';

  @override
  String get rssAutoDownload => 'Automatically download new episodes';

  @override
  String get rssAutoDownloadDesc =>
      'Download audio files for new episodes when found on subscribed feeds';

  @override
  String get deleteCompletedPodcastDownloads =>
      'Delete completed podcast episodes';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      'Remove local audio files from device when played; episodes remain in your feed for streaming.';

  @override
  String get lyrics => 'Lyrics';

  @override
  String get lyricsSynced => 'Synced';

  @override
  String get lyricsUnsynced => 'Unsynced';

  @override
  String get noLyricsFound => 'No lyrics found';

  @override
  String get selectLrcFile => 'Select .lrc File';

  @override
  String get backToPlayer => 'Back to player';

  @override
  String get setLyricsManually => 'Set lyrics (manually)';

  @override
  String get setLyricsFile => 'Set lyrics file (Unsynced/Synced *.lrc)';

  @override
  String get lyricsFileLoadedSuccess => 'Lyrics file loaded successfully';

  @override
  String failedToLoadLyrics(String error) {
    return 'Failed to load lyrics: $error';
  }

  @override
  String get assignLyricsToTrack => 'Assign Lyrics to Track';

  @override
  String get searchTracksHint => 'Search tracks...';

  @override
  String lyricsAssignedToTrack(String title) {
    return 'Lyrics assigned to \"$title\"';
  }

  @override
  String failedToAssignLyrics(String error) {
    return 'Failed to assign lyrics: $error';
  }

  @override
  String failedToLoadTracks(String error) {
    return 'Failed to load tracks: $error';
  }

  @override
  String get unexpectedErrorOccurred => 'An unexpected error occurred';

  @override
  String get lyricsSavedSuccess => 'Lyrics saved successfully';

  @override
  String failedToSaveLyrics(String error) {
    return 'Failed to save lyrics: $error';
  }

  @override
  String editLyricsTitle(String title) {
    return 'Edit Lyrics - $title';
  }

  @override
  String get addLyricLine => 'Add Lyric Line';

  @override
  String get saveLyrics => 'Save Lyrics';

  @override
  String get setCurrentScrubberTime => 'Set current scrubber time';

  @override
  String get lyricLineTextHint => 'Lyric line text...';

  @override
  String get deleteLine => 'Delete line';

  @override
  String get notAvailableOffline => 'Not available offline';

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return '$_temp0';
  }

  @override
  String get selectTrackToAssignLyrics =>
      'Select a track to assign these lyrics';

  @override
  String get justNow => 'Just Now';

  @override
  String minutesAgo(int count) {
    return '${count}m ago';
  }

  @override
  String hoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String get yesterday => 'Yesterday';

  @override
  String get offloadUnusedDownloads => 'Offload Unused Downloads';

  @override
  String get offloadUnusedDownloadsSubtitle =>
      'Automatically offload downloaded tracks and podcasts if they haven\'t been listened to in a while';

  @override
  String get libraryGrouping => 'Library Grouping';

  @override
  String get libraryGroupingSubtitle =>
      'Group artists in the library by track artist or album artist';

  @override
  String get libraryGroupArtist => 'Artist';

  @override
  String get libraryGroupAlbumArtist => 'Album Artist';

  @override
  String get offloadNever => 'Never';

  @override
  String get offload1Week => '1 Week';

  @override
  String get offload1Month => '1 Month';

  @override
  String get offload6Months => '6 Months';

  @override
  String get offload1Year => '1+ Years';

  @override
  String get viewTrash => 'View Trash';

  @override
  String get viewTrashSubtitle => 'View and manage tracks marked for deletion';

  @override
  String get restore => 'Restore';

  @override
  String get restoreTracks => 'Restore Tracks';

  @override
  String restoredTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return 'Restored $_temp0';
  }

  @override
  String get deletePermanently => 'Delete Permanently';

  @override
  String get trashEmpty => 'Trash is Empty';

  @override
  String get trashEmptySubtitle =>
      'Tracks marked for trash will appear here for 7 days before permanent deletion';

  @override
  String trashDaysRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days remaining',
      one: '1 day remaining',
    );
    return '$_temp0';
  }

  @override
  String trashHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours remaining',
      one: '1 hour remaining',
    );
    return '$_temp0';
  }

  @override
  String trashMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes remaining',
      one: '1 minute remaining',
    );
    return '$_temp0';
  }

  @override
  String get trashDeletingSoon => 'Deleting soon';

  @override
  String get showcaseSkip => 'Skip';

  @override
  String get showcaseNext => 'Next';

  @override
  String get showcaseLibraryTabsDesc =>
      'Switch between your music library and subscribed podcast RSS feeds.';

  @override
  String get showcaseFilterDesc => 'Filter and search artists in your library.';

  @override
  String get showcaseLibraryMixtapeDesc =>
      'Start or join a collaborative Mixtape listening session to sync playback with friends.';

  @override
  String get showcaseImportMediaDesc =>
      'Scan device folders or remote servers to add audio tracks.';

  @override
  String get showcaseSearchDesc =>
      'Search tracks, albums, and artists across your entire music collection.';

  @override
  String get showcaseArtistHeaderDesc =>
      'Play all artist songs, shuffle discography, or edit artist details.';

  @override
  String get showcaseArtistAlbumsFilterDesc =>
      'Quickly filter the artist albums list.';

  @override
  String get showcaseAlbumHeaderDesc =>
      'Play all album tracks, shuffle, or edit album metadata tags.';

  @override
  String get showcaseAlbumTracksFilterDesc =>
      'Quickly filter tracks within this album.';

  @override
  String get showcaseTrashDesc =>
      'Select trashed tracks to restore them back to your library or delete permanently.';

  @override
  String get showcasePlaylistsAddDesc =>
      'Create standard playlists, generate smart mood playlists, or import remote server playlists.';

  @override
  String get showcasePlaylistHeaderDesc =>
      'Play, shuffle, edit playlist details, or reorder and sort tracks.';

  @override
  String get showcasePlaylistFilterDesc =>
      'Search and reorder tracks within this playlist.';

  @override
  String get showcaseNowPlayingScrubberDesc =>
      'Seek playback position and view track duration progress.';

  @override
  String get showcaseNowPlayingControlsDesc =>
      'Play, pause, skip tracks, and toggle shuffle or repeat modes.';

  @override
  String get showcaseNowPlayingQueueDesc =>
      'Open the play queue to view, rearrange, and manage upcoming tracks.';

  @override
  String get showcaseNowPlayingLyricsDesc =>
      'Toggle synchronized lyrics view for songs or view podcast episode notes.';

  @override
  String get showcaseNowPlayingSleepTimerDesc =>
      'Set a sleep timer to pause playback after a duration or at the end of track.';

  @override
  String get showcaseLrcTrackPickerDesc =>
      'Search for a library track to link this LRC lyrics file to.';

  @override
  String get showcaseLyricsSaveDesc =>
      'Save synchronized LRC timestamps to audio tags or file.';

  @override
  String get showcaseLyricsWaveformDesc =>
      'Scrub through audio waveform to fine-tune timestamp accuracy.';

  @override
  String get showcaseLyricsLinesDesc =>
      'Tap lines to synchronize lyrics with audio playback in real-time.';

  @override
  String get showcaseRemoteAddServerDesc =>
      'Add new SFTP, Subsonic, or Plex remote streaming servers.';

  @override
  String get showcaseRemoteServersDesc =>
      'Browse remote music libraries, stream audio, or download tracks offline.';

  @override
  String get showcaseRemoteServerTypeDesc =>
      'Select your server protocol: SFTP for direct SSH file access, Subsonic, or Plex.';

  @override
  String get showcaseRemoteBrowsePathDesc =>
      'Current remote directory path and server name.';

  @override
  String get showcaseRemoteBrowseActionsDesc =>
      'Import remote audio files to library or view active downloads.';

  @override
  String get showcaseRemoteDownloadsDesc =>
      'Monitor active, queued, failed, and completed remote music downloads.';

  @override
  String get showcaseRemoteImportsDesc =>
      'Track background library sync, metadata extraction, and remote track indexing progress.';

  @override
  String get showcaseRssFeedHeaderDesc =>
      'View podcast details, play the latest episode, or update feed metadata.';

  @override
  String get showcaseRssFeedSearchDesc =>
      'Search through episode titles and sort by release date.';

  @override
  String get showcaseAppearanceThemeDesc =>
      'Choose between dynamic System theme, Light mode, or Dark mode.';

  @override
  String get showcaseAppearanceLayoutDesc =>
      'Switch between compact vertical List layout and rich Media Tile grid layout.';

  @override
  String get showcaseColorSchemeDesc =>
      'Pick an accent palette to theme all buttons, sliders, and highlights across Ember Audio.';

  @override
  String get showcaseVisualizerStyleDesc =>
      'Select dynamic audio visualizer render styles: Bars, Waveform, Circular spectrum, or Album Art Bars.';

  @override
  String get showcasePlaybackQualityDesc =>
      'Set default audio bitrate and streaming format for remote playback.';

  @override
  String get showcasePlaybackBehaviorDesc =>
      'Enable seamless playback position restore and crossfade transitions between tracks.';

  @override
  String get showcaseDownloadsQualityDesc =>
      'Select offline audio format and bitrate quality for offline storage.';

  @override
  String get showcaseDownloadsConcurrencyDesc =>
      'Limit parallel background download tasks to balance bandwidth and battery usage.';

  @override
  String get showcaseRssAutoCheckDesc =>
      'Automatically scan subscribed podcast feeds for new episodes in the background.';

  @override
  String get showcaseRssAutoDownloadDesc =>
      'Automatically download new episodes to local storage when published.';

  @override
  String get showcaseOffloadDownloadsDesc =>
      'Automatically remove downloaded media after a period of inactivity to free local disk space.';

  @override
  String get showcaseTrashBinDesc =>
      'Manage soft-deleted songs, restore tracks, or empty the trash bin permanently.';

  @override
  String get showcaseCrashReportingDesc =>
      'Toggle anonymous diagnostic error telemetry and crash reporting.';

  @override
  String get showcaseMixtapeHostDesc =>
      'Host a collaborative listening session to broadcast music and synchronize playback with friends.';

  @override
  String get showcaseMixtapeJoinDesc =>
      'Join an active Mixtape session via a 6-digit PIN code or QR code to listen together in real-time.';

  @override
  String get showcaseEqualizerEnableDesc =>
      'Enable or disable custom audio equalization and DSP sound processing.';

  @override
  String get showcaseEqualizerPresetsDesc =>
      'Select from tuned sound presets like Bass Boost, Vocal, or Rock, or save your own custom preset.';

  @override
  String get showcaseEqualizerBandsDesc =>
      'Fine-tune individual frequency sliders to shape the sound output to your preference.';

  @override
  String get showcaseScrobblingLastFmDesc =>
      'Connect your Last.fm account to automatically log tracks you listen to and sync listening history.';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      'Enter your ListenBrainz user token to submit open listening data and discover music insights.';

  @override
  String get resetFeatureTours => 'Reset Feature Tours';

  @override
  String get resetFeatureToursSubtitle =>
      'Re-enable in-app feature onboarding tours across all pages';

  @override
  String get featureToursResetSuccess =>
      'Feature tours reset. They will show again on each page.';

  @override
  String get pauseEpisode => 'Pause Episode';

  @override
  String noEpisodesMatching(String query) {
    return 'No episodes matching \"$query\"';
  }

  @override
  String podcastEpisodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes',
      one: '1 episode',
    );
    return '$_temp0';
  }

  @override
  String get pullDownToRefreshFeed => 'Pull down to refresh the feed';

  @override
  String get episodeDescription => 'Episode description';

  @override
  String get noDescriptionAvailable =>
      'No description available for this episode.';

  @override
  String get enableNotifications => 'Enable Notifications';

  @override
  String get disableNotifications => 'Disable Notifications';

  @override
  String get enableAutoDownload => 'Enable Auto-download';

  @override
  String get disableAutoDownload => 'Disable Auto-download';

  @override
  String get viewDescription => 'View Description';

  @override
  String get viewDownloaded => 'View Downloaded';

  @override
  String get viewAll => 'View All';

  @override
  String get downloaded => 'Downloaded';

  @override
  String get noDownloadedEpisodes => 'No downloaded episodes';

  @override
  String get proUnlockedTitle =>
      '🔥 Welcome to Ember Pro! Cloud Mixtapes unlocked.';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated =>
      'All premium features are now unlocked. Jam with friends over cloud relay!';

  @override
  String get proPaywallHeadline => 'Host Cloud Mixtapes\nFrom Anywhere';

  @override
  String get proPaywallSubheadline =>
      'Jam with friends across different Wi-Fi and cellular networks with zero configuration.';

  @override
  String get proFeatureCrossNetworkRelayTitle => 'Cross-Network Relay';

  @override
  String get proFeatureCrossNetworkRelayDesc =>
      'Guests join instantly with a 6-letter room code from any network.';

  @override
  String get proFeatureSyncPlaybackTitle => 'Sub-50ms Synchronized Playback';

  @override
  String get proFeatureSyncPlaybackDesc =>
      'Powered by Cloudflare Durable Objects for zero lag queueing & voting.';

  @override
  String get proFeatureArtworkStreamingTitle => 'Live Album Artwork Streaming';

  @override
  String get proFeatureArtworkStreamingDesc =>
      'Automatically encodes and serves high-res album thumbnails to guests.';

  @override
  String get proFeatureUnlimitedFriendsTitle => 'Unlimited Friends';

  @override
  String get proFeatureUnlimitedFriendsDesc =>
      'Only the host needs Pro — all your friends join for free.';

  @override
  String get proPlanAnnual => 'Annual';

  @override
  String get proPlanAnnualBadge => 'BEST VALUE • SAVE 68%';

  @override
  String get proPlanMonthly => 'Monthly';

  @override
  String get proPlanMonthlyBadge => 'SAVE 30%';

  @override
  String get proPlanWeekly => 'Weekly';

  @override
  String get proPlanWeeklySubtitle => 'Flexible, cancel anytime';

  @override
  String get proConnectingToStore =>
      'Connecting to store... (Configure StoreKit IAP in App Store Connect)';

  @override
  String get proContinueButton => 'Continue with Ember Pro';

  @override
  String get restorePurchases => 'Restore Purchases';

  @override
  String get notNow => 'Not Now';

  @override
  String get proSubscriptionDisclaimer =>
      'Subscription auto-renews. Cancel anytime in Apple App Store or Google Play Settings.';

  @override
  String get termsOfUseEula => 'Terms of Use (EULA)';

  @override
  String get cloudRelayServer => 'Cloud Relay Server';

  @override
  String get cloudRelayServerNotice =>
      'The official relay (api.emberaud.io) requires an Ember Pro subscription. If you cloned the repo and deployed your own server on Cloudflare or a VPS, enter your server domain here to host for free at your own expense.';

  @override
  String get customServerDomain => 'Custom Server Domain';

  @override
  String get customServerDomainHint => 'e.g. mixtape.yourdomain.com';

  @override
  String get resetToDefault => 'Reset to Default';

  @override
  String get mixtapeSessions => 'Mixtape Sessions';

  @override
  String get collaborativeListening => 'Collaborative Listening';

  @override
  String get collaborativeListeningSubtitle =>
      'Jam together over cloud or local Wi-Fi with zero accounts required.';

  @override
  String get startMixtape => 'Start a Mixtape';

  @override
  String get startMixtapeSubtitle =>
      'Host music playback and let friends queue & vote on tracks';

  @override
  String get hostDisplayName => 'Host Display Name';

  @override
  String get hostDisplayNameHint => 'e.g. Alex';

  @override
  String get cloud => 'Cloud';

  @override
  String get selfHostedBadge => 'SELF-HOSTED';

  @override
  String get localWiFi => 'Local Wi-Fi';

  @override
  String get startMixtapeButton => 'Start Mixtape';

  @override
  String get joinMixtape => 'Join a Mixtape';

  @override
  String get joinMixtapeSubtitle =>
      'Connect to a nearby session or enter a PIN';

  @override
  String get findAndJoinSessions => 'Find & Join Sessions';

  @override
  String addedToMixtapeTrack(String title) {
    return 'Added to Mixtape: $title';
  }

  @override
  String get typeAboveToSearchHost => 'Type above to search the host library';

  @override
  String noTracksFoundMatching(String query) {
    return 'No tracks found matching \"$query\"';
  }

  @override
  String get changeYourNickname => 'Change Your Nickname';

  @override
  String get nickname => 'Nickname';

  @override
  String get enterYourNickname => 'Enter your nickname';

  @override
  String get mixtapeSession => 'Mixtape Session';

  @override
  String get notConnectedToMixtape => 'Not connected to a Mixtape session';

  @override
  String hostMixtapeTitle(String nickname) {
    return '$nickname\'s Mixtape';
  }

  @override
  String get searchHostLibraryAndAdd => 'Search Host Library & Add Songs';

  @override
  String get nowPlayingOnHost => 'NOW PLAYING ON HOST';

  @override
  String get noTrackPlaying => 'No Track Playing';

  @override
  String get waitingForHostMusic => 'Waiting for host to play music...';

  @override
  String get yourIdentity => 'YOUR IDENTITY';

  @override
  String get nameLockedByHost => 'Name locked by host';

  @override
  String get locked => 'Locked';

  @override
  String get rename => 'Rename';

  @override
  String get lockedByHost => 'Locked by host';

  @override
  String participantsHeaderCount(int count) {
    return 'PARTICIPANTS ($count)';
  }

  @override
  String get youBadge => 'You';

  @override
  String get hostBadge => 'Host';

  @override
  String get renameYourself => 'Rename yourself';

  @override
  String get leaveMixtape => 'Leave Mixtape';

  @override
  String get manageGuest => 'Manage Guest';

  @override
  String get guestNickname => 'Guest Nickname';

  @override
  String get enterNewNickname => 'Enter new nickname';

  @override
  String get lockName => 'Lock Name';

  @override
  String get preventGuestRenaming => 'Prevent guest from renaming themselves';

  @override
  String get mixtapeHost => 'Mixtape Host';

  @override
  String get noActiveHostSession => 'No active host session';

  @override
  String get cloudHostingBadge => 'CLOUD HOSTING';

  @override
  String get hostingBadge => 'HOSTING';

  @override
  String get roomCodeHeader => 'ROOM CODE';

  @override
  String get roomPinHeader => 'ROOM PIN';

  @override
  String get copyCode => 'Copy Code';

  @override
  String get copyPin => 'Copy PIN';

  @override
  String get roomCodeCopied => 'Room code copied to clipboard';

  @override
  String get roomPinCopied => 'Room PIN copied to clipboard';

  @override
  String get scanToJoinCloud => 'Scan or open the link from anywhere to join';

  @override
  String get scanToJoinLocal => 'Scan with Ember Audio to join the session';

  @override
  String get directJoinLink => 'Direct Join Link';

  @override
  String get webCompanion => 'Web Companion';

  @override
  String get copyLink => 'Copy Link';

  @override
  String get joinLinkCopied => 'Join link copied';

  @override
  String get sessionPermissions => 'SESSION PERMISSIONS';

  @override
  String get guestPlaybackControls => 'Guest playback controls';

  @override
  String get allowGuestsToControlPlayback =>
      'Allow guests to pause, play, and skip songs';

  @override
  String get queueReordering => 'Queue reordering';

  @override
  String get allowGuestsToReorderQueue =>
      'Allow guests to change the play order';

  @override
  String get guestTrackSubmissions => 'Guest track submissions';

  @override
  String get allowGuestsToSubmitTracks =>
      'Allow guests to search and add songs';

  @override
  String get nameLocked => 'Name locked';

  @override
  String get unlockGuestName => 'Unlock guest name';

  @override
  String get lockGuestName => 'Lock guest name';

  @override
  String get renameGuest => 'Rename guest';

  @override
  String get removeParticipant => 'Remove Participant';

  @override
  String get endMixtapeSession => 'End Mixtape Session';

  @override
  String get invalidMixtapeQrCode => 'Invalid Mixtape QR Code';

  @override
  String get cloudCodeTab => 'Cloud Code';

  @override
  String get nearbyWifiTab => 'Nearby Wi-Fi';

  @override
  String get manualIpTab => 'Manual IP';

  @override
  String get yourNicknameOptional => 'Your Nickname (Optional)';

  @override
  String get nicknameNatoHint => 'Defaults to NATO letter (e.g. Alfa)';

  @override
  String get scanQrCodeToJoin => 'Scan QR Code to Join';

  @override
  String get cloudRoomCodeHeader => 'CLOUD ROOM CODE';

  @override
  String get enterRoomCodePrompt =>
      'Enter the 6-letter room code provided by the host.';

  @override
  String get sixLetterRoomCode => '6-Letter Room Code';

  @override
  String get pleaseEnterValidRoomCode =>
      'Please enter a valid 6-letter room code';

  @override
  String get joinCloudMixtape => 'Join Cloud Mixtape';

  @override
  String get scanningLocalWifiForMixtapes =>
      'Scanning local Wi-Fi for Mixtapes...';

  @override
  String get foundSessionsHeader => 'FOUND SESSIONS';

  @override
  String get directWifiHeader => 'DIRECT WI-FI CONNECTION';

  @override
  String get hostIpAddress => 'Host IP Address';

  @override
  String get hostIpHint => 'e.g. 192.168.1.45';

  @override
  String get fourDigitRoomPin => '4-Digit Room PIN';

  @override
  String get roomPinHint => 'e.g. 7842';

  @override
  String get pleaseEnterHostIpAndPin => 'Please enter Host IP and PIN';

  @override
  String get connectToSession => 'Connect to Session';

  @override
  String get mixtapeLive => 'Mixtape Live';

  @override
  String get mixtapeActive => 'Mixtape Active';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return 'Added by $nickname';
  }

  @override
  String get replay10s => 'Replay 10s';

  @override
  String get forward10s => 'Forward 10s';

  @override
  String get noTracksInLibrary => 'No tracks in library';

  @override
  String get importSomeMusicFirst => 'Import some music first';

  @override
  String noTracksMatchingQuery(String query) {
    return 'No tracks match \"$query\"';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return 'Cannot play \"$title\" without an internet connection.';
  }

  @override
  String get viewTracks => 'View tracks';

  @override
  String get inLibrary => 'In library';

  @override
  String get statusPlayed => 'Played';

  @override
  String versionWithBuild(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return 'Version $version';
  }

  @override
  String get madeWithLove => 'Made with ❤️ by humans.';

  @override
  String get searchSongsArtistsAlbumsHint => 'Search songs, artists, albums...';

  @override
  String get join => 'Join';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return 'Connected to your self-hosted relay at $host.';
  }

  @override
  String get mixtapeCloudGuestsInfo =>
      'Guests can join from cellular data or any Wi-Fi using a 6-letter room code.';

  @override
  String get mixtapeLocalWifiGuestsInfo =>
      'Guests must be on the same local Wi-Fi network.';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return 'Relay: $host (Custom Free)';
  }

  @override
  String get mixtapeOfficialRelayStatus => 'Relay: api.emberaud.io (Official)';

  @override
  String get sleepTimer => 'Sleep Timer';

  @override
  String get sleepTimerTurnOff => 'Turn Off Timer';

  @override
  String get sleepTimerEndOfTrack => 'End of current track';

  @override
  String get sleepTimerEndOfEpisode => 'End of current episode';

  @override
  String get sleepTimerFadeOut => 'Fade out audio';

  @override
  String get sleepTimerFadeOutDesc =>
      'Gradually lowers volume over the final 30 seconds';

  @override
  String get sleepTimerCustom => 'Custom time';

  @override
  String get sleepTimerAdd5Min => '+5 min';

  @override
  String get sleepTimerAdd15Min => '+15 min';

  @override
  String get sleepTimerCancelled => 'Sleep timer turned off';

  @override
  String sleepTimerSetFor(String time) {
    return 'Sleep timer set for $time';
  }

  @override
  String sleepTimerActive(String time) {
    return 'Sleep Timer: $time';
  }

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get equalizer => 'Equalizer';

  @override
  String get equalizerEnable => 'Enable Equalizer';

  @override
  String get equalizerDescription =>
      'Adjust 10-band frequency response and tone controls';

  @override
  String get equalizerPresets => 'Presets';

  @override
  String get equalizerPreset => 'Preset';

  @override
  String get equalizerReset => 'Reset';

  @override
  String get equalizerSavePreset => 'Save Preset';

  @override
  String get equalizerPresetName => 'Preset Name';

  @override
  String get equalizerDeletePreset => 'Delete Preset';

  @override
  String get equalizerCustom => 'Custom';

  @override
  String get equalizerBassBoost => 'Bass Boost';

  @override
  String get equalizerTrebleBoost => 'Treble';

  @override
  String get equalizerPresetFlat => 'Flat';

  @override
  String get equalizerPresetAcoustic => 'Acoustic';

  @override
  String get equalizerPresetBassBooster => 'Bass Booster';

  @override
  String get equalizerPresetBassReducer => 'Bass Reducer';

  @override
  String get equalizerPresetClassical => 'Classical';

  @override
  String get equalizerPresetElectronic => 'Electronic';

  @override
  String get equalizerPresetHipHop => 'Hip-Hop';

  @override
  String get equalizerPresetPop => 'Pop';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetVocalBoost => 'Vocal Boost';

  @override
  String equalizerPresetSaved(String name) {
    return 'Preset \"$name\" saved';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return 'Preset \"$name\" deleted';
  }

  @override
  String get favorites => 'Favorites';

  @override
  String get favorite => 'Favorite';

  @override
  String get addToFavorites => 'Add to Favorites';

  @override
  String get removeFromFavorites => 'Remove from Favorites';

  @override
  String get addedToFavorites => 'Added to Favorites';

  @override
  String get removedFromFavorites => 'Removed from Favorites';

  @override
  String get favoritesDescription => 'Your favorite tracks';

  @override
  String get noFavoritesYet => 'No favorites yet';

  @override
  String get noFavoritesYetDesc =>
      'Tap the heart icon on any song to save it to your favorites';

  @override
  String get audioOutput => 'Audio Output';

  @override
  String get wirelessAudio => 'Wireless Audio';

  @override
  String get standardAudioOutput => 'Built-in / Wired Output';

  @override
  String get speaker => 'Speaker';

  @override
  String get headphones => 'Headphones';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get castAudio => 'Cast / Wireless Audio';

  @override
  String connectedTo(String device) {
    return 'Connected to $device';
  }

  @override
  String get airPlayOrBluetooth => 'AirPlay & Bluetooth';

  @override
  String get switchAudioDevice => 'Switch Audio Device';

  @override
  String get activeRoute => 'Active';

  @override
  String get offlineOnlyWhenNoWifi =>
      'Only Play Downloaded Content Off Wi-Fi / Airplane Mode';

  @override
  String get offlineOnlyWhenNoWifiDesc =>
      'Prevents streaming remote files when in Airplane Mode or disconnected from Wi-Fi.';

  @override
  String get trackNotDownloadedForOfflinePlayback =>
      'Track not downloaded for offline playback.';

  @override
  String get scrobbling => 'Scrobbling';

  @override
  String get enableLastFm => 'Enable Last.fm';

  @override
  String get enableListenBrainz => 'Enable ListenBrainz';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Last.fm Account';

  @override
  String get lastFmCredentialsNotice =>
      'Your credentials are only shared with Last.fm and are never shared with anyone else.';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'ListenBrainz Account';

  @override
  String get listenBrainzCredentialsNotice =>
      'Your token is only shared with ListenBrainz and is never shared with anyone else.';

  @override
  String get logInToScrobble => 'Log in to scrobble your music history';

  @override
  String get enterUserToken => 'Enter user token from ListenBrainz profile';

  @override
  String authenticatedAs(String username) {
    return 'Connected as $username';
  }

  @override
  String get notConnected => 'Not connected';

  @override
  String get connect => 'Connect';

  @override
  String get userToken => 'User Token';

  @override
  String get scrobblePodcasts => 'Scrobble Podcasts';

  @override
  String get scrobblePodcastsDesc =>
      'Submit playback history for podcast episodes';

  @override
  String get scrobbleWifiOnly => 'Only Scrobble on Wi-Fi';

  @override
  String get scrobbleWifiOnlyDesc =>
      'Queue scrobbles while on cellular and submit when connected to Wi-Fi';

  @override
  String get pendingScrobbles => 'Pending Scrobbles';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString pending scrobbles',
      one: '1 pending scrobble',
      zero: 'No pending scrobbles',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc =>
      'Offline scrobbles sync automatically when reconnected';

  @override
  String get flushScrobblesNow => 'Sync Now';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Synced $countString scrobbles',
      one: 'Synced 1 scrobble',
      zero: 'No pending scrobbles to sync',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => 'Export Diagnostic Report';

  @override
  String get exportDiagnosticReportSubtitle =>
      'Generate and share an anonymized report for troubleshooting';

  @override
  String get termsOfUseSubtitle =>
      'Apple Standard EULA (App Store distribution; source is AGPL-3.0)';

  @override
  String get viewOnline => 'View Online';

  @override
  String get offload => 'Offload';

  @override
  String trackOffloaded(String title) {
    return 'Offloaded \"$title\"';
  }

  @override
  String offloadedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Offloaded $count tracks',
      one: 'Offloaded 1 track',
    );
    return '$_temp0';
  }

  @override
  String offloadingTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Offloading $count tracks...',
      one: 'Offloading 1 track...',
    );
    return '$_temp0';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left ($duration left)',
      one: '1 left ($duration left)',
    );
    return '$_temp0';
  }

  @override
  String get libraryGroupAlbum => 'Album';

  @override
  String get offlineOnlyDuration => 'Keep Enabled For';

  @override
  String get offlineOnlyDurationUntilTurnedOff => 'Until turned off';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc =>
      'Remains active until you turn this setting off.';

  @override
  String get offlineOnlyDuration30Min => '30 minutes';

  @override
  String get offlineOnlyDuration1Hour => '1 hour';

  @override
  String get offlineOnlyDuration2Hours => '2 hours';

  @override
  String get offlineOnlyDuration4Hours => '4 hours';

  @override
  String get offlineOnlyDuration8Hours => '8 hours';

  @override
  String get offlineOnlyDuration12Hours => '12 hours';

  @override
  String get offlineOnlyDuration24Hours => '24 hours';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return 'Automatically turns off at $time.';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return 'Automatically turns off tomorrow at $time.';
  }

  @override
  String get downloadAllTracks => 'Download all tracks';

  @override
  String get mixtapeQueueDialogTitle => 'Mixtape Queue';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count upcoming tracks',
      one: '1 upcoming track',
    );
    return 'You currently have $_temp0 in your queue. Would you like to start a new queue or use your current queue for this Mixtape session?';
  }

  @override
  String get startNewQueue => 'Start New Queue';

  @override
  String get useCurrentQueue => 'Use Current Queue';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return 'Enter the 4-digit PIN shown on the host device to join $sessionName.';
  }

  @override
  String get confirmExternalHostTitle => 'Connect to Host?';

  @override
  String confirmExternalHostMessage(String host) {
    return 'This QR code points to $host. Only join Mixtape sessions hosted by people you trust.';
  }

  @override
  String get hideFromMixtapeSearch => 'Hide from Mixtape Search';

  @override
  String get unhideFromMixtapeSearch => 'Unhide from Mixtape Search';

  @override
  String get hiddenFromMixtapeSearch => 'Hidden from Mixtape search';

  @override
  String get unhiddenFromMixtapeSearch => 'Visible in Mixtape search';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      'Keep Ember open or start playing a track so guests on Wi-Fi can stay connected and search.';

  @override
  String get keepScreenOn => 'Keep Screen On';

  @override
  String get keepScreenOnWhileHostingSubtitle =>
      'Prevent the display from auto-locking during this Mixtape session';

  @override
  String get keepScreenOnDefaultSubtitle =>
      'Automatically keep the screen awake while hosting a Mixtape';

  @override
  String get mixtapeSectionGuestSearch => 'Guest Search & Content';

  @override
  String get mixtapeSectionHostingDefaults => 'Hosting Defaults';

  @override
  String get mixtapeSectionDefaultPermissions => 'Default Session Permissions';

  @override
  String get mixtapeSectionSessionLimits => 'Session Limits';

  @override
  String get mixtapeSectionNetworkRelay => 'Network & Relay';

  @override
  String get mixtapeHiddenItemsTitle => 'Hidden from Mixtape Search';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '$count hidden';
  }

  @override
  String get mixtapeHiddenItemsNone => 'None';

  @override
  String get mixtapeHiddenItemsEmpty =>
      'No tracks, albums, or artists are hidden from Mixtape guest search.';

  @override
  String get mixtapeUnhideAll => 'Unhide All';

  @override
  String get mixtapeUnhideAllConfirm =>
      'Make all hidden tracks, albums, and artists visible in guest Mixtape searches again?';

  @override
  String get mixtapeHideExplicit => 'Hide Explicit Tracks';

  @override
  String get mixtapeHideExplicitSubtitle =>
      'Exclude explicit tracks from guest Mixtape searches and requests';

  @override
  String get mixtapeDefaultHostNickname => 'Default Host Nickname';

  @override
  String get mixtapeDefaultHostingMode => 'Default Hosting Mode';

  @override
  String get mixtapeQueueStartBehavior => 'Queue Behavior on Start';

  @override
  String get mixtapeQueueBehaviorAsk => 'Ask every time';

  @override
  String get mixtapeQueueBehaviorStartNew => 'Always start new queue';

  @override
  String get mixtapeQueueBehaviorUseCurrent => 'Always use current queue';

  @override
  String get guestTrackRemoval => 'Guest Track Removal';

  @override
  String get allowGuestsToRemoveTracks =>
      'Allow guests to remove any track from the queue';

  @override
  String get lockGuestNicknamesByDefault => 'Lock Guest Nicknames by Default';

  @override
  String get lockGuestNicknamesByDefaultSubtitle =>
      'Keep assigned guest nicknames locked unless unlocked by host';

  @override
  String get mixtapeMaxGuests => 'Max Guests';

  @override
  String get mixtapeMaxQueueLength => 'Max Queue Length';

  @override
  String get mixtapeLocalServerPort => 'Local Wi-Fi Server Port';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535 (default 8080)';

  @override
  String get mixtapeInvalidPortRange => 'Enter a port between 1024 and 65535.';

  @override
  String get screenOrientation => 'Screen orientation';

  @override
  String get orientationSystem => 'Automatic';

  @override
  String get orientationSystemSubtitle => 'Follow device rotation.';

  @override
  String get orientationPortrait => 'Portrait';

  @override
  String get orientationPortraitSubtitle =>
      'Lock the app in vertical orientation.';

  @override
  String get orientationLandscape => 'Landscape';

  @override
  String get orientationLandscapeSubtitle =>
      'Lock the app in horizontal orientation.';

  @override
  String get showcaseAppearanceOrientationDesc =>
      'Choose whether the app rotates automatically or stays locked in portrait or landscape mode.';

  @override
  String get sourceCodeAndLicenseTitle => 'Source Code & License (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'Free software under GNU AGPL-3.0 · View source on GitHub';

  @override
  String get showcaseSourceCodeDesc =>
      'View Ember Audio\'s public source code repository and GNU AGPL-3.0 license.';

  @override
  String get aboutLicenseTitle => 'License & Source Code';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC.\nEmber Audio is free software licensed under the GNU Affero General Public License v3.0 or later (AGPL-3.0-or-later), with Section 7 exceptions for app store distribution and platform SDKs. You may convey and modify it under AGPL-3.0. This program comes with ABSOLUTELY NO WARRANTY.';

  @override
  String get aboutMediaEngineCreditsBody =>
      'Audio playback dynamically links FFmpeg (GNU LGPL-3.0+) and libmpv (GNU LGPL-2.1+) via media_kit_libs_audio. Open Source Licenses below contains the full AGPL-3.0, LGPL-3.0, LGPL-2.1, and third-party notices.';

  @override
  String get sourceCodeGithub => 'Source Code (GitHub)';

  @override
  String get licenseAgplLabel => 'License (AGPL-3.0)';

  @override
  String get downloadStorageLimit => 'Download Storage Limit';

  @override
  String get downloadStorageLimitDesc =>
      'Maximum storage for downloaded audio. At least 500 MB of device space is always kept free.';

  @override
  String get downloadStorageLimitUnlimited => 'Unlimited';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb GB';
  }

  @override
  String downloadStorageUsage(String used) {
    return 'Using $used';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return 'Using $used of $limit';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      'Cap how much local storage downloaded tracks and podcasts can use. At least 500 MB of device space is always kept free.';

  @override
  String get collapsePlayer => 'Collapse player';

  @override
  String get buffering => 'Buffering';

  @override
  String get playbackPosition => 'Playback position';

  @override
  String get clear => 'Clear';

  @override
  String get done => 'Done';

  @override
  String get edit => 'Edit';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get switchToVisualizer => 'Switch to visualizer';

  @override
  String get switchToArtwork => 'Switch to artwork';

  @override
  String get shuffleOn => 'Shuffle: On';

  @override
  String get shuffleOff => 'Shuffle: Off';

  @override
  String get repeatOff => 'Repeat: Off';

  @override
  String get repeatAll => 'Repeat: All';

  @override
  String get repeatOne => 'Repeat: One';

  @override
  String get playbackStatusPlaying => 'Playing';

  @override
  String get playbackStatusPaused => 'Paused';

  @override
  String get serverName => 'Server name';

  @override
  String fieldRequired(String field) {
    return '$field is required';
  }

  @override
  String get invalidPortRange => 'Enter a valid port (1–65535)';

  @override
  String get invalidServerUrlScheme =>
      'URL must start with http:// or https://';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get showFrontCover => 'Show front cover';

  @override
  String get showBackCover => 'Show back cover';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return 'Processing $current of $total files ($percent%)';
  }

  @override
  String get importProcessingLibraryFiles => 'Processing library files...';

  @override
  String get getStarted => 'Get Started';

  @override
  String get proPlansLoadFailed =>
      'Subscription plans could not be loaded from the store. Please try again.';

  @override
  String proRateWeekly(String price) {
    return 'week at $price';
  }

  @override
  String proRateMonthly(String price) {
    return 'month at $price';
  }

  @override
  String proRateAnnual(String price) {
    return 'year at $price';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return 'Payment will be charged to your App Store account at confirmation of purchase. Subscription automatically renews each $rate until you cancel anytime in App Store Account Settings at least 24 hours before the end of the current period. You can manage or cancel your subscription anytime in your Apple ID account settings. By tapping Continue, you agree to this auto-renewal, our Terms of Use (EULA), and Privacy Policy.';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return 'Payment will be charged to your Google Play account at confirmation of purchase. Subscription automatically renews each $rate until you cancel anytime in Google Play Subscriptions before the end of the current period. Ember Audio source code is licensed under GNU AGPL-3.0; your subscription unlocks the hosted Cloud Mixtape relay.';
  }

  @override
  String get loading => 'Loading';

  @override
  String get rssPreferSkipRewindControls =>
      'Prefer 10-second skip & rewind controls';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      'Show 10-second skip forward and rewind buttons instead of previous and next on the lock screen and media center';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      'Show 10-second rewind and skip forward controls instead of previous and next on the lock screen and media center when playing podcast episodes.';
}
