import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';

import '../../../core/money/money.dart';

enum TransactionType { credit, debit }

enum TransactionStatus { completed, pending, failed, refunded, unknown }

enum TransactionCategory {
  salary,
  transfer,
  food,
  transport,
  home,
  leisure,
  health,
  crypto,
  other,
}

/// Condições fixadas no momento da operação; nunca recalculadas.
class CryptoTrade extends Equatable {
  const CryptoTrade({
    required this.assetId,
    required this.quantity,
    required this.unitPrice,
  });

  final String assetId;
  final Decimal quantity;
  final Money unitPrice;

  @override
  List<Object?> get props => [assetId, quantity, unitPrice];
}

class Transaction extends Equatable {
  const Transaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.type,
    required this.status,
    required this.occurredAt,
    required this.category,
    required this.method,
    this.counterparty,
    this.trade,
  });

  final String id;
  final String description;

  /// Sempre não negativo; o sinal vem de [type].
  final Money amount;
  final TransactionType type;
  final TransactionStatus status;

  /// UTC.
  final DateTime occurredAt;
  final TransactionCategory category;
  final String method;
  final String? counterparty;
  final CryptoTrade? trade;

  @override
  List<Object?> get props => [
    id,
    description,
    amount,
    type,
    status,
    occurredAt,
    category,
    method,
    counterparty,
    trade,
  ];
}
