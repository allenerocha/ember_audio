// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => 'Bibliothèque';

  @override
  String get tabMusic => 'Musique';

  @override
  String get tabRssFeeds => 'Flux RSS';

  @override
  String get navSearch => 'Recherche';

  @override
  String get navPlaylists => 'Listes';

  @override
  String get navRemote => 'Distant';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get nowPlaying => 'Lecture en cours';

  @override
  String get play => 'Lecture';

  @override
  String get pause => 'Pause';

  @override
  String get skipNext => 'Suivant';

  @override
  String get skipPrevious => 'Précédent';

  @override
  String get shuffle => 'Aléatoire';

  @override
  String get repeat => 'Répéter';

  @override
  String get queue => 'File d\'attente';

  @override
  String get emptyLibrary =>
      'Aucune piste. Importez des médias ou téléchargez depuis un serveur distant.';

  @override
  String get importMedia => 'Importer des médias';

  @override
  String get scanLibrary => 'Analyser la bibliothèque';

  @override
  String get unknownArtist => 'Artiste inconnu';

  @override
  String get unknownAlbum => 'Album inconnu';

  @override
  String get unknownTitle => 'Titre inconnu';

  @override
  String get artists => 'Artistes';

  @override
  String get albums => 'Albums';

  @override
  String get appearsOn => 'Apparaît sur';

  @override
  String get songs => 'Titres';

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artistes',
      one: '1 artiste',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    return '$count albums';
  }

  @override
  String songCount(int count) {
    return '$count titres';
  }

  @override
  String get createPlaylist => 'Créer une liste';

  @override
  String get generateMoodPlaylist => 'Générer une liste selon l\'humeur';

  @override
  String get importRemotePlaylist => 'Importer depuis le serveur';

  @override
  String get selectServer => 'Sélectionner un serveur';

  @override
  String get noRemotePlaylistsFound => 'Aucune liste trouvée sur ce serveur.';

  @override
  String get noRemoteServersConfigured => 'Aucun serveur distant configuré.';

  @override
  String get configureServerInRemote =>
      'Ajoutez un serveur dans l\'onglet Distant pour importer des listes.';

  @override
  String get importPlaylist => 'Importer la liste';

  @override
  String get importingPlaylist => 'Importation de la liste...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistes',
      one: '1 piste',
    );
    return 'Liste \"$name\" importée ($_temp0)';
  }

  @override
  String get selectMood => 'Sélectionner une humeur';

  @override
  String get regeneratePlaylist => 'Régénérer la liste';

  @override
  String get renamePlaylist => 'Renommer la liste';

  @override
  String get deletePlaylist => 'Supprimer la liste';

  @override
  String get playlistName => 'Nom de la liste';

  @override
  String get addToPlaylist => 'Ajouter à la liste';

  @override
  String get removeFromPlaylist => 'Retirer de la liste';

  @override
  String get emptyPlaylist => 'Cette liste est vide.';

  @override
  String get remoteServers => 'Serveurs distants';

  @override
  String get addServer => 'Ajouter un serveur';

  @override
  String get serverType => 'Type de serveur';

  @override
  String get token => 'Jeton (Token)';

  @override
  String get editServer => 'Modifier le serveur';

  @override
  String get host => 'Hôte';

  @override
  String get port => 'Port';

  @override
  String get username => 'Nom d\'utilisateur';

  @override
  String get password => 'Mot de passe';

  @override
  String get remoteRoot => 'Racine distante';

  @override
  String get testConnection => 'Tester la connexion';

  @override
  String get connectionSuccess => 'Connexion réussie';

  @override
  String get connectionFailed => 'Échec de la connexion';

  @override
  String get browse => 'Parcourir';

  @override
  String get download => 'Télécharger';

  @override
  String get downloads => 'Téléchargements';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get retry => 'Réessayer';

  @override
  String get visualizer => 'Visualiseur';

  @override
  String get visualizerBars => 'Barres';

  @override
  String get visualizerWaveform => 'Forme d\'onde';

  @override
  String get visualizerCircular => 'Circulaire';

  @override
  String get visualizerAlbumArtBars => 'Barres de pochette';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeSystem => 'Système';

  @override
  String get language => 'Langue';

  @override
  String get appearance => 'Apparence';

  @override
  String get colorScheme => 'Thème de couleurs';

  @override
  String get playback => 'Lecture';

  @override
  String get playbackSpeed => 'Vitesse de lecture';

  @override
  String get streamingQuality => 'Qualité du streaming';

  @override
  String get downloadQuality => 'Qualité de téléchargement';

  @override
  String get audioQualityLow => 'Basse (96 kbps)';

  @override
  String get audioQualityMedium => 'Moyenne (160 kbps)';

  @override
  String get audioQualityHigh => 'Haute (320 kbps)';

  @override
  String get audioQualityLossless => 'Sans perte';

  @override
  String get errorGeneric => 'Une erreur s\'est produite';

  @override
  String get confirmDelete => 'Voulez-vous vraiment supprimer ceci?';

  @override
  String get noServers => 'Aucun serveur configuré.';

  @override
  String get downloadQueued => 'Téléchargement en file';

  @override
  String get downloadComplete => 'Téléchargement terminé';

  @override
  String get downloadFailed => 'Échec du téléchargement';

  @override
  String get search => 'Rechercher';

  @override
  String get tracks => 'Pistes';

  @override
  String get settings => 'Réglages';

  @override
  String get resumePlayback => 'Reprendre la lecture';

  @override
  String get crossfade => 'Fondu enchaîné';

  @override
  String get normalizeVolume => 'Normaliser le volume';

  @override
  String get normalizeVolumeSubtitle =>
      'Définir le même niveau sonore pour tous les titres';

  @override
  String get volumeLevel => 'Niveau sonore';

  @override
  String get volumeLevelQuiet => 'Calme (-19 LUFS)';

  @override
  String get volumeLevelQuietDesc =>
      'Plage dynamique maximale ; idéal pour les environnements calmes';

  @override
  String get volumeLevelNormal => 'Normal (-14 LUFS)';

  @override
  String get volumeLevelNormalDesc =>
      'Standard ; plage dynamique et volume équilibrés';

  @override
  String get volumeLevelLoud => 'Élevé (-11 LUFS)';

  @override
  String get volumeLevelLoudDesc =>
      'Volume plus élevé avec limiteur de crête ; idéal pour les environnements bruyants';

  @override
  String get autoRegenerateMoodPlaylists =>
      'Régénérer automatiquement les listes d\'humeur';

  @override
  String get downloadOverWifiOnly => 'Télécharger via Wi-Fi uniquement';

  @override
  String get downloadOverWifiOnlyDesc =>
      'Restreindre les téléchargements en arrière-plan et la recherche de mises à jour au Wi-Fi';

  @override
  String get downloadNotifications => 'Notifications de téléchargement';

  @override
  String get downloadNotificationsDesc =>
      'Afficher la progression du téléchargement hors de l\'application';

  @override
  String get downloadNotificationStyle => 'Affichage de la progression';

  @override
  String get downloadNotificationStyleDesc =>
      'Choisissez comment afficher la progression hors de l\'application';

  @override
  String get downloadNotificationStyleNotifications => 'Notifications système';

  @override
  String get downloadNotificationStyleLiveActivities => 'Activités en direct';

  @override
  String get maxConcurrentDownloads => 'Limite de téléchargements simultanés';

  @override
  String get hideIncompatibleFiles => 'Masquer les fichiers incompatibles';

  @override
  String get hideIncompatibleFilesSubtitle =>
      'Filtre les fichiers dans le navigateur distant que l\'application ne peut pas lire';

  @override
  String get incompatibleFile => 'Fichier incompatible';

  @override
  String get libraryAndPerformance => 'Bibliothèque et performances';

  @override
  String get regenerateArtworkThumbnails =>
      'Régénérer les miniatures d\'illustrations';

  @override
  String get regenerateThumbnailsSubtitle =>
      'Crée des miniatures optimisées petites (128x128), moyennes (512x512) et grandes (2048x2048) pour toutes les pistes';

  @override
  String get regeneratingThumbnails =>
      'Régénération des miniatures d\'illustrations en arrière-plan...';

  @override
  String regeneratedThumbnailsCount(int count) {
    return 'Miniatures régénérées pour $count pistes';
  }

  @override
  String downloadingTab(int count) {
    return 'En cours ($count)';
  }

  @override
  String queuedTab(int count) {
    return 'En attente ($count)';
  }

  @override
  String completedTab(int count) {
    return 'Terminés ($count)';
  }

  @override
  String get clearDownloadCache => 'Vider le cache de téléchargement';

  @override
  String get clearDownloadCacheSubtitle =>
      'Supprime tous les enregistrements de téléchargement terminés de la base de données';

  @override
  String get downloadCacheCleared => 'Cache de téléchargement effacé';

  @override
  String queuedTracksCount(int count) {
    return '$count pistes ajoutées à la file d\'attente';
  }

  @override
  String get deleteTracks => 'Supprimer les pistes';

  @override
  String confirmDeleteTracksCount(int count) {
    return 'Voulez-vous vraiment supprimer définitivement ces $count pistes du disque ?';
  }

  @override
  String get editTags => 'Modifier les étiquettes';

  @override
  String get musicBrainzInfo => 'Info MusicBrainz';

  @override
  String get toggleFilter => 'Basculer le filtre';

  @override
  String get searchSongHint => 'Rechercher une chanson...';

  @override
  String get genres => 'Genres';

  @override
  String get noTracksMatchFilter => 'Aucune piste ne correspond à votre filtre';

  @override
  String discNumber(int number) {
    return 'Disque $number';
  }

  @override
  String get options => 'Options';

  @override
  String get trackInfo => 'Info sur la piste';

  @override
  String get musicBrainzEnterArtistAlbum =>
      'Veuillez entrer un nom d\'artiste et d\'album pour remplir automatiquement depuis MusicBrainz.';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return 'Aucune sortie trouvée sur MusicBrainz pour \"$artist - $album\".';
  }

  @override
  String get selectRelease => 'Sélectionner la sortie';

  @override
  String tracksCount(int count) {
    return '$count piste(s)';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return 'Aucune piste de sortie trouvée sur MusicBrainz pour \"$artist - $album\".';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    return 'Métadonnées remplies automatiquement depuis MusicBrainz ($count piste(s) correspondante(s))';
  }

  @override
  String get musicBrainzConnectionError =>
      'Impossible de se connecter à MusicBrainz. Veuillez vérifier votre connexion Internet.';

  @override
  String musicBrainzFetchFailed(String error) {
    return 'Échec de la récupération des données MusicBrainz : $error';
  }

  @override
  String get editTrackTags => 'Modifier les étiquettes de la piste';

  @override
  String editTagsCount(int count) {
    return 'Modifier les étiquettes ($count pistes)';
  }

  @override
  String get autoFill => 'Remplissage auto';

  @override
  String get title => 'Titre';

  @override
  String get titleCannotBeEditedMulti =>
      'Le titre ne peut pas être modifié pour plusieurs pistes';

  @override
  String get artist => 'Artiste';

  @override
  String get album => 'Album';

  @override
  String get trackNumberLabel => 'N° de piste';

  @override
  String get notApplicableMultiSelect => 'N/A pour la sélection multiple';

  @override
  String get discNumberLabel => 'N° de disque';

  @override
  String get genre => 'Genre';

  @override
  String get explicitContent => 'Contenu explicite';

  @override
  String updatedTagsCount(int count) {
    return 'Étiquettes mises à jour pour $count piste(s)';
  }

  @override
  String get addToQueue => 'Ajouter à la file d\'attente';

  @override
  String get failedToRecognizeFileFormat =>
      'Impossible de reconnaître le format du fichier';

  @override
  String addedToQueue(String title) {
    return '\"$title\" ajouté à la file d\'attente';
  }

  @override
  String get hide => 'Masquer';

  @override
  String trackHidden(String title) {
    return '\"$title\" masqué';
  }

  @override
  String get reorder => 'Réorganiser';

  @override
  String get goToAlbum => 'Aller à l\'album';

  @override
  String get goToArtist => 'Aller à l\'artiste';

  @override
  String get saveToLibrary => 'Enregistrer dans la bibliothèque';

  @override
  String get close => 'Fermer';

  @override
  String countryLabel(String country) {
    return 'Pays : $country';
  }

  @override
  String get noMusicBrainzData => 'Aucune donnée MusicBrainz trouvée.';

  @override
  String get artistInfo => 'Info sur l\'artiste';

  @override
  String get albumInfo => 'Info sur l\'album';

  @override
  String lengthLabel(String length) {
    return 'Durée : $length';
  }

  @override
  String releasedLabel(String date) {
    return 'Sortie : $date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers mis en file d\'attente pour le téléchargement',
      one: '1 fichier mis en file d\'attente pour le téléchargement',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => 'Déconnecter';

  @override
  String get confirmDisconnectServer =>
      'Voulez-vous vraiment vous déconnecter de ce serveur distant ?';

  @override
  String get filePickerTimeout =>
      'Le sélecteur de fichiers a expiré ou n\'a pas pu accéder aux fichiers. Veuillez vous assurer que les fichiers sont stockés localement sur votre appareil.';

  @override
  String get filePickerInaccessible =>
      'Les fichiers sélectionnés n\'ont pas pu être accédés. Veuillez vous assurer que les fichiers sont stockés localement sur votre appareil.';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped fichiers inaccessibles',
      one: '1 fichier inaccessible',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importation de $count fichiers ($_temp0 ignorés)',
      one: 'Importation de 1 fichier ($skipped fichier inaccessible ignoré)',
    );
    return '$_temp1';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importation de $count fichiers...',
      one: 'Importation de 1 fichier...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return 'Erreur du sélecteur de fichiers : $error';
  }

  @override
  String get importingMusic => 'Importation de musique';

  @override
  String selectedCount(int count) {
    return '$count sélectionné(s)';
  }

  @override
  String get deselectAll => 'Tout désélectionner';

  @override
  String get selectAll => 'Tout sélectionner';

  @override
  String get trash => 'Corbeille';

  @override
  String get queueIsEmpty => 'La file d\'attente est vide';

  @override
  String get playNext => 'Lire ensuite';

  @override
  String playingNextTrack(String title) {
    return 'Lecture suivante : $title';
  }

  @override
  String get uploadImage => 'Téléverser une image';

  @override
  String get removeImage => 'Supprimer l\'image';

  @override
  String get playlistImageUploaded => 'Image de la playlist téléversée';

  @override
  String failedToUploadImage(String error) {
    return 'Échec du téléversement de l\'image : $error';
  }

  @override
  String get playlistImageRemoved => 'Image de la playlist supprimée';

  @override
  String failedToRemoveImage(String error) {
    return 'Échec de la suppression de l\'image : $error';
  }

  @override
  String get coverImage => 'Image de couverture';

  @override
  String get remove => 'Supprimer';

  @override
  String get containerBgImage => 'Image d\'arrière-plan';

  @override
  String get reorderPlaylist => 'Réorganiser la playlist';

  @override
  String get noTracksInPlaylist => 'Aucun morceau dans la playlist';

  @override
  String addedTracksToPlaylist(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux ajoutés à $name',
      one: '1 morceau ajouté à $name',
    );
    return '$_temp0';
  }

  @override
  String get noActiveDownloads => 'Aucun téléchargement actif';

  @override
  String get noQueuedDownloads => 'Aucun téléchargement en attente';

  @override
  String get waitingInQueue => 'En attente dans la file...';

  @override
  String get noCompletedDownloads => 'Aucun téléchargement terminé';

  @override
  String get completedTapToPlay => 'Terminé · Appuyer pour lire';

  @override
  String playingFile(String fileName) {
    return 'Lecture de $fileName';
  }

  @override
  String get songFileNotFound =>
      'Fichier musical introuvable dans la bibliothèque';

  @override
  String get importingMedia => 'Importation de médias...';

  @override
  String get importFiles => 'Importer des fichiers';

  @override
  String queuedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux mis en file d\'attente',
      one: '1 morceau mis en file d\'attente',
    );
    return '$_temp0';
  }

  @override
  String trashedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux mis à la corbeille',
      one: '1 morceau mis à la corbeille',
    );
    return '$_temp0';
  }

  @override
  String deletedTracksFromDisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux supprimés du disque',
      one: '1 morceau supprimé du disque',
    );
    return '$_temp0';
  }

  @override
  String get searchArtistHint => 'Rechercher un artiste...';

  @override
  String get noArtistsMatchFilter =>
      'Aucun artiste ne correspond à votre filtre';

  @override
  String get noAlbumsMatchFilter => 'Aucun album ne correspond à votre filtre';

  @override
  String get editArtistInfo => 'Modifier les infos de l\'artiste';

  @override
  String get biography => 'Biographie';

  @override
  String get profilePicture => 'Photo de profil';

  @override
  String get change => 'Changer';

  @override
  String get setCover => 'Définir la couverture';

  @override
  String get setBackground => 'Définir l\'arrière-plan';

  @override
  String get suggestedBandcampSquare =>
      'Photos Bandcamp suggérées (Carré en premier)';

  @override
  String get suggestedBandcampRect =>
      'Photos Bandcamp suggérées (Rectangulaire en premier)';

  @override
  String get suggestedPhotos => 'Photos suggérées';

  @override
  String artistImageUploaded(String artist) {
    return 'Image d\'artiste téléversée avec succès pour $artist';
  }

  @override
  String artistImageRemoved(String artist) {
    return 'Image d\'artiste supprimée pour $artist';
  }

  @override
  String get queueArtist => 'Mettre l\'artiste en file d\'attente';

  @override
  String get uploadArtistImage => 'Téléverser l\'image d\'artiste';

  @override
  String get removeArtistImage => 'Supprimer l\'image d\'artiste';

  @override
  String get changeLinkedWebsite => 'Changer le site web lié';

  @override
  String get linkArtistWebsite => 'Lier le site web de l\'artiste';

  @override
  String get refreshArtistInfo => 'Actualiser les infos de l\'artiste';

  @override
  String get select => 'Sélectionner';

  @override
  String get trashTracks => 'Mettre les morceaux à la corbeille';

  @override
  String linkArtistTitle(String artist) {
    return 'Lier $artist';
  }

  @override
  String get linkArtistPrompt =>
      'Entrez une URL/MBID MusicBrainz ou URL Bandcamp à lier avec cet artiste :';

  @override
  String get urlOrMbidLabel => 'URL ou MBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... ou MBID ou URL Bandcamp';

  @override
  String get linkingArtistInfo =>
      'Liaison et récupération des infos de l\'artiste...';

  @override
  String errorLinkingArtist(String error) {
    return 'Erreur lors de la liaison de l\'artiste : $error';
  }

  @override
  String get successfullyLinkedArtist => 'Artiste lié avec succès';

  @override
  String get link => 'Lier';

  @override
  String get refreshingArtistInfo => 'Actualisation des infos de l\'artiste...';

  @override
  String errorRefreshingArtist(String error) {
    return 'Erreur lors de l\'actualisation de l\'artiste : $error';
  }

  @override
  String get successfullyRefreshedArtist =>
      'Infos de l\'artiste actualisées avec succès';

  @override
  String get importCompleted => 'Importation terminée avec succès';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux',
      one: '1 morceau',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · Téléchargement';
  }

  @override
  String get newestAdded => 'Plus récents';

  @override
  String get oldestAdded => 'Plus anciens';

  @override
  String get sortPlaylist => 'Trier la playlist';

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
      'MusicBrainz a renvoyé plusieurs genres. Sélectionnez un genre principal pour les tags de la piste :';

  @override
  String get apply => 'Appliquer';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pochettes',
      one: '1 pochette',
    );
    return '$_temp0';
  }

  @override
  String get allTags => 'Tous les tags';

  @override
  String get addTag => 'Ajouter un tag';

  @override
  String get tagName => 'Nom du tag';

  @override
  String get tagHint => 'ex. COMMENT';

  @override
  String get value => 'Valeur';

  @override
  String get savedLocally => 'Enregistré sur l\'appareil';

  @override
  String get remoteLocation => 'Stocké sur un serveur distant';

  @override
  String get addToLibrary => 'Ajouter à la bibliothèque';

  @override
  String get addedToLibrary => 'Ajouté à la bibliothèque';

  @override
  String get queued => 'En file d\'attente';

  @override
  String get noDownloads => 'Aucun téléchargement';

  @override
  String get currentDirectory => 'Répertoire actuel';

  @override
  String get crashReporting => 'Rapport de plantage';

  @override
  String get crashReportingSubtitle =>
      'Envoyer des rapports d\'erreur anonymes pour nous aider à corriger les problèmes.';

  @override
  String get crashReportingDialogMessage =>
      'Aidez-nous à améliorer Ember Audio en partageant des rapports d\'erreur anonymes. Aucune donnée personnelle n\'est enregistrée. Modifiable dans les paramètres.';

  @override
  String get decline => 'Refuser';

  @override
  String get accept => 'Accepter';

  @override
  String get cropPositionProfilePicture => 'Positionner la photo de profil';

  @override
  String get cropPositionImage => 'Positionner l\'image';

  @override
  String get cropPositionContainerBackground => 'Positionner l\'arrière-plan';

  @override
  String get customTag => 'Tag personnalisé';

  @override
  String get removeTag => 'Supprimer le tag';

  @override
  String get playlistDescription => 'Description';

  @override
  String get statusRunning => 'En cours';

  @override
  String get statusQueued => 'En attente';

  @override
  String get statusFailed => 'Échec';

  @override
  String get statusCompleted => 'Terminé';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => 'Mode de couleur';

  @override
  String get layoutMode => 'Mode de disposition';

  @override
  String get layoutList => 'Disposition en liste';

  @override
  String get layoutTile => 'Disposition en tuiles';

  @override
  String get density => 'Densité';

  @override
  String get densitySpacious => 'Spacieux';

  @override
  String get densitySpaciousSubtitle =>
      'Beaucoup d\'espace entre les éléments. Idéal pour les grands écrans.';

  @override
  String get densityNormal => 'Normal';

  @override
  String get densityNormalSubtitle =>
      'Éléments bien espacés et lisibles. Idéal pour les écrans moyens.';

  @override
  String get densityCompact => 'Compact';

  @override
  String get densityCompactSubtitle =>
      'Très peu d\'espace entre les éléments. Les illustrations ne seront pas affichées dans les listes. Idéal pour les petits écrans.';

  @override
  String get privacyAndDiagnostics => 'Confidentialité et diagnostic';

  @override
  String get welcomeBack => 'Bon retour.';

  @override
  String get splashWarmingUp => 'Veuillez patienter pendant le chargement...';

  @override
  String get highQualityAudio => 'Audio haute qualité';

  @override
  String get errorUnexpected => 'Erreur inattendue';

  @override
  String get errorDatabase => 'Erreur de base de données';

  @override
  String get errorFile => 'Erreur de fichier';

  @override
  String get errorNetwork => 'Erreur réseau';

  @override
  String get errorRemote => 'Erreur distante';

  @override
  String get errorPlayback => 'Erreur de lecture';

  @override
  String get errorValidation => 'Erreur de validation';

  @override
  String get errorNotFound => 'Non trouvé';

  @override
  String get sort => 'Trier';

  @override
  String get privacyPolicyTitle =>
      'Politique de confidentialité et droits des données';

  @override
  String get privacyPolicySubtitle =>
      'Consulter les informations RGPD, CCPA et droits des données';

  @override
  String get privacyPolicyOfflineTitle =>
      'Votre confidentialité et conception hors ligne';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audio est conçu comme un lecteur de musique hors ligne. Votre bibliothèque, le nombre de lectures, les listes de lecture et les paramètres sont stockés localement sur votre appareil dans une base de données SQLite chiffrée.';

  @override
  String get privacyPolicyGdprTitle => 'Conformité RGPD et CCPA';

  @override
  String get privacyPolicyGdprBody =>
      '• Propriété des données : Nous ne vendons, ne louons ni ne monétisons aucune donnée utilisateur.\n• Télémétrie et rapports de plantage : Les rapports de plantage via Firebase Crashlytics sont strictement optionnels. Vous pouvez modifier ce choix à tout moment dans Paramètres > Confidentialité et diagnostic.\n• Droit à l\'effacement : L\'effacement des données locales de l\'application supprime immédiatement les fichiers multimédias et les données stockées de votre appareil, tandis que \"Vider le cache de téléchargement\" dans les Paramètres supprime les enregistrements de fichiers téléchargés de la base de données.';

  @override
  String get privacyPolicySafeHarborTitle =>
      'Protection du droit d\'auteur et conditions distantes';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audio est un lecteur multimédia client. Les fonctionnalités de connexion distante (SFTP, Subsonic, Plex) sont conçues exclusivement pour diffuser et gérer vos serveurs personnels (NAS) et bibliothèques multimédias acquises légalement. Ember Audio n\'héberge, n\'indexe et ne distribue aucun contenu protégé par le droit d\'auteur.';

  @override
  String get privacyPolicyThirdPartyTitle => 'Services tiers et métadonnées';

  @override
  String get privacyPolicyThirdPartyBody =>
      'Les recherches de métadonnées d\'artistes et d\'albums sont effectuées via des API REST publiques autorisées (MusicBrainz et Cover Art Archive). Les marques et données de MetaBrainz Foundation sont créditées sous licences CC0 / Creative Commons.';

  @override
  String get aboutAndLegalTitle => 'À propos d\'Ember et marques déposées';

  @override
  String get aboutAndLegalSubtitle =>
      'Crédits de données, mentions de marques et licences open source';

  @override
  String get aboutMetadataCreditsTitle => 'Métadonnées musicales et crédits';

  @override
  String get aboutMetadataCreditsBody =>
      'Métadonnées d\'artistes, d\'albums et de morceaux fournies par MusicBrainz / MetaBrainz Foundation sous licences Creative Commons CC0.';

  @override
  String get aboutTrademarkNoticesTitle => 'Mentions de marques déposées';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlay est une marque d\'Apple Inc., déposée aux États-Unis et dans d\'autres pays.\n• Android Auto est une marque de Google LLC.\n• MusicBrainz et MetaBrainz sont des marques déposées de MetaBrainz Foundation Inc.\n• FFmpeg est une marque de Fabrice Bellard, créateur du projet FFmpeg.';

  @override
  String get openSourceLicenses => 'Licences open source';

  @override
  String get remoteServerNotice =>
      'Remarque : Les connexions distantes (SFTP, Subsonic, Plex) sont exclusivement destinées à la diffusion à partir de vos serveurs personnels (NAS) et bibliothèques autorisées.';

  @override
  String get importTracksPromptTitle =>
      'Importer les pistes dans la bibliothèque ?';

  @override
  String get importTracksPromptBody =>
      'Voulez-vous importer toutes les pistes trouvées depuis ce serveur distant dans votre bibliothèque ?';

  @override
  String get importTracksButton => 'Importer les pistes';

  @override
  String get importTracksNotNow => 'Pas maintenant';

  @override
  String get importFoundTracks => 'Importer les pistes trouvées';

  @override
  String tracksImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistes importées avec succès',
      one: '1 piste importée avec succès',
    );
    return '$_temp0';
  }

  @override
  String get remoteImports => 'Importations';

  @override
  String get noImports => 'Aucune importation pour le moment';

  @override
  String get clearImportHistory => 'Effacer l\'historique des importations';

  @override
  String importProgress(int processed, int total) {
    return '$processed sur $total pistes importées';
  }

  @override
  String get importingServer => 'Indexation du serveur...';

  @override
  String importErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erreurs',
      one: '1 erreur',
    );
    return '$_temp0';
  }

  @override
  String get viewImportProgress => 'Voir la progression';

  @override
  String importStarted(String serverName) {
    return 'Importation démarrée pour $serverName';
  }

  @override
  String get resumeImport => 'Reprendre l\'importation';

  @override
  String get importCancelled => 'Importation annulée';

  @override
  String get skippingExistingTracks => 'Ignorer les pistes déjà importées...';

  @override
  String get unsubscribePodcast => 'Se désabonner du podcast';

  @override
  String confirmUnsubscribePodcast(String title) {
    return 'Voulez-vous vraiment vous désabonner de « $title » ?';
  }

  @override
  String get unsubscribe => 'Se désabonner';

  @override
  String get deleteDownload => 'Supprimer le téléchargement';

  @override
  String get markAsPlayed => 'Marquer comme lu';

  @override
  String get unhide => 'Démasquer';

  @override
  String get unsubscribeRssFeed => 'Se désabonner du flux RSS';

  @override
  String get sortEpisodes => 'Trier les épisodes';

  @override
  String get sortNewestFirst => 'Les plus récents d\'abord';

  @override
  String get sortOldestFirst => 'Les plus anciens d\'abord';

  @override
  String get noEpisodesInFeed => 'Aucun épisode trouvé dans ce flux RSS.';

  @override
  String get addRssPodcastFeed => 'Ajouter un flux de podcast RSS';

  @override
  String get enterRssFeedUrlDescription =>
      'Entrez l\'URL d\'un flux RSS pour vous abonner à une chaîne de podcasts :';

  @override
  String get feedUrl => 'URL du flux';

  @override
  String get orPickPopularFeed => 'Ou choisissez un flux populaire :';

  @override
  String get subscribe => 'S\'abonner';

  @override
  String get playLatestEpisode => 'Lire le dernier épisode';

  @override
  String get addRssFeed => 'Ajouter un flux RSS';

  @override
  String get noRssFeedsSubscribed => 'Aucun flux RSS abonné';

  @override
  String get subscribeRssFeedsDescription =>
      'Abonnez-vous à des flux RSS de podcasts pour écouter les épisodes directement dans Ember Audio.';

  @override
  String get subscribedPodcasts => 'Podcasts abonnés';

  @override
  String subscribedPodcastsCount(int count) {
    return 'Podcasts abonnés ($count)';
  }

  @override
  String get refreshAllFeeds => 'Actualiser tous les flux';

  @override
  String get podcast => 'Podcast';

  @override
  String episodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count épisodes',
      one: '1 épisode',
    );
    return '$_temp0';
  }

  @override
  String get episodes => 'Épisodes';

  @override
  String get rssCheckNewEpisodes =>
      'Rechercher de nouveaux épisodes en arrière-plan';

  @override
  String get rssCheckNewEpisodesDesc =>
      'Vérifier régulièrement en arrière-plan si de nouveaux épisodes sont disponibles';

  @override
  String get rssCheckFrequency => 'Fréquence de vérification';

  @override
  String get rssCheckFrequencyDesc =>
      'Fréquence de recherche des nouveaux épisodes en arrière-plan';

  @override
  String get rssInterval15Min => '15 min';

  @override
  String get rssInterval30Min => '30 min';

  @override
  String get rssInterval1Hour => '1 heure';

  @override
  String get rssInterval4Hours => '4 heures';

  @override
  String get rssInterval6Hours => '6 heures';

  @override
  String get rssInterval12Hours => '12 heures';

  @override
  String get rssIntervalOncePerDay => 'Une fois par jour';

  @override
  String get rssShowNotification =>
      'Afficher une notification pour les nouveaux épisodes';

  @override
  String get rssShowNotificationDesc =>
      'Notifier lorsqu\'un nouvel épisode est publié sur un flux abonné';

  @override
  String get rssAutoDownload =>
      'Télécharger automatiquement les nouveaux épisodes';

  @override
  String get rssAutoDownloadDesc =>
      'Télécharger les fichiers audio des nouveaux épisodes trouvés sur les flux abonnés';

  @override
  String get deleteCompletedPodcastDownloads =>
      'Supprimer les épisodes de podcast terminés';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      'Supprimer les fichiers audio locaux de l\'appareil après lecture ; les épisodes restent dans le flux pour le streaming.';

  @override
  String get lyrics => 'Paroles';

  @override
  String get lyricsSynced => 'Synchronisé';

  @override
  String get lyricsUnsynced => 'Non synchronisé';

  @override
  String get noLyricsFound => 'Aucune parole trouvée';

  @override
  String get selectLrcFile => 'Sélectionner un fichier .lrc';

  @override
  String get backToPlayer => 'Retour au lecteur';

  @override
  String get setLyricsManually => 'Définir les paroles (manuellement)';

  @override
  String get setLyricsFile =>
      'Définir le fichier de paroles (Synchronisé/Non synchronisé *.lrc)';

  @override
  String get lyricsFileLoadedSuccess => 'Fichier de paroles chargé avec succès';

  @override
  String failedToLoadLyrics(String error) {
    return 'Échec du chargement des paroles : $error';
  }

  @override
  String get assignLyricsToTrack => 'Attribuer les paroles à la piste';

  @override
  String get searchTracksHint => 'Rechercher des pistes...';

  @override
  String lyricsAssignedToTrack(String title) {
    return 'Paroles attribuées à « $title »';
  }

  @override
  String failedToAssignLyrics(String error) {
    return 'Échec de l\'attribution des paroles : $error';
  }

  @override
  String failedToLoadTracks(String error) {
    return 'Échec du chargement des pistes : $error';
  }

  @override
  String get unexpectedErrorOccurred => 'Une erreur inattendue est survenue';

  @override
  String get lyricsSavedSuccess => 'Paroles enregistrées avec succès';

  @override
  String failedToSaveLyrics(String error) {
    return 'Échec de l\'enregistrement des paroles : $error';
  }

  @override
  String editLyricsTitle(String title) {
    return 'Modifier les paroles - $title';
  }

  @override
  String get addLyricLine => 'Ajouter une ligne de paroles';

  @override
  String get saveLyrics => 'Enregistrer les paroles';

  @override
  String get setCurrentScrubberTime =>
      'Définir la position actuelle du lecteur';

  @override
  String get lyricLineTextHint => 'Texte de la ligne de paroles...';

  @override
  String get deleteLine => 'Supprimer la ligne';

  @override
  String get notAvailableOffline => 'Non disponible hors ligne';

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistes',
      one: '1 piste',
    );
    return '$_temp0';
  }

  @override
  String get selectTrackToAssignLyrics =>
      'Sélectionnez une piste pour lui attribuer ces paroles';

  @override
  String get justNow => 'À l\'instant';

  @override
  String minutesAgo(int count) {
    return 'il y a $count min';
  }

  @override
  String hoursAgo(int count) {
    return 'il y a $count h';
  }

  @override
  String get yesterday => 'Hier';

  @override
  String get offloadUnusedDownloads =>
      'Décharger les téléchargements inutilisés';

  @override
  String get offloadUnusedDownloadsSubtitle =>
      'Décharger automatiquement les pistes et podcasts téléchargés s\'ils n\'ont pas été écoutés depuis un moment';

  @override
  String get libraryGrouping => 'Regroupement de la bibliothèque';

  @override
  String get libraryGroupingSubtitle =>
      'Regrouper les artistes dans la bibliothèque par artiste de la piste ou artiste de l\'album';

  @override
  String get libraryGroupArtist => 'Artiste';

  @override
  String get libraryGroupAlbumArtist => 'Artiste de l\'album';

  @override
  String get offloadNever => 'Jamais';

  @override
  String get offload1Week => '1 semaine';

  @override
  String get offload1Month => '1 mois';

  @override
  String get offload6Months => '6 mois';

  @override
  String get offload1Year => '1+ an';

  @override
  String get viewTrash => 'Voir la corbeille';

  @override
  String get viewTrashSubtitle =>
      'Afficher et gérer les morceaux marqués pour suppression';

  @override
  String get restore => 'Restaurer';

  @override
  String get restoreTracks => 'Restaurer les morceaux';

  @override
  String restoredTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux restaurés',
      one: '1 morceau restauré',
    );
    return '$_temp0';
  }

  @override
  String get deletePermanently => 'Supprimer définitivement';

  @override
  String get trashEmpty => 'La corbeille est vide';

  @override
  String get trashEmptySubtitle =>
      'Les morceaux dans la corbeille apparaîtront ici pendant 7 jours avant suppression définitive';

  @override
  String trashDaysRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours restants',
      one: '1 jour restant',
    );
    return '$_temp0';
  }

  @override
  String trashHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heures restantes',
      one: '1 heure restante',
    );
    return '$_temp0';
  }

  @override
  String trashMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes restantes',
      one: '1 minute restante',
    );
    return '$_temp0';
  }

  @override
  String get trashDeletingSoon => 'Suppression imminente';

  @override
  String get showcaseSkip => 'Passer';

  @override
  String get showcaseNext => 'Suivant';

  @override
  String get showcaseLibraryTabsDesc =>
      'Basculez entre les vues Morceaux, Albums, Artistes et Genres.';

  @override
  String get showcaseFilterDesc =>
      'Filtrez la bibliothèque par titre d\'album, artiste ou tags.';

  @override
  String get showcaseLibraryMixtapeDesc =>
      'Démarrez ou rejoignez une session Mixtape collaborative pour synchroniser la lecture avec vos amis.';

  @override
  String get showcaseImportMediaDesc =>
      'Analysez les dossiers de l\'appareil ou les serveurs distants pour ajouter des morceaux.';

  @override
  String get showcaseSearchDesc =>
      'Recherchez des morceaux, albums et artistes dans toute votre collection musicale.';

  @override
  String get showcaseArtistHeaderDesc =>
      'Écoutez tous les morceaux de l\'artiste, mélangez la discographie ou modifiez les détails.';

  @override
  String get showcaseArtistAlbumsFilterDesc =>
      'Filtrez rapidement la liste des albums de l\'artiste.';

  @override
  String get showcaseAlbumHeaderDesc =>
      'Lisez tous les morceaux de l\'album, mélangez ou modifiez les métadonnées.';

  @override
  String get showcaseAlbumTracksFilterDesc =>
      'Filtrez rapidement les morceaux de cet album.';

  @override
  String get showcaseTrashDesc =>
      'Sélectionnez les morceaux supprimés pour les restaurer ou les effacer définitivement.';

  @override
  String get showcasePlaylistsAddDesc =>
      'Créez des playlists standards ou des playlists d\'ambiance générées par l\'IA.';

  @override
  String get showcasePlaylistHeaderDesc =>
      'Lisez, mélangez, renommez ou exportez votre playlist.';

  @override
  String get showcasePlaylistFilterDesc =>
      'Recherchez et réorganisez les morceaux de cette playlist.';

  @override
  String get showcaseNowPlayingScrubberDesc =>
      'Naviguez dans la piste et visualisez la progression de la lecture.';

  @override
  String get showcaseNowPlayingControlsDesc =>
      'Lisez, mettez en pause, changez de piste et activez le mode aléatoire ou répétition.';

  @override
  String get showcaseNowPlayingQueueDesc =>
      'Ouvrez la file d\'attente pour afficher, réordonner et gérer les morceaux à venir.';

  @override
  String get showcaseNowPlayingLyricsDesc =>
      'Affichez les paroles synchronisées des morceaux ou les notes de l\'épisode de podcast.';

  @override
  String get showcaseNowPlayingSleepTimerDesc =>
      'Programmez une mise en veille pour suspendre la lecture après une durée ou à la fin du morceau.';

  @override
  String get showcaseLrcTrackPickerDesc =>
      'Recherchez un morceau de la bibliothèque auquel associer ce fichier de paroles LRC.';

  @override
  String get showcaseLyricsSaveDesc =>
      'Enregistrez les horodatages LRC synchronisés dans les tags audio ou le fichier.';

  @override
  String get showcaseLyricsWaveformDesc =>
      'Faites défiler la forme d\'onde audio pour ajuster précisément la synchronisation.';

  @override
  String get showcaseLyricsLinesDesc =>
      'Touchez les lignes pour synchroniser les paroles avec la lecture en temps réel.';

  @override
  String get showcaseRemoteAddServerDesc =>
      'Ajoutez de nouveaux serveurs distants WebDAV, Subsonic ou Plex.';

  @override
  String get showcaseRemoteServersDesc =>
      'Explorez vos bibliothèques distantes, écoutez en streaming ou téléchargez des morceaux.';

  @override
  String get showcaseRemoteServerTypeDesc =>
      'Sélectionnez le protocole de serveur : SFTP pour un accès direct SSH, Subsonic ou Plex.';

  @override
  String get showcaseRemoteBrowsePathDesc =>
      'Répertoire distant actuel et nom du serveur.';

  @override
  String get showcaseRemoteBrowseActionsDesc =>
      'Importez des fichiers audio dans la bibliothèque ou consultez les téléchargements en cours.';

  @override
  String get showcaseRemoteDownloadsDesc =>
      'Suivez les téléchargements actifs, en attente, échoués et terminés.';

  @override
  String get showcaseRemoteImportsDesc =>
      'Suivez la synchronisation en arrière-plan, l\'extraction des métadonnées et l\'indexation.';

  @override
  String get showcaseRssFeedHeaderDesc =>
      'Consultez les détails du podcast, écoutez le dernier épisode ou actualisez les métadonnées.';

  @override
  String get showcaseRssFeedSearchDesc =>
      'Recherchez parmi les épisodes et triez par date de publication.';

  @override
  String get showcaseAppearanceThemeDesc =>
      'Choisissez entre le thème dynamique du système, le mode clair ou le mode sombre.';

  @override
  String get showcaseAppearanceLayoutDesc =>
      'Basculez entre l\'affichage compact en liste et l\'affichage en grille.';

  @override
  String get showcaseColorSchemeDesc =>
      'Choisissez une palette de couleurs d\'accentuation pour l\'ensemble de l\'interface.';

  @override
  String get showcaseVisualizerStyleDesc =>
      'Sélectionnez le style de visualiseur audio : barres, forme d\'onde, circulaire ou barres d\'album.';

  @override
  String get showcasePlaybackQualityDesc =>
      'Définissez la qualité audio de streaming par défaut pour la lecture à distance.';

  @override
  String get showcasePlaybackBehaviorDesc =>
      'Activez la reprise de lecture et les transitions en fondu entre les morceaux.';

  @override
  String get showcaseDownloadsQualityDesc =>
      'Sélectionnez le format et la qualité audio pour le stockage hors ligne.';

  @override
  String get showcaseDownloadsConcurrencyDesc =>
      'Limitez les téléchargements simultanés pour préserver la bande passante et la batterie.';

  @override
  String get showcaseRssAutoCheckDesc =>
      'Vérifiez automatiquement les nouveaux épisodes de podcast en arrière-plan.';

  @override
  String get showcaseRssAutoDownloadDesc =>
      'Téléchargez automatiquement les nouveaux épisodes dès leur publication.';

  @override
  String get showcaseOffloadDownloadsDesc =>
      'Supprimez automatiquement les téléchargements non écoutés pour libérer de l\'espace.';

  @override
  String get showcaseTrashBinDesc =>
      'Gérez les morceaux supprimés, restaurez-les ou videz définitivement la corbeille.';

  @override
  String get showcaseCrashReportingDesc =>
      'Activez ou désactivez les rapports d\'erreurs et de diagnostic anonymes.';

  @override
  String get showcaseMixtapeHostDesc =>
      'Hébergez une session d\'écoute collaborative pour diffuser de la musique et synchroniser la lecture avec vos amis.';

  @override
  String get showcaseMixtapeJoinDesc =>
      'Rejoignez une session Mixtape active via un code PIN à 6 chiffres ou un code QR pour écouter ensemble en direct.';

  @override
  String get showcaseEqualizerEnableDesc =>
      'Activez ou désactivez l\'égalisation audio personnalisée et le traitement DSP sonore.';

  @override
  String get showcaseEqualizerPresetsDesc =>
      'Choisissez parmi des préréglages sonores optimisés comme Bass Boost, Vocal ou Rock, ou enregistrez votre préréglage.';

  @override
  String get showcaseEqualizerBandsDesc =>
      'Ajustez précisément chaque curseur de fréquence pour sculpter le rendu sonore selon vos préférences.';

  @override
  String get showcaseScrobblingLastFmDesc =>
      'Connectez votre compte Last.fm pour enregistrer automatiquement vos écoutes et synchroniser votre historique.';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      'Saisissez votre jeton d\'utilisateur ListenBrainz pour partager vos écoutes ouvertes et découvrir des analyses musicales.';

  @override
  String get showcaseNowPlayingSpeedDesc =>
      'Ajustez la vitesse de lecture audio de 0,5x à 2,0x.';

  @override
  String get showcaseAppearanceDensityDesc =>
      'Configurez la densité d\'information et l\'espacement visuel dans les listes et commandes.';

  @override
  String get showcasePlaybackCrossfadeDesc =>
      'Activez des transitions en fondu enchaîné harmonieuses entre les morceaux consécutifs.';

  @override
  String get showcasePlaybackNormalizeDesc =>
      'Équilibrez automatiquement le volume sonore afin d\'éviter les écarts de niveau entre albums.';

  @override
  String get showcasePlaybackMoodPlaylistDesc =>
      'Actualisez automatiquement les listes de lecture intelligentes selon vos habitudes d\'écoute.';

  @override
  String get showcasePlaybackOfflineOnlyDesc =>
      'Limitez la lecture audio aux morceaux téléchargés en local en l\'absence de réseau Wi-Fi.';

  @override
  String get showcasePlaybackEqualizerDesc =>
      'Ouvrez l\'égaliseur graphique pour ajuster les fréquences, les préréglages et l\'amplification des basses.';

  @override
  String get showcaseDownloadsWifiOnlyDesc =>
      'Évitez la consommation de données mobiles en limitant téléchargements et vérifications au Wi-Fi.';

  @override
  String get showcaseDownloadsNotificationsDesc =>
      'Recevez des notifications ou des activités en direct pour suivre la progression de vos téléchargements.';

  @override
  String get showcaseDownloadsIncompatibleDesc =>
      'Masquez automatiquement les fichiers non pris en charge lors de la navigation sur les serveurs.';

  @override
  String get showcaseDownloadsDeleteCompletedDesc =>
      'Supprimez automatiquement les épisodes de podcast téléchargés dès la fin de leur lecture.';

  @override
  String get showcaseDownloadsClearCacheDesc =>
      'Nettoyez le cache et les téléchargements audio terminés pour libérer de l\'espace de stockage.';

  @override
  String get showcaseRssFrequencyDesc =>
      'Choisissez la fréquence à laquelle l\'application vérifie la sortie de nouveaux épisodes de podcast.';

  @override
  String get showcaseRssNotificationDesc =>
      'Recevez des notifications système dès que de nouveaux épisodes de podcast sont disponibles.';

  @override
  String get showcaseLibraryGroupingDesc =>
      'Déterminez si les artistes sont regroupés principalement par artiste du morceau ou de l\'album.';

  @override
  String get showcaseRegenerateThumbnailsDesc =>
      'Régénérez toutes les vignettes de pochettes d\'albums en cache pour accélérer la bibliothèque.';

  @override
  String get showcasePrivacyPolicyDesc =>
      'Consultez notre politique de confidentialité transparente et les mesures de sécurité de vos données.';

  @override
  String get showcaseTermsOfUseDesc =>
      'Consultez le Contrat de licence d\'utilisateur final (CLUF) standard d\'Apple et les mentions légales.';

  @override
  String get showcaseAboutLegalDesc =>
      'Consultez la version de l\'application, les licences open-source et les mentions légales.';

  @override
  String get showcaseExportDiagnosticsDesc =>
      'Générez et exportez des rapports de diagnostic et l\'état de l\'appareil pour faciliter le dépannage.';

  @override
  String get showcaseResetToursDesc =>
      'Réinitialisez toutes les visites guidées pour réafficher les présentations de fonctionnalités.';

  @override
  String get showcaseScrobblePrefsDesc =>
      'Gérez les préférences de scrobbling pour les podcasts et limitez l\'envoi aux réseaux Wi-Fi.';

  @override
  String get showcaseScrobbleQueueDesc =>
      'Affichez les écoutes en attente dans la file hors ligne et synchronisez-les immédiatement.';

  @override
  String get showcaseEqualizerToneDesc =>
      'Renforcez la présence des basses ou éclaircissez les aigus grâce à des curseurs dédiés.';

  @override
  String get showcaseMiniPlayerFavoriteDesc =>
      'Appuyez sur l\'icône de cœur pour ajouter ou retirer rapidement ce morceau de vos favoris.';

  @override
  String get showcaseAlbumFavoriteDesc =>
      'Appuyez sur l\'icône de cœur pour ajouter ou retirer rapidement cet album de vos favoris.';

  @override
  String get resetFeatureTours => 'Réinitialiser les visites guidées';

  @override
  String get resetFeatureToursSubtitle =>
      'Réactiver les guides interactifs de fonctionnalités sur toutes les pages';

  @override
  String get featureToursResetSuccess =>
      'Visites guidées réinitialisées. Elles s\'afficheront à nouveau sur chaque page.';

  @override
  String get pauseEpisode => 'Mettre l\'épisode en pause';

  @override
  String noEpisodesMatching(String query) {
    return 'Aucun épisode ne correspond à \"$query\"';
  }

  @override
  String podcastEpisodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count épisodes',
      one: '1 épisode',
    );
    return '$_temp0';
  }

  @override
  String get pullDownToRefreshFeed =>
      'Glisser vers le bas pour actualiser le flux';

  @override
  String get episodeDescription => 'Description de l’épisode';

  @override
  String get noDescriptionAvailable =>
      'Aucune description disponible pour cet épisode.';

  @override
  String get enableNotifications => 'Activer les notifications';

  @override
  String get disableNotifications => 'Désactiver les notifications';

  @override
  String get enableAutoDownload => 'Activer le téléchargement automatique';

  @override
  String get disableAutoDownload => 'Désactiver le téléchargement automatique';

  @override
  String get viewDescription => 'Voir la description';

  @override
  String get viewDownloaded => 'Voir les téléchargements';

  @override
  String get viewAll => 'Tout afficher';

  @override
  String get downloaded => 'Téléchargé';

  @override
  String get noDownloadedEpisodes => 'Aucun épisode téléchargé';

  @override
  String get proUnlockedTitle =>
      '🔥 Bienvenue dans Ember Pro ! Cloud Mixtapes débloqué.';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated =>
      'Toutes les fonctionnalités premium sont désormais débloquées. Jouez avec vos amis grâce au relais dans le cloud !';

  @override
  String get proPaywallHeadline =>
      'Hébergez des Cloud Mixtapes\noù que vous soyez';

  @override
  String get proPaywallSubheadline =>
      'Écoutez ensemble sur différents réseaux Wi-Fi et mobiles sans aucune configuration.';

  @override
  String get proFeatureCrossNetworkRelayTitle => 'Relais inter-réseaux';

  @override
  String get proFeatureCrossNetworkRelayDesc =>
      'Les invités se connectent instantanément avec un code à 6 lettres depuis n\'importe quel réseau.';

  @override
  String get proFeatureSyncPlaybackTitle =>
      'Lecture synchronisée sous les 50 ms';

  @override
  String get proFeatureSyncPlaybackDesc =>
      'Propulsé par Cloudflare Durable Objects pour une file d\'attente et des votes sans latence.';

  @override
  String get proFeatureArtworkStreamingTitle =>
      'Diffusion des pochettes en direct';

  @override
  String get proFeatureArtworkStreamingDesc =>
      'Encode et diffuse automatiquement les pochettes haute résolution aux invités.';

  @override
  String get proFeatureUnlimitedFriendsTitle => 'Amis illimités';

  @override
  String get proFeatureUnlimitedFriendsDesc =>
      'Seul l\'hôte a besoin de Pro — tous vos amis rejoignent gratuitement.';

  @override
  String get proPlanAnnual => 'Annuel';

  @override
  String get proPlanAnnualBadge => 'MEILLEURE OFFRE • ÉCONOMISEZ 68%';

  @override
  String get proPlanMonthly => 'Mensuel';

  @override
  String get proPlanMonthlyBadge => 'ÉCONOMISEZ 30%';

  @override
  String get proPlanWeekly => 'Hebdomadaire';

  @override
  String get proPlanWeeklySubtitle => 'Flexible, annulable à tout moment';

  @override
  String get proConnectingToStore =>
      'Connexion à la boutique... (Configurez StoreKit IAP dans App Store Connect)';

  @override
  String get proContinueButton => 'Continuer avec Ember Pro';

  @override
  String get restorePurchases => 'Restaurer les achats';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String get proSubscriptionDisclaimer =>
      'L\'abonnement se renouvelle automatiquement. Annulez à tout moment dans les paramètres Apple App Store ou Google Play.';

  @override
  String get termsOfUseEula => 'Conditions d\'utilisation (CLUF)';

  @override
  String get cloudRelayServer => 'Serveur relais Cloud';

  @override
  String get cloudRelayServerNotice =>
      'Le relais officiel (api.emberaud.io) nécessite un abonnement Ember Pro. Si vous avez cloné le projet et déployé votre serveur sur Cloudflare ou VPS, saisissez ici votre domaine pour héberger gratuitement.';

  @override
  String get customServerDomain => 'Domaine de serveur personnalisé';

  @override
  String get customServerDomainHint => 'ex. mixtape.votredomaine.com';

  @override
  String get resetToDefault => 'Rétablir par défaut';

  @override
  String get mixtapeSessions => 'Sessions Mixtape';

  @override
  String get collaborativeListening => 'Écoute collaborative';

  @override
  String get collaborativeListeningSubtitle =>
      'Partagez la musique via le Cloud ou Wi-Fi local sans aucun compte requis.';

  @override
  String get startMixtape => 'Lancer une Mixtape';

  @override
  String get startMixtapeSubtitle =>
      'Hébergez la lecture et permettez à vos amis d\'ajouter et voter pour des titres';

  @override
  String get hostDisplayName => 'Nom d\'affichage de l\'hôte';

  @override
  String get hostDisplayNameHint => 'ex. Alex';

  @override
  String get cloud => 'Cloud';

  @override
  String get selfHostedBadge => 'AUTO-HÉBERGÉ';

  @override
  String get localWiFi => 'Wi-Fi local';

  @override
  String get startMixtapeButton => 'Démarrer la Mixtape';

  @override
  String get joinMixtape => 'Rejoindre une Mixtape';

  @override
  String get joinMixtapeSubtitle =>
      'Connectez-vous à une session à proximité ou entrez un code PIN';

  @override
  String get findAndJoinSessions => 'Trouver et rejoindre des sessions';

  @override
  String addedToMixtapeTrack(String title) {
    return 'Ajouté à la Mixtape : $title';
  }

  @override
  String get typeAboveToSearchHost =>
      'Tapez ci-dessus pour chercher dans la bibliothèque de l\'hôte';

  @override
  String noTracksFoundMatching(String query) {
    return 'Aucun titre trouvé correspondant à « $query »';
  }

  @override
  String get changeYourNickname => 'Changer votre pseudo';

  @override
  String get nickname => 'Pseudo';

  @override
  String get enterYourNickname => 'Entrez votre pseudo';

  @override
  String get mixtapeSession => 'Session Mixtape';

  @override
  String get notConnectedToMixtape => 'Non connecté à une session Mixtape';

  @override
  String hostMixtapeTitle(String nickname) {
    return 'Mixtape de $nickname';
  }

  @override
  String get searchHostLibraryAndAdd =>
      'Chercher dans la bibliothèque de l\'hôte et ajouter';

  @override
  String get nowPlayingOnHost => 'EN LECTURE SUR L\'HÔTE';

  @override
  String get noTrackPlaying => 'Aucun titre en lecture';

  @override
  String get waitingForHostMusic =>
      'En attente de musique lancée par l\'hôte...';

  @override
  String get yourIdentity => 'VOTRE IDENTITÉ';

  @override
  String get nameLockedByHost => 'Nom verrouillé par l\'hôte';

  @override
  String get locked => 'Verrouillé';

  @override
  String get rename => 'Renommer';

  @override
  String get lockedByHost => 'Verrouillé par l\'hôte';

  @override
  String participantsHeaderCount(int count) {
    return 'PARTICIPANTS ($count)';
  }

  @override
  String get youBadge => 'Vous';

  @override
  String get hostBadge => 'Hôte';

  @override
  String get renameYourself => 'Changer votre pseudo';

  @override
  String get leaveMixtape => 'Quitter la Mixtape';

  @override
  String get manageGuest => 'Gérer l\'invité';

  @override
  String get guestNickname => 'Pseudo de l\'invité';

  @override
  String get enterNewNickname => 'Entrez un nouveau pseudo';

  @override
  String get lockName => 'Verrouiller le nom';

  @override
  String get preventGuestRenaming => 'Empêcher l\'invité de modifier son nom';

  @override
  String get mixtapeHost => 'Hôte Mixtape';

  @override
  String get noActiveHostSession => 'Aucune session d\'hôte active';

  @override
  String get cloudHostingBadge => 'HÉBERGEMENT CLOUD';

  @override
  String get hostingBadge => 'HÉBERGEMENT';

  @override
  String get roomCodeHeader => 'CODE DU SALON';

  @override
  String get roomPinHeader => 'PIN DU SALON';

  @override
  String get copyCode => 'Copier le code';

  @override
  String get copyPin => 'Copier le PIN';

  @override
  String get roomCodeCopied => 'Code du salon copié dans le presse-papiers';

  @override
  String get roomPinCopied => 'PIN du salon copié dans le presse-papiers';

  @override
  String get scanToJoinCloud =>
      'Scannez ou ouvrez le lien depuis n\'importe où pour rejoindre';

  @override
  String get scanToJoinLocal =>
      'Scannez avec Ember Audio pour rejoindre la session';

  @override
  String get directJoinLink => 'Lien direct d\'accès';

  @override
  String get webCompanion => 'Compagnon Web';

  @override
  String get copyLink => 'Copier le lien';

  @override
  String get joinLinkCopied => 'Lien copié dans le presse-papiers';

  @override
  String get sessionPermissions => 'PERMISSIONS DE LA SESSION';

  @override
  String get guestPlaybackControls => 'Contrôles de lecture pour les invités';

  @override
  String get allowGuestsToControlPlayback =>
      'Permettre aux invités de mettre en pause, lire et passer';

  @override
  String get queueReordering => 'Réorganisation de la file';

  @override
  String get allowGuestsToReorderQueue =>
      'Permettre aux invités de modifier l\'ordre des morceaux';

  @override
  String get guestTrackSubmissions => 'Ajout de morceaux par les invités';

  @override
  String get allowGuestsToSubmitTracks =>
      'Permettre aux invités de rechercher et ajouter des morceaux';

  @override
  String get nameLocked => 'Nom verrouillé';

  @override
  String get unlockGuestName => 'Déverrouiller le nom de l\'invité';

  @override
  String get lockGuestName => 'Verrouiller le nom de l\'invité';

  @override
  String get renameGuest => 'Renommer l\'invité';

  @override
  String get removeParticipant => 'Retirer le participant';

  @override
  String get endMixtapeSession => 'Terminer la session Mixtape';

  @override
  String get invalidMixtapeQrCode => 'Code QR Mixtape non valide';

  @override
  String get cloudCodeTab => 'Code Cloud';

  @override
  String get nearbyWifiTab => 'Wi-Fi à proximité';

  @override
  String get manualIpTab => 'IP manuelle';

  @override
  String get yourNicknameOptional => 'Votre pseudo (Facultatif)';

  @override
  String get nicknameNatoHint => 'Lettre OTAN par défaut (ex. Alfa)';

  @override
  String get scanQrCodeToJoin => 'Scanner le code QR pour rejoindre';

  @override
  String get cloudRoomCodeHeader => 'CODE SALON CLOUD';

  @override
  String get enterRoomCodePrompt =>
      'Entrez le code à 6 lettres fourni par l\'hôte.';

  @override
  String get sixLetterRoomCode => 'Code de salon à 6 lettres';

  @override
  String get pleaseEnterValidRoomCode =>
      'Veuillez entrer un code de salon valide à 6 lettres';

  @override
  String get joinCloudMixtape => 'Rejoindre Cloud Mixtape';

  @override
  String get scanningLocalWifiForMixtapes =>
      'Recherche de Mixtapes sur le Wi-Fi local...';

  @override
  String get foundSessionsHeader => 'SESSIONS TROUVÉES';

  @override
  String get directWifiHeader => 'CONNEXION WI-FI DIRECTE';

  @override
  String get hostIpAddress => 'Adresse IP de l\'hôte';

  @override
  String get hostIpHint => 'ex. 192.168.1.45';

  @override
  String get fourDigitRoomPin => 'PIN de salon à 4 chiffres';

  @override
  String get roomPinHint => 'ex. 7842';

  @override
  String get pleaseEnterHostIpAndPin =>
      'Veuillez entrer l\'IP et le PIN de l\'hôte';

  @override
  String get connectToSession => 'Se connecter à la session';

  @override
  String get mixtapeLive => 'Mixtape en direct';

  @override
  String get mixtapeActive => 'Mixtape active';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return 'Ajouté par $nickname';
  }

  @override
  String get replay10s => 'Reculer de 10 s';

  @override
  String get forward10s => 'Avancer de 10 s';

  @override
  String get noTracksInLibrary => 'Aucun titre dans la bibliothèque';

  @override
  String get importSomeMusicFirst => 'Importez d\'abord de la musique';

  @override
  String noTracksMatchingQuery(String query) {
    return 'Aucun titre ne correspond à « $query »';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return 'Impossible de lire « $title » sans connexion Internet.';
  }

  @override
  String get viewTracks => 'Voir les pistes';

  @override
  String get inLibrary => 'Dans la bibliothèque';

  @override
  String get statusPlayed => 'Écouté';

  @override
  String versionWithBuild(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return 'Version $version';
  }

  @override
  String get madeWithLove => 'Fait avec ❤️ par des humains.';

  @override
  String get searchSongsArtistsAlbumsHint =>
      'Rechercher titres, artistes, albums...';

  @override
  String get join => 'Rejoindre';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return 'Connecté à votre relais auto-hébergé sur $host.';
  }

  @override
  String get mixtapeCloudGuestsInfo =>
      'Les invités peuvent rejoindre via données mobiles ou n\'importe quel Wi-Fi à l\'aide d\'un code de salon à 6 lettres.';

  @override
  String get mixtapeLocalWifiGuestsInfo =>
      'Les invités doivent être sur le même réseau Wi-Fi local.';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return 'Relais : $host (Gratuit personnalisé)';
  }

  @override
  String get mixtapeOfficialRelayStatus =>
      'Relais : api.emberaud.io (Officiel)';

  @override
  String get sleepTimer => 'Minuteur de veille';

  @override
  String get sleepTimerTurnOff => 'Désactiver le minuteur';

  @override
  String get sleepTimerEndOfTrack => 'Fin du morceau actuel';

  @override
  String get sleepTimerEndOfEpisode => 'Fin de l\'épisode actuel';

  @override
  String get sleepTimerFadeOut => 'Fondu de sortie audio';

  @override
  String get sleepTimerFadeOutDesc =>
      'Diminue progressivement le volume au cours des 30 dernières secondes';

  @override
  String get sleepTimerCustom => 'Durée personnalisée';

  @override
  String get sleepTimerAdd5Min => '+5 min';

  @override
  String get sleepTimerAdd15Min => '+15 min';

  @override
  String get sleepTimerCancelled => 'Minuteur de veille désactivé';

  @override
  String sleepTimerSetFor(String time) {
    return 'Minuteur de veille réglé sur $time';
  }

  @override
  String sleepTimerActive(String time) {
    return 'Minuteur : $time';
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
  String get equalizer => 'Égaliseur';

  @override
  String get equalizerEnable => 'Activer l\'égaliseur';

  @override
  String get equalizerDescription =>
      'Régler la réponse en fréquence sur 10 bandes et les commandes de tonalité';

  @override
  String get equalizerPresets => 'Préréglages';

  @override
  String get equalizerPreset => 'Préréglage';

  @override
  String get equalizerReset => 'Réinitialiser';

  @override
  String get equalizerSavePreset => 'Enregistrer le préréglage';

  @override
  String get equalizerPresetName => 'Nom du préréglage';

  @override
  String get equalizerDeletePreset => 'Supprimer le préréglage';

  @override
  String get equalizerCustom => 'Personnalisé';

  @override
  String get equalizerToneControls => 'Commandes de tonalité';

  @override
  String get equalizerBassBoost => 'Amplification des basses';

  @override
  String get equalizerTrebleBoost => 'Aigus';

  @override
  String get equalizerPresetFlat => 'Plat';

  @override
  String get equalizerPresetAcoustic => 'Acoustique';

  @override
  String get equalizerPresetBassBooster => 'Amplificateur de basses';

  @override
  String get equalizerPresetBassReducer => 'Atténuateur de basses';

  @override
  String get equalizerPresetClassical => 'Classique';

  @override
  String get equalizerPresetElectronic => 'Électronique';

  @override
  String get equalizerPresetHipHop => 'Hip-hop';

  @override
  String get equalizerPresetPop => 'Pop';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetVocalBoost => 'Amplification vocale';

  @override
  String equalizerPresetSaved(String name) {
    return 'Préréglage \"$name\" enregistré';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return 'Préréglage \"$name\" supprimé';
  }

  @override
  String get favorites => 'Favoris';

  @override
  String get favorite => 'Favori';

  @override
  String get addToFavorites => 'Ajouter aux favoris';

  @override
  String get removeFromFavorites => 'Retirer des favoris';

  @override
  String get addedToFavorites => 'Ajouté aux favoris';

  @override
  String get removedFromFavorites => 'Retiré des favoris';

  @override
  String get favoritesDescription => 'Vos morceaux préférés';

  @override
  String get noFavoritesYet => 'Aucun favori pour le moment';

  @override
  String get noFavoritesYetDesc =>
      'Appuyez sur le cœur d\'un morceau pour l\'ajouter à vos favoris';

  @override
  String get audioOutput => 'Sortie audio';

  @override
  String get wirelessAudio => 'Audio sans fil';

  @override
  String get standardAudioOutput => 'Sortie intégrée / filaire';

  @override
  String get speaker => 'Haut-parleur';

  @override
  String get headphones => 'Casque / Écouteurs';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get castAudio => 'Cast / Audio sans fil';

  @override
  String connectedTo(String device) {
    return 'Connecté à $device';
  }

  @override
  String get airPlayOrBluetooth => 'AirPlay et Bluetooth';

  @override
  String get switchAudioDevice => 'Changer d\'appareil audio';

  @override
  String get activeRoute => 'Actif';

  @override
  String get offlineOnlyWhenNoWifi =>
      'Lire uniquement le contenu téléchargé sans Wi-Fi / Mode avion';

  @override
  String get offlineOnlyWhenNoWifiDesc =>
      'Empêche la diffusion de fichiers distants en mode avion ou hors Wi-Fi.';

  @override
  String get trackNotDownloadedForOfflinePlayback =>
      'Piste non téléchargée pour la lecture hors ligne.';

  @override
  String get scrobbling => 'Scrobbling';

  @override
  String get enableLastFm => 'Activer Last.fm';

  @override
  String get enableListenBrainz => 'Activer ListenBrainz';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Compte Last.fm';

  @override
  String get lastFmCredentialsNotice =>
      'Vos identifiants sont uniquement partagés avec Last.fm et ne sont jamais transmis à des tiers.';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'Compte ListenBrainz';

  @override
  String get listenBrainzCredentialsNotice =>
      'Votre jeton est uniquement partagé avec ListenBrainz et n\'est jamais transmis à des tiers.';

  @override
  String get logInToScrobble =>
      'Connectez-vous pour enregistrer votre historique d\'écoute';

  @override
  String get enterUserToken =>
      'Entrez le jeton utilisateur de votre profil ListenBrainz';

  @override
  String authenticatedAs(String username) {
    return 'Connecté en tant que $username';
  }

  @override
  String get notConnected => 'Non connecté';

  @override
  String get connect => 'Connecter';

  @override
  String get userToken => 'Jeton utilisateur';

  @override
  String get scrobblePodcasts => 'Scrobbler les podcasts';

  @override
  String get scrobblePodcastsDesc =>
      'Envoyer l\'historique d\'écoute des épisodes de podcast';

  @override
  String get scrobbleWifiOnly => 'Scrobbler uniquement en Wi-Fi';

  @override
  String get scrobbleWifiOnlyDesc =>
      'Mettre en file d\'attente sur réseau mobile et envoyer en Wi-Fi';

  @override
  String get pendingScrobbles => 'Scrobbles en attente';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString scrobbles en attente',
      one: '1 scrobble en attente',
      zero: 'Aucun scrobble en attente',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc =>
      'Les scrobbles hors ligne se synchronisent automatiquement lors de la reconnexion';

  @override
  String get flushScrobblesNow => 'Synchroniser maintenant';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString scrobbles synchronisés',
      one: '1 scrobble synchronisé',
      zero: 'Aucun scrobble à synchroniser',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => 'Exporter le rapport de diagnostic';

  @override
  String get exportDiagnosticReportSubtitle =>
      'Générer et partager un rapport anonymisé pour le dépannage';

  @override
  String get termsOfUseSubtitle =>
      'CLUF standard Apple (distribution App Store ; code source sous AGPL-3.0)';

  @override
  String get viewOnline => 'Voir en ligne';

  @override
  String get offload => 'Décharger';

  @override
  String trackOffloaded(String title) {
    return '« $title » déchargé';
  }

  @override
  String offloadedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux déchargés',
      one: '1 morceau déchargé',
    );
    return '$_temp0';
  }

  @override
  String offloadingTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Déchargement de $count morceaux...',
      one: 'Déchargement de 1 morceau...',
    );
    return '$_temp0';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restants ($duration restantes)',
      one: '1 restant ($duration restante)',
    );
    return '$_temp0';
  }

  @override
  String get libraryGroupAlbum => 'Album';

  @override
  String get offlineOnlyDuration => 'Garder activé pendant';

  @override
  String get offlineOnlyDurationUntilTurnedOff => 'Jusqu\'à désactivation';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc =>
      'Reste actif jusqu\'à ce que vous désactiviez ce paramètre.';

  @override
  String get offlineOnlyDuration30Min => '30 min';

  @override
  String get offlineOnlyDuration1Hour => '1 heure';

  @override
  String get offlineOnlyDuration2Hours => '2 heures';

  @override
  String get offlineOnlyDuration4Hours => '4 heures';

  @override
  String get offlineOnlyDuration8Hours => '8 heures';

  @override
  String get offlineOnlyDuration12Hours => '12 heures';

  @override
  String get offlineOnlyDuration24Hours => '24 heures';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return 'Se désactivera automatiquement à $time.';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return 'Se désactivera automatiquement demain à $time.';
  }

  @override
  String get downloadAllTracks => 'Télécharger toutes les pistes';

  @override
  String get mixtapeQueueDialogTitle => 'File d\'attente Mixtape';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres à venir',
      one: '1 titre à venir',
    );
    return 'Vous avez actuellement $_temp0 dans votre file d\'attente. Voulez-vous démarrer une nouvelle file ou utiliser votre file actuelle pour cette session Mixtape ?';
  }

  @override
  String get startNewQueue => 'Nouvelle file';

  @override
  String get useCurrentQueue => 'Utiliser la file actuelle';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return 'Saisissez le code PIN à 4 chiffres affiché sur l\'appareil hôte pour rejoindre $sessionName.';
  }

  @override
  String get confirmExternalHostTitle => 'Se connecter à l\'hôte ?';

  @override
  String confirmExternalHostMessage(String host) {
    return 'Ce code QR pointe vers $host. Ne rejoignez que des sessions Mixtape hébergées par des personnes de confiance.';
  }

  @override
  String get hideFromMixtapeSearch => 'Masquer de la recherche Mixtape';

  @override
  String get unhideFromMixtapeSearch => 'Afficher dans la recherche Mixtape';

  @override
  String get hiddenFromMixtapeSearch => 'Masqué de la recherche Mixtape';

  @override
  String get unhiddenFromMixtapeSearch => 'Visible dans la recherche Mixtape';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      'Gardez Ember ouvert ou lancez un morceau afin que les invités sur le Wi-Fi restent connectés et puissent rechercher.';

  @override
  String get keepScreenOn => 'Garder l’écran allumé';

  @override
  String get keepScreenOnWhileHostingSubtitle =>
      'Empêche le verrouillage automatique de l’écran pendant cette session Mixtape';

  @override
  String get keepScreenOnDefaultSubtitle =>
      'Garde automatiquement l’écran allumé lors de l’hébergement d’une Mixtape';

  @override
  String get mixtapeSectionGuestSearch => 'Recherche des invités et contenu';

  @override
  String get mixtapeSectionHostingDefaults =>
      'Paramètres par défaut d’hébergement';

  @override
  String get mixtapeSectionDefaultPermissions =>
      'Autorisations par défaut de la session';

  @override
  String get mixtapeSectionSessionLimits => 'Limites de la session';

  @override
  String get mixtapeSectionNetworkRelay => 'Réseau et relais';

  @override
  String get mixtapeHiddenItemsTitle => 'Masqués de la recherche Mixtape';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '$count masqué(s)';
  }

  @override
  String get mixtapeHiddenItemsNone => 'Aucun';

  @override
  String get mixtapeHiddenItemsEmpty =>
      'Aucun morceau, album ou artiste n’est masqué de la recherche Mixtape.';

  @override
  String get mixtapeUnhideAll => 'Tout afficher';

  @override
  String get mixtapeUnhideAllConfirm =>
      'Rendre à nouveau visibles tous les morceaux, albums et artistes masqués dans les recherches Mixtape ?';

  @override
  String get mixtapeHideExplicit => 'Masquer les morceaux explicites';

  @override
  String get mixtapeHideExplicitSubtitle =>
      'Exclure les morceaux explicites des recherches et ajouts des invités';

  @override
  String get mixtapeDefaultHostNickname => 'Pseudo d’hôte par défaut';

  @override
  String get mixtapeDefaultHostingMode => 'Mode d’hébergement par défaut';

  @override
  String get mixtapeQueueStartBehavior => 'File d’attente au démarrage';

  @override
  String get mixtapeQueueBehaviorAsk => 'Demander à chaque fois';

  @override
  String get mixtapeQueueBehaviorStartNew =>
      'Toujours démarrer une nouvelle file';

  @override
  String get mixtapeQueueBehaviorUseCurrent =>
      'Toujours utiliser la file actuelle';

  @override
  String get guestTrackRemoval => 'Suppression de morceaux par les invités';

  @override
  String get allowGuestsToRemoveTracks =>
      'Autoriser les invités à retirer n’importe quel morceau de la file';

  @override
  String get lockGuestNicknamesByDefault =>
      'Verrouiller les pseudos des invités par défaut';

  @override
  String get lockGuestNicknamesByDefaultSubtitle =>
      'Garder les pseudos attribués verrouillés sauf déverrouillage par l’hôte';

  @override
  String get mixtapeMaxGuests => 'Invités max.';

  @override
  String get mixtapeMaxQueueLength => 'Taille max. de la file';

  @override
  String get mixtapeLocalServerPort => 'Port du serveur Wi-Fi local';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535 (8080 par défaut)';

  @override
  String get mixtapeInvalidPortRange =>
      'Saisissez un port entre 1024 et 65535.';

  @override
  String get screenOrientation => 'Orientation de l\'écran';

  @override
  String get orientationSystem => 'Automatique';

  @override
  String get orientationSystemSubtitle => 'Suivre la rotation de l\'appareil.';

  @override
  String get orientationPortrait => 'Portrait';

  @override
  String get orientationPortraitSubtitle =>
      'Verrouiller l\'application en orientation verticale.';

  @override
  String get orientationLandscape => 'Paysage';

  @override
  String get orientationLandscapeSubtitle =>
      'Verrouiller l\'application en orientation horizontale.';

  @override
  String get showcaseAppearanceOrientationDesc =>
      'Choisissez si l\'application pivote automatiquement ou reste verrouillée en mode portrait ou paysage.';

  @override
  String get sourceCodeAndLicenseTitle => 'Code source et licence (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'Logiciel libre sous GNU AGPL-3.0 · Voir le code source sur GitHub';

  @override
  String get showcaseSourceCodeDesc =>
      'Consultez le dépôt public du code source d\'Ember Audio et la licence GNU AGPL-3.0.';

  @override
  String get aboutLicenseTitle => 'Licence et code source';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC.\nEmber Audio est un logiciel libre sous licence GNU Affero General Public License v3.0 ou ultérieure (AGPL-3.0-or-later), avec les exceptions de la section 7 pour la distribution sur les boutiques d\'applications et les SDK de plateforme. Vous pouvez le redistribuer et le modifier selon la licence AGPL-3.0. Ce programme est fourni SANS AUCUNE GARANTIE.';

  @override
  String get aboutMediaEngineCreditsBody =>
      'La lecture audio lie dynamiquement FFmpeg (GNU LGPL-3.0+) et libmpv (GNU LGPL-2.1+) via media_kit_libs_audio. Consultez Licences open source ci-dessous pour les textes complets AGPL-3.0, LGPL-3.0, LGPL-2.1 et les avis tiers.';

  @override
  String get sourceCodeGithub => 'Code source (GitHub)';

  @override
  String get licenseAgplLabel => 'Licence (AGPL-3.0)';

  @override
  String get downloadStorageLimit => 'Limite de stockage des téléchargements';

  @override
  String get downloadStorageLimitDesc =>
      'Espace maximal pour l\'audio téléchargé. Au moins 500 Mo restent toujours libres sur l\'appareil.';

  @override
  String get downloadStorageLimitUnlimited => 'Illimité';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb Go';
  }

  @override
  String downloadStorageUsage(String used) {
    return '$used utilisés';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return '$used utilisés sur $limit';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      'Limitez l\'espace de stockage local utilisé par les pistes et podcasts téléchargés. Au moins 500 Mo restent toujours libres sur votre appareil.';

  @override
  String get collapsePlayer => 'Réduire le lecteur';

  @override
  String get buffering => 'Mise en mémoire tampon';

  @override
  String get playbackPosition => 'Position de lecture';

  @override
  String get clear => 'Effacer';

  @override
  String get done => 'Terminé';

  @override
  String get edit => 'Modifier';

  @override
  String get zoomIn => 'Zoom avant';

  @override
  String get zoomOut => 'Zoom arrière';

  @override
  String get switchToVisualizer => 'Afficher le visualiseur';

  @override
  String get switchToArtwork => 'Afficher la pochette';

  @override
  String get shuffleOn => 'Lecture aléatoire : activée';

  @override
  String get shuffleOff => 'Lecture aléatoire : désactivée';

  @override
  String get repeatOff => 'Répéter : désactivé';

  @override
  String get repeatAll => 'Répéter : tout';

  @override
  String get repeatOne => 'Répéter : un titre';

  @override
  String get playbackStatusPlaying => 'En lecture';

  @override
  String get playbackStatusPaused => 'En pause';

  @override
  String get serverName => 'Nom du serveur';

  @override
  String fieldRequired(String field) {
    return '$field est requis';
  }

  @override
  String get invalidPortRange => 'Saisissez un port valide (1–65535)';

  @override
  String get invalidServerUrlScheme =>
      'L\'URL doit commencer par http:// ou https://';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get showFrontCover => 'Afficher la pochette avant';

  @override
  String get showBackCover => 'Afficher la pochette arrière';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return 'Traitement de $current sur $total fichiers ($percent %)';
  }

  @override
  String get importProcessingLibraryFiles =>
      'Traitement des fichiers de la bibliothèque...';

  @override
  String get getStarted => 'Commencer';

  @override
  String get proPlansLoadFailed =>
      'Impossible de charger les offres d\'abonnement depuis la boutique. Veuillez réessayer.';

  @override
  String proRateWeekly(String price) {
    return 'semaine à $price';
  }

  @override
  String proRateMonthly(String price) {
    return 'mois à $price';
  }

  @override
  String proRateAnnual(String price) {
    return 'an à $price';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return 'Le paiement sera débité de votre compte App Store lors de la confirmation de l\'achat. L\'abonnement se renouvelle automatiquement chaque $rate jusqu\'à son annulation dans les réglages de votre compte App Store au moins 24 heures avant la fin de la période en cours. Vous pouvez gérer ou annuler votre abonnement à tout moment dans les réglages de votre identifiant Apple. En appuyant sur Continuer, vous acceptez ce renouvellement automatique, nos Conditions d\'utilisation (CLUF) et notre Politique de confidentialité.';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return 'Le paiement sera débité de votre compte Google Play lors de la confirmation de l\'achat. L\'abonnement se renouvelle automatiquement chaque $rate jusqu\'à son annulation dans les abonnements Google Play avant la fin de la période en cours. Le code source d\'Ember Audio est sous licence GNU AGPL-3.0 ; votre abonnement débloque le relais Cloud Mixtape hébergé.';
  }

  @override
  String get loading => 'Chargement';

  @override
  String get rssPreferSkipRewindControls =>
      'Privilégier les boutons avancer/reculer de 10 s';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      'Afficher les boutons avancer et reculer de 10 secondes au lieu de précédent et suivant sur l\'écran de verrouillage et le centre multimédia';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      'Affiche des commandes pour reculer et avancer de 10 secondes au lieu de précédent et suivant sur l\'écran de verrouillage et le centre multimédia lors de la lecture d\'épisodes de podcast.';
}

