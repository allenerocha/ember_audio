// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => 'ライブラリ';

  @override
  String get tabMusic => '音楽';

  @override
  String get tabRssFeeds => 'RSSフィード';

  @override
  String get navSearch => '検索';

  @override
  String get navPlaylists => 'プレイリスト';

  @override
  String get navRemote => 'リモート';

  @override
  String get navSettings => '設定';

  @override
  String get nowPlaying => '再生中';

  @override
  String get play => '再生';

  @override
  String get pause => '一時停止';

  @override
  String get skipNext => '次へ';

  @override
  String get skipPrevious => '前へ';

  @override
  String get shuffle => 'シャッフル';

  @override
  String get repeat => 'リピート';

  @override
  String get queue => 'キュー';

  @override
  String get emptyLibrary => 'トラックがありません。メディアを取り込むか、リモートサーバーからダウンロードしてください。';

  @override
  String get importMedia => 'メディアを取り込む';

  @override
  String get scanLibrary => 'ライブラリをスキャン';

  @override
  String get unknownArtist => '不明なアーティスト';

  @override
  String get unknownAlbum => '不明なアルバム';

  @override
  String get unknownTitle => '不明なタイトル';

  @override
  String get artists => 'アーティスト';

  @override
  String get albums => 'アルバム';

  @override
  String get appearsOn => '参加作品';

  @override
  String get songs => '曲';

  @override
  String artistCount(int count) {
    return '$count人のアーティスト';
  }

  @override
  String albumCount(int count) {
    return '$count枚のアルバム';
  }

  @override
  String songCount(int count) {
    return '$count曲';
  }

  @override
  String get createPlaylist => 'プレイリストを作成';

  @override
  String get generateMoodPlaylist => 'ムードに基づくプレイリストを生成';

  @override
  String get importRemotePlaylist => 'サーバーからインポート';

  @override
  String get selectServer => 'サーバーを選択';

  @override
  String get noRemotePlaylistsFound => 'このサーバーにプレイリストが見つかりません。';

  @override
  String get noRemoteServersConfigured => 'リモートサーバーが設定されていません。';

  @override
  String get configureServerInRemote =>
      'プレイリストをインポートするには、リモートタブでサーバーを追加してください。';

  @override
  String get importPlaylist => 'プレイリストをインポート';

  @override
  String get importingPlaylist => 'プレイリストをインポート中...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count曲',
    );
    return 'プレイリスト「$name」をインポートしました ($_temp0)';
  }

  @override
  String get selectMood => 'ムードを選択';

  @override
  String get regeneratePlaylist => 'プレイリストを再生成';

  @override
  String get renamePlaylist => 'プレイリスト名を変更';

  @override
  String get deletePlaylist => 'プレイリストを削除';

  @override
  String get playlistName => 'プレイリスト名';

  @override
  String get addToPlaylist => 'プレイリストに追加';

  @override
  String get removeFromPlaylist => 'プレイリストから削除';

  @override
  String get emptyPlaylist => 'このプレイリストは空です。';

  @override
  String get remoteServers => 'リモートサーバー';

  @override
  String get addServer => 'サーバーを追加';

  @override
  String get serverType => 'サーバータイプ';

  @override
  String get token => 'トークン';

  @override
  String get editServer => 'サーバーを編集';

  @override
  String get host => 'ホスト';

  @override
  String get port => 'ポート';

  @override
  String get username => 'ユーザー名';

  @override
  String get password => 'パスワード';

  @override
  String get remoteRoot => 'リモートルート';

  @override
  String get testConnection => '接続をテスト';

  @override
  String get connectionSuccess => '接続に成功しました';

  @override
  String get connectionFailed => '接続に失敗しました';

  @override
  String get browse => '参照';

  @override
  String get download => 'ダウンロード';

  @override
  String get downloads => 'ダウンロード';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String get retry => '再試行';

  @override
  String get visualizer => 'ビジュアライザー';

  @override
  String get visualizerBars => 'バー';

  @override
  String get visualizerWaveform => '波形';

  @override
  String get visualizerCircular => '円形';

  @override
  String get visualizerAlbumArtBars => 'アルバムアートバー';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get themeSystem => 'システム';

  @override
  String get language => '言語';

  @override
  String get appearance => '外観';

  @override
  String get colorScheme => 'カラースキーム';

  @override
  String get playback => '再生';

  @override
  String get playbackSpeed => '再生速度';

  @override
  String get streamingQuality => 'ストリーミング品質';

  @override
  String get downloadQuality => 'ダウンロード品質';

  @override
  String get audioQualityLow => '低 (96 kbps)';

  @override
  String get audioQualityMedium => '中 (160 kbps)';

  @override
  String get audioQualityHigh => '高 (320 kbps)';

  @override
  String get audioQualityLossless => 'ロスレス';

  @override
  String get errorGeneric => '問題が発生しました';

  @override
  String get confirmDelete => '本当に削除しますか？';

  @override
  String get noServers => 'サーバーが設定されていません。';

  @override
  String get downloadQueued => 'ダウンロードをキューに追加しました';

  @override
  String get downloadComplete => 'ダウンロード完了';

  @override
  String get downloadFailed => 'ダウンロード失敗';

  @override
  String get search => '検索';

  @override
  String get tracks => 'トラック';

  @override
  String get settings => '設定';

  @override
  String get resumePlayback => '再生を再開';

  @override
  String get crossfade => 'クロスフェード';

  @override
  String get normalizeVolume => '音量を平準化';

  @override
  String get normalizeVolumeSubtitle => 'すべての曲で同じ音量レベルを設定';

  @override
  String get volumeLevel => '音量レベル';

  @override
  String get volumeLevelQuiet => '低め (-19 LUFS)';

  @override
  String get volumeLevelQuietDesc => 'ダイナミックレンジを最大限に維持。静かな環境に最適';

  @override
  String get volumeLevelNormal => '標準 (-14 LUFS)';

  @override
  String get volumeLevelNormalDesc => '標準。バランスの取れたダイナミックレンジと音量';

  @override
  String get volumeLevelLoud => '高め (-11 LUFS)';

  @override
  String get volumeLevelLoudDesc => 'ピークリミッター付きの高音量。騒がしい環境に最適';

  @override
  String get autoRegenerateMoodPlaylists => 'ムードプレイリストを自動再生成';

  @override
  String get downloadOverWifiOnly => 'Wi-Fi接続時のみダウンロード';

  @override
  String get downloadOverWifiOnlyDesc =>
      'バックグラウンドでのダウンロードおよび更新確認をWi-Fi接続時のみに制限します';

  @override
  String get downloadNotifications => 'ダウンロード通知';

  @override
  String get downloadNotificationsDesc => 'アプリ外でダウンロードの進行状況を表示';

  @override
  String get downloadNotificationStyle => '進行状況の表示形式';

  @override
  String get downloadNotificationStyleDesc => 'アプリ外でのダウンロード進行状況の表示方法を選択';

  @override
  String get downloadNotificationStyleNotifications => '通知';

  @override
  String get downloadNotificationStyleLiveActivities => 'ライブアクティビティ';

  @override
  String get maxConcurrentDownloads => '同時ダウンロード数の制限';

  @override
  String get hideIncompatibleFiles => '互換性のないファイルを非表示';

  @override
  String get hideIncompatibleFilesSubtitle =>
      'アプリで再生できないリモートブラウザ内のファイルを非表示にします';

  @override
  String get incompatibleFile => '互換性のないファイル';

  @override
  String get libraryAndPerformance => 'ライブラリとパフォーマンス';

  @override
  String get regenerateArtworkThumbnails => 'アートワークサムネイルの再生成';

  @override
  String get regenerateThumbnailsSubtitle =>
      'すべてのトラックの最適化されたサムネイル (128x128、512x512、2048x2048) を作成します';

  @override
  String get regeneratingThumbnails => 'バックグラウンドでサムネイルを再生成中...';

  @override
  String regeneratedThumbnailsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のトラックのサムネイルを再生成しました',
    );
    return '$_temp0';
  }

  @override
  String downloadingTab(int count) {
    return 'ダウンロード中 ($count)';
  }

  @override
  String queuedTab(int count) {
    return 'キュー済み ($count)';
  }

  @override
  String completedTab(int count) {
    return '完了 ($count)';
  }

  @override
  String get clearDownloadCache => 'ダウンロードキャッシュを消去';

  @override
  String get clearDownloadCacheSubtitle => 'データベースからすべての完了したダウンロード記録を削除します';

  @override
  String get downloadCacheCleared => 'ダウンロードキャッシュを消去しました';

  @override
  String queuedTracksCount(int count) {
    return '$count曲をキューに追加しました';
  }

  @override
  String get deleteTracks => 'トラックを削除';

  @override
  String confirmDeleteTracksCount(int count) {
    return 'これらの$count曲をディスクから永久に削除してもよろしいですか？';
  }

  @override
  String get editTags => 'タグを編集';

  @override
  String get musicBrainzInfo => 'MusicBrainz情報';

  @override
  String get toggleFilter => 'フィルターを切り替え';

  @override
  String get searchSongHint => '曲を検索...';

  @override
  String get genres => 'ジャンル';

  @override
  String get noTracksMatchFilter => 'フィルターに一致するトラックはありません';

  @override
  String discNumber(int number) {
    return 'ディスク $number';
  }

  @override
  String get options => 'オプション';

  @override
  String get trackInfo => 'トラック情報';

  @override
  String get musicBrainzEnterArtistAlbum =>
      'MusicBrainzから自動入力するには、アーティスト名とアルバム名を入力してください。';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return '\"$artist - $album\" のリリースがMusicBrainzで見つかりませんでした。';
  }

  @override
  String get selectRelease => 'リリースを選択';

  @override
  String tracksCount(int count) {
    return '$count曲';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return '\"$artist - $album\" のトラックがMusicBrainzで見つかりませんでした。';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    return 'MusicBrainzからメタデータを自動入力しました ($count曲一致)';
  }

  @override
  String get musicBrainzConnectionError =>
      'MusicBrainzに接続できません。インターネット接続を確認してください。';

  @override
  String musicBrainzFetchFailed(String error) {
    return 'MusicBrainzデータの取得に失敗しました: $error';
  }

  @override
  String get editTrackTags => 'トラックタグを編集';

  @override
  String editTagsCount(int count) {
    return 'タグを編集 ($count曲)';
  }

  @override
  String get autoFill => '自動入力';

  @override
  String get title => 'タイトル';

  @override
  String get titleCannotBeEditedMulti => '複数トラックのタイトルは編集できません';

  @override
  String get artist => 'アーティスト';

  @override
  String get album => 'アルバム';

  @override
  String get trackNumberLabel => 'トラック番号';

  @override
  String get notApplicableMultiSelect => '複数選択時は利用不可';

  @override
  String get discNumberLabel => 'ディスク番号';

  @override
  String get genre => 'ジャンル';

  @override
  String get explicitContent => '不適切なコンテンツ';

  @override
  String updatedTagsCount(int count) {
    return '$count曲のタグを更新しました';
  }

  @override
  String get addToQueue => 'キューに追加';

  @override
  String get failedToRecognizeFileFormat => 'ファイル形式を認識できませんでした';

  @override
  String addedToQueue(String title) {
    return '\"$title\"をキューに追加しました';
  }

  @override
  String get hide => '非表示';

  @override
  String trackHidden(String title) {
    return '\"$title\"を非表示にしました';
  }

  @override
  String get reorder => '並べ替え';

  @override
  String get goToAlbum => 'アルバムへ移動';

  @override
  String get goToArtist => 'アーティストへ移動';

  @override
  String get saveToLibrary => 'ライブラリに保存';

  @override
  String get close => '閉じる';

  @override
  String countryLabel(String country) {
    return '国: $country';
  }

  @override
  String get noMusicBrainzData => 'MusicBrainzデータが見つかりません。';

  @override
  String get artistInfo => 'アーティスト情報';

  @override
  String get albumInfo => 'アルバム情報';

  @override
  String lengthLabel(String length) {
    return '長さ: $length';
  }

  @override
  String releasedLabel(String date) {
    return 'リリース日: $date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のファイルをダウンロード用にキューに追加しました',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => '切断';

  @override
  String get confirmDisconnectServer => 'このリモートサーバーから切断してもよろしいですか？';

  @override
  String get filePickerTimeout =>
      'ファイルピッカーがタイムアウトしたか、ファイルにアクセスできませんでした。ファイルが端末内にローカル保存されているか確認してください。';

  @override
  String get filePickerInaccessible =>
      '選択したファイルにアクセスできませんでした。ファイルが端末内にローカル保存されているか確認してください。';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のファイルをインポート中 ($skipped件のアクセスできないファイルをスキップ)',
    );
    return '$_temp0';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のファイルをインポート中...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return 'ファイルピッカーエラー: $error';
  }

  @override
  String get importingMusic => '音楽をインポート中';

  @override
  String selectedCount(int count) {
    return '$count件選択中';
  }

  @override
  String get deselectAll => '選択解除';

  @override
  String get selectAll => 'すべて選択';

  @override
  String get trash => 'ゴミ箱';

  @override
  String get queueIsEmpty => 'キューは空です';

  @override
  String get playNext => '次に再生';

  @override
  String playingNextTrack(String title) {
    return '次に再生: $title';
  }

  @override
  String get uploadImage => '画像をアップロード';

  @override
  String get removeImage => '画像を削除';

  @override
  String get playlistImageUploaded => 'プレイリスト画像をアップロードしました';

  @override
  String failedToUploadImage(String error) {
    return '画像のアップロードに失敗しました: $error';
  }

  @override
  String get playlistImageRemoved => 'プレイリスト画像を削除しました';

  @override
  String failedToRemoveImage(String error) {
    return '画像の削除に失敗しました: $error';
  }

  @override
  String get coverImage => 'カバー画像';

  @override
  String get remove => '削除';

  @override
  String get containerBgImage => '背景画像';

  @override
  String get reorderPlaylist => 'プレイリストを並べ替え';

  @override
  String get noTracksInPlaylist => 'プレイリストにトラックがありません';

  @override
  String addedTracksToPlaylist(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$nameに$count曲を追加しました',
    );
    return '$_temp0';
  }

  @override
  String get noActiveDownloads => 'アクティブなダウンロードはありません';

  @override
  String get noQueuedDownloads => 'キュー内のダウンロードはありません';

  @override
  String get waitingInQueue => 'キューで待機中...';

  @override
  String get noCompletedDownloads => '完了したダウンロードはありません';

  @override
  String get completedTapToPlay => '完了 · タップして再生';

  @override
  String playingFile(String fileName) {
    return '再生中: $fileName';
  }

  @override
  String get songFileNotFound => 'ライブラリに曲ファイルが見つかりません';

  @override
  String get importingMedia => 'メディアをインポート中...';

  @override
  String get importFiles => 'ファイルをインポート';

  @override
  String queuedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count曲をキューに追加しました',
    );
    return '$_temp0';
  }

  @override
  String trashedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count曲をゴミ箱に移動しました',
    );
    return '$_temp0';
  }

  @override
  String deletedTracksFromDisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count曲をディスクから削除しました',
    );
    return '$_temp0';
  }

  @override
  String get searchArtistHint => 'アーティストを検索...';

  @override
  String get noArtistsMatchFilter => 'フィルターに一致するアーティストはありません';

  @override
  String get noAlbumsMatchFilter => 'フィルターに一致するアルバムはありません';

  @override
  String get editArtistInfo => 'アーティスト情報を編集';

  @override
  String get biography => 'バイオグラフィー';

  @override
  String get profilePicture => 'プロフィール写真';

  @override
  String get change => '変更';

  @override
  String get setCover => 'カバーを設定';

  @override
  String get setBackground => '背景を設定';

  @override
  String get suggestedBandcampSquare => '提案されたBandcampの写真 (正方形優先)';

  @override
  String get suggestedBandcampRect => '提案されたBandcampの写真 (長方形優先)';

  @override
  String get suggestedPhotos => 'おすすめの写真';

  @override
  String artistImageUploaded(String artist) {
    return '$artistのアーティスト画像をアップロードしました';
  }

  @override
  String artistImageRemoved(String artist) {
    return '$artistのアーティスト画像を削除しました';
  }

  @override
  String get queueArtist => 'アーティストをキューに追加';

  @override
  String get uploadArtistImage => 'アーティスト画像をアップロード';

  @override
  String get removeArtistImage => 'アーティスト画像を削除';

  @override
  String get changeLinkedWebsite => 'リンクされたウェブサイトを変更';

  @override
  String get linkArtistWebsite => 'アーティストのウェブサイトをリンク';

  @override
  String get refreshArtistInfo => 'アーティスト情報を更新';

  @override
  String get select => '選択';

  @override
  String get trashTracks => 'トラックをゴミ箱に移動';

  @override
  String linkArtistTitle(String artist) {
    return '$artistをリンク';
  }

  @override
  String get linkArtistPrompt =>
      'このアーティストとリンクするMusicBrainzのURL/MBIDまたはBandcampのURLを入力してください:';

  @override
  String get urlOrMbidLabel => 'URLまたはMBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... または MBID または BandcampのURL';

  @override
  String get linkingArtistInfo => 'アーティスト情報をリンクおよび取得中...';

  @override
  String errorLinkingArtist(String error) {
    return 'アーティストのリンクエラー: $error';
  }

  @override
  String get successfullyLinkedArtist => 'アーティストのリンクに成功しました';

  @override
  String get link => 'リンク';

  @override
  String get refreshingArtistInfo => 'アーティスト情報を更新中...';

  @override
  String errorRefreshingArtist(String error) {
    return 'アーティスト情報の更新エラー: $error';
  }

  @override
  String get successfullyRefreshedArtist => 'アーティスト情報の更新に成功しました';

  @override
  String get importCompleted => 'インポートが正常に完了しました';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count曲',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · ダウンロード中';
  }

  @override
  String get newestAdded => '新しく追加された順';

  @override
  String get oldestAdded => '古く追加された順';

  @override
  String get sortPlaylist => 'プレイリストを並べ替える';

  @override
  String votes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '票',
      one: '票',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzReturnedMultipleGenres =>
      'MusicBrainzから複数のジャンルが返されました。トラックタグのメインジャンルを選択してください：';

  @override
  String get apply => '適用';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'カバーアート $count枚',
    );
    return '$_temp0';
  }

  @override
  String get allTags => 'すべてのタグ';

  @override
  String get addTag => 'タグを追加';

  @override
  String get tagName => 'タグ名';

  @override
  String get tagHint => '例: COMMENT';

  @override
  String get value => '値';

  @override
  String get savedLocally => 'デバイスに保存済み';

  @override
  String get remoteLocation => 'リモートサーバーに保存済み';

  @override
  String get addToLibrary => 'ライブラリに追加';

  @override
  String get addedToLibrary => 'ライブラリに追加しました';

  @override
  String get queued => '待機中';

  @override
  String get noDownloads => 'ダウンロードなし';

  @override
  String get currentDirectory => '現在のディレクトリ';

  @override
  String get crashReporting => 'クラッシュレポート';

  @override
  String get crashReportingSubtitle => 'アプリの改善のため、匿名のクラッシュレポートを送信します。';

  @override
  String get crashReportingDialogMessage =>
      '問題が発生した際に匿名のクラッシュレポートを送信してEmber Audioの改善にご協力ください。個人情報は記録されません。';

  @override
  String get decline => '辞退';

  @override
  String get accept => '同意';

  @override
  String get cropPositionProfilePicture => 'プロフィール写真を配置';

  @override
  String get cropPositionImage => '画像を配置';

  @override
  String get cropPositionContainerBackground => '背景を配置';

  @override
  String get customTag => 'カスタムタグ';

  @override
  String get removeTag => 'タグを削除';

  @override
  String get playlistDescription => '説明';

  @override
  String get statusRunning => '実行中';

  @override
  String get statusQueued => '待機中';

  @override
  String get statusFailed => '失敗';

  @override
  String get statusCompleted => '完了';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => 'カラーモード';

  @override
  String get layoutMode => 'レイアウトモード';

  @override
  String get layoutList => 'リストレイアウト';

  @override
  String get layoutTile => 'タイルレイアウト';

  @override
  String get density => '表示密度';

  @override
  String get densitySpacious => 'ゆったり';

  @override
  String get densitySpaciousSubtitle => '要素間のスペースを広く確保します。大画面に最適です。';

  @override
  String get densityNormal => '標準';

  @override
  String get densityNormalSubtitle => 'バランスの取れた標準的な配置です。中型画面に最適です。';

  @override
  String get densityCompact => 'コンパクト';

  @override
  String get densityCompactSubtitle =>
      '要素間のスペースを最小限にします。リストにアートワークを表示しません。小画面に最適です。';

  @override
  String get privacyAndDiagnostics => 'プライバシーと診断';

  @override
  String get welcomeBack => 'おかえりなさい。';

  @override
  String get splashWarmingUp => '準備中...';

  @override
  String get highQualityAudio => 'ハイレゾ・高音質オーディオ';

  @override
  String get errorUnexpected => '予期せぬエラー';

  @override
  String get errorDatabase => 'データベースエラー';

  @override
  String get errorFile => 'ファイルエラー';

  @override
  String get errorNetwork => 'ネットワークエラー';

  @override
  String get errorRemote => 'リモートエラー';

  @override
  String get errorPlayback => '再生エラー';

  @override
  String get errorValidation => '検証エラー';

  @override
  String get errorNotFound => '見つかりません';

  @override
  String get sort => 'ソート';

  @override
  String get privacyPolicyTitle => 'プライバシーポリシーとデータ権限';

  @override
  String get privacyPolicySubtitle => 'GDPR、CCPA開示事項およびオフラインデータ権限を表示';

  @override
  String get privacyPolicyOfflineTitle => 'プライバシーとオフラインファースト設計';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audioはオフライン優先の音楽プレーヤーとして設計されています。メディアライブラリ、再生回数、プレイリスト、設定はデバイス上の暗号化されたSQLiteデータベースにローカル保存されます。';

  @override
  String get privacyPolicyGdprTitle => 'GDPRおよびCCPAへの準拠';

  @override
  String get privacyPolicyGdprBody =>
      '• データの所有権：ユーザーデータを販売、賃貸、または収益化することはありません。\n• テレメトリとクラッシュログ：Firebase Crashlyticsによるクラッシュ報告は完全に任意です。設定 > プライバシーと診断からいつでも変更できます。\n• 消去権：ローカルアプリデータを削除するとデバイス上のメディアファイルおよびキャッシュデータが直ちに削除され、設定の「ダウンロードキャッシュをクリア」はデータベースからダウンロードファイル記録を削除します。';

  @override
  String get privacyPolicySafeHarborTitle => '著作権セーフハーバーおよびリモート同期利用規約';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audioはクライアントメディアプレーヤーユーティリティです。リモート接続機能（SFTP、Subsonic、Plex）は、個人のホームサーバー（NAS）および合法的に取得したメディアライブラリのストリーミングおよび管理のために設計されています。Ember Audioは著作権で保護されたコンテンツをホスト、インデックス作成、または配信しません。';

  @override
  String get privacyPolicyThirdPartyTitle => 'サードパーティサービスとメタデータ';

  @override
  String get privacyPolicyThirdPartyBody =>
      'アーティストおよびアルバムのメタデータ検索は、許可された公開REST API（MusicBrainzおよびCover Art Archive）を通じて処理されます。MetaBrainz Foundationの商標およびオープンメタデータはCC0 / Creative Commonsライセンスの下でクレジットされています。';

  @override
  String get aboutAndLegalTitle => 'Emberについておよび商標';

  @override
  String get aboutAndLegalSubtitle => 'データクレジット、商標通知、およびオープンソースライセンス';

  @override
  String get aboutMetadataCreditsTitle => '音楽メタデータおよびデータクレジット';

  @override
  String get aboutMetadataCreditsBody =>
      'MusicBrainz / MetaBrainz FoundationからCreative Commons CC0ライセンスの下で提供されたアーティスト、アルバム、トラックのメタデータ。';

  @override
  String get aboutTrademarkNoticesTitle => '商標通知';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlayは、米国およびその他の国で登録されたApple Inc.の商標です。\n• Android AutoはGoogle LLCの商標です。\n• MusicBrainzおよびMetaBrainzはMetaBrainz Foundation Inc.の登録商標です。\n• FFmpegはFFmpegプロジェクトの創始者であるFabrice Bellardの商標です。';

  @override
  String get openSourceLicenses => 'オープンソースライセンス';

  @override
  String get remoteServerNotice =>
      '注：リモート接続（SFTP、Subsonic、Plex）は、個人のホームサーバー（NAS）および許可されたメディアライブラリからのストリーミング専用です。';

  @override
  String get importTracksPromptTitle => 'トラックをライブラリに追加しますか？';

  @override
  String get importTracksPromptBody => 'このリモートサーバーで見つかったすべてのトラックをライブラリに追加しますか？';

  @override
  String get importTracksButton => 'トラックを追加';

  @override
  String get importTracksNotNow => '後で';

  @override
  String get importFoundTracks => '見つかったトラックを追加';

  @override
  String tracksImportedSuccess(int count) {
    return '$count曲のトラックを正常に追加しました';
  }

  @override
  String get remoteImports => 'インポート';

  @override
  String get noImports => 'インポート履歴はありません';

  @override
  String get clearImportHistory => '完了したインポートをクリア';

  @override
  String importProgress(int processed, int total) {
    return '$total曲中$processed曲をインポート済み';
  }

  @override
  String get importingServer => 'サーバーをインデックス中...';

  @override
  String importErrors(int count) {
    return '$count件のエラー';
  }

  @override
  String get viewImportProgress => '進捗状況を表示';

  @override
  String importStarted(String serverName) {
    return '$serverNameのインポートを開始しました';
  }

  @override
  String get resumeImport => 'インポートを再開';

  @override
  String get importCancelled => 'インポートが取り消されました';

  @override
  String get skippingExistingTracks => '追加済みのトラックをスキップ中...';

  @override
  String get unsubscribePodcast => 'ポッドキャストの登録解除';

  @override
  String confirmUnsubscribePodcast(String title) {
    return '「$title」の登録を解除してもよろしいですか？';
  }

  @override
  String get unsubscribe => '登録解除';

  @override
  String get deleteDownload => 'ダウンロードを削除';

  @override
  String get markAsPlayed => '再生済みにする';

  @override
  String get unhide => '再表示';

  @override
  String get unsubscribeRssFeed => 'RSSフィードの登録解除';

  @override
  String get sortEpisodes => 'エピソードを並べ替え';

  @override
  String get sortNewestFirst => '新しい順';

  @override
  String get sortOldestFirst => '古い順';

  @override
  String get noEpisodesInFeed => 'このRSSフィードにはエピソードが見つかりませんでした。';

  @override
  String get addRssPodcastFeed => 'RSSポッドキャストフィードを追加';

  @override
  String get enterRssFeedUrlDescription =>
      'ポッドキャストを購読するにはRSSフィードのURLを入力してください:';

  @override
  String get feedUrl => 'フィードURL';

  @override
  String get orPickPopularFeed => 'または人気のフィードを選択:';

  @override
  String get subscribe => '購読';

  @override
  String get playLatestEpisode => '最新エピソードを再生';

  @override
  String get addRssFeed => 'RSSフィードを追加';

  @override
  String get noRssFeedsSubscribed => '購読中のRSSフィードはありません';

  @override
  String get subscribeRssFeedsDescription =>
      'ポッドキャストRSSフィードを購読して、Ember Audioで直接エピソードを再生できます。';

  @override
  String get subscribedPodcasts => '購読中のポッドキャスト';

  @override
  String subscribedPodcastsCount(int count) {
    return '購読中のポッドキャスト ($count)';
  }

  @override
  String get refreshAllFeeds => 'すべてのフィードを更新';

  @override
  String get podcast => 'ポッドキャスト';

  @override
  String episodeCount(int count) {
    return '$count件のエピソード';
  }

  @override
  String get episodes => 'エピソード';

  @override
  String get rssCheckNewEpisodes => 'バックグラウンドで新しいエピソードを確認';

  @override
  String get rssCheckNewEpisodesDesc => 'バックグラウンドで購読中のフィードの新しいエピソードを定期的に確認します';

  @override
  String get rssCheckFrequency => '確認頻度';

  @override
  String get rssCheckFrequencyDesc => 'バックグラウンドで新着エピソードを確認する頻度';

  @override
  String get rssInterval15Min => '15分';

  @override
  String get rssInterval30Min => '30分';

  @override
  String get rssInterval1Hour => '1時間';

  @override
  String get rssInterval4Hours => '4時間';

  @override
  String get rssInterval6Hours => '6時間';

  @override
  String get rssInterval12Hours => '12時間';

  @override
  String get rssIntervalOncePerDay => '1日1回';

  @override
  String get rssShowNotification => '新しいエピソードの通知を表示';

  @override
  String get rssShowNotificationDesc => '購読中のフィードで新しいエピソードが公開されたときに通知します';

  @override
  String get rssAutoDownload => '新しいエピソードを自動ダウンロード';

  @override
  String get rssAutoDownloadDesc =>
      '購読中のフィードで新しいエピソードが見つかったときに音声ファイルをダウンロードします';

  @override
  String get deleteCompletedPodcastDownloads => '再生済みのポッドキャストエピソードを削除';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      '再生後に端末からローカル音声ファイルを削除します。エピソードはストリーミング用にフィードに残ります。';

  @override
  String get lyrics => '歌詞';

  @override
  String get lyricsSynced => '同期済み';

  @override
  String get lyricsUnsynced => '未同期';

  @override
  String get noLyricsFound => '歌詞が見つかりません';

  @override
  String get selectLrcFile => '.lrcファイルを選択';

  @override
  String get backToPlayer => 'プレーヤーに戻る';

  @override
  String get setLyricsManually => '歌詞を手動で設定';

  @override
  String get setLyricsFile => '歌詞ファイルを設定（未同期/同期済み *.lrc）';

  @override
  String get lyricsFileLoadedSuccess => '歌詞ファイルが正常に読み込まれました';

  @override
  String failedToLoadLyrics(String error) {
    return '歌詞の読み込みに失敗しました: $error';
  }

  @override
  String get assignLyricsToTrack => 'トラックに歌詞を割り当て';

  @override
  String get searchTracksHint => 'トラックを検索...';

  @override
  String lyricsAssignedToTrack(String title) {
    return '「$title」に歌詞を割り当てました';
  }

  @override
  String failedToAssignLyrics(String error) {
    return '歌詞の割り当てに失敗しました: $error';
  }

  @override
  String failedToLoadTracks(String error) {
    return 'トラックの読み込みに失敗しました: $error';
  }

  @override
  String get unexpectedErrorOccurred => '予期しないエラーが発生しました';

  @override
  String get lyricsSavedSuccess => '歌詞が正常に保存されました';

  @override
  String failedToSaveLyrics(String error) {
    return '歌詞の保存に失敗しました: $error';
  }

  @override
  String editLyricsTitle(String title) {
    return '歌詞を編集 - $title';
  }

  @override
  String get addLyricLine => '歌詞の行を追加';

  @override
  String get saveLyrics => '歌詞を保存';

  @override
  String get setCurrentScrubberTime => '現在の再生位置の時間を設定';

  @override
  String get lyricLineTextHint => '歌詞のテキスト...';

  @override
  String get deleteLine => '行を削除';

  @override
  String get notAvailableOffline => 'オフラインでは利用できません';

  @override
  String trackCount(int count) {
    return '$count曲';
  }

  @override
  String get selectTrackToAssignLyrics => 'この歌詞を割り当てるトラックを選択してください';

  @override
  String get justNow => 'たった今';

  @override
  String minutesAgo(int count) {
    return '$count分前';
  }

  @override
  String hoursAgo(int count) {
    return '$count時間前';
  }

  @override
  String get yesterday => '昨日';

  @override
  String get offloadUnusedDownloads => '未使用のダウンロードをオフロード';

  @override
  String get offloadUnusedDownloadsSubtitle =>
      '一定期間再生されていないダウンロード済みの曲やポッドキャストを自動的にオフロードします';

  @override
  String get libraryGrouping => 'ライブラリのグループ化';

  @override
  String get libraryGroupingSubtitle =>
      'ライブラリ内のアーティストをトラックのアーティストまたはアルバムアーティストでグループ化します';

  @override
  String get libraryGroupArtist => 'アーティスト';

  @override
  String get libraryGroupAlbumArtist => 'アルバムアーティスト';

  @override
  String get offloadNever => 'オフ';

  @override
  String get offload1Week => '1週間';

  @override
  String get offload1Month => '1ヶ月';

  @override
  String get offload6Months => '6ヶ月';

  @override
  String get offload1Year => '1年以上';

  @override
  String get viewTrash => 'ゴミ箱を表示';

  @override
  String get viewTrashSubtitle => '削除対象としてマークされた曲を表示・管理';

  @override
  String get restore => '復元';

  @override
  String get restoreTracks => '曲を復元';

  @override
  String restoredTracks(int count) {
    return '$count曲を復元しました';
  }

  @override
  String get deletePermanently => '完全に削除';

  @override
  String get trashEmpty => 'ゴミ箱は空です';

  @override
  String get trashEmptySubtitle => 'ゴミ箱に移動した曲は7日間保持された後に完全削除されます';

  @override
  String trashDaysRemaining(int count) {
    return '完全削除まであと$count日';
  }

  @override
  String trashHoursRemaining(int count) {
    return '完全削除まであと$count時間';
  }

  @override
  String trashMinutesRemaining(int count) {
    return '完全削除まであと$count分';
  }

  @override
  String get trashDeletingSoon => 'まもなく削除されます';

  @override
  String get showcaseSkip => 'スキップ';

  @override
  String get showcaseNext => '次へ';

  @override
  String get showcaseLibraryTabsDesc => '曲、アルバム、アーティスト、ジャンル表示を切り替えます。';

  @override
  String get showcaseFilterDesc => 'アルバム名、アーティスト、タグでライブラリを絞り込みます。';

  @override
  String get showcaseLibraryMixtapeDesc =>
      '共同Mixtapeセッションを開始または参加して、友達と再生を同期します。';

  @override
  String get showcaseImportMediaDesc => '端末のフォルダやリモートサーバーから音声ファイルをスキャンして追加します。';

  @override
  String get showcaseSearchDesc => '音楽コレクション全体から曲、アルバム、アーティストを検索します。';

  @override
  String get showcaseArtistHeaderDesc => 'アーティストの曲を再生、シャッフル、または詳細を編集します。';

  @override
  String get showcaseArtistAlbumsFilterDesc => 'アーティストのアルバム一覧をすばやく絞り込みます。';

  @override
  String get showcaseAlbumHeaderDesc => 'アルバム内の曲を再生、シャッフル、またはタグ情報を編集します。';

  @override
  String get showcaseAlbumTracksFilterDesc => 'このアルバム内の曲をすばやく絞り込みます。';

  @override
  String get showcaseTrashDesc => 'ゴミ箱内の曲を選択してライブラリに復元するか、完全に削除します。';

  @override
  String get showcasePlaylistsAddDesc =>
      '標準プレイリストやAIによる気分に合わせたスマートプレイリストを作成します。';

  @override
  String get showcasePlaylistHeaderDesc => 'プレイリストの再生、シャッフル、名前変更、エクスポートを行います。';

  @override
  String get showcasePlaylistFilterDesc => 'プレイリスト内の曲を検索・並び替えます。';

  @override
  String get showcaseNowPlayingScrubberDesc => '再生位置のシークや曲の再生時間をリアルタイムで確認します。';

  @override
  String get showcaseNowPlayingControlsDesc =>
      '再生、一時停止、曲送り、シャッフルやリピートの切り替えを行います。';

  @override
  String get showcaseNowPlayingQueueDesc => '再生キューを開いて、次の曲の確認・並び替え・管理を行います。';

  @override
  String get showcaseNowPlayingLyricsDesc =>
      '楽曲の同期歌詞の表示や、ポッドキャストのエピソードメモを表示します。';

  @override
  String get showcaseNowPlayingSleepTimerDesc =>
      '指定時間後またはトラック終了時に再生を停止するスリープタイマーを設定します。';

  @override
  String get showcaseLrcTrackPickerDesc => 'このLRC歌詞ファイルを紐付けるライブラリの曲を検索します。';

  @override
  String get showcaseLyricsSaveDesc => '同期したLRCタイムスタンプを曲タグまたはファイルに保存します。';

  @override
  String get showcaseLyricsWaveformDesc => '音声波形をスクラブしてタイムスタンプのタイミングを微調整します。';

  @override
  String get showcaseLyricsLinesDesc => '行をタップして再生に合わせてリアルタイムに歌詞を同期します。';

  @override
  String get showcaseRemoteAddServerDesc =>
      'WebDAV、Subsonic、Plexなどのリモート配信サーバーを追加します。';

  @override
  String get showcaseRemoteServersDesc =>
      'リモートライブラリのブラウズ、ストリーミング再生、オフライン保存を行います。';

  @override
  String get showcaseRemoteServerTypeDesc =>
      'プロトコルを選択: SSH直接アクセスのSFTP、Subsonic、Plexなど。';

  @override
  String get showcaseRemoteBrowsePathDesc => '現在のリモートディレクトリパスとサーバー名。';

  @override
  String get showcaseRemoteBrowseActionsDesc =>
      'リモートの音声ファイルをライブラリに取り込むか、ダウンロード状況を確認します。';

  @override
  String get showcaseRemoteDownloadsDesc => 'ダウンロード中の曲、待機中、失敗、完了した曲の状況を管理します。';

  @override
  String get showcaseRemoteImportsDesc =>
      'バックグラウンド同期、タグ情報抽出、リモート曲インデックスの進捗を確認します。';

  @override
  String get showcaseRssFeedHeaderDesc =>
      'ポッドキャスト詳細の確認、最新エピソードの再生、フィード情報の更新を行います。';

  @override
  String get showcaseRssFeedSearchDesc => 'エピソードの検索や配信日による並び替えを行います。';

  @override
  String get showcaseAppearanceThemeDesc => 'システム設定連動、ライトモード、ダークモードから選択します。';

  @override
  String get showcaseAppearanceLayoutDesc =>
      'コンパクトなリスト表示とリッチなメディアタイル表示を切り替えます。';

  @override
  String get showcaseColorSchemeDesc => 'Ember Audio全体のアクセントカラーパレットを選択します。';

  @override
  String get showcaseVisualizerStyleDesc =>
      'バー、波形、円形スペクトラム、アルバムアートバーからビジュアライザーを選択します。';

  @override
  String get showcasePlaybackQualityDesc => 'リモート再生時の標準ストリーミング品質を設定します。';

  @override
  String get showcasePlaybackBehaviorDesc => '再生位置の復元や曲間のクロスフェードを有効化します。';

  @override
  String get showcaseDownloadsQualityDesc => 'オフライン保存時の音声フォーマットとビットレートを設定します。';

  @override
  String get showcaseDownloadsConcurrencyDesc =>
      '同時ダウンロード数を制限して帯域とバッテリーを節約します。';

  @override
  String get showcaseRssAutoCheckDesc => '登録したポッドキャストの新着エピソードを定期的に自動確認します。';

  @override
  String get showcaseRssAutoDownloadDesc => '新着エピソードが公開された際に自動で端末に保存します。';

  @override
  String get showcaseOffloadDownloadsDesc =>
      '一定期間再生されていないダウンロード曲を自動削除して空き容量を確保します。';

  @override
  String get showcaseTrashBinDesc => '削除された曲の管理、復元、またはゴミ箱の完全削除を行います。';

  @override
  String get showcaseCrashReportingDesc => '匿名のクラッシュ報告と診断ログの送信を設定します。';

  @override
  String get showcaseMixtapeHostDesc =>
      '共同リスニングセッションを主催して、音楽をブロードキャストし友達と再生を同期します。';

  @override
  String get showcaseMixtapeJoinDesc =>
      '6桁のPINコードまたはQRコードでMixtapeセッションに参加し、リアルタイムで一緒に聴きます。';

  @override
  String get showcaseEqualizerEnableDesc => 'カスタムイコライザーとDSPサウンド処理を有効または無効にします。';

  @override
  String get showcaseEqualizerPresetsDesc =>
      'Bass Boost、Vocal、Rockなどのプリセットを選択するか、カスタムプリセットを保存します。';

  @override
  String get showcaseEqualizerBandsDesc => '周波数スライダーを微調整して、お好みの音質に仕上げます。';

  @override
  String get showcaseScrobblingLastFmDesc =>
      'Last.fmアカウントと連携して、再生履歴を自動記録し同期します。';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      'ListenBrainzユーザートークンを入力して、オープンな再生データを送信し音楽統計を発見します。';

  @override
  String get showcaseNowPlayingSpeedDesc => '再生速度を0.5倍から2.0倍まで調整します。';

  @override
  String get showcaseAppearanceDensityDesc => 'リストやコントロールの情報密度と表示間隔を設定します。';

  @override
  String get showcasePlaybackCrossfadeDesc => '曲間のクロスフェードを有効にして、スムーズに曲を切り替えます。';

  @override
  String get showcasePlaybackNormalizeDesc => '音量を自動的に均一化し、アルバム間の急激な音量差を防ぎます。';

  @override
  String get showcasePlaybackMoodPlaylistDesc =>
      'リスニングの好みに合わせてムードプレイリストを自動更新します。';

  @override
  String get showcasePlaybackOfflineOnlyDesc =>
      'Wi-Fi未接続時はダウンロード済みの曲のみ再生するように制限します。';

  @override
  String get showcasePlaybackEqualizerDesc =>
      'グラフィックイコライザーを開き、周波数、プリセット、低音強化を調整します。';

  @override
  String get showcaseDownloadsWifiOnlyDesc =>
      'ダウンロードと更新確認をWi-Fi接続時のみに制限してモバイル通信量を節約します。';

  @override
  String get showcaseDownloadsNotificationsDesc =>
      'ダウンロードの進行状況を通知やライブアクティビティで確認します。';

  @override
  String get showcaseDownloadsIncompatibleDesc =>
      'プレーヤーで非対応のメディアファイルをサーバーブラウズ時に自動除外します。';

  @override
  String get showcaseDownloadsDeleteCompletedDesc =>
      '再生が完了したポッドキャストのダウンロードファイルを自動的に削除します。';

  @override
  String get showcaseDownloadsClearCacheDesc =>
      'キャッシュや完了したダウンロードをクリアしてデバイスの空き容量を増やします。';

  @override
  String get showcaseRssFrequencyDesc => 'ポッドキャストの新着エピソードを確認する間隔を選択します。';

  @override
  String get showcaseRssNotificationDesc =>
      '新着ポッドキャストエピソードが公開された際にプッシュ通知を受け取ります。';

  @override
  String get showcaseLibraryGroupingDesc =>
      'アーティストの分類基準を曲のアーティストまたはアルバムアーティストから選択します。';

  @override
  String get showcaseRegenerateThumbnailsDesc =>
      'キャッシュされたアルバムアートのサムネイルを再生成してライブラリの読み込みを改善します。';

  @override
  String get showcasePrivacyPolicyDesc => 'データセキュリティに関する明確なプライバシーポリシーを確認します。';

  @override
  String get showcaseTermsOfUseDesc => '標準Apple使用許諾契約（EULA）および利用規約を表示します。';

  @override
  String get showcaseAboutLegalDesc => 'アプリのバージョン、オープンソースライセンス、法的情報を確認します。';

  @override
  String get showcaseExportDiagnosticsDesc =>
      '診断ログとデバイス状態を書き出してトラブルシューティングに役立てます。';

  @override
  String get showcaseResetToursDesc => 'すべての機能ツアーをリセットして、オンボーディングガイドを再表示します。';

  @override
  String get showcaseScrobblePrefsDesc =>
      'ポッドキャストのスクロブル設定を管理し、Wi-Fi接続時のみに制限します。';

  @override
  String get showcaseScrobbleQueueDesc => '同期待ちのスクロブルキューを確認し、今すぐ手動で送信します。';

  @override
  String get showcaseEqualizerToneDesc =>
      '専用スライダーで低音（バスブースト）や高音（トレブル）を個別に調整します。';

  @override
  String get showcaseMiniPlayerFavoriteDesc =>
      'ハートアイコンをタップして、この曲をお気に入りにすばやく追加または削除します。';

  @override
  String get showcaseAlbumFavoriteDesc =>
      'ハートアイコンをタップして、このアルバムをお気に入りにすばやく追加または削除します。';

  @override
  String get resetFeatureTours => '機能ツアーをリセット';

  @override
  String get resetFeatureToursSubtitle => 'すべての画面で初回機能ガイドを再表示します';

  @override
  String get featureToursResetSuccess => '機能ツアーをリセットしました。各画面で再度表示されます。';

  @override
  String get pauseEpisode => 'エピソードを一時停止';

  @override
  String noEpisodesMatching(String query) {
    return '「$query」に一致するエピソードはありません';
  }

  @override
  String podcastEpisodeCount(int count) {
    return '$countエピソード';
  }

  @override
  String get pullDownToRefreshFeed => '下にスワイプしてフィードを更新';

  @override
  String get episodeDescription => 'エピソードの説明';

  @override
  String get noDescriptionAvailable => 'このエピソードの説明はありません。';

  @override
  String get enableNotifications => '通知を有効にする';

  @override
  String get disableNotifications => '通知を無効にする';

  @override
  String get enableAutoDownload => '自動ダウンロードを有効にする';

  @override
  String get disableAutoDownload => '自動ダウンロードを無効にする';

  @override
  String get viewDescription => '説明を表示';

  @override
  String get viewDownloaded => 'ダウンロード済みを表示';

  @override
  String get viewAll => 'すべて表示';

  @override
  String get downloaded => 'ダウンロード済み';

  @override
  String get noDownloadedEpisodes => 'ダウンロード済みのエピソードはありません';

  @override
  String get proUnlockedTitle => '🔥 Ember Proへようこそ！Cloud Mixtapesが利用可能になりました。';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated =>
      '全てのプレミアム機能がアンロックされました。クラウドリレーで友達とジャムセッションを楽しもう！';

  @override
  String get proPaywallHeadline => 'どこからでも\nCloud Mixtapesをホスト';

  @override
  String get proPaywallSubheadline => 'Wi-Fiやモバイル回線を問わず、設定不要で友達と一緒に音楽を楽しめます。';

  @override
  String get proFeatureCrossNetworkRelayTitle => 'クロスネットワークリレー';

  @override
  String get proFeatureCrossNetworkRelayDesc =>
      'あらゆるネットワークから6文字のルームコードですぐに参加できます。';

  @override
  String get proFeatureSyncPlaybackTitle => '50ms未満の同期再生';

  @override
  String get proFeatureSyncPlaybackDesc =>
      'Cloudflare Durable Objectsを採用し、遅延のないキューイングと投票を実現。';

  @override
  String get proFeatureArtworkStreamingTitle => 'ライブアートワーク配信';

  @override
  String get proFeatureArtworkStreamingDesc =>
      '高解像度のアルバムサムネイルを自動でエンコードして参加者に配信します。';

  @override
  String get proFeatureUnlimitedFriendsTitle => '友達の参加人数無制限';

  @override
  String get proFeatureUnlimitedFriendsDesc => 'Proが必要なのはホストのみ。友達は全員無料で参加できます。';

  @override
  String get proPlanAnnual => '年額プラン';

  @override
  String get proPlanAnnualBadge => '一番人気 • 68%お得';

  @override
  String get proPlanMonthly => '月額プラン';

  @override
  String get proPlanMonthlyBadge => '30%お得';

  @override
  String get proPlanWeekly => '週額プラン';

  @override
  String get proPlanWeeklySubtitle => 'いつでもキャンセル可能';

  @override
  String get proConnectingToStore =>
      'ストアに接続中... (App Store ConnectでStoreKit IAPを設定してください)';

  @override
  String get proContinueButton => 'Ember Proで続ける';

  @override
  String get restorePurchases => '購入を復元';

  @override
  String get notNow => '今はしない';

  @override
  String get proSubscriptionDisclaimer =>
      'サブスクリプションは自動更新されます。Apple App StoreまたはGoogle Playの設定からいつでも解約できます。';

  @override
  String get termsOfUseEula => '利用規約 (EULA)';

  @override
  String get cloudRelayServer => 'クラウド中継サーバー';

  @override
  String get cloudRelayServerNotice =>
      '公式中継サーバー（api.emberaud.io）にはEmber Proが必要です。独自にCloudflareやVPSでサーバーを立ち上げた場合は、こちらにドメインを入力してください。';

  @override
  String get customServerDomain => 'カスタムサーバードメイン';

  @override
  String get customServerDomainHint => '例: mixtape.yourdomain.com';

  @override
  String get resetToDefault => 'デフォルトに戻す';

  @override
  String get mixtapeSessions => 'Mixtapeセッション';

  @override
  String get collaborativeListening => 'コラボレーション再生';

  @override
  String get collaborativeListeningSubtitle =>
      'アカウント登録不要で、クラウドまたはローカルWi-Fi経由で一緒に聴けます。';

  @override
  String get startMixtape => 'Mixtapeを開始';

  @override
  String get startMixtapeSubtitle => '再生をホストし、友達に曲の追加や投票を許可します';

  @override
  String get hostDisplayName => 'ホストの表示名';

  @override
  String get hostDisplayNameHint => '例: Alex';

  @override
  String get cloud => 'クラウド';

  @override
  String get selfHostedBadge => 'セルフホスト';

  @override
  String get localWiFi => 'ローカルWi-Fi';

  @override
  String get startMixtapeButton => 'Mixtapeを開始';

  @override
  String get joinMixtape => 'Mixtapeに参加';

  @override
  String get joinMixtapeSubtitle => '近くのセッションに接続するかPINを入力';

  @override
  String get findAndJoinSessions => 'セッションを探して参加';

  @override
  String addedToMixtapeTrack(String title) {
    return 'Mixtapeに追加: $title';
  }

  @override
  String get typeAboveToSearchHost => '上で入力してホストのライブラリを検索';

  @override
  String noTracksFoundMatching(String query) {
    return '「$query」に一致する曲は見つかりませんでした';
  }

  @override
  String get changeYourNickname => 'ニックネームを変更';

  @override
  String get nickname => 'ニックネーム';

  @override
  String get enterYourNickname => 'ニックネームを入力';

  @override
  String get mixtapeSession => 'Mixtapeセッション';

  @override
  String get notConnectedToMixtape => 'Mixtapeセッションに接続されていません';

  @override
  String hostMixtapeTitle(String nickname) {
    return '$nicknameのMixtape';
  }

  @override
  String get searchHostLibraryAndAdd => 'ホストライブラリを検索して曲を追加';

  @override
  String get nowPlayingOnHost => 'ホストで再生中';

  @override
  String get noTrackPlaying => '再生中の曲はありません';

  @override
  String get waitingForHostMusic => 'ホストが曲を再生するのを待機中...';

  @override
  String get yourIdentity => 'あなたのプロフィール';

  @override
  String get nameLockedByHost => '名前はホストにより固定されています';

  @override
  String get locked => '固定中';

  @override
  String get rename => '名前変更';

  @override
  String get lockedByHost => 'ホストにより固定されています';

  @override
  String participantsHeaderCount(int count) {
    return '参加者 ($count)';
  }

  @override
  String get youBadge => 'あなた';

  @override
  String get hostBadge => 'ホスト';

  @override
  String get renameYourself => '名前を変更';

  @override
  String get leaveMixtape => 'Mixtapeから退出';

  @override
  String get manageGuest => 'ゲストを管理';

  @override
  String get guestNickname => 'ゲストのニックネーム';

  @override
  String get enterNewNickname => '新しいニックネームを入力';

  @override
  String get lockName => '名前を固定';

  @override
  String get preventGuestRenaming => 'ゲストによる名前変更を禁止する';

  @override
  String get mixtapeHost => 'Mixtapeホスト';

  @override
  String get noActiveHostSession => 'アクティブなホストセッションがありません';

  @override
  String get cloudHostingBadge => 'クラウドホスト';

  @override
  String get hostingBadge => 'ホスト中';

  @override
  String get roomCodeHeader => 'ルームコード';

  @override
  String get roomPinHeader => 'ルームPIN';

  @override
  String get copyCode => 'コードをコピー';

  @override
  String get copyPin => 'PINをコピー';

  @override
  String get roomCodeCopied => 'ルームコードをクリップボードにコピーしました';

  @override
  String get roomPinCopied => 'ルームPINをクリップボードにコピーしました';

  @override
  String get scanToJoinCloud => 'スキャンまたはリンクを開いてどこからでも参加';

  @override
  String get scanToJoinLocal => 'Ember Audioでスキャンして参加';

  @override
  String get directJoinLink => '直接参加リンク';

  @override
  String get webCompanion => 'Webコンパニオン';

  @override
  String get copyLink => 'リンクをコピー';

  @override
  String get joinLinkCopied => '参加リンクをコピーしました';

  @override
  String get sessionPermissions => 'セッション権限';

  @override
  String get guestPlaybackControls => 'ゲストの再生操作';

  @override
  String get allowGuestsToControlPlayback => 'ゲストに一時停止、再生、スキップを許可する';

  @override
  String get queueReordering => 'キューの並び替え';

  @override
  String get allowGuestsToReorderQueue => 'ゲストに再生順序の変更を許可する';

  @override
  String get guestTrackSubmissions => 'ゲストの曲リクエスト';

  @override
  String get allowGuestsToSubmitTracks => 'ゲストによる曲の検索と追加を許可する';

  @override
  String get nameLocked => '名前固定中';

  @override
  String get unlockGuestName => 'ゲストの名前固定を解除';

  @override
  String get lockGuestName => 'ゲストの名前を固定';

  @override
  String get renameGuest => 'ゲスト名を変更';

  @override
  String get removeParticipant => '参加者を退出させる';

  @override
  String get endMixtapeSession => 'Mixtapeセッションを終了';

  @override
  String get invalidMixtapeQrCode => '無効なMixtape QRコードです';

  @override
  String get cloudCodeTab => 'クラウドコード';

  @override
  String get nearbyWifiTab => '近くのWi-Fi';

  @override
  String get manualIpTab => '手動IP';

  @override
  String get yourNicknameOptional => 'ニックネーム (任意)';

  @override
  String get nicknameNatoHint => '未入力時はNATOフォネティック（例: Alfa）';

  @override
  String get scanQrCodeToJoin => 'QRコードをスキャンして参加';

  @override
  String get cloudRoomCodeHeader => 'クラウド用ルームコード';

  @override
  String get enterRoomCodePrompt => 'ホストから提供された6文字のルームコードを入力してください。';

  @override
  String get sixLetterRoomCode => '6文字のルームコード';

  @override
  String get pleaseEnterValidRoomCode => '有効な6文字のルームコードを入力してください';

  @override
  String get joinCloudMixtape => 'Cloud Mixtapeに参加';

  @override
  String get scanningLocalWifiForMixtapes => 'ローカルWi-Fi上のMixtapeを検索中...';

  @override
  String get foundSessionsHeader => '見つかったセッション';

  @override
  String get directWifiHeader => 'Wi-Fi直接接続';

  @override
  String get hostIpAddress => 'ホストIPアドレス';

  @override
  String get hostIpHint => '例: 192.168.1.45';

  @override
  String get fourDigitRoomPin => '4桁のルームPIN';

  @override
  String get roomPinHint => '例: 7842';

  @override
  String get pleaseEnterHostIpAndPin => 'ホストIPとPINを入力してください';

  @override
  String get connectToSession => 'セッションに接続';

  @override
  String get mixtapeLive => 'Mixtapeライブ';

  @override
  String get mixtapeActive => 'Mixtapeアクティブ';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return '$nickname が追加';
  }

  @override
  String get replay10s => '10秒巻き戻し';

  @override
  String get forward10s => '10秒早送り';

  @override
  String get noTracksInLibrary => 'ライブラリに曲がありません';

  @override
  String get importSomeMusicFirst => '最初に音楽をインポートしてください';

  @override
  String noTracksMatchingQuery(String query) {
    return '「$query」に一致する曲はありません';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return 'インターネット接続がないため「$title」を再生できません。';
  }

  @override
  String get viewTracks => 'トラックを表示';

  @override
  String get inLibrary => 'ライブラリ内';

  @override
  String get statusPlayed => '再生済み';

  @override
  String versionWithBuild(String version, String build) {
    return 'バージョン $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return 'バージョン $version';
  }

  @override
  String get madeWithLove => '人が❤️を込めて作りました。';

  @override
  String get searchSongsArtistsAlbumsHint => '曲、アーティスト、アルバムを検索...';

  @override
  String get join => '参加';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return 'セルフホストのリレー（$host）に接続されています。';
  }

  @override
  String get mixtapeCloudGuestsInfo =>
      'ゲストはモバイルデータ通信や任意のWi-Fiから6文字のルームコードで参加できます。';

  @override
  String get mixtapeLocalWifiGuestsInfo =>
      'ゲストは同じローカルWi-Fiネットワークに接続している必要があります。';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return 'リレー: $host（カスタム無料）';
  }

  @override
  String get mixtapeOfficialRelayStatus => 'リレー: api.emberaud.io（公式）';

  @override
  String get sleepTimer => 'スリープタイマー';

  @override
  String get sleepTimerTurnOff => 'タイマーをオフ';

  @override
  String get sleepTimerEndOfTrack => '現在の曲の終了時';

  @override
  String get sleepTimerEndOfEpisode => '現在のエピソードの終了時';

  @override
  String get sleepTimerFadeOut => 'フェードアウト';

  @override
  String get sleepTimerFadeOutDesc => '最後の30秒間で徐々に音量を下げます';

  @override
  String get sleepTimerCustom => 'カスタム時間';

  @override
  String get sleepTimerAdd5Min => '+5分';

  @override
  String get sleepTimerAdd15Min => '+15分';

  @override
  String get sleepTimerCancelled => 'スリープタイマーをオフにしました';

  @override
  String sleepTimerSetFor(String time) {
    return '$time後にスリープタイマーを設定しました';
  }

  @override
  String sleepTimerActive(String time) {
    return 'スリープタイマー: $time';
  }

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分',
    );
    return '$_temp0';
  }

  @override
  String get equalizer => 'イコライザー';

  @override
  String get equalizerEnable => 'イコライザーを有効にする';

  @override
  String get equalizerDescription => '10バンド周波数応答とトーンコントロールを調整';

  @override
  String get equalizerPresets => 'プリセット';

  @override
  String get equalizerPreset => 'プリセット';

  @override
  String get equalizerReset => 'リセット';

  @override
  String get equalizerSavePreset => 'プリセットを保存';

  @override
  String get equalizerPresetName => 'プリセット名';

  @override
  String get equalizerDeletePreset => 'プリセットを削除';

  @override
  String get equalizerCustom => 'カスタム';

  @override
  String get equalizerToneControls => 'トーンコントロール';

  @override
  String get equalizerBassBoost => 'バスブースト';

  @override
  String get equalizerTrebleBoost => '高音';

  @override
  String get equalizerPresetFlat => 'フラット';

  @override
  String get equalizerPresetAcoustic => 'アコースティック';

  @override
  String get equalizerPresetBassBooster => '低音強調';

  @override
  String get equalizerPresetBassReducer => '低音減衰';

  @override
  String get equalizerPresetClassical => 'クラシック';

  @override
  String get equalizerPresetElectronic => 'エレクトロニック';

  @override
  String get equalizerPresetHipHop => 'ヒップホップ';

  @override
  String get equalizerPresetPop => 'ポップ';

  @override
  String get equalizerPresetRock => 'ロック';

  @override
  String get equalizerPresetVocalBoost => 'ボーカル強調';

  @override
  String equalizerPresetSaved(String name) {
    return 'プリセット「$name」を保存しました';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return 'プリセット「$name」を削除しました';
  }

  @override
  String get favorites => 'お気に入り';

  @override
  String get favorite => 'お気に入り';

  @override
  String get addToFavorites => 'お気に入りに追加';

  @override
  String get removeFromFavorites => 'お気に入りから削除';

  @override
  String get addedToFavorites => 'お気に入りに追加しました';

  @override
  String get removedFromFavorites => 'お気に入りから削除しました';

  @override
  String get favoritesDescription => 'お気に入りのトラック';

  @override
  String get noFavoritesYet => 'お気に入りはまだありません';

  @override
  String get noFavoritesYetDesc => '楽曲のハートアイコンをタップしてお気に入りに追加しましょう';

  @override
  String get audioOutput => '音声出力';

  @override
  String get wirelessAudio => 'ワイヤレスオーディオ';

  @override
  String get standardAudioOutput => '内蔵 / 有線出力';

  @override
  String get speaker => 'スピーカー';

  @override
  String get headphones => 'ヘッドフォン';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get castAudio => 'Cast / ワイヤレスオーディオ';

  @override
  String connectedTo(String device) {
    return '$device に接続中';
  }

  @override
  String get airPlayOrBluetooth => 'AirPlay と Bluetooth';

  @override
  String get switchAudioDevice => '音声出力先を変更';

  @override
  String get activeRoute => 'アクティブ';

  @override
  String get offlineOnlyWhenNoWifi => 'Wi-Fi未接続・機内モード時はダウンロード済みのみ再生';

  @override
  String get offlineOnlyWhenNoWifiDesc =>
      '機内モード時やWi-Fi未接続時のリモートファイルストリーミングを防止します。';

  @override
  String get trackNotDownloadedForOfflinePlayback =>
      'オフライン再生用の曲がダウンロードされていません。';

  @override
  String get scrobbling => 'スクロブル';

  @override
  String get enableLastFm => 'Last.fmを有効化';

  @override
  String get enableListenBrainz => 'ListenBrainzを有効化';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Last.fmアカウント';

  @override
  String get lastFmCredentialsNotice =>
      'ログイン情報はLast.fmとのみ共有され、他の誰とも共有されることはありません。';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'ListenBrainzアカウント';

  @override
  String get listenBrainzCredentialsNotice =>
      'トークンはListenBrainzとのみ共有され、他の誰とも共有されることはありません。';

  @override
  String get logInToScrobble => 'ログインして再生履歴をスクロブルします';

  @override
  String get enterUserToken => 'ListenBrainzプロフィールのユーザートークンを入力';

  @override
  String authenticatedAs(String username) {
    return '$username として接続中';
  }

  @override
  String get notConnected => '未接続';

  @override
  String get connect => '接続';

  @override
  String get userToken => 'ユーザートークン';

  @override
  String get scrobblePodcasts => 'ポッドキャストをスクロブル';

  @override
  String get scrobblePodcastsDesc => 'ポッドキャストエピソードの再生履歴を送信します';

  @override
  String get scrobbleWifiOnly => 'Wi-Fi接続時のみスクロブル';

  @override
  String get scrobbleWifiOnlyDesc => 'モバイル通信時はキューに保持し、Wi-Fi接続時に送信します';

  @override
  String get pendingScrobbles => '保留中のスクロブル';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString件の保留中スクロブル',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc => 'オフライン時のスクロブルは再接続時に自動同期されます';

  @override
  String get flushScrobblesNow => '今すぐ同期';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString件のスクロブルを同期しました',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => '診断レポートを書き出す';

  @override
  String get exportDiagnosticReportSubtitle => 'トラブルシューティング用の匿名化されたレポートを生成して共有';

  @override
  String get termsOfUseSubtitle =>
      'Apple 標準 EULA（App Store 配布向け・ソースコードは AGPL-3.0）';

  @override
  String get viewOnline => 'オンラインで表示';

  @override
  String get offload => 'オフロード';

  @override
  String trackOffloaded(String title) {
    return '「$title」をオフロードしました';
  }

  @override
  String offloadedTracksCount(int count) {
    return '$count曲をオフロードしました';
  }

  @override
  String offloadingTracksCount(int count) {
    return '$count曲をオフロード中...';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    return '残り$count曲（残り$duration）';
  }

  @override
  String get libraryGroupAlbum => 'アルバム';

  @override
  String get offlineOnlyDuration => '有効にする時間';

  @override
  String get offlineOnlyDurationUntilTurnedOff => 'オフにするまで';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc => 'この設定をオフにするまで有効なままになります。';

  @override
  String get offlineOnlyDuration30Min => '30分';

  @override
  String get offlineOnlyDuration1Hour => '1時間';

  @override
  String get offlineOnlyDuration2Hours => '2時間';

  @override
  String get offlineOnlyDuration4Hours => '4時間';

  @override
  String get offlineOnlyDuration8Hours => '8時間';

  @override
  String get offlineOnlyDuration12Hours => '12時間';

  @override
  String get offlineOnlyDuration24Hours => '24時間';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return '$timeに自動でオフになります。';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return '明日の$timeに自動でオフになります。';
  }

  @override
  String get downloadAllTracks => 'すべてのトラックをダウンロード';

  @override
  String get mixtapeQueueDialogTitle => 'Mixtapeキュー';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count曲の再生予定トラック',
    );
    return '現在のキューに$_temp0があります。このMixtapeセッションで新しいキューを開始しますか、それとも現在のキューを使用しますか？';
  }

  @override
  String get startNewQueue => '新しいキューを開始';

  @override
  String get useCurrentQueue => '現在のキューを使用';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return '$sessionNameに参加するには、ホスト端末に表示されている4桁のPINを入力してください。';
  }

  @override
  String get confirmExternalHostTitle => 'ホストに接続しますか？';

  @override
  String confirmExternalHostMessage(String host) {
    return 'このQRコードは$hostに接続します。信頼できる相手がホストするMixtapeセッションにのみ参加してください。';
  }

  @override
  String get hideFromMixtapeSearch => 'Mixtape検索から非表示';

  @override
  String get unhideFromMixtapeSearch => 'Mixtape検索に表示';

  @override
  String get hiddenFromMixtapeSearch => 'Mixtape検索から非表示にしました';

  @override
  String get unhiddenFromMixtapeSearch => 'Mixtape検索に表示されるようになりました';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      'Wi-Fi上のゲストが接続を維持して検索できるよう、Emberを開いたままにするか曲を再生してください。';

  @override
  String get keepScreenOn => '画面をオンのままにする';

  @override
  String get keepScreenOnWhileHostingSubtitle =>
      'このMixtapeセッション中は画面の自動ロックを防止します';

  @override
  String get keepScreenOnDefaultSubtitle => 'Mixtapeホスト中に自動で画面を点灯したままにします';

  @override
  String get mixtapeSectionGuestSearch => 'ゲスト検索とコンテンツ';

  @override
  String get mixtapeSectionHostingDefaults => 'ホストのデフォルト設定';

  @override
  String get mixtapeSectionDefaultPermissions => 'デフォルトのセッション権限';

  @override
  String get mixtapeSectionSessionLimits => 'セッション上限';

  @override
  String get mixtapeSectionNetworkRelay => 'ネットワークとリレー';

  @override
  String get mixtapeHiddenItemsTitle => 'Mixtape検索から非表示の項目';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '$count件非表示';
  }

  @override
  String get mixtapeHiddenItemsNone => 'なし';

  @override
  String get mixtapeHiddenItemsEmpty =>
      'Mixtapeゲスト検索から非表示の曲、アルバム、アーティストはありません。';

  @override
  String get mixtapeUnhideAll => 'すべて表示';

  @override
  String get mixtapeUnhideAllConfirm =>
      '非表示にしたすべての曲、アルバム、アーティストをMixtapeゲスト検索に再表示しますか？';

  @override
  String get mixtapeHideExplicit => '露骨な表現を含む曲を非表示';

  @override
  String get mixtapeHideExplicitSubtitle =>
      'ゲストのMixtape検索とリクエストから露骨な表現を含む曲を除外します';

  @override
  String get mixtapeDefaultHostNickname => 'デフォルトのホスト名';

  @override
  String get mixtapeDefaultHostingMode => 'デフォルトのホストモード';

  @override
  String get mixtapeQueueStartBehavior => '開始時のキュー動作';

  @override
  String get mixtapeQueueBehaviorAsk => '毎回確認する';

  @override
  String get mixtapeQueueBehaviorStartNew => '常に新しいキューを開始';

  @override
  String get mixtapeQueueBehaviorUseCurrent => '常に現在のキューを使用';

  @override
  String get guestTrackRemoval => 'ゲストによる曲の削除';

  @override
  String get allowGuestsToRemoveTracks => 'ゲストがキュー内の任意の曲を削除できるようにする';

  @override
  String get lockGuestNicknamesByDefault => 'ゲスト名をデフォルトでロック';

  @override
  String get lockGuestNicknamesByDefaultSubtitle =>
      'ホストが解除するまで割り当てられたゲスト名をロックしたままにします';

  @override
  String get mixtapeMaxGuests => '最大ゲスト数';

  @override
  String get mixtapeMaxQueueLength => '最大キュー数';

  @override
  String get mixtapeLocalServerPort => 'ローカルWi-Fiサーバーポート';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535（デフォルト 8080）';

  @override
  String get mixtapeInvalidPortRange => '1024〜65535のポート番号を入力してください。';

  @override
  String get screenOrientation => '画面の向き';

  @override
  String get orientationSystem => '自動';

  @override
  String get orientationSystemSubtitle => 'デバイスの回転に合わせます。';

  @override
  String get orientationPortrait => '縦向き';

  @override
  String get orientationPortraitSubtitle => 'アプリを縦向きに固定します。';

  @override
  String get orientationLandscape => '横向き';

  @override
  String get orientationLandscapeSubtitle => 'アプリを横向きに固定します。';

  @override
  String get showcaseAppearanceOrientationDesc =>
      'アプリを自動で回転するか、縦向きまたは横向きに固定するかを選択します。';

  @override
  String get sourceCodeAndLicenseTitle => 'ソースコードとライセンス (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'GNU AGPL-3.0 のフリーソフトウェア · GitHub でソースを見る';

  @override
  String get showcaseSourceCodeDesc =>
      'Ember Audio の公開ソースコードリポジトリと GNU AGPL-3.0 ライセンスを表示します。';

  @override
  String get aboutLicenseTitle => 'ライセンスとソースコード';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC.\nEmber Audio は GNU Affero General Public License v3.0 以降 (AGPL-3.0-or-later) に基づくフリーソフトウェアです（アプリストア配布およびプラットフォーム SDK に関する第 7 条の例外を含む）。AGPL-3.0 の条件のもとで再配布・改変できます。本プログラムは一切の無保証で提供されます。';

  @override
  String get aboutMediaEngineCreditsBody =>
      'オーディオ再生では media_kit_libs_audio を通じて FFmpeg (GNU LGPL-3.0+) および libmpv (GNU LGPL-2.1+) を動的リンクしています。AGPL-3.0、LGPL-3.0、LGPL-2.1 およびサードパーティの全文は下の「オープンソースライセンス」をご確認ください。';

  @override
  String get sourceCodeGithub => 'ソースコード (GitHub)';

  @override
  String get licenseAgplLabel => 'ライセンス (AGPL-3.0)';

  @override
  String get downloadStorageLimit => 'ダウンロード保存容量の上限';

  @override
  String get downloadStorageLimitDesc =>
      'ダウンロードした音声の最大容量。デバイスの空き容量は常に500 MB以上確保されます。';

  @override
  String get downloadStorageLimitUnlimited => '無制限';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb GB';
  }

  @override
  String downloadStorageUsage(String used) {
    return '$used 使用中';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return '$limit 中 $used 使用中';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      'ダウンロードしたトラックやポッドキャストが使用できるローカル容量を制限します。デバイスの空き容量は常に500 MB以上確保されます。';

  @override
  String get collapsePlayer => 'プレーヤーを折りたたむ';

  @override
  String get buffering => 'バッファリング中';

  @override
  String get playbackPosition => '再生位置';

  @override
  String get clear => 'クリア';

  @override
  String get done => '完了';

  @override
  String get edit => '編集';

  @override
  String get zoomIn => '拡大';

  @override
  String get zoomOut => '縮小';

  @override
  String get switchToVisualizer => 'ビジュアライザーに切り替え';

  @override
  String get switchToArtwork => 'アートワークに切り替え';

  @override
  String get shuffleOn => 'シャッフル：オン';

  @override
  String get shuffleOff => 'シャッフル：オフ';

  @override
  String get repeatOff => 'リピート：オフ';

  @override
  String get repeatAll => 'リピート：全曲';

  @override
  String get repeatOne => 'リピート：1曲';

  @override
  String get playbackStatusPlaying => '再生中';

  @override
  String get playbackStatusPaused => '一時停止中';

  @override
  String get serverName => 'サーバー名';

  @override
  String fieldRequired(String field) {
    return '$fieldは必須です';
  }

  @override
  String get invalidPortRange => '有効なポート番号を入力してください (1–65535)';

  @override
  String get invalidServerUrlScheme => 'URLは http:// または https:// で始まる必要があります';

  @override
  String get showPassword => 'パスワードを表示';

  @override
  String get hidePassword => 'パスワードを隠す';

  @override
  String get showFrontCover => '表面ジャケットを表示';

  @override
  String get showBackCover => '裏面ジャケットを表示';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return '$total件中$current件のファイルを処理中 ($percent%)';
  }

  @override
  String get importProcessingLibraryFiles => 'ライブラリファイルを処理中...';

  @override
  String get getStarted => 'はじめる';

  @override
  String get proPlansLoadFailed => 'ストアからサブスクリプションプランを読み込めませんでした。もう一度お試しください。';

  @override
  String proRateWeekly(String price) {
    return '週間 ($price)';
  }

  @override
  String proRateMonthly(String price) {
    return 'か月 ($price)';
  }

  @override
  String proRateAnnual(String price) {
    return '年 ($price)';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return '購入確認時にApp Storeアカウントへ課金されます。現在の期間が終了する24時間前までにApp Storeのアカウント設定で解約しない限り、サブスクリプションは$rateごとに自動更新されます。Apple IDのアカウント設定からいつでもサブスクリプションの管理・解約が可能です。「続ける」をタップすると、この自動更新、利用規約（EULA）、およびプライバシーポリシーに同意したことになります。';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return '購入確認時にGoogle Playアカウントへ課金されます。現在の期間が終了する前にGoogle Playの定期購入で解約しない限り、サブスクリプションは$rateごとに自動更新されます。Ember AudioのソースコードはGNU AGPL-3.0ライセンスで提供されており、サブスクリプションによりホスト型クラウドミックステープリレーが利用可能になります。';
  }

  @override
  String get loading => '読み込み中';

  @override
  String get rssPreferSkipRewindControls => '10秒早送り・巻き戻しボタンを優先';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      'ロック画面やメディアセンターで前へ・次への代わりに10秒早送り・巻き戻しボタンを表示します';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      'ポッドキャストの再生時に、ロック画面やメディアセンターで前へ・次への代わりに10秒巻き戻し・早送りコントロールを表示します。';
}

