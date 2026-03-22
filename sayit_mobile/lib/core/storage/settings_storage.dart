import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  final SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage;

  SettingsStorage(this._prefs, this._secureStorage);

  // --- Secure storage (API keys) ---

  Future<String?> getApiKey() => _secureStorage.read(key: 'groq_api_key');

  Future<void> setApiKey(String value) =>
      _secureStorage.write(key: 'groq_api_key', value: value);

  Future<void> deleteApiKey() => _secureStorage.delete(key: 'groq_api_key');

  // --- General settings ---

  String get language => _prefs.getString('language') ?? 'auto';
  set language(String value) => _prefs.setString('language', value);

  String get whisperModel =>
      _prefs.getString('whisper_model') ?? 'whisper-large-v3-turbo';
  set whisperModel(String value) => _prefs.setString('whisper_model', value);

  String get llmModel =>
      _prefs.getString('llm_model') ?? 'llama-3.3-70b-versatile';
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
