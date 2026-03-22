class WhisperModelConfig {
  final String id;
  final String displayName;
  final double costPerHour;
  final int freeQuotaRpd;
  final int freeQuotaAudioSecondsPerDay;
  final bool isDefault;

  const WhisperModelConfig({
    required this.id,
    required this.displayName,
    required this.costPerHour,
    required this.freeQuotaRpd,
    required this.freeQuotaAudioSecondsPerDay,
    required this.isDefault,
  });
}

class LlmModelConfig {
  final String id;
  final String displayName;
  final String badgeKey;
  final int speedTps;
  final double inputCostPerMillion;
  final double outputCostPerMillion;
  final int freeQuotaRpd;
  final int freeQuotaTpd;
  final bool isDefault;

  const LlmModelConfig({
    required this.id,
    required this.displayName,
    required this.badgeKey,
    required this.speedTps,
    required this.inputCostPerMillion,
    required this.outputCostPerMillion,
    required this.freeQuotaRpd,
    required this.freeQuotaTpd,
    required this.isDefault,
  });
}

// --- Defaults ---

const defaultLlmModelId = 'moonshotai/kimi-k2-instruct';
const defaultVocabularyAnalysisModelId = 'llama-3.3-70b-versatile';
const defaultWhisperModelId = 'whisper-large-v3';

// --- Decommissioned model map ---

const decommissionedModelMap = <String, String>{
  'qwen-qwq-32b': 'moonshotai/kimi-k2-instruct',
  'gpt-oss-120b': 'moonshotai/kimi-k2-instruct',
  'openai/gpt-oss-120b': 'moonshotai/kimi-k2-instruct',
  'openai/gpt-oss-20b': 'moonshotai/kimi-k2-instruct',
  'llama-3.1-8b-instant': 'qwen/qwen3-32b',
  'llama-4-scout-17b-16e-instruct':
      'meta-llama/llama-4-scout-17b-16e-instruct',
  'llama-4-maverick-17b-128e-instruct': 'qwen/qwen3-32b',
  'meta-llama/llama-4-maverick-17b-128e-instruct': 'qwen/qwen3-32b',
};

// --- Model lists (Groq 2026-03 pricing) ---

const llmModelList = <LlmModelConfig>[
  LlmModelConfig(
    id: 'qwen/qwen3-32b',
    displayName: 'Qwen3 32B',
    badgeKey: 'balanced',
    speedTps: 400,
    inputCostPerMillion: 0.29,
    outputCostPerMillion: 0.59,
    freeQuotaRpd: 1000,
    freeQuotaTpd: 500000,
    isDefault: true,
  ),
  LlmModelConfig(
    id: 'llama-3.3-70b-versatile',
    displayName: 'Llama 3.3 70B Versatile',
    badgeKey: 'stable_costly',
    speedTps: 280,
    inputCostPerMillion: 0.59,
    outputCostPerMillion: 0.79,
    freeQuotaRpd: 1000,
    freeQuotaTpd: 100000,
    isDefault: false,
  ),
  LlmModelConfig(
    id: 'meta-llama/llama-4-scout-17b-16e-instruct',
    displayName: 'Llama 4 Scout 17B',
    badgeKey: 'fast_cheap',
    speedTps: 750,
    inputCostPerMillion: 0.11,
    outputCostPerMillion: 0.34,
    freeQuotaRpd: 1000,
    freeQuotaTpd: 500000,
    isDefault: false,
  ),
  LlmModelConfig(
    id: 'moonshotai/kimi-k2-instruct',
    displayName: 'Kimi K2 Instruct',
    badgeKey: 'smartest_slow',
    speedTps: 200,
    inputCostPerMillion: 0.2,
    outputCostPerMillion: 0.4,
    freeQuotaRpd: 1000,
    freeQuotaTpd: 100000,
    isDefault: false,
  ),
];

const vocabularyAnalysisModelList = <LlmModelConfig>[
  LlmModelConfig(
    id: 'llama-3.3-70b-versatile',
    displayName: 'Llama 3.3 70B Versatile',
    badgeKey: 'balanced',
    speedTps: 280,
    inputCostPerMillion: 0.59,
    outputCostPerMillion: 0.79,
    freeQuotaRpd: 1000,
    freeQuotaTpd: 100000,
    isDefault: true,
  ),
  LlmModelConfig(
    id: 'moonshotai/kimi-k2-instruct',
    displayName: 'Kimi K2 Instruct',
    badgeKey: 'smartest_slow',
    speedTps: 200,
    inputCostPerMillion: 0.2,
    outputCostPerMillion: 0.4,
    freeQuotaRpd: 1000,
    freeQuotaTpd: 100000,
    isDefault: false,
  ),
];

const whisperModelList = <WhisperModelConfig>[
  WhisperModelConfig(
    id: 'whisper-large-v3',
    displayName: 'Whisper Large V3',
    costPerHour: 0.111,
    freeQuotaRpd: 2000,
    freeQuotaAudioSecondsPerDay: 28800,
    isDefault: true,
  ),
  WhisperModelConfig(
    id: 'whisper-large-v3-turbo',
    displayName: 'Whisper Large V3 Turbo',
    costPerHour: 0.04,
    freeQuotaRpd: 2000,
    freeQuotaAudioSecondsPerDay: 28800,
    isDefault: false,
  ),
];

// --- Lookup helpers ---

LlmModelConfig? findLlmModelConfig(String id) {
  return llmModelList.where((m) => m.id == id).firstOrNull;
}

LlmModelConfig? findVocabularyAnalysisModelConfig(String id) {
  return vocabularyAnalysisModelList.where((m) => m.id == id).firstOrNull;
}

WhisperModelConfig? findWhisperModelConfig(String id) {
  return whisperModelList.where((m) => m.id == id).firstOrNull;
}

String getEffectiveLlmModelId(String? savedId) {
  if (savedId != null && findLlmModelConfig(savedId) != null) return savedId;
  if (savedId != null && decommissionedModelMap.containsKey(savedId)) {
    return decommissionedModelMap[savedId]!;
  }
  return defaultLlmModelId;
}

String getEffectiveWhisperModelId(String? savedId) {
  if (savedId != null && findWhisperModelConfig(savedId) != null) {
    return savedId;
  }
  return defaultWhisperModelId;
}
