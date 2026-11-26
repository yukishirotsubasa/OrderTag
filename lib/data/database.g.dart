// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $OrderRecordsTable extends OrderRecords
    with TableInfo<$OrderRecordsTable, OrderRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderRecordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _lastOpenedAtMeta = const VerificationMeta(
    'lastOpenedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastOpenedAt = GeneratedColumn<DateTime>(
    'last_opened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, createdAt, lastOpenedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderRecord> instance, {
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
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_opened_at')) {
      context.handle(
        _lastOpenedAtMeta,
        lastOpenedAt.isAcceptableOrUnknown(
          data['last_opened_at']!,
          _lastOpenedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastOpenedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OrderRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      lastOpenedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_opened_at'],
      )!,
    );
  }

  @override
  $OrderRecordsTable createAlias(String alias) {
    return $OrderRecordsTable(attachedDatabase, alias);
  }
}

class OrderRecord extends DataClass implements Insertable<OrderRecord> {
  final int id;
  final String name;
  final DateTime createdAt;
  final DateTime lastOpenedAt;
  const OrderRecord({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.lastOpenedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['last_opened_at'] = Variable<DateTime>(lastOpenedAt);
    return map;
  }

  OrderRecordsCompanion toCompanion(bool nullToAbsent) {
    return OrderRecordsCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
      lastOpenedAt: Value(lastOpenedAt),
    );
  }

  factory OrderRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderRecord(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastOpenedAt: serializer.fromJson<DateTime>(json['lastOpenedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastOpenedAt': serializer.toJson<DateTime>(lastOpenedAt),
    };
  }

  OrderRecord copyWith({
    int? id,
    String? name,
    DateTime? createdAt,
    DateTime? lastOpenedAt,
  }) => OrderRecord(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
    lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
  );
  OrderRecord copyWithCompanion(OrderRecordsCompanion data) {
    return OrderRecord(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastOpenedAt: data.lastOpenedAt.present
          ? data.lastOpenedAt.value
          : this.lastOpenedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderRecord(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastOpenedAt: $lastOpenedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, createdAt, lastOpenedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderRecord &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt &&
          other.lastOpenedAt == this.lastOpenedAt);
}

class OrderRecordsCompanion extends UpdateCompanion<OrderRecord> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<DateTime> lastOpenedAt;
  const OrderRecordsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
  });
  OrderRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required DateTime createdAt,
    required DateTime lastOpenedAt,
  }) : name = Value(name),
       createdAt = Value(createdAt),
       lastOpenedAt = Value(lastOpenedAt);
  static Insertable<OrderRecord> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastOpenedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (lastOpenedAt != null) 'last_opened_at': lastOpenedAt,
    });
  }

  OrderRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<DateTime>? lastOpenedAt,
  }) {
    return OrderRecordsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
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
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastOpenedAt.present) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderRecordsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastOpenedAt: $lastOpenedAt')
          ..write(')'))
        .toString();
  }
}

class $RecordImagesTable extends RecordImages
    with TableInfo<$RecordImagesTable, RecordImage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordImagesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<int> recordId = GeneratedColumn<int>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES order_records (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    recordId,
    fileName,
    width,
    height,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'record_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecordImage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecordImage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecordImage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}record_id'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $RecordImagesTable createAlias(String alias) {
    return $RecordImagesTable(attachedDatabase, alias);
  }
}

class RecordImage extends DataClass implements Insertable<RecordImage> {
  final int id;
  final int recordId;

