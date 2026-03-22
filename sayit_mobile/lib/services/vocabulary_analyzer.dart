import 'dart:convert';
import '../core/api/groq_client.dart';

const _systemPrompt = '''你是語音轉錄字典助手。
比較 <original> 和 <corrected>，找出語音辨識寫錯、使用者改正的詞彙。
注意：<corrected> 可能包含多餘文字（如重複行或額外內容），請只關注與 <original> 對應的部分。

【回傳條件 — 替換後的詞必須是】
✅ 專有名詞（人名、地名、品牌、公司名、產品名）
✅ 技術術語（框架、程式語言、工具、協定、API）
✅ 特定領域用語（行業術語、學術用語）

【排除】
❌ 一般常用詞彙（今天、因為、the、good）
❌ 標點、空格、語序、語氣詞的差異
❌ 使用者新增的補充內容（原文沒有對應位置）
❌ 單一中文字（至少 2 字）

【範例】
original: "我的名字是陳太誠" → corrected: "我的名字是陳泰呈" → ["陳泰呈"]
original: "用view js寫的" → corrected: "用Vue.js寫的" → ["Vue.js"]
original: "今天天氣很好" → corrected: "今天天氣不錯" → []

回傳格式：JSON array，沒有符合的就回 []。只要 JSON，不要解釋。''';

const _minChineseCharCount = 2;
const _minEnglishCharCount = 2;

class VocabularyAnalysisResult {
  final List<String> suggestedTerms;
  final EnhanceResult? usage;
  final String rawResponse;

  const VocabularyAnalysisResult({
    required this.suggestedTerms,
    this.usage,
    required this.rawResponse,
  });
}

bool _isTermTooShort(String term) {
  final trimmed = term.trim();
  final chineseChars =
      RegExp(r'[\u4e00-\u9fff]').allMatches(trimmed).length;
  if (chineseChars > 0) {
    return chineseChars < _minChineseCharCount;
  }
  return trimmed.length < _minEnglishCharCount;
}

bool _isValidSuggestedTerm(dynamic item) {
  if (item is! String) return false;
  return item.trim().isNotEmpty && !_isTermTooShort(item);
}

List<String> _parseSuggestedTermList(String content) {
  try {
    final parsed = jsonDecode(content.trim());
    if (parsed is List) {
      return parsed.where(_isValidSuggestedTerm).cast<String>().toList();
    }
  } catch (_) {
    // Try to extract JSON array from response
    final match = RegExp(r'\[[\s\S]*?\]').firstMatch(content);
    if (match != null) {
      try {
        final parsed = jsonDecode(match.group(0)!);
        if (parsed is List) {
          return parsed.where(_isValidSuggestedTerm).cast<String>().toList();
        }
      } catch (_) {
        // genuinely failed to parse
      }
    }
  }
  return [];
}

/// Analyze corrections between original transcription and user-edited text.
/// Returns suggested vocabulary terms (proper nouns, technical terms, domain jargon).
Future<VocabularyAnalysisResult> analyzeCorrections({
  required GroqClient client,
  required String pastedText,
  required String fieldText,
  String? modelId,
}) async {
  final result = await client.enhance(
    text: '<original>$pastedText</original>\n<corrected>$fieldText</corrected>',
    systemPrompt: _systemPrompt,
    model: modelId ?? 'llama-3.3-70b-versatile',
  );

  final suggestedTerms = _parseSuggestedTermList(result.text);

  return VocabularyAnalysisResult(
    suggestedTerms: suggestedTerms,
    usage: result,
    rawResponse: result.text,
  );
}
