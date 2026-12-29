// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get tabMusic => 'Música';

  @override
  String get tabRssFeeds => 'Canales RSS';

  @override
  String get navSearch => 'Buscar';

  @override
  String get navPlaylists => 'Listas';

  @override
  String get navRemote => 'Remoto';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get nowPlaying => 'Reproduciendo';

  @override
  String get play => 'Reproducir';

  @override
  String get pause => 'Pausar';

  @override
  String get skipNext => 'Siguiente';

  @override
  String get skipPrevious => 'Anterior';

  @override
  String get shuffle => 'Aleatorio';

  @override
  String get repeat => 'Repetir';

  @override
  String get queue => 'Cola';

  @override
  String get emptyLibrary =>
      'Aún no hay pistas. Importa medios o descarga desde un servidor remoto.';

  @override
  String get importMedia => 'Importar medios';

  @override
  String get scanLibrary => 'Escanear biblioteca';

  @override
  String get unknownArtist => 'Artista desconocido';

  @override
  String get unknownAlbum => 'Álbum desconocido';

  @override
  String get unknownTitle => 'Título desconocido';

  @override
  String get artists => 'Artistas';

  @override
  String get albums => 'Álbumes';

  @override
  String get appearsOn => 'Aparece en';

  @override
  String get songs => 'Canciones';

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artistas',
      one: '1 artista',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count álbumes',
      one: '1 álbum',
    );
    return '$_temp0';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    return '$_temp0';
  }

  @override
  String get createPlaylist => 'Crear lista';

  @override
  String get generateMoodPlaylist => 'Generar lista según el estado de ánimo';

  @override
  String get importRemotePlaylist => 'Importar del servidor';

  @override
  String get selectServer => 'Seleccionar servidor';

  @override
  String get noRemotePlaylistsFound =>
      'No se encontraron listas en este servidor.';

  @override
  String get noRemoteServersConfigured =>
      'No hay servidores remotos configurados.';

  @override
  String get configureServerInRemote =>
      'Agrega un servidor en la pestaña Remoto para importar listas.';

  @override
  String get importPlaylist => 'Importar lista';

  @override
  String get importingPlaylist => 'Importando lista...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    return 'Lista \"$name\" importada ($_temp0)';
  }

  @override
  String get selectMood => 'Seleccionar estado de ánimo';

  @override
  String get regeneratePlaylist => 'Regenerar lista';

  @override
  String get renamePlaylist => 'Renombrar lista';

  @override
  String get deletePlaylist => 'Eliminar lista';

  @override
  String get playlistName => 'Nombre de la lista';

  @override
  String get addToPlaylist => 'Añadir a la lista';

  @override
  String get removeFromPlaylist => 'Eliminar de la playlist';

  @override
  String get emptyPlaylist => 'Esta lista está vacía.';

  @override
  String get remoteServers => 'Servidores remotos';

  @override
  String get addServer => 'Añadir servidor';

  @override
  String get serverType => 'Tipo de servidor';

  @override
  String get token => 'Token';

  @override
  String get editServer => 'Editar servidor';

  @override
  String get host => 'Host';

  @override
  String get port => 'Puerto';

  @override
  String get username => 'Nombre de usuario';

  @override
  String get password => 'Contraseña';

  @override
  String get remoteRoot => 'Raíz remota';

  @override
  String get testConnection => 'Probar conexión';

  @override
  String get connectionSuccess => 'Conectado con éxito';

  @override
  String get connectionFailed => 'Conexión fallida';

  @override
  String get browse => 'Navegar';

  @override
  String get download => 'Descargar';

  @override
  String get downloads => 'Descargas';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get retry => 'Reintentar';

  @override
  String get visualizer => 'Visualizador';

  @override
  String get visualizerBars => 'Barras';

  @override
  String get visualizerWaveform => 'Forma de onda';

  @override
  String get visualizerCircular => 'Circular';

  @override
  String get visualizerAlbumArtBars => 'Barras de portada de álbum';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get language => 'Idioma';

  @override
  String get appearance => 'Apariencia';

  @override
  String get colorScheme => 'Esquema de colores';

  @override
  String get playback => 'Reproducción';

  @override
  String get playbackSpeed => 'Velocidad de reproducción';

  @override
  String get streamingQuality => 'Calidad de transmisión';

  @override
  String get downloadQuality => 'Calidad de descarga';

  @override
  String get audioQualityLow => 'Baja (96 kbps)';

  @override
  String get audioQualityMedium => 'Media (160 kbps)';

  @override
  String get audioQualityHigh => 'Alta (320 kbps)';

  @override
  String get audioQualityLossless => 'Sin pérdida';

  @override
  String get errorGeneric => 'Algo salió mal';

  @override
  String get confirmDelete => '¿Está seguro de que desea eliminar esto?';

  @override
  String get noServers => 'No hay servidores configurados.';

  @override
  String get downloadQueued => 'Descarga en cola';

  @override
  String get downloadComplete => 'Descarga completa';

  @override
  String get downloadFailed => 'Error en la descarga';

  @override
  String get search => 'Buscar';

  @override
  String get tracks => 'Pistas';

  @override
  String get settings => 'Ajustes';

  @override
  String get resumePlayback => 'Reanudar reproducción';

  @override
  String get crossfade => 'Fundido cruzado';

  @override
  String get normalizeVolume => 'Normalizar volumen';

  @override
  String get normalizeVolumeSubtitle =>
      'Establecer el mismo nivel de volumen para todas las canciones';

  @override
  String get volumeLevel => 'Nivel de volumen';

  @override
  String get volumeLevelQuiet => 'Bajo (-19 LUFS)';

  @override
  String get volumeLevelQuietDesc =>
      'Rango dinámico máximo; ideal para entornos tranquilos';

  @override
  String get volumeLevelNormal => 'Normal (-14 LUFS)';

  @override
  String get volumeLevelNormalDesc =>
      'Estándar; rango dinámico y volumen equilibrados';

  @override
  String get volumeLevelLoud => 'Alto (-11 LUFS)';

  @override
  String get volumeLevelLoudDesc =>
      'Mayor volumen con limitador de picos; ideal para entornos ruidosos';

  @override
  String get autoRegenerateMoodPlaylists =>
      'Regenerar automáticamente listas por estado de ánimo';

  @override
  String get downloadOverWifiOnly => 'Descargar solo por Wi-Fi';

  @override
  String get downloadOverWifiOnlyDesc =>
      'Restringir las descargas en segundo plano y la búsqueda de actualizaciones solo a Wi-Fi';

  @override
  String get downloadNotifications => 'Notificaciones de descarga';

  @override
  String get downloadNotificationsDesc =>
      'Mostrar el progreso de descarga fuera de la aplicación';

  @override
  String get downloadNotificationStyle => 'Visualización del progreso';

  @override
  String get downloadNotificationStyleDesc =>
      'Elige cómo se muestra el progreso fuera de la aplicación';

  @override
  String get downloadNotificationStyleNotifications => 'Notificaciones';

  @override
  String get downloadNotificationStyleLiveActivities => 'Actividades en vivo';

  @override
  String get maxConcurrentDownloads => 'Límite de descargas simultáneas';

  @override
  String get hideIncompatibleFiles => 'Ocultar archivos incompatibles';

  @override
  String get hideIncompatibleFilesSubtitle =>
      'Filtra los archivos en el navegador remoto que la aplicación no puede reproducir';

  @override
  String get incompatibleFile => 'Archivo incompatible';

  @override
  String get libraryAndPerformance => 'Biblioteca y rendimiento';

  @override
  String get regenerateArtworkThumbnails => 'Regenerar miniaturas de portadas';

  @override
  String get regenerateThumbnailsSubtitle =>
      'Crea miniaturas optimizadas pequeñas (128x128), medianas (512x512) y grandes (2048x2048) para todas las pistas';

  @override
  String get regeneratingThumbnails =>
      'Regenerando miniaturas de portadas en segundo plano...';

  @override
  String regeneratedThumbnailsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Miniaturas regeneradas para $count canciones',
      one: 'Miniatura regenerada para 1 canción',
    );
    return '$_temp0';
  }

  @override
  String downloadingTab(int count) {
    return 'Descargando ($count)';
  }

  @override
  String queuedTab(int count) {
    return 'En cola ($count)';
  }

  @override
  String completedTab(int count) {
    return 'Completado ($count)';
  }

  @override
  String get clearDownloadCache => 'Borrar caché de descargas';

  @override
  String get clearDownloadCacheSubtitle =>
      'Elimina todos los registros de descargas completadas de la base de datos';

  @override
  String get downloadCacheCleared => 'Caché de descargas borrada';

  @override
  String queuedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones en cola',
      one: '1 canción en cola',
    );
    return '$_temp0';
  }

  @override
  String get deleteTracks => 'Eliminar canciones';

  @override
  String confirmDeleteTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '¿Está seguro de que desea eliminar permanentemente estas $count canciones del disco?',
      one:
          '¿Está seguro de que desea eliminar permanentemente esta canción del disco?',
    );
    return '$_temp0';
  }

  @override
  String get editTags => 'Editar etiquetas';

  @override
  String get musicBrainzInfo => 'Información de MusicBrainz';

  @override
  String get toggleFilter => 'Alternar filtro';

  @override
  String get searchSongHint => 'Buscar canción...';

  @override
  String get genres => 'Géneros';

  @override
  String get noTracksMatchFilter => 'Ninguna canción coincide con tu filtro';

  @override
  String discNumber(int number) {
    return 'Disco $number';
  }

  @override
  String get options => 'Opciones';

  @override
  String get trackInfo => 'Información de la canción';

  @override
  String get musicBrainzEnterArtistAlbum =>
      'Por favor ingresa un artista y álbum para autocompletar desde MusicBrainz.';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return 'No se encontró ningún lanzamiento en MusicBrainz para \"$artist - $album\".';
  }

  @override
  String get selectRelease => 'Seleccionar lanzamiento';

  @override
  String tracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    return '$_temp0';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return 'No se encontraron canciones en MusicBrainz para \"$artist - $album\".';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Metadatos autocompletados desde MusicBrainz ($count canciones coincidentes)',
      one:
          'Metadatos autocompletados desde MusicBrainz (1 canción coincidente)',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzConnectionError =>
      'No se puede conectar a MusicBrainz. Por favor verifica tu conexión a internet.';

  @override
  String musicBrainzFetchFailed(String error) {
    return 'Error al obtener datos de MusicBrainz: $error';
  }

  @override
  String get editTrackTags => 'Editar etiquetas de la canción';

  @override
  String editTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Editar etiquetas ($count canciones)',
      one: 'Editar etiquetas (1 canción)',
    );
    return '$_temp0';
  }

  @override
  String get autoFill => 'Autocompletar';

  @override
  String get title => 'Título';

  @override
  String get titleCannotBeEditedMulti =>
      'El título no se puede editar para varias canciones';

  @override
  String get artist => 'Artista';

  @override
  String get album => 'Álbum';

  @override
  String get trackNumberLabel => 'N.º de pista';

  @override
  String get notApplicableMultiSelect => 'N/A para selección múltiple';

  @override
  String get discNumberLabel => 'N.º de disco';

  @override
  String get genre => 'Género';

  @override
  String get explicitContent => 'Contenido explícito';

  @override
  String updatedTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Etiquetas actualizadas para $count canciones',
      one: 'Etiquetas actualizadas para 1 canción',
    );
    return '$_temp0';
  }

  @override
  String get addToQueue => 'Añadir a la cola';

  @override
  String get failedToRecognizeFileFormat =>
      'No se pudo reconocer el formato del archivo';

  @override
  String addedToQueue(String title) {
    return '\"$title\" añadida a la cola';
  }

  @override
  String get hide => 'Ocultar';

  @override
  String trackHidden(String title) {
    return '\"$title\" ocultada';
  }

  @override
  String get reorder => 'Reordenar';

  @override
  String get goToAlbum => 'Ir al álbum';

  @override
  String get goToArtist => 'Ir al artista';

  @override
  String get saveToLibrary => 'Guardar en la biblioteca';

  @override
  String get close => 'Cerrar';

  @override
  String countryLabel(String country) {
    return 'País: $country';
  }

  @override
  String get noMusicBrainzData => 'No se encontraron datos en MusicBrainz.';

  @override
  String get artistInfo => 'Información del artista';

  @override
  String get albumInfo => 'Información del álbum';

  @override
  String lengthLabel(String length) {
    return 'Duración: $length';
  }

  @override
  String releasedLabel(String date) {
    return 'Lanzamiento: $date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos añadidos a la cola de descarga',
      one: '1 archivo añadido a la cola de descarga',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => 'Desconectar';

  @override
  String get confirmDisconnectServer =>
      '¿Está seguro de que desea desconectarse de este servidor remoto?';

  @override
  String get filePickerTimeout =>
      'Se agotó el tiempo de espera del selector de archivos o no se pudo acceder a los archivos. Asegúrese de que los archivos estén guardados localmente en su dispositivo.';

  @override
  String get filePickerInaccessible =>
      'No se pudo acceder a los archivos seleccionados. Asegúrese de que los archivos estén guardados localmente en su dispositivo.';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped inaccesibles',
      one: '1 inaccesible',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importando $count archivos ($_temp0 omitidos)',
      one: 'Importando 1 archivo ($skipped inaccesible omitido)',
    );
    return '$_temp1';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importando $count archivos...',
      one: 'Importando 1 archivo...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return 'Error del selector de archivos: $error';
  }

  @override
  String get importingMusic => 'Importando música';

  @override
  String selectedCount(int count) {
    return '$count seleccionado(s)';
  }

  @override
  String get deselectAll => 'Deseleccionar todo';

  @override
  String get selectAll => 'Seleccionar todo';

  @override
  String get trash => 'Papelera';

  @override
  String get queueIsEmpty => 'La cola está vacía';

  @override
  String get playNext => 'Reproducir a continuación';

  @override
  String playingNextTrack(String title) {
    return 'Reproduciendo a continuación: $title';
  }

  @override
  String get uploadImage => 'Subir imagen';

  @override
  String get removeImage => 'Eliminar imagen';

  @override
  String get playlistImageUploaded => 'Imagen de lista subida';

  @override
  String failedToUploadImage(String error) {
    return 'Error al subir la imagen: $error';
  }

  @override
  String get playlistImageRemoved => 'Imagen de lista eliminada';

  @override
  String failedToRemoveImage(String error) {
    return 'Error al eliminar la imagen: $error';
  }

  @override
  String get coverImage => 'Imagen de portada';

  @override
  String get remove => 'Eliminar';

  @override
  String get containerBgImage => 'Imagen de fondo';

  @override
  String get reorderPlaylist => 'Reordenar lista';

  @override
  String get noTracksInPlaylist => 'No hay canciones en la lista';

  @override
  String addedTracksToPlaylist(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones añadidas a $name',
      one: '1 canción añadida a $name',
    );
    return '$_temp0';
  }

  @override
  String get noActiveDownloads => 'Sin descargas activas';

  @override
  String get noQueuedDownloads => 'Sin descargas en cola';

  @override
  String get waitingInQueue => 'Esperando en cola...';

  @override
  String get noCompletedDownloads => 'Sin descargas completadas';

  @override
  String get completedTapToPlay => 'Completado · Tocar para reproducir';

  @override
  String playingFile(String fileName) {
    return 'Reproduciendo $fileName';
  }

  @override
  String get songFileNotFound =>
      'Archivo de canción no encontrado en la biblioteca';

  @override
  String get importingMedia => 'Importando archivos...';

  @override
  String get importFiles => 'Importar archivos';

  @override
  String queuedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones en cola',
      one: '1 canción en cola',
    );
    return '$_temp0';
  }

  @override
  String trashedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones movidas a la papelera',
      one: '1 canción movida a la papelera',
    );
    return '$_temp0';
  }

  @override
  String deletedTracksFromDisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones eliminadas del disco',
      one: '1 canción eliminada del disco',
    );
    return '$_temp0';
  }

  @override
  String get searchArtistHint => 'Buscar artista...';

  @override
  String get noArtistsMatchFilter => 'Ningún artista coincide con el filtro';

  @override
  String get noAlbumsMatchFilter => 'Ningún álbum coincide con el filtro';

  @override
  String get editArtistInfo => 'Editar información del artista';

  @override
  String get biography => 'Biografía';

  @override
  String get profilePicture => 'Foto de perfil';

  @override
  String get change => 'Cambiar';

  @override
  String get setCover => 'Establecer portada';

  @override
  String get setBackground => 'Establecer fondo';

  @override
  String get suggestedBandcampSquare =>
      'Fotos sugeridas de Bandcamp (Cuadradas primero)';

  @override
  String get suggestedBandcampRect =>
      'Fotos sugeridas de Bandcamp (Rectangulares primero)';

  @override
  String get suggestedPhotos => 'Fotos sugeridas';

  @override
  String artistImageUploaded(String artist) {
    return 'Imagen de artista subida con éxito para $artist';
  }

  @override
  String artistImageRemoved(String artist) {
    return 'Imagen de artista eliminada para $artist';
  }

  @override
  String get queueArtist => 'Añadir artista a la cola';

  @override
  String get uploadArtistImage => 'Subir imagen de artista';

  @override
  String get removeArtistImage => 'Eliminar imagen de artista';

  @override
  String get changeLinkedWebsite => 'Cambiar sitio web vinculado';

  @override
  String get linkArtistWebsite => 'Vincular sitio web del artista';

  @override
  String get refreshArtistInfo => 'Actualizar información del artista';

  @override
  String get select => 'Seleccionar';

  @override
  String get trashTracks => 'Mover canciones a la papelera';

  @override
  String linkArtistTitle(String artist) {
    return 'Vincular $artist';
  }

  @override
  String get linkArtistPrompt =>
      'Ingrese una URL/MBID de MusicBrainz o URL de Bandcamp para vincular con este artista:';

  @override
  String get urlOrMbidLabel => 'URL o MBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... o MBID o URL de Bandcamp';

  @override
  String get linkingArtistInfo =>
      'Viculando y obteniendo información del artista...';

  @override
  String errorLinkingArtist(String error) {
    return 'Error al vincular el artista: $error';
  }

  @override
  String get successfullyLinkedArtist => 'Artista vinculado con éxito';

  @override
  String get link => 'Vincular';

  @override
  String get refreshingArtistInfo => 'Actualizando información del artista...';

  @override
  String errorRefreshingArtist(String error) {
    return 'Error al actualizar la información del artista: $error';
  }

  @override
  String get successfullyRefreshedArtist =>
      'Información del artista actualizada con éxito';

  @override
  String get importCompleted => 'Importación completada con éxito';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · Descargando';
  }

  @override
  String get newestAdded => 'Más recientes';

  @override
  String get oldestAdded => 'Más antiguos';

  @override
  String get sortPlaylist => 'Ordenar playlist';

  @override
  String votes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Votos',
      one: 'Voto',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzReturnedMultipleGenres =>
      'MusicBrainz ha devuelto varios géneros. Selecciona un género principal para las etiquetas de la pista:';

  @override
  String get apply => 'Aplicar';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portadas',
      one: '1 portada',
    );
    return '$_temp0';
  }

  @override
  String get allTags => 'Todas las etiquetas';

  @override
  String get addTag => 'Añadir etiqueta';

  @override
  String get tagName => 'Nombre de la etiqueta';

  @override
  String get tagHint => 'p. ej. COMMENT';

  @override
  String get value => 'Valor';

  @override
  String get savedLocally => 'Guardado en el dispositivo';

  @override
  String get remoteLocation => 'Almacenado en servidor remoto';

  @override
  String get addToLibrary => 'Añadir a la biblioteca';

  @override
  String get addedToLibrary => 'Añadido a la biblioteca';

  @override
  String get queued => 'En cola';

  @override
  String get noDownloads => 'No hay descargas';

  @override
  String get currentDirectory => 'Directorio actual';

  @override
  String get crashReporting => 'Informe de errores';

  @override
  String get crashReportingSubtitle =>
      'Envíe informes de errores anónimos para ayudar a solucionarlos. No se registra ninguna identidad.';

  @override
  String get crashReportingDialogMessage =>
      'Ayúdenos a mejorar Ember Audio compartiendo informes de fallos anónimos. No se registran datos personales. Puede cambiar esto en Ajustes.';

  @override
  String get decline => 'Rechazar';

  @override
  String get accept => 'Aceptar';

  @override
  String get cropPositionProfilePicture => 'Posicionar foto de perfil';

  @override
  String get cropPositionImage => 'Posicionar imagen';

  @override
  String get cropPositionContainerBackground => 'Posicionar fondo';

  @override
  String get customTag => 'Etiqueta personalizada';

  @override
  String get removeTag => 'Eliminar etiqueta';

  @override
  String get playlistDescription => 'Descripción';

  @override
  String get statusRunning => 'En ejecución';

  @override
  String get statusQueued => 'En cola';

  @override
  String get statusFailed => 'Error';

  @override
  String get statusCompleted => 'Completado';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => 'Modo de color';

  @override
  String get layoutMode => 'Modo de diseño';

  @override
  String get layoutList => 'Diseño de lista';

  @override
  String get layoutTile => 'Diseño de mosaicos';

  @override
  String get density => 'Densidad';

  @override
  String get densitySpacious => 'Espacioso';

  @override
  String get densitySpaciousSubtitle =>
      'Bastante espacio entre elementos. Ideal para pantallas grandes.';

  @override
  String get densityNormal => 'Normal';

  @override
  String get densityNormalSubtitle =>
      'Entradas, iconos y texto con espacio suficiente. Ideal para pantallas medianas.';

  @override
  String get densityCompact => 'Compacto';

  @override
  String get densityCompactSubtitle =>
      'Muy poco espacio entre elementos. Las portadas no se mostrarán en listas. Ideal para pantallas pequeñas.';

  @override
  String get privacyAndDiagnostics => 'Privacidad y diagnóstico';

  @override
  String get welcomeBack => 'Bienvenido de nuevo.';

  @override
  String get splashWarmingUp =>
      'Por favor espere mientras la aplicación se inicia...';

  @override
  String get highQualityAudio => 'Audio de alta calidad';

  @override
  String get errorUnexpected => 'Error inesperado';

  @override
  String get errorDatabase => 'Error de base de datos';

  @override
  String get errorFile => 'Error de archivo';

  @override
  String get errorNetwork => 'Error de red';

  @override
  String get errorRemote => 'Error remoto';

  @override
  String get errorPlayback => 'Error de reproducción';

  @override
  String get errorValidation => 'Error de validación';

  @override
  String get errorNotFound => 'No encontrado';

  @override
  String get sort => 'Ordenar';

  @override
  String get privacyPolicyTitle => 'Política de privacidad y derechos de datos';

  @override
  String get privacyPolicySubtitle =>
      'Ver información sobre RGPD, CCPA y derechos de datos';

  @override
  String get privacyPolicyOfflineTitle => 'Su privacidad y diseño offline';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audio está diseñado como un reproductor de música sin conexión. Su biblioteca, recuentos de reproducción, listas y ajustes se almacenan localmente en su dispositivo en una base de datos SQLite encriptada.';

  @override
  String get privacyPolicyGdprTitle => 'Cumplimiento de RGPD y CCPA';

  @override
  String get privacyPolicyGdprBody =>
      '• Propiedad de datos: No vendemos, alquilamos ni monetizamos datos de usuarios.\n• Telemetría e informes de fallos: El envío de informes mediante Firebase Crashlytics es estrictamente opcional. Puede cambiar esta preferencia en Ajustes > Privacidad y diagnóstico.\n• Derecho de supresión: Borrar los datos locales de la aplicación elimina inmediatamente los archivos multimedia y datos almacenados de su dispositivo, mientras que \"Borrar caché de descargas\" en Ajustes elimina los registros de archivos descargados de la base de datos.';

  @override
  String get privacyPolicySafeHarborTitle =>
      'Protección de derechos de autor y términos remotos';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audio es una herramienta cliente de reproducción. Las funciones de conexión remota (SFTP, Subsonic, Plex) están diseñadas exclusivamente para transmitir y gestionar sus servidores domésticos privados (NAS) y bibliotecas adquiridas legalmente. Ember Audio no aloja, indexa ni distribuye contenido protegido por derechos de autor.';

  @override
  String get privacyPolicyThirdPartyTitle =>
      'Servicios de terceros y metadatos';

  @override
  String get privacyPolicyThirdPartyBody =>
      'Las consultas de metadatos de artistas y álbumes se procesan a través de API REST públicas autorizadas (MusicBrainz y Cover Art Archive). Las marcas registradas y los datos abiertos de MetaBrainz Foundation se acreditan bajo licencias CC0 / Creative Commons.';

  @override
  String get aboutAndLegalTitle => 'Acerca de Ember y marcas registradas';

  @override
  String get aboutAndLegalSubtitle =>
      'Créditos de datos, avisos de marcas y licencias de código abierto';

  @override
  String get aboutMetadataCreditsTitle => 'Metadatos de música y créditos';

  @override
  String get aboutMetadataCreditsBody =>
      'Metadatos de artistas, álbumes y canciones proporcionados por MusicBrainz / MetaBrainz Foundation bajo licencias Creative Commons CC0.';

  @override
  String get aboutTrademarkNoticesTitle => 'Avisos de marcas registradas';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlay es una marca comercial de Apple Inc., registrada en EE. UU. y otros países.\n• Android Auto es una marca comercial de Google LLC.\n• MusicBrainz y MetaBrainz son marcas registradas de MetaBrainz Foundation Inc.\n• FFmpeg es una marca comercial de Fabrice Bellard, creador del proyecto FFmpeg.';

  @override
  String get openSourceLicenses => 'Licencias de código abierto';

  @override
  String get remoteServerNotice =>
      'Aviso: Las conexiones remotas (SFTP, Subsonic, Plex) están destinadas exclusivamente a la transmisión desde sus servidores domésticos privados (NAS) y bibliotecas autorizadas.';

  @override
  String get importTracksPromptTitle => '¿Importar canciones a la biblioteca?';

  @override
  String get importTracksPromptBody =>
      '¿Desea importar todas las canciones encontradas de este servidor remoto a su biblioteca?';

  @override
  String get importTracksButton => 'Importar canciones';

  @override
  String get importTracksNotNow => 'Ahora no';

  @override
  String get importFoundTracks => 'Importar canciones encontradas';

  @override
  String tracksImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones importadas con éxito',
      one: '1 canción importada con éxito',
    );
    return '$_temp0';
  }

  @override
  String get remoteImports => 'Importaciones';

  @override
  String get noImports => 'Aún no hay importaciones';

  @override
  String get clearImportHistory => 'Borrar historial de importaciones';

  @override
  String importProgress(int processed, int total) {
    return '$processed de $total canciones importadas';
  }

  @override
  String get importingServer => 'Indexando servidor...';

  @override
  String importErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errores',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String get viewImportProgress => 'Ver progreso';

  @override
  String importStarted(String serverName) {
    return 'Importación iniciada para $serverName';
  }

  @override
  String get resumeImport => 'Reanudar importación';

  @override
  String get importCancelled => 'Importación cancelada';

  @override
  String get skippingExistingTracks => 'Omitiendo canciones ya importadas...';

  @override
  String get unsubscribePodcast => 'Cancelar suscripción al podcast';

  @override
  String confirmUnsubscribePodcast(String title) {
    return '¿Seguro que quieres cancelar la suscripción a \"$title\"?';
  }

  @override
  String get unsubscribe => 'Cancelar suscripción';

  @override
  String get deleteDownload => 'Eliminar descarga';

  @override
  String get markAsPlayed => 'Marcar como reproducido';

  @override
  String get unhide => 'Mostrar';

  @override
  String get unsubscribeRssFeed => 'Cancelar suscripción a feed RSS';

  @override
  String get sortEpisodes => 'Ordenar episodios';

  @override
  String get sortNewestFirst => 'Más recientes primero';

  @override
  String get sortOldestFirst => 'Más antiguos primero';

  @override
  String get noEpisodesInFeed =>
      'No se encontraron episodios en este feed RSS.';

  @override
  String get addRssPodcastFeed => 'Añadir feed de podcast RSS';

  @override
  String get enterRssFeedUrlDescription =>
      'Introduce una URL de feed RSS para suscribirte a un canal de podcasts:';

  @override
  String get feedUrl => 'URL del feed';

  @override
  String get orPickPopularFeed => 'O elige un feed popular:';

  @override
  String get subscribe => 'Suscribirse';

  @override
  String get playLatestEpisode => 'Reproducir último episodio';

  @override
  String get addRssFeed => 'Añadir feed RSS';

  @override
  String get noRssFeedsSubscribed => 'Sin feeds RSS suscritos';

  @override
  String get subscribeRssFeedsDescription =>
      'Suscríbete a feeds RSS de podcasts para reproducir episodios directamente en Ember Audio.';

  @override
  String get subscribedPodcasts => 'Podcasts suscritos';

  @override
  String subscribedPodcastsCount(int count) {
    return 'Podcasts suscritos ($count)';
  }

  @override
  String get refreshAllFeeds => 'Actualizar todos los feeds';

  @override
  String get podcast => 'Pódcast';

  @override
  String episodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodios',
      one: '1 episodio',
    );
    return '$_temp0';
  }

  @override
  String get episodes => 'Episodios';

  @override
  String get rssCheckNewEpisodes => 'Buscar nuevos episodios en segundo plano';

  @override
  String get rssCheckNewEpisodesDesc =>
      'Comprobar periódicamente los feeds suscritos en segundo plano para ver si hay nuevos episodios';

  @override
  String get rssCheckFrequency => 'Frecuencia de comprobación';

  @override
  String get rssCheckFrequencyDesc =>
      'Con qué frecuencia buscar nuevos episodios en segundo plano';

  @override
  String get rssInterval15Min => '15 min';

  @override
  String get rssInterval30Min => '30 min';

  @override
  String get rssInterval1Hour => '1 hora';

  @override
  String get rssInterval4Hours => '4 horas';

  @override
  String get rssInterval6Hours => '6 horas';

  @override
  String get rssInterval12Hours => '12 horas';

  @override
  String get rssIntervalOncePerDay => 'Una vez al día';

  @override
  String get rssShowNotification => 'Mostrar notificación de nuevos episodios';

  @override
  String get rssShowNotificationDesc =>
      'Notificar cuando se publique un nuevo episodio en un feed suscrito';

  @override
  String get rssAutoDownload => 'Descargar automáticamente nuevos episodios';

  @override
  String get rssAutoDownloadDesc =>
      'Descargar archivos de audio de nuevos episodios cuando se encuentren en feeds suscritos';

  @override
  String get deleteCompletedPodcastDownloads =>
      'Eliminar episodios de podcasts completados';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      'Elimina los archivos de audio del dispositivo una vez reproducidos; los episodios seguirán en el feed para streaming.';

  @override
  String get lyrics => 'Letra';

  @override
  String get lyricsSynced => 'Sincronizada';

  @override
  String get lyricsUnsynced => 'No sincronizada';

  @override
  String get noLyricsFound => 'No se encontró la letra';

  @override
  String get selectLrcFile => 'Seleccionar archivo .lrc';

  @override
  String get backToPlayer => 'Volver al reproductor';

  @override
  String get setLyricsManually => 'Establecer letra manualmente';

  @override
  String get setLyricsFile =>
      'Establecer archivo de letra (Sincronizada/No sincronizada *.lrc)';

  @override
  String get lyricsFileLoadedSuccess =>
      'Archivo de letra cargado correctamente';

  @override
  String failedToLoadLyrics(String error) {
    return 'Error al cargar la letra: $error';
  }

  @override
  String get assignLyricsToTrack => 'Asignar letra a la pista';

  @override
  String get searchTracksHint => 'Buscar pistas...';

  @override
  String lyricsAssignedToTrack(String title) {
    return 'Letra asignada a \"$title\"';
  }

  @override
  String failedToAssignLyrics(String error) {
    return 'Error al asignar la letra: $error';
  }

  @override
  String failedToLoadTracks(String error) {
    return 'Error al cargar las pistas: $error';
  }

  @override
  String get unexpectedErrorOccurred => 'Ocurrió un error inesperado';

  @override
  String get lyricsSavedSuccess => 'Letra guardada correctamente';

  @override
  String failedToSaveLyrics(String error) {
    return 'Error al guardar la letra: $error';
  }

  @override
  String editLyricsTitle(String title) {
    return 'Editar letra - $title';
  }

  @override
  String get addLyricLine => 'Añadir línea de letra';

  @override
  String get saveLyrics => 'Guardar letra';

  @override
  String get setCurrentScrubberTime =>
      'Establecer tiempo actual del reproductor';

  @override
  String get lyricLineTextHint => 'Texto de la línea de letra...';

  @override
  String get deleteLine => 'Eliminar línea';

  @override
  String get notAvailableOffline => 'No disponible sin conexión';

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas',
      one: '1 pista',
    );
    return '$_temp0';
  }

  @override
  String get selectTrackToAssignLyrics =>
      'Selecciona una pista para asignar esta letra';

  @override
  String get justNow => 'Justo ahora';

  @override
  String minutesAgo(int count) {
    return 'hace $count min';
  }

  @override
  String hoursAgo(int count) {
    return 'hace $count h';
  }

  @override
  String get yesterday => 'Ayer';

  @override
  String get offloadUnusedDownloads => 'Descargar archivos no escuchados';

  @override
  String get offloadUnusedDownloadsSubtitle =>
      'Descargar canciones y podcasts si no se han escuchado en un tiempo';

  @override
  String get libraryGrouping => 'Agrupación de la biblioteca';

  @override
  String get libraryGroupingSubtitle =>
      'Agrupar artistas en la biblioteca por artista de la pista o artista del álbum';

  @override
  String get libraryGroupArtist => 'Artista';

  @override
  String get libraryGroupAlbumArtist => 'Artista del álbum';

  @override
  String get offloadNever => 'Nunca';

  @override
  String get offload1Week => '1 semana';

  @override
  String get offload1Month => '1 mes';

  @override
  String get offload6Months => '6 meses';

  @override
  String get offload1Year => '1+ años';

  @override
  String get viewTrash => 'Ver papelera';

  @override
  String get viewTrashSubtitle =>
      'Ver y gestionar pistas marcadas para eliminar';

  @override
  String get restore => 'Restaurar';

  @override
  String get restoreTracks => 'Restaurar pistas';

  @override
  String restoredTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas',
      one: '1 pista',
    );
    return 'Se restauraron $_temp0';
  }

  @override
  String get deletePermanently => 'Eliminar permanentemente';

  @override
  String get trashEmpty => 'La papelera está vacía';

  @override
  String get trashEmptySubtitle =>
      'Las pistas marcadas para la papelera aparecerán aquí durante 7 días antes de eliminarse permanentemente';

  @override
  String trashDaysRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count días',
      one: 'Queda 1 día',
    );
    return '$_temp0';
  }

  @override
  String trashHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count horas',
      one: 'Queda 1 hora',
    );
    return '$_temp0';
  }

  @override
  String trashMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count minutos',
      one: 'Queda 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get trashDeletingSoon => 'Eliminando pronto';

  @override
  String get showcaseSkip => 'Omitir';

  @override
  String get showcaseNext => 'Siguiente';

  @override
  String get showcaseLibraryTabsDesc =>
      'Cambia entre vistas de Canciones, Álbumes, Artistas y Géneros.';

  @override
  String get showcaseFilterDesc =>
      'Filtra la biblioteca por título de álbum, artista o etiquetas.';

  @override
  String get showcaseLibraryMixtapeDesc =>
      'Inicia o únete a una sesión colaborativa de Mixtape para sincronizar la reproducción con amigos.';

  @override
  String get showcaseImportMediaDesc =>
      'Escanea carpetas del dispositivo o servidores remotos para añadir canciones.';

  @override
  String get showcaseSearchDesc =>
      'Busca canciones, álbumes y artistas en toda tu colección de música.';

  @override
  String get showcaseArtistHeaderDesc =>
      'Reproduce todas las canciones del artista, mezcla la discografía o edita los detalles.';

  @override
  String get showcaseArtistAlbumsFilterDesc =>
      'Filtra rápidamente la lista de álbumes del artista.';

  @override
  String get showcaseAlbumHeaderDesc =>
      'Reproduce todas las pistas del álbum, mezcla o edita las etiquetas de metadatos.';

  @override
  String get showcaseAlbumTracksFilterDesc =>
      'Filtra rápidamente las pistas dentro de este álbum.';

  @override
  String get showcaseTrashDesc =>
      'Selecciona canciones en la papelera para restaurarlas o eliminarlas definitivamente.';

  @override
  String get showcasePlaylistsAddDesc =>
      'Crea listas estándar o inteligentes según el estado de ánimo generadas por IA.';

  @override
  String get showcasePlaylistHeaderDesc =>
      'Reproduce, mezcla, renombra o exporta tu lista de reproducción.';

  @override
  String get showcasePlaylistFilterDesc =>
      'Busca y reordena pistas dentro de esta lista de reproducción.';

  @override
  String get showcaseNowPlayingScrubberDesc =>
      'Desplaza la posición de reproducción y consulta el progreso de la duración.';

  @override
  String get showcaseNowPlayingControlsDesc =>
      'Reproduce, pausa, salta canciones y activa los modos aleatorio o repetición.';

  @override
  String get showcaseNowPlayingQueueDesc =>
      'Abre la cola de reproducción para ver, reordenar y gestionar las próximas pistas.';

  @override
  String get showcaseNowPlayingLyricsDesc =>
      'Alterna la vista de letras sincronizadas de canciones o consulta las notas del episodio.';

  @override
  String get showcaseNowPlayingSleepTimerDesc =>
      'Programa un temporizador de apagado para pausar la reproducción tras un tiempo o al final de la pista.';

  @override
  String get showcaseLrcTrackPickerDesc =>
      'Busca una pista de la biblioteca para vincular este archivo de letras LRC.';

  @override
  String get showcaseLyricsSaveDesc =>
      'Guarda las marcas de tiempo LRC sincronizadas en las etiquetas de audio o archivo.';

  @override
  String get showcaseLyricsWaveformDesc =>
      'Navega por la forma de onda de audio para ajustar con precisión la marca de tiempo.';

  @override
  String get showcaseLyricsLinesDesc =>
      'Toca las líneas para sincronizar las letras con la reproducción en tiempo real.';

  @override
  String get showcaseRemoteAddServerDesc =>
      'Añade nuevos servidores de streaming remoto WebDAV, Subsonic o Plex.';

  @override
  String get showcaseRemoteServersDesc =>
      'Explora bibliotecas remotas, transmite audio o descarga pistas sin conexión.';

  @override
  String get showcaseRemoteServerTypeDesc =>
      'Selecciona el protocolo del servidor: SFTP para acceso directo por SSH, Subsonic o Plex.';

  @override
  String get showcaseRemoteBrowsePathDesc =>
      'Ruta del directorio remoto actual y nombre del servidor.';

  @override
  String get showcaseRemoteBrowseActionsDesc =>
      'Importa archivos de audio remotos a la biblioteca o consulta las descargas activas.';

  @override
  String get showcaseRemoteDownloadsDesc =>
      'Supervisa las descargas remotas activas, en cola, fallidas y completadas.';

  @override
  String get showcaseRemoteImportsDesc =>
      'Sigue el progreso de sincronización, extracción de metadatos e indexación remota.';

  @override
  String get showcaseRssFeedHeaderDesc =>
      'Consulta detalles del podcast, reproduce el último episodio o actualiza metadatos.';

  @override
  String get showcaseRssFeedSearchDesc =>
      'Busca entre los títulos de los episodios y ordena por fecha de lanzamiento.';

  @override
  String get showcaseAppearanceThemeDesc =>
      'Elige entre tema dinámico del sistema, modo claro o modo oscuro.';

  @override
  String get showcaseAppearanceLayoutDesc =>
      'Alterna entre la vista compacta de lista y la vista de mosaicos.';

  @override
  String get showcaseColorSchemeDesc =>
      'Elige una paleta de colores para todos los botones, controles y destacados en Ember Audio.';

  @override
  String get showcaseVisualizerStyleDesc =>
      'Selecciona estilos del visualizador de audio: barras, forma de onda, circular o barras de portada.';

  @override
  String get showcasePlaybackQualityDesc =>
      'Configura la calidad de transmisión predeterminada para reproducción remota.';

  @override
  String get showcasePlaybackBehaviorDesc =>
      'Activa la restauración de posición de reproducción y transiciones entre canciones.';

  @override
  String get showcaseDownloadsQualityDesc =>
      'Selecciona el formato y la calidad de audio para almacenamiento local.';

  @override
  String get showcaseDownloadsConcurrencyDesc =>
      'Limita las descargas paralelas para equilibrar ancho de banda y batería.';

  @override
  String get showcaseRssAutoCheckDesc =>
      'Comprueba automáticamente nuevos episodios de podcasts en segundo plano.';

  @override
  String get showcaseRssAutoDownloadDesc =>
      'Descarga automáticamente nuevos episodios en el almacenamiento local al publicarse.';

  @override
  String get showcaseOffloadDownloadsDesc =>
      'Elimina automáticamente descargas no escuchadas tras un tiempo para liberar espacio.';

  @override
  String get showcaseTrashBinDesc =>
      'Gestiona canciones eliminadas, restaura pistas o vacía la papelera permanentemente.';

  @override
  String get showcaseCrashReportingDesc =>
      'Activa o desactiva los informes de errores anónimos y diagnóstico.';

  @override
  String get showcaseMixtapeHostDesc =>
      'Organiza una sesión colaborativa para transmitir música y sincronizar la reproducción con amigos.';

  @override
  String get showcaseMixtapeJoinDesc =>
      'Únete a una sesión activa de Mixtape mediante un código PIN de 6 dígitos o un código QR para escuchar juntos en tiempo real.';

  @override
  String get showcaseEqualizerEnableDesc =>
      'Activa o desactiva la ecualización personalizada y el procesamiento de audio DSP.';

  @override
  String get showcaseEqualizerPresetsDesc =>
      'Elige entre perfiles de sonido ajustados como Bass Boost, Vocal o Rock, o guarda tu propio ajuste.';

  @override
  String get showcaseEqualizerBandsDesc =>
      'Ajusta con precisión los controles deslizantes de frecuencias para moldear el sonido a tu gusto.';

  @override
  String get showcaseScrobblingLastFmDesc =>
      'Conecta tu cuenta de Last.fm para registrar automáticamente lo que escuchas y sincronizar tu historial.';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      'Introduce tu token de usuario de ListenBrainz para enviar datos abiertos de escucha y descubrir estadísticas.';

  @override
  String get showcaseNowPlayingSpeedDesc =>
      'Ajusta la velocidad de reproducción de audio desde 0.5x hasta 2.0x.';

  @override
  String get showcaseAppearanceDensityDesc =>
      'Configura la densidad de información y el espaciado visual en listas y controles.';

  @override
  String get showcasePlaybackCrossfadeDesc =>
      'Activa transiciones suaves con fundido entre pistas consecutivas.';

  @override
  String get showcasePlaybackNormalizeDesc =>
      'Equilibra automáticamente el volumen para evitar cambios bruscos entre álbumes.';

  @override
  String get showcasePlaybackMoodPlaylistDesc =>
      'Actualiza automáticamente las listas inteligentes por estado de ánimo según evolucionan tus hábitos.';

  @override
  String get showcasePlaybackOfflineOnlyDesc =>
      'Limita la reproducción a las pistas descargadas en local cuando no haya conexión Wi-Fi.';

  @override
  String get showcasePlaybackEqualizerDesc =>
      'Abre el ecualizador gráfico para ajustar frecuencias, perfiles de sonido y refuerzo de graves.';

  @override
  String get showcaseDownloadsWifiOnlyDesc =>
      'Evita el consumo de datos móviles permitiendo descargas y actualizaciones solo por Wi-Fi.';

  @override
  String get showcaseDownloadsNotificationsDesc =>
      'Recibe notificaciones o actividades en vivo con el progreso de tus descargas.';

  @override
  String get showcaseDownloadsIncompatibleDesc =>
      'Oculta automáticamente los archivos no compatibles con el reproductor al explorar servidores.';

  @override
  String get showcaseDownloadsDeleteCompletedDesc =>
      'Elimina automáticamente los episodios de pódcast descargados una vez finalizados.';

  @override
  String get showcaseDownloadsClearCacheDesc =>
      'Limpia las descargas de audio y la caché para liberar espacio de almacenamiento.';

  @override
  String get showcaseRssFrequencyDesc =>
      'Elige la frecuencia con la que la app busca nuevos episodios en tus pódcasts.';

  @override
  String get showcaseRssNotificationDesc =>
      'Recibe notificaciones del sistema en cuanto haya nuevos episodios disponibles.';

  @override
  String get showcaseLibraryGroupingDesc =>
      'Selecciona si los artistas se agrupan principalmente por artista de la pista o del álbum.';

  @override
  String get showcaseRegenerateThumbnailsDesc =>
      'Regenera todas las miniaturas de portadas para mejorar el rendimiento de la biblioteca.';

  @override
  String get showcasePrivacyPolicyDesc =>
      'Consulta nuestra política de privacidad transparente y la protección de tus datos.';

  @override
  String get showcaseTermsOfUseDesc =>
      'Consulta el Contrato de licencia para el usuario final (EULA) estándar de Apple y los términos legales.';

  @override
  String get showcaseAboutLegalDesc =>
      'Consulta la versión de la app, licencias de código abierto y avisos legales.';

  @override
  String get showcaseExportDiagnosticsDesc =>
      'Genera y exporta informes de diagnóstico y estado del dispositivo para resolver incidencias.';

  @override
  String get showcaseResetToursDesc =>
      'Restablece todos los recorridos guiados para volver a ver las guías de funciones.';

  @override
  String get showcaseScrobblePrefsDesc =>
      'Gestiona las preferencias de scrobbling en pódcasts y restringe el envío a conexiones Wi-Fi.';

  @override
  String get showcaseScrobbleQueueDesc =>
      'Consulta los scrobbles pendientes en cola y sincronízalos de inmediato.';

  @override
  String get showcaseEqualizerToneDesc =>
      'Potencia los graves o realza los agudos con controles deslizantes dedicados.';

  @override
  String get showcaseMiniPlayerFavoriteDesc =>
      'Toca el icono del corazón para añadir o quitar rápidamente esta pista de tus favoritos.';

  @override
  String get showcaseAlbumFavoriteDesc =>
      'Toca el icono del corazón para añadir o quitar rápidamente este álbum de tus favoritos.';

  @override
  String get resetFeatureTours => 'Restablecer guías de funciones';

  @override
  String get resetFeatureToursSubtitle =>
      'Volver a activar las guías interactivas en todas las pantallas';

  @override
  String get featureToursResetSuccess =>
      'Guías de funciones restablecidas. Se mostrarán de nuevo en cada página.';

  @override
  String get pauseEpisode => 'Pausar episodio';

  @override
  String noEpisodesMatching(String query) {
    return 'No hay episodios que coincidan con \"$query\"';
  }

  @override
  String podcastEpisodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodios',
      one: '1 episodio',
    );
    return '$_temp0';
  }

  @override
  String get pullDownToRefreshFeed =>
      'Desliza hacia abajo para actualizar el feed';

  @override
  String get episodeDescription => 'Descripción del episodio';

  @override
  String get noDescriptionAvailable =>
      'No hay descripción disponible para este episodio.';

  @override
  String get enableNotifications => 'Activar notificaciones';

  @override
  String get disableNotifications => 'Desactivar notificaciones';

  @override
  String get enableAutoDownload => 'Activar descarga automática';

  @override
  String get disableAutoDownload => 'Desactivar descarga automática';

  @override
  String get viewDescription => 'Ver descripción';

  @override
  String get viewDownloaded => 'Ver descargados';

  @override
  String get viewAll => 'Ver todos';

  @override
  String get downloaded => 'Descargado';

  @override
  String get noDownloadedEpisodes => 'No hay episodios descargados';

  @override
  String get proUnlockedTitle =>
      '🔥 ¡Te damos la bienvenida a Ember Pro! Cloud Mixtapes desbloqueado.';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated =>
      'Todas las funciones premium ya están desbloqueadas. ¡Juega con tus amigos en la nube!';

  @override
  String get proPaywallHeadline =>
      'Organiza Cloud Mixtapes\ndesde cualquier lugar';

  @override
  String get proPaywallSubheadline =>
      'Escucha junto a tus amigos a través de distintas redes Wi-Fi y móviles sin configuración.';

  @override
  String get proFeatureCrossNetworkRelayTitle => 'Retransmisión entre redes';

  @override
  String get proFeatureCrossNetworkRelayDesc =>
      'Los invitados se unen al instante con un código de 6 letras desde cualquier red.';

  @override
  String get proFeatureSyncPlaybackTitle =>
      'Reproducción sincronizada sub-50 ms';

  @override
  String get proFeatureSyncPlaybackDesc =>
      'Impulsado por Cloudflare Durable Objects para colas y votaciones sin retardo.';

  @override
  String get proFeatureArtworkStreamingTitle =>
      'Transmisión de portadas en vivo';

  @override
  String get proFeatureArtworkStreamingDesc =>
      'Codifica y entrega automáticamente miniaturas de alta resolución a los invitados.';

  @override
  String get proFeatureUnlimitedFriendsTitle => 'Amigos ilimitados';

  @override
  String get proFeatureUnlimitedFriendsDesc =>
      'Solo el anfitrión necesita Pro: todos tus amigos se unen gratis.';

  @override
  String get proPlanAnnual => 'Anual';

  @override
  String get proPlanAnnualBadge => 'MEJOR VALOR • AHORRA 68%';

  @override
  String get proPlanMonthly => 'Mensual';

  @override
  String get proPlanMonthlyBadge => 'AHORRA 30%';

  @override
  String get proPlanWeekly => 'Semanal';

  @override
  String get proPlanWeeklySubtitle => 'Flexible, cancela en cualquier momento';

  @override
  String get proConnectingToStore =>
      'Conectando con la tienda... (Configura StoreKit IAP en App Store Connect)';

  @override
  String get proContinueButton => 'Continuar con Ember Pro';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get notNow => 'Ahora no';

  @override
  String get proSubscriptionDisclaimer =>
      'La suscripción se renueva automáticamente. Cancela en cualquier momento en los ajustes de Apple App Store o Google Play.';

  @override
  String get termsOfUseEula => 'Condiciones de uso (EULA)';

  @override
  String get cloudRelayServer => 'Servidor de retransmisión en la nube';

  @override
  String get cloudRelayServerNotice =>
      'El servidor oficial (api.emberaud.io) requiere suscripción a Ember Pro. Si clonaste el repositorio y desplegaste tu servidor en Cloudflare o un VPS, escribe aquí tu dominio para alojar gratis.';

  @override
  String get customServerDomain => 'Dominio de servidor personalizado';

  @override
  String get customServerDomainHint => 'ej. mixtape.tudominio.com';

  @override
  String get resetToDefault => 'Restablecer por defecto';

  @override
  String get mixtapeSessions => 'Sesiones Mixtape';

  @override
  String get collaborativeListening => 'Escucha colaborativa';

  @override
  String get collaborativeListeningSubtitle =>
      'Comparte música por la nube o Wi-Fi local sin necesidad de cuentas.';

  @override
  String get startMixtape => 'Iniciar una Mixtape';

  @override
  String get startMixtapeSubtitle =>
      'Aloja la reproducción y permite a tus amigos poner canciones y votar';

  @override
  String get hostDisplayName => 'Nombre del anfitrión';

  @override
  String get hostDisplayNameHint => 'ej. Alex';

  @override
  String get cloud => 'Nube';

  @override
  String get selfHostedBadge => 'AUTOHOSPEDADO';

  @override
  String get localWiFi => 'Wi-Fi local';

  @override
  String get startMixtapeButton => 'Iniciar Mixtape';

  @override
  String get joinMixtape => 'Unirse a una Mixtape';

  @override
  String get joinMixtapeSubtitle =>
      'Conéctate a una sesión cercana o introduce un PIN';

  @override
  String get findAndJoinSessions => 'Buscar y unirse a sesiones';

  @override
  String addedToMixtapeTrack(String title) {
    return 'Añadida a Mixtape: $title';
  }

  @override
  String get typeAboveToSearchHost =>
      'Escribe arriba para buscar en la biblioteca del anfitrión';

  @override
  String noTracksFoundMatching(String query) {
    return 'No se encontraron canciones que coincidan con \"$query\"';
  }

  @override
  String get changeYourNickname => 'Cambiar tu apodo';

  @override
  String get nickname => 'Apodo';

  @override
  String get enterYourNickname => 'Introduce tu apodo';

  @override
  String get mixtapeSession => 'Sesión Mixtape';

  @override
  String get notConnectedToMixtape => 'No conectado a una sesión Mixtape';

  @override
  String hostMixtapeTitle(String nickname) {
    return 'Mixtape de $nickname';
  }

  @override
  String get searchHostLibraryAndAdd =>
      'Buscar en biblioteca del anfitrión y añadir canciones';

  @override
  String get nowPlayingOnHost => 'REPRODUCIENDO EN EL ANFITRIÓN';

  @override
  String get noTrackPlaying => 'Sin pista en reproducción';

  @override
  String get waitingForHostMusic =>
      'Esperando a que el anfitrión ponga música...';

  @override
  String get yourIdentity => 'TU IDENTIDAD';

  @override
  String get nameLockedByHost => 'Nombre bloqueado por el anfitrión';

  @override
  String get locked => 'Bloqueado';

  @override
  String get rename => 'Renombrar';

  @override
  String get lockedByHost => 'Bloqueado por el anfitrión';

  @override
  String participantsHeaderCount(int count) {
    return 'PARTICIPANTES ($count)';
  }

  @override
  String get youBadge => 'Tú';

  @override
  String get hostBadge => 'Anfitrión';

  @override
  String get renameYourself => 'Cambiar tu apodo';

  @override
  String get leaveMixtape => 'Salir de Mixtape';

  @override
  String get manageGuest => 'Administrar invitado';

  @override
  String get guestNickname => 'Apodo del invitado';

  @override
  String get enterNewNickname => 'Introduce el nuevo apodo';

  @override
  String get lockName => 'Bloquear nombre';

  @override
  String get preventGuestRenaming => 'Evitar que el invitado cambie su nombre';

  @override
  String get mixtapeHost => 'Anfitrión de Mixtape';

  @override
  String get noActiveHostSession => 'No hay sesión de anfitrión activa';

  @override
  String get cloudHostingBadge => 'ALOJAMIENTO EN NUBE';

  @override
  String get hostingBadge => 'ALOJANDO';

  @override
  String get roomCodeHeader => 'CÓDIGO DE SALA';

  @override
  String get roomPinHeader => 'PIN DE SALA';

  @override
  String get copyCode => 'Copiar código';

  @override
  String get copyPin => 'Copiar PIN';

  @override
  String get roomCodeCopied => 'Código de sala copiado al portapapeles';

  @override
  String get roomPinCopied => 'PIN de sala copiado al portapapeles';

  @override
  String get scanToJoinCloud =>
      'Escanea o abre el enlace desde cualquier lugar para unirte';

  @override
  String get scanToJoinLocal =>
      'Escanea con Ember Audio para unirte a la sesión';

  @override
  String get directJoinLink => 'Enlace directo de unión';

  @override
  String get webCompanion => 'Compañero web';

  @override
  String get copyLink => 'Copiar enlace';

  @override
  String get joinLinkCopied => 'Enlace de unión copiado';

  @override
  String get sessionPermissions => 'PERMISOS DE LA SESIÓN';

  @override
  String get guestPlaybackControls =>
      'Controles de reproducción para invitados';

  @override
  String get allowGuestsToControlPlayback =>
      'Permitir a los invitados pausar, reproducir y pasar canciones';

  @override
  String get queueReordering => 'Reordenación de la cola';

  @override
  String get allowGuestsToReorderQueue =>
      'Permitir a los invitados cambiar el orden de reproducción';

  @override
  String get guestTrackSubmissions => 'Envío de canciones por invitados';

  @override
  String get allowGuestsToSubmitTracks =>
      'Permitir a los invitados buscar y añadir canciones';

  @override
  String get nameLocked => 'Nombre bloqueado';

  @override
  String get unlockGuestName => 'Desbloquear nombre del invitado';

  @override
  String get lockGuestName => 'Bloquear nombre del invitado';

  @override
  String get renameGuest => 'Renombrar invitado';

  @override
  String get removeParticipant => 'Eliminar participante';

  @override
  String get endMixtapeSession => 'Finalizar sesión Mixtape';

  @override
  String get invalidMixtapeQrCode => 'Código QR de Mixtape no válido';

  @override
  String get cloudCodeTab => 'Código en nube';

  @override
  String get nearbyWifiTab => 'Wi-Fi cercano';

  @override
  String get manualIpTab => 'IP manual';

  @override
  String get yourNicknameOptional => 'Tu apodo (Opcional)';

  @override
  String get nicknameNatoHint => 'Por defecto letra OTAN (ej. Alfa)';

  @override
  String get scanQrCodeToJoin => 'Escanear código QR para unirse';

  @override
  String get cloudRoomCodeHeader => 'CÓDIGO DE SALA EN NUBE';

  @override
  String get enterRoomCodePrompt =>
      'Introduce el código de 6 letras facilitado por el anfitrión.';

  @override
  String get sixLetterRoomCode => 'Código de sala de 6 letras';

  @override
  String get pleaseEnterValidRoomCode =>
      'Introduce un código de sala válido de 6 letras';

  @override
  String get joinCloudMixtape => 'Unirse a Cloud Mixtape';

  @override
  String get scanningLocalWifiForMixtapes =>
      'Buscando Mixtapes en la red Wi-Fi local...';

  @override
  String get foundSessionsHeader => 'SESIONES ENCONTRADAS';

  @override
  String get directWifiHeader => 'CONEXIÓN WI-FI DIRECTA';

  @override
  String get hostIpAddress => 'Dirección IP del anfitrión';

  @override
  String get hostIpHint => 'ej. 192.168.1.45';

  @override
  String get fourDigitRoomPin => 'PIN de sala de 4 dígitos';

  @override
  String get roomPinHint => 'ej. 7842';

  @override
  String get pleaseEnterHostIpAndPin =>
      'Introduce la IP y el PIN del anfitrión';

  @override
  String get connectToSession => 'Conectar a la sesión';

  @override
  String get mixtapeLive => 'Mixtape en vivo';

  @override
  String get mixtapeActive => 'Mixtape activa';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return 'Añadida por $nickname';
  }

  @override
  String get replay10s => 'Retroceder 10 s';

  @override
  String get forward10s => 'Avanzar 10 s';

  @override
  String get noTracksInLibrary => 'No hay canciones en la biblioteca';

  @override
  String get importSomeMusicFirst => 'Importa algo de música primero';

  @override
  String noTracksMatchingQuery(String query) {
    return 'No hay canciones que coincidan con \"$query\"';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return 'No se puede reproducir \"$title\" sin conexión a Internet.';
  }

  @override
  String get viewTracks => 'Ver canciones';

  @override
  String get inLibrary => 'En biblioteca';

  @override
  String get statusPlayed => 'Reproducido';

  @override
  String versionWithBuild(String version, String build) {
    return 'Versión $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return 'Versión $version';
  }

  @override
  String get madeWithLove => 'Hecho con ❤️ por humanos.';

  @override
  String get searchSongsArtistsAlbumsHint =>
      'Buscar canciones, artistas, álbumes...';

  @override
  String get join => 'Unirse';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return 'Conectado a tu servidor de retransmisión autoalojado en $host.';
  }

  @override
  String get mixtapeCloudGuestsInfo =>
      'Los invitados pueden unirse mediante datos móviles o cualquier red Wi-Fi usando un código de sala de 6 letras.';

  @override
  String get mixtapeLocalWifiGuestsInfo =>
      'Los invitados deben estar en la misma red Wi-Fi local.';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return 'Retransmisión: $host (Personalizado gratuito)';
  }

  @override
  String get mixtapeOfficialRelayStatus =>
      'Retransmisión: api.emberaud.io (Oficial)';

  @override
  String get sleepTimer => 'Temporizador de apagado';

  @override
  String get sleepTimerTurnOff => 'Desactivar temporizador';

  @override
  String get sleepTimerEndOfTrack => 'Fin de la pista actual';

  @override
  String get sleepTimerEndOfEpisode => 'Fin del episodio actual';

  @override
  String get sleepTimerFadeOut => 'Atenuación suave';

  @override
  String get sleepTimerFadeOutDesc =>
      'Reduce gradualmente el volumen en los últimos 30 segundos';

  @override
  String get sleepTimerCustom => 'Tiempo personalizado';

  @override
  String get sleepTimerAdd5Min => '+5 min';

  @override
  String get sleepTimerAdd15Min => '+15 min';

  @override
  String get sleepTimerCancelled => 'Temporizador de apagado desactivado';

  @override
  String sleepTimerSetFor(String time) {
    return 'Temporizador establecido en $time';
  }

  @override
  String sleepTimerActive(String time) {
    return 'Temporizador: $time';
  }

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get equalizer => 'Ecualizador';

  @override
  String get equalizerEnable => 'Activar ecualizador';

  @override
  String get equalizerDescription =>
      'Ajustar la respuesta de 10 bandas de frecuencia y controles de tono';

  @override
  String get equalizerPresets => 'Ajustes predefinidos';

  @override
  String get equalizerPreset => 'Ajuste predefinido';

  @override
  String get equalizerReset => 'Restablecer';

  @override
  String get equalizerSavePreset => 'Guardar ajuste predefinido';

  @override
  String get equalizerPresetName => 'Nombre del ajuste';

  @override
  String get equalizerDeletePreset => 'Eliminar ajuste predefinido';

  @override
  String get equalizerCustom => 'Personalizado';

  @override
  String get equalizerToneControls => 'Controles de tono';

  @override
  String get equalizerBassBoost => 'Refuerzo de graves';

  @override
  String get equalizerTrebleBoost => 'Agudos';

  @override
  String get equalizerPresetFlat => 'Plano';

  @override
  String get equalizerPresetAcoustic => 'Acústico';

  @override
  String get equalizerPresetBassBooster => 'Refuerzo de graves';

  @override
  String get equalizerPresetBassReducer => 'Reductor de graves';

  @override
  String get equalizerPresetClassical => 'Clásica';

  @override
  String get equalizerPresetElectronic => 'Electrónica';

  @override
  String get equalizerPresetHipHop => 'Hip-hop';

  @override
  String get equalizerPresetPop => 'Pop';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetVocalBoost => 'Refuerzo vocal';

  @override
  String equalizerPresetSaved(String name) {
    return 'Ajuste predefinido \"$name\" guardado';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return 'Ajuste predefinido \"$name\" eliminado';
  }

  @override
  String get favorites => 'Favoritos';

  @override
  String get favorite => 'Favorito';

  @override
  String get addToFavorites => 'Añadir a favoritos';

  @override
  String get removeFromFavorites => 'Eliminar de favoritos';

  @override
  String get addedToFavorites => 'Añadido a favoritos';

  @override
  String get removedFromFavorites => 'Eliminado de favoritos';

  @override
  String get favoritesDescription => 'Tus pistas favoritas';

  @override
  String get noFavoritesYet => 'Aún no hay favoritos';

  @override
  String get noFavoritesYetDesc =>
      'Toca el icono del corazón en cualquier canción para guardarla en tus favoritos';

  @override
  String get audioOutput => 'Salida de audio';

  @override
  String get wirelessAudio => 'Audio inalámbrico';

  @override
  String get standardAudioOutput => 'Salida integrada / con cable';

  @override
  String get speaker => 'Altavoz';

  @override
  String get headphones => 'Auriculares';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get castAudio => 'Cast / Audio inalámbrico';

  @override
  String connectedTo(String device) {
    return 'Conectado a $device';
  }

  @override
  String get airPlayOrBluetooth => 'AirPlay y Bluetooth';

  @override
  String get switchAudioDevice => 'Cambiar dispositivo de audio';

  @override
  String get activeRoute => 'Activo';

  @override
  String get offlineOnlyWhenNoWifi =>
      'Solo reproducir descargas sin Wi-Fi / Modo avión';

  @override
  String get offlineOnlyWhenNoWifiDesc =>
      'Evita la transmisión de archivos remotos en Modo avión o desconectado de Wi-Fi.';

  @override
  String get trackNotDownloadedForOfflinePlayback =>
      'Pista no descargada para reproducción sin conexión.';

  @override
  String get scrobbling => 'Scrobbling';

  @override
  String get enableLastFm => 'Activar Last.fm';

  @override
  String get enableListenBrainz => 'Activar ListenBrainz';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Cuenta de Last.fm';

  @override
  String get lastFmCredentialsNotice =>
      'Tus credenciales solo se comparten con Last.fm y nunca con nadie más.';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'Cuenta de ListenBrainz';

  @override
  String get listenBrainzCredentialsNotice =>
      'Tu token solo se comparte con ListenBrainz y nunca con nadie más.';

  @override
  String get logInToScrobble =>
      'Inicia sesión para registrar tu historial de reproducción';

  @override
  String get enterUserToken =>
      'Introduce el token de usuario de tu perfil de ListenBrainz';

  @override
  String authenticatedAs(String username) {
    return 'Conectado como $username';
  }

  @override
  String get notConnected => 'No conectado';

  @override
  String get connect => 'Conectar';

  @override
  String get userToken => 'Token de usuario';

  @override
  String get scrobblePodcasts => 'Hacer scrobble de podcasts';

  @override
  String get scrobblePodcastsDesc =>
      'Enviar historial de reproducción para episodios de podcast';

  @override
  String get scrobbleWifiOnly => 'Solo scrobble con Wi-Fi';

  @override
  String get scrobbleWifiOnlyDesc =>
      'Guardar scrobbles en red móvil y enviar al conectar a Wi-Fi';

  @override
  String get pendingScrobbles => 'Scrobbles pendientes';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString scrobbles pendientes',
      one: '1 scrobble pendiente',
      zero: 'No hay scrobbles pendientes',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc =>
      'Los scrobbles sin conexión se sincronizan automáticamente al reconectar';

  @override
  String get flushScrobblesNow => 'Sincronizar ahora';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString scrobbles sincronizados',
      one: '1 scrobble sincronizado',
      zero: 'No hay scrobbles pendientes',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => 'Exportar informe de diagnóstico';

  @override
  String get exportDiagnosticReportSubtitle =>
      'Generar y compartir un informe anónimo para solucionar problemas';

  @override
  String get termsOfUseSubtitle =>
      'EULA estándar de Apple (distribución en App Store; código fuente bajo AGPL-3.0)';

  @override
  String get viewOnline => 'Ver en línea';

  @override
  String get offload => 'Liberar descarga';

  @override
  String trackOffloaded(String title) {
    return 'Se liberó \"$title\"';
  }

  @override
  String offloadedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se liberaron $count pistas',
      one: 'Se liberó 1 pista',
    );
    return '$_temp0';
  }

  @override
  String offloadingTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Liberando $count pistas...',
      one: 'Liberando 1 pista...',
    );
    return '$_temp0';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count (quedan $duration)',
      one: 'Queda 1 (quedan $duration)',
    );
    return '$_temp0';
  }

  @override
  String get libraryGroupAlbum => 'Álbum';

  @override
  String get offlineOnlyDuration => 'Mantener activado durante';

  @override
  String get offlineOnlyDurationUntilTurnedOff => 'Hasta desactivarlo';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc =>
      'Permanece activo hasta que desactives esta opción.';

  @override
  String get offlineOnlyDuration30Min => '30 minutos';

  @override
  String get offlineOnlyDuration1Hour => '1 hora';

  @override
  String get offlineOnlyDuration2Hours => '2 horas';

  @override
  String get offlineOnlyDuration4Hours => '4 horas';

  @override
  String get offlineOnlyDuration8Hours => '8 horas';

  @override
  String get offlineOnlyDuration12Hours => '12 horas';

  @override
  String get offlineOnlyDuration24Hours => '24 horas';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return 'Se desactivará automáticamente a las $time.';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return 'Se desactivará automáticamente mañana a las $time.';
  }

  @override
  String get downloadAllTracks => 'Descargar todas las pistas';

  @override
  String get mixtapeQueueDialogTitle => 'Cola de Mixtape';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas siguientes',
      one: '1 pista siguiente',
    );
    return 'Actualmente tienes $_temp0 en tu cola. ¿Quieres iniciar una nueva cola o usar tu cola actual para esta sesión de Mixtape?';
  }

  @override
  String get startNewQueue => 'Nueva cola';

  @override
  String get useCurrentQueue => 'Usar cola actual';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return 'Ingresa el PIN de 4 dígitos que aparece en el dispositivo anfitrión para unirte a $sessionName.';
  }

  @override
  String get confirmExternalHostTitle => '¿Conectar al anfitrión?';

  @override
  String confirmExternalHostMessage(String host) {
    return 'Este código QR apunta a $host. Únete solo a sesiones de Mixtape organizadas por personas de confianza.';
  }

  @override
  String get hideFromMixtapeSearch => 'Ocultar de la búsqueda de Mixtape';

  @override
  String get unhideFromMixtapeSearch => 'Mostrar en la búsqueda de Mixtape';

  @override
  String get hiddenFromMixtapeSearch => 'Ocultado de la búsqueda de Mixtape';

  @override
  String get unhiddenFromMixtapeSearch => 'Visible en la búsqueda de Mixtape';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      'Mantén Ember abierto o reproduce una canción para que los invitados en Wi-Fi sigan conectados y puedan buscar.';

  @override
  String get keepScreenOn => 'Mantener pantalla encendida';

  @override
  String get keepScreenOnWhileHostingSubtitle =>
      'Evita que la pantalla se bloquee automáticamente durante esta sesión de Mixtape';

  @override
  String get keepScreenOnDefaultSubtitle =>
      'Mantiene la pantalla activa automáticamente al alojar un Mixtape';

  @override
  String get mixtapeSectionGuestSearch => 'Búsqueda de invitados y contenido';

  @override
  String get mixtapeSectionHostingDefaults =>
      'Valores predeterminados del anfitrión';

  @override
  String get mixtapeSectionDefaultPermissions =>
      'Permisos predeterminados de la sesión';

  @override
  String get mixtapeSectionSessionLimits => 'Límites de la sesión';

  @override
  String get mixtapeSectionNetworkRelay => 'Red y servidor relay';

  @override
  String get mixtapeHiddenItemsTitle => 'Ocultos de la búsqueda de Mixtape';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '$count ocultos';
  }

  @override
  String get mixtapeHiddenItemsNone => 'Ninguno';

  @override
  String get mixtapeHiddenItemsEmpty =>
      'No hay canciones, álbumes ni artistas ocultos de la búsqueda de Mixtape.';

  @override
  String get mixtapeUnhideAll => 'Mostrar todo';

  @override
  String get mixtapeUnhideAllConfirm =>
      '¿Volver a mostrar todas las canciones, álbumes y artistas ocultos en las búsquedas de Mixtape?';

  @override
  String get mixtapeHideExplicit => 'Ocultar canciones explícitas';

  @override
  String get mixtapeHideExplicitSubtitle =>
      'Excluir canciones explícitas de las búsquedas y solicitudes de invitados';

  @override
  String get mixtapeDefaultHostNickname => 'Apodo predeterminado del anfitrión';

  @override
  String get mixtapeDefaultHostingMode => 'Modo de alojamiento predeterminado';

  @override
  String get mixtapeQueueStartBehavior =>
      'Comportamiento de la cola al iniciar';

  @override
  String get mixtapeQueueBehaviorAsk => 'Preguntar cada vez';

  @override
  String get mixtapeQueueBehaviorStartNew => 'Iniciar siempre una cola nueva';

  @override
  String get mixtapeQueueBehaviorUseCurrent => 'Usar siempre la cola actual';

  @override
  String get guestTrackRemoval => 'Eliminación de canciones por invitados';

  @override
  String get allowGuestsToRemoveTracks =>
      'Permitir que los invitados eliminen cualquier canción de la cola';

  @override
  String get lockGuestNicknamesByDefault =>
      'Bloquear apodos de invitados por defecto';

  @override
  String get lockGuestNicknamesByDefaultSubtitle =>
      'Mantener bloqueados los apodos asignados hasta que el anfitrión los desbloquee';

  @override
  String get mixtapeMaxGuests => 'Máx. invitados';

  @override
  String get mixtapeMaxQueueLength => 'Longitud máx. de la cola';

  @override
  String get mixtapeLocalServerPort => 'Puerto del servidor Wi-Fi local';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535 (predeterminado 8080)';

  @override
  String get mixtapeInvalidPortRange =>
      'Introduce un puerto entre 1024 y 65535.';

  @override
  String get screenOrientation => 'Orientación de pantalla';

  @override
  String get orientationSystem => 'Automática';

  @override
  String get orientationSystemSubtitle => 'Seguir la rotación del dispositivo.';

  @override
  String get orientationPortrait => 'Vertical';

  @override
  String get orientationPortraitSubtitle =>
      'Bloquear la app en orientación vertical.';

  @override
  String get orientationLandscape => 'Horizontal';

  @override
  String get orientationLandscapeSubtitle =>
      'Bloquear la app en orientación horizontal.';

  @override
  String get showcaseAppearanceOrientationDesc =>
      'Elige si la app rota automáticamente o permanece bloqueada en modo vertical u horizontal.';

  @override
  String get sourceCodeAndLicenseTitle => 'Código fuente y licencia (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'Software libre bajo GNU AGPL-3.0 · Ver código fuente en GitHub';

  @override
  String get showcaseSourceCodeDesc =>
      'Consulta el repositorio público del código fuente de Ember Audio y su licencia GNU AGPL-3.0.';

  @override
  String get aboutLicenseTitle => 'Licencia y código fuente';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC.\nEmber Audio es software libre licenciado bajo GNU Affero General Public License v3.0 o posterior (AGPL-3.0-or-later), con excepciones de la Sección 7 para distribución en tiendas de aplicaciones y SDKs de plataforma. Puedes redistribuirlo y modificarlo bajo AGPL-3.0. Este programa se ofrece SIN GARANTÍA ALGUNA.';

  @override
  String get aboutMediaEngineCreditsBody =>
      'La reproducción de audio enlaza dinámicamente FFmpeg (GNU LGPL-3.0+) y libmpv (GNU LGPL-2.1+) mediante media_kit_libs_audio. Consulta Licencias de código abierto abajo para ver los avisos completos de AGPL-3.0, LGPL-3.0, LGPL-2.1 y de terceros.';

  @override
  String get sourceCodeGithub => 'Código fuente (GitHub)';

  @override
  String get licenseAgplLabel => 'Licencia (AGPL-3.0)';

  @override
  String get downloadStorageLimit => 'Límite de almacenamiento de descargas';

  @override
  String get downloadStorageLimitDesc =>
      'Espacio máximo para audio descargado. Siempre se mantienen libres al menos 500 MB en el dispositivo.';

  @override
  String get downloadStorageLimitUnlimited => 'Ilimitado';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb GB';
  }

  @override
  String downloadStorageUsage(String used) {
    return 'Usando $used';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return 'Usando $used de $limit';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      'Limita cuánto almacenamiento local pueden usar las pistas y pódcasts descargados. Siempre se mantienen al menos 500 MB libres en tu dispositivo.';

  @override
  String get collapsePlayer => 'Contraer reproductor';

  @override
  String get buffering => 'Cargando en búfer';

  @override
  String get playbackPosition => 'Posición de reproducción';

  @override
  String get clear => 'Borrar';

  @override
  String get done => 'Listo';

  @override
  String get edit => 'Editar';

  @override
  String get zoomIn => 'Acercar';

  @override
  String get zoomOut => 'Alejar';

  @override
  String get switchToVisualizer => 'Cambiar al visualizador';

  @override
  String get switchToArtwork => 'Cambiar a la carátula';

  @override
  String get shuffleOn => 'Aleatorio: Activado';

  @override
  String get shuffleOff => 'Aleatorio: Desactivado';

  @override
  String get repeatOff => 'Repetir: Desactivado';

  @override
  String get repeatAll => 'Repetir: Todo';

  @override
  String get repeatOne => 'Repetir: Una pista';

  @override
  String get playbackStatusPlaying => 'Reproduciendo';

  @override
  String get playbackStatusPaused => 'En pausa';

  @override
  String get serverName => 'Nombre del servidor';

  @override
  String fieldRequired(String field) {
    return '$field es obligatorio';
  }

  @override
  String get invalidPortRange => 'Introduce un puerto válido (1–65535)';

  @override
  String get invalidServerUrlScheme =>
      'La URL debe comenzar con http:// o https://';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get showFrontCover => 'Mostrar portada';

  @override
  String get showBackCover => 'Mostrar contraportada';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return 'Procesando $current de $total archivos ($percent%)';
  }

  @override
  String get importProcessingLibraryFiles =>
      'Procesando archivos de la biblioteca...';

  @override
  String get getStarted => 'Comenzar';

  @override
  String get proPlansLoadFailed =>
      'No se pudieron cargar los planes de suscripción desde la tienda. Inténtalo de nuevo.';

  @override
  String proRateWeekly(String price) {
    return 'semana a $price';
  }

  @override
  String proRateMonthly(String price) {
    return 'mes a $price';
  }

  @override
  String proRateAnnual(String price) {
    return 'año a $price';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return 'El pago se cargará a tu cuenta del App Store al confirmar la compra. La suscripción se renueva automáticamente cada $rate hasta que la canceles en cualquier momento en la configuración de tu cuenta del App Store al menos 24 horas antes del final del período actual. Puedes gestionar o cancelar tu suscripción en cualquier momento en la configuración de tu Apple ID. Al tocar Continuar, aceptas esta renovación automática, nuestros Términos de uso (EULA) y la Política de privacidad.';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return 'El pago se cargará a tu cuenta de Google Play al confirmar la compra. La suscripción se renueva automáticamente cada $rate hasta que la canceles en cualquier momento en Suscripciones de Google Play antes del final del período actual. El código fuente de Ember Audio tiene licencia GNU AGPL-3.0; tu suscripción desbloquea el servidor Cloud Mixtape alojado.';
  }

  @override
  String get loading => 'Cargando';

  @override
  String get rssPreferSkipRewindControls =>
      'Preferir controles de avanzar y retroceder 10 s';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      'Mostrar botones de avanzar y retroceder 10 segundos en lugar de anterior y siguiente en la pantalla de bloqueo y el centro multimedia';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      'Muestra controles de retroceso y avance de 10 segundos en lugar de anterior y siguiente en la pantalla de bloqueo y el centro multimedia al reproducir episodios de podcast.';
}

