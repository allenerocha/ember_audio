// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => '媒体库';

  @override
  String get tabMusic => '音乐';

  @override
  String get tabRssFeeds => 'RSS 订阅';

  @override
  String get navSearch => '搜索';

  @override
  String get navPlaylists => '播放列表';

  @override
  String get navRemote => '远程';

  @override
  String get navSettings => '设置';

  @override
  String get nowPlaying => '正在播放';

  @override
  String get play => '播放';

  @override
  String get pause => '暂停';

  @override
  String get skipNext => '下一首';

  @override
  String get skipPrevious => '上一首';

  @override
  String get shuffle => '随机播放';

  @override
  String get repeat => '循环播放';

  @override
  String get queue => '播放队列';

  @override
  String get emptyLibrary => '暂无曲目。请导入媒体或从远程服务器下载。';

  @override
  String get importMedia => '导入媒体';

  @override
  String get scanLibrary => '扫描媒体库';

  @override
  String get unknownArtist => '未知艺术家';

  @override
  String get unknownAlbum => '未知专辑';

  @override
  String get unknownTitle => '未知曲目';

  @override
  String get artists => '艺术家';

  @override
  String get albums => '专辑';

  @override
  String get appearsOn => '参与作品';

  @override
  String get songs => '歌曲';

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 位艺术家',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 张专辑',
    );
    return '$_temp0';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首歌曲',
    );
    return '$_temp0';
  }

  @override
  String get createPlaylist => '创建播放列表';

  @override
  String get generateMoodPlaylist => '生成基于心情的播放列表';

  @override
  String get importRemotePlaylist => '从服务器导入';

  @override
  String get selectServer => '选择服务器';

  @override
  String get noRemotePlaylistsFound => '在此服务器上未找到播放列表。';

  @override
  String get noRemoteServersConfigured => '未配置远程服务器。';

  @override
  String get configureServerInRemote => '请在“远程”标签页中添加服务器以导入播放列表。';

  @override
  String get importPlaylist => '导入播放列表';

  @override
  String get importingPlaylist => '正在导入播放列表...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首曲目',
    );
    return '已导入播放列表“$name”（$_temp0）';
  }

  @override
  String get selectMood => '选择心情';

  @override
  String get regeneratePlaylist => '重新生成播放列表';

  @override
  String get renamePlaylist => '重命名播放列表';

  @override
  String get deletePlaylist => '删除播放列表';

  @override
  String get playlistName => '播放列表名称';

  @override
  String get addToPlaylist => '添加到播放列表';

  @override
  String get removeFromPlaylist => '从播放列表中移除';

  @override
  String get emptyPlaylist => '此播放列表为空。';

  @override
  String get remoteServers => '远程服务器';

  @override
  String get addServer => '添加服务器';

  @override
  String get serverType => '服务器类型';

  @override
  String get token => '令牌 (Token)';

  @override
  String get editServer => '编辑服务器';

  @override
  String get host => '主机';

  @override
  String get port => '端口';

  @override
  String get username => '用户名';

  @override
  String get password => '密码';

  @override
  String get remoteRoot => '远程根目录';

  @override
  String get testConnection => '测试连接';

  @override
  String get connectionSuccess => '连接成功';

  @override
  String get connectionFailed => '连接失败';

  @override
  String get browse => '浏览';

  @override
  String get download => '下载';

  @override
  String get downloads => '下载列表';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get retry => '重试';

  @override
  String get visualizer => '音乐律动/可视化';

  @override
  String get visualizerBars => '柱状图';

  @override
  String get visualizerWaveform => '波形图';

  @override
  String get visualizerCircular => '环形';

  @override
  String get visualizerAlbumArtBars => '专辑封面柱状图';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get language => '语言';

  @override
  String get appearance => '外观';

  @override
  String get colorScheme => '配色方案';

  @override
  String get playback => '播放设置';

  @override
  String get playbackSpeed => '播放速度';

  @override
  String get streamingQuality => '流媒体质量';

  @override
  String get downloadQuality => '下载质量';

  @override
  String get audioQualityLow => '低 (96 kbps)';

  @override
  String get audioQualityMedium => '中 (160 kbps)';

  @override
  String get audioQualityHigh => '高 (320 kbps)';

  @override
  String get audioQualityLossless => '无损';

  @override
  String get errorGeneric => '出错了';

  @override
  String get confirmDelete => '确定要删除此项吗？';

  @override
  String get noServers => '未配置服务器。';

  @override
  String get downloadQueued => '已加入下载队列';

  @override
  String get downloadComplete => '下载完成';

  @override
  String get downloadFailed => '下载失败';

  @override
  String get search => '搜索';

  @override
  String get tracks => '曲目';

  @override
  String get settings => '设置';

  @override
  String get resumePlayback => '恢复播放';

  @override
  String get crossfade => '淡入淡出';

  @override
  String get normalizeVolume => '音量平滑/标准化';

  @override
  String get normalizeVolumeSubtitle => '为所有曲目设置相同的音量级别';

  @override
  String get volumeLevel => '音量级别';

  @override
  String get volumeLevelQuiet => '柔和 (-19 LUFS)';

  @override
  String get volumeLevelQuietDesc => '最大动态范围；适合安静环境';

  @override
  String get volumeLevelNormal => '标准 (-14 LUFS)';

  @override
  String get volumeLevelNormalDesc => '标准；动态范围与音量均衡';

  @override
  String get volumeLevelLoud => '高亢 (-11 LUFS)';

  @override
  String get volumeLevelLoudDesc => '较高音量配以峰值限制器；适合嘈杂环境';

  @override
  String get autoRegenerateMoodPlaylists => '自动重新生成心情播放列表';

  @override
  String get downloadOverWifiOnly => '仅限 Wi-Fi 下载';

  @override
  String get downloadOverWifiOnlyDesc => '仅在连接 Wi-Fi 时执行后台下载与更新检查';

  @override
  String get downloadNotifications => '下载通知';

  @override
  String get downloadNotificationsDesc => '在应用外显示下载进度';

  @override
  String get downloadNotificationStyle => '下载进度显示方式';

  @override
  String get downloadNotificationStyleDesc => '选择在应用外显示下载进度的方式';

  @override
  String get downloadNotificationStyleNotifications => '通知';

  @override
  String get downloadNotificationStyleLiveActivities => '实时活动';

  @override
  String get maxConcurrentDownloads => '最大同时下载数';

  @override
  String get hideIncompatibleFiles => '隐藏不兼容的文件';

  @override
  String get hideIncompatibleFilesSubtitle => '在远程浏览器中过滤掉应用无法播放的文件';

  @override
  String get incompatibleFile => '不兼容的文件';

  @override
  String get libraryAndPerformance => '媒体库与性能';

  @override
  String get regenerateArtworkThumbnails => '重新生成封面缩略图';

  @override
  String get regenerateThumbnailsSubtitle =>
      '为所有曲目生成优化后的小 (128x128)、中 (512x512) 和大 (2048x2048) 缩略图';

  @override
  String get regeneratingThumbnails => '正在后台重新生成封面缩略图...';

  @override
  String regeneratedThumbnailsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已为 $count 首曲目重新生成缩略图',
    );
    return '$_temp0';
  }

  @override
  String downloadingTab(int count) {
    return '下载中 ($count)';
  }

  @override
  String queuedTab(int count) {
    return '等待中 ($count)';
  }

  @override
  String completedTab(int count) {
    return '已完成 ($count)';
  }

  @override
  String get clearDownloadCache => '清除下载缓存';

  @override
  String get clearDownloadCacheSubtitle => '从数据库中删除所有已完成的下载记录';

  @override
  String get downloadCacheCleared => '下载缓存已清除';

  @override
  String queuedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 首曲目加入队列',
    );
    return '$_temp0';
  }

  @override
  String get deleteTracks => '删除曲目';

  @override
  String confirmDeleteTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '确定要从磁盘中永久删除这 $count 首曲目吗？',
    );
    return '$_temp0';
  }

  @override
  String get editTags => '编辑标签';

  @override
  String get musicBrainzInfo => 'MusicBrainz 信息';

  @override
  String get toggleFilter => '切换过滤器';

  @override
  String get searchSongHint => '搜索歌曲...';

  @override
  String get genres => '流派';

  @override
  String get noTracksMatchFilter => '没有符合条件的曲目';

  @override
  String discNumber(int number) {
    return '光盘 $number';
  }

  @override
  String get options => '选项';

  @override
  String get trackInfo => '曲目信息';

  @override
  String get musicBrainzEnterArtistAlbum => '请输入艺术家和专辑名称，以便从 MusicBrainz 自动填充。';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return '在 MusicBrainz 上未找到 “$artist - $album” 的发行信息。';
  }

  @override
  String get selectRelease => '选择发行版本';

  @override
  String tracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首曲目',
    );
    return '$_temp0';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return '在 MusicBrainz 上未找到 “$artist - $album” 的曲目信息。';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已从 MusicBrainz 自动填充元数据（匹配到 $count 首曲目）',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzConnectionError => '无法连接到 MusicBrainz，请检查您的网络连接。';

  @override
  String musicBrainzFetchFailed(String error) {
    return '获取 MusicBrainz 数据失败：$error';
  }

  @override
  String get editTrackTags => '编辑曲目标签';

  @override
  String editTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '编辑标签（$count 首曲目）',
    );
    return '$_temp0';
  }

  @override
  String get autoFill => '自动填充';

  @override
  String get title => '标题';

  @override
  String get titleCannotBeEditedMulti => '无法同时编辑多首曲目的标题';

  @override
  String get artist => '艺术家';

  @override
  String get album => '专辑';

  @override
  String get trackNumberLabel => '音轨号';

  @override
  String get notApplicableMultiSelect => '多选时不适用';

  @override
  String get discNumberLabel => '碟号';

  @override
  String get genre => '流派';

  @override
  String get explicitContent => '含敏感/露骨内容 (Explicit)';

  @override
  String updatedTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已更新 $count 首曲目的标签',
    );
    return '$_temp0';
  }

  @override
  String get addToQueue => '添加到队列';

  @override
  String get failedToRecognizeFileFormat => '无法识别文件格式';

  @override
  String addedToQueue(String title) {
    return '已将 “$title” 添加到队列';
  }

  @override
  String get hide => '隐藏';

  @override
  String trackHidden(String title) {
    return '已隐藏 “$title”';
  }

  @override
  String get reorder => '重新排序';

  @override
  String get goToAlbum => '转到专辑';

  @override
  String get goToArtist => '转到艺术家';

  @override
  String get saveToLibrary => '保存到媒体库';

  @override
  String get close => '关闭';

  @override
  String countryLabel(String country) {
    return '国家/地区：$country';
  }

  @override
  String get noMusicBrainzData => '未找到 MusicBrainz 数据。';

  @override
  String get artistInfo => '艺术家信息';

  @override
  String get albumInfo => '专辑信息';

  @override
  String lengthLabel(String length) {
    return '时长：$length';
  }

  @override
  String releasedLabel(String date) {
    return '发行日期：$date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 个文件加入下载队列',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => '断开连接';

  @override
  String get confirmDisconnectServer => '确定要断开与此远程服务器的连接吗？';

  @override
  String get filePickerTimeout => '文件选择超时或无法访问文件。请确保文件存储在设备的本地路径中。';

  @override
  String get filePickerInaccessible => '无法访问选定的文件。请确保文件存储在设备的本地路径中。';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在导入 $count 个文件（已跳过 $skipped 个无法访问的文件）',
    );
    return '$_temp0';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在导入 $count 个文件...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return '文件选择器错误：$error';
  }

  @override
  String get importingMusic => '正在导入音乐';

  @override
  String selectedCount(int count) {
    return '已选择 $count 项';
  }

  @override
  String get deselectAll => '取消全选';

  @override
  String get selectAll => '全选';

  @override
  String get trash => '回收站';

  @override
  String get queueIsEmpty => '播放队列为空';

  @override
  String get playNext => '下一首播放';

  @override
  String playingNextTrack(String title) {
    return '下一首播放：$title';
  }

  @override
  String get uploadImage => '上传图片';

  @override
  String get removeImage => '移除图片';

  @override
  String get playlistImageUploaded => '播放列表图片上传成功';

  @override
  String failedToUploadImage(String error) {
    return '上传图片失败：$error';
  }

  @override
  String get playlistImageRemoved => '已移除播放列表图片';

  @override
  String failedToRemoveImage(String error) {
    return '移除图片失败：$error';
  }

  @override
  String get coverImage => '封面图片';

  @override
  String get remove => '移除';

  @override
  String get containerBgImage => '容器背景图片';

  @override
  String get reorderPlaylist => '调整播放列表顺序';

  @override
  String get noTracksInPlaylist => '播放列表中暂无曲目';

  @override
  String addedTracksToPlaylist(int count, String name) {
    return '已将 $count 首曲目添加到 “$name”';
  }

  @override
  String get noActiveDownloads => '暂无正在进行的下载';

  @override
  String get noQueuedDownloads => '下载队列为空';

  @override
  String get waitingInQueue => '正在队列中等待...';

  @override
  String get noCompletedDownloads => '暂无已完成的下载';

  @override
  String get completedTapToPlay => '已完成 · 点击播放';

  @override
  String playingFile(String fileName) {
    return '正在播放 $fileName';
  }

  @override
  String get songFileNotFound => '媒体库中未找到音频文件';

  @override
  String get importingMedia => '正在导入媒体...';

  @override
  String get importFiles => '导入文件';

  @override
  String queuedTracks(int count) {
    return '已将 $count 首曲目加入队列';
  }

  @override
  String trashedTracks(int count) {
    return '已将 $count 首曲目移至回收站';
  }

  @override
  String deletedTracksFromDisk(int count) {
    return '已从磁盘删除 $count 首曲目';
  }

  @override
  String get searchArtistHint => '搜索艺术家...';

  @override
  String get noArtistsMatchFilter => '没有符合条件的艺术家';

  @override
  String get noAlbumsMatchFilter => '没有符合条件的专辑';

  @override
  String get editArtistInfo => '编辑艺术家信息';

  @override
  String get biography => '个人简介';

  @override
  String get profilePicture => '头像/个人照片';

  @override
  String get change => '更改';

  @override
  String get setCover => '设置封面';

  @override
  String get setBackground => '设置背景';

  @override
  String get suggestedBandcampSquare => '推荐的 Bandcamp 照片（方形优先）';

  @override
  String get suggestedBandcampRect => '推荐的 Bandcamp 照片（矩形优先）';

  @override
  String get suggestedPhotos => '推荐照片';

  @override
  String artistImageUploaded(String artist) {
    return '已成功为 $artist 上传图片';
  }

  @override
  String artistImageRemoved(String artist) {
    return '已移除 $artist 的图片';
  }

  @override
  String get queueArtist => '将艺术家的所有曲目加入队列';

  @override
  String get uploadArtistImage => '上传艺术家图片';

  @override
  String get removeArtistImage => '移除艺术家图片';

  @override
  String get changeLinkedWebsite => '更改关联网站';

  @override
  String get linkArtistWebsite => '关联艺术家网站';

  @override
  String get refreshArtistInfo => '刷新艺术家信息';

  @override
  String get select => '选择';

  @override
  String get trashTracks => '将曲目移至回收站';

  @override
  String linkArtistTitle(String artist) {
    return '关联 $artist';
  }

  @override
  String get linkArtistPrompt =>
      '请输入 MusicBrainz URL/MBID 或 Bandcamp URL 以与此艺术家关联：';

  @override
  String get urlOrMbidLabel => 'URL 或 MBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... 或 MBID 或 Bandcamp URL';

  @override
  String get linkingArtistInfo => '正在关联并抓取艺术家信息...';

  @override
  String errorLinkingArtist(String error) {
    return '关联艺术家时出错：$error';
  }

  @override
  String get successfullyLinkedArtist => '成功关联艺术家';

  @override
  String get link => '关联';

  @override
  String get refreshingArtistInfo => '正在刷新艺术家信息...';

  @override
  String errorRefreshingArtist(String error) {
    return '刷新艺术家信息时出错：$error';
  }

  @override
  String get successfullyRefreshedArtist => '成功刷新艺术家信息';

  @override
  String get importCompleted => '导入成功完成';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首曲目',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · 下载中';
  }

  @override
  String get newestAdded => '按最新添加排序';

  @override
  String get oldestAdded => '按最早添加排序';

  @override
  String get sortPlaylist => '播放列表排序';

  @override
  String votes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 票',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzReturnedMultipleGenres =>
      'MusicBrainz 返回了多个流派。请为曲目标签选择一个主要流派：';

  @override
  String get apply => '应用';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 张封面图',
    );
    return '$_temp0';
  }

  @override
  String get allTags => '所有标签';

  @override
  String get addTag => '添加标签';

  @override
  String get tagName => '标签名称';

  @override
  String get tagHint => '例如：COMMENT';

  @override
  String get value => '值';

  @override
  String get savedLocally => '已保存到设备';

  @override
  String get remoteLocation => '存储在远程服务器';

  @override
  String get addToLibrary => '添加到媒体库';

  @override
  String get addedToLibrary => '已添加到媒体库';

  @override
  String get queued => '排队中';

  @override
  String get noDownloads => '暂无下载';

  @override
  String get currentDirectory => '当前目录';

  @override
  String get crashReporting => '崩溃报告';

  @override
  String get crashReportingSubtitle => '发送匿名崩溃报告以帮助修复应用问题。不会记录用户身份。';

  @override
  String get crashReportingDialogMessage =>
      '出现问题时通过分享匿名崩溃报告帮助我们改进 Ember Audio。不会记录个人数据。';

  @override
  String get decline => '拒绝';

  @override
  String get accept => '接受';

  @override
  String get cropPositionProfilePicture => '调整头像位置';

  @override
  String get cropPositionImage => '调整图片位置';

  @override
  String get cropPositionContainerBackground => '调整背景位置';

  @override
  String get customTag => '自定义标签';

  @override
  String get removeTag => '移除标签';

  @override
  String get playlistDescription => '描述';

  @override
  String get statusRunning => '运行中';

  @override
  String get statusQueued => '已排队';

  @override
  String get statusFailed => '失败';

  @override
  String get statusCompleted => '已完成';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => '色彩模式';

  @override
  String get layoutMode => '布局模式';

  @override
  String get layoutList => '列表布局';

  @override
  String get layoutTile => '平铺布局';

  @override
  String get density => '显示密度';

  @override
  String get densitySpacious => '宽松';

  @override
  String get densitySpaciousSubtitle => '元素间距较大。适合大屏幕。';

  @override
  String get densityNormal => '标准';

  @override
  String get densityNormalSubtitle => '标准间距，清晰易读。适合中等屏幕。';

  @override
  String get densityCompact => '紧凑';

  @override
  String get densityCompactSubtitle => '元素间距极小，列表中不显示封面。适合小屏幕。';

  @override
  String get privacyAndDiagnostics => '隐私与诊断';

  @override
  String get welcomeBack => '欢迎回来。';

  @override
  String get splashWarmingUp => '正在加载，请稍候...';

  @override
  String get highQualityAudio => '高质量音频';

  @override
  String get errorUnexpected => '意外错误';

  @override
  String get errorDatabase => '数据库错误';

  @override
  String get errorFile => '文件错误';

  @override
  String get errorNetwork => '网络错误';

  @override
  String get errorRemote => '远程错误';

  @override
  String get errorPlayback => '播放错误';

  @override
  String get errorValidation => '验证错误';

  @override
  String get errorNotFound => '未找到';

  @override
  String get sort => '排序';

  @override
  String get privacyPolicyTitle => '隐私政策与数据权利';

  @override
  String get privacyPolicySubtitle => '查看 GDPR、CCPA 说明及离线数据权利';

  @override
  String get privacyPolicyOfflineTitle => '您的隐私与离线优先设计';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audio 是一款离线优先的音乐播放器。您的媒体库、播放次数、播放列表和设置均保存在本地设备的加密 SQLite 数据库中。';

  @override
  String get privacyPolicyGdprTitle => 'GDPR 与 CCPA 合规性';

  @override
  String get privacyPolicyGdprBody =>
      '• 数据所有权：我们不会出售、出租或变现任何用户数据。\n• 遥测与崩溃日志：通过 Firebase Crashlytics 发送崩溃报告完全遵循自愿原则。您可随时在“设置 > 隐私与诊断”中更改此选项。\n• 删除权：清除本地应用数据会立即从您的设备中删除存储的媒体文件和缓存数据，而在设置中使用“清除下载缓存”会从数据库中删除已下载的文件记录。';

  @override
  String get privacyPolicySafeHarborTitle => '版权安全港与远程同步条款';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audio 是一款客户端媒体播放器工具。远程连接功能（SFTP、Subsonic、Plex）仅专为串流和管理您的个人家庭服务器（NAS）及合法获取的媒体库而设计。Ember Audio 不托管、索引或分发受版权保护的内容。';

  @override
  String get privacyPolicyThirdPartyTitle => '第三方服务与元数据';

  @override
  String get privacyPolicyThirdPartyBody =>
      '艺术家和专辑元数据查询通过授权的公共 REST API（MusicBrainz 和 Cover Art Archive）处理。MetaBrainz Foundation 商标和开放元数据均在 CC0 / Creative Commons 许可下予以署名。';

  @override
  String get aboutAndLegalTitle => '关于 Ember 与商标';

  @override
  String get aboutAndLegalSubtitle => '数据来源署名、商标声明及开源许可证';

  @override
  String get aboutMetadataCreditsTitle => '音乐元数据与数据来源';

  @override
  String get aboutMetadataCreditsBody =>
      '艺术家、专辑和曲目元数据由 MusicBrainz / MetaBrainz Foundation 根据 Creative Commons CC0 许可证提供。';

  @override
  String get aboutTrademarkNoticesTitle => '商标声明';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlay 是 Apple Inc. 在美国和其他国家/地区注册的商标。\n• Android Auto 是 Google LLC 的商标。\n• MusicBrainz 和 MetaBrainz 是 MetaBrainz Foundation Inc. 的注册商标。\n• FFmpeg 是 FFmpeg 项目创始人 Fabrice Bellard 的商标。';

  @override
  String get openSourceLicenses => '开源许可证';

  @override
  String get remoteServerNotice =>
      '注意：远程连接（SFTP、Subsonic、Plex）仅适用于从您的个人家庭服务器（NAS）及授权媒体库串流播放。';

  @override
  String get importTracksPromptTitle => '将曲目导入媒体库？';

  @override
  String get importTracksPromptBody => '是否将在此远程服务器上找到的所有曲目导入到您的媒体库中？';

  @override
  String get importTracksButton => '导入曲目';

  @override
  String get importTracksNotNow => '暂不';

  @override
  String get importFoundTracks => '导入找到的曲目';

  @override
  String tracksImportedSuccess(int count) {
    return '已成功导入 $count 首曲目';
  }

  @override
  String get remoteImports => '导入';

  @override
  String get noImports => '暂无导入记录';

  @override
  String get clearImportHistory => '清除已完成的导入';

  @override
  String importProgress(int processed, int total) {
    return '已导入 $processed / $total 首曲目';
  }

  @override
  String get importingServer => '正在建立服务器索引...';

  @override
  String importErrors(int count) {
    return '$count 个错误';
  }

  @override
  String get viewImportProgress => '查看进度';

  @override
  String importStarted(String serverName) {
    return '已开始导入 $serverName';
  }

  @override
  String get resumeImport => '恢复导入';

  @override
  String get importCancelled => '导入已取消';

  @override
  String get skippingExistingTracks => '正在跳过已导入的曲目...';

  @override
  String get unsubscribePodcast => '取消订阅播客';

  @override
  String confirmUnsubscribePodcast(String title) {
    return '确定要取消订阅“$title”吗？';
  }

  @override
  String get unsubscribe => '取消订阅';

  @override
  String get deleteDownload => '删除下载';

  @override
  String get markAsPlayed => '标记为已播放';

  @override
  String get unhide => '取消隐藏';

  @override
  String get unsubscribeRssFeed => '取消订阅RSS源';

  @override
  String get sortEpisodes => '排序剧集';

  @override
  String get sortNewestFirst => '最新优先';

  @override
  String get sortOldestFirst => '最早优先';

  @override
  String get noEpisodesInFeed => '在此RSS源中未找到任何剧集。';

  @override
  String get addRssPodcastFeed => '添加RSS播客源';

  @override
  String get enterRssFeedUrlDescription => '输入RSS源URL以订阅播客频道：';

  @override
  String get feedUrl => '源URL';

  @override
  String get orPickPopularFeed => '或选择热门源：';

  @override
  String get subscribe => '订阅';

  @override
  String get playLatestEpisode => '播放最新单集';

  @override
  String get addRssFeed => '添加RSS源';

  @override
  String get noRssFeedsSubscribed => '未订阅任何RSS源';

  @override
  String get subscribeRssFeedsDescription => '订阅播客RSS源以直接在Ember Audio中流式播放剧集。';

  @override
  String get subscribedPodcasts => '已订阅播客';

  @override
  String subscribedPodcastsCount(int count) {
    return '已订阅播客 ($count)';
  }

  @override
  String get refreshAllFeeds => '刷新所有源';

  @override
  String get podcast => '播客';

  @override
  String episodeCount(int count) {
    return '$count 集';
  }

  @override
  String get episodes => '剧集';

  @override
  String get rssCheckNewEpisodes => '在后台检查新剧集';

  @override
  String get rssCheckNewEpisodesDesc => '在后台定期检查已订阅源的新剧集';

  @override
  String get rssCheckFrequency => '检查频率';

  @override
  String get rssCheckFrequencyDesc => '在后台检查新剧集的频率';

  @override
  String get rssInterval15Min => '15分钟';

  @override
  String get rssInterval30Min => '30分钟';

  @override
  String get rssInterval1Hour => '1小时';

  @override
  String get rssInterval4Hours => '4小时';

  @override
  String get rssInterval6Hours => '6小时';

  @override
  String get rssInterval12Hours => '12小时';

  @override
  String get rssIntervalOncePerDay => '每天一次';

  @override
  String get rssShowNotification => '显示新剧集通知';

  @override
  String get rssShowNotificationDesc => '在已订阅源发布新剧集时发送通知';

  @override
  String get rssAutoDownload => '自动下载新剧集';

  @override
  String get rssAutoDownloadDesc => '在已订阅源发现新剧集时下载音频文件';

  @override
  String get deleteCompletedPodcastDownloads => '删除已播放完毕的播客剧集';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      '播放完毕后从设备中删除本地音频文件；剧集仍保留在源中以供流式播放。';

  @override
  String get lyrics => '歌词';

  @override
  String get lyricsSynced => '同步';

  @override
  String get lyricsUnsynced => '未同步';

  @override
  String get noLyricsFound => '未找到歌词';

  @override
  String get selectLrcFile => '选择 .lrc 文件';

  @override
  String get backToPlayer => '返回播放器';

  @override
  String get setLyricsManually => '手动设置歌词';

  @override
  String get setLyricsFile => '设置歌词文件（同步/未同步 *.lrc）';

  @override
  String get lyricsFileLoadedSuccess => '歌词文件加载成功';

  @override
  String failedToLoadLyrics(String error) {
    return '加载歌词失败：$error';
  }

  @override
  String get assignLyricsToTrack => '为曲目分配歌词';

  @override
  String get searchTracksHint => '搜索曲目...';

  @override
  String lyricsAssignedToTrack(String title) {
    return '歌词已分配至“$title”';
  }

  @override
  String failedToAssignLyrics(String error) {
    return '分配歌词失败：$error';
  }

  @override
  String failedToLoadTracks(String error) {
    return '加载曲目失败：$error';
  }

  @override
  String get unexpectedErrorOccurred => '发生意外错误';

  @override
  String get lyricsSavedSuccess => '歌词保存成功';

  @override
  String failedToSaveLyrics(String error) {
    return '保存歌词失败：$error';
  }

  @override
  String editLyricsTitle(String title) {
    return '编辑歌词 - $title';
  }

  @override
  String get addLyricLine => '添加歌词行';

  @override
  String get saveLyrics => '保存歌词';

  @override
  String get setCurrentScrubberTime => '设置当前播放进度时间';

  @override
  String get lyricLineTextHint => '歌词行文本...';

  @override
  String get deleteLine => '删除行';

  @override
  String get notAvailableOffline => '离线不可用';

  @override
  String trackCount(int count) {
    return '$count 首曲目';
  }

  @override
  String get selectTrackToAssignLyrics => '选择要分配此歌词的曲目';

  @override
  String get justNow => '刚刚';

  @override
  String minutesAgo(int count) {
    return '$count分钟前';
  }

  @override
  String hoursAgo(int count) {
    return '$count小时前';
  }

  @override
  String get yesterday => '昨天';

  @override
  String get offloadUnusedDownloads => '卸载未使用的下载内容';

  @override
  String get offloadUnusedDownloadsSubtitle => '如果长时间未收听，自动卸载已下载的曲目和播客';

  @override
  String get libraryGrouping => '音乐库分组';

  @override
  String get libraryGroupingSubtitle => '在音乐库中按曲目艺术家或专辑艺术家对艺术家进行分组';

  @override
  String get libraryGroupArtist => '艺术家';

  @override
  String get libraryGroupAlbumArtist => '专辑艺术家';

  @override
  String get offloadNever => '从不';

  @override
  String get offload1Week => '1 周';

  @override
  String get offload1Month => '1 个月';

  @override
  String get offload6Months => '6 个月';

  @override
  String get offload1Year => '1 年以上';

  @override
  String get viewTrash => '查看回收站';

  @override
  String get viewTrashSubtitle => '查看并管理已标记删除的曲目';

  @override
  String get restore => '恢复';

  @override
  String get restoreTracks => '恢复曲目';

  @override
  String restoredTracks(int count) {
    return '已恢复 $count 首曲目';
  }

  @override
  String get deletePermanently => '永久删除';

  @override
  String get trashEmpty => '回收站为空';

  @override
  String get trashEmptySubtitle => '移至回收站的曲目将在此保留7天，之后将被永久删除';

  @override
  String trashDaysRemaining(int count) {
    return '剩余 $count 天后永久删除';
  }

  @override
  String trashHoursRemaining(int count) {
    return '剩余 $count 小时后永久删除';
  }

  @override
  String trashMinutesRemaining(int count) {
    return '剩余 $count 分钟后永久删除';
  }

  @override
  String get trashDeletingSoon => '即将删除';

  @override
  String get showcaseSkip => '跳过';

  @override
  String get showcaseNext => '下一步';

  @override
  String get showcaseLibraryTabsDesc => '在曲目、专辑、艺术家和流派视图之间切换。';

  @override
  String get showcaseFilterDesc => '按专辑名称、艺术家或标签筛选媒体库。';

  @override
  String get showcaseLibraryMixtapeDesc => '发起或加入协作磁带会话，与好友同步收听音乐。';

  @override
  String get showcaseImportMediaDesc => '扫描设备文件夹或远程服务器以添加音频曲目。';

  @override
  String get showcaseSearchDesc => '在整个音乐收藏中搜索曲目、专辑和艺术家。';

  @override
  String get showcaseArtistHeaderDesc => '播放所有艺术家曲目、随机播放全部作品或编辑艺术家信息。';

  @override
  String get showcaseArtistAlbumsFilterDesc => '快速筛选该艺术家的专辑列表。';

  @override
  String get showcaseAlbumHeaderDesc => '播放专辑内所有曲目、随机播放或编辑元数据标签。';

  @override
  String get showcaseAlbumTracksFilterDesc => '快速筛选此专辑内的曲目。';

  @override
  String get showcaseTrashDesc => '选择回收站中的曲目以恢复到媒体库或永久删除。';

  @override
  String get showcasePlaylistsAddDesc => '创建标准歌单或由AI生成的智能情绪歌单。';

  @override
  String get showcasePlaylistHeaderDesc => '播放、随机播放、重命名或导出歌单。';

  @override
  String get showcasePlaylistFilterDesc => '在此歌单中搜索曲目并调整播放顺序。';

  @override
  String get showcaseNowPlayingScrubberDesc => '拖动进度条跳转播放位置并查看时长进度。';

  @override
  String get showcaseNowPlayingControlsDesc => '控制播放、暂停、切歌以及切换随机或循环播放模式。';

  @override
  String get showcaseNowPlayingQueueDesc => '打开播放队列查看、调整和管理待播曲目。';

  @override
  String get showcaseNowPlayingLyricsDesc => '切换歌曲实时同步歌词显示或查看播客单集说明。';

  @override
  String get showcaseNowPlayingSleepTimerDesc => '设置睡眠定时器，在指定时长后或单曲结束时自动暂停播放。';

  @override
  String get showcaseLrcTrackPickerDesc => '搜索媒体库曲目以关联此 LRC 歌词文件。';

  @override
  String get showcaseLyricsSaveDesc => '将同步的 LRC 时间戳保存到音频标签或独立文件。';

  @override
  String get showcaseLyricsWaveformDesc => '拖动音频波形以精确调整时间戳位置。';

  @override
  String get showcaseLyricsLinesDesc => '轻点歌词行即可随音频实时同步歌词。';

  @override
  String get showcaseRemoteAddServerDesc =>
      '添加新的 WebDAV、Subsonic 或 Plex 远程流媒体服务器。';

  @override
  String get showcaseRemoteServersDesc => '浏览远程音乐库、在线串流音频或下载曲目以供离线收听。';

  @override
  String get showcaseRemoteServerTypeDesc =>
      '选择服务器协议：用于 SSH 直接文件访问的 SFTP、Subsonic 或 Plex。';

  @override
  String get showcaseRemoteBrowsePathDesc => '当前远程目录路径和服务器名称。';

  @override
  String get showcaseRemoteBrowseActionsDesc => '将远程音频文件导入媒体库或查看进行中的下载。';

  @override
  String get showcaseRemoteDownloadsDesc => '监控进行中、等待中、失败及已完成的下载任务。';

  @override
  String get showcaseRemoteImportsDesc => '跟踪后台媒体库同步、元数据提取和远程曲目索引进度。';

  @override
  String get showcaseRssFeedHeaderDesc => '查看播客详情、播放最新一期单集或刷新订阅源信息。';

  @override
  String get showcaseRssFeedSearchDesc => '搜索单集标题并按发布日期排序。';

  @override
  String get showcaseAppearanceThemeDesc => '在跟随系统、浅色模式和深色模式之间选择。';

  @override
  String get showcaseAppearanceLayoutDesc => '在紧凑列表视图和丰富媒体卡片网格之间切换。';

  @override
  String get showcaseColorSchemeDesc => '选择 Ember Audio 全局按钮、滑块和高亮强调的主题色调。';

  @override
  String get showcaseVisualizerStyleDesc => '选择音频可视化效果样式：频谱柱、波形图、环形频谱或封面柱状图。';

  @override
  String get showcasePlaybackQualityDesc => '设置远程流式播放的默认音频码率与质量。';

  @override
  String get showcasePlaybackBehaviorDesc => '启用断点续播与曲目间淡入淡出无缝过渡效果。';

  @override
  String get showcaseDownloadsQualityDesc => '选择用于离线存储的音频格式与下载音质。';

  @override
  String get showcaseDownloadsConcurrencyDesc => '限制并发下载任务数以平衡网络带宽与电池消耗。';

  @override
  String get showcaseRssAutoCheckDesc => '在后台自动检查已订阅播客频道的最新单集。';

  @override
  String get showcaseRssAutoDownloadDesc => '新单集发布时自动下载到本地存储。';

  @override
  String get showcaseOffloadDownloadsDesc => '自动卸载长期未收听的下载内容以释放设备存储空间。';

  @override
  String get showcaseTrashBinDesc => '管理已删除曲目、恢复歌曲或永久清空回收站。';

  @override
  String get showcaseCrashReportingDesc => '开启或关闭匿名错误遥测与崩溃诊断报告。';

  @override
  String get showcaseMixtapeHostDesc => '发起协作收听会话，向好友广播音乐并同步播放进度。';

  @override
  String get showcaseMixtapeJoinDesc => '通过6位PIN码或扫描二维码加入活跃的磁带会话，实时共同收听。';

  @override
  String get showcaseEqualizerEnableDesc => '启用或停用自定义音频均衡器与DSP声音处理。';

  @override
  String get showcaseEqualizerPresetsDesc => '从低音增强、人声或摇滚等调音预设中选择，或保存专属自定义预设。';

  @override
  String get showcaseEqualizerBandsDesc => '微调各个频段滑块，量身打造符合个人喜好的声音表现。';

  @override
  String get showcaseScrobblingLastFmDesc => '关联您的Last.fm账号，自动记录播放曲目并同步收听历史。';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      '输入ListenBrainz用户令牌，提交开放收听数据并探索音乐统计。';

  @override
  String get showcaseNowPlayingSpeedDesc => '在0.5倍至2.0倍之间自由调节音频播放速度。';

  @override
  String get showcaseAppearanceDensityDesc => '配置列表和控件的信息密度与视觉间距。';

  @override
  String get showcasePlaybackCrossfadeDesc => '开启淡入淡出叠播，实现连续歌曲之间的丝滑过渡。';

  @override
  String get showcasePlaybackNormalizeDesc => '自动均衡音量大小，防止不同专辑之间音量忽大忽小。';

  @override
  String get showcasePlaybackMoodPlaylistDesc => '随着收听偏好的演进，自动刷新动态心情歌单。';

  @override
  String get showcasePlaybackOfflineOnlyDesc => '未连接Wi-Fi时，限制仅播放本地已下载的曲目。';

  @override
  String get showcasePlaybackEqualizerDesc => '打开图形均衡器，细致调节各频段、声音预设及低音增强。';

  @override
  String get showcaseDownloadsWifiOnlyDesc => '仅允许在Wi-Fi网络下进行下载和更新检查，节省移动数据流量。';

  @override
  String get showcaseDownloadsNotificationsDesc => '通过系统通知或实时活动随时掌握下载进度。';

  @override
  String get showcaseDownloadsIncompatibleDesc => '浏览服务器时自动隐藏播放器不支持的媒体文件。';

  @override
  String get showcaseDownloadsDeleteCompletedDesc => '播客单集播放完毕后自动清理已下载的音频文件。';

  @override
  String get showcaseDownloadsClearCacheDesc => '清理缓存和已完成的音频下载，释放设备存储空间。';

  @override
  String get showcaseRssFrequencyDesc => '设置应用检查播客源新单集的轮询频率。';

  @override
  String get showcaseRssNotificationDesc => '在新播客单集发布时接收系统推送通知。';

  @override
  String get showcaseLibraryGroupingDesc => '选择主要按单曲艺术家还是专辑艺术家对音乐库进行分类。';

  @override
  String get showcaseRegenerateThumbnailsDesc => '重新生成所有缓存的专辑封面缩略图，提升音乐库载入性能。';

  @override
  String get showcasePrivacyPolicyDesc => '查阅透明的隐私政策以及关于您数据安全的相关说明。';

  @override
  String get showcaseTermsOfUseDesc => '查看Apple标准最终用户许可协议（EULA）及法律条款。';

  @override
  String get showcaseAboutLegalDesc => '查看应用版本详情、开源库许可协议以及项目法律声明。';

  @override
  String get showcaseExportDiagnosticsDesc => '生成并导出诊断日志与设备状态，以便协助排查问题。';

  @override
  String get showcaseResetToursDesc => '重置所有新手引导，重新体验功能介绍向导。';

  @override
  String get showcaseScrobblePrefsDesc => '管理播客记录偏好，并将记录同步限制在Wi-Fi网络下。';

  @override
  String get showcaseScrobbleQueueDesc => '查看等待同步的离线记录队列，并立即手动同步。';

  @override
  String get showcaseEqualizerToneDesc => '使用专属滑块增强低音饱满度或提升高音清晰度。';

  @override
  String get showcaseMiniPlayerFavoriteDesc => '点击爱心图标，快速将当前曲目添加至收藏或从中移除。';

  @override
  String get showcaseAlbumFavoriteDesc => '点击爱心图标，快速将此专辑添加至收藏或从中移除。';

  @override
  String get resetFeatureTours => '重置功能引导';

  @override
  String get resetFeatureToursSubtitle => '在所有页面重新启用新功能新手引导';

  @override
  String get featureToursResetSuccess => '功能引导已重置，将在各个页面重新展示。';

  @override
  String get pauseEpisode => '暂停单集';

  @override
  String noEpisodesMatching(String query) {
    return '未找到匹配 \"$query\" 的单集';
  }

  @override
  String podcastEpisodeCount(int count) {
    return '$count 个单集';
  }

  @override
  String get pullDownToRefreshFeed => '下拉刷新订阅源';

  @override
  String get episodeDescription => '剧集简介';

  @override
  String get noDescriptionAvailable => '此剧集暂无简介。';

  @override
  String get enableNotifications => '开启通知';

  @override
  String get disableNotifications => '关闭通知';

  @override
  String get enableAutoDownload => '开启自动下载';

  @override
  String get disableAutoDownload => '关闭自动下载';

  @override
  String get viewDescription => '查看描述';

  @override
  String get viewDownloaded => '查看已下载';

  @override
  String get viewAll => '查看全部';

  @override
  String get downloaded => '已下载';

  @override
  String get noDownloadedEpisodes => '没有已下载的剧集';

  @override
  String get proUnlockedTitle => '🔥 欢迎使用 Ember Pro！Cloud Mixtapes 已解锁。';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated => '所有高级功能现已解锁。通过云中继与好友一起即兴合奏吧！';

  @override
  String get proPaywallHeadline => '随时随地\n发起 Cloud Mixtapes';

  @override
  String get proPaywallSubheadline => '跨 Wi-Fi 与蜂窝移动网络与好友一起听歌，零配置秒连。';

  @override
  String get proFeatureCrossNetworkRelayTitle => '跨网络中继';

  @override
  String get proFeatureCrossNetworkRelayDesc => '访客只需输入 6 位房间代码，即可从任意网络快速加入。';

  @override
  String get proFeatureSyncPlaybackTitle => '低于 50ms 极速同步播放';

  @override
  String get proFeatureSyncPlaybackDesc =>
      '由 Cloudflare Durable Objects 驱动，点歌排队与投票零延迟。';

  @override
  String get proFeatureArtworkStreamingTitle => '实时专辑封面串流';

  @override
  String get proFeatureArtworkStreamingDesc => '自动编码并向访客高速分发高清专辑缩略图。';

  @override
  String get proFeatureUnlimitedFriendsTitle => '不限好友人数';

  @override
  String get proFeatureUnlimitedFriendsDesc => '只需房主开通 Pro，所有受邀好友均可免费加入。';

  @override
  String get proPlanAnnual => '按年订阅';

  @override
  String get proPlanAnnualBadge => '超值推荐 • 立省 68%';

  @override
  String get proPlanMonthly => '按月订阅';

  @override
  String get proPlanMonthlyBadge => '立省 30%';

  @override
  String get proPlanWeekly => '按周订阅';

  @override
  String get proPlanWeeklySubtitle => '随时取消，灵活自由';

  @override
  String get proConnectingToStore =>
      '正在连接应用商店... (请在 App Store Connect 中配置 StoreKit IAP)';

  @override
  String get proContinueButton => '开通 Ember Pro';

  @override
  String get restorePurchases => '恢复购买';

  @override
  String get notNow => '暂不需要';

  @override
  String get proSubscriptionDisclaimer =>
      '订阅将自动续订。您可以随时在 Apple App Store 或 Google Play 设置中取消。';

  @override
  String get termsOfUseEula => '使用条款 (EULA)';

  @override
  String get cloudRelayServer => '云端中继服务器';

  @override
  String get cloudRelayServerNotice =>
      '官方中继服务器 (api.emberaud.io) 需要 Ember Pro 订阅。如果您克隆了代码库并在 Cloudflare 或 VPS 上自建了服务，可在此填写您的自建域名免费使用。';

  @override
  String get customServerDomain => '自定义服务器域名';

  @override
  String get customServerDomainHint => '例如 mixtape.yourdomain.com';

  @override
  String get resetToDefault => '恢复默认';

  @override
  String get mixtapeSessions => 'Mixtape 派对';

  @override
  String get collaborativeListening => '协作共享听歌';

  @override
  String get collaborativeListeningSubtitle => '无需注册账号，通过云端或局域网 Wi-Fi 一起畅听音乐。';

  @override
  String get startMixtape => '发起 Mixtape';

  @override
  String get startMixtapeSubtitle => '作为房主主持播放，让好友一起点歌和点赞投票';

  @override
  String get hostDisplayName => '房主昵称';

  @override
  String get hostDisplayNameHint => '例如 Alex';

  @override
  String get cloud => '云端';

  @override
  String get selfHostedBadge => '自建服务器';

  @override
  String get localWiFi => '局域网 Wi-Fi';

  @override
  String get startMixtapeButton => '开启 Mixtape';

  @override
  String get joinMixtape => '加入 Mixtape';

  @override
  String get joinMixtapeSubtitle => '连接附近的派对或输入 PIN 码';

  @override
  String get findAndJoinSessions => '查找并加入派对';

  @override
  String addedToMixtapeTrack(String title) {
    return '已添加到 Mixtape: $title';
  }

  @override
  String get typeAboveToSearchHost => '在上方输入即可搜索房主的音乐库';

  @override
  String noTracksFoundMatching(String query) {
    return '未找到与 \"$query\" 匹配的歌曲';
  }

  @override
  String get changeYourNickname => '修改昵称';

  @override
  String get nickname => '昵称';

  @override
  String get enterYourNickname => '输入您的昵称';

  @override
  String get mixtapeSession => 'Mixtape 派对';

  @override
  String get notConnectedToMixtape => '尚未加入任何 Mixtape 派对';

  @override
  String hostMixtapeTitle(String nickname) {
    return '$nickname 的 Mixtape';
  }

  @override
  String get searchHostLibraryAndAdd => '搜索房主曲库并点歌';

  @override
  String get nowPlayingOnHost => '房主正在播放';

  @override
  String get noTrackPlaying => '暂无播放曲目';

  @override
  String get waitingForHostMusic => '等待房主播放音乐...';

  @override
  String get yourIdentity => '您的身份';

  @override
  String get nameLockedByHost => '昵称已被房主锁定';

  @override
  String get locked => '已锁定';

  @override
  String get rename => '改名';

  @override
  String get lockedByHost => '已被房主锁定';

  @override
  String participantsHeaderCount(int count) {
    return '参与者 ($count)';
  }

  @override
  String get youBadge => '你';

  @override
  String get hostBadge => '房主';

  @override
  String get renameYourself => '修改自己的昵称';

  @override
  String get leaveMixtape => '退出 Mixtape';

  @override
  String get manageGuest => '管理访客';

  @override
  String get guestNickname => '访客昵称';

  @override
  String get enterNewNickname => '输入新昵称';

  @override
  String get lockName => '锁定昵称';

  @override
  String get preventGuestRenaming => '禁止该访客自行修改昵称';

  @override
  String get mixtapeHost => 'Mixtape 房主';

  @override
  String get noActiveHostSession => '暂无活跃的房主派对';

  @override
  String get cloudHostingBadge => '云端托管';

  @override
  String get hostingBadge => '正在主持';

  @override
  String get roomCodeHeader => '房间代码';

  @override
  String get roomPinHeader => '房间 PIN';

  @override
  String get copyCode => '复制代码';

  @override
  String get copyPin => '复制 PIN';

  @override
  String get roomCodeCopied => '房间代码已复制到剪贴板';

  @override
  String get roomPinCopied => '房间 PIN 已复制到剪贴板';

  @override
  String get scanToJoinCloud => '在任何地方扫描或打开链接加入';

  @override
  String get scanToJoinLocal => '使用 Ember Audio 扫描即可加入';

  @override
  String get directJoinLink => '直接加入链接';

  @override
  String get webCompanion => '网页端伴侣';

  @override
  String get copyLink => '复制链接';

  @override
  String get joinLinkCopied => '加入链接已复制';

  @override
  String get sessionPermissions => '派对权限';

  @override
  String get guestPlaybackControls => '访客播放控制';

  @override
  String get allowGuestsToControlPlayback => '允许访客暂停、播放与切歌';

  @override
  String get queueReordering => '播放队列重排';

  @override
  String get allowGuestsToReorderQueue => '允许访客调整待播顺序';

  @override
  String get guestTrackSubmissions => '访客点歌提交';

  @override
  String get allowGuestsToSubmitTracks => '允许访客搜索曲库并点歌';

  @override
  String get nameLocked => '昵称已锁定';

  @override
  String get unlockGuestName => '解锁访客昵称';

  @override
  String get lockGuestName => '锁定访客昵称';

  @override
  String get renameGuest => '重命名访客';

  @override
  String get removeParticipant => '移出参与者';

  @override
  String get endMixtapeSession => '结束 Mixtape 派对';

  @override
  String get invalidMixtapeQrCode => '无效的 Mixtape 二维码';

  @override
  String get cloudCodeTab => '云端代码';

  @override
  String get nearbyWifiTab => '附近 Wi-Fi';

  @override
  String get manualIpTab => '手动 IP';

  @override
  String get yourNicknameOptional => '您的昵称 (选填)';

  @override
  String get nicknameNatoHint => '默认使用北约字母 (如 Alfa)';

  @override
  String get scanQrCodeToJoin => '扫描二维码加入';

  @override
  String get cloudRoomCodeHeader => '云端房间代码';

  @override
  String get enterRoomCodePrompt => '输入房主提供的 6 位房间代码。';

  @override
  String get sixLetterRoomCode => '6 位房间代码';

  @override
  String get pleaseEnterValidRoomCode => '请输入有效的 6 位房间代码';

  @override
  String get joinCloudMixtape => '加入云端 Mixtape';

  @override
  String get scanningLocalWifiForMixtapes => '正在扫描局域网 Wi-Fi 中的 Mixtape...';

  @override
  String get foundSessionsHeader => '发现的派对';

  @override
  String get directWifiHeader => '局域网 Wi-Fi 直连';

  @override
  String get hostIpAddress => '房主 IP 地址';

  @override
  String get hostIpHint => '例如 192.168.1.45';

  @override
  String get fourDigitRoomPin => '4 位房间 PIN 码';

  @override
  String get roomPinHint => '例如 7842';

  @override
  String get pleaseEnterHostIpAndPin => '请输入房主 IP 地址与 PIN 码';

  @override
  String get connectToSession => '连接派对';

  @override
  String get mixtapeLive => 'Mixtape 现场';

  @override
  String get mixtapeActive => 'Mixtape 活跃中';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return '由 $nickname 添加';
  }

  @override
  String get replay10s => '快退 10 秒';

  @override
  String get forward10s => '快进 10 秒';

  @override
  String get noTracksInLibrary => '曲库中暂无歌曲';

  @override
  String get importSomeMusicFirst => '请先导入音乐';

  @override
  String noTracksMatchingQuery(String query) {
    return '没有找到匹配 \"$query\" 的歌曲';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return '未连接互联网，无法播放 \"$title\"。';
  }

  @override
  String get viewTracks => '查看曲目';

  @override
  String get inLibrary => '已在曲库';

  @override
  String get statusPlayed => '已播放';

  @override
  String versionWithBuild(String version, String build) {
    return '版本 $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return '版本 $version';
  }

  @override
  String get madeWithLove => '由人类用心 ❤️ 制作。';

  @override
  String get searchSongsArtistsAlbumsHint => '搜索歌曲、艺人、专辑...';

  @override
  String get join => '加入';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return '已连接到您位于 $host 的自托管中继。';
  }

  @override
  String get mixtapeCloudGuestsInfo => '受邀者可使用 6 位房间代码通过蜂窝网络或任意 Wi-Fi 加入。';

  @override
  String get mixtapeLocalWifiGuestsInfo => '受邀者必须连接到同一个本地 Wi-Fi 网络。';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return '中继：$host（自定义免费）';
  }

  @override
  String get mixtapeOfficialRelayStatus => '中继：api.emberaud.io（官方）';

  @override
  String get sleepTimer => '睡眠定时器';

  @override
  String get sleepTimerTurnOff => '关闭定时器';

  @override
  String get sleepTimerEndOfTrack => '当前曲目播放结束时';

  @override
  String get sleepTimerEndOfEpisode => '当前单集播放结束时';

  @override
  String get sleepTimerFadeOut => '音频淡出';

  @override
  String get sleepTimerFadeOutDesc => '在最后30秒内逐渐降低音量';

  @override
  String get sleepTimerCustom => '自定义时间';

  @override
  String get sleepTimerAdd5Min => '+5分钟';

  @override
  String get sleepTimerAdd15Min => '+15分钟';

  @override
  String get sleepTimerCancelled => '睡眠定时器已关闭';

  @override
  String sleepTimerSetFor(String time) {
    return '已设置睡眠定时器：$time';
  }

  @override
  String sleepTimerActive(String time) {
    return '睡眠定时器：$time';
  }

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分钟',
    );
    return '$_temp0';
  }

  @override
  String get equalizer => '均衡器';

  @override
  String get equalizerEnable => '启用均衡器';

  @override
  String get equalizerDescription => '调节10段频率响应与音调控制';

  @override
  String get equalizerPresets => '预设';

  @override
  String get equalizerPreset => '预设';

  @override
  String get equalizerReset => '重置';

  @override
  String get equalizerSavePreset => '保存预设';

  @override
  String get equalizerPresetName => '预设名称';

  @override
  String get equalizerDeletePreset => '删除预设';

  @override
  String get equalizerCustom => '自定义';

  @override
  String get equalizerToneControls => '音调控制';

  @override
  String get equalizerBassBoost => '低音增强';

  @override
  String get equalizerTrebleBoost => '高音';

  @override
  String get equalizerPresetFlat => '平直';

  @override
  String get equalizerPresetAcoustic => '原声';

  @override
  String get equalizerPresetBassBooster => '低音增强器';

  @override
  String get equalizerPresetBassReducer => '低音减弱';

  @override
  String get equalizerPresetClassical => '古典';

  @override
  String get equalizerPresetElectronic => '电子';

  @override
  String get equalizerPresetHipHop => '嘻哈';

  @override
  String get equalizerPresetPop => '流行';

  @override
  String get equalizerPresetRock => '摇滚';

  @override
  String get equalizerPresetVocalBoost => '人声增强';

  @override
  String equalizerPresetSaved(String name) {
    return '预设“$name”已保存';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return '预设“$name”已删除';
  }

  @override
  String get favorites => '收藏';

  @override
  String get favorite => '收藏';

  @override
  String get addToFavorites => '添加到收藏';

  @override
  String get removeFromFavorites => '从收藏中移除';

  @override
  String get addedToFavorites => '已添加到收藏';

  @override
  String get removedFromFavorites => '已从收藏中移除';

  @override
  String get favoritesDescription => '你喜爱的曲目';

  @override
  String get noFavoritesYet => '暂无收藏内容';

  @override
  String get noFavoritesYetDesc => '点击歌曲上的爱心图标即可将其添加到收藏';

  @override
  String get audioOutput => '音频输出';

  @override
  String get wirelessAudio => '无线音频';

  @override
  String get standardAudioOutput => '内置 / 有线输出';

  @override
  String get speaker => '扬声器';

  @override
  String get headphones => '耳机';

  @override
  String get bluetooth => '蓝牙';

  @override
  String get airPlay => '隔空播放 (AirPlay)';

  @override
  String get castAudio => '投播 / 无线音频';

  @override
  String connectedTo(String device) {
    return '已连接至 $device';
  }

  @override
  String get airPlayOrBluetooth => '隔空播放与蓝牙';

  @override
  String get switchAudioDevice => '切换音频设备';

  @override
  String get activeRoute => '使用中';

  @override
  String get offlineOnlyWhenNoWifi => '无 Wi-Fi / 飞行模式时仅播放已下载内容';

  @override
  String get offlineOnlyWhenNoWifiDesc => '在飞行模式或断开 Wi-Fi 时防止在线流式传输远程文件。';

  @override
  String get trackNotDownloadedForOfflinePlayback => '该曲目未下载，无法离线播放。';

  @override
  String get scrobbling => '记录播放历史 (Scrobble)';

  @override
  String get enableLastFm => '启用 Last.fm';

  @override
  String get enableListenBrainz => '启用 ListenBrainz';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Last.fm 账户';

  @override
  String get lastFmCredentialsNotice => '您的凭据仅与 Last.fm 共享，绝不会与任何其他人共享。';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'ListenBrainz 账户';

  @override
  String get listenBrainzCredentialsNotice =>
      '您的令牌仅与 ListenBrainz 共享，绝不会与任何其他人共享。';

  @override
  String get logInToScrobble => '登录以同步您的音乐播放记录';

  @override
  String get enterUserToken => '输入 ListenBrainz 个人资料中的用户令牌';

  @override
  String authenticatedAs(String username) {
    return '已连接为 $username';
  }

  @override
  String get notConnected => '未连接';

  @override
  String get connect => '连接';

  @override
  String get userToken => '用户令牌';

  @override
  String get scrobblePodcasts => '记录播客历史';

  @override
  String get scrobblePodcastsDesc => '提交播客单集的播放记录';

  @override
  String get scrobbleWifiOnly => '仅在 Wi-Fi 下记录';

  @override
  String get scrobbleWifiOnlyDesc => '蜂窝网络下将记录加入队列，连入 Wi-Fi 后提交';

  @override
  String get pendingScrobbles => '待提交记录';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 条待提交记录',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc => '重新连接后将自动同步离线记录';

  @override
  String get flushScrobblesNow => '立即同步';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已同步 $countString 条记录',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => '导出诊断报告';

  @override
  String get exportDiagnosticReportSubtitle => '生成并分享用于问题排查的匿名化报告';

  @override
  String get termsOfUseSubtitle => 'Apple 标准 EULA（App Store 分发；源代码采用 AGPL-3.0）';

  @override
  String get viewOnline => '在线查看';

  @override
  String get offload => '卸载';

  @override
  String trackOffloaded(String title) {
    return '已卸载“$title”';
  }

  @override
  String offloadedTracksCount(int count) {
    return '已卸载 $count 首曲目';
  }

  @override
  String offloadingTracksCount(int count) {
    return '正在卸载 $count 首曲目...';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    return '剩余 $count 首（剩余 $duration）';
  }

  @override
  String get libraryGroupAlbum => '专辑';

  @override
  String get offlineOnlyDuration => '保持开启时长';

  @override
  String get offlineOnlyDurationUntilTurnedOff => '直到手动关闭';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc => '将一直保持开启，直到您手动关闭此设置。';

  @override
  String get offlineOnlyDuration30Min => '30 分钟';

  @override
  String get offlineOnlyDuration1Hour => '1 小时';

  @override
  String get offlineOnlyDuration2Hours => '2 小时';

  @override
  String get offlineOnlyDuration4Hours => '4 小时';

  @override
  String get offlineOnlyDuration8Hours => '8 小时';

  @override
  String get offlineOnlyDuration12Hours => '12 小时';

  @override
  String get offlineOnlyDuration24Hours => '24 小时';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return '将在 $time 自动关闭。';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return '将在明天 $time 自动关闭。';
  }

  @override
  String get downloadAllTracks => '下载所有曲目';

  @override
  String get mixtapeQueueDialogTitle => 'Mixtape 播放队列';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首待播曲目',
    );
    return '当前队列中有 $_temp0。您想为此次 Mixtape 会话新建队列，还是继续使用当前队列？';
  }

  @override
  String get startNewQueue => '新建队列';

  @override
  String get useCurrentQueue => '使用当前队列';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return '请输入主机设备上显示的 4 位 PIN 码以加入 $sessionName。';
  }

  @override
  String get confirmExternalHostTitle => '连接到主机？';

  @override
  String confirmExternalHostMessage(String host) {
    return '此二维码指向 $host。请仅加入您信任的人托管的 Mixtape 会话。';
  }

  @override
  String get hideFromMixtapeSearch => '在 Mixtape 搜索中隐藏';

  @override
  String get unhideFromMixtapeSearch => '在 Mixtape 搜索中取消隐藏';

  @override
  String get hiddenFromMixtapeSearch => '已从 Mixtape 搜索中隐藏';

  @override
  String get unhiddenFromMixtapeSearch => '已在 Mixtape 搜索中显示';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      '请保持 Ember 打开或开始播放曲目，以便 Wi-Fi 上的访客保持连接并搜索曲库。';

  @override
  String get keepScreenOn => '保持屏幕常亮';

  @override
  String get keepScreenOnWhileHostingSubtitle => '在此 Mixtape 会话期间防止屏幕自动锁定';

  @override
  String get keepScreenOnDefaultSubtitle => '主持 Mixtape 时自动保持屏幕常亮';

  @override
  String get mixtapeSectionGuestSearch => '访客搜索与内容';

  @override
  String get mixtapeSectionHostingDefaults => '默认主持设置';

  @override
  String get mixtapeSectionDefaultPermissions => '默认会话权限';

  @override
  String get mixtapeSectionSessionLimits => '会话限制';

  @override
  String get mixtapeSectionNetworkRelay => '网络与中继';

  @override
  String get mixtapeHiddenItemsTitle => '已从 Mixtape 搜索隐藏';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '已隐藏 $count 项';
  }

  @override
  String get mixtapeHiddenItemsNone => '无';

  @override
  String get mixtapeHiddenItemsEmpty => '没有从 Mixtape 访客搜索中隐藏的曲目、专辑或艺人。';

  @override
  String get mixtapeUnhideAll => '全部取消隐藏';

  @override
  String get mixtapeUnhideAllConfirm => '要让所有已隐藏的曲目、专辑和艺人重新在访客 Mixtape 搜索中显示吗？';

  @override
  String get mixtapeHideExplicit => '隐藏儿童不宜曲目';

  @override
  String get mixtapeHideExplicitSubtitle =>
      '在访客 Mixtape 搜索与点歌请求中排除 Explicit 曲目';

  @override
  String get mixtapeDefaultHostNickname => '默认主持人昵称';

  @override
  String get mixtapeDefaultHostingMode => '默认主持模式';

  @override
  String get mixtapeQueueStartBehavior => '启动时的队列行为';

  @override
  String get mixtapeQueueBehaviorAsk => '每次询问';

  @override
  String get mixtapeQueueBehaviorStartNew => '始终开始新队列';

  @override
  String get mixtapeQueueBehaviorUseCurrent => '始终使用当前队列';

  @override
  String get guestTrackRemoval => '访客移除曲目';

  @override
  String get allowGuestsToRemoveTracks => '允许访客从队列中移除任意曲目';

  @override
  String get lockGuestNicknamesByDefault => '默认锁定访客昵称';

  @override
  String get lockGuestNicknamesByDefaultSubtitle => '除非主持人解锁，否则保持分配的访客昵称锁定';

  @override
  String get mixtapeMaxGuests => '最大访客数';

  @override
  String get mixtapeMaxQueueLength => '最大队列长度';

  @override
  String get mixtapeLocalServerPort => '本地 Wi-Fi 服务器端口';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535（默认 8080）';

  @override
  String get mixtapeInvalidPortRange => '请输入 1024 到 65535 之间的端口。';

  @override
  String get screenOrientation => '屏幕方向';

  @override
  String get orientationSystem => '自动';

  @override
  String get orientationSystemSubtitle => '跟随设备旋转。';

  @override
  String get orientationPortrait => '竖屏';

  @override
  String get orientationPortraitSubtitle => '将应用锁定为竖屏方向。';

  @override
  String get orientationLandscape => '横屏';

  @override
  String get orientationLandscapeSubtitle => '将应用锁定为横屏方向。';

  @override
  String get showcaseAppearanceOrientationDesc => '选择应用是自动旋转，还是锁定在竖屏或横屏模式。';

  @override
  String get sourceCodeAndLicenseTitle => '源代码与许可证 (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'GNU AGPL-3.0 自由软件 · 在 GitHub 查看源码';

  @override
  String get showcaseSourceCodeDesc =>
      '查看 Ember Audio 的公开源代码仓库及 GNU AGPL-3.0 许可证。';

  @override
  String get aboutLicenseTitle => '许可证与源代码';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC。\nEmber Audio 是基于 GNU Affero General Public License v3.0 或更高版本 (AGPL-3.0-or-later) 发布的自由软件，并包含针对应用商店分发和平台 SDK 的第 7 条附加许可。您可以按照 AGPL-3.0 条款分发或修改本软件。本程序不提供任何形式的担保。';

  @override
  String get aboutMediaEngineCreditsBody =>
      '音频播放通过 media_kit_libs_audio 动态链接 FFmpeg (GNU LGPL-3.0+) 与 libmpv (GNU LGPL-2.1+)。请点击下方“开源许可证”查看完整的 AGPL-3.0、LGPL-3.0、LGPL-2.1 及第三方声明。';

  @override
  String get sourceCodeGithub => '源代码 (GitHub)';

  @override
  String get licenseAgplLabel => '许可证 (AGPL-3.0)';

  @override
  String get downloadStorageLimit => '下载存储空间上限';

  @override
  String get downloadStorageLimitDesc => '已下载音频的最大存储空间。设备始终至少保留 500 MB 可用空间。';

  @override
  String get downloadStorageLimitUnlimited => '无限制';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb GB';
  }

  @override
  String downloadStorageUsage(String used) {
    return '已使用 $used';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return '已使用 $used / $limit';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      '限制已下载曲目和播客可占用的本地存储空间。设备始终至少保留 500 MB 可用空间。';

  @override
  String get collapsePlayer => '收起播放器';

  @override
  String get buffering => '正在缓冲';

  @override
  String get playbackPosition => '播放进度';

  @override
  String get clear => '清除';

  @override
  String get done => '完成';

  @override
  String get edit => '编辑';

  @override
  String get zoomIn => '放大';

  @override
  String get zoomOut => '缩小';

  @override
  String get switchToVisualizer => '切换到可视化效果';

  @override
  String get switchToArtwork => '切换到专辑封面';

  @override
  String get shuffleOn => '随机播放：开';

  @override
  String get shuffleOff => '随机播放：关';

  @override
  String get repeatOff => '循环播放：关';

  @override
  String get repeatAll => '循环播放：全部';

  @override
  String get repeatOne => '循环播放：单曲';

  @override
  String get playbackStatusPlaying => '正在播放';

  @override
  String get playbackStatusPaused => '已暂停';

  @override
  String get serverName => '服务器名称';

  @override
  String fieldRequired(String field) {
    return '必须填写$field';
  }

  @override
  String get invalidPortRange => '请输入有效端口 (1–65535)';

  @override
  String get invalidServerUrlScheme => 'URL 必须以 http:// 或 https:// 开头';

  @override
  String get showPassword => '显示密码';

  @override
  String get hidePassword => '隐藏密码';

  @override
  String get showFrontCover => '显示正面封面';

  @override
  String get showBackCover => '显示背面封面';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return '正在处理第 $current/$total 个文件 ($percent%)';
  }

  @override
  String get importProcessingLibraryFiles => '正在处理媒体库文件...';

  @override
  String get getStarted => '开始使用';

  @override
  String get proPlansLoadFailed => '无法从商店加载订阅方案，请重试。';

  @override
  String proRateWeekly(String price) {
    return '周 $price';
  }

  @override
  String proRateMonthly(String price) {
    return '月 $price';
  }

  @override
  String proRateAnnual(String price) {
    return '年 $price';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return '确认购买后，费用将从您的 App Store 账户扣除。除非您在当前订阅期结束前至少 24 小时在 App Store 账户设置中取消，否则订阅将按每$rate自动续订。您可以随时在 Apple ID 账户设置中管理或取消订阅。点击继续即表示您同意此自动续订、我们的使用条款 (EULA) 和隐私政策。';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return '确认购买后，费用将从您的 Google Play 账户扣除。除非您在当前订阅期结束前在 Google Play 订阅中取消，否则订阅将按每$rate自动续订。Ember Audio 源代码采用 GNU AGPL-3.0 许可证；您的订阅可解锁托管云端 Mixtape 中继服务。';
  }

  @override
  String get loading => '正在加载';

  @override
  String get rssPreferSkipRewindControls => '优先使用快进/快退 10 秒控制';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      '在锁屏和媒体中心显示快进和快退 10 秒按钮，而不是上一曲和下一曲按钮';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      '播放播客单集时，在锁屏和媒体中心显示快退和快进 10 秒控制按钮，替代上一曲和下一曲。';
}

