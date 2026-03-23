package com.sayit.android.ui.screens

import android.content.Intent
import android.net.Uri
import android.provider.Settings
import android.widget.Toast
import androidx.compose.animation.animateContentSize
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Mic
import androidx.compose.material.icons.filled.Stop
import androidx.compose.material.icons.outlined.CheckCircle
import androidx.compose.material.icons.outlined.TouchApp
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.LifecycleResumeEffect
import com.sayit.android.accessibility.SayItAccessibilityService
import com.sayit.android.data.SettingsRepository
import com.sayit.android.data.db.AppDatabase
import com.sayit.android.data.db.DailyUsage
import com.sayit.android.data.db.DashboardStats
import com.sayit.android.overlay.FloatingOverlayService

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun DashboardScreen(onNavigateToSettings: () -> Unit = {}) {
    val context = LocalContext.current
    val db = remember { AppDatabase.getInstance(context) }
    val settings = remember { SettingsRepository(context) }
    var stats by remember { mutableStateOf(DashboardStats()) }
    var dailyUsage by remember { mutableStateOf<List<DailyUsage>>(emptyList()) }
    var overlayRunning by remember { mutableStateOf(FloatingOverlayService.isRunning) }
    var hasOverlayPermission by remember { mutableStateOf(Settings.canDrawOverlays(context)) }
    var a11yEnabled by remember { mutableStateOf(SayItAccessibilityService.isEnabled) }

    LaunchedEffect(Unit) {
        stats = db.getDashboardStats()
        dailyUsage = db.getDailyUsageCounts(30)
    }

    // Refresh permission & overlay state when returning from system settings
    LifecycleResumeEffect(Unit) {
        hasOverlayPermission = Settings.canDrawOverlays(context)
        overlayRunning = FloatingOverlayService.isRunning
        a11yEnabled = SayItAccessibilityService.isEnabled
        onPauseOrDispose { }
    }

    Scaffold(
        topBar = { TopAppBar(title = { Text("儀表板") }) },
        floatingActionButton = {
            ExtendedFloatingActionButton(
                onClick = {
                    if (overlayRunning) {
                        FloatingOverlayService.stop(context)
                        overlayRunning = false
                    } else {
                        if (!hasOverlayPermission) {
                            Toast.makeText(context, "請先授權懸浮權限", Toast.LENGTH_SHORT).show()
                            context.startActivity(Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:${context.packageName}")
                            ))
                        } else if (settings.apiKey.isNullOrBlank()) {
                            Toast.makeText(context, "請先設定 API Key", Toast.LENGTH_SHORT).show()
                            onNavigateToSettings()
                        } else {
                            FloatingOverlayService.start(context)
                            overlayRunning = true
                        }
                    }
                },
                containerColor = if (overlayRunning)
                    MaterialTheme.colorScheme.error
                else
                    MaterialTheme.colorScheme.primaryContainer,
                icon = {
                    Icon(
                        if (overlayRunning) Icons.Filled.Stop else Icons.Filled.Mic,
                        contentDescription = null,
                    )
                },
                text = {
                    Text(if (overlayRunning) "停止懸浮" else "啟動語音")
                },
                modifier = Modifier.animateContentSize(),
            )
        },
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            // Onboarding & setup guidance
            val hasApiKey = settings.apiKey?.isNotEmpty() == true
            val allSetup = hasApiKey && hasOverlayPermission && a11yEnabled
            val isFirstTime = stats.totalUsageCount == 0

            if (isFirstTime) {
                // Setup checklist card
                Card(
                    colors = CardDefaults.cardColors(
                        containerColor = if (allSetup)
                            MaterialTheme.colorScheme.tertiaryContainer
                        else
                            MaterialTheme.colorScheme.primaryContainer,
                    ),
                ) {
                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(16.dp),
                        verticalArrangement = Arrangement.spacedBy(10.dp),
                    ) {
                        if (allSetup) {
                            // All done — ready to go!
                            Row(
                                verticalAlignment = androidx.compose.ui.Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(8.dp),
                            ) {
                                Icon(
                                    Icons.Outlined.CheckCircle,
                                    contentDescription = null,
                                    tint = MaterialTheme.colorScheme.onTertiaryContainer,
                                )
                                Text(
                                    "準備就緒！",
                                    style = MaterialTheme.typography.titleMedium.copy(
                                        fontWeight = FontWeight.Bold,
                                    ),
                                    color = MaterialTheme.colorScheme.onTertiaryContainer,
                                )
                            }
                            Text(
                                "點右下角「啟動語音」按鈕，懸浮麥克風就會出現在螢幕上。" +
                                    "切換到任何 App，點擊它即可語音輸入！",
                                style = MaterialTheme.typography.bodyMedium,
                                color = MaterialTheme.colorScheme.onTertiaryContainer,
                            )
                        } else {
                            // Still has pending steps
                            Row(
                                verticalAlignment = androidx.compose.ui.Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(8.dp),
                            ) {
                                Icon(
                                    Icons.Outlined.TouchApp,
                                    contentDescription = null,
                                    tint = MaterialTheme.colorScheme.onPrimaryContainer,
                                )
                                Text(
                                    "快速上手",
                                    style = MaterialTheme.typography.titleMedium.copy(
                                        fontWeight = FontWeight.Bold,
                                    ),
                                    color = MaterialTheme.colorScheme.onPrimaryContainer,
                                )
                            }

                            // Step checklist
                            SetupStepRow(
                                done = hasApiKey,
                                text = "設定 Groq API Key",
                                actionLabel = "前往設定",
                                onAction = onNavigateToSettings,
                            )
                            SetupStepRow(
                                done = hasOverlayPermission,
                                text = "授權懸浮視窗權限",
                                actionLabel = "前往授權",
                                onAction = {
                                    context.startActivity(Intent(
                                        Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                        Uri.parse("package:${context.packageName}")
                                    ))
                                },
                            )
                            SetupStepRow(
                                done = a11yEnabled,
                                text = "開啟無障礙服務（自動填入）",
                                actionLabel = "前往開啟",
                                onAction = {
                                    context.startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
                                },
                            )
                        }
                    }
                }
            } else {
                // Returning user — only show warnings for missing config
                if (!hasApiKey) {
                    Card(
                        colors = CardDefaults.cardColors(
                            containerColor = MaterialTheme.colorScheme.errorContainer,
                        ),
                    ) {
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(16.dp),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = androidx.compose.ui.Alignment.CenterVertically,
                        ) {
                            Text(
                                "請先設定 Groq API Key",
                                color = MaterialTheme.colorScheme.onErrorContainer,
                                modifier = Modifier.weight(1f),
                            )
                            TextButton(onClick = onNavigateToSettings) {
                                Text("前往設定")
                            }
                        }
                    }
                }

                if (!a11yEnabled) {
                    Card(
                        colors = CardDefaults.cardColors(
                            containerColor = MaterialTheme.colorScheme.secondaryContainer,
                        ),
                    ) {
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(16.dp),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = androidx.compose.ui.Alignment.CenterVertically,
                        ) {
                            Text(
                                "開啟無障礙服務，辨識結果自動填入輸入框",
                                color = MaterialTheme.colorScheme.onSecondaryContainer,
                                style = MaterialTheme.typography.bodySmall,
                                modifier = Modifier.weight(1f),
                            )
                            TextButton(onClick = {
                                context.startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
                            }) {
                                Text("前往開啟")
                            }
                        }
                    }
                }
            }

            // Row 1
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(12.dp),
            ) {
                StatCard("總口述時間", formatDuration(stats.totalDictationMs), Modifier.weight(1f))
                StatCard("口述字數", "${stats.totalCharCount} 字", Modifier.weight(1f))
            }

            // Row 2
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(12.dp),
            ) {
                StatCard("節省時間", formatTimeSaved(stats.totalCharCount, stats.totalDictationMs), Modifier.weight(1f))
                StatCard("總使用次數", "${stats.totalUsageCount} 次", Modifier.weight(1f))
            }

            // Row 3
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(12.dp),
            ) {
                val avgChars = if (stats.totalUsageCount > 0)
                    stats.totalCharCount / stats.totalUsageCount
                else 0
                StatCard("平均每次字數", "$avgChars 字", Modifier.weight(1f))
                StatCard(
                    label = "今日使用",
                    value = "${stats.todayUsageCount} 次",
                    modifier = Modifier.weight(1f),
                    subtitle = "${stats.todayCharCount} 字",
                )
            }

            // Daily trend chart
            DailyTrendCard(dailyUsage)

            // Bottom spacer so FAB doesn't cover last card
            Spacer(modifier = Modifier.height(72.dp))
        }
    }
}

