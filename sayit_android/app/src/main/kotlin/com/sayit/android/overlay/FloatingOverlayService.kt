package com.sayit.android.overlay

import android.animation.ValueAnimator
import android.app.*
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.PixelFormat
import android.os.*
import android.util.Log
import android.view.*
import android.view.animation.DecelerateInterpolator
import androidx.compose.animation.*
import androidx.compose.animation.core.*
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material.icons.rounded.Mic
import androidx.compose.material.icons.rounded.Refresh
import androidx.compose.material.icons.rounded.Stop
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.ComposeView
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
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
import kotlinx.coroutines.delay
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
    private var vibrator: Vibrator? = null

    companion object {
        const val CHANNEL_ID = "sayit_overlay"
        const val NOTIFICATION_ID = 1001

        var isRunning: Boolean = false
            private set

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
        vibrator = getSystemService(Vibrator::class.java)

        createNotificationChannel()
        startForeground(
            NOTIFICATION_ID,
            buildNotification(),
            ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE,
        )
        addFloatingButton()
        isRunning = true
        Log.d("FloatingOverlay", "Service started, button added")
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        isRunning = false
        VoiceRecorder.cancel()
        floatingView?.let {
            try { windowManager.removeView(it) } catch (_: Exception) {}
        }
        floatingView = null
        lifecycleRegistry.handleLifecycleEvent(Lifecycle.Event.ON_DESTROY)
        Log.d("FloatingOverlay", "Service destroyed")
        super.onDestroy()
    }

    private fun buzz(durationMs: Long) {
        vibrator?.vibrate(VibrationEffect.createOneShot(durationMs, VibrationEffect.DEFAULT_AMPLITUDE))
    }

    private fun buzzPattern(pattern: LongArray) {
        vibrator?.vibrate(VibrationEffect.createWaveform(pattern, -1))
    }

    private fun addFloatingButton() {
        val displayMetrics = resources.displayMetrics
        val screenWidth = displayMetrics.widthPixels

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            x = screenWidth - 80
            y = (displayMetrics.heightPixels * 0.65).toInt()
        }

        val view = ComposeView(this).apply {
            setViewTreeLifecycleOwner(this@FloatingOverlayService)
            setViewTreeSavedStateRegistryOwner(this@FloatingOverlayService)

            setContent {
                SayItTheme(darkTheme = true) {
                    FloatingPill(
                        state = state,
                        onMicTap = { handleMicTap() },
                        onRetry = { handleMicTap() },
                        onSuccessDismiss = { state.onComplete() },
                        onErrorDismiss = { state.reset() },
                        onCancel = {
                            VoiceRecorder.cancel()
                            state.reset()
                        },
                    )
                }
            }
        }

        var initialX = 0
        var initialY = 0
        var initialTouchX = 0f
        var initialTouchY = 0f
        var isMoved = false

        // Double-tap detection
        val handler = Handler(Looper.getMainLooper())
        var pendingSingleTap: Runnable? = null
        val doubleTapTimeout = 250L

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
                        if (pendingSingleTap != null) {
                            // Second tap within timeout → double tap
                            handler.removeCallbacks(pendingSingleTap!!)
                            pendingSingleTap = null
                            openMainApp()
                        } else {
                            // First tap → wait for possible second tap
                            val singleTap = Runnable {
                                pendingSingleTap = null
                                handleMicTap()
                            }
                            pendingSingleTap = singleTap
                            handler.postDelayed(singleTap, doubleTapTimeout)
                        }
                    } else {
                        val dy = event.rawY - initialTouchY
                        val dx = event.rawX - initialTouchX
                        // Swipe-down to cancel during recording
                        if (state.recordingState == RecordingState.RECORDING
                            && dy > 200 && abs(dx) < 80
                        ) {
                            VoiceRecorder.cancel()
                            state.reset()
                            buzz(30)
                        }
                        // Edge snap
                        snapToEdge(view, params, screenWidth)
                    }
                    true
                }
                else -> false
            }
        }

        floatingView = view
        windowManager.addView(view, params)
    }

    private fun snapToEdge(
        view: ComposeView,
        params: WindowManager.LayoutParams,
        screenWidth: Int,
    ) {
        val centerX = params.x + (view.width / 2)
        val targetX = if (centerX < screenWidth / 2) 0 else screenWidth - view.width

        ValueAnimator.ofInt(params.x, targetX).apply {
            duration = 250
            interpolator = DecelerateInterpolator()
            addUpdateListener {
                params.x = it.animatedValue as Int
                try { windowManager.updateViewLayout(view, params) } catch (_: Exception) {}
            }
            start()
        }
    }

    private fun openMainApp() {
        buzz(30)
        val intent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        startActivity(intent)
    }

    private fun handleMicTap() {
        Log.d("FloatingOverlay", "Mic tapped, state=${state.recordingState}")
        when (state.recordingState) {
            RecordingState.IDLE, RecordingState.ERROR, RecordingState.SUCCESS -> {
                val apiKey = settings.apiKey
                if (apiKey.isNullOrBlank()) {
                    state.onError("請先設定 API Key")
                    buzz(100)
                    return
                }
                state.startRecording()
                buzz(50)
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
                buzz(30)
                VoiceRecorder.stopAndTranscribe(
                    context = this,
                    state = state,
                    apiKey = apiKey,
                    model = settings.whisperModel,
                    language = settings.language,
                    triggerMode = "overlay",
                    output = ClipboardTextOutput(this),
                    enhancementEnabled = settings.enhancementEnabled,
                    llmModel = settings.llmModel,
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

// ─── Morphing Pill Composables ────────────────────────────────────────────

private val PILL_IDLE_SIZE = 48.dp
private val PILL_ACTIVE_WIDTH = 180.dp
private val PILL_ACTIVE_HEIGHT = 52.dp
private val PILL_PROCESS_WIDTH = 160.dp
private val PILL_PROCESS_HEIGHT = 48.dp
private val SPRING_SPEC = spring<Dp>(dampingRatio = 0.7f, stiffness = 300f)

@Composable
private fun FloatingPill(
    state: IMEState,
    onMicTap: () -> Unit,
    onRetry: () -> Unit,
    onSuccessDismiss: () -> Unit,
    onErrorDismiss: () -> Unit,
    onCancel: () -> Unit,
) {
    val rs = state.recordingState
    val isIdle = rs == RecordingState.IDLE

    // Shape morphing
    val targetWidth = when (rs) {
        RecordingState.IDLE -> PILL_IDLE_SIZE
        RecordingState.RECORDING -> PILL_ACTIVE_WIDTH
        RecordingState.SUCCESS -> PILL_PROCESS_WIDTH
        else -> PILL_PROCESS_WIDTH
    }
    val targetHeight = when (rs) {
        RecordingState.IDLE -> PILL_IDLE_SIZE
        RecordingState.RECORDING -> PILL_ACTIVE_HEIGHT
        else -> PILL_PROCESS_HEIGHT
    }
    val targetCorner = when (rs) {
        RecordingState.IDLE -> PILL_IDLE_SIZE / 2
        else -> 24.dp
    }
    val pillWidth by animateDpAsState(targetWidth, SPRING_SPEC, label = "w")
    val pillHeight by animateDpAsState(targetHeight, SPRING_SPEC, label = "h")
    val pillCorner by animateDpAsState(targetCorner, SPRING_SPEC, label = "r")

    // Background color
    val bgColor by animateColorAsState(
        targetValue = when (rs) {
            RecordingState.RECORDING -> MaterialTheme.colorScheme.error
            RecordingState.SUCCESS -> Color(0xFF166534) // dark green
            RecordingState.ERROR -> MaterialTheme.colorScheme.errorContainer
            else -> MaterialTheme.colorScheme.surfaceContainerHighest
        },
        animationSpec = tween(300),
        label = "bg",
    )

    // Idle uses primaryContainer
    val idleBg = MaterialTheme.colorScheme.primaryContainer

    // Auto-dismiss SUCCESS after 1.5s
    if (rs == RecordingState.SUCCESS) {
        LaunchedEffect(Unit) {
            delay(1500)
            onSuccessDismiss()
        }
    }
    // Auto-dismiss ERROR after 4s
    if (rs == RecordingState.ERROR) {
        LaunchedEffect(state.errorMessage) {
            delay(4000)
            onErrorDismiss()
        }
    }

    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        // Recording glow ring
        if (rs == RecordingState.RECORDING) {
            GlowRing(pillWidth, pillHeight, pillCorner)
        }

        Box(
            modifier = Modifier
                .size(pillWidth, pillHeight)
                .shadow(8.dp, RoundedCornerShape(pillCorner))
                .clip(RoundedCornerShape(pillCorner))
                .background(if (isIdle) idleBg else bgColor),
            contentAlignment = Alignment.Center,
        ) {
            AnimatedContent(
                targetState = rs,
                transitionSpec = { fadeIn(tween(200)) togetherWith fadeOut(tween(150)) },
                label = "pill_content",
            ) { currentState ->
                when (currentState) {
                    RecordingState.IDLE -> IdleContent()
                    RecordingState.RECORDING -> RecordingContent(state)
                    RecordingState.TRANSCRIBING -> ProcessingContent("轉錄中")
                    RecordingState.ENHANCING -> ProcessingContent("增強中")
                    RecordingState.SUCCESS -> SuccessContent(state.partialText)
                    RecordingState.ERROR -> ErrorContent(state.errorMessage, onRetry)
                }
            }
        }

        // Error message chip below the pill
        AnimatedVisibility(
            visible = rs == RecordingState.ERROR && !state.errorMessage.isNullOrEmpty(),
            enter = fadeIn() + expandVertically(),
            exit = fadeOut() + shrinkVertically(),
        ) {
            Surface(
                shape = RoundedCornerShape(8.dp),
                color = MaterialTheme.colorScheme.errorContainer,
                modifier = Modifier.padding(top = 4.dp),
            ) {
                Text(
                    text = state.errorMessage ?: "",
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onErrorContainer,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp),
                )
            }
        }
    }
}

@Composable
private fun GlowRing(width: Dp, height: Dp, corner: Dp) {
    val infiniteTransition = rememberInfiniteTransition(label = "glow")
    val glowScale by infiniteTransition.animateFloat(
        initialValue = 1f,
        targetValue = 1.15f,
        animationSpec = infiniteRepeatable(
            animation = tween(1200, easing = EaseInOutSine),
            repeatMode = RepeatMode.Reverse,
        ),
        label = "glow_scale",
    )
    val glowAlpha by infiniteTransition.animateFloat(
        initialValue = 0.3f,
        targetValue = 0f,
        animationSpec = infiniteRepeatable(
            animation = tween(1200, easing = EaseOut),
            repeatMode = RepeatMode.Reverse,
        ),
        label = "glow_alpha",
    )

    Box(
        modifier = Modifier
            .size(width, height)
            .graphicsLayer(scaleX = glowScale, scaleY = glowScale, alpha = glowAlpha)
            .clip(RoundedCornerShape(corner))
            .background(Color(0xFFEF4444)), // red glow
    )
}

// ─── State Content Composables ────────────────────────────────────────────

@Composable
private fun IdleContent() {
    Icon(
        Icons.Rounded.Mic,
        contentDescription = "錄音",
        modifier = Modifier.size(24.dp),
        tint = MaterialTheme.colorScheme.onPrimaryContainer,
    )
}

@Composable
private fun RecordingContent(state: IMEState) {
    val waveform = remember { WaveformState() }
    var barLevels by remember { mutableStateOf(List(5) { 0.05f }) }

    // Drive waveform at ~60fps
    LaunchedEffect(Unit) {
        while (true) {
            withFrameMillis {
                barLevels = waveform.update(state.audioLevel)
            }
        }
    }

    Row(
        modifier = Modifier
            .fillMaxSize()
            .padding(horizontal = 14.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(6.dp),
    ) {
        // Waveform bars
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(3.dp),
            modifier = Modifier.width(32.dp),
        ) {
            barLevels.forEach { level ->
                val barHeight = (4 + level * 24).dp
                Box(
                    modifier = Modifier
                        .width(4.dp)
                        .height(barHeight)
                        .clip(RoundedCornerShape(2.dp))
                        .background(MaterialTheme.colorScheme.onError),
                )
            }
        }

        // Timer
        val seconds = (state.recordingDurationMs / 1000).toInt()
        val timerText = "${seconds / 60}:${String.format("%02d", seconds % 60)}"
        val timerColor = if (seconds >= 55)
            Color(0xFFFB923C) // orange warning
        else
            MaterialTheme.colorScheme.onError.copy(alpha = 0.8f)

        Text(
            text = timerText,
            style = MaterialTheme.typography.labelLarge.copy(
                fontFamily = FontFamily.Monospace,
                letterSpacing = 1.sp,
            ),
            color = timerColor,
            modifier = Modifier.weight(1f),
        )

        // Stop icon
        Icon(
            Icons.Rounded.Stop,
            contentDescription = "停止",
            modifier = Modifier.size(22.dp),
            tint = MaterialTheme.colorScheme.onError,
        )
    }
}

@Composable
private fun ProcessingContent(label: String) {
    Row(
        modifier = Modifier
            .fillMaxSize()
            .padding(horizontal = 14.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.Center,
    ) {
        // Pulsing dots (loading wave)
        val infiniteTransition = rememberInfiniteTransition(label = "dots")
        Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            repeat(5) { i ->
                val dotScale by infiniteTransition.animateFloat(
                    initialValue = 0.6f,
                    targetValue = 1.4f,
                    animationSpec = infiniteRepeatable(
                        animation = tween(600, easing = EaseInOutSine),
                        repeatMode = RepeatMode.Reverse,
                        initialStartOffset = StartOffset(i * 120),
                    ),
                    label = "dot_$i",
                )
                Box(
                    modifier = Modifier
                        .size(6.dp)
                        .graphicsLayer(scaleX = dotScale, scaleY = dotScale)
                        .clip(RoundedCornerShape(3.dp))
                        .background(MaterialTheme.colorScheme.primary),
                )
            }
        }

        Spacer(modifier = Modifier.width(10.dp))

        Text(
            text = label,
            style = MaterialTheme.typography.labelMedium,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.7f),
        )
    }
}

@Composable
private fun SuccessContent(previewText: String) {
    // Checkmark fade-in + text preview
    val alpha = remember { Animatable(0f) }
    LaunchedEffect(Unit) {
        alpha.animateTo(1f, tween(300))
    }

    Row(
        modifier = Modifier
            .fillMaxSize()
            .padding(horizontal = 14.dp)
            .alpha(alpha.value),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.Center,
    ) {
        Icon(
            Icons.Rounded.Check,
            contentDescription = "成功",
            modifier = Modifier.size(20.dp),
            tint = Color(0xFF4ADE80), // green-400
        )

        if (previewText.isNotEmpty()) {
            Spacer(modifier = Modifier.width(8.dp))
            Text(
                text = previewText,
                style = MaterialTheme.typography.labelSmall,
                color = Color.White.copy(alpha = 0.9f),
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                modifier = Modifier.widthIn(max = 100.dp),
            )
        }
    }
}

@Composable
private fun ErrorContent(
    errorMessage: String?,
    onRetry: () -> Unit,
) {
    // Shake animation
    val shakeOffset = remember { Animatable(0f) }
    LaunchedEffect(errorMessage) {
        shakeOffset.animateTo(
            0f,
            animationSpec = keyframes {
                durationMillis = 400
                0f at 0
                -4f at 80
                4f at 160
                -3f at 240
                2f at 320
                0f at 400
            },
        )
    }

    Row(
        modifier = Modifier
            .fillMaxSize()
            .padding(horizontal = 14.dp)
            .graphicsLayer(translationX = shakeOffset.value * 3f),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.Center,
    ) {
        // Scattered dots
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            repeat(3) {
                Box(
                    modifier = Modifier
                        .size(5.dp)
                        .clip(RoundedCornerShape(2.5.dp))
                        .background(Color(0xFFF97316)), // orange
                )
            }
        }

        Spacer(modifier = Modifier.weight(1f))

        // Retry button — click is handled by parent touch listener,
        // so we use the onRetry callback via the composable state
        Icon(
            Icons.Rounded.Refresh,
            contentDescription = "重試",
            modifier = Modifier.size(20.dp),
            tint = Color(0xFFF97316),
        )
    }
}
