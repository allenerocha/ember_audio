// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

package dev.morninglight.ember_audio.presentation.theme

import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.wear.compose.material3.ColorScheme
import androidx.wear.compose.material3.MaterialTheme

val EmberOrange = Color(0xFFF97316)
val EmberRed = Color(0xFFEF4444)
val DarkBackground = Color(0xFF000000)
val DarkSurface = Color(0xFF0F172A)
val SurfaceContainer = Color(0xFF1E293B)
val TextPrimary = Color(0xFFFFFFFF)
val TextSecondary = Color(0xFF94A3B8)
val TextTertiary = Color(0xFF64748B)

val EmberWearColorScheme = ColorScheme(
    primary = EmberOrange,
    primaryDim = Color(0xFFEA580C),
    primaryContainer = Color(0xFF7C2D12),
    onPrimary = Color.White,
    onPrimaryContainer = Color(0xFFFFEDD5),
    secondary = EmberRed,
    secondaryDim = Color(0xFFDC2626),
    secondaryContainer = Color(0xFF7F1D1D),
    onSecondary = Color.White,
    onSecondaryContainer = Color(0xFFFEE2E2),
    background = DarkBackground,
    onBackground = TextPrimary,
    surfaceContainer = SurfaceContainer,
    surfaceContainerLow = DarkSurface,
    surfaceContainerHigh = Color(0xFF334155),
    onSurface = TextPrimary,
    onSurfaceVariant = TextSecondary,
    outline = Color(0xFF475569),
    outlineVariant = Color(0xFF334155),
)

@Composable
fun AndroidTheme(
    content: @Composable () -> Unit
) {
    MaterialTheme(
        colorScheme = EmberWearColorScheme,
        content = content
    )
}
