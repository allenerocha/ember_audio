// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

package dev.morninglight.ember_audio.data

import android.content.ComponentName
import android.content.Context
import androidx.wear.tiles.TileService
import androidx.wear.watchface.complications.datasource.ComplicationDataSourceUpdateRequester
import com.google.android.gms.wearable.Wearable
import dev.morninglight.ember_audio.complication.MainComplicationService
import dev.morninglight.ember_audio.tile.MainTileService
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.tasks.await

object WearPlaybackState {
    private val _playbackInfo = MutableStateFlow(PlaybackInfo())
    val playbackInfo: StateFlow<PlaybackInfo> = _playbackInfo.asStateFlow()

    private val scope = CoroutineScope(Dispatchers.IO)

    fun updatePlayback(context: Context, info: PlaybackInfo) {
        _playbackInfo.value = info
        notifyTilesAndComplications(context)
    }

    fun sendCommand(context: Context, command: String) {
        scope.launch {
            try {
                val nodeClient = Wearable.getNodeClient(context)
                val nodes: List<com.google.android.gms.wearable.Node> = nodeClient.connectedNodes.await()
                val messageClient = Wearable.getMessageClient(context)
                val data = command.toByteArray(Charsets.UTF_8)
                for (node in nodes) {
                    messageClient.sendMessage(node.id, "/watch_command", data).await()
                }
            } catch (_: Exception) {
            }
        }
    }

    fun notifyTilesAndComplications(context: Context) {
        try {
            TileService.getUpdater(context).requestUpdate(MainTileService::class.java)
        } catch (_: Exception) {
        }
        try {
            val requester = ComplicationDataSourceUpdateRequester.create(
                context,
                ComponentName(context, MainComplicationService::class.java)
            )
            requester.requestUpdateAll()
        } catch (_: Exception) {
        }
    }
}
