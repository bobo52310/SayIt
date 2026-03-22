# SayIt Mobile 可行性評估報告

> **日期**: 2026-03-22
> **評估範圍**: 以 Flutter 框架開發 Android + iOS 版本，完整功能對齊桌面版
> **技術決策**: 全部用 Dart 重寫，不使用 Rust FFI

---

## 1. 結論摘要

| 面向 | 結論 |
|------|------|
| 框架選擇 | **Flutter**（Dart，iOS + Android 共用程式碼） |
| 核心功能（錄音 + 轉文字 + 歷史）| **完全可行** |
| AI 增強 + 辭典 | **完全可行** |
| 全局快捷鍵觸發 | **不可行** — iOS/Android 不允許系統級鍵盤攔截 |
| 模擬貼上（Cmd+V）| **不可行** — 無法模擬鍵盤事件 |
| 焦點文字欄位讀取 | **不可行** — 無系統級 Accessibility API |
| 鍵盤品質監控 | **不可行** — 無系統級鍵盤監控 |
| UI 雙視窗架構 | **不適用** — 需改為單頁 app |
| 預估工作量 | 大型全新專案（非漸進式移植） |

**可移植功能佔比**: 桌面版 16 項功能中，11 項可完整或部分移植（69%），5 項因 mobile OS 安全限制不可行。

---

## 2. 功能對照表

### 2.1 完全可行（直接重寫）

| 桌面功能 | 桌面實作 | Flutter 實作方案 |
|---------|---------|-----------------|
| 麥克風錄音 + 波形視覺化 | `audio_recorder.rs` (cpal + rustfft) | `record` 套件 + `CustomPainter` 波形 widget |
| Groq API 語音轉文字 | `transcription.rs` (reqwest multipart) | `dio` multipart upload → Groq Whisper API |
| AI 文字增強 | `enhancer.ts` (Groq Chat API) | `dio` → Groq Chat Completions API |
| 幻覺偵測 | `hallucinationDetector.ts` | Dart 純邏輯重寫（字串比對 + 規則引擎） |
| 轉錄歷史記錄 | `useHistoryStore.ts` + SQLite | `drift` 或 `sqflite` |
| 智慧辭典 / 詞彙學習 | `useVocabularyStore.ts` + `vocabularyAnalyzer.ts` | Dart 重寫 + SQLite |
| 設定持久化 | `tauri-plugin-store` | `shared_preferences` 或 `hive` |
| 音效回饋（開始/停止/錯誤）| `sound_feedback.rs` (AudioToolbox/PlaySound) | `audioplayers` 套件 |
| 剪貼簿複製 | `clipboard_paste.rs` (arboard) | Flutter 內建 `Clipboard.setData()` |
| Sentry 錯誤追蹤 | `sentry` (Rust) + `@sentry/vue` | `sentry_flutter` |
| 多語系 (i18n) | `vue-i18n` | `flutter_localizations` + `intl` |

### 2.2 部分可行（需調整設計）

| 桌面功能 | 限制 | Mobile 替代方案 |
|---------|------|----------------|
| 系統音量靜音/恢復 | iOS 限制 app 直接控制硬體音量 | Android: `AudioManager.adjustStreamVolume()` / iOS: `AVAudioSession` 降低 app 音量 |
| 剪貼簿「貼上」操作 | 無法模擬系統鍵盤事件 | 改為「已複製到剪貼簿」toast 提示，使用者手動貼上 |

### 2.3 不可行（需移除或徹底重新設計）

| 桌面功能 | 不可行原因 | 替代方案 |
|---------|-----------|---------|
| 全局快捷鍵（fn/option 長按錄音）| iOS/Android 禁止 app 攔截系統鍵盤事件 | App 內 FAB 按鈕（按住錄音 / 點擊切換）|
| 鍵盤品質監控（偵測 Backspace 次數）| 無系統級鍵盤事件存取 | 移除，或在 app 內文字欄位監控使用者修改次數 |
| 焦點文字欄位讀取 | 無系統級 Accessibility API（AXUIElement）| 移除（mobile 不需要跨 app 讀取文字）|
| HUD 浮動視窗 | Mobile 不支援多視窗疊加 | 改為 app 內錄音狀態 UI（浮動按鈕 + 底部 sheet）|
| 開機自動啟動 | Mobile 無此概念 | 移除 |
| 桌面自動更新 | App Store / Play Store 處理 | 移除（由商店管理）|
| System Tray 圖示 | Mobile 無 system tray | Android: persistent notification / iOS: 無直接對應 |

