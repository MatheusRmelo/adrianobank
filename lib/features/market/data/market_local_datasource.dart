import 'dart:convert';

import '../../../core/database/app_database.dart';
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
