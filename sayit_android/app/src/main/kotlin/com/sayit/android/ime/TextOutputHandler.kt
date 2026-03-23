package com.sayit.android.ime

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Log
import android.view.KeyEvent
import android.widget.Toast

interface TextOutputHandler {
    fun onTranscriptionComplete(text: String)
    fun onPartialResult(text: String)
}

/** IME mode: insert text directly into the focused input field */
class IMETextOutput(private val service: SayItIMEService) : TextOutputHandler {
    override fun onTranscriptionComplete(text: String) {
        service.commitText(text)
        if (service.settings.autoSubmit) {
            service.performEnterAction()
        }
    }

    override fun onPartialResult(text: String) {
        service.setComposingText(text)
    }
}

/** Overlay mode: copy to clipboard then auto-paste into focused input field */
class ClipboardTextOutput(private val context: Context) : TextOutputHandler {
    override fun onTranscriptionComplete(text: String) {
        // 1. Copy to clipboard
        val clipboard = context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
        clipboard.setPrimaryClip(ClipData.newPlainText("SayIt", text))

        // 2. Try to auto-paste by simulating Ctrl+V
        try {
            val process = Runtime.getRuntime().exec(arrayOf("input", "keyevent", "279")) // KEYCODE_PASTE
            val exitCode = process.waitFor()
            if (exitCode == 0) {
                Log.d("TextOutput", "Auto-paste successful")
                Toast.makeText(context, "✓ 已輸入", Toast.LENGTH_SHORT).show()
                return
            }
        } catch (e: Exception) {
            Log.d("TextOutput", "Auto-paste failed: ${e.message}")
        }

        // 3. Fallback: just notify user
        Toast.makeText(context, "已複製到剪貼簿", Toast.LENGTH_SHORT).show()
    }

    override fun onPartialResult(text: String) {
        // No streaming preview in overlay mode
    }
}
