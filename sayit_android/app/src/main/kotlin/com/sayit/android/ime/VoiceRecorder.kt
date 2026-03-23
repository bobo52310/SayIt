package com.sayit.android.ime

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.media.MediaRecorder
import android.os.Build
import android.util.Log
import androidx.core.content.ContextCompat
import kotlinx.coroutines.*
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import okhttp3.*
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.RequestBody.Companion.asRequestBody
import com.sayit.android.data.db.AppDatabase
import com.sayit.android.data.db.TranscriptionEntity
import java.io.File
import java.util.UUID

object VoiceRecorder {
    private var mediaRecorder: MediaRecorder? = null
    private var recordingJob: Job? = null
    private val scope = CoroutineScope(Dispatchers.IO + SupervisorJob())
    private val client = OkHttpClient.Builder()
        .connectTimeout(30, java.util.concurrent.TimeUnit.SECONDS)
        .readTimeout(30, java.util.concurrent.TimeUnit.SECONDS)
        .build()

    private const val GROQ_API_URL = "https://api.groq.com/openai/v1/audio/transcriptions"

    @Volatile
    private var isRecording = false
    private var outputFile: File? = null
    private var recordingStartTime = 0L
    private var peakAmplitude = 0f

    fun start(
        context: Context,
        state: IMEState,
        apiKey: String,
        model: String,
        language: String,
        output: TextOutputHandler,
    ) {
        if (ContextCompat.checkSelfPermission(context, Manifest.permission.RECORD_AUDIO)
            != PackageManager.PERMISSION_GRANTED
        ) {
            state.onError("需要麥克風權限，請在 SayIt App 中授權")
            return
        }

        // 等前一個 transcription job 完成再開始新錄音
        if (recordingJob?.isActive == true) {
            Log.d("VoiceRecorder", "Waiting for previous transcription to finish...")
            // Don't block — just cancel and clean up
        }
        cancel()

        // 等一下讓系統釋放麥克風
        Thread.sleep(200)

        try {
            val file = File(context.cacheDir, "recording_${System.currentTimeMillis()}.m4a")
            outputFile = file

            val recorder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                MediaRecorder(context)
            } else {
                @Suppress("DEPRECATION")
                MediaRecorder()
            }

            recorder.setAudioSource(MediaRecorder.AudioSource.VOICE_RECOGNITION)
            recorder.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
            recorder.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
            recorder.setAudioSamplingRate(16000)
            recorder.setAudioChannels(1)
            recorder.setAudioEncodingBitRate(128000)
            recorder.setOutputFile(file.absolutePath)

            Log.d("VoiceRecorder", "MediaRecorder preparing (VOICE_RECOGNITION)...")
            recorder.prepare()
            Log.d("VoiceRecorder", "MediaRecorder starting...")
            recorder.start()

            mediaRecorder = recorder
            isRecording = true
            recordingStartTime = System.currentTimeMillis()
            peakAmplitude = 0f

            Log.d("VoiceRecorder", "Recording started: ${file.absolutePath}")

            // 更新 UI 上的錄音時間 + 監測音量
            recordingJob = scope.launch {
                var maxSeen = 0
                while (isRecording && isActive) {
                    val elapsed = System.currentTimeMillis() - recordingStartTime
                    val rawAmplitude = try {
                        mediaRecorder?.maxAmplitude ?: 0
                    } catch (_: Exception) { 0 }
                    if (rawAmplitude > maxSeen) maxSeen = rawAmplitude
                    val normalizedLevel = rawAmplitude / 32768f
                    if (normalizedLevel > peakAmplitude) peakAmplitude = normalizedLevel

                    withContext(Dispatchers.Main) {
                        state.recordingDurationMs = elapsed
                        state.audioLevel = normalizedLevel
                    }
                    delay(100)
                }
                Log.d("VoiceRecorder", "Recording loop ended, maxAmplitude seen: $maxSeen")
            }
        } catch (e: Exception) {
            Log.e("VoiceRecorder", "Failed to start recording", e)
            state.onError("無法開始錄音：${e.message}")
        }
    }

    fun stop() {
        isRecording = false
    }

    fun stopAndTranscribe(
        context: Context,
        state: IMEState,
        apiKey: String,
        model: String,
        language: String,
        triggerMode: String,
        output: TextOutputHandler,
        enhancementEnabled: Boolean = true,
        llmModel: String = TextEnhancer.DEFAULT_MODEL_ID,
    ) {
        isRecording = false
        recordingJob?.cancel()

        val recorder = mediaRecorder
        val file = outputFile

        if (recorder == null || file == null) {
            state.reset()
            return
        }

        try {
            recorder.stop()
            recorder.release()
        } catch (e: Exception) {
            Log.e("VoiceRecorder", "Error stopping recorder", e)
        }
        mediaRecorder = null

        val durationMs = System.currentTimeMillis() - recordingStartTime
        Log.d("VoiceRecorder", "Recording stopped: ${durationMs}ms, file size: ${file.length()} bytes")

        if (durationMs < 500 || file.length() < 1000) {
            state.onError("錄音太短，請再試一次")
            file.delete()
            return
        }

        state.onTranscribing()

        scope.launch {
            try {
                Log.d("VoiceRecorder", "Transcribing: model=$model, language=$language")
                val result = transcribe(file, apiKey, model, language)
                Log.d("VoiceRecorder", "Transcription result: '$result'")

                // 暫時保留錄音檔到外部目錄方便 debug
                val debugFile = File(context.getExternalFilesDir(null), "last_recording.m4a")
                file.copyTo(debugFile, overwrite = true)
                Log.d("VoiceRecorder", "Debug recording saved to: ${debugFile.absolutePath}")
                file.delete()

                if (result.isBlank()) {
                    withContext(Dispatchers.Main) { state.onError("未偵測到語音") }
                    return@launch
                }

                // Hallucination filter (before LLM enhancement)
                Log.d("VoiceRecorder", "Peak amplitude: $peakAmplitude")
                val filterResult = HallucinationFilter.check(result, durationMs, peakAmplitude)
                if (filterResult.isHallucination) {
                    Log.w("VoiceRecorder", "Hallucination detected: ${filterResult.reason}, text='$result'")
                    withContext(Dispatchers.Main) { state.onError("未偵測到有效語音") }
                    return@launch
                }

                // LLM text enhancement
                val finalText = if (enhancementEnabled && result.length >= 2) {
                    withContext(Dispatchers.Main) { state.onEnhancing() }
                    Log.d("VoiceRecorder", "Enhancing with model=$llmModel")
                    TextEnhancer.enhance(result, apiKey, llmModel)
                } else {
                    result
                }

                // Save to history
                val transcriptionDurationMs = System.currentTimeMillis() - (recordingStartTime + durationMs)
                try {
                    val db = AppDatabase.getInstance(context)
                    db.insertTranscription(
                        TranscriptionEntity(
                            id = UUID.randomUUID().toString(),
                            rawText = result,
                            recordingDurationMs = durationMs,
                            transcriptionDurationMs = transcriptionDurationMs,
                            modelId = model,
                            language = language,
                            triggerMode = triggerMode,
                        )
                    )
                    Log.d("VoiceRecorder", "Saved to history")
                } catch (e: Exception) {
                    Log.e("VoiceRecorder", "Failed to save history", e)
                }

                withContext(Dispatchers.Main) {
                    output.onTranscriptionComplete(finalText)
                    state.onSuccess(finalText.take(30))
                }
            } catch (e: Exception) {
                file.delete()
                val msg = when {
                    e.message?.contains("401") == true -> "API Key 無效或已過期"
                    e.message?.contains("429") == true -> "請求次數超過限制，請稍後再試"
                    e.message?.contains("timeout") == true -> "連線逾時，請檢查網路"
                    else -> "轉錄失敗：${e.message}"
                }
                withContext(Dispatchers.Main) { state.onError(msg) }
            }
        }
    }

    fun cancel() {
        Log.d("VoiceRecorder", "cancel() called, isRecording=$isRecording, mediaRecorder=${mediaRecorder != null}")
        isRecording = false
        recordingJob?.cancel()
        recordingJob = null
        val recorder = mediaRecorder
        mediaRecorder = null
        if (recorder != null) {
            try { recorder.stop() } catch (_: Exception) { }
            try { recorder.release() } catch (_: Exception) { }
            Log.d("VoiceRecorder", "MediaRecorder stopped and released")
        }
        outputFile?.delete()
        outputFile = null
    }

    private fun transcribe(file: File, apiKey: String, model: String, language: String): String {
        val builder = MultipartBody.Builder()
            .setType(MultipartBody.FORM)
            .addFormDataPart("file", "recording.m4a", file.asRequestBody("audio/mp4".toMediaType()))
            .addFormDataPart("model", model)
            .addFormDataPart("language", language)
            .addFormDataPart("response_format", "json")

        if (language == "zh") {
            builder.addFormDataPart("prompt", "繁體中文")
        }

        val request = Request.Builder()
            .url(GROQ_API_URL)
            .header("Authorization", "Bearer $apiKey")
            .post(builder.build())
            .build()

        val response = client.newCall(request).execute()
        val body = response.body?.string() ?: ""

        if (!response.isSuccessful) {
            Log.e("VoiceRecorder", "API error: ${response.code} $body")
            throw Exception("API error: ${response.code} $body")
        }
        Log.d("VoiceRecorder", "API response: $body")

        val json = Json.parseToJsonElement(body).jsonObject
        return json["text"]?.jsonPrimitive?.content?.trim() ?: ""
    }
}