/// The translations for Japanese, as used in Japan (`ja_JP`).
class AppLocalizationsJaJp extends AppLocalizationsJa {
  AppLocalizationsJaJp() : super('ja_JP');

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => 'ライブラリ';

  @override
  String get tabMusic => '音楽';

  @override
  String get tabRssFeeds => 'RSSフィード';

  @override
  String get navSearch => '検索';

  @override
  String get navPlaylists => 'プレイリスト';

  @override
  String get navRemote => 'リモート';

  @override
  String get navSettings => '設定';

  @override
  String get nowPlaying => '再生中';

  @override
  String get play => '再生';

  @override
  String get pause => '一時停止';

  @override
  String get skipNext => '次へ';

  @override
  String get skipPrevious => '前へ';

  @override
  String get shuffle => 'シャッフル';

  @override
  String get repeat => 'リピート';

  @override
  String get queue => 'キュー';

  @override
  String get emptyLibrary => 'トラックがありません。メディアを取り込むか、リモートサーバーからダウンロードしてください。';

  @override
  String get importMedia => 'メディアを取り込む';

  @override
  String get scanLibrary => 'ライブラリをスキャン';

  @override
  String get unknownArtist => '不明なアーティスト';

  @override
  String get unknownAlbum => '不明なアルバム';

