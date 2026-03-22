import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Transcriptions, Vocabulary, ApiUsage, HallucinationTerms, SchemaVersions])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
    );
  }

  // --- Transcription CRUD ---

  Future<List<Transcription>> getAllTranscriptions({int? limit, int? offset}) {
    final query = select(transcriptions)
      ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]);
    if (limit != null) query.limit(limit, offset: offset);
    return query.get();
  }

  Future<Transcription?> getTranscriptionById(String id) {
    return (select(transcriptions)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insertTranscription(TranscriptionsCompanion entry) {
    return into(transcriptions).insert(entry);
  }

  Future<bool> updateTranscription(TranscriptionsCompanion entry) {
    return update(transcriptions).replace(entry);
  }

  Future<int> deleteTranscription(String id) {
    return (delete(transcriptions)..where((t) => t.id.equals(id))).go();
  }

  Future<int> deleteAllTranscriptions() {
    return delete(transcriptions).go();
  }

  Stream<List<Transcription>> watchAllTranscriptions() {
    return (select(transcriptions)
          ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]))
        .watch();
  }

  // --- Vocabulary CRUD ---

  Future<List<VocabularyData>> getAllVocabulary() {
    return (select(vocabulary)
          ..orderBy([(v) => OrderingTerm.desc(v.weight)]))
        .get();
  }

  Future<int> insertVocabularyEntry(VocabularyCompanion entry) {
    return into(vocabulary).insert(entry);
  }

  Future<int> deleteVocabularyEntry(String id) {
    return (delete(vocabulary)..where((v) => v.id.equals(id))).go();
  }

  Future<int> deleteAllVocabulary() {
    return delete(vocabulary).go();
  }

  Stream<List<VocabularyData>> watchAllVocabulary() {
    return (select(vocabulary)
          ..orderBy([(v) => OrderingTerm.desc(v.weight)]))
        .watch();
  }

  // --- API Usage ---

  Future<int> insertApiUsage(ApiUsageCompanion entry) {
    return into(apiUsage).insert(entry);
  }

  Future<List<ApiUsageData>> getApiUsageForTranscription(
      String transcriptionId) {
    return (select(apiUsage)
          ..where((a) => a.transcriptionId.equals(transcriptionId)))
        .get();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'sayit.db'));
    return NativeDatabase.createInBackground(file);
  });
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});
