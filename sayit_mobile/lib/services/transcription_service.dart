import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart';
import '../core/api/groq_client.dart';
import '../core/audio/audio_recorder_service.dart';
import '../core/audio/sound_feedback.dart';
import '../core/database/app_database.dart';
import '../core/storage/settings_storage.dart';
import 'enhancer_service.dart' as enhancer;
import 'hallucination_detector.dart';
import 'api_pricing.dart';

enum VoiceFlowState { idle, recording, transcribing, enhancing, done, error }

class VoiceFlowStatus {
  final VoiceFlowState state;
  final String? errorMessage;
  final String? transcribedText;

  const VoiceFlowStatus({
    required this.state,
    this.errorMessage,
    this.transcribedText,
  });

  factory VoiceFlowStatus.idle() =>
      const VoiceFlowStatus(state: VoiceFlowState.idle);
}

final groqClientProvider = Provider<GroqClient>((ref) {
  // API key is loaded lazily before each request via _ensureApiKey()
  return GroqClient(apiKey: '');
});


class TranscriptionNotifier extends Notifier<VoiceFlowStatus> {
  @override
  VoiceFlowStatus build() => VoiceFlowStatus.idle();

  AudioRecorderService get _recorder => ref.read(audioRecorderProvider);
  GroqClient get _groqClient => ref.read(groqClientProvider);
  AppDatabase get _db => ref.read(databaseProvider);
  SettingsStorage get _settings => ref.read(settingsStorageProvider);
  SoundFeedbackService get _sound => ref.read(soundFeedbackProvider);

  Future<void> startRecording() async {
    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        state = const VoiceFlowStatus(
          state: VoiceFlowState.error,
          errorMessage: '麥克風權限被拒絕，請在設定中允許',
        );
        return;
      }

