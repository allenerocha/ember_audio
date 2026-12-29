// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import Foundation

struct PlaybackInfo: Codable, Equatable {
    var trackId: String
    var title: String
    var artist: String
    var positionMs: Int
    var durationMs: Int
    var isPlaying: Bool
    var updatedAtMs: Int64

    init(
        trackId: String = "",
        title: String = "No Track",
        artist: String = "Ember Audio",
        positionMs: Int = 0,
        durationMs: Int = 0,
        isPlaying: Bool = false,
        updatedAtMs: Int64 = 0
    ) {
        self.trackId = trackId
        self.title = title
        self.artist = artist
        self.positionMs = positionMs
        self.durationMs = durationMs
        self.isPlaying = isPlaying
        self.updatedAtMs = updatedAtMs
    }

    var hasTrack: Bool {
        return !trackId.isEmpty || (title != "No Track" && !title.isEmpty)
    }

    var progress: Double {
        guard durationMs > 0 else { return 0 }
        let p = Double(positionMs) / Double(durationMs)
        return min(max(p, 0.0), 1.0)
    }

    var formattedPosition: String {
        let totalSeconds = positionMs / 1000
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var formattedDuration: String {
        let totalSeconds = durationMs / 1000
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    // MARK: - Persistence for WidgetKit & Complications

    static let sharedSuiteName = "group.com.emberaudio.ember"
    static let userDefaultsKey = "ember_audio_watch_playback_info"

    func save() {
        if let data = try? JSONEncoder().encode(self) {
            let defaults = UserDefaults(suiteName: PlaybackInfo.sharedSuiteName) ?? UserDefaults.standard
            defaults.set(data, forKey: PlaybackInfo.userDefaultsKey)
            defaults.synchronize()
        }
    }

    static func load() -> PlaybackInfo {
        let defaults = UserDefaults(suiteName: PlaybackInfo.sharedSuiteName) ?? UserDefaults.standard
        if let data = defaults.data(forKey: PlaybackInfo.userDefaultsKey),
           let info = try? JSONDecoder().decode(PlaybackInfo.self, from: data) {
            return info
        }
        return PlaybackInfo()
    }
}

