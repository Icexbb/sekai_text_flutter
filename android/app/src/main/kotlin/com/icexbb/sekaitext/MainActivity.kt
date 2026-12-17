package com.icexbb.sekaitext

import android.content.Intent
import android.database.Cursor
import android.net.Uri
import android.os.Bundle
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.UUID

class MainActivity : FlutterActivity() {
    companion object {
        private const val FILE_INTENT_CHANNEL = "sekai_text/file_intents"
    }

    private val pendingFiles = mutableListOf<String>()
    private var fileIntentChannel: MethodChannel? = null

    // file_picker sends */* for custom extensions. DocumentsUI uses the
    // primary MIME type to split the extension before adding a duplicate suffix.
    override fun startActivityForResult(intent: Intent, requestCode: Int, options: Bundle?) {
        if (intent.action == Intent.ACTION_CREATE_DOCUMENT && intent.type == "*/*") {
            val extension = intent.getStringExtra(Intent.EXTRA_TITLE)
                ?.substringAfterLast('.')?.lowercase()
            when (extension) {
                "txt" -> intent.type = "text/plain"
                "json" -> intent.type = "application/json"
            }
        }
        super.startActivityForResult(intent, requestCode, options)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        fileIntentChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            FILE_INTENT_CHANNEL,
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                if (call.method != "getPendingFiles") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val files = synchronized(pendingFiles) {
                    pendingFiles.toList().also { pendingFiles.clear() }
                }
                result.success(files)
            }
        }
        handleIncomingIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIncomingIntent(intent)
    }

    private fun handleIncomingIntent(intent: Intent?) {
        if (intent == null) return
        when (intent.action) {
            Intent.ACTION_VIEW -> incomingUris(intent).forEach(::copyIncomingFile)
            Intent.ACTION_SEND,
            Intent.ACTION_SEND_MULTIPLE -> {
                val uris = incomingUris(intent)
                if (uris.isNotEmpty()) {
                    uris.forEach(::copyIncomingFile)
                } else {
                    incomingText(intent)?.let(::copyIncomingText)
                }
            }
        }
    }

    private fun incomingUris(intent: Intent): List<Uri> {
        val uris = LinkedHashSet<Uri>()
        intent.data?.let(uris::add)
        intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)?.let(uris::add)
        intent.getParcelableArrayListExtra<Uri>(Intent.EXTRA_STREAM)
            ?.forEach(uris::add)
        val clipData = intent.clipData
        if (clipData != null) {
            for (index in 0 until clipData.itemCount) {
                clipData.getItemAt(index).uri?.let(uris::add)
            }
        }
        return uris.toList()
    }

    private fun incomingText(intent: Intent): String? =
        intent.extras?.get(Intent.EXTRA_TEXT)?.toString()

    private fun copyIncomingText(text: String) {
        val directory = File(cacheDir, "incoming")
        if (!directory.exists() && !directory.mkdirs()) return
        val targetDirectory = File(directory, UUID.randomUUID().toString())
        if (!targetDirectory.mkdirs()) return
        val target = File(targetDirectory, "incoming.txt")
        try {
            target.writeText(text, Charsets.UTF_8)
        } catch (_: Exception) {
            targetDirectory.deleteRecursively()
            return
        }

        deliverIncomingFile(target)
    }

    private fun copyIncomingFile(uri: Uri) {
        val sourceName = queryDisplayName(uri)
        val safeName = sanitizeFileName(sourceName)
        val directory = File(cacheDir, "incoming")
        if (!directory.exists() && !directory.mkdirs()) return
        val targetDirectory = File(directory, UUID.randomUUID().toString())
        if (!targetDirectory.mkdirs()) return
        val target = File(targetDirectory, safeName)
        try {
            val input = contentResolver.openInputStream(uri)
                ?: throw IllegalStateException(getString(R.string.sekai_read_external_file_failed))
            input.use { source ->
                FileOutputStream(target).use { destination ->
                    source.copyTo(destination)
                }
            }
        } catch (_: Exception) {
            targetDirectory.deleteRecursively()
            return
        }

        deliverIncomingFile(target)
    }

    private fun deliverIncomingFile(file: File) {
        synchronized(pendingFiles) {
            pendingFiles.add(file.absolutePath)
        }
        fileIntentChannel?.invokeMethod("fileOpened", file.absolutePath)
    }

    private fun queryDisplayName(uri: Uri): String {
        var cursor: Cursor? = null
        return try {
            cursor = contentResolver.query(
                uri,
                arrayOf(OpenableColumns.DISPLAY_NAME),
                null,
                null,
                null,
            )
            if (cursor != null && cursor.moveToFirst()) {
                cursor.getString(0) ?: "incoming.txt"
            } else {
                uri.lastPathSegment ?: "incoming.txt"
            }
        } catch (_: Exception) {
            "incoming.txt"
        } finally {
            cursor?.close()
        }
    }

    private fun sanitizeFileName(value: String): String {
        val name = value.trim().replace(Regex("[^A-Za-z0-9._-]"), "_")
        return if (name.isEmpty() || name == "." || name == "..") {
            "incoming.txt"
        } else {
            name
        }
    }
}