/// The translations for French, as used in Canada (`fr_CA`).
class AppLocalizationsFrCa extends AppLocalizationsFr {
  AppLocalizationsFrCa() : super('fr_CA');

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => 'Bibliothèque';

  @override
  String get tabMusic => 'Musique';

  @override
  String get tabRssFeeds => 'Flux RSS';

  @override
  String get navSearch => 'Recherche';

  @override
  String get navPlaylists => 'Listes';

  @override
  String get navRemote => 'Distant';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get nowPlaying => 'Lecture en cours';

  @override
  String get play => 'Lecture';

  @override
  String get pause => 'Pause';

  @override
  String get skipNext => 'Suivant';

  @override
  String get skipPrevious => 'Précédent';

  @override
  String get shuffle => 'Aléatoire';

  @override
  String get repeat => 'Répéter';

  @override
  String get queue => 'File d\'attente';

  @override
  String get emptyLibrary =>
      'Aucune piste. Importez des médias ou téléchargez depuis un serveur distant.';

  @override
  String get importMedia => 'Importer des médias';

  @override
  String get scanLibrary => 'Analyser la bibliothèque';

  @override
  String get unknownArtist => 'Artiste inconnu';

  @override
  String get unknownAlbum => 'Album inconnu';

  @override
  String get unknownTitle => 'Titre inconnu';

