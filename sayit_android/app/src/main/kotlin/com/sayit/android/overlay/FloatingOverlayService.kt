package com.sayit.android.overlay

import android.app.*
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.PixelFormat
import android.os.IBinder
import android.util.Log
import android.view.*
import android.widget.Toast
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.*
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.scale
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.platform.ComposeView
import androidx.lifecycle.*
import androidx.lifecycle.setViewTreeLifecycleOwner
import androidx.savedstate.SavedStateRegistry
import androidx.savedstate.SavedStateRegistryController
import androidx.savedstate.SavedStateRegistryOwner
import androidx.savedstate.setViewTreeSavedStateRegistryOwner
import com.sayit.android.MainActivity
import com.sayit.android.data.SettingsRepository
import com.sayit.android.ime.*
import com.sayit.android.ui.theme.SayItTheme
import kotlin.math.abs

class FloatingOverlayService : Service(),
    LifecycleOwner,
    SavedStateRegistryOwner {

    private val lifecycleRegistry = LifecycleRegistry(this)
    override val lifecycle: Lifecycle get() = lifecycleRegistry

    private val savedStateRegistryController = SavedStateRegistryController.create(this)
    override val savedStateRegistry: SavedStateRegistry
        get() = savedStateRegistryController.savedStateRegistry

    private lateinit var windowManager: WindowManager
    private lateinit var settings: SettingsRepository
    private var floatingView: ComposeView? = null
    private val state = IMEState()

    companion object {
        const val CHANNEL_ID = "sayit_overlay"
        const val NOTIFICATION_ID = 1001

        fun start(context: Context) {
            val intent = Intent(context, FloatingOverlayService::class.java)
            context.startForegroundService(intent)
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, FloatingOverlayService::class.java))
        }
    }

    override fun onCreate() {
        super.onCreate()
        savedStateRegistryController.performRestore(null)
        lifecycleRegistry.handleLifecycleEvent(Lifecycle.Event.ON_RESUME)

        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        settings = SettingsRepository(this)

        createNotificationChannel()
        // 必須用 MICROPHONE type 才能在 service 中錄音（Android 14+）
        startForeground(
            NOTIFICATION_ID,
            buildNotification(),
            ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE,
        )
        addFloatingButton()
        Log.d("FloatingOverlay", "Service started, button added")
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        VoiceRecorder.cancel()
        floatingView?.let {
            try { windowManager.removeView(it) } catch (_: Exception) {}
        }
        floatingView = null
        lifecycleRegistry.handleLifecycleEvent(Lifecycle.Event.ON_DESTROY)
        Log.d("FloatingOverlay", "Service destroyed")
        super.onDestroy()
    }

    private fun addFloatingButton() {
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT,
        ).apply {
            // 預設位置：右側中下方，方便單手操作
            val displayMetrics = resources.displayMetrics
            gravity = Gravity.TOP or Gravity.START
            x = displayMetrics.widthPixels - 80  // 靠右
            y = (displayMetrics.heightPixels * 0.65).toInt()  // 畫面 65% 高度
        }

        val view = ComposeView(this).apply {
            setViewTreeLifecycleOwner(this@FloatingOverlayService)
            setViewTreeSavedStateRegistryOwner(this@FloatingOverlayService)

            setContent {
                SayItTheme(darkTheme = true) {
                    FloatingContent(
                        state = state,
                        onMicTap = { handleMicTap() },
                    )
                }
            }
        }

        // Handle drag via touch listener (more reliable than Compose gesture in overlay)
        var initialX = 0
        var initialY = 0
        var initialTouchX = 0f
        var initialTouchY = 0f
        var isMoved = false

        view.setOnTouchListener { _, event ->
            when (event.action) {
                MotionEvent.ACTION_DOWN -> {
                    initialX = params.x
                    initialY = params.y
                    initialTouchX = event.rawX
                    initialTouchY = event.rawY
                    isMoved = false
                    true
                }
                MotionEvent.ACTION_MOVE -> {
                    val dx = event.rawX - initialTouchX
                    val dy = event.rawY - initialTouchY
                    if (abs(dx) > 5 || abs(dy) > 5) {
                        isMoved = true
                        params.x = initialX + dx.toInt()
                        params.y = initialY + dy.toInt()
                        windowManager.updateViewLayout(view, params)
                    }
                    true
                }
                MotionEvent.ACTION_UP -> {
                    if (!isMoved) {
                        // It was a tap, not a drag
                        handleMicTap()
                    }
                    true
                }
                else -> false
            }
        }

        floatingView = view
        windowManager.addView(view, params)
    }

    private fun handleMicTap() {
        Log.d("FloatingOverlay", "Mic tapped, state=${state.recordingState}")
        when (state.recordingState) {
            RecordingState.IDLE, RecordingState.ERROR -> {
                val apiKey = settings.apiKey
                if (apiKey.isNullOrBlank()) {
                    state.onError("請先設定 API Key")
                    return
                }
                state.startRecording()
                VoiceRecorder.start(
                    context = this,
                    state = state,
                    apiKey = apiKey,
                    model = settings.whisperModel,
                    language = settings.language,
                    output = ClipboardTextOutput(this),
                )
            }
            RecordingState.RECORDING -> {
                val apiKey = settings.apiKey ?: ""
                VoiceRecorder.stopAndTranscribe(
                    context = this,
                    state = state,
                    apiKey = apiKey,
                    model = settings.whisperModel,
                    language = settings.language,
                    triggerMode = "overlay",
                    output = ClipboardTextOutput(this),
                )
            }
            else -> {}
        }
    }

    private fun createNotificationChannel() {
        val channel = NotificationChannel(
            CHANNEL_ID,
            "SayIt 語音輸入",
            NotificationManager.IMPORTANCE_LOW,
        ).apply { description = "語音輸入懸浮按鈕運行中" }
        getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }

    private fun buildNotification(): Notification {
        val intent = PendingIntent.getActivity(
            this, 0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE,
        )

        return Notification.Builder(this, CHANNEL_ID)
            .setContentTitle("SayIt 語音輸入")
            .setContentText("懸浮按鈕運行中")
            .setSmallIcon(android.R.drawable.ic_btn_speak_now)
            .setContentIntent(intent)
            .setOngoing(true)
            .build()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == "STOP") {
            stopSelf()
            return START_NOT_STICKY
        }
        return START_STICKY
    }
}

