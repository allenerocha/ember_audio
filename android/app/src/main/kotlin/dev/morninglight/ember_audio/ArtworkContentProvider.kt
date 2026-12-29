// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

package dev.morninglight.ember_audio

import android.content.ContentProvider
import android.content.ContentValues
import android.database.Cursor
import android.net.Uri
import android.os.ParcelFileDescriptor
import java.io.File
import java.io.FileNotFoundException

/**
 * Serves cached track, artist, and album artwork files across process boundaries
 * to Android Auto / MediaBrowser clients via secure, read-only content URIs.
 */
class ArtworkContentProvider : ContentProvider() {
    override fun onCreate(): Boolean = true

    override fun openFile(uri: Uri, mode: String): ParcelFileDescriptor? {
        if (mode != "r") {
            throw SecurityException("Write access denied")
        }
        val path = uri.path ?: throw FileNotFoundException("Missing path: $uri")
        val file = File(path)
        if (!file.exists() || !file.isFile) {
            throw FileNotFoundException("Artwork file not found: $path")
        }

        val canonical = file.canonicalPath
        val isAppStorage = context?.let { ctx ->
            canonical.startsWith(ctx.filesDir.canonicalPath) ||
            canonical.startsWith(ctx.cacheDir.canonicalPath) ||
            (ctx.getExternalFilesDir(null)?.canonicalPath?.let { canonical.startsWith(it) } == true)
        } ?: false

        val isStorageDir = canonical.startsWith("/storage/") ||
                           canonical.startsWith("/data/user/") ||
                           canonical.startsWith("/data/data/")

        if (!isAppStorage && !isStorageDir) {
            throw SecurityException("Access to path denied: $canonical")
        }

        return ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
    }

    override fun getType(uri: Uri): String? {
        val path = uri.path?.lowercase() ?: return null
        return when {
            path.endsWith(".jpg") || path.endsWith(".jpeg") -> "image/jpeg"
            path.endsWith(".png") -> "image/png"
            path.endsWith(".webp") -> "image/webp"
            else -> "image/*"
        }
    }

    override fun query(uri: Uri, projection: Array<String>?, selection: String?, selectionArgs: Array<String>?, sortOrder: String?): Cursor? = null
    override fun insert(uri: Uri, values: ContentValues?): Uri? = null
    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<String>?): Int = 0
    override fun update(uri: Uri, values: ContentValues?, selection: String?, selectionArgs: Array<String>?): Int = 0
}
