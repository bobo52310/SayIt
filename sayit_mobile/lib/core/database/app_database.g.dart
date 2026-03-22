// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TranscriptionsTable extends Transcriptions
    with TableInfo<$TranscriptionsTable, Transcription> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TranscriptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<int> timestamp = GeneratedColumn<int>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawTextMeta = const VerificationMeta(
    'rawText',
  );
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
    'raw_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _processedTextMeta = const VerificationMeta(
    'processedText',
  );
  @override
  late final GeneratedColumn<String> processedText = GeneratedColumn<String>(
    'processed_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordingDurationMsMeta =
      const VerificationMeta('recordingDurationMs');
  @override
  late final GeneratedColumn<int> recordingDurationMs = GeneratedColumn<int>(
    'recording_duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transcriptionDurationMsMeta =
      const VerificationMeta('transcriptionDurationMs');
  @override
  late final GeneratedColumn<int> transcriptionDurationMs =
      GeneratedColumn<int>(
        'transcription_duration_ms',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _enhancementDurationMsMeta =
      const VerificationMeta('enhancementDurationMs');
  @override
  late final GeneratedColumn<int> enhancementDurationMs = GeneratedColumn<int>(
    'enhancement_duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _charCountMeta = const VerificationMeta(
    'charCount',
  );
  @override
  late final GeneratedColumn<int> charCount = GeneratedColumn<int>(
    'char_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triggerModeMeta = const VerificationMeta(
    'triggerMode',
  );
  @override
  late final GeneratedColumn<String> triggerMode = GeneratedColumn<String>(
    'trigger_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wasEnhancedMeta = const VerificationMeta(
    'wasEnhanced',
  );
  @override
  late final GeneratedColumn<bool> wasEnhanced = GeneratedColumn<bool>(
    'was_enhanced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("was_enhanced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _wasModifiedMeta = const VerificationMeta(
    'wasModified',
  );
  @override
  late final GeneratedColumn<bool> wasModified = GeneratedColumn<bool>(
    'was_modified',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("was_modified" IN (0, 1))',
    ),
  );
  static const VerificationMeta _modelIdMeta = const VerificationMeta(
    'modelId',
  );
  @override
  late final GeneratedColumn<String> modelId = GeneratedColumn<String>(
    'model_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hasRecordingMeta = const VerificationMeta(
    'hasRecording',
  );
  @override
  late final GeneratedColumn<bool> hasRecording = GeneratedColumn<bool>(
    'has_recording',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_recording" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    timestamp,
    rawText,
    processedText,
    recordingDurationMs,
    transcriptionDurationMs,
    enhancementDurationMs,
    charCount,
    triggerMode,
    wasEnhanced,
    wasModified,
    modelId,
    language,
    hasRecording,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transcriptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Transcription> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('raw_text')) {
      context.handle(
        _rawTextMeta,
        rawText.isAcceptableOrUnknown(data['raw_text']!, _rawTextMeta),
      );
    } else if (isInserting) {
      context.missing(_rawTextMeta);
    }
    if (data.containsKey('processed_text')) {
      context.handle(
        _processedTextMeta,
        processedText.isAcceptableOrUnknown(
          data['processed_text']!,
          _processedTextMeta,
        ),
      );
    }
    if (data.containsKey('recording_duration_ms')) {
      context.handle(
        _recordingDurationMsMeta,
        recordingDurationMs.isAcceptableOrUnknown(
          data['recording_duration_ms']!,
          _recordingDurationMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordingDurationMsMeta);
    }
    if (data.containsKey('transcription_duration_ms')) {
      context.handle(
        _transcriptionDurationMsMeta,
        transcriptionDurationMs.isAcceptableOrUnknown(
          data['transcription_duration_ms']!,
          _transcriptionDurationMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transcriptionDurationMsMeta);
    }
    if (data.containsKey('enhancement_duration_ms')) {
      context.handle(
        _enhancementDurationMsMeta,
        enhancementDurationMs.isAcceptableOrUnknown(
          data['enhancement_duration_ms']!,
          _enhancementDurationMsMeta,
        ),
      );
    }
    if (data.containsKey('char_count')) {
      context.handle(
        _charCountMeta,
        charCount.isAcceptableOrUnknown(data['char_count']!, _charCountMeta),
      );
    } else if (isInserting) {
      context.missing(_charCountMeta);
    }
    if (data.containsKey('trigger_mode')) {
      context.handle(
        _triggerModeMeta,
        triggerMode.isAcceptableOrUnknown(
          data['trigger_mode']!,
          _triggerModeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_triggerModeMeta);
    }
    if (data.containsKey('was_enhanced')) {
      context.handle(
        _wasEnhancedMeta,
        wasEnhanced.isAcceptableOrUnknown(
          data['was_enhanced']!,
          _wasEnhancedMeta,
        ),
      );
    }
    if (data.containsKey('was_modified')) {
      context.handle(
        _wasModifiedMeta,
        wasModified.isAcceptableOrUnknown(
          data['was_modified']!,
          _wasModifiedMeta,
        ),
      );
    }
    if (data.containsKey('model_id')) {
      context.handle(
        _modelIdMeta,
        modelId.isAcceptableOrUnknown(data['model_id']!, _modelIdMeta),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('has_recording')) {
      context.handle(
        _hasRecordingMeta,
        hasRecording.isAcceptableOrUnknown(
          data['has_recording']!,
          _hasRecordingMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transcription map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transcription(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timestamp'],
      )!,
      rawText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_text'],
      )!,
      processedText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}processed_text'],
      ),
      recordingDurationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recording_duration_ms'],
      )!,
      transcriptionDurationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transcription_duration_ms'],
      )!,
      enhancementDurationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}enhancement_duration_ms'],
      ),
      charCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}char_count'],
      )!,
      triggerMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger_mode'],
      )!,
      wasEnhanced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}was_enhanced'],
      )!,
      wasModified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}was_modified'],
      ),
      modelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_id'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      ),
      hasRecording: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_recording'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TranscriptionsTable createAlias(String alias) {
    return $TranscriptionsTable(attachedDatabase, alias);
  }
}

