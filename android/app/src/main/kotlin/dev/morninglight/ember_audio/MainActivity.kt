// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

package dev.morninglight.ember_audio

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.os.Build
import android.os.Bundle
import android.os.StatFs
import android.provider.MediaStore
import android.provider.Settings
import android.view.WindowManager
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

import com.google.android.gms.wearable.MessageClient
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable

/**
 * Host activity that keeps the audio service bound across configuration changes
 * and handles voice intent requests from Google Assistant and watch integration.
 */
class MainActivity : AudioServiceActivity(), MessageClient.OnMessageReceivedListener {
    private var methodChannel: MethodChannel? = null
    private var notificationChannel: MethodChannel? = null
    private var watchChannel: MethodChannel? = null
    private var audioRoutingChannel: MethodChannel? = null
    private var keepAliveChannel: MethodChannel? = null
    private var pendingIntent: Intent? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        notificationChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, NOTIFICATION_CHANNEL)
        watchChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WATCH_CHANNEL)
        audioRoutingChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AUDIO_ROUTING_CHANNEL)
        keepAliveChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, KEEP_ALIVE_CHANNEL)

        keepAliveChannel?.setMethodCallHandler { call, result ->
            if (call.method == "setKeepScreenOn") {
                val enabled = (call.arguments as? Boolean) ?: false
                runOnUiThread {
                    if (enabled) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    }
                }
                result.success(true)
            } else {
                result.notImplemented()
            }
        }

        val downloadActivityChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DOWNLOAD_ACTIVITY_CHANNEL)
        downloadActivityChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "start", "update", "stop" -> result.success(true)
                else -> result.notImplemented()
            }
        }

        val storageChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, STORAGE_CHANNEL)
        storageChannel.setMethodCallHandler { call, result ->
            if (call.method == "getAvailableSpaceBytes") {
                try {
                    val pathArg = call.argument<String>("path")
                    var targetDir = if (!pathArg.isNullOrEmpty()) File(pathArg) else filesDir
                    while (!targetDir.exists() && targetDir.parentFile != null) {
                        targetDir = targetDir.parentFile!!
                    }
                    val statFs = StatFs(targetDir.absolutePath)
                    result.success(statFs.availableBytes)
                } catch (_: Exception) {
                    try {
                        result.success(filesDir.usableSpace)
                    } catch (_: Exception) {
                        result.success(null)
                    }
                }
            } else {
                result.notImplemented()
            }
        }

        audioRoutingChannel?.setMethodCallHandler { call, result ->
            if (call.method == "showRoutePicker") {
                try {
                    // Open system media sound settings or bluetooth settings
                    val intent = Intent(Settings.ACTION_SOUND_SETTINGS).apply {
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK
                    }
                    startActivity(intent)
                    result.success(true)
                } catch (e: Exception) {
                    try {
                        val fallback = Intent(Settings.ACTION_BLUETOOTH_SETTINGS).apply {
                            flags = Intent.FLAG_ACTIVITY_NEW_TASK
                        }
                        startActivity(fallback)
                        result.success(true)
                    } catch (e2: Exception) {
                        result.success(false)
                    }
                }
            } else {
                result.notImplemented()
            }
        }

        notificationChannel?.setMethodCallHandler { call, result ->
            if (call.method == "showNotification") {
                val title = call.argument<String>("title") ?: ""
                val body = call.argument<String>("body") ?: ""
                val imagePath = call.argument<String>("imagePath")
                showLocalNotification(title, body, imagePath)
                result.success(true)
            } else {
                result.notImplemented()
            }
        }

        watchChannel?.setMethodCallHandler { call, result ->
            if (call.method == "updatePlayback") {
                val jsonString = call.arguments as? String
                if (jsonString != null) {
                    syncPlaybackToWear(jsonString)
                    result.success(true)
                } else {
                    result.success(false)
                }
            } else {
                result.notImplemented()
            }
        }

        Wearable.getMessageClient(this).addListener(this)

        pendingIntent?.let { intent ->
            handleVoiceIntent(intent)
            pendingIntent = null
        }
    }

    private fun syncPlaybackToWear(jsonString: String) {
        try {
            val putDataReq = PutDataMapRequest.create("/playback_info").apply {
                dataMap.putString("json", jsonString)
                dataMap.putLong("timestamp", System.currentTimeMillis())
            }.asPutDataRequest().setUrgent()

            Wearable.getDataClient(this).putDataItem(putDataReq)
        } catch (_: Exception) {
        }
    }

    override fun onMessageReceived(messageEvent: com.google.android.gms.wearable.MessageEvent) {
        if (messageEvent.path == "/watch_command") {
            val command = String(messageEvent.data, Charsets.UTF_8)
            runOnUiThread {
                watchChannel?.invokeMethod(command, null)
            }
        }
    }

    override fun onDestroy() {
        Wearable.getMessageClient(this).removeListener(this)
        super.onDestroy()
    }

    private fun showLocalNotification(title: String, body: String, imagePath: String?) {
        val channelId = "ember_rss_notifications"
        val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId,
                "RSS Feed Updates",
                NotificationManager.IMPORTANCE_DEFAULT
            ).apply {
                description = "Notifications for new podcast episodes."
            }
            notificationManager.createNotificationChannel(channel)
        }

        val builder = NotificationCompat.Builder(this, channelId)
            .setContentTitle(title)
            .setContentText(body)
            .setSmallIcon(R.mipmap.launcher_icon)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)

        if (!imagePath.isNullOrEmpty()) {
            val file = File(imagePath)
            if (file.exists()) {
                val bitmap = BitmapFactory.decodeFile(file.absolutePath)
                if (bitmap != null) {
                    builder.setLargeIcon(bitmap)
                    builder.setStyle(
                        NotificationCompat.BigPictureStyle()
                            .bigPicture(bitmap)
                            .setSummaryText(body)
                    )
                }
            }
        }

        try {
            val notificationId = (System.currentTimeMillis() % 100000).toInt()
            NotificationManagerCompat.from(this).notify(notificationId, builder.build())
        } catch (_: SecurityException) {
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        intent?.let { handleVoiceIntent(it) }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleVoiceIntent(intent)
    }

    private fun handleVoiceIntent(intent: Intent) {
        if (MediaStore.INTENT_ACTION_MEDIA_PLAY_FROM_SEARCH == intent.action) {
            val query = intent.getStringExtra(android.app.SearchManager.QUERY) ?: ""
            val focus = intent.getStringExtra(MediaStore.EXTRA_MEDIA_FOCUS) ?: ""
            val artist = intent.getStringExtra(MediaStore.EXTRA_MEDIA_ARTIST) ?: ""
            val album = intent.getStringExtra(MediaStore.EXTRA_MEDIA_ALBUM) ?: ""
            val playlist = intent.getStringExtra("android.intent.extra.playlist") ?: ""
            val title = intent.getStringExtra(MediaStore.EXTRA_MEDIA_TITLE) ?: ""

            val args = mapOf(
                "query" to query,
                "mediaType" to focus,
                "artist" to artist,
                "album" to album,
                "playlist" to playlist,
                "title" to title
            )

            if (methodChannel != null) {
                methodChannel?.invokeMethod("playFromSearch", args)
            } else {
                pendingIntent = intent
            }
        }
    }

    companion object {
        private const val CHANNEL = "com.emberaudio.ember/assistant"
        private const val NOTIFICATION_CHANNEL = "com.emberaudio.ember/notifications"
        private const val WATCH_CHANNEL = "com.emberaudio/watch"
        private const val AUDIO_ROUTING_CHANNEL = "com.emberaudio.ember/audio_routing"
        private const val DOWNLOAD_ACTIVITY_CHANNEL = "com.emberaudio.ember/download_activity"
        private const val KEEP_ALIVE_CHANNEL = "com.emberaudio.ember/keep_alive"
        private const val STORAGE_CHANNEL = "com.emberaudio.ember/storage"
    }
}

