package edu.dku.cs306.dku_amcs_os_simulator

import android.app.Activity
import android.content.Intent
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

internal class CampusSaveDocuments(private val activity: Activity) {
    private data class Pending(
        val bytes: ByteArray?,
        val result: MethodChannel.Result
    )

    private val requestCode = 3064
    private val maxBytes = 32 * 1024 * 1024
    private var pending: Pending? = null

    fun open(call: MethodCall, result: MethodChannel.Result) {
        if (pending != null) {
            result.error("busy", "A save file picker is already open", null)
            return
        }
        try {
            val exporting = call.method == "exportBackup"
            val bytes = if (exporting) requireNotNull(call.argument<ByteArray>("bytes")) else null
            require(bytes == null || bytes.size <= maxBytes) { "The backup is too large" }
            val action = if (exporting) Intent.ACTION_CREATE_DOCUMENT else Intent.ACTION_OPEN_DOCUMENT
            val intent = Intent(action).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                // Some file providers label JSON as text or generic binary data.
                type = if (exporting) "application/json" else "*/*"
                if (exporting) putExtra(Intent.EXTRA_TITLE, call.argument<String>("name"))
            }
            pending = Pending(bytes, result)
            activity.startActivityForResult(intent, requestCode)
        } catch (e: Exception) {
            pending = null
            result.error("backup_picker", e.message, null)
        }
    }

    fun complete(code: Int, resultCode: Int, data: Intent?): Boolean {
        if (code != requestCode) return false
        val request = pending ?: return true
        pending = null
        if (resultCode != Activity.RESULT_OK) {
            request.result.success(null)
            return true
        }
        val uri = data?.data
        if (uri == null) {
            request.result.error("backup_document", "No file was selected", null)
            return true
        }
        Thread {
            try {
                val resolver = activity.contentResolver
                val bytes = request.bytes
                val value = if (bytes != null) {
                    val stream = resolver.openOutputStream(uri, "wt")
                        ?: error("Could not open the backup for writing")
                    stream.use { it.write(bytes) }
                    true
                } else {
                    val stream = resolver.openInputStream(uri)
                        ?: error("Could not open the backup for reading")
                    stream.use { input ->
                        val output = ByteArrayOutputStream()
                        val buffer = ByteArray(8192)
                        while (true) {
                            val count = input.read(buffer)
                            if (count == -1) break
                            require(output.size() + count <= maxBytes) { "The backup is too large" }
                            output.write(buffer, 0, count)
                        }
                        output.toByteArray()
                    }
                }
                activity.runOnUiThread { request.result.success(value) }
            } catch (e: Exception) {
                activity.runOnUiThread { request.result.error("backup_io", e.message, null) }
            }
        }.start()
        return true
    }
}
