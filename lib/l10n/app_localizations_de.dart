// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => 'Mediathek';

  @override
  String get tabMusic => 'Musik';

  @override
  String get tabRssFeeds => 'RSS-Feeds';

  @override
  String get navSearch => 'Suchen';

  @override
  String get navPlaylists => 'Playlists';

  @override
  String get navRemote => 'Remote';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get nowPlaying => 'Jetzt läuft';

  @override
  String get play => 'Wiedergeben';

  @override
  String get pause => 'Pause';

  @override
  String get skipNext => 'Weiter';

  @override
  String get skipPrevious => 'Zurück';

  @override
  String get shuffle => 'Zufall';

  @override
  String get repeat => 'Wiederholen';

  @override
  String get queue => 'Warteschlange';

  @override
  String get emptyLibrary =>
      'Noch keine Titel. Medien importieren oder von einem Remote-Server herunterladen.';

  @override
  String get importMedia => 'Medien importieren';

  @override
  String get scanLibrary => 'Mediathek scannen';

  @override
  String get unknownArtist => 'Unbekannter Künstler';

  @override
  String get unknownAlbum => 'Unbekanntes Album';

  @override
  String get unknownTitle => 'Unbekannter Titel';

  @override
  String get artists => 'Interpreten';

  @override
  String get albums => 'Alben';

  @override
  String get appearsOn => 'Erscheint auf';

  @override
  String get songs => 'Titel';

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Interpreten',
      one: '1 Interpret',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Alben',
      one: '1 Album',
    );
    return '$_temp0';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '1 Titel',
    );
    return '$_temp0';
  }

  @override
  String get createPlaylist => 'Playlist erstellen';

  @override
  String get generateMoodPlaylist => 'Stimmungsbasierte Playlist erstellen';

  @override
  String get importRemotePlaylist => 'Vom Server importieren';

  @override
  String get selectServer => 'Server auswählen';

  @override
  String get noRemotePlaylistsFound =>
      'Keine Playlists auf diesem Server gefunden.';

  @override
  String get noRemoteServersConfigured => 'Keine Remote-Server konfiguriert.';

  @override
  String get configureServerInRemote =>
      'Fügen Sie im Tab „Remote“ einen Server hinzu, um Playlists zu importieren.';

  @override
  String get importPlaylist => 'Playlist importieren';

  @override
  String get importingPlaylist => 'Playlist wird importiert...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '1 Titel',
    );
    return 'Playlist \"$name\" importiert ($_temp0)';
  }

  @override
  String get selectMood => 'Stimmung auswählen';

  @override
  String get regeneratePlaylist => 'Playlist neu generieren';

  @override
  String get renamePlaylist => 'Playlist umbenennen';

  @override
  String get deletePlaylist => 'Playlist löschen';

  @override
  String get playlistName => 'Playlistname';

  @override
  String get addToPlaylist => 'Zur Playlist hinzufügen';

  @override
  String get removeFromPlaylist => 'Aus Playlist entfernen';

  @override
  String get emptyPlaylist => 'Diese Playlist ist leer.';

  @override
  String get remoteServers => 'Remote-Server';

  @override
  String get addServer => 'Server hinzufügen';

  @override
  String get serverType => 'Servertyp';

  @override
  String get token => 'Token';

  @override
  String get editServer => 'Server bearbeiten';

  @override
  String get host => 'Host';

  @override
  String get port => 'Port';

  @override
  String get username => 'Benutzername';

  @override
  String get password => 'Passwort';

  @override
  String get remoteRoot => 'Remote-Stammverzeichnis';

  @override
  String get testConnection => 'Verbindung testen';

  @override
  String get connectionSuccess => 'Verbindung erfolgreich';

  @override
  String get connectionFailed => 'Verbindung fehlgeschlagen';

  @override
  String get browse => 'Durchsuchen';

  @override
  String get download => 'Herunterladen';

  @override
  String get downloads => 'Downloads';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get visualizer => 'Visualizer';

  @override
  String get visualizerBars => 'Balken';

  @override
  String get visualizerWaveform => 'Wellenform';

  @override
  String get visualizerCircular => 'Kreisförmig';

  @override
  String get visualizerAlbumArtBars => 'Album-Cover-Balken';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Sprache';

  @override
  String get appearance => 'Erscheinungsbild';

  @override
  String get colorScheme => 'Farbschema';

  @override
  String get playback => 'Wiedergabe';

  @override
  String get playbackSpeed => 'Wiedergabegeschwindigkeit';

  @override
  String get streamingQuality => 'Streaming-Qualität';

  @override
  String get downloadQuality => 'Download-Qualität';

  @override
  String get audioQualityLow => 'Niedrig (96 kbps)';

  @override
  String get audioQualityMedium => 'Mittel (160 kbps)';

  @override
  String get audioQualityHigh => 'Hoch (320 kbps)';

  @override
  String get audioQualityLossless => 'Verlustfrei';

  @override
  String get errorGeneric => 'Etwas ist schiefgelaufen';

  @override
  String get confirmDelete => 'Möchten Sie dies wirklich löschen?';

  @override
  String get noServers => 'Keine Server konfiguriert.';

  @override
  String get downloadQueued => 'Download in Warteschlange';

  @override
  String get downloadComplete => 'Download abgeschlossen';

  @override
  String get downloadFailed => 'Download fehlgeschlagen';

  @override
  String get search => 'Suchen';

  @override
  String get tracks => 'Titel';

  @override
  String get settings => 'Einstellungen';

  @override
  String get resumePlayback => 'Wiedergabe fortsetzen';

  @override
  String get crossfade => 'Überblenden';

  @override
  String get normalizeVolume => 'Lautstärke normalisieren';

  @override
  String get normalizeVolumeSubtitle =>
      'Gleiche Lautstärke für alle Titel festlegen';

  @override
  String get volumeLevel => 'Lautstärkepegel';

  @override
  String get volumeLevelQuiet => 'Leise (-19 LUFS)';

  @override
  String get volumeLevelQuietDesc =>
      'Maximaler Dynamikbereich; ideal für ruhige Umgebungen';

  @override
  String get volumeLevelNormal => 'Normal (-14 LUFS)';

  @override
  String get volumeLevelNormalDesc =>
      'Standard; ausgewogener Dynamikbereich und Lautstärke';

  @override
  String get volumeLevelLoud => 'Laut (-11 LUFS)';

  @override
  String get volumeLevelLoudDesc =>
      'Höhere Lautstärke mit Spitzenwertbegrenzer; ideal für laute Umgebungen';

  @override
  String get autoRegenerateMoodPlaylists =>
      'Stimmungs-Playlists automatisch neu generieren';

  @override
  String get downloadOverWifiOnly => 'Nur über WLAN herunterladen';

  @override
  String get downloadOverWifiOnlyDesc =>
      'Hintergrund-Downloads und Aktualisierungsprüfungen auf WLAN beschränken';

  @override
  String get downloadNotifications => 'Download-Benachrichtigungen';

  @override
  String get downloadNotificationsDesc =>
      'Download-Fortschritt außerhalb der App anzeigen';

  @override
  String get downloadNotificationStyle => 'Download-Fortschrittsanzeige';

  @override
  String get downloadNotificationStyleDesc =>
      'Wählen Sie, wie der Download-Fortschritt angezeigt wird';

  @override
  String get downloadNotificationStyleNotifications => 'Benachrichtigungen';

  @override
  String get downloadNotificationStyleLiveActivities => 'Live-Aktivitäten';

  @override
  String get maxConcurrentDownloads => 'Maximale gleichzeitige Downloads';

  @override
  String get hideIncompatibleFiles => 'Inkompatible Dateien ausblenden';

  @override
  String get hideIncompatibleFilesSubtitle =>
      'Filtert Dateien im Remote-Browser heraus, die die App nicht abspielen kann';

  @override
  String get incompatibleFile => 'Inkompatible Datei';

  @override
  String get libraryAndPerformance => 'Mediathek & Leistung';

  @override
  String get regenerateArtworkThumbnails =>
      'Cover-Vorschaubilder neu erstellen';

  @override
  String get regenerateThumbnailsSubtitle =>
      'Erstellt kleine (128x128), mittlere (512x512) und große (2048x2048) optimierte Vorschaubilder für alle Titel';

  @override
  String get regeneratingThumbnails =>
      'Cover-Vorschaubilder werden im Hintergrund neu erstellt...';

  @override
  String regeneratedThumbnailsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vorschaubilder für $count Titel neu erstellt',
      one: 'Vorschaubild für 1 Titel neu erstellt',
    );
    return '$_temp0';
  }

  @override
  String downloadingTab(int count) {
    return 'Wird heruntergeladen ($count)';
  }

  @override
  String queuedTab(int count) {
    return 'In der Warteschlange ($count)';
  }

  @override
  String completedTab(int count) {
    return 'Abgeschlossen ($count)';
  }

  @override
  String get clearDownloadCache => 'Download-Cache leeren';

  @override
  String get clearDownloadCacheSubtitle =>
      'Löscht alle abgeschlossenen Download-Einträge aus der Datenbank';

  @override
  String get downloadCacheCleared => 'Download-Cache geleert';

  @override
  String queuedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel in die Warteschlange eingefügt',
      one: '1 Titel in die Warteschlange eingefügt',
    );
    return '$_temp0';
  }

  @override
  String get deleteTracks => 'Titel löschen';

  @override
  String confirmDeleteTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Möchten Sie diese $count Titel wirklich dauerhaft von der Festplatte löschen?',
      one:
          'Möchten Sie diesen 1 Titel wirklich dauerhaft von der Festplatte löschen?',
    );
    return '$_temp0';
  }

  @override
  String get editTags => 'Tags bearbeiten';

  @override
  String get musicBrainzInfo => 'MusicBrainz Info';

  @override
  String get toggleFilter => 'Filter umschalten';

  @override
  String get searchSongHint => 'Titel suchen...';

  @override
  String get genres => 'Genres';

  @override
  String get noTracksMatchFilter => 'Keine Titel entsprechen Ihrem Filter';

  @override
  String discNumber(int number) {
    return 'CD $number';
  }

  @override
  String get options => 'Optionen';

  @override
  String get trackInfo => 'Titel-Info';

  @override
  String get musicBrainzEnterArtistAlbum =>
      'Bitte geben Sie einen Künstler- und Album-Namen ein, um sie von MusicBrainz automatisch auszufüllen.';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return 'Kein Release auf MusicBrainz für \"$artist - $album\" gefunden.';
  }

  @override
  String get selectRelease => 'Release auswählen';

  @override
  String tracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '1 Titel',
    );
    return '$_temp0';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return 'Keine Titel auf MusicBrainz für \"$artist - $album\" gefunden.';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Metadaten von MusicBrainz automatisch ausgefüllt ($count Titel zugeordnet)',
      one:
          'Metadaten von MusicBrainz automatisch ausgefüllt (1 Titel zugeordnet)',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzConnectionError =>
      'Keine Verbindung zu MusicBrainz möglich. Bitte überprüfen Sie Ihre Internetverbindung.';

  @override
  String musicBrainzFetchFailed(String error) {
    return 'Fehler beim Abrufen der MusicBrainz-Daten: $error';
  }

  @override
  String get editTrackTags => 'Titel-Tags bearbeiten';

  @override
  String editTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tags bearbeiten ($count Titel)',
      one: 'Tags bearbeiten (1 Titel)',
    );
    return '$_temp0';
  }

  @override
  String get autoFill => 'Auto-Ausfüllen';

  @override
  String get title => 'Titel';

  @override
  String get titleCannotBeEditedMulti =>
      'Titel kann für mehrere Titel nicht bearbeitet werden';

  @override
  String get artist => 'Künstler';

  @override
  String get album => 'Album';

  @override
  String get trackNumberLabel => 'Titel-Nr.';

  @override
  String get notApplicableMultiSelect => 'N/A bei Mehrfachauswahl';

  @override
  String get discNumberLabel => 'CD-Nr.';

  @override
  String get genre => 'Genre';

  @override
  String get explicitContent => 'Explizite Inhalte';

  @override
  String updatedTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tags für $count Titel aktualisiert',
      one: 'Tags für 1 Titel aktualisiert',
    );
    return '$_temp0';
  }

  @override
  String get addToQueue => 'Zur Warteschlange hinzufügen';

  @override
  String get failedToRecognizeFileFormat =>
      'Dateiformat konnte nicht erkannt werden';

  @override
  String addedToQueue(String title) {
    return '\"$title\" zur Warteschlange hinzugefügt';
  }

  @override
  String get hide => 'Ausblenden';

  @override
  String trackHidden(String title) {
    return '\"$title\" ausgeblendet';
  }

  @override
  String get reorder => 'Neu anordnen';

  @override
  String get goToAlbum => 'Zum Album gehen';

  @override
  String get goToArtist => 'Zum Künstler gehen';

  @override
  String get saveToLibrary => 'In Mediathek speichern';

  @override
  String get close => 'Schließen';

  @override
  String countryLabel(String country) {
    return 'Land: $country';
  }

  @override
  String get noMusicBrainzData => 'Keine MusicBrainz-Daten gefunden.';

  @override
  String get artistInfo => 'Künstler-Info';

  @override
  String get albumInfo => 'Album-Info';

  @override
  String lengthLabel(String length) {
    return 'Dauer: $length';
  }

  @override
  String releasedLabel(String date) {
    return 'Veröffentlicht: $date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien für den Download in die Warteschlange eingereiht',
      one: '1 Datei für den Download in die Warteschlange eingereiht',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => 'Trennen';

  @override
  String get confirmDisconnectServer =>
      'Möchten Sie sich wirklich von diesem Remote-Server trennen?';

  @override
  String get filePickerTimeout =>
      'Zeitüberschreitung der Dateiauswahl oder kein Zugriff auf Dateien möglich. Bitte stellen Sie sicher, dass sich die Dateien lokal auf Ihrem Gerät befinden.';

  @override
  String get filePickerInaccessible =>
      'Auf die ausgewählten Dateien konnte nicht zugegriffen werden. Bitte stellen Sie sicher, dass die Dateien lokal auf Ihrem Gerät gespeichert sind.';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped unzugängliche Dateien',
      one: '1 unzugängliche Datei',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien werden importiert ($_temp0 übersprungen)',
      one:
          '1 Datei wird importiert ($skipped unzugängliche Datei übersprungen)',
    );
    return '$_temp1';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien werden importiert...',
      one: '1 Datei wird importiert...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return 'Dateiauswahl-Fehler: $error';
  }

  @override
  String get importingMusic => 'Musik wird importiert';

  @override
  String selectedCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get deselectAll => 'Alle abwählen';

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String get trash => 'Papierkorb';

  @override
  String get queueIsEmpty => 'Warteschlange ist leer';

  @override
  String get playNext => 'Als Nächstes spielen';

  @override
  String playingNextTrack(String title) {
    return 'Als Nächstes abgespielt: $title';
  }

  @override
  String get uploadImage => 'Bild hochladen';

  @override
  String get removeImage => 'Bild entfernen';

  @override
  String get playlistImageUploaded => 'Playlist-Bild hochgeladen';

  @override
  String failedToUploadImage(String error) {
    return 'Fehler beim Hochladen des Bildes: $error';
  }

  @override
  String get playlistImageRemoved => 'Playlist-Bild entfernt';

  @override
  String failedToRemoveImage(String error) {
    return 'Fehler beim Entfernen des Bildes: $error';
  }

  @override
  String get coverImage => 'Titelbild';

  @override
  String get remove => 'Entfernen';

  @override
  String get containerBgImage => 'Hintergrundbild';

  @override
  String get reorderPlaylist => 'Playlist neu ordnen';

  @override
  String get noTracksInPlaylist => 'Keine Titel in der Playlist';

  @override
  String addedTracksToPlaylist(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel zu $name hinzugefügt',
      one: '1 Titel zu $name hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String get noActiveDownloads => 'Keine aktiven Downloads';

  @override
  String get noQueuedDownloads => 'Keine Downloads in der Warteschlange';

  @override
  String get waitingInQueue => 'Wartet in der Warteschlange...';

  @override
  String get noCompletedDownloads => 'Keine abgeschlossenen Downloads';

  @override
  String get completedTapToPlay => 'Abgeschlossen · Zum Abspielen tippen';

  @override
  String playingFile(String fileName) {
    return 'Wird abgespielt: $fileName';
  }

  @override
  String get songFileNotFound => 'Titeldatei nicht in Mediathek gefunden';

  @override
  String get importingMedia => 'Medien werden importiert...';

  @override
  String get importFiles => 'Dateien importieren';

  @override
  String queuedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel in Warteschlange',
      one: '1 Titel in Warteschlange',
    );
    return '$_temp0';
  }

  @override
  String trashedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel in Papierkorb verschoben',
      one: '1 Titel in Papierkorb verschoben',
    );
    return '$_temp0';
  }

  @override
  String deletedTracksFromDisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel von der Festplatte gelöscht',
      one: '1 Titel von der Festplatte gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get searchArtistHint => 'Künstler suchen...';

  @override
  String get noArtistsMatchFilter => 'Keine Künstler entsprechen Ihrem Filter';

  @override
  String get noAlbumsMatchFilter => 'Keine Alben entsprechen Ihrem Filter';

  @override
  String get editArtistInfo => 'Künstler-Info bearbeiten';

  @override
  String get biography => 'Biografie';

  @override
  String get profilePicture => 'Profilbild';

  @override
  String get change => 'Ändern';

  @override
  String get setCover => 'Cover festlegen';

  @override
  String get setBackground => 'Hintergrund festlegen';

  @override
  String get suggestedBandcampSquare =>
      'Vorgeschlagene Bandcamp-Fotos (Quadratisch zuerst)';

  @override
  String get suggestedBandcampRect =>
      'Vorgeschlagene Bandcamp-Fotos (Rechteckig zuerst)';

  @override
  String get suggestedPhotos => 'Vorgeschlagene Fotos';

  @override
  String artistImageUploaded(String artist) {
    return 'Künstlerbild erfolgreich für $artist hochgeladen';
  }

  @override
  String artistImageRemoved(String artist) {
    return 'Künstlerbild für $artist entfernt';
  }

  @override
  String get queueArtist => 'Künstler in Warteschlange';

  @override
  String get uploadArtistImage => 'Künstlerbild hochladen';

  @override
  String get removeArtistImage => 'Künstlerbild entfernen';

  @override
  String get changeLinkedWebsite => 'Verknüpfte Website ändern';

  @override
  String get linkArtistWebsite => 'Künstler-Website verknüpfen';

  @override
  String get refreshArtistInfo => 'Künstler-Info aktualisieren';

  @override
  String get select => 'Auswählen';

  @override
  String get trashTracks => 'Titel in Papierkorb verschieben';

  @override
  String linkArtistTitle(String artist) {
    return '$artist verknüpfen';
  }

  @override
  String get linkArtistPrompt =>
      'Geben Sie eine MusicBrainz-URL/MBID oder Bandcamp-URL ein, um sie mit diesem Künstler zu verknüpfen:';

  @override
  String get urlOrMbidLabel => 'URL oder MBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... oder MBID oder Bandcamp-URL';

  @override
  String get linkingArtistInfo =>
      'Künstler-Info wird verknüpft und abgerufen...';

  @override
  String errorLinkingArtist(String error) {
    return 'Fehler beim Verknüpfen des Künstlers: $error';
  }

  @override
  String get successfullyLinkedArtist => 'Künstler erfolgreich verknüpft';

  @override
  String get link => 'Verknüpfen';

  @override
  String get refreshingArtistInfo => 'Künstler-Info wird aktualisiert...';

  @override
  String errorRefreshingArtist(String error) {
    return 'Fehler beim Aktualisieren der Künstler-Info: $error';
  }

  @override
  String get successfullyRefreshedArtist =>
      'Künstler-Info erfolgreich aktualisiert';

  @override
  String get importCompleted => 'Import erfolgreich abgeschlossen';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '1 Titel',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · Wird heruntergeladen';
  }

  @override
  String get newestAdded => 'Zuletzt hinzugefügt';

  @override
  String get oldestAdded => 'Zuerst hinzugefügt';

  @override
  String get sortPlaylist => 'Playlist sortieren';

  @override
  String votes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stimmen',
      one: 'Stimme',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzReturnedMultipleGenres =>
      'MusicBrainz hat mehrere Genres zurückgegeben. Wähle ein primäres Genre für die Track-Tags:';

  @override
  String get apply => 'Anwenden';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Cover',
      one: '1 Cover',
    );
    return '$_temp0';
  }

  @override
  String get allTags => 'Alle Tags';

  @override
  String get addTag => 'Tag hinzufügen';

  @override
  String get tagName => 'Tag-Name';

  @override
  String get tagHint => 'z. B. COMMENT';

  @override
  String get value => 'Wert';

  @override
  String get savedLocally => 'Auf dem Gerät gespeichert';

  @override
  String get remoteLocation => 'Auf Remote-Server gespeichert';

  @override
  String get addToLibrary => 'Zur Bibliothek hinzufügen';

  @override
  String get addedToLibrary => 'Zur Bibliothek hinzugefügt';

  @override
  String get queued => 'In der Warteschlange';

  @override
  String get noDownloads => 'Keine Downloads';

  @override
  String get currentDirectory => 'Aktuelles Verzeichnis';

  @override
  String get crashReporting => 'Fehlerberichterstattung';

  @override
  String get crashReportingSubtitle =>
      'Anonyme Absturzberichte senden, um Fehler zu beheben. Es werden keine Personen-Daten erfasst.';

  @override
  String get crashReportingDialogMessage =>
      'Helfen Sie uns, Ember Audio zu verbessern, indem Sie anonyme Absturzberichte teilen. Es werden keine persönlichen Daten erfasst. Sie können dies jederzeit in den Einstellungen ändern.';

  @override
  String get decline => 'Ablehnen';

  @override
  String get accept => 'Akzeptieren';

  @override
  String get cropPositionProfilePicture => 'Profilbild positionieren';

  @override
  String get cropPositionImage => 'Bild positionieren';

  @override
  String get cropPositionContainerBackground => 'Hintergrund positionieren';

  @override
  String get customTag => 'Benutzerdefiniertes Tag';

  @override
  String get removeTag => 'Tag entfernen';

  @override
  String get playlistDescription => 'Beschreibung';

  @override
  String get statusRunning => 'Wird ausgeführt';

  @override
  String get statusQueued => 'In der Warteschlange';

  @override
  String get statusFailed => 'Fehlgeschlagen';

  @override
  String get statusCompleted => 'Abgeschlossen';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => 'Farbmodus';

  @override
  String get layoutMode => 'Layoutmodus';

  @override
  String get layoutList => 'Listenlayout';

  @override
  String get layoutTile => 'Kachellayout';

  @override
  String get density => 'Dichte';

  @override
  String get densitySpacious => 'Großzügig';

  @override
  String get densitySpaciousSubtitle =>
      'Viel Platz zwischen Eingaben, Icons und Text. Gut für große Bildschirme.';

  @override
  String get densityNormal => 'Normal';

  @override
  String get densityNormalSubtitle =>
      'Eingaben, Icons und Text mit ausreichend Abstand. Gut für mittlere Bildschirme.';

  @override
  String get densityCompact => 'Kompakt';

  @override
  String get densityCompactSubtitle =>
      'Sehr wenig Platz zwischen Elementen. Künstler-, Album- und Titelbilder werden in Listen nicht angezeigt. Gut für kleine Bildschirme.';

  @override
  String get privacyAndDiagnostics => 'Datenschutz & Diagnose';

  @override
  String get welcomeBack => 'Willkommen zurück.';

  @override
  String get splashWarmingUp => 'Bitte warten, während die App startet...';

  @override
  String get highQualityAudio => 'High Quality Audio';

  @override
  String get errorUnexpected => 'Unerwarteter Fehler';

  @override
  String get errorDatabase => 'Datenbankfehler';

  @override
  String get errorFile => 'Dateifehler';

  @override
  String get errorNetwork => 'Netzwerkfehler';

  @override
  String get errorRemote => 'Remote-Fehler';

  @override
  String get errorPlayback => 'Wiedergabefehler';

  @override
  String get errorValidation => 'Validierungsfehler';

  @override
  String get errorNotFound => 'Nicht gefunden';

  @override
  String get sort => 'Sortieren';

  @override
  String get privacyPolicyTitle => 'Datenschutzerklärung & Datenrechte';

  @override
  String get privacyPolicySubtitle =>
      'DSGVO-, CCPA-Hinweise & Offline-Datenrechte anzeigen';

  @override
  String get privacyPolicyOfflineTitle =>
      'Ihr Datenschutz & Offline-First-Design';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audio ist als Offline-Musikplayer konzipiert. Ihre Medienbibliothek, Wiedergabezahlen, Wiedergabelisten und Einstellungen werden lokal auf Ihrem Gerät in einer verschlüsselten SQLite-Datenbank gespeichert.';

  @override
  String get privacyPolicyGdprTitle => 'DSGVO- & CCPA-Konformität';

  @override
  String get privacyPolicyGdprBody =>
      '• Dateneigentum: Wir verkaufen, vermieten oder monetarisieren keine Benutzerdaten.\n• Telemetrie & Absturzberichte: Diagnostische Absturzberichte über Firebase Crashlytics sind strikt opt-in/opt-out. Sie können diese Einstellung jederzeit unter Einstellungen > Datenschutz & Diagnose ändern.\n• Recht auf Löschung: Das Löschen lokaler App-Daten löscht gespeicherte Mediendateien und zwischengespeicherte Daten sofort von Ihrem Gerät, während \"Download-Cache leeren\" in den Einstellungen Download-Dateieinträge aus der Datenbank entfernt.';

  @override
  String get privacyPolicySafeHarborTitle =>
      'Urheberrechtlicher Safe Harbor & Remote-Sync-Bedingungen';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audio ist ein Client-Medienplayer. Remote-Verbindungsfunktionen (SFTP, Subsonic, Plex) sind ausschließlich für das Streaming und die Verwaltung Ihrer privaten Heimserver (NAS) und rechtmäßig erworbenen Medienbibliotheken konzipiert. Ember Audio hostet, indiziert oder verbreitet keine urheberrechtlich geschützten Inhalte.';

  @override
  String get privacyPolicyThirdPartyTitle =>
      'Dienste von Drittanbietern & Metadaten';

  @override
  String get privacyPolicyThirdPartyBody =>
      'Künstler- und Album-Metadatenabfragen werden über autorisierte öffentliche REST-APIs (MusicBrainz & Cover Art Archive) verarbeitet. MetaBrainz Foundation-Marken und offene Metadaten werden unter CC0 / Creative Commons-Lizenzen gutgeschrieben.';

  @override
  String get aboutAndLegalTitle => 'Über Ember & Marken';

  @override
  String get aboutAndLegalSubtitle =>
      'Datenquellen, Markenhinweise & Open-Source-Lizenzen';

  @override
  String get aboutMetadataCreditsTitle => 'Musik-Metadaten & Datenquellen';

  @override
  String get aboutMetadataCreditsBody =>
      'Künstler-, Album- und Titel-Metadaten bereitgestellt von MusicBrainz / MetaBrainz Foundation unter Creative Commons CC0-Lizenzen.';

  @override
  String get aboutTrademarkNoticesTitle => 'Markenhinweise';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlay ist eine Marke von Apple Inc., eingetragen in den USA und anderen Ländern.\n• Android Auto ist eine Marke von Google LLC.\n• MusicBrainz und MetaBrainz sind eingetragene Marken der MetaBrainz Foundation Inc.\n• FFmpeg ist eine Marke von Fabrice Bellard, dem Urheber des FFmpeg-Projekts.';

  @override
  String get openSourceLicenses => 'Open-Source-Lizenzen';

  @override
  String get remoteServerNotice =>
      'Hinweis: Remote-Verbindungen (SFTP, Subsonic, Plex) sind ausschließlich für das Streaming von Ihren privaten Heimservern (NAS) und autorisierten Medienbibliotheken bestimmt.';

  @override
  String get importTracksPromptTitle => 'Titel in Bibliothek importieren?';

  @override
  String get importTracksPromptBody =>
      'Möchten Sie alle gefundenen Titel von diesem Remote-Server in Ihre Bibliothek importieren?';

  @override
  String get importTracksButton => 'Titel importieren';

  @override
  String get importTracksNotNow => 'Jetzt nicht';

  @override
  String get importFoundTracks => 'Gefundene Titel importieren';

  @override
  String tracksImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel erfolgreich importiert',
      one: '1 Titel erfolgreich importiert',
    );
    return '$_temp0';
  }

  @override
  String get remoteImports => 'Importe';

  @override
  String get noImports => 'Noch keine Importe';

  @override
  String get clearImportHistory => 'Abgeschlossene Importe löschen';

  @override
  String importProgress(int processed, int total) {
    return '$processed von $total Titeln importiert';
  }

  @override
  String get importingServer => 'Server wird indiziert...';

  @override
  String importErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fehler',
      one: '1 Fehler',
    );
    return '$_temp0';
  }

  @override
  String get viewImportProgress => 'Fortschritt anzeigen';

  @override
  String importStarted(String serverName) {
    return 'Import gestartet für $serverName';
  }

  @override
  String get resumeImport => 'Import fortsetzen';

  @override
  String get importCancelled => 'Import abgebrochen';

  @override
  String get skippingExistingTracks =>
      'Bereits importierte Titel werden übersprungen...';

  @override
  String get unsubscribePodcast => 'Podcast abbestellen';

  @override
  String confirmUnsubscribePodcast(String title) {
    return 'Möchten Sie \"$title\" wirklich abbestellen?';
  }

  @override
  String get unsubscribe => 'Abbestellen';

  @override
  String get deleteDownload => 'Download löschen';

  @override
  String get markAsPlayed => 'Als abgespielt markieren';

  @override
  String get unhide => 'Einblenden';

  @override
  String get unsubscribeRssFeed => 'RSS-Feed abbestellen';

  @override
  String get sortEpisodes => 'Episoden sortieren';

  @override
  String get sortNewestFirst => 'Neueste zuerst';

  @override
  String get sortOldestFirst => 'Älteste zuerst';

  @override
  String get noEpisodesInFeed => 'Keine Episoden in diesem RSS-Feed gefunden.';

  @override
  String get addRssPodcastFeed => 'RSS-Podcast-Feed hinzufügen';

  @override
  String get enterRssFeedUrlDescription =>
      'Geben Sie eine RSS-Feed-URL ein, um einen Podcast-Kanal zu abonnieren:';

  @override
  String get feedUrl => 'Feed-URL';

  @override
  String get orPickPopularFeed => 'Oder wählen Sie einen beliebten Feed:';

  @override
  String get subscribe => 'Abonnieren';

  @override
  String get playLatestEpisode => 'Neueste Episode abspielen';

  @override
  String get addRssFeed => 'RSS-Feed hinzufügen';

  @override
  String get noRssFeedsSubscribed => 'Keine RSS-Feeds abonniert';

  @override
  String get subscribeRssFeedsDescription =>
      'Abonnieren Sie Podcast-RSS-Feeds, um Episoden direkt in Ember Audio zu streamen.';

  @override
  String get subscribedPodcasts => 'Abonnierte Podcasts';

  @override
  String subscribedPodcastsCount(int count) {
    return 'Abonnierte Podcasts ($count)';
  }

  @override
  String get refreshAllFeeds => 'Alle Feeds aktualisieren';

  @override
  String get podcast => 'Podcast';

  @override
  String episodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Episoden',
      one: '1 Episode',
    );
    return '$_temp0';
  }

  @override
  String get episodes => 'Episoden';

  @override
  String get rssCheckNewEpisodes => 'Im Hintergrund nach neuen Episoden suchen';

  @override
  String get rssCheckNewEpisodesDesc =>
      'Abonnierte Feeds regelmäßig im Hintergrund auf neue Episoden überprüfen';

  @override
  String get rssCheckFrequency => 'Prüfhäufigkeit';

  @override
  String get rssCheckFrequencyDesc =>
      'Wie oft im Hintergrund nach neuen Episoden gesucht werden soll';

  @override
  String get rssInterval15Min => '15 Min.';

  @override
  String get rssInterval30Min => '30 Min.';

  @override
  String get rssInterval1Hour => '1 Stunde';

  @override
  String get rssInterval4Hours => '4 Stunden';

  @override
  String get rssInterval6Hours => '6 Stunden';

  @override
  String get rssInterval12Hours => '12 Stunden';

  @override
  String get rssIntervalOncePerDay => 'Einmal täglich';

  @override
  String get rssShowNotification =>
      'Benachrichtigung bei neuen Episoden anzeigen';

  @override
  String get rssShowNotificationDesc =>
      'Benachrichtigen, wenn eine neue Episode in einem abonnierten Feed veröffentlicht wird';

  @override
  String get rssAutoDownload => 'Neue Episoden automatisch herunterladen';

  @override
  String get rssAutoDownloadDesc =>
      'Audiodateien für neue Episoden herunterladen, wenn sie in abonnierten Feeds gefunden werden';

  @override
  String get deleteCompletedPodcastDownloads =>
      'Abgespielte Podcast-Episoden löschen';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      'Lokale Audiodateien nach dem Abspielen vom Gerät entfernen; Episoden bleiben zum Streamen im Feed.';

  @override
  String get lyrics => 'Songtext';

  @override
  String get lyricsSynced => 'Synchronisiert';

  @override
  String get lyricsUnsynced => 'Nicht synchronisiert';

  @override
  String get noLyricsFound => 'Kein Songtext gefunden';

  @override
  String get selectLrcFile => '.lrc-Datei auswählen';

  @override
  String get backToPlayer => 'Zurück zum Player';

  @override
  String get setLyricsManually => 'Songtext manuell festlegen';

  @override
  String get setLyricsFile =>
      'Songtext-Datei festlegen (Synchronisiert/Nicht synchronisiert *.lrc)';

  @override
  String get lyricsFileLoadedSuccess => 'Songtext-Datei erfolgreich geladen';

  @override
  String failedToLoadLyrics(String error) {
    return 'Fehler beim Laden des Songtexts: $error';
  }

  @override
  String get assignLyricsToTrack => 'Songtext einem Titel zuweisen';

  @override
  String get searchTracksHint => 'Titel suchen...';

  @override
  String lyricsAssignedToTrack(String title) {
    return 'Songtext zugewiesen an \"$title\"';
  }

  @override
  String failedToAssignLyrics(String error) {
    return 'Fehler beim Zuweisen des Songtexts: $error';
  }

  @override
  String failedToLoadTracks(String error) {
    return 'Fehler beim Laden der Titel: $error';
  }

  @override
  String get unexpectedErrorOccurred =>
      'Ein unerwarteter Fehler ist aufgetreten';

  @override
  String get lyricsSavedSuccess => 'Songtext erfolgreich gespeichert';

  @override
  String failedToSaveLyrics(String error) {
    return 'Fehler beim Speichern des Songtexts: $error';
  }

  @override
  String editLyricsTitle(String title) {
    return 'Songtext bearbeiten - $title';
  }

  @override
  String get addLyricLine => 'Songtext-Zeile hinzufügen';

  @override
  String get saveLyrics => 'Songtext speichern';

  @override
  String get setCurrentScrubberTime => 'Aktuelle Abspielzeit übernehmen';

  @override
  String get lyricLineTextHint => 'Songtext-Zeile...';

  @override
  String get deleteLine => 'Zeile löschen';

  @override
  String get notAvailableOffline => 'Offline nicht verfügbar';

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '1 Titel',
    );
    return '$_temp0';
  }

  @override
  String get selectTrackToAssignLyrics =>
      'Wählen Sie einen Titel aus, um diesen Songtext zuzuweisen';

  @override
  String get justNow => 'Gerade eben';

  @override
  String minutesAgo(int count) {
    return 'vor $count Min.';
  }

  @override
  String hoursAgo(int count) {
    return 'vor $count Std.';
  }

  @override
  String get yesterday => 'Gestern';

  @override
  String get offloadUnusedDownloads => 'Ungenutzte Downloads auslagern';

  @override
  String get offloadUnusedDownloadsSubtitle =>
      'Heruntergeladene Titel und Podcasts automatisch auslagern, wenn sie länger nicht gehört wurden';

  @override
  String get libraryGrouping => 'Mediathek-Gruppierung';

  @override
  String get libraryGroupingSubtitle =>
      'Interpreten in der Mediathek nach Titel-Künstler oder Album-Künstler gruppieren';

  @override
  String get libraryGroupArtist => 'Künstler';

  @override
  String get libraryGroupAlbumArtist => 'Album-Künstler';

  @override
  String get offloadNever => 'Nie';

  @override
  String get offload1Week => '1 Woche';

  @override
  String get offload1Month => '1 Monat';

  @override
  String get offload6Months => '6 Monate';

  @override
  String get offload1Year => '1+ Jahre';

  @override
  String get viewTrash => 'Papierkorb anzeigen';

  @override
  String get viewTrashSubtitle =>
      'Zur Löschung markierte Titel anzeigen und verwalten';

  @override
  String get restore => 'Wiederherstellen';

  @override
  String get restoreTracks => 'Titel wiederherstellen';

  @override
  String restoredTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel wiederhergestellt',
      one: '1 Titel wiederhergestellt',
    );
    return '$_temp0';
  }

  @override
  String get deletePermanently => 'Endgültig löschen';

  @override
  String get trashEmpty => 'Papierkorb ist leer';

  @override
  String get trashEmptySubtitle =>
      'Im Papierkorb befindliche Titel verbleiben hier für 7 Tage vor der endgültigen Löschung';

  @override
  String trashDaysRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Tage',
      one: 'Noch 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String trashHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Stunden',
      one: 'Noch 1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String trashMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Minuten',
      one: 'Noch 1 Minute',
    );
    return '$_temp0';
  }

  @override
  String get trashDeletingSoon => 'Wird bald gelöscht';

  @override
  String get showcaseSkip => 'Überspringen';

  @override
  String get showcaseNext => 'Weiter';

  @override
  String get showcaseLibraryTabsDesc =>
      'Wechseln Sie zwischen Titeln, Alben, Interpreten und Genres.';

  @override
  String get showcaseFilterDesc =>
      'Filtern Sie die Mediathek nach Albumtitel, Interpret oder Tags.';

  @override
  String get showcaseLibraryMixtapeDesc =>
      'Starten Sie eine gemeinsame Mixtape-Sitzung oder treten Sie ihr bei, um die Wiedergabe mit Freunden zu synchronisieren.';

  @override
  String get showcaseImportMediaDesc =>
      'Scannen Sie Geräteordner oder Remote-Server, um Audiodateien hinzuzufügen.';

  @override
  String get showcaseSearchDesc =>
      'Durchsuchen Sie Titel, Alben und Interpreten in Ihrer gesamten Musiksammlung.';

  @override
  String get showcaseArtistHeaderDesc =>
      'Alle Künstlertitel abspielen, Diskografie mischen oder Details bearbeiten.';

  @override
  String get showcaseArtistAlbumsFilterDesc =>
      'Alben des Interpreten schnell filtern.';

  @override
  String get showcaseAlbumHeaderDesc =>
      'Alle Albumtitel abspielen, mischen oder Metadaten-Tags bearbeiten.';

  @override
  String get showcaseAlbumTracksFilterDesc =>
      'Titel in diesem Album schnell filtern.';

  @override
  String get showcaseTrashDesc =>
      'Wählen Sie gelöschte Titel aus, um sie wiederherzustellen oder endgültig zu löschen.';

  @override
  String get showcasePlaylistsAddDesc =>
      'Erstellen Sie Standard-Playlists oder KI-generierte Stimmungs-Playlists.';

  @override
  String get showcasePlaylistHeaderDesc =>
      'Spielen, mischen, benennen oder exportieren Sie Ihre Playlist.';

  @override
  String get showcasePlaylistFilterDesc =>
      'Suchen und sortieren Sie Titel innerhalb dieser Playlist.';

  @override
  String get showcaseNowPlayingScrubberDesc =>
      'Wiedergabeposition anpassen und Titeldauer-Fortschritt anzeigen.';

  @override
  String get showcaseNowPlayingControlsDesc =>
      'Wiedergabe, Pause, Titel überspringen und Zufallswiedergabe oder Wiederholung steuern.';

  @override
  String get showcaseNowPlayingQueueDesc =>
      'Öffnen Sie die Wiedergabewarteschlange, um anstehende Titel zu verwalten.';

  @override
  String get showcaseNowPlayingLyricsDesc =>
      'Synchronisierte Songtexte oder Notizen zu Podcast-Episoden ein- und ausschalten.';

  @override
  String get showcaseNowPlayingSleepTimerDesc =>
      'Stellen Sie einen Schlummermodus ein, um die Wiedergabe nach einer bestimmten Zeit oder am Ende des Titels zu pausieren.';

  @override
  String get showcaseLrcTrackPickerDesc =>
      'Wählen Sie einen Titel aus der Mediathek aus, um diese LRC-Liedtextdatei zuzuordnen.';

  @override
  String get showcaseLyricsSaveDesc =>
      'Synchronisierte LRC-Zeitstempel in Audio-Tags oder Datei speichern.';

  @override
  String get showcaseLyricsWaveformDesc =>
      'Scrollen Sie durch die Audiowellenform für präzise Zeitstempel-Anpassungen.';

  @override
  String get showcaseLyricsLinesDesc =>
      'Tippen Sie auf Zeilen, um Liedtexte in Echtzeit mit der Audiowiedergabe zu synchronisieren.';

  @override
  String get showcaseRemoteAddServerDesc =>
      'Neue WebDAV-, Subsonic- oder Plex-Streaming-Server hinzufügen.';

  @override
  String get showcaseRemoteServersDesc =>
      'Durchsuchen Sie Remote-Musikbibliotheken, streamen Sie Audio oder laden Sie Titel herunter.';

  @override
  String get showcaseRemoteServerTypeDesc =>
      'Wählen Sie das Serverprotokoll: SFTP für direkten SSH-Dateizugriff, Subsonic oder Plex.';

  @override
  String get showcaseRemoteBrowsePathDesc =>
      'Aktueller Remote-Verzeichnispfad und Servername.';

  @override
  String get showcaseRemoteBrowseActionsDesc =>
      'Remote-Audiodateien in die Mediathek importieren oder aktive Downloads anzeigen.';

  @override
  String get showcaseRemoteDownloadsDesc =>
      'Aktive, wartende, fehlgeschlagene und abgeschlossene Downloads überwachen.';

  @override
  String get showcaseRemoteImportsDesc =>
      'Hintergrundsynchronisierung, Metadaten-Extraktion und Titelindexierung verfolgen.';

  @override
  String get showcaseRssFeedHeaderDesc =>
      'Podcast-Details anzeigen, neueste Folge abspielen oder Metadaten aktualisieren.';

  @override
  String get showcaseRssFeedSearchDesc =>
      'Episodentitel durchsuchen und nach Veröffentlichungsdatum sortieren.';

  @override
  String get showcaseAppearanceThemeDesc =>
      'Wählen Sie zwischen dynamischem Systemdesign, Hellmodus oder Dunkelmodus.';

  @override
  String get showcaseAppearanceLayoutDesc =>
      'Wechseln Sie zwischen kompakter Listenansicht und Kachelraster.';

  @override
  String get showcaseColorSchemeDesc =>
      'Wählen Sie eine Akzentfarbpalette für die gesamte Ember Audio-Benutzeroberfläche.';

  @override
  String get showcaseVisualizerStyleDesc =>
      'Wählen Sie den Visualisierungsstil: Balken, Wellenform, Kreis oder Albumcover-Balken.';

  @override
  String get showcasePlaybackQualityDesc =>
      'Legen Sie die Standard-Streaming-Qualität für die Remote-Wiedergabe fest.';

  @override
  String get showcasePlaybackBehaviorDesc =>
      'Aktivieren Sie die nahtlose Wiedergabefortsetzung und Überblendungen.';

  @override
  String get showcaseDownloadsQualityDesc =>
      'Audioformat und Bitrate für die Offline-Speicherung auswählen.';

  @override
  String get showcaseDownloadsConcurrencyDesc =>
      'Parallele Downloads begrenzen, um Bandbreite und Akku zu schonen.';

  @override
  String get showcaseRssAutoCheckDesc =>
      'Abonnierte Podcast-Feeds im Hintergrund automatisch auf neue Episoden prüfen.';

  @override
  String get showcaseRssAutoDownloadDesc =>
      'Neue Episoden bei Veröffentlichung automatisch herunterladen.';

  @override
  String get showcaseOffloadDownloadsDesc =>
      'Nicht gehörte Downloads automatisch entfernen, um Speicherplatz freizugeben.';

  @override
  String get showcaseTrashBinDesc =>
      'Gelöschte Titel verwalten, wiederherstellen oder Papierkorb leeren.';

  @override
  String get showcaseCrashReportingDesc =>
      'Anonyme Fehler- und Diagnoseberichte ein- oder ausschalten.';

  @override
  String get showcaseMixtapeHostDesc =>
      'Starten Sie eine gemeinsame Hörsitzung, um Musik zu übertragen und die Wiedergabe mit Freunden zu synchronisieren.';

  @override
  String get showcaseMixtapeJoinDesc =>
      'Treten Sie einer aktiven Mixtape-Sitzung über einen 6-stelligen PIN-Code oder QR-Code bei, um gemeinsam in Echtzeit zu hören.';

  @override
  String get showcaseEqualizerEnableDesc =>
      'Aktivieren oder deaktivieren Sie die benutzerdefinierte Audio-Entzerrung und DSP-Klangverarbeitung.';

  @override
  String get showcaseEqualizerPresetsDesc =>
      'Wählen Sie aus abgestimmten Voreinstellungen wie Bass Boost, Vokal oder Rock, oder speichern Sie ein eigenes Profil.';

  @override
  String get showcaseEqualizerBandsDesc =>
      'Stellen Sie die einzelnen Frequenzregler fein ein, um den Klang genau nach Ihren Vorlieben zu formen.';

  @override
  String get showcaseScrobblingLastFmDesc =>
      'Verbinden Sie Ihr Last.fm-Konto, um gehörte Titel automatisch zu protokollieren und den Verlauf zu synchronisieren.';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      'Geben Sie Ihr ListenBrainz-Benutzertoken ein, um offene Hörerdaten zu teilen und Musikstatistiken zu entdecken.';

  @override
  String get showcaseNowPlayingSpeedDesc =>
      'Passen Sie die Audiowiedergabegeschwindigkeit von 0,5x bis 2,0x an.';

  @override
  String get showcaseAppearanceDensityDesc =>
      'Passen Sie Informationsdichte und visuelle Abstände in Listen und Steuerelementen an.';

  @override
  String get showcasePlaybackCrossfadeDesc =>
      'Aktivieren Sie weiche Überblendungen zwischen nacheinander abgespielten Titeln.';

  @override
  String get showcasePlaybackNormalizeDesc =>
      'Passen Sie Lautstärken automatisch an, um abrupte Lautstärkesprünge zwischen Alben zu vermeiden.';

  @override
  String get showcasePlaybackMoodPlaylistDesc =>
      'Dynamische Stimmungs-Playlists automatisch aktualisieren, wenn sich Ihre Hörgewohnheiten ändern.';

  @override
  String get showcasePlaybackOfflineOnlyDesc =>
      'Audiowiedergabe ohne WLAN-Verbindung auf lokal heruntergeladene Titel beschränken.';

  @override
  String get showcasePlaybackEqualizerDesc =>
      'Grafischen Equalizer öffnen, um Frequenzen, Voreinstellungen und Bassverstärkung anzupassen.';

  @override
  String get showcaseDownloadsWifiOnlyDesc =>
      'Sparen Sie Mobilfunkdaten, indem Downloads und Aktualisierungsprüfungen nur über WLAN erfolgen.';

  @override
  String get showcaseDownloadsNotificationsDesc =>
      'Benachrichtigungen oder Live-Aktivitäten über den Download-Fortschritt erhalten.';

  @override
  String get showcaseDownloadsIncompatibleDesc =>
      'Vom Player nicht unterstützte Mediendateien beim Server-Browsing automatisch ausblenden.';

  @override
  String get showcaseDownloadsDeleteCompletedDesc =>
      'Heruntergeladene Podcast-Episoden nach dem vollständigen Anhören automatisch löschen.';

  @override
  String get showcaseDownloadsClearCacheDesc =>
      'Zwischengespeicherte und abgeschlossene Audio-Downloads löschen, um Gerätespeicher freizugeben.';

  @override
  String get showcaseRssFrequencyDesc =>
      'Legen Sie fest, wie oft die App Podcast-Feeds auf neue Episoden überprüft.';

  @override
  String get showcaseRssNotificationDesc =>
      'Systembenachrichtigungen erhalten, sobald neue Podcast-Episoden verfügbar sind.';

  @override
  String get showcaseLibraryGroupingDesc =>
      'Wählen Sie, ob Interpreten primär nach Titel-Interpret oder Album-Interpret gruppiert werden.';

  @override
  String get showcaseRegenerateThumbnailsDesc =>
      'Alle zwischengespeicherten Album-Cover-Thumbnails neu erstellen, um die Ladeleistung zu optimieren.';

  @override
  String get showcasePrivacyPolicyDesc =>
      'Lesen Sie unsere Datenschutzerklärung und Informationen zu Ihrer Datensicherheit.';

  @override
  String get showcaseTermsOfUseDesc =>
      'Standard-Endbenutzer-Lizenzvertrag (EULA) von Apple und rechtliche Bedingungen anzeigen.';

  @override
  String get showcaseAboutLegalDesc =>
      'App-Version, Open-Source-Lizenzen und rechtliche Hinweise einsehen.';

  @override
  String get showcaseExportDiagnosticsDesc =>
      'Diagnoseprotokolle und Gerätestatus exportieren, um bei der Fehlerbehebung zu helfen.';

  @override
  String get showcaseResetToursDesc =>
      'Alle Einführungstouren zurücksetzen, um die Funktionsanleitungen erneut anzuzeigen.';

  @override
  String get showcaseScrobblePrefsDesc =>
      'Scrobbling-Einstellungen für Podcasts verwalten und Scrobbling auf WLAN beschränken.';

  @override
  String get showcaseScrobbleQueueDesc =>
      'Ausstehende Scrobbles anzeigen und sofort mit dem Server synchronisieren.';

  @override
  String get showcaseEqualizerToneDesc =>
      'Verstärken Sie den Bass oder heben Sie Höhen mit separaten Klangreglern hervor.';

  @override
  String get showcaseMiniPlayerFavoriteDesc =>
      'Tippen Sie auf das Herzsymbol, um diesen Titel schnell zu Ihren Favoriten hinzuzufügen oder daraus zu entfernen.';

  @override
  String get showcaseAlbumFavoriteDesc =>
      'Tippen Sie auf das Herzsymbol, um dieses Album schnell zu Ihren Favoriten hinzuzufügen oder daraus zu entfernen.';

  @override
  String get resetFeatureTours => 'Feature-Touren zurücksetzen';

  @override
  String get resetFeatureToursSubtitle =>
      'Interaktive Einführungen auf allen Seiten wieder aktivieren';

  @override
  String get featureToursResetSuccess =>
      'Feature-Touren zurückgesetzt. Sie werden auf jeder Seite erneut angezeigt.';

  @override
  String get pauseEpisode => 'Episode pausieren';

  @override
  String noEpisodesMatching(String query) {
    return 'Keine Episoden für \"$query\" gefunden';
  }

  @override
  String podcastEpisodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Episoden',
      one: '1 Episode',
    );
    return '$_temp0';
  }

  @override
  String get pullDownToRefreshFeed =>
      'Zum Aktualisieren des Feeds nach unten ziehen';

  @override
  String get episodeDescription => 'Episodenbeschreibung';

  @override
  String get noDescriptionAvailable =>
      'Keine Beschreibung für diese Episode verfügbar.';

  @override
  String get enableNotifications => 'Benachrichtigungen aktivieren';

  @override
  String get disableNotifications => 'Benachrichtigungen deaktivieren';

  @override
  String get enableAutoDownload => 'Automatisches Herunterladen aktivieren';

  @override
  String get disableAutoDownload => 'Automatisches Herunterladen deaktivieren';

  @override
  String get viewDescription => 'Beschreibung anzeigen';

  @override
  String get viewDownloaded => 'Heruntergeladene anzeigen';

  @override
  String get viewAll => 'Alle anzeigen';

  @override
  String get downloaded => 'Heruntergeladen';

  @override
  String get noDownloadedEpisodes => 'Keine heruntergeladenen Episoden';

  @override
  String get proUnlockedTitle =>
      '🔥 Willkommen bei Ember Pro! Cloud Mixtapes freigeschaltet.';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated =>
      'Alle Premium-Funktionen sind jetzt freigeschaltet. Jamme mit Freunden über die Cloud!';

  @override
  String get proPaywallHeadline => 'Hoste Cloud Mixtapes\nvon überall';

  @override
  String get proPaywallSubheadline =>
      'Gemeinsam Musik hören über WLAN und Mobilfunk ohne jegliche Konfiguration.';

  @override
  String get proFeatureCrossNetworkRelayTitle => 'Netzwerkübergreifendes Relay';

  @override
  String get proFeatureCrossNetworkRelayDesc =>
      'Gäste treten sofort mit einem 6-stelligen Raumcode aus jedem Netzwerk bei.';

  @override
  String get proFeatureSyncPlaybackTitle =>
      'Synchronisierte Wiedergabe unter 50 ms';

  @override
  String get proFeatureSyncPlaybackDesc =>
      'Unterstützt durch Cloudflare Durable Objects für verzögerungsfreie Warteschlange & Abstimmungen.';

  @override
  String get proFeatureArtworkStreamingTitle => 'Live-Cover-Streaming';

  @override
  String get proFeatureArtworkStreamingDesc =>
      'Kodiert und überträgt automatisch hochauflösende Album-Thumbnails an Gäste.';

  @override
  String get proFeatureUnlimitedFriendsTitle => 'Unbegrenzt viele Freunde';

  @override
  String get proFeatureUnlimitedFriendsDesc =>
      'Nur der Host benötigt Pro — alle deine Freunde treten kostenlos bei.';

  @override
  String get proPlanAnnual => 'Jährlich';

  @override
  String get proPlanAnnualBadge => 'BESTER WERT • 68% SPAREN';

  @override
  String get proPlanMonthly => 'Monatlich';

  @override
  String get proPlanMonthlyBadge => '30% SPAREN';

  @override
  String get proPlanWeekly => 'Wöchentlich';

  @override
  String get proPlanWeeklySubtitle => 'Flexibel, jederzeit kündbar';

  @override
  String get proConnectingToStore =>
      'Verbindung zum Store... (StoreKit IAP in App Store Connect konfigurieren)';

  @override
  String get proContinueButton => 'Weiter mit Ember Pro';

  @override
  String get restorePurchases => 'Käufe wiederherstellen';

  @override
  String get notNow => 'Jetzt nicht';

  @override
  String get proSubscriptionDisclaimer =>
      'Abonnement verlängert sich automatisch. Jederzeit in den Einstellungen des Apple App Store oder Google Play kündbar.';

  @override
  String get termsOfUseEula => 'Nutzungsbedingungen (EULA)';

  @override
  String get cloudRelayServer => 'Cloud-Relay-Server';

  @override
  String get cloudRelayServerNotice =>
      'Das offizielle Relay (api.emberaud.io) erfordert ein Ember Pro-Abonnement. Wenn du deinen eigenen Server auf Cloudflare oder einem VPS betreibst, trage deine Domain hier ein.';

  @override
  String get customServerDomain => 'Eigene Server-Domain';

  @override
  String get customServerDomainHint => 'z.B. mixtape.deinedomain.de';

  @override
  String get resetToDefault => 'Auf Standard zurücksetzen';

  @override
  String get mixtapeSessions => 'Mixtape-Sessions';

  @override
  String get collaborativeListening => 'Gemeinsam hören';

  @override
  String get collaborativeListeningSubtitle =>
      'Gemeinsam hören über Cloud oder lokales WLAN ganz ohne Account.';

  @override
  String get startMixtape => 'Mixtape starten';

  @override
  String get startMixtapeSubtitle =>
      'Wiedergabe hosten und Freunde Titel einreihen & abstimmen lassen';

  @override
  String get hostDisplayName => 'Host-Anzeigename';

  @override
  String get hostDisplayNameHint => 'z.B. Alex';

  @override
  String get cloud => 'Cloud';

  @override
  String get selfHostedBadge => 'SELF-HOSTED';

  @override
  String get localWiFi => 'Lokales WLAN';

  @override
  String get startMixtapeButton => 'Mixtape starten';

  @override
  String get joinMixtape => 'Mixtape beitreten';

  @override
  String get joinMixtapeSubtitle =>
      'Mit einer Session in der Nähe verbinden oder PIN eingeben';

  @override
  String get findAndJoinSessions => 'Sessions finden & beitreten';

  @override
  String addedToMixtapeTrack(String title) {
    return 'Zu Mixtape hinzugefügt: $title';
  }

  @override
  String get typeAboveToSearchHost =>
      'Oben tippen, um Host-Mediathek zu durchsuchen';

  @override
  String noTracksFoundMatching(String query) {
    return 'Keine Titel gefunden für \"$query\"';
  }

  @override
  String get changeYourNickname => 'Spitznamen ändern';

  @override
  String get nickname => 'Spitzname';

  @override
  String get enterYourNickname => 'Spitznamen eingeben';

  @override
  String get mixtapeSession => 'Mixtape-Session';

  @override
  String get notConnectedToMixtape =>
      'Nicht mit einer Mixtape-Session verbunden';

  @override
  String hostMixtapeTitle(String nickname) {
    return '${nickname}s Mixtape';
  }

  @override
  String get searchHostLibraryAndAdd =>
      'Host-Mediathek durchsuchen & Titel hinzufügen';

  @override
  String get nowPlayingOnHost => 'LÄUFT AUF DEM HOST';

  @override
  String get noTrackPlaying => 'Kein Titel wird abgespielt';

  @override
  String get waitingForHostMusic => 'Warten auf Musik vom Host...';

  @override
  String get yourIdentity => 'DEINE IDENTITÄT';

  @override
  String get nameLockedByHost => 'Name vom Host gesperrt';

  @override
  String get locked => 'Gesperrt';

  @override
  String get rename => 'Umbenennen';

  @override
  String get lockedByHost => 'Vom Host gesperrt';

  @override
  String participantsHeaderCount(int count) {
    return 'TEILNEHMER ($count)';
  }

  @override
  String get youBadge => 'Du';

  @override
  String get hostBadge => 'Host';

  @override
  String get renameYourself => 'Dich umbenennen';

  @override
  String get leaveMixtape => 'Mixtape verlassen';

  @override
  String get manageGuest => 'Gast verwalten';

  @override
  String get guestNickname => 'Gast-Spitzname';

  @override
  String get enterNewNickname => 'Neuen Spitznamen eingeben';

  @override
  String get lockName => 'Namen sperren';

  @override
  String get preventGuestRenaming =>
      'Verhindern, dass sich der Gast selbst umbenennt';

  @override
  String get mixtapeHost => 'Mixtape-Host';

  @override
  String get noActiveHostSession => 'Keine aktive Host-Session';

  @override
  String get cloudHostingBadge => 'CLOUD-HOSTING';

  @override
  String get hostingBadge => 'HOSTING';

  @override
  String get roomCodeHeader => 'RAUMCODE';

  @override
  String get roomPinHeader => 'RAUM-PIN';

  @override
  String get copyCode => 'Code kopieren';

  @override
  String get copyPin => 'PIN kopieren';

  @override
  String get roomCodeCopied => 'Raumcode in Zwischenablage kopiert';

  @override
  String get roomPinCopied => 'Raum-PIN in Zwischenablage kopiert';

  @override
  String get scanToJoinCloud =>
      'Scannen oder Link öffnen, um von überall beizutreten';

  @override
  String get scanToJoinLocal =>
      'Mit Ember Audio scannen, um der Session beizutreten';

  @override
  String get directJoinLink => 'Direkter Beitrittslink';

  @override
  String get webCompanion => 'Web-Begleiter';

  @override
  String get copyLink => 'Link kopieren';

  @override
  String get joinLinkCopied => 'Beitrittslink kopiert';

  @override
  String get sessionPermissions => 'SESSION-BERECHTIGUNGEN';

  @override
  String get guestPlaybackControls => 'Wiedergabesteuerung für Gäste';

  @override
  String get allowGuestsToControlPlayback =>
      'Gästen erlauben, Titel zu pausieren, abzuspielen und zu überspringen';

  @override
  String get queueReordering => 'Warteschlangen-Umsortierung';

  @override
  String get allowGuestsToReorderQueue =>
      'Gästen erlauben, die Abspielreihenfolge zu ändern';

  @override
  String get guestTrackSubmissions => 'Titeleinsendungen von Gästen';

  @override
  String get allowGuestsToSubmitTracks =>
      'Gästen erlauben, Titel zu suchen und hinzuzufügen';

  @override
  String get nameLocked => 'Name gesperrt';

  @override
  String get unlockGuestName => 'Gastnamen entsperren';

  @override
  String get lockGuestName => 'Gastnamen sperren';

  @override
  String get renameGuest => 'Gast umbenennen';

  @override
  String get removeParticipant => 'Teilnehmer entfernen';

  @override
  String get endMixtapeSession => 'Mixtape-Session beenden';

  @override
  String get invalidMixtapeQrCode => 'Ungültiger Mixtape-QR-Code';

  @override
  String get cloudCodeTab => 'Cloud-Code';

  @override
  String get nearbyWifiTab => 'WLAN in der Nähe';

  @override
  String get manualIpTab => 'Manuelle IP';

  @override
  String get yourNicknameOptional => 'Dein Spitzname (Optional)';

  @override
  String get nicknameNatoHint => 'Standardmäßig NATO-Buchstabe (z.B. Alfa)';

  @override
  String get scanQrCodeToJoin => 'QR-Code scannen zum Beitreten';

  @override
  String get cloudRoomCodeHeader => 'CLOUD-RAUMCODE';

  @override
  String get enterRoomCodePrompt =>
      'Gib den 6-stelligen Raumcode des Hosts ein.';

  @override
  String get sixLetterRoomCode => '6-stelliger Raumcode';

  @override
  String get pleaseEnterValidRoomCode =>
      'Bitte gib einen gültigen 6-stelligen Raumcode ein';

  @override
  String get joinCloudMixtape => 'Cloud-Mixtape beitreten';

  @override
  String get scanningLocalWifiForMixtapes =>
      'Lokales WLAN nach Mixtapes durchsuchen...';

  @override
  String get foundSessionsHeader => 'GEFUNDENE SESSIONS';

  @override
  String get directWifiHeader => 'DIREKTE WLAN-VERBINDUNG';

  @override
  String get hostIpAddress => 'Host-IP-Adresse';

  @override
  String get hostIpHint => 'z.B. 192.168.1.45';

  @override
  String get fourDigitRoomPin => '4-stellige Raum-PIN';

  @override
  String get roomPinHint => 'z.B. 7842';

  @override
  String get pleaseEnterHostIpAndPin => 'Bitte Host-IP und PIN eingeben';

  @override
  String get connectToSession => 'Mit Session verbinden';

  @override
  String get mixtapeLive => 'Mixtape Live';

  @override
  String get mixtapeActive => 'Mixtape Aktiv';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return 'Hinzugefügt von $nickname';
  }

  @override
  String get replay10s => '10 Sek. zurück';

  @override
  String get forward10s => '10 Sek. vor';

  @override
  String get noTracksInLibrary => 'Keine Titel in der Mediathek';

  @override
  String get importSomeMusicFirst => 'Importiere zuerst etwas Musik';

  @override
  String noTracksMatchingQuery(String query) {
    return 'Keine Titel entsprechen \"$query\"';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return 'Kann \"$title\" ohne Internetverbindung nicht abspielen.';
  }

  @override
  String get viewTracks => 'Titel anzeigen';

  @override
  String get inLibrary => 'In Mediathek';

  @override
  String get statusPlayed => 'Gespielt';

  @override
  String versionWithBuild(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return 'Version $version';
  }

  @override
  String get madeWithLove => 'Mit ❤️ von Menschen gemacht.';

  @override
  String get searchSongsArtistsAlbumsHint => 'Titel, Künstler, Alben suchen...';

  @override
  String get join => 'Beitreten';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return 'Verbunden mit Ihrem selbst gehosteten Relay unter $host.';
  }

  @override
  String get mixtapeCloudGuestsInfo =>
      'Gäste können über Mobilfunkdaten oder ein beliebiges WLAN mit einem 6-stelligen Raumcode beitreten.';

  @override
  String get mixtapeLocalWifiGuestsInfo =>
      'Gäste müssen sich im selben lokalen WLAN-Netzwerk befinden.';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return 'Relay: $host (Benutzerdefiniert kostenlos)';
  }

  @override
  String get mixtapeOfficialRelayStatus => 'Relay: api.emberaud.io (Offiziell)';

  @override
  String get sleepTimer => 'Sleeptimer';

  @override
  String get sleepTimerTurnOff => 'Timer ausschalten';

  @override
  String get sleepTimerEndOfTrack => 'Ende des aktuellen Titels';

  @override
  String get sleepTimerEndOfEpisode => 'Ende der aktuellen Episode';

  @override
  String get sleepTimerFadeOut => 'Audio ausblenden';

  @override
  String get sleepTimerFadeOutDesc =>
      'Verringert die Lautstärke schrittweise über die letzten 30 Sekunden';

  @override
  String get sleepTimerCustom => 'Benutzerdefinierte Zeit';

  @override
  String get sleepTimerAdd5Min => '+5 Min.';

  @override
  String get sleepTimerAdd15Min => '+15 Min.';

  @override
  String get sleepTimerCancelled => 'Sleeptimer ausgeschaltet';

  @override
  String sleepTimerSetFor(String time) {
    return 'Sleeptimer gestellt auf $time';
  }

  @override
  String sleepTimerActive(String time) {
    return 'Sleeptimer: $time';
  }

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten',
      one: '1 Minute',
    );
    return '$_temp0';
  }

  @override
  String get equalizer => 'Equalizer';

  @override
  String get equalizerEnable => 'Equalizer aktivieren';

  @override
  String get equalizerDescription =>
      '10-Band-Frequenzgang und Tonregler anpassen';

  @override
  String get equalizerPresets => 'Voreinstellungen';

  @override
  String get equalizerPreset => 'Voreinstellung';

  @override
  String get equalizerReset => 'Zurücksetzen';

  @override
  String get equalizerSavePreset => 'Voreinstellung speichern';

  @override
  String get equalizerPresetName => 'Name der Voreinstellung';

  @override
  String get equalizerDeletePreset => 'Voreinstellung löschen';

  @override
  String get equalizerCustom => 'Benutzerdefiniert';

  @override
  String get equalizerToneControls => 'Klangregler';

  @override
  String get equalizerBassBoost => 'Bass-Verstärkung';

  @override
  String get equalizerTrebleBoost => 'Höhen';

  @override
  String get equalizerPresetFlat => 'Flach';

  @override
  String get equalizerPresetAcoustic => 'Akustik';

  @override
  String get equalizerPresetBassBooster => 'Bass-Verstärker';

  @override
  String get equalizerPresetBassReducer => 'Bass-Dämpfer';

  @override
  String get equalizerPresetClassical => 'Klassik';

  @override
  String get equalizerPresetElectronic => 'Elektronisch';

  @override
  String get equalizerPresetHipHop => 'Hip-Hop';

  @override
  String get equalizerPresetPop => 'Pop';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetVocalBoost => 'Stimmverstärkung';

  @override
  String equalizerPresetSaved(String name) {
    return 'Voreinstellung \"$name\" gespeichert';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return 'Voreinstellung \"$name\" gelöscht';
  }

  @override
  String get favorites => 'Favoriten';

  @override
  String get favorite => 'Favorit';

  @override
  String get addToFavorites => 'Zu Favoriten hinzufügen';

  @override
  String get removeFromFavorites => 'Aus Favoriten entfernen';

  @override
  String get addedToFavorites => 'Zu Favoriten hinzugefügt';

  @override
  String get removedFromFavorites => 'Aus Favoriten entfernt';

  @override
  String get favoritesDescription => 'Deine Lieblingstitel';

  @override
  String get noFavoritesYet => 'Noch keine Favoriten';

  @override
  String get noFavoritesYetDesc =>
      'Tippe auf das Herz-Symbol bei einem Titel, um ihn zu deinen Favoriten hinzuzufügen';

  @override
  String get audioOutput => 'Audioausgabe';

  @override
  String get wirelessAudio => 'Drahtloses Audio';

  @override
  String get standardAudioOutput => 'Integrierter / Kabelgebundener Ausgang';

  @override
  String get speaker => 'Lautsprecher';

  @override
  String get headphones => 'Kopfhörer';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get castAudio => 'Cast / Drahtloses Audio';

  @override
  String connectedTo(String device) {
    return 'Verbunden mit $device';
  }

  @override
  String get airPlayOrBluetooth => 'AirPlay & Bluetooth';

  @override
  String get switchAudioDevice => 'Audiogerät wechseln';

  @override
  String get activeRoute => 'Aktiv';

  @override
  String get offlineOnlyWhenNoWifi =>
      'Heruntergeladene Inhalte nur ohne WLAN / Flugmodus abspielen';

  @override
  String get offlineOnlyWhenNoWifiDesc =>
      'Verhindert das Streamen entfernter Dateien im Flugmodus oder bei getrennter WLAN-Verbindung.';

  @override
  String get trackNotDownloadedForOfflinePlayback =>
      'Titel nicht für Offline-Wiedergabe heruntergeladen.';

  @override
  String get scrobbling => 'Scrobbeln';

  @override
  String get enableLastFm => 'Last.fm aktivieren';

  @override
  String get enableListenBrainz => 'ListenBrainz aktivieren';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Last.fm-Konto';

  @override
  String get lastFmCredentialsNotice =>
      'Ihre Anmeldedaten werden nur an Last.fm übermittelt und niemals an Dritte weitergegeben.';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'ListenBrainz-Konto';

  @override
  String get listenBrainzCredentialsNotice =>
      'Ihr Token wird nur an ListenBrainz übermittelt und niemals an Dritte weitergegeben.';

  @override
  String get logInToScrobble =>
      'Melden Sie sich an, um Ihren Musikverlauf zu scrobbeln';

  @override
  String get enterUserToken =>
      'Geben Sie das Benutzer-Token aus Ihrem ListenBrainz-Profil ein';

  @override
  String authenticatedAs(String username) {
    return 'Verbunden als $username';
  }

  @override
  String get notConnected => 'Nicht verbunden';

  @override
  String get connect => 'Verbinden';

  @override
  String get userToken => 'Benutzer-Token';

  @override
  String get scrobblePodcasts => 'Podcasts scrobbeln';

  @override
  String get scrobblePodcastsDesc =>
      'Wiedergabeverlauf für Podcast-Episoden übermitteln';

  @override
  String get scrobbleWifiOnly => 'Nur über WLAN scrobbeln';

  @override
  String get scrobbleWifiOnlyDesc =>
      'Scrobbles im Mobilfunknetz zwischenspeichern und bei WLAN-Verbindung senden';

  @override
  String get pendingScrobbles => 'Ausstehende Scrobbles';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ausstehende Scrobbles',
      one: '1 ausstehender Scrobble',
      zero: 'Keine ausstehenden Scrobbles',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc =>
      'Offline-Scrobbles werden bei erneuter Verbindung automatisch synchronisiert';

  @override
  String get flushScrobblesNow => 'Jetzt synchronisieren';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Scrobbles synchronisiert',
      one: '1 Scrobble synchronisiert',
      zero: 'Keine ausstehenden Scrobbles zum Synchronisieren',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => 'Diagnosebericht exportieren';

  @override
  String get exportDiagnosticReportSubtitle =>
      'Anonymisierten Bericht zur Fehlerbehebung erstellen und teilen';

  @override
  String get termsOfUseSubtitle =>
      'Apple Standard-EULA (App-Store-Vertrieb; Quellcode unter AGPL-3.0)';

  @override
  String get viewOnline => 'Online ansehen';

  @override
  String get offload => 'Auslagern';

  @override
  String trackOffloaded(String title) {
    return '„$title“ ausgelagert';
  }

  @override
  String offloadedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel ausgelagert',
      one: '1 Titel ausgelagert',
    );
    return '$_temp0';
  }

  @override
  String offloadingTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel werden ausgelagert...',
      one: '1 Titel wird ausgelagert...',
    );
    return '$_temp0';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count (noch $duration)',
      one: 'Noch 1 (noch $duration)',
    );
    return '$_temp0';
  }

  @override
  String get libraryGroupAlbum => 'Album';

  @override
  String get offlineOnlyDuration => 'Aktiviert lassen für';

  @override
  String get offlineOnlyDurationUntilTurnedOff => 'Bis zum Ausschalten';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc =>
      'Bleibt aktiv, bis Sie diese Einstellung ausschalten.';

  @override
  String get offlineOnlyDuration30Min => '30 Minuten';

  @override
  String get offlineOnlyDuration1Hour => '1 Stunde';

  @override
  String get offlineOnlyDuration2Hours => '2 Stunden';

  @override
  String get offlineOnlyDuration4Hours => '4 Stunden';

  @override
  String get offlineOnlyDuration8Hours => '8 Stunden';

  @override
  String get offlineOnlyDuration12Hours => '12 Stunden';

  @override
  String get offlineOnlyDuration24Hours => '24 Stunden';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return 'Wird um $time automatisch ausgeschaltet.';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return 'Wird morgen um $time automatisch ausgeschaltet.';
  }

  @override
  String get downloadAllTracks => 'Alle Titel herunterladen';

  @override
  String get mixtapeQueueDialogTitle => 'Mixtape-Warteschlange';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kommende Titel',
      one: '1 kommenden Titel',
    );
    return 'Du hast derzeit $_temp0 in deiner Warteschlange. Möchtest du eine neue Warteschlange starten oder deine aktuelle Warteschlange für diese Mixtape-Sitzung verwenden?';
  }

  @override
  String get startNewQueue => 'Neue Warteschlange';

  @override
  String get useCurrentQueue => 'Aktuelle verwenden';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return 'Gib die 4-stellige PIN vom Host-Gerät ein, um $sessionName beizutreten.';
  }

  @override
  String get confirmExternalHostTitle => 'Mit Host verbinden?';

  @override
  String confirmExternalHostMessage(String host) {
    return 'Dieser QR-Code verweist auf $host. Tritt nur Mixtape-Sitzungen von Personen bei, denen du vertraust.';
  }

  @override
  String get hideFromMixtapeSearch => 'In Mixtape-Suche ausblenden';

  @override
  String get unhideFromMixtapeSearch => 'In Mixtape-Suche einblenden';

  @override
  String get hiddenFromMixtapeSearch => 'In der Mixtape-Suche ausgeblendet';

  @override
  String get unhiddenFromMixtapeSearch => 'In der Mixtape-Suche sichtbar';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      'Lass Ember geöffnet oder starte einen Titel, damit Gäste im WLAN verbunden bleiben und suchen können.';

  @override
  String get keepScreenOn => 'Bildschirm eingeschaltet lassen';

  @override
  String get keepScreenOnWhileHostingSubtitle =>
      'Verhindert das automatische Sperren des Bildschirms während dieser Mixtape-Sitzung';

  @override
  String get keepScreenOnDefaultSubtitle =>
      'Hält den Bildschirm beim Hosten eines Mixtapes automatisch wach';

  @override
  String get mixtapeSectionGuestSearch => 'Gästesuche & Inhalte';

  @override
  String get mixtapeSectionHostingDefaults => 'Host-Standardeinstellungen';

  @override
  String get mixtapeSectionDefaultPermissions =>
      'Standard-Sitzungsberechtigungen';

  @override
  String get mixtapeSectionSessionLimits => 'Sitzungslimits';

  @override
  String get mixtapeSectionNetworkRelay => 'Netzwerk & Relay';

  @override
  String get mixtapeHiddenItemsTitle => 'In Mixtape-Suche ausgeblendet';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '$count ausgeblendet';
  }

  @override
  String get mixtapeHiddenItemsNone => 'Keine';

  @override
  String get mixtapeHiddenItemsEmpty =>
      'Keine Titel, Alben oder Künstler sind in der Mixtape-Gästesuche ausgeblendet.';

  @override
  String get mixtapeUnhideAll => 'Alle einblenden';

  @override
  String get mixtapeUnhideAllConfirm =>
      'Alle ausgeblendeten Titel, Alben und Künstler wieder in der Mixtape-Gästesuche anzeigen?';

  @override
  String get mixtapeHideExplicit => 'Explizite Titel ausblenden';

  @override
  String get mixtapeHideExplicitSubtitle =>
      'Explizite Titel aus Mixtape-Gästesuchen und -Anfragen ausschließen';

  @override
  String get mixtapeDefaultHostNickname => 'Standard-Host-Spitzname';

  @override
  String get mixtapeDefaultHostingMode => 'Standard-Hosting-Modus';

  @override
  String get mixtapeQueueStartBehavior => 'Warteschlangen-Verhalten beim Start';

  @override
  String get mixtapeQueueBehaviorAsk => 'Jedes Mal fragen';

  @override
  String get mixtapeQueueBehaviorStartNew => 'Immer neue Warteschlange starten';

  @override
  String get mixtapeQueueBehaviorUseCurrent =>
      'Immer aktuelle Warteschlange nutzen';

  @override
  String get guestTrackRemoval => 'Titel-Entfernung durch Gäste';

  @override
  String get allowGuestsToRemoveTracks =>
      'Gästen erlauben, beliebige Titel aus der Warteschlange zu entfernen';

  @override
  String get lockGuestNicknamesByDefault =>
      'Gäste-Spitznamen standardmäßig sperren';

  @override
  String get lockGuestNicknamesByDefaultSubtitle =>
      'Zugewiesene Gäste-Spitznamen gesperrt halten, bis der Host sie freigibt';

  @override
  String get mixtapeMaxGuests => 'Max. Gäste';

  @override
  String get mixtapeMaxQueueLength => 'Max. Warteschlangenlänge';

  @override
  String get mixtapeLocalServerPort => 'Lokaler WLAN-Server-Port';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535 (Standard 8080)';

  @override
  String get mixtapeInvalidPortRange =>
      'Gib einen Port zwischen 1024 und 65535 ein.';

  @override
  String get screenOrientation => 'Bildschirmausrichtung';

  @override
  String get orientationSystem => 'Automatisch';

  @override
  String get orientationSystemSubtitle => 'Gerätedrehung folgen.';

  @override
  String get orientationPortrait => 'Hochformat';

  @override
  String get orientationPortraitSubtitle => 'App im Hochformat sperren.';

  @override
  String get orientationLandscape => 'Querformat';

  @override
  String get orientationLandscapeSubtitle => 'App im Querformat sperren.';

  @override
  String get showcaseAppearanceOrientationDesc =>
      'Wähle aus, ob sich die App automatisch dreht oder im Hoch- oder Querformat gesperrt bleibt.';

  @override
  String get sourceCodeAndLicenseTitle => 'Quellcode & Lizenz (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'Freie Software unter GNU AGPL-3.0 · Quellcode auf GitHub ansehen';

  @override
  String get showcaseSourceCodeDesc =>
      'Zeige das öffentliche Quellcode-Repository von Ember Audio und die GNU AGPL-3.0-Lizenz an.';

  @override
  String get aboutLicenseTitle => 'Lizenz & Quellcode';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC.\nEmber Audio ist freie Software unter der GNU Affero General Public License v3.0 oder neuer (AGPL-3.0-or-later), mit Abschnitt-7-Ausnahmen für App-Store-Vertrieb und Plattform-SDKs. Du darfst sie unter AGPL-3.0 weitergeben und verändern. Dieses Programm wird OHNE JEGLICHE GARANTIE bereitgestellt.';

  @override
  String get aboutMediaEngineCreditsBody =>
      'Die Audiowiedergabe verlinkt dynamisch FFmpeg (GNU LGPL-3.0+) und libmpv (GNU LGPL-2.1+) über media_kit_libs_audio. Unter Open-Source-Lizenzen unten findest du die vollständigen AGPL-3.0-, LGPL-3.0-, LGPL-2.1- und Drittanbieter-Hinweise.';

  @override
  String get sourceCodeGithub => 'Quellcode (GitHub)';

  @override
  String get licenseAgplLabel => 'Lizenz (AGPL-3.0)';

  @override
  String get downloadStorageLimit => 'Download-Speicherlimit';

  @override
  String get downloadStorageLimitDesc =>
      'Maximaler Speicherplatz für heruntergeladene Audiodateien. Mindestens 500 MB Gerätespeicher bleiben immer frei.';

  @override
  String get downloadStorageLimitUnlimited => 'Unbegrenzt';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb GB';
  }

  @override
  String downloadStorageUsage(String used) {
    return '$used belegt';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return '$used von $limit belegt';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      'Begrenze, wie viel lokalen Speicher heruntergeladene Titel und Podcasts nutzen dürfen. Mindestens 500 MB Gerätespeicher bleiben immer frei.';

  @override
  String get collapsePlayer => 'Player einklappen';

  @override
  String get buffering => 'Wird gepuffert';

  @override
  String get playbackPosition => 'Wiedergabeposition';

  @override
  String get clear => 'Löschen';

  @override
  String get done => 'Fertig';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get zoomIn => 'Vergrößern';

  @override
  String get zoomOut => 'Verkleinern';

  @override
  String get switchToVisualizer => 'Zum Visualizer wechseln';

  @override
  String get switchToArtwork => 'Zum Cover wechseln';

  @override
  String get shuffleOn => 'Zufallswiedergabe: Ein';

  @override
  String get shuffleOff => 'Zufallswiedergabe: Aus';

  @override
  String get repeatOff => 'Wiederholen: Aus';

  @override
  String get repeatAll => 'Wiederholen: Alle';

  @override
  String get repeatOne => 'Wiederholen: Ein Titel';

  @override
  String get playbackStatusPlaying => 'Wiedergabe läuft';

  @override
  String get playbackStatusPaused => 'Pausiert';

  @override
  String get serverName => 'Servername';

  @override
  String fieldRequired(String field) {
    return '$field ist erforderlich';
  }

  @override
  String get invalidPortRange => 'Gültigen Port eingeben (1–65535)';

  @override
  String get invalidServerUrlScheme =>
      'URL muss mit http:// oder https:// beginnen';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort ausblenden';

  @override
  String get showFrontCover => 'Frontcover anzeigen';

  @override
  String get showBackCover => 'Rückcover anzeigen';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return '$current von $total Dateien verarbeitet ($percent%)';
  }

  @override
  String get importProcessingLibraryFiles =>
      'Mediathek-Dateien werden verarbeitet...';

  @override
  String get getStarted => 'Los geht\'s';

  @override
  String get proPlansLoadFailed =>
      'Abo-Tarife konnten nicht aus dem Store geladen werden. Bitte erneut versuchen.';

  @override
  String proRateWeekly(String price) {
    return 'Woche für $price';
  }

  @override
  String proRateMonthly(String price) {
    return 'Monat für $price';
  }

  @override
  String proRateAnnual(String price) {
    return 'Jahr für $price';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return 'Die Zahlung wird bei Kaufbestätigung über dein App-Store-Konto abgerechnet. Das Abonnement verlängert sich automatisch jede(s) $rate, sofern du nicht mindestens 24 Stunden vor Ablauf des aktuellen Zeitraums in den App-Store-Kontoeinstellungen kündigst. Du kannst dein Abonnement jederzeit in deinen Apple-ID-Kontoeinstellungen verwalten oder kündigen. Mit dem Tippen auf Weiter stimmst du dieser automatischen Verlängerung, unseren Nutzungsbedingungen (EULA) und der Datenschutzerklärung zu.';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return 'Die Zahlung wird bei Kaufbestätigung über dein Google-Play-Konto abgerechnet. Das Abonnement verlängert sich automatisch jede(s) $rate, sofern du nicht vor Ablauf des aktuellen Zeitraums in den Google-Play-Abonnements kündigst. Der Quellcode von Ember Audio steht unter GNU AGPL-3.0; dein Abonnement schaltet das gehostete Cloud-Mixtape-Relay frei.';
  }

  @override
  String get loading => 'Wird geladen';

  @override
  String get rssPreferSkipRewindControls =>
      '10-Sek.-Vor- und Zurückspulen bevorzugen';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      'Auf dem Sperrbildschirm und im Medienzentrum 10-Sekunden-Schaltflächen statt Zurück und Weiter anzeigen';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      'Zeigt bei Podcast-Episoden 10-Sekunden-Zurück- und Vorspul-Steuerungen statt Zurück und Weiter auf dem Sperrbildschirm und im Medienzentrum an.';
}

