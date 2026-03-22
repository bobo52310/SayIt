import 'dart:typed_data';
import 'package:dio/dio.dart';

class TranscriptionResult {
  final String text;
  final int? audioDurationMs;

  const TranscriptionResult({required this.text, this.audioDurationMs});
}

class EnhanceResult {
  final String text;
  final int? promptTokens;
  final int? completionTokens;
  final int? totalTokens;
  final double? promptTimeMs;
  final double? completionTimeMs;
  final double? totalTimeMs;

  const EnhanceResult({
    required this.text,
    this.promptTokens,
    this.completionTokens,
    this.totalTokens,
    this.promptTimeMs,
    this.completionTimeMs,
    this.totalTimeMs,
  });
}

class GroqClient {
  final Dio _dio;
  String _apiKey;

  static const _baseUrl = 'https://api.groq.com/openai/v1';
  static const _transcriptionTimeout = Duration(seconds: 30);
  static const _enhancementTimeout = Duration(seconds: 5);

  GroqClient({required String apiKey})
      : _apiKey = apiKey,
        _dio = Dio(BaseOptions(baseUrl: _baseUrl));

  void updateApiKey(String apiKey) {
    _apiKey = apiKey;
  }

  Future<TranscriptionResult> transcribe({
    required Uint8List audioData,
    required String fileName,
    String model = 'whisper-large-v3-turbo',
    String? language,
    List<String>? vocabularyTerms,
  }) async {
    final map = <String, dynamic>{
      'file': MultipartFile.fromBytes(audioData, filename: fileName),
      'model': model,
      'response_format': 'verbose_json',
    };
    if (language != null) map['language'] = language;
    if (vocabularyTerms != null && vocabularyTerms.isNotEmpty) {
      map['prompt'] = vocabularyTerms.join(', ');
    }
    final formData = FormData.fromMap(map);

    final response = await _dio.post(
      '/audio/transcriptions',
      data: formData,
      options: Options(
        headers: {'Authorization': 'Bearer $_apiKey'},
        sendTimeout: _transcriptionTimeout,
        receiveTimeout: _transcriptionTimeout,
      ),
    );

    final data = response.data as Map<String, dynamic>;
    final durationSeconds = data['duration'] as num?;

    return TranscriptionResult(
      text: data['text'] as String? ?? '',
      audioDurationMs:
          durationSeconds != null ? (durationSeconds * 1000).round() : null,
    );
  }

  Future<EnhanceResult> enhance({
    required String text,
    required String systemPrompt,
    String model = 'llama-3.3-70b-versatile',
    List<String>? vocabularyTerms,
  }) async {
    final messages = [
      {'role': 'system', 'content': systemPrompt},
      {'role': 'user', 'content': text},
    ];

    final response = await _dio.post(
      '/chat/completions',
      data: {
        'model': model,
        'messages': messages,
        'temperature': 0.1,
        'max_tokens': 2048,
      },
      options: Options(
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        sendTimeout: _enhancementTimeout,
        receiveTimeout: _enhancementTimeout,
      ),
    );

    final data = response.data as Map<String, dynamic>;
    final choices = data['choices'] as List;
    final content =
        choices.first['message']['content'] as String? ?? text;

    final usage = data['usage'] as Map<String, dynamic>?;
    final timeInfo = data['x_groq']?['usage'] as Map<String, dynamic>?;

    return EnhanceResult(
      text: content.trim(),
      promptTokens: usage?['prompt_tokens'] as int?,
      completionTokens: usage?['completion_tokens'] as int?,
      totalTokens: usage?['total_tokens'] as int?,
      promptTimeMs: timeInfo?['prompt_time'] != null
          ? (timeInfo!['prompt_time'] as num).toDouble() * 1000
          : null,
      completionTimeMs: timeInfo?['completion_time'] != null
          ? (timeInfo!['completion_time'] as num).toDouble() * 1000
          : null,
      totalTimeMs: timeInfo?['total_time'] != null
          ? (timeInfo!['total_time'] as num).toDouble() * 1000
          : null,
    );
  }
}
