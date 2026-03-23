package com.sayit.android.ime

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import androidx.core.content.ContextCompat
import kotlinx.coroutines.*
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import okhttp3.*
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.RequestBody.Companion.toRequestBody
import android.util.Log
import java.io.ByteArrayOutputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder

object VoiceRecorder {
    private var audioRecord: AudioRecord? = null
    private var recordingJob: Job? = null
    private val scope = CoroutineScope(Dispatchers.IO + SupervisorJob())
    private val client = OkHttpClient.Builder()
        .connectTimeout(30, java.util.concurrent.TimeUnit.SECONDS)
        .readTimeout(30, java.util.concurrent.TimeUnit.SECONDS)
        .build()

    private const val SAMPLE_RATE = 16000
    private const val CHANNEL = AudioFormat.CHANNEL_IN_MONO
    private const val ENCODING = AudioFormat.ENCODING_PCM_16BIT
    private const val GROQ_API_URL = "https://api.groq.com/openai/v1/audio/transcriptions"

    @Volatile
    private var isRecording = false
    private var audioBuffer = ByteArrayOutputStream()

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

        // 確保前一個錄音完全釋放
        releaseAudioRecord()
        recordingJob?.cancel()
        recordingJob = null

        val bufferSize = AudioRecord.getMinBufferSize(SAMPLE_RATE, CHANNEL, ENCODING)
        try {
            val recorder = AudioRecord(
                MediaRecorder.AudioSource.VOICE_RECOGNITION,
                SAMPLE_RATE, CHANNEL, ENCODING, bufferSize * 2
            )
            if (recorder.state != AudioRecord.STATE_INITIALIZED) {
                Log.e("VoiceRecorder", "AudioRecord failed to initialize, state=${recorder.state}")
                recorder.release()
                state.onError("無法初始化麥克風，請重試")
                return
            }
            audioRecord = recorder
        } catch (e: SecurityException) {
            state.onError("麥克風權限被拒絕")
            return
        } catch (e: Exception) {
            Log.e("VoiceRecorder", "AudioRecord creation failed", e)
            state.onError("麥克風初始化失敗：${e.message}")
            return
        }

        audioBuffer.reset()
        isRecording = true
        audioRecord?.startRecording()
        Log.d("VoiceRecorder", "Recording started, bufferSize=$bufferSize")

