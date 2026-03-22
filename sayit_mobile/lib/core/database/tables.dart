import 'package:drift/drift.dart';

class Transcriptions extends Table {
  TextColumn get id => text()();
  IntColumn get timestamp => integer()();
  TextColumn get rawText => text()();
  TextColumn get processedText => text().nullable()();
  IntColumn get recordingDurationMs => integer()();
  IntColumn get transcriptionDurationMs => integer()();
  IntColumn get enhancementDurationMs => integer().nullable()();
  IntColumn get charCount => integer()();
  TextColumn get triggerMode => text()();
  BoolColumn get wasEnhanced => boolean().withDefault(const Constant(false))();
  BoolColumn get wasModified => boolean().nullable()();
  TextColumn get modelId => text().nullable()();
  TextColumn get language => text().nullable()();
  BoolColumn get hasRecording =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class Vocabulary extends Table {
  TextColumn get id => text()();
  TextColumn get term => text().unique()();
  IntColumn get weight => integer().withDefault(const Constant(1))();
  TextColumn get source =>
      text().withDefault(const Constant('manual'))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class ApiUsage extends Table {
  TextColumn get id => text()();
  TextColumn get transcriptionId => text()
      .references(Transcriptions, #id)();
  TextColumn get apiType => text()();
  TextColumn get model => text()();
  IntColumn get promptTokens => integer().nullable()();
  IntColumn get completionTokens => integer().nullable()();
  IntColumn get totalTokens => integer().nullable()();
  RealColumn get promptTimeMs => real().nullable()();
  RealColumn get completionTimeMs => real().nullable()();
  RealColumn get totalTimeMs => real().nullable()();
  IntColumn get audioDurationMs => integer().nullable()();
  RealColumn get estimatedCostCeiling => real().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class HallucinationTerms extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get term => text().unique()();
  TextColumn get language =>
      text().withDefault(const Constant('zh'))();
  TextColumn get source =>
      text().withDefault(const Constant('builtin'))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('SchemaVersionEntry')
class SchemaVersions extends Table {
  IntColumn get version => integer()();

  @override
  Set<Column> get primaryKey => {version};
}
