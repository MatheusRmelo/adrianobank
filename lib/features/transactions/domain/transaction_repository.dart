import 'package:equatable/equatable.dart';

import '../../../core/result/result.dart';
import '../../../core/time/period.dart';
import 'ledger.dart';
import 'transaction.dart';
import 'transaction_filter.dart';

/// Posição na ordenação `(occurredAt, id)`, da mais nova para a mais antiga.
class PageCursor extends Equatable {
  const PageCursor(this.occurredAt, this.id);

  final DateTime occurredAt;
  final String id;

  @override
  List<Object?> get props => [occurredAt, id];
}

class TransactionPage extends Equatable {
  const TransactionPage({required this.items, this.next});

  final List<Transaction> items;

  /// `null` na última página.
  final PageCursor? next;

  @override
  List<Object?> get props => [items, next];
}

/// Leitura feita em uma só transação do banco: tudo do mesmo instante.
class LedgerSnapshot {
  const LedgerSnapshot({
    required this.meta,
    required this.sums,
    required this.inRange,
    required this.recent,
    this.oldest,
  });

  final LedgerMeta meta;
  final List<LedgerSum> sums;
  final List<Transaction> inRange;
  final List<Transaction> recent;

  /// Primeira transação conhecida.
  final DateTime? oldest;
}

abstract interface class TransactionRepository {
  /// Emite o estado atual e cada troca do conjunto. `null`: nunca sincronizado.
  Stream<Result<LedgerMeta?>> watchMeta();

  Future<Result<LedgerSnapshot?>> snapshot(UtcRange range, {int recent});

  Future<Result<TransactionPage>> page({
    required TransactionFilter filter,
    required int limit,
    UtcRange? range,
    PageCursor? after,
  });

  Stream<Result<Transaction?>> watchById(String id);

  /// Chamadas simultâneas compartilham a mesma sincronização.
  Future<Result<LedgerMeta>> sync();
}