/// The translations for Chinese, as used in China (`zh_CN`).
class AppLocalizationsZhCn extends AppLocalizationsZh {
  AppLocalizationsZhCn() : super('zh_CN');

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => '媒体库';

  @override
  String get tabMusic => '音乐';

  @override
  String get tabRssFeeds => 'RSS 订阅';

  @override
  String get navSearch => '搜索';

  @override
  String get navPlaylists => '播放列表';

  @override
  String get navRemote => '远程';

  @override
  String get navSettings => '设置';

  @override
  String get nowPlaying => '正在播放';

  @override
  String get play => '播放';

  @override
  String get pause => '暂停';

  @override
  String get skipNext => '下一首';

  @override
  String get skipPrevious => '上一首';

  @override
  String get shuffle => '随机播放';

  @override
  String get repeat => '循环播放';

  @override
  String get queue => '播放队列';

  @override
  String get emptyLibrary => '暂无曲目。请导入媒体或从远程服务器下载。';

  @override
  String get importMedia => '导入媒体';

  @override
  String get scanLibrary => '扫描媒体库';

  @override
  String get unknownArtist => '未知艺术家';

  @override
  String get unknownAlbum => '未知专辑';

  @override
  String get unknownTitle => '未知曲目';

  @override
  String get artists => '艺术家';

