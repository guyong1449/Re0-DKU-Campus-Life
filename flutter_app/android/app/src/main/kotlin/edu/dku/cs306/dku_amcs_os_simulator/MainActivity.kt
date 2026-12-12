package edu.dku.cs306.dku_amcs_os_simulator

import android.app.Activity
import android.content.Intent
import android.os.Build
import android.provider.DocumentsContract
import android.util.Log
import java.io.File
import java.util.concurrent.Executors
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterShellArgs
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val exportRequest = 3061
    private val importPortraitRequest = 3062
    private val batchExportRequest = 3063
    private val importPortraitBatchRequest = 3064
    private val importPortraitPackRequest = 3065
    private val maxPortraitPackBytes = 48L * 1024 * 1024
    private var pendingBatchExport: Pair<List<Pair<File, String>>, MethodChannel.Result>? = null
    private var pendingPortraitImport: MethodChannel.Result? = null
    private var pendingPortraitBatchImport: MethodChannel.Result? = null
    private var pendingPortraitPackImport: MethodChannel.Result? = null
    private var pendingExport: Pair<File, MethodChannel.Result>? = null
    private var bgmChannel: CampusBgmChannel? = null
    private val portraitExecutor = Executors.newSingleThreadExecutor()
    private val portraitDetector = lazy { CampusPortraitDetector(applicationContext) }
    private val saveDocuments = CampusSaveDocuments(this)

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
                if (call.method == "savePngBatch") {
                    if (pendingExport != null || pendingBatchExport != null) {
                        result.error("busy", "A save dialog is already open", null)
                        return@setMethodCallHandler
                    }
                    try {
                        @Suppress("UNCHECKED_CAST")
                        val rawFiles = requireNotNull(call.argument<List<Map<String, Any>>>("files"))
                        val allowedRoots = listOf(cacheDir.canonicalFile, codeCacheDir.canonicalFile)
                        val validated = rawFiles.map { entry ->
                            val file = File(requireNotNull(entry["path"] as? String)).canonicalFile
                            val exportDir = requireNotNull(file.parentFile)
                            require(file.isFile && file.name.endsWith(".png") && exportDir.name.startsWith("cs306-ending-batch-"))
                            require(exportDir.parentFile in allowedRoots)
                            val name = requireNotNull(entry["name"] as? String)
                            file to name
                        }
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE)
                        pendingBatchExport = validated to result
                        startActivityForResult(intent, batchExportRequest)
                    } catch (e: Exception) {
                        pendingBatchExport = null
                        result.error("save_batch_dialog", e.message, null)
                    }
                    return@setMethodCallHandler
                }
                if (call.method != "savePng" && call.method != "saveGif") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (pendingExport != null || pendingBatchExport != null) {
                    result.error("busy", "A save dialog is already open", null)
                    return@setMethodCallHandler
                }
                try {
                    val file = File(requireNotNull(call.argument<String>("path"))).canonicalFile
                    val exportDir = requireNotNull(file.parentFile)
                    val isGif = call.method == "saveGif"
                    val extension = if (isGif) "gif" else "png"
                    val isReplay = file.name == "replay.$extension" && exportDir.name.startsWith("cs306-replay-")
                    val isEnding = !isGif && file.name == "ending.png" && exportDir.name.startsWith("cs306-ending-")
                    require(file.isFile && (isReplay || isEnding))
                    require(exportDir.parentFile in listOf(cacheDir.canonicalFile, codeCacheDir.canonicalFile))
                    val name = requireNotNull(call.argument<String>("name"))
                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "image/$extension"
                        putExtra(Intent.EXTRA_TITLE, name)
                    }
                    pendingExport = file to result
                    startActivityForResult(intent, exportRequest)
                } catch (e: Exception) {
                    pendingExport = null
                    result.error("save_dialog", e.message, null)
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "edu.dku.cs306/portrait-import")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "analyzePortrait" -> {
                        val image = call.argument<ByteArray>("image")
                        val photo = call.argument<Boolean>("photo") ?: false
                        if (image == null || image.isEmpty() || portraitExecutor.isShutdown) {
                            result.success(null)
                        } else {
                            runCatching {
                                portraitExecutor.execute {
                                    val analyzed = runCatching {
                                        portraitDetector.value.analyze(image, photo)
                                    }.onFailure {
                                        Log.w("CampusPortrait", "Local portrait analysis was unavailable", it)
                                    }.getOrNull()
                                    runOnUiThread { result.success(analyzed) }
                                }
                            }.onFailure {
                                result.success(null)
                            }
                        }
                    }
                    "pickImage" -> {
                        if (pendingPortraitImport != null || pendingPortraitBatchImport != null) {
                            result.error("busy", "An image picker is already open", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = "image/*"
                            }
                            pendingPortraitImport = result
                            startActivityForResult(intent, importPortraitRequest)
                        } catch (e: Exception) {
                            pendingPortraitImport = null
                            result.error("pick_dialog", e.message, null)
                        }
                    }
                    "pickMultipleImages" -> {
                        if (pendingPortraitImport != null || pendingPortraitBatchImport != null) {
                            result.error("busy", "An image picker is already open", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = "image/*"
                                putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
                            }
                            pendingPortraitBatchImport = result
                            startActivityForResult(intent, importPortraitBatchRequest)
                        } catch (e: Exception) {
                            pendingPortraitBatchImport = null
                            result.error("pick_batch_dialog", e.message, null)
                        }
                    }
                    "pickPortraitPack" -> {
                        if (pendingPortraitPackImport != null) {
                            result.error("busy", "A portrait pack picker is already open", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = "*/*"
                            }
                            pendingPortraitPackImport = result
                            startActivityForResult(intent, importPortraitPackRequest)
                        } catch (e: Exception) {
                            pendingPortraitPackImport = null
                            result.error("pick_dialog", e.message, null)
                        }
                    }
                    "savePortraitPack" -> {
                        if (pendingExport != null || pendingBatchExport != null) {
                            result.error("busy", "A save dialog is already open", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val file = File(requireNotNull(call.argument<String>("path"))).canonicalFile
                            val parent = requireNotNull(file.parentFile)
                            require(parent.parentFile in listOf(cacheDir.canonicalFile, codeCacheDir.canonicalFile))
                            require(parent.name.startsWith("cs306-portrait-pack-"))
                            require(file.name == "portraits.campuspack" && file.isFile && file.length() in 1..maxPortraitPackBytes)
                            val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = "application/octet-stream"
                                putExtra(Intent.EXTRA_TITLE, call.argument<String>("name") ?: "portraits.campuspack")
                            }
                            pendingExport = file to result
                            startActivityForResult(intent, exportRequest)
                        } catch (e: Exception) {
                            pendingExport = null
                            result.error("save_dialog", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "edu.dku.cs306/storage")
            .setMethodCallHandler { call, result ->
                if (call.method == "exportBackup" || call.method == "importBackup") {
                    saveDocuments.open(call, result)
                } else if (call.method == "filesDirectory") {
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

    override fun onDestroy() {
        portraitExecutor.execute {
            if (portraitDetector.isInitialized()) portraitDetector.value.close()
        }
        portraitExecutor.shutdown()
        super.onDestroy()
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (saveDocuments.complete(requestCode, resultCode, data)) return
        if (requestCode == importPortraitPackRequest) {
            val result = pendingPortraitPackImport ?: return
            pendingPortraitPackImport = null
            val uri = data?.data
            if (resultCode != Activity.RESULT_OK || uri == null) {
                result.success(null)
                return
            }
            Thread {
                var temporary: File? = null
                try {
                    val file = File.createTempFile("portrait-import-", ".campuspack", cacheDir)
                    temporary = file
                    val input = contentResolver.openInputStream(uri)
                        ?: error("Could not open the selected portrait pack")
                    input.use { source ->
                        file.outputStream().use { target ->
                            val buffer = ByteArray(64 * 1024)
                            var total = 0L
                            while (true) {
                                val count = source.read(buffer)
                                if (count < 0) break
                                total += count
                                require(total <= maxPortraitPackBytes) { "The portrait pack is over 48 MB" }
                                target.write(buffer, 0, count)
                            }
                        }
                    }
                    runOnUiThread { result.success(file.absolutePath) }
                } catch (e: Exception) {
                    temporary?.delete()
                    runOnUiThread { result.error("pack_import_failed", e.message, null) }
                }
            }.start()
            return
        }
        if (requestCode == importPortraitRequest) {
            val result = pendingPortraitImport ?: return
            pendingPortraitImport = null
            if (resultCode != Activity.RESULT_OK) {
                result.success(null)
                return
            }
            val uri = data?.data
            if (uri == null) {
                result.success(null)
                return
            }
            Thread {
                try {
                    val mime = contentResolver.getType(uri) ?: "image/png"
                    val ext = when {
                        mime.contains("jpeg", ignoreCase = true) || mime.contains("jpg", ignoreCase = true) -> "jpg"
                        mime.contains("webp", ignoreCase = true) -> "webp"
                        else -> "png"
                    }
                    val dir = File(filesDir, "custom_portraits").apply { mkdirs() }
                    val dest = File(dir, "source_${System.currentTimeMillis()}.$ext")
                    val input = contentResolver.openInputStream(uri)
                        ?: error("Could not open the selected image")
                    input.use { src -> dest.outputStream().use { dst -> src.copyTo(dst) } }
                    runOnUiThread { result.success(dest.absolutePath) }
                } catch (e: Exception) {
                    runOnUiThread { result.error("import_failed", e.message, null) }
                }
            }.start()
            return
        }
        if (requestCode == importPortraitBatchRequest) {
            val result = pendingPortraitBatchImport ?: return
            pendingPortraitBatchImport = null
            if (resultCode != Activity.RESULT_OK) {
                result.success(emptyList<String>())
                return
            }
            val uris = mutableListOf<android.net.Uri>()
            val clip = data?.clipData
            if (clip != null && clip.itemCount > 0) {
                for (i in 0 until clip.itemCount) {
                    clip.getItemAt(i)?.uri?.let { uris.add(it) }
                }
            } else {
                data?.data?.let { uris.add(it) }
            }
            if (uris.isEmpty()) {
                result.success(emptyList<String>())
                return
            }
            Thread {
                try {
                    val dir = File(filesDir, "custom_portraits").apply { mkdirs() }
                    val paths = mutableListOf<String>()
                    val baseStamp = System.currentTimeMillis()
                    for ((index, uri) in uris.withIndex()) {
                        val mime = contentResolver.getType(uri) ?: "image/png"
                        val ext = when {
                            mime.contains("jpeg", ignoreCase = true) || mime.contains("jpg", ignoreCase = true) -> "jpg"
                            mime.contains("webp", ignoreCase = true) -> "webp"
                            else -> "png"
                        }
                        val dest = File(dir, "source_${baseStamp}_$index.$ext")
                        val input = contentResolver.openInputStream(uri) ?: continue
                        input.use { src -> dest.outputStream().use { dst -> src.copyTo(dst) } }
                        paths.add(dest.absolutePath)
                    }
                    runOnUiThread { result.success(paths) }
                } catch (e: Exception) {
                    runOnUiThread { result.error("import_batch_failed", e.message, null) }
                }
            }.start()
            return
        }
        if (requestCode == batchExportRequest) {
            val (files, result) = pendingBatchExport ?: return
            pendingBatchExport = null
            if (resultCode != Activity.RESULT_OK) {
                result.success(0)
                return
            }
            val treeUri = data?.data
            if (treeUri == null) {
                result.success(0)
                return
            }
            Thread {
                try {
                    val parentDocUri = DocumentsContract.buildDocumentUriUsingTree(
                        treeUri,
                        DocumentsContract.getTreeDocumentId(treeUri)
                    )
                    var savedCount = 0
                    for ((file, name) in files) {
                        val docUri = DocumentsContract.createDocument(
                            contentResolver,
                            parentDocUri,
                            "image/png",
                            name
                        ) ?: continue
                        contentResolver.openOutputStream(docUri, "wt")?.use { out ->
                            file.inputStream().use { it.copyTo(out) }
                        }
                        savedCount++
                    }
                    runOnUiThread { result.success(savedCount) }
                } catch (e: Exception) {
                    runOnUiThread { result.error("save_batch_failed", e.message, null) }
                }
            }.start()
            return
        }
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
