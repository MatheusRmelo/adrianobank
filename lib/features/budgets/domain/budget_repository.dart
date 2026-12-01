import '../../../core/money/money.dart';
import '../../../core/result/result.dart';
import '../../transactions/domain/transaction.dart';

abstract interface class BudgetRepository {
  Future<Result<Map<TransactionCategory, Money>>> load();

  Future<Result<void>> save(Map<TransactionCategory, Money> limits);
}
