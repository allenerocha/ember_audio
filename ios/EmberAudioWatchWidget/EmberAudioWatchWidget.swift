// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import WidgetKit
import SwiftUI

struct EmberAudioWatchEntry: TimelineEntry {
    let date: Date
    let info: PlaybackInfo
}

struct EmberAudioWatchTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> EmberAudioWatchEntry {
        EmberAudioWatchEntry(
            date: Date(),
            info: PlaybackInfo(
                trackId: "sample",
                title: "Sample Track",
                artist: "Ember Artist",
                positionMs: 45000,
                durationMs: 180000,
                isPlaying: true
            )
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (EmberAudioWatchEntry) -> Void) {
        let info = PlaybackInfo.load()
        let entry = EmberAudioWatchEntry(date: Date(), info: info)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<EmberAudioWatchEntry>) -> Void) {
        let info = PlaybackInfo.load()
        let entry = EmberAudioWatchEntry(date: Date(), info: info)
        // Refresh when notified via reloadAllTimelines or after 15 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

struct EmberAudioWatchWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: EmberAudioWatchEntry

    var body: some View {
        switch family {
        case .accessoryCorner:
            EmberCornerView(info: entry.info)
        case .accessoryCircular:
            EmberCircularView(info: entry.info)
        case .accessoryRectangular:
            EmberRectangularView(info: entry.info)
        case .accessoryInline:
            EmberInlineView(info: entry.info)
        default:
            EmberCircularView(info: entry.info)
        }
    }
}

// MARK: - Family Views

struct EmberCornerView: View {
    let info: PlaybackInfo

    var body: some View {
        Image("EmberIcon") // Name matching your Asset in Assets.xcassets
            .renderingMode(.template) // Allows dynamic tinting by watchOS / .foregroundColor
            .resizable()
            .scaledToFit()
            .frame(width: 20, height: 20)
            .foregroundColor(.orange)
            .widgetLabel {
                Text(info.title.isEmpty ? "Ember Audio" : info.title)
            }
    }
}


struct EmberCircularView: View {
    let info: PlaybackInfo

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            Image("EmberIcon")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 26, height: 26)
                .foregroundColor(.orange)
        }
    }
}

struct EmberRectangularView: View {
    let info: PlaybackInfo

    var body: some View {
        HStack(alignment: .top, spacing: 6) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Image("EmberIcon")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 12, height: 12)
                        .foregroundColor(.orange)
                    Text("Ember Audio")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.orange)
                        .lineLimit(1)
                }
                Text(info.title.isEmpty ? "No Track" : info.title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                Text(info.artist.isEmpty ? (info.isPlaying ? "▶ Playing" : "⏸ Paused") : info.artist)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
    }
}

struct EmberInlineView: View {
    let info: PlaybackInfo

    var body: some View {
        ViewThatFits {
            Text("\(info.isPlaying ? "▶ " : "⏸ ")\(info.title.isEmpty ? "Ember" : info.title) - \(info.artist)")
            Text("\(info.isPlaying ? "▶ " : "⏸ ")\(info.title.isEmpty ? "Ember Audio" : info.title)")
        }
    }
}

struct EmberAudioWatchWidget: Widget {
    let kind: String = "com.emberaudio.watch.widget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: EmberAudioWatchTimelineProvider()) { entry in
            EmberAudioWatchWidgetEntryView(entry: entry)
                .widgetContainerBackground()
        }
        .configurationDisplayName("Ember Audio")
        .description("View current playback and quickly launch Ember Audio.")
        .supportedFamilies([
            .accessoryCorner,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}

// MARK: - Compatibility Helper

extension View {
    @ViewBuilder
    func widgetContainerBackground() -> some View {
        if #available(watchOS 10.0, iOS 17.0, *) {
            self.containerBackground(.fill.tertiary, for: .widget)
        } else {
            self
        }
    }
}
