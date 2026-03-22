class VocabularyEntry {
  final String id;
  final String term;
  final int weight;
  final String source;
  final DateTime createdAt;

  const VocabularyEntry({
    required this.id,
    required this.term,
    required this.weight,
    required this.source,
    required this.createdAt,
  });
}
