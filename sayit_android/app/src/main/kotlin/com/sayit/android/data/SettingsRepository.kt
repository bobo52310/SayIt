package com.sayit.android.data

import android.content.Context
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.*
import androidx.datastore.preferences.preferencesDataStore
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.runBlocking

private val Context.dataStore: DataStore<Preferences> by preferencesDataStore(name = "sayit_settings")

class SettingsRepository(private val context: Context) {

    private object Keys {
        val API_KEY = stringPreferencesKey("groq_api_key")
        val WHISPER_MODEL = stringPreferencesKey("whisper_model")
        val LLM_MODEL = stringPreferencesKey("llm_model")
        val LANGUAGE = stringPreferencesKey("language")
        val ENHANCEMENT_ENABLED = booleanPreferencesKey("enhancement_enabled")
        val AUTO_SWITCH_BACK = booleanPreferencesKey("auto_switch_back")
        val AUTO_SUBMIT = booleanPreferencesKey("auto_submit")
        val SOUND_ENABLED = booleanPreferencesKey("sound_enabled")
    }

    // --- Sync read (for IME service, which needs immediate values) ---

    val apiKey: String?
        get() = runBlocking { context.dataStore.data.first()[Keys.API_KEY] }

    val whisperModel: String
        get() = runBlocking { context.dataStore.data.first()[Keys.WHISPER_MODEL] } ?: "whisper-large-v3"

    val language: String
        get() = runBlocking { context.dataStore.data.first()[Keys.LANGUAGE] } ?: "zh"

    val llmModel: String
        get() = runBlocking { context.dataStore.data.first()[Keys.LLM_MODEL] } ?: "moonshotai/kimi-k2-instruct"

    val enhancementEnabled: Boolean
        get() = runBlocking { context.dataStore.data.first()[Keys.ENHANCEMENT_ENABLED] } ?: true

    val autoSwitchBack: Boolean
        get() = runBlocking { context.dataStore.data.first()[Keys.AUTO_SWITCH_BACK] } ?: false

    val autoSubmit: Boolean
        get() = runBlocking { context.dataStore.data.first()[Keys.AUTO_SUBMIT] } ?: false

    // --- Async write (for UI) ---

    suspend fun setApiKey(value: String) {
        context.dataStore.edit { it[Keys.API_KEY] = value }
    }

    suspend fun setWhisperModel(value: String) {
        context.dataStore.edit { it[Keys.WHISPER_MODEL] = value }
    }

    suspend fun setLanguage(value: String) {
        context.dataStore.edit { it[Keys.LANGUAGE] = value }
    }

    suspend fun setLlmModel(value: String) {
        context.dataStore.edit { it[Keys.LLM_MODEL] = value }
    }

    suspend fun setEnhancementEnabled(value: Boolean) {
        context.dataStore.edit { it[Keys.ENHANCEMENT_ENABLED] = value }
    }

    suspend fun setAutoSwitchBack(value: Boolean) {
        context.dataStore.edit { it[Keys.AUTO_SWITCH_BACK] = value }
    }

    suspend fun setAutoSubmit(value: Boolean) {
        context.dataStore.edit { it[Keys.AUTO_SUBMIT] = value }
    }

    // --- Flow (for reactive UI) ---

    val apiKeyFlow: Flow<String?> = context.dataStore.data.map { it[Keys.API_KEY] }
    val whisperModelFlow: Flow<String> = context.dataStore.data.map { it[Keys.WHISPER_MODEL] ?: "whisper-large-v3" }
    val languageFlow: Flow<String> = context.dataStore.data.map { it[Keys.LANGUAGE] ?: "zh" }
}
