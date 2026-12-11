package edu.dku.cs306.dku_amcs_os_simulator

import ai.onnxruntime.OnnxTensor
import ai.onnxruntime.OrtEnvironment
import ai.onnxruntime.OrtSession
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.util.Log
import com.google.mediapipe.framework.image.BitmapImageBuilder
import com.google.mediapipe.framework.image.ByteBufferExtractor
import com.google.mediapipe.tasks.components.containers.NormalizedLandmark
import com.google.mediapipe.tasks.core.BaseOptions
import com.google.mediapipe.tasks.vision.facelandmarker.FaceLandmarker
import com.google.mediapipe.tasks.vision.imagesegmenter.ImageSegmenter
import java.nio.FloatBuffer
import kotlin.math.abs
import kotlin.math.exp
import kotlin.math.hypot
import kotlin.math.roundToInt

/** Runs on the portrait executor. No image leaves the device. */
internal class CampusPortraitDetector(private val context: Context) : AutoCloseable {
    private val faces = lazy {
        FaceLandmarker.createFromOptions(
            context,
            FaceLandmarker.FaceLandmarkerOptions.builder()
                .setBaseOptions(BaseOptions.builder()
                    .setModelAssetPath("portrait_cv/face_landmarker.task").build())
                .setNumFaces(3)
                .build()
        )
    }
    private fun segmenter(asset: String) =
        ImageSegmenter.createFromOptions(
            context,
            ImageSegmenter.ImageSegmenterOptions.builder()
                .setBaseOptions(BaseOptions.builder()
                    .setModelAssetPath("portrait_cv/$asset").build())
                .setOutputCategoryMask(true)
                .setOutputConfidenceMasks(false)
                .build()
        )
    private val hair = lazy { segmenter("hair_segmenter.tflite") }
    private val person = lazy { segmenter("selfie_multiclass_256x256.tflite") }
    private val anime = lazy { session("anime-face-n.onnx") }
    private val animeEyes = lazy { session("anime-eye-n.onnx") }
    private val glasses = lazy { session("eyeglasses-small.onnx") }
    private val env by lazy { OrtEnvironment.getEnvironment() }

    fun analyze(encoded: ByteArray, photo: Boolean): Map<String, Any>? {
        val image = BitmapFactory.decodeByteArray(encoded, 0, encoded.size) ?: return null
        try {
            return if (photo) readPhoto(image) else readIllustration(image)
        } finally {
            image.recycle()
        }
    }

    private fun session(name: String): OrtSession {
        val model = context.assets.open("portrait_cv/$name").use { it.readBytes() }
        return OrtSession.SessionOptions().use {
            it.setIntraOpNumThreads(2)
            it.setInterOpNumThreads(1)
            env.createSession(model, it)
        }
    }

    private fun readPhoto(image: Bitmap): Map<String, Any>? {
        // MPImage owns its bitmap. Keep the source alive for sampling.
        val landmarks = BitmapImageBuilder(image.copy(Bitmap.Config.ARGB_8888, false)).build().use {
            faces.value.detect(it).faceLandmarks()
        }
        val main = landmarks.mapNotNull { points ->
            val box = landmarkBounds(points, image.width, image.height)
            if (box.width() < 16 || box.height() < 16) null else points to box
        }.maxByOrNull { (_, box) ->
            val offset = box.centerX() / image.width - .5f
            box.width() * box.height() / (1 + 6 * offset * offset)
        } ?: return null
        val (points, face) = main
        val data = linkedMapOf<String, Any>("face" to normalized(face, image))
        val radius = (face.width() * .03).roundToInt().coerceAtLeast(2)
        val cheeks = listOf(intArrayOf(117, 123, 205), intArrayOf(346, 352, 425)).map { side ->
            buildList {
                for (i in side) {
                    val pt = points[i]
                    val x = (pt.x() * image.width).roundToInt()
                    val y = (pt.y() * image.height).roundToInt()
                    for (cy in (y - radius).coerceAtLeast(0) until (y + radius).coerceAtMost(image.height)) {
                        for (cx in (x - radius).coerceAtLeast(0) until (x + radius).coerceAtMost(image.width)) {
                            val color = image.getPixel(cx, cy)
                            if (maxOf(Color.red(color), Color.green(color), Color.blue(color)) < 245) {
                                add(color)
                            }
                        }
                    }
                }
            }
        }
        medianColor(cheeks.flatten())?.let { data["skin"] = it.toLong() and 0xffffffffL }
        val cheekColors = cheeks.mapNotNull { pixels ->
            if (pixels.size >= 3 * radius * radius) medianColor(pixels) else null
        }
        if (cheekColors.size == 2) {
            data["cheeks"] = cheekColors.map { it.toLong() and 0xffffffffL }
        }
        data.putAll(faceLighting(image, face, points, cheeks, radius))
        facialHair(image, face, points, cheeks, radius)?.let { data["facialHair"] = it }
        photoIris(image, points)?.let { data["iris"] = it.toLong() and 0xffffffffL }
        runCatching { hairFeatures(image, face, points) }.onFailure {
            Log.w("CampusPortrait", "Hair features were unavailable", it)
        }.getOrNull()?.let { data.putAll(it) }
        runCatching { clothingColor(image, face) }.onFailure {
            Log.w("CampusPortrait", "Clothing color was unavailable", it)
        }.getOrNull()?.let { data["clothesColor"] = it.toLong() and 0xffffffffL }
        runCatching {
            val head = patch(image, face, .45f, .60f, .38f)
            try { glassesProbability(head) } finally { head.recycle() }
        }.onFailure {
            Log.w("CampusPortrait", "Eyeglasses features were unavailable", it)
        }.getOrNull()?.let { probability ->
            if (probability >= .75 || probability <= .25) data["glasses"] = probability >= .75
        }
        return data
    }