  /// File name inside the app image directory (not an absolute path).
  final String fileName;
  final int width;
  final int height;
  final int sortOrder;
  const RecordImage({
    required this.id,
    required this.recordId,
    required this.fileName,
    required this.width,
    required this.height,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['record_id'] = Variable<int>(recordId);
    map['file_name'] = Variable<String>(fileName);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  RecordImagesCompanion toCompanion(bool nullToAbsent) {
    return RecordImagesCompanion(
      id: Value(id),
      recordId: Value(recordId),
      fileName: Value(fileName),
      width: Value(width),
      height: Value(height),
      sortOrder: Value(sortOrder),
    );
  }

  factory RecordImage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecordImage(
      id: serializer.fromJson<int>(json['id']),
      recordId: serializer.fromJson<int>(json['recordId']),
      fileName: serializer.fromJson<String>(json['fileName']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'recordId': serializer.toJson<int>(recordId),
      'fileName': serializer.toJson<String>(fileName),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  RecordImage copyWith({
    int? id,
    int? recordId,
    String? fileName,
    int? width,
    int? height,
    int? sortOrder,
  }) => RecordImage(
    id: id ?? this.id,
    recordId: recordId ?? this.recordId,
    fileName: fileName ?? this.fileName,
    width: width ?? this.width,
    height: height ?? this.height,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  RecordImage copyWithCompanion(RecordImagesCompanion data) {
    return RecordImage(
      id: data.id.present ? data.id.value : this.id,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecordImage(')
          ..write('id: $id, ')
          ..write('recordId: $recordId, ')
          ..write('fileName: $fileName, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, recordId, fileName, width, height, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecordImage &&
          other.id == this.id &&
          other.recordId == this.recordId &&
          other.fileName == this.fileName &&
          other.width == this.width &&
          other.height == this.height &&
          other.sortOrder == this.sortOrder);
}

class RecordImagesCompanion extends UpdateCompanion<RecordImage> {
  final Value<int> id;
  final Value<int> recordId;
  final Value<String> fileName;
  final Value<int> width;
  final Value<int> height;
  final Value<int> sortOrder;
  const RecordImagesCompanion({
    this.id = const Value.absent(),
    this.recordId = const Value.absent(),
    this.fileName = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  RecordImagesCompanion.insert({
    this.id = const Value.absent(),
    required int recordId,
    required String fileName,
    required int width,
    required int height,
    required int sortOrder,
  }) : recordId = Value(recordId),
       fileName = Value(fileName),
       width = Value(width),
       height = Value(height),
       sortOrder = Value(sortOrder);
  static Insertable<RecordImage> custom({
    Expression<int>? id,
    Expression<int>? recordId,
    Expression<String>? fileName,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recordId != null) 'record_id': recordId,
      if (fileName != null) 'file_name': fileName,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  RecordImagesCompanion copyWith({
    Value<int>? id,
    Value<int>? recordId,
    Value<String>? fileName,
    Value<int>? width,
    Value<int>? height,
    Value<int>? sortOrder,
  }) {
    return RecordImagesCompanion(
      id: id ?? this.id,
      recordId: recordId ?? this.recordId,
      fileName: fileName ?? this.fileName,
      width: width ?? this.width,
      height: height ?? this.height,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<int>(recordId.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordImagesCompanion(')
          ..write('id: $id, ')
          ..write('recordId: $recordId, ')
          ..write('fileName: $fileName, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $IconStylesTable extends IconStyles
    with TableInfo<$IconStylesTable, IconStyle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IconStylesTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<IconType, int> type =
      GeneratedColumn<int>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<IconType>($IconStylesTable.$convertertype);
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
  static const VerificationMeta _sizeOverrideMeta = const VerificationMeta(
    'sizeOverride',
  );
  @override
  late final GeneratedColumn<double> sizeOverride = GeneratedColumn<double>(
    'size_override',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
    'pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pinOrderMeta = const VerificationMeta(
    'pinOrder',
  );
  @override
  late final GeneratedColumn<int> pinOrder = GeneratedColumn<int>(
    'pin_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
    'hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    content,
    sizeOverride,
    pinned,
    pinOrder,
    hidden,
    lastUsedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'icon_styles';
  @override
  VerificationContext validateIntegrity(
    Insertable<IconStyle> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('size_override')) {
      context.handle(
        _sizeOverrideMeta,
        sizeOverride.isAcceptableOrUnknown(
          data['size_override']!,
          _sizeOverrideMeta,
        ),
      );
    }
    if (data.containsKey('pinned')) {
      context.handle(
        _pinnedMeta,
        pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta),
      );
    }
    if (data.containsKey('pin_order')) {
      context.handle(
        _pinOrderMeta,
        pinOrder.isAcceptableOrUnknown(data['pin_order']!, _pinOrderMeta),
      );
    }
    if (data.containsKey('hidden')) {
      context.handle(
        _hiddenMeta,
        hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta),
      );
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IconStyle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IconStyle(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: $IconStylesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}type'],
        )!,
      ),
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      sizeOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}size_override'],
      ),
      pinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pinned'],
      )!,
      pinOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pin_order'],
      )!,
      hidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hidden'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_used_at'],
      ),
    );
  }

  @override
  $IconStylesTable createAlias(String alias) {
    return $IconStylesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<IconType, int, int> $convertertype =
      const EnumIndexConverter<IconType>(IconType.values);
}

class IconStyle extends DataClass implements Insertable<IconStyle> {
  final int id;
  final IconType type;

  /// Text / emoji content, or the image file name for [IconType.image].
  final String content;

  /// Replaces the global scale when set (0.5–2.0).
  final double? sizeOverride;
  final bool pinned;
  final int pinOrder;
  final bool hidden;
  final DateTime? lastUsedAt;
  const IconStyle({
    required this.id,
    required this.type,
    required this.content,
    this.sizeOverride,
    required this.pinned,
    required this.pinOrder,
    required this.hidden,
    this.lastUsedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['type'] = Variable<int>($IconStylesTable.$convertertype.toSql(type));
    }
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || sizeOverride != null) {
      map['size_override'] = Variable<double>(sizeOverride);
    }
    map['pinned'] = Variable<bool>(pinned);
    map['pin_order'] = Variable<int>(pinOrder);
    map['hidden'] = Variable<bool>(hidden);
    if (!nullToAbsent || lastUsedAt != null) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    }
    return map;
  }

  IconStylesCompanion toCompanion(bool nullToAbsent) {
    return IconStylesCompanion(
      id: Value(id),
      type: Value(type),
      content: Value(content),
      sizeOverride: sizeOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(sizeOverride),
      pinned: Value(pinned),
      pinOrder: Value(pinOrder),
      hidden: Value(hidden),
      lastUsedAt: lastUsedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUsedAt),
    );
  }

  factory IconStyle.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IconStyle(
      id: serializer.fromJson<int>(json['id']),
      type: $IconStylesTable.$convertertype.fromJson(
        serializer.fromJson<int>(json['type']),
      ),
      content: serializer.fromJson<String>(json['content']),
      sizeOverride: serializer.fromJson<double?>(json['sizeOverride']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      pinOrder: serializer.fromJson<int>(json['pinOrder']),
      hidden: serializer.fromJson<bool>(json['hidden']),
      lastUsedAt: serializer.fromJson<DateTime?>(json['lastUsedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<int>(
        $IconStylesTable.$convertertype.toJson(type),
      ),
      'content': serializer.toJson<String>(content),
      'sizeOverride': serializer.toJson<double?>(sizeOverride),
      'pinned': serializer.toJson<bool>(pinned),
      'pinOrder': serializer.toJson<int>(pinOrder),
      'hidden': serializer.toJson<bool>(hidden),
      'lastUsedAt': serializer.toJson<DateTime?>(lastUsedAt),
    };
  }

  IconStyle copyWith({
    int? id,
    IconType? type,
    String? content,
    Value<double?> sizeOverride = const Value.absent(),
    bool? pinned,
    int? pinOrder,
    bool? hidden,
    Value<DateTime?> lastUsedAt = const Value.absent(),
  }) => IconStyle(
    id: id ?? this.id,
    type: type ?? this.type,
    content: content ?? this.content,
    sizeOverride: sizeOverride.present ? sizeOverride.value : this.sizeOverride,
    pinned: pinned ?? this.pinned,
    pinOrder: pinOrder ?? this.pinOrder,
    hidden: hidden ?? this.hidden,
    lastUsedAt: lastUsedAt.present ? lastUsedAt.value : this.lastUsedAt,
  );
  IconStyle copyWithCompanion(IconStylesCompanion data) {
    return IconStyle(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      content: data.content.present ? data.content.value : this.content,
      sizeOverride: data.sizeOverride.present
          ? data.sizeOverride.value
          : this.sizeOverride,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      pinOrder: data.pinOrder.present ? data.pinOrder.value : this.pinOrder,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IconStyle(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('content: $content, ')
          ..write('sizeOverride: $sizeOverride, ')
          ..write('pinned: $pinned, ')
          ..write('pinOrder: $pinOrder, ')
          ..write('hidden: $hidden, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    content,
    sizeOverride,
    pinned,
    pinOrder,
    hidden,
    lastUsedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IconStyle &&
          other.id == this.id &&
          other.type == this.type &&
          other.content == this.content &&
          other.sizeOverride == this.sizeOverride &&
          other.pinned == this.pinned &&
          other.pinOrder == this.pinOrder &&
          other.hidden == this.hidden &&
          other.lastUsedAt == this.lastUsedAt);
}

class IconStylesCompanion extends UpdateCompanion<IconStyle> {
  final Value<int> id;
  final Value<IconType> type;
  final Value<String> content;
  final Value<double?> sizeOverride;
  final Value<bool> pinned;
  final Value<int> pinOrder;
  final Value<bool> hidden;
  final Value<DateTime?> lastUsedAt;
  const IconStylesCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.content = const Value.absent(),
    this.sizeOverride = const Value.absent(),
    this.pinned = const Value.absent(),
    this.pinOrder = const Value.absent(),
    this.hidden = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
  });
  IconStylesCompanion.insert({
    this.id = const Value.absent(),
    required IconType type,
    required String content,
    this.sizeOverride = const Value.absent(),
    this.pinned = const Value.absent(),
    this.pinOrder = const Value.absent(),
    this.hidden = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
  }) : type = Value(type),
       content = Value(content);
  static Insertable<IconStyle> custom({
    Expression<int>? id,
    Expression<int>? type,
    Expression<String>? content,
    Expression<double>? sizeOverride,
    Expression<bool>? pinned,
    Expression<int>? pinOrder,
    Expression<bool>? hidden,
    Expression<DateTime>? lastUsedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (content != null) 'content': content,
      if (sizeOverride != null) 'size_override': sizeOverride,
      if (pinned != null) 'pinned': pinned,
      if (pinOrder != null) 'pin_order': pinOrder,
      if (hidden != null) 'hidden': hidden,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
    });
  }

  IconStylesCompanion copyWith({
    Value<int>? id,
    Value<IconType>? type,
    Value<String>? content,
    Value<double?>? sizeOverride,
    Value<bool>? pinned,
    Value<int>? pinOrder,
    Value<bool>? hidden,
    Value<DateTime?>? lastUsedAt,
  }) {
    return IconStylesCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      content: content ?? this.content,
      sizeOverride: sizeOverride ?? this.sizeOverride,
      pinned: pinned ?? this.pinned,
      pinOrder: pinOrder ?? this.pinOrder,
      hidden: hidden ?? this.hidden,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(
        $IconStylesTable.$convertertype.toSql(type.value),
      );
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (sizeOverride.present) {
      map['size_override'] = Variable<double>(sizeOverride.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (pinOrder.present) {
      map['pin_order'] = Variable<int>(pinOrder.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IconStylesCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('content: $content, ')
          ..write('sizeOverride: $sizeOverride, ')
          ..write('pinned: $pinned, ')
          ..write('pinOrder: $pinOrder, ')
          ..write('hidden: $hidden, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }
}

class $PlacedIconsTable extends PlacedIcons
    with TableInfo<$PlacedIconsTable, PlacedIcon> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlacedIconsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _imageIdMeta = const VerificationMeta(
    'imageId',
  );
  @override
  late final GeneratedColumn<int> imageId = GeneratedColumn<int>(
    'image_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES record_images (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _styleIdMeta = const VerificationMeta(
    'styleId',
  );
  @override
  late final GeneratedColumn<int> styleId = GeneratedColumn<int>(
    'style_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES icon_styles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _xMeta = const VerificationMeta('x');
  @override
  late final GeneratedColumn<double> x = GeneratedColumn<double>(
    'x',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yMeta = const VerificationMeta('y');
  @override
  late final GeneratedColumn<double> y = GeneratedColumn<double>(
    'y',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, imageId, styleId, x, y];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'placed_icons';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlacedIcon> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('image_id')) {
      context.handle(
        _imageIdMeta,
        imageId.isAcceptableOrUnknown(data['image_id']!, _imageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_imageIdMeta);
    }
    if (data.containsKey('style_id')) {
      context.handle(
        _styleIdMeta,
        styleId.isAcceptableOrUnknown(data['style_id']!, _styleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_styleIdMeta);
    }
    if (data.containsKey('x')) {
      context.handle(_xMeta, x.isAcceptableOrUnknown(data['x']!, _xMeta));
    } else if (isInserting) {
      context.missing(_xMeta);
    }
    if (data.containsKey('y')) {
      context.handle(_yMeta, y.isAcceptableOrUnknown(data['y']!, _yMeta));
    } else if (isInserting) {
      context.missing(_yMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlacedIcon map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlacedIcon(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      imageId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}image_id'],
      )!,
      styleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}style_id'],
      )!,
      x: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}x'],
      )!,
      y: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}y'],
      )!,
    );
  }

  @override
  $PlacedIconsTable createAlias(String alias) {
    return $PlacedIconsTable(attachedDatabase, alias);
  }
}

class PlacedIcon extends DataClass implements Insertable<PlacedIcon> {
  final int id;
  final int imageId;
  final int styleId;

  /// Normalized centre position on the image (0..1).
  final double x;
  final double y;
  const PlacedIcon({
    required this.id,
    required this.imageId,
    required this.styleId,
    required this.x,
    required this.y,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['image_id'] = Variable<int>(imageId);
    map['style_id'] = Variable<int>(styleId);
    map['x'] = Variable<double>(x);
    map['y'] = Variable<double>(y);
    return map;
  }

  PlacedIconsCompanion toCompanion(bool nullToAbsent) {
    return PlacedIconsCompanion(
      id: Value(id),
      imageId: Value(imageId),
      styleId: Value(styleId),
      x: Value(x),
      y: Value(y),
    );
  }

  factory PlacedIcon.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlacedIcon(
      id: serializer.fromJson<int>(json['id']),
      imageId: serializer.fromJson<int>(json['imageId']),
      styleId: serializer.fromJson<int>(json['styleId']),
      x: serializer.fromJson<double>(json['x']),
      y: serializer.fromJson<double>(json['y']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'imageId': serializer.toJson<int>(imageId),
      'styleId': serializer.toJson<int>(styleId),
      'x': serializer.toJson<double>(x),
      'y': serializer.toJson<double>(y),
    };
  }

  PlacedIcon copyWith({
    int? id,
    int? imageId,
    int? styleId,
    double? x,
    double? y,
  }) => PlacedIcon(
    id: id ?? this.id,
    imageId: imageId ?? this.imageId,
    styleId: styleId ?? this.styleId,
    x: x ?? this.x,
    y: y ?? this.y,
  );
  PlacedIcon copyWithCompanion(PlacedIconsCompanion data) {
    return PlacedIcon(
      id: data.id.present ? data.id.value : this.id,
      imageId: data.imageId.present ? data.imageId.value : this.imageId,
      styleId: data.styleId.present ? data.styleId.value : this.styleId,
      x: data.x.present ? data.x.value : this.x,
      y: data.y.present ? data.y.value : this.y,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlacedIcon(')
          ..write('id: $id, ')
          ..write('imageId: $imageId, ')
          ..write('styleId: $styleId, ')
          ..write('x: $x, ')
          ..write('y: $y')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, imageId, styleId, x, y);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlacedIcon &&
          other.id == this.id &&
          other.imageId == this.imageId &&
          other.styleId == this.styleId &&
          other.x == this.x &&
          other.y == this.y);
}

class PlacedIconsCompanion extends UpdateCompanion<PlacedIcon> {
  final Value<int> id;
  final Value<int> imageId;
  final Value<int> styleId;
  final Value<double> x;
  final Value<double> y;
  const PlacedIconsCompanion({
    this.id = const Value.absent(),
    this.imageId = const Value.absent(),
    this.styleId = const Value.absent(),
    this.x = const Value.absent(),
    this.y = const Value.absent(),
  });
  PlacedIconsCompanion.insert({
    this.id = const Value.absent(),
    required int imageId,
    required int styleId,
    required double x,
    required double y,
  }) : imageId = Value(imageId),
       styleId = Value(styleId),
       x = Value(x),
       y = Value(y);
  static Insertable<PlacedIcon> custom({
    Expression<int>? id,
    Expression<int>? imageId,
    Expression<int>? styleId,
    Expression<double>? x,
    Expression<double>? y,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (imageId != null) 'image_id': imageId,
      if (styleId != null) 'style_id': styleId,
      if (x != null) 'x': x,
      if (y != null) 'y': y,
    });
  }

  PlacedIconsCompanion copyWith({
    Value<int>? id,
    Value<int>? imageId,
    Value<int>? styleId,
    Value<double>? x,
    Value<double>? y,
  }) {
    return PlacedIconsCompanion(
      id: id ?? this.id,
      imageId: imageId ?? this.imageId,
      styleId: styleId ?? this.styleId,
      x: x ?? this.x,
      y: y ?? this.y,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (imageId.present) {
      map['image_id'] = Variable<int>(imageId.value);
    }
    if (styleId.present) {
      map['style_id'] = Variable<int>(styleId.value);
    }
    if (x.present) {
      map['x'] = Variable<double>(x.value);
    }
    if (y.present) {
      map['y'] = Variable<double>(y.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlacedIconsCompanion(')
          ..write('id: $id, ')
          ..write('imageId: $imageId, ')
          ..write('styleId: $styleId, ')
          ..write('x: $x, ')
          ..write('y: $y')
          ..write(')'))
        .toString();
  }
}

class $RestaurantsTable extends Restaurants
    with TableInfo<$RestaurantsTable, Restaurant> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RestaurantsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'restaurants';
  @override
  VerificationContext validateIntegrity(
    Insertable<Restaurant> instance, {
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
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Restaurant map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Restaurant(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $RestaurantsTable createAlias(String alias) {
    return $RestaurantsTable(attachedDatabase, alias);
  }
}

class Restaurant extends DataClass implements Insertable<Restaurant> {
  final int id;
  final String name;
  final int sortOrder;
  const Restaurant({
    required this.id,
    required this.name,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  RestaurantsCompanion toCompanion(bool nullToAbsent) {
    return RestaurantsCompanion(
      id: Value(id),
      name: Value(name),
      sortOrder: Value(sortOrder),
    );
  }

  factory Restaurant.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Restaurant(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  Restaurant copyWith({int? id, String? name, int? sortOrder}) => Restaurant(
    id: id ?? this.id,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  Restaurant copyWithCompanion(RestaurantsCompanion data) {
    return Restaurant(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Restaurant(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Restaurant &&
          other.id == this.id &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder);
}

class RestaurantsCompanion extends UpdateCompanion<Restaurant> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> sortOrder;
  const RestaurantsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  RestaurantsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int sortOrder,
  }) : name = Value(name),
       sortOrder = Value(sortOrder);
  static Insertable<Restaurant> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  RestaurantsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? sortOrder,
  }) {
    return RestaurantsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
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
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RestaurantsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $RestaurantImagesTable extends RestaurantImages
    with TableInfo<$RestaurantImagesTable, RestaurantImage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RestaurantImagesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _restaurantIdMeta = const VerificationMeta(
    'restaurantId',
  );
  @override
  late final GeneratedColumn<int> restaurantId = GeneratedColumn<int>(
    'restaurant_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES restaurants (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    restaurantId,
    fileName,
    width,
    height,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'restaurant_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<RestaurantImage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('restaurant_id')) {
      context.handle(
        _restaurantIdMeta,
        restaurantId.isAcceptableOrUnknown(
          data['restaurant_id']!,
          _restaurantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_restaurantIdMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RestaurantImage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RestaurantImage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      restaurantId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}restaurant_id'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $RestaurantImagesTable createAlias(String alias) {
    return $RestaurantImagesTable(attachedDatabase, alias);
  }
}

class RestaurantImage extends DataClass implements Insertable<RestaurantImage> {
  final int id;
  final int restaurantId;
  final String fileName;
  final int width;
  final int height;
  final int sortOrder;
  const RestaurantImage({
    required this.id,
    required this.restaurantId,
    required this.fileName,
    required this.width,
    required this.height,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['restaurant_id'] = Variable<int>(restaurantId);
    map['file_name'] = Variable<String>(fileName);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  RestaurantImagesCompanion toCompanion(bool nullToAbsent) {
    return RestaurantImagesCompanion(
      id: Value(id),
      restaurantId: Value(restaurantId),
      fileName: Value(fileName),
      width: Value(width),
      height: Value(height),
      sortOrder: Value(sortOrder),
    );
  }

  factory RestaurantImage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RestaurantImage(
      id: serializer.fromJson<int>(json['id']),
      restaurantId: serializer.fromJson<int>(json['restaurantId']),
      fileName: serializer.fromJson<String>(json['fileName']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'restaurantId': serializer.toJson<int>(restaurantId),
      'fileName': serializer.toJson<String>(fileName),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  RestaurantImage copyWith({
    int? id,
    int? restaurantId,
    String? fileName,
    int? width,
    int? height,
    int? sortOrder,
  }) => RestaurantImage(
    id: id ?? this.id,
    restaurantId: restaurantId ?? this.restaurantId,
    fileName: fileName ?? this.fileName,
    width: width ?? this.width,
    height: height ?? this.height,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  RestaurantImage copyWithCompanion(RestaurantImagesCompanion data) {
    return RestaurantImage(
      id: data.id.present ? data.id.value : this.id,
      restaurantId: data.restaurantId.present
          ? data.restaurantId.value
          : this.restaurantId,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RestaurantImage(')
          ..write('id: $id, ')
          ..write('restaurantId: $restaurantId, ')
          ..write('fileName: $fileName, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, restaurantId, fileName, width, height, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RestaurantImage &&
          other.id == this.id &&
          other.restaurantId == this.restaurantId &&
          other.fileName == this.fileName &&
          other.width == this.width &&
          other.height == this.height &&
          other.sortOrder == this.sortOrder);
}

class RestaurantImagesCompanion extends UpdateCompanion<RestaurantImage> {
  final Value<int> id;
  final Value<int> restaurantId;
  final Value<String> fileName;
  final Value<int> width;
  final Value<int> height;
  final Value<int> sortOrder;
  const RestaurantImagesCompanion({
    this.id = const Value.absent(),
    this.restaurantId = const Value.absent(),
    this.fileName = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  RestaurantImagesCompanion.insert({
    this.id = const Value.absent(),
    required int restaurantId,
    required String fileName,
    required int width,
    required int height,
    required int sortOrder,
  }) : restaurantId = Value(restaurantId),
       fileName = Value(fileName),
       width = Value(width),
       height = Value(height),
       sortOrder = Value(sortOrder);
  static Insertable<RestaurantImage> custom({
    Expression<int>? id,
    Expression<int>? restaurantId,
    Expression<String>? fileName,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (restaurantId != null) 'restaurant_id': restaurantId,
      if (fileName != null) 'file_name': fileName,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  RestaurantImagesCompanion copyWith({
    Value<int>? id,
    Value<int>? restaurantId,
    Value<String>? fileName,
    Value<int>? width,
    Value<int>? height,
    Value<int>? sortOrder,
  }) {
    return RestaurantImagesCompanion(
      id: id ?? this.id,
      restaurantId: restaurantId ?? this.restaurantId,
      fileName: fileName ?? this.fileName,
      width: width ?? this.width,
      height: height ?? this.height,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (restaurantId.present) {
      map['restaurant_id'] = Variable<int>(restaurantId.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RestaurantImagesCompanion(')
          ..write('id: $id, ')
          ..write('restaurantId: $restaurantId, ')
          ..write('fileName: $fileName, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _globalScaleMeta = const VerificationMeta(
    'globalScale',
  );
  @override
  late final GeneratedColumn<double> globalScale = GeneratedColumn<double>(
    'global_scale',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _recentCountMeta = const VerificationMeta(
    'recentCount',
  );
  @override
  late final GeneratedColumn<int> recentCount = GeneratedColumn<int>(
    'recent_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  @override
  List<GeneratedColumn> get $columns => [id, globalScale, recentCount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('global_scale')) {
      context.handle(
        _globalScaleMeta,
        globalScale.isAcceptableOrUnknown(
          data['global_scale']!,
          _globalScaleMeta,
        ),
      );
    }
    if (data.containsKey('recent_count')) {
      context.handle(
        _recentCountMeta,
        recentCount.isAcceptableOrUnknown(
          data['recent_count']!,
          _recentCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      globalScale: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}global_scale'],
      )!,
      recentCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recent_count'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final int id;
  final double globalScale;
  final int recentCount;
  const AppSetting({
    required this.id,
    required this.globalScale,
    required this.recentCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['global_scale'] = Variable<double>(globalScale);
    map['recent_count'] = Variable<int>(recentCount);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      globalScale: Value(globalScale),
      recentCount: Value(recentCount),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<int>(json['id']),
      globalScale: serializer.fromJson<double>(json['globalScale']),
      recentCount: serializer.fromJson<int>(json['recentCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'globalScale': serializer.toJson<double>(globalScale),
      'recentCount': serializer.toJson<int>(recentCount),
    };
  }

  AppSetting copyWith({int? id, double? globalScale, int? recentCount}) =>
      AppSetting(
        id: id ?? this.id,
        globalScale: globalScale ?? this.globalScale,
        recentCount: recentCount ?? this.recentCount,
      );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      globalScale: data.globalScale.present
          ? data.globalScale.value
          : this.globalScale,
      recentCount: data.recentCount.present
          ? data.recentCount.value
          : this.recentCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('globalScale: $globalScale, ')
          ..write('recentCount: $recentCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, globalScale, recentCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.globalScale == this.globalScale &&
          other.recentCount == this.recentCount);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<int> id;
  final Value<double> globalScale;
  final Value<int> recentCount;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.globalScale = const Value.absent(),
    this.recentCount = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.globalScale = const Value.absent(),
    this.recentCount = const Value.absent(),
  });
  static Insertable<AppSetting> custom({
    Expression<int>? id,
    Expression<double>? globalScale,
    Expression<int>? recentCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (globalScale != null) 'global_scale': globalScale,
      if (recentCount != null) 'recent_count': recentCount,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<double>? globalScale,
    Value<int>? recentCount,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      globalScale: globalScale ?? this.globalScale,
      recentCount: recentCount ?? this.recentCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (globalScale.present) {
      map['global_scale'] = Variable<double>(globalScale.value);
    }
    if (recentCount.present) {
      map['recent_count'] = Variable<int>(recentCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('globalScale: $globalScale, ')
          ..write('recentCount: $recentCount')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $OrderRecordsTable orderRecords = $OrderRecordsTable(this);
  late final $RecordImagesTable recordImages = $RecordImagesTable(this);
  late final $IconStylesTable iconStyles = $IconStylesTable(this);
  late final $PlacedIconsTable placedIcons = $PlacedIconsTable(this);
  late final $RestaurantsTable restaurants = $RestaurantsTable(this);
  late final $RestaurantImagesTable restaurantImages = $RestaurantImagesTable(
    this,
  );
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    orderRecords,
    recordImages,
    iconStyles,
    placedIcons,
    restaurants,
    restaurantImages,
    appSettings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'order_records',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('record_images', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'record_images',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('placed_icons', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'icon_styles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('placed_icons', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'restaurants',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('restaurant_images', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$OrderRecordsTableCreateCompanionBuilder =
    OrderRecordsCompanion Function({
      Value<int> id,
      required String name,
      required DateTime createdAt,
      required DateTime lastOpenedAt,
    });
typedef $$OrderRecordsTableUpdateCompanionBuilder =
    OrderRecordsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<DateTime> createdAt,
      Value<DateTime> lastOpenedAt,
    });

final class $$OrderRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $OrderRecordsTable, OrderRecord> {
  $$OrderRecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RecordImagesTable, List<RecordImage>>
  _recordImagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recordImages,
    aliasName: 'order_records__id__record_images__record_id',
  );

  $$RecordImagesTableProcessedTableManager get recordImagesRefs {
    final manager = $$RecordImagesTableTableManager(
      $_db,
      $_db.recordImages,
    ).filter((f) => f.recordId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recordImagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OrderRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $OrderRecordsTable> {
  $$OrderRecordsTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> recordImagesRefs(
    Expression<bool> Function($$RecordImagesTableFilterComposer f) f,
  ) {
    final $$RecordImagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recordImages,
      getReferencedColumn: (t) => t.recordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordImagesTableFilterComposer(
            $db: $db,
            $table: $db.recordImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OrderRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderRecordsTable> {
  $$OrderRecordsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrderRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderRecordsTable> {
  $$OrderRecordsTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => column,
  );

  Expression<T> recordImagesRefs<T extends Object>(
    Expression<T> Function($$RecordImagesTableAnnotationComposer a) f,
  ) {
    final $$RecordImagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recordImages,
      getReferencedColumn: (t) => t.recordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordImagesTableAnnotationComposer(
            $db: $db,
            $table: $db.recordImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OrderRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrderRecordsTable,
          OrderRecord,
          $$OrderRecordsTableFilterComposer,
          $$OrderRecordsTableOrderingComposer,
          $$OrderRecordsTableAnnotationComposer,
          $$OrderRecordsTableCreateCompanionBuilder,
          $$OrderRecordsTableUpdateCompanionBuilder,
          (OrderRecord, $$OrderRecordsTableReferences),
          OrderRecord,
          PrefetchHooks Function({bool recordImagesRefs})
        > {
  $$OrderRecordsTableTableManager(_$AppDatabase db, $OrderRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> lastOpenedAt = const Value.absent(),
              }) => OrderRecordsCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
                lastOpenedAt: lastOpenedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required DateTime createdAt,
                required DateTime lastOpenedAt,
              }) => OrderRecordsCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
                lastOpenedAt: lastOpenedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$OrderRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recordImagesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (recordImagesRefs) db.recordImages],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (recordImagesRefs)
                    await $_getPrefetchedData<
                      OrderRecord,
                      $OrderRecordsTable,
                      RecordImage
                    >(
                      currentTable: table,
                      referencedTable: $$OrderRecordsTableReferences
                          ._recordImagesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$OrderRecordsTableReferences(
                            db,
                            table,
                            p0,
                          ).recordImagesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.recordId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$OrderRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrderRecordsTable,
      OrderRecord,
      $$OrderRecordsTableFilterComposer,
      $$OrderRecordsTableOrderingComposer,
      $$OrderRecordsTableAnnotationComposer,
      $$OrderRecordsTableCreateCompanionBuilder,
      $$OrderRecordsTableUpdateCompanionBuilder,
      (OrderRecord, $$OrderRecordsTableReferences),
      OrderRecord,
      PrefetchHooks Function({bool recordImagesRefs})
    >;
typedef $$RecordImagesTableCreateCompanionBuilder =
    RecordImagesCompanion Function({
      Value<int> id,
      required int recordId,
      required String fileName,
      required int width,
      required int height,
      required int sortOrder,
    });
typedef $$RecordImagesTableUpdateCompanionBuilder =
    RecordImagesCompanion Function({
      Value<int> id,
      Value<int> recordId,
      Value<String> fileName,
      Value<int> width,
      Value<int> height,
      Value<int> sortOrder,
    });

final class $$RecordImagesTableReferences
    extends BaseReferences<_$AppDatabase, $RecordImagesTable, RecordImage> {
  $$RecordImagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OrderRecordsTable _recordIdTable(_$AppDatabase db) => db.orderRecords
      .createAlias('record_images__record_id__order_records__id');

  $$OrderRecordsTableProcessedTableManager get recordId {
    final $_column = $_itemColumn<int>('record_id')!;

    final manager = $$OrderRecordsTableTableManager(
      $_db,
      $_db.orderRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PlacedIconsTable, List<PlacedIcon>>
  _placedIconsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.placedIcons,
    aliasName: 'record_images__id__placed_icons__image_id',
  );

  $$PlacedIconsTableProcessedTableManager get placedIconsRefs {
    final manager = $$PlacedIconsTableTableManager(
      $_db,
      $_db.placedIcons,
    ).filter((f) => f.imageId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_placedIconsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecordImagesTableFilterComposer
    extends Composer<_$AppDatabase, $RecordImagesTable> {
  $$RecordImagesTableFilterComposer({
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

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$OrderRecordsTableFilterComposer get recordId {
    final $$OrderRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordId,
      referencedTable: $db.orderRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrderRecordsTableFilterComposer(
            $db: $db,
            $table: $db.orderRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> placedIconsRefs(
    Expression<bool> Function($$PlacedIconsTableFilterComposer f) f,
  ) {
    final $$PlacedIconsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.placedIcons,
      getReferencedColumn: (t) => t.imageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacedIconsTableFilterComposer(
            $db: $db,
            $table: $db.placedIcons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecordImagesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecordImagesTable> {
  $$RecordImagesTableOrderingComposer({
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

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$OrderRecordsTableOrderingComposer get recordId {
    final $$OrderRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordId,
      referencedTable: $db.orderRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrderRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.orderRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordImagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecordImagesTable> {
  $$RecordImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$OrderRecordsTableAnnotationComposer get recordId {
    final $$OrderRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordId,
      referencedTable: $db.orderRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrderRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.orderRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> placedIconsRefs<T extends Object>(
    Expression<T> Function($$PlacedIconsTableAnnotationComposer a) f,
  ) {
    final $$PlacedIconsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.placedIcons,
      getReferencedColumn: (t) => t.imageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacedIconsTableAnnotationComposer(
            $db: $db,
            $table: $db.placedIcons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecordImagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecordImagesTable,
          RecordImage,
          $$RecordImagesTableFilterComposer,
          $$RecordImagesTableOrderingComposer,
          $$RecordImagesTableAnnotationComposer,
          $$RecordImagesTableCreateCompanionBuilder,
          $$RecordImagesTableUpdateCompanionBuilder,
          (RecordImage, $$RecordImagesTableReferences),
          RecordImage,
          PrefetchHooks Function({bool recordId, bool placedIconsRefs})
        > {
  $$RecordImagesTableTableManager(_$AppDatabase db, $RecordImagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordImagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> recordId = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => RecordImagesCompanion(
                id: id,
                recordId: recordId,
                fileName: fileName,
                width: width,
                height: height,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int recordId,
                required String fileName,
                required int width,
                required int height,
                required int sortOrder,
              }) => RecordImagesCompanion.insert(
                id: id,
                recordId: recordId,
                fileName: fileName,
                width: width,
                height: height,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RecordImagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recordId = false, placedIconsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (placedIconsRefs) db.placedIcons],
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
                    if (recordId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.recordId,
                                referencedTable: $$RecordImagesTableReferences
                                    ._recordIdTable(db),
                                referencedColumn: $$RecordImagesTableReferences
                                    ._recordIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (placedIconsRefs)
                    await $_getPrefetchedData<
                      RecordImage,
                      $RecordImagesTable,
                      PlacedIcon
                    >(
                      currentTable: table,
                      referencedTable: $$RecordImagesTableReferences
                          ._placedIconsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$RecordImagesTableReferences(
                            db,
                            table,
                            p0,
                          ).placedIconsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.imageId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RecordImagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecordImagesTable,
      RecordImage,
      $$RecordImagesTableFilterComposer,
      $$RecordImagesTableOrderingComposer,
      $$RecordImagesTableAnnotationComposer,
      $$RecordImagesTableCreateCompanionBuilder,
      $$RecordImagesTableUpdateCompanionBuilder,
      (RecordImage, $$RecordImagesTableReferences),
      RecordImage,
      PrefetchHooks Function({bool recordId, bool placedIconsRefs})
    >;
typedef $$IconStylesTableCreateCompanionBuilder =
    IconStylesCompanion Function({
      Value<int> id,
      required IconType type,
      required String content,
      Value<double?> sizeOverride,
      Value<bool> pinned,
      Value<int> pinOrder,
      Value<bool> hidden,
      Value<DateTime?> lastUsedAt,
    });
typedef $$IconStylesTableUpdateCompanionBuilder =
    IconStylesCompanion Function({
      Value<int> id,
      Value<IconType> type,
      Value<String> content,
      Value<double?> sizeOverride,
      Value<bool> pinned,
      Value<int> pinOrder,
      Value<bool> hidden,
      Value<DateTime?> lastUsedAt,
    });

final class $$IconStylesTableReferences
    extends BaseReferences<_$AppDatabase, $IconStylesTable, IconStyle> {
  $$IconStylesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlacedIconsTable, List<PlacedIcon>>
  _placedIconsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.placedIcons,
    aliasName: 'icon_styles__id__placed_icons__style_id',
  );

  $$PlacedIconsTableProcessedTableManager get placedIconsRefs {
    final manager = $$PlacedIconsTableTableManager(
      $_db,
      $_db.placedIcons,
    ).filter((f) => f.styleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_placedIconsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$IconStylesTableFilterComposer
    extends Composer<_$AppDatabase, $IconStylesTable> {
  $$IconStylesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<IconType, IconType, int> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sizeOverride => $composableBuilder(
    column: $table.sizeOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pinOrder => $composableBuilder(
    column: $table.pinOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> placedIconsRefs(
    Expression<bool> Function($$PlacedIconsTableFilterComposer f) f,
  ) {
    final $$PlacedIconsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.placedIcons,
      getReferencedColumn: (t) => t.styleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacedIconsTableFilterComposer(
            $db: $db,
            $table: $db.placedIcons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IconStylesTableOrderingComposer
    extends Composer<_$AppDatabase, $IconStylesTable> {
  $$IconStylesTableOrderingComposer({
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

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sizeOverride => $composableBuilder(
    column: $table.sizeOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pinOrder => $composableBuilder(
    column: $table.pinOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IconStylesTableAnnotationComposer
    extends Composer<_$AppDatabase, $IconStylesTable> {
  $$IconStylesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<IconType, int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<double> get sizeOverride => $composableBuilder(
    column: $table.sizeOverride,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<int> get pinOrder =>
      $composableBuilder(column: $table.pinOrder, builder: (column) => column);

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );

  Expression<T> placedIconsRefs<T extends Object>(
    Expression<T> Function($$PlacedIconsTableAnnotationComposer a) f,
  ) {
    final $$PlacedIconsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.placedIcons,
      getReferencedColumn: (t) => t.styleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacedIconsTableAnnotationComposer(
            $db: $db,
            $table: $db.placedIcons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IconStylesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IconStylesTable,
          IconStyle,
          $$IconStylesTableFilterComposer,
          $$IconStylesTableOrderingComposer,
          $$IconStylesTableAnnotationComposer,
          $$IconStylesTableCreateCompanionBuilder,
          $$IconStylesTableUpdateCompanionBuilder,
          (IconStyle, $$IconStylesTableReferences),
          IconStyle,
          PrefetchHooks Function({bool placedIconsRefs})
        > {
  $$IconStylesTableTableManager(_$AppDatabase db, $IconStylesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IconStylesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IconStylesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IconStylesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<IconType> type = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<double?> sizeOverride = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<int> pinOrder = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
              }) => IconStylesCompanion(
                id: id,
                type: type,
                content: content,
                sizeOverride: sizeOverride,
                pinned: pinned,
                pinOrder: pinOrder,
                hidden: hidden,
                lastUsedAt: lastUsedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required IconType type,
                required String content,
                Value<double?> sizeOverride = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<int> pinOrder = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
              }) => IconStylesCompanion.insert(
                id: id,
                type: type,
                content: content,
                sizeOverride: sizeOverride,
                pinned: pinned,
                pinOrder: pinOrder,
                hidden: hidden,
                lastUsedAt: lastUsedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$IconStylesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({placedIconsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (placedIconsRefs) db.placedIcons],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (placedIconsRefs)
                    await $_getPrefetchedData<
                      IconStyle,
                      $IconStylesTable,
                      PlacedIcon
                    >(
                      currentTable: table,
                      referencedTable: $$IconStylesTableReferences
                          ._placedIconsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$IconStylesTableReferences(
                            db,
                            table,
                            p0,
                          ).placedIconsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.styleId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$IconStylesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IconStylesTable,
      IconStyle,
      $$IconStylesTableFilterComposer,
      $$IconStylesTableOrderingComposer,
      $$IconStylesTableAnnotationComposer,
      $$IconStylesTableCreateCompanionBuilder,
      $$IconStylesTableUpdateCompanionBuilder,
      (IconStyle, $$IconStylesTableReferences),
      IconStyle,
      PrefetchHooks Function({bool placedIconsRefs})
    >;
typedef $$PlacedIconsTableCreateCompanionBuilder =
    PlacedIconsCompanion Function({
      Value<int> id,
      required int imageId,
      required int styleId,
      required double x,
      required double y,
    });
typedef $$PlacedIconsTableUpdateCompanionBuilder =
    PlacedIconsCompanion Function({
      Value<int> id,
      Value<int> imageId,
      Value<int> styleId,
      Value<double> x,
      Value<double> y,
    });

final class $$PlacedIconsTableReferences
    extends BaseReferences<_$AppDatabase, $PlacedIconsTable, PlacedIcon> {
  $$PlacedIconsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RecordImagesTable _imageIdTable(_$AppDatabase db) =>
      db.recordImages.createAlias('placed_icons__image_id__record_images__id');

  $$RecordImagesTableProcessedTableManager get imageId {
    final $_column = $_itemColumn<int>('image_id')!;

    final manager = $$RecordImagesTableTableManager(
      $_db,
      $_db.recordImages,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_imageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $IconStylesTable _styleIdTable(_$AppDatabase db) =>
      db.iconStyles.createAlias('placed_icons__style_id__icon_styles__id');

  $$IconStylesTableProcessedTableManager get styleId {
    final $_column = $_itemColumn<int>('style_id')!;

    final manager = $$IconStylesTableTableManager(
      $_db,
      $_db.iconStyles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_styleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlacedIconsTableFilterComposer
    extends Composer<_$AppDatabase, $PlacedIconsTable> {
  $$PlacedIconsTableFilterComposer({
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

  ColumnFilters<double> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnFilters(column),
  );

  $$RecordImagesTableFilterComposer get imageId {
    final $$RecordImagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.imageId,
      referencedTable: $db.recordImages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordImagesTableFilterComposer(
            $db: $db,
            $table: $db.recordImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IconStylesTableFilterComposer get styleId {
    final $$IconStylesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.styleId,
      referencedTable: $db.iconStyles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IconStylesTableFilterComposer(
            $db: $db,
            $table: $db.iconStyles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlacedIconsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlacedIconsTable> {
  $$PlacedIconsTableOrderingComposer({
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

  ColumnOrderings<double> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecordImagesTableOrderingComposer get imageId {
    final $$RecordImagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.imageId,
      referencedTable: $db.recordImages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordImagesTableOrderingComposer(
            $db: $db,
            $table: $db.recordImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IconStylesTableOrderingComposer get styleId {
    final $$IconStylesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.styleId,
      referencedTable: $db.iconStyles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IconStylesTableOrderingComposer(
            $db: $db,
            $table: $db.iconStyles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlacedIconsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlacedIconsTable> {
  $$PlacedIconsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get x =>
      $composableBuilder(column: $table.x, builder: (column) => column);

  GeneratedColumn<double> get y =>
      $composableBuilder(column: $table.y, builder: (column) => column);

  $$RecordImagesTableAnnotationComposer get imageId {
    final $$RecordImagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.imageId,
      referencedTable: $db.recordImages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordImagesTableAnnotationComposer(
            $db: $db,
            $table: $db.recordImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IconStylesTableAnnotationComposer get styleId {
    final $$IconStylesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.styleId,
      referencedTable: $db.iconStyles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IconStylesTableAnnotationComposer(
            $db: $db,
            $table: $db.iconStyles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlacedIconsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlacedIconsTable,
          PlacedIcon,
          $$PlacedIconsTableFilterComposer,
          $$PlacedIconsTableOrderingComposer,
          $$PlacedIconsTableAnnotationComposer,
          $$PlacedIconsTableCreateCompanionBuilder,
          $$PlacedIconsTableUpdateCompanionBuilder,
          (PlacedIcon, $$PlacedIconsTableReferences),
          PlacedIcon,
          PrefetchHooks Function({bool imageId, bool styleId})
        > {
  $$PlacedIconsTableTableManager(_$AppDatabase db, $PlacedIconsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlacedIconsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlacedIconsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlacedIconsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> imageId = const Value.absent(),
                Value<int> styleId = const Value.absent(),
                Value<double> x = const Value.absent(),
                Value<double> y = const Value.absent(),
              }) => PlacedIconsCompanion(
                id: id,
                imageId: imageId,
                styleId: styleId,
                x: x,
                y: y,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int imageId,
                required int styleId,
                required double x,
                required double y,
              }) => PlacedIconsCompanion.insert(
                id: id,
                imageId: imageId,
                styleId: styleId,
                x: x,
                y: y,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PlacedIconsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({imageId = false, styleId = false}) {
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
                    if (imageId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.imageId,
                                referencedTable: $$PlacedIconsTableReferences
                                    ._imageIdTable(db),
                                referencedColumn: $$PlacedIconsTableReferences
                                    ._imageIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (styleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.styleId,
                                referencedTable: $$PlacedIconsTableReferences
                                    ._styleIdTable(db),
                                referencedColumn: $$PlacedIconsTableReferences
                                    ._styleIdTable(db)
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

typedef $$PlacedIconsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlacedIconsTable,
      PlacedIcon,
      $$PlacedIconsTableFilterComposer,
      $$PlacedIconsTableOrderingComposer,
      $$PlacedIconsTableAnnotationComposer,
      $$PlacedIconsTableCreateCompanionBuilder,
      $$PlacedIconsTableUpdateCompanionBuilder,
      (PlacedIcon, $$PlacedIconsTableReferences),
      PlacedIcon,
      PrefetchHooks Function({bool imageId, bool styleId})
    >;
typedef $$RestaurantsTableCreateCompanionBuilder =
    RestaurantsCompanion Function({
      Value<int> id,
      required String name,
      required int sortOrder,
    });
typedef $$RestaurantsTableUpdateCompanionBuilder =
    RestaurantsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> sortOrder,
    });

final class $$RestaurantsTableReferences
    extends BaseReferences<_$AppDatabase, $RestaurantsTable, Restaurant> {
  $$RestaurantsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RestaurantImagesTable, List<RestaurantImage>>
  _restaurantImagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.restaurantImages,
    aliasName: 'restaurants__id__restaurant_images__restaurant_id',
  );

  $$RestaurantImagesTableProcessedTableManager get restaurantImagesRefs {
    final manager = $$RestaurantImagesTableTableManager(
      $_db,
      $_db.restaurantImages,
    ).filter((f) => f.restaurantId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _restaurantImagesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RestaurantsTableFilterComposer
    extends Composer<_$AppDatabase, $RestaurantsTable> {
  $$RestaurantsTableFilterComposer({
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

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> restaurantImagesRefs(
    Expression<bool> Function($$RestaurantImagesTableFilterComposer f) f,
  ) {
    final $$RestaurantImagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.restaurantImages,
      getReferencedColumn: (t) => t.restaurantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RestaurantImagesTableFilterComposer(
            $db: $db,
            $table: $db.restaurantImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RestaurantsTableOrderingComposer
    extends Composer<_$AppDatabase, $RestaurantsTable> {
  $$RestaurantsTableOrderingComposer({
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

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RestaurantsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RestaurantsTable> {
  $$RestaurantsTableAnnotationComposer({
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

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> restaurantImagesRefs<T extends Object>(
    Expression<T> Function($$RestaurantImagesTableAnnotationComposer a) f,
  ) {
    final $$RestaurantImagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.restaurantImages,
      getReferencedColumn: (t) => t.restaurantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RestaurantImagesTableAnnotationComposer(
            $db: $db,
            $table: $db.restaurantImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RestaurantsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RestaurantsTable,
          Restaurant,
          $$RestaurantsTableFilterComposer,
          $$RestaurantsTableOrderingComposer,
          $$RestaurantsTableAnnotationComposer,
          $$RestaurantsTableCreateCompanionBuilder,
          $$RestaurantsTableUpdateCompanionBuilder,
          (Restaurant, $$RestaurantsTableReferences),
          Restaurant,
          PrefetchHooks Function({bool restaurantImagesRefs})
        > {
  $$RestaurantsTableTableManager(_$AppDatabase db, $RestaurantsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RestaurantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RestaurantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RestaurantsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => RestaurantsCompanion(
                id: id,
                name: name,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int sortOrder,
              }) => RestaurantsCompanion.insert(
                id: id,
                name: name,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RestaurantsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({restaurantImagesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (restaurantImagesRefs) db.restaurantImages,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (restaurantImagesRefs)
                    await $_getPrefetchedData<
                      Restaurant,
                      $RestaurantsTable,
                      RestaurantImage
                    >(
                      currentTable: table,
                      referencedTable: $$RestaurantsTableReferences
                          ._restaurantImagesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$RestaurantsTableReferences(
                            db,
                            table,
                            p0,
                          ).restaurantImagesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.restaurantId == item.id,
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

typedef $$RestaurantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RestaurantsTable,
      Restaurant,
      $$RestaurantsTableFilterComposer,
      $$RestaurantsTableOrderingComposer,
      $$RestaurantsTableAnnotationComposer,
      $$RestaurantsTableCreateCompanionBuilder,
      $$RestaurantsTableUpdateCompanionBuilder,
      (Restaurant, $$RestaurantsTableReferences),
      Restaurant,
      PrefetchHooks Function({bool restaurantImagesRefs})
    >;
typedef $$RestaurantImagesTableCreateCompanionBuilder =
    RestaurantImagesCompanion Function({
      Value<int> id,
      required int restaurantId,
      required String fileName,
      required int width,
      required int height,
      required int sortOrder,
    });
typedef $$RestaurantImagesTableUpdateCompanionBuilder =
    RestaurantImagesCompanion Function({
      Value<int> id,
      Value<int> restaurantId,
      Value<String> fileName,
      Value<int> width,
      Value<int> height,
      Value<int> sortOrder,
    });

final class $$RestaurantImagesTableReferences
    extends
        BaseReferences<_$AppDatabase, $RestaurantImagesTable, RestaurantImage> {
  $$RestaurantImagesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RestaurantsTable _restaurantIdTable(_$AppDatabase db) => db
      .restaurants
      .createAlias('restaurant_images__restaurant_id__restaurants__id');

  $$RestaurantsTableProcessedTableManager get restaurantId {
    final $_column = $_itemColumn<int>('restaurant_id')!;

    final manager = $$RestaurantsTableTableManager(
      $_db,
      $_db.restaurants,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_restaurantIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RestaurantImagesTableFilterComposer
    extends Composer<_$AppDatabase, $RestaurantImagesTable> {
  $$RestaurantImagesTableFilterComposer({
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

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$RestaurantsTableFilterComposer get restaurantId {
    final $$RestaurantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.restaurantId,
      referencedTable: $db.restaurants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RestaurantsTableFilterComposer(
            $db: $db,
            $table: $db.restaurants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RestaurantImagesTableOrderingComposer
    extends Composer<_$AppDatabase, $RestaurantImagesTable> {
  $$RestaurantImagesTableOrderingComposer({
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

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$RestaurantsTableOrderingComposer get restaurantId {
    final $$RestaurantsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.restaurantId,
      referencedTable: $db.restaurants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RestaurantsTableOrderingComposer(
            $db: $db,
            $table: $db.restaurants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RestaurantImagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RestaurantImagesTable> {
  $$RestaurantImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$RestaurantsTableAnnotationComposer get restaurantId {
    final $$RestaurantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.restaurantId,
      referencedTable: $db.restaurants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RestaurantsTableAnnotationComposer(
            $db: $db,
            $table: $db.restaurants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RestaurantImagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RestaurantImagesTable,
          RestaurantImage,
          $$RestaurantImagesTableFilterComposer,
          $$RestaurantImagesTableOrderingComposer,
          $$RestaurantImagesTableAnnotationComposer,
          $$RestaurantImagesTableCreateCompanionBuilder,
          $$RestaurantImagesTableUpdateCompanionBuilder,
          (RestaurantImage, $$RestaurantImagesTableReferences),
          RestaurantImage,
          PrefetchHooks Function({bool restaurantId})
        > {
  $$RestaurantImagesTableTableManager(
    _$AppDatabase db,
    $RestaurantImagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RestaurantImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RestaurantImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RestaurantImagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> restaurantId = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => RestaurantImagesCompanion(
                id: id,
                restaurantId: restaurantId,
                fileName: fileName,
                width: width,
                height: height,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int restaurantId,
                required String fileName,
                required int width,
                required int height,
                required int sortOrder,
              }) => RestaurantImagesCompanion.insert(
                id: id,
                restaurantId: restaurantId,
                fileName: fileName,
                width: width,
                height: height,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RestaurantImagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({restaurantId = false}) {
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
                    if (restaurantId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.restaurantId,
                                referencedTable:
                                    $$RestaurantImagesTableReferences
                                        ._restaurantIdTable(db),
                                referencedColumn:
                                    $$RestaurantImagesTableReferences
                                        ._restaurantIdTable(db)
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

typedef $$RestaurantImagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RestaurantImagesTable,
      RestaurantImage,
      $$RestaurantImagesTableFilterComposer,
      $$RestaurantImagesTableOrderingComposer,
      $$RestaurantImagesTableAnnotationComposer,
      $$RestaurantImagesTableCreateCompanionBuilder,
      $$RestaurantImagesTableUpdateCompanionBuilder,
      (RestaurantImage, $$RestaurantImagesTableReferences),
      RestaurantImage,
      PrefetchHooks Function({bool restaurantId})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<double> globalScale,
      Value<int> recentCount,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<double> globalScale,
      Value<int> recentCount,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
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

  ColumnFilters<double> get globalScale => $composableBuilder(
    column: $table.globalScale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recentCount => $composableBuilder(
    column: $table.recentCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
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

  ColumnOrderings<double> get globalScale => $composableBuilder(
    column: $table.globalScale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recentCount => $composableBuilder(
    column: $table.recentCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get globalScale => $composableBuilder(
    column: $table.globalScale,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recentCount => $composableBuilder(
    column: $table.recentCount,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> globalScale = const Value.absent(),
                Value<int> recentCount = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                globalScale: globalScale,
                recentCount: recentCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> globalScale = const Value.absent(),
                Value<int> recentCount = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                globalScale: globalScale,
                recentCount: recentCount,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$OrderRecordsTableTableManager get orderRecords =>
      $$OrderRecordsTableTableManager(_db, _db.orderRecords);
  $$RecordImagesTableTableManager get recordImages =>
      $$RecordImagesTableTableManager(_db, _db.recordImages);
  $$IconStylesTableTableManager get iconStyles =>
      $$IconStylesTableTableManager(_db, _db.iconStyles);
  $$PlacedIconsTableTableManager get placedIcons =>
      $$PlacedIconsTableTableManager(_db, _db.placedIcons);
  $$RestaurantsTableTableManager get restaurants =>
      $$RestaurantsTableTableManager(_db, _db.restaurants);
  $$RestaurantImagesTableTableManager get restaurantImages =>
      $$RestaurantImagesTableTableManager(_db, _db.restaurantImages);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
