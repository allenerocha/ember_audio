// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'Ember';

  @override
  String get navLibrary => '보관함';

  @override
  String get tabMusic => '음악';

  @override
  String get tabRssFeeds => 'RSS 피드';

  @override
  String get navSearch => '검색';

  @override
  String get navPlaylists => '재생목록';

  @override
  String get navRemote => '원격';

  @override
  String get navSettings => '설정';

  @override
  String get nowPlaying => '지금 재생 중';

  @override
  String get play => '재생';

  @override
  String get pause => '일시정지';

  @override
  String get skipNext => '다음';

  @override
  String get skipPrevious => '이전';

  @override
  String get shuffle => '셔플';

  @override
  String get repeat => '반복';

  @override
  String get queue => '대기열';

  @override
  String get emptyLibrary => '트랙이 없습니다. 미디어를 가져오거나 원격 서버에서 다운로드하세요.';

  @override
  String get importMedia => '미디어 가져오기';

  @override
  String get scanLibrary => '보관함 검사';

  @override
  String get unknownArtist => '알 수 없는 아티스트';

  @override
  String get unknownAlbum => '알 수 없는 앨범';

  @override
  String get unknownTitle => '알 수 없는 곡';

  @override
  String get artists => '아티스트';

  @override
  String get albums => '앨범';

  @override
  String get appearsOn => '참여 앨범';

  @override
  String get songs => '곡';

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '아티스트 $count명',
    );
    return '$_temp0';
  }

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '앨범 $count개',
    );
    return '$_temp0';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '곡 $count개',
    );
    return '$_temp0';
  }

  @override
  String get createPlaylist => '재생목록 만들기';

  @override
  String get generateMoodPlaylist => '기분 기반 재생목록 생성';

  @override
  String get importRemotePlaylist => '서버에서 가져오기';

  @override
  String get selectServer => '서버 선택';

  @override
  String get noRemotePlaylistsFound => '이 서버에서 재생목록을 찾을 수 없습니다.';

  @override
  String get noRemoteServersConfigured => '설정된 원격 서버가 없습니다.';

  @override
  String get configureServerInRemote => '재생목록을 가져오려면 원격 탭에서 서버를 추가하세요.';

  @override
  String get importPlaylist => '재생목록 가져오기';

  @override
  String get importingPlaylist => '재생목록 가져오는 중...';

  @override
  String importedPlaylistSuccess(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '트랙 $count개',
    );
    return '재생목록 \"$name\" 가져옴 ($_temp0)';
  }

  @override
  String get selectMood => '기분 선택';

  @override
  String get regeneratePlaylist => '재생목록 다시 생성';

  @override
  String get renamePlaylist => '재생목록 이름 변경';

  @override
  String get deletePlaylist => '재생목록 삭제';

  @override
  String get playlistName => '재생목록 이름';

  @override
  String get addToPlaylist => '재생목록에 추가';

  @override
  String get removeFromPlaylist => '재생목록에서 제거';

  @override
  String get emptyPlaylist => '재생목록이 비어 있습니다.';

  @override
  String get remoteServers => '원격 서버';

  @override
  String get addServer => '서버 추가';

  @override
  String get serverType => '서버 유형';

  @override
  String get token => '토큰';

  @override
  String get editServer => '서버 편집';

  @override
  String get host => '호스트';

  @override
  String get port => '포트';

  @override
  String get username => '사용자 이름';

  @override
  String get password => '비밀번호';

  @override
  String get remoteRoot => '원격 루트 디렉터리';

  @override
  String get testConnection => '연결 테스트';

  @override
  String get connectionSuccess => '연결 성공';

  @override
  String get connectionFailed => '연결 실패';

  @override
  String get browse => '탐색';

  @override
  String get download => '다운로드';

  @override
  String get downloads => '다운로드 항목';

  @override
  String get cancel => '취소';

  @override
  String get save => '저장';

  @override
  String get delete => '삭제';

  @override
  String get retry => '재시도';

  @override
  String get visualizer => '비주얼라이저';

  @override
  String get visualizerBars => '막대';

  @override
  String get visualizerWaveform => '파형';

  @override
  String get visualizerCircular => '원형';

  @override
  String get visualizerAlbumArtBars => '앨범 아트 막대';

  @override
  String get themeLight => '라이트 모드';

  @override
  String get themeDark => '다크 모드';

  @override
  String get themeSystem => '시스템 설정';

  @override
  String get language => '언어';

  @override
  String get appearance => '화면 스타일';

  @override
  String get colorScheme => '색상 테마';

  @override
  String get playback => '재생 설정';

  @override
  String get playbackSpeed => '재생 속도';

  @override
  String get streamingQuality => '스트리밍 품질';

  @override
  String get downloadQuality => '다운로드 품질';

  @override
  String get audioQualityLow => '낮음 (96 kbps)';

  @override
  String get audioQualityMedium => '보통 (160 kbps)';

  @override
  String get audioQualityHigh => '높음 (320 kbps)';

  @override
  String get audioQualityLossless => '무손실';

  @override
  String get errorGeneric => '오류가 발생했습니다';

  @override
  String get confirmDelete => '정말 삭제하시겠습니까?';

  @override
  String get noServers => '설정된 서버가 없습니다.';

  @override
  String get downloadQueued => '다운로드 대기열에 추가됨';

  @override
  String get downloadComplete => '다운로드 완료';

  @override
  String get downloadFailed => '다운로드 실패';

  @override
  String get search => '검색';

  @override
  String get tracks => '트랙';

  @override
  String get settings => '설정';

  @override
  String get resumePlayback => '이어서 재생';

  @override
  String get crossfade => '크로스페이드';

  @override
  String get normalizeVolume => '음량 정규화';

  @override
  String get normalizeVolumeSubtitle => '모든 트랙에 동일한 음량 수준 설정';

  @override
  String get volumeLevel => '음량 수준';

  @override
  String get volumeLevelQuiet => '조용함 (-19 LUFS)';

  @override
  String get volumeLevelQuietDesc => '최대 다이내믹 레인지. 조용한 환경에 적합';

  @override
  String get volumeLevelNormal => '보통 (-14 LUFS)';

  @override
  String get volumeLevelNormalDesc => '표준. 균형 잡힌 다이내믹 레인지 및 음량';

  @override
  String get volumeLevelLoud => '시끄러움 (-11 LUFS)';

  @override
  String get volumeLevelLoudDesc => '피크 리미터가 적용된 높은 음량. 시끄러운 환경에 적합';

  @override
  String get autoRegenerateMoodPlaylists => '기분 재생목록 자동 재생성';

  @override
  String get downloadOverWifiOnly => 'Wi-Fi 연결 시에만 다운로드';

  @override
  String get downloadOverWifiOnlyDesc =>
      '백그라운드 다운로드 및 업데이트 확인을 Wi-Fi 연결로 제한합니다';

  @override
  String get downloadNotifications => '다운로드 알림';

  @override
  String get downloadNotificationsDesc => '앱 외부에서 다운로드 진행률 표시';

  @override
  String get downloadNotificationStyle => '다운로드 진행률 표시 방식';

  @override
  String get downloadNotificationStyleDesc => '앱 외부에서 다운로드 진행률을 표시할 방식을 선택합니다';

  @override
  String get downloadNotificationStyleNotifications => '알림';

  @override
  String get downloadNotificationStyleLiveActivities => '실시간 활동';

  @override
  String get maxConcurrentDownloads => '동시 다운로드 제한';

  @override
  String get hideIncompatibleFiles => '호환되지 않는 파일 숨기기';

  @override
  String get hideIncompatibleFilesSubtitle =>
      '원격 탐색기에서 앱이 재생할 수 없는 파일을 필터링합니다.';

  @override
  String get incompatibleFile => '호환되지 않는 파일';

  @override
  String get libraryAndPerformance => '보관함 및 성능';

  @override
  String get regenerateArtworkThumbnails => '앨범 아트 썸네일 재생성';

  @override
  String get regenerateThumbnailsSubtitle =>
      '모든 트랙에 대해 최적화된 소형(128x128), 중형(512x512), 대형(2048x2048) 썸네일을 재생성합니다.';

  @override
  String get regeneratingThumbnails => '백그라운드에서 앨범 아트 썸네일을 재생성하는 중...';

  @override
  String regeneratedThumbnailsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '트랙 $count개의 썸네일을 재생성했습니다.',
    );
    return '$_temp0';
  }

  @override
  String downloadingTab(int count) {
    return '다운로드 중 ($count)';
  }

  @override
  String queuedTab(int count) {
    return '대기 중 ($count)';
  }

  @override
  String completedTab(int count) {
    return '완료됨 ($count)';
  }

  @override
  String get clearDownloadCache => '다운로드 캐시 삭제';

  @override
  String get clearDownloadCacheSubtitle => '데이터베이스에서 완료된 모든 다운로드 기록을 삭제합니다.';

  @override
  String get downloadCacheCleared => '다운로드 캐시가 삭제되었습니다.';

  @override
  String queuedTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '트랙 $count개를 대기열에 추가했습니다.',
    );
    return '$_temp0';
  }

  @override
  String get deleteTracks => '트랙 삭제';

  @override
  String confirmDeleteTracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이 트랙 $count개를 디스크에서 영구적으로 삭제하시겠습니까?',
    );
    return '$_temp0';
  }

  @override
  String get editTags => '태그 편집';

  @override
  String get musicBrainzInfo => 'MusicBrainz 정보';

  @override
  String get toggleFilter => '필터 토글';

  @override
  String get searchSongHint => '곡 검색...';

  @override
  String get genres => '장르';

  @override
  String get noTracksMatchFilter => '필터와 일치하는 트랙이 없습니다.';

  @override
  String discNumber(int number) {
    return '디스크 $number';
  }

  @override
  String get options => '옵션';

  @override
  String get trackInfo => '트랙 정보';

  @override
  String get musicBrainzEnterArtistAlbum =>
      'MusicBrainz에서 자동으로 채우려면 아티스트와 앨범 이름을 입력하세요.';

  @override
  String musicBrainzNoReleaseFound(String artist, String album) {
    return 'MusicBrainz에서 \"$artist - $album\"에 대한 발매 정보를 찾을 수 없습니다.';
  }

  @override
  String get selectRelease => '발매 정보 선택';

  @override
  String tracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '트랙 $count개',
    );
    return '$_temp0';
  }

  @override
  String musicBrainzNoTracksFound(String artist, String album) {
    return 'MusicBrainz에서 \"$artist - $album\"에 대한 트랙 정보를 찾을 수 없습니다.';
  }

  @override
  String musicBrainzAutoFilledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'MusicBrainz에서 메타데이터를 자동 입력을 완료했습니다 (트랙 $count개 일치).',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzConnectionError =>
      'MusicBrainz에 연결할 수 없습니다. 인터넷 연결을 확인해 주세요.';

  @override
  String musicBrainzFetchFailed(String error) {
    return 'MusicBrainz 데이터를 가져오지 못했습니다: $error';
  }

  @override
  String get editTrackTags => '트랙 태그 편집';

  @override
  String editTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '태그 편집 (트랙 $count개)',
    );
    return '$_temp0';
  }

  @override
  String get autoFill => '자동 채우기';

  @override
  String get title => '제목';

  @override
  String get titleCannotBeEditedMulti => '여러 트랙의 제목은 동시에 편집할 수 없습니다.';

  @override
  String get artist => '아티스트';

  @override
  String get album => '앨범';

  @override
  String get trackNumberLabel => '트랙 번호';

  @override
  String get notApplicableMultiSelect => '다중 선택 시 해당 없음';

  @override
  String get discNumberLabel => '디스크 번호';

  @override
  String get genre => '장르';

  @override
  String get explicitContent => '성인용 콘텐츠 (Explicit)';

  @override
  String updatedTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '트랙 $count개의 태그를 업데이트했습니다.',
    );
    return '$_temp0';
  }

  @override
  String get addToQueue => '대기열에 추가';

  @override
  String get failedToRecognizeFileFormat => '파일 형식을 인식하지 못했습니다';

  @override
  String addedToQueue(String title) {
    return '대기열에 \"$title\"을(를) 추가했습니다.';
  }

  @override
  String get hide => '숨기기';

  @override
  String trackHidden(String title) {
    return '\"$title\" 트랙을 숨겼습니다.';
  }

  @override
  String get reorder => '순서 변경';

  @override
  String get goToAlbum => '앨범으로 이동';

  @override
  String get goToArtist => '아티스트로 이동';

  @override
  String get saveToLibrary => '보관함에 저장';

  @override
  String get close => '닫기';

  @override
  String countryLabel(String country) {
    return '국가: $country';
  }

  @override
  String get noMusicBrainzData => 'MusicBrainz 데이터를 찾을 수 없습니다.';

  @override
  String get artistInfo => '아티스트 정보';

  @override
  String get albumInfo => '앨범 정보';

  @override
  String lengthLabel(String length) {
    return '재생 시간: $length';
  }

  @override
  String releasedLabel(String date) {
    return '발매일: $date';
  }

  @override
  String enqueuedFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '다운로드를 위해 파일 $count개를 대기열에 추가했습니다.',
    );
    return '$_temp0';
  }

  @override
  String get disconnect => '연결 해제';

  @override
  String get confirmDisconnectServer => '이 원격 서버와 연결을 해제하시겠습니까?';

  @override
  String get filePickerTimeout =>
      '파일 선택 시간이 초과되었거나 파일에 접근할 수 없습니다. 파일이 기기의 로컬 저장소에 있는지 확인해 주세요.';

  @override
  String get filePickerInaccessible =>
      '선택한 파일에 접근할 수 없습니다. 파일이 기기의 로컬 저장소에 있는지 확인해 주세요.';

  @override
  String importingFilesSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개 가져오는 중 (접근할 수 없는 파일 $skipped개 건너뜀)',
    );
    return '$_temp0';
  }

  @override
  String importingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개 가져오는 중...',
    );
    return '$_temp0';
  }

  @override
  String filePickerError(String error) {
    return '파일 선택 오류: $error';
  }

  @override
  String get importingMusic => '음악 가져오는 중';

  @override
  String selectedCount(int count) {
    return '$count개 선택됨';
  }

  @override
  String get deselectAll => '선택 해제';

  @override
  String get selectAll => '전체 선택';

  @override
  String get trash => '휴지통';

  @override
  String get queueIsEmpty => '대기열이 비어 있습니다';

  @override
  String get playNext => '다음 항목으로 재생';

  @override
  String playingNextTrack(String title) {
    return '다음 재생: $title';
  }

  @override
  String get uploadImage => '이미지 업로드';

  @override
  String get removeImage => '이미지 제거';

  @override
  String get playlistImageUploaded => '재생목록 이미지를 성공적으로 업로드했습니다.';

  @override
  String failedToUploadImage(String error) {
    return '이미지 업로드 실패: $error';
  }

  @override
  String get playlistImageRemoved => '재생목록 이미지가 제거되었습니다.';

  @override
  String failedToRemoveImage(String error) {
    return '이미지 제거 실패: $error';
  }

  @override
  String get coverImage => '커버 이미지';

  @override
  String get remove => '제거';

  @override
  String get containerBgImage => '컨테이너 배경 이미지';

  @override
  String get reorderPlaylist => '재생목록 순서 변경';

  @override
  String get noTracksInPlaylist => '재생목록에 트랙이 없습니다';

  @override
  String addedTracksToPlaylist(int count, String name) {
    return '\"$name\"에 트랙 $count개를 추가했습니다.';
  }

  @override
  String get noActiveDownloads => '진행 중인 다운로드가 없습니다';

  @override
  String get noQueuedDownloads => '대기 중인 다운로드가 없습니다';

  @override
  String get waitingInQueue => '대기열에서 기다리는 중...';

  @override
  String get noCompletedDownloads => '완료된 다운로드가 없습니다';

  @override
  String get completedTapToPlay => '완료됨 · 탭하여 재생';

  @override
  String playingFile(String fileName) {
    return '$fileName 재생 중';
  }

  @override
  String get songFileNotFound => '보관함에서 곡 파일을 찾을 수 없습니다';

  @override
  String get importingMedia => '미디어 가져오는 중...';

  @override
  String get importFiles => '파일 가져오기';

  @override
  String queuedTracks(int count) {
    return '트랙 $count개를 대기열에 추가했습니다.';
  }

  @override
  String trashedTracks(int count) {
    return '트랙 $count개를 휴지통으로 이동했습니다.';
  }

  @override
  String deletedTracksFromDisk(int count) {
    return '디스크에서 트랙 $count개를 삭제했습니다.';
  }

  @override
  String get searchArtistHint => '아티스트 검색...';

  @override
  String get noArtistsMatchFilter => '필터와 일치하는 아티스트가 없습니다.';

  @override
  String get noAlbumsMatchFilter => '필터와 일치하는 앨범이 없습니다.';

  @override
  String get editArtistInfo => '아티스트 정보 편집';

  @override
  String get biography => '약력 / 소개';

  @override
  String get profilePicture => '프로필 사진';

  @override
  String get change => '변경';

  @override
  String get setCover => '커버 설정';

  @override
  String get setBackground => '배경 설정';

  @override
  String get suggestedBandcampSquare => '추천 Bandcamp 사진 (정사각형 우선)';

  @override
  String get suggestedBandcampRect => '추천 Bandcamp 사진 (직사각형 우선)';

  @override
  String get suggestedPhotos => '추천 사진';

  @override
  String artistImageUploaded(String artist) {
    return '$artist의 아티스트 이미지를 업로드했습니다.';
  }

  @override
  String artistImageRemoved(String artist) {
    return '$artist의 아티스트 이미지를 제거했습니다.';
  }

  @override
  String get queueArtist => '아티스트 전체 곡 대기열 추가';

  @override
  String get uploadArtistImage => '아티스트 이미지 업로드';

  @override
  String get removeArtistImage => '아티스트 이미지 제거';

  @override
  String get changeLinkedWebsite => '연결된 웹사이트 변경';

  @override
  String get linkArtistWebsite => '아티스트 웹사이트 연결';

  @override
  String get refreshArtistInfo => '아티스트 정보 새로고침';

  @override
  String get select => '선택';

  @override
  String get trashTracks => '트랙을 휴지통으로 이동';

  @override
  String linkArtistTitle(String artist) {
    return '$artist 연결';
  }

  @override
  String get linkArtistPrompt =>
      '이 아티스트와 연결할 MusicBrainz URL/MBID 또는 Bandcamp URL을 입력하세요:';

  @override
  String get urlOrMbidLabel => 'URL 또는 MBID';

  @override
  String get urlOrMbidHint =>
      'https://musicbrainz.org/artist/... 또는 MBID 또는 Bandcamp URL';

  @override
  String get linkingArtistInfo => '아티스트 정보 연결 및 데이터 가져오는 중...';

  @override
  String errorLinkingArtist(String error) {
    return '아티스트 연결 중 오류 발생: $error';
  }

  @override
  String get successfullyLinkedArtist => '아티스트 연결 성공';

  @override
  String get link => '연결';

  @override
  String get refreshingArtistInfo => '아티스트 정보 새로고침 중...';

  @override
  String errorRefreshingArtist(String error) {
    return '아티스트 정보 새로고침 중 오류 발생: $error';
  }

  @override
  String get successfullyRefreshedArtist => '아티스트 정보를 새로고쳤습니다.';

  @override
  String get importCompleted => '가져오기 완료';

  @override
  String tracksWithDuration(int count, String hasDuration, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '트랙 $count개',
    );
    String _temp1 = intl.Intl.selectLogic(hasDuration, {
      'true': ' • $duration',
      'other': '',
    });
    return '$_temp0$_temp1';
  }

  @override
  String downloadProgressPercent(String percent) {
    return '$percent% · 다운로드 중';
  }

  @override
  String get newestAdded => '최신 추가순';

  @override
  String get oldestAdded => '오래된 추가순';

  @override
  String get sortPlaylist => '재생목록 정렬';

  @override
  String votes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count표',
    );
    return '$_temp0';
  }

  @override
  String get musicBrainzReturnedMultipleGenres =>
      'MusicBrainz에서 여러 장르를 반환했습니다. 트랙 태그에 사용할 기본 장르를 선택하세요:';

  @override
  String get apply => '적용';

  @override
  String multipleArtworksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '앨범 아트 $count개',
    );
    return '$_temp0';
  }

  @override
  String get allTags => '모든 태그';

  @override
  String get addTag => '태그 추가';

  @override
  String get tagName => '태그 이름';

  @override
  String get tagHint => '예: COMMENT';

  @override
  String get value => '값';

  @override
  String get savedLocally => '기기에 저장됨';

  @override
  String get remoteLocation => '원격 서버에 저장됨';

  @override
  String get addToLibrary => '라이브러리에 추가';

  @override
  String get addedToLibrary => '라이브러리에 추가됨';

  @override
  String get queued => '대기 중';

  @override
  String get noDownloads => '다운로드 없음';

  @override
  String get currentDirectory => '현재 디렉터리';

  @override
  String get crashReporting => '크래시 리포팅';

  @override
  String get crashReportingSubtitle => '앱 오류 문제 해결을 위해 익명 오류 보고서를 전송합니다.';

  @override
  String get crashReportingDialogMessage =>
      '오류 발생 시 익명 오류 보고서를 공유하여 Ember Audio 개선에 참여해주세요. 개인 정보는 수집되지 않습니다.';

  @override
  String get decline => '거절';

  @override
  String get accept => '동의';

  @override
  String get cropPositionProfilePicture => '프로필 사진 위치 조정';

  @override
  String get cropPositionImage => '이미지 위치 조정';

  @override
  String get cropPositionContainerBackground => '배경 위치 조정';

  @override
  String get customTag => '사용자 지정 태그';

  @override
  String get removeTag => '태그 제거';

  @override
  String get playlistDescription => '설명';

  @override
  String get statusRunning => '실행 중';

  @override
  String get statusQueued => '대기 중';

  @override
  String get statusFailed => '실패';

  @override
  String get statusCompleted => '완료';

  @override
  String get serverTypeSftp => 'SFTP';

  @override
  String get serverTypeSubsonic => 'Subsonic / Navidrome';

  @override
  String get serverTypePlex => 'Plex Media Server';

  @override
  String get plexTokenHint => 'X-Plex-Token';

  @override
  String get colorMode => '색상 모드';

  @override
  String get layoutMode => '레이아웃 모드';

  @override
  String get layoutList => '목록 레이아웃';

  @override
  String get layoutTile => '타일 레이아웃';

  @override
  String get density => '밀도';

  @override
  String get densitySpacious => '넓게';

  @override
  String get densitySpaciousSubtitle => '항목 간 간격이 넓습니다. 대형 화면에 적합합니다.';

  @override
  String get densityNormal => '보통';

  @override
  String get densityNormalSubtitle => '표준 간격입니다. 중간 화면에 적합합니다.';

  @override
  String get densityCompact => '조밀하게';

  @override
  String get densityCompactSubtitle =>
      '간격을 최소화합니다. 목록에 앨범 아트를 표시하지 않습니다. 작은 화면에 적합합니다.';

  @override
  String get privacyAndDiagnostics => '개인정보 보호 및 진단';

  @override
  String get welcomeBack => '환영합니다.';

  @override
  String get splashWarmingUp => '앱을 준비하는 중입니다...';

  @override
  String get highQualityAudio => '고품질 오디오';

  @override
  String get errorUnexpected => '예상치 못한 오류';

  @override
  String get errorDatabase => '데이터베이스 오류';

  @override
  String get errorFile => '파일 오류';

  @override
  String get errorNetwork => '네트워크 오류';

  @override
  String get errorRemote => '원격 오류';

  @override
  String get errorPlayback => '재생 오류';

  @override
  String get errorValidation => '유효성 검사 오류';

  @override
  String get errorNotFound => '찾을 수 없음';

  @override
  String get sort => '정렬';

  @override
  String get privacyPolicyTitle => '개인정보 처리방침 및 데이터 권리';

  @override
  String get privacyPolicySubtitle => 'GDPR, CCPA 공지 및 오프라인 데이터 권리 보기';

  @override
  String get privacyPolicyOfflineTitle => '개인정보 보호 및 오프라인 우선 설계';

  @override
  String get privacyPolicyOfflineBody =>
      'Ember Audio는 오프라인 우선 음악 플레이어로 설계되었습니다. 미디어 라이브러리, 재생 횟수, 재생목록 및 설정은 기기의 암호화된 SQLite 데이터베이스에 로컬로 저장됩니다.';

  @override
  String get privacyPolicyGdprTitle => 'GDPR 및 CCPA 준수';

  @override
  String get privacyPolicyGdprBody =>
      '• 데이터 소유권: 사용자 데이터를 판매, 대여 또는 수익화하지 않습니다.\n• 원격 측정 및 크래시 로그: Firebase Crashlytics를 통한 크래시 보고는 전적으로 선택 사항입니다. 설정 > 개인정보 및 진단에서 언제든지 변경할 수 있습니다.\n• 삭제할 권리: 로컬 앱 데이터를 삭제하면 기기에서 저장된 미디어 파일과 캐시 데이터가 즉시 삭제되며, 설정에서 \"다운로드 캐시 지우기\"를 사용하면 데이터베이스에서 다운로드 파일 기록이 삭제됩니다.';

  @override
  String get privacyPolicySafeHarborTitle => '저작권 세이프 하버 및 원격 동기화 약관';

  @override
  String get privacyPolicySafeHarborBody =>
      'Ember Audio는 클라이언트 미디어 플레이어 유틸리티입니다. 원격 연결 기능(SFTP, Subsonic, Plex)은 개인 홈 서버(NAS) 및 합법적으로 취득한 미디어 라이브러리를 스트리밍하고 관리하기 위해서만 제공됩니다. Ember Audio는 저작권 보호 콘텐츠를 호스팅, 색인 생성 또는 배포하지 않습니다.';

  @override
  String get privacyPolicyThirdPartyTitle => '제3자 서비스 및 메타데이터';

  @override
  String get privacyPolicyThirdPartyBody =>
      '아티스트 및 앨범 메타데이터 조회의 경우 공인된 공개 REST API(MusicBrainz 및 Cover Art Archive)를 통해 처리됩니다. MetaBrainz Foundation 상표 및 오픈 메타데이터는 CC0 / Creative Commons 라이선스에 따라 크레딧이 부여됩니다.';

  @override
  String get aboutAndLegalTitle => 'Ember 정보 및 상표';

  @override
  String get aboutAndLegalSubtitle => '데이터 크레딧, 상표 고지 및 오픈 소스 라이선스';

  @override
  String get aboutMetadataCreditsTitle => '음악 메타데이터 및 데이터 크레딧';

  @override
  String get aboutMetadataCreditsBody =>
      'MusicBrainz / MetaBrainz Foundation에서 Creative Commons CC0 라이선스로 제공하는 아티스트, 앨범 및 트랙 메타데이터입니다.';

  @override
  String get aboutTrademarkNoticesTitle => '상표 고지';

  @override
  String get aboutTrademarkNoticesBody =>
      '• Apple CarPlay는 미국 및 기타 국가에 등록된 Apple Inc.의 상표입니다.\n• Android Auto는 Google LLC의 상표입니다.\n• MusicBrainz 및 MetaBrainz는 MetaBrainz Foundation Inc.의 등록 상표입니다.\n• FFmpeg는 FFmpeg 프로젝트 창시자인 Fabrice Bellard의 상표입니다.';

  @override
  String get openSourceLicenses => '오픈 소스 라이선스';

  @override
  String get remoteServerNotice =>
      '참고: 원격 연결(SFTP, Subsonic, Plex)은 개인 홈 서버(NAS) 및 허가된 미디어 라이브러리에서의 스트리밍 전용입니다.';

  @override
  String get importTracksPromptTitle => '트랙을 라이브러리에 가져오시겠습니까?';

  @override
  String get importTracksPromptBody => '이 원격 서버에서 검색된 모든 트랙을 라이브러리에 가져오시겠습니까?';

  @override
  String get importTracksButton => '트랙 가져오기';

  @override
  String get importTracksNotNow => '나중에';

  @override
  String get importFoundTracks => '검색된 트랙 가져오기';

  @override
  String tracksImportedSuccess(int count) {
    return '$count개의 트랙을 성공적으로 가져왔습니다';
  }

  @override
  String get remoteImports => '가져오기';

  @override
  String get noImports => '가져오기 기록이 없습니다';

  @override
  String get clearImportHistory => '완료된 가져오기 기록 지우기';

  @override
  String importProgress(int processed, int total) {
    return '$total개 중 $processed개 트랙 가져옴';
  }

  @override
  String get importingServer => '서버 색인 생성 중...';

  @override
  String importErrors(int count) {
    return '$count개의 오류';
  }

  @override
  String get viewImportProgress => '진행 상황 보기';

  @override
  String importStarted(String serverName) {
    return '$serverName 가져오기가 시작되었습니다';
  }

  @override
  String get resumeImport => '가져오기 재개';

  @override
  String get importCancelled => '가져오기가 취소되었습니다';

  @override
  String get skippingExistingTracks => '이미 가져온 트랙 건너뛰는 중...';

  @override
  String get unsubscribePodcast => '팟캐스트 구독 취소';

  @override
  String confirmUnsubscribePodcast(String title) {
    return '\"$title\" 구독을 취소하시겠습니까?';
  }

  @override
  String get unsubscribe => '구독 취소';

  @override
  String get deleteDownload => '다운로드 삭제';

  @override
  String get markAsPlayed => '재생 완료로 표시';

  @override
  String get unhide => '숨기기 취소';

  @override
  String get unsubscribeRssFeed => 'RSS 피드 구독 취소';

  @override
  String get sortEpisodes => '에피소드 정렬';

  @override
  String get sortNewestFirst => '최신순';

  @override
  String get sortOldestFirst => '오래된순';

  @override
  String get noEpisodesInFeed => '이 RSS 피드에 에피소드가 없습니다.';

  @override
  String get addRssPodcastFeed => 'RSS 팟캐스트 피드 추가';

  @override
  String get enterRssFeedUrlDescription => '팟캐스트 채널을 구독하려면 RSS 피드 URL을 입력하세요:';

  @override
  String get feedUrl => '피드 URL';

  @override
  String get orPickPopularFeed => '또는 추천 피드 선택:';

  @override
  String get subscribe => '구독';

  @override
  String get playLatestEpisode => '최신 에피소드 재생';

  @override
  String get addRssFeed => 'RSS 피드 추가';

  @override
  String get noRssFeedsSubscribed => '구독 중인 RSS 피드 없음';

  @override
  String get subscribeRssFeedsDescription =>
      '팟캐스트 RSS 피드를 구독하여 Ember Audio에서 에피소드를 바로 스트리밍하세요.';

  @override
  String get subscribedPodcasts => '구독한 팟캐스트';

  @override
  String subscribedPodcastsCount(int count) {
    return '구독한 팟캐스트 ($count)';
  }

  @override
  String get refreshAllFeeds => '모든 피드 새로고침';

  @override
  String get podcast => '팟캐스트';

  @override
  String episodeCount(int count) {
    return '에피소드 $count개';
  }

  @override
  String get episodes => '에피소드';

  @override
  String get rssCheckNewEpisodes => '백그라운드에서 새 에피소드 확인';

  @override
  String get rssCheckNewEpisodesDesc => '백그라운드에서 구독한 피드의 새 에피소드를 정기적으로 확인합니다';

  @override
  String get rssCheckFrequency => '확인 주기';

  @override
  String get rssCheckFrequencyDesc => '백그라운드에서 새 에피소드를 확인할 주기';

  @override
  String get rssInterval15Min => '15분';

  @override
  String get rssInterval30Min => '30분';

  @override
  String get rssInterval1Hour => '1시간';

  @override
  String get rssInterval4Hours => '4시간';

  @override
  String get rssInterval6Hours => '6시간';

  @override
  String get rssInterval12Hours => '12시간';

  @override
  String get rssIntervalOncePerDay => '하루에 한 번';

  @override
  String get rssShowNotification => '새 에피소드 알림 표시';

  @override
  String get rssShowNotificationDesc => '구독한 피드에 새 에피소드가 게시되면 알립니다';

  @override
  String get rssAutoDownload => '새 에피소드 자동 다운로드';

  @override
  String get rssAutoDownloadDesc => '구독한 피드에서 새 에피소드가 발견되면 오디오 파일을 다운로드합니다';

  @override
  String get deleteCompletedPodcastDownloads => '재생 완료된 팟캐스트 에피소드 삭제';

  @override
  String get deleteCompletedPodcastDownloadsSubtitle =>
      '재생 후 기기에서 로컬 오디오 파일을 삭제합니다. 피드에는 스트리밍용으로 유지됩니다.';

  @override
  String get lyrics => '가사';

  @override
  String get lyricsSynced => '동기화됨';

  @override
  String get lyricsUnsynced => '미동기화';

  @override
  String get noLyricsFound => '가사를 찾을 수 없습니다';

  @override
  String get selectLrcFile => '.lrc 파일 선택';

  @override
  String get backToPlayer => '플레이어로 돌아가기';

  @override
  String get setLyricsManually => '가사 수동 설정';

  @override
  String get setLyricsFile => '가사 파일 설정 (미동기화/동기화 *.lrc)';

  @override
  String get lyricsFileLoadedSuccess => '가사 파일을 성공적으로 불러왔습니다';

  @override
  String failedToLoadLyrics(String error) {
    return '가사 로드 실패: $error';
  }

  @override
  String get assignLyricsToTrack => '트랙에 가사 할당';

  @override
  String get searchTracksHint => '트랙 검색...';

  @override
  String lyricsAssignedToTrack(String title) {
    return '\"$title\"에 가사가 할당되었습니다';
  }

  @override
  String failedToAssignLyrics(String error) {
    return '가사 할당 실패: $error';
  }

  @override
  String failedToLoadTracks(String error) {
    return '트랙 로드 실패: $error';
  }

  @override
  String get unexpectedErrorOccurred => '예기치 않은 오류가 발생했습니다';

  @override
  String get lyricsSavedSuccess => '가사가 성공적으로 저장되었습니다';

  @override
  String failedToSaveLyrics(String error) {
    return '가사 저장 실패: $error';
  }

  @override
  String editLyricsTitle(String title) {
    return '가사 편집 - $title';
  }

  @override
  String get addLyricLine => '가사 줄 추가';

  @override
  String get saveLyrics => '가사 저장';

  @override
  String get setCurrentScrubberTime => '현재 탐색 시간 설정';

  @override
  String get lyricLineTextHint => '가사 줄 텍스트...';

  @override
  String get deleteLine => '줄 삭제';

  @override
  String get notAvailableOffline => '오프라인에서 사용할 수 없음';

  @override
  String trackCount(int count) {
    return '트랙 $count개';
  }

  @override
  String get selectTrackToAssignLyrics => '이 가사를 할당할 트랙을 선택하세요';

  @override
  String get justNow => '방금 전';

  @override
  String minutesAgo(int count) {
    return '$count분 전';
  }

  @override
  String hoursAgo(int count) {
    return '$count시간 전';
  }

  @override
  String get yesterday => '어제';

  @override
  String get offloadUnusedDownloads => '미사용 다운로드 오프로드';

  @override
  String get offloadUnusedDownloadsSubtitle =>
      '오랫동안 듣지 않은 다운로드된 트랙 및 팟캐스트를 자동으로 오프로드합니다';

  @override
  String get libraryGrouping => '라이브러리 그룹화';

  @override
  String get libraryGroupingSubtitle =>
      '라이브러리의 아티스트를 트랙 아티스트 또는 앨범 아티스트별로 그룹화합니다';

  @override
  String get libraryGroupArtist => '아티스트';

  @override
  String get libraryGroupAlbumArtist => '앨범 아티스트';

  @override
  String get offloadNever => '안 함';

  @override
  String get offload1Week => '1주일';

  @override
  String get offload1Month => '1개월';

  @override
  String get offload6Months => '6개월';

  @override
  String get offload1Year => '1년 이상';

  @override
  String get viewTrash => '휴지통 보기';

  @override
  String get viewTrashSubtitle => '삭제 표시된 트랙 보기 및 관리';

  @override
  String get restore => '복원';

  @override
  String get restoreTracks => '트랙 복원';

  @override
  String restoredTracks(int count) {
    return '$count개 트랙 복원됨';
  }

  @override
  String get deletePermanently => '영구 삭제';

  @override
  String get trashEmpty => '휴지통이 비어 있습니다';

  @override
  String get trashEmptySubtitle => '휴지통으로 이동한 트랙은 영구 삭제되기 전 7일 동안 여기에 보관됩니다';

  @override
  String trashDaysRemaining(int count) {
    return '영구 삭제까지 $count일 남음';
  }

  @override
  String trashHoursRemaining(int count) {
    return '영구 삭제까지 $count시간 남음';
  }

  @override
  String trashMinutesRemaining(int count) {
    return '영구 삭제까지 $count분 남음';
  }

  @override
  String get trashDeletingSoon => '곧 삭제됨';

  @override
  String get showcaseSkip => '건너뛰기';

  @override
  String get showcaseNext => '다음';

  @override
  String get showcaseLibraryTabsDesc => '트랙, 앨범, 아티스트, 장르 보기 간을 전환합니다.';

  @override
  String get showcaseFilterDesc => '앨범 제목, 아티스트 또는 태그로 라이브러리를 필터링합니다.';

  @override
  String get showcaseLibraryMixtapeDesc =>
      '친구들과 재생을 동기화할 공동 믹스테이프 세션을 시작하거나 참여하세요.';

  @override
  String get showcaseImportMediaDesc => '기기 폴더나 원격 서버를 스캔하여 오디오 트랙을 추가합니다.';

  @override
  String get showcaseSearchDesc => '음악 컬렉션 전체에서 트랙, 앨범, 아티스트를 검색합니다.';

  @override
  String get showcaseArtistHeaderDesc =>
      '아티스트 곡 재생, 디스코그래피 셔플 또는 아티스트 세부 정보를 수정합니다.';

  @override
  String get showcaseArtistAlbumsFilterDesc => '아티스트 앨범 목록을 빠르게 필터링합니다.';

  @override
  String get showcaseAlbumHeaderDesc => '앨범 곡 전체 재생, 셔플 또는 메타데이터 태그를 수정합니다.';

  @override
  String get showcaseAlbumTracksFilterDesc => '이 앨범 내 트랙을 빠르게 필터링합니다.';

  @override
  String get showcaseTrashDesc => '휴지통의 트랙을 선택하여 라이브러리로 복원하거나 영구 삭제합니다.';

  @override
  String get showcasePlaylistsAddDesc =>
      '일반 재생목록 또는 AI 기반 분위기 맞춤 스마트 재생목록을 생성합니다.';

  @override
  String get showcasePlaylistHeaderDesc => '재생목록 재생, 셔플, 이름 변경 또는 내보내기를 수행합니다.';

  @override
  String get showcasePlaylistFilterDesc => '재생목록 내의 트랙을 검색하고 순서를 재배치합니다.';

  @override
  String get showcaseNowPlayingScrubberDesc => '재생 위치를 이동하고 트랙 진행 시간을 확인합니다.';

  @override
  String get showcaseNowPlayingControlsDesc =>
      '재생, 일시정지, 곡 넘기기 및 셔플/반복 모드를 제어합니다.';

  @override
  String get showcaseNowPlayingQueueDesc => '재생 대기열을 열어 다음 트랙을 확인하고 순서를 관리합니다.';

  @override
  String get showcaseNowPlayingLyricsDesc =>
      '노래의 실시간 싱크 가사를 보거나 팟캐스트 에피소드 노트를 확인하세요.';

  @override
  String get showcaseNowPlayingSleepTimerDesc =>
      '지정된 시간 후 또는 트랙이 끝날 때 재생을 일시 중지하는 취침 타이머를 설정하세요.';

  @override
  String get showcaseLrcTrackPickerDesc => '이 LRC 가사 파일을 연결할 라이브러리 트랙을 검색합니다.';

  @override
  String get showcaseLyricsSaveDesc => '동기화된 LRC 타임스탬프를 오디오 태그나 파일에 저장합니다.';

  @override
  String get showcaseLyricsWaveformDesc =>
      '오디오 파형을 탐색하여 타임스탬프 타이밍을 정밀하게 조정합니다.';

  @override
  String get showcaseLyricsLinesDesc => '줄을 탭하여 실시간 재생에 맞춰 가사를 동기화합니다.';

  @override
  String get showcaseRemoteAddServerDesc =>
      '새로운 WebDAV, Subsonic, Plex 원격 스트리밍 서버를 추가합니다.';

  @override
  String get showcaseRemoteServersDesc =>
      '원격 음악 라이브러리를 탐색하고 오디오를 스트리밍하거나 오프라인으로 다운로드합니다.';

  @override
  String get showcaseRemoteServerTypeDesc =>
      '서버 프로토콜 선택: 직접 SSH 접속용 SFTP, Subsonic 또는 Plex.';

  @override
  String get showcaseRemoteBrowsePathDesc => '현재 원격 디렉터리 경로 및 서버 이름.';

  @override
  String get showcaseRemoteBrowseActionsDesc =>
      '원격 오디오 파일을 라이브러리에 가져오거나 진행 중인 다운로드를 확인합니다.';

  @override
  String get showcaseRemoteDownloadsDesc => '다운로드 진행 중, 대기, 실패, 완료 상태를 관리합니다.';

  @override
  String get showcaseRemoteImportsDesc =>
      '백그라운드 동기화, 메타데이터 추출 및 원격 트랙 색인 진행률을 확인합니다.';

  @override
  String get showcaseRssFeedHeaderDesc =>
      '팟캐스트 상세 정보를 확인하고 최신 에피소드를 재생하거나 피드를 새로고침합니다.';

  @override
  String get showcaseRssFeedSearchDesc => '에피소드 제목을 검색하고 발행일순으로 정렬합니다.';

  @override
  String get showcaseAppearanceThemeDesc => '시스템 테마 연동, 라이트 모드, 다크 모드 중 선택합니다.';

  @override
  String get showcaseAppearanceLayoutDesc =>
      '컴팩트한 목록 보기와 풍부한 미디어 타일 그리드 보기 간을 전환합니다.';

  @override
  String get showcaseColorSchemeDesc => 'Ember Audio 전체의 강조 색상 테마를 선택합니다.';

  @override
  String get showcaseVisualizerStyleDesc =>
      '바, 파형, 원형 스펙트럼, 앨범 아트 바 등 비주얼라이저 스타일을 선택합니다.';

  @override
  String get showcasePlaybackQualityDesc => '원격 재생 시 기본 스트리밍 품질을 설정합니다.';

  @override
  String get showcasePlaybackBehaviorDesc =>
      '재생 위치 복원 및 곡 간 크로스페이드 전환을 활성화합니다.';

  @override
  String get showcaseDownloadsQualityDesc => '오프라인 저장용 오디오 포맷 및 비트레이트를 선택합니다.';

  @override
  String get showcaseDownloadsConcurrencyDesc =>
      '동시 다운로드 수를 제한하여 대역폭과 배터리를 절약합니다.';

  @override
  String get showcaseRssAutoCheckDesc =>
      '구독한 팟캐스트 피드의 새 에피소드를 백그라운드에서 자동으로 확인합니다.';

  @override
  String get showcaseRssAutoDownloadDesc => '새 에피소드가 발행되면 기기에 자동으로 다운로드합니다.';

  @override
  String get showcaseOffloadDownloadsDesc =>
      '오랫동안 듣지 않은 다운로드 항목을 자동으로 제거하여 저장 공간을 확보합니다.';

  @override
  String get showcaseTrashBinDesc => '삭제된 곡을 관리하고 복원하거나 휴지통을 영구적으로 비웁니다.';

  @override
  String get showcaseCrashReportingDesc => '익명 오류 보고 및 진단 텔레메트리 전송을 설정합니다.';

  @override
  String get showcaseMixtapeHostDesc =>
      '친구들과 함께 실시간으로 음악을 방송하고 동기화할 공동 청취 세션을 호스팅하세요.';

  @override
  String get showcaseMixtapeJoinDesc =>
      '6자리 PIN 코드나 QR 코드로 활성화된 믹스테이프 세션에 참여해 함께 감상하세요.';

  @override
  String get showcaseEqualizerEnableDesc =>
      '사용자 지정 오디오 이퀄라이저 및 DSP 사운드 처리를 켜거나 끕니다.';

  @override
  String get showcaseEqualizerPresetsDesc =>
      'Bass Boost, Vocal, Rock 등 튜닝된 프리셋을 선택하거나 나만의 프리셋을 저장하세요.';

  @override
  String get showcaseEqualizerBandsDesc =>
      '각 주파수 슬라이더를 미세 조정하여 선호하는 음색으로 맞추세요.';

  @override
  String get showcaseScrobblingLastFmDesc =>
      'Last.fm 계정을 연결하여 들은 트랙을 자동으로 기록하고 감상 이력을 동기화하세요.';

  @override
  String get showcaseScrobblingListenBrainzDesc =>
      'ListenBrainz 사용자 토큰을 입력하여 오픈 감상 데이터를 전송하고 음악 인사이트를 발견하세요.';

  @override
  String get showcaseNowPlayingSpeedDesc => '오디오 재생 속도를 0.5배속에서 2.0배속까지 조정하세요.';

  @override
  String get showcaseAppearanceDensityDesc => '목록 및 컨트롤 전반의 정보 밀도와 간격을 설정하세요.';

  @override
  String get showcasePlaybackCrossfadeDesc =>
      '연속 재생되는 트랙 사이에 부드러운 크로스페이드 전환을 적용하세요.';

  @override
  String get showcasePlaybackNormalizeDesc =>
      '앨범 간 급격한 볼륨 차이를 방지하기 위해 음량을 자동으로 균일화합니다.';

  @override
  String get showcasePlaybackMoodPlaylistDesc =>
      '감상 습관의 변화에 맞춰 스마트 분위기 재생목록을 자동으로 업데이트합니다.';

  @override
  String get showcasePlaybackOfflineOnlyDesc =>
      'Wi-Fi에 연결되지 않았을 때는 로컬에 다운로드된 트랙만 재생하도록 제한합니다.';

  @override
  String get showcasePlaybackEqualizerDesc =>
      '그래픽 이퀄라이저를 열어 주파수, 사운드 프리셋 및 베이스 부스트를 조정하세요.';

  @override
  String get showcaseDownloadsWifiOnlyDesc =>
      '다운로드와 업데이트 확인을 Wi-Fi 연결 시로만 제한하여 모바일 데이터를 절약하세요.';

  @override
  String get showcaseDownloadsNotificationsDesc =>
      '다운로드 진행 상태를 알림 및 실시간 활동으로 받아보세요.';

  @override
  String get showcaseDownloadsIncompatibleDesc =>
      '서버 탐색 시 플레이어에서 지원되지 않는 미디어 파일을 자동으로 숨깁니다.';

  @override
  String get showcaseDownloadsDeleteCompletedDesc =>
      '청취가 완료된 팟캐스트 다운로드 에피소드를 자동으로 삭제합니다.';

  @override
  String get showcaseDownloadsClearCacheDesc =>
      '캐시 및 완료된 오디오 다운로드를 정리하여 기기 저장 공간을 확보하세요.';

  @override
  String get showcaseRssFrequencyDesc => '팟캐스트 피드에서 새 에피소드를 확인하는 주기를 선택하세요.';

  @override
  String get showcaseRssNotificationDesc =>
      '새 팟캐스트 에피소드가 발행되면 시스템 푸시 알림을 받습니다.';

  @override
  String get showcaseLibraryGroupingDesc =>
      '아티스트 분류 기준을 트랙 아티스트 또는 앨범 아티스트 중에서 선택하세요.';

  @override
  String get showcaseRegenerateThumbnailsDesc =>
      '캐시된 앨범 아트 썸네일을 모두 재생성하여 보관함 로딩 성능을 향상시키세요.';

  @override
  String get showcasePrivacyPolicyDesc => '투명한 개인정보 처리방침과 데이터 보안 정보를 검토하세요.';

  @override
  String get showcaseTermsOfUseDesc =>
      'Apple 표준 최종 사용자 사용권 계약(EULA) 및 법적 조항을 확인하세요.';

  @override
  String get showcaseAboutLegalDesc => '앱 버전 정보, 오픈 소스 라이선스 및 법적 고지 사항을 확인하세요.';

  @override
  String get showcaseExportDiagnosticsDesc =>
      '문제 해결을 돕기 위해 진단 로그 및 기기 상태 보고서를 생성하여 내보내세요.';

  @override
  String get showcaseResetToursDesc => '모든 온보딩 안내 투어를 초기화하여 기능 가이드를 다시 확인하세요.';

  @override
  String get showcaseScrobblePrefsDesc =>
      '팟캐스트 스크로블 설정을 관리하고 Wi-Fi 환경으로 스크로블을 제한하세요.';

  @override
  String get showcaseScrobbleQueueDesc =>
      '동기화 대기 중인 오프라인 큐를 확인하고 즉시 서버로 전송하세요.';

  @override
  String get showcaseEqualizerToneDesc => '전용 슬라이더로 저음을 강화하거나 고음을 선명하게 조절하세요.';

  @override
  String get showcaseMiniPlayerFavoriteDesc =>
      '하트 아이콘을 탭하여 이 트랙을 즐겨찾기에 빠르게 추가하거나 삭제하세요.';

  @override
  String get showcaseAlbumFavoriteDesc =>
      '하트 아이콘을 탭하여 이 앨범을 즐겨찾기에 빠르게 추가하거나 삭제하세요.';

  @override
  String get resetFeatureTours => '기능 투어 초기화';

  @override
  String get resetFeatureToursSubtitle => '모든 화면에서 앱 기능 안내 가이드를 다시 활성화합니다';

  @override
  String get featureToursResetSuccess => '기능 투어가 초기화되었습니다. 각 화면에서 다시 표시됩니다.';

  @override
  String get pauseEpisode => '에피소드 일시정지';

  @override
  String noEpisodesMatching(String query) {
    return '\"$query\"와 일치하는 에피소드가 없습니다';
  }

  @override
  String podcastEpisodeCount(int count) {
    return '에피소드 $count개';
  }

  @override
  String get pullDownToRefreshFeed => '아래로 당겨 피드 새로고침';

  @override
  String get episodeDescription => '에피소드 설명';

  @override
  String get noDescriptionAvailable => '이 에피소드에 대한 설명이 없습니다.';

  @override
  String get enableNotifications => '알림 활성화';

  @override
  String get disableNotifications => '알림 비활성화';

  @override
  String get enableAutoDownload => '자동 다운로드 활성화';

  @override
  String get disableAutoDownload => '자동 다운로드 비활성화';

  @override
  String get viewDescription => '설명 보기';

  @override
  String get viewDownloaded => '다운로드된 항목 보기';

  @override
  String get viewAll => '모두 보기';

  @override
  String get downloaded => '다운로드됨';

  @override
  String get noDownloadedEpisodes => '다운로드된 에피소드가 없습니다';

  @override
  String get proUnlockedTitle =>
      '🔥 Ember Pro에 오신 것을 환영합니다! Cloud Mixtapes가 잠금 해제되었습니다.';

  @override
  String get emberPro => 'EMBER PRO';

  @override
  String get emberProActivated =>
      '이제 모든 프리미엄 기능이 잠금 해제되었습니다. 클라우드 릴레이를 통해 친구들과 함께 연주를 즐겨보세요!';

  @override
  String get proPaywallHeadline => '어디서나\nCloud Mixtapes 호스팅';

  @override
  String get proPaywallSubheadline =>
      'Wi-Fi나 셀룰러 네트워크에 관계없이 설정 없이 친구들과 함께 음악을 즐기세요.';

  @override
  String get proFeatureCrossNetworkRelayTitle => '크로스 네트워크 릴레이';

  @override
  String get proFeatureCrossNetworkRelayDesc =>
      '게스트는 어떤 네트워크에서든 6자리 방 코드로 즉시 참여할 수 있습니다.';

  @override
  String get proFeatureSyncPlaybackTitle => '50ms 미만 초저지연 동기화 재생';

  @override
  String get proFeatureSyncPlaybackDesc =>
      'Cloudflare Durable Objects 기반으로 지연 없는 대기열 및 투표 지원.';

  @override
  String get proFeatureArtworkStreamingTitle => '실시간 앨범 아트워크 스트리밍';

  @override
  String get proFeatureArtworkStreamingDesc =>
      '고해상도 앨범 썸네일을 자동으로 인코딩하여 게스트에게 전송합니다.';

  @override
  String get proFeatureUnlimitedFriendsTitle => '무제한 친구 초대';

  @override
  String get proFeatureUnlimitedFriendsDesc =>
      '호스트만 Pro가 필요하며, 모든 친구들은 무료로 참여할 수 있습니다.';

  @override
  String get proPlanAnnual => '연간 요금제';

  @override
  String get proPlanAnnualBadge => '최고 인기 • 68% 절약';

  @override
  String get proPlanMonthly => '월간 요금제';

  @override
  String get proPlanMonthlyBadge => '30% 절약';

  @override
  String get proPlanWeekly => '주간 요금제';

  @override
  String get proPlanWeeklySubtitle => '언제든 취소 가능';

  @override
  String get proConnectingToStore =>
      '스토어 연결 중... (App Store Connect에서 StoreKit IAP를 구성하세요)';

  @override
  String get proContinueButton => 'Ember Pro로 계속하기';

  @override
  String get restorePurchases => '구매 내역 복원';

  @override
  String get notNow => '나중에';

  @override
  String get proSubscriptionDisclaimer =>
      '구독은 자동으로 갱신됩니다. Apple App Store 또는 Google Play 설정에서 언제든지 취소할 수 있습니다.';

  @override
  String get termsOfUseEula => '이용약관 (EULA)';

  @override
  String get cloudRelayServer => '클라우드 릴레이 서버';

  @override
  String get cloudRelayServerNotice =>
      '공식 릴레이(api.emberaud.io)는 Ember Pro 구독이 필요합니다. 저장소를 복제하고 Cloudflare나 VPS에 자체 서버를 배포한 경우 도메인을 입력하여 무료로 호스팅하세요.';

  @override
  String get customServerDomain => '사용자 지정 서버 도메인';

  @override
  String get customServerDomainHint => '예: mixtape.yourdomain.com';

  @override
  String get resetToDefault => '기본값으로 초기화';

  @override
  String get mixtapeSessions => 'Mixtape 세션';

  @override
  String get collaborativeListening => '함께 듣기';

  @override
  String get collaborativeListeningSubtitle =>
      '계정 없이 클라우드나 로컬 Wi-Fi로 다 함께 음악을 감상하세요.';

  @override
  String get startMixtape => 'Mixtape 시작';

  @override
  String get startMixtapeSubtitle => '재생을 호스팅하고 친구들이 곡을 추가하고 투표하도록 허용합니다';

  @override
  String get hostDisplayName => '호스트 표시 이름';

  @override
  String get hostDisplayNameHint => '예: Alex';

  @override
  String get cloud => '클라우드';

  @override
  String get selfHostedBadge => '자체 호스팅';

  @override
  String get localWiFi => '로컬 Wi-Fi';

  @override
  String get startMixtapeButton => 'Mixtape 시작';

  @override
  String get joinMixtape => 'Mixtape 참여';

  @override
  String get joinMixtapeSubtitle => '근처 세션에 연결하거나 PIN 입력';

  @override
  String get findAndJoinSessions => '세션 검색 및 참여';

  @override
  String addedToMixtapeTrack(String title) {
    return 'Mixtape에 추가됨: $title';
  }

  @override
  String get typeAboveToSearchHost => '위에서 호스트 라이브러리를 검색하세요';

  @override
  String noTracksFoundMatching(String query) {
    return '\"$query\"에 일치하는 곡을 찾을 수 없습니다';
  }

  @override
  String get changeYourNickname => '닉네임 변경';

  @override
  String get nickname => '닉네임';

  @override
  String get enterYourNickname => '닉네임을 입력하세요';

  @override
  String get mixtapeSession => 'Mixtape 세션';

  @override
  String get notConnectedToMixtape => 'Mixtape 세션에 연결되지 않음';

  @override
  String hostMixtapeTitle(String nickname) {
    return '$nickname님의 Mixtape';
  }

  @override
  String get searchHostLibraryAndAdd => '호스트 라이브러리 검색 및 곡 추가';

  @override
  String get nowPlayingOnHost => '호스트에서 재생 중';

  @override
  String get noTrackPlaying => '재생 중인 곡 없음';

  @override
  String get waitingForHostMusic => '호스트가 음악을 재생하기를 기다리는 중...';

  @override
  String get yourIdentity => '내 프로필';

  @override
  String get nameLockedByHost => '호스트에 의해 이름이 고정되었습니다';

  @override
  String get locked => '고정됨';

  @override
  String get rename => '이름 변경';

  @override
  String get lockedByHost => '호스트에 의해 고정됨';

  @override
  String participantsHeaderCount(int count) {
    return '참여자 ($count)';
  }

  @override
  String get youBadge => '나';

  @override
  String get hostBadge => '호스트';

  @override
  String get renameYourself => '내 이름 변경';

  @override
  String get leaveMixtape => 'Mixtape 나가기';

  @override
  String get manageGuest => '게스트 관리';

  @override
  String get guestNickname => '게스트 닉네임';

  @override
  String get enterNewNickname => '새 닉네임 입력';

  @override
  String get lockName => '이름 고정';

  @override
  String get preventGuestRenaming => '게스트가 스스로 이름을 변경하지 못하도록 방지';

  @override
  String get mixtapeHost => 'Mixtape 호스트';

  @override
  String get noActiveHostSession => '활성 호스트 세션이 없습니다';

  @override
  String get cloudHostingBadge => '클라우드 호스팅';

  @override
  String get hostingBadge => '호스팅 중';

  @override
  String get roomCodeHeader => '방 코드';

  @override
  String get roomPinHeader => '방 PIN';

  @override
  String get copyCode => '코드 복사';

  @override
  String get copyPin => 'PIN 복사';

  @override
  String get roomCodeCopied => '방 코드가 클립보드에 복사되었습니다';

  @override
  String get roomPinCopied => '방 PIN이 클립보드에 복사되었습니다';

  @override
  String get scanToJoinCloud => '어디서나 스캔하거나 링크를 열어 참여';

  @override
  String get scanToJoinLocal => 'Ember Audio로 스캔하여 참여';

  @override
  String get directJoinLink => '직접 참여 링크';

  @override
  String get webCompanion => '웹 컴패니언';

  @override
  String get copyLink => '링크 복사';

  @override
  String get joinLinkCopied => '참여 링크가 복사되었습니다';

  @override
  String get sessionPermissions => '세션 권한';

  @override
  String get guestPlaybackControls => '게스트 재생 제어';

  @override
  String get allowGuestsToControlPlayback => '게스트의 일시정지, 재생 및 곡 건너뛰기 허용';

  @override
  String get queueReordering => '대기열 순서 변경';

  @override
  String get allowGuestsToReorderQueue => '게스트의 재생 순서 변경 허용';

  @override
  String get guestTrackSubmissions => '게스트 곡 신청';

  @override
  String get allowGuestsToSubmitTracks => '게스트의 곡 검색 및 추가 허용';

  @override
  String get nameLocked => '이름 고정됨';

  @override
  String get unlockGuestName => '게스트 이름 고정 해제';

  @override
  String get lockGuestName => '게스트 이름 고정';

  @override
  String get renameGuest => '게스트 이름 변경';

  @override
  String get removeParticipant => '참여자 내보내기';

  @override
  String get endMixtapeSession => 'Mixtape 세션 종료';

  @override
  String get invalidMixtapeQrCode => '유효하지 않은 Mixtape QR 코드';

  @override
  String get cloudCodeTab => '클라우드 코드';

  @override
  String get nearbyWifiTab => '주변 Wi-Fi';

  @override
  String get manualIpTab => '수동 IP';

  @override
  String get yourNicknameOptional => '닉네임 (선택사항)';

  @override
  String get nicknameNatoHint => '미입력 시 NATO 문자 기본 사용 (예: Alfa)';

  @override
  String get scanQrCodeToJoin => 'QR 코드를 스캔하여 참여';

  @override
  String get cloudRoomCodeHeader => '클라우드 방 코드';

  @override
  String get enterRoomCodePrompt => '호스트가 제공한 6자리 방 코드를 입력하세요.';

  @override
  String get sixLetterRoomCode => '6자리 방 코드';

  @override
  String get pleaseEnterValidRoomCode => '올바른 6자리 방 코드를 입력하세요';

  @override
  String get joinCloudMixtape => 'Cloud Mixtape 참여';

  @override
  String get scanningLocalWifiForMixtapes => '로컬 Wi-Fi에서 Mixtape 검색 중...';

  @override
  String get foundSessionsHeader => '발견된 세션';

  @override
  String get directWifiHeader => 'Wi-Fi 직접 연결';

  @override
  String get hostIpAddress => '호스트 IP 주소';

  @override
  String get hostIpHint => '예: 192.168.1.45';

  @override
  String get fourDigitRoomPin => '4자리 방 PIN';

  @override
  String get roomPinHint => '예: 7842';

  @override
  String get pleaseEnterHostIpAndPin => '호스트 IP와 PIN을 입력하세요';

  @override
  String get connectToSession => '세션에 연결';

  @override
  String get mixtapeLive => 'Mixtape 라이브';

  @override
  String get mixtapeActive => 'Mixtape 활성';

  @override
  String get mixtape => 'Mixtape';

  @override
  String addedByParticipant(String nickname) {
    return '$nickname님이 추가함';
  }

  @override
  String get replay10s => '10초 뒤로';

  @override
  String get forward10s => '10초 앞으로';

  @override
  String get noTracksInLibrary => '라이브러리에 곡이 없습니다';

  @override
  String get importSomeMusicFirst => '먼저 음악을 가져오세요';

  @override
  String noTracksMatchingQuery(String query) {
    return '\"$query\"에 일치하는 곡이 없습니다';
  }

  @override
  String cannotPlayWithoutInternet(String title) {
    return '인터넷 연결 없이는 \"$title\"을(를) 재생할 수 없습니다.';
  }

  @override
  String get viewTracks => '트랙 보기';

  @override
  String get inLibrary => '라이브러리에 있음';

  @override
  String get statusPlayed => '재생 완료';

  @override
  String versionWithBuild(String version, String build) {
    return '버전 $version ($build)';
  }

  @override
  String versionWithoutBuild(String version) {
    return '버전 $version';
  }

  @override
  String get madeWithLove => '인간이 ❤️를 담아 제작함.';

  @override
  String get searchSongsArtistsAlbumsHint => '곡, 아티스트, 앨범 검색...';

  @override
  String get join => '참여';

  @override
  String get privacyPolicy => '개인정보 처리방침';

  @override
  String mixtapeConnectedSelfHostedRelay(String host) {
    return '$host의 자체 호스팅 릴레이에 연결되었습니다.';
  }

  @override
  String get mixtapeCloudGuestsInfo =>
      '게스트는 6자리 방 코드를 사용하여 모바일 데이터 또는 모든 Wi-Fi에서 참여할 수 있습니다.';

  @override
  String get mixtapeLocalWifiGuestsInfo =>
      '게스트는 동일한 로컬 Wi-Fi 네트워크에 연결되어 있어야 합니다.';

  @override
  String mixtapeCustomRelayStatus(String host) {
    return '릴레이: $host(사용자 지정 무료)';
  }

  @override
  String get mixtapeOfficialRelayStatus => '릴레이: api.emberaud.io(공식)';

  @override
  String get sleepTimer => '취침 예약 타이머';

  @override
  String get sleepTimerTurnOff => '타이머 끄기';

  @override
  String get sleepTimerEndOfTrack => '현재 트랙 끝날 때';

  @override
  String get sleepTimerEndOfEpisode => '현재 에피소드 끝날 때';

  @override
  String get sleepTimerFadeOut => '오디오 페이드아웃';

  @override
  String get sleepTimerFadeOutDesc => '마지막 30초 동안 서서히 볼륨을 낮춥니다';

  @override
  String get sleepTimerCustom => '사용자 지정 시간';

  @override
  String get sleepTimerAdd5Min => '+5분';

  @override
  String get sleepTimerAdd15Min => '+15분';

  @override
  String get sleepTimerCancelled => '취침 예약 타이머가 꺼졌습니다';

  @override
  String sleepTimerSetFor(String time) {
    return '$time 후 타이머 설정됨';
  }

  @override
  String sleepTimerActive(String time) {
    return '취침 타이머: $time';
  }

  @override
  String sleepTimerMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count분',
    );
    return '$_temp0';
  }

  @override
  String get equalizer => '이퀄라이저';

  @override
  String get equalizerEnable => '이퀄라이저 활성화';

  @override
  String get equalizerDescription => '10밴드 주파수 응답 및 톤 제어 조정';

  @override
  String get equalizerPresets => '사전 설정';

  @override
  String get equalizerPreset => '사전 설정';

  @override
  String get equalizerReset => '초기화';

  @override
  String get equalizerSavePreset => '사전 설정 저장';

  @override
  String get equalizerPresetName => '사전 설정 이름';

  @override
  String get equalizerDeletePreset => '사전 설정 삭제';

  @override
  String get equalizerCustom => '사용자 지정';

  @override
  String get equalizerToneControls => '톤 컨트롤';

  @override
  String get equalizerBassBoost => '베이스 부스트';

  @override
  String get equalizerTrebleBoost => '고음';

  @override
  String get equalizerPresetFlat => '플랫';

  @override
  String get equalizerPresetAcoustic => '어쿠스틱';

  @override
  String get equalizerPresetBassBooster => '베이스 부스터';

  @override
  String get equalizerPresetBassReducer => '베이스 감쇠';

  @override
  String get equalizerPresetClassical => '클래식';

  @override
  String get equalizerPresetElectronic => '일렉트로닉';

  @override
  String get equalizerPresetHipHop => '힙합';

  @override
  String get equalizerPresetPop => '팝';

  @override
  String get equalizerPresetRock => '록';

  @override
  String get equalizerPresetVocalBoost => '보컬 부스트';

  @override
  String equalizerPresetSaved(String name) {
    return '사전 설정 \"$name\" 저장됨';
  }

  @override
  String equalizerPresetDeleted(String name) {
    return '사전 설정 \"$name\" 삭제됨';
  }

  @override
  String get favorites => '즐겨찾기';

  @override
  String get favorite => '즐겨찾기';

  @override
  String get addToFavorites => '즐겨찾기에 추가';

  @override
  String get removeFromFavorites => '즐겨찾기에서 제거';

  @override
  String get addedToFavorites => '즐겨찾기에 추가됨';

  @override
  String get removedFromFavorites => '즐겨찾기에서 제거됨';

  @override
  String get favoritesDescription => '즐겨찾는 트랙';

  @override
  String get noFavoritesYet => '아직 즐겨찾기가 없습니다';

  @override
  String get noFavoritesYetDesc => '노래의 하트 아이콘을 눌러 즐겨찾기에 추가하세요';

  @override
  String get audioOutput => '오디오 출력';

  @override
  String get wirelessAudio => '무선 오디오';

  @override
  String get standardAudioOutput => '내장 / 유선 출력';

  @override
  String get speaker => '스피커';

  @override
  String get headphones => '헤드폰';

  @override
  String get bluetooth => 'Bluetooth';

  @override
  String get airPlay => 'AirPlay';

  @override
  String get castAudio => 'Cast / 무선 오디오';

  @override
  String connectedTo(String device) {
    return '$device에 연결됨';
  }

  @override
  String get airPlayOrBluetooth => 'AirPlay 및 Bluetooth';

  @override
  String get switchAudioDevice => '오디오 기기 전환';

  @override
  String get activeRoute => '활성';

  @override
  String get offlineOnlyWhenNoWifi => 'Wi-Fi 미연결 / 비행기 탑승 모드 시 다운로드된 곡만 재생';

  @override
  String get offlineOnlyWhenNoWifiDesc =>
      '비행기 탑승 모드 또는 Wi-Fi 미연결 시 원격 파일 스트리밍을 방지합니다.';

  @override
  String get trackNotDownloadedForOfflinePlayback =>
      '오프라인 재생용으로 다운로드되지 않은 트랙입니다.';

  @override
  String get scrobbling => '스크로블링';

  @override
  String get enableLastFm => 'Last.fm 활성화';

  @override
  String get enableListenBrainz => 'ListenBrainz 활성화';

  @override
  String get lastFm => 'Last.fm';

  @override
  String get lastFmAccount => 'Last.fm 계정';

  @override
  String get lastFmCredentialsNotice =>
      '로그인 정보는 Last.fm에만 공유되며 다른 누구와도 공유되지 않습니다.';

  @override
  String get listenBrainz => 'ListenBrainz';

  @override
  String get listenBrainzAccount => 'ListenBrainz 계정';

  @override
  String get listenBrainzCredentialsNotice =>
      '토큰은 ListenBrainz에만 공유되며 다른 누구와도 공유되지 않습니다.';

  @override
  String get logInToScrobble => '로그인하여 음악 재생 기록을 스크로블하세요';

  @override
  String get enterUserToken => 'ListenBrainz 프로필에서 사용자 토큰을 입력하세요';

  @override
  String authenticatedAs(String username) {
    return '$username(으)로 연결됨';
  }

  @override
  String get notConnected => '연결되지 않음';

  @override
  String get connect => '연결';

  @override
  String get userToken => '사용자 토큰';

  @override
  String get scrobblePodcasts => '팟캐스트 스크로블';

  @override
  String get scrobblePodcastsDesc => '팟캐스트 에피소드 재생 기록 제출';

  @override
  String get scrobbleWifiOnly => 'Wi-Fi 연결 시에만 스크로블';

  @override
  String get scrobbleWifiOnlyDesc => '셀룰러 네트워크에서는 대기열에 저장하고 Wi-Fi 연결 시 전송합니다';

  @override
  String get pendingScrobbles => '대기 중인 스크로블';

  @override
  String pendingScrobblesCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString개의 대기 중인 스크로블',
    );
    return '$_temp0';
  }

  @override
  String get offlineQueueSyncDesc => '오프라인 스크로블은 다시 연결되면 자동으로 동기화됩니다';

  @override
  String get flushScrobblesNow => '지금 동기화';

  @override
  String scrobblesFlushed(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString개의 스크로블 동기화 완료',
    );
    return '$_temp0';
  }

  @override
  String get exportDiagnosticReport => '진단 보고서 내보내기';

  @override
  String get exportDiagnosticReportSubtitle => '문제 해결을 위한 익명화된 보고서 생성 및 공유';

  @override
  String get termsOfUseSubtitle =>
      'Apple 표준 EULA(App Store 배포용 · 소스 코드는 AGPL-3.0)';

  @override
  String get viewOnline => '온라인에서 보기';

  @override
  String get offload => '오프로드';

  @override
  String trackOffloaded(String title) {
    return '\"$title\" 오프로드됨';
  }

  @override
  String offloadedTracksCount(int count) {
    return '$count개 트랙 오프로드됨';
  }

  @override
  String offloadingTracksCount(int count) {
    return '$count개 트랙 오프로드 중...';
  }

  @override
  String tracksRemainingSubtitle(int count, String duration) {
    return '$count개 남음 ($duration 남음)';
  }

  @override
  String get libraryGroupAlbum => '앨범';

  @override
  String get offlineOnlyDuration => '활성화 유지 시간';

  @override
  String get offlineOnlyDurationUntilTurnedOff => '직접 끌 때까지';

  @override
  String get offlineOnlyDurationUntilTurnedOffDesc => '이 설정을 끌 때까지 계속 활성화됩니다.';

  @override
  String get offlineOnlyDuration30Min => '30분';

  @override
  String get offlineOnlyDuration1Hour => '1시간';

  @override
  String get offlineOnlyDuration2Hours => '2시간';

  @override
  String get offlineOnlyDuration4Hours => '4시간';

  @override
  String get offlineOnlyDuration8Hours => '8시간';

  @override
  String get offlineOnlyDuration12Hours => '12시간';

  @override
  String get offlineOnlyDuration24Hours => '24시간';

  @override
  String offlineOnlyTurnsOffAt(String time) {
    return '$time에 자동으로 꺼집니다.';
  }

  @override
  String offlineOnlyTurnsOffTomorrowAt(String time) {
    return '내일 $time에 자동으로 꺼집니다.';
  }

  @override
  String get downloadAllTracks => '모든 트랙 다운로드';

  @override
  String get mixtapeQueueDialogTitle => 'Mixtape 대기열';

  @override
  String mixtapeQueueDialogMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개의 다음 트랙',
    );
    return '현재 대기열에 $_temp0이 있습니다. 이 Mixtape 세션에서 새 대기열을 시작하시겠습니까, 아니면 현재 대기열을 사용하시겠습니까?';
  }

  @override
  String get startNewQueue => '새 대기열 시작';

  @override
  String get useCurrentQueue => '현재 대기열 사용';

  @override
  String enterRoomPinPrompt(String sessionName) {
    return '$sessionName에 참가하려면 호스트 기기에 표시된 4자리 PIN을 입력하세요.';
  }

  @override
  String get confirmExternalHostTitle => '호스트에 연결할까요?';

  @override
  String confirmExternalHostMessage(String host) {
    return '이 QR 코드는 $host에 연결됩니다. 신뢰할 수 있는 사람이 호스팅하는 Mixtape 세션에만 참가하세요.';
  }

  @override
  String get hideFromMixtapeSearch => 'Mixtape 검색에서 숨기기';

  @override
  String get unhideFromMixtapeSearch => 'Mixtape 검색에서 숨기기 해제';

  @override
  String get hiddenFromMixtapeSearch => 'Mixtape 검색에서 숨겨졌습니다';

  @override
  String get unhiddenFromMixtapeSearch => 'Mixtape 검색에 표시됩니다';

  @override
  String get mixtapeLocalIdleKeepOpenHint =>
      'Wi-Fi 게스트가 연결을 유지하고 검색할 수 있도록 Ember를 열어 두거나 트랙을 재생하세요.';

  @override
  String get keepScreenOn => '화면 켜짐 유지';

  @override
  String get keepScreenOnWhileHostingSubtitle =>
      '이 Mixtape 세션 동안 화면 자동 잠금을 방지합니다';

  @override
  String get keepScreenOnDefaultSubtitle =>
      'Mixtape 호스팅 시 자동으로 화면을 켜짐 상태로 유지합니다';

  @override
  String get mixtapeSectionGuestSearch => '게스트 검색 및 콘텐츠';

  @override
  String get mixtapeSectionHostingDefaults => '호스트 기본 설정';

  @override
  String get mixtapeSectionDefaultPermissions => '기본 세션 권한';

  @override
  String get mixtapeSectionSessionLimits => '세션 제한';

  @override
  String get mixtapeSectionNetworkRelay => '네트워크 및 릴레이';

  @override
  String get mixtapeHiddenItemsTitle => 'Mixtape 검색에서 숨긴 항목';

  @override
  String mixtapeHiddenItemsCount(int count) {
    return '$count개 숨김';
  }

  @override
  String get mixtapeHiddenItemsNone => '없음';

  @override
  String get mixtapeHiddenItemsEmpty =>
      'Mixtape 게스트 검색에서 숨긴 트랙, 앨범 또는 아티스트가 없습니다.';

  @override
  String get mixtapeUnhideAll => '모두 숨기기 해제';

  @override
  String get mixtapeUnhideAllConfirm =>
      '숨긴 모든 트랙, 앨범 및 아티스트를 게스트 Mixtape 검색에 다시 표시할까요?';

  @override
  String get mixtapeHideExplicit => '노골적 트랙 숨기기';

  @override
  String get mixtapeHideExplicitSubtitle => '게스트 Mixtape 검색 및 요청에서 노골적 트랙 제외';

  @override
  String get mixtapeDefaultHostNickname => '기본 호스트 닉네임';

  @override
  String get mixtapeDefaultHostingMode => '기본 호스팅 모드';

  @override
  String get mixtapeQueueStartBehavior => '시작 시 대기열 동작';

  @override
  String get mixtapeQueueBehaviorAsk => '매번 묻기';

  @override
  String get mixtapeQueueBehaviorStartNew => '항상 새 대기열 시작';

  @override
  String get mixtapeQueueBehaviorUseCurrent => '항상 현재 대기열 사용';

  @override
  String get guestTrackRemoval => '게스트 트랙 삭제';

  @override
  String get allowGuestsToRemoveTracks => '게스트가 대기열의 모든 트랙을 삭제할 수 있도록 허용';

  @override
  String get lockGuestNicknamesByDefault => '게스트 닉네임 기본 잠금';

  @override
  String get lockGuestNicknamesByDefaultSubtitle =>
      '호스트가 잠금을 해제할 때까지 할당된 게스트 닉네임 유지';

  @override
  String get mixtapeMaxGuests => '최대 게스트 수';

  @override
  String get mixtapeMaxQueueLength => '최대 대기열 길이';

  @override
  String get mixtapeLocalServerPort => '로컬 Wi-Fi 서버 포트';

  @override
  String get mixtapeLocalServerPortHint => '1024 – 65535 (기본값 8080)';

  @override
  String get mixtapeInvalidPortRange => '1024에서 65535 사이의 포트를 입력하세요.';

  @override
  String get screenOrientation => '화면 방향';

  @override
  String get orientationSystem => '자동';

  @override
  String get orientationSystemSubtitle => '기기 회전을 따릅니다.';

  @override
  String get orientationPortrait => '세로';

  @override
  String get orientationPortraitSubtitle => '앱을 세로 방향으로 고정합니다.';

  @override
  String get orientationLandscape => '가로';

  @override
  String get orientationLandscapeSubtitle => '앱을 가로 방향으로 고정합니다.';

  @override
  String get showcaseAppearanceOrientationDesc =>
      '앱을 자동으로 회전할지, 세로 또는 가로 모드로 고정할지 선택하세요.';

  @override
  String get sourceCodeAndLicenseTitle => '소스 코드 및 라이선스 (AGPL-3.0)';

  @override
  String get sourceCodeAndLicenseSubtitle =>
      'GNU AGPL-3.0 자유 소프트웨어 · GitHub에서 소스 보기';

  @override
  String get showcaseSourceCodeDesc =>
      'Ember Audio의 공개 소스 코드 저장소와 GNU AGPL-3.0 라이선스를 확인하세요.';

  @override
  String get aboutLicenseTitle => '라이선스 및 소스 코드';

  @override
  String get aboutLicenseBody =>
      'Copyright © 2026 Morning Light Development LLC.\nEmber Audio는 GNU Affero General Public License v3.0 이상(AGPL-3.0-or-later)에 따라 배포되는 자유 소프트웨어이며, 앱 스토어 배포 및 플랫폼 SDK에 대한 제7조 예외 조항이 포함됩니다. AGPL-3.0 조건에 따라 재배포 및 수정할 수 있으며, 어떠한 보증도 제공되지 않습니다.';

  @override
  String get aboutMediaEngineCreditsBody =>
      '오디오 재생은 media_kit_libs_audio를 통해 FFmpeg(GNU LGPL-3.0+) 및 libmpv(GNU LGPL-2.1+)를 동적 링크합니다. AGPL-3.0, LGPL-3.0, LGPL-2.1 및 서드파티 고지 전문은 아래 오픈 소스 라이선스에서 확인하세요.';

  @override
  String get sourceCodeGithub => '소스 코드 (GitHub)';

  @override
  String get licenseAgplLabel => '라이선스 (AGPL-3.0)';

  @override
  String get downloadStorageLimit => '다운로드 저장 공간 제한';

  @override
  String get downloadStorageLimitDesc =>
      '다운로드한 오디오의 최대 저장 공간입니다. 기기 여유 공간은 항상 최소 500 MB 이상 유지됩니다.';

  @override
  String get downloadStorageLimitUnlimited => '제한 없음';

  @override
  String downloadStorageLimitGb(int gb) {
    return '$gb GB';
  }

  @override
  String downloadStorageUsage(String used) {
    return '$used 사용 중';
  }

  @override
  String downloadStorageUsageOfLimit(String used, String limit) {
    return '$limit 중 $used 사용 중';
  }

  @override
  String get showcaseDownloadsStorageLimitDesc =>
      '다운로드한 트랙과 팟캐스트가 사용할 수 있는 로컬 저장 공간을 제한합니다. 기기 여유 공간은 항상 최소 500 MB 이상 유지됩니다.';

  @override
  String get collapsePlayer => '플레이어 접기';

  @override
  String get buffering => '버퍼링 중';

  @override
  String get playbackPosition => '재생 위치';

  @override
  String get clear => '지우기';

  @override
  String get done => '완료';

  @override
  String get edit => '편집';

  @override
  String get zoomIn => '확대';

  @override
  String get zoomOut => '축소';

  @override
  String get switchToVisualizer => '비주얼라이저로 전환';

  @override
  String get switchToArtwork => '앨범 아트로 전환';

  @override
  String get shuffleOn => '셔플: 켜짐';

  @override
  String get shuffleOff => '셔플: 꺼짐';

  @override
  String get repeatOff => '반복: 꺼짐';

  @override
  String get repeatAll => '반복: 전체';

  @override
  String get repeatOne => '반복: 한 곡';

  @override
  String get playbackStatusPlaying => '재생 중';

  @override
  String get playbackStatusPaused => '일시정지됨';

  @override
  String get serverName => '서버 이름';

  @override
  String fieldRequired(String field) {
    return '$field 항목은 필수입니다';
  }

  @override
  String get invalidPortRange => '유효한 포트(1–65535)를 입력하세요';

  @override
  String get invalidServerUrlScheme => 'URL은 http:// 또는 https://로 시작해야 합니다';

  @override
  String get showPassword => '비밀번호 표시';

  @override
  String get hidePassword => '비밀번호 숨기기';

  @override
  String get showFrontCover => '앞면 커버 보기';

  @override
  String get showBackCover => '뒷면 커버 보기';

  @override
  String importProcessingFilesProgress(int current, int total, int percent) {
    return '$total개 중 $current개 파일 처리 중 ($percent%)';
  }

  @override
  String get importProcessingLibraryFiles => '라이브러리 파일 처리 중...';

  @override
  String get getStarted => '시작하기';

  @override
  String get proPlansLoadFailed => '스토어에서 구독 요금제를 불러올 수 없습니다. 다시 시도해 주세요.';

  @override
  String proRateWeekly(String price) {
    return '주 ($price)';
  }

  @override
  String proRateMonthly(String price) {
    return '개월 ($price)';
  }

  @override
  String proRateAnnual(String price) {
    return '년 ($price)';
  }

  @override
  String proAutoRenewalTermsApple(String rate) {
    return '구매 확인 시 App Store 계정에 요금이 청구됩니다. 현재 기간 종료 최소 24시간 전에 App Store 계정 설정에서 취소하지 않으면 구독은 매 $rate마다 자동 갱신됩니다. Apple ID 계정 설정에서 언제든지 구독을 관리하거나 취소할 수 있습니다. 계속을 탭하면 자동 갱신, 이용약관(EULA) 및 개인정보 처리방침에 동의하게 됩니다.';
  }

  @override
  String proAutoRenewalTermsGoogle(String rate) {
    return '구매 확인 시 Google Play 계정에 요금이 청구됩니다. 현재 기간이 끝나기 전에 Google Play 구독에서 취소하지 않으면 구독은 매 $rate마다 자동 갱신됩니다. Ember Audio 소스 코드는 GNU AGPL-3.0 라이선스가 적용되며, 구독을 통해 호스팅된 클라우드 믹스테이프 릴레이가 잠금 해제됩니다.';
  }

  @override
  String get loading => '불러오는 중';

  @override
  String get rssPreferSkipRewindControls => '10초 앞으로/뒤로 이동 버튼 우선 사용';

  @override
  String get rssPreferSkipRewindControlsDesc =>
      '잠금 화면 및 미디어 센터에서 이전/다음 버튼 대신 10초 앞으로 및 뒤로 이동 버튼을 표시합니다';

  @override
  String get showcaseRssPreferSkipRewindDesc =>
      '팟캐스트 에피소드 재생 시 잠금 화면과 미디어 센터에 이전/다음 대신 10초 뒤로 및 앞으로 이동 컨트롤을 표시합니다.';
}
