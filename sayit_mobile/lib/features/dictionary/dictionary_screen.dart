import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/database/app_database.dart';
import '../../l10n/app_localizations.dart';

final vocabularyListProvider = StreamProvider<List<VocabularyData>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchAllVocabulary();
});

class DictionaryScreen extends ConsumerWidget {
  const DictionaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vocabAsync = ref.watch(vocabularyListProvider);
    final theme = Theme.of(context);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(AppLocalizations.of(context)?.dictionaryTitle ?? '智慧辭典',
                    style: theme.textTheme.headlineMedium),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => _showAddDialog(context, ref),
                ),
              ],
            ),
          ),
          Expanded(
            child: vocabAsync.when(
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Text(AppLocalizations.of(context)?.dictionaryEmpty ?? '尚無辭典項目\n點擊 + 新增'),
                  );
                }
                return ListView.builder(
                  itemCount: items.length,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemBuilder: (context, index) {
                    final entry = items[index];
                    return _VocabularyTile(entry: entry);
                  },
                );
              },
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)?.dictionaryAdd ?? '新增詞彙'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)?.dictionaryEnterTerm ?? '輸入詞彙',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)?.commonCancel ?? '取消'),
          ),
          FilledButton(
            onPressed: () {
              final term = controller.text.trim();
              if (term.isNotEmpty) {
                final db = ref.read(databaseProvider);
                db.insertVocabularyEntry(VocabularyCompanion.insert(
                  id: const Uuid().v4(),
                  term: term,
                ));
                Navigator.pop(context);
              }
            },
            child: Text(AppLocalizations.of(context)?.commonAdd ?? '新增'),
          ),
        ],
      ),
    );
  }
}

class _VocabularyTile extends ConsumerWidget {
  final VocabularyData entry;

  const _VocabularyTile({required this.entry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isAi = entry.source == 'ai';

    return Card(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        title: Row(
          children: [
            Flexible(child: Text(entry.term)),
            const SizedBox(width: 8),
            if (isAi)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'AI',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            if (entry.weight > 1) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'x${entry.weight}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(
          isAi
              ? (AppLocalizations.of(context)?.dictionaryAutoLearned ?? '自動學習')
              : (AppLocalizations.of(context)?.dictionaryManual ?? '手動'),
          style: theme.textTheme.bodySmall,
        ),
        trailing: IconButton(
          icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
          onPressed: () {
            final db = ref.read(databaseProvider);
            db.deleteVocabularyEntry(entry.id);
          },
        ),
      ),
    );
  }
}