@Composable
private fun StatCard(
    label: String,
    value: String,
    modifier: Modifier = Modifier,
    subtitle: String? = null,
) {
    Card(
        modifier = modifier,
        colors = CardDefaults.cardColors(
            containerColor = MaterialTheme.colorScheme.surfaceContainerHigh,
        ),
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            Text(
                text = label,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            Spacer(modifier = Modifier.height(8.dp))
            Text(
                text = value,
                style = MaterialTheme.typography.headlineSmall,
            )
            if (subtitle != null) {
                Spacer(modifier = Modifier.height(2.dp))
                Text(
                    text = subtitle,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
        }
    }
}

@Composable
private fun SetupStepRow(
    done: Boolean,
    text: String,
    actionLabel: String,
    onAction: () -> Unit,
) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = androidx.compose.ui.Alignment.CenterVertically,
    ) {
        Text(
            text = if (done) "✓" else "○",
            style = MaterialTheme.typography.bodyMedium,
            color = if (done)
                MaterialTheme.colorScheme.onPrimaryContainer
            else
                MaterialTheme.colorScheme.onPrimaryContainer.copy(alpha = 0.5f),
            modifier = Modifier.width(20.dp),
        )
        Text(
            text = text,
            style = MaterialTheme.typography.bodyMedium,
            color = if (done)
                MaterialTheme.colorScheme.onPrimaryContainer.copy(alpha = 0.6f)
            else
                MaterialTheme.colorScheme.onPrimaryContainer,
            modifier = Modifier.weight(1f),
        )
        if (!done) {
            TextButton(onClick = onAction) {
                Text(actionLabel)
            }
        }
    }
}