        recordingJob = scope.launch {
            val buffer = ByteArray(bufferSize)
            val startTime = System.currentTimeMillis()

            while (isRecording && isActive) {
                val read = audioRecord?.read(buffer, 0, buffer.size) ?: 0
                if (read > 0) {
                    audioBuffer.write(buffer, 0, read)
                    val rms = calculateRMS(buffer, read)
                    withContext(Dispatchers.Main) {
                        state.audioLevel = rms
                        state.recordingDurationMs = System.currentTimeMillis() - startTime
                    }
                }
            }

            // Recording stopped — cleanup audio
            audioRecord?.stop()
            audioRecord?.release()
            audioRecord = null

            val pcmData = audioBuffer.toByteArray()
            if (pcmData.isEmpty()) {
                withContext(Dispatchers.Main) { state.reset() }
                return@launch
            }

            // 至少 0.5 秒錄音才送 API（避免幻覺）
            val durationMs = pcmData.size * 1000L / (SAMPLE_RATE * 2)
            if (durationMs < 500) {
                Log.d("VoiceRecorder", "Recording too short: ${durationMs}ms, skipping")
                withContext(Dispatchers.Main) { state.onError("錄音太短，請再試一次") }
                return@launch
            }

            // Check audio level — RMS == 0 means completely silent (mic not working)
            val overallRms = calculateRMSSigned(pcmData)
            Log.d("VoiceRecorder", "Recording duration: ${durationMs}ms, overall RMS: $overallRms")
            if (overallRms == 0f) {
                Log.w("VoiceRecorder", "RMS is exactly 0 — microphone captured no audio at all")
                withContext(Dispatchers.Main) { state.onError("麥克風未收到聲音，請重試") }
                return@launch
            }

            withContext(Dispatchers.Main) { state.onTranscribing() }

            try {
                val wavData = pcmToWav(pcmData, SAMPLE_RATE, 1, 16)
                Log.d("VoiceRecorder", "Transcribing: model=$model, language=$language, apiKey=${apiKey.take(8)}...")
                val result = transcribe(wavData, apiKey, model, language)
                Log.d("VoiceRecorder", "Transcription result: '$result'")

                if (result.isBlank()) {
                    withContext(Dispatchers.Main) { state.onError("未偵測到語音") }
                    return@launch
                }

                withContext(Dispatchers.Main) {
                    output.onTranscriptionComplete(result)
                    state.onComplete()
                }
            } catch (e: Exception) {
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

    fun stop() {
        isRecording = false
    }

    fun cancel() {
        isRecording = false
        recordingJob?.cancel()
        recordingJob = null
        releaseAudioRecord()
    }

    private fun releaseAudioRecord() {
        try {
            audioRecord?.stop()
        } catch (_: Exception) { }
        try {
            audioRecord?.release()
        } catch (_: Exception) { }
        audioRecord = null
    }

    /** RMS for real-time UI (small buffer, fast) */
    private fun calculateRMS(buffer: ByteArray, size: Int): Float {
        return calculateRMSFromBytes(buffer, size)
    }

    /** RMS for entire recording (signed 16-bit little-endian PCM) */
    private fun calculateRMSSigned(buffer: ByteArray): Float {
        return calculateRMSFromBytes(buffer, buffer.size)
    }

    private fun calculateRMSFromBytes(buffer: ByteArray, size: Int): Float {
        var sum = 0.0
        val sampleCount = size / 2
        if (sampleCount == 0) return 0f

        for (i in 0 until size - 1 step 2) {
            // Signed 16-bit little-endian
            val sample = (buffer[i].toInt() and 0xFF) or (buffer[i + 1].toInt() shl 8)
            // Convert to signed short range
            val signed = if (sample > 32767) sample - 65536 else sample
            sum += signed.toDouble() * signed.toDouble()
        }
        val rms = Math.sqrt(sum / sampleCount)
        return (rms / 32768.0).toFloat().coerceIn(0f, 1f)
    }

    private fun pcmToWav(pcm: ByteArray, sampleRate: Int, channels: Int, bitsPerSample: Int): ByteArray {
        val byteRate = sampleRate * channels * bitsPerSample / 8
        val blockAlign = channels * bitsPerSample / 8
        val dataSize = pcm.size
        val headerSize = 44

        val wav = ByteBuffer.allocate(headerSize + dataSize).order(ByteOrder.LITTLE_ENDIAN)

        // RIFF header
        wav.put("RIFF".toByteArray())
        wav.putInt(36 + dataSize)          // file size - 8
        wav.put("WAVE".toByteArray())

        // fmt chunk
        wav.put("fmt ".toByteArray())
        wav.putInt(16)                      // chunk size
        wav.putShort(1)                     // PCM format
        wav.putShort(channels.toShort())
        wav.putInt(sampleRate)
        wav.putInt(byteRate)
        wav.putShort(blockAlign.toShort())
        wav.putShort(bitsPerSample.toShort())

        // data chunk
        wav.put("data".toByteArray())
        wav.putInt(dataSize)
        wav.put(pcm)

        Log.d("VoiceRecorder", "WAV: ${wav.array().size} bytes, PCM: $dataSize bytes, ${dataSize / (sampleRate * 2)}s")
        return wav.array()
    }

    private fun transcribe(wavData: ByteArray, apiKey: String, model: String, language: String): String {
        val builder = MultipartBody.Builder()
            .setType(MultipartBody.FORM)
            .addFormDataPart("file", "recording.wav", wavData.toRequestBody("audio/wav".toMediaType()))
            .addFormDataPart("model", model)
            .addFormDataPart("language", language)
            .addFormDataPart("response_format", "json")

        // Whisper prompt 引導繁體中文輸出。
        // 注意：prompt 不能太長，否則 Whisper 會把 prompt 當作輸出回吐。
        if (language == "zh") {
            builder.addFormDataPart("prompt", "繁體中文")
        }

        val requestBody = builder.build()

        val request = Request.Builder()
            .url(GROQ_API_URL)
            .header("Authorization", "Bearer $apiKey")
            .post(requestBody)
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
