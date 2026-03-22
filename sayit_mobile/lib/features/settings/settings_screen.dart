import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/model_registry.dart';
import '../../core/storage/settings_storage.dart';
import '../../l10n/app_localizations.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _apiKeyController = TextEditingController();
  bool _apiKeyObscured = true;
  bool _apiKeyLoaded = false;

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadApiKey() async {
    if (_apiKeyLoaded) return;
    final storage = ref.read(settingsStorageProvider);
    final key = await storage.getApiKey();
    if (key != null) {
      _apiKeyController.text = key;
    }
    _apiKeyLoaded = true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final storage = ref.watch(settingsStorageProvider);
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      child: FutureBuilder(
        future: _loadApiKey(),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n?.settingsTitle ?? '設定',
                style: theme.textTheme.headlineMedium),
            const SizedBox(height: 24),

            // API Key
            Text(l10n?.settingsApiKey ?? 'Groq API Key',
                style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            TextField(
              controller: _apiKeyController,
              obscureText: _apiKeyObscured,
              decoration: InputDecoration(
                hintText: 'gsk_...',
                border: const OutlineInputBorder(),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(_apiKeyObscured
                          ? Icons.visibility
                          : Icons.visibility_off),
                      onPressed: () =>
                          setState(() => _apiKeyObscured = !_apiKeyObscured),
                    ),
                    IconButton(
                      icon: const Icon(Icons.save),
                      onPressed: () {
                        final messenger = ScaffoldMessenger.of(context);
                        storage
                            .setApiKey(_apiKeyController.text.trim())
                            .then((_) {
                          messenger.showSnackBar(SnackBar(
                            content: Text(
                                l10n?.settingsApiKeySaved ?? 'API Key 已儲存'),
                          ));
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Whisper Model
            Text(l10n?.settingsWhisperModel ?? 'Whisper 模型',
                style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              '建議使用 Large v3 以獲得最佳中文辨識品質',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'whisper-large-v3',
                  label: Text('Large v3'),
                ),
                ButtonSegment(
                  value: 'whisper-large-v3-turbo',
                  label: Text('Turbo'),
                ),
              ],
              selected: {storage.whisperModel},
              onSelectionChanged: (value) {
                setState(() => storage.whisperModel = value.first);
              },
            ),
            const SizedBox(height: 24),

            // Transcription Language — 中文優先排序
            Text('轉錄語言', style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              '指定語言可提高辨識準確度，建議固定為中文',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: storage.language,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'zh', child: Text('中文（繁體/簡體）')),
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'ja', child: Text('日本語')),
                DropdownMenuItem(value: 'ko', child: Text('한국어')),
                DropdownMenuItem(value: 'auto', child: Text('自動偵測')),
                DropdownMenuItem(value: 'es', child: Text('Español')),
                DropdownMenuItem(value: 'fr', child: Text('Français')),
                DropdownMenuItem(value: 'de', child: Text('Deutsch')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => storage.language = value);
                }
              },
            ),
            const SizedBox(height: 24),

            // Enhancement toggle
            SwitchListTile(
              title: Text(l10n?.settingsEnhancement ?? 'AI 文字增強'),
              subtitle:
                  Text(l10n?.settingsEnhancementDesc ?? '使用 LLM 校對轉錄文字'),
              value: storage.enhancementEnabled,
              onChanged: (value) {
                setState(() => storage.enhancementEnabled = value);
              },
            ),

            // Sound toggle
            SwitchListTile(
              title: Text(l10n?.settingsSound ?? '音效回饋'),
              subtitle:
                  Text(l10n?.settingsSoundDesc ?? '錄音開始/停止時震動回饋'),
              value: storage.soundEnabled,
              onChanged: (value) {
                setState(() => storage.soundEnabled = value);
              },
            ),

            // Smart Dictionary toggle
            SwitchListTile(
              title: Text(l10n?.settingsSmartDict ?? '智慧辭典'),
              subtitle:
                  Text(l10n?.settingsSmartDictDesc ?? '自動學習新詞彙'),
              value: storage.smartDictionaryEnabled,
              onChanged: (value) {
                setState(() => storage.smartDictionaryEnabled = value);
              },
            ),

            const SizedBox(height: 24),

            // Recording mode
            Text(l10n?.settingsRecordMode ?? '錄音模式',
                style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'hold',
                  label: Text(l10n?.settingsHold ?? '長按'),
                  icon: const Icon(Icons.touch_app),
                ),
                ButtonSegment(
                  value: 'toggle',
                  label: Text(l10n?.settingsToggle ?? '切換'),
                  icon: const Icon(Icons.radio_button_checked),
                ),
              ],
              selected: {storage.triggerMode},
              onSelectionChanged: (value) {
                setState(() => storage.triggerMode = value.first);
              },
            ),
            const SizedBox(height: 24),

            // LLM Model
            if (storage.enhancementEnabled) ...[
              Text(l10n?.settingsEnhancementModel ?? '增強模型',
                  style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: getEffectiveLlmModelId(storage.llmModel),
                decoration:
                    const InputDecoration(border: OutlineInputBorder()),
                items: llmModelList
                    .map((m) => DropdownMenuItem(
                          value: m.id,
                          child: Text(m.displayName),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => storage.llmModel = value);
                  }
                },
              ),
              const SizedBox(height: 24),
            ],

            // App info
            const Divider(),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'SayIt Mobile v0.1.0',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                '專為台灣用戶打造的語音轉文字工具',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
