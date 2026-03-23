package com.sayit.android.ime

import android.Manifest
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
import java.io.ByteArrayOutputStream
import java.io.DataOutputStream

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

    fun start(service: SayItIMEService, state: IMEState) {
        if (ContextCompat.checkSelfPermission(service, Manifest.permission.RECORD_AUDIO)
            != PackageManager.PERMISSION_GRANTED
        ) {
            state.onError("需要麥克風權限，請在 SayIt App 中授權")
            return
        }

        val bufferSize = AudioRecord.getMinBufferSize(SAMPLE_RATE, CHANNEL, ENCODING)
        audioRecord = AudioRecord(
            MediaRecorder.AudioSource.VOICE_RECOGNITION,
            SAMPLE_RATE, CHANNEL, ENCODING, bufferSize * 2
        )

        audioBuffer.reset()
        isRecording = true

        audioRecord?.startRecording()

        recordingJob = scope.launch {
            val buffer = ByteArray(bufferSize)
            var startTime = System.currentTimeMillis()

            while (isRecording && isActive) {
                val read = audioRecord?.read(buffer, 0, buffer.size) ?: 0
                if (read > 0) {
                    audioBuffer.write(buffer, 0, read)

                    // Update audio level for UI
                    val rms = calculateRMS(buffer, read)
                    withContext(Dispatchers.Main) {
                        state.audioLevel = rms
                        state.recordingDurationMs = System.currentTimeMillis() - startTime
                    }
                }
            }

            // Recording stopped — transcribe
            audioRecord?.stop()
            audioRecord?.release()
            audioRecord = null

            val pcmData = audioBuffer.toByteArray()
            if (pcmData.isEmpty()) {
                withContext(Dispatchers.Main) { state.reset() }
                return@launch
            }

            withContext(Dispatchers.Main) { state.onTranscribing() }

            try {
                val wavData = pcmToWav(pcmData, SAMPLE_RATE, 1, 16)
                val apiKey = service.settings.apiKey ?: ""
                val model = service.settings.whisperModel
                val language = service.settings.language

                val result = transcribe(wavData, apiKey, model, language)

                if (result.isBlank()) {
                    withContext(Dispatchers.Main) { state.onError("未偵測到語音") }
                    return@launch
                }

                // TODO: AI enhancement (Phase 2)

                withContext(Dispatchers.Main) {
                    service.commitText(result)
                    state.onComplete()

                    if (service.settings.autoSubmit) {
                        service.performEnterAction()
                    }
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
        audioRecord?.stop()
        audioRecord?.release()
        audioRecord = null
    }

    private fun calculateRMS(buffer: ByteArray, size: Int): Float {
        var sum = 0L
        for (i in 0 until size step 2) {
            if (i + 1 < size) {
                val sample = (buffer[i].toInt() and 0xFF) or (buffer[i + 1].toInt() shl 8)
                sum += sample.toLong() * sample.toLong()
            }
        }
        val rms = Math.sqrt(sum.toDouble() / (size / 2)).toFloat()
        return (rms / 32768f).coerceIn(0f, 1f)
    }

    private fun pcmToWav(pcm: ByteArray, sampleRate: Int, channels: Int, bitsPerSample: Int): ByteArray {
        val byteRate = sampleRate * channels * bitsPerSample / 8
        val blockAlign = channels * bitsPerSample / 8
        val dataSize = pcm.size
        val totalSize = 36 + dataSize

        val out = ByteArrayOutputStream()
        val dos = DataOutputStream(out)

        // RIFF header
        dos.writeBytes("RIFF")
        dos.writeInt(Integer.reverseBytes(totalSize))
        dos.writeBytes("WAVE")

        // fmt chunk
        dos.writeBytes("fmt ")
        dos.writeInt(Integer.reverseBytes(16))
        dos.writeShort(java.lang.Short.reverseBytes(1).toInt()) // PCM
        dos.writeShort(java.lang.Short.reverseBytes(channels.toShort()).toInt())
        dos.writeInt(Integer.reverseBytes(sampleRate))
        dos.writeInt(Integer.reverseBytes(byteRate))
        dos.writeShort(java.lang.Short.reverseBytes(blockAlign.toShort()).toInt())
        dos.writeShort(java.lang.Short.reverseBytes(bitsPerSample.toShort()).toInt())

        // data chunk
        dos.writeBytes("data")
        dos.writeInt(Integer.reverseBytes(dataSize))
        dos.write(pcm)

        return out.toByteArray()
    }

    private fun transcribe(
        wavData: ByteArray,
        apiKey: String,
        model: String,
        language: String,
    ): String {
        val requestBody = MultipartBody.Builder()
            .setType(MultipartBody.FORM)
            .addFormDataPart(
                "file", "recording.wav",
                wavData.toRequestBody("audio/wav".toMediaType())
            )
            .addFormDataPart("model", model)
            .addFormDataPart("language", language)
            .addFormDataPart("response_format", "json")
            .build()

        val request = Request.Builder()
            .url(GROQ_API_URL)
            .header("Authorization", "Bearer $apiKey")
            .post(requestBody)
            .build()

        val response = client.newCall(request).execute()
        val body = response.body?.string() ?: ""

        if (!response.isSuccessful) {
            throw Exception("API error: ${response.code} $body")
        }

        val json = Json.parseToJsonElement(body).jsonObject
        return json["text"]?.jsonPrimitive?.content?.trim() ?: ""
    }
}