  @override
  String get albums => '专辑';

  @override
  String get appearsOn => '参与作品';

  @override
  String get songs => '歌曲';

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 位艺术家',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 张专辑',
    );
    return '$_temp0';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首歌曲',
    );
    return '$_temp0';
  }

  @override
  String get createPlaylist => '创建播放列表';

  @override
  String get generateMoodPlaylist => '生成基于心情的播放列表';

  @override
  String get importRemotePlaylist => '从服务器导入';

  @override
  String get selectServer => '选择服务器';

  @override
  String get noRemotePlaylistsFound => '在此服务器上未找到播放列表。';

  @override
  String get noRemoteServersConfigured => '未配置远程服务器。';

  @override
  String get configureServerInRemote => '请在“远程”标签页中添加服务器以导入播放列表。';

  @override
  String get importPlaylist => '导入播放列表';

  @override
  String get importingPlaylist => '正在导入播放列表...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首曲目',
    );
    return '已导入播放列表“$name”（$_temp0）';
  }

  @override
  String get selectMood => '选择心情';

  @override
  String get regeneratePlaylist => '重新生成播放列表';

  @override
  String get renamePlaylist => '重命名播放列表';

  @override
  String get deletePlaylist => '删除播放列表';

  @override
  String get playlistName => '播放列表名称';

  @override
  String get addToPlaylist => '添加到播放列表';

  @override
  String get removeFromPlaylist => '从播放列表中移除';

  @override
  String get emptyPlaylist => '此播放列表为空。';

  @override
  String get remoteServers => '远程服务器';

  @override
  String get addServer => '添加服务器';

  @override
  String get serverType => '服务器类型';

  @override
  String get token => '令牌 (Token)';

  @override
  String get editServer => '编辑服务器';

  @override
  String get host => '主机';

  @override
  String get port => '端口';

  @override
  String get username => '用户名';

  @override
  String get password => '密码';

  @override
  String get remoteRoot => '远程根目录';

  @override
  String get testConnection => '测试连接';

  @override
  String get connectionSuccess => '连接成功';

  @override
  String get connectionFailed => '连接失败';

  @override
  String get browse => '浏览';

  @override
  String get download => '下载';

  @override
  String get downloads => '下载列表';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get retry => '重试';

  @override
  String get visualizer => '音乐律动/可视化';

  @override
  String get visualizerBars => '柱状图';

  @override
  String get visualizerWaveform => '波形图';

  @override
  String get visualizerCircular => '环形';

  @override
  String get visualizerAlbumArtBars => '专辑封面柱状图';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get language => '语言';

  @override
  String get appearance => '外观';

  @override
  String get colorScheme => '配色方案';

  @override
  String get playback => '播放设置';

  @override
  String get playbackSpeed => '播放速度';

  @override
  String get streamingQuality => '流媒体质量';

  @override
  String get downloadQuality => '下载质量';

  @override
  String get audioQualityLow => '低 (96 kbps)';

  @override
  String get audioQualityMedium => '中 (160 kbps)';

  @override
  String get audioQualityHigh => '高 (320 kbps)';

  @override
  String get audioQualityLossless => '无损';

  @override
  String get errorGeneric => '出错了';

  @override
  String get confirmDelete => '确定要删除此项吗？';

  @override
  String get noServers => '未配置服务器。';

  @override
  String get downloadQueued => '已加入下载队列';

  @override
  String get downloadComplete => '下载完成';

  @override
  String get downloadFailed => '下载失败';

  @override
  String get search => '搜索';

  @override
  String get tracks => '曲目';

  @override
  String get settings => '设置';

  @override
  String get resumePlayback => '恢复播放';

  @override
  String get crossfade => '淡入淡出';

  @override
  String get normalizeVolume => '音量平滑/标准化';

  @override
  String get normalizeVolumeSubtitle => '为所有曲目设置相同的音量级别';

  @override
  String get volumeLevel => '音量级别';

  @override
  String get volumeLevelQuiet => '柔和 (-19 LUFS)';

  @override
  String get volumeLevelQuietDesc => '最大动态范围；适合安静环境';

  @override
  String get volumeLevelNormal => '标准 (-14 LUFS)';

  @override
  String get volumeLevelNormalDesc => '标准；动态范围与音量均衡';

  @override
  String get volumeLevelLoud => '高亢 (-11 LUFS)';

  @override
  String get volumeLevelLoudDesc => '较高音量配以峰值限制器；适合嘈杂环境';

  @override
  String get autoRegenerateMoodPlaylists => '自动重新生成心情播放列表';

  @override
  String get downloadOverWifiOnly => '仅限 Wi-Fi 下载';

  @override
  String get downloadOverWifiOnlyDesc => '仅在连接 Wi-Fi 时执行后台下载与更新检查';

  @override
  String get downloadNotifications => '下载通知';

  @override
  String get downloadNotificationsDesc => '在应用外显示下载进度';

  @override
  String get downloadNotificationStyle => '下载进度显示方式';

  @override
  String get downloadNotificationStyleDesc => '选择在应用外显示下载进度的方式';

  @override
  String get downloadNotificationStyleNotifications => '通知';

  @override
  String get downloadNotificationStyleLiveActivities => '实时活动';

  @override
  String get maxConcurrentDownloads => '最大同时下载数';

  @override
  String get hideIncompatibleFiles => '隐藏不兼容的文件';

  @override
  String get hideIncompatibleFilesSubtitle => '在远程浏览器中过滤掉应用无法播放的文件';

  @override
  String get incompatibleFile => '不兼容的文件';

  @override
  String get libraryAndPerformance => '媒体库与性能';

  @override
  String get regenerateArtworkThumbnails => '重新生成封面缩略图';

  @override
  String get regenerateThumbnailsSubtitle =>
      '为所有曲目生成优化后的小 (128x128)、中 (512x512) 和大 (2048x2048) 缩略图';

  @override
  String get regeneratingThumbnails => '正在后台重新生成封面缩略图...';

  @override
  String regeneratedThumbnailsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已为 $count 首曲目重新生成缩略图',
    );
    return '$_temp0';
  }

  @override
  String downloadingTab(int count) {
    return '下载中 ($count)';
  }

  @override
  String queuedTab(int count) {
    return '等待中 ($count)';
  }

  @override
  String completedTab(int count) {
    return '已完成 ($count)';
  }

  @override
  String get clearDownloadCache => '清除下载缓存';

  @override
  String get clearDownloadCacheSubtitle => '从数据库中删除所有已完成的下载记录';

  @override
  String get downloadCacheCleared => '下载缓存已清除';

  @override
  String queuedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 首曲目加入队列',
    );
    return '$_temp0';
  }

  @override
  String get deleteTracks => '删除曲目';

  @override
  String confirmDeleteTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '确定要从磁盘中永久删除这 $count 首曲目吗？',
    );
    return '$_temp0';
  }

  @override
  String get editTags => '编辑标签';

  @override
  String get musicBrainzInfo => 'MusicBrainz 信息';

  @override
  String get toggleFilter => '切换过滤器';

  @override
  String get searchSongHint => '搜索歌曲...';

  @override
  String get genres => '流派';

  @override
  String get noTracksMatchFilter => '没有符合条件的曲目';

  @override
  String discNumber(int number) {
    return '光盘 $number';
  }

  @override
  String get options => '选项';

  @override
  String get trackInfo => '曲目信息';

  @override
  String get musicBrainzEnterArtistAlbum => '请输入艺术家和专辑名称，以便从 MusicBrainz 自动填充。';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return '在 MusicBrainz 上未找到 “$artist - $album” 的发行信息。';
  }

  @override
  String get selectRelease => '选择发行版本';

  @override
  String tracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首曲目',
    );
    return '$_temp0';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return '在 MusicBrainz 上未找到 “$artist - $album” 的曲目信息。';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已从 MusicBrainz 自动填充元数据（匹配到 $count 首曲目）',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzConnectionError => '无法连接到 MusicBrainz，请检查您的网络连接。';

  @override
  String musicBrainzFetchFailed(String error) {
    return '获取 MusicBrainz 数据失败：$error';
  }

  @override
  String get editTrackTags => '编辑曲目标签';

  @override
  String editTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '编辑标签（$count 首曲目）',
    );
    return '$_temp0';
  }

  @override
  String get autoFill => '自动填充';

  @override
  String get title => '标题';

  @override
  String get titleCannotBeEditedMulti => '无法同时编辑多首曲目的标题';

  @override
  String get artist => '艺术家';

  @override
  String get album => '专辑';

  @override
  String get trackNumberLabel => '音轨号';

  @override
  String get notApplicableMultiSelect => '多选时不适用';

  @override
  String get discNumberLabel => '碟号';

  @override
  String get genre => '流派';

  @override
  String get explicitContent => '含敏感/露骨内容 (Explicit)';

  @override
  String updatedTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已更新 $count 首曲目的标签',
    );
    return '$_temp0';
  }

  @override
  String get addToQueue => '添加到队列';

  @override
  String get failedToRecognizeFileFormat => '无法识别文件格式';

  @override
  String addedToQueue(String title) {
    return '已将 “$title” 添加到队列';
  }

  @override
  String get hide => '隐藏';

  @override
  String trackHidden(String title) {
    return '已隐藏 “$title”';
  }

  @override
  String get reorder => '重新排序';

  @override
  String get goToAlbum => '转到专辑';

  @override
  String get goToArtist => '转到艺术家';

  @override
  String get saveToLibrary => '保存到媒体库';

  @override
  String get close => '关闭';

  @override
  String countryLabel(String country) {
    return '国家/地区：$country';
  }

  @override
  String get noMusicBrainzData => '未找到 MusicBrainz 数据。';

  @override
  String get artistInfo => '艺术家信息';

  @override
  String get albumInfo => '专辑信息';

  @override
  String lengthLabel(String length) {
    return '时长：$length';
  }

  @override
  String releasedLabel(String date) {
    return '发行日期：$date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 个文件加入下载队列',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => '断开连接';

  @override
  String get confirmDisconnectServer => '确定要断开与此远程服务器的连接吗？';

  @override
  String get filePickerTimeout => '文件选择超时或无法访问文件。请确保文件存储在设备的本地路径中。';

  @override
  String get filePickerInaccessible => '无法访问选定的文件。请确保文件存储在设备的本地路径中。';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在导入 $count 个文件（已跳过 $skipped 个无法访问的文件）',
    );
    return '$_temp0';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在导入 $count 个文件...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return '文件选择器错误：$error';
  }

  @override
  String get importingMusic => '正在导入音乐';

  @override
  String selectedCount(int count) {
    return '已选择 $count 项';
  }

  @override
  String get deselectAll => '取消全选';

  @override
  String get selectAll => '全选';

  @override
  String get trash => '回收站';

  @override
  String get queueIsEmpty => '播放队列为空';

  @override
  String get playNext => '下一首播放';

  @override
  String playingNextTrack(String title) {
    return '下一首播放：$title';
  }

  @override
  String get uploadImage => '上传图片';

  @override
  String get removeImage => '移除图片';

  @override
  String get playlistImageUploaded => '播放列表图片上传成功';

  @override
  String failedToUploadImage(String error) {
    return '上传图片失败：$error';
  }

  @override
  String get playlistImageRemoved => '已移除播放列表图片';

  @override
  String failedToRemoveImage(String error) {
    return '移除图片失败：$error';
  }

  @override
  String get coverImage => '封面图片';

  @override
  String get remove => '移除';

  @override
  String get containerBgImage => '容器背景图片';

  @override
  String get reorderPlaylist => '调整播放列表顺序';

  @override
  String get noTracksInPlaylist => '播放列表中暂无曲目';

  @override
  String addedTracksToPlaylist(int count, String name) {
    return '已将 $count 首曲目添加到 “$name”';
  }

  @override
  String get noActiveDownloads => '暂无正在进行的下载';

  @override
  String get noQueuedDownloads => '下载队列为空';

  @override
  String get waitingInQueue => '正在队列中等待...';

  @override
  String get noCompletedDownloads => '暂无已完成的下载';

  @override
  String get completedTapToPlay => '已完成 · 点击播放';

  @override
  String playingFile(String fileName) {
    return '正在播放 $fileName';
  }

  @override
  String get songFileNotFound => '媒体库中未找到音频文件';

  @override
  String get importingMedia => '正在导入媒体...';

  @override
  String get importFiles => '导入文件';

  @override
  String queuedTracks(int count) {
    return '已将 $count 首曲目加入队列';
  }

  @override
  String trashedTracks(int count) {
    return '已将 $count 首曲目移至回收站';
  }

  @override
  String deletedTracksFromDisk(int count) {
    return '已从磁盘删除 $count 首曲目';
  }

  @override
  String get searchArtistHint => '搜索艺术家...';

  @override
  String get noArtistsMatchFilter => '没有符合条件的艺术家';

  @override
  String get noAlbumsMatchFilter => '没有符合条件的专辑';

  @override
  String get editArtistInfo => '编辑艺术家信息';

  @override
  String get biography => '个人简介';

  @override
  String get profilePicture => '头像/个人照片';

  @override
  String get change => '更改';

  @override
  String get setCover => '设置封面';

  @override
  String get setBackground => '设置背景';

  @override
  String get suggestedBandcampSquare => '推荐的 Bandcamp 照片（方形优先）';

  @override
  String get suggestedBandcampRect => '推荐的 Bandcamp 照片（矩形优先）';

  @override
  String get suggestedPhotos => '推荐照片';

  @override
  String artistImageUploaded(String artist) {
    return '已成功为 $artist 上传图片';
  }

  @override
  String artistImageRemoved(String artist) {
    return '已移除 $artist 的图片';
  }

  @override
  String get queueArtist => '将艺术家的所有曲目加入队列';

  @override
  String get uploadArtistImage => '上传艺术家图片';

  @override
  String get removeArtistImage => '移除艺术家图片';

  @override
  String get changeLinkedWebsite => '更改关联网站';

  @override
  String get linkArtistWebsite => '关联艺术家网站';

  @override
  String get refreshArtistInfo => '刷新艺术家信息';

  @override
  String get select => '选择';

  @override
  String get trashTracks => '将曲目移至回收站';

  @override
  String linkArtistTitle(String artist) {
    return '关联 $artist';
  }

  @override
  String get linkArtistPrompt =>
      '请输入 MusicBrainz URL/MBID 或 Bandcamp URL 以与此艺术家关联：';

  @override
  String get urlOrMbidLabel => 'URL 或 MBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... 或 MBID 或 Bandcamp URL';

  @override
  String get linkingArtistInfo => '正在关联并抓取艺术家信息...';

  @override
  String errorLinkingArtist(String error) {
    return '关联艺术家时出错：$error';
  }

  @override
  String get successfullyLinkedArtist => '成功关联艺术家';

  @override
  String get link => '关联';

  @override
  String get refreshingArtistInfo => '正在刷新艺术家信息...';

  @override
  String errorRefreshingArtist(String error) {
    return '刷新艺术家信息时出错：$error';
  }

  @override
  String get successfullyRefreshedArtist => '成功刷新艺术家信息';

  @override
  String get importCompleted => '导入成功完成';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首曲目',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · 下载中';
  }

  @override
  String get newestAdded => '按最新添加排序';

  @override
  String get oldestAdded => '按最早添加排序';

  @override
  String get sortPlaylist => '播放列表排序';

  @override
  String votes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 票',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzReturnedMultipleGenres =>
      'MusicBrainz 返回了多个流派。请为曲目标签选择一个主要流派：';

  @override
  String get apply => '应用';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 张封面图',
    );
    return '$_temp0';
  }

  @override
  String get allTags => '所有标签';

  @override
  String get addTag => '添加标签';

  @override
  String get tagName => '标签名称';

  @override
  String get tagHint => '例如：COMMENT';

  @override
  String get value => '值';

  @override
  String get savedLocally => '已保存到设备';

  @override
  String get remoteLocation => '存储在远程服务器';

  @override
  String get addToLibrary => '添加到媒体库';

  @override
  String get addedToLibrary => '已添加到媒体库';

  @override
  String get queued => '排队中';

  @override
  String get noDownloads => '暂无下载';

  @override
  String get currentDirectory => '当前目录';

  @override
  String get crashReporting => '崩溃报告';

  @override
  String get crashReportingSubtitle => '发送匿名崩溃报告以帮助修复应用问题。不会记录用户身份。';

  @override
  String get crashReportingDialogMessage =>
      '出现问题时通过分享匿名崩溃报告帮助我们改进 Ember Audio。不会记录个人数据。';

  @override
  String get decline => '拒绝';

  @override
  String get accept => '接受';

  @override
  String get cropPositionProfilePicture => '调整头像位置';

  @override
  String get cropPositionImage => '调整图片位置';

  @override
  String get cropPositionContainerBackground => '调整背景位置';

  @override
  String get customTag => '自定义标签';

  @override
  String get removeTag => '移除标签';

  @override
  String get playlistDescription => '描述';

  @override
  String get statusRunning => '运行中';

  @override
  String get statusQueued => '已排队';

  @override
  String get statusFailed => '失败';

  @override
  String get statusCompleted => '已完成';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => '色彩模式';

  @override
  String get layoutMode => '布局模式';

  @override
  String get layoutList => '列表布局';

  @override
  String get layoutTile => '平铺布局';

  @override
  String get density => '显示密度';

  @override
  String get densitySpacious => '宽松';

  @override
  String get densitySpaciousSubtitle => '元素间距较大。适合大屏幕。';

  @override
  String get densityNormal => '标准';

  @override
  String get densityNormalSubtitle => '标准间距，清晰易读。适合中等屏幕。';

  @override
  String get densityCompact => '紧凑';

  @override
  String get densityCompactSubtitle => '元素间距极小，列表中不显示封面。适合小屏幕。';

  @override
  String get privacyAndDiagnostics => '隐私与诊断';

  @override
  String get welcomeBack => '欢迎回来。';

  @override
  String get splashWarmingUp => '正在加载，请稍候...';

  @override
  String get highQualityAudio => '高质量音频';

  @override
  String get errorUnexpected => '意外错误';

  @override
  String get errorDatabase => '数据库错误';

  @override
  String get errorFile => '文件错误';

  @override
  String get errorNetwork => '网络错误';

  @override
  String get errorRemote => '远程错误';

  @override
  String get errorPlayback => '播放错误';

  @override
  String get errorValidation => '验证错误';

  @override
  String get errorNotFound => '未找到';

  @override
  String get sort => '排序';

  @override
  String get privacyPolicyTitle => '隐私政策与数据权利';

  @override
  String get privacyPolicySubtitle => '查看 GDPR、CCPA 说明及离线数据权利';

  @override
  String get privacyPolicyOfflineTitle => '您的隐私与离线优先设计';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audio 是一款离线优先的音乐播放器。您的媒体库、播放次数、播放列表和设置均保存在本地设备的加密 SQLite 数据库中。';

  @override
  String get privacyPolicyGdprTitle => 'GDPR 与 CCPA 合规性';

  @override
  String get privacyPolicyGdprBody =>
      '• 数据所有权：我们不会出售、出租或变现任何用户数据。\n• 遥测与崩溃日志：通过 Firebase Crashlytics 发送崩溃报告完全遵循自愿原则。您可随时在“设置 > 隐私与诊断”中更改此选项。\n• 删除权：清除本地应用数据会立即从您的设备中删除存储的媒体文件和缓存数据，而在设置中使用“清除下载缓存”会从数据库中删除已下载的文件记录。';

  @override
  String get privacyPolicySafeHarborTitle => '版权安全港与远程同步条款';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audio 是一款客户端媒体播放器工具。远程连接功能（SFTP、Subsonic、Plex）仅专为串流和管理您的个人家庭服务器（NAS）及合法获取的媒体库而设计。Ember Audio 不托管、索引或分发受版权保护的内容。';

  @override
  String get privacyPolicyThirdPartyTitle => '第三方服务与元数据';

  @override
  String get privacyPolicyThirdPartyBody =>
      '艺术家和专辑元数据查询通过授权的公共 REST API（MusicBrainz 和 Cover Art Archive）处理。MetaBrainz Foundation 商标和开放元数据均在 CC0 / Creative Commons 许可下予以署名。';

  @override
  String get aboutAndLegalTitle => '关于 Ember 与商标';

  @override
  String get aboutAndLegalSubtitle => '数据来源署名、商标声明及开源许可证';

  @override
  String get aboutMetadataCreditsTitle => '音乐元数据与数据来源';

  @override
  String get aboutMetadataCreditsBody =>
      '艺术家、专辑和曲目元数据由 MusicBrainz / MetaBrainz Foundation 根据 Creative Commons CC0 许可证提供。';

  @override
  String get aboutTrademarkNoticesTitle => '商标声明';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlay 是 Apple Inc. 在美国和其他国家/地区注册的商标。\n• Android Auto 是 Google LLC 的商标。\n• MusicBrainz 和 MetaBrainz 是 MetaBrainz Foundation Inc. 的注册商标。\n• FFmpeg 是 FFmpeg 项目创始人 Fabrice Bellard 的商标。';

  @override
  String get openSourceLicenses => '开源许可证';

  @override
  String get remoteServerNotice =>
      '注意：远程连接（SFTP、Subsonic、Plex）仅适用于从您的个人家庭服务器（NAS）及授权媒体库串流播放。';

  @override
  String get importTracksPromptTitle => '将曲目导入媒体库？';

  @override
  String get importTracksPromptBody => '是否将在此远程服务器上找到的所有曲目导入到您的媒体库中？';

  @override
  String get importTracksButton => '导入曲目';

  @override
  String get importTracksNotNow => '暂不';

  @override
  String get importFoundTracks => '导入找到的曲目';

  @override
  String tracksImportedSuccess(int count) {
    return '已成功导入 $count 首曲目';
  }

  @override
  String get remoteImports => '导入';

  @override
  String get noImports => '暂无导入记录';

  @override
  String get clearImportHistory => '清除已完成的导入';

  @override
  String importProgress(int processed, int total) {
    return '已导入 $processed / $total 首曲目';
  }

  @override
  String get importingServer => '正在建立服务器索引...';

  @override
  String importErrors(int count) {
    return '$count 个错误';
  }

  @override
  String get viewImportProgress => '查看进度';

  @override
  String importStarted(String serverName) {
    return '已开始导入 $serverName';
  }

  @override
  String get resumeImport => '恢复导入';

  @override
  String get importCancelled => '导入已取消';

  @override
  String get skippingExistingTracks => '正在跳过已导入的曲目...';

  @override
  String get unsubscribePodcast => '取消订阅播客';

  @override
  String confirmUnsubscribePodcast(String title) {
    return '确定要取消订阅“$title”吗？';
  }

  @override
  String get unsubscribe => '取消订阅';

  @override
  String get deleteDownload => '删除下载';

  @override
  String get markAsPlayed => '标记为已播放';

  @override
  String get unhide => '取消隐藏';

  @override
  String get unsubscribeRssFeed => '取消订阅RSS源';

  @override
  String get sortEpisodes => '排序剧集';

  @override
  String get sortNewestFirst => '最新优先';

  @override
  String get sortOldestFirst => '最早优先';

  @override
  String get noEpisodesInFeed => '在此RSS源中未找到任何剧集。';

  @override
  String get addRssPodcastFeed => '添加RSS播客源';

  @override
  String get enterRssFeedUrlDescription => '输入RSS源URL以订阅播客频道：';

  @override
  String get feedUrl => '源URL';

  @override
  String get orPickPopularFeed => '或选择热门源：';

  @override
  String get subscribe => '订阅';

  @override
  String get playLatestEpisode => '播放最新单集';

  @override
  String get addRssFeed => '添加RSS源';

  @override
  String get noRssFeedsSubscribed => '未订阅任何RSS源';

  @override
  String get subscribeRssFeedsDescription => '订阅播客RSS源以直接在Ember Audio中流式播放剧集。';

  @override
  String get subscribedPodcasts => '已订阅播客';

  @override
  String subscribedPodcastsCount(int count) {
    return '已订阅播客 ($count)';
  }

  @override
  String get refreshAllFeeds => '刷新所有源';

  @override
  String get podcast => '播客';

  @override
  String episodeCount(int count) {
    return '$count 集';
  }

  @override
  String get episodes => '剧集';

  @override
  String get rssCheckNewEpisodes => '在后台检查新剧集';

  @override
  String get rssCheckNewEpisodesDesc => '在后台定期检查已订阅源的新剧集';

  @override
  String get rssCheckFrequency => '检查频率';

  @override
  String get rssCheckFrequencyDesc => '在后台检查新剧集的频率';

  @override
  String get rssInterval15Min => '15分钟';

  @override
  String get rssInterval30Min => '30分钟';

  @override
  String get rssInterval1Hour => '1小时';

  @override
  String get rssInterval4Hours => '4小时';

  @override
  String get rssInterval6Hours => '6小时';

  @override
  String get rssInterval12Hours => '12小时';

  @override
  String get rssIntervalOncePerDay => '每天一次';

  @override
  String get rssShowNotification => '显示新剧集通知';

  @override
  String get rssShowNotificationDesc => '在已订阅源发布新剧集时发送通知';

  @override
  String get rssAutoDownload => '自动下载新剧集';

  @override
  String get rssAutoDownloadDesc => '在已订阅源发现新剧集时下载音频文件';

  @override
  String get deleteCompletedPodcastDownloads => '删除已播放完毕的播客剧集';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      '播放完毕后从设备中删除本地音频文件；剧集仍保留在源中以供流式播放。';

  @override
  String get lyrics => '歌词';

  @override
  String get lyricsSynced => '同步';

  @override
  String get lyricsUnsynced => '未同步';

  @override
  String get noLyricsFound => '未找到歌词';

  @override
  String get selectLrcFile => '选择 .lrc 文件';

  @override
  String get backToPlayer => '返回播放器';

  @override
  String get setLyricsManually => '手动设置歌词';

  @override
  String get setLyricsFile => '设置歌词文件（同步/未同步 *.lrc）';

  @override
  String get lyricsFileLoadedSuccess => '歌词文件加载成功';

  @override
  String failedToLoadLyrics(String error) {
    return '加载歌词失败：$error';
  }

  @override
  String get assignLyricsToTrack => '为曲目分配歌词';

  @override
  String get searchTracksHint => '搜索曲目...';

  @override
  String lyricsAssignedToTrack(String title) {
    return '歌词已分配至“$title”';
  }

  @override
  String failedToAssignLyrics(String error) {
    return '分配歌词失败：$error';
  }

  @override
  String failedToLoadTracks(String error) {
    return '加载曲目失败：$error';
  }

  @override
  String get unexpectedErrorOccurred => '发生意外错误';

  @override
  String get lyricsSavedSuccess => '歌词保存成功';

  @override
  String failedToSaveLyrics(String error) {
    return '保存歌词失败：$error';
  }

  @override
  String editLyricsTitle(String title) {
    return '编辑歌词 - $title';
  }

  @override
  String get addLyricLine => '添加歌词行';

  @override
  String get saveLyrics => '保存歌词';

  @override
  String get setCurrentScrubberTime => '设置当前播放进度时间';

  @override
  String get lyricLineTextHint => '歌词行文本...';

  @override
  String get deleteLine => '删除行';

  @override
  String get notAvailableOffline => '离线不可用';

  @override
  String trackCount(int count) {
    return '$count 首曲目';
  }

  @override
  String get selectTrackToAssignLyrics => '选择要分配此歌词的曲目';

  @override
  String get justNow => '刚刚';

  @override
  String minutesAgo(int count) {
    return '$count分钟前';
  }

  @override
  String hoursAgo(int count) {
    return '$count小时前';
  }

  @override
  String get yesterday => '昨天';

  @override
  String get offloadUnusedDownloads => '卸载未使用的下载内容';

  @override
  String get offloadUnusedDownloadsSubtitle => '如果长时间未收听，自动卸载已下载的曲目和播客';

  @override
  String get libraryGrouping => '音乐库分组';

  @override
  String get libraryGroupingSubtitle => '在音乐库中按曲目艺术家或专辑艺术家对艺术家进行分组';

  @override
  String get libraryGroupArtist => '艺术家';

  @override
  String get libraryGroupAlbumArtist => '专辑艺术家';

  @override
  String get offloadNever => '从不';

  @override
  String get offload1Week => '1 周';

  @override
  String get offload1Month => '1 个月';

  @override
  String get offload6Months => '6 个月';

  @override
  String get offload1Year => '1 年以上';

  @override
  String get viewTrash => '查看回收站';

  @override
  String get viewTrashSubtitle => '查看并管理已标记删除的曲目';

  @override
  String get restore => '恢复';

  @override
  String get restoreTracks => '恢复曲目';

  @override
  String restoredTracks(int count) {
    return '已恢复 $count 首曲目';
  }

  @override
  String get deletePermanently => '永久删除';

  @override
  String get trashEmpty => '回收站为空';

  @override
  String get trashEmptySubtitle => '移至回收站的曲目将在此保留7天，之后将被永久删除';

  @override
  String trashDaysRemaining(int count) {
    return '剩余 $count 天后永久删除';
  }

  @override
  String trashHoursRemaining(int count) {
    return '剩余 $count 小时后永久删除';
  }

  @override
  String trashMinutesRemaining(int count) {
    return '剩余 $count 分钟后永久删除';
  }

  @override
  String get trashDeletingSoon => '即将删除';

  @override
  String get showcaseSkip => '跳过';

  @override
  String get showcaseNext => '下一步';

  @override
  String get showcaseLibraryTabsDesc => '在曲目、专辑、艺术家和流派视图之间切换。';

  @override
  String get showcaseFilterDesc => '按专辑名称、艺术家或标签筛选媒体库。';

  @override
  String get showcaseLibraryMixtapeDesc => '发起或加入协作磁带会话，与好友同步收听音乐。';

  @override
  String get showcaseImportMediaDesc => '扫描设备文件夹或远程服务器以添加音频曲目。';

  @override
  String get showcaseSearchDesc => '在整个音乐收藏中搜索曲目、专辑和艺术家。';

  @override
  String get showcaseArtistHeaderDesc => '播放所有艺术家曲目、随机播放全部作品或编辑艺术家信息。';

  @override
  String get showcaseArtistAlbumsFilterDesc => '快速筛选该艺术家的专辑列表。';

  @override
  String get showcaseAlbumHeaderDesc => '播放专辑内所有曲目、随机播放或编辑元数据标签。';

  @override
  String get showcaseAlbumTracksFilterDesc => '快速筛选此专辑内的曲目。';

  @override
  String get showcaseTrashDesc => '选择回收站中的曲目以恢复到媒体库或永久删除。';

  @override
  String get showcasePlaylistsAddDesc => '创建标准歌单或由AI生成的智能情绪歌单。';

  @override
  String get showcasePlaylistHeaderDesc => '播放、随机播放、重命名或导出歌单。';

  @override
  String get showcasePlaylistFilterDesc => '在此歌单中搜索曲目并调整播放顺序。';

  @override
  String get showcaseNowPlayingScrubberDesc => '拖动进度条跳转播放位置并查看时长进度。';

  @override
  String get showcaseNowPlayingControlsDesc => '控制播放、暂停、切歌以及切换随机或循环播放模式。';

  @override
  String get showcaseNowPlayingQueueDesc => '打开播放队列查看、调整和管理待播曲目。';

  @override
  String get showcaseNowPlayingLyricsDesc => '切换歌曲实时同步歌词显示或查看播客单集说明。';

  @override
  String get showcaseNowPlayingSleepTimerDesc => '设置睡眠定时器，在指定时长后或单曲结束时自动暂停播放。';

  @override
  String get showcaseLrcTrackPickerDesc => '搜索媒体库曲目以关联此 LRC 歌词文件。';

  @override
  String get showcaseLyricsSaveDesc => '将同步的 LRC 时间戳保存到音频标签或独立文件。';

  @override
  String get showcaseLyricsWaveformDesc => '拖动音频波形以精确调整时间戳位置。';

  @override
  String get showcaseLyricsLinesDesc => '轻点歌词行即可随音频实时同步歌词。';

  @override
  String get showcaseRemoteAddServerDesc =>
      '添加新的 WebDAV、Subsonic 或 Plex 远程流媒体服务器。';

  @override
  String get showcaseRemoteServersDesc => '浏览远程音乐库、在线串流音频或下载曲目以供离线收听。';

  @override
  String get showcaseRemoteServerTypeDesc =>
      '选择服务器协议：用于 SSH 直接文件访问的 SFTP、Subsonic 或 Plex。';

  @override
  String get showcaseRemoteBrowsePathDesc => '当前远程目录路径和服务器名称。';

  @override
  String get showcaseRemoteBrowseActionsDesc => '将远程音频文件导入媒体库或查看进行中的下载。';

  @override
  String get showcaseRemoteDownloadsDesc => '监控进行中、等待中、失败及已完成的下载任务。';

  @override
  String get showcaseRemoteImportsDesc => '跟踪后台媒体库同步、元数据提取和远程曲目索引进度。';

  @override
  String get showcaseRssFeedHeaderDesc => '查看播客详情、播放最新一期单集或刷新订阅源信息。';

  @override
  String get showcaseRssFeedSearchDesc => '搜索单集标题并按发布日期排序。';

  @override
  String get showcaseAppearanceThemeDesc => '在跟随系统、浅色模式和深色模式之间选择。';

  @override
  String get showcaseAppearanceLayoutDesc => '在紧凑列表视图和丰富媒体卡片网格之间切换。';

  @override
  String get showcaseColorSchemeDesc => '选择 Ember Audio 全局按钮、滑块和高亮强调的主题色调。';

  @override
  String get showcaseVisualizerStyleDesc => '选择音频可视化效果样式：频谱柱、波形图、环形频谱或封面柱状图。';

  @override
  String get showcasePlaybackQualityDesc => '设置远程流式播放的默认音频码率与质量。';

  @override
  String get showcasePlaybackBehaviorDesc => '启用断点续播与曲目间淡入淡出无缝过渡效果。';

  @override
  String get showcaseDownloadsQualityDesc => '选择用于离线存储的音频格式与下载音质。';

  @override
  String get showcaseDownloadsConcurrencyDesc => '限制并发下载任务数以平衡网络带宽与电池消耗。';

  @override
  String get showcaseRssAutoCheckDesc => '在后台自动检查已订阅播客频道的最新单集。';

  @override
  String get showcaseRssAutoDownloadDesc => '新单集发布时自动下载到本地存储。';

  @override
  String get showcaseOffloadDownloadsDesc => '自动卸载长期未收听的下载内容以释放设备存储空间。';

  @override
  String get showcaseTrashBinDesc => '管理已删除曲目、恢复歌曲或永久清空回收站。';

  @override
  String get showcaseCrashReportingDesc => '开启或关闭匿名错误遥测与崩溃诊断报告。';

  @override
  String get showcaseMixtapeHostDesc => '发起协作收听会话，向好友广播音乐并同步播放进度。';

  @override
  String get showcaseMixtapeJoinDesc => '通过6位PIN码或扫描二维码加入活跃的磁带会话，实时共同收听。';

  @override
  String get showcaseEqualizerEnableDesc => '启用或停用自定义音频均衡器与DSP声音处理。';

  @override
  String get showcaseEqualizerPresetsDesc => '从低音增强、人声或摇滚等调音预设中选择，或保存专属自定义预设。';

  @override
  String get showcaseEqualizerBandsDesc => '微调各个频段滑块，量身打造符合个人喜好的声音表现。';

  @override
  String get showcaseScrobblingLastFmDesc => '关联您的Last.fm账号，自动记录播放曲目并同步收听历史。';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      '输入ListenBrainz用户令牌，提交开放收听数据并探索音乐统计。';

  @override
  String get showcaseNowPlayingSpeedDesc => '在0.5倍至2.0倍之间自由调节音频播放速度。';

  @override
  String get showcaseAppearanceDensityDesc => '配置列表和控件的信息密度与视觉间距。';

  @override
  String get showcasePlaybackCrossfadeDesc => '开启淡入淡出叠播，实现连续歌曲之间的丝滑过渡。';

  @override
  String get showcasePlaybackNormalizeDesc => '自动均衡音量大小，防止不同专辑之间音量忽大忽小。';

  @override
  String get showcasePlaybackMoodPlaylistDesc => '随着收听偏好的演进，自动刷新动态心情歌单。';

  @override
  String get showcasePlaybackOfflineOnlyDesc => '未连接Wi-Fi时，限制仅播放本地已下载的曲目。';

  @override
  String get showcasePlaybackEqualizerDesc => '打开图形均衡器，细致调节各频段、声音预设及低音增强。';

  @override
  String get showcaseDownloadsWifiOnlyDesc => '仅允许在Wi-Fi网络下进行下载和更新检查，节省移动数据流量。';

  @override
  String get showcaseDownloadsNotificationsDesc => '通过系统通知或实时活动随时掌握下载进度。';

  @override
  String get showcaseDownloadsIncompatibleDesc => '浏览服务器时自动隐藏播放器不支持的媒体文件。';

  @override
  String get showcaseDownloadsDeleteCompletedDesc => '播客单集播放完毕后自动清理已下载的音频文件。';

  @override
  String get showcaseDownloadsClearCacheDesc => '清理缓存和已完成的音频下载，释放设备存储空间。';

  @override
  String get showcaseRssFrequencyDesc => '设置应用检查播客源新单集的轮询频率。';

  @override
  String get showcaseRssNotificationDesc => '在新播客单集发布时接收系统推送通知。';

  @override
  String get showcaseLibraryGroupingDesc => '选择主要按单曲艺术家还是专辑艺术家对音乐库进行分类。';

  @override
  String get showcaseRegenerateThumbnailsDesc => '重新生成所有缓存的专辑封面缩略图，提升音乐库载入性能。';

  @override
  String get showcasePrivacyPolicyDesc => '查阅透明的隐私政策以及关于您数据安全的相关说明。';

  @override
  String get showcaseTermsOfUseDesc => '查看Apple标准最终用户许可协议（EULA）及法律条款。';

  @override
  String get showcaseAboutLegalDesc => '查看应用版本详情、开源库许可协议以及项目法律声明。';

  @override
  String get showcaseExportDiagnosticsDesc => '生成并导出诊断日志与设备状态，以便协助排查问题。';

  @override
  String get showcaseResetToursDesc => '重置所有新手引导，重新体验功能介绍向导。';

  @override
  String get showcaseScrobblePrefsDesc => '管理播客记录偏好，并将记录同步限制在Wi-Fi网络下。';

  @override
  String get showcaseScrobbleQueueDesc => '查看等待同步的离线记录队列，并立即手动同步。';

  @override
  String get showcaseEqualizerToneDesc => '使用专属滑块增强低音饱满度或提升高音清晰度。';

  @override
  String get showcaseMiniPlayerFavoriteDesc => '点击爱心图标，快速将当前曲目添加至收藏或从中移除。';

  @override
  String get showcaseAlbumFavoriteDesc => '点击爱心图标，快速将此专辑添加至收藏或从中移除。';

  @override
  String get resetFeatureTours => '重置功能引导';

  @override
  String get resetFeatureToursSubtitle => '在所有页面重新启用新功能新手引导';

  @override
  String get featureToursResetSuccess => '功能引导已重置，将在各个页面重新展示。';

  @override
  String get pauseEpisode => '暂停单集';

  @override
  String noEpisodesMatching(String query) {
    return '未找到匹配 \"$query\" 的单集';
  }

  @override
  String podcastEpisodeCount(int count) {
    return '$count 个单集';
  }

  @override
  String get pullDownToRefreshFeed => '下拉刷新订阅源';

  @override
  String get episodeDescription => '剧集简介';

  @override
  String get noDescriptionAvailable => '此剧集暂无简介。';

  @override
  String get enableNotifications => '开启通知';

  @override
  String get disableNotifications => '关闭通知';

  @override
  String get enableAutoDownload => '开启自动下载';

  @override
  String get disableAutoDownload => '关闭自动下载';

  @override
  String get viewDescription => '查看描述';

  @override
  String get viewDownloaded => '查看已下载';

  @override
  String get viewAll => '查看全部';

  @override
  String get downloaded => '已下载';

  @override
  String get noDownloadedEpisodes => '没有已下载的剧集';

  @override
  String get proUnlockedTitle => '🔥 欢迎使用 Ember Pro！Cloud Mixtapes 已解锁。';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated => '所有高级功能现已解锁。通过云中继与好友一起即兴合奏吧！';

  @override
  String get proPaywallHeadline => '随时随地\n发起 Cloud Mixtapes';

  @override
  String get proPaywallSubheadline => '跨 Wi-Fi 与蜂窝移动网络与好友一起听歌，零配置秒连。';

  @override
  String get proFeatureCrossNetworkRelayTitle => '跨网络中继';

  @override
  String get proFeatureCrossNetworkRelayDesc => '访客只需输入 6 位房间代码，即可从任意网络快速加入。';

  @override
  String get proFeatureSyncPlaybackTitle => '低于 50ms 极速同步播放';

  @override
  String get proFeatureSyncPlaybackDesc =>
      '由 Cloudflare Durable Objects 驱动，点歌排队与投票零延迟。';

  @override
  String get proFeatureArtworkStreamingTitle => '实时专辑封面串流';

  @override
  String get proFeatureArtworkStreamingDesc => '自动编码并向访客高速分发高清专辑缩略图。';

  @override
  String get proFeatureUnlimitedFriendsTitle => '不限好友人数';

  @override
  String get proFeatureUnlimitedFriendsDesc => '只需房主开通 Pro，所有受邀好友均可免费加入。';

  @override
  String get proPlanAnnual => '按年订阅';

  @override
  String get proPlanAnnualBadge => '超值推荐 • 立省 68%';

  @override
  String get proPlanMonthly => '按月订阅';

  @override
  String get proPlanMonthlyBadge => '立省 30%';

  @override
  String get proPlanWeekly => '按周订阅';

  @override
  String get proPlanWeeklySubtitle => '随时取消，灵活自由';

  @override
  String get proConnectingToStore =>
      '正在连接应用商店... (请在 App Store Connect 中配置 StoreKit IAP)';

  @override
  String get proContinueButton => '开通 Ember Pro';

  @override
  String get restorePurchases => '恢复购买';

  @override
  String get notNow => '暂不需要';

  @override
  String get proSubscriptionDisclaimer =>
      '订阅将自动续订。您可以随时在 Apple App Store 或 Google Play 设置中取消。';

  @override
  String get termsOfUseEula => '使用条款 (EULA)';

  @override
  String get cloudRelayServer => '云端中继服务器';

  @override
  String get cloudRelayServerNotice =>
      '官方中继服务器 (api.emberaud.io) 需要 Ember Pro 订阅。如果您克隆了代码库并在 Cloudflare 或 VPS 上自建了服务，可在此填写您的自建域名免费使用。';

  @override
  String get customServerDomain => '自定义服务器域名';

  @override
  String get customServerDomainHint => '例如 mixtape.yourdomain.com';

  @override
  String get resetToDefault => '恢复默认';

  @override
  String get mixtapeSessions => 'Mixtape 派对';

  @override
  String get collaborativeListening => '协作共享听歌';

  @override
  String get collaborativeListeningSubtitle => '无需注册账号，通过云端或局域网 Wi-Fi 一起畅听音乐。';

  @override
  String get startMixtape => '发起 Mixtape';

  @override
  String get startMixtapeSubtitle => '作为房主主持播放，让好友一起点歌和点赞投票';

  @override
  String get hostDisplayName => '房主昵称';

  @override
  String get hostDisplayNameHint => '例如 Alex';

  @override
  String get cloud => '云端';

  @override
  String get selfHostedBadge => '自建服务器';

  @override
  String get localWiFi => '局域网 Wi-Fi';

  @override
  String get startMixtapeButton => '开启 Mixtape';

  @override
  String get joinMixtape => '加入 Mixtape';

  @override
  String get joinMixtapeSubtitle => '连接附近的派对或输入 PIN 码';

  @override
  String get findAndJoinSessions => '查找并加入派对';

  @override
  String addedToMixtapeTrack(String title) {
    return '已添加到 Mixtape: $title';
  }

  @override
  String get typeAboveToSearchHost => '在上方输入即可搜索房主的音乐库';

  @override
  String noTracksFoundMatching(String query) {
    return '未找到与 \"$query\" 匹配的歌曲';
  }

  @override
  String get changeYourNickname => '修改昵称';

  @override
  String get nickname => '昵称';

  @override
  String get enterYourNickname => '输入您的昵称';

  @override
  String get mixtapeSession => 'Mixtape 派对';

  @override
  String get notConnectedToMixtape => '尚未加入任何 Mixtape 派对';

  @override
  String hostMixtapeTitle(String nickname) {
    return '$nickname 的 Mixtape';
  }

  @override
  String get searchHostLibraryAndAdd => '搜索房主曲库并点歌';

  @override
  String get nowPlayingOnHost => '房主正在播放';

  @override
  String get noTrackPlaying => '暂无播放曲目';

  @override
  String get waitingForHostMusic => '等待房主播放音乐...';

  @override
  String get yourIdentity => '您的身份';

  @override
  String get nameLockedByHost => '昵称已被房主锁定';

  @override
  String get locked => '已锁定';

  @override
  String get rename => '改名';

  @override
  String get lockedByHost => '已被房主锁定';

  @override
  String participantsHeaderCount(int count) {
    return '参与者 ($count)';
  }

  @override
  String get youBadge => '你';

  @override
  String get hostBadge => '房主';

  @override
  String get renameYourself => '修改自己的昵称';

  @override
  String get leaveMixtape => '退出 Mixtape';

  @override
  String get manageGuest => '管理访客';

  @override
  String get guestNickname => '访客昵称';

  @override
  String get enterNewNickname => '输入新昵称';

  @override
  String get lockName => '锁定昵称';

  @override
  String get preventGuestRenaming => '禁止该访客自行修改昵称';

  @override
  String get mixtapeHost => 'Mixtape 房主';

  @override
  String get noActiveHostSession => '暂无活跃的房主派对';

  @override
  String get cloudHostingBadge => '云端托管';

  @override
  String get hostingBadge => '正在主持';

  @override
  String get roomCodeHeader => '房间代码';

  @override
  String get roomPinHeader => '房间 PIN';

  @override
  String get copyCode => '复制代码';

  @override
  String get copyPin => '复制 PIN';

  @override
  String get roomCodeCopied => '房间代码已复制到剪贴板';

  @override
  String get roomPinCopied => '房间 PIN 已复制到剪贴板';

  @override
  String get scanToJoinCloud => '在任何地方扫描或打开链接加入';

  @override
  String get scanToJoinLocal => '使用 Ember Audio 扫描即可加入';

  @override
  String get directJoinLink => '直接加入链接';

  @override
  String get webCompanion => '网页端伴侣';

  @override
  String get copyLink => '复制链接';

  @override
  String get joinLinkCopied => '加入链接已复制';

  @override
  String get sessionPermissions => '派对权限';

  @override
  String get guestPlaybackControls => '访客播放控制';

  @override
  String get allowGuestsToControlPlayback => '允许访客暂停、播放与切歌';

  @override
  String get queueReordering => '播放队列重排';

  @override
  String get allowGuestsToReorderQueue => '允许访客调整待播顺序';

  @override
  String get guestTrackSubmissions => '访客点歌提交';

  @override
  String get allowGuestsToSubmitTracks => '允许访客搜索曲库并点歌';

  @override
  String get nameLocked => '昵称已锁定';

  @override
  String get unlockGuestName => '解锁访客昵称';

  @override
  String get lockGuestName => '锁定访客昵称';

  @override
  String get renameGuest => '重命名访客';

  @override
  String get removeParticipant => '移出参与者';

  @override
  String get endMixtapeSession => '结束 Mixtape 派对';

  @override
  String get invalidMixtapeQrCode => '无效的 Mixtape 二维码';

  @override
  String get cloudCodeTab => '云端代码';

  @override
  String get nearbyWifiTab => '附近 Wi-Fi';

  @override
  String get manualIpTab => '手动 IP';

  @override
  String get yourNicknameOptional => '您的昵称 (选填)';

  @override
  String get nicknameNatoHint => '默认使用北约字母 (如 Alfa)';

  @override
  String get scanQrCodeToJoin => '扫描二维码加入';

  @override
  String get cloudRoomCodeHeader => '云端房间代码';

  @override
  String get enterRoomCodePrompt => '输入房主提供的 6 位房间代码。';

  @override
  String get sixLetterRoomCode => '6 位房间代码';

  @override
  String get pleaseEnterValidRoomCode => '请输入有效的 6 位房间代码';

  @override
  String get joinCloudMixtape => '加入云端 Mixtape';

  @override
  String get scanningLocalWifiForMixtapes => '正在扫描局域网 Wi-Fi 中的 Mixtape...';

  @override
  String get foundSessionsHeader => '发现的派对';

  @override
  String get directWifiHeader => '局域网 Wi-Fi 直连';

  @override
  String get hostIpAddress => '房主 IP 地址';

  @override
  String get hostIpHint => '例如 192.168.1.45';

  @override
  String get fourDigitRoomPin => '4 位房间 PIN 码';

  @override
  String get roomPinHint => '例如 7842';

  @override
  String get pleaseEnterHostIpAndPin => '请输入房主 IP 地址与 PIN 码';

  @override
  String get connectToSession => '连接派对';

  @override
  String get mixtapeLive => 'Mixtape 现场';

  @override
  String get mixtapeActive => 'Mixtape 活跃中';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return '由 $nickname 添加';
  }

  @override
  String get replay10s => '快退 10 秒';

  @override
  String get forward10s => '快进 10 秒';

  @override
  String get noTracksInLibrary => '曲库中暂无歌曲';

  @override
  String get importSomeMusicFirst => '请先导入音乐';

  @override
  String noTracksMatchingQuery(String query) {
    return '没有找到匹配 \"$query\" 的歌曲';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return '未连接互联网，无法播放 \"$title\"。';
  }

  @override
  String get viewTracks => '查看曲目';

  @override
  String get inLibrary => '已在曲库';

  @override
  String get statusPlayed => '已播放';

  @override
  String versionWithBuild(String version, String build) {
    return '版本 $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return '版本 $version';
  }

  @override
  String get madeWithLove => '由人类用心 ❤️ 制作。';

  @override
  String get searchSongsArtistsAlbumsHint => '搜索歌曲、艺人、专辑...';

  @override
  String get join => '加入';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return '已连接到您位于 $host 的自托管中继。';
  }

  @override
  String get mixtapeCloudGuestsInfo => '受邀者可使用 6 位房间代码通过蜂窝网络或任意 Wi-Fi 加入。';

  @override
  String get mixtapeLocalWifiGuestsInfo => '受邀者必须连接到同一个本地 Wi-Fi 网络。';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return '中继：$host（自定义免费）';
  }

  @override
  String get mixtapeOfficialRelayStatus => '中继：api.emberaud.io（官方）';

  @override
  String get sleepTimer => '睡眠定时器';

  @override
  String get sleepTimerTurnOff => '关闭定时器';

  @override
  String get sleepTimerEndOfTrack => '当前曲目播放结束时';

  @override
  String get sleepTimerEndOfEpisode => '当前单集播放结束时';

  @override
  String get sleepTimerFadeOut => '音频淡出';

  @override
  String get sleepTimerFadeOutDesc => '在最后30秒内逐渐降低音量';

  @override
  String get sleepTimerCustom => '自定义时间';

  @override
  String get sleepTimerAdd5Min => '+5分钟';

  @override
  String get sleepTimerAdd15Min => '+15分钟';

  @override
  String get sleepTimerCancelled => '睡眠定时器已关闭';

  @override
  String sleepTimerSetFor(String time) {
    return '已设置睡眠定时器：$time';
  }

  @override
  String sleepTimerActive(String time) {
    return '睡眠定时器：$time';
  }

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分钟',
    );
    return '$_temp0';
  }

  @override
  String get equalizer => '均衡器';

  @override
  String get equalizerEnable => '启用均衡器';

  @override
  String get equalizerDescription => '调节10段频率响应与音调控制';

  @override
  String get equalizerPresets => '预设';

  @override
  String get equalizerPreset => '预设';

  @override
  String get equalizerReset => '重置';

  @override
  String get equalizerSavePreset => '保存预设';

  @override
  String get equalizerPresetName => '预设名称';

  @override
  String get equalizerDeletePreset => '删除预设';

  @override
  String get equalizerCustom => '自定义';

  @override
  String get equalizerToneControls => '音调控制';

  @override
  String get equalizerBassBoost => '低音增强';

  @override
  String get equalizerTrebleBoost => '高音';

  @override
  String get equalizerPresetFlat => '平直';

  @override
  String get equalizerPresetAcoustic => '原声';

  @override
  String get equalizerPresetBassBooster => '低音增强器';

  @override
  String get equalizerPresetBassReducer => '低音减弱';

  @override
  String get equalizerPresetClassical => '古典';

  @override
  String get equalizerPresetElectronic => '电子';

  @override
  String get equalizerPresetHipHop => '嘻哈';

  @override
  String get equalizerPresetPop => '流行';

  @override
  String get equalizerPresetRock => '摇滚';

  @override
  String get equalizerPresetVocalBoost => '人声增强';

  @override
  String equalizerPresetSaved(String name) {
    return '预设“$name”已保存';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return '预设“$name”已删除';
  }

  @override
  String get favorites => '收藏';

  @override
  String get favorite => '收藏';

  @override
  String get addToFavorites => '添加到收藏';

  @override
  String get removeFromFavorites => '从收藏中移除';

  @override
  String get addedToFavorites => '已添加到收藏';

  @override
  String get removedFromFavorites => '已从收藏中移除';

  @override
  String get favoritesDescription => '你喜爱的曲目';

  @override
  String get noFavoritesYet => '暂无收藏内容';

  @override
  String get noFavoritesYetDesc => '点击歌曲上的爱心图标即可将其添加到收藏';

  @override
  String get audioOutput => '音频输出';

  @override
  String get wirelessAudio => '无线音频';

  @override
  String get standardAudioOutput => '内置 / 有线输出';

  @override
  String get speaker => '扬声器';

  @override
  String get headphones => '耳机';

  @override
  String get bluetooth => '蓝牙';

  @override
  String get airPlay => '隔空播放 (AirPlay)';

  @override
  String get castAudio => '投播 / 无线音频';

  @override
  String connectedTo(String device) {
    return '已连接至 $device';
  }

  @override
  String get airPlayOrBluetooth => '隔空播放与蓝牙';

  @override
  String get switchAudioDevice => '切换音频设备';

  @override
  String get activeRoute => '使用中';

  @override
  String get offlineOnlyWhenNoWifi => '无 Wi-Fi / 飞行模式时仅播放已下载内容';

  @override
  String get offlineOnlyWhenNoWifiDesc => '在飞行模式或断开 Wi-Fi 时防止在线流式传输远程文件。';

  @override
  String get trackNotDownloadedForOfflinePlayback => '该曲目未下载，无法离线播放。';

  @override
  String get scrobbling => '记录播放历史 (Scrobble)';

  @override
  String get enableLastFm => '启用 Last.fm';

  @override
  String get enableListenBrainz => '启用 ListenBrainz';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Last.fm 账户';

  @override
  String get lastFmCredentialsNotice => '您的凭据仅与 Last.fm 共享，绝不会与任何其他人共享。';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'ListenBrainz 账户';

  @override
  String get listenBrainzCredentialsNotice =>
      '您的令牌仅与 ListenBrainz 共享，绝不会与任何其他人共享。';

  @override
  String get logInToScrobble => '登录以同步您的音乐播放记录';

  @override
  String get enterUserToken => '输入 ListenBrainz 个人资料中的用户令牌';

  @override
  String authenticatedAs(String username) {
    return '已连接为 $username';
  }

  @override
  String get notConnected => '未连接';

  @override
  String get connect => '连接';

  @override
  String get userToken => '用户令牌';

  @override
  String get scrobblePodcasts => '记录播客历史';

  @override
  String get scrobblePodcastsDesc => '提交播客单集的播放记录';

  @override
  String get scrobbleWifiOnly => '仅在 Wi-Fi 下记录';

  @override
  String get scrobbleWifiOnlyDesc => '蜂窝网络下将记录加入队列，连入 Wi-Fi 后提交';

  @override
  String get pendingScrobbles => '待提交记录';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 条待提交记录',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc => '重新连接后将自动同步离线记录';

  @override
  String get flushScrobblesNow => '立即同步';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已同步 $countString 条记录',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => '导出诊断报告';

  @override
  String get exportDiagnosticReportSubtitle => '生成并分享用于问题排查的匿名化报告';

  @override
  String get termsOfUseSubtitle => 'Apple 标准 EULA（App Store 分发；源代码采用 AGPL-3.0）';

  @override
  String get viewOnline => '在线查看';

  @override
  String get offload => '卸载';

  @override
  String trackOffloaded(String title) {
    return '已卸载“$title”';
  }

  @override
  String offloadedTracksCount(int count) {
    return '已卸载 $count 首曲目';
  }

  @override
  String offloadingTracksCount(int count) {
    return '正在卸载 $count 首曲目...';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    return '剩余 $count 首（剩余 $duration）';
  }

  @override
  String get libraryGroupAlbum => '专辑';

  @override
  String get offlineOnlyDuration => '保持开启时长';

  @override
  String get offlineOnlyDurationUntilTurnedOff => '直到手动关闭';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc => '将一直保持开启，直到您手动关闭此设置。';

  @override
  String get offlineOnlyDuration30Min => '30 分钟';

  @override
  String get offlineOnlyDuration1Hour => '1 小时';

  @override
  String get offlineOnlyDuration2Hours => '2 小时';

  @override
  String get offlineOnlyDuration4Hours => '4 小时';

  @override
  String get offlineOnlyDuration8Hours => '8 小时';

  @override
  String get offlineOnlyDuration12Hours => '12 小时';

  @override
  String get offlineOnlyDuration24Hours => '24 小时';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return '将在 $time 自动关闭。';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return '将在明天 $time 自动关闭。';
  }

  @override
  String get downloadAllTracks => '下载所有曲目';

  @override
  String get mixtapeQueueDialogTitle => 'Mixtape 播放队列';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首待播曲目',
    );
    return '当前队列中有 $_temp0。您想为此次 Mixtape 会话新建队列，还是继续使用当前队列？';
  }

  @override
  String get startNewQueue => '新建队列';

  @override
  String get useCurrentQueue => '使用当前队列';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return '请输入主机设备上显示的 4 位 PIN 码以加入 $sessionName。';
  }

  @override
  String get confirmExternalHostTitle => '连接到主机？';

  @override
  String confirmExternalHostMessage(String host) {
    return '此二维码指向 $host。请仅加入您信任的人托管的 Mixtape 会话。';
  }

  @override
  String get hideFromMixtapeSearch => '在 Mixtape 搜索中隐藏';

  @override
  String get unhideFromMixtapeSearch => '在 Mixtape 搜索中取消隐藏';

  @override
  String get hiddenFromMixtapeSearch => '已从 Mixtape 搜索中隐藏';

  @override
  String get unhiddenFromMixtapeSearch => '已在 Mixtape 搜索中显示';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      '请保持 Ember 打开或开始播放曲目，以便 Wi-Fi 上的访客保持连接并搜索曲库。';

  @override
  String get keepScreenOn => '保持屏幕常亮';

  @override
  String get keepScreenOnWhileHostingSubtitle => '在此 Mixtape 会话期间防止屏幕自动锁定';

  @override
  String get keepScreenOnDefaultSubtitle => '主持 Mixtape 时自动保持屏幕常亮';

  @override
  String get mixtapeSectionGuestSearch => '访客搜索与内容';

  @override
  String get mixtapeSectionHostingDefaults => '默认主持设置';

  @override
  String get mixtapeSectionDefaultPermissions => '默认会话权限';

  @override
  String get mixtapeSectionSessionLimits => '会话限制';

  @override
  String get mixtapeSectionNetworkRelay => '网络与中继';

  @override
  String get mixtapeHiddenItemsTitle => '已从 Mixtape 搜索隐藏';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '已隐藏 $count 项';
  }

  @override
  String get mixtapeHiddenItemsNone => '无';

  @override
  String get mixtapeHiddenItemsEmpty => '没有从 Mixtape 访客搜索中隐藏的曲目、专辑或艺人。';

  @override
  String get mixtapeUnhideAll => '全部取消隐藏';

  @override
  String get mixtapeUnhideAllConfirm => '要让所有已隐藏的曲目、专辑和艺人重新在访客 Mixtape 搜索中显示吗？';

  @override
  String get mixtapeHideExplicit => '隐藏儿童不宜曲目';

  @override
  String get mixtapeHideExplicitSubtitle =>
      '在访客 Mixtape 搜索与点歌请求中排除 Explicit 曲目';

  @override
  String get mixtapeDefaultHostNickname => '默认主持人昵称';

  @override
  String get mixtapeDefaultHostingMode => '默认主持模式';

  @override
  String get mixtapeQueueStartBehavior => '启动时的队列行为';

  @override
  String get mixtapeQueueBehaviorAsk => '每次询问';

  @override
  String get mixtapeQueueBehaviorStartNew => '始终开始新队列';

  @override
  String get mixtapeQueueBehaviorUseCurrent => '始终使用当前队列';

  @override
  String get guestTrackRemoval => '访客移除曲目';

  @override
  String get allowGuestsToRemoveTracks => '允许访客从队列中移除任意曲目';

  @override
  String get lockGuestNicknamesByDefault => '默认锁定访客昵称';

  @override
  String get lockGuestNicknamesByDefaultSubtitle => '除非主持人解锁，否则保持分配的访客昵称锁定';

  @override
  String get mixtapeMaxGuests => '最大访客数';

  @override
  String get mixtapeMaxQueueLength => '最大队列长度';

  @override
  String get mixtapeLocalServerPort => '本地 Wi-Fi 服务器端口';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535（默认 8080）';

  @override
  String get mixtapeInvalidPortRange => '请输入 1024 到 65535 之间的端口。';

  @override
  String get screenOrientation => '屏幕方向';

  @override
  String get orientationSystem => '自动';

  @override
  String get orientationSystemSubtitle => '跟随设备旋转。';

  @override
  String get orientationPortrait => '竖屏';

  @override
  String get orientationPortraitSubtitle => '将应用锁定为竖屏方向。';

  @override
  String get orientationLandscape => '横屏';

  @override
  String get orientationLandscapeSubtitle => '将应用锁定为横屏方向。';

  @override
  String get showcaseAppearanceOrientationDesc => '选择应用是自动旋转，还是锁定在竖屏或横屏模式。';

  @override
  String get sourceCodeAndLicenseTitle => '源代码与许可证 (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'GNU AGPL-3.0 自由软件 · 在 GitHub 查看源码';

  @override
  String get showcaseSourceCodeDesc =>
      '查看 Ember Audio 的公开源代码仓库及 GNU AGPL-3.0 许可证。';

  @override
  String get aboutLicenseTitle => '许可证与源代码';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC。\nEmber Audio 是基于 GNU Affero General Public License v3.0 或更高版本 (AGPL-3.0-or-later) 发布的自由软件，并包含针对应用商店分发和平台 SDK 的第 7 条附加许可。您可以按照 AGPL-3.0 条款分发或修改本软件。本程序不提供任何形式的担保。';

  @override
  String get aboutMediaEngineCreditsBody =>
      '音频播放通过 media_kit_libs_audio 动态链接 FFmpeg (GNU LGPL-3.0+) 与 libmpv (GNU LGPL-2.1+)。请点击下方“开源许可证”查看完整的 AGPL-3.0、LGPL-3.0、LGPL-2.1 及第三方声明。';

  @override
  String get sourceCodeGithub => '源代码 (GitHub)';

  @override
  String get licenseAgplLabel => '许可证 (AGPL-3.0)';

  @override
  String get downloadStorageLimit => '下载存储空间上限';

  @override
  String get downloadStorageLimitDesc => '已下载音频的最大存储空间。设备始终至少保留 500 MB 可用空间。';

  @override
  String get downloadStorageLimitUnlimited => '无限制';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb GB';
  }

  @override
  String downloadStorageUsage(String used) {
    return '已使用 $used';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return '已使用 $used / $limit';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      '限制已下载曲目和播客可占用的本地存储空间。设备始终至少保留 500 MB 可用空间。';

  @override
  String get collapsePlayer => '收起播放器';

  @override
  String get buffering => '正在缓冲';

  @override
  String get playbackPosition => '播放进度';

  @override
  String get clear => '清除';

  @override
  String get done => '完成';

  @override
  String get edit => '编辑';

  @override
  String get zoomIn => '放大';

  @override
  String get zoomOut => '缩小';

  @override
  String get switchToVisualizer => '切换到可视化效果';

  @override
  String get switchToArtwork => '切换到专辑封面';

  @override
  String get shuffleOn => '随机播放：开';

  @override
  String get shuffleOff => '随机播放：关';

  @override
  String get repeatOff => '循环播放：关';

  @override
  String get repeatAll => '循环播放：全部';

  @override
  String get repeatOne => '循环播放：单曲';

  @override
  String get playbackStatusPlaying => '正在播放';

  @override
  String get playbackStatusPaused => '已暂停';

  @override
  String get serverName => '服务器名称';

  @override
  String fieldRequired(String field) {
    return '必须填写$field';
  }

  @override
  String get invalidPortRange => '请输入有效端口 (1–65535)';

  @override
  String get invalidServerUrlScheme => 'URL 必须以 http:// 或 https:// 开头';

  @override
  String get showPassword => '显示密码';

  @override
  String get hidePassword => '隐藏密码';

  @override
  String get showFrontCover => '显示正面封面';

  @override
  String get showBackCover => '显示背面封面';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return '正在处理第 $current/$total 个文件 ($percent%)';
  }

  @override
  String get importProcessingLibraryFiles => '正在处理媒体库文件...';

  @override
  String get getStarted => '开始使用';

  @override
  String get proPlansLoadFailed => '无法从商店加载订阅方案，请重试。';

  @override
  String proRateWeekly(String price) {
    return '周 $price';
  }

  @override
  String proRateMonthly(String price) {
    return '月 $price';
  }

  @override
  String proRateAnnual(String price) {
    return '年 $price';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return '确认购买后，费用将从您的 App Store 账户扣除。除非您在当前订阅期结束前至少 24 小时在 App Store 账户设置中取消，否则订阅将按每$rate自动续订。您可以随时在 Apple ID 账户设置中管理或取消订阅。点击继续即表示您同意此自动续订、我们的使用条款 (EULA) 和隐私政策。';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return '确认购买后，费用将从您的 Google Play 账户扣除。除非您在当前订阅期结束前在 Google Play 订阅中取消，否则订阅将按每$rate自动续订。Ember Audio 源代码采用 GNU AGPL-3.0 许可证；您的订阅可解锁托管云端 Mixtape 中继服务。';
  }

  @override
  String get loading => '正在加载';

  @override
  String get rssPreferSkipRewindControls => '优先使用快进/快退 10 秒控制';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      '在锁屏和媒体中心显示快进和快退 10 秒按钮，而不是上一曲和下一曲按钮';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      '播放播客单集时，在锁屏和媒体中心显示快退和快进 10 秒控制按钮，替代上一曲和下一曲。';
}

