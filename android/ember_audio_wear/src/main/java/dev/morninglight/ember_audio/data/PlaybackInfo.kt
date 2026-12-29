// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

package dev.morninglight.ember_audio.data

import org.json.JSONObject

data class PlaybackInfo(
    val trackId: String = "",
    val title: String = "No Track",
    val artist: String = "Ember Audio",
    val positionMs: Int = 0,
    val durationMs: Int = 0,
    val isPlaying: Boolean = false,
    val updatedAtMs: Long = 0L
) {
    val progress: Float
        get() = if (durationMs > 0) (positionMs.toFloat() / durationMs.toFloat()).coerceIn(0f, 1f) else 0f

    val formattedPosition: String
        get() {
            val totalSeconds = positionMs / 1000
            val minutes = totalSeconds / 60
            val seconds = totalSeconds % 60
            return String.format("%d:%02d", minutes, seconds)
        }

    val formattedDuration: String
        get() {
            val totalSeconds = durationMs / 1000
            val minutes = totalSeconds / 60
            val seconds = totalSeconds % 60
            return String.format("%d:%02d", minutes, seconds)
        }

    companion object {
        fun fromJson(jsonString: String): PlaybackInfo {
            return try {
                val json = JSONObject(jsonString)
                PlaybackInfo(
                    trackId = json.optString("trackId", ""),
                    title = json.optString("title", "No Track"),
                    artist = json.optString("artist", "Ember Audio"),
                    positionMs = json.optInt("positionMs", 0),
                    durationMs = json.optInt("durationMs", 0),
                    isPlaying = json.optBoolean("isPlaying", false),
                    updatedAtMs = json.optLong("updatedAtMs", 0L)
                )
            } catch (_: Exception) {
                PlaybackInfo()
            }
        }
    }
}
