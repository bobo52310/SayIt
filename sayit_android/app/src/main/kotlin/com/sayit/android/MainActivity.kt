package com.sayit.android

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.provider.Settings
import android.view.inputmethod.InputMethodManager
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import com.sayit.android.data.SettingsRepository
import com.sayit.android.ui.theme.SayItTheme
import kotlinx.coroutines.launch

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
    var apiKeyVisible by remember { mutableStateOf(false) }
    val imeEnabled = remember { isImeEnabled(context) }
    var saved by remember { mutableStateOf(false) }

    Scaffold(
        topBar = {
            TopAppBar(title = { Text("SayIt") })
        }
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            // Step 1: API Key
            Text("1. 設定 Groq API Key", style = MaterialTheme.typography.titleMedium)
            OutlinedTextField(
                value = apiKey,
                onValueChange = { apiKey = it },
                label = { Text("API Key") },
                placeholder = { Text("gsk_...") },
                modifier = Modifier.fillMaxWidth(),
                singleLine = true,
                trailingIcon = {
                    Row {
                        IconButton(onClick = { apiKeyVisible = !apiKeyVisible }) {
                            Text(if (apiKeyVisible) "隱藏" else "顯示")
                        }
                        IconButton(onClick = {
                            scope.launch {
                                settings.setApiKey(apiKey.trim())
                                saved = true
                            }
                        }) {
                            Text("儲存")
                        }
                    }
                }
            )
            if (saved || (settings.apiKey?.isNotEmpty() == true)) {
                Text("✓ API Key 已儲存", color = MaterialTheme.colorScheme.primary)
            }

            HorizontalDivider()

            // Step 2: Enable IME
            Text("2. 啟用 SayIt 鍵盤", style = MaterialTheme.typography.titleMedium)
            if (imeEnabled) {
                Text("✓ SayIt 鍵盤已啟用", color = MaterialTheme.colorScheme.primary)
            } else {
                Text("請在系統設定中啟用「SayIt 語音輸入」鍵盤")
            }
            Button(
                onClick = {
                    context.startActivity(Intent(Settings.ACTION_INPUT_METHOD_SETTINGS))
                },
                modifier = Modifier.fillMaxWidth()
            ) {
                Text(if (imeEnabled) "管理鍵盤設定" else "前往啟用鍵盤")
            }

            HorizontalDivider()

            // Step 3: Switch to IME
            Text("3. 切換到 SayIt 鍵盤", style = MaterialTheme.typography.titleMedium)
            Text("在任何 App 的輸入框，切換鍵盤到「SayIt 語音輸入」即可使用")
            Button(
                onClick = {
                    val imm = context.getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
                    imm.showInputMethodPicker()
                },
                modifier = Modifier.fillMaxWidth()
            ) {
                Text("切換鍵盤")
            }

            Spacer(modifier = Modifier.weight(1f))

            // App info
            Text(
                "SayIt — 專為台灣用戶打造的語音轉文字工具",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.outline,
                modifier = Modifier.align(Alignment.CenterHorizontally)
            )
        }
    }
}

private fun isImeEnabled(context: Context): Boolean {
    val imm = context.getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
    return imm.enabledInputMethodList.any {
        it.packageName == context.packageName
    }
}