/// The translations for Chinese, as used in Hong Kong (`zh_HK`).
class AppLocalizationsZhHk extends AppLocalizationsZh {
  AppLocalizationsZhHk() : super('zh_HK');

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => '媒體庫';

  @override
  String get tabMusic => '音樂';

  @override
  String get tabRssFeeds => 'RSS 訂閱';

  @override
  String get navSearch => '搜尋';

  @override
  String get navPlaylists => '播放清單';

  @override
  String get navRemote => '遠端';

  @override
  String get navSettings => '設定';

  @override
  String get nowPlaying => '正在播放';

  @override
  String get play => '播放';

  @override
  String get pause => '暫停';

  @override
  String get skipNext => '下一首';

  @override
  String get skipPrevious => '上一首';

  @override
  String get shuffle => '隨機播放';

  @override
  String get repeat => '重複播放';

  @override
  String get queue => '播放隊列';

  @override
  String get emptyLibrary => '暫無曲目。請匯入媒體或從遠端伺服器下載。';

  @override
  String get importMedia => '匯入媒體';

  @override
  String get scanLibrary => '掃描媒體庫';

  @override
  String get unknownArtist => '未知演出者';

  @override
  String get unknownAlbum => '未知專輯';

  @override
  String get unknownTitle => '未知曲目';

  @override
  String get artists => '演出者';

  @override
  String get albums => '專輯';

  @override
  String get appearsOn => '參與作品';

