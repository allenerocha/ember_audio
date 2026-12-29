// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import ActivityKit
import SwiftUI
import WidgetKit

#if canImport(ActivityKit)
struct DownloadActivityAttributes: ActivityAttributes {
  public struct ContentState: Codable, Hashable {
    var title: String
    var progress: Double
    var status: String
  }

  var downloadId: String
}

@available(iOS 16.1, *)
struct DownloadActivityWidget: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: DownloadActivityAttributes.self) { context in
      // Lock Screen / Notification Banner Presentation
      VStack(alignment: .leading, spacing: 8) {
        HStack(spacing: 8) {
          Image(systemName: "arrow.down.circle.fill")
            .font(.title2)
            .foregroundStyle(Color(red: 0.05, green: 0.58, blue: 0.53))

          VStack(alignment: .leading, spacing: 2) {
            Text(context.state.title)
              .font(.subheadline.weight(.semibold))
              .foregroundStyle(.white)
              .lineLimit(1)
            Text(context.state.status)
              .font(.caption2)
              .foregroundStyle(.white.opacity(0.7))
          }

          Spacer()

          Text("\(Int(context.state.progress * 100))%")
            .font(.title3.weight(.bold))
            .monospacedDigit()
            .foregroundStyle(.white)
        }

        ProgressView(value: min(max(context.state.progress, 0.0), 1.0))
          .progressViewStyle(LinearProgressViewStyle(tint: Color(red: 0.05, green: 0.58, blue: 0.53)))
      }
      .padding()
      .activityBackgroundTint(Color(red: 0.06, green: 0.09, blue: 0.16))
      .activitySystemActionForegroundColor(.white)
    } dynamicIsland: { context in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          HStack(spacing: 4) {
            Image(systemName: "arrow.down.circle.fill")
              .foregroundStyle(Color(red: 0.05, green: 0.58, blue: 0.53))
            Text("Download")
              .font(.caption2)
              .foregroundStyle(.secondary)
          }
        }
        DynamicIslandExpandedRegion(.trailing) {
          Text("\(Int(context.state.progress * 100))%")
            .font(.caption.bold())
            .monospacedDigit()
        }
        DynamicIslandExpandedRegion(.center) {
          Text(context.state.title)
            .font(.subheadline.bold())
            .lineLimit(1)
        }
        DynamicIslandExpandedRegion(.bottom) {
          ProgressView(value: min(max(context.state.progress, 0.0), 1.0))
            .progressViewStyle(LinearProgressViewStyle(tint: Color(red: 0.05, green: 0.58, blue: 0.53)))
            .padding(.top, 4)
        }
      } compactLeading: {
        Image(systemName: "arrow.down.circle.fill")
          .foregroundStyle(Color(red: 0.05, green: 0.58, blue: 0.53))
      } compactTrailing: {
        Text("\(Int(context.state.progress * 100))%")
          .font(.caption2.bold())
          .monospacedDigit()
      } minimal: {
        Image(systemName: "arrow.down.circle.fill")
          .foregroundStyle(Color(red: 0.05, green: 0.58, blue: 0.53))
      }
    }
  }
}
#endif

