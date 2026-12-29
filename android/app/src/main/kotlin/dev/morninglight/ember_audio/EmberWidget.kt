// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

package dev.morninglight.ember_audio

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Color
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.File

/**
 * Home screen widget with title, artist, playback controls, progress, queue list, and background artwork.
 */
class EmberWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.ember_widget).apply {
                val title = widgetData.getString("title", "") ?: ""
                val artist = widgetData.getString("artist", "") ?: ""
                val isPlaying = widgetData.getBoolean("isPlaying", false)
                val artworkPath = widgetData.getString("artworkPath", "") ?: ""
                val positionMs = widgetData.getInt("positionMs", 0)
                val durationMs = widgetData.getInt("durationMs", 0)
                val isExplicit = widgetData.getBoolean("isExplicit", false)
                val isHighQuality = widgetData.getBoolean("isHighQuality", false)

                val onSurface = parseColor(widgetData.getString("themeOnSurface", "#FFF8FAFC"), Color.WHITE)
                val primary = parseColor(widgetData.getString("themePrimary", "#FF0D9488"), Color.CYAN)
                val background = parseColor(widgetData.getString("themeBackground", "#FF0F172A"), Color.BLACK)

                setInt(R.id.widget_root, "setBackgroundColor", background)

                // Background artwork (scaled down to avoid TransactionTooLargeException)
                var hasArtwork = false
                if (artworkPath.isNotEmpty()) {
                    try {
                        val file = File(artworkPath)
                        if (file.exists()) {
                            val bitmap = loadScaledBitmap(file.absolutePath, 400, 400)
                            if (bitmap != null) {
                                setImageViewBitmap(R.id.widget_background_image, bitmap)
                                hasArtwork = true
                            } else {
                                setImageViewResource(R.id.widget_background_image, 0)
                            }
                        } else {
                            setImageViewResource(R.id.widget_background_image, 0)
                        }
                    } catch (_: Exception) {
                        setImageViewResource(R.id.widget_background_image, 0)
                    }
                } else {
                    setImageViewResource(R.id.widget_background_image, 0)
                }
                setViewVisibility(R.id.widget_overlay, if (hasArtwork) View.VISIBLE else View.GONE)

                val secondaryTextColor = (onSurface and 0x00FFFFFF) or 0xB3000000.toInt() // 70% opacity
                val tertiaryTextColor = (onSurface and 0x00FFFFFF) or 0x80000000.toInt() // 50% opacity

                setTextViewText(R.id.widget_title, if (title.isEmpty()) "Ember" else title)
                setTextViewText(R.id.widget_artist, if (artist.isEmpty()) "—" else artist)
                setTextColor(R.id.widget_title, onSurface)
                setTextColor(R.id.widget_artist, secondaryTextColor)

                setViewVisibility(R.id.widget_explicit, if (isExplicit) View.VISIBLE else View.GONE)
                
                if (isHighQuality) {
                    setImageViewResource(R.id.widget_quality, R.drawable.ic_high_quality)
                } else {
                    setImageViewResource(R.id.widget_quality, R.drawable.ic_high_quality_off)
                }
                try {
                    setInt(R.id.widget_explicit, "setColorFilter", secondaryTextColor)
                    setInt(R.id.widget_quality, "setColorFilter", secondaryTextColor)
                } catch (_: Exception) {}

                // Playback progress
                val progress = if (durationMs > 0) (positionMs * 100 / durationMs) else 0
                setProgressBar(R.id.widget_progress, 100, progress, false)
                try {
                    val colorStateList = android.content.res.ColorStateList.valueOf(primary)
                    setColorStateList(R.id.widget_progress, "setProgressTintList", colorStateList)
                    val trackColor = (onSurface and 0x00FFFFFF) or 0x33000000 // 20% opacity of onSurface
                    setColorStateList(R.id.widget_progress, "setProgressBackgroundTintList", android.content.res.ColorStateList.valueOf(trackColor))
                } catch (_: Exception) {
                }
                
                setTextViewText(R.id.widget_position, formatTime(positionMs))
                setTextViewText(R.id.widget_duration, formatTime(durationMs))
                setTextColor(R.id.widget_position, tertiaryTextColor)
                setTextColor(R.id.widget_duration, tertiaryTextColor)

                // Skip, Play/Pause setup
                setImageViewResource(
                    R.id.widget_play_pause,
                    if (isPlaying) android.R.drawable.ic_media_pause else android.R.drawable.ic_media_play,
                )
                setInt(R.id.widget_play_pause, "setColorFilter", primary)
                setInt(R.id.widget_previous, "setColorFilter", primary)
                setInt(R.id.widget_next, "setColorFilter", primary)

                // Playback queue binding
                val queueLength = widgetData.getInt("queueLength", 0)
                