/// The translations for Spanish Castilian, as used in Mexico (`es_MX`).
class AppLocalizationsEsMx extends AppLocalizationsEs {
  AppLocalizationsEsMx() : super('es_MX');

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get tabMusic => 'Música';

  @override
  String get tabRssFeeds => 'Canales RSS';

  @override
  String get navSearch => 'Buscar';

  @override
  String get navPlaylists => 'Listas';

  @override
  String get navRemote => 'Remoto';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get nowPlaying => 'Reproduciendo';

  @override
  String get play => 'Reproducir';

  @override
  String get pause => 'Pausar';

  @override
  String get skipNext => 'Siguiente';

  @override
  String get skipPrevious => 'Anterior';

  @override
  String get shuffle => 'Aleatorio';

  @override
  String get repeat => 'Repetir';

  @override
  String get queue => 'Cola';

  @override
  String get emptyLibrary =>
      'Aún no hay pistas. Importa medios o descarga desde un servidor remoto.';

  @override
  String get importMedia => 'Importar medios';

  @override
  String get scanLibrary => 'Escanear biblioteca';

  @override
  String get unknownArtist => 'Artista desconocido';

  @override
  String get unknownAlbum => 'Álbum desconocido';

  @override
  String get unknownTitle => 'Título desconocido';

