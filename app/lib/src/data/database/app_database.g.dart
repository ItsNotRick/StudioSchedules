// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedFeedsTable extends CachedFeeds
    with TableInfo<$CachedFeedsTable, CachedFeed> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedFeedsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonPayloadMeta = const VerificationMeta(
    'jsonPayload',
  );
  @override
  late final GeneratedColumn<String> jsonPayload = GeneratedColumn<String>(
    'json_payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, jsonPayload, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_feeds';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedFeed> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('json_payload')) {
      context.handle(
        _jsonPayloadMeta,
        jsonPayload.isAcceptableOrUnknown(
          data['json_payload']!,
          _jsonPayloadMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_jsonPayloadMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  CachedFeed map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedFeed(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      jsonPayload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json_payload'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CachedFeedsTable createAlias(String alias) {
    return $CachedFeedsTable(attachedDatabase, alias);
  }
}

class CachedFeed extends DataClass implements Insertable<CachedFeed> {
  final String key;
  final String jsonPayload;
  final DateTime updatedAt;
  const CachedFeed({
    required this.key,
    required this.jsonPayload,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['json_payload'] = Variable<String>(jsonPayload);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CachedFeedsCompanion toCompanion(bool nullToAbsent) {
    return CachedFeedsCompanion(
      key: Value(key),
      jsonPayload: Value(jsonPayload),
      updatedAt: Value(updatedAt),
    );
  }

  factory CachedFeed.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedFeed(
      key: serializer.fromJson<String>(json['key']),
      jsonPayload: serializer.fromJson<String>(json['jsonPayload']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'jsonPayload': serializer.toJson<String>(jsonPayload),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CachedFeed copyWith({
    String? key,
    String? jsonPayload,
    DateTime? updatedAt,
  }) => CachedFeed(
    key: key ?? this.key,
    jsonPayload: jsonPayload ?? this.jsonPayload,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CachedFeed copyWithCompanion(CachedFeedsCompanion data) {
    return CachedFeed(
      key: data.key.present ? data.key.value : this.key,
      jsonPayload: data.jsonPayload.present
          ? data.jsonPayload.value
          : this.jsonPayload,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedFeed(')
          ..write('key: $key, ')
          ..write('jsonPayload: $jsonPayload, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, jsonPayload, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedFeed &&
          other.key == this.key &&
          other.jsonPayload == this.jsonPayload &&
          other.updatedAt == this.updatedAt);
}

class CachedFeedsCompanion extends UpdateCompanion<CachedFeed> {
  final Value<String> key;
  final Value<String> jsonPayload;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CachedFeedsCompanion({
    this.key = const Value.absent(),
    this.jsonPayload = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedFeedsCompanion.insert({
    required String key,
    required String jsonPayload,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       jsonPayload = Value(jsonPayload),
       updatedAt = Value(updatedAt);
  static Insertable<CachedFeed> custom({
    Expression<String>? key,
    Expression<String>? jsonPayload,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (jsonPayload != null) 'json_payload': jsonPayload,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedFeedsCompanion copyWith({
    Value<String>? key,
    Value<String>? jsonPayload,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CachedFeedsCompanion(
      key: key ?? this.key,
      jsonPayload: jsonPayload ?? this.jsonPayload,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (jsonPayload.present) {
      map['json_payload'] = Variable<String>(jsonPayload.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedFeedsCompanion(')
          ..write('key: $key, ')
          ..write('jsonPayload: $jsonPayload, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedRegimenSlotsTable extends SavedRegimenSlots
    with TableInfo<$SavedRegimenSlotsTable, SavedRegimenSlot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedRegimenSlotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetWeekdayMeta = const VerificationMeta(
    'targetWeekday',
  );
  @override
  late final GeneratedColumn<int> targetWeekday = GeneratedColumn<int>(
    'target_weekday',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetStartMinMeta = const VerificationMeta(
    'targetStartMin',
  );
  @override
  late final GeneratedColumn<int> targetStartMin = GeneratedColumn<int>(
    'target_start_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _instructorKeyMeta = const VerificationMeta(
    'instructorKey',
  );
  @override
  late final GeneratedColumn<String> instructorKey = GeneratedColumn<String>(
    'instructor_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    templateId,
    targetWeekday,
    targetStartMin,
    label,
    instructorKey,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_regimen_slots';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedRegimenSlot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('target_weekday')) {
      context.handle(
        _targetWeekdayMeta,
        targetWeekday.isAcceptableOrUnknown(
          data['target_weekday']!,
          _targetWeekdayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetWeekdayMeta);
    }
    if (data.containsKey('target_start_min')) {
      context.handle(
        _targetStartMinMeta,
        targetStartMin.isAcceptableOrUnknown(
          data['target_start_min']!,
          _targetStartMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetStartMinMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('instructor_key')) {
      context.handle(
        _instructorKeyMeta,
        instructorKey.isAcceptableOrUnknown(
          data['instructor_key']!,
          _instructorKeyMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedRegimenSlot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedRegimenSlot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      targetWeekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_weekday'],
      )!,
      targetStartMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_start_min'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      instructorKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructor_key'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SavedRegimenSlotsTable createAlias(String alias) {
    return $SavedRegimenSlotsTable(attachedDatabase, alias);
  }
}

class SavedRegimenSlot extends DataClass
    implements Insertable<SavedRegimenSlot> {
  final String id;
  final String templateId;
  final int targetWeekday;
  final int targetStartMin;
  final String label;
  final String? instructorKey;
  final DateTime createdAt;
  const SavedRegimenSlot({
    required this.id,
    required this.templateId,
    required this.targetWeekday,
    required this.targetStartMin,
    required this.label,
    this.instructorKey,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['template_id'] = Variable<String>(templateId);
    map['target_weekday'] = Variable<int>(targetWeekday);
    map['target_start_min'] = Variable<int>(targetStartMin);
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || instructorKey != null) {
      map['instructor_key'] = Variable<String>(instructorKey);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SavedRegimenSlotsCompanion toCompanion(bool nullToAbsent) {
    return SavedRegimenSlotsCompanion(
      id: Value(id),
      templateId: Value(templateId),
      targetWeekday: Value(targetWeekday),
      targetStartMin: Value(targetStartMin),
      label: Value(label),
      instructorKey: instructorKey == null && nullToAbsent
          ? const Value.absent()
          : Value(instructorKey),
      createdAt: Value(createdAt),
    );
  }

  factory SavedRegimenSlot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedRegimenSlot(
      id: serializer.fromJson<String>(json['id']),
      templateId: serializer.fromJson<String>(json['templateId']),
      targetWeekday: serializer.fromJson<int>(json['targetWeekday']),
      targetStartMin: serializer.fromJson<int>(json['targetStartMin']),
      label: serializer.fromJson<String>(json['label']),
      instructorKey: serializer.fromJson<String?>(json['instructorKey']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'templateId': serializer.toJson<String>(templateId),
      'targetWeekday': serializer.toJson<int>(targetWeekday),
      'targetStartMin': serializer.toJson<int>(targetStartMin),
      'label': serializer.toJson<String>(label),
      'instructorKey': serializer.toJson<String?>(instructorKey),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SavedRegimenSlot copyWith({
    String? id,
    String? templateId,
    int? targetWeekday,
    int? targetStartMin,
    String? label,
    Value<String?> instructorKey = const Value.absent(),
    DateTime? createdAt,
  }) => SavedRegimenSlot(
    id: id ?? this.id,
    templateId: templateId ?? this.templateId,
    targetWeekday: targetWeekday ?? this.targetWeekday,
    targetStartMin: targetStartMin ?? this.targetStartMin,
    label: label ?? this.label,
    instructorKey: instructorKey.present
        ? instructorKey.value
        : this.instructorKey,
    createdAt: createdAt ?? this.createdAt,
  );
  SavedRegimenSlot copyWithCompanion(SavedRegimenSlotsCompanion data) {
    return SavedRegimenSlot(
      id: data.id.present ? data.id.value : this.id,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      targetWeekday: data.targetWeekday.present
          ? data.targetWeekday.value
          : this.targetWeekday,
      targetStartMin: data.targetStartMin.present
          ? data.targetStartMin.value
          : this.targetStartMin,
      label: data.label.present ? data.label.value : this.label,
      instructorKey: data.instructorKey.present
          ? data.instructorKey.value
          : this.instructorKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedRegimenSlot(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('targetWeekday: $targetWeekday, ')
          ..write('targetStartMin: $targetStartMin, ')
          ..write('label: $label, ')
          ..write('instructorKey: $instructorKey, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    templateId,
    targetWeekday,
    targetStartMin,
    label,
    instructorKey,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedRegimenSlot &&
          other.id == this.id &&
          other.templateId == this.templateId &&
          other.targetWeekday == this.targetWeekday &&
          other.targetStartMin == this.targetStartMin &&
          other.label == this.label &&
          other.instructorKey == this.instructorKey &&
          other.createdAt == this.createdAt);
}

class SavedRegimenSlotsCompanion extends UpdateCompanion<SavedRegimenSlot> {
  final Value<String> id;
  final Value<String> templateId;
  final Value<int> targetWeekday;
  final Value<int> targetStartMin;
  final Value<String> label;
  final Value<String?> instructorKey;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SavedRegimenSlotsCompanion({
    this.id = const Value.absent(),
    this.templateId = const Value.absent(),
    this.targetWeekday = const Value.absent(),
    this.targetStartMin = const Value.absent(),
    this.label = const Value.absent(),
    this.instructorKey = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedRegimenSlotsCompanion.insert({
    required String id,
    required String templateId,
    required int targetWeekday,
    required int targetStartMin,
    required String label,
    this.instructorKey = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       templateId = Value(templateId),
       targetWeekday = Value(targetWeekday),
       targetStartMin = Value(targetStartMin),
       label = Value(label),
       createdAt = Value(createdAt);
  static Insertable<SavedRegimenSlot> custom({
    Expression<String>? id,
    Expression<String>? templateId,
    Expression<int>? targetWeekday,
    Expression<int>? targetStartMin,
    Expression<String>? label,
    Expression<String>? instructorKey,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (templateId != null) 'template_id': templateId,
      if (targetWeekday != null) 'target_weekday': targetWeekday,
      if (targetStartMin != null) 'target_start_min': targetStartMin,
      if (label != null) 'label': label,
      if (instructorKey != null) 'instructor_key': instructorKey,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedRegimenSlotsCompanion copyWith({
    Value<String>? id,
    Value<String>? templateId,
    Value<int>? targetWeekday,
    Value<int>? targetStartMin,
    Value<String>? label,
    Value<String?>? instructorKey,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SavedRegimenSlotsCompanion(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      targetWeekday: targetWeekday ?? this.targetWeekday,
      targetStartMin: targetStartMin ?? this.targetStartMin,
      label: label ?? this.label,
      instructorKey: instructorKey ?? this.instructorKey,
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
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (targetWeekday.present) {
      map['target_weekday'] = Variable<int>(targetWeekday.value);
    }
    if (targetStartMin.present) {
      map['target_start_min'] = Variable<int>(targetStartMin.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (instructorKey.present) {
      map['instructor_key'] = Variable<String>(instructorKey.value);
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
    return (StringBuffer('SavedRegimenSlotsCompanion(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('targetWeekday: $targetWeekday, ')
          ..write('targetStartMin: $targetStartMin, ')
          ..write('label: $label, ')
          ..write('instructorKey: $instructorKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserSettingsTable extends UserSettings
    with TableInfo<$UserSettingsTable, UserSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  UserSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $UserSettingsTable createAlias(String alias) {
    return $UserSettingsTable(attachedDatabase, alias);
  }
}

class UserSetting extends DataClass implements Insertable<UserSetting> {
  final String key;
  final String value;
  const UserSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  UserSettingsCompanion toCompanion(bool nullToAbsent) {
    return UserSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory UserSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  UserSetting copyWith({String? key, String? value}) =>
      UserSetting(key: key ?? this.key, value: value ?? this.value);
  UserSetting copyWithCompanion(UserSettingsCompanion data) {
    return UserSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSetting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class UserSettingsCompanion extends UpdateCompanion<UserSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const UserSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<UserSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return UserSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TeacherNotesTable extends TeacherNotes
    with TableInfo<$TeacherNotesTable, TeacherNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TeacherNotesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namesJsonMeta = const VerificationMeta(
    'namesJson',
  );
  @override
  late final GeneratedColumn<String> namesJson = GeneratedColumn<String>(
    'names_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    body,
    namesJson,
    revision,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'teacher_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<TeacherNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('names_json')) {
      context.handle(
        _namesJsonMeta,
        namesJson.isAcceptableOrUnknown(data['names_json']!, _namesJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_namesJsonMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TeacherNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TeacherNoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      namesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}names_json'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TeacherNotesTable createAlias(String alias) {
    return $TeacherNotesTable(attachedDatabase, alias);
  }
}

class TeacherNoteRow extends DataClass implements Insertable<TeacherNoteRow> {
  final int id;
  final String body;
  final String namesJson;
  final int revision;
  final DateTime createdAt;
  final DateTime updatedAt;
  const TeacherNoteRow({
    required this.id,
    required this.body,
    required this.namesJson,
    required this.revision,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['body'] = Variable<String>(body);
    map['names_json'] = Variable<String>(namesJson);
    map['revision'] = Variable<int>(revision);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TeacherNotesCompanion toCompanion(bool nullToAbsent) {
    return TeacherNotesCompanion(
      id: Value(id),
      body: Value(body),
      namesJson: Value(namesJson),
      revision: Value(revision),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TeacherNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TeacherNoteRow(
      id: serializer.fromJson<int>(json['id']),
      body: serializer.fromJson<String>(json['body']),
      namesJson: serializer.fromJson<String>(json['namesJson']),
      revision: serializer.fromJson<int>(json['revision']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'body': serializer.toJson<String>(body),
      'namesJson': serializer.toJson<String>(namesJson),
      'revision': serializer.toJson<int>(revision),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TeacherNoteRow copyWith({
    int? id,
    String? body,
    String? namesJson,
    int? revision,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => TeacherNoteRow(
    id: id ?? this.id,
    body: body ?? this.body,
    namesJson: namesJson ?? this.namesJson,
    revision: revision ?? this.revision,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TeacherNoteRow copyWithCompanion(TeacherNotesCompanion data) {
    return TeacherNoteRow(
      id: data.id.present ? data.id.value : this.id,
      body: data.body.present ? data.body.value : this.body,
      namesJson: data.namesJson.present ? data.namesJson.value : this.namesJson,
      revision: data.revision.present ? data.revision.value : this.revision,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TeacherNoteRow(')
          ..write('id: $id, ')
          ..write('body: $body, ')
          ..write('namesJson: $namesJson, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, body, namesJson, revision, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TeacherNoteRow &&
          other.id == this.id &&
          other.body == this.body &&
          other.namesJson == this.namesJson &&
          other.revision == this.revision &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TeacherNotesCompanion extends UpdateCompanion<TeacherNoteRow> {
  final Value<int> id;
  final Value<String> body;
  final Value<String> namesJson;
  final Value<int> revision;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const TeacherNotesCompanion({
    this.id = const Value.absent(),
    this.body = const Value.absent(),
    this.namesJson = const Value.absent(),
    this.revision = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  TeacherNotesCompanion.insert({
    this.id = const Value.absent(),
    required String body,
    required String namesJson,
    this.revision = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : body = Value(body),
       namesJson = Value(namesJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TeacherNoteRow> custom({
    Expression<int>? id,
    Expression<String>? body,
    Expression<String>? namesJson,
    Expression<int>? revision,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (body != null) 'body': body,
      if (namesJson != null) 'names_json': namesJson,
      if (revision != null) 'revision': revision,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  TeacherNotesCompanion copyWith({
    Value<int>? id,
    Value<String>? body,
    Value<String>? namesJson,
    Value<int>? revision,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return TeacherNotesCompanion(
      id: id ?? this.id,
      body: body ?? this.body,
      namesJson: namesJson ?? this.namesJson,
      revision: revision ?? this.revision,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (namesJson.present) {
      map['names_json'] = Variable<String>(namesJson.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TeacherNotesCompanion(')
          ..write('id: $id, ')
          ..write('body: $body, ')
          ..write('namesJson: $namesJson, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ClassVideosTable extends ClassVideos
    with TableInfo<$ClassVideosTable, ClassVideoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClassVideosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studioIdMeta = const VerificationMeta(
    'studioId',
  );
  @override
  late final GeneratedColumn<String> studioId = GeneratedColumn<String>(
    'studio_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMinMeta = const VerificationMeta(
    'startMin',
  );
  @override
  late final GeneratedColumn<int> startMin = GeneratedColumn<int>(
    'start_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serviceDateMeta = const VerificationMeta(
    'serviceDate',
  );
  @override
  late final GeneratedColumn<String> serviceDate = GeneratedColumn<String>(
    'service_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _classTitleMeta = const VerificationMeta(
    'classTitle',
  );
  @override
  late final GeneratedColumn<String> classTitle = GeneratedColumn<String>(
    'class_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _instructorMeta = const VerificationMeta(
    'instructor',
  );
  @override
  late final GeneratedColumn<String> instructor = GeneratedColumn<String>(
    'instructor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _instructorKeyMeta = const VerificationMeta(
    'instructorKey',
  );
  @override
  late final GeneratedColumn<String> instructorKey = GeneratedColumn<String>(
    'instructor_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _videoFileNameMeta = const VerificationMeta(
    'videoFileName',
  );
  @override
  late final GeneratedColumn<String> videoFileName = GeneratedColumn<String>(
    'video_file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thumbnailFileNameMeta = const VerificationMeta(
    'thumbnailFileName',
  );
  @override
  late final GeneratedColumn<String> thumbnailFileName =
      GeneratedColumn<String>(
        'thumbnail_file_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> fileSizeBytes = GeneratedColumn<int>(
    'file_size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    templateId,
    studioId,
    weekday,
    startMin,
    serviceDate,
    classTitle,
    instructor,
    instructorKey,
    label,
    videoFileName,
    thumbnailFileName,
    durationMs,
    fileSizeBytes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'class_videos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClassVideoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('studio_id')) {
      context.handle(
        _studioIdMeta,
        studioId.isAcceptableOrUnknown(data['studio_id']!, _studioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studioIdMeta);
    }
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdayMeta);
    }
    if (data.containsKey('start_min')) {
      context.handle(
        _startMinMeta,
        startMin.isAcceptableOrUnknown(data['start_min']!, _startMinMeta),
      );
    } else if (isInserting) {
      context.missing(_startMinMeta);
    }
    if (data.containsKey('service_date')) {
      context.handle(
        _serviceDateMeta,
        serviceDate.isAcceptableOrUnknown(
          data['service_date']!,
          _serviceDateMeta,
        ),
      );
    }
    if (data.containsKey('class_title')) {
      context.handle(
        _classTitleMeta,
        classTitle.isAcceptableOrUnknown(data['class_title']!, _classTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_classTitleMeta);
    }
    if (data.containsKey('instructor')) {
      context.handle(
        _instructorMeta,
        instructor.isAcceptableOrUnknown(data['instructor']!, _instructorMeta),
      );
    } else if (isInserting) {
      context.missing(_instructorMeta);
    }
    if (data.containsKey('instructor_key')) {
      context.handle(
        _instructorKeyMeta,
        instructorKey.isAcceptableOrUnknown(
          data['instructor_key']!,
          _instructorKeyMeta,
        ),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('video_file_name')) {
      context.handle(
        _videoFileNameMeta,
        videoFileName.isAcceptableOrUnknown(
          data['video_file_name']!,
          _videoFileNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_videoFileNameMeta);
    }
    if (data.containsKey('thumbnail_file_name')) {
      context.handle(
        _thumbnailFileNameMeta,
        thumbnailFileName.isAcceptableOrUnknown(
          data['thumbnail_file_name']!,
          _thumbnailFileNameMeta,
        ),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fileSizeBytesMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClassVideoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClassVideoRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      studioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}studio_id'],
      )!,
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      )!,
      startMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_min'],
      )!,
      serviceDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_date'],
      ),
      classTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_title'],
      )!,
      instructor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructor'],
      )!,
      instructorKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructor_key'],
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      videoFileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_file_name'],
      )!,
      thumbnailFileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_file_name'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size_bytes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ClassVideosTable createAlias(String alias) {
    return $ClassVideosTable(attachedDatabase, alias);
  }
}

class ClassVideoRow extends DataClass implements Insertable<ClassVideoRow> {
  final int id;
  final String templateId;
  final String studioId;
  final int weekday;
  final int startMin;
  final String? serviceDate;
  final String classTitle;
  final String instructor;
  final String? instructorKey;
  final String? label;
  final String videoFileName;
  final String? thumbnailFileName;
  final int durationMs;
  final int fileSizeBytes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ClassVideoRow({
    required this.id,
    required this.templateId,
    required this.studioId,
    required this.weekday,
    required this.startMin,
    this.serviceDate,
    required this.classTitle,
    required this.instructor,
    this.instructorKey,
    this.label,
    required this.videoFileName,
    this.thumbnailFileName,
    required this.durationMs,
    required this.fileSizeBytes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['template_id'] = Variable<String>(templateId);
    map['studio_id'] = Variable<String>(studioId);
    map['weekday'] = Variable<int>(weekday);
    map['start_min'] = Variable<int>(startMin);
    if (!nullToAbsent || serviceDate != null) {
      map['service_date'] = Variable<String>(serviceDate);
    }
    map['class_title'] = Variable<String>(classTitle);
    map['instructor'] = Variable<String>(instructor);
    if (!nullToAbsent || instructorKey != null) {
      map['instructor_key'] = Variable<String>(instructorKey);
    }
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    map['video_file_name'] = Variable<String>(videoFileName);
    if (!nullToAbsent || thumbnailFileName != null) {
      map['thumbnail_file_name'] = Variable<String>(thumbnailFileName);
    }
    map['duration_ms'] = Variable<int>(durationMs);
    map['file_size_bytes'] = Variable<int>(fileSizeBytes);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ClassVideosCompanion toCompanion(bool nullToAbsent) {
    return ClassVideosCompanion(
      id: Value(id),
      templateId: Value(templateId),
      studioId: Value(studioId),
      weekday: Value(weekday),
      startMin: Value(startMin),
      serviceDate: serviceDate == null && nullToAbsent
          ? const Value.absent()
          : Value(serviceDate),
      classTitle: Value(classTitle),
      instructor: Value(instructor),
      instructorKey: instructorKey == null && nullToAbsent
          ? const Value.absent()
          : Value(instructorKey),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      videoFileName: Value(videoFileName),
      thumbnailFileName: thumbnailFileName == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailFileName),
      durationMs: Value(durationMs),
      fileSizeBytes: Value(fileSizeBytes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ClassVideoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClassVideoRow(
      id: serializer.fromJson<int>(json['id']),
      templateId: serializer.fromJson<String>(json['templateId']),
      studioId: serializer.fromJson<String>(json['studioId']),
      weekday: serializer.fromJson<int>(json['weekday']),
      startMin: serializer.fromJson<int>(json['startMin']),
      serviceDate: serializer.fromJson<String?>(json['serviceDate']),
      classTitle: serializer.fromJson<String>(json['classTitle']),
      instructor: serializer.fromJson<String>(json['instructor']),
      instructorKey: serializer.fromJson<String?>(json['instructorKey']),
      label: serializer.fromJson<String?>(json['label']),
      videoFileName: serializer.fromJson<String>(json['videoFileName']),
      thumbnailFileName: serializer.fromJson<String?>(
        json['thumbnailFileName'],
      ),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      fileSizeBytes: serializer.fromJson<int>(json['fileSizeBytes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'templateId': serializer.toJson<String>(templateId),
      'studioId': serializer.toJson<String>(studioId),
      'weekday': serializer.toJson<int>(weekday),
      'startMin': serializer.toJson<int>(startMin),
      'serviceDate': serializer.toJson<String?>(serviceDate),
      'classTitle': serializer.toJson<String>(classTitle),
      'instructor': serializer.toJson<String>(instructor),
      'instructorKey': serializer.toJson<String?>(instructorKey),
      'label': serializer.toJson<String?>(label),
      'videoFileName': serializer.toJson<String>(videoFileName),
      'thumbnailFileName': serializer.toJson<String?>(thumbnailFileName),
      'durationMs': serializer.toJson<int>(durationMs),
      'fileSizeBytes': serializer.toJson<int>(fileSizeBytes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ClassVideoRow copyWith({
    int? id,
    String? templateId,
    String? studioId,
    int? weekday,
    int? startMin,
    Value<String?> serviceDate = const Value.absent(),
    String? classTitle,
    String? instructor,
    Value<String?> instructorKey = const Value.absent(),
    Value<String?> label = const Value.absent(),
    String? videoFileName,
    Value<String?> thumbnailFileName = const Value.absent(),
    int? durationMs,
    int? fileSizeBytes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ClassVideoRow(
    id: id ?? this.id,
    templateId: templateId ?? this.templateId,
    studioId: studioId ?? this.studioId,
    weekday: weekday ?? this.weekday,
    startMin: startMin ?? this.startMin,
    serviceDate: serviceDate.present ? serviceDate.value : this.serviceDate,
    classTitle: classTitle ?? this.classTitle,
    instructor: instructor ?? this.instructor,
    instructorKey: instructorKey.present
        ? instructorKey.value
        : this.instructorKey,
    label: label.present ? label.value : this.label,
    videoFileName: videoFileName ?? this.videoFileName,
    thumbnailFileName: thumbnailFileName.present
        ? thumbnailFileName.value
        : this.thumbnailFileName,
    durationMs: durationMs ?? this.durationMs,
    fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ClassVideoRow copyWithCompanion(ClassVideosCompanion data) {
    return ClassVideoRow(
      id: data.id.present ? data.id.value : this.id,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      studioId: data.studioId.present ? data.studioId.value : this.studioId,
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
      startMin: data.startMin.present ? data.startMin.value : this.startMin,
      serviceDate: data.serviceDate.present
          ? data.serviceDate.value
          : this.serviceDate,
      classTitle: data.classTitle.present
          ? data.classTitle.value
          : this.classTitle,
      instructor: data.instructor.present
          ? data.instructor.value
          : this.instructor,
      instructorKey: data.instructorKey.present
          ? data.instructorKey.value
          : this.instructorKey,
      label: data.label.present ? data.label.value : this.label,
      videoFileName: data.videoFileName.present
          ? data.videoFileName.value
          : this.videoFileName,
      thumbnailFileName: data.thumbnailFileName.present
          ? data.thumbnailFileName.value
          : this.thumbnailFileName,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClassVideoRow(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('studioId: $studioId, ')
          ..write('weekday: $weekday, ')
          ..write('startMin: $startMin, ')
          ..write('serviceDate: $serviceDate, ')
          ..write('classTitle: $classTitle, ')
          ..write('instructor: $instructor, ')
          ..write('instructorKey: $instructorKey, ')
          ..write('label: $label, ')
          ..write('videoFileName: $videoFileName, ')
          ..write('thumbnailFileName: $thumbnailFileName, ')
          ..write('durationMs: $durationMs, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    templateId,
    studioId,
    weekday,
    startMin,
    serviceDate,
    classTitle,
    instructor,
    instructorKey,
    label,
    videoFileName,
    thumbnailFileName,
    durationMs,
    fileSizeBytes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClassVideoRow &&
          other.id == this.id &&
          other.templateId == this.templateId &&
          other.studioId == this.studioId &&
          other.weekday == this.weekday &&
          other.startMin == this.startMin &&
          other.serviceDate == this.serviceDate &&
          other.classTitle == this.classTitle &&
          other.instructor == this.instructor &&
          other.instructorKey == this.instructorKey &&
          other.label == this.label &&
          other.videoFileName == this.videoFileName &&
          other.thumbnailFileName == this.thumbnailFileName &&
          other.durationMs == this.durationMs &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ClassVideosCompanion extends UpdateCompanion<ClassVideoRow> {
  final Value<int> id;
  final Value<String> templateId;
  final Value<String> studioId;
  final Value<int> weekday;
  final Value<int> startMin;
  final Value<String?> serviceDate;
  final Value<String> classTitle;
  final Value<String> instructor;
  final Value<String?> instructorKey;
  final Value<String?> label;
  final Value<String> videoFileName;
  final Value<String?> thumbnailFileName;
  final Value<int> durationMs;
  final Value<int> fileSizeBytes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ClassVideosCompanion({
    this.id = const Value.absent(),
    this.templateId = const Value.absent(),
    this.studioId = const Value.absent(),
    this.weekday = const Value.absent(),
    this.startMin = const Value.absent(),
    this.serviceDate = const Value.absent(),
    this.classTitle = const Value.absent(),
    this.instructor = const Value.absent(),
    this.instructorKey = const Value.absent(),
    this.label = const Value.absent(),
    this.videoFileName = const Value.absent(),
    this.thumbnailFileName = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ClassVideosCompanion.insert({
    this.id = const Value.absent(),
    required String templateId,
    required String studioId,
    required int weekday,
    required int startMin,
    this.serviceDate = const Value.absent(),
    required String classTitle,
    required String instructor,
    this.instructorKey = const Value.absent(),
    this.label = const Value.absent(),
    required String videoFileName,
    this.thumbnailFileName = const Value.absent(),
    required int durationMs,
    required int fileSizeBytes,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : templateId = Value(templateId),
       studioId = Value(studioId),
       weekday = Value(weekday),
       startMin = Value(startMin),
       classTitle = Value(classTitle),
       instructor = Value(instructor),
       videoFileName = Value(videoFileName),
       durationMs = Value(durationMs),
       fileSizeBytes = Value(fileSizeBytes),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ClassVideoRow> custom({
    Expression<int>? id,
    Expression<String>? templateId,
    Expression<String>? studioId,
    Expression<int>? weekday,
    Expression<int>? startMin,
    Expression<String>? serviceDate,
    Expression<String>? classTitle,
    Expression<String>? instructor,
    Expression<String>? instructorKey,
    Expression<String>? label,
    Expression<String>? videoFileName,
    Expression<String>? thumbnailFileName,
    Expression<int>? durationMs,
    Expression<int>? fileSizeBytes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (templateId != null) 'template_id': templateId,
      if (studioId != null) 'studio_id': studioId,
      if (weekday != null) 'weekday': weekday,
      if (startMin != null) 'start_min': startMin,
      if (serviceDate != null) 'service_date': serviceDate,
      if (classTitle != null) 'class_title': classTitle,
      if (instructor != null) 'instructor': instructor,
      if (instructorKey != null) 'instructor_key': instructorKey,
      if (label != null) 'label': label,
      if (videoFileName != null) 'video_file_name': videoFileName,
      if (thumbnailFileName != null) 'thumbnail_file_name': thumbnailFileName,
      if (durationMs != null) 'duration_ms': durationMs,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ClassVideosCompanion copyWith({
    Value<int>? id,
    Value<String>? templateId,
    Value<String>? studioId,
    Value<int>? weekday,
    Value<int>? startMin,
    Value<String?>? serviceDate,
    Value<String>? classTitle,
    Value<String>? instructor,
    Value<String?>? instructorKey,
    Value<String?>? label,
    Value<String>? videoFileName,
    Value<String?>? thumbnailFileName,
    Value<int>? durationMs,
    Value<int>? fileSizeBytes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return ClassVideosCompanion(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      studioId: studioId ?? this.studioId,
      weekday: weekday ?? this.weekday,
      startMin: startMin ?? this.startMin,
      serviceDate: serviceDate ?? this.serviceDate,
      classTitle: classTitle ?? this.classTitle,
      instructor: instructor ?? this.instructor,
      instructorKey: instructorKey ?? this.instructorKey,
      label: label ?? this.label,
      videoFileName: videoFileName ?? this.videoFileName,
      thumbnailFileName: thumbnailFileName ?? this.thumbnailFileName,
      durationMs: durationMs ?? this.durationMs,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (studioId.present) {
      map['studio_id'] = Variable<String>(studioId.value);
    }
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (startMin.present) {
      map['start_min'] = Variable<int>(startMin.value);
    }
    if (serviceDate.present) {
      map['service_date'] = Variable<String>(serviceDate.value);
    }
    if (classTitle.present) {
      map['class_title'] = Variable<String>(classTitle.value);
    }
    if (instructor.present) {
      map['instructor'] = Variable<String>(instructor.value);
    }
    if (instructorKey.present) {
      map['instructor_key'] = Variable<String>(instructorKey.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (videoFileName.present) {
      map['video_file_name'] = Variable<String>(videoFileName.value);
    }
    if (thumbnailFileName.present) {
      map['thumbnail_file_name'] = Variable<String>(thumbnailFileName.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClassVideosCompanion(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('studioId: $studioId, ')
          ..write('weekday: $weekday, ')
          ..write('startMin: $startMin, ')
          ..write('serviceDate: $serviceDate, ')
          ..write('classTitle: $classTitle, ')
          ..write('instructor: $instructor, ')
          ..write('instructorKey: $instructorKey, ')
          ..write('label: $label, ')
          ..write('videoFileName: $videoFileName, ')
          ..write('thumbnailFileName: $thumbnailFileName, ')
          ..write('durationMs: $durationMs, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedFeedsTable cachedFeeds = $CachedFeedsTable(this);
  late final $SavedRegimenSlotsTable savedRegimenSlots =
      $SavedRegimenSlotsTable(this);
  late final $UserSettingsTable userSettings = $UserSettingsTable(this);
  late final $TeacherNotesTable teacherNotes = $TeacherNotesTable(this);
  late final $ClassVideosTable classVideos = $ClassVideosTable(this);
  late final TeacherNotesDao teacherNotesDao = TeacherNotesDao(
    this as AppDatabase,
  );
  late final ClassVideosDao classVideosDao = ClassVideosDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedFeeds,
    savedRegimenSlots,
    userSettings,
    teacherNotes,
    classVideos,
  ];
}

typedef $$CachedFeedsTableCreateCompanionBuilder =
    CachedFeedsCompanion Function({
      required String key,
      required String jsonPayload,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CachedFeedsTableUpdateCompanionBuilder =
    CachedFeedsCompanion Function({
      Value<String> key,
      Value<String> jsonPayload,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CachedFeedsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedFeedsTable> {
  $$CachedFeedsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jsonPayload => $composableBuilder(
    column: $table.jsonPayload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedFeedsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedFeedsTable> {
  $$CachedFeedsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jsonPayload => $composableBuilder(
    column: $table.jsonPayload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedFeedsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedFeedsTable> {
  $$CachedFeedsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get jsonPayload => $composableBuilder(
    column: $table.jsonPayload,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CachedFeedsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedFeedsTable,
          CachedFeed,
          $$CachedFeedsTableFilterComposer,
          $$CachedFeedsTableOrderingComposer,
          $$CachedFeedsTableAnnotationComposer,
          $$CachedFeedsTableCreateCompanionBuilder,
          $$CachedFeedsTableUpdateCompanionBuilder,
          (
            CachedFeed,
            BaseReferences<_$AppDatabase, $CachedFeedsTable, CachedFeed>,
          ),
          CachedFeed,
          PrefetchHooks Function()
        > {
  $$CachedFeedsTableTableManager(_$AppDatabase db, $CachedFeedsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedFeedsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedFeedsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedFeedsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> jsonPayload = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedFeedsCompanion(
                key: key,
                jsonPayload: jsonPayload,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String jsonPayload,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedFeedsCompanion.insert(
                key: key,
                jsonPayload: jsonPayload,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedFeedsTable, CachedFeed>(table),
                  BaseReferences<_$AppDatabase, $CachedFeedsTable, CachedFeed>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedFeedsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedFeedsTable,
      CachedFeed,
      $$CachedFeedsTableFilterComposer,
      $$CachedFeedsTableOrderingComposer,
      $$CachedFeedsTableAnnotationComposer,
      $$CachedFeedsTableCreateCompanionBuilder,
      $$CachedFeedsTableUpdateCompanionBuilder,
      (
        CachedFeed,
        BaseReferences<_$AppDatabase, $CachedFeedsTable, CachedFeed>,
      ),
      CachedFeed,
      PrefetchHooks Function()
    >;
typedef $$SavedRegimenSlotsTableCreateCompanionBuilder =
    SavedRegimenSlotsCompanion Function({
      required String id,
      required String templateId,
      required int targetWeekday,
      required int targetStartMin,
      required String label,
      Value<String?> instructorKey,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$SavedRegimenSlotsTableUpdateCompanionBuilder =
    SavedRegimenSlotsCompanion Function({
      Value<String> id,
      Value<String> templateId,
      Value<int> targetWeekday,
      Value<int> targetStartMin,
      Value<String> label,
      Value<String?> instructorKey,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$SavedRegimenSlotsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedRegimenSlotsTable> {
  $$SavedRegimenSlotsTableFilterComposer({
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

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetWeekday => $composableBuilder(
    column: $table.targetWeekday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetStartMin => $composableBuilder(
    column: $table.targetStartMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructorKey => $composableBuilder(
    column: $table.instructorKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedRegimenSlotsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedRegimenSlotsTable> {
  $$SavedRegimenSlotsTableOrderingComposer({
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

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetWeekday => $composableBuilder(
    column: $table.targetWeekday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetStartMin => $composableBuilder(
    column: $table.targetStartMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructorKey => $composableBuilder(
    column: $table.instructorKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedRegimenSlotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedRegimenSlotsTable> {
  $$SavedRegimenSlotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetWeekday => $composableBuilder(
    column: $table.targetWeekday,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetStartMin => $composableBuilder(
    column: $table.targetStartMin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get instructorKey => $composableBuilder(
    column: $table.instructorKey,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SavedRegimenSlotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedRegimenSlotsTable,
          SavedRegimenSlot,
          $$SavedRegimenSlotsTableFilterComposer,
          $$SavedRegimenSlotsTableOrderingComposer,
          $$SavedRegimenSlotsTableAnnotationComposer,
          $$SavedRegimenSlotsTableCreateCompanionBuilder,
          $$SavedRegimenSlotsTableUpdateCompanionBuilder,
          (
            SavedRegimenSlot,
            BaseReferences<
              _$AppDatabase,
              $SavedRegimenSlotsTable,
              SavedRegimenSlot
            >,
          ),
          SavedRegimenSlot,
          PrefetchHooks Function()
        > {
  $$SavedRegimenSlotsTableTableManager(
    _$AppDatabase db,
    $SavedRegimenSlotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedRegimenSlotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedRegimenSlotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedRegimenSlotsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<int> targetWeekday = const Value.absent(),
                Value<int> targetStartMin = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String?> instructorKey = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedRegimenSlotsCompanion(
                id: id,
                templateId: templateId,
                targetWeekday: targetWeekday,
                targetStartMin: targetStartMin,
                label: label,
                instructorKey: instructorKey,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String templateId,
                required int targetWeekday,
                required int targetStartMin,
                required String label,
                Value<String?> instructorKey = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SavedRegimenSlotsCompanion.insert(
                id: id,
                templateId: templateId,
                targetWeekday: targetWeekday,
                targetStartMin: targetStartMin,
                label: label,
                instructorKey: instructorKey,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedRegimenSlotsTable, SavedRegimenSlot>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SavedRegimenSlotsTable,
                    SavedRegimenSlot
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedRegimenSlotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedRegimenSlotsTable,
      SavedRegimenSlot,
      $$SavedRegimenSlotsTableFilterComposer,
      $$SavedRegimenSlotsTableOrderingComposer,
      $$SavedRegimenSlotsTableAnnotationComposer,
      $$SavedRegimenSlotsTableCreateCompanionBuilder,
      $$SavedRegimenSlotsTableUpdateCompanionBuilder,
      (
        SavedRegimenSlot,
        BaseReferences<
          _$AppDatabase,
          $SavedRegimenSlotsTable,
          SavedRegimenSlot
        >,
      ),
      SavedRegimenSlot,
      PrefetchHooks Function()
    >;
typedef $$UserSettingsTableCreateCompanionBuilder =
    UserSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$UserSettingsTableUpdateCompanionBuilder =
    UserSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$UserSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$UserSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserSettingsTable,
          UserSetting,
          $$UserSettingsTableFilterComposer,
          $$UserSettingsTableOrderingComposer,
          $$UserSettingsTableAnnotationComposer,
          $$UserSettingsTableCreateCompanionBuilder,
          $$UserSettingsTableUpdateCompanionBuilder,
          (
            UserSetting,
            BaseReferences<_$AppDatabase, $UserSettingsTable, UserSetting>,
          ),
          UserSetting,
          PrefetchHooks Function()
        > {
  $$UserSettingsTableTableManager(_$AppDatabase db, $UserSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => UserSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => UserSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserSettingsTable, UserSetting>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserSettingsTable,
                    UserSetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserSettingsTable,
      UserSetting,
      $$UserSettingsTableFilterComposer,
      $$UserSettingsTableOrderingComposer,
      $$UserSettingsTableAnnotationComposer,
      $$UserSettingsTableCreateCompanionBuilder,
      $$UserSettingsTableUpdateCompanionBuilder,
      (
        UserSetting,
        BaseReferences<_$AppDatabase, $UserSettingsTable, UserSetting>,
      ),
      UserSetting,
      PrefetchHooks Function()
    >;
typedef $$TeacherNotesTableCreateCompanionBuilder =
    TeacherNotesCompanion Function({
      Value<int> id,
      required String body,
      required String namesJson,
      Value<int> revision,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$TeacherNotesTableUpdateCompanionBuilder =
    TeacherNotesCompanion Function({
      Value<int> id,
      Value<String> body,
      Value<String> namesJson,
      Value<int> revision,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$TeacherNotesTableFilterComposer
    extends Composer<_$AppDatabase, $TeacherNotesTable> {
  $$TeacherNotesTableFilterComposer({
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

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namesJson => $composableBuilder(
    column: $table.namesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TeacherNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $TeacherNotesTable> {
  $$TeacherNotesTableOrderingComposer({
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

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namesJson => $composableBuilder(
    column: $table.namesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TeacherNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TeacherNotesTable> {
  $$TeacherNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get namesJson =>
      $composableBuilder(column: $table.namesJson, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TeacherNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TeacherNotesTable,
          TeacherNoteRow,
          $$TeacherNotesTableFilterComposer,
          $$TeacherNotesTableOrderingComposer,
          $$TeacherNotesTableAnnotationComposer,
          $$TeacherNotesTableCreateCompanionBuilder,
          $$TeacherNotesTableUpdateCompanionBuilder,
          (
            TeacherNoteRow,
            BaseReferences<_$AppDatabase, $TeacherNotesTable, TeacherNoteRow>,
          ),
          TeacherNoteRow,
          PrefetchHooks Function()
        > {
  $$TeacherNotesTableTableManager(_$AppDatabase db, $TeacherNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TeacherNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TeacherNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TeacherNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> namesJson = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => TeacherNotesCompanion(
                id: id,
                body: body,
                namesJson: namesJson,
                revision: revision,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String body,
                required String namesJson,
                Value<int> revision = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => TeacherNotesCompanion.insert(
                id: id,
                body: body,
                namesJson: namesJson,
                revision: revision,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TeacherNotesTable, TeacherNoteRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TeacherNotesTable,
                    TeacherNoteRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TeacherNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TeacherNotesTable,
      TeacherNoteRow,
      $$TeacherNotesTableFilterComposer,
      $$TeacherNotesTableOrderingComposer,
      $$TeacherNotesTableAnnotationComposer,
      $$TeacherNotesTableCreateCompanionBuilder,
      $$TeacherNotesTableUpdateCompanionBuilder,
      (
        TeacherNoteRow,
        BaseReferences<_$AppDatabase, $TeacherNotesTable, TeacherNoteRow>,
      ),
      TeacherNoteRow,
      PrefetchHooks Function()
    >;
typedef $$ClassVideosTableCreateCompanionBuilder =
    ClassVideosCompanion Function({
      Value<int> id,
      required String templateId,
      required String studioId,
      required int weekday,
      required int startMin,
      Value<String?> serviceDate,
      required String classTitle,
      required String instructor,
      Value<String?> instructorKey,
      Value<String?> label,
      required String videoFileName,
      Value<String?> thumbnailFileName,
      required int durationMs,
      required int fileSizeBytes,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$ClassVideosTableUpdateCompanionBuilder =
    ClassVideosCompanion Function({
      Value<int> id,
      Value<String> templateId,
      Value<String> studioId,
      Value<int> weekday,
      Value<int> startMin,
      Value<String?> serviceDate,
      Value<String> classTitle,
      Value<String> instructor,
      Value<String?> instructorKey,
      Value<String?> label,
      Value<String> videoFileName,
      Value<String?> thumbnailFileName,
      Value<int> durationMs,
      Value<int> fileSizeBytes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$ClassVideosTableFilterComposer
    extends Composer<_$AppDatabase, $ClassVideosTable> {
  $$ClassVideosTableFilterComposer({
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

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studioId => $composableBuilder(
    column: $table.studioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMin => $composableBuilder(
    column: $table.startMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serviceDate => $composableBuilder(
    column: $table.serviceDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get classTitle => $composableBuilder(
    column: $table.classTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructor => $composableBuilder(
    column: $table.instructor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructorKey => $composableBuilder(
    column: $table.instructorKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoFileName => $composableBuilder(
    column: $table.videoFileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailFileName => $composableBuilder(
    column: $table.thumbnailFileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClassVideosTableOrderingComposer
    extends Composer<_$AppDatabase, $ClassVideosTable> {
  $$ClassVideosTableOrderingComposer({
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

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studioId => $composableBuilder(
    column: $table.studioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMin => $composableBuilder(
    column: $table.startMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serviceDate => $composableBuilder(
    column: $table.serviceDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get classTitle => $composableBuilder(
    column: $table.classTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructor => $composableBuilder(
    column: $table.instructor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructorKey => $composableBuilder(
    column: $table.instructorKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoFileName => $composableBuilder(
    column: $table.videoFileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailFileName => $composableBuilder(
    column: $table.thumbnailFileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClassVideosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClassVideosTable> {
  $$ClassVideosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get studioId =>
      $composableBuilder(column: $table.studioId, builder: (column) => column);

  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  GeneratedColumn<int> get startMin =>
      $composableBuilder(column: $table.startMin, builder: (column) => column);

  GeneratedColumn<String> get serviceDate => $composableBuilder(
    column: $table.serviceDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get classTitle => $composableBuilder(
    column: $table.classTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get instructor => $composableBuilder(
    column: $table.instructor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get instructorKey => $composableBuilder(
    column: $table.instructorKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get videoFileName => $composableBuilder(
    column: $table.videoFileName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailFileName => $composableBuilder(
    column: $table.thumbnailFileName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ClassVideosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClassVideosTable,
          ClassVideoRow,
          $$ClassVideosTableFilterComposer,
          $$ClassVideosTableOrderingComposer,
          $$ClassVideosTableAnnotationComposer,
          $$ClassVideosTableCreateCompanionBuilder,
          $$ClassVideosTableUpdateCompanionBuilder,
          (
            ClassVideoRow,
            BaseReferences<_$AppDatabase, $ClassVideosTable, ClassVideoRow>,
          ),
          ClassVideoRow,
          PrefetchHooks Function()
        > {
  $$ClassVideosTableTableManager(_$AppDatabase db, $ClassVideosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClassVideosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClassVideosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClassVideosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<String> studioId = const Value.absent(),
                Value<int> weekday = const Value.absent(),
                Value<int> startMin = const Value.absent(),
                Value<String?> serviceDate = const Value.absent(),
                Value<String> classTitle = const Value.absent(),
                Value<String> instructor = const Value.absent(),
                Value<String?> instructorKey = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String> videoFileName = const Value.absent(),
                Value<String?> thumbnailFileName = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ClassVideosCompanion(
                id: id,
                templateId: templateId,
                studioId: studioId,
                weekday: weekday,
                startMin: startMin,
                serviceDate: serviceDate,
                classTitle: classTitle,
                instructor: instructor,
                instructorKey: instructorKey,
                label: label,
                videoFileName: videoFileName,
                thumbnailFileName: thumbnailFileName,
                durationMs: durationMs,
                fileSizeBytes: fileSizeBytes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String templateId,
                required String studioId,
                required int weekday,
                required int startMin,
                Value<String?> serviceDate = const Value.absent(),
                required String classTitle,
                required String instructor,
                Value<String?> instructorKey = const Value.absent(),
                Value<String?> label = const Value.absent(),
                required String videoFileName,
                Value<String?> thumbnailFileName = const Value.absent(),
                required int durationMs,
                required int fileSizeBytes,
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => ClassVideosCompanion.insert(
                id: id,
                templateId: templateId,
                studioId: studioId,
                weekday: weekday,
                startMin: startMin,
                serviceDate: serviceDate,
                classTitle: classTitle,
                instructor: instructor,
                instructorKey: instructorKey,
                label: label,
                videoFileName: videoFileName,
                thumbnailFileName: thumbnailFileName,
                durationMs: durationMs,
                fileSizeBytes: fileSizeBytes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClassVideosTable, ClassVideoRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ClassVideosTable,
                    ClassVideoRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClassVideosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClassVideosTable,
      ClassVideoRow,
      $$ClassVideosTableFilterComposer,
      $$ClassVideosTableOrderingComposer,
      $$ClassVideosTableAnnotationComposer,
      $$ClassVideosTableCreateCompanionBuilder,
      $$ClassVideosTableUpdateCompanionBuilder,
      (
        ClassVideoRow,
        BaseReferences<_$AppDatabase, $ClassVideosTable, ClassVideoRow>,
      ),
      ClassVideoRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedFeedsTableTableManager get cachedFeeds =>
      $$CachedFeedsTableTableManager(_db, _db.cachedFeeds);
  $$SavedRegimenSlotsTableTableManager get savedRegimenSlots =>
      $$SavedRegimenSlotsTableTableManager(_db, _db.savedRegimenSlots);
  $$UserSettingsTableTableManager get userSettings =>
      $$UserSettingsTableTableManager(_db, _db.userSettings);
  $$TeacherNotesTableTableManager get teacherNotes =>
      $$TeacherNotesTableTableManager(_db, _db.teacherNotes);
  $$ClassVideosTableTableManager get classVideos =>
      $$ClassVideosTableTableManager(_db, _db.classVideos);
}
