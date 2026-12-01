import 'package:drift/drift.dart';

part 'app_database.g.dart';

@DataClassName('TransactionRow')
@TableIndex(name: 'transactions_order', columns: {#occurredAt, #id})
class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get description => text()();

  /// Descrição sem acentos e em minúsculas.
  TextColumn get searchText => text()();
  IntColumn get amountCents => integer()();
  TextColumn get type => text()();
  TextColumn get status => text()();

  /// Milissegundos Unix, UTC.
  IntColumn get occurredAt => integer()();
  TextColumn get category => text()();
  TextColumn get method => text()();
  TextColumn get counterparty => text().nullable()();
  TextColumn get assetId => text().nullable()();
  TextColumn get quantity => text().nullable()();
  IntColumn get unitPriceCents => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Linha única (id = 1).
@DataClassName('LedgerMetaRow')
class LedgerMetas extends Table {
  IntColumn get id => integer()();
  IntColumn get openingCents => integer()();
  IntColumn get syncedAt => integer()();
  IntColumn get inconsistentItems => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('PositionRow')
class Positions extends Table {
  TextColumn get assetId => text()();
  TextColumn get quantity => text()();

  @override
  Set<Column<Object>> get primaryKey => {assetId};
}

/// Cache de respostas de mercado já validadas, em JSON.
@DataClassName('MarketCacheRow')
class MarketCaches extends Table {
  TextColumn get key => text()();
  TextColumn get payload => text()();
  IntColumn get fetchedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(tables: [Transactions, LedgerMetas, Positions, MarketCaches])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;
}
