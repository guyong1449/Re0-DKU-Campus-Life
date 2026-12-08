package edu.dku.cs306.dku_amcs_os_simulator

import android.app.Activity
import android.content.Intent
import android.os.Build
import java.io.File
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterShellArgs
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val exportRequest = 3061
    private var pendingExport: Pair<File, MethodChannel.Result>? = null
    private var bgmChannel: CampusBgmChannel? = null

    override fun getFlutterShellArgs(): FlutterShellArgs =
        super.getFlutterShellArgs().apply {
            // Emulator EGL can stall while inspecting Impeller shaders.
            if (Build.HARDWARE == "ranchu" || Build.HARDWARE == "goldfish") {
                remove(FlutterShellArgs.ARG_ENABLE_IMPELLER)
                add(FlutterShellArgs.ARG_DISABLE_IMPELLER)
            }
        }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        bgmChannel = CampusBgmChannel(this, flutterEngine.dartExecutor.binaryMessenger) { asset ->
            FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(asset)
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "edu.dku.cs306/ending-export")
            .setMethodCallHandler { call, result ->
                if (call.method != "savePng") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (pendingExport != null) {
                    result.error("busy", "A save dialog is already open", null)
                    return@setMethodCallHandler
                }
                try {
                    val file = File(requireNotNull(call.argument<String>("path"))).canonicalFile
                    val exportDir = requireNotNull(file.parentFile)
                    require(file.isFile && file.name == "ending.png" && exportDir.name.startsWith("cs306-ending-"))
                    require(exportDir.parentFile in listOf(cacheDir.canonicalFile, codeCacheDir.canonicalFile))
                    val name = requireNotNull(call.argument<String>("name"))
                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "image/png"
                        putExtra(Intent.EXTRA_TITLE, name)
                    }
                    pendingExport = file to result
                    startActivityForResult(intent, exportRequest)
                } catch (e: Exception) {
                    pendingExport = null
                    result.error("save_dialog", e.message, null)
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "edu.dku.cs306/storage")
            .setMethodCallHandler { call, result ->
                if (call.method == "filesDirectory") {
                    result.success(filesDir.absolutePath)
                } else {
                    result.notImplemented()
                }
            }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        bgmChannel?.close()
        bgmChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != exportRequest) return
        val (file, result) = pendingExport ?: return
        pendingExport = null
        if (resultCode != Activity.RESULT_OK) {
            result.success(false)
            return
        }
        val uri = data?.data
        if (uri == null) {
            result.error("save_destination", "No document was selected", null)
            return
        }
        Thread {
            try {
                val stream = contentResolver.openOutputStream(uri, "wt")
                    ?: error("Could not open the document")
                stream.use { out -> file.inputStream().use { it.copyTo(out) } }
                runOnUiThread { result.success(true) }
            } catch (e: Exception) {
                runOnUiThread { result.error("save_failed", e.message, null) }
            }
        }.start()
    }
}