  @override
  String get songs => '歌曲';

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 位演出者',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張專輯',
    );
    return '$_temp0';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首歌曲',
    );
    return '$_temp0';
  }

  @override
  String get createPlaylist => '建立播放清單';

  @override
  String get generateMoodPlaylist => '產生根據心情的播放清單';

  @override
  String get importRemotePlaylist => '從伺服器匯入';

  @override
  String get selectServer => '選取伺服器';

  @override
  String get noRemotePlaylistsFound => '在此伺服器上找不到播放清單。';

  @override
  String get noRemoteServersConfigured => '尚未設定遠端伺服器。';

  @override
  String get configureServerInRemote => '請在「遠端」標籤頁中新增伺服器以匯入播放清單。';

  @override
  String get importPlaylist => '匯入播放清單';

  @override
  String get importingPlaylist => '正在匯入播放清單...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首曲目',
    );
    return '已匯入播放清單「$name」（$_temp0）';
  }

  @override
  String get selectMood => '選擇心情';

  @override
  String get regeneratePlaylist => '重新產生播放清單';

  @override
  String get renamePlaylist => '重新命名播放清單';

  @override
  String get deletePlaylist => '刪除播放清單';

  @override
  String get playlistName => '播放清單名稱';

  @override
  String get addToPlaylist => '新增至播放清單';

  @override
  String get removeFromPlaylist => '從播放清單移除';

  @override
  String get emptyPlaylist => '此播放清單為空。';

  @override
  String get remoteServers => '遠端伺服器';

  @override
  String get addServer => '新增伺服器';

  @override
  String get serverType => '伺服器類型';

  @override
  String get token => '權標 (Token)';

  @override
  String get editServer => '編輯伺服器';

  @override
  String get host => '主機';

  @override
  String get port => '連接埠';

  @override
  String get username => '使用者名稱';

  @override
  String get password => '密碼';

  @override
  String get remoteRoot => '遠端根目錄';

  @override
  String get testConnection => '測試連線';

  @override
  String get connectionSuccess => '連線成功';

  @override
  String get connectionFailed => '連線失敗';

  @override
  String get browse => '瀏覽';

  @override
  String get download => '下載';

  @override
  String get downloads => '下載項目';

  @override
  String get cancel => '取消';

  @override
  String get save => '儲存';

  @override
  String get delete => '刪除';

  @override
  String get retry => '重試';

  @override
  String get visualizer => '音樂視覺化';

  @override
  String get visualizerBars => '柱狀圖';

  @override
  String get visualizerWaveform => '波形圖';

  @override
  String get visualizerCircular => '環形';

  @override
  String get visualizerAlbumArtBars => '專輯封面柱狀圖';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get themeSystem => '系統預設';

  @override
  String get language => '語言';

  @override
  String get appearance => '外觀';

  @override
  String get colorScheme => '配色方案';

  @override
  String get playback => '播放設定';

  @override
  String get playbackSpeed => '播放速度';

  @override
  String get streamingQuality => '串流品質';

  @override
  String get downloadQuality => '下載品質';

  @override
  String get audioQualityLow => '低 (96 kbps)';

  @override
  String get audioQualityMedium => '中 (160 kbps)';

  @override
  String get audioQualityHigh => '高 (320 kbps)';

  @override
  String get audioQualityLossless => '無損';

  @override
  String get errorGeneric => '發生錯誤';

  @override
  String get confirmDelete => '確定要刪除此項目嗎？';

  @override
  String get noServers => '未設定伺服器。';

  @override
  String get downloadQueued => '已加入下載隊列';

  @override
  String get downloadComplete => '下載完成';

  @override
  String get downloadFailed => '下載失敗';

  @override
  String get search => '搜尋';

  @override
  String get tracks => '曲目';

  @override
  String get settings => '設定';

  @override
  String get resumePlayback => '恢復播放';

  @override
  String get crossfade => '淡入淡出';

  @override
  String get normalizeVolume => '音量標準化';

  @override
  String get normalizeVolumeSubtitle => '為所有曲目設定相同的音量級別';

  @override
  String get volumeLevel => '音量級別';

  @override
  String get volumeLevelQuiet => '柔和 (-19 LUFS)';

  @override
  String get volumeLevelQuietDesc => '最大動態範圍；適合安靜環境';

  @override
  String get volumeLevelNormal => '標準 (-14 LUFS)';

  @override
  String get volumeLevelNormalDesc => '標準；動態範圍與音量均衡';

  @override
  String get volumeLevelLoud => '大聲 (-11 LUFS)';

  @override
  String get volumeLevelLoudDesc => '較高音量配備峰值限制器；適合吵雜環境';

  @override
  String get autoRegenerateMoodPlaylists => '自動重新產生心情播放清單';

  @override
  String get downloadOverWifiOnly => '僅限 Wi-Fi 下載';

  @override
  String get downloadOverWifiOnlyDesc => '僅在連線至 Wi-Fi 時執行背景下載與更新檢查';

  @override
  String get downloadNotifications => '下載通知';

  @override
  String get downloadNotificationsDesc => '在應用程式外顯示下載進度';

  @override
  String get downloadNotificationStyle => '下載進度顯示方式';

  @override
  String get downloadNotificationStyleDesc => '選擇在應用程式外顯示下載進度的方式';

  @override
  String get downloadNotificationStyleNotifications => '通知';

  @override
  String get downloadNotificationStyleLiveActivities => '即時動態';

  @override
  String get maxConcurrentDownloads => '最大同時下載限制';

  @override
  String get hideIncompatibleFiles => '隱藏不相容的檔案';

  @override
  String get hideIncompatibleFilesSubtitle => '在遠端瀏覽器中過濾應用程式無法播放的檔案';

  @override
  String get incompatibleFile => '不相容的檔案';

  @override
  String get libraryAndPerformance => '媒體庫與效能';

  @override
  String get regenerateArtworkThumbnails => '重新產生封面縮圖';

  @override
  String get regenerateThumbnailsSubtitle =>
      '為所有曲目產生最佳化的小 (128x128)、中 (512x512) 及大 (2048x2048) 縮圖';

  @override
  String get regeneratingThumbnails => '正在背景重新產生封面縮圖...';

  @override
  String regeneratedThumbnailsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已為 $count 首曲目重新產生縮圖',
    );
    return '$_temp0';
  }

  @override
  String downloadingTab(int count) {
    return '下載中 ($count)';
  }

  @override
  String queuedTab(int count) {
    return '輪候中 ($count)';
  }

  @override
  String completedTab(int count) {
    return '已完成 ($count)';
  }

  @override
  String get clearDownloadCache => '清除下載快取';

  @override
  String get clearDownloadCacheSubtitle => '從資料庫刪除所有已完成的下載紀錄';

  @override
  String get downloadCacheCleared => '已清除下載快取';

  @override
  String queuedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 首曲目加入隊列',
    );
    return '$_temp0';
  }

  @override
  String get deleteTracks => '刪除曲目';

  @override
  String confirmDeleteTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '確定要從磁碟永久刪除這 $count 首曲目嗎？',
    );
    return '$_temp0';
  }

  @override
  String get editTags => '編輯標籤';

  @override
  String get musicBrainzInfo => 'MusicBrainz 資訊';

  @override
  String get toggleFilter => '切换过滤器';

  @override
  String get searchSongHint => '搜尋歌曲...';

  @override
  String get genres => '流派';

  @override
  String get noTracksMatchFilter => '沒有符合篩選條件的曲目';

  @override
  String discNumber(int number) {
    return '光碟 $number';
  }

  @override
  String get options => '选项';

  @override
  String get trackInfo => '曲目資訊';

  @override
  String get musicBrainzEnterArtistAlbum => '請輸入演出者及專輯名稱，以便從 MusicBrainz 自動填寫。';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return '在 MusicBrainz 找不到「$artist - $album」的發行資訊。';
  }

  @override
  String get selectRelease => '選擇發行版本';

  @override
  String tracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首曲目',
    );
    return '$_temp0';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return '在 MusicBrainz 找不到「$artist - $album」的曲目資訊。';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已從 MusicBrainz 自動填寫元數據（相符 $count 首曲目）',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzConnectionError => '無法連線至 MusicBrainz，請檢查網絡連線。';

  @override
  String musicBrainzFetchFailed(String error) {
    return '擷取 MusicBrainz 資料失敗：$error';
  }

  @override
  String get editTrackTags => '編輯曲目標籤';

  @override
  String editTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '編輯標籤（$count 首曲目）',
    );
    return '$_temp0';
  }

  @override
  String get autoFill => '自動填寫';

  @override
  String get title => '標題';

  @override
  String get titleCannotBeEditedMulti => '無法同時編輯多首曲目的標題';

  @override
  String get artist => '演出者';

  @override
  String get album => '專輯';

  @override
  String get trackNumberLabel => '音軌號碼';

  @override
  String get notApplicableMultiSelect => '多選時不適用';

  @override
  String get discNumberLabel => '光碟編號';

  @override
  String get genre => '流派';

  @override
  String get explicitContent => '含有成人內容 (Explicit)';

  @override
  String updatedTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已更新 $count 首曲目的標籤',
    );
    return '$_temp0';
  }

  @override
  String get addToQueue => '新增至隊列';

  @override
  String get failedToRecognizeFileFormat => '無法識別檔案格式';

  @override
  String addedToQueue(String title) {
    return '已將「$title」新增至隊列';
  }

  @override
  String get hide => '隱藏';

  @override
  String trackHidden(String title) {
    return '已隱藏「$title」';
  }

  @override
  String get reorder => '重新排序';

  @override
  String get goToAlbum => '前往專輯';

  @override
  String get goToArtist => '前往演出者';

  @override
  String get saveToLibrary => '儲存至媒體庫';

  @override
  String get close => '關閉';

  @override
  String countryLabel(String country) {
    return '國家/地區：$country';
  }

  @override
  String get noMusicBrainzData => '找不到 MusicBrainz 資料。';

  @override
  String get artistInfo => '演出者資訊';

  @override
  String get albumInfo => '專輯資訊';

  @override
  String lengthLabel(String length) {
    return '時長：$length';
  }

  @override
  String releasedLabel(String date) {
    return '發行日期：$date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 個檔案加入下載隊列',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => '中斷連線';

  @override
  String get confirmDisconnectServer => '確定要與此遠端伺服器中斷連線嗎？';

  @override
  String get filePickerTimeout => '選擇檔案逾時或無法存取檔案。請確保檔案已儲存於裝置的本機路徑。';

  @override
  String get filePickerInaccessible => '無法存取所選檔案。請確保檔案已儲存於裝置的本機路徑。';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在匯入 $count 個檔案（已跳過 $skipped 個無法存取的檔案）',
    );
    return '$_temp0';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在匯入 $count 個檔案...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return '檔案選擇器錯誤：$error';
  }

  @override
  String get importingMusic => '正在匯入音樂';

  @override
  String selectedCount(int count) {
    return '已選擇 $count 項';
  }

  @override
  String get deselectAll => '取消全選';

  @override
  String get selectAll => '全選';

  @override
  String get trash => '垃圾桶';

  @override
  String get queueIsEmpty => '播放隊列為空';

  @override
  String get playNext => '下一首播放';

  @override
  String playingNextTrack(String title) {
    return '下一首播放：$title';
  }

  @override
  String get uploadImage => '上載圖片';

  @override
  String get removeImage => '移除圖片';

  @override
  String get playlistImageUploaded => '成功上載播放清單圖片';

  @override
  String failedToUploadImage(String error) {
    return '上載圖片失敗：$error';
  }

  @override
  String get playlistImageRemoved => '已移除播放清單圖片';

  @override
  String failedToRemoveImage(String error) {
    return '移除圖片失敗：$error';
  }

  @override
  String get coverImage => '封面圖片';

  @override
  String get remove => '移除';

  @override
  String get containerBgImage => '容器背景圖片';

  @override
  String get reorderPlaylist => '調整播放清單順序';

  @override
  String get noTracksInPlaylist => '播放清單內沒有曲目';

  @override
  String addedTracksToPlaylist(int count, String name) {
    return '已將 $count 首曲目新增至「$name」';
  }

  @override
  String get noActiveDownloads => '沒有進行中的下載';

  @override
  String get noQueuedDownloads => '沒有輪候中的下載';

  @override
  String get waitingInQueue => '正在隊列中輪候...';

  @override
  String get noCompletedDownloads => '沒有已完成的下載';

  @override
  String get completedTapToPlay => '已完成 · 輕觸播放';

  @override
  String playingFile(String fileName) {
    return '正在播放 $fileName';
  }

  @override
  String get songFileNotFound => '媒體庫中找不到歌曲檔案';

  @override
  String get importingMedia => '正在匯入媒體...';

  @override
  String get importFiles => '匯入檔案';

  @override
  String queuedTracks(int count) {
    return '已將 $count 首曲目加入隊列';
  }

  @override
  String trashedTracks(int count) {
    return '已將 $count 首曲目移至垃圾桶';
  }

  @override
  String deletedTracksFromDisk(int count) {
    return '已從磁碟刪除 $count 首曲目';
  }

  @override
  String get searchArtistHint => '搜尋演出者...';

  @override
  String get noArtistsMatchFilter => '沒有符合篩選條件的演出者';

  @override
  String get noAlbumsMatchFilter => '沒有符合篩選條件的專輯';

  @override
  String get editArtistInfo => '編輯演出者資訊';

  @override
  String get biography => '個人簡介';

  @override
  String get profilePicture => '個人相片';

  @override
  String get change => '變更';

  @override
  String get setCover => '设置封面';

  @override
  String get setBackground => '设置背景';

  @override
  String get suggestedBandcampSquare => '建議的 Bandcamp 相片（正方形優先）';

  @override
  String get suggestedBandcampRect => '建議的 Bandcamp 相片（長方形優先）';

  @override
  String get suggestedPhotos => '推薦相片';

  @override
  String artistImageUploaded(String artist) {
    return '已成功為 $artist 上載圖片';
  }

  @override
  String artistImageRemoved(String artist) {
    return '已移除 $artist 的圖片';
  }

  @override
  String get queueArtist => '將演出者的所有曲目新增至隊列';

  @override
  String get uploadArtistImage => '上載演出者圖片';

  @override
  String get removeArtistImage => '移除演出者圖片';

  @override
  String get changeLinkedWebsite => '變更連結網站';

  @override
  String get linkArtistWebsite => '連結演出者網站';

  @override
  String get refreshArtistInfo => '重新整理演出者資訊';

  @override
  String get select => '選擇';

  @override
  String get trashTracks => '將曲目移至垃圾桶';

  @override
  String linkArtistTitle(String artist) {
    return '連結 $artist';
  }

  @override
  String get linkArtistPrompt =>
      '請輸入 MusicBrainz URL/MBID 或 Bandcamp URL 以連結此演出者：';

  @override
  String get urlOrMbidLabel => 'URL 或 MBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... 或 MBID 或 Bandcamp URL';

  @override
  String get linkingArtistInfo => '正在連結並擷取演出者資訊...';

  @override
  String errorLinkingArtist(String error) {
    return '連結演出者時出錯：$error';
  }

  @override
  String get successfullyLinkedArtist => '成功連結演出者';

  @override
  String get link => '連結';

  @override
  String get refreshingArtistInfo => '正在重新整理演出者資訊...';

  @override
  String errorRefreshingArtist(String error) {
    return '重新整理演出者資訊時出錯：$error';
  }

  @override
  String get successfullyRefreshedArtist => '成功重新整理演出者資訊';

  @override
  String get importCompleted => '順利完成匯入';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首曲目',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · 下載中';
  }

  @override
  String get newestAdded => '最新新增';

  @override
  String get oldestAdded => '最舊新增';

  @override
  String get sortPlaylist => '排序播放清單';

  @override
  String votes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 票',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzReturnedMultipleGenres =>
      'MusicBrainz 傳回了多個流派。請為曲目標籤選擇主要流派：';

  @override
  String get apply => '套用';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張封面圖',
    );
    return '$_temp0';
  }

  @override
  String get allTags => '所有標籤';

  @override
  String get addTag => '新增標籤';

  @override
  String get tagName => '標籤名稱';

  @override
  String get tagHint => '例如：COMMENT';

  @override
  String get value => '值';

  @override
  String get savedLocally => '已儲存至裝置';

  @override
  String get remoteLocation => '儲存於遠端伺服器';

  @override
  String get addToLibrary => '加入至資料庫';

  @override
  String get addedToLibrary => '已加入至資料庫';

  @override
  String get queued => '排隊中';

  @override
  String get noDownloads => '暫無下載';

  @override
  String get currentDirectory => '當前目錄';

  @override
  String get crashReporting => '崩溃报告';

  @override
  String get crashReportingSubtitle => '发送匿名崩溃报告以帮助修复应用问题。不会记录用户身份。';

  @override
  String get crashReportingDialogMessage =>
      '出现问题时通过分享匿名崩溃报告帮助我们改进 Ember Audio。不会记录个人数据。';

  @override
  String get decline => '拒绝';

  @override
  String get accept => '接受';

  @override
  String get cropPositionProfilePicture => '调整头像位置';

  @override
  String get cropPositionImage => '调整图片位置';

  @override
  String get cropPositionContainerBackground => '调整背景位置';

  @override
  String get customTag => '自定义标签';

  @override
  String get removeTag => '移除标签';

  @override
  String get playlistDescription => '描述';

  @override
  String get statusRunning => '运行中';

  @override
  String get statusQueued => '已排队';

  @override
  String get statusFailed => '失败';

  @override
  String get statusCompleted => '已完成';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => '色彩模式';

  @override
  String get layoutMode => '布局模式';

  @override
  String get layoutList => '列表布局';

  @override
  String get layoutTile => '平铺布局';

  @override
  String get density => '显示密度';

  @override
  String get densitySpacious => '宽松';

  @override
  String get densitySpaciousSubtitle => '元素间距较大。适合大屏幕。';

  @override
  String get densityNormal => '标准';

  @override
  String get densityNormalSubtitle => '标准间距，清晰易读。适合中等屏幕。';

  @override
  String get densityCompact => '紧凑';

  @override
  String get densityCompactSubtitle => '元素间距极小，列表中不显示封面。适合小屏幕。';

  @override
  String get privacyAndDiagnostics => '隐私与诊断';

  @override
  String get welcomeBack => '欢迎回来。';

  @override
  String get splashWarmingUp => '正在加载，请稍候...';

  @override
  String get highQualityAudio => '高质量音频';

  @override
  String get errorUnexpected => '意外错误';

  @override
  String get errorDatabase => '数据库错误';

  @override
  String get errorFile => '文件错误';

  @override
  String get errorNetwork => '网络错误';

  @override
  String get errorRemote => '遠端錯誤';

  @override
  String get errorPlayback => '播放错误';

  @override
  String get errorValidation => '验证错误';

  @override
  String get errorNotFound => '未找到';

  @override
  String get sort => '排序';

  @override
  String get privacyPolicyTitle => '隱私權政策與資料權利';

  @override
  String get privacyPolicySubtitle => '檢視 GDPR、CCPA 說明及離線資料權利';

  @override
  String get privacyPolicyOfflineTitle => '您的隱私與離線優先設計';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audio 是一款離線優先的音樂播放器。您的媒體庫、播放次數、播放清單和設定均儲存在本機裝置的加密 SQLite 資料庫中。';

  @override
  String get privacyPolicyGdprTitle => 'GDPR 與 CCPA 合規性';

  @override
  String get privacyPolicyGdprBody =>
      '• 資料所有權：我們不會出售、出租或變現任何使用者資料。\n• 遙測與崩潰日誌：透過 Firebase Crashlytics 傳送崩潰報告完全遵循自願原則。您可隨時在「設定 > 隱私權與診斷」中變更此選項。\n• 刪除權：清除本機應用程式資料會立即從您的裝置中刪除儲存的媒體檔案和快取資料，而在設定中使用「清除下載快取」會從資料庫刪除已下載的檔案紀錄。';

  @override
  String get privacyPolicySafeHarborTitle => '著作權安全港與遠端同步條款';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audio 是一款用戶端媒體播放器工具。遠端連線功能（SFTP、Subsonic、Plex）專為串流和管理您的個人家庭伺服器（NAS）及合法取得的媒體庫而設計。Ember Audio 不託管、索引或分發受著作權保護的內容。';

  @override
  String get privacyPolicyThirdPartyTitle => '第三方服務與中繼資料';

  @override
  String get privacyPolicyThirdPartyBody =>
      '演出者和專輯中繼資料查詢透過授權的公開 REST API（MusicBrainz 和 Cover Art Archive）處理。MetaBrainz Foundation 商標和開放中繼資料均在 CC0 / Creative Commons 授權條款下予以署名。';

  @override
  String get aboutAndLegalTitle => '關於 Ember 與商標';

  @override
  String get aboutAndLegalSubtitle => '資料來源署名、商標聲明及開源授權條款';

  @override
  String get aboutMetadataCreditsTitle => '音樂中繼資料與資料來源';

  @override
  String get aboutMetadataCreditsBody =>
      '演出者、專輯和曲目中繼資料由 MusicBrainz / MetaBrainz Foundation 根據 Creative Commons CC0 授權條款提供。';

  @override
  String get aboutTrademarkNoticesTitle => '商標聲明';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlay 是 Apple Inc. 在美國和其他國家/地區註冊的商標。\n• Android Auto 是 Google LLC 的商標。\n• MusicBrainz 和 MetaBrainz 是 MetaBrainz Foundation Inc. 的註冊商標。\n• FFmpeg 是 FFmpeg 專案創始人 Fabrice Bellard 的商標。';

  @override
  String get openSourceLicenses => '開源授權條款';

  @override
  String get remoteServerNotice =>
      '注意：遠端連線（SFTP、Subsonic、Plex）僅適用於從您的個人家庭伺服器（NAS）及授權媒體庫串流播放。';

  @override
  String get importTracksPromptTitle => '將曲目匯入資料庫？';

  @override
  String get importTracksPromptBody => '是否將在此遠端伺服器上找到的所有曲目匯入到您的資料庫中？';

  @override
  String get importTracksButton => '匯入曲目';

  @override
  String get importTracksNotNow => '暫不';

  @override
  String get importFoundTracks => '匯入找到的曲目';

  @override
  String tracksImportedSuccess(int count) {
    return '已成功匯入 $count 首曲目';
  }

  @override
  String get remoteImports => '匯入';

  @override
  String get noImports => '暫無匯入紀錄';

  @override
  String get clearImportHistory => '清除已完成的匯入';

  @override
  String importProgress(int processed, int total) {
    return '已匯入 $processed / $total 首曲目';
  }

  @override
  String get importingServer => '正在建立伺服器索引...';

  @override
  String importErrors(int count) {
    return '$count 個錯誤';
  }

  @override
  String get viewImportProgress => '檢視進度';

  @override
  String importStarted(String serverName) {
    return '已開始匯入 $serverName';
  }

  @override
  String get resumeImport => '復原匯入';

  @override
  String get importCancelled => '匯入已取消';

  @override
  String get skippingExistingTracks => '正在跳過已匯入的曲目...';

  @override
  String get unsubscribePodcast => '取消訂閱播客';

  @override
  String confirmUnsubscribePodcast(String title) {
    return '確定要取消訂閱「$title」嗎？';
  }

  @override
  String get unsubscribe => '取消訂閱';

  @override
  String get deleteDownload => '刪除下載';

  @override
  String get markAsPlayed => '標記為已播放';

  @override
  String get unhide => '取消隱藏';

  @override
  String get unsubscribeRssFeed => '取消訂閱RSS來源';

  @override
  String get sortEpisodes => '排序劇集';

  @override
  String get sortNewestFirst => '最新優先';

  @override
  String get sortOldestFirst => '最早優先';

  @override
  String get noEpisodesInFeed => '在此RSS來源中未找到任何劇集。';

  @override
  String get addRssPodcastFeed => '新增RSS播客來源';

  @override
  String get enterRssFeedUrlDescription => '輸入RSS來源URL以訂閱播客頻道：';

  @override
  String get feedUrl => '來源URL';

  @override
  String get orPickPopularFeed => '或選取熱門來源：';

  @override
  String get subscribe => '訂閱';

  @override
  String get playLatestEpisode => '播放最新單集';

  @override
  String get addRssFeed => '新增RSS來源';

  @override
  String get noRssFeedsSubscribed => '未訂閱任何RSS來源';

  @override
  String get subscribeRssFeedsDescription => '訂閱播客RSS來源以直接在Ember Audio中串流播放劇集。';

  @override
  String get subscribedPodcasts => '已訂閱播客';

  @override
  String subscribedPodcastsCount(int count) {
    return '已訂閱播客 ($count)';
  }

  @override
  String get refreshAllFeeds => '重新整理所有來源';

  @override
  String get podcast => '播客';

  @override
  String episodeCount(int count) {
    return '$count 集';
  }

  @override
  String get episodes => '劇集';

  @override
  String get rssCheckNewEpisodes => '在背景檢查新劇集';

  @override
  String get rssCheckNewEpisodesDesc => '在背景定期檢查已訂閱來源的新劇集';

  @override
  String get rssCheckFrequency => '檢查頻率';

  @override
  String get rssCheckFrequencyDesc => '在背景檢查新單集的頻率';

  @override
  String get rssInterval15Min => '15分鐘';

  @override
  String get rssInterval30Min => '30分鐘';

  @override
  String get rssInterval1Hour => '1小時';

  @override
  String get rssInterval4Hours => '4小時';

  @override
  String get rssInterval6Hours => '6小時';

  @override
  String get rssInterval12Hours => '12小時';

  @override
  String get rssIntervalOncePerDay => '每天一次';

  @override
  String get rssShowNotification => '顯示新劇集通知';

  @override
  String get rssShowNotificationDesc => '在已訂閱來源發布新劇集時發送通知';

  @override
  String get rssAutoDownload => '自動下載新劇集';

  @override
  String get rssAutoDownloadDesc => '在已訂閱來源發現新劇集時下載音訊檔案';

  @override
  String get deleteCompletedPodcastDownloads => '刪除已播放完畢的播客劇集';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      '播放完畢後從裝置中刪除本機音訊檔案；劇集仍保留在來源中以供串流播放。';

  @override
  String get lyrics => '歌詞';

  @override
  String get lyricsSynced => '同步';

  @override
  String get lyricsUnsynced => '未同步';

  @override
  String get noLyricsFound => '未找到歌詞';

  @override
  String get selectLrcFile => '選取 .lrc 檔案';

  @override
  String get backToPlayer => '返回播放器';

  @override
  String get setLyricsManually => '手動設定歌詞';

  @override
  String get setLyricsFile => '設定歌詞檔案（同步/未同步 *.lrc）';

  @override
  String get lyricsFileLoadedSuccess => '歌詞檔案載入成功';

  @override
  String failedToLoadLyrics(String error) {
    return '載入歌詞失敗：$error';
  }

  @override
  String get assignLyricsToTrack => '為曲目分配歌詞';

  @override
  String get searchTracksHint => '搜尋曲目...';

  @override
  String lyricsAssignedToTrack(String title) {
    return '歌詞已分配至「$title」';
  }

  @override
  String failedToAssignLyrics(String error) {
    return '分配歌詞失敗：$error';
  }

  @override
  String failedToLoadTracks(String error) {
    return '載入曲目失敗：$error';
  }

  @override
  String get unexpectedErrorOccurred => '發生非預期錯誤';

  @override
  String get lyricsSavedSuccess => '歌詞儲存成功';

  @override
  String failedToSaveLyrics(String error) {
    return '儲存歌詞失敗：$error';
  }

  @override
  String editLyricsTitle(String title) {
    return '編輯歌詞 - $title';
  }

  @override
  String get addLyricLine => '新增歌詞行';

  @override
  String get saveLyrics => '儲存歌詞';

  @override
  String get setCurrentScrubberTime => '設定目前播放進度時間';

  @override
  String get lyricLineTextHint => '歌詞行文字...';

  @override
  String get deleteLine => '刪除行';

  @override
  String get notAvailableOffline => '離線無法使用';

  @override
  String trackCount(int count) {
    return '$count 首曲目';
  }

  @override
  String get selectTrackToAssignLyrics => '選取要分配此歌詞的曲目';

  @override
  String get justNow => '剛剛';

  @override
  String minutesAgo(int count) {
    return '$count分鐘前';
  }

  @override
  String hoursAgo(int count) {
    return '$count小時前';
  }

  @override
  String get yesterday => '昨天';

  @override
  String get offloadUnusedDownloads => '卸載未使用的下載內容';

  @override
  String get offloadUnusedDownloadsSubtitle => '若長時間未收聽，自動卸載已下載的曲目和播客';

  @override
  String get libraryGrouping => '音樂庫分組';

  @override
  String get libraryGroupingSubtitle => '在音樂庫中按曲目演出者或專輯演出者對演出者進行分組';

  @override
  String get libraryGroupArtist => '演出者';

  @override
  String get libraryGroupAlbumArtist => '專輯演出者';

  @override
  String get offloadNever => '從不';

  @override
  String get offload1Week => '1 週';

  @override
  String get offload1Month => '1 個月';

  @override
  String get offload6Months => '6 個月';

  @override
  String get offload1Year => '1 年以上';

  @override
  String get viewTrash => '查看垃圾桶';

  @override
  String get viewTrashSubtitle => '查看並管理已標記刪除的曲目';

  @override
  String get restore => '復原';

  @override
  String get restoreTracks => '復原曲目';

  @override
  String restoredTracks(int count) {
    return '已復原 $count 首曲目';
  }

  @override
  String get deletePermanently => '永久刪除';

  @override
  String get trashEmpty => '垃圾桶是空的';

  @override
  String get trashEmptySubtitle => '移至垃圾桶的曲目將在此保留7天，之後將被永久刪除';

  @override
  String trashDaysRemaining(int count) {
    return '剩餘 $count 天後永久刪除';
  }

  @override
  String trashHoursRemaining(int count) {
    return '剩餘 $count 小時後永久刪除';
  }

  @override
  String trashMinutesRemaining(int count) {
    return '剩餘 $count 分鐘後永久刪除';
  }

  @override
  String get trashDeletingSoon => '即將刪除';

  @override
  String get showcaseSkip => '略過';

  @override
  String get showcaseNext => '下一步';

  @override
  String get showcaseLibraryTabsDesc => '在曲目、專輯、演出者和曲風檢視之間切換。';

  @override
  String get showcaseFilterDesc => '依專輯名稱、演出者或標籤篩選音樂庫。';

  @override
  String get showcaseLibraryMixtapeDesc => '發起或加入共同音樂帶工作階段，與朋友同步播放音樂。';

  @override
  String get showcaseImportMediaDesc => '掃描裝置資料夾或遠端伺服器以新增音訊曲目。';

  @override
  String get showcaseSearchDesc => '在整個音樂收藏中搜尋曲目、專輯和演出者。';

  @override
  String get showcaseArtistHeaderDesc => '播放演出者的所有歌曲、隨機播放音樂作品或編輯演出者詳細資訊。';

  @override
  String get showcaseArtistAlbumsFilterDesc => '快速篩選該演出者的專輯清單。';

  @override
  String get showcaseAlbumHeaderDesc => '播放專輯內所有曲目、隨機播放或編輯詮釋資料標籤。';

  @override
  String get showcaseAlbumTracksFilterDesc => '快速篩選此專輯內的曲目。';

  @override
  String get showcaseTrashDesc => '選取垃圾桶中的曲目以復原回音樂庫或永久刪除。';

  @override
  String get showcasePlaylistsAddDesc => '建立標準播放清單或由 AI 產生的心情智慧播放清單。';

  @override
  String get showcasePlaylistHeaderDesc => '播放、隨機播放、重新命名或匯出播放清單。';

  @override
  String get showcasePlaylistFilterDesc => '在此播放清單中搜尋曲目並調整播放順序。';

  @override
  String get showcaseNowPlayingScrubberDesc => '拖曳進度列以調整播放位置並檢視時間進度。';

  @override
  String get showcaseNowPlayingControlsDesc => '控制播放、暫停、切換曲目及切換隨機或重複播放模式。';

  @override
  String get showcaseNowPlayingQueueDesc => '開啟播放佇列以檢視、調整及管理待播曲目。';

  @override
  String get showcaseNowPlayingLyricsDesc => '切換歌曲同步歌詞檢視或查看 Podcast 單集說明。';

  @override
  String get showcaseNowPlayingSleepTimerDesc => '設定睡眠定時器，在指定時間後或曲目結束時暫停播放。';

  @override
  String get showcaseLrcTrackPickerDesc => '搜尋音樂庫曲目以連結此 LRC 歌詞檔案。';

  @override
  String get showcaseLyricsSaveDesc => '將同步的 LRC 時間戳記儲存至音訊標籤或檔案。';

  @override
  String get showcaseLyricsWaveformDesc => '滑動音訊波形以精確微調時間戳記位置。';

  @override
  String get showcaseLyricsLinesDesc => '輕觸歌詞行即可隨音訊即時同步歌詞。';

  @override
  String get showcaseRemoteAddServerDesc =>
      '新增 WebDAV、Subsonic 或 Plex 遠端串流伺服器。';

  @override
  String get showcaseRemoteServersDesc => '瀏覽遠端音樂庫、線上串流音訊或下載曲目以供離線收聽。';

  @override
  String get showcaseRemoteServerTypeDesc =>
      '選取伺服器通訊協定：用於 SSH 直接檔案存取的 SFTP、Subsonic 或 Plex。';

  @override
  String get showcaseRemoteBrowsePathDesc => '目前遠端目錄路徑與伺服器名稱。';

  @override
  String get showcaseRemoteBrowseActionsDesc => '將遠端音訊檔案匯入音樂庫或檢視進行中的下載。';

  @override
  String get showcaseRemoteDownloadsDesc => '監控進行中、排隊中、失敗及已完成的下載任務。';

  @override
  String get showcaseRemoteImportsDesc => '追蹤背景音樂庫同步、詮釋資料擷取與遠端曲目索引進度。';

  @override
  String get showcaseRssFeedHeaderDesc => '檢視 Podcast 詳細資訊、播放最新單集或重新整理訂閱摘要。';

  @override
  String get showcaseRssFeedSearchDesc => '搜尋單集標題並依發布日期排序。';

  @override
  String get showcaseAppearanceThemeDesc => '在跟隨系統、淺色模式與深色模式之間選擇。';

  @override
  String get showcaseAppearanceLayoutDesc => '在精簡清單檢視與豐富媒體圖塊網格之間切換。';

  @override
  String get showcaseColorSchemeDesc => '選取 Ember Audio 全域按鈕、滑桿與強調醒目的主題色調。';

  @override
  String get showcaseVisualizerStyleDesc => '選取音訊視覺效果樣式：長條圖、波形圖、環形頻譜或封面圖條。';

  @override
  String get showcasePlaybackQualityDesc => '設定遠端串流播放的預設音訊位元速率與品質。';

  @override
  String get showcasePlaybackBehaviorDesc => '啟用接續播放與曲目間淡入淡出無縫切換效果。';

  @override
  String get showcaseDownloadsQualityDesc => '選取用於離線儲存的音訊格式與下載音質。';

  @override
  String get showcaseDownloadsConcurrencyDesc => '限制同時下載任務數以平衡網路頻寬與電池消耗。';

  @override
  String get showcaseRssAutoCheckDesc => '在背景自動檢查已訂閱 Podcast 頻道的最新單集。';

  @override
  String get showcaseRssAutoDownloadDesc => '新單集發布時自動下載至本機儲存空間。';

  @override
  String get showcaseOffloadDownloadsDesc => '自動卸載長期未收聽的下載內容以釋放本機儲存空間。';

  @override
  String get showcaseTrashBinDesc => '管理已刪除曲目、復原歌曲或永久清空垃圾桶。';

  @override
  String get showcaseCrashReportingDesc => '開啟或關閉匿名錯誤遙測與當機診斷報告。';

  @override
  String get showcaseMixtapeHostDesc => '主持共同收聽工作階段，向好友廣播音樂並即時同步播放。';

  @override
  String get showcaseMixtapeJoinDesc => '透過6位數 PIN 碼或掃描 QR 碼加入音樂帶工作階段，即時一起收聽。';

  @override
  String get showcaseEqualizerEnableDesc => '啟用或停用自訂等化器與 DSP 音效處理。';

  @override
  String get showcaseEqualizerPresetsDesc => '從低音強化、人聲或搖滾等調音預設中選擇，或儲存自訂預設。';

  @override
  String get showcaseEqualizerBandsDesc => '微調各頻段滑桿，打造符合個人喜好的絕佳音質。';

  @override
  String get showcaseScrobblingLastFmDesc => '連結你的 Last.fm 帳戶，自動記錄收聽曲目並同步歷史紀錄。';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      '輸入 ListenBrainz 使用者權杖，發布公開收聽資料並發掘音樂洞察。';

  @override
  String get showcaseNowPlayingSpeedDesc => '在 0.5 倍至 2.0 倍之間自訂音訊播放速度。';

  @override
  String get showcaseAppearanceDensityDesc => '設定清單與控制項的資訊密度與視覺間距。';

  @override
  String get showcasePlaybackCrossfadeDesc => '啟用順暢的淡入淡出疊播，讓歌曲銜接更自然。';

  @override
  String get showcasePlaybackNormalizeDesc => '自動平衡音量大小，防止不同專輯之間音量落差過大。';

  @override
  String get showcasePlaybackMoodPlaylistDesc => '隨著聆聽喜好的改變，自動重新產生動態心情播放清單。';

  @override
  String get showcasePlaybackOfflineOnlyDesc => '未連線至 Wi-Fi 時，限制僅播放本機已下載的曲目。';

  @override
  String get showcasePlaybackEqualizerDesc => '開啟圖形等化器，設定頻率、聲音預設與重低音強化。';

  @override
  String get showcaseDownloadsWifiOnlyDesc =>
      '僅允許在 Wi-Fi 連線下進行下載與更新檢查，節省行動數據流量。';

  @override
  String get showcaseDownloadsNotificationsDesc => '透過系統通知或即時動態掌握下載進度。';

  @override
  String get showcaseDownloadsIncompatibleDesc => '瀏覽伺服器時自動隱藏播放器不支援的媒體檔案。';

  @override
  String get showcaseDownloadsDeleteCompletedDesc =>
      'Podcast 單集播放完畢後自動刪除已下載的音訊檔案。';

  @override
  String get showcaseDownloadsClearCacheDesc => '清除快取與已完成的音訊下載，釋放裝置儲存空間。';

  @override
  String get showcaseRssFrequencyDesc => '選擇應用程式檢查 Podcast 摘要新單集的頻率。';

  @override
  String get showcaseRssNotificationDesc => '在新 Podcast 單集發布時接收系統推播通知。';

  @override
  String get showcaseLibraryGroupingDesc => '選擇主要依曲目演出者還是專輯演出者對音樂庫進行分組。';

  @override
  String get showcaseRegenerateThumbnailsDesc => '重新產生所有快取的專輯封面縮圖，提升音樂庫載入效能。';

  @override
  String get showcasePrivacyPolicyDesc => '查閱透明的隱私權政策與資料安全保護說明。';

  @override
  String get showcaseTermsOfUseDesc => '檢視 Apple 標準使用者授權合約（EULA）及法律條款。';

  @override
  String get showcaseAboutLegalDesc => '檢視應用程式版本詳情、開放原始碼授權及法律聲明。';

  @override
  String get showcaseExportDiagnosticsDesc => '產生並匯出診斷記錄與裝置狀態，協助進行疑難排解。';

  @override
  String get showcaseResetToursDesc => '重設所有新手導覽教學，隨時重新體驗功能導覽。';

  @override
  String get showcaseScrobblePrefsDesc =>
      '管理 Podcast 記錄偏好設定，並限制僅在 Wi-Fi 連線時同步記錄。';

  @override
  String get showcaseScrobbleQueueDesc => '檢視等待同步的離線記錄佇列，並立即手動傳送至伺服器。';

  @override
  String get showcaseEqualizerToneDesc => '使用專屬滑桿強化低音或提升高音清晰度。';

  @override
  String get showcaseMiniPlayerFavoriteDesc => '點按愛心圖示，快速將此曲目加入我的最愛或從中移除。';

  @override
  String get showcaseAlbumFavoriteDesc => '點按愛心圖示，快速將此專輯加入我的最愛或從中移除。';

  @override
  String get resetFeatureTours => '重設功能導覽';

  @override
  String get resetFeatureToursSubtitle => '在所有頁面重新啟用功能導覽引導';

  @override
  String get featureToursResetSuccess => '功能導覽已重設，將會在各頁面重新顯示。';

  @override
  String get pauseEpisode => '暫停單集';

  @override
  String noEpisodesMatching(String query) {
    return '找不到符合 \"$query\" 的單集';
  }

  @override
  String podcastEpisodeCount(int count) {
    return '$count 個單集';
  }

  @override
  String get pullDownToRefreshFeed => '下拉重新整理訂閱源';

  @override
  String get episodeDescription => '劇集簡介';

  @override
  String get noDescriptionAvailable => '此劇集暫無簡介。';

  @override
  String get enableNotifications => '開啟通知';

  @override
  String get disableNotifications => '關閉通知';

  @override
  String get enableAutoDownload => '開啟自動下載';

  @override
  String get disableAutoDownload => '關閉自動下載';

  @override
  String get viewDescription => '查看描述';

  @override
  String get viewDownloaded => '查看已下載';

  @override
  String get viewAll => '查看全部';

  @override
  String get downloaded => '已下載';

  @override
  String get noDownloadedEpisodes => '沒有已下載的單集';

  @override
  String get proUnlockedTitle => '🔥 歡迎使用 Ember Pro！Cloud Mixtapes 已解鎖。';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get proPaywallHeadline => '隨時隨地\n發起 Cloud Mixtapes';

  @override
  String get proPaywallSubheadline => '跨 Wi-Fi 與行動網絡與好友一起聽歌，零設定秒連。';

  @override
  String get proFeatureCrossNetworkRelayTitle => '跨網絡中繼';

  @override
  String get proFeatureCrossNetworkRelayDesc => '訪客只需輸入 6 位房間代碼，即可從任何網絡快速加入。';

  @override
  String get proFeatureSyncPlaybackTitle => '低於 50ms 極速同步播放';

  @override
  String get proFeatureSyncPlaybackDesc =>
      '由 Cloudflare Durable Objects 驅動，點歌排隊與投票零延遲。';

  @override
  String get proFeatureArtworkStreamingTitle => '實時專輯封面串流';

  @override
  String get proFeatureArtworkStreamingDesc => '自動編碼並向訪客高速分發高解析度專輯縮圖。';

  @override
  String get proFeatureUnlimitedFriendsTitle => '不限好友人數';

  @override
  String get proFeatureUnlimitedFriendsDesc => '只需房主開通 Pro，所有受邀好友均可免費加入。';

  @override
  String get proPlanAnnual => '按年訂閱';

  @override
  String get proPlanAnnualBadge => '超值推薦 • 立省 68%';

  @override
  String get proPlanMonthly => '按月訂閱';

  @override
  String get proPlanMonthlyBadge => '立省 30%';

  @override
  String get proPlanWeekly => '按週訂閱';

  @override
  String get proPlanWeeklySubtitle => '隨時取消，靈活自由';

  @override
  String get proConnectingToStore =>
      '正在連接應用商店... (請在 App Store Connect 中設定 StoreKit IAP)';

  @override
  String get proContinueButton => '開通 Ember Pro';

  @override
  String get restorePurchases => '恢復購買';

  @override
  String get notNow => '暫不需要';

  @override
  String get proSubscriptionDisclaimer =>
      '訂閱將自動續訂。您可以隨時在 Apple App Store 或 Google Play 設定中取消。';

  @override
  String get termsOfUseEula => '使用條款 (EULA)';

  @override
  String get cloudRelayServer => '雲端中繼伺服器';

  @override
  String get cloudRelayServerNotice =>
      '官方中繼伺服器 (api.emberaud.io) 需要 Ember Pro 訂閱。如果您複製了代碼庫並在 Cloudflare 或 VPS 上自建了服務，可在此填寫您的自建域名免費使用。';

  @override
  String get customServerDomain => '自訂伺服器域名';

  @override
  String get customServerDomainHint => '例如 mixtape.yourdomain.com';

  @override
  String get resetToDefault => '恢復預設';

  @override
  String get mixtapeSessions => 'Mixtape 派對';

  @override
  String get collaborativeListening => '協作共享聽歌';

  @override
  String get collaborativeListeningSubtitle => '無需註冊帳號，透過雲端或區域網絡 Wi-Fi 一起暢聽音樂。';

  @override
  String get startMixtape => '發起 Mixtape';

  @override
  String get startMixtapeSubtitle => '作為房主主持播放，讓好友一起點歌和點讚投票';

  @override
  String get hostDisplayName => '房主暱稱';

  @override
  String get hostDisplayNameHint => '例如 Alex';

  @override
  String get cloud => '雲端';

  @override
  String get selfHostedBadge => '自建伺服器';

  @override
  String get localWiFi => '區域網絡 Wi-Fi';

  @override
  String get startMixtapeButton => '開啟 Mixtape';

  @override
  String get joinMixtape => '加入 Mixtape';

  @override
  String get joinMixtapeSubtitle => '連接附近的派對或輸入 PIN 碼';

  @override
  String get findAndJoinSessions => '尋找並加入派對';

  @override
  String addedToMixtapeTrack(String title) {
    return '已添加到 Mixtape: $title';
  }

  @override
  String get typeAboveToSearchHost => '在上方輸入即可搜尋房主的音樂庫';

  @override
  String noTracksFoundMatching(String query) {
    return '未找到與 \"$query\" 符合的歌曲';
  }

  @override
  String get changeYourNickname => '修改暱稱';

  @override
  String get nickname => '暱稱';

  @override
  String get enterYourNickname => '輸入您的暱稱';

  @override
  String get mixtapeSession => 'Mixtape 派對';

  @override
  String get notConnectedToMixtape => '尚未加入任何 Mixtape 派對';

  @override
  String hostMixtapeTitle(String nickname) {
    return '$nickname 的 Mixtape';
  }

  @override
  String get searchHostLibraryAndAdd => '搜尋房主曲庫並點歌';

  @override
  String get nowPlayingOnHost => '房主正在播放';

  @override
  String get noTrackPlaying => '暫無播放曲目';

  @override
  String get waitingForHostMusic => '等待房主播放音樂...';

  @override
  String get yourIdentity => '您的身分';

  @override
  String get nameLockedByHost => '暱稱已被房主鎖定';

  @override
  String get locked => '已鎖定';

  @override
  String get rename => '改名';

  @override
  String get lockedByHost => '已被房主鎖定';

  @override
  String participantsHeaderCount(int count) {
    return '參與者 ($count)';
  }

  @override
  String get youBadge => '你';

  @override
  String get hostBadge => '房主';

  @override
  String get renameYourself => '修改自己的暱稱';

  @override
  String get leaveMixtape => '退出 Mixtape';

  @override
  String get manageGuest => '管理訪客';

  @override
  String get guestNickname => '訪客暱稱';

  @override
  String get enterNewNickname => '輸入新暱稱';

  @override
  String get lockName => '鎖定暱稱';

  @override
  String get preventGuestRenaming => '禁止該訪客自行修改暱稱';

  @override
  String get mixtapeHost => 'Mixtape 房主';

  @override
  String get noActiveHostSession => '暫無活躍的房主派對';

  @override
  String get cloudHostingBadge => '雲端託管';

  @override
  String get hostingBadge => '正在主持';

  @override
  String get roomCodeHeader => '房間代碼';

  @override
  String get roomPinHeader => '房間 PIN';

  @override
  String get copyCode => '複製代碼';

  @override
  String get copyPin => '複製 PIN';

  @override
  String get roomCodeCopied => '房間代碼已複製到剪貼簿';

  @override
  String get roomPinCopied => '房間 PIN 已複製到剪貼簿';

  @override
  String get scanToJoinCloud => '在任何地方掃描或打開連結加入';

  @override
  String get scanToJoinLocal => '使用 Ember Audio 掃描即可加入';

  @override
  String get directJoinLink => '直接加入連結';

  @override
  String get webCompanion => '網頁端伴侶';

  @override
  String get copyLink => '複製連結';

  @override
  String get joinLinkCopied => '加入連結已複製';

  @override
  String get sessionPermissions => '派對權限';

  @override
  String get guestPlaybackControls => '訪客播放控制';

  @override
  String get allowGuestsToControlPlayback => '允許訪客暫停、播放與切歌';

  @override
  String get queueReordering => '播放佇列重排';

  @override
  String get allowGuestsToReorderQueue => '允許訪客調整待播順序';

  @override
  String get guestTrackSubmissions => '訪客點歌提交';

  @override
  String get allowGuestsToSubmitTracks => '允許訪客搜尋曲庫並點歌';

  @override
  String get nameLocked => '暱稱已鎖定';

  @override
  String get unlockGuestName => '解鎖訪客暱稱';

  @override
  String get lockGuestName => '鎖定訪客暱稱';

  @override
  String get renameGuest => '重新命名訪客';

  @override
  String get removeParticipant => '移出參與者';

  @override
  String get endMixtapeSession => '結束 Mixtape 派對';

  @override
  String get invalidMixtapeQrCode => '無效的 Mixtape 二維碼';

  @override
  String get cloudCodeTab => '雲端代碼';

  @override
  String get nearbyWifiTab => '附近 Wi-Fi';

  @override
  String get manualIpTab => '手動 IP';

  @override
  String get yourNicknameOptional => '您的暱稱 (選填)';

  @override
  String get nicknameNatoHint => '預設使用北約字母 (如 Alfa)';

  @override
  String get scanQrCodeToJoin => '掃描二維碼加入';

  @override
  String get cloudRoomCodeHeader => '雲端房間代碼';

  @override
  String get enterRoomCodePrompt => '輸入房主提供的 6 位房間代碼。';

  @override
  String get sixLetterRoomCode => '6 位房間代碼';

  @override
  String get pleaseEnterValidRoomCode => '請輸入有效的 6 位房間代碼';

  @override
  String get joinCloudMixtape => '加入雲端 Mixtape';

  @override
  String get scanningLocalWifiForMixtapes => '正在掃描區域網絡 Wi-Fi 中的 Mixtape...';

  @override
  String get foundSessionsHeader => '發現的派對';

  @override
  String get directWifiHeader => '區域網絡 Wi-Fi 直連';

  @override
  String get hostIpAddress => '房主 IP 地址';

  @override
  String get hostIpHint => '例如 192.168.1.45';

  @override
  String get fourDigitRoomPin => '4 位房間 PIN 碼';

  @override
  String get roomPinHint => '例如 7842';

  @override
  String get pleaseEnterHostIpAndPin => '請輸入房主 IP 地址與 PIN 碼';

  @override
  String get connectToSession => '連接派對';

  @override
  String get mixtapeLive => 'Mixtape 現場';

  @override
  String get mixtapeActive => 'Mixtape 活躍中';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return '由 $nickname 添加';
  }

  @override
  String get replay10s => '倒退 10 秒';

  @override
  String get forward10s => '快轉 10 秒';

  @override
  String get noTracksInLibrary => '曲庫中暫無歌曲';

  @override
  String get importSomeMusicFirst => '請先匯入音樂';

  @override
  String noTracksMatchingQuery(String query) {
    return '沒有找到符合 \"$query\" 的歌曲';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return '未連接互聯網，無法播放 \"$title\"。';
  }

  @override
  String get viewTracks => '查看曲目';

  @override
  String get inLibrary => '已在曲庫';

  @override
  String get statusPlayed => '已播放';

  @override
  String versionWithBuild(String version, String build) {
    return '版本 $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return '版本 $version';
  }

  @override
  String get madeWithLove => '由人類用心 ❤️ 製作。';

  @override
  String get searchSongsArtistsAlbumsHint => '搜尋歌曲、藝人、專輯...';

  @override
  String get join => '加入';

  @override
  String get privacyPolicy => '隱私政策';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return '已連線到您位於 $host 的自託管中繼。';
  }

  @override
  String get mixtapeCloudGuestsInfo => '訪客可以使用 6 位房間代碼透過行動網路或任何 Wi-Fi 加入。';

  @override
  String get mixtapeLocalWifiGuestsInfo => '訪客必須在相同的區域 Wi-Fi 網路中。';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return '中繼：$host（自訂免費）';
  }

  @override
  String get mixtapeOfficialRelayStatus => '中繼：api.emberaud.io（官方）';

  @override
  String get sleepTimer => '睡眠定時器';

  @override
  String get sleepTimerTurnOff => '關閉定時器';

  @override
  String get sleepTimerEndOfTrack => '目前曲目播放結束時';

  @override
  String get sleepTimerEndOfEpisode => '目前單集播放結束時';

  @override
  String get sleepTimerFadeOut => '音訊淡出';

  @override
  String get sleepTimerFadeOutDesc => '在最後30秒內逐漸降低音量';

  @override
  String get sleepTimerCustom => '自訂時間';

  @override
  String get sleepTimerAdd5Min => '+5分鐘';

  @override
  String get sleepTimerAdd15Min => '+15分鐘';

  @override
  String get sleepTimerCancelled => '睡眠定時器已關閉';

  @override
  String sleepTimerSetFor(String time) {
    return '已設定睡眠定時器：$time';
  }

  @override
  String sleepTimerActive(String time) {
    return '睡眠定時器：$time';
  }

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分鐘',
    );
    return '$_temp0';
  }

  @override
  String get equalizer => '等化器';

  @override
  String get equalizerEnable => '啟用等化器';

  @override
  String get equalizerDescription => '調整10段頻率響應與音調控制';

  @override
  String get equalizerPresets => '預設';

  @override
  String get equalizerPreset => '預設';

  @override
  String get equalizerReset => '重設';

  @override
  String get equalizerSavePreset => '儲存預設';

  @override
  String get equalizerPresetName => '預設名稱';

  @override
  String get equalizerDeletePreset => '刪除預設';

  @override
  String get equalizerCustom => '自訂';

  @override
  String get equalizerToneControls => '音調控制';

  @override
  String get equalizerBassBoost => '重低音強化';

  @override
  String get equalizerTrebleBoost => '高音';

  @override
  String get equalizerPresetFlat => '平直';

  @override
  String get equalizerPresetAcoustic => '原聲';

  @override
  String get equalizerPresetBassBooster => '低音增強器';

  @override
  String get equalizerPresetBassReducer => '低音減弱';

  @override
  String get equalizerPresetClassical => '古典';

  @override
  String get equalizerPresetElectronic => '電子';

  @override
  String get equalizerPresetHipHop => '嘻哈';

  @override
  String get equalizerPresetPop => '流行';

  @override
  String get equalizerPresetRock => '搖滾';

  @override
  String get equalizerPresetVocalBoost => '人聲增強';

  @override
  String equalizerPresetSaved(String name) {
    return '預設「$name」已儲存';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return '預設「$name」已刪除';
  }

  @override
  String get favorites => '我的最愛';

  @override
  String get favorite => '我的最愛';

  @override
  String get addToFavorites => '加入我的最愛';

  @override
  String get removeFromFavorites => '從我的最愛中移除';

  @override
  String get addedToFavorites => '已加入我的最愛';

  @override
  String get removedFromFavorites => '已從我的最愛中移除';

  @override
  String get favoritesDescription => '你喜愛的曲目';

  @override
  String get noFavoritesYet => '尚無我的最愛內容';

  @override
  String get noFavoritesYetDesc => '點選歌曲上的愛心圖示即可將其加入我的最愛';

  @override
  String get audioOutput => '音訊輸出';

  @override
  String get wirelessAudio => '無線音訊';

  @override
  String get standardAudioOutput => '內置 / 有線輸出';

  @override
  String get speaker => '揚聲器';

  @override
  String get headphones => '耳機';

  @override
  String get bluetooth => '藍牙';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get castAudio => '投放 / 無線音訊';

  @override
  String connectedTo(String device) {
    return '已連接至 $device';
  }

  @override
  String get airPlayOrBluetooth => 'AirPlay 與藍牙';

  @override
  String get switchAudioDevice => '切換音訊裝置';

  @override
  String get activeRoute => '使用中';

  @override
  String get offlineOnlyWhenNoWifi => '無 Wi-Fi / 飛航模式時僅播放已下載內容';

  @override
  String get offlineOnlyWhenNoWifiDesc => '在飛航模式或未連線至 Wi-Fi 時防止串流遠端檔案。';

  @override
  String get trackNotDownloadedForOfflinePlayback => '此曲目尚未下載，無法離線播放。';

  @override
  String get scrobbling => '記錄聆聽歷程 (Scrobble)';

  @override
  String get enableLastFm => '啟用 Last.fm';

  @override
  String get enableListenBrainz => '啟用 ListenBrainz';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Last.fm 帳號';

  @override
  String get lastFmCredentialsNotice => '您的憑證僅與 Last.fm 分享，絕不會與任何其他人分享。';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'ListenBrainz 帳號';

  @override
  String get listenBrainzCredentialsNotice =>
      '您的權杖僅與 ListenBrainz 分享，絕不會與任何其他人分享。';

  @override
  String get logInToScrobble => '登入以同步您的音樂播放歷程';

  @override
  String get enterUserToken => '輸入 ListenBrainz 個人檔案中的使用者權杖';

  @override
  String authenticatedAs(String username) {
    return '已連線為 $username';
  }

  @override
  String get notConnected => '未連線';

  @override
  String get connect => '連線';

  @override
  String get userToken => '使用者權杖';

  @override
  String get scrobblePodcasts => '記錄 Podcast 歷程';

  @override
  String get scrobblePodcastsDesc => '提交 Podcast 單集的播放歷程';

  @override
  String get scrobbleWifiOnly => '僅在 Wi-Fi 下記錄';

  @override
  String get scrobbleWifiOnlyDesc => '在行動網路下將記錄排入佇列，連線至 Wi-Fi 時再提交';

  @override
  String get pendingScrobbles => '待提交記錄';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 筆待提交記錄',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc => '重新連線後將自動同步離線記錄';

  @override
  String get flushScrobblesNow => '立即同步';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已同步 $countString 筆記錄',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => '匯出診斷報告';

  @override
  String get exportDiagnosticReportSubtitle => '產生並分享用於問題排查的匿名化報告';

  @override
  String get termsOfUseSubtitle => 'Apple 標準 EULA（App Store 發佈；原始碼採用 AGPL-3.0）';

  @override
  String get viewOnline => '線上查看';

  @override
  String get offload => '卸載';

  @override
  String trackOffloaded(String title) {
    return '已卸載「$title」';
  }

  @override
  String offloadedTracksCount(int count) {
    return '已卸載 $count 首曲目';
  }

  @override
  String offloadingTracksCount(int count) {
    return '正在卸載 $count 首曲目...';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    return '剩餘 $count 首（剩餘 $duration）';
  }

  @override
  String get libraryGroupAlbum => '專輯';

  @override
  String get offlineOnlyDuration => '保持開啟時長';

  @override
  String get offlineOnlyDurationUntilTurnedOff => '直到手動關閉';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc => '將一直保持開啟，直到您手動關閉此設定。';

  @override
  String get offlineOnlyDuration30Min => '30 分鐘';

  @override
  String get offlineOnlyDuration1Hour => '1 小時';

  @override
  String get offlineOnlyDuration2Hours => '2 小時';

  @override
  String get offlineOnlyDuration4Hours => '4 小時';

  @override
  String get offlineOnlyDuration8Hours => '8 小時';

  @override
  String get offlineOnlyDuration12Hours => '12 小時';

  @override
  String get offlineOnlyDuration24Hours => '24 小時';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return '將在 $time 自動關閉。';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return '將在明天 $time 自動關閉。';
  }

  @override
  String get downloadAllTracks => '下載所有曲目';

  @override
  String get mixtapeQueueDialogTitle => 'Mixtape 播放佇列';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首待播曲目',
    );
    return '目前佇列中有 $_temp0。您想為此次 Mixtape 工作階段建立新佇列，還是繼續使用目前佇列？';
  }

  @override
  String get startNewQueue => '建立新佇列';

  @override
  String get useCurrentQueue => '使用目前佇列';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return '請輸入主機裝置上顯示的 4 位數 PIN 碼以加入 $sessionName。';
  }

  @override
  String get confirmExternalHostTitle => '連線到主機？';

  @override
  String confirmExternalHostMessage(String host) {
    return '此 QR 碼指向 $host。請僅加入您信任的人所主持的 Mixtape 工作階段。';
  }

  @override
  String get hideFromMixtapeSearch => '在 Mixtape 搜尋中隱藏';

  @override
  String get unhideFromMixtapeSearch => '在 Mixtape 搜尋中取消隱藏';

  @override
  String get hiddenFromMixtapeSearch => '已從 Mixtape 搜尋中隱藏';

  @override
  String get unhiddenFromMixtapeSearch => '已在 Mixtape 搜尋中顯示';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      '請保持 Ember 開啟或開始播放曲目，以便 Wi-Fi 上的訪客保持連線並搜尋曲庫。';

  @override
  String get keepScreenOn => '保持螢幕常亮';

  @override
  String get keepScreenOnWhileHostingSubtitle => '在此 Mixtape 工作階段期間防止螢幕自動鎖定';

  @override
  String get keepScreenOnDefaultSubtitle => '主持 Mixtape 時自動保持螢幕常亮';

  @override
  String get mixtapeSectionGuestSearch => '訪客搜尋與內容';

  @override
  String get mixtapeSectionHostingDefaults => '預設主持設定';

  @override
  String get mixtapeSectionDefaultPermissions => '預設工作階段權限';

  @override
  String get mixtapeSectionSessionLimits => '工作階段限制';

  @override
  String get mixtapeSectionNetworkRelay => '網路與中繼';

  @override
  String get mixtapeHiddenItemsTitle => '已從 Mixtape 搜尋隱藏';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '已隱藏 $count 項';
  }

  @override
  String get mixtapeHiddenItemsNone => '無';

  @override
  String get mixtapeHiddenItemsEmpty => '沒有從 Mixtape 訪客搜尋中隱藏的曲目、專輯或藝人。';

  @override
  String get mixtapeUnhideAll => '全部取消隱藏';

  @override
  String get mixtapeUnhideAllConfirm => '要讓所有已隱藏的曲目、專輯和藝人重新在訪客 Mixtape 搜尋中顯示嗎？';

  @override
  String get mixtapeHideExplicit => '隱藏限制級曲目';

  @override
  String get mixtapeHideExplicitSubtitle =>
      '在訪客 Mixtape 搜尋與點歌請求中排除 Explicit 曲目';

  @override
  String get mixtapeDefaultHostNickname => '預設主持人暱稱';

  @override
  String get mixtapeDefaultHostingMode => '預設主持模式';

  @override
  String get mixtapeQueueStartBehavior => '啟動時的佇列行為';

  @override
  String get mixtapeQueueBehaviorAsk => '每次詢問';

  @override
  String get mixtapeQueueBehaviorStartNew => '始終開始新佇列';

  @override
  String get mixtapeQueueBehaviorUseCurrent => '始終使用目前佇列';

  @override
  String get guestTrackRemoval => '訪客移除曲目';

  @override
  String get allowGuestsToRemoveTracks => '允許訪客從佇列中移除任意曲目';

  @override
  String get lockGuestNicknamesByDefault => '預設鎖定訪客暱稱';

  @override
  String get lockGuestNicknamesByDefaultSubtitle => '除非主持人解鎖，否則保持分配的訪客暱稱鎖定';

  @override
  String get mixtapeMaxGuests => '最大訪客數';

  @override
  String get mixtapeMaxQueueLength => '最大佇列長度';

  @override
  String get mixtapeLocalServerPort => '本機 Wi-Fi 伺服器連接埠';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535（預設 8080）';

  @override
  String get mixtapeInvalidPortRange => '請輸入 1024 到 65535 之間的連接埠。';

  @override
  String get screenOrientation => '螢幕方向';

  @override
  String get orientationSystem => '自動';

  @override
  String get orientationSystemSubtitle => '跟隨裝置旋轉。';

  @override
  String get orientationPortrait => '直向';

  @override
  String get orientationPortraitSubtitle => '將應用程式鎖定為直向模式。';

  @override
  String get orientationLandscape => '橫向';

  @override
  String get orientationLandscapeSubtitle => '將應用程式鎖定為橫向模式。';

  @override
  String get showcaseAppearanceOrientationDesc => '選擇應用程式自動旋轉，或鎖定在直向或橫向模式。';

  @override
  String get sourceCodeAndLicenseTitle => '原始碼與授權條款 (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'GNU AGPL-3.0 自由軟體 · 在 GitHub 檢視原始碼';

  @override
  String get showcaseSourceCodeDesc =>
      '檢視 Ember Audio 的公開原始碼儲存庫與 GNU AGPL-3.0 授權條款。';

  @override
  String get aboutLicenseTitle => '授權條款與原始碼';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC。\nEmber Audio 是依據 GNU Affero General Public License v3.0 或更新版本 (AGPL-3.0-or-later) 授權的自由軟體，並包含針對應用程式商店發佈與平台 SDK 的第 7 條附加權限。您可依 AGPL-3.0 條款散佈或修改本軟體。本程式不提供任何形式之擔保。';

  @override
  String get aboutMediaEngineCreditsBody =>
      '音訊播放透過 media_kit_libs_audio 動態連結 FFmpeg (GNU LGPL-3.0+) 與 libmpv (GNU LGPL-2.1+)。請點擊下方「開源授權條款」檢視完整的 AGPL-3.0、LGPL-3.0、LGPL-2.1 及第三方聲明。';

  @override
  String get sourceCodeGithub => '原始碼 (GitHub)';

  @override
  String get licenseAgplLabel => '授權條款 (AGPL-3.0)';

  @override
  String get downloadStorageLimit => '下載儲存空間上限';

  @override
  String get downloadStorageLimitDesc => '已下載音訊的最大儲存空間。裝置始終至少保留 500 MB 可用空間。';

  @override
  String get downloadStorageLimitUnlimited => '無限制';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb GB';
  }

  @override
  String downloadStorageUsage(String used) {
    return '已使用 $used';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return '已使用 $used / $limit';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      '限制已下載曲目和 Podcast 可佔用的本機儲存空間。裝置始終至少保留 500 MB 可用空間。';

  @override
  String get collapsePlayer => '收合播放器';

  @override
  String get buffering => '緩衝中';

  @override
  String get playbackPosition => '播放進度';

  @override
  String get clear => '清除';

  @override
  String get done => '完成';

  @override
  String get edit => '編輯';

  @override
  String get zoomIn => '放大';

  @override
  String get zoomOut => '縮小';

  @override
  String get switchToVisualizer => '切換至視覺效果';

  @override
  String get switchToArtwork => '切換至專輯封面';

  @override
  String get shuffleOn => '隨機播放：開';

  @override
  String get shuffleOff => '隨機播放：關';

  @override
  String get repeatOff => '重複播放：關';

  @override
  String get repeatAll => '重複播放：全部';

  @override
  String get repeatOne => '重複播放：單曲';

  @override
  String get playbackStatusPlaying => '正在播放';

  @override
  String get playbackStatusPaused => '已暫停';

  @override
  String get serverName => '伺服器名稱';

  @override
  String fieldRequired(String field) {
    return '必須填寫$field';
  }

  @override
  String get invalidPortRange => '請輸入有效連接埠 (1–65535)';

  @override
  String get invalidServerUrlScheme => 'URL 必須以 http:// 或 https:// 開頭';

  @override
  String get showPassword => '顯示密碼';

  @override
  String get hidePassword => '隱藏密碼';

  @override
  String get showFrontCover => '顯示正面封面';

  @override
  String get showBackCover => '顯示背面封面';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return '正在處理第 $current/$total 個檔案 ($percent%)';
  }

  @override
  String get importProcessingLibraryFiles => '正在處理媒體庫檔案...';

  @override
  String get getStarted => '開始使用';

  @override
  String get proPlansLoadFailed => '無法從商店載入訂閱方案，請再試一次。';

  @override
  String proRateWeekly(String price) {
    return '週 $price';
  }

  @override
  String proRateMonthly(String price) {
    return '月 $price';
  }

  @override
  String proRateAnnual(String price) {
    return '年 $price';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return '確認購買後，費用將從您的 App Store 帳戶扣除。除非您在目前訂閱期結束前至少 24 小時在 App Store 帳戶設定中取消，否則訂閱將按每$rate自動續訂。您可以隨時在 Apple ID 帳戶設定中管理或取消訂閱。點選繼續即表示您同意此自動續訂、我們的使用條款 (EULA) 與隱私權政策。';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return '確認購買後，費用將從您的 Google Play 帳戶扣除。除非您在目前訂閱期結束前在 Google Play 訂閱中取消，否則訂閱將按每$rate自動續訂。Ember Audio 原始碼採用 GNU AGPL-3.0 授權條款；您的訂閱可解鎖託管雲端 Mixtape 中繼服務。';
  }

  @override
  String get loading => '載入中';

  @override
  String get rssPreferSkipRewindControls => '優先使用快轉/倒退 10 秒控制';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      '在鎖定畫面和媒體中心顯示快轉和倒退 10 秒按鈕，而非上一首和下一首按鈕';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      '播放 Podcast 單集時，在鎖定畫面和媒體中心顯示倒退和快轉 10 秒控制按鈕，取代上一首和下一首。';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => '媒體庫';

  @override
  String get tabMusic => '音樂';

  @override
  String get tabRssFeeds => 'RSS 訂閱';

  @override
  String get navSearch => '搜尋';

  @override
  String get navPlaylists => '播放清單';

  @override
  String get navRemote => '遠端';

  @override
  String get navSettings => '設定';

  @override
  String get nowPlaying => '正在播放';

  @override
  String get play => '播放';

  @override
  String get pause => '暫停';

  @override
  String get skipNext => '下一首';

  @override
  String get skipPrevious => '上一首';

  @override
  String get shuffle => '隨機播放';

  @override
  String get repeat => '重複播放';

  @override
  String get queue => '播放佇列';

  @override
  String get emptyLibrary => '尚無曲目。請匯入媒體或從遠端伺服器下載。';

  @override
  String get importMedia => '匯入媒體';

  @override
  String get scanLibrary => '掃描媒體庫';

  @override
  String get unknownArtist => '未知演出者';

  @override
  String get unknownAlbum => '未知專輯';

  @override
  String get unknownTitle => '未知曲目';

  @override
  String get artists => '演出者';

  @override
  String get albums => '專輯';

  @override
  String get appearsOn => '參與作品';

  @override
  String get songs => '歌曲';

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 位演出者',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張專輯',
    );
    return '$_temp0';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首歌曲',
    );
    return '$_temp0';
  }

  @override
  String get createPlaylist => '建立播放清單';

  @override
  String get generateMoodPlaylist => '產生根據心情的播放清單';

  @override
  String get importRemotePlaylist => '從伺服器匯入';

  @override
  String get selectServer => '選取伺服器';

  @override
  String get noRemotePlaylistsFound => '在此伺服器上找不到播放清單。';

  @override
  String get noRemoteServersConfigured => '尚未設定遠端伺服器。';

  @override
  String get configureServerInRemote => '請在「遠端」標籤頁中新增伺服器以匯入播放清單。';

  @override
  String get importPlaylist => '匯入播放清單';

  @override
  String get importingPlaylist => '正在匯入播放清單...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首曲目',
    );
    return '已匯入播放清單「$name」（$_temp0）';
  }

  @override
  String get selectMood => '選擇心情';

  @override
  String get regeneratePlaylist => '重新產生播放清單';

  @override
  String get renamePlaylist => '重新命名播放清單';

  @override
  String get deletePlaylist => '刪除播放清單';

  @override
  String get playlistName => '播放清單名稱';

  @override
  String get addToPlaylist => '新增至播放清單';

  @override
  String get removeFromPlaylist => '從播放清單移除';

  @override
  String get emptyPlaylist => '此播放清單為空。';

  @override
  String get remoteServers => '遠端伺服器';

  @override
  String get addServer => '新增伺服器';

  @override
  String get serverType => '伺服器類型';

  @override
  String get token => '權標 (Token)';

  @override
  String get editServer => '編輯伺服器';

  @override
  String get host => '主機';

  @override
  String get port => '通訊埠';

  @override
  String get username => '使用者名稱';

  @override
  String get password => '密碼';

  @override
  String get remoteRoot => '遠端根目錄';

  @override
  String get testConnection => '測試連線';

  @override
  String get connectionSuccess => '連線成功';

  @override
  String get connectionFailed => '連線失敗';

  @override
  String get browse => '瀏覽';

  @override
  String get download => '下載';

  @override
  String get downloads => '下載項目';

  @override
  String get cancel => '取消';

  @override
  String get save => '儲存';

  @override
  String get delete => '刪除';

  @override
  String get retry => '重試';

  @override
  String get visualizer => '音樂視覺化';

  @override
  String get visualizerBars => '柱狀圖';

  @override
  String get visualizerWaveform => '波形圖';

  @override
  String get visualizerCircular => '環形';

  @override
  String get visualizerAlbumArtBars => '專輯封面柱狀圖';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get themeSystem => '系統預設';

  @override
  String get language => '語言';

  @override
  String get appearance => '外觀';

  @override
  String get colorScheme => '色彩設定';

  @override
  String get playback => '播放設定';

  @override
  String get playbackSpeed => '播放速度';

  @override
  String get streamingQuality => '串流品質';

  @override
  String get downloadQuality => '下載品質';

  @override
  String get audioQualityLow => '低 (96 kbps)';

  @override
  String get audioQualityMedium => '中 (160 kbps)';

  @override
  String get audioQualityHigh => '高 (320 kbps)';

  @override
  String get audioQualityLossless => '無損';

  @override
  String get errorGeneric => '發生錯誤';

  @override
  String get confirmDelete => '確定要刪除此項目嗎？';

  @override
  String get noServers => '未設定伺服器。';

  @override
  String get downloadQueued => '已加入下載佇列';

  @override
  String get downloadComplete => '下載完成';

  @override
  String get downloadFailed => '下載失敗';

  @override
  String get search => '搜尋';

  @override
  String get tracks => '曲目';

  @override
  String get settings => '設定';

  @override
  String get resumePlayback => '恢復播放';

  @override
  String get crossfade => '淡入淡出';

  @override
  String get normalizeVolume => '音量標準化';

  @override
  String get normalizeVolumeSubtitle => '為所有曲目設定相同的音量級別';

  @override
  String get volumeLevel => '音量級別';

  @override
  String get volumeLevelQuiet => '柔和 (-19 LUFS)';

  @override
  String get volumeLevelQuietDesc => '最大動態範圍；適合安靜環境';

  @override
  String get volumeLevelNormal => '標準 (-14 LUFS)';

  @override
  String get volumeLevelNormalDesc => '標準；動態範圍與音量均衡';

  @override
  String get volumeLevelLoud => '大聲 (-11 LUFS)';

  @override
  String get volumeLevelLoudDesc => '較高音量配備峰值限制器；適合吵雜環境';

  @override
  String get autoRegenerateMoodPlaylists => '自動重新產生心情播放清單';

  @override
  String get downloadOverWifiOnly => '僅限 Wi-Fi 下載';

  @override
  String get downloadOverWifiOnlyDesc => '僅在連線至 Wi-Fi 時執行背景下載與更新檢查';

  @override
  String get downloadNotifications => '下載通知';

  @override
  String get downloadNotificationsDesc => '在應用程式外顯示下載進度';

  @override
  String get downloadNotificationStyle => '下載進度顯示方式';

  @override
  String get downloadNotificationStyleDesc => '選擇在應用程式外顯示下載進度的方式';

  @override
  String get downloadNotificationStyleNotifications => '通知';

  @override
  String get downloadNotificationStyleLiveActivities => '即時動態';

  @override
  String get maxConcurrentDownloads => '同時下載數量限制';

  @override
  String get hideIncompatibleFiles => '隱藏不相容的檔案';

  @override
  String get hideIncompatibleFilesSubtitle => '在遠端瀏覽器中過濾應用程式無法播放的檔案';

  @override
  String get incompatibleFile => '不相容的檔案';

  @override
  String get libraryAndPerformance => '媒體庫與效能';

  @override
  String get regenerateArtworkThumbnails => '重新產生封面縮圖';

  @override
  String get regenerateThumbnailsSubtitle =>
      '為所有曲目產生最佳化的小 (128x128)、中 (512x512) 與大 (2048x2048) 縮圖';

  @override
  String get regeneratingThumbnails => '正在背景重新產生封面縮圖...';

  @override
  String regeneratedThumbnailsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已為 $count 首曲目重新產生縮圖',
    );
    return '$_temp0';
  }

  @override
  String downloadingTab(int count) {
    return '下載中 ($count)';
  }

  @override
  String queuedTab(int count) {
    return '排隊中 ($count)';
  }

  @override
  String completedTab(int count) {
    return '已完成 ($count)';
  }

  @override
  String get clearDownloadCache => '清除下載快取';

  @override
  String get clearDownloadCacheSubtitle => '從資料庫刪除所有已完成的下載紀錄';

  @override
  String get downloadCacheCleared => '已清除下載快取';

  @override
  String queuedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 首曲目加入佇列',
    );
    return '$_temp0';
  }

  @override
  String get deleteTracks => '刪除曲目';

  @override
  String confirmDeleteTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '確定要從磁碟永久刪除這 $count 首曲目嗎？',
    );
    return '$_temp0';
  }

  @override
  String get editTags => '編輯標籤';

  @override
  String get musicBrainzInfo => 'MusicBrainz 資訊';

  @override
  String get toggleFilter => '切换过滤器';

  @override
  String get searchSongHint => '搜尋歌曲...';

  @override
  String get genres => '流派';

  @override
  String get noTracksMatchFilter => '沒有符合篩選條件的曲目';

  @override
  String discNumber(int number) {
    return '光碟 $number';
  }

  @override
  String get options => '选项';

  @override
  String get trackInfo => '曲目資訊';

  @override
  String get musicBrainzEnterArtistAlbum => '請輸入演出者與專輯名稱，以便從 MusicBrainz 自動填入。';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return '在 MusicBrainz 找不到「$artist - $album」的發行資訊。';
  }

  @override
  String get selectRelease => '選擇發行版本';

  @override
  String tracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首曲目',
    );
    return '$_temp0';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return '在 MusicBrainz 找不到「$artist - $album」的曲目資訊。';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已從 MusicBrainz 自動填入中繼資料（比對到 $count 首曲目）',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzConnectionError => '無法連線至 MusicBrainz，請檢查網路連線。';

  @override
  String musicBrainzFetchFailed(String error) {
    return '取得 MusicBrainz 資料失敗：$error';
  }

  @override
  String get editTrackTags => '編輯曲目標籤';

  @override
  String editTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '編輯標籤（$count 首曲目）',
    );
    return '$_temp0';
  }

  @override
  String get autoFill => '自動填入';

  @override
  String get title => '標題';

  @override
  String get titleCannotBeEditedMulti => '無法同時編輯多首曲目的標題';

  @override
  String get artist => '演出者';

  @override
  String get album => '專輯';

  @override
  String get trackNumberLabel => '音軌編號';

  @override
  String get notApplicableMultiSelect => '複選時不適用';

  @override
  String get discNumberLabel => '光碟編號';

  @override
  String get genre => '流派';

  @override
  String get explicitContent => '含有成人內容 (Explicit)';

  @override
  String updatedTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已更新 $count 首曲目的標籤',
    );
    return '$_temp0';
  }

  @override
  String get addToQueue => '新增至佇列';

  @override
  String get failedToRecognizeFileFormat => '無法識別檔案格式';

  @override
  String addedToQueue(String title) {
    return '已將「$title」新增至佇列';
  }

  @override
  String get hide => '隱藏';

  @override
  String trackHidden(String title) {
    return '已隱藏「$title」';
  }

  @override
  String get reorder => '重新排序';

  @override
  String get goToAlbum => '前往專輯';

  @override
  String get goToArtist => '前往演出者';

  @override
  String get saveToLibrary => '儲存至媒體庫';

  @override
  String get close => '關閉';

  @override
  String countryLabel(String country) {
    return '國家/地區：$country';
  }

  @override
  String get noMusicBrainzData => '找不到 MusicBrainz 資料。';

  @override
  String get artistInfo => '演出者資訊';

  @override
  String get albumInfo => '專輯資訊';

  @override
  String lengthLabel(String length) {
    return '長度：$length';
  }

  @override
  String releasedLabel(String date) {
    return '發行日期：$date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 個檔案加入下載佇列',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => '中斷連線';

  @override
  String get confirmDisconnectServer => '確定要與此遠端伺服器中斷連線嗎？';

  @override
  String get filePickerTimeout => '選擇檔案逾時或無法存取檔案。請確認檔案已儲存在裝置的本機路徑。';

  @override
  String get filePickerInaccessible => '無法存取所選檔案。請確認檔案已儲存在裝置的本機路徑。';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在匯入 $count 個檔案（已跳過 $skipped 個無法存取的檔案）',
    );
    return '$_temp0';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在匯入 $count 個檔案...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return '檔案選擇器錯誤：$error';
  }

  @override
  String get importingMusic => '正在匯入音樂';

  @override
  String selectedCount(int count) {
    return '已選擇 $count 項';
  }

  @override
  String get deselectAll => '取消全選';

  @override
  String get selectAll => '全選';

  @override
  String get trash => '垃圾桶';

  @override
  String get queueIsEmpty => '播放佇列為空';

  @override
  String get playNext => '下一首播放';

  @override
  String playingNextTrack(String title) {
    return '下一首播放：$title';
  }

  @override
  String get uploadImage => '上傳圖片';

  @override
  String get removeImage => '移除圖片';

  @override
  String get playlistImageUploaded => '成功上傳播放清單圖片';

  @override
  String failedToUploadImage(String error) {
    return '上傳圖片失敗：$error';
  }

  @override
  String get playlistImageRemoved => '已移除播放清單圖片';

  @override
  String failedToRemoveImage(String error) {
    return '移除圖片失敗：$error';
  }

  @override
  String get coverImage => '封面圖片';

  @override
  String get remove => '移除';

  @override
  String get containerBgImage => '容器背景圖片';

  @override
  String get reorderPlaylist => '調整播放清單順序';

  @override
  String get noTracksInPlaylist => '播放清單內沒有曲目';

  @override
  String addedTracksToPlaylist(int count, String name) {
    return '已將 $count 首曲目新增至「$name」';
  }

  @override
  String get noActiveDownloads => '沒有進行中的下載';

  @override
  String get noQueuedDownloads => '沒有排隊中的下載';

  @override
  String get waitingInQueue => '正在佇列中等待...';

  @override
  String get noCompletedDownloads => '沒有已完成的下載';

  @override
  String get completedTapToPlay => '已完成 · 輕觸播放';

  @override
  String playingFile(String fileName) {
    return '正在播放 $fileName';
  }

  @override
  String get songFileNotFound => '媒體庫中找不到歌曲檔案';

  @override
  String get importingMedia => '正在匯入媒體...';

  @override
  String get importFiles => '匯入檔案';

  @override
  String queuedTracks(int count) {
    return '已將 $count 首曲目加入佇列';
  }

  @override
  String trashedTracks(int count) {
    return '已將 $count 首曲目移至垃圾桶';
  }

  @override
  String deletedTracksFromDisk(int count) {
    return '已從磁碟刪除 $count 首曲目';
  }

  @override
  String get searchArtistHint => '搜尋演出者...';

  @override
  String get noArtistsMatchFilter => '沒有符合篩選條件的演出者';

  @override
  String get noAlbumsMatchFilter => '沒有符合篩選條件的專輯';

  @override
  String get editArtistInfo => '編輯演出者資訊';

  @override
  String get biography => '個人簡介';

  @override
  String get profilePicture => '個人照片';

  @override
  String get change => '變更';

  @override
  String get setCover => '设置封面';

  @override
  String get setBackground => '设置背景';

  @override
  String get suggestedBandcampSquare => '建議的 Bandcamp 照片（正方形優先）';

  @override
  String get suggestedBandcampRect => '建議的 Bandcamp 照片（長方形優先）';

  @override
  String get suggestedPhotos => '推薦相片';

  @override
  String artistImageUploaded(String artist) {
    return '已成功為 $artist 上傳圖片';
  }

  @override
  String artistImageRemoved(String artist) {
    return '已移除 $artist 的圖片';
  }

  @override
  String get queueArtist => '將演出者的所有曲目新增至佇列';

  @override
  String get uploadArtistImage => '上傳演出者圖片';

  @override
  String get removeArtistImage => '移除演出者圖片';

  @override
  String get changeLinkedWebsite => '變更連結網站';

  @override
  String get linkArtistWebsite => '連結演出者網站';

  @override
  String get refreshArtistInfo => '重新整理演出者資訊';

  @override
  String get select => '選擇';

  @override
  String get trashTracks => '將曲目移至垃圾桶';

  @override
  String linkArtistTitle(String artist) {
    return '連結 $artist';
  }

  @override
  String get linkArtistPrompt =>
      '請輸入 MusicBrainz URL/MBID 或 Bandcamp URL 以連結此演出者：';

  @override
  String get urlOrMbidLabel => 'URL 或 MBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... 或 MBID 或 Bandcamp URL';

  @override
  String get linkingArtistInfo => '正在連結並擷取演出者資訊...';

  @override
  String errorLinkingArtist(String error) {
    return '連結演出者時出錯：$error';
  }

  @override
  String get successfullyLinkedArtist => '成功連結演出者';

  @override
  String get link => '連結';

  @override
  String get refreshingArtistInfo => '正在重新整理演出者資訊...';

  @override
  String errorRefreshingArtist(String error) {
    return '重新整理演出者資訊時出錯：$error';
  }

  @override
  String get successfullyRefreshedArtist => '成功重新整理演出者資訊';

  @override
  String get importCompleted => '順利完成匯入';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首曲目',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · 下載中';
  }

  @override
  String get newestAdded => '最新新增';

  @override
  String get oldestAdded => '最舊新增';

  @override
  String get sortPlaylist => '排序播放清單';

  @override
  String votes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 票',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzReturnedMultipleGenres =>
      'MusicBrainz 回傳了多個流派。請為曲目標籤選擇主要流派：';

  @override
  String get apply => '套用';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張封面圖',
    );
    return '$_temp0';
  }

  @override
  String get allTags => '所有標籤';

  @override
  String get addTag => '新增標籤';

  @override
  String get tagName => '標籤名稱';

  @override
  String get tagHint => '例如：COMMENT';

  @override
  String get value => '值';

  @override
  String get savedLocally => '已儲存至裝置';

  @override
  String get remoteLocation => '儲存於遠端伺服器';

  @override
  String get addToLibrary => '加入資料庫';

  @override
  String get addedToLibrary => '已加入資料庫';

  @override
  String get queued => '排隊中';

  @override
  String get noDownloads => '暫無下載';

  @override
  String get currentDirectory => '目前目錄';

  @override
  String get crashReporting => '崩溃报告';

  @override
  String get crashReportingSubtitle => '发送匿名崩溃报告以帮助修复应用问题。不会记录用户身份。';

  @override
  String get crashReportingDialogMessage =>
      '出现问题时通过分享匿名崩溃报告帮助我们改进 Ember Audio。不会记录个人数据。';

  @override
  String get decline => '拒绝';

  @override
  String get accept => '接受';

  @override
  String get cropPositionProfilePicture => '调整头像位置';

  @override
  String get cropPositionImage => '调整图片位置';

  @override
  String get cropPositionContainerBackground => '调整背景位置';

  @override
  String get customTag => '自定义标签';

  @override
  String get removeTag => '移除标签';

  @override
  String get playlistDescription => '描述';

  @override
  String get statusRunning => '运行中';

  @override
  String get statusQueued => '已排队';

  @override
  String get statusFailed => '失败';

  @override
  String get statusCompleted => '已完成';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => '色彩模式';

  @override
  String get layoutMode => '布局模式';

  @override
  String get layoutList => '列表布局';

  @override
  String get layoutTile => '平铺布局';

  @override
  String get density => '显示密度';

  @override
  String get densitySpacious => '宽松';

  @override
  String get densitySpaciousSubtitle => '元素间距较大。适合大屏幕。';

  @override
  String get densityNormal => '标准';

  @override
  String get densityNormalSubtitle => '标准间距，清晰易读。适合中等屏幕。';

  @override
  String get densityCompact => '紧凑';

  @override
  String get densityCompactSubtitle => '元素间距极小，列表中不显示封面。适合小屏幕。';

  @override
  String get privacyAndDiagnostics => '隐私与诊断';

  @override
  String get welcomeBack => '欢迎回来。';

  @override
  String get splashWarmingUp => '正在加载，请稍候...';

  @override
  String get highQualityAudio => '高质量音频';

  @override
  String get errorUnexpected => '意外错误';

  @override
  String get errorDatabase => '数据库错误';

  @override
  String get errorFile => '文件错误';

  @override
  String get errorNetwork => '网络错误';

  @override
  String get errorRemote => '遠端錯誤';

  @override
  String get errorPlayback => '播放错误';

  @override
  String get errorValidation => '验证错误';

  @override
  String get errorNotFound => '未找到';

  @override
  String get sort => '排序';

  @override
  String get privacyPolicyTitle => '隱私權政策與資料權利';

  @override
  String get privacyPolicySubtitle => '檢視 GDPR、CCPA 說明及離線資料權利';

  @override
  String get privacyPolicyOfflineTitle => '您的隱私與離線優先設計';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audio 是一款離線優先的音樂播放器。您的媒體庫、播放次數、播放清單和設定均儲存在本機裝置的加密 SQLite 資料庫中。';

  @override
  String get privacyPolicyGdprTitle => 'GDPR 與 CCPA 合規性';

  @override
  String get privacyPolicyGdprBody =>
      '• 資料所有權：我們不會出售、出租或變現任何使用者資料。\n• 遙測與崩潰日誌：透過 Firebase Crashlytics 傳送崩潰報告完全遵循自願原則。您可隨時在「設定 > 隱私權與診斷」中變更此選項。\n• 刪除權：清除本機應用程式資料會立即從您的裝置中刪除儲存的媒體檔案和快取資料，而在設定中使用「清除下載快取」會從資料庫刪除已下載的檔案紀錄。';

  @override
  String get privacyPolicySafeHarborTitle => '著作權安全港與遠端同步條款';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audio 是一款用戶端媒體播放器工具。遠端連線功能（SFTP、Subsonic、Plex）專為串流和管理您的個人家庭伺服器（NAS）及合法取得的媒體庫而設計。Ember Audio 不託管、索引或分發受著作權保護的內容。';

  @override
  String get privacyPolicyThirdPartyTitle => '第三方服務與中繼資料';

  @override
  String get privacyPolicyThirdPartyBody =>
      '演出者和專輯中繼資料查詢透過授權的公開 REST API（MusicBrainz 和 Cover Art Archive）處理。MetaBrainz Foundation 商標和開放中繼資料均在 CC0 / Creative Commons 授權條款下予以署名。';

  @override
  String get aboutAndLegalTitle => '關於 Ember 與商標';

  @override
  String get aboutAndLegalSubtitle => '資料來源署名、商標聲明及開源授權條款';

  @override
  String get aboutMetadataCreditsTitle => '音樂中繼資料與資料來源';

  @override
  String get aboutMetadataCreditsBody =>
      '演出者、專輯和曲目中繼資料由 MusicBrainz / MetaBrainz Foundation 根據 Creative Commons CC0 授權條款提供。';

  @override
  String get aboutTrademarkNoticesTitle => '商標聲明';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlay 是 Apple Inc. 在美國和其他國家/地區註冊的商標。\n• Android Auto 是 Google LLC 的商標。\n• MusicBrainz 和 MetaBrainz 是 MetaBrainz Foundation Inc. 的註冊商標。\n• FFmpeg 是 FFmpeg 專案創始人 Fabrice Bellard 的商標。';

  @override
  String get openSourceLicenses => '開源授權條款';

  @override
  String get remoteServerNotice =>
      '注意：遠端連線（SFTP、Subsonic、Plex）僅適用於從您的個人家庭伺服器（NAS）及授權媒體庫串流播放。';

  @override
  String get importTracksPromptTitle => '將曲目匯入資料庫？';

  @override
  String get importTracksPromptBody => '是否將在此遠端伺服器上找到的所有曲目匯入到您的資料庫中？';

  @override
  String get importTracksButton => '匯入曲目';

  @override
  String get importTracksNotNow => '暫不';

  @override
  String get importFoundTracks => '匯入找到的曲目';

  @override
  String tracksImportedSuccess(int count) {
    return '已成功匯入 $count 首曲目';
  }

  @override
  String get remoteImports => '匯入';

  @override
  String get noImports => '暫無匯入紀錄';

  @override
  String get clearImportHistory => '清除已完成的匯入';

  @override
  String importProgress(int processed, int total) {
    return '已匯入 $processed / $total 首曲目';
  }

  @override
  String get importingServer => '正在建立伺服器索引...';

  @override
  String importErrors(int count) {
    return '$count 個錯誤';
  }

  @override
  String get viewImportProgress => '檢視進度';

  @override
  String importStarted(String serverName) {
    return '已開始匯入 $serverName';
  }

  @override
  String get resumeImport => '復原匯入';

  @override
  String get importCancelled => '匯入已取消';

  @override
  String get skippingExistingTracks => '正在跳過已匯入的曲目...';

  @override
  String get unsubscribePodcast => '取消訂閱播客';

  @override
  String confirmUnsubscribePodcast(String title) {
    return '確定要取消訂閱「$title」嗎？';
  }

  @override
  String get unsubscribe => '取消訂閱';

  @override
  String get deleteDownload => '刪除下載';

  @override
  String get markAsPlayed => '標記為已播放';

  @override
  String get unhide => '取消隱藏';

  @override
  String get unsubscribeRssFeed => '取消訂閱RSS來源';

  @override
  String get sortEpisodes => '排序劇集';

  @override
  String get sortNewestFirst => '最新優先';

  @override
  String get sortOldestFirst => '最早優先';

  @override
  String get noEpisodesInFeed => '在此RSS來源中未找到任何劇集。';

  @override
  String get addRssPodcastFeed => '新增RSS播客來源';

  @override
  String get enterRssFeedUrlDescription => '輸入RSS來源URL以訂閱播客頻道：';

  @override
  String get feedUrl => '來源URL';

  @override
  String get orPickPopularFeed => '或選取熱門來源：';

  @override
  String get subscribe => '訂閱';

  @override
  String get playLatestEpisode => '播放最新單集';

  @override
  String get addRssFeed => '新增RSS來源';

  @override
  String get noRssFeedsSubscribed => '未訂閱任何RSS來源';

  @override
  String get subscribeRssFeedsDescription => '訂閱播客RSS來源以直接在Ember Audio中串流播放劇集。';

  @override
  String get subscribedPodcasts => '已訂閱播客';

  @override
  String subscribedPodcastsCount(int count) {
    return '已訂閱播客 ($count)';
  }

  @override
  String get refreshAllFeeds => '重新整理所有來源';

  @override
  String get podcast => '播客';

  @override
  String episodeCount(int count) {
    return '$count 集';
  }

  @override
  String get episodes => '劇集';

  @override
  String get rssCheckNewEpisodes => '在背景檢查新劇集';

  @override
  String get rssCheckNewEpisodesDesc => '在背景定期檢查已訂閱來源的新劇集';

  @override
  String get rssCheckFrequency => '檢查頻率';

  @override
  String get rssCheckFrequencyDesc => '在背景檢查新單集的頻率';

  @override
  String get rssInterval15Min => '15分鐘';

  @override
  String get rssInterval30Min => '30分鐘';

  @override
  String get rssInterval1Hour => '1小時';

  @override
  String get rssInterval4Hours => '4小時';

  @override
  String get rssInterval6Hours => '6小時';

  @override
  String get rssInterval12Hours => '12小時';

  @override
  String get rssIntervalOncePerDay => '每天一次';

  @override
  String get rssShowNotification => '顯示新劇集通知';

  @override
  String get rssShowNotificationDesc => '在已訂閱來源發布新劇集時發送通知';

  @override
  String get rssAutoDownload => '自動下載新劇集';

  @override
  String get rssAutoDownloadDesc => '在已訂閱來源發現新劇集時下載音訊檔案';

  @override
  String get deleteCompletedPodcastDownloads => '刪除已播放完畢的播客劇集';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      '播放完畢後從裝置中刪除本機音訊檔案；劇集仍保留在來源中以供串流播放。';

  @override
  String get lyrics => '歌詞';

  @override
  String get lyricsSynced => '同步';

  @override
  String get lyricsUnsynced => '未同步';

  @override
  String get noLyricsFound => '未找到歌詞';

  @override
  String get selectLrcFile => '選取 .lrc 檔案';

  @override
  String get backToPlayer => '返回播放器';

  @override
  String get setLyricsManually => '手動設定歌詞';

  @override
  String get setLyricsFile => '設定歌詞檔案（同步/未同步 *.lrc）';

  @override
  String get lyricsFileLoadedSuccess => '歌詞檔案載入成功';

  @override
  String failedToLoadLyrics(String error) {
    return '載入歌詞失敗：$error';
  }

  @override
  String get assignLyricsToTrack => '為曲目分配歌詞';

  @override
  String get searchTracksHint => '搜尋曲目...';

  @override
  String lyricsAssignedToTrack(String title) {
    return '歌詞已分配至「$title」';
  }

  @override
  String failedToAssignLyrics(String error) {
    return '分配歌詞失敗：$error';
  }

  @override
  String failedToLoadTracks(String error) {
    return '載入曲目失敗：$error';
  }

  @override
  String get unexpectedErrorOccurred => '發生非預期錯誤';

  @override
  String get lyricsSavedSuccess => '歌詞儲存成功';

  @override
  String failedToSaveLyrics(String error) {
    return '儲存歌詞失敗：$error';
  }

  @override
  String editLyricsTitle(String title) {
    return '編輯歌詞 - $title';
  }

  @override
  String get addLyricLine => '新增歌詞行';

  @override
  String get saveLyrics => '儲存歌詞';

  @override
  String get setCurrentScrubberTime => '設定目前播放進度時間';

  @override
  String get lyricLineTextHint => '歌詞行文字...';

  @override
  String get deleteLine => '刪除行';

  @override
  String get notAvailableOffline => '離線無法使用';

  @override
  String trackCount(int count) {
    return '$count 首曲目';
  }

  @override
  String get selectTrackToAssignLyrics => '選取要分配此歌詞的曲目';

  @override
  String get justNow => '剛剛';

  @override
  String minutesAgo(int count) {
    return '$count分鐘前';
  }

  @override
  String hoursAgo(int count) {
    return '$count小時前';
  }

  @override
  String get yesterday => '昨天';

  @override
  String get offloadUnusedDownloads => '卸載未使用的下載內容';

  @override
  String get offloadUnusedDownloadsSubtitle => '若長時間未收聽，自動卸載已下載的曲目和播客';

  @override
  String get libraryGrouping => '音樂庫分組';

  @override
  String get libraryGroupingSubtitle => '在音樂庫中按曲目演出者或專輯演出者對演出者進行分組';

  @override
  String get libraryGroupArtist => '演出者';

  @override
  String get libraryGroupAlbumArtist => '專輯演出者';

  @override
  String get offloadNever => '從不';

  @override
  String get offload1Week => '1 週';

  @override
  String get offload1Month => '1 個月';

  @override
  String get offload6Months => '6 個月';

  @override
  String get offload1Year => '1 年以上';

  @override
  String get viewTrash => '查看垃圾桶';

  @override
  String get viewTrashSubtitle => '查看並管理已標記刪除的曲目';

  @override
  String get restore => '復原';

  @override
  String get restoreTracks => '復原曲目';

  @override
  String restoredTracks(int count) {
    return '已復原 $count 首曲目';
  }

  @override
  String get deletePermanently => '永久刪除';

  @override
  String get trashEmpty => '垃圾桶是空的';

  @override
  String get trashEmptySubtitle => '移至垃圾桶的曲目將在此保留7天，之後將被永久刪除';

  @override
  String trashDaysRemaining(int count) {
    return '剩餘 $count 天後永久刪除';
  }

  @override
  String trashHoursRemaining(int count) {
    return '剩餘 $count 小時後永久刪除';
  }

  @override
  String trashMinutesRemaining(int count) {
    return '剩餘 $count 分鐘後永久刪除';
  }

  @override
  String get trashDeletingSoon => '即將刪除';

  @override
  String get showcaseSkip => '略過';

  @override
  String get showcaseNext => '下一步';

  @override
  String get showcaseLibraryTabsDesc => '在曲目、專輯、演出者和曲風檢視之間切換。';

  @override
  String get showcaseFilterDesc => '依專輯名稱、演出者或標籤篩選音樂庫。';

  @override
  String get showcaseLibraryMixtapeDesc => '發起或加入共同音樂帶工作階段，與朋友同步播放音樂。';

  @override
  String get showcaseImportMediaDesc => '掃描裝置資料夾或遠端伺服器以新增音訊曲目。';

  @override
  String get showcaseSearchDesc => '在整個音樂收藏中搜尋曲目、專輯和演出者。';

  @override
  String get showcaseArtistHeaderDesc => '播放演出者的所有歌曲、隨機播放音樂作品或編輯演出者詳細資訊。';

  @override
  String get showcaseArtistAlbumsFilterDesc => '快速篩選該演出者的專輯清單。';

  @override
  String get showcaseAlbumHeaderDesc => '播放專輯內所有曲目、隨機播放或編輯詮釋資料標籤。';

  @override
  String get showcaseAlbumTracksFilterDesc => '快速篩選此專輯內的曲目。';

  @override
  String get showcaseTrashDesc => '選取垃圾桶中的曲目以復原回音樂庫或永久刪除。';

  @override
  String get showcasePlaylistsAddDesc => '建立標準播放清單或由 AI 產生的心情智慧播放清單。';

  @override
  String get showcasePlaylistHeaderDesc => '播放、隨機播放、重新命名或匯出播放清單。';

  @override
  String get showcasePlaylistFilterDesc => '在此播放清單中搜尋曲目並調整播放順序。';

  @override
  String get showcaseNowPlayingScrubberDesc => '拖曳進度列以調整播放位置並檢視時間進度。';

  @override
  String get showcaseNowPlayingControlsDesc => '控制播放、暫停、切換曲目及切換隨機或重複播放模式。';

  @override
  String get showcaseNowPlayingQueueDesc => '開啟播放佇列以檢視、調整及管理待播曲目。';

  @override
  String get showcaseNowPlayingLyricsDesc => '切換歌曲同步歌詞檢視或查看 Podcast 單集說明。';

  @override
  String get showcaseNowPlayingSleepTimerDesc => '設定睡眠定時器，在指定時間後或曲目結束時暫停播放。';

  @override
  String get showcaseLrcTrackPickerDesc => '搜尋音樂庫曲目以連結此 LRC 歌詞檔案。';

  @override
  String get showcaseLyricsSaveDesc => '將同步的 LRC 時間戳記儲存至音訊標籤或檔案。';

  @override
  String get showcaseLyricsWaveformDesc => '滑動音訊波形以精確微調時間戳記位置。';

  @override
  String get showcaseLyricsLinesDesc => '輕觸歌詞行即可隨音訊即時同步歌詞。';

  @override
  String get showcaseRemoteAddServerDesc =>
      '新增 WebDAV、Subsonic 或 Plex 遠端串流伺服器。';

  @override
  String get showcaseRemoteServersDesc => '瀏覽遠端音樂庫、線上串流音訊或下載曲目以供離線收聽。';

  @override
  String get showcaseRemoteServerTypeDesc =>
      '選取伺服器通訊協定：用於 SSH 直接檔案存取的 SFTP、Subsonic 或 Plex。';

  @override
  String get showcaseRemoteBrowsePathDesc => '目前遠端目錄路徑與伺服器名稱。';

  @override
  String get showcaseRemoteBrowseActionsDesc => '將遠端音訊檔案匯入音樂庫或檢視進行中的下載。';

  @override
  String get showcaseRemoteDownloadsDesc => '監控進行中、排隊中、失敗及已完成的下載任務。';

  @override
  String get showcaseRemoteImportsDesc => '追蹤背景音樂庫同步、詮釋資料擷取與遠端曲目索引進度。';

  @override
  String get showcaseRssFeedHeaderDesc => '檢視 Podcast 詳細資訊、播放最新單集或重新整理訂閱摘要。';

  @override
  String get showcaseRssFeedSearchDesc => '搜尋單集標題並依發布日期排序。';

  @override
  String get showcaseAppearanceThemeDesc => '在跟隨系統、淺色模式與深色模式之間選擇。';

  @override
  String get showcaseAppearanceLayoutDesc => '在精簡清單檢視與豐富媒體圖塊網格之間切換。';

  @override
  String get showcaseColorSchemeDesc => '選取 Ember Audio 全域按鈕、滑桿與強調醒目的主題色調。';

  @override
  String get showcaseVisualizerStyleDesc => '選取音訊視覺效果樣式：長條圖、波形圖、環形頻譜或封面圖條。';

  @override
  String get showcasePlaybackQualityDesc => '設定遠端串流播放的預設音訊位元速率與品質。';

  @override
  String get showcasePlaybackBehaviorDesc => '啟用接續播放與曲目間淡入淡出無縫切換效果。';

  @override
  String get showcaseDownloadsQualityDesc => '選取用於離線儲存的音訊格式與下載音質。';

  @override
  String get showcaseDownloadsConcurrencyDesc => '限制同時下載任務數以平衡網路頻寬與電池消耗。';

  @override
  String get showcaseRssAutoCheckDesc => '在背景自動檢查已訂閱 Podcast 頻道的最新單集。';

  @override
  String get showcaseRssAutoDownloadDesc => '新單集發布時自動下載至本機儲存空間。';

  @override
  String get showcaseOffloadDownloadsDesc => '自動卸載長期未收聽的下載內容以釋放本機儲存空間。';

  @override
  String get showcaseTrashBinDesc => '管理已刪除曲目、復原歌曲或永久清空垃圾桶。';

  @override
  String get showcaseCrashReportingDesc => '開啟或關閉匿名錯誤遙測與當機診斷報告。';

  @override
  String get showcaseMixtapeHostDesc => '主持共同收聽工作階段，向好友廣播音樂並即時同步播放。';

  @override
  String get showcaseMixtapeJoinDesc => '透過6位數 PIN 碼或掃描 QR 碼加入音樂帶工作階段，即時一起收聽。';

  @override
  String get showcaseEqualizerEnableDesc => '啟用或停用自訂等化器與 DSP 音效處理。';

  @override
  String get showcaseEqualizerPresetsDesc => '從低音強化、人聲或搖滾等調音預設中選擇，或儲存自訂預設。';

  @override
  String get showcaseEqualizerBandsDesc => '微調各頻段滑桿，打造符合個人喜好的絕佳音質。';

  @override
  String get showcaseScrobblingLastFmDesc => '連結你的 Last.fm 帳戶，自動記錄收聽曲目並同步歷史紀錄。';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      '輸入 ListenBrainz 使用者權杖，發布公開收聽資料並發掘音樂洞察。';

  @override
  String get showcaseNowPlayingSpeedDesc => '在 0.5 倍至 2.0 倍之間自訂音訊播放速度。';

  @override
  String get showcaseAppearanceDensityDesc => '設定清單與控制項的資訊密度與視覺間距。';

  @override
  String get showcasePlaybackCrossfadeDesc => '啟用順暢的淡入淡出疊播，讓歌曲銜接更自然。';

  @override
  String get showcasePlaybackNormalizeDesc => '自動平衡音量大小，防止不同專輯之間音量落差過大。';

  @override
  String get showcasePlaybackMoodPlaylistDesc => '隨著聆聽喜好的改變，自動重新產生動態心情播放清單。';

  @override
  String get showcasePlaybackOfflineOnlyDesc => '未連線至 Wi-Fi 時，限制僅播放本機已下載的曲目。';

  @override
  String get showcasePlaybackEqualizerDesc => '開啟圖形等化器，設定頻率、聲音預設與重低音強化。';

  @override
  String get showcaseDownloadsWifiOnlyDesc =>
      '僅允許在 Wi-Fi 連線下進行下載與更新檢查，節省行動數據流量。';

  @override
  String get showcaseDownloadsNotificationsDesc => '透過系統通知或即時動態掌握下載進度。';

  @override
  String get showcaseDownloadsIncompatibleDesc => '瀏覽伺服器時自動隱藏播放器不支援的媒體檔案。';

  @override
  String get showcaseDownloadsDeleteCompletedDesc =>
      'Podcast 單集播放完畢後自動刪除已下載的音訊檔案。';

  @override
  String get showcaseDownloadsClearCacheDesc => '清除快取與已完成的音訊下載，釋放裝置儲存空間。';

  @override
  String get showcaseRssFrequencyDesc => '選擇應用程式檢查 Podcast 摘要新單集的頻率。';

  @override
  String get showcaseRssNotificationDesc => '在新 Podcast 單集發布時接收系統推播通知。';

  @override
  String get showcaseLibraryGroupingDesc => '選擇主要依曲目演出者還是專輯演出者對音樂庫進行分組。';

  @override
  String get showcaseRegenerateThumbnailsDesc => '重新產生所有快取的專輯封面縮圖，提升音樂庫載入效能。';

  @override
  String get showcasePrivacyPolicyDesc => '查閱透明的隱私權政策與資料安全保護說明。';

  @override
  String get showcaseTermsOfUseDesc => '檢視 Apple 標準使用者授權合約（EULA）及法律條款。';

  @override
  String get showcaseAboutLegalDesc => '檢視應用程式版本詳情、開放原始碼授權及法律聲明。';

  @override
  String get showcaseExportDiagnosticsDesc => '產生並匯出診斷記錄與裝置狀態，協助進行疑難排解。';

  @override
  String get showcaseResetToursDesc => '重設所有新手導覽教學，隨時重新體驗功能導覽。';

  @override
  String get showcaseScrobblePrefsDesc =>
      '管理 Podcast 記錄偏好設定，並限制僅在 Wi-Fi 連線時同步記錄。';

  @override
  String get showcaseScrobbleQueueDesc => '檢視等待同步的離線記錄佇列，並立即手動傳送至伺服器。';

  @override
  String get showcaseEqualizerToneDesc => '使用專屬滑桿強化低音或提升高音清晰度。';

  @override
  String get showcaseMiniPlayerFavoriteDesc => '點按愛心圖示，快速將此曲目加入我的最愛或從中移除。';

  @override
  String get showcaseAlbumFavoriteDesc => '點按愛心圖示，快速將此專輯加入我的最愛或從中移除。';

  @override
  String get resetFeatureTours => '重設功能導覽';

  @override
  String get resetFeatureToursSubtitle => '在所有頁面重新啟用功能導覽引導';

  @override
  String get featureToursResetSuccess => '功能導覽已重設，將會在各頁面重新顯示。';

  @override
  String get pauseEpisode => '暫停單集';

  @override
  String noEpisodesMatching(String query) {
    return '找不到符合 \"$query\" 的單集';
  }

  @override
  String podcastEpisodeCount(int count) {
    return '$count 個單集';
  }

  @override
  String get pullDownToRefreshFeed => '下拉重新整理訂閱源';

  @override
  String get episodeDescription => '劇集簡介';

  @override
  String get noDescriptionAvailable => '此劇集暫無簡介。';

  @override
  String get enableNotifications => '開啟通知';

  @override
  String get disableNotifications => '關閉通知';

  @override
  String get enableAutoDownload => '開啟自動下載';

  @override
  String get disableAutoDownload => '關閉自動下載';

  @override
  String get viewDescription => '查看描述';

  @override
  String get viewDownloaded => '查看已下載';

  @override
  String get viewAll => '查看全部';

  @override
  String get downloaded => '已下載';

  @override
  String get noDownloadedEpisodes => '沒有已下載的單集';

  @override
  String get proUnlockedTitle => '🔥 歡迎使用 Ember Pro！Cloud Mixtapes 已解鎖。';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated => '所有高級功能現已解鎖。透過雲中繼與好友一起即興合奏吧！';

  @override
  String get proPaywallHeadline => '隨時隨地\n發起 Cloud Mixtapes';

  @override
  String get proPaywallSubheadline => '跨 Wi-Fi 與行動網絡與好友一起聽歌，零設定秒連。';

  @override
  String get proFeatureCrossNetworkRelayTitle => '跨網絡中繼';

  @override
  String get proFeatureCrossNetworkRelayDesc => '訪客只需輸入 6 位房間代碼，即可從任何網絡快速加入。';

  @override
  String get proFeatureSyncPlaybackTitle => '低於 50ms 極速同步播放';

  @override
  String get proFeatureSyncPlaybackDesc =>
      '由 Cloudflare Durable Objects 驅動，點歌排隊與投票零延遲。';

  @override
  String get proFeatureArtworkStreamingTitle => '實時專輯封面串流';

  @override
  String get proFeatureArtworkStreamingDesc => '自動編碼並向訪客高速分發高解析度專輯縮圖。';

  @override
  String get proFeatureUnlimitedFriendsTitle => '不限好友人數';

  @override
  String get proFeatureUnlimitedFriendsDesc => '只需房主開通 Pro，所有受邀好友均可免費加入。';

  @override
  String get proPlanAnnual => '按年訂閱';

  @override
  String get proPlanAnnualBadge => '超值推薦 • 立省 68%';

  @override
  String get proPlanMonthly => '按月訂閱';

  @override
  String get proPlanMonthlyBadge => '立省 30%';

  @override
  String get proPlanWeekly => '按週訂閱';

  @override
  String get proPlanWeeklySubtitle => '隨時取消，靈活自由';

  @override
  String get proConnectingToStore =>
      '正在連接應用商店... (請在 App Store Connect 中設定 StoreKit IAP)';

  @override
  String get proContinueButton => '開通 Ember Pro';

  @override
  String get restorePurchases => '恢復購買';

  @override
  String get notNow => '暫不需要';

  @override
  String get proSubscriptionDisclaimer =>
      '訂閱將自動續訂。您可以隨時在 Apple App Store 或 Google Play 設定中取消。';

  @override
  String get termsOfUseEula => '使用條款 (EULA)';

  @override
  String get cloudRelayServer => '雲端中繼伺服器';

  @override
  String get cloudRelayServerNotice =>
      '官方中繼伺服器 (api.emberaud.io) 需要 Ember Pro 訂閱。如果您複製了代碼庫並在 Cloudflare 或 VPS 上自建了服務，可在此填寫您的自建域名免費使用。';

  @override
  String get customServerDomain => '自訂伺服器域名';

  @override
  String get customServerDomainHint => '例如 mixtape.yourdomain.com';

  @override
  String get resetToDefault => '恢復預設';

  @override
  String get mixtapeSessions => 'Mixtape 派對';

  @override
  String get collaborativeListening => '協作共享聽歌';

  @override
  String get collaborativeListeningSubtitle => '無需註冊帳號，透過雲端或區域網絡 Wi-Fi 一起暢聽音樂。';

  @override
  String get startMixtape => '發起 Mixtape';

  @override
  String get startMixtapeSubtitle => '作為房主主持播放，讓好友一起點歌和點讚投票';

  @override
  String get hostDisplayName => '房主暱稱';

  @override
  String get hostDisplayNameHint => '例如 Alex';

  @override
  String get cloud => '雲端';

  @override
  String get selfHostedBadge => '自建伺服器';

  @override
  String get localWiFi => '區域網絡 Wi-Fi';

  @override
  String get startMixtapeButton => '開啟 Mixtape';

  @override
  String get joinMixtape => '加入 Mixtape';

  @override
  String get joinMixtapeSubtitle => '連接附近的派對或輸入 PIN 碼';

  @override
  String get findAndJoinSessions => '尋找並加入派對';

  @override
  String addedToMixtapeTrack(String title) {
    return '已添加到 Mixtape: $title';
  }

  @override
  String get typeAboveToSearchHost => '在上方輸入即可搜尋房主的音樂庫';

  @override
  String noTracksFoundMatching(String query) {
    return '未找到與 \"$query\" 符合的歌曲';
  }

  @override
  String get changeYourNickname => '修改暱稱';

  @override
  String get nickname => '暱稱';

  @override
  String get enterYourNickname => '輸入您的暱稱';

  @override
  String get mixtapeSession => 'Mixtape 派對';

  @override
  String get notConnectedToMixtape => '尚未加入任何 Mixtape 派對';

  @override
  String hostMixtapeTitle(String nickname) {
    return '$nickname 的 Mixtape';
  }

  @override
  String get searchHostLibraryAndAdd => '搜尋房主曲庫並點歌';

  @override
  String get nowPlayingOnHost => '房主正在播放';

  @override
  String get noTrackPlaying => '暫無播放曲目';

  @override
  String get waitingForHostMusic => '等待房主播放音樂...';

  @override
  String get yourIdentity => '您的身分';

  @override
  String get nameLockedByHost => '暱稱已被房主鎖定';

  @override
  String get locked => '已鎖定';

  @override
  String get rename => '改名';

  @override
  String get lockedByHost => '已被房主鎖定';

  @override
  String participantsHeaderCount(int count) {
    return '參與者 ($count)';
  }

  @override
  String get youBadge => '你';

  @override
  String get hostBadge => '房主';

  @override
  String get renameYourself => '修改自己的暱稱';

  @override
  String get leaveMixtape => '退出 Mixtape';

  @override
  String get manageGuest => '管理訪客';

  @override
  String get guestNickname => '訪客暱稱';

  @override
  String get enterNewNickname => '輸入新暱稱';

  @override
  String get lockName => '鎖定暱稱';

  @override
  String get preventGuestRenaming => '禁止該訪客自行修改暱稱';

  @override
  String get mixtapeHost => 'Mixtape 房主';

  @override
  String get noActiveHostSession => '暫無活躍的房主派對';

  @override
  String get cloudHostingBadge => '雲端託管';

  @override
  String get hostingBadge => '正在主持';

  @override
  String get roomCodeHeader => '房間代碼';

  @override
  String get roomPinHeader => '房間 PIN';

  @override
  String get copyCode => '複製代碼';

  @override
  String get copyPin => '複製 PIN';

  @override
  String get roomCodeCopied => '房間代碼已複製到剪貼簿';

  @override
  String get roomPinCopied => '房間 PIN 已複製到剪貼簿';

  @override
  String get scanToJoinCloud => '在任何地方掃描或打開連結加入';

  @override
  String get scanToJoinLocal => '使用 Ember Audio 掃描即可加入';

  @override
  String get directJoinLink => '直接加入連結';

  @override
  String get webCompanion => '網頁端伴侶';

  @override
  String get copyLink => '複製連結';

  @override
  String get joinLinkCopied => '加入連結已複製';

  @override
  String get sessionPermissions => '派對權限';

  @override
  String get guestPlaybackControls => '訪客播放控制';

  @override
  String get allowGuestsToControlPlayback => '允許訪客暫停、播放與切歌';

  @override
  String get queueReordering => '播放佇列重排';

  @override
  String get allowGuestsToReorderQueue => '允許訪客調整待播順序';

  @override
  String get guestTrackSubmissions => '訪客點歌提交';

  @override
  String get allowGuestsToSubmitTracks => '允許訪客搜尋曲庫並點歌';

  @override
  String get nameLocked => '暱稱已鎖定';

  @override
  String get unlockGuestName => '解鎖訪客暱稱';

  @override
  String get lockGuestName => '鎖定訪客暱稱';

  @override
  String get renameGuest => '重新命名訪客';

  @override
  String get removeParticipant => '移出參與者';

  @override
  String get endMixtapeSession => '結束 Mixtape 派對';

  @override
  String get invalidMixtapeQrCode => '無效的 Mixtape 二維碼';

  @override
  String get cloudCodeTab => '雲端代碼';

  @override
  String get nearbyWifiTab => '附近 Wi-Fi';

  @override
  String get manualIpTab => '手動 IP';

  @override
  String get yourNicknameOptional => '您的暱稱 (選填)';

  @override
  String get nicknameNatoHint => '預設使用北約字母 (如 Alfa)';

  @override
  String get scanQrCodeToJoin => '掃描二維碼加入';

  @override
  String get cloudRoomCodeHeader => '雲端房間代碼';

  @override
  String get enterRoomCodePrompt => '輸入房主提供的 6 位房間代碼。';

  @override
  String get sixLetterRoomCode => '6 位房間代碼';

  @override
  String get pleaseEnterValidRoomCode => '請輸入有效的 6 位房間代碼';

  @override
  String get joinCloudMixtape => '加入雲端 Mixtape';

  @override
  String get scanningLocalWifiForMixtapes => '正在掃描區域網絡 Wi-Fi 中的 Mixtape...';

  @override
  String get foundSessionsHeader => '發現的派對';

  @override
  String get directWifiHeader => '區域網絡 Wi-Fi 直連';

  @override
  String get hostIpAddress => '房主 IP 地址';

  @override
  String get hostIpHint => '例如 192.168.1.45';

  @override
  String get fourDigitRoomPin => '4 位房間 PIN 碼';

  @override
  String get roomPinHint => '例如 7842';

  @override
  String get pleaseEnterHostIpAndPin => '請輸入房主 IP 地址與 PIN 碼';

  @override
  String get connectToSession => '連接派對';

  @override
  String get mixtapeLive => 'Mixtape 現場';

  @override
  String get mixtapeActive => 'Mixtape 活躍中';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return '由 $nickname 添加';
  }

  @override
  String get replay10s => '倒退 10 秒';

  @override
  String get forward10s => '快轉 10 秒';

  @override
  String get noTracksInLibrary => '曲庫中暫無歌曲';

  @override
  String get importSomeMusicFirst => '請先匯入音樂';

  @override
  String noTracksMatchingQuery(String query) {
    return '沒有找到符合 \"$query\" 的歌曲';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return '未連接互聯網，無法播放 \"$title\"。';
  }

  @override
  String get viewTracks => '查看曲目';

  @override
  String get inLibrary => '已在曲庫';

  @override
  String get statusPlayed => '已播放';

  @override
  String versionWithBuild(String version, String build) {
    return '版本 $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return '版本 $version';
  }

  @override
  String get madeWithLove => '由人類用心 ❤️ 製作。';

  @override
  String get searchSongsArtistsAlbumsHint => '搜尋歌曲、藝人、專輯...';

  @override
  String get join => '加入';

  @override
  String get privacyPolicy => '隱私政策';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return '已連線到您位於 $host 的自託管中繼。';
  }

  @override
  String get mixtapeCloudGuestsInfo => '訪客可以使用 6 位房間代碼透過行動網路或任何 Wi-Fi 加入。';

  @override
  String get mixtapeLocalWifiGuestsInfo => '訪客必須在相同的區域 Wi-Fi 網路中。';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return '中繼：$host（自訂免費）';
  }

  @override
  String get mixtapeOfficialRelayStatus => '中繼：api.emberaud.io（官方）';

  @override
  String get sleepTimer => '睡眠定時器';

  @override
  String get sleepTimerTurnOff => '關閉定時器';

  @override
  String get sleepTimerEndOfTrack => '目前曲目播放結束時';

  @override
  String get sleepTimerEndOfEpisode => '目前單集播放結束時';

  @override
  String get sleepTimerFadeOut => '音訊淡出';

  @override
  String get sleepTimerFadeOutDesc => '在最後30秒內逐漸降低音量';

  @override
  String get sleepTimerCustom => '自訂時間';

  @override
  String get sleepTimerAdd5Min => '+5分鐘';

  @override
  String get sleepTimerAdd15Min => '+15分鐘';

  @override
  String get sleepTimerCancelled => '睡眠定時器已關閉';

  @override
  String sleepTimerSetFor(String time) {
    return '已設定睡眠定時器：$time';
  }

  @override
  String sleepTimerActive(String time) {
    return '睡眠定時器：$time';
  }

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分鐘',
    );
    return '$_temp0';
  }

  @override
  String get equalizer => '等化器';

  @override
  String get equalizerEnable => '啟用等化器';

  @override
  String get equalizerDescription => '調整10段頻率響應與音調控制';

  @override
  String get equalizerPresets => '預設';

  @override
  String get equalizerPreset => '預設';

  @override
  String get equalizerReset => '重設';

  @override
  String get equalizerSavePreset => '儲存預設';

  @override
  String get equalizerPresetName => '預設名稱';

  @override
  String get equalizerDeletePreset => '刪除預設';

  @override
  String get equalizerCustom => '自訂';

  @override
  String get equalizerToneControls => '音調控制';

  @override
  String get equalizerBassBoost => '重低音強化';

  @override
  String get equalizerTrebleBoost => '高音';

  @override
  String get equalizerPresetFlat => '平直';

  @override
  String get equalizerPresetAcoustic => '原聲';

  @override
  String get equalizerPresetBassBooster => '低音增強器';

  @override
  String get equalizerPresetBassReducer => '低音減弱';

  @override
  String get equalizerPresetClassical => '古典';

  @override
  String get equalizerPresetElectronic => '電子';

  @override
  String get equalizerPresetHipHop => '嘻哈';

  @override
  String get equalizerPresetPop => '流行';

  @override
  String get equalizerPresetRock => '搖滾';

  @override
  String get equalizerPresetVocalBoost => '人聲增強';

  @override
  String equalizerPresetSaved(String name) {
    return '預設「$name」已儲存';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return '預設「$name」已刪除';
  }

  @override
  String get favorites => '我的最愛';

  @override
  String get favorite => '我的最愛';

  @override
  String get addToFavorites => '加入我的最愛';

  @override
  String get removeFromFavorites => '從我的最愛中移除';

  @override
  String get addedToFavorites => '已加入我的最愛';

  @override
  String get removedFromFavorites => '已從我的最愛中移除';

  @override
  String get favoritesDescription => '你喜愛的曲目';

  @override
  String get noFavoritesYet => '尚無我的最愛內容';

  @override
  String get noFavoritesYetDesc => '點選歌曲上的愛心圖示即可將其加入我的最愛';

  @override
  String get audioOutput => '音訊輸出';

  @override
  String get wirelessAudio => '無線音訊';

  @override
  String get standardAudioOutput => '內建 / 有線輸出';

  @override
  String get speaker => '揚聲器';

  @override
  String get headphones => '耳機';

  @override
  String get bluetooth => '藍牙';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get castAudio => '投放 / 無線音訊';

  @override
  String connectedTo(String device) {
    return '已連接至 $device';
  }

  @override
  String get airPlayOrBluetooth => 'AirPlay 與藍牙';

  @override
  String get switchAudioDevice => '切換音訊裝置';

  @override
  String get activeRoute => '使用中';

  @override
  String get offlineOnlyWhenNoWifi => '無 Wi-Fi / 飛航模式時僅播放已下載內容';

  @override
  String get offlineOnlyWhenNoWifiDesc => '在飛航模式或未連線至 Wi-Fi 時防止串流遠端檔案。';

  @override
  String get trackNotDownloadedForOfflinePlayback => '此曲目尚未下載，無法離線播放。';

  @override
  String get scrobbling => '記錄聆聽歷程 (Scrobble)';

  @override
  String get enableLastFm => '啟用 Last.fm';

  @override
  String get enableListenBrainz => '啟用 ListenBrainz';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Last.fm 帳號';

  @override
  String get lastFmCredentialsNotice => '您的憑證僅與 Last.fm 分享，絕不會與任何其他人分享。';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'ListenBrainz 帳號';

  @override
  String get listenBrainzCredentialsNotice =>
      '您的權杖僅與 ListenBrainz 分享，絕不會與任何其他人分享。';

  @override
  String get logInToScrobble => '登入以同步您的音樂播放歷程';

  @override
  String get enterUserToken => '輸入 ListenBrainz 個人檔案中的使用者權杖';

  @override
  String authenticatedAs(String username) {
    return '已連線為 $username';
  }

  @override
  String get notConnected => '未連線';

  @override
  String get connect => '連線';

  @override
  String get userToken => '使用者權杖';

  @override
  String get scrobblePodcasts => '記錄 Podcast 歷程';

  @override
  String get scrobblePodcastsDesc => '提交 Podcast 單集的播放歷程';

  @override
  String get scrobbleWifiOnly => '僅在 Wi-Fi 下記錄';

  @override
  String get scrobbleWifiOnlyDesc => '在行動網路下將記錄排入佇列，連線至 Wi-Fi 時再提交';

  @override
  String get pendingScrobbles => '待提交記錄';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 筆待提交記錄',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc => '重新連線後將自動同步離線記錄';

  @override
  String get flushScrobblesNow => '立即同步';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已同步 $countString 筆記錄',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => '匯出診斷報告';

  @override
  String get exportDiagnosticReportSubtitle => '產生並分享用於問題排查的匿名化報告';

  @override
  String get termsOfUseSubtitle => 'Apple 標準 EULA（App Store 發佈；原始碼採用 AGPL-3.0）';

  @override
  String get viewOnline => '線上查看';

  @override
  String get offload => '卸載';

  @override
  String trackOffloaded(String title) {
    return '已卸載「$title」';
  }

  @override
  String offloadedTracksCount(int count) {
    return '已卸載 $count 首曲目';
  }

  @override
  String offloadingTracksCount(int count) {
    return '正在卸載 $count 首曲目...';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    return '剩餘 $count 首（剩餘 $duration）';
  }

  @override
  String get libraryGroupAlbum => '專輯';

  @override
  String get offlineOnlyDuration => '保持開啟時長';

  @override
  String get offlineOnlyDurationUntilTurnedOff => '直到手動關閉';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc => '將一直保持開啟，直到您手動關閉此設定。';

  @override
  String get offlineOnlyDuration30Min => '30 分鐘';

  @override
  String get offlineOnlyDuration1Hour => '1 小時';

  @override
  String get offlineOnlyDuration2Hours => '2 小時';

  @override
  String get offlineOnlyDuration4Hours => '4 小時';

  @override
  String get offlineOnlyDuration8Hours => '8 小時';

  @override
  String get offlineOnlyDuration12Hours => '12 小時';

  @override
  String get offlineOnlyDuration24Hours => '24 小時';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return '將在 $time 自動關閉。';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return '將在明天 $time 自動關閉。';
  }

  @override
  String get downloadAllTracks => '下載所有曲目';

  @override
  String get mixtapeQueueDialogTitle => 'Mixtape 播放佇列';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 首待播曲目',
    );
    return '目前佇列中有 $_temp0。您想為此次 Mixtape 工作階段建立新佇列，還是繼續使用目前佇列？';
  }

  @override
  String get startNewQueue => '建立新佇列';

  @override
  String get useCurrentQueue => '使用目前佇列';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return '請輸入主機裝置上顯示的 4 位數 PIN 碼以加入 $sessionName。';
  }

  @override
  String get confirmExternalHostTitle => '連線到主機？';

  @override
  String confirmExternalHostMessage(String host) {
    return '此 QR 碼指向 $host。請僅加入您信任的人所主持的 Mixtape 工作階段。';
  }

  @override
  String get hideFromMixtapeSearch => '在 Mixtape 搜尋中隱藏';

  @override
  String get unhideFromMixtapeSearch => '在 Mixtape 搜尋中取消隱藏';

  @override
  String get hiddenFromMixtapeSearch => '已從 Mixtape 搜尋中隱藏';

  @override
  String get unhiddenFromMixtapeSearch => '已在 Mixtape 搜尋中顯示';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      '請保持 Ember 開啟或開始播放曲目，以便 Wi-Fi 上的訪客保持連線並搜尋曲庫。';

  @override
  String get keepScreenOn => '保持螢幕常亮';

  @override
  String get keepScreenOnWhileHostingSubtitle => '在此 Mixtape 工作階段期間防止螢幕自動鎖定';

  @override
  String get keepScreenOnDefaultSubtitle => '主持 Mixtape 時自動保持螢幕常亮';

  @override
  String get mixtapeSectionGuestSearch => '訪客搜尋與內容';

  @override
  String get mixtapeSectionHostingDefaults => '預設主持設定';

  @override
  String get mixtapeSectionDefaultPermissions => '預設工作階段權限';

  @override
  String get mixtapeSectionSessionLimits => '工作階段限制';

  @override
  String get mixtapeSectionNetworkRelay => '網路與中繼';

  @override
  String get mixtapeHiddenItemsTitle => '已從 Mixtape 搜尋隱藏';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '已隱藏 $count 項';
  }

  @override
  String get mixtapeHiddenItemsNone => '無';

  @override
  String get mixtapeHiddenItemsEmpty => '沒有從 Mixtape 訪客搜尋中隱藏的曲目、專輯或藝人。';

  @override
  String get mixtapeUnhideAll => '全部取消隱藏';

  @override
  String get mixtapeUnhideAllConfirm => '要讓所有已隱藏的曲目、專輯和藝人重新在訪客 Mixtape 搜尋中顯示嗎？';

  @override
  String get mixtapeHideExplicit => '隱藏限制級曲目';

  @override
  String get mixtapeHideExplicitSubtitle =>
      '在訪客 Mixtape 搜尋與點歌請求中排除 Explicit 曲目';

  @override
  String get mixtapeDefaultHostNickname => '預設主持人暱稱';

  @override
  String get mixtapeDefaultHostingMode => '預設主持模式';

  @override
  String get mixtapeQueueStartBehavior => '啟動時的佇列行為';

  @override
  String get mixtapeQueueBehaviorAsk => '每次詢問';

  @override
  String get mixtapeQueueBehaviorStartNew => '始終開始新佇列';

  @override
  String get mixtapeQueueBehaviorUseCurrent => '始終使用目前佇列';

  @override
  String get guestTrackRemoval => '訪客移除曲目';

  @override
  String get allowGuestsToRemoveTracks => '允許訪客從佇列中移除任意曲目';

  @override
  String get lockGuestNicknamesByDefault => '預設鎖定訪客暱稱';

  @override
  String get lockGuestNicknamesByDefaultSubtitle => '除非主持人解鎖，否則保持分配的訪客暱稱鎖定';

  @override
  String get mixtapeMaxGuests => '最大訪客數';

  @override
  String get mixtapeMaxQueueLength => '最大佇列長度';

  @override
  String get mixtapeLocalServerPort => '本機 Wi-Fi 伺服器連接埠';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535（預設 8080）';

  @override
  String get mixtapeInvalidPortRange => '請輸入 1024 到 65535 之間的連接埠。';

  @override
  String get screenOrientation => '螢幕方向';

  @override
  String get orientationSystem => '自動';

  @override
  String get orientationSystemSubtitle => '跟隨裝置旋轉。';

  @override
  String get orientationPortrait => '直向';

  @override
  String get orientationPortraitSubtitle => '將應用程式鎖定為直向模式。';

  @override
  String get orientationLandscape => '橫向';

  @override
  String get orientationLandscapeSubtitle => '將應用程式鎖定為橫向模式。';

  @override
  String get showcaseAppearanceOrientationDesc => '選擇應用程式自動旋轉，或鎖定在直向或橫向模式。';

  @override
  String get sourceCodeAndLicenseTitle => '原始碼與授權條款 (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'GNU AGPL-3.0 自由軟體 · 在 GitHub 檢視原始碼';

  @override
  String get showcaseSourceCodeDesc =>
      '檢視 Ember Audio 的公開原始碼儲存庫與 GNU AGPL-3.0 授權條款。';

  @override
  String get aboutLicenseTitle => '授權條款與原始碼';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC。\nEmber Audio 是依據 GNU Affero General Public License v3.0 或更新版本 (AGPL-3.0-or-later) 授權的自由軟體，並包含針對應用程式商店發佈與平台 SDK 的第 7 條附加權限。您可依 AGPL-3.0 條款散佈或修改本軟體。本程式不提供任何形式之擔保。';

  @override
  String get aboutMediaEngineCreditsBody =>
      '音訊播放透過 media_kit_libs_audio 動態連結 FFmpeg (GNU LGPL-3.0+) 與 libmpv (GNU LGPL-2.1+)。請點擊下方「開源授權條款」檢視完整的 AGPL-3.0、LGPL-3.0、LGPL-2.1 及第三方聲明。';

  @override
  String get sourceCodeGithub => '原始碼 (GitHub)';

  @override
  String get licenseAgplLabel => '授權條款 (AGPL-3.0)';

  @override
  String get downloadStorageLimit => '下載儲存空間上限';

  @override
  String get downloadStorageLimitDesc => '已下載音訊的最大儲存空間。裝置始終至少保留 500 MB 可用空間。';

  @override
  String get downloadStorageLimitUnlimited => '無限制';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb GB';
  }

  @override
  String downloadStorageUsage(String used) {
    return '已使用 $used';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return '已使用 $used / $limit';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      '限制已下載曲目和 Podcast 可佔用的本機儲存空間。裝置始終至少保留 500 MB 可用空間。';

  @override
  String get collapsePlayer => '收合播放器';

  @override
  String get buffering => '緩衝中';

  @override
  String get playbackPosition => '播放進度';

  @override
  String get clear => '清除';

  @override
  String get done => '完成';

  @override
  String get edit => '編輯';

  @override
  String get zoomIn => '放大';

  @override
  String get zoomOut => '縮小';

  @override
  String get switchToVisualizer => '切換至視覺化效果';

  @override
  String get switchToArtwork => '切換至專輯封面';

  @override
  String get shuffleOn => '隨機播放：開';

  @override
  String get shuffleOff => '隨機播放：關';

  @override
  String get repeatOff => '重複播放：關';

  @override
  String get repeatAll => '重複播放：全部';

  @override
  String get repeatOne => '重複播放：單曲';

  @override
  String get playbackStatusPlaying => '正在播放';

  @override
  String get playbackStatusPaused => '已暫停';

  @override
  String get serverName => '伺服器名稱';

  @override
  String fieldRequired(String field) {
    return '必須填寫$field';
  }

  @override
  String get invalidPortRange => '請輸入有效連接埠 (1–65535)';

  @override
  String get invalidServerUrlScheme => 'URL 必須以 http:// 或 https:// 開頭';

  @override
  String get showPassword => '顯示密碼';

  @override
  String get hidePassword => '隱藏密碼';

  @override
  String get showFrontCover => '顯示正面封面';

  @override
  String get showBackCover => '顯示背面封面';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return '正在處理第 $current/$total 個檔案 ($percent%)';
  }

  @override
  String get importProcessingLibraryFiles => '正在處理媒體庫檔案...';

  @override
  String get getStarted => '開始使用';

  @override
  String get proPlansLoadFailed => '無法從商店載入訂閱方案，請再試一次。';

  @override
  String proRateWeekly(String price) {
    return '週 $price';
  }

  @override
  String proRateMonthly(String price) {
    return '月 $price';
  }

  @override
  String proRateAnnual(String price) {
    return '年 $price';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return '確認購買後，費用將從您的 App Store 帳戶扣除。除非您在目前訂閱期結束前至少 24 小時在 App Store 帳戶設定中取消，否則訂閱將按每$rate自動續訂。您可以隨時在 Apple ID 帳戶設定中管理或取消訂閱。點選繼續即表示您同意此自動續訂、我們的使用條款 (EULA) 與隱私權政策。';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return '確認購買後，費用將從您的 Google Play 帳戶扣除。除非您在目前訂閱期結束前在 Google Play 訂閱中取消，否則訂閱將按每$rate自動續訂。Ember Audio 原始碼採用 GNU AGPL-3.0 授權條款；您的訂閱可解鎖託管雲端 Mixtape 中繼服務。';
  }

  @override
  String get loading => '載入中';

  @override
  String get rssPreferSkipRewindControls => '優先使用快轉/倒退 10 秒控制';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      '在鎖定畫面和媒體中心顯示快轉和倒退 10 秒按鈕，而非上一首和下一首按鈕';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      '播放 Podcast 單集時，在鎖定畫面和媒體中心顯示倒退和快轉 10 秒控制按鈕，取代上一首和下一首。';
}
