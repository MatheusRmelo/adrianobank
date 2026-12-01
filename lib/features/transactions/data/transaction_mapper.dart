import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/format/search_text.dart';
import '../../../core/money/money.dart';
import '../domain/ledger.dart';
import '../domain/transaction.dart';

DateTime utcFromMillis(int millis) =>
    DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);

extension TransactionToRow on Transaction {
  TransactionsCompanion toRow() => TransactionsCompanion.insert(
    id: id,
    description: description,
    searchText: normalizeForSearch(description),
    amountCents: amount.cents,
    type: type.name,
    status: status.name,
    occurredAt: occurredAt.millisecondsSinceEpoch,
    category: category.name,
    method: method,
    counterparty: Value(counterparty),
    assetId: Value(trade?.assetId),
    quantity: Value(trade?.quantity.toString()),
    unitPriceCents: Value(trade?.unitPrice.cents),
  );
}

extension TransactionToDomain on TransactionRow {
  Transaction toDomain() {
    final asset = assetId;
    final amount = quantity;
    final price = unitPriceCents;
    return Transaction(
      id: id,
      description: description,
      amount: Money(amountCents),
      type: TransactionType.values.byName(type),
      status: TransactionStatus.values.byName(status),
      occurredAt: utcFromMillis(occurredAt),
      category: TransactionCategory.values.byName(category),
      method: method,
      counterparty: counterparty,
      trade: asset == null || amount == null || price == null
          ? null
          : CryptoTrade(
              assetId: asset,
              quantity: Decimal.parse(amount),
              unitPrice: Money(price),
            ),
    );
  }
}

extension LedgerMetaToDomain on LedgerMetaRow {
  LedgerMeta toDomain() => LedgerMeta(
    openingBalance: Money(openingCents),
    syncedAt: utcFromMillis(syncedAt),
    inconsistentItems: inconsistentItems,
  );
}
