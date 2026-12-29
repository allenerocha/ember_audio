// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import SwiftUI
import WidgetKit

/// Home screen WidgetKit controls.
struct EmberHomeWidget: Widget {
  let kind = "EmberWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: PlaybackTimelineProvider()) { entry in
      PlaybackWidgetView(entry: entry)
    }
    .configurationDisplayName("Ember")
    .description("Playback controls")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}

struct QueueItem: Hashable {
  let title: String
  let artist: String
}

struct PlaybackEntry: TimelineEntry {
  let date: Date
  let title: String
  let artist: String
  let isPlaying: Bool
  let primary: Color
  let background: Color
  let onSurface: Color
  let artworkPath: String?
  let positionMs: Int
  let durationMs: Int
  let queue: [QueueItem]
  let isExplicit: Bool
  let isHighQuality: Bool
}

struct PlaybackTimelineProvider: TimelineProvider {
  func placeholder(in context: Context) -> PlaybackEntry {
    PlaybackEntry(
      date: Date(),
      title: "Ember",
      artist: "—",
      isPlaying: false,
      primary: Color(red: 0.05, green: 0.58, blue: 0.53),
      background: Color(red: 0.06, green: 0.09, blue: 0.16),
      onSurface: .white,
      artworkPath: nil,
      positionMs: 0,
      durationMs: 0,
      queue: [],
      isExplicit: false,
      isHighQuality: false
    )
  }

  func getSnapshot(in context: Context, completion: @escaping (PlaybackEntry) -> Void) {
    if context.isPreview {
      completion(placeholder(in: context))
    } else {
      completion(loadEntry())
    }
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<PlaybackEntry>) -> Void) {
    completion(Timeline(entries: [loadEntry()], policy: .never))
  }

  private func loadEntry() -> PlaybackEntry {
    let defaults = UserDefaults(suiteName: "group.com.emberaudio.ember")

    let queueLength = defaults?.integer(forKey: "queueLength") ?? 0
    var queueItems: [QueueItem] = []
    if queueLength > 0 {
      for i in 0..<min(queueLength, 3) {
        let qTitle = defaults?.string(forKey: "queue_\(i)_title") ?? ""
        let qArtist = defaults?.string(forKey: "queue_\(i)_artist") ?? ""
        if !qTitle.isEmpty {
          queueItems.append(QueueItem(title: qTitle, artist: qArtist))
        }
      }
    }

    let rawTitle = defaults?.string(forKey: "title") ?? ""
    let title = rawTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Ember" : rawTitle

    let rawArtist = defaults?.string(forKey: "artist") ?? ""
    let artist = rawArtist.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "—" : rawArtist

    return PlaybackEntry(
      date: Date(),
      title: title,
      artist: artist,
      isPlaying: defaults?.bool(forKey: "isPlaying") ?? false,
      primary: Color(hex: defaults?.string(forKey: "themePrimary") ?? "#FF0D9488"),
      background: Color(hex: defaults?.string(forKey: "themeBackground") ?? "#FF0F172A"),
      onSurface: Color(hex: defaults?.string(forKey: "themeOnSurface") ?? "#FFF8FAFC"),
      artworkPath: defaults?.string(forKey: "artworkPath"),
      positionMs: defaults?.integer(forKey: "positionMs") ?? 0,
      durationMs: defaults?.integer(forKey: "durationMs") ?? 0,
      queue: queueItems,
      isExplicit: defaults?.bool(forKey: "isExplicit") ?? false,
      isHighQuality: defaults?.bool(forKey: "isHighQuality") ?? false
    )
  }
}

struct PlaybackWidgetView: View {
  let entry: PlaybackEntry
  @Environment(\.widgetFamily) var family

  var body: some View {
    Group {
      if family == .systemSmall {
        smallView
      } else {
        mediumView
      }
    }
    .unredacted()
    .widgetContainerBackground(widgetBackgroundView)
  }

  private var smallView: some View {
    VStack(alignment: .leading, spacing: 6) {
      HStack(spacing: 4) {
        Text(entry.title)
          .font(.headline)
          .foregroundStyle(entry.onSurface)
          .lineLimit(1)
        if entry.isExplicit {
          ExplicitIconView()
        }
      }
      HStack(spacing: 4) {
        Text(entry.artist)
          .font(.caption)
          .foregroundStyle(entry.onSurface.opacity(0.7))
          .lineLimit(1)
        Text("•")
          .foregroundStyle(entry.onSurface.opacity(0.7))
        HighQualityIconView(isHighQuality: entry.isHighQuality)
      }

      let progress = entry.durationMs > 0 ? Double(entry.positionMs) / Double(entry.durationMs) : 0.0
      ProgressView(value: min(max(progress, 0.0), 1.0))
        .progressViewStyle(LinearProgressViewStyle(tint: entry.primary))
        .frame(height: 2)

      HStack {
        Image(systemName: "backward.fill").foregroundStyle(entry.primary.opacity(0.8))
        Spacer()
        Image(systemName: entry.isPlaying ? "pause.fill" : "play.fill")
          .foregroundStyle(entry.primary)
          .font(.title3)
        Spacer()
        Image(systemName: "forward.fill").foregroundStyle(entry.primary.opacity(0.8))
      }
      .padding(.top, 4)
    }
    .padding()
    .widgetURL(URL(string: "emberaudio://playpause"))
  }

