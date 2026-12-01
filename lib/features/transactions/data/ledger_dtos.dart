import 'package:decimal/decimal.dart';

import '../../../core/money/money.dart';
import '../../../core/network/json_reader.dart';
import '../domain/transaction.dart';

class TransactionDto {
  const TransactionDto._();

  /// Lança [FormatException] se o item não puder entrar no extrato.
  static Transaction parse(Object? json) {
    final reader = JsonReader.of(json);
    final type = TransactionType.values.asNameMap()[reader.string('direction')];
    if (type == null) throw const FormatException('direction');
    final id = reader.string('id', maxLength: 64);
    if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(id)) {
      throw const FormatException('id');
    }
    return Transaction(
      id: id,
      description: reader.string('description'),
      amount: Money(reader.nonNegativeInt('amount_cents')),
      type: type,
      status:
          TransactionStatus.values.asNameMap()[reader.string('status')] ??
          TransactionStatus.unknown,
      occurredAt: reader.utc('occurred_at'),
      category:
          TransactionCategory.values.asNameMap()[reader.optionalString(
            'category',
          )] ??
          TransactionCategory.other,
      method: reader.optionalString('method') ?? 'outro',
      counterparty: reader.optionalString('counterparty'),
      trade: _trade(reader),
    );
  }

  static CryptoTrade? _trade(JsonReader reader) {
    final assetId = reader.optionalString('asset_id');
    if (assetId == null) return null;
    return CryptoTrade(
      assetId: assetId,
      quantity: reader.positiveDecimal('quantity'),
      unitPrice: Money(reader.nonNegativeInt('unit_price_cents')),
    );
  }
}

class PositionDto {
  const PositionDto(this.assetId, this.quantity);

  factory PositionDto.parse(Object? json) {
    final reader = JsonReader.of(json);
    return PositionDto(
      reader.string('asset_id'),
      reader.positiveDecimal('quantity'),
    );
  }

  final String assetId;
  final Decimal quantity;
}

/// Conjunto completo baixado em uma sincronização.
class RemoteLedger {
  const RemoteLedger({
    required this.openingBalance,
    required this.transactions,
    required this.positions,
    required this.inconsistentItems,
  });

  final Money openingBalance;
  final List<Transaction> transactions;
  final List<PositionDto> positions;
  final int inconsistentItems;
}
