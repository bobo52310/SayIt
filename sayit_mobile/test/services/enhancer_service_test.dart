import 'package:flutter_test/flutter_test.dart';
import 'package:sayit_mobile/services/enhancer_service.dart';

void main() {
  group('getSystemPromptForLocale', () {
    test('returns zh-TW prompt for zh-TW', () {
      final prompt = getSystemPromptForLocale('zh-TW');
      expect(prompt, contains('校對'));
      expect(prompt, contains('zh-TW'));
    });

    test('returns English prompt for en', () {
      final prompt = getSystemPromptForLocale('en');
      expect(prompt, contains('proofreading'));
      expect(prompt, contains('English'));
    });

    test('returns Japanese prompt for ja', () {
      final prompt = getSystemPromptForLocale('ja');
      expect(prompt, contains('校正'));
    });

    test('returns zh-CN prompt for zh-CN', () {
      final prompt = getSystemPromptForLocale('zh-CN');
      expect(prompt, contains('校对'));
      expect(prompt, contains('zh-CN'));
    });

    test('returns Korean prompt for ko', () {
      final prompt = getSystemPromptForLocale('ko');
      expect(prompt, contains('교정'));
    });

    test('falls back to zh-TW for unknown locale', () {
      final prompt = getSystemPromptForLocale('xx-YY');
      expect(prompt, contains('zh-TW'));
    });
  });

  group('buildSystemPrompt', () {
    test('appends vocabulary terms', () {
      final prompt = buildSystemPrompt('base prompt', ['Vue.js', 'TypeScript']);
      expect(prompt, contains('base prompt'));
      expect(prompt, contains('<vocabulary>'));
      expect(prompt, contains('Vue.js'));
      expect(prompt, contains('TypeScript'));
    });

    test('does not append when terms are empty', () {
      final prompt = buildSystemPrompt('base prompt', []);
      expect(prompt, equals('base prompt'));
      expect(prompt, isNot(contains('<vocabulary>')));
    });

    test('does not append when terms are null', () {
      final prompt = buildSystemPrompt('base prompt', null);
      expect(prompt, equals('base prompt'));
    });

    test('truncates to 50 terms max', () {
      final terms = List.generate(100, (i) => 'term_$i');
      final prompt = buildSystemPrompt('base', terms);
      // Should contain term_49 but not term_50
      expect(prompt, contains('term_49'));
      expect(prompt, isNot(contains('term_50')));
    });
  });

  group('stripReasoningTags', () {
    test('removes think blocks', () {
      const input = '<think>some reasoning here</think>The actual answer';
      expect(stripReasoningTags(input), equals('The actual answer'));
    });

    test('removes multiline think blocks', () {
      const input = '<think>\nstep 1\nstep 2\n</think>\nResult text';
      expect(stripReasoningTags(input), equals('Result text'));
    });

    test('handles text without think blocks', () {
      const input = 'Just normal text';
      expect(stripReasoningTags(input), equals('Just normal text'));
    });

    test('handles empty string', () {
      expect(stripReasoningTags(''), equals(''));
    });

    test('removes multiple think blocks', () {
      const input = '<think>a</think>Hello<think>b</think> world';
      expect(stripReasoningTags(input), equals('Hello world'));
    });
  });
}