---

## 3. Flutter 架構設計

### 3.1 專案結構

```
sayit_mobile/
├── lib/
│   ├── main.dart                      # App 進入點
│   ├── app.dart                       # MaterialApp + GoRouter
│   │
│   ├── core/                          # 共用基礎設施
│   │   ├── api/
│   │   │   ├── groq_client.dart       # Groq API client (dio)
│   │   │   └── api_models.dart        # API request/response models
│   │   ├── database/
│   │   │   ├── app_database.dart      # drift database class
│   │   │   ├── tables.dart            # SQLite table definitions
│   │   │   └── daos/                  # Data Access Objects
│   │   ├── storage/
│   │   │   └── settings_storage.dart  # shared_preferences wrapper
│   │   └── audio/
│   │       ├── audio_recorder.dart    # 錄音服務
│   │       ├── audio_player.dart      # 音效播放
│   │       └── waveform_analyzer.dart # FFT 波形分析
│   │
│   ├── features/                      # 功能模組（按頁面分）
│   │   ├── recording/
│   │   │   ├── recording_screen.dart  # 錄音主頁面
│   │   │   ├── recording_fab.dart     # 浮動錄音按鈕
│   │   │   ├── waveform_widget.dart   # 波形視覺化
│   │   │   └── recording_provider.dart # 錄音狀態管理
│   │   ├── history/
│   │   │   ├── history_screen.dart    # 歷史記錄列表
│   │   │   ├── history_detail.dart    # 單筆詳情
│   │   │   └── history_provider.dart
│   │   ├── dictionary/
│   │   │   ├── dictionary_screen.dart # 智慧辭典
│   │   │   └── dictionary_provider.dart
│   │   └── settings/
│   │       ├── settings_screen.dart   # 設定頁
│   │       └── settings_provider.dart
│   │
│   ├── models/                        # 資料模型
│   │   ├── transcription.dart
│   │   ├── vocabulary_entry.dart
│   │   └── api_usage.dart
│   │
│   ├── services/                      # 業務邏輯服務
│   │   ├── transcription_service.dart # 轉錄流程（對應 useVoiceFlowStore）
│   │   ├── enhancer_service.dart      # AI 文字增強
│   │   ├── hallucination_detector.dart
│   │   └── vocabulary_analyzer.dart
│   │
│   ├── l10n/                          # 多語系
│   │   ├── app_en.arb
│   │   └── app_zh.arb
│   │
│   └── widgets/                       # 共用 widget
│       ├── status_badge.dart
│       └── feedback_snackbar.dart
│
├── assets/
│   └── sounds/                        # 音效檔案
│       ├── start.wav
│       ├── stop.wav
│       └── error.wav
│
├── android/                           # Android 原生設定
├── ios/                               # iOS 原生設定
├── test/                              # 測試
└── pubspec.yaml
```

### 3.2 狀態管理對照

| 桌面版（Pinia Store） | Flutter 對應 | 責任 |
|-----------------------|-------------|------|
| `useVoiceFlowStore` (1610 行) | `RecordingProvider` + `TranscriptionService` | 錄音狀態機 + 轉錄流程 |
| `useSettingsStore` (1123 行) | `SettingsProvider` + `SettingsStorage` | 設定讀寫 |
| `useHistoryStore` (581 行) | `HistoryProvider` + `TranscriptionDao` | 歷史 CRUD |
| `useVocabularyStore` (200 行) | `DictionaryProvider` + `VocabularyDao` | 辭典 CRUD |

**建議狀態管理方案**: `Riverpod`（型別安全、provider 間依賴清晰，適合中大型專案）

### 3.3 SQLite Schema（與桌面版相同）

