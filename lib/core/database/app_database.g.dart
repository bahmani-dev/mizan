// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PreferencesTable extends Preferences
    with TableInfo<$PreferencesTable, Preference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preferences';
  @override
  VerificationContext validateIntegrity(Insertable<Preference> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Preference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Preference(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $PreferencesTable createAlias(String alias) {
    return $PreferencesTable(attachedDatabase, alias);
  }
}

class Preference extends DataClass implements Insertable<Preference> {
  final String key;
  final String value;
  const Preference({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  PreferencesCompanion toCompanion(bool nullToAbsent) {
    return PreferencesCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory Preference.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Preference(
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

  Preference copyWith({String? key, String? value}) => Preference(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  Preference copyWithCompanion(PreferencesCompanion data) {
    return Preference(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Preference(')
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
      (other is Preference &&
          other.key == this.key &&
          other.value == this.value);
}

class PreferencesCompanion extends UpdateCompanion<Preference> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const PreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferencesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<Preference> custom({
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

  PreferencesCompanion copyWith(
      {Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return PreferencesCompanion(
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
    return (StringBuffer('PreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FavoritesTable extends Favorites
    with TableInfo<$FavoritesTable, Favorite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _toolKeyMeta =
      const VerificationMeta('toolKey');
  @override
  late final GeneratedColumn<String> toolKey = GeneratedColumn<String>(
      'tool_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [toolKey, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorites';
  @override
  VerificationContext validateIntegrity(Insertable<Favorite> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tool_key')) {
      context.handle(_toolKeyMeta,
          toolKey.isAcceptableOrUnknown(data['tool_key']!, _toolKeyMeta));
    } else if (isInserting) {
      context.missing(_toolKeyMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {toolKey};
  @override
  Favorite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Favorite(
      toolKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tool_key'])!,
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
    );
  }

  @override
  $FavoritesTable createAlias(String alias) {
    return $FavoritesTable(attachedDatabase, alias);
  }
}

class Favorite extends DataClass implements Insertable<Favorite> {
  final String toolKey;
  final int position;
  const Favorite({required this.toolKey, required this.position});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tool_key'] = Variable<String>(toolKey);
    map['position'] = Variable<int>(position);
    return map;
  }

  FavoritesCompanion toCompanion(bool nullToAbsent) {
    return FavoritesCompanion(
      toolKey: Value(toolKey),
      position: Value(position),
    );
  }

  factory Favorite.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Favorite(
      toolKey: serializer.fromJson<String>(json['toolKey']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'toolKey': serializer.toJson<String>(toolKey),
      'position': serializer.toJson<int>(position),
    };
  }

  Favorite copyWith({String? toolKey, int? position}) => Favorite(
        toolKey: toolKey ?? this.toolKey,
        position: position ?? this.position,
      );
  Favorite copyWithCompanion(FavoritesCompanion data) {
    return Favorite(
      toolKey: data.toolKey.present ? data.toolKey.value : this.toolKey,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Favorite(')
          ..write('toolKey: $toolKey, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(toolKey, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Favorite &&
          other.toolKey == this.toolKey &&
          other.position == this.position);
}

class FavoritesCompanion extends UpdateCompanion<Favorite> {
  final Value<String> toolKey;
  final Value<int> position;
  final Value<int> rowid;
  const FavoritesCompanion({
    this.toolKey = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoritesCompanion.insert({
    required String toolKey,
    required int position,
    this.rowid = const Value.absent(),
  })  : toolKey = Value(toolKey),
        position = Value(position);
  static Insertable<Favorite> custom({
    Expression<String>? toolKey,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (toolKey != null) 'tool_key': toolKey,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoritesCompanion copyWith(
      {Value<String>? toolKey, Value<int>? position, Value<int>? rowid}) {
    return FavoritesCompanion(
      toolKey: toolKey ?? this.toolKey,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (toolKey.present) {
      map['tool_key'] = Variable<String>(toolKey.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoritesCompanion(')
          ..write('toolKey: $toolKey, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SelectedTopicsTable extends SelectedTopics
    with TableInfo<$SelectedTopicsTable, SelectedTopic> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SelectedTopicsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _topicMeta = const VerificationMeta('topic');
  @override
  late final GeneratedColumn<String> topic = GeneratedColumn<String>(
      'topic', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [topic];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'selected_topics';
  @override
  VerificationContext validateIntegrity(Insertable<SelectedTopic> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('topic')) {
      context.handle(
          _topicMeta, topic.isAcceptableOrUnknown(data['topic']!, _topicMeta));
    } else if (isInserting) {
      context.missing(_topicMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {topic};
  @override
  SelectedTopic map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SelectedTopic(
      topic: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}topic'])!,
    );
  }

  @override
  $SelectedTopicsTable createAlias(String alias) {
    return $SelectedTopicsTable(attachedDatabase, alias);
  }
}

class SelectedTopic extends DataClass implements Insertable<SelectedTopic> {
  final String topic;
  const SelectedTopic({required this.topic});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['topic'] = Variable<String>(topic);
    return map;
  }

  SelectedTopicsCompanion toCompanion(bool nullToAbsent) {
    return SelectedTopicsCompanion(
      topic: Value(topic),
    );
  }

  factory SelectedTopic.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SelectedTopic(
      topic: serializer.fromJson<String>(json['topic']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'topic': serializer.toJson<String>(topic),
    };
  }

  SelectedTopic copyWith({String? topic}) => SelectedTopic(
        topic: topic ?? this.topic,
      );
  SelectedTopic copyWithCompanion(SelectedTopicsCompanion data) {
    return SelectedTopic(
      topic: data.topic.present ? data.topic.value : this.topic,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SelectedTopic(')
          ..write('topic: $topic')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => topic.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SelectedTopic && other.topic == this.topic);
}

class SelectedTopicsCompanion extends UpdateCompanion<SelectedTopic> {
  final Value<String> topic;
  final Value<int> rowid;
  const SelectedTopicsCompanion({
    this.topic = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SelectedTopicsCompanion.insert({
    required String topic,
    this.rowid = const Value.absent(),
  }) : topic = Value(topic);
  static Insertable<SelectedTopic> custom({
    Expression<String>? topic,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (topic != null) 'topic': topic,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SelectedTopicsCompanion copyWith({Value<String>? topic, Value<int>? rowid}) {
    return SelectedTopicsCompanion(
      topic: topic ?? this.topic,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (topic.present) {
      map['topic'] = Variable<String>(topic.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SelectedTopicsCompanion(')
          ..write('topic: $topic, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedRatesTable extends CachedRates
    with TableInfo<$CachedRatesTable, CachedRate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedRatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _baseMeta = const VerificationMeta('base');
  @override
  late final GeneratedColumn<String> base = GeneratedColumn<String>(
      'base', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quoteMeta = const VerificationMeta('quote');
  @override
  late final GeneratedColumn<String> quote = GeneratedColumn<String>(
      'quote', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _requestedDateMeta =
      const VerificationMeta('requestedDate');
  @override
  late final GeneratedColumn<String> requestedDate = GeneratedColumn<String>(
      'requested_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rateDateMeta =
      const VerificationMeta('rateDate');
  @override
  late final GeneratedColumn<String> rateDate = GeneratedColumn<String>(
      'rate_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rateMeta = const VerificationMeta('rate');
  @override
  late final GeneratedColumn<double> rate = GeneratedColumn<double>(
      'rate', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _fetchedAtMeta =
      const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
      'fetched_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [base, quote, requestedDate, rateDate, rate, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_rates';
  @override
  VerificationContext validateIntegrity(Insertable<CachedRate> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('base')) {
      context.handle(
          _baseMeta, base.isAcceptableOrUnknown(data['base']!, _baseMeta));
    } else if (isInserting) {
      context.missing(_baseMeta);
    }
    if (data.containsKey('quote')) {
      context.handle(
          _quoteMeta, quote.isAcceptableOrUnknown(data['quote']!, _quoteMeta));
    } else if (isInserting) {
      context.missing(_quoteMeta);
    }
    if (data.containsKey('requested_date')) {
      context.handle(
          _requestedDateMeta,
          requestedDate.isAcceptableOrUnknown(
              data['requested_date']!, _requestedDateMeta));
    } else if (isInserting) {
      context.missing(_requestedDateMeta);
    }
    if (data.containsKey('rate_date')) {
      context.handle(_rateDateMeta,
          rateDate.isAcceptableOrUnknown(data['rate_date']!, _rateDateMeta));
    } else if (isInserting) {
      context.missing(_rateDateMeta);
    }
    if (data.containsKey('rate')) {
      context.handle(
          _rateMeta, rate.isAcceptableOrUnknown(data['rate']!, _rateMeta));
    } else if (isInserting) {
      context.missing(_rateMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta,
          fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {base, quote, requestedDate};
  @override
  CachedRate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedRate(
      base: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}base'])!,
      quote: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}quote'])!,
      requestedDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}requested_date'])!,
      rateDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}rate_date'])!,
      rate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rate'])!,
      fetchedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $CachedRatesTable createAlias(String alias) {
    return $CachedRatesTable(attachedDatabase, alias);
  }
}

class CachedRate extends DataClass implements Insertable<CachedRate> {
  final String base;
  final String quote;
  final String requestedDate;
  final String rateDate;
  final double rate;
  final DateTime fetchedAt;
  const CachedRate(
      {required this.base,
      required this.quote,
      required this.requestedDate,
      required this.rateDate,
      required this.rate,
      required this.fetchedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['base'] = Variable<String>(base);
    map['quote'] = Variable<String>(quote);
    map['requested_date'] = Variable<String>(requestedDate);
    map['rate_date'] = Variable<String>(rateDate);
    map['rate'] = Variable<double>(rate);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  CachedRatesCompanion toCompanion(bool nullToAbsent) {
    return CachedRatesCompanion(
      base: Value(base),
      quote: Value(quote),
      requestedDate: Value(requestedDate),
      rateDate: Value(rateDate),
      rate: Value(rate),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CachedRate.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedRate(
      base: serializer.fromJson<String>(json['base']),
      quote: serializer.fromJson<String>(json['quote']),
      requestedDate: serializer.fromJson<String>(json['requestedDate']),
      rateDate: serializer.fromJson<String>(json['rateDate']),
      rate: serializer.fromJson<double>(json['rate']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'base': serializer.toJson<String>(base),
      'quote': serializer.toJson<String>(quote),
      'requestedDate': serializer.toJson<String>(requestedDate),
      'rateDate': serializer.toJson<String>(rateDate),
      'rate': serializer.toJson<double>(rate),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CachedRate copyWith(
          {String? base,
          String? quote,
          String? requestedDate,
          String? rateDate,
          double? rate,
          DateTime? fetchedAt}) =>
      CachedRate(
        base: base ?? this.base,
        quote: quote ?? this.quote,
        requestedDate: requestedDate ?? this.requestedDate,
        rateDate: rateDate ?? this.rateDate,
        rate: rate ?? this.rate,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  CachedRate copyWithCompanion(CachedRatesCompanion data) {
    return CachedRate(
      base: data.base.present ? data.base.value : this.base,
      quote: data.quote.present ? data.quote.value : this.quote,
      requestedDate: data.requestedDate.present
          ? data.requestedDate.value
          : this.requestedDate,
      rateDate: data.rateDate.present ? data.rateDate.value : this.rateDate,
      rate: data.rate.present ? data.rate.value : this.rate,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedRate(')
          ..write('base: $base, ')
          ..write('quote: $quote, ')
          ..write('requestedDate: $requestedDate, ')
          ..write('rateDate: $rateDate, ')
          ..write('rate: $rate, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(base, quote, requestedDate, rateDate, rate, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedRate &&
          other.base == this.base &&
          other.quote == this.quote &&
          other.requestedDate == this.requestedDate &&
          other.rateDate == this.rateDate &&
          other.rate == this.rate &&
          other.fetchedAt == this.fetchedAt);
}

class CachedRatesCompanion extends UpdateCompanion<CachedRate> {
  final Value<String> base;
  final Value<String> quote;
  final Value<String> requestedDate;
  final Value<String> rateDate;
  final Value<double> rate;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CachedRatesCompanion({
    this.base = const Value.absent(),
    this.quote = const Value.absent(),
    this.requestedDate = const Value.absent(),
    this.rateDate = const Value.absent(),
    this.rate = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedRatesCompanion.insert({
    required String base,
    required String quote,
    required String requestedDate,
    required String rateDate,
    required double rate,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  })  : base = Value(base),
        quote = Value(quote),
        requestedDate = Value(requestedDate),
        rateDate = Value(rateDate),
        rate = Value(rate),
        fetchedAt = Value(fetchedAt);
  static Insertable<CachedRate> custom({
    Expression<String>? base,
    Expression<String>? quote,
    Expression<String>? requestedDate,
    Expression<String>? rateDate,
    Expression<double>? rate,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (base != null) 'base': base,
      if (quote != null) 'quote': quote,
      if (requestedDate != null) 'requested_date': requestedDate,
      if (rateDate != null) 'rate_date': rateDate,
      if (rate != null) 'rate': rate,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedRatesCompanion copyWith(
      {Value<String>? base,
      Value<String>? quote,
      Value<String>? requestedDate,
      Value<String>? rateDate,
      Value<double>? rate,
      Value<DateTime>? fetchedAt,
      Value<int>? rowid}) {
    return CachedRatesCompanion(
      base: base ?? this.base,
      quote: quote ?? this.quote,
      requestedDate: requestedDate ?? this.requestedDate,
      rateDate: rateDate ?? this.rateDate,
      rate: rate ?? this.rate,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (base.present) {
      map['base'] = Variable<String>(base.value);
    }
    if (quote.present) {
      map['quote'] = Variable<String>(quote.value);
    }
    if (requestedDate.present) {
      map['requested_date'] = Variable<String>(requestedDate.value);
    }
    if (rateDate.present) {
      map['rate_date'] = Variable<String>(rateDate.value);
    }
    if (rate.present) {
      map['rate'] = Variable<double>(rate.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedRatesCompanion(')
          ..write('base: $base, ')
          ..write('quote: $quote, ')
          ..write('requestedDate: $requestedDate, ')
          ..write('rateDate: $rateDate, ')
          ..write('rate: $rate, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedCurrenciesTable extends CachedCurrencies
    with TableInfo<$CachedCurrenciesTable, CachedCurrency> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedCurrenciesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
      'code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
      'symbol', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
      'start_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _fetchedAtMeta =
      const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
      'fetched_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [code, name, symbol, startDate, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_currencies';
  @override
  VerificationContext validateIntegrity(Insertable<CachedCurrency> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
          _codeMeta, code.isAcceptableOrUnknown(data['code']!, _codeMeta));
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('symbol')) {
      context.handle(_symbolMeta,
          symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta));
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta,
          fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  CachedCurrency map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedCurrency(
      code: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}code'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      symbol: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}symbol']),
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start_date']),
      fetchedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $CachedCurrenciesTable createAlias(String alias) {
    return $CachedCurrenciesTable(attachedDatabase, alias);
  }
}

class CachedCurrency extends DataClass implements Insertable<CachedCurrency> {
  final String code;
  final String name;
  final String? symbol;
  final String? startDate;
  final DateTime fetchedAt;
  const CachedCurrency(
      {required this.code,
      required this.name,
      this.symbol,
      this.startDate,
      required this.fetchedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || symbol != null) {
      map['symbol'] = Variable<String>(symbol);
    }
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<String>(startDate);
    }
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  CachedCurrenciesCompanion toCompanion(bool nullToAbsent) {
    return CachedCurrenciesCompanion(
      code: Value(code),
      name: Value(name),
      symbol:
          symbol == null && nullToAbsent ? const Value.absent() : Value(symbol),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CachedCurrency.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedCurrency(
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      symbol: serializer.fromJson<String?>(json['symbol']),
      startDate: serializer.fromJson<String?>(json['startDate']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'symbol': serializer.toJson<String?>(symbol),
      'startDate': serializer.toJson<String?>(startDate),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CachedCurrency copyWith(
          {String? code,
          String? name,
          Value<String?> symbol = const Value.absent(),
          Value<String?> startDate = const Value.absent(),
          DateTime? fetchedAt}) =>
      CachedCurrency(
        code: code ?? this.code,
        name: name ?? this.name,
        symbol: symbol.present ? symbol.value : this.symbol,
        startDate: startDate.present ? startDate.value : this.startDate,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  CachedCurrency copyWithCompanion(CachedCurrenciesCompanion data) {
    return CachedCurrency(
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedCurrency(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('symbol: $symbol, ')
          ..write('startDate: $startDate, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, name, symbol, startDate, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedCurrency &&
          other.code == this.code &&
          other.name == this.name &&
          other.symbol == this.symbol &&
          other.startDate == this.startDate &&
          other.fetchedAt == this.fetchedAt);
}

class CachedCurrenciesCompanion extends UpdateCompanion<CachedCurrency> {
  final Value<String> code;
  final Value<String> name;
  final Value<String?> symbol;
  final Value<String?> startDate;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CachedCurrenciesCompanion({
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.symbol = const Value.absent(),
    this.startDate = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedCurrenciesCompanion.insert({
    required String code,
    required String name,
    this.symbol = const Value.absent(),
    this.startDate = const Value.absent(),
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  })  : code = Value(code),
        name = Value(name),
        fetchedAt = Value(fetchedAt);
  static Insertable<CachedCurrency> custom({
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? symbol,
    Expression<String>? startDate,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (symbol != null) 'symbol': symbol,
      if (startDate != null) 'start_date': startDate,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedCurrenciesCompanion copyWith(
      {Value<String>? code,
      Value<String>? name,
      Value<String?>? symbol,
      Value<String?>? startDate,
      Value<DateTime>? fetchedAt,
      Value<int>? rowid}) {
    return CachedCurrenciesCompanion(
      code: code ?? this.code,
      name: name ?? this.name,
      symbol: symbol ?? this.symbol,
      startDate: startDate ?? this.startDate,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedCurrenciesCompanion(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('symbol: $symbol, ')
          ..write('startDate: $startDate, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedGoldPricesTable extends CachedGoldPrices
    with TableInfo<$CachedGoldPricesTable, CachedGoldPrice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedGoldPricesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pricePerGram24kMeta =
      const VerificationMeta('pricePerGram24k');
  @override
  late final GeneratedColumn<double> pricePerGram24k = GeneratedColumn<double>(
      'price_per_gram24k', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _providerUpdatedAtMeta =
      const VerificationMeta('providerUpdatedAt');
  @override
  late final GeneratedColumn<DateTime> providerUpdatedAt =
      GeneratedColumn<DateTime>('provider_updated_at', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _fetchedAtMeta =
      const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
      'fetched_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [currency, pricePerGram24k, providerUpdatedAt, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_gold_prices';
  @override
  VerificationContext validateIntegrity(Insertable<CachedGoldPrice> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('price_per_gram24k')) {
      context.handle(
          _pricePerGram24kMeta,
          pricePerGram24k.isAcceptableOrUnknown(
              data['price_per_gram24k']!, _pricePerGram24kMeta));
    } else if (isInserting) {
      context.missing(_pricePerGram24kMeta);
    }
    if (data.containsKey('provider_updated_at')) {
      context.handle(
          _providerUpdatedAtMeta,
          providerUpdatedAt.isAcceptableOrUnknown(
              data['provider_updated_at']!, _providerUpdatedAtMeta));
    } else if (isInserting) {
      context.missing(_providerUpdatedAtMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta,
          fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {currency};
  @override
  CachedGoldPrice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedGoldPrice(
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      pricePerGram24k: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}price_per_gram24k'])!,
      providerUpdatedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}provider_updated_at'])!,
      fetchedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $CachedGoldPricesTable createAlias(String alias) {
    return $CachedGoldPricesTable(attachedDatabase, alias);
  }
}

class CachedGoldPrice extends DataClass implements Insertable<CachedGoldPrice> {
  final String currency;
  final double pricePerGram24k;
  final DateTime providerUpdatedAt;
  final DateTime fetchedAt;
  const CachedGoldPrice(
      {required this.currency,
      required this.pricePerGram24k,
      required this.providerUpdatedAt,
      required this.fetchedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['currency'] = Variable<String>(currency);
    map['price_per_gram24k'] = Variable<double>(pricePerGram24k);
    map['provider_updated_at'] = Variable<DateTime>(providerUpdatedAt);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  CachedGoldPricesCompanion toCompanion(bool nullToAbsent) {
    return CachedGoldPricesCompanion(
      currency: Value(currency),
      pricePerGram24k: Value(pricePerGram24k),
      providerUpdatedAt: Value(providerUpdatedAt),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CachedGoldPrice.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedGoldPrice(
      currency: serializer.fromJson<String>(json['currency']),
      pricePerGram24k: serializer.fromJson<double>(json['pricePerGram24k']),
      providerUpdatedAt:
          serializer.fromJson<DateTime>(json['providerUpdatedAt']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'currency': serializer.toJson<String>(currency),
      'pricePerGram24k': serializer.toJson<double>(pricePerGram24k),
      'providerUpdatedAt': serializer.toJson<DateTime>(providerUpdatedAt),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CachedGoldPrice copyWith(
          {String? currency,
          double? pricePerGram24k,
          DateTime? providerUpdatedAt,
          DateTime? fetchedAt}) =>
      CachedGoldPrice(
        currency: currency ?? this.currency,
        pricePerGram24k: pricePerGram24k ?? this.pricePerGram24k,
        providerUpdatedAt: providerUpdatedAt ?? this.providerUpdatedAt,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  CachedGoldPrice copyWithCompanion(CachedGoldPricesCompanion data) {
    return CachedGoldPrice(
      currency: data.currency.present ? data.currency.value : this.currency,
      pricePerGram24k: data.pricePerGram24k.present
          ? data.pricePerGram24k.value
          : this.pricePerGram24k,
      providerUpdatedAt: data.providerUpdatedAt.present
          ? data.providerUpdatedAt.value
          : this.providerUpdatedAt,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedGoldPrice(')
          ..write('currency: $currency, ')
          ..write('pricePerGram24k: $pricePerGram24k, ')
          ..write('providerUpdatedAt: $providerUpdatedAt, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(currency, pricePerGram24k, providerUpdatedAt, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedGoldPrice &&
          other.currency == this.currency &&
          other.pricePerGram24k == this.pricePerGram24k &&
          other.providerUpdatedAt == this.providerUpdatedAt &&
          other.fetchedAt == this.fetchedAt);
}

class CachedGoldPricesCompanion extends UpdateCompanion<CachedGoldPrice> {
  final Value<String> currency;
  final Value<double> pricePerGram24k;
  final Value<DateTime> providerUpdatedAt;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CachedGoldPricesCompanion({
    this.currency = const Value.absent(),
    this.pricePerGram24k = const Value.absent(),
    this.providerUpdatedAt = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedGoldPricesCompanion.insert({
    required String currency,
    required double pricePerGram24k,
    required DateTime providerUpdatedAt,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  })  : currency = Value(currency),
        pricePerGram24k = Value(pricePerGram24k),
        providerUpdatedAt = Value(providerUpdatedAt),
        fetchedAt = Value(fetchedAt);
  static Insertable<CachedGoldPrice> custom({
    Expression<String>? currency,
    Expression<double>? pricePerGram24k,
    Expression<DateTime>? providerUpdatedAt,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (currency != null) 'currency': currency,
      if (pricePerGram24k != null) 'price_per_gram24k': pricePerGram24k,
      if (providerUpdatedAt != null) 'provider_updated_at': providerUpdatedAt,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedGoldPricesCompanion copyWith(
      {Value<String>? currency,
      Value<double>? pricePerGram24k,
      Value<DateTime>? providerUpdatedAt,
      Value<DateTime>? fetchedAt,
      Value<int>? rowid}) {
    return CachedGoldPricesCompanion(
      currency: currency ?? this.currency,
      pricePerGram24k: pricePerGram24k ?? this.pricePerGram24k,
      providerUpdatedAt: providerUpdatedAt ?? this.providerUpdatedAt,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (pricePerGram24k.present) {
      map['price_per_gram24k'] = Variable<double>(pricePerGram24k.value);
    }
    if (providerUpdatedAt.present) {
      map['provider_updated_at'] = Variable<DateTime>(providerUpdatedAt.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedGoldPricesCompanion(')
          ..write('currency: $currency, ')
          ..write('pricePerGram24k: $pricePerGram24k, ')
          ..write('providerUpdatedAt: $providerUpdatedAt, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PreferencesTable preferences = $PreferencesTable(this);
  late final $FavoritesTable favorites = $FavoritesTable(this);
  late final $SelectedTopicsTable selectedTopics = $SelectedTopicsTable(this);
  late final $CachedRatesTable cachedRates = $CachedRatesTable(this);
  late final $CachedCurrenciesTable cachedCurrencies =
      $CachedCurrenciesTable(this);
  late final $CachedGoldPricesTable cachedGoldPrices =
      $CachedGoldPricesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        preferences,
        favorites,
        selectedTopics,
        cachedRates,
        cachedCurrencies,
        cachedGoldPrices
      ];
}

typedef $$PreferencesTableCreateCompanionBuilder = PreferencesCompanion
    Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$PreferencesTableUpdateCompanionBuilder = PreferencesCompanion
    Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$PreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$PreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$PreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableAnnotationComposer({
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

class $$PreferencesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PreferencesTable,
    Preference,
    $$PreferencesTableFilterComposer,
    $$PreferencesTableOrderingComposer,
    $$PreferencesTableAnnotationComposer,
    $$PreferencesTableCreateCompanionBuilder,
    $$PreferencesTableUpdateCompanionBuilder,
    (Preference, BaseReferences<_$AppDatabase, $PreferencesTable, Preference>),
    Preference,
    PrefetchHooks Function()> {
  $$PreferencesTableTableManager(_$AppDatabase db, $PreferencesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PreferencesCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              PreferencesCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$PreferencesTable, Preference>(table),
                    BaseReferences<_$AppDatabase, $PreferencesTable,
                        Preference>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PreferencesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PreferencesTable,
    Preference,
    $$PreferencesTableFilterComposer,
    $$PreferencesTableOrderingComposer,
    $$PreferencesTableAnnotationComposer,
    $$PreferencesTableCreateCompanionBuilder,
    $$PreferencesTableUpdateCompanionBuilder,
    (Preference, BaseReferences<_$AppDatabase, $PreferencesTable, Preference>),
    Preference,
    PrefetchHooks Function()>;
typedef $$FavoritesTableCreateCompanionBuilder = FavoritesCompanion Function({
  required String toolKey,
  required int position,
  Value<int> rowid,
});
typedef $$FavoritesTableUpdateCompanionBuilder = FavoritesCompanion Function({
  Value<String> toolKey,
  Value<int> position,
  Value<int> rowid,
});

class $$FavoritesTableFilterComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get toolKey => $composableBuilder(
      column: $table.toolKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));
}

class $$FavoritesTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get toolKey => $composableBuilder(
      column: $table.toolKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));
}

class $$FavoritesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get toolKey =>
      $composableBuilder(column: $table.toolKey, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$FavoritesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FavoritesTable,
    Favorite,
    $$FavoritesTableFilterComposer,
    $$FavoritesTableOrderingComposer,
    $$FavoritesTableAnnotationComposer,
    $$FavoritesTableCreateCompanionBuilder,
    $$FavoritesTableUpdateCompanionBuilder,
    (Favorite, BaseReferences<_$AppDatabase, $FavoritesTable, Favorite>),
    Favorite,
    PrefetchHooks Function()> {
  $$FavoritesTableTableManager(_$AppDatabase db, $FavoritesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> toolKey = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FavoritesCompanion(
            toolKey: toolKey,
            position: position,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String toolKey,
            required int position,
            Value<int> rowid = const Value.absent(),
          }) =>
              FavoritesCompanion.insert(
            toolKey: toolKey,
            position: position,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$FavoritesTable, Favorite>(table),
                    BaseReferences<_$AppDatabase, $FavoritesTable, Favorite>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$FavoritesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FavoritesTable,
    Favorite,
    $$FavoritesTableFilterComposer,
    $$FavoritesTableOrderingComposer,
    $$FavoritesTableAnnotationComposer,
    $$FavoritesTableCreateCompanionBuilder,
    $$FavoritesTableUpdateCompanionBuilder,
    (Favorite, BaseReferences<_$AppDatabase, $FavoritesTable, Favorite>),
    Favorite,
    PrefetchHooks Function()>;
typedef $$SelectedTopicsTableCreateCompanionBuilder = SelectedTopicsCompanion
    Function({
  required String topic,
  Value<int> rowid,
});
typedef $$SelectedTopicsTableUpdateCompanionBuilder = SelectedTopicsCompanion
    Function({
  Value<String> topic,
  Value<int> rowid,
});

class $$SelectedTopicsTableFilterComposer
    extends Composer<_$AppDatabase, $SelectedTopicsTable> {
  $$SelectedTopicsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get topic => $composableBuilder(
      column: $table.topic, builder: (column) => ColumnFilters(column));
}

class $$SelectedTopicsTableOrderingComposer
    extends Composer<_$AppDatabase, $SelectedTopicsTable> {
  $$SelectedTopicsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get topic => $composableBuilder(
      column: $table.topic, builder: (column) => ColumnOrderings(column));
}

class $$SelectedTopicsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SelectedTopicsTable> {
  $$SelectedTopicsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get topic =>
      $composableBuilder(column: $table.topic, builder: (column) => column);
}

class $$SelectedTopicsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SelectedTopicsTable,
    SelectedTopic,
    $$SelectedTopicsTableFilterComposer,
    $$SelectedTopicsTableOrderingComposer,
    $$SelectedTopicsTableAnnotationComposer,
    $$SelectedTopicsTableCreateCompanionBuilder,
    $$SelectedTopicsTableUpdateCompanionBuilder,
    (
      SelectedTopic,
      BaseReferences<_$AppDatabase, $SelectedTopicsTable, SelectedTopic>
    ),
    SelectedTopic,
    PrefetchHooks Function()> {
  $$SelectedTopicsTableTableManager(
      _$AppDatabase db, $SelectedTopicsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SelectedTopicsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SelectedTopicsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SelectedTopicsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> topic = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SelectedTopicsCompanion(
            topic: topic,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String topic,
            Value<int> rowid = const Value.absent(),
          }) =>
              SelectedTopicsCompanion.insert(
            topic: topic,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SelectedTopicsTable, SelectedTopic>(table),
                    BaseReferences<_$AppDatabase, $SelectedTopicsTable,
                        SelectedTopic>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SelectedTopicsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SelectedTopicsTable,
    SelectedTopic,
    $$SelectedTopicsTableFilterComposer,
    $$SelectedTopicsTableOrderingComposer,
    $$SelectedTopicsTableAnnotationComposer,
    $$SelectedTopicsTableCreateCompanionBuilder,
    $$SelectedTopicsTableUpdateCompanionBuilder,
    (
      SelectedTopic,
      BaseReferences<_$AppDatabase, $SelectedTopicsTable, SelectedTopic>
    ),
    SelectedTopic,
    PrefetchHooks Function()>;
typedef $$CachedRatesTableCreateCompanionBuilder = CachedRatesCompanion
    Function({
  required String base,
  required String quote,
  required String requestedDate,
  required String rateDate,
  required double rate,
  required DateTime fetchedAt,
  Value<int> rowid,
});
typedef $$CachedRatesTableUpdateCompanionBuilder = CachedRatesCompanion
    Function({
  Value<String> base,
  Value<String> quote,
  Value<String> requestedDate,
  Value<String> rateDate,
  Value<double> rate,
  Value<DateTime> fetchedAt,
  Value<int> rowid,
});

class $$CachedRatesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedRatesTable> {
  $$CachedRatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get base => $composableBuilder(
      column: $table.base, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get quote => $composableBuilder(
      column: $table.quote, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get requestedDate => $composableBuilder(
      column: $table.requestedDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rateDate => $composableBuilder(
      column: $table.rateDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$CachedRatesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedRatesTable> {
  $$CachedRatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get base => $composableBuilder(
      column: $table.base, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get quote => $composableBuilder(
      column: $table.quote, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get requestedDate => $composableBuilder(
      column: $table.requestedDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rateDate => $composableBuilder(
      column: $table.rateDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$CachedRatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedRatesTable> {
  $$CachedRatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get base =>
      $composableBuilder(column: $table.base, builder: (column) => column);

  GeneratedColumn<String> get quote =>
      $composableBuilder(column: $table.quote, builder: (column) => column);

  GeneratedColumn<String> get requestedDate => $composableBuilder(
      column: $table.requestedDate, builder: (column) => column);

  GeneratedColumn<String> get rateDate =>
      $composableBuilder(column: $table.rateDate, builder: (column) => column);

  GeneratedColumn<double> get rate =>
      $composableBuilder(column: $table.rate, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CachedRatesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CachedRatesTable,
    CachedRate,
    $$CachedRatesTableFilterComposer,
    $$CachedRatesTableOrderingComposer,
    $$CachedRatesTableAnnotationComposer,
    $$CachedRatesTableCreateCompanionBuilder,
    $$CachedRatesTableUpdateCompanionBuilder,
    (CachedRate, BaseReferences<_$AppDatabase, $CachedRatesTable, CachedRate>),
    CachedRate,
    PrefetchHooks Function()> {
  $$CachedRatesTableTableManager(_$AppDatabase db, $CachedRatesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedRatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedRatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedRatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> base = const Value.absent(),
            Value<String> quote = const Value.absent(),
            Value<String> requestedDate = const Value.absent(),
            Value<String> rateDate = const Value.absent(),
            Value<double> rate = const Value.absent(),
            Value<DateTime> fetchedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedRatesCompanion(
            base: base,
            quote: quote,
            requestedDate: requestedDate,
            rateDate: rateDate,
            rate: rate,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String base,
            required String quote,
            required String requestedDate,
            required String rateDate,
            required double rate,
            required DateTime fetchedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedRatesCompanion.insert(
            base: base,
            quote: quote,
            requestedDate: requestedDate,
            rateDate: rateDate,
            rate: rate,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CachedRatesTable, CachedRate>(table),
                    BaseReferences<_$AppDatabase, $CachedRatesTable,
                        CachedRate>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachedRatesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CachedRatesTable,
    CachedRate,
    $$CachedRatesTableFilterComposer,
    $$CachedRatesTableOrderingComposer,
    $$CachedRatesTableAnnotationComposer,
    $$CachedRatesTableCreateCompanionBuilder,
    $$CachedRatesTableUpdateCompanionBuilder,
    (CachedRate, BaseReferences<_$AppDatabase, $CachedRatesTable, CachedRate>),
    CachedRate,
    PrefetchHooks Function()>;
typedef $$CachedCurrenciesTableCreateCompanionBuilder
    = CachedCurrenciesCompanion Function({
  required String code,
  required String name,
  Value<String?> symbol,
  Value<String?> startDate,
  required DateTime fetchedAt,
  Value<int> rowid,
});
typedef $$CachedCurrenciesTableUpdateCompanionBuilder
    = CachedCurrenciesCompanion Function({
  Value<String> code,
  Value<String> name,
  Value<String?> symbol,
  Value<String?> startDate,
  Value<DateTime> fetchedAt,
  Value<int> rowid,
});

class $$CachedCurrenciesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedCurrenciesTable> {
  $$CachedCurrenciesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get symbol => $composableBuilder(
      column: $table.symbol, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$CachedCurrenciesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedCurrenciesTable> {
  $$CachedCurrenciesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get symbol => $composableBuilder(
      column: $table.symbol, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$CachedCurrenciesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedCurrenciesTable> {
  $$CachedCurrenciesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CachedCurrenciesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CachedCurrenciesTable,
    CachedCurrency,
    $$CachedCurrenciesTableFilterComposer,
    $$CachedCurrenciesTableOrderingComposer,
    $$CachedCurrenciesTableAnnotationComposer,
    $$CachedCurrenciesTableCreateCompanionBuilder,
    $$CachedCurrenciesTableUpdateCompanionBuilder,
    (
      CachedCurrency,
      BaseReferences<_$AppDatabase, $CachedCurrenciesTable, CachedCurrency>
    ),
    CachedCurrency,
    PrefetchHooks Function()> {
  $$CachedCurrenciesTableTableManager(
      _$AppDatabase db, $CachedCurrenciesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedCurrenciesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedCurrenciesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedCurrenciesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> code = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> symbol = const Value.absent(),
            Value<String?> startDate = const Value.absent(),
            Value<DateTime> fetchedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedCurrenciesCompanion(
            code: code,
            name: name,
            symbol: symbol,
            startDate: startDate,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String code,
            required String name,
            Value<String?> symbol = const Value.absent(),
            Value<String?> startDate = const Value.absent(),
            required DateTime fetchedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedCurrenciesCompanion.insert(
            code: code,
            name: name,
            symbol: symbol,
            startDate: startDate,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CachedCurrenciesTable, CachedCurrency>(table),
                    BaseReferences<_$AppDatabase, $CachedCurrenciesTable,
                        CachedCurrency>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachedCurrenciesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CachedCurrenciesTable,
    CachedCurrency,
    $$CachedCurrenciesTableFilterComposer,
    $$CachedCurrenciesTableOrderingComposer,
    $$CachedCurrenciesTableAnnotationComposer,
    $$CachedCurrenciesTableCreateCompanionBuilder,
    $$CachedCurrenciesTableUpdateCompanionBuilder,
    (
      CachedCurrency,
      BaseReferences<_$AppDatabase, $CachedCurrenciesTable, CachedCurrency>
    ),
    CachedCurrency,
    PrefetchHooks Function()>;
typedef $$CachedGoldPricesTableCreateCompanionBuilder
    = CachedGoldPricesCompanion Function({
  required String currency,
  required double pricePerGram24k,
  required DateTime providerUpdatedAt,
  required DateTime fetchedAt,
  Value<int> rowid,
});
typedef $$CachedGoldPricesTableUpdateCompanionBuilder
    = CachedGoldPricesCompanion Function({
  Value<String> currency,
  Value<double> pricePerGram24k,
  Value<DateTime> providerUpdatedAt,
  Value<DateTime> fetchedAt,
  Value<int> rowid,
});

class $$CachedGoldPricesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedGoldPricesTable> {
  $$CachedGoldPricesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get pricePerGram24k => $composableBuilder(
      column: $table.pricePerGram24k,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get providerUpdatedAt => $composableBuilder(
      column: $table.providerUpdatedAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$CachedGoldPricesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedGoldPricesTable> {
  $$CachedGoldPricesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get pricePerGram24k => $composableBuilder(
      column: $table.pricePerGram24k,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get providerUpdatedAt => $composableBuilder(
      column: $table.providerUpdatedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$CachedGoldPricesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedGoldPricesTable> {
  $$CachedGoldPricesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<double> get pricePerGram24k => $composableBuilder(
      column: $table.pricePerGram24k, builder: (column) => column);

  GeneratedColumn<DateTime> get providerUpdatedAt => $composableBuilder(
      column: $table.providerUpdatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CachedGoldPricesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CachedGoldPricesTable,
    CachedGoldPrice,
    $$CachedGoldPricesTableFilterComposer,
    $$CachedGoldPricesTableOrderingComposer,
    $$CachedGoldPricesTableAnnotationComposer,
    $$CachedGoldPricesTableCreateCompanionBuilder,
    $$CachedGoldPricesTableUpdateCompanionBuilder,
    (
      CachedGoldPrice,
      BaseReferences<_$AppDatabase, $CachedGoldPricesTable, CachedGoldPrice>
    ),
    CachedGoldPrice,
    PrefetchHooks Function()> {
  $$CachedGoldPricesTableTableManager(
      _$AppDatabase db, $CachedGoldPricesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedGoldPricesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedGoldPricesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedGoldPricesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> currency = const Value.absent(),
            Value<double> pricePerGram24k = const Value.absent(),
            Value<DateTime> providerUpdatedAt = const Value.absent(),
            Value<DateTime> fetchedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedGoldPricesCompanion(
            currency: currency,
            pricePerGram24k: pricePerGram24k,
            providerUpdatedAt: providerUpdatedAt,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String currency,
            required double pricePerGram24k,
            required DateTime providerUpdatedAt,
            required DateTime fetchedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedGoldPricesCompanion.insert(
            currency: currency,
            pricePerGram24k: pricePerGram24k,
            providerUpdatedAt: providerUpdatedAt,
            fetchedAt: fetchedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CachedGoldPricesTable, CachedGoldPrice>(table),
                    BaseReferences<_$AppDatabase, $CachedGoldPricesTable,
                        CachedGoldPrice>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachedGoldPricesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CachedGoldPricesTable,
    CachedGoldPrice,
    $$CachedGoldPricesTableFilterComposer,
    $$CachedGoldPricesTableOrderingComposer,
    $$CachedGoldPricesTableAnnotationComposer,
    $$CachedGoldPricesTableCreateCompanionBuilder,
    $$CachedGoldPricesTableUpdateCompanionBuilder,
    (
      CachedGoldPrice,
      BaseReferences<_$AppDatabase, $CachedGoldPricesTable, CachedGoldPrice>
    ),
    CachedGoldPrice,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PreferencesTableTableManager get preferences =>
      $$PreferencesTableTableManager(_db, _db.preferences);
  $$FavoritesTableTableManager get favorites =>
      $$FavoritesTableTableManager(_db, _db.favorites);
  $$SelectedTopicsTableTableManager get selectedTopics =>
      $$SelectedTopicsTableTableManager(_db, _db.selectedTopics);
  $$CachedRatesTableTableManager get cachedRates =>
      $$CachedRatesTableTableManager(_db, _db.cachedRates);
  $$CachedCurrenciesTableTableManager get cachedCurrencies =>
      $$CachedCurrenciesTableTableManager(_db, _db.cachedCurrencies);
  $$CachedGoldPricesTableTableManager get cachedGoldPrices =>
      $$CachedGoldPricesTableTableManager(_db, _db.cachedGoldPrices);
}
