package com.sayit.android.ime

import android.content.Intent
import android.inputmethodservice.InputMethodService
import android.text.InputType
import android.view.View
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputMethodManager
import androidx.lifecycle.*
import com.sayit.android.data.SettingsRepository

class SayItIMEService : InputMethodService(), LifecycleOwner {

    private val lifecycleRegistry = LifecycleRegistry(this)
    override val lifecycle: Lifecycle get() = lifecycleRegistry

    lateinit var settings: SettingsRepository
    private lateinit var keyboardView: KeyboardComposeView
    private val imeState = IMEState()

    override fun onCreate() {
        super.onCreate()
        lifecycleRegistry.handleLifecycleEvent(Lifecycle.Event.ON_CREATE)
        settings = SettingsRepository(this)
    }

    override fun onCreateInputView(): View {
        lifecycleRegistry.handleLifecycleEvent(Lifecycle.Event.ON_START)
        keyboardView = KeyboardComposeView(this, imeState)
        return keyboardView
    }

    override fun onStartInputView(info: EditorInfo, restarting: Boolean) {
        super.onStartInputView(info, restarting)
        lifecycleRegistry.handleLifecycleEvent(Lifecycle.Event.ON_RESUME)

        // Detect password fields — disable voice input
        val isPassword = (info.inputType and InputType.TYPE_MASK_VARIATION) in listOf(
            InputType.TYPE_TEXT_VARIATION_PASSWORD,
            InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD,
            InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD,
            InputType.TYPE_NUMBER_VARIATION_PASSWORD,
        )
        imeState.isPasswordField = isPassword

        // Determine enter key action
        imeState.enterAction = info.imeOptions and EditorInfo.IME_MASK_ACTION
    }

    override fun onFinishInputView(finishingInput: Boolean) {
        super.onFinishInputView(finishingInput)
        imeState.stopRecording()
        if (settings.autoSwitchBack) {
            switchToPreviousInputMethod()
        }
    }

    override fun onDestroy() {
        lifecycleRegistry.handleLifecycleEvent(Lifecycle.Event.ON_DESTROY)
        super.onDestroy()
    }

    // --- Text operations ---

    fun commitText(text: String) {
        currentInputConnection?.commitText(text, 1)
    }

    fun setComposingText(text: String) {
        currentInputConnection?.setComposingText(text, 1)
    }

    fun finishComposing() {
        currentInputConnection?.finishComposingText()
    }

    fun deleteBackward() {
        currentInputConnection?.deleteSurroundingText(1, 0)
    }

    fun performEnterAction() {
        val ic = currentInputConnection ?: return
        val action = imeState.enterAction
        if (action == EditorInfo.IME_ACTION_NONE || action == EditorInfo.IME_ACTION_UNSPECIFIED) {
            ic.commitText("\n", 1)
        } else {
            ic.performEditorAction(action)
        }
    }

    fun switchToLastKeyboard() {
        switchToPreviousInputMethod()
    }

    fun openImePicker() {
        val imm = getSystemService(INPUT_METHOD_SERVICE) as InputMethodManager
        imm.showInputMethodPicker()
    }

    fun openSettings() {
        val intent = Intent(this, com.sayit.android.MainActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        startActivity(intent)
    }
}