@Composable
private fun FloatingContent(
    state: IMEState,
    onMicTap: () -> Unit,
) {
    val isRecording = state.recordingState == RecordingState.RECORDING
    val isProcessing = state.recordingState == RecordingState.TRANSCRIBING ||
            state.recordingState == RecordingState.ENHANCING
    val isError = state.recordingState == RecordingState.ERROR
    val expanded = isRecording || isProcessing || isError

    val bgColor by animateColorAsState(
        targetValue = when {
            isRecording -> MaterialTheme.colorScheme.error
            isProcessing -> MaterialTheme.colorScheme.surfaceContainerHighest
            else -> MaterialTheme.colorScheme.primary
        },
        label = "fab_bg"
    )

    val pulseScale by rememberInfiniteTransition(label = "pulse").animateFloat(
        initialValue = 1f,
        targetValue = if (isRecording) 1.1f else 1f,
        animationSpec = infiniteRepeatable(
            animation = tween(600, easing = EaseInOutSine),
            repeatMode = RepeatMode.Reverse,
        ),
        label = "scale",
    )

    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        // Status text (expanded only)
        if (expanded) {
            Surface(
                shape = RoundedCornerShape(12.dp),
                color = MaterialTheme.colorScheme.surfaceContainer,
                tonalElevation = 4.dp,
                modifier = Modifier.padding(bottom = 4.dp),
            ) {
                Text(
                    text = when (state.recordingState) {
                        RecordingState.RECORDING -> "錄音中..."
                        RecordingState.TRANSCRIBING -> "轉錄中..."
                        RecordingState.ENHANCING -> "增強中..."
                        RecordingState.ERROR -> state.errorMessage ?: "錯誤"
                        else -> ""
                    },
                    style = MaterialTheme.typography.labelSmall,
                    color = if (isError) MaterialTheme.colorScheme.error
                    else MaterialTheme.colorScheme.onSurface,
                    textAlign = TextAlign.Center,
                    modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp),
                )
            }
        }

        // Mic FAB — click handled by parent touch listener
        Box(
            modifier = Modifier
                .size(56.dp)
                .scale(if (isRecording) pulseScale else 1f)
                .shadow(8.dp, CircleShape)
                .clip(CircleShape)
                .background(bgColor),
            contentAlignment = Alignment.Center,
        ) {
            if (isProcessing) {
                CircularProgressIndicator(
                    modifier = Modifier.size(24.dp),
                    strokeWidth = 3.dp,
                    color = MaterialTheme.colorScheme.primary,
                )
            } else {
                Text(
                    text = if (isRecording) "⏹" else "🎤",
                    style = MaterialTheme.typography.titleLarge,
                )
            }
        }
    }
}