  @override
  String get unknownTitle => '不明なタイトル';

  @override
  String get artists => 'アーティスト';

  @override
  String get albums => 'アルバム';

  @override
  String get appearsOn => '参加作品';

  @override
  String get songs => '曲';

  @override
  String artistCount(int count) {
    return '$count人のアーティスト';
  }

  @override
  String albumCount(int count) {
    return '$count枚のアルバム';
  }

  @override
  String songCount(int count) {
    return '$count曲';
  }

  @override
  String get createPlaylist => 'プレイリストを作成';

  @override
  String get generateMoodPlaylist => 'ムードに基づくプレイリストを生成';

  @override
  String get importRemotePlaylist => 'サーバーからインポート';

  @override
  String get selectServer => 'サーバーを選択';

  @override
  String get noRemotePlaylistsFound => 'このサーバーにプレイリストが見つかりません。';

  @override
  String get noRemoteServersConfigured => 'リモートサーバーが設定されていません。';

  @override
  String get configureServerInRemote =>
      'プレイリストをインポートするには、リモートタブでサーバーを追加してください。';

  @override
  String get importPlaylist => 'プレイリストをインポート';

  @override
  String get importingPlaylist => 'プレイリストをインポート中...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count曲',
    );
    return 'プレイリスト「$name」をインポートしました ($_temp0)';
  }

  @override
  String get selectMood => 'ムードを選択';

  @override
  String get regeneratePlaylist => 'プレイリストを再生成';

  @override
  String get renamePlaylist => 'プレイリスト名を変更';

  @override
  String get deletePlaylist => 'プレイリストを削除';

  @override
  String get playlistName => 'プレイリスト名';

  @override
  String get addToPlaylist => 'プレイリストに追加';

  @override
  String get removeFromPlaylist => 'プレイリストから削除';

  @override
  String get emptyPlaylist => 'このプレイリストは空です。';

  @override
  String get remoteServers => 'リモートサーバー';

  @override
  String get addServer => 'サーバーを追加';

  @override
  String get serverType => 'サーバータイプ';

  @override
  String get token => 'トークン';

  @override
  String get editServer => 'サーバーを編集';

  @override
  String get host => 'ホスト';

  @override
  String get port => 'ポート';

  @override
  String get username => 'ユーザー名';

  @override
  String get password => 'パスワード';

  @override
  String get remoteRoot => 'リモートルート';

  @override
  String get testConnection => '接続をテスト';

  @override
  String get connectionSuccess => '接続に成功しました';

  @override
  String get connectionFailed => '接続に失敗しました';

  @override
  String get browse => '参照';

  @override
  String get download => 'ダウンロード';

  @override
  String get downloads => 'ダウンロード';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String get retry => '再試行';

  @override
  String get visualizer => 'ビジュアライザー';

  @override
  String get visualizerBars => 'バー';

  @override
  String get visualizerWaveform => '波形';

  @override
  String get visualizerCircular => '円形';

  @override
  String get visualizerAlbumArtBars => 'アルバムアートバー';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get themeSystem => 'システム';

  @override
  String get language => '言語';

  @override
  String get appearance => '外観';

  @override
  String get colorScheme => 'カラースキーム';

  @override
  String get playback => '再生';

  @override
  String get playbackSpeed => '再生速度';

  @override
  String get streamingQuality => 'ストリーミング品質';

  @override
  String get downloadQuality => 'ダウンロード品質';

  @override
  String get audioQualityLow => '低 (96 kbps)';

  @override
  String get audioQualityMedium => '中 (160 kbps)';

  @override
  String get audioQualityHigh => '高 (320 kbps)';

  @override
  String get audioQualityLossless => 'ロスレス';

  @override
  String get errorGeneric => '問題が発生しました';

  @override
  String get confirmDelete => '本当に削除しますか？';

  @override
  String get noServers => 'サーバーが設定されていません。';

  @override
  String get downloadQueued => 'ダウンロードをキューに追加しました';

  @override
  String get downloadComplete => 'ダウンロード完了';

  @override
  String get downloadFailed => 'ダウンロード失敗';

  @override
  String get search => '検索';

  @override
  String get tracks => 'トラック';

  @override
  String get settings => '設定';

  @override
  String get resumePlayback => '再生を再開';

  @override
  String get crossfade => 'クロスフェード';

  @override
  String get normalizeVolume => '音量を平準化';

  @override
  String get normalizeVolumeSubtitle => 'すべての曲で同じ音量レベルを設定';

  @override
  String get volumeLevel => '音量レベル';

  @override
  String get volumeLevelQuiet => '低め (-19 LUFS)';

  @override
  String get volumeLevelQuietDesc => 'ダイナミックレンジを最大限に維持。静かな環境に最適';

  @override
  String get volumeLevelNormal => '標準 (-14 LUFS)';

  @override
  String get volumeLevelNormalDesc => '標準。バランスの取れたダイナミックレンジと音量';

  @override
  String get volumeLevelLoud => '高め (-11 LUFS)';

  @override
  String get volumeLevelLoudDesc => 'ピークリミッター付きの高音量。騒がしい環境に最適';

  @override
  String get autoRegenerateMoodPlaylists => 'ムードプレイリストを自動再生成';

  @override
  String get downloadOverWifiOnly => 'Wi-Fi接続時のみダウンロード';

  @override
  String get downloadOverWifiOnlyDesc =>
      'バックグラウンドでのダウンロードおよび更新確認をWi-Fi接続時のみに制限します';

  @override
  String get downloadNotifications => 'ダウンロード通知';

  @override
  String get downloadNotificationsDesc => 'アプリ外でダウンロードの進行状況を表示';

  @override
  String get downloadNotificationStyle => '進行状況の表示形式';

  @override
  String get downloadNotificationStyleDesc => 'アプリ外でのダウンロード進行状況の表示方法を選択';

  @override
  String get downloadNotificationStyleNotifications => '通知';

  @override
  String get downloadNotificationStyleLiveActivities => 'ライブアクティビティ';

  @override
  String get maxConcurrentDownloads => '同時ダウンロード数の制限';

  @override
  String get hideIncompatibleFiles => '互換性のないファイルを非表示';

  @override
  String get hideIncompatibleFilesSubtitle =>
      'アプリで再生できないリモートブラウザ内のファイルを非表示にします';

  @override
  String get incompatibleFile => '互換性のないファイル';

  @override
  String get libraryAndPerformance => 'ライブラリとパフォーマンス';

  @override
  String get regenerateArtworkThumbnails => 'アートワークサムネイルの再生成';

  @override
  String get regenerateThumbnailsSubtitle =>
      'すべてのトラックの最適化されたサムネイル (128x128、512x512、2048x2048) を作成します';

  @override
  String get regeneratingThumbnails => 'バックグラウンドでサムネイルを再生成中...';

  @override
  String regeneratedThumbnailsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のトラックのサムネイルを再生成しました',
    );
    return '$_temp0';
  }

  @override
  String downloadingTab(int count) {
    return 'ダウンロード中 ($count)';
  }

  @override
  String queuedTab(int count) {
    return 'キュー済み ($count)';
  }

  @override
  String completedTab(int count) {
    return '完了 ($count)';
  }

  @override
  String get clearDownloadCache => 'ダウンロードキャッシュを消去';

  @override
  String get clearDownloadCacheSubtitle => 'データベースからすべての完了したダウンロード記録を削除します';

  @override
  String get downloadCacheCleared => 'ダウンロードキャッシュを消去しました';

  @override
  String queuedTracksCount(int count) {
    return '$count曲をキューに追加しました';
  }

  @override
  String get deleteTracks => 'トラックを削除';

  @override
  String confirmDeleteTracksCount(int count) {
    return 'これらの$count曲をディスクから永久に削除してもよろしいですか？';
  }

  @override
  String get editTags => 'タグを編集';

  @override
  String get musicBrainzInfo => 'MusicBrainz情報';

  @override
  String get toggleFilter => 'フィルターを切り替え';

  @override
  String get searchSongHint => '曲を検索...';

  @override
  String get genres => 'ジャンル';

  @override
  String get noTracksMatchFilter => 'フィルターに一致するトラックはありません';

  @override
  String discNumber(int number) {
    return 'ディスク $number';
  }

  @override
  String get options => 'オプション';

  @override
  String get trackInfo => 'トラック情報';

  @override
  String get musicBrainzEnterArtistAlbum =>
      'MusicBrainzから自動入力するには、アーティスト名とアルバム名を入力してください。';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return '\"$artist - $album\" のリリースがMusicBrainzで見つかりませんでした。';
  }

  @override
  String get selectRelease => 'リリースを選択';

  @override
  String tracksCount(int count) {
    return '$count曲';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return '\"$artist - $album\" のトラックがMusicBrainzで見つかりませんでした。';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    return 'MusicBrainzからメタデータを自動入力しました ($count曲一致)';
  }

  @override
  String get musicBrainzConnectionError =>
      'MusicBrainzに接続できません。インターネット接続を確認してください。';

  @override
  String musicBrainzFetchFailed(String error) {
    return 'MusicBrainzデータの取得に失敗しました: $error';
  }

  @override
  String get editTrackTags => 'トラックタグを編集';

  @override
  String editTagsCount(int count) {
    return 'タグを編集 ($count曲)';
  }

  @override
  String get autoFill => '自動入力';

  @override
  String get title => 'タイトル';

  @override
  String get titleCannotBeEditedMulti => '複数トラックのタイトルは編集できません';

  @override
  String get artist => 'アーティスト';

  @override
  String get album => 'アルバム';

  @override
  String get trackNumberLabel => 'トラック番号';

  @override
  String get notApplicableMultiSelect => '複数選択時は利用不可';

  @override
  String get discNumberLabel => 'ディスク番号';

  @override
  String get genre => 'ジャンル';

  @override
  String get explicitContent => '不適切なコンテンツ';

  @override
  String updatedTagsCount(int count) {
    return '$count曲のタグを更新しました';
  }

  @override
  String get addToQueue => 'キューに追加';

  @override
  String get failedToRecognizeFileFormat => 'ファイル形式を認識できませんでした';

  @override
  String addedToQueue(String title) {
    return '\"$title\"をキューに追加しました';
  }

  @override
  String get hide => '非表示';

  @override
  String trackHidden(String title) {
    return '\"$title\"を非表示にしました';
  }

  @override
  String get reorder => '並べ替え';

  @override
  String get goToAlbum => 'アルバムへ移動';

  @override
  String get goToArtist => 'アーティストへ移動';

  @override
  String get saveToLibrary => 'ライブラリに保存';

  @override
  String get close => '閉じる';

  @override
  String countryLabel(String country) {
    return '国: $country';
  }

  @override
  String get noMusicBrainzData => 'MusicBrainzデータが見つかりません。';

  @override
  String get artistInfo => 'アーティスト情報';

  @override
  String get albumInfo => 'アルバム情報';

  @override
  String lengthLabel(String length) {
    return '長さ: $length';
  }

  @override
  String releasedLabel(String date) {
    return 'リリース日: $date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のファイルをダウンロード用にキューに追加しました',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => '切断';

  @override
  String get confirmDisconnectServer => 'このリモートサーバーから切断してもよろしいですか？';

  @override
  String get filePickerTimeout =>
      'ファイルピッカーがタイムアウトしたか、ファイルにアクセスできませんでした。ファイルが端末内にローカル保存されているか確認してください。';

  @override
  String get filePickerInaccessible =>
      '選択したファイルにアクセスできませんでした。ファイルが端末内にローカル保存されているか確認してください。';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のファイルをインポート中 ($skipped件のアクセスできないファイルをスキップ)',
    );
    return '$_temp0';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のファイルをインポート中...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return 'ファイルピッカーエラー: $error';
  }

  @override
  String get importingMusic => '音楽をインポート中';

  @override
  String selectedCount(int count) {
    return '$count件選択中';
  }

  @override
  String get deselectAll => '選択解除';

  @override
  String get selectAll => 'すべて選択';

  @override
  String get trash => 'ゴミ箱';

  @override
  String get queueIsEmpty => 'キューは空です';

  @override
  String get playNext => '次に再生';

  @override
  String playingNextTrack(String title) {
    return '次に再生: $title';
  }

  @override
  String get uploadImage => '画像をアップロード';

  @override
  String get removeImage => '画像を削除';

  @override
  String get playlistImageUploaded => 'プレイリスト画像をアップロードしました';

  @override
  String failedToUploadImage(String error) {
    return '画像のアップロードに失敗しました: $error';
  }

  @override
  String get playlistImageRemoved => 'プレイリスト画像を削除しました';

  @override
  String failedToRemoveImage(String error) {
    return '画像の削除に失敗しました: $error';
  }

  @override
  String get coverImage => 'カバー画像';

  @override
  String get remove => '削除';

  @override
  String get containerBgImage => '背景画像';

  @override
  String get reorderPlaylist => 'プレイリストを並べ替え';

  @override
  String get noTracksInPlaylist => 'プレイリストにトラックがありません';

  @override
  String addedTracksToPlaylist(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$nameに$count曲を追加しました',
    );
    return '$_temp0';
  }

  @override
  String get noActiveDownloads => 'アクティブなダウンロードはありません';

  @override
  String get noQueuedDownloads => 'キュー内のダウンロードはありません';

  @override
  String get waitingInQueue => 'キューで待機中...';

  @override
  String get noCompletedDownloads => '完了したダウンロードはありません';

  @override
  String get completedTapToPlay => '完了 · タップして再生';

  @override
  String playingFile(String fileName) {
    return '再生中: $fileName';
  }

  @override
  String get songFileNotFound => 'ライブラリに曲ファイルが見つかりません';

  @override
  String get importingMedia => 'メディアをインポート中...';

  @override
  String get importFiles => 'ファイルをインポート';

  @override
  String queuedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count曲をキューに追加しました',
    );
    return '$_temp0';
  }

  @override
  String trashedTracks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count曲をゴミ箱に移動しました',
    );
    return '$_temp0';
  }

  @override
  String deletedTracksFromDisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count曲をディスクから削除しました',
    );
    return '$_temp0';
  }

  @override
  String get searchArtistHint => 'アーティストを検索...';

  @override
  String get noArtistsMatchFilter => 'フィルターに一致するアーティストはありません';

  @override
  String get noAlbumsMatchFilter => 'フィルターに一致するアルバムはありません';

  @override
  String get editArtistInfo => 'アーティスト情報を編集';

  @override
  String get biography => 'バイオグラフィー';

  @override
  String get profilePicture => 'プロフィール写真';

  @override
  String get change => '変更';

  @override
  String get setCover => 'カバーを設定';

  @override
  String get setBackground => '背景を設定';

  @override
  String get suggestedBandcampSquare => '提案されたBandcampの写真 (正方形優先)';

  @override
  String get suggestedBandcampRect => '提案されたBandcampの写真 (長方形優先)';

  @override
  String get suggestedPhotos => 'おすすめの写真';

  @override
  String artistImageUploaded(String artist) {
    return '$artistのアーティスト画像をアップロードしました';
  }

  @override
  String artistImageRemoved(String artist) {
    return '$artistのアーティスト画像を削除しました';
  }

  @override
  String get queueArtist => 'アーティストをキューに追加';

  @override
  String get uploadArtistImage => 'アーティスト画像をアップロード';

  @override
  String get removeArtistImage => 'アーティスト画像を削除';

  @override
  String get changeLinkedWebsite => 'リンクされたウェブサイトを変更';

  @override
  String get linkArtistWebsite => 'アーティストのウェブサイトをリンク';

  @override
  String get refreshArtistInfo => 'アーティスト情報を更新';

  @override
  String get select => '選択';

  @override
  String get trashTracks => 'トラックをゴミ箱に移動';

  @override
  String linkArtistTitle(String artist) {
    return '$artistをリンク';
  }

  @override
  String get linkArtistPrompt =>
      'このアーティストとリンクするMusicBrainzのURL/MBIDまたはBandcampのURLを入力してください:';

  @override
  String get urlOrMbidLabel => 'URLまたはMBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... または MBID または BandcampのURL';

  @override
  String get linkingArtistInfo => 'アーティスト情報をリンクおよび取得中...';

  @override
  String errorLinkingArtist(String error) {
    return 'アーティストのリンクエラー: $error';
  }

  @override
  String get successfullyLinkedArtist => 'アーティストのリンクに成功しました';

  @override
  String get link => 'リンク';

  @override
  String get refreshingArtistInfo => 'アーティスト情報を更新中...';

  @override
  String errorRefreshingArtist(String error) {
    return 'アーティスト情報の更新エラー: $error';
  }

  @override
  String get successfullyRefreshedArtist => 'アーティスト情報の更新に成功しました';

  @override
  String get importCompleted => 'インポートが正常に完了しました';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count曲',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · ダウンロード中';
  }

  @override
  String get newestAdded => '新しく追加された順';

  @override
  String get oldestAdded => '古く追加された順';

  @override
  String get sortPlaylist => 'プレイリストを並べ替える';

  @override
  String votes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '票',
      one: '票',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzReturnedMultipleGenres =>
      'MusicBrainzから複数のジャンルが返されました。トラックタグのメインジャンルを選択してください：';

  @override
  String get apply => '適用';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'カバーアート $count枚',
    );
    return '$_temp0';
  }

  @override
  String get allTags => 'すべてのタグ';

  @override
  String get addTag => 'タグを追加';

  @override
  String get tagName => 'タグ名';

  @override
  String get tagHint => '例: COMMENT';

  @override
  String get value => '値';

  @override
  String get savedLocally => 'デバイスに保存済み';

  @override
  String get remoteLocation => 'リモートサーバーに保存済み';

  @override
  String get addToLibrary => 'ライブラリに追加';

  @override
  String get addedToLibrary => 'ライブラリに追加しました';

  @override
  String get queued => '待機中';

  @override
  String get noDownloads => 'ダウンロードなし';

  @override
  String get currentDirectory => '現在のディレクトリ';

  @override
  String get crashReporting => 'クラッシュレポート';

  @override
  String get crashReportingSubtitle => 'アプリの改善のため、匿名のクラッシュレポートを送信します。';

  @override
  String get crashReportingDialogMessage =>
      '問題が発生した際に匿名のクラッシュレポートを送信してEmber Audioの改善にご協力ください。個人情報は記録されません。';

  @override
  String get decline => '辞退';

  @override
  String get accept => '同意';

  @override
  String get cropPositionProfilePicture => 'プロフィール写真を配置';

  @override
  String get cropPositionImage => '画像を配置';

  @override
  String get cropPositionContainerBackground => '背景を配置';

  @override
  String get customTag => 'カスタムタグ';

  @override
  String get removeTag => 'タグを削除';

  @override
  String get playlistDescription => '説明';

  @override
  String get statusRunning => '実行中';

  @override
  String get statusQueued => '待機中';

  @override
  String get statusFailed => '失敗';

  @override
  String get statusCompleted => '完了';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => 'カラーモード';

  @override
  String get layoutMode => 'レイアウトモード';

  @override
  String get layoutList => 'リストレイアウト';

  @override
  String get layoutTile => 'タイルレイアウト';

  @override
  String get density => '表示密度';

  @override
  String get densitySpacious => 'ゆったり';

  @override
  String get densitySpaciousSubtitle => '要素間のスペースを広く確保します。大画面に最適です。';

  @override
  String get densityNormal => '標準';

  @override
  String get densityNormalSubtitle => 'バランスの取れた標準的な配置です。中型画面に最適です。';

  @override
  String get densityCompact => 'コンパクト';

  @override
  String get densityCompactSubtitle =>
      '要素間のスペースを最小限にします。リストにアートワークを表示しません。小画面に最適です。';

  @override
  String get privacyAndDiagnostics => 'プライバシーと診断';

  @override
  String get welcomeBack => 'おかえりなさい。';

  @override
  String get splashWarmingUp => '準備中...';

  @override
  String get highQualityAudio => 'ハイレゾ・高音質オーディオ';

  @override
  String get errorUnexpected => '予期せぬエラー';

  @override
  String get errorDatabase => 'データベースエラー';

  @override
  String get errorFile => 'ファイルエラー';

  @override
  String get errorNetwork => 'ネットワークエラー';

  @override
  String get errorRemote => 'リモートエラー';

  @override
  String get errorPlayback => '再生エラー';

  @override
  String get errorValidation => '検証エラー';

  @override
  String get errorNotFound => '見つかりません';

  @override
  String get sort => 'ソート';

  @override
  String get privacyPolicyTitle => 'プライバシーポリシーとデータ権限';

  @override
  String get privacyPolicySubtitle => 'GDPR、CCPA開示事項およびオフラインデータ権限を表示';

  @override
  String get privacyPolicyOfflineTitle => 'プライバシーとオフラインファースト設計';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audioはオフライン優先の音楽プレーヤーとして設計されています。メディアライブラリ、再生回数、プレイリスト、設定はデバイス上の暗号化されたSQLiteデータベースにローカル保存されます。';

  @override
  String get privacyPolicyGdprTitle => 'GDPRおよびCCPAへの準拠';

  @override
  String get privacyPolicyGdprBody =>
      '• データの所有権：ユーザーデータを販売、賃貸、または収益化することはありません。\n• テレメトリとクラッシュログ：Firebase Crashlyticsによるクラッシュ報告は完全に任意です。設定 > プライバシーと診断からいつでも変更できます。\n• 消去権：ローカルアプリデータを削除するとデバイス上のメディアファイルおよびキャッシュデータが直ちに削除され、設定の「ダウンロードキャッシュをクリア」はデータベースからダウンロードファイル記録を削除します。';

  @override
  String get privacyPolicySafeHarborTitle => '著作権セーフハーバーおよびリモート同期利用規約';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audioはクライアントメディアプレーヤーユーティリティです。リモート接続機能（SFTP、Subsonic、Plex）は、個人のホームサーバー（NAS）および合法的に取得したメディアライブラリのストリーミングおよび管理のために設計されています。Ember Audioは著作権で保護されたコンテンツをホスト、インデックス作成、または配信しません。';

  @override
  String get privacyPolicyThirdPartyTitle => 'サードパーティサービスとメタデータ';

  @override
  String get privacyPolicyThirdPartyBody =>
      'アーティストおよびアルバムのメタデータ検索は、許可された公開REST API（MusicBrainzおよびCover Art Archive）を通じて処理されます。MetaBrainz Foundationの商標およびオープンメタデータはCC0 / Creative Commonsライセンスの下でクレジットされています。';

  @override
  String get aboutAndLegalTitle => 'Emberについておよび商標';

  @override
  String get aboutAndLegalSubtitle => 'データクレジット、商標通知、およびオープンソースライセンス';

  @override
  String get aboutMetadataCreditsTitle => '音楽メタデータおよびデータクレジット';

  @override
  String get aboutMetadataCreditsBody =>
      'MusicBrainz / MetaBrainz FoundationからCreative Commons CC0ライセンスの下で提供されたアーティスト、アルバム、トラックのメタデータ。';

  @override
  String get aboutTrademarkNoticesTitle => '商標通知';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlayは、米国およびその他の国で登録されたApple Inc.の商標です。\n• Android AutoはGoogle LLCの商標です。\n• MusicBrainzおよびMetaBrainzはMetaBrainz Foundation Inc.の登録商標です。\n• FFmpegはFFmpegプロジェクトの創始者であるFabrice Bellardの商標です。';

  @override
  String get openSourceLicenses => 'オープンソースライセンス';

  @override
  String get remoteServerNotice =>
      '注：リモート接続（SFTP、Subsonic、Plex）は、個人のホームサーバー（NAS）および許可されたメディアライブラリからのストリーミング専用です。';

  @override
  String get importTracksPromptTitle => 'トラックをライブラリに追加しますか？';

  @override
  String get importTracksPromptBody => 'このリモートサーバーで見つかったすべてのトラックをライブラリに追加しますか？';

  @override
  String get importTracksButton => 'トラックを追加';

  @override
  String get importTracksNotNow => '後で';

  @override
  String get importFoundTracks => '見つかったトラックを追加';

  @override
  String tracksImportedSuccess(int count) {
    return '$count曲のトラックを正常に追加しました';
  }

  @override
  String get remoteImports => 'インポート';

  @override
  String get noImports => 'インポート履歴はありません';

  @override
  String get clearImportHistory => '完了したインポートをクリア';

  @override
  String importProgress(int processed, int total) {
    return '$total曲中$processed曲をインポート済み';
  }

  @override
  String get importingServer => 'サーバーをインデックス中...';

  @override
  String importErrors(int count) {
    return '$count件のエラー';
  }

  @override
  String get viewImportProgress => '進捗状況を表示';

  @override
  String importStarted(String serverName) {
    return '$serverNameのインポートを開始しました';
  }

  @override
  String get resumeImport => 'インポートを再開';

  @override
  String get importCancelled => 'インポートが取り消されました';

  @override
  String get skippingExistingTracks => '追加済みのトラックをスキップ中...';

  @override
  String get unsubscribePodcast => 'ポッドキャストの登録解除';

  @override
  String confirmUnsubscribePodcast(String title) {
    return '「$title」の登録を解除してもよろしいですか？';
  }

  @override
  String get unsubscribe => '登録解除';

  @override
  String get deleteDownload => 'ダウンロードを削除';

  @override
  String get markAsPlayed => '再生済みにする';

  @override
  String get unhide => '再表示';

  @override
  String get unsubscribeRssFeed => 'RSSフィードの登録解除';

  @override
  String get sortEpisodes => 'エピソードを並べ替え';

  @override
  String get sortNewestFirst => '新しい順';

  @override
  String get sortOldestFirst => '古い順';

  @override
  String get noEpisodesInFeed => 'このRSSフィードにはエピソードが見つかりませんでした。';

  @override
  String get addRssPodcastFeed => 'RSSポッドキャストフィードを追加';

  @override
  String get enterRssFeedUrlDescription =>
      'ポッドキャストを購読するにはRSSフィードのURLを入力してください:';

  @override
  String get feedUrl => 'フィードURL';

  @override
  String get orPickPopularFeed => 'または人気のフィードを選択:';

  @override
  String get subscribe => '購読';

  @override
  String get playLatestEpisode => '最新エピソードを再生';

  @override
  String get addRssFeed => 'RSSフィードを追加';

  @override
  String get noRssFeedsSubscribed => '購読中のRSSフィードはありません';

  @override
  String get subscribeRssFeedsDescription =>
      'ポッドキャストRSSフィードを購読して、Ember Audioで直接エピソードを再生できます。';

  @override
  String get subscribedPodcasts => '購読中のポッドキャスト';

  @override
  String subscribedPodcastsCount(int count) {
    return '購読中のポッドキャスト ($count)';
  }

  @override
  String get refreshAllFeeds => 'すべてのフィードを更新';

  @override
  String get podcast => 'ポッドキャスト';

  @override
  String episodeCount(int count) {
    return '$count件のエピソード';
  }

  @override
  String get episodes => 'エピソード';

  @override
  String get rssCheckNewEpisodes => 'バックグラウンドで新しいエピソードを確認';

  @override
  String get rssCheckNewEpisodesDesc => 'バックグラウンドで購読中のフィードの新しいエピソードを定期的に確認します';

  @override
  String get rssCheckFrequency => '確認頻度';

  @override
  String get rssCheckFrequencyDesc => 'バックグラウンドで新着エピソードを確認する頻度';

  @override
  String get rssInterval15Min => '15分';

  @override
  String get rssInterval30Min => '30分';

  @override
  String get rssInterval1Hour => '1時間';

  @override
  String get rssInterval4Hours => '4時間';

  @override
  String get rssInterval6Hours => '6時間';

  @override
  String get rssInterval12Hours => '12時間';

  @override
  String get rssIntervalOncePerDay => '1日1回';

  @override
  String get rssShowNotification => '新しいエピソードの通知を表示';

  @override
  String get rssShowNotificationDesc => '購読中のフィードで新しいエピソードが公開されたときに通知します';

  @override
  String get rssAutoDownload => '新しいエピソードを自動ダウンロード';

  @override
  String get rssAutoDownloadDesc =>
      '購読中のフィードで新しいエピソードが見つかったときに音声ファイルをダウンロードします';

  @override
  String get deleteCompletedPodcastDownloads => '再生済みのポッドキャストエピソードを削除';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      '再生後に端末からローカル音声ファイルを削除します。エピソードはストリーミング用にフィードに残ります。';

  @override
  String get lyrics => '歌詞';

  @override
  String get lyricsSynced => '同期済み';

  @override
  String get lyricsUnsynced => '未同期';

  @override
  String get noLyricsFound => '歌詞が見つかりません';

  @override
  String get selectLrcFile => '.lrcファイルを選択';

  @override
  String get backToPlayer => 'プレーヤーに戻る';

  @override
  String get setLyricsManually => '歌詞を手動で設定';

  @override
  String get setLyricsFile => '歌詞ファイルを設定（未同期/同期済み *.lrc）';

  @override
  String get lyricsFileLoadedSuccess => '歌詞ファイルが正常に読み込まれました';

  @override
  String failedToLoadLyrics(String error) {
    return '歌詞の読み込みに失敗しました: $error';
  }

  @override
  String get assignLyricsToTrack => 'トラックに歌詞を割り当て';

  @override
  String get searchTracksHint => 'トラックを検索...';

  @override
  String lyricsAssignedToTrack(String title) {
    return '「$title」に歌詞を割り当てました';
  }

  @override
  String failedToAssignLyrics(String error) {
    return '歌詞の割り当てに失敗しました: $error';
  }

  @override
  String failedToLoadTracks(String error) {
    return 'トラックの読み込みに失敗しました: $error';
  }

  @override
  String get unexpectedErrorOccurred => '予期しないエラーが発生しました';

  @override
  String get lyricsSavedSuccess => '歌詞が正常に保存されました';

  @override
  String failedToSaveLyrics(String error) {
    return '歌詞の保存に失敗しました: $error';
  }

  @override
  String editLyricsTitle(String title) {
    return '歌詞を編集 - $title';
  }

  @override
  String get addLyricLine => '歌詞の行を追加';

  @override
  String get saveLyrics => '歌詞を保存';

  @override
  String get setCurrentScrubberTime => '現在の再生位置の時間を設定';

  @override
  String get lyricLineTextHint => '歌詞のテキスト...';

  @override
  String get deleteLine => '行を削除';

  @override
  String get notAvailableOffline => 'オフラインでは利用できません';

  @override
  String trackCount(int count) {
    return '$count曲';
  }

  @override
  String get selectTrackToAssignLyrics => 'この歌詞を割り当てるトラックを選択してください';

  @override
  String get justNow => 'たった今';

  @override
  String minutesAgo(int count) {
    return '$count分前';
  }

  @override
  String hoursAgo(int count) {
    return '$count時間前';
  }

  @override
  String get yesterday => '昨日';

  @override
  String get offloadUnusedDownloads => '未使用のダウンロードをオフロード';

  @override
  String get offloadUnusedDownloadsSubtitle =>
      '一定期間再生されていないダウンロード済みの曲やポッドキャストを自動的にオフロードします';

  @override
  String get libraryGrouping => 'ライブラリのグループ化';

  @override
  String get libraryGroupingSubtitle =>
      'ライブラリ内のアーティストをトラックのアーティストまたはアルバムアーティストでグループ化します';

  @override
  String get libraryGroupArtist => 'アーティスト';

  @override
  String get libraryGroupAlbumArtist => 'アルバムアーティスト';

  @override
  String get offloadNever => 'オフ';

  @override
  String get offload1Week => '1週間';

  @override
  String get offload1Month => '1ヶ月';

  @override
  String get offload6Months => '6ヶ月';

  @override
  String get offload1Year => '1年以上';

  @override
  String get viewTrash => 'ゴミ箱を表示';

  @override
  String get viewTrashSubtitle => '削除対象としてマークされた曲を表示・管理';

  @override
  String get restore => '復元';

  @override
  String get restoreTracks => '曲を復元';

  @override
  String restoredTracks(int count) {
    return '$count曲を復元しました';
  }

  @override
  String get deletePermanently => '完全に削除';

  @override
  String get trashEmpty => 'ゴミ箱は空です';

  @override
  String get trashEmptySubtitle => 'ゴミ箱に移動した曲は7日間保持された後に完全削除されます';

  @override
  String trashDaysRemaining(int count) {
    return '完全削除まであと$count日';
  }

  @override
  String trashHoursRemaining(int count) {
    return '完全削除まであと$count時間';
  }

  @override
  String trashMinutesRemaining(int count) {
    return '完全削除まであと$count分';
  }

  @override
  String get trashDeletingSoon => 'まもなく削除されます';

  @override
  String get showcaseSkip => 'スキップ';

  @override
  String get showcaseNext => '次へ';

  @override
  String get showcaseLibraryTabsDesc => '曲、アルバム、アーティスト、ジャンル表示を切り替えます。';

  @override
  String get showcaseFilterDesc => 'アルバム名、アーティスト、タグでライブラリを絞り込みます。';

  @override
  String get showcaseLibraryMixtapeDesc =>
      '共同Mixtapeセッションを開始または参加して、友達と再生を同期します。';

  @override
  String get showcaseImportMediaDesc => '端末のフォルダやリモートサーバーから音声ファイルをスキャンして追加します。';

  @override
  String get showcaseSearchDesc => '音楽コレクション全体から曲、アルバム、アーティストを検索します。';

  @override
  String get showcaseArtistHeaderDesc => 'アーティストの曲を再生、シャッフル、または詳細を編集します。';

  @override
  String get showcaseArtistAlbumsFilterDesc => 'アーティストのアルバム一覧をすばやく絞り込みます。';

  @override
  String get showcaseAlbumHeaderDesc => 'アルバム内の曲を再生、シャッフル、またはタグ情報を編集します。';

  @override
  String get showcaseAlbumTracksFilterDesc => 'このアルバム内の曲をすばやく絞り込みます。';

  @override
  String get showcaseTrashDesc => 'ゴミ箱内の曲を選択してライブラリに復元するか、完全に削除します。';

  @override
  String get showcasePlaylistsAddDesc =>
      '標準プレイリストやAIによる気分に合わせたスマートプレイリストを作成します。';

  @override
  String get showcasePlaylistHeaderDesc => 'プレイリストの再生、シャッフル、名前変更、エクスポートを行います。';

  @override
  String get showcasePlaylistFilterDesc => 'プレイリスト内の曲を検索・並び替えます。';

  @override
  String get showcaseNowPlayingScrubberDesc => '再生位置のシークや曲の再生時間をリアルタイムで確認します。';

  @override
  String get showcaseNowPlayingControlsDesc =>
      '再生、一時停止、曲送り、シャッフルやリピートの切り替えを行います。';

  @override
  String get showcaseNowPlayingQueueDesc => '再生キューを開いて、次の曲の確認・並び替え・管理を行います。';

  @override
  String get showcaseNowPlayingLyricsDesc =>
      '楽曲の同期歌詞の表示や、ポッドキャストのエピソードメモを表示します。';

  @override
  String get showcaseNowPlayingSleepTimerDesc =>
      '指定時間後またはトラック終了時に再生を停止するスリープタイマーを設定します。';

  @override
  String get showcaseLrcTrackPickerDesc => 'このLRC歌詞ファイルを紐付けるライブラリの曲を検索します。';

  @override
  String get showcaseLyricsSaveDesc => '同期したLRCタイムスタンプを曲タグまたはファイルに保存します。';

  @override
  String get showcaseLyricsWaveformDesc => '音声波形をスクラブしてタイムスタンプのタイミングを微調整します。';

  @override
  String get showcaseLyricsLinesDesc => '行をタップして再生に合わせてリアルタイムに歌詞を同期します。';

  @override
  String get showcaseRemoteAddServerDesc =>
      'WebDAV、Subsonic、Plexなどのリモート配信サーバーを追加します。';

  @override
  String get showcaseRemoteServersDesc =>
      'リモートライブラリのブラウズ、ストリーミング再生、オフライン保存を行います。';

  @override
  String get showcaseRemoteServerTypeDesc =>
      'プロトコルを選択: SSH直接アクセスのSFTP、Subsonic、Plexなど。';

  @override
  String get showcaseRemoteBrowsePathDesc => '現在のリモートディレクトリパスとサーバー名。';

  @override
  String get showcaseRemoteBrowseActionsDesc =>
      'リモートの音声ファイルをライブラリに取り込むか、ダウンロード状況を確認します。';

  @override
  String get showcaseRemoteDownloadsDesc => 'ダウンロード中の曲、待機中、失敗、完了した曲の状況を管理します。';

  @override
  String get showcaseRemoteImportsDesc =>
      'バックグラウンド同期、タグ情報抽出、リモート曲インデックスの進捗を確認します。';

  @override
  String get showcaseRssFeedHeaderDesc =>
      'ポッドキャスト詳細の確認、最新エピソードの再生、フィード情報の更新を行います。';

  @override
  String get showcaseRssFeedSearchDesc => 'エピソードの検索や配信日による並び替えを行います。';

  @override
  String get showcaseAppearanceThemeDesc => 'システム設定連動、ライトモード、ダークモードから選択します。';

  @override
  String get showcaseAppearanceLayoutDesc =>
      'コンパクトなリスト表示とリッチなメディアタイル表示を切り替えます。';

  @override
  String get showcaseColorSchemeDesc => 'Ember Audio全体のアクセントカラーパレットを選択します。';

  @override
  String get showcaseVisualizerStyleDesc =>
      'バー、波形、円形スペクトラム、アルバムアートバーからビジュアライザーを選択します。';

  @override
  String get showcasePlaybackQualityDesc => 'リモート再生時の標準ストリーミング品質を設定します。';

  @override
  String get showcasePlaybackBehaviorDesc => '再生位置の復元や曲間のクロスフェードを有効化します。';

  @override
  String get showcaseDownloadsQualityDesc => 'オフライン保存時の音声フォーマットとビットレートを設定します。';

  @override
  String get showcaseDownloadsConcurrencyDesc =>
      '同時ダウンロード数を制限して帯域とバッテリーを節約します。';

  @override
  String get showcaseRssAutoCheckDesc => '登録したポッドキャストの新着エピソードを定期的に自動確認します。';

  @override
  String get showcaseRssAutoDownloadDesc => '新着エピソードが公開された際に自動で端末に保存します。';

  @override
  String get showcaseOffloadDownloadsDesc =>
      '一定期間再生されていないダウンロード曲を自動削除して空き容量を確保します。';

  @override
  String get showcaseTrashBinDesc => '削除された曲の管理、復元、またはゴミ箱の完全削除を行います。';

  @override
  String get showcaseCrashReportingDesc => '匿名のクラッシュ報告と診断ログの送信を設定します。';

  @override
  String get showcaseMixtapeHostDesc =>
      '共同リスニングセッションを主催して、音楽をブロードキャストし友達と再生を同期します。';

  @override
  String get showcaseMixtapeJoinDesc =>
      '6桁のPINコードまたはQRコードでMixtapeセッションに参加し、リアルタイムで一緒に聴きます。';

  @override
  String get showcaseEqualizerEnableDesc => 'カスタムイコライザーとDSPサウンド処理を有効または無効にします。';

  @override
  String get showcaseEqualizerPresetsDesc =>
      'Bass Boost、Vocal、Rockなどのプリセットを選択するか、カスタムプリセットを保存します。';

  @override
  String get showcaseEqualizerBandsDesc => '周波数スライダーを微調整して、お好みの音質に仕上げます。';

  @override
  String get showcaseScrobblingLastFmDesc =>
      'Last.fmアカウントと連携して、再生履歴を自動記録し同期します。';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      'ListenBrainzユーザートークンを入力して、オープンな再生データを送信し音楽統計を発見します。';

  @override
  String get showcaseNowPlayingSpeedDesc => '再生速度を0.5倍から2.0倍まで調整します。';

  @override
  String get showcaseAppearanceDensityDesc => 'リストやコントロールの情報密度と表示間隔を設定します。';

  @override
  String get showcasePlaybackCrossfadeDesc => '曲間のクロスフェードを有効にして、スムーズに曲を切り替えます。';

  @override
  String get showcasePlaybackNormalizeDesc => '音量を自動的に均一化し、アルバム間の急激な音量差を防ぎます。';

  @override
  String get showcasePlaybackMoodPlaylistDesc =>
      'リスニングの好みに合わせてムードプレイリストを自動更新します。';

  @override
  String get showcasePlaybackOfflineOnlyDesc =>
      'Wi-Fi未接続時はダウンロード済みの曲のみ再生するように制限します。';

  @override
  String get showcasePlaybackEqualizerDesc =>
      'グラフィックイコライザーを開き、周波数、プリセット、低音強化を調整します。';

  @override
  String get showcaseDownloadsWifiOnlyDesc =>
      'ダウンロードと更新確認をWi-Fi接続時のみに制限してモバイル通信量を節約します。';

  @override
  String get showcaseDownloadsNotificationsDesc =>
      'ダウンロードの進行状況を通知やライブアクティビティで確認します。';

  @override
  String get showcaseDownloadsIncompatibleDesc =>
      'プレーヤーで非対応のメディアファイルをサーバーブラウズ時に自動除外します。';

  @override
  String get showcaseDownloadsDeleteCompletedDesc =>
      '再生が完了したポッドキャストのダウンロードファイルを自動的に削除します。';

  @override
  String get showcaseDownloadsClearCacheDesc =>
      'キャッシュや完了したダウンロードをクリアしてデバイスの空き容量を増やします。';

  @override
  String get showcaseRssFrequencyDesc => 'ポッドキャストの新着エピソードを確認する間隔を選択します。';

  @override
  String get showcaseRssNotificationDesc =>
      '新着ポッドキャストエピソードが公開された際にプッシュ通知を受け取ります。';

  @override
  String get showcaseLibraryGroupingDesc =>
      'アーティストの分類基準を曲のアーティストまたはアルバムアーティストから選択します。';

  @override
  String get showcaseRegenerateThumbnailsDesc =>
      'キャッシュされたアルバムアートのサムネイルを再生成してライブラリの読み込みを改善します。';

  @override
  String get showcasePrivacyPolicyDesc => 'データセキュリティに関する明確なプライバシーポリシーを確認します。';

  @override
  String get showcaseTermsOfUseDesc => '標準Apple使用許諾契約（EULA）および利用規約を表示します。';

  @override
  String get showcaseAboutLegalDesc => 'アプリのバージョン、オープンソースライセンス、法的情報を確認します。';

  @override
  String get showcaseExportDiagnosticsDesc =>
      '診断ログとデバイス状態を書き出してトラブルシューティングに役立てます。';

  @override
  String get showcaseResetToursDesc => 'すべての機能ツアーをリセットして、オンボーディングガイドを再表示します。';

  @override
  String get showcaseScrobblePrefsDesc =>
      'ポッドキャストのスクロブル設定を管理し、Wi-Fi接続時のみに制限します。';

  @override
  String get showcaseScrobbleQueueDesc => '同期待ちのスクロブルキューを確認し、今すぐ手動で送信します。';

  @override
  String get showcaseEqualizerToneDesc =>
      '専用スライダーで低音（バスブースト）や高音（トレブル）を個別に調整します。';

  @override
  String get showcaseMiniPlayerFavoriteDesc =>
      'ハートアイコンをタップして、この曲をお気に入りにすばやく追加または削除します。';

  @override
  String get showcaseAlbumFavoriteDesc =>
      'ハートアイコンをタップして、このアルバムをお気に入りにすばやく追加または削除します。';

  @override
  String get resetFeatureTours => '機能ツアーをリセット';

  @override
  String get resetFeatureToursSubtitle => 'すべての画面で初回機能ガイドを再表示します';

  @override
  String get featureToursResetSuccess => '機能ツアーをリセットしました。各画面で再度表示されます。';

  @override
  String get pauseEpisode => 'エピソードを一時停止';

  @override
  String noEpisodesMatching(String query) {
    return '「$query」に一致するエピソードはありません';
  }

  @override
  String podcastEpisodeCount(int count) {
    return '$countエピソード';
  }

  @override
  String get pullDownToRefreshFeed => '下にスワイプしてフィードを更新';

  @override
  String get episodeDescription => 'エピソードの説明';

  @override
  String get noDescriptionAvailable => 'このエピソードの説明はありません。';

  @override
  String get enableNotifications => '通知を有効にする';

  @override
  String get disableNotifications => '通知を無効にする';

  @override
  String get enableAutoDownload => '自動ダウンロードを有効にする';

  @override
  String get disableAutoDownload => '自動ダウンロードを無効にする';

  @override
  String get viewDescription => '説明を表示';

  @override
  String get viewDownloaded => 'ダウンロード済みを表示';

  @override
  String get viewAll => 'すべて表示';

  @override
  String get downloaded => 'ダウンロード済み';

  @override
  String get noDownloadedEpisodes => 'ダウンロード済みのエピソードはありません';

  @override
  String get proUnlockedTitle => '🔥 Ember Proへようこそ！Cloud Mixtapesが利用可能になりました。';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated =>
      '全てのプレミアム機能がアンロックされました。クラウドリレーで友達とジャムセッションを楽しもう！';

  @override
  String get proPaywallHeadline => 'どこからでも\nCloud Mixtapesをホスト';

  @override
  String get proPaywallSubheadline => 'Wi-Fiやモバイル回線を問わず、設定不要で友達と一緒に音楽を楽しめます。';

  @override
  String get proFeatureCrossNetworkRelayTitle => 'クロスネットワークリレー';

  @override
  String get proFeatureCrossNetworkRelayDesc =>
      'あらゆるネットワークから6文字のルームコードですぐに参加できます。';

  @override
  String get proFeatureSyncPlaybackTitle => '50ms未満の同期再生';

  @override
  String get proFeatureSyncPlaybackDesc =>
      'Cloudflare Durable Objectsを採用し、遅延のないキューイングと投票を実現。';

  @override
  String get proFeatureArtworkStreamingTitle => 'ライブアートワーク配信';

  @override
  String get proFeatureArtworkStreamingDesc =>
      '高解像度のアルバムサムネイルを自動でエンコードして参加者に配信します。';

  @override
  String get proFeatureUnlimitedFriendsTitle => '友達の参加人数無制限';

  @override
  String get proFeatureUnlimitedFriendsDesc => 'Proが必要なのはホストのみ。友達は全員無料で参加できます。';

  @override
  String get proPlanAnnual => '年額プラン';

  @override
  String get proPlanAnnualBadge => '一番人気 • 68%お得';

  @override
  String get proPlanMonthly => '月額プラン';

  @override
  String get proPlanMonthlyBadge => '30%お得';

  @override
  String get proPlanWeekly => '週額プラン';

  @override
  String get proPlanWeeklySubtitle => 'いつでもキャンセル可能';

  @override
  String get proConnectingToStore =>
      'ストアに接続中... (App Store ConnectでStoreKit IAPを設定してください)';

  @override
  String get proContinueButton => 'Ember Proで続ける';

  @override
  String get restorePurchases => '購入を復元';

  @override
  String get notNow => '今はしない';

  @override
  String get proSubscriptionDisclaimer =>
      'サブスクリプションは自動更新されます。Apple App StoreまたはGoogle Playの設定からいつでも解約できます。';

  @override
  String get termsOfUseEula => '利用規約 (EULA)';

  @override
  String get cloudRelayServer => 'クラウド中継サーバー';

  @override
  String get cloudRelayServerNotice =>
      '公式中継サーバー（api.emberaud.io）にはEmber Proが必要です。独自にCloudflareやVPSでサーバーを立ち上げた場合は、こちらにドメインを入力してください。';

  @override
  String get customServerDomain => 'カスタムサーバードメイン';

  @override
  String get customServerDomainHint => '例: mixtape.yourdomain.com';

  @override
  String get resetToDefault => 'デフォルトに戻す';

  @override
  String get mixtapeSessions => 'Mixtapeセッション';

  @override
  String get collaborativeListening => 'コラボレーション再生';

  @override
  String get collaborativeListeningSubtitle =>
      'アカウント登録不要で、クラウドまたはローカルWi-Fi経由で一緒に聴けます。';

  @override
  String get startMixtape => 'Mixtapeを開始';

  @override
  String get startMixtapeSubtitle => '再生をホストし、友達に曲の追加や投票を許可します';

  @override
  String get hostDisplayName => 'ホストの表示名';

  @override
  String get hostDisplayNameHint => '例: Alex';

  @override
  String get cloud => 'クラウド';

  @override
  String get selfHostedBadge => 'セルフホスト';

  @override
  String get localWiFi => 'ローカルWi-Fi';

  @override
  String get startMixtapeButton => 'Mixtapeを開始';

  @override
  String get joinMixtape => 'Mixtapeに参加';

  @override
  String get joinMixtapeSubtitle => '近くのセッションに接続するかPINを入力';

  @override
  String get findAndJoinSessions => 'セッションを探して参加';

  @override
  String addedToMixtapeTrack(String title) {
    return 'Mixtapeに追加: $title';
  }

  @override
  String get typeAboveToSearchHost => '上で入力してホストのライブラリを検索';

  @override
  String noTracksFoundMatching(String query) {
    return '「$query」に一致する曲は見つかりませんでした';
  }

  @override
  String get changeYourNickname => 'ニックネームを変更';

  @override
  String get nickname => 'ニックネーム';

  @override
  String get enterYourNickname => 'ニックネームを入力';

  @override
  String get mixtapeSession => 'Mixtapeセッション';

  @override
  String get notConnectedToMixtape => 'Mixtapeセッションに接続されていません';

  @override
  String hostMixtapeTitle(String nickname) {
    return '$nicknameのMixtape';
  }

  @override
  String get searchHostLibraryAndAdd => 'ホストライブラリを検索して曲を追加';

  @override
  String get nowPlayingOnHost => 'ホストで再生中';

  @override
  String get noTrackPlaying => '再生中の曲はありません';

  @override
  String get waitingForHostMusic => 'ホストが曲を再生するのを待機中...';

  @override
  String get yourIdentity => 'あなたのプロフィール';

  @override
  String get nameLockedByHost => '名前はホストにより固定されています';

  @override
  String get locked => '固定中';

  @override
  String get rename => '名前変更';

  @override
  String get lockedByHost => 'ホストにより固定されています';

  @override
  String participantsHeaderCount(int count) {
    return '参加者 ($count)';
  }

  @override
  String get youBadge => 'あなた';

  @override
  String get hostBadge => 'ホスト';

  @override
  String get renameYourself => '名前を変更';

  @override
  String get leaveMixtape => 'Mixtapeから退出';

  @override
  String get manageGuest => 'ゲストを管理';

  @override
  String get guestNickname => 'ゲストのニックネーム';

  @override
  String get enterNewNickname => '新しいニックネームを入力';

  @override
  String get lockName => '名前を固定';

  @override
  String get preventGuestRenaming => 'ゲストによる名前変更を禁止する';

  @override
  String get mixtapeHost => 'Mixtapeホスト';

  @override
  String get noActiveHostSession => 'アクティブなホストセッションがありません';

  @override
  String get cloudHostingBadge => 'クラウドホスト';

  @override
  String get hostingBadge => 'ホスト中';

  @override
  String get roomCodeHeader => 'ルームコード';

  @override
  String get roomPinHeader => 'ルームPIN';

  @override
  String get copyCode => 'コードをコピー';

  @override
  String get copyPin => 'PINをコピー';

  @override
  String get roomCodeCopied => 'ルームコードをクリップボードにコピーしました';

  @override
  String get roomPinCopied => 'ルームPINをクリップボードにコピーしました';

  @override
  String get scanToJoinCloud => 'スキャンまたはリンクを開いてどこからでも参加';

  @override
  String get scanToJoinLocal => 'Ember Audioでスキャンして参加';

  @override
  String get directJoinLink => '直接参加リンク';

  @override
  String get webCompanion => 'Webコンパニオン';

  @override
  String get copyLink => 'リンクをコピー';

  @override
  String get joinLinkCopied => '参加リンクをコピーしました';

  @override
  String get sessionPermissions => 'セッション権限';

  @override
  String get guestPlaybackControls => 'ゲストの再生操作';

  @override
  String get allowGuestsToControlPlayback => 'ゲストに一時停止、再生、スキップを許可する';

  @override
  String get queueReordering => 'キューの並び替え';

  @override
  String get allowGuestsToReorderQueue => 'ゲストに再生順序の変更を許可する';

  @override
  String get guestTrackSubmissions => 'ゲストの曲リクエスト';

  @override
  String get allowGuestsToSubmitTracks => 'ゲストによる曲の検索と追加を許可する';

  @override
  String get nameLocked => '名前固定中';

  @override
  String get unlockGuestName => 'ゲストの名前固定を解除';

  @override
  String get lockGuestName => 'ゲストの名前を固定';

  @override
  String get renameGuest => 'ゲスト名を変更';

  @override
  String get removeParticipant => '参加者を退出させる';

  @override
  String get endMixtapeSession => 'Mixtapeセッションを終了';

  @override
  String get invalidMixtapeQrCode => '無効なMixtape QRコードです';

  @override
  String get cloudCodeTab => 'クラウドコード';

  @override
  String get nearbyWifiTab => '近くのWi-Fi';

  @override
  String get manualIpTab => '手動IP';

  @override
  String get yourNicknameOptional => 'ニックネーム (任意)';

  @override
  String get nicknameNatoHint => '未入力時はNATOフォネティック（例: Alfa）';

  @override
  String get scanQrCodeToJoin => 'QRコードをスキャンして参加';

  @override
  String get cloudRoomCodeHeader => 'クラウド用ルームコード';

  @override
  String get enterRoomCodePrompt => 'ホストから提供された6文字のルームコードを入力してください。';

  @override
  String get sixLetterRoomCode => '6文字のルームコード';

  @override
  String get pleaseEnterValidRoomCode => '有効な6文字のルームコードを入力してください';

  @override
  String get joinCloudMixtape => 'Cloud Mixtapeに参加';

  @override
  String get scanningLocalWifiForMixtapes => 'ローカルWi-Fi上のMixtapeを検索中...';

  @override
  String get foundSessionsHeader => '見つかったセッション';

  @override
  String get directWifiHeader => 'Wi-Fi直接接続';

  @override
  String get hostIpAddress => 'ホストIPアドレス';

  @override
  String get hostIpHint => '例: 192.168.1.45';

  @override
  String get fourDigitRoomPin => '4桁のルームPIN';

  @override
  String get roomPinHint => '例: 7842';

  @override
  String get pleaseEnterHostIpAndPin => 'ホストIPとPINを入力してください';

  @override
  String get connectToSession => 'セッションに接続';

  @override
  String get mixtapeLive => 'Mixtapeライブ';

  @override
  String get mixtapeActive => 'Mixtapeアクティブ';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return '$nickname が追加';
  }

  @override
  String get replay10s => '10秒巻き戻し';

  @override
  String get forward10s => '10秒早送り';

  @override
  String get noTracksInLibrary => 'ライブラリに曲がありません';

  @override
  String get importSomeMusicFirst => '最初に音楽をインポートしてください';

  @override
  String noTracksMatchingQuery(String query) {
    return '「$query」に一致する曲はありません';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return 'インターネット接続がないため「$title」を再生できません。';
  }

  @override
  String get viewTracks => 'トラックを表示';

  @override
  String get inLibrary => 'ライブラリ内';

  @override
  String get statusPlayed => '再生済み';

  @override
  String versionWithBuild(String version, String build) {
    return 'バージョン $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return 'バージョン $version';
  }

  @override
  String get madeWithLove => '人が❤️を込めて作りました。';

  @override
  String get searchSongsArtistsAlbumsHint => '曲、アーティスト、アルバムを検索...';

  @override
  String get join => '参加';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return 'セルフホストのリレー（$host）に接続されています。';
  }

  @override
  String get mixtapeCloudGuestsInfo =>
      'ゲストはモバイルデータ通信や任意のWi-Fiから6文字のルームコードで参加できます。';

  @override
  String get mixtapeLocalWifiGuestsInfo =>
      'ゲストは同じローカルWi-Fiネットワークに接続している必要があります。';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return 'リレー: $host（カスタム無料）';
  }

  @override
  String get mixtapeOfficialRelayStatus => 'リレー: api.emberaud.io（公式）';

  @override
  String get sleepTimer => 'スリープタイマー';

  @override
  String get sleepTimerTurnOff => 'タイマーをオフ';

  @override
  String get sleepTimerEndOfTrack => '現在の曲の終了時';

  @override
  String get sleepTimerEndOfEpisode => '現在のエピソードの終了時';

  @override
  String get sleepTimerFadeOut => 'フェードアウト';

  @override
  String get sleepTimerFadeOutDesc => '最後の30秒間で徐々に音量を下げます';

  @override
  String get sleepTimerCustom => 'カスタム時間';

  @override
  String get sleepTimerAdd5Min => '+5分';

  @override
  String get sleepTimerAdd15Min => '+15分';

  @override
  String get sleepTimerCancelled => 'スリープタイマーをオフにしました';

  @override
  String sleepTimerSetFor(String time) {
    return '$time後にスリープタイマーを設定しました';
  }

  @override
  String sleepTimerActive(String time) {
    return 'スリープタイマー: $time';
  }

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分',
    );
    return '$_temp0';
  }

  @override
  String get equalizer => 'イコライザー';

  @override
  String get equalizerEnable => 'イコライザーを有効にする';

  @override
  String get equalizerDescription => '10バンド周波数応答とトーンコントロールを調整';

  @override
  String get equalizerPresets => 'プリセット';

  @override
  String get equalizerPreset => 'プリセット';

  @override
  String get equalizerReset => 'リセット';

  @override
  String get equalizerSavePreset => 'プリセットを保存';

  @override
  String get equalizerPresetName => 'プリセット名';

  @override
  String get equalizerDeletePreset => 'プリセットを削除';

  @override
  String get equalizerCustom => 'カスタム';

  @override
  String get equalizerToneControls => 'トーンコントロール';

  @override
  String get equalizerBassBoost => 'バスブースト';

  @override
  String get equalizerTrebleBoost => '高音';

  @override
  String get equalizerPresetFlat => 'フラット';

  @override
  String get equalizerPresetAcoustic => 'アコースティック';

  @override
  String get equalizerPresetBassBooster => '低音強調';

  @override
  String get equalizerPresetBassReducer => '低音減衰';

  @override
  String get equalizerPresetClassical => 'クラシック';

  @override
  String get equalizerPresetElectronic => 'エレクトロニック';

  @override
  String get equalizerPresetHipHop => 'ヒップホップ';

  @override
  String get equalizerPresetPop => 'ポップ';

  @override
  String get equalizerPresetRock => 'ロック';

  @override
  String get equalizerPresetVocalBoost => 'ボーカル強調';

  @override
  String equalizerPresetSaved(String name) {
    return 'プリセット「$name」を保存しました';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return 'プリセット「$name」を削除しました';
  }

  @override
  String get favorites => 'お気に入り';

  @override
  String get favorite => 'お気に入り';

  @override
  String get addToFavorites => 'お気に入りに追加';

  @override
  String get removeFromFavorites => 'お気に入りから削除';

  @override
  String get addedToFavorites => 'お気に入りに追加しました';

  @override
  String get removedFromFavorites => 'お気に入りから削除しました';

  @override
  String get favoritesDescription => 'お気に入りのトラック';

  @override
  String get noFavoritesYet => 'お気に入りはまだありません';

  @override
  String get noFavoritesYetDesc => '楽曲のハートアイコンをタップしてお気に入りに追加しましょう';

  @override
  String get audioOutput => '音声出力';

  @override
  String get wirelessAudio => 'ワイヤレスオーディオ';

  @override
  String get standardAudioOutput => '内蔵 / 有線出力';

  @override
  String get speaker => 'スピーカー';

  @override
  String get headphones => 'ヘッドフォン';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get castAudio => 'Cast / ワイヤレスオーディオ';

  @override
  String connectedTo(String device) {
    return '$device に接続中';
  }

  @override
  String get airPlayOrBluetooth => 'AirPlay と Bluetooth';

  @override
  String get switchAudioDevice => '音声出力先を変更';

  @override
  String get activeRoute => 'アクティブ';

  @override
  String get offlineOnlyWhenNoWifi => 'Wi-Fi未接続・機内モード時はダウンロード済みのみ再生';

  @override
  String get offlineOnlyWhenNoWifiDesc =>
      '機内モード時やWi-Fi未接続時のリモートファイルストリーミングを防止します。';

  @override
  String get trackNotDownloadedForOfflinePlayback =>
      'オフライン再生用の曲がダウンロードされていません。';

  @override
  String get scrobbling => 'スクロブル';

  @override
  String get enableLastFm => 'Last.fmを有効化';

  @override
  String get enableListenBrainz => 'ListenBrainzを有効化';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Last.fmアカウント';

  @override
  String get lastFmCredentialsNotice =>
      'ログイン情報はLast.fmとのみ共有され、他の誰とも共有されることはありません。';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'ListenBrainzアカウント';

  @override
  String get listenBrainzCredentialsNotice =>
      'トークンはListenBrainzとのみ共有され、他の誰とも共有されることはありません。';

  @override
  String get logInToScrobble => 'ログインして再生履歴をスクロブルします';

  @override
  String get enterUserToken => 'ListenBrainzプロフィールのユーザートークンを入力';

  @override
  String authenticatedAs(String username) {
    return '$username として接続中';
  }

  @override
  String get notConnected => '未接続';

  @override
  String get connect => '接続';

  @override
  String get userToken => 'ユーザートークン';

  @override
  String get scrobblePodcasts => 'ポッドキャストをスクロブル';

  @override
  String get scrobblePodcastsDesc => 'ポッドキャストエピソードの再生履歴を送信します';

  @override
  String get scrobbleWifiOnly => 'Wi-Fi接続時のみスクロブル';

  @override
  String get scrobbleWifiOnlyDesc => 'モバイル通信時はキューに保持し、Wi-Fi接続時に送信します';

  @override
  String get pendingScrobbles => '保留中のスクロブル';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString件の保留中スクロブル',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc => 'オフライン時のスクロブルは再接続時に自動同期されます';

  @override
  String get flushScrobblesNow => '今すぐ同期';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString件のスクロブルを同期しました',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => '診断レポートを書き出す';

  @override
  String get exportDiagnosticReportSubtitle => 'トラブルシューティング用の匿名化されたレポートを生成して共有';

  @override
  String get termsOfUseSubtitle =>
      'Apple 標準 EULA（App Store 配布向け・ソースコードは AGPL-3.0）';

  @override
  String get viewOnline => 'オンラインで表示';

  @override
  String get offload => 'オフロード';

  @override
  String trackOffloaded(String title) {
    return '「$title」をオフロードしました';
  }

  @override
  String offloadedTracksCount(int count) {
    return '$count曲をオフロードしました';
  }

  @override
  String offloadingTracksCount(int count) {
    return '$count曲をオフロード中...';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    return '残り$count曲（残り$duration）';
  }

  @override
  String get libraryGroupAlbum => 'アルバム';

  @override
  String get offlineOnlyDuration => '有効にする時間';

  @override
  String get offlineOnlyDurationUntilTurnedOff => 'オフにするまで';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc => 'この設定をオフにするまで有効なままになります。';

  @override
  String get offlineOnlyDuration30Min => '30分';

  @override
  String get offlineOnlyDuration1Hour => '1時間';

  @override
  String get offlineOnlyDuration2Hours => '2時間';

  @override
  String get offlineOnlyDuration4Hours => '4時間';

  @override
  String get offlineOnlyDuration8Hours => '8時間';

  @override
  String get offlineOnlyDuration12Hours => '12時間';

  @override
  String get offlineOnlyDuration24Hours => '24時間';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return '$timeに自動でオフになります。';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return '明日の$timeに自動でオフになります。';
  }

  @override
  String get downloadAllTracks => 'すべてのトラックをダウンロード';

  @override
  String get mixtapeQueueDialogTitle => 'Mixtapeキュー';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count曲の再生予定トラック',
    );
    return '現在のキューに$_temp0があります。このMixtapeセッションで新しいキューを開始しますか、それとも現在のキューを使用しますか？';
  }

  @override
  String get startNewQueue => '新しいキューを開始';

  @override
  String get useCurrentQueue => '現在のキューを使用';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return '$sessionNameに参加するには、ホスト端末に表示されている4桁のPINを入力してください。';
  }

  @override
  String get confirmExternalHostTitle => 'ホストに接続しますか？';

  @override
  String confirmExternalHostMessage(String host) {
    return 'このQRコードは$hostに接続します。信頼できる相手がホストするMixtapeセッションにのみ参加してください。';
  }

  @override
  String get hideFromMixtapeSearch => 'Mixtape検索から非表示';

  @override
  String get unhideFromMixtapeSearch => 'Mixtape検索に表示';

  @override
  String get hiddenFromMixtapeSearch => 'Mixtape検索から非表示にしました';

  @override
  String get unhiddenFromMixtapeSearch => 'Mixtape検索に表示されるようになりました';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      'Wi-Fi上のゲストが接続を維持して検索できるよう、Emberを開いたままにするか曲を再生してください。';

  @override
  String get keepScreenOn => '画面をオンのままにする';

  @override
  String get keepScreenOnWhileHostingSubtitle =>
      'このMixtapeセッション中は画面の自動ロックを防止します';

  @override
  String get keepScreenOnDefaultSubtitle => 'Mixtapeホスト中に自動で画面を点灯したままにします';

  @override
  String get mixtapeSectionGuestSearch => 'ゲスト検索とコンテンツ';

  @override
  String get mixtapeSectionHostingDefaults => 'ホストのデフォルト設定';

  @override
  String get mixtapeSectionDefaultPermissions => 'デフォルトのセッション権限';

  @override
  String get mixtapeSectionSessionLimits => 'セッション上限';

  @override
  String get mixtapeSectionNetworkRelay => 'ネットワークとリレー';

  @override
  String get mixtapeHiddenItemsTitle => 'Mixtape検索から非表示の項目';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '$count件非表示';
  }

  @override
  String get mixtapeHiddenItemsNone => 'なし';

  @override
  String get mixtapeHiddenItemsEmpty =>
      'Mixtapeゲスト検索から非表示の曲、アルバム、アーティストはありません。';

  @override
  String get mixtapeUnhideAll => 'すべて表示';

  @override
  String get mixtapeUnhideAllConfirm =>
      '非表示にしたすべての曲、アルバム、アーティストをMixtapeゲスト検索に再表示しますか？';

  @override
  String get mixtapeHideExplicit => '露骨な表現を含む曲を非表示';

  @override
  String get mixtapeHideExplicitSubtitle =>
      'ゲストのMixtape検索とリクエストから露骨な表現を含む曲を除外します';

  @override
  String get mixtapeDefaultHostNickname => 'デフォルトのホスト名';

  @override
  String get mixtapeDefaultHostingMode => 'デフォルトのホストモード';

  @override
  String get mixtapeQueueStartBehavior => '開始時のキュー動作';

  @override
  String get mixtapeQueueBehaviorAsk => '毎回確認する';

  @override
  String get mixtapeQueueBehaviorStartNew => '常に新しいキューを開始';

  @override
  String get mixtapeQueueBehaviorUseCurrent => '常に現在のキューを使用';

  @override
  String get guestTrackRemoval => 'ゲストによる曲の削除';

  @override
  String get allowGuestsToRemoveTracks => 'ゲストがキュー内の任意の曲を削除できるようにする';

  @override
  String get lockGuestNicknamesByDefault => 'ゲスト名をデフォルトでロック';

  @override
  String get lockGuestNicknamesByDefaultSubtitle =>
      'ホストが解除するまで割り当てられたゲスト名をロックしたままにします';

  @override
  String get mixtapeMaxGuests => '最大ゲスト数';

  @override
  String get mixtapeMaxQueueLength => '最大キュー数';

  @override
  String get mixtapeLocalServerPort => 'ローカルWi-Fiサーバーポート';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535（デフォルト 8080）';

  @override
  String get mixtapeInvalidPortRange => '1024〜65535のポート番号を入力してください。';

  @override
  String get screenOrientation => '画面の向き';

  @override
  String get orientationSystem => '自動';

  @override
  String get orientationSystemSubtitle => 'デバイスの回転に合わせます。';

  @override
  String get orientationPortrait => '縦向き';

  @override
  String get orientationPortraitSubtitle => 'アプリを縦向きに固定します。';

  @override
  String get orientationLandscape => '横向き';

  @override
  String get orientationLandscapeSubtitle => 'アプリを横向きに固定します。';

  @override
  String get showcaseAppearanceOrientationDesc =>
      'アプリを自動で回転するか、縦向きまたは横向きに固定するかを選択します。';

  @override
  String get sourceCodeAndLicenseTitle => 'ソースコードとライセンス (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'GNU AGPL-3.0 のフリーソフトウェア · GitHub でソースを見る';

  @override
  String get showcaseSourceCodeDesc =>
      'Ember Audio の公開ソースコードリポジトリと GNU AGPL-3.0 ライセンスを表示します。';

  @override
  String get aboutLicenseTitle => 'ライセンスとソースコード';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC.\nEmber Audio は GNU Affero General Public License v3.0 以降 (AGPL-3.0-or-later) に基づくフリーソフトウェアです（アプリストア配布およびプラットフォーム SDK に関する第 7 条の例外を含む）。AGPL-3.0 の条件のもとで再配布・改変できます。本プログラムは一切の無保証で提供されます。';

  @override
  String get aboutMediaEngineCreditsBody =>
      'オーディオ再生では media_kit_libs_audio を通じて FFmpeg (GNU LGPL-3.0+) および libmpv (GNU LGPL-2.1+) を動的リンクしています。AGPL-3.0、LGPL-3.0、LGPL-2.1 およびサードパーティの全文は下の「オープンソースライセンス」をご確認ください。';

  @override
  String get sourceCodeGithub => 'ソースコード (GitHub)';

  @override
  String get licenseAgplLabel => 'ライセンス (AGPL-3.0)';

  @override
  String get downloadStorageLimit => 'ダウンロード保存容量の上限';

  @override
  String get downloadStorageLimitDesc =>
      'ダウンロードした音声の最大容量。デバイスの空き容量は常に500 MB以上確保されます。';

  @override
  String get downloadStorageLimitUnlimited => '無制限';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb GB';
  }

  @override
  String downloadStorageUsage(String used) {
    return '$used 使用中';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return '$limit 中 $used 使用中';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      'ダウンロードしたトラックやポッドキャストが使用できるローカル容量を制限します。デバイスの空き容量は常に500 MB以上確保されます。';

  @override
  String get collapsePlayer => 'プレーヤーを折りたたむ';

  @override
  String get buffering => 'バッファリング中';

  @override
  String get playbackPosition => '再生位置';

  @override
  String get clear => 'クリア';

  @override
  String get done => '完了';

  @override
  String get edit => '編集';

  @override
  String get zoomIn => '拡大';

  @override
  String get zoomOut => '縮小';

  @override
  String get switchToVisualizer => 'ビジュアライザーに切り替え';

  @override
  String get switchToArtwork => 'アートワークに切り替え';

  @override
  String get shuffleOn => 'シャッフル：オン';

  @override
  String get shuffleOff => 'シャッフル：オフ';

  @override
  String get repeatOff => 'リピート：オフ';

  @override
  String get repeatAll => 'リピート：全曲';

  @override
  String get repeatOne => 'リピート：1曲';

  @override
  String get playbackStatusPlaying => '再生中';

  @override
  String get playbackStatusPaused => '一時停止中';

  @override
  String get serverName => 'サーバー名';

  @override
  String fieldRequired(String field) {
    return '$fieldは必須です';
  }

  @override
  String get invalidPortRange => '有効なポート番号を入力してください (1–65535)';

  @override
  String get invalidServerUrlScheme => 'URLは http:// または https:// で始まる必要があります';

  @override
  String get showPassword => 'パスワードを表示';

  @override
  String get hidePassword => 'パスワードを隠す';

  @override
  String get showFrontCover => '表面ジャケットを表示';

  @override
  String get showBackCover => '裏面ジャケットを表示';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return '$total件中$current件のファイルを処理中 ($percent%)';
  }

  @override
  String get importProcessingLibraryFiles => 'ライブラリファイルを処理中...';

  @override
  String get getStarted => 'はじめる';

  @override
  String get proPlansLoadFailed => 'ストアからサブスクリプションプランを読み込めませんでした。もう一度お試しください。';

  @override
  String proRateWeekly(String price) {
    return '週間 ($price)';
  }

  @override
  String proRateMonthly(String price) {
    return 'か月 ($price)';
  }

  @override
  String proRateAnnual(String price) {
    return '年 ($price)';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return '購入確認時にApp Storeアカウントへ課金されます。現在の期間が終了する24時間前までにApp Storeのアカウント設定で解約しない限り、サブスクリプションは$rateごとに自動更新されます。Apple IDのアカウント設定からいつでもサブスクリプションの管理・解約が可能です。「続ける」をタップすると、この自動更新、利用規約（EULA）、およびプライバシーポリシーに同意したことになります。';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return '購入確認時にGoogle Playアカウントへ課金されます。現在の期間が終了する前にGoogle Playの定期購入で解約しない限り、サブスクリプションは$rateごとに自動更新されます。Ember AudioのソースコードはGNU AGPL-3.0ライセンスで提供されており、サブスクリプションによりホスト型クラウドミックステープリレーが利用可能になります。';
  }

  @override
  String get loading => '読み込み中';

  @override
  String get rssPreferSkipRewindControls => '10秒早送り・巻き戻しボタンを優先';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      'ロック画面やメディアセンターで前へ・次への代わりに10秒早送り・巻き戻しボタンを表示します';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      'ポッドキャストの再生時に、ロック画面やメディアセンターで前へ・次への代わりに10秒巻き戻し・早送りコントロールを表示します。';
}
