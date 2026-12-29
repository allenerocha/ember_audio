// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import CarPlay
import UIKit
import MediaPlayer
import ImageIO

@available(iOS 14.0, *)
class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate, CPNowPlayingTemplateObserver, CPInterfaceControllerDelegate {
  static weak var shared: CarPlaySceneDelegate?

  private var interfaceController: CPInterfaceController?
  private var rawData: [String: Any]?
  private var tabBarTemplate: CPTabBarTemplate?
  private var libraryTemplate: CPListTemplate?
  private var playlistsTemplate: CPListTemplate?
  private var rssFeedsTemplate: CPListTemplate?
  private var currentLayoutMode: String?
  private var isPushingTemplate: Bool = false
  private var isPoppingTemplate: Bool = false
  private var queueUpdateWorkItem: DispatchWorkItem?
  private var nowPlayingButtonsConfigured: Bool = false
  private var nowPlayingButtons: [CPNowPlayingButton] = []
  private var shuffleNowPlayingButton: CPNowPlayingShuffleButton?
  private var repeatNowPlayingButton: CPNowPlayingRepeatButton?

  private var isShuffleEnabled: Bool = false
  private var repeatMode: String = "off"
  private var currentQueue: [[String: Any]] = []
  private var currentQueueIndex: Int = 0
  private var localizedStrings: [String: String] = [:]

  private let imageCache: NSCache<NSString, UIImage> = {
    let cache = NSCache<NSString, UIImage>()
    cache.countLimit = 150
    cache.totalCostLimit = 8 * 1024 * 1024
    return cache
  }()

  private let imageLoadQueue: OperationQueue = {
    let queue = OperationQueue()
    queue.name = "com.emberaudio.carplay.imageloader"
    queue.maxConcurrentOperationCount = 2
    queue.qualityOfService = .utility
    return queue
  }()

  private var inFlightLoads: [String: [(UIImage) -> Void]] = [:]

  private func localizedString(_ key: String, fallback: String) -> String {
    return localizedStrings[key] ?? fallback
  }

  private func createVoiceBarButton() -> CPBarButton {
    let micImage = UIImage(systemName: "mic.fill") ?? UIImage()
    let button = CPBarButton(image: micImage) { [weak self] _ in
      guard let self = self, let interfaceController = self.interfaceController else { return }
      CarPlayChannelHandler.shared.pausePlayback()
      CarPlayVoiceController.shared.startVoiceControl(interfaceController: interfaceController)
    }
    return button
  }

  @objc private func handleMemoryWarning() {
    NativeLogger.log("[CarPlayScene] Memory warning received: purging image cache and cancelling pending image loads")
    cancelPendingImageLoads()
    imageCache.removeAllObjects()
  }

  private func cancelPendingImageLoads() {
    imageLoadQueue.cancelAllOperations()
    inFlightLoads.removeAll()
  }

  func templateDidDisappear(_ aTemplate: CPTemplate, animated: Bool) {
    if aTemplate is CPVoiceControlTemplate {
      CarPlayVoiceController.shared.cancelVoiceControl()
    }
    cancelPendingImageLoads()
  }

