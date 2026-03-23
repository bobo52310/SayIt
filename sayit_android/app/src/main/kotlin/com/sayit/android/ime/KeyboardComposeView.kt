package com.sayit.android.ime

import android.content.Context
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.*
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.scale
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.AbstractComposeView
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.lifecycle.setViewTreeLifecycleOwner
import androidx.savedstate.setViewTreeSavedStateRegistryOwner
import com.sayit.android.R
import com.sayit.android.ui.theme.SayItTheme

class KeyboardComposeView(
    private val service: SayItIMEService,
    private val state: IMEState,
) : AbstractComposeView(service) {

    init {
        // Service implements both LifecycleOwner and SavedStateRegistryOwner
        setViewTreeLifecycleOwner(service)
        setViewTreeSavedStateRegistryOwner(service)
    }

    @Composable
    override fun Content() {
        SayItTheme(darkTheme = true) {
            KeyboardLayout(service = service, state = state)
        }
    }
}

@Composable
fun KeyboardLayout(
    service: SayItIMEService,
    state: IMEState,
) {
    val colorScheme = MaterialTheme.colorScheme

    Surface(
        modifier = Modifier
            .fillMaxWidth()
            .height(220.dp),
        color = colorScheme.surfaceContainer,
        tonalElevation = 2.dp,
    ) {
        Column(
            modifier = Modifier.fillMaxSize()
        ) {
            // Top toolbar: switch, punctuation, backspace
            TopToolbar(
                onSwitchKeyboard = { service.switchToLastKeyboard() },
                onSwitchKeyboardLong = { service.openImePicker() },
                onPunctuation = { service.commitText(it) },
                onBackspace = { service.deleteBackward() },
            )

            // Center: status + mic button
            CenterArea(
                state = state,
                modifier = Modifier.weight(1f),
                onMicTap = {
                    when (state.recordingState) {
                        RecordingState.IDLE, RecordingState.ERROR -> {
                            if (state.isPasswordField) {
                                state.onError("密碼欄位不支援語音輸入")
                                return@CenterArea
                            }
                            val apiKey = service.settings.apiKey
                            if (apiKey.isNullOrBlank()) {
                                state.onError("請先在 SayIt App 設定 API Key")
                                return@CenterArea
                            }
                            state.startRecording()
                            VoiceRecorder.start(
                                context = service,
                                state = state,
                                apiKey = apiKey,
                                model = service.settings.whisperModel,
                                language = service.settings.language,
                                output = IMETextOutput(service),
                            )
                        }
                        RecordingState.RECORDING -> {
                            VoiceRecorder.stopAndTranscribe(
                                context = service,
                                state = state,
                                apiKey = service.settings.apiKey ?: "",
                                model = service.settings.whisperModel,
                                language = service.settings.language,
                                triggerMode = "ime",
                                output = IMETextOutput(service),
                                enhancementEnabled = service.settings.enhancementEnabled,
                                llmModel = service.settings.llmModel,
                            )
                        }
                        else -> {} // transcribing/enhancing, ignore
                    }
                }
            )

            // Bottom: settings, enter
            BottomBar(
                state = state,
                onSettings = { service.openSettings() },
                onEnter = { service.performEnterAction() },
                onCancel = {
                    VoiceRecorder.cancel()
                    state.reset()
                },
            )
        }
    }
}

@Composable
private fun TopToolbar(
    onSwitchKeyboard: () -> Unit,
    onSwitchKeyboardLong: () -> Unit,
    onPunctuation: (String) -> Unit,
    onBackspace: () -> Unit,
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 4.dp, vertical = 2.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically,
    ) {
        // Globe button (switch keyboard)
        IconButton(
            onClick = onSwitchKeyboard,
            modifier = Modifier.pointerInput(Unit) {
                detectTapGestures(onLongPress = { onSwitchKeyboardLong() })
            }
        ) {
            Text("🌐", style = MaterialTheme.typography.titleMedium)
        }

        // Punctuation keys
        val punctuations = listOf("，", "。", "？", "！")
        punctuations.forEach { p ->
            TextButton(
                onClick = { onPunctuation(p) },
                modifier = Modifier.width(48.dp),
                contentPadding = PaddingValues(0.dp),
            ) {
                Text(p, style = MaterialTheme.typography.titleMedium)
            }
        }

        // Backspace
        IconButton(onClick = onBackspace) {
            Text("⌫", style = MaterialTheme.typography.titleMedium)
        }
    }
}

