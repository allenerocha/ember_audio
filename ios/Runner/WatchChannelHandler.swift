// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import Foundation
import Flutter
import UIKit
import WatchConnectivity

@objc class WatchChannelHandler: NSObject, WCSessionDelegate {
  static let shared = WatchChannelHandler()

  private var channel: FlutterMethodChannel?
  private var lastPlaybackJson: String?
  private var lastTrackId: String?
  private var lastIsPlaying: Bool?

  override init() {
    super.init()
    if WCSession.isSupported() {
      let session = WCSession.default
      session.delegate = self
      session.activate()
    }
  }

  func register(with messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "com.emberaudio/watch", binaryMessenger: messenger)
    channel?.setMethodCallHandler { [weak self] (call, result) in
      guard let self = self else { return }
      if call.method == "updatePlayback" {
        if let jsonString = call.arguments as? String {
          self.sendPlaybackToWatch(jsonString: jsonString)
          result(true)
        } else if let dict = call.arguments as? [String: Any],
                  let data = try? JSONSerialization.data(withJSONObject: dict),
                  let jsonString = String(data: data, encoding: .utf8) {
          self.sendPlaybackToWatch(jsonString: jsonString)
          result(true)
        } else {
          result(false)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func sendPlaybackToWatch(jsonString: String) {
    self.lastPlaybackJson = jsonString
    guard WCSession.isSupported() else { return }
    let session = WCSession.default
    guard session.activationState == .activated else { return }

    let message: [String: Any] = ["playback": jsonString]

    // 1. Update application context for background / subsequent app launch sync (overwrites in place, never queues)
    try? session.updateApplicationContext(message)

    // 2. Real-time message if watch app is currently in foreground
    if session.isReachable {
      session.sendMessage(message, replyHandler: nil, errorHandler: nil)
    }

    // 3. High-priority complication update ONLY if complication is enabled AND track or playback state changed.
    // Calling transferCurrentComplicationUserInfo on continuous progress ticks floods the transfer queue,
    // which causes the watch app to replay historical playback states upon launch.
    var shouldUpdateComplication = false
    if let data = jsonString.data(using: .utf8),
       let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
      let trackId = dict["trackId"] as? String ?? ""
      let isPlaying = dict["isPlaying"] as? Bool ?? false
      if trackId != self.lastTrackId || isPlaying != self.lastIsPlaying {
        self.lastTrackId = trackId
        self.lastIsPlaying = isPlaying
        shouldUpdateComplication = true
      }
    }

    if session.isComplicationEnabled && shouldUpdateComplication {
      session.transferCurrentComplicationUserInfo(message)
    }
  }

  func sendCommandToFlutter(_ command: String) {
    DispatchQueue.main.async { [weak self] in
      self?.channel?.invokeMethod(command, arguments: nil)
    }
  }

  // MARK: - WCSessionDelegate

  func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
    if let error = error {
      NSLog("[WatchChannelHandler] WCSession activation failed: %@", error.localizedDescription)
      return
    }
    if activationState == .activated, let json = lastPlaybackJson {
      sendPlaybackToWatch(jsonString: json)
    }
  }

  func sessionDidBecomeInactive(_ session: WCSession) {}

  func sessionDidDeactivate(_ session: WCSession) {
    WCSession.default.activate()
  }

  func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
    if let command = message["command"] as? String {
      sendCommandToFlutter(command)
    }
  }

  func session(_ session: WCSession, didReceiveMessage message: [String : Any], replyHandler: @escaping ([String : Any]) -> Void) {
    if let command = message["command"] as? String {
      sendCommandToFlutter(command)
      replyHandler(["status": "ok"])
    } else {
      replyHandler(["status": "unknown_command"])
    }
  }
}