  private var mediumView: some View {
    HStack(spacing: 16) {
      VStack(alignment: .leading, spacing: 6) {
        HStack(spacing: 4) {
          Text(entry.title)
            .font(.headline)
            .foregroundStyle(entry.onSurface)
            .lineLimit(1)
          if entry.isExplicit {
            ExplicitIconView()
          }
        }
        HStack(spacing: 4) {
          Text(entry.artist)
            .font(.caption)
            .foregroundStyle(entry.onSurface.opacity(0.7))
            .lineLimit(1)
          Text("•")
            .foregroundStyle(entry.onSurface.opacity(0.7))
          HighQualityIconView(isHighQuality: entry.isHighQuality)
        }

        let progress = entry.durationMs > 0 ? Double(entry.positionMs) / Double(entry.durationMs) : 0.0
        VStack(spacing: 2) {
          ProgressView(value: min(max(progress, 0.0), 1.0))
            .progressViewStyle(LinearProgressViewStyle(tint: entry.primary))
            .frame(height: 2)
          HStack {
            Text(formatTime(ms: entry.positionMs))
              .font(.system(size: 9))
              .foregroundStyle(entry.onSurface.opacity(0.6))
            Spacer()
            Text(formatTime(ms: entry.durationMs))
              .font(.system(size: 9))
              .foregroundStyle(entry.onSurface.opacity(0.6))
          }
        }
        .padding(.vertical, 2)

        HStack {
          Link(destination: URL(string: "emberaudio://previous")!) {
            Image(systemName: "backward.fill").foregroundStyle(entry.primary)
          }
          Spacer()
          Link(destination: URL(string: "emberaudio://playpause")!) {
            Image(systemName: entry.isPlaying ? "pause.fill" : "play.fill")
              .foregroundStyle(entry.primary)
          }
          Spacer()
          Link(destination: URL(string: "emberaudio://next")!) {
            Image(systemName: "forward.fill").foregroundStyle(entry.primary)
          }
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)

      Divider()
        .background(entry.onSurface.opacity(0.2))
        .padding(.vertical, 8)

      VStack(alignment: .leading, spacing: 4) {
        Text("Up Next")
          .font(.system(size: 11, weight: .bold))
          .foregroundStyle(entry.onSurface.opacity(0.8))
          .padding(.bottom, 2)

        if entry.queue.isEmpty {
          Text("Queue empty")
            .font(.caption2)
            .foregroundStyle(entry.onSurface.opacity(0.5))
          Spacer()
        } else {
          ForEach(entry.queue.prefix(3), id: \.self) { item in
            VStack(alignment: .leading, spacing: 1) {
              Text(item.title)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(entry.onSurface)
                .lineLimit(1)
              Text(item.artist)
                .font(.system(size: 9))
                .foregroundStyle(entry.onSurface.opacity(0.7))
                .lineLimit(1)
            }
            .padding(.bottom, 3)
          }
          Spacer(minLength: 0)
        }
      }
      .frame(width: 120, alignment: .leading)
    }
    .padding()
    .widgetURL(URL(string: "emberaudio://open"))
  }

  @ViewBuilder
  private var widgetBackgroundView: some View {
    if let artPath = entry.artworkPath, let uiImage = UIImage(contentsOfFile: artPath) {
      Image(uiImage: uiImage)
        .resizable()
        .aspectRatio(contentMode: .fill)
        .overlay(Color.black.opacity(0.65))
    } else {
      entry.background
    }
  }

  private func formatTime(ms: Int) -> String {
    let totalSeconds = max(0, ms / 1000)
    let hours = totalSeconds / 3600
    let minutes = (totalSeconds % 3600) / 60
    let seconds = totalSeconds % 60
    if hours > 0 {
      return String(format: "%d:%02d:%02d", hours, minutes, seconds)
    } else {
      return String(format: "%d:%02d", minutes, seconds)
    }
  }
}

extension View {
  @ViewBuilder
  func widgetContainerBackground<V: View>(_ backgroundView: V) -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(for: .widget) {
        backgroundView
      }
    } else {
      background(backgroundView)
    }
  }
}

private extension Color {
  init(hex: String) {
    var cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    if cleaned.hasPrefix("#") {
      cleaned.removeFirst()
    }
    if cleaned.count == 6 {
      cleaned = "FF" + cleaned
    }
    var value: UInt64 = 0
    Scanner(string: cleaned).scanHexInt64(&value)
    let a = Double((value & 0xFF000000) >> 24) / 255.0
    let r = Double((value & 0x00FF0000) >> 16) / 255.0
    let g = Double((value & 0x0000FF00) >> 8) / 255.0
    let b = Double(value & 0x000000FF) / 255.0
    self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
  }
}

struct ExplicitIconView: View {
  var body: some View {
    Image("explicit")
      .resizable()
      .aspectRatio(contentMode: .fit)
      .frame(width: 14, height: 14)
  }
}

struct HighQualityIconView: View {
  var isHighQuality: Bool = true

  var body: some View {
    Image(isHighQuality ? "high_quality" : "high_quality_off")
      .resizable()
      .aspectRatio(contentMode: .fit)
      .frame(width: 18, height: 14)
  }
}
