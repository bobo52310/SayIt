package com.sayit.android

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Bundle
import android.provider.Settings
import android.view.inputmethod.InputMethodManager
import android.widget.Toast
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import com.sayit.android.data.SettingsRepository
import com.sayit.android.overlay.FloatingOverlayService
import com.sayit.android.ui.theme.SayItTheme
import kotlinx.coroutines.launch
import androidx.lifecycle.compose.LifecycleResumeEffect

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            SayItTheme {
                MainScreen()
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun MainScreen() {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val settings = remember { SettingsRepository(context) }
    var apiKey by remember { mutableStateOf(settings.apiKey ?: "") }
    var saved by remember { mutableStateOf(settings.apiKey?.isNotEmpty() == true) }
    val imeEnabled = remember { isImeEnabled(context) }

    Scaffold(
        topBar = { TopAppBar(title = { Text("SayIt") }) }
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            // === API Key ===
            Text("1. 設定 Groq API Key", style = MaterialTheme.typography.titleMedium)
            OutlinedTextField(
                value = apiKey,
                onValueChange = { apiKey = it },
                label = { Text("API Key") },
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

            // === Mode Selection ===
            Text("2. 選擇語音輸入模式", style = MaterialTheme.typography.titleMedium)

            // IME Mode
            OutlinedCard(
                modifier = Modifier.fillMaxWidth(),
            ) {
                Column(modifier = Modifier.padding(16.dp)) {
                    Text("🔤 IME 鍵盤模式", style = MaterialTheme.typography.titleSmall)
                    Text(
                        "切換鍵盤到 SayIt，語音文字直接輸入到輸入框",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.outline,
                    )
                    Spacer(modifier = Modifier.height(8.dp))
                    if (imeEnabled) {
                        Text("✓ 已啟用", color = MaterialTheme.colorScheme.primary)
                    }
                    Button(
                        onClick = { context.startActivity(Intent(Settings.ACTION_INPUT_METHOD_SETTINGS)) },
                        modifier = Modifier.fillMaxWidth(),
                    ) { Text(if (imeEnabled) "管理鍵盤" else "前往啟用鍵盤") }
                }
            }

            // Overlay Mode
            OutlinedCard(
                modifier = Modifier.fillMaxWidth(),
            ) {
                Column(modifier = Modifier.padding(16.dp)) {
                    Text("🎤 懸浮按鈕模式", style = MaterialTheme.typography.titleSmall)
                    Text(
                        "浮動麥克風按鈕，任何畫面都能用，結果複製到剪貼簿",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.outline,
                    )
                    Spacer(modifier = Modifier.height(8.dp))

                    // Re-check on every resume (after returning from permission screen)
                    var hasOverlayPermission by remember { mutableStateOf(Settings.canDrawOverlays(context)) }
                    LifecycleResumeEffect(Unit) {
                        hasOverlayPermission = Settings.canDrawOverlays(context)
                        onPauseOrDispose { }
                    }

                    if (!hasOverlayPermission) {
                        Button(
                            onClick = {
                                val intent = Intent(
                                    Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                    Uri.parse("package:${context.packageName}")
                                )
                                context.startActivity(intent)
                            },
                            modifier = Modifier.fillMaxWidth(),
                            colors = ButtonDefaults.buttonColors(
                                containerColor = MaterialTheme.colorScheme.secondary
                            ),
                        ) { Text("授權懸浮權限") }
                    } else {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.spacedBy(8.dp),
                        ) {
                            Button(
                                onClick = {
                                    val activity = context as? ComponentActivity ?: return@Button
                                    if (ContextCompat.checkSelfPermission(context, Manifest.permission.RECORD_AUDIO)
                                        != PackageManager.PERMISSION_GRANTED) {
                                        ActivityCompat.requestPermissions(activity,
                                            arrayOf(Manifest.permission.RECORD_AUDIO), 100)
                                        Toast.makeText(context, "請先授權麥克風權限", Toast.LENGTH_SHORT).show()
                                    } else {
                                        FloatingOverlayService.start(context)
                                    }
                                },
                                modifier = Modifier.weight(1f),
                            ) { Text("啟動懸浮按鈕") }
                            OutlinedButton(
                                onClick = { FloatingOverlayService.stop(context) },
                                modifier = Modifier.weight(1f),
                            ) { Text("停止") }
                        }
                    }
                }
            }

            Spacer(modifier = Modifier.weight(1f))

            Text(
                "SayIt — 專為台灣用戶打造的語音轉文字工具",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.outline,
                modifier = Modifier.align(Alignment.CenterHorizontally),
            )
        }
    }
}

private fun isImeEnabled(context: Context): Boolean {
    val imm = context.getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
    return imm.enabledInputMethodList.any { it.packageName == context.packageName }
}
