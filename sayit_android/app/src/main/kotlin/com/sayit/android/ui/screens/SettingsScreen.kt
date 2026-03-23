package com.sayit.android.ui.screens

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.provider.Settings
import android.view.inputmethod.InputMethodManager
import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.LifecycleResumeEffect
import com.sayit.android.data.SettingsRepository
import com.sayit.android.overlay.FloatingOverlayService
import kotlinx.coroutines.launch

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SettingsScreen() {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val settings = remember { SettingsRepository(context) }
    var apiKey by remember { mutableStateOf(settings.apiKey ?: "") }
    var saved by remember { mutableStateOf(settings.apiKey?.isNotEmpty() == true) }
    val imeEnabled = remember { isImeEnabled(context) }

    Column(modifier = Modifier.fillMaxSize()) {
        TopAppBar(title = { Text("設定") })

        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            // API Key
            Text("Groq API Key", style = MaterialTheme.typography.titleSmall)
            OutlinedTextField(
                value = apiKey,
                onValueChange = { apiKey = it },
                placeholder = { Text("gsk_...") },
                modifier = Modifier.fillMaxWidth(),
                singleLine = true,
            )
            Button(
                onClick = {
                    scope.launch {
                        settings.setApiKey(apiKey.trim())
                        saved = true
                    }
                },
                modifier = Modifier.fillMaxWidth(),
            ) { Text("儲存 API Key") }
            if (saved) {
                Text("✓ API Key 已儲存", color = MaterialTheme.colorScheme.primary)
            }

            HorizontalDivider()

            // Whisper Model
            Text("Whisper 模型", style = MaterialTheme.typography.titleSmall)
            SegmentedButton(
                options = listOf("Large v3" to "whisper-large-v3", "Turbo" to "whisper-large-v3-turbo"),
                selected = settings.whisperModel,
                onSelect = { scope.launch { settings.setWhisperModel(it) } },
            )

            HorizontalDivider()

            // IME
            Text("IME 鍵盤模式", style = MaterialTheme.typography.titleSmall)
            if (imeEnabled) Text("✓ 已啟用", color = MaterialTheme.colorScheme.primary)
            OutlinedButton(
                onClick = { context.startActivity(Intent(Settings.ACTION_INPUT_METHOD_SETTINGS)) },
                modifier = Modifier.fillMaxWidth(),
            ) { Text(if (imeEnabled) "管理鍵盤" else "前往啟用鍵盤") }

            HorizontalDivider()

            // Overlay
            Text("懸浮按鈕模式", style = MaterialTheme.typography.titleSmall)
            var hasOverlayPermission by remember { mutableStateOf(Settings.canDrawOverlays(context)) }
            LifecycleResumeEffect(Unit) {
                hasOverlayPermission = Settings.canDrawOverlays(context)
                onPauseOrDispose { }
            }

            if (!hasOverlayPermission) {
                OutlinedButton(
                    onClick = {
                        context.startActivity(Intent(
                            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                            Uri.parse("package:${context.packageName}")
                        ))
                    },
                    modifier = Modifier.fillMaxWidth(),
                ) { Text("授權懸浮權限") }
            } else {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                ) {
                    Button(
                        onClick = { FloatingOverlayService.start(context) },
                        modifier = Modifier.weight(1f),
                    ) { Text("啟動懸浮按鈕") }
                    OutlinedButton(
                        onClick = { FloatingOverlayService.stop(context) },
                        modifier = Modifier.weight(1f),
                    ) { Text("停止") }
                }
            }

            Spacer(modifier = Modifier.weight(1f))
            Text(
                "SayIt v0.1.0 — 專為台灣用戶打造",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.outline,
                modifier = Modifier.align(Alignment.CenterHorizontally),
            )
        }
    }
}

@Composable
private fun SegmentedButton(
    options: List<Pair<String, String>>,
    selected: String,
    onSelect: (String) -> Unit,
) {
    SingleChoiceSegmentedButtonRow(modifier = Modifier.fillMaxWidth()) {
        options.forEachIndexed { index, (label, value) ->
            SegmentedButton(
                selected = selected == value,
                onClick = { onSelect(value) },
                shape = SegmentedButtonDefaults.itemShape(index, options.size),
            ) { Text(label) }
        }
    }
}

private fun isImeEnabled(context: Context): Boolean {
    val imm = context.getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
    return imm.enabledInputMethodList.any { it.packageName == context.packageName }
}
