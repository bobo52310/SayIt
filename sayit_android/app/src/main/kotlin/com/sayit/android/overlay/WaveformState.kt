package com.sayit.android.overlay

import kotlin.random.Random

/**
 * Generates 5-bar waveform levels from a single audioLevel input.
 * Uses LERP smoothing and per-bar frequency offsets for organic movement.
 */
class WaveformState(private val barCount: Int = 5) {

    private val levels = FloatArray(barCount)
    private val targets = FloatArray(barCount)

    // Each bar responds differently to the raw level — center bars are louder
    private val sensitivity = floatArrayOf(0.6f, 0.85f, 1.0f, 0.9f, 0.65f)

    fun update(rawLevel: Float, lerpSpeed: Float = 0.25f): List<Float> {
        // Generate per-bar targets with frequency offset + jitter
        for (i in 0 until barCount) {
            val jitter = Random.nextFloat() * 0.15f - 0.075f // ±7.5%
            targets[i] = (rawLevel * sensitivity[i] + jitter).coerceIn(0.05f, 1f)
        }

        // LERP toward target
        for (i in 0 until barCount) {
            levels[i] += (targets[i] - levels[i]) * lerpSpeed
            levels[i] = levels[i].coerceIn(0.05f, 1f)
        }

        return levels.toList()
    }

    fun reset() {
        levels.fill(0.05f)
        targets.fill(0.05f)
    }
}