class Transcription extends DataClass implements Insertable<Transcription> {
  final String id;
  final int timestamp;
  final String rawText;
  final String? processedText;
  final int recordingDurationMs;
  final int transcriptionDurationMs;
  final int? enhancementDurationMs;
  final int charCount;
  final String triggerMode;
  final bool wasEnhanced;
  final bool? wasModified;
  final String? modelId;
  final String? language;
  final bool hasRecording;
  final DateTime createdAt;
  const Transcription({
    required this.id,
    required this.timestamp,
    required this.rawText,
    this.processedText,
    required this.recordingDurationMs,
    required this.transcriptionDurationMs,
    this.enhancementDurationMs,
    required this.charCount,
    required this.triggerMode,
    required this.wasEnhanced,
    this.wasModified,
    this.modelId,
    this.language,
    required this.hasRecording,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['timestamp'] = Variable<int>(timestamp);
    map['raw_text'] = Variable<String>(rawText);
    if (!nullToAbsent || processedText != null) {
      map['processed_text'] = Variable<String>(processedText);
    }
    map['recording_duration_ms'] = Variable<int>(recordingDurationMs);
    map['transcription_duration_ms'] = Variable<int>(transcriptionDurationMs);
    if (!nullToAbsent || enhancementDurationMs != null) {
      map['enhancement_duration_ms'] = Variable<int>(enhancementDurationMs);
    }
    map['char_count'] = Variable<int>(charCount);
    map['trigger_mode'] = Variable<String>(triggerMode);
    map['was_enhanced'] = Variable<bool>(wasEnhanced);
    if (!nullToAbsent || wasModified != null) {
      map['was_modified'] = Variable<bool>(wasModified);
    }
    if (!nullToAbsent || modelId != null) {
      map['model_id'] = Variable<String>(modelId);
    }
    if (!nullToAbsent || language != null) {
      map['language'] = Variable<String>(language);
    }
    map['has_recording'] = Variable<bool>(hasRecording);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TranscriptionsCompanion toCompanion(bool nullToAbsent) {
    return TranscriptionsCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      rawText: Value(rawText),
      processedText: processedText == null && nullToAbsent
          ? const Value.absent()
          : Value(processedText),
      recordingDurationMs: Value(recordingDurationMs),
      transcriptionDurationMs: Value(transcriptionDurationMs),
      enhancementDurationMs: enhancementDurationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(enhancementDurationMs),
      charCount: Value(charCount),
      triggerMode: Value(triggerMode),
      wasEnhanced: Value(wasEnhanced),
      wasModified: wasModified == null && nullToAbsent
          ? const Value.absent()
          : Value(wasModified),
      modelId: modelId == null && nullToAbsent
          ? const Value.absent()
          : Value(modelId),
      language: language == null && nullToAbsent
          ? const Value.absent()
          : Value(language),
      hasRecording: Value(hasRecording),
      createdAt: Value(createdAt),
    );
  }

  factory Transcription.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transcription(
      id: serializer.fromJson<String>(json['id']),
      timestamp: serializer.fromJson<int>(json['timestamp']),
      rawText: serializer.fromJson<String>(json['rawText']),
      processedText: serializer.fromJson<String?>(json['processedText']),
      recordingDurationMs: serializer.fromJson<int>(
        json['recordingDurationMs'],
      ),
      transcriptionDurationMs: serializer.fromJson<int>(
        json['transcriptionDurationMs'],
      ),
      enhancementDurationMs: serializer.fromJson<int?>(
        json['enhancementDurationMs'],
      ),
      charCount: serializer.fromJson<int>(json['charCount']),
      triggerMode: serializer.fromJson<String>(json['triggerMode']),
      wasEnhanced: serializer.fromJson<bool>(json['wasEnhanced']),
      wasModified: serializer.fromJson<bool?>(json['wasModified']),
      modelId: serializer.fromJson<String?>(json['modelId']),
      language: serializer.fromJson<String?>(json['language']),
      hasRecording: serializer.fromJson<bool>(json['hasRecording']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'timestamp': serializer.toJson<int>(timestamp),
      'rawText': serializer.toJson<String>(rawText),
      'processedText': serializer.toJson<String?>(processedText),
      'recordingDurationMs': serializer.toJson<int>(recordingDurationMs),
      'transcriptionDurationMs': serializer.toJson<int>(
        transcriptionDurationMs,
      ),
      'enhancementDurationMs': serializer.toJson<int?>(enhancementDurationMs),
      'charCount': serializer.toJson<int>(charCount),
      'triggerMode': serializer.toJson<String>(triggerMode),
      'wasEnhanced': serializer.toJson<bool>(wasEnhanced),
      'wasModified': serializer.toJson<bool?>(wasModified),
      'modelId': serializer.toJson<String?>(modelId),
      'language': serializer.toJson<String?>(language),
      'hasRecording': serializer.toJson<bool>(hasRecording),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Transcription copyWith({
    String? id,
    int? timestamp,
    String? rawText,
    Value<String?> processedText = const Value.absent(),
    int? recordingDurationMs,
    int? transcriptionDurationMs,
    Value<int?> enhancementDurationMs = const Value.absent(),
    int? charCount,
    String? triggerMode,
    bool? wasEnhanced,
    Value<bool?> wasModified = const Value.absent(),
    Value<String?> modelId = const Value.absent(),
    Value<String?> language = const Value.absent(),
    bool? hasRecording,
    DateTime? createdAt,
  }) => Transcription(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    rawText: rawText ?? this.rawText,
    processedText: processedText.present
        ? processedText.value
        : this.processedText,
    recordingDurationMs: recordingDurationMs ?? this.recordingDurationMs,
    transcriptionDurationMs:
        transcriptionDurationMs ?? this.transcriptionDurationMs,
    enhancementDurationMs: enhancementDurationMs.present
        ? enhancementDurationMs.value
        : this.enhancementDurationMs,
    charCount: charCount ?? this.charCount,
    triggerMode: triggerMode ?? this.triggerMode,
    wasEnhanced: wasEnhanced ?? this.wasEnhanced,
    wasModified: wasModified.present ? wasModified.value : this.wasModified,
    modelId: modelId.present ? modelId.value : this.modelId,
    language: language.present ? language.value : this.language,
    hasRecording: hasRecording ?? this.hasRecording,
    createdAt: createdAt ?? this.createdAt,
  );
  Transcription copyWithCompanion(TranscriptionsCompanion data) {
    return Transcription(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      processedText: data.processedText.present
          ? data.processedText.value
          : this.processedText,
      recordingDurationMs: data.recordingDurationMs.present
          ? data.recordingDurationMs.value
          : this.recordingDurationMs,
      transcriptionDurationMs: data.transcriptionDurationMs.present
          ? data.transcriptionDurationMs.value
          : this.transcriptionDurationMs,
      enhancementDurationMs: data.enhancementDurationMs.present
          ? data.enhancementDurationMs.value
          : this.enhancementDurationMs,
      charCount: data.charCount.present ? data.charCount.value : this.charCount,
      triggerMode: data.triggerMode.present
          ? data.triggerMode.value
          : this.triggerMode,
      wasEnhanced: data.wasEnhanced.present
          ? data.wasEnhanced.value
          : this.wasEnhanced,
      wasModified: data.wasModified.present
          ? data.wasModified.value
          : this.wasModified,
      modelId: data.modelId.present ? data.modelId.value : this.modelId,
      language: data.language.present ? data.language.value : this.language,
      hasRecording: data.hasRecording.present
          ? data.hasRecording.value
          : this.hasRecording,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transcription(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('rawText: $rawText, ')
          ..write('processedText: $processedText, ')
          ..write('recordingDurationMs: $recordingDurationMs, ')
          ..write('transcriptionDurationMs: $transcriptionDurationMs, ')
          ..write('enhancementDurationMs: $enhancementDurationMs, ')
          ..write('charCount: $charCount, ')
          ..write('triggerMode: $triggerMode, ')
          ..write('wasEnhanced: $wasEnhanced, ')
          ..write('wasModified: $wasModified, ')
          ..write('modelId: $modelId, ')
          ..write('language: $language, ')
          ..write('hasRecording: $hasRecording, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    timestamp,
    rawText,
    processedText,
    recordingDurationMs,
    transcriptionDurationMs,
    enhancementDurationMs,
    charCount,
    triggerMode,
    wasEnhanced,
    wasModified,
    modelId,
    language,
    hasRecording,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transcription &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.rawText == this.rawText &&
          other.processedText == this.processedText &&
          other.recordingDurationMs == this.recordingDurationMs &&
          other.transcriptionDurationMs == this.transcriptionDurationMs &&
          other.enhancementDurationMs == this.enhancementDurationMs &&
          other.charCount == this.charCount &&
          other.triggerMode == this.triggerMode &&
          other.wasEnhanced == this.wasEnhanced &&
          other.wasModified == this.wasModified &&
          other.modelId == this.modelId &&
          other.language == this.language &&
          other.hasRecording == this.hasRecording &&
          other.createdAt == this.createdAt);
}

class TranscriptionsCompanion extends UpdateCompanion<Transcription> {
  final Value<String> id;
  final Value<int> timestamp;
  final Value<String> rawText;
  final Value<String?> processedText;
  final Value<int> recordingDurationMs;
  final Value<int> transcriptionDurationMs;
  final Value<int?> enhancementDurationMs;
  final Value<int> charCount;
  final Value<String> triggerMode;
  final Value<bool> wasEnhanced;
  final Value<bool?> wasModified;
  final Value<String?> modelId;
  final Value<String?> language;
  final Value<bool> hasRecording;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const TranscriptionsCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.rawText = const Value.absent(),
    this.processedText = const Value.absent(),
    this.recordingDurationMs = const Value.absent(),
    this.transcriptionDurationMs = const Value.absent(),
    this.enhancementDurationMs = const Value.absent(),
    this.charCount = const Value.absent(),
    this.triggerMode = const Value.absent(),
    this.wasEnhanced = const Value.absent(),
    this.wasModified = const Value.absent(),
    this.modelId = const Value.absent(),
    this.language = const Value.absent(),
    this.hasRecording = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TranscriptionsCompanion.insert({
    required String id,
    required int timestamp,
    required String rawText,
    this.processedText = const Value.absent(),
    required int recordingDurationMs,
    required int transcriptionDurationMs,
    this.enhancementDurationMs = const Value.absent(),
    required int charCount,
    required String triggerMode,
    this.wasEnhanced = const Value.absent(),
    this.wasModified = const Value.absent(),
    this.modelId = const Value.absent(),
    this.language = const Value.absent(),
    this.hasRecording = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       timestamp = Value(timestamp),
       rawText = Value(rawText),
       recordingDurationMs = Value(recordingDurationMs),
       transcriptionDurationMs = Value(transcriptionDurationMs),
       charCount = Value(charCount),
       triggerMode = Value(triggerMode);
  static Insertable<Transcription> custom({
    Expression<String>? id,
    Expression<int>? timestamp,
    Expression<String>? rawText,
    Expression<String>? processedText,
    Expression<int>? recordingDurationMs,
    Expression<int>? transcriptionDurationMs,
    Expression<int>? enhancementDurationMs,
    Expression<int>? charCount,
    Expression<String>? triggerMode,
    Expression<bool>? wasEnhanced,
    Expression<bool>? wasModified,
    Expression<String>? modelId,
    Expression<String>? language,
    Expression<bool>? hasRecording,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (rawText != null) 'raw_text': rawText,
      if (processedText != null) 'processed_text': processedText,
      if (recordingDurationMs != null)
        'recording_duration_ms': recordingDurationMs,
      if (transcriptionDurationMs != null)
        'transcription_duration_ms': transcriptionDurationMs,
      if (enhancementDurationMs != null)
        'enhancement_duration_ms': enhancementDurationMs,
      if (charCount != null) 'char_count': charCount,
      if (triggerMode != null) 'trigger_mode': triggerMode,
      if (wasEnhanced != null) 'was_enhanced': wasEnhanced,
      if (wasModified != null) 'was_modified': wasModified,
      if (modelId != null) 'model_id': modelId,
      if (language != null) 'language': language,
      if (hasRecording != null) 'has_recording': hasRecording,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TranscriptionsCompanion copyWith({
    Value<String>? id,
    Value<int>? timestamp,
    Value<String>? rawText,
    Value<String?>? processedText,
    Value<int>? recordingDurationMs,
    Value<int>? transcriptionDurationMs,
    Value<int?>? enhancementDurationMs,
    Value<int>? charCount,
    Value<String>? triggerMode,
    Value<bool>? wasEnhanced,
    Value<bool?>? wasModified,
    Value<String?>? modelId,
    Value<String?>? language,
    Value<bool>? hasRecording,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return TranscriptionsCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      rawText: rawText ?? this.rawText,
      processedText: processedText ?? this.processedText,
      recordingDurationMs: recordingDurationMs ?? this.recordingDurationMs,
      transcriptionDurationMs:
          transcriptionDurationMs ?? this.transcriptionDurationMs,
      enhancementDurationMs:
          enhancementDurationMs ?? this.enhancementDurationMs,
      charCount: charCount ?? this.charCount,
      triggerMode: triggerMode ?? this.triggerMode,
      wasEnhanced: wasEnhanced ?? this.wasEnhanced,
      wasModified: wasModified ?? this.wasModified,
      modelId: modelId ?? this.modelId,
      language: language ?? this.language,
      hasRecording: hasRecording ?? this.hasRecording,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<int>(timestamp.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
    }
    if (processedText.present) {
      map['processed_text'] = Variable<String>(processedText.value);
    }
    if (recordingDurationMs.present) {
      map['recording_duration_ms'] = Variable<int>(recordingDurationMs.value);
    }
    if (transcriptionDurationMs.present) {
      map['transcription_duration_ms'] = Variable<int>(
        transcriptionDurationMs.value,
      );
    }
    if (enhancementDurationMs.present) {
      map['enhancement_duration_ms'] = Variable<int>(
        enhancementDurationMs.value,
      );
    }
    if (charCount.present) {
      map['char_count'] = Variable<int>(charCount.value);
    }
    if (triggerMode.present) {
      map['trigger_mode'] = Variable<String>(triggerMode.value);
    }
    if (wasEnhanced.present) {
      map['was_enhanced'] = Variable<bool>(wasEnhanced.value);
    }
    if (wasModified.present) {
      map['was_modified'] = Variable<bool>(wasModified.value);
    }
    if (modelId.present) {
      map['model_id'] = Variable<String>(modelId.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (hasRecording.present) {
      map['has_recording'] = Variable<bool>(hasRecording.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TranscriptionsCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('rawText: $rawText, ')
          ..write('processedText: $processedText, ')
          ..write('recordingDurationMs: $recordingDurationMs, ')
          ..write('transcriptionDurationMs: $transcriptionDurationMs, ')
          ..write('enhancementDurationMs: $enhancementDurationMs, ')
          ..write('charCount: $charCount, ')
          ..write('triggerMode: $triggerMode, ')
          ..write('wasEnhanced: $wasEnhanced, ')
          ..write('wasModified: $wasModified, ')
          ..write('modelId: $modelId, ')
          ..write('language: $language, ')
          ..write('hasRecording: $hasRecording, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VocabularyTable extends Vocabulary
    with TableInfo<$VocabularyTable, VocabularyData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VocabularyTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _termMeta = const VerificationMeta('term');
  @override
  late final GeneratedColumn<String> term = GeneratedColumn<String>(
    'term',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<int> weight = GeneratedColumn<int>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, term, weight, source, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vocabulary';
  @override
  VerificationContext validateIntegrity(
    Insertable<VocabularyData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('term')) {
      context.handle(
        _termMeta,
        term.isAcceptableOrUnknown(data['term']!, _termMeta),
      );
    } else if (isInserting) {
      context.missing(_termMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VocabularyData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VocabularyData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      term: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term'],
      )!,
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weight'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $VocabularyTable createAlias(String alias) {
    return $VocabularyTable(attachedDatabase, alias);
  }
}

class VocabularyData extends DataClass implements Insertable<VocabularyData> {
  final String id;
  final String term;
  final int weight;
  final String source;
  final DateTime createdAt;
  const VocabularyData({
    required this.id,
    required this.term,
    required this.weight,
    required this.source,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['term'] = Variable<String>(term);
    map['weight'] = Variable<int>(weight);
    map['source'] = Variable<String>(source);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  VocabularyCompanion toCompanion(bool nullToAbsent) {
    return VocabularyCompanion(
      id: Value(id),
      term: Value(term),
      weight: Value(weight),
      source: Value(source),
      createdAt: Value(createdAt),
    );
  }

  factory VocabularyData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VocabularyData(
      id: serializer.fromJson<String>(json['id']),
      term: serializer.fromJson<String>(json['term']),
      weight: serializer.fromJson<int>(json['weight']),
      source: serializer.fromJson<String>(json['source']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'term': serializer.toJson<String>(term),
      'weight': serializer.toJson<int>(weight),
      'source': serializer.toJson<String>(source),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  VocabularyData copyWith({
    String? id,
    String? term,
    int? weight,
    String? source,
    DateTime? createdAt,
  }) => VocabularyData(
    id: id ?? this.id,
    term: term ?? this.term,
    weight: weight ?? this.weight,
    source: source ?? this.source,
    createdAt: createdAt ?? this.createdAt,
  );
  VocabularyData copyWithCompanion(VocabularyCompanion data) {
    return VocabularyData(
      id: data.id.present ? data.id.value : this.id,
      term: data.term.present ? data.term.value : this.term,
      weight: data.weight.present ? data.weight.value : this.weight,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VocabularyData(')
          ..write('id: $id, ')
          ..write('term: $term, ')
          ..write('weight: $weight, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, term, weight, source, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VocabularyData &&
          other.id == this.id &&
          other.term == this.term &&
          other.weight == this.weight &&
          other.source == this.source &&
          other.createdAt == this.createdAt);
}

class VocabularyCompanion extends UpdateCompanion<VocabularyData> {
  final Value<String> id;
  final Value<String> term;
  final Value<int> weight;
  final Value<String> source;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const VocabularyCompanion({
    this.id = const Value.absent(),
    this.term = const Value.absent(),
    this.weight = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VocabularyCompanion.insert({
    required String id,
    required String term,
    this.weight = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       term = Value(term);
  static Insertable<VocabularyData> custom({
    Expression<String>? id,
    Expression<String>? term,
    Expression<int>? weight,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (term != null) 'term': term,
      if (weight != null) 'weight': weight,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VocabularyCompanion copyWith({
    Value<String>? id,
    Value<String>? term,
    Value<int>? weight,
    Value<String>? source,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return VocabularyCompanion(
      id: id ?? this.id,
      term: term ?? this.term,
      weight: weight ?? this.weight,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (term.present) {
      map['term'] = Variable<String>(term.value);
    }
    if (weight.present) {
      map['weight'] = Variable<int>(weight.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VocabularyCompanion(')
          ..write('id: $id, ')
          ..write('term: $term, ')
          ..write('weight: $weight, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ApiUsageTable extends ApiUsage
    with TableInfo<$ApiUsageTable, ApiUsageData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ApiUsageTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transcriptionIdMeta = const VerificationMeta(
    'transcriptionId',
  );
  @override
  late final GeneratedColumn<String> transcriptionId = GeneratedColumn<String>(
    'transcription_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transcriptions (id)',
    ),
  );
  static const VerificationMeta _apiTypeMeta = const VerificationMeta(
    'apiType',
  );
  @override
  late final GeneratedColumn<String> apiType = GeneratedColumn<String>(
    'api_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _promptTokensMeta = const VerificationMeta(
    'promptTokens',
  );
  @override
  late final GeneratedColumn<int> promptTokens = GeneratedColumn<int>(
    'prompt_tokens',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completionTokensMeta = const VerificationMeta(
    'completionTokens',
  );
  @override
  late final GeneratedColumn<int> completionTokens = GeneratedColumn<int>(
    'completion_tokens',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalTokensMeta = const VerificationMeta(
    'totalTokens',
  );
  @override
  late final GeneratedColumn<int> totalTokens = GeneratedColumn<int>(
    'total_tokens',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _promptTimeMsMeta = const VerificationMeta(
    'promptTimeMs',
  );
  @override
  late final GeneratedColumn<double> promptTimeMs = GeneratedColumn<double>(
    'prompt_time_ms',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completionTimeMsMeta = const VerificationMeta(
    'completionTimeMs',
  );
  @override
  late final GeneratedColumn<double> completionTimeMs = GeneratedColumn<double>(
    'completion_time_ms',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalTimeMsMeta = const VerificationMeta(
    'totalTimeMs',
  );
  @override
  late final GeneratedColumn<double> totalTimeMs = GeneratedColumn<double>(
    'total_time_ms',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioDurationMsMeta = const VerificationMeta(
    'audioDurationMs',
  );
  @override
  late final GeneratedColumn<int> audioDurationMs = GeneratedColumn<int>(
    'audio_duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estimatedCostCeilingMeta =
      const VerificationMeta('estimatedCostCeiling');
  @override
  late final GeneratedColumn<double> estimatedCostCeiling =
      GeneratedColumn<double>(
        'estimated_cost_ceiling',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    transcriptionId,
    apiType,
    model,
    promptTokens,
    completionTokens,
    totalTokens,
    promptTimeMs,
    completionTimeMs,
    totalTimeMs,
    audioDurationMs,
    estimatedCostCeiling,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'api_usage';
  @override
  VerificationContext validateIntegrity(
    Insertable<ApiUsageData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('transcription_id')) {
      context.handle(
        _transcriptionIdMeta,
        transcriptionId.isAcceptableOrUnknown(
          data['transcription_id']!,
          _transcriptionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transcriptionIdMeta);
    }
    if (data.containsKey('api_type')) {
      context.handle(
        _apiTypeMeta,
        apiType.isAcceptableOrUnknown(data['api_type']!, _apiTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_apiTypeMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('prompt_tokens')) {
      context.handle(
        _promptTokensMeta,
        promptTokens.isAcceptableOrUnknown(
          data['prompt_tokens']!,
          _promptTokensMeta,
        ),
      );
    }
    if (data.containsKey('completion_tokens')) {
      context.handle(
        _completionTokensMeta,
        completionTokens.isAcceptableOrUnknown(
          data['completion_tokens']!,
          _completionTokensMeta,
        ),
      );
    }
    if (data.containsKey('total_tokens')) {
      context.handle(
        _totalTokensMeta,
        totalTokens.isAcceptableOrUnknown(
          data['total_tokens']!,
          _totalTokensMeta,
        ),
      );
    }
    if (data.containsKey('prompt_time_ms')) {
      context.handle(
        _promptTimeMsMeta,
        promptTimeMs.isAcceptableOrUnknown(
          data['prompt_time_ms']!,
          _promptTimeMsMeta,
        ),
      );
    }
    if (data.containsKey('completion_time_ms')) {
      context.handle(
        _completionTimeMsMeta,
        completionTimeMs.isAcceptableOrUnknown(
          data['completion_time_ms']!,
          _completionTimeMsMeta,
        ),
      );
    }
    if (data.containsKey('total_time_ms')) {
      context.handle(
        _totalTimeMsMeta,
        totalTimeMs.isAcceptableOrUnknown(
          data['total_time_ms']!,
          _totalTimeMsMeta,
        ),
      );
    }
    if (data.containsKey('audio_duration_ms')) {
      context.handle(
        _audioDurationMsMeta,
        audioDurationMs.isAcceptableOrUnknown(
          data['audio_duration_ms']!,
          _audioDurationMsMeta,
        ),
      );
    }
    if (data.containsKey('estimated_cost_ceiling')) {
      context.handle(
        _estimatedCostCeilingMeta,
        estimatedCostCeiling.isAcceptableOrUnknown(
          data['estimated_cost_ceiling']!,
          _estimatedCostCeilingMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ApiUsageData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ApiUsageData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      transcriptionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcription_id'],
      )!,
      apiType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}api_type'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      promptTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prompt_tokens'],
      ),
      completionTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completion_tokens'],
      ),
      totalTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_tokens'],
      ),
      promptTimeMs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}prompt_time_ms'],
      ),
      completionTimeMs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}completion_time_ms'],
      ),
      totalTimeMs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_time_ms'],
      ),
      audioDurationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}audio_duration_ms'],
      ),
      estimatedCostCeiling: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}estimated_cost_ceiling'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ApiUsageTable createAlias(String alias) {
    return $ApiUsageTable(attachedDatabase, alias);
  }
}

class ApiUsageData extends DataClass implements Insertable<ApiUsageData> {
  final String id;
  final String transcriptionId;
  final String apiType;
  final String model;
  final int? promptTokens;
  final int? completionTokens;
  final int? totalTokens;
  final double? promptTimeMs;
  final double? completionTimeMs;
  final double? totalTimeMs;
  final int? audioDurationMs;
  final double? estimatedCostCeiling;
  final DateTime createdAt;
  const ApiUsageData({
    required this.id,
    required this.transcriptionId,
    required this.apiType,
    required this.model,
    this.promptTokens,
    this.completionTokens,
    this.totalTokens,
    this.promptTimeMs,
    this.completionTimeMs,
    this.totalTimeMs,
    this.audioDurationMs,
    this.estimatedCostCeiling,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['transcription_id'] = Variable<String>(transcriptionId);
    map['api_type'] = Variable<String>(apiType);
    map['model'] = Variable<String>(model);
    if (!nullToAbsent || promptTokens != null) {
      map['prompt_tokens'] = Variable<int>(promptTokens);
    }
    if (!nullToAbsent || completionTokens != null) {
      map['completion_tokens'] = Variable<int>(completionTokens);
    }
    if (!nullToAbsent || totalTokens != null) {
      map['total_tokens'] = Variable<int>(totalTokens);
    }
    if (!nullToAbsent || promptTimeMs != null) {
      map['prompt_time_ms'] = Variable<double>(promptTimeMs);
    }
    if (!nullToAbsent || completionTimeMs != null) {
      map['completion_time_ms'] = Variable<double>(completionTimeMs);
    }
    if (!nullToAbsent || totalTimeMs != null) {
      map['total_time_ms'] = Variable<double>(totalTimeMs);
    }
    if (!nullToAbsent || audioDurationMs != null) {
      map['audio_duration_ms'] = Variable<int>(audioDurationMs);
    }
    if (!nullToAbsent || estimatedCostCeiling != null) {
      map['estimated_cost_ceiling'] = Variable<double>(estimatedCostCeiling);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ApiUsageCompanion toCompanion(bool nullToAbsent) {
    return ApiUsageCompanion(
      id: Value(id),
      transcriptionId: Value(transcriptionId),
      apiType: Value(apiType),
      model: Value(model),
      promptTokens: promptTokens == null && nullToAbsent
          ? const Value.absent()
          : Value(promptTokens),
      completionTokens: completionTokens == null && nullToAbsent
          ? const Value.absent()
          : Value(completionTokens),
      totalTokens: totalTokens == null && nullToAbsent
          ? const Value.absent()
          : Value(totalTokens),
      promptTimeMs: promptTimeMs == null && nullToAbsent
          ? const Value.absent()
          : Value(promptTimeMs),
      completionTimeMs: completionTimeMs == null && nullToAbsent
          ? const Value.absent()
          : Value(completionTimeMs),
      totalTimeMs: totalTimeMs == null && nullToAbsent
          ? const Value.absent()
          : Value(totalTimeMs),
      audioDurationMs: audioDurationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(audioDurationMs),
      estimatedCostCeiling: estimatedCostCeiling == null && nullToAbsent
          ? const Value.absent()
          : Value(estimatedCostCeiling),
      createdAt: Value(createdAt),
    );
  }

  factory ApiUsageData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ApiUsageData(
      id: serializer.fromJson<String>(json['id']),
      transcriptionId: serializer.fromJson<String>(json['transcriptionId']),
      apiType: serializer.fromJson<String>(json['apiType']),
      model: serializer.fromJson<String>(json['model']),
      promptTokens: serializer.fromJson<int?>(json['promptTokens']),
      completionTokens: serializer.fromJson<int?>(json['completionTokens']),
      totalTokens: serializer.fromJson<int?>(json['totalTokens']),
      promptTimeMs: serializer.fromJson<double?>(json['promptTimeMs']),
      completionTimeMs: serializer.fromJson<double?>(json['completionTimeMs']),
      totalTimeMs: serializer.fromJson<double?>(json['totalTimeMs']),
      audioDurationMs: serializer.fromJson<int?>(json['audioDurationMs']),
      estimatedCostCeiling: serializer.fromJson<double?>(
        json['estimatedCostCeiling'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'transcriptionId': serializer.toJson<String>(transcriptionId),
      'apiType': serializer.toJson<String>(apiType),
      'model': serializer.toJson<String>(model),
      'promptTokens': serializer.toJson<int?>(promptTokens),
      'completionTokens': serializer.toJson<int?>(completionTokens),
      'totalTokens': serializer.toJson<int?>(totalTokens),
      'promptTimeMs': serializer.toJson<double?>(promptTimeMs),
      'completionTimeMs': serializer.toJson<double?>(completionTimeMs),
      'totalTimeMs': serializer.toJson<double?>(totalTimeMs),
      'audioDurationMs': serializer.toJson<int?>(audioDurationMs),
      'estimatedCostCeiling': serializer.toJson<double?>(estimatedCostCeiling),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ApiUsageData copyWith({
    String? id,
    String? transcriptionId,
    String? apiType,
    String? model,
    Value<int?> promptTokens = const Value.absent(),
    Value<int?> completionTokens = const Value.absent(),
    Value<int?> totalTokens = const Value.absent(),
    Value<double?> promptTimeMs = const Value.absent(),
    Value<double?> completionTimeMs = const Value.absent(),
    Value<double?> totalTimeMs = const Value.absent(),
    Value<int?> audioDurationMs = const Value.absent(),
    Value<double?> estimatedCostCeiling = const Value.absent(),
    DateTime? createdAt,
  }) => ApiUsageData(
    id: id ?? this.id,
    transcriptionId: transcriptionId ?? this.transcriptionId,
    apiType: apiType ?? this.apiType,
    model: model ?? this.model,
    promptTokens: promptTokens.present ? promptTokens.value : this.promptTokens,
    completionTokens: completionTokens.present
        ? completionTokens.value
        : this.completionTokens,
    totalTokens: totalTokens.present ? totalTokens.value : this.totalTokens,
    promptTimeMs: promptTimeMs.present ? promptTimeMs.value : this.promptTimeMs,
    completionTimeMs: completionTimeMs.present
        ? completionTimeMs.value
        : this.completionTimeMs,
    totalTimeMs: totalTimeMs.present ? totalTimeMs.value : this.totalTimeMs,
    audioDurationMs: audioDurationMs.present
        ? audioDurationMs.value
        : this.audioDurationMs,
    estimatedCostCeiling: estimatedCostCeiling.present
        ? estimatedCostCeiling.value
        : this.estimatedCostCeiling,
    createdAt: createdAt ?? this.createdAt,
  );
  ApiUsageData copyWithCompanion(ApiUsageCompanion data) {
    return ApiUsageData(
      id: data.id.present ? data.id.value : this.id,
      transcriptionId: data.transcriptionId.present
          ? data.transcriptionId.value
          : this.transcriptionId,
      apiType: data.apiType.present ? data.apiType.value : this.apiType,
      model: data.model.present ? data.model.value : this.model,
      promptTokens: data.promptTokens.present
          ? data.promptTokens.value
          : this.promptTokens,
      completionTokens: data.completionTokens.present
          ? data.completionTokens.value
          : this.completionTokens,
      totalTokens: data.totalTokens.present
          ? data.totalTokens.value
          : this.totalTokens,
      promptTimeMs: data.promptTimeMs.present
          ? data.promptTimeMs.value
          : this.promptTimeMs,
      completionTimeMs: data.completionTimeMs.present
          ? data.completionTimeMs.value
          : this.completionTimeMs,
      totalTimeMs: data.totalTimeMs.present
          ? data.totalTimeMs.value
          : this.totalTimeMs,
      audioDurationMs: data.audioDurationMs.present
          ? data.audioDurationMs.value
          : this.audioDurationMs,
      estimatedCostCeiling: data.estimatedCostCeiling.present
          ? data.estimatedCostCeiling.value
          : this.estimatedCostCeiling,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ApiUsageData(')
          ..write('id: $id, ')
          ..write('transcriptionId: $transcriptionId, ')
          ..write('apiType: $apiType, ')
          ..write('model: $model, ')
          ..write('promptTokens: $promptTokens, ')
          ..write('completionTokens: $completionTokens, ')
          ..write('totalTokens: $totalTokens, ')
          ..write('promptTimeMs: $promptTimeMs, ')
          ..write('completionTimeMs: $completionTimeMs, ')
          ..write('totalTimeMs: $totalTimeMs, ')
          ..write('audioDurationMs: $audioDurationMs, ')
          ..write('estimatedCostCeiling: $estimatedCostCeiling, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    transcriptionId,
    apiType,
    model,
    promptTokens,
    completionTokens,
    totalTokens,
    promptTimeMs,
    completionTimeMs,
    totalTimeMs,
    audioDurationMs,
    estimatedCostCeiling,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ApiUsageData &&
          other.id == this.id &&
          other.transcriptionId == this.transcriptionId &&
          other.apiType == this.apiType &&
          other.model == this.model &&
          other.promptTokens == this.promptTokens &&
          other.completionTokens == this.completionTokens &&
          other.totalTokens == this.totalTokens &&
          other.promptTimeMs == this.promptTimeMs &&
          other.completionTimeMs == this.completionTimeMs &&
          other.totalTimeMs == this.totalTimeMs &&
          other.audioDurationMs == this.audioDurationMs &&
          other.estimatedCostCeiling == this.estimatedCostCeiling &&
          other.createdAt == this.createdAt);
}

class ApiUsageCompanion extends UpdateCompanion<ApiUsageData> {
  final Value<String> id;
  final Value<String> transcriptionId;
  final Value<String> apiType;
  final Value<String> model;
  final Value<int?> promptTokens;
  final Value<int?> completionTokens;
  final Value<int?> totalTokens;
  final Value<double?> promptTimeMs;
  final Value<double?> completionTimeMs;
  final Value<double?> totalTimeMs;
  final Value<int?> audioDurationMs;
  final Value<double?> estimatedCostCeiling;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ApiUsageCompanion({
    this.id = const Value.absent(),
    this.transcriptionId = const Value.absent(),
    this.apiType = const Value.absent(),
    this.model = const Value.absent(),
    this.promptTokens = const Value.absent(),
    this.completionTokens = const Value.absent(),
    this.totalTokens = const Value.absent(),
    this.promptTimeMs = const Value.absent(),
    this.completionTimeMs = const Value.absent(),
    this.totalTimeMs = const Value.absent(),
    this.audioDurationMs = const Value.absent(),
    this.estimatedCostCeiling = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ApiUsageCompanion.insert({
    required String id,
    required String transcriptionId,
    required String apiType,
    required String model,
    this.promptTokens = const Value.absent(),
    this.completionTokens = const Value.absent(),
    this.totalTokens = const Value.absent(),
    this.promptTimeMs = const Value.absent(),
    this.completionTimeMs = const Value.absent(),
    this.totalTimeMs = const Value.absent(),
    this.audioDurationMs = const Value.absent(),
    this.estimatedCostCeiling = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       transcriptionId = Value(transcriptionId),
       apiType = Value(apiType),
       model = Value(model);
  static Insertable<ApiUsageData> custom({
    Expression<String>? id,
    Expression<String>? transcriptionId,
    Expression<String>? apiType,
    Expression<String>? model,
    Expression<int>? promptTokens,
    Expression<int>? completionTokens,
    Expression<int>? totalTokens,
    Expression<double>? promptTimeMs,
    Expression<double>? completionTimeMs,
    Expression<double>? totalTimeMs,
    Expression<int>? audioDurationMs,
    Expression<double>? estimatedCostCeiling,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transcriptionId != null) 'transcription_id': transcriptionId,
      if (apiType != null) 'api_type': apiType,
      if (model != null) 'model': model,
      if (promptTokens != null) 'prompt_tokens': promptTokens,
      if (completionTokens != null) 'completion_tokens': completionTokens,
      if (totalTokens != null) 'total_tokens': totalTokens,
      if (promptTimeMs != null) 'prompt_time_ms': promptTimeMs,
      if (completionTimeMs != null) 'completion_time_ms': completionTimeMs,
      if (totalTimeMs != null) 'total_time_ms': totalTimeMs,
      if (audioDurationMs != null) 'audio_duration_ms': audioDurationMs,
      if (estimatedCostCeiling != null)
        'estimated_cost_ceiling': estimatedCostCeiling,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ApiUsageCompanion copyWith({
    Value<String>? id,
    Value<String>? transcriptionId,
    Value<String>? apiType,
    Value<String>? model,
    Value<int?>? promptTokens,
    Value<int?>? completionTokens,
    Value<int?>? totalTokens,
    Value<double?>? promptTimeMs,
    Value<double?>? completionTimeMs,
    Value<double?>? totalTimeMs,
    Value<int?>? audioDurationMs,
    Value<double?>? estimatedCostCeiling,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ApiUsageCompanion(
      id: id ?? this.id,
      transcriptionId: transcriptionId ?? this.transcriptionId,
      apiType: apiType ?? this.apiType,
      model: model ?? this.model,
      promptTokens: promptTokens ?? this.promptTokens,
      completionTokens: completionTokens ?? this.completionTokens,
      totalTokens: totalTokens ?? this.totalTokens,
      promptTimeMs: promptTimeMs ?? this.promptTimeMs,
      completionTimeMs: completionTimeMs ?? this.completionTimeMs,
      totalTimeMs: totalTimeMs ?? this.totalTimeMs,
      audioDurationMs: audioDurationMs ?? this.audioDurationMs,
      estimatedCostCeiling: estimatedCostCeiling ?? this.estimatedCostCeiling,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (transcriptionId.present) {
      map['transcription_id'] = Variable<String>(transcriptionId.value);
    }
    if (apiType.present) {
      map['api_type'] = Variable<String>(apiType.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (promptTokens.present) {
      map['prompt_tokens'] = Variable<int>(promptTokens.value);
    }
    if (completionTokens.present) {
      map['completion_tokens'] = Variable<int>(completionTokens.value);
    }
    if (totalTokens.present) {
      map['total_tokens'] = Variable<int>(totalTokens.value);
    }
    if (promptTimeMs.present) {
      map['prompt_time_ms'] = Variable<double>(promptTimeMs.value);
    }
    if (completionTimeMs.present) {
      map['completion_time_ms'] = Variable<double>(completionTimeMs.value);
    }
    if (totalTimeMs.present) {
      map['total_time_ms'] = Variable<double>(totalTimeMs.value);
    }
    if (audioDurationMs.present) {
      map['audio_duration_ms'] = Variable<int>(audioDurationMs.value);
    }
    if (estimatedCostCeiling.present) {
      map['estimated_cost_ceiling'] = Variable<double>(
        estimatedCostCeiling.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ApiUsageCompanion(')
          ..write('id: $id, ')
          ..write('transcriptionId: $transcriptionId, ')
          ..write('apiType: $apiType, ')
          ..write('model: $model, ')
          ..write('promptTokens: $promptTokens, ')
          ..write('completionTokens: $completionTokens, ')
          ..write('totalTokens: $totalTokens, ')
          ..write('promptTimeMs: $promptTimeMs, ')
          ..write('completionTimeMs: $completionTimeMs, ')
          ..write('totalTimeMs: $totalTimeMs, ')
          ..write('audioDurationMs: $audioDurationMs, ')
          ..write('estimatedCostCeiling: $estimatedCostCeiling, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HallucinationTermsTable extends HallucinationTerms
    with TableInfo<$HallucinationTermsTable, HallucinationTerm> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HallucinationTermsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _termMeta = const VerificationMeta('term');
  @override
  late final GeneratedColumn<String> term = GeneratedColumn<String>(
    'term',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('zh'),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('builtin'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, term, language, source, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hallucination_terms';
  @override
  VerificationContext validateIntegrity(
    Insertable<HallucinationTerm> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('term')) {
      context.handle(
        _termMeta,
        term.isAcceptableOrUnknown(data['term']!, _termMeta),
      );
    } else if (isInserting) {
      context.missing(_termMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HallucinationTerm map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HallucinationTerm(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      term: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $HallucinationTermsTable createAlias(String alias) {
    return $HallucinationTermsTable(attachedDatabase, alias);
  }
}

class HallucinationTerm extends DataClass
    implements Insertable<HallucinationTerm> {
  final int id;
  final String term;
  final String language;
  final String source;
  final DateTime createdAt;
  const HallucinationTerm({
    required this.id,
    required this.term,
    required this.language,
    required this.source,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['term'] = Variable<String>(term);
    map['language'] = Variable<String>(language);
    map['source'] = Variable<String>(source);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HallucinationTermsCompanion toCompanion(bool nullToAbsent) {
    return HallucinationTermsCompanion(
      id: Value(id),
      term: Value(term),
      language: Value(language),
      source: Value(source),
      createdAt: Value(createdAt),
    );
  }

  factory HallucinationTerm.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HallucinationTerm(
      id: serializer.fromJson<int>(json['id']),
      term: serializer.fromJson<String>(json['term']),
      language: serializer.fromJson<String>(json['language']),
      source: serializer.fromJson<String>(json['source']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'term': serializer.toJson<String>(term),
      'language': serializer.toJson<String>(language),
      'source': serializer.toJson<String>(source),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  HallucinationTerm copyWith({
    int? id,
    String? term,
    String? language,
    String? source,
    DateTime? createdAt,
  }) => HallucinationTerm(
    id: id ?? this.id,
    term: term ?? this.term,
    language: language ?? this.language,
    source: source ?? this.source,
    createdAt: createdAt ?? this.createdAt,
  );
  HallucinationTerm copyWithCompanion(HallucinationTermsCompanion data) {
    return HallucinationTerm(
      id: data.id.present ? data.id.value : this.id,
      term: data.term.present ? data.term.value : this.term,
      language: data.language.present ? data.language.value : this.language,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HallucinationTerm(')
          ..write('id: $id, ')
          ..write('term: $term, ')
          ..write('language: $language, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, term, language, source, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HallucinationTerm &&
          other.id == this.id &&
          other.term == this.term &&
          other.language == this.language &&
          other.source == this.source &&
          other.createdAt == this.createdAt);
}

class HallucinationTermsCompanion extends UpdateCompanion<HallucinationTerm> {
  final Value<int> id;
  final Value<String> term;
  final Value<String> language;
  final Value<String> source;
  final Value<DateTime> createdAt;
  const HallucinationTermsCompanion({
    this.id = const Value.absent(),
    this.term = const Value.absent(),
    this.language = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  HallucinationTermsCompanion.insert({
    this.id = const Value.absent(),
    required String term,
    this.language = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : term = Value(term);
  static Insertable<HallucinationTerm> custom({
    Expression<int>? id,
    Expression<String>? term,
    Expression<String>? language,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (term != null) 'term': term,
      if (language != null) 'language': language,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  HallucinationTermsCompanion copyWith({
    Value<int>? id,
    Value<String>? term,
    Value<String>? language,
    Value<String>? source,
    Value<DateTime>? createdAt,
  }) {
    return HallucinationTermsCompanion(
      id: id ?? this.id,
      term: term ?? this.term,
      language: language ?? this.language,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (term.present) {
      map['term'] = Variable<String>(term.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HallucinationTermsCompanion(')
          ..write('id: $id, ')
          ..write('term: $term, ')
          ..write('language: $language, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SchemaVersionsTable extends SchemaVersions
    with TableInfo<$SchemaVersionsTable, SchemaVersionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SchemaVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [version];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schema_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SchemaVersionEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {version};
  @override
  SchemaVersionEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SchemaVersionEntry(
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
    );
  }

  @override
  $SchemaVersionsTable createAlias(String alias) {
    return $SchemaVersionsTable(attachedDatabase, alias);
  }
}

class SchemaVersionEntry extends DataClass
    implements Insertable<SchemaVersionEntry> {
  final int version;
  const SchemaVersionEntry({required this.version});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['version'] = Variable<int>(version);
    return map;
  }

  SchemaVersionsCompanion toCompanion(bool nullToAbsent) {
    return SchemaVersionsCompanion(version: Value(version));
  }

  factory SchemaVersionEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SchemaVersionEntry(
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'version': serializer.toJson<int>(version)};
  }

  SchemaVersionEntry copyWith({int? version}) =>
      SchemaVersionEntry(version: version ?? this.version);
  SchemaVersionEntry copyWithCompanion(SchemaVersionsCompanion data) {
    return SchemaVersionEntry(
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SchemaVersionEntry(')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => version.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SchemaVersionEntry && other.version == this.version);
}

class SchemaVersionsCompanion extends UpdateCompanion<SchemaVersionEntry> {
  final Value<int> version;
  const SchemaVersionsCompanion({this.version = const Value.absent()});
  SchemaVersionsCompanion.insert({this.version = const Value.absent()});
  static Insertable<SchemaVersionEntry> custom({Expression<int>? version}) {
    return RawValuesInsertable({if (version != null) 'version': version});
  }

  SchemaVersionsCompanion copyWith({Value<int>? version}) {
    return SchemaVersionsCompanion(version: version ?? this.version);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SchemaVersionsCompanion(')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TranscriptionsTable transcriptions = $TranscriptionsTable(this);
  late final $VocabularyTable vocabulary = $VocabularyTable(this);
  late final $ApiUsageTable apiUsage = $ApiUsageTable(this);
  late final $HallucinationTermsTable hallucinationTerms =
      $HallucinationTermsTable(this);
  late final $SchemaVersionsTable schemaVersions = $SchemaVersionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    transcriptions,
    vocabulary,
    apiUsage,
    hallucinationTerms,
    schemaVersions,
  ];
}

typedef $$TranscriptionsTableCreateCompanionBuilder =
    TranscriptionsCompanion Function({
      required String id,
      required int timestamp,
      required String rawText,
      Value<String?> processedText,
      required int recordingDurationMs,
      required int transcriptionDurationMs,
      Value<int?> enhancementDurationMs,
      required int charCount,
      required String triggerMode,
      Value<bool> wasEnhanced,
      Value<bool?> wasModified,
      Value<String?> modelId,
      Value<String?> language,
      Value<bool> hasRecording,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$TranscriptionsTableUpdateCompanionBuilder =
    TranscriptionsCompanion Function({
      Value<String> id,
      Value<int> timestamp,
      Value<String> rawText,
      Value<String?> processedText,
      Value<int> recordingDurationMs,
      Value<int> transcriptionDurationMs,
      Value<int?> enhancementDurationMs,
      Value<int> charCount,
      Value<String> triggerMode,
      Value<bool> wasEnhanced,
      Value<bool?> wasModified,
      Value<String?> modelId,
      Value<String?> language,
      Value<bool> hasRecording,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$TranscriptionsTableReferences
    extends BaseReferences<_$AppDatabase, $TranscriptionsTable, Transcription> {
  $$TranscriptionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ApiUsageTable, List<ApiUsageData>>
  _apiUsageRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.apiUsage,
    aliasName: $_aliasNameGenerator(
      db.transcriptions.id,
      db.apiUsage.transcriptionId,
    ),
  );

  $$ApiUsageTableProcessedTableManager get apiUsageRefs {
    final manager = $$ApiUsageTableTableManager($_db, $_db.apiUsage).filter(
      (f) => f.transcriptionId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_apiUsageRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TranscriptionsTableFilterComposer
    extends Composer<_$AppDatabase, $TranscriptionsTable> {
  $$TranscriptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get processedText => $composableBuilder(
    column: $table.processedText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordingDurationMs => $composableBuilder(
    column: $table.recordingDurationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get transcriptionDurationMs => $composableBuilder(
    column: $table.transcriptionDurationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get enhancementDurationMs => $composableBuilder(
    column: $table.enhancementDurationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get charCount => $composableBuilder(
    column: $table.charCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triggerMode => $composableBuilder(
    column: $table.triggerMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get wasEnhanced => $composableBuilder(
    column: $table.wasEnhanced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get wasModified => $composableBuilder(
    column: $table.wasModified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasRecording => $composableBuilder(
    column: $table.hasRecording,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> apiUsageRefs(
    Expression<bool> Function($$ApiUsageTableFilterComposer f) f,
  ) {
    final $$ApiUsageTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.apiUsage,
      getReferencedColumn: (t) => t.transcriptionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApiUsageTableFilterComposer(
            $db: $db,
            $table: $db.apiUsage,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TranscriptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TranscriptionsTable> {
  $$TranscriptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get processedText => $composableBuilder(
    column: $table.processedText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordingDurationMs => $composableBuilder(
    column: $table.recordingDurationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get transcriptionDurationMs => $composableBuilder(
    column: $table.transcriptionDurationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enhancementDurationMs => $composableBuilder(
    column: $table.enhancementDurationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get charCount => $composableBuilder(
    column: $table.charCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triggerMode => $composableBuilder(
    column: $table.triggerMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get wasEnhanced => $composableBuilder(
    column: $table.wasEnhanced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get wasModified => $composableBuilder(
    column: $table.wasModified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasRecording => $composableBuilder(
    column: $table.hasRecording,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TranscriptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TranscriptionsTable> {
  $$TranscriptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get rawText =>
      $composableBuilder(column: $table.rawText, builder: (column) => column);

  GeneratedColumn<String> get processedText => $composableBuilder(
    column: $table.processedText,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recordingDurationMs => $composableBuilder(
    column: $table.recordingDurationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get transcriptionDurationMs => $composableBuilder(
    column: $table.transcriptionDurationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get enhancementDurationMs => $composableBuilder(
    column: $table.enhancementDurationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get charCount =>
      $composableBuilder(column: $table.charCount, builder: (column) => column);

  GeneratedColumn<String> get triggerMode => $composableBuilder(
    column: $table.triggerMode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get wasEnhanced => $composableBuilder(
    column: $table.wasEnhanced,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get wasModified => $composableBuilder(
    column: $table.wasModified,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelId =>
      $composableBuilder(column: $table.modelId, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<bool> get hasRecording => $composableBuilder(
    column: $table.hasRecording,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> apiUsageRefs<T extends Object>(
    Expression<T> Function($$ApiUsageTableAnnotationComposer a) f,
  ) {
    final $$ApiUsageTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.apiUsage,
      getReferencedColumn: (t) => t.transcriptionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApiUsageTableAnnotationComposer(
            $db: $db,
            $table: $db.apiUsage,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TranscriptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TranscriptionsTable,
          Transcription,
          $$TranscriptionsTableFilterComposer,
          $$TranscriptionsTableOrderingComposer,
          $$TranscriptionsTableAnnotationComposer,
          $$TranscriptionsTableCreateCompanionBuilder,
          $$TranscriptionsTableUpdateCompanionBuilder,
          (Transcription, $$TranscriptionsTableReferences),
          Transcription,
          PrefetchHooks Function({bool apiUsageRefs})
        > {
  $$TranscriptionsTableTableManager(
    _$AppDatabase db,
    $TranscriptionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TranscriptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TranscriptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TranscriptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> timestamp = const Value.absent(),
                Value<String> rawText = const Value.absent(),
                Value<String?> processedText = const Value.absent(),
                Value<int> recordingDurationMs = const Value.absent(),
                Value<int> transcriptionDurationMs = const Value.absent(),
                Value<int?> enhancementDurationMs = const Value.absent(),
                Value<int> charCount = const Value.absent(),
                Value<String> triggerMode = const Value.absent(),
                Value<bool> wasEnhanced = const Value.absent(),
                Value<bool?> wasModified = const Value.absent(),
                Value<String?> modelId = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<bool> hasRecording = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TranscriptionsCompanion(
                id: id,
                timestamp: timestamp,
                rawText: rawText,
                processedText: processedText,
                recordingDurationMs: recordingDurationMs,
                transcriptionDurationMs: transcriptionDurationMs,
                enhancementDurationMs: enhancementDurationMs,
                charCount: charCount,
                triggerMode: triggerMode,
                wasEnhanced: wasEnhanced,
                wasModified: wasModified,
                modelId: modelId,
                language: language,
                hasRecording: hasRecording,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int timestamp,
                required String rawText,
                Value<String?> processedText = const Value.absent(),
                required int recordingDurationMs,
                required int transcriptionDurationMs,
                Value<int?> enhancementDurationMs = const Value.absent(),
                required int charCount,
                required String triggerMode,
                Value<bool> wasEnhanced = const Value.absent(),
                Value<bool?> wasModified = const Value.absent(),
                Value<String?> modelId = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<bool> hasRecording = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TranscriptionsCompanion.insert(
                id: id,
                timestamp: timestamp,
                rawText: rawText,
                processedText: processedText,
                recordingDurationMs: recordingDurationMs,
                transcriptionDurationMs: transcriptionDurationMs,
                enhancementDurationMs: enhancementDurationMs,
                charCount: charCount,
                triggerMode: triggerMode,
                wasEnhanced: wasEnhanced,
                wasModified: wasModified,
                modelId: modelId,
                language: language,
                hasRecording: hasRecording,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TranscriptionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({apiUsageRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (apiUsageRefs) db.apiUsage],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (apiUsageRefs)
                    await $_getPrefetchedData<
                      Transcription,
                      $TranscriptionsTable,
                      ApiUsageData
                    >(
                      currentTable: table,
                      referencedTable: $$TranscriptionsTableReferences
                          ._apiUsageRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TranscriptionsTableReferences(
                            db,
                            table,
                            p0,
                          ).apiUsageRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.transcriptionId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TranscriptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TranscriptionsTable,
      Transcription,
      $$TranscriptionsTableFilterComposer,
      $$TranscriptionsTableOrderingComposer,
      $$TranscriptionsTableAnnotationComposer,
      $$TranscriptionsTableCreateCompanionBuilder,
      $$TranscriptionsTableUpdateCompanionBuilder,
      (Transcription, $$TranscriptionsTableReferences),
      Transcription,
      PrefetchHooks Function({bool apiUsageRefs})
    >;
typedef $$VocabularyTableCreateCompanionBuilder =
    VocabularyCompanion Function({
      required String id,
      required String term,
      Value<int> weight,
      Value<String> source,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$VocabularyTableUpdateCompanionBuilder =
    VocabularyCompanion Function({
      Value<String> id,
      Value<String> term,
      Value<int> weight,
      Value<String> source,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$VocabularyTableFilterComposer
    extends Composer<_$AppDatabase, $VocabularyTable> {
  $$VocabularyTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VocabularyTableOrderingComposer
    extends Composer<_$AppDatabase, $VocabularyTable> {
  $$VocabularyTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VocabularyTableAnnotationComposer
    extends Composer<_$AppDatabase, $VocabularyTable> {
  $$VocabularyTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get term =>
      $composableBuilder(column: $table.term, builder: (column) => column);

  GeneratedColumn<int> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$VocabularyTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VocabularyTable,
          VocabularyData,
          $$VocabularyTableFilterComposer,
          $$VocabularyTableOrderingComposer,
          $$VocabularyTableAnnotationComposer,
          $$VocabularyTableCreateCompanionBuilder,
          $$VocabularyTableUpdateCompanionBuilder,
          (
            VocabularyData,
            BaseReferences<_$AppDatabase, $VocabularyTable, VocabularyData>,
          ),
          VocabularyData,
          PrefetchHooks Function()
        > {
  $$VocabularyTableTableManager(_$AppDatabase db, $VocabularyTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VocabularyTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VocabularyTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VocabularyTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> term = const Value.absent(),
                Value<int> weight = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VocabularyCompanion(
                id: id,
                term: term,
                weight: weight,
                source: source,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String term,
                Value<int> weight = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VocabularyCompanion.insert(
                id: id,
                term: term,
                weight: weight,
                source: source,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VocabularyTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VocabularyTable,
      VocabularyData,
      $$VocabularyTableFilterComposer,
      $$VocabularyTableOrderingComposer,
      $$VocabularyTableAnnotationComposer,
      $$VocabularyTableCreateCompanionBuilder,
      $$VocabularyTableUpdateCompanionBuilder,
      (
        VocabularyData,
        BaseReferences<_$AppDatabase, $VocabularyTable, VocabularyData>,
      ),
      VocabularyData,
      PrefetchHooks Function()
    >;
typedef $$ApiUsageTableCreateCompanionBuilder =
    ApiUsageCompanion Function({
      required String id,
      required String transcriptionId,
      required String apiType,
      required String model,
      Value<int?> promptTokens,
      Value<int?> completionTokens,
      Value<int?> totalTokens,
      Value<double?> promptTimeMs,
      Value<double?> completionTimeMs,
      Value<double?> totalTimeMs,
      Value<int?> audioDurationMs,
      Value<double?> estimatedCostCeiling,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$ApiUsageTableUpdateCompanionBuilder =
    ApiUsageCompanion Function({
      Value<String> id,
      Value<String> transcriptionId,
      Value<String> apiType,
      Value<String> model,
      Value<int?> promptTokens,
      Value<int?> completionTokens,
      Value<int?> totalTokens,
      Value<double?> promptTimeMs,
      Value<double?> completionTimeMs,
      Value<double?> totalTimeMs,
      Value<int?> audioDurationMs,
      Value<double?> estimatedCostCeiling,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$ApiUsageTableReferences
    extends BaseReferences<_$AppDatabase, $ApiUsageTable, ApiUsageData> {
  $$ApiUsageTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TranscriptionsTable _transcriptionIdTable(_$AppDatabase db) =>
      db.transcriptions.createAlias(
        $_aliasNameGenerator(db.apiUsage.transcriptionId, db.transcriptions.id),
      );

  $$TranscriptionsTableProcessedTableManager get transcriptionId {
    final $_column = $_itemColumn<String>('transcription_id')!;

    final manager = $$TranscriptionsTableTableManager(
      $_db,
      $_db.transcriptions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transcriptionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ApiUsageTableFilterComposer
    extends Composer<_$AppDatabase, $ApiUsageTable> {
  $$ApiUsageTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apiType => $composableBuilder(
    column: $table.apiType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get promptTokens => $composableBuilder(
    column: $table.promptTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completionTokens => $composableBuilder(
    column: $table.completionTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalTokens => $composableBuilder(
    column: $table.totalTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get promptTimeMs => $composableBuilder(
    column: $table.promptTimeMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get completionTimeMs => $composableBuilder(
    column: $table.completionTimeMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalTimeMs => $composableBuilder(
    column: $table.totalTimeMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get audioDurationMs => $composableBuilder(
    column: $table.audioDurationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get estimatedCostCeiling => $composableBuilder(
    column: $table.estimatedCostCeiling,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TranscriptionsTableFilterComposer get transcriptionId {
    final $$TranscriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transcriptionId,
      referencedTable: $db.transcriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranscriptionsTableFilterComposer(
            $db: $db,
            $table: $db.transcriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ApiUsageTableOrderingComposer
    extends Composer<_$AppDatabase, $ApiUsageTable> {
  $$ApiUsageTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apiType => $composableBuilder(
    column: $table.apiType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get promptTokens => $composableBuilder(
    column: $table.promptTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completionTokens => $composableBuilder(
    column: $table.completionTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalTokens => $composableBuilder(
    column: $table.totalTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get promptTimeMs => $composableBuilder(
    column: $table.promptTimeMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get completionTimeMs => $composableBuilder(
    column: $table.completionTimeMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalTimeMs => $composableBuilder(
    column: $table.totalTimeMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get audioDurationMs => $composableBuilder(
    column: $table.audioDurationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get estimatedCostCeiling => $composableBuilder(
    column: $table.estimatedCostCeiling,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TranscriptionsTableOrderingComposer get transcriptionId {
    final $$TranscriptionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transcriptionId,
      referencedTable: $db.transcriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranscriptionsTableOrderingComposer(
            $db: $db,
            $table: $db.transcriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ApiUsageTableAnnotationComposer
    extends Composer<_$AppDatabase, $ApiUsageTable> {
  $$ApiUsageTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get apiType =>
      $composableBuilder(column: $table.apiType, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<int> get promptTokens => $composableBuilder(
    column: $table.promptTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completionTokens => $composableBuilder(
    column: $table.completionTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalTokens => $composableBuilder(
    column: $table.totalTokens,
    builder: (column) => column,
  );

  GeneratedColumn<double> get promptTimeMs => $composableBuilder(
    column: $table.promptTimeMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get completionTimeMs => $composableBuilder(
    column: $table.completionTimeMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalTimeMs => $composableBuilder(
    column: $table.totalTimeMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get audioDurationMs => $composableBuilder(
    column: $table.audioDurationMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get estimatedCostCeiling => $composableBuilder(
    column: $table.estimatedCostCeiling,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$TranscriptionsTableAnnotationComposer get transcriptionId {
    final $$TranscriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transcriptionId,
      referencedTable: $db.transcriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TranscriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transcriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ApiUsageTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ApiUsageTable,
          ApiUsageData,
          $$ApiUsageTableFilterComposer,
          $$ApiUsageTableOrderingComposer,
          $$ApiUsageTableAnnotationComposer,
          $$ApiUsageTableCreateCompanionBuilder,
          $$ApiUsageTableUpdateCompanionBuilder,
          (ApiUsageData, $$ApiUsageTableReferences),
          ApiUsageData,
          PrefetchHooks Function({bool transcriptionId})
        > {
  $$ApiUsageTableTableManager(_$AppDatabase db, $ApiUsageTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ApiUsageTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ApiUsageTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ApiUsageTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> transcriptionId = const Value.absent(),
                Value<String> apiType = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<int?> promptTokens = const Value.absent(),
                Value<int?> completionTokens = const Value.absent(),
                Value<int?> totalTokens = const Value.absent(),
                Value<double?> promptTimeMs = const Value.absent(),
                Value<double?> completionTimeMs = const Value.absent(),
                Value<double?> totalTimeMs = const Value.absent(),
                Value<int?> audioDurationMs = const Value.absent(),
                Value<double?> estimatedCostCeiling = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ApiUsageCompanion(
                id: id,
                transcriptionId: transcriptionId,
                apiType: apiType,
                model: model,
                promptTokens: promptTokens,
                completionTokens: completionTokens,
                totalTokens: totalTokens,
                promptTimeMs: promptTimeMs,
                completionTimeMs: completionTimeMs,
                totalTimeMs: totalTimeMs,
                audioDurationMs: audioDurationMs,
                estimatedCostCeiling: estimatedCostCeiling,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String transcriptionId,
                required String apiType,
                required String model,
                Value<int?> promptTokens = const Value.absent(),
                Value<int?> completionTokens = const Value.absent(),
                Value<int?> totalTokens = const Value.absent(),
                Value<double?> promptTimeMs = const Value.absent(),
                Value<double?> completionTimeMs = const Value.absent(),
                Value<double?> totalTimeMs = const Value.absent(),
                Value<int?> audioDurationMs = const Value.absent(),
                Value<double?> estimatedCostCeiling = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ApiUsageCompanion.insert(
                id: id,
                transcriptionId: transcriptionId,
                apiType: apiType,
                model: model,
                promptTokens: promptTokens,
                completionTokens: completionTokens,
                totalTokens: totalTokens,
                promptTimeMs: promptTimeMs,
                completionTimeMs: completionTimeMs,
                totalTimeMs: totalTimeMs,
                audioDurationMs: audioDurationMs,
                estimatedCostCeiling: estimatedCostCeiling,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ApiUsageTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transcriptionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (transcriptionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.transcriptionId,
                                referencedTable: $$ApiUsageTableReferences
                                    ._transcriptionIdTable(db),
                                referencedColumn: $$ApiUsageTableReferences
                                    ._transcriptionIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ApiUsageTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ApiUsageTable,
      ApiUsageData,
      $$ApiUsageTableFilterComposer,
      $$ApiUsageTableOrderingComposer,
      $$ApiUsageTableAnnotationComposer,
      $$ApiUsageTableCreateCompanionBuilder,
      $$ApiUsageTableUpdateCompanionBuilder,
      (ApiUsageData, $$ApiUsageTableReferences),
      ApiUsageData,
      PrefetchHooks Function({bool transcriptionId})
    >;
typedef $$HallucinationTermsTableCreateCompanionBuilder =
    HallucinationTermsCompanion Function({
      Value<int> id,
      required String term,
      Value<String> language,
      Value<String> source,
      Value<DateTime> createdAt,
    });
typedef $$HallucinationTermsTableUpdateCompanionBuilder =
    HallucinationTermsCompanion Function({
      Value<int> id,
      Value<String> term,
      Value<String> language,
      Value<String> source,
      Value<DateTime> createdAt,
    });

class $$HallucinationTermsTableFilterComposer
    extends Composer<_$AppDatabase, $HallucinationTermsTable> {
  $$HallucinationTermsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HallucinationTermsTableOrderingComposer
    extends Composer<_$AppDatabase, $HallucinationTermsTable> {
  $$HallucinationTermsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HallucinationTermsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HallucinationTermsTable> {
  $$HallucinationTermsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get term =>
      $composableBuilder(column: $table.term, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$HallucinationTermsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HallucinationTermsTable,
          HallucinationTerm,
          $$HallucinationTermsTableFilterComposer,
          $$HallucinationTermsTableOrderingComposer,
          $$HallucinationTermsTableAnnotationComposer,
          $$HallucinationTermsTableCreateCompanionBuilder,
          $$HallucinationTermsTableUpdateCompanionBuilder,
          (
            HallucinationTerm,
            BaseReferences<
              _$AppDatabase,
              $HallucinationTermsTable,
              HallucinationTerm
            >,
          ),
          HallucinationTerm,
          PrefetchHooks Function()
        > {
  $$HallucinationTermsTableTableManager(
    _$AppDatabase db,
    $HallucinationTermsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HallucinationTermsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HallucinationTermsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HallucinationTermsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> term = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => HallucinationTermsCompanion(
                id: id,
                term: term,
                language: language,
                source: source,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String term,
                Value<String> language = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => HallucinationTermsCompanion.insert(
                id: id,
                term: term,
                language: language,
                source: source,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HallucinationTermsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HallucinationTermsTable,
      HallucinationTerm,
      $$HallucinationTermsTableFilterComposer,
      $$HallucinationTermsTableOrderingComposer,
      $$HallucinationTermsTableAnnotationComposer,
      $$HallucinationTermsTableCreateCompanionBuilder,
      $$HallucinationTermsTableUpdateCompanionBuilder,
      (
        HallucinationTerm,
        BaseReferences<
          _$AppDatabase,
          $HallucinationTermsTable,
          HallucinationTerm
        >,
      ),
      HallucinationTerm,
      PrefetchHooks Function()
    >;
typedef $$SchemaVersionsTableCreateCompanionBuilder =
    SchemaVersionsCompanion Function({Value<int> version});
typedef $$SchemaVersionsTableUpdateCompanionBuilder =
    SchemaVersionsCompanion Function({Value<int> version});

class $$SchemaVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $SchemaVersionsTable> {
  $$SchemaVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SchemaVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SchemaVersionsTable> {
  $$SchemaVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SchemaVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SchemaVersionsTable> {
  $$SchemaVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);
}

class $$SchemaVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SchemaVersionsTable,
          SchemaVersionEntry,
          $$SchemaVersionsTableFilterComposer,
          $$SchemaVersionsTableOrderingComposer,
          $$SchemaVersionsTableAnnotationComposer,
          $$SchemaVersionsTableCreateCompanionBuilder,
          $$SchemaVersionsTableUpdateCompanionBuilder,
          (
            SchemaVersionEntry,
            BaseReferences<
              _$AppDatabase,
              $SchemaVersionsTable,
              SchemaVersionEntry
            >,
          ),
          SchemaVersionEntry,
          PrefetchHooks Function()
        > {
  $$SchemaVersionsTableTableManager(
    _$AppDatabase db,
    $SchemaVersionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SchemaVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SchemaVersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SchemaVersionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({Value<int> version = const Value.absent()}) =>
                  SchemaVersionsCompanion(version: version),
          createCompanionCallback:
              ({Value<int> version = const Value.absent()}) =>
                  SchemaVersionsCompanion.insert(version: version),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SchemaVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SchemaVersionsTable,
      SchemaVersionEntry,
      $$SchemaVersionsTableFilterComposer,
      $$SchemaVersionsTableOrderingComposer,
      $$SchemaVersionsTableAnnotationComposer,
      $$SchemaVersionsTableCreateCompanionBuilder,
      $$SchemaVersionsTableUpdateCompanionBuilder,
      (
        SchemaVersionEntry,
        BaseReferences<_$AppDatabase, $SchemaVersionsTable, SchemaVersionEntry>,
      ),
      SchemaVersionEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TranscriptionsTableTableManager get transcriptions =>
      $$TranscriptionsTableTableManager(_db, _db.transcriptions);
  $$VocabularyTableTableManager get vocabulary =>
      $$VocabularyTableTableManager(_db, _db.vocabulary);
  $$ApiUsageTableTableManager get apiUsage =>
      $$ApiUsageTableTableManager(_db, _db.apiUsage);
  $$HallucinationTermsTableTableManager get hallucinationTerms =>
      $$HallucinationTermsTableTableManager(_db, _db.hallucinationTerms);
  $$SchemaVersionsTableTableManager get schemaVersions =>
      $$SchemaVersionsTableTableManager(_db, _db.schemaVersions);
}
