import 'package:equatable/equatable.dart';

import '../../../core/money/money.dart';
import 'transaction.dart';

/// Metadados do conjunto de dados que está no banco local.
class LedgerMeta extends Equatable {
  const LedgerMeta({
    required this.openingBalance,
    required this.syncedAt,
    required this.inconsistentItems,
  });

  final Money openingBalance;
  final DateTime syncedAt;

  /// Itens rejeitados ou com status desconhecido na última sincronização.
  final int inconsistentItems;

  bool get isIncomplete => inconsistentItems > 0;

  @override
  List<Object?> get props => [openingBalance, syncedAt, inconsistentItems];
}

/// Soma de todas as transações com o mesmo tipo e status.
class LedgerSum extends Equatable {
  const LedgerSum(this.type, this.status, this.total);

  final TransactionType type;
  final TransactionStatus status;
  final Money total;

  @override
  List<Object?> get props => [type, status, total];
}

class Balance extends Equatable {
  const Balance({required this.available, required this.reserved});

  final Money available;

  /// Saídas pendentes, já descontadas de [available].
  final Money reserved;

  @override
  List<Object?> get props => [available, reserved];
}
