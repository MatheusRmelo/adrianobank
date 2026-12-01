import 'package:equatable/equatable.dart';

import '../../../core/money/money.dart';
import '../../transactions/domain/transaction.dart';

enum BudgetLevel { ok, near, reached, exceeded }

/// Limite mensal de uma categoria e quanto dele já foi usado.
class BudgetStatus extends Equatable {
  const BudgetStatus({
    required this.category,
    required this.limit,
    required this.spent,
  });

  /// A partir desta fração (em %) o aviso aparece.
  static const nearPercent = 80;

  final TransactionCategory category;
  final Money limit;

  /// Saídas concluídas e pendentes do mês: o pendente já está reservado.
  final Money spent;

  Money get remaining => limit - spent;

  /// Parte usada, truncada: só chega a 100 quando o limite foi atingido.
  int get percent {
    if (limit.cents <= 0) return 0;
    return (BigInt.from(spent.cents) *
            BigInt.from(100) ~/
            BigInt.from(limit.cents))
        .toInt();
  }

  BudgetLevel get level => switch (spent.compareTo(limit)) {
    > 0 => BudgetLevel.exceeded,
    0 => BudgetLevel.reached,
    _ => percent >= nearPercent ? BudgetLevel.near : BudgetLevel.ok,
  };

  @override
  List<Object?> get props => [category, limit, spent];
}

abstract final class BudgetRules {
  /// Salário é entrada; as demais categorias podem ter limite.
  static final List<TransactionCategory> categories = List.unmodifiable(
    TransactionCategory.values.where((c) => c != TransactionCategory.salary),
  );

  static const maxLimit = Money(100000000);

  static bool isValid(Money limit) =>
      limit.cents > 0 && limit.compareTo(maxLimit) <= 0;

  /// Do mais próximo do limite (ou além dele) para o mais folgado.
  static List<BudgetStatus> evaluate(
    Map<TransactionCategory, Money> limits,
    Iterable<Transaction> month,
  ) {
    final spent = <TransactionCategory, Money>{};
    for (final tx in month) {
      final counts =
          tx.type == TransactionType.debit &&
          (tx.status == TransactionStatus.completed ||
              tx.status == TransactionStatus.pending);
      if (!counts) continue;
      spent[tx.category] = (spent[tx.category] ?? Money.zero) + tx.amount;
    }
    return [
      for (final entry in limits.entries)
        BudgetStatus(
          category: entry.key,
          limit: entry.value,
          spent: spent[entry.key] ?? Money.zero,
        ),
    ]..sort((a, b) {
      final order = b.percent.compareTo(a.percent);
      return order != 0 ? order : a.category.index.compareTo(b.category.index);
    });
  }
}