  @override
  String get artists => 'Artistas';

  @override
  String get albums => 'Álbumes';

  @override
  String get appearsOn => 'Aparece en';

  @override
  String get songs => 'Canciones';

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artistas',
      one: '1 artista',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count álbumes',
      one: '1 álbum',
    );
    return '$_temp0';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    return '$_temp0';
  }

  @override
  String get createPlaylist => 'Crear lista';

  @override
  String get generateMoodPlaylist => 'Generar lista según el estado de ánimo';

  @override
  String get importRemotePlaylist => 'Importar del servidor';

  @override
  String get selectServer => 'Seleccionar servidor';

  @override
  String get noRemotePlaylistsFound =>
      'No se encontraron listas en este servidor.';

  @override
  String get noRemoteServersConfigured =>
      'No hay servidores remotos configurados.';

  @override
  String get configureServerInRemote =>
      'Agrega un servidor en la pestaña Remoto para importar listas.';

  @override
  String get importPlaylist => 'Importar lista';

  @override
  String get importingPlaylist => 'Importando lista...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    return 'Lista \"$name\" importada ($_temp0)';
  }

  @override
  String get selectMood => 'Seleccionar estado de ánimo';

  @override
  String get regeneratePlaylist => 'Regenerar lista';

  @override
  String get renamePlaylist => 'Renombrar lista';

  @override
  String get deletePlaylist => 'Eliminar lista';

  @override
  String get playlistName => 'Nombre de la lista';

  @override
  String get addToPlaylist => 'Añadir a la lista';

  @override
  String get removeFromPlaylist => 'Eliminar de la playlist';

  @override
  String get emptyPlaylist => 'Esta lista está vacía.';

  @override
  String get remoteServers => 'Servidores remotos';

  @override
  String get addServer => 'Añadir servidor';

  @override
  String get serverType => 'Tipo de servidor';

  @override
  String get token => 'Token';

  @override
  String get editServer => 'Editar servidor';

  @override
  String get host => 'Host';

  @override
  String get port => 'Puerto';

  @override
  String get username => 'Nombre de usuario';

  @override
  String get password => 'Contraseña';

  @override
  String get remoteRoot => 'Raíz remota';

  @override
  String get testConnection => 'Probar conexión';

  @override
  String get connectionSuccess => 'Conectado con éxito';

  @override
  String get connectionFailed => 'Conexión fallida';

  @override
  String get browse => 'Navegar';

  @override
  String get download => 'Descargar';

  @override
  String get downloads => 'Descargas';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get retry => 'Reintentar';

  @override
  String get visualizer => 'Visualizador';

  @override
  String get visualizerBars => 'Barras';

  @override
  String get visualizerWaveform => 'Forma de onda';

  @override
  String get visualizerCircular => 'Circular';

  @override
  String get visualizerAlbumArtBars => 'Barras de portada de álbum';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get language => 'Idioma';

  @override
  String get appearance => 'Apariencia';

  @override
  String get colorScheme => 'Esquema de colores';

  @override
  String get playback => 'Reproducción';

  @override
  String get playbackSpeed => 'Velocidad de reproducción';

  @override
  String get streamingQuality => 'Calidad de transmisión';

  @override
  String get downloadQuality => 'Calidad de descarga';

  @override
  String get audioQualityLow => 'Baja (96 kbps)';

  @override
  String get audioQualityMedium => 'Media (160 kbps)';

  @override
  String get audioQualityHigh => 'Alta (320 kbps)';

  @override
  String get audioQualityLossless => 'Sin pérdida';

  @override
  String get errorGeneric => 'Algo salió mal';

  @override
  String get confirmDelete => '¿Está seguro de que desea eliminar esto?';

  @override
  String get noServers => 'No hay servidores configurados.';

  @override
  String get downloadQueued => 'Descarga en cola';

  @override
  String get downloadComplete => 'Descarga completa';

  @override
  String get downloadFailed => 'Error en la descarga';

  @override
  String get search => 'Buscar';

  @override
  String get tracks => 'Pistas';

  @override
  String get settings => 'Ajustes';

  @override
  String get resumePlayback => 'Reanudar reproducción';

  @override
  String get crossfade => 'Fundido cruzado';

  @override
  String get normalizeVolume => 'Normalizar volumen';

  @override
  String get normalizeVolumeSubtitle =>
      'Establecer el mismo nivel de volumen para todas las canciones';

  @override
  String get volumeLevel => 'Nivel de volumen';

  @override
  String get volumeLevelQuiet => 'Bajo (-19 LUFS)';

  @override
  String get volumeLevelQuietDesc =>
      'Rango dinámico máximo; ideal para entornos tranquilos';

  @override
  String get volumeLevelNormal => 'Normal (-14 LUFS)';

  @override
  String get volumeLevelNormalDesc =>
      'Estándar; rango dinámico y volumen equilibrados';

  @override
  String get volumeLevelLoud => 'Alto (-11 LUFS)';

  @override
  String get volumeLevelLoudDesc =>
      'Mayor volumen con limitador de picos; ideal para entornos ruidosos';

  @override
  String get autoRegenerateMoodPlaylists =>
      'Regenerar automáticamente listas por estado de ánimo';

  @override
  String get downloadOverWifiOnly => 'Descargar solo por Wi-Fi';

  @override
  String get downloadOverWifiOnlyDesc =>
      'Restringir las descargas en segundo plano y la búsqueda de actualizaciones solo a Wi-Fi';

  @override
  String get downloadNotifications => 'Notificaciones de descarga';

  @override
  String get downloadNotificationsDesc =>
      'Mostrar el progreso de descarga fuera de la aplicación';

  @override
  String get downloadNotificationStyle => 'Visualización del progreso';

  @override
  String get downloadNotificationStyleDesc =>
      'Elige cómo se muestra el progreso fuera de la aplicación';

  @override
  String get downloadNotificationStyleNotifications => 'Notificaciones';

  @override
  String get downloadNotificationStyleLiveActivities => 'Actividades en vivo';

  @override
  String get maxConcurrentDownloads => 'Límite de descargas simultáneas';

  @override
  String get hideIncompatibleFiles => 'Ocultar archivos incompatibles';

  @override
  String get hideIncompatibleFilesSubtitle =>
      'Filtra los archivos en el navegador remoto que la aplicación no puede reproducir';

  @override
  String get incompatibleFile => 'Archivo incompatible';

  @override
  String get libraryAndPerformance => 'Biblioteca y rendimiento';

  @override
  String get regenerateArtworkThumbnails => 'Regenerar miniaturas de portadas';

  @override
  String get regenerateThumbnailsSubtitle =>
      'Crea miniaturas optimizadas pequeñas (128x128), medianas (512x512) y grandes (2048x2048) para todas las pistas';

  @override
  String get regeneratingThumbnails =>
      'Regenerando miniaturas de portadas en segundo plano...';

  @override
  String regeneratedThumbnailsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Miniaturas regeneradas para $count canciones',
      one: 'Miniatura regenerada para 1 canción',
    );
    return '$_temp0';
  }

  @override
  String downloadingTab(int count) {
    return 'Descargando ($count)';
  }

  @override
  String queuedTab(int count) {
    return 'En cola ($count)';
  }

  @override
  String completedTab(int count) {
    return 'Completado ($count)';
  }

  @override
  String get clearDownloadCache => 'Borrar caché de descargas';

  @override
  String get clearDownloadCacheSubtitle =>
      'Elimina todos los registros de descargas completadas de la base de datos';

  @override
  String get downloadCacheCleared => 'Caché de descargas borrada';

  @override
  String queuedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones en cola',
      one: '1 canción en cola',
    );
    return '$_temp0';
  }

  @override
  String get deleteTracks => 'Eliminar canciones';

  @override
  String confirmDeleteTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '¿Está seguro de que desea eliminar permanentemente estas $count canciones del disco?',
      one:
          '¿Está seguro de que desea eliminar permanentemente esta canción del disco?',
    );
    return '$_temp0';
  }

  @override
  String get editTags => 'Editar etiquetas';

  @override
  String get musicBrainzInfo => 'Información de MusicBrainz';

  @override
  String get toggleFilter => 'Alternar filtro';

  @override
  String get searchSongHint => 'Buscar canción...';

  @override
  String get genres => 'Géneros';

  @override
  String get noTracksMatchFilter => 'Ninguna canción coincide con tu filtro';

  @override
  String discNumber(int number) {
    return 'Disco $number';
  }

  @override
  String get options => 'Opciones';

  @override
  String get trackInfo => 'Información de la canción';

  @override
  String get musicBrainzEnterArtistAlbum =>
      'Por favor ingresa un artista y álbum para autocompletar desde MusicBrainz.';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return 'No se encontró ningún lanzamiento en MusicBrainz para \"$artist - $album\".';
  }

  @override
  String get selectRelease => 'Seleccionar lanzamiento';

  @override
  String tracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    return '$_temp0';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return 'No se encontraron canciones en MusicBrainz para \"$artist - $album\".';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Metadatos autocompletados desde MusicBrainz ($count canciones coincidentes)',
      one:
          'Metadatos autocompletados desde MusicBrainz (1 canción coincidente)',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzConnectionError =>
      'No se puede conectar a MusicBrainz. Por favor verifica tu conexión a internet.';

  @override
  String musicBrainzFetchFailed(String error) {
    return 'Error al obtener datos de MusicBrainz: $error';
  }

  @override
  String get editTrackTags => 'Editar etiquetas de la canción';

  @override
  String editTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Editar etiquetas ($count canciones)',
      one: 'Editar etiquetas (1 canción)',
    );
    return '$_temp0';
  }

  @override
  String get autoFill => 'Autocompletar';

  @override
  String get title => 'Título';

  @override
  String get titleCannotBeEditedMulti =>
      'El título no se puede editar para varias canciones';

  @override
  String get artist => 'Artista';

  @override
  String get album => 'Álbum';

  @override
  String get trackNumberLabel => 'N.º de pista';

  @override
  String get notApplicableMultiSelect => 'N/A para selección múltiple';

  @override
  String get discNumberLabel => 'N.º de disco';

  @override
  String get genre => 'Género';

  @override
  String get explicitContent => 'Contenido explícito';

  @override
  String updatedTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Etiquetas actualizadas para $count canciones',
      one: 'Etiquetas actualizadas para 1 canción',
    );
    return '$_temp0';
  }

  @override
  String get addToQueue => 'Añadir a la cola';

  @override
  String get failedToRecognizeFileFormat =>
      'No se pudo reconocer el formato del archivo';

  @override
  String addedToQueue(String title) {
    return '\"$title\" añadida a la cola';
  }

  @override
  String get hide => 'Ocultar';

  @override
  String trackHidden(String title) {
    return '\"$title\" ocultada';
  }

  @override
  String get reorder => 'Reordenar';

  @override
  String get goToAlbum => 'Ir al álbum';

  @override
  String get goToArtist => 'Ir al artista';

  @override
  String get saveToLibrary => 'Guardar en la biblioteca';

  @override
  String get close => 'Cerrar';

  @override
  String countryLabel(String country) {
    return 'País: $country';
  }

  @override
  String get noMusicBrainzData => 'No se encontraron datos en MusicBrainz.';

  @override
  String get artistInfo => 'Información del artista';

  @override
  String get albumInfo => 'Información del álbum';

  @override
  String lengthLabel(String length) {
    return 'Duración: $length';
  }

  @override
  String releasedLabel(String date) {
    return 'Lanzamiento: $date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos añadidos a la cola de descarga',
      one: '1 archivo añadido a la cola de descarga',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => 'Desconectar';

  @override
  String get confirmDisconnectServer =>
      '¿Está seguro de que desea desconectarse de este servidor remoto?';

  @override
  String get filePickerTimeout =>
      'Se agotó el tiempo de espera del selector de archivos o no se pudo acceder a los archivos. Asegúrese de que los archivos estén guardados localmente en su dispositivo.';

  @override
  String get filePickerInaccessible =>
      'No se pudo acceder a los archivos seleccionados. Asegúrese de que los archivos estén guardados localmente en su dispositivo.';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped inaccesibles',
      one: '1 inaccesible',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importando $count archivos ($_temp0 omitidos)',
      one: 'Importando 1 archivo ($skipped inaccesible omitido)',
    );
    return '$_temp1';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importando $count archivos...',
      one: 'Importando 1 archivo...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return 'Error del selector de archivos: $error';
  }

  @override
  String get importingMusic => 'Importando música';

  @override
  String selectedCount(int count) {
    return '$count seleccionado(s)';
  }

  @override
  String get deselectAll => 'Deseleccionar todo';

  @override
  String get selectAll => 'Seleccionar todo';

  @override
  String get trash => 'Papelera';

  @override
  String get queueIsEmpty => 'La cola está vacía';

  @override
  String get playNext => 'Reproducir a continuación';

  @override
  String playingNextTrack(String title) {
    return 'Reproduciendo a continuación: $title';
  }

  @override
  String get uploadImage => 'Subir imagen';

  @override
  String get removeImage => 'Eliminar imagen';

  @override
  String get playlistImageUploaded => 'Imagen de lista subida';

  @override
  String failedToUploadImage(String error) {
    return 'Error al subir la imagen: $error';
  }

  @override
  String get playlistImageRemoved => 'Imagen de lista eliminada';

  @override
  String failedToRemoveImage(String error) {
    return 'Error al eliminar la imagen: $error';
  }

  @override
  String get coverImage => 'Imagen de portada';

  @override
  String get remove => 'Eliminar';

  @override
  String get containerBgImage => 'Imagen de fondo';

  @override
  String get reorderPlaylist => 'Reordenar lista';

  @override
  String get noTracksInPlaylist => 'No hay canciones en la lista';

  @override
  String addedTracksToPlaylist(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones añadidas a $name',
      one: '1 canción añadida a $name',
    );
    return '$_temp0';
  }

  @override
  String get noActiveDownloads => 'Sin descargas activas';

  @override
  String get noQueuedDownloads => 'Sin descargas en cola';

  @override
  String get waitingInQueue => 'Esperando en cola...';

  @override
  String get noCompletedDownloads => 'Sin descargas completadas';

  @override
  String get completedTapToPlay => 'Completado · Tocar para reproducir';

  @override
  String playingFile(String fileName) {
    return 'Reproduciendo $fileName';
  }

  @override
  String get songFileNotFound =>
      'Archivo de canción no encontrado en la biblioteca';

  @override
  String get importingMedia => 'Importando archivos...';

  @override
  String get importFiles => 'Importar archivos';

  @override
  String queuedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones en cola',
      one: '1 canción en cola',
    );
    return '$_temp0';
  }

  @override
  String trashedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones movidas a la papelera',
      one: '1 canción movida a la papelera',
    );
    return '$_temp0';
  }

  @override
  String deletedTracksFromDisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones eliminadas del disco',
      one: '1 canción eliminada del disco',
    );
    return '$_temp0';
  }

  @override
  String get searchArtistHint => 'Buscar artista...';

  @override
  String get noArtistsMatchFilter => 'Ningún artista coincide con el filtro';

  @override
  String get noAlbumsMatchFilter => 'Ningún álbum coincide con el filtro';

  @override
  String get editArtistInfo => 'Editar información del artista';

  @override
  String get biography => 'Biografía';

  @override
  String get profilePicture => 'Foto de perfil';

  @override
  String get change => 'Cambiar';

  @override
  String get setCover => 'Establecer portada';

  @override
  String get setBackground => 'Establecer fondo';

  @override
  String get suggestedBandcampSquare =>
      'Fotos sugeridas de Bandcamp (Cuadradas primero)';

  @override
  String get suggestedBandcampRect =>
      'Fotos sugeridas de Bandcamp (Rectangulares primero)';

  @override
  String get suggestedPhotos => 'Fotos sugeridas';

  @override
  String artistImageUploaded(String artist) {
    return 'Imagen de artista subida con éxito para $artist';
  }

  @override
  String artistImageRemoved(String artist) {
    return 'Imagen de artista eliminada para $artist';
  }

  @override
  String get queueArtist => 'Añadir artista a la cola';

  @override
  String get uploadArtistImage => 'Subir imagen de artista';

  @override
  String get removeArtistImage => 'Eliminar imagen de artista';

  @override
  String get changeLinkedWebsite => 'Cambiar sitio web vinculado';

  @override
  String get linkArtistWebsite => 'Vincular sitio web del artista';

  @override
  String get refreshArtistInfo => 'Actualizar información del artista';

  @override
  String get select => 'Seleccionar';

  @override
  String get trashTracks => 'Mover canciones a la papelera';

  @override
  String linkArtistTitle(String artist) {
    return 'Vincular $artist';
  }

  @override
  String get linkArtistPrompt =>
      'Ingrese una URL/MBID de MusicBrainz o URL de Bandcamp para vincular con este artista:';

  @override
  String get urlOrMbidLabel => 'URL o MBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... o MBID o URL de Bandcamp';

  @override
  String get linkingArtistInfo =>
      'Viculando y obteniendo información del artista...';

  @override
  String errorLinkingArtist(String error) {
    return 'Error al vincular el artista: $error';
  }

  @override
  String get successfullyLinkedArtist => 'Artista vinculado con éxito';

  @override
  String get link => 'Vincular';

  @override
  String get refreshingArtistInfo => 'Actualizando información del artista...';

  @override
  String errorRefreshingArtist(String error) {
    return 'Error al actualizar la información del artista: $error';
  }

  @override
  String get successfullyRefreshedArtist =>
      'Información del artista actualizada con éxito';

  @override
  String get importCompleted => 'Importación completada con éxito';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · Descargando';
  }

  @override
  String get newestAdded => 'Más recientes';

  @override
  String get oldestAdded => 'Más antiguos';

  @override
  String get sortPlaylist => 'Ordenar playlist';

  @override
  String votes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Votos',
      one: 'Voto',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzReturnedMultipleGenres =>
      'MusicBrainz ha devuelto varios géneros. Selecciona un género principal para las etiquetas de la pista:';

  @override
  String get apply => 'Aplicar';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portadas',
      one: '1 portada',
    );
    return '$_temp0';
  }

  @override
  String get allTags => 'Todas las etiquetas';

  @override
  String get addTag => 'Añadir etiqueta';

  @override
  String get tagName => 'Nombre de la etiqueta';

  @override
  String get tagHint => 'p. ej. COMMENT';

  @override
  String get value => 'Valor';

  @override
  String get savedLocally => 'Guardado en el dispositivo';

  @override
  String get remoteLocation => 'Almacenado en servidor remoto';

  @override
  String get addToLibrary => 'Añadir a la biblioteca';

  @override
  String get addedToLibrary => 'Añadido a la biblioteca';

  @override
  String get queued => 'En cola';

  @override
  String get noDownloads => 'No hay descargas';

  @override
  String get currentDirectory => 'Directorio actual';

  @override
  String get crashReporting => 'Informe de errores';

  @override
  String get crashReportingSubtitle =>
      'Envíe informes de errores anónimos para ayudar a solucionarlos. No se registra ninguna identidad.';

  @override
  String get crashReportingDialogMessage =>
      'Ayúdenos a mejorar Ember Audio compartiendo informes de fallos anónimos. No se registran datos personales. Puede cambiar esto en Ajustes.';

  @override
  String get decline => 'Rechazar';

  @override
  String get accept => 'Aceptar';

  @override
  String get cropPositionProfilePicture => 'Posicionar foto de perfil';

  @override
  String get cropPositionImage => 'Posicionar imagen';

  @override
  String get cropPositionContainerBackground => 'Posicionar fondo';

  @override
  String get customTag => 'Etiqueta personalizada';

  @override
  String get removeTag => 'Eliminar etiqueta';

  @override
  String get playlistDescription => 'Descripción';

  @override
  String get statusRunning => 'En ejecución';

  @override
  String get statusQueued => 'En cola';

  @override
  String get statusFailed => 'Error';

  @override
  String get statusCompleted => 'Completado';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => 'Modo de color';

  @override
  String get layoutMode => 'Modo de diseño';

  @override
  String get layoutList => 'Diseño de lista';

  @override
  String get layoutTile => 'Diseño de mosaicos';

  @override
  String get density => 'Densidad';

  @override
  String get densitySpacious => 'Espacioso';

  @override
  String get densitySpaciousSubtitle =>
      'Bastante espacio entre elementos. Ideal para pantallas grandes.';

  @override
  String get densityNormal => 'Normal';

  @override
  String get densityNormalSubtitle =>
      'Entradas, iconos y texto con espacio suficiente. Ideal para pantallas medianas.';

  @override
  String get densityCompact => 'Compacto';

  @override
  String get densityCompactSubtitle =>
      'Muy poco espacio entre elementos. Las portadas no se mostrarán en listas. Ideal para pantallas pequeñas.';

  @override
  String get privacyAndDiagnostics => 'Privacidad y diagnóstico';

  @override
  String get welcomeBack => 'Bienvenido de nuevo.';

  @override
  String get splashWarmingUp =>
      'Por favor espere mientras la aplicación se inicia...';

  @override
  String get highQualityAudio => 'Audio de alta calidad';

  @override
  String get errorUnexpected => 'Error inesperado';

  @override
  String get errorDatabase => 'Error de base de datos';

  @override
  String get errorFile => 'Error de archivo';

  @override
  String get errorNetwork => 'Error de red';

  @override
  String get errorRemote => 'Error remoto';

  @override
  String get errorPlayback => 'Error de reproducción';

  @override
  String get errorValidation => 'Error de validación';

  @override
  String get errorNotFound => 'No encontrado';

  @override
  String get sort => 'Ordenar';

  @override
  String get privacyPolicyTitle => 'Política de privacidad y derechos de datos';

  @override
  String get privacyPolicySubtitle =>
      'Ver información sobre RGPD, CCPA y derechos de datos';

  @override
  String get privacyPolicyOfflineTitle => 'Su privacidad y diseño offline';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audio está diseñado como un reproductor de música sin conexión. Su biblioteca, recuentos de reproducción, listas y ajustes se almacenan localmente en su dispositivo en una base de datos SQLite encriptada.';

  @override
  String get privacyPolicyGdprTitle => 'Cumplimiento de RGPD y CCPA';

  @override
  String get privacyPolicyGdprBody =>
      '• Propiedad de datos: No vendemos, alquilamos ni monetizamos datos de usuarios.\n• Telemetría e informes de fallos: El envío de informes mediante Firebase Crashlytics es estrictamente opcional. Puede cambiar esta preferencia en Ajustes > Privacidad y diagnóstico.\n• Derecho de supresión: Borrar los datos locales de la aplicación elimina inmediatamente los archivos multimedia y datos almacenados de su dispositivo, mientras que \"Borrar caché de descargas\" en Ajustes elimina los registros de archivos descargados de la base de datos.';

  @override
  String get privacyPolicySafeHarborTitle =>
      'Protección de derechos de autor y términos remotos';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audio es una herramienta cliente de reproducción. Las funciones de conexión remota (SFTP, Subsonic, Plex) están diseñadas exclusivamente para transmitir y gestionar sus servidores domésticos privados (NAS) y bibliotecas adquiridas legalmente. Ember Audio no aloja, indexa ni distribuye contenido protegido por derechos de autor.';

  @override
  String get privacyPolicyThirdPartyTitle =>
      'Servicios de terceros y metadatos';

  @override
  String get privacyPolicyThirdPartyBody =>
      'Las consultas de metadatos de artistas y álbumes se procesan a través de API REST públicas autorizadas (MusicBrainz y Cover Art Archive). Las marcas registradas y los datos abiertos de MetaBrainz Foundation se acreditan bajo licencias CC0 / Creative Commons.';

  @override
  String get aboutAndLegalTitle => 'Acerca de Ember y marcas registradas';

  @override
  String get aboutAndLegalSubtitle =>
      'Créditos de datos, avisos de marcas y licencias de código abierto';

  @override
  String get aboutMetadataCreditsTitle => 'Metadatos de música y créditos';

  @override
  String get aboutMetadataCreditsBody =>
      'Metadatos de artistas, álbumes y canciones proporcionados por MusicBrainz / MetaBrainz Foundation bajo licencias Creative Commons CC0.';

  @override
  String get aboutTrademarkNoticesTitle => 'Avisos de marcas registradas';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlay es una marca comercial de Apple Inc., registrada en EE. UU. y otros países.\n• Android Auto es una marca comercial de Google LLC.\n• MusicBrainz y MetaBrainz son marcas registradas de MetaBrainz Foundation Inc.\n• FFmpeg es una marca comercial de Fabrice Bellard, creador del proyecto FFmpeg.';

  @override
  String get openSourceLicenses => 'Licencias de código abierto';

  @override
  String get remoteServerNotice =>
      'Aviso: Las conexiones remotas (SFTP, Subsonic, Plex) están destinadas exclusivamente a la transmisión desde sus servidores domésticos privados (NAS) y bibliotecas autorizadas.';

  @override
  String get importTracksPromptTitle => '¿Importar canciones a la biblioteca?';

  @override
  String get importTracksPromptBody =>
      '¿Desea importar todas las canciones encontradas de este servidor remoto a su biblioteca?';

  @override
  String get importTracksButton => 'Importar canciones';

  @override
  String get importTracksNotNow => 'Ahora no';

  @override
  String get importFoundTracks => 'Importar canciones encontradas';

  @override
  String tracksImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones importadas con éxito',
      one: '1 canción importada con éxito',
    );
    return '$_temp0';
  }

  @override
  String get remoteImports => 'Importaciones';

  @override
  String get noImports => 'Aún no hay importaciones';

  @override
  String get clearImportHistory => 'Borrar historial de importaciones';

  @override
  String importProgress(int processed, int total) {
    return '$processed de $total canciones importadas';
  }

  @override
  String get importingServer => 'Indexando servidor...';

  @override
  String importErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errores',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String get viewImportProgress => 'Ver progreso';

  @override
  String importStarted(String serverName) {
    return 'Importación iniciada para $serverName';
  }

  @override
  String get resumeImport => 'Reanudar importación';

  @override
  String get importCancelled => 'Importación cancelada';

  @override
  String get skippingExistingTracks => 'Omitiendo canciones ya importadas...';

  @override
  String get unsubscribePodcast => 'Cancelar suscripción al podcast';

  @override
  String confirmUnsubscribePodcast(String title) {
    return '¿Seguro que quieres cancelar la suscripción a \"$title\"?';
  }

  @override
  String get unsubscribe => 'Cancelar suscripción';

  @override
  String get deleteDownload => 'Eliminar descarga';

  @override
  String get markAsPlayed => 'Marcar como reproducido';

  @override
  String get unhide => 'Mostrar';

  @override
  String get unsubscribeRssFeed => 'Cancelar suscripción a feed RSS';

  @override
  String get sortEpisodes => 'Ordenar episodios';

  @override
  String get sortNewestFirst => 'Más recientes primero';

  @override
  String get sortOldestFirst => 'Más antiguos primero';

  @override
  String get noEpisodesInFeed =>
      'No se encontraron episodios en este feed RSS.';

  @override
  String get addRssPodcastFeed => 'Añadir feed de podcast RSS';

  @override
  String get enterRssFeedUrlDescription =>
      'Introduce una URL de feed RSS para suscribirte a un canal de podcasts:';

  @override
  String get feedUrl => 'URL del feed';

  @override
  String get orPickPopularFeed => 'O elige un feed popular:';

  @override
  String get subscribe => 'Suscribirse';

  @override
  String get playLatestEpisode => 'Reproducir último episodio';

  @override
  String get addRssFeed => 'Añadir feed RSS';

  @override
  String get noRssFeedsSubscribed => 'Sin feeds RSS suscritos';

  @override
  String get subscribeRssFeedsDescription =>
      'Suscríbete a feeds RSS de podcasts para reproducir episodios directamente en Ember Audio.';

  @override
  String get subscribedPodcasts => 'Podcasts suscritos';

  @override
  String subscribedPodcastsCount(int count) {
    return 'Podcasts suscritos ($count)';
  }

  @override
  String get refreshAllFeeds => 'Actualizar todos los feeds';

  @override
  String get podcast => 'Pódcast';

  @override
  String episodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodios',
      one: '1 episodio',
    );
    return '$_temp0';
  }

  @override
  String get episodes => 'Episodios';

  @override
  String get rssCheckNewEpisodes => 'Buscar nuevos episodios en segundo plano';

  @override
  String get rssCheckNewEpisodesDesc =>
      'Comprobar periódicamente los feeds suscritos en segundo plano para ver si hay nuevos episodios';

  @override
  String get rssCheckFrequency => 'Frecuencia de comprobación';

  @override
  String get rssCheckFrequencyDesc =>
      'Con qué frecuencia buscar nuevos episodios en segundo plano';

  @override
  String get rssInterval15Min => '15 min';

  @override
  String get rssInterval30Min => '30 min';

  @override
  String get rssInterval1Hour => '1 hora';

  @override
  String get rssInterval4Hours => '4 horas';

  @override
  String get rssInterval6Hours => '6 horas';

  @override
  String get rssInterval12Hours => '12 horas';

  @override
  String get rssIntervalOncePerDay => 'Una vez al día';

  @override
  String get rssShowNotification => 'Mostrar notificación de nuevos episodios';

  @override
  String get rssShowNotificationDesc =>
      'Notificar cuando se publique un nuevo episodio en un feed suscrito';

  @override
  String get rssAutoDownload => 'Descargar automáticamente nuevos episodios';

  @override
  String get rssAutoDownloadDesc =>
      'Descargar archivos de audio de nuevos episodios cuando se encuentren en feeds suscritos';

  @override
  String get deleteCompletedPodcastDownloads =>
      'Eliminar episodios de podcasts completados';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      'Elimina los archivos de audio del dispositivo una vez reproducidos; los episodios seguirán en el feed para streaming.';

  @override
  String get lyrics => 'Letra';

  @override
  String get lyricsSynced => 'Sincronizada';

  @override
  String get lyricsUnsynced => 'No sincronizada';

  @override
  String get noLyricsFound => 'No se encontró la letra';

  @override
  String get selectLrcFile => 'Seleccionar archivo .lrc';

  @override
  String get backToPlayer => 'Volver al reproductor';

  @override
  String get setLyricsManually => 'Establecer letra manualmente';

  @override
  String get setLyricsFile =>
      'Establecer archivo de letra (Sincronizada/No sincronizada *.lrc)';

  @override
  String get lyricsFileLoadedSuccess =>
      'Archivo de letra cargado correctamente';

  @override
  String failedToLoadLyrics(String error) {
    return 'Error al cargar la letra: $error';
  }

  @override
  String get assignLyricsToTrack => 'Asignar letra a la pista';

  @override
  String get searchTracksHint => 'Buscar pistas...';

  @override
  String lyricsAssignedToTrack(String title) {
    return 'Letra asignada a \"$title\"';
  }

  @override
  String failedToAssignLyrics(String error) {
    return 'Error al asignar la letra: $error';
  }

  @override
  String failedToLoadTracks(String error) {
    return 'Error al cargar las pistas: $error';
  }

  @override
  String get unexpectedErrorOccurred => 'Ocurrió un error inesperado';

  @override
  String get lyricsSavedSuccess => 'Letra guardada correctamente';

  @override
  String failedToSaveLyrics(String error) {
    return 'Error al guardar la letra: $error';
  }

  @override
  String editLyricsTitle(String title) {
    return 'Editar letra - $title';
  }

  @override
  String get addLyricLine => 'Añadir línea de letra';

  @override
  String get saveLyrics => 'Guardar letra';

  @override
  String get setCurrentScrubberTime =>
      'Establecer tiempo actual del reproductor';

  @override
  String get lyricLineTextHint => 'Texto de la línea de letra...';

  @override
  String get deleteLine => 'Eliminar línea';

  @override
  String get notAvailableOffline => 'No disponible sin conexión';

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas',
      one: '1 pista',
    );
    return '$_temp0';
  }

  @override
  String get selectTrackToAssignLyrics =>
      'Selecciona una pista para asignar esta letra';

  @override
  String get justNow => 'Justo ahora';

  @override
  String minutesAgo(int count) {
    return 'hace $count min';
  }

  @override
  String hoursAgo(int count) {
    return 'hace $count h';
  }

  @override
  String get yesterday => 'Ayer';

  @override
  String get offloadUnusedDownloads => 'Descargar archivos no escuchados';

  @override
  String get offloadUnusedDownloadsSubtitle =>
      'Descargar canciones y podcasts si no se han escuchado en un tiempo';

  @override
  String get libraryGrouping => 'Agrupación de la biblioteca';

  @override
  String get libraryGroupingSubtitle =>
      'Agrupar artistas en la biblioteca por artista de la pista o artista del álbum';

  @override
  String get libraryGroupArtist => 'Artista';

  @override
  String get libraryGroupAlbumArtist => 'Artista del álbum';

  @override
  String get offloadNever => 'Nunca';

  @override
  String get offload1Week => '1 semana';

  @override
  String get offload1Month => '1 mes';

  @override
  String get offload6Months => '6 meses';

  @override
  String get offload1Year => '1+ años';

  @override
  String get viewTrash => 'Ver papelera';

  @override
  String get viewTrashSubtitle =>
      'Ver y gestionar pistas marcadas para eliminar';

  @override
  String get restore => 'Restaurar';

  @override
  String get restoreTracks => 'Restaurar pistas';

  @override
  String restoredTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas',
      one: '1 pista',
    );
    return 'Se restauraron $_temp0';
  }

  @override
  String get deletePermanently => 'Eliminar permanentemente';

  @override
  String get trashEmpty => 'La papelera está vacía';

  @override
  String get trashEmptySubtitle =>
      'Las pistas marcadas para la papelera aparecerán aquí durante 7 días antes de eliminarse permanentemente';

  @override
  String trashDaysRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count días',
      one: 'Queda 1 día',
    );
    return '$_temp0';
  }

  @override
  String trashHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count horas',
      one: 'Queda 1 hora',
    );
    return '$_temp0';
  }

  @override
  String trashMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count minutos',
      one: 'Queda 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get trashDeletingSoon => 'Eliminando pronto';

  @override
  String get showcaseSkip => 'Omitir';

  @override
  String get showcaseNext => 'Siguiente';

  @override
  String get showcaseLibraryTabsDesc =>
      'Cambia entre vistas de Canciones, Álbumes, Artistas y Géneros.';

  @override
  String get showcaseFilterDesc =>
      'Filtra la biblioteca por título de álbum, artista o etiquetas.';

  @override
  String get showcaseLibraryMixtapeDesc =>
      'Inicia o únete a una sesión colaborativa de Mixtape para sincronizar la reproducción con amigos.';

  @override
  String get showcaseImportMediaDesc =>
      'Escanea carpetas del dispositivo o servidores remotos para añadir canciones.';

  @override
  String get showcaseSearchDesc =>
      'Busca canciones, álbumes y artistas en toda tu colección de música.';

  @override
  String get showcaseArtistHeaderDesc =>
      'Reproduce todas las canciones del artista, mezcla la discografía o edita los detalles.';

  @override
  String get showcaseArtistAlbumsFilterDesc =>
      'Filtra rápidamente la lista de álbumes del artista.';

  @override
  String get showcaseAlbumHeaderDesc =>
      'Reproduce todas las pistas del álbum, mezcla o edita las etiquetas de metadatos.';

  @override
  String get showcaseAlbumTracksFilterDesc =>
      'Filtra rápidamente las pistas dentro de este álbum.';

  @override
  String get showcaseTrashDesc =>
      'Selecciona canciones en la papelera para restaurarlas o eliminarlas definitivamente.';

  @override
  String get showcasePlaylistsAddDesc =>
      'Crea listas estándar o inteligentes según el estado de ánimo generadas por IA.';

  @override
  String get showcasePlaylistHeaderDesc =>
      'Reproduce, mezcla, renombra o exporta tu lista de reproducción.';

  @override
  String get showcasePlaylistFilterDesc =>
      'Busca y reordena pistas dentro de esta lista de reproducción.';

  @override
  String get showcaseNowPlayingScrubberDesc =>
      'Desplaza la posición de reproducción y consulta el progreso de la duración.';

  @override
  String get showcaseNowPlayingControlsDesc =>
      'Reproduce, pausa, salta canciones y activa los modos aleatorio o repetición.';

  @override
  String get showcaseNowPlayingQueueDesc =>
      'Abre la cola de reproducción para ver, reordenar y gestionar las próximas pistas.';

  @override
  String get showcaseNowPlayingLyricsDesc =>
      'Alterna la vista de letras sincronizadas de canciones o consulta las notas del episodio.';

  @override
  String get showcaseNowPlayingSleepTimerDesc =>
      'Programa un temporizador de apagado para pausar la reproducción tras un tiempo o al final de la pista.';

  @override
  String get showcaseLrcTrackPickerDesc =>
      'Busca una pista de la biblioteca para vincular este archivo de letras LRC.';

  @override
  String get showcaseLyricsSaveDesc =>
      'Guarda las marcas de tiempo LRC sincronizadas en las etiquetas de audio o archivo.';

  @override
  String get showcaseLyricsWaveformDesc =>
      'Navega por la forma de onda de audio para ajustar con precisión la marca de tiempo.';

  @override
  String get showcaseLyricsLinesDesc =>
      'Toca las líneas para sincronizar las letras con la reproducción en tiempo real.';

  @override
  String get showcaseRemoteAddServerDesc =>
      'Añade nuevos servidores de streaming remoto WebDAV, Subsonic o Plex.';

  @override
  String get showcaseRemoteServersDesc =>
      'Explora bibliotecas remotas, transmite audio o descarga pistas sin conexión.';

  @override
  String get showcaseRemoteServerTypeDesc =>
      'Selecciona el protocolo del servidor: SFTP para acceso directo por SSH, Subsonic o Plex.';

  @override
  String get showcaseRemoteBrowsePathDesc =>
      'Ruta del directorio remoto actual y nombre del servidor.';

  @override
  String get showcaseRemoteBrowseActionsDesc =>
      'Importa archivos de audio remotos a la biblioteca o consulta las descargas activas.';

  @override
  String get showcaseRemoteDownloadsDesc =>
      'Supervisa las descargas remotas activas, en cola, fallidas y completadas.';

  @override
  String get showcaseRemoteImportsDesc =>
      'Sigue el progreso de sincronización, extracción de metadatos e indexación remota.';

  @override
  String get showcaseRssFeedHeaderDesc =>
      'Consulta detalles del podcast, reproduce el último episodio o actualiza metadatos.';

  @override
  String get showcaseRssFeedSearchDesc =>
      'Busca entre los títulos de los episodios y ordena por fecha de lanzamiento.';

  @override
  String get showcaseAppearanceThemeDesc =>
      'Elige entre tema dinámico del sistema, modo claro o modo oscuro.';

  @override
  String get showcaseAppearanceLayoutDesc =>
      'Alterna entre la vista compacta de lista y la vista de mosaicos.';

  @override
  String get showcaseColorSchemeDesc =>
      'Elige una paleta de colores para todos los botones, controles y destacados en Ember Audio.';

  @override
  String get showcaseVisualizerStyleDesc =>
      'Selecciona estilos del visualizador de audio: barras, forma de onda, circular o barras de portada.';

  @override
  String get showcasePlaybackQualityDesc =>
      'Configura la calidad de transmisión predeterminada para reproducción remota.';

  @override
  String get showcasePlaybackBehaviorDesc =>
      'Activa la restauración de posición de reproducción y transiciones entre canciones.';

  @override
  String get showcaseDownloadsQualityDesc =>
      'Selecciona el formato y la calidad de audio para almacenamiento local.';

  @override
  String get showcaseDownloadsConcurrencyDesc =>
      'Limita las descargas paralelas para equilibrar ancho de banda y batería.';

  @override
  String get showcaseRssAutoCheckDesc =>
      'Comprueba automáticamente nuevos episodios de podcasts en segundo plano.';

  @override
  String get showcaseRssAutoDownloadDesc =>
      'Descarga automáticamente nuevos episodios en el almacenamiento local al publicarse.';

  @override
  String get showcaseOffloadDownloadsDesc =>
      'Elimina automáticamente descargas no escuchadas tras un tiempo para liberar espacio.';

  @override
  String get showcaseTrashBinDesc =>
      'Gestiona canciones eliminadas, restaura pistas o vacía la papelera permanentemente.';

  @override
  String get showcaseCrashReportingDesc =>
      'Activa o desactiva los informes de errores anónimos y diagnóstico.';

  @override
  String get showcaseMixtapeHostDesc =>
      'Organiza una sesión colaborativa para transmitir música y sincronizar la reproducción con amigos.';

  @override
  String get showcaseMixtapeJoinDesc =>
      'Únete a una sesión activa de Mixtape mediante un código PIN de 6 dígitos o un código QR para escuchar juntos en tiempo real.';

  @override
  String get showcaseEqualizerEnableDesc =>
      'Activa o desactiva la ecualización personalizada y el procesamiento de audio DSP.';

  @override
  String get showcaseEqualizerPresetsDesc =>
      'Elige entre perfiles de sonido ajustados como Bass Boost, Vocal o Rock, o guarda tu propio ajuste.';

  @override
  String get showcaseEqualizerBandsDesc =>
      'Ajusta con precisión los controles deslizantes de frecuencias para moldear el sonido a tu gusto.';

  @override
  String get showcaseScrobblingLastFmDesc =>
      'Conecta tu cuenta de Last.fm para registrar automáticamente lo que escuchas y sincronizar tu historial.';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      'Introduce tu token de usuario de ListenBrainz para enviar datos abiertos de escucha y descubrir estadísticas.';

  @override
  String get showcaseNowPlayingSpeedDesc =>
      'Ajusta la velocidad de reproducción de audio desde 0.5x hasta 2.0x.';

  @override
  String get showcaseAppearanceDensityDesc =>
      'Configura la densidad de información y el espaciado visual en listas y controles.';

  @override
  String get showcasePlaybackCrossfadeDesc =>
      'Activa transiciones suaves con fundido entre pistas consecutivas.';

  @override
  String get showcasePlaybackNormalizeDesc =>
      'Equilibra automáticamente el volumen para evitar cambios bruscos entre álbumes.';

  @override
  String get showcasePlaybackMoodPlaylistDesc =>
      'Actualiza automáticamente las listas inteligentes por estado de ánimo según evolucionan tus hábitos.';

  @override
  String get showcasePlaybackOfflineOnlyDesc =>
      'Limita la reproducción a las pistas descargadas en local cuando no haya conexión Wi-Fi.';

  @override
  String get showcasePlaybackEqualizerDesc =>
      'Abre el ecualizador gráfico para ajustar frecuencias, perfiles de sonido y refuerzo de graves.';

  @override
  String get showcaseDownloadsWifiOnlyDesc =>
      'Evita el consumo de datos móviles permitiendo descargas y actualizaciones solo por Wi-Fi.';

  @override
  String get showcaseDownloadsNotificationsDesc =>
      'Recibe notificaciones o actividades en vivo con el progreso de tus descargas.';

  @override
  String get showcaseDownloadsIncompatibleDesc =>
      'Oculta automáticamente los archivos no compatibles con el reproductor al explorar servidores.';

  @override
  String get showcaseDownloadsDeleteCompletedDesc =>
      'Elimina automáticamente los episodios de pódcast descargados una vez finalizados.';

  @override
  String get showcaseDownloadsClearCacheDesc =>
      'Limpia las descargas de audio y la caché para liberar espacio de almacenamiento.';

  @override
  String get showcaseRssFrequencyDesc =>
      'Elige la frecuencia con la que la app busca nuevos episodios en tus pódcasts.';

  @override
  String get showcaseRssNotificationDesc =>
      'Recibe notificaciones del sistema en cuanto haya nuevos episodios disponibles.';

  @override
  String get showcaseLibraryGroupingDesc =>
      'Selecciona si los artistas se agrupan principalmente por artista de la pista o del álbum.';

  @override
  String get showcaseRegenerateThumbnailsDesc =>
      'Regenera todas las miniaturas de portadas para mejorar el rendimiento de la biblioteca.';

  @override
  String get showcasePrivacyPolicyDesc =>
      'Consulta nuestra política de privacidad transparente y la protección de tus datos.';

  @override
  String get showcaseTermsOfUseDesc =>
      'Consulta el Contrato de licencia para el usuario final (EULA) estándar de Apple y los términos legales.';

  @override
  String get showcaseAboutLegalDesc =>
      'Consulta la versión de la app, licencias de código abierto y avisos legales.';

  @override
  String get showcaseExportDiagnosticsDesc =>
      'Genera y exporta informes de diagnóstico y estado del dispositivo para resolver incidencias.';

  @override
  String get showcaseResetToursDesc =>
      'Restablece todos los recorridos guiados para volver a ver las guías de funciones.';

  @override
  String get showcaseScrobblePrefsDesc =>
      'Gestiona las preferencias de scrobbling en pódcasts y restringe el envío a conexiones Wi-Fi.';

  @override
  String get showcaseScrobbleQueueDesc =>
      'Consulta los scrobbles pendientes en cola y sincronízalos de inmediato.';

  @override
  String get showcaseEqualizerToneDesc =>
      'Potencia los graves o realza los agudos con controles deslizantes dedicados.';

  @override
  String get showcaseMiniPlayerFavoriteDesc =>
      'Toca el icono del corazón para añadir o quitar rápidamente esta pista de tus favoritos.';

  @override
  String get showcaseAlbumFavoriteDesc =>
      'Toca el icono del corazón para añadir o quitar rápidamente este álbum de tus favoritos.';

  @override
  String get resetFeatureTours => 'Restablecer guías de funciones';

  @override
  String get resetFeatureToursSubtitle =>
      'Volver a activar las guías interactivas en todas las pantallas';

  @override
  String get featureToursResetSuccess =>
      'Guías de funciones restablecidas. Se mostrarán de nuevo en cada página.';

  @override
  String get pauseEpisode => 'Pausar episodio';

  @override
  String noEpisodesMatching(String query) {
    return 'No hay episodios que coincidan con \"$query\"';
  }

  @override
  String podcastEpisodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodios',
      one: '1 episodio',
    );
    return '$_temp0';
  }

  @override
  String get pullDownToRefreshFeed =>
      'Desliza hacia abajo para actualizar el feed';

  @override
  String get episodeDescription => 'Descripción del episodio';

  @override
  String get noDescriptionAvailable =>
      'No hay descripción disponible para este episodio.';

  @override
  String get enableNotifications => 'Activar notificaciones';

  @override
  String get disableNotifications => 'Desactivar notificaciones';

  @override
  String get enableAutoDownload => 'Activar descarga automática';

  @override
  String get disableAutoDownload => 'Desactivar descarga automática';

  @override
  String get viewDescription => 'Ver descripción';

  @override
  String get viewDownloaded => 'Ver descargados';

  @override
  String get viewAll => 'Ver todos';

  @override
  String get downloaded => 'Descargado';

  @override
  String get noDownloadedEpisodes => 'No hay episodios descargados';

  @override
  String get proUnlockedTitle =>
      '🔥 ¡Te damos la bienvenida a Ember Pro! Cloud Mixtapes desbloqueado.';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated =>
      'Todas las funciones premium ya están desbloqueadas. ¡Juega con tus amigos en la nube!';

  @override
  String get proPaywallHeadline =>
      'Organiza Cloud Mixtapes\ndesde cualquier lugar';

  @override
  String get proPaywallSubheadline =>
      'Escucha junto a tus amigos a través de distintas redes Wi-Fi y móviles sin configuración.';

  @override
  String get proFeatureCrossNetworkRelayTitle => 'Retransmisión entre redes';

  @override
  String get proFeatureCrossNetworkRelayDesc =>
      'Los invitados se unen al instante con un código de 6 letras desde cualquier red.';

  @override
  String get proFeatureSyncPlaybackTitle =>
      'Reproducción sincronizada sub-50 ms';

  @override
  String get proFeatureSyncPlaybackDesc =>
      'Impulsado por Cloudflare Durable Objects para colas y votaciones sin retardo.';

  @override
  String get proFeatureArtworkStreamingTitle =>
      'Transmisión de portadas en vivo';

  @override
  String get proFeatureArtworkStreamingDesc =>
      'Codifica y entrega automáticamente miniaturas de alta resolución a los invitados.';

  @override
  String get proFeatureUnlimitedFriendsTitle => 'Amigos ilimitados';

  @override
  String get proFeatureUnlimitedFriendsDesc =>
      'Solo el anfitrión necesita Pro: todos tus amigos se unen gratis.';

  @override
  String get proPlanAnnual => 'Anual';

  @override
  String get proPlanAnnualBadge => 'MEJOR VALOR • AHORRA 68%';

  @override
  String get proPlanMonthly => 'Mensual';

  @override
  String get proPlanMonthlyBadge => 'AHORRA 30%';

  @override
  String get proPlanWeekly => 'Semanal';

  @override
  String get proPlanWeeklySubtitle => 'Flexible, cancela en cualquier momento';

  @override
  String get proConnectingToStore =>
      'Conectando con la tienda... (Configura StoreKit IAP en App Store Connect)';

  @override
  String get proContinueButton => 'Continuar con Ember Pro';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get notNow => 'Ahora no';

  @override
  String get proSubscriptionDisclaimer =>
      'La suscripción se renueva automáticamente. Cancela en cualquier momento en los ajustes de Apple App Store o Google Play.';

  @override
  String get termsOfUseEula => 'Condiciones de uso (EULA)';

  @override
  String get cloudRelayServer => 'Servidor de retransmisión en la nube';

  @override
  String get cloudRelayServerNotice =>
      'El servidor oficial (api.emberaud.io) requiere suscripción a Ember Pro. Si clonaste el repositorio y desplegaste tu servidor en Cloudflare o un VPS, escribe aquí tu dominio para alojar gratis.';

  @override
  String get customServerDomain => 'Dominio de servidor personalizado';

  @override
  String get customServerDomainHint => 'ej. mixtape.tudominio.com';

  @override
  String get resetToDefault => 'Restablecer por defecto';

  @override
  String get mixtapeSessions => 'Sesiones Mixtape';

  @override
  String get collaborativeListening => 'Escucha colaborativa';

  @override
  String get collaborativeListeningSubtitle =>
      'Comparte música por la nube o Wi-Fi local sin necesidad de cuentas.';

  @override
  String get startMixtape => 'Iniciar una Mixtape';

  @override
  String get startMixtapeSubtitle =>
      'Aloja la reproducción y permite a tus amigos poner canciones y votar';

  @override
  String get hostDisplayName => 'Nombre del anfitrión';

  @override
  String get hostDisplayNameHint => 'ej. Alex';

  @override
  String get cloud => 'Nube';

  @override
  String get selfHostedBadge => 'AUTOHOSPEDADO';

  @override
  String get localWiFi => 'Wi-Fi local';

  @override
  String get startMixtapeButton => 'Iniciar Mixtape';

  @override
  String get joinMixtape => 'Unirse a una Mixtape';

  @override
  String get joinMixtapeSubtitle =>
      'Conéctate a una sesión cercana o introduce un PIN';

  @override
  String get findAndJoinSessions => 'Buscar y unirse a sesiones';

  @override
  String addedToMixtapeTrack(String title) {
    return 'Añadida a Mixtape: $title';
  }

  @override
  String get typeAboveToSearchHost =>
      'Escribe arriba para buscar en la biblioteca del anfitrión';

  @override
  String noTracksFoundMatching(String query) {
    return 'No se encontraron canciones que coincidan con \"$query\"';
  }

  @override
  String get changeYourNickname => 'Cambiar tu apodo';

  @override
  String get nickname => 'Apodo';

  @override
  String get enterYourNickname => 'Introduce tu apodo';

  @override
  String get mixtapeSession => 'Sesión Mixtape';

  @override
  String get notConnectedToMixtape => 'No conectado a una sesión Mixtape';

  @override
  String hostMixtapeTitle(String nickname) {
    return 'Mixtape de $nickname';
  }

  @override
  String get searchHostLibraryAndAdd =>
      'Buscar en biblioteca del anfitrión y añadir canciones';

  @override
  String get nowPlayingOnHost => 'REPRODUCIENDO EN EL ANFITRIÓN';

  @override
  String get noTrackPlaying => 'Sin pista en reproducción';

  @override
  String get waitingForHostMusic =>
      'Esperando a que el anfitrión ponga música...';

  @override
  String get yourIdentity => 'TU IDENTIDAD';

  @override
  String get nameLockedByHost => 'Nombre bloqueado por el anfitrión';

  @override
  String get locked => 'Bloqueado';

  @override
  String get rename => 'Renombrar';

  @override
  String get lockedByHost => 'Bloqueado por el anfitrión';

  @override
  String participantsHeaderCount(int count) {
    return 'PARTICIPANTES ($count)';
  }

  @override
  String get youBadge => 'Tú';

  @override
  String get hostBadge => 'Anfitrión';

  @override
  String get renameYourself => 'Cambiar tu apodo';

  @override
  String get leaveMixtape => 'Salir de Mixtape';

  @override
  String get manageGuest => 'Administrar invitado';

  @override
  String get guestNickname => 'Apodo del invitado';

  @override
  String get enterNewNickname => 'Introduce el nuevo apodo';

  @override
  String get lockName => 'Bloquear nombre';

  @override
  String get preventGuestRenaming => 'Evitar que el invitado cambie su nombre';

  @override
  String get mixtapeHost => 'Anfitrión de Mixtape';

  @override
  String get noActiveHostSession => 'No hay sesión de anfitrión activa';

  @override
  String get cloudHostingBadge => 'ALOJAMIENTO EN NUBE';

  @override
  String get hostingBadge => 'ALOJANDO';

  @override
  String get roomCodeHeader => 'CÓDIGO DE SALA';

  @override
  String get roomPinHeader => 'PIN DE SALA';

  @override
  String get copyCode => 'Copiar código';

  @override
  String get copyPin => 'Copiar PIN';

  @override
  String get roomCodeCopied => 'Código de sala copiado al portapapeles';

  @override
  String get roomPinCopied => 'PIN de sala copiado al portapapeles';

  @override
  String get scanToJoinCloud =>
      'Escanea o abre el enlace desde cualquier lugar para unirte';

  @override
  String get scanToJoinLocal =>
      'Escanea con Ember Audio para unirte a la sesión';

  @override
  String get directJoinLink => 'Enlace directo de unión';

  @override
  String get webCompanion => 'Compañero web';

  @override
  String get copyLink => 'Copiar enlace';

  @override
  String get joinLinkCopied => 'Enlace de unión copiado';

  @override
  String get sessionPermissions => 'PERMISOS DE LA SESIÓN';

  @override
  String get guestPlaybackControls =>
      'Controles de reproducción para invitados';

  @override
  String get allowGuestsToControlPlayback =>
      'Permitir a los invitados pausar, reproducir y pasar canciones';

  @override
  String get queueReordering => 'Reordenación de la cola';

  @override
  String get allowGuestsToReorderQueue =>
      'Permitir a los invitados cambiar el orden de reproducción';

  @override
  String get guestTrackSubmissions => 'Envío de canciones por invitados';

  @override
  String get allowGuestsToSubmitTracks =>
      'Permitir a los invitados buscar y añadir canciones';

  @override
  String get nameLocked => 'Nombre bloqueado';

  @override
  String get unlockGuestName => 'Desbloquear nombre del invitado';

  @override
  String get lockGuestName => 'Bloquear nombre del invitado';

  @override
  String get renameGuest => 'Renombrar invitado';

  @override
  String get removeParticipant => 'Eliminar participante';

  @override
  String get endMixtapeSession => 'Finalizar sesión Mixtape';

  @override
  String get invalidMixtapeQrCode => 'Código QR de Mixtape no válido';

  @override
  String get cloudCodeTab => 'Código en nube';

  @override
  String get nearbyWifiTab => 'Wi-Fi cercano';

  @override
  String get manualIpTab => 'IP manual';

  @override
  String get yourNicknameOptional => 'Tu apodo (Opcional)';

  @override
  String get nicknameNatoHint => 'Por defecto letra OTAN (ej. Alfa)';

  @override
  String get scanQrCodeToJoin => 'Escanear código QR para unirse';

  @override
  String get cloudRoomCodeHeader => 'CÓDIGO DE SALA EN NUBE';

  @override
  String get enterRoomCodePrompt =>
      'Introduce el código de 6 letras facilitado por el anfitrión.';

  @override
  String get sixLetterRoomCode => 'Código de sala de 6 letras';

  @override
  String get pleaseEnterValidRoomCode =>
      'Introduce un código de sala válido de 6 letras';

  @override
  String get joinCloudMixtape => 'Unirse a Cloud Mixtape';

  @override
  String get scanningLocalWifiForMixtapes =>
      'Buscando Mixtapes en la red Wi-Fi local...';

  @override
  String get foundSessionsHeader => 'SESIONES ENCONTRADAS';

  @override
  String get directWifiHeader => 'CONEXIÓN WI-FI DIRECTA';

  @override
  String get hostIpAddress => 'Dirección IP del anfitrión';

  @override
  String get hostIpHint => 'ej. 192.168.1.45';

  @override
  String get fourDigitRoomPin => 'PIN de sala de 4 dígitos';

  @override
  String get roomPinHint => 'ej. 7842';

  @override
  String get pleaseEnterHostIpAndPin =>
      'Introduce la IP y el PIN del anfitrión';

  @override
  String get connectToSession => 'Conectar a la sesión';

  @override
  String get mixtapeLive => 'Mixtape en vivo';

  @override
  String get mixtapeActive => 'Mixtape activa';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return 'Añadida por $nickname';
  }

  @override
  String get replay10s => 'Retroceder 10 s';

  @override
  String get forward10s => 'Avanzar 10 s';

  @override
  String get noTracksInLibrary => 'No hay canciones en la biblioteca';

  @override
  String get importSomeMusicFirst => 'Importa algo de música primero';

  @override
  String noTracksMatchingQuery(String query) {
    return 'No hay canciones que coincidan con \"$query\"';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return 'No se puede reproducir \"$title\" sin conexión a Internet.';
  }

  @override
  String get viewTracks => 'Ver canciones';

  @override
  String get inLibrary => 'En biblioteca';

  @override
  String get statusPlayed => 'Reproducido';

  @override
  String versionWithBuild(String version, String build) {
    return 'Versión $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return 'Versión $version';
  }

  @override
  String get madeWithLove => 'Hecho con ❤️ por humanos.';

  @override
  String get searchSongsArtistsAlbumsHint =>
      'Buscar canciones, artistas, álbumes...';

  @override
  String get join => 'Unirse';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return 'Conectado a tu servidor de retransmisión autoalojado en $host.';
  }

  @override
  String get mixtapeCloudGuestsInfo =>
      'Los invitados pueden unirse mediante datos móviles o cualquier red Wi-Fi usando un código de sala de 6 letras.';

  @override
  String get mixtapeLocalWifiGuestsInfo =>
      'Los invitados deben estar en la misma red Wi-Fi local.';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return 'Retransmisión: $host (Personalizado gratuito)';
  }

  @override
  String get mixtapeOfficialRelayStatus =>
      'Retransmisión: api.emberaud.io (Oficial)';

  @override
  String get sleepTimer => 'Temporizador de apagado';

  @override
  String get sleepTimerTurnOff => 'Desactivar temporizador';

  @override
  String get sleepTimerEndOfTrack => 'Fin de la pista actual';

  @override
  String get sleepTimerEndOfEpisode => 'Fin del episodio actual';

  @override
  String get sleepTimerFadeOut => 'Atenuación suave';

  @override
  String get sleepTimerFadeOutDesc =>
      'Reduce gradualmente el volumen en los últimos 30 segundos';

  @override
  String get sleepTimerCustom => 'Tiempo personalizado';

  @override
  String get sleepTimerAdd5Min => '+5 min';

  @override
  String get sleepTimerAdd15Min => '+15 min';

  @override
  String get sleepTimerCancelled => 'Temporizador de apagado desactivado';

  @override
  String sleepTimerSetFor(String time) {
    return 'Temporizador establecido en $time';
  }

  @override
  String sleepTimerActive(String time) {
    return 'Temporizador: $time';
  }

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get equalizer => 'Ecualizador';

  @override
  String get equalizerEnable => 'Activar ecualizador';

  @override
  String get equalizerDescription =>
      'Ajustar la respuesta de 10 bandas de frecuencia y controles de tono';

  @override
  String get equalizerPresets => 'Ajustes predefinidos';

  @override
  String get equalizerPreset => 'Ajuste predefinido';

  @override
  String get equalizerReset => 'Restablecer';

  @override
  String get equalizerSavePreset => 'Guardar ajuste predefinido';

  @override
  String get equalizerPresetName => 'Nombre del ajuste';

  @override
  String get equalizerDeletePreset => 'Eliminar ajuste predefinido';

  @override
  String get equalizerCustom => 'Personalizado';

  @override
  String get equalizerToneControls => 'Controles de tono';

  @override
  String get equalizerBassBoost => 'Refuerzo de graves';

  @override
  String get equalizerTrebleBoost => 'Agudos';

  @override
  String get equalizerPresetFlat => 'Plano';

  @override
  String get equalizerPresetAcoustic => 'Acústico';

  @override
  String get equalizerPresetBassBooster => 'Refuerzo de graves';

  @override
  String get equalizerPresetBassReducer => 'Reductor de graves';

  @override
  String get equalizerPresetClassical => 'Clásica';

  @override
  String get equalizerPresetElectronic => 'Electrónica';

  @override
  String get equalizerPresetHipHop => 'Hip-hop';

  @override
  String get equalizerPresetPop => 'Pop';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetVocalBoost => 'Refuerzo vocal';

  @override
  String equalizerPresetSaved(String name) {
    return 'Ajuste predefinido \"$name\" guardado';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return 'Ajuste predefinido \"$name\" eliminado';
  }

  @override
  String get favorites => 'Favoritos';

  @override
  String get favorite => 'Favorito';

  @override
  String get addToFavorites => 'Añadir a favoritos';

  @override
  String get removeFromFavorites => 'Eliminar de favoritos';

  @override
  String get addedToFavorites => 'Añadido a favoritos';

  @override
  String get removedFromFavorites => 'Eliminado de favoritos';

  @override
  String get favoritesDescription => 'Tus pistas favoritas';

  @override
  String get noFavoritesYet => 'Aún no hay favoritos';

  @override
  String get noFavoritesYetDesc =>
      'Toca el icono del corazón en cualquier canción para guardarla en tus favoritos';

  @override
  String get audioOutput => 'Salida de audio';

  @override
  String get wirelessAudio => 'Audio inalámbrico';

  @override
  String get standardAudioOutput => 'Salida integrada / con cable';

  @override
  String get speaker => 'Altavoz';

  @override
  String get headphones => 'Auriculares';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get castAudio => 'Cast / Audio inalámbrico';

  @override
  String connectedTo(String device) {
    return 'Conectado a $device';
  }

  @override
  String get airPlayOrBluetooth => 'AirPlay y Bluetooth';

  @override
  String get switchAudioDevice => 'Cambiar dispositivo de audio';

  @override
  String get activeRoute => 'Activo';

  @override
  String get offlineOnlyWhenNoWifi =>
      'Solo reproducir descargas sin Wi-Fi / Modo avión';

  @override
  String get offlineOnlyWhenNoWifiDesc =>
      'Evita la transmisión de archivos remotos en Modo avión o desconectado de Wi-Fi.';

  @override
  String get trackNotDownloadedForOfflinePlayback =>
      'Pista no descargada para reproducción sin conexión.';

  @override
  String get scrobbling => 'Scrobbling';

  @override
  String get enableLastFm => 'Activar Last.fm';

  @override
  String get enableListenBrainz => 'Activar ListenBrainz';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Cuenta de Last.fm';

  @override
  String get lastFmCredentialsNotice =>
      'Tus credenciales solo se comparten con Last.fm y nunca con nadie más.';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'Cuenta de ListenBrainz';

  @override
  String get listenBrainzCredentialsNotice =>
      'Tu token solo se comparte con ListenBrainz y nunca con nadie más.';

  @override
  String get logInToScrobble =>
      'Inicia sesión para registrar tu historial de reproducción';

  @override
  String get enterUserToken =>
      'Introduce el token de usuario de tu perfil de ListenBrainz';

  @override
  String authenticatedAs(String username) {
    return 'Conectado como $username';
  }

  @override
  String get notConnected => 'No conectado';

  @override
  String get connect => 'Conectar';

  @override
  String get userToken => 'Token de usuario';

  @override
  String get scrobblePodcasts => 'Hacer scrobble de podcasts';

  @override
  String get scrobblePodcastsDesc =>
      'Enviar historial de reproducción para episodios de podcast';

  @override
  String get scrobbleWifiOnly => 'Solo scrobble con Wi-Fi';

  @override
  String get scrobbleWifiOnlyDesc =>
      'Guardar scrobbles en red móvil y enviar al conectar a Wi-Fi';

  @override
  String get pendingScrobbles => 'Scrobbles pendientes';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString scrobbles pendientes',
      one: '1 scrobble pendiente',
      zero: 'No hay scrobbles pendientes',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc =>
      'Los scrobbles sin conexión se sincronizan automáticamente al reconectar';

  @override
  String get flushScrobblesNow => 'Sincronizar ahora';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString scrobbles sincronizados',
      one: '1 scrobble sincronizado',
      zero: 'No hay scrobbles pendientes',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => 'Exportar informe de diagnóstico';

  @override
  String get exportDiagnosticReportSubtitle =>
      'Generar y compartir un informe anónimo para solucionar problemas';

  @override
  String get termsOfUseSubtitle =>
      'EULA estándar de Apple (distribución en App Store; código fuente bajo AGPL-3.0)';

  @override
  String get viewOnline => 'Ver en línea';

  @override
  String get offload => 'Liberar descarga';

  @override
  String trackOffloaded(String title) {
    return 'Se liberó \"$title\"';
  }

  @override
  String offloadedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se liberaron $count pistas',
      one: 'Se liberó 1 pista',
    );
    return '$_temp0';
  }

  @override
  String offloadingTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Liberando $count pistas...',
      one: 'Liberando 1 pista...',
    );
    return '$_temp0';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count (quedan $duration)',
      one: 'Queda 1 (quedan $duration)',
    );
    return '$_temp0';
  }

  @override
  String get libraryGroupAlbum => 'Álbum';

  @override
  String get offlineOnlyDuration => 'Mantener activado durante';

  @override
  String get offlineOnlyDurationUntilTurnedOff => 'Hasta desactivarlo';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc =>
      'Permanece activo hasta que desactives esta opción.';

  @override
  String get offlineOnlyDuration30Min => '30 minutos';

  @override
  String get offlineOnlyDuration1Hour => '1 hora';

  @override
  String get offlineOnlyDuration2Hours => '2 horas';

  @override
  String get offlineOnlyDuration4Hours => '4 horas';

  @override
  String get offlineOnlyDuration8Hours => '8 horas';

  @override
  String get offlineOnlyDuration12Hours => '12 horas';

  @override
  String get offlineOnlyDuration24Hours => '24 horas';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return 'Se desactivará automáticamente a las $time.';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return 'Se desactivará automáticamente mañana a las $time.';
  }

  @override
  String get downloadAllTracks => 'Descargar todas las pistas';

  @override
  String get mixtapeQueueDialogTitle => 'Cola de Mixtape';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas siguientes',
      one: '1 pista siguiente',
    );
    return 'Actualmente tienes $_temp0 en tu cola. ¿Quieres iniciar una nueva cola o usar tu cola actual para esta sesión de Mixtape?';
  }

  @override
  String get startNewQueue => 'Nueva cola';

  @override
  String get useCurrentQueue => 'Usar cola actual';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return 'Ingresa el PIN de 4 dígitos que aparece en el dispositivo anfitrión para unirte a $sessionName.';
  }

  @override
  String get confirmExternalHostTitle => '¿Conectar al anfitrión?';

  @override
  String confirmExternalHostMessage(String host) {
    return 'Este código QR apunta a $host. Únete solo a sesiones de Mixtape organizadas por personas de confianza.';
  }

  @override
  String get hideFromMixtapeSearch => 'Ocultar de la búsqueda de Mixtape';

  @override
  String get unhideFromMixtapeSearch => 'Mostrar en la búsqueda de Mixtape';

  @override
  String get hiddenFromMixtapeSearch => 'Ocultado de la búsqueda de Mixtape';

  @override
  String get unhiddenFromMixtapeSearch => 'Visible en la búsqueda de Mixtape';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      'Mantén Ember abierto o reproduce una canción para que los invitados en Wi-Fi sigan conectados y puedan buscar.';

  @override
  String get keepScreenOn => 'Mantener pantalla encendida';

  @override
  String get keepScreenOnWhileHostingSubtitle =>
      'Evita que la pantalla se bloquee automáticamente durante esta sesión de Mixtape';

  @override
  String get keepScreenOnDefaultSubtitle =>
      'Mantiene la pantalla activa automáticamente al alojar un Mixtape';

  @override
  String get mixtapeSectionGuestSearch => 'Búsqueda de invitados y contenido';

  @override
  String get mixtapeSectionHostingDefaults =>
      'Valores predeterminados del anfitrión';

  @override
  String get mixtapeSectionDefaultPermissions =>
      'Permisos predeterminados de la sesión';

  @override
  String get mixtapeSectionSessionLimits => 'Límites de la sesión';

  @override
  String get mixtapeSectionNetworkRelay => 'Red y servidor relay';

  @override
  String get mixtapeHiddenItemsTitle => 'Ocultos de la búsqueda de Mixtape';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '$count ocultos';
  }

  @override
  String get mixtapeHiddenItemsNone => 'Ninguno';

  @override
  String get mixtapeHiddenItemsEmpty =>
      'No hay canciones, álbumes ni artistas ocultos de la búsqueda de Mixtape.';

  @override
  String get mixtapeUnhideAll => 'Mostrar todo';

  @override
  String get mixtapeUnhideAllConfirm =>
      '¿Volver a mostrar todas las canciones, álbumes y artistas ocultos en las búsquedas de Mixtape?';

  @override
  String get mixtapeHideExplicit => 'Ocultar canciones explícitas';

  @override
  String get mixtapeHideExplicitSubtitle =>
      'Excluir canciones explícitas de las búsquedas y solicitudes de invitados';

  @override
  String get mixtapeDefaultHostNickname => 'Apodo predeterminado del anfitrión';

  @override
  String get mixtapeDefaultHostingMode => 'Modo de alojamiento predeterminado';

  @override
  String get mixtapeQueueStartBehavior =>
      'Comportamiento de la cola al iniciar';

  @override
  String get mixtapeQueueBehaviorAsk => 'Preguntar cada vez';

  @override
  String get mixtapeQueueBehaviorStartNew => 'Iniciar siempre una cola nueva';

  @override
  String get mixtapeQueueBehaviorUseCurrent => 'Usar siempre la cola actual';

  @override
  String get guestTrackRemoval => 'Eliminación de canciones por invitados';

  @override
  String get allowGuestsToRemoveTracks =>
      'Permitir que los invitados eliminen cualquier canción de la cola';

  @override
  String get lockGuestNicknamesByDefault =>
      'Bloquear apodos de invitados por defecto';

  @override
  String get lockGuestNicknamesByDefaultSubtitle =>
      'Mantener bloqueados los apodos asignados hasta que el anfitrión los desbloquee';

  @override
  String get mixtapeMaxGuests => 'Máx. invitados';

  @override
  String get mixtapeMaxQueueLength => 'Longitud máx. de la cola';

  @override
  String get mixtapeLocalServerPort => 'Puerto del servidor Wi-Fi local';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535 (predeterminado 8080)';

  @override
  String get mixtapeInvalidPortRange =>
      'Introduce un puerto entre 1024 y 65535.';

  @override
  String get screenOrientation => 'Orientación de pantalla';

  @override
  String get orientationSystem => 'Automática';

  @override
  String get orientationSystemSubtitle => 'Seguir la rotación del dispositivo.';

  @override
  String get orientationPortrait => 'Vertical';

  @override
  String get orientationPortraitSubtitle =>
      'Bloquear la app en orientación vertical.';

  @override
  String get orientationLandscape => 'Horizontal';

  @override
  String get orientationLandscapeSubtitle =>
      'Bloquear la app en orientación horizontal.';

  @override
  String get showcaseAppearanceOrientationDesc =>
      'Elige si la app rota automáticamente o permanece bloqueada en modo vertical u horizontal.';

  @override
  String get sourceCodeAndLicenseTitle => 'Código fuente y licencia (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'Software libre bajo GNU AGPL-3.0 · Ver código fuente en GitHub';

  @override
  String get showcaseSourceCodeDesc =>
      'Consulta el repositorio público del código fuente de Ember Audio y su licencia GNU AGPL-3.0.';

  @override
  String get aboutLicenseTitle => 'Licencia y código fuente';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC.\nEmber Audio es software libre licenciado bajo GNU Affero General Public License v3.0 o posterior (AGPL-3.0-or-later), con excepciones de la Sección 7 para distribución en tiendas de aplicaciones y SDKs de plataforma. Puedes redistribuirlo y modificarlo bajo AGPL-3.0. Este programa se ofrece SIN GARANTÍA ALGUNA.';

  @override
  String get aboutMediaEngineCreditsBody =>
      'La reproducción de audio enlaza dinámicamente FFmpeg (GNU LGPL-3.0+) y libmpv (GNU LGPL-2.1+) mediante media_kit_libs_audio. Consulta Licencias de código abierto abajo para ver los avisos completos de AGPL-3.0, LGPL-3.0, LGPL-2.1 y de terceros.';

  @override
  String get sourceCodeGithub => 'Código fuente (GitHub)';

  @override
  String get licenseAgplLabel => 'Licencia (AGPL-3.0)';

  @override
  String get downloadStorageLimit => 'Límite de almacenamiento de descargas';

  @override
  String get downloadStorageLimitDesc =>
      'Espacio máximo para audio descargado. Siempre se mantienen libres al menos 500 MB en el dispositivo.';

  @override
  String get downloadStorageLimitUnlimited => 'Ilimitado';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb GB';
  }

  @override
  String downloadStorageUsage(String used) {
    return 'Usando $used';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return 'Usando $used de $limit';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      'Limita cuánto almacenamiento local pueden usar las pistas y pódcasts descargados. Siempre se mantienen al menos 500 MB libres en tu dispositivo.';

  @override
  String get collapsePlayer => 'Contraer reproductor';

  @override
  String get buffering => 'Cargando en búfer';

  @override
  String get playbackPosition => 'Posición de reproducción';

  @override
  String get clear => 'Borrar';

  @override
  String get done => 'Listo';

  @override
  String get edit => 'Editar';

  @override
  String get zoomIn => 'Acercar';

  @override
  String get zoomOut => 'Alejar';

  @override
  String get switchToVisualizer => 'Cambiar al visualizador';

  @override
  String get switchToArtwork => 'Cambiar a la portada';

  @override
  String get shuffleOn => 'Aleatorio: Activado';

  @override
  String get shuffleOff => 'Aleatorio: Desactivado';

  @override
  String get repeatOff => 'Repetir: Desactivado';

  @override
  String get repeatAll => 'Repetir: Todo';

  @override
  String get repeatOne => 'Repetir: Una canción';

  @override
  String get playbackStatusPlaying => 'Reproduciendo';

  @override
  String get playbackStatusPaused => 'En pausa';

  @override
  String get serverName => 'Nombre del servidor';

  @override
  String fieldRequired(String field) {
    return '$field es obligatorio';
  }

  @override
  String get invalidPortRange => 'Introduce un puerto válido (1–65535)';

  @override
  String get invalidServerUrlScheme =>
      'La URL debe comenzar con http:// o https://';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get showFrontCover => 'Mostrar portada';

  @override
  String get showBackCover => 'Mostrar contraportada';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return 'Procesando $current de $total archivos ($percent%)';
  }

  @override
  String get importProcessingLibraryFiles =>
      'Procesando archivos de la biblioteca...';

  @override
  String get getStarted => 'Comenzar';

  @override
  String get proPlansLoadFailed =>
      'No se pudieron cargar los planes de suscripción desde la tienda. Inténtalo de nuevo.';

  @override
  String proRateWeekly(String price) {
    return 'semana a $price';
  }

  @override
  String proRateMonthly(String price) {
    return 'mes a $price';
  }

  @override
  String proRateAnnual(String price) {
    return 'año a $price';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return 'El pago se cargará a tu cuenta del App Store al confirmar la compra. La suscripción se renueva automáticamente cada $rate hasta que la canceles en cualquier momento en la configuración de tu cuenta del App Store al menos 24 horas antes del final del período actual. Puedes gestionar o cancelar tu suscripción en cualquier momento en la configuración de tu Apple ID. Al tocar Continuar, aceptas esta renovación automática, nuestros Términos de uso (EULA) y la Política de privacidad.';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return 'El pago se cargará a tu cuenta de Google Play al confirmar la compra. La suscripción se renueva automáticamente cada $rate hasta que la canceles en cualquier momento en Suscripciones de Google Play antes del final del período actual. El código fuente de Ember Audio tiene licencia GNU AGPL-3.0; tu suscripción desbloquea el servidor Cloud Mixtape alojado.';
  }

  @override
  String get loading => 'Cargando';

  @override
  String get rssPreferSkipRewindControls =>
      'Preferir controles de avanzar y retroceder 10 s';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      'Mostrar botones de avanzar y retroceder 10 segundos en lugar de anterior y siguiente en la pantalla de bloqueo y el centro multimedia';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      'Muestra controles de retroceso y avance de 10 segundos en lugar de anterior y siguiente en la pantalla de bloqueo y el centro multimedia al reproducir episodios de podcast.';
}

