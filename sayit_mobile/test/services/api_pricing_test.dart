import 'package:flutter_test/flutter_test.dart';
import 'package:sayit_mobile/services/api_pricing.dart';

void main() {
  group('calculateWhisperCostCeiling', () {
    test('applies minimum 10s billing', () {
      // 1 second recording should be billed as 10 seconds
      final cost1s = calculateWhisperCostCeiling(1000);
      final cost10s = calculateWhisperCostCeiling(10000);

      expect(cost1s, equals(cost10s));
    });

    test('calculates correctly for default model (whisper-large-v3)', () {
      // 10s at $0.111/hour
      final cost = calculateWhisperCostCeiling(10000);
      // 10000ms / 3600000ms * 0.111 = 0.000308333...
      expect(cost, closeTo(0.000308, 0.000001));
    });

    test('turbo model is cheaper than large-v3', () {
      final costLarge = calculateWhisperCostCeiling(60000, modelId: 'whisper-large-v3');
      final costTurbo = calculateWhisperCostCeiling(60000, modelId: 'whisper-large-v3-turbo');

      expect(costTurbo, lessThan(costLarge));
    });

    test('longer audio costs more', () {
      final cost30s = calculateWhisperCostCeiling(30000);
      final cost60s = calculateWhisperCostCeiling(60000);

      expect(cost60s, greaterThan(cost30s));
    });
  });

  group('calculateChatCostCeiling', () {
    test('returns positive value for non-zero tokens', () {
      final cost = calculateChatCostCeiling(1000);
      expect(cost, greaterThan(0));
    });

    test('zero tokens = zero cost', () {
      final cost = calculateChatCostCeiling(0);
      expect(cost, equals(0));
    });

    test('more tokens = more cost', () {
      final cost100 = calculateChatCostCeiling(100);
      final cost1000 = calculateChatCostCeiling(1000);

      expect(cost1000, greaterThan(cost100));
      expect(cost1000 / cost100, closeTo(10.0, 0.001));
    });

    test('uses model-specific pricing when available', () {
      final costDefault = calculateChatCostCeiling(1000);
      final costScout = calculateChatCostCeiling(1000,
          modelId: 'meta-llama/llama-4-scout-17b-16e-instruct');

      // Scout is cheaper than default
      expect(costScout, lessThan(costDefault));
    });
  });
}
