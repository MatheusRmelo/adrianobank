// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, TransactionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _searchTextMeta = const VerificationMeta(
    'searchText',
  );
  @override
  late final GeneratedColumn<String> searchText = GeneratedColumn<String>(
    'search_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountCentsMeta = const VerificationMeta(
    'amountCents',
  );
  @override
  late final GeneratedColumn<int> amountCents = GeneratedColumn<int>(
    'amount_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _counterpartyMeta = const VerificationMeta(
    'counterparty',
  );
  @override
  late final GeneratedColumn<String> counterparty = GeneratedColumn<String>(
    'counterparty',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<String> assetId = GeneratedColumn<String>(
    'asset_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<String> quantity = GeneratedColumn<String>(
    'quantity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitPriceCentsMeta = const VerificationMeta(
    'unitPriceCents',
  );
  @override
  late final GeneratedColumn<int> unitPriceCents = GeneratedColumn<int>(
    'unit_price_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    description,
    searchText,
    amountCents,
    type,
    status,
    occurredAt,
    category,
    method,
    counterparty,
    assetId,
    quantity,
    unitPriceCents,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('search_text')) {
      context.handle(
        _searchTextMeta,
        searchText.isAcceptableOrUnknown(data['search_text']!, _searchTextMeta),
      );
    } else if (isInserting) {
      context.missing(_searchTextMeta);
    }
    if (data.containsKey('amount_cents')) {
      context.handle(
        _amountCentsMeta,
        amountCents.isAcceptableOrUnknown(
          data['amount_cents']!,
          _amountCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountCentsMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('counterparty')) {
      context.handle(
        _counterpartyMeta,
        counterparty.isAcceptableOrUnknown(
          data['counterparty']!,
          _counterpartyMeta,
        ),
      );
    }
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('unit_price_cents')) {
      context.handle(
        _unitPriceCentsMeta,
        unitPriceCents.isAcceptableOrUnknown(
          data['unit_price_cents']!,
          _unitPriceCentsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      searchText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_text'],
      )!,
      amountCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_cents'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      counterparty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counterparty'],
      ),
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity'],
      ),
      unitPriceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_price_cents'],
      ),
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class TransactionRow extends DataClass implements Insertable<TransactionRow> {
  final String id;
  final String description;

  /// Descrição sem acentos e em minúsculas.
  final String searchText;
  final int amountCents;
  final String type;
  final String status;

  /// Milissegundos Unix, UTC.
  final int occurredAt;
  final String category;
  final String method;
  final String? counterparty;
  final String? assetId;
  final String? quantity;
  final int? unitPriceCents;
  const TransactionRow({
    required this.id,
    required this.description,
    required this.searchText,
    required this.amountCents,
    required this.type,
    required this.status,
    required this.occurredAt,
    required this.category,
    required this.method,
    this.counterparty,
    this.assetId,
    this.quantity,
    this.unitPriceCents,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['description'] = Variable<String>(description);
    map['search_text'] = Variable<String>(searchText);
    map['amount_cents'] = Variable<int>(amountCents);
    map['type'] = Variable<String>(type);
    map['status'] = Variable<String>(status);
    map['occurred_at'] = Variable<int>(occurredAt);
    map['category'] = Variable<String>(category);
    map['method'] = Variable<String>(method);
    if (!nullToAbsent || counterparty != null) {
      map['counterparty'] = Variable<String>(counterparty);
    }
    if (!nullToAbsent || assetId != null) {
      map['asset_id'] = Variable<String>(assetId);
    }
    if (!nullToAbsent || quantity != null) {
      map['quantity'] = Variable<String>(quantity);
    }
    if (!nullToAbsent || unitPriceCents != null) {
      map['unit_price_cents'] = Variable<int>(unitPriceCents);
    }
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      description: Value(description),
      searchText: Value(searchText),
      amountCents: Value(amountCents),
      type: Value(type),
      status: Value(status),
      occurredAt: Value(occurredAt),
      category: Value(category),
      method: Value(method),
      counterparty: counterparty == null && nullToAbsent
          ? const Value.absent()
          : Value(counterparty),
      assetId: assetId == null && nullToAbsent
          ? const Value.absent()
          : Value(assetId),
      quantity: quantity == null && nullToAbsent
          ? const Value.absent()
          : Value(quantity),
      unitPriceCents: unitPriceCents == null && nullToAbsent
          ? const Value.absent()
          : Value(unitPriceCents),
    );
  }

  factory TransactionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionRow(
      id: serializer.fromJson<String>(json['id']),
      description: serializer.fromJson<String>(json['description']),
      searchText: serializer.fromJson<String>(json['searchText']),
      amountCents: serializer.fromJson<int>(json['amountCents']),
      type: serializer.fromJson<String>(json['type']),
      status: serializer.fromJson<String>(json['status']),
      occurredAt: serializer.fromJson<int>(json['occurredAt']),
      category: serializer.fromJson<String>(json['category']),
      method: serializer.fromJson<String>(json['method']),
      counterparty: serializer.fromJson<String?>(json['counterparty']),
      assetId: serializer.fromJson<String?>(json['assetId']),
      quantity: serializer.fromJson<String?>(json['quantity']),
      unitPriceCents: serializer.fromJson<int?>(json['unitPriceCents']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'description': serializer.toJson<String>(description),
      'searchText': serializer.toJson<String>(searchText),
      'amountCents': serializer.toJson<int>(amountCents),
      'type': serializer.toJson<String>(type),
      'status': serializer.toJson<String>(status),
      'occurredAt': serializer.toJson<int>(occurredAt),
      'category': serializer.toJson<String>(category),
      'method': serializer.toJson<String>(method),
      'counterparty': serializer.toJson<String?>(counterparty),
      'assetId': serializer.toJson<String?>(assetId),
      'quantity': serializer.toJson<String?>(quantity),
      'unitPriceCents': serializer.toJson<int?>(unitPriceCents),
    };
  }

  TransactionRow copyWith({
    String? id,
    String? description,
    String? searchText,
    int? amountCents,
    String? type,
    String? status,
    int? occurredAt,
    String? category,
    String? method,
    Value<String?> counterparty = const Value.absent(),
    Value<String?> assetId = const Value.absent(),
    Value<String?> quantity = const Value.absent(),
    Value<int?> unitPriceCents = const Value.absent(),
  }) => TransactionRow(
    id: id ?? this.id,
    description: description ?? this.description,
    searchText: searchText ?? this.searchText,
    amountCents: amountCents ?? this.amountCents,
    type: type ?? this.type,
    status: status ?? this.status,
    occurredAt: occurredAt ?? this.occurredAt,
    category: category ?? this.category,
    method: method ?? this.method,
    counterparty: counterparty.present ? counterparty.value : this.counterparty,
    assetId: assetId.present ? assetId.value : this.assetId,
    quantity: quantity.present ? quantity.value : this.quantity,
    unitPriceCents: unitPriceCents.present
        ? unitPriceCents.value
        : this.unitPriceCents,
  );
  TransactionRow copyWithCompanion(TransactionsCompanion data) {
    return TransactionRow(
      id: data.id.present ? data.id.value : this.id,
      description: data.description.present
          ? data.description.value
          : this.description,
      searchText: data.searchText.present
          ? data.searchText.value
          : this.searchText,
      amountCents: data.amountCents.present
          ? data.amountCents.value
          : this.amountCents,
      type: data.type.present ? data.type.value : this.type,
      status: data.status.present ? data.status.value : this.status,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      category: data.category.present ? data.category.value : this.category,
      method: data.method.present ? data.method.value : this.method,
      counterparty: data.counterparty.present
          ? data.counterparty.value
          : this.counterparty,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitPriceCents: data.unitPriceCents.present
          ? data.unitPriceCents.value
          : this.unitPriceCents,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionRow(')
          ..write('id: $id, ')
          ..write('description: $description, ')
          ..write('searchText: $searchText, ')
          ..write('amountCents: $amountCents, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('category: $category, ')
          ..write('method: $method, ')
          ..write('counterparty: $counterparty, ')
          ..write('assetId: $assetId, ')
          ..write('quantity: $quantity, ')
          ..write('unitPriceCents: $unitPriceCents')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    description,
    searchText,
    amountCents,
    type,
    status,
    occurredAt,
    category,
    method,
    counterparty,
    assetId,
    quantity,
    unitPriceCents,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionRow &&
          other.id == this.id &&
          other.description == this.description &&
          other.searchText == this.searchText &&
          other.amountCents == this.amountCents &&
          other.type == this.type &&
          other.status == this.status &&
          other.occurredAt == this.occurredAt &&
          other.category == this.category &&
          other.method == this.method &&
          other.counterparty == this.counterparty &&
          other.assetId == this.assetId &&
          other.quantity == this.quantity &&
          other.unitPriceCents == this.unitPriceCents);
}

class TransactionsCompanion extends UpdateCompanion<TransactionRow> {
  final Value<String> id;
  final Value<String> description;
  final Value<String> searchText;
  final Value<int> amountCents;
  final Value<String> type;
  final Value<String> status;
  final Value<int> occurredAt;
  final Value<String> category;
  final Value<String> method;
  final Value<String?> counterparty;
  final Value<String?> assetId;
  final Value<String?> quantity;
  final Value<int?> unitPriceCents;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.description = const Value.absent(),
    this.searchText = const Value.absent(),
    this.amountCents = const Value.absent(),
    this.type = const Value.absent(),
    this.status = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.category = const Value.absent(),
    this.method = const Value.absent(),
    this.counterparty = const Value.absent(),
    this.assetId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPriceCents = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String id,
    required String description,
    required String searchText,
    required int amountCents,
    required String type,
    required String status,
    required int occurredAt,
    required String category,
    required String method,
    this.counterparty = const Value.absent(),
    this.assetId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPriceCents = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       description = Value(description),
       searchText = Value(searchText),
       amountCents = Value(amountCents),
       type = Value(type),
       status = Value(status),
       occurredAt = Value(occurredAt),
       category = Value(category),
       method = Value(method);
  static Insertable<TransactionRow> custom({
    Expression<String>? id,
    Expression<String>? description,
    Expression<String>? searchText,
    Expression<int>? amountCents,
    Expression<String>? type,
    Expression<String>? status,
    Expression<int>? occurredAt,
    Expression<String>? category,
    Expression<String>? method,
    Expression<String>? counterparty,
    Expression<String>? assetId,
    Expression<String>? quantity,
    Expression<int>? unitPriceCents,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (description != null) 'description': description,
      if (searchText != null) 'search_text': searchText,
      if (amountCents != null) 'amount_cents': amountCents,
      if (type != null) 'type': type,
      if (status != null) 'status': status,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (category != null) 'category': category,
      if (method != null) 'method': method,
      if (counterparty != null) 'counterparty': counterparty,
      if (assetId != null) 'asset_id': assetId,
      if (quantity != null) 'quantity': quantity,
      if (unitPriceCents != null) 'unit_price_cents': unitPriceCents,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith({
    Value<String>? id,
    Value<String>? description,
    Value<String>? searchText,
    Value<int>? amountCents,
    Value<String>? type,
    Value<String>? status,
    Value<int>? occurredAt,
    Value<String>? category,
    Value<String>? method,
    Value<String?>? counterparty,
    Value<String?>? assetId,
    Value<String?>? quantity,
    Value<int?>? unitPriceCents,
    Value<int>? rowid,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      description: description ?? this.description,
      searchText: searchText ?? this.searchText,
      amountCents: amountCents ?? this.amountCents,
      type: type ?? this.type,
      status: status ?? this.status,
      occurredAt: occurredAt ?? this.occurredAt,
      category: category ?? this.category,
      method: method ?? this.method,
      counterparty: counterparty ?? this.counterparty,
      assetId: assetId ?? this.assetId,
      quantity: quantity ?? this.quantity,
      unitPriceCents: unitPriceCents ?? this.unitPriceCents,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (searchText.present) {
      map['search_text'] = Variable<String>(searchText.value);
    }
    if (amountCents.present) {
      map['amount_cents'] = Variable<int>(amountCents.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (counterparty.present) {
      map['counterparty'] = Variable<String>(counterparty.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<String>(quantity.value);
    }
    if (unitPriceCents.present) {
      map['unit_price_cents'] = Variable<int>(unitPriceCents.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('description: $description, ')
          ..write('searchText: $searchText, ')
          ..write('amountCents: $amountCents, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('category: $category, ')
          ..write('method: $method, ')
          ..write('counterparty: $counterparty, ')
          ..write('assetId: $assetId, ')
          ..write('quantity: $quantity, ')
          ..write('unitPriceCents: $unitPriceCents, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LedgerMetasTable extends LedgerMetas
    with TableInfo<$LedgerMetasTable, LedgerMetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerMetasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openingCentsMeta = const VerificationMeta(
    'openingCents',
  );
  @override
  late final GeneratedColumn<int> openingCents = GeneratedColumn<int>(
    'opening_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<int> syncedAt = GeneratedColumn<int>(
    'synced_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inconsistentItemsMeta = const VerificationMeta(
    'inconsistentItems',
  );
  @override
  late final GeneratedColumn<int> inconsistentItems = GeneratedColumn<int>(
    'inconsistent_items',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    openingCents,
    syncedAt,
    inconsistentItems,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_metas';
  @override
  VerificationContext validateIntegrity(
    Insertable<LedgerMetaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('opening_cents')) {
      context.handle(
        _openingCentsMeta,
        openingCents.isAcceptableOrUnknown(
          data['opening_cents']!,
          _openingCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_openingCentsMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_syncedAtMeta);
    }
    if (data.containsKey('inconsistent_items')) {
      context.handle(
        _inconsistentItemsMeta,
        inconsistentItems.isAcceptableOrUnknown(
          data['inconsistent_items']!,
          _inconsistentItemsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inconsistentItemsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LedgerMetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerMetaRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      openingCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening_cents'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_at'],
      )!,
      inconsistentItems: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}inconsistent_items'],
      )!,
    );
  }

  @override
  $LedgerMetasTable createAlias(String alias) {
    return $LedgerMetasTable(attachedDatabase, alias);
  }
}

class LedgerMetaRow extends DataClass implements Insertable<LedgerMetaRow> {
  final int id;
  final int openingCents;
  final int syncedAt;
  final int inconsistentItems;
  const LedgerMetaRow({
    required this.id,
    required this.openingCents,
    required this.syncedAt,
    required this.inconsistentItems,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['opening_cents'] = Variable<int>(openingCents);
    map['synced_at'] = Variable<int>(syncedAt);
    map['inconsistent_items'] = Variable<int>(inconsistentItems);
    return map;
  }

  LedgerMetasCompanion toCompanion(bool nullToAbsent) {
    return LedgerMetasCompanion(
      id: Value(id),
      openingCents: Value(openingCents),
      syncedAt: Value(syncedAt),
      inconsistentItems: Value(inconsistentItems),
    );
  }

  factory LedgerMetaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerMetaRow(
      id: serializer.fromJson<int>(json['id']),
      openingCents: serializer.fromJson<int>(json['openingCents']),
      syncedAt: serializer.fromJson<int>(json['syncedAt']),
      inconsistentItems: serializer.fromJson<int>(json['inconsistentItems']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'openingCents': serializer.toJson<int>(openingCents),
      'syncedAt': serializer.toJson<int>(syncedAt),
      'inconsistentItems': serializer.toJson<int>(inconsistentItems),
    };
  }

  LedgerMetaRow copyWith({
    int? id,
    int? openingCents,
    int? syncedAt,
    int? inconsistentItems,
  }) => LedgerMetaRow(
    id: id ?? this.id,
    openingCents: openingCents ?? this.openingCents,
    syncedAt: syncedAt ?? this.syncedAt,
    inconsistentItems: inconsistentItems ?? this.inconsistentItems,
  );
  LedgerMetaRow copyWithCompanion(LedgerMetasCompanion data) {
    return LedgerMetaRow(
      id: data.id.present ? data.id.value : this.id,
      openingCents: data.openingCents.present
          ? data.openingCents.value
          : this.openingCents,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      inconsistentItems: data.inconsistentItems.present
          ? data.inconsistentItems.value
          : this.inconsistentItems,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerMetaRow(')
          ..write('id: $id, ')
          ..write('openingCents: $openingCents, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('inconsistentItems: $inconsistentItems')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, openingCents, syncedAt, inconsistentItems);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerMetaRow &&
          other.id == this.id &&
          other.openingCents == this.openingCents &&
          other.syncedAt == this.syncedAt &&
          other.inconsistentItems == this.inconsistentItems);
}

class LedgerMetasCompanion extends UpdateCompanion<LedgerMetaRow> {
  final Value<int> id;
  final Value<int> openingCents;
  final Value<int> syncedAt;
  final Value<int> inconsistentItems;
  const LedgerMetasCompanion({
    this.id = const Value.absent(),
    this.openingCents = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.inconsistentItems = const Value.absent(),
  });
  LedgerMetasCompanion.insert({
    this.id = const Value.absent(),
    required int openingCents,
    required int syncedAt,
    required int inconsistentItems,
  }) : openingCents = Value(openingCents),
       syncedAt = Value(syncedAt),
       inconsistentItems = Value(inconsistentItems);
  static Insertable<LedgerMetaRow> custom({
    Expression<int>? id,
    Expression<int>? openingCents,
    Expression<int>? syncedAt,
    Expression<int>? inconsistentItems,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (openingCents != null) 'opening_cents': openingCents,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (inconsistentItems != null) 'inconsistent_items': inconsistentItems,
    });
  }

  LedgerMetasCompanion copyWith({
    Value<int>? id,
    Value<int>? openingCents,
    Value<int>? syncedAt,
    Value<int>? inconsistentItems,
  }) {
    return LedgerMetasCompanion(
      id: id ?? this.id,
      openingCents: openingCents ?? this.openingCents,
      syncedAt: syncedAt ?? this.syncedAt,
      inconsistentItems: inconsistentItems ?? this.inconsistentItems,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (openingCents.present) {
      map['opening_cents'] = Variable<int>(openingCents.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<int>(syncedAt.value);
    }
    if (inconsistentItems.present) {
      map['inconsistent_items'] = Variable<int>(inconsistentItems.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerMetasCompanion(')
          ..write('id: $id, ')
          ..write('openingCents: $openingCents, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('inconsistentItems: $inconsistentItems')
          ..write(')'))
        .toString();
  }
}

class $PositionsTable extends Positions
    with TableInfo<$PositionsTable, PositionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PositionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<String> assetId = GeneratedColumn<String>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<String> quantity = GeneratedColumn<String>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [assetId, quantity];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'positions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PositionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {assetId};
  @override
  PositionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PositionRow(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity'],
      )!,
    );
  }

  @override
  $PositionsTable createAlias(String alias) {
    return $PositionsTable(attachedDatabase, alias);
  }
}

class PositionRow extends DataClass implements Insertable<PositionRow> {
  final String assetId;
  final String quantity;
  const PositionRow({required this.assetId, required this.quantity});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<String>(assetId);
    map['quantity'] = Variable<String>(quantity);
    return map;
  }

  PositionsCompanion toCompanion(bool nullToAbsent) {
    return PositionsCompanion(
      assetId: Value(assetId),
      quantity: Value(quantity),
    );
  }

  factory PositionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PositionRow(
      assetId: serializer.fromJson<String>(json['assetId']),
      quantity: serializer.fromJson<String>(json['quantity']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'assetId': serializer.toJson<String>(assetId),
      'quantity': serializer.toJson<String>(quantity),
    };
  }

  PositionRow copyWith({String? assetId, String? quantity}) => PositionRow(
    assetId: assetId ?? this.assetId,
    quantity: quantity ?? this.quantity,
  );
  PositionRow copyWithCompanion(PositionsCompanion data) {
    return PositionRow(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PositionRow(')
          ..write('assetId: $assetId, ')
          ..write('quantity: $quantity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(assetId, quantity);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PositionRow &&
          other.assetId == this.assetId &&
          other.quantity == this.quantity);
}

class PositionsCompanion extends UpdateCompanion<PositionRow> {
  final Value<String> assetId;
  final Value<String> quantity;
  final Value<int> rowid;
  const PositionsCompanion({
    this.assetId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PositionsCompanion.insert({
    required String assetId,
    required String quantity,
    this.rowid = const Value.absent(),
  }) : assetId = Value(assetId),
       quantity = Value(quantity);
  static Insertable<PositionRow> custom({
    Expression<String>? assetId,
    Expression<String>? quantity,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (assetId != null) 'asset_id': assetId,
      if (quantity != null) 'quantity': quantity,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PositionsCompanion copyWith({
    Value<String>? assetId,
    Value<String>? quantity,
    Value<int>? rowid,
  }) {
    return PositionsCompanion(
      assetId: assetId ?? this.assetId,
      quantity: quantity ?? this.quantity,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<String>(quantity.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PositionsCompanion(')
          ..write('assetId: $assetId, ')
          ..write('quantity: $quantity, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MarketCachesTable extends MarketCaches
    with TableInfo<$MarketCachesTable, MarketCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MarketCachesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, payload, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'market_caches';
  @override
  VerificationContext validateIntegrity(
    Insertable<MarketCacheRow> instance, {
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
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  MarketCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MarketCacheRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $MarketCachesTable createAlias(String alias) {
    return $MarketCachesTable(attachedDatabase, alias);
  }
}

class MarketCacheRow extends DataClass implements Insertable<MarketCacheRow> {
  final String key;
  final String payload;
  final int fetchedAt;
  const MarketCacheRow({
    required this.key,
    required this.payload,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['payload'] = Variable<String>(payload);
    map['fetched_at'] = Variable<int>(fetchedAt);
    return map;
  }

  MarketCachesCompanion toCompanion(bool nullToAbsent) {
    return MarketCachesCompanion(
      key: Value(key),
      payload: Value(payload),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory MarketCacheRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MarketCacheRow(
      key: serializer.fromJson<String>(json['key']),
      payload: serializer.fromJson<String>(json['payload']),
      fetchedAt: serializer.fromJson<int>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'payload': serializer.toJson<String>(payload),
      'fetchedAt': serializer.toJson<int>(fetchedAt),
    };
  }

  MarketCacheRow copyWith({String? key, String? payload, int? fetchedAt}) =>
      MarketCacheRow(
        key: key ?? this.key,
        payload: payload ?? this.payload,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  MarketCacheRow copyWithCompanion(MarketCachesCompanion data) {
    return MarketCacheRow(
      key: data.key.present ? data.key.value : this.key,
      payload: data.payload.present ? data.payload.value : this.payload,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MarketCacheRow(')
          ..write('key: $key, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, payload, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MarketCacheRow &&
          other.key == this.key &&
          other.payload == this.payload &&
          other.fetchedAt == this.fetchedAt);
}

class MarketCachesCompanion extends UpdateCompanion<MarketCacheRow> {
  final Value<String> key;
  final Value<String> payload;
  final Value<int> fetchedAt;
  final Value<int> rowid;
  const MarketCachesCompanion({
    this.key = const Value.absent(),
    this.payload = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MarketCachesCompanion.insert({
    required String key,
    required String payload,
    required int fetchedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       payload = Value(payload),
       fetchedAt = Value(fetchedAt);
  static Insertable<MarketCacheRow> custom({
    Expression<String>? key,
    Expression<String>? payload,
    Expression<int>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (payload != null) 'payload': payload,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MarketCachesCompanion copyWith({
    Value<String>? key,
    Value<String>? payload,
    Value<int>? fetchedAt,
    Value<int>? rowid,
  }) {
    return MarketCachesCompanion(
      key: key ?? this.key,
      payload: payload ?? this.payload,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MarketCachesCompanion(')
          ..write('key: $key, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $LedgerMetasTable ledgerMetas = $LedgerMetasTable(this);
  late final $PositionsTable positions = $PositionsTable(this);
  late final $MarketCachesTable marketCaches = $MarketCachesTable(this);
  late final Index transactionsOrder = Index(
    'transactions_order',
    'CREATE INDEX transactions_order ON transactions (occurred_at, id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    transactions,
    ledgerMetas,
    positions,
    marketCaches,
    transactionsOrder,
  ];
}

typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      required String id,
      required String description,
      required String searchText,
      required int amountCents,
      required String type,
      required String status,
      required int occurredAt,
      required String category,
      required String method,
      Value<String?> counterparty,
      Value<String?> assetId,
      Value<String?> quantity,
      Value<int?> unitPriceCents,
      Value<int> rowid,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<String> id,
      Value<String> description,
      Value<String> searchText,
      Value<int> amountCents,
      Value<String> type,
      Value<String> status,
      Value<int> occurredAt,
      Value<String> category,
      Value<String> method,
      Value<String?> counterparty,
      Value<String?> assetId,
      Value<String?> quantity,
      Value<int?> unitPriceCents,
      Value<int> rowid,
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
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get counterparty => $composableBuilder(
    column: $table.counterparty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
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
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get counterparty => $composableBuilder(
    column: $table.counterparty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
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
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get counterparty => $composableBuilder(
    column: $table.counterparty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get assetId =>
      $composableBuilder(column: $table.assetId, builder: (column) => column);

  GeneratedColumn<String> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
    builder: (column) => column,
  );
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTable,
          TransactionRow,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (
            TransactionRow,
            BaseReferences<_$AppDatabase, $TransactionsTable, TransactionRow>,
          ),
          TransactionRow,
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
                Value<String> id = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> searchText = const Value.absent(),
                Value<int> amountCents = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> occurredAt = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<String?> counterparty = const Value.absent(),
                Value<String?> assetId = const Value.absent(),
                Value<String?> quantity = const Value.absent(),
                Value<int?> unitPriceCents = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                description: description,
                searchText: searchText,
                amountCents: amountCents,
                type: type,
                status: status,
                occurredAt: occurredAt,
                category: category,
                method: method,
                counterparty: counterparty,
                assetId: assetId,
                quantity: quantity,
                unitPriceCents: unitPriceCents,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String description,
                required String searchText,
                required int amountCents,
                required String type,
                required String status,
                required int occurredAt,
                required String category,
                required String method,
                Value<String?> counterparty = const Value.absent(),
                Value<String?> assetId = const Value.absent(),
                Value<String?> quantity = const Value.absent(),
                Value<int?> unitPriceCents = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                description: description,
                searchText: searchText,
                amountCents: amountCents,
                type: type,
                status: status,
                occurredAt: occurredAt,
                category: category,
                method: method,
                counterparty: counterparty,
                assetId: assetId,
                quantity: quantity,
                unitPriceCents: unitPriceCents,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransactionsTable, TransactionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TransactionsTable,
                    TransactionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTable,
      TransactionRow,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (
        TransactionRow,
        BaseReferences<_$AppDatabase, $TransactionsTable, TransactionRow>,
      ),
      TransactionRow,
      PrefetchHooks Function()
    >;
typedef $$LedgerMetasTableCreateCompanionBuilder =
    LedgerMetasCompanion Function({
      Value<int> id,
      required int openingCents,
      required int syncedAt,
      required int inconsistentItems,
    });
typedef $$LedgerMetasTableUpdateCompanionBuilder =
    LedgerMetasCompanion Function({
      Value<int> id,
      Value<int> openingCents,
      Value<int> syncedAt,
      Value<int> inconsistentItems,
    });

class $$LedgerMetasTableFilterComposer
    extends Composer<_$AppDatabase, $LedgerMetasTable> {
  $$LedgerMetasTableFilterComposer({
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

  ColumnFilters<int> get openingCents => $composableBuilder(
    column: $table.openingCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get inconsistentItems => $composableBuilder(
    column: $table.inconsistentItems,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LedgerMetasTableOrderingComposer
    extends Composer<_$AppDatabase, $LedgerMetasTable> {
  $$LedgerMetasTableOrderingComposer({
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

  ColumnOrderings<int> get openingCents => $composableBuilder(
    column: $table.openingCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get inconsistentItems => $composableBuilder(
    column: $table.inconsistentItems,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LedgerMetasTableAnnotationComposer
    extends Composer<_$AppDatabase, $LedgerMetasTable> {
  $$LedgerMetasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get openingCents => $composableBuilder(
    column: $table.openingCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  GeneratedColumn<int> get inconsistentItems => $composableBuilder(
    column: $table.inconsistentItems,
    builder: (column) => column,
  );
}

class $$LedgerMetasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LedgerMetasTable,
          LedgerMetaRow,
          $$LedgerMetasTableFilterComposer,
          $$LedgerMetasTableOrderingComposer,
          $$LedgerMetasTableAnnotationComposer,
          $$LedgerMetasTableCreateCompanionBuilder,
          $$LedgerMetasTableUpdateCompanionBuilder,
          (
            LedgerMetaRow,
            BaseReferences<_$AppDatabase, $LedgerMetasTable, LedgerMetaRow>,
          ),
          LedgerMetaRow,
          PrefetchHooks Function()
        > {
  $$LedgerMetasTableTableManager(_$AppDatabase db, $LedgerMetasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgerMetasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgerMetasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgerMetasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> openingCents = const Value.absent(),
                Value<int> syncedAt = const Value.absent(),
                Value<int> inconsistentItems = const Value.absent(),
              }) => LedgerMetasCompanion(
                id: id,
                openingCents: openingCents,
                syncedAt: syncedAt,
                inconsistentItems: inconsistentItems,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int openingCents,
                required int syncedAt,
                required int inconsistentItems,
              }) => LedgerMetasCompanion.insert(
                id: id,
                openingCents: openingCents,
                syncedAt: syncedAt,
                inconsistentItems: inconsistentItems,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LedgerMetasTable, LedgerMetaRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LedgerMetasTable,
                    LedgerMetaRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LedgerMetasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LedgerMetasTable,
      LedgerMetaRow,
      $$LedgerMetasTableFilterComposer,
      $$LedgerMetasTableOrderingComposer,
      $$LedgerMetasTableAnnotationComposer,
      $$LedgerMetasTableCreateCompanionBuilder,
      $$LedgerMetasTableUpdateCompanionBuilder,
      (
        LedgerMetaRow,
        BaseReferences<_$AppDatabase, $LedgerMetasTable, LedgerMetaRow>,
      ),
      LedgerMetaRow,
      PrefetchHooks Function()
    >;
typedef $$PositionsTableCreateCompanionBuilder = PositionsCompanion Function({
  required String assetId,
  required String quantity,
  Value<int> rowid,
});
typedef $$PositionsTableUpdateCompanionBuilder = PositionsCompanion Function({
  Value<String> assetId,
  Value<String> quantity,
  Value<int> rowid,
});

class $$PositionsTableFilterComposer
    extends Composer<_$AppDatabase, $PositionsTable> {
  $$PositionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PositionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PositionsTable> {
  $$PositionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PositionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PositionsTable> {
  $$PositionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get assetId =>
      $composableBuilder(column: $table.assetId, builder: (column) => column);

  GeneratedColumn<String> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);
}

class $$PositionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PositionsTable,
          PositionRow,
          $$PositionsTableFilterComposer,
          $$PositionsTableOrderingComposer,
          $$PositionsTableAnnotationComposer,
          $$PositionsTableCreateCompanionBuilder,
          $$PositionsTableUpdateCompanionBuilder,
          (
            PositionRow,
            BaseReferences<_$AppDatabase, $PositionsTable, PositionRow>,
          ),
          PositionRow,
          PrefetchHooks Function()
        > {
  $$PositionsTableTableManager(_$AppDatabase db, $PositionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PositionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PositionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PositionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> assetId = const Value.absent(),
                Value<String> quantity = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PositionsCompanion(
                assetId: assetId,
                quantity: quantity,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String assetId,
                required String quantity,
                Value<int> rowid = const Value.absent(),
              }) => PositionsCompanion.insert(
                assetId: assetId,
                quantity: quantity,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PositionsTable, PositionRow>(table),
                  BaseReferences<_$AppDatabase, $PositionsTable, PositionRow>(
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

typedef $$PositionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PositionsTable,
      PositionRow,
      $$PositionsTableFilterComposer,
      $$PositionsTableOrderingComposer,
      $$PositionsTableAnnotationComposer,
      $$PositionsTableCreateCompanionBuilder,
      $$PositionsTableUpdateCompanionBuilder,
      (
        PositionRow,
        BaseReferences<_$AppDatabase, $PositionsTable, PositionRow>,
      ),
      PositionRow,
      PrefetchHooks Function()
    >;
typedef $$MarketCachesTableCreateCompanionBuilder =
    MarketCachesCompanion Function({
      required String key,
      required String payload,
      required int fetchedAt,
      Value<int> rowid,
    });
typedef $$MarketCachesTableUpdateCompanionBuilder =
    MarketCachesCompanion Function({
      Value<String> key,
      Value<String> payload,
      Value<int> fetchedAt,
      Value<int> rowid,
    });

class $$MarketCachesTableFilterComposer
    extends Composer<_$AppDatabase, $MarketCachesTable> {
  $$MarketCachesTableFilterComposer({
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

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MarketCachesTableOrderingComposer
    extends Composer<_$AppDatabase, $MarketCachesTable> {
  $$MarketCachesTableOrderingComposer({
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

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MarketCachesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MarketCachesTable> {
  $$MarketCachesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$MarketCachesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MarketCachesTable,
          MarketCacheRow,
          $$MarketCachesTableFilterComposer,
          $$MarketCachesTableOrderingComposer,
          $$MarketCachesTableAnnotationComposer,
          $$MarketCachesTableCreateCompanionBuilder,
          $$MarketCachesTableUpdateCompanionBuilder,
          (
            MarketCacheRow,
            BaseReferences<_$AppDatabase, $MarketCachesTable, MarketCacheRow>,
          ),
          MarketCacheRow,
          PrefetchHooks Function()
        > {
  $$MarketCachesTableTableManager(_$AppDatabase db, $MarketCachesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MarketCachesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MarketCachesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MarketCachesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MarketCachesCompanion(
                key: key,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String payload,
                required int fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => MarketCachesCompanion.insert(
                key: key,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MarketCachesTable, MarketCacheRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MarketCachesTable,
                    MarketCacheRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MarketCachesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MarketCachesTable,
      MarketCacheRow,
      $$MarketCachesTableFilterComposer,
      $$MarketCachesTableOrderingComposer,
      $$MarketCachesTableAnnotationComposer,
      $$MarketCachesTableCreateCompanionBuilder,
      $$MarketCachesTableUpdateCompanionBuilder,
      (
        MarketCacheRow,
        BaseReferences<_$AppDatabase, $MarketCachesTable, MarketCacheRow>,
      ),
      MarketCacheRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$LedgerMetasTableTableManager get ledgerMetas =>
      $$LedgerMetasTableTableManager(_db, _db.ledgerMetas);
  $$PositionsTableTableManager get positions =>
      $$PositionsTableTableManager(_db, _db.positions);
  $$MarketCachesTableTableManager get marketCaches =>
      $$MarketCachesTableTableManager(_db, _db.marketCaches);
}
