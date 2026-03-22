import 'package:flutter_test/flutter_test.dart';
import 'package:sayit_mobile/services/hallucination_detector.dart';

void main() {
  group('detectHallucination', () {
    test('Layer 1: detects speed anomaly (short recording, long text)', () {
      final result = detectHallucination(const HallucinationDetectionParams(
        rawText: 'This is a very long text that cannot be spoken in under one second',
        recordingDurationMs: 500,
        peakEnergyLevel: 0.5,
        rmsEnergyLevel: 0.1,
        noSpeechProbability: 0.1,
      ));

      expect(result.isHallucination, isTrue);
      expect(result.reason, equals('speed-anomaly'));
    });

    test('Layer 1: passes normal speech speed', () {
      final result = detectHallucination(const HallucinationDetectionParams(
        rawText: 'Hello world',
        recordingDurationMs: 2000,
        peakEnergyLevel: 0.5,
        rmsEnergyLevel: 0.1,
        noSpeechProbability: 0.1,
      ));

      expect(result.isHallucination, isFalse);
      expect(result.reason, isNull);
    });

    test('Layer 2a: detects silence (very low peak energy)', () {
      final result = detectHallucination(const HallucinationDetectionParams(
        rawText: 'Some hallucinated text',
        recordingDurationMs: 5000,
        peakEnergyLevel: 0.01,
        rmsEnergyLevel: 0.005,
        noSpeechProbability: 0.9,
      ));

      expect(result.isHallucination, isTrue);
      expect(result.reason, equals('no-speech-detected'));
    });

    test('Layer 2b: detects low RMS + high NSP + low peak', () {
      final result = detectHallucination(const HallucinationDetectionParams(
        rawText: 'Whispered text',
        recordingDurationMs: 3000,
        peakEnergyLevel: 0.025,
        rmsEnergyLevel: 0.01,
        noSpeechProbability: 0.8,
      ));

      expect(result.isHallucination, isTrue);
      expect(result.reason, equals('no-speech-detected'));
    });

    test('Layer 2b: passes when peak >= ceiling (audible sound)', () {
      final result = detectHallucination(const HallucinationDetectionParams(
        rawText: 'Soft speech',
        recordingDurationMs: 3000,
        peakEnergyLevel: 0.05,
        rmsEnergyLevel: 0.01,
        noSpeechProbability: 0.8,
      ));

      expect(result.isHallucination, isFalse);
    });

    test('passes normal speech with good energy levels', () {
      final result = detectHallucination(const HallucinationDetectionParams(
        rawText: '你好世界',
        recordingDurationMs: 2000,
        peakEnergyLevel: 0.3,
        rmsEnergyLevel: 0.05,
        noSpeechProbability: 0.1,
      ));

      expect(result.isHallucination, isFalse);
      expect(result.reason, isNull);
    });
  });

  group('detectEnhancementAnomaly', () {
    test('detects length explosion', () {
      final result = detectEnhancementAnomaly(
        rawText: 'short input',
        enhancedText: 'This is an extremely long output that is way too long '
            'for what should be a simple proofreading correction of a short input',
      );

      expect(result.isAnomaly, isTrue);
      expect(result.reason, equals('length-explosion'));
    });

    test('passes normal enhancement', () {
      final result = detectEnhancementAnomaly(
        rawText: '你好 世界',
        enhancedText: '你好，世界',
      );

      expect(result.isAnomaly, isFalse);
      expect(result.reason, isNull);
    });

    test('handles empty raw text without crash', () {
      final result = detectEnhancementAnomaly(
        rawText: '',
        enhancedText: 'something',
      );

      expect(result.isAnomaly, isFalse);
    });

    test('handles whitespace-only raw text', () {
      final result = detectEnhancementAnomaly(
        rawText: '   ',
        enhancedText: 'something',
      );

      // trimmed rawText is empty → no anomaly
      expect(result.isAnomaly, isFalse);
    });
  });
}
