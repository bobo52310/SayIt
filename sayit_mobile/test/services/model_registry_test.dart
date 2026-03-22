import 'package:flutter_test/flutter_test.dart';
import 'package:sayit_mobile/core/api/model_registry.dart';

void main() {
  group('findLlmModelConfig', () {
    test('finds existing model', () {
      final config = findLlmModelConfig('llama-3.3-70b-versatile');
      expect(config, isNotNull);
      expect(config!.displayName, equals('Llama 3.3 70B Versatile'));
    });

    test('returns null for unknown model', () {
      expect(findLlmModelConfig('nonexistent-model'), isNull);
    });
  });

  group('findWhisperModelConfig', () {
    test('finds whisper-large-v3', () {
      final config = findWhisperModelConfig('whisper-large-v3');
      expect(config, isNotNull);
      expect(config!.costPerHour, equals(0.111));
    });

    test('finds whisper-large-v3-turbo', () {
      final config = findWhisperModelConfig('whisper-large-v3-turbo');
      expect(config, isNotNull);
      expect(config!.costPerHour, equals(0.04));
    });
  });

  group('getEffectiveLlmModelId', () {
    test('returns saved ID when valid', () {
      expect(
        getEffectiveLlmModelId('llama-3.3-70b-versatile'),
        equals('llama-3.3-70b-versatile'),
      );
    });

    test('migrates decommissioned model', () {
      expect(
        getEffectiveLlmModelId('qwen-qwq-32b'),
        equals('moonshotai/kimi-k2-instruct'),
      );
    });

    test('falls back to default for unknown model', () {
      expect(
        getEffectiveLlmModelId('unknown-model'),
        equals(defaultLlmModelId),
      );
    });

    test('falls back to default for null', () {
      expect(
        getEffectiveLlmModelId(null),
        equals(defaultLlmModelId),
      );
    });
  });

  group('getEffectiveWhisperModelId', () {
    test('returns saved ID when valid', () {
      expect(
        getEffectiveWhisperModelId('whisper-large-v3-turbo'),
        equals('whisper-large-v3-turbo'),
      );
    });

    test('falls back to default for unknown', () {
      expect(
        getEffectiveWhisperModelId('unknown'),
        equals(defaultWhisperModelId),
      );
    });

    test('falls back to default for null', () {
      expect(
        getEffectiveWhisperModelId(null),
        equals(defaultWhisperModelId),
      );
    });
  });

  group('model list integrity', () {
    test('LLM list has at least one default', () {
      expect(llmModelList.where((m) => m.isDefault), isNotEmpty);
    });

    test('Whisper list has at least one default', () {
      expect(whisperModelList.where((m) => m.isDefault), isNotEmpty);
    });

    test('all LLM models have unique IDs', () {
      final ids = llmModelList.map((m) => m.id).toSet();
      expect(ids.length, equals(llmModelList.length));
    });

    test('all Whisper models have unique IDs', () {
      final ids = whisperModelList.map((m) => m.id).toSet();
      expect(ids.length, equals(whisperModelList.length));
    });

    test('decommissioned models map to valid current models', () {
      for (final entry in decommissionedModelMap.entries) {
        final target = findLlmModelConfig(entry.value);
        expect(target, isNotNull,
            reason: '${entry.key} maps to ${entry.value} which is not in llmModelList');
      }
    });
  });
}
