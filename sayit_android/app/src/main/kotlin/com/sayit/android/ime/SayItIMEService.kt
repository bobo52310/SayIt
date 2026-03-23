package com.sayit.android.ime

import android.content.Intent
import android.inputmethodservice.InputMethodService
import android.os.Bundle
import android.text.InputType
import android.util.Log
import android.view.View
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputMethodManager
import androidx.lifecycle.*
import androidx.savedstate.SavedStateRegistry
import androidx.savedstate.SavedStateRegistryController
import androidx.savedstate.SavedStateRegistryOwner
import com.sayit.android.data.SettingsRepository

class SayItIMEService : InputMethodService(),
    LifecycleOwner,
    SavedStateRegistryOwner {

    // Lifecycle
    private val lifecycleRegistry = LifecycleRegistry(this)
    override val lifecycle: Lifecycle get() = lifecycleRegistry

    // SavedStateRegistry (required by Compose)
    private val savedStateRegistryController = SavedStateRegistryController.create(this)
    override val savedStateRegistry: SavedStateRegistry
        get() = savedStateRegistryController.savedStateRegistry

    lateinit var settings: SettingsRepository
    private var keyboardView: KeyboardComposeView? = null
    val imeState = IMEState()

    override fun onCreate() {
        super.onCreate()
        savedStateRegistryController.performRestore(null)
        lifecycleRegistry.handleLifecycleEvent(Lifecycle.Event.ON_CREATE)
        settings = SettingsRepository(this)
    }

    override fun onCreateInputView(): View {
        lifecycleRegistry.handleLifecycleEvent(Lifecycle.Event.ON_START)
        return try {
            val view = KeyboardComposeView(this, imeState)
            keyboardView = view
            view
        } catch (e: Exception) {
            Log.e("SayItIME", "Failed to create keyboard view", e)
            // Fallback: return empty view instead of crash
            View(this)
        }
    }

    override fun onStartInputView(info: EditorInfo, restarting: Boolean) {
        super.onStartInputView(info, restarting)
        lifecycleRegistry.handleLifecycleEvent(Lifecycle.Event.ON_RESUME)

        // Detect password fields
        val inputVariation = info.inputType and InputType.TYPE_MASK_VARIATION
        imeState.isPasswordField = inputVariation in listOf(
            InputType.TYPE_TEXT_VARIATION_PASSWORD,
            InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD,
            InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD,
            InputType.TYPE_NUMBER_VARIATION_PASSWORD,
        )

        // Enter key action
        imeState.enterAction = info.imeOptions and EditorInfo.IME_MASK_ACTION
    }

    override fun onFinishInputView(finishingInput: Boolean) {
        super.onFinishInputView(finishingInput)
        lifecycleRegistry.handleLifecycleEvent(Lifecycle.Event.ON_PAUSE)
        imeState.stopRecording()
        VoiceRecorder.cancel()
        if (settings.autoSwitchBack) {
            switchToPreviousInputMethod()
        }
    }

    override fun onDestroy() {
        lifecycleRegistry.handleLifecycleEvent(Lifecycle.Event.ON_DESTROY)
        keyboardView = null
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
