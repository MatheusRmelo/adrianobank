import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/search_text.dart';
import '../../../core/money/money.dart';
import '../../../core/time/period.dart';
import '../domain/ledger.dart';
import '../domain/transaction.dart';
import '../domain/transaction_filter.dart';
import '../domain/transaction_repository.dart';
import 'ledger_dtos.dart';
import 'transaction_mapper.dart';

/// Fonte única de verdade de saldo, extrato e detalhes.
class LedgerLocalDataSource {
  const LedgerLocalDataSource(this._db);

  static const _metaId = 1;

  final AppDatabase _db;

  Stream<LedgerMeta?> watchMeta() => _db
      .select(_db.ledgerMetas)
      .watchSingleOrNull()
      .map((row) => row?.toDomain());

  Stream<Transaction?> watchById(String id) =>
      (_db.select(_db.transactions)..where((t) => t.id.equals(id)))
          .watchSingleOrNull()
          .map((row) => row?.toDomain());

  /// Troca atômica: em caso de erro, o conjunto anterior permanece.
  Future<LedgerMeta> replace(RemoteLedger ledger, DateTime syncedAt) async {
    final meta = LedgerMeta(
      openingBalance: ledger.openingBalance,
      syncedAt: syncedAt,
      inconsistentItems: ledger.inconsistentItems,
    );
    await _db.transaction(() async {
      await _db.delete(_db.transactions).go();
      await _db.delete(_db.positions).go();
      await _db.batch((batch) {
        batch
          ..insertAll(_db.transactions, [
            for (final item in ledger.transactions) item.toRow(),
          ])
          ..insertAll(_db.positions, [
            for (final item in ledger.positions)
              PositionsCompanion.insert(
                assetId: item.assetId,
                quantity: item.quantity.toString(),
              ),
          ]);
      });
      await _db
          .into(_db.ledgerMetas)
          .insertOnConflictUpdate(
            LedgerMetasCompanion.insert(
              id: const Value(_metaId),
              openingCents: meta.openingBalance.cents,
              syncedAt: syncedAt.millisecondsSinceEpoch,
              inconsistentItems: meta.inconsistentItems,
            ),
          );
    });
    return meta;
  }

  Future<LedgerSnapshot?> snapshot(UtcRange range, int recent) =>
      _db.transaction(() async {
        final meta = await _db.select(_db.ledgerMetas).getSingleOrNull();
        if (meta == null) return null;
        final inRange = await (_db.select(
          _db.transactions,
        )..where((t) => _within(t, range))).get();
        final latest =
            await (_db.select(_db.transactions)
                  ..orderBy(_newestFirst)
                  ..limit(recent))
                .get();
        final first = _db.transactions.occurredAt.min();
        final oldest = await (_db.selectOnly(
          _db.transactions,
        )..addColumns([first])).map((row) => row.read(first)).getSingle();
        return LedgerSnapshot(
          oldest: oldest == null ? null : utcFromMillis(oldest),
          meta: meta.toDomain(),
          sums: await _sums(),
          inRange: [for (final row in inRange) row.toDomain()],
          recent: [for (final row in latest) row.toDomain()],
        );
      });

  Future<List<LedgerSum>> _sums() async {
    final table = _db.transactions;
    final total = table.amountCents.sum();
    final rows =
        await (_db.selectOnly(table)
              ..addColumns([table.type, table.status, total])
              ..groupBy([table.type, table.status]))
            .get();
    return [
      for (final row in rows)
        LedgerSum(
          TransactionType.values.byName(row.read(table.type)!),
          TransactionStatus.values.byName(row.read(table.status)!),
          Money(row.read(total) ?? 0),
        ),
    ];
  }

  Future<TransactionPage> page({
    required TransactionFilter filter,
    required int limit,
    UtcRange? range,
    PageCursor? after,
  }) async {
    final query = _db.select(_db.transactions)
      ..orderBy(_newestFirst)
      ..limit(limit + 1);
    if (range != null) query.where((t) => _within(t, range));
    if (filter.types.isNotEmpty) {
      query.where((t) => t.type.isIn(filter.types.map((e) => e.name)));
    }
    if (filter.statuses.isNotEmpty) {
      query.where((t) => t.status.isIn(filter.statuses.map((e) => e.name)));
    }
    if (filter.categories.isNotEmpty) {
      query.where((t) => t.category.isIn(filter.categories.map((e) => e.name)));
    }
    if (filter.query.isNotEmpty) {
      // instr em vez de LIKE: % e _ digitados são texto comum.
      final needle = Variable.withString(normalizeForSearch(filter.query));
      query.where(
        (t) => FunctionCallExpression<int>('instr', [
          t.searchText,
          needle,
        ]).isBiggerThanValue(0),
      );
    }
    if (after != null) {
      final millis = after.occurredAt.millisecondsSinceEpoch;
      query.where(
        (t) =>
            t.occurredAt.isSmallerThanValue(millis) |
            (t.occurredAt.equals(millis) & t.id.isSmallerThanValue(after.id)),
      );
    }

    final rows = await query.get();
    final items = [for (final row in rows.take(limit)) row.toDomain()];
    return TransactionPage(
      items: items,
      next: rows.length > limit
          ? PageCursor(items.last.occurredAt, items.last.id)
          : null,
    );
  }

  static final List<OrderingTerm Function($TransactionsTable)> _newestFirst = [
    (t) => OrderingTerm.desc(t.occurredAt),
    (t) => OrderingTerm.desc(t.id),
  ];

  static Expression<bool> _within($TransactionsTable table, UtcRange range) =>
      table.occurredAt.isBiggerOrEqualValue(
        range.start.millisecondsSinceEpoch,
      ) &
      table.occurredAt.isSmallerThanValue(range.end.millisecondsSinceEpoch);
}
