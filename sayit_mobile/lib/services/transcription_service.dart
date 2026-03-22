import 'dart:io';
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
          errorMessage: 'Microphone permission denied',
        );
        return;
      }

      await _recorder.start();
      _sound.playStartSound();
      state = const VoiceFlowStatus(state: VoiceFlowState.recording);
    } catch (e) {
      state = VoiceFlowStatus(
        state: VoiceFlowState.error,
        errorMessage: 'Failed to start recording: $e',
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
          errorMessage: 'No speech detected',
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
      state = VoiceFlowStatus(
        state: VoiceFlowState.error,
        errorMessage: 'Transcription failed: $e',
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