/// The translations for Spanish Castilian, as used in the United States (`es_US`).
class AppLocalizationsEsUs extends AppLocalizationsEs {
  AppLocalizationsEsUs() : super('es_US');

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get tabMusic => 'Música';

  @override
  String get tabRssFeeds => 'Canales RSS';

  @override
  String get navSearch => 'Buscar';

  @override
  String get navPlaylists => 'Listas';

  @override
  String get navRemote => 'Remoto';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get nowPlaying => 'Reproduciendo';

  @override
  String get play => 'Reproducir';

  @override
  String get pause => 'Pausar';

  @override
  String get skipNext => 'Siguiente';

  @override
  String get skipPrevious => 'Anterior';

  @override
  String get shuffle => 'Aleatorio';

  @override
  String get repeat => 'Repetir';

  @override
  String get queue => 'Cola';

  @override
  String get emptyLibrary =>
      'Aún no hay pistas. Importa medios o descarga desde un servidor remoto.';

  @override
  String get importMedia => 'Importar medios';

  @override
  String get scanLibrary => 'Escanear biblioteca';

  @override
  String get unknownArtist => 'Artista desconocido';

  @override
  String get unknownAlbum => 'Álbum desconocido';

  @override
  String get unknownTitle => 'Título desconocido';

  @override
  String get artists => 'Artistas';