    private fun luma(color: Int): Double =
        (.2126 * Color.red(color) + .7152 * Color.green(color) + .0722 * Color.blue(color)) / 255

    private fun skinPatch(image: Bitmap, x: Float, y: Float, radius: Int): List<Int> = buildList {
        val cx = (x * image.width).roundToInt()
        val cy = (y * image.height).roundToInt()
        for (yy in (cy - radius).coerceAtLeast(0) until (cy + radius).coerceAtMost(image.height)) {
            for (xx in (cx - radius).coerceAtLeast(0) until (cx + radius).coerceAtMost(image.width)) {
                val color = image.getPixel(xx, yy)
                if (Color.alpha(color) >= 240) add(color)
            }
        }
    }

    private fun faceLighting(
        image: Bitmap, face: RectF, points: List<NormalizedLandmark>,
        cheeks: List<List<Int>>, radius: Int,
    ): Map<String, Any> {
        fun diffuse(samples: List<Int>): Int? {
            val usable = samples.filter {
                Color.alpha(it) >= 240 && maxOf(Color.red(it), Color.green(it), Color.blue(it)) < 246
            }.sortedBy(::luma)
            if (usable.size < 2 * radius * radius) return null
            val low = usable[usable.size / 5]
            val high = usable[usable.size * 4 / 5]
            if (luma(high) - luma(low) > .25 || luma(high) < .08) return null
            return medianColor(usable.subList(usable.size / 5, usable.size * 4 / 5))
        }

        val foreheadX = (points[10].x() + points[9].x()) / 2
        val foreheadY = points[10].y() * .56f + points[9].y() * .44f
        val forehead = diffuse(skinPatch(image, foreheadX, foreheadY, radius))
        val skinReferences = buildMap<String, Any> {
            if (forehead != null) put("foreheadSkin", forehead.toLong() and 0xffffffffL)
        }
        val uncertain = skinReferences + ("faceLighting" to "unknown")
        val left = diffuse(cheeks[0]) ?: return uncertain
        val right = diffuse(cheeks[1]) ?: return uncertain
        val leftY = luma(left)
        val rightY = luma(right)
        val bright = maxOf(leftY, rightY)
        val shade = minOf(leftY, rightY)
        val noseX = points[1].x() * image.width
        val facingCamera = abs(noseX - face.centerX()) < face.width() * .14f
        val rim = listOf(234, 454).map { edge ->
            diffuse(skinPatch(image, points[edge].x(), points[edge].y(), radius))
        }
        val surrounding = listOf(-.75f, .75f).mapNotNull { offset ->
            medianColor(skinPatch(
                image, (face.centerX() + face.width() * offset) / image.width,
                face.centerY() / image.height, radius * 2,
            ))?.let(::luma)
        }
        fun picked(lighting: String, color: Int, region: String) = skinReferences + mapOf(
            "faceLighting" to lighting, "litSkin" to (color.toLong() and 0xffffffffL),
            "skinRegion" to region,
        )

        // A light background alone is common in headshots. Require a rim on the face.
        val backlit = facingCamera && surrounding.size == 2 &&
            surrounding.min() - bright > .28 &&
            (rim[0]?.let(::luma) ?: 0.0) - leftY > .13 &&
            (rim[1]?.let(::luma) ?: 0.0) - rightY > .13
        if (backlit) {
            if (forehead != null && luma(forehead) in (bright + .04)..(bright + .16)) {
                return picked("back", forehead, "forehead")
            }
            return skinReferences + ("faceLighting" to "back")
        }
        if (facingCamera && bright - shade >= .075 && bright >= shade * 1.20 && bright <= .86) {
            return if (leftY >= rightY) picked("side", left, "leftCheek")
                else picked("side", right, "rightCheek")
        }
        if (!facingCamera || bright - shade > .052) return uncertain

        val faceSamples = listOf(left, right) + listOfNotNull(forehead?.takeIf {
            luma(it) in (shade - .045)..(bright + .065) &&
                abs((Color.red(it) - Color.green(it)) - (Color.red(left) - Color.green(left))) <= 21
        })
        return picked("front", medianColor(faceSamples)!!, "face")
    }

