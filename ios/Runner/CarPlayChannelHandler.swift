// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import Foundation
import Flutter
import UIKit
import MediaPlayer
import AVFoundation

@objc class CarPlayChannelHandler: NSObject {
  static let shared = CarPlayChannelHandler()

  private var channel: FlutterMethodChannel?
  private var isRegistered = false
  private(set) var isCarPlayConnected = false
  private var pendingData: [String: Any]?
  private var pendingPlayerState: (shuffleEnabled: Bool, repeatMode: String)?
  private var pendingQueue: [[String: Any]]?
  private var pendingQueueIndex: Int = 0

  func register(with messenger: FlutterBinaryMessenger) {
    if isRegistered { return }
    isRegistered = true
    NativeLogger.log("[CarPlayChannel] Registering CarPlay method channel and audio interruption observer")
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleAudioSessionInterruption(_:)),
      name: AVAudioSession.interruptionNotification,
      object: nil
    )
    channel = FlutterMethodChannel(name: "com.emberaudio.ember/carplay", binaryMessenger: messenger)
    channel?.setMethodCallHandler { [weak self] (call, result) in
      guard let self = self else { return }
      if call.method == "updateCarData" {
        if let args = call.arguments as? [String: Any] {
          self.pendingData = args
          NativeLogger.log("[CarPlayChannel] updateCarData received")
          DispatchQueue.main.async {
            if #available(iOS 14.0, *) {
              CarPlaySceneDelegate.shared?.updateLibraryData(args)
            }
          }
        }
        result(true)
      } else if call.method == "updatePlayerState" {
        if let args = call.arguments as? [String: Any] {
          let shuffleEnabled = (args["shuffleEnabled"] as? Bool) ?? false
          let repeatMode = (args["repeatMode"] as? String) ?? "off"
          let stateChanged = self.pendingPlayerState?.shuffleEnabled != shuffleEnabled ||
                             self.pendingPlayerState?.repeatMode != repeatMode
          self.pendingPlayerState = (shuffleEnabled, repeatMode)
          if stateChanged {
            NativeLogger.log("[CarPlayChannel] updatePlayerState received (shuffle: \(shuffleEnabled), repeat: \(repeatMode))")
          }
          DispatchQueue.main.async {
            self.updateRemoteCommandCenter(shuffleEnabled: shuffleEnabled, repeatMode: repeatMode)
            if #available(iOS 14.0, *) {
              CarPlaySceneDelegate.shared?.updatePlayerState(shuffleEnabled: shuffleEnabled, repeatMode: repeatMode)
            }
          }
        }
        result(true)
      } else if call.method == "updateQueue" {
        if let args = call.arguments as? [String: Any] {
          let queue = (args["queue"] as? [[String: Any]]) ?? []
          let currentIndex = (args["currentIndex"] as? Int) ?? 0
          self.pendingQueue = queue
          self.pendingQueueIndex = currentIndex
          NativeLogger.log("[CarPlayChannel] updateQueue received (count: \(queue.count), index: \(currentIndex))")
          DispatchQueue.main.async {
            if #available(iOS 14.0, *) {
              CarPlaySceneDelegate.shared?.updateQueue(queue: queue, currentIndex: currentIndex)
            }
          }
        }
        result(true)
      } else if call.method == "isCarPlayConnected" {
        result(self.isCarPlayConnected)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }

    if isCarPlayConnected {
      channel?.invokeMethod("carPlayConnected", arguments: nil)
    }

    if let data = pendingData {
      if #available(iOS 14.0, *) {
        CarPlaySceneDelegate.shared?.updateLibraryData(data)
      }
    }
    if let playerState = pendingPlayerState {
      self.updateRemoteCommandCenter(shuffleEnabled: playerState.shuffleEnabled, repeatMode: playerState.repeatMode)
      if #available(iOS 14.0, *) {
        CarPlaySceneDelegate.shared?.updatePlayerState(shuffleEnabled: playerState.shuffleEnabled, repeatMode: playerState.repeatMode)
      }
    }
    if let queue = pendingQueue {
      if #available(iOS 14.0, *) {
        CarPlaySceneDelegate.shared?.updateQueue(queue: queue, currentIndex: pendingQueueIndex)
      }
    }
  }

  func getPendingData() -> [String: Any]? {
    return pendingData
  }

  func getPendingPlayerState() -> (shuffleEnabled: Bool, repeatMode: String)? {
    return pendingPlayerState
  }

  func setPendingPlayerState(shuffleEnabled: Bool, repeatMode: String) {
    self.pendingPlayerState = (shuffleEnabled, repeatMode)
  }

  func getPendingQueue() -> (queue: [[String: Any]], currentIndex: Int)? {
    if let queue = pendingQueue {
      return (queue, pendingQueueIndex)
    }
    return nil
  }

  func updateRemoteCommandCenter(shuffleEnabled: Bool? = nil, repeatMode: String? = nil) {
    let commandCenter = MPRemoteCommandCenter.shared()

    if let shuffleEnabled = shuffleEnabled {
      if !commandCenter.changeShuffleModeCommand.isEnabled {
        commandCenter.changeShuffleModeCommand.isEnabled = true
      }
      let targetShuffleType: MPShuffleType = shuffleEnabled ? .items : .off
      if commandCenter.changeShuffleModeCommand.currentShuffleType != targetShuffleType {
        commandCenter.changeShuffleModeCommand.currentShuffleType = targetShuffleType
      }
    }

    if let repeatMode = repeatMode {
      if !commandCenter.changeRepeatModeCommand.isEnabled {
        commandCenter.changeRepeatModeCommand.isEnabled = true
      }
      let targetRepeatType: MPRepeatType
      switch repeatMode {
      case "one":
        targetRepeatType = .one
      case "all":
        targetRepeatType = .all
      default:
        targetRepeatType = .off
      }
      if commandCenter.changeRepeatModeCommand.currentRepeatType != targetRepeatType {
        commandCenter.changeRepeatModeCommand.currentRepeatType = targetRepeatType
      }
    }
  }

  func playTrackQueue(tracks: [[String: Any]], startIndex: Int) {
    channel?.invokeMethod("playTrackQueue", arguments: [
      "tracks": tracks,
      "startIndex": startIndex
    ])
  }

  func skipToQueueItem(index: Int) {
    NativeLogger.log("[CarPlayChannel] skipToQueueItem(index: \(index))")
    channel?.invokeMethod("skipToQueueItem", arguments: [
      "index": index
    ])
  }

  func playPlaylist(playlistId: String, shuffle: Bool = false) {
    NativeLogger.log("[CarPlayChannel] playPlaylist(id: \(playlistId), shuffle: \(shuffle))")
    channel?.invokeMethod("playPlaylist", arguments: [
      "playlistId": playlistId,
      "shuffle": shuffle
    ])
  }

  func playAlbum(albumId: String, shuffle: Bool = false) {
    NativeLogger.log("[CarPlayChannel] playAlbum(id: \(albumId), shuffle: \(shuffle))")
    channel?.invokeMethod("playAlbum", arguments: [
      "albumId": albumId,
      "shuffle": shuffle
    ])
  }

  func playArtist(artistName: String, shuffle: Bool = false) {
    NativeLogger.log("[CarPlayChannel] playArtist(artist: \(artistName), shuffle: \(shuffle))")
    channel?.invokeMethod("playArtist", arguments: [
      "artistName": artistName,
      "shuffle": shuffle
    ])
  }

  func playRssEpisode(episodeId: String, audioUrl: String, title: String, durationMs: Int = 0) {
    NativeLogger.log("[CarPlayChannel] playRssEpisode(id: \(episodeId), title: '\(title)', durationMs: \(durationMs))")
    channel?.invokeMethod("playRssEpisode", arguments: [
      "episodeId": episodeId,
      "audioUrl": audioUrl,
      "title": title,
      "durationMs": durationMs
    ])
  }

  func toggleShuffle() {
    NativeLogger.log("[CarPlayChannel] toggleShuffle")
    channel?.invokeMethod("toggleShuffle", arguments: nil)
  }

  func toggleRepeat() {
    NativeLogger.log("[CarPlayChannel] toggleRepeat")
    channel?.invokeMethod("toggleRepeat", arguments: nil)
  }

  func playFromVoiceSearch(query: String, completion: ((Bool) -> Void)? = nil) {
    NativeLogger.log("[CarPlayChannel] playFromVoiceSearch(query: '\(query)')")
    channel?.invokeMethod("playFromVoiceSearch", arguments: [
      "query": query
    ]) { result in
      if let success = result as? Bool {
        completion?(success)
      } else {
        completion?(false)
      }
    }
  }

  /// Requests the Flutter audio handler to pause playback.
  func pausePlayback() {
    NativeLogger.log("[CarPlayChannel] pausePlayback")
    channel?.invokeMethod("pausePlayback", arguments: nil)
  }

  /// Requests the Flutter audio handler to resume playback.
  func resumePlayback() {
    NativeLogger.log("[CarPlayChannel] resumePlayback")
    channel?.invokeMethod("resumePlayback", arguments: nil)
  }

  /// Notifies the Flutter service that the CarPlay scene connected so it can start syncing library data.
  func notifyCarPlayConnected() {
    isCarPlayConnected = true
    NativeLogger.log("[CarPlayChannel] notifyCarPlayConnected")
    channel?.invokeMethod("carPlayConnected", arguments: nil)
  }

  /// Notifies the Flutter audio handler that the CarPlay scene disconnected.
  func notifyCarPlayDisconnected() {
    isCarPlayConnected = false
    NativeLogger.log("[CarPlayChannel] notifyCarPlayDisconnected")
    channel?.invokeMethod("carPlayDisconnected", arguments: nil)
  }

  @objc private func handleAudioSessionInterruption(_ notification: Notification) {
    guard let userInfo = notification.userInfo,
          let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
          let type = AVAudioSession.InterruptionType(rawValue: typeValue) else { return }

    NativeLogger.log("[CarPlayChannel] Audio session interruption: \(type == .began ? "began" : "ended")")
  }
}
