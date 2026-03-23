package com.sayit.android.data.db

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper

data class TranscriptionEntity(
    val id: String,
    val rawText: String,
    val processedText: String? = null,
    val recordingDurationMs: Long = 0,
    val transcriptionDurationMs: Long = 0,
    val wasEnhanced: Boolean = false,
    val modelId: String = "",
    val language: String = "zh",
    val triggerMode: String = "overlay",
    val createdAt: Long = System.currentTimeMillis(),
)

data class VocabularyEntity(
    val id: String,
    val term: String,
    val weight: Int = 1,
    val source: String = "manual",
    val createdAt: Long = System.currentTimeMillis(),
)

class AppDatabase private constructor(context: Context) :
    SQLiteOpenHelper(context, "sayit.db", null, 1) {

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL("""
            CREATE TABLE IF NOT EXISTS transcriptions (
                id TEXT PRIMARY KEY,
                raw_text TEXT NOT NULL,
                processed_text TEXT,
                recording_duration_ms INTEGER NOT NULL DEFAULT 0,
                transcription_duration_ms INTEGER NOT NULL DEFAULT 0,
                was_enhanced INTEGER NOT NULL DEFAULT 0,
                model_id TEXT NOT NULL DEFAULT '',
                language TEXT NOT NULL DEFAULT 'zh',
                trigger_mode TEXT NOT NULL DEFAULT 'overlay',
                created_at INTEGER NOT NULL
            )
        """)
        db.execSQL("CREATE INDEX IF NOT EXISTS idx_transcriptions_created ON transcriptions(created_at DESC)")

        db.execSQL("""
            CREATE TABLE IF NOT EXISTS vocabulary (
                id TEXT PRIMARY KEY,
                term TEXT NOT NULL UNIQUE,
                weight INTEGER NOT NULL DEFAULT 1,
                source TEXT NOT NULL DEFAULT 'manual',
                created_at INTEGER NOT NULL
            )
        """)
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {}

    // --- Transcription CRUD ---

    fun insertTranscription(entity: TranscriptionEntity) {
        writableDatabase.insert("transcriptions", null, ContentValues().apply {
            put("id", entity.id)
            put("raw_text", entity.rawText)
            put("processed_text", entity.processedText)
            put("recording_duration_ms", entity.recordingDurationMs)
            put("transcription_duration_ms", entity.transcriptionDurationMs)
            put("was_enhanced", if (entity.wasEnhanced) 1 else 0)
            put("model_id", entity.modelId)
            put("language", entity.language)
            put("trigger_mode", entity.triggerMode)
            put("created_at", entity.createdAt)
        })
    }

    fun getAllTranscriptions(): List<TranscriptionEntity> {
        val list = mutableListOf<TranscriptionEntity>()
        readableDatabase.rawQuery(
            "SELECT * FROM transcriptions ORDER BY created_at DESC", null
        ).use { cursor ->
            while (cursor.moveToNext()) {
                list.add(TranscriptionEntity(
                    id = cursor.getString(cursor.getColumnIndexOrThrow("id")),
                    rawText = cursor.getString(cursor.getColumnIndexOrThrow("raw_text")),
                    processedText = cursor.getString(cursor.getColumnIndexOrThrow("processed_text")),
                    recordingDurationMs = cursor.getLong(cursor.getColumnIndexOrThrow("recording_duration_ms")),
                    transcriptionDurationMs = cursor.getLong(cursor.getColumnIndexOrThrow("transcription_duration_ms")),
                    wasEnhanced = cursor.getInt(cursor.getColumnIndexOrThrow("was_enhanced")) == 1,
                    modelId = cursor.getString(cursor.getColumnIndexOrThrow("model_id")),
                    language = cursor.getString(cursor.getColumnIndexOrThrow("language")),
                    triggerMode = cursor.getString(cursor.getColumnIndexOrThrow("trigger_mode")),
                    createdAt = cursor.getLong(cursor.getColumnIndexOrThrow("created_at")),
                ))
            }
        }
        return list
    }

    fun deleteTranscription(id: String) {
        writableDatabase.delete("transcriptions", "id = ?", arrayOf(id))
    }

    fun deleteAllTranscriptions() {
        writableDatabase.delete("transcriptions", null, null)
    }

    // --- Vocabulary CRUD ---

    fun insertVocabulary(entity: VocabularyEntity) {
        writableDatabase.insertWithOnConflict("vocabulary", null, ContentValues().apply {
            put("id", entity.id)
            put("term", entity.term)
            put("weight", entity.weight)
            put("source", entity.source)
            put("created_at", entity.createdAt)
        }, SQLiteDatabase.CONFLICT_REPLACE)
    }

    fun getAllVocabulary(): List<VocabularyEntity> {
        val list = mutableListOf<VocabularyEntity>()
        readableDatabase.rawQuery(
            "SELECT * FROM vocabulary ORDER BY weight DESC, created_at DESC", null
        ).use { cursor ->
            while (cursor.moveToNext()) {
                list.add(VocabularyEntity(
                    id = cursor.getString(cursor.getColumnIndexOrThrow("id")),
                    term = cursor.getString(cursor.getColumnIndexOrThrow("term")),
                    weight = cursor.getInt(cursor.getColumnIndexOrThrow("weight")),
                    source = cursor.getString(cursor.getColumnIndexOrThrow("source")),
                    createdAt = cursor.getLong(cursor.getColumnIndexOrThrow("created_at")),
                ))
            }
        }
        return list
    }

    fun getTopTerms(limit: Int): List<String> {
        val list = mutableListOf<String>()
        readableDatabase.rawQuery(
            "SELECT term FROM vocabulary ORDER BY weight DESC LIMIT ?",
            arrayOf(limit.toString())
        ).use { cursor ->
            while (cursor.moveToNext()) {
                list.add(cursor.getString(0))
            }
        }
        return list
    }

    fun deleteVocabulary(id: String) {
        writableDatabase.delete("vocabulary", "id = ?", arrayOf(id))
    }

    fun deleteAllVocabulary() {
        writableDatabase.delete("vocabulary", null, null)
    }

    companion object {
        @Volatile
        private var INSTANCE: AppDatabase? = null

        fun getInstance(context: Context): AppDatabase {
            return INSTANCE ?: synchronized(this) {
                INSTANCE ?: AppDatabase(context.applicationContext).also { INSTANCE = it }
            }
        }
    }
}