    private fun facialHair(
        image: Bitmap, face: RectF, points: List<NormalizedLandmark>,
        cheeks: List<List<Int>>, radius: Int,
    ): String? {
        if (face.width() < 48 || abs(points[1].x() * image.width - face.centerX()) > face.width() * .12f) {
            return null
        }
        val cheeksY = cheeks.map { medianColor(it)?.let(::luma) ?: return null }
        if (cheeksY.min() < .17) return null

        fun between(first: Int, second: Int, progress: Float): List<Int> {
            val a = points[first]
            val b = points[second]
            return skinPatch(
                image, a.x() + (b.x() - a.x()) * progress,
                a.y() + (b.y() - a.y()) * progress, radius,
            )
        }

        fun lowerHair(samples: List<Int>, reference: Double): Boolean {
            if (samples.size < 2 * radius * radius) return false
            val dark = minOf(reference * .70, reference - .115)
            return samples.count { luma(it) < dark } >= samples.size * .66
        }

        val leftJaw = lowerHair(between(136, 201, .62f), cheeksY[0])
        val rightJaw = lowerHair(between(365, 421, .62f), cheeksY[1])
        val chin = lowerHair(between(17, 152, .62f), cheeksY.average())
        val mustache = lowerHair(between(2, 40, .66f), cheeksY[0]) &&
            lowerHair(between(2, 270, .66f), cheeksY[1])
        val beard = leftJaw && rightJaw && chin
        return when {
            beard && mustache -> "fullBeard"
            beard -> "shortBeard"
            mustache && (leftJaw || rightJaw || chin) -> "mustache"
            else -> null
        }
    }

    private fun landmarkBounds(points: List<NormalizedLandmark>, width: Int, height: Int): RectF {
        if (points.isEmpty()) return RectF()
        val xs = points.map { it.x() }.sorted()
        val ys = points.map { it.y() }.sorted()
        return RectF(
            quantile(xs, .01) * width, quantile(ys, .01) * height,
            quantile(xs, .99) * width, quantile(ys, .99) * height,
        )
    }

    private fun clothingColor(image: Bitmap, face: RectF): Int? {
        val box = expanded(image, face, 1.23f, .50f, 2f)
        val torso = crop(image, box)
        try {
            val segmented = BitmapImageBuilder(torso.copy(Bitmap.Config.ARGB_8888, false)).build().use {
                person.value.segment(it).categoryMask().orElse(null)
            } ?: return null
            segmented.use { mask ->
                val bytes = ByteBufferExtractor.extract(mask)
                val all = ArrayList<Int>()
                val shoulders = ArrayList<Int>()
                for (y in 0 until mask.height step 4) {
                    val py = box.top + box.height() * y / mask.height
                    for (x in 0 until mask.width step 4) {
                        if (bytes.get(y * mask.width + x).toInt() != 4) continue
                        val px = box.left + box.width() * x / mask.width
                        val color = torso.getPixel(x * torso.width / mask.width, y * torso.height / mask.height)
                        all.add(color)
                        if (py > face.bottom + .05f * face.height() &&
                            abs(px - face.centerX()) > .24f * face.width()) {
                            shoulders.add(color)
                        }
                    }
                }
                return medianColor(if (shoulders.size >= 20) shoulders else all)
            }
        } finally {
            torso.recycle()
        }
    }

