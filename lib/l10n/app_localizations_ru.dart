// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => 'Медиатека';

  @override
  String get tabMusic => 'Музыка';

  @override
  String get tabRssFeeds => 'RSS-ленты';

  @override
  String get navSearch => 'Поиск';

  @override
  String get navPlaylists => 'Плейлисты';

  @override
  String get navRemote => 'Удаленные';

  @override
  String get navSettings => 'Настройки';

  @override
  String get nowPlaying => 'Сейчас играет';

  @override
  String get play => 'Воспроизвести';

  @override
  String get pause => 'Пауза';

  @override
  String get skipNext => 'Следующий';

  @override
  String get skipPrevious => 'Предыдущий';

  @override
  String get shuffle => 'Перемешать';

  @override
  String get repeat => 'Повтор';

  @override
  String get queue => 'Очередь';

  @override
  String get emptyLibrary =>
      'Треков пока нет. Импортируйте медиафайлы или скачайте с удалённого сервера.';

  @override
  String get importMedia => 'Импортировать медиа';

  @override
  String get scanLibrary => 'Сканировать медиатеку';

  @override
  String get unknownArtist => 'Неизвестный исполнитель';

  @override
  String get unknownAlbum => 'Неизвестный альбом';

  @override
  String get unknownTitle => 'Неизвестный трек';

  @override
  String get artists => 'Исполнители';

  @override
  String get albums => 'Альбомы';

  @override
  String get appearsOn => 'Участвует в';

  @override
  String get songs => 'Треки';

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count исполнителей',
      few: '$count исполнителя',
      one: '1 исполнитель',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count альбомов',
      few: '$count альбома',
      one: '1 альбом',
    );
    return '$_temp0';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count треков',
      few: '$count трека',
      one: '1 трек',
    );
    return '$_temp0';
  }

  @override
  String get createPlaylist => 'Создать плейлист';

  @override
  String get generateMoodPlaylist => 'Создать плейлист по настроению';

  @override
  String get importRemotePlaylist => 'Импортировать с сервера';

  @override
  String get selectServer => 'Выберите сервер';

  @override
  String get noRemotePlaylistsFound => 'На этом сервере не найдено плейлистов.';

  @override
  String get noRemoteServersConfigured => 'Удаленные серверы не настроены.';

  @override
  String get configureServerInRemote =>
      'Добавьте сервер на вкладке «Удаленные», чтобы импортировать плейлисты.';

  @override
  String get importPlaylist => 'Импортировать плейлист';

  @override
  String get importingPlaylist => 'Импорт плейлиста...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count треков',
      few: '$count трека',
      one: '1 трек',
    );
    return 'Плейлист «$name» импортирован ($_temp0)';
  }

  @override
  String get selectMood => 'Выбрать настроение';

  @override
  String get regeneratePlaylist => 'Пересоздать плейлист';

  @override
  String get renamePlaylist => 'Переименовать плейлист';

  @override
  String get deletePlaylist => 'Удалить плейлист';

  @override
  String get playlistName => 'Название плейлиста';

  @override
  String get addToPlaylist => 'Добавить в плейлист';

  @override
  String get removeFromPlaylist => 'Удалить из плейлиста';

  @override
  String get emptyPlaylist => 'Этот плейлист пуст.';

  @override
  String get remoteServers => 'Удаленные серверы';

  @override
  String get addServer => 'Добавить сервер';

  @override
  String get serverType => 'Тип сервера';

  @override
  String get token => 'Токен';

  @override
  String get editServer => 'Редактировать сервер';

  @override
  String get host => 'Хост';

  @override
  String get port => 'Порт';

  @override
  String get username => 'Имя пользователя';

  @override
  String get password => 'Пароль';

  @override
  String get remoteRoot => 'Удаленный корневой каталог';

  @override
  String get testConnection => 'Проверить соединение';

  @override
  String get connectionSuccess => 'Успешное подключение';

  @override
  String get connectionFailed => 'Ошибка подключения';

  @override
  String get browse => 'Обзор';

  @override
  String get download => 'Скачать';

  @override
  String get downloads => 'Загрузки';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get delete => 'Удалить';

  @override
  String get retry => 'Повторить';

  @override
  String get visualizer => 'Визуализатор';

  @override
  String get visualizerBars => 'Полосы';

  @override
  String get visualizerWaveform => 'Волновая форма';

  @override
  String get visualizerCircular => 'Круговой';

  @override
  String get visualizerAlbumArtBars => 'Полосы обложки';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeSystem => 'Системная';

  @override
  String get language => 'Язык';

  @override
  String get appearance => 'Внешний вид';

  @override
  String get colorScheme => 'Цветовая схема';

  @override
  String get playback => 'Воспроизведение';

  @override
  String get playbackSpeed => 'Скорость воспроизведения';

  @override
  String get streamingQuality => 'Качество стриминга';

  @override
  String get downloadQuality => 'Качество загрузки';

  @override
  String get audioQualityLow => 'Низкое (96 kbps)';

  @override
  String get audioQualityMedium => 'Среднее (160 kbps)';

  @override
  String get audioQualityHigh => 'Высокое (320 kbps)';

  @override
  String get audioQualityLossless => 'Без потерь';

  @override
  String get errorGeneric => 'Что-то пошло не так';

  @override
  String get confirmDelete => 'Вы уверены, что хотите удалить это?';

  @override
  String get noServers => 'Серверы не настроены.';

  @override
  String get downloadQueued => 'Загрузка добавлена в очередь';

  @override
  String get downloadComplete => 'Загрузка завершена';

  @override
  String get downloadFailed => 'Ошибка загрузки';

  @override
  String get search => 'Поиск';

  @override
  String get tracks => 'Треки';

  @override
  String get settings => 'Настройки';

  @override
  String get resumePlayback => 'Продолжить воспроизведение';

  @override
  String get crossfade => 'Кроссфейд (Плавный переход)';

  @override
  String get normalizeVolume => 'Нормализация громкости';

  @override
  String get normalizeVolumeSubtitle =>
      'Одинаковый уровень громкости для всех треков';

  @override
  String get volumeLevel => 'Уровень громкости';

  @override
  String get volumeLevelQuiet => 'Тихий (-19 LUFS)';

  @override
  String get volumeLevelQuietDesc =>
      'Максимальный динамический диапазон; идеально для тихой обстановки';

  @override
  String get volumeLevelNormal => 'Обычный (-14 LUFS)';

  @override
  String get volumeLevelNormalDesc =>
      'Стандарт; сбалансированная громкость и динамический диапазон';

  @override
  String get volumeLevelLoud => 'Громкий (-11 LUFS)';

  @override
  String get volumeLevelLoudDesc =>
      'Повышенная громкость с лимитером пиков; для шумных мест';

  @override
  String get autoRegenerateMoodPlaylists =>
      'Автоматически обновлять плейлисты по настроению';

  @override
  String get downloadOverWifiOnly => 'Загрузка только по Wi-Fi';

  @override
  String get downloadOverWifiOnlyDesc =>
      'Ограничить фоновые загрузки и проверку обновлений только сетью Wi-Fi';

  @override
  String get downloadNotifications => 'Уведомления о загрузках';

  @override
  String get downloadNotificationsDesc =>
      'Показывать прогресс загрузки вне приложения';

  @override
  String get downloadNotificationStyle => 'Отображение прогресса загрузки';

  @override
  String get downloadNotificationStyleDesc =>
      'Выберите способ отображения прогресса загрузки вне приложения';

  @override
  String get downloadNotificationStyleNotifications => 'Уведомления';

  @override
  String get downloadNotificationStyleLiveActivities =>
      'Интерактивные уведомления';

  @override
  String get maxConcurrentDownloads => 'Лимит одновременных загрузок';

  @override
  String get hideIncompatibleFiles => 'Скрывать несовместимые файлы';

  @override
  String get hideIncompatibleFilesSubtitle =>
      'Фильтрует файлы в удалённом браузере, которые приложение не может воспроизвести';

  @override
  String get incompatibleFile => 'Несовместимый файл';

  @override
  String get libraryAndPerformance => 'Медиатека и производительность';

  @override
  String get regenerateArtworkThumbnails => 'Пересоздать миниатюры обложек';

  @override
  String get regenerateThumbnailsSubtitle =>
      'Создает оптимизированные миниатюры малого (128x128), среднего (512x512) и большого (2048x2048) размера для всех треков';

  @override
  String get regeneratingThumbnails =>
      'Пересоздание миниатюр обложек в фоновом режиме...';

  @override
  String regeneratedThumbnailsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пересозданы миниатюры для $count треков',
      few: 'Пересозданы миниатюры для $count треков',
      one: 'Пересозданы миниатюры для 1 трека',
    );
    return '$_temp0';
  }

  @override
  String downloadingTab(int count) {
    return 'Загружается ($count)';
  }

  @override
  String queuedTab(int count) {
    return 'В очереди ($count)';
  }

  @override
  String completedTab(int count) {
    return 'Завершено ($count)';
  }

  @override
  String get clearDownloadCache => 'Очистить кэш загрузок';

  @override
  String get clearDownloadCacheSubtitle =>
      'Удаляет все записи о завершенных загрузках из базы данных';

  @override
  String get downloadCacheCleared => 'Кэш загрузок очищен';

  @override
  String queuedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В очередь добавлено $count треков',
      few: 'В очередь добавлено $count трека',
      one: 'В очередь добавлен 1 трек',
    );
    return '$_temp0';
  }

  @override
  String get deleteTracks => 'Удалить треки';

  @override
  String confirmDeleteTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Вы уверены, что хотите безвозвратно удалить эти $count треков с диска?',
      few:
          'Вы уверены, что хотите безвозвратно удалить эти $count трека с диска?',
      one: 'Вы уверены, что хотите безвозвратно удалить этот трек с диска?',
    );
    return '$_temp0';
  }

  @override
  String get editTags => 'Редактировать теги';

  @override
  String get musicBrainzInfo => 'Информация из MusicBrainz';

  @override
  String get toggleFilter => 'Переключить фильтр';

  @override
  String get searchSongHint => 'Поиск трека...';

  @override
  String get genres => 'Жанры';

  @override
  String get noTracksMatchFilter => 'Нет треков, соответствующих фильтру';

  @override
  String discNumber(int number) {
    return 'Диск $number';
  }

  @override
  String get options => 'Параметры';

  @override
  String get trackInfo => 'Информация о треке';

  @override
  String get musicBrainzEnterArtistAlbum =>
      'Пожалуйста, введите имя исполнителя и название альбома для автозаполнения из MusicBrainz.';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return 'Релиз «$artist - $album» не найден на MusicBrainz.';
  }

  @override
  String get selectRelease => 'Выберите релиз';

  @override
  String tracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count треков',
      few: '$count трека',
      one: '1 трек',
    );
    return '$_temp0';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return 'Треки релиза «$artist - $album» не найдены на MusicBrainz.';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Метаданные автоматически заполнены из MusicBrainz (найдено $count треков)',
      few:
          'Метаданные автоматически заполнены из MusicBrainz (найдено $count трека)',
      one: 'Метаданные автоматически заполнены из MusicBrainz (найден 1 трек)',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzConnectionError =>
      'Не удалось подключиться к MusicBrainz. Проверьте подключение к Интернету.';

  @override
  String musicBrainzFetchFailed(String error) {
    return 'Не удалось получить данные MusicBrainz: $error';
  }

  @override
  String get editTrackTags => 'Редактировать теги трека';

  @override
  String editTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Редактировать теги ($count треков)',
      few: 'Редактировать теги ($count трека)',
      one: 'Редактировать теги (1 трек)',
    );
    return '$_temp0';
  }

  @override
  String get autoFill => 'Автозаполнение';

  @override
  String get title => 'Название';

  @override
  String get titleCannotBeEditedMulti =>
      'Название нельзя редактировать для нескольких треков одновременно';

  @override
  String get artist => 'Исполнитель';

  @override
  String get album => 'Альбом';

  @override
  String get trackNumberLabel => 'Номер трека';

  @override
  String get notApplicableMultiSelect => 'Н/Д при множественном выборе';

  @override
  String get discNumberLabel => 'Номер диска';

  @override
  String get genre => 'Жанр';

  @override
  String get explicitContent => 'Ненормативный контент (Explicit)';

  @override
  String updatedTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Обновлены теги для $count треков',
      few: 'Обновлены теги для $count треков',
      one: 'Обновлены теги для 1 трека',
    );
    return '$_temp0';
  }

  @override
  String get addToQueue => 'Добавить в очередь';

  @override
  String get failedToRecognizeFileFormat =>
      'Не удалось распознать формат файла';

  @override
  String addedToQueue(String title) {
    return 'Трек «$title» добавлен в очередь';
  }

  @override
  String get hide => 'Скрыть';

  @override
  String trackHidden(String title) {
    return 'Трек «$title» скрыт';
  }

  @override
  String get reorder => 'Изменить порядок';

  @override
  String get goToAlbum => 'Перейти к альбому';

  @override
  String get goToArtist => 'Перейти к исполнителю';

  @override
  String get saveToLibrary => 'Сохранить в медиатеку';

  @override
  String get close => 'Закрыть';

  @override
  String countryLabel(String country) {
    return 'Страна: $country';
  }

  @override
  String get noMusicBrainzData => 'Данные MusicBrainz не найдены.';

  @override
  String get artistInfo => 'Об исполнителе';

  @override
  String get albumInfo => 'Об альбоме';

  @override
  String lengthLabel(String length) {
    return 'Длительность: $length';
  }

  @override
  String releasedLabel(String date) {
    return 'Релиз: $date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файлов добавлено в очередь загрузки',
      few: '$count файла добавлено в очередь загрузки',
      one: '1 файл добавлен в очередь загрузки',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => 'Отключить';

  @override
  String get confirmDisconnectServer =>
      'Вы уверены, что хотите отключиться от этого удаленного сервера?';

  @override
  String get filePickerTimeout =>
      'Превышено время ожидания выбора файлов или нет доступа к ним. Убедитесь, что файлы сохранены локально на вашем устройстве.';

  @override
  String get filePickerInaccessible =>
      'Не удалось получить доступ к выбранным файлам. Убедитесь, что они сохранены локально на вашем устройстве.';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: 'пропущено $skipped недоступных файлов',
      few: 'пропущено $skipped недоступных файла',
      one: 'пропущен 1 недоступный файл',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: 'пропущено $skipped недоступных файлов',
      few: 'пропущено $skipped недоступных файла',
      one: 'пропущен 1 недоступный файл',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импорт $count файлов ($_temp0)',
      few: 'Импорт $count файлов ($_temp1)',
      one: 'Импорт 1 файла (пропущен 1 недоступный файл)',
    );
    return '$_temp2';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импорт $count файлов...',
      few: 'Импорт $count файлов...',
      one: 'Импорт 1 файла...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return 'Ошибка выбора файлов: $error';
  }

  @override
  String get importingMusic => 'Импорт музыки';

  @override
  String selectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get deselectAll => 'Снять выделение';

  @override
  String get selectAll => 'Выбрать все';

  @override
  String get trash => 'Корзина';

  @override
  String get queueIsEmpty => 'Очередь пуста';

  @override
  String get playNext => 'Воспроизвести следующим';

  @override
  String playingNextTrack(String title) {
    return 'Следующий трек: $title';
  }

  @override
  String get uploadImage => 'Загрузить изображение';

  @override
  String get removeImage => 'Удалить изображение';

  @override
  String get playlistImageUploaded => 'Изображение плейлиста успешно загружено';

  @override
  String failedToUploadImage(String error) {
    return 'Не удалось загрузить изображение: $error';
  }

  @override
  String get playlistImageRemoved => 'Изображение плейлиста удалено';

  @override
  String failedToRemoveImage(String error) {
    return 'Не удалось удалить изображение: $error';
  }

  @override
  String get coverImage => 'Обложка';

  @override
  String get remove => 'Удалить';

  @override
  String get containerBgImage => 'Фоновое изображение контейнера';

  @override
  String get reorderPlaylist => 'Изменить порядок в плейлисте';

  @override
  String get noTracksInPlaylist => 'В плейлисте нет треков';

  @override
  String addedTracksToPlaylist(int count, String name) {
    return 'Добавлено $count треков в «$name»';
  }

  @override
  String get noActiveDownloads => 'Нет активных загрузок';

  @override
  String get noQueuedDownloads => 'Нет загрузок в очереди';

  @override
  String get waitingInQueue => 'Ожидание в очереди...';

  @override
  String get noCompletedDownloads => 'Нет завершенных загрузок';

  @override
  String get completedTapToPlay => 'Завершено · Нажмите для воспроизведения';

  @override
  String playingFile(String fileName) {
    return 'Воспроизведение $fileName';
  }

  @override
  String get songFileNotFound => 'Файл песни не найден в медиатеке';

  @override
  String get importingMedia => 'Импорт медиафайлов...';

  @override
  String get importFiles => 'Импортировать файлы';

  @override
  String queuedTracks(int count) {
    return 'В очередь добавлено $count треков';
  }

  @override
  String trashedTracks(int count) {
    return 'В корзину перемещено $count треков';
  }

  @override
  String deletedTracksFromDisk(int count) {
    return 'С диска удалено $count треков';
  }

  @override
  String get searchArtistHint => 'Поиск исполнителя...';

  @override
  String get noArtistsMatchFilter =>
      'Нет исполнителей, соответствующих фильтру';

  @override
  String get noAlbumsMatchFilter => 'Нет альбомов, соответствующих фильтру';

  @override
  String get editArtistInfo => 'Редактировать информацию об исполнителе';

  @override
  String get biography => 'Биография';

  @override
  String get profilePicture => 'Фото профиля';

  @override
  String get change => 'Изменить';

  @override
  String get setCover => 'Установить обложку';

  @override
  String get setBackground => 'Установить фон';

  @override
  String get suggestedBandcampSquare =>
      'Предлагаемые фото с Bandcamp (квадратные сначала)';

  @override
  String get suggestedBandcampRect =>
      'Предлагаемые фото с Bandcamp (прямоугольные сначала)';

  @override
  String get suggestedPhotos => 'Рекомендуемые фотографии';

  @override
  String artistImageUploaded(String artist) {
    return 'Изображение исполнителя успешно загружено для $artist';
  }

  @override
  String artistImageRemoved(String artist) {
    return 'Изображение исполнителя удалено для $artist';
  }

  @override
  String get queueArtist => 'Добавить исполнителя в очередь';

  @override
  String get uploadArtistImage => 'Загрузить фото исполнителя';

  @override
  String get removeArtistImage => 'Удалить фото исполнителя';

  @override
  String get changeLinkedWebsite => 'Изменить связанный веб-сайт';

  @override
  String get linkArtistWebsite => 'Связать веб-сайт исполнителя';

  @override
  String get refreshArtistInfo => 'Обновить информацию об исполнителе';

  @override
  String get select => 'Выбрать';

  @override
  String get trashTracks => 'Переместить треки в корзину';

  @override
  String linkArtistTitle(String artist) {
    return 'Связать $artist';
  }

  @override
  String get linkArtistPrompt =>
      'Введите URL/MBID из MusicBrainz или URL из Bandcamp для связи с этим исполнителем:';

  @override
  String get urlOrMbidLabel => 'URL или MBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... или MBID, или URL Bandcamp';

  @override
  String get linkingArtistInfo =>
      'Связывание и сбор информации об исполнителе...';

  @override
  String errorLinkingArtist(String error) {
    return 'Ошибка при связывании исполнителя: $error';
  }

  @override
  String get successfullyLinkedArtist => 'Исполнитель успешно связан';

  @override
  String get link => 'Связать';

  @override
  String get refreshingArtistInfo => 'Обновление информации об исполнителе...';

  @override
  String errorRefreshingArtist(String error) {
    return 'Ошибка при обновлении информации об исполнителе: $error';
  }

  @override
  String get successfullyRefreshedArtist =>
      'Информация об исполнителе успешно обновлена';

  @override
  String get importCompleted => 'Импорт успешно завершен';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count треков',
      few: '$count трека',
      one: '1 трек',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · Загрузка';
  }

  @override
  String get newestAdded => 'Сначала новые';

  @override
  String get oldestAdded => 'Сначала старые';

  @override
  String get sortPlaylist => 'Сортировать плейлист';

  @override
  String votes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Голосов',
      few: 'Голоса',
      one: 'Голос',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzReturnedMultipleGenres =>
      'MusicBrainz вернул несколько жанров. Выберите основной жанр для тегов трека:';

  @override
  String get apply => 'Применить';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count обложек',
      few: '$count обложки',
      one: '1 обложка',
    );
    return '$_temp0';
  }

  @override
  String get allTags => 'Все теги';

  @override
  String get addTag => 'Добавить тег';

  @override
  String get tagName => 'Имя тега';

  @override
  String get tagHint => 'напр. COMMENT';

  @override
  String get value => 'Значение';

  @override
  String get savedLocally => 'Сохранено на устройстве';

  @override
  String get remoteLocation => 'Сохранено на удаленном сервере';

  @override
  String get addToLibrary => 'Добавить в медиатеку';

  @override
  String get addedToLibrary => 'Добавлено в медиатеку';

  @override
  String get queued => 'В очереди';

  @override
  String get noDownloads => 'Нет загрузок';

  @override
  String get currentDirectory => 'Текущий каталог';

  @override
  String get crashReporting => 'Отчеты об ошибках';

  @override
  String get crashReportingSubtitle =>
      'Отправлять анонимные отчеты о сбоях для исправления ошибок.';

  @override
  String get crashReportingDialogMessage =>
      'Помогите нам улучшить Ember Audio, отправляя анонимные отчеты о сбоях. Личные данные не собираются.';

  @override
  String get decline => 'Отклонить';

  @override
  String get accept => 'Принять';

  @override
  String get cropPositionProfilePicture => 'Положение аватара';

  @override
  String get cropPositionImage => 'Положение изображения';

  @override
  String get cropPositionContainerBackground => 'Положение фона';

  @override
  String get customTag => 'Пользовательский тег';

  @override
  String get removeTag => 'Удалить тег';

  @override
  String get playlistDescription => 'Описание';

  @override
  String get statusRunning => 'Выполняется';

  @override
  String get statusQueued => 'В очереди';

  @override
  String get statusFailed => 'Ошибка';

  @override
  String get statusCompleted => 'Завершено';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => 'Цветовой режим';

  @override
  String get layoutMode => 'Режим макета';

  @override
  String get layoutList => 'Список';

  @override
  String get layoutTile => 'Плитки';

  @override
  String get density => 'Плотность';

  @override
  String get densitySpacious => 'Просторный';

  @override
  String get densitySpaciousSubtitle =>
      'Много места между элементами. Подходит для больших экранов.';

  @override
  String get densityNormal => 'Обычный';

  @override
  String get densityNormalSubtitle =>
      'Стандартные отступы. Подходит для средних экранов.';

  @override
  String get densityCompact => 'Компактный';

  @override
  String get densityCompactSubtitle =>
      'Минимальные отступы. Обложки не отображаются в списках.';

  @override
  String get privacyAndDiagnostics => 'Конфиденциальность и диагностика';

  @override
  String get welcomeBack => 'С возвращением.';

  @override
  String get splashWarmingUp => 'Пожалуйста, подождите, идет запуск...';

  @override
  String get highQualityAudio => 'Аудио высокого качества';

  @override
  String get errorUnexpected => 'Неожиданная ошибка';

  @override
  String get errorDatabase => 'Ошибка базы данных';

  @override
  String get errorFile => 'Ошибка файла';

  @override
  String get errorNetwork => 'Сетевая ошибка';

  @override
  String get errorRemote => 'Ошибка удалённого сервера';

  @override
  String get errorPlayback => 'Ошибка воспроизведения';

  @override
  String get errorValidation => 'Ошибка проверки';

  @override
  String get errorNotFound => 'Не найдено';

  @override
  String get sort => 'Сортировка';

  @override
  String get privacyPolicyTitle =>
      'Политика конфиденциальности и права на данные';

  @override
  String get privacyPolicySubtitle =>
      'Просмотр информации GDPR, CCPA и прав на автономные данные';

  @override
  String get privacyPolicyOfflineTitle =>
      'Ваша конфиденциальность и автономный дизайн';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audio разработан как автономный музыкальный проигрыватель. Ваша медиатека, количество воспроизведений, плейлисты и настройки хранятся локально на вашем устройстве в зашифрованной базе данных SQLite.';

  @override
  String get privacyPolicyGdprTitle => 'Соответствие требованиям GDPR и CCPA';

  @override
  String get privacyPolicyGdprBody =>
      '• Собственность на данные: Мы не продаем, не сдаем в аренду и не монетизируем данные пользователей.\n• Телеметрия и отчеты о сбоях: Отправка отчетов о сбоях через Firebase Crashlytics является строго добровольной. Вы можете изменить этот параметр в любое время в меню Настройки > Конфиденциальность и диагностика.\n• Право на удаление: Очистка локальных данных приложения немедленно удаляет сохраненные медиафайлы и данные кэша с вашего устройства, а функция \"Очистить кэш загрузок\" в Настройках удаляет записи о загруженных файлах из базы данных.';

  @override
  String get privacyPolicySafeHarborTitle =>
      'Защита авторских прав и условия удаленной синхронизации';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audio — это клиентский медиапроигрыватель. Функции удаленного подключения (SFTP, Subsonic, Plex) предназначены исключительно для потоковой передачи и управления вашими личными домашними серверами (NAS) и законно приобретенными медиатеками. Ember Audio не размещает, не индексирует и не распространяет защищенный авторским правом контент.';

  @override
  String get privacyPolicyThirdPartyTitle => 'Сторонние сервисы и метаданные';

  @override
  String get privacyPolicyThirdPartyBody =>
      'Запросы метаданных исполнителей и альбомов обрабатываются через авторизованные публичные REST API (MusicBrainz и Cover Art Archive). Товарные знаки и открытые метаданные MetaBrainz Foundation указаны в соответствии с лицензиями CC0 / Creative Commons.';

  @override
  String get aboutAndLegalTitle => 'О приложении Ember и товарных знаках';

  @override
  String get aboutAndLegalSubtitle =>
      'Источники данных, товарные знаки и лицензии с открытым исходным кодом';

  @override
  String get aboutMetadataCreditsTitle =>
      'Метаданные музыки и источники данных';

  @override
  String get aboutMetadataCreditsBody =>
      'Метаданные исполнителей, альбомов и треков предоставлены MusicBrainz / MetaBrainz Foundation по лицензиям Creative Commons CC0.';

  @override
  String get aboutTrademarkNoticesTitle => 'Уведомления о товарных знаках';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlay является товарным знаком Apple Inc., зарегистрированным в США и других странах.\n• Android Auto является товарным знаком Google LLC.\n• MusicBrainz и MetaBrainz являются зарегистрированными товарными знаками MetaBrainz Foundation Inc.\n• FFmpeg является товарным знаком Фабриса Беллара, создателя проекта FFmpeg.';

  @override
  String get openSourceLicenses => 'Лицензии с открытым исходным кодом';

  @override
  String get remoteServerNotice =>
      'Примечание: Удаленные подключения (SFTP, Subsonic, Plex) предназначены исключительно для потоковой передачи с ваших личных домашних серверов (NAS) и разрешенных медиатек.';

  @override
  String get importTracksPromptTitle => 'Импортировать треки в медиатеку?';

  @override
  String get importTracksPromptBody =>
      'Хотите импортировать все найденные треки с этого удаленного сервера в свою медиатеку?';

  @override
  String get importTracksButton => 'Импортировать треки';

  @override
  String get importTracksNotNow => 'Не сейчас';

  @override
  String get importFoundTracks => 'Импортировать найденные треки';

  @override
  String tracksImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Успешно импортировано $count треков',
      few: 'Успешно импортировано $count трека',
      one: 'Успешно импортирован 1 трек',
    );
    return '$_temp0';
  }

  @override
  String get remoteImports => 'Импорт';

  @override
  String get noImports => 'История импорта пуста';

  @override
  String get clearImportHistory => 'Очистить завершенные импорты';

  @override
  String importProgress(int processed, int total) {
    return 'Импортировано $processed из $total треков';
  }

  @override
  String get importingServer => 'Индексация сервера...';

  @override
  String importErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ошибок',
      few: '$count ошибки',
      one: '1 ошибка',
    );
    return '$_temp0';
  }

  @override
  String get viewImportProgress => 'Просмотреть прогресс';

  @override
  String importStarted(String serverName) {
    return 'Импорт запущен для $serverName';
  }

  @override
  String get resumeImport => 'Возобновить импорт';

  @override
  String get importCancelled => 'Импорт отменен';

  @override
  String get skippingExistingTracks => 'Пропуск уже импортированных треков...';

  @override
  String get unsubscribePodcast => 'Отписаться от подкаста';

  @override
  String confirmUnsubscribePodcast(String title) {
    return 'Вы уверены, что хотите отписаться от «$title»?';
  }

  @override
  String get unsubscribe => 'Отписаться';

  @override
  String get deleteDownload => 'Удалить загрузку';

  @override
  String get markAsPlayed => 'Отметить как воспроизведенное';

  @override
  String get unhide => 'Показать';

  @override
  String get unsubscribeRssFeed => 'Отписаться от RSS-ленты';

  @override
  String get sortEpisodes => 'Сортировать выпуски';

  @override
  String get sortNewestFirst => 'Сначала новые';

  @override
  String get sortOldestFirst => 'Сначала старые';

  @override
  String get noEpisodesInFeed => 'В этой RSS-ленте нет выпусков.';

  @override
  String get addRssPodcastFeed => 'Добавить RSS-ленту подкаста';

  @override
  String get enterRssFeedUrlDescription =>
      'Введите URL-адрес RSS-ленты для подписки на подкаст:';

  @override
  String get feedUrl => 'URL ленты';

  @override
  String get orPickPopularFeed => 'Или выберите популярную ленту:';

  @override
  String get subscribe => 'Подписаться';

  @override
  String get playLatestEpisode => 'Воспроизвести последний выпуск';

  @override
  String get addRssFeed => 'Добавить RSS-ленту';

  @override
  String get noRssFeedsSubscribed => 'Нет подписанных RSS-лент';

  @override
  String get subscribeRssFeedsDescription =>
      'Подписывайтесь на RSS-ленты подкастов, чтобы слушать выпуски прямо в Ember Audio.';

  @override
  String get subscribedPodcasts => 'Подписки на подкасты';

  @override
  String subscribedPodcastsCount(int count) {
    return 'Подписки на подкасты ($count)';
  }

  @override
  String get refreshAllFeeds => 'Обновить все ленты';

  @override
  String get podcast => 'Подкаст';

  @override
  String episodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count выпусков',
      many: '$count выпусков',
      few: '$count выпуска',
      one: '1 выпуск',
    );
    return '$_temp0';
  }

  @override
  String get episodes => 'Выпуски';

  @override
  String get rssCheckNewEpisodes => 'Проверять новые выпуски в фоновом режиме';

  @override
  String get rssCheckNewEpisodesDesc =>
      'Периодически проверять наличие новых выпусков в фоновом режиме';

  @override
  String get rssCheckFrequency => 'Частота проверки';

  @override
  String get rssCheckFrequencyDesc =>
      'Как часто проверять новые выпуски в фоновом режиме';

  @override
  String get rssInterval15Min => '15 мин';

  @override
  String get rssInterval30Min => '30 мин';

  @override
  String get rssInterval1Hour => '1 час';

  @override
  String get rssInterval4Hours => '4 часа';

  @override
  String get rssInterval6Hours => '6 часов';

  @override
  String get rssInterval12Hours => '12 часов';

  @override
  String get rssIntervalOncePerDay => 'Раз в день';

  @override
  String get rssShowNotification => 'Уведомлять о новых выпусках';

  @override
  String get rssShowNotificationDesc =>
      'Уведомлять о публикации нового выпуска в подписанной ленте';

  @override
  String get rssAutoDownload => 'Автоматически скачивать новые выпуски';

  @override
  String get rssAutoDownloadDesc =>
      'Скачивать аудиофайлы новых выпусков при их появлении в подписанных лентах';

  @override
  String get deleteCompletedPodcastDownloads =>
      'Удалять прослушанные выпуски подкастов';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      'Удалять локальные аудиофайлы с устройства после воспроизведения; выпуски остаются в ленте для стриминга.';

  @override
  String get lyrics => 'Текст песни';

  @override
  String get lyricsSynced => 'Синхронизировано';

  @override
  String get lyricsUnsynced => 'Не синхронизировано';

  @override
  String get noLyricsFound => 'Текст песни не найден';

  @override
  String get selectLrcFile => 'Выбрать файл .lrc';

  @override
  String get backToPlayer => 'Назад к плееру';

  @override
  String get setLyricsManually => 'Задать текст песни (вручную)';

  @override
  String get setLyricsFile => 'Выбрать файл текста песни (*.lrc)';

  @override
  String get lyricsFileLoadedSuccess => 'Файл текста песни успешно загружен';

  @override
  String failedToLoadLyrics(String error) {
    return 'Не удалось загрузить текст песни: $error';
  }

  @override
  String get assignLyricsToTrack => 'Привязать текст к треку';

  @override
  String get searchTracksHint => 'Поиск треков...';

  @override
  String lyricsAssignedToTrack(String title) {
    return 'Текст привязан к «$title»';
  }

  @override
  String failedToAssignLyrics(String error) {
    return 'Не удалось привязать текст песни: $error';
  }

  @override
  String failedToLoadTracks(String error) {
    return 'Не удалось загрузить треки: $error';
  }

  @override
  String get unexpectedErrorOccurred => 'Произошла непредвиденная ошибка';

  @override
  String get lyricsSavedSuccess => 'Текст песни успешно сохранен';

  @override
  String failedToSaveLyrics(String error) {
    return 'Не удалось сохранить текст песни: $error';
  }

  @override
  String editLyricsTitle(String title) {
    return 'Редактировать текст - $title';
  }

  @override
  String get addLyricLine => 'Добавить строку текста';

  @override
  String get saveLyrics => 'Сохранить текст песни';

  @override
  String get setCurrentScrubberTime =>
      'Установить текущее время воспроизведения';

  @override
  String get lyricLineTextHint => 'Текст строки...';

  @override
  String get deleteLine => 'Удалить строку';

  @override
  String get notAvailableOffline => 'Недоступно офлайн';

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count треков',
      many: '$count треков',
      few: '$count трека',
      one: '1 трек',
    );
    return '$_temp0';
  }

  @override
  String get selectTrackToAssignLyrics =>
      'Выберите трек для привязки этого текста';

  @override
  String get justNow => 'Только что';

  @override
  String minutesAgo(int count) {
    return '$count мин. назад';
  }

  @override
  String hoursAgo(int count) {
    return '$count ч. назад';
  }

  @override
  String get yesterday => 'Вчера';

  @override
  String get offloadUnusedDownloads => 'Сгружать неиспользуемые загрузки';

  @override
  String get offloadUnusedDownloadsSubtitle =>
      'Автоматически сгружать загруженные треки и подкасты, если они давно не прослушивались';

  @override
  String get libraryGrouping => 'Группировка медиатеки';

  @override
  String get libraryGroupingSubtitle =>
      'Группировать исполнителей в медиатеке по исполнителю трека или исполнителю альбома';

  @override
  String get libraryGroupArtist => 'Исполнитель';

  @override
  String get libraryGroupAlbumArtist => 'Исполнитель альбома';

  @override
  String get offloadNever => 'Никогда';

  @override
  String get offload1Week => '1 неделя';

  @override
  String get offload1Month => '1 месяц';

  @override
  String get offload6Months => '6 месяцев';

  @override
  String get offload1Year => '1+ год';

  @override
  String get viewTrash => 'Корзина';

  @override
  String get viewTrashSubtitle =>
      'Просмотр и управление треками, помеченными на удаление';

  @override
  String get restore => 'Восстановить';

  @override
  String get restoreTracks => 'Восстановить треки';

  @override
  String restoredTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Восстановлено $count треков',
      many: 'Восстановлено $count треков',
      few: 'Восстановлено $count трека',
      one: 'Восстановлен 1 трек',
    );
    return '$_temp0';
  }

  @override
  String get deletePermanently => 'Удалить навсегда';

  @override
  String get trashEmpty => 'Корзина пуста';

  @override
  String get trashEmptySubtitle =>
      'Помеченные на удаление треки хранятся здесь 7 дней перед окончательным удалением';

  @override
  String trashDaysRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $count дней',
      many: 'Осталось $count дней',
      few: 'Осталось $count дня',
      one: 'Остался 1 день',
    );
    return '$_temp0';
  }

  @override
  String trashHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $count часов',
      many: 'Осталось $count часов',
      few: 'Осталось $count часа',
      one: 'Остался 1 час',
    );
    return '$_temp0';
  }

  @override
  String trashMinutesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $count минут',
      many: 'Осталось $count минут',
      few: 'Осталось $count минуты',
      one: 'Осталась 1 минута',
    );
    return '$_temp0';
  }

  @override
  String get trashDeletingSoon => 'Скоро будет удалено';

  @override
  String get showcaseSkip => 'Пропустить';

  @override
  String get showcaseNext => 'Далее';

  @override
  String get showcaseLibraryTabsDesc =>
      'Переключайтесь между вкладками Треки, Альбомы, Исполнители и Жанры.';

  @override
  String get showcaseFilterDesc =>
      'Фильтруйте медиатеку по названию альбома, исполнителю или тегам.';

  @override
  String get showcaseLibraryMixtapeDesc =>
      'Создайте совместную сессию Mixtape или присоединитесь к ней для синхронизации воспроизведения с друзьями.';

  @override
  String get showcaseImportMediaDesc =>
      'Сканируйте папки устройства или удаленные серверы для добавления аудиофайлов.';

  @override
  String get showcaseSearchDesc =>
      'Ищите треки, альбомы и исполнителей во всей вашей музыкальной коллекции.';

  @override
  String get showcaseArtistHeaderDesc =>
      'Слушайте все треки исполнителя, перемешивайте дискографию или редактируйте данные.';

  @override
  String get showcaseArtistAlbumsFilterDesc =>
      'Быстрая фильтрация альбомов исполнителя.';

  @override
  String get showcaseAlbumHeaderDesc =>
      'Воспроизводите все треки альбома, перемешивайте или редактируйте теги метаданных.';

  @override
  String get showcaseAlbumTracksFilterDesc =>
      'Быстрая фильтрация треков внутри этого альбома.';

  @override
  String get showcaseTrashDesc =>
      'Выберите удаленные треки для восстановления в медиатеку или безвозвратного удаления.';

  @override
  String get showcasePlaylistsAddDesc =>
      'Создавайте стандартные или умные плейлисты под настроение с помощью ИИ.';

  @override
  String get showcasePlaylistHeaderDesc =>
      'Воспроизводите, перемешивайте, переименовывайте или экспортируйте плейлист.';

  @override
  String get showcasePlaylistFilterDesc =>
      'Ищите и упорядочивайте треки в этом плейлисте.';

  @override
  String get showcaseNowPlayingScrubberDesc =>
      'Перематывайте трек и следите за прогрессом воспроизведения.';

  @override
  String get showcaseNowPlayingControlsDesc =>
      'Управляйте воспроизведением, переключайте треки и режимы перемешивания или повтора.';

  @override
  String get showcaseNowPlayingQueueDesc =>
      'Откройте очередь воспроизведения для просмотра, изменения порядка и управления следующими треками.';

  @override
  String get showcaseNowPlayingLyricsDesc =>
      'Переключайте синхронизированные тексты песен или просматривайте описание эпизода подкаста.';

  @override
  String get showcaseNowPlayingSleepTimerDesc =>
      'Установите таймер сна, чтобы приостановить воспроизведение через время или в конце трека.';

  @override
  String get showcaseLrcTrackPickerDesc =>
      'Найдите трек в медиатеке для привязки этого файла текстов LRC.';

  @override
  String get showcaseLyricsSaveDesc =>
      'Сохраняйте синхронизированные временные метки LRC в теги аудио или файл.';

  @override
  String get showcaseLyricsWaveformDesc =>
      'Прокручивайте звуковую волну для точной подгонки временных меток.';

  @override
  String get showcaseLyricsLinesDesc =>
      'Нажимайте на строки для синхронизации текста с воспроизведением в реальном времени.';

  @override
  String get showcaseRemoteAddServerDesc =>
      'Добавляйте удаленные серверы потоковой передачи WebDAV, Subsonic или Plex.';

  @override
  String get showcaseRemoteServersDesc =>
      'Просматривайте удаленные библиотеки, слушайте онлайн или скачивайте треки.';

  @override
  String get showcaseRemoteServerTypeDesc =>
      'Выберите протокол сервера: SFTP для прямого доступа по SSH, Subsonic или Plex.';

  @override
  String get showcaseRemoteBrowsePathDesc =>
      'Текущий путь к удаленному каталогу и имя сервера.';

  @override
  String get showcaseRemoteBrowseActionsDesc =>
      'Импортируйте удаленные аудиофайлы в медиатеку или просматривайте активные загрузки.';

  @override
  String get showcaseRemoteDownloadsDesc =>
      'Отслеживайте активные, ожидающие, неудачные и завершенные загрузки.';

  @override
  String get showcaseRemoteImportsDesc =>
      'Следите за синхронизацией, извлечением тегов и индексацией удаленных треков.';

  @override
  String get showcaseRssFeedHeaderDesc =>
      'Просматривайте сведения о подкасте, слушайте последний выпуск или обновляйте ленту.';

  @override
  String get showcaseRssFeedSearchDesc =>
      'Ищите выпуски и сортируйте их по дате публикации.';

  @override
  String get showcaseAppearanceThemeDesc =>
      'Выберите системную, светлую или темную тему оформления.';

  @override
  String get showcaseAppearanceLayoutDesc =>
      'Переключайтесь между компактным списком и плитками медиа.';

  @override
  String get showcaseColorSchemeDesc =>
      'Выберите цветовую палитру акцентов для интерфейса Ember Audio.';

  @override
  String get showcaseVisualizerStyleDesc =>
      'Выберите стиль визуализатора: полосы, волна, круговой спектр или полосы обложки.';

  @override
  String get showcasePlaybackQualityDesc =>
      'Установите качество звука по умолчанию для удаленного воспроизведения.';

  @override
  String get showcasePlaybackBehaviorDesc =>
      'Включите восстановление позиции воспроизведения и плавное переключение между треками.';

  @override
  String get showcaseDownloadsQualityDesc =>
      'Выберите формат и битрейт аудио для сохранения офлайн.';

  @override
  String get showcaseDownloadsConcurrencyDesc =>
      'Ограничьте количество параллельных загрузок для экономии трафика и батареи.';

  @override
  String get showcaseRssAutoCheckDesc =>
      'Автоматически проверять наличие новых выпусков подкастов в фоновом режиме.';

  @override
  String get showcaseRssAutoDownloadDesc =>
      'Автоматически скачивать новые выпуски при их публикации.';

  @override
  String get showcaseOffloadDownloadsDesc =>
      'Автоматически удалять давно не прослушивавшиеся загрузки для освобождения места.';

  @override
  String get showcaseTrashBinDesc =>
      'Управляйте удаленными треками, восстанавливайте их или очищайте корзину.';

  @override
  String get showcaseCrashReportingDesc =>
      'Включить или отключить отправку анонимных отчетов об ошибках и телеметрии.';

  @override
  String get showcaseMixtapeHostDesc =>
      'Создайте сессию совместного прослушивания для трансляции музыки и синхронизации с друзьями.';

  @override
  String get showcaseMixtapeJoinDesc =>
      'Присоединяйтесь к активной сессии Mixtape с помощью 6-значного PIN-кода или QR-кода.';

  @override
  String get showcaseEqualizerEnableDesc =>
      'Включите или отключите пользовательский эквалайзер и обработку звука DSP.';

  @override
  String get showcaseEqualizerPresetsDesc =>
      'Выбирайте готовые пресеты, такие как Bass Boost, Vocal, Rock, или сохраняйте собственные.';

  @override
  String get showcaseEqualizerBandsDesc =>
      'Точно настраивайте полосы частот, чтобы адаптировать звучание под свой вкус.';

  @override
  String get showcaseScrobblingLastFmDesc =>
      'Подключите учетную запись Last.fm для автоматического скробблинга и синхронизации истории.';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      'Введите токен ListenBrainz для отправки открытых данных о прослушивании и получения статистики.';

  @override
  String get showcaseNowPlayingSpeedDesc =>
      'Регулируйте скорость воспроизведения от 0.5x до 2.0x.';

  @override
  String get showcaseAppearanceDensityDesc =>
      'Настраивайте плотность информации и интервалы в списках и элементах интерфейса.';

  @override
  String get showcasePlaybackCrossfadeDesc =>
      'Включите плавное перекрестное затухание (кроссфейд) между треками.';

  @override
  String get showcasePlaybackNormalizeDesc =>
      'Автоматически выравнивайте громкость, предотвращая перепады между разными альбомами.';

  @override
  String get showcasePlaybackMoodPlaylistDesc =>
      'Автоматически обновляйте смарт-плейлисты настроения по мере изменения ваших вкусов.';

  @override
  String get showcasePlaybackOfflineOnlyDesc =>
      'Ограничьте воспроизведение локально загруженными треками при отсутствии Wi-Fi.';

  @override
  String get showcasePlaybackEqualizerDesc =>
      'Откройте графический эквалайзер для настройки частот, пресетов и усиления басов.';

  @override
  String get showcaseDownloadsWifiOnlyDesc =>
      'Экономьте мобильный трафик, разрешив загрузки и проверку обновлений только по Wi-Fi.';

  @override
  String get showcaseDownloadsNotificationsDesc =>
      'Получайте уведомления и интерактивные статусы о ходе загрузки.';

  @override
  String get showcaseDownloadsIncompatibleDesc =>
      'Автоматически скрывайте несовместимые с плеером файлы при просмотре сервера.';

  @override
  String get showcaseDownloadsDeleteCompletedDesc =>
      'Автоматически удаляйте загруженные выпуски подкастов после завершения прослушивания.';

  @override
  String get showcaseDownloadsClearCacheDesc =>
      'Очистите кэш и завершенные загрузки для освобождения памяти устройства.';

  @override
  String get showcaseRssFrequencyDesc =>
      'Выберите частоту проверки новых выпусков в подкаст-лентах.';

  @override
  String get showcaseRssNotificationDesc =>
      'Получайте push-уведомления при появлении новых выпусков подкастов.';

  @override
  String get showcaseLibraryGroupingDesc =>
      'Выберите основной способ группировки исполнителей: по исполнителю трека или альбома.';

  @override
  String get showcaseRegenerateThumbnailsDesc =>
      'Пересоздайте все миниатюры обложек для ускорения загрузки медиатеки.';

  @override
  String get showcasePrivacyPolicyDesc =>
      'Ознакомьтесь с политикой конфиденциальности и защитой персональных данных.';

  @override
  String get showcaseTermsOfUseDesc =>
      'Просмотрите стандартное лицензионное соглашение Apple (EULA) и условия использования.';

  @override
  String get showcaseAboutLegalDesc =>
      'Просмотрите сведения о версии приложения, лицензии с открытым кодом и правовую информацию.';

  @override
  String get showcaseExportDiagnosticsDesc =>
      'Создайте и экспортируйте диагностический отчет и состояние устройства для устранения неполадок.';

  @override
  String get showcaseResetToursDesc =>
      'Сбросьте обучающие подсказки, чтобы просмотреть руководства заново.';

  @override
  String get showcaseScrobblePrefsDesc =>
      'Управляйте скробблингом подкастов и ограничьте отправку данных сетью Wi-Fi.';

  @override
  String get showcaseScrobbleQueueDesc =>
      'Просматривайте отложенные скробблы в офлайн-очереди и отправьте их на сервер.';

  @override
  String get showcaseEqualizerToneDesc =>
      'Усиливайте низкие частоты (бас) или делайте ярче высокие частоты отдельными регуляторами.';

  @override
  String get showcaseMiniPlayerFavoriteDesc =>
      'Нажмите на значок сердца, чтобы быстро добавить трек в избранное или удалить его.';

  @override
  String get showcaseAlbumFavoriteDesc =>
      'Нажмите на значок сердца, чтобы быстро добавить альбом в избранное или удалить его.';

  @override
  String get resetFeatureTours => 'Сбросить подсказки по функциям';

  @override
  String get resetFeatureToursSubtitle =>
      'Включить интерактивные обучающие подсказки на всех страницах';

  @override
  String get featureToursResetSuccess =>
      'Подсказки по функциям сброшены. Они появятся снова на каждой странице.';

  @override
  String get pauseEpisode => 'Приостановить выпуск';

  @override
  String noEpisodesMatching(String query) {
    return 'Нет выпусков, соответствующих «$query»';
  }

  @override
  String podcastEpisodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count выпусков',
      many: '$count выпусков',
      few: '$count выпуска',
      one: '1 выпуск',
    );
    return '$_temp0';
  }

  @override
  String get pullDownToRefreshFeed => 'Потяните вниз для обновления ленты';

  @override
  String get episodeDescription => 'Описание эпизода';

  @override
  String get noDescriptionAvailable => 'Описание для этого эпизода недоступно.';

  @override
  String get enableNotifications => 'Включить уведомления';

  @override
  String get disableNotifications => 'Отключить уведомления';

  @override
  String get enableAutoDownload => 'Включить автоскачивание';

  @override
  String get disableAutoDownload => 'Отключить автоскачивание';

  @override
  String get viewDescription => 'Посмотреть описание';

  @override
  String get viewDownloaded => 'Показать скачанные';

  @override
  String get viewAll => 'Показать все';

  @override
  String get downloaded => 'Скачано';

  @override
  String get noDownloadedEpisodes => 'Нет скачанных эпизодов';

  @override
  String get proUnlockedTitle =>
      '🔥 Добро пожаловать в Ember Pro! Cloud Mixtapes разблокирован.';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated =>
      'Все премиум-функции теперь разблокированы. Играйте вместе с друзьями через облачный ретранслятор!';

  @override
  String get proPaywallHeadline => 'Создавайте Cloud Mixtapes\nотовсюду';

  @override
  String get proPaywallSubheadline =>
      'Слушайте вместе с друзьями через любые сети Wi-Fi и мобильный интернет без настроек.';

  @override
  String get proFeatureCrossNetworkRelayTitle => 'Межсетевой ретранслятор';

  @override
  String get proFeatureCrossNetworkRelayDesc =>
      'Гости подключаются мгновенно по 6-значному коду из любой сети.';

  @override
  String get proFeatureSyncPlaybackTitle => 'Синхронизация менее 50 мс';

  @override
  String get proFeatureSyncPlaybackDesc =>
      'На базе Cloudflare Durable Objects для очереди и голосования без задержек.';

  @override
  String get proFeatureArtworkStreamingTitle =>
      'Трансляция обложек в реальном времени';

  @override
  String get proFeatureArtworkStreamingDesc =>
      'Автоматически кодирует и передает обложки высокого разрешения гостям.';

  @override
  String get proFeatureUnlimitedFriendsTitle => 'Неограниченно друзей';

  @override
  String get proFeatureUnlimitedFriendsDesc =>
      'Подписка Pro нужна только хосту — все друзья подключаются бесплатно.';

  @override
  String get proPlanAnnual => 'Годовой';

  @override
  String get proPlanAnnualBadge => 'ВЫГОДНО • СКИДКА 68%';

  @override
  String get proPlanMonthly => 'Месячный';

  @override
  String get proPlanMonthlyBadge => 'СКИДКА 30%';

  @override
  String get proPlanWeekly => 'Недельный';

  @override
  String get proPlanWeeklySubtitle => 'Гибко, отмена в любое время';

  @override
  String get proConnectingToStore =>
      'Подключение к магазину... (Настройте StoreKit IAP в App Store Connect)';

  @override
  String get proContinueButton => 'Продолжить с Ember Pro';

  @override
  String get restorePurchases => 'Восстановить покупки';

  @override
  String get notNow => 'Не сейчас';

  @override
  String get proSubscriptionDisclaimer =>
      'Подписка продлевается автоматически. Отменить можно в любое время в настройках Apple App Store или Google Play.';

  @override
  String get termsOfUseEula => 'Условия использования (EULA)';

  @override
  String get cloudRelayServer => 'Облачный сервер-ретранслятор';

  @override
  String get cloudRelayServerNotice =>
      'Официальный сервер (api.emberaud.io) требует подписки Ember Pro. Если вы развернули свой сервер на Cloudflare или VPS, укажите свой домен для бесплатного хостинга.';

  @override
  String get customServerDomain => 'Собственный домен сервера';

  @override
  String get customServerDomainHint => 'напр. mixtape.vashdomen.ru';

  @override
  String get resetToDefault => 'Сбросить по умолчанию';

  @override
  String get mixtapeSessions => 'Сессии Mixtape';

  @override
  String get collaborativeListening => 'Совместное прослушивание';

  @override
  String get collaborativeListeningSubtitle =>
      'Слушайте вместе через облако или локальный Wi-Fi без учетных записей.';

  @override
  String get startMixtape => 'Создать Mixtape';

  @override
  String get startMixtapeSubtitle =>
      'Управляйте воспроизведением, позволяя друзьям добавлять треки и голосовать';

  @override
  String get hostDisplayName => 'Имя хоста';

  @override
  String get hostDisplayNameHint => 'напр. Alex';

  @override
  String get cloud => 'Облако';

  @override
  String get selfHostedBadge => 'СВОЙ СЕРВЕР';

  @override
  String get localWiFi => 'Локальный Wi-Fi';

  @override
  String get startMixtapeButton => 'Запустить Mixtape';

  @override
  String get joinMixtape => 'Присоединиться к Mixtape';

  @override
  String get joinMixtapeSubtitle =>
      'Подключитесь к сессии рядом или введите PIN-код';

  @override
  String get findAndJoinSessions => 'Найти сессии и войти';

  @override
  String addedToMixtapeTrack(String title) {
    return 'Добавлено в Mixtape: $title';
  }

  @override
  String get typeAboveToSearchHost =>
      'Введите запрос выше для поиска по библиотеке хоста';

  @override
  String noTracksFoundMatching(String query) {
    return 'Треки по запросу \"$query\" не найдены';
  }

  @override
  String get changeYourNickname => 'Изменить ваш псевдоним';

  @override
  String get nickname => 'Псевдоним';

  @override
  String get enterYourNickname => 'Введите ваш псевдоним';

  @override
  String get mixtapeSession => 'Сессия Mixtape';

  @override
  String get notConnectedToMixtape => 'Нет подключения к сессии Mixtape';

  @override
  String hostMixtapeTitle(String nickname) {
    return 'Mixtape от $nickname';
  }

  @override
  String get searchHostLibraryAndAdd => 'Искать в библиотеке хоста и добавлять';

  @override
  String get nowPlayingOnHost => 'СЕЙЧАС ИГРАЕТ У ХОСТА';

  @override
  String get noTrackPlaying => 'Ничего не играет';

  @override
  String get waitingForHostMusic => 'Ожидание запуска музыки хостом...';

  @override
  String get yourIdentity => 'ВАШ ПРОФИЛЬ';

  @override
  String get nameLockedByHost => 'Имя заблокировано хостом';

  @override
  String get locked => 'Заблокировано';

  @override
  String get rename => 'Переименовать';

  @override
  String get lockedByHost => 'Заблокировано хостом';

  @override
  String participantsHeaderCount(int count) {
    return 'УЧАСТНИКИ ($count)';
  }

  @override
  String get youBadge => 'Вы';

  @override
  String get hostBadge => 'Хост';

  @override
  String get renameYourself => 'Изменить псевдоним';

  @override
  String get leaveMixtape => 'Выйти из Mixtape';

  @override
  String get manageGuest => 'Управление гостем';

  @override
  String get guestNickname => 'Псевдоним гостя';

  @override
  String get enterNewNickname => 'Введите новый псевдоним';

  @override
  String get lockName => 'Заблокировать имя';

  @override
  String get preventGuestRenaming => 'Запретить гостю переименовывать себя';

  @override
  String get mixtapeHost => 'Хост Mixtape';

  @override
  String get noActiveHostSession => 'Нет активной сессии хоста';

  @override
  String get cloudHostingBadge => 'ОБЛАЧНЫЙ ХОСТИНГ';

  @override
  String get hostingBadge => 'ХОСТИНГ';

  @override
  String get roomCodeHeader => 'КОД КОМНАТЫ';

  @override
  String get roomPinHeader => 'PIN КОМНАТЫ';

  @override
  String get copyCode => 'Скопировать код';

  @override
  String get copyPin => 'Скопировать PIN';

  @override
  String get roomCodeCopied => 'Код комнаты скопирован в буфер';

  @override
  String get roomPinCopied => 'PIN комнаты скопирован в буфер';

  @override
  String get scanToJoinCloud =>
      'Отсканируйте или откройте ссылку отовсюду для входа';

  @override
  String get scanToJoinLocal =>
      'Отсканируйте через Ember Audio для подключения';

  @override
  String get directJoinLink => 'Прямая ссылка для входа';

  @override
  String get webCompanion => 'Веб-компаньон';

  @override
  String get copyLink => 'Скопировать ссылку';

  @override
  String get joinLinkCopied => 'Ссылка скопирована в буфер';

  @override
  String get sessionPermissions => 'ПРАВА СЕССИИ';

  @override
  String get guestPlaybackControls => 'Управление воспроизведением для гостей';

  @override
  String get allowGuestsToControlPlayback =>
      'Разрешить гостям ставить на паузу, включать и переключать';

  @override
  String get queueReordering => 'Изменение порядка очереди';

  @override
  String get allowGuestsToReorderQueue =>
      'Разрешить гостям менять порядок воспроизведения';

  @override
  String get guestTrackSubmissions => 'Добавление треков гостями';

  @override
  String get allowGuestsToSubmitTracks =>
      'Разрешить гостям искать и добавлять треки';

  @override
  String get nameLocked => 'Имя заблокировано';

  @override
  String get unlockGuestName => 'Разблокировать имя гостя';

  @override
  String get lockGuestName => 'Заблокировать имя гостя';

  @override
  String get renameGuest => 'Переименовать гостя';

  @override
  String get removeParticipant => 'Удалить участника';

  @override
  String get endMixtapeSession => 'Завершить сессию Mixtape';

  @override
  String get invalidMixtapeQrCode => 'Неверный QR-код Mixtape';

  @override
  String get cloudCodeTab => 'Облачный код';

  @override
  String get nearbyWifiTab => 'Wi-Fi рядом';

  @override
  String get manualIpTab => 'Ручной ввод IP';

  @override
  String get yourNicknameOptional => 'Ваш псевдоним (необязательно)';

  @override
  String get nicknameNatoHint => 'По умолчанию буква NATO (напр. Alfa)';

  @override
  String get scanQrCodeToJoin => 'Сканировать QR-код для входа';

  @override
  String get cloudRoomCodeHeader => 'ОБЛАЧНЫЙ КОД КОМНАТЫ';

  @override
  String get enterRoomCodePrompt => 'Введите 6-значный код комнаты от хоста.';

  @override
  String get sixLetterRoomCode => '6-значный код комнаты';

  @override
  String get pleaseEnterValidRoomCode =>
      'Пожалуйста, введите корректный 6-значный код комнаты';

  @override
  String get joinCloudMixtape => 'Подключиться к Cloud Mixtape';

  @override
  String get scanningLocalWifiForMixtapes =>
      'Поиск Mixtape в локальной сети Wi-Fi...';

  @override
  String get foundSessionsHeader => 'НАЙДЕННЫЕ СЕССИИ';

  @override
  String get directWifiHeader => 'ПРЯМОЕ ПОДКЛЮЧЕНИЕ ПО WI-FI';

  @override
  String get hostIpAddress => 'IP-адрес хоста';

  @override
  String get hostIpHint => 'напр. 192.168.1.45';

  @override
  String get fourDigitRoomPin => '4-значный PIN комнаты';

  @override
  String get roomPinHint => 'напр. 7842';

  @override
  String get pleaseEnterHostIpAndPin => 'Пожалуйста, введите IP и PIN хоста';

  @override
  String get connectToSession => 'Подключиться к сессии';

  @override
  String get mixtapeLive => 'Mixtape Live';

  @override
  String get mixtapeActive => 'Mixtape активен';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return 'Добавлено $nickname';
  }

  @override
  String get replay10s => 'Назад на 10 сек';

  @override
  String get forward10s => 'Вперед на 10 сек';

  @override
  String get noTracksInLibrary => 'В библиотеке нет треков';

  @override
  String get importSomeMusicFirst => 'Сначала добавьте музыку';

  @override
  String noTracksMatchingQuery(String query) {
    return 'Нет треков по запросу \"$query\"';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return 'Невозможно воспроизвести \"$title\" без подключения к Интернету.';
  }

  @override
  String get viewTracks => 'Посмотреть треки';

  @override
  String get inLibrary => 'В библиотеке';

  @override
  String get statusPlayed => 'Прослушано';

  @override
  String versionWithBuild(String version, String build) {
    return 'Версия $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return 'Версия $version';
  }

  @override
  String get madeWithLove => 'Сделано с ❤️ людьми.';

  @override
  String get searchSongsArtistsAlbumsHint =>
      'Поиск треков, артистов, альбомов...';

  @override
  String get join => 'Войти';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return 'Подключено к вашему собственному ретранслятору на $host.';
  }

  @override
  String get mixtapeCloudGuestsInfo =>
      'Гости могут подключиться через мобильные данные или любую сеть Wi-Fi по 6-значному коду комнаты.';

  @override
  String get mixtapeLocalWifiGuestsInfo =>
      'Гости должны находиться в одной локальной сети Wi-Fi.';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return 'Ретранслятор: $host (Пользовательский бесплатный)';
  }

  @override
  String get mixtapeOfficialRelayStatus =>
      'Ретранслятор: api.emberaud.io (Официальный)';

  @override
  String get sleepTimer => 'Таймер сна';

  @override
  String get sleepTimerTurnOff => 'Выключить таймер';

  @override
  String get sleepTimerEndOfTrack => 'В конце текущего трека';

  @override
  String get sleepTimerEndOfEpisode => 'В конце текущего эпизода';

  @override
  String get sleepTimerFadeOut => 'Плавное затухание';

  @override
  String get sleepTimerFadeOutDesc =>
      'Постепенно снижает громкость в течение последних 30 секунд';

  @override
  String get sleepTimerCustom => 'Своё время';

  @override
  String get sleepTimerAdd5Min => '+5 мин';

  @override
  String get sleepTimerAdd15Min => '+15 мин';

  @override
  String get sleepTimerCancelled => 'Таймер сна выключен';

  @override
  String sleepTimerSetFor(String time) {
    return 'Таймер сна установлен на $time';
  }

  @override
  String sleepTimerActive(String time) {
    return 'Таймер сна: $time';
  }

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минут',
      many: '$count минут',
      few: '$count минуты',
      one: '1 минута',
    );
    return '$_temp0';
  }

  @override
  String get equalizer => 'Эквалайзер';

  @override
  String get equalizerEnable => 'Включить эквалайзер';

  @override
  String get equalizerDescription =>
      'Настройка 10-полосной частотной характеристики и регуляторов тембра';

  @override
  String get equalizerPresets => 'Пресеты';

  @override
  String get equalizerPreset => 'Пресет';

  @override
  String get equalizerReset => 'Сброс';

  @override
  String get equalizerSavePreset => 'Сохранить пресет';

  @override
  String get equalizerPresetName => 'Название пресета';

  @override
  String get equalizerDeletePreset => 'Удалить пресет';

  @override
  String get equalizerCustom => 'Пользовательский';

  @override
  String get equalizerToneControls => 'Тембр';

  @override
  String get equalizerBassBoost => 'Усиление басов';

  @override
  String get equalizerTrebleBoost => 'Высокие частоты';

  @override
  String get equalizerPresetFlat => 'Плоский';

  @override
  String get equalizerPresetAcoustic => 'Акустика';

  @override
  String get equalizerPresetBassBooster => 'Усилитель басов';

  @override
  String get equalizerPresetBassReducer => 'Подавитель басов';

  @override
  String get equalizerPresetClassical => 'Классика';

  @override
  String get equalizerPresetElectronic => 'Электроника';

  @override
  String get equalizerPresetHipHop => 'Хип-хоп';

  @override
  String get equalizerPresetPop => 'Поп';

  @override
  String get equalizerPresetRock => 'Рок';

  @override
  String get equalizerPresetVocalBoost => 'Усиление вокала';

  @override
  String equalizerPresetSaved(String name) {
    return 'Пресет «$name» сохранен';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return 'Пресет «$name» удален';
  }

  @override
  String get favorites => 'Избранное';

  @override
  String get favorite => 'Избранное';

  @override
  String get addToFavorites => 'Добавить в избранное';

  @override
  String get removeFromFavorites => 'Удалить из избранного';

  @override
  String get addedToFavorites => 'Добавлено в избранное';

  @override
  String get removedFromFavorites => 'Удалено из избранного';

  @override
  String get favoritesDescription => 'Ваши любимые треки';

  @override
  String get noFavoritesYet => 'В избранном пока ничего нет';

  @override
  String get noFavoritesYetDesc =>
      'Нажмите на значок сердца на любой песне, чтобы добавить её в избранное';

  @override
  String get audioOutput => 'Аудиовыход';

  @override
  String get wirelessAudio => 'Беспроводное аудио';

  @override
  String get standardAudioOutput => 'Встроенный / проводной выход';

  @override
  String get speaker => 'Динамик';

  @override
  String get headphones => 'Наушники';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get castAudio => 'Cast / Беспроводное аудио';

  @override
  String connectedTo(String device) {
    return 'Подключено к $device';
  }

  @override
  String get airPlayOrBluetooth => 'AirPlay и Bluetooth';

  @override
  String get switchAudioDevice => 'Сменить аудиоустройство';

  @override
  String get activeRoute => 'Активно';

  @override
  String get offlineOnlyWhenNoWifi =>
      'Воспроизводить только загруженное без Wi-Fi / в режиме полета';

  @override
  String get offlineOnlyWhenNoWifiDesc =>
      'Предотвращает потоковую передачу удаленных файлов в режиме полета или без Wi-Fi.';

  @override
  String get trackNotDownloadedForOfflinePlayback =>
      'Трек не загружен для воспроизведения офлайн.';

  @override
  String get scrobbling => 'Скробблинг';

  @override
  String get enableLastFm => 'Включить Last.fm';

  @override
  String get enableListenBrainz => 'Включить ListenBrainz';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Учетная запись Last.fm';

  @override
  String get lastFmCredentialsNotice =>
      'Ваши учетные данные передаются только в Last.fm и никогда не передаются третьим лицам.';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'Учетная запись ListenBrainz';

  @override
  String get listenBrainzCredentialsNotice =>
      'Ваш токен передается только в ListenBrainz и никогда не передается третьим лицам.';

  @override
  String get logInToScrobble =>
      'Войдите, чтобы скробблить историю прослушиваний';

  @override
  String get enterUserToken =>
      'Введите токен пользователя из профиля ListenBrainz';

  @override
  String authenticatedAs(String username) {
    return 'Подключено как $username';
  }

  @override
  String get notConnected => 'Не подключено';

  @override
  String get connect => 'Подключить';

  @override
  String get userToken => 'Токен пользователя';

  @override
  String get scrobblePodcasts => 'Скробблить подкасты';

  @override
  String get scrobblePodcastsDesc =>
      'Отправлять историю воспроизведения выпусков подкастов';

  @override
  String get scrobbleWifiOnly => 'Скробблить только по Wi-Fi';

  @override
  String get scrobbleWifiOnlyDesc =>
      'Сохранять скробблы в мобильной сети и отправлять при подключении к Wi-Fi';

  @override
  String get pendingScrobbles => 'Ожидающие скробблы';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ожидающих скробблов',
      few: '$countString ожидающих скроббла',
      one: '$countString ожидающий скроббл',
      zero: 'Нет ожидающих скробблов',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc =>
      'Офлайн-скробблы синхронизируются автоматически при подключении';

  @override
  String get flushScrobblesNow => 'Синхронизировать сейчас';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Синхронизировано $countString скробблов',
      few: 'Синхронизировано $countString скроббла',
      one: 'Синхронизирован $countString скроббл',
      zero: 'Нет скробблов для синхронизации',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => 'Экспорт диагностического отчета';

  @override
  String get exportDiagnosticReportSubtitle =>
      'Создание и отправка анонимного отчета для устранения неполадок';

  @override
  String get termsOfUseSubtitle =>
      'Стандартное EULA Apple (для App Store; исходный код под AGPL-3.0)';

  @override
  String get viewOnline => 'Просмотреть онлайн';

  @override
  String get offload => 'Сгрузить';

  @override
  String trackOffloaded(String title) {
    return 'Трек «$title» сгружен';
  }

  @override
  String offloadedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сгружено $count треков',
      many: 'Сгружено $count треков',
      few: 'Сгружено $count трека',
      one: 'Сгружен 1 трек',
    );
    return '$_temp0';
  }

  @override
  String offloadingTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сгрузка $count треков...',
      many: 'Сгрузка $count треков...',
      few: 'Сгрузка $count треков...',
      one: 'Сгрузка 1 трека...',
    );
    return '$_temp0';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $count (осталось $duration)',
      many: 'Осталось $count (осталось $duration)',
      few: 'Осталось $count (осталось $duration)',
      one: 'Остался 1 (осталось $duration)',
    );
    return '$_temp0';
  }

  @override
  String get libraryGroupAlbum => 'Альбом';

  @override
  String get offlineOnlyDuration => 'Оставлять включённым';

  @override
  String get offlineOnlyDurationUntilTurnedOff => 'Пока не выключу';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc =>
      'Остаётся активным, пока вы не выключите эту настройку.';

  @override
  String get offlineOnlyDuration30Min => '30 минут';

  @override
  String get offlineOnlyDuration1Hour => '1 час';

  @override
  String get offlineOnlyDuration2Hours => '2 часа';

  @override
  String get offlineOnlyDuration4Hours => '4 часа';

  @override
  String get offlineOnlyDuration8Hours => '8 часов';

  @override
  String get offlineOnlyDuration12Hours => '12 часов';

  @override
  String get offlineOnlyDuration24Hours => '24 часа';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return 'Автоматически выключится в $time.';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return 'Автоматически выключится завтра в $time.';
  }

  @override
  String get downloadAllTracks => 'Скачать все треки';

  @override
  String get mixtapeQueueDialogTitle => 'Очередь Mixtape';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'следующих треков: $count',
      one: '1 следующий трек',
    );
    return 'В вашей очереди сейчас $_temp0. Начать новую очередь или использовать текущую для этой сессии Mixtape?';
  }

  @override
  String get startNewQueue => 'Новая очередь';

  @override
  String get useCurrentQueue => 'Текущая очередь';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return 'Введите 4-значный PIN-код с устройства хоста, чтобы присоединиться к $sessionName.';
  }

  @override
  String get confirmExternalHostTitle => 'Подключиться к хосту?';

  @override
  String confirmExternalHostMessage(String host) {
    return 'Этот QR-код указывает на $host. Присоединяйтесь только к сессиям Mixtape людей, которым вы доверяете.';
  }

  @override
  String get hideFromMixtapeSearch => 'Скрыть из поиска Mixtape';

  @override
  String get unhideFromMixtapeSearch => 'Показать в поиске Mixtape';

  @override
  String get hiddenFromMixtapeSearch => 'Скрыто из поиска Mixtape';

  @override
  String get unhiddenFromMixtapeSearch => 'Отображается в поиске Mixtape';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      'Оставьте Ember открытым или включите трек, чтобы гости в Wi-Fi могли оставаться на связи и искать музыку.';

  @override
  String get keepScreenOn => 'Не выключать экран';

  @override
  String get keepScreenOnWhileHostingSubtitle =>
      'Не блокировать экран автоматически во время этой сессии Mixtape';

  @override
  String get keepScreenOnDefaultSubtitle =>
      'Автоматически оставлять экран включённым при хостинге Mixtape';

  @override
  String get mixtapeSectionGuestSearch => 'Поиск гостей и контент';

  @override
  String get mixtapeSectionHostingDefaults => 'Настройки хостинга по умолчанию';

  @override
  String get mixtapeSectionDefaultPermissions => 'Права сессии по умолчанию';

  @override
  String get mixtapeSectionSessionLimits => 'Ограничения сессии';

  @override
  String get mixtapeSectionNetworkRelay => 'Сеть и ретранслятор';

  @override
  String get mixtapeHiddenItemsTitle => 'Скрыто из поиска Mixtape';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return 'Скрыто: $count';
  }

  @override
  String get mixtapeHiddenItemsNone => 'Нет';

  @override
  String get mixtapeHiddenItemsEmpty =>
      'Нет треков, альбомов или исполнителей, скрытых из поиска Mixtape.';

  @override
  String get mixtapeUnhideAll => 'Показать всё';

  @override
  String get mixtapeUnhideAllConfirm =>
      'Снова показать все скрытые треки, альбомы и исполнителей в поиске Mixtape?';

  @override
  String get mixtapeHideExplicit => 'Скрывать треки с ненормативной лексикой';

  @override
  String get mixtapeHideExplicitSubtitle =>
      'Исключать треки с пометкой Explicit из поиска и запросов гостей';

  @override
  String get mixtapeDefaultHostNickname => 'Имя хоста по умолчанию';

  @override
  String get mixtapeDefaultHostingMode => 'Режим хостинга по умолчанию';

  @override
  String get mixtapeQueueStartBehavior => 'Очередь при запуске';

  @override
  String get mixtapeQueueBehaviorAsk => 'Спрашивать каждый раз';

  @override
  String get mixtapeQueueBehaviorStartNew => 'Всегда начинать новую очередь';

  @override
  String get mixtapeQueueBehaviorUseCurrent =>
      'Всегда использовать текущую очередь';

  @override
  String get guestTrackRemoval => 'Удаление треков гостями';

  @override
  String get allowGuestsToRemoveTracks =>
      'Разрешить гостям удалять любые треки из очереди';

  @override
  String get lockGuestNicknamesByDefault =>
      'Блокировать имена гостей по умолчанию';

  @override
  String get lockGuestNicknamesByDefaultSubtitle =>
      'Оставлять назначенные имена гостей заблокированными до разблокировки хостом';

  @override
  String get mixtapeMaxGuests => 'Макс. гостей';

  @override
  String get mixtapeMaxQueueLength => 'Макс. длина очереди';

  @override
  String get mixtapeLocalServerPort => 'Порт локального Wi-Fi сервера';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535 (по умолчанию 8080)';

  @override
  String get mixtapeInvalidPortRange => 'Введите порт от 1024 до 65535.';

  @override
  String get screenOrientation => 'Ориентация экрана';

  @override
  String get orientationSystem => 'Автоматически';

  @override
  String get orientationSystemSubtitle => 'Следовать за поворотом устройства.';

  @override
  String get orientationPortrait => 'Книжная';

  @override
  String get orientationPortraitSubtitle =>
      'Зафиксировать приложение в вертикальной ориентации.';

  @override
  String get orientationLandscape => 'Альбомная';

  @override
  String get orientationLandscapeSubtitle =>
      'Зафиксировать приложение в горизонтальной ориентации.';

  @override
  String get showcaseAppearanceOrientationDesc =>
      'Выберите, будет ли приложение поворачиваться автоматически или останется в книжной или альбомной ориентации.';

  @override
  String get sourceCodeAndLicenseTitle => 'Исходный код и лицензия (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'Свободное ПО под GNU AGPL-3.0 · Открыть код на GitHub';

  @override
  String get showcaseSourceCodeDesc =>
      'Откройте публичный репозиторий исходного кода Ember Audio и лицензию GNU AGPL-3.0.';

  @override
  String get aboutLicenseTitle => 'Лицензия и исходный код';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC.\nEmber Audio — свободное ПО под лицензией GNU Affero General Public License v3.0 или выше (AGPL-3.0-or-later) с исключениями раздела 7 для публикации в магазинах приложений и SDK платформ. Вы можете распространять и изменять его на условиях AGPL-3.0. Программа предоставляется БЕЗ КАКИХ-ЛИБО ГАРАНТИЙ.';

  @override
  String get aboutMediaEngineCreditsBody =>
      'Воспроизведение аудио динамически использует FFmpeg (GNU LGPL-3.0+) и libmpv (GNU LGPL-2.1+) через media_kit_libs_audio. Полные тексты AGPL-3.0, LGPL-3.0, LGPL-2.1 и сторонних лицензий доступны ниже в разделе «Лицензии с открытым исходным кодом».';

  @override
  String get sourceCodeGithub => 'Исходный код (GitHub)';

  @override
  String get licenseAgplLabel => 'Лицензия (AGPL-3.0)';

  @override
  String get downloadStorageLimit => 'Лимит хранилища загрузок';

  @override
  String get downloadStorageLimitDesc =>
      'Максимум места для загруженного аудио. На устройстве всегда остаётся свободным не менее 500 МБ.';

  @override
  String get downloadStorageLimitUnlimited => 'Без ограничений';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb ГБ';
  }

  @override
  String downloadStorageUsage(String used) {
    return 'Занято $used';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return 'Занято $used из $limit';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      'Ограничьте объём локального хранилища для загруженных треков и подкастов. На устройстве всегда остаётся не менее 500 МБ свободного места.';

  @override
  String get collapsePlayer => 'Свернуть плеер';

  @override
  String get buffering => 'Буферизация';

  @override
  String get playbackPosition => 'Позиция воспроизведения';

  @override
  String get clear => 'Очистить';

  @override
  String get done => 'Готово';

  @override
  String get edit => 'Редактировать';

  @override
  String get zoomIn => 'Увеличить';

  @override
  String get zoomOut => 'Уменьшить';

  @override
  String get switchToVisualizer => 'Переключить на визуализатор';

  @override
  String get switchToArtwork => 'Переключить на обложку';

  @override
  String get shuffleOn => 'Перемешивание: вкл.';

  @override
  String get shuffleOff => 'Перемешивание: выкл.';

  @override
  String get repeatOff => 'Повтор: выкл.';

  @override
  String get repeatAll => 'Повтор: все';

  @override
  String get repeatOne => 'Повтор: один трек';

  @override
  String get playbackStatusPlaying => 'Воспроизведение';

  @override
  String get playbackStatusPaused => 'На паузе';

  @override
  String get serverName => 'Имя сервера';

  @override
  String fieldRequired(String field) {
    return 'Поле «$field» обязательно';
  }

  @override
  String get invalidPortRange => 'Введите корректный порт (1–65535)';

  @override
  String get invalidServerUrlScheme =>
      'URL должен начинаться с http:// или https://';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get hidePassword => 'Скрыть пароль';

  @override
  String get showFrontCover => 'Показать лицевую обложку';

  @override
  String get showBackCover => 'Показать заднюю обложку';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return 'Обработка $current из $total файлов ($percent%)';
  }

  @override
  String get importProcessingLibraryFiles => 'Обработка файлов медиатеки...';

  @override
  String get getStarted => 'Начать';

  @override
  String get proPlansLoadFailed =>
      'Не удалось загрузить планы подписки из магазина. Попробуйте еще раз.';

  @override
  String proRateWeekly(String price) {
    return 'неделю по $price';
  }

  @override
  String proRateMonthly(String price) {
    return 'месяц по $price';
  }

  @override
  String proRateAnnual(String price) {
    return 'год по $price';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return 'Оплата будет списана с вашего аккаунта App Store после подтверждения покупки. Подписка автоматически продлевается каждую $rate, если не отменить ее в настройках аккаунта App Store минимум за 24 часа до окончания текущего периода. Управлять подпиской и отменять ее можно в любое время в настройках Apple ID. Нажимая «Продолжить», вы соглашаетесь с автопродлением, Условиями использования (EULA) и Политикой конфиденциальности.';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return 'Оплата будет списана с вашего аккаунта Google Play после подтверждения покупки. Подписка автоматически продлевается каждую $rate, если не отменить ее в подписках Google Play до окончания текущего периода. Исходный код Ember Audio распространяется по лицензии GNU AGPL-3.0; подписка открывает доступ к облачному ретранслятору Mixtape.';
  }

  @override
  String get loading => 'Загрузка';

  @override
  String get rssPreferSkipRewindControls => 'Предпочитать перемотку на 10 сек';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      'Показывать кнопки перемотки на 10 секунд вперед и назад вместо кнопок «Предыдущий» и «Следующий» на экране блокировки и в медиацентре';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      'Отображает кнопки перемотки на 10 секунд назад и вперед вместо переключения треков на экране блокировки и в медиацентре при воспроизведении выпусков подкастов.';
}
