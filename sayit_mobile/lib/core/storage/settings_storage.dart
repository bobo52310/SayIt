import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  final SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage;

  SettingsStorage(this._prefs, this._secureStorage);

  // --- Secure storage (API keys) ---
  // Fallback to SharedPreferences if secure storage fails (some Android devices)

  Future<String?> getApiKey() async {
    try {
      final key = await _secureStorage.read(key: 'groq_api_key');
      if (key != null) return key;
    } catch (_) {
      // Secure storage failed, try fallback
    }
    return _prefs.getString('groq_api_key_fallback');
  }

  Future<void> setApiKey(String value) async {
    // Save to both secure and fallback storage
    _prefs.setString('groq_api_key_fallback', value);
    try {
      await _secureStorage.write(key: 'groq_api_key', value: value);
    } catch (_) {
      // Secure storage failed, fallback already saved
    }
  }

  Future<void> deleteApiKey() async {
    _prefs.remove('groq_api_key_fallback');
    try {
      await _secureStorage.delete(key: 'groq_api_key');
    } catch (_) {
      // ignore
    }
  }

  // --- General settings ---
  // Default: zh-TW first — 台灣繁體中文是預設輸出語言

  /// Whisper 轉錄語言。預設 'zh'（中文），非 'auto'，
  /// 因為指定語言能顯著提高中文辨識準確度。
  String get language => _prefs.getString('language') ?? 'zh';
  set language(String value) => _prefs.setString('language', value);

  /// UI 介面語言。預設 'zh-TW'。
  String get uiLocale => _prefs.getString('ui_locale') ?? 'zh-TW';
  set uiLocale(String value) => _prefs.setString('ui_locale', value);

  /// Whisper 模型。預設 whisper-large-v3（非 turbo），
  /// 因為 large-v3 的中文辨識品質優於 turbo。
  String get whisperModel =>
      _prefs.getString('whisper_model') ?? 'whisper-large-v3';
  set whisperModel(String value) => _prefs.setString('whisper_model', value);

  String get llmModel =>
      _prefs.getString('llm_model') ?? 'moonshotai/kimi-k2-instruct';
  set llmModel(String value) => _prefs.setString('llm_model', value);

  bool get enhancementEnabled =>
      _prefs.getBool('enhancement_enabled') ?? true;
  set enhancementEnabled(bool value) =>
      _prefs.setBool('enhancement_enabled', value);

  bool get soundEnabled => _prefs.getBool('sound_enabled') ?? true;
  set soundEnabled(bool value) => _prefs.setBool('sound_enabled', value);

  bool get smartDictionaryEnabled =>
      _prefs.getBool('smart_dictionary_enabled') ?? true;
  set smartDictionaryEnabled(bool value) =>
      _prefs.setBool('smart_dictionary_enabled', value);

  String get triggerMode => _prefs.getString('trigger_mode') ?? 'hold';
  set triggerMode(String value) => _prefs.setString('trigger_mode', value);

  bool get muteSystemAudio =>
      _prefs.getBool('mute_system_audio') ?? false;
  set muteSystemAudio(bool value) =>
      _prefs.setBool('mute_system_audio', value);

  String? get customSystemPrompt => _prefs.getString('custom_system_prompt');
  set customSystemPrompt(String? value) {
    if (value == null) {
      _prefs.remove('custom_system_prompt');
    } else {
      _prefs.setString('custom_system_prompt', value);
    }
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Must be overridden in ProviderScope');
});

final settingsStorageProvider = Provider<SettingsStorage>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  const secureStorage = FlutterSecureStorage();
  return SettingsStorage(prefs, secureStorage);
});
