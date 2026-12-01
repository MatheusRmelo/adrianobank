import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' show BooleanExpressionOperators;

import '../../../core/database/app_database.dart';
import '../../../core/money/money.dart';
import '../../transactions/domain/transaction.dart';
import '../domain/asset_position.dart';
import '../domain/market.dart';
import 'market_dtos.dart';

class MarketLocalDataSource {
  const MarketLocalDataSource(this._db);

  final AppDatabase _db;

  Stream<List<Position>> watchPositions() => _db
      .select(_db.positions)
      .watch()
      .map(
        (rows) => [
          for (final row in rows)
            if (CryptoAsset.byId(row.assetId) case final asset?)
              Position(asset, parseQuantity(row.quantity)),
        ]..sort((a, b) => a.asset.index.compareTo(b.asset.index)),
      );

  /// Relê tudo a cada sincronização, em uma transação: posição e operações
  /// nunca são de conjuntos diferentes.
  Stream<AssetLedger> watchAsset(CryptoAsset asset) => _db
      .select(_db.ledgerMetas)
      .watchSingleOrNull()
      .asyncMap(
        (_) => _db.transaction(() async {
          final position = await (_db.select(
            _db.positions,
          )..where((t) => t.assetId.equals(asset.id))).getSingleOrNull();
          final rows =
              await (_db.select(_db.transactions)..where(
                    (t) =>
                        t.assetId.equals(asset.id) &
                        t.status.equals(TransactionStatus.completed.name),
                  ))
                  .get();
          return AssetLedger(
            quantity: position == null
                ? Decimal.zero
                : parseQuantity(position.quantity),
            trades: [
              for (final row in rows)
                if (row.quantity case final quantity?)
                  Trade(
                    isBuy: row.type == TransactionType.debit.name,
                    quantity: parseQuantity(quantity),
                    amount: Money(row.amountCents),
                    at: DateTime.fromMillisecondsSinceEpoch(
                      row.occurredAt,
                      isUtc: true,
                    ),
                  ),
            ],
          );
        }),
      );

  Future<Cached<List<Quote>>?> quotes() => _read('quotes', QuotesDto.parse);

  Future<void> saveQuotes(List<Quote> quotes, DateTime at) =>
      _write('quotes', QuotesDto.toJson(quotes), at);

  Future<Cached<List<PricePoint>>?> history(CryptoAsset asset) =>
      _read('history:${asset.id}', HistoryDto.parse);

  Future<void> saveHistory(
    CryptoAsset asset,
    List<PricePoint> points,
    DateTime at,
  ) => _write('history:${asset.id}', HistoryDto.toJson(points), at);

  /// Cache ilegível equivale a cache inexistente.
  Future<Cached<T>?> _read<T>(String key, T Function(Object?) parse) async {
    try {
      final row = await (_db.select(
        _db.marketCaches,
      )..where((t) => t.key.equals(key))).getSingleOrNull();
      if (row == null) return null;
      return Cached(
        parse(jsonDecode(row.payload)),
        fetchedAt: DateTime.fromMillisecondsSinceEpoch(
          row.fetchedAt,
          isUtc: true,
        ),
      );
    } on Exception {
      return null;
    }
  }

  Future<void> _write(String key, Object json, DateTime at) => _db
      .into(_db.marketCaches)
      .insertOnConflictUpdate(
        MarketCachesCompanion.insert(
          key: key,
          payload: jsonEncode(json),
          fetchedAt: at.millisecondsSinceEpoch,
        ),
      );
}