```sql
-- 核心表（對應桌面版 database.ts）
CREATE TABLE transcriptions (
  id TEXT PRIMARY KEY,
  timestamp INTEGER NOT NULL,
  raw_text TEXT NOT NULL,
  processed_text TEXT,
  recording_duration_ms INTEGER NOT NULL,
  transcription_duration_ms INTEGER NOT NULL,
  enhancement_duration_ms INTEGER,
  char_count INTEGER NOT NULL,
  trigger_mode TEXT NOT NULL CHECK(trigger_mode IN ('hold', 'toggle')),
  was_enhanced INTEGER NOT NULL DEFAULT 0,
  was_modified INTEGER,
  model_id TEXT,
  language TEXT,
  has_recording INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE vocabulary (
  id TEXT PRIMARY KEY,
  term TEXT NOT NULL UNIQUE,
  weight INTEGER NOT NULL DEFAULT 1,
  source TEXT NOT NULL DEFAULT 'manual',
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE api_usage (
  id TEXT PRIMARY KEY,
  transcription_id TEXT NOT NULL,
  api_type TEXT NOT NULL CHECK(api_type IN ('whisper', 'chat', 'vocabulary_analysis')),
  model TEXT NOT NULL,
  prompt_tokens INTEGER,
  completion_tokens INTEGER,
  total_tokens INTEGER,
  prompt_time_ms REAL,
  completion_time_ms REAL,
  total_time_ms REAL,
  audio_duration_ms INTEGER,
  estimated_cost_ceiling REAL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (transcription_id) REFERENCES transcriptions(id)
);

CREATE TABLE hallucination_terms (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  term TEXT NOT NULL UNIQUE,
  language TEXT NOT NULL DEFAULT 'zh',
  source TEXT NOT NULL DEFAULT 'builtin',
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
```

---

## 4. 互動模式重新設計

| 桌面互動 | Mobile 替代方案 | 說明 |
|---------|----------------|------|
| fn/option 長按 → 開始錄音 | **FAB 按鈕**（長按或點擊切換）| 首頁中央大型麥克風按鈕 |
| HUD 浮動狀態顯示 | **錄音中 overlay** | Bottom sheet 顯示波形 + 時間 + 取消按鈕 |
| Sidebar 導航（4 頁面）| **底部 TabBar** | Dashboard / History / Dictionary / Settings |
| 雙視窗 (HUD + Dashboard) | **單頁 app** | 錄音狀態為 overlay，不開新視窗 |
| Escape 取消錄音 | **X 按鈕 / 下滑取消** | 底部 sheet 內提供取消操作 |
| 轉錄結果自動貼上 | **複製到剪貼簿 + toast** | 顯示「已複製」提示，使用者手動貼上 |
| System tray 常駐 | **Android: 持續通知** | 通知列顯示快速錄音按鈕（僅 Android）|
| 錄音檔播放（history detail） | **內建播放器** | `audioplayers` 播放 WAV |

### 4.1 Mobile 錄音流程

```
   ┌────────────────┐
   │   首頁 (Idle)   │
   │  🎤 大型 FAB    │
   └───────┬────────┘
           │ 點擊/長按
           ▼
   ┌────────────────┐
   │  錄音中 Sheet   │
   │  ═══ 波形動畫   │
   │  00:03          │
   │  [X 取消]       │
   └───────┬────────┘
           │ 鬆手/再次點擊
           ▼
   ┌────────────────┐
   │  轉錄中...      │
   │  ● ● ● 處理中   │
   └───────┬────────┘
           │
           ▼
   ┌────────────────────┐
   │  結果顯示            │
   │  "轉錄文字內容..."   │
   │  [📋 複製] [✏️ 編輯]│
   └────────────────────┘
```

---

## 5. 平台特定考量

### 5.1 iOS

| 項目 | 需求 |
|------|------|
| 最低版本 | iOS 15.0+ |
| 麥克風權限 | `Info.plist`: `NSMicrophoneUsageDescription` |
| 背景錄音 | Background Modes → Audio（如需背景持續錄音）|
| App Store 審核 | 隱私說明：麥克風用途、API 資料傳輸說明 |
| 鍵盤輸入法 | 未來可考慮 iOS Custom Keyboard Extension（進階功能）|

### 5.2 Android

| 項目 | 需求 |
|------|------|
| 最低版本 | API 26 (Android 8.0) |
| 麥克風權限 | `AndroidManifest.xml`: `RECORD_AUDIO` (runtime permission) |
| 背景錄音 | Foreground Service + persistent notification |
| 通知列操作 | 可實作 quick action「開始錄音」（Android 特有優勢）|
| ProGuard / R8 | 確保 Groq API models 不被混淆 |

### 5.3 通用

| 項目 | 說明 |
|------|------|
| API Key 安全 | 使用 `flutter_secure_storage`（iOS Keychain / Android Keystore）|
| 網路狀態 | `connectivity_plus` 偵測離線，離線時提示使用者 |
| 深色模式 | `ThemeData.dark()` + 對齊桌面版 oklch 色彩系統 |
| 螢幕尺寸 | 支援手機 + 平板（responsive layout with `LayoutBuilder`）|

