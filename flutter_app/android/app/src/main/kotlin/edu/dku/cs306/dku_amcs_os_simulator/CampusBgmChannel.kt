package edu.dku.cs306.dku_amcs_os_simulator

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

/** Queues the first PCM frames immediately after the last frames on one AudioTrack. */
internal class CampusBgmChannel(
    private val context: Context,
    messenger: BinaryMessenger,
    private val assetPath: (String) -> String,
) {
    private val channel = MethodChannel(messenger, "edu.dku.cs306/bgm")
    private val main = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadScheduledExecutor()
    private val manager = context.getSystemService(AudioManager::class.java)
    private val attributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_GAME)
        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
        .build()
    private val focus = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
        .setAudioAttributes(attributes)
        .setOnAudioFocusChangeListener({ change ->
            if (!worker.isShutdown) worker.execute { onFocusChanged(change) }
        }, main)
        .build()

    private var track: AudioTrack? = null
    private var audio: Pcm? = null
    private var writeOffset = 0
    private var startFrame = 0
    private var volume = 1f
    private var ducked = false
    private var playingRequested = false

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method == "available") {
                result.success(true)
                return@setMethodCallHandler
            }
            worker.execute {
                try {
                    val value = when (call.method) {
                        "play" -> {
                            val asset = requireNotNull(call.argument<String>("asset"))
                            val position = call.argument<Number>("positionMs")?.toInt() ?: 0
                            playAsset(asset, position)
                            null
                        }
                        "pause" -> {
                            pause()
                            null
                        }
                        "resume" -> {
                            resume()
                            null
                        }
                        "stop" -> {
                            releaseTrack()
                            null
                        }
                        "volume" -> {
                            volume = requireNotNull(call.argument<Number>("value"))
                                .toFloat().coerceIn(0f, 1f)
                            applyVolume()
                            null
                        }
                        "position" -> positionMillis()
                        else -> {
                            main.post { result.notImplemented() }
                            return@execute
                        }
                    }
                    main.post { result.success(value) }
                } catch (error: Exception) {
                    main.post { result.error("bgm_playback", error.message, null) }
                }
            }
        }
        worker.scheduleAtFixedRate({
            val output = track
            if (output?.playState == AudioTrack.PLAYSTATE_PLAYING) refill(output)
        }, 0, 12, TimeUnit.MILLISECONDS)
    }

    private fun playAsset(asset: String, position: Int) {
        releaseTrack()
        val pcm = decode(assetPath(asset))
        val mask = if (pcm.channels == 1) AudioFormat.CHANNEL_OUT_MONO else AudioFormat.CHANNEL_OUT_STEREO
        val minimum = AudioTrack.getMinBufferSize(pcm.rate, mask, AudioFormat.ENCODING_PCM_16BIT)
        require(minimum > 0) { "Unsupported background audio format" }
        val format = AudioFormat.Builder()
            .setSampleRate(pcm.rate)
            .setChannelMask(mask)
            .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
            .build()
        val output = AudioTrack.Builder()
            .setAudioAttributes(attributes)
            .setAudioFormat(format)
            .setTransferMode(AudioTrack.MODE_STREAM)
            .setBufferSizeInBytes(maxOf(minimum * 2, pcm.rate * pcm.frameSize / 4))
            .build()
        if (output.state != AudioTrack.STATE_INITIALIZED) {
            output.release()
            error("Could not open the background audio track")
        }
        audio = pcm
        track = output
        startFrame = ((position.coerceAtLeast(0).toLong() * pcm.rate / 1000) % pcm.frames).toInt()
        writeOffset = startFrame * pcm.frameSize
        applyVolume()
        refill(output)
        resume()
    }

    private fun refill(output: AudioTrack) {
        val data = audio?.bytes ?: return
        while (true) {
            val written = output.write(
                data, writeOffset, minOf(16 * 1024, data.size - writeOffset),
                AudioTrack.WRITE_NON_BLOCKING,
            )
            if (written <= 0) return
            writeOffset = (writeOffset + written) % data.size
        }
    }

    private fun positionMillis(): Int? {
        val output = track ?: return null
        val pcm = audio ?: return null
        val played = output.playbackHeadPosition.toLong() and 0xffffffffL
        return (((startFrame + played) % pcm.frames) * 1000 / pcm.rate).toInt()
    }

    private fun applyVolume() {
        track?.setVolume(if (ducked) volume * 0.25f else volume)
    }

    private fun onFocusChanged(change: Int) {
        when (change) {
            AudioManager.AUDIOFOCUS_GAIN -> {
                ducked = false
                applyVolume()
                if (playingRequested) track?.play()
            }
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK -> {
                ducked = true
                applyVolume()
            }
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT, AudioManager.AUDIOFOCUS_LOSS -> track?.pause()
        }
    }

    private fun resume() {
        playingRequested = true
        if (manager.requestAudioFocus(focus) == AudioManager.AUDIOFOCUS_REQUEST_GRANTED) {
            ducked = false
            applyVolume()
            track?.play()
        }
    }

    private fun pause() {
        playingRequested = false
        track?.pause()
        manager.abandonAudioFocusRequest(focus)
    }

    private fun releaseTrack() {
        pause()
        track?.release()
        track = null
        audio = null
    }

    fun close() {
        channel.setMethodCallHandler(null)
        worker.execute { releaseTrack() }
        worker.shutdown()
    }

    private data class Pcm(val bytes: ByteArray, val rate: Int, val channels: Int) {
        val frameSize get() = channels * 2
        val frames get() = bytes.size / frameSize
    }

    private fun decode(asset: String): Pcm {
        val extractor = MediaExtractor()
        try {
            context.assets.openFd(asset).use { file ->
                extractor.setDataSource(file.fileDescriptor, file.startOffset, file.length)
            }
            val stream = (0 until extractor.trackCount).first {
                extractor.getTrackFormat(it).getString(MediaFormat.KEY_MIME)?.startsWith("audio/") == true
            }
            extractor.selectTrack(stream)
            val inputFormat = extractor.getTrackFormat(stream)
            val decoder = MediaCodec.createDecoderByType(requireNotNull(inputFormat.getString(MediaFormat.KEY_MIME)))
            try {
                decoder.configure(inputFormat, null, null, 0)
                decoder.start()
                val output = ByteArrayOutputStream()
                val info = MediaCodec.BufferInfo()
                var inputEnded = false
                var outputFormat = inputFormat
                while (true) {
                    if (!inputEnded) {
                        val index = decoder.dequeueInputBuffer(0)
                        if (index >= 0) {
                            val buffer = requireNotNull(decoder.getInputBuffer(index))
                            val size = extractor.readSampleData(buffer, 0)
                            inputEnded = size < 0
                            if (inputEnded) {
                                decoder.queueInputBuffer(index, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                            } else {
                                decoder.queueInputBuffer(index, 0, size, extractor.sampleTime, 0)
                                extractor.advance()
                            }
                        }
                    }
                    val index = decoder.dequeueOutputBuffer(info, 10_000L)
                    if (index == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                        outputFormat = decoder.outputFormat
                    } else if (index >= 0) {
                        if (info.size > 0) {
                            val buffer = requireNotNull(decoder.getOutputBuffer(index))
                            val bytes = ByteArray(info.size)
                            buffer.position(info.offset)
                            buffer.get(bytes)
                            output.write(bytes)
                        }
                        decoder.releaseOutputBuffer(index, false)
                        if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) break
                    }
                }
                val channels = outputFormat.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
                require(channels in 1..2)
                require(!outputFormat.containsKey(MediaFormat.KEY_PCM_ENCODING) ||
                    outputFormat.getInteger(MediaFormat.KEY_PCM_ENCODING) == AudioFormat.ENCODING_PCM_16BIT)
                val rate = outputFormat.getInteger(MediaFormat.KEY_SAMPLE_RATE)
                val bytes = output.toByteArray()
                val frameSize = channels * 2
                val decodedFrames = bytes.size / frameSize
                val frames = if (inputFormat.containsKey(MediaFormat.KEY_DURATION)) {
                    val durationMicros = inputFormat.getLong(MediaFormat.KEY_DURATION)
                    val statedFrames = ((durationMicros * rate + 500_000) / 1_000_000).toInt()
                    // Vorbis may emit a partial trailing packet beyond its declared loop.
                    if (statedFrames > 0 && decodedFrames - statedFrames in 1..2048) {
                        statedFrames
                    } else {
                        decodedFrames
                    }
                } else {
                    decodedFrames
                }
                val pcm = Pcm(
                    if (frames == decodedFrames) bytes else bytes.copyOf(frames * frameSize),
                    rate,
                    channels,
                )
                require(pcm.frames > 0 && pcm.bytes.size % pcm.frameSize == 0)
                return pcm
            } finally {
                decoder.release()
            }
        } finally {
            extractor.release()
        }
    }
}
