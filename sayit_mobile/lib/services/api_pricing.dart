import 'dart:math';
import '../core/api/model_registry.dart';

const _whisperMinBillingMs = 10000;

/// Calculate Whisper API cost ceiling.
/// Groq bills minimum 10s per request; under 10s is charged as 10s.
double calculateWhisperCostCeiling(
  int audioDurationMs, {
  String modelId = defaultWhisperModelId,
}) {
  final config = findWhisperModelConfig(modelId);
  final costPerHour = config?.costPerHour ?? 0.111;
  final billedMs = max(audioDurationMs, _whisperMinBillingMs);
  return (billedMs / 3600000) * costPerHour;
}

/// Calculate Chat LLM API cost ceiling.
/// All tokens charged at the more expensive rate (input vs output), guaranteeing an upper bound.
double calculateChatCostCeiling(
  int totalTokens, {
  String modelId = defaultLlmModelId,
}) {
  final config =
      findLlmModelConfig(modelId) ?? findVocabularyAnalysisModelConfig(modelId);
  final maxCostPerToken = config != null
      ? max(config.inputCostPerMillion, config.outputCostPerMillion) / 1000000
      : 0.00000079;
  return totalTokens * maxCostPerToken;
}
