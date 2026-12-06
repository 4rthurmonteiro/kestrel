// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AppsTable extends Apps with TableInfo<$AppsTable, AppRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appStoreIdMeta = const VerificationMeta('appStoreId');
  @override
  late final GeneratedColumn<String> appStoreId = GeneratedColumn<String>(
    'app_store_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _playPackageMeta = const VerificationMeta('playPackage');
  @override
  late final GeneratedColumn<String> playPackage = GeneratedColumn<String>(
    'play_package',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, model, appStoreId, playPackage, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'apps';
  @override
  VerificationContext validateIntegrity(Insertable<AppRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('model')) {
      context.handle(_modelMeta, model.isAcceptableOrUnknown(data['model']!, _modelMeta));
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('app_store_id')) {
      context.handle(_appStoreIdMeta, appStoreId.isAcceptableOrUnknown(data['app_store_id']!, _appStoreIdMeta));
    }
    if (data.containsKey('play_package')) {
      context.handle(_playPackageMeta, playPackage.isAcceptableOrUnknown(data['play_package']!, _playPackageMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      model: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}model'])!,
      appStoreId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_store_id']),
      playPackage: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}play_package']),
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $AppsTable createAlias(String alias) {
    return $AppsTable(attachedDatabase, alias);
  }
}

class AppRow extends DataClass implements Insertable<AppRow> {
  final String id;
  final String name;
  final String model;
  final String? appStoreId;
  final String? playPackage;
  final DateTime updatedAt;
  const AppRow({
    required this.id,
    required this.name,
    required this.model,
    this.appStoreId,
    this.playPackage,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['model'] = Variable<String>(model);
    if (!nullToAbsent || appStoreId != null) {
      map['app_store_id'] = Variable<String>(appStoreId);
    }
    if (!nullToAbsent || playPackage != null) {
      map['play_package'] = Variable<String>(playPackage);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AppsCompanion toCompanion(bool nullToAbsent) {
    return AppsCompanion(
      id: Value(id),
      name: Value(name),
      model: Value(model),
      appStoreId: appStoreId == null && nullToAbsent ? const Value.absent() : Value(appStoreId),
      playPackage: playPackage == null && nullToAbsent ? const Value.absent() : Value(playPackage),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      model: serializer.fromJson<String>(json['model']),
      appStoreId: serializer.fromJson<String?>(json['appStoreId']),
      playPackage: serializer.fromJson<String?>(json['playPackage']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'model': serializer.toJson<String>(model),
      'appStoreId': serializer.toJson<String?>(appStoreId),
      'playPackage': serializer.toJson<String?>(playPackage),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppRow copyWith({
    String? id,
    String? name,
    String? model,
    Value<String?> appStoreId = const Value.absent(),
    Value<String?> playPackage = const Value.absent(),
    DateTime? updatedAt,
  }) => AppRow(
    id: id ?? this.id,
    name: name ?? this.name,
    model: model ?? this.model,
    appStoreId: appStoreId.present ? appStoreId.value : this.appStoreId,
    playPackage: playPackage.present ? playPackage.value : this.playPackage,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AppRow copyWithCompanion(AppsCompanion data) {
    return AppRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      model: data.model.present ? data.model.value : this.model,
      appStoreId: data.appStoreId.present ? data.appStoreId.value : this.appStoreId,
      playPackage: data.playPackage.present ? data.playPackage.value : this.playPackage,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('model: $model, ')
          ..write('appStoreId: $appStoreId, ')
          ..write('playPackage: $playPackage, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, model, appStoreId, playPackage, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.model == this.model &&
          other.appStoreId == this.appStoreId &&
          other.playPackage == this.playPackage &&
          other.updatedAt == this.updatedAt);
}

class AppsCompanion extends UpdateCompanion<AppRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> model;
  final Value<String?> appStoreId;
  final Value<String?> playPackage;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AppsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.model = const Value.absent(),
    this.appStoreId = const Value.absent(),
    this.playPackage = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppsCompanion.insert({
    required String id,
    required String name,
    required String model,
    this.appStoreId = const Value.absent(),
    this.playPackage = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       model = Value(model),
       updatedAt = Value(updatedAt);
  static Insertable<AppRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? model,
    Expression<String>? appStoreId,
    Expression<String>? playPackage,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (model != null) 'model': model,
      if (appStoreId != null) 'app_store_id': appStoreId,
      if (playPackage != null) 'play_package': playPackage,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? model,
    Value<String?>? appStoreId,
    Value<String?>? playPackage,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      model: model ?? this.model,
      appStoreId: appStoreId ?? this.appStoreId,
      playPackage: playPackage ?? this.playPackage,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (appStoreId.present) {
      map['app_store_id'] = Variable<String>(appStoreId.value);
    }
    if (playPackage.present) {
      map['play_package'] = Variable<String>(playPackage.value);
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
    return (StringBuffer('AppsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('model: $model, ')
          ..write('appStoreId: $appStoreId, ')
          ..write('playPackage: $playPackage, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KeywordsTable extends Keywords with TableInfo<$KeywordsTable, KeywordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KeywordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _keywordMeta = const VerificationMeta('keyword');
  @override
  late final GeneratedColumn<String> keyword = GeneratedColumn<String>(
    'keyword',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countryMeta = const VerificationMeta('country');
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 2, maxTextLength: 2),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Channel, String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Channel>($KeywordsTable.$converterchannel);
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, keyword, country, channel, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'keywords';
  @override
  VerificationContext validateIntegrity(Insertable<KeywordRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('keyword')) {
      context.handle(_keywordMeta, keyword.isAcceptableOrUnknown(data['keyword']!, _keywordMeta));
    } else if (isInserting) {
      context.missing(_keywordMeta);
    }
    if (data.containsKey('country')) {
      context.handle(_countryMeta, country.isAcceptableOrUnknown(data['country']!, _countryMeta));
    } else if (isInserting) {
      context.missing(_countryMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {keyword, country, channel},
  ];
  @override
  KeywordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeywordRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      keyword: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}keyword'])!,
      country: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}country'])!,
      channel: $KeywordsTable.$converterchannel.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}channel'])!,
      ),
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $KeywordsTable createAlias(String alias) {
    return $KeywordsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Channel, String, String> $converterchannel = const EnumNameConverter<Channel>(
    Channel.values,
  );
}

class KeywordRow extends DataClass implements Insertable<KeywordRow> {
  final int id;
  final String keyword;
  final String country;
  final Channel channel;
  final DateTime createdAt;
  const KeywordRow({
    required this.id,
    required this.keyword,
    required this.country,
    required this.channel,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['keyword'] = Variable<String>(keyword);
    map['country'] = Variable<String>(country);
    {
      map['channel'] = Variable<String>($KeywordsTable.$converterchannel.toSql(channel));
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  KeywordsCompanion toCompanion(bool nullToAbsent) {
    return KeywordsCompanion(
      id: Value(id),
      keyword: Value(keyword),
      country: Value(country),
      channel: Value(channel),
      createdAt: Value(createdAt),
    );
  }

  factory KeywordRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeywordRow(
      id: serializer.fromJson<int>(json['id']),
      keyword: serializer.fromJson<String>(json['keyword']),
      country: serializer.fromJson<String>(json['country']),
      channel: $KeywordsTable.$converterchannel.fromJson(serializer.fromJson<String>(json['channel'])),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'keyword': serializer.toJson<String>(keyword),
      'country': serializer.toJson<String>(country),
      'channel': serializer.toJson<String>($KeywordsTable.$converterchannel.toJson(channel)),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  KeywordRow copyWith({int? id, String? keyword, String? country, Channel? channel, DateTime? createdAt}) => KeywordRow(
    id: id ?? this.id,
    keyword: keyword ?? this.keyword,
    country: country ?? this.country,
    channel: channel ?? this.channel,
    createdAt: createdAt ?? this.createdAt,
  );
  KeywordRow copyWithCompanion(KeywordsCompanion data) {
    return KeywordRow(
      id: data.id.present ? data.id.value : this.id,
      keyword: data.keyword.present ? data.keyword.value : this.keyword,
      country: data.country.present ? data.country.value : this.country,
      channel: data.channel.present ? data.channel.value : this.channel,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeywordRow(')
          ..write('id: $id, ')
          ..write('keyword: $keyword, ')
          ..write('country: $country, ')
          ..write('channel: $channel, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, keyword, country, channel, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeywordRow &&
          other.id == this.id &&
          other.keyword == this.keyword &&
          other.country == this.country &&
          other.channel == this.channel &&
          other.createdAt == this.createdAt);
}

class KeywordsCompanion extends UpdateCompanion<KeywordRow> {
  final Value<int> id;
  final Value<String> keyword;
  final Value<String> country;
  final Value<Channel> channel;
  final Value<DateTime> createdAt;
  const KeywordsCompanion({
    this.id = const Value.absent(),
    this.keyword = const Value.absent(),
    this.country = const Value.absent(),
    this.channel = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  KeywordsCompanion.insert({
    this.id = const Value.absent(),
    required String keyword,
    required String country,
    required Channel channel,
    required DateTime createdAt,
  }) : keyword = Value(keyword),
       country = Value(country),
       channel = Value(channel),
       createdAt = Value(createdAt);
  static Insertable<KeywordRow> custom({
    Expression<int>? id,
    Expression<String>? keyword,
    Expression<String>? country,
    Expression<String>? channel,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (keyword != null) 'keyword': keyword,
      if (country != null) 'country': country,
      if (channel != null) 'channel': channel,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  KeywordsCompanion copyWith({
    Value<int>? id,
    Value<String>? keyword,
    Value<String>? country,
    Value<Channel>? channel,
    Value<DateTime>? createdAt,
  }) {
    return KeywordsCompanion(
      id: id ?? this.id,
      keyword: keyword ?? this.keyword,
      country: country ?? this.country,
      channel: channel ?? this.channel,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (keyword.present) {
      map['keyword'] = Variable<String>(keyword.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (channel.present) {
      map['channel'] = Variable<String>($KeywordsTable.$converterchannel.toSql(channel.value));
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KeywordsCompanion(')
          ..write('id: $id, ')
          ..write('keyword: $keyword, ')
          ..write('country: $country, ')
          ..write('channel: $channel, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $KeywordSnapshotsTable extends KeywordSnapshots with TableInfo<$KeywordSnapshotsTable, KeywordSnapshotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KeywordSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 10, maxTextLength: 10),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keywordIdMeta = const VerificationMeta('keywordId');
  @override
  late final GeneratedColumn<int> keywordId = GeneratedColumn<int>(
    'keyword_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES keywords (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _popularityMeta = const VerificationMeta('popularity');
  @override
  late final GeneratedColumn<int> popularity = GeneratedColumn<int>(
    'popularity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MetricType?, String> popularityType = GeneratedColumn<String>(
    'popularity_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<MetricType?>($KeywordSnapshotsTable.$converterpopularityTypen);
  static const VerificationMeta _difficultyMeta = const VerificationMeta('difficulty');
  @override
  late final GeneratedColumn<int> difficulty = GeneratedColumn<int>(
    'difficulty',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _opportunityMeta = const VerificationMeta('opportunity');
  @override
  late final GeneratedColumn<int> opportunity = GeneratedColumn<int>(
    'opportunity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [day, keywordId, popularity, popularityType, difficulty, opportunity];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'keyword_snapshots';
  @override
  VerificationContext validateIntegrity(Insertable<KeywordSnapshotRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(_dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('keyword_id')) {
      context.handle(_keywordIdMeta, keywordId.isAcceptableOrUnknown(data['keyword_id']!, _keywordIdMeta));
    } else if (isInserting) {
      context.missing(_keywordIdMeta);
    }
    if (data.containsKey('popularity')) {
      context.handle(_popularityMeta, popularity.isAcceptableOrUnknown(data['popularity']!, _popularityMeta));
    }
    if (data.containsKey('difficulty')) {
      context.handle(_difficultyMeta, difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta));
    }
    if (data.containsKey('opportunity')) {
      context.handle(_opportunityMeta, opportunity.isAcceptableOrUnknown(data['opportunity']!, _opportunityMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {keywordId, day};
  @override
  KeywordSnapshotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeywordSnapshotRow(
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      keywordId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}keyword_id'])!,
      popularity: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}popularity']),
      popularityType: $KeywordSnapshotsTable.$converterpopularityTypen.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}popularity_type']),
      ),
      difficulty: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}difficulty']),
      opportunity: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}opportunity']),
    );
  }

  @override
  $KeywordSnapshotsTable createAlias(String alias) {
    return $KeywordSnapshotsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MetricType, String, String> $converterpopularityType = const EnumNameConverter<MetricType>(
    MetricType.values,
  );
  static JsonTypeConverter2<MetricType?, String?, String?> $converterpopularityTypen = JsonTypeConverter2.asNullable(
    $converterpopularityType,
  );
}

class KeywordSnapshotRow extends DataClass implements Insertable<KeywordSnapshotRow> {
  final String day;
  final int keywordId;
  final int? popularity;
  final MetricType? popularityType;
  final int? difficulty;
  final int? opportunity;
  const KeywordSnapshotRow({
    required this.day,
    required this.keywordId,
    this.popularity,
    this.popularityType,
    this.difficulty,
    this.opportunity,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['keyword_id'] = Variable<int>(keywordId);
    if (!nullToAbsent || popularity != null) {
      map['popularity'] = Variable<int>(popularity);
    }
    if (!nullToAbsent || popularityType != null) {
      map['popularity_type'] = Variable<String>($KeywordSnapshotsTable.$converterpopularityTypen.toSql(popularityType));
    }
    if (!nullToAbsent || difficulty != null) {
      map['difficulty'] = Variable<int>(difficulty);
    }
    if (!nullToAbsent || opportunity != null) {
      map['opportunity'] = Variable<int>(opportunity);
    }
    return map;
  }

  KeywordSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return KeywordSnapshotsCompanion(
      day: Value(day),
      keywordId: Value(keywordId),
      popularity: popularity == null && nullToAbsent ? const Value.absent() : Value(popularity),
      popularityType: popularityType == null && nullToAbsent ? const Value.absent() : Value(popularityType),
      difficulty: difficulty == null && nullToAbsent ? const Value.absent() : Value(difficulty),
      opportunity: opportunity == null && nullToAbsent ? const Value.absent() : Value(opportunity),
    );
  }

  factory KeywordSnapshotRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeywordSnapshotRow(
      day: serializer.fromJson<String>(json['day']),
      keywordId: serializer.fromJson<int>(json['keywordId']),
      popularity: serializer.fromJson<int?>(json['popularity']),
      popularityType: $KeywordSnapshotsTable.$converterpopularityTypen.fromJson(
        serializer.fromJson<String?>(json['popularityType']),
      ),
      difficulty: serializer.fromJson<int?>(json['difficulty']),
      opportunity: serializer.fromJson<int?>(json['opportunity']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'keywordId': serializer.toJson<int>(keywordId),
      'popularity': serializer.toJson<int?>(popularity),
      'popularityType': serializer.toJson<String?>(
        $KeywordSnapshotsTable.$converterpopularityTypen.toJson(popularityType),
      ),
      'difficulty': serializer.toJson<int?>(difficulty),
      'opportunity': serializer.toJson<int?>(opportunity),
    };
  }

  KeywordSnapshotRow copyWith({
    String? day,
    int? keywordId,
    Value<int?> popularity = const Value.absent(),
    Value<MetricType?> popularityType = const Value.absent(),
    Value<int?> difficulty = const Value.absent(),
    Value<int?> opportunity = const Value.absent(),
  }) => KeywordSnapshotRow(
    day: day ?? this.day,
    keywordId: keywordId ?? this.keywordId,
    popularity: popularity.present ? popularity.value : this.popularity,
    popularityType: popularityType.present ? popularityType.value : this.popularityType,
    difficulty: difficulty.present ? difficulty.value : this.difficulty,
    opportunity: opportunity.present ? opportunity.value : this.opportunity,
  );
  KeywordSnapshotRow copyWithCompanion(KeywordSnapshotsCompanion data) {
    return KeywordSnapshotRow(
      day: data.day.present ? data.day.value : this.day,
      keywordId: data.keywordId.present ? data.keywordId.value : this.keywordId,
      popularity: data.popularity.present ? data.popularity.value : this.popularity,
      popularityType: data.popularityType.present ? data.popularityType.value : this.popularityType,
      difficulty: data.difficulty.present ? data.difficulty.value : this.difficulty,
      opportunity: data.opportunity.present ? data.opportunity.value : this.opportunity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeywordSnapshotRow(')
          ..write('day: $day, ')
          ..write('keywordId: $keywordId, ')
          ..write('popularity: $popularity, ')
          ..write('popularityType: $popularityType, ')
          ..write('difficulty: $difficulty, ')
          ..write('opportunity: $opportunity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, keywordId, popularity, popularityType, difficulty, opportunity);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeywordSnapshotRow &&
          other.day == this.day &&
          other.keywordId == this.keywordId &&
          other.popularity == this.popularity &&
          other.popularityType == this.popularityType &&
          other.difficulty == this.difficulty &&
          other.opportunity == this.opportunity);
}

class KeywordSnapshotsCompanion extends UpdateCompanion<KeywordSnapshotRow> {
  final Value<String> day;
  final Value<int> keywordId;
  final Value<int?> popularity;
  final Value<MetricType?> popularityType;
  final Value<int?> difficulty;
  final Value<int?> opportunity;
  final Value<int> rowid;
  const KeywordSnapshotsCompanion({
    this.day = const Value.absent(),
    this.keywordId = const Value.absent(),
    this.popularity = const Value.absent(),
    this.popularityType = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.opportunity = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KeywordSnapshotsCompanion.insert({
    required String day,
    required int keywordId,
    this.popularity = const Value.absent(),
    this.popularityType = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.opportunity = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       keywordId = Value(keywordId);
  static Insertable<KeywordSnapshotRow> custom({
    Expression<String>? day,
    Expression<int>? keywordId,
    Expression<int>? popularity,
    Expression<String>? popularityType,
    Expression<int>? difficulty,
    Expression<int>? opportunity,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (keywordId != null) 'keyword_id': keywordId,
      if (popularity != null) 'popularity': popularity,
      if (popularityType != null) 'popularity_type': popularityType,
      if (difficulty != null) 'difficulty': difficulty,
      if (opportunity != null) 'opportunity': opportunity,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KeywordSnapshotsCompanion copyWith({
    Value<String>? day,
    Value<int>? keywordId,
    Value<int?>? popularity,
    Value<MetricType?>? popularityType,
    Value<int?>? difficulty,
    Value<int?>? opportunity,
    Value<int>? rowid,
  }) {
    return KeywordSnapshotsCompanion(
      day: day ?? this.day,
      keywordId: keywordId ?? this.keywordId,
      popularity: popularity ?? this.popularity,
      popularityType: popularityType ?? this.popularityType,
      difficulty: difficulty ?? this.difficulty,
      opportunity: opportunity ?? this.opportunity,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (keywordId.present) {
      map['keyword_id'] = Variable<int>(keywordId.value);
    }
    if (popularity.present) {
      map['popularity'] = Variable<int>(popularity.value);
    }
    if (popularityType.present) {
      map['popularity_type'] = Variable<String>(
        $KeywordSnapshotsTable.$converterpopularityTypen.toSql(popularityType.value),
      );
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<int>(difficulty.value);
    }
    if (opportunity.present) {
      map['opportunity'] = Variable<int>(opportunity.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KeywordSnapshotsCompanion(')
          ..write('day: $day, ')
          ..write('keywordId: $keywordId, ')
          ..write('popularity: $popularity, ')
          ..write('popularityType: $popularityType, ')
          ..write('difficulty: $difficulty, ')
          ..write('opportunity: $opportunity, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RankingsTable extends Rankings with TableInfo<$RankingsTable, RankingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RankingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 10, maxTextLength: 10),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appIdMeta = const VerificationMeta('appId');
  @override
  late final GeneratedColumn<String> appId = GeneratedColumn<String>(
    'app_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES apps (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _keywordIdMeta = const VerificationMeta('keywordId');
  @override
  late final GeneratedColumn<int> keywordId = GeneratedColumn<int>(
    'keyword_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES keywords (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _searchedDepthMeta = const VerificationMeta('searchedDepth');
  @override
  late final GeneratedColumn<int> searchedDepth = GeneratedColumn<int>(
    'searched_depth',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [day, appId, keywordId, position, searchedDepth];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rankings';
  @override
  VerificationContext validateIntegrity(Insertable<RankingRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(_dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('app_id')) {
      context.handle(_appIdMeta, appId.isAcceptableOrUnknown(data['app_id']!, _appIdMeta));
    } else if (isInserting) {
      context.missing(_appIdMeta);
    }
    if (data.containsKey('keyword_id')) {
      context.handle(_keywordIdMeta, keywordId.isAcceptableOrUnknown(data['keyword_id']!, _keywordIdMeta));
    } else if (isInserting) {
      context.missing(_keywordIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta, position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    }
    if (data.containsKey('searched_depth')) {
      context.handle(
        _searchedDepthMeta,
        searchedDepth.isAcceptableOrUnknown(data['searched_depth']!, _searchedDepthMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {appId, keywordId, day};
  @override
  RankingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RankingRow(
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      appId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_id'])!,
      keywordId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}keyword_id'])!,
      position: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}position']),
      searchedDepth: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}searched_depth']),
    );
  }

  @override
  $RankingsTable createAlias(String alias) {
    return $RankingsTable(attachedDatabase, alias);
  }
}

class RankingRow extends DataClass implements Insertable<RankingRow> {
  final String day;
  final String appId;
  final int keywordId;
  final int? position;

  /// How many results were checked. Google Play search shows fewer than the
  /// App Store, so "not ranked" means "not in the first N". Added in v3.
  final int? searchedDepth;
  const RankingRow({
    required this.day,
    required this.appId,
    required this.keywordId,
    this.position,
    this.searchedDepth,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['app_id'] = Variable<String>(appId);
    map['keyword_id'] = Variable<int>(keywordId);
    if (!nullToAbsent || position != null) {
      map['position'] = Variable<int>(position);
    }
    if (!nullToAbsent || searchedDepth != null) {
      map['searched_depth'] = Variable<int>(searchedDepth);
    }
    return map;
  }

  RankingsCompanion toCompanion(bool nullToAbsent) {
    return RankingsCompanion(
      day: Value(day),
      appId: Value(appId),
      keywordId: Value(keywordId),
      position: position == null && nullToAbsent ? const Value.absent() : Value(position),
      searchedDepth: searchedDepth == null && nullToAbsent ? const Value.absent() : Value(searchedDepth),
    );
  }

  factory RankingRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RankingRow(
      day: serializer.fromJson<String>(json['day']),
      appId: serializer.fromJson<String>(json['appId']),
      keywordId: serializer.fromJson<int>(json['keywordId']),
      position: serializer.fromJson<int?>(json['position']),
      searchedDepth: serializer.fromJson<int?>(json['searchedDepth']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'appId': serializer.toJson<String>(appId),
      'keywordId': serializer.toJson<int>(keywordId),
      'position': serializer.toJson<int?>(position),
      'searchedDepth': serializer.toJson<int?>(searchedDepth),
    };
  }

  RankingRow copyWith({
    String? day,
    String? appId,
    int? keywordId,
    Value<int?> position = const Value.absent(),
    Value<int?> searchedDepth = const Value.absent(),
  }) => RankingRow(
    day: day ?? this.day,
    appId: appId ?? this.appId,
    keywordId: keywordId ?? this.keywordId,
    position: position.present ? position.value : this.position,
    searchedDepth: searchedDepth.present ? searchedDepth.value : this.searchedDepth,
  );
  RankingRow copyWithCompanion(RankingsCompanion data) {
    return RankingRow(
      day: data.day.present ? data.day.value : this.day,
      appId: data.appId.present ? data.appId.value : this.appId,
      keywordId: data.keywordId.present ? data.keywordId.value : this.keywordId,
      position: data.position.present ? data.position.value : this.position,
      searchedDepth: data.searchedDepth.present ? data.searchedDepth.value : this.searchedDepth,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RankingRow(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('keywordId: $keywordId, ')
          ..write('position: $position, ')
          ..write('searchedDepth: $searchedDepth')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, appId, keywordId, position, searchedDepth);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RankingRow &&
          other.day == this.day &&
          other.appId == this.appId &&
          other.keywordId == this.keywordId &&
          other.position == this.position &&
          other.searchedDepth == this.searchedDepth);
}

class RankingsCompanion extends UpdateCompanion<RankingRow> {
  final Value<String> day;
  final Value<String> appId;
  final Value<int> keywordId;
  final Value<int?> position;
  final Value<int?> searchedDepth;
  final Value<int> rowid;
  const RankingsCompanion({
    this.day = const Value.absent(),
    this.appId = const Value.absent(),
    this.keywordId = const Value.absent(),
    this.position = const Value.absent(),
    this.searchedDepth = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RankingsCompanion.insert({
    required String day,
    required String appId,
    required int keywordId,
    this.position = const Value.absent(),
    this.searchedDepth = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       appId = Value(appId),
       keywordId = Value(keywordId);
  static Insertable<RankingRow> custom({
    Expression<String>? day,
    Expression<String>? appId,
    Expression<int>? keywordId,
    Expression<int>? position,
    Expression<int>? searchedDepth,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (appId != null) 'app_id': appId,
      if (keywordId != null) 'keyword_id': keywordId,
      if (position != null) 'position': position,
      if (searchedDepth != null) 'searched_depth': searchedDepth,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RankingsCompanion copyWith({
    Value<String>? day,
    Value<String>? appId,
    Value<int>? keywordId,
    Value<int?>? position,
    Value<int?>? searchedDepth,
    Value<int>? rowid,
  }) {
    return RankingsCompanion(
      day: day ?? this.day,
      appId: appId ?? this.appId,
      keywordId: keywordId ?? this.keywordId,
      position: position ?? this.position,
      searchedDepth: searchedDepth ?? this.searchedDepth,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (appId.present) {
      map['app_id'] = Variable<String>(appId.value);
    }
    if (keywordId.present) {
      map['keyword_id'] = Variable<int>(keywordId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (searchedDepth.present) {
      map['searched_depth'] = Variable<int>(searchedDepth.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RankingsCompanion(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('keywordId: $keywordId, ')
          ..write('position: $position, ')
          ..write('searchedDepth: $searchedDepth, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CompetitorsTable extends Competitors with TableInfo<$CompetitorsTable, CompetitorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompetitorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 10, maxTextLength: 10),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keywordIdMeta = const VerificationMeta('keywordId');
  @override
  late final GeneratedColumn<int> keywordId = GeneratedColumn<int>(
    'keyword_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES keywords (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  @override
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeAppIdMeta = const VerificationMeta('storeAppId');
  @override
  late final GeneratedColumn<String> storeAppId = GeneratedColumn<String>(
    'store_app_id',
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
  static const VerificationMeta _developerMeta = const VerificationMeta('developer');
  @override
  late final GeneratedColumn<String> developer = GeneratedColumn<String>(
    'developer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratingsCountMeta = const VerificationMeta('ratingsCount');
  @override
  late final GeneratedColumn<int> ratingsCount = GeneratedColumn<int>(
    'ratings_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<double> rating = GeneratedColumn<double>(
    'rating',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [day, keywordId, rank, storeAppId, title, developer, ratingsCount, rating];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'competitors';
  @override
  VerificationContext validateIntegrity(Insertable<CompetitorRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(_dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('keyword_id')) {
      context.handle(_keywordIdMeta, keywordId.isAcceptableOrUnknown(data['keyword_id']!, _keywordIdMeta));
    } else if (isInserting) {
      context.missing(_keywordIdMeta);
    }
    if (data.containsKey('rank')) {
      context.handle(_rankMeta, rank.isAcceptableOrUnknown(data['rank']!, _rankMeta));
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    if (data.containsKey('store_app_id')) {
      context.handle(_storeAppIdMeta, storeAppId.isAcceptableOrUnknown(data['store_app_id']!, _storeAppIdMeta));
    } else if (isInserting) {
      context.missing(_storeAppIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('developer')) {
      context.handle(_developerMeta, developer.isAcceptableOrUnknown(data['developer']!, _developerMeta));
    }
    if (data.containsKey('ratings_count')) {
      context.handle(_ratingsCountMeta, ratingsCount.isAcceptableOrUnknown(data['ratings_count']!, _ratingsCountMeta));
    }
    if (data.containsKey('rating')) {
      context.handle(_ratingMeta, rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {keywordId, day, rank};
  @override
  CompetitorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompetitorRow(
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      keywordId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}keyword_id'])!,
      rank: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}rank'])!,
      storeAppId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}store_app_id'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      developer: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}developer']),
      ratingsCount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}ratings_count']),
      rating: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}rating']),
    );
  }

  @override
  $CompetitorsTable createAlias(String alias) {
    return $CompetitorsTable(attachedDatabase, alias);
  }
}

class CompetitorRow extends DataClass implements Insertable<CompetitorRow> {
  final String day;
  final int keywordId;
  final int rank;
  final String storeAppId;
  final String title;
  final String? developer;
  final int? ratingsCount;
  final double? rating;
  const CompetitorRow({
    required this.day,
    required this.keywordId,
    required this.rank,
    required this.storeAppId,
    required this.title,
    this.developer,
    this.ratingsCount,
    this.rating,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['keyword_id'] = Variable<int>(keywordId);
    map['rank'] = Variable<int>(rank);
    map['store_app_id'] = Variable<String>(storeAppId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || developer != null) {
      map['developer'] = Variable<String>(developer);
    }
    if (!nullToAbsent || ratingsCount != null) {
      map['ratings_count'] = Variable<int>(ratingsCount);
    }
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<double>(rating);
    }
    return map;
  }

  CompetitorsCompanion toCompanion(bool nullToAbsent) {
    return CompetitorsCompanion(
      day: Value(day),
      keywordId: Value(keywordId),
      rank: Value(rank),
      storeAppId: Value(storeAppId),
      title: Value(title),
      developer: developer == null && nullToAbsent ? const Value.absent() : Value(developer),
      ratingsCount: ratingsCount == null && nullToAbsent ? const Value.absent() : Value(ratingsCount),
      rating: rating == null && nullToAbsent ? const Value.absent() : Value(rating),
    );
  }

  factory CompetitorRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompetitorRow(
      day: serializer.fromJson<String>(json['day']),
      keywordId: serializer.fromJson<int>(json['keywordId']),
      rank: serializer.fromJson<int>(json['rank']),
      storeAppId: serializer.fromJson<String>(json['storeAppId']),
      title: serializer.fromJson<String>(json['title']),
      developer: serializer.fromJson<String?>(json['developer']),
      ratingsCount: serializer.fromJson<int?>(json['ratingsCount']),
      rating: serializer.fromJson<double?>(json['rating']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'keywordId': serializer.toJson<int>(keywordId),
      'rank': serializer.toJson<int>(rank),
      'storeAppId': serializer.toJson<String>(storeAppId),
      'title': serializer.toJson<String>(title),
      'developer': serializer.toJson<String?>(developer),
      'ratingsCount': serializer.toJson<int?>(ratingsCount),
      'rating': serializer.toJson<double?>(rating),
    };
  }

  CompetitorRow copyWith({
    String? day,
    int? keywordId,
    int? rank,
    String? storeAppId,
    String? title,
    Value<String?> developer = const Value.absent(),
    Value<int?> ratingsCount = const Value.absent(),
    Value<double?> rating = const Value.absent(),
  }) => CompetitorRow(
    day: day ?? this.day,
    keywordId: keywordId ?? this.keywordId,
    rank: rank ?? this.rank,
    storeAppId: storeAppId ?? this.storeAppId,
    title: title ?? this.title,
    developer: developer.present ? developer.value : this.developer,
    ratingsCount: ratingsCount.present ? ratingsCount.value : this.ratingsCount,
    rating: rating.present ? rating.value : this.rating,
  );
  CompetitorRow copyWithCompanion(CompetitorsCompanion data) {
    return CompetitorRow(
      day: data.day.present ? data.day.value : this.day,
      keywordId: data.keywordId.present ? data.keywordId.value : this.keywordId,
      rank: data.rank.present ? data.rank.value : this.rank,
      storeAppId: data.storeAppId.present ? data.storeAppId.value : this.storeAppId,
      title: data.title.present ? data.title.value : this.title,
      developer: data.developer.present ? data.developer.value : this.developer,
      ratingsCount: data.ratingsCount.present ? data.ratingsCount.value : this.ratingsCount,
      rating: data.rating.present ? data.rating.value : this.rating,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompetitorRow(')
          ..write('day: $day, ')
          ..write('keywordId: $keywordId, ')
          ..write('rank: $rank, ')
          ..write('storeAppId: $storeAppId, ')
          ..write('title: $title, ')
          ..write('developer: $developer, ')
          ..write('ratingsCount: $ratingsCount, ')
          ..write('rating: $rating')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, keywordId, rank, storeAppId, title, developer, ratingsCount, rating);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompetitorRow &&
          other.day == this.day &&
          other.keywordId == this.keywordId &&
          other.rank == this.rank &&
          other.storeAppId == this.storeAppId &&
          other.title == this.title &&
          other.developer == this.developer &&
          other.ratingsCount == this.ratingsCount &&
          other.rating == this.rating);
}

class CompetitorsCompanion extends UpdateCompanion<CompetitorRow> {
  final Value<String> day;
  final Value<int> keywordId;
  final Value<int> rank;
  final Value<String> storeAppId;
  final Value<String> title;
  final Value<String?> developer;
  final Value<int?> ratingsCount;
  final Value<double?> rating;
  final Value<int> rowid;
  const CompetitorsCompanion({
    this.day = const Value.absent(),
    this.keywordId = const Value.absent(),
    this.rank = const Value.absent(),
    this.storeAppId = const Value.absent(),
    this.title = const Value.absent(),
    this.developer = const Value.absent(),
    this.ratingsCount = const Value.absent(),
    this.rating = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CompetitorsCompanion.insert({
    required String day,
    required int keywordId,
    required int rank,
    required String storeAppId,
    required String title,
    this.developer = const Value.absent(),
    this.ratingsCount = const Value.absent(),
    this.rating = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       keywordId = Value(keywordId),
       rank = Value(rank),
       storeAppId = Value(storeAppId),
       title = Value(title);
  static Insertable<CompetitorRow> custom({
    Expression<String>? day,
    Expression<int>? keywordId,
    Expression<int>? rank,
    Expression<String>? storeAppId,
    Expression<String>? title,
    Expression<String>? developer,
    Expression<int>? ratingsCount,
    Expression<double>? rating,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (keywordId != null) 'keyword_id': keywordId,
      if (rank != null) 'rank': rank,
      if (storeAppId != null) 'store_app_id': storeAppId,
      if (title != null) 'title': title,
      if (developer != null) 'developer': developer,
      if (ratingsCount != null) 'ratings_count': ratingsCount,
      if (rating != null) 'rating': rating,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CompetitorsCompanion copyWith({
    Value<String>? day,
    Value<int>? keywordId,
    Value<int>? rank,
    Value<String>? storeAppId,
    Value<String>? title,
    Value<String?>? developer,
    Value<int?>? ratingsCount,
    Value<double?>? rating,
    Value<int>? rowid,
  }) {
    return CompetitorsCompanion(
      day: day ?? this.day,
      keywordId: keywordId ?? this.keywordId,
      rank: rank ?? this.rank,
      storeAppId: storeAppId ?? this.storeAppId,
      title: title ?? this.title,
      developer: developer ?? this.developer,
      ratingsCount: ratingsCount ?? this.ratingsCount,
      rating: rating ?? this.rating,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (keywordId.present) {
      map['keyword_id'] = Variable<int>(keywordId.value);
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (storeAppId.present) {
      map['store_app_id'] = Variable<String>(storeAppId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (developer.present) {
      map['developer'] = Variable<String>(developer.value);
    }
    if (ratingsCount.present) {
      map['ratings_count'] = Variable<int>(ratingsCount.value);
    }
    if (rating.present) {
      map['rating'] = Variable<double>(rating.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompetitorsCompanion(')
          ..write('day: $day, ')
          ..write('keywordId: $keywordId, ')
          ..write('rank: $rank, ')
          ..write('storeAppId: $storeAppId, ')
          ..write('title: $title, ')
          ..write('developer: $developer, ')
          ..write('ratingsCount: $ratingsCount, ')
          ..write('rating: $rating, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RawResponsesTable extends RawResponses with TableInfo<$RawResponsesTable, RawResponseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RawResponsesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestKeyMeta = const VerificationMeta('requestKey');
  @override
  late final GeneratedColumn<String> requestKey = GeneratedColumn<String>(
    'request_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusCodeMeta = const VerificationMeta('statusCode');
  @override
  late final GeneratedColumn<int> statusCode = GeneratedColumn<int>(
    'status_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, source, requestKey, statusCode, body, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'raw_responses';
  @override
  VerificationContext validateIntegrity(Insertable<RawResponseRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('request_key')) {
      context.handle(_requestKeyMeta, requestKey.isAcceptableOrUnknown(data['request_key']!, _requestKeyMeta));
    } else if (isInserting) {
      context.missing(_requestKeyMeta);
    }
    if (data.containsKey('status_code')) {
      context.handle(_statusCodeMeta, statusCode.isAcceptableOrUnknown(data['status_code']!, _statusCodeMeta));
    } else if (isInserting) {
      context.missing(_statusCodeMeta);
    }
    if (data.containsKey('body')) {
      context.handle(_bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta, fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RawResponseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RawResponseRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      source: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      requestKey: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}request_key'])!,
      statusCode: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}status_code'])!,
      body: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      fetchedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $RawResponsesTable createAlias(String alias) {
    return $RawResponsesTable(attachedDatabase, alias);
  }
}

class RawResponseRow extends DataClass implements Insertable<RawResponseRow> {
  final int id;
  final String source;
  final String requestKey;
  final int statusCode;
  final String body;
  final DateTime fetchedAt;
  const RawResponseRow({
    required this.id,
    required this.source,
    required this.requestKey,
    required this.statusCode,
    required this.body,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source'] = Variable<String>(source);
    map['request_key'] = Variable<String>(requestKey);
    map['status_code'] = Variable<int>(statusCode);
    map['body'] = Variable<String>(body);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  RawResponsesCompanion toCompanion(bool nullToAbsent) {
    return RawResponsesCompanion(
      id: Value(id),
      source: Value(source),
      requestKey: Value(requestKey),
      statusCode: Value(statusCode),
      body: Value(body),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory RawResponseRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RawResponseRow(
      id: serializer.fromJson<int>(json['id']),
      source: serializer.fromJson<String>(json['source']),
      requestKey: serializer.fromJson<String>(json['requestKey']),
      statusCode: serializer.fromJson<int>(json['statusCode']),
      body: serializer.fromJson<String>(json['body']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'source': serializer.toJson<String>(source),
      'requestKey': serializer.toJson<String>(requestKey),
      'statusCode': serializer.toJson<int>(statusCode),
      'body': serializer.toJson<String>(body),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  RawResponseRow copyWith({
    int? id,
    String? source,
    String? requestKey,
    int? statusCode,
    String? body,
    DateTime? fetchedAt,
  }) => RawResponseRow(
    id: id ?? this.id,
    source: source ?? this.source,
    requestKey: requestKey ?? this.requestKey,
    statusCode: statusCode ?? this.statusCode,
    body: body ?? this.body,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  RawResponseRow copyWithCompanion(RawResponsesCompanion data) {
    return RawResponseRow(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      requestKey: data.requestKey.present ? data.requestKey.value : this.requestKey,
      statusCode: data.statusCode.present ? data.statusCode.value : this.statusCode,
      body: data.body.present ? data.body.value : this.body,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RawResponseRow(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('requestKey: $requestKey, ')
          ..write('statusCode: $statusCode, ')
          ..write('body: $body, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, source, requestKey, statusCode, body, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RawResponseRow &&
          other.id == this.id &&
          other.source == this.source &&
          other.requestKey == this.requestKey &&
          other.statusCode == this.statusCode &&
          other.body == this.body &&
          other.fetchedAt == this.fetchedAt);
}

class RawResponsesCompanion extends UpdateCompanion<RawResponseRow> {
  final Value<int> id;
  final Value<String> source;
  final Value<String> requestKey;
  final Value<int> statusCode;
  final Value<String> body;
  final Value<DateTime> fetchedAt;
  const RawResponsesCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.requestKey = const Value.absent(),
    this.statusCode = const Value.absent(),
    this.body = const Value.absent(),
    this.fetchedAt = const Value.absent(),
  });
  RawResponsesCompanion.insert({
    this.id = const Value.absent(),
    required String source,
    required String requestKey,
    required int statusCode,
    required String body,
    required DateTime fetchedAt,
  }) : source = Value(source),
       requestKey = Value(requestKey),
       statusCode = Value(statusCode),
       body = Value(body),
       fetchedAt = Value(fetchedAt);
  static Insertable<RawResponseRow> custom({
    Expression<int>? id,
    Expression<String>? source,
    Expression<String>? requestKey,
    Expression<int>? statusCode,
    Expression<String>? body,
    Expression<DateTime>? fetchedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (requestKey != null) 'request_key': requestKey,
      if (statusCode != null) 'status_code': statusCode,
      if (body != null) 'body': body,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
    });
  }

  RawResponsesCompanion copyWith({
    Value<int>? id,
    Value<String>? source,
    Value<String>? requestKey,
    Value<int>? statusCode,
    Value<String>? body,
    Value<DateTime>? fetchedAt,
  }) {
    return RawResponsesCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      requestKey: requestKey ?? this.requestKey,
      statusCode: statusCode ?? this.statusCode,
      body: body ?? this.body,
      fetchedAt: fetchedAt ?? this.fetchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (requestKey.present) {
      map['request_key'] = Variable<String>(requestKey.value);
    }
    if (statusCode.present) {
      map['status_code'] = Variable<int>(statusCode.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RawResponsesCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('requestKey: $requestKey, ')
          ..write('statusCode: $statusCode, ')
          ..write('body: $body, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }
}

class $KeywordRelevancesTable extends KeywordRelevances with TableInfo<$KeywordRelevancesTable, KeywordRelevanceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KeywordRelevancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _appIdMeta = const VerificationMeta('appId');
  @override
  late final GeneratedColumn<String> appId = GeneratedColumn<String>(
    'app_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES apps (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _keywordMeta = const VerificationMeta('keyword');
  @override
  late final GeneratedColumn<String> keyword = GeneratedColumn<String>(
    'keyword',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Relevance, String> relevance = GeneratedColumn<String>(
    'relevance',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Relevance>($KeywordRelevancesTable.$converterrelevance);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [appId, keyword, relevance, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'keyword_relevances';
  @override
  VerificationContext validateIntegrity(Insertable<KeywordRelevanceRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('app_id')) {
      context.handle(_appIdMeta, appId.isAcceptableOrUnknown(data['app_id']!, _appIdMeta));
    } else if (isInserting) {
      context.missing(_appIdMeta);
    }
    if (data.containsKey('keyword')) {
      context.handle(_keywordMeta, keyword.isAcceptableOrUnknown(data['keyword']!, _keywordMeta));
    } else if (isInserting) {
      context.missing(_keywordMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {appId, keyword};
  @override
  KeywordRelevanceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeywordRelevanceRow(
      appId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_id'])!,
      keyword: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}keyword'])!,
      relevance: $KeywordRelevancesTable.$converterrelevance.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}relevance'])!,
      ),
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $KeywordRelevancesTable createAlias(String alias) {
    return $KeywordRelevancesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Relevance, String, String> $converterrelevance = const EnumNameConverter<Relevance>(
    Relevance.values,
  );
}

class KeywordRelevanceRow extends DataClass implements Insertable<KeywordRelevanceRow> {
  final String appId;
  final String keyword;
  final Relevance relevance;
  final DateTime updatedAt;
  const KeywordRelevanceRow({
    required this.appId,
    required this.keyword,
    required this.relevance,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['app_id'] = Variable<String>(appId);
    map['keyword'] = Variable<String>(keyword);
    {
      map['relevance'] = Variable<String>($KeywordRelevancesTable.$converterrelevance.toSql(relevance));
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  KeywordRelevancesCompanion toCompanion(bool nullToAbsent) {
    return KeywordRelevancesCompanion(
      appId: Value(appId),
      keyword: Value(keyword),
      relevance: Value(relevance),
      updatedAt: Value(updatedAt),
    );
  }

  factory KeywordRelevanceRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeywordRelevanceRow(
      appId: serializer.fromJson<String>(json['appId']),
      keyword: serializer.fromJson<String>(json['keyword']),
      relevance: $KeywordRelevancesTable.$converterrelevance.fromJson(serializer.fromJson<String>(json['relevance'])),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'appId': serializer.toJson<String>(appId),
      'keyword': serializer.toJson<String>(keyword),
      'relevance': serializer.toJson<String>($KeywordRelevancesTable.$converterrelevance.toJson(relevance)),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  KeywordRelevanceRow copyWith({String? appId, String? keyword, Relevance? relevance, DateTime? updatedAt}) =>
      KeywordRelevanceRow(
        appId: appId ?? this.appId,
        keyword: keyword ?? this.keyword,
        relevance: relevance ?? this.relevance,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  KeywordRelevanceRow copyWithCompanion(KeywordRelevancesCompanion data) {
    return KeywordRelevanceRow(
      appId: data.appId.present ? data.appId.value : this.appId,
      keyword: data.keyword.present ? data.keyword.value : this.keyword,
      relevance: data.relevance.present ? data.relevance.value : this.relevance,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeywordRelevanceRow(')
          ..write('appId: $appId, ')
          ..write('keyword: $keyword, ')
          ..write('relevance: $relevance, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(appId, keyword, relevance, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeywordRelevanceRow &&
          other.appId == this.appId &&
          other.keyword == this.keyword &&
          other.relevance == this.relevance &&
          other.updatedAt == this.updatedAt);
}

class KeywordRelevancesCompanion extends UpdateCompanion<KeywordRelevanceRow> {
  final Value<String> appId;
  final Value<String> keyword;
  final Value<Relevance> relevance;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const KeywordRelevancesCompanion({
    this.appId = const Value.absent(),
    this.keyword = const Value.absent(),
    this.relevance = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KeywordRelevancesCompanion.insert({
    required String appId,
    required String keyword,
    required Relevance relevance,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : appId = Value(appId),
       keyword = Value(keyword),
       relevance = Value(relevance),
       updatedAt = Value(updatedAt);
  static Insertable<KeywordRelevanceRow> custom({
    Expression<String>? appId,
    Expression<String>? keyword,
    Expression<String>? relevance,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (appId != null) 'app_id': appId,
      if (keyword != null) 'keyword': keyword,
      if (relevance != null) 'relevance': relevance,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KeywordRelevancesCompanion copyWith({
    Value<String>? appId,
    Value<String>? keyword,
    Value<Relevance>? relevance,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return KeywordRelevancesCompanion(
      appId: appId ?? this.appId,
      keyword: keyword ?? this.keyword,
      relevance: relevance ?? this.relevance,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (appId.present) {
      map['app_id'] = Variable<String>(appId.value);
    }
    if (keyword.present) {
      map['keyword'] = Variable<String>(keyword.value);
    }
    if (relevance.present) {
      map['relevance'] = Variable<String>($KeywordRelevancesTable.$converterrelevance.toSql(relevance.value));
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
    return (StringBuffer('KeywordRelevancesCompanion(')
          ..write('appId: $appId, ')
          ..write('keyword: $keyword, ')
          ..write('relevance: $relevance, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MetadataChangesTable extends MetadataChanges with TableInfo<$MetadataChangesTable, MetadataChangeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetadataChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _appIdMeta = const VerificationMeta('appId');
  @override
  late final GeneratedColumn<String> appId = GeneratedColumn<String>(
    'app_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES apps (id) ON DELETE CASCADE'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Channel, String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Channel>($MetadataChangesTable.$converterchannel);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 10, maxTextLength: 10),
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, appId, channel, day, note, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'metadata_changes';
  @override
  VerificationContext validateIntegrity(Insertable<MetadataChangeRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('app_id')) {
      context.handle(_appIdMeta, appId.isAcceptableOrUnknown(data['app_id']!, _appIdMeta));
    } else if (isInserting) {
      context.missing(_appIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(_dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MetadataChangeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetadataChangeRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      appId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_id'])!,
      channel: $MetadataChangesTable.$converterchannel.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}channel'])!,
      ),
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $MetadataChangesTable createAlias(String alias) {
    return $MetadataChangesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Channel, String, String> $converterchannel = const EnumNameConverter<Channel>(
    Channel.values,
  );
}

class MetadataChangeRow extends DataClass implements Insertable<MetadataChangeRow> {
  final int id;
  final String appId;

  /// The store where the change went live.
  final Channel channel;

  /// The day the change went live, `YYYY-MM-DD`.
  final String day;

  /// What changed, in the user's words.
  final String note;
  final DateTime createdAt;
  const MetadataChangeRow({
    required this.id,
    required this.appId,
    required this.channel,
    required this.day,
    required this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['app_id'] = Variable<String>(appId);
    {
      map['channel'] = Variable<String>($MetadataChangesTable.$converterchannel.toSql(channel));
    }
    map['day'] = Variable<String>(day);
    map['note'] = Variable<String>(note);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MetadataChangesCompanion toCompanion(bool nullToAbsent) {
    return MetadataChangesCompanion(
      id: Value(id),
      appId: Value(appId),
      channel: Value(channel),
      day: Value(day),
      note: Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory MetadataChangeRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetadataChangeRow(
      id: serializer.fromJson<int>(json['id']),
      appId: serializer.fromJson<String>(json['appId']),
      channel: $MetadataChangesTable.$converterchannel.fromJson(serializer.fromJson<String>(json['channel'])),
      day: serializer.fromJson<String>(json['day']),
      note: serializer.fromJson<String>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'appId': serializer.toJson<String>(appId),
      'channel': serializer.toJson<String>($MetadataChangesTable.$converterchannel.toJson(channel)),
      'day': serializer.toJson<String>(day),
      'note': serializer.toJson<String>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MetadataChangeRow copyWith({
    int? id,
    String? appId,
    Channel? channel,
    String? day,
    String? note,
    DateTime? createdAt,
  }) => MetadataChangeRow(
    id: id ?? this.id,
    appId: appId ?? this.appId,
    channel: channel ?? this.channel,
    day: day ?? this.day,
    note: note ?? this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  MetadataChangeRow copyWithCompanion(MetadataChangesCompanion data) {
    return MetadataChangeRow(
      id: data.id.present ? data.id.value : this.id,
      appId: data.appId.present ? data.appId.value : this.appId,
      channel: data.channel.present ? data.channel.value : this.channel,
      day: data.day.present ? data.day.value : this.day,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetadataChangeRow(')
          ..write('id: $id, ')
          ..write('appId: $appId, ')
          ..write('channel: $channel, ')
          ..write('day: $day, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, appId, channel, day, note, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MetadataChangeRow &&
          other.id == this.id &&
          other.appId == this.appId &&
          other.channel == this.channel &&
          other.day == this.day &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class MetadataChangesCompanion extends UpdateCompanion<MetadataChangeRow> {
  final Value<int> id;
  final Value<String> appId;
  final Value<Channel> channel;
  final Value<String> day;
  final Value<String> note;
  final Value<DateTime> createdAt;
  const MetadataChangesCompanion({
    this.id = const Value.absent(),
    this.appId = const Value.absent(),
    this.channel = const Value.absent(),
    this.day = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  MetadataChangesCompanion.insert({
    this.id = const Value.absent(),
    required String appId,
    required Channel channel,
    required String day,
    required String note,
    required DateTime createdAt,
  }) : appId = Value(appId),
       channel = Value(channel),
       day = Value(day),
       note = Value(note),
       createdAt = Value(createdAt);
  static Insertable<MetadataChangeRow> custom({
    Expression<int>? id,
    Expression<String>? appId,
    Expression<String>? channel,
    Expression<String>? day,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (appId != null) 'app_id': appId,
      if (channel != null) 'channel': channel,
      if (day != null) 'day': day,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  MetadataChangesCompanion copyWith({
    Value<int>? id,
    Value<String>? appId,
    Value<Channel>? channel,
    Value<String>? day,
    Value<String>? note,
    Value<DateTime>? createdAt,
  }) {
    return MetadataChangesCompanion(
      id: id ?? this.id,
      appId: appId ?? this.appId,
      channel: channel ?? this.channel,
      day: day ?? this.day,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (appId.present) {
      map['app_id'] = Variable<String>(appId.value);
    }
    if (channel.present) {
      map['channel'] = Variable<String>($MetadataChangesTable.$converterchannel.toSql(channel.value));
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetadataChangesCompanion(')
          ..write('id: $id, ')
          ..write('appId: $appId, ')
          ..write('channel: $channel, ')
          ..write('day: $day, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$KestrelDatabase extends GeneratedDatabase {
  _$KestrelDatabase(QueryExecutor e) : super(e);
  $KestrelDatabaseManager get managers => $KestrelDatabaseManager(this);
  late final $AppsTable apps = $AppsTable(this);
  late final $KeywordsTable keywords = $KeywordsTable(this);
  late final $KeywordSnapshotsTable keywordSnapshots = $KeywordSnapshotsTable(this);
  late final $RankingsTable rankings = $RankingsTable(this);
  late final $CompetitorsTable competitors = $CompetitorsTable(this);
  late final $RawResponsesTable rawResponses = $RawResponsesTable(this);
  late final $KeywordRelevancesTable keywordRelevances = $KeywordRelevancesTable(this);
  late final $MetadataChangesTable metadataChanges = $MetadataChangesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    apps,
    keywords,
    keywordSnapshots,
    rankings,
    competitors,
    rawResponses,
    keywordRelevances,
    metadataChanges,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName('keywords', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('keyword_snapshots', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('apps', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('rankings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('keywords', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('rankings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('keywords', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('competitors', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('apps', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('keyword_relevances', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('apps', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('metadata_changes', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options => const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$AppsTableCreateCompanionBuilder = AppsCompanion Function({
  required String id,
  required String name,
  required String model,
  Value<String?> appStoreId,
  Value<String?> playPackage,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$AppsTableUpdateCompanionBuilder = AppsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> model,
  Value<String?> appStoreId,
  Value<String?> playPackage,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$AppsTableReferences extends BaseReferences<_$KestrelDatabase, $AppsTable, AppRow> {
  $$AppsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RankingsTable, List<RankingRow>> _rankingsRefsTable(_$KestrelDatabase db) =>
      MultiTypedResultKey.fromTable(db.rankings, aliasName: 'apps__id__rankings__app_id');

  $$RankingsTableProcessedTableManager get rankingsRefs {
    final manager = $$RankingsTableTableManager(
      $_db,
      $_db.rankings,
    ).filter((f) => f.appId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_rankingsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$KeywordRelevancesTable, List<KeywordRelevanceRow>> _keywordRelevancesRefsTable(
    _$KestrelDatabase db,
  ) => MultiTypedResultKey.fromTable(db.keywordRelevances, aliasName: 'apps__id__keyword_relevances__app_id');

  $$KeywordRelevancesTableProcessedTableManager get keywordRelevancesRefs {
    final manager = $$KeywordRelevancesTableTableManager(
      $_db,
      $_db.keywordRelevances,
    ).filter((f) => f.appId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_keywordRelevancesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MetadataChangesTable, List<MetadataChangeRow>> _metadataChangesRefsTable(
    _$KestrelDatabase db,
  ) => MultiTypedResultKey.fromTable(db.metadataChanges, aliasName: 'apps__id__metadata_changes__app_id');

  $$MetadataChangesTableProcessedTableManager get metadataChangesRefs {
    final manager = $$MetadataChangesTableTableManager(
      $_db,
      $_db.metadataChanges,
    ).filter((f) => f.appId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_metadataChangesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$AppsTableFilterComposer extends Composer<_$KestrelDatabase, $AppsTable> {
  $$AppsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get appStoreId =>
      $composableBuilder(column: $table.appStoreId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get playPackage =>
      $composableBuilder(column: $table.playPackage, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> rankingsRefs(Expression<bool> Function($$RankingsTableFilterComposer f) f) {
    final $$RankingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rankings,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$RankingsTableFilterComposer(
            $db: $db,
            $table: $db.rankings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> keywordRelevancesRefs(Expression<bool> Function($$KeywordRelevancesTableFilterComposer f) f) {
    final $$KeywordRelevancesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.keywordRelevances,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$KeywordRelevancesTableFilterComposer(
            $db: $db,
            $table: $db.keywordRelevances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> metadataChangesRefs(Expression<bool> Function($$MetadataChangesTableFilterComposer f) f) {
    final $$MetadataChangesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.metadataChanges,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MetadataChangesTableFilterComposer(
            $db: $db,
            $table: $db.metadataChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AppsTableOrderingComposer extends Composer<_$KestrelDatabase, $AppsTable> {
  $$AppsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get appStoreId =>
      $composableBuilder(column: $table.appStoreId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get playPackage =>
      $composableBuilder(column: $table.playPackage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$AppsTableAnnotationComposer extends Composer<_$KestrelDatabase, $AppsTable> {
  $$AppsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get model => $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<String> get appStoreId => $composableBuilder(column: $table.appStoreId, builder: (column) => column);

  GeneratedColumn<String> get playPackage =>
      $composableBuilder(column: $table.playPackage, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> rankingsRefs<T extends Object>(Expression<T> Function($$RankingsTableAnnotationComposer a) f) {
    final $$RankingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rankings,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$RankingsTableAnnotationComposer(
            $db: $db,
            $table: $db.rankings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> keywordRelevancesRefs<T extends Object>(
    Expression<T> Function($$KeywordRelevancesTableAnnotationComposer a) f,
  ) {
    final $$KeywordRelevancesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.keywordRelevances,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$KeywordRelevancesTableAnnotationComposer(
            $db: $db,
            $table: $db.keywordRelevances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> metadataChangesRefs<T extends Object>(
    Expression<T> Function($$MetadataChangesTableAnnotationComposer a) f,
  ) {
    final $$MetadataChangesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.metadataChanges,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MetadataChangesTableAnnotationComposer(
            $db: $db,
            $table: $db.metadataChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AppsTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $AppsTable,
          AppRow,
          $$AppsTableFilterComposer,
          $$AppsTableOrderingComposer,
          $$AppsTableAnnotationComposer,
          $$AppsTableCreateCompanionBuilder,
          $$AppsTableUpdateCompanionBuilder,
          (AppRow, $$AppsTableReferences),
          AppRow,
          PrefetchHooks Function({bool rankingsRefs, bool keywordRelevancesRefs, bool metadataChangesRefs})
        > {
  $$AppsTableTableManager(_$KestrelDatabase db, $AppsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AppsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AppsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AppsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<String?> appStoreId = const Value.absent(),
                Value<String?> playPackage = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppsCompanion(
                id: id,
                name: name,
                model: model,
                appStoreId: appStoreId,
                playPackage: playPackage,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String model,
                Value<String?> appStoreId = const Value.absent(),
                Value<String?> playPackage = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppsCompanion.insert(
                id: id,
                name: name,
                model: model,
                appStoreId: appStoreId,
                playPackage: playPackage,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable<$AppsTable, AppRow>(table), $$AppsTableReferences(db, table, e))).toList(),
          prefetchHooksCallback: ({rankingsRefs = false, keywordRelevancesRefs = false, metadataChangesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (rankingsRefs) db.rankings,
                if (keywordRelevancesRefs) db.keywordRelevances,
                if (metadataChangesRefs) db.metadataChanges,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (rankingsRefs)
                    await $_getPrefetchedDataByColumns<AppRow, $AppsTable, RankingRow, $RankingsTable>(
                      currentTable: table,
                      referencedTable: $$AppsTableReferences._rankingsRefsTable(db),
                      managerFromTypedResult: (p0) => $$AppsTableReferences(db, table, p0).rankingsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'app_id',
                      typedResults: items,
                    ),
                  if (keywordRelevancesRefs)
                    await $_getPrefetchedDataByColumns<
                      AppRow,
                      $AppsTable,
                      KeywordRelevanceRow,
                      $KeywordRelevancesTable
                    >(
                      currentTable: table,
                      referencedTable: $$AppsTableReferences._keywordRelevancesRefsTable(db),
                      managerFromTypedResult: (p0) => $$AppsTableReferences(db, table, p0).keywordRelevancesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'app_id',
                      typedResults: items,
                    ),
                  if (metadataChangesRefs)
                    await $_getPrefetchedDataByColumns<AppRow, $AppsTable, MetadataChangeRow, $MetadataChangesTable>(
                      currentTable: table,
                      referencedTable: $$AppsTableReferences._metadataChangesRefsTable(db),
                      managerFromTypedResult: (p0) => $$AppsTableReferences(db, table, p0).metadataChangesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'app_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AppsTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $AppsTable,
      AppRow,
      $$AppsTableFilterComposer,
      $$AppsTableOrderingComposer,
      $$AppsTableAnnotationComposer,
      $$AppsTableCreateCompanionBuilder,
      $$AppsTableUpdateCompanionBuilder,
      (AppRow, $$AppsTableReferences),
      AppRow,
      PrefetchHooks Function({bool rankingsRefs, bool keywordRelevancesRefs, bool metadataChangesRefs})
    >;
typedef $$KeywordsTableCreateCompanionBuilder = KeywordsCompanion Function({
  Value<int> id,
  required String keyword,
  required String country,
  required Channel channel,
  required DateTime createdAt,
});
typedef $$KeywordsTableUpdateCompanionBuilder = KeywordsCompanion Function({
  Value<int> id,
  Value<String> keyword,
  Value<String> country,
  Value<Channel> channel,
  Value<DateTime> createdAt,
});

final class $$KeywordsTableReferences extends BaseReferences<_$KestrelDatabase, $KeywordsTable, KeywordRow> {
  $$KeywordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$KeywordSnapshotsTable, List<KeywordSnapshotRow>> _keywordSnapshotsRefsTable(
    _$KestrelDatabase db,
  ) => MultiTypedResultKey.fromTable(db.keywordSnapshots, aliasName: 'keywords__id__keyword_snapshots__keyword_id');

  $$KeywordSnapshotsTableProcessedTableManager get keywordSnapshotsRefs {
    final manager = $$KeywordSnapshotsTableTableManager(
      $_db,
      $_db.keywordSnapshots,
    ).filter((f) => f.keywordId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_keywordSnapshotsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$RankingsTable, List<RankingRow>> _rankingsRefsTable(_$KestrelDatabase db) =>
      MultiTypedResultKey.fromTable(db.rankings, aliasName: 'keywords__id__rankings__keyword_id');

  $$RankingsTableProcessedTableManager get rankingsRefs {
    final manager = $$RankingsTableTableManager(
      $_db,
      $_db.rankings,
    ).filter((f) => f.keywordId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_rankingsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CompetitorsTable, List<CompetitorRow>> _competitorsRefsTable(_$KestrelDatabase db) =>
      MultiTypedResultKey.fromTable(db.competitors, aliasName: 'keywords__id__competitors__keyword_id');

  $$CompetitorsTableProcessedTableManager get competitorsRefs {
    final manager = $$CompetitorsTableTableManager(
      $_db,
      $_db.competitors,
    ).filter((f) => f.keywordId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_competitorsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$KeywordsTableFilterComposer extends Composer<_$KestrelDatabase, $KeywordsTable> {
  $$KeywordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get keyword =>
      $composableBuilder(column: $table.keyword, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Channel, Channel, String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  Expression<bool> keywordSnapshotsRefs(Expression<bool> Function($$KeywordSnapshotsTableFilterComposer f) f) {
    final $$KeywordSnapshotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.keywordSnapshots,
      getReferencedColumn: (t) => t.keywordId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$KeywordSnapshotsTableFilterComposer(
            $db: $db,
            $table: $db.keywordSnapshots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> rankingsRefs(Expression<bool> Function($$RankingsTableFilterComposer f) f) {
    final $$RankingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rankings,
      getReferencedColumn: (t) => t.keywordId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$RankingsTableFilterComposer(
            $db: $db,
            $table: $db.rankings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> competitorsRefs(Expression<bool> Function($$CompetitorsTableFilterComposer f) f) {
    final $$CompetitorsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.competitors,
      getReferencedColumn: (t) => t.keywordId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CompetitorsTableFilterComposer(
            $db: $db,
            $table: $db.competitors,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KeywordsTableOrderingComposer extends Composer<_$KestrelDatabase, $KeywordsTable> {
  $$KeywordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get keyword =>
      $composableBuilder(column: $table.keyword, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$KeywordsTableAnnotationComposer extends Composer<_$KestrelDatabase, $KeywordsTable> {
  $$KeywordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get keyword => $composableBuilder(column: $table.keyword, builder: (column) => column);

  GeneratedColumn<String> get country => $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Channel, String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> keywordSnapshotsRefs<T extends Object>(
    Expression<T> Function($$KeywordSnapshotsTableAnnotationComposer a) f,
  ) {
    final $$KeywordSnapshotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.keywordSnapshots,
      getReferencedColumn: (t) => t.keywordId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$KeywordSnapshotsTableAnnotationComposer(
            $db: $db,
            $table: $db.keywordSnapshots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> rankingsRefs<T extends Object>(Expression<T> Function($$RankingsTableAnnotationComposer a) f) {
    final $$RankingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rankings,
      getReferencedColumn: (t) => t.keywordId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$RankingsTableAnnotationComposer(
            $db: $db,
            $table: $db.rankings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> competitorsRefs<T extends Object>(Expression<T> Function($$CompetitorsTableAnnotationComposer a) f) {
    final $$CompetitorsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.competitors,
      getReferencedColumn: (t) => t.keywordId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CompetitorsTableAnnotationComposer(
            $db: $db,
            $table: $db.competitors,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KeywordsTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $KeywordsTable,
          KeywordRow,
          $$KeywordsTableFilterComposer,
          $$KeywordsTableOrderingComposer,
          $$KeywordsTableAnnotationComposer,
          $$KeywordsTableCreateCompanionBuilder,
          $$KeywordsTableUpdateCompanionBuilder,
          (KeywordRow, $$KeywordsTableReferences),
          KeywordRow,
          PrefetchHooks Function({bool keywordSnapshotsRefs, bool rankingsRefs, bool competitorsRefs})
        > {
  $$KeywordsTableTableManager(_$KestrelDatabase db, $KeywordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$KeywordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$KeywordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$KeywordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> keyword = const Value.absent(),
            Value<String> country = const Value.absent(),
            Value<Channel> channel = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) => KeywordsCompanion(id: id, keyword: keyword, country: country, channel: channel, createdAt: createdAt),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String keyword,
                required String country,
                required Channel channel,
                required DateTime createdAt,
              }) => KeywordsCompanion.insert(
                id: id,
                keyword: keyword,
                country: country,
                channel: channel,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$KeywordsTable, KeywordRow>(table), $$KeywordsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({keywordSnapshotsRefs = false, rankingsRefs = false, competitorsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (keywordSnapshotsRefs) db.keywordSnapshots,
                if (rankingsRefs) db.rankings,
                if (competitorsRefs) db.competitors,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (keywordSnapshotsRefs)
                    await $_getPrefetchedDataByColumns<
                      KeywordRow,
                      $KeywordsTable,
                      KeywordSnapshotRow,
                      $KeywordSnapshotsTable
                    >(
                      currentTable: table,
                      referencedTable: $$KeywordsTableReferences._keywordSnapshotsRefsTable(db),
                      managerFromTypedResult: (p0) => $$KeywordsTableReferences(db, table, p0).keywordSnapshotsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'keyword_id',
                      typedResults: items,
                    ),
                  if (rankingsRefs)
                    await $_getPrefetchedDataByColumns<KeywordRow, $KeywordsTable, RankingRow, $RankingsTable>(
                      currentTable: table,
                      referencedTable: $$KeywordsTableReferences._rankingsRefsTable(db),
                      managerFromTypedResult: (p0) => $$KeywordsTableReferences(db, table, p0).rankingsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'keyword_id',
                      typedResults: items,
                    ),
                  if (competitorsRefs)
                    await $_getPrefetchedDataByColumns<KeywordRow, $KeywordsTable, CompetitorRow, $CompetitorsTable>(
                      currentTable: table,
                      referencedTable: $$KeywordsTableReferences._competitorsRefsTable(db),
                      managerFromTypedResult: (p0) => $$KeywordsTableReferences(db, table, p0).competitorsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'keyword_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$KeywordsTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $KeywordsTable,
      KeywordRow,
      $$KeywordsTableFilterComposer,
      $$KeywordsTableOrderingComposer,
      $$KeywordsTableAnnotationComposer,
      $$KeywordsTableCreateCompanionBuilder,
      $$KeywordsTableUpdateCompanionBuilder,
      (KeywordRow, $$KeywordsTableReferences),
      KeywordRow,
      PrefetchHooks Function({bool keywordSnapshotsRefs, bool rankingsRefs, bool competitorsRefs})
    >;
typedef $$KeywordSnapshotsTableCreateCompanionBuilder = KeywordSnapshotsCompanion Function({
  required String day,
  required int keywordId,
  Value<int?> popularity,
  Value<MetricType?> popularityType,
  Value<int?> difficulty,
  Value<int?> opportunity,
  Value<int> rowid,
});
typedef $$KeywordSnapshotsTableUpdateCompanionBuilder = KeywordSnapshotsCompanion Function({
  Value<String> day,
  Value<int> keywordId,
  Value<int?> popularity,
  Value<MetricType?> popularityType,
  Value<int?> difficulty,
  Value<int?> opportunity,
  Value<int> rowid,
});

final class $$KeywordSnapshotsTableReferences
    extends BaseReferences<_$KestrelDatabase, $KeywordSnapshotsTable, KeywordSnapshotRow> {
  $$KeywordSnapshotsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $KeywordsTable _keywordIdTable(_$KestrelDatabase db) =>
      db.keywords.createAlias('keyword_snapshots__keyword_id__keywords__id');

  $$KeywordsTableProcessedTableManager get keywordId {
    final $_column = $_itemColumn<int>('keyword_id')!;

    final manager = $$KeywordsTableTableManager($_db, $_db.keywords).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_keywordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$KeywordSnapshotsTableFilterComposer extends Composer<_$KestrelDatabase, $KeywordSnapshotsTable> {
  $$KeywordSnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get popularity =>
      $composableBuilder(column: $table.popularity, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<MetricType?, MetricType, String> get popularityType =>
      $composableBuilder(column: $table.popularityType, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get difficulty =>
      $composableBuilder(column: $table.difficulty, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get opportunity =>
      $composableBuilder(column: $table.opportunity, builder: (column) => ColumnFilters(column));

  $$KeywordsTableFilterComposer get keywordId {
    final $$KeywordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.keywordId,
      referencedTable: $db.keywords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$KeywordsTableFilterComposer(
            $db: $db,
            $table: $db.keywords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KeywordSnapshotsTableOrderingComposer extends Composer<_$KestrelDatabase, $KeywordSnapshotsTable> {
  $$KeywordSnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get popularity =>
      $composableBuilder(column: $table.popularity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get popularityType =>
      $composableBuilder(column: $table.popularityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get difficulty =>
      $composableBuilder(column: $table.difficulty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get opportunity =>
      $composableBuilder(column: $table.opportunity, builder: (column) => ColumnOrderings(column));

  $$KeywordsTableOrderingComposer get keywordId {
    final $$KeywordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.keywordId,
      referencedTable: $db.keywords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$KeywordsTableOrderingComposer(
            $db: $db,
            $table: $db.keywords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KeywordSnapshotsTableAnnotationComposer extends Composer<_$KestrelDatabase, $KeywordSnapshotsTable> {
  $$KeywordSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get popularity => $composableBuilder(column: $table.popularity, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MetricType?, String> get popularityType =>
      $composableBuilder(column: $table.popularityType, builder: (column) => column);

  GeneratedColumn<int> get difficulty => $composableBuilder(column: $table.difficulty, builder: (column) => column);

  GeneratedColumn<int> get opportunity => $composableBuilder(column: $table.opportunity, builder: (column) => column);

  $$KeywordsTableAnnotationComposer get keywordId {
    final $$KeywordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.keywordId,
      referencedTable: $db.keywords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$KeywordsTableAnnotationComposer(
            $db: $db,
            $table: $db.keywords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KeywordSnapshotsTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $KeywordSnapshotsTable,
          KeywordSnapshotRow,
          $$KeywordSnapshotsTableFilterComposer,
          $$KeywordSnapshotsTableOrderingComposer,
          $$KeywordSnapshotsTableAnnotationComposer,
          $$KeywordSnapshotsTableCreateCompanionBuilder,
          $$KeywordSnapshotsTableUpdateCompanionBuilder,
          (KeywordSnapshotRow, $$KeywordSnapshotsTableReferences),
          KeywordSnapshotRow,
          PrefetchHooks Function({bool keywordId})
        > {
  $$KeywordSnapshotsTableTableManager(_$KestrelDatabase db, $KeywordSnapshotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$KeywordSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$KeywordSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$KeywordSnapshotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<int> keywordId = const Value.absent(),
                Value<int?> popularity = const Value.absent(),
                Value<MetricType?> popularityType = const Value.absent(),
                Value<int?> difficulty = const Value.absent(),
                Value<int?> opportunity = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KeywordSnapshotsCompanion(
                day: day,
                keywordId: keywordId,
                popularity: popularity,
                popularityType: popularityType,
                difficulty: difficulty,
                opportunity: opportunity,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required int keywordId,
                Value<int?> popularity = const Value.absent(),
                Value<MetricType?> popularityType = const Value.absent(),
                Value<int?> difficulty = const Value.absent(),
                Value<int?> opportunity = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KeywordSnapshotsCompanion.insert(
                day: day,
                keywordId: keywordId,
                popularity: popularity,
                popularityType: popularityType,
                difficulty: difficulty,
                opportunity: opportunity,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KeywordSnapshotsTable, KeywordSnapshotRow>(table),
                  $$KeywordSnapshotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({keywordId = false}) {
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
                    if (keywordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.keywordId,
                        referencedTable: $$KeywordSnapshotsTableReferences._keywordIdTable(db),
                        referencedColumn: $$KeywordSnapshotsTableReferences._keywordIdTable(db).id,
                      ) as T;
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

typedef $$KeywordSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $KeywordSnapshotsTable,
      KeywordSnapshotRow,
      $$KeywordSnapshotsTableFilterComposer,
      $$KeywordSnapshotsTableOrderingComposer,
      $$KeywordSnapshotsTableAnnotationComposer,
      $$KeywordSnapshotsTableCreateCompanionBuilder,
      $$KeywordSnapshotsTableUpdateCompanionBuilder,
      (KeywordSnapshotRow, $$KeywordSnapshotsTableReferences),
      KeywordSnapshotRow,
      PrefetchHooks Function({bool keywordId})
    >;
typedef $$RankingsTableCreateCompanionBuilder = RankingsCompanion Function({
  required String day,
  required String appId,
  required int keywordId,
  Value<int?> position,
  Value<int?> searchedDepth,
  Value<int> rowid,
});
typedef $$RankingsTableUpdateCompanionBuilder = RankingsCompanion Function({
  Value<String> day,
  Value<String> appId,
  Value<int> keywordId,
  Value<int?> position,
  Value<int?> searchedDepth,
  Value<int> rowid,
});

final class $$RankingsTableReferences extends BaseReferences<_$KestrelDatabase, $RankingsTable, RankingRow> {
  $$RankingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AppsTable _appIdTable(_$KestrelDatabase db) => db.apps.createAlias('rankings__app_id__apps__id');

  $$AppsTableProcessedTableManager get appId {
    final $_column = $_itemColumn<String>('app_id')!;

    final manager = $$AppsTableTableManager($_db, $_db.apps).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_appIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $KeywordsTable _keywordIdTable(_$KestrelDatabase db) =>
      db.keywords.createAlias('rankings__keyword_id__keywords__id');

  $$KeywordsTableProcessedTableManager get keywordId {
    final $_column = $_itemColumn<int>('keyword_id')!;

    final manager = $$KeywordsTableTableManager($_db, $_db.keywords).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_keywordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$RankingsTableFilterComposer extends Composer<_$KestrelDatabase, $RankingsTable> {
  $$RankingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get searchedDepth =>
      $composableBuilder(column: $table.searchedDepth, builder: (column) => ColumnFilters(column));

  $$AppsTableFilterComposer get appId {
    final $$AppsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.appId,
      referencedTable: $db.apps,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AppsTableFilterComposer(
            $db: $db,
            $table: $db.apps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$KeywordsTableFilterComposer get keywordId {
    final $$KeywordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.keywordId,
      referencedTable: $db.keywords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$KeywordsTableFilterComposer(
            $db: $db,
            $table: $db.keywords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RankingsTableOrderingComposer extends Composer<_$KestrelDatabase, $RankingsTable> {
  $$RankingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get searchedDepth =>
      $composableBuilder(column: $table.searchedDepth, builder: (column) => ColumnOrderings(column));

  $$AppsTableOrderingComposer get appId {
    final $$AppsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.appId,
      referencedTable: $db.apps,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AppsTableOrderingComposer(
            $db: $db,
            $table: $db.apps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$KeywordsTableOrderingComposer get keywordId {
    final $$KeywordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.keywordId,
      referencedTable: $db.keywords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$KeywordsTableOrderingComposer(
            $db: $db,
            $table: $db.keywords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RankingsTableAnnotationComposer extends Composer<_$KestrelDatabase, $RankingsTable> {
  $$RankingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get position => $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get searchedDepth =>
      $composableBuilder(column: $table.searchedDepth, builder: (column) => column);

  $$AppsTableAnnotationComposer get appId {
    final $$AppsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.appId,
      referencedTable: $db.apps,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AppsTableAnnotationComposer(
            $db: $db,
            $table: $db.apps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$KeywordsTableAnnotationComposer get keywordId {
    final $$KeywordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.keywordId,
      referencedTable: $db.keywords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$KeywordsTableAnnotationComposer(
            $db: $db,
            $table: $db.keywords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RankingsTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $RankingsTable,
          RankingRow,
          $$RankingsTableFilterComposer,
          $$RankingsTableOrderingComposer,
          $$RankingsTableAnnotationComposer,
          $$RankingsTableCreateCompanionBuilder,
          $$RankingsTableUpdateCompanionBuilder,
          (RankingRow, $$RankingsTableReferences),
          RankingRow,
          PrefetchHooks Function({bool appId, bool keywordId})
        > {
  $$RankingsTableTableManager(_$KestrelDatabase db, $RankingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RankingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RankingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RankingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> appId = const Value.absent(),
                Value<int> keywordId = const Value.absent(),
                Value<int?> position = const Value.absent(),
                Value<int?> searchedDepth = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RankingsCompanion(
                day: day,
                appId: appId,
                keywordId: keywordId,
                position: position,
                searchedDepth: searchedDepth,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String appId,
                required int keywordId,
                Value<int?> position = const Value.absent(),
                Value<int?> searchedDepth = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RankingsCompanion.insert(
                day: day,
                appId: appId,
                keywordId: keywordId,
                position: position,
                searchedDepth: searchedDepth,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$RankingsTable, RankingRow>(table), $$RankingsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({appId = false, keywordId = false}) {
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
                    if (appId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.appId,
                        referencedTable: $$RankingsTableReferences._appIdTable(db),
                        referencedColumn: $$RankingsTableReferences._appIdTable(db).id,
                      ) as T;
                    }
                    if (keywordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.keywordId,
                        referencedTable: $$RankingsTableReferences._keywordIdTable(db),
                        referencedColumn: $$RankingsTableReferences._keywordIdTable(db).id,
                      ) as T;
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

typedef $$RankingsTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $RankingsTable,
      RankingRow,
      $$RankingsTableFilterComposer,
      $$RankingsTableOrderingComposer,
      $$RankingsTableAnnotationComposer,
      $$RankingsTableCreateCompanionBuilder,
      $$RankingsTableUpdateCompanionBuilder,
      (RankingRow, $$RankingsTableReferences),
      RankingRow,
      PrefetchHooks Function({bool appId, bool keywordId})
    >;
typedef $$CompetitorsTableCreateCompanionBuilder = CompetitorsCompanion Function({
  required String day,
  required int keywordId,
  required int rank,
  required String storeAppId,
  required String title,
  Value<String?> developer,
  Value<int?> ratingsCount,
  Value<double?> rating,
  Value<int> rowid,
});
typedef $$CompetitorsTableUpdateCompanionBuilder = CompetitorsCompanion Function({
  Value<String> day,
  Value<int> keywordId,
  Value<int> rank,
  Value<String> storeAppId,
  Value<String> title,
  Value<String?> developer,
  Value<int?> ratingsCount,
  Value<double?> rating,
  Value<int> rowid,
});

final class $$CompetitorsTableReferences extends BaseReferences<_$KestrelDatabase, $CompetitorsTable, CompetitorRow> {
  $$CompetitorsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $KeywordsTable _keywordIdTable(_$KestrelDatabase db) =>
      db.keywords.createAlias('competitors__keyword_id__keywords__id');

  $$KeywordsTableProcessedTableManager get keywordId {
    final $_column = $_itemColumn<int>('keyword_id')!;

    final manager = $$KeywordsTableTableManager($_db, $_db.keywords).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_keywordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CompetitorsTableFilterComposer extends Composer<_$KestrelDatabase, $CompetitorsTable> {
  $$CompetitorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get rank => $composableBuilder(column: $table.rank, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get storeAppId =>
      $composableBuilder(column: $table.storeAppId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get developer =>
      $composableBuilder(column: $table.developer, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ratingsCount =>
      $composableBuilder(column: $table.ratingsCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => ColumnFilters(column));

  $$KeywordsTableFilterComposer get keywordId {
    final $$KeywordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.keywordId,
      referencedTable: $db.keywords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$KeywordsTableFilterComposer(
            $db: $db,
            $table: $db.keywords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CompetitorsTableOrderingComposer extends Composer<_$KestrelDatabase, $CompetitorsTable> {
  $$CompetitorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get storeAppId =>
      $composableBuilder(column: $table.storeAppId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get developer =>
      $composableBuilder(column: $table.developer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ratingsCount =>
      $composableBuilder(column: $table.ratingsCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => ColumnOrderings(column));

  $$KeywordsTableOrderingComposer get keywordId {
    final $$KeywordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.keywordId,
      referencedTable: $db.keywords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$KeywordsTableOrderingComposer(
            $db: $db,
            $table: $db.keywords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CompetitorsTableAnnotationComposer extends Composer<_$KestrelDatabase, $CompetitorsTable> {
  $$CompetitorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get rank => $composableBuilder(column: $table.rank, builder: (column) => column);

  GeneratedColumn<String> get storeAppId => $composableBuilder(column: $table.storeAppId, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get developer => $composableBuilder(column: $table.developer, builder: (column) => column);

  GeneratedColumn<int> get ratingsCount => $composableBuilder(column: $table.ratingsCount, builder: (column) => column);

  GeneratedColumn<double> get rating => $composableBuilder(column: $table.rating, builder: (column) => column);

  $$KeywordsTableAnnotationComposer get keywordId {
    final $$KeywordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.keywordId,
      referencedTable: $db.keywords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$KeywordsTableAnnotationComposer(
            $db: $db,
            $table: $db.keywords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CompetitorsTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $CompetitorsTable,
          CompetitorRow,
          $$CompetitorsTableFilterComposer,
          $$CompetitorsTableOrderingComposer,
          $$CompetitorsTableAnnotationComposer,
          $$CompetitorsTableCreateCompanionBuilder,
          $$CompetitorsTableUpdateCompanionBuilder,
          (CompetitorRow, $$CompetitorsTableReferences),
          CompetitorRow,
          PrefetchHooks Function({bool keywordId})
        > {
  $$CompetitorsTableTableManager(_$KestrelDatabase db, $CompetitorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CompetitorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CompetitorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CompetitorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<int> keywordId = const Value.absent(),
                Value<int> rank = const Value.absent(),
                Value<String> storeAppId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> developer = const Value.absent(),
                Value<int?> ratingsCount = const Value.absent(),
                Value<double?> rating = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CompetitorsCompanion(
                day: day,
                keywordId: keywordId,
                rank: rank,
                storeAppId: storeAppId,
                title: title,
                developer: developer,
                ratingsCount: ratingsCount,
                rating: rating,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required int keywordId,
                required int rank,
                required String storeAppId,
                required String title,
                Value<String?> developer = const Value.absent(),
                Value<int?> ratingsCount = const Value.absent(),
                Value<double?> rating = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CompetitorsCompanion.insert(
                day: day,
                keywordId: keywordId,
                rank: rank,
                storeAppId: storeAppId,
                title: title,
                developer: developer,
                ratingsCount: ratingsCount,
                rating: rating,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable<$CompetitorsTable, CompetitorRow>(table), $$CompetitorsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({keywordId = false}) {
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
                    if (keywordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.keywordId,
                        referencedTable: $$CompetitorsTableReferences._keywordIdTable(db),
                        referencedColumn: $$CompetitorsTableReferences._keywordIdTable(db).id,
                      ) as T;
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

typedef $$CompetitorsTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $CompetitorsTable,
      CompetitorRow,
      $$CompetitorsTableFilterComposer,
      $$CompetitorsTableOrderingComposer,
      $$CompetitorsTableAnnotationComposer,
      $$CompetitorsTableCreateCompanionBuilder,
      $$CompetitorsTableUpdateCompanionBuilder,
      (CompetitorRow, $$CompetitorsTableReferences),
      CompetitorRow,
      PrefetchHooks Function({bool keywordId})
    >;
typedef $$RawResponsesTableCreateCompanionBuilder = RawResponsesCompanion Function({
  Value<int> id,
  required String source,
  required String requestKey,
  required int statusCode,
  required String body,
  required DateTime fetchedAt,
});
typedef $$RawResponsesTableUpdateCompanionBuilder = RawResponsesCompanion Function({
  Value<int> id,
  Value<String> source,
  Value<String> requestKey,
  Value<int> statusCode,
  Value<String> body,
  Value<DateTime> fetchedAt,
});

class $$RawResponsesTableFilterComposer extends Composer<_$KestrelDatabase, $RawResponsesTable> {
  $$RawResponsesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get requestKey =>
      $composableBuilder(column: $table.requestKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get statusCode =>
      $composableBuilder(column: $table.statusCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$RawResponsesTableOrderingComposer extends Composer<_$KestrelDatabase, $RawResponsesTable> {
  $$RawResponsesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get requestKey =>
      $composableBuilder(column: $table.requestKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get statusCode =>
      $composableBuilder(column: $table.statusCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$RawResponsesTableAnnotationComposer extends Composer<_$KestrelDatabase, $RawResponsesTable> {
  $$RawResponsesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get source => $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get requestKey => $composableBuilder(column: $table.requestKey, builder: (column) => column);

  GeneratedColumn<int> get statusCode => $composableBuilder(column: $table.statusCode, builder: (column) => column);

  GeneratedColumn<String> get body => $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt => $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$RawResponsesTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $RawResponsesTable,
          RawResponseRow,
          $$RawResponsesTableFilterComposer,
          $$RawResponsesTableOrderingComposer,
          $$RawResponsesTableAnnotationComposer,
          $$RawResponsesTableCreateCompanionBuilder,
          $$RawResponsesTableUpdateCompanionBuilder,
          (RawResponseRow, BaseReferences<_$KestrelDatabase, $RawResponsesTable, RawResponseRow>),
          RawResponseRow,
          PrefetchHooks Function()
        > {
  $$RawResponsesTableTableManager(_$KestrelDatabase db, $RawResponsesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RawResponsesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RawResponsesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RawResponsesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> requestKey = const Value.absent(),
                Value<int> statusCode = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
              }) => RawResponsesCompanion(
                id: id,
                source: source,
                requestKey: requestKey,
                statusCode: statusCode,
                body: body,
                fetchedAt: fetchedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String source,
                required String requestKey,
                required int statusCode,
                required String body,
                required DateTime fetchedAt,
              }) => RawResponsesCompanion.insert(
                id: id,
                source: source,
                requestKey: requestKey,
                statusCode: statusCode,
                body: body,
                fetchedAt: fetchedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RawResponsesTable, RawResponseRow>(table),
                  BaseReferences<_$KestrelDatabase, $RawResponsesTable, RawResponseRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RawResponsesTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $RawResponsesTable,
      RawResponseRow,
      $$RawResponsesTableFilterComposer,
      $$RawResponsesTableOrderingComposer,
      $$RawResponsesTableAnnotationComposer,
      $$RawResponsesTableCreateCompanionBuilder,
      $$RawResponsesTableUpdateCompanionBuilder,
      (RawResponseRow, BaseReferences<_$KestrelDatabase, $RawResponsesTable, RawResponseRow>),
      RawResponseRow,
      PrefetchHooks Function()
    >;
typedef $$KeywordRelevancesTableCreateCompanionBuilder = KeywordRelevancesCompanion Function({
  required String appId,
  required String keyword,
  required Relevance relevance,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$KeywordRelevancesTableUpdateCompanionBuilder = KeywordRelevancesCompanion Function({
  Value<String> appId,
  Value<String> keyword,
  Value<Relevance> relevance,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$KeywordRelevancesTableReferences
    extends BaseReferences<_$KestrelDatabase, $KeywordRelevancesTable, KeywordRelevanceRow> {
  $$KeywordRelevancesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AppsTable _appIdTable(_$KestrelDatabase db) => db.apps.createAlias('keyword_relevances__app_id__apps__id');

  $$AppsTableProcessedTableManager get appId {
    final $_column = $_itemColumn<String>('app_id')!;

    final manager = $$AppsTableTableManager($_db, $_db.apps).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_appIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$KeywordRelevancesTableFilterComposer extends Composer<_$KestrelDatabase, $KeywordRelevancesTable> {
  $$KeywordRelevancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get keyword =>
      $composableBuilder(column: $table.keyword, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Relevance, Relevance, String> get relevance =>
      $composableBuilder(column: $table.relevance, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$AppsTableFilterComposer get appId {
    final $$AppsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.appId,
      referencedTable: $db.apps,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AppsTableFilterComposer(
            $db: $db,
            $table: $db.apps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KeywordRelevancesTableOrderingComposer extends Composer<_$KestrelDatabase, $KeywordRelevancesTable> {
  $$KeywordRelevancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get keyword =>
      $composableBuilder(column: $table.keyword, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get relevance =>
      $composableBuilder(column: $table.relevance, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$AppsTableOrderingComposer get appId {
    final $$AppsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.appId,
      referencedTable: $db.apps,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AppsTableOrderingComposer(
            $db: $db,
            $table: $db.apps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KeywordRelevancesTableAnnotationComposer extends Composer<_$KestrelDatabase, $KeywordRelevancesTable> {
  $$KeywordRelevancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get keyword => $composableBuilder(column: $table.keyword, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Relevance, String> get relevance =>
      $composableBuilder(column: $table.relevance, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$AppsTableAnnotationComposer get appId {
    final $$AppsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.appId,
      referencedTable: $db.apps,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AppsTableAnnotationComposer(
            $db: $db,
            $table: $db.apps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KeywordRelevancesTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $KeywordRelevancesTable,
          KeywordRelevanceRow,
          $$KeywordRelevancesTableFilterComposer,
          $$KeywordRelevancesTableOrderingComposer,
          $$KeywordRelevancesTableAnnotationComposer,
          $$KeywordRelevancesTableCreateCompanionBuilder,
          $$KeywordRelevancesTableUpdateCompanionBuilder,
          (KeywordRelevanceRow, $$KeywordRelevancesTableReferences),
          KeywordRelevanceRow,
          PrefetchHooks Function({bool appId})
        > {
  $$KeywordRelevancesTableTableManager(_$KestrelDatabase db, $KeywordRelevancesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$KeywordRelevancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$KeywordRelevancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$KeywordRelevancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> appId = const Value.absent(),
                Value<String> keyword = const Value.absent(),
                Value<Relevance> relevance = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KeywordRelevancesCompanion(
                appId: appId,
                keyword: keyword,
                relevance: relevance,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String appId,
                required String keyword,
                required Relevance relevance,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => KeywordRelevancesCompanion.insert(
                appId: appId,
                keyword: keyword,
                relevance: relevance,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KeywordRelevancesTable, KeywordRelevanceRow>(table),
                  $$KeywordRelevancesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({appId = false}) {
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
                    if (appId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.appId,
                        referencedTable: $$KeywordRelevancesTableReferences._appIdTable(db),
                        referencedColumn: $$KeywordRelevancesTableReferences._appIdTable(db).id,
                      ) as T;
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

typedef $$KeywordRelevancesTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $KeywordRelevancesTable,
      KeywordRelevanceRow,
      $$KeywordRelevancesTableFilterComposer,
      $$KeywordRelevancesTableOrderingComposer,
      $$KeywordRelevancesTableAnnotationComposer,
      $$KeywordRelevancesTableCreateCompanionBuilder,
      $$KeywordRelevancesTableUpdateCompanionBuilder,
      (KeywordRelevanceRow, $$KeywordRelevancesTableReferences),
      KeywordRelevanceRow,
      PrefetchHooks Function({bool appId})
    >;
typedef $$MetadataChangesTableCreateCompanionBuilder = MetadataChangesCompanion Function({
  Value<int> id,
  required String appId,
  required Channel channel,
  required String day,
  required String note,
  required DateTime createdAt,
});
typedef $$MetadataChangesTableUpdateCompanionBuilder = MetadataChangesCompanion Function({
  Value<int> id,
  Value<String> appId,
  Value<Channel> channel,
  Value<String> day,
  Value<String> note,
  Value<DateTime> createdAt,
});

final class $$MetadataChangesTableReferences
    extends BaseReferences<_$KestrelDatabase, $MetadataChangesTable, MetadataChangeRow> {
  $$MetadataChangesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AppsTable _appIdTable(_$KestrelDatabase db) => db.apps.createAlias('metadata_changes__app_id__apps__id');

  $$AppsTableProcessedTableManager get appId {
    final $_column = $_itemColumn<String>('app_id')!;

    final manager = $$AppsTableTableManager($_db, $_db.apps).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_appIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$MetadataChangesTableFilterComposer extends Composer<_$KestrelDatabase, $MetadataChangesTable> {
  $$MetadataChangesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Channel, Channel, String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$AppsTableFilterComposer get appId {
    final $$AppsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.appId,
      referencedTable: $db.apps,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AppsTableFilterComposer(
            $db: $db,
            $table: $db.apps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MetadataChangesTableOrderingComposer extends Composer<_$KestrelDatabase, $MetadataChangesTable> {
  $$MetadataChangesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$AppsTableOrderingComposer get appId {
    final $$AppsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.appId,
      referencedTable: $db.apps,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AppsTableOrderingComposer(
            $db: $db,
            $table: $db.apps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MetadataChangesTableAnnotationComposer extends Composer<_$KestrelDatabase, $MetadataChangesTable> {
  $$MetadataChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Channel, String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$AppsTableAnnotationComposer get appId {
    final $$AppsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.appId,
      referencedTable: $db.apps,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AppsTableAnnotationComposer(
            $db: $db,
            $table: $db.apps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MetadataChangesTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $MetadataChangesTable,
          MetadataChangeRow,
          $$MetadataChangesTableFilterComposer,
          $$MetadataChangesTableOrderingComposer,
          $$MetadataChangesTableAnnotationComposer,
          $$MetadataChangesTableCreateCompanionBuilder,
          $$MetadataChangesTableUpdateCompanionBuilder,
          (MetadataChangeRow, $$MetadataChangesTableReferences),
          MetadataChangeRow,
          PrefetchHooks Function({bool appId})
        > {
  $$MetadataChangesTableTableManager(_$KestrelDatabase db, $MetadataChangesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$MetadataChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$MetadataChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$MetadataChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> appId = const Value.absent(),
                Value<Channel> channel = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MetadataChangesCompanion(
                id: id,
                appId: appId,
                channel: channel,
                day: day,
                note: note,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String appId,
                required Channel channel,
                required String day,
                required String note,
                required DateTime createdAt,
              }) => MetadataChangesCompanion.insert(
                id: id,
                appId: appId,
                channel: channel,
                day: day,
                note: note,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MetadataChangesTable, MetadataChangeRow>(table),
                  $$MetadataChangesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({appId = false}) {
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
                    if (appId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.appId,
                        referencedTable: $$MetadataChangesTableReferences._appIdTable(db),
                        referencedColumn: $$MetadataChangesTableReferences._appIdTable(db).id,
                      ) as T;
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

typedef $$MetadataChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $MetadataChangesTable,
      MetadataChangeRow,
      $$MetadataChangesTableFilterComposer,
      $$MetadataChangesTableOrderingComposer,
      $$MetadataChangesTableAnnotationComposer,
      $$MetadataChangesTableCreateCompanionBuilder,
      $$MetadataChangesTableUpdateCompanionBuilder,
      (MetadataChangeRow, $$MetadataChangesTableReferences),
      MetadataChangeRow,
      PrefetchHooks Function({bool appId})
    >;

class $KestrelDatabaseManager {
  final _$KestrelDatabase _db;
  $KestrelDatabaseManager(this._db);
  $$AppsTableTableManager get apps => $$AppsTableTableManager(_db, _db.apps);
  $$KeywordsTableTableManager get keywords => $$KeywordsTableTableManager(_db, _db.keywords);
  $$KeywordSnapshotsTableTableManager get keywordSnapshots =>
      $$KeywordSnapshotsTableTableManager(_db, _db.keywordSnapshots);
  $$RankingsTableTableManager get rankings => $$RankingsTableTableManager(_db, _db.rankings);
  $$CompetitorsTableTableManager get competitors => $$CompetitorsTableTableManager(_db, _db.competitors);
  $$RawResponsesTableTableManager get rawResponses => $$RawResponsesTableTableManager(_db, _db.rawResponses);
  $$KeywordRelevancesTableTableManager get keywordRelevances =>
      $$KeywordRelevancesTableTableManager(_db, _db.keywordRelevances);
  $$MetadataChangesTableTableManager get metadataChanges =>
      $$MetadataChangesTableTableManager(_db, _db.metadataChanges);
}
