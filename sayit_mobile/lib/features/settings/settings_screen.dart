import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/storage/settings_storage.dart';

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

    return SafeArea(
      child: FutureBuilder(
        future: _loadApiKey(),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Settings', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 24),

            // API Key
            Text('Groq API Key', style: theme.textTheme.titleSmall),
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
                        storage.setApiKey(_apiKeyController.text.trim()).then((_) {
                          messenger.showSnackBar(
                            const SnackBar(content: Text('API key saved')),
                          );
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Whisper Model
            Text('Whisper Model', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'whisper-large-v3-turbo',
                  label: Text('Turbo'),
                ),
                ButtonSegment(
                  value: 'whisper-large-v3',
                  label: Text('Large v3'),
                ),
              ],
              selected: {storage.whisperModel},
              onSelectionChanged: (value) {
                setState(() => storage.whisperModel = value.first);
              },
            ),
            const SizedBox(height: 24),

            // Language
            Text('Language', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: storage.language,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'auto', child: Text('Auto detect')),
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'zh', child: Text('Chinese')),
                DropdownMenuItem(value: 'ja', child: Text('Japanese')),
                DropdownMenuItem(value: 'ko', child: Text('Korean')),
                DropdownMenuItem(value: 'es', child: Text('Spanish')),
                DropdownMenuItem(value: 'fr', child: Text('French')),
                DropdownMenuItem(value: 'de', child: Text('German')),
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
              title: const Text('AI Text Enhancement'),
              subtitle: const Text('Polish transcriptions with LLM'),
              value: storage.enhancementEnabled,
              onChanged: (value) {
                setState(() => storage.enhancementEnabled = value);
              },
            ),

            // Sound toggle
            SwitchListTile(
              title: const Text('Sound Feedback'),
              subtitle: const Text('Play sounds on start/stop'),
              value: storage.soundEnabled,
              onChanged: (value) {
                setState(() => storage.soundEnabled = value);
              },
            ),

            // Smart Dictionary toggle
            SwitchListTile(
              title: const Text('Smart Dictionary'),
              subtitle: const Text('Auto-learn new vocabulary'),
              value: storage.smartDictionaryEnabled,
              onChanged: (value) {
                setState(() => storage.smartDictionaryEnabled = value);
              },
            ),

            const SizedBox(height: 24),

            // Recording mode
            Text('Recording Mode', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'hold',
                  label: Text('Hold'),
                  icon: Icon(Icons.touch_app),
                ),
                ButtonSegment(
                  value: 'toggle',
                  label: Text('Toggle'),
                  icon: Icon(Icons.radio_button_checked),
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
              Text('Enhancement Model', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: storage.llmModel,
                decoration:
                    const InputDecoration(border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(
                    value: 'llama-3.3-70b-versatile',
                    child: Text('Llama 3.3 70B'),
                  ),
                  DropdownMenuItem(
                    value: 'llama-3.1-8b-instant',
                    child: Text('Llama 3.1 8B'),
                  ),
                  DropdownMenuItem(
                    value: 'gemma2-9b-it',
                    child: Text('Gemma 2 9B'),
                  ),
                ],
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
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