---

## 6. Flutter 關鍵套件

| 用途 | 套件 | 版本建議 | 對應桌面版 |
|------|------|---------|-----------|
| 錄音 | `record` | latest | cpal |
| HTTP client | `dio` | ^5.x | reqwest |
| SQLite ORM | `drift` | ^2.x | tauri-plugin-sql |
| 設定儲存 | `shared_preferences` | latest | tauri-plugin-store |
| 安全儲存 (API Key) | `flutter_secure_storage` | latest | tauri-plugin-store |
| 音效播放 | `audioplayers` | latest | AudioToolbox/PlaySound |
| 錯誤追蹤 | `sentry_flutter` | latest | sentry |
| 狀態管理 | `flutter_riverpod` | ^2.x | Pinia |
| 路由 | `go_router` | latest | vue-router |
| 權限 | `permission_handler` | latest | — |
| 網路狀態 | `connectivity_plus` | latest | — |
| 多語系 | `flutter_localizations` + `intl` | latest | vue-i18n |
| 時間格式 | `intl` | latest | — |

---

## 7. 開發路線圖

### Phase 1: 基礎建設 + 核心錄音轉錄

**目標**: 可以錄音、轉文字、看歷史

- [ ] Flutter 專案初始化 + 資料夾結構
- [ ] CI/CD 設定（GitHub Actions: build iOS + Android）
- [ ] SQLite 資料庫設定（drift + migration）
- [ ] Settings storage（API Key 安全儲存）
- [ ] Groq API client（Whisper transcription）
- [ ] 麥克風錄音 + WAV 編碼
- [ ] 波形視覺化 widget
- [ ] 錄音狀態機（idle → recording → transcribing → done）
- [ ] 歷史記錄 CRUD + 列表頁
- [ ] 底部 Tab 導航（4 tabs）
- [ ] 設定頁（API Key、語言、模型選擇）

### Phase 2: AI 增強 + 辭典

**目標**: 功能對齊桌面版的智慧功能

- [ ] AI 文字增強（Groq Chat API）
- [ ] 幻覺偵測邏輯
- [ ] 智慧辭典 CRUD
- [ ] 詞彙分析（自動學習新詞）
- [ ] API 用量追蹤 + 成本計算
- [ ] 錄音檔儲存 + 播放

### Phase 3: 體驗打磨 + 上架

**目標**: Production ready

- [ ] 音效回饋（開始/停止/錯誤/學習）
- [ ] 深色模式 + 主題系統
- [ ] 多語系（中文 + 英文）
- [ ] Sentry 錯誤追蹤
- [ ] Android 持續通知 + 快速錄音
- [ ] 平板響應式佈局
- [ ] App Store / Play Store 上架資料準備
- [ ] 隱私政策 + 使用條款

---

## 8. 風險與挑戰

| 風險 | 影響 | 緩解措施 |
|------|------|---------|
| Flutter 錄音品質不如原生 | 音質下降影響轉錄準確度 | 測試多個錄音套件，必要時用 platform channel 呼叫原生 API |
| Groq API 在某些地區被封鎖 | 無法使用核心功能 | 未來支援多個 STT provider（OpenAI Whisper、本地模型）|
| iOS 背景錄音限制 | App 切到背景時錄音中斷 | 使用 Background Modes + 提示使用者保持 app 在前景 |
| 桌面版使用者習慣差異 | 使用者不適應觸控操作 | 提供教學引導 + 保持核心流程簡單直覺 |
| 維護兩套程式碼（桌面 + mobile）| 功能同步成本高 | 考慮統一 API 層設計，長期評估是否合併到單一框架 |

---

## 9. 不建議移植的功能

以下功能在 mobile 平台上技術不可行或無意義，建議直接移除：

1. **全局快捷鍵** — Mobile OS 安全模型不允許 app 攔截系統鍵盤
2. **鍵盤品質監控** — 無法存取系統級鍵盤事件
3. **焦點文字欄位讀取** — 無系統級 Accessibility（AXUIElement）
4. **模擬按鍵貼上** — 無法呼叫 `CGEvent` 或 `SendInput` 等效 API
5. **開機自動啟動** — Mobile 無此概念
6. **桌面自動更新** — 由 App Store / Play Store 管理
7. **System Tray** — Mobile 無 system tray（Android 可用 notification 替代）
8. **HUD 多視窗** — Mobile 為單視窗模型