/// The translations for German, as used in Germany (`de_DE`).
class AppLocalizationsDeDe extends AppLocalizationsDe {
  AppLocalizationsDeDe() : super('de_DE');

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => 'Mediathek';

  @override
  String get tabMusic => 'Musik';

  @override
  String get tabRssFeeds => 'RSS-Feeds';

  @override
  String get navSearch => 'Suchen';

  @override
  String get navPlaylists => 'Playlists';

  @override
  String get navRemote => 'Remote';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get nowPlaying => 'Jetzt läuft';

  @override
  String get play => 'Wiedergeben';

  @override
  String get pause => 'Pause';

  @override
  String get skipNext => 'Weiter';

  @override
  String get skipPrevious => 'Zurück';

  @override
  String get shuffle => 'Zufall';

  @override
  String get repeat => 'Wiederholen';

  @override
  String get queue => 'Warteschlange';

  @override
  String get emptyLibrary =>
      'Noch keine Titel. Medien importieren oder von einem Remote-Server herunterladen.';

  @override
  String get importMedia => 'Medien importieren';

  @override
  String get scanLibrary => 'Mediathek scannen';

  @override
  String get unknownArtist => 'Unbekannter Künstler';

  @override
  String get unknownAlbum => 'Unbekanntes Album';

  @override
  String get unknownTitle => 'Unbekannter Titel';

