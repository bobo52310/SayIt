class ApiUsageRecord {
  final String id;
  final String transcriptionId;
  final String apiType; // 'whisper', 'chat', 'vocabulary_analysis'
  final String model;
  final int? promptTokens;
  final int? completionTokens;
  final int? totalTokens;
  final double? promptTimeMs;
  final double? completionTimeMs;
  final double? totalTimeMs;
  final int? audioDurationMs;
  final double? estimatedCostCeiling;
  final DateTime createdAt;

  const ApiUsageRecord({
    required this.id,
    required this.transcriptionId,
    required this.apiType,
    required this.model,
    this.promptTokens,
    this.completionTokens,
    this.totalTokens,
    this.promptTimeMs,
    this.completionTimeMs,
    this.totalTimeMs,
    this.audioDurationMs,
    this.estimatedCostCeiling,
    required this.createdAt,
  });
}
