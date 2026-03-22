// Hallucination detection module — pure functions, no framework dependency.
//
// Two-layer detection (physical signals only):
//   Layer 1: Speed anomaly (recording < 1s but text > 10 chars)
//   Layer 2: No speech detected (silence / low RMS + high NSP)

// --- Constants ---

/// Layer 1 recording duration threshold (ms)
const speedAnomalyMaxDurationMs = 1000;

/// Layer 1 character count threshold
const speedAnomalyMinChars = 10;

/// Layer 2a silence peak energy threshold
const silencePeakEnergyThreshold = 0.02;

/// Layer 2b low RMS threshold
const silenceRmsThreshold = 0.015;

/// Layer 2b no-speech probability threshold
const silenceNspThreshold = 0.7;

/// Layer 2b peak energy ceiling — peak >= this means audible sound, skip RMS+NSP check
const layer2bPeakEnergyCeiling = 0.03;

/// Enhancement length explosion ratio threshold
const enhancementLengthExplosionRatio = 2;

// --- Types ---

class HallucinationDetectionParams {
  final String rawText;
  final int recordingDurationMs;
  final double peakEnergyLevel;
  final double rmsEnergyLevel;
  final double noSpeechProbability;

  const HallucinationDetectionParams({
    required this.rawText,
    required this.recordingDurationMs,
    required this.peakEnergyLevel,
    required this.rmsEnergyLevel,
    required this.noSpeechProbability,
  });
}

class HallucinationDetectionResult {
  final bool isHallucination;
  final String? reason; // 'speed-anomaly' | 'no-speech-detected' | null
  final String detectedText;

  const HallucinationDetectionResult({
    required this.isHallucination,
    this.reason,
    required this.detectedText,
  });
}

class EnhancementAnomalyResult {
  final bool isAnomaly;
  final String? reason; // 'length-explosion' | null

  const EnhancementAnomalyResult({
    required this.isAnomaly,
    this.reason,
  });
}

// --- Core functions ---

/// Two-layer hallucination detection (physical signals).
///
/// Layer 1: Speed anomaly — recording under 1s but Whisper returns > 10 chars.
/// Layer 2: No speech — silence (peak < 0.02), or low peak (< 0.03) with low RMS + high NSP.
HallucinationDetectionResult detectHallucination(
    HallucinationDetectionParams params) {
  final trimmedText = params.rawText.trim();
  final charCount = trimmedText.length;

  // Layer 1: Speed anomaly
  if (params.recordingDurationMs < speedAnomalyMaxDurationMs &&
      charCount > speedAnomalyMinChars) {
    return HallucinationDetectionResult(
      isHallucination: true,
      reason: 'speed-anomaly',
      detectedText: trimmedText,
    );
  }

  // Layer 2: No speech detected
  if (params.peakEnergyLevel < silencePeakEnergyThreshold ||
      (params.peakEnergyLevel < layer2bPeakEnergyCeiling &&
          params.rmsEnergyLevel < silenceRmsThreshold &&
          params.noSpeechProbability > silenceNspThreshold)) {
    return HallucinationDetectionResult(
      isHallucination: true,
      reason: 'no-speech-detected',
      detectedText: trimmedText,
    );
  }

  return HallucinationDetectionResult(
    isHallucination: false,
    detectedText: trimmedText,
  );
}

/// Post-enhancement anomaly detection — checks if LLM output is abnormally long.
EnhancementAnomalyResult detectEnhancementAnomaly({
  required String rawText,
  required String enhancedText,
}) {
  final rawLength = rawText.trim().length;
  final enhancedLength = enhancedText.trim().length;

  if (rawLength == 0) {
    return const EnhancementAnomalyResult(isAnomaly: false);
  }

  if (enhancedLength >= rawLength * enhancementLengthExplosionRatio) {
    return const EnhancementAnomalyResult(
      isAnomaly: true,
      reason: 'length-explosion',
    );
  }

  return const EnhancementAnomalyResult(isAnomaly: false);
}
