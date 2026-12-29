// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

//
//  ContentView.swift
//  EmberAudioWatch Watch App
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var connectivity = WatchConnectivityManager.shared

    private let emberOrange = Color(red: 249/255, green: 115/255, blue: 22/255)
    private let emberRed = Color(red: 239/255, green: 68/255, blue: 68/255)
    private let bgDark = Color(red: 15/255, green: 23/255, blue: 42/255)

    var body: some View {
        let info = connectivity.playbackInfo

        ScrollView {
            VStack(spacing: 8) {
                // Header
                HStack(spacing: 4) {
                    Image("EmberIcon")
                        // .font(.caption2)
                        // .foregroundStyle(
                        //     LinearGradient(
                        //         colors: [emberOrange, emberRed],
                        //         startPoint: .top,
                        //         endPoint: .bottom
                        //     )
                        // )
                    Text("EMBER")
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundStyle(.secondary)
                    Spacer()
                    if connectivity.isReachable {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 6, height: 6)
                    }
                }
                .padding(.horizontal, 4)

                // Track & Artist Info
                VStack(spacing: 2) {
                    Text(info.title.isEmpty ? "No Track" : info.title)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)

                    Text(info.artist.isEmpty ? "Ember Audio" : info.artist)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 2)

                // Progress Bar
                if info.durationMs > 0 {
                    VStack(spacing: 4) {
                        ProgressView(value: info.progress)
                            .tint(emberOrange)
                            .animation(nil, value: info.progress)

                        HStack {
                            Text(info.formattedPosition)
                                .font(.system(size: 9, weight: .medium, design: .monospaced))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(info.formattedDuration)
                                .font(.system(size: 9, weight: .medium, design: .monospaced))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.horizontal, 4)
                }

                // Control Buttons
                HStack(spacing: 12) {
                    Button(action: {
                        connectivity.sendCommand("previous")
                    }) {
                        Image(systemName: "backward.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.white.opacity(0.15))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)

                    Button(action: {
                        connectivity.sendCommand("playpause")
                    }) {
                        Image(systemName: info.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 48, height: 48)
                            .background(
                                LinearGradient(
                                    colors: [emberOrange, emberRed],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(Circle())
                            .shadow(color: emberOrange.opacity(0.4), radius: 6, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)

                    Button(action: {
                        connectivity.sendCommand("next")
                    }) {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.white.opacity(0.15))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, 6)
        }
        .background(bgDark.ignoresSafeArea())
    }
}

#Preview {
    ContentView()
}