@Composable
private fun DailyTrendCard(dailyUsage: List<DailyUsage>) {
    Card(
        modifier = Modifier.fillMaxWidth(),
        colors = CardDefaults.cardColors(
            containerColor = MaterialTheme.colorScheme.surfaceContainerHigh,
        ),
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            Text("每日使用趨勢", style = MaterialTheme.typography.titleMedium)
            Text(
                "最近 30 天",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            Spacer(modifier = Modifier.height(16.dp))

            if (dailyUsage.all { it.count == 0 }) {
                Text(
                    "尚無資料",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.outline,
                )
            } else {
                val barColor = MaterialTheme.colorScheme.primary
                val maxCount = dailyUsage.maxOf { it.count }.coerceAtLeast(1)

                Canvas(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(120.dp),
                ) {
                    val barWidth = size.width / dailyUsage.size
                    val gap = 2.dp.toPx()
                    val cornerRadius = CornerRadius(2.dp.toPx())

                    dailyUsage.forEachIndexed { index, usage ->
                        val barHeight = (usage.count.toFloat() / maxCount) * size.height

                        if (barHeight > 0f) {
                            drawRoundRect(
                                color = barColor,
                                topLeft = Offset(
                                    x = index * barWidth + gap / 2,
                                    y = size.height - barHeight,
                                ),
                                size = Size(
                                    width = (barWidth - gap).coerceAtLeast(1f),
                                    height = barHeight,
                                ),
                                cornerRadius = cornerRadius,
                            )
                        }
                    }
                }
            }
        }
    }
}

private fun formatDuration(ms: Long): String {
    val totalMinutes = ms / 60_000
    return if (totalMinutes < 60) {
        "$totalMinutes 分鐘"
    } else {
        val hours = totalMinutes / 60
        val minutes = totalMinutes % 60
        "$hours 小時 $minutes 分鐘"
    }
}

private fun formatTimeSaved(totalChars: Long, dictationMs: Long): String {
    val typingTimeMin = totalChars / 30.0
    val dictationMin = dictationMs / 60_000.0
    val savedMin = (typingTimeMin - dictationMin).coerceAtLeast(0.0).toLong()

    return if (savedMin < 60) {
        "$savedMin 分鐘"
    } else {
        val hours = savedMin / 60
        val minutes = savedMin % 60
        "$hours 小時 $minutes 分鐘"
    }
}
