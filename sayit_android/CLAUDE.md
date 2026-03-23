# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build & Run Commands

```bash
./gradlew build                # Full build (compile + lint)
./gradlew installDebug         # Build and install debug APK to connected device/emulator
./gradlew assembleDebug        # Build debug APK without installing
./gradlew assembleRelease      # Build release APK (ProGuard enabled)
```

**Note:** Requires `local.properties` with `sdk.dir` pointing to Android SDK, or `ANDROID_HOME` env var.

## Architecture

SayIt Android is a voice-to-text app with **three interaction modes**:

1. **IME Keyboard** — custom `InputMethodService` that commits transcription directly into the focused text field
2. **Floating Overlay** — a draggable pill button (foreground service) that works across any app, outputs via clipboard + accessibility paste
3. **Dashboard App** — stats, history, dictionary, settings (4-tab bottom nav in `MainActivity`)

### Data Flow

```
User taps mic → VoiceRecorder.start() → MediaRecorder → audio file
User taps stop → VoiceRecorder.stopAndTranscribe()
  → OkHttp POST to Groq Whisper API (multipart)
  → TextOutputHandler delivers result:
      IME mode:  IMETextOutput → InputConnection.commitText()
      Overlay:   ClipboardTextOutput → AccessibilityService.pasteText()
                 (fallback: clipboard copy + Toast)
  → AppDatabase.insertTranscription() (stats tracking)
```

### Package Structure

| Package | Responsibility |
|---------|---------------|
| `ime/` | IME service, keyboard UI, voice recorder, recording state machine, text output handlers |
| `overlay/` | Floating overlay foreground service, morphing pill composables, waveform animation |
| `accessibility/` | Accessibility service for paste-to-focused-field |
| `data/` | `SettingsRepository` (DataStore), `db/AppDatabase` (raw SQLite) |
| `ui/screens/` | Dashboard, History, Dictionary, Settings screens |
| `ui/theme/` | Material 3 theme (indigo seed, dynamic color) |

### State Machine (`IMEState`)

```
IDLE → RECORDING → TRANSCRIBING → [ENHANCING] → SUCCESS → IDLE
                                              → ERROR → IDLE
```

`IMEState` is a Compose-observable state holder shared between keyboard UI, overlay pill, and `VoiceRecorder`.

### Key Design Decisions

- **No Room ORM** — raw SQLite via `SQLiteOpenHelper`. KSP is incompatible with AGP 9 + Kotlin 2.3.20.
- **DataStore for settings** — sync reads via `runBlocking` only in IME service; async everywhere else.
- **Services as LifecycleOwners** — both `SayItIMEService` and `FloatingOverlayService` implement `LifecycleOwner` + `SavedStateRegistryOwner` to host Compose views.

## Tech Stack

| Component | Version |
|-----------|---------|
| Kotlin | 2.3.20 |
| AGP | 9.1.0 |
| Compose BOM | 2026.03.00 |
| Min SDK / Target SDK | 26 / 36 |
| OkHttp | 5.3.2 |
| kotlinx-serialization | 1.10.0 |

## Key Conventions

- **UI**: Jetpack Compose only, Material 3 with dynamic color. Dark theme forced in IME keyboard.
- **Networking**: OkHttp directly (no Retrofit). Groq API at `https://api.groq.com/openai/v1/audio/transcriptions`.
- **Coroutines**: `CoroutineScope(Dispatchers.IO + SupervisorJob())` in VoiceRecorder; `withContext(Dispatchers.Main)` for UI callbacks.
- **Logging**: `android.util.Log` with class name tags (e.g., `Log.d("VoiceRecorder", ...)`).
- **Database**: Tables `transcriptions` and `vocabulary`; column names in snake_case, Kotlin properties in camelCase.

## Permissions & Services (AndroidManifest)

- `RECORD_AUDIO`, `INTERNET`, `SYSTEM_ALERT_WINDOW`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MICROPHONE`, `VIBRATE`
- `SayItIMEService` — `BIND_INPUT_METHOD`, config in `res/xml/method.xml`
- `SayItAccessibilityService` — `BIND_ACCESSIBILITY_SERVICE`, config in `res/xml/accessibility_config.xml`
- `FloatingOverlayService` — foreground service type `microphone|specialUse`