      await _recorder.start();
      _sound.playStartSound();
      state = const VoiceFlowStatus(state: VoiceFlowState.recording);
    } catch (e) {
      _sound.playErrorSound();
      state = VoiceFlowStatus(
        state: VoiceFlowState.error,
        errorMessage: '無法啟動錄音：$e',
      );
    }
  }

  Future<void> stopAndTranscribe() async {
    try {
      final result = await _recorder.stop();
      if (result == null) {
        state = VoiceFlowStatus.idle();
        return;
      }

      // Ensure API key is configured before calling Groq
      final storage = ref.read(settingsStorageProvider);
      final apiKey = await storage.getApiKey();
      if (apiKey == null || apiKey.trim().isEmpty) {
        state = const VoiceFlowStatus(
          state: VoiceFlowState.error,
          errorMessage: '請先在設定中輸入 Groq API Key',
        );
        return;
      }
      _groqClient.updateApiKey(apiKey);

      _sound.playStopSound();
      state = const VoiceFlowStatus(state: VoiceFlowState.transcribing);
      final stopwatch = Stopwatch()..start();

      final audioFile = File(result.filePath);
      final audioData = await audioFile.readAsBytes();

      // Get vocabulary terms for prompt
      final vocabRows = await _db.getAllVocabulary();
      final vocabTerms = vocabRows.map((v) => v.term).toList();

      final transcription = await _groqClient.transcribe(
        audioData: Uint8List.fromList(audioData),
        fileName: 'recording.wav',
        model: _settings.whisperModel,
        language: _settings.language == 'auto' ? null : _settings.language,
        vocabularyTerms: vocabTerms.isNotEmpty ? vocabTerms : null,
      );

      final transcriptionDurationMs = stopwatch.elapsedMilliseconds;

      if (transcription.text.trim().isEmpty) {
        state = const VoiceFlowStatus(
          state: VoiceFlowState.error,
          errorMessage: '未偵測到語音',
        );
        return;
      }

      // Save Whisper API usage
      final transcriptionId = const Uuid().v4();
      final whisperCost = calculateWhisperCostCeiling(
        transcription.audioDurationMs ?? result.durationMs,
        modelId: _settings.whisperModel,
      );
      await _db.insertApiUsage(ApiUsageCompanion.insert(
        id: const Uuid().v4(),
        transcriptionId: transcriptionId,
        apiType: 'whisper',
        model: _settings.whisperModel,
        audioDurationMs: Value(transcription.audioDurationMs),
        estimatedCostCeiling: Value(whisperCost),
      ));

      // Optionally enhance
      String? processedText;
      int? enhancementDurationMs;
      if (_settings.enhancementEnabled) {
        state = const VoiceFlowStatus(state: VoiceFlowState.enhancing);
        final enhanceStopwatch = Stopwatch()..start();

        try {
          final enhanced = await enhancer.enhanceText(
            client: _groqClient,
            rawText: transcription.text,
            systemPrompt: _settings.customSystemPrompt,
            locale: _settings.language == 'auto' ? 'zh-TW' : _settings.language,
            vocabularyTerms: vocabTerms.isNotEmpty ? vocabTerms : null,
            model: _settings.llmModel,
          );

          // Check for enhancement anomaly
          final anomaly = detectEnhancementAnomaly(
            rawText: transcription.text,
            enhancedText: enhanced.text,
          );

          if (!anomaly.isAnomaly) {
            processedText = enhanced.text;
          }
          // If anomaly detected, fall back to raw text

          enhancementDurationMs = enhanceStopwatch.elapsedMilliseconds;

          // Save Chat API usage
          if (enhanced.totalTokens != null) {
            final chatCost = calculateChatCostCeiling(
              enhanced.totalTokens!,
              modelId: _settings.llmModel,
            );
            await _db.insertApiUsage(ApiUsageCompanion.insert(
              id: const Uuid().v4(),
              transcriptionId: transcriptionId,
              apiType: 'chat',
              model: _settings.llmModel,
              promptTokens: Value(enhanced.promptTokens),
              completionTokens: Value(enhanced.completionTokens),
              totalTokens: Value(enhanced.totalTokens),
              promptTimeMs: Value(enhanced.promptTimeMs),
              completionTimeMs: Value(enhanced.completionTimeMs),
              totalTimeMs: Value(enhanced.totalTimeMs),
              estimatedCostCeiling: Value(chatCost),
            ));
          }
        } catch (_) {
          // Enhancement failure is non-fatal; use raw text
        }
      }

      final displayText = processedText ?? transcription.text;

      // Save transcription to database
      await _db.insertTranscription(TranscriptionsCompanion.insert(
        id: transcriptionId,
        timestamp: DateTime.now().millisecondsSinceEpoch,
        rawText: transcription.text,
        processedText: Value(processedText),
        recordingDurationMs: result.durationMs,
        transcriptionDurationMs: transcriptionDurationMs,
        enhancementDurationMs: Value(enhancementDurationMs),
        charCount: displayText.length,
        triggerMode: _settings.triggerMode,
        wasEnhanced: Value(processedText != null),
        modelId: Value(_settings.whisperModel),
        language: Value(_settings.language),
      ));

      state = VoiceFlowStatus(
        state: VoiceFlowState.done,
        transcribedText: displayText,
      );

      // Clean up temp audio file
      await audioFile.delete().catchError((_) => audioFile);
    } catch (e) {
      String msg = '轉錄失敗：$e';
      if (e is DioException) {
        final statusCode = e.response?.statusCode;
        if (statusCode == 401) {
          msg = 'API Key 無效或已過期，請在設定中重新輸入';
        } else if (statusCode == 429) {
          msg = 'API 請求次數超過限制，請稍後再試';
        } else if (statusCode != null) {
          msg = '轉錄 API 錯誤 ($statusCode)';
        } else if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout) {
          msg = '連線逾時，請檢查網路連線';
        } else {
          msg = '無法連接 Groq API，請檢查網路';
        }
      }
      _sound.playErrorSound();
      state = VoiceFlowStatus(
        state: VoiceFlowState.error,
        errorMessage: msg,
      );
    }
  }

  Future<void> cancelRecording() async {
    await _recorder.cancel();
    state = VoiceFlowStatus.idle();
  }

  void reset() {
    state = VoiceFlowStatus.idle();
  }
}

final transcriptionServiceProvider =
    NotifierProvider<TranscriptionNotifier, VoiceFlowStatus>(
        TranscriptionNotifier.new);
