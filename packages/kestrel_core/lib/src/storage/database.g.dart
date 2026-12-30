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
  static const VerificationMeta _estimatedPopularityMeta = const VerificationMeta('estimatedPopularity');
  @override
  late final GeneratedColumn<int> estimatedPopularity = GeneratedColumn<int>(
    'estimated_popularity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _searchVolumeMeta = const VerificationMeta('searchVolume');
  @override
  late final GeneratedColumn<int> searchVolume = GeneratedColumn<int>(
    'search_volume',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    day,
    keywordId,
    popularity,
    popularityType,
    difficulty,
    opportunity,
    estimatedPopularity,
    searchVolume,
  ];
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
    if (data.containsKey('estimated_popularity')) {
      context.handle(
        _estimatedPopularityMeta,
        estimatedPopularity.isAcceptableOrUnknown(data['estimated_popularity']!, _estimatedPopularityMeta),
      );
    }
    if (data.containsKey('search_volume')) {
      context.handle(_searchVolumeMeta, searchVolume.isAcceptableOrUnknown(data['search_volume']!, _searchVolumeMeta));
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
      estimatedPopularity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_popularity'],
      ),
      searchVolume: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}search_volume']),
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

  /// Kestrel's autocomplete estimate, kept when [popularity] is official so
  /// the estimate can be calibrated against it. Added in v7.
  final int? estimatedPopularity;

  /// Google Ads Keyword Planner average monthly searches. Added in v7.
  final int? searchVolume;
  const KeywordSnapshotRow({
    required this.day,
    required this.keywordId,
    this.popularity,
    this.popularityType,
    this.difficulty,
    this.opportunity,
    this.estimatedPopularity,
    this.searchVolume,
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
    if (!nullToAbsent || estimatedPopularity != null) {
      map['estimated_popularity'] = Variable<int>(estimatedPopularity);
    }
    if (!nullToAbsent || searchVolume != null) {
      map['search_volume'] = Variable<int>(searchVolume);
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
      estimatedPopularity: estimatedPopularity == null && nullToAbsent
          ? const Value.absent()
          : Value(estimatedPopularity),
      searchVolume: searchVolume == null && nullToAbsent ? const Value.absent() : Value(searchVolume),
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
      estimatedPopularity: serializer.fromJson<int?>(json['estimatedPopularity']),
      searchVolume: serializer.fromJson<int?>(json['searchVolume']),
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
      'estimatedPopularity': serializer.toJson<int?>(estimatedPopularity),
      'searchVolume': serializer.toJson<int?>(searchVolume),
    };
  }

  KeywordSnapshotRow copyWith({
    String? day,
    int? keywordId,
    Value<int?> popularity = const Value.absent(),
    Value<MetricType?> popularityType = const Value.absent(),
    Value<int?> difficulty = const Value.absent(),
    Value<int?> opportunity = const Value.absent(),
    Value<int?> estimatedPopularity = const Value.absent(),
    Value<int?> searchVolume = const Value.absent(),
  }) => KeywordSnapshotRow(
    day: day ?? this.day,
    keywordId: keywordId ?? this.keywordId,
    popularity: popularity.present ? popularity.value : this.popularity,
    popularityType: popularityType.present ? popularityType.value : this.popularityType,
    difficulty: difficulty.present ? difficulty.value : this.difficulty,
    opportunity: opportunity.present ? opportunity.value : this.opportunity,
    estimatedPopularity: estimatedPopularity.present ? estimatedPopularity.value : this.estimatedPopularity,
    searchVolume: searchVolume.present ? searchVolume.value : this.searchVolume,
  );
  KeywordSnapshotRow copyWithCompanion(KeywordSnapshotsCompanion data) {
    return KeywordSnapshotRow(
      day: data.day.present ? data.day.value : this.day,
      keywordId: data.keywordId.present ? data.keywordId.value : this.keywordId,
      popularity: data.popularity.present ? data.popularity.value : this.popularity,
      popularityType: data.popularityType.present ? data.popularityType.value : this.popularityType,
      difficulty: data.difficulty.present ? data.difficulty.value : this.difficulty,
      opportunity: data.opportunity.present ? data.opportunity.value : this.opportunity,
      estimatedPopularity: data.estimatedPopularity.present ? data.estimatedPopularity.value : this.estimatedPopularity,
      searchVolume: data.searchVolume.present ? data.searchVolume.value : this.searchVolume,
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
          ..write('opportunity: $opportunity, ')
          ..write('estimatedPopularity: $estimatedPopularity, ')
          ..write('searchVolume: $searchVolume')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    day,
    keywordId,
    popularity,
    popularityType,
    difficulty,
    opportunity,
    estimatedPopularity,
    searchVolume,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeywordSnapshotRow &&
          other.day == this.day &&
          other.keywordId == this.keywordId &&
          other.popularity == this.popularity &&
          other.popularityType == this.popularityType &&
          other.difficulty == this.difficulty &&
          other.opportunity == this.opportunity &&
          other.estimatedPopularity == this.estimatedPopularity &&
          other.searchVolume == this.searchVolume);
}

class KeywordSnapshotsCompanion extends UpdateCompanion<KeywordSnapshotRow> {
  final Value<String> day;
  final Value<int> keywordId;
  final Value<int?> popularity;
  final Value<MetricType?> popularityType;
  final Value<int?> difficulty;
  final Value<int?> opportunity;
  final Value<int?> estimatedPopularity;
  final Value<int?> searchVolume;
  final Value<int> rowid;
  const KeywordSnapshotsCompanion({
    this.day = const Value.absent(),
    this.keywordId = const Value.absent(),
    this.popularity = const Value.absent(),
    this.popularityType = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.opportunity = const Value.absent(),
    this.estimatedPopularity = const Value.absent(),
    this.searchVolume = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KeywordSnapshotsCompanion.insert({
    required String day,
    required int keywordId,
    this.popularity = const Value.absent(),
    this.popularityType = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.opportunity = const Value.absent(),
    this.estimatedPopularity = const Value.absent(),
    this.searchVolume = const Value.absent(),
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
    Expression<int>? estimatedPopularity,
    Expression<int>? searchVolume,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (keywordId != null) 'keyword_id': keywordId,
      if (popularity != null) 'popularity': popularity,
      if (popularityType != null) 'popularity_type': popularityType,
      if (difficulty != null) 'difficulty': difficulty,
      if (opportunity != null) 'opportunity': opportunity,
      if (estimatedPopularity != null) 'estimated_popularity': estimatedPopularity,
      if (searchVolume != null) 'search_volume': searchVolume,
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
    Value<int?>? estimatedPopularity,
    Value<int?>? searchVolume,
    Value<int>? rowid,
  }) {
    return KeywordSnapshotsCompanion(
      day: day ?? this.day,
      keywordId: keywordId ?? this.keywordId,
      popularity: popularity ?? this.popularity,
      popularityType: popularityType ?? this.popularityType,
      difficulty: difficulty ?? this.difficulty,
      opportunity: opportunity ?? this.opportunity,
      estimatedPopularity: estimatedPopularity ?? this.estimatedPopularity,
      searchVolume: searchVolume ?? this.searchVolume,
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
    if (estimatedPopularity.present) {
      map['estimated_popularity'] = Variable<int>(estimatedPopularity.value);
    }
    if (searchVolume.present) {
      map['search_volume'] = Variable<int>(searchVolume.value);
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
          ..write('estimatedPopularity: $estimatedPopularity, ')
          ..write('searchVolume: $searchVolume, ')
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

class $StoreMetricsTable extends StoreMetrics with TableInfo<$StoreMetricsTable, StoreMetricRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoreMetricsTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<Channel, String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Channel>($StoreMetricsTable.$converterchannel);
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
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _impressionsMeta = const VerificationMeta('impressions');
  @override
  late final GeneratedColumn<int> impressions = GeneratedColumn<int>(
    'impressions',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageViewsMeta = const VerificationMeta('pageViews');
  @override
  late final GeneratedColumn<int> pageViews = GeneratedColumn<int>(
    'page_views',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _downloadsMeta = const VerificationMeta('downloads');
  @override
  late final GeneratedColumn<int> downloads = GeneratedColumn<int>(
    'downloads',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _installsMeta = const VerificationMeta('installs');
  @override
  late final GeneratedColumn<int> installs = GeneratedColumn<int>(
    'installs',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    day,
    appId,
    channel,
    country,
    source,
    impressions,
    pageViews,
    downloads,
    installs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'store_metrics';
  @override
  VerificationContext validateIntegrity(Insertable<StoreMetricRow> instance, {bool isInserting = false}) {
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
    if (data.containsKey('country')) {
      context.handle(_countryMeta, country.isAcceptableOrUnknown(data['country']!, _countryMeta));
    } else if (isInserting) {
      context.missing(_countryMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    if (data.containsKey('impressions')) {
      context.handle(_impressionsMeta, impressions.isAcceptableOrUnknown(data['impressions']!, _impressionsMeta));
    }
    if (data.containsKey('page_views')) {
      context.handle(_pageViewsMeta, pageViews.isAcceptableOrUnknown(data['page_views']!, _pageViewsMeta));
    }
    if (data.containsKey('downloads')) {
      context.handle(_downloadsMeta, downloads.isAcceptableOrUnknown(data['downloads']!, _downloadsMeta));
    }
    if (data.containsKey('installs')) {
      context.handle(_installsMeta, installs.isAcceptableOrUnknown(data['installs']!, _installsMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {appId, channel, day, country, source};
  @override
  StoreMetricRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoreMetricRow(
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      appId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_id'])!,
      channel: $StoreMetricsTable.$converterchannel.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}channel'])!,
      ),
      country: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}country'])!,
      source: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      impressions: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}impressions']),
      pageViews: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}page_views']),
      downloads: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}downloads']),
      installs: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}installs']),
    );
  }

  @override
  $StoreMetricsTable createAlias(String alias) {
    return $StoreMetricsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Channel, String, String> $converterchannel = const EnumNameConverter<Channel>(
    Channel.values,
  );
}

class StoreMetricRow extends DataClass implements Insertable<StoreMetricRow> {
  final String day;
  final String appId;
  final Channel channel;
  final String country;
  final String source;
  final int? impressions;
  final int? pageViews;
  final int? downloads;

  /// Every new install, store listing or not. Google Play only.
  final int? installs;
  const StoreMetricRow({
    required this.day,
    required this.appId,
    required this.channel,
    required this.country,
    required this.source,
    this.impressions,
    this.pageViews,
    this.downloads,
    this.installs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['app_id'] = Variable<String>(appId);
    {
      map['channel'] = Variable<String>($StoreMetricsTable.$converterchannel.toSql(channel));
    }
    map['country'] = Variable<String>(country);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || impressions != null) {
      map['impressions'] = Variable<int>(impressions);
    }
    if (!nullToAbsent || pageViews != null) {
      map['page_views'] = Variable<int>(pageViews);
    }
    if (!nullToAbsent || downloads != null) {
      map['downloads'] = Variable<int>(downloads);
    }
    if (!nullToAbsent || installs != null) {
      map['installs'] = Variable<int>(installs);
    }
    return map;
  }

  StoreMetricsCompanion toCompanion(bool nullToAbsent) {
    return StoreMetricsCompanion(
      day: Value(day),
      appId: Value(appId),
      channel: Value(channel),
      country: Value(country),
      source: Value(source),
      impressions: impressions == null && nullToAbsent ? const Value.absent() : Value(impressions),
      pageViews: pageViews == null && nullToAbsent ? const Value.absent() : Value(pageViews),
      downloads: downloads == null && nullToAbsent ? const Value.absent() : Value(downloads),
      installs: installs == null && nullToAbsent ? const Value.absent() : Value(installs),
    );
  }

  factory StoreMetricRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoreMetricRow(
      day: serializer.fromJson<String>(json['day']),
      appId: serializer.fromJson<String>(json['appId']),
      channel: $StoreMetricsTable.$converterchannel.fromJson(serializer.fromJson<String>(json['channel'])),
      country: serializer.fromJson<String>(json['country']),
      source: serializer.fromJson<String>(json['source']),
      impressions: serializer.fromJson<int?>(json['impressions']),
      pageViews: serializer.fromJson<int?>(json['pageViews']),
      downloads: serializer.fromJson<int?>(json['downloads']),
      installs: serializer.fromJson<int?>(json['installs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'appId': serializer.toJson<String>(appId),
      'channel': serializer.toJson<String>($StoreMetricsTable.$converterchannel.toJson(channel)),
      'country': serializer.toJson<String>(country),
      'source': serializer.toJson<String>(source),
      'impressions': serializer.toJson<int?>(impressions),
      'pageViews': serializer.toJson<int?>(pageViews),
      'downloads': serializer.toJson<int?>(downloads),
      'installs': serializer.toJson<int?>(installs),
    };
  }

  StoreMetricRow copyWith({
    String? day,
    String? appId,
    Channel? channel,
    String? country,
    String? source,
    Value<int?> impressions = const Value.absent(),
    Value<int?> pageViews = const Value.absent(),
    Value<int?> downloads = const Value.absent(),
    Value<int?> installs = const Value.absent(),
  }) => StoreMetricRow(
    day: day ?? this.day,
    appId: appId ?? this.appId,
    channel: channel ?? this.channel,
    country: country ?? this.country,
    source: source ?? this.source,
    impressions: impressions.present ? impressions.value : this.impressions,
    pageViews: pageViews.present ? pageViews.value : this.pageViews,
    downloads: downloads.present ? downloads.value : this.downloads,
    installs: installs.present ? installs.value : this.installs,
  );
  StoreMetricRow copyWithCompanion(StoreMetricsCompanion data) {
    return StoreMetricRow(
      day: data.day.present ? data.day.value : this.day,
      appId: data.appId.present ? data.appId.value : this.appId,
      channel: data.channel.present ? data.channel.value : this.channel,
      country: data.country.present ? data.country.value : this.country,
      source: data.source.present ? data.source.value : this.source,
      impressions: data.impressions.present ? data.impressions.value : this.impressions,
      pageViews: data.pageViews.present ? data.pageViews.value : this.pageViews,
      downloads: data.downloads.present ? data.downloads.value : this.downloads,
      installs: data.installs.present ? data.installs.value : this.installs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoreMetricRow(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('channel: $channel, ')
          ..write('country: $country, ')
          ..write('source: $source, ')
          ..write('impressions: $impressions, ')
          ..write('pageViews: $pageViews, ')
          ..write('downloads: $downloads, ')
          ..write('installs: $installs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, appId, channel, country, source, impressions, pageViews, downloads, installs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoreMetricRow &&
          other.day == this.day &&
          other.appId == this.appId &&
          other.channel == this.channel &&
          other.country == this.country &&
          other.source == this.source &&
          other.impressions == this.impressions &&
          other.pageViews == this.pageViews &&
          other.downloads == this.downloads &&
          other.installs == this.installs);
}

class StoreMetricsCompanion extends UpdateCompanion<StoreMetricRow> {
  final Value<String> day;
  final Value<String> appId;
  final Value<Channel> channel;
  final Value<String> country;
  final Value<String> source;
  final Value<int?> impressions;
  final Value<int?> pageViews;
  final Value<int?> downloads;
  final Value<int?> installs;
  final Value<int> rowid;
  const StoreMetricsCompanion({
    this.day = const Value.absent(),
    this.appId = const Value.absent(),
    this.channel = const Value.absent(),
    this.country = const Value.absent(),
    this.source = const Value.absent(),
    this.impressions = const Value.absent(),
    this.pageViews = const Value.absent(),
    this.downloads = const Value.absent(),
    this.installs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoreMetricsCompanion.insert({
    required String day,
    required String appId,
    required Channel channel,
    required String country,
    this.source = const Value.absent(),
    this.impressions = const Value.absent(),
    this.pageViews = const Value.absent(),
    this.downloads = const Value.absent(),
    this.installs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       appId = Value(appId),
       channel = Value(channel),
       country = Value(country);
  static Insertable<StoreMetricRow> custom({
    Expression<String>? day,
    Expression<String>? appId,
    Expression<String>? channel,
    Expression<String>? country,
    Expression<String>? source,
    Expression<int>? impressions,
    Expression<int>? pageViews,
    Expression<int>? downloads,
    Expression<int>? installs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (appId != null) 'app_id': appId,
      if (channel != null) 'channel': channel,
      if (country != null) 'country': country,
      if (source != null) 'source': source,
      if (impressions != null) 'impressions': impressions,
      if (pageViews != null) 'page_views': pageViews,
      if (downloads != null) 'downloads': downloads,
      if (installs != null) 'installs': installs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoreMetricsCompanion copyWith({
    Value<String>? day,
    Value<String>? appId,
    Value<Channel>? channel,
    Value<String>? country,
    Value<String>? source,
    Value<int?>? impressions,
    Value<int?>? pageViews,
    Value<int?>? downloads,
    Value<int?>? installs,
    Value<int>? rowid,
  }) {
    return StoreMetricsCompanion(
      day: day ?? this.day,
      appId: appId ?? this.appId,
      channel: channel ?? this.channel,
      country: country ?? this.country,
      source: source ?? this.source,
      impressions: impressions ?? this.impressions,
      pageViews: pageViews ?? this.pageViews,
      downloads: downloads ?? this.downloads,
      installs: installs ?? this.installs,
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
    if (channel.present) {
      map['channel'] = Variable<String>($StoreMetricsTable.$converterchannel.toSql(channel.value));
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (impressions.present) {
      map['impressions'] = Variable<int>(impressions.value);
    }
    if (pageViews.present) {
      map['page_views'] = Variable<int>(pageViews.value);
    }
    if (downloads.present) {
      map['downloads'] = Variable<int>(downloads.value);
    }
    if (installs.present) {
      map['installs'] = Variable<int>(installs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoreMetricsCompanion(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('channel: $channel, ')
          ..write('country: $country, ')
          ..write('source: $source, ')
          ..write('impressions: $impressions, ')
          ..write('pageViews: $pageViews, ')
          ..write('downloads: $downloads, ')
          ..write('installs: $installs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RevenuesTable extends Revenues with TableInfo<$RevenuesTable, RevenueRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RevenuesTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<Channel, String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Channel>($RevenuesTable.$converterchannel);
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
  late final GeneratedColumnWithTypeConverter<RevenueKind, String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<RevenueKind>($RevenuesTable.$converterkind);
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 3, maxTextLength: 3),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumn<int> units = GeneratedColumn<int>(
    'units',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _grossMicrosMeta = const VerificationMeta('grossMicros');
  @override
  late final GeneratedColumn<int> grossMicros = GeneratedColumn<int>(
    'gross_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proceedsMicrosMeta = const VerificationMeta('proceedsMicros');
  @override
  late final GeneratedColumn<int> proceedsMicros = GeneratedColumn<int>(
    'proceeds_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proceedsCurrencyMeta = const VerificationMeta('proceedsCurrency');
  @override
  late final GeneratedColumn<String> proceedsCurrency = GeneratedColumn<String>(
    'proceeds_currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MetricType?, String> proceedsType = GeneratedColumn<String>(
    'proceeds_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<MetricType?>($RevenuesTable.$converterproceedsTypen);
  static const VerificationMeta _reportCurrencyMeta = const VerificationMeta('reportCurrency');
  @override
  late final GeneratedColumn<String> reportCurrency = GeneratedColumn<String>(
    'report_currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _grossConvertedMicrosMeta = const VerificationMeta('grossConvertedMicros');
  @override
  late final GeneratedColumn<int> grossConvertedMicros = GeneratedColumn<int>(
    'gross_converted_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proceedsConvertedMicrosMeta = const VerificationMeta('proceedsConvertedMicros');
  @override
  late final GeneratedColumn<int> proceedsConvertedMicros = GeneratedColumn<int>(
    'proceeds_converted_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    day,
    appId,
    channel,
    country,
    kind,
    currency,
    units,
    grossMicros,
    proceedsMicros,
    proceedsCurrency,
    proceedsType,
    reportCurrency,
    grossConvertedMicros,
    proceedsConvertedMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'revenues';
  @override
  VerificationContext validateIntegrity(Insertable<RevenueRow> instance, {bool isInserting = false}) {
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
    if (data.containsKey('country')) {
      context.handle(_countryMeta, country.isAcceptableOrUnknown(data['country']!, _countryMeta));
    } else if (isInserting) {
      context.missing(_countryMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta, currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('units')) {
      context.handle(_unitsMeta, units.isAcceptableOrUnknown(data['units']!, _unitsMeta));
    }
    if (data.containsKey('gross_micros')) {
      context.handle(_grossMicrosMeta, grossMicros.isAcceptableOrUnknown(data['gross_micros']!, _grossMicrosMeta));
    } else if (isInserting) {
      context.missing(_grossMicrosMeta);
    }
    if (data.containsKey('proceeds_micros')) {
      context.handle(
        _proceedsMicrosMeta,
        proceedsMicros.isAcceptableOrUnknown(data['proceeds_micros']!, _proceedsMicrosMeta),
      );
    }
    if (data.containsKey('proceeds_currency')) {
      context.handle(
        _proceedsCurrencyMeta,
        proceedsCurrency.isAcceptableOrUnknown(data['proceeds_currency']!, _proceedsCurrencyMeta),
      );
    }
    if (data.containsKey('report_currency')) {
      context.handle(
        _reportCurrencyMeta,
        reportCurrency.isAcceptableOrUnknown(data['report_currency']!, _reportCurrencyMeta),
      );
    }
    if (data.containsKey('gross_converted_micros')) {
      context.handle(
        _grossConvertedMicrosMeta,
        grossConvertedMicros.isAcceptableOrUnknown(data['gross_converted_micros']!, _grossConvertedMicrosMeta),
      );
    }
    if (data.containsKey('proceeds_converted_micros')) {
      context.handle(
        _proceedsConvertedMicrosMeta,
        proceedsConvertedMicros.isAcceptableOrUnknown(data['proceeds_converted_micros']!, _proceedsConvertedMicrosMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {appId, channel, day, country, kind, currency};
  @override
  RevenueRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RevenueRow(
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      appId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_id'])!,
      channel: $RevenuesTable.$converterchannel.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}channel'])!,
      ),
      country: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}country'])!,
      kind: $RevenuesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      ),
      currency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      units: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}units'])!,
      grossMicros: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}gross_micros'])!,
      proceedsMicros: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}proceeds_micros']),
      proceedsCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proceeds_currency'],
      ),
      proceedsType: $RevenuesTable.$converterproceedsTypen.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}proceeds_type']),
      ),
      reportCurrency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}report_currency']),
      grossConvertedMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gross_converted_micros'],
      ),
      proceedsConvertedMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}proceeds_converted_micros'],
      ),
    );
  }

  @override
  $RevenuesTable createAlias(String alias) {
    return $RevenuesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Channel, String, String> $converterchannel = const EnumNameConverter<Channel>(
    Channel.values,
  );
  static JsonTypeConverter2<RevenueKind, String, String> $converterkind = const EnumNameConverter<RevenueKind>(
    RevenueKind.values,
  );
  static JsonTypeConverter2<MetricType, String, String> $converterproceedsType = const EnumNameConverter<MetricType>(
    MetricType.values,
  );
  static JsonTypeConverter2<MetricType?, String?, String?> $converterproceedsTypen = JsonTypeConverter2.asNullable(
    $converterproceedsType,
  );
}

class RevenueRow extends DataClass implements Insertable<RevenueRow> {
  final String day;
  final String appId;
  final Channel channel;
  final String country;
  final RevenueKind kind;

  /// Currency the customer paid in.
  final String currency;
  final int units;

  /// What customers paid, in [currency].
  final int grossMicros;

  /// What the developer receives after store fees, in [proceedsCurrency].
  final int? proceedsMicros;
  final String? proceedsCurrency;

  /// Whether [proceedsMicros] is the store's figure or an estimate.
  final MetricType? proceedsType;
  final String? reportCurrency;
  final int? grossConvertedMicros;
  final int? proceedsConvertedMicros;
  const RevenueRow({
    required this.day,
    required this.appId,
    required this.channel,
    required this.country,
    required this.kind,
    required this.currency,
    required this.units,
    required this.grossMicros,
    this.proceedsMicros,
    this.proceedsCurrency,
    this.proceedsType,
    this.reportCurrency,
    this.grossConvertedMicros,
    this.proceedsConvertedMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['app_id'] = Variable<String>(appId);
    {
      map['channel'] = Variable<String>($RevenuesTable.$converterchannel.toSql(channel));
    }
    map['country'] = Variable<String>(country);
    {
      map['kind'] = Variable<String>($RevenuesTable.$converterkind.toSql(kind));
    }
    map['currency'] = Variable<String>(currency);
    map['units'] = Variable<int>(units);
    map['gross_micros'] = Variable<int>(grossMicros);
    if (!nullToAbsent || proceedsMicros != null) {
      map['proceeds_micros'] = Variable<int>(proceedsMicros);
    }
    if (!nullToAbsent || proceedsCurrency != null) {
      map['proceeds_currency'] = Variable<String>(proceedsCurrency);
    }
    if (!nullToAbsent || proceedsType != null) {
      map['proceeds_type'] = Variable<String>($RevenuesTable.$converterproceedsTypen.toSql(proceedsType));
    }
    if (!nullToAbsent || reportCurrency != null) {
      map['report_currency'] = Variable<String>(reportCurrency);
    }
    if (!nullToAbsent || grossConvertedMicros != null) {
      map['gross_converted_micros'] = Variable<int>(grossConvertedMicros);
    }
    if (!nullToAbsent || proceedsConvertedMicros != null) {
      map['proceeds_converted_micros'] = Variable<int>(proceedsConvertedMicros);
    }
    return map;
  }

  RevenuesCompanion toCompanion(bool nullToAbsent) {
    return RevenuesCompanion(
      day: Value(day),
      appId: Value(appId),
      channel: Value(channel),
      country: Value(country),
      kind: Value(kind),
      currency: Value(currency),
      units: Value(units),
      grossMicros: Value(grossMicros),
      proceedsMicros: proceedsMicros == null && nullToAbsent ? const Value.absent() : Value(proceedsMicros),
      proceedsCurrency: proceedsCurrency == null && nullToAbsent ? const Value.absent() : Value(proceedsCurrency),
      proceedsType: proceedsType == null && nullToAbsent ? const Value.absent() : Value(proceedsType),
      reportCurrency: reportCurrency == null && nullToAbsent ? const Value.absent() : Value(reportCurrency),
      grossConvertedMicros: grossConvertedMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(grossConvertedMicros),
      proceedsConvertedMicros: proceedsConvertedMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(proceedsConvertedMicros),
    );
  }

  factory RevenueRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RevenueRow(
      day: serializer.fromJson<String>(json['day']),
      appId: serializer.fromJson<String>(json['appId']),
      channel: $RevenuesTable.$converterchannel.fromJson(serializer.fromJson<String>(json['channel'])),
      country: serializer.fromJson<String>(json['country']),
      kind: $RevenuesTable.$converterkind.fromJson(serializer.fromJson<String>(json['kind'])),
      currency: serializer.fromJson<String>(json['currency']),
      units: serializer.fromJson<int>(json['units']),
      grossMicros: serializer.fromJson<int>(json['grossMicros']),
      proceedsMicros: serializer.fromJson<int?>(json['proceedsMicros']),
      proceedsCurrency: serializer.fromJson<String?>(json['proceedsCurrency']),
      proceedsType: $RevenuesTable.$converterproceedsTypen.fromJson(serializer.fromJson<String?>(json['proceedsType'])),
      reportCurrency: serializer.fromJson<String?>(json['reportCurrency']),
      grossConvertedMicros: serializer.fromJson<int?>(json['grossConvertedMicros']),
      proceedsConvertedMicros: serializer.fromJson<int?>(json['proceedsConvertedMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'appId': serializer.toJson<String>(appId),
      'channel': serializer.toJson<String>($RevenuesTable.$converterchannel.toJson(channel)),
      'country': serializer.toJson<String>(country),
      'kind': serializer.toJson<String>($RevenuesTable.$converterkind.toJson(kind)),
      'currency': serializer.toJson<String>(currency),
      'units': serializer.toJson<int>(units),
      'grossMicros': serializer.toJson<int>(grossMicros),
      'proceedsMicros': serializer.toJson<int?>(proceedsMicros),
      'proceedsCurrency': serializer.toJson<String?>(proceedsCurrency),
      'proceedsType': serializer.toJson<String?>($RevenuesTable.$converterproceedsTypen.toJson(proceedsType)),
      'reportCurrency': serializer.toJson<String?>(reportCurrency),
      'grossConvertedMicros': serializer.toJson<int?>(grossConvertedMicros),
      'proceedsConvertedMicros': serializer.toJson<int?>(proceedsConvertedMicros),
    };
  }

  RevenueRow copyWith({
    String? day,
    String? appId,
    Channel? channel,
    String? country,
    RevenueKind? kind,
    String? currency,
    int? units,
    int? grossMicros,
    Value<int?> proceedsMicros = const Value.absent(),
    Value<String?> proceedsCurrency = const Value.absent(),
    Value<MetricType?> proceedsType = const Value.absent(),
    Value<String?> reportCurrency = const Value.absent(),
    Value<int?> grossConvertedMicros = const Value.absent(),
    Value<int?> proceedsConvertedMicros = const Value.absent(),
  }) => RevenueRow(
    day: day ?? this.day,
    appId: appId ?? this.appId,
    channel: channel ?? this.channel,
    country: country ?? this.country,
    kind: kind ?? this.kind,
    currency: currency ?? this.currency,
    units: units ?? this.units,
    grossMicros: grossMicros ?? this.grossMicros,
    proceedsMicros: proceedsMicros.present ? proceedsMicros.value : this.proceedsMicros,
    proceedsCurrency: proceedsCurrency.present ? proceedsCurrency.value : this.proceedsCurrency,
    proceedsType: proceedsType.present ? proceedsType.value : this.proceedsType,
    reportCurrency: reportCurrency.present ? reportCurrency.value : this.reportCurrency,
    grossConvertedMicros: grossConvertedMicros.present ? grossConvertedMicros.value : this.grossConvertedMicros,
    proceedsConvertedMicros: proceedsConvertedMicros.present
        ? proceedsConvertedMicros.value
        : this.proceedsConvertedMicros,
  );
  RevenueRow copyWithCompanion(RevenuesCompanion data) {
    return RevenueRow(
      day: data.day.present ? data.day.value : this.day,
      appId: data.appId.present ? data.appId.value : this.appId,
      channel: data.channel.present ? data.channel.value : this.channel,
      country: data.country.present ? data.country.value : this.country,
      kind: data.kind.present ? data.kind.value : this.kind,
      currency: data.currency.present ? data.currency.value : this.currency,
      units: data.units.present ? data.units.value : this.units,
      grossMicros: data.grossMicros.present ? data.grossMicros.value : this.grossMicros,
      proceedsMicros: data.proceedsMicros.present ? data.proceedsMicros.value : this.proceedsMicros,
      proceedsCurrency: data.proceedsCurrency.present ? data.proceedsCurrency.value : this.proceedsCurrency,
      proceedsType: data.proceedsType.present ? data.proceedsType.value : this.proceedsType,
      reportCurrency: data.reportCurrency.present ? data.reportCurrency.value : this.reportCurrency,
      grossConvertedMicros: data.grossConvertedMicros.present
          ? data.grossConvertedMicros.value
          : this.grossConvertedMicros,
      proceedsConvertedMicros: data.proceedsConvertedMicros.present
          ? data.proceedsConvertedMicros.value
          : this.proceedsConvertedMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RevenueRow(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('channel: $channel, ')
          ..write('country: $country, ')
          ..write('kind: $kind, ')
          ..write('currency: $currency, ')
          ..write('units: $units, ')
          ..write('grossMicros: $grossMicros, ')
          ..write('proceedsMicros: $proceedsMicros, ')
          ..write('proceedsCurrency: $proceedsCurrency, ')
          ..write('proceedsType: $proceedsType, ')
          ..write('reportCurrency: $reportCurrency, ')
          ..write('grossConvertedMicros: $grossConvertedMicros, ')
          ..write('proceedsConvertedMicros: $proceedsConvertedMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    day,
    appId,
    channel,
    country,
    kind,
    currency,
    units,
    grossMicros,
    proceedsMicros,
    proceedsCurrency,
    proceedsType,
    reportCurrency,
    grossConvertedMicros,
    proceedsConvertedMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RevenueRow &&
          other.day == this.day &&
          other.appId == this.appId &&
          other.channel == this.channel &&
          other.country == this.country &&
          other.kind == this.kind &&
          other.currency == this.currency &&
          other.units == this.units &&
          other.grossMicros == this.grossMicros &&
          other.proceedsMicros == this.proceedsMicros &&
          other.proceedsCurrency == this.proceedsCurrency &&
          other.proceedsType == this.proceedsType &&
          other.reportCurrency == this.reportCurrency &&
          other.grossConvertedMicros == this.grossConvertedMicros &&
          other.proceedsConvertedMicros == this.proceedsConvertedMicros);
}

class RevenuesCompanion extends UpdateCompanion<RevenueRow> {
  final Value<String> day;
  final Value<String> appId;
  final Value<Channel> channel;
  final Value<String> country;
  final Value<RevenueKind> kind;
  final Value<String> currency;
  final Value<int> units;
  final Value<int> grossMicros;
  final Value<int?> proceedsMicros;
  final Value<String?> proceedsCurrency;
  final Value<MetricType?> proceedsType;
  final Value<String?> reportCurrency;
  final Value<int?> grossConvertedMicros;
  final Value<int?> proceedsConvertedMicros;
  final Value<int> rowid;
  const RevenuesCompanion({
    this.day = const Value.absent(),
    this.appId = const Value.absent(),
    this.channel = const Value.absent(),
    this.country = const Value.absent(),
    this.kind = const Value.absent(),
    this.currency = const Value.absent(),
    this.units = const Value.absent(),
    this.grossMicros = const Value.absent(),
    this.proceedsMicros = const Value.absent(),
    this.proceedsCurrency = const Value.absent(),
    this.proceedsType = const Value.absent(),
    this.reportCurrency = const Value.absent(),
    this.grossConvertedMicros = const Value.absent(),
    this.proceedsConvertedMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RevenuesCompanion.insert({
    required String day,
    required String appId,
    required Channel channel,
    required String country,
    required RevenueKind kind,
    required String currency,
    this.units = const Value.absent(),
    required int grossMicros,
    this.proceedsMicros = const Value.absent(),
    this.proceedsCurrency = const Value.absent(),
    this.proceedsType = const Value.absent(),
    this.reportCurrency = const Value.absent(),
    this.grossConvertedMicros = const Value.absent(),
    this.proceedsConvertedMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       appId = Value(appId),
       channel = Value(channel),
       country = Value(country),
       kind = Value(kind),
       currency = Value(currency),
       grossMicros = Value(grossMicros);
  static Insertable<RevenueRow> custom({
    Expression<String>? day,
    Expression<String>? appId,
    Expression<String>? channel,
    Expression<String>? country,
    Expression<String>? kind,
    Expression<String>? currency,
    Expression<int>? units,
    Expression<int>? grossMicros,
    Expression<int>? proceedsMicros,
    Expression<String>? proceedsCurrency,
    Expression<String>? proceedsType,
    Expression<String>? reportCurrency,
    Expression<int>? grossConvertedMicros,
    Expression<int>? proceedsConvertedMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (appId != null) 'app_id': appId,
      if (channel != null) 'channel': channel,
      if (country != null) 'country': country,
      if (kind != null) 'kind': kind,
      if (currency != null) 'currency': currency,
      if (units != null) 'units': units,
      if (grossMicros != null) 'gross_micros': grossMicros,
      if (proceedsMicros != null) 'proceeds_micros': proceedsMicros,
      if (proceedsCurrency != null) 'proceeds_currency': proceedsCurrency,
      if (proceedsType != null) 'proceeds_type': proceedsType,
      if (reportCurrency != null) 'report_currency': reportCurrency,
      if (grossConvertedMicros != null) 'gross_converted_micros': grossConvertedMicros,
      if (proceedsConvertedMicros != null) 'proceeds_converted_micros': proceedsConvertedMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RevenuesCompanion copyWith({
    Value<String>? day,
    Value<String>? appId,
    Value<Channel>? channel,
    Value<String>? country,
    Value<RevenueKind>? kind,
    Value<String>? currency,
    Value<int>? units,
    Value<int>? grossMicros,
    Value<int?>? proceedsMicros,
    Value<String?>? proceedsCurrency,
    Value<MetricType?>? proceedsType,
    Value<String?>? reportCurrency,
    Value<int?>? grossConvertedMicros,
    Value<int?>? proceedsConvertedMicros,
    Value<int>? rowid,
  }) {
    return RevenuesCompanion(
      day: day ?? this.day,
      appId: appId ?? this.appId,
      channel: channel ?? this.channel,
      country: country ?? this.country,
      kind: kind ?? this.kind,
      currency: currency ?? this.currency,
      units: units ?? this.units,
      grossMicros: grossMicros ?? this.grossMicros,
      proceedsMicros: proceedsMicros ?? this.proceedsMicros,
      proceedsCurrency: proceedsCurrency ?? this.proceedsCurrency,
      proceedsType: proceedsType ?? this.proceedsType,
      reportCurrency: reportCurrency ?? this.reportCurrency,
      grossConvertedMicros: grossConvertedMicros ?? this.grossConvertedMicros,
      proceedsConvertedMicros: proceedsConvertedMicros ?? this.proceedsConvertedMicros,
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
    if (channel.present) {
      map['channel'] = Variable<String>($RevenuesTable.$converterchannel.toSql(channel.value));
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>($RevenuesTable.$converterkind.toSql(kind.value));
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (units.present) {
      map['units'] = Variable<int>(units.value);
    }
    if (grossMicros.present) {
      map['gross_micros'] = Variable<int>(grossMicros.value);
    }
    if (proceedsMicros.present) {
      map['proceeds_micros'] = Variable<int>(proceedsMicros.value);
    }
    if (proceedsCurrency.present) {
      map['proceeds_currency'] = Variable<String>(proceedsCurrency.value);
    }
    if (proceedsType.present) {
      map['proceeds_type'] = Variable<String>($RevenuesTable.$converterproceedsTypen.toSql(proceedsType.value));
    }
    if (reportCurrency.present) {
      map['report_currency'] = Variable<String>(reportCurrency.value);
    }
    if (grossConvertedMicros.present) {
      map['gross_converted_micros'] = Variable<int>(grossConvertedMicros.value);
    }
    if (proceedsConvertedMicros.present) {
      map['proceeds_converted_micros'] = Variable<int>(proceedsConvertedMicros.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RevenuesCompanion(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('channel: $channel, ')
          ..write('country: $country, ')
          ..write('kind: $kind, ')
          ..write('currency: $currency, ')
          ..write('units: $units, ')
          ..write('grossMicros: $grossMicros, ')
          ..write('proceedsMicros: $proceedsMicros, ')
          ..write('proceedsCurrency: $proceedsCurrency, ')
          ..write('proceedsType: $proceedsType, ')
          ..write('reportCurrency: $reportCurrency, ')
          ..write('grossConvertedMicros: $grossConvertedMicros, ')
          ..write('proceedsConvertedMicros: $proceedsConvertedMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AdRevenuesTable extends AdRevenues with TableInfo<$AdRevenuesTable, AdRevenueRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdRevenuesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _earningsMicrosMeta = const VerificationMeta('earningsMicros');
  @override
  late final GeneratedColumn<int> earningsMicros = GeneratedColumn<int>(
    'earnings_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 3, maxTextLength: 3),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _impressionsMeta = const VerificationMeta('impressions');
  @override
  late final GeneratedColumn<int> impressions = GeneratedColumn<int>(
    'impressions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _reportCurrencyMeta = const VerificationMeta('reportCurrency');
  @override
  late final GeneratedColumn<String> reportCurrency = GeneratedColumn<String>(
    'report_currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _earningsConvertedMicrosMeta = const VerificationMeta('earningsConvertedMicros');
  @override
  late final GeneratedColumn<int> earningsConvertedMicros = GeneratedColumn<int>(
    'earnings_converted_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    day,
    appId,
    country,
    earningsMicros,
    currency,
    impressions,
    reportCurrency,
    earningsConvertedMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ad_revenues';
  @override
  VerificationContext validateIntegrity(Insertable<AdRevenueRow> instance, {bool isInserting = false}) {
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
    if (data.containsKey('country')) {
      context.handle(_countryMeta, country.isAcceptableOrUnknown(data['country']!, _countryMeta));
    } else if (isInserting) {
      context.missing(_countryMeta);
    }
    if (data.containsKey('earnings_micros')) {
      context.handle(
        _earningsMicrosMeta,
        earningsMicros.isAcceptableOrUnknown(data['earnings_micros']!, _earningsMicrosMeta),
      );
    } else if (isInserting) {
      context.missing(_earningsMicrosMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta, currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('impressions')) {
      context.handle(_impressionsMeta, impressions.isAcceptableOrUnknown(data['impressions']!, _impressionsMeta));
    }
    if (data.containsKey('report_currency')) {
      context.handle(
        _reportCurrencyMeta,
        reportCurrency.isAcceptableOrUnknown(data['report_currency']!, _reportCurrencyMeta),
      );
    }
    if (data.containsKey('earnings_converted_micros')) {
      context.handle(
        _earningsConvertedMicrosMeta,
        earningsConvertedMicros.isAcceptableOrUnknown(data['earnings_converted_micros']!, _earningsConvertedMicrosMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {appId, day, country};
  @override
  AdRevenueRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdRevenueRow(
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      appId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_id'])!,
      country: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}country'])!,
      earningsMicros: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}earnings_micros'])!,
      currency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      impressions: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}impressions'])!,
      reportCurrency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}report_currency']),
      earningsConvertedMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}earnings_converted_micros'],
      ),
    );
  }

  @override
  $AdRevenuesTable createAlias(String alias) {
    return $AdRevenuesTable(attachedDatabase, alias);
  }
}

class AdRevenueRow extends DataClass implements Insertable<AdRevenueRow> {
  final String day;
  final String appId;
  final String country;
  final int earningsMicros;
  final String currency;
  final int impressions;
  final String? reportCurrency;
  final int? earningsConvertedMicros;
  const AdRevenueRow({
    required this.day,
    required this.appId,
    required this.country,
    required this.earningsMicros,
    required this.currency,
    required this.impressions,
    this.reportCurrency,
    this.earningsConvertedMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['app_id'] = Variable<String>(appId);
    map['country'] = Variable<String>(country);
    map['earnings_micros'] = Variable<int>(earningsMicros);
    map['currency'] = Variable<String>(currency);
    map['impressions'] = Variable<int>(impressions);
    if (!nullToAbsent || reportCurrency != null) {
      map['report_currency'] = Variable<String>(reportCurrency);
    }
    if (!nullToAbsent || earningsConvertedMicros != null) {
      map['earnings_converted_micros'] = Variable<int>(earningsConvertedMicros);
    }
    return map;
  }

  AdRevenuesCompanion toCompanion(bool nullToAbsent) {
    return AdRevenuesCompanion(
      day: Value(day),
      appId: Value(appId),
      country: Value(country),
      earningsMicros: Value(earningsMicros),
      currency: Value(currency),
      impressions: Value(impressions),
      reportCurrency: reportCurrency == null && nullToAbsent ? const Value.absent() : Value(reportCurrency),
      earningsConvertedMicros: earningsConvertedMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(earningsConvertedMicros),
    );
  }

  factory AdRevenueRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdRevenueRow(
      day: serializer.fromJson<String>(json['day']),
      appId: serializer.fromJson<String>(json['appId']),
      country: serializer.fromJson<String>(json['country']),
      earningsMicros: serializer.fromJson<int>(json['earningsMicros']),
      currency: serializer.fromJson<String>(json['currency']),
      impressions: serializer.fromJson<int>(json['impressions']),
      reportCurrency: serializer.fromJson<String?>(json['reportCurrency']),
      earningsConvertedMicros: serializer.fromJson<int?>(json['earningsConvertedMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'appId': serializer.toJson<String>(appId),
      'country': serializer.toJson<String>(country),
      'earningsMicros': serializer.toJson<int>(earningsMicros),
      'currency': serializer.toJson<String>(currency),
      'impressions': serializer.toJson<int>(impressions),
      'reportCurrency': serializer.toJson<String?>(reportCurrency),
      'earningsConvertedMicros': serializer.toJson<int?>(earningsConvertedMicros),
    };
  }

  AdRevenueRow copyWith({
    String? day,
    String? appId,
    String? country,
    int? earningsMicros,
    String? currency,
    int? impressions,
    Value<String?> reportCurrency = const Value.absent(),
    Value<int?> earningsConvertedMicros = const Value.absent(),
  }) => AdRevenueRow(
    day: day ?? this.day,
    appId: appId ?? this.appId,
    country: country ?? this.country,
    earningsMicros: earningsMicros ?? this.earningsMicros,
    currency: currency ?? this.currency,
    impressions: impressions ?? this.impressions,
    reportCurrency: reportCurrency.present ? reportCurrency.value : this.reportCurrency,
    earningsConvertedMicros: earningsConvertedMicros.present
        ? earningsConvertedMicros.value
        : this.earningsConvertedMicros,
  );
  AdRevenueRow copyWithCompanion(AdRevenuesCompanion data) {
    return AdRevenueRow(
      day: data.day.present ? data.day.value : this.day,
      appId: data.appId.present ? data.appId.value : this.appId,
      country: data.country.present ? data.country.value : this.country,
      earningsMicros: data.earningsMicros.present ? data.earningsMicros.value : this.earningsMicros,
      currency: data.currency.present ? data.currency.value : this.currency,
      impressions: data.impressions.present ? data.impressions.value : this.impressions,
      reportCurrency: data.reportCurrency.present ? data.reportCurrency.value : this.reportCurrency,
      earningsConvertedMicros: data.earningsConvertedMicros.present
          ? data.earningsConvertedMicros.value
          : this.earningsConvertedMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdRevenueRow(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('country: $country, ')
          ..write('earningsMicros: $earningsMicros, ')
          ..write('currency: $currency, ')
          ..write('impressions: $impressions, ')
          ..write('reportCurrency: $reportCurrency, ')
          ..write('earningsConvertedMicros: $earningsConvertedMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(day, appId, country, earningsMicros, currency, impressions, reportCurrency, earningsConvertedMicros);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdRevenueRow &&
          other.day == this.day &&
          other.appId == this.appId &&
          other.country == this.country &&
          other.earningsMicros == this.earningsMicros &&
          other.currency == this.currency &&
          other.impressions == this.impressions &&
          other.reportCurrency == this.reportCurrency &&
          other.earningsConvertedMicros == this.earningsConvertedMicros);
}

class AdRevenuesCompanion extends UpdateCompanion<AdRevenueRow> {
  final Value<String> day;
  final Value<String> appId;
  final Value<String> country;
  final Value<int> earningsMicros;
  final Value<String> currency;
  final Value<int> impressions;
  final Value<String?> reportCurrency;
  final Value<int?> earningsConvertedMicros;
  final Value<int> rowid;
  const AdRevenuesCompanion({
    this.day = const Value.absent(),
    this.appId = const Value.absent(),
    this.country = const Value.absent(),
    this.earningsMicros = const Value.absent(),
    this.currency = const Value.absent(),
    this.impressions = const Value.absent(),
    this.reportCurrency = const Value.absent(),
    this.earningsConvertedMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AdRevenuesCompanion.insert({
    required String day,
    required String appId,
    required String country,
    required int earningsMicros,
    required String currency,
    this.impressions = const Value.absent(),
    this.reportCurrency = const Value.absent(),
    this.earningsConvertedMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       appId = Value(appId),
       country = Value(country),
       earningsMicros = Value(earningsMicros),
       currency = Value(currency);
  static Insertable<AdRevenueRow> custom({
    Expression<String>? day,
    Expression<String>? appId,
    Expression<String>? country,
    Expression<int>? earningsMicros,
    Expression<String>? currency,
    Expression<int>? impressions,
    Expression<String>? reportCurrency,
    Expression<int>? earningsConvertedMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (appId != null) 'app_id': appId,
      if (country != null) 'country': country,
      if (earningsMicros != null) 'earnings_micros': earningsMicros,
      if (currency != null) 'currency': currency,
      if (impressions != null) 'impressions': impressions,
      if (reportCurrency != null) 'report_currency': reportCurrency,
      if (earningsConvertedMicros != null) 'earnings_converted_micros': earningsConvertedMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AdRevenuesCompanion copyWith({
    Value<String>? day,
    Value<String>? appId,
    Value<String>? country,
    Value<int>? earningsMicros,
    Value<String>? currency,
    Value<int>? impressions,
    Value<String?>? reportCurrency,
    Value<int?>? earningsConvertedMicros,
    Value<int>? rowid,
  }) {
    return AdRevenuesCompanion(
      day: day ?? this.day,
      appId: appId ?? this.appId,
      country: country ?? this.country,
      earningsMicros: earningsMicros ?? this.earningsMicros,
      currency: currency ?? this.currency,
      impressions: impressions ?? this.impressions,
      reportCurrency: reportCurrency ?? this.reportCurrency,
      earningsConvertedMicros: earningsConvertedMicros ?? this.earningsConvertedMicros,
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
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (earningsMicros.present) {
      map['earnings_micros'] = Variable<int>(earningsMicros.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (impressions.present) {
      map['impressions'] = Variable<int>(impressions.value);
    }
    if (reportCurrency.present) {
      map['report_currency'] = Variable<String>(reportCurrency.value);
    }
    if (earningsConvertedMicros.present) {
      map['earnings_converted_micros'] = Variable<int>(earningsConvertedMicros.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdRevenuesCompanion(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('country: $country, ')
          ..write('earningsMicros: $earningsMicros, ')
          ..write('currency: $currency, ')
          ..write('impressions: $impressions, ')
          ..write('reportCurrency: $reportCurrency, ')
          ..write('earningsConvertedMicros: $earningsConvertedMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SubscriptionMetricsTable extends SubscriptionMetrics
    with TableInfo<$SubscriptionMetricsTable, SubscriptionMetricRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubscriptionMetricsTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<Channel, String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Channel>($SubscriptionMetricsTable.$converterchannel);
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
  static const VerificationMeta _activePaidMeta = const VerificationMeta('activePaid');
  @override
  late final GeneratedColumn<int> activePaid = GeneratedColumn<int>(
    'active_paid',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeTrialMeta = const VerificationMeta('activeTrial');
  @override
  late final GeneratedColumn<int> activeTrial = GeneratedColumn<int>(
    'active_trial',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _newPaidMeta = const VerificationMeta('newPaid');
  @override
  late final GeneratedColumn<int> newPaid = GeneratedColumn<int>(
    'new_paid',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _newTrialMeta = const VerificationMeta('newTrial');
  @override
  late final GeneratedColumn<int> newTrial = GeneratedColumn<int>(
    'new_trial',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trialConvertedMeta = const VerificationMeta('trialConverted');
  @override
  late final GeneratedColumn<int> trialConverted = GeneratedColumn<int>(
    'trial_converted',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cancelledMeta = const VerificationMeta('cancelled');
  @override
  late final GeneratedColumn<int> cancelled = GeneratedColumn<int>(
    'cancelled',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    day,
    appId,
    channel,
    country,
    activePaid,
    activeTrial,
    newPaid,
    newTrial,
    trialConverted,
    cancelled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subscription_metrics';
  @override
  VerificationContext validateIntegrity(Insertable<SubscriptionMetricRow> instance, {bool isInserting = false}) {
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
    if (data.containsKey('country')) {
      context.handle(_countryMeta, country.isAcceptableOrUnknown(data['country']!, _countryMeta));
    } else if (isInserting) {
      context.missing(_countryMeta);
    }
    if (data.containsKey('active_paid')) {
      context.handle(_activePaidMeta, activePaid.isAcceptableOrUnknown(data['active_paid']!, _activePaidMeta));
    }
    if (data.containsKey('active_trial')) {
      context.handle(_activeTrialMeta, activeTrial.isAcceptableOrUnknown(data['active_trial']!, _activeTrialMeta));
    }
    if (data.containsKey('new_paid')) {
      context.handle(_newPaidMeta, newPaid.isAcceptableOrUnknown(data['new_paid']!, _newPaidMeta));
    }
    if (data.containsKey('new_trial')) {
      context.handle(_newTrialMeta, newTrial.isAcceptableOrUnknown(data['new_trial']!, _newTrialMeta));
    }
    if (data.containsKey('trial_converted')) {
      context.handle(
        _trialConvertedMeta,
        trialConverted.isAcceptableOrUnknown(data['trial_converted']!, _trialConvertedMeta),
      );
    }
    if (data.containsKey('cancelled')) {
      context.handle(_cancelledMeta, cancelled.isAcceptableOrUnknown(data['cancelled']!, _cancelledMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {appId, channel, day, country};
  @override
  SubscriptionMetricRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubscriptionMetricRow(
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      appId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_id'])!,
      channel: $SubscriptionMetricsTable.$converterchannel.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}channel'])!,
      ),
      country: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}country'])!,
      activePaid: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}active_paid']),
      activeTrial: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}active_trial']),
      newPaid: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}new_paid']),
      newTrial: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}new_trial']),
      trialConverted: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}trial_converted']),
      cancelled: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}cancelled']),
    );
  }

  @override
  $SubscriptionMetricsTable createAlias(String alias) {
    return $SubscriptionMetricsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Channel, String, String> $converterchannel = const EnumNameConverter<Channel>(
    Channel.values,
  );
}

class SubscriptionMetricRow extends DataClass implements Insertable<SubscriptionMetricRow> {
  final String day;
  final String appId;
  final Channel channel;
  final String country;
  final int? activePaid;
  final int? activeTrial;
  final int? newPaid;
  final int? newTrial;
  final int? trialConverted;
  final int? cancelled;
  const SubscriptionMetricRow({
    required this.day,
    required this.appId,
    required this.channel,
    required this.country,
    this.activePaid,
    this.activeTrial,
    this.newPaid,
    this.newTrial,
    this.trialConverted,
    this.cancelled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['app_id'] = Variable<String>(appId);
    {
      map['channel'] = Variable<String>($SubscriptionMetricsTable.$converterchannel.toSql(channel));
    }
    map['country'] = Variable<String>(country);
    if (!nullToAbsent || activePaid != null) {
      map['active_paid'] = Variable<int>(activePaid);
    }
    if (!nullToAbsent || activeTrial != null) {
      map['active_trial'] = Variable<int>(activeTrial);
    }
    if (!nullToAbsent || newPaid != null) {
      map['new_paid'] = Variable<int>(newPaid);
    }
    if (!nullToAbsent || newTrial != null) {
      map['new_trial'] = Variable<int>(newTrial);
    }
    if (!nullToAbsent || trialConverted != null) {
      map['trial_converted'] = Variable<int>(trialConverted);
    }
    if (!nullToAbsent || cancelled != null) {
      map['cancelled'] = Variable<int>(cancelled);
    }
    return map;
  }

  SubscriptionMetricsCompanion toCompanion(bool nullToAbsent) {
    return SubscriptionMetricsCompanion(
      day: Value(day),
      appId: Value(appId),
      channel: Value(channel),
      country: Value(country),
      activePaid: activePaid == null && nullToAbsent ? const Value.absent() : Value(activePaid),
      activeTrial: activeTrial == null && nullToAbsent ? const Value.absent() : Value(activeTrial),
      newPaid: newPaid == null && nullToAbsent ? const Value.absent() : Value(newPaid),
      newTrial: newTrial == null && nullToAbsent ? const Value.absent() : Value(newTrial),
      trialConverted: trialConverted == null && nullToAbsent ? const Value.absent() : Value(trialConverted),
      cancelled: cancelled == null && nullToAbsent ? const Value.absent() : Value(cancelled),
    );
  }

  factory SubscriptionMetricRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubscriptionMetricRow(
      day: serializer.fromJson<String>(json['day']),
      appId: serializer.fromJson<String>(json['appId']),
      channel: $SubscriptionMetricsTable.$converterchannel.fromJson(serializer.fromJson<String>(json['channel'])),
      country: serializer.fromJson<String>(json['country']),
      activePaid: serializer.fromJson<int?>(json['activePaid']),
      activeTrial: serializer.fromJson<int?>(json['activeTrial']),
      newPaid: serializer.fromJson<int?>(json['newPaid']),
      newTrial: serializer.fromJson<int?>(json['newTrial']),
      trialConverted: serializer.fromJson<int?>(json['trialConverted']),
      cancelled: serializer.fromJson<int?>(json['cancelled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'appId': serializer.toJson<String>(appId),
      'channel': serializer.toJson<String>($SubscriptionMetricsTable.$converterchannel.toJson(channel)),
      'country': serializer.toJson<String>(country),
      'activePaid': serializer.toJson<int?>(activePaid),
      'activeTrial': serializer.toJson<int?>(activeTrial),
      'newPaid': serializer.toJson<int?>(newPaid),
      'newTrial': serializer.toJson<int?>(newTrial),
      'trialConverted': serializer.toJson<int?>(trialConverted),
      'cancelled': serializer.toJson<int?>(cancelled),
    };
  }

  SubscriptionMetricRow copyWith({
    String? day,
    String? appId,
    Channel? channel,
    String? country,
    Value<int?> activePaid = const Value.absent(),
    Value<int?> activeTrial = const Value.absent(),
    Value<int?> newPaid = const Value.absent(),
    Value<int?> newTrial = const Value.absent(),
    Value<int?> trialConverted = const Value.absent(),
    Value<int?> cancelled = const Value.absent(),
  }) => SubscriptionMetricRow(
    day: day ?? this.day,
    appId: appId ?? this.appId,
    channel: channel ?? this.channel,
    country: country ?? this.country,
    activePaid: activePaid.present ? activePaid.value : this.activePaid,
    activeTrial: activeTrial.present ? activeTrial.value : this.activeTrial,
    newPaid: newPaid.present ? newPaid.value : this.newPaid,
    newTrial: newTrial.present ? newTrial.value : this.newTrial,
    trialConverted: trialConverted.present ? trialConverted.value : this.trialConverted,
    cancelled: cancelled.present ? cancelled.value : this.cancelled,
  );
  SubscriptionMetricRow copyWithCompanion(SubscriptionMetricsCompanion data) {
    return SubscriptionMetricRow(
      day: data.day.present ? data.day.value : this.day,
      appId: data.appId.present ? data.appId.value : this.appId,
      channel: data.channel.present ? data.channel.value : this.channel,
      country: data.country.present ? data.country.value : this.country,
      activePaid: data.activePaid.present ? data.activePaid.value : this.activePaid,
      activeTrial: data.activeTrial.present ? data.activeTrial.value : this.activeTrial,
      newPaid: data.newPaid.present ? data.newPaid.value : this.newPaid,
      newTrial: data.newTrial.present ? data.newTrial.value : this.newTrial,
      trialConverted: data.trialConverted.present ? data.trialConverted.value : this.trialConverted,
      cancelled: data.cancelled.present ? data.cancelled.value : this.cancelled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionMetricRow(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('channel: $channel, ')
          ..write('country: $country, ')
          ..write('activePaid: $activePaid, ')
          ..write('activeTrial: $activeTrial, ')
          ..write('newPaid: $newPaid, ')
          ..write('newTrial: $newTrial, ')
          ..write('trialConverted: $trialConverted, ')
          ..write('cancelled: $cancelled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(day, appId, channel, country, activePaid, activeTrial, newPaid, newTrial, trialConverted, cancelled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubscriptionMetricRow &&
          other.day == this.day &&
          other.appId == this.appId &&
          other.channel == this.channel &&
          other.country == this.country &&
          other.activePaid == this.activePaid &&
          other.activeTrial == this.activeTrial &&
          other.newPaid == this.newPaid &&
          other.newTrial == this.newTrial &&
          other.trialConverted == this.trialConverted &&
          other.cancelled == this.cancelled);
}

class SubscriptionMetricsCompanion extends UpdateCompanion<SubscriptionMetricRow> {
  final Value<String> day;
  final Value<String> appId;
  final Value<Channel> channel;
  final Value<String> country;
  final Value<int?> activePaid;
  final Value<int?> activeTrial;
  final Value<int?> newPaid;
  final Value<int?> newTrial;
  final Value<int?> trialConverted;
  final Value<int?> cancelled;
  final Value<int> rowid;
  const SubscriptionMetricsCompanion({
    this.day = const Value.absent(),
    this.appId = const Value.absent(),
    this.channel = const Value.absent(),
    this.country = const Value.absent(),
    this.activePaid = const Value.absent(),
    this.activeTrial = const Value.absent(),
    this.newPaid = const Value.absent(),
    this.newTrial = const Value.absent(),
    this.trialConverted = const Value.absent(),
    this.cancelled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubscriptionMetricsCompanion.insert({
    required String day,
    required String appId,
    required Channel channel,
    required String country,
    this.activePaid = const Value.absent(),
    this.activeTrial = const Value.absent(),
    this.newPaid = const Value.absent(),
    this.newTrial = const Value.absent(),
    this.trialConverted = const Value.absent(),
    this.cancelled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       appId = Value(appId),
       channel = Value(channel),
       country = Value(country);
  static Insertable<SubscriptionMetricRow> custom({
    Expression<String>? day,
    Expression<String>? appId,
    Expression<String>? channel,
    Expression<String>? country,
    Expression<int>? activePaid,
    Expression<int>? activeTrial,
    Expression<int>? newPaid,
    Expression<int>? newTrial,
    Expression<int>? trialConverted,
    Expression<int>? cancelled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (appId != null) 'app_id': appId,
      if (channel != null) 'channel': channel,
      if (country != null) 'country': country,
      if (activePaid != null) 'active_paid': activePaid,
      if (activeTrial != null) 'active_trial': activeTrial,
      if (newPaid != null) 'new_paid': newPaid,
      if (newTrial != null) 'new_trial': newTrial,
      if (trialConverted != null) 'trial_converted': trialConverted,
      if (cancelled != null) 'cancelled': cancelled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubscriptionMetricsCompanion copyWith({
    Value<String>? day,
    Value<String>? appId,
    Value<Channel>? channel,
    Value<String>? country,
    Value<int?>? activePaid,
    Value<int?>? activeTrial,
    Value<int?>? newPaid,
    Value<int?>? newTrial,
    Value<int?>? trialConverted,
    Value<int?>? cancelled,
    Value<int>? rowid,
  }) {
    return SubscriptionMetricsCompanion(
      day: day ?? this.day,
      appId: appId ?? this.appId,
      channel: channel ?? this.channel,
      country: country ?? this.country,
      activePaid: activePaid ?? this.activePaid,
      activeTrial: activeTrial ?? this.activeTrial,
      newPaid: newPaid ?? this.newPaid,
      newTrial: newTrial ?? this.newTrial,
      trialConverted: trialConverted ?? this.trialConverted,
      cancelled: cancelled ?? this.cancelled,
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
    if (channel.present) {
      map['channel'] = Variable<String>($SubscriptionMetricsTable.$converterchannel.toSql(channel.value));
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (activePaid.present) {
      map['active_paid'] = Variable<int>(activePaid.value);
    }
    if (activeTrial.present) {
      map['active_trial'] = Variable<int>(activeTrial.value);
    }
    if (newPaid.present) {
      map['new_paid'] = Variable<int>(newPaid.value);
    }
    if (newTrial.present) {
      map['new_trial'] = Variable<int>(newTrial.value);
    }
    if (trialConverted.present) {
      map['trial_converted'] = Variable<int>(trialConverted.value);
    }
    if (cancelled.present) {
      map['cancelled'] = Variable<int>(cancelled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionMetricsCompanion(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('channel: $channel, ')
          ..write('country: $country, ')
          ..write('activePaid: $activePaid, ')
          ..write('activeTrial: $activeTrial, ')
          ..write('newPaid: $newPaid, ')
          ..write('newTrial: $newTrial, ')
          ..write('trialConverted: $trialConverted, ')
          ..write('cancelled: $cancelled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EngagementsTable extends Engagements with TableInfo<$EngagementsTable, EngagementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EngagementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dauMeta = const VerificationMeta('dau');
  @override
  late final GeneratedColumn<int> dau = GeneratedColumn<int>(
    'dau',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wauMeta = const VerificationMeta('wau');
  @override
  late final GeneratedColumn<int> wau = GeneratedColumn<int>(
    'wau',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mauMeta = const VerificationMeta('mau');
  @override
  late final GeneratedColumn<int> mau = GeneratedColumn<int>(
    'mau',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [day, appId, dau, wau, mau];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'engagements';
  @override
  VerificationContext validateIntegrity(Insertable<EngagementRow> instance, {bool isInserting = false}) {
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
    if (data.containsKey('dau')) {
      context.handle(_dauMeta, dau.isAcceptableOrUnknown(data['dau']!, _dauMeta));
    }
    if (data.containsKey('wau')) {
      context.handle(_wauMeta, wau.isAcceptableOrUnknown(data['wau']!, _wauMeta));
    }
    if (data.containsKey('mau')) {
      context.handle(_mauMeta, mau.isAcceptableOrUnknown(data['mau']!, _mauMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {appId, day};
  @override
  EngagementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EngagementRow(
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      appId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_id'])!,
      dau: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}dau']),
      wau: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}wau']),
      mau: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}mau']),
    );
  }

  @override
  $EngagementsTable createAlias(String alias) {
    return $EngagementsTable(attachedDatabase, alias);
  }
}

class EngagementRow extends DataClass implements Insertable<EngagementRow> {
  final String day;
  final String appId;
  final int? dau;
  final int? wau;
  final int? mau;
  const EngagementRow({required this.day, required this.appId, this.dau, this.wau, this.mau});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['app_id'] = Variable<String>(appId);
    if (!nullToAbsent || dau != null) {
      map['dau'] = Variable<int>(dau);
    }
    if (!nullToAbsent || wau != null) {
      map['wau'] = Variable<int>(wau);
    }
    if (!nullToAbsent || mau != null) {
      map['mau'] = Variable<int>(mau);
    }
    return map;
  }

  EngagementsCompanion toCompanion(bool nullToAbsent) {
    return EngagementsCompanion(
      day: Value(day),
      appId: Value(appId),
      dau: dau == null && nullToAbsent ? const Value.absent() : Value(dau),
      wau: wau == null && nullToAbsent ? const Value.absent() : Value(wau),
      mau: mau == null && nullToAbsent ? const Value.absent() : Value(mau),
    );
  }

  factory EngagementRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EngagementRow(
      day: serializer.fromJson<String>(json['day']),
      appId: serializer.fromJson<String>(json['appId']),
      dau: serializer.fromJson<int?>(json['dau']),
      wau: serializer.fromJson<int?>(json['wau']),
      mau: serializer.fromJson<int?>(json['mau']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'appId': serializer.toJson<String>(appId),
      'dau': serializer.toJson<int?>(dau),
      'wau': serializer.toJson<int?>(wau),
      'mau': serializer.toJson<int?>(mau),
    };
  }

  EngagementRow copyWith({
    String? day,
    String? appId,
    Value<int?> dau = const Value.absent(),
    Value<int?> wau = const Value.absent(),
    Value<int?> mau = const Value.absent(),
  }) => EngagementRow(
    day: day ?? this.day,
    appId: appId ?? this.appId,
    dau: dau.present ? dau.value : this.dau,
    wau: wau.present ? wau.value : this.wau,
    mau: mau.present ? mau.value : this.mau,
  );
  EngagementRow copyWithCompanion(EngagementsCompanion data) {
    return EngagementRow(
      day: data.day.present ? data.day.value : this.day,
      appId: data.appId.present ? data.appId.value : this.appId,
      dau: data.dau.present ? data.dau.value : this.dau,
      wau: data.wau.present ? data.wau.value : this.wau,
      mau: data.mau.present ? data.mau.value : this.mau,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EngagementRow(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('dau: $dau, ')
          ..write('wau: $wau, ')
          ..write('mau: $mau')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, appId, dau, wau, mau);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EngagementRow &&
          other.day == this.day &&
          other.appId == this.appId &&
          other.dau == this.dau &&
          other.wau == this.wau &&
          other.mau == this.mau);
}

class EngagementsCompanion extends UpdateCompanion<EngagementRow> {
  final Value<String> day;
  final Value<String> appId;
  final Value<int?> dau;
  final Value<int?> wau;
  final Value<int?> mau;
  final Value<int> rowid;
  const EngagementsCompanion({
    this.day = const Value.absent(),
    this.appId = const Value.absent(),
    this.dau = const Value.absent(),
    this.wau = const Value.absent(),
    this.mau = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EngagementsCompanion.insert({
    required String day,
    required String appId,
    this.dau = const Value.absent(),
    this.wau = const Value.absent(),
    this.mau = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       appId = Value(appId);
  static Insertable<EngagementRow> custom({
    Expression<String>? day,
    Expression<String>? appId,
    Expression<int>? dau,
    Expression<int>? wau,
    Expression<int>? mau,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (appId != null) 'app_id': appId,
      if (dau != null) 'dau': dau,
      if (wau != null) 'wau': wau,
      if (mau != null) 'mau': mau,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EngagementsCompanion copyWith({
    Value<String>? day,
    Value<String>? appId,
    Value<int?>? dau,
    Value<int?>? wau,
    Value<int?>? mau,
    Value<int>? rowid,
  }) {
    return EngagementsCompanion(
      day: day ?? this.day,
      appId: appId ?? this.appId,
      dau: dau ?? this.dau,
      wau: wau ?? this.wau,
      mau: mau ?? this.mau,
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
    if (dau.present) {
      map['dau'] = Variable<int>(dau.value);
    }
    if (wau.present) {
      map['wau'] = Variable<int>(wau.value);
    }
    if (mau.present) {
      map['mau'] = Variable<int>(mau.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EngagementsCompanion(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('dau: $dau, ')
          ..write('wau: $wau, ')
          ..write('mau: $mau, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RetentionsTable extends Retentions with TableInfo<$RetentionsTable, RetentionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RetentionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _cohortDayMeta = const VerificationMeta('cohortDay');
  @override
  late final GeneratedColumn<String> cohortDay = GeneratedColumn<String>(
    'cohort_day',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 10, maxTextLength: 10),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cohortSizeMeta = const VerificationMeta('cohortSize');
  @override
  late final GeneratedColumn<int> cohortSize = GeneratedColumn<int>(
    'cohort_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _day1Meta = const VerificationMeta('day1');
  @override
  late final GeneratedColumn<int> day1 = GeneratedColumn<int>(
    'day1',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _day7Meta = const VerificationMeta('day7');
  @override
  late final GeneratedColumn<int> day7 = GeneratedColumn<int>(
    'day7',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _day30Meta = const VerificationMeta('day30');
  @override
  late final GeneratedColumn<int> day30 = GeneratedColumn<int>(
    'day30',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [appId, cohortDay, cohortSize, day1, day7, day30];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'retentions';
  @override
  VerificationContext validateIntegrity(Insertable<RetentionRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('app_id')) {
      context.handle(_appIdMeta, appId.isAcceptableOrUnknown(data['app_id']!, _appIdMeta));
    } else if (isInserting) {
      context.missing(_appIdMeta);
    }
    if (data.containsKey('cohort_day')) {
      context.handle(_cohortDayMeta, cohortDay.isAcceptableOrUnknown(data['cohort_day']!, _cohortDayMeta));
    } else if (isInserting) {
      context.missing(_cohortDayMeta);
    }
    if (data.containsKey('cohort_size')) {
      context.handle(_cohortSizeMeta, cohortSize.isAcceptableOrUnknown(data['cohort_size']!, _cohortSizeMeta));
    } else if (isInserting) {
      context.missing(_cohortSizeMeta);
    }
    if (data.containsKey('day1')) {
      context.handle(_day1Meta, day1.isAcceptableOrUnknown(data['day1']!, _day1Meta));
    }
    if (data.containsKey('day7')) {
      context.handle(_day7Meta, day7.isAcceptableOrUnknown(data['day7']!, _day7Meta));
    }
    if (data.containsKey('day30')) {
      context.handle(_day30Meta, day30.isAcceptableOrUnknown(data['day30']!, _day30Meta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {appId, cohortDay};
  @override
  RetentionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RetentionRow(
      appId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_id'])!,
      cohortDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}cohort_day'])!,
      cohortSize: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}cohort_size'])!,
      day1: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}day1']),
      day7: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}day7']),
      day30: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}day30']),
    );
  }

  @override
  $RetentionsTable createAlias(String alias) {
    return $RetentionsTable(attachedDatabase, alias);
  }
}

class RetentionRow extends DataClass implements Insertable<RetentionRow> {
  final String appId;
  final String cohortDay;
  final int cohortSize;
  final int? day1;
  final int? day7;
  final int? day30;
  const RetentionRow({
    required this.appId,
    required this.cohortDay,
    required this.cohortSize,
    this.day1,
    this.day7,
    this.day30,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['app_id'] = Variable<String>(appId);
    map['cohort_day'] = Variable<String>(cohortDay);
    map['cohort_size'] = Variable<int>(cohortSize);
    if (!nullToAbsent || day1 != null) {
      map['day1'] = Variable<int>(day1);
    }
    if (!nullToAbsent || day7 != null) {
      map['day7'] = Variable<int>(day7);
    }
    if (!nullToAbsent || day30 != null) {
      map['day30'] = Variable<int>(day30);
    }
    return map;
  }

  RetentionsCompanion toCompanion(bool nullToAbsent) {
    return RetentionsCompanion(
      appId: Value(appId),
      cohortDay: Value(cohortDay),
      cohortSize: Value(cohortSize),
      day1: day1 == null && nullToAbsent ? const Value.absent() : Value(day1),
      day7: day7 == null && nullToAbsent ? const Value.absent() : Value(day7),
      day30: day30 == null && nullToAbsent ? const Value.absent() : Value(day30),
    );
  }

  factory RetentionRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RetentionRow(
      appId: serializer.fromJson<String>(json['appId']),
      cohortDay: serializer.fromJson<String>(json['cohortDay']),
      cohortSize: serializer.fromJson<int>(json['cohortSize']),
      day1: serializer.fromJson<int?>(json['day1']),
      day7: serializer.fromJson<int?>(json['day7']),
      day30: serializer.fromJson<int?>(json['day30']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'appId': serializer.toJson<String>(appId),
      'cohortDay': serializer.toJson<String>(cohortDay),
      'cohortSize': serializer.toJson<int>(cohortSize),
      'day1': serializer.toJson<int?>(day1),
      'day7': serializer.toJson<int?>(day7),
      'day30': serializer.toJson<int?>(day30),
    };
  }

  RetentionRow copyWith({
    String? appId,
    String? cohortDay,
    int? cohortSize,
    Value<int?> day1 = const Value.absent(),
    Value<int?> day7 = const Value.absent(),
    Value<int?> day30 = const Value.absent(),
  }) => RetentionRow(
    appId: appId ?? this.appId,
    cohortDay: cohortDay ?? this.cohortDay,
    cohortSize: cohortSize ?? this.cohortSize,
    day1: day1.present ? day1.value : this.day1,
    day7: day7.present ? day7.value : this.day7,
    day30: day30.present ? day30.value : this.day30,
  );
  RetentionRow copyWithCompanion(RetentionsCompanion data) {
    return RetentionRow(
      appId: data.appId.present ? data.appId.value : this.appId,
      cohortDay: data.cohortDay.present ? data.cohortDay.value : this.cohortDay,
      cohortSize: data.cohortSize.present ? data.cohortSize.value : this.cohortSize,
      day1: data.day1.present ? data.day1.value : this.day1,
      day7: data.day7.present ? data.day7.value : this.day7,
      day30: data.day30.present ? data.day30.value : this.day30,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RetentionRow(')
          ..write('appId: $appId, ')
          ..write('cohortDay: $cohortDay, ')
          ..write('cohortSize: $cohortSize, ')
          ..write('day1: $day1, ')
          ..write('day7: $day7, ')
          ..write('day30: $day30')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(appId, cohortDay, cohortSize, day1, day7, day30);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RetentionRow &&
          other.appId == this.appId &&
          other.cohortDay == this.cohortDay &&
          other.cohortSize == this.cohortSize &&
          other.day1 == this.day1 &&
          other.day7 == this.day7 &&
          other.day30 == this.day30);
}

class RetentionsCompanion extends UpdateCompanion<RetentionRow> {
  final Value<String> appId;
  final Value<String> cohortDay;
  final Value<int> cohortSize;
  final Value<int?> day1;
  final Value<int?> day7;
  final Value<int?> day30;
  final Value<int> rowid;
  const RetentionsCompanion({
    this.appId = const Value.absent(),
    this.cohortDay = const Value.absent(),
    this.cohortSize = const Value.absent(),
    this.day1 = const Value.absent(),
    this.day7 = const Value.absent(),
    this.day30 = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RetentionsCompanion.insert({
    required String appId,
    required String cohortDay,
    required int cohortSize,
    this.day1 = const Value.absent(),
    this.day7 = const Value.absent(),
    this.day30 = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : appId = Value(appId),
       cohortDay = Value(cohortDay),
       cohortSize = Value(cohortSize);
  static Insertable<RetentionRow> custom({
    Expression<String>? appId,
    Expression<String>? cohortDay,
    Expression<int>? cohortSize,
    Expression<int>? day1,
    Expression<int>? day7,
    Expression<int>? day30,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (appId != null) 'app_id': appId,
      if (cohortDay != null) 'cohort_day': cohortDay,
      if (cohortSize != null) 'cohort_size': cohortSize,
      if (day1 != null) 'day1': day1,
      if (day7 != null) 'day7': day7,
      if (day30 != null) 'day30': day30,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RetentionsCompanion copyWith({
    Value<String>? appId,
    Value<String>? cohortDay,
    Value<int>? cohortSize,
    Value<int?>? day1,
    Value<int?>? day7,
    Value<int?>? day30,
    Value<int>? rowid,
  }) {
    return RetentionsCompanion(
      appId: appId ?? this.appId,
      cohortDay: cohortDay ?? this.cohortDay,
      cohortSize: cohortSize ?? this.cohortSize,
      day1: day1 ?? this.day1,
      day7: day7 ?? this.day7,
      day30: day30 ?? this.day30,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (appId.present) {
      map['app_id'] = Variable<String>(appId.value);
    }
    if (cohortDay.present) {
      map['cohort_day'] = Variable<String>(cohortDay.value);
    }
    if (cohortSize.present) {
      map['cohort_size'] = Variable<int>(cohortSize.value);
    }
    if (day1.present) {
      map['day1'] = Variable<int>(day1.value);
    }
    if (day7.present) {
      map['day7'] = Variable<int>(day7.value);
    }
    if (day30.present) {
      map['day30'] = Variable<int>(day30.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RetentionsCompanion(')
          ..write('appId: $appId, ')
          ..write('cohortDay: $cohortDay, ')
          ..write('cohortSize: $cohortSize, ')
          ..write('day1: $day1, ')
          ..write('day7: $day7, ')
          ..write('day30: $day30, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AcquisitionsTable extends Acquisitions with TableInfo<$AcquisitionsTable, AcquisitionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AcquisitionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediumMeta = const VerificationMeta('medium');
  @override
  late final GeneratedColumn<String> medium = GeneratedColumn<String>(
    'medium',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _campaignMeta = const VerificationMeta('campaign');
  @override
  late final GeneratedColumn<String> campaign = GeneratedColumn<String>(
    'campaign',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstOpensMeta = const VerificationMeta('firstOpens');
  @override
  late final GeneratedColumn<int> firstOpens = GeneratedColumn<int>(
    'first_opens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, appId, source, medium, campaign, firstOpens];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'acquisitions';
  @override
  VerificationContext validateIntegrity(Insertable<AcquisitionRow> instance, {bool isInserting = false}) {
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
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('medium')) {
      context.handle(_mediumMeta, medium.isAcceptableOrUnknown(data['medium']!, _mediumMeta));
    } else if (isInserting) {
      context.missing(_mediumMeta);
    }
    if (data.containsKey('campaign')) {
      context.handle(_campaignMeta, campaign.isAcceptableOrUnknown(data['campaign']!, _campaignMeta));
    } else if (isInserting) {
      context.missing(_campaignMeta);
    }
    if (data.containsKey('first_opens')) {
      context.handle(_firstOpensMeta, firstOpens.isAcceptableOrUnknown(data['first_opens']!, _firstOpensMeta));
    } else if (isInserting) {
      context.missing(_firstOpensMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {appId, day, source, medium, campaign};
  @override
  AcquisitionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AcquisitionRow(
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      appId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_id'])!,
      source: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      medium: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}medium'])!,
      campaign: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}campaign'])!,
      firstOpens: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}first_opens'])!,
    );
  }

  @override
  $AcquisitionsTable createAlias(String alias) {
    return $AcquisitionsTable(attachedDatabase, alias);
  }
}

class AcquisitionRow extends DataClass implements Insertable<AcquisitionRow> {
  final String day;
  final String appId;
  final String source;
  final String medium;
  final String campaign;
  final int firstOpens;
  const AcquisitionRow({
    required this.day,
    required this.appId,
    required this.source,
    required this.medium,
    required this.campaign,
    required this.firstOpens,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['app_id'] = Variable<String>(appId);
    map['source'] = Variable<String>(source);
    map['medium'] = Variable<String>(medium);
    map['campaign'] = Variable<String>(campaign);
    map['first_opens'] = Variable<int>(firstOpens);
    return map;
  }

  AcquisitionsCompanion toCompanion(bool nullToAbsent) {
    return AcquisitionsCompanion(
      day: Value(day),
      appId: Value(appId),
      source: Value(source),
      medium: Value(medium),
      campaign: Value(campaign),
      firstOpens: Value(firstOpens),
    );
  }

  factory AcquisitionRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AcquisitionRow(
      day: serializer.fromJson<String>(json['day']),
      appId: serializer.fromJson<String>(json['appId']),
      source: serializer.fromJson<String>(json['source']),
      medium: serializer.fromJson<String>(json['medium']),
      campaign: serializer.fromJson<String>(json['campaign']),
      firstOpens: serializer.fromJson<int>(json['firstOpens']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'appId': serializer.toJson<String>(appId),
      'source': serializer.toJson<String>(source),
      'medium': serializer.toJson<String>(medium),
      'campaign': serializer.toJson<String>(campaign),
      'firstOpens': serializer.toJson<int>(firstOpens),
    };
  }

  AcquisitionRow copyWith({
    String? day,
    String? appId,
    String? source,
    String? medium,
    String? campaign,
    int? firstOpens,
  }) => AcquisitionRow(
    day: day ?? this.day,
    appId: appId ?? this.appId,
    source: source ?? this.source,
    medium: medium ?? this.medium,
    campaign: campaign ?? this.campaign,
    firstOpens: firstOpens ?? this.firstOpens,
  );
  AcquisitionRow copyWithCompanion(AcquisitionsCompanion data) {
    return AcquisitionRow(
      day: data.day.present ? data.day.value : this.day,
      appId: data.appId.present ? data.appId.value : this.appId,
      source: data.source.present ? data.source.value : this.source,
      medium: data.medium.present ? data.medium.value : this.medium,
      campaign: data.campaign.present ? data.campaign.value : this.campaign,
      firstOpens: data.firstOpens.present ? data.firstOpens.value : this.firstOpens,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AcquisitionRow(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('source: $source, ')
          ..write('medium: $medium, ')
          ..write('campaign: $campaign, ')
          ..write('firstOpens: $firstOpens')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, appId, source, medium, campaign, firstOpens);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AcquisitionRow &&
          other.day == this.day &&
          other.appId == this.appId &&
          other.source == this.source &&
          other.medium == this.medium &&
          other.campaign == this.campaign &&
          other.firstOpens == this.firstOpens);
}

class AcquisitionsCompanion extends UpdateCompanion<AcquisitionRow> {
  final Value<String> day;
  final Value<String> appId;
  final Value<String> source;
  final Value<String> medium;
  final Value<String> campaign;
  final Value<int> firstOpens;
  final Value<int> rowid;
  const AcquisitionsCompanion({
    this.day = const Value.absent(),
    this.appId = const Value.absent(),
    this.source = const Value.absent(),
    this.medium = const Value.absent(),
    this.campaign = const Value.absent(),
    this.firstOpens = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AcquisitionsCompanion.insert({
    required String day,
    required String appId,
    required String source,
    required String medium,
    required String campaign,
    required int firstOpens,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       appId = Value(appId),
       source = Value(source),
       medium = Value(medium),
       campaign = Value(campaign),
       firstOpens = Value(firstOpens);
  static Insertable<AcquisitionRow> custom({
    Expression<String>? day,
    Expression<String>? appId,
    Expression<String>? source,
    Expression<String>? medium,
    Expression<String>? campaign,
    Expression<int>? firstOpens,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (appId != null) 'app_id': appId,
      if (source != null) 'source': source,
      if (medium != null) 'medium': medium,
      if (campaign != null) 'campaign': campaign,
      if (firstOpens != null) 'first_opens': firstOpens,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AcquisitionsCompanion copyWith({
    Value<String>? day,
    Value<String>? appId,
    Value<String>? source,
    Value<String>? medium,
    Value<String>? campaign,
    Value<int>? firstOpens,
    Value<int>? rowid,
  }) {
    return AcquisitionsCompanion(
      day: day ?? this.day,
      appId: appId ?? this.appId,
      source: source ?? this.source,
      medium: medium ?? this.medium,
      campaign: campaign ?? this.campaign,
      firstOpens: firstOpens ?? this.firstOpens,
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
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (medium.present) {
      map['medium'] = Variable<String>(medium.value);
    }
    if (campaign.present) {
      map['campaign'] = Variable<String>(campaign.value);
    }
    if (firstOpens.present) {
      map['first_opens'] = Variable<int>(firstOpens.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AcquisitionsCompanion(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('source: $source, ')
          ..write('medium: $medium, ')
          ..write('campaign: $campaign, ')
          ..write('firstOpens: $firstOpens, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExchangeRatesTable extends ExchangeRates with TableInfo<$ExchangeRatesTable, ExchangeRateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExchangeRatesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 3, maxTextLength: 3),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _perEuroMeta = const VerificationMeta('perEuro');
  @override
  late final GeneratedColumn<double> perEuro = GeneratedColumn<double>(
    'per_euro',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, currency, perEuro];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exchange_rates';
  @override
  VerificationContext validateIntegrity(Insertable<ExchangeRateRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(_dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta, currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('per_euro')) {
      context.handle(_perEuroMeta, perEuro.isAcceptableOrUnknown(data['per_euro']!, _perEuroMeta));
    } else if (isInserting) {
      context.missing(_perEuroMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day, currency};
  @override
  ExchangeRateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExchangeRateRow(
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      currency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      perEuro: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}per_euro'])!,
    );
  }

  @override
  $ExchangeRatesTable createAlias(String alias) {
    return $ExchangeRatesTable(attachedDatabase, alias);
  }
}

class ExchangeRateRow extends DataClass implements Insertable<ExchangeRateRow> {
  final String day;
  final String currency;
  final double perEuro;
  const ExchangeRateRow({required this.day, required this.currency, required this.perEuro});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['currency'] = Variable<String>(currency);
    map['per_euro'] = Variable<double>(perEuro);
    return map;
  }

  ExchangeRatesCompanion toCompanion(bool nullToAbsent) {
    return ExchangeRatesCompanion(day: Value(day), currency: Value(currency), perEuro: Value(perEuro));
  }

  factory ExchangeRateRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExchangeRateRow(
      day: serializer.fromJson<String>(json['day']),
      currency: serializer.fromJson<String>(json['currency']),
      perEuro: serializer.fromJson<double>(json['perEuro']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'currency': serializer.toJson<String>(currency),
      'perEuro': serializer.toJson<double>(perEuro),
    };
  }

  ExchangeRateRow copyWith({String? day, String? currency, double? perEuro}) =>
      ExchangeRateRow(day: day ?? this.day, currency: currency ?? this.currency, perEuro: perEuro ?? this.perEuro);
  ExchangeRateRow copyWithCompanion(ExchangeRatesCompanion data) {
    return ExchangeRateRow(
      day: data.day.present ? data.day.value : this.day,
      currency: data.currency.present ? data.currency.value : this.currency,
      perEuro: data.perEuro.present ? data.perEuro.value : this.perEuro,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExchangeRateRow(')
          ..write('day: $day, ')
          ..write('currency: $currency, ')
          ..write('perEuro: $perEuro')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, currency, perEuro);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExchangeRateRow &&
          other.day == this.day &&
          other.currency == this.currency &&
          other.perEuro == this.perEuro);
}

class ExchangeRatesCompanion extends UpdateCompanion<ExchangeRateRow> {
  final Value<String> day;
  final Value<String> currency;
  final Value<double> perEuro;
  final Value<int> rowid;
  const ExchangeRatesCompanion({
    this.day = const Value.absent(),
    this.currency = const Value.absent(),
    this.perEuro = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExchangeRatesCompanion.insert({
    required String day,
    required String currency,
    required double perEuro,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       currency = Value(currency),
       perEuro = Value(perEuro);
  static Insertable<ExchangeRateRow> custom({
    Expression<String>? day,
    Expression<String>? currency,
    Expression<double>? perEuro,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (currency != null) 'currency': currency,
      if (perEuro != null) 'per_euro': perEuro,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExchangeRatesCompanion copyWith({
    Value<String>? day,
    Value<String>? currency,
    Value<double>? perEuro,
    Value<int>? rowid,
  }) {
    return ExchangeRatesCompanion(
      day: day ?? this.day,
      currency: currency ?? this.currency,
      perEuro: perEuro ?? this.perEuro,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (perEuro.present) {
      map['per_euro'] = Variable<double>(perEuro.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExchangeRatesCompanion(')
          ..write('day: $day, ')
          ..write('currency: $currency, ')
          ..write('perEuro: $perEuro, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImportedFilesTable extends ImportedFiles with TableInfo<$ImportedFilesTable, ImportedFileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportedFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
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
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta('importedAt');
  @override
  late final GeneratedColumn<DateTime> importedAt = GeneratedColumn<DateTime>(
    'imported_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [source, name, version, importedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'imported_files';
  @override
  VerificationContext validateIntegrity(Insertable<ImportedFileRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('imported_at')) {
      context.handle(_importedAtMeta, importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta));
    } else if (isInserting) {
      context.missing(_importedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {source, name};
  @override
  ImportedFileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportedFileRow(
      source: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      version: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}version'])!,
      importedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}imported_at'])!,
    );
  }

  @override
  $ImportedFilesTable createAlias(String alias) {
    return $ImportedFilesTable(attachedDatabase, alias);
  }
}

class ImportedFileRow extends DataClass implements Insertable<ImportedFileRow> {
  final String source;
  final String name;

  /// Changes when the file changes, like a Cloud Storage generation.
  final String version;
  final DateTime importedAt;
  const ImportedFileRow({required this.source, required this.name, required this.version, required this.importedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source'] = Variable<String>(source);
    map['name'] = Variable<String>(name);
    map['version'] = Variable<String>(version);
    map['imported_at'] = Variable<DateTime>(importedAt);
    return map;
  }

  ImportedFilesCompanion toCompanion(bool nullToAbsent) {
    return ImportedFilesCompanion(
      source: Value(source),
      name: Value(name),
      version: Value(version),
      importedAt: Value(importedAt),
    );
  }

  factory ImportedFileRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportedFileRow(
      source: serializer.fromJson<String>(json['source']),
      name: serializer.fromJson<String>(json['name']),
      version: serializer.fromJson<String>(json['version']),
      importedAt: serializer.fromJson<DateTime>(json['importedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source': serializer.toJson<String>(source),
      'name': serializer.toJson<String>(name),
      'version': serializer.toJson<String>(version),
      'importedAt': serializer.toJson<DateTime>(importedAt),
    };
  }

  ImportedFileRow copyWith({String? source, String? name, String? version, DateTime? importedAt}) => ImportedFileRow(
    source: source ?? this.source,
    name: name ?? this.name,
    version: version ?? this.version,
    importedAt: importedAt ?? this.importedAt,
  );
  ImportedFileRow copyWithCompanion(ImportedFilesCompanion data) {
    return ImportedFileRow(
      source: data.source.present ? data.source.value : this.source,
      name: data.name.present ? data.name.value : this.name,
      version: data.version.present ? data.version.value : this.version,
      importedAt: data.importedAt.present ? data.importedAt.value : this.importedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportedFileRow(')
          ..write('source: $source, ')
          ..write('name: $name, ')
          ..write('version: $version, ')
          ..write('importedAt: $importedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(source, name, version, importedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportedFileRow &&
          other.source == this.source &&
          other.name == this.name &&
          other.version == this.version &&
          other.importedAt == this.importedAt);
}

class ImportedFilesCompanion extends UpdateCompanion<ImportedFileRow> {
  final Value<String> source;
  final Value<String> name;
  final Value<String> version;
  final Value<DateTime> importedAt;
  final Value<int> rowid;
  const ImportedFilesCompanion({
    this.source = const Value.absent(),
    this.name = const Value.absent(),
    this.version = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImportedFilesCompanion.insert({
    required String source,
    required String name,
    required String version,
    required DateTime importedAt,
    this.rowid = const Value.absent(),
  }) : source = Value(source),
       name = Value(name),
       version = Value(version),
       importedAt = Value(importedAt);
  static Insertable<ImportedFileRow> custom({
    Expression<String>? source,
    Expression<String>? name,
    Expression<String>? version,
    Expression<DateTime>? importedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (source != null) 'source': source,
      if (name != null) 'name': name,
      if (version != null) 'version': version,
      if (importedAt != null) 'imported_at': importedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImportedFilesCompanion copyWith({
    Value<String>? source,
    Value<String>? name,
    Value<String>? version,
    Value<DateTime>? importedAt,
    Value<int>? rowid,
  }) {
    return ImportedFilesCompanion(
      source: source ?? this.source,
      name: name ?? this.name,
      version: version ?? this.version,
      importedAt: importedAt ?? this.importedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<DateTime>(importedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportedFilesCompanion(')
          ..write('source: $source, ')
          ..write('name: $name, ')
          ..write('version: $version, ')
          ..write('importedAt: $importedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CampaignsTable extends Campaigns with TableInfo<$CampaignsTable, CampaignRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CampaignsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 40),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _mediumMeta = const VerificationMeta('medium');
  @override
  late final GeneratedColumn<String> medium = GeneratedColumn<String>(
    'medium',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _appStoreUrlMeta = const VerificationMeta('appStoreUrl');
  @override
  late final GeneratedColumn<String> appStoreUrl = GeneratedColumn<String>(
    'app_store_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _googlePlayUrlMeta = const VerificationMeta('googlePlayUrl');
  @override
  late final GeneratedColumn<String> googlePlayUrl = GeneratedColumn<String>(
    'google_play_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  List<GeneratedColumn> get $columns => [appId, name, source, medium, note, appStoreUrl, googlePlayUrl, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'campaigns';
  @override
  VerificationContext validateIntegrity(Insertable<CampaignRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('app_id')) {
      context.handle(_appIdMeta, appId.isAcceptableOrUnknown(data['app_id']!, _appIdMeta));
    } else if (isInserting) {
      context.missing(_appIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('medium')) {
      context.handle(_mediumMeta, medium.isAcceptableOrUnknown(data['medium']!, _mediumMeta));
    } else if (isInserting) {
      context.missing(_mediumMeta);
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('app_store_url')) {
      context.handle(_appStoreUrlMeta, appStoreUrl.isAcceptableOrUnknown(data['app_store_url']!, _appStoreUrlMeta));
    }
    if (data.containsKey('google_play_url')) {
      context.handle(
        _googlePlayUrlMeta,
        googlePlayUrl.isAcceptableOrUnknown(data['google_play_url']!, _googlePlayUrlMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {appId, name};
  @override
  CampaignRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CampaignRow(
      appId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      source: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      medium: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}medium'])!,
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note']),
      appStoreUrl: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_store_url']),
      googlePlayUrl: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}google_play_url']),
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $CampaignsTable createAlias(String alias) {
    return $CampaignsTable(attachedDatabase, alias);
  }
}

class CampaignRow extends DataClass implements Insertable<CampaignRow> {
  final String appId;
  final String name;

  /// `utm_source` and `utm_medium` of the Google Play link.
  final String source;
  final String medium;
  final String? note;
  final String? appStoreUrl;
  final String? googlePlayUrl;
  final DateTime createdAt;
  const CampaignRow({
    required this.appId,
    required this.name,
    required this.source,
    required this.medium,
    this.note,
    this.appStoreUrl,
    this.googlePlayUrl,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['app_id'] = Variable<String>(appId);
    map['name'] = Variable<String>(name);
    map['source'] = Variable<String>(source);
    map['medium'] = Variable<String>(medium);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || appStoreUrl != null) {
      map['app_store_url'] = Variable<String>(appStoreUrl);
    }
    if (!nullToAbsent || googlePlayUrl != null) {
      map['google_play_url'] = Variable<String>(googlePlayUrl);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CampaignsCompanion toCompanion(bool nullToAbsent) {
    return CampaignsCompanion(
      appId: Value(appId),
      name: Value(name),
      source: Value(source),
      medium: Value(medium),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      appStoreUrl: appStoreUrl == null && nullToAbsent ? const Value.absent() : Value(appStoreUrl),
      googlePlayUrl: googlePlayUrl == null && nullToAbsent ? const Value.absent() : Value(googlePlayUrl),
      createdAt: Value(createdAt),
    );
  }

  factory CampaignRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CampaignRow(
      appId: serializer.fromJson<String>(json['appId']),
      name: serializer.fromJson<String>(json['name']),
      source: serializer.fromJson<String>(json['source']),
      medium: serializer.fromJson<String>(json['medium']),
      note: serializer.fromJson<String?>(json['note']),
      appStoreUrl: serializer.fromJson<String?>(json['appStoreUrl']),
      googlePlayUrl: serializer.fromJson<String?>(json['googlePlayUrl']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'appId': serializer.toJson<String>(appId),
      'name': serializer.toJson<String>(name),
      'source': serializer.toJson<String>(source),
      'medium': serializer.toJson<String>(medium),
      'note': serializer.toJson<String?>(note),
      'appStoreUrl': serializer.toJson<String?>(appStoreUrl),
      'googlePlayUrl': serializer.toJson<String?>(googlePlayUrl),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CampaignRow copyWith({
    String? appId,
    String? name,
    String? source,
    String? medium,
    Value<String?> note = const Value.absent(),
    Value<String?> appStoreUrl = const Value.absent(),
    Value<String?> googlePlayUrl = const Value.absent(),
    DateTime? createdAt,
  }) => CampaignRow(
    appId: appId ?? this.appId,
    name: name ?? this.name,
    source: source ?? this.source,
    medium: medium ?? this.medium,
    note: note.present ? note.value : this.note,
    appStoreUrl: appStoreUrl.present ? appStoreUrl.value : this.appStoreUrl,
    googlePlayUrl: googlePlayUrl.present ? googlePlayUrl.value : this.googlePlayUrl,
    createdAt: createdAt ?? this.createdAt,
  );
  CampaignRow copyWithCompanion(CampaignsCompanion data) {
    return CampaignRow(
      appId: data.appId.present ? data.appId.value : this.appId,
      name: data.name.present ? data.name.value : this.name,
      source: data.source.present ? data.source.value : this.source,
      medium: data.medium.present ? data.medium.value : this.medium,
      note: data.note.present ? data.note.value : this.note,
      appStoreUrl: data.appStoreUrl.present ? data.appStoreUrl.value : this.appStoreUrl,
      googlePlayUrl: data.googlePlayUrl.present ? data.googlePlayUrl.value : this.googlePlayUrl,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CampaignRow(')
          ..write('appId: $appId, ')
          ..write('name: $name, ')
          ..write('source: $source, ')
          ..write('medium: $medium, ')
          ..write('note: $note, ')
          ..write('appStoreUrl: $appStoreUrl, ')
          ..write('googlePlayUrl: $googlePlayUrl, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(appId, name, source, medium, note, appStoreUrl, googlePlayUrl, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CampaignRow &&
          other.appId == this.appId &&
          other.name == this.name &&
          other.source == this.source &&
          other.medium == this.medium &&
          other.note == this.note &&
          other.appStoreUrl == this.appStoreUrl &&
          other.googlePlayUrl == this.googlePlayUrl &&
          other.createdAt == this.createdAt);
}

class CampaignsCompanion extends UpdateCompanion<CampaignRow> {
  final Value<String> appId;
  final Value<String> name;
  final Value<String> source;
  final Value<String> medium;
  final Value<String?> note;
  final Value<String?> appStoreUrl;
  final Value<String?> googlePlayUrl;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CampaignsCompanion({
    this.appId = const Value.absent(),
    this.name = const Value.absent(),
    this.source = const Value.absent(),
    this.medium = const Value.absent(),
    this.note = const Value.absent(),
    this.appStoreUrl = const Value.absent(),
    this.googlePlayUrl = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CampaignsCompanion.insert({
    required String appId,
    required String name,
    required String source,
    required String medium,
    this.note = const Value.absent(),
    this.appStoreUrl = const Value.absent(),
    this.googlePlayUrl = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : appId = Value(appId),
       name = Value(name),
       source = Value(source),
       medium = Value(medium),
       createdAt = Value(createdAt);
  static Insertable<CampaignRow> custom({
    Expression<String>? appId,
    Expression<String>? name,
    Expression<String>? source,
    Expression<String>? medium,
    Expression<String>? note,
    Expression<String>? appStoreUrl,
    Expression<String>? googlePlayUrl,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (appId != null) 'app_id': appId,
      if (name != null) 'name': name,
      if (source != null) 'source': source,
      if (medium != null) 'medium': medium,
      if (note != null) 'note': note,
      if (appStoreUrl != null) 'app_store_url': appStoreUrl,
      if (googlePlayUrl != null) 'google_play_url': googlePlayUrl,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CampaignsCompanion copyWith({
    Value<String>? appId,
    Value<String>? name,
    Value<String>? source,
    Value<String>? medium,
    Value<String?>? note,
    Value<String?>? appStoreUrl,
    Value<String?>? googlePlayUrl,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CampaignsCompanion(
      appId: appId ?? this.appId,
      name: name ?? this.name,
      source: source ?? this.source,
      medium: medium ?? this.medium,
      note: note ?? this.note,
      appStoreUrl: appStoreUrl ?? this.appStoreUrl,
      googlePlayUrl: googlePlayUrl ?? this.googlePlayUrl,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (appId.present) {
      map['app_id'] = Variable<String>(appId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (medium.present) {
      map['medium'] = Variable<String>(medium.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (appStoreUrl.present) {
      map['app_store_url'] = Variable<String>(appStoreUrl.value);
    }
    if (googlePlayUrl.present) {
      map['google_play_url'] = Variable<String>(googlePlayUrl.value);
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
    return (StringBuffer('CampaignsCompanion(')
          ..write('appId: $appId, ')
          ..write('name: $name, ')
          ..write('source: $source, ')
          ..write('medium: $medium, ')
          ..write('note: $note, ')
          ..write('appStoreUrl: $appStoreUrl, ')
          ..write('googlePlayUrl: $googlePlayUrl, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CampaignResultsTable extends CampaignResults with TableInfo<$CampaignResultsTable, CampaignResultRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CampaignResultsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _campaignMeta = const VerificationMeta('campaign');
  @override
  late final GeneratedColumn<String> campaign = GeneratedColumn<String>(
    'campaign',
    aliasedName,
    false,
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
  ).withConverter<Channel>($CampaignResultsTable.$converterchannel);
  static const VerificationMeta _pageViewsMeta = const VerificationMeta('pageViews');
  @override
  late final GeneratedColumn<int> pageViews = GeneratedColumn<int>(
    'page_views',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _downloadsMeta = const VerificationMeta('downloads');
  @override
  late final GeneratedColumn<int> downloads = GeneratedColumn<int>(
    'downloads',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revenueMicrosMeta = const VerificationMeta('revenueMicros');
  @override
  late final GeneratedColumn<int> revenueMicros = GeneratedColumn<int>(
    'revenue_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reportCurrencyMeta = const VerificationMeta('reportCurrency');
  @override
  late final GeneratedColumn<String> reportCurrency = GeneratedColumn<String>(
    'report_currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revenueConvertedMicrosMeta = const VerificationMeta('revenueConvertedMicros');
  @override
  late final GeneratedColumn<int> revenueConvertedMicros = GeneratedColumn<int>(
    'revenue_converted_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    day,
    appId,
    campaign,
    channel,
    pageViews,
    downloads,
    revenueMicros,
    currency,
    reportCurrency,
    revenueConvertedMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'campaign_results';
  @override
  VerificationContext validateIntegrity(Insertable<CampaignResultRow> instance, {bool isInserting = false}) {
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
    if (data.containsKey('campaign')) {
      context.handle(_campaignMeta, campaign.isAcceptableOrUnknown(data['campaign']!, _campaignMeta));
    } else if (isInserting) {
      context.missing(_campaignMeta);
    }
    if (data.containsKey('page_views')) {
      context.handle(_pageViewsMeta, pageViews.isAcceptableOrUnknown(data['page_views']!, _pageViewsMeta));
    }
    if (data.containsKey('downloads')) {
      context.handle(_downloadsMeta, downloads.isAcceptableOrUnknown(data['downloads']!, _downloadsMeta));
    }
    if (data.containsKey('revenue_micros')) {
      context.handle(
        _revenueMicrosMeta,
        revenueMicros.isAcceptableOrUnknown(data['revenue_micros']!, _revenueMicrosMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta, currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('report_currency')) {
      context.handle(
        _reportCurrencyMeta,
        reportCurrency.isAcceptableOrUnknown(data['report_currency']!, _reportCurrencyMeta),
      );
    }
    if (data.containsKey('revenue_converted_micros')) {
      context.handle(
        _revenueConvertedMicrosMeta,
        revenueConvertedMicros.isAcceptableOrUnknown(data['revenue_converted_micros']!, _revenueConvertedMicrosMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {appId, campaign, channel, day};
  @override
  CampaignResultRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CampaignResultRow(
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      appId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_id'])!,
      campaign: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}campaign'])!,
      channel: $CampaignResultsTable.$converterchannel.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}channel'])!,
      ),
      pageViews: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}page_views']),
      downloads: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}downloads']),
      revenueMicros: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revenue_micros']),
      currency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}currency']),
      reportCurrency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}report_currency']),
      revenueConvertedMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revenue_converted_micros'],
      ),
    );
  }

  @override
  $CampaignResultsTable createAlias(String alias) {
    return $CampaignResultsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Channel, String, String> $converterchannel = const EnumNameConverter<Channel>(
    Channel.values,
  );
}

class CampaignResultRow extends DataClass implements Insertable<CampaignResultRow> {
  final String day;
  final String appId;
  final String campaign;
  final Channel channel;
  final int? pageViews;

  /// First-time downloads on the App Store, first opens on Google Play.
  final int? downloads;

  /// Revenue from users the campaign acquired, as the service reports it.
  final int? revenueMicros;
  final String? currency;
  final String? reportCurrency;
  final int? revenueConvertedMicros;
  const CampaignResultRow({
    required this.day,
    required this.appId,
    required this.campaign,
    required this.channel,
    this.pageViews,
    this.downloads,
    this.revenueMicros,
    this.currency,
    this.reportCurrency,
    this.revenueConvertedMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['app_id'] = Variable<String>(appId);
    map['campaign'] = Variable<String>(campaign);
    {
      map['channel'] = Variable<String>($CampaignResultsTable.$converterchannel.toSql(channel));
    }
    if (!nullToAbsent || pageViews != null) {
      map['page_views'] = Variable<int>(pageViews);
    }
    if (!nullToAbsent || downloads != null) {
      map['downloads'] = Variable<int>(downloads);
    }
    if (!nullToAbsent || revenueMicros != null) {
      map['revenue_micros'] = Variable<int>(revenueMicros);
    }
    if (!nullToAbsent || currency != null) {
      map['currency'] = Variable<String>(currency);
    }
    if (!nullToAbsent || reportCurrency != null) {
      map['report_currency'] = Variable<String>(reportCurrency);
    }
    if (!nullToAbsent || revenueConvertedMicros != null) {
      map['revenue_converted_micros'] = Variable<int>(revenueConvertedMicros);
    }
    return map;
  }

  CampaignResultsCompanion toCompanion(bool nullToAbsent) {
    return CampaignResultsCompanion(
      day: Value(day),
      appId: Value(appId),
      campaign: Value(campaign),
      channel: Value(channel),
      pageViews: pageViews == null && nullToAbsent ? const Value.absent() : Value(pageViews),
      downloads: downloads == null && nullToAbsent ? const Value.absent() : Value(downloads),
      revenueMicros: revenueMicros == null && nullToAbsent ? const Value.absent() : Value(revenueMicros),
      currency: currency == null && nullToAbsent ? const Value.absent() : Value(currency),
      reportCurrency: reportCurrency == null && nullToAbsent ? const Value.absent() : Value(reportCurrency),
      revenueConvertedMicros: revenueConvertedMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(revenueConvertedMicros),
    );
  }

  factory CampaignResultRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CampaignResultRow(
      day: serializer.fromJson<String>(json['day']),
      appId: serializer.fromJson<String>(json['appId']),
      campaign: serializer.fromJson<String>(json['campaign']),
      channel: $CampaignResultsTable.$converterchannel.fromJson(serializer.fromJson<String>(json['channel'])),
      pageViews: serializer.fromJson<int?>(json['pageViews']),
      downloads: serializer.fromJson<int?>(json['downloads']),
      revenueMicros: serializer.fromJson<int?>(json['revenueMicros']),
      currency: serializer.fromJson<String?>(json['currency']),
      reportCurrency: serializer.fromJson<String?>(json['reportCurrency']),
      revenueConvertedMicros: serializer.fromJson<int?>(json['revenueConvertedMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'appId': serializer.toJson<String>(appId),
      'campaign': serializer.toJson<String>(campaign),
      'channel': serializer.toJson<String>($CampaignResultsTable.$converterchannel.toJson(channel)),
      'pageViews': serializer.toJson<int?>(pageViews),
      'downloads': serializer.toJson<int?>(downloads),
      'revenueMicros': serializer.toJson<int?>(revenueMicros),
      'currency': serializer.toJson<String?>(currency),
      'reportCurrency': serializer.toJson<String?>(reportCurrency),
      'revenueConvertedMicros': serializer.toJson<int?>(revenueConvertedMicros),
    };
  }

  CampaignResultRow copyWith({
    String? day,
    String? appId,
    String? campaign,
    Channel? channel,
    Value<int?> pageViews = const Value.absent(),
    Value<int?> downloads = const Value.absent(),
    Value<int?> revenueMicros = const Value.absent(),
    Value<String?> currency = const Value.absent(),
    Value<String?> reportCurrency = const Value.absent(),
    Value<int?> revenueConvertedMicros = const Value.absent(),
  }) => CampaignResultRow(
    day: day ?? this.day,
    appId: appId ?? this.appId,
    campaign: campaign ?? this.campaign,
    channel: channel ?? this.channel,
    pageViews: pageViews.present ? pageViews.value : this.pageViews,
    downloads: downloads.present ? downloads.value : this.downloads,
    revenueMicros: revenueMicros.present ? revenueMicros.value : this.revenueMicros,
    currency: currency.present ? currency.value : this.currency,
    reportCurrency: reportCurrency.present ? reportCurrency.value : this.reportCurrency,
    revenueConvertedMicros: revenueConvertedMicros.present ? revenueConvertedMicros.value : this.revenueConvertedMicros,
  );
  CampaignResultRow copyWithCompanion(CampaignResultsCompanion data) {
    return CampaignResultRow(
      day: data.day.present ? data.day.value : this.day,
      appId: data.appId.present ? data.appId.value : this.appId,
      campaign: data.campaign.present ? data.campaign.value : this.campaign,
      channel: data.channel.present ? data.channel.value : this.channel,
      pageViews: data.pageViews.present ? data.pageViews.value : this.pageViews,
      downloads: data.downloads.present ? data.downloads.value : this.downloads,
      revenueMicros: data.revenueMicros.present ? data.revenueMicros.value : this.revenueMicros,
      currency: data.currency.present ? data.currency.value : this.currency,
      reportCurrency: data.reportCurrency.present ? data.reportCurrency.value : this.reportCurrency,
      revenueConvertedMicros: data.revenueConvertedMicros.present
          ? data.revenueConvertedMicros.value
          : this.revenueConvertedMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CampaignResultRow(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('campaign: $campaign, ')
          ..write('channel: $channel, ')
          ..write('pageViews: $pageViews, ')
          ..write('downloads: $downloads, ')
          ..write('revenueMicros: $revenueMicros, ')
          ..write('currency: $currency, ')
          ..write('reportCurrency: $reportCurrency, ')
          ..write('revenueConvertedMicros: $revenueConvertedMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    day,
    appId,
    campaign,
    channel,
    pageViews,
    downloads,
    revenueMicros,
    currency,
    reportCurrency,
    revenueConvertedMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CampaignResultRow &&
          other.day == this.day &&
          other.appId == this.appId &&
          other.campaign == this.campaign &&
          other.channel == this.channel &&
          other.pageViews == this.pageViews &&
          other.downloads == this.downloads &&
          other.revenueMicros == this.revenueMicros &&
          other.currency == this.currency &&
          other.reportCurrency == this.reportCurrency &&
          other.revenueConvertedMicros == this.revenueConvertedMicros);
}

class CampaignResultsCompanion extends UpdateCompanion<CampaignResultRow> {
  final Value<String> day;
  final Value<String> appId;
  final Value<String> campaign;
  final Value<Channel> channel;
  final Value<int?> pageViews;
  final Value<int?> downloads;
  final Value<int?> revenueMicros;
  final Value<String?> currency;
  final Value<String?> reportCurrency;
  final Value<int?> revenueConvertedMicros;
  final Value<int> rowid;
  const CampaignResultsCompanion({
    this.day = const Value.absent(),
    this.appId = const Value.absent(),
    this.campaign = const Value.absent(),
    this.channel = const Value.absent(),
    this.pageViews = const Value.absent(),
    this.downloads = const Value.absent(),
    this.revenueMicros = const Value.absent(),
    this.currency = const Value.absent(),
    this.reportCurrency = const Value.absent(),
    this.revenueConvertedMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CampaignResultsCompanion.insert({
    required String day,
    required String appId,
    required String campaign,
    required Channel channel,
    this.pageViews = const Value.absent(),
    this.downloads = const Value.absent(),
    this.revenueMicros = const Value.absent(),
    this.currency = const Value.absent(),
    this.reportCurrency = const Value.absent(),
    this.revenueConvertedMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       appId = Value(appId),
       campaign = Value(campaign),
       channel = Value(channel);
  static Insertable<CampaignResultRow> custom({
    Expression<String>? day,
    Expression<String>? appId,
    Expression<String>? campaign,
    Expression<String>? channel,
    Expression<int>? pageViews,
    Expression<int>? downloads,
    Expression<int>? revenueMicros,
    Expression<String>? currency,
    Expression<String>? reportCurrency,
    Expression<int>? revenueConvertedMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (appId != null) 'app_id': appId,
      if (campaign != null) 'campaign': campaign,
      if (channel != null) 'channel': channel,
      if (pageViews != null) 'page_views': pageViews,
      if (downloads != null) 'downloads': downloads,
      if (revenueMicros != null) 'revenue_micros': revenueMicros,
      if (currency != null) 'currency': currency,
      if (reportCurrency != null) 'report_currency': reportCurrency,
      if (revenueConvertedMicros != null) 'revenue_converted_micros': revenueConvertedMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CampaignResultsCompanion copyWith({
    Value<String>? day,
    Value<String>? appId,
    Value<String>? campaign,
    Value<Channel>? channel,
    Value<int?>? pageViews,
    Value<int?>? downloads,
    Value<int?>? revenueMicros,
    Value<String?>? currency,
    Value<String?>? reportCurrency,
    Value<int?>? revenueConvertedMicros,
    Value<int>? rowid,
  }) {
    return CampaignResultsCompanion(
      day: day ?? this.day,
      appId: appId ?? this.appId,
      campaign: campaign ?? this.campaign,
      channel: channel ?? this.channel,
      pageViews: pageViews ?? this.pageViews,
      downloads: downloads ?? this.downloads,
      revenueMicros: revenueMicros ?? this.revenueMicros,
      currency: currency ?? this.currency,
      reportCurrency: reportCurrency ?? this.reportCurrency,
      revenueConvertedMicros: revenueConvertedMicros ?? this.revenueConvertedMicros,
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
    if (campaign.present) {
      map['campaign'] = Variable<String>(campaign.value);
    }
    if (channel.present) {
      map['channel'] = Variable<String>($CampaignResultsTable.$converterchannel.toSql(channel.value));
    }
    if (pageViews.present) {
      map['page_views'] = Variable<int>(pageViews.value);
    }
    if (downloads.present) {
      map['downloads'] = Variable<int>(downloads.value);
    }
    if (revenueMicros.present) {
      map['revenue_micros'] = Variable<int>(revenueMicros.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (reportCurrency.present) {
      map['report_currency'] = Variable<String>(reportCurrency.value);
    }
    if (revenueConvertedMicros.present) {
      map['revenue_converted_micros'] = Variable<int>(revenueConvertedMicros.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CampaignResultsCompanion(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('campaign: $campaign, ')
          ..write('channel: $channel, ')
          ..write('pageViews: $pageViews, ')
          ..write('downloads: $downloads, ')
          ..write('revenueMicros: $revenueMicros, ')
          ..write('currency: $currency, ')
          ..write('reportCurrency: $reportCurrency, ')
          ..write('revenueConvertedMicros: $revenueConvertedMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SearchQueriesTable extends SearchQueries with TableInfo<$SearchQueriesTable, SearchQueryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SearchQueriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _propertyMeta = const VerificationMeta('property');
  @override
  late final GeneratedColumn<String> property = GeneratedColumn<String>(
    'property',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _queryMeta = const VerificationMeta('query');
  @override
  late final GeneratedColumn<String> query = GeneratedColumn<String>(
    'query',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<String> page = GeneratedColumn<String>(
    'page',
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _impressionsMeta = const VerificationMeta('impressions');
  @override
  late final GeneratedColumn<int> impressions = GeneratedColumn<int>(
    'impressions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clicksMeta = const VerificationMeta('clicks');
  @override
  late final GeneratedColumn<int> clicks = GeneratedColumn<int>(
    'clicks',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta('position');
  @override
  late final GeneratedColumn<double> position = GeneratedColumn<double>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, property, query, page, country, impressions, clicks, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'search_queries';
  @override
  VerificationContext validateIntegrity(Insertable<SearchQueryRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(_dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('property')) {
      context.handle(_propertyMeta, property.isAcceptableOrUnknown(data['property']!, _propertyMeta));
    } else if (isInserting) {
      context.missing(_propertyMeta);
    }
    if (data.containsKey('query')) {
      context.handle(_queryMeta, query.isAcceptableOrUnknown(data['query']!, _queryMeta));
    } else if (isInserting) {
      context.missing(_queryMeta);
    }
    if (data.containsKey('page')) {
      context.handle(_pageMeta, page.isAcceptableOrUnknown(data['page']!, _pageMeta));
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('country')) {
      context.handle(_countryMeta, country.isAcceptableOrUnknown(data['country']!, _countryMeta));
    } else if (isInserting) {
      context.missing(_countryMeta);
    }
    if (data.containsKey('impressions')) {
      context.handle(_impressionsMeta, impressions.isAcceptableOrUnknown(data['impressions']!, _impressionsMeta));
    } else if (isInserting) {
      context.missing(_impressionsMeta);
    }
    if (data.containsKey('clicks')) {
      context.handle(_clicksMeta, clicks.isAcceptableOrUnknown(data['clicks']!, _clicksMeta));
    } else if (isInserting) {
      context.missing(_clicksMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta, position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {property, day, query, page, country};
  @override
  SearchQueryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SearchQueryRow(
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      property: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}property'])!,
      query: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}query'])!,
      page: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}page'])!,
      country: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}country'])!,
      impressions: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}impressions'])!,
      clicks: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}clicks'])!,
      position: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}position'])!,
    );
  }

  @override
  $SearchQueriesTable createAlias(String alias) {
    return $SearchQueriesTable(attachedDatabase, alias);
  }
}

class SearchQueryRow extends DataClass implements Insertable<SearchQueryRow> {
  final String day;

  /// The Search Console property, like `sc-domain:example.com`.
  final String property;
  final String query;
  final String page;

  /// Two letters, lowercase. Empty when Search Console does not know it.
  final String country;
  final int impressions;
  final int clicks;

  /// Average position of the page for the query, 1 is the top.
  final double position;
  const SearchQueryRow({
    required this.day,
    required this.property,
    required this.query,
    required this.page,
    required this.country,
    required this.impressions,
    required this.clicks,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['property'] = Variable<String>(property);
    map['query'] = Variable<String>(query);
    map['page'] = Variable<String>(page);
    map['country'] = Variable<String>(country);
    map['impressions'] = Variable<int>(impressions);
    map['clicks'] = Variable<int>(clicks);
    map['position'] = Variable<double>(position);
    return map;
  }

  SearchQueriesCompanion toCompanion(bool nullToAbsent) {
    return SearchQueriesCompanion(
      day: Value(day),
      property: Value(property),
      query: Value(query),
      page: Value(page),
      country: Value(country),
      impressions: Value(impressions),
      clicks: Value(clicks),
      position: Value(position),
    );
  }

  factory SearchQueryRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SearchQueryRow(
      day: serializer.fromJson<String>(json['day']),
      property: serializer.fromJson<String>(json['property']),
      query: serializer.fromJson<String>(json['query']),
      page: serializer.fromJson<String>(json['page']),
      country: serializer.fromJson<String>(json['country']),
      impressions: serializer.fromJson<int>(json['impressions']),
      clicks: serializer.fromJson<int>(json['clicks']),
      position: serializer.fromJson<double>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'property': serializer.toJson<String>(property),
      'query': serializer.toJson<String>(query),
      'page': serializer.toJson<String>(page),
      'country': serializer.toJson<String>(country),
      'impressions': serializer.toJson<int>(impressions),
      'clicks': serializer.toJson<int>(clicks),
      'position': serializer.toJson<double>(position),
    };
  }

  SearchQueryRow copyWith({
    String? day,
    String? property,
    String? query,
    String? page,
    String? country,
    int? impressions,
    int? clicks,
    double? position,
  }) => SearchQueryRow(
    day: day ?? this.day,
    property: property ?? this.property,
    query: query ?? this.query,
    page: page ?? this.page,
    country: country ?? this.country,
    impressions: impressions ?? this.impressions,
    clicks: clicks ?? this.clicks,
    position: position ?? this.position,
  );
  SearchQueryRow copyWithCompanion(SearchQueriesCompanion data) {
    return SearchQueryRow(
      day: data.day.present ? data.day.value : this.day,
      property: data.property.present ? data.property.value : this.property,
      query: data.query.present ? data.query.value : this.query,
      page: data.page.present ? data.page.value : this.page,
      country: data.country.present ? data.country.value : this.country,
      impressions: data.impressions.present ? data.impressions.value : this.impressions,
      clicks: data.clicks.present ? data.clicks.value : this.clicks,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SearchQueryRow(')
          ..write('day: $day, ')
          ..write('property: $property, ')
          ..write('query: $query, ')
          ..write('page: $page, ')
          ..write('country: $country, ')
          ..write('impressions: $impressions, ')
          ..write('clicks: $clicks, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, property, query, page, country, impressions, clicks, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SearchQueryRow &&
          other.day == this.day &&
          other.property == this.property &&
          other.query == this.query &&
          other.page == this.page &&
          other.country == this.country &&
          other.impressions == this.impressions &&
          other.clicks == this.clicks &&
          other.position == this.position);
}

class SearchQueriesCompanion extends UpdateCompanion<SearchQueryRow> {
  final Value<String> day;
  final Value<String> property;
  final Value<String> query;
  final Value<String> page;
  final Value<String> country;
  final Value<int> impressions;
  final Value<int> clicks;
  final Value<double> position;
  final Value<int> rowid;
  const SearchQueriesCompanion({
    this.day = const Value.absent(),
    this.property = const Value.absent(),
    this.query = const Value.absent(),
    this.page = const Value.absent(),
    this.country = const Value.absent(),
    this.impressions = const Value.absent(),
    this.clicks = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SearchQueriesCompanion.insert({
    required String day,
    required String property,
    required String query,
    required String page,
    required String country,
    required int impressions,
    required int clicks,
    required double position,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       property = Value(property),
       query = Value(query),
       page = Value(page),
       country = Value(country),
       impressions = Value(impressions),
       clicks = Value(clicks),
       position = Value(position);
  static Insertable<SearchQueryRow> custom({
    Expression<String>? day,
    Expression<String>? property,
    Expression<String>? query,
    Expression<String>? page,
    Expression<String>? country,
    Expression<int>? impressions,
    Expression<int>? clicks,
    Expression<double>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (property != null) 'property': property,
      if (query != null) 'query': query,
      if (page != null) 'page': page,
      if (country != null) 'country': country,
      if (impressions != null) 'impressions': impressions,
      if (clicks != null) 'clicks': clicks,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SearchQueriesCompanion copyWith({
    Value<String>? day,
    Value<String>? property,
    Value<String>? query,
    Value<String>? page,
    Value<String>? country,
    Value<int>? impressions,
    Value<int>? clicks,
    Value<double>? position,
    Value<int>? rowid,
  }) {
    return SearchQueriesCompanion(
      day: day ?? this.day,
      property: property ?? this.property,
      query: query ?? this.query,
      page: page ?? this.page,
      country: country ?? this.country,
      impressions: impressions ?? this.impressions,
      clicks: clicks ?? this.clicks,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (property.present) {
      map['property'] = Variable<String>(property.value);
    }
    if (query.present) {
      map['query'] = Variable<String>(query.value);
    }
    if (page.present) {
      map['page'] = Variable<String>(page.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (impressions.present) {
      map['impressions'] = Variable<int>(impressions.value);
    }
    if (clicks.present) {
      map['clicks'] = Variable<int>(clicks.value);
    }
    if (position.present) {
      map['position'] = Variable<double>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SearchQueriesCompanion(')
          ..write('day: $day, ')
          ..write('property: $property, ')
          ..write('query: $query, ')
          ..write('page: $page, ')
          ..write('country: $country, ')
          ..write('impressions: $impressions, ')
          ..write('clicks: $clicks, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewsTable extends Reviews with TableInfo<$ReviewsTable, ReviewRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewsTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<Channel, String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Channel>($ReviewsTable.$converterchannel);
  static const VerificationMeta _reviewIdMeta = const VerificationMeta('reviewId');
  @override
  late final GeneratedColumn<String> reviewId = GeneratedColumn<String>(
    'review_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countryMeta = const VerificationMeta('country');
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta('language');
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _replyMeta = const VerificationMeta('reply');
  @override
  late final GeneratedColumn<String> reply = GeneratedColumn<String>(
    'reply',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    day,
    appId,
    channel,
    reviewId,
    rating,
    title,
    body,
    author,
    country,
    language,
    version,
    reply,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reviews';
  @override
  VerificationContext validateIntegrity(Insertable<ReviewRow> instance, {bool isInserting = false}) {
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
    if (data.containsKey('review_id')) {
      context.handle(_reviewIdMeta, reviewId.isAcceptableOrUnknown(data['review_id']!, _reviewIdMeta));
    } else if (isInserting) {
      context.missing(_reviewIdMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(_ratingMeta, rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta));
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('body')) {
      context.handle(_bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    }
    if (data.containsKey('author')) {
      context.handle(_authorMeta, author.isAcceptableOrUnknown(data['author']!, _authorMeta));
    }
    if (data.containsKey('country')) {
      context.handle(_countryMeta, country.isAcceptableOrUnknown(data['country']!, _countryMeta));
    }
    if (data.containsKey('language')) {
      context.handle(_languageMeta, language.isAcceptableOrUnknown(data['language']!, _languageMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('reply')) {
      context.handle(_replyMeta, reply.isAcceptableOrUnknown(data['reply']!, _replyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {appId, channel, reviewId};
  @override
  ReviewRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewRow(
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      appId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_id'])!,
      channel: $ReviewsTable.$converterchannel.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}channel'])!,
      ),
      reviewId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}review_id'])!,
      rating: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}rating'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title']),
      body: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}body']),
      author: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}author']),
      country: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}country']),
      language: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}language']),
      version: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}version']),
      reply: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}reply']),
    );
  }

  @override
  $ReviewsTable createAlias(String alias) {
    return $ReviewsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Channel, String, String> $converterchannel = const EnumNameConverter<Channel>(
    Channel.values,
  );
}

class ReviewRow extends DataClass implements Insertable<ReviewRow> {
  final String day;
  final String appId;
  final Channel channel;

  /// The store's id of the review.
  final String reviewId;

  /// 1 to 5 stars.
  final int rating;
  final String? title;

  /// Null on Google Play when the customer only gave stars.
  final String? body;

  /// App Store only.
  final String? author;

  /// Two letters, lowercase. App Store only.
  final String? country;

  /// Two letters. Google Play only.
  final String? language;

  /// The app version reviewed. Google Play only.
  final String? version;

  /// The developer's answer.
  final String? reply;
  const ReviewRow({
    required this.day,
    required this.appId,
    required this.channel,
    required this.reviewId,
    required this.rating,
    this.title,
    this.body,
    this.author,
    this.country,
    this.language,
    this.version,
    this.reply,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['app_id'] = Variable<String>(appId);
    {
      map['channel'] = Variable<String>($ReviewsTable.$converterchannel.toSql(channel));
    }
    map['review_id'] = Variable<String>(reviewId);
    map['rating'] = Variable<int>(rating);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || body != null) {
      map['body'] = Variable<String>(body);
    }
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    if (!nullToAbsent || country != null) {
      map['country'] = Variable<String>(country);
    }
    if (!nullToAbsent || language != null) {
      map['language'] = Variable<String>(language);
    }
    if (!nullToAbsent || version != null) {
      map['version'] = Variable<String>(version);
    }
    if (!nullToAbsent || reply != null) {
      map['reply'] = Variable<String>(reply);
    }
    return map;
  }

  ReviewsCompanion toCompanion(bool nullToAbsent) {
    return ReviewsCompanion(
      day: Value(day),
      appId: Value(appId),
      channel: Value(channel),
      reviewId: Value(reviewId),
      rating: Value(rating),
      title: title == null && nullToAbsent ? const Value.absent() : Value(title),
      body: body == null && nullToAbsent ? const Value.absent() : Value(body),
      author: author == null && nullToAbsent ? const Value.absent() : Value(author),
      country: country == null && nullToAbsent ? const Value.absent() : Value(country),
      language: language == null && nullToAbsent ? const Value.absent() : Value(language),
      version: version == null && nullToAbsent ? const Value.absent() : Value(version),
      reply: reply == null && nullToAbsent ? const Value.absent() : Value(reply),
    );
  }

  factory ReviewRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewRow(
      day: serializer.fromJson<String>(json['day']),
      appId: serializer.fromJson<String>(json['appId']),
      channel: $ReviewsTable.$converterchannel.fromJson(serializer.fromJson<String>(json['channel'])),
      reviewId: serializer.fromJson<String>(json['reviewId']),
      rating: serializer.fromJson<int>(json['rating']),
      title: serializer.fromJson<String?>(json['title']),
      body: serializer.fromJson<String?>(json['body']),
      author: serializer.fromJson<String?>(json['author']),
      country: serializer.fromJson<String?>(json['country']),
      language: serializer.fromJson<String?>(json['language']),
      version: serializer.fromJson<String?>(json['version']),
      reply: serializer.fromJson<String?>(json['reply']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'appId': serializer.toJson<String>(appId),
      'channel': serializer.toJson<String>($ReviewsTable.$converterchannel.toJson(channel)),
      'reviewId': serializer.toJson<String>(reviewId),
      'rating': serializer.toJson<int>(rating),
      'title': serializer.toJson<String?>(title),
      'body': serializer.toJson<String?>(body),
      'author': serializer.toJson<String?>(author),
      'country': serializer.toJson<String?>(country),
      'language': serializer.toJson<String?>(language),
      'version': serializer.toJson<String?>(version),
      'reply': serializer.toJson<String?>(reply),
    };
  }

  ReviewRow copyWith({
    String? day,
    String? appId,
    Channel? channel,
    String? reviewId,
    int? rating,
    Value<String?> title = const Value.absent(),
    Value<String?> body = const Value.absent(),
    Value<String?> author = const Value.absent(),
    Value<String?> country = const Value.absent(),
    Value<String?> language = const Value.absent(),
    Value<String?> version = const Value.absent(),
    Value<String?> reply = const Value.absent(),
  }) => ReviewRow(
    day: day ?? this.day,
    appId: appId ?? this.appId,
    channel: channel ?? this.channel,
    reviewId: reviewId ?? this.reviewId,
    rating: rating ?? this.rating,
    title: title.present ? title.value : this.title,
    body: body.present ? body.value : this.body,
    author: author.present ? author.value : this.author,
    country: country.present ? country.value : this.country,
    language: language.present ? language.value : this.language,
    version: version.present ? version.value : this.version,
    reply: reply.present ? reply.value : this.reply,
  );
  ReviewRow copyWithCompanion(ReviewsCompanion data) {
    return ReviewRow(
      day: data.day.present ? data.day.value : this.day,
      appId: data.appId.present ? data.appId.value : this.appId,
      channel: data.channel.present ? data.channel.value : this.channel,
      reviewId: data.reviewId.present ? data.reviewId.value : this.reviewId,
      rating: data.rating.present ? data.rating.value : this.rating,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      author: data.author.present ? data.author.value : this.author,
      country: data.country.present ? data.country.value : this.country,
      language: data.language.present ? data.language.value : this.language,
      version: data.version.present ? data.version.value : this.version,
      reply: data.reply.present ? data.reply.value : this.reply,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewRow(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('channel: $channel, ')
          ..write('reviewId: $reviewId, ')
          ..write('rating: $rating, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('author: $author, ')
          ..write('country: $country, ')
          ..write('language: $language, ')
          ..write('version: $version, ')
          ..write('reply: $reply')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(day, appId, channel, reviewId, rating, title, body, author, country, language, version, reply);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewRow &&
          other.day == this.day &&
          other.appId == this.appId &&
          other.channel == this.channel &&
          other.reviewId == this.reviewId &&
          other.rating == this.rating &&
          other.title == this.title &&
          other.body == this.body &&
          other.author == this.author &&
          other.country == this.country &&
          other.language == this.language &&
          other.version == this.version &&
          other.reply == this.reply);
}

class ReviewsCompanion extends UpdateCompanion<ReviewRow> {
  final Value<String> day;
  final Value<String> appId;
  final Value<Channel> channel;
  final Value<String> reviewId;
  final Value<int> rating;
  final Value<String?> title;
  final Value<String?> body;
  final Value<String?> author;
  final Value<String?> country;
  final Value<String?> language;
  final Value<String?> version;
  final Value<String?> reply;
  final Value<int> rowid;
  const ReviewsCompanion({
    this.day = const Value.absent(),
    this.appId = const Value.absent(),
    this.channel = const Value.absent(),
    this.reviewId = const Value.absent(),
    this.rating = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.author = const Value.absent(),
    this.country = const Value.absent(),
    this.language = const Value.absent(),
    this.version = const Value.absent(),
    this.reply = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewsCompanion.insert({
    required String day,
    required String appId,
    required Channel channel,
    required String reviewId,
    required int rating,
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.author = const Value.absent(),
    this.country = const Value.absent(),
    this.language = const Value.absent(),
    this.version = const Value.absent(),
    this.reply = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       appId = Value(appId),
       channel = Value(channel),
       reviewId = Value(reviewId),
       rating = Value(rating);
  static Insertable<ReviewRow> custom({
    Expression<String>? day,
    Expression<String>? appId,
    Expression<String>? channel,
    Expression<String>? reviewId,
    Expression<int>? rating,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? author,
    Expression<String>? country,
    Expression<String>? language,
    Expression<String>? version,
    Expression<String>? reply,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (appId != null) 'app_id': appId,
      if (channel != null) 'channel': channel,
      if (reviewId != null) 'review_id': reviewId,
      if (rating != null) 'rating': rating,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (author != null) 'author': author,
      if (country != null) 'country': country,
      if (language != null) 'language': language,
      if (version != null) 'version': version,
      if (reply != null) 'reply': reply,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewsCompanion copyWith({
    Value<String>? day,
    Value<String>? appId,
    Value<Channel>? channel,
    Value<String>? reviewId,
    Value<int>? rating,
    Value<String?>? title,
    Value<String?>? body,
    Value<String?>? author,
    Value<String?>? country,
    Value<String?>? language,
    Value<String?>? version,
    Value<String?>? reply,
    Value<int>? rowid,
  }) {
    return ReviewsCompanion(
      day: day ?? this.day,
      appId: appId ?? this.appId,
      channel: channel ?? this.channel,
      reviewId: reviewId ?? this.reviewId,
      rating: rating ?? this.rating,
      title: title ?? this.title,
      body: body ?? this.body,
      author: author ?? this.author,
      country: country ?? this.country,
      language: language ?? this.language,
      version: version ?? this.version,
      reply: reply ?? this.reply,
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
    if (channel.present) {
      map['channel'] = Variable<String>($ReviewsTable.$converterchannel.toSql(channel.value));
    }
    if (reviewId.present) {
      map['review_id'] = Variable<String>(reviewId.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (reply.present) {
      map['reply'] = Variable<String>(reply.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewsCompanion(')
          ..write('day: $day, ')
          ..write('appId: $appId, ')
          ..write('channel: $channel, ')
          ..write('reviewId: $reviewId, ')
          ..write('rating: $rating, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('author: $author, ')
          ..write('country: $country, ')
          ..write('language: $language, ')
          ..write('version: $version, ')
          ..write('reply: $reply, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AiSearchPagesTable extends AiSearchPages with TableInfo<$AiSearchPagesTable, AiSearchPageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiSearchPagesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _propertyMeta = const VerificationMeta('property');
  @override
  late final GeneratedColumn<String> property = GeneratedColumn<String>(
    'property',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<String> page = GeneratedColumn<String>(
    'page',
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _impressionsMeta = const VerificationMeta('impressions');
  @override
  late final GeneratedColumn<int> impressions = GeneratedColumn<int>(
    'impressions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clicksMeta = const VerificationMeta('clicks');
  @override
  late final GeneratedColumn<int> clicks = GeneratedColumn<int>(
    'clicks',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, property, page, country, impressions, clicks];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_search_pages';
  @override
  VerificationContext validateIntegrity(Insertable<AiSearchPageRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(_dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('property')) {
      context.handle(_propertyMeta, property.isAcceptableOrUnknown(data['property']!, _propertyMeta));
    } else if (isInserting) {
      context.missing(_propertyMeta);
    }
    if (data.containsKey('page')) {
      context.handle(_pageMeta, page.isAcceptableOrUnknown(data['page']!, _pageMeta));
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('country')) {
      context.handle(_countryMeta, country.isAcceptableOrUnknown(data['country']!, _countryMeta));
    } else if (isInserting) {
      context.missing(_countryMeta);
    }
    if (data.containsKey('impressions')) {
      context.handle(_impressionsMeta, impressions.isAcceptableOrUnknown(data['impressions']!, _impressionsMeta));
    } else if (isInserting) {
      context.missing(_impressionsMeta);
    }
    if (data.containsKey('clicks')) {
      context.handle(_clicksMeta, clicks.isAcceptableOrUnknown(data['clicks']!, _clicksMeta));
    } else if (isInserting) {
      context.missing(_clicksMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {property, day, page, country};
  @override
  AiSearchPageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiSearchPageRow(
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      property: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}property'])!,
      page: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}page'])!,
      country: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}country'])!,
      impressions: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}impressions'])!,
      clicks: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}clicks'])!,
    );
  }

  @override
  $AiSearchPagesTable createAlias(String alias) {
    return $AiSearchPagesTable(attachedDatabase, alias);
  }
}

class AiSearchPageRow extends DataClass implements Insertable<AiSearchPageRow> {
  final String day;

  /// The Search Console property, like `sc-domain:example.com`.
  final String property;
  final String page;

  /// Two letters, lowercase. Empty when Search Console does not know it.
  final String country;
  final int impressions;
  final int clicks;
  const AiSearchPageRow({
    required this.day,
    required this.property,
    required this.page,
    required this.country,
    required this.impressions,
    required this.clicks,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['property'] = Variable<String>(property);
    map['page'] = Variable<String>(page);
    map['country'] = Variable<String>(country);
    map['impressions'] = Variable<int>(impressions);
    map['clicks'] = Variable<int>(clicks);
    return map;
  }

  AiSearchPagesCompanion toCompanion(bool nullToAbsent) {
    return AiSearchPagesCompanion(
      day: Value(day),
      property: Value(property),
      page: Value(page),
      country: Value(country),
      impressions: Value(impressions),
      clicks: Value(clicks),
    );
  }

  factory AiSearchPageRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiSearchPageRow(
      day: serializer.fromJson<String>(json['day']),
      property: serializer.fromJson<String>(json['property']),
      page: serializer.fromJson<String>(json['page']),
      country: serializer.fromJson<String>(json['country']),
      impressions: serializer.fromJson<int>(json['impressions']),
      clicks: serializer.fromJson<int>(json['clicks']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'property': serializer.toJson<String>(property),
      'page': serializer.toJson<String>(page),
      'country': serializer.toJson<String>(country),
      'impressions': serializer.toJson<int>(impressions),
      'clicks': serializer.toJson<int>(clicks),
    };
  }

  AiSearchPageRow copyWith({
    String? day,
    String? property,
    String? page,
    String? country,
    int? impressions,
    int? clicks,
  }) => AiSearchPageRow(
    day: day ?? this.day,
    property: property ?? this.property,
    page: page ?? this.page,
    country: country ?? this.country,
    impressions: impressions ?? this.impressions,
    clicks: clicks ?? this.clicks,
  );
  AiSearchPageRow copyWithCompanion(AiSearchPagesCompanion data) {
    return AiSearchPageRow(
      day: data.day.present ? data.day.value : this.day,
      property: data.property.present ? data.property.value : this.property,
      page: data.page.present ? data.page.value : this.page,
      country: data.country.present ? data.country.value : this.country,
      impressions: data.impressions.present ? data.impressions.value : this.impressions,
      clicks: data.clicks.present ? data.clicks.value : this.clicks,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiSearchPageRow(')
          ..write('day: $day, ')
          ..write('property: $property, ')
          ..write('page: $page, ')
          ..write('country: $country, ')
          ..write('impressions: $impressions, ')
          ..write('clicks: $clicks')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, property, page, country, impressions, clicks);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiSearchPageRow &&
          other.day == this.day &&
          other.property == this.property &&
          other.page == this.page &&
          other.country == this.country &&
          other.impressions == this.impressions &&
          other.clicks == this.clicks);
}

class AiSearchPagesCompanion extends UpdateCompanion<AiSearchPageRow> {
  final Value<String> day;
  final Value<String> property;
  final Value<String> page;
  final Value<String> country;
  final Value<int> impressions;
  final Value<int> clicks;
  final Value<int> rowid;
  const AiSearchPagesCompanion({
    this.day = const Value.absent(),
    this.property = const Value.absent(),
    this.page = const Value.absent(),
    this.country = const Value.absent(),
    this.impressions = const Value.absent(),
    this.clicks = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AiSearchPagesCompanion.insert({
    required String day,
    required String property,
    required String page,
    required String country,
    required int impressions,
    required int clicks,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       property = Value(property),
       page = Value(page),
       country = Value(country),
       impressions = Value(impressions),
       clicks = Value(clicks);
  static Insertable<AiSearchPageRow> custom({
    Expression<String>? day,
    Expression<String>? property,
    Expression<String>? page,
    Expression<String>? country,
    Expression<int>? impressions,
    Expression<int>? clicks,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (property != null) 'property': property,
      if (page != null) 'page': page,
      if (country != null) 'country': country,
      if (impressions != null) 'impressions': impressions,
      if (clicks != null) 'clicks': clicks,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AiSearchPagesCompanion copyWith({
    Value<String>? day,
    Value<String>? property,
    Value<String>? page,
    Value<String>? country,
    Value<int>? impressions,
    Value<int>? clicks,
    Value<int>? rowid,
  }) {
    return AiSearchPagesCompanion(
      day: day ?? this.day,
      property: property ?? this.property,
      page: page ?? this.page,
      country: country ?? this.country,
      impressions: impressions ?? this.impressions,
      clicks: clicks ?? this.clicks,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (property.present) {
      map['property'] = Variable<String>(property.value);
    }
    if (page.present) {
      map['page'] = Variable<String>(page.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (impressions.present) {
      map['impressions'] = Variable<int>(impressions.value);
    }
    if (clicks.present) {
      map['clicks'] = Variable<int>(clicks.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiSearchPagesCompanion(')
          ..write('day: $day, ')
          ..write('property: $property, ')
          ..write('page: $page, ')
          ..write('country: $country, ')
          ..write('impressions: $impressions, ')
          ..write('clicks: $clicks, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PageIndexStatusesTable extends PageIndexStatuses with TableInfo<$PageIndexStatusesTable, PageIndexRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PageIndexStatusesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _propertyMeta = const VerificationMeta('property');
  @override
  late final GeneratedColumn<String> property = GeneratedColumn<String>(
    'property',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _knownSinceMeta = const VerificationMeta('knownSince');
  @override
  late final GeneratedColumn<DateTime> knownSince = GeneratedColumn<DateTime>(
    'known_since',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta('checkedAt');
  @override
  late final GeneratedColumn<DateTime> checkedAt = GeneratedColumn<DateTime>(
    'checked_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verdictMeta = const VerificationMeta('verdict');
  @override
  late final GeneratedColumn<String> verdict = GeneratedColumn<String>(
    'verdict',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverageMeta = const VerificationMeta('coverage');
  @override
  late final GeneratedColumn<String> coverage = GeneratedColumn<String>(
    'coverage',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastCrawlAtMeta = const VerificationMeta('lastCrawlAt');
  @override
  late final GeneratedColumn<DateTime> lastCrawlAt = GeneratedColumn<DateTime>(
    'last_crawl_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [property, url, knownSince, checkedAt, verdict, coverage, lastCrawlAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'page_index_statuses';
  @override
  VerificationContext validateIntegrity(Insertable<PageIndexRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('property')) {
      context.handle(_propertyMeta, property.isAcceptableOrUnknown(data['property']!, _propertyMeta));
    } else if (isInserting) {
      context.missing(_propertyMeta);
    }
    if (data.containsKey('url')) {
      context.handle(_urlMeta, url.isAcceptableOrUnknown(data['url']!, _urlMeta));
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('known_since')) {
      context.handle(_knownSinceMeta, knownSince.isAcceptableOrUnknown(data['known_since']!, _knownSinceMeta));
    } else if (isInserting) {
      context.missing(_knownSinceMeta);
    }
    if (data.containsKey('checked_at')) {
      context.handle(_checkedAtMeta, checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta));
    }
    if (data.containsKey('verdict')) {
      context.handle(_verdictMeta, verdict.isAcceptableOrUnknown(data['verdict']!, _verdictMeta));
    }
    if (data.containsKey('coverage')) {
      context.handle(_coverageMeta, coverage.isAcceptableOrUnknown(data['coverage']!, _coverageMeta));
    }
    if (data.containsKey('last_crawl_at')) {
      context.handle(_lastCrawlAtMeta, lastCrawlAt.isAcceptableOrUnknown(data['last_crawl_at']!, _lastCrawlAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {property, url};
  @override
  PageIndexRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PageIndexRow(
      property: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}property'])!,
      url: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}url'])!,
      knownSince: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}known_since'])!,
      checkedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}checked_at']),
      verdict: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}verdict']),
      coverage: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}coverage']),
      lastCrawlAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}last_crawl_at']),
    );
  }

  @override
  $PageIndexStatusesTable createAlias(String alias) {
    return $PageIndexStatusesTable(attachedDatabase, alias);
  }
}

class PageIndexRow extends DataClass implements Insertable<PageIndexRow> {
  final String property;
  final String url;

  /// When the page appeared: the earliest of its sitemap dates and the
  /// first time Kestrel saw it.
  final DateTime knownSince;

  /// Null until Google was asked about the page.
  final DateTime? checkedAt;

  /// Google's verdict, like `PASS` or `NEUTRAL`.
  final String? verdict;

  /// Google's explanation, like "Crawled - currently not indexed".
  final String? coverage;
  final DateTime? lastCrawlAt;
  const PageIndexRow({
    required this.property,
    required this.url,
    required this.knownSince,
    this.checkedAt,
    this.verdict,
    this.coverage,
    this.lastCrawlAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['property'] = Variable<String>(property);
    map['url'] = Variable<String>(url);
    map['known_since'] = Variable<DateTime>(knownSince);
    if (!nullToAbsent || checkedAt != null) {
      map['checked_at'] = Variable<DateTime>(checkedAt);
    }
    if (!nullToAbsent || verdict != null) {
      map['verdict'] = Variable<String>(verdict);
    }
    if (!nullToAbsent || coverage != null) {
      map['coverage'] = Variable<String>(coverage);
    }
    if (!nullToAbsent || lastCrawlAt != null) {
      map['last_crawl_at'] = Variable<DateTime>(lastCrawlAt);
    }
    return map;
  }

  PageIndexStatusesCompanion toCompanion(bool nullToAbsent) {
    return PageIndexStatusesCompanion(
      property: Value(property),
      url: Value(url),
      knownSince: Value(knownSince),
      checkedAt: checkedAt == null && nullToAbsent ? const Value.absent() : Value(checkedAt),
      verdict: verdict == null && nullToAbsent ? const Value.absent() : Value(verdict),
      coverage: coverage == null && nullToAbsent ? const Value.absent() : Value(coverage),
      lastCrawlAt: lastCrawlAt == null && nullToAbsent ? const Value.absent() : Value(lastCrawlAt),
    );
  }

  factory PageIndexRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PageIndexRow(
      property: serializer.fromJson<String>(json['property']),
      url: serializer.fromJson<String>(json['url']),
      knownSince: serializer.fromJson<DateTime>(json['knownSince']),
      checkedAt: serializer.fromJson<DateTime?>(json['checkedAt']),
      verdict: serializer.fromJson<String?>(json['verdict']),
      coverage: serializer.fromJson<String?>(json['coverage']),
      lastCrawlAt: serializer.fromJson<DateTime?>(json['lastCrawlAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'property': serializer.toJson<String>(property),
      'url': serializer.toJson<String>(url),
      'knownSince': serializer.toJson<DateTime>(knownSince),
      'checkedAt': serializer.toJson<DateTime?>(checkedAt),
      'verdict': serializer.toJson<String?>(verdict),
      'coverage': serializer.toJson<String?>(coverage),
      'lastCrawlAt': serializer.toJson<DateTime?>(lastCrawlAt),
    };
  }

  PageIndexRow copyWith({
    String? property,
    String? url,
    DateTime? knownSince,
    Value<DateTime?> checkedAt = const Value.absent(),
    Value<String?> verdict = const Value.absent(),
    Value<String?> coverage = const Value.absent(),
    Value<DateTime?> lastCrawlAt = const Value.absent(),
  }) => PageIndexRow(
    property: property ?? this.property,
    url: url ?? this.url,
    knownSince: knownSince ?? this.knownSince,
    checkedAt: checkedAt.present ? checkedAt.value : this.checkedAt,
    verdict: verdict.present ? verdict.value : this.verdict,
    coverage: coverage.present ? coverage.value : this.coverage,
    lastCrawlAt: lastCrawlAt.present ? lastCrawlAt.value : this.lastCrawlAt,
  );
  PageIndexRow copyWithCompanion(PageIndexStatusesCompanion data) {
    return PageIndexRow(
      property: data.property.present ? data.property.value : this.property,
      url: data.url.present ? data.url.value : this.url,
      knownSince: data.knownSince.present ? data.knownSince.value : this.knownSince,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
      verdict: data.verdict.present ? data.verdict.value : this.verdict,
      coverage: data.coverage.present ? data.coverage.value : this.coverage,
      lastCrawlAt: data.lastCrawlAt.present ? data.lastCrawlAt.value : this.lastCrawlAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PageIndexRow(')
          ..write('property: $property, ')
          ..write('url: $url, ')
          ..write('knownSince: $knownSince, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('verdict: $verdict, ')
          ..write('coverage: $coverage, ')
          ..write('lastCrawlAt: $lastCrawlAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(property, url, knownSince, checkedAt, verdict, coverage, lastCrawlAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PageIndexRow &&
          other.property == this.property &&
          other.url == this.url &&
          other.knownSince == this.knownSince &&
          other.checkedAt == this.checkedAt &&
          other.verdict == this.verdict &&
          other.coverage == this.coverage &&
          other.lastCrawlAt == this.lastCrawlAt);
}

class PageIndexStatusesCompanion extends UpdateCompanion<PageIndexRow> {
  final Value<String> property;
  final Value<String> url;
  final Value<DateTime> knownSince;
  final Value<DateTime?> checkedAt;
  final Value<String?> verdict;
  final Value<String?> coverage;
  final Value<DateTime?> lastCrawlAt;
  final Value<int> rowid;
  const PageIndexStatusesCompanion({
    this.property = const Value.absent(),
    this.url = const Value.absent(),
    this.knownSince = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.verdict = const Value.absent(),
    this.coverage = const Value.absent(),
    this.lastCrawlAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PageIndexStatusesCompanion.insert({
    required String property,
    required String url,
    required DateTime knownSince,
    this.checkedAt = const Value.absent(),
    this.verdict = const Value.absent(),
    this.coverage = const Value.absent(),
    this.lastCrawlAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : property = Value(property),
       url = Value(url),
       knownSince = Value(knownSince);
  static Insertable<PageIndexRow> custom({
    Expression<String>? property,
    Expression<String>? url,
    Expression<DateTime>? knownSince,
    Expression<DateTime>? checkedAt,
    Expression<String>? verdict,
    Expression<String>? coverage,
    Expression<DateTime>? lastCrawlAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (property != null) 'property': property,
      if (url != null) 'url': url,
      if (knownSince != null) 'known_since': knownSince,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (verdict != null) 'verdict': verdict,
      if (coverage != null) 'coverage': coverage,
      if (lastCrawlAt != null) 'last_crawl_at': lastCrawlAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PageIndexStatusesCompanion copyWith({
    Value<String>? property,
    Value<String>? url,
    Value<DateTime>? knownSince,
    Value<DateTime?>? checkedAt,
    Value<String?>? verdict,
    Value<String?>? coverage,
    Value<DateTime?>? lastCrawlAt,
    Value<int>? rowid,
  }) {
    return PageIndexStatusesCompanion(
      property: property ?? this.property,
      url: url ?? this.url,
      knownSince: knownSince ?? this.knownSince,
      checkedAt: checkedAt ?? this.checkedAt,
      verdict: verdict ?? this.verdict,
      coverage: coverage ?? this.coverage,
      lastCrawlAt: lastCrawlAt ?? this.lastCrawlAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (property.present) {
      map['property'] = Variable<String>(property.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (knownSince.present) {
      map['known_since'] = Variable<DateTime>(knownSince.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<DateTime>(checkedAt.value);
    }
    if (verdict.present) {
      map['verdict'] = Variable<String>(verdict.value);
    }
    if (coverage.present) {
      map['coverage'] = Variable<String>(coverage.value);
    }
    if (lastCrawlAt.present) {
      map['last_crawl_at'] = Variable<DateTime>(lastCrawlAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PageIndexStatusesCompanion(')
          ..write('property: $property, ')
          ..write('url: $url, ')
          ..write('knownSince: $knownSince, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('verdict: $verdict, ')
          ..write('coverage: $coverage, ')
          ..write('lastCrawlAt: $lastCrawlAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SitemapSubmissionsTable extends SitemapSubmissions
    with TableInfo<$SitemapSubmissionsTable, SitemapSubmissionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SitemapSubmissionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _propertyMeta = const VerificationMeta('property');
  @override
  late final GeneratedColumn<String> property = GeneratedColumn<String>(
    'property',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sitemapMeta = const VerificationMeta('sitemap');
  @override
  late final GeneratedColumn<String> sitemap = GeneratedColumn<String>(
    'sitemap',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta('contentHash');
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _submittedAtMeta = const VerificationMeta('submittedAt');
  @override
  late final GeneratedColumn<DateTime> submittedAt = GeneratedColumn<DateTime>(
    'submitted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [property, sitemap, contentHash, submittedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sitemap_submissions';
  @override
  VerificationContext validateIntegrity(Insertable<SitemapSubmissionRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('property')) {
      context.handle(_propertyMeta, property.isAcceptableOrUnknown(data['property']!, _propertyMeta));
    } else if (isInserting) {
      context.missing(_propertyMeta);
    }
    if (data.containsKey('sitemap')) {
      context.handle(_sitemapMeta, sitemap.isAcceptableOrUnknown(data['sitemap']!, _sitemapMeta));
    } else if (isInserting) {
      context.missing(_sitemapMeta);
    }
    if (data.containsKey('content_hash')) {
      context.handle(_contentHashMeta, contentHash.isAcceptableOrUnknown(data['content_hash']!, _contentHashMeta));
    } else if (isInserting) {
      context.missing(_contentHashMeta);
    }
    if (data.containsKey('submitted_at')) {
      context.handle(_submittedAtMeta, submittedAt.isAcceptableOrUnknown(data['submitted_at']!, _submittedAtMeta));
    } else if (isInserting) {
      context.missing(_submittedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {property, sitemap};
  @override
  SitemapSubmissionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SitemapSubmissionRow(
      property: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}property'])!,
      sitemap: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}sitemap'])!,
      contentHash: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}content_hash'])!,
      submittedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}submitted_at'])!,
    );
  }

  @override
  $SitemapSubmissionsTable createAlias(String alias) {
    return $SitemapSubmissionsTable(attachedDatabase, alias);
  }
}

class SitemapSubmissionRow extends DataClass implements Insertable<SitemapSubmissionRow> {
  final String property;
  final String sitemap;

  /// A hash of the sitemap's pages and dates, to notice changes.
  final String contentHash;
  final DateTime submittedAt;
  const SitemapSubmissionRow({
    required this.property,
    required this.sitemap,
    required this.contentHash,
    required this.submittedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['property'] = Variable<String>(property);
    map['sitemap'] = Variable<String>(sitemap);
    map['content_hash'] = Variable<String>(contentHash);
    map['submitted_at'] = Variable<DateTime>(submittedAt);
    return map;
  }

  SitemapSubmissionsCompanion toCompanion(bool nullToAbsent) {
    return SitemapSubmissionsCompanion(
      property: Value(property),
      sitemap: Value(sitemap),
      contentHash: Value(contentHash),
      submittedAt: Value(submittedAt),
    );
  }

  factory SitemapSubmissionRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SitemapSubmissionRow(
      property: serializer.fromJson<String>(json['property']),
      sitemap: serializer.fromJson<String>(json['sitemap']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
      submittedAt: serializer.fromJson<DateTime>(json['submittedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'property': serializer.toJson<String>(property),
      'sitemap': serializer.toJson<String>(sitemap),
      'contentHash': serializer.toJson<String>(contentHash),
      'submittedAt': serializer.toJson<DateTime>(submittedAt),
    };
  }

  SitemapSubmissionRow copyWith({String? property, String? sitemap, String? contentHash, DateTime? submittedAt}) =>
      SitemapSubmissionRow(
        property: property ?? this.property,
        sitemap: sitemap ?? this.sitemap,
        contentHash: contentHash ?? this.contentHash,
        submittedAt: submittedAt ?? this.submittedAt,
      );
  SitemapSubmissionRow copyWithCompanion(SitemapSubmissionsCompanion data) {
    return SitemapSubmissionRow(
      property: data.property.present ? data.property.value : this.property,
      sitemap: data.sitemap.present ? data.sitemap.value : this.sitemap,
      contentHash: data.contentHash.present ? data.contentHash.value : this.contentHash,
      submittedAt: data.submittedAt.present ? data.submittedAt.value : this.submittedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SitemapSubmissionRow(')
          ..write('property: $property, ')
          ..write('sitemap: $sitemap, ')
          ..write('contentHash: $contentHash, ')
          ..write('submittedAt: $submittedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(property, sitemap, contentHash, submittedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SitemapSubmissionRow &&
          other.property == this.property &&
          other.sitemap == this.sitemap &&
          other.contentHash == this.contentHash &&
          other.submittedAt == this.submittedAt);
}

class SitemapSubmissionsCompanion extends UpdateCompanion<SitemapSubmissionRow> {
  final Value<String> property;
  final Value<String> sitemap;
  final Value<String> contentHash;
  final Value<DateTime> submittedAt;
  final Value<int> rowid;
  const SitemapSubmissionsCompanion({
    this.property = const Value.absent(),
    this.sitemap = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.submittedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SitemapSubmissionsCompanion.insert({
    required String property,
    required String sitemap,
    required String contentHash,
    required DateTime submittedAt,
    this.rowid = const Value.absent(),
  }) : property = Value(property),
       sitemap = Value(sitemap),
       contentHash = Value(contentHash),
       submittedAt = Value(submittedAt);
  static Insertable<SitemapSubmissionRow> custom({
    Expression<String>? property,
    Expression<String>? sitemap,
    Expression<String>? contentHash,
    Expression<DateTime>? submittedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (property != null) 'property': property,
      if (sitemap != null) 'sitemap': sitemap,
      if (contentHash != null) 'content_hash': contentHash,
      if (submittedAt != null) 'submitted_at': submittedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SitemapSubmissionsCompanion copyWith({
    Value<String>? property,
    Value<String>? sitemap,
    Value<String>? contentHash,
    Value<DateTime>? submittedAt,
    Value<int>? rowid,
  }) {
    return SitemapSubmissionsCompanion(
      property: property ?? this.property,
      sitemap: sitemap ?? this.sitemap,
      contentHash: contentHash ?? this.contentHash,
      submittedAt: submittedAt ?? this.submittedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (property.present) {
      map['property'] = Variable<String>(property.value);
    }
    if (sitemap.present) {
      map['sitemap'] = Variable<String>(sitemap.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (submittedAt.present) {
      map['submitted_at'] = Variable<DateTime>(submittedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SitemapSubmissionsCompanion(')
          ..write('property: $property, ')
          ..write('sitemap: $sitemap, ')
          ..write('contentHash: $contentHash, ')
          ..write('submittedAt: $submittedAt, ')
          ..write('rowid: $rowid')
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
  late final $StoreMetricsTable storeMetrics = $StoreMetricsTable(this);
  late final $RevenuesTable revenues = $RevenuesTable(this);
  late final $AdRevenuesTable adRevenues = $AdRevenuesTable(this);
  late final $SubscriptionMetricsTable subscriptionMetrics = $SubscriptionMetricsTable(this);
  late final $EngagementsTable engagements = $EngagementsTable(this);
  late final $RetentionsTable retentions = $RetentionsTable(this);
  late final $AcquisitionsTable acquisitions = $AcquisitionsTable(this);
  late final $ExchangeRatesTable exchangeRates = $ExchangeRatesTable(this);
  late final $ImportedFilesTable importedFiles = $ImportedFilesTable(this);
  late final $CampaignsTable campaigns = $CampaignsTable(this);
  late final $CampaignResultsTable campaignResults = $CampaignResultsTable(this);
  late final $SearchQueriesTable searchQueries = $SearchQueriesTable(this);
  late final $ReviewsTable reviews = $ReviewsTable(this);
  late final $AiSearchPagesTable aiSearchPages = $AiSearchPagesTable(this);
  late final $PageIndexStatusesTable pageIndexStatuses = $PageIndexStatusesTable(this);
  late final $SitemapSubmissionsTable sitemapSubmissions = $SitemapSubmissionsTable(this);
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
    storeMetrics,
    revenues,
    adRevenues,
    subscriptionMetrics,
    engagements,
    retentions,
    acquisitions,
    exchangeRates,
    importedFiles,
    campaigns,
    campaignResults,
    searchQueries,
    reviews,
    aiSearchPages,
    pageIndexStatuses,
    sitemapSubmissions,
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
    WritePropagation(
      on: TableUpdateQuery.onTableName('apps', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('store_metrics', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('apps', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('revenues', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('apps', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('ad_revenues', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('apps', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('subscription_metrics', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('apps', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('engagements', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('apps', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('retentions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('apps', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('acquisitions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('apps', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('campaigns', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('apps', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('campaign_results', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('apps', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('reviews', kind: UpdateKind.delete)],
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

  static MultiTypedResultKey<$StoreMetricsTable, List<StoreMetricRow>> _storeMetricsRefsTable(_$KestrelDatabase db) =>
      MultiTypedResultKey.fromTable(db.storeMetrics, aliasName: 'apps__id__store_metrics__app_id');

  $$StoreMetricsTableProcessedTableManager get storeMetricsRefs {
    final manager = $$StoreMetricsTableTableManager(
      $_db,
      $_db.storeMetrics,
    ).filter((f) => f.appId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_storeMetricsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$RevenuesTable, List<RevenueRow>> _revenuesRefsTable(_$KestrelDatabase db) =>
      MultiTypedResultKey.fromTable(db.revenues, aliasName: 'apps__id__revenues__app_id');

  $$RevenuesTableProcessedTableManager get revenuesRefs {
    final manager = $$RevenuesTableTableManager(
      $_db,
      $_db.revenues,
    ).filter((f) => f.appId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_revenuesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AdRevenuesTable, List<AdRevenueRow>> _adRevenuesRefsTable(_$KestrelDatabase db) =>
      MultiTypedResultKey.fromTable(db.adRevenues, aliasName: 'apps__id__ad_revenues__app_id');

  $$AdRevenuesTableProcessedTableManager get adRevenuesRefs {
    final manager = $$AdRevenuesTableTableManager(
      $_db,
      $_db.adRevenues,
    ).filter((f) => f.appId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_adRevenuesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SubscriptionMetricsTable, List<SubscriptionMetricRow>> _subscriptionMetricsRefsTable(
    _$KestrelDatabase db,
  ) => MultiTypedResultKey.fromTable(db.subscriptionMetrics, aliasName: 'apps__id__subscription_metrics__app_id');

  $$SubscriptionMetricsTableProcessedTableManager get subscriptionMetricsRefs {
    final manager = $$SubscriptionMetricsTableTableManager(
      $_db,
      $_db.subscriptionMetrics,
    ).filter((f) => f.appId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_subscriptionMetricsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$EngagementsTable, List<EngagementRow>> _engagementsRefsTable(_$KestrelDatabase db) =>
      MultiTypedResultKey.fromTable(db.engagements, aliasName: 'apps__id__engagements__app_id');

  $$EngagementsTableProcessedTableManager get engagementsRefs {
    final manager = $$EngagementsTableTableManager(
      $_db,
      $_db.engagements,
    ).filter((f) => f.appId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_engagementsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$RetentionsTable, List<RetentionRow>> _retentionsRefsTable(_$KestrelDatabase db) =>
      MultiTypedResultKey.fromTable(db.retentions, aliasName: 'apps__id__retentions__app_id');

  $$RetentionsTableProcessedTableManager get retentionsRefs {
    final manager = $$RetentionsTableTableManager(
      $_db,
      $_db.retentions,
    ).filter((f) => f.appId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_retentionsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AcquisitionsTable, List<AcquisitionRow>> _acquisitionsRefsTable(_$KestrelDatabase db) =>
      MultiTypedResultKey.fromTable(db.acquisitions, aliasName: 'apps__id__acquisitions__app_id');

  $$AcquisitionsTableProcessedTableManager get acquisitionsRefs {
    final manager = $$AcquisitionsTableTableManager(
      $_db,
      $_db.acquisitions,
    ).filter((f) => f.appId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_acquisitionsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CampaignsTable, List<CampaignRow>> _campaignsRefsTable(_$KestrelDatabase db) =>
      MultiTypedResultKey.fromTable(db.campaigns, aliasName: 'apps__id__campaigns__app_id');

  $$CampaignsTableProcessedTableManager get campaignsRefs {
    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.appId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_campaignsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CampaignResultsTable, List<CampaignResultRow>> _campaignResultsRefsTable(
    _$KestrelDatabase db,
  ) => MultiTypedResultKey.fromTable(db.campaignResults, aliasName: 'apps__id__campaign_results__app_id');

  $$CampaignResultsTableProcessedTableManager get campaignResultsRefs {
    final manager = $$CampaignResultsTableTableManager(
      $_db,
      $_db.campaignResults,
    ).filter((f) => f.appId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_campaignResultsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ReviewsTable, List<ReviewRow>> _reviewsRefsTable(_$KestrelDatabase db) =>
      MultiTypedResultKey.fromTable(db.reviews, aliasName: 'apps__id__reviews__app_id');

  $$ReviewsTableProcessedTableManager get reviewsRefs {
    final manager = $$ReviewsTableTableManager(
      $_db,
      $_db.reviews,
    ).filter((f) => f.appId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_reviewsRefsTable($_db));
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

  Expression<bool> storeMetricsRefs(Expression<bool> Function($$StoreMetricsTableFilterComposer f) f) {
    final $$StoreMetricsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.storeMetrics,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$StoreMetricsTableFilterComposer(
            $db: $db,
            $table: $db.storeMetrics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> revenuesRefs(Expression<bool> Function($$RevenuesTableFilterComposer f) f) {
    final $$RevenuesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.revenues,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$RevenuesTableFilterComposer(
            $db: $db,
            $table: $db.revenues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> adRevenuesRefs(Expression<bool> Function($$AdRevenuesTableFilterComposer f) f) {
    final $$AdRevenuesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.adRevenues,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AdRevenuesTableFilterComposer(
            $db: $db,
            $table: $db.adRevenues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> subscriptionMetricsRefs(Expression<bool> Function($$SubscriptionMetricsTableFilterComposer f) f) {
    final $$SubscriptionMetricsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subscriptionMetrics,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$SubscriptionMetricsTableFilterComposer(
            $db: $db,
            $table: $db.subscriptionMetrics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> engagementsRefs(Expression<bool> Function($$EngagementsTableFilterComposer f) f) {
    final $$EngagementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.engagements,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EngagementsTableFilterComposer(
            $db: $db,
            $table: $db.engagements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> retentionsRefs(Expression<bool> Function($$RetentionsTableFilterComposer f) f) {
    final $$RetentionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.retentions,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$RetentionsTableFilterComposer(
            $db: $db,
            $table: $db.retentions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> acquisitionsRefs(Expression<bool> Function($$AcquisitionsTableFilterComposer f) f) {
    final $$AcquisitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.acquisitions,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AcquisitionsTableFilterComposer(
            $db: $db,
            $table: $db.acquisitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> campaignsRefs(Expression<bool> Function($$CampaignsTableFilterComposer f) f) {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> campaignResultsRefs(Expression<bool> Function($$CampaignResultsTableFilterComposer f) f) {
    final $$CampaignResultsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.campaignResults,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CampaignResultsTableFilterComposer(
            $db: $db,
            $table: $db.campaignResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reviewsRefs(Expression<bool> Function($$ReviewsTableFilterComposer f) f) {
    final $$ReviewsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviews,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ReviewsTableFilterComposer(
            $db: $db,
            $table: $db.reviews,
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

  Expression<T> storeMetricsRefs<T extends Object>(Expression<T> Function($$StoreMetricsTableAnnotationComposer a) f) {
    final $$StoreMetricsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.storeMetrics,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$StoreMetricsTableAnnotationComposer(
            $db: $db,
            $table: $db.storeMetrics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> revenuesRefs<T extends Object>(Expression<T> Function($$RevenuesTableAnnotationComposer a) f) {
    final $$RevenuesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.revenues,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$RevenuesTableAnnotationComposer(
            $db: $db,
            $table: $db.revenues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> adRevenuesRefs<T extends Object>(Expression<T> Function($$AdRevenuesTableAnnotationComposer a) f) {
    final $$AdRevenuesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.adRevenues,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AdRevenuesTableAnnotationComposer(
            $db: $db,
            $table: $db.adRevenues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> subscriptionMetricsRefs<T extends Object>(
    Expression<T> Function($$SubscriptionMetricsTableAnnotationComposer a) f,
  ) {
    final $$SubscriptionMetricsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subscriptionMetrics,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$SubscriptionMetricsTableAnnotationComposer(
            $db: $db,
            $table: $db.subscriptionMetrics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> engagementsRefs<T extends Object>(Expression<T> Function($$EngagementsTableAnnotationComposer a) f) {
    final $$EngagementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.engagements,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EngagementsTableAnnotationComposer(
            $db: $db,
            $table: $db.engagements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> retentionsRefs<T extends Object>(Expression<T> Function($$RetentionsTableAnnotationComposer a) f) {
    final $$RetentionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.retentions,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$RetentionsTableAnnotationComposer(
            $db: $db,
            $table: $db.retentions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> acquisitionsRefs<T extends Object>(Expression<T> Function($$AcquisitionsTableAnnotationComposer a) f) {
    final $$AcquisitionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.acquisitions,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AcquisitionsTableAnnotationComposer(
            $db: $db,
            $table: $db.acquisitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> campaignsRefs<T extends Object>(Expression<T> Function($$CampaignsTableAnnotationComposer a) f) {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> campaignResultsRefs<T extends Object>(
    Expression<T> Function($$CampaignResultsTableAnnotationComposer a) f,
  ) {
    final $$CampaignResultsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.campaignResults,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CampaignResultsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaignResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reviewsRefs<T extends Object>(Expression<T> Function($$ReviewsTableAnnotationComposer a) f) {
    final $$ReviewsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviews,
      getReferencedColumn: (t) => t.appId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ReviewsTableAnnotationComposer(
            $db: $db,
            $table: $db.reviews,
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
          PrefetchHooks Function({
            bool rankingsRefs,
            bool keywordRelevancesRefs,
            bool metadataChangesRefs,
            bool storeMetricsRefs,
            bool revenuesRefs,
            bool adRevenuesRefs,
            bool subscriptionMetricsRefs,
            bool engagementsRefs,
            bool retentionsRefs,
            bool acquisitionsRefs,
            bool campaignsRefs,
            bool campaignResultsRefs,
            bool reviewsRefs,
          })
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
          prefetchHooksCallback:
              ({
                rankingsRefs = false,
                keywordRelevancesRefs = false,
                metadataChangesRefs = false,
                storeMetricsRefs = false,
                revenuesRefs = false,
                adRevenuesRefs = false,
                subscriptionMetricsRefs = false,
                engagementsRefs = false,
                retentionsRefs = false,
                acquisitionsRefs = false,
                campaignsRefs = false,
                campaignResultsRefs = false,
                reviewsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (rankingsRefs) db.rankings,
                    if (keywordRelevancesRefs) db.keywordRelevances,
                    if (metadataChangesRefs) db.metadataChanges,
                    if (storeMetricsRefs) db.storeMetrics,
                    if (revenuesRefs) db.revenues,
                    if (adRevenuesRefs) db.adRevenues,
                    if (subscriptionMetricsRefs) db.subscriptionMetrics,
                    if (engagementsRefs) db.engagements,
                    if (retentionsRefs) db.retentions,
                    if (acquisitionsRefs) db.acquisitions,
                    if (campaignsRefs) db.campaigns,
                    if (campaignResultsRefs) db.campaignResults,
                    if (reviewsRefs) db.reviews,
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
                        await $_getPrefetchedDataByColumns<
                          AppRow,
                          $AppsTable,
                          MetadataChangeRow,
                          $MetadataChangesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AppsTableReferences._metadataChangesRefsTable(db),
                          managerFromTypedResult: (p0) => $$AppsTableReferences(db, table, p0).metadataChangesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'app_id',
                          typedResults: items,
                        ),
                      if (storeMetricsRefs)
                        await $_getPrefetchedDataByColumns<AppRow, $AppsTable, StoreMetricRow, $StoreMetricsTable>(
                          currentTable: table,
                          referencedTable: $$AppsTableReferences._storeMetricsRefsTable(db),
                          managerFromTypedResult: (p0) => $$AppsTableReferences(db, table, p0).storeMetricsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'app_id',
                          typedResults: items,
                        ),
                      if (revenuesRefs)
                        await $_getPrefetchedDataByColumns<AppRow, $AppsTable, RevenueRow, $RevenuesTable>(
                          currentTable: table,
                          referencedTable: $$AppsTableReferences._revenuesRefsTable(db),
                          managerFromTypedResult: (p0) => $$AppsTableReferences(db, table, p0).revenuesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'app_id',
                          typedResults: items,
                        ),
                      if (adRevenuesRefs)
                        await $_getPrefetchedDataByColumns<AppRow, $AppsTable, AdRevenueRow, $AdRevenuesTable>(
                          currentTable: table,
                          referencedTable: $$AppsTableReferences._adRevenuesRefsTable(db),
                          managerFromTypedResult: (p0) => $$AppsTableReferences(db, table, p0).adRevenuesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'app_id',
                          typedResults: items,
                        ),
                      if (subscriptionMetricsRefs)
                        await $_getPrefetchedDataByColumns<
                          AppRow,
                          $AppsTable,
                          SubscriptionMetricRow,
                          $SubscriptionMetricsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AppsTableReferences._subscriptionMetricsRefsTable(db),
                          managerFromTypedResult: (p0) => $$AppsTableReferences(db, table, p0).subscriptionMetricsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'app_id',
                          typedResults: items,
                        ),
                      if (engagementsRefs)
                        await $_getPrefetchedDataByColumns<AppRow, $AppsTable, EngagementRow, $EngagementsTable>(
                          currentTable: table,
                          referencedTable: $$AppsTableReferences._engagementsRefsTable(db),
                          managerFromTypedResult: (p0) => $$AppsTableReferences(db, table, p0).engagementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'app_id',
                          typedResults: items,
                        ),
                      if (retentionsRefs)
                        await $_getPrefetchedDataByColumns<AppRow, $AppsTable, RetentionRow, $RetentionsTable>(
                          currentTable: table,
                          referencedTable: $$AppsTableReferences._retentionsRefsTable(db),
                          managerFromTypedResult: (p0) => $$AppsTableReferences(db, table, p0).retentionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'app_id',
                          typedResults: items,
                        ),
                      if (acquisitionsRefs)
                        await $_getPrefetchedDataByColumns<AppRow, $AppsTable, AcquisitionRow, $AcquisitionsTable>(
                          currentTable: table,
                          referencedTable: $$AppsTableReferences._acquisitionsRefsTable(db),
                          managerFromTypedResult: (p0) => $$AppsTableReferences(db, table, p0).acquisitionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'app_id',
                          typedResults: items,
                        ),
                      if (campaignsRefs)
                        await $_getPrefetchedDataByColumns<AppRow, $AppsTable, CampaignRow, $CampaignsTable>(
                          currentTable: table,
                          referencedTable: $$AppsTableReferences._campaignsRefsTable(db),
                          managerFromTypedResult: (p0) => $$AppsTableReferences(db, table, p0).campaignsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'app_id',
                          typedResults: items,
                        ),
                      if (campaignResultsRefs)
                        await $_getPrefetchedDataByColumns<
                          AppRow,
                          $AppsTable,
                          CampaignResultRow,
                          $CampaignResultsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AppsTableReferences._campaignResultsRefsTable(db),
                          managerFromTypedResult: (p0) => $$AppsTableReferences(db, table, p0).campaignResultsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'app_id',
                          typedResults: items,
                        ),
                      if (reviewsRefs)
                        await $_getPrefetchedDataByColumns<AppRow, $AppsTable, ReviewRow, $ReviewsTable>(
                          currentTable: table,
                          referencedTable: $$AppsTableReferences._reviewsRefsTable(db),
                          managerFromTypedResult: (p0) => $$AppsTableReferences(db, table, p0).reviewsRefs,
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
      PrefetchHooks Function({
        bool rankingsRefs,
        bool keywordRelevancesRefs,
        bool metadataChangesRefs,
        bool storeMetricsRefs,
        bool revenuesRefs,
        bool adRevenuesRefs,
        bool subscriptionMetricsRefs,
        bool engagementsRefs,
        bool retentionsRefs,
        bool acquisitionsRefs,
        bool campaignsRefs,
        bool campaignResultsRefs,
        bool reviewsRefs,
      })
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
  Value<int?> estimatedPopularity,
  Value<int?> searchVolume,
  Value<int> rowid,
});
typedef $$KeywordSnapshotsTableUpdateCompanionBuilder = KeywordSnapshotsCompanion Function({
  Value<String> day,
  Value<int> keywordId,
  Value<int?> popularity,
  Value<MetricType?> popularityType,
  Value<int?> difficulty,
  Value<int?> opportunity,
  Value<int?> estimatedPopularity,
  Value<int?> searchVolume,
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

  ColumnFilters<int> get estimatedPopularity =>
      $composableBuilder(column: $table.estimatedPopularity, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get searchVolume =>
      $composableBuilder(column: $table.searchVolume, builder: (column) => ColumnFilters(column));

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

  ColumnOrderings<int> get estimatedPopularity =>
      $composableBuilder(column: $table.estimatedPopularity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get searchVolume =>
      $composableBuilder(column: $table.searchVolume, builder: (column) => ColumnOrderings(column));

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

  GeneratedColumn<int> get estimatedPopularity =>
      $composableBuilder(column: $table.estimatedPopularity, builder: (column) => column);

  GeneratedColumn<int> get searchVolume => $composableBuilder(column: $table.searchVolume, builder: (column) => column);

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
                Value<int?> estimatedPopularity = const Value.absent(),
                Value<int?> searchVolume = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KeywordSnapshotsCompanion(
                day: day,
                keywordId: keywordId,
                popularity: popularity,
                popularityType: popularityType,
                difficulty: difficulty,
                opportunity: opportunity,
                estimatedPopularity: estimatedPopularity,
                searchVolume: searchVolume,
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
                Value<int?> estimatedPopularity = const Value.absent(),
                Value<int?> searchVolume = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KeywordSnapshotsCompanion.insert(
                day: day,
                keywordId: keywordId,
                popularity: popularity,
                popularityType: popularityType,
                difficulty: difficulty,
                opportunity: opportunity,
                estimatedPopularity: estimatedPopularity,
                searchVolume: searchVolume,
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
typedef $$StoreMetricsTableCreateCompanionBuilder = StoreMetricsCompanion Function({
  required String day,
  required String appId,
  required Channel channel,
  required String country,
  Value<String> source,
  Value<int?> impressions,
  Value<int?> pageViews,
  Value<int?> downloads,
  Value<int?> installs,
  Value<int> rowid,
});
typedef $$StoreMetricsTableUpdateCompanionBuilder = StoreMetricsCompanion Function({
  Value<String> day,
  Value<String> appId,
  Value<Channel> channel,
  Value<String> country,
  Value<String> source,
  Value<int?> impressions,
  Value<int?> pageViews,
  Value<int?> downloads,
  Value<int?> installs,
  Value<int> rowid,
});

final class $$StoreMetricsTableReferences
    extends BaseReferences<_$KestrelDatabase, $StoreMetricsTable, StoreMetricRow> {
  $$StoreMetricsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AppsTable _appIdTable(_$KestrelDatabase db) => db.apps.createAlias('store_metrics__app_id__apps__id');

  $$AppsTableProcessedTableManager get appId {
    final $_column = $_itemColumn<String>('app_id')!;

    final manager = $$AppsTableTableManager($_db, $_db.apps).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_appIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$StoreMetricsTableFilterComposer extends Composer<_$KestrelDatabase, $StoreMetricsTable> {
  $$StoreMetricsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Channel, Channel, String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get impressions =>
      $composableBuilder(column: $table.impressions, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pageViews =>
      $composableBuilder(column: $table.pageViews, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get downloads =>
      $composableBuilder(column: $table.downloads, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get installs =>
      $composableBuilder(column: $table.installs, builder: (column) => ColumnFilters(column));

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

class $$StoreMetricsTableOrderingComposer extends Composer<_$KestrelDatabase, $StoreMetricsTable> {
  $$StoreMetricsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get impressions =>
      $composableBuilder(column: $table.impressions, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pageViews =>
      $composableBuilder(column: $table.pageViews, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get downloads =>
      $composableBuilder(column: $table.downloads, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get installs =>
      $composableBuilder(column: $table.installs, builder: (column) => ColumnOrderings(column));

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

class $$StoreMetricsTableAnnotationComposer extends Composer<_$KestrelDatabase, $StoreMetricsTable> {
  $$StoreMetricsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Channel, String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<String> get country => $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get source => $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get impressions => $composableBuilder(column: $table.impressions, builder: (column) => column);

  GeneratedColumn<int> get pageViews => $composableBuilder(column: $table.pageViews, builder: (column) => column);

  GeneratedColumn<int> get downloads => $composableBuilder(column: $table.downloads, builder: (column) => column);

  GeneratedColumn<int> get installs => $composableBuilder(column: $table.installs, builder: (column) => column);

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

class $$StoreMetricsTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $StoreMetricsTable,
          StoreMetricRow,
          $$StoreMetricsTableFilterComposer,
          $$StoreMetricsTableOrderingComposer,
          $$StoreMetricsTableAnnotationComposer,
          $$StoreMetricsTableCreateCompanionBuilder,
          $$StoreMetricsTableUpdateCompanionBuilder,
          (StoreMetricRow, $$StoreMetricsTableReferences),
          StoreMetricRow,
          PrefetchHooks Function({bool appId})
        > {
  $$StoreMetricsTableTableManager(_$KestrelDatabase db, $StoreMetricsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$StoreMetricsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$StoreMetricsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$StoreMetricsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> appId = const Value.absent(),
                Value<Channel> channel = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int?> impressions = const Value.absent(),
                Value<int?> pageViews = const Value.absent(),
                Value<int?> downloads = const Value.absent(),
                Value<int?> installs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoreMetricsCompanion(
                day: day,
                appId: appId,
                channel: channel,
                country: country,
                source: source,
                impressions: impressions,
                pageViews: pageViews,
                downloads: downloads,
                installs: installs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String appId,
                required Channel channel,
                required String country,
                Value<String> source = const Value.absent(),
                Value<int?> impressions = const Value.absent(),
                Value<int?> pageViews = const Value.absent(),
                Value<int?> downloads = const Value.absent(),
                Value<int?> installs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoreMetricsCompanion.insert(
                day: day,
                appId: appId,
                channel: channel,
                country: country,
                source: source,
                impressions: impressions,
                pageViews: pageViews,
                downloads: downloads,
                installs: installs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoreMetricsTable, StoreMetricRow>(table),
                  $$StoreMetricsTableReferences(db, table, e),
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
                        referencedTable: $$StoreMetricsTableReferences._appIdTable(db),
                        referencedColumn: $$StoreMetricsTableReferences._appIdTable(db).id,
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

typedef $$StoreMetricsTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $StoreMetricsTable,
      StoreMetricRow,
      $$StoreMetricsTableFilterComposer,
      $$StoreMetricsTableOrderingComposer,
      $$StoreMetricsTableAnnotationComposer,
      $$StoreMetricsTableCreateCompanionBuilder,
      $$StoreMetricsTableUpdateCompanionBuilder,
      (StoreMetricRow, $$StoreMetricsTableReferences),
      StoreMetricRow,
      PrefetchHooks Function({bool appId})
    >;
typedef $$RevenuesTableCreateCompanionBuilder = RevenuesCompanion Function({
  required String day,
  required String appId,
  required Channel channel,
  required String country,
  required RevenueKind kind,
  required String currency,
  Value<int> units,
  required int grossMicros,
  Value<int?> proceedsMicros,
  Value<String?> proceedsCurrency,
  Value<MetricType?> proceedsType,
  Value<String?> reportCurrency,
  Value<int?> grossConvertedMicros,
  Value<int?> proceedsConvertedMicros,
  Value<int> rowid,
});
typedef $$RevenuesTableUpdateCompanionBuilder = RevenuesCompanion Function({
  Value<String> day,
  Value<String> appId,
  Value<Channel> channel,
  Value<String> country,
  Value<RevenueKind> kind,
  Value<String> currency,
  Value<int> units,
  Value<int> grossMicros,
  Value<int?> proceedsMicros,
  Value<String?> proceedsCurrency,
  Value<MetricType?> proceedsType,
  Value<String?> reportCurrency,
  Value<int?> grossConvertedMicros,
  Value<int?> proceedsConvertedMicros,
  Value<int> rowid,
});

final class $$RevenuesTableReferences extends BaseReferences<_$KestrelDatabase, $RevenuesTable, RevenueRow> {
  $$RevenuesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AppsTable _appIdTable(_$KestrelDatabase db) => db.apps.createAlias('revenues__app_id__apps__id');

  $$AppsTableProcessedTableManager get appId {
    final $_column = $_itemColumn<String>('app_id')!;

    final manager = $$AppsTableTableManager($_db, $_db.apps).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_appIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$RevenuesTableFilterComposer extends Composer<_$KestrelDatabase, $RevenuesTable> {
  $$RevenuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Channel, Channel, String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<RevenueKind, RevenueKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get units => $composableBuilder(column: $table.units, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get grossMicros =>
      $composableBuilder(column: $table.grossMicros, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get proceedsMicros =>
      $composableBuilder(column: $table.proceedsMicros, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get proceedsCurrency =>
      $composableBuilder(column: $table.proceedsCurrency, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<MetricType?, MetricType, String> get proceedsType =>
      $composableBuilder(column: $table.proceedsType, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get reportCurrency =>
      $composableBuilder(column: $table.reportCurrency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get grossConvertedMicros =>
      $composableBuilder(column: $table.grossConvertedMicros, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get proceedsConvertedMicros =>
      $composableBuilder(column: $table.proceedsConvertedMicros, builder: (column) => ColumnFilters(column));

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

class $$RevenuesTableOrderingComposer extends Composer<_$KestrelDatabase, $RevenuesTable> {
  $$RevenuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get units =>
      $composableBuilder(column: $table.units, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get grossMicros =>
      $composableBuilder(column: $table.grossMicros, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get proceedsMicros =>
      $composableBuilder(column: $table.proceedsMicros, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get proceedsCurrency =>
      $composableBuilder(column: $table.proceedsCurrency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get proceedsType =>
      $composableBuilder(column: $table.proceedsType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reportCurrency =>
      $composableBuilder(column: $table.reportCurrency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get grossConvertedMicros =>
      $composableBuilder(column: $table.grossConvertedMicros, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get proceedsConvertedMicros =>
      $composableBuilder(column: $table.proceedsConvertedMicros, builder: (column) => ColumnOrderings(column));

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

class $$RevenuesTableAnnotationComposer extends Composer<_$KestrelDatabase, $RevenuesTable> {
  $$RevenuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Channel, String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<String> get country => $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RevenueKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get currency => $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get units => $composableBuilder(column: $table.units, builder: (column) => column);

  GeneratedColumn<int> get grossMicros => $composableBuilder(column: $table.grossMicros, builder: (column) => column);

  GeneratedColumn<int> get proceedsMicros =>
      $composableBuilder(column: $table.proceedsMicros, builder: (column) => column);

  GeneratedColumn<String> get proceedsCurrency =>
      $composableBuilder(column: $table.proceedsCurrency, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MetricType?, String> get proceedsType =>
      $composableBuilder(column: $table.proceedsType, builder: (column) => column);

  GeneratedColumn<String> get reportCurrency =>
      $composableBuilder(column: $table.reportCurrency, builder: (column) => column);

  GeneratedColumn<int> get grossConvertedMicros =>
      $composableBuilder(column: $table.grossConvertedMicros, builder: (column) => column);

  GeneratedColumn<int> get proceedsConvertedMicros =>
      $composableBuilder(column: $table.proceedsConvertedMicros, builder: (column) => column);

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

class $$RevenuesTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $RevenuesTable,
          RevenueRow,
          $$RevenuesTableFilterComposer,
          $$RevenuesTableOrderingComposer,
          $$RevenuesTableAnnotationComposer,
          $$RevenuesTableCreateCompanionBuilder,
          $$RevenuesTableUpdateCompanionBuilder,
          (RevenueRow, $$RevenuesTableReferences),
          RevenueRow,
          PrefetchHooks Function({bool appId})
        > {
  $$RevenuesTableTableManager(_$KestrelDatabase db, $RevenuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RevenuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RevenuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RevenuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> appId = const Value.absent(),
                Value<Channel> channel = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<RevenueKind> kind = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> units = const Value.absent(),
                Value<int> grossMicros = const Value.absent(),
                Value<int?> proceedsMicros = const Value.absent(),
                Value<String?> proceedsCurrency = const Value.absent(),
                Value<MetricType?> proceedsType = const Value.absent(),
                Value<String?> reportCurrency = const Value.absent(),
                Value<int?> grossConvertedMicros = const Value.absent(),
                Value<int?> proceedsConvertedMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RevenuesCompanion(
                day: day,
                appId: appId,
                channel: channel,
                country: country,
                kind: kind,
                currency: currency,
                units: units,
                grossMicros: grossMicros,
                proceedsMicros: proceedsMicros,
                proceedsCurrency: proceedsCurrency,
                proceedsType: proceedsType,
                reportCurrency: reportCurrency,
                grossConvertedMicros: grossConvertedMicros,
                proceedsConvertedMicros: proceedsConvertedMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String appId,
                required Channel channel,
                required String country,
                required RevenueKind kind,
                required String currency,
                Value<int> units = const Value.absent(),
                required int grossMicros,
                Value<int?> proceedsMicros = const Value.absent(),
                Value<String?> proceedsCurrency = const Value.absent(),
                Value<MetricType?> proceedsType = const Value.absent(),
                Value<String?> reportCurrency = const Value.absent(),
                Value<int?> grossConvertedMicros = const Value.absent(),
                Value<int?> proceedsConvertedMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RevenuesCompanion.insert(
                day: day,
                appId: appId,
                channel: channel,
                country: country,
                kind: kind,
                currency: currency,
                units: units,
                grossMicros: grossMicros,
                proceedsMicros: proceedsMicros,
                proceedsCurrency: proceedsCurrency,
                proceedsType: proceedsType,
                reportCurrency: reportCurrency,
                grossConvertedMicros: grossConvertedMicros,
                proceedsConvertedMicros: proceedsConvertedMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$RevenuesTable, RevenueRow>(table), $$RevenuesTableReferences(db, table, e)))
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
                        referencedTable: $$RevenuesTableReferences._appIdTable(db),
                        referencedColumn: $$RevenuesTableReferences._appIdTable(db).id,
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

typedef $$RevenuesTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $RevenuesTable,
      RevenueRow,
      $$RevenuesTableFilterComposer,
      $$RevenuesTableOrderingComposer,
      $$RevenuesTableAnnotationComposer,
      $$RevenuesTableCreateCompanionBuilder,
      $$RevenuesTableUpdateCompanionBuilder,
      (RevenueRow, $$RevenuesTableReferences),
      RevenueRow,
      PrefetchHooks Function({bool appId})
    >;
typedef $$AdRevenuesTableCreateCompanionBuilder = AdRevenuesCompanion Function({
  required String day,
  required String appId,
  required String country,
  required int earningsMicros,
  required String currency,
  Value<int> impressions,
  Value<String?> reportCurrency,
  Value<int?> earningsConvertedMicros,
  Value<int> rowid,
});
typedef $$AdRevenuesTableUpdateCompanionBuilder = AdRevenuesCompanion Function({
  Value<String> day,
  Value<String> appId,
  Value<String> country,
  Value<int> earningsMicros,
  Value<String> currency,
  Value<int> impressions,
  Value<String?> reportCurrency,
  Value<int?> earningsConvertedMicros,
  Value<int> rowid,
});

final class $$AdRevenuesTableReferences extends BaseReferences<_$KestrelDatabase, $AdRevenuesTable, AdRevenueRow> {
  $$AdRevenuesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AppsTable _appIdTable(_$KestrelDatabase db) => db.apps.createAlias('ad_revenues__app_id__apps__id');

  $$AppsTableProcessedTableManager get appId {
    final $_column = $_itemColumn<String>('app_id')!;

    final manager = $$AppsTableTableManager($_db, $_db.apps).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_appIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$AdRevenuesTableFilterComposer extends Composer<_$KestrelDatabase, $AdRevenuesTable> {
  $$AdRevenuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get earningsMicros =>
      $composableBuilder(column: $table.earningsMicros, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get impressions =>
      $composableBuilder(column: $table.impressions, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reportCurrency =>
      $composableBuilder(column: $table.reportCurrency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get earningsConvertedMicros =>
      $composableBuilder(column: $table.earningsConvertedMicros, builder: (column) => ColumnFilters(column));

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

class $$AdRevenuesTableOrderingComposer extends Composer<_$KestrelDatabase, $AdRevenuesTable> {
  $$AdRevenuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get earningsMicros =>
      $composableBuilder(column: $table.earningsMicros, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get impressions =>
      $composableBuilder(column: $table.impressions, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reportCurrency =>
      $composableBuilder(column: $table.reportCurrency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get earningsConvertedMicros =>
      $composableBuilder(column: $table.earningsConvertedMicros, builder: (column) => ColumnOrderings(column));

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

class $$AdRevenuesTableAnnotationComposer extends Composer<_$KestrelDatabase, $AdRevenuesTable> {
  $$AdRevenuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get country => $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<int> get earningsMicros =>
      $composableBuilder(column: $table.earningsMicros, builder: (column) => column);

  GeneratedColumn<String> get currency => $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get impressions => $composableBuilder(column: $table.impressions, builder: (column) => column);

  GeneratedColumn<String> get reportCurrency =>
      $composableBuilder(column: $table.reportCurrency, builder: (column) => column);

  GeneratedColumn<int> get earningsConvertedMicros =>
      $composableBuilder(column: $table.earningsConvertedMicros, builder: (column) => column);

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

class $$AdRevenuesTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $AdRevenuesTable,
          AdRevenueRow,
          $$AdRevenuesTableFilterComposer,
          $$AdRevenuesTableOrderingComposer,
          $$AdRevenuesTableAnnotationComposer,
          $$AdRevenuesTableCreateCompanionBuilder,
          $$AdRevenuesTableUpdateCompanionBuilder,
          (AdRevenueRow, $$AdRevenuesTableReferences),
          AdRevenueRow,
          PrefetchHooks Function({bool appId})
        > {
  $$AdRevenuesTableTableManager(_$KestrelDatabase db, $AdRevenuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AdRevenuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AdRevenuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AdRevenuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> appId = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<int> earningsMicros = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> impressions = const Value.absent(),
                Value<String?> reportCurrency = const Value.absent(),
                Value<int?> earningsConvertedMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdRevenuesCompanion(
                day: day,
                appId: appId,
                country: country,
                earningsMicros: earningsMicros,
                currency: currency,
                impressions: impressions,
                reportCurrency: reportCurrency,
                earningsConvertedMicros: earningsConvertedMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String appId,
                required String country,
                required int earningsMicros,
                required String currency,
                Value<int> impressions = const Value.absent(),
                Value<String?> reportCurrency = const Value.absent(),
                Value<int?> earningsConvertedMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdRevenuesCompanion.insert(
                day: day,
                appId: appId,
                country: country,
                earningsMicros: earningsMicros,
                currency: currency,
                impressions: impressions,
                reportCurrency: reportCurrency,
                earningsConvertedMicros: earningsConvertedMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (e.readTable<$AdRevenuesTable, AdRevenueRow>(table), $$AdRevenuesTableReferences(db, table, e)),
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
                        referencedTable: $$AdRevenuesTableReferences._appIdTable(db),
                        referencedColumn: $$AdRevenuesTableReferences._appIdTable(db).id,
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

typedef $$AdRevenuesTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $AdRevenuesTable,
      AdRevenueRow,
      $$AdRevenuesTableFilterComposer,
      $$AdRevenuesTableOrderingComposer,
      $$AdRevenuesTableAnnotationComposer,
      $$AdRevenuesTableCreateCompanionBuilder,
      $$AdRevenuesTableUpdateCompanionBuilder,
      (AdRevenueRow, $$AdRevenuesTableReferences),
      AdRevenueRow,
      PrefetchHooks Function({bool appId})
    >;
typedef $$SubscriptionMetricsTableCreateCompanionBuilder = SubscriptionMetricsCompanion Function({
  required String day,
  required String appId,
  required Channel channel,
  required String country,
  Value<int?> activePaid,
  Value<int?> activeTrial,
  Value<int?> newPaid,
  Value<int?> newTrial,
  Value<int?> trialConverted,
  Value<int?> cancelled,
  Value<int> rowid,
});
typedef $$SubscriptionMetricsTableUpdateCompanionBuilder = SubscriptionMetricsCompanion Function({
  Value<String> day,
  Value<String> appId,
  Value<Channel> channel,
  Value<String> country,
  Value<int?> activePaid,
  Value<int?> activeTrial,
  Value<int?> newPaid,
  Value<int?> newTrial,
  Value<int?> trialConverted,
  Value<int?> cancelled,
  Value<int> rowid,
});

final class $$SubscriptionMetricsTableReferences
    extends BaseReferences<_$KestrelDatabase, $SubscriptionMetricsTable, SubscriptionMetricRow> {
  $$SubscriptionMetricsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AppsTable _appIdTable(_$KestrelDatabase db) => db.apps.createAlias('subscription_metrics__app_id__apps__id');

  $$AppsTableProcessedTableManager get appId {
    final $_column = $_itemColumn<String>('app_id')!;

    final manager = $$AppsTableTableManager($_db, $_db.apps).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_appIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SubscriptionMetricsTableFilterComposer extends Composer<_$KestrelDatabase, $SubscriptionMetricsTable> {
  $$SubscriptionMetricsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Channel, Channel, String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get activePaid =>
      $composableBuilder(column: $table.activePaid, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get activeTrial =>
      $composableBuilder(column: $table.activeTrial, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get newPaid =>
      $composableBuilder(column: $table.newPaid, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get newTrial =>
      $composableBuilder(column: $table.newTrial, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get trialConverted =>
      $composableBuilder(column: $table.trialConverted, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cancelled =>
      $composableBuilder(column: $table.cancelled, builder: (column) => ColumnFilters(column));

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

class $$SubscriptionMetricsTableOrderingComposer extends Composer<_$KestrelDatabase, $SubscriptionMetricsTable> {
  $$SubscriptionMetricsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get activePaid =>
      $composableBuilder(column: $table.activePaid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get activeTrial =>
      $composableBuilder(column: $table.activeTrial, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get newPaid =>
      $composableBuilder(column: $table.newPaid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get newTrial =>
      $composableBuilder(column: $table.newTrial, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get trialConverted =>
      $composableBuilder(column: $table.trialConverted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cancelled =>
      $composableBuilder(column: $table.cancelled, builder: (column) => ColumnOrderings(column));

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

class $$SubscriptionMetricsTableAnnotationComposer extends Composer<_$KestrelDatabase, $SubscriptionMetricsTable> {
  $$SubscriptionMetricsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Channel, String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<String> get country => $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<int> get activePaid => $composableBuilder(column: $table.activePaid, builder: (column) => column);

  GeneratedColumn<int> get activeTrial => $composableBuilder(column: $table.activeTrial, builder: (column) => column);

  GeneratedColumn<int> get newPaid => $composableBuilder(column: $table.newPaid, builder: (column) => column);

  GeneratedColumn<int> get newTrial => $composableBuilder(column: $table.newTrial, builder: (column) => column);

  GeneratedColumn<int> get trialConverted =>
      $composableBuilder(column: $table.trialConverted, builder: (column) => column);

  GeneratedColumn<int> get cancelled => $composableBuilder(column: $table.cancelled, builder: (column) => column);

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

class $$SubscriptionMetricsTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $SubscriptionMetricsTable,
          SubscriptionMetricRow,
          $$SubscriptionMetricsTableFilterComposer,
          $$SubscriptionMetricsTableOrderingComposer,
          $$SubscriptionMetricsTableAnnotationComposer,
          $$SubscriptionMetricsTableCreateCompanionBuilder,
          $$SubscriptionMetricsTableUpdateCompanionBuilder,
          (SubscriptionMetricRow, $$SubscriptionMetricsTableReferences),
          SubscriptionMetricRow,
          PrefetchHooks Function({bool appId})
        > {
  $$SubscriptionMetricsTableTableManager(_$KestrelDatabase db, $SubscriptionMetricsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SubscriptionMetricsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SubscriptionMetricsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SubscriptionMetricsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> appId = const Value.absent(),
                Value<Channel> channel = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<int?> activePaid = const Value.absent(),
                Value<int?> activeTrial = const Value.absent(),
                Value<int?> newPaid = const Value.absent(),
                Value<int?> newTrial = const Value.absent(),
                Value<int?> trialConverted = const Value.absent(),
                Value<int?> cancelled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubscriptionMetricsCompanion(
                day: day,
                appId: appId,
                channel: channel,
                country: country,
                activePaid: activePaid,
                activeTrial: activeTrial,
                newPaid: newPaid,
                newTrial: newTrial,
                trialConverted: trialConverted,
                cancelled: cancelled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String appId,
                required Channel channel,
                required String country,
                Value<int?> activePaid = const Value.absent(),
                Value<int?> activeTrial = const Value.absent(),
                Value<int?> newPaid = const Value.absent(),
                Value<int?> newTrial = const Value.absent(),
                Value<int?> trialConverted = const Value.absent(),
                Value<int?> cancelled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubscriptionMetricsCompanion.insert(
                day: day,
                appId: appId,
                channel: channel,
                country: country,
                activePaid: activePaid,
                activeTrial: activeTrial,
                newPaid: newPaid,
                newTrial: newTrial,
                trialConverted: trialConverted,
                cancelled: cancelled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubscriptionMetricsTable, SubscriptionMetricRow>(table),
                  $$SubscriptionMetricsTableReferences(db, table, e),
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
                        referencedTable: $$SubscriptionMetricsTableReferences._appIdTable(db),
                        referencedColumn: $$SubscriptionMetricsTableReferences._appIdTable(db).id,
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

typedef $$SubscriptionMetricsTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $SubscriptionMetricsTable,
      SubscriptionMetricRow,
      $$SubscriptionMetricsTableFilterComposer,
      $$SubscriptionMetricsTableOrderingComposer,
      $$SubscriptionMetricsTableAnnotationComposer,
      $$SubscriptionMetricsTableCreateCompanionBuilder,
      $$SubscriptionMetricsTableUpdateCompanionBuilder,
      (SubscriptionMetricRow, $$SubscriptionMetricsTableReferences),
      SubscriptionMetricRow,
      PrefetchHooks Function({bool appId})
    >;
typedef $$EngagementsTableCreateCompanionBuilder = EngagementsCompanion Function({
  required String day,
  required String appId,
  Value<int?> dau,
  Value<int?> wau,
  Value<int?> mau,
  Value<int> rowid,
});
typedef $$EngagementsTableUpdateCompanionBuilder = EngagementsCompanion Function({
  Value<String> day,
  Value<String> appId,
  Value<int?> dau,
  Value<int?> wau,
  Value<int?> mau,
  Value<int> rowid,
});

final class $$EngagementsTableReferences extends BaseReferences<_$KestrelDatabase, $EngagementsTable, EngagementRow> {
  $$EngagementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AppsTable _appIdTable(_$KestrelDatabase db) => db.apps.createAlias('engagements__app_id__apps__id');

  $$AppsTableProcessedTableManager get appId {
    final $_column = $_itemColumn<String>('app_id')!;

    final manager = $$AppsTableTableManager($_db, $_db.apps).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_appIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$EngagementsTableFilterComposer extends Composer<_$KestrelDatabase, $EngagementsTable> {
  $$EngagementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dau => $composableBuilder(column: $table.dau, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get wau => $composableBuilder(column: $table.wau, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get mau => $composableBuilder(column: $table.mau, builder: (column) => ColumnFilters(column));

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

class $$EngagementsTableOrderingComposer extends Composer<_$KestrelDatabase, $EngagementsTable> {
  $$EngagementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dau => $composableBuilder(column: $table.dau, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get wau => $composableBuilder(column: $table.wau, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get mau => $composableBuilder(column: $table.mau, builder: (column) => ColumnOrderings(column));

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

class $$EngagementsTableAnnotationComposer extends Composer<_$KestrelDatabase, $EngagementsTable> {
  $$EngagementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get dau => $composableBuilder(column: $table.dau, builder: (column) => column);

  GeneratedColumn<int> get wau => $composableBuilder(column: $table.wau, builder: (column) => column);

  GeneratedColumn<int> get mau => $composableBuilder(column: $table.mau, builder: (column) => column);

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

class $$EngagementsTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $EngagementsTable,
          EngagementRow,
          $$EngagementsTableFilterComposer,
          $$EngagementsTableOrderingComposer,
          $$EngagementsTableAnnotationComposer,
          $$EngagementsTableCreateCompanionBuilder,
          $$EngagementsTableUpdateCompanionBuilder,
          (EngagementRow, $$EngagementsTableReferences),
          EngagementRow,
          PrefetchHooks Function({bool appId})
        > {
  $$EngagementsTableTableManager(_$KestrelDatabase db, $EngagementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$EngagementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$EngagementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$EngagementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> day = const Value.absent(),
            Value<String> appId = const Value.absent(),
            Value<int?> dau = const Value.absent(),
            Value<int?> wau = const Value.absent(),
            Value<int?> mau = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => EngagementsCompanion(day: day, appId: appId, dau: dau, wau: wau, mau: mau, rowid: rowid),
          createCompanionCallback: ({
            required String day,
            required String appId,
            Value<int?> dau = const Value.absent(),
            Value<int?> wau = const Value.absent(),
            Value<int?> mau = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => EngagementsCompanion.insert(day: day, appId: appId, dau: dau, wau: wau, mau: mau, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable<$EngagementsTable, EngagementRow>(table), $$EngagementsTableReferences(db, table, e)),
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
                        referencedTable: $$EngagementsTableReferences._appIdTable(db),
                        referencedColumn: $$EngagementsTableReferences._appIdTable(db).id,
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

typedef $$EngagementsTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $EngagementsTable,
      EngagementRow,
      $$EngagementsTableFilterComposer,
      $$EngagementsTableOrderingComposer,
      $$EngagementsTableAnnotationComposer,
      $$EngagementsTableCreateCompanionBuilder,
      $$EngagementsTableUpdateCompanionBuilder,
      (EngagementRow, $$EngagementsTableReferences),
      EngagementRow,
      PrefetchHooks Function({bool appId})
    >;
typedef $$RetentionsTableCreateCompanionBuilder = RetentionsCompanion Function({
  required String appId,
  required String cohortDay,
  required int cohortSize,
  Value<int?> day1,
  Value<int?> day7,
  Value<int?> day30,
  Value<int> rowid,
});
typedef $$RetentionsTableUpdateCompanionBuilder = RetentionsCompanion Function({
  Value<String> appId,
  Value<String> cohortDay,
  Value<int> cohortSize,
  Value<int?> day1,
  Value<int?> day7,
  Value<int?> day30,
  Value<int> rowid,
});

final class $$RetentionsTableReferences extends BaseReferences<_$KestrelDatabase, $RetentionsTable, RetentionRow> {
  $$RetentionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AppsTable _appIdTable(_$KestrelDatabase db) => db.apps.createAlias('retentions__app_id__apps__id');

  $$AppsTableProcessedTableManager get appId {
    final $_column = $_itemColumn<String>('app_id')!;

    final manager = $$AppsTableTableManager($_db, $_db.apps).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_appIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$RetentionsTableFilterComposer extends Composer<_$KestrelDatabase, $RetentionsTable> {
  $$RetentionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cohortDay =>
      $composableBuilder(column: $table.cohortDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cohortSize =>
      $composableBuilder(column: $table.cohortSize, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get day1 => $composableBuilder(column: $table.day1, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get day7 => $composableBuilder(column: $table.day7, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get day30 => $composableBuilder(column: $table.day30, builder: (column) => ColumnFilters(column));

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

class $$RetentionsTableOrderingComposer extends Composer<_$KestrelDatabase, $RetentionsTable> {
  $$RetentionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cohortDay =>
      $composableBuilder(column: $table.cohortDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cohortSize =>
      $composableBuilder(column: $table.cohortSize, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get day1 =>
      $composableBuilder(column: $table.day1, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get day7 =>
      $composableBuilder(column: $table.day7, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get day30 =>
      $composableBuilder(column: $table.day30, builder: (column) => ColumnOrderings(column));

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

class $$RetentionsTableAnnotationComposer extends Composer<_$KestrelDatabase, $RetentionsTable> {
  $$RetentionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cohortDay => $composableBuilder(column: $table.cohortDay, builder: (column) => column);

  GeneratedColumn<int> get cohortSize => $composableBuilder(column: $table.cohortSize, builder: (column) => column);

  GeneratedColumn<int> get day1 => $composableBuilder(column: $table.day1, builder: (column) => column);

  GeneratedColumn<int> get day7 => $composableBuilder(column: $table.day7, builder: (column) => column);

  GeneratedColumn<int> get day30 => $composableBuilder(column: $table.day30, builder: (column) => column);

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

class $$RetentionsTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $RetentionsTable,
          RetentionRow,
          $$RetentionsTableFilterComposer,
          $$RetentionsTableOrderingComposer,
          $$RetentionsTableAnnotationComposer,
          $$RetentionsTableCreateCompanionBuilder,
          $$RetentionsTableUpdateCompanionBuilder,
          (RetentionRow, $$RetentionsTableReferences),
          RetentionRow,
          PrefetchHooks Function({bool appId})
        > {
  $$RetentionsTableTableManager(_$KestrelDatabase db, $RetentionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RetentionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RetentionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RetentionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> appId = const Value.absent(),
                Value<String> cohortDay = const Value.absent(),
                Value<int> cohortSize = const Value.absent(),
                Value<int?> day1 = const Value.absent(),
                Value<int?> day7 = const Value.absent(),
                Value<int?> day30 = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RetentionsCompanion(
                appId: appId,
                cohortDay: cohortDay,
                cohortSize: cohortSize,
                day1: day1,
                day7: day7,
                day30: day30,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String appId,
                required String cohortDay,
                required int cohortSize,
                Value<int?> day1 = const Value.absent(),
                Value<int?> day7 = const Value.absent(),
                Value<int?> day30 = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RetentionsCompanion.insert(
                appId: appId,
                cohortDay: cohortDay,
                cohortSize: cohortSize,
                day1: day1,
                day7: day7,
                day30: day30,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (e.readTable<$RetentionsTable, RetentionRow>(table), $$RetentionsTableReferences(db, table, e)),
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
                        referencedTable: $$RetentionsTableReferences._appIdTable(db),
                        referencedColumn: $$RetentionsTableReferences._appIdTable(db).id,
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

typedef $$RetentionsTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $RetentionsTable,
      RetentionRow,
      $$RetentionsTableFilterComposer,
      $$RetentionsTableOrderingComposer,
      $$RetentionsTableAnnotationComposer,
      $$RetentionsTableCreateCompanionBuilder,
      $$RetentionsTableUpdateCompanionBuilder,
      (RetentionRow, $$RetentionsTableReferences),
      RetentionRow,
      PrefetchHooks Function({bool appId})
    >;
typedef $$AcquisitionsTableCreateCompanionBuilder = AcquisitionsCompanion Function({
  required String day,
  required String appId,
  required String source,
  required String medium,
  required String campaign,
  required int firstOpens,
  Value<int> rowid,
});
typedef $$AcquisitionsTableUpdateCompanionBuilder = AcquisitionsCompanion Function({
  Value<String> day,
  Value<String> appId,
  Value<String> source,
  Value<String> medium,
  Value<String> campaign,
  Value<int> firstOpens,
  Value<int> rowid,
});

final class $$AcquisitionsTableReferences
    extends BaseReferences<_$KestrelDatabase, $AcquisitionsTable, AcquisitionRow> {
  $$AcquisitionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AppsTable _appIdTable(_$KestrelDatabase db) => db.apps.createAlias('acquisitions__app_id__apps__id');

  $$AppsTableProcessedTableManager get appId {
    final $_column = $_itemColumn<String>('app_id')!;

    final manager = $$AppsTableTableManager($_db, $_db.apps).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_appIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$AcquisitionsTableFilterComposer extends Composer<_$KestrelDatabase, $AcquisitionsTable> {
  $$AcquisitionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get medium =>
      $composableBuilder(column: $table.medium, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get campaign =>
      $composableBuilder(column: $table.campaign, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get firstOpens =>
      $composableBuilder(column: $table.firstOpens, builder: (column) => ColumnFilters(column));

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

class $$AcquisitionsTableOrderingComposer extends Composer<_$KestrelDatabase, $AcquisitionsTable> {
  $$AcquisitionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get medium =>
      $composableBuilder(column: $table.medium, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get campaign =>
      $composableBuilder(column: $table.campaign, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get firstOpens =>
      $composableBuilder(column: $table.firstOpens, builder: (column) => ColumnOrderings(column));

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

class $$AcquisitionsTableAnnotationComposer extends Composer<_$KestrelDatabase, $AcquisitionsTable> {
  $$AcquisitionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get source => $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get medium => $composableBuilder(column: $table.medium, builder: (column) => column);

  GeneratedColumn<String> get campaign => $composableBuilder(column: $table.campaign, builder: (column) => column);

  GeneratedColumn<int> get firstOpens => $composableBuilder(column: $table.firstOpens, builder: (column) => column);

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

class $$AcquisitionsTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $AcquisitionsTable,
          AcquisitionRow,
          $$AcquisitionsTableFilterComposer,
          $$AcquisitionsTableOrderingComposer,
          $$AcquisitionsTableAnnotationComposer,
          $$AcquisitionsTableCreateCompanionBuilder,
          $$AcquisitionsTableUpdateCompanionBuilder,
          (AcquisitionRow, $$AcquisitionsTableReferences),
          AcquisitionRow,
          PrefetchHooks Function({bool appId})
        > {
  $$AcquisitionsTableTableManager(_$KestrelDatabase db, $AcquisitionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AcquisitionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AcquisitionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AcquisitionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> appId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> medium = const Value.absent(),
                Value<String> campaign = const Value.absent(),
                Value<int> firstOpens = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AcquisitionsCompanion(
                day: day,
                appId: appId,
                source: source,
                medium: medium,
                campaign: campaign,
                firstOpens: firstOpens,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String appId,
                required String source,
                required String medium,
                required String campaign,
                required int firstOpens,
                Value<int> rowid = const Value.absent(),
              }) => AcquisitionsCompanion.insert(
                day: day,
                appId: appId,
                source: source,
                medium: medium,
                campaign: campaign,
                firstOpens: firstOpens,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AcquisitionsTable, AcquisitionRow>(table),
                  $$AcquisitionsTableReferences(db, table, e),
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
                        referencedTable: $$AcquisitionsTableReferences._appIdTable(db),
                        referencedColumn: $$AcquisitionsTableReferences._appIdTable(db).id,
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

typedef $$AcquisitionsTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $AcquisitionsTable,
      AcquisitionRow,
      $$AcquisitionsTableFilterComposer,
      $$AcquisitionsTableOrderingComposer,
      $$AcquisitionsTableAnnotationComposer,
      $$AcquisitionsTableCreateCompanionBuilder,
      $$AcquisitionsTableUpdateCompanionBuilder,
      (AcquisitionRow, $$AcquisitionsTableReferences),
      AcquisitionRow,
      PrefetchHooks Function({bool appId})
    >;
typedef $$ExchangeRatesTableCreateCompanionBuilder = ExchangeRatesCompanion Function({
  required String day,
  required String currency,
  required double perEuro,
  Value<int> rowid,
});
typedef $$ExchangeRatesTableUpdateCompanionBuilder = ExchangeRatesCompanion Function({
  Value<String> day,
  Value<String> currency,
  Value<double> perEuro,
  Value<int> rowid,
});

class $$ExchangeRatesTableFilterComposer extends Composer<_$KestrelDatabase, $ExchangeRatesTable> {
  $$ExchangeRatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get perEuro =>
      $composableBuilder(column: $table.perEuro, builder: (column) => ColumnFilters(column));
}

class $$ExchangeRatesTableOrderingComposer extends Composer<_$KestrelDatabase, $ExchangeRatesTable> {
  $$ExchangeRatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get perEuro =>
      $composableBuilder(column: $table.perEuro, builder: (column) => ColumnOrderings(column));
}

class $$ExchangeRatesTableAnnotationComposer extends Composer<_$KestrelDatabase, $ExchangeRatesTable> {
  $$ExchangeRatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get currency => $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<double> get perEuro => $composableBuilder(column: $table.perEuro, builder: (column) => column);
}

class $$ExchangeRatesTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $ExchangeRatesTable,
          ExchangeRateRow,
          $$ExchangeRatesTableFilterComposer,
          $$ExchangeRatesTableOrderingComposer,
          $$ExchangeRatesTableAnnotationComposer,
          $$ExchangeRatesTableCreateCompanionBuilder,
          $$ExchangeRatesTableUpdateCompanionBuilder,
          (ExchangeRateRow, BaseReferences<_$KestrelDatabase, $ExchangeRatesTable, ExchangeRateRow>),
          ExchangeRateRow,
          PrefetchHooks Function()
        > {
  $$ExchangeRatesTableTableManager(_$KestrelDatabase db, $ExchangeRatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ExchangeRatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ExchangeRatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ExchangeRatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> day = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<double> perEuro = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => ExchangeRatesCompanion(day: day, currency: currency, perEuro: perEuro, rowid: rowid),
          createCompanionCallback: ({
            required String day,
            required String currency,
            required double perEuro,
            Value<int> rowid = const Value.absent(),
          }) => ExchangeRatesCompanion.insert(day: day, currency: currency, perEuro: perEuro, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExchangeRatesTable, ExchangeRateRow>(table),
                  BaseReferences<_$KestrelDatabase, $ExchangeRatesTable, ExchangeRateRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExchangeRatesTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $ExchangeRatesTable,
      ExchangeRateRow,
      $$ExchangeRatesTableFilterComposer,
      $$ExchangeRatesTableOrderingComposer,
      $$ExchangeRatesTableAnnotationComposer,
      $$ExchangeRatesTableCreateCompanionBuilder,
      $$ExchangeRatesTableUpdateCompanionBuilder,
      (ExchangeRateRow, BaseReferences<_$KestrelDatabase, $ExchangeRatesTable, ExchangeRateRow>),
      ExchangeRateRow,
      PrefetchHooks Function()
    >;
typedef $$ImportedFilesTableCreateCompanionBuilder = ImportedFilesCompanion Function({
  required String source,
  required String name,
  required String version,
  required DateTime importedAt,
  Value<int> rowid,
});
typedef $$ImportedFilesTableUpdateCompanionBuilder = ImportedFilesCompanion Function({
  Value<String> source,
  Value<String> name,
  Value<String> version,
  Value<DateTime> importedAt,
  Value<int> rowid,
});

class $$ImportedFilesTableFilterComposer extends Composer<_$KestrelDatabase, $ImportedFilesTable> {
  $$ImportedFilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get importedAt =>
      $composableBuilder(column: $table.importedAt, builder: (column) => ColumnFilters(column));
}

class $$ImportedFilesTableOrderingComposer extends Composer<_$KestrelDatabase, $ImportedFilesTable> {
  $$ImportedFilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get importedAt =>
      $composableBuilder(column: $table.importedAt, builder: (column) => ColumnOrderings(column));
}

class $$ImportedFilesTableAnnotationComposer extends Composer<_$KestrelDatabase, $ImportedFilesTable> {
  $$ImportedFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get source => $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get version => $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get importedAt =>
      $composableBuilder(column: $table.importedAt, builder: (column) => column);
}

class $$ImportedFilesTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $ImportedFilesTable,
          ImportedFileRow,
          $$ImportedFilesTableFilterComposer,
          $$ImportedFilesTableOrderingComposer,
          $$ImportedFilesTableAnnotationComposer,
          $$ImportedFilesTableCreateCompanionBuilder,
          $$ImportedFilesTableUpdateCompanionBuilder,
          (ImportedFileRow, BaseReferences<_$KestrelDatabase, $ImportedFilesTable, ImportedFileRow>),
          ImportedFileRow,
          PrefetchHooks Function()
        > {
  $$ImportedFilesTableTableManager(_$KestrelDatabase db, $ImportedFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ImportedFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ImportedFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ImportedFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> source = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<DateTime> importedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportedFilesCompanion(
                source: source,
                name: name,
                version: version,
                importedAt: importedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String source,
                required String name,
                required String version,
                required DateTime importedAt,
                Value<int> rowid = const Value.absent(),
              }) => ImportedFilesCompanion.insert(
                source: source,
                name: name,
                version: version,
                importedAt: importedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImportedFilesTable, ImportedFileRow>(table),
                  BaseReferences<_$KestrelDatabase, $ImportedFilesTable, ImportedFileRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImportedFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $ImportedFilesTable,
      ImportedFileRow,
      $$ImportedFilesTableFilterComposer,
      $$ImportedFilesTableOrderingComposer,
      $$ImportedFilesTableAnnotationComposer,
      $$ImportedFilesTableCreateCompanionBuilder,
      $$ImportedFilesTableUpdateCompanionBuilder,
      (ImportedFileRow, BaseReferences<_$KestrelDatabase, $ImportedFilesTable, ImportedFileRow>),
      ImportedFileRow,
      PrefetchHooks Function()
    >;
typedef $$CampaignsTableCreateCompanionBuilder = CampaignsCompanion Function({
  required String appId,
  required String name,
  required String source,
  required String medium,
  Value<String?> note,
  Value<String?> appStoreUrl,
  Value<String?> googlePlayUrl,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$CampaignsTableUpdateCompanionBuilder = CampaignsCompanion Function({
  Value<String> appId,
  Value<String> name,
  Value<String> source,
  Value<String> medium,
  Value<String?> note,
  Value<String?> appStoreUrl,
  Value<String?> googlePlayUrl,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$CampaignsTableReferences extends BaseReferences<_$KestrelDatabase, $CampaignsTable, CampaignRow> {
  $$CampaignsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AppsTable _appIdTable(_$KestrelDatabase db) => db.apps.createAlias('campaigns__app_id__apps__id');

  $$AppsTableProcessedTableManager get appId {
    final $_column = $_itemColumn<String>('app_id')!;

    final manager = $$AppsTableTableManager($_db, $_db.apps).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_appIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CampaignsTableFilterComposer extends Composer<_$KestrelDatabase, $CampaignsTable> {
  $$CampaignsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get medium =>
      $composableBuilder(column: $table.medium, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get appStoreUrl =>
      $composableBuilder(column: $table.appStoreUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get googlePlayUrl =>
      $composableBuilder(column: $table.googlePlayUrl, builder: (column) => ColumnFilters(column));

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

class $$CampaignsTableOrderingComposer extends Composer<_$KestrelDatabase, $CampaignsTable> {
  $$CampaignsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get medium =>
      $composableBuilder(column: $table.medium, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get appStoreUrl =>
      $composableBuilder(column: $table.appStoreUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get googlePlayUrl =>
      $composableBuilder(column: $table.googlePlayUrl, builder: (column) => ColumnOrderings(column));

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

class $$CampaignsTableAnnotationComposer extends Composer<_$KestrelDatabase, $CampaignsTable> {
  $$CampaignsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get source => $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get medium => $composableBuilder(column: $table.medium, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get appStoreUrl =>
      $composableBuilder(column: $table.appStoreUrl, builder: (column) => column);

  GeneratedColumn<String> get googlePlayUrl =>
      $composableBuilder(column: $table.googlePlayUrl, builder: (column) => column);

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

class $$CampaignsTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $CampaignsTable,
          CampaignRow,
          $$CampaignsTableFilterComposer,
          $$CampaignsTableOrderingComposer,
          $$CampaignsTableAnnotationComposer,
          $$CampaignsTableCreateCompanionBuilder,
          $$CampaignsTableUpdateCompanionBuilder,
          (CampaignRow, $$CampaignsTableReferences),
          CampaignRow,
          PrefetchHooks Function({bool appId})
        > {
  $$CampaignsTableTableManager(_$KestrelDatabase db, $CampaignsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CampaignsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CampaignsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CampaignsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> appId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> medium = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> appStoreUrl = const Value.absent(),
                Value<String?> googlePlayUrl = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CampaignsCompanion(
                appId: appId,
                name: name,
                source: source,
                medium: medium,
                note: note,
                appStoreUrl: appStoreUrl,
                googlePlayUrl: googlePlayUrl,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String appId,
                required String name,
                required String source,
                required String medium,
                Value<String?> note = const Value.absent(),
                Value<String?> appStoreUrl = const Value.absent(),
                Value<String?> googlePlayUrl = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CampaignsCompanion.insert(
                appId: appId,
                name: name,
                source: source,
                medium: medium,
                note: note,
                appStoreUrl: appStoreUrl,
                googlePlayUrl: googlePlayUrl,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$CampaignsTable, CampaignRow>(table), $$CampaignsTableReferences(db, table, e)))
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
                        referencedTable: $$CampaignsTableReferences._appIdTable(db),
                        referencedColumn: $$CampaignsTableReferences._appIdTable(db).id,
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

typedef $$CampaignsTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $CampaignsTable,
      CampaignRow,
      $$CampaignsTableFilterComposer,
      $$CampaignsTableOrderingComposer,
      $$CampaignsTableAnnotationComposer,
      $$CampaignsTableCreateCompanionBuilder,
      $$CampaignsTableUpdateCompanionBuilder,
      (CampaignRow, $$CampaignsTableReferences),
      CampaignRow,
      PrefetchHooks Function({bool appId})
    >;
typedef $$CampaignResultsTableCreateCompanionBuilder = CampaignResultsCompanion Function({
  required String day,
  required String appId,
  required String campaign,
  required Channel channel,
  Value<int?> pageViews,
  Value<int?> downloads,
  Value<int?> revenueMicros,
  Value<String?> currency,
  Value<String?> reportCurrency,
  Value<int?> revenueConvertedMicros,
  Value<int> rowid,
});
typedef $$CampaignResultsTableUpdateCompanionBuilder = CampaignResultsCompanion Function({
  Value<String> day,
  Value<String> appId,
  Value<String> campaign,
  Value<Channel> channel,
  Value<int?> pageViews,
  Value<int?> downloads,
  Value<int?> revenueMicros,
  Value<String?> currency,
  Value<String?> reportCurrency,
  Value<int?> revenueConvertedMicros,
  Value<int> rowid,
});

final class $$CampaignResultsTableReferences
    extends BaseReferences<_$KestrelDatabase, $CampaignResultsTable, CampaignResultRow> {
  $$CampaignResultsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AppsTable _appIdTable(_$KestrelDatabase db) => db.apps.createAlias('campaign_results__app_id__apps__id');

  $$AppsTableProcessedTableManager get appId {
    final $_column = $_itemColumn<String>('app_id')!;

    final manager = $$AppsTableTableManager($_db, $_db.apps).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_appIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CampaignResultsTableFilterComposer extends Composer<_$KestrelDatabase, $CampaignResultsTable> {
  $$CampaignResultsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get campaign =>
      $composableBuilder(column: $table.campaign, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Channel, Channel, String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get pageViews =>
      $composableBuilder(column: $table.pageViews, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get downloads =>
      $composableBuilder(column: $table.downloads, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revenueMicros =>
      $composableBuilder(column: $table.revenueMicros, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reportCurrency =>
      $composableBuilder(column: $table.reportCurrency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revenueConvertedMicros =>
      $composableBuilder(column: $table.revenueConvertedMicros, builder: (column) => ColumnFilters(column));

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

class $$CampaignResultsTableOrderingComposer extends Composer<_$KestrelDatabase, $CampaignResultsTable> {
  $$CampaignResultsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get campaign =>
      $composableBuilder(column: $table.campaign, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pageViews =>
      $composableBuilder(column: $table.pageViews, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get downloads =>
      $composableBuilder(column: $table.downloads, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revenueMicros =>
      $composableBuilder(column: $table.revenueMicros, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reportCurrency =>
      $composableBuilder(column: $table.reportCurrency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revenueConvertedMicros =>
      $composableBuilder(column: $table.revenueConvertedMicros, builder: (column) => ColumnOrderings(column));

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

class $$CampaignResultsTableAnnotationComposer extends Composer<_$KestrelDatabase, $CampaignResultsTable> {
  $$CampaignResultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get campaign => $composableBuilder(column: $table.campaign, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Channel, String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<int> get pageViews => $composableBuilder(column: $table.pageViews, builder: (column) => column);

  GeneratedColumn<int> get downloads => $composableBuilder(column: $table.downloads, builder: (column) => column);

  GeneratedColumn<int> get revenueMicros =>
      $composableBuilder(column: $table.revenueMicros, builder: (column) => column);

  GeneratedColumn<String> get currency => $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get reportCurrency =>
      $composableBuilder(column: $table.reportCurrency, builder: (column) => column);

  GeneratedColumn<int> get revenueConvertedMicros =>
      $composableBuilder(column: $table.revenueConvertedMicros, builder: (column) => column);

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

class $$CampaignResultsTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $CampaignResultsTable,
          CampaignResultRow,
          $$CampaignResultsTableFilterComposer,
          $$CampaignResultsTableOrderingComposer,
          $$CampaignResultsTableAnnotationComposer,
          $$CampaignResultsTableCreateCompanionBuilder,
          $$CampaignResultsTableUpdateCompanionBuilder,
          (CampaignResultRow, $$CampaignResultsTableReferences),
          CampaignResultRow,
          PrefetchHooks Function({bool appId})
        > {
  $$CampaignResultsTableTableManager(_$KestrelDatabase db, $CampaignResultsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CampaignResultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CampaignResultsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CampaignResultsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> appId = const Value.absent(),
                Value<String> campaign = const Value.absent(),
                Value<Channel> channel = const Value.absent(),
                Value<int?> pageViews = const Value.absent(),
                Value<int?> downloads = const Value.absent(),
                Value<int?> revenueMicros = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<String?> reportCurrency = const Value.absent(),
                Value<int?> revenueConvertedMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CampaignResultsCompanion(
                day: day,
                appId: appId,
                campaign: campaign,
                channel: channel,
                pageViews: pageViews,
                downloads: downloads,
                revenueMicros: revenueMicros,
                currency: currency,
                reportCurrency: reportCurrency,
                revenueConvertedMicros: revenueConvertedMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String appId,
                required String campaign,
                required Channel channel,
                Value<int?> pageViews = const Value.absent(),
                Value<int?> downloads = const Value.absent(),
                Value<int?> revenueMicros = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<String?> reportCurrency = const Value.absent(),
                Value<int?> revenueConvertedMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CampaignResultsCompanion.insert(
                day: day,
                appId: appId,
                campaign: campaign,
                channel: channel,
                pageViews: pageViews,
                downloads: downloads,
                revenueMicros: revenueMicros,
                currency: currency,
                reportCurrency: reportCurrency,
                revenueConvertedMicros: revenueConvertedMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CampaignResultsTable, CampaignResultRow>(table),
                  $$CampaignResultsTableReferences(db, table, e),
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
                        referencedTable: $$CampaignResultsTableReferences._appIdTable(db),
                        referencedColumn: $$CampaignResultsTableReferences._appIdTable(db).id,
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

typedef $$CampaignResultsTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $CampaignResultsTable,
      CampaignResultRow,
      $$CampaignResultsTableFilterComposer,
      $$CampaignResultsTableOrderingComposer,
      $$CampaignResultsTableAnnotationComposer,
      $$CampaignResultsTableCreateCompanionBuilder,
      $$CampaignResultsTableUpdateCompanionBuilder,
      (CampaignResultRow, $$CampaignResultsTableReferences),
      CampaignResultRow,
      PrefetchHooks Function({bool appId})
    >;
typedef $$SearchQueriesTableCreateCompanionBuilder = SearchQueriesCompanion Function({
  required String day,
  required String property,
  required String query,
  required String page,
  required String country,
  required int impressions,
  required int clicks,
  required double position,
  Value<int> rowid,
});
typedef $$SearchQueriesTableUpdateCompanionBuilder = SearchQueriesCompanion Function({
  Value<String> day,
  Value<String> property,
  Value<String> query,
  Value<String> page,
  Value<String> country,
  Value<int> impressions,
  Value<int> clicks,
  Value<double> position,
  Value<int> rowid,
});

class $$SearchQueriesTableFilterComposer extends Composer<_$KestrelDatabase, $SearchQueriesTable> {
  $$SearchQueriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get property =>
      $composableBuilder(column: $table.property, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get query =>
      $composableBuilder(column: $table.query, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get page => $composableBuilder(column: $table.page, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get impressions =>
      $composableBuilder(column: $table.impressions, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get clicks =>
      $composableBuilder(column: $table.clicks, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get position =>
      $composableBuilder(column: $table.position, builder: (column) => ColumnFilters(column));
}

class $$SearchQueriesTableOrderingComposer extends Composer<_$KestrelDatabase, $SearchQueriesTable> {
  $$SearchQueriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get property =>
      $composableBuilder(column: $table.property, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get query =>
      $composableBuilder(column: $table.query, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get page =>
      $composableBuilder(column: $table.page, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get impressions =>
      $composableBuilder(column: $table.impressions, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get clicks =>
      $composableBuilder(column: $table.clicks, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get position =>
      $composableBuilder(column: $table.position, builder: (column) => ColumnOrderings(column));
}

class $$SearchQueriesTableAnnotationComposer extends Composer<_$KestrelDatabase, $SearchQueriesTable> {
  $$SearchQueriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get property => $composableBuilder(column: $table.property, builder: (column) => column);

  GeneratedColumn<String> get query => $composableBuilder(column: $table.query, builder: (column) => column);

  GeneratedColumn<String> get page => $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<String> get country => $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<int> get impressions => $composableBuilder(column: $table.impressions, builder: (column) => column);

  GeneratedColumn<int> get clicks => $composableBuilder(column: $table.clicks, builder: (column) => column);

  GeneratedColumn<double> get position => $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$SearchQueriesTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $SearchQueriesTable,
          SearchQueryRow,
          $$SearchQueriesTableFilterComposer,
          $$SearchQueriesTableOrderingComposer,
          $$SearchQueriesTableAnnotationComposer,
          $$SearchQueriesTableCreateCompanionBuilder,
          $$SearchQueriesTableUpdateCompanionBuilder,
          (SearchQueryRow, BaseReferences<_$KestrelDatabase, $SearchQueriesTable, SearchQueryRow>),
          SearchQueryRow,
          PrefetchHooks Function()
        > {
  $$SearchQueriesTableTableManager(_$KestrelDatabase db, $SearchQueriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SearchQueriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SearchQueriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SearchQueriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> property = const Value.absent(),
                Value<String> query = const Value.absent(),
                Value<String> page = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<int> impressions = const Value.absent(),
                Value<int> clicks = const Value.absent(),
                Value<double> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SearchQueriesCompanion(
                day: day,
                property: property,
                query: query,
                page: page,
                country: country,
                impressions: impressions,
                clicks: clicks,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String property,
                required String query,
                required String page,
                required String country,
                required int impressions,
                required int clicks,
                required double position,
                Value<int> rowid = const Value.absent(),
              }) => SearchQueriesCompanion.insert(
                day: day,
                property: property,
                query: query,
                page: page,
                country: country,
                impressions: impressions,
                clicks: clicks,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SearchQueriesTable, SearchQueryRow>(table),
                  BaseReferences<_$KestrelDatabase, $SearchQueriesTable, SearchQueryRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SearchQueriesTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $SearchQueriesTable,
      SearchQueryRow,
      $$SearchQueriesTableFilterComposer,
      $$SearchQueriesTableOrderingComposer,
      $$SearchQueriesTableAnnotationComposer,
      $$SearchQueriesTableCreateCompanionBuilder,
      $$SearchQueriesTableUpdateCompanionBuilder,
      (SearchQueryRow, BaseReferences<_$KestrelDatabase, $SearchQueriesTable, SearchQueryRow>),
      SearchQueryRow,
      PrefetchHooks Function()
    >;
typedef $$ReviewsTableCreateCompanionBuilder = ReviewsCompanion Function({
  required String day,
  required String appId,
  required Channel channel,
  required String reviewId,
  required int rating,
  Value<String?> title,
  Value<String?> body,
  Value<String?> author,
  Value<String?> country,
  Value<String?> language,
  Value<String?> version,
  Value<String?> reply,
  Value<int> rowid,
});
typedef $$ReviewsTableUpdateCompanionBuilder = ReviewsCompanion Function({
  Value<String> day,
  Value<String> appId,
  Value<Channel> channel,
  Value<String> reviewId,
  Value<int> rating,
  Value<String?> title,
  Value<String?> body,
  Value<String?> author,
  Value<String?> country,
  Value<String?> language,
  Value<String?> version,
  Value<String?> reply,
  Value<int> rowid,
});

final class $$ReviewsTableReferences extends BaseReferences<_$KestrelDatabase, $ReviewsTable, ReviewRow> {
  $$ReviewsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AppsTable _appIdTable(_$KestrelDatabase db) => db.apps.createAlias('reviews__app_id__apps__id');

  $$AppsTableProcessedTableManager get appId {
    final $_column = $_itemColumn<String>('app_id')!;

    final manager = $$AppsTableTableManager($_db, $_db.apps).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_appIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ReviewsTableFilterComposer extends Composer<_$KestrelDatabase, $ReviewsTable> {
  $$ReviewsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Channel, Channel, String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get reviewId =>
      $composableBuilder(column: $table.reviewId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reply =>
      $composableBuilder(column: $table.reply, builder: (column) => ColumnFilters(column));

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

class $$ReviewsTableOrderingComposer extends Composer<_$KestrelDatabase, $ReviewsTable> {
  $$ReviewsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reviewId =>
      $composableBuilder(column: $table.reviewId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reply =>
      $composableBuilder(column: $table.reply, builder: (column) => ColumnOrderings(column));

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

class $$ReviewsTableAnnotationComposer extends Composer<_$KestrelDatabase, $ReviewsTable> {
  $$ReviewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Channel, String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<String> get reviewId => $composableBuilder(column: $table.reviewId, builder: (column) => column);

  GeneratedColumn<int> get rating => $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body => $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get author => $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get country => $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get language => $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get version => $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get reply => $composableBuilder(column: $table.reply, builder: (column) => column);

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

class $$ReviewsTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $ReviewsTable,
          ReviewRow,
          $$ReviewsTableFilterComposer,
          $$ReviewsTableOrderingComposer,
          $$ReviewsTableAnnotationComposer,
          $$ReviewsTableCreateCompanionBuilder,
          $$ReviewsTableUpdateCompanionBuilder,
          (ReviewRow, $$ReviewsTableReferences),
          ReviewRow,
          PrefetchHooks Function({bool appId})
        > {
  $$ReviewsTableTableManager(_$KestrelDatabase db, $ReviewsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ReviewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ReviewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ReviewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> appId = const Value.absent(),
                Value<Channel> channel = const Value.absent(),
                Value<String> reviewId = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> body = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<String?> version = const Value.absent(),
                Value<String?> reply = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewsCompanion(
                day: day,
                appId: appId,
                channel: channel,
                reviewId: reviewId,
                rating: rating,
                title: title,
                body: body,
                author: author,
                country: country,
                language: language,
                version: version,
                reply: reply,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String appId,
                required Channel channel,
                required String reviewId,
                required int rating,
                Value<String?> title = const Value.absent(),
                Value<String?> body = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<String?> version = const Value.absent(),
                Value<String?> reply = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewsCompanion.insert(
                day: day,
                appId: appId,
                channel: channel,
                reviewId: reviewId,
                rating: rating,
                title: title,
                body: body,
                author: author,
                country: country,
                language: language,
                version: version,
                reply: reply,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$ReviewsTable, ReviewRow>(table), $$ReviewsTableReferences(db, table, e)))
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
                        referencedTable: $$ReviewsTableReferences._appIdTable(db),
                        referencedColumn: $$ReviewsTableReferences._appIdTable(db).id,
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

typedef $$ReviewsTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $ReviewsTable,
      ReviewRow,
      $$ReviewsTableFilterComposer,
      $$ReviewsTableOrderingComposer,
      $$ReviewsTableAnnotationComposer,
      $$ReviewsTableCreateCompanionBuilder,
      $$ReviewsTableUpdateCompanionBuilder,
      (ReviewRow, $$ReviewsTableReferences),
      ReviewRow,
      PrefetchHooks Function({bool appId})
    >;
typedef $$AiSearchPagesTableCreateCompanionBuilder = AiSearchPagesCompanion Function({
  required String day,
  required String property,
  required String page,
  required String country,
  required int impressions,
  required int clicks,
  Value<int> rowid,
});
typedef $$AiSearchPagesTableUpdateCompanionBuilder = AiSearchPagesCompanion Function({
  Value<String> day,
  Value<String> property,
  Value<String> page,
  Value<String> country,
  Value<int> impressions,
  Value<int> clicks,
  Value<int> rowid,
});

class $$AiSearchPagesTableFilterComposer extends Composer<_$KestrelDatabase, $AiSearchPagesTable> {
  $$AiSearchPagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get property =>
      $composableBuilder(column: $table.property, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get page => $composableBuilder(column: $table.page, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get impressions =>
      $composableBuilder(column: $table.impressions, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get clicks =>
      $composableBuilder(column: $table.clicks, builder: (column) => ColumnFilters(column));
}

class $$AiSearchPagesTableOrderingComposer extends Composer<_$KestrelDatabase, $AiSearchPagesTable> {
  $$AiSearchPagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get property =>
      $composableBuilder(column: $table.property, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get page =>
      $composableBuilder(column: $table.page, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get impressions =>
      $composableBuilder(column: $table.impressions, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get clicks =>
      $composableBuilder(column: $table.clicks, builder: (column) => ColumnOrderings(column));
}

class $$AiSearchPagesTableAnnotationComposer extends Composer<_$KestrelDatabase, $AiSearchPagesTable> {
  $$AiSearchPagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get property => $composableBuilder(column: $table.property, builder: (column) => column);

  GeneratedColumn<String> get page => $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<String> get country => $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<int> get impressions => $composableBuilder(column: $table.impressions, builder: (column) => column);

  GeneratedColumn<int> get clicks => $composableBuilder(column: $table.clicks, builder: (column) => column);
}

class $$AiSearchPagesTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $AiSearchPagesTable,
          AiSearchPageRow,
          $$AiSearchPagesTableFilterComposer,
          $$AiSearchPagesTableOrderingComposer,
          $$AiSearchPagesTableAnnotationComposer,
          $$AiSearchPagesTableCreateCompanionBuilder,
          $$AiSearchPagesTableUpdateCompanionBuilder,
          (AiSearchPageRow, BaseReferences<_$KestrelDatabase, $AiSearchPagesTable, AiSearchPageRow>),
          AiSearchPageRow,
          PrefetchHooks Function()
        > {
  $$AiSearchPagesTableTableManager(_$KestrelDatabase db, $AiSearchPagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AiSearchPagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AiSearchPagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AiSearchPagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> property = const Value.absent(),
                Value<String> page = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<int> impressions = const Value.absent(),
                Value<int> clicks = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AiSearchPagesCompanion(
                day: day,
                property: property,
                page: page,
                country: country,
                impressions: impressions,
                clicks: clicks,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String property,
                required String page,
                required String country,
                required int impressions,
                required int clicks,
                Value<int> rowid = const Value.absent(),
              }) => AiSearchPagesCompanion.insert(
                day: day,
                property: property,
                page: page,
                country: country,
                impressions: impressions,
                clicks: clicks,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AiSearchPagesTable, AiSearchPageRow>(table),
                  BaseReferences<_$KestrelDatabase, $AiSearchPagesTable, AiSearchPageRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AiSearchPagesTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $AiSearchPagesTable,
      AiSearchPageRow,
      $$AiSearchPagesTableFilterComposer,
      $$AiSearchPagesTableOrderingComposer,
      $$AiSearchPagesTableAnnotationComposer,
      $$AiSearchPagesTableCreateCompanionBuilder,
      $$AiSearchPagesTableUpdateCompanionBuilder,
      (AiSearchPageRow, BaseReferences<_$KestrelDatabase, $AiSearchPagesTable, AiSearchPageRow>),
      AiSearchPageRow,
      PrefetchHooks Function()
    >;
typedef $$PageIndexStatusesTableCreateCompanionBuilder = PageIndexStatusesCompanion Function({
  required String property,
  required String url,
  required DateTime knownSince,
  Value<DateTime?> checkedAt,
  Value<String?> verdict,
  Value<String?> coverage,
  Value<DateTime?> lastCrawlAt,
  Value<int> rowid,
});
typedef $$PageIndexStatusesTableUpdateCompanionBuilder = PageIndexStatusesCompanion Function({
  Value<String> property,
  Value<String> url,
  Value<DateTime> knownSince,
  Value<DateTime?> checkedAt,
  Value<String?> verdict,
  Value<String?> coverage,
  Value<DateTime?> lastCrawlAt,
  Value<int> rowid,
});

class $$PageIndexStatusesTableFilterComposer extends Composer<_$KestrelDatabase, $PageIndexStatusesTable> {
  $$PageIndexStatusesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get property =>
      $composableBuilder(column: $table.property, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get url => $composableBuilder(column: $table.url, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get knownSince =>
      $composableBuilder(column: $table.knownSince, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get verdict =>
      $composableBuilder(column: $table.verdict, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get coverage =>
      $composableBuilder(column: $table.coverage, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastCrawlAt =>
      $composableBuilder(column: $table.lastCrawlAt, builder: (column) => ColumnFilters(column));
}

class $$PageIndexStatusesTableOrderingComposer extends Composer<_$KestrelDatabase, $PageIndexStatusesTable> {
  $$PageIndexStatusesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get property =>
      $composableBuilder(column: $table.property, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get knownSince =>
      $composableBuilder(column: $table.knownSince, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get verdict =>
      $composableBuilder(column: $table.verdict, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get coverage =>
      $composableBuilder(column: $table.coverage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastCrawlAt =>
      $composableBuilder(column: $table.lastCrawlAt, builder: (column) => ColumnOrderings(column));
}

class $$PageIndexStatusesTableAnnotationComposer extends Composer<_$KestrelDatabase, $PageIndexStatusesTable> {
  $$PageIndexStatusesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get property => $composableBuilder(column: $table.property, builder: (column) => column);

  GeneratedColumn<String> get url => $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<DateTime> get knownSince =>
      $composableBuilder(column: $table.knownSince, builder: (column) => column);

  GeneratedColumn<DateTime> get checkedAt => $composableBuilder(column: $table.checkedAt, builder: (column) => column);

  GeneratedColumn<String> get verdict => $composableBuilder(column: $table.verdict, builder: (column) => column);

  GeneratedColumn<String> get coverage => $composableBuilder(column: $table.coverage, builder: (column) => column);

  GeneratedColumn<DateTime> get lastCrawlAt =>
      $composableBuilder(column: $table.lastCrawlAt, builder: (column) => column);
}

class $$PageIndexStatusesTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $PageIndexStatusesTable,
          PageIndexRow,
          $$PageIndexStatusesTableFilterComposer,
          $$PageIndexStatusesTableOrderingComposer,
          $$PageIndexStatusesTableAnnotationComposer,
          $$PageIndexStatusesTableCreateCompanionBuilder,
          $$PageIndexStatusesTableUpdateCompanionBuilder,
          (PageIndexRow, BaseReferences<_$KestrelDatabase, $PageIndexStatusesTable, PageIndexRow>),
          PageIndexRow,
          PrefetchHooks Function()
        > {
  $$PageIndexStatusesTableTableManager(_$KestrelDatabase db, $PageIndexStatusesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$PageIndexStatusesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$PageIndexStatusesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$PageIndexStatusesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> property = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<DateTime> knownSince = const Value.absent(),
                Value<DateTime?> checkedAt = const Value.absent(),
                Value<String?> verdict = const Value.absent(),
                Value<String?> coverage = const Value.absent(),
                Value<DateTime?> lastCrawlAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PageIndexStatusesCompanion(
                property: property,
                url: url,
                knownSince: knownSince,
                checkedAt: checkedAt,
                verdict: verdict,
                coverage: coverage,
                lastCrawlAt: lastCrawlAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String property,
                required String url,
                required DateTime knownSince,
                Value<DateTime?> checkedAt = const Value.absent(),
                Value<String?> verdict = const Value.absent(),
                Value<String?> coverage = const Value.absent(),
                Value<DateTime?> lastCrawlAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PageIndexStatusesCompanion.insert(
                property: property,
                url: url,
                knownSince: knownSince,
                checkedAt: checkedAt,
                verdict: verdict,
                coverage: coverage,
                lastCrawlAt: lastCrawlAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PageIndexStatusesTable, PageIndexRow>(table),
                  BaseReferences<_$KestrelDatabase, $PageIndexStatusesTable, PageIndexRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PageIndexStatusesTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $PageIndexStatusesTable,
      PageIndexRow,
      $$PageIndexStatusesTableFilterComposer,
      $$PageIndexStatusesTableOrderingComposer,
      $$PageIndexStatusesTableAnnotationComposer,
      $$PageIndexStatusesTableCreateCompanionBuilder,
      $$PageIndexStatusesTableUpdateCompanionBuilder,
      (PageIndexRow, BaseReferences<_$KestrelDatabase, $PageIndexStatusesTable, PageIndexRow>),
      PageIndexRow,
      PrefetchHooks Function()
    >;
typedef $$SitemapSubmissionsTableCreateCompanionBuilder = SitemapSubmissionsCompanion Function({
  required String property,
  required String sitemap,
  required String contentHash,
  required DateTime submittedAt,
  Value<int> rowid,
});
typedef $$SitemapSubmissionsTableUpdateCompanionBuilder = SitemapSubmissionsCompanion Function({
  Value<String> property,
  Value<String> sitemap,
  Value<String> contentHash,
  Value<DateTime> submittedAt,
  Value<int> rowid,
});

class $$SitemapSubmissionsTableFilterComposer extends Composer<_$KestrelDatabase, $SitemapSubmissionsTable> {
  $$SitemapSubmissionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get property =>
      $composableBuilder(column: $table.property, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sitemap =>
      $composableBuilder(column: $table.sitemap, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contentHash =>
      $composableBuilder(column: $table.contentHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get submittedAt =>
      $composableBuilder(column: $table.submittedAt, builder: (column) => ColumnFilters(column));
}

class $$SitemapSubmissionsTableOrderingComposer extends Composer<_$KestrelDatabase, $SitemapSubmissionsTable> {
  $$SitemapSubmissionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get property =>
      $composableBuilder(column: $table.property, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sitemap =>
      $composableBuilder(column: $table.sitemap, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contentHash =>
      $composableBuilder(column: $table.contentHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get submittedAt =>
      $composableBuilder(column: $table.submittedAt, builder: (column) => ColumnOrderings(column));
}

class $$SitemapSubmissionsTableAnnotationComposer extends Composer<_$KestrelDatabase, $SitemapSubmissionsTable> {
  $$SitemapSubmissionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get property => $composableBuilder(column: $table.property, builder: (column) => column);

  GeneratedColumn<String> get sitemap => $composableBuilder(column: $table.sitemap, builder: (column) => column);

  GeneratedColumn<String> get contentHash =>
      $composableBuilder(column: $table.contentHash, builder: (column) => column);

  GeneratedColumn<DateTime> get submittedAt =>
      $composableBuilder(column: $table.submittedAt, builder: (column) => column);
}

class $$SitemapSubmissionsTableTableManager
    extends
        RootTableManager<
          _$KestrelDatabase,
          $SitemapSubmissionsTable,
          SitemapSubmissionRow,
          $$SitemapSubmissionsTableFilterComposer,
          $$SitemapSubmissionsTableOrderingComposer,
          $$SitemapSubmissionsTableAnnotationComposer,
          $$SitemapSubmissionsTableCreateCompanionBuilder,
          $$SitemapSubmissionsTableUpdateCompanionBuilder,
          (SitemapSubmissionRow, BaseReferences<_$KestrelDatabase, $SitemapSubmissionsTable, SitemapSubmissionRow>),
          SitemapSubmissionRow,
          PrefetchHooks Function()
        > {
  $$SitemapSubmissionsTableTableManager(_$KestrelDatabase db, $SitemapSubmissionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SitemapSubmissionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SitemapSubmissionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SitemapSubmissionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> property = const Value.absent(),
                Value<String> sitemap = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<DateTime> submittedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SitemapSubmissionsCompanion(
                property: property,
                sitemap: sitemap,
                contentHash: contentHash,
                submittedAt: submittedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String property,
                required String sitemap,
                required String contentHash,
                required DateTime submittedAt,
                Value<int> rowid = const Value.absent(),
              }) => SitemapSubmissionsCompanion.insert(
                property: property,
                sitemap: sitemap,
                contentHash: contentHash,
                submittedAt: submittedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SitemapSubmissionsTable, SitemapSubmissionRow>(table),
                  BaseReferences<_$KestrelDatabase, $SitemapSubmissionsTable, SitemapSubmissionRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SitemapSubmissionsTableProcessedTableManager =
    ProcessedTableManager<
      _$KestrelDatabase,
      $SitemapSubmissionsTable,
      SitemapSubmissionRow,
      $$SitemapSubmissionsTableFilterComposer,
      $$SitemapSubmissionsTableOrderingComposer,
      $$SitemapSubmissionsTableAnnotationComposer,
      $$SitemapSubmissionsTableCreateCompanionBuilder,
      $$SitemapSubmissionsTableUpdateCompanionBuilder,
      (SitemapSubmissionRow, BaseReferences<_$KestrelDatabase, $SitemapSubmissionsTable, SitemapSubmissionRow>),
      SitemapSubmissionRow,
      PrefetchHooks Function()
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
  $$StoreMetricsTableTableManager get storeMetrics => $$StoreMetricsTableTableManager(_db, _db.storeMetrics);
  $$RevenuesTableTableManager get revenues => $$RevenuesTableTableManager(_db, _db.revenues);
  $$AdRevenuesTableTableManager get adRevenues => $$AdRevenuesTableTableManager(_db, _db.adRevenues);
  $$SubscriptionMetricsTableTableManager get subscriptionMetrics =>
      $$SubscriptionMetricsTableTableManager(_db, _db.subscriptionMetrics);
  $$EngagementsTableTableManager get engagements => $$EngagementsTableTableManager(_db, _db.engagements);
  $$RetentionsTableTableManager get retentions => $$RetentionsTableTableManager(_db, _db.retentions);
  $$AcquisitionsTableTableManager get acquisitions => $$AcquisitionsTableTableManager(_db, _db.acquisitions);
  $$ExchangeRatesTableTableManager get exchangeRates => $$ExchangeRatesTableTableManager(_db, _db.exchangeRates);
  $$ImportedFilesTableTableManager get importedFiles => $$ImportedFilesTableTableManager(_db, _db.importedFiles);
  $$CampaignsTableTableManager get campaigns => $$CampaignsTableTableManager(_db, _db.campaigns);
  $$CampaignResultsTableTableManager get campaignResults =>
      $$CampaignResultsTableTableManager(_db, _db.campaignResults);
  $$SearchQueriesTableTableManager get searchQueries => $$SearchQueriesTableTableManager(_db, _db.searchQueries);
  $$ReviewsTableTableManager get reviews => $$ReviewsTableTableManager(_db, _db.reviews);
  $$AiSearchPagesTableTableManager get aiSearchPages => $$AiSearchPagesTableTableManager(_db, _db.aiSearchPages);
  $$PageIndexStatusesTableTableManager get pageIndexStatuses =>
      $$PageIndexStatusesTableTableManager(_db, _db.pageIndexStatuses);
  $$SitemapSubmissionsTableTableManager get sitemapSubmissions =>
      $$SitemapSubmissionsTableTableManager(_db, _db.sitemapSubmissions);
}
