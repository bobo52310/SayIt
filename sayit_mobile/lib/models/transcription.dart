class TranscriptionRecord {
  final String id;
  final int timestamp;
  final String rawText;
  final String? processedText;
  final int recordingDurationMs;
  final int transcriptionDurationMs;
  final int? enhancementDurationMs;
  final int charCount;
  final String triggerMode;
  final bool wasEnhanced;
  final bool? wasModified;
  final String? modelId;
  final String? language;
  final bool hasRecording;
  final DateTime createdAt;

  const TranscriptionRecord({
    required this.id,
    required this.timestamp,
    required this.rawText,
    this.processedText,
    required this.recordingDurationMs,
    required this.transcriptionDurationMs,
    this.enhancementDurationMs,
    required this.charCount,
    required this.triggerMode,
    required this.wasEnhanced,
    this.wasModified,
    this.modelId,
    this.language,
    required this.hasRecording,
    required this.createdAt,
  });

  /// The display text: processed (enhanced) if available, otherwise raw.
  String get displayText => processedText ?? rawText;
}
