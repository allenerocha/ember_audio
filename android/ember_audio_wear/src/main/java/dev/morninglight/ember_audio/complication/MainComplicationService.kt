// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

package dev.morninglight.ember_audio.complication

import android.app.PendingIntent
import android.content.Intent
import androidx.wear.watchface.complications.data.ComplicationData
import androidx.wear.watchface.complications.data.ComplicationType
import androidx.wear.watchface.complications.data.LongTextComplicationData
import androidx.wear.watchface.complications.data.PlainComplicationText
import androidx.wear.watchface.complications.data.ShortTextComplicationData
import androidx.wear.watchface.complications.datasource.ComplicationRequest
import androidx.wear.watchface.complications.datasource.SuspendingComplicationDataSourceService
import dev.morninglight.ember_audio.data.WearPlaybackState
import dev.morninglight.ember_audio.presentation.MainActivity

class MainComplicationService : SuspendingComplicationDataSourceService() {

    override fun getPreviewData(type: ComplicationType): ComplicationData? {
        val previewTitle = "Ember Track"
        val previewArtist = "Ember Audio"

        return when (type) {
            ComplicationType.SHORT_TEXT -> {
                ShortTextComplicationData.Builder(
                    text = PlainComplicationText.Builder("▶ Ember").build(),
                    contentDescription = PlainComplicationText.Builder("Ember Audio Playback").build()
                ).setTitle(PlainComplicationText.Builder(previewTitle).build()).build()
            }
            ComplicationType.LONG_TEXT -> {
                LongTextComplicationData.Builder(
                    text = PlainComplicationText.Builder("$previewTitle • $previewArtist").build(),
                    contentDescription = PlainComplicationText.Builder("Ember Audio Playback").build()
                ).setTitle(PlainComplicationText.Builder("▶ Playing").build()).build()
            }
            else -> null
        }
    }

    override suspend fun onComplicationRequest(request: ComplicationRequest): ComplicationData? {
        val info = WearPlaybackState.playbackInfo.value
        val titleText = if (info.title.isEmpty()) "No Track" else info.title
        val artistText = if (info.artist.isEmpty()) "Ember Audio" else info.artist
        val iconPrefix = if (info.isPlaying) "▶ " else "⏸ "

        val tapIntent = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        return when (request.complicationType) {
            ComplicationType.SHORT_TEXT -> {
                ShortTextComplicationData.Builder(
                    text = PlainComplicationText.Builder("$iconPrefix$titleText").build(),
                    contentDescription = PlainComplicationText.Builder("Ember Audio Playback").build()
                )
                    .setTitle(PlainComplicationText.Builder(artistText).build())
                    .setTapAction(tapIntent)
                    .build()
            }
            ComplicationType.LONG_TEXT -> {
                LongTextComplicationData.Builder(
                    text = PlainComplicationText.Builder("$titleText • $artistText").build(),
                    contentDescription = PlainComplicationText.Builder("Ember Audio Playback").build()
                )
                    .setTitle(PlainComplicationText.Builder(if (info.isPlaying) "▶ Playing" else "⏸ Paused").build())
                    .setTapAction(tapIntent)
                    .build()
            }
            else -> null
        }
    }
}
