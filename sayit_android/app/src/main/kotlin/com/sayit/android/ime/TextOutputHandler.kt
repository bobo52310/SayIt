package com.sayit.android.ime

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.util.Log
import android.widget.Toast
import com.sayit.android.accessibility.SayItAccessibilityService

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

/** Overlay mode: paste directly into focused input field via AccessibilityService */
class ClipboardTextOutput(private val context: Context) : TextOutputHandler {
    override fun onTranscriptionComplete(text: String) {
        // Try accessibility service first (direct paste into focused field)
        if (SayItAccessibilityService.pasteText(context, text)) {
            Log.d("TextOutput", "Pasted via AccessibilityService")
            Toast.makeText(context, "✓ 已輸入", Toast.LENGTH_SHORT).show()
            return
        }

        // Fallback: copy to clipboard and notify
        Log.d("TextOutput", "AccessibilityService unavailable, falling back to clipboard")
        val clipboard = context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
        clipboard.setPrimaryClip(ClipData.newPlainText("SayIt", text))
        Toast.makeText(context, "已複製到剪貼簿（開啟無障礙服務可自動輸入）", Toast.LENGTH_SHORT).show()
    }

    override fun onPartialResult(text: String) {
        // No streaming preview in overlay mode
    }
}
