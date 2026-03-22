// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SayIt';

  @override
  String get tabRecord => 'Record';

  @override
  String get tabHistory => 'History';

  @override
  String get tabDictionary => 'Dictionary';

  @override
  String get tabSettings => 'Settings';

  @override
  String get recordIdle => 'Tap or hold to record';

  @override
  String get recordRecording => 'Recording...';

  @override
  String get recordTranscribing => 'Transcribing...';

  @override
  String get recordEnhancing => 'Enhancing...';

  @override
  String get recordDone => 'Done';

  @override
  String get recordError => 'Error';

  @override
  String get recordNoSpeech => 'No speech detected';

  @override
  String get recordMicDenied => 'Microphone permission denied';

  @override
  String get recordCopied => 'Copied to clipboard';

  @override
  String get recordDismiss => 'Dismiss';

  @override
  String get recordCopy => 'Copy';

  @override
  String get historyTitle => 'History';

  @override
  String get historyEmpty => 'No transcriptions yet';

  @override
  String get historyCopied => 'Copied';

  @override
  String get historyCopyToClipboard => 'Copy to clipboard';

  @override
  String get dictionaryTitle => 'Dictionary';

  @override
  String get dictionaryEmpty => 'No vocabulary entries yet.\nTap + to add.';

  @override
  String get dictionaryAdd => 'Add vocabulary';

  @override
  String get dictionaryEnterTerm => 'Enter a term';

  @override
  String get dictionaryAutoLearned => 'Auto-learned';

  @override
  String get dictionaryManual => 'Manual';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsApiKey => 'Groq API Key';

  @override
  String get settingsApiKeyHint => 'gsk_...';

  @override
  String get settingsApiKeySaved => 'API key saved';

  @override
  String get settingsWhisperModel => 'Whisper Model';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsAutoDetect => 'Auto detect';

  @override
  String get settingsEnhancement => 'AI Text Enhancement';

  @override
  String get settingsEnhancementDesc => 'Polish transcriptions with LLM';

  @override
  String get settingsSound => 'Sound Feedback';

  @override
  String get settingsSoundDesc => 'Haptic feedback on start/stop';

  @override
  String get settingsSmartDict => 'Smart Dictionary';

  @override
  String get settingsSmartDictDesc => 'Auto-learn new vocabulary';

  @override
  String get settingsRecordMode => 'Recording Mode';

  @override
  String get settingsHold => 'Hold';

  @override
  String get settingsToggle => 'Toggle';

  @override
  String get settingsEnhancementModel => 'Enhancement Model';

  @override
  String settingsVersion(Object version) {
    return 'SayIt Mobile v$version';
  }

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonAdd => 'Add';
}
