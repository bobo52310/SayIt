package com.sayit.android.ime

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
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

/** Overlay mode: copy text to clipboard */
class ClipboardTextOutput(private val context: Context) : TextOutputHandler {
    override fun onTranscriptionComplete(text: String) {
        val clipboard = context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
        clipboard.setPrimaryClip(ClipData.newPlainText("SayIt", text))
        Toast.makeText(context, "已複製到剪貼簿", Toast.LENGTH_SHORT).show()
    }

    override fun onPartialResult(text: String) {
        // No streaming preview in overlay mode
    }
}