  @override
  String get artists => 'Artistes';

  @override
  String get albums => 'Albums';

  @override
  String get appearsOn => 'Apparaît sur';

  @override
  String get songs => 'Titres';

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artistes',
      one: '1 artiste',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    return '$count albums';
  }

  @override
  String songCount(int count) {
    return '$count titres';
  }

  @override
  String get createPlaylist => 'Créer une liste';

  @override
  String get generateMoodPlaylist => 'Générer une liste selon l\'humeur';

  @override
  String get importRemotePlaylist => 'Importer depuis le serveur';

  @override
  String get selectServer => 'Sélectionner un serveur';

  @override
  String get noRemotePlaylistsFound => 'Aucune liste trouvée sur ce serveur.';

  @override
  String get noRemoteServersConfigured => 'Aucun serveur distant configuré.';

  @override
  String get configureServerInRemote =>
      'Ajoutez un serveur dans l\'onglet Distant pour importer des listes.';

  @override
  String get importPlaylist => 'Importer la liste';

  @override
  String get importingPlaylist => 'Importation de la liste...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistes',
      one: '1 piste',
    );
    return 'Liste \"$name\" importée ($_temp0)';
  }

  @override
  String get selectMood => 'Sélectionner une humeur';

  @override
  String get regeneratePlaylist => 'Régénérer la liste';

  @override
  String get renamePlaylist => 'Renommer la liste';

  @override
  String get deletePlaylist => 'Supprimer la liste';

  @override
  String get playlistName => 'Nom de la liste';

  @override
  String get addToPlaylist => 'Ajouter à la liste';

  @override
  String get removeFromPlaylist => 'Retirer de la liste';

  @override
  String get emptyPlaylist => 'Cette liste est vide.';

  @override
  String get remoteServers => 'Serveurs distants';

  @override
  String get addServer => 'Ajouter un serveur';

  @override
  String get serverType => 'Type de serveur';

  @override
  String get token => 'Jeton (Token)';

  @override
  String get editServer => 'Modifier le serveur';

  @override
  String get host => 'Hôte';

  @override
  String get port => 'Port';

  @override
  String get username => 'Nom d\'utilisateur';

  @override
  String get password => 'Mot de passe';

  @override
  String get remoteRoot => 'Racine distante';

  @override
  String get testConnection => 'Tester la connexion';

  @override
  String get connectionSuccess => 'Connexion réussie';

  @override
  String get connectionFailed => 'Échec de la connexion';

  @override
  String get browse => 'Parcourir';

  @override
  String get download => 'Télécharger';

  @override
  String get downloads => 'Téléchargements';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get retry => 'Réessayer';

  @override
  String get visualizer => 'Visualiseur';

  @override
  String get visualizerBars => 'Barres';

  @override
  String get visualizerWaveform => 'Forme d\'onde';

  @override
  String get visualizerCircular => 'Circulaire';

  @override
  String get visualizerAlbumArtBars => 'Barres de pochette';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeSystem => 'Système';

  @override
  String get language => 'Langue';

  @override
  String get appearance => 'Apparence';

  @override
  String get colorScheme => 'Thème de couleurs';

  @override
  String get playback => 'Lecture';

  @override
  String get playbackSpeed => 'Vitesse de lecture';

  @override
  String get streamingQuality => 'Qualité du streaming';

  @override
  String get downloadQuality => 'Qualité de téléchargement';

  @override
  String get audioQualityLow => 'Basse (96 kbps)';

  @override
  String get audioQualityMedium => 'Moyenne (160 kbps)';

  @override
  String get audioQualityHigh => 'Haute (320 kbps)';

  @override
  String get audioQualityLossless => 'Sans perte';

  @override
  String get errorGeneric => 'Une erreur s\'est produite';

  @override
  String get confirmDelete => 'Voulez-vous vraiment supprimer ceci?';

  @override
  String get noServers => 'Aucun serveur configuré.';

  @override
  String get downloadQueued => 'Téléchargement en file';

  @override
  String get downloadComplete => 'Téléchargement terminé';

  @override
  String get downloadFailed => 'Échec du téléchargement';

  @override
  String get search => 'Rechercher';

  @override
  String get tracks => 'Pistes';

  @override
  String get settings => 'Réglages';

  @override
  String get resumePlayback => 'Reprendre la lecture';

  @override
  String get crossfade => 'Fondu enchaîné';

  @override
  String get normalizeVolume => 'Normaliser le volume';

  @override
  String get normalizeVolumeSubtitle =>
      'Définir le même niveau sonore pour tous les titres';

  @override
  String get volumeLevel => 'Niveau sonore';

  @override
  String get volumeLevelQuiet => 'Calme (-19 LUFS)';

  @override
  String get volumeLevelQuietDesc =>
      'Plage dynamique maximale ; idéal pour les environnements calmes';

  @override
  String get volumeLevelNormal => 'Normal (-14 LUFS)';

  @override
  String get volumeLevelNormalDesc =>
      'Standard ; plage dynamique et volume équilibrés';

  @override
  String get volumeLevelLoud => 'Élevé (-11 LUFS)';

  @override
  String get volumeLevelLoudDesc =>
      'Volume plus élevé avec limiteur de crête ; idéal pour les environnements bruyants';

  @override
  String get autoRegenerateMoodPlaylists =>
      'Régénérer automatiquement les listes d\'humeur';

  @override
  String get downloadOverWifiOnly => 'Télécharger via Wi-Fi uniquement';

  @override
  String get downloadOverWifiOnlyDesc =>
      'Restreindre les téléchargements en arrière-plan et la recherche de mises à jour au Wi-Fi';

  @override
  String get downloadNotifications => 'Notifications de téléchargement';

  @override
  String get downloadNotificationsDesc =>
      'Afficher la progression du téléchargement hors de l\'application';

  @override
  String get downloadNotificationStyle => 'Affichage de la progression';

  @override
  String get downloadNotificationStyleDesc =>
      'Choisissez comment afficher la progression hors de l\'application';

  @override
  String get downloadNotificationStyleNotifications => 'Notifications système';

  @override
  String get downloadNotificationStyleLiveActivities => 'Activités en direct';

  @override
  String get maxConcurrentDownloads => 'Limite de téléchargements simultanés';

  @override
  String get hideIncompatibleFiles => 'Masquer les fichiers incompatibles';

  @override
  String get hideIncompatibleFilesSubtitle =>
      'Filtre les fichiers dans le navigateur distant que l\'application ne peut pas lire';

  @override
  String get incompatibleFile => 'Fichier incompatible';

  @override
  String get libraryAndPerformance => 'Bibliothèque et performances';

  @override
  String get regenerateArtworkThumbnails =>
      'Régénérer les miniatures d\'illustrations';

  @override
  String get regenerateThumbnailsSubtitle =>
      'Crée des miniatures optimisées petites (128x128), moyennes (512x512) et grandes (2048x2048) pour toutes les pistes';

  @override
  String get regeneratingThumbnails =>
      'Régénération des miniatures d\'illustrations en arrière-plan...';

  @override
  String regeneratedThumbnailsCount(int count) {
    return 'Miniatures régénérées pour $count pistes';
  }

  @override
  String downloadingTab(int count) {
    return 'En cours ($count)';
  }

  @override
  String queuedTab(int count) {
    return 'En attente ($count)';
  }

  @override
  String completedTab(int count) {
    return 'Terminés ($count)';
  }

  @override
  String get clearDownloadCache => 'Vider le cache de téléchargement';

  @override
  String get clearDownloadCacheSubtitle =>
      'Supprime tous les enregistrements de téléchargement terminés de la base de données';

  @override
  String get downloadCacheCleared => 'Cache de téléchargement effacé';

  @override
  String queuedTracksCount(int count) {
    return '$count pistes ajoutées à la file d\'attente';
  }

  @override
  String get deleteTracks => 'Supprimer les pistes';

  @override
  String confirmDeleteTracksCount(int count) {
    return 'Voulez-vous vraiment supprimer définitivement ces $count pistes du disque ?';
  }

  @override
  String get editTags => 'Modifier les étiquettes';

  @override
  String get musicBrainzInfo => 'Info MusicBrainz';

  @override
  String get toggleFilter => 'Basculer le filtre';

  @override
  String get searchSongHint => 'Rechercher une chanson...';

  @override
  String get genres => 'Genres';

  @override
  String get noTracksMatchFilter => 'Aucune piste ne correspond à votre filtre';

  @override
  String discNumber(int number) {
    return 'Disque $number';
  }

  @override
  String get options => 'Options';

  @override
  String get trackInfo => 'Info sur la piste';

  @override
  String get musicBrainzEnterArtistAlbum =>
      'Veuillez entrer un nom d\'artiste et d\'album pour remplir automatiquement depuis MusicBrainz.';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return 'Aucune sortie trouvée sur MusicBrainz pour \"$artist - $album\".';
  }

  @override
  String get selectRelease => 'Sélectionner la sortie';

  @override
  String tracksCount(int count) {
    return '$count piste(s)';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return 'Aucune piste de sortie trouvée sur MusicBrainz pour \"$artist - $album\".';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    return 'Métadonnées remplies automatiquement depuis MusicBrainz ($count piste(s) correspondante(s))';
  }

  @override
  String get musicBrainzConnectionError =>
      'Impossible de se connecter à MusicBrainz. Veuillez vérifier votre connexion Internet.';

  @override
  String musicBrainzFetchFailed(String error) {
    return 'Échec de la récupération des données MusicBrainz : $error';
  }

  @override
  String get editTrackTags => 'Modifier les étiquettes de la piste';

  @override
  String editTagsCount(int count) {
    return 'Modifier les étiquettes ($count pistes)';
  }

  @override
  String get autoFill => 'Remplissage auto';

  @override
  String get title => 'Titre';

  @override
  String get titleCannotBeEditedMulti =>
      'Le titre ne peut pas être modifié pour plusieurs pistes';

  @override
  String get artist => 'Artiste';

  @override
  String get album => 'Album';

  @override
  String get trackNumberLabel => 'N° de piste';

  @override
  String get notApplicableMultiSelect => 'N/A pour la sélection multiple';

  @override
  String get discNumberLabel => 'N° de disque';

  @override
  String get genre => 'Genre';

  @override
  String get explicitContent => 'Contenu explicite';

  @override
  String updatedTagsCount(int count) {
    return 'Étiquettes mises à jour pour $count piste(s)';
  }

  @override
  String get addToQueue => 'Ajouter à la file d\'attente';

  @override
  String get failedToRecognizeFileFormat =>
      'Impossible de reconnaître le format du fichier';

  @override
  String addedToQueue(String title) {
    return '\"$title\" ajouté à la file d\'attente';
  }

  @override
  String get hide => 'Masquer';

  @override
  String trackHidden(String title) {
    return '\"$title\" masqué';
  }

  @override
  String get reorder => 'Réorganiser';

  @override
  String get goToAlbum => 'Aller à l\'album';

  @override
  String get goToArtist => 'Aller à l\'artiste';

  @override
  String get saveToLibrary => 'Enregistrer dans la bibliothèque';

  @override
  String get close => 'Fermer';

  @override
  String countryLabel(String country) {
    return 'Pays : $country';
  }

  @override
  String get noMusicBrainzData => 'Aucune donnée MusicBrainz trouvée.';

  @override
  String get artistInfo => 'Info sur l\'artiste';

  @override
  String get albumInfo => 'Info sur l\'album';

  @override
  String lengthLabel(String length) {
    return 'Durée : $length';
  }

  @override
  String releasedLabel(String date) {
    return 'Sortie : $date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers mis en file d\'attente pour le téléchargement',
      one: '1 fichier mis en file d\'attente pour le téléchargement',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => 'Déconnecter';

  @override
  String get confirmDisconnectServer =>
      'Voulez-vous vraiment vous déconnecter de ce serveur distant ?';

  @override
  String get filePickerTimeout =>
      'Le sélecteur de fichiers a expiré ou n\'a pas pu accéder aux fichiers. Veuillez vous assurer que les fichiers sont stockés localement sur votre appareil.';

  @override
  String get filePickerInaccessible =>
      'Les fichiers sélectionnés n\'ont pas pu être accédés. Veuillez vous assurer que les fichiers sont stockés localement sur votre appareil.';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped fichiers inaccessibles',
      one: '1 fichier inaccessible',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importation de $count fichiers ($_temp0 ignorés)',
      one: 'Importation de 1 fichier ($skipped fichier inaccessible ignoré)',
    );
    return '$_temp1';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importation de $count fichiers...',
      one: 'Importation de 1 fichier...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return 'Erreur du sélecteur de fichiers : $error';
  }

  @override
  String get importingMusic => 'Importation de musique';

  @override
  String selectedCount(int count) {
    return '$count sélectionné(s)';
  }

  @override
  String get deselectAll => 'Tout désélectionner';

  @override
  String get selectAll => 'Tout sélectionner';

  @override
  String get trash => 'Corbeille';

  @override
  String get queueIsEmpty => 'La file d\'attente est vide';

  @override
  String get playNext => 'Lire ensuite';

  @override
  String playingNextTrack(String title) {
    return 'Lecture suivante : $title';
  }

  @override
  String get uploadImage => 'Téléverser une image';

  @override
  String get removeImage => 'Supprimer l\'image';

  @override
  String get playlistImageUploaded => 'Image de la playlist téléversée';

  @override
  String failedToUploadImage(String error) {
    return 'Échec du téléversement de l\'image : $error';
  }

  @override
  String get playlistImageRemoved => 'Image de la playlist supprimée';

  @override
  String failedToRemoveImage(String error) {
    return 'Échec de la suppression de l\'image : $error';
  }

  @override
  String get coverImage => 'Image de couverture';

  @override
  String get remove => 'Supprimer';

  @override
  String get containerBgImage => 'Image d\'arrière-plan';

  @override
  String get reorderPlaylist => 'Réorganiser la playlist';

  @override
  String get noTracksInPlaylist => 'Aucun morceau dans la playlist';

  @override
  String addedTracksToPlaylist(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux ajoutés à $name',
      one: '1 morceau ajouté à $name',
    );
    return '$_temp0';
  }

  @override
  String get noActiveDownloads => 'Aucun téléchargement actif';

  @override
  String get noQueuedDownloads => 'Aucun téléchargement en attente';

  @override
  String get waitingInQueue => 'En attente dans la file...';

  @override
  String get noCompletedDownloads => 'Aucun téléchargement terminé';

  @override
  String get completedTapToPlay => 'Terminé · Appuyer pour lire';

  @override
  String playingFile(String fileName) {
    return 'Lecture de $fileName';
  }

  @override
  String get songFileNotFound =>
      'Fichier musical introuvable dans la bibliothèque';

  @override
  String get importingMedia => 'Importation de médias...';

  @override
  String get importFiles => 'Importer des fichiers';

  @override
  String queuedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux mis en file d\'attente',
      one: '1 morceau mis en file d\'attente',
    );
    return '$_temp0';
  }

  @override
  String trashedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux mis à la corbeille',
      one: '1 morceau mis à la corbeille',
    );
    return '$_temp0';
  }

  @override
  String deletedTracksFromDisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux supprimés du disque',
      one: '1 morceau supprimé du disque',
    );
    return '$_temp0';
  }

  @override
  String get searchArtistHint => 'Rechercher un artiste...';

  @override
  String get noArtistsMatchFilter =>
      'Aucun artiste ne correspond à votre filtre';

  @override
  String get noAlbumsMatchFilter => 'Aucun album ne correspond à votre filtre';

  @override
  String get editArtistInfo => 'Modifier les infos de l\'artiste';

  @override
  String get biography => 'Biographie';

  @override
  String get profilePicture => 'Photo de profil';

  @override
  String get change => 'Changer';

  @override
  String get setCover => 'Définir la couverture';

  @override
  String get setBackground => 'Définir l\'arrière-plan';

  @override
  String get suggestedBandcampSquare =>
      'Photos Bandcamp suggérées (Carré en premier)';

  @override
  String get suggestedBandcampRect =>
      'Photos Bandcamp suggérées (Rectangulaire en premier)';

  @override
  String get suggestedPhotos => 'Photos suggérées';

  @override
  String artistImageUploaded(String artist) {
    return 'Image d\'artiste téléversée avec succès pour $artist';
  }

  @override
  String artistImageRemoved(String artist) {
    return 'Image d\'artiste supprimée pour $artist';
  }

  @override
  String get queueArtist => 'Mettre l\'artiste en file d\'attente';

  @override
  String get uploadArtistImage => 'Téléverser l\'image d\'artiste';

  @override
  String get removeArtistImage => 'Supprimer l\'image d\'artiste';

  @override
  String get changeLinkedWebsite => 'Changer le site web lié';

  @override
  String get linkArtistWebsite => 'Lier le site web de l\'artiste';

  @override
  String get refreshArtistInfo => 'Actualiser les infos de l\'artiste';

  @override
  String get select => 'Sélectionner';

  @override
  String get trashTracks => 'Mettre les morceaux à la corbeille';

  @override
  String linkArtistTitle(String artist) {
    return 'Lier $artist';
  }

  @override
  String get linkArtistPrompt =>
      'Entrez une URL/MBID MusicBrainz ou URL Bandcamp à lier avec cet artiste :';

  @override
  String get urlOrMbidLabel => 'URL ou MBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... ou MBID ou URL Bandcamp';

  @override
  String get linkingArtistInfo =>
      'Liaison et récupération des infos de l\'artiste...';

  @override
  String errorLinkingArtist(String error) {
    return 'Erreur lors de la liaison de l\'artiste : $error';
  }

  @override
  String get successfullyLinkedArtist => 'Artiste lié avec succès';

  @override
  String get link => 'Lier';

  @override
  String get refreshingArtistInfo => 'Actualisation des infos de l\'artiste...';

  @override
  String errorRefreshingArtist(String error) {
    return 'Erreur lors de l\'actualisation de l\'artiste : $error';
  }

  @override
  String get successfullyRefreshedArtist =>
      'Infos de l\'artiste actualisées avec succès';

  @override
  String get importCompleted => 'Importation terminée avec succès';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux',
      one: '1 morceau',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · Téléchargement';
  }

  @override
  String get newestAdded => 'Plus récents';

  @override
  String get oldestAdded => 'Plus anciens';

  @override
  String get sortPlaylist => 'Trier la playlist';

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
      'MusicBrainz a renvoyé plusieurs genres. Sélectionnez un genre principal pour les tags de la piste :';

  @override
  String get apply => 'Appliquer';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pochettes',
      one: '1 pochette',
    );
    return '$_temp0';
  }

  @override
  String get allTags => 'Tous les tags';

  @override
  String get addTag => 'Ajouter un tag';

  @override
  String get tagName => 'Nom du tag';

  @override
  String get tagHint => 'ex. COMMENT';

  @override
  String get value => 'Valeur';

  @override
  String get savedLocally => 'Enregistré sur l\'appareil';

  @override
  String get remoteLocation => 'Stocké sur un serveur distant';

  @override
  String get addToLibrary => 'Ajouter à la bibliothèque';

  @override
  String get addedToLibrary => 'Ajouté à la bibliothèque';

  @override
  String get queued => 'En file d\'attente';

  @override
  String get noDownloads => 'Aucun téléchargement';

  @override
  String get currentDirectory => 'Répertoire actuel';

  @override
  String get crashReporting => 'Rapport de plantage';

  @override
  String get crashReportingSubtitle =>
      'Envoyer des rapports d\'erreur anonymes pour nous aider à corriger les problèmes.';

  @override
  String get crashReportingDialogMessage =>
      'Aidez-nous à améliorer Ember Audio en partageant des rapports d\'erreur anonymes. Aucune donnée personnelle n\'est enregistrée. Modifiable dans les paramètres.';

  @override
  String get decline => 'Refuser';

  @override
  String get accept => 'Accepter';

  @override
  String get cropPositionProfilePicture => 'Positionner la photo de profil';

  @override
  String get cropPositionImage => 'Positionner l\'image';

  @override
  String get cropPositionContainerBackground => 'Positionner l\'arrière-plan';

  @override
  String get customTag => 'Tag personnalisé';

  @override
  String get removeTag => 'Supprimer le tag';

  @override
  String get playlistDescription => 'Description';

  @override
  String get statusRunning => 'En cours';

  @override
  String get statusQueued => 'En attente';

  @override
  String get statusFailed => 'Échec';

  @override
  String get statusCompleted => 'Terminé';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => 'Mode de couleur';

  @override
  String get layoutMode => 'Mode de disposition';

  @override
  String get layoutList => 'Disposition en liste';

  @override
  String get layoutTile => 'Disposition en tuiles';

  @override
  String get density => 'Densité';

  @override
  String get densitySpacious => 'Spacieux';

  @override
  String get densitySpaciousSubtitle =>
      'Beaucoup d\'espace entre les éléments. Idéal pour les grands écrans.';

  @override
  String get densityNormal => 'Normal';

  @override
  String get densityNormalSubtitle =>
      'Éléments bien espacés et lisibles. Idéal pour les écrans moyens.';

  @override
  String get densityCompact => 'Compact';

  @override
  String get densityCompactSubtitle =>
      'Très peu d\'espace entre les éléments. Les illustrations ne seront pas affichées dans les listes. Idéal pour les petits écrans.';

  @override
  String get privacyAndDiagnostics => 'Confidentialité et diagnostic';

  @override
  String get welcomeBack => 'Bon retour.';

  @override
  String get splashWarmingUp => 'Veuillez patienter pendant le chargement...';

  @override
  String get highQualityAudio => 'Audio haute qualité';

  @override
  String get errorUnexpected => 'Erreur inattendue';

  @override
  String get errorDatabase => 'Erreur de base de données';

  @override
  String get errorFile => 'Erreur de fichier';

  @override
  String get errorNetwork => 'Erreur réseau';

  @override
  String get errorRemote => 'Erreur distante';

  @override
  String get errorPlayback => 'Erreur de lecture';

  @override
  String get errorValidation => 'Erreur de validation';

  @override
  String get errorNotFound => 'Non trouvé';

  @override
  String get sort => 'Trier';

  @override
  String get privacyPolicyTitle =>
      'Politique de confidentialité et droits des données';

  @override
  String get privacyPolicySubtitle =>
      'Consulter les informations RGPD, CCPA et droits des données';

  @override
  String get privacyPolicyOfflineTitle =>
      'Votre confidentialité et conception hors ligne';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audio est conçu comme un lecteur de musique hors ligne. Votre bibliothèque, le nombre de lectures, les listes de lecture et les paramètres sont stockés localement sur votre appareil dans une base de données SQLite chiffrée.';

  @override
  String get privacyPolicyGdprTitle => 'Conformité RGPD et CCPA';

  @override
  String get privacyPolicyGdprBody =>
      '• Propriété des données : Nous ne vendons, ne louons ni ne monétisons aucune donnée utilisateur.\n• Télémétrie et rapports de plantage : Les rapports de plantage via Firebase Crashlytics sont strictly optionnels. Vous pouvez modifier ce choix à tout moment dans Paramètres > Confidentialité et diagnostic.\n• Droit à l\'effacement : L\'effacement des données locales de l\'application supprime immédiatement les fichiers multimédias et les données stockées de votre appareil, tandis que \"Vider le cache de téléchargement\" dans les Paramètres supprime les enregistrements de fichiers téléchargés de la base de données.';

  @override
  String get privacyPolicySafeHarborTitle =>
      'Protection du droit d\'auteur et conditions distantes';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audio est un lecteur multimédia client. Les fonctionnalités de connexion distante (SFTP, Subsonic, Plex) sont conçues exclusivement pour diffuser et gérer vos serveurs personnels (NAS) et bibliothèques multimédias acquises légalement. Ember Audio n\'héberge, n\'indexe et ne distribue aucun contenu protégé par le droit d\'auteur.';

  @override
  String get privacyPolicyThirdPartyTitle => 'Services tiers et métadonnées';

  @override
  String get privacyPolicyThirdPartyBody =>
      'Les recherches de métadonnées d\'artistes et d\'albums sont effectuées via des API REST publiques autorisées (MusicBrainz et Cover Art Archive). Les marques et données de MetaBrainz Foundation sont créditées sous licences CC0 / Creative Commons.';

  @override
  String get aboutAndLegalTitle => 'À propos d\'Ember et marques déposées';

  @override
  String get aboutAndLegalSubtitle =>
      'Crédits de données, mentions de marques et licences open source';

  @override
  String get aboutMetadataCreditsTitle => 'Métadonnées musicales et crédits';

  @override
  String get aboutMetadataCreditsBody =>
      'Métadonnées d\'artistes, d\'albums et de morceaux fournies par MusicBrainz / MetaBrainz Foundation sous licences Creative Commons CC0.';

  @override
  String get aboutTrademarkNoticesTitle => 'Mentions de marques déposées';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlay est une marque d\'Apple Inc., déposée aux États-Unis et dans d\'autres pays.\n• Android Auto est une marque de Google LLC.\n• MusicBrainz et MetaBrainz sont des marques déposées de MetaBrainz Foundation Inc.\n• FFmpeg est une marque de Fabrice Bellard, créateur du projet FFmpeg.';

  @override
  String get openSourceLicenses => 'Licences open source';

  @override
  String get remoteServerNotice =>
      'Remarque : Les connexions distantes (SFTP, Subsonic, Plex) sont exclusivement destinées à la diffusion à partir de vos serveurs personnels (NAS) et bibliothèques autorisées.';

  @override
  String get importTracksPromptTitle =>
      'Importer les pistes dans la bibliothèque ?';

  @override
  String get importTracksPromptBody =>
      'Voulez-vous importer toutes les pistes trouvées depuis ce serveur distant dans votre bibliothèque ?';

  @override
  String get importTracksButton => 'Importer les pistes';

  @override
  String get importTracksNotNow => 'Pas maintenant';

  @override
  String get importFoundTracks => 'Importer les pistes trouvées';

  @override
  String tracksImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistes importées avec succès',
      one: '1 piste importée avec succès',
    );
    return '$_temp0';
  }

  @override
  String get remoteImports => 'Importations';

  @override
  String get noImports => 'Aucune importation pour le moment';

  @override
  String get clearImportHistory => 'Effacer l\'historique des importations';

  @override
  String importProgress(int processed, int total) {
    return '$processed sur $total pistes importées';
  }

  @override
  String get importingServer => 'Indexation du serveur...';

  @override
  String importErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erreurs',
      one: '1 erreur',
    );
    return '$_temp0';
  }

  @override
  String get viewImportProgress => 'Voir la progression';

  @override
  String importStarted(String serverName) {
    return 'Importation démarrée pour $serverName';
  }

  @override
  String get resumeImport => 'Reprendre l\'importation';

  @override
  String get importCancelled => 'Importation annulée';

  @override
  String get skippingExistingTracks => 'Ignorer les pistes déjà importées...';

  @override
  String get unsubscribePodcast => 'Se désabonner du podcast';

  @override
  String confirmUnsubscribePodcast(String title) {
    return 'Voulez-vous vraiment vous désabonner de « $title » ?';
  }

  @override
  String get unsubscribe => 'Se désabonner';

  @override
  String get deleteDownload => 'Supprimer le téléchargement';

  @override
  String get markAsPlayed => 'Marquer comme lu';

  @override
  String get unhide => 'Démasquer';

  @override
  String get unsubscribeRssFeed => 'Se désabonner du flux RSS';

  @override
  String get sortEpisodes => 'Trier les épisodes';

  @override
  String get sortNewestFirst => 'Les plus récents d\'abord';

  @override
  String get sortOldestFirst => 'Les plus anciens d\'abord';

  @override
  String get noEpisodesInFeed => 'Aucun épisode trouvé dans ce flux RSS.';

  @override
  String get addRssPodcastFeed => 'Ajouter un flux de podcast RSS';

  @override
  String get enterRssFeedUrlDescription =>
      'Entrez l\'URL d\'un flux RSS pour vous abonner à une chaîne de podcasts :';

  @override
  String get feedUrl => 'URL du flux';

  @override
  String get orPickPopularFeed => 'Ou choisissez un flux populaire :';

  @override
  String get subscribe => 'S\'abonner';

  @override
  String get playLatestEpisode => 'Lire le dernier épisode';

  @override
  String get addRssFeed => 'Ajouter un flux RSS';

  @override
  String get noRssFeedsSubscribed => 'Aucun flux RSS abonné';

  @override
  String get subscribeRssFeedsDescription =>
      'Abonnez-vous à des flux RSS de podcasts pour écouter les épisodes directement dans Ember Audio.';

  @override
  String get subscribedPodcasts => 'Podcasts abonnés';

  @override
  String subscribedPodcastsCount(int count) {
    return 'Podcasts abonnés ($count)';
  }

  @override
  String get refreshAllFeeds => 'Actualiser tous les flux';

  @override
  String get podcast => 'Podcast';

  @override
  String episodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count épisodes',
      one: '1 épisode',
    );
    return '$_temp0';
  }

  @override
  String get episodes => 'Épisodes';

  @override
  String get rssCheckNewEpisodes =>
      'Rechercher de nouveaux épisodes en arrière-plan';

  @override
  String get rssCheckNewEpisodesDesc =>
      'Vérifier régulièrement en arrière-plan si de nouveaux épisodes sont disponibles';

  @override
  String get rssCheckFrequency => 'Fréquence de vérification';

  @override
  String get rssCheckFrequencyDesc =>
      'Fréquence de recherche des nouveaux épisodes en arrière-plan';

  @override
  String get rssInterval15Min => '15 min';

  @override
  String get rssInterval30Min => '30 min';

  @override
  String get rssInterval1Hour => '1 heure';

  @override
  String get rssInterval4Hours => '4 heures';

  @override
  String get rssInterval6Hours => '6 heures';

  @override
  String get rssInterval12Hours => '12 heures';

  @override
  String get rssIntervalOncePerDay => 'Une fois par jour';

  @override
  String get rssShowNotification =>
      'Afficher une notification pour les nouveaux épisodes';

  @override
  String get rssShowNotificationDesc =>
      'Notifier lorsqu\'un nouvel épisode est publié sur un flux abonné';

  @override
  String get rssAutoDownload =>
      'Télécharger automatiquement les nouveaux épisodes';

  @override
  String get rssAutoDownloadDesc =>
      'Télécharger les fichiers audio des nouveaux épisodes trouvés sur les flux abonnés';

  @override
  String get deleteCompletedPodcastDownloads =>
      'Supprimer les épisodes de podcast terminés';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      'Supprimer les fichiers audio locaux de l\'appareil après lecture ; les épisodes restent dans le flux pour le streaming.';

  @override
  String get lyrics => 'Paroles';

  @override
  String get lyricsSynced => 'Synchronisé';

  @override
  String get lyricsUnsynced => 'Non synchronisé';

  @override
  String get noLyricsFound => 'Aucune parole trouvée';

  @override
  String get selectLrcFile => 'Sélectionner un fichier .lrc';

  @override
  String get backToPlayer => 'Retour au lecteur';

  @override
  String get setLyricsManually => 'Définir les paroles (manuellement)';

  @override
  String get setLyricsFile =>
      'Définir le fichier de paroles (Synchronisé/Non synchronisé *.lrc)';

  @override
  String get lyricsFileLoadedSuccess => 'Fichier de paroles chargé avec succès';

  @override
  String failedToLoadLyrics(String error) {
    return 'Échec du chargement des paroles : $error';
  }

  @override
  String get assignLyricsToTrack => 'Attribuer les paroles à la piste';

  @override
  String get searchTracksHint => 'Rechercher des pistes...';

  @override
  String lyricsAssignedToTrack(String title) {
    return 'Paroles attribuées à « $title »';
  }

  @override
  String failedToAssignLyrics(String error) {
    return 'Échec de l\'attribution des paroles : $error';
  }

  @override
  String failedToLoadTracks(String error) {
    return 'Échec du chargement des pistes : $error';
  }

  @override
  String get unexpectedErrorOccurred => 'Une erreur inattendue est survenue';

  @override
  String get lyricsSavedSuccess => 'Paroles enregistrées avec succès';

  @override
  String failedToSaveLyrics(String error) {
    return 'Échec de l\'enregistrement des paroles : $error';
  }

  @override
  String editLyricsTitle(String title) {
    return 'Modifier les paroles - $title';
  }

  @override
  String get addLyricLine => 'Ajouter une ligne de paroles';

  @override
  String get saveLyrics => 'Enregistrer les paroles';

  @override
  String get setCurrentScrubberTime =>
      'Définir la position actuelle du lecteur';

  @override
  String get lyricLineTextHint => 'Texte de la ligne de paroles...';

  @override
  String get deleteLine => 'Supprimer la ligne';

  @override
  String get notAvailableOffline => 'Non disponible hors ligne';

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistes',
      one: '1 piste',
    );
    return '$_temp0';
  }

  @override
  String get selectTrackToAssignLyrics =>
      'Sélectionnez une piste pour lui attribuer ces paroles';

  @override
  String get justNow => 'À l\'instant';

  @override
  String minutesAgo(int count) {
    return 'il y a $count min';
  }

  @override
  String hoursAgo(int count) {
    return 'il y a $count h';
  }

  @override
  String get yesterday => 'Hier';

  @override
  String get offloadUnusedDownloads =>
      'Décharger les téléchargements inutilisés';

  @override
  String get offloadUnusedDownloadsSubtitle =>
      'Décharger automatiquement les pistes et podcasts téléchargés s\'ils n\'ont pas été écoutés depuis un moment';

  @override
  String get libraryGrouping => 'Regroupement de la bibliothèque';

  @override
  String get libraryGroupingSubtitle =>
      'Regrouper les artistes dans la bibliothèque par artiste de la piste ou artiste de l\'album';

  @override
  String get libraryGroupArtist => 'Artiste';

  @override
  String get libraryGroupAlbumArtist => 'Artiste de l\'album';

  @override
  String get offloadNever => 'Jamais';

  @override
  String get offload1Week => '1 semaine';

  @override
  String get offload1Month => '1 mois';

  @override
  String get offload6Months => '6 mois';

  @override
  String get offload1Year => '1+ an';

  @override
  String get viewTrash => 'Voir la corbeille';

  @override
  String get viewTrashSubtitle =>
      'Afficher et gérer les morceaux marqués pour suppression';

  @override
  String get restore => 'Restaurer';

  @override
  String get restoreTracks => 'Restaurer les morceaux';

  @override
  String restoredTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux restaurés',
      one: '1 morceau restauré',
    );
    return '$_temp0';
  }

  @override
  String get deletePermanently => 'Supprimer définitivement';

  @override
  String get trashEmpty => 'La corbeille est vide';

  @override
  String get trashEmptySubtitle =>
      'Les morceaux dans la corbeille apparaîtront ici pendant 7 jours avant suppression définitive';

  @override
  String trashDaysRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours restants',
      one: '1 jour restant',
    );
    return '$_temp0';
  }

  @override
  String trashHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heures restantes',
      one: '1 heure restante',
    );
    return '$_temp0';
  }

  @override
  String trashMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes restantes',
      one: '1 minute restante',
    );
    return '$_temp0';
  }

  @override
  String get trashDeletingSoon => 'Suppression imminente';

  @override
  String get showcaseSkip => 'Passer';

  @override
  String get showcaseNext => 'Suivant';

  @override
  String get showcaseLibraryTabsDesc =>
      'Basculez entre les vues Morceaux, Albums, Artistes et Genres.';

  @override
  String get showcaseFilterDesc =>
      'Filtrez la bibliothèque par titre d\'album, artiste ou tags.';

  @override
  String get showcaseLibraryMixtapeDesc =>
      'Démarrez ou rejoignez une session Mixtape collaborative pour synchroniser la lecture avec vos amis.';

  @override
  String get showcaseImportMediaDesc =>
      'Analysez les dossiers de l\'appareil ou les serveurs distants pour ajouter des morceaux.';

  @override
  String get showcaseSearchDesc =>
      'Recherchez des morceaux, albums et artistes dans toute votre collection musicale.';

  @override
  String get showcaseArtistHeaderDesc =>
      'Écoutez tous les morceaux de l\'artiste, mélangez la discographie ou modifiez les détails.';

  @override
  String get showcaseArtistAlbumsFilterDesc =>
      'Filtrez rapidement la liste des albums de l\'artiste.';

  @override
  String get showcaseAlbumHeaderDesc =>
      'Lisez tous les morceaux de l\'album, mélangez ou modifiez les métadonnées.';

  @override
  String get showcaseAlbumTracksFilterDesc =>
      'Filtrez rapidement les morceaux de cet album.';

  @override
  String get showcaseTrashDesc =>
      'Sélectionnez les morceaux supprimés pour les restaurer ou les effacer définitivement.';

  @override
  String get showcasePlaylistsAddDesc =>
      'Créez des playlists standards ou des playlists d\'ambiance générées par l\'IA.';

  @override
  String get showcasePlaylistHeaderDesc =>
      'Lisez, mélangez, renommez ou exportez votre playlist.';

  @override
  String get showcasePlaylistFilterDesc =>
      'Recherchez et réorganisez les morceaux de cette playlist.';

  @override
  String get showcaseNowPlayingScrubberDesc =>
      'Naviguez dans la piste et visualisez la progression de la lecture.';

  @override
  String get showcaseNowPlayingControlsDesc =>
      'Lisez, mettez en pause, changez de piste et activez le mode aléatoire ou répétition.';

  @override
  String get showcaseNowPlayingQueueDesc =>
      'Ouvrez la file d\'attente pour afficher, réordonner et gérer les morceaux à venir.';

  @override
  String get showcaseNowPlayingLyricsDesc =>
      'Affichez les paroles synchronisées des morceaux ou les notes de l\'épisode de podcast.';

  @override
  String get showcaseNowPlayingSleepTimerDesc =>
      'Programmez une mise en veille pour suspendre la lecture après une durée ou à la fin du morceau.';

  @override
  String get showcaseLrcTrackPickerDesc =>
      'Recherchez un morceau de la bibliothèque auquel associer ce fichier de paroles LRC.';

  @override
  String get showcaseLyricsSaveDesc =>
      'Enregistrez les horodatages LRC synchronisés dans les tags audio ou le fichier.';

  @override
  String get showcaseLyricsWaveformDesc =>
      'Faites défiler la forme d\'onde audio pour ajuster précisément la synchronisation.';

  @override
  String get showcaseLyricsLinesDesc =>
      'Touchez les lignes pour synchroniser les paroles avec la lecture en temps réel.';

  @override
  String get showcaseRemoteAddServerDesc =>
      'Ajoutez de nouveaux serveurs distants WebDAV, Subsonic ou Plex.';

  @override
  String get showcaseRemoteServersDesc =>
      'Explorez vos bibliothèques distantes, écoutez en streaming ou téléchargez des morceaux.';

  @override
  String get showcaseRemoteServerTypeDesc =>
      'Sélectionnez le protocole de serveur : SFTP pour un accès direct SSH, Subsonic ou Plex.';

  @override
  String get showcaseRemoteBrowsePathDesc =>
      'Répertoire distant actuel et nom du serveur.';

  @override
  String get showcaseRemoteBrowseActionsDesc =>
      'Importez des fichiers audio dans la bibliothèque ou consultez les téléchargements en cours.';

  @override
  String get showcaseRemoteDownloadsDesc =>
      'Suivez les téléchargements actifs, en attente, échoués et terminés.';

  @override
  String get showcaseRemoteImportsDesc =>
      'Suivez la synchronisation en arrière-plan, l\'extraction des métadonnées et l\'indexation.';

  @override
  String get showcaseRssFeedHeaderDesc =>
      'Consultez les détails du podcast, écoutez le dernier épisode ou actualisez les métadonnées.';

  @override
  String get showcaseRssFeedSearchDesc =>
      'Recherchez parmi les épisodes et triez par date de publication.';

  @override
  String get showcaseAppearanceThemeDesc =>
      'Choisissez entre le thème dynamique du système, le mode clair ou le mode sombre.';

  @override
  String get showcaseAppearanceLayoutDesc =>
      'Basculez entre l\'affichage compact en liste et l\'affichage en grille.';

  @override
  String get showcaseColorSchemeDesc =>
      'Choisissez une palette de couleurs d\'accentuation pour l\'ensemble de l\'interface.';

  @override
  String get showcaseVisualizerStyleDesc =>
      'Sélectionnez le style de visualiseur audio : barres, forme d\'onde, circulaire ou barres d\'album.';

  @override
  String get showcasePlaybackQualityDesc =>
      'Définissez la qualité audio de streaming par défaut pour la lecture à distance.';

  @override
  String get showcasePlaybackBehaviorDesc =>
      'Activez la reprise de lecture et les transitions en fondu entre les morceaux.';

  @override
  String get showcaseDownloadsQualityDesc =>
      'Sélectionnez le format et la qualité audio pour le stockage hors ligne.';

  @override
  String get showcaseDownloadsConcurrencyDesc =>
      'Limitez les téléchargements simultanés pour préserver la bande passante et la batterie.';

  @override
  String get showcaseRssAutoCheckDesc =>
      'Vérifiez automatiquement les nouveaux épisodes de podcast en arrière-plan.';

  @override
  String get showcaseRssAutoDownloadDesc =>
      'Téléchargez automatiquement les nouveaux épisodes dès leur publication.';

  @override
  String get showcaseOffloadDownloadsDesc =>
      'Supprimez automatiquement les téléchargements non écoutés pour libérer de l\'espace.';

  @override
  String get showcaseTrashBinDesc =>
      'Gérez les morceaux supprimés, restaurez-les ou videz définitivement la corbeille.';

  @override
  String get showcaseCrashReportingDesc =>
      'Activez ou désactivez les rapports d\'erreurs et de diagnostic anonymes.';

  @override
  String get showcaseMixtapeHostDesc =>
      'Hébergez une session d\'écoute collaborative pour diffuser de la musique et synchroniser la lecture avec vos amis.';

  @override
  String get showcaseMixtapeJoinDesc =>
      'Rejoignez une session Mixtape active via un code PIN à 6 chiffres ou un code QR pour écouter ensemble en direct.';

  @override
  String get showcaseEqualizerEnableDesc =>
      'Activez ou désactivez l\'égalisation audio personnalisée et le traitement DSP sonore.';

  @override
  String get showcaseEqualizerPresetsDesc =>
      'Choisissez parmi des préréglages sonores optimisés comme Bass Boost, Vocal ou Rock, ou enregistrez votre préréglage.';

  @override
  String get showcaseEqualizerBandsDesc =>
      'Ajustez précisément chaque curseur de fréquence pour sculpter le rendu sonore selon vos préférences.';

  @override
  String get showcaseScrobblingLastFmDesc =>
      'Connectez votre compte Last.fm pour enregistrer automatiquement vos écoutes et synchroniser votre historique.';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      'Saisissez votre jeton d\'utilisateur ListenBrainz pour partager vos écoutes ouvertes et découvrir des analyses musicales.';

  @override
  String get showcaseNowPlayingSpeedDesc =>
      'Ajustez la vitesse de lecture audio de 0,5x à 2,0x.';

  @override
  String get showcaseAppearanceDensityDesc =>
      'Configurez la densité d\'information et l\'espacement visuel dans les listes et commandes.';

  @override
  String get showcasePlaybackCrossfadeDesc =>
      'Activez des transitions en fondu enchaîné harmonieuses entre les morceaux consécutifs.';

  @override
  String get showcasePlaybackNormalizeDesc =>
      'Équilibrez automatiquement le volume sonore afin d\'éviter les écarts de niveau entre albums.';

  @override
  String get showcasePlaybackMoodPlaylistDesc =>
      'Actualisez automatiquement les listes de lecture intelligentes selon vos habitudes d\'écoute.';

  @override
  String get showcasePlaybackOfflineOnlyDesc =>
      'Limitez la lecture audio aux morceaux téléchargés en local en l\'absence de réseau Wi-Fi.';

  @override
  String get showcasePlaybackEqualizerDesc =>
      'Ouvrez l\'égaliseur graphique pour ajuster les fréquences, les préréglages et l\'amplification des basses.';

  @override
  String get showcaseDownloadsWifiOnlyDesc =>
      'Évitez la consommation de données mobiles en limitant téléchargements et vérifications au Wi-Fi.';

  @override
  String get showcaseDownloadsNotificationsDesc =>
      'Recevez des notifications ou des activités en direct pour suivre la progression de vos téléchargements.';

  @override
  String get showcaseDownloadsIncompatibleDesc =>
      'Masquez automatiquement les fichiers non pris en charge lors de la navigation sur les serveurs.';

  @override
  String get showcaseDownloadsDeleteCompletedDesc =>
      'Supprimez automatiquement les épisodes de podcast téléchargés dès la fin de leur lecture.';

  @override
  String get showcaseDownloadsClearCacheDesc =>
      'Nettoyez le cache et les téléchargements audio terminés pour libérer de l\'espace de stockage.';

  @override
  String get showcaseRssFrequencyDesc =>
      'Choisissez la fréquence à laquelle l\'application vérifie la sortie de nouveaux épisodes de podcast.';

  @override
  String get showcaseRssNotificationDesc =>
      'Recevez des notifications système dès que de nouveaux épisodes de podcast sont disponibles.';

  @override
  String get showcaseLibraryGroupingDesc =>
      'Déterminez si les artistes sont regroupés principalement par artiste du morceau ou de l\'album.';

  @override
  String get showcaseRegenerateThumbnailsDesc =>
      'Régénérez toutes les vignettes de pochettes d\'albums en cache pour accélérer la bibliothèque.';

  @override
  String get showcasePrivacyPolicyDesc =>
      'Consultez notre politique de confidentialité transparente et les mesures de sécurité de vos données.';

  @override
  String get showcaseTermsOfUseDesc =>
      'Consultez le Contrat de licence d\'utilisateur final (CLUF) standard d\'Apple et les mentions légales.';

  @override
  String get showcaseAboutLegalDesc =>
      'Consultez la version de l\'application, les licences open-source et les mentions légales.';

  @override
  String get showcaseExportDiagnosticsDesc =>
      'Générez et exportez des rapports de diagnostic et l\'état de l\'appareil pour faciliter le dépannage.';

  @override
  String get showcaseResetToursDesc =>
      'Réinitialisez toutes les visites guidées pour réafficher les présentations de fonctionnalités.';

  @override
  String get showcaseScrobblePrefsDesc =>
      'Gérez les préférences de scrobbling pour les podcasts et limitez l\'envoi aux réseaux Wi-Fi.';

  @override
  String get showcaseScrobbleQueueDesc =>
      'Affichez les écoutes en attente dans la file hors ligne et synchronisez-les immédiatement.';

  @override
  String get showcaseEqualizerToneDesc =>
      'Renforcez la présence des basses ou éclaircissez les aigus grâce à des curseurs dédiés.';

  @override
  String get showcaseMiniPlayerFavoriteDesc =>
      'Appuyez sur l\'icône de cœur pour ajouter ou retirer rapidement ce morceau de vos favoris.';

  @override
  String get showcaseAlbumFavoriteDesc =>
      'Appuyez sur l\'icône de cœur pour ajouter ou retirer rapidement cet album de vos favoris.';

  @override
  String get resetFeatureTours => 'Réinitialiser les visites guidées';

  @override
  String get resetFeatureToursSubtitle =>
      'Réactiver les guides interactifs de fonctionnalités sur toutes les pages';

  @override
  String get featureToursResetSuccess =>
      'Visites guidées réinitialisées. Elles s\'afficheront à nouveau sur chaque page.';

  @override
  String get pauseEpisode => 'Mettre l\'épisode en pause';

  @override
  String noEpisodesMatching(String query) {
    return 'Aucun épisode ne correspond à \"$query\"';
  }

  @override
  String podcastEpisodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count épisodes',
      one: '1 épisode',
    );
    return '$_temp0';
  }

  @override
  String get pullDownToRefreshFeed =>
      'Glisser vers le bas pour actualiser le flux';

  @override
  String get episodeDescription => 'Description de l’épisode';

  @override
  String get noDescriptionAvailable =>
      'Aucune description disponible pour cet épisode.';

  @override
  String get enableNotifications => 'Activer les notifications';

  @override
  String get disableNotifications => 'Désactiver les notifications';

  @override
  String get enableAutoDownload => 'Activer le téléchargement automatique';

  @override
  String get disableAutoDownload => 'Désactiver le téléchargement automatique';

  @override
  String get viewDescription => 'Voir la description';

  @override
  String get viewDownloaded => 'Voir les téléchargements';

  @override
  String get viewAll => 'Tout afficher';

  @override
  String get downloaded => 'Téléchargé';

  @override
  String get noDownloadedEpisodes => 'Aucun épisode téléchargé';

  @override
  String get proUnlockedTitle =>
      '🔥 Bienvenue dans Ember Pro ! Cloud Mixtapes débloqué.';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated =>
      'Toutes les fonctionnalités premium sont désormais débloquées. Jouez avec vos amis grâce au relais dans le cloud !';

  @override
  String get proPaywallHeadline =>
      'Hébergez des Cloud Mixtapes\noù que vous soyez';

  @override
  String get proPaywallSubheadline =>
      'Écoutez ensemble sur différents réseaux Wi-Fi et mobiles sans aucune configuration.';

  @override
  String get proFeatureCrossNetworkRelayTitle => 'Relais inter-réseaux';

  @override
  String get proFeatureCrossNetworkRelayDesc =>
      'Les invités se connectent instantanément avec un code à 6 lettres depuis n\'importe quel réseau.';

  @override
  String get proFeatureSyncPlaybackTitle =>
      'Lecture synchronisée sous les 50 ms';

  @override
  String get proFeatureSyncPlaybackDesc =>
      'Propulsé par Cloudflare Durable Objects pour une file d\'attente et des votes sans latence.';

  @override
  String get proFeatureArtworkStreamingTitle =>
      'Diffusion des pochettes en direct';

  @override
  String get proFeatureArtworkStreamingDesc =>
      'Encode et diffuse automatiquement les pochettes haute résolution aux invités.';

  @override
  String get proFeatureUnlimitedFriendsTitle => 'Amis illimités';

  @override
  String get proFeatureUnlimitedFriendsDesc =>
      'Seul l\'hôte a besoin de Pro — tous vos amis rejoignent gratuitement.';

  @override
  String get proPlanAnnual => 'Annuel';

  @override
  String get proPlanAnnualBadge => 'MEILLEURE OFFRE • ÉCONOMISEZ 68%';

  @override
  String get proPlanMonthly => 'Mensuel';

  @override
  String get proPlanMonthlyBadge => 'ÉCONOMISEZ 30%';

  @override
  String get proPlanWeekly => 'Hebdomadaire';

  @override
  String get proPlanWeeklySubtitle => 'Flexible, annulable à tout moment';

  @override
  String get proConnectingToStore =>
      'Connexion à la boutique... (Configurez StoreKit IAP dans App Store Connect)';

  @override
  String get proContinueButton => 'Continuer avec Ember Pro';

  @override
  String get restorePurchases => 'Restaurer les achats';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String get proSubscriptionDisclaimer =>
      'L\'abonnement se renouvelle automatiquement. Annulez à tout moment dans les paramètres Apple App Store ou Google Play.';

  @override
  String get termsOfUseEula => 'Conditions d\'utilisation (CLUF)';

  @override
  String get cloudRelayServer => 'Serveur relais Cloud';

  @override
  String get cloudRelayServerNotice =>
      'Le relais officiel (api.emberaud.io) nécessite un abonnement Ember Pro. Si vous avez cloné le projet et déployé votre serveur sur Cloudflare ou VPS, saisissez ici votre domaine pour héberger gratuitement.';

  @override
  String get customServerDomain => 'Domaine de serveur personnalisé';

  @override
  String get customServerDomainHint => 'ex. mixtape.votredomaine.com';

  @override
  String get resetToDefault => 'Rétablir par défaut';

  @override
  String get mixtapeSessions => 'Sessions Mixtape';

  @override
  String get collaborativeListening => 'Écoute collaborative';

  @override
  String get collaborativeListeningSubtitle =>
      'Partagez la musique via le Cloud ou Wi-Fi local sans aucun compte requis.';

  @override
  String get startMixtape => 'Lancer une Mixtape';

  @override
  String get startMixtapeSubtitle =>
      'Hébergez la lecture et permettez à vos amis d\'ajouter et voter pour des titres';

  @override
  String get hostDisplayName => 'Nom d\'affichage de l\'hôte';

  @override
  String get hostDisplayNameHint => 'ex. Alex';

  @override
  String get cloud => 'Cloud';

  @override
  String get selfHostedBadge => 'AUTO-HÉBERGÉ';

  @override
  String get localWiFi => 'Wi-Fi local';

  @override
  String get startMixtapeButton => 'Démarrer la Mixtape';

  @override
  String get joinMixtape => 'Rejoindre une Mixtape';

  @override
  String get joinMixtapeSubtitle =>
      'Connectez-vous à une session à proximité ou entrez un code PIN';

  @override
  String get findAndJoinSessions => 'Trouver et rejoindre des sessions';

  @override
  String addedToMixtapeTrack(String title) {
    return 'Ajouté à la Mixtape : $title';
  }

  @override
  String get typeAboveToSearchHost =>
      'Tapez ci-dessus pour chercher dans la bibliothèque de l\'hôte';

  @override
  String noTracksFoundMatching(String query) {
    return 'Aucun titre trouvé correspondant à « $query »';
  }

  @override
  String get changeYourNickname => 'Changer votre pseudo';

  @override
  String get nickname => 'Pseudo';

  @override
  String get enterYourNickname => 'Entrez votre pseudo';

  @override
  String get mixtapeSession => 'Session Mixtape';

  @override
  String get notConnectedToMixtape => 'Non connecté à une session Mixtape';

  @override
  String hostMixtapeTitle(String nickname) {
    return 'Mixtape de $nickname';
  }

  @override
  String get searchHostLibraryAndAdd =>
      'Chercher dans la bibliothèque de l\'hôte et ajouter';

  @override
  String get nowPlayingOnHost => 'EN LECTURE SUR L\'HÔTE';

  @override
  String get noTrackPlaying => 'Aucun titre en lecture';

  @override
  String get waitingForHostMusic =>
      'En attente de musique lancée par l\'hôte...';

  @override
  String get yourIdentity => 'VOTRE IDENTITÉ';

  @override
  String get nameLockedByHost => 'Nom verrouillé par l\'hôte';

  @override
  String get locked => 'Verrouillé';

  @override
  String get rename => 'Renommer';

  @override
  String get lockedByHost => 'Verrouillé par l\'hôte';

  @override
  String participantsHeaderCount(int count) {
    return 'PARTICIPANTS ($count)';
  }

  @override
  String get youBadge => 'Vous';

  @override
  String get hostBadge => 'Hôte';

  @override
  String get renameYourself => 'Changer votre pseudo';

  @override
  String get leaveMixtape => 'Quitter la Mixtape';

  @override
  String get manageGuest => 'Gérer l\'invité';

  @override
  String get guestNickname => 'Pseudo de l\'invité';

  @override
  String get enterNewNickname => 'Entrez un nouveau pseudo';

  @override
  String get lockName => 'Verrouiller le nom';

  @override
  String get preventGuestRenaming => 'Empêcher l\'invité de modifier son nom';

  @override
  String get mixtapeHost => 'Hôte Mixtape';

  @override
  String get noActiveHostSession => 'Aucune session d\'hôte active';

  @override
  String get cloudHostingBadge => 'HÉBERGEMENT CLOUD';

  @override
  String get hostingBadge => 'HÉBERGEMENT';

  @override
  String get roomCodeHeader => 'CODE DU SALON';

  @override
  String get roomPinHeader => 'PIN DU SALON';

  @override
  String get copyCode => 'Copier le code';

  @override
  String get copyPin => 'Copier le PIN';

  @override
  String get roomCodeCopied => 'Code du salon copié dans le presse-papiers';

  @override
  String get roomPinCopied => 'PIN du salon copié dans le presse-papiers';

  @override
  String get scanToJoinCloud =>
      'Scannez ou ouvrez le lien depuis n\'importe où pour rejoindre';

  @override
  String get scanToJoinLocal =>
      'Scannez avec Ember Audio pour rejoindre la session';

  @override
  String get directJoinLink => 'Lien direct d\'accès';

  @override
  String get webCompanion => 'Compagnon Web';

  @override
  String get copyLink => 'Copier le lien';

  @override
  String get joinLinkCopied => 'Lien copié dans le presse-papiers';

  @override
  String get sessionPermissions => 'PERMISSIONS DE LA SESSION';

  @override
  String get guestPlaybackControls => 'Contrôles de lecture pour les invités';

  @override
  String get allowGuestsToControlPlayback =>
      'Permettre aux invités de mettre en pause, lire et passer';

  @override
  String get queueReordering => 'Réorganisation de la file';

  @override
  String get allowGuestsToReorderQueue =>
      'Permettre aux invités de modifier l\'ordre des morceaux';

  @override
  String get guestTrackSubmissions => 'Ajout de morceaux par les invités';

  @override
  String get allowGuestsToSubmitTracks =>
      'Permettre aux invités de rechercher et ajouter des morceaux';

  @override
  String get nameLocked => 'Nom verrouillé';

  @override
  String get unlockGuestName => 'Déverrouiller le nom de l\'invité';

  @override
  String get lockGuestName => 'Verrouiller le nom de l\'invité';

  @override
  String get renameGuest => 'Renommer l\'invité';

  @override
  String get removeParticipant => 'Retirer le participant';

  @override
  String get endMixtapeSession => 'Terminer la session Mixtape';

  @override
  String get invalidMixtapeQrCode => 'Code QR Mixtape non valide';

  @override
  String get cloudCodeTab => 'Code Cloud';

  @override
  String get nearbyWifiTab => 'Wi-Fi à proximité';

  @override
  String get manualIpTab => 'IP manuelle';

  @override
  String get yourNicknameOptional => 'Votre pseudo (Facultatif)';

  @override
  String get nicknameNatoHint => 'Lettre OTAN par défaut (ex. Alfa)';

  @override
  String get scanQrCodeToJoin => 'Scanner le code QR pour rejoindre';

  @override
  String get cloudRoomCodeHeader => 'CODE SALON CLOUD';

  @override
  String get enterRoomCodePrompt =>
      'Entrez le code à 6 lettres fourni par l\'hôte.';

  @override
  String get sixLetterRoomCode => 'Code de salon à 6 lettres';

  @override
  String get pleaseEnterValidRoomCode =>
      'Veuillez entrer un code de salon valide à 6 lettres';

  @override
  String get joinCloudMixtape => 'Rejoindre Cloud Mixtape';

  @override
  String get scanningLocalWifiForMixtapes =>
      'Recherche de Mixtapes sur le Wi-Fi local...';

  @override
  String get foundSessionsHeader => 'SESSIONS TROUVÉES';

  @override
  String get directWifiHeader => 'CONNEXION WI-FI DIRECTE';

  @override
  String get hostIpAddress => 'Adresse IP de l\'hôte';

  @override
  String get hostIpHint => 'ex. 192.168.1.45';

  @override
  String get fourDigitRoomPin => 'PIN de salon à 4 chiffres';

  @override
  String get roomPinHint => 'ex. 7842';

  @override
  String get pleaseEnterHostIpAndPin =>
      'Veuillez entrer l\'IP et le PIN de l\'hôte';

  @override
  String get connectToSession => 'Se connecter à la session';

  @override
  String get mixtapeLive => 'Mixtape en direct';

  @override
  String get mixtapeActive => 'Mixtape active';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return 'Ajouté par $nickname';
  }

  @override
  String get replay10s => 'Reculer de 10 s';

  @override
  String get forward10s => 'Avancer de 10 s';

  @override
  String get noTracksInLibrary => 'Aucun titre dans la bibliothèque';

  @override
  String get importSomeMusicFirst => 'Importez d\'abord de la musique';

  @override
  String noTracksMatchingQuery(String query) {
    return 'Aucun titre ne correspond à « $query »';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return 'Impossible de lire « $title » sans connexion Internet.';
  }

  @override
  String get viewTracks => 'Voir les pistes';

  @override
  String get inLibrary => 'Dans la bibliothèque';

  @override
  String get statusPlayed => 'Écouté';

  @override
  String versionWithBuild(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return 'Version $version';
  }

  @override
  String get madeWithLove => 'Fait avec ❤️ par des humains.';

  @override
  String get searchSongsArtistsAlbumsHint =>
      'Rechercher titres, artistes, albums...';

  @override
  String get join => 'Rejoindre';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return 'Connecté à votre relais auto-hébergé sur $host.';
  }

  @override
  String get mixtapeCloudGuestsInfo =>
      'Les invités peuvent rejoindre via données mobiles ou n\'importe quel Wi-Fi à l\'aide d\'un code de salon à 6 lettres.';

  @override
  String get mixtapeLocalWifiGuestsInfo =>
      'Les invités doivent être sur le même réseau Wi-Fi local.';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return 'Relais : $host (Gratuit personnalisé)';
  }

  @override
  String get mixtapeOfficialRelayStatus =>
      'Relais : api.emberaud.io (Officiel)';

  @override
  String get sleepTimer => 'Minuteur de veille';

  @override
  String get sleepTimerTurnOff => 'Désactiver le minuteur';

  @override
  String get sleepTimerEndOfTrack => 'Fin du morceau actuel';

  @override
  String get sleepTimerEndOfEpisode => 'Fin de l\'épisode actuel';

  @override
  String get sleepTimerFadeOut => 'Fondu de sortie audio';

  @override
  String get sleepTimerFadeOutDesc =>
      'Diminue progressivement le volume au cours des 30 dernières secondes';

  @override
  String get sleepTimerCustom => 'Durée personnalisée';

  @override
  String get sleepTimerAdd5Min => '+5 min';

  @override
  String get sleepTimerAdd15Min => '+15 min';

  @override
  String get sleepTimerCancelled => 'Minuteur de veille désactivé';

  @override
  String sleepTimerSetFor(String time) {
    return 'Minuteur de veille réglé sur $time';
  }

  @override
  String sleepTimerActive(String time) {
    return 'Minuteur : $time';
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
  String get equalizer => 'Égaliseur';

  @override
  String get equalizerEnable => 'Activer l\'égaliseur';

  @override
  String get equalizerDescription =>
      'Régler la réponse en fréquence sur 10 bandes et les commandes de tonalité';

  @override
  String get equalizerPresets => 'Préréglages';

  @override
  String get equalizerPreset => 'Préréglage';

  @override
  String get equalizerReset => 'Réinitialiser';

  @override
  String get equalizerSavePreset => 'Enregistrer le préréglage';

  @override
  String get equalizerPresetName => 'Nom du préréglage';

  @override
  String get equalizerDeletePreset => 'Supprimer le préréglage';

  @override
  String get equalizerCustom => 'Personnalisé';

  @override
  String get equalizerToneControls => 'Commandes de tonalité';

  @override
  String get equalizerBassBoost => 'Amplification des basses';

  @override
  String get equalizerTrebleBoost => 'Aigus';

  @override
  String get equalizerPresetFlat => 'Plat';

  @override
  String get equalizerPresetAcoustic => 'Acoustique';

  @override
  String get equalizerPresetBassBooster => 'Amplificateur de basses';

  @override
  String get equalizerPresetBassReducer => 'Atténuateur de basses';

  @override
  String get equalizerPresetClassical => 'Classique';

  @override
  String get equalizerPresetElectronic => 'Électronique';

  @override
  String get equalizerPresetHipHop => 'Hip-hop';

  @override
  String get equalizerPresetPop => 'Pop';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetVocalBoost => 'Amplification vocale';

  @override
  String equalizerPresetSaved(String name) {
    return 'Préréglage \"$name\" enregistré';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return 'Préréglage \"$name\" supprimé';
  }

  @override
  String get favorites => 'Favoris';

  @override
  String get favorite => 'Favori';

  @override
  String get addToFavorites => 'Ajouter aux favoris';

  @override
  String get removeFromFavorites => 'Retirer des favoris';

  @override
  String get addedToFavorites => 'Ajouté aux favoris';

  @override
  String get removedFromFavorites => 'Retiré des favoris';

  @override
  String get favoritesDescription => 'Vos morceaux préférés';

  @override
  String get noFavoritesYet => 'Aucun favori pour le moment';

  @override
  String get noFavoritesYetDesc =>
      'Appuyez sur le cœur d\'un morceau pour l\'ajouter à vos favoris';

  @override
  String get audioOutput => 'Sortie audio';

  @override
  String get wirelessAudio => 'Audio sans fil';

  @override
  String get standardAudioOutput => 'Sortie intégrée / filaire';

  @override
  String get speaker => 'Haut-parleur';

  @override
  String get headphones => 'Casque / Écouteurs';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get castAudio => 'Cast / Audio sans fil';

  @override
  String connectedTo(String device) {
    return 'Connecté à $device';
  }

  @override
  String get airPlayOrBluetooth => 'AirPlay et Bluetooth';

  @override
  String get switchAudioDevice => 'Changer d\'appareil audio';

  @override
  String get activeRoute => 'Actif';

  @override
  String get offlineOnlyWhenNoWifi =>
      'Lire uniquement le contenu téléchargé sans Wi-Fi / Mode avion';

  @override
  String get offlineOnlyWhenNoWifiDesc =>
      'Empêche la diffusion de fichiers distants en mode avion ou hors Wi-Fi.';

  @override
  String get trackNotDownloadedForOfflinePlayback =>
      'Piste non téléchargée pour la lecture hors ligne.';

  @override
  String get scrobbling => 'Scrobbling';

  @override
  String get enableLastFm => 'Activer Last.fm';

  @override
  String get enableListenBrainz => 'Activer ListenBrainz';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Compte Last.fm';

  @override
  String get lastFmCredentialsNotice =>
      'Vos identifiants sont uniquement partagés avec Last.fm et ne sont jamais transmis à des tiers.';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'Compte ListenBrainz';

  @override
  String get listenBrainzCredentialsNotice =>
      'Votre jeton est uniquement partagé avec ListenBrainz et n\'est jamais transmis à des tiers.';

  @override
  String get logInToScrobble =>
      'Connectez-vous pour enregistrer votre historique d\'écoute';

  @override
  String get enterUserToken =>
      'Entrez le jeton utilisateur de votre profil ListenBrainz';

  @override
  String authenticatedAs(String username) {
    return 'Connecté en tant que $username';
  }

  @override
  String get notConnected => 'Non connecté';

  @override
  String get connect => 'Connecter';

  @override
  String get userToken => 'Jeton utilisateur';

  @override
  String get scrobblePodcasts => 'Scrobbler les podcasts';

  @override
  String get scrobblePodcastsDesc =>
      'Envoyer l\'historique d\'écoute des épisodes de podcast';

  @override
  String get scrobbleWifiOnly => 'Scrobbler uniquement en Wi-Fi';

  @override
  String get scrobbleWifiOnlyDesc =>
      'Mettre en file d\'attente sur réseau mobile et envoyer en Wi-Fi';

  @override
  String get pendingScrobbles => 'Scrobbles en attente';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString scrobbles en attente',
      one: '1 scrobble en attente',
      zero: 'Aucun scrobble en attente',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc =>
      'Les scrobbles hors ligne se synchronisent automatiquement lors de la reconnexion';

  @override
  String get flushScrobblesNow => 'Synchroniser maintenant';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString scrobbles synchronisés',
      one: '1 scrobble synchronisé',
      zero: 'Aucun scrobble à synchroniser',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => 'Exporter le rapport de diagnostic';

  @override
  String get exportDiagnosticReportSubtitle =>
      'Générer et partager un rapport anonymisé pour le dépannage';

  @override
  String get termsOfUseSubtitle =>
      'CLUF standard Apple (distribution App Store ; code source sous AGPL-3.0)';

  @override
  String get viewOnline => 'Voir en ligne';

  @override
  String get offload => 'Décharger';

  @override
  String trackOffloaded(String title) {
    return '« $title » déchargé';
  }

  @override
  String offloadedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux déchargés',
      one: '1 morceau déchargé',
    );
    return '$_temp0';
  }

  @override
  String offloadingTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Déchargement de $count morceaux...',
      one: 'Déchargement de 1 morceau...',
    );
    return '$_temp0';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restants ($duration restantes)',
      one: '1 restant ($duration restante)',
    );
    return '$_temp0';
  }

  @override
  String get libraryGroupAlbum => 'Album';

  @override
  String get offlineOnlyDuration => 'Garder activé pendant';

  @override
  String get offlineOnlyDurationUntilTurnedOff => 'Jusqu\'à désactivation';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc =>
      'Reste actif jusqu\'à ce que vous désactiviez ce paramètre.';

  @override
  String get offlineOnlyDuration30Min => '30 min';

  @override
  String get offlineOnlyDuration1Hour => '1 heure';

  @override
  String get offlineOnlyDuration2Hours => '2 heures';

  @override
  String get offlineOnlyDuration4Hours => '4 heures';

  @override
  String get offlineOnlyDuration8Hours => '8 heures';

  @override
  String get offlineOnlyDuration12Hours => '12 heures';

  @override
  String get offlineOnlyDuration24Hours => '24 heures';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return 'Se désactivera automatiquement à $time.';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return 'Se désactivera automatiquement demain à $time.';
  }

  @override
  String get downloadAllTracks => 'Télécharger toutes les pistes';

  @override
  String get mixtapeQueueDialogTitle => 'File d\'attente Mixtape';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres à venir',
      one: '1 titre à venir',
    );
    return 'Vous avez actuellement $_temp0 dans votre file d\'attente. Voulez-vous démarrer une nouvelle file ou utiliser votre file actuelle pour cette session Mixtape ?';
  }

  @override
  String get startNewQueue => 'Nouvelle file';

  @override
  String get useCurrentQueue => 'Utiliser la file actuelle';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return 'Saisissez le code PIN à 4 chiffres affiché sur l\'appareil hôte pour rejoindre $sessionName.';
  }

  @override
  String get confirmExternalHostTitle => 'Se connecter à l\'hôte ?';

  @override
  String confirmExternalHostMessage(String host) {
    return 'Ce code QR pointe vers $host. Ne rejoignez que des sessions Mixtape hébergées par des personnes de confiance.';
  }

  @override
  String get hideFromMixtapeSearch => 'Masquer de la recherche Mixtape';

  @override
  String get unhideFromMixtapeSearch => 'Afficher dans la recherche Mixtape';

  @override
  String get hiddenFromMixtapeSearch => 'Masqué de la recherche Mixtape';

  @override
  String get unhiddenFromMixtapeSearch => 'Visible dans la recherche Mixtape';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      'Gardez Ember ouvert ou lancez un morceau afin que les invités sur le Wi-Fi restent connectés et puissent rechercher.';

  @override
  String get keepScreenOn => 'Garder l’écran allumé';

  @override
  String get keepScreenOnWhileHostingSubtitle =>
      'Empêche le verrouillage automatique de l’écran pendant cette session Mixtape';

  @override
  String get keepScreenOnDefaultSubtitle =>
      'Garde automatiquement l’écran allumé lors de l’hébergement d’une Mixtape';

  @override
  String get mixtapeSectionGuestSearch => 'Recherche des invités et contenu';

  @override
  String get mixtapeSectionHostingDefaults =>
      'Paramètres par défaut d’hébergement';

  @override
  String get mixtapeSectionDefaultPermissions =>
      'Autorisations par défaut de la session';

  @override
  String get mixtapeSectionSessionLimits => 'Limites de la session';

  @override
  String get mixtapeSectionNetworkRelay => 'Réseau et relais';

  @override
  String get mixtapeHiddenItemsTitle => 'Masqués de la recherche Mixtape';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '$count masqué(s)';
  }

  @override
  String get mixtapeHiddenItemsNone => 'Aucun';

  @override
  String get mixtapeHiddenItemsEmpty =>
      'Aucun morceau, album ou artiste n’est masqué de la recherche Mixtape.';

  @override
  String get mixtapeUnhideAll => 'Tout afficher';

  @override
  String get mixtapeUnhideAllConfirm =>
      'Rendre à nouveau visibles tous les morceaux, albums et artistes masqués dans les recherches Mixtape ?';

  @override
  String get mixtapeHideExplicit => 'Masquer les morceaux explicites';

  @override
  String get mixtapeHideExplicitSubtitle =>
      'Exclure les morceaux explicites des recherches et ajouts des invités';

  @override
  String get mixtapeDefaultHostNickname => 'Pseudo d’hôte par défaut';

  @override
  String get mixtapeDefaultHostingMode => 'Mode d’hébergement par défaut';

  @override
  String get mixtapeQueueStartBehavior => 'File d’attente au démarrage';

  @override
  String get mixtapeQueueBehaviorAsk => 'Demander à chaque fois';

  @override
  String get mixtapeQueueBehaviorStartNew =>
      'Toujours démarrer une nouvelle file';

  @override
  String get mixtapeQueueBehaviorUseCurrent =>
      'Toujours utiliser la file actuelle';

  @override
  String get guestTrackRemoval => 'Suppression de morceaux par les invités';

  @override
  String get allowGuestsToRemoveTracks =>
      'Autoriser les invités à retirer n’importe quel morceau de la file';

  @override
  String get lockGuestNicknamesByDefault =>
      'Verrouiller les pseudos des invités par défaut';

  @override
  String get lockGuestNicknamesByDefaultSubtitle =>
      'Garder les pseudos attribués verrouillés sauf déverrouillage par l’hôte';

  @override
  String get mixtapeMaxGuests => 'Invités max.';

  @override
  String get mixtapeMaxQueueLength => 'Taille max. de la file';

  @override
  String get mixtapeLocalServerPort => 'Port du serveur Wi-Fi local';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535 (8080 par défaut)';

  @override
  String get mixtapeInvalidPortRange =>
      'Saisissez un port entre 1024 et 65535.';

  @override
  String get screenOrientation => 'Orientation de l\'écran';

  @override
  String get orientationSystem => 'Automatique';

  @override
  String get orientationSystemSubtitle => 'Suivre la rotation de l\'appareil.';

  @override
  String get orientationPortrait => 'Portrait';

  @override
  String get orientationPortraitSubtitle =>
      'Verrouiller l\'application en orientation verticale.';

  @override
  String get orientationLandscape => 'Paysage';

  @override
  String get orientationLandscapeSubtitle =>
      'Verrouiller l\'application en orientation horizontale.';

  @override
  String get showcaseAppearanceOrientationDesc =>
      'Choisissez si l\'application pivote automatiquement ou reste verrouillée en mode portrait ou paysage.';

  @override
  String get sourceCodeAndLicenseTitle => 'Code source et licence (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'Logiciel libre sous GNU AGPL-3.0 · Voir le code source sur GitHub';

  @override
  String get showcaseSourceCodeDesc =>
      'Consultez le dépôt public du code source d\'Ember Audio et la licence GNU AGPL-3.0.';

  @override
  String get aboutLicenseTitle => 'Licence et code source';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC.\nEmber Audio est un logiciel libre sous licence GNU Affero General Public License v3.0 ou ultérieure (AGPL-3.0-or-later), avec les exceptions de la section 7 pour la distribution sur les boutiques d\'applications et les SDK de plateforme. Vous pouvez le redistribuer et le modifier selon la licence AGPL-3.0. Ce programme est fourni SANS AUCUNE GARANTIE.';

  @override
  String get aboutMediaEngineCreditsBody =>
      'La lecture audio lie dynamiquement FFmpeg (GNU LGPL-3.0+) et libmpv (GNU LGPL-2.1+) via media_kit_libs_audio. Consultez Licences open source ci-dessous pour les textes complets AGPL-3.0, LGPL-3.0, LGPL-2.1 et les avis tiers.';

  @override
  String get sourceCodeGithub => 'Code source (GitHub)';

  @override
  String get licenseAgplLabel => 'Licence (AGPL-3.0)';

  @override
  String get downloadStorageLimit => 'Limite de stockage des téléchargements';

  @override
  String get downloadStorageLimitDesc =>
      'Espace maximal pour l\'audio téléchargé. Au moins 500 Mo restent toujours libres sur l\'appareil.';

  @override
  String get downloadStorageLimitUnlimited => 'Illimité';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb Go';
  }

  @override
  String downloadStorageUsage(String used) {
    return '$used utilisés';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return '$used utilisés sur $limit';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      'Limitez l\'espace de stockage local utilisé par les pistes et podcasts téléchargés. Au moins 500 Mo restent toujours libres sur votre appareil.';

  @override
  String get collapsePlayer => 'Réduire le lecteur';

  @override
  String get buffering => 'Mise en mémoire tampon';

  @override
  String get playbackPosition => 'Position de lecture';

  @override
  String get clear => 'Effacer';

  @override
  String get done => 'Terminé';

  @override
  String get edit => 'Modifier';

  @override
  String get zoomIn => 'Zoom avant';

  @override
  String get zoomOut => 'Zoom arrière';

  @override
  String get switchToVisualizer => 'Afficher le visualiseur';

  @override
  String get switchToArtwork => 'Afficher la pochette';

  @override
  String get shuffleOn => 'Lecture aléatoire : activée';

  @override
  String get shuffleOff => 'Lecture aléatoire : désactivée';

  @override
  String get repeatOff => 'Répéter : désactivé';

  @override
  String get repeatAll => 'Répéter : tout';

  @override
  String get repeatOne => 'Répéter : une piste';

  @override
  String get playbackStatusPlaying => 'En lecture';

  @override
  String get playbackStatusPaused => 'En pause';

  @override
  String get serverName => 'Nom du serveur';

  @override
  String fieldRequired(String field) {
    return '$field est requis';
  }

  @override
  String get invalidPortRange => 'Saisissez un port valide (1–65535)';

  @override
  String get invalidServerUrlScheme =>
      'L\'URL doit commencer par http:// ou https://';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get showFrontCover => 'Afficher la pochette avant';

  @override
  String get showBackCover => 'Afficher la pochette arrière';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return 'Traitement de $current sur $total fichiers ($percent %)';
  }

  @override
  String get importProcessingLibraryFiles =>
      'Traitement des fichiers de la bibliothèque...';

  @override
  String get getStarted => 'Commencer';

  @override
  String get proPlansLoadFailed =>
      'Impossible de charger les offres d\'abonnement depuis la boutique. Veuillez réessayer.';

  @override
  String proRateWeekly(String price) {
    return 'semaine à $price';
  }

  @override
  String proRateMonthly(String price) {
    return 'mois à $price';
  }

  @override
  String proRateAnnual(String price) {
    return 'an à $price';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return 'Le paiement sera débité de votre compte App Store lors de la confirmation de l\'achat. L\'abonnement se renouvelle automatiquement chaque $rate jusqu\'à son annulation dans les réglages de votre compte App Store au moins 24 heures avant la fin de la période en cours. Vous pouvez gérer ou annuler votre abonnement à tout moment dans les réglages de votre identifiant Apple. En appuyant sur Continuer, vous acceptez ce renouvellement automatique, nos Conditions d\'utilisation (CLUF) et notre Politique de confidentialité.';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return 'Le paiement sera débité de votre compte Google Play lors de la confirmation de l\'achat. L\'abonnement se renouvelle automatiquement chaque $rate jusqu\'à son annulation dans les abonnements Google Play avant la fin de la période en cours. Le code source d\'Ember Audio est sous licence GNU AGPL-3.0 ; votre abonnement débloque le relais Cloud Mixtape hébergé.';
  }

  @override
  String get loading => 'Chargement';

  @override
  String get rssPreferSkipRewindControls =>
      'Privilégier les boutons avancer/reculer de 10 s';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      'Afficher les boutons avancer et reculer de 10 secondes au lieu de précédent et suivant sur l\'écran de verrouillage et le centre multimédia';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      'Affiche des commandes pour reculer et avancer de 10 secondes au lieu de précédent et suivant sur l\'écran de verrouillage et le centre multimédia lors de la lecture d\'épisodes de podcast.';
}
