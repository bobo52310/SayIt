package com.sayit.android

import android.Manifest
import android.content.pm.PackageManager
import android.os.Bundle
import android.widget.Toast
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Book
import androidx.compose.material.icons.filled.History
import androidx.compose.material.icons.filled.Mic
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.outlined.Book
import androidx.compose.material.icons.outlined.History
import androidx.compose.material.icons.outlined.Mic
import androidx.compose.material.icons.outlined.Settings
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.sayit.android.overlay.FloatingOverlayService
import com.sayit.android.ui.screens.DictionaryScreen
import com.sayit.android.ui.screens.HistoryScreen
import com.sayit.android.ui.screens.SettingsScreen
import com.sayit.android.ui.theme.SayItTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Request mic permission on launch
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO)
            != PackageManager.PERMISSION_GRANTED
        ) {
            ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.RECORD_AUDIO), 100)
        }

        setContent {
            SayItTheme {
                MainScaffold()
            }
        }
    }
}

private data class TabItem(
    val label: String,
    val selectedIcon: ImageVector,
    val unselectedIcon: ImageVector,
)

private val tabs = listOf(
    TabItem("錄音", Icons.Filled.Mic, Icons.Outlined.Mic),
    TabItem("歷史", Icons.Filled.History, Icons.Outlined.History),
    TabItem("辭典", Icons.Filled.Book, Icons.Outlined.Book),
    TabItem("設定", Icons.Filled.Settings, Icons.Outlined.Settings),
)

@Composable
private fun MainScaffold() {
    var selectedTab by remember { mutableIntStateOf(0) }

    Scaffold(
        bottomBar = {
            NavigationBar {
                tabs.forEachIndexed { index, tab ->
                    NavigationBarItem(
                        selected = selectedTab == index,
                        onClick = { selectedTab = index },
                        icon = {
                            Icon(
                                if (selectedTab == index) tab.selectedIcon else tab.unselectedIcon,
                                contentDescription = tab.label,
                            )
                        },
                        label = { Text(tab.label) },
                    )
                }
            }
        }
    ) { padding ->
        Box(modifier = Modifier.padding(padding)) {
            when (selectedTab) {
                0 -> RecordingTab()
                1 -> HistoryScreen()
                2 -> DictionaryScreen()
                3 -> SettingsScreen()
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun RecordingTab() {
    val context = androidx.compose.ui.platform.LocalContext.current
    val settings = remember { com.sayit.android.data.SettingsRepository(context) }
    val hasApiKey = settings.apiKey?.isNotEmpty() == true

    Column(modifier = Modifier.fillMaxSize()) {
        TopAppBar(title = { Text("SayIt") })

        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(16.dp),
            verticalArrangement = Arrangement.Center,
            horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally,
        ) {
            if (!hasApiKey) {
                Text("請先到「設定」頁面輸入 Groq API Key",
                    style = MaterialTheme.typography.bodyLarge)
            } else {
                Text("語音輸入模式", style = MaterialTheme.typography.titleMedium)
                Spacer(modifier = Modifier.height(16.dp))
                Text("🔤 IME 鍵盤：在輸入框切換到 SayIt 鍵盤",
                    style = MaterialTheme.typography.bodyMedium)
                Spacer(modifier = Modifier.height(8.dp))
                Text("🎤 懸浮按鈕：點擊下方啟動",
                    style = MaterialTheme.typography.bodyMedium)
                Spacer(modifier = Modifier.height(24.dp))

                var overlayRunning by remember { mutableStateOf(false) }
                Button(
                    onClick = {
                        if (overlayRunning) {
                            FloatingOverlayService.stop(context)
                            overlayRunning = false
                        } else {
                            if (android.provider.Settings.canDrawOverlays(context)) {
                                FloatingOverlayService.start(context)
                                overlayRunning = true
                            } else {
                                Toast.makeText(context, "請先到設定授權懸浮權限", Toast.LENGTH_SHORT).show()
                            }
                        }
                    },
                    modifier = Modifier.fillMaxWidth(0.6f),
                ) {
                    Text(if (overlayRunning) "停止懸浮按鈕" else "啟動懸浮按鈕")
                }
            }
        }
    }
}
