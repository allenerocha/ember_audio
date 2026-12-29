// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import Foundation
import Combine
import SwiftUI
import WatchConnectivity
import ClockKit
import WidgetKit

class WatchConnectivityManager: NSObject, ObservableObject, WCSessionDelegate {
    static let shared = WatchConnectivityManager()

    @Published var playbackInfo: PlaybackInfo = PlaybackInfo.load()
    @Published var isReachable: Bool = false

    private override init() {
        super.init()
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
            if let context = session.receivedApplicationContext as [String: Any]?, !context.isEmpty {
                handleIncomingPayload(context)
            }
        }
    }

    func sendCommand(_ command: String) {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        let payload = ["command": command]

        if session.isReachable {
            session.sendMessage(payload, replyHandler: nil) { error in
                NSLog("[WatchConnectivity] Failed to send message: %@", error.localizedDescription)
            }
        } else {
            session.transferUserInfo(payload)
        }
    }

    private func handleIncomingPayload(_ payload: [String: Any]) {
        guard let jsonString = payload["playback"] as? String,
              let data = jsonString.data(using: .utf8),
              let info = try? JSONDecoder().decode(PlaybackInfo.self, from: data) else {
            return
        }

        // Discard outdated payloads if we already have newer playback info
        if info.updatedAtMs > 0 && self.playbackInfo.updatedAtMs > 0 && info.updatedAtMs < self.playbackInfo.updatedAtMs {
            return
        }

        // Persist to shared storage for WidgetKit Complications
        info.save()

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            if info.updatedAtMs > 0 && self.playbackInfo.updatedAtMs > 0 && info.updatedAtMs < self.playbackInfo.updatedAtMs {
                return
            }
            self.playbackInfo = info
            self.reloadComplications()
        }
    }

    private func reloadComplications() {
        // Reload modern WidgetKit complication timelines
        WidgetCenter.shared.reloadAllTimelines()

        // Fallback for legacy ClockKit complications
        let server = CLKComplicationServer.sharedInstance()
        server.activeComplications?.forEach { complication in
            server.reloadTimeline(for: complication)
        }
    }

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        DispatchQueue.main.async { [weak self] in
            self?.isReachable = session.isReachable
        }
        if let context = session.receivedApplicationContext as [String: Any]?, !context.isEmpty {
            handleIncomingPayload(context)
        }
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async { [weak self] in
            self?.isReachable = session.isReachable
        }
    }

    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        handleIncomingPayload(message)
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String : Any]) {
        handleIncomingPayload(applicationContext)
    }

    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String : Any] = [:]) {
        handleIncomingPayload(userInfo)
    }
}
