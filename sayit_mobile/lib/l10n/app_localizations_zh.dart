// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'SayIt';

  @override
  String get tabRecord => '錄音';

  @override
  String get tabHistory => '歷史';

  @override
  String get tabDictionary => '辭典';

  @override
  String get tabSettings => '設定';

  @override
  String get recordIdle => '點擊或長按開始錄音';

  @override
  String get recordRecording => '錄音中...';

  @override
  String get recordTranscribing => '轉錄中...';

  @override
  String get recordEnhancing => '增強中...';

  @override
  String get recordDone => '完成';

  @override
  String get recordError => '錯誤';

  @override
  String get recordNoSpeech => '未偵測到語音';

  @override
  String get recordMicDenied => '麥克風權限被拒絕';

  @override
  String get recordCopied => '已複製到剪貼簿';

  @override
  String get recordDismiss => '關閉';

  @override
  String get recordCopy => '複製';

  @override
  String get historyTitle => '歷史記錄';

  @override
  String get historyEmpty => '尚無轉錄記錄';

  @override
  String get historyCopied => '已複製';

  @override
  String get historyCopyToClipboard => '複製到剪貼簿';

  @override
  String get dictionaryTitle => '智慧辭典';

  @override
  String get dictionaryEmpty => '尚無辭典項目\n點擊 + 新增';

  @override
  String get dictionaryAdd => '新增詞彙';

  @override
  String get dictionaryEnterTerm => '輸入詞彙';

  @override
  String get dictionaryAutoLearned => '自動學習';

  @override
  String get dictionaryManual => '手動';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsApiKey => 'Groq API Key';

  @override
  String get settingsApiKeyHint => 'gsk_...';

  @override
  String get settingsApiKeySaved => 'API Key 已儲存';

  @override
  String get settingsWhisperModel => 'Whisper 模型';

  @override
  String get settingsLanguage => '語言';

  @override
  String get settingsAutoDetect => '自動偵測';

  @override
  String get settingsEnhancement => 'AI 文字增強';

  @override
  String get settingsEnhancementDesc => '使用 LLM 校對轉錄文字';

  @override
  String get settingsSound => '音效回饋';

  @override
  String get settingsSoundDesc => '錄音開始/停止時震動回饋';

  @override
  String get settingsSmartDict => '智慧辭典';

  @override
  String get settingsSmartDictDesc => '自動學習新詞彙';

  @override
  String get settingsRecordMode => '錄音模式';

  @override
  String get settingsHold => '長按';

  @override
  String get settingsToggle => '切換';

  @override
  String get settingsEnhancementModel => '增強模型';

  @override
  String settingsVersion(Object version) {
    return 'SayIt Mobile v$version';
  }

  @override
  String get commonSave => '儲存';

  @override
  String get commonDelete => '刪除';

  @override
  String get commonCancel => '取消';

  @override
  String get commonAdd => '新增';
}