                // Color queue headers / empty state dynamically
                try {
                    setTextColor(R.id.widget_queue_header, secondaryTextColor)
                } catch (_: Exception) {}
                setTextColor(R.id.widget_queue_empty, tertiaryTextColor)

                if (queueLength == 0) {
                    setViewVisibility(R.id.widget_queue_empty, View.VISIBLE)
                    setViewVisibility(R.id.widget_queue_item_0, View.GONE)
                    setViewVisibility(R.id.widget_queue_item_1, View.GONE)
                    setViewVisibility(R.id.widget_queue_item_2, View.GONE)
                } else {
                    setViewVisibility(R.id.widget_queue_empty, View.GONE)
                    for (i in 0 until 3) {
                        val itemContainerId = when (i) {
                            0 -> R.id.widget_queue_item_0
                            1 -> R.id.widget_queue_item_1
                            2 -> R.id.widget_queue_item_2
                            else -> 0
                        }
                        if (i < queueLength) {
                            val qTitle = widgetData.getString("queue_${i}_title", "") ?: ""
                            val qArtist = widgetData.getString("queue_${i}_artist", "") ?: ""
                            val titleId = when (i) {
                                0 -> R.id.widget_queue_title_0
                                1 -> R.id.widget_queue_title_1
                                2 -> R.id.widget_queue_title_2
                                else -> 0
                            }
                            val artistId = when (i) {
                                0 -> R.id.widget_queue_artist_0
                                1 -> R.id.widget_queue_artist_1
                                2 -> R.id.widget_queue_artist_2
                                else -> 0
                            }
                            setTextViewText(titleId, qTitle)
                            setTextViewText(artistId, qArtist)
                            setTextColor(titleId, onSurface)
                            setTextColor(artistId, secondaryTextColor)
                            setViewVisibility(itemContainerId, View.VISIBLE)
                        } else {
                            setViewVisibility(itemContainerId, View.GONE)
                        }
                    }
                }

                // Intents
                val pendingIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                )
                setOnClickPendingIntent(R.id.widget_root, pendingIntent)

                setOnClickPendingIntent(
                    R.id.widget_play_pause,
                    HomeWidgetLaunchIntent.getActivity(
                        context,
                        MainActivity::class.java,
                        Uri.parse("emberaudio://playpause"),
                    ),
                )
                setOnClickPendingIntent(
                    R.id.widget_previous,
                    HomeWidgetLaunchIntent.getActivity(
                        context,
                        MainActivity::class.java,
                        Uri.parse("emberaudio://previous"),
                    ),
                )
                setOnClickPendingIntent(
                    R.id.widget_next,
                    HomeWidgetLaunchIntent.getActivity(
                        context,
                        MainActivity::class.java,
                        Uri.parse("emberaudio://next"),
                    ),
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    private fun parseColor(value: String?, fallback: Int): Int {
        if (value.isNullOrBlank()) {
            return fallback
        }
        return try {
            Color.parseColor(value)
        } catch (_: IllegalArgumentException) {
            fallback
        }
    }

    private fun formatTime(ms: Int): String {
        val totalSeconds = Math.max(0, ms / 1000)
        val hours = totalSeconds / 3600
        val minutes = (totalSeconds % 3600) / 60
        val seconds = totalSeconds % 60
        return if (hours > 0) {
            String.format("%d:%02d:%02d", hours, minutes, seconds)
        } else {
            String.format("%d:%02d", minutes, seconds)
        }
    }

    /**
     * Decodes and scales a bitmap to be memory-efficient for RemoteViews binder calls.
     */
    private fun loadScaledBitmap(filePath: String, reqWidth: Int, reqHeight: Int): Bitmap? {
        return try {
            val options = BitmapFactory.Options().apply {
                inJustDecodeBounds = true
            }
            BitmapFactory.decodeFile(filePath, options)

            options.inSampleSize = calculateInSampleSize(options, reqWidth, reqHeight)
            options.inJustDecodeBounds = false

            val decoded = BitmapFactory.decodeFile(filePath, options) ?: return null
            Bitmap.createScaledBitmap(decoded, reqWidth, reqHeight, true)
        } catch (_: Exception) {
            null
        }
    }

    private fun calculateInSampleSize(options: BitmapFactory.Options, reqWidth: Int, reqHeight: Int): Int {
        val height = options.outHeight
        val width = options.outWidth
        var inSampleSize = 1

        if (height > reqHeight || width > reqWidth) {
            val halfHeight = height / 2
            val halfWidth = width / 2
            while (halfHeight / inSampleSize >= reqHeight && halfWidth / inSampleSize >= reqWidth) {
                inSampleSize *= 2
            }
        }
        return inSampleSize
    }
}
