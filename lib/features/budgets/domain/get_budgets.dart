import '../../../core/result/result.dart';
import '../../../core/time/period.dart';
import '../../transactions/domain/transaction_repository.dart';
import 'budget.dart';
import 'budget_repository.dart';

/// Limites do mês corrente e o que já foi gasto em cada um.
class GetBudgets {
  const GetBudgets(this._budgets, this._transactions, this._periods);

  final BudgetRepository _budgets;
  final TransactionRepository _transactions;
  final PeriodResolver _periods;

  Future<Result<List<BudgetStatus>>> call() async {
    final limits = await _budgets.load();
    final month = await _transactions.snapshot(
      const CurrentMonth().resolve(_periods.today).toUtc(_periods.zone),
      recent: 0,
    );
    return switch ((limits, month)) {
      (Ok(value: final limits), Ok(value: final data)) => Ok(
        BudgetRules.evaluate(limits, data?.inRange ?? const []),
      ),
      (Err(:final failure), _) || (_, Err(:final failure)) => Err(failure),
    };
  }
}