@Composable
private fun CenterArea(
    state: IMEState,
    modifier: Modifier,
    onMicTap: () -> Unit,
) {
    Column(
        modifier = modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center,
    ) {
        // Status text
        val statusText = when (state.recordingState) {
            RecordingState.IDLE, RecordingState.SUCCESS -> "點擊麥克風開始說話"
            RecordingState.RECORDING -> "錄音中..."
            RecordingState.TRANSCRIBING -> state.partialText.ifEmpty { "轉錄中..." }
            RecordingState.ENHANCING -> "增強中..."
            RecordingState.ERROR -> state.errorMessage ?: "錯誤"
        }

        Text(
            text = statusText,
            style = MaterialTheme.typography.bodyMedium,
            color = if (state.recordingState == RecordingState.ERROR)
                MaterialTheme.colorScheme.error
            else
                MaterialTheme.colorScheme.onSurface,
            maxLines = 2,
            overflow = TextOverflow.Ellipsis,
            textAlign = TextAlign.Center,
            modifier = Modifier.padding(horizontal = 32.dp, vertical = 4.dp),
        )

        Spacer(modifier = Modifier.height(8.dp))

        // Mic button
        MicButton(
            recordingState = state.recordingState,
            audioLevel = state.audioLevel,
            onClick = onMicTap,
        )
    }
}

@Composable
private fun MicButton(
    recordingState: RecordingState,
    audioLevel: Float,
    onClick: () -> Unit,
) {
    val isRecording = recordingState == RecordingState.RECORDING
    val isProcessing = recordingState == RecordingState.TRANSCRIBING ||
            recordingState == RecordingState.ENHANCING

    val bgColor by animateColorAsState(
        targetValue = when {
            isRecording -> MaterialTheme.colorScheme.error
            isProcessing -> MaterialTheme.colorScheme.surfaceContainerHighest
            else -> MaterialTheme.colorScheme.primary
        },
        label = "mic_bg"
    )

    val pulseScale by rememberInfiniteTransition(label = "pulse").animateFloat(
        initialValue = 1f,
        targetValue = if (isRecording) 1.15f else 1f,
        animationSpec = infiniteRepeatable(
            animation = tween(600, easing = EaseInOutSine),
            repeatMode = RepeatMode.Reverse,
        ),
        label = "pulse_scale",
    )

    Box(
        modifier = Modifier
            .size(64.dp)
            .scale(if (isRecording) pulseScale else 1f)
            .clip(CircleShape)
            .background(bgColor)
            .clickable(enabled = !isProcessing) { onClick() },
        contentAlignment = Alignment.Center,
    ) {
        if (isProcessing) {
            CircularProgressIndicator(
                modifier = Modifier.size(28.dp),
                strokeWidth = 3.dp,
                color = MaterialTheme.colorScheme.primary,
            )
        } else {
            Text(
                text = if (isRecording) "⏹" else "🎤",
                style = MaterialTheme.typography.headlineSmall,
            )
        }
    }
}

@Composable
private fun BottomBar(
    state: IMEState,
    onSettings: () -> Unit,
    onEnter: () -> Unit,
    onCancel: () -> Unit,
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 4.dp, vertical = 2.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (state.recordingState == RecordingState.RECORDING) {
            TextButton(onClick = onCancel) {
                Text("取消", color = MaterialTheme.colorScheme.error)
            }
        } else {
            IconButton(onClick = onSettings) {
                Text("⚙", style = MaterialTheme.typography.titleMedium)
            }
        }

        Spacer(modifier = Modifier.weight(1f))

        // Enter / Action button
        FilledTonalButton(
            onClick = onEnter,
            shape = RoundedCornerShape(8.dp),
            contentPadding = PaddingValues(horizontal = 16.dp, vertical = 8.dp),
        ) {
            Text("↵")
        }
    }
}
