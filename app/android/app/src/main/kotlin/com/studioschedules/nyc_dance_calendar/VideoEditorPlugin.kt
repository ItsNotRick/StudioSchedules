package com.studioschedules.nyc_dance_calendar

import android.content.Context
import android.graphics.Bitmap
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Handler
import android.os.Looper
import androidx.annotation.OptIn
import androidx.media3.common.C
import androidx.media3.common.MediaItem
import androidx.media3.common.audio.SpeedProvider
import androidx.media3.common.util.UnstableApi
import androidx.media3.effect.Presentation
import androidx.media3.transformer.Composition
import androidx.media3.transformer.EditedMediaItem
import androidx.media3.transformer.EditedMediaItemSequence
import androidx.media3.transformer.Effects
import androidx.media3.transformer.ExportException
import androidx.media3.transformer.ExportResult
import androidx.media3.transformer.ProgressHolder
import androidx.media3.transformer.Transformer
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.concurrent.Executors
import kotlin.math.abs
import kotlin.math.min
import kotlin.math.roundToInt

class VideoEditorPlugin(private val context: Context) :
    MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    companion object {
        private const val METHOD_CHANNEL = "com.studioschedules.nyc_dance_calendar/video_editor"
        private const val PROGRESS_CHANNEL = "com.studioschedules.nyc_dance_calendar/video_editor_progress"

        fun registerWith(context: Context, flutterEngine: FlutterEngine) {
            val plugin = VideoEditorPlugin(context.applicationContext)
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
                .setMethodCallHandler(plugin)
            EventChannel(flutterEngine.dartExecutor.binaryMessenger, PROGRESS_CHANNEL)
                .setStreamHandler(plugin)
        }
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private val ioExecutor = Executors.newSingleThreadExecutor()

    private var progressSink: EventChannel.EventSink? = null
    private var activeTransformer: Transformer? = null
    private var activeOutputPath: String? = null
    private var activeResult: MethodChannel.Result? = null
    private var progressRunnable: Runnable? = null
    private var exportCancelled = false

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        progressSink = events
    }

    override fun onCancel(arguments: Any?) {
        progressSink = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getMetadata" -> handleGetMetadata(call, result)
            "extractThumbnails" -> handleExtractThumbnails(call, result)
            "extractSingleThumbnail" -> handleExtractSingleThumbnail(call, result)
            "exportSegments" -> handleExportSegments(call, result)
            "cancelExport" -> handleCancelExport(result)
            "setExcludedFromBackup" -> result.success(null) // Configured in XML backup rules.
            else -> result.notImplemented()
        }
    }

    private fun handleGetMetadata(call: MethodCall, result: MethodChannel.Result) {
        val sourcePath = call.argument<String>("sourcePath")
        if (sourcePath.isNullOrEmpty()) {
            result.error("INVALID_ARGS", "Missing sourcePath", null)
            return
        }
        ioExecutor.execute {
            val retriever = MediaMetadataRetriever()
            try {
                retriever.setDataSource(sourcePath)
                val durationMs = retriever.extractMetadata(
                    MediaMetadataRetriever.METADATA_KEY_DURATION
                )?.toLongOrNull() ?: 0L
                val rawWidth = retriever.extractMetadata(
                    MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH
                )?.toIntOrNull() ?: 0
                val rawHeight = retriever.extractMetadata(
                    MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT
                )?.toIntOrNull() ?: 0
                val rotation = retriever.extractMetadata(
                    MediaMetadataRetriever.METADATA_KEY_VIDEO_ROTATION
                )?.toIntOrNull() ?: 0
                val (width, height) = if (rotation == 90 || rotation == 270) {
                    rawHeight to rawWidth
                } else {
                    rawWidth to rawHeight
                }
                mainHandler.post {
                    result.success(
                        mapOf(
                            "durationMs" to durationMs,
                            "width" to width,
                            "height" to height,
                        )
                    )
                }
            } catch (e: Exception) {
                mainHandler.post {
                    result.error("METADATA_FAILED", e.message, null)
                }
            } finally {
                try {
                    retriever.release()
                } catch (_: Exception) {}
            }
        }
    }

    private fun handleExtractThumbnails(call: MethodCall, result: MethodChannel.Result) {
        val sourcePath = call.argument<String>("sourcePath")
        val timestamps = call.argument<List<Number>>("timestampsMs")
        val maxWidth = call.argument<Number>("maxWidth")?.toInt() ?: 160
        if (sourcePath.isNullOrEmpty() || timestamps == null) {
            result.error("INVALID_ARGS", "Missing sourcePath or timestampsMs", null)
            return
        }
        ioExecutor.execute {
            val retriever = MediaMetadataRetriever()
            try {
                retriever.setDataSource(sourcePath)
                val out = ArrayList<ByteArray?>(timestamps.size)
                for (ts in timestamps) {
                    out.add(extractJpegAt(retriever, ts.toLong() * 1000L, maxWidth, 75))
                }
                mainHandler.post { result.success(out) }
            } catch (e: Exception) {
                mainHandler.post { result.error("THUMBS_FAILED", e.message, null) }
            } finally {
                try {
                    retriever.release()
                } catch (_: Exception) {}
            }
        }
    }

    private fun handleExtractSingleThumbnail(call: MethodCall, result: MethodChannel.Result) {
        val sourcePath = call.argument<String>("sourcePath")
        val timestampMs = call.argument<Number>("timestampMs")?.toLong() ?: 0L
        val maxWidth = call.argument<Number>("maxWidth")?.toInt() ?: 480
        if (sourcePath.isNullOrEmpty()) {
            result.error("INVALID_ARGS", "Missing sourcePath", null)
            return
        }
        ioExecutor.execute {
            val retriever = MediaMetadataRetriever()
            try {
                retriever.setDataSource(sourcePath)
                val bytes = extractJpegAt(retriever, timestampMs * 1000L, maxWidth, 78)
                mainHandler.post { result.success(bytes) }
            } catch (_: Exception) {
                mainHandler.post { result.success(null) }
            } finally {
                try {
                    retriever.release()
                } catch (_: Exception) {}
            }
        }
    }

    private fun extractJpegAt(
        retriever: MediaMetadataRetriever,
        timeUs: Long,
        maxWidth: Int,
        quality: Int,
    ): ByteArray? {
        val frame = retriever.getFrameAtTime(timeUs, MediaMetadataRetriever.OPTION_CLOSEST_SYNC)
            ?: return null
        val scaled: Bitmap = if (frame.width > maxWidth && frame.width > 0) {
            val ratio = maxWidth.toFloat() / frame.width.toFloat()
            val targetH = (frame.height * ratio).roundToInt().coerceAtLeast(1)
            Bitmap.createScaledBitmap(frame, maxWidth, targetH, true)
        } else {
            frame
        }
        return try {
            ByteArrayOutputStream().use { stream ->
                scaled.compress(Bitmap.CompressFormat.JPEG, quality, stream)
                stream.toByteArray()
            }
        } finally {
            if (scaled !== frame) {
                scaled.recycle()
            }
            frame.recycle()
        }
    }

    @OptIn(UnstableApi::class)
    private fun handleExportSegments(call: MethodCall, result: MethodChannel.Result) {
        val sourcePath = call.argument<String>("sourcePath")
        val outputPath = call.argument<String>("outputPath")
        val segments = call.argument<List<Map<String, Any>>>("segments")
        val maxShortSide = call.argument<Number>("maxShortSide")?.toInt() ?: 1080
        if (sourcePath.isNullOrEmpty() || outputPath.isNullOrEmpty() || segments.isNullOrEmpty()) {
            result.error("INVALID_ARGS", "Missing export arguments", null)
            return
        }

        ioExecutor.execute {
            var shortSide = 0
            var hasAudio = false
            val retriever = MediaMetadataRetriever()
            try {
                retriever.setDataSource(sourcePath)
                val w = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH)?.toIntOrNull() ?: 0
                val h = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT)?.toIntOrNull() ?: 0
                shortSide = min(w, h)
                hasAudio = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_HAS_AUDIO) == "yes"
            } catch (_: Exception) {
            } finally {
                try {
                    retriever.release()
                } catch (_: Exception) {}
            }

            mainHandler.post {
                startTransformerExport(
                    sourcePath = sourcePath,
                    outputPath = outputPath,
                    segments = segments,
                    needsDownscale = shortSide > maxShortSide,
                    maxShortSide = maxShortSide,
                    hasAudio = hasAudio,
                    result = result,
                )
            }
        }
    }

    @OptIn(UnstableApi::class)
    private fun startTransformerExport(
        sourcePath: String,
        outputPath: String,
        segments: List<Map<String, Any>>,
        needsDownscale: Boolean,
        maxShortSide: Int,
        hasAudio: Boolean,
        result: MethodChannel.Result,
    ) {
        val outputFile = File(outputPath)
        if (outputFile.exists()) {
            outputFile.delete()
        }

        val uri = Uri.fromFile(File(sourcePath))
        val effects = if (needsDownscale) {
            Effects(emptyList(), listOf(Presentation.createForShortSide(maxShortSide)))
        } else {
            Effects.EMPTY
        }

        val editedItems = ArrayList<EditedMediaItem>(segments.size)
        for (seg in segments) {
            val startMs = (seg["startMs"] as? Number)?.toLong() ?: 0L
            val endMs = (seg["endMs"] as? Number)?.toLong() ?: 0L
            val speed = ((seg["speed"] as? Number)?.toFloat() ?: 1.0f).coerceIn(0.25f, 2.0f)
            if (endMs <= startMs) continue
            val mediaItem = MediaItem.Builder()
                .setUri(uri)
                .setClippingConfiguration(
                    MediaItem.ClippingConfiguration.Builder()
                        .setStartPositionMs(startMs)
                        .setEndPositionMs(endMs)
                        .build()
                )
                .build()
            val itemBuilder = EditedMediaItem.Builder(mediaItem).setEffects(effects)
            if (abs(speed - 1.0f) > 0.001f) {
                itemBuilder.setSpeed(object : SpeedProvider {
                    override fun getSpeed(timeUs: Long): Float = speed
                    override fun getNextSpeedChangeTimeUs(timeUs: Long): Long = C.TIME_UNSET
                })
            }
            if (!hasAudio) {
                itemBuilder.setRemoveAudio(true)
            }
            editedItems.add(itemBuilder.build())
        }

        if (editedItems.isEmpty()) {
            result.error("EMPTY_SEGMENTS", "No valid clip segments to export", null)
            return
        }

        val sequence = if (hasAudio) {
            EditedMediaItemSequence.withAudioAndVideoFrom(editedItems)
        } else {
            EditedMediaItemSequence.withVideoFrom(editedItems)
        }
        val composition = Composition.Builder(sequence).build()

        exportCancelled = false
        activeOutputPath = outputPath
        activeResult = result

        val transformer = Transformer.Builder(context)
            .addListener(object : Transformer.Listener {
                override fun onCompleted(composition: Composition, exportResult: ExportResult) {
                    stopProgressPolling()
                    activeTransformer = null
                    val pendingResult = activeResult
                    activeResult = null
                    if (exportCancelled) {
                        outputFile.delete()
                        pendingResult?.error("CANCELLED", "Export cancelled", null)
                        return
                    }
                    progressSink?.success(1.0)
                    val durationMs = exportResult.durationMs.coerceAtLeast(0L)
                    val fileSizeBytes = if (outputFile.exists()) outputFile.length() else 0L
                    pendingResult?.success(
                        mapOf(
                            "durationMs" to durationMs,
                            "fileSizeBytes" to fileSizeBytes,
                        )
                    )
                }

                override fun onError(
                    composition: Composition,
                    exportResult: ExportResult,
                    exportException: ExportException,
                ) {
                    stopProgressPolling()
                    activeTransformer = null
                    val pendingResult = activeResult
                    activeResult = null
                    outputFile.delete()
                    if (exportCancelled) {
                        pendingResult?.error("CANCELLED", "Export cancelled", null)
                    } else {
                        pendingResult?.error("EXPORT_FAILED", exportException.message, null)
                    }
                }
            })
            .build()

        activeTransformer = transformer
        transformer.start(composition, outputPath)
        startProgressPolling(transformer)
    }

    @OptIn(UnstableApi::class)
    private fun startProgressPolling(transformer: Transformer) {
        stopProgressPolling()
        val holder = ProgressHolder()
        val runnable = object : Runnable {
            override fun run() {
                if (activeTransformer !== transformer) return
                val state = transformer.getProgress(holder)
                if (state == Transformer.PROGRESS_STATE_AVAILABLE) {
                    progressSink?.success((holder.progress.toDouble() / 100.0).coerceIn(0.0, 1.0))
                }
                mainHandler.postDelayed(this, 100L)
            }
        }
        progressRunnable = runnable
        mainHandler.postDelayed(runnable, 100L)
    }

    private fun stopProgressPolling() {
        progressRunnable?.let { mainHandler.removeCallbacks(it) }
        progressRunnable = null
    }

    @OptIn(UnstableApi::class)
    private fun handleCancelExport(result: MethodChannel.Result) {
        exportCancelled = true
        stopProgressPolling()
        val transformer = activeTransformer
        activeTransformer = null
        transformer?.cancel()
        activeOutputPath?.let { File(it).delete() }
        val pendingResult = activeResult
        activeResult = null
        pendingResult?.error("CANCELLED", "Export cancelled", null)
        result.success(null)
    }
}