    private fun hairFeatures(
        image: Bitmap,
        face: RectF,
        landmarks: List<NormalizedLandmark>? = null,
    ): Map<String, Any>? {
        val box = expanded(image, face, .9f, .72f, 1.15f)
        val subject = crop(image, box)
        try {
            val inference = if (landmarks != null) {
                subject.copy(Bitmap.Config.ARGB_8888, false)
            } else {
                Bitmap.createBitmap(subject.width, subject.height, Bitmap.Config.ARGB_8888).apply {
                    Canvas(this).apply {
                        drawColor(Color.rgb(244, 237, 230))
                        drawBitmap(subject, 0f, 0f, null)
                    }
                }
            }
            val segmented = BitmapImageBuilder(inference).build().use {
                hair.value.segment(it).categoryMask().orElse(null)
            } ?: return null
            segmented.use { mask ->
                val bytes = ByteBufferExtractor.extract(mask)
                val rows = ArrayList<Float>()
                val columns = ArrayList<Float>()
                val colors = ArrayList<Int>()
                val leftEnds = ArrayList<Float>()
                val rightEnds = ArrayList<Float>()
                var lowerLeft = 0
                var lowerRight = 0
                val brow = landmarks?.let { points ->
                    listOf(70, 107, 336, 300)
                        .map { points[it].y() * image.height }.average().toFloat()
                }
                for (y in 0 until mask.height step 3) {
                    for (x in 0 until mask.width step 3) {
                        if (bytes.get(y * mask.width + x).toInt() != 1) continue
                        val px = box.left + x.toFloat() / mask.width * box.width()
                        val py = box.top + y.toFloat() / mask.height * box.height()
                        // Beard patches and eyewear are inside the central face band.
                        if (brow != null && py > brow &&
                            px in (face.left + .17f * face.width())..(face.right - .17f * face.width())) continue
                        val color = subject.getPixel(
                            (x * subject.width / mask.width).coerceAtMost(subject.width - 1),
                            (y * subject.height / mask.height).coerceAtMost(subject.height - 1),
                        )
                        if (Color.alpha(color) < 160) continue
                        val height = (py - face.bottom) / face.height()
                        val side = (px - face.centerX()) / face.width()
                        rows.add(height)
                        columns.add(side)
                        val sideBand = if (landmarks == null) .16f else .30f
                        if (side < -sideBand) leftEnds.add(height)
                        if (side > sideBand) rightEnds.add(height)
                        if (py > face.bottom + .12f * face.height()) {
                            if (px < face.centerX()) lowerLeft++ else lowerRight++
                        }
                        colors.add(color)
                    }
                }
                if (rows.size < 30) return null
                rows.sort()
                columns.sort()
                val lower = (lowerLeft + lowerRight).toDouble() / rows.size
                val crown = quantile(rows, .07)
                val ends = quantile(rows, .93)
                val width = quantile(columns, .9) - quantile(columns, .1)
                val fill = quantile(rows, .75) - quantile(rows, .25)
                val style = if (landmarks == null) {
                    leftEnds.sort()
                    rightEnds.sort()
                    val asymmetry = if (leftEnds.size >= 10 && rightEnds.size >= 10) {
                        abs(quantile(leftEnds, .8) - quantile(rightEnds, .8))
                    } else 1f
                    when {
                        width < .76 || asymmetry > .5 -> "sideBob"
                        ends > .34 -> "waves"
                        ends > -.14 && width > 1.02 -> "straightLong"
                        ends > -.14 -> "sideLock"
                        asymmetry > .10 -> "asymBob"
                        ends > -.48 -> "sideBob"
                        else -> "slightPart"
                    }
                } else when {
                    lower > .18 && ends > .40 -> if (
                        minOf(lowerLeft, lowerRight) * 2 >= maxOf(lowerLeft, lowerRight)
                    ) "waves" else "sideLock"
                    width > 1.17 && ends > -.62 -> "curtainBob"
                    ends > -.12 && width > 1.04 -> "tuckedBob"
                    width > 1.10 && crown < -1.43 -> "longSweep"
                    crown < -1.47 || (width < .94 && ends > -.40) -> "brushedUp"
                    width < 1.01 && fill < .24 && crown < -1.38 -> "crewCut"
                    width < 1.04 && crown >= -1.4 && ends < -.80 -> "closeCrop"
                    else -> "slightPart"
                }
                return buildMap {
                    put("hair", sampleColor(colors, if (landmarks == null) .58 else .50)!!.toLong() and 0xffffffffL)
                    put("hairStyle", style)
                    if (landmarks != null) {
                        // Look for a continuous mass outside the cheeks around or below the jaw.
                        val bilateral = listOf(leftEnds, rightEnds).all { side ->
                            side.count { it > -.42f } >= maxOf(5.0, rows.size * .045)
                        }
                        val unilateral = listOf(leftEnds, rightEnds).any { side ->
                            side.count { it > -.20f } >= maxOf(8.0, rows.size * .12)
                        }
                        put("hasExtendedHair", lower > .18 && ends > .40 || bilateral || unilateral)
                    }
                }
            }
        } finally {
            subject.recycle()
        }
    }

