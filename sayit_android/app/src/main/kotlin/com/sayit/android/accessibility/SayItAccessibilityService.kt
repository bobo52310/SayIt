package com.sayit.android.accessibility

import android.accessibilityservice.AccessibilityService
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.util.Log
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo

class SayItAccessibilityService : AccessibilityService() {

    companion object {
        private var instance: SayItAccessibilityService? = null

        val isEnabled: Boolean get() = instance != null

        /**
         * Copy [text] to clipboard, then perform ACTION_PASTE on the currently
         * focused editable field. Returns true on success.
         */
        fun pasteText(context: Context, text: String): Boolean {
            val service = instance ?: return false

            // 1. Put text in clipboard
            val clipboard = context.getSystemService(CLIPBOARD_SERVICE) as ClipboardManager
            clipboard.setPrimaryClip(ClipData.newPlainText("SayIt", text))

            // 2. Find focused editable node
            val root = service.rootInActiveWindow ?: run {
                Log.d("A11yService", "rootInActiveWindow is null")
                return false
            }
            val focused = root.findFocus(AccessibilityNodeInfo.FOCUS_INPUT)
            if (focused == null) {
                Log.d("A11yService", "No input-focused node found")
                return false
            }

            // 3. Paste
            val result = focused.performAction(AccessibilityNodeInfo.ACTION_PASTE)
            Log.d("A11yService", "ACTION_PASTE result=$result on ${focused.className}")
            return result
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
        Log.d("A11yService", "Service connected")
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        // No-op — we only need this service for paste functionality
    }

    override fun onInterrupt() {}

    override fun onDestroy() {
        instance = null
        Log.d("A11yService", "Service destroyed")
        super.onDestroy()
    }
}