  @override
  String get albums => 'Álbumes';

  @override
  String get appearsOn => 'Aparece en';

  @override
  String get songs => 'Canciones';

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artistas',
      one: '1 artista',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count álbumes',
      one: '1 álbum',
    );
    return '$_temp0';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    return '$_temp0';
  }

  @override
  String get createPlaylist => 'Crear lista';

  @override
  String get generateMoodPlaylist => 'Generar lista según el estado de ánimo';

  @override
  String get importRemotePlaylist => 'Importar del servidor';

  @override
  String get selectServer => 'Seleccionar servidor';

  @override
  String get noRemotePlaylistsFound =>
      'No se encontraron listas en este servidor.';

  @override
  String get noRemoteServersConfigured =>
      'No hay servidores remotos configurados.';

  @override
  String get configureServerInRemote =>
      'Agrega un servidor en la pestaña Remoto para importar listas.';

  @override
  String get importPlaylist => 'Importar lista';

  @override
  String get importingPlaylist => 'Importando lista...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    return 'Lista \"$name\" importada ($_temp0)';
  }

  @override
  String get selectMood => 'Seleccionar estado de ánimo';

  @override
  String get regeneratePlaylist => 'Regenerar lista';

  @override
  String get renamePlaylist => 'Renombrar lista';

  @override
  String get deletePlaylist => 'Eliminar lista';

  @override
  String get playlistName => 'Nombre de la lista';

  @override
  String get addToPlaylist => 'Añadir a la lista';

  @override
  String get removeFromPlaylist => 'Eliminar de la playlist';

  @override
  String get emptyPlaylist => 'Esta lista está vacía.';

  @override
  String get remoteServers => 'Servidores remotos';

  @override
  String get addServer => 'Añadir servidor';

  @override
  String get serverType => 'Tipo de servidor';

  @override
  String get token => 'Token';

  @override
  String get editServer => 'Editar servidor';

  @override
  String get host => 'Host';

  @override
  String get port => 'Puerto';

  @override
  String get username => 'Nombre de usuario';

  @override
  String get password => 'Contraseña';

  @override
  String get remoteRoot => 'Raíz remota';

  @override
  String get testConnection => 'Probar conexión';

  @override
  String get connectionSuccess => 'Conectado con éxito';

  @override
  String get connectionFailed => 'Conexión fallida';

  @override
  String get browse => 'Navegar';

  @override
  String get download => 'Descargar';

  @override
  String get downloads => 'Descargas';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get retry => 'Reintentar';

  @override
  String get visualizer => 'Visualizador';

  @override
  String get visualizerBars => 'Barras';

  @override
  String get visualizerWaveform => 'Forma de onda';

  @override
  String get visualizerCircular => 'Circular';

  @override
  String get visualizerAlbumArtBars => 'Barras de portada de álbum';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get language => 'Idioma';

  @override
  String get appearance => 'Apariencia';

  @override
  String get colorScheme => 'Esquema de colores';

  @override
  String get playback => 'Reproducción';

  @override
  String get playbackSpeed => 'Velocidad de reproducción';

  @override
  String get streamingQuality => 'Calidad de transmisión';

  @override
  String get downloadQuality => 'Calidad de descarga';

  @override
  String get audioQualityLow => 'Baja (96 kbps)';

  @override
  String get audioQualityMedium => 'Media (160 kbps)';

  @override
  String get audioQualityHigh => 'Alta (320 kbps)';

  @override
  String get audioQualityLossless => 'Sin pérdida';

  @override
  String get errorGeneric => 'Algo salió mal';

  @override
  String get confirmDelete => '¿Está seguro de que desea eliminar esto?';

  @override
  String get noServers => 'No hay servidores configurados.';

  @override
  String get downloadQueued => 'Descarga en cola';

  @override
  String get downloadComplete => 'Descarga completa';

  @override
  String get downloadFailed => 'Error en la descarga';

  @override
  String get search => 'Buscar';

  @override
  String get tracks => 'Pistas';

  @override
  String get settings => 'Ajustes';

  @override
  String get resumePlayback => 'Reanudar reproducción';

  @override
  String get crossfade => 'Fundido cruzado';

  @override
  String get normalizeVolume => 'Normalizar volumen';

  @override
  String get normalizeVolumeSubtitle =>
      'Establecer el mismo nivel de volumen para todas las canciones';

  @override
  String get volumeLevel => 'Nivel de volumen';

  @override
  String get volumeLevelQuiet => 'Bajo (-19 LUFS)';

  @override
  String get volumeLevelQuietDesc =>
      'Rango dinámico máximo; ideal para entornos tranquilos';

  @override
  String get volumeLevelNormal => 'Normal (-14 LUFS)';

  @override
  String get volumeLevelNormalDesc =>
      'Estándar; rango dinámico y volumen equilibrados';

  @override
  String get volumeLevelLoud => 'Alto (-11 LUFS)';

  @override
  String get volumeLevelLoudDesc =>
      'Mayor volumen con limitador de picos; ideal para entornos ruidosos';

  @override
  String get autoRegenerateMoodPlaylists =>
      'Regenerar automáticamente listas por estado de ánimo';

  @override
  String get downloadOverWifiOnly => 'Descargar solo por Wi-Fi';

  @override
  String get downloadOverWifiOnlyDesc =>
      'Restringir las descargas en segundo plano y la búsqueda de actualizaciones solo a Wi-Fi';

  @override
  String get downloadNotifications => 'Notificaciones de descarga';

  @override
  String get downloadNotificationsDesc =>
      'Mostrar el progreso de descarga fuera de la aplicación';

  @override
  String get downloadNotificationStyle => 'Visualización del progreso';

  @override
  String get downloadNotificationStyleDesc =>
      'Elige cómo se muestra el progreso fuera de la aplicación';

  @override
  String get downloadNotificationStyleNotifications => 'Notificaciones';

  @override
  String get downloadNotificationStyleLiveActivities => 'Actividades en vivo';

  @override
  String get maxConcurrentDownloads => 'Límite de descargas simultáneas';

  @override
  String get hideIncompatibleFiles => 'Ocultar archivos incompatibles';

  @override
  String get hideIncompatibleFilesSubtitle =>
      'Filtra los archivos en el navegador remoto que la aplicación no puede reproducir';

  @override
  String get incompatibleFile => 'Archivo incompatible';

  @override
  String get libraryAndPerformance => 'Biblioteca y rendimiento';

  @override
  String get regenerateArtworkThumbnails => 'Regenerar miniaturas de portadas';

  @override
  String get regenerateThumbnailsSubtitle =>
      'Crea miniaturas optimizadas pequeñas (128x128), medianas (512x512) y grandes (2048x2048) para todas las pistas';

  @override
  String get regeneratingThumbnails =>
      'Regenerando miniaturas de portadas en segundo plano...';

  @override
  String regeneratedThumbnailsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Miniaturas regeneradas para $count canciones',
      one: 'Miniatura regenerada para 1 canción',
    );
    return '$_temp0';
  }

  @override
  String downloadingTab(int count) {
    return 'Descargando ($count)';
  }

  @override
  String queuedTab(int count) {
    return 'En cola ($count)';
  }

  @override
  String completedTab(int count) {
    return 'Completado ($count)';
  }

  @override
  String get clearDownloadCache => 'Borrar caché de descargas';

  @override
  String get clearDownloadCacheSubtitle =>
      'Elimina todos los registros de descargas completadas de la base de datos';

  @override
  String get downloadCacheCleared => 'Caché de descargas borrada';

  @override
  String queuedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones en cola',
      one: '1 canción en cola',
    );
    return '$_temp0';
  }

  @override
  String get deleteTracks => 'Eliminar canciones';

  @override
  String confirmDeleteTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '¿Está seguro de que desea eliminar permanentemente estas $count canciones del disco?',
      one:
          '¿Está seguro de que desea eliminar permanentemente esta canción del disco?',
    );
    return '$_temp0';
  }

  @override
  String get editTags => 'Editar etiquetas';

  @override
  String get musicBrainzInfo => 'Información de MusicBrainz';

  @override
  String get toggleFilter => 'Alternar filtro';

  @override
  String get searchSongHint => 'Buscar canción...';

  @override
  String get genres => 'Géneros';

  @override
  String get noTracksMatchFilter => 'Ninguna canción coincide con tu filtro';

  @override
  String discNumber(int number) {
    return 'Disco $number';
  }

  @override
  String get options => 'Opciones';

  @override
  String get trackInfo => 'Información de la canción';

  @override
  String get musicBrainzEnterArtistAlbum =>
      'Por favor ingresa un artista y álbum para autocompletar desde MusicBrainz.';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return 'No se encontró ningún lanzamiento en MusicBrainz para \"$artist - $album\".';
  }

  @override
  String get selectRelease => 'Seleccionar lanzamiento';

  @override
  String tracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    return '$_temp0';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return 'No se encontraron canciones en MusicBrainz para \"$artist - $album\".';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Metadatos autocompletados desde MusicBrainz ($count canciones coincidentes)',
      one:
          'Metadatos autocompletados desde MusicBrainz (1 canción coincidente)',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzConnectionError =>
      'No se puede conectar a MusicBrainz. Por favor verifica tu conexión a internet.';

  @override
  String musicBrainzFetchFailed(String error) {
    return 'Error al obtener datos de MusicBrainz: $error';
  }

  @override
  String get editTrackTags => 'Editar etiquetas de la canción';

  @override
  String editTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Editar etiquetas ($count canciones)',
      one: 'Editar etiquetas (1 canción)',
    );
    return '$_temp0';
  }

  @override
  String get autoFill => 'Autocompletar';

  @override
  String get title => 'Título';

  @override
  String get titleCannotBeEditedMulti =>
      'El título no se puede editar para varias canciones';

  @override
  String get artist => 'Artista';

  @override
  String get album => 'Álbum';

  @override
  String get trackNumberLabel => 'N.º de pista';

  @override
  String get notApplicableMultiSelect => 'N/A para selección múltiple';

  @override
  String get discNumberLabel => 'N.º de disco';

  @override
  String get genre => 'Género';

  @override
  String get explicitContent => 'Contenido explícito';

  @override
  String updatedTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Etiquetas actualizadas para $count canciones',
      one: 'Etiquetas actualizadas para 1 canción',
    );
    return '$_temp0';
  }

  @override
  String get addToQueue => 'Añadir a la cola';

  @override
  String get failedToRecognizeFileFormat =>
      'No se pudo reconocer el formato del archivo';

  @override
  String addedToQueue(String title) {
    return '\"$title\" añadida a la cola';
  }

  @override
  String get hide => 'Ocultar';

  @override
  String trackHidden(String title) {
    return '\"$title\" ocultada';
  }

  @override
  String get reorder => 'Reordenar';

  @override
  String get goToAlbum => 'Ir al álbum';

  @override
  String get goToArtist => 'Ir al artista';

  @override
  String get saveToLibrary => 'Guardar en la biblioteca';

  @override
  String get close => 'Cerrar';

  @override
  String countryLabel(String country) {
    return 'País: $country';
  }

  @override
  String get noMusicBrainzData => 'No se encontraron datos en MusicBrainz.';

  @override
  String get artistInfo => 'Información del artista';

  @override
  String get albumInfo => 'Información del álbum';

  @override
  String lengthLabel(String length) {
    return 'Duración: $length';
  }

  @override
  String releasedLabel(String date) {
    return 'Lanzamiento: $date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos añadidos a la cola de descarga',
      one: '1 archivo añadido a la cola de descarga',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => 'Desconectar';

  @override
  String get confirmDisconnectServer =>
      '¿Está seguro de que desea desconectarse de este servidor remoto?';

  @override
  String get filePickerTimeout =>
      'Se agotó el tiempo de espera del selector de archivos o no se pudo acceder a los archivos. Asegúrese de que los archivos estén guardados localmente en su dispositivo.';

  @override
  String get filePickerInaccessible =>
      'No se pudo acceder a los archivos seleccionados. Asegúrese de que los archivos estén guardados localmente en su dispositivo.';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped inaccesibles',
      one: '1 inaccesible',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importando $count archivos ($_temp0 omitidos)',
      one: 'Importando 1 archivo ($skipped inaccesible omitido)',
    );
    return '$_temp1';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importando $count archivos...',
      one: 'Importando 1 archivo...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return 'Error del selector de archivos: $error';
  }

  @override
  String get importingMusic => 'Importando música';

  @override
  String selectedCount(int count) {
    return '$count seleccionado(s)';
  }

  @override
  String get deselectAll => 'Deseleccionar todo';

  @override
  String get selectAll => 'Seleccionar todo';

  @override
  String get trash => 'Papelera';

  @override
  String get queueIsEmpty => 'La cola está vacía';

  @override
  String get playNext => 'Reproducir a continuación';

  @override
  String playingNextTrack(String title) {
    return 'Reproduciendo a continuación: $title';
  }

  @override
  String get uploadImage => 'Subir imagen';

  @override
  String get removeImage => 'Eliminar imagen';

  @override
  String get playlistImageUploaded => 'Imagen de lista subida';

  @override
  String failedToUploadImage(String error) {
    return 'Error al subir la imagen: $error';
  }

  @override
  String get playlistImageRemoved => 'Imagen de lista eliminada';

  @override
  String failedToRemoveImage(String error) {
    return 'Error al eliminar la imagen: $error';
  }

  @override
  String get coverImage => 'Imagen de portada';

  @override
  String get remove => 'Eliminar';

  @override
  String get containerBgImage => 'Imagen de fondo';

  @override
  String get reorderPlaylist => 'Reordenar lista';

  @override
  String get noTracksInPlaylist => 'No hay canciones en la lista';

  @override
  String addedTracksToPlaylist(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones añadidas a $name',
      one: '1 canción añadida a $name',
    );
    return '$_temp0';
  }

  @override
  String get noActiveDownloads => 'Sin descargas activas';

  @override
  String get noQueuedDownloads => 'Sin descargas en cola';

  @override
  String get waitingInQueue => 'Esperando en cola...';

  @override
  String get noCompletedDownloads => 'Sin descargas completadas';

  @override
  String get completedTapToPlay => 'Completado · Tocar para reproducir';

  @override
  String playingFile(String fileName) {
    return 'Reproduciendo $fileName';
  }

  @override
  String get songFileNotFound =>
      'Archivo de canción no encontrado en la biblioteca';

  @override
  String get importingMedia => 'Importando archivos...';

  @override
  String get importFiles => 'Importar archivos';

  @override
  String queuedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones en cola',
      one: '1 canción en cola',
    );
    return '$_temp0';
  }

  @override
  String trashedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones movidas a la papelera',
      one: '1 canción movida a la papelera',
    );
    return '$_temp0';
  }

  @override
  String deletedTracksFromDisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones eliminadas del disco',
      one: '1 canción eliminada del disco',
    );
    return '$_temp0';
  }

  @override
  String get searchArtistHint => 'Buscar artista...';

  @override
  String get noArtistsMatchFilter => 'Ningún artista coincide con el filtro';

  @override
  String get noAlbumsMatchFilter => 'Ningún álbum coincide con el filtro';

  @override
  String get editArtistInfo => 'Editar información del artista';

  @override
  String get biography => 'Biografía';

  @override
  String get profilePicture => 'Foto de perfil';

  @override
  String get change => 'Cambiar';

  @override
  String get setCover => 'Establecer portada';

  @override
  String get setBackground => 'Establecer fondo';

  @override
  String get suggestedBandcampSquare =>
      'Fotos sugeridas de Bandcamp (Cuadradas primero)';

  @override
  String get suggestedBandcampRect =>
      'Fotos sugeridas de Bandcamp (Rectangulares primero)';

  @override
  String get suggestedPhotos => 'Fotos sugeridas';

  @override
  String artistImageUploaded(String artist) {
    return 'Imagen de artista subida con éxito para $artist';
  }

  @override
  String artistImageRemoved(String artist) {
    return 'Imagen de artista eliminada para $artist';
  }

  @override
  String get queueArtist => 'Añadir artista a la cola';

  @override
  String get uploadArtistImage => 'Subir imagen de artista';

  @override
  String get removeArtistImage => 'Eliminar imagen de artista';

  @override
  String get changeLinkedWebsite => 'Cambiar sitio web vinculado';

  @override
  String get linkArtistWebsite => 'Vincular sitio web del artista';

  @override
  String get refreshArtistInfo => 'Actualizar información del artista';

  @override
  String get select => 'Seleccionar';

  @override
  String get trashTracks => 'Mover canciones a la papelera';

  @override
  String linkArtistTitle(String artist) {
    return 'Vincular $artist';
  }

  @override
  String get linkArtistPrompt =>
      'Ingrese una URL/MBID de MusicBrainz o URL de Bandcamp para vincular con este artista:';

  @override
  String get urlOrMbidLabel => 'URL o MBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... o MBID o URL de Bandcamp';

  @override
  String get linkingArtistInfo =>
      'Viculando y obteniendo información del artista...';

  @override
  String errorLinkingArtist(String error) {
    return 'Error al vincular el artista: $error';
  }

  @override
  String get successfullyLinkedArtist => 'Artista vinculado con éxito';

  @override
  String get link => 'Vincular';

  @override
  String get refreshingArtistInfo => 'Actualizando información del artista...';

  @override
  String errorRefreshingArtist(String error) {
    return 'Error al actualizar la información del artista: $error';
  }

  @override
  String get successfullyRefreshedArtist =>
      'Información del artista actualizada con éxito';

  @override
  String get importCompleted => 'Importación completada con éxito';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · Descargando';
  }

  @override
  String get newestAdded => 'Más recientes';

  @override
  String get oldestAdded => 'Más antiguos';

  @override
  String get sortPlaylist => 'Ordenar playlist';

  @override
  String votes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Votos',
      one: 'Voto',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzReturnedMultipleGenres =>
      'MusicBrainz ha devuelto varios géneros. Selecciona un género principal para las etiquetas de la pista:';

  @override
  String get apply => 'Aplicar';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portadas',
      one: '1 portada',
    );
    return '$_temp0';
  }

  @override
  String get allTags => 'Todas las etiquetas';

  @override
  String get addTag => 'Añadir etiqueta';

  @override
  String get tagName => 'Nombre de la etiqueta';

  @override
  String get tagHint => 'p. ej. COMMENT';

  @override
  String get value => 'Valor';

  @override
  String get savedLocally => 'Guardado en el dispositivo';

  @override
  String get remoteLocation => 'Almacenado en servidor remoto';

  @override
  String get addToLibrary => 'Añadir a la biblioteca';

  @override
  String get addedToLibrary => 'Añadido a la biblioteca';

  @override
  String get queued => 'En cola';

  @override
  String get noDownloads => 'No hay descargas';

  @override
  String get currentDirectory => 'Directorio actual';

  @override
  String get crashReporting => 'Informe de errores';

  @override
  String get crashReportingSubtitle =>
      'Envíe informes de errores anónimos para ayudar a solucionarlos. No se registra ninguna identidad.';

  @override
  String get crashReportingDialogMessage =>
      'Ayúdenos a mejorar Ember Audio compartiendo informes de fallos anónimos. No se registran datos personales. Puede cambiar esto en Ajustes.';

  @override
  String get decline => 'Rechazar';

  @override
  String get accept => 'Aceptar';

  @override
  String get cropPositionProfilePicture => 'Posicionar foto de perfil';

  @override
  String get cropPositionImage => 'Posicionar imagen';

  @override
  String get cropPositionContainerBackground => 'Posicionar fondo';

  @override
  String get customTag => 'Etiqueta personalizada';

  @override
  String get removeTag => 'Eliminar etiqueta';

  @override
  String get playlistDescription => 'Descripción';

  @override
  String get statusRunning => 'En ejecución';

  @override
  String get statusQueued => 'En cola';

  @override
  String get statusFailed => 'Error';

  @override
  String get statusCompleted => 'Completado';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => 'Modo de color';

  @override
  String get layoutMode => 'Modo de diseño';

  @override
  String get layoutList => 'Diseño de lista';

  @override
  String get layoutTile => 'Diseño de mosaicos';

  @override
  String get density => 'Densidad';

  @override
  String get densitySpacious => 'Espacioso';

  @override
  String get densitySpaciousSubtitle =>
      'Bastante espacio entre elementos. Ideal para pantallas grandes.';

  @override
  String get densityNormal => 'Normal';

  @override
  String get densityNormalSubtitle =>
      'Entradas, iconos y texto con espacio suficiente. Ideal para pantallas medianas.';

  @override
  String get densityCompact => 'Compacto';

  @override
  String get densityCompactSubtitle =>
      'Muy poco espacio entre elementos. Las portadas no se mostrarán en listas. Ideal para pantallas pequeñas.';

  @override
  String get privacyAndDiagnostics => 'Privacidad y diagnóstico';

  @override
  String get welcomeBack => 'Bienvenido de nuevo.';

  @override
  String get splashWarmingUp =>
      'Por favor espere mientras la aplicación se inicia...';

  @override
  String get highQualityAudio => 'Audio de alta calidad';

  @override
  String get errorUnexpected => 'Error inesperado';

  @override
  String get errorDatabase => 'Error de base de datos';

  @override
  String get errorFile => 'Error de archivo';

  @override
  String get errorNetwork => 'Error de red';

  @override
  String get errorRemote => 'Error remoto';

  @override
  String get errorPlayback => 'Error de reproducción';

  @override
  String get errorValidation => 'Error de validación';

  @override
  String get errorNotFound => 'No encontrado';

  @override
  String get sort => 'Ordenar';

  @override
  String get privacyPolicyTitle => 'Política de privacidad y derechos de datos';

  @override
  String get privacyPolicySubtitle =>
      'Ver información sobre RGPD, CCPA y derechos de datos';

  @override
  String get privacyPolicyOfflineTitle => 'Su privacidad y diseño offline';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audio está diseñado como un reproductor de música sin conexión. Su biblioteca, recuentos de reproducción, listas y ajustes se almacenan localmente en su dispositivo en una base de datos SQLite encriptada.';

  @override
  String get privacyPolicyGdprTitle => 'Cumplimiento de RGPD y CCPA';

  @override
  String get privacyPolicyGdprBody =>
      '• Propiedad de datos: No vendemos, alquilamos ni monetizamos datos de usuarios.\n• Telemetría e informes de fallos: El envío de informes mediante Firebase Crashlytics es estrictamente opcional. Puede cambiar esta preferencia en Ajustes > Privacidad y diagnóstico.\n• Derecho de supresión: Borrar los datos locales de la aplicación elimina inmediatamente los archivos multimedia y datos almacenados de su dispositivo, mientras que \"Borrar caché de descargas\" en Ajustes elimina los registros de archivos descargados de la base de datos.';

  @override
  String get privacyPolicySafeHarborTitle =>
      'Protección de derechos de autor y términos remotos';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audio es una herramienta cliente de reproducción. Las funciones de conexión remota (SFTP, Subsonic, Plex) están diseñadas exclusivamente para transmitir y gestionar sus servidores domésticos privados (NAS) y bibliotecas adquiridas legalmente. Ember Audio no aloja, indexa ni distribuye contenido protegido por derechos de autor.';

  @override
  String get privacyPolicyThirdPartyTitle =>
      'Servicios de terceros y metadatos';

  @override
  String get privacyPolicyThirdPartyBody =>
      'Las consultas de metadatos de artistas y álbumes se procesan a través de API REST públicas autorizadas (MusicBrainz y Cover Art Archive). Las marcas registradas y los datos abiertos de MetaBrainz Foundation se acreditan bajo licencias CC0 / Creative Commons.';

  @override
  String get aboutAndLegalTitle => 'Acerca de Ember y marcas registradas';

  @override
  String get aboutAndLegalSubtitle =>
      'Créditos de datos, avisos de marcas y licencias de código abierto';

  @override
  String get aboutMetadataCreditsTitle => 'Metadatos de música y créditos';

  @override
  String get aboutMetadataCreditsBody =>
      'Metadatos de artistas, álbumes y canciones proporcionados por MusicBrainz / MetaBrainz Foundation bajo licencias Creative Commons CC0.';

  @override
  String get aboutTrademarkNoticesTitle => 'Avisos de marcas registradas';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlay es una marca comercial de Apple Inc., registrada en EE. UU. y otros países.\n• Android Auto es una marca comercial de Google LLC.\n• MusicBrainz y MetaBrainz son marcas registradas de MetaBrainz Foundation Inc.\n• FFmpeg es una marca comercial de Fabrice Bellard, creador del proyecto FFmpeg.';

  @override
  String get openSourceLicenses => 'Licencias de código abierto';

  @override
  String get remoteServerNotice =>
      'Aviso: Las conexiones remotas (SFTP, Subsonic, Plex) están destinadas exclusivamente a la transmisión desde sus servidores domésticos privados (NAS) y bibliotecas autorizadas.';

  @override
  String get importTracksPromptTitle => '¿Importar canciones a la biblioteca?';

  @override
  String get importTracksPromptBody =>
      '¿Desea importar todas las canciones encontradas de este servidor remoto a su biblioteca?';

  @override
  String get importTracksButton => 'Importar canciones';

  @override
  String get importTracksNotNow => 'Ahora no';

  @override
  String get importFoundTracks => 'Importar canciones encontradas';

  @override
  String tracksImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones importadas con éxito',
      one: '1 canción importada con éxito',
    );
    return '$_temp0';
  }

  @override
  String get remoteImports => 'Importaciones';

  @override
  String get noImports => 'Aún no hay importaciones';

  @override
  String get clearImportHistory => 'Borrar historial de importaciones';

  @override
  String importProgress(int processed, int total) {
    return '$processed de $total canciones importadas';
  }

  @override
  String get importingServer => 'Indexando servidor...';

  @override
  String importErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errores',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String get viewImportProgress => 'Ver progreso';

  @override
  String importStarted(String serverName) {
    return 'Importación iniciada para $serverName';
  }

  @override
  String get resumeImport => 'Reanudar importación';

  @override
  String get importCancelled => 'Importación cancelada';

  @override
  String get skippingExistingTracks => 'Omitiendo canciones ya importadas...';

  @override
  String get unsubscribePodcast => 'Cancelar suscripción al podcast';

  @override
  String confirmUnsubscribePodcast(String title) {
    return '¿Seguro que quieres cancelar la suscripción a \"$title\"?';
  }

  @override
  String get unsubscribe => 'Cancelar suscripción';

  @override
  String get deleteDownload => 'Eliminar descarga';

  @override
  String get markAsPlayed => 'Marcar como reproducido';

  @override
  String get unhide => 'Mostrar';

  @override
  String get unsubscribeRssFeed => 'Cancelar suscripción a feed RSS';

  @override
  String get sortEpisodes => 'Ordenar episodios';

  @override
  String get sortNewestFirst => 'Más recientes primero';

  @override
  String get sortOldestFirst => 'Más antiguos primero';

  @override
  String get noEpisodesInFeed =>
      'No se encontraron episodios en este feed RSS.';

  @override
  String get addRssPodcastFeed => 'Añadir feed de podcast RSS';

  @override
  String get enterRssFeedUrlDescription =>
      'Introduce una URL de feed RSS para suscribirte a un canal de podcasts:';

  @override
  String get feedUrl => 'URL del feed';

  @override
  String get orPickPopularFeed => 'O elige un feed popular:';

  @override
  String get subscribe => 'Suscribirse';

  @override
  String get playLatestEpisode => 'Reproducir último episodio';

  @override
  String get addRssFeed => 'Añadir feed RSS';

  @override
  String get noRssFeedsSubscribed => 'Sin feeds RSS suscritos';

  @override
  String get subscribeRssFeedsDescription =>
      'Suscríbete a feeds RSS de podcasts para reproducir episodios directamente en Ember Audio.';

  @override
  String get subscribedPodcasts => 'Podcasts suscritos';

  @override
  String subscribedPodcastsCount(int count) {
    return 'Podcasts suscritos ($count)';
  }

  @override
  String get refreshAllFeeds => 'Actualizar todos los feeds';

  @override
  String get podcast => 'Pódcast';

  @override
  String episodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodios',
      one: '1 episodio',
    );
    return '$_temp0';
  }

  @override
  String get episodes => 'Episodios';

  @override
  String get rssCheckNewEpisodes => 'Buscar nuevos episodios en segundo plano';

  @override
  String get rssCheckNewEpisodesDesc =>
      'Comprobar periódicamente los feeds suscritos en segundo plano para ver si hay nuevos episodios';

  @override
  String get rssCheckFrequency => 'Frecuencia de comprobación';

  @override
  String get rssCheckFrequencyDesc =>
      'Con qué frecuencia buscar nuevos episodios en segundo plano';

  @override
  String get rssInterval15Min => '15 min';

  @override
  String get rssInterval30Min => '30 min';

  @override
  String get rssInterval1Hour => '1 hora';

  @override
  String get rssInterval4Hours => '4 horas';

  @override
  String get rssInterval6Hours => '6 horas';

  @override
  String get rssInterval12Hours => '12 horas';

  @override
  String get rssIntervalOncePerDay => 'Una vez al día';

  @override
  String get rssShowNotification => 'Mostrar notificación de nuevos episodios';

  @override
  String get rssShowNotificationDesc =>
      'Notificar cuando se publique un nuevo episodio en un feed suscrito';

  @override
  String get rssAutoDownload => 'Descargar automáticamente nuevos episodios';

  @override
  String get rssAutoDownloadDesc =>
      'Descargar archivos de audio de nuevos episodios cuando se encuentren en feeds suscritos';

  @override
  String get deleteCompletedPodcastDownloads =>
      'Eliminar episodios de podcasts completados';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      'Elimina los archivos de audio del dispositivo una vez reproducidos; los episodios seguirán en el feed para streaming.';

  @override
  String get lyrics => 'Letra';

  @override
  String get lyricsSynced => 'Sincronizada';

  @override
  String get lyricsUnsynced => 'No sincronizada';

  @override
  String get noLyricsFound => 'No se encontró la letra';

  @override
  String get selectLrcFile => 'Seleccionar archivo .lrc';

  @override
  String get backToPlayer => 'Volver al reproductor';

  @override
  String get setLyricsManually => 'Establecer letra manualmente';

  @override
  String get setLyricsFile =>
      'Establecer archivo de letra (Sincronizada/No sincronizada *.lrc)';

  @override
  String get lyricsFileLoadedSuccess =>
      'Archivo de letra cargado correctamente';

  @override
  String failedToLoadLyrics(String error) {
    return 'Error al cargar la letra: $error';
  }

  @override
  String get assignLyricsToTrack => 'Asignar letra a la pista';

  @override
  String get searchTracksHint => 'Buscar pistas...';

  @override
  String lyricsAssignedToTrack(String title) {
    return 'Letra asignada a \"$title\"';
  }

  @override
  String failedToAssignLyrics(String error) {
    return 'Error al asignar la letra: $error';
  }

  @override
  String failedToLoadTracks(String error) {
    return 'Error al cargar las pistas: $error';
  }

  @override
  String get unexpectedErrorOccurred => 'Ocurrió un error inesperado';

  @override
  String get lyricsSavedSuccess => 'Letra guardada correctamente';

  @override
  String failedToSaveLyrics(String error) {
    return 'Error al guardar la letra: $error';
  }

  @override
  String editLyricsTitle(String title) {
    return 'Editar letra - $title';
  }

  @override
  String get addLyricLine => 'Añadir línea de letra';

  @override
  String get saveLyrics => 'Guardar letra';

  @override
  String get setCurrentScrubberTime =>
      'Establecer tiempo actual del reproductor';

  @override
  String get lyricLineTextHint => 'Texto de la línea de letra...';

  @override
  String get deleteLine => 'Eliminar línea';

  @override
  String get notAvailableOffline => 'No disponible sin conexión';

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas',
      one: '1 pista',
    );
    return '$_temp0';
  }

  @override
  String get selectTrackToAssignLyrics =>
      'Selecciona una pista para asignar esta letra';

  @override
  String get justNow => 'Justo ahora';

  @override
  String minutesAgo(int count) {
    return 'hace $count min';
  }

  @override
  String hoursAgo(int count) {
    return 'hace $count h';
  }

  @override
  String get yesterday => 'Ayer';

  @override
  String get offloadUnusedDownloads => 'Descargar archivos no escuchados';

  @override
  String get offloadUnusedDownloadsSubtitle =>
      'Descargar canciones y podcasts si no se han escuchado en un tiempo';

  @override
  String get libraryGrouping => 'Agrupación de la biblioteca';

  @override
  String get libraryGroupingSubtitle =>
      'Agrupar artistas en la biblioteca por artista de la pista o artista del álbum';

  @override
  String get libraryGroupArtist => 'Artista';

  @override
  String get libraryGroupAlbumArtist => 'Artista del álbum';

  @override
  String get offloadNever => 'Nunca';

  @override
  String get offload1Week => '1 semana';

  @override
  String get offload1Month => '1 mes';

  @override
  String get offload6Months => '6 meses';

  @override
  String get offload1Year => '1+ años';

  @override
  String get viewTrash => 'Ver papelera';

  @override
  String get viewTrashSubtitle =>
      'Ver y gestionar pistas marcadas para eliminar';

  @override
  String get restore => 'Restaurar';

  @override
  String get restoreTracks => 'Restaurar pistas';

  @override
  String restoredTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas',
      one: '1 pista',
    );
    return 'Se restauraron $_temp0';
  }

  @override
  String get deletePermanently => 'Eliminar permanentemente';

  @override
  String get trashEmpty => 'La papelera está vacía';

  @override
  String get trashEmptySubtitle =>
      'Las pistas marcadas para la papelera aparecerán aquí durante 7 días antes de eliminarse permanentemente';

  @override
  String trashDaysRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count días',
      one: 'Queda 1 día',
    );
    return '$_temp0';
  }

  @override
  String trashHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count horas',
      one: 'Queda 1 hora',
    );
    return '$_temp0';
  }

  @override
  String trashMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count minutos',
      one: 'Queda 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get trashDeletingSoon => 'Eliminando pronto';

  @override
  String get showcaseSkip => 'Omitir';

  @override
  String get showcaseNext => 'Siguiente';

  @override
  String get showcaseLibraryTabsDesc =>
      'Cambia entre vistas de Canciones, Álbumes, Artistas y Géneros.';

  @override
  String get showcaseFilterDesc =>
      'Filtra la biblioteca por título de álbum, artista o etiquetas.';

  @override
  String get showcaseLibraryMixtapeDesc =>
      'Inicia o únete a una sesión colaborativa de Mixtape para sincronizar la reproducción con amigos.';

  @override
  String get showcaseImportMediaDesc =>
      'Escanea carpetas del dispositivo o servidores remotos para añadir canciones.';

  @override
  String get showcaseSearchDesc =>
      'Busca canciones, álbumes y artistas en toda tu colección de música.';

  @override
  String get showcaseArtistHeaderDesc =>
      'Reproduce todas las canciones del artista, mezcla la discografía o edita los detalles.';

  @override
  String get showcaseArtistAlbumsFilterDesc =>
      'Filtra rápidamente la lista de álbumes del artista.';

  @override
  String get showcaseAlbumHeaderDesc =>
      'Reproduce todas las pistas del álbum, mezcla o edita las etiquetas de metadatos.';

  @override
  String get showcaseAlbumTracksFilterDesc =>
      'Filtra rápidamente las pistas dentro de este álbum.';

  @override
  String get showcaseTrashDesc =>
      'Selecciona canciones en la papelera para restaurarlas o eliminarlas definitivamente.';

  @override
  String get showcasePlaylistsAddDesc =>
      'Crea listas estándar o inteligentes según el estado de ánimo generadas por IA.';

  @override
  String get showcasePlaylistHeaderDesc =>
      'Reproduce, mezcla, renombra o exporta tu lista de reproducción.';

  @override
  String get showcasePlaylistFilterDesc =>
      'Busca y reordena pistas dentro de esta lista de reproducción.';

  @override
  String get showcaseNowPlayingScrubberDesc =>
      'Desplaza la posición de reproducción y consulta el progreso de la duración.';

  @override
  String get showcaseNowPlayingControlsDesc =>
      'Reproduce, pausa, salta canciones y activa los modos aleatorio o repetición.';

  @override
  String get showcaseNowPlayingQueueDesc =>
      'Abre la cola de reproducción para ver, reordenar y gestionar las próximas pistas.';

  @override
  String get showcaseNowPlayingLyricsDesc =>
      'Alterna la vista de letras sincronizadas de canciones o consulta las notas del episodio.';

  @override
  String get showcaseNowPlayingSleepTimerDesc =>
      'Programa un temporizador de apagado para pausar la reproducción tras un tiempo o al final de la pista.';

  @override
  String get showcaseLrcTrackPickerDesc =>
      'Busca una pista de la biblioteca para vincular este archivo de letras LRC.';

  @override
  String get showcaseLyricsSaveDesc =>
      'Guarda las marcas de tiempo LRC sincronizadas en las etiquetas de audio o archivo.';

  @override
  String get showcaseLyricsWaveformDesc =>
      'Navega por la forma de onda de audio para ajustar con precisión la marca de tiempo.';

  @override
  String get showcaseLyricsLinesDesc =>
      'Toca las líneas para sincronizar las letras con la reproducción en tiempo real.';

  @override
  String get showcaseRemoteAddServerDesc =>
      'Añade nuevos servidores de streaming remoto WebDAV, Subsonic o Plex.';

  @override
  String get showcaseRemoteServersDesc =>
      'Explora bibliotecas remotas, transmite audio o descarga pistas sin conexión.';

  @override
  String get showcaseRemoteServerTypeDesc =>
      'Selecciona el protocolo del servidor: SFTP para acceso directo por SSH, Subsonic o Plex.';

  @override
  String get showcaseRemoteBrowsePathDesc =>
      'Ruta del directorio remoto actual y nombre del servidor.';

  @override
  String get showcaseRemoteBrowseActionsDesc =>
      'Importa archivos de audio remotos a la biblioteca o consulta las descargas activas.';

  @override
  String get showcaseRemoteDownloadsDesc =>
      'Supervisa las descargas remotas activas, en cola, fallidas y completadas.';

  @override
  String get showcaseRemoteImportsDesc =>
      'Sigue el progreso de sincronización, extracción de metadatos e indexación remota.';

  @override
  String get showcaseRssFeedHeaderDesc =>
      'Consulta detalles del podcast, reproduce el último episodio o actualiza metadatos.';

  @override
  String get showcaseRssFeedSearchDesc =>
      'Busca entre los títulos de los episodios y ordena por fecha de lanzamiento.';

  @override
  String get showcaseAppearanceThemeDesc =>
      'Elige entre tema dinámico del sistema, modo claro o modo oscuro.';

  @override
  String get showcaseAppearanceLayoutDesc =>
      'Alterna entre la vista compacta de lista y la vista de mosaicos.';

  @override
  String get showcaseColorSchemeDesc =>
      'Elige una paleta de colores para todos los botones, controles y destacados en Ember Audio.';

  @override
  String get showcaseVisualizerStyleDesc =>
      'Selecciona estilos del visualizador de audio: barras, forma de onda, circular o barras de portada.';

  @override
  String get showcasePlaybackQualityDesc =>
      'Configura la calidad de transmisión predeterminada para reproducción remota.';

  @override
  String get showcasePlaybackBehaviorDesc =>
      'Activa la restauración de posición de reproducción y transiciones entre canciones.';

  @override
  String get showcaseDownloadsQualityDesc =>
      'Selecciona el formato y la calidad de audio para almacenamiento local.';

  @override
  String get showcaseDownloadsConcurrencyDesc =>
      'Limita las descargas paralelas para equilibrar ancho de banda y batería.';

  @override
  String get showcaseRssAutoCheckDesc =>
      'Comprueba automáticamente nuevos episodios de podcasts en segundo plano.';

  @override
  String get showcaseRssAutoDownloadDesc =>
      'Descarga automáticamente nuevos episodios en el almacenamiento local al publicarse.';

  @override
  String get showcaseOffloadDownloadsDesc =>
      'Elimina automáticamente descargas no escuchadas tras un tiempo para liberar espacio.';

  @override
  String get showcaseTrashBinDesc =>
      'Gestiona canciones eliminadas, restaura pistas o vacía la papelera permanentemente.';

  @override
  String get showcaseCrashReportingDesc =>
      'Activa o desactiva los informes de errores anónimos y diagnóstico.';

  @override
  String get showcaseMixtapeHostDesc =>
      'Organiza una sesión colaborativa para transmitir música y sincronizar la reproducción con amigos.';

  @override
  String get showcaseMixtapeJoinDesc =>
      'Únete a una sesión activa de Mixtape mediante un código PIN de 6 dígitos o un código QR para escuchar juntos en tiempo real.';

  @override
  String get showcaseEqualizerEnableDesc =>
      'Activa o desactiva la ecualización personalizada y el procesamiento de audio DSP.';

  @override
  String get showcaseEqualizerPresetsDesc =>
      'Elige entre perfiles de sonido ajustados como Bass Boost, Vocal o Rock, o guarda tu propio ajuste.';

  @override
  String get showcaseEqualizerBandsDesc =>
      'Ajusta con precisión los controles deslizantes de frecuencias para moldear el sonido a tu gusto.';

  @override
  String get showcaseScrobblingLastFmDesc =>
      'Conecta tu cuenta de Last.fm para registrar automáticamente lo que escuchas y sincronizar tu historial.';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      'Introduce tu token de usuario de ListenBrainz para enviar datos abiertos de escucha y descubrir estadísticas.';

  @override
  String get showcaseNowPlayingSpeedDesc =>
      'Ajusta la velocidad de reproducción de audio desde 0.5x hasta 2.0x.';

  @override
  String get showcaseAppearanceDensityDesc =>
      'Configura la densidad de información y el espaciado visual en listas y controles.';

  @override
  String get showcasePlaybackCrossfadeDesc =>
      'Activa transiciones suaves con fundido entre pistas consecutivas.';

  @override
  String get showcasePlaybackNormalizeDesc =>
      'Equilibra automáticamente el volumen para evitar cambios bruscos entre álbumes.';

  @override
  String get showcasePlaybackMoodPlaylistDesc =>
      'Actualiza automáticamente las listas inteligentes por estado de ánimo según evolucionan tus hábitos.';

  @override
  String get showcasePlaybackOfflineOnlyDesc =>
      'Limita la reproducción a las pistas descargadas en local cuando no haya conexión Wi-Fi.';

  @override
  String get showcasePlaybackEqualizerDesc =>
      'Abre el ecualizador gráfico para ajustar frecuencias, perfiles de sonido y refuerzo de graves.';

  @override
  String get showcaseDownloadsWifiOnlyDesc =>
      'Evita el consumo de datos móviles permitiendo descargas y actualizaciones solo por Wi-Fi.';

  @override
  String get showcaseDownloadsNotificationsDesc =>
      'Recibe notificaciones o actividades en vivo con el progreso de tus descargas.';

  @override
  String get showcaseDownloadsIncompatibleDesc =>
      'Oculta automáticamente los archivos no compatibles con el reproductor al explorar servidores.';

  @override
  String get showcaseDownloadsDeleteCompletedDesc =>
      'Elimina automáticamente los episodios de pódcast descargados una vez finalizados.';

  @override
  String get showcaseDownloadsClearCacheDesc =>
      'Limpia las descargas de audio y la caché para liberar espacio de almacenamiento.';

  @override
  String get showcaseRssFrequencyDesc =>
      'Elige la frecuencia con la que la app busca nuevos episodios en tus pódcasts.';

  @override
  String get showcaseRssNotificationDesc =>
      'Recibe notificaciones del sistema en cuanto haya nuevos episodios disponibles.';

  @override
  String get showcaseLibraryGroupingDesc =>
      'Selecciona si los artistas se agrupan principalmente por artista de la pista o del álbum.';

  @override
  String get showcaseRegenerateThumbnailsDesc =>
      'Regenera todas las miniaturas de portadas para mejorar el rendimiento de la biblioteca.';

  @override
  String get showcasePrivacyPolicyDesc =>
      'Consulta nuestra política de privacidad transparente y la protección de tus datos.';

  @override
  String get showcaseTermsOfUseDesc =>
      'Consulta el Contrato de licencia para el usuario final (EULA) estándar de Apple y los términos legales.';

  @override
  String get showcaseAboutLegalDesc =>
      'Consulta la versión de la app, licencias de código abierto y avisos legales.';

  @override
  String get showcaseExportDiagnosticsDesc =>
      'Genera y exporta informes de diagnóstico y estado del dispositivo para resolver incidencias.';

  @override
  String get showcaseResetToursDesc =>
      'Restablece todos los recorridos guiados para volver a ver las guías de funciones.';

  @override
  String get showcaseScrobblePrefsDesc =>
      'Gestiona las preferencias de scrobbling en pódcasts y restringe el envío a conexiones Wi-Fi.';

  @override
  String get showcaseScrobbleQueueDesc =>
      'Consulta los scrobbles pendientes en cola y sincronízalos de inmediato.';

  @override
  String get showcaseEqualizerToneDesc =>
      'Potencia los graves o realza los agudos con controles deslizantes dedicados.';

  @override
  String get showcaseMiniPlayerFavoriteDesc =>
      'Toca el icono del corazón para añadir o quitar rápidamente esta pista de tus favoritos.';

  @override
  String get showcaseAlbumFavoriteDesc =>
      'Toca el icono del corazón para añadir o quitar rápidamente este álbum de tus favoritos.';

  @override
  String get resetFeatureTours => 'Restablecer guías de funciones';

  @override
  String get resetFeatureToursSubtitle =>
      'Volver a activar las guías interactivas en todas las pantallas';

  @override
  String get featureToursResetSuccess =>
      'Guías de funciones restablecidas. Se mostrarán de nuevo en cada página.';

  @override
  String get pauseEpisode => 'Pausar episodio';

  @override
  String noEpisodesMatching(String query) {
    return 'No hay episodios que coincidan con \"$query\"';
  }

  @override
  String podcastEpisodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodios',
      one: '1 episodio',
    );
    return '$_temp0';
  }

  @override
  String get pullDownToRefreshFeed =>
      'Desliza hacia abajo para actualizar el feed';

  @override
  String get episodeDescription => 'Descripción del episodio';

  @override
  String get noDescriptionAvailable =>
      'No hay descripción disponible para este episodio.';

  @override
  String get enableNotifications => 'Activar notificaciones';

  @override
  String get disableNotifications => 'Desactivar notificaciones';

  @override
  String get enableAutoDownload => 'Activar descarga automática';

  @override
  String get disableAutoDownload => 'Desactivar descarga automática';

  @override
  String get viewDescription => 'Ver descripción';

  @override
  String get viewDownloaded => 'Ver descargados';

  @override
  String get viewAll => 'Ver todos';

  @override
  String get downloaded => 'Descargado';

  @override
  String get noDownloadedEpisodes => 'No hay episodios descargados';

  @override
  String get proUnlockedTitle =>
      '🔥 ¡Te damos la bienvenida a Ember Pro! Cloud Mixtapes desbloqueado.';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated =>
      'Todas las funciones premium ya están desbloqueadas. ¡Juega con tus amigos en la nube!';

  @override
  String get proPaywallHeadline =>
      'Organiza Cloud Mixtapes\ndesde cualquier lugar';

  @override
  String get proPaywallSubheadline =>
      'Escucha junto a tus amigos a través de distintas redes Wi-Fi y móviles sin configuración.';

  @override
  String get proFeatureCrossNetworkRelayTitle => 'Retransmisión entre redes';

  @override
  String get proFeatureCrossNetworkRelayDesc =>
      'Los invitados se unen al instante con un código de 6 letras desde cualquier red.';

  @override
  String get proFeatureSyncPlaybackTitle =>
      'Reproducción sincronizada sub-50 ms';

  @override
  String get proFeatureSyncPlaybackDesc =>
      'Impulsado por Cloudflare Durable Objects para colas y votaciones sin retardo.';

  @override
  String get proFeatureArtworkStreamingTitle =>
      'Transmisión de portadas en vivo';

  @override
  String get proFeatureArtworkStreamingDesc =>
      'Codifica y entrega automáticamente miniaturas de alta resolución a los invitados.';

  @override
  String get proFeatureUnlimitedFriendsTitle => 'Amigos ilimitados';

  @override
  String get proFeatureUnlimitedFriendsDesc =>
      'Solo el anfitrión necesita Pro: todos tus amigos se unen gratis.';

  @override
  String get proPlanAnnual => 'Anual';

  @override
  String get proPlanAnnualBadge => 'MEJOR VALOR • AHORRA 68%';

  @override
  String get proPlanMonthly => 'Mensual';

  @override
  String get proPlanMonthlyBadge => 'AHORRA 30%';

  @override
  String get proPlanWeekly => 'Semanal';

  @override
  String get proPlanWeeklySubtitle => 'Flexible, cancela en cualquier momento';

  @override
  String get proConnectingToStore =>
      'Conectando con la tienda... (Configura StoreKit IAP en App Store Connect)';

  @override
  String get proContinueButton => 'Continuar con Ember Pro';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get notNow => 'Ahora no';

  @override
  String get proSubscriptionDisclaimer =>
      'La suscripción se renueva automáticamente. Cancela en cualquier momento en los ajustes de Apple App Store o Google Play.';

  @override
  String get termsOfUseEula => 'Condiciones de uso (EULA)';

  @override
  String get cloudRelayServer => 'Servidor de retransmisión en la nube';

  @override
  String get cloudRelayServerNotice =>
      'El servidor oficial (api.emberaud.io) requiere suscripción a Ember Pro. Si clonaste el repositorio y desplegaste tu servidor en Cloudflare o un VPS, escribe aquí tu dominio para alojar gratis.';

  @override
  String get customServerDomain => 'Dominio de servidor personalizado';

  @override
  String get customServerDomainHint => 'ej. mixtape.tudominio.com';

  @override
  String get resetToDefault => 'Restablecer por defecto';

  @override
  String get mixtapeSessions => 'Sesiones Mixtape';

  @override
  String get collaborativeListening => 'Escucha colaborativa';

  @override
  String get collaborativeListeningSubtitle =>
      'Comparte música por la nube o Wi-Fi local sin necesidad de cuentas.';

  @override
  String get startMixtape => 'Iniciar una Mixtape';

  @override
  String get startMixtapeSubtitle =>
      'Aloja la reproducción y permite a tus amigos poner canciones y votar';

  @override
  String get hostDisplayName => 'Nombre del anfitrión';

  @override
  String get hostDisplayNameHint => 'ej. Alex';

  @override
  String get cloud => 'Nube';

  @override
  String get selfHostedBadge => 'AUTOHOSPEDADO';

  @override
  String get localWiFi => 'Wi-Fi local';

  @override
  String get startMixtapeButton => 'Iniciar Mixtape';

  @override
  String get joinMixtape => 'Unirse a una Mixtape';

  @override
  String get joinMixtapeSubtitle =>
      'Conéctate a una sesión cercana o introduce un PIN';

  @override
  String get findAndJoinSessions => 'Buscar y unirse a sesiones';

  @override
  String addedToMixtapeTrack(String title) {
    return 'Añadida a Mixtape: $title';
  }

  @override
  String get typeAboveToSearchHost =>
      'Escribe arriba para buscar en la biblioteca del anfitrión';

  @override
  String noTracksFoundMatching(String query) {
    return 'No se encontraron canciones que coincidan con \"$query\"';
  }

  @override
  String get changeYourNickname => 'Cambiar tu apodo';

  @override
  String get nickname => 'Apodo';

  @override
  String get enterYourNickname => 'Introduce tu apodo';

  @override
  String get mixtapeSession => 'Sesión Mixtape';

  @override
  String get notConnectedToMixtape => 'No conectado a una sesión Mixtape';

  @override
  String hostMixtapeTitle(String nickname) {
    return 'Mixtape de $nickname';
  }

  @override
  String get searchHostLibraryAndAdd =>
      'Buscar en biblioteca del anfitrión y añadir canciones';

  @override
  String get nowPlayingOnHost => 'REPRODUCIENDO EN EL ANFITRIÓN';

  @override
  String get noTrackPlaying => 'Sin pista en reproducción';

  @override
  String get waitingForHostMusic =>
      'Esperando a que el anfitrión ponga música...';

  @override
  String get yourIdentity => 'TU IDENTIDAD';

  @override
  String get nameLockedByHost => 'Nombre bloqueado por el anfitrión';

  @override
  String get locked => 'Bloqueado';

  @override
  String get rename => 'Renombrar';

  @override
  String get lockedByHost => 'Bloqueado por el anfitrión';

  @override
  String participantsHeaderCount(int count) {
    return 'PARTICIPANTES ($count)';
  }

  @override
  String get youBadge => 'Tú';

  @override
  String get hostBadge => 'Anfitrión';

  @override
  String get renameYourself => 'Cambiar tu apodo';

  @override
  String get leaveMixtape => 'Salir de Mixtape';

  @override
  String get manageGuest => 'Administrar invitado';

  @override
  String get guestNickname => 'Apodo del invitado';

  @override
  String get enterNewNickname => 'Introduce el nuevo apodo';

  @override
  String get lockName => 'Bloquear nombre';

  @override
  String get preventGuestRenaming => 'Evitar que el invitado cambie su nombre';

  @override
  String get mixtapeHost => 'Anfitrión de Mixtape';

  @override
  String get noActiveHostSession => 'No hay sesión de anfitrión activa';

  @override
  String get cloudHostingBadge => 'ALOJAMIENTO EN NUBE';

  @override
  String get hostingBadge => 'ALOJANDO';

  @override
  String get roomCodeHeader => 'CÓDIGO DE SALA';

  @override
  String get roomPinHeader => 'PIN DE SALA';

  @override
  String get copyCode => 'Copiar código';

  @override
  String get copyPin => 'Copiar PIN';

  @override
  String get roomCodeCopied => 'Código de sala copiado al portapapeles';

  @override
  String get roomPinCopied => 'PIN de sala copiado al portapapeles';

  @override
  String get scanToJoinCloud =>
      'Escanea o abre el enlace desde cualquier lugar para unirte';

  @override
  String get scanToJoinLocal =>
      'Escanea con Ember Audio para unirte a la sesión';

  @override
  String get directJoinLink => 'Enlace directo de unión';

  @override
  String get webCompanion => 'Compañero web';

  @override
  String get copyLink => 'Copiar enlace';

  @override
  String get joinLinkCopied => 'Enlace de unión copiado';

  @override
  String get sessionPermissions => 'PERMISOS DE LA SESIÓN';

  @override
  String get guestPlaybackControls =>
      'Controles de reproducción para invitados';

  @override
  String get allowGuestsToControlPlayback =>
      'Permitir a los invitados pausar, reproducir y pasar canciones';

  @override
  String get queueReordering => 'Reordenación de la cola';

  @override
  String get allowGuestsToReorderQueue =>
      'Permitir a los invitados cambiar el orden de reproducción';

  @override
  String get guestTrackSubmissions => 'Envío de canciones por invitados';

  @override
  String get allowGuestsToSubmitTracks =>
      'Permitir a los invitados buscar y añadir canciones';

  @override
  String get nameLocked => 'Nombre bloqueado';

  @override
  String get unlockGuestName => 'Desbloquear nombre del invitado';

  @override
  String get lockGuestName => 'Bloquear nombre del invitado';

  @override
  String get renameGuest => 'Renombrar invitado';

  @override
  String get removeParticipant => 'Eliminar participante';

  @override
  String get endMixtapeSession => 'Finalizar sesión Mixtape';

  @override
  String get invalidMixtapeQrCode => 'Código QR de Mixtape no válido';

  @override
  String get cloudCodeTab => 'Código en nube';

  @override
  String get nearbyWifiTab => 'Wi-Fi cercano';

  @override
  String get manualIpTab => 'IP manual';

  @override
  String get yourNicknameOptional => 'Tu apodo (Opcional)';

  @override
  String get nicknameNatoHint => 'Por defecto letra OTAN (ej. Alfa)';

  @override
  String get scanQrCodeToJoin => 'Escanear código QR para unirse';

  @override
  String get cloudRoomCodeHeader => 'CÓDIGO DE SALA EN NUBE';

  @override
  String get enterRoomCodePrompt =>
      'Introduce el código de 6 letras facilitado por el anfitrión.';

  @override
  String get sixLetterRoomCode => 'Código de sala de 6 letras';

  @override
  String get pleaseEnterValidRoomCode =>
      'Introduce un código de sala válido de 6 letras';

  @override
  String get joinCloudMixtape => 'Unirse a Cloud Mixtape';

  @override
  String get scanningLocalWifiForMixtapes =>
      'Buscando Mixtapes en la red Wi-Fi local...';

  @override
  String get foundSessionsHeader => 'SESIONES ENCONTRADAS';

  @override
  String get directWifiHeader => 'CONEXIÓN WI-FI DIRECTA';

  @override
  String get hostIpAddress => 'Dirección IP del anfitrión';

  @override
  String get hostIpHint => 'ej. 192.168.1.45';

  @override
  String get fourDigitRoomPin => 'PIN de sala de 4 dígitos';

  @override
  String get roomPinHint => 'ej. 7842';

  @override
  String get pleaseEnterHostIpAndPin =>
      'Introduce la IP y el PIN del anfitrión';

  @override
  String get connectToSession => 'Conectar a la sesión';

  @override
  String get mixtapeLive => 'Mixtape en vivo';

  @override
  String get mixtapeActive => 'Mixtape activa';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return 'Añadida por $nickname';
  }

  @override
  String get replay10s => 'Retroceder 10 s';

  @override
  String get forward10s => 'Avanzar 10 s';

  @override
  String get noTracksInLibrary => 'No hay canciones en la biblioteca';

  @override
  String get importSomeMusicFirst => 'Importa algo de música primero';

  @override
  String noTracksMatchingQuery(String query) {
    return 'No hay canciones que coincidan con \"$query\"';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return 'No se puede reproducir \"$title\" sin conexión a Internet.';
  }

  @override
  String get viewTracks => 'Ver canciones';

  @override
  String get inLibrary => 'En biblioteca';

  @override
  String get statusPlayed => 'Reproducido';

  @override
  String versionWithBuild(String version, String build) {
    return 'Versión $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return 'Versión $version';
  }

  @override
  String get madeWithLove => 'Hecho con ❤️ por humanos.';

  @override
  String get searchSongsArtistsAlbumsHint =>
      'Buscar canciones, artistas, álbumes...';

  @override
  String get join => 'Unirse';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return 'Conectado a tu servidor de retransmisión autoalojado en $host.';
  }

  @override
  String get mixtapeCloudGuestsInfo =>
      'Los invitados pueden unirse mediante datos móviles o cualquier red Wi-Fi usando un código de sala de 6 letras.';

  @override
  String get mixtapeLocalWifiGuestsInfo =>
      'Los invitados deben estar en la misma red Wi-Fi local.';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return 'Retransmisión: $host (Personalizado gratuito)';
  }

  @override
  String get mixtapeOfficialRelayStatus =>
      'Retransmisión: api.emberaud.io (Oficial)';

  @override
  String get sleepTimer => 'Temporizador de apagado';

  @override
  String get sleepTimerTurnOff => 'Desactivar temporizador';

  @override
  String get sleepTimerEndOfTrack => 'Fin de la pista actual';

  @override
  String get sleepTimerEndOfEpisode => 'Fin del episodio actual';

  @override
  String get sleepTimerFadeOut => 'Atenuación suave';

  @override
  String get sleepTimerFadeOutDesc =>
      'Reduce gradualmente el volumen en los últimos 30 segundos';

  @override
  String get sleepTimerCustom => 'Tiempo personalizado';

  @override
  String get sleepTimerAdd5Min => '+5 min';

  @override
  String get sleepTimerAdd15Min => '+15 min';

  @override
  String get sleepTimerCancelled => 'Temporizador de apagado desactivado';

  @override
  String sleepTimerSetFor(String time) {
    return 'Temporizador establecido en $time';
  }

  @override
  String sleepTimerActive(String time) {
    return 'Temporizador: $time';
  }

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get equalizer => 'Ecualizador';

  @override
  String get equalizerEnable => 'Activar ecualizador';

  @override
  String get equalizerDescription =>
      'Ajustar la respuesta de 10 bandas de frecuencia y controles de tono';

  @override
  String get equalizerPresets => 'Ajustes predefinidos';

  @override
  String get equalizerPreset => 'Ajuste predefinido';

  @override
  String get equalizerReset => 'Restablecer';

  @override
  String get equalizerSavePreset => 'Guardar ajuste predefinido';

  @override
  String get equalizerPresetName => 'Nombre del ajuste';

  @override
  String get equalizerDeletePreset => 'Eliminar ajuste predefinido';

  @override
  String get equalizerCustom => 'Personalizado';

  @override
  String get equalizerToneControls => 'Controles de tono';

  @override
  String get equalizerBassBoost => 'Refuerzo de graves';

  @override
  String get equalizerTrebleBoost => 'Agudos';

  @override
  String get equalizerPresetFlat => 'Plano';

  @override
  String get equalizerPresetAcoustic => 'Acústico';

  @override
  String get equalizerPresetBassBooster => 'Refuerzo de graves';

  @override
  String get equalizerPresetBassReducer => 'Reductor de graves';

  @override
  String get equalizerPresetClassical => 'Clásica';

  @override
  String get equalizerPresetElectronic => 'Electrónica';

  @override
  String get equalizerPresetHipHop => 'Hip-hop';

  @override
  String get equalizerPresetPop => 'Pop';

  @override
  String get equalizerPresetRock => 'Rock';

  @override
  String get equalizerPresetVocalBoost => 'Refuerzo vocal';

  @override
  String equalizerPresetSaved(String name) {
    return 'Ajuste predefinido \"$name\" guardado';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return 'Ajuste predefinido \"$name\" eliminado';
  }

  @override
  String get favorites => 'Favoritos';

  @override
  String get favorite => 'Favorito';

  @override
  String get addToFavorites => 'Añadir a favoritos';

  @override
  String get removeFromFavorites => 'Eliminar de favoritos';

  @override
  String get addedToFavorites => 'Añadido a favoritos';

  @override
  String get removedFromFavorites => 'Eliminado de favoritos';

  @override
  String get favoritesDescription => 'Tus pistas favoritas';

  @override
  String get noFavoritesYet => 'Aún no hay favoritos';

  @override
  String get noFavoritesYetDesc =>
      'Toca el icono del corazón en cualquier canción para guardarla en tus favoritos';

  @override
  String get audioOutput => 'Salida de audio';

  @override
  String get wirelessAudio => 'Audio inalámbrico';

  @override
  String get standardAudioOutput => 'Salida integrada / con cable';

  @override
  String get speaker => 'Altavoz';

  @override
  String get headphones => 'Auriculares';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get castAudio => 'Cast / Audio inalámbrico';

  @override
  String connectedTo(String device) {
    return 'Conectado a $device';
  }

  @override
  String get airPlayOrBluetooth => 'AirPlay y Bluetooth';

  @override
  String get switchAudioDevice => 'Cambiar dispositivo de audio';

  @override
  String get activeRoute => 'Activo';

  @override
  String get offlineOnlyWhenNoWifi =>
      'Solo reproducir descargas sin Wi-Fi / Modo avión';

  @override
  String get offlineOnlyWhenNoWifiDesc =>
      'Evita la transmisión de archivos remotos en Modo avión o desconectado de Wi-Fi.';

  @override
  String get trackNotDownloadedForOfflinePlayback =>
      'Pista no descargada para reproducción sin conexión.';

  @override
  String get scrobbling => 'Scrobbling';

  @override
  String get enableLastFm => 'Activar Last.fm';

  @override
  String get enableListenBrainz => 'Activar ListenBrainz';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Cuenta de Last.fm';

  @override
  String get lastFmCredentialsNotice =>
      'Tus credenciales solo se comparten con Last.fm y nunca con nadie más.';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'Cuenta de ListenBrainz';

  @override
  String get listenBrainzCredentialsNotice =>
      'Tu token solo se comparte con ListenBrainz y nunca con nadie más.';

  @override
  String get logInToScrobble =>
      'Inicia sesión para registrar tu historial de reproducción';

  @override
  String get enterUserToken =>
      'Introduce el token de usuario de tu perfil de ListenBrainz';

  @override
  String authenticatedAs(String username) {
    return 'Conectado como $username';
  }

  @override
  String get notConnected => 'No conectado';

  @override
  String get connect => 'Conectar';

  @override
  String get userToken => 'Token de usuario';

  @override
  String get scrobblePodcasts => 'Hacer scrobble de podcasts';

  @override
  String get scrobblePodcastsDesc =>
      'Enviar historial de reproducción para episodios de podcast';

  @override
  String get scrobbleWifiOnly => 'Solo scrobble con Wi-Fi';

  @override
  String get scrobbleWifiOnlyDesc =>
      'Guardar scrobbles en red móvil y enviar al conectar a Wi-Fi';

  @override
  String get pendingScrobbles => 'Scrobbles pendientes';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString scrobbles pendientes',
      one: '1 scrobble pendiente',
      zero: 'No hay scrobbles pendientes',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc =>
      'Los scrobbles sin conexión se sincronizan automáticamente al reconectar';

  @override
  String get flushScrobblesNow => 'Sincronizar ahora';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString scrobbles sincronizados',
      one: '1 scrobble sincronizado',
      zero: 'No hay scrobbles pendientes',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => 'Exportar informe de diagnóstico';

  @override
  String get exportDiagnosticReportSubtitle =>
      'Generar y compartir un informe anónimo para solucionar problemas';

  @override
  String get termsOfUseSubtitle =>
      'EULA estándar de Apple (distribución en App Store; código fuente bajo AGPL-3.0)';

  @override
  String get viewOnline => 'Ver en línea';

  @override
  String get offload => 'Liberar descarga';

  @override
  String trackOffloaded(String title) {
    return 'Se liberó \"$title\"';
  }

  @override
  String offloadedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se liberaron $count pistas',
      one: 'Se liberó 1 pista',
    );
    return '$_temp0';
  }

  @override
  String offloadingTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Liberando $count pistas...',
      one: 'Liberando 1 pista...',
    );
    return '$_temp0';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count (quedan $duration)',
      one: 'Queda 1 (quedan $duration)',
    );
    return '$_temp0';
  }

  @override
  String get libraryGroupAlbum => 'Álbum';

  @override
  String get offlineOnlyDuration => 'Mantener activado durante';

  @override
  String get offlineOnlyDurationUntilTurnedOff => 'Hasta desactivarlo';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc =>
      'Permanece activo hasta que desactives esta opción.';

  @override
  String get offlineOnlyDuration30Min => '30 minutos';

  @override
  String get offlineOnlyDuration1Hour => '1 hora';

  @override
  String get offlineOnlyDuration2Hours => '2 horas';

  @override
  String get offlineOnlyDuration4Hours => '4 horas';

  @override
  String get offlineOnlyDuration8Hours => '8 horas';

  @override
  String get offlineOnlyDuration12Hours => '12 horas';

  @override
  String get offlineOnlyDuration24Hours => '24 horas';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return 'Se desactivará automáticamente a las $time.';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return 'Se desactivará automáticamente mañana a las $time.';
  }

  @override
  String get downloadAllTracks => 'Descargar todas las pistas';

  @override
  String get mixtapeQueueDialogTitle => 'Cola de Mixtape';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pistas siguientes',
      one: '1 pista siguiente',
    );
    return 'Actualmente tienes $_temp0 en tu cola. ¿Quieres iniciar una nueva cola o usar tu cola actual para esta sesión de Mixtape?';
  }

  @override
  String get startNewQueue => 'Nueva cola';

  @override
  String get useCurrentQueue => 'Usar cola actual';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return 'Ingresa el PIN de 4 dígitos que aparece en el dispositivo anfitrión para unirte a $sessionName.';
  }

  @override
  String get confirmExternalHostTitle => '¿Conectar al anfitrión?';

  @override
  String confirmExternalHostMessage(String host) {
    return 'Este código QR apunta a $host. Únete solo a sesiones de Mixtape organizadas por personas de confianza.';
  }

  @override
  String get hideFromMixtapeSearch => 'Ocultar de la búsqueda de Mixtape';

  @override
  String get unhideFromMixtapeSearch => 'Mostrar en la búsqueda de Mixtape';

  @override
  String get hiddenFromMixtapeSearch => 'Ocultado de la búsqueda de Mixtape';

  @override
  String get unhiddenFromMixtapeSearch => 'Visible en la búsqueda de Mixtape';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      'Mantén Ember abierto o reproduce una canción para que los invitados en Wi-Fi sigan conectados y puedan buscar.';

  @override
  String get keepScreenOn => 'Mantener pantalla encendida';

  @override
  String get keepScreenOnWhileHostingSubtitle =>
      'Evita que la pantalla se bloquee automáticamente durante esta sesión de Mixtape';

  @override
  String get keepScreenOnDefaultSubtitle =>
      'Mantiene la pantalla activa automáticamente al alojar un Mixtape';

  @override
  String get mixtapeSectionGuestSearch => 'Búsqueda de invitados y contenido';

  @override
  String get mixtapeSectionHostingDefaults =>
      'Valores predeterminados del anfitrión';

  @override
  String get mixtapeSectionDefaultPermissions =>
      'Permisos predeterminados de la sesión';

  @override
  String get mixtapeSectionSessionLimits => 'Límites de la sesión';

  @override
  String get mixtapeSectionNetworkRelay => 'Red y servidor relay';

  @override
  String get mixtapeHiddenItemsTitle => 'Ocultos de la búsqueda de Mixtape';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '$count ocultos';
  }

  @override
  String get mixtapeHiddenItemsNone => 'Ninguno';

  @override
  String get mixtapeHiddenItemsEmpty =>
      'No hay canciones, álbumes ni artistas ocultos de la búsqueda de Mixtape.';

  @override
  String get mixtapeUnhideAll => 'Mostrar todo';

  @override
  String get mixtapeUnhideAllConfirm =>
      '¿Volver a mostrar todas las canciones, álbumes y artistas ocultos en las búsquedas de Mixtape?';

  @override
  String get mixtapeHideExplicit => 'Ocultar canciones explícitas';

  @override
  String get mixtapeHideExplicitSubtitle =>
      'Excluir canciones explícitas de las búsquedas y solicitudes de invitados';

  @override
  String get mixtapeDefaultHostNickname => 'Apodo predeterminado del anfitrión';

  @override
  String get mixtapeDefaultHostingMode => 'Modo de alojamiento predeterminado';

  @override
  String get mixtapeQueueStartBehavior =>
      'Comportamiento de la cola al iniciar';

  @override
  String get mixtapeQueueBehaviorAsk => 'Preguntar cada vez';

  @override
  String get mixtapeQueueBehaviorStartNew => 'Iniciar siempre una cola nueva';

  @override
  String get mixtapeQueueBehaviorUseCurrent => 'Usar siempre la cola actual';

  @override
  String get guestTrackRemoval => 'Eliminación de canciones por invitados';

  @override
  String get allowGuestsToRemoveTracks =>
      'Permitir que los invitados eliminen cualquier canción de la cola';

  @override
  String get lockGuestNicknamesByDefault =>
      'Bloquear apodos de invitados por defecto';

  @override
  String get lockGuestNicknamesByDefaultSubtitle =>
      'Mantener bloqueados los apodos asignados hasta que el anfitrión los desbloquee';

  @override
  String get mixtapeMaxGuests => 'Máx. invitados';

  @override
  String get mixtapeMaxQueueLength => 'Longitud máx. de la cola';

  @override
  String get mixtapeLocalServerPort => 'Puerto del servidor Wi-Fi local';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535 (predeterminado 8080)';

  @override
  String get mixtapeInvalidPortRange =>
      'Introduce un puerto entre 1024 y 65535.';

  @override
  String get screenOrientation => 'Orientación de pantalla';

  @override
  String get orientationSystem => 'Automática';

  @override
  String get orientationSystemSubtitle => 'Seguir la rotación del dispositivo.';

  @override
  String get orientationPortrait => 'Vertical';

  @override
  String get orientationPortraitSubtitle =>
      'Bloquear la app en orientación vertical.';

  @override
  String get orientationLandscape => 'Horizontal';

  @override
  String get orientationLandscapeSubtitle =>
      'Bloquear la app en orientación horizontal.';

  @override
  String get showcaseAppearanceOrientationDesc =>
      'Elige si la app rota automáticamente o permanece bloqueada en modo vertical u horizontal.';

  @override
  String get sourceCodeAndLicenseTitle => 'Código fuente y licencia (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'Software libre bajo GNU AGPL-3.0 · Ver código fuente en GitHub';

  @override
  String get showcaseSourceCodeDesc =>
      'Consulta el repositorio público del código fuente de Ember Audio y su licencia GNU AGPL-3.0.';

  @override
  String get aboutLicenseTitle => 'Licencia y código fuente';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC.\nEmber Audio es software libre licenciado bajo GNU Affero General Public License v3.0 o posterior (AGPL-3.0-or-later), con excepciones de la Sección 7 para distribución en tiendas de aplicaciones y SDKs de plataforma. Puedes redistribuirlo y modificarlo bajo AGPL-3.0. Este programa se ofrece SIN GARANTÍA ALGUNA.';

  @override
  String get aboutMediaEngineCreditsBody =>
      'La reproducción de audio enlaza dinámicamente FFmpeg (GNU LGPL-3.0+) y libmpv (GNU LGPL-2.1+) mediante media_kit_libs_audio. Consulta Licencias de código abierto abajo para ver los avisos completos de AGPL-3.0, LGPL-3.0, LGPL-2.1 y de terceros.';

  @override
  String get sourceCodeGithub => 'Código fuente (GitHub)';

  @override
  String get licenseAgplLabel => 'Licencia (AGPL-3.0)';

  @override
  String get downloadStorageLimit => 'Límite de almacenamiento de descargas';

  @override
  String get downloadStorageLimitDesc =>
      'Espacio máximo para audio descargado. Siempre se mantienen libres al menos 500 MB en el dispositivo.';

  @override
  String get downloadStorageLimitUnlimited => 'Ilimitado';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb GB';
  }

  @override
  String downloadStorageUsage(String used) {
    return 'Usando $used';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return 'Usando $used de $limit';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      'Limita cuánto almacenamiento local pueden usar las pistas y pódcasts descargados. Siempre se mantienen al menos 500 MB libres en tu dispositivo.';

  @override
  String get collapsePlayer => 'Contraer reproductor';

  @override
  String get buffering => 'Cargando en búfer';

  @override
  String get playbackPosition => 'Posición de reproducción';

  @override
  String get clear => 'Borrar';

  @override
  String get done => 'Listo';

  @override
  String get edit => 'Editar';

  @override
  String get zoomIn => 'Acercar';

  @override
  String get zoomOut => 'Alejar';

  @override
  String get switchToVisualizer => 'Cambiar al visualizador';

  @override
  String get switchToArtwork => 'Cambiar a la portada';

  @override
  String get shuffleOn => 'Aleatorio: Activado';

  @override
  String get shuffleOff => 'Aleatorio: Desactivado';

  @override
  String get repeatOff => 'Repetir: Desactivado';

  @override
  String get repeatAll => 'Repetir: Todo';

  @override
  String get repeatOne => 'Repetir: Una pista';

  @override
  String get playbackStatusPlaying => 'Reproduciendo';

  @override
  String get playbackStatusPaused => 'En pausa';

  @override
  String get serverName => 'Nombre del servidor';

  @override
  String fieldRequired(String field) {
    return '$field es obligatorio';
  }

  @override
  String get invalidPortRange => 'Introduce un puerto válido (1–65535)';

  @override
  String get invalidServerUrlScheme =>
      'La URL debe comenzar con http:// o https://';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get showFrontCover => 'Mostrar portada';

  @override
  String get showBackCover => 'Mostrar contraportada';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return 'Procesando $current de $total archivos ($percent%)';
  }

  @override
  String get importProcessingLibraryFiles =>
      'Procesando archivos de la biblioteca...';

  @override
  String get getStarted => 'Comenzar';

  @override
  String get proPlansLoadFailed =>
      'No se pudieron cargar los planes de suscripción desde la tienda. Inténtalo de nuevo.';

  @override
  String proRateWeekly(String price) {
    return 'semana a $price';
  }

  @override
  String proRateMonthly(String price) {
    return 'mes a $price';
  }

  @override
  String proRateAnnual(String price) {
    return 'año a $price';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return 'El pago se cargará a tu cuenta del App Store al confirmar la compra. La suscripción se renueva automáticamente cada $rate hasta que la canceles en cualquier momento en la configuración de tu cuenta del App Store al menos 24 horas antes del final del período actual. Puedes gestionar o cancelar tu suscripción en cualquier momento en la configuración de tu Apple ID. Al tocar Continuar, aceptas esta renovación automática, nuestros Términos de uso (EULA) y la Política de privacidad.';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return 'El pago se cargará a tu cuenta de Google Play al confirmar la compra. La suscripción se renueva automáticamente cada $rate hasta que la canceles en cualquier momento en Suscripciones de Google Play antes del final del período actual. El código fuente de Ember Audio tiene licencia GNU AGPL-3.0; tu suscripción desbloquea el servidor Cloud Mixtape alojado.';
  }

  @override
  String get loading => 'Cargando';

  @override
  String get rssPreferSkipRewindControls =>
      'Preferir controles de avanzar y retroceder 10 s';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      'Mostrar botones de avanzar y retroceder 10 segundos en lugar de anterior y siguiente en la pantalla de bloqueo y el centro multimedia';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      'Muestra controles de retroceso y avance de 10 segundos en lugar de anterior y siguiente en la pantalla de bloqueo y el centro multimedia al reproducir episodios de podcast.';
}