    private fun photoIris(image: Bitmap, points: List<NormalizedLandmark>): Int? {
        if (points.size < 478) return null

        fun sample(centerIndex: Int, upperLid: Int, lowerLid: Int): Int? {
            val center = points[centerIndex]
            val x = center.x() * image.width
            val y = center.y() * image.height
            val radii = (centerIndex + 1..centerIndex + 4).map { index ->
                val ring = points[index]
                hypot((ring.x() - center.x()) * image.width,
                    (ring.y() - center.y()) * image.height)
            }.sorted()
            val radius = (radii[1] + radii[2]) * .5f
            val lidHeight = abs(points[upperLid].y() - points[lowerLid].y()) * image.height
            if (!radius.isFinite() || radius < 2.6f || lidHeight < radius * 1.35f ||
                radius > image.width * .06f) return null
            val extent = (radius * .76f).roundToInt()
            val pixels = ArrayList<Int>()
            for (row in (y.roundToInt() - extent).coerceAtLeast(0)..
                (y.roundToInt() + extent).coerceAtMost(image.height - 1)) {
                for (column in (x.roundToInt() - extent).coerceAtLeast(0)..
                    (x.roundToInt() + extent).coerceAtMost(image.width - 1)) {
                    val distance = hypot(column + .5f - x, row + .5f - y)
                    if (distance < radius * .32f || distance > radius * .76f) continue
                    val color = image.getPixel(column, row)
                    val red = Color.red(color)
                    val green = Color.green(color)
                    val blue = Color.blue(color)
                    val luma = .2126 * red + .7152 * green + .0722 * blue
                    if (luma < 16 || luma > 148 || (red - green > 32 && red - blue > 42)) continue
                    pixels.add(color)
                }
            }
            return if (pixels.size >= 8) medianColor(pixels) else null
        }

        val right = sample(468, 159, 145) ?: return null
        val left = sample(473, 386, 374) ?: return null
        val r = listOf(Color.red(right), Color.green(right), Color.blue(right))
        val l = listOf(Color.red(left), Color.green(left), Color.blue(left))
        if (r.indices.any { abs(r[it] - l[it]) > 34 }) return null
        return Color.rgb((r[0] + l[0]) / 2, (r[1] + l[1]) / 2, (r[2] + l[2]) / 2)
    }

