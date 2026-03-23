package com.sayit.android.ime

import android.util.Log

/**
 * Whisper hallucination filter — detects and rejects known hallucination patterns.
 *
 * Four-layer approach (applied BEFORE LLM enhancement):
 * 1. Speed anomaly: physically impossible speech rate
 * 2. Known phrase blocklist (BoH): common Whisper training artifacts
 * 3. Repetition detection: repeated segments typical of hallucination
 * 4. Low energy + short text: silence/noise producing short phantom text
 *
 * References:
 * - SayIt Mac: hallucinationDetector.ts (physics-based detection)
 * - "Investigation of Whisper ASR Hallucinations" (arxiv.org/html/2501.11378v1)
 * - openai/whisper#1873 community-reported hallucinations
 */
object HallucinationFilter {

    private const val TAG = "HallucinationFilter"

    // Layer 1: Speed anomaly constants
    private const val SPEED_ANOMALY_MAX_DURATION_MS = 1000L
    private const val SPEED_ANOMALY_MIN_CHARS = 10

    // Layer 4: Low energy thresholds (matches Mac version's hallucinationDetector.ts)
    private const val SILENCE_PEAK_THRESHOLD = 0.02f   // Absolute silence
    private const val LOW_ENERGY_PEAK_THRESHOLD = 0.05f // Very quiet — likely no real speech
    private const val LOW_ENERGY_MAX_CHARS = 15         // Short text from quiet audio = suspicious

    // Layer 2: Known hallucination phrases (Chinese + multilingual)
    // Sources: Whisper training data artifacts, subtitle metadata, platform closings,
    //          music credits, openai/whisper#1873 community reports
    private val BLOCKLIST = listOf(
        // Subtitle metadata (most common Chinese hallucinations)
        "中文字幕志願者",
        "字幕由 Amara.org 社群提供",
        "字幕由Amara.org社區提供",
        "由 Amara.org 社群提供",
        "字幕由 Amara.org 社区提供",
        "由Amara.org社區提供的字幕",
        "字幕由索蘭婭提供",
        "字幕by索兰娅",
        "中文字幕——YK",

        // Music/film credits (very common from training on music videos)
        "詞曲",
        "作詞",
        "作曲",
        "演唱",
        "編曲",
        "製作人",
        "錄音師",
        "混音師",
        "李宗盛",
        "周杰倫",
        "林夕",
        "方文山",
        "五月天",
        "陳奕迅",
        "鄧紫棋",

        // Platform closings
        "感謝您的觀看",
        "感謝收看",
        "謝謝觀看",
        "如果您喜歡本視頻請點讚",
        "請訂閱我們的頻道",
        "請不要忘記訂閱",
        "別忘了訂閱",
        "記得按讚訂閱",
        "開啟小鈴鐺",

        // English hallucinations (Whisper sometimes outputs English for Chinese audio)
        "Thank you for watching",
        "Thanks for watching",
        "Please subscribe",
        "Subtitles by",
        "Translated by",
        "Amara.org",
        "Copyright",
        "All rights reserved",

        // Japanese hallucinations (common in CJK confusion)
        "ご視聴ありがとうございました",
        "チャンネル登録お願いします",

        // Korean
        "시청해 주셔서 감사합니다",

        // Silence fillers that Whisper hallucinates
        "字幕",
        "…",
        "。",
    )

    // Pre-compiled for fast matching
    private val BLOCKLIST_LOWER = BLOCKLIST.map { it.lowercase() }

    // Music credit pattern: matches "詞曲 XXX", "作詞 XXX", "演唱 XXX" etc.
    private val MUSIC_CREDIT_REGEX = Regex(
        "^[\\s]*(詞曲|作詞|作曲|演唱|編曲|製作|錄音|混音|詞|曲)[：:．・\\s]*.{0,10}$"
    )

    data class FilterResult(
        val isHallucination: Boolean,
        val reason: String? = null,
    )

