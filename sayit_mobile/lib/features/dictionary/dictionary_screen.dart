import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// drift is used transitively via app_database
import 'package:uuid/uuid.dart';
import '../../core/database/app_database.dart';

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
                Text('Dictionary', style: theme.textTheme.headlineMedium),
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
                  return const Center(
                    child: Text('No vocabulary entries yet.\nTap + to add.'),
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
        title: const Text('Add vocabulary'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter a term',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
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
            child: const Text('Add'),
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
          isAi ? 'Auto-learned' : 'Manual',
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