    private fun readIllustration(image: Bitmap): Map<String, Any>? {
        val side = 640
        val scale = minOf(side.toFloat() / image.width, side.toFloat() / image.height)
        val w = (image.width * scale).roundToInt().coerceAtLeast(1)
        val h = (image.height * scale).roundToInt().coerceAtLeast(1)
        val dx = (side - w) / 2
        val dy = (side - h) / 2
        val input = Bitmap.createBitmap(side, side, Bitmap.Config.ARGB_8888)
        try {
            Canvas(input).apply {
                drawColor(Color.rgb(114, 114, 114))
                val rect = RectF(dx.toFloat(), dy.toFloat(), (dx + w).toFloat(), (dy + h).toFloat())
                drawRect(rect, Paint().apply { color = Color.rgb(244, 237, 230) })
                drawBitmap(image, null, rect, Paint(Paint.FILTER_BITMAP_FLAG))
            }
            val model = anime.value
            tensor(input).use { tensor ->
                model.run(mapOf(model.inputNames.first() to tensor)).use { output ->
                    @Suppress("UNCHECKED_CAST")
                    val planes = (output.get(0).value as Array<Array<FloatArray>>).first()
                    // YOLO exports coordinates and confidence as planes, [1, 5, N].
                    val scores = planes[4]
                    val best = scores.indices.maxByOrNull { scores[it] } ?: return null
                    if (scores[best] < .45f) return null
                    val cx = planes[0][best]
                    val cy = planes[1][best]
                    val width = planes[2][best]
                    val height = planes[3][best]
                    if (!cx.isFinite() || !cy.isFinite() || !width.isFinite() || !height.isFinite() ||
                        width <= 0f || height <= 0f) return null
                    val face = RectF(
                        (cx - width / 2 - dx) / scale, (cy - height / 2 - dy) / scale,
                        (cx + width / 2 - dx) / scale, (cy + height / 2 - dy) / scale,
                    )
                    if (face.width() < 16f || face.height() < 16f) return null
                    val data = linkedMapOf<String, Any>("face" to normalized(face, image))
                    runCatching { hairFeatures(image, face) }.onFailure {
                        Log.w("CampusPortrait", "Illustration hair was unavailable", it)
                    }.getOrNull()?.let { data.putAll(it) }
                    runCatching { illustrationIris(image, face) }.onFailure {
                        Log.w("CampusPortrait", "Illustration iris color was unavailable", it)
                    }.getOrNull()?.let { data["iris"] = it.toLong() and 0xffffffffL }
                    return data
                }
            }
        } finally {
            input.recycle()
        }
    }

    private fun illustrationIris(image: Bitmap, face: RectF): Int? {
        val side = 320
        val patch = crop(image, face)
        val input = Bitmap.createBitmap(side, side, Bitmap.Config.ARGB_8888)
        try {
            Canvas(input).apply {
                drawColor(Color.rgb(244, 237, 230))
                drawBitmap(patch, null, RectF(0f, 0f, side.toFloat(), side.toFloat()),
                    Paint(Paint.FILTER_BITMAP_FLAG))
            }
            val model = animeEyes.value
            tensor(input).use { tensor ->
                model.run(mapOf(model.inputNames.first() to tensor)).use { output ->
                    @Suppress("UNCHECKED_CAST")
                    val planes = (output.get(0).value as Array<Array<FloatArray>>).first()
                    val scores = planes[4]
                    val candidates = scores.indices.filter { scores[it] >= .32f }
                        .sortedByDescending { scores[it] }
                    val centers = ArrayList<Pair<Float, Float>>(2)
                    val colors = ArrayList<Int>(2)
                    for (i in candidates) {
                        if (centers.size == 2) break
                        val cx = planes[0][i] / side
                        val cy = planes[1][i] / side
                        val width = planes[2][i] / side
                        val height = planes[3][i] / side
                        if (cx !in 0.10f..0.92f || cy !in 0.20f..0.61f ||
                            width !in 0.03f..0.45f || height !in 0.03f..0.37f ||
                            centers.any { abs(it.first - cx) < .12f && abs(it.second - cy) < .12f }) continue
                        centers.add(cx to cy)
                        val eye = RectF(
                            (cx - width * .26f) * patch.width,
                            (cy - height * .22f) * patch.height,
                            (cx + width * .26f) * patch.width,
                            (cy + height * .33f) * patch.height,
                        )
                        chromaticIris(patch, eye)?.let(colors::add)
                    }
                    if (colors.size != 2) return colors.firstOrNull()
                    return Color.rgb(
                        (Color.red(colors[0]) + Color.red(colors[1])) / 2,
                        (Color.green(colors[0]) + Color.green(colors[1])) / 2,
                        (Color.blue(colors[0]) + Color.blue(colors[1])) / 2,
                    )
                }
            }
        } finally {
            input.recycle()
            patch.recycle()
        }
    }

    private fun chromaticIris(face: Bitmap, eye: RectF): Int? {
        val samples = ArrayList<Pair<Int, Int>>()
        for (y in eye.top.roundToInt().coerceAtLeast(0) until eye.bottom.roundToInt().coerceAtMost(face.height)) {
            for (x in eye.left.roundToInt().coerceAtLeast(0) until eye.right.roundToInt().coerceAtMost(face.width)) {
                val color = face.getPixel(x, y)
                if (Color.alpha(color) < 180) continue
                val low = minOf(Color.red(color), Color.green(color), Color.blue(color))
                val high = maxOf(Color.red(color), Color.green(color), Color.blue(color))
                val chroma = high - low
                if (chroma > 22 && high > 60 && chroma > .20f * high && high + low < 420) {
                    samples.add(color to chroma)
                }
            }
        }
        if (samples.size < 3) return null
        samples.sortBy { it.second }
        return medianColor(samples.drop(samples.size / 2).map { it.first })
    }