    /**
     * Check if transcription result is likely a hallucination.
     *
     * @param text The transcribed text from Whisper
     * @param recordingDurationMs How long the recording lasted
     * @param peakAmplitude Peak normalized amplitude during recording (0.0~1.0)
     * @return FilterResult indicating if text should be rejected
     */
    fun check(text: String, recordingDurationMs: Long, peakAmplitude: Float = 1.0f): FilterResult {
        val trimmed = text.trim()

        if (trimmed.isEmpty()) {
            return FilterResult(true, "empty")
        }

        // Layer 1: Speed anomaly detection
        // Physically impossible to speak 10+ characters in under 1 second
        if (recordingDurationMs < SPEED_ANOMALY_MAX_DURATION_MS && trimmed.length >= SPEED_ANOMALY_MIN_CHARS) {
            Log.d(TAG, "Speed anomaly: ${trimmed.length} chars in ${recordingDurationMs}ms")
            return FilterResult(true, "speed_anomaly")
        }

        // Layer 4: Low energy detection (check early — most reliable signal)
        // If peak amplitude is near-silent, any text output is hallucination
        if (peakAmplitude < SILENCE_PEAK_THRESHOLD) {
            Log.d(TAG, "Absolute silence: peak=$peakAmplitude")
            return FilterResult(true, "silence")
        }
        // Very quiet recording + short text = highly suspicious
        if (peakAmplitude < LOW_ENERGY_PEAK_THRESHOLD && trimmed.length <= LOW_ENERGY_MAX_CHARS) {
            Log.d(TAG, "Low energy + short text: peak=$peakAmplitude, chars=${trimmed.length}")
            return FilterResult(true, "low_energy")
        }

        // Layer 2: Known phrase blocklist (BoH)
        val textLower = trimmed.lowercase()
        for ((index, phrase) in BLOCKLIST_LOWER.withIndex()) {
            // For short phrases (≤2 chars like "。" "…"), require exact match
            if (phrase.length <= 2) {
                if (textLower == phrase) {
                    Log.d(TAG, "Exact blocklist match: '${BLOCKLIST[index]}'")
                    return FilterResult(true, "blocklist_exact: ${BLOCKLIST[index]}")
                }
            } else {
                if (textLower.contains(phrase)) {
                    Log.d(TAG, "Blocklist match: '${BLOCKLIST[index]}' in '$trimmed'")
                    return FilterResult(true, "blocklist: ${BLOCKLIST[index]}")
                }
            }
        }

        // Layer 2b: Music credit pattern (regex)
        if (MUSIC_CREDIT_REGEX.matches(trimmed)) {
            Log.d(TAG, "Music credit pattern: '$trimmed'")
            return FilterResult(true, "music_credit")
        }

        // Layer 3: Repetition detection
        // Whisper sometimes repeats the same phrase multiple times
        val repetitionResult = detectRepetition(trimmed)
        if (repetitionResult != null) {
            Log.d(TAG, "Repetition detected: $repetitionResult")
            return FilterResult(true, "repetition: $repetitionResult")
        }

        return FilterResult(false)
    }

    /**
     * Detect repeated segments in text.
     * e.g., "你好你好你好" or "謝謝 謝謝 謝謝 謝謝"
     */
    private fun detectRepetition(text: String): String? {
        val cleaned = text.replace("\\s+".toRegex(), "")
        if (cleaned.length < 6) return null

        // Check for repeated substrings of length 2..len/3
        // If a substring repeats 3+ times consecutively and covers most of the text, it's hallucination
        for (patternLen in 2..(cleaned.length / 3)) {
            val pattern = cleaned.substring(0, patternLen)
            var count = 0
            var pos = 0
            while (pos + patternLen <= cleaned.length) {
                if (cleaned.substring(pos, pos + patternLen) == pattern) {
                    count++
                    pos += patternLen
                } else {
                    break
                }
            }
            // If pattern repeats 3+ times and covers ≥80% of text
            if (count >= 3 && (count * patternLen).toFloat() / cleaned.length >= 0.8f) {
                return "'$pattern' x$count"
            }
        }

        return null
    }
}
