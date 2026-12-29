// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $HabitsTable extends Habits with TableInfo<$HabitsTable, Habit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconCodePointMeta = const VerificationMeta(
    'iconCodePoint',
  );
  @override
  late final GeneratedColumn<int> iconCodePoint = GeneratedColumn<int>(
    'icon_code_point',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorValueMeta = const VerificationMeta(
    'colorValue',
  );
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _streakDaysMeta = const VerificationMeta(
    'streakDays',
  );
  @override
  late final GeneratedColumn<int> streakDays = GeneratedColumn<int>(
    'streak_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isDoneTodayMeta = const VerificationMeta(
    'isDoneToday',
  );
  @override
  late final GeneratedColumn<bool> isDoneToday = GeneratedColumn<bool>(
    'is_done_today',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_done_today" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastCompletedDateMeta = const VerificationMeta(
    'lastCompletedDate',
  );
  @override
  late final GeneratedColumn<String> lastCompletedDate =
      GeneratedColumn<String>(
        'last_completed_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncUuidMeta = const VerificationMeta(
    'syncUuid',
  );
  @override
  late final GeneratedColumn<String> syncUuid = GeneratedColumn<String>(
    'sync_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncDirtyMeta = const VerificationMeta(
    'syncDirty',
  );
  @override
  late final GeneratedColumn<bool> syncDirty = GeneratedColumn<bool>(
    'sync_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sync_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    iconCodePoint,
    colorValue,
    streakDays,
    isDoneToday,
    lastCompletedDate,
    createdAt,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habits';
  @override
  VerificationContext validateIntegrity(
    Insertable<Habit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('icon_code_point')) {
      context.handle(
        _iconCodePointMeta,
        iconCodePoint.isAcceptableOrUnknown(
          data['icon_code_point']!,
          _iconCodePointMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_iconCodePointMeta);
    }
    if (data.containsKey('color_value')) {
      context.handle(
        _colorValueMeta,
        colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta),
      );
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('streak_days')) {
      context.handle(
        _streakDaysMeta,
        streakDays.isAcceptableOrUnknown(data['streak_days']!, _streakDaysMeta),
      );
    }
    if (data.containsKey('is_done_today')) {
      context.handle(
        _isDoneTodayMeta,
        isDoneToday.isAcceptableOrUnknown(
          data['is_done_today']!,
          _isDoneTodayMeta,
        ),
      );
    }
    if (data.containsKey('last_completed_date')) {
      context.handle(
        _lastCompletedDateMeta,
        lastCompletedDate.isAcceptableOrUnknown(
          data['last_completed_date']!,
          _lastCompletedDateMeta,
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
    if (data.containsKey('sync_uuid')) {
      context.handle(
        _syncUuidMeta,
        syncUuid.isAcceptableOrUnknown(data['sync_uuid']!, _syncUuidMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('sync_dirty')) {
      context.handle(
        _syncDirtyMeta,
        syncDirty.isAcceptableOrUnknown(data['sync_dirty']!, _syncDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Habit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Habit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      iconCodePoint: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}icon_code_point'],
      )!,
      colorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_value'],
      )!,
      streakDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_days'],
      )!,
      isDoneToday: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_done_today'],
      )!,
      lastCompletedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_completed_date'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      syncUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_uuid'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      syncDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sync_dirty'],
      )!,
    );
  }

  @override
  $HabitsTable createAlias(String alias) {
    return $HabitsTable(attachedDatabase, alias);
  }
}

class Habit extends DataClass implements Insertable<Habit> {
  final int id;
  final String title;
  final int iconCodePoint;
  final int colorValue;
  final int streakDays;
  final bool isDoneToday;
  final String? lastCompletedDate;
  final String createdAt;
  final String? syncUuid;
  final int updatedAtMs;
  final int? deletedAtMs;
  final bool syncDirty;
  const Habit({
    required this.id,
    required this.title,
    required this.iconCodePoint,
    required this.colorValue,
    required this.streakDays,
    required this.isDoneToday,
    this.lastCompletedDate,
    required this.createdAt,
    this.syncUuid,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['icon_code_point'] = Variable<int>(iconCodePoint);
    map['color_value'] = Variable<int>(colorValue);
    map['streak_days'] = Variable<int>(streakDays);
    map['is_done_today'] = Variable<bool>(isDoneToday);
    if (!nullToAbsent || lastCompletedDate != null) {
      map['last_completed_date'] = Variable<String>(lastCompletedDate);
    }
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || syncUuid != null) {
      map['sync_uuid'] = Variable<String>(syncUuid);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['sync_dirty'] = Variable<bool>(syncDirty);
    return map;
  }

  HabitsCompanion toCompanion(bool nullToAbsent) {
    return HabitsCompanion(
      id: Value(id),
      title: Value(title),
      iconCodePoint: Value(iconCodePoint),
      colorValue: Value(colorValue),
      streakDays: Value(streakDays),
      isDoneToday: Value(isDoneToday),
      lastCompletedDate: lastCompletedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCompletedDate),
      createdAt: Value(createdAt),
      syncUuid: syncUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(syncUuid),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      syncDirty: Value(syncDirty),
    );
  }

  factory Habit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Habit(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      iconCodePoint: serializer.fromJson<int>(json['iconCodePoint']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      streakDays: serializer.fromJson<int>(json['streakDays']),
      isDoneToday: serializer.fromJson<bool>(json['isDoneToday']),
      lastCompletedDate: serializer.fromJson<String?>(
        json['lastCompletedDate'],
      ),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      syncUuid: serializer.fromJson<String?>(json['syncUuid']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      syncDirty: serializer.fromJson<bool>(json['syncDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'iconCodePoint': serializer.toJson<int>(iconCodePoint),
      'colorValue': serializer.toJson<int>(colorValue),
      'streakDays': serializer.toJson<int>(streakDays),
      'isDoneToday': serializer.toJson<bool>(isDoneToday),
      'lastCompletedDate': serializer.toJson<String?>(lastCompletedDate),
      'createdAt': serializer.toJson<String>(createdAt),
      'syncUuid': serializer.toJson<String?>(syncUuid),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'syncDirty': serializer.toJson<bool>(syncDirty),
    };
  }

  Habit copyWith({
    int? id,
    String? title,
    int? iconCodePoint,
    int? colorValue,
    int? streakDays,
    bool? isDoneToday,
    Value<String?> lastCompletedDate = const Value.absent(),
    String? createdAt,
    Value<String?> syncUuid = const Value.absent(),
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    bool? syncDirty,
  }) => Habit(
    id: id ?? this.id,
    title: title ?? this.title,
    iconCodePoint: iconCodePoint ?? this.iconCodePoint,
    colorValue: colorValue ?? this.colorValue,
    streakDays: streakDays ?? this.streakDays,
    isDoneToday: isDoneToday ?? this.isDoneToday,
    lastCompletedDate: lastCompletedDate.present
        ? lastCompletedDate.value
        : this.lastCompletedDate,
    createdAt: createdAt ?? this.createdAt,
    syncUuid: syncUuid.present ? syncUuid.value : this.syncUuid,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    syncDirty: syncDirty ?? this.syncDirty,
  );
  Habit copyWithCompanion(HabitsCompanion data) {
    return Habit(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      iconCodePoint: data.iconCodePoint.present
          ? data.iconCodePoint.value
          : this.iconCodePoint,
      colorValue: data.colorValue.present
          ? data.colorValue.value
          : this.colorValue,
      streakDays: data.streakDays.present
          ? data.streakDays.value
          : this.streakDays,
      isDoneToday: data.isDoneToday.present
          ? data.isDoneToday.value
          : this.isDoneToday,
      lastCompletedDate: data.lastCompletedDate.present
          ? data.lastCompletedDate.value
          : this.lastCompletedDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncUuid: data.syncUuid.present ? data.syncUuid.value : this.syncUuid,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      syncDirty: data.syncDirty.present ? data.syncDirty.value : this.syncDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Habit(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('colorValue: $colorValue, ')
          ..write('streakDays: $streakDays, ')
          ..write('isDoneToday: $isDoneToday, ')
          ..write('lastCompletedDate: $lastCompletedDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    iconCodePoint,
    colorValue,
    streakDays,
    isDoneToday,
    lastCompletedDate,
    createdAt,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Habit &&
          other.id == this.id &&
          other.title == this.title &&
          other.iconCodePoint == this.iconCodePoint &&
          other.colorValue == this.colorValue &&
          other.streakDays == this.streakDays &&
          other.isDoneToday == this.isDoneToday &&
          other.lastCompletedDate == this.lastCompletedDate &&
          other.createdAt == this.createdAt &&
          other.syncUuid == this.syncUuid &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.syncDirty == this.syncDirty);
}

class HabitsCompanion extends UpdateCompanion<Habit> {
  final Value<int> id;
  final Value<String> title;
  final Value<int> iconCodePoint;
  final Value<int> colorValue;
  final Value<int> streakDays;
  final Value<bool> isDoneToday;
  final Value<String?> lastCompletedDate;
  final Value<String> createdAt;
  final Value<String?> syncUuid;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<bool> syncDirty;
  const HabitsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.iconCodePoint = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.streakDays = const Value.absent(),
    this.isDoneToday = const Value.absent(),
    this.lastCompletedDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  });
  HabitsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required int iconCodePoint,
    required int colorValue,
    this.streakDays = const Value.absent(),
    this.isDoneToday = const Value.absent(),
    this.lastCompletedDate = const Value.absent(),
    required String createdAt,
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  }) : title = Value(title),
       iconCodePoint = Value(iconCodePoint),
       colorValue = Value(colorValue),
       createdAt = Value(createdAt);
  static Insertable<Habit> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<int>? iconCodePoint,
    Expression<int>? colorValue,
    Expression<int>? streakDays,
    Expression<bool>? isDoneToday,
    Expression<String>? lastCompletedDate,
    Expression<String>? createdAt,
    Expression<String>? syncUuid,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<bool>? syncDirty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (iconCodePoint != null) 'icon_code_point': iconCodePoint,
      if (colorValue != null) 'color_value': colorValue,
      if (streakDays != null) 'streak_days': streakDays,
      if (isDoneToday != null) 'is_done_today': isDoneToday,
      if (lastCompletedDate != null) 'last_completed_date': lastCompletedDate,
      if (createdAt != null) 'created_at': createdAt,
      if (syncUuid != null) 'sync_uuid': syncUuid,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (syncDirty != null) 'sync_dirty': syncDirty,
    });
  }

  HabitsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<int>? iconCodePoint,
    Value<int>? colorValue,
    Value<int>? streakDays,
    Value<bool>? isDoneToday,
    Value<String?>? lastCompletedDate,
    Value<String>? createdAt,
    Value<String?>? syncUuid,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<bool>? syncDirty,
  }) {
    return HabitsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      colorValue: colorValue ?? this.colorValue,
      streakDays: streakDays ?? this.streakDays,
      isDoneToday: isDoneToday ?? this.isDoneToday,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
      createdAt: createdAt ?? this.createdAt,
      syncUuid: syncUuid ?? this.syncUuid,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      syncDirty: syncDirty ?? this.syncDirty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (iconCodePoint.present) {
      map['icon_code_point'] = Variable<int>(iconCodePoint.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (streakDays.present) {
      map['streak_days'] = Variable<int>(streakDays.value);
    }
    if (isDoneToday.present) {
      map['is_done_today'] = Variable<bool>(isDoneToday.value);
    }
    if (lastCompletedDate.present) {
      map['last_completed_date'] = Variable<String>(lastCompletedDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (syncUuid.present) {
      map['sync_uuid'] = Variable<String>(syncUuid.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (syncDirty.present) {
      map['sync_dirty'] = Variable<bool>(syncDirty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('colorValue: $colorValue, ')
          ..write('streakDays: $streakDays, ')
          ..write('isDoneToday: $isDoneToday, ')
          ..write('lastCompletedDate: $lastCompletedDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }
}

class $HabitDetailsTable extends HabitDetails
    with TableInfo<$HabitDetailsTable, HabitDetail> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitDetailsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  @override
  late final GeneratedColumn<int> habitId = GeneratedColumn<int>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Morning'),
  );
  static const VerificationMeta _scheduleTypeMeta = const VerificationMeta(
    'scheduleType',
  );
  @override
  late final GeneratedColumn<String> scheduleType = GeneratedColumn<String>(
    'schedule_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('daily'),
  );
  static const VerificationMeta _repeatDaysMeta = const VerificationMeta(
    'repeatDays',
  );
  @override
  late final GeneratedColumn<String> repeatDays = GeneratedColumn<String>(
    'repeat_days',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('1,2,3,4,5,6,7'),
  );
  static const VerificationMeta _reminderEnabledMeta = const VerificationMeta(
    'reminderEnabled',
  );
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
    'reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reminderTimeMeta = const VerificationMeta(
    'reminderTime',
  );
  @override
  late final GeneratedColumn<String> reminderTime = GeneratedColumn<String>(
    'reminder_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedDatesMeta = const VerificationMeta(
    'completedDates',
  );
  @override
  late final GeneratedColumn<String> completedDates = GeneratedColumn<String>(
    'completed_dates',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _skippedDatesMeta = const VerificationMeta(
    'skippedDates',
  );
  @override
  late final GeneratedColumn<String> skippedDates = GeneratedColumn<String>(
    'skipped_dates',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _bestStreakMeta = const VerificationMeta(
    'bestStreak',
  );
  @override
  late final GeneratedColumn<int> bestStreak = GeneratedColumn<int>(
    'best_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    habitId,
    description,
    category,
    scheduleType,
    repeatDays,
    reminderEnabled,
    reminderTime,
    completedDates,
    skippedDates,
    bestStreak,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitDetail> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('schedule_type')) {
      context.handle(
        _scheduleTypeMeta,
        scheduleType.isAcceptableOrUnknown(
          data['schedule_type']!,
          _scheduleTypeMeta,
        ),
      );
    }
    if (data.containsKey('repeat_days')) {
      context.handle(
        _repeatDaysMeta,
        repeatDays.isAcceptableOrUnknown(data['repeat_days']!, _repeatDaysMeta),
      );
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
        _reminderEnabledMeta,
        reminderEnabled.isAcceptableOrUnknown(
          data['reminder_enabled']!,
          _reminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('reminder_time')) {
      context.handle(
        _reminderTimeMeta,
        reminderTime.isAcceptableOrUnknown(
          data['reminder_time']!,
          _reminderTimeMeta,
        ),
      );
    }
    if (data.containsKey('completed_dates')) {
      context.handle(
        _completedDatesMeta,
        completedDates.isAcceptableOrUnknown(
          data['completed_dates']!,
          _completedDatesMeta,
        ),
      );
    }
    if (data.containsKey('skipped_dates')) {
      context.handle(
        _skippedDatesMeta,
        skippedDates.isAcceptableOrUnknown(
          data['skipped_dates']!,
          _skippedDatesMeta,
        ),
      );
    }
    if (data.containsKey('best_streak')) {
      context.handle(
        _bestStreakMeta,
        bestStreak.isAcceptableOrUnknown(data['best_streak']!, _bestStreakMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {habitId};
  @override
  HabitDetail map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitDetail(
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}habit_id'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      scheduleType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_type'],
      )!,
      repeatDays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_days'],
      )!,
      reminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_enabled'],
      )!,
      reminderTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_time'],
      ),
      completedDates: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_dates'],
      )!,
      skippedDates: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skipped_dates'],
      )!,
      bestStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_streak'],
      )!,
    );
  }

  @override
  $HabitDetailsTable createAlias(String alias) {
    return $HabitDetailsTable(attachedDatabase, alias);
  }
}

class HabitDetail extends DataClass implements Insertable<HabitDetail> {
  final int habitId;
  final String description;
  final String category;
  final String scheduleType;
  final String repeatDays;
  final bool reminderEnabled;
  final String? reminderTime;
  final String completedDates;
  final String skippedDates;
  final int bestStreak;
  const HabitDetail({
    required this.habitId,
    required this.description,
    required this.category,
    required this.scheduleType,
    required this.repeatDays,
    required this.reminderEnabled,
    this.reminderTime,
    required this.completedDates,
    required this.skippedDates,
    required this.bestStreak,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['habit_id'] = Variable<int>(habitId);
    map['description'] = Variable<String>(description);
    map['category'] = Variable<String>(category);
    map['schedule_type'] = Variable<String>(scheduleType);
    map['repeat_days'] = Variable<String>(repeatDays);
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    if (!nullToAbsent || reminderTime != null) {
      map['reminder_time'] = Variable<String>(reminderTime);
    }
    map['completed_dates'] = Variable<String>(completedDates);
    map['skipped_dates'] = Variable<String>(skippedDates);
    map['best_streak'] = Variable<int>(bestStreak);
    return map;
  }

  HabitDetailsCompanion toCompanion(bool nullToAbsent) {
    return HabitDetailsCompanion(
      habitId: Value(habitId),
      description: Value(description),
      category: Value(category),
      scheduleType: Value(scheduleType),
      repeatDays: Value(repeatDays),
      reminderEnabled: Value(reminderEnabled),
      reminderTime: reminderTime == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderTime),
      completedDates: Value(completedDates),
      skippedDates: Value(skippedDates),
      bestStreak: Value(bestStreak),
    );
  }

  factory HabitDetail.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitDetail(
      habitId: serializer.fromJson<int>(json['habitId']),
      description: serializer.fromJson<String>(json['description']),
      category: serializer.fromJson<String>(json['category']),
      scheduleType: serializer.fromJson<String>(json['scheduleType']),
      repeatDays: serializer.fromJson<String>(json['repeatDays']),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
      reminderTime: serializer.fromJson<String?>(json['reminderTime']),
      completedDates: serializer.fromJson<String>(json['completedDates']),
      skippedDates: serializer.fromJson<String>(json['skippedDates']),
      bestStreak: serializer.fromJson<int>(json['bestStreak']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'habitId': serializer.toJson<int>(habitId),
      'description': serializer.toJson<String>(description),
      'category': serializer.toJson<String>(category),
      'scheduleType': serializer.toJson<String>(scheduleType),
      'repeatDays': serializer.toJson<String>(repeatDays),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
      'reminderTime': serializer.toJson<String?>(reminderTime),
      'completedDates': serializer.toJson<String>(completedDates),
      'skippedDates': serializer.toJson<String>(skippedDates),
      'bestStreak': serializer.toJson<int>(bestStreak),
    };
  }

  HabitDetail copyWith({
    int? habitId,
    String? description,
    String? category,
    String? scheduleType,
    String? repeatDays,
    bool? reminderEnabled,
    Value<String?> reminderTime = const Value.absent(),
    String? completedDates,
    String? skippedDates,
    int? bestStreak,
  }) => HabitDetail(
    habitId: habitId ?? this.habitId,
    description: description ?? this.description,
    category: category ?? this.category,
    scheduleType: scheduleType ?? this.scheduleType,
    repeatDays: repeatDays ?? this.repeatDays,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderTime: reminderTime.present ? reminderTime.value : this.reminderTime,
    completedDates: completedDates ?? this.completedDates,
    skippedDates: skippedDates ?? this.skippedDates,
    bestStreak: bestStreak ?? this.bestStreak,
  );
  HabitDetail copyWithCompanion(HabitDetailsCompanion data) {
    return HabitDetail(
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      scheduleType: data.scheduleType.present
          ? data.scheduleType.value
          : this.scheduleType,
      repeatDays: data.repeatDays.present
          ? data.repeatDays.value
          : this.repeatDays,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      reminderTime: data.reminderTime.present
          ? data.reminderTime.value
          : this.reminderTime,
      completedDates: data.completedDates.present
          ? data.completedDates.value
          : this.completedDates,
      skippedDates: data.skippedDates.present
          ? data.skippedDates.value
          : this.skippedDates,
      bestStreak: data.bestStreak.present
          ? data.bestStreak.value
          : this.bestStreak,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitDetail(')
          ..write('habitId: $habitId, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('scheduleType: $scheduleType, ')
          ..write('repeatDays: $repeatDays, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('completedDates: $completedDates, ')
          ..write('skippedDates: $skippedDates, ')
          ..write('bestStreak: $bestStreak')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    habitId,
    description,
    category,
    scheduleType,
    repeatDays,
    reminderEnabled,
    reminderTime,
    completedDates,
    skippedDates,
    bestStreak,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitDetail &&
          other.habitId == this.habitId &&
          other.description == this.description &&
          other.category == this.category &&
          other.scheduleType == this.scheduleType &&
          other.repeatDays == this.repeatDays &&
          other.reminderEnabled == this.reminderEnabled &&
          other.reminderTime == this.reminderTime &&
          other.completedDates == this.completedDates &&
          other.skippedDates == this.skippedDates &&
          other.bestStreak == this.bestStreak);
}

class HabitDetailsCompanion extends UpdateCompanion<HabitDetail> {
  final Value<int> habitId;
  final Value<String> description;
  final Value<String> category;
  final Value<String> scheduleType;
  final Value<String> repeatDays;
  final Value<bool> reminderEnabled;
  final Value<String?> reminderTime;
  final Value<String> completedDates;
  final Value<String> skippedDates;
  final Value<int> bestStreak;
  const HabitDetailsCompanion({
    this.habitId = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.scheduleType = const Value.absent(),
    this.repeatDays = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.completedDates = const Value.absent(),
    this.skippedDates = const Value.absent(),
    this.bestStreak = const Value.absent(),
  });
  HabitDetailsCompanion.insert({
    this.habitId = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.scheduleType = const Value.absent(),
    this.repeatDays = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.completedDates = const Value.absent(),
    this.skippedDates = const Value.absent(),
    this.bestStreak = const Value.absent(),
  });
  static Insertable<HabitDetail> custom({
    Expression<int>? habitId,
    Expression<String>? description,
    Expression<String>? category,
    Expression<String>? scheduleType,
    Expression<String>? repeatDays,
    Expression<bool>? reminderEnabled,
    Expression<String>? reminderTime,
    Expression<String>? completedDates,
    Expression<String>? skippedDates,
    Expression<int>? bestStreak,
  }) {
    return RawValuesInsertable({
      if (habitId != null) 'habit_id': habitId,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (scheduleType != null) 'schedule_type': scheduleType,
      if (repeatDays != null) 'repeat_days': repeatDays,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (reminderTime != null) 'reminder_time': reminderTime,
      if (completedDates != null) 'completed_dates': completedDates,
      if (skippedDates != null) 'skipped_dates': skippedDates,
      if (bestStreak != null) 'best_streak': bestStreak,
    });
  }

  HabitDetailsCompanion copyWith({
    Value<int>? habitId,
    Value<String>? description,
    Value<String>? category,
    Value<String>? scheduleType,
    Value<String>? repeatDays,
    Value<bool>? reminderEnabled,
    Value<String?>? reminderTime,
    Value<String>? completedDates,
    Value<String>? skippedDates,
    Value<int>? bestStreak,
  }) {
    return HabitDetailsCompanion(
      habitId: habitId ?? this.habitId,
      description: description ?? this.description,
      category: category ?? this.category,
      scheduleType: scheduleType ?? this.scheduleType,
      repeatDays: repeatDays ?? this.repeatDays,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      completedDates: completedDates ?? this.completedDates,
      skippedDates: skippedDates ?? this.skippedDates,
      bestStreak: bestStreak ?? this.bestStreak,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (habitId.present) {
      map['habit_id'] = Variable<int>(habitId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (scheduleType.present) {
      map['schedule_type'] = Variable<String>(scheduleType.value);
    }
    if (repeatDays.present) {
      map['repeat_days'] = Variable<String>(repeatDays.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
    }
    if (reminderTime.present) {
      map['reminder_time'] = Variable<String>(reminderTime.value);
    }
    if (completedDates.present) {
      map['completed_dates'] = Variable<String>(completedDates.value);
    }
    if (skippedDates.present) {
      map['skipped_dates'] = Variable<String>(skippedDates.value);
    }
    if (bestStreak.present) {
      map['best_streak'] = Variable<int>(bestStreak.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitDetailsCompanion(')
          ..write('habitId: $habitId, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('scheduleType: $scheduleType, ')
          ..write('repeatDays: $repeatDays, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('completedDates: $completedDates, ')
          ..write('skippedDates: $skippedDates, ')
          ..write('bestStreak: $bestStreak')
          ..write(')'))
        .toString();
  }
}

class $TimelineItemsTable extends TimelineItems
    with TableInfo<$TimelineItemsTable, TimelineItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimelineItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _timeMeta = const VerificationMeta('time');
  @override
  late final GeneratedColumn<String> time = GeneratedColumn<String>(
    'time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorValueMeta = const VerificationMeta(
    'colorValue',
  );
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconCodePointMeta = const VerificationMeta(
    'iconCodePoint',
  );
  @override
  late final GeneratedColumn<int> iconCodePoint = GeneratedColumn<int>(
    'icon_code_point',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDoneMeta = const VerificationMeta('isDone');
  @override
  late final GeneratedColumn<bool> isDone = GeneratedColumn<bool>(
    'is_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncUuidMeta = const VerificationMeta(
    'syncUuid',
  );
  @override
  late final GeneratedColumn<String> syncUuid = GeneratedColumn<String>(
    'sync_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncDirtyMeta = const VerificationMeta(
    'syncDirty',
  );
  @override
  late final GeneratedColumn<bool> syncDirty = GeneratedColumn<bool>(
    'sync_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sync_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    time,
    title,
    category,
    colorValue,
    iconCodePoint,
    isDone,
    action,
    date,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'timeline_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimelineItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('time')) {
      context.handle(
        _timeMeta,
        time.isAcceptableOrUnknown(data['time']!, _timeMeta),
      );
    } else if (isInserting) {
      context.missing(_timeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('color_value')) {
      context.handle(
        _colorValueMeta,
        colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta),
      );
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('icon_code_point')) {
      context.handle(
        _iconCodePointMeta,
        iconCodePoint.isAcceptableOrUnknown(
          data['icon_code_point']!,
          _iconCodePointMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_iconCodePointMeta);
    }
    if (data.containsKey('is_done')) {
      context.handle(
        _isDoneMeta,
        isDone.isAcceptableOrUnknown(data['is_done']!, _isDoneMeta),
      );
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('sync_uuid')) {
      context.handle(
        _syncUuidMeta,
        syncUuid.isAcceptableOrUnknown(data['sync_uuid']!, _syncUuidMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('sync_dirty')) {
      context.handle(
        _syncDirtyMeta,
        syncDirty.isAcceptableOrUnknown(data['sync_dirty']!, _syncDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TimelineItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimelineItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      time: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      colorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_value'],
      )!,
      iconCodePoint: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}icon_code_point'],
      )!,
      isDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_done'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      syncUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_uuid'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      syncDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sync_dirty'],
      )!,
    );
  }

  @override
  $TimelineItemsTable createAlias(String alias) {
    return $TimelineItemsTable(attachedDatabase, alias);
  }
}

class TimelineItem extends DataClass implements Insertable<TimelineItem> {
  final int id;
  final String time;
  final String title;
  final String category;
  final int colorValue;
  final int iconCodePoint;
  final bool isDone;
  final String action;
  final String date;
  final String? syncUuid;
  final int updatedAtMs;
  final int? deletedAtMs;
  final bool syncDirty;
  const TimelineItem({
    required this.id,
    required this.time,
    required this.title,
    required this.category,
    required this.colorValue,
    required this.iconCodePoint,
    required this.isDone,
    required this.action,
    required this.date,
    this.syncUuid,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['time'] = Variable<String>(time);
    map['title'] = Variable<String>(title);
    map['category'] = Variable<String>(category);
    map['color_value'] = Variable<int>(colorValue);
    map['icon_code_point'] = Variable<int>(iconCodePoint);
    map['is_done'] = Variable<bool>(isDone);
    map['action'] = Variable<String>(action);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || syncUuid != null) {
      map['sync_uuid'] = Variable<String>(syncUuid);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['sync_dirty'] = Variable<bool>(syncDirty);
    return map;
  }

  TimelineItemsCompanion toCompanion(bool nullToAbsent) {
    return TimelineItemsCompanion(
      id: Value(id),
      time: Value(time),
      title: Value(title),
      category: Value(category),
      colorValue: Value(colorValue),
      iconCodePoint: Value(iconCodePoint),
      isDone: Value(isDone),
      action: Value(action),
      date: Value(date),
      syncUuid: syncUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(syncUuid),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      syncDirty: Value(syncDirty),
    );
  }

  factory TimelineItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimelineItem(
      id: serializer.fromJson<int>(json['id']),
      time: serializer.fromJson<String>(json['time']),
      title: serializer.fromJson<String>(json['title']),
      category: serializer.fromJson<String>(json['category']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      iconCodePoint: serializer.fromJson<int>(json['iconCodePoint']),
      isDone: serializer.fromJson<bool>(json['isDone']),
      action: serializer.fromJson<String>(json['action']),
      date: serializer.fromJson<String>(json['date']),
      syncUuid: serializer.fromJson<String?>(json['syncUuid']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      syncDirty: serializer.fromJson<bool>(json['syncDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'time': serializer.toJson<String>(time),
      'title': serializer.toJson<String>(title),
      'category': serializer.toJson<String>(category),
      'colorValue': serializer.toJson<int>(colorValue),
      'iconCodePoint': serializer.toJson<int>(iconCodePoint),
      'isDone': serializer.toJson<bool>(isDone),
      'action': serializer.toJson<String>(action),
      'date': serializer.toJson<String>(date),
      'syncUuid': serializer.toJson<String?>(syncUuid),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'syncDirty': serializer.toJson<bool>(syncDirty),
    };
  }

  TimelineItem copyWith({
    int? id,
    String? time,
    String? title,
    String? category,
    int? colorValue,
    int? iconCodePoint,
    bool? isDone,
    String? action,
    String? date,
    Value<String?> syncUuid = const Value.absent(),
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    bool? syncDirty,
  }) => TimelineItem(
    id: id ?? this.id,
    time: time ?? this.time,
    title: title ?? this.title,
    category: category ?? this.category,
    colorValue: colorValue ?? this.colorValue,
    iconCodePoint: iconCodePoint ?? this.iconCodePoint,
    isDone: isDone ?? this.isDone,
    action: action ?? this.action,
    date: date ?? this.date,
    syncUuid: syncUuid.present ? syncUuid.value : this.syncUuid,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    syncDirty: syncDirty ?? this.syncDirty,
  );
  TimelineItem copyWithCompanion(TimelineItemsCompanion data) {
    return TimelineItem(
      id: data.id.present ? data.id.value : this.id,
      time: data.time.present ? data.time.value : this.time,
      title: data.title.present ? data.title.value : this.title,
      category: data.category.present ? data.category.value : this.category,
      colorValue: data.colorValue.present
          ? data.colorValue.value
          : this.colorValue,
      iconCodePoint: data.iconCodePoint.present
          ? data.iconCodePoint.value
          : this.iconCodePoint,
      isDone: data.isDone.present ? data.isDone.value : this.isDone,
      action: data.action.present ? data.action.value : this.action,
      date: data.date.present ? data.date.value : this.date,
      syncUuid: data.syncUuid.present ? data.syncUuid.value : this.syncUuid,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      syncDirty: data.syncDirty.present ? data.syncDirty.value : this.syncDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimelineItem(')
          ..write('id: $id, ')
          ..write('time: $time, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('colorValue: $colorValue, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('isDone: $isDone, ')
          ..write('action: $action, ')
          ..write('date: $date, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    time,
    title,
    category,
    colorValue,
    iconCodePoint,
    isDone,
    action,
    date,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimelineItem &&
          other.id == this.id &&
          other.time == this.time &&
          other.title == this.title &&
          other.category == this.category &&
          other.colorValue == this.colorValue &&
          other.iconCodePoint == this.iconCodePoint &&
          other.isDone == this.isDone &&
          other.action == this.action &&
          other.date == this.date &&
          other.syncUuid == this.syncUuid &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.syncDirty == this.syncDirty);
}

class TimelineItemsCompanion extends UpdateCompanion<TimelineItem> {
  final Value<int> id;
  final Value<String> time;
  final Value<String> title;
  final Value<String> category;
  final Value<int> colorValue;
  final Value<int> iconCodePoint;
  final Value<bool> isDone;
  final Value<String> action;
  final Value<String> date;
  final Value<String?> syncUuid;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<bool> syncDirty;
  const TimelineItemsCompanion({
    this.id = const Value.absent(),
    this.time = const Value.absent(),
    this.title = const Value.absent(),
    this.category = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.iconCodePoint = const Value.absent(),
    this.isDone = const Value.absent(),
    this.action = const Value.absent(),
    this.date = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  });
  TimelineItemsCompanion.insert({
    this.id = const Value.absent(),
    required String time,
    required String title,
    required String category,
    required int colorValue,
    required int iconCodePoint,
    this.isDone = const Value.absent(),
    required String action,
    required String date,
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  }) : time = Value(time),
       title = Value(title),
       category = Value(category),
       colorValue = Value(colorValue),
       iconCodePoint = Value(iconCodePoint),
       action = Value(action),
       date = Value(date);
  static Insertable<TimelineItem> custom({
    Expression<int>? id,
    Expression<String>? time,
    Expression<String>? title,
    Expression<String>? category,
    Expression<int>? colorValue,
    Expression<int>? iconCodePoint,
    Expression<bool>? isDone,
    Expression<String>? action,
    Expression<String>? date,
    Expression<String>? syncUuid,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<bool>? syncDirty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (time != null) 'time': time,
      if (title != null) 'title': title,
      if (category != null) 'category': category,
      if (colorValue != null) 'color_value': colorValue,
      if (iconCodePoint != null) 'icon_code_point': iconCodePoint,
      if (isDone != null) 'is_done': isDone,
      if (action != null) 'action': action,
      if (date != null) 'date': date,
      if (syncUuid != null) 'sync_uuid': syncUuid,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (syncDirty != null) 'sync_dirty': syncDirty,
    });
  }

  TimelineItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? time,
    Value<String>? title,
    Value<String>? category,
    Value<int>? colorValue,
    Value<int>? iconCodePoint,
    Value<bool>? isDone,
    Value<String>? action,
    Value<String>? date,
    Value<String?>? syncUuid,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<bool>? syncDirty,
  }) {
    return TimelineItemsCompanion(
      id: id ?? this.id,
      time: time ?? this.time,
      title: title ?? this.title,
      category: category ?? this.category,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      isDone: isDone ?? this.isDone,
      action: action ?? this.action,
      date: date ?? this.date,
      syncUuid: syncUuid ?? this.syncUuid,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      syncDirty: syncDirty ?? this.syncDirty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (time.present) {
      map['time'] = Variable<String>(time.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (iconCodePoint.present) {
      map['icon_code_point'] = Variable<int>(iconCodePoint.value);
    }
    if (isDone.present) {
      map['is_done'] = Variable<bool>(isDone.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (syncUuid.present) {
      map['sync_uuid'] = Variable<String>(syncUuid.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (syncDirty.present) {
      map['sync_dirty'] = Variable<bool>(syncDirty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimelineItemsCompanion(')
          ..write('id: $id, ')
          ..write('time: $time, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('colorValue: $colorValue, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('isDone: $isDone, ')
          ..write('action: $action, ')
          ..write('date: $date, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, Transaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconCodePointMeta = const VerificationMeta(
    'iconCodePoint',
  );
  @override
  late final GeneratedColumn<int> iconCodePoint = GeneratedColumn<int>(
    'icon_code_point',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('expense'),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receiptAttachmentUuidMeta =
      const VerificationMeta('receiptAttachmentUuid');
  @override
  late final GeneratedColumn<String> receiptAttachmentUuid =
      GeneratedColumn<String>(
        'receipt_attachment_uuid',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _syncUuidMeta = const VerificationMeta(
    'syncUuid',
  );
  @override
  late final GeneratedColumn<String> syncUuid = GeneratedColumn<String>(
    'sync_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncDirtyMeta = const VerificationMeta(
    'syncDirty',
  );
  @override
  late final GeneratedColumn<bool> syncDirty = GeneratedColumn<bool>(
    'sync_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sync_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    category,
    amount,
    mode,
    iconCodePoint,
    date,
    type,
    note,
    accountId,
    receiptAttachmentUuid,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Transaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('icon_code_point')) {
      context.handle(
        _iconCodePointMeta,
        iconCodePoint.isAcceptableOrUnknown(
          data['icon_code_point']!,
          _iconCodePointMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_iconCodePointMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    }
    if (data.containsKey('receipt_attachment_uuid')) {
      context.handle(
        _receiptAttachmentUuidMeta,
        receiptAttachmentUuid.isAcceptableOrUnknown(
          data['receipt_attachment_uuid']!,
          _receiptAttachmentUuidMeta,
        ),
      );
    }
    if (data.containsKey('sync_uuid')) {
      context.handle(
        _syncUuidMeta,
        syncUuid.isAcceptableOrUnknown(data['sync_uuid']!, _syncUuidMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('sync_dirty')) {
      context.handle(
        _syncDirtyMeta,
        syncDirty.isAcceptableOrUnknown(data['sync_dirty']!, _syncDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      iconCodePoint: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}icon_code_point'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      ),
      receiptAttachmentUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_attachment_uuid'],
      ),
      syncUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_uuid'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      syncDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sync_dirty'],
      )!,
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class Transaction extends DataClass implements Insertable<Transaction> {
  final int id;
  final String title;
  final String category;
  final double amount;
  final String mode;
  final int iconCodePoint;
  final String date;
  final String type;
  final String? note;
  final int? accountId;
  final String? receiptAttachmentUuid;
  final String? syncUuid;
  final int updatedAtMs;
  final int? deletedAtMs;
  final bool syncDirty;
  const Transaction({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.mode,
    required this.iconCodePoint,
    required this.date,
    required this.type,
    this.note,
    this.accountId,
    this.receiptAttachmentUuid,
    this.syncUuid,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['category'] = Variable<String>(category);
    map['amount'] = Variable<double>(amount);
    map['mode'] = Variable<String>(mode);
    map['icon_code_point'] = Variable<int>(iconCodePoint);
    map['date'] = Variable<String>(date);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<int>(accountId);
    }
    if (!nullToAbsent || receiptAttachmentUuid != null) {
      map['receipt_attachment_uuid'] = Variable<String>(receiptAttachmentUuid);
    }
    if (!nullToAbsent || syncUuid != null) {
      map['sync_uuid'] = Variable<String>(syncUuid);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['sync_dirty'] = Variable<bool>(syncDirty);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      title: Value(title),
      category: Value(category),
      amount: Value(amount),
      mode: Value(mode),
      iconCodePoint: Value(iconCodePoint),
      date: Value(date),
      type: Value(type),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      receiptAttachmentUuid: receiptAttachmentUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptAttachmentUuid),
      syncUuid: syncUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(syncUuid),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      syncDirty: Value(syncDirty),
    );
  }

  factory Transaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transaction(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      category: serializer.fromJson<String>(json['category']),
      amount: serializer.fromJson<double>(json['amount']),
      mode: serializer.fromJson<String>(json['mode']),
      iconCodePoint: serializer.fromJson<int>(json['iconCodePoint']),
      date: serializer.fromJson<String>(json['date']),
      type: serializer.fromJson<String>(json['type']),
      note: serializer.fromJson<String?>(json['note']),
      accountId: serializer.fromJson<int?>(json['accountId']),
      receiptAttachmentUuid: serializer.fromJson<String?>(
        json['receiptAttachmentUuid'],
      ),
      syncUuid: serializer.fromJson<String?>(json['syncUuid']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      syncDirty: serializer.fromJson<bool>(json['syncDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'category': serializer.toJson<String>(category),
      'amount': serializer.toJson<double>(amount),
      'mode': serializer.toJson<String>(mode),
      'iconCodePoint': serializer.toJson<int>(iconCodePoint),
      'date': serializer.toJson<String>(date),
      'type': serializer.toJson<String>(type),
      'note': serializer.toJson<String?>(note),
      'accountId': serializer.toJson<int?>(accountId),
      'receiptAttachmentUuid': serializer.toJson<String?>(
        receiptAttachmentUuid,
      ),
      'syncUuid': serializer.toJson<String?>(syncUuid),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'syncDirty': serializer.toJson<bool>(syncDirty),
    };
  }

  Transaction copyWith({
    int? id,
    String? title,
    String? category,
    double? amount,
    String? mode,
    int? iconCodePoint,
    String? date,
    String? type,
    Value<String?> note = const Value.absent(),
    Value<int?> accountId = const Value.absent(),
    Value<String?> receiptAttachmentUuid = const Value.absent(),
    Value<String?> syncUuid = const Value.absent(),
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    bool? syncDirty,
  }) => Transaction(
    id: id ?? this.id,
    title: title ?? this.title,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    mode: mode ?? this.mode,
    iconCodePoint: iconCodePoint ?? this.iconCodePoint,
    date: date ?? this.date,
    type: type ?? this.type,
    note: note.present ? note.value : this.note,
    accountId: accountId.present ? accountId.value : this.accountId,
    receiptAttachmentUuid: receiptAttachmentUuid.present
        ? receiptAttachmentUuid.value
        : this.receiptAttachmentUuid,
    syncUuid: syncUuid.present ? syncUuid.value : this.syncUuid,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    syncDirty: syncDirty ?? this.syncDirty,
  );
  Transaction copyWithCompanion(TransactionsCompanion data) {
    return Transaction(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      category: data.category.present ? data.category.value : this.category,
      amount: data.amount.present ? data.amount.value : this.amount,
      mode: data.mode.present ? data.mode.value : this.mode,
      iconCodePoint: data.iconCodePoint.present
          ? data.iconCodePoint.value
          : this.iconCodePoint,
      date: data.date.present ? data.date.value : this.date,
      type: data.type.present ? data.type.value : this.type,
      note: data.note.present ? data.note.value : this.note,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      receiptAttachmentUuid: data.receiptAttachmentUuid.present
          ? data.receiptAttachmentUuid.value
          : this.receiptAttachmentUuid,
      syncUuid: data.syncUuid.present ? data.syncUuid.value : this.syncUuid,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      syncDirty: data.syncDirty.present ? data.syncDirty.value : this.syncDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transaction(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('mode: $mode, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('note: $note, ')
          ..write('accountId: $accountId, ')
          ..write('receiptAttachmentUuid: $receiptAttachmentUuid, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    category,
    amount,
    mode,
    iconCodePoint,
    date,
    type,
    note,
    accountId,
    receiptAttachmentUuid,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transaction &&
          other.id == this.id &&
          other.title == this.title &&
          other.category == this.category &&
          other.amount == this.amount &&
          other.mode == this.mode &&
          other.iconCodePoint == this.iconCodePoint &&
          other.date == this.date &&
          other.type == this.type &&
          other.note == this.note &&
          other.accountId == this.accountId &&
          other.receiptAttachmentUuid == this.receiptAttachmentUuid &&
          other.syncUuid == this.syncUuid &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.syncDirty == this.syncDirty);
}

class TransactionsCompanion extends UpdateCompanion<Transaction> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> category;
  final Value<double> amount;
  final Value<String> mode;
  final Value<int> iconCodePoint;
  final Value<String> date;
  final Value<String> type;
  final Value<String?> note;
  final Value<int?> accountId;
  final Value<String?> receiptAttachmentUuid;
  final Value<String?> syncUuid;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<bool> syncDirty;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.category = const Value.absent(),
    this.amount = const Value.absent(),
    this.mode = const Value.absent(),
    this.iconCodePoint = const Value.absent(),
    this.date = const Value.absent(),
    this.type = const Value.absent(),
    this.note = const Value.absent(),
    this.accountId = const Value.absent(),
    this.receiptAttachmentUuid = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  });
  TransactionsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String category,
    required double amount,
    required String mode,
    required int iconCodePoint,
    required String date,
    this.type = const Value.absent(),
    this.note = const Value.absent(),
    this.accountId = const Value.absent(),
    this.receiptAttachmentUuid = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  }) : title = Value(title),
       category = Value(category),
       amount = Value(amount),
       mode = Value(mode),
       iconCodePoint = Value(iconCodePoint),
       date = Value(date);
  static Insertable<Transaction> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? category,
    Expression<double>? amount,
    Expression<String>? mode,
    Expression<int>? iconCodePoint,
    Expression<String>? date,
    Expression<String>? type,
    Expression<String>? note,
    Expression<int>? accountId,
    Expression<String>? receiptAttachmentUuid,
    Expression<String>? syncUuid,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<bool>? syncDirty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (category != null) 'category': category,
      if (amount != null) 'amount': amount,
      if (mode != null) 'mode': mode,
      if (iconCodePoint != null) 'icon_code_point': iconCodePoint,
      if (date != null) 'date': date,
      if (type != null) 'type': type,
      if (note != null) 'note': note,
      if (accountId != null) 'account_id': accountId,
      if (receiptAttachmentUuid != null)
        'receipt_attachment_uuid': receiptAttachmentUuid,
      if (syncUuid != null) 'sync_uuid': syncUuid,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (syncDirty != null) 'sync_dirty': syncDirty,
    });
  }

  TransactionsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? category,
    Value<double>? amount,
    Value<String>? mode,
    Value<int>? iconCodePoint,
    Value<String>? date,
    Value<String>? type,
    Value<String?>? note,
    Value<int?>? accountId,
    Value<String?>? receiptAttachmentUuid,
    Value<String?>? syncUuid,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<bool>? syncDirty,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      mode: mode ?? this.mode,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      date: date ?? this.date,
      type: type ?? this.type,
      note: note ?? this.note,
      accountId: accountId ?? this.accountId,
      receiptAttachmentUuid:
          receiptAttachmentUuid ?? this.receiptAttachmentUuid,
      syncUuid: syncUuid ?? this.syncUuid,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      syncDirty: syncDirty ?? this.syncDirty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (iconCodePoint.present) {
      map['icon_code_point'] = Variable<int>(iconCodePoint.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (receiptAttachmentUuid.present) {
      map['receipt_attachment_uuid'] = Variable<String>(
        receiptAttachmentUuid.value,
      );
    }
    if (syncUuid.present) {
      map['sync_uuid'] = Variable<String>(syncUuid.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (syncDirty.present) {
      map['sync_dirty'] = Variable<bool>(syncDirty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('mode: $mode, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('note: $note, ')
          ..write('accountId: $accountId, ')
          ..write('receiptAttachmentUuid: $receiptAttachmentUuid, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }
}

class $BudgetSettingsTable extends BudgetSettings
    with TableInfo<$BudgetSettingsTable, BudgetSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _monthlyBudgetMeta = const VerificationMeta(
    'monthlyBudget',
  );
  @override
  late final GeneratedColumn<double> monthlyBudget = GeneratedColumn<double>(
    'monthly_budget',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(40000),
  );
  static const VerificationMeta _fixedBillsMeta = const VerificationMeta(
    'fixedBills',
  );
  @override
  late final GeneratedColumn<double> fixedBills = GeneratedColumn<double>(
    'fixed_bills',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(8000),
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('INR'),
  );
  static const VerificationMeta _budgetAlertsEnabledMeta =
      const VerificationMeta('budgetAlertsEnabled');
  @override
  late final GeneratedColumn<bool> budgetAlertsEnabled = GeneratedColumn<bool>(
    'budget_alerts_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("budget_alerts_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _moneyLockEnabledMeta = const VerificationMeta(
    'moneyLockEnabled',
  );
  @override
  late final GeneratedColumn<bool> moneyLockEnabled = GeneratedColumn<bool>(
    'money_lock_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("money_lock_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    monthlyBudget,
    fixedBills,
    currencyCode,
    budgetAlertsEnabled,
    moneyLockEnabled,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budget_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<BudgetSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('monthly_budget')) {
      context.handle(
        _monthlyBudgetMeta,
        monthlyBudget.isAcceptableOrUnknown(
          data['monthly_budget']!,
          _monthlyBudgetMeta,
        ),
      );
    }
    if (data.containsKey('fixed_bills')) {
      context.handle(
        _fixedBillsMeta,
        fixedBills.isAcceptableOrUnknown(data['fixed_bills']!, _fixedBillsMeta),
      );
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    }
    if (data.containsKey('budget_alerts_enabled')) {
      context.handle(
        _budgetAlertsEnabledMeta,
        budgetAlertsEnabled.isAcceptableOrUnknown(
          data['budget_alerts_enabled']!,
          _budgetAlertsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('money_lock_enabled')) {
      context.handle(
        _moneyLockEnabledMeta,
        moneyLockEnabled.isAcceptableOrUnknown(
          data['money_lock_enabled']!,
          _moneyLockEnabledMeta,
        ),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BudgetSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      monthlyBudget: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monthly_budget'],
      )!,
      fixedBills: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fixed_bills'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
      budgetAlertsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}budget_alerts_enabled'],
      )!,
      moneyLockEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}money_lock_enabled'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $BudgetSettingsTable createAlias(String alias) {
    return $BudgetSettingsTable(attachedDatabase, alias);
  }
}

class BudgetSetting extends DataClass implements Insertable<BudgetSetting> {
  final int id;
  final double monthlyBudget;
  final double fixedBills;
  final String currencyCode;
  final bool budgetAlertsEnabled;
  final bool moneyLockEnabled;
  final int updatedAtMs;
  const BudgetSetting({
    required this.id,
    required this.monthlyBudget,
    required this.fixedBills,
    required this.currencyCode,
    required this.budgetAlertsEnabled,
    required this.moneyLockEnabled,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['monthly_budget'] = Variable<double>(monthlyBudget);
    map['fixed_bills'] = Variable<double>(fixedBills);
    map['currency_code'] = Variable<String>(currencyCode);
    map['budget_alerts_enabled'] = Variable<bool>(budgetAlertsEnabled);
    map['money_lock_enabled'] = Variable<bool>(moneyLockEnabled);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  BudgetSettingsCompanion toCompanion(bool nullToAbsent) {
    return BudgetSettingsCompanion(
      id: Value(id),
      monthlyBudget: Value(monthlyBudget),
      fixedBills: Value(fixedBills),
      currencyCode: Value(currencyCode),
      budgetAlertsEnabled: Value(budgetAlertsEnabled),
      moneyLockEnabled: Value(moneyLockEnabled),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory BudgetSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetSetting(
      id: serializer.fromJson<int>(json['id']),
      monthlyBudget: serializer.fromJson<double>(json['monthlyBudget']),
      fixedBills: serializer.fromJson<double>(json['fixedBills']),
      currencyCode: serializer.fromJson<String>(json['currencyCode']),
      budgetAlertsEnabled: serializer.fromJson<bool>(
        json['budgetAlertsEnabled'],
      ),
      moneyLockEnabled: serializer.fromJson<bool>(json['moneyLockEnabled']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'monthlyBudget': serializer.toJson<double>(monthlyBudget),
      'fixedBills': serializer.toJson<double>(fixedBills),
      'currencyCode': serializer.toJson<String>(currencyCode),
      'budgetAlertsEnabled': serializer.toJson<bool>(budgetAlertsEnabled),
      'moneyLockEnabled': serializer.toJson<bool>(moneyLockEnabled),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  BudgetSetting copyWith({
    int? id,
    double? monthlyBudget,
    double? fixedBills,
    String? currencyCode,
    bool? budgetAlertsEnabled,
    bool? moneyLockEnabled,
    int? updatedAtMs,
  }) => BudgetSetting(
    id: id ?? this.id,
    monthlyBudget: monthlyBudget ?? this.monthlyBudget,
    fixedBills: fixedBills ?? this.fixedBills,
    currencyCode: currencyCode ?? this.currencyCode,
    budgetAlertsEnabled: budgetAlertsEnabled ?? this.budgetAlertsEnabled,
    moneyLockEnabled: moneyLockEnabled ?? this.moneyLockEnabled,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  BudgetSetting copyWithCompanion(BudgetSettingsCompanion data) {
    return BudgetSetting(
      id: data.id.present ? data.id.value : this.id,
      monthlyBudget: data.monthlyBudget.present
          ? data.monthlyBudget.value
          : this.monthlyBudget,
      fixedBills: data.fixedBills.present
          ? data.fixedBills.value
          : this.fixedBills,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      budgetAlertsEnabled: data.budgetAlertsEnabled.present
          ? data.budgetAlertsEnabled.value
          : this.budgetAlertsEnabled,
      moneyLockEnabled: data.moneyLockEnabled.present
          ? data.moneyLockEnabled.value
          : this.moneyLockEnabled,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetSetting(')
          ..write('id: $id, ')
          ..write('monthlyBudget: $monthlyBudget, ')
          ..write('fixedBills: $fixedBills, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('budgetAlertsEnabled: $budgetAlertsEnabled, ')
          ..write('moneyLockEnabled: $moneyLockEnabled, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    monthlyBudget,
    fixedBills,
    currencyCode,
    budgetAlertsEnabled,
    moneyLockEnabled,
    updatedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetSetting &&
          other.id == this.id &&
          other.monthlyBudget == this.monthlyBudget &&
          other.fixedBills == this.fixedBills &&
          other.currencyCode == this.currencyCode &&
          other.budgetAlertsEnabled == this.budgetAlertsEnabled &&
          other.moneyLockEnabled == this.moneyLockEnabled &&
          other.updatedAtMs == this.updatedAtMs);
}

class BudgetSettingsCompanion extends UpdateCompanion<BudgetSetting> {
  final Value<int> id;
  final Value<double> monthlyBudget;
  final Value<double> fixedBills;
  final Value<String> currencyCode;
  final Value<bool> budgetAlertsEnabled;
  final Value<bool> moneyLockEnabled;
  final Value<int> updatedAtMs;
  const BudgetSettingsCompanion({
    this.id = const Value.absent(),
    this.monthlyBudget = const Value.absent(),
    this.fixedBills = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.budgetAlertsEnabled = const Value.absent(),
    this.moneyLockEnabled = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
  });
  BudgetSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.monthlyBudget = const Value.absent(),
    this.fixedBills = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.budgetAlertsEnabled = const Value.absent(),
    this.moneyLockEnabled = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
  });
  static Insertable<BudgetSetting> custom({
    Expression<int>? id,
    Expression<double>? monthlyBudget,
    Expression<double>? fixedBills,
    Expression<String>? currencyCode,
    Expression<bool>? budgetAlertsEnabled,
    Expression<bool>? moneyLockEnabled,
    Expression<int>? updatedAtMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthlyBudget != null) 'monthly_budget': monthlyBudget,
      if (fixedBills != null) 'fixed_bills': fixedBills,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (budgetAlertsEnabled != null)
        'budget_alerts_enabled': budgetAlertsEnabled,
      if (moneyLockEnabled != null) 'money_lock_enabled': moneyLockEnabled,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
    });
  }

  BudgetSettingsCompanion copyWith({
    Value<int>? id,
    Value<double>? monthlyBudget,
    Value<double>? fixedBills,
    Value<String>? currencyCode,
    Value<bool>? budgetAlertsEnabled,
    Value<bool>? moneyLockEnabled,
    Value<int>? updatedAtMs,
  }) {
    return BudgetSettingsCompanion(
      id: id ?? this.id,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      fixedBills: fixedBills ?? this.fixedBills,
      currencyCode: currencyCode ?? this.currencyCode,
      budgetAlertsEnabled: budgetAlertsEnabled ?? this.budgetAlertsEnabled,
      moneyLockEnabled: moneyLockEnabled ?? this.moneyLockEnabled,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (monthlyBudget.present) {
      map['monthly_budget'] = Variable<double>(monthlyBudget.value);
    }
    if (fixedBills.present) {
      map['fixed_bills'] = Variable<double>(fixedBills.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (budgetAlertsEnabled.present) {
      map['budget_alerts_enabled'] = Variable<bool>(budgetAlertsEnabled.value);
    }
    if (moneyLockEnabled.present) {
      map['money_lock_enabled'] = Variable<bool>(moneyLockEnabled.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetSettingsCompanion(')
          ..write('id: $id, ')
          ..write('monthlyBudget: $monthlyBudget, ')
          ..write('fixedBills: $fixedBills, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('budgetAlertsEnabled: $budgetAlertsEnabled, ')
          ..write('moneyLockEnabled: $moneyLockEnabled, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }
}

class $SubscriptionsTable extends Subscriptions
    with TableInfo<$SubscriptionsTable, Subscription> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubscriptionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _renewalDateMeta = const VerificationMeta(
    'renewalDate',
  );
  @override
  late final GeneratedColumn<String> renewalDate = GeneratedColumn<String>(
    'renewal_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _autoKillEnabledMeta = const VerificationMeta(
    'autoKillEnabled',
  );
  @override
  late final GeneratedColumn<bool> autoKillEnabled = GeneratedColumn<bool>(
    'auto_kill_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_kill_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _iconCodePointMeta = const VerificationMeta(
    'iconCodePoint',
  );
  @override
  late final GeneratedColumn<int> iconCodePoint = GeneratedColumn<int>(
    'icon_code_point',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncUuidMeta = const VerificationMeta(
    'syncUuid',
  );
  @override
  late final GeneratedColumn<String> syncUuid = GeneratedColumn<String>(
    'sync_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncDirtyMeta = const VerificationMeta(
    'syncDirty',
  );
  @override
  late final GeneratedColumn<bool> syncDirty = GeneratedColumn<bool>(
    'sync_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sync_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    amount,
    renewalDate,
    autoKillEnabled,
    iconCodePoint,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subscriptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Subscription> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('renewal_date')) {
      context.handle(
        _renewalDateMeta,
        renewalDate.isAcceptableOrUnknown(
          data['renewal_date']!,
          _renewalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_renewalDateMeta);
    }
    if (data.containsKey('auto_kill_enabled')) {
      context.handle(
        _autoKillEnabledMeta,
        autoKillEnabled.isAcceptableOrUnknown(
          data['auto_kill_enabled']!,
          _autoKillEnabledMeta,
        ),
      );
    }
    if (data.containsKey('icon_code_point')) {
      context.handle(
        _iconCodePointMeta,
        iconCodePoint.isAcceptableOrUnknown(
          data['icon_code_point']!,
          _iconCodePointMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_iconCodePointMeta);
    }
    if (data.containsKey('sync_uuid')) {
      context.handle(
        _syncUuidMeta,
        syncUuid.isAcceptableOrUnknown(data['sync_uuid']!, _syncUuidMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('sync_dirty')) {
      context.handle(
        _syncDirtyMeta,
        syncDirty.isAcceptableOrUnknown(data['sync_dirty']!, _syncDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Subscription map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Subscription(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      renewalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}renewal_date'],
      )!,
      autoKillEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_kill_enabled'],
      )!,
      iconCodePoint: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}icon_code_point'],
      )!,
      syncUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_uuid'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      syncDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sync_dirty'],
      )!,
    );
  }

  @override
  $SubscriptionsTable createAlias(String alias) {
    return $SubscriptionsTable(attachedDatabase, alias);
  }
}

class Subscription extends DataClass implements Insertable<Subscription> {
  final int id;
  final String name;
  final double amount;
  final String renewalDate;
  final bool autoKillEnabled;
  final int iconCodePoint;
  final String? syncUuid;
  final int updatedAtMs;
  final int? deletedAtMs;
  final bool syncDirty;
  const Subscription({
    required this.id,
    required this.name,
    required this.amount,
    required this.renewalDate,
    required this.autoKillEnabled,
    required this.iconCodePoint,
    this.syncUuid,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['amount'] = Variable<double>(amount);
    map['renewal_date'] = Variable<String>(renewalDate);
    map['auto_kill_enabled'] = Variable<bool>(autoKillEnabled);
    map['icon_code_point'] = Variable<int>(iconCodePoint);
    if (!nullToAbsent || syncUuid != null) {
      map['sync_uuid'] = Variable<String>(syncUuid);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['sync_dirty'] = Variable<bool>(syncDirty);
    return map;
  }

  SubscriptionsCompanion toCompanion(bool nullToAbsent) {
    return SubscriptionsCompanion(
      id: Value(id),
      name: Value(name),
      amount: Value(amount),
      renewalDate: Value(renewalDate),
      autoKillEnabled: Value(autoKillEnabled),
      iconCodePoint: Value(iconCodePoint),
      syncUuid: syncUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(syncUuid),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      syncDirty: Value(syncDirty),
    );
  }

  factory Subscription.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Subscription(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      amount: serializer.fromJson<double>(json['amount']),
      renewalDate: serializer.fromJson<String>(json['renewalDate']),
      autoKillEnabled: serializer.fromJson<bool>(json['autoKillEnabled']),
      iconCodePoint: serializer.fromJson<int>(json['iconCodePoint']),
      syncUuid: serializer.fromJson<String?>(json['syncUuid']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      syncDirty: serializer.fromJson<bool>(json['syncDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'amount': serializer.toJson<double>(amount),
      'renewalDate': serializer.toJson<String>(renewalDate),
      'autoKillEnabled': serializer.toJson<bool>(autoKillEnabled),
      'iconCodePoint': serializer.toJson<int>(iconCodePoint),
      'syncUuid': serializer.toJson<String?>(syncUuid),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'syncDirty': serializer.toJson<bool>(syncDirty),
    };
  }

  Subscription copyWith({
    int? id,
    String? name,
    double? amount,
    String? renewalDate,
    bool? autoKillEnabled,
    int? iconCodePoint,
    Value<String?> syncUuid = const Value.absent(),
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    bool? syncDirty,
  }) => Subscription(
    id: id ?? this.id,
    name: name ?? this.name,
    amount: amount ?? this.amount,
    renewalDate: renewalDate ?? this.renewalDate,
    autoKillEnabled: autoKillEnabled ?? this.autoKillEnabled,
    iconCodePoint: iconCodePoint ?? this.iconCodePoint,
    syncUuid: syncUuid.present ? syncUuid.value : this.syncUuid,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    syncDirty: syncDirty ?? this.syncDirty,
  );
  Subscription copyWithCompanion(SubscriptionsCompanion data) {
    return Subscription(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      amount: data.amount.present ? data.amount.value : this.amount,
      renewalDate: data.renewalDate.present
          ? data.renewalDate.value
          : this.renewalDate,
      autoKillEnabled: data.autoKillEnabled.present
          ? data.autoKillEnabled.value
          : this.autoKillEnabled,
      iconCodePoint: data.iconCodePoint.present
          ? data.iconCodePoint.value
          : this.iconCodePoint,
      syncUuid: data.syncUuid.present ? data.syncUuid.value : this.syncUuid,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      syncDirty: data.syncDirty.present ? data.syncDirty.value : this.syncDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Subscription(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('renewalDate: $renewalDate, ')
          ..write('autoKillEnabled: $autoKillEnabled, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    amount,
    renewalDate,
    autoKillEnabled,
    iconCodePoint,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Subscription &&
          other.id == this.id &&
          other.name == this.name &&
          other.amount == this.amount &&
          other.renewalDate == this.renewalDate &&
          other.autoKillEnabled == this.autoKillEnabled &&
          other.iconCodePoint == this.iconCodePoint &&
          other.syncUuid == this.syncUuid &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.syncDirty == this.syncDirty);
}

class SubscriptionsCompanion extends UpdateCompanion<Subscription> {
  final Value<int> id;
  final Value<String> name;
  final Value<double> amount;
  final Value<String> renewalDate;
  final Value<bool> autoKillEnabled;
  final Value<int> iconCodePoint;
  final Value<String?> syncUuid;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<bool> syncDirty;
  const SubscriptionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.amount = const Value.absent(),
    this.renewalDate = const Value.absent(),
    this.autoKillEnabled = const Value.absent(),
    this.iconCodePoint = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  });
  SubscriptionsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required double amount,
    required String renewalDate,
    this.autoKillEnabled = const Value.absent(),
    required int iconCodePoint,
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  }) : name = Value(name),
       amount = Value(amount),
       renewalDate = Value(renewalDate),
       iconCodePoint = Value(iconCodePoint);
  static Insertable<Subscription> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<double>? amount,
    Expression<String>? renewalDate,
    Expression<bool>? autoKillEnabled,
    Expression<int>? iconCodePoint,
    Expression<String>? syncUuid,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<bool>? syncDirty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (amount != null) 'amount': amount,
      if (renewalDate != null) 'renewal_date': renewalDate,
      if (autoKillEnabled != null) 'auto_kill_enabled': autoKillEnabled,
      if (iconCodePoint != null) 'icon_code_point': iconCodePoint,
      if (syncUuid != null) 'sync_uuid': syncUuid,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (syncDirty != null) 'sync_dirty': syncDirty,
    });
  }

  SubscriptionsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<double>? amount,
    Value<String>? renewalDate,
    Value<bool>? autoKillEnabled,
    Value<int>? iconCodePoint,
    Value<String?>? syncUuid,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<bool>? syncDirty,
  }) {
    return SubscriptionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      renewalDate: renewalDate ?? this.renewalDate,
      autoKillEnabled: autoKillEnabled ?? this.autoKillEnabled,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      syncUuid: syncUuid ?? this.syncUuid,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      syncDirty: syncDirty ?? this.syncDirty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (renewalDate.present) {
      map['renewal_date'] = Variable<String>(renewalDate.value);
    }
    if (autoKillEnabled.present) {
      map['auto_kill_enabled'] = Variable<bool>(autoKillEnabled.value);
    }
    if (iconCodePoint.present) {
      map['icon_code_point'] = Variable<int>(iconCodePoint.value);
    }
    if (syncUuid.present) {
      map['sync_uuid'] = Variable<String>(syncUuid.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (syncDirty.present) {
      map['sync_dirty'] = Variable<bool>(syncDirty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('renewalDate: $renewalDate, ')
          ..write('autoKillEnabled: $autoKillEnabled, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }
}

class $IouEntriesTable extends IouEntries
    with TableInfo<$IouEntriesTable, IouEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IouEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _personMeta = const VerificationMeta('person');
  @override
  late final GeneratedColumn<String> person = GeneratedColumn<String>(
    'person',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isSettledMeta = const VerificationMeta(
    'isSettled',
  );
  @override
  late final GeneratedColumn<bool> isSettled = GeneratedColumn<bool>(
    'is_settled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_settled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _syncUuidMeta = const VerificationMeta(
    'syncUuid',
  );
  @override
  late final GeneratedColumn<String> syncUuid = GeneratedColumn<String>(
    'sync_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncDirtyMeta = const VerificationMeta(
    'syncDirty',
  );
  @override
  late final GeneratedColumn<bool> syncDirty = GeneratedColumn<bool>(
    'sync_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sync_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    person,
    amount,
    type,
    note,
    date,
    isSettled,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'iou_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<IouEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('person')) {
      context.handle(
        _personMeta,
        person.isAcceptableOrUnknown(data['person']!, _personMeta),
      );
    } else if (isInserting) {
      context.missing(_personMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('is_settled')) {
      context.handle(
        _isSettledMeta,
        isSettled.isAcceptableOrUnknown(data['is_settled']!, _isSettledMeta),
      );
    }
    if (data.containsKey('sync_uuid')) {
      context.handle(
        _syncUuidMeta,
        syncUuid.isAcceptableOrUnknown(data['sync_uuid']!, _syncUuidMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('sync_dirty')) {
      context.handle(
        _syncDirtyMeta,
        syncDirty.isAcceptableOrUnknown(data['sync_dirty']!, _syncDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IouEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IouEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      person: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      isSettled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_settled'],
      )!,
      syncUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_uuid'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      syncDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sync_dirty'],
      )!,
    );
  }

  @override
  $IouEntriesTable createAlias(String alias) {
    return $IouEntriesTable(attachedDatabase, alias);
  }
}

class IouEntry extends DataClass implements Insertable<IouEntry> {
  final int id;
  final String person;
  final double amount;
  final String type;
  final String note;
  final String date;
  final bool isSettled;
  final String? syncUuid;
  final int updatedAtMs;
  final int? deletedAtMs;
  final bool syncDirty;
  const IouEntry({
    required this.id,
    required this.person,
    required this.amount,
    required this.type,
    required this.note,
    required this.date,
    required this.isSettled,
    this.syncUuid,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['person'] = Variable<String>(person);
    map['amount'] = Variable<double>(amount);
    map['type'] = Variable<String>(type);
    map['note'] = Variable<String>(note);
    map['date'] = Variable<String>(date);
    map['is_settled'] = Variable<bool>(isSettled);
    if (!nullToAbsent || syncUuid != null) {
      map['sync_uuid'] = Variable<String>(syncUuid);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['sync_dirty'] = Variable<bool>(syncDirty);
    return map;
  }

  IouEntriesCompanion toCompanion(bool nullToAbsent) {
    return IouEntriesCompanion(
      id: Value(id),
      person: Value(person),
      amount: Value(amount),
      type: Value(type),
      note: Value(note),
      date: Value(date),
      isSettled: Value(isSettled),
      syncUuid: syncUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(syncUuid),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      syncDirty: Value(syncDirty),
    );
  }

  factory IouEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IouEntry(
      id: serializer.fromJson<int>(json['id']),
      person: serializer.fromJson<String>(json['person']),
      amount: serializer.fromJson<double>(json['amount']),
      type: serializer.fromJson<String>(json['type']),
      note: serializer.fromJson<String>(json['note']),
      date: serializer.fromJson<String>(json['date']),
      isSettled: serializer.fromJson<bool>(json['isSettled']),
      syncUuid: serializer.fromJson<String?>(json['syncUuid']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      syncDirty: serializer.fromJson<bool>(json['syncDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'person': serializer.toJson<String>(person),
      'amount': serializer.toJson<double>(amount),
      'type': serializer.toJson<String>(type),
      'note': serializer.toJson<String>(note),
      'date': serializer.toJson<String>(date),
      'isSettled': serializer.toJson<bool>(isSettled),
      'syncUuid': serializer.toJson<String?>(syncUuid),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'syncDirty': serializer.toJson<bool>(syncDirty),
    };
  }

  IouEntry copyWith({
    int? id,
    String? person,
    double? amount,
    String? type,
    String? note,
    String? date,
    bool? isSettled,
    Value<String?> syncUuid = const Value.absent(),
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    bool? syncDirty,
  }) => IouEntry(
    id: id ?? this.id,
    person: person ?? this.person,
    amount: amount ?? this.amount,
    type: type ?? this.type,
    note: note ?? this.note,
    date: date ?? this.date,
    isSettled: isSettled ?? this.isSettled,
    syncUuid: syncUuid.present ? syncUuid.value : this.syncUuid,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    syncDirty: syncDirty ?? this.syncDirty,
  );
  IouEntry copyWithCompanion(IouEntriesCompanion data) {
    return IouEntry(
      id: data.id.present ? data.id.value : this.id,
      person: data.person.present ? data.person.value : this.person,
      amount: data.amount.present ? data.amount.value : this.amount,
      type: data.type.present ? data.type.value : this.type,
      note: data.note.present ? data.note.value : this.note,
      date: data.date.present ? data.date.value : this.date,
      isSettled: data.isSettled.present ? data.isSettled.value : this.isSettled,
      syncUuid: data.syncUuid.present ? data.syncUuid.value : this.syncUuid,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      syncDirty: data.syncDirty.present ? data.syncDirty.value : this.syncDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IouEntry(')
          ..write('id: $id, ')
          ..write('person: $person, ')
          ..write('amount: $amount, ')
          ..write('type: $type, ')
          ..write('note: $note, ')
          ..write('date: $date, ')
          ..write('isSettled: $isSettled, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    person,
    amount,
    type,
    note,
    date,
    isSettled,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IouEntry &&
          other.id == this.id &&
          other.person == this.person &&
          other.amount == this.amount &&
          other.type == this.type &&
          other.note == this.note &&
          other.date == this.date &&
          other.isSettled == this.isSettled &&
          other.syncUuid == this.syncUuid &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.syncDirty == this.syncDirty);
}

class IouEntriesCompanion extends UpdateCompanion<IouEntry> {
  final Value<int> id;
  final Value<String> person;
  final Value<double> amount;
  final Value<String> type;
  final Value<String> note;
  final Value<String> date;
  final Value<bool> isSettled;
  final Value<String?> syncUuid;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<bool> syncDirty;
  const IouEntriesCompanion({
    this.id = const Value.absent(),
    this.person = const Value.absent(),
    this.amount = const Value.absent(),
    this.type = const Value.absent(),
    this.note = const Value.absent(),
    this.date = const Value.absent(),
    this.isSettled = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  });
  IouEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String person,
    required double amount,
    required String type,
    required String note,
    required String date,
    this.isSettled = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  }) : person = Value(person),
       amount = Value(amount),
       type = Value(type),
       note = Value(note),
       date = Value(date);
  static Insertable<IouEntry> custom({
    Expression<int>? id,
    Expression<String>? person,
    Expression<double>? amount,
    Expression<String>? type,
    Expression<String>? note,
    Expression<String>? date,
    Expression<bool>? isSettled,
    Expression<String>? syncUuid,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<bool>? syncDirty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (person != null) 'person': person,
      if (amount != null) 'amount': amount,
      if (type != null) 'type': type,
      if (note != null) 'note': note,
      if (date != null) 'date': date,
      if (isSettled != null) 'is_settled': isSettled,
      if (syncUuid != null) 'sync_uuid': syncUuid,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (syncDirty != null) 'sync_dirty': syncDirty,
    });
  }

  IouEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? person,
    Value<double>? amount,
    Value<String>? type,
    Value<String>? note,
    Value<String>? date,
    Value<bool>? isSettled,
    Value<String?>? syncUuid,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<bool>? syncDirty,
  }) {
    return IouEntriesCompanion(
      id: id ?? this.id,
      person: person ?? this.person,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      note: note ?? this.note,
      date: date ?? this.date,
      isSettled: isSettled ?? this.isSettled,
      syncUuid: syncUuid ?? this.syncUuid,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      syncDirty: syncDirty ?? this.syncDirty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (person.present) {
      map['person'] = Variable<String>(person.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (isSettled.present) {
      map['is_settled'] = Variable<bool>(isSettled.value);
    }
    if (syncUuid.present) {
      map['sync_uuid'] = Variable<String>(syncUuid.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (syncDirty.present) {
      map['sync_dirty'] = Variable<bool>(syncDirty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IouEntriesCompanion(')
          ..write('id: $id, ')
          ..write('person: $person, ')
          ..write('amount: $amount, ')
          ..write('type: $type, ')
          ..write('note: $note, ')
          ..write('date: $date, ')
          ..write('isSettled: $isSettled, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }
}

class $NotesTable extends Notes with TableInfo<$NotesTable, Note> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorValueMeta = const VerificationMeta(
    'colorValue',
  );
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _audioPathMeta = const VerificationMeta(
    'audioPath',
  );
  @override
  late final GeneratedColumn<String> audioPath = GeneratedColumn<String>(
    'audio_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkedEntityRefMeta = const VerificationMeta(
    'linkedEntityRef',
  );
  @override
  late final GeneratedColumn<String> linkedEntityRef = GeneratedColumn<String>(
    'linked_entity_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncUuidMeta = const VerificationMeta(
    'syncUuid',
  );
  @override
  late final GeneratedColumn<String> syncUuid = GeneratedColumn<String>(
    'sync_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncDirtyMeta = const VerificationMeta(
    'syncDirty',
  );
  @override
  late final GeneratedColumn<bool> syncDirty = GeneratedColumn<bool>(
    'sync_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sync_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    content,
    colorValue,
    isPinned,
    tags,
    createdAt,
    updatedAt,
    audioPath,
    linkedEntityRef,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Note> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('color_value')) {
      context.handle(
        _colorValueMeta,
        colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta),
      );
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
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
    if (data.containsKey('audio_path')) {
      context.handle(
        _audioPathMeta,
        audioPath.isAcceptableOrUnknown(data['audio_path']!, _audioPathMeta),
      );
    }
    if (data.containsKey('linked_entity_ref')) {
      context.handle(
        _linkedEntityRefMeta,
        linkedEntityRef.isAcceptableOrUnknown(
          data['linked_entity_ref']!,
          _linkedEntityRefMeta,
        ),
      );
    }
    if (data.containsKey('sync_uuid')) {
      context.handle(
        _syncUuidMeta,
        syncUuid.isAcceptableOrUnknown(data['sync_uuid']!, _syncUuidMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('sync_dirty')) {
      context.handle(
        _syncDirtyMeta,
        syncDirty.isAcceptableOrUnknown(data['sync_dirty']!, _syncDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Note map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Note(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      colorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_value'],
      )!,
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      audioPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_path'],
      ),
      linkedEntityRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_entity_ref'],
      ),
      syncUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_uuid'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      syncDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sync_dirty'],
      )!,
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }
}

class Note extends DataClass implements Insertable<Note> {
  final int id;
  final String title;
  final String content;
  final int colorValue;
  final bool isPinned;
  final String tags;
  final String createdAt;
  final String updatedAt;
  final String? audioPath;
  final String? linkedEntityRef;
  final String? syncUuid;
  final int updatedAtMs;
  final int? deletedAtMs;
  final bool syncDirty;
  const Note({
    required this.id,
    required this.title,
    required this.content,
    required this.colorValue,
    required this.isPinned,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    this.audioPath,
    this.linkedEntityRef,
    this.syncUuid,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['color_value'] = Variable<int>(colorValue);
    map['is_pinned'] = Variable<bool>(isPinned);
    map['tags'] = Variable<String>(tags);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || audioPath != null) {
      map['audio_path'] = Variable<String>(audioPath);
    }
    if (!nullToAbsent || linkedEntityRef != null) {
      map['linked_entity_ref'] = Variable<String>(linkedEntityRef);
    }
    if (!nullToAbsent || syncUuid != null) {
      map['sync_uuid'] = Variable<String>(syncUuid);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['sync_dirty'] = Variable<bool>(syncDirty);
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      id: Value(id),
      title: Value(title),
      content: Value(content),
      colorValue: Value(colorValue),
      isPinned: Value(isPinned),
      tags: Value(tags),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      audioPath: audioPath == null && nullToAbsent
          ? const Value.absent()
          : Value(audioPath),
      linkedEntityRef: linkedEntityRef == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedEntityRef),
      syncUuid: syncUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(syncUuid),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      syncDirty: Value(syncDirty),
    );
  }

  factory Note.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Note(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      tags: serializer.fromJson<String>(json['tags']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      audioPath: serializer.fromJson<String?>(json['audioPath']),
      linkedEntityRef: serializer.fromJson<String?>(json['linkedEntityRef']),
      syncUuid: serializer.fromJson<String?>(json['syncUuid']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      syncDirty: serializer.fromJson<bool>(json['syncDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'colorValue': serializer.toJson<int>(colorValue),
      'isPinned': serializer.toJson<bool>(isPinned),
      'tags': serializer.toJson<String>(tags),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'audioPath': serializer.toJson<String?>(audioPath),
      'linkedEntityRef': serializer.toJson<String?>(linkedEntityRef),
      'syncUuid': serializer.toJson<String?>(syncUuid),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'syncDirty': serializer.toJson<bool>(syncDirty),
    };
  }

  Note copyWith({
    int? id,
    String? title,
    String? content,
    int? colorValue,
    bool? isPinned,
    String? tags,
    String? createdAt,
    String? updatedAt,
    Value<String?> audioPath = const Value.absent(),
    Value<String?> linkedEntityRef = const Value.absent(),
    Value<String?> syncUuid = const Value.absent(),
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    bool? syncDirty,
  }) => Note(
    id: id ?? this.id,
    title: title ?? this.title,
    content: content ?? this.content,
    colorValue: colorValue ?? this.colorValue,
    isPinned: isPinned ?? this.isPinned,
    tags: tags ?? this.tags,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    audioPath: audioPath.present ? audioPath.value : this.audioPath,
    linkedEntityRef: linkedEntityRef.present
        ? linkedEntityRef.value
        : this.linkedEntityRef,
    syncUuid: syncUuid.present ? syncUuid.value : this.syncUuid,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    syncDirty: syncDirty ?? this.syncDirty,
  );
  Note copyWithCompanion(NotesCompanion data) {
    return Note(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      colorValue: data.colorValue.present
          ? data.colorValue.value
          : this.colorValue,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      tags: data.tags.present ? data.tags.value : this.tags,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      audioPath: data.audioPath.present ? data.audioPath.value : this.audioPath,
      linkedEntityRef: data.linkedEntityRef.present
          ? data.linkedEntityRef.value
          : this.linkedEntityRef,
      syncUuid: data.syncUuid.present ? data.syncUuid.value : this.syncUuid,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      syncDirty: data.syncDirty.present ? data.syncDirty.value : this.syncDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Note(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('colorValue: $colorValue, ')
          ..write('isPinned: $isPinned, ')
          ..write('tags: $tags, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('audioPath: $audioPath, ')
          ..write('linkedEntityRef: $linkedEntityRef, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    content,
    colorValue,
    isPinned,
    tags,
    createdAt,
    updatedAt,
    audioPath,
    linkedEntityRef,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Note &&
          other.id == this.id &&
          other.title == this.title &&
          other.content == this.content &&
          other.colorValue == this.colorValue &&
          other.isPinned == this.isPinned &&
          other.tags == this.tags &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.audioPath == this.audioPath &&
          other.linkedEntityRef == this.linkedEntityRef &&
          other.syncUuid == this.syncUuid &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.syncDirty == this.syncDirty);
}

class NotesCompanion extends UpdateCompanion<Note> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> content;
  final Value<int> colorValue;
  final Value<bool> isPinned;
  final Value<String> tags;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> audioPath;
  final Value<String?> linkedEntityRef;
  final Value<String?> syncUuid;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<bool> syncDirty;
  const NotesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.tags = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.linkedEntityRef = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  });
  NotesCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String content,
    required int colorValue,
    this.isPinned = const Value.absent(),
    this.tags = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.audioPath = const Value.absent(),
    this.linkedEntityRef = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  }) : title = Value(title),
       content = Value(content),
       colorValue = Value(colorValue),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Note> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? content,
    Expression<int>? colorValue,
    Expression<bool>? isPinned,
    Expression<String>? tags,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? audioPath,
    Expression<String>? linkedEntityRef,
    Expression<String>? syncUuid,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<bool>? syncDirty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (colorValue != null) 'color_value': colorValue,
      if (isPinned != null) 'is_pinned': isPinned,
      if (tags != null) 'tags': tags,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (audioPath != null) 'audio_path': audioPath,
      if (linkedEntityRef != null) 'linked_entity_ref': linkedEntityRef,
      if (syncUuid != null) 'sync_uuid': syncUuid,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (syncDirty != null) 'sync_dirty': syncDirty,
    });
  }

  NotesCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? content,
    Value<int>? colorValue,
    Value<bool>? isPinned,
    Value<String>? tags,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<String?>? audioPath,
    Value<String?>? linkedEntityRef,
    Value<String?>? syncUuid,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<bool>? syncDirty,
  }) {
    return NotesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      colorValue: colorValue ?? this.colorValue,
      isPinned: isPinned ?? this.isPinned,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      audioPath: audioPath ?? this.audioPath,
      linkedEntityRef: linkedEntityRef ?? this.linkedEntityRef,
      syncUuid: syncUuid ?? this.syncUuid,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      syncDirty: syncDirty ?? this.syncDirty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (audioPath.present) {
      map['audio_path'] = Variable<String>(audioPath.value);
    }
    if (linkedEntityRef.present) {
      map['linked_entity_ref'] = Variable<String>(linkedEntityRef.value);
    }
    if (syncUuid.present) {
      map['sync_uuid'] = Variable<String>(syncUuid.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (syncDirty.present) {
      map['sync_dirty'] = Variable<bool>(syncDirty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('colorValue: $colorValue, ')
          ..write('isPinned: $isPinned, ')
          ..write('tags: $tags, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('audioPath: $audioPath, ')
          ..write('linkedEntityRef: $linkedEntityRef, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }
}

class $PlannerItemsTable extends PlannerItems
    with TableInfo<$PlannerItemsTable, PlannerItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlannerItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<String> startTime = GeneratedColumn<String>(
    'start_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<String> endTime = GeneratedColumn<String>(
    'end_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorValueMeta = const VerificationMeta(
    'colorValue',
  );
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconCodePointMeta = const VerificationMeta(
    'iconCodePoint',
  );
  @override
  late final GeneratedColumn<int> iconCodePoint = GeneratedColumn<int>(
    'icon_code_point',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDoneMeta = const VerificationMeta('isDone');
  @override
  late final GeneratedColumn<bool> isDone = GeneratedColumn<bool>(
    'is_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _repeatTypeMeta = const VerificationMeta(
    'repeatType',
  );
  @override
  late final GeneratedColumn<String> repeatType = GeneratedColumn<String>(
    'repeat_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _repeatDaysMeta = const VerificationMeta(
    'repeatDays',
  );
  @override
  late final GeneratedColumn<String> repeatDays = GeneratedColumn<String>(
    'repeat_days',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('medium'),
  );
  static const VerificationMeta _reminderOffsetMinutesMeta =
      const VerificationMeta('reminderOffsetMinutes');
  @override
  late final GeneratedColumn<int> reminderOffsetMinutes = GeneratedColumn<int>(
    'reminder_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _checklistJsonMeta = const VerificationMeta(
    'checklistJson',
  );
  @override
  late final GeneratedColumn<String> checklistJson = GeneratedColumn<String>(
    'checklist_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _completedDatesMeta = const VerificationMeta(
    'completedDates',
  );
  @override
  late final GeneratedColumn<String> completedDates = GeneratedColumn<String>(
    'completed_dates',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _syncUuidMeta = const VerificationMeta(
    'syncUuid',
  );
  @override
  late final GeneratedColumn<String> syncUuid = GeneratedColumn<String>(
    'sync_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncDirtyMeta = const VerificationMeta(
    'syncDirty',
  );
  @override
  late final GeneratedColumn<bool> syncDirty = GeneratedColumn<bool>(
    'sync_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sync_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    date,
    startTime,
    endTime,
    category,
    colorValue,
    iconCodePoint,
    isDone,
    notes,
    repeatType,
    repeatDays,
    endDate,
    priority,
    reminderOffsetMinutes,
    checklistJson,
    completedDates,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'planner_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlannerItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('color_value')) {
      context.handle(
        _colorValueMeta,
        colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta),
      );
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('icon_code_point')) {
      context.handle(
        _iconCodePointMeta,
        iconCodePoint.isAcceptableOrUnknown(
          data['icon_code_point']!,
          _iconCodePointMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_iconCodePointMeta);
    }
    if (data.containsKey('is_done')) {
      context.handle(
        _isDoneMeta,
        isDone.isAcceptableOrUnknown(data['is_done']!, _isDoneMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('repeat_type')) {
      context.handle(
        _repeatTypeMeta,
        repeatType.isAcceptableOrUnknown(data['repeat_type']!, _repeatTypeMeta),
      );
    }
    if (data.containsKey('repeat_days')) {
      context.handle(
        _repeatDaysMeta,
        repeatDays.isAcceptableOrUnknown(data['repeat_days']!, _repeatDaysMeta),
      );
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('reminder_offset_minutes')) {
      context.handle(
        _reminderOffsetMinutesMeta,
        reminderOffsetMinutes.isAcceptableOrUnknown(
          data['reminder_offset_minutes']!,
          _reminderOffsetMinutesMeta,
        ),
      );
    }
    if (data.containsKey('checklist_json')) {
      context.handle(
        _checklistJsonMeta,
        checklistJson.isAcceptableOrUnknown(
          data['checklist_json']!,
          _checklistJsonMeta,
        ),
      );
    }
    if (data.containsKey('completed_dates')) {
      context.handle(
        _completedDatesMeta,
        completedDates.isAcceptableOrUnknown(
          data['completed_dates']!,
          _completedDatesMeta,
        ),
      );
    }
    if (data.containsKey('sync_uuid')) {
      context.handle(
        _syncUuidMeta,
        syncUuid.isAcceptableOrUnknown(data['sync_uuid']!, _syncUuidMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('sync_dirty')) {
      context.handle(
        _syncDirtyMeta,
        syncDirty.isAcceptableOrUnknown(data['sync_dirty']!, _syncDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlannerItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlannerItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_time'],
      ),
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_time'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      colorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_value'],
      )!,
      iconCodePoint: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}icon_code_point'],
      )!,
      isDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_done'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      repeatType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_type'],
      )!,
      repeatDays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_days'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      reminderOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_offset_minutes'],
      )!,
      checklistJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checklist_json'],
      )!,
      completedDates: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_dates'],
      )!,
      syncUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_uuid'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      syncDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sync_dirty'],
      )!,
    );
  }

  @override
  $PlannerItemsTable createAlias(String alias) {
    return $PlannerItemsTable(attachedDatabase, alias);
  }
}

class PlannerItem extends DataClass implements Insertable<PlannerItem> {
  final int id;
  final String title;
  final String date;
  final String? startTime;
  final String? endTime;
  final String category;
  final int colorValue;
  final int iconCodePoint;
  final bool isDone;
  final String notes;
  final String repeatType;
  final String repeatDays;
  final String? endDate;
  final String priority;
  final int reminderOffsetMinutes;
  final String checklistJson;
  final String completedDates;
  final String? syncUuid;
  final int updatedAtMs;
  final int? deletedAtMs;
  final bool syncDirty;
  const PlannerItem({
    required this.id,
    required this.title,
    required this.date,
    this.startTime,
    this.endTime,
    required this.category,
    required this.colorValue,
    required this.iconCodePoint,
    required this.isDone,
    required this.notes,
    required this.repeatType,
    required this.repeatDays,
    this.endDate,
    required this.priority,
    required this.reminderOffsetMinutes,
    required this.checklistJson,
    required this.completedDates,
    this.syncUuid,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || startTime != null) {
      map['start_time'] = Variable<String>(startTime);
    }
    if (!nullToAbsent || endTime != null) {
      map['end_time'] = Variable<String>(endTime);
    }
    map['category'] = Variable<String>(category);
    map['color_value'] = Variable<int>(colorValue);
    map['icon_code_point'] = Variable<int>(iconCodePoint);
    map['is_done'] = Variable<bool>(isDone);
    map['notes'] = Variable<String>(notes);
    map['repeat_type'] = Variable<String>(repeatType);
    map['repeat_days'] = Variable<String>(repeatDays);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    map['priority'] = Variable<String>(priority);
    map['reminder_offset_minutes'] = Variable<int>(reminderOffsetMinutes);
    map['checklist_json'] = Variable<String>(checklistJson);
    map['completed_dates'] = Variable<String>(completedDates);
    if (!nullToAbsent || syncUuid != null) {
      map['sync_uuid'] = Variable<String>(syncUuid);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['sync_dirty'] = Variable<bool>(syncDirty);
    return map;
  }

  PlannerItemsCompanion toCompanion(bool nullToAbsent) {
    return PlannerItemsCompanion(
      id: Value(id),
      title: Value(title),
      date: Value(date),
      startTime: startTime == null && nullToAbsent
          ? const Value.absent()
          : Value(startTime),
      endTime: endTime == null && nullToAbsent
          ? const Value.absent()
          : Value(endTime),
      category: Value(category),
      colorValue: Value(colorValue),
      iconCodePoint: Value(iconCodePoint),
      isDone: Value(isDone),
      notes: Value(notes),
      repeatType: Value(repeatType),
      repeatDays: Value(repeatDays),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      priority: Value(priority),
      reminderOffsetMinutes: Value(reminderOffsetMinutes),
      checklistJson: Value(checklistJson),
      completedDates: Value(completedDates),
      syncUuid: syncUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(syncUuid),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      syncDirty: Value(syncDirty),
    );
  }

  factory PlannerItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlannerItem(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      date: serializer.fromJson<String>(json['date']),
      startTime: serializer.fromJson<String?>(json['startTime']),
      endTime: serializer.fromJson<String?>(json['endTime']),
      category: serializer.fromJson<String>(json['category']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      iconCodePoint: serializer.fromJson<int>(json['iconCodePoint']),
      isDone: serializer.fromJson<bool>(json['isDone']),
      notes: serializer.fromJson<String>(json['notes']),
      repeatType: serializer.fromJson<String>(json['repeatType']),
      repeatDays: serializer.fromJson<String>(json['repeatDays']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      priority: serializer.fromJson<String>(json['priority']),
      reminderOffsetMinutes: serializer.fromJson<int>(
        json['reminderOffsetMinutes'],
      ),
      checklistJson: serializer.fromJson<String>(json['checklistJson']),
      completedDates: serializer.fromJson<String>(json['completedDates']),
      syncUuid: serializer.fromJson<String?>(json['syncUuid']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      syncDirty: serializer.fromJson<bool>(json['syncDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'date': serializer.toJson<String>(date),
      'startTime': serializer.toJson<String?>(startTime),
      'endTime': serializer.toJson<String?>(endTime),
      'category': serializer.toJson<String>(category),
      'colorValue': serializer.toJson<int>(colorValue),
      'iconCodePoint': serializer.toJson<int>(iconCodePoint),
      'isDone': serializer.toJson<bool>(isDone),
      'notes': serializer.toJson<String>(notes),
      'repeatType': serializer.toJson<String>(repeatType),
      'repeatDays': serializer.toJson<String>(repeatDays),
      'endDate': serializer.toJson<String?>(endDate),
      'priority': serializer.toJson<String>(priority),
      'reminderOffsetMinutes': serializer.toJson<int>(reminderOffsetMinutes),
      'checklistJson': serializer.toJson<String>(checklistJson),
      'completedDates': serializer.toJson<String>(completedDates),
      'syncUuid': serializer.toJson<String?>(syncUuid),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'syncDirty': serializer.toJson<bool>(syncDirty),
    };
  }

  PlannerItem copyWith({
    int? id,
    String? title,
    String? date,
    Value<String?> startTime = const Value.absent(),
    Value<String?> endTime = const Value.absent(),
    String? category,
    int? colorValue,
    int? iconCodePoint,
    bool? isDone,
    String? notes,
    String? repeatType,
    String? repeatDays,
    Value<String?> endDate = const Value.absent(),
    String? priority,
    int? reminderOffsetMinutes,
    String? checklistJson,
    String? completedDates,
    Value<String?> syncUuid = const Value.absent(),
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    bool? syncDirty,
  }) => PlannerItem(
    id: id ?? this.id,
    title: title ?? this.title,
    date: date ?? this.date,
    startTime: startTime.present ? startTime.value : this.startTime,
    endTime: endTime.present ? endTime.value : this.endTime,
    category: category ?? this.category,
    colorValue: colorValue ?? this.colorValue,
    iconCodePoint: iconCodePoint ?? this.iconCodePoint,
    isDone: isDone ?? this.isDone,
    notes: notes ?? this.notes,
    repeatType: repeatType ?? this.repeatType,
    repeatDays: repeatDays ?? this.repeatDays,
    endDate: endDate.present ? endDate.value : this.endDate,
    priority: priority ?? this.priority,
    reminderOffsetMinutes: reminderOffsetMinutes ?? this.reminderOffsetMinutes,
    checklistJson: checklistJson ?? this.checklistJson,
    completedDates: completedDates ?? this.completedDates,
    syncUuid: syncUuid.present ? syncUuid.value : this.syncUuid,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    syncDirty: syncDirty ?? this.syncDirty,
  );
  PlannerItem copyWithCompanion(PlannerItemsCompanion data) {
    return PlannerItem(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      date: data.date.present ? data.date.value : this.date,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      category: data.category.present ? data.category.value : this.category,
      colorValue: data.colorValue.present
          ? data.colorValue.value
          : this.colorValue,
      iconCodePoint: data.iconCodePoint.present
          ? data.iconCodePoint.value
          : this.iconCodePoint,
      isDone: data.isDone.present ? data.isDone.value : this.isDone,
      notes: data.notes.present ? data.notes.value : this.notes,
      repeatType: data.repeatType.present
          ? data.repeatType.value
          : this.repeatType,
      repeatDays: data.repeatDays.present
          ? data.repeatDays.value
          : this.repeatDays,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      priority: data.priority.present ? data.priority.value : this.priority,
      reminderOffsetMinutes: data.reminderOffsetMinutes.present
          ? data.reminderOffsetMinutes.value
          : this.reminderOffsetMinutes,
      checklistJson: data.checklistJson.present
          ? data.checklistJson.value
          : this.checklistJson,
      completedDates: data.completedDates.present
          ? data.completedDates.value
          : this.completedDates,
      syncUuid: data.syncUuid.present ? data.syncUuid.value : this.syncUuid,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      syncDirty: data.syncDirty.present ? data.syncDirty.value : this.syncDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlannerItem(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('category: $category, ')
          ..write('colorValue: $colorValue, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('isDone: $isDone, ')
          ..write('notes: $notes, ')
          ..write('repeatType: $repeatType, ')
          ..write('repeatDays: $repeatDays, ')
          ..write('endDate: $endDate, ')
          ..write('priority: $priority, ')
          ..write('reminderOffsetMinutes: $reminderOffsetMinutes, ')
          ..write('checklistJson: $checklistJson, ')
          ..write('completedDates: $completedDates, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    date,
    startTime,
    endTime,
    category,
    colorValue,
    iconCodePoint,
    isDone,
    notes,
    repeatType,
    repeatDays,
    endDate,
    priority,
    reminderOffsetMinutes,
    checklistJson,
    completedDates,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlannerItem &&
          other.id == this.id &&
          other.title == this.title &&
          other.date == this.date &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.category == this.category &&
          other.colorValue == this.colorValue &&
          other.iconCodePoint == this.iconCodePoint &&
          other.isDone == this.isDone &&
          other.notes == this.notes &&
          other.repeatType == this.repeatType &&
          other.repeatDays == this.repeatDays &&
          other.endDate == this.endDate &&
          other.priority == this.priority &&
          other.reminderOffsetMinutes == this.reminderOffsetMinutes &&
          other.checklistJson == this.checklistJson &&
          other.completedDates == this.completedDates &&
          other.syncUuid == this.syncUuid &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.syncDirty == this.syncDirty);
}

class PlannerItemsCompanion extends UpdateCompanion<PlannerItem> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> date;
  final Value<String?> startTime;
  final Value<String?> endTime;
  final Value<String> category;
  final Value<int> colorValue;
  final Value<int> iconCodePoint;
  final Value<bool> isDone;
  final Value<String> notes;
  final Value<String> repeatType;
  final Value<String> repeatDays;
  final Value<String?> endDate;
  final Value<String> priority;
  final Value<int> reminderOffsetMinutes;
  final Value<String> checklistJson;
  final Value<String> completedDates;
  final Value<String?> syncUuid;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<bool> syncDirty;
  const PlannerItemsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.date = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.category = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.iconCodePoint = const Value.absent(),
    this.isDone = const Value.absent(),
    this.notes = const Value.absent(),
    this.repeatType = const Value.absent(),
    this.repeatDays = const Value.absent(),
    this.endDate = const Value.absent(),
    this.priority = const Value.absent(),
    this.reminderOffsetMinutes = const Value.absent(),
    this.checklistJson = const Value.absent(),
    this.completedDates = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  });
  PlannerItemsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String date,
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    required String category,
    required int colorValue,
    required int iconCodePoint,
    this.isDone = const Value.absent(),
    this.notes = const Value.absent(),
    this.repeatType = const Value.absent(),
    this.repeatDays = const Value.absent(),
    this.endDate = const Value.absent(),
    this.priority = const Value.absent(),
    this.reminderOffsetMinutes = const Value.absent(),
    this.checklistJson = const Value.absent(),
    this.completedDates = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  }) : title = Value(title),
       date = Value(date),
       category = Value(category),
       colorValue = Value(colorValue),
       iconCodePoint = Value(iconCodePoint);
  static Insertable<PlannerItem> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? date,
    Expression<String>? startTime,
    Expression<String>? endTime,
    Expression<String>? category,
    Expression<int>? colorValue,
    Expression<int>? iconCodePoint,
    Expression<bool>? isDone,
    Expression<String>? notes,
    Expression<String>? repeatType,
    Expression<String>? repeatDays,
    Expression<String>? endDate,
    Expression<String>? priority,
    Expression<int>? reminderOffsetMinutes,
    Expression<String>? checklistJson,
    Expression<String>? completedDates,
    Expression<String>? syncUuid,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<bool>? syncDirty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (date != null) 'date': date,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (category != null) 'category': category,
      if (colorValue != null) 'color_value': colorValue,
      if (iconCodePoint != null) 'icon_code_point': iconCodePoint,
      if (isDone != null) 'is_done': isDone,
      if (notes != null) 'notes': notes,
      if (repeatType != null) 'repeat_type': repeatType,
      if (repeatDays != null) 'repeat_days': repeatDays,
      if (endDate != null) 'end_date': endDate,
      if (priority != null) 'priority': priority,
      if (reminderOffsetMinutes != null)
        'reminder_offset_minutes': reminderOffsetMinutes,
      if (checklistJson != null) 'checklist_json': checklistJson,
      if (completedDates != null) 'completed_dates': completedDates,
      if (syncUuid != null) 'sync_uuid': syncUuid,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (syncDirty != null) 'sync_dirty': syncDirty,
    });
  }

  PlannerItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? date,
    Value<String?>? startTime,
    Value<String?>? endTime,
    Value<String>? category,
    Value<int>? colorValue,
    Value<int>? iconCodePoint,
    Value<bool>? isDone,
    Value<String>? notes,
    Value<String>? repeatType,
    Value<String>? repeatDays,
    Value<String?>? endDate,
    Value<String>? priority,
    Value<int>? reminderOffsetMinutes,
    Value<String>? checklistJson,
    Value<String>? completedDates,
    Value<String?>? syncUuid,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<bool>? syncDirty,
  }) {
    return PlannerItemsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      category: category ?? this.category,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      isDone: isDone ?? this.isDone,
      notes: notes ?? this.notes,
      repeatType: repeatType ?? this.repeatType,
      repeatDays: repeatDays ?? this.repeatDays,
      endDate: endDate ?? this.endDate,
      priority: priority ?? this.priority,
      reminderOffsetMinutes:
          reminderOffsetMinutes ?? this.reminderOffsetMinutes,
      checklistJson: checklistJson ?? this.checklistJson,
      completedDates: completedDates ?? this.completedDates,
      syncUuid: syncUuid ?? this.syncUuid,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      syncDirty: syncDirty ?? this.syncDirty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<String>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<String>(endTime.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (iconCodePoint.present) {
      map['icon_code_point'] = Variable<int>(iconCodePoint.value);
    }
    if (isDone.present) {
      map['is_done'] = Variable<bool>(isDone.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (repeatType.present) {
      map['repeat_type'] = Variable<String>(repeatType.value);
    }
    if (repeatDays.present) {
      map['repeat_days'] = Variable<String>(repeatDays.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (reminderOffsetMinutes.present) {
      map['reminder_offset_minutes'] = Variable<int>(
        reminderOffsetMinutes.value,
      );
    }
    if (checklistJson.present) {
      map['checklist_json'] = Variable<String>(checklistJson.value);
    }
    if (completedDates.present) {
      map['completed_dates'] = Variable<String>(completedDates.value);
    }
    if (syncUuid.present) {
      map['sync_uuid'] = Variable<String>(syncUuid.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (syncDirty.present) {
      map['sync_dirty'] = Variable<bool>(syncDirty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlannerItemsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('category: $category, ')
          ..write('colorValue: $colorValue, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('isDone: $isDone, ')
          ..write('notes: $notes, ')
          ..write('repeatType: $repeatType, ')
          ..write('repeatDays: $repeatDays, ')
          ..write('endDate: $endDate, ')
          ..write('priority: $priority, ')
          ..write('reminderOffsetMinutes: $reminderOffsetMinutes, ')
          ..write('checklistJson: $checklistJson, ')
          ..write('completedDates: $completedDates, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }
}

class $CategoryBudgetsTable extends CategoryBudgets
    with TableInfo<$CategoryBudgetsTable, CategoryBudget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryBudgetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _monthlyLimitMeta = const VerificationMeta(
    'monthlyLimit',
  );
  @override
  late final GeneratedColumn<double> monthlyLimit = GeneratedColumn<double>(
    'monthly_limit',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _syncUuidMeta = const VerificationMeta(
    'syncUuid',
  );
  @override
  late final GeneratedColumn<String> syncUuid = GeneratedColumn<String>(
    'sync_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _syncDirtyMeta = const VerificationMeta(
    'syncDirty',
  );
  @override
  late final GeneratedColumn<bool> syncDirty = GeneratedColumn<bool>(
    'sync_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sync_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    monthlyLimit,
    syncUuid,
    updatedAtMs,
    syncDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category_budgets';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryBudget> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('monthly_limit')) {
      context.handle(
        _monthlyLimitMeta,
        monthlyLimit.isAcceptableOrUnknown(
          data['monthly_limit']!,
          _monthlyLimitMeta,
        ),
      );
    }
    if (data.containsKey('sync_uuid')) {
      context.handle(
        _syncUuidMeta,
        syncUuid.isAcceptableOrUnknown(data['sync_uuid']!, _syncUuidMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('sync_dirty')) {
      context.handle(
        _syncDirtyMeta,
        syncDirty.isAcceptableOrUnknown(data['sync_dirty']!, _syncDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryBudget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryBudget(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      monthlyLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monthly_limit'],
      )!,
      syncUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_uuid'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      syncDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sync_dirty'],
      )!,
    );
  }

  @override
  $CategoryBudgetsTable createAlias(String alias) {
    return $CategoryBudgetsTable(attachedDatabase, alias);
  }
}

class CategoryBudget extends DataClass implements Insertable<CategoryBudget> {
  final int id;
  final String category;
  final double monthlyLimit;
  final String? syncUuid;
  final int updatedAtMs;
  final bool syncDirty;
  const CategoryBudget({
    required this.id,
    required this.category,
    required this.monthlyLimit,
    this.syncUuid,
    required this.updatedAtMs,
    required this.syncDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category'] = Variable<String>(category);
    map['monthly_limit'] = Variable<double>(monthlyLimit);
    if (!nullToAbsent || syncUuid != null) {
      map['sync_uuid'] = Variable<String>(syncUuid);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    map['sync_dirty'] = Variable<bool>(syncDirty);
    return map;
  }

  CategoryBudgetsCompanion toCompanion(bool nullToAbsent) {
    return CategoryBudgetsCompanion(
      id: Value(id),
      category: Value(category),
      monthlyLimit: Value(monthlyLimit),
      syncUuid: syncUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(syncUuid),
      updatedAtMs: Value(updatedAtMs),
      syncDirty: Value(syncDirty),
    );
  }

  factory CategoryBudget.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryBudget(
      id: serializer.fromJson<int>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      monthlyLimit: serializer.fromJson<double>(json['monthlyLimit']),
      syncUuid: serializer.fromJson<String?>(json['syncUuid']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      syncDirty: serializer.fromJson<bool>(json['syncDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'category': serializer.toJson<String>(category),
      'monthlyLimit': serializer.toJson<double>(monthlyLimit),
      'syncUuid': serializer.toJson<String?>(syncUuid),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'syncDirty': serializer.toJson<bool>(syncDirty),
    };
  }

  CategoryBudget copyWith({
    int? id,
    String? category,
    double? monthlyLimit,
    Value<String?> syncUuid = const Value.absent(),
    int? updatedAtMs,
    bool? syncDirty,
  }) => CategoryBudget(
    id: id ?? this.id,
    category: category ?? this.category,
    monthlyLimit: monthlyLimit ?? this.monthlyLimit,
    syncUuid: syncUuid.present ? syncUuid.value : this.syncUuid,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    syncDirty: syncDirty ?? this.syncDirty,
  );
  CategoryBudget copyWithCompanion(CategoryBudgetsCompanion data) {
    return CategoryBudget(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      monthlyLimit: data.monthlyLimit.present
          ? data.monthlyLimit.value
          : this.monthlyLimit,
      syncUuid: data.syncUuid.present ? data.syncUuid.value : this.syncUuid,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      syncDirty: data.syncDirty.present ? data.syncDirty.value : this.syncDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryBudget(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('monthlyLimit: $monthlyLimit, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, category, monthlyLimit, syncUuid, updatedAtMs, syncDirty);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryBudget &&
          other.id == this.id &&
          other.category == this.category &&
          other.monthlyLimit == this.monthlyLimit &&
          other.syncUuid == this.syncUuid &&
          other.updatedAtMs == this.updatedAtMs &&
          other.syncDirty == this.syncDirty);
}

class CategoryBudgetsCompanion extends UpdateCompanion<CategoryBudget> {
  final Value<int> id;
  final Value<String> category;
  final Value<double> monthlyLimit;
  final Value<String?> syncUuid;
  final Value<int> updatedAtMs;
  final Value<bool> syncDirty;
  const CategoryBudgetsCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.monthlyLimit = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  });
  CategoryBudgetsCompanion.insert({
    this.id = const Value.absent(),
    required String category,
    this.monthlyLimit = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  }) : category = Value(category);
  static Insertable<CategoryBudget> custom({
    Expression<int>? id,
    Expression<String>? category,
    Expression<double>? monthlyLimit,
    Expression<String>? syncUuid,
    Expression<int>? updatedAtMs,
    Expression<bool>? syncDirty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (monthlyLimit != null) 'monthly_limit': monthlyLimit,
      if (syncUuid != null) 'sync_uuid': syncUuid,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (syncDirty != null) 'sync_dirty': syncDirty,
    });
  }

  CategoryBudgetsCompanion copyWith({
    Value<int>? id,
    Value<String>? category,
    Value<double>? monthlyLimit,
    Value<String?>? syncUuid,
    Value<int>? updatedAtMs,
    Value<bool>? syncDirty,
  }) {
    return CategoryBudgetsCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      syncUuid: syncUuid ?? this.syncUuid,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      syncDirty: syncDirty ?? this.syncDirty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (monthlyLimit.present) {
      map['monthly_limit'] = Variable<double>(monthlyLimit.value);
    }
    if (syncUuid.present) {
      map['sync_uuid'] = Variable<String>(syncUuid.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (syncDirty.present) {
      map['sync_dirty'] = Variable<bool>(syncDirty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryBudgetsCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('monthlyLimit: $monthlyLimit, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }
}

class $MoneyAccountsTable extends MoneyAccounts
    with TableInfo<$MoneyAccountsTable, MoneyAccount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MoneyAccountsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _balanceMeta = const VerificationMeta(
    'balance',
  );
  @override
  late final GeneratedColumn<double> balance = GeneratedColumn<double>(
    'balance',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _colorValueMeta = const VerificationMeta(
    'colorValue',
  );
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconCodePointMeta = const VerificationMeta(
    'iconCodePoint',
  );
  @override
  late final GeneratedColumn<int> iconCodePoint = GeneratedColumn<int>(
    'icon_code_point',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncUuidMeta = const VerificationMeta(
    'syncUuid',
  );
  @override
  late final GeneratedColumn<String> syncUuid = GeneratedColumn<String>(
    'sync_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncDirtyMeta = const VerificationMeta(
    'syncDirty',
  );
  @override
  late final GeneratedColumn<bool> syncDirty = GeneratedColumn<bool>(
    'sync_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sync_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    balance,
    colorValue,
    iconCodePoint,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'money_accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoneyAccount> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('balance')) {
      context.handle(
        _balanceMeta,
        balance.isAcceptableOrUnknown(data['balance']!, _balanceMeta),
      );
    }
    if (data.containsKey('color_value')) {
      context.handle(
        _colorValueMeta,
        colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta),
      );
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('icon_code_point')) {
      context.handle(
        _iconCodePointMeta,
        iconCodePoint.isAcceptableOrUnknown(
          data['icon_code_point']!,
          _iconCodePointMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_iconCodePointMeta);
    }
    if (data.containsKey('sync_uuid')) {
      context.handle(
        _syncUuidMeta,
        syncUuid.isAcceptableOrUnknown(data['sync_uuid']!, _syncUuidMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('sync_dirty')) {
      context.handle(
        _syncDirtyMeta,
        syncDirty.isAcceptableOrUnknown(data['sync_dirty']!, _syncDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MoneyAccount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoneyAccount(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      balance: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}balance'],
      )!,
      colorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_value'],
      )!,
      iconCodePoint: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}icon_code_point'],
      )!,
      syncUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_uuid'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      syncDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sync_dirty'],
      )!,
    );
  }

  @override
  $MoneyAccountsTable createAlias(String alias) {
    return $MoneyAccountsTable(attachedDatabase, alias);
  }
}

class MoneyAccount extends DataClass implements Insertable<MoneyAccount> {
  final int id;
  final String name;
  final String type;
  final double balance;
  final int colorValue;
  final int iconCodePoint;
  final String? syncUuid;
  final int updatedAtMs;
  final int? deletedAtMs;
  final bool syncDirty;
  const MoneyAccount({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.colorValue,
    required this.iconCodePoint,
    this.syncUuid,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['balance'] = Variable<double>(balance);
    map['color_value'] = Variable<int>(colorValue);
    map['icon_code_point'] = Variable<int>(iconCodePoint);
    if (!nullToAbsent || syncUuid != null) {
      map['sync_uuid'] = Variable<String>(syncUuid);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['sync_dirty'] = Variable<bool>(syncDirty);
    return map;
  }

  MoneyAccountsCompanion toCompanion(bool nullToAbsent) {
    return MoneyAccountsCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      balance: Value(balance),
      colorValue: Value(colorValue),
      iconCodePoint: Value(iconCodePoint),
      syncUuid: syncUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(syncUuid),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      syncDirty: Value(syncDirty),
    );
  }

  factory MoneyAccount.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoneyAccount(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      balance: serializer.fromJson<double>(json['balance']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      iconCodePoint: serializer.fromJson<int>(json['iconCodePoint']),
      syncUuid: serializer.fromJson<String?>(json['syncUuid']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      syncDirty: serializer.fromJson<bool>(json['syncDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'balance': serializer.toJson<double>(balance),
      'colorValue': serializer.toJson<int>(colorValue),
      'iconCodePoint': serializer.toJson<int>(iconCodePoint),
      'syncUuid': serializer.toJson<String?>(syncUuid),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'syncDirty': serializer.toJson<bool>(syncDirty),
    };
  }

  MoneyAccount copyWith({
    int? id,
    String? name,
    String? type,
    double? balance,
    int? colorValue,
    int? iconCodePoint,
    Value<String?> syncUuid = const Value.absent(),
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    bool? syncDirty,
  }) => MoneyAccount(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    balance: balance ?? this.balance,
    colorValue: colorValue ?? this.colorValue,
    iconCodePoint: iconCodePoint ?? this.iconCodePoint,
    syncUuid: syncUuid.present ? syncUuid.value : this.syncUuid,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    syncDirty: syncDirty ?? this.syncDirty,
  );
  MoneyAccount copyWithCompanion(MoneyAccountsCompanion data) {
    return MoneyAccount(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      balance: data.balance.present ? data.balance.value : this.balance,
      colorValue: data.colorValue.present
          ? data.colorValue.value
          : this.colorValue,
      iconCodePoint: data.iconCodePoint.present
          ? data.iconCodePoint.value
          : this.iconCodePoint,
      syncUuid: data.syncUuid.present ? data.syncUuid.value : this.syncUuid,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      syncDirty: data.syncDirty.present ? data.syncDirty.value : this.syncDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoneyAccount(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('balance: $balance, ')
          ..write('colorValue: $colorValue, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    balance,
    colorValue,
    iconCodePoint,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoneyAccount &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.balance == this.balance &&
          other.colorValue == this.colorValue &&
          other.iconCodePoint == this.iconCodePoint &&
          other.syncUuid == this.syncUuid &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.syncDirty == this.syncDirty);
}

class MoneyAccountsCompanion extends UpdateCompanion<MoneyAccount> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> type;
  final Value<double> balance;
  final Value<int> colorValue;
  final Value<int> iconCodePoint;
  final Value<String?> syncUuid;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<bool> syncDirty;
  const MoneyAccountsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.balance = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.iconCodePoint = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  });
  MoneyAccountsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String type,
    this.balance = const Value.absent(),
    required int colorValue,
    required int iconCodePoint,
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  }) : name = Value(name),
       type = Value(type),
       colorValue = Value(colorValue),
       iconCodePoint = Value(iconCodePoint);
  static Insertable<MoneyAccount> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<double>? balance,
    Expression<int>? colorValue,
    Expression<int>? iconCodePoint,
    Expression<String>? syncUuid,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<bool>? syncDirty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (balance != null) 'balance': balance,
      if (colorValue != null) 'color_value': colorValue,
      if (iconCodePoint != null) 'icon_code_point': iconCodePoint,
      if (syncUuid != null) 'sync_uuid': syncUuid,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (syncDirty != null) 'sync_dirty': syncDirty,
    });
  }

  MoneyAccountsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? type,
    Value<double>? balance,
    Value<int>? colorValue,
    Value<int>? iconCodePoint,
    Value<String?>? syncUuid,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<bool>? syncDirty,
  }) {
    return MoneyAccountsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      syncUuid: syncUuid ?? this.syncUuid,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      syncDirty: syncDirty ?? this.syncDirty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (balance.present) {
      map['balance'] = Variable<double>(balance.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (iconCodePoint.present) {
      map['icon_code_point'] = Variable<int>(iconCodePoint.value);
    }
    if (syncUuid.present) {
      map['sync_uuid'] = Variable<String>(syncUuid.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (syncDirty.present) {
      map['sync_dirty'] = Variable<bool>(syncDirty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MoneyAccountsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('balance: $balance, ')
          ..write('colorValue: $colorValue, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }
}

class $PomodoroSessionsTable extends PomodoroSessions
    with TableInfo<$PomodoroSessionsTable, PomodoroSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PomodoroSessionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _taskTitleMeta = const VerificationMeta(
    'taskTitle',
  );
  @override
  late final GeneratedColumn<String> taskTitle = GeneratedColumn<String>(
    'task_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Focus'),
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('focus'),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<String> completedAt = GeneratedColumn<String>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncUuidMeta = const VerificationMeta(
    'syncUuid',
  );
  @override
  late final GeneratedColumn<String> syncUuid = GeneratedColumn<String>(
    'sync_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncDirtyMeta = const VerificationMeta(
    'syncDirty',
  );
  @override
  late final GeneratedColumn<bool> syncDirty = GeneratedColumn<bool>(
    'sync_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sync_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    taskTitle,
    durationMinutes,
    mode,
    completedAt,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pomodoro_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PomodoroSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('task_title')) {
      context.handle(
        _taskTitleMeta,
        taskTitle.isAcceptableOrUnknown(data['task_title']!, _taskTitleMeta),
      );
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinutesMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    if (data.containsKey('sync_uuid')) {
      context.handle(
        _syncUuidMeta,
        syncUuid.isAcceptableOrUnknown(data['sync_uuid']!, _syncUuidMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('sync_dirty')) {
      context.handle(
        _syncDirtyMeta,
        syncDirty.isAcceptableOrUnknown(data['sync_dirty']!, _syncDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PomodoroSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PomodoroSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      taskTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_title'],
      )!,
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_at'],
      )!,
      syncUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_uuid'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      syncDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sync_dirty'],
      )!,
    );
  }

  @override
  $PomodoroSessionsTable createAlias(String alias) {
    return $PomodoroSessionsTable(attachedDatabase, alias);
  }
}

class PomodoroSession extends DataClass implements Insertable<PomodoroSession> {
  final int id;
  final String taskTitle;
  final int durationMinutes;
  final String mode;
  final String completedAt;
  final String? syncUuid;
  final int updatedAtMs;
  final int? deletedAtMs;
  final bool syncDirty;
  const PomodoroSession({
    required this.id,
    required this.taskTitle,
    required this.durationMinutes,
    required this.mode,
    required this.completedAt,
    this.syncUuid,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['task_title'] = Variable<String>(taskTitle);
    map['duration_minutes'] = Variable<int>(durationMinutes);
    map['mode'] = Variable<String>(mode);
    map['completed_at'] = Variable<String>(completedAt);
    if (!nullToAbsent || syncUuid != null) {
      map['sync_uuid'] = Variable<String>(syncUuid);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['sync_dirty'] = Variable<bool>(syncDirty);
    return map;
  }

  PomodoroSessionsCompanion toCompanion(bool nullToAbsent) {
    return PomodoroSessionsCompanion(
      id: Value(id),
      taskTitle: Value(taskTitle),
      durationMinutes: Value(durationMinutes),
      mode: Value(mode),
      completedAt: Value(completedAt),
      syncUuid: syncUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(syncUuid),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      syncDirty: Value(syncDirty),
    );
  }

  factory PomodoroSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PomodoroSession(
      id: serializer.fromJson<int>(json['id']),
      taskTitle: serializer.fromJson<String>(json['taskTitle']),
      durationMinutes: serializer.fromJson<int>(json['durationMinutes']),
      mode: serializer.fromJson<String>(json['mode']),
      completedAt: serializer.fromJson<String>(json['completedAt']),
      syncUuid: serializer.fromJson<String?>(json['syncUuid']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      syncDirty: serializer.fromJson<bool>(json['syncDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'taskTitle': serializer.toJson<String>(taskTitle),
      'durationMinutes': serializer.toJson<int>(durationMinutes),
      'mode': serializer.toJson<String>(mode),
      'completedAt': serializer.toJson<String>(completedAt),
      'syncUuid': serializer.toJson<String?>(syncUuid),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'syncDirty': serializer.toJson<bool>(syncDirty),
    };
  }

  PomodoroSession copyWith({
    int? id,
    String? taskTitle,
    int? durationMinutes,
    String? mode,
    String? completedAt,
    Value<String?> syncUuid = const Value.absent(),
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    bool? syncDirty,
  }) => PomodoroSession(
    id: id ?? this.id,
    taskTitle: taskTitle ?? this.taskTitle,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    mode: mode ?? this.mode,
    completedAt: completedAt ?? this.completedAt,
    syncUuid: syncUuid.present ? syncUuid.value : this.syncUuid,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    syncDirty: syncDirty ?? this.syncDirty,
  );
  PomodoroSession copyWithCompanion(PomodoroSessionsCompanion data) {
    return PomodoroSession(
      id: data.id.present ? data.id.value : this.id,
      taskTitle: data.taskTitle.present ? data.taskTitle.value : this.taskTitle,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      mode: data.mode.present ? data.mode.value : this.mode,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      syncUuid: data.syncUuid.present ? data.syncUuid.value : this.syncUuid,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      syncDirty: data.syncDirty.present ? data.syncDirty.value : this.syncDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PomodoroSession(')
          ..write('id: $id, ')
          ..write('taskTitle: $taskTitle, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('mode: $mode, ')
          ..write('completedAt: $completedAt, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    taskTitle,
    durationMinutes,
    mode,
    completedAt,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PomodoroSession &&
          other.id == this.id &&
          other.taskTitle == this.taskTitle &&
          other.durationMinutes == this.durationMinutes &&
          other.mode == this.mode &&
          other.completedAt == this.completedAt &&
          other.syncUuid == this.syncUuid &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.syncDirty == this.syncDirty);
}

class PomodoroSessionsCompanion extends UpdateCompanion<PomodoroSession> {
  final Value<int> id;
  final Value<String> taskTitle;
  final Value<int> durationMinutes;
  final Value<String> mode;
  final Value<String> completedAt;
  final Value<String?> syncUuid;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<bool> syncDirty;
  const PomodoroSessionsCompanion({
    this.id = const Value.absent(),
    this.taskTitle = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.mode = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  });
  PomodoroSessionsCompanion.insert({
    this.id = const Value.absent(),
    this.taskTitle = const Value.absent(),
    required int durationMinutes,
    this.mode = const Value.absent(),
    required String completedAt,
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  }) : durationMinutes = Value(durationMinutes),
       completedAt = Value(completedAt);
  static Insertable<PomodoroSession> custom({
    Expression<int>? id,
    Expression<String>? taskTitle,
    Expression<int>? durationMinutes,
    Expression<String>? mode,
    Expression<String>? completedAt,
    Expression<String>? syncUuid,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<bool>? syncDirty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (taskTitle != null) 'task_title': taskTitle,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (mode != null) 'mode': mode,
      if (completedAt != null) 'completed_at': completedAt,
      if (syncUuid != null) 'sync_uuid': syncUuid,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (syncDirty != null) 'sync_dirty': syncDirty,
    });
  }

  PomodoroSessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? taskTitle,
    Value<int>? durationMinutes,
    Value<String>? mode,
    Value<String>? completedAt,
    Value<String?>? syncUuid,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<bool>? syncDirty,
  }) {
    return PomodoroSessionsCompanion(
      id: id ?? this.id,
      taskTitle: taskTitle ?? this.taskTitle,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      mode: mode ?? this.mode,
      completedAt: completedAt ?? this.completedAt,
      syncUuid: syncUuid ?? this.syncUuid,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      syncDirty: syncDirty ?? this.syncDirty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (taskTitle.present) {
      map['task_title'] = Variable<String>(taskTitle.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<String>(completedAt.value);
    }
    if (syncUuid.present) {
      map['sync_uuid'] = Variable<String>(syncUuid.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (syncDirty.present) {
      map['sync_dirty'] = Variable<bool>(syncDirty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PomodoroSessionsCompanion(')
          ..write('id: $id, ')
          ..write('taskTitle: $taskTitle, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('mode: $mode, ')
          ..write('completedAt: $completedAt, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }
}

class $CountdownsTable extends Countdowns
    with TableInfo<$CountdownsTable, Countdown> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CountdownsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<String> targetDate = GeneratedColumn<String>(
    'target_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Milestone'),
  );
  static const VerificationMeta _colorValueMeta = const VerificationMeta(
    'colorValue',
  );
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconCodePointMeta = const VerificationMeta(
    'iconCodePoint',
  );
  @override
  late final GeneratedColumn<int> iconCodePoint = GeneratedColumn<int>(
    'icon_code_point',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _remindDaysBeforeMeta = const VerificationMeta(
    'remindDaysBefore',
  );
  @override
  late final GeneratedColumn<int> remindDaysBefore = GeneratedColumn<int>(
    'remind_days_before',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7),
  );
  static const VerificationMeta _syncUuidMeta = const VerificationMeta(
    'syncUuid',
  );
  @override
  late final GeneratedColumn<String> syncUuid = GeneratedColumn<String>(
    'sync_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncDirtyMeta = const VerificationMeta(
    'syncDirty',
  );
  @override
  late final GeneratedColumn<bool> syncDirty = GeneratedColumn<bool>(
    'sync_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sync_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    targetDate,
    category,
    colorValue,
    iconCodePoint,
    notes,
    remindDaysBefore,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'countdowns';
  @override
  VerificationContext validateIntegrity(
    Insertable<Countdown> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    } else if (isInserting) {
      context.missing(_targetDateMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('color_value')) {
      context.handle(
        _colorValueMeta,
        colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta),
      );
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('icon_code_point')) {
      context.handle(
        _iconCodePointMeta,
        iconCodePoint.isAcceptableOrUnknown(
          data['icon_code_point']!,
          _iconCodePointMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_iconCodePointMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('remind_days_before')) {
      context.handle(
        _remindDaysBeforeMeta,
        remindDaysBefore.isAcceptableOrUnknown(
          data['remind_days_before']!,
          _remindDaysBeforeMeta,
        ),
      );
    }
    if (data.containsKey('sync_uuid')) {
      context.handle(
        _syncUuidMeta,
        syncUuid.isAcceptableOrUnknown(data['sync_uuid']!, _syncUuidMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('sync_dirty')) {
      context.handle(
        _syncDirtyMeta,
        syncDirty.isAcceptableOrUnknown(data['sync_dirty']!, _syncDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Countdown map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Countdown(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_date'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      colorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_value'],
      )!,
      iconCodePoint: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}icon_code_point'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      remindDaysBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remind_days_before'],
      )!,
      syncUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_uuid'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      syncDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sync_dirty'],
      )!,
    );
  }

  @override
  $CountdownsTable createAlias(String alias) {
    return $CountdownsTable(attachedDatabase, alias);
  }
}

class Countdown extends DataClass implements Insertable<Countdown> {
  final int id;
  final String title;
  final String targetDate;
  final String category;
  final int colorValue;
  final int iconCodePoint;
  final String notes;
  final int remindDaysBefore;
  final String? syncUuid;
  final int updatedAtMs;
  final int? deletedAtMs;
  final bool syncDirty;
  const Countdown({
    required this.id,
    required this.title,
    required this.targetDate,
    required this.category,
    required this.colorValue,
    required this.iconCodePoint,
    required this.notes,
    required this.remindDaysBefore,
    this.syncUuid,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['target_date'] = Variable<String>(targetDate);
    map['category'] = Variable<String>(category);
    map['color_value'] = Variable<int>(colorValue);
    map['icon_code_point'] = Variable<int>(iconCodePoint);
    map['notes'] = Variable<String>(notes);
    map['remind_days_before'] = Variable<int>(remindDaysBefore);
    if (!nullToAbsent || syncUuid != null) {
      map['sync_uuid'] = Variable<String>(syncUuid);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['sync_dirty'] = Variable<bool>(syncDirty);
    return map;
  }

  CountdownsCompanion toCompanion(bool nullToAbsent) {
    return CountdownsCompanion(
      id: Value(id),
      title: Value(title),
      targetDate: Value(targetDate),
      category: Value(category),
      colorValue: Value(colorValue),
      iconCodePoint: Value(iconCodePoint),
      notes: Value(notes),
      remindDaysBefore: Value(remindDaysBefore),
      syncUuid: syncUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(syncUuid),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      syncDirty: Value(syncDirty),
    );
  }

  factory Countdown.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Countdown(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      targetDate: serializer.fromJson<String>(json['targetDate']),
      category: serializer.fromJson<String>(json['category']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      iconCodePoint: serializer.fromJson<int>(json['iconCodePoint']),
      notes: serializer.fromJson<String>(json['notes']),
      remindDaysBefore: serializer.fromJson<int>(json['remindDaysBefore']),
      syncUuid: serializer.fromJson<String?>(json['syncUuid']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      syncDirty: serializer.fromJson<bool>(json['syncDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'targetDate': serializer.toJson<String>(targetDate),
      'category': serializer.toJson<String>(category),
      'colorValue': serializer.toJson<int>(colorValue),
      'iconCodePoint': serializer.toJson<int>(iconCodePoint),
      'notes': serializer.toJson<String>(notes),
      'remindDaysBefore': serializer.toJson<int>(remindDaysBefore),
      'syncUuid': serializer.toJson<String?>(syncUuid),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'syncDirty': serializer.toJson<bool>(syncDirty),
    };
  }

  Countdown copyWith({
    int? id,
    String? title,
    String? targetDate,
    String? category,
    int? colorValue,
    int? iconCodePoint,
    String? notes,
    int? remindDaysBefore,
    Value<String?> syncUuid = const Value.absent(),
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    bool? syncDirty,
  }) => Countdown(
    id: id ?? this.id,
    title: title ?? this.title,
    targetDate: targetDate ?? this.targetDate,
    category: category ?? this.category,
    colorValue: colorValue ?? this.colorValue,
    iconCodePoint: iconCodePoint ?? this.iconCodePoint,
    notes: notes ?? this.notes,
    remindDaysBefore: remindDaysBefore ?? this.remindDaysBefore,
    syncUuid: syncUuid.present ? syncUuid.value : this.syncUuid,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    syncDirty: syncDirty ?? this.syncDirty,
  );
  Countdown copyWithCompanion(CountdownsCompanion data) {
    return Countdown(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      category: data.category.present ? data.category.value : this.category,
      colorValue: data.colorValue.present
          ? data.colorValue.value
          : this.colorValue,
      iconCodePoint: data.iconCodePoint.present
          ? data.iconCodePoint.value
          : this.iconCodePoint,
      notes: data.notes.present ? data.notes.value : this.notes,
      remindDaysBefore: data.remindDaysBefore.present
          ? data.remindDaysBefore.value
          : this.remindDaysBefore,
      syncUuid: data.syncUuid.present ? data.syncUuid.value : this.syncUuid,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      syncDirty: data.syncDirty.present ? data.syncDirty.value : this.syncDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Countdown(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('targetDate: $targetDate, ')
          ..write('category: $category, ')
          ..write('colorValue: $colorValue, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('notes: $notes, ')
          ..write('remindDaysBefore: $remindDaysBefore, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    targetDate,
    category,
    colorValue,
    iconCodePoint,
    notes,
    remindDaysBefore,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Countdown &&
          other.id == this.id &&
          other.title == this.title &&
          other.targetDate == this.targetDate &&
          other.category == this.category &&
          other.colorValue == this.colorValue &&
          other.iconCodePoint == this.iconCodePoint &&
          other.notes == this.notes &&
          other.remindDaysBefore == this.remindDaysBefore &&
          other.syncUuid == this.syncUuid &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.syncDirty == this.syncDirty);
}

class CountdownsCompanion extends UpdateCompanion<Countdown> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> targetDate;
  final Value<String> category;
  final Value<int> colorValue;
  final Value<int> iconCodePoint;
  final Value<String> notes;
  final Value<int> remindDaysBefore;
  final Value<String?> syncUuid;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<bool> syncDirty;
  const CountdownsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.category = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.iconCodePoint = const Value.absent(),
    this.notes = const Value.absent(),
    this.remindDaysBefore = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  });
  CountdownsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String targetDate,
    this.category = const Value.absent(),
    required int colorValue,
    required int iconCodePoint,
    this.notes = const Value.absent(),
    this.remindDaysBefore = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  }) : title = Value(title),
       targetDate = Value(targetDate),
       colorValue = Value(colorValue),
       iconCodePoint = Value(iconCodePoint);
  static Insertable<Countdown> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? targetDate,
    Expression<String>? category,
    Expression<int>? colorValue,
    Expression<int>? iconCodePoint,
    Expression<String>? notes,
    Expression<int>? remindDaysBefore,
    Expression<String>? syncUuid,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<bool>? syncDirty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (targetDate != null) 'target_date': targetDate,
      if (category != null) 'category': category,
      if (colorValue != null) 'color_value': colorValue,
      if (iconCodePoint != null) 'icon_code_point': iconCodePoint,
      if (notes != null) 'notes': notes,
      if (remindDaysBefore != null) 'remind_days_before': remindDaysBefore,
      if (syncUuid != null) 'sync_uuid': syncUuid,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (syncDirty != null) 'sync_dirty': syncDirty,
    });
  }

  CountdownsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? targetDate,
    Value<String>? category,
    Value<int>? colorValue,
    Value<int>? iconCodePoint,
    Value<String>? notes,
    Value<int>? remindDaysBefore,
    Value<String?>? syncUuid,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<bool>? syncDirty,
  }) {
    return CountdownsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      targetDate: targetDate ?? this.targetDate,
      category: category ?? this.category,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      notes: notes ?? this.notes,
      remindDaysBefore: remindDaysBefore ?? this.remindDaysBefore,
      syncUuid: syncUuid ?? this.syncUuid,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      syncDirty: syncDirty ?? this.syncDirty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(targetDate.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (iconCodePoint.present) {
      map['icon_code_point'] = Variable<int>(iconCodePoint.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (remindDaysBefore.present) {
      map['remind_days_before'] = Variable<int>(remindDaysBefore.value);
    }
    if (syncUuid.present) {
      map['sync_uuid'] = Variable<String>(syncUuid.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (syncDirty.present) {
      map['sync_dirty'] = Variable<bool>(syncDirty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CountdownsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('targetDate: $targetDate, ')
          ..write('category: $category, ')
          ..write('colorValue: $colorValue, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('notes: $notes, ')
          ..write('remindDaysBefore: $remindDaysBefore, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }
}

class $VaultItemsTable extends VaultItems
    with TableInfo<$VaultItemsTable, VaultItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VaultItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _itemTypeMeta = const VerificationMeta(
    'itemType',
  );
  @override
  late final GeneratedColumn<String> itemType = GeneratedColumn<String>(
    'item_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconCodePointMeta = const VerificationMeta(
    'iconCodePoint',
  );
  @override
  late final GeneratedColumn<int> iconCodePoint = GeneratedColumn<int>(
    'icon_code_point',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _encryptedPayloadMeta = const VerificationMeta(
    'encryptedPayload',
  );
  @override
  late final GeneratedColumn<String> encryptedPayload = GeneratedColumn<String>(
    'encrypted_payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiryDateIsoMeta = const VerificationMeta(
    'expiryDateIso',
  );
  @override
  late final GeneratedColumn<String> expiryDateIso = GeneratedColumn<String>(
    'expiry_date_iso',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isExpiringSoonMeta = const VerificationMeta(
    'isExpiringSoon',
  );
  @override
  late final GeneratedColumn<bool> isExpiringSoon = GeneratedColumn<bool>(
    'is_expiring_soon',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_expiring_soon" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hasReminderMeta = const VerificationMeta(
    'hasReminder',
  );
  @override
  late final GeneratedColumn<bool> hasReminder = GeneratedColumn<bool>(
    'has_reminder',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_reminder" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isDecoyMeta = const VerificationMeta(
    'isDecoy',
  );
  @override
  late final GeneratedColumn<bool> isDecoy = GeneratedColumn<bool>(
    'is_decoy',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_decoy" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _syncUuidMeta = const VerificationMeta(
    'syncUuid',
  );
  @override
  late final GeneratedColumn<String> syncUuid = GeneratedColumn<String>(
    'sync_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncDirtyMeta = const VerificationMeta(
    'syncDirty',
  );
  @override
  late final GeneratedColumn<bool> syncDirty = GeneratedColumn<bool>(
    'sync_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sync_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemType,
    title,
    category,
    iconCodePoint,
    encryptedPayload,
    expiryDateIso,
    isExpiringSoon,
    hasReminder,
    isDecoy,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vault_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<VaultItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('item_type')) {
      context.handle(
        _itemTypeMeta,
        itemType.isAcceptableOrUnknown(data['item_type']!, _itemTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_itemTypeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('icon_code_point')) {
      context.handle(
        _iconCodePointMeta,
        iconCodePoint.isAcceptableOrUnknown(
          data['icon_code_point']!,
          _iconCodePointMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_iconCodePointMeta);
    }
    if (data.containsKey('encrypted_payload')) {
      context.handle(
        _encryptedPayloadMeta,
        encryptedPayload.isAcceptableOrUnknown(
          data['encrypted_payload']!,
          _encryptedPayloadMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_encryptedPayloadMeta);
    }
    if (data.containsKey('expiry_date_iso')) {
      context.handle(
        _expiryDateIsoMeta,
        expiryDateIso.isAcceptableOrUnknown(
          data['expiry_date_iso']!,
          _expiryDateIsoMeta,
        ),
      );
    }
    if (data.containsKey('is_expiring_soon')) {
      context.handle(
        _isExpiringSoonMeta,
        isExpiringSoon.isAcceptableOrUnknown(
          data['is_expiring_soon']!,
          _isExpiringSoonMeta,
        ),
      );
    }
    if (data.containsKey('has_reminder')) {
      context.handle(
        _hasReminderMeta,
        hasReminder.isAcceptableOrUnknown(
          data['has_reminder']!,
          _hasReminderMeta,
        ),
      );
    }
    if (data.containsKey('is_decoy')) {
      context.handle(
        _isDecoyMeta,
        isDecoy.isAcceptableOrUnknown(data['is_decoy']!, _isDecoyMeta),
      );
    }
    if (data.containsKey('sync_uuid')) {
      context.handle(
        _syncUuidMeta,
        syncUuid.isAcceptableOrUnknown(data['sync_uuid']!, _syncUuidMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('sync_dirty')) {
      context.handle(
        _syncDirtyMeta,
        syncDirty.isAcceptableOrUnknown(data['sync_dirty']!, _syncDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VaultItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VaultItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      itemType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      iconCodePoint: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}icon_code_point'],
      )!,
      encryptedPayload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encrypted_payload'],
      )!,
      expiryDateIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expiry_date_iso'],
      ),
      isExpiringSoon: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_expiring_soon'],
      )!,
      hasReminder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_reminder'],
      )!,
      isDecoy: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_decoy'],
      )!,
      syncUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_uuid'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      syncDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sync_dirty'],
      )!,
    );
  }

  @override
  $VaultItemsTable createAlias(String alias) {
    return $VaultItemsTable(attachedDatabase, alias);
  }
}

class VaultItem extends DataClass implements Insertable<VaultItem> {
  final int id;
  final String itemType;
  final String title;
  final String category;
  final int iconCodePoint;
  final String encryptedPayload;
  final String? expiryDateIso;
  final bool isExpiringSoon;
  final bool hasReminder;
  final bool isDecoy;
  final String? syncUuid;
  final int updatedAtMs;
  final int? deletedAtMs;
  final bool syncDirty;
  const VaultItem({
    required this.id,
    required this.itemType,
    required this.title,
    required this.category,
    required this.iconCodePoint,
    required this.encryptedPayload,
    this.expiryDateIso,
    required this.isExpiringSoon,
    required this.hasReminder,
    required this.isDecoy,
    this.syncUuid,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['item_type'] = Variable<String>(itemType);
    map['title'] = Variable<String>(title);
    map['category'] = Variable<String>(category);
    map['icon_code_point'] = Variable<int>(iconCodePoint);
    map['encrypted_payload'] = Variable<String>(encryptedPayload);
    if (!nullToAbsent || expiryDateIso != null) {
      map['expiry_date_iso'] = Variable<String>(expiryDateIso);
    }
    map['is_expiring_soon'] = Variable<bool>(isExpiringSoon);
    map['has_reminder'] = Variable<bool>(hasReminder);
    map['is_decoy'] = Variable<bool>(isDecoy);
    if (!nullToAbsent || syncUuid != null) {
      map['sync_uuid'] = Variable<String>(syncUuid);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['sync_dirty'] = Variable<bool>(syncDirty);
    return map;
  }

  VaultItemsCompanion toCompanion(bool nullToAbsent) {
    return VaultItemsCompanion(
      id: Value(id),
      itemType: Value(itemType),
      title: Value(title),
      category: Value(category),
      iconCodePoint: Value(iconCodePoint),
      encryptedPayload: Value(encryptedPayload),
      expiryDateIso: expiryDateIso == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDateIso),
      isExpiringSoon: Value(isExpiringSoon),
      hasReminder: Value(hasReminder),
      isDecoy: Value(isDecoy),
      syncUuid: syncUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(syncUuid),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      syncDirty: Value(syncDirty),
    );
  }

  factory VaultItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VaultItem(
      id: serializer.fromJson<int>(json['id']),
      itemType: serializer.fromJson<String>(json['itemType']),
      title: serializer.fromJson<String>(json['title']),
      category: serializer.fromJson<String>(json['category']),
      iconCodePoint: serializer.fromJson<int>(json['iconCodePoint']),
      encryptedPayload: serializer.fromJson<String>(json['encryptedPayload']),
      expiryDateIso: serializer.fromJson<String?>(json['expiryDateIso']),
      isExpiringSoon: serializer.fromJson<bool>(json['isExpiringSoon']),
      hasReminder: serializer.fromJson<bool>(json['hasReminder']),
      isDecoy: serializer.fromJson<bool>(json['isDecoy']),
      syncUuid: serializer.fromJson<String?>(json['syncUuid']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      syncDirty: serializer.fromJson<bool>(json['syncDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'itemType': serializer.toJson<String>(itemType),
      'title': serializer.toJson<String>(title),
      'category': serializer.toJson<String>(category),
      'iconCodePoint': serializer.toJson<int>(iconCodePoint),
      'encryptedPayload': serializer.toJson<String>(encryptedPayload),
      'expiryDateIso': serializer.toJson<String?>(expiryDateIso),
      'isExpiringSoon': serializer.toJson<bool>(isExpiringSoon),
      'hasReminder': serializer.toJson<bool>(hasReminder),
      'isDecoy': serializer.toJson<bool>(isDecoy),
      'syncUuid': serializer.toJson<String?>(syncUuid),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'syncDirty': serializer.toJson<bool>(syncDirty),
    };
  }

  VaultItem copyWith({
    int? id,
    String? itemType,
    String? title,
    String? category,
    int? iconCodePoint,
    String? encryptedPayload,
    Value<String?> expiryDateIso = const Value.absent(),
    bool? isExpiringSoon,
    bool? hasReminder,
    bool? isDecoy,
    Value<String?> syncUuid = const Value.absent(),
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    bool? syncDirty,
  }) => VaultItem(
    id: id ?? this.id,
    itemType: itemType ?? this.itemType,
    title: title ?? this.title,
    category: category ?? this.category,
    iconCodePoint: iconCodePoint ?? this.iconCodePoint,
    encryptedPayload: encryptedPayload ?? this.encryptedPayload,
    expiryDateIso: expiryDateIso.present
        ? expiryDateIso.value
        : this.expiryDateIso,
    isExpiringSoon: isExpiringSoon ?? this.isExpiringSoon,
    hasReminder: hasReminder ?? this.hasReminder,
    isDecoy: isDecoy ?? this.isDecoy,
    syncUuid: syncUuid.present ? syncUuid.value : this.syncUuid,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    syncDirty: syncDirty ?? this.syncDirty,
  );
  VaultItem copyWithCompanion(VaultItemsCompanion data) {
    return VaultItem(
      id: data.id.present ? data.id.value : this.id,
      itemType: data.itemType.present ? data.itemType.value : this.itemType,
      title: data.title.present ? data.title.value : this.title,
      category: data.category.present ? data.category.value : this.category,
      iconCodePoint: data.iconCodePoint.present
          ? data.iconCodePoint.value
          : this.iconCodePoint,
      encryptedPayload: data.encryptedPayload.present
          ? data.encryptedPayload.value
          : this.encryptedPayload,
      expiryDateIso: data.expiryDateIso.present
          ? data.expiryDateIso.value
          : this.expiryDateIso,
      isExpiringSoon: data.isExpiringSoon.present
          ? data.isExpiringSoon.value
          : this.isExpiringSoon,
      hasReminder: data.hasReminder.present
          ? data.hasReminder.value
          : this.hasReminder,
      isDecoy: data.isDecoy.present ? data.isDecoy.value : this.isDecoy,
      syncUuid: data.syncUuid.present ? data.syncUuid.value : this.syncUuid,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      syncDirty: data.syncDirty.present ? data.syncDirty.value : this.syncDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VaultItem(')
          ..write('id: $id, ')
          ..write('itemType: $itemType, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('encryptedPayload: $encryptedPayload, ')
          ..write('expiryDateIso: $expiryDateIso, ')
          ..write('isExpiringSoon: $isExpiringSoon, ')
          ..write('hasReminder: $hasReminder, ')
          ..write('isDecoy: $isDecoy, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemType,
    title,
    category,
    iconCodePoint,
    encryptedPayload,
    expiryDateIso,
    isExpiringSoon,
    hasReminder,
    isDecoy,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VaultItem &&
          other.id == this.id &&
          other.itemType == this.itemType &&
          other.title == this.title &&
          other.category == this.category &&
          other.iconCodePoint == this.iconCodePoint &&
          other.encryptedPayload == this.encryptedPayload &&
          other.expiryDateIso == this.expiryDateIso &&
          other.isExpiringSoon == this.isExpiringSoon &&
          other.hasReminder == this.hasReminder &&
          other.isDecoy == this.isDecoy &&
          other.syncUuid == this.syncUuid &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.syncDirty == this.syncDirty);
}

class VaultItemsCompanion extends UpdateCompanion<VaultItem> {
  final Value<int> id;
  final Value<String> itemType;
  final Value<String> title;
  final Value<String> category;
  final Value<int> iconCodePoint;
  final Value<String> encryptedPayload;
  final Value<String?> expiryDateIso;
  final Value<bool> isExpiringSoon;
  final Value<bool> hasReminder;
  final Value<bool> isDecoy;
  final Value<String?> syncUuid;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<bool> syncDirty;
  const VaultItemsCompanion({
    this.id = const Value.absent(),
    this.itemType = const Value.absent(),
    this.title = const Value.absent(),
    this.category = const Value.absent(),
    this.iconCodePoint = const Value.absent(),
    this.encryptedPayload = const Value.absent(),
    this.expiryDateIso = const Value.absent(),
    this.isExpiringSoon = const Value.absent(),
    this.hasReminder = const Value.absent(),
    this.isDecoy = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  });
  VaultItemsCompanion.insert({
    this.id = const Value.absent(),
    required String itemType,
    required String title,
    required String category,
    required int iconCodePoint,
    required String encryptedPayload,
    this.expiryDateIso = const Value.absent(),
    this.isExpiringSoon = const Value.absent(),
    this.hasReminder = const Value.absent(),
    this.isDecoy = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  }) : itemType = Value(itemType),
       title = Value(title),
       category = Value(category),
       iconCodePoint = Value(iconCodePoint),
       encryptedPayload = Value(encryptedPayload);
  static Insertable<VaultItem> custom({
    Expression<int>? id,
    Expression<String>? itemType,
    Expression<String>? title,
    Expression<String>? category,
    Expression<int>? iconCodePoint,
    Expression<String>? encryptedPayload,
    Expression<String>? expiryDateIso,
    Expression<bool>? isExpiringSoon,
    Expression<bool>? hasReminder,
    Expression<bool>? isDecoy,
    Expression<String>? syncUuid,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<bool>? syncDirty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemType != null) 'item_type': itemType,
      if (title != null) 'title': title,
      if (category != null) 'category': category,
      if (iconCodePoint != null) 'icon_code_point': iconCodePoint,
      if (encryptedPayload != null) 'encrypted_payload': encryptedPayload,
      if (expiryDateIso != null) 'expiry_date_iso': expiryDateIso,
      if (isExpiringSoon != null) 'is_expiring_soon': isExpiringSoon,
      if (hasReminder != null) 'has_reminder': hasReminder,
      if (isDecoy != null) 'is_decoy': isDecoy,
      if (syncUuid != null) 'sync_uuid': syncUuid,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (syncDirty != null) 'sync_dirty': syncDirty,
    });
  }

  VaultItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? itemType,
    Value<String>? title,
    Value<String>? category,
    Value<int>? iconCodePoint,
    Value<String>? encryptedPayload,
    Value<String?>? expiryDateIso,
    Value<bool>? isExpiringSoon,
    Value<bool>? hasReminder,
    Value<bool>? isDecoy,
    Value<String?>? syncUuid,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<bool>? syncDirty,
  }) {
    return VaultItemsCompanion(
      id: id ?? this.id,
      itemType: itemType ?? this.itemType,
      title: title ?? this.title,
      category: category ?? this.category,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      encryptedPayload: encryptedPayload ?? this.encryptedPayload,
      expiryDateIso: expiryDateIso ?? this.expiryDateIso,
      isExpiringSoon: isExpiringSoon ?? this.isExpiringSoon,
      hasReminder: hasReminder ?? this.hasReminder,
      isDecoy: isDecoy ?? this.isDecoy,
      syncUuid: syncUuid ?? this.syncUuid,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      syncDirty: syncDirty ?? this.syncDirty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (itemType.present) {
      map['item_type'] = Variable<String>(itemType.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (iconCodePoint.present) {
      map['icon_code_point'] = Variable<int>(iconCodePoint.value);
    }
    if (encryptedPayload.present) {
      map['encrypted_payload'] = Variable<String>(encryptedPayload.value);
    }
    if (expiryDateIso.present) {
      map['expiry_date_iso'] = Variable<String>(expiryDateIso.value);
    }
    if (isExpiringSoon.present) {
      map['is_expiring_soon'] = Variable<bool>(isExpiringSoon.value);
    }
    if (hasReminder.present) {
      map['has_reminder'] = Variable<bool>(hasReminder.value);
    }
    if (isDecoy.present) {
      map['is_decoy'] = Variable<bool>(isDecoy.value);
    }
    if (syncUuid.present) {
      map['sync_uuid'] = Variable<String>(syncUuid.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (syncDirty.present) {
      map['sync_dirty'] = Variable<bool>(syncDirty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VaultItemsCompanion(')
          ..write('id: $id, ')
          ..write('itemType: $itemType, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('encryptedPayload: $encryptedPayload, ')
          ..write('expiryDateIso: $expiryDateIso, ')
          ..write('isExpiringSoon: $isExpiringSoon, ')
          ..write('hasReminder: $hasReminder, ')
          ..write('isDecoy: $isDecoy, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }
}

class $VaultAttachmentsTable extends VaultAttachments
    with TableInfo<$VaultAttachmentsTable, VaultAttachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VaultAttachmentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _vaultItemIdMeta = const VerificationMeta(
    'vaultItemId',
  );
  @override
  late final GeneratedColumn<int> vaultItemId = GeneratedColumn<int>(
    'vault_item_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _byteSizeMeta = const VerificationMeta(
    'byteSize',
  );
  @override
  late final GeneratedColumn<int> byteSize = GeneratedColumn<int>(
    'byte_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _localEncPathMeta = const VerificationMeta(
    'localEncPath',
  );
  @override
  late final GeneratedColumn<String> localEncPath = GeneratedColumn<String>(
    'local_enc_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _blobUuidMeta = const VerificationMeta(
    'blobUuid',
  );
  @override
  late final GeneratedColumn<String> blobUuid = GeneratedColumn<String>(
    'blob_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ivBase64Meta = const VerificationMeta(
    'ivBase64',
  );
  @override
  late final GeneratedColumn<String> ivBase64 = GeneratedColumn<String>(
    'iv_base64',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authTagBase64Meta = const VerificationMeta(
    'authTagBase64',
  );
  @override
  late final GeneratedColumn<String> authTagBase64 = GeneratedColumn<String>(
    'auth_tag_base64',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncUuidMeta = const VerificationMeta(
    'syncUuid',
  );
  @override
  late final GeneratedColumn<String> syncUuid = GeneratedColumn<String>(
    'sync_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncDirtyMeta = const VerificationMeta(
    'syncDirty',
  );
  @override
  late final GeneratedColumn<bool> syncDirty = GeneratedColumn<bool>(
    'sync_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sync_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vaultItemId,
    transactionId,
    fileName,
    mimeType,
    byteSize,
    localEncPath,
    blobUuid,
    ivBase64,
    authTagBase64,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vault_attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<VaultAttachment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vault_item_id')) {
      context.handle(
        _vaultItemIdMeta,
        vaultItemId.isAcceptableOrUnknown(
          data['vault_item_id']!,
          _vaultItemIdMeta,
        ),
      );
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('byte_size')) {
      context.handle(
        _byteSizeMeta,
        byteSize.isAcceptableOrUnknown(data['byte_size']!, _byteSizeMeta),
      );
    }
    if (data.containsKey('local_enc_path')) {
      context.handle(
        _localEncPathMeta,
        localEncPath.isAcceptableOrUnknown(
          data['local_enc_path']!,
          _localEncPathMeta,
        ),
      );
    }
    if (data.containsKey('blob_uuid')) {
      context.handle(
        _blobUuidMeta,
        blobUuid.isAcceptableOrUnknown(data['blob_uuid']!, _blobUuidMeta),
      );
    }
    if (data.containsKey('iv_base64')) {
      context.handle(
        _ivBase64Meta,
        ivBase64.isAcceptableOrUnknown(data['iv_base64']!, _ivBase64Meta),
      );
    } else if (isInserting) {
      context.missing(_ivBase64Meta);
    }
    if (data.containsKey('auth_tag_base64')) {
      context.handle(
        _authTagBase64Meta,
        authTagBase64.isAcceptableOrUnknown(
          data['auth_tag_base64']!,
          _authTagBase64Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authTagBase64Meta);
    }
    if (data.containsKey('sync_uuid')) {
      context.handle(
        _syncUuidMeta,
        syncUuid.isAcceptableOrUnknown(data['sync_uuid']!, _syncUuidMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('sync_dirty')) {
      context.handle(
        _syncDirtyMeta,
        syncDirty.isAcceptableOrUnknown(data['sync_dirty']!, _syncDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VaultAttachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VaultAttachment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vaultItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vault_item_id'],
      ),
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      ),
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      byteSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}byte_size'],
      )!,
      localEncPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_enc_path'],
      ),
      blobUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blob_uuid'],
      ),
      ivBase64: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}iv_base64'],
      )!,
      authTagBase64: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auth_tag_base64'],
      )!,
      syncUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_uuid'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      syncDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sync_dirty'],
      )!,
    );
  }

  @override
  $VaultAttachmentsTable createAlias(String alias) {
    return $VaultAttachmentsTable(attachedDatabase, alias);
  }
}

class VaultAttachment extends DataClass implements Insertable<VaultAttachment> {
  final int id;
  final int? vaultItemId;
  final int? transactionId;
  final String fileName;
  final String mimeType;
  final int byteSize;
  final String? localEncPath;
  final String? blobUuid;
  final String ivBase64;
  final String authTagBase64;
  final String? syncUuid;
  final int updatedAtMs;
  final int? deletedAtMs;
  final bool syncDirty;
  const VaultAttachment({
    required this.id,
    this.vaultItemId,
    this.transactionId,
    required this.fileName,
    required this.mimeType,
    required this.byteSize,
    this.localEncPath,
    this.blobUuid,
    required this.ivBase64,
    required this.authTagBase64,
    this.syncUuid,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || vaultItemId != null) {
      map['vault_item_id'] = Variable<int>(vaultItemId);
    }
    if (!nullToAbsent || transactionId != null) {
      map['transaction_id'] = Variable<int>(transactionId);
    }
    map['file_name'] = Variable<String>(fileName);
    map['mime_type'] = Variable<String>(mimeType);
    map['byte_size'] = Variable<int>(byteSize);
    if (!nullToAbsent || localEncPath != null) {
      map['local_enc_path'] = Variable<String>(localEncPath);
    }
    if (!nullToAbsent || blobUuid != null) {
      map['blob_uuid'] = Variable<String>(blobUuid);
    }
    map['iv_base64'] = Variable<String>(ivBase64);
    map['auth_tag_base64'] = Variable<String>(authTagBase64);
    if (!nullToAbsent || syncUuid != null) {
      map['sync_uuid'] = Variable<String>(syncUuid);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['sync_dirty'] = Variable<bool>(syncDirty);
    return map;
  }

  VaultAttachmentsCompanion toCompanion(bool nullToAbsent) {
    return VaultAttachmentsCompanion(
      id: Value(id),
      vaultItemId: vaultItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(vaultItemId),
      transactionId: transactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionId),
      fileName: Value(fileName),
      mimeType: Value(mimeType),
      byteSize: Value(byteSize),
      localEncPath: localEncPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localEncPath),
      blobUuid: blobUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(blobUuid),
      ivBase64: Value(ivBase64),
      authTagBase64: Value(authTagBase64),
      syncUuid: syncUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(syncUuid),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      syncDirty: Value(syncDirty),
    );
  }

  factory VaultAttachment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VaultAttachment(
      id: serializer.fromJson<int>(json['id']),
      vaultItemId: serializer.fromJson<int?>(json['vaultItemId']),
      transactionId: serializer.fromJson<int?>(json['transactionId']),
      fileName: serializer.fromJson<String>(json['fileName']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      byteSize: serializer.fromJson<int>(json['byteSize']),
      localEncPath: serializer.fromJson<String?>(json['localEncPath']),
      blobUuid: serializer.fromJson<String?>(json['blobUuid']),
      ivBase64: serializer.fromJson<String>(json['ivBase64']),
      authTagBase64: serializer.fromJson<String>(json['authTagBase64']),
      syncUuid: serializer.fromJson<String?>(json['syncUuid']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      syncDirty: serializer.fromJson<bool>(json['syncDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vaultItemId': serializer.toJson<int?>(vaultItemId),
      'transactionId': serializer.toJson<int?>(transactionId),
      'fileName': serializer.toJson<String>(fileName),
      'mimeType': serializer.toJson<String>(mimeType),
      'byteSize': serializer.toJson<int>(byteSize),
      'localEncPath': serializer.toJson<String?>(localEncPath),
      'blobUuid': serializer.toJson<String?>(blobUuid),
      'ivBase64': serializer.toJson<String>(ivBase64),
      'authTagBase64': serializer.toJson<String>(authTagBase64),
      'syncUuid': serializer.toJson<String?>(syncUuid),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'syncDirty': serializer.toJson<bool>(syncDirty),
    };
  }

  VaultAttachment copyWith({
    int? id,
    Value<int?> vaultItemId = const Value.absent(),
    Value<int?> transactionId = const Value.absent(),
    String? fileName,
    String? mimeType,
    int? byteSize,
    Value<String?> localEncPath = const Value.absent(),
    Value<String?> blobUuid = const Value.absent(),
    String? ivBase64,
    String? authTagBase64,
    Value<String?> syncUuid = const Value.absent(),
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    bool? syncDirty,
  }) => VaultAttachment(
    id: id ?? this.id,
    vaultItemId: vaultItemId.present ? vaultItemId.value : this.vaultItemId,
    transactionId: transactionId.present
        ? transactionId.value
        : this.transactionId,
    fileName: fileName ?? this.fileName,
    mimeType: mimeType ?? this.mimeType,
    byteSize: byteSize ?? this.byteSize,
    localEncPath: localEncPath.present ? localEncPath.value : this.localEncPath,
    blobUuid: blobUuid.present ? blobUuid.value : this.blobUuid,
    ivBase64: ivBase64 ?? this.ivBase64,
    authTagBase64: authTagBase64 ?? this.authTagBase64,
    syncUuid: syncUuid.present ? syncUuid.value : this.syncUuid,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    syncDirty: syncDirty ?? this.syncDirty,
  );
  VaultAttachment copyWithCompanion(VaultAttachmentsCompanion data) {
    return VaultAttachment(
      id: data.id.present ? data.id.value : this.id,
      vaultItemId: data.vaultItemId.present
          ? data.vaultItemId.value
          : this.vaultItemId,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      byteSize: data.byteSize.present ? data.byteSize.value : this.byteSize,
      localEncPath: data.localEncPath.present
          ? data.localEncPath.value
          : this.localEncPath,
      blobUuid: data.blobUuid.present ? data.blobUuid.value : this.blobUuid,
      ivBase64: data.ivBase64.present ? data.ivBase64.value : this.ivBase64,
      authTagBase64: data.authTagBase64.present
          ? data.authTagBase64.value
          : this.authTagBase64,
      syncUuid: data.syncUuid.present ? data.syncUuid.value : this.syncUuid,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      syncDirty: data.syncDirty.present ? data.syncDirty.value : this.syncDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VaultAttachment(')
          ..write('id: $id, ')
          ..write('vaultItemId: $vaultItemId, ')
          ..write('transactionId: $transactionId, ')
          ..write('fileName: $fileName, ')
          ..write('mimeType: $mimeType, ')
          ..write('byteSize: $byteSize, ')
          ..write('localEncPath: $localEncPath, ')
          ..write('blobUuid: $blobUuid, ')
          ..write('ivBase64: $ivBase64, ')
          ..write('authTagBase64: $authTagBase64, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vaultItemId,
    transactionId,
    fileName,
    mimeType,
    byteSize,
    localEncPath,
    blobUuid,
    ivBase64,
    authTagBase64,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VaultAttachment &&
          other.id == this.id &&
          other.vaultItemId == this.vaultItemId &&
          other.transactionId == this.transactionId &&
          other.fileName == this.fileName &&
          other.mimeType == this.mimeType &&
          other.byteSize == this.byteSize &&
          other.localEncPath == this.localEncPath &&
          other.blobUuid == this.blobUuid &&
          other.ivBase64 == this.ivBase64 &&
          other.authTagBase64 == this.authTagBase64 &&
          other.syncUuid == this.syncUuid &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.syncDirty == this.syncDirty);
}

class VaultAttachmentsCompanion extends UpdateCompanion<VaultAttachment> {
  final Value<int> id;
  final Value<int?> vaultItemId;
  final Value<int?> transactionId;
  final Value<String> fileName;
  final Value<String> mimeType;
  final Value<int> byteSize;
  final Value<String?> localEncPath;
  final Value<String?> blobUuid;
  final Value<String> ivBase64;
  final Value<String> authTagBase64;
  final Value<String?> syncUuid;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<bool> syncDirty;
  const VaultAttachmentsCompanion({
    this.id = const Value.absent(),
    this.vaultItemId = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.fileName = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.byteSize = const Value.absent(),
    this.localEncPath = const Value.absent(),
    this.blobUuid = const Value.absent(),
    this.ivBase64 = const Value.absent(),
    this.authTagBase64 = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  });
  VaultAttachmentsCompanion.insert({
    this.id = const Value.absent(),
    this.vaultItemId = const Value.absent(),
    this.transactionId = const Value.absent(),
    required String fileName,
    required String mimeType,
    this.byteSize = const Value.absent(),
    this.localEncPath = const Value.absent(),
    this.blobUuid = const Value.absent(),
    required String ivBase64,
    required String authTagBase64,
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  }) : fileName = Value(fileName),
       mimeType = Value(mimeType),
       ivBase64 = Value(ivBase64),
       authTagBase64 = Value(authTagBase64);
  static Insertable<VaultAttachment> custom({
    Expression<int>? id,
    Expression<int>? vaultItemId,
    Expression<int>? transactionId,
    Expression<String>? fileName,
    Expression<String>? mimeType,
    Expression<int>? byteSize,
    Expression<String>? localEncPath,
    Expression<String>? blobUuid,
    Expression<String>? ivBase64,
    Expression<String>? authTagBase64,
    Expression<String>? syncUuid,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<bool>? syncDirty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultItemId != null) 'vault_item_id': vaultItemId,
      if (transactionId != null) 'transaction_id': transactionId,
      if (fileName != null) 'file_name': fileName,
      if (mimeType != null) 'mime_type': mimeType,
      if (byteSize != null) 'byte_size': byteSize,
      if (localEncPath != null) 'local_enc_path': localEncPath,
      if (blobUuid != null) 'blob_uuid': blobUuid,
      if (ivBase64 != null) 'iv_base64': ivBase64,
      if (authTagBase64 != null) 'auth_tag_base64': authTagBase64,
      if (syncUuid != null) 'sync_uuid': syncUuid,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (syncDirty != null) 'sync_dirty': syncDirty,
    });
  }

  VaultAttachmentsCompanion copyWith({
    Value<int>? id,
    Value<int?>? vaultItemId,
    Value<int?>? transactionId,
    Value<String>? fileName,
    Value<String>? mimeType,
    Value<int>? byteSize,
    Value<String?>? localEncPath,
    Value<String?>? blobUuid,
    Value<String>? ivBase64,
    Value<String>? authTagBase64,
    Value<String?>? syncUuid,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<bool>? syncDirty,
  }) {
    return VaultAttachmentsCompanion(
      id: id ?? this.id,
      vaultItemId: vaultItemId ?? this.vaultItemId,
      transactionId: transactionId ?? this.transactionId,
      fileName: fileName ?? this.fileName,
      mimeType: mimeType ?? this.mimeType,
      byteSize: byteSize ?? this.byteSize,
      localEncPath: localEncPath ?? this.localEncPath,
      blobUuid: blobUuid ?? this.blobUuid,
      ivBase64: ivBase64 ?? this.ivBase64,
      authTagBase64: authTagBase64 ?? this.authTagBase64,
      syncUuid: syncUuid ?? this.syncUuid,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      syncDirty: syncDirty ?? this.syncDirty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vaultItemId.present) {
      map['vault_item_id'] = Variable<int>(vaultItemId.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (byteSize.present) {
      map['byte_size'] = Variable<int>(byteSize.value);
    }
    if (localEncPath.present) {
      map['local_enc_path'] = Variable<String>(localEncPath.value);
    }
    if (blobUuid.present) {
      map['blob_uuid'] = Variable<String>(blobUuid.value);
    }
    if (ivBase64.present) {
      map['iv_base64'] = Variable<String>(ivBase64.value);
    }
    if (authTagBase64.present) {
      map['auth_tag_base64'] = Variable<String>(authTagBase64.value);
    }
    if (syncUuid.present) {
      map['sync_uuid'] = Variable<String>(syncUuid.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (syncDirty.present) {
      map['sync_dirty'] = Variable<bool>(syncDirty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VaultAttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('vaultItemId: $vaultItemId, ')
          ..write('transactionId: $transactionId, ')
          ..write('fileName: $fileName, ')
          ..write('mimeType: $mimeType, ')
          ..write('byteSize: $byteSize, ')
          ..write('localEncPath: $localEncPath, ')
          ..write('blobUuid: $blobUuid, ')
          ..write('ivBase64: $ivBase64, ')
          ..write('authTagBase64: $authTagBase64, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityUuidMeta = const VerificationMeta(
    'entityUuid',
  );
  @override
  late final GeneratedColumn<String> entityUuid = GeneratedColumn<String>(
    'entity_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hlcTimestampMeta = const VerificationMeta(
    'hlcTimestamp',
  );
  @override
  late final GeneratedColumn<String> hlcTimestamp = GeneratedColumn<String>(
    'hlc_timestamp',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityType,
    entityUuid,
    operation,
    payloadJson,
    hlcTimestamp,
    createdAtMs,
    attempts,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_uuid')) {
      context.handle(
        _entityUuidMeta,
        entityUuid.isAcceptableOrUnknown(data['entity_uuid']!, _entityUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_entityUuidMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('hlc_timestamp')) {
      context.handle(
        _hlcTimestampMeta,
        hlcTimestamp.isAcceptableOrUnknown(
          data['hlc_timestamp']!,
          _hlcTimestampMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_hlcTimestampMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncOutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_uuid'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      hlcTimestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc_timestamp'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxData extends DataClass implements Insertable<SyncOutboxData> {
  final int id;
  final String entityType;
  final String entityUuid;
  final String operation;
  final String payloadJson;
  final String hlcTimestamp;
  final int createdAtMs;
  final int attempts;
  const SyncOutboxData({
    required this.id,
    required this.entityType,
    required this.entityUuid,
    required this.operation,
    required this.payloadJson,
    required this.hlcTimestamp,
    required this.createdAtMs,
    required this.attempts,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_uuid'] = Variable<String>(entityUuid);
    map['operation'] = Variable<String>(operation);
    map['payload_json'] = Variable<String>(payloadJson);
    map['hlc_timestamp'] = Variable<String>(hlcTimestamp);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['attempts'] = Variable<int>(attempts);
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityUuid: Value(entityUuid),
      operation: Value(operation),
      payloadJson: Value(payloadJson),
      hlcTimestamp: Value(hlcTimestamp),
      createdAtMs: Value(createdAtMs),
      attempts: Value(attempts),
    );
  }

  factory SyncOutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxData(
      id: serializer.fromJson<int>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityUuid: serializer.fromJson<String>(json['entityUuid']),
      operation: serializer.fromJson<String>(json['operation']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      hlcTimestamp: serializer.fromJson<String>(json['hlcTimestamp']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      attempts: serializer.fromJson<int>(json['attempts']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityUuid': serializer.toJson<String>(entityUuid),
      'operation': serializer.toJson<String>(operation),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'hlcTimestamp': serializer.toJson<String>(hlcTimestamp),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'attempts': serializer.toJson<int>(attempts),
    };
  }

  SyncOutboxData copyWith({
    int? id,
    String? entityType,
    String? entityUuid,
    String? operation,
    String? payloadJson,
    String? hlcTimestamp,
    int? createdAtMs,
    int? attempts,
  }) => SyncOutboxData(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityUuid: entityUuid ?? this.entityUuid,
    operation: operation ?? this.operation,
    payloadJson: payloadJson ?? this.payloadJson,
    hlcTimestamp: hlcTimestamp ?? this.hlcTimestamp,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    attempts: attempts ?? this.attempts,
  );
  SyncOutboxData copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxData(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityUuid: data.entityUuid.present
          ? data.entityUuid.value
          : this.entityUuid,
      operation: data.operation.present ? data.operation.value : this.operation,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      hlcTimestamp: data.hlcTimestamp.present
          ? data.hlcTimestamp.value
          : this.hlcTimestamp,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxData(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityUuid: $entityUuid, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('hlcTimestamp: $hlcTimestamp, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('attempts: $attempts')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entityType,
    entityUuid,
    operation,
    payloadJson,
    hlcTimestamp,
    createdAtMs,
    attempts,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxData &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityUuid == this.entityUuid &&
          other.operation == this.operation &&
          other.payloadJson == this.payloadJson &&
          other.hlcTimestamp == this.hlcTimestamp &&
          other.createdAtMs == this.createdAtMs &&
          other.attempts == this.attempts);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxData> {
  final Value<int> id;
  final Value<String> entityType;
  final Value<String> entityUuid;
  final Value<String> operation;
  final Value<String> payloadJson;
  final Value<String> hlcTimestamp;
  final Value<int> createdAtMs;
  final Value<int> attempts;
  const SyncOutboxCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityUuid = const Value.absent(),
    this.operation = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.hlcTimestamp = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.attempts = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    this.id = const Value.absent(),
    required String entityType,
    required String entityUuid,
    required String operation,
    required String payloadJson,
    required String hlcTimestamp,
    required int createdAtMs,
    this.attempts = const Value.absent(),
  }) : entityType = Value(entityType),
       entityUuid = Value(entityUuid),
       operation = Value(operation),
       payloadJson = Value(payloadJson),
       hlcTimestamp = Value(hlcTimestamp),
       createdAtMs = Value(createdAtMs);
  static Insertable<SyncOutboxData> custom({
    Expression<int>? id,
    Expression<String>? entityType,
    Expression<String>? entityUuid,
    Expression<String>? operation,
    Expression<String>? payloadJson,
    Expression<String>? hlcTimestamp,
    Expression<int>? createdAtMs,
    Expression<int>? attempts,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityUuid != null) 'entity_uuid': entityUuid,
      if (operation != null) 'operation': operation,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (hlcTimestamp != null) 'hlc_timestamp': hlcTimestamp,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (attempts != null) 'attempts': attempts,
    });
  }

  SyncOutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? entityType,
    Value<String>? entityUuid,
    Value<String>? operation,
    Value<String>? payloadJson,
    Value<String>? hlcTimestamp,
    Value<int>? createdAtMs,
    Value<int>? attempts,
  }) {
    return SyncOutboxCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityUuid: entityUuid ?? this.entityUuid,
      operation: operation ?? this.operation,
      payloadJson: payloadJson ?? this.payloadJson,
      hlcTimestamp: hlcTimestamp ?? this.hlcTimestamp,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      attempts: attempts ?? this.attempts,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityUuid.present) {
      map['entity_uuid'] = Variable<String>(entityUuid.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (hlcTimestamp.present) {
      map['hlc_timestamp'] = Variable<String>(hlcTimestamp.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityUuid: $entityUuid, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('hlcTimestamp: $hlcTimestamp, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('attempts: $attempts')
          ..write(')'))
        .toString();
  }
}

class $MerchantRulesTable extends MerchantRules
    with TableInfo<$MerchantRulesTable, MerchantRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MerchantRulesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _normalizedMerchantMeta =
      const VerificationMeta('normalizedMerchant');
  @override
  late final GeneratedColumn<String> normalizedMerchant =
      GeneratedColumn<String>(
        'normalized_merchant',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
      );
  static const VerificationMeta _displayTitleMeta = const VerificationMeta(
    'displayTitle',
  );
  @override
  late final GeneratedColumn<String> displayTitle = GeneratedColumn<String>(
    'display_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryKeyMeta = const VerificationMeta(
    'categoryKey',
  );
  @override
  late final GeneratedColumn<String> categoryKey = GeneratedColumn<String>(
    'category_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultModeMeta = const VerificationMeta(
    'defaultMode',
  );
  @override
  late final GeneratedColumn<String> defaultMode = GeneratedColumn<String>(
    'default_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('UPI'),
  );
  static const VerificationMeta _usageCountMeta = const VerificationMeta(
    'usageCount',
  );
  @override
  late final GeneratedColumn<int> usageCount = GeneratedColumn<int>(
    'usage_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    normalizedMerchant,
    displayTitle,
    categoryKey,
    defaultMode,
    usageCount,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'merchant_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<MerchantRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('normalized_merchant')) {
      context.handle(
        _normalizedMerchantMeta,
        normalizedMerchant.isAcceptableOrUnknown(
          data['normalized_merchant']!,
          _normalizedMerchantMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedMerchantMeta);
    }
    if (data.containsKey('display_title')) {
      context.handle(
        _displayTitleMeta,
        displayTitle.isAcceptableOrUnknown(
          data['display_title']!,
          _displayTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayTitleMeta);
    }
    if (data.containsKey('category_key')) {
      context.handle(
        _categoryKeyMeta,
        categoryKey.isAcceptableOrUnknown(
          data['category_key']!,
          _categoryKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryKeyMeta);
    }
    if (data.containsKey('default_mode')) {
      context.handle(
        _defaultModeMeta,
        defaultMode.isAcceptableOrUnknown(
          data['default_mode']!,
          _defaultModeMeta,
        ),
      );
    }
    if (data.containsKey('usage_count')) {
      context.handle(
        _usageCountMeta,
        usageCount.isAcceptableOrUnknown(data['usage_count']!, _usageCountMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MerchantRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MerchantRule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      normalizedMerchant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_merchant'],
      )!,
      displayTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_title'],
      )!,
      categoryKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_key'],
      )!,
      defaultMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_mode'],
      )!,
      usageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usage_count'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $MerchantRulesTable createAlias(String alias) {
    return $MerchantRulesTable(attachedDatabase, alias);
  }
}

class MerchantRule extends DataClass implements Insertable<MerchantRule> {
  final int id;
  final String normalizedMerchant;
  final String displayTitle;
  final String categoryKey;
  final String defaultMode;
  final int usageCount;
  final int updatedAtMs;
  const MerchantRule({
    required this.id,
    required this.normalizedMerchant,
    required this.displayTitle,
    required this.categoryKey,
    required this.defaultMode,
    required this.usageCount,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['normalized_merchant'] = Variable<String>(normalizedMerchant);
    map['display_title'] = Variable<String>(displayTitle);
    map['category_key'] = Variable<String>(categoryKey);
    map['default_mode'] = Variable<String>(defaultMode);
    map['usage_count'] = Variable<int>(usageCount);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  MerchantRulesCompanion toCompanion(bool nullToAbsent) {
    return MerchantRulesCompanion(
      id: Value(id),
      normalizedMerchant: Value(normalizedMerchant),
      displayTitle: Value(displayTitle),
      categoryKey: Value(categoryKey),
      defaultMode: Value(defaultMode),
      usageCount: Value(usageCount),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory MerchantRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MerchantRule(
      id: serializer.fromJson<int>(json['id']),
      normalizedMerchant: serializer.fromJson<String>(
        json['normalizedMerchant'],
      ),
      displayTitle: serializer.fromJson<String>(json['displayTitle']),
      categoryKey: serializer.fromJson<String>(json['categoryKey']),
      defaultMode: serializer.fromJson<String>(json['defaultMode']),
      usageCount: serializer.fromJson<int>(json['usageCount']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'normalizedMerchant': serializer.toJson<String>(normalizedMerchant),
      'displayTitle': serializer.toJson<String>(displayTitle),
      'categoryKey': serializer.toJson<String>(categoryKey),
      'defaultMode': serializer.toJson<String>(defaultMode),
      'usageCount': serializer.toJson<int>(usageCount),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  MerchantRule copyWith({
    int? id,
    String? normalizedMerchant,
    String? displayTitle,
    String? categoryKey,
    String? defaultMode,
    int? usageCount,
    int? updatedAtMs,
  }) => MerchantRule(
    id: id ?? this.id,
    normalizedMerchant: normalizedMerchant ?? this.normalizedMerchant,
    displayTitle: displayTitle ?? this.displayTitle,
    categoryKey: categoryKey ?? this.categoryKey,
    defaultMode: defaultMode ?? this.defaultMode,
    usageCount: usageCount ?? this.usageCount,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  MerchantRule copyWithCompanion(MerchantRulesCompanion data) {
    return MerchantRule(
      id: data.id.present ? data.id.value : this.id,
      normalizedMerchant: data.normalizedMerchant.present
          ? data.normalizedMerchant.value
          : this.normalizedMerchant,
      displayTitle: data.displayTitle.present
          ? data.displayTitle.value
          : this.displayTitle,
      categoryKey: data.categoryKey.present
          ? data.categoryKey.value
          : this.categoryKey,
      defaultMode: data.defaultMode.present
          ? data.defaultMode.value
          : this.defaultMode,
      usageCount: data.usageCount.present
          ? data.usageCount.value
          : this.usageCount,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MerchantRule(')
          ..write('id: $id, ')
          ..write('normalizedMerchant: $normalizedMerchant, ')
          ..write('displayTitle: $displayTitle, ')
          ..write('categoryKey: $categoryKey, ')
          ..write('defaultMode: $defaultMode, ')
          ..write('usageCount: $usageCount, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    normalizedMerchant,
    displayTitle,
    categoryKey,
    defaultMode,
    usageCount,
    updatedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MerchantRule &&
          other.id == this.id &&
          other.normalizedMerchant == this.normalizedMerchant &&
          other.displayTitle == this.displayTitle &&
          other.categoryKey == this.categoryKey &&
          other.defaultMode == this.defaultMode &&
          other.usageCount == this.usageCount &&
          other.updatedAtMs == this.updatedAtMs);
}

class MerchantRulesCompanion extends UpdateCompanion<MerchantRule> {
  final Value<int> id;
  final Value<String> normalizedMerchant;
  final Value<String> displayTitle;
  final Value<String> categoryKey;
  final Value<String> defaultMode;
  final Value<int> usageCount;
  final Value<int> updatedAtMs;
  const MerchantRulesCompanion({
    this.id = const Value.absent(),
    this.normalizedMerchant = const Value.absent(),
    this.displayTitle = const Value.absent(),
    this.categoryKey = const Value.absent(),
    this.defaultMode = const Value.absent(),
    this.usageCount = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
  });
  MerchantRulesCompanion.insert({
    this.id = const Value.absent(),
    required String normalizedMerchant,
    required String displayTitle,
    required String categoryKey,
    this.defaultMode = const Value.absent(),
    this.usageCount = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
  }) : normalizedMerchant = Value(normalizedMerchant),
       displayTitle = Value(displayTitle),
       categoryKey = Value(categoryKey);
  static Insertable<MerchantRule> custom({
    Expression<int>? id,
    Expression<String>? normalizedMerchant,
    Expression<String>? displayTitle,
    Expression<String>? categoryKey,
    Expression<String>? defaultMode,
    Expression<int>? usageCount,
    Expression<int>? updatedAtMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (normalizedMerchant != null) 'normalized_merchant': normalizedMerchant,
      if (displayTitle != null) 'display_title': displayTitle,
      if (categoryKey != null) 'category_key': categoryKey,
      if (defaultMode != null) 'default_mode': defaultMode,
      if (usageCount != null) 'usage_count': usageCount,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
    });
  }

  MerchantRulesCompanion copyWith({
    Value<int>? id,
    Value<String>? normalizedMerchant,
    Value<String>? displayTitle,
    Value<String>? categoryKey,
    Value<String>? defaultMode,
    Value<int>? usageCount,
    Value<int>? updatedAtMs,
  }) {
    return MerchantRulesCompanion(
      id: id ?? this.id,
      normalizedMerchant: normalizedMerchant ?? this.normalizedMerchant,
      displayTitle: displayTitle ?? this.displayTitle,
      categoryKey: categoryKey ?? this.categoryKey,
      defaultMode: defaultMode ?? this.defaultMode,
      usageCount: usageCount ?? this.usageCount,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (normalizedMerchant.present) {
      map['normalized_merchant'] = Variable<String>(normalizedMerchant.value);
    }
    if (displayTitle.present) {
      map['display_title'] = Variable<String>(displayTitle.value);
    }
    if (categoryKey.present) {
      map['category_key'] = Variable<String>(categoryKey.value);
    }
    if (defaultMode.present) {
      map['default_mode'] = Variable<String>(defaultMode.value);
    }
    if (usageCount.present) {
      map['usage_count'] = Variable<int>(usageCount.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MerchantRulesCompanion(')
          ..write('id: $id, ')
          ..write('normalizedMerchant: $normalizedMerchant, ')
          ..write('displayTitle: $displayTitle, ')
          ..write('categoryKey: $categoryKey, ')
          ..write('defaultMode: $defaultMode, ')
          ..write('usageCount: $usageCount, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }
}

class $LifeGoalsTable extends LifeGoals
    with TableInfo<$LifeGoalsTable, LifeGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LifeGoalsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetAmountMeta = const VerificationMeta(
    'targetAmount',
  );
  @override
  late final GeneratedColumn<double> targetAmount = GeneratedColumn<double>(
    'target_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _savedAmountMeta = const VerificationMeta(
    'savedAmount',
  );
  @override
  late final GeneratedColumn<double> savedAmount = GeneratedColumn<double>(
    'saved_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _monthlyContributionMeta =
      const VerificationMeta('monthlyContribution');
  @override
  late final GeneratedColumn<double> monthlyContribution =
      GeneratedColumn<double>(
        'monthly_contribution',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _targetDateIsoMeta = const VerificationMeta(
    'targetDateIso',
  );
  @override
  late final GeneratedColumn<String> targetDateIso = GeneratedColumn<String>(
    'target_date_iso',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkedHabitIdMeta = const VerificationMeta(
    'linkedHabitId',
  );
  @override
  late final GeneratedColumn<int> linkedHabitId = GeneratedColumn<int>(
    'linked_habit_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roundUpEnabledMeta = const VerificationMeta(
    'roundUpEnabled',
  );
  @override
  late final GeneratedColumn<bool> roundUpEnabled = GeneratedColumn<bool>(
    'round_up_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("round_up_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _colorValueMeta = const VerificationMeta(
    'colorValue',
  );
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconCodePointMeta = const VerificationMeta(
    'iconCodePoint',
  );
  @override
  late final GeneratedColumn<int> iconCodePoint = GeneratedColumn<int>(
    'icon_code_point',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncUuidMeta = const VerificationMeta(
    'syncUuid',
  );
  @override
  late final GeneratedColumn<String> syncUuid = GeneratedColumn<String>(
    'sync_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncDirtyMeta = const VerificationMeta(
    'syncDirty',
  );
  @override
  late final GeneratedColumn<bool> syncDirty = GeneratedColumn<bool>(
    'sync_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sync_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    kind,
    targetAmount,
    savedAmount,
    monthlyContribution,
    targetDateIso,
    linkedHabitId,
    roundUpEnabled,
    colorValue,
    iconCodePoint,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'life_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<LifeGoal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('target_amount')) {
      context.handle(
        _targetAmountMeta,
        targetAmount.isAcceptableOrUnknown(
          data['target_amount']!,
          _targetAmountMeta,
        ),
      );
    }
    if (data.containsKey('saved_amount')) {
      context.handle(
        _savedAmountMeta,
        savedAmount.isAcceptableOrUnknown(
          data['saved_amount']!,
          _savedAmountMeta,
        ),
      );
    }
    if (data.containsKey('monthly_contribution')) {
      context.handle(
        _monthlyContributionMeta,
        monthlyContribution.isAcceptableOrUnknown(
          data['monthly_contribution']!,
          _monthlyContributionMeta,
        ),
      );
    }
    if (data.containsKey('target_date_iso')) {
      context.handle(
        _targetDateIsoMeta,
        targetDateIso.isAcceptableOrUnknown(
          data['target_date_iso']!,
          _targetDateIsoMeta,
        ),
      );
    }
    if (data.containsKey('linked_habit_id')) {
      context.handle(
        _linkedHabitIdMeta,
        linkedHabitId.isAcceptableOrUnknown(
          data['linked_habit_id']!,
          _linkedHabitIdMeta,
        ),
      );
    }
    if (data.containsKey('round_up_enabled')) {
      context.handle(
        _roundUpEnabledMeta,
        roundUpEnabled.isAcceptableOrUnknown(
          data['round_up_enabled']!,
          _roundUpEnabledMeta,
        ),
      );
    }
    if (data.containsKey('color_value')) {
      context.handle(
        _colorValueMeta,
        colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta),
      );
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('icon_code_point')) {
      context.handle(
        _iconCodePointMeta,
        iconCodePoint.isAcceptableOrUnknown(
          data['icon_code_point']!,
          _iconCodePointMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_iconCodePointMeta);
    }
    if (data.containsKey('sync_uuid')) {
      context.handle(
        _syncUuidMeta,
        syncUuid.isAcceptableOrUnknown(data['sync_uuid']!, _syncUuidMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('sync_dirty')) {
      context.handle(
        _syncDirtyMeta,
        syncDirty.isAcceptableOrUnknown(data['sync_dirty']!, _syncDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LifeGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LifeGoal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      targetAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_amount'],
      )!,
      savedAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}saved_amount'],
      )!,
      monthlyContribution: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monthly_contribution'],
      )!,
      targetDateIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_date_iso'],
      ),
      linkedHabitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}linked_habit_id'],
      ),
      roundUpEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}round_up_enabled'],
      )!,
      colorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_value'],
      )!,
      iconCodePoint: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}icon_code_point'],
      )!,
      syncUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_uuid'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      syncDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sync_dirty'],
      )!,
    );
  }

  @override
  $LifeGoalsTable createAlias(String alias) {
    return $LifeGoalsTable(attachedDatabase, alias);
  }
}

class LifeGoal extends DataClass implements Insertable<LifeGoal> {
  final int id;
  final String title;
  final String kind;
  final double targetAmount;
  final double savedAmount;
  final double monthlyContribution;
  final String? targetDateIso;
  final int? linkedHabitId;
  final bool roundUpEnabled;
  final int colorValue;
  final int iconCodePoint;
  final String? syncUuid;
  final int updatedAtMs;
  final int? deletedAtMs;
  final bool syncDirty;
  const LifeGoal({
    required this.id,
    required this.title,
    required this.kind,
    required this.targetAmount,
    required this.savedAmount,
    required this.monthlyContribution,
    this.targetDateIso,
    this.linkedHabitId,
    required this.roundUpEnabled,
    required this.colorValue,
    required this.iconCodePoint,
    this.syncUuid,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['kind'] = Variable<String>(kind);
    map['target_amount'] = Variable<double>(targetAmount);
    map['saved_amount'] = Variable<double>(savedAmount);
    map['monthly_contribution'] = Variable<double>(monthlyContribution);
    if (!nullToAbsent || targetDateIso != null) {
      map['target_date_iso'] = Variable<String>(targetDateIso);
    }
    if (!nullToAbsent || linkedHabitId != null) {
      map['linked_habit_id'] = Variable<int>(linkedHabitId);
    }
    map['round_up_enabled'] = Variable<bool>(roundUpEnabled);
    map['color_value'] = Variable<int>(colorValue);
    map['icon_code_point'] = Variable<int>(iconCodePoint);
    if (!nullToAbsent || syncUuid != null) {
      map['sync_uuid'] = Variable<String>(syncUuid);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['sync_dirty'] = Variable<bool>(syncDirty);
    return map;
  }

  LifeGoalsCompanion toCompanion(bool nullToAbsent) {
    return LifeGoalsCompanion(
      id: Value(id),
      title: Value(title),
      kind: Value(kind),
      targetAmount: Value(targetAmount),
      savedAmount: Value(savedAmount),
      monthlyContribution: Value(monthlyContribution),
      targetDateIso: targetDateIso == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDateIso),
      linkedHabitId: linkedHabitId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedHabitId),
      roundUpEnabled: Value(roundUpEnabled),
      colorValue: Value(colorValue),
      iconCodePoint: Value(iconCodePoint),
      syncUuid: syncUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(syncUuid),
      updatedAtMs: Value(updatedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      syncDirty: Value(syncDirty),
    );
  }

  factory LifeGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LifeGoal(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      kind: serializer.fromJson<String>(json['kind']),
      targetAmount: serializer.fromJson<double>(json['targetAmount']),
      savedAmount: serializer.fromJson<double>(json['savedAmount']),
      monthlyContribution: serializer.fromJson<double>(
        json['monthlyContribution'],
      ),
      targetDateIso: serializer.fromJson<String?>(json['targetDateIso']),
      linkedHabitId: serializer.fromJson<int?>(json['linkedHabitId']),
      roundUpEnabled: serializer.fromJson<bool>(json['roundUpEnabled']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      iconCodePoint: serializer.fromJson<int>(json['iconCodePoint']),
      syncUuid: serializer.fromJson<String?>(json['syncUuid']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      syncDirty: serializer.fromJson<bool>(json['syncDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'kind': serializer.toJson<String>(kind),
      'targetAmount': serializer.toJson<double>(targetAmount),
      'savedAmount': serializer.toJson<double>(savedAmount),
      'monthlyContribution': serializer.toJson<double>(monthlyContribution),
      'targetDateIso': serializer.toJson<String?>(targetDateIso),
      'linkedHabitId': serializer.toJson<int?>(linkedHabitId),
      'roundUpEnabled': serializer.toJson<bool>(roundUpEnabled),
      'colorValue': serializer.toJson<int>(colorValue),
      'iconCodePoint': serializer.toJson<int>(iconCodePoint),
      'syncUuid': serializer.toJson<String?>(syncUuid),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'syncDirty': serializer.toJson<bool>(syncDirty),
    };
  }

  LifeGoal copyWith({
    int? id,
    String? title,
    String? kind,
    double? targetAmount,
    double? savedAmount,
    double? monthlyContribution,
    Value<String?> targetDateIso = const Value.absent(),
    Value<int?> linkedHabitId = const Value.absent(),
    bool? roundUpEnabled,
    int? colorValue,
    int? iconCodePoint,
    Value<String?> syncUuid = const Value.absent(),
    int? updatedAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
    bool? syncDirty,
  }) => LifeGoal(
    id: id ?? this.id,
    title: title ?? this.title,
    kind: kind ?? this.kind,
    targetAmount: targetAmount ?? this.targetAmount,
    savedAmount: savedAmount ?? this.savedAmount,
    monthlyContribution: monthlyContribution ?? this.monthlyContribution,
    targetDateIso: targetDateIso.present
        ? targetDateIso.value
        : this.targetDateIso,
    linkedHabitId: linkedHabitId.present
        ? linkedHabitId.value
        : this.linkedHabitId,
    roundUpEnabled: roundUpEnabled ?? this.roundUpEnabled,
    colorValue: colorValue ?? this.colorValue,
    iconCodePoint: iconCodePoint ?? this.iconCodePoint,
    syncUuid: syncUuid.present ? syncUuid.value : this.syncUuid,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    syncDirty: syncDirty ?? this.syncDirty,
  );
  LifeGoal copyWithCompanion(LifeGoalsCompanion data) {
    return LifeGoal(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      kind: data.kind.present ? data.kind.value : this.kind,
      targetAmount: data.targetAmount.present
          ? data.targetAmount.value
          : this.targetAmount,
      savedAmount: data.savedAmount.present
          ? data.savedAmount.value
          : this.savedAmount,
      monthlyContribution: data.monthlyContribution.present
          ? data.monthlyContribution.value
          : this.monthlyContribution,
      targetDateIso: data.targetDateIso.present
          ? data.targetDateIso.value
          : this.targetDateIso,
      linkedHabitId: data.linkedHabitId.present
          ? data.linkedHabitId.value
          : this.linkedHabitId,
      roundUpEnabled: data.roundUpEnabled.present
          ? data.roundUpEnabled.value
          : this.roundUpEnabled,
      colorValue: data.colorValue.present
          ? data.colorValue.value
          : this.colorValue,
      iconCodePoint: data.iconCodePoint.present
          ? data.iconCodePoint.value
          : this.iconCodePoint,
      syncUuid: data.syncUuid.present ? data.syncUuid.value : this.syncUuid,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      syncDirty: data.syncDirty.present ? data.syncDirty.value : this.syncDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LifeGoal(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('savedAmount: $savedAmount, ')
          ..write('monthlyContribution: $monthlyContribution, ')
          ..write('targetDateIso: $targetDateIso, ')
          ..write('linkedHabitId: $linkedHabitId, ')
          ..write('roundUpEnabled: $roundUpEnabled, ')
          ..write('colorValue: $colorValue, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    kind,
    targetAmount,
    savedAmount,
    monthlyContribution,
    targetDateIso,
    linkedHabitId,
    roundUpEnabled,
    colorValue,
    iconCodePoint,
    syncUuid,
    updatedAtMs,
    deletedAtMs,
    syncDirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LifeGoal &&
          other.id == this.id &&
          other.title == this.title &&
          other.kind == this.kind &&
          other.targetAmount == this.targetAmount &&
          other.savedAmount == this.savedAmount &&
          other.monthlyContribution == this.monthlyContribution &&
          other.targetDateIso == this.targetDateIso &&
          other.linkedHabitId == this.linkedHabitId &&
          other.roundUpEnabled == this.roundUpEnabled &&
          other.colorValue == this.colorValue &&
          other.iconCodePoint == this.iconCodePoint &&
          other.syncUuid == this.syncUuid &&
          other.updatedAtMs == this.updatedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.syncDirty == this.syncDirty);
}

class LifeGoalsCompanion extends UpdateCompanion<LifeGoal> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> kind;
  final Value<double> targetAmount;
  final Value<double> savedAmount;
  final Value<double> monthlyContribution;
  final Value<String?> targetDateIso;
  final Value<int?> linkedHabitId;
  final Value<bool> roundUpEnabled;
  final Value<int> colorValue;
  final Value<int> iconCodePoint;
  final Value<String?> syncUuid;
  final Value<int> updatedAtMs;
  final Value<int?> deletedAtMs;
  final Value<bool> syncDirty;
  const LifeGoalsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.kind = const Value.absent(),
    this.targetAmount = const Value.absent(),
    this.savedAmount = const Value.absent(),
    this.monthlyContribution = const Value.absent(),
    this.targetDateIso = const Value.absent(),
    this.linkedHabitId = const Value.absent(),
    this.roundUpEnabled = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.iconCodePoint = const Value.absent(),
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  });
  LifeGoalsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String kind,
    this.targetAmount = const Value.absent(),
    this.savedAmount = const Value.absent(),
    this.monthlyContribution = const Value.absent(),
    this.targetDateIso = const Value.absent(),
    this.linkedHabitId = const Value.absent(),
    this.roundUpEnabled = const Value.absent(),
    required int colorValue,
    required int iconCodePoint,
    this.syncUuid = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.syncDirty = const Value.absent(),
  }) : title = Value(title),
       kind = Value(kind),
       colorValue = Value(colorValue),
       iconCodePoint = Value(iconCodePoint);
  static Insertable<LifeGoal> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? kind,
    Expression<double>? targetAmount,
    Expression<double>? savedAmount,
    Expression<double>? monthlyContribution,
    Expression<String>? targetDateIso,
    Expression<int>? linkedHabitId,
    Expression<bool>? roundUpEnabled,
    Expression<int>? colorValue,
    Expression<int>? iconCodePoint,
    Expression<String>? syncUuid,
    Expression<int>? updatedAtMs,
    Expression<int>? deletedAtMs,
    Expression<bool>? syncDirty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (kind != null) 'kind': kind,
      if (targetAmount != null) 'target_amount': targetAmount,
      if (savedAmount != null) 'saved_amount': savedAmount,
      if (monthlyContribution != null)
        'monthly_contribution': monthlyContribution,
      if (targetDateIso != null) 'target_date_iso': targetDateIso,
      if (linkedHabitId != null) 'linked_habit_id': linkedHabitId,
      if (roundUpEnabled != null) 'round_up_enabled': roundUpEnabled,
      if (colorValue != null) 'color_value': colorValue,
      if (iconCodePoint != null) 'icon_code_point': iconCodePoint,
      if (syncUuid != null) 'sync_uuid': syncUuid,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (syncDirty != null) 'sync_dirty': syncDirty,
    });
  }

  LifeGoalsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? kind,
    Value<double>? targetAmount,
    Value<double>? savedAmount,
    Value<double>? monthlyContribution,
    Value<String?>? targetDateIso,
    Value<int?>? linkedHabitId,
    Value<bool>? roundUpEnabled,
    Value<int>? colorValue,
    Value<int>? iconCodePoint,
    Value<String?>? syncUuid,
    Value<int>? updatedAtMs,
    Value<int?>? deletedAtMs,
    Value<bool>? syncDirty,
  }) {
    return LifeGoalsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      monthlyContribution: monthlyContribution ?? this.monthlyContribution,
      targetDateIso: targetDateIso ?? this.targetDateIso,
      linkedHabitId: linkedHabitId ?? this.linkedHabitId,
      roundUpEnabled: roundUpEnabled ?? this.roundUpEnabled,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      syncUuid: syncUuid ?? this.syncUuid,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      syncDirty: syncDirty ?? this.syncDirty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (targetAmount.present) {
      map['target_amount'] = Variable<double>(targetAmount.value);
    }
    if (savedAmount.present) {
      map['saved_amount'] = Variable<double>(savedAmount.value);
    }
    if (monthlyContribution.present) {
      map['monthly_contribution'] = Variable<double>(monthlyContribution.value);
    }
    if (targetDateIso.present) {
      map['target_date_iso'] = Variable<String>(targetDateIso.value);
    }
    if (linkedHabitId.present) {
      map['linked_habit_id'] = Variable<int>(linkedHabitId.value);
    }
    if (roundUpEnabled.present) {
      map['round_up_enabled'] = Variable<bool>(roundUpEnabled.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (iconCodePoint.present) {
      map['icon_code_point'] = Variable<int>(iconCodePoint.value);
    }
    if (syncUuid.present) {
      map['sync_uuid'] = Variable<String>(syncUuid.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (syncDirty.present) {
      map['sync_dirty'] = Variable<bool>(syncDirty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LifeGoalsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('savedAmount: $savedAmount, ')
          ..write('monthlyContribution: $monthlyContribution, ')
          ..write('targetDateIso: $targetDateIso, ')
          ..write('linkedHabitId: $linkedHabitId, ')
          ..write('roundUpEnabled: $roundUpEnabled, ')
          ..write('colorValue: $colorValue, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('syncUuid: $syncUuid, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('syncDirty: $syncDirty')
          ..write(')'))
        .toString();
  }
}

class $DailyEnergyLogsTable extends DailyEnergyLogs
    with TableInfo<$DailyEnergyLogsTable, DailyEnergyLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyEnergyLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateIsoMeta = const VerificationMeta(
    'dateIso',
  );
  @override
  late final GeneratedColumn<String> dateIso = GeneratedColumn<String>(
    'date_iso',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _energyLevelMeta = const VerificationMeta(
    'energyLevel',
  );
  @override
  late final GeneratedColumn<int> energyLevel = GeneratedColumn<int>(
    'energy_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _focusIntentionMeta = const VerificationMeta(
    'focusIntention',
  );
  @override
  late final GeneratedColumn<String> focusIntention = GeneratedColumn<String>(
    'focus_intention',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    dateIso,
    energyLevel,
    focusIntention,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_energy_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyEnergyLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_iso')) {
      context.handle(
        _dateIsoMeta,
        dateIso.isAcceptableOrUnknown(data['date_iso']!, _dateIsoMeta),
      );
    } else if (isInserting) {
      context.missing(_dateIsoMeta);
    }
    if (data.containsKey('energy_level')) {
      context.handle(
        _energyLevelMeta,
        energyLevel.isAcceptableOrUnknown(
          data['energy_level']!,
          _energyLevelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_energyLevelMeta);
    }
    if (data.containsKey('focus_intention')) {
      context.handle(
        _focusIntentionMeta,
        focusIntention.isAcceptableOrUnknown(
          data['focus_intention']!,
          _focusIntentionMeta,
        ),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateIso};
  @override
  DailyEnergyLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyEnergyLog(
      dateIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_iso'],
      )!,
      energyLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}energy_level'],
      )!,
      focusIntention: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus_intention'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $DailyEnergyLogsTable createAlias(String alias) {
    return $DailyEnergyLogsTable(attachedDatabase, alias);
  }
}

class DailyEnergyLog extends DataClass implements Insertable<DailyEnergyLog> {
  final String dateIso;
  final int energyLevel;
  final String focusIntention;
  final int updatedAtMs;
  const DailyEnergyLog({
    required this.dateIso,
    required this.energyLevel,
    required this.focusIntention,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_iso'] = Variable<String>(dateIso);
    map['energy_level'] = Variable<int>(energyLevel);
    map['focus_intention'] = Variable<String>(focusIntention);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  DailyEnergyLogsCompanion toCompanion(bool nullToAbsent) {
    return DailyEnergyLogsCompanion(
      dateIso: Value(dateIso),
      energyLevel: Value(energyLevel),
      focusIntention: Value(focusIntention),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory DailyEnergyLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyEnergyLog(
      dateIso: serializer.fromJson<String>(json['dateIso']),
      energyLevel: serializer.fromJson<int>(json['energyLevel']),
      focusIntention: serializer.fromJson<String>(json['focusIntention']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateIso': serializer.toJson<String>(dateIso),
      'energyLevel': serializer.toJson<int>(energyLevel),
      'focusIntention': serializer.toJson<String>(focusIntention),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  DailyEnergyLog copyWith({
    String? dateIso,
    int? energyLevel,
    String? focusIntention,
    int? updatedAtMs,
  }) => DailyEnergyLog(
    dateIso: dateIso ?? this.dateIso,
    energyLevel: energyLevel ?? this.energyLevel,
    focusIntention: focusIntention ?? this.focusIntention,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  DailyEnergyLog copyWithCompanion(DailyEnergyLogsCompanion data) {
    return DailyEnergyLog(
      dateIso: data.dateIso.present ? data.dateIso.value : this.dateIso,
      energyLevel: data.energyLevel.present
          ? data.energyLevel.value
          : this.energyLevel,
      focusIntention: data.focusIntention.present
          ? data.focusIntention.value
          : this.focusIntention,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyEnergyLog(')
          ..write('dateIso: $dateIso, ')
          ..write('energyLevel: $energyLevel, ')
          ..write('focusIntention: $focusIntention, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(dateIso, energyLevel, focusIntention, updatedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyEnergyLog &&
          other.dateIso == this.dateIso &&
          other.energyLevel == this.energyLevel &&
          other.focusIntention == this.focusIntention &&
          other.updatedAtMs == this.updatedAtMs);
}

class DailyEnergyLogsCompanion extends UpdateCompanion<DailyEnergyLog> {
  final Value<String> dateIso;
  final Value<int> energyLevel;
  final Value<String> focusIntention;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const DailyEnergyLogsCompanion({
    this.dateIso = const Value.absent(),
    this.energyLevel = const Value.absent(),
    this.focusIntention = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyEnergyLogsCompanion.insert({
    required String dateIso,
    required int energyLevel,
    this.focusIntention = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : dateIso = Value(dateIso),
       energyLevel = Value(energyLevel);
  static Insertable<DailyEnergyLog> custom({
    Expression<String>? dateIso,
    Expression<int>? energyLevel,
    Expression<String>? focusIntention,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dateIso != null) 'date_iso': dateIso,
      if (energyLevel != null) 'energy_level': energyLevel,
      if (focusIntention != null) 'focus_intention': focusIntention,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyEnergyLogsCompanion copyWith({
    Value<String>? dateIso,
    Value<int>? energyLevel,
    Value<String>? focusIntention,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return DailyEnergyLogsCompanion(
      dateIso: dateIso ?? this.dateIso,
      energyLevel: energyLevel ?? this.energyLevel,
      focusIntention: focusIntention ?? this.focusIntention,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateIso.present) {
      map['date_iso'] = Variable<String>(dateIso.value);
    }
    if (energyLevel.present) {
      map['energy_level'] = Variable<int>(energyLevel.value);
    }
    if (focusIntention.present) {
      map['focus_intention'] = Variable<String>(focusIntention.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyEnergyLogsCompanion(')
          ..write('dateIso: $dateIso, ')
          ..write('energyLevel: $energyLevel, ')
          ..write('focusIntention: $focusIntention, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AutomationRulesTable extends AutomationRules
    with TableInfo<$AutomationRulesTable, AutomationRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AutomationRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ruleKeyMeta = const VerificationMeta(
    'ruleKey',
  );
  @override
  late final GeneratedColumn<String> ruleKey = GeneratedColumn<String>(
    'rule_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _configJsonMeta = const VerificationMeta(
    'configJson',
  );
  @override
  late final GeneratedColumn<String> configJson = GeneratedColumn<String>(
    'config_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _lastTriggeredAtMsMeta = const VerificationMeta(
    'lastTriggeredAtMs',
  );
  @override
  late final GeneratedColumn<int> lastTriggeredAtMs = GeneratedColumn<int>(
    'last_triggered_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    ruleKey,
    isEnabled,
    configJson,
    lastTriggeredAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'automation_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<AutomationRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('rule_key')) {
      context.handle(
        _ruleKeyMeta,
        ruleKey.isAcceptableOrUnknown(data['rule_key']!, _ruleKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_ruleKeyMeta);
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('config_json')) {
      context.handle(
        _configJsonMeta,
        configJson.isAcceptableOrUnknown(data['config_json']!, _configJsonMeta),
      );
    }
    if (data.containsKey('last_triggered_at_ms')) {
      context.handle(
        _lastTriggeredAtMsMeta,
        lastTriggeredAtMs.isAcceptableOrUnknown(
          data['last_triggered_at_ms']!,
          _lastTriggeredAtMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ruleKey};
  @override
  AutomationRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AutomationRule(
      ruleKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_key'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      configJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_json'],
      )!,
      lastTriggeredAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_triggered_at_ms'],
      )!,
    );
  }

  @override
  $AutomationRulesTable createAlias(String alias) {
    return $AutomationRulesTable(attachedDatabase, alias);
  }
}

class AutomationRule extends DataClass implements Insertable<AutomationRule> {
  final String ruleKey;
  final bool isEnabled;
  final String configJson;
  final int lastTriggeredAtMs;
  const AutomationRule({
    required this.ruleKey,
    required this.isEnabled,
    required this.configJson,
    required this.lastTriggeredAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['rule_key'] = Variable<String>(ruleKey);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['config_json'] = Variable<String>(configJson);
    map['last_triggered_at_ms'] = Variable<int>(lastTriggeredAtMs);
    return map;
  }

  AutomationRulesCompanion toCompanion(bool nullToAbsent) {
    return AutomationRulesCompanion(
      ruleKey: Value(ruleKey),
      isEnabled: Value(isEnabled),
      configJson: Value(configJson),
      lastTriggeredAtMs: Value(lastTriggeredAtMs),
    );
  }

  factory AutomationRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AutomationRule(
      ruleKey: serializer.fromJson<String>(json['ruleKey']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      configJson: serializer.fromJson<String>(json['configJson']),
      lastTriggeredAtMs: serializer.fromJson<int>(json['lastTriggeredAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ruleKey': serializer.toJson<String>(ruleKey),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'configJson': serializer.toJson<String>(configJson),
      'lastTriggeredAtMs': serializer.toJson<int>(lastTriggeredAtMs),
    };
  }

  AutomationRule copyWith({
    String? ruleKey,
    bool? isEnabled,
    String? configJson,
    int? lastTriggeredAtMs,
  }) => AutomationRule(
    ruleKey: ruleKey ?? this.ruleKey,
    isEnabled: isEnabled ?? this.isEnabled,
    configJson: configJson ?? this.configJson,
    lastTriggeredAtMs: lastTriggeredAtMs ?? this.lastTriggeredAtMs,
  );
  AutomationRule copyWithCompanion(AutomationRulesCompanion data) {
    return AutomationRule(
      ruleKey: data.ruleKey.present ? data.ruleKey.value : this.ruleKey,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      configJson: data.configJson.present
          ? data.configJson.value
          : this.configJson,
      lastTriggeredAtMs: data.lastTriggeredAtMs.present
          ? data.lastTriggeredAtMs.value
          : this.lastTriggeredAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AutomationRule(')
          ..write('ruleKey: $ruleKey, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('configJson: $configJson, ')
          ..write('lastTriggeredAtMs: $lastTriggeredAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(ruleKey, isEnabled, configJson, lastTriggeredAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AutomationRule &&
          other.ruleKey == this.ruleKey &&
          other.isEnabled == this.isEnabled &&
          other.configJson == this.configJson &&
          other.lastTriggeredAtMs == this.lastTriggeredAtMs);
}

class AutomationRulesCompanion extends UpdateCompanion<AutomationRule> {
  final Value<String> ruleKey;
  final Value<bool> isEnabled;
  final Value<String> configJson;
  final Value<int> lastTriggeredAtMs;
  final Value<int> rowid;
  const AutomationRulesCompanion({
    this.ruleKey = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.configJson = const Value.absent(),
    this.lastTriggeredAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AutomationRulesCompanion.insert({
    required String ruleKey,
    this.isEnabled = const Value.absent(),
    this.configJson = const Value.absent(),
    this.lastTriggeredAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : ruleKey = Value(ruleKey);
  static Insertable<AutomationRule> custom({
    Expression<String>? ruleKey,
    Expression<bool>? isEnabled,
    Expression<String>? configJson,
    Expression<int>? lastTriggeredAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ruleKey != null) 'rule_key': ruleKey,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (configJson != null) 'config_json': configJson,
      if (lastTriggeredAtMs != null) 'last_triggered_at_ms': lastTriggeredAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AutomationRulesCompanion copyWith({
    Value<String>? ruleKey,
    Value<bool>? isEnabled,
    Value<String>? configJson,
    Value<int>? lastTriggeredAtMs,
    Value<int>? rowid,
  }) {
    return AutomationRulesCompanion(
      ruleKey: ruleKey ?? this.ruleKey,
      isEnabled: isEnabled ?? this.isEnabled,
      configJson: configJson ?? this.configJson,
      lastTriggeredAtMs: lastTriggeredAtMs ?? this.lastTriggeredAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ruleKey.present) {
      map['rule_key'] = Variable<String>(ruleKey.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (configJson.present) {
      map['config_json'] = Variable<String>(configJson.value);
    }
    if (lastTriggeredAtMs.present) {
      map['last_triggered_at_ms'] = Variable<int>(lastTriggeredAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AutomationRulesCompanion(')
          ..write('ruleKey: $ruleKey, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('configJson: $configJson, ')
          ..write('lastTriggeredAtMs: $lastTriggeredAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $HabitsTable habits = $HabitsTable(this);
  late final $HabitDetailsTable habitDetails = $HabitDetailsTable(this);
  late final $TimelineItemsTable timelineItems = $TimelineItemsTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $BudgetSettingsTable budgetSettings = $BudgetSettingsTable(this);
  late final $SubscriptionsTable subscriptions = $SubscriptionsTable(this);
  late final $IouEntriesTable iouEntries = $IouEntriesTable(this);
  late final $NotesTable notes = $NotesTable(this);
  late final $PlannerItemsTable plannerItems = $PlannerItemsTable(this);
  late final $CategoryBudgetsTable categoryBudgets = $CategoryBudgetsTable(
    this,
  );
  late final $MoneyAccountsTable moneyAccounts = $MoneyAccountsTable(this);
  late final $PomodoroSessionsTable pomodoroSessions = $PomodoroSessionsTable(
    this,
  );
  late final $CountdownsTable countdowns = $CountdownsTable(this);
  late final $VaultItemsTable vaultItems = $VaultItemsTable(this);
  late final $VaultAttachmentsTable vaultAttachments = $VaultAttachmentsTable(
    this,
  );
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final $MerchantRulesTable merchantRules = $MerchantRulesTable(this);
  late final $LifeGoalsTable lifeGoals = $LifeGoalsTable(this);
  late final $DailyEnergyLogsTable dailyEnergyLogs = $DailyEnergyLogsTable(
    this,
  );
  late final $AutomationRulesTable automationRules = $AutomationRulesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    habits,
    habitDetails,
    timelineItems,
    transactions,
    budgetSettings,
    subscriptions,
    iouEntries,
    notes,
    plannerItems,
    categoryBudgets,
    moneyAccounts,
    pomodoroSessions,
    countdowns,
    vaultItems,
    vaultAttachments,
    syncOutbox,
    merchantRules,
    lifeGoals,
    dailyEnergyLogs,
    automationRules,
  ];
}

typedef $$HabitsTableCreateCompanionBuilder =
    HabitsCompanion Function({
      Value<int> id,
      required String title,
      required int iconCodePoint,
      required int colorValue,
      Value<int> streakDays,
      Value<bool> isDoneToday,
      Value<String?> lastCompletedDate,
      required String createdAt,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });
typedef $$HabitsTableUpdateCompanionBuilder =
    HabitsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<int> iconCodePoint,
      Value<int> colorValue,
      Value<int> streakDays,
      Value<bool> isDoneToday,
      Value<String?> lastCompletedDate,
      Value<String> createdAt,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });

class $$HabitsTableFilterComposer
    extends Composer<_$AppDatabase, $HabitsTable> {
  $$HabitsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDoneToday => $composableBuilder(
    column: $table.isDoneToday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastCompletedDate => $composableBuilder(
    column: $table.lastCompletedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HabitsTableOrderingComposer
    extends Composer<_$AppDatabase, $HabitsTable> {
  $$HabitsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDoneToday => $composableBuilder(
    column: $table.isDoneToday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastCompletedDate => $composableBuilder(
    column: $table.lastCompletedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HabitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabitsTable> {
  $$HabitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => column,
  );

  GeneratedColumn<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDoneToday => $composableBuilder(
    column: $table.isDoneToday,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastCompletedDate => $composableBuilder(
    column: $table.lastCompletedDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get syncUuid =>
      $composableBuilder(column: $table.syncUuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get syncDirty =>
      $composableBuilder(column: $table.syncDirty, builder: (column) => column);
}

class $$HabitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitsTable,
          Habit,
          $$HabitsTableFilterComposer,
          $$HabitsTableOrderingComposer,
          $$HabitsTableAnnotationComposer,
          $$HabitsTableCreateCompanionBuilder,
          $$HabitsTableUpdateCompanionBuilder,
          (Habit, BaseReferences<_$AppDatabase, $HabitsTable, Habit>),
          Habit,
          PrefetchHooks Function()
        > {
  $$HabitsTableTableManager(_$AppDatabase db, $HabitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> iconCodePoint = const Value.absent(),
                Value<int> colorValue = const Value.absent(),
                Value<int> streakDays = const Value.absent(),
                Value<bool> isDoneToday = const Value.absent(),
                Value<String?> lastCompletedDate = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => HabitsCompanion(
                id: id,
                title: title,
                iconCodePoint: iconCodePoint,
                colorValue: colorValue,
                streakDays: streakDays,
                isDoneToday: isDoneToday,
                lastCompletedDate: lastCompletedDate,
                createdAt: createdAt,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required int iconCodePoint,
                required int colorValue,
                Value<int> streakDays = const Value.absent(),
                Value<bool> isDoneToday = const Value.absent(),
                Value<String?> lastCompletedDate = const Value.absent(),
                required String createdAt,
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => HabitsCompanion.insert(
                id: id,
                title: title,
                iconCodePoint: iconCodePoint,
                colorValue: colorValue,
                streakDays: streakDays,
                isDoneToday: isDoneToday,
                lastCompletedDate: lastCompletedDate,
                createdAt: createdAt,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HabitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitsTable,
      Habit,
      $$HabitsTableFilterComposer,
      $$HabitsTableOrderingComposer,
      $$HabitsTableAnnotationComposer,
      $$HabitsTableCreateCompanionBuilder,
      $$HabitsTableUpdateCompanionBuilder,
      (Habit, BaseReferences<_$AppDatabase, $HabitsTable, Habit>),
      Habit,
      PrefetchHooks Function()
    >;
typedef $$HabitDetailsTableCreateCompanionBuilder =
    HabitDetailsCompanion Function({
      Value<int> habitId,
      Value<String> description,
      Value<String> category,
      Value<String> scheduleType,
      Value<String> repeatDays,
      Value<bool> reminderEnabled,
      Value<String?> reminderTime,
      Value<String> completedDates,
      Value<String> skippedDates,
      Value<int> bestStreak,
    });
typedef $$HabitDetailsTableUpdateCompanionBuilder =
    HabitDetailsCompanion Function({
      Value<int> habitId,
      Value<String> description,
      Value<String> category,
      Value<String> scheduleType,
      Value<String> repeatDays,
      Value<bool> reminderEnabled,
      Value<String?> reminderTime,
      Value<String> completedDates,
      Value<String> skippedDates,
      Value<int> bestStreak,
    });

class $$HabitDetailsTableFilterComposer
    extends Composer<_$AppDatabase, $HabitDetailsTable> {
  $$HabitDetailsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get habitId => $composableBuilder(
    column: $table.habitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleType => $composableBuilder(
    column: $table.scheduleType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeatDays => $composableBuilder(
    column: $table.repeatDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedDates => $composableBuilder(
    column: $table.completedDates,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skippedDates => $composableBuilder(
    column: $table.skippedDates,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestStreak => $composableBuilder(
    column: $table.bestStreak,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HabitDetailsTableOrderingComposer
    extends Composer<_$AppDatabase, $HabitDetailsTable> {
  $$HabitDetailsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get habitId => $composableBuilder(
    column: $table.habitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleType => $composableBuilder(
    column: $table.scheduleType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatDays => $composableBuilder(
    column: $table.repeatDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedDates => $composableBuilder(
    column: $table.completedDates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skippedDates => $composableBuilder(
    column: $table.skippedDates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestStreak => $composableBuilder(
    column: $table.bestStreak,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HabitDetailsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabitDetailsTable> {
  $$HabitDetailsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get habitId =>
      $composableBuilder(column: $table.habitId, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get scheduleType => $composableBuilder(
    column: $table.scheduleType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get repeatDays => $composableBuilder(
    column: $table.repeatDays,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reminderTime => $composableBuilder(
    column: $table.reminderTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get completedDates => $composableBuilder(
    column: $table.completedDates,
    builder: (column) => column,
  );

  GeneratedColumn<String> get skippedDates => $composableBuilder(
    column: $table.skippedDates,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bestStreak => $composableBuilder(
    column: $table.bestStreak,
    builder: (column) => column,
  );
}

class $$HabitDetailsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitDetailsTable,
          HabitDetail,
          $$HabitDetailsTableFilterComposer,
          $$HabitDetailsTableOrderingComposer,
          $$HabitDetailsTableAnnotationComposer,
          $$HabitDetailsTableCreateCompanionBuilder,
          $$HabitDetailsTableUpdateCompanionBuilder,
          (
            HabitDetail,
            BaseReferences<_$AppDatabase, $HabitDetailsTable, HabitDetail>,
          ),
          HabitDetail,
          PrefetchHooks Function()
        > {
  $$HabitDetailsTableTableManager(_$AppDatabase db, $HabitDetailsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitDetailsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitDetailsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitDetailsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> habitId = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> scheduleType = const Value.absent(),
                Value<String> repeatDays = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<String?> reminderTime = const Value.absent(),
                Value<String> completedDates = const Value.absent(),
                Value<String> skippedDates = const Value.absent(),
                Value<int> bestStreak = const Value.absent(),
              }) => HabitDetailsCompanion(
                habitId: habitId,
                description: description,
                category: category,
                scheduleType: scheduleType,
                repeatDays: repeatDays,
                reminderEnabled: reminderEnabled,
                reminderTime: reminderTime,
                completedDates: completedDates,
                skippedDates: skippedDates,
                bestStreak: bestStreak,
              ),
          createCompanionCallback:
              ({
                Value<int> habitId = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> scheduleType = const Value.absent(),
                Value<String> repeatDays = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<String?> reminderTime = const Value.absent(),
                Value<String> completedDates = const Value.absent(),
                Value<String> skippedDates = const Value.absent(),
                Value<int> bestStreak = const Value.absent(),
              }) => HabitDetailsCompanion.insert(
                habitId: habitId,
                description: description,
                category: category,
                scheduleType: scheduleType,
                repeatDays: repeatDays,
                reminderEnabled: reminderEnabled,
                reminderTime: reminderTime,
                completedDates: completedDates,
                skippedDates: skippedDates,
                bestStreak: bestStreak,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HabitDetailsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitDetailsTable,
      HabitDetail,
      $$HabitDetailsTableFilterComposer,
      $$HabitDetailsTableOrderingComposer,
      $$HabitDetailsTableAnnotationComposer,
      $$HabitDetailsTableCreateCompanionBuilder,
      $$HabitDetailsTableUpdateCompanionBuilder,
      (
        HabitDetail,
        BaseReferences<_$AppDatabase, $HabitDetailsTable, HabitDetail>,
      ),
      HabitDetail,
      PrefetchHooks Function()
    >;
typedef $$TimelineItemsTableCreateCompanionBuilder =
    TimelineItemsCompanion Function({
      Value<int> id,
      required String time,
      required String title,
      required String category,
      required int colorValue,
      required int iconCodePoint,
      Value<bool> isDone,
      required String action,
      required String date,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });
typedef $$TimelineItemsTableUpdateCompanionBuilder =
    TimelineItemsCompanion Function({
      Value<int> id,
      Value<String> time,
      Value<String> title,
      Value<String> category,
      Value<int> colorValue,
      Value<int> iconCodePoint,
      Value<bool> isDone,
      Value<String> action,
      Value<String> date,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });

class $$TimelineItemsTableFilterComposer
    extends Composer<_$AppDatabase, $TimelineItemsTable> {
  $$TimelineItemsTableFilterComposer({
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

  ColumnFilters<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDone => $composableBuilder(
    column: $table.isDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TimelineItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $TimelineItemsTable> {
  $$TimelineItemsTableOrderingComposer({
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

  ColumnOrderings<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDone => $composableBuilder(
    column: $table.isDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TimelineItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TimelineItemsTable> {
  $$TimelineItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDone =>
      $composableBuilder(column: $table.isDone, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get syncUuid =>
      $composableBuilder(column: $table.syncUuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get syncDirty =>
      $composableBuilder(column: $table.syncDirty, builder: (column) => column);
}

class $$TimelineItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TimelineItemsTable,
          TimelineItem,
          $$TimelineItemsTableFilterComposer,
          $$TimelineItemsTableOrderingComposer,
          $$TimelineItemsTableAnnotationComposer,
          $$TimelineItemsTableCreateCompanionBuilder,
          $$TimelineItemsTableUpdateCompanionBuilder,
          (
            TimelineItem,
            BaseReferences<_$AppDatabase, $TimelineItemsTable, TimelineItem>,
          ),
          TimelineItem,
          PrefetchHooks Function()
        > {
  $$TimelineItemsTableTableManager(_$AppDatabase db, $TimelineItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimelineItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimelineItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TimelineItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> time = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> colorValue = const Value.absent(),
                Value<int> iconCodePoint = const Value.absent(),
                Value<bool> isDone = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => TimelineItemsCompanion(
                id: id,
                time: time,
                title: title,
                category: category,
                colorValue: colorValue,
                iconCodePoint: iconCodePoint,
                isDone: isDone,
                action: action,
                date: date,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String time,
                required String title,
                required String category,
                required int colorValue,
                required int iconCodePoint,
                Value<bool> isDone = const Value.absent(),
                required String action,
                required String date,
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => TimelineItemsCompanion.insert(
                id: id,
                time: time,
                title: title,
                category: category,
                colorValue: colorValue,
                iconCodePoint: iconCodePoint,
                isDone: isDone,
                action: action,
                date: date,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TimelineItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TimelineItemsTable,
      TimelineItem,
      $$TimelineItemsTableFilterComposer,
      $$TimelineItemsTableOrderingComposer,
      $$TimelineItemsTableAnnotationComposer,
      $$TimelineItemsTableCreateCompanionBuilder,
      $$TimelineItemsTableUpdateCompanionBuilder,
      (
        TimelineItem,
        BaseReferences<_$AppDatabase, $TimelineItemsTable, TimelineItem>,
      ),
      TimelineItem,
      PrefetchHooks Function()
    >;
typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      Value<int> id,
      required String title,
      required String category,
      required double amount,
      required String mode,
      required int iconCodePoint,
      required String date,
      Value<String> type,
      Value<String?> note,
      Value<int?> accountId,
      Value<String?> receiptAttachmentUuid,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> category,
      Value<double> amount,
      Value<String> mode,
      Value<int> iconCodePoint,
      Value<String> date,
      Value<String> type,
      Value<String?> note,
      Value<int?> accountId,
      Value<String?> receiptAttachmentUuid,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptAttachmentUuid => $composableBuilder(
    column: $table.receiptAttachmentUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptAttachmentUuid => $composableBuilder(
    column: $table.receiptAttachmentUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get receiptAttachmentUuid => $composableBuilder(
    column: $table.receiptAttachmentUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncUuid =>
      $composableBuilder(column: $table.syncUuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get syncDirty =>
      $composableBuilder(column: $table.syncDirty, builder: (column) => column);
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTable,
          Transaction,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (
            Transaction,
            BaseReferences<_$AppDatabase, $TransactionsTable, Transaction>,
          ),
          Transaction,
          PrefetchHooks Function()
        > {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<int> iconCodePoint = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> accountId = const Value.absent(),
                Value<String?> receiptAttachmentUuid = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                title: title,
                category: category,
                amount: amount,
                mode: mode,
                iconCodePoint: iconCodePoint,
                date: date,
                type: type,
                note: note,
                accountId: accountId,
                receiptAttachmentUuid: receiptAttachmentUuid,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String category,
                required double amount,
                required String mode,
                required int iconCodePoint,
                required String date,
                Value<String> type = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> accountId = const Value.absent(),
                Value<String?> receiptAttachmentUuid = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                title: title,
                category: category,
                amount: amount,
                mode: mode,
                iconCodePoint: iconCodePoint,
                date: date,
                type: type,
                note: note,
                accountId: accountId,
                receiptAttachmentUuid: receiptAttachmentUuid,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTable,
      Transaction,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (
        Transaction,
        BaseReferences<_$AppDatabase, $TransactionsTable, Transaction>,
      ),
      Transaction,
      PrefetchHooks Function()
    >;
typedef $$BudgetSettingsTableCreateCompanionBuilder =
    BudgetSettingsCompanion Function({
      Value<int> id,
      Value<double> monthlyBudget,
      Value<double> fixedBills,
      Value<String> currencyCode,
      Value<bool> budgetAlertsEnabled,
      Value<bool> moneyLockEnabled,
      Value<int> updatedAtMs,
    });
typedef $$BudgetSettingsTableUpdateCompanionBuilder =
    BudgetSettingsCompanion Function({
      Value<int> id,
      Value<double> monthlyBudget,
      Value<double> fixedBills,
      Value<String> currencyCode,
      Value<bool> budgetAlertsEnabled,
      Value<bool> moneyLockEnabled,
      Value<int> updatedAtMs,
    });

class $$BudgetSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetSettingsTable> {
  $$BudgetSettingsTableFilterComposer({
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

  ColumnFilters<double> get monthlyBudget => $composableBuilder(
    column: $table.monthlyBudget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fixedBills => $composableBuilder(
    column: $table.fixedBills,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get budgetAlertsEnabled => $composableBuilder(
    column: $table.budgetAlertsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get moneyLockEnabled => $composableBuilder(
    column: $table.moneyLockEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BudgetSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetSettingsTable> {
  $$BudgetSettingsTableOrderingComposer({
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

  ColumnOrderings<double> get monthlyBudget => $composableBuilder(
    column: $table.monthlyBudget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fixedBills => $composableBuilder(
    column: $table.fixedBills,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get budgetAlertsEnabled => $composableBuilder(
    column: $table.budgetAlertsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get moneyLockEnabled => $composableBuilder(
    column: $table.moneyLockEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BudgetSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetSettingsTable> {
  $$BudgetSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get monthlyBudget => $composableBuilder(
    column: $table.monthlyBudget,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fixedBills => $composableBuilder(
    column: $table.fixedBills,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get budgetAlertsEnabled => $composableBuilder(
    column: $table.budgetAlertsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get moneyLockEnabled => $composableBuilder(
    column: $table.moneyLockEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$BudgetSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetSettingsTable,
          BudgetSetting,
          $$BudgetSettingsTableFilterComposer,
          $$BudgetSettingsTableOrderingComposer,
          $$BudgetSettingsTableAnnotationComposer,
          $$BudgetSettingsTableCreateCompanionBuilder,
          $$BudgetSettingsTableUpdateCompanionBuilder,
          (
            BudgetSetting,
            BaseReferences<_$AppDatabase, $BudgetSettingsTable, BudgetSetting>,
          ),
          BudgetSetting,
          PrefetchHooks Function()
        > {
  $$BudgetSettingsTableTableManager(
    _$AppDatabase db,
    $BudgetSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> monthlyBudget = const Value.absent(),
                Value<double> fixedBills = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<bool> budgetAlertsEnabled = const Value.absent(),
                Value<bool> moneyLockEnabled = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
              }) => BudgetSettingsCompanion(
                id: id,
                monthlyBudget: monthlyBudget,
                fixedBills: fixedBills,
                currencyCode: currencyCode,
                budgetAlertsEnabled: budgetAlertsEnabled,
                moneyLockEnabled: moneyLockEnabled,
                updatedAtMs: updatedAtMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> monthlyBudget = const Value.absent(),
                Value<double> fixedBills = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<bool> budgetAlertsEnabled = const Value.absent(),
                Value<bool> moneyLockEnabled = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
              }) => BudgetSettingsCompanion.insert(
                id: id,
                monthlyBudget: monthlyBudget,
                fixedBills: fixedBills,
                currencyCode: currencyCode,
                budgetAlertsEnabled: budgetAlertsEnabled,
                moneyLockEnabled: moneyLockEnabled,
                updatedAtMs: updatedAtMs,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BudgetSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetSettingsTable,
      BudgetSetting,
      $$BudgetSettingsTableFilterComposer,
      $$BudgetSettingsTableOrderingComposer,
      $$BudgetSettingsTableAnnotationComposer,
      $$BudgetSettingsTableCreateCompanionBuilder,
      $$BudgetSettingsTableUpdateCompanionBuilder,
      (
        BudgetSetting,
        BaseReferences<_$AppDatabase, $BudgetSettingsTable, BudgetSetting>,
      ),
      BudgetSetting,
      PrefetchHooks Function()
    >;
typedef $$SubscriptionsTableCreateCompanionBuilder =
    SubscriptionsCompanion Function({
      Value<int> id,
      required String name,
      required double amount,
      required String renewalDate,
      Value<bool> autoKillEnabled,
      required int iconCodePoint,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });
typedef $$SubscriptionsTableUpdateCompanionBuilder =
    SubscriptionsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<double> amount,
      Value<String> renewalDate,
      Value<bool> autoKillEnabled,
      Value<int> iconCodePoint,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });

class $$SubscriptionsTableFilterComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get renewalDate => $composableBuilder(
    column: $table.renewalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoKillEnabled => $composableBuilder(
    column: $table.autoKillEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SubscriptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get renewalDate => $composableBuilder(
    column: $table.renewalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoKillEnabled => $composableBuilder(
    column: $table.autoKillEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SubscriptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get renewalDate => $composableBuilder(
    column: $table.renewalDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoKillEnabled => $composableBuilder(
    column: $table.autoKillEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncUuid =>
      $composableBuilder(column: $table.syncUuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get syncDirty =>
      $composableBuilder(column: $table.syncDirty, builder: (column) => column);
}

class $$SubscriptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubscriptionsTable,
          Subscription,
          $$SubscriptionsTableFilterComposer,
          $$SubscriptionsTableOrderingComposer,
          $$SubscriptionsTableAnnotationComposer,
          $$SubscriptionsTableCreateCompanionBuilder,
          $$SubscriptionsTableUpdateCompanionBuilder,
          (
            Subscription,
            BaseReferences<_$AppDatabase, $SubscriptionsTable, Subscription>,
          ),
          Subscription,
          PrefetchHooks Function()
        > {
  $$SubscriptionsTableTableManager(_$AppDatabase db, $SubscriptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubscriptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubscriptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubscriptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> renewalDate = const Value.absent(),
                Value<bool> autoKillEnabled = const Value.absent(),
                Value<int> iconCodePoint = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => SubscriptionsCompanion(
                id: id,
                name: name,
                amount: amount,
                renewalDate: renewalDate,
                autoKillEnabled: autoKillEnabled,
                iconCodePoint: iconCodePoint,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required double amount,
                required String renewalDate,
                Value<bool> autoKillEnabled = const Value.absent(),
                required int iconCodePoint,
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => SubscriptionsCompanion.insert(
                id: id,
                name: name,
                amount: amount,
                renewalDate: renewalDate,
                autoKillEnabled: autoKillEnabled,
                iconCodePoint: iconCodePoint,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SubscriptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubscriptionsTable,
      Subscription,
      $$SubscriptionsTableFilterComposer,
      $$SubscriptionsTableOrderingComposer,
      $$SubscriptionsTableAnnotationComposer,
      $$SubscriptionsTableCreateCompanionBuilder,
      $$SubscriptionsTableUpdateCompanionBuilder,
      (
        Subscription,
        BaseReferences<_$AppDatabase, $SubscriptionsTable, Subscription>,
      ),
      Subscription,
      PrefetchHooks Function()
    >;
typedef $$IouEntriesTableCreateCompanionBuilder =
    IouEntriesCompanion Function({
      Value<int> id,
      required String person,
      required double amount,
      required String type,
      required String note,
      required String date,
      Value<bool> isSettled,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });
typedef $$IouEntriesTableUpdateCompanionBuilder =
    IouEntriesCompanion Function({
      Value<int> id,
      Value<String> person,
      Value<double> amount,
      Value<String> type,
      Value<String> note,
      Value<String> date,
      Value<bool> isSettled,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });

class $$IouEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $IouEntriesTable> {
  $$IouEntriesTableFilterComposer({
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

  ColumnFilters<String> get person => $composableBuilder(
    column: $table.person,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSettled => $composableBuilder(
    column: $table.isSettled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$IouEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $IouEntriesTable> {
  $$IouEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get person => $composableBuilder(
    column: $table.person,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSettled => $composableBuilder(
    column: $table.isSettled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IouEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $IouEntriesTable> {
  $$IouEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get person =>
      $composableBuilder(column: $table.person, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<bool> get isSettled =>
      $composableBuilder(column: $table.isSettled, builder: (column) => column);

  GeneratedColumn<String> get syncUuid =>
      $composableBuilder(column: $table.syncUuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get syncDirty =>
      $composableBuilder(column: $table.syncDirty, builder: (column) => column);
}

class $$IouEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IouEntriesTable,
          IouEntry,
          $$IouEntriesTableFilterComposer,
          $$IouEntriesTableOrderingComposer,
          $$IouEntriesTableAnnotationComposer,
          $$IouEntriesTableCreateCompanionBuilder,
          $$IouEntriesTableUpdateCompanionBuilder,
          (IouEntry, BaseReferences<_$AppDatabase, $IouEntriesTable, IouEntry>),
          IouEntry,
          PrefetchHooks Function()
        > {
  $$IouEntriesTableTableManager(_$AppDatabase db, $IouEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IouEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IouEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IouEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> person = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<bool> isSettled = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => IouEntriesCompanion(
                id: id,
                person: person,
                amount: amount,
                type: type,
                note: note,
                date: date,
                isSettled: isSettled,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String person,
                required double amount,
                required String type,
                required String note,
                required String date,
                Value<bool> isSettled = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => IouEntriesCompanion.insert(
                id: id,
                person: person,
                amount: amount,
                type: type,
                note: note,
                date: date,
                isSettled: isSettled,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$IouEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IouEntriesTable,
      IouEntry,
      $$IouEntriesTableFilterComposer,
      $$IouEntriesTableOrderingComposer,
      $$IouEntriesTableAnnotationComposer,
      $$IouEntriesTableCreateCompanionBuilder,
      $$IouEntriesTableUpdateCompanionBuilder,
      (IouEntry, BaseReferences<_$AppDatabase, $IouEntriesTable, IouEntry>),
      IouEntry,
      PrefetchHooks Function()
    >;
typedef $$NotesTableCreateCompanionBuilder =
    NotesCompanion Function({
      Value<int> id,
      required String title,
      required String content,
      required int colorValue,
      Value<bool> isPinned,
      Value<String> tags,
      required String createdAt,
      required String updatedAt,
      Value<String?> audioPath,
      Value<String?> linkedEntityRef,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });
typedef $$NotesTableUpdateCompanionBuilder =
    NotesCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> content,
      Value<int> colorValue,
      Value<bool> isPinned,
      Value<String> tags,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<String?> audioPath,
      Value<String?> linkedEntityRef,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });

class $$NotesTableFilterComposer extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedEntityRef => $composableBuilder(
    column: $table.linkedEntityRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotesTableOrderingComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedEntityRef => $composableBuilder(
    column: $table.linkedEntityRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get audioPath =>
      $composableBuilder(column: $table.audioPath, builder: (column) => column);

  GeneratedColumn<String> get linkedEntityRef => $composableBuilder(
    column: $table.linkedEntityRef,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncUuid =>
      $composableBuilder(column: $table.syncUuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get syncDirty =>
      $composableBuilder(column: $table.syncDirty, builder: (column) => column);
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotesTable,
          Note,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (Note, BaseReferences<_$AppDatabase, $NotesTable, Note>),
          Note,
          PrefetchHooks Function()
        > {
  $$NotesTableTableManager(_$AppDatabase db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<int> colorValue = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<String> tags = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> audioPath = const Value.absent(),
                Value<String?> linkedEntityRef = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => NotesCompanion(
                id: id,
                title: title,
                content: content,
                colorValue: colorValue,
                isPinned: isPinned,
                tags: tags,
                createdAt: createdAt,
                updatedAt: updatedAt,
                audioPath: audioPath,
                linkedEntityRef: linkedEntityRef,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String content,
                required int colorValue,
                Value<bool> isPinned = const Value.absent(),
                Value<String> tags = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<String?> audioPath = const Value.absent(),
                Value<String?> linkedEntityRef = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => NotesCompanion.insert(
                id: id,
                title: title,
                content: content,
                colorValue: colorValue,
                isPinned: isPinned,
                tags: tags,
                createdAt: createdAt,
                updatedAt: updatedAt,
                audioPath: audioPath,
                linkedEntityRef: linkedEntityRef,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotesTable,
      Note,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (Note, BaseReferences<_$AppDatabase, $NotesTable, Note>),
      Note,
      PrefetchHooks Function()
    >;
typedef $$PlannerItemsTableCreateCompanionBuilder =
    PlannerItemsCompanion Function({
      Value<int> id,
      required String title,
      required String date,
      Value<String?> startTime,
      Value<String?> endTime,
      required String category,
      required int colorValue,
      required int iconCodePoint,
      Value<bool> isDone,
      Value<String> notes,
      Value<String> repeatType,
      Value<String> repeatDays,
      Value<String?> endDate,
      Value<String> priority,
      Value<int> reminderOffsetMinutes,
      Value<String> checklistJson,
      Value<String> completedDates,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });
typedef $$PlannerItemsTableUpdateCompanionBuilder =
    PlannerItemsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> date,
      Value<String?> startTime,
      Value<String?> endTime,
      Value<String> category,
      Value<int> colorValue,
      Value<int> iconCodePoint,
      Value<bool> isDone,
      Value<String> notes,
      Value<String> repeatType,
      Value<String> repeatDays,
      Value<String?> endDate,
      Value<String> priority,
      Value<int> reminderOffsetMinutes,
      Value<String> checklistJson,
      Value<String> completedDates,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });

class $$PlannerItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PlannerItemsTable> {
  $$PlannerItemsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDone => $composableBuilder(
    column: $table.isDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeatType => $composableBuilder(
    column: $table.repeatType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeatDays => $composableBuilder(
    column: $table.repeatDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderOffsetMinutes => $composableBuilder(
    column: $table.reminderOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checklistJson => $composableBuilder(
    column: $table.checklistJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedDates => $composableBuilder(
    column: $table.completedDates,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlannerItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlannerItemsTable> {
  $$PlannerItemsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDone => $composableBuilder(
    column: $table.isDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatType => $composableBuilder(
    column: $table.repeatType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatDays => $composableBuilder(
    column: $table.repeatDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderOffsetMinutes => $composableBuilder(
    column: $table.reminderOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checklistJson => $composableBuilder(
    column: $table.checklistJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedDates => $composableBuilder(
    column: $table.completedDates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlannerItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlannerItemsTable> {
  $$PlannerItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<String> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDone =>
      $composableBuilder(column: $table.isDone, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get repeatType => $composableBuilder(
    column: $table.repeatType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get repeatDays => $composableBuilder(
    column: $table.repeatDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<int> get reminderOffsetMinutes => $composableBuilder(
    column: $table.reminderOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checklistJson => $composableBuilder(
    column: $table.checklistJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get completedDates => $composableBuilder(
    column: $table.completedDates,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncUuid =>
      $composableBuilder(column: $table.syncUuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get syncDirty =>
      $composableBuilder(column: $table.syncDirty, builder: (column) => column);
}

class $$PlannerItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlannerItemsTable,
          PlannerItem,
          $$PlannerItemsTableFilterComposer,
          $$PlannerItemsTableOrderingComposer,
          $$PlannerItemsTableAnnotationComposer,
          $$PlannerItemsTableCreateCompanionBuilder,
          $$PlannerItemsTableUpdateCompanionBuilder,
          (
            PlannerItem,
            BaseReferences<_$AppDatabase, $PlannerItemsTable, PlannerItem>,
          ),
          PlannerItem,
          PrefetchHooks Function()
        > {
  $$PlannerItemsTableTableManager(_$AppDatabase db, $PlannerItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlannerItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlannerItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlannerItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String?> startTime = const Value.absent(),
                Value<String?> endTime = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> colorValue = const Value.absent(),
                Value<int> iconCodePoint = const Value.absent(),
                Value<bool> isDone = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> repeatType = const Value.absent(),
                Value<String> repeatDays = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<int> reminderOffsetMinutes = const Value.absent(),
                Value<String> checklistJson = const Value.absent(),
                Value<String> completedDates = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => PlannerItemsCompanion(
                id: id,
                title: title,
                date: date,
                startTime: startTime,
                endTime: endTime,
                category: category,
                colorValue: colorValue,
                iconCodePoint: iconCodePoint,
                isDone: isDone,
                notes: notes,
                repeatType: repeatType,
                repeatDays: repeatDays,
                endDate: endDate,
                priority: priority,
                reminderOffsetMinutes: reminderOffsetMinutes,
                checklistJson: checklistJson,
                completedDates: completedDates,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String date,
                Value<String?> startTime = const Value.absent(),
                Value<String?> endTime = const Value.absent(),
                required String category,
                required int colorValue,
                required int iconCodePoint,
                Value<bool> isDone = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> repeatType = const Value.absent(),
                Value<String> repeatDays = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<int> reminderOffsetMinutes = const Value.absent(),
                Value<String> checklistJson = const Value.absent(),
                Value<String> completedDates = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => PlannerItemsCompanion.insert(
                id: id,
                title: title,
                date: date,
                startTime: startTime,
                endTime: endTime,
                category: category,
                colorValue: colorValue,
                iconCodePoint: iconCodePoint,
                isDone: isDone,
                notes: notes,
                repeatType: repeatType,
                repeatDays: repeatDays,
                endDate: endDate,
                priority: priority,
                reminderOffsetMinutes: reminderOffsetMinutes,
                checklistJson: checklistJson,
                completedDates: completedDates,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlannerItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlannerItemsTable,
      PlannerItem,
      $$PlannerItemsTableFilterComposer,
      $$PlannerItemsTableOrderingComposer,
      $$PlannerItemsTableAnnotationComposer,
      $$PlannerItemsTableCreateCompanionBuilder,
      $$PlannerItemsTableUpdateCompanionBuilder,
      (
        PlannerItem,
        BaseReferences<_$AppDatabase, $PlannerItemsTable, PlannerItem>,
      ),
      PlannerItem,
      PrefetchHooks Function()
    >;
typedef $$CategoryBudgetsTableCreateCompanionBuilder =
    CategoryBudgetsCompanion Function({
      Value<int> id,
      required String category,
      Value<double> monthlyLimit,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<bool> syncDirty,
    });
typedef $$CategoryBudgetsTableUpdateCompanionBuilder =
    CategoryBudgetsCompanion Function({
      Value<int> id,
      Value<String> category,
      Value<double> monthlyLimit,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<bool> syncDirty,
    });

class $$CategoryBudgetsTableFilterComposer
    extends Composer<_$AppDatabase, $CategoryBudgetsTable> {
  $$CategoryBudgetsTableFilterComposer({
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

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get monthlyLimit => $composableBuilder(
    column: $table.monthlyLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoryBudgetsTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoryBudgetsTable> {
  $$CategoryBudgetsTableOrderingComposer({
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get monthlyLimit => $composableBuilder(
    column: $table.monthlyLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoryBudgetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoryBudgetsTable> {
  $$CategoryBudgetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get monthlyLimit => $composableBuilder(
    column: $table.monthlyLimit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncUuid =>
      $composableBuilder(column: $table.syncUuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get syncDirty =>
      $composableBuilder(column: $table.syncDirty, builder: (column) => column);
}

class $$CategoryBudgetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoryBudgetsTable,
          CategoryBudget,
          $$CategoryBudgetsTableFilterComposer,
          $$CategoryBudgetsTableOrderingComposer,
          $$CategoryBudgetsTableAnnotationComposer,
          $$CategoryBudgetsTableCreateCompanionBuilder,
          $$CategoryBudgetsTableUpdateCompanionBuilder,
          (
            CategoryBudget,
            BaseReferences<
              _$AppDatabase,
              $CategoryBudgetsTable,
              CategoryBudget
            >,
          ),
          CategoryBudget,
          PrefetchHooks Function()
        > {
  $$CategoryBudgetsTableTableManager(
    _$AppDatabase db,
    $CategoryBudgetsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoryBudgetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoryBudgetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoryBudgetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<double> monthlyLimit = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => CategoryBudgetsCompanion(
                id: id,
                category: category,
                monthlyLimit: monthlyLimit,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                syncDirty: syncDirty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String category,
                Value<double> monthlyLimit = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => CategoryBudgetsCompanion.insert(
                id: id,
                category: category,
                monthlyLimit: monthlyLimit,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                syncDirty: syncDirty,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoryBudgetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoryBudgetsTable,
      CategoryBudget,
      $$CategoryBudgetsTableFilterComposer,
      $$CategoryBudgetsTableOrderingComposer,
      $$CategoryBudgetsTableAnnotationComposer,
      $$CategoryBudgetsTableCreateCompanionBuilder,
      $$CategoryBudgetsTableUpdateCompanionBuilder,
      (
        CategoryBudget,
        BaseReferences<_$AppDatabase, $CategoryBudgetsTable, CategoryBudget>,
      ),
      CategoryBudget,
      PrefetchHooks Function()
    >;
typedef $$MoneyAccountsTableCreateCompanionBuilder =
    MoneyAccountsCompanion Function({
      Value<int> id,
      required String name,
      required String type,
      Value<double> balance,
      required int colorValue,
      required int iconCodePoint,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });
typedef $$MoneyAccountsTableUpdateCompanionBuilder =
    MoneyAccountsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> type,
      Value<double> balance,
      Value<int> colorValue,
      Value<int> iconCodePoint,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });

class $$MoneyAccountsTableFilterComposer
    extends Composer<_$AppDatabase, $MoneyAccountsTable> {
  $$MoneyAccountsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get balance => $composableBuilder(
    column: $table.balance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MoneyAccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $MoneyAccountsTable> {
  $$MoneyAccountsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get balance => $composableBuilder(
    column: $table.balance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MoneyAccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MoneyAccountsTable> {
  $$MoneyAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get balance =>
      $composableBuilder(column: $table.balance, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncUuid =>
      $composableBuilder(column: $table.syncUuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get syncDirty =>
      $composableBuilder(column: $table.syncDirty, builder: (column) => column);
}

class $$MoneyAccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MoneyAccountsTable,
          MoneyAccount,
          $$MoneyAccountsTableFilterComposer,
          $$MoneyAccountsTableOrderingComposer,
          $$MoneyAccountsTableAnnotationComposer,
          $$MoneyAccountsTableCreateCompanionBuilder,
          $$MoneyAccountsTableUpdateCompanionBuilder,
          (
            MoneyAccount,
            BaseReferences<_$AppDatabase, $MoneyAccountsTable, MoneyAccount>,
          ),
          MoneyAccount,
          PrefetchHooks Function()
        > {
  $$MoneyAccountsTableTableManager(_$AppDatabase db, $MoneyAccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MoneyAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MoneyAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MoneyAccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<double> balance = const Value.absent(),
                Value<int> colorValue = const Value.absent(),
                Value<int> iconCodePoint = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => MoneyAccountsCompanion(
                id: id,
                name: name,
                type: type,
                balance: balance,
                colorValue: colorValue,
                iconCodePoint: iconCodePoint,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String type,
                Value<double> balance = const Value.absent(),
                required int colorValue,
                required int iconCodePoint,
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => MoneyAccountsCompanion.insert(
                id: id,
                name: name,
                type: type,
                balance: balance,
                colorValue: colorValue,
                iconCodePoint: iconCodePoint,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MoneyAccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MoneyAccountsTable,
      MoneyAccount,
      $$MoneyAccountsTableFilterComposer,
      $$MoneyAccountsTableOrderingComposer,
      $$MoneyAccountsTableAnnotationComposer,
      $$MoneyAccountsTableCreateCompanionBuilder,
      $$MoneyAccountsTableUpdateCompanionBuilder,
      (
        MoneyAccount,
        BaseReferences<_$AppDatabase, $MoneyAccountsTable, MoneyAccount>,
      ),
      MoneyAccount,
      PrefetchHooks Function()
    >;
typedef $$PomodoroSessionsTableCreateCompanionBuilder =
    PomodoroSessionsCompanion Function({
      Value<int> id,
      Value<String> taskTitle,
      required int durationMinutes,
      Value<String> mode,
      required String completedAt,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });
typedef $$PomodoroSessionsTableUpdateCompanionBuilder =
    PomodoroSessionsCompanion Function({
      Value<int> id,
      Value<String> taskTitle,
      Value<int> durationMinutes,
      Value<String> mode,
      Value<String> completedAt,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });

class $$PomodoroSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $PomodoroSessionsTable> {
  $$PomodoroSessionsTableFilterComposer({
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

  ColumnFilters<String> get taskTitle => $composableBuilder(
    column: $table.taskTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PomodoroSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PomodoroSessionsTable> {
  $$PomodoroSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get taskTitle => $composableBuilder(
    column: $table.taskTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PomodoroSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PomodoroSessionsTable> {
  $$PomodoroSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get taskTitle =>
      $composableBuilder(column: $table.taskTitle, builder: (column) => column);

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncUuid =>
      $composableBuilder(column: $table.syncUuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get syncDirty =>
      $composableBuilder(column: $table.syncDirty, builder: (column) => column);
}

class $$PomodoroSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PomodoroSessionsTable,
          PomodoroSession,
          $$PomodoroSessionsTableFilterComposer,
          $$PomodoroSessionsTableOrderingComposer,
          $$PomodoroSessionsTableAnnotationComposer,
          $$PomodoroSessionsTableCreateCompanionBuilder,
          $$PomodoroSessionsTableUpdateCompanionBuilder,
          (
            PomodoroSession,
            BaseReferences<
              _$AppDatabase,
              $PomodoroSessionsTable,
              PomodoroSession
            >,
          ),
          PomodoroSession,
          PrefetchHooks Function()
        > {
  $$PomodoroSessionsTableTableManager(
    _$AppDatabase db,
    $PomodoroSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PomodoroSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PomodoroSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PomodoroSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> taskTitle = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> completedAt = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => PomodoroSessionsCompanion(
                id: id,
                taskTitle: taskTitle,
                durationMinutes: durationMinutes,
                mode: mode,
                completedAt: completedAt,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> taskTitle = const Value.absent(),
                required int durationMinutes,
                Value<String> mode = const Value.absent(),
                required String completedAt,
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => PomodoroSessionsCompanion.insert(
                id: id,
                taskTitle: taskTitle,
                durationMinutes: durationMinutes,
                mode: mode,
                completedAt: completedAt,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PomodoroSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PomodoroSessionsTable,
      PomodoroSession,
      $$PomodoroSessionsTableFilterComposer,
      $$PomodoroSessionsTableOrderingComposer,
      $$PomodoroSessionsTableAnnotationComposer,
      $$PomodoroSessionsTableCreateCompanionBuilder,
      $$PomodoroSessionsTableUpdateCompanionBuilder,
      (
        PomodoroSession,
        BaseReferences<_$AppDatabase, $PomodoroSessionsTable, PomodoroSession>,
      ),
      PomodoroSession,
      PrefetchHooks Function()
    >;
typedef $$CountdownsTableCreateCompanionBuilder =
    CountdownsCompanion Function({
      Value<int> id,
      required String title,
      required String targetDate,
      Value<String> category,
      required int colorValue,
      required int iconCodePoint,
      Value<String> notes,
      Value<int> remindDaysBefore,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });
typedef $$CountdownsTableUpdateCompanionBuilder =
    CountdownsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> targetDate,
      Value<String> category,
      Value<int> colorValue,
      Value<int> iconCodePoint,
      Value<String> notes,
      Value<int> remindDaysBefore,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });

class $$CountdownsTableFilterComposer
    extends Composer<_$AppDatabase, $CountdownsTable> {
  $$CountdownsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remindDaysBefore => $composableBuilder(
    column: $table.remindDaysBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CountdownsTableOrderingComposer
    extends Composer<_$AppDatabase, $CountdownsTable> {
  $$CountdownsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remindDaysBefore => $composableBuilder(
    column: $table.remindDaysBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CountdownsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CountdownsTable> {
  $$CountdownsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get remindDaysBefore => $composableBuilder(
    column: $table.remindDaysBefore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncUuid =>
      $composableBuilder(column: $table.syncUuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get syncDirty =>
      $composableBuilder(column: $table.syncDirty, builder: (column) => column);
}

class $$CountdownsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CountdownsTable,
          Countdown,
          $$CountdownsTableFilterComposer,
          $$CountdownsTableOrderingComposer,
          $$CountdownsTableAnnotationComposer,
          $$CountdownsTableCreateCompanionBuilder,
          $$CountdownsTableUpdateCompanionBuilder,
          (
            Countdown,
            BaseReferences<_$AppDatabase, $CountdownsTable, Countdown>,
          ),
          Countdown,
          PrefetchHooks Function()
        > {
  $$CountdownsTableTableManager(_$AppDatabase db, $CountdownsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CountdownsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CountdownsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CountdownsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> targetDate = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> colorValue = const Value.absent(),
                Value<int> iconCodePoint = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> remindDaysBefore = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => CountdownsCompanion(
                id: id,
                title: title,
                targetDate: targetDate,
                category: category,
                colorValue: colorValue,
                iconCodePoint: iconCodePoint,
                notes: notes,
                remindDaysBefore: remindDaysBefore,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String targetDate,
                Value<String> category = const Value.absent(),
                required int colorValue,
                required int iconCodePoint,
                Value<String> notes = const Value.absent(),
                Value<int> remindDaysBefore = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => CountdownsCompanion.insert(
                id: id,
                title: title,
                targetDate: targetDate,
                category: category,
                colorValue: colorValue,
                iconCodePoint: iconCodePoint,
                notes: notes,
                remindDaysBefore: remindDaysBefore,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CountdownsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CountdownsTable,
      Countdown,
      $$CountdownsTableFilterComposer,
      $$CountdownsTableOrderingComposer,
      $$CountdownsTableAnnotationComposer,
      $$CountdownsTableCreateCompanionBuilder,
      $$CountdownsTableUpdateCompanionBuilder,
      (Countdown, BaseReferences<_$AppDatabase, $CountdownsTable, Countdown>),
      Countdown,
      PrefetchHooks Function()
    >;
typedef $$VaultItemsTableCreateCompanionBuilder =
    VaultItemsCompanion Function({
      Value<int> id,
      required String itemType,
      required String title,
      required String category,
      required int iconCodePoint,
      required String encryptedPayload,
      Value<String?> expiryDateIso,
      Value<bool> isExpiringSoon,
      Value<bool> hasReminder,
      Value<bool> isDecoy,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });
typedef $$VaultItemsTableUpdateCompanionBuilder =
    VaultItemsCompanion Function({
      Value<int> id,
      Value<String> itemType,
      Value<String> title,
      Value<String> category,
      Value<int> iconCodePoint,
      Value<String> encryptedPayload,
      Value<String?> expiryDateIso,
      Value<bool> isExpiringSoon,
      Value<bool> hasReminder,
      Value<bool> isDecoy,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });

class $$VaultItemsTableFilterComposer
    extends Composer<_$AppDatabase, $VaultItemsTable> {
  $$VaultItemsTableFilterComposer({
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

  ColumnFilters<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get encryptedPayload => $composableBuilder(
    column: $table.encryptedPayload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiryDateIso => $composableBuilder(
    column: $table.expiryDateIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isExpiringSoon => $composableBuilder(
    column: $table.isExpiringSoon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasReminder => $composableBuilder(
    column: $table.hasReminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDecoy => $composableBuilder(
    column: $table.isDecoy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VaultItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $VaultItemsTable> {
  $$VaultItemsTableOrderingComposer({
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

  ColumnOrderings<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get encryptedPayload => $composableBuilder(
    column: $table.encryptedPayload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiryDateIso => $composableBuilder(
    column: $table.expiryDateIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isExpiringSoon => $composableBuilder(
    column: $table.isExpiringSoon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasReminder => $composableBuilder(
    column: $table.hasReminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDecoy => $composableBuilder(
    column: $table.isDecoy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VaultItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VaultItemsTable> {
  $$VaultItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemType =>
      $composableBuilder(column: $table.itemType, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get encryptedPayload => $composableBuilder(
    column: $table.encryptedPayload,
    builder: (column) => column,
  );

  GeneratedColumn<String> get expiryDateIso => $composableBuilder(
    column: $table.expiryDateIso,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isExpiringSoon => $composableBuilder(
    column: $table.isExpiringSoon,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasReminder => $composableBuilder(
    column: $table.hasReminder,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDecoy =>
      $composableBuilder(column: $table.isDecoy, builder: (column) => column);

  GeneratedColumn<String> get syncUuid =>
      $composableBuilder(column: $table.syncUuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get syncDirty =>
      $composableBuilder(column: $table.syncDirty, builder: (column) => column);
}

class $$VaultItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VaultItemsTable,
          VaultItem,
          $$VaultItemsTableFilterComposer,
          $$VaultItemsTableOrderingComposer,
          $$VaultItemsTableAnnotationComposer,
          $$VaultItemsTableCreateCompanionBuilder,
          $$VaultItemsTableUpdateCompanionBuilder,
          (
            VaultItem,
            BaseReferences<_$AppDatabase, $VaultItemsTable, VaultItem>,
          ),
          VaultItem,
          PrefetchHooks Function()
        > {
  $$VaultItemsTableTableManager(_$AppDatabase db, $VaultItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VaultItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VaultItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VaultItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> itemType = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> iconCodePoint = const Value.absent(),
                Value<String> encryptedPayload = const Value.absent(),
                Value<String?> expiryDateIso = const Value.absent(),
                Value<bool> isExpiringSoon = const Value.absent(),
                Value<bool> hasReminder = const Value.absent(),
                Value<bool> isDecoy = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => VaultItemsCompanion(
                id: id,
                itemType: itemType,
                title: title,
                category: category,
                iconCodePoint: iconCodePoint,
                encryptedPayload: encryptedPayload,
                expiryDateIso: expiryDateIso,
                isExpiringSoon: isExpiringSoon,
                hasReminder: hasReminder,
                isDecoy: isDecoy,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String itemType,
                required String title,
                required String category,
                required int iconCodePoint,
                required String encryptedPayload,
                Value<String?> expiryDateIso = const Value.absent(),
                Value<bool> isExpiringSoon = const Value.absent(),
                Value<bool> hasReminder = const Value.absent(),
                Value<bool> isDecoy = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => VaultItemsCompanion.insert(
                id: id,
                itemType: itemType,
                title: title,
                category: category,
                iconCodePoint: iconCodePoint,
                encryptedPayload: encryptedPayload,
                expiryDateIso: expiryDateIso,
                isExpiringSoon: isExpiringSoon,
                hasReminder: hasReminder,
                isDecoy: isDecoy,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VaultItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VaultItemsTable,
      VaultItem,
      $$VaultItemsTableFilterComposer,
      $$VaultItemsTableOrderingComposer,
      $$VaultItemsTableAnnotationComposer,
      $$VaultItemsTableCreateCompanionBuilder,
      $$VaultItemsTableUpdateCompanionBuilder,
      (VaultItem, BaseReferences<_$AppDatabase, $VaultItemsTable, VaultItem>),
      VaultItem,
      PrefetchHooks Function()
    >;
typedef $$VaultAttachmentsTableCreateCompanionBuilder =
    VaultAttachmentsCompanion Function({
      Value<int> id,
      Value<int?> vaultItemId,
      Value<int?> transactionId,
      required String fileName,
      required String mimeType,
      Value<int> byteSize,
      Value<String?> localEncPath,
      Value<String?> blobUuid,
      required String ivBase64,
      required String authTagBase64,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });
typedef $$VaultAttachmentsTableUpdateCompanionBuilder =
    VaultAttachmentsCompanion Function({
      Value<int> id,
      Value<int?> vaultItemId,
      Value<int?> transactionId,
      Value<String> fileName,
      Value<String> mimeType,
      Value<int> byteSize,
      Value<String?> localEncPath,
      Value<String?> blobUuid,
      Value<String> ivBase64,
      Value<String> authTagBase64,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });

class $$VaultAttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $VaultAttachmentsTable> {
  $$VaultAttachmentsTableFilterComposer({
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

  ColumnFilters<int> get vaultItemId => $composableBuilder(
    column: $table.vaultItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localEncPath => $composableBuilder(
    column: $table.localEncPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blobUuid => $composableBuilder(
    column: $table.blobUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ivBase64 => $composableBuilder(
    column: $table.ivBase64,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authTagBase64 => $composableBuilder(
    column: $table.authTagBase64,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VaultAttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $VaultAttachmentsTable> {
  $$VaultAttachmentsTableOrderingComposer({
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

  ColumnOrderings<int> get vaultItemId => $composableBuilder(
    column: $table.vaultItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localEncPath => $composableBuilder(
    column: $table.localEncPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blobUuid => $composableBuilder(
    column: $table.blobUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ivBase64 => $composableBuilder(
    column: $table.ivBase64,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authTagBase64 => $composableBuilder(
    column: $table.authTagBase64,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VaultAttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VaultAttachmentsTable> {
  $$VaultAttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get vaultItemId => $composableBuilder(
    column: $table.vaultItemId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get byteSize =>
      $composableBuilder(column: $table.byteSize, builder: (column) => column);

  GeneratedColumn<String> get localEncPath => $composableBuilder(
    column: $table.localEncPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get blobUuid =>
      $composableBuilder(column: $table.blobUuid, builder: (column) => column);

  GeneratedColumn<String> get ivBase64 =>
      $composableBuilder(column: $table.ivBase64, builder: (column) => column);

  GeneratedColumn<String> get authTagBase64 => $composableBuilder(
    column: $table.authTagBase64,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncUuid =>
      $composableBuilder(column: $table.syncUuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get syncDirty =>
      $composableBuilder(column: $table.syncDirty, builder: (column) => column);
}

class $$VaultAttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VaultAttachmentsTable,
          VaultAttachment,
          $$VaultAttachmentsTableFilterComposer,
          $$VaultAttachmentsTableOrderingComposer,
          $$VaultAttachmentsTableAnnotationComposer,
          $$VaultAttachmentsTableCreateCompanionBuilder,
          $$VaultAttachmentsTableUpdateCompanionBuilder,
          (
            VaultAttachment,
            BaseReferences<
              _$AppDatabase,
              $VaultAttachmentsTable,
              VaultAttachment
            >,
          ),
          VaultAttachment,
          PrefetchHooks Function()
        > {
  $$VaultAttachmentsTableTableManager(
    _$AppDatabase db,
    $VaultAttachmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VaultAttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VaultAttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VaultAttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> vaultItemId = const Value.absent(),
                Value<int?> transactionId = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<int> byteSize = const Value.absent(),
                Value<String?> localEncPath = const Value.absent(),
                Value<String?> blobUuid = const Value.absent(),
                Value<String> ivBase64 = const Value.absent(),
                Value<String> authTagBase64 = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => VaultAttachmentsCompanion(
                id: id,
                vaultItemId: vaultItemId,
                transactionId: transactionId,
                fileName: fileName,
                mimeType: mimeType,
                byteSize: byteSize,
                localEncPath: localEncPath,
                blobUuid: blobUuid,
                ivBase64: ivBase64,
                authTagBase64: authTagBase64,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> vaultItemId = const Value.absent(),
                Value<int?> transactionId = const Value.absent(),
                required String fileName,
                required String mimeType,
                Value<int> byteSize = const Value.absent(),
                Value<String?> localEncPath = const Value.absent(),
                Value<String?> blobUuid = const Value.absent(),
                required String ivBase64,
                required String authTagBase64,
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => VaultAttachmentsCompanion.insert(
                id: id,
                vaultItemId: vaultItemId,
                transactionId: transactionId,
                fileName: fileName,
                mimeType: mimeType,
                byteSize: byteSize,
                localEncPath: localEncPath,
                blobUuid: blobUuid,
                ivBase64: ivBase64,
                authTagBase64: authTagBase64,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VaultAttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VaultAttachmentsTable,
      VaultAttachment,
      $$VaultAttachmentsTableFilterComposer,
      $$VaultAttachmentsTableOrderingComposer,
      $$VaultAttachmentsTableAnnotationComposer,
      $$VaultAttachmentsTableCreateCompanionBuilder,
      $$VaultAttachmentsTableUpdateCompanionBuilder,
      (
        VaultAttachment,
        BaseReferences<_$AppDatabase, $VaultAttachmentsTable, VaultAttachment>,
      ),
      VaultAttachment,
      PrefetchHooks Function()
    >;
typedef $$SyncOutboxTableCreateCompanionBuilder =
    SyncOutboxCompanion Function({
      Value<int> id,
      required String entityType,
      required String entityUuid,
      required String operation,
      required String payloadJson,
      required String hlcTimestamp,
      required int createdAtMs,
      Value<int> attempts,
    });
typedef $$SyncOutboxTableUpdateCompanionBuilder =
    SyncOutboxCompanion Function({
      Value<int> id,
      Value<String> entityType,
      Value<String> entityUuid,
      Value<String> operation,
      Value<String> payloadJson,
      Value<String> hlcTimestamp,
      Value<int> createdAtMs,
      Value<int> attempts,
    });

class $$SyncOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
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

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityUuid => $composableBuilder(
    column: $table.entityUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlcTimestamp => $composableBuilder(
    column: $table.hlcTimestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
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

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityUuid => $composableBuilder(
    column: $table.entityUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlcTimestamp => $composableBuilder(
    column: $table.hlcTimestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityUuid => $composableBuilder(
    column: $table.entityUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hlcTimestamp => $composableBuilder(
    column: $table.hlcTimestamp,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);
}

class $$SyncOutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOutboxTable,
          SyncOutboxData,
          $$SyncOutboxTableFilterComposer,
          $$SyncOutboxTableOrderingComposer,
          $$SyncOutboxTableAnnotationComposer,
          $$SyncOutboxTableCreateCompanionBuilder,
          $$SyncOutboxTableUpdateCompanionBuilder,
          (
            SyncOutboxData,
            BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>,
          ),
          SyncOutboxData,
          PrefetchHooks Function()
        > {
  $$SyncOutboxTableTableManager(_$AppDatabase db, $SyncOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityUuid = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> hlcTimestamp = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> attempts = const Value.absent(),
              }) => SyncOutboxCompanion(
                id: id,
                entityType: entityType,
                entityUuid: entityUuid,
                operation: operation,
                payloadJson: payloadJson,
                hlcTimestamp: hlcTimestamp,
                createdAtMs: createdAtMs,
                attempts: attempts,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String entityType,
                required String entityUuid,
                required String operation,
                required String payloadJson,
                required String hlcTimestamp,
                required int createdAtMs,
                Value<int> attempts = const Value.absent(),
              }) => SyncOutboxCompanion.insert(
                id: id,
                entityType: entityType,
                entityUuid: entityUuid,
                operation: operation,
                payloadJson: payloadJson,
                hlcTimestamp: hlcTimestamp,
                createdAtMs: createdAtMs,
                attempts: attempts,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOutboxTable,
      SyncOutboxData,
      $$SyncOutboxTableFilterComposer,
      $$SyncOutboxTableOrderingComposer,
      $$SyncOutboxTableAnnotationComposer,
      $$SyncOutboxTableCreateCompanionBuilder,
      $$SyncOutboxTableUpdateCompanionBuilder,
      (
        SyncOutboxData,
        BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>,
      ),
      SyncOutboxData,
      PrefetchHooks Function()
    >;
typedef $$MerchantRulesTableCreateCompanionBuilder =
    MerchantRulesCompanion Function({
      Value<int> id,
      required String normalizedMerchant,
      required String displayTitle,
      required String categoryKey,
      Value<String> defaultMode,
      Value<int> usageCount,
      Value<int> updatedAtMs,
    });
typedef $$MerchantRulesTableUpdateCompanionBuilder =
    MerchantRulesCompanion Function({
      Value<int> id,
      Value<String> normalizedMerchant,
      Value<String> displayTitle,
      Value<String> categoryKey,
      Value<String> defaultMode,
      Value<int> usageCount,
      Value<int> updatedAtMs,
    });

class $$MerchantRulesTableFilterComposer
    extends Composer<_$AppDatabase, $MerchantRulesTable> {
  $$MerchantRulesTableFilterComposer({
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

  ColumnFilters<String> get normalizedMerchant => $composableBuilder(
    column: $table.normalizedMerchant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayTitle => $composableBuilder(
    column: $table.displayTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryKey => $composableBuilder(
    column: $table.categoryKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultMode => $composableBuilder(
    column: $table.defaultMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usageCount => $composableBuilder(
    column: $table.usageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MerchantRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $MerchantRulesTable> {
  $$MerchantRulesTableOrderingComposer({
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

  ColumnOrderings<String> get normalizedMerchant => $composableBuilder(
    column: $table.normalizedMerchant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayTitle => $composableBuilder(
    column: $table.displayTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryKey => $composableBuilder(
    column: $table.categoryKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultMode => $composableBuilder(
    column: $table.defaultMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usageCount => $composableBuilder(
    column: $table.usageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MerchantRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MerchantRulesTable> {
  $$MerchantRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get normalizedMerchant => $composableBuilder(
    column: $table.normalizedMerchant,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayTitle => $composableBuilder(
    column: $table.displayTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryKey => $composableBuilder(
    column: $table.categoryKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultMode => $composableBuilder(
    column: $table.defaultMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get usageCount => $composableBuilder(
    column: $table.usageCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$MerchantRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MerchantRulesTable,
          MerchantRule,
          $$MerchantRulesTableFilterComposer,
          $$MerchantRulesTableOrderingComposer,
          $$MerchantRulesTableAnnotationComposer,
          $$MerchantRulesTableCreateCompanionBuilder,
          $$MerchantRulesTableUpdateCompanionBuilder,
          (
            MerchantRule,
            BaseReferences<_$AppDatabase, $MerchantRulesTable, MerchantRule>,
          ),
          MerchantRule,
          PrefetchHooks Function()
        > {
  $$MerchantRulesTableTableManager(_$AppDatabase db, $MerchantRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MerchantRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MerchantRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MerchantRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> normalizedMerchant = const Value.absent(),
                Value<String> displayTitle = const Value.absent(),
                Value<String> categoryKey = const Value.absent(),
                Value<String> defaultMode = const Value.absent(),
                Value<int> usageCount = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
              }) => MerchantRulesCompanion(
                id: id,
                normalizedMerchant: normalizedMerchant,
                displayTitle: displayTitle,
                categoryKey: categoryKey,
                defaultMode: defaultMode,
                usageCount: usageCount,
                updatedAtMs: updatedAtMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String normalizedMerchant,
                required String displayTitle,
                required String categoryKey,
                Value<String> defaultMode = const Value.absent(),
                Value<int> usageCount = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
              }) => MerchantRulesCompanion.insert(
                id: id,
                normalizedMerchant: normalizedMerchant,
                displayTitle: displayTitle,
                categoryKey: categoryKey,
                defaultMode: defaultMode,
                usageCount: usageCount,
                updatedAtMs: updatedAtMs,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MerchantRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MerchantRulesTable,
      MerchantRule,
      $$MerchantRulesTableFilterComposer,
      $$MerchantRulesTableOrderingComposer,
      $$MerchantRulesTableAnnotationComposer,
      $$MerchantRulesTableCreateCompanionBuilder,
      $$MerchantRulesTableUpdateCompanionBuilder,
      (
        MerchantRule,
        BaseReferences<_$AppDatabase, $MerchantRulesTable, MerchantRule>,
      ),
      MerchantRule,
      PrefetchHooks Function()
    >;
typedef $$LifeGoalsTableCreateCompanionBuilder =
    LifeGoalsCompanion Function({
      Value<int> id,
      required String title,
      required String kind,
      Value<double> targetAmount,
      Value<double> savedAmount,
      Value<double> monthlyContribution,
      Value<String?> targetDateIso,
      Value<int?> linkedHabitId,
      Value<bool> roundUpEnabled,
      required int colorValue,
      required int iconCodePoint,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });
typedef $$LifeGoalsTableUpdateCompanionBuilder =
    LifeGoalsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> kind,
      Value<double> targetAmount,
      Value<double> savedAmount,
      Value<double> monthlyContribution,
      Value<String?> targetDateIso,
      Value<int?> linkedHabitId,
      Value<bool> roundUpEnabled,
      Value<int> colorValue,
      Value<int> iconCodePoint,
      Value<String?> syncUuid,
      Value<int> updatedAtMs,
      Value<int?> deletedAtMs,
      Value<bool> syncDirty,
    });

class $$LifeGoalsTableFilterComposer
    extends Composer<_$AppDatabase, $LifeGoalsTable> {
  $$LifeGoalsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get savedAmount => $composableBuilder(
    column: $table.savedAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get monthlyContribution => $composableBuilder(
    column: $table.monthlyContribution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetDateIso => $composableBuilder(
    column: $table.targetDateIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get linkedHabitId => $composableBuilder(
    column: $table.linkedHabitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get roundUpEnabled => $composableBuilder(
    column: $table.roundUpEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LifeGoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $LifeGoalsTable> {
  $$LifeGoalsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get savedAmount => $composableBuilder(
    column: $table.savedAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get monthlyContribution => $composableBuilder(
    column: $table.monthlyContribution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetDateIso => $composableBuilder(
    column: $table.targetDateIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get linkedHabitId => $composableBuilder(
    column: $table.linkedHabitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get roundUpEnabled => $composableBuilder(
    column: $table.roundUpEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncUuid => $composableBuilder(
    column: $table.syncUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncDirty => $composableBuilder(
    column: $table.syncDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LifeGoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LifeGoalsTable> {
  $$LifeGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get savedAmount => $composableBuilder(
    column: $table.savedAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get monthlyContribution => $composableBuilder(
    column: $table.monthlyContribution,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetDateIso => $composableBuilder(
    column: $table.targetDateIso,
    builder: (column) => column,
  );

  GeneratedColumn<int> get linkedHabitId => $composableBuilder(
    column: $table.linkedHabitId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get roundUpEnabled => $composableBuilder(
    column: $table.roundUpEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get iconCodePoint => $composableBuilder(
    column: $table.iconCodePoint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncUuid =>
      $composableBuilder(column: $table.syncUuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get syncDirty =>
      $composableBuilder(column: $table.syncDirty, builder: (column) => column);
}

class $$LifeGoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LifeGoalsTable,
          LifeGoal,
          $$LifeGoalsTableFilterComposer,
          $$LifeGoalsTableOrderingComposer,
          $$LifeGoalsTableAnnotationComposer,
          $$LifeGoalsTableCreateCompanionBuilder,
          $$LifeGoalsTableUpdateCompanionBuilder,
          (LifeGoal, BaseReferences<_$AppDatabase, $LifeGoalsTable, LifeGoal>),
          LifeGoal,
          PrefetchHooks Function()
        > {
  $$LifeGoalsTableTableManager(_$AppDatabase db, $LifeGoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LifeGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LifeGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LifeGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<double> targetAmount = const Value.absent(),
                Value<double> savedAmount = const Value.absent(),
                Value<double> monthlyContribution = const Value.absent(),
                Value<String?> targetDateIso = const Value.absent(),
                Value<int?> linkedHabitId = const Value.absent(),
                Value<bool> roundUpEnabled = const Value.absent(),
                Value<int> colorValue = const Value.absent(),
                Value<int> iconCodePoint = const Value.absent(),
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => LifeGoalsCompanion(
                id: id,
                title: title,
                kind: kind,
                targetAmount: targetAmount,
                savedAmount: savedAmount,
                monthlyContribution: monthlyContribution,
                targetDateIso: targetDateIso,
                linkedHabitId: linkedHabitId,
                roundUpEnabled: roundUpEnabled,
                colorValue: colorValue,
                iconCodePoint: iconCodePoint,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String kind,
                Value<double> targetAmount = const Value.absent(),
                Value<double> savedAmount = const Value.absent(),
                Value<double> monthlyContribution = const Value.absent(),
                Value<String?> targetDateIso = const Value.absent(),
                Value<int?> linkedHabitId = const Value.absent(),
                Value<bool> roundUpEnabled = const Value.absent(),
                required int colorValue,
                required int iconCodePoint,
                Value<String?> syncUuid = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<bool> syncDirty = const Value.absent(),
              }) => LifeGoalsCompanion.insert(
                id: id,
                title: title,
                kind: kind,
                targetAmount: targetAmount,
                savedAmount: savedAmount,
                monthlyContribution: monthlyContribution,
                targetDateIso: targetDateIso,
                linkedHabitId: linkedHabitId,
                roundUpEnabled: roundUpEnabled,
                colorValue: colorValue,
                iconCodePoint: iconCodePoint,
                syncUuid: syncUuid,
                updatedAtMs: updatedAtMs,
                deletedAtMs: deletedAtMs,
                syncDirty: syncDirty,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LifeGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LifeGoalsTable,
      LifeGoal,
      $$LifeGoalsTableFilterComposer,
      $$LifeGoalsTableOrderingComposer,
      $$LifeGoalsTableAnnotationComposer,
      $$LifeGoalsTableCreateCompanionBuilder,
      $$LifeGoalsTableUpdateCompanionBuilder,
      (LifeGoal, BaseReferences<_$AppDatabase, $LifeGoalsTable, LifeGoal>),
      LifeGoal,
      PrefetchHooks Function()
    >;
typedef $$DailyEnergyLogsTableCreateCompanionBuilder =
    DailyEnergyLogsCompanion Function({
      required String dateIso,
      required int energyLevel,
      Value<String> focusIntention,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });
typedef $$DailyEnergyLogsTableUpdateCompanionBuilder =
    DailyEnergyLogsCompanion Function({
      Value<String> dateIso,
      Value<int> energyLevel,
      Value<String> focusIntention,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });

class $$DailyEnergyLogsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyEnergyLogsTable> {
  $$DailyEnergyLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dateIso => $composableBuilder(
    column: $table.dateIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get energyLevel => $composableBuilder(
    column: $table.energyLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get focusIntention => $composableBuilder(
    column: $table.focusIntention,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyEnergyLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyEnergyLogsTable> {
  $$DailyEnergyLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dateIso => $composableBuilder(
    column: $table.dateIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get energyLevel => $composableBuilder(
    column: $table.energyLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get focusIntention => $composableBuilder(
    column: $table.focusIntention,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyEnergyLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyEnergyLogsTable> {
  $$DailyEnergyLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dateIso =>
      $composableBuilder(column: $table.dateIso, builder: (column) => column);

  GeneratedColumn<int> get energyLevel => $composableBuilder(
    column: $table.energyLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get focusIntention => $composableBuilder(
    column: $table.focusIntention,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$DailyEnergyLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyEnergyLogsTable,
          DailyEnergyLog,
          $$DailyEnergyLogsTableFilterComposer,
          $$DailyEnergyLogsTableOrderingComposer,
          $$DailyEnergyLogsTableAnnotationComposer,
          $$DailyEnergyLogsTableCreateCompanionBuilder,
          $$DailyEnergyLogsTableUpdateCompanionBuilder,
          (
            DailyEnergyLog,
            BaseReferences<
              _$AppDatabase,
              $DailyEnergyLogsTable,
              DailyEnergyLog
            >,
          ),
          DailyEnergyLog,
          PrefetchHooks Function()
        > {
  $$DailyEnergyLogsTableTableManager(
    _$AppDatabase db,
    $DailyEnergyLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyEnergyLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyEnergyLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyEnergyLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> dateIso = const Value.absent(),
                Value<int> energyLevel = const Value.absent(),
                Value<String> focusIntention = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyEnergyLogsCompanion(
                dateIso: dateIso,
                energyLevel: energyLevel,
                focusIntention: focusIntention,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dateIso,
                required int energyLevel,
                Value<String> focusIntention = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyEnergyLogsCompanion.insert(
                dateIso: dateIso,
                energyLevel: energyLevel,
                focusIntention: focusIntention,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyEnergyLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyEnergyLogsTable,
      DailyEnergyLog,
      $$DailyEnergyLogsTableFilterComposer,
      $$DailyEnergyLogsTableOrderingComposer,
      $$DailyEnergyLogsTableAnnotationComposer,
      $$DailyEnergyLogsTableCreateCompanionBuilder,
      $$DailyEnergyLogsTableUpdateCompanionBuilder,
      (
        DailyEnergyLog,
        BaseReferences<_$AppDatabase, $DailyEnergyLogsTable, DailyEnergyLog>,
      ),
      DailyEnergyLog,
      PrefetchHooks Function()
    >;
typedef $$AutomationRulesTableCreateCompanionBuilder =
    AutomationRulesCompanion Function({
      required String ruleKey,
      Value<bool> isEnabled,
      Value<String> configJson,
      Value<int> lastTriggeredAtMs,
      Value<int> rowid,
    });
typedef $$AutomationRulesTableUpdateCompanionBuilder =
    AutomationRulesCompanion Function({
      Value<String> ruleKey,
      Value<bool> isEnabled,
      Value<String> configJson,
      Value<int> lastTriggeredAtMs,
      Value<int> rowid,
    });

class $$AutomationRulesTableFilterComposer
    extends Composer<_$AppDatabase, $AutomationRulesTable> {
  $$AutomationRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ruleKey => $composableBuilder(
    column: $table.ruleKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastTriggeredAtMs => $composableBuilder(
    column: $table.lastTriggeredAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AutomationRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $AutomationRulesTable> {
  $$AutomationRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ruleKey => $composableBuilder(
    column: $table.ruleKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastTriggeredAtMs => $composableBuilder(
    column: $table.lastTriggeredAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AutomationRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AutomationRulesTable> {
  $$AutomationRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ruleKey =>
      $composableBuilder(column: $table.ruleKey, builder: (column) => column);

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastTriggeredAtMs => $composableBuilder(
    column: $table.lastTriggeredAtMs,
    builder: (column) => column,
  );
}

class $$AutomationRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AutomationRulesTable,
          AutomationRule,
          $$AutomationRulesTableFilterComposer,
          $$AutomationRulesTableOrderingComposer,
          $$AutomationRulesTableAnnotationComposer,
          $$AutomationRulesTableCreateCompanionBuilder,
          $$AutomationRulesTableUpdateCompanionBuilder,
          (
            AutomationRule,
            BaseReferences<
              _$AppDatabase,
              $AutomationRulesTable,
              AutomationRule
            >,
          ),
          AutomationRule,
          PrefetchHooks Function()
        > {
  $$AutomationRulesTableTableManager(
    _$AppDatabase db,
    $AutomationRulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AutomationRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AutomationRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AutomationRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ruleKey = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<String> configJson = const Value.absent(),
                Value<int> lastTriggeredAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AutomationRulesCompanion(
                ruleKey: ruleKey,
                isEnabled: isEnabled,
                configJson: configJson,
                lastTriggeredAtMs: lastTriggeredAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ruleKey,
                Value<bool> isEnabled = const Value.absent(),
                Value<String> configJson = const Value.absent(),
                Value<int> lastTriggeredAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AutomationRulesCompanion.insert(
                ruleKey: ruleKey,
                isEnabled: isEnabled,
                configJson: configJson,
                lastTriggeredAtMs: lastTriggeredAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AutomationRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AutomationRulesTable,
      AutomationRule,
      $$AutomationRulesTableFilterComposer,
      $$AutomationRulesTableOrderingComposer,
      $$AutomationRulesTableAnnotationComposer,
      $$AutomationRulesTableCreateCompanionBuilder,
      $$AutomationRulesTableUpdateCompanionBuilder,
      (
        AutomationRule,
        BaseReferences<_$AppDatabase, $AutomationRulesTable, AutomationRule>,
      ),
      AutomationRule,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$HabitsTableTableManager get habits =>
      $$HabitsTableTableManager(_db, _db.habits);
  $$HabitDetailsTableTableManager get habitDetails =>
      $$HabitDetailsTableTableManager(_db, _db.habitDetails);
  $$TimelineItemsTableTableManager get timelineItems =>
      $$TimelineItemsTableTableManager(_db, _db.timelineItems);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$BudgetSettingsTableTableManager get budgetSettings =>
      $$BudgetSettingsTableTableManager(_db, _db.budgetSettings);
  $$SubscriptionsTableTableManager get subscriptions =>
      $$SubscriptionsTableTableManager(_db, _db.subscriptions);
  $$IouEntriesTableTableManager get iouEntries =>
      $$IouEntriesTableTableManager(_db, _db.iouEntries);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$PlannerItemsTableTableManager get plannerItems =>
      $$PlannerItemsTableTableManager(_db, _db.plannerItems);
  $$CategoryBudgetsTableTableManager get categoryBudgets =>
      $$CategoryBudgetsTableTableManager(_db, _db.categoryBudgets);
  $$MoneyAccountsTableTableManager get moneyAccounts =>
      $$MoneyAccountsTableTableManager(_db, _db.moneyAccounts);
  $$PomodoroSessionsTableTableManager get pomodoroSessions =>
      $$PomodoroSessionsTableTableManager(_db, _db.pomodoroSessions);
  $$CountdownsTableTableManager get countdowns =>
      $$CountdownsTableTableManager(_db, _db.countdowns);
  $$VaultItemsTableTableManager get vaultItems =>
      $$VaultItemsTableTableManager(_db, _db.vaultItems);
  $$VaultAttachmentsTableTableManager get vaultAttachments =>
      $$VaultAttachmentsTableTableManager(_db, _db.vaultAttachments);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
  $$MerchantRulesTableTableManager get merchantRules =>
      $$MerchantRulesTableTableManager(_db, _db.merchantRules);
  $$LifeGoalsTableTableManager get lifeGoals =>
      $$LifeGoalsTableTableManager(_db, _db.lifeGoals);
  $$DailyEnergyLogsTableTableManager get dailyEnergyLogs =>
      $$DailyEnergyLogsTableTableManager(_db, _db.dailyEnergyLogs);
  $$AutomationRulesTableTableManager get automationRules =>
      $$AutomationRulesTableTableManager(_db, _db.automationRules);
}