  func templateApplicationScene(
    _ templateApplicationScene: CPTemplateApplicationScene,
    didConnect interfaceController: CPInterfaceController
  ) {
    NativeLogger.log("[CarPlayScene] didConnect interfaceController")
    CarPlaySceneDelegate.shared = self
    self.interfaceController = interfaceController
    interfaceController.delegate = self

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleMemoryWarning),
      name: UIApplication.didReceiveMemoryWarningNotification,
      object: nil
    )

    // Configure CPNowPlayingTemplate observer for custom shuffle & repeat controls
    CPNowPlayingTemplate.shared.add(self)

    if let pendingPlayerState = CarPlayChannelHandler.shared.getPendingPlayerState() {
      self.isShuffleEnabled = pendingPlayerState.shuffleEnabled
      self.repeatMode = pendingPlayerState.repeatMode
    } else {
      let commandCenter = MPRemoteCommandCenter.shared()
      self.isShuffleEnabled = commandCenter.changeShuffleModeCommand.currentShuffleType != .off
      switch commandCenter.changeRepeatModeCommand.currentRepeatType {
      case .one:
        self.repeatMode = "one"
      case .all:
        self.repeatMode = "all"
      default:
        self.repeatMode = "off"
      }
    }
    if let pendingQueueData = CarPlayChannelHandler.shared.getPendingQueue() {
      self.currentQueue = pendingQueueData.queue
      self.currentQueueIndex = pendingQueueData.currentIndex
    }
    setupNowPlayingButtons()

    if let pendingData = CarPlayChannelHandler.shared.getPendingData() {
      self.rawData = pendingData
    }
    setupRootTemplate()
    CarPlayChannelHandler.shared.notifyCarPlayConnected()
  }

  func templateApplicationScene(
    _ templateApplicationScene: CPTemplateApplicationScene,
    didDisconnectInterfaceController interfaceController: CPInterfaceController
  ) {
    NativeLogger.log("[CarPlayScene] didDisconnect interfaceController")
    NotificationCenter.default.removeObserver(
      self,
      name: UIApplication.didReceiveMemoryWarningNotification,
      object: nil
    )
    cancelPendingImageLoads()
    imageCache.removeAllObjects()

    // Release template interface without clearing MPNowPlayingInfoCenter or MPRemoteCommandCenter.
    CPNowPlayingTemplate.shared.remove(self)
    CarPlayChannelHandler.shared.notifyCarPlayDisconnected()
    self.interfaceController = nil
    self.tabBarTemplate = nil
    self.libraryTemplate = nil
    self.playlistsTemplate = nil
    self.rssFeedsTemplate = nil
    self.isPushingTemplate = false
    self.isPoppingTemplate = false
    self.queueUpdateWorkItem?.cancel()
    self.queueUpdateWorkItem = nil
    self.nowPlayingButtonsConfigured = false
    self.nowPlayingButtons = []
    self.shuffleNowPlayingButton = nil
    self.repeatNowPlayingButton = nil
    self.currentQueue = []
    self.currentQueueIndex = 0
    if CarPlaySceneDelegate.shared === self {
      CarPlaySceneDelegate.shared = nil
    }
  }

  func updateLibraryData(_ data: [String: Any]) {
    cancelPendingImageLoads()
    self.rawData = data
    if let strings = data["strings"] as? [String: String] {
      self.localizedStrings = strings
      CarPlayVoiceController.shared.updateLocalizedStrings(strings)
    }
    CarPlayVoiceController.shared.invalidateImageCache()
    CPNowPlayingTemplate.shared.upNextTitle = localizedString("queue", fallback: "Queue")
    guard let interfaceController = interfaceController else { return }

    if tabBarTemplate == nil {
      setupRootTemplate()
      return
    }

    // Root template is already active. Update tab templates in-place without replacing
    // the root tabBarTemplate templates array, which resets the CarPlay navigation stack
    // and abruptly returns the user from Now Playing, Queue, or drilldown views back to the root tab.
    let libTitle = localizedString("library", fallback: "Library")
    libraryTemplate?.tabTitle = libTitle
    libraryTemplate?.updateSections([buildArtistsSection()])

    let playlistsTitle = localizedString("playlists", fallback: "Playlists")
    playlistsTemplate?.tabTitle = playlistsTitle
    playlistsTemplate?.updateSections([buildPlaylistsSection()])

    let rssTitle = localizedString("rssFeeds", fallback: "RSS Feeds")
    rssFeedsTemplate?.tabTitle = rssTitle
    rssFeedsTemplate?.updateSections([buildRssFeedsSection()])

    // If the user is currently viewing a top-level list and not navigating, update its sections in-place
    guard !isPushingTemplate && !isPoppingTemplate else { return }
    if let topList = interfaceController.topTemplate as? CPListTemplate {
      let identifier = (topList.userInfo as? String) ?? topList.title
      if identifier == "artists" || identifier == "library" || topList.title == localizedString("artists", fallback: "Artists") || topList.title == localizedString("library", fallback: "Library") || topList.title == "Artists" || topList.title == "Library" {
        if topList !== libraryTemplate {
          topList.updateSections([buildArtistsSection()])
        }
      } else if identifier == "albums" || topList.title == localizedString("albums", fallback: "Albums") || topList.title == "Albums" {
        topList.updateSections([buildAlbumsSection()])
      } else if identifier == "allTracks" || topList.title == localizedString("allTracks", fallback: "All Tracks") || topList.title == "All Tracks" {
        topList.updateSections([buildAllTracksSection()])
      } else if identifier == "queue" || topList.title == localizedString("queue", fallback: "Queue") || topList.title == "Queue" {
        topList.updateSections(buildQueueSections())
      }
    }
  }

  func updatePlayerState(shuffleEnabled: Bool, repeatMode: String) {
    if self.isShuffleEnabled == shuffleEnabled && self.repeatMode == repeatMode {
      return
    }
    self.isShuffleEnabled = shuffleEnabled
    self.repeatMode = repeatMode
    syncNowPlayingButtonsSelection()
    updateRemoteCommandCenterState()
  }

  func updateQueue(queue: [[String: Any]], currentIndex: Int) {
    self.currentQueue = queue
    self.currentQueueIndex = currentIndex

    guard let interfaceController = interfaceController else { return }
    guard !isPushingTemplate && !isPoppingTemplate else { return }

    if let topList = interfaceController.topTemplate as? CPListTemplate {
      let identifier = (topList.userInfo as? String) ?? topList.title
      if identifier == "queue" || topList.title == localizedString("queue", fallback: "Queue") || topList.title == "Queue" {
        queueUpdateWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self, weak topList] in
          guard let self = self, let topList = topList else { return }
          guard !self.isPushingTemplate && !self.isPoppingTemplate else { return }
          guard self.interfaceController?.topTemplate === topList else { return }
          topList.updateSections(self.buildQueueSections())
        }
        self.queueUpdateWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05, execute: workItem)
      }
    }
  }

  private func setupNowPlayingButtons() {
    updateRemoteCommandCenterState()

    guard !nowPlayingButtonsConfigured else {
      syncNowPlayingButtonsSelection()
      return
    }
    nowPlayingButtonsConfigured = true

    CPNowPlayingTemplate.shared.isAlbumArtistButtonEnabled = true
    CPNowPlayingTemplate.shared.isUpNextButtonEnabled = true
    CPNowPlayingTemplate.shared.upNextTitle = localizedString("queue", fallback: "Queue")

    let shuffleButton = CPNowPlayingShuffleButton { [weak self] _ in
      guard let self = self else { return }
      self.isShuffleEnabled.toggle()
      self.syncNowPlayingButtonsSelection()
      CarPlayChannelHandler.shared.updateRemoteCommandCenter(shuffleEnabled: self.isShuffleEnabled)
      CarPlayChannelHandler.shared.setPendingPlayerState(shuffleEnabled: self.isShuffleEnabled, repeatMode: self.repeatMode)
      CarPlayChannelHandler.shared.toggleShuffle()
    }
    let repeatButton = CPNowPlayingRepeatButton { [weak self] _ in
      guard let self = self else { return }
      switch self.repeatMode {
      case "off":
        self.repeatMode = "all"
      case "all":
        self.repeatMode = "one"
      default:
        self.repeatMode = "off"
      }
      self.syncNowPlayingButtonsSelection()
      CarPlayChannelHandler.shared.updateRemoteCommandCenter(repeatMode: self.repeatMode)
      CarPlayChannelHandler.shared.setPendingPlayerState(shuffleEnabled: self.isShuffleEnabled, repeatMode: self.repeatMode)
      CarPlayChannelHandler.shared.toggleRepeat()
    }
    let albumImage = UIImage(systemName: "square.stack") ?? UIImage()
    let albumButton = CPNowPlayingImageButton(image: albumImage) { [weak self] _ in
      NativeLogger.log("[CarPlay] Now Playing Album button tapped")
      self?.presentAlbumArtistActionSheet()
    }
    let artistImage = UIImage(systemName: "music.mic") ?? UIImage()
    let artistButton = CPNowPlayingImageButton(image: artistImage) { [weak self] _ in
      NativeLogger.log("[CarPlay] Now Playing Artist button tapped")
      self?.navigateToCurrentArtist()
    }

    self.shuffleNowPlayingButton = shuffleButton
    self.repeatNowPlayingButton = repeatButton
    self.nowPlayingButtons = [albumButton, artistButton, shuffleButton, repeatButton]
    syncNowPlayingButtonsSelection(forceUpdate: true)
  }

  /// Synchronizes the internal `_selected` state of `CPNowPlayingShuffleButton` and
  /// `CPNowPlayingRepeatButton` with the active playback state.
  ///
  /// Why: On every Now Playing reload (`CPUINowPlayingViewController._reloadDataForcingLayout`),
  /// `CPSAudioPlaybackManager` copies `cpButton.isSelected` onto the underlying CarPlay UI
  /// buttons before `updatePlayControls` evaluates `MPRemoteCommandCenter` state. Because
  /// `-[CPNowPlayingButton setSelected:]` ignores non-image buttons (`isSelected` defaults to `false`),
  /// every reload momentarily resets both buttons to unselected until CarPlayUI's 150ms `uiTimer`
  /// restores them. Setting `_selected` via KVC (which `CPNowPlayingButton`'s `NSSecureCoding`
  /// serializer preserves across XPC to `CarPlayTemplateUIHost`) keeps `cpButton.isSelected`
  /// accurate during reloads so neither button flashes off when the other is toggled.
  private func syncNowPlayingButtonsSelection(forceUpdate: Bool = false) {
    guard let shuffleButton = shuffleNowPlayingButton,
          let repeatButton = repeatNowPlayingButton,
          !nowPlayingButtons.isEmpty else { return }

    let shouldSelectShuffle = isShuffleEnabled
    let shouldSelectRepeat = repeatMode != "off"

    let shuffleChanged = shuffleButton.isSelected != shouldSelectShuffle
    let repeatChanged = repeatButton.isSelected != shouldSelectRepeat

    if shuffleChanged {
      shuffleButton.setValue(shouldSelectShuffle, forKey: "_selected")
    }
    if repeatChanged {
      repeatButton.setValue(shouldSelectRepeat, forKey: "_selected")
    }

    if forceUpdate || shuffleChanged || repeatChanged {
      CPNowPlayingTemplate.shared.updateNowPlayingButtons(nowPlayingButtons)
    }
  }

  private func updateRemoteCommandCenterState() {
    CarPlayChannelHandler.shared.updateRemoteCommandCenter(
      shuffleEnabled: isShuffleEnabled,
      repeatMode: repeatMode
    )
  }

  private func markShuffleEnabled(_ enabled: Bool) {
    self.isShuffleEnabled = enabled
    syncNowPlayingButtonsSelection()
    CarPlayChannelHandler.shared.updateRemoteCommandCenter(shuffleEnabled: enabled)
    CarPlayChannelHandler.shared.setPendingPlayerState(
      shuffleEnabled: enabled,
      repeatMode: self.repeatMode
    )
  }

  func nowPlayingTemplateUpNextButtonTapped(_ nowPlayingTemplate: CPNowPlayingTemplate) {
    NativeLogger.log("[CarPlay] Now Playing Up Next (Queue) button tapped")
    pushQueueTemplate()
  }

  func nowPlayingTemplateAlbumArtistButtonTapped(_ nowPlayingTemplate: CPNowPlayingTemplate) {
    NativeLogger.log("[CarPlay] Now Playing Album/Artist button tapped")
    presentAlbumArtistActionSheet()
  }

  private func presentAlbumArtistActionSheet() {
    NativeLogger.log("[CarPlay] Presenting Album/Artist action sheet")
    guard let track = getCurrentTrack() else { return }

    let albumTitle = (track["album"] as? String) ?? ""
    let artistName = albumArtistName(for: track)

    if albumTitle.isEmpty && !artistName.isEmpty {
      navigateToCurrentArtist()
      return
    }
    if !albumTitle.isEmpty && artistName.isEmpty {
      navigateToCurrentAlbum()
      return
    }

    let albumActionTitle = albumTitle.isEmpty
      ? localizedString("goToAlbum", fallback: "Go to Album")
      : "\(localizedString("goToAlbum", fallback: "Go to Album")): \(albumTitle)"
    let artistActionTitle = artistName.isEmpty
      ? localizedString("goToArtist", fallback: "Go to Artist")
      : "\(localizedString("goToArtist", fallback: "Go to Artist")): \(artistName)"

    let albumAction = CPAlertAction(title: albumActionTitle, style: .default) { [weak self] _ in
      self?.interfaceController?.dismissTemplate(animated: true) { [weak self] _, _ in
        self?.navigateToCurrentAlbum()
      }
    }
    let artistAction = CPAlertAction(title: artistActionTitle, style: .default) { [weak self] _ in
      self?.interfaceController?.dismissTemplate(animated: true) { [weak self] _, _ in
        self?.navigateToCurrentArtist()
      }
    }
    let cancelAction = CPAlertAction(title: localizedString("cancel", fallback: "Cancel"), style: .cancel) { [weak self] _ in
      self?.interfaceController?.dismissTemplate(animated: true, completion: nil)
    }

    let actionSheet = CPActionSheetTemplate(
      title: localizedString("nowPlaying", fallback: "Now Playing"),
      message: nil,
      actions: [albumAction, artistAction, cancelAction]
    )

    interfaceController?.presentTemplate(actionSheet, animated: true, completion: nil)
  }

  private func getCurrentTrack() -> [String: Any]? {
    guard currentQueueIndex >= 0 && currentQueueIndex < currentQueue.count else {
      return nil
    }
    return currentQueue[currentQueueIndex]
  }

  /// Album artist for [track], falling back to the track artist.
  ///
  /// The Artists tab is grouped by album artist, so navigation lookups must
  /// use the same key or featured-artist tracks would fail to resolve.
  private func albumArtistName(for track: [String: Any]) -> String {
    let albumArtist = (track["albumArtist"] as? String) ?? ""
    if !albumArtist.isEmpty { return albumArtist }
    return (track["artist"] as? String) ?? ""
  }

  private func navigateToCurrentAlbum(completion: (() -> Void)? = nil) {
    guard let track = getCurrentTrack() else {
      completion?()
      return
    }
    let albumTitle = (track["album"] as? String) ?? ""
    let albumId = (track["albumId"] as? String) ?? ""
    let artistName = albumArtistName(for: track)

    let rawAlbums = parseListOfDicts(rawData?["albums"])

    var matchedAlbum: [String: Any]? = nil
    if !albumId.isEmpty {
      matchedAlbum = rawAlbums.first { ($0["id"] as? String) == albumId }
    }
    if matchedAlbum == nil && !albumTitle.isEmpty {
      matchedAlbum = rawAlbums.first {
        let t = ($0["title"] as? String) ?? ""
        let a = ($0["artist"] as? String) ?? ""
        return t.caseInsensitiveCompare(albumTitle) == .orderedSame &&
               (!artistName.isEmpty ? a.caseInsensitiveCompare(artistName) == .orderedSame : true)
      }
      if matchedAlbum == nil {
        matchedAlbum = rawAlbums.first {
          (($0["title"] as? String) ?? "").caseInsensitiveCompare(albumTitle) == .orderedSame
        }
      }
    }

    if let album = matchedAlbum {
      let title = (album["title"] as? String) ?? (albumTitle.isEmpty ? localizedString("unknownAlbum", fallback: "Unknown Album") : albumTitle)
      let artist = (album["artist"] as? String) ?? (artistName.isEmpty ? localizedString("unknownArtist", fallback: "Unknown Artist") : artistName)
      let aid = (album["id"] as? String) ?? albumId
      let tracks = parseListOfDicts(album["tracks"])
      let genre = album["genre"] as? String
      let year = album["year"] as? String
      pushAlbumDetail(albumTitle: title, artistName: artist, albumId: aid, tracks: tracks, genre: genre, year: year, completion: completion)
    } else {
      let title = albumTitle.isEmpty ? localizedString("unknownAlbum", fallback: "Unknown Album") : albumTitle
      let artist = artistName.isEmpty ? localizedString("unknownArtist", fallback: "Unknown Artist") : artistName
      let genre = track["genre"] as? String
      let year = track["year"] as? String
      pushAlbumDetail(albumTitle: title, artistName: artist, albumId: albumId, tracks: [track], genre: genre, year: year, completion: completion)
    }
  }

  private func navigateToCurrentArtist(completion: (() -> Void)? = nil) {
    guard let track = getCurrentTrack() else {
      completion?()
      return
    }
    let artistName = albumArtistName(for: track)
    let rawArtists = parseListOfDicts(rawData?["artists"])

    var matchedArtist: [String: Any]? = nil
    if !artistName.isEmpty {
      matchedArtist = rawArtists.first {
        (($0["name"] as? String) ?? "").caseInsensitiveCompare(artistName) == .orderedSame
      }
    }

    if let artist = matchedArtist {
      let name = (artist["name"] as? String) ?? (artistName.isEmpty ? localizedString("unknownArtist", fallback: "Unknown Artist") : artistName)
      let albums = parseListOfDicts(artist["albums"])
      let artworkPath = artist["artworkPath"] as? String
      pushArtistDetail(artistName: name, albums: albums, artworkPath: artworkPath, completion: completion)
    } else {
      let rawAlbums = parseListOfDicts(rawData?["albums"])
      let matchingAlbums = rawAlbums.filter {
        (($0["artist"] as? String) ?? "").caseInsensitiveCompare(artistName) == .orderedSame
      }
      let name = artistName.isEmpty ? localizedString("unknownArtist", fallback: "Unknown Artist") : artistName
      pushArtistDetail(artistName: name, albums: matchingAlbums, completion: completion)
    }
  }

  // MARK: - Dictionary & Image Helpers

  private func parseDict(_ raw: Any?) -> [String: Any] {
    if let dict = raw as? [String: Any] { return dict }
    if let nsDict = raw as? NSDictionary {
      var result = [String: Any]()
      for (key, value) in nsDict {
        if let keyStr = key as? String {
          result[keyStr] = value
        }
      }
      return result
    }
    return [:]
  }

  private func parseListOfDicts(_ raw: Any?) -> [[String: Any]] {
    guard let array = raw as? [Any] else { return [] }
    return array.map { parseDict($0) }
  }

  private var primaryColor: UIColor {
    if let hex = rawData?["primaryHex"] as? String, let color = UIColor(hexString: hex) {
      return color
    }
    return UIColor(red: 1.0, green: 0.43, blue: 0.22, alpha: 1.0)
  }

  var themeColor: UIColor {
    return primaryColor
  }

  private func tintedSymbol(named name: String, color: UIColor? = nil) -> UIImage? {
    let tint = color ?? primaryColor
    let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .semibold)
    if let img = UIImage(systemName: name, withConfiguration: config) {
      return img.withTintColor(tint, renderingMode: .alwaysOriginal)
    }
    return UIImage(systemName: name)?.withTintColor(tint, renderingMode: .alwaysOriginal)
  }

  private func actionSymbol(named name: String, pointSize: CGFloat = 22, weight: UIImage.SymbolWeight = .semibold) -> UIImage? {
    let config = UIImage.SymbolConfiguration(pointSize: pointSize, weight: weight)
    guard let symbol = UIImage(systemName: name, withConfiguration: config) ?? UIImage(systemName: name) else {
      return nil
    }

    // CarPlay sends vector SF Symbols over XPC as symbol names, which the remote
    // CarPlay interface host tints with its default black list-item tint color.
    // By rasterizing the symbol into a high-res RGBA bitmap (like album artwork),
    // the actual white pixel data is transmitted and displayed without host tint override.
    func renderBitmap(color: UIColor) -> UIImage {
      let format = UIGraphicsImageRendererFormat()
      format.scale = 3.0
      let renderer = UIGraphicsImageRenderer(size: symbol.size, format: format)
      return renderer.image { _ in
        color.set()
        let tinted = symbol.withTintColor(color, renderingMode: .alwaysOriginal)
        tinted.draw(in: CGRect(origin: .zero, size: symbol.size))
      }.withRenderingMode(.alwaysOriginal)
    }

    let lightImage = renderBitmap(color: .black)
    let darkImage = renderBitmap(color: .white)

    let asset = UIImageAsset()
    asset.register(darkImage, with: UITraitCollection(userInterfaceStyle: .dark))
    asset.register(darkImage, with: UITraitCollection(userInterfaceStyle: .unspecified))
    asset.register(lightImage, with: UITraitCollection(userInterfaceStyle: .light))

    return asset.image(with: UITraitCollection(userInterfaceStyle: .dark))
  }

  private var optimalThumbnailPixelSize: CGFloat {
    let maxSize = CPListItem.maximumImageSize
    let maxDimension = max(maxSize.width, maxSize.height)
    if maxDimension > 0 {
      return min(max(maxDimension * 2.0, 60.0), 120.0)
    }
    return 96.0
  }

  private func downsampleImage(from pathOrUrl: String, maxPixelSize: CGFloat) -> UIImage? {
    let fileURL: URL
    if FileManager.default.fileExists(atPath: pathOrUrl) {
      fileURL = URL(fileURLWithPath: pathOrUrl)
    } else if let url = URL(string: pathOrUrl), url.isFileURL, FileManager.default.fileExists(atPath: url.path) {
      fileURL = url
    } else if let url = URL(string: pathOrUrl), url.scheme == "http" || url.scheme == "https" {
      guard let data = loadDataWithTimeout(from: url, timeout: 4.0) else { return nil }
      return downsampleImageData(data, maxPixelSize: maxPixelSize)
    } else {
      return nil
    }

    let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
    guard let source = CGImageSourceCreateWithURL(fileURL as CFURL, sourceOptions) else {
      return nil
    }

    let downsampleOptions = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceShouldCacheImmediately: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: maxPixelSize
    ] as CFDictionary

    guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, downsampleOptions) else {
      return nil
    }

    return UIImage(cgImage: cgImage)
  }

  private func downsampleImageData(_ data: Data, maxPixelSize: CGFloat) -> UIImage? {
    let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
    guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions) else {
      return nil
    }

    let downsampleOptions = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceShouldCacheImmediately: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: maxPixelSize
    ] as CFDictionary

    guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, downsampleOptions) else {
      return nil
    }

    return UIImage(cgImage: cgImage)
  }

  private func loadDataWithTimeout(from url: URL, timeout: TimeInterval) -> Data? {
    var result: Data?
    let semaphore = DispatchSemaphore(value: 0)
    var request = URLRequest(url: url)
    request.timeoutInterval = timeout
    request.cachePolicy = .returnCacheDataElseLoad

    let task = URLSession.shared.dataTask(with: request) { data, _, _ in
      result = data
      semaphore.signal()
    }
    task.resume()
    _ = semaphore.wait(timeout: .now() + timeout)
    return result
  }

  private func loadImage(from pathOrUrl: String?, fallbackSymbol: String, completion: @escaping (UIImage) -> Void) {
    let fallback = UIImage(systemName: fallbackSymbol) ?? UIImage()
    guard let pathOrUrl = pathOrUrl, !pathOrUrl.isEmpty else {
      completion(fallback)
      return
    }

    if let cached = imageCache.object(forKey: pathOrUrl as NSString) {
      completion(cached)
      return
    }

    // Deliver fallback synchronously so item can render without blocking
    completion(fallback)

    if inFlightLoads[pathOrUrl] != nil {
      inFlightLoads[pathOrUrl]?.append(completion)
      return
    }
    inFlightLoads[pathOrUrl] = [completion]

    let maxPixelSize = optimalThumbnailPixelSize
    let operation = BlockOperation()
    operation.addExecutionBlock { [weak self, weak operation] in
      guard let self = self, let op = operation, !op.isCancelled else { return }

      var thumbnail: UIImage?
      autoreleasepool {
        thumbnail = self.downsampleImage(from: pathOrUrl, maxPixelSize: maxPixelSize)
      }

      guard !op.isCancelled else { return }

      DispatchQueue.main.async { [weak self] in
        guard let self = self else { return }
        let callbacks = self.inFlightLoads.removeValue(forKey: pathOrUrl) ?? []

        if let thumbnail = thumbnail {
          let cost = (thumbnail.cgImage?.bytesPerRow ?? 0) * (thumbnail.cgImage?.height ?? 0)
          self.imageCache.setObject(thumbnail, forKey: pathOrUrl as NSString, cost: max(cost, 1))
          for callback in callbacks {
            callback(thumbnail)
          }
        }
      }
    }
    imageLoadQueue.addOperation(operation)
  }


  // MARK: - Root Template Builder & Navigation Helper

  private func setupRootTemplate() {
    guard let interfaceController = interfaceController else { return }

    let library = buildLibraryRootTemplate()
    let playlists = buildPlaylistsRootTemplate()
    let rssFeeds = buildRssFeedsRootTemplate()

    self.libraryTemplate = library
    self.playlistsTemplate = playlists
    self.rssFeedsTemplate = rssFeeds
    self.currentLayoutMode = rawData?["layoutMode"] as? String

    let tabBar = CPTabBarTemplate(templates: [library, playlists, rssFeeds])
    self.tabBarTemplate = tabBar
    interfaceController.setRootTemplate(tabBar, animated: false, completion: nil)
  }

  private func safePushTemplate(_ template: CPTemplate, animated: Bool = true, completion: (() -> Void)? = nil) {
    guard let interfaceController = interfaceController else {
      completion?()
      return
    }
    guard !isPushingTemplate && !isPoppingTemplate else {
      NativeLogger.log("[CarPlay] safePushTemplate skipped: transition in progress (isPushing=\(isPushingTemplate), isPopping=\(isPoppingTemplate))")
      completion?()
      return
    }
    guard interfaceController.templates.count < 5 else {
      NativeLogger.log("[CarPlay] safePushTemplate skipped: maximum stack depth (5) reached")
      completion?()
      return
    }
    isPushingTemplate = true
    NativeLogger.log("[CarPlay] safePushTemplate pushing \(type(of: template)), current stackCount: \(interfaceController.templates.count)")
    interfaceController.pushTemplate(template, animated: animated) { [weak self] _, _ in
      self?.isPushingTemplate = false
      completion?()
    }
  }

  private func safePopTemplate(animated: Bool = true, completion: (() -> Void)? = nil) {
    guard let interfaceController = interfaceController else {
      completion?()
      return
    }
    guard !isPoppingTemplate && !isPushingTemplate else {
      NativeLogger.log("[CarPlay] safePopTemplate skipped: transition in progress (isPushing=\(isPushingTemplate), isPopping=\(isPoppingTemplate))")
      completion?()
      return
    }
    guard interfaceController.templates.count > 1 else {
      NativeLogger.log("[CarPlay] safePopTemplate skipped: cannot pop root template (stackCount=\(interfaceController.templates.count))")
      completion?()
      return
    }
    isPoppingTemplate = true
    cancelPendingImageLoads()
    NativeLogger.log("[CarPlay] safePopTemplate popping top template, current stackCount: \(interfaceController.templates.count)")
    interfaceController.popTemplate(animated: animated) { [weak self] _, _ in
      self?.isPoppingTemplate = false
      completion?()
    }
  }

  /// Pushes the shared Now Playing template onto the CarPlay navigation stack.
  ///
  /// **Inputs**:
  /// - `animated`: Boolean indicating whether to animate the push transition.
  /// - `completion`: Optional closure executed when template push completes.
  ///
  /// **Outputs**: None.
  ///
  /// **Side Effects**:
  /// - Modifies the CarPlay template navigation stack if Now Playing is not already top.
  func pushNowPlayingTemplate(animated: Bool = true, completion: (() -> Void)? = nil) {
    guard let interfaceController = interfaceController else {
      completion?()
      return
    }
    if interfaceController.topTemplate is CPNowPlayingTemplate {
      completion?()
      return
    }
    NativeLogger.log("[CarPlay] pushNowPlayingTemplate requested")
    safePushTemplate(CPNowPlayingTemplate.shared, animated: animated, completion: completion)
  }

  // MARK: - Library Tab Builder

  private func buildLibraryRootTemplate() -> CPListTemplate {
    let section = buildArtistsSection()
    let libTitle = localizedString("library", fallback: "Library")
    let template = CPListTemplate(title: libTitle, sections: [section])
    template.trailingNavigationBarButtons = [createVoiceBarButton()]
    template.tabTitle = libTitle
    template.tabImage = UIImage(systemName: "music.note.house")
    template.userInfo = "library"
    return template
  }

  // MARK: - Artists Navigation (Artist -> Albums -> Tracks)

  private func buildArtistsSection() -> CPListSection {
    let rawArtists = parseListOfDicts(rawData?["artists"])

    if rawArtists.isEmpty {
      let emptyItem = CPListItem(text: localizedString("noArtistsFound", fallback: "No Artists Found"), detailText: "")
      return CPListSection(items: [emptyItem])
    }

    let sortedArtists = rawArtists.sorted {
      (($0["name"] as? String) ?? "").localizedCaseInsensitiveCompare(($1["name"] as? String) ?? "") == .orderedAscending
    }

    let maxItems = min(sortedArtists.count, CPListTemplate.maximumItemCount)
    var items: [CPListItem] = []
    for artist in sortedArtists.prefix(maxItems) {
      let name = (artist["name"] as? String) ?? "Unknown Artist"
      let albums = parseListOfDicts(artist["albums"])
      let albumCount = albums.count
      let artworkPath = artist["artworkPath"] as? String

      let albumUnit = albumCount == 1 ? localizedString("albumSingular", fallback: "album") : localizedString("albumPlural", fallback: "albums")
      let item = CPListItem(text: name, detailText: "\(albumCount) \(albumUnit)")
      item.accessoryType = .disclosureIndicator
      loadImage(from: artworkPath, fallbackSymbol: "music.mic") { [weak item] img in
        item?.setImage(img)
      }
      item.handler = { [weak self] _, itemCompletion in
        self?.pushArtistDetail(artistName: name, albums: albums, artworkPath: artworkPath, completion: itemCompletion)
      }
      items.append(item)
    }

    return CPListSection(items: items)
  }

  private func pushArtistsList(completion: (() -> Void)? = nil) {
    let section = buildArtistsSection()
    let template = CPListTemplate(title: localizedString("artists", fallback: "Artists"), sections: [section])
    template.trailingNavigationBarButtons = [createVoiceBarButton()]
    template.userInfo = "artists"
    safePushTemplate(template, animated: true, completion: completion)
  }

  private func pushArtistDetail(
    artistName: String,
    albums: [[String: Any]],
    artworkPath: String? = nil,
    completion: (() -> Void)? = nil
  ) {
    let resolvedArtworkPath: String? = {
      if let path = artworkPath, !path.isEmpty {
        return path
      }
      let rawArtists = parseListOfDicts(rawData?["artists"])
      if let matched = rawArtists.first(where: { (($0["name"] as? String) ?? "").caseInsensitiveCompare(artistName) == .orderedSame }),
         let path = matched["artworkPath"] as? String, !path.isEmpty {
        return path
      }
      return albums.first?["artworkPath"] as? String
    }()

    let albumCount = albums.count
    let albumUnit = albumCount == 1 ? localizedString("albumSingular", fallback: "album") : localizedString("albumPlural", fallback: "albums")
    var totalTracks = 0
    for a in albums {
      totalTracks += parseListOfDicts(a["tracks"]).count
    }
    var subtitleParts: [String] = ["\(albumCount) \(albumUnit)"]
    if totalTracks > 0 {
      let trackUnit = totalTracks == 1 ? localizedString("trackSingular", fallback: "track") : localizedString("trackPlural", fallback: "tracks")
      subtitleParts.append("\(totalTracks) \(trackUnit)")
    }
    let resolvedGenre: String = {
      for a in albums {
        if let g = (a["genre"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !g.isEmpty {
          return g
        }
      }
      return ""
    }()
    if !resolvedGenre.isEmpty {
      subtitleParts.append(resolvedGenre)
    }
    let formattedSubtitle = subtitleParts.joined(separator: " · ")

    if #available(iOS 26.4, *) {
      var items: [CPListItem] = []
      let maxAlbums = min(albums.count, CPListTemplate.maximumItemCount)
      for album in albums.prefix(maxAlbums) {
        let title = (album["title"] as? String) ?? "Unknown Album"
        let albumArtPath = album["artworkPath"] as? String
        let tracks = parseListOfDicts(album["tracks"])
        let albumId = (album["id"] as? String) ?? ""
        let albumArtist = (album["artist"] as? String) ?? artistName
        let albumYear = album["year"] as? String
        let albumGenre = album["genre"] as? String

        var detailParts: [String] = []
        if !albumArtist.isEmpty && albumArtist.caseInsensitiveCompare(artistName) != .orderedSame {
          detailParts.append(albumArtist)
        }
        if let y = albumYear?.trimmingCharacters(in: .whitespacesAndNewlines), !y.isEmpty {
          detailParts.append(y)
        }
        let detail = detailParts.isEmpty ? (albumArtist.isEmpty ? nil : albumArtist) : detailParts.joined(separator: " · ")

        let item = CPListItem(text: title, detailText: detail)
        item.accessoryType = .disclosureIndicator
        loadImage(from: albumArtPath, fallbackSymbol: "square.stack") { [weak item] img in
          item?.setImage(img)
        }
        item.handler = { [weak self] _, itemCompletion in
          self?.pushAlbumDetail(albumTitle: title, artistName: artistName, albumId: albumId, tracks: tracks, genre: albumGenre, year: albumYear, completion: itemCompletion)
        }
        items.append(item)
      }

      let fallbackImage = actionSymbol(named: "music.mic", pointSize: 40) ?? UIImage()
      let thumbnail = CPThumbnailImage(image: fallbackImage)

      let shuffleImage = UIImage(systemName: "shuffle", withConfiguration: UIImage.SymbolConfiguration(pointSize: 17, weight: .semibold)) ?? UIImage(systemName: "shuffle") ?? UIImage()
      let shuffleBtn = CPButton(image: shuffleImage) { [weak self] _ in
        self?.markShuffleEnabled(true)
        CarPlayChannelHandler.shared.playArtist(artistName: artistName, shuffle: true)
      }
      shuffleBtn.title = localizedString("shuffle", fallback: "Shuffle")

      let header = CPListTemplateDetailsHeader(
        thumbnail: thumbnail,
        title: artistName,
        subtitle: formattedSubtitle,
        actionButtons: [shuffleBtn]
      )
      header.wantsAdaptiveBackgroundStyle = true

      let template = CPListTemplate(title: "", sections: [CPListSection(items: items)])
      template.listHeader = header
      template.trailingNavigationBarButtons = [createVoiceBarButton()]
      template.userInfo = "artistDetail"

      loadImage(from: resolvedArtworkPath, fallbackSymbol: "music.mic") { [weak header, weak template] img in
        header?.thumbnail = CPThumbnailImage(image: img)
        template?.listHeader = header
      }

      safePushTemplate(template, animated: true, completion: completion)
    } else {
      var items: [CPListItem] = []

      let shuffleAllItem = CPListItem(text: localizedString("shuffle", fallback: "Shuffle"), detailText: nil)
      shuffleAllItem.setImage(actionSymbol(named: "shuffle"))
      shuffleAllItem.handler = { [weak self] _, itemCompletion in
        self?.markShuffleEnabled(true)
        CarPlayChannelHandler.shared.playArtist(artistName: artistName, shuffle: true)
        itemCompletion()
      }
      items.append(shuffleAllItem)

      let maxAlbums = min(albums.count, max(0, CPListTemplate.maximumItemCount - items.count))
      for album in albums.prefix(maxAlbums) {
        let title = (album["title"] as? String) ?? "Unknown Album"
        let albumArtPath = album["artworkPath"] as? String
        let tracks = parseListOfDicts(album["tracks"])
        let albumId = (album["id"] as? String) ?? ""
        let albumArtist = (album["artist"] as? String) ?? artistName
        let albumYear = album["year"] as? String
        let albumGenre = album["genre"] as? String

        var detailParts: [String] = []
        if !albumArtist.isEmpty && albumArtist.caseInsensitiveCompare(artistName) != .orderedSame {
          detailParts.append(albumArtist)
        }
        if let y = albumYear?.trimmingCharacters(in: .whitespacesAndNewlines), !y.isEmpty {
          detailParts.append(y)
        }
        let detail = detailParts.isEmpty ? (albumArtist.isEmpty ? nil : albumArtist) : detailParts.joined(separator: " · ")

        let item = CPListItem(text: title, detailText: detail)
        item.accessoryType = .disclosureIndicator
        loadImage(from: albumArtPath, fallbackSymbol: "square.stack") { [weak item] img in
          item?.setImage(img)
        }
        item.handler = { [weak self] _, itemCompletion in
          self?.pushAlbumDetail(albumTitle: title, artistName: artistName, albumId: albumId, tracks: tracks, genre: albumGenre, year: albumYear, completion: itemCompletion)
        }
        items.append(item)
      }

      let template = CPListTemplate(title: artistName, sections: [CPListSection(items: items)])
      template.trailingNavigationBarButtons = [createVoiceBarButton()]
      template.userInfo = "artistDetail"
      safePushTemplate(template, animated: true, completion: completion)
    }
  }

  // MARK: - Albums Navigation

  private func buildAlbumsSection() -> CPListSection {
    let rawAlbums = parseListOfDicts(rawData?["albums"])

    if rawAlbums.isEmpty {
      let emptyItem = CPListItem(text: localizedString("noAlbumsFound", fallback: "No Albums Found"), detailText: "")
      return CPListSection(items: [emptyItem])
    }

    let sortedAlbums = rawAlbums.sorted {
      (($0["title"] as? String) ?? "").localizedCaseInsensitiveCompare(($1["title"] as? String) ?? "") == .orderedAscending
    }

    let maxItems = min(sortedAlbums.count, CPListTemplate.maximumItemCount)
    var items: [CPListItem] = []
    for album in sortedAlbums.prefix(maxItems) {
      let title = (album["title"] as? String) ?? "Unknown Album"
      let artist = (album["artist"] as? String) ?? "Unknown Artist"
      let albumId = (album["id"] as? String) ?? ""
      let artworkPath = album["artworkPath"] as? String
      let tracks = parseListOfDicts(album["tracks"])

      let item = CPListItem(text: title, detailText: artist)
      item.accessoryType = .disclosureIndicator
      loadImage(from: artworkPath, fallbackSymbol: "square.stack") { [weak item] img in
        item?.setImage(img)
      }
      let albumGenre = album["genre"] as? String
      let albumYear = album["year"] as? String
      item.handler = { [weak self] _, itemCompletion in
        self?.pushAlbumDetail(albumTitle: title, artistName: artist, albumId: albumId, tracks: tracks, genre: albumGenre, year: albumYear, completion: itemCompletion)
      }
      items.append(item)
    }

    return CPListSection(items: items)
  }

  private func pushAlbumsList(completion: (() -> Void)? = nil) {
    let section = buildAlbumsSection()
    let template = CPListTemplate(title: localizedString("albums", fallback: "Albums"), sections: [section])
    template.trailingNavigationBarButtons = [createVoiceBarButton()]
    template.userInfo = "albums"
    safePushTemplate(template, animated: true, completion: completion)
  }

  private func pushAlbumDetail(
    albumTitle: String,
    artistName: String,
    albumId: String,
    tracks: [[String: Any]],
    genre: String? = nil,
    year: String? = nil,
    completion: (() -> Void)? = nil
  ) {
    let artworkPath = tracks.first?["artworkPath"] as? String

    let resolvedGenre: String = {
      if let g = genre?.trimmingCharacters(in: .whitespacesAndNewlines), !g.isEmpty {
        return g
      }
      for t in tracks {
        if let g = (t["genre"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !g.isEmpty {
          return g
        }
        if let gList = t["genres"] as? [String], let firstG = gList.first?.trimmingCharacters(in: .whitespacesAndNewlines), !firstG.isEmpty {
          return firstG
        }
      }
      return ""
    }()

    let resolvedYear: String = {
      if let y = year?.trimmingCharacters(in: .whitespacesAndNewlines), !y.isEmpty {
        return y
      }
      for t in tracks {
        if let y = (t["year"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !y.isEmpty {
          return y
        }
        if let yNum = t["year"] as? Int, yNum > 0 {
          return String(yNum)
        }
      }
      return ""
    }()

    var subtitleParts: [String] = []
    let trimmedArtist = artistName.trimmingCharacters(in: .whitespacesAndNewlines)
    if !trimmedArtist.isEmpty {
      subtitleParts.append(trimmedArtist)
    }
    if !resolvedGenre.isEmpty {
      subtitleParts.append(resolvedGenre)
    }
    if !resolvedYear.isEmpty {
      subtitleParts.append(resolvedYear)
    }
    let formattedSubtitle = subtitleParts.joined(separator: " · ")

    if #available(iOS 26.4, *) {
      var items: [CPListItem] = []
      let maxTracks = min(tracks.count, CPListTemplate.maximumItemCount)
      for (index, track) in tracks.prefix(maxTracks).enumerated() {
        let title = (track["title"] as? String) ?? "Unknown Track"
        let isExplicit = (track["isExplicit"] as? Bool) ?? false
        let displayTitle = isExplicit ? "🅴 \(title)" : title
        let trackArtist = (track["artist"] as? String) ?? artistName
        let detail = (!trackArtist.isEmpty && trackArtist.caseInsensitiveCompare(artistName) != .orderedSame) ? trackArtist : nil

        let item = CPListItem(text: displayTitle, detailText: detail)
        item.handler = { _, itemCompletion in
          CarPlayChannelHandler.shared.playTrackQueue(tracks: tracks, startIndex: index)
          itemCompletion()
        }
        items.append(item)
      }

      let fallbackImage = actionSymbol(named: "square.stack", pointSize: 40) ?? UIImage()
      let thumbnail = CPThumbnailImage(image: fallbackImage)

      let shuffleImage = UIImage(systemName: "shuffle", withConfiguration: UIImage.SymbolConfiguration(pointSize: 17, weight: .semibold)) ?? UIImage(systemName: "shuffle") ?? UIImage()
      let shuffleBtn = CPButton(image: shuffleImage) { [weak self] _ in
        self?.markShuffleEnabled(true)
        if !albumId.isEmpty {
          CarPlayChannelHandler.shared.playAlbum(albumId: albumId, shuffle: true)
        } else {
          var shuffled = tracks
          shuffled.shuffle()
          CarPlayChannelHandler.shared.playTrackQueue(tracks: shuffled, startIndex: 0)
        }
      }
      shuffleBtn.title = localizedString("shuffle", fallback: "Shuffle")

      let header = CPListTemplateDetailsHeader(
        thumbnail: thumbnail,
        title: albumTitle,
        subtitle: formattedSubtitle.isEmpty ? artistName : formattedSubtitle,
        actionButtons: [shuffleBtn]
      )
      header.wantsAdaptiveBackgroundStyle = true

      let template = CPListTemplate(title: "", sections: [CPListSection(items: items)])
      template.listHeader = header
      template.trailingNavigationBarButtons = [createVoiceBarButton()]
      template.userInfo = "albumDetail"

      loadImage(from: artworkPath, fallbackSymbol: "square.stack") { [weak header, weak template] img in
        header?.thumbnail = CPThumbnailImage(image: img)
        template?.listHeader = header
      }

      safePushTemplate(template, animated: true, completion: completion)
    } else {
      var items: [CPListItem] = []

      let shuffleAlbumItem = CPListItem(text: localizedString("shuffle", fallback: "Shuffle"), detailText: nil)
      shuffleAlbumItem.setImage(actionSymbol(named: "shuffle"))
      shuffleAlbumItem.handler = { [weak self] _, itemCompletion in
        self?.markShuffleEnabled(true)
        if !albumId.isEmpty {
          CarPlayChannelHandler.shared.playAlbum(albumId: albumId, shuffle: true)
        } else {
          var shuffled = tracks
          shuffled.shuffle()
          CarPlayChannelHandler.shared.playTrackQueue(tracks: shuffled, startIndex: 0)
        }
        itemCompletion()
      }
      items.append(shuffleAlbumItem)

      let maxTracks = min(tracks.count, max(0, CPListTemplate.maximumItemCount - items.count))
      for (index, track) in tracks.prefix(maxTracks).enumerated() {
        let title = (track["title"] as? String) ?? "Unknown Track"
        let isExplicit = (track["isExplicit"] as? Bool) ?? false
        let displayTitle = isExplicit ? "🅴 \(title)" : title
        let trackArtist = (track["artist"] as? String) ?? artistName
        let detail = (!trackArtist.isEmpty && trackArtist.caseInsensitiveCompare(artistName) != .orderedSame) ? trackArtist : nil

        let item = CPListItem(text: displayTitle, detailText: detail)
        item.handler = { _, itemCompletion in
          CarPlayChannelHandler.shared.playTrackQueue(tracks: tracks, startIndex: index)
          itemCompletion()
        }
        items.append(item)
      }

      let template = CPListTemplate(title: albumTitle, sections: [CPListSection(items: items)])
      template.trailingNavigationBarButtons = [createVoiceBarButton()]
      template.userInfo = "albumDetail"
      safePushTemplate(template, animated: true, completion: completion)
    }
  }

  // MARK: - All Tracks Navigation

  private func buildAllTracksSection() -> CPListSection {
    let rawTracks = parseListOfDicts(rawData?["tracks"])

    if rawTracks.isEmpty {
      let emptyItem = CPListItem(text: localizedString("noTracksFound", fallback: "No Tracks Found"), detailText: "")
      return CPListSection(items: [emptyItem])
    }

    let sortedTracks = rawTracks.sorted {
      (($0["title"] as? String) ?? "").localizedCaseInsensitiveCompare(($1["title"] as? String) ?? "") == .orderedAscending
    }

    let maxItems = min(sortedTracks.count, CPListTemplate.maximumItemCount)
    var items: [CPListItem] = []
    for (index, track) in sortedTracks.prefix(maxItems).enumerated() {
      let title = (track["title"] as? String) ?? "Unknown Title"
      let artist = (track["artist"] as? String) ?? ""
      let album = (track["album"] as? String) ?? ""
      let artworkPath = track["artworkPath"] as? String
      let detail = artist.isEmpty ? album : (album.isEmpty ? artist : "\(artist) · \(album)")
      let isExplicit = (track["isExplicit"] as? Bool) ?? false
      let displayTitle = isExplicit ? "🅴 \(title)" : title

      let item = CPListItem(text: displayTitle, detailText: detail)
      loadImage(from: artworkPath, fallbackSymbol: "music.note") { [weak item] img in
        item?.setImage(img)
      }
      item.handler = { _, itemCompletion in
        CarPlayChannelHandler.shared.playTrackQueue(tracks: sortedTracks, startIndex: index)
        itemCompletion()
      }
      items.append(item)
    }

    return CPListSection(items: items)
  }

  private func pushAllTracksList(completion: (() -> Void)? = nil) {
    let section = buildAllTracksSection()
    let template = CPListTemplate(title: localizedString("allTracks", fallback: "All Tracks"), sections: [section])
    template.trailingNavigationBarButtons = [createVoiceBarButton()]
    template.userInfo = "allTracks"
    safePushTemplate(template, animated: true, completion: completion)
  }

  // MARK: - Playlists Tab & Playlist Contents Drill-down

  private func buildPlaylistsSection() -> CPListSection {
    let rawPlaylists = parseListOfDicts(rawData?["playlists"])

    if rawPlaylists.isEmpty {
      let emptyItem = CPListItem(text: localizedString("noPlaylistsFound", fallback: "No Playlists Found"), detailText: "")
      return CPListSection(items: [emptyItem])
    }

    let maxItems = min(rawPlaylists.count, CPListTemplate.maximumItemCount)
    var items: [CPListItem] = []

    for playlist in rawPlaylists.prefix(maxItems) {
      let playlistId = (playlist["id"] as? String) ?? ""
      let name = (playlist["name"] as? String) ?? "Untitled Playlist"
      let artworkPath = playlist["artworkPath"] as? String
      let tracks = parseListOfDicts(playlist["tracks"])
      let count = tracks.count

      let trackUnit = count == 1 ? localizedString("trackSingular", fallback: "track") : localizedString("trackPlural", fallback: "tracks")
      let item = CPListItem(text: name, detailText: "\(count) \(trackUnit)")
      loadImage(from: artworkPath, fallbackSymbol: "music.note.list") { [weak item] img in
        item?.setImage(img)
      }

      item.handler = { [weak self] _, itemCompletion in
        self?.pushPlaylistDetail(playlistId: playlistId, playlistName: name, tracks: tracks, artworkPath: artworkPath, completion: itemCompletion)
      }
      items.append(item)
    }

    return CPListSection(items: items)
  }

  private func buildPlaylistsRootTemplate() -> CPListTemplate {
    let section = buildPlaylistsSection()
    let playlistsTitle = localizedString("playlists", fallback: "Playlists")
    let template = CPListTemplate(title: playlistsTitle, sections: [section])
    template.trailingNavigationBarButtons = [createVoiceBarButton()]
    template.tabTitle = playlistsTitle
    template.tabImage = UIImage(systemName: "music.note.list")
    template.userInfo = "playlists"
    return template
  }

  private func pushPlaylistDetail(
    playlistId: String,
    playlistName: String,
    tracks: [[String: Any]],
    artworkPath: String? = nil,
    completion: (() -> Void)? = nil
  ) {
    let resolvedArtworkPath = artworkPath ?? (tracks.first?["artworkPath"] as? String)
    let trackUnit = tracks.count == 1 ? localizedString("trackSingular", fallback: "track") : localizedString("trackPlural", fallback: "tracks")
    let formattedSubtitle = "\(tracks.count) \(trackUnit)"

    if #available(iOS 26.4, *) {
      var items: [CPListItem] = []
      let maxTracks = min(tracks.count, CPListTemplate.maximumItemCount)
      for (index, track) in tracks.prefix(maxTracks).enumerated() {
        let title = (track["title"] as? String) ?? "Unknown Track"
        let isExplicit = (track["isExplicit"] as? Bool) ?? false
        let displayTitle = isExplicit ? "🅴 \(title)" : title
        let trackArtist = (track["artist"] as? String) ?? ""
        let detail = trackArtist.isEmpty ? nil : trackArtist

        let item = CPListItem(text: displayTitle, detailText: detail)
        item.handler = { _, itemCompletion in
          CarPlayChannelHandler.shared.playTrackQueue(tracks: tracks, startIndex: index)
          itemCompletion()
        }
        items.append(item)
      }

      let fallbackImage = actionSymbol(named: "music.note.list", pointSize: 40) ?? UIImage()
      let thumbnail = CPThumbnailImage(image: fallbackImage)

      let shuffleImage = UIImage(systemName: "shuffle", withConfiguration: UIImage.SymbolConfiguration(pointSize: 17, weight: .semibold)) ?? UIImage(systemName: "shuffle") ?? UIImage()
      let shuffleBtn = CPButton(image: shuffleImage) { [weak self] _ in
        self?.markShuffleEnabled(true)
        if !playlistId.isEmpty {
          CarPlayChannelHandler.shared.playPlaylist(playlistId: playlistId, shuffle: true)
        } else {
          var shuffled = tracks
          shuffled.shuffle()
          CarPlayChannelHandler.shared.playTrackQueue(tracks: shuffled, startIndex: 0)
        }
      }
      shuffleBtn.title = localizedString("shuffle", fallback: "Shuffle")

      let header = CPListTemplateDetailsHeader(
        thumbnail: thumbnail,
        title: playlistName,
        subtitle: formattedSubtitle,
        actionButtons: [shuffleBtn]
      )
      header.wantsAdaptiveBackgroundStyle = true

      let template = CPListTemplate(title: "", sections: [CPListSection(items: items)])
      template.listHeader = header
      template.trailingNavigationBarButtons = [createVoiceBarButton()]
      template.userInfo = "playlistDetail"

      loadImage(from: resolvedArtworkPath, fallbackSymbol: "music.note.list") { [weak header, weak template] img in
        header?.thumbnail = CPThumbnailImage(image: img)
        template?.listHeader = header
      }

      safePushTemplate(template, animated: true, completion: completion)
    } else {
      var items: [CPListItem] = []

      let shufflePlaylistItem = CPListItem(text: localizedString("shuffle", fallback: "Shuffle"), detailText: nil)
      shufflePlaylistItem.setImage(actionSymbol(named: "shuffle"))
      shufflePlaylistItem.handler = { [weak self] _, itemCompletion in
        self?.markShuffleEnabled(true)
        if !playlistId.isEmpty {
          CarPlayChannelHandler.shared.playPlaylist(playlistId: playlistId, shuffle: true)
        } else {
          var shuffled = tracks
          shuffled.shuffle()
          CarPlayChannelHandler.shared.playTrackQueue(tracks: shuffled, startIndex: 0)
        }
        itemCompletion()
      }
      items.append(shufflePlaylistItem)

      let maxTracks = min(tracks.count, max(0, CPListTemplate.maximumItemCount - items.count))
      for (index, track) in tracks.prefix(maxTracks).enumerated() {
        let title = (track["title"] as? String) ?? "Unknown Track"
        let isExplicit = (track["isExplicit"] as? Bool) ?? false
        let displayTitle = isExplicit ? "🅴 \(title)" : title
        let trackArtist = (track["artist"] as? String) ?? ""
        let detail = trackArtist.isEmpty ? nil : trackArtist

        let item = CPListItem(text: displayTitle, detailText: detail)
        item.handler = { _, itemCompletion in
          CarPlayChannelHandler.shared.playTrackQueue(tracks: tracks, startIndex: index)
          itemCompletion()
        }
        items.append(item)
      }

      let template = CPListTemplate(title: playlistName, sections: [CPListSection(items: items)])
      template.trailingNavigationBarButtons = [createVoiceBarButton()]
      template.userInfo = "playlistDetail"
      safePushTemplate(template, animated: true, completion: completion)
    }
  }

  // MARK: - RSS Feeds Tab & Episode Navigation

  private func buildRssFeedsSection() -> CPListSection {
    let rawFeeds = parseListOfDicts(rawData?["rssFeeds"])

    if rawFeeds.isEmpty {
      let emptyItem = CPListItem(text: localizedString("noPodcastsSubscribed", fallback: "No Podcasts Subscribed"), detailText: localizedString("addFeedsInEmber", fallback: "Add feeds in Ember Audio"))
      return CPListSection(items: [emptyItem])
    }

    let maxItems = min(rawFeeds.count, CPListTemplate.maximumItemCount)
    var items: [CPListItem] = []

    for feed in rawFeeds.prefix(maxItems) {
      let feedTitle = (feed["title"] as? String) ?? "Untitled Podcast"
      let author = (feed["author"] as? String) ?? ""
      let imageUrl = feed["imageUrl"] as? String
      let episodes = parseListOfDicts(feed["episodes"])
      let count = episodes.count

      let epUnit = count == 1 ? localizedString("episodeSingular", fallback: "episode") : localizedString("episodePlural", fallback: "episodes")
      let shortEpUnit = localizedString("episodeShort", fallback: "eps")
      let item = CPListItem(text: feedTitle, detailText: author.isEmpty ? "\(count) \(epUnit)" : "\(author) · \(count) \(shortEpUnit)")
      loadImage(from: imageUrl, fallbackSymbol: "rss") { [weak item] img in
        item?.setImage(img)
      }

      item.handler = { [weak self] _, itemCompletion in
        self?.pushRssFeedDetail(feedTitle: feedTitle, episodes: episodes, completion: itemCompletion)
      }
      items.append(item)
    }

    return CPListSection(items: items)
  }

  private func buildRssFeedsRootTemplate() -> CPListTemplate {
    let section = buildRssFeedsSection()
    let rssTitle = localizedString("rssFeeds", fallback: "RSS Feeds")
    let template = CPListTemplate(title: rssTitle, sections: [section])
    template.trailingNavigationBarButtons = [createVoiceBarButton()]
    template.tabTitle = rssTitle
    template.tabImage = UIImage(systemName: "rss")
    template.userInfo = "rssFeeds"
    return template
  }

  private func pushRssFeedDetail(feedTitle: String, episodes: [[String: Any]], completion: (() -> Void)? = nil) {
    if episodes.isEmpty {
      let emptyItem = CPListItem(text: localizedString("noEpisodesAvailable", fallback: "No Episodes Available"), detailText: "")
      let template = CPListTemplate(title: feedTitle, sections: [CPListSection(items: [emptyItem])])
      template.trailingNavigationBarButtons = [createVoiceBarButton()]
      safePushTemplate(template, animated: true, completion: completion)
      return
    }

    let maxEpisodes = min(episodes.count, CPListTemplate.maximumItemCount)
    var items: [CPListItem] = []

    for episode in episodes.prefix(maxEpisodes) {
      let episodeId = (episode["id"] as? String) ?? ""
      let title = (episode["title"] as? String) ?? "Untitled Episode"
      let audioUrl = (episode["audioUrl"] as? String) ?? ""
      let durationMs = (episode["durationMs"] as? Int) ?? 0
      let imageUrl = episode["imageUrl"] as? String
      let pubDate = (episode["pubDate"] as? String) ?? ""

      let item = CPListItem(text: title, detailText: pubDate)
      loadImage(from: imageUrl, fallbackSymbol: "play.circle") { [weak item] img in
        item?.setImage(img)
      }
      item.handler = { _, itemCompletion in
        CarPlayChannelHandler.shared.playRssEpisode(
          episodeId: episodeId,
          audioUrl: audioUrl,
          title: title,
          durationMs: durationMs
        )
        itemCompletion()
      }
      items.append(item)
    }

    let template = CPListTemplate(title: feedTitle, sections: [CPListSection(items: items)])
    template.trailingNavigationBarButtons = [createVoiceBarButton()]
    safePushTemplate(template, animated: true, completion: completion)
  }

  // MARK: - Queue Navigation

  private func buildQueueSections() -> [CPListSection] {
    let queue = self.currentQueue
    let currentIndex = self.currentQueueIndex
    let queueCount = queue.count

    if queue.isEmpty {
      let emptyItem = CPListItem(text: localizedString("queueIsEmpty", fallback: "Queue is Empty"), detailText: localizedString("noTracksUpNext", fallback: "No tracks up next"))
      return [CPListSection(items: [emptyItem])]
    }

    var sections: [CPListSection] = []
    let maxItems = min(queueCount, CPListTemplate.maximumItemCount)

    func makeListItem(track: [String: Any], originalIndex: Int, isPlaying: Bool) -> CPListItem {
      let title = (track["title"] as? String) ?? "Unknown Track"
      let artist = (track["artist"] as? String) ?? ""
      let album = (track["album"] as? String) ?? ""
      let artworkPath = track["artworkPath"] as? String
      let isExplicit = (track["isExplicit"] as? Bool) ?? false
      let displayTitle = isExplicit ? "🅴 \(title)" : title
      let detail = artist.isEmpty ? album : (album.isEmpty ? artist : "\(artist) · \(album)")

      let item = CPListItem(text: displayTitle, detailText: detail.isEmpty ? nil : detail)
      item.isPlaying = isPlaying
      loadImage(from: artworkPath, fallbackSymbol: "music.note") { [weak item] img in
        item?.setImage(img)
      }
      item.handler = { [weak self] _, itemCompletion in
        NativeLogger.log("[CarPlay] Queue item tapped: originalIndex=\(originalIndex), title='\(title)'")
        CarPlayChannelHandler.shared.skipToQueueItem(index: originalIndex)
        guard let self = self, let interfaceController = self.interfaceController, interfaceController.templates.count > 1 else {
          itemCompletion()
          return
        }
        self.safePopTemplate(animated: true) {
          itemCompletion()
        }
      }
      return item
    }

    if currentIndex >= 0 && currentIndex < queueCount {
      // 1. Now Playing section
      let currentTrack = queue[currentIndex]
      let currentItem = makeListItem(track: currentTrack, originalIndex: currentIndex, isPlaying: true)
      sections.append(CPListSection(items: [currentItem], header: localizedString("nowPlaying", fallback: "Now Playing"), sectionIndexTitle: nil))

      // 2. Up Next section
      if currentIndex + 1 < queueCount {
        var upNextItems: [CPListItem] = []
        let remainingCap = max(0, maxItems - 1)
        let upNextRange = (currentIndex + 1)..<min(queueCount, currentIndex + 1 + remainingCap)
        for idx in upNextRange {
          let item = makeListItem(track: queue[idx], originalIndex: idx, isPlaying: false)
          upNextItems.append(item)
        }
        if !upNextItems.isEmpty {
          sections.append(CPListSection(items: upNextItems, header: localizedString("upNext", fallback: "Up Next"), sectionIndexTitle: nil))
        }
      }

      // 3. Previously Played section
      let usedCount = sections.reduce(0) { $0 + $1.items.count }
      let prevCap = maxItems - usedCount
      if currentIndex > 0 && prevCap > 0 {
        var prevItems: [CPListItem] = []
        let prevCount = min(currentIndex, prevCap)
        for idx in 0..<prevCount {
          let item = makeListItem(track: queue[idx], originalIndex: idx, isPlaying: false)
          prevItems.append(item)
        }
        if !prevItems.isEmpty {
          sections.append(CPListSection(items: prevItems, header: localizedString("previouslyPlayed", fallback: "Previously Played"), sectionIndexTitle: nil))
        }
      }
    } else {
      var items: [CPListItem] = []
      for (idx, track) in queue.prefix(maxItems).enumerated() {
        let isPlaying = (idx == currentIndex)
        let item = makeListItem(track: track, originalIndex: idx, isPlaying: isPlaying)
        items.append(item)
      }
      sections.append(CPListSection(items: items))
    }

    let maxSections = CPListTemplate.maximumSectionCount
    if sections.count > maxSections {
      sections = Array(sections.prefix(maxSections))
    }

    return sections
  }

  private func pushQueueTemplate(completion: (() -> Void)? = nil) {
    let queueTitle = localizedString("queue", fallback: "Queue")
    if let topList = interfaceController?.topTemplate as? CPListTemplate {
      let identifier = (topList.userInfo as? String) ?? topList.title
      if identifier == "queue" || topList.title == queueTitle || topList.title == "Queue" {
        completion?()
        return
      }
    }
    NativeLogger.log("[CarPlay] pushQueueTemplate: building queue list with \(currentQueue.count) items, currentIndex=\(currentQueueIndex)")
    let sections = buildQueueSections()
    let template = CPListTemplate(title: queueTitle, sections: sections)
    template.trailingNavigationBarButtons = [createVoiceBarButton()]
    template.userInfo = "queue"
    safePushTemplate(template, animated: true, completion: completion)
  }
}

extension UIColor {
  convenience init?(hexString: String) {
    var cleanHex = hexString.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    if cleanHex.hasPrefix("#") {
      cleanHex.remove(at: cleanHex.startIndex)
    }
    if cleanHex.hasPrefix("0X") {
      cleanHex.removeSubrange(cleanHex.startIndex..<cleanHex.index(cleanHex.startIndex, offsetBy: 2))
    }
    guard cleanHex.count == 6 || cleanHex.count == 8 else { return nil }
    var rgbValue: UInt64 = 0
    guard Scanner(string: cleanHex).scanHexInt64(&rgbValue) else { return nil }

    if cleanHex.count == 8 {
      let a = CGFloat((rgbValue & 0xFF000000) >> 24) / 255.0
      let r = CGFloat((rgbValue & 0x00FF0000) >> 16) / 255.0
      let g = CGFloat((rgbValue & 0x0000FF00) >> 8) / 255.0
      let b = CGFloat(rgbValue & 0x000000FF) / 255.0
      self.init(red: r, green: g, blue: b, alpha: a)
    } else {
      let r = CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0
      let g = CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0
      let b = CGFloat(rgbValue & 0x0000FF) / 255.0
      self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
  }
}