    private fun glassesProbability(head: Bitmap): Double {
        val scaled = Bitmap.createScaledBitmap(head, 256, 256, true)
        try {
            val model = glasses.value
            tensor(scaled, normalize = true).use { tensor ->
                model.run(mapOf(model.inputNames.first() to tensor)).use { outputs ->
                    val value = outputs.get(0).value
                    val logit = when (value) {
                        is FloatArray -> value.first()
                        is Array<*> -> (value.first() as FloatArray).first()
                        else -> error("Unexpected eyeglasses model output")
                    }
                    return 1 / (1 + exp(-logit.toDouble()))
                }
            }
        } finally {
            if (scaled !== head) scaled.recycle()
        }
    }

    private fun tensor(image: Bitmap, normalize: Boolean = false): OnnxTensor {
        val n = image.width * image.height
        val pixels = IntArray(n)
        image.getPixels(pixels, 0, image.width, 0, 0, image.width, image.height)
        val result = FloatArray(n * 3)
        val mean = floatArrayOf(.485f, .456f, .406f)
        val std = floatArrayOf(.229f, .224f, .225f)
        for (c in 0..2) {
            for (i in 0 until n) {
                val pixel = (pixels[i] shr (16 - c * 8) and 255) / 255f
                result[c * n + i] = if (normalize) (pixel - mean[c]) / std[c] else pixel
            }
        }
        return OnnxTensor.createTensor(env, FloatBuffer.wrap(result),
            longArrayOf(1, 3, image.height.toLong(), image.width.toLong()))
    }

    private fun expanded(image: Bitmap, r: RectF, x: Float, top: Float, bottom: Float) =
        RectF((r.left - r.width() * x).coerceAtLeast(0f),
            (r.top - r.height() * top).coerceAtLeast(0f),
            (r.right + r.width() * x).coerceAtMost(image.width.toFloat()),
            (r.bottom + r.height() * bottom).coerceAtMost(image.height.toFloat()))

    private fun patch(image: Bitmap, r: RectF, x: Float, top: Float, bottom: Float) =
        crop(image, expanded(image, r, x, top, bottom))

    private fun crop(image: Bitmap, rect: RectF): Bitmap {
        val x = rect.left.roundToInt().coerceIn(0, image.width - 1)
        val y = rect.top.roundToInt().coerceIn(0, image.height - 1)
        val w = (rect.right.roundToInt() - x).coerceIn(1, image.width - x)
        val h = (rect.bottom.roundToInt() - y).coerceIn(1, image.height - y)
        val cropped = Bitmap.createBitmap(image, x, y, w, h)
        return if (cropped === image) image.copy(Bitmap.Config.ARGB_8888, false) else cropped
    }

    private fun normalized(r: RectF, image: Bitmap) = listOf(
        (r.left / image.width).coerceIn(0f, 1f).toDouble(),
        (r.top / image.height).coerceIn(0f, 1f).toDouble(),
        (r.right / image.width).coerceIn(0f, 1f).toDouble(),
        (r.bottom / image.height).coerceIn(0f, 1f).toDouble(),
    )

    private fun quantile(values: List<Float>, fraction: Double): Float =
        values[((values.size - 1) * fraction).roundToInt()]

    private fun medianColor(pixels: List<Int>): Int? = sampleColor(pixels, .50)

    private fun sampleColor(pixels: List<Int>, fraction: Double): Int? {
        if (pixels.isEmpty()) return null
        val index = ((pixels.size - 1) * fraction).roundToInt()
        fun channel(shift: Int) = pixels.map { it shr shift and 255 }.sorted()[index]
        return Color.rgb(channel(16), channel(8), channel(0))
    }

    override fun close() {
        if (faces.isInitialized()) runCatching { faces.value.close() }
        if (hair.isInitialized()) runCatching { hair.value.close() }
        if (person.isInitialized()) runCatching { person.value.close() }
        if (anime.isInitialized()) runCatching { anime.value.close() }
        if (animeEyes.isInitialized()) runCatching { animeEyes.value.close() }
        if (glasses.isInitialized()) runCatching { glasses.value.close() }
    }
}
