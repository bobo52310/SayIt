package com.sayit.android.ime

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue

enum class RecordingState {
    IDLE,
    RECORDING,
    TRANSCRIBING,
    ENHANCING,
    SUCCESS,
    ERROR
}

class IMEState {
    var recordingState by mutableStateOf(RecordingState.IDLE)
    var partialText by mutableStateOf("")
    var errorMessage by mutableStateOf<String?>(null)
    var audioLevel by mutableFloatStateOf(0f)
    var recordingDurationMs by mutableStateOf(0L)
    var isPasswordField by mutableStateOf(false)
    var enterAction by mutableStateOf(0)

    fun startRecording() {
        recordingState = RecordingState.RECORDING
        partialText = ""
        errorMessage = null
        audioLevel = 0f
        recordingDurationMs = 0L
    }

    fun stopRecording() {
        if (recordingState == RecordingState.RECORDING) {
            recordingState = RecordingState.TRANSCRIBING
        }
    }

    fun onTranscribing() {
        recordingState = RecordingState.TRANSCRIBING
    }

    fun onEnhancing() {
        recordingState = RecordingState.ENHANCING
    }

    fun onSuccess(resultPreview: String? = null) {
        recordingState = RecordingState.SUCCESS
        partialText = resultPreview ?: ""
    }

    fun onComplete() {
        recordingState = RecordingState.IDLE
        partialText = ""
    }

    fun onError(message: String) {
        recordingState = RecordingState.ERROR
        errorMessage = message
    }

    fun reset() {
        recordingState = RecordingState.IDLE
        partialText = ""
        errorMessage = null
        audioLevel = 0f
    }
}