  @override
  String get artists => 'Interpreten';

  @override
  String get albums => 'Alben';

  @override
  String get appearsOn => 'Erscheint auf';

  @override
  String get songs => 'Titel';

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Interpreten',
      one: '1 Interpret',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Alben',
      one: '1 Album',
    );
    return '$_temp0';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '1 Titel',
    );
    return '$_temp0';
  }

  @override
  String get createPlaylist => 'Playlist erstellen';

  @override
  String get generateMoodPlaylist => 'Stimmungsbasierte Playlist erstellen';

  @override
  String get importRemotePlaylist => 'Vom Server importieren';

  @override
  String get selectServer => 'Server auswählen';

  @override
  String get noRemotePlaylistsFound =>
      'Keine Playlists auf diesem Server gefunden.';

  @override
  String get noRemoteServersConfigured => 'Keine Remote-Server konfiguriert.';

  @override
  String get configureServerInRemote =>
      'Fügen Sie im Tab „Remote“ einen Server hinzu, um Playlists zu importieren.';

  @override
  String get importPlaylist => 'Playlist importieren';

  @override
  String get importingPlaylist => 'Playlist wird importiert...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '1 Titel',
    );
    return 'Playlist \"$name\" importiert ($_temp0)';
  }

  @override
  String get selectMood => 'Stimmung auswählen';

  @override
  String get regeneratePlaylist => 'Playlist neu generieren';

  @override
  String get renamePlaylist => 'Playlist umbenennen';

  @override
  String get deletePlaylist => 'Playlist löschen';

  @override
  String get playlistName => 'Playlistname';

  @override
  String get addToPlaylist => 'Zur Playlist hinzufügen';

  @override
  String get removeFromPlaylist => 'Aus Playlist entfernen';

  @override
  String get emptyPlaylist => 'Diese Playlist ist leer.';

  @override
  String get remoteServers => 'Remote-Server';

  @override
  String get addServer => 'Server hinzufügen';

  @override
  String get serverType => 'Servertyp';

  @override
  String get token => 'Token';

  @override
  String get editServer => 'Server bearbeiten';

  @override
  String get host => 'Host';

  @override
  String get port => 'Port';

  @override
  String get username => 'Benutzername';

  @override
  String get password => 'Passwort';

  @override
  String get remoteRoot => 'Remote-Stammverzeichnis';

  @override
  String get testConnection => 'Verbindung testen';

  @override
  String get connectionSuccess => 'Verbindung erfolgreich';

  @override
  String get connectionFailed => 'Verbindung fehlgeschlagen';

  @override
  String get browse => 'Durchsuchen';

  @override
  String get download => 'Herunterladen';

  @override
  String get downloads => 'Downloads';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get visualizer => 'Visualizer';

  @override
  String get visualizerBars => 'Balken';

  @override
  String get visualizerWaveform => 'Wellenform';

  @override
  String get visualizerCircular => 'Kreisförmig';

  @override
  String get visualizerAlbumArtBars => 'Album-Cover-Balken';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Sprache';

  @override
  String get appearance => 'Erscheinungsbild';

  @override
  String get colorScheme => 'Farbschema';

  @override
  String get playback => 'Wiedergabe';

  @override
  String get playbackSpeed => 'Wiedergabegeschwindigkeit';

  @override
  String get streamingQuality => 'Streaming-Qualität';

  @override
  String get downloadQuality => 'Download-Qualität';

  @override
  String get audioQualityLow => 'Niedrig (96 kbps)';

  @override
  String get audioQualityMedium => 'Mittel (160 kbps)';

  @override
  String get audioQualityHigh => 'Hoch (320 kbps)';

  @override
  String get audioQualityLossless => 'Verlustfrei';

  @override
  String get errorGeneric => 'Etwas ist schiefgelaufen';

  @override
  String get confirmDelete => 'Möchten Sie dies wirklich löschen?';

  @override
  String get noServers => 'Keine Server konfiguriert.';

  @override
  String get downloadQueued => 'Download in Warteschlange';

  @override
  String get downloadComplete => 'Download abgeschlossen';

  @override
  String get downloadFailed => 'Download fehlgeschlagen';

  @override
  String get search => 'Suchen';

  @override
  String get tracks => 'Titel';

  @override
  String get settings => 'Einstellungen';

  @override
  String get resumePlayback => 'Wiedergabe fortsetzen';

  @override
  String get crossfade => 'Überblenden';

  @override
  String get normalizeVolume => 'Lautstärke normalisieren';

  @override
  String get normalizeVolumeSubtitle =>
      'Gleiche Lautstärke für alle Titel festlegen';

  @override
  String get volumeLevel => 'Lautstärkepegel';

  @override
  String get volumeLevelQuiet => 'Leise (-19 LUFS)';

  @override
  String get volumeLevelQuietDesc =>
      'Maximaler Dynamikbereich; ideal für ruhige Umgebungen';

  @override
  String get volumeLevelNormal => 'Normal (-14 LUFS)';

  @override
  String get volumeLevelNormalDesc =>
      'Standard; ausgewogener Dynamikbereich und Lautstärke';

  @override
  String get volumeLevelLoud => 'Laut (-11 LUFS)';

  @override
  String get volumeLevelLoudDesc =>
      'Höhere Lautstärke mit Spitzenwertbegrenzer; ideal für laute Umgebungen';

  @override
  String get autoRegenerateMoodPlaylists =>
      'Stimmungs-Playlists automatisch neu generieren';

  @override
  String get downloadOverWifiOnly => 'Nur über WLAN herunterladen';

  @override
  String get downloadOverWifiOnlyDesc =>
      'Hintergrund-Downloads und Aktualisierungsprüfungen auf WLAN beschränken';

  @override
  String get downloadNotifications => 'Download-Benachrichtigungen';

  @override
  String get downloadNotificationsDesc =>
      'Download-Fortschritt außerhalb der App anzeigen';

  @override
  String get downloadNotificationStyle => 'Download-Fortschrittsanzeige';

  @override
  String get downloadNotificationStyleDesc =>
      'Wählen Sie, wie der Download-Fortschritt angezeigt wird';

  @override
  String get downloadNotificationStyleNotifications => 'Benachrichtigungen';

  @override
  String get downloadNotificationStyleLiveActivities => 'Live-Aktivitäten';

  @override
  String get maxConcurrentDownloads => 'Maximale gleichzeitige Downloads';

  @override
  String get hideIncompatibleFiles => 'Inkompatible Dateien ausblenden';

  @override
  String get hideIncompatibleFilesSubtitle =>
      'Filtert Dateien im Remote-Browser heraus, die die App nicht abspielen kann';

  @override
  String get incompatibleFile => 'Inkompatible Datei';

  @override
  String get libraryAndPerformance => 'Mediathek & Leistung';

  @override
  String get regenerateArtworkThumbnails =>
      'Cover-Vorschaubilder neu erstellen';

  @override
  String get regenerateThumbnailsSubtitle =>
      'Erstellt kleine (128x128), mittlere (512x512) und große (2048x2048) optimierte Vorschaubilder für alle Titel';

  @override
  String get regeneratingThumbnails =>
      'Cover-Vorschaubilder werden im Hintergrund neu erstellt...';

  @override
  String regeneratedThumbnailsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vorschaubilder für $count Titel neu erstellt',
      one: 'Vorschaubild für 1 Titel neu erstellt',
    );
    return '$_temp0';
  }

  @override
  String downloadingTab(int count) {
    return 'Wird heruntergeladen ($count)';
  }

  @override
  String queuedTab(int count) {
    return 'In der Warteschlange ($count)';
  }

  @override
  String completedTab(int count) {
    return 'Abgeschlossen ($count)';
  }

  @override
  String get clearDownloadCache => 'Download-Cache leeren';

  @override
  String get clearDownloadCacheSubtitle =>
      'Löscht alle abgeschlossenen Download-Einträge aus der Datenbank';

  @override
  String get downloadCacheCleared => 'Download-Cache geleert';

  @override
  String queuedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel in die Warteschlange eingefügt',
      one: '1 Titel in die Warteschlange eingefügt',
    );
    return '$_temp0';
  }

  @override
  String get deleteTracks => 'Titel löschen';

  @override
  String confirmDeleteTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Möchten Sie diese $count Titel wirklich dauerhaft von der Festplatte löschen?',
      one:
          'Möchten Sie diesen 1 Titel wirklich dauerhaft von der Festplatte löschen?',
    );
    return '$_temp0';
  }

  @override
  String get editTags => 'Tags bearbeiten';

  @override
  String get musicBrainzInfo => 'MusicBrainz Info';

  @override
  String get toggleFilter => 'Filter umschalten';

  @override
  String get searchSongHint => 'Titel suchen...';

  @override
  String get genres => 'Genres';

  @override
  String get noTracksMatchFilter => 'Keine Titel entsprechen Ihrem Filter';

  @override
  String discNumber(int number) {
    return 'CD $number';
  }

  @override
  String get options => 'Optionen';

  @override
  String get trackInfo => 'Titel-Info';

  @override
  String get musicBrainzEnterArtistAlbum =>
      'Bitte geben Sie einen Künstler- und Album-Namen ein, um sie von MusicBrainz automatisch auszufüllen.';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return 'Kein Release auf MusicBrainz für \"$artist - $album\" gefunden.';
  }

  @override
  String get selectRelease => 'Release auswählen';

  @override
  String tracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '1 Titel',
    );
    return '$_temp0';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return 'Keine Titel auf MusicBrainz für \"$artist - $album\" gefunden.';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Metadaten von MusicBrainz automatisch ausgefüllt ($count Titel zugeordnet)',
      one:
          'Metadaten von MusicBrainz automatisch ausgefüllt (1 Titel zugeordnet)',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzConnectionError =>
      'Keine Verbindung zu MusicBrainz möglich. Bitte überprüfen Sie Ihre Internetverbindung.';

  @override
  String musicBrainzFetchFailed(String error) {
    return 'Fehler beim Abrufen der MusicBrainz-Daten: $error';
  }

  @override
  String get editTrackTags => 'Titel-Tags bearbeiten';

  @override
  String editTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tags bearbeiten ($count Titel)',
      one: 'Tags bearbeiten (1 Titel)',
    );
    return '$_temp0';
  }

  @override
  String get autoFill => 'Auto-Ausfüllen';

  @override
  String get title => 'Titel';

  @override
  String get titleCannotBeEditedMulti =>
      'Titel kann für mehrere Titel nicht bearbeitet werden';

  @override
  String get artist => 'Künstler';

  @override
  String get album => 'Album';

  @override
  String get trackNumberLabel => 'Titel-Nr.';

  @override
  String get notApplicableMultiSelect => 'N/A bei Mehrfachauswahl';

  @override
  String get discNumberLabel => 'CD-Nr.';

  @override
  String get genre => 'Genre';

  @override
  String get explicitContent => 'Explizite Inhalte';

  @override
  String updatedTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tags für $count Titel aktualisiert',
      one: 'Tags für 1 Titel aktualisiert',
    );
    return '$_temp0';
  }

  @override
  String get addToQueue => 'Zur Warteschlange hinzufügen';

  @override
  String get failedToRecognizeFileFormat =>
      'Dateiformat konnte nicht erkannt werden';

  @override
  String addedToQueue(String title) {
    return '\"$title\" zur Warteschlange hinzugefügt';
  }

  @override
  String get hide => 'Ausblenden';

  @override
  String trackHidden(String title) {
    return '\"$title\" ausgeblendet';
  }

  @override
  String get reorder => 'Neu anordnen';

  @override
  String get goToAlbum => 'Zum Album gehen';

  @override
  String get goToArtist => 'Zum Künstler gehen';

  @override
  String get saveToLibrary => 'In Mediathek speichern';

  @override
  String get close => 'Schließen';

  @override
  String countryLabel(String country) {
    return 'Land: $country';
  }

  @override
  String get noMusicBrainzData => 'Keine MusicBrainz-Daten gefunden.';

  @override
  String get artistInfo => 'Künstler-Info';

  @override
  String get albumInfo => 'Album-Info';

  @override
  String lengthLabel(String length) {
    return 'Dauer: $length';
  }

  @override
  String releasedLabel(String date) {
    return 'Veröffentlicht: $date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien für den Download in die Warteschlange eingereiht',
      one: '1 Datei für den Download in die Warteschlange eingereiht',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => 'Trennen';

  @override
  String get confirmDisconnectServer =>
      'Möchten Sie sich wirklich von diesem Remote-Server trennen?';

  @override
  String get filePickerTimeout =>
      'Zeitüberschreitung der Dateiauswahl oder kein Zugriff auf Dateien möglich. Bitte stellen Sie sicher, dass sich die Dateien lokal auf Ihrem Gerät befinden.';

  @override
  String get filePickerInaccessible =>
      'Auf die ausgewählten Dateien konnte nicht zugegriffen werden. Bitte stellen Sie sicher, dass die Dateien lokal auf Ihrem Gerät gespeichert sind.';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped unzugängliche Dateien',
      one: '1 unzugängliche Datei',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien werden importiert ($_temp0 übersprungen)',
      one:
          '1 Datei wird importiert ($skipped unzugängliche Datei übersprungen)',
    );
    return '$_temp1';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien werden importiert...',
      one: '1 Datei wird importiert...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return 'Dateiauswahl-Fehler: $error';
  }

  @override
  String get importingMusic => 'Musik wird importiert';

  @override
  String selectedCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get deselectAll => 'Alle abwählen';

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String get trash => 'Papierkorb';

  @override
  String get queueIsEmpty => 'Warteschlange ist leer';

  @override
  String get playNext => 'Als Nächstes spielen';

  @override
  String playingNextTrack(String title) {
    return 'Als Nächstes abgespielt: $title';
  }

  @override
  String get uploadImage => 'Bild hochladen';

  @override
  String get removeImage => 'Bild entfernen';

  @override
  String get playlistImageUploaded => 'Playlist-Bild hochgeladen';

  @override
  String failedToUploadImage(String error) {
    return 'Fehler beim Hochladen des Bildes: $error';
  }

  @override
  String get playlistImageRemoved => 'Playlist-Bild entfernt';

  @override
  String failedToRemoveImage(String error) {
    return 'Fehler beim Entfernen des Bildes: $error';
  }

  @override
  String get coverImage => 'Titelbild';

  @override
  String get remove => 'Entfernen';

  @override
  String get containerBgImage => 'Hintergrundbild';

  @override
  String get reorderPlaylist => 'Playlist neu ordnen';

  @override
  String get noTracksInPlaylist => 'Keine Titel in der Playlist';

  @override
  String addedTracksToPlaylist(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel zu $name hinzugefügt',
      one: '1 Titel zu $name hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String get noActiveDownloads => 'Keine aktiven Downloads';

  @override
  String get noQueuedDownloads => 'Keine Downloads in der Warteschlange';

  @override
  String get waitingInQueue => 'Wartet in der Warteschlange...';

  @override
  String get noCompletedDownloads => 'Keine abgeschlossenen Downloads';

  @override
  String get completedTapToPlay => 'Abgeschlossen · Zum Abspielen tippen';

  @override
  String playingFile(String fileName) {
    return 'Wird abgespielt: $fileName';
  }

  @override
  String get songFileNotFound => 'Titeldatei nicht in Mediathek gefunden';

  @override
  String get importingMedia => 'Medien werden importiert...';

  @override
  String get importFiles => 'Dateien importieren';

  @override
  String queuedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel in Warteschlange',
      one: '1 Titel in Warteschlange',
    );
    return '$_temp0';
  }

  @override
  String trashedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel in Papierkorb verschoben',
      one: '1 Titel in Papierkorb verschoben',
    );
    return '$_temp0';
  }

  @override
  String deletedTracksFromDisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel von der Festplatte gelöscht',
      one: '1 Titel von der Festplatte gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get searchArtistHint => 'Künstler suchen...';

  @override
  String get noArtistsMatchFilter => 'Keine Künstler entsprechen Ihrem Filter';

  @override
  String get noAlbumsMatchFilter => 'Keine Alben entsprechen Ihrem Filter';

  @override
  String get editArtistInfo => 'Künstler-Info bearbeiten';

  @override
  String get biography => 'Biografie';

  @override
  String get profilePicture => 'Profilbild';

  @override
  String get change => 'Ändern';

  @override
  String get setCover => 'Cover festlegen';

  @override
  String get setBackground => 'Hintergrund festlegen';

  @override
  String get suggestedBandcampSquare =>
      'Vorgeschlagene Bandcamp-Fotos (Quadratisch zuerst)';

  @override
  String get suggestedBandcampRect =>
      'Vorgeschlagene Bandcamp-Fotos (Rechteckig zuerst)';

  @override
  String get suggestedPhotos => 'Vorgeschlagene Fotos';

  @override
  String artistImageUploaded(String artist) {
    return 'Künstlerbild erfolgreich für $artist hochgeladen';
  }

  @override
  String artistImageRemoved(String artist) {
    return 'Künstlerbild für $artist entfernt';
  }

  @override
  String get queueArtist => 'Künstler in Warteschlange';

  @override
  String get uploadArtistImage => 'Künstlerbild hochladen';

  @override
  String get removeArtistImage => 'Künstlerbild entfernen';

  @override
  String get changeLinkedWebsite => 'Verknüpfte Website ändern';

  @override
  String get linkArtistWebsite => 'Künstler-Website verknüpfen';

  @override
  String get refreshArtistInfo => 'Künstler-Info aktualisieren';

  @override
  String get select => 'Auswählen';

  @override
  String get trashTracks => 'Titel in Papierkorb verschieben';

  @override
  String linkArtistTitle(String artist) {
    return '$artist verknüpfen';
  }

  @override
  String get linkArtistPrompt =>
      'Geben Sie eine MusicBrainz-URL/MBID oder Bandcamp-URL ein, um sie mit diesem Künstler zu verknüpfen:';

  @override
  String get urlOrMbidLabel => 'URL oder MBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... oder MBID oder Bandcamp-URL';

  @override
  String get linkingArtistInfo =>
      'Künstler-Info wird verknüpft und abgerufen...';

  @override
  String errorLinkingArtist(String error) {
    return 'Fehler beim Verknüpfen des Künstlers: $error';
  }

  @override
  String get successfullyLinkedArtist => 'Künstler erfolgreich verknüpft';

  @override
  String get link => 'Verknüpfen';

  @override
  String get refreshingArtistInfo => 'Künstler-Info wird aktualisiert...';

  @override
  String errorRefreshingArtist(String error) {
    return 'Fehler beim Aktualisieren der Künstler-Info: $error';
  }

  @override
  String get successfullyRefreshedArtist =>
      'Künstler-Info erfolgreich aktualisiert';

  @override
  String get importCompleted => 'Import erfolgreich abgeschlossen';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '1 Titel',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · Wird heruntergeladen';
  }

  @override
  String get newestAdded => 'Zuletzt hinzugefügt';

  @override
  String get oldestAdded => 'Zuerst hinzugefügt';

  @override
  String get sortPlaylist => 'Playlist sortieren';

  @override
  String votes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stimmen',
      one: 'Stimme',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzReturnedMultipleGenres =>
      'MusicBrainz hat mehrere Genres zurückgegeben. Wähle ein primäres Genre für die Track-Tags:';

  @override
  String get apply => 'Anwenden';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Cover',
      one: '1 Cover',
    );
    return '$_temp0';
  }

  @override
  String get allTags => 'Alle Tags';

  @override
  String get addTag => 'Tag hinzufügen';

  @override
  String get tagName => 'Tag-Name';

  @override
  String get tagHint => 'z. B. COMMENT';

  @override
  String get value => 'Wert';

  @override
  String get savedLocally => 'Auf dem Gerät gespeichert';

  @override
  String get remoteLocation => 'Auf Remote-Server gespeichert';

  @override
  String get addToLibrary => 'Zur Bibliothek hinzufügen';

  @override
  String get addedToLibrary => 'Zur Bibliothek hinzugefügt';

  @override
  String get queued => 'In der Warteschlange';

  @override
  String get noDownloads => 'Keine Downloads';

  @override
  String get currentDirectory => 'Aktuelles Verzeichnis';

  @override
  String get crashReporting => 'Fehlerberichterstattung';

  @override
  String get crashReportingSubtitle =>
      'Anonyme Absturzberichte senden, um Fehler zu beheben. Es werden keine Personen-Daten erfasst.';

  @override
  String get crashReportingDialogMessage =>
      'Helfen Sie uns, Ember Audio zu verbessern, indem Sie anonyme Absturzberichte teilen. Es werden keine persönlichen Daten erfasst. Sie können dies jederzeit in den Einstellungen ändern.';

  @override
  String get decline => 'Ablehnen';

  @override
  String get accept => 'Akzeptieren';

  @override
  String get cropPositionProfilePicture => 'Profilbild positionieren';

  @override
  String get cropPositionImage => 'Bild positionieren';

  @override
  String get cropPositionContainerBackground => 'Hintergrund positionieren';

  @override
  String get customTag => 'Benutzerdefiniertes Tag';

  @override
  String get removeTag => 'Tag entfernen';

  @override
  String get playlistDescription => 'Beschreibung';

  @override
  String get statusRunning => 'Wird ausgeführt';

  @override
  String get statusQueued => 'In der Warteschlange';

  @override
  String get statusFailed => 'Fehlgeschlagen';

  @override
  String get statusCompleted => 'Abgeschlossen';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => 'Farbmodus';

  @override
  String get layoutMode => 'Layoutmodus';

  @override
  String get layoutList => 'Listenlayout';

  @override
  String get layoutTile => 'Kachellayout';

  @override
  String get density => 'Dichte';

  @override
  String get densitySpacious => 'Großzügig';

  @override
  String get densitySpaciousSubtitle =>
      'Viel Platz zwischen Eingaben, Icons und Text. Gut für große Bildschirme.';

  @override
  String get densityNormal => 'Normal';

  @override
  String get densityNormalSubtitle =>
      'Eingaben, Icons und Text mit ausreichend Abstand. Gut für mittlere Bildschirme.';

  @override
  String get densityCompact => 'Kompakt';

  @override
  String get densityCompactSubtitle =>
      'Sehr wenig Platz zwischen Elementen. Künstler-, Album- und Titelbilder werden in Listen nicht angezeigt. Gut für kleine Bildschirme.';

  @override
  String get privacyAndDiagnostics => 'Datenschutz & Diagnose';

  @override
  String get welcomeBack => 'Willkommen zurück.';

  @override
  String get splashWarmingUp => 'Bitte warten, während die App startet...';

  @override
  String get highQualityAudio => 'High Quality Audio';

  @override
  String get errorUnexpected => 'Unerwarteter Fehler';

  @override
  String get errorDatabase => 'Datenbankfehler';

  @override
  String get errorFile => 'Dateifehler';

  @override
  String get errorNetwork => 'Netzwerkfehler';

  @override
  String get errorRemote => 'Remote-Fehler';

  @override
  String get errorPlayback => 'Wiedergabefehler';

  @override
  String get errorValidation => 'Validierungsfehler';

  @override
  String get errorNotFound => 'Nicht gefunden';

  @override
  String get sort => 'Sortieren';

  @override
  String get privacyPolicyTitle => 'Datenschutzerklärung & Datenrechte';

  @override
  String get privacyPolicySubtitle =>
      'DSGVO-, CCPA-Hinweise & Offline-Datenrechte anzeigen';

  @override
  String get privacyPolicyOfflineTitle =>
      'Ihr Datenschutz & Offline-First-Design';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audio ist als Offline-Musikplayer konzipiert. Ihre Medienbibliothek, Wiedergabezahlen, Wiedergabelisten und Einstellungen werden lokal auf Ihrem Gerät in einer verschlüsselten SQLite-Datenbank gespeichert.';

  @override
  String get privacyPolicyGdprTitle => 'DSGVO- & CCPA-Konformität';

  @override
  String get privacyPolicyGdprBody =>
      '• Dateneigentum: Wir verkaufen, vermieten oder monetarisieren keine Benutzerdaten.\n• Telemetrie & Absturzberichte: Diagnostische Absturzberichte über Firebase Crashlytics sind strikt opt-in/opt-out. Sie können diese Einstellung jederzeit unter Einstellungen > Datenschutz & Diagnose ändern.\n• Recht auf Löschung: Das Löschen lokaler App-Daten löscht gespeicherte Mediendateien und zwischengespeicherte Daten sofort von Ihrem Gerät, während \"Download-Cache leeren\" in den Einstellungen Download-Dateieinträge aus der Datenbank entfernt.';

  @override
  String get privacyPolicySafeHarborTitle =>
      'Urheberrechtlicher Safe Harbor & Remote-Sync-Bedingungen';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audio ist ein Client-Medienplayer. Remote-Verbindungsfunktionen (SFTP, Subsonic, Plex) sind ausschließlich für das Streaming und die Verwaltung Ihrer privaten Heimserver (NAS) und rechtmäßig erworbenen Medienbibliotheken konzipiert. Ember Audio hostet, indiziert oder verbreitet keine urheberrechtlich geschützten Inhalte.';

  @override
  String get privacyPolicyThirdPartyTitle =>
      'Dienste von Drittanbietern & Metadaten';

  @override
  String get privacyPolicyThirdPartyBody =>
      'Künstler- und Album-Metadatenabfragen werden über autorisierte öffentliche REST-APIs (MusicBrainz & Cover Art Archive) verarbeitet. MetaBrainz Foundation-Marken und offene Metadaten werden unter CC0 / Creative Commons-Lizenzen gutgeschrieben.';

  @override
  String get aboutAndLegalTitle => 'Über Ember & Marken';

  @override
  String get aboutAndLegalSubtitle =>
      'Datenquellen, Markenhinweise & Open-Source-Lizenzen';

  @override
  String get aboutMetadataCreditsTitle => 'Musik-Metadaten & Datenquellen';

  @override
  String get aboutMetadataCreditsBody =>
      'Künstler-, Album- und Titel-Metadaten bereitgestellt von MusicBrainz / MetaBrainz Foundation unter Creative Commons CC0-Lizenzen.';

  @override
  String get aboutTrademarkNoticesTitle => 'Markenhinweise';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlay ist eine Marke von Apple Inc., eingetragen in den USA und anderen Ländern.\n• Android Auto ist eine Marke von Google LLC.\n• MusicBrainz und MetaBrainz sind eingetragene Marken der MetaBrainz Foundation Inc.\n• FFmpeg ist eine Marke von Fabrice Bellard, dem Urheber des FFmpeg-Projekts.';

  @override
  String get openSourceLicenses => 'Open-Source-Lizenzen';

  @override
  String get remoteServerNotice =>
      'Hinweis: Remote-Verbindungen (SFTP, Subsonic, Plex) sind ausschließlich für das Streaming von Ihren privaten Heimservern (NAS) und autorisierten Medienbibliotheken bestimmt.';

  @override
  String get importTracksPromptTitle => 'Titel in Bibliothek importieren?';

  @override
  String get importTracksPromptBody =>
      'Möchten Sie alle gefundenen Titel von diesem Remote-Server in Ihre Bibliothek importieren?';

  @override
  String get importTracksButton => 'Titel importieren';

  @override
  String get importTracksNotNow => 'Jetzt nicht';

  @override
  String get importFoundTracks => 'Gefundene Titel importieren';

  @override
  String tracksImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel erfolgreich importiert',
      one: '1 Titel erfolgreich importiert',
    );
    return '$_temp0';
  }

  @override
  String get remoteImports => 'Importe';

  @override
  String get noImports => 'Noch keine Importe';

  @override
  String get clearImportHistory => 'Abgeschlossene Importe löschen';

  @override
  String importProgress(int processed, int total) {
    return '$processed von $total Titeln importiert';
  }

  @override
  String get importingServer => 'Server wird indiziert...';

  @override
  String importErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fehler',
      one: '1 Fehler',
    );
    return '$_temp0';
  }

  @override
  String get viewImportProgress => 'Fortschritt anzeigen';

  @override
  String importStarted(String serverName) {
    return 'Import gestartet für $serverName';
  }

  @override
  String get resumeImport => 'Import fortsetzen';

  @override
  String get importCancelled => 'Import abgebrochen';

  @override
  String get skippingExistingTracks =>
      'Bereits importierte Titel werden übersprungen...';

  @override
  String get unsubscribePodcast => 'Podcast abbestellen';

  @override
  String confirmUnsubscribePodcast(String title) {
    return 'Möchten Sie \"$title\" wirklich abbestellen?';
  }

  @override
  String get unsubscribe => 'Abbestellen';

  @override
  String get deleteDownload => 'Download löschen';

  @override
  String get markAsPlayed => 'Als abgespielt markieren';

  @override
  String get unhide => 'Einblenden';

  @override
  String get unsubscribeRssFeed => 'RSS-Feed abbestellen';

  @override
  String get sortEpisodes => 'Episoden sortieren';

  @override
  String get sortNewestFirst => 'Neueste zuerst';

  @override
  String get sortOldestFirst => 'Älteste zuerst';

  @override
  String get noEpisodesInFeed => 'Keine Episoden in diesem RSS-Feed gefunden.';

  @override
  String get addRssPodcastFeed => 'RSS-Podcast-Feed hinzufügen';

  @override
  String get enterRssFeedUrlDescription =>
      'Geben Sie eine RSS-Feed-URL ein, um einen Podcast-Kanal zu abonnieren:';

  @override
  String get feedUrl => 'Feed-URL';

  @override
  String get orPickPopularFeed => 'Oder wählen Sie einen beliebten Feed:';

  @override
  String get subscribe => 'Abonnieren';

  @override
  String get playLatestEpisode => 'Neueste Episode abspielen';

  @override
  String get addRssFeed => 'RSS-Feed hinzufügen';

  @override
  String get noRssFeedsSubscribed => 'Keine RSS-Feeds abonniert';

  @override
  String get subscribeRssFeedsDescription =>
      'Abonnieren Sie Podcast-RSS-Feeds, um Episoden direkt in Ember Audio zu streamen.';

  @override
  String get subscribedPodcasts => 'Abonnierte Podcasts';

  @override
  String subscribedPodcastsCount(int count) {
    return 'Abonnierte Podcasts ($count)';
  }

  @override
  String get refreshAllFeeds => 'Alle Feeds aktualisieren';

  @override
  String get podcast => 'Podcast';

  @override
  String episodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Episoden',
      one: '1 Episode',
    );
    return '$_temp0';
  }

  @override
  String get episodes => 'Episoden';

  @override
  String get rssCheckNewEpisodes => 'Im Hintergrund nach neuen Episoden suchen';

  @override
  String get rssCheckNewEpisodesDesc =>
      'Abonnierte Feeds regelmäßig im Hintergrund auf neue Episoden überprüfen';

  @override
  String get rssCheckFrequency => 'Prüfhäufigkeit';

  @override
  String get rssCheckFrequencyDesc =>
      'Wie oft im Hintergrund nach neuen Episoden gesucht werden soll';

  @override
  String get rssInterval15Min => '15 Min.';

  @override
  String get rssInterval30Min => '30 Min.';

  @override
  String get rssInterval1Hour => '1 Stunde';

  @override
  String get rssInterval4Hours => '4 Stunden';

  @override
  String get rssInterval6Hours => '6 Stunden';

  @override
  String get rssInterval12Hours => '12 Stunden';

  @override
  String get rssIntervalOncePerDay => 'Einmal täglich';

  @override
  String get rssShowNotification =>
      'Benachrichtigung bei neuen Episoden anzeigen';

  @override
  String get rssShowNotificationDesc =>
      'Benachrichtigen, wenn eine neue Episode in einem abonnierten Feed veröffentlicht wird';

  @override
  String get rssAutoDownload => 'Neue Episoden automatisch herunterladen';

  @override
  String get rssAutoDownloadDesc =>
      'Audiodateien für neue Episoden herunterladen, wenn sie in abonnierten Feeds gefunden werden';

  @override
  String get deleteCompletedPodcastDownloads =>
      'Abgespielte Podcast-Episoden löschen';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      'Lokale Audiodateien nach dem Abspielen vom Gerät entfernen; Episoden bleiben zum Streamen im Feed.';

  @override
  String get lyrics => 'Songtext';

  @override
  String get lyricsSynced => 'Synchronisiert';

  @override
  String get lyricsUnsynced => 'Nicht synchronisiert';

  @override
  String get noLyricsFound => 'Kein Songtext gefunden';

  @override
  String get selectLrcFile => '.lrc-Datei auswählen';

  @override
  String get backToPlayer => 'Zurück zum Player';

  @override
  String get setLyricsManually => 'Songtext manuell festlegen';

  @override
  String get setLyricsFile =>
      'Songtext-Datei festlegen (Synchronisiert/Nicht synchronisiert *.lrc)';

  @override
  String get lyricsFileLoadedSuccess => 'Songtext-Datei erfolgreich geladen';

  @override
  String failedToLoadLyrics(String error) {
    return 'Fehler beim Laden des Songtexts: $error';
  }

  @override
  String get assignLyricsToTrack => 'Songtext einem Titel zuweisen';

  @override
  String get searchTracksHint => 'Titel suchen...';

  @override
  String lyricsAssignedToTrack(String title) {
    return 'Songtext zugewiesen an \"$title\"';
  }

  @override
  String failedToAssignLyrics(String error) {
    return 'Fehler beim Zuweisen des Songtexts: $error';
  }

  @override
  String failedToLoadTracks(String error) {
    return 'Fehler beim Laden der Titel: $error';
  }

  @override
  String get unexpectedErrorOccurred =>
      'Ein unerwarteter Fehler ist aufgetreten';

  @override
  String get lyricsSavedSuccess => 'Songtext erfolgreich gespeichert';

  @override
  String failedToSaveLyrics(String error) {
    return 'Fehler beim Speichern des Songtexts: $error';
  }

  @override
  String editLyricsTitle(String title) {
    return 'Songtext bearbeiten - $title';
  }

  @override
  String get addLyricLine => 'Songtext-Zeile hinzufügen';

  @override
  String get saveLyrics => 'Songtext speichern';

  @override
  String get setCurrentScrubberTime => 'Aktuelle Abspielzeit übernehmen';

  @override
  String get lyricLineTextHint => 'Songtext-Zeile...';

  @override
  String get deleteLine => 'Zeile löschen';

  @override
  String get notAvailableOffline => 'Offline nicht verfügbar';

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '1 Titel',
    );
    return '$_temp0';
  }

  @override
  String get selectTrackToAssignLyrics =>
      'Wählen Sie einen Titel aus, um diesen Songtext zuzuweisen';

  @override
  String get justNow => 'Gerade eben';

  @override
  String minutesAgo(int count) {
    return 'vor $count Min.';
  }

  @override
  String hoursAgo(int count) {
    return 'vor $count Std.';
  }

  @override
  String get yesterday => 'Gestern';

  @override
  String get offloadUnusedDownloads => 'Ungenutzte Downloads auslagern';

  @override
  String get offloadUnusedDownloadsSubtitle =>
      'Heruntergeladene Titel und Podcasts automatisch auslagern, wenn sie länger nicht gehört wurden';

  @override
  String get libraryGrouping => 'Mediathek-Gruppierung';

  @override
  String get libraryGroupingSubtitle =>
      'Interpreten in der Mediathek nach Titel-Künstler oder Album-Künstler gruppieren';

  @override
  String get libraryGroupArtist => 'Künstler';

  @override
  String get libraryGroupAlbumArtist => 'Album-Künstler';

  @override
  String get offloadNever => 'Nie';

  @override
  String get offload1Week => '1 Woche';

  @override
  String get offload1Month => '1 Monat';

  @override
  String get offload6Months => '6 Monate';

  @override
  String get offload1Year => '1+ Jahre';

  @override
  String get viewTrash => 'Papierkorb anzeigen';

  @override
  String get viewTrashSubtitle =>
      'Zur Löschung markierte Titel anzeigen und verwalten';

  @override
  String get restore => 'Wiederherstellen';

  @override
  String get restoreTracks => 'Titel wiederherstellen';

  @override
  String restoredTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel wiederhergestellt',
      one: '1 Titel wiederhergestellt',
    );
    return '$_temp0';
  }

  @override
  String get deletePermanently => 'Endgültig löschen';

  @override
  String get trashEmpty => 'Papierkorb ist leer';

  @override
  String get trashEmptySubtitle =>
      'Im Papierkorb befindliche Titel verbleiben hier für 7 Tage vor der endgültigen Löschung';

  @override
  String trashDaysRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Tage',
      one: 'Noch 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String trashHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Stunden',
      one: 'Noch 1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String trashMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Minuten',
      one: 'Noch 1 Minute',
    );
    return '$_temp0';
  }

  @override
  String get trashDeletingSoon => 'Wird bald gelöscht';

  @override
  String get showcaseSkip => 'Überspringen';

  @override
  String get showcaseNext => 'Weiter';

  @override
  String get showcaseLibraryTabsDesc =>
      'Wechseln Sie zwischen Titeln, Alben, Interpreten und Genres.';

  @override
  String get showcaseFilterDesc =>
      'Filtern Sie die Mediathek nach Albumtitel, Interpret oder Tags.';

  @override
  String get showcaseLibraryMixtapeDesc =>
      'Starten Sie eine gemeinsame Mixtape-Sitzung oder treten Sie ihr bei, um die Wiedergabe mit Freunden zu synchronisieren.';

  @override
  String get showcaseImportMediaDesc =>
      'Scannen Sie Geräteordner oder Remote-Server, um Audiodateien hinzuzufügen.';

  @override
  String get showcaseSearchDesc =>
      'Durchsuchen Sie Titel, Alben und Interpreten in Ihrer gesamten Musiksammlung.';

  @override
  String get showcaseArtistHeaderDesc =>
      'Alle Künstlertitel abspielen, Diskografie mischen oder Details bearbeiten.';

  @override
  String get showcaseArtistAlbumsFilterDesc =>
      'Alben des Interpreten schnell filtern.';

  @override
  String get showcaseAlbumHeaderDesc =>
      'Alle Albumtitel abspielen, mischen oder Metadaten-Tags bearbeiten.';

  @override
  String get showcaseAlbumTracksFilterDesc =>
      'Titel in diesem Album schnell filtern.';

  @override
  String get showcaseTrashDesc =>
      'Wählen Sie gelöschte Titel aus, um sie wiederherzustellen oder endgültig zu löschen.';

  @override
  String get showcasePlaylistsAddDesc =>
      'Erstellen Sie Standard-Playlists oder KI-generierte Stimmungs-Playlists.';

  @override
  String get showcasePlaylistHeaderDesc =>
      'Spielen, mischen, benennen oder exportieren Sie Ihre Playlist.';

  @override
  String get showcasePlaylistFilterDesc =>
      'Suchen und sortieren Sie Titel innerhalb dieser Playlist.';

  @override
  String get showcaseNowPlayingScrubberDesc =>
      'Wiedergabeposition anpassen und Titeldauer-Fortschritt anzeigen.';

  @override
  String get showcaseNowPlayingControlsDesc =>
      'Wiedergabe, Pause, Titel überspringen und Zufallswiedergabe oder Wiederholung steuern.';

  @override
  String get showcaseNowPlayingQueueDesc =>
      'Öffnen Sie die Wiedergabewarteschlange, um anstehende Titel zu verwalten.';

  @override
  String get showcaseNowPlayingLyricsDesc =>
      'Synchronisierte Songtexte oder Notizen zu Podcast-Episoden ein- und ausschalten.';

  @override
  String get showcaseNowPlayingSleepTimerDesc =>
      'Stellen Sie einen Schlummermodus ein, um die Wiedergabe nach einer bestimmten Zeit oder am Ende des Titels zu pausieren.';

  @override
  String get showcaseLrcTrackPickerDesc =>
      'Wählen Sie einen Titel aus der Mediathek aus, um diese LRC-Liedtextdatei zuzuordnen.';

  @override
  String get showcaseLyricsSaveDesc =>
      'Synchronisierte LRC-Zeitstempel in Audio-Tags oder Datei speichern.';

  @override
  String get showcaseLyricsWaveformDesc =>
      'Scrollen Sie durch die Audiowellenform für präzise Zeitstempel-Anpassungen.';

  @override
  String get showcaseLyricsLinesDesc =>
      'Tippen Sie auf Zeilen, um Liedtexte in Echtzeit mit der Audiowiedergabe zu synchronisieren.';

  @override
  String get showcaseRemoteAddServerDesc =>
      'Neue WebDAV-, Subsonic- oder Plex-Streaming-Server hinzufügen.';

  @override
  String get showcaseRemoteServersDesc =>
      'Durchsuchen Sie Remote-Musikbibliotheken, streamen Sie Audio oder laden Sie Titel herunter.';

  @override
  String get showcaseRemoteServerTypeDesc =>
      'Wählen Sie das Serverprotokoll: SFTP für direkten SSH-Dateizugriff, Subsonic oder Plex.';

  @override
  String get showcaseRemoteBrowsePathDesc =>
      'Aktueller Remote-Verzeichnispfad und Servername.';

  @override
  String get showcaseRemoteBrowseActionsDesc =>
      'Remote-Audiodateien in die Mediathek importieren oder aktive Downloads anzeigen.';

  @override
  String get showcaseRemoteDownloadsDesc =>
      'Aktive, wartende, fehlgeschlagene und abgeschlossene Downloads überwachen.';

  @override
  String get showcaseRemoteImportsDesc =>
      'Hintergrundsynchronisierung, Metadaten-Extraktion und Titelindexierung verfolgen.';

  @override
  String get showcaseRssFeedHeaderDesc =>
      'Podcast-Details anzeigen, neueste Folge abspielen oder Metadaten aktualisieren.';

  @override
  String get showcaseRssFeedSearchDesc =>
      'Episodentitel durchsuchen und nach Veröffentlichungsdatum sortieren.';

  @override
  String get showcaseAppearanceThemeDesc =>
      'Wählen Sie zwischen dynamischem Systemdesign, Hellmodus oder Dunkelmodus.';

  @override
  String get showcaseAppearanceLayoutDesc =>
      'Wechseln Sie zwischen kompakter Listenansicht und Kachelraster.';

  @override
  String get showcaseColorSchemeDesc =>
      'Wählen Sie eine Akzentfarbpalette für die gesamte Ember Audio-Benutzeroberfläche.';

  @override
  String get showcaseVisualizerStyleDesc =>
      'Wählen Sie den Visualisierungsstil: Balken, Wellenform, Kreis oder Albumcover-Balken.';

  @override
  String get showcasePlaybackQualityDesc =>
      'Legen Sie die Standard-Streaming-Qualität für die Remote-Wiedergabe fest.';

  @override
  String get showcasePlaybackBehaviorDesc =>
      'Aktivieren Sie die nahtlose Wiedergabefortsetzung und Überblendungen.';

  @override
  String get showcaseDownloadsQualityDesc =>
      'Audioformat und Bitrate für die Offline-Speicherung auswählen.';

  @override
  String get showcaseDownloadsConcurrencyDesc =>
      'Parallele Downloads begrenzen, um Bandbreite und Akku zu schonen.';

  @override
  String get showcaseRssAutoCheckDesc =>
      'Abonnierte Podcast-Feeds im Hintergrund automatisch auf neue Episoden prüfen.';

  @override
  String get showcaseRssAutoDownloadDesc =>
      'Neue Episoden bei Veröffentlichung automatisch herunterladen.';

  @override
  String get showcaseOffloadDownloadsDesc =>
      'Nicht gehörte Downloads automatisch entfernen, um Speicherplatz freizugeben.';

  @override
  String get showcaseTrashBinDesc =>
      'Gelöschte Titel verwalten, wiederherstellen oder Papierkorb leeren.';

  @override
  String get showcaseCrashReportingDesc =>
      'Anonyme Fehler- und Diagnoseberichte ein- oder ausschalten.';

  @override
  String get showcaseMixtapeHostDesc =>
      'Starten Sie eine gemeinsame Hörsitzung, um Musik zu übertragen und die Wiedergabe mit Freunden zu synchronisieren.';

  @override
  String get showcaseMixtapeJoinDesc =>
      'Treten Sie einer aktiven Mixtape-Sitzung über einen 6-stelligen PIN-Code oder QR-Code bei, um gemeinsam in Echtzeit zu hören.';

  @override
  String get showcaseEqualizerEnableDesc =>
      'Aktivieren oder deaktivieren Sie die benutzerdefinierte Audio-Entzerrung und DSP-Klangverarbeitung.';

  @override
  String get showcaseEqualizerPresetsDesc =>
      'Wählen Sie aus abgestimmten Voreinstellungen wie Bass Boost, Vokal oder Rock, oder speichern Sie ein eigenes Profil.';

  @override
  String get showcaseEqualizerBandsDesc =>
      'Stellen Sie die einzelnen Frequenzregler fein ein, um den Klang genau nach Ihren Vorlieben zu formen.';

  @override
  String get showcaseScrobblingLastFmDesc =>
      'Verbinden Sie Ihr Last.fm-Konto, um gehörte Titel automatisch zu protokollieren und den Verlauf zu synchronisieren.';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      'Geben Sie Ihr ListenBrainz-Benutzertoken ein, um offene Hörerdaten zu teilen und Musikstatistiken zu entdecken.';

  @override
  String get showcaseNowPlayingSpeedDesc =>
      'Passen Sie die Audiowiedergabegeschwindigkeit von 0,5x bis 2,0x an.';

  @override
  String get showcaseAppearanceDensityDesc =>
      'Passen Sie Informationsdichte und visuelle Abstände in Listen und Steuerelementen an.';

  @override
  String get showcasePlaybackCrossfadeDesc =>
      'Aktivieren Sie weiche Überblendungen zwischen nacheinander abgespielten Titeln.';

  @override
  String get showcasePlaybackNormalizeDesc =>
      'Passen Sie Lautstärken automatisch an, um abrupte Lautstärkesprünge zwischen Alben zu vermeiden.';

  @override
  String get showcasePlaybackMoodPlaylistDesc =>
      'Dynamische Stimmungs-Playlists automatisch aktualisieren, wenn sich Ihre Hörgewohnheiten ändern.';

  @override
  String get showcasePlaybackOfflineOnlyDesc =>
      'Audiowiedergabe ohne WLAN-Verbindung auf lokal heruntergeladene Titel beschränken.';

  @override
  String get showcasePlaybackEqualizerDesc =>
      'Grafischen Equalizer öffnen, um Frequenzen, Voreinstellungen und Bassverstärkung anzupassen.';

  @override
  String get showcaseDownloadsWifiOnlyDesc =>
      'Sparen Sie Mobilfunkdaten, indem Downloads und Aktualisierungsprüfungen nur über WLAN erfolgen.';

  @override
  String get showcaseDownloadsNotificationsDesc =>
      'Benachrichtigungen oder Live-Aktivitäten über den Download-Fortschritt erhalten.';

  @override
  String get showcaseDownloadsIncompatibleDesc =>
      'Vom Player nicht unterstützte Mediendateien beim Server-Browsing automatisch ausblenden.';

  @override
  String get showcaseDownloadsDeleteCompletedDesc =>
      'Heruntergeladene Podcast-Episoden nach dem vollständigen Anhören automatisch löschen.';

  @override
  String get showcaseDownloadsClearCacheDesc =>
      'Zwischengespeicherte und abgeschlossene Audio-Downloads löschen, um Gerätespeicher freizugeben.';

  @override
  String get showcaseRssFrequencyDesc =>
      'Legen Sie fest, wie oft die App Podcast-Feeds auf neue Episoden überprüft.';

  @override
  String get showcaseRssNotificationDesc =>
      'Systembenachrichtigungen erhalten, sobald neue Podcast-Episoden verfügbar sind.';

  @override
  String get showcaseLibraryGroupingDesc =>
      'Wählen Sie, ob Interpreten primär nach Titel-Interpret oder Album-Interpret gruppiert werden.';

  @override
  String get showcaseRegenerateThumbnailsDesc =>
      'Alle zwischengespeicherten Album-Cover-Thumbnails neu erstellen, um die Ladeleistung zu optimieren.';

  @override
  String get showcasePrivacyPolicyDesc =>
      'Lesen Sie unsere Datenschutzerklärung und Informationen zu Ihrer Datensicherheit.';

  @override
  String get showcaseTermsOfUseDesc =>
      'Standard-Endbenutzer-Lizenzvertrag (EULA) von Apple und rechtliche Bedingungen anzeigen.';

  @override
  String get showcaseAboutLegalDesc =>
      'App-Version, Open-Source-Lizenzen und rechtliche Hinweise einsehen.';

  @override
  String get showcaseExportDiagnosticsDesc =>
      'Diagnoseprotokolle und Gerätestatus exportieren, um bei der Fehlerbehebung zu helfen.';

  @override
  String get showcaseResetToursDesc =>
      'Alle Einführungstouren zurücksetzen, um die Funktionsanleitungen erneut anzuzeigen.';

  @override
  String get showcaseScrobblePrefsDesc =>
      'Scrobbling-Einstellungen für Podcasts verwalten und Scrobbling auf WLAN beschränken.';

  @override
  String get showcaseScrobbleQueueDesc =>
      'Ausstehende Scrobbles anzeigen und sofort mit dem Server synchronisieren.';

  @override
  String get showcaseEqualizerToneDesc =>
      'Verstärken Sie den Bass oder heben Sie Höhen mit separaten Klangreglern hervor.';

  @override
  String get showcaseMiniPlayerFavoriteDesc =>
      'Tippen Sie auf das Herzsymbol, um diesen Titel schnell zu Ihren Favoriten hinzuzufügen oder daraus zu entfernen.';

  @override
  String get showcaseAlbumFavoriteDesc =>
      'Tippen Sie auf das Herzsymbol, um dieses Album schnell zu Ihren Favoriten hinzuzufügen oder daraus zu entfernen.';

  @override
  String get resetFeatureTours => 'Feature-Touren zurücksetzen';

  @override
  String get resetFeatureToursSubtitle =>
      'Interaktive Einführungen auf allen Seiten wieder aktivieren';

  @override
  String get featureToursResetSuccess =>
      'Feature-Touren zurückgesetzt. Sie werden auf jeder Seite erneut angezeigt.';

  @override
  String get pauseEpisode => 'Episode pausieren';

  @override
  String noEpisodesMatching(String query) {
    return 'Keine Episoden für \"$query\" gefunden';
  }

  @override
  String podcastEpisodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Episoden',
      one: '1 Episode',
    );
    return '$_temp0';
  }

  @override
  String get pullDownToRefreshFeed =>
      'Zum Aktualisieren des Feeds nach unten ziehen';

  @override
  String get episodeDescription => 'Episodenbeschreibung';

  @override
  String get noDescriptionAvailable =>
      'Keine Beschreibung für diese Episode verfügbar.';

  @override
  String get enableNotifications => 'Benachrichtigungen aktivieren';

  @override
  String get disableNotifications => 'Benachrichtigungen deaktivieren';

  @override
  String get enableAutoDownload => 'Automatisches Herunterladen aktivieren';

  @override
  String get disableAutoDownload => 'Automatisches Herunterladen deaktivieren';

  @override
  String get viewDescription => 'Beschreibung anzeigen';

  @override
  String get viewDownloaded => 'Heruntergeladene anzeigen';

  @override
  String get viewAll => 'Alle anzeigen';

  @override
  String get downloaded => 'Heruntergeladen';

  @override
  String get noDownloadedEpisodes => 'Keine heruntergeladenen Episoden';

  @override
  String get proUnlockedTitle =>
      '🔥 Willkommen bei Ember Pro! Cloud Mixtapes freigeschaltet.';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated =>
      'Alle Premium-Funktionen sind jetzt freigeschaltet. Jamme mit Freunden über die Cloud!';

  @override
  String get proPaywallHeadline => 'Hoste Cloud Mixtapes\nvon überall';

  @override
  String get proPaywallSubheadline =>
      'Gemeinsam Musik hören über WLAN und Mobilfunk ohne jegliche Konfiguration.';

  @override
  String get proFeatureCrossNetworkRelayTitle => 'Netzwerkübergreifendes Relay';

  @override
  String get proFeatureCrossNetworkRelayDesc =>
      'Gäste treten sofort mit einem 6-stelligen Raumcode aus jedem Netzwerk bei.';

  @override
  String get proFeatureSyncPlaybackTitle =>
      'Synchronisierte Wiedergabe unter 50 ms';

  @override
  String get proFeatureSyncPlaybackDesc =>
      'Unterstützt durch Cloudflare Durable Objects für verzögerungsfreie Warteschlange & Abstimmungen.';

  @override
  String get proFeatureArtworkStreamingTitle => 'Live-Cover-Streaming';

  @override
  String get proFeatureArtworkStreamingDesc =>
      'Kodiert und überträgt automatisch hochauflösende Album-Thumbnails an Gäste.';

  @override
  String get proFeatureUnlimitedFriendsTitle => 'Unbegrenzt viele Freunde';

  @override
  String get proFeatureUnlimitedFriendsDesc =>
      'Nur der Host benötigt Pro — alle deine Freunde treten kostenlos bei.';

  @override
  String get proPlanAnnual => 'Jährlich';

  @override
  String get proPlanAnnualBadge => 'BESTER WERT • 68% SPAREN';

  @override
  String get proPlanMonthly => 'Monatlich';

  @override
  String get proPlanMonthlyBadge => '30% SPAREN';

  @override
  String get proPlanWeekly => 'Wöchentlich';

  @override
  String get proPlanWeeklySubtitle => 'Flexibel, jederzeit kündbar';

  @override
  String get proConnectingToStore =>
      'Verbindung zum Store... (StoreKit IAP in App Store Connect konfigurieren)';

  @override
  String get proContinueButton => 'Weiter mit Ember Pro';

  @override
  String get restorePurchases => 'Käufe wiederherstellen';

  @override
  String get notNow => 'Jetzt nicht';

  @override
  String get proSubscriptionDisclaimer =>
      'Abonnement verlängert sich automatisch. Jederzeit in den Einstellungen des Apple App Store oder Google Play kündbar.';

  @override
  String get termsOfUseEula => 'Nutzungsbedingungen (EULA)';

  @override
  String get cloudRelayServer => 'Cloud-Relay-Server';

  @override
  String get cloudRelayServerNotice =>
      'Das offizielle Relay (api.emberaud.io) erfordert ein Ember Pro-Abonnement. Wenn du deinen eigenen Server auf Cloudflare oder einem VPS betreibst, trage deine Domain hier ein.';

  @override
  String get customServerDomain => 'Eigene Server-Domain';

  @override
  String get customServerDomainHint => 'z.B. mixtape.deinedomain.de';

  @override
  String get resetToDefault => 'Auf Standard zurücksetzen';

  @override
  String get mixtapeSessions => 'Mixtape-Sessions';

  @override
  String get collaborativeListening => 'Gemeinsam hören';

  @override
  String get collaborativeListeningSubtitle =>
      'Gemeinsam hören über Cloud oder lokales WLAN ganz ohne Account.';

  @override
  String get startMixtape => 'Mixtape starten';

  @override
  String get startMixtapeSubtitle =>
      'Wiedergabe hosten und Freunde Titel einreihen & abstimmen lassen';

  @override
  String get hostDisplayName => 'Host-Anzeigename';

  @override
  String get hostDisplayNameHint => 'z.B. Alex';

  @override
  String get cloud => 'Cloud';

  @override
  String get selfHostedBadge => 'SELF-HOSTED';

  @override
  String get localWiFi => 'Lokales WLAN';

  @override
  String get startMixtapeButton => 'Mixtape starten';

  @override
  String get joinMixtape => 'Mixtape beitreten';

  @override
  String get joinMixtapeSubtitle =>
      'Mit einer Session in der Nähe verbinden oder PIN eingeben';

  @override
  String get findAndJoinSessions => 'Sessions finden & beitreten';

  @override
  String addedToMixtapeTrack(String title) {
    return 'Zu Mixtape hinzugefügt: $title';
  }

  @override
  String get typeAboveToSearchHost =>
      'Oben tippen, um Host-Mediathek zu durchsuchen';

  @override
  String noTracksFoundMatching(String query) {
    return 'Keine Titel gefunden für \"$query\"';
  }

  @override
  String get changeYourNickname => 'Spitznamen ändern';

  @override
  String get nickname => 'Spitzname';

  @override
  String get enterYourNickname => 'Spitznamen eingeben';

  @override
  String get mixtapeSession => 'Mixtape-Session';

  @override
  String get notConnectedToMixtape =>
      'Nicht mit einer Mixtape-Session verbunden';

  @override
  String hostMixtapeTitle(String nickname) {
    return '${nickname}s Mixtape';
  }

  @override
  String get searchHostLibraryAndAdd =>
      'Host-Mediathek durchsuchen & Titel hinzufügen';

  @override
  String get nowPlayingOnHost => 'LÄUFT AUF DEM HOST';

  @override
  String get noTrackPlaying => 'Kein Titel wird abgespielt';

  @override
  String get waitingForHostMusic => 'Warten auf Musik vom Host...';

  @override
  String get yourIdentity => 'DEINE IDENTITÄT';

  @override
  String get nameLockedByHost => 'Name vom Host gesperrt';

  @override
  String get locked => 'Gesperrt';

  @override
  String get rename => 'Umbenennen';

  @override
  String get lockedByHost => 'Vom Host gesperrt';

  @override
  String participantsHeaderCount(int count) {
    return 'TEILNEHMER ($count)';
  }

  @override
  String get youBadge => 'Du';

  @override
  String get hostBadge => 'Host';

  @override
  String get renameYourself => 'Dich umbenennen';

  @override
  String get leaveMixtape => 'Mixtape verlassen';

  @override
  String get manageGuest => 'Gast verwalten';

  @override
  String get guestNickname => 'Gast-Spitzname';

  @override
  String get enterNewNickname => 'Neuen Spitznamen eingeben';

  @override
  String get lockName => 'Namen sperren';

  @override
  String get preventGuestRenaming =>
      'Verhindern, dass sich der Gast selbst umbenennt';

  @override
  String get mixtapeHost => 'Mixtape-Host';

  @override
  String get noActiveHostSession => 'Keine aktive Host-Session';

  @override
  String get cloudHostingBadge => 'CLOUD-HOSTING';

  @override
  String get hostingBadge => 'HOSTING';

  @override
  String get roomCodeHeader => 'RAUMCODE';

  @override
  String get roomPinHeader => 'RAUM-PIN';

  @override
  String get copyCode => 'Code kopieren';

  @override
  String get copyPin => 'PIN kopieren';

  @override
  String get roomCodeCopied => 'Raumcode in Zwischenablage kopiert';

  @override
  String get roomPinCopied => 'Raum-PIN in Zwischenablage kopiert';

  @override
  String get scanToJoinCloud =>
      'Scannen oder Link öffnen, um von überall beizutreten';

  @override
  String get scanToJoinLocal =>
      'Mit Ember Audio scannen, um der Session beizutreten';

  @override
  String get directJoinLink => 'Direkter Beitrittslink';

  @override
  String get webCompanion => 'Web-Begleiter';

  @override
  String get copyLink => 'Link kopieren';

  @override
  String get joinLinkCopied => 'Beitrittslink kopiert';

  @override
  String get sessionPermissions => 'SESSION-BERECHTIGUNGEN';

  @override
  String get guestPlaybackControls => 'Wiedergabesteuerung für Gäste';

  @override
  String get allowGuestsToControlPlayback =>
      'Gästen erlauben, Titel zu pausieren, abzuspielen und zu überspringen';

  @override
  String get queueReordering => 'Warteschlangen-Umsortierung';

  @override
  String get allowGuestsToReorderQueue =>
      'Gästen erlauben, die Abspielreihenfolge zu ändern';

  @override
  String get guestTrackSubmissions => 'Titeleinsendungen von Gästen';

  @override
  String get allowGuestsToSubmitTracks =>
      'Gästen erlauben, Titel zu suchen und hinzuzufügen';

  @override
  String get nameLocked => 'Name gesperrt';

  @override
  String get unlockGuestName => 'Gastnamen entsperren';

  @override
  String get lockGuestName => 'Gastnamen sperren';

  @override
  String get renameGuest => 'Gast umbenennen';

  @override
  String get removeParticipant => 'Teilnehmer entfernen';

  @override
  String get endMixtapeSession => 'Mixtape-Session beenden';

  @override
  String get invalidMixtapeQrCode => 'Ungültiger Mixtape-QR-Code';

  @override
  String get cloudCodeTab => 'Cloud-Code';

  @override
  String get nearbyWifiTab => 'WLAN in der Nähe';

  @override
  String get manualIpTab => 'Manuelle IP';

  @override
  String get yourNicknameOptional => 'Dein Spitzname (Optional)';

  @override
  String get nicknameNatoHint => 'Standardmäßig NATO-Buchstabe (z.B. Alfa)';

  @override
  String get scanQrCodeToJoin => 'QR-Code scannen zum Beitreten';

  @override
  String get cloudRoomCodeHeader => 'CLOUD-RAUMCODE';

  @override
  String get enterRoomCodePrompt =>
      'Gib den 6-stelligen Raumcode des Hosts ein.';

  @override
  String get sixLetterRoomCode => '6-stelliger Raumcode';

  @override
  String get pleaseEnterValidRoomCode =>
      'Bitte gib einen gültigen 6-stelligen Raumcode ein';

  @override
  String get joinCloudMixtape => 'Cloud-Mixtape beitreten';

  @override
  String get scanningLocalWifiForMixtapes =>
      'Lokales WLAN nach Mixtapes durchsuchen...';

  @override
  String get foundSessionsHeader => 'GEFUNDENE SESSIONS';

  @override
  String get directWifiHeader => 'DIREKTE WLAN-VERBINDUNG';

  @override
  String get hostIpAddress => 'Host-IP-Adresse';

  @override
  String get hostIpHint => 'z.B. 192.168.1.45';

  @override
  String get fourDigitRoomPin => '4-stellige Raum-PIN';

  @override
  String get roomPinHint => 'z.B. 7842';

  @override
  String get pleaseEnterHostIpAndPin => 'Bitte Host-IP und PIN eingeben';

  @override
  String get connectToSession => 'Mit Session verbinden';

  @override
  String get mixtapeLive => 'Mixtape Live';

  @override
  String get mixtapeActive => 'Mixtape Aktiv';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return 'Hinzugefügt von $nickname';
  }

  @override
  String get replay10s => '10 Sek. zurück';

  @override
  String get forward10s => '10 Sek. vor';

  @override
  String get noTracksInLibrary => 'Keine Titel in der Mediathek';

  @override
  String get importSomeMusicFirst => 'Importiere zuerst etwas Musik';

  @override
  String noTracksMatchingQuery(String query) {
    return 'Keine Titel entsprechen \"$query\"';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return 'Kann \"$title\" ohne Internetverbindung nicht abspielen.';
  }

  @override
  String get viewTracks => 'Titel anzeigen';

  @override
  String get inLibrary => 'In Mediathek';

  @override
  String get statusPlayed => 'Gespielt';

  @override
  String versionWithBuild(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return 'Version $version';
  }

  @override
  String get madeWithLove => 'Mit ❤️ von Menschen gemacht.';

  @override
  String get searchSongsArtistsAlbumsHint => 'Titel, Künstler, Alben suchen...';

  @override
  String get join => 'Beitreten';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return 'Verbunden mit Ihrem selbst gehosteten Relay unter $host.';
  }

  @override
  String get mixtapeCloudGuestsInfo =>
      'Gäste können über Mobilfunkdaten oder ein beliebiges WLAN mit einem 6-stelligen Raumcode beitreten.';

  @override
  String get mixtapeLocalWifiGuestsInfo =>
      'Gäste müssen sich im selben lokalen WLAN-Netzwerk befinden.';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return 'Relay: $host (Benutzerdefiniert kostenlos)';
  }

  @override
  String get mixtapeOfficialRelayStatus => 'Relay: api.emberaud.io (Offiziell)';

  @override
  String get sleepTimer => 'Sleeptimer';

  @override
  String get sleepTimerTurnOff => 'Timer ausschalten';

  @override
  String get sleepTimerEndOfTrack => 'Ende des aktuellen Titels';

  @override
  String get sleepTimerEndOfEpisode => 'Ende der aktuellen Episode';

  @override
  String get sleepTimerFadeOut => 'Audio ausblenden';

  @override
  String get sleepTimerFadeOutDesc =>
      'Verringert die Lautstärke schrittweise über die letzten 30 Sekunden';

  @override
  String get sleepTimerCustom => 'Benutzerdefinierte Zeit';

  @override
  String get sleepTimerAdd5Min => '+5 Min.';

  @override
  String get sleepTimerAdd15Min => '+15 Min.';

  @override
  String get sleepTimerCancelled => 'Sleeptimer ausgeschaltet';

  @override
  String sleepTimerSetFor(String time) {
    return 'Sleeptimer gestellt auf $time';
  }

  @override
  String sleepTimerActive(String time) {
    return 'Sleeptimer: $time';
  }

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten',
      one: '1 Minute',
    );
    return '$_temp0';
  }

  @override
  String get equalizer => 'Equalizer';

  @override
  String get equalizerEnable => 'Equalizer aktivieren';

  @override
  String get equalizerDescription =>
      '10-Band-Frequenzgang und Tonregler anpassen';

  @override
  String get equalizerPresets => 'Voreinstellungen';

  @override
  String get equalizerPreset => 'Voreinstellung';

  @override
  String get equalizerReset => 'Zurücksetzen';

  @override
  String get equalizerSavePreset => 'Voreinstellung speichern';

  @override
  String get equalizerPresetName => 'Name der Voreinstellung';

  @override
  String get equalizerDeletePreset => 'Voreinstellung löschen';

  @override
  String get equalizerCustom => 'Benutzerdefiniert';

  @override
  String get equalizerToneControls => 'Klangregler';

  @override
  String get equalizerBassBoost => 'Bass-Verstärkung';

  @override
  String get equalizerTrebleBoost => 'Höhen';

  @override
  String get equalizerPresetFlat => 'Flach';

  @override
  String get equalizerPresetAcoustic => 'Akustik';

  @override
  String get equalizerPresetBassBooster => 'Bass-Verstärker';

  @override
  String get equalizerPresetBassReducer => 'Bass-Dämpfer';

  @override
  String get equalizerPresetClassical => 'Klassik';

  @override
  String get equalizerPresetElectronic => 'Elektronisch';

  @override
  String get equalizerPresetHipHop => 'Hip-Hop';

  @override
  String get equalizerPresetPop => 'Pop';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetVocalBoost => 'Stimmverstärkung';

  @override
  String equalizerPresetSaved(String name) {
    return 'Voreinstellung \"$name\" gespeichert';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return 'Voreinstellung \"$name\" gelöscht';
  }

  @override
  String get favorites => 'Favoriten';

  @override
  String get favorite => 'Favorit';

  @override
  String get addToFavorites => 'Zu Favoriten hinzufügen';

  @override
  String get removeFromFavorites => 'Aus Favoriten entfernen';

  @override
  String get addedToFavorites => 'Zu Favoriten hinzugefügt';

  @override
  String get removedFromFavorites => 'Aus Favoriten entfernt';

  @override
  String get favoritesDescription => 'Deine Lieblingstitel';

  @override
  String get noFavoritesYet => 'Noch keine Favoriten';

  @override
  String get noFavoritesYetDesc =>
      'Tippe auf das Herz-Symbol bei einem Titel, um ihn zu deinen Favoriten hinzuzufügen';

  @override
  String get audioOutput => 'Audioausgabe';

  @override
  String get wirelessAudio => 'Drahtloses Audio';

  @override
  String get standardAudioOutput => 'Integrierter / Kabelgebundener Ausgang';

  @override
  String get speaker => 'Lautsprecher';

  @override
  String get headphones => 'Kopfhörer';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get castAudio => 'Cast / Drahtloses Audio';

  @override
  String connectedTo(String device) {
    return 'Verbunden mit $device';
  }

  @override
  String get airPlayOrBluetooth => 'AirPlay & Bluetooth';

  @override
  String get switchAudioDevice => 'Audiogerät wechseln';

  @override
  String get activeRoute => 'Aktiv';

  @override
  String get offlineOnlyWhenNoWifi =>
      'Heruntergeladene Inhalte nur ohne WLAN / Flugmodus abspielen';

  @override
  String get offlineOnlyWhenNoWifiDesc =>
      'Verhindert das Streamen entfernter Dateien im Flugmodus oder bei getrennter WLAN-Verbindung.';

  @override
  String get trackNotDownloadedForOfflinePlayback =>
      'Titel nicht für Offline-Wiedergabe heruntergeladen.';

  @override
  String get scrobbling => 'Scrobbeln';

  @override
  String get enableLastFm => 'Last.fm aktivieren';

  @override
  String get enableListenBrainz => 'ListenBrainz aktivieren';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Last.fm-Konto';

  @override
  String get lastFmCredentialsNotice =>
      'Ihre Anmeldedaten werden nur an Last.fm übermittelt und niemals an Dritte weitergegeben.';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'ListenBrainz-Konto';

  @override
  String get listenBrainzCredentialsNotice =>
      'Ihr Token wird nur an ListenBrainz übermittelt und niemals an Dritte weitergegeben.';

  @override
  String get logInToScrobble =>
      'Melden Sie sich an, um Ihren Musikverlauf zu scrobbeln';

  @override
  String get enterUserToken =>
      'Geben Sie das Benutzer-Token aus Ihrem ListenBrainz-Profil ein';

  @override
  String authenticatedAs(String username) {
    return 'Verbunden als $username';
  }

  @override
  String get notConnected => 'Nicht verbunden';

  @override
  String get connect => 'Verbinden';

  @override
  String get userToken => 'Benutzer-Token';

  @override
  String get scrobblePodcasts => 'Podcasts scrobbeln';

  @override
  String get scrobblePodcastsDesc =>
      'Wiedergabeverlauf für Podcast-Episoden übermitteln';

  @override
  String get scrobbleWifiOnly => 'Nur über WLAN scrobbeln';

  @override
  String get scrobbleWifiOnlyDesc =>
      'Scrobbles im Mobilfunknetz zwischenspeichern und bei WLAN-Verbindung senden';

  @override
  String get pendingScrobbles => 'Ausstehende Scrobbles';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ausstehende Scrobbles',
      one: '1 ausstehender Scrobble',
      zero: 'Keine ausstehenden Scrobbles',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc =>
      'Offline-Scrobbles werden bei erneuter Verbindung automatisch synchronisiert';

  @override
  String get flushScrobblesNow => 'Jetzt synchronisieren';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Scrobbles synchronisiert',
      one: '1 Scrobble synchronisiert',
      zero: 'Keine ausstehenden Scrobbles zum Synchronisieren',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => 'Diagnosebericht exportieren';

  @override
  String get exportDiagnosticReportSubtitle =>
      'Anonymisierten Bericht zur Fehlerbehebung erstellen und teilen';

  @override
  String get termsOfUseSubtitle =>
      'Apple Standard-EULA (App-Store-Vertrieb; Quellcode unter AGPL-3.0)';

  @override
  String get viewOnline => 'Online ansehen';

  @override
  String get offload => 'Auslagern';

  @override
  String trackOffloaded(String title) {
    return '„$title“ ausgelagert';
  }

  @override
  String offloadedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel ausgelagert',
      one: '1 Titel ausgelagert',
    );
    return '$_temp0';
  }

  @override
  String offloadingTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel werden ausgelagert...',
      one: '1 Titel wird ausgelagert...',
    );
    return '$_temp0';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count (noch $duration)',
      one: 'Noch 1 (noch $duration)',
    );
    return '$_temp0';
  }

  @override
  String get libraryGroupAlbum => 'Album';

  @override
  String get offlineOnlyDuration => 'Aktiviert lassen für';

  @override
  String get offlineOnlyDurationUntilTurnedOff => 'Bis zum Ausschalten';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc =>
      'Bleibt aktiv, bis Sie diese Einstellung ausschalten.';

  @override
  String get offlineOnlyDuration30Min => '30 Minuten';

  @override
  String get offlineOnlyDuration1Hour => '1 Stunde';

  @override
  String get offlineOnlyDuration2Hours => '2 Stunden';

  @override
  String get offlineOnlyDuration4Hours => '4 Stunden';

  @override
  String get offlineOnlyDuration8Hours => '8 Stunden';

  @override
  String get offlineOnlyDuration12Hours => '12 Stunden';

  @override
  String get offlineOnlyDuration24Hours => '24 Stunden';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return 'Wird um $time automatisch ausgeschaltet.';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return 'Wird morgen um $time automatisch ausgeschaltet.';
  }

  @override
  String get downloadAllTracks => 'Alle Titel herunterladen';

  @override
  String get mixtapeQueueDialogTitle => 'Mixtape-Warteschlange';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kommende Titel',
      one: '1 kommenden Titel',
    );
    return 'Du hast derzeit $_temp0 in deiner Warteschlange. Möchtest du eine neue Warteschlange starten oder deine aktuelle Warteschlange für diese Mixtape-Sitzung verwenden?';
  }

  @override
  String get startNewQueue => 'Neue Warteschlange';

  @override
  String get useCurrentQueue => 'Aktuelle verwenden';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return 'Gib die 4-stellige PIN vom Host-Gerät ein, um $sessionName beizutreten.';
  }

  @override
  String get confirmExternalHostTitle => 'Mit Host verbinden?';

  @override
  String confirmExternalHostMessage(String host) {
    return 'Dieser QR-Code verweist auf $host. Tritt nur Mixtape-Sitzungen von Personen bei, denen du vertraust.';
  }

  @override
  String get hideFromMixtapeSearch => 'In Mixtape-Suche ausblenden';

  @override
  String get unhideFromMixtapeSearch => 'In Mixtape-Suche einblenden';

  @override
  String get hiddenFromMixtapeSearch => 'In der Mixtape-Suche ausgeblendet';

  @override
  String get unhiddenFromMixtapeSearch => 'In der Mixtape-Suche sichtbar';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      'Lass Ember geöffnet oder starte einen Titel, damit Gäste im WLAN verbunden bleiben und suchen können.';

  @override
  String get keepScreenOn => 'Bildschirm eingeschaltet lassen';

  @override
  String get keepScreenOnWhileHostingSubtitle =>
      'Verhindert das automatische Sperren des Bildschirms während dieser Mixtape-Sitzung';

  @override
  String get keepScreenOnDefaultSubtitle =>
      'Hält den Bildschirm beim Hosten eines Mixtapes automatisch wach';

  @override
  String get mixtapeSectionGuestSearch => 'Gästesuche & Inhalte';

  @override
  String get mixtapeSectionHostingDefaults => 'Host-Standardeinstellungen';

  @override
  String get mixtapeSectionDefaultPermissions =>
      'Standard-Sitzungsberechtigungen';

  @override
  String get mixtapeSectionSessionLimits => 'Sitzungslimits';

  @override
  String get mixtapeSectionNetworkRelay => 'Netzwerk & Relay';

  @override
  String get mixtapeHiddenItemsTitle => 'In Mixtape-Suche ausgeblendet';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '$count ausgeblendet';
  }

  @override
  String get mixtapeHiddenItemsNone => 'Keine';

  @override
  String get mixtapeHiddenItemsEmpty =>
      'Keine Titel, Alben oder Künstler sind in der Mixtape-Gästesuche ausgeblendet.';

  @override
  String get mixtapeUnhideAll => 'Alle einblenden';

  @override
  String get mixtapeUnhideAllConfirm =>
      'Alle ausgeblendeten Titel, Alben und Künstler wieder in der Mixtape-Gästesuche anzeigen?';

  @override
  String get mixtapeHideExplicit => 'Explizite Titel ausblenden';

  @override
  String get mixtapeHideExplicitSubtitle =>
      'Explizite Titel aus Mixtape-Gästesuchen und -Anfragen ausschließen';

  @override
  String get mixtapeDefaultHostNickname => 'Standard-Host-Spitzname';

  @override
  String get mixtapeDefaultHostingMode => 'Standard-Hosting-Modus';

  @override
  String get mixtapeQueueStartBehavior => 'Warteschlangen-Verhalten beim Start';

  @override
  String get mixtapeQueueBehaviorAsk => 'Jedes Mal fragen';

  @override
  String get mixtapeQueueBehaviorStartNew => 'Immer neue Warteschlange starten';

  @override
  String get mixtapeQueueBehaviorUseCurrent =>
      'Immer aktuelle Warteschlange nutzen';

  @override
  String get guestTrackRemoval => 'Titel-Entfernung durch Gäste';

  @override
  String get allowGuestsToRemoveTracks =>
      'Gästen erlauben, beliebige Titel aus der Warteschlange zu entfernen';

  @override
  String get lockGuestNicknamesByDefault =>
      'Gäste-Spitznamen standardmäßig sperren';

  @override
  String get lockGuestNicknamesByDefaultSubtitle =>
      'Zugewiesene Gäste-Spitznamen gesperrt halten, bis der Host sie freigibt';

  @override
  String get mixtapeMaxGuests => 'Max. Gäste';

  @override
  String get mixtapeMaxQueueLength => 'Max. Warteschlangenlänge';

  @override
  String get mixtapeLocalServerPort => 'Lokaler WLAN-Server-Port';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535 (Standard 8080)';

  @override
  String get mixtapeInvalidPortRange =>
      'Gib einen Port zwischen 1024 und 65535 ein.';

  @override
  String get screenOrientation => 'Bildschirmausrichtung';

  @override
  String get orientationSystem => 'Automatisch';

  @override
  String get orientationSystemSubtitle => 'Gerätedrehung folgen.';

  @override
  String get orientationPortrait => 'Hochformat';

  @override
  String get orientationPortraitSubtitle => 'App im Hochformat sperren.';

  @override
  String get orientationLandscape => 'Querformat';

  @override
  String get orientationLandscapeSubtitle => 'App im Querformat sperren.';

  @override
  String get showcaseAppearanceOrientationDesc =>
      'Wähle aus, ob sich die App automatisch dreht oder im Hoch- oder Querformat gesperrt bleibt.';

  @override
  String get sourceCodeAndLicenseTitle => 'Quellcode & Lizenz (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'Freie Software unter GNU AGPL-3.0 · Quellcode auf GitHub ansehen';

  @override
  String get showcaseSourceCodeDesc =>
      'Zeige das öffentliche Quellcode-Repository von Ember Audio und die GNU AGPL-3.0-Lizenz an.';

  @override
  String get aboutLicenseTitle => 'Lizenz & Quellcode';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC.\nEmber Audio ist freie Software unter der GNU Affero General Public License v3.0 oder neuer (AGPL-3.0-or-later), mit Abschnitt-7-Ausnahmen für App-Store-Vertrieb und Plattform-SDKs. Du darfst sie unter AGPL-3.0 weitergeben und verändern. Dieses Programm wird OHNE JEGLICHE GARANTIE bereitgestellt.';

  @override
  String get aboutMediaEngineCreditsBody =>
      'Die Audiowiedergabe verlinkt dynamisch FFmpeg (GNU LGPL-3.0+) und libmpv (GNU LGPL-2.1+) über media_kit_libs_audio. Unter Open-Source-Lizenzen unten findest du die vollständigen AGPL-3.0-, LGPL-3.0-, LGPL-2.1- und Drittanbieter-Hinweise.';

  @override
  String get sourceCodeGithub => 'Quellcode (GitHub)';

  @override
  String get licenseAgplLabel => 'Lizenz (AGPL-3.0)';

  @override
  String get downloadStorageLimit => 'Download-Speicherlimit';

  @override
  String get downloadStorageLimitDesc =>
      'Maximaler Speicherplatz für heruntergeladene Audiodateien. Mindestens 500 MB Gerätespeicher bleiben immer frei.';

  @override
  String get downloadStorageLimitUnlimited => 'Unbegrenzt';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb GB';
  }

  @override
  String downloadStorageUsage(String used) {
    return '$used belegt';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return '$used von $limit belegt';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      'Begrenze, wie viel lokalen Speicher heruntergeladene Titel und Podcasts nutzen dürfen. Mindestens 500 MB Gerätespeicher bleiben immer frei.';

  @override
  String get collapsePlayer => 'Player einklappen';

  @override
  String get buffering => 'Wird gepuffert';

  @override
  String get playbackPosition => 'Wiedergabeposition';

  @override
  String get clear => 'Löschen';

  @override
  String get done => 'Fertig';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get zoomIn => 'Vergrößern';

  @override
  String get zoomOut => 'Verkleinern';

  @override
  String get switchToVisualizer => 'Zum Visualizer wechseln';

  @override
  String get switchToArtwork => 'Zum Cover wechseln';

  @override
  String get shuffleOn => 'Zufallswiedergabe: Ein';

  @override
  String get shuffleOff => 'Zufallswiedergabe: Aus';

  @override
  String get repeatOff => 'Wiederholen: Aus';

  @override
  String get repeatAll => 'Wiederholen: Alle';

  @override
  String get repeatOne => 'Wiederholen: Ein Titel';

  @override
  String get playbackStatusPlaying => 'Wiedergabe läuft';

  @override
  String get playbackStatusPaused => 'Pausiert';

  @override
  String get serverName => 'Servername';

  @override
  String fieldRequired(String field) {
    return '$field ist erforderlich';
  }

  @override
  String get invalidPortRange => 'Gültigen Port eingeben (1–65535)';

  @override
  String get invalidServerUrlScheme =>
      'URL muss mit http:// oder https:// beginnen';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort ausblenden';

  @override
  String get showFrontCover => 'Frontcover anzeigen';

  @override
  String get showBackCover => 'Rückcover anzeigen';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return '$current von $total Dateien verarbeitet ($percent%)';
  }

  @override
  String get importProcessingLibraryFiles =>
      'Mediathek-Dateien werden verarbeitet...';

  @override
  String get getStarted => 'Los geht\'s';

  @override
  String get proPlansLoadFailed =>
      'Abo-Tarife konnten nicht aus dem Store geladen werden. Bitte erneut versuchen.';

  @override
  String proRateWeekly(String price) {
    return 'Woche für $price';
  }

  @override
  String proRateMonthly(String price) {
    return 'Monat für $price';
  }

  @override
  String proRateAnnual(String price) {
    return 'Jahr für $price';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return 'Die Zahlung wird bei Kaufbestätigung über dein App-Store-Konto abgerechnet. Das Abonnement verlängert sich automatisch jede(s) $rate, sofern du nicht mindestens 24 Stunden vor Ablauf des aktuellen Zeitraums in den App-Store-Kontoeinstellungen kündigst. Du kannst dein Abonnement jederzeit in deinen Apple-ID-Kontoeinstellungen verwalten oder kündigen. Mit dem Tippen auf Weiter stimmst du dieser automatischen Verlängerung, unseren Nutzungsbedingungen (EULA) und der Datenschutzerklärung zu.';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return 'Die Zahlung wird bei Kaufbestätigung über dein Google-Play-Konto abgerechnet. Das Abonnement verlängert sich automatisch jede(s) $rate, sofern du nicht vor Ablauf des aktuellen Zeitraums in den Google-Play-Abonnements kündigst. Der Quellcode von Ember Audio steht unter GNU AGPL-3.0; dein Abonnement schaltet das gehostete Cloud-Mixtape-Relay frei.';
  }

  @override
  String get loading => 'Wird geladen';

  @override
  String get rssPreferSkipRewindControls =>
      '10-Sek.-Vor- und Zurückspulen bevorzugen';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      'Auf dem Sperrbildschirm und im Medienzentrum 10-Sekunden-Schaltflächen statt Zurück und Weiter anzeigen';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      'Zeigt bei Podcast-Episoden 10-Sekunden-Zurück- und Vorspul-Steuerungen statt Zurück und Weiter auf dem Sperrbildschirm und im Medienzentrum an.';
}
