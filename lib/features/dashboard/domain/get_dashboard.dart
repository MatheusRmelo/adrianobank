import 'package:equatable/equatable.dart';

import '../../../core/result/result.dart';
import '../../../core/time/period.dart';
import '../../transactions/domain/ledger.dart';
import '../../transactions/domain/ledger_calculator.dart';
import '../../transactions/domain/period_summary.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/domain/transaction_repository.dart';

class Dashboard extends Equatable {
  const Dashboard({
    required this.balance,
    required this.summary,
    required this.recent,
    required this.meta,
  });

  final Balance balance;
  final PeriodSummary summary;
  final List<Transaction> recent;
  final LedgerMeta meta;

  @override
  List<Object?> get props => [balance, summary, recent, meta];
}

class GetDashboard {
  const GetDashboard(this._repository, this._calculator, this._periods);

  static const recentCount = 5;

  final TransactionRepository _repository;
  final LedgerCalculator _calculator;
  final PeriodResolver _periods;

  Future<Result<Dashboard?>> call(Period period) async {
    // O dashboard sempre tem um intervalo: sem limite, usa o máximo permitido.
    final span =
        _periods.span(period) ??
        const LastDays(CustomPeriod.maxDays).resolve(_periods.today);
    final result = await _repository.snapshot(
      span.toUtc(_periods.zone),
      recent: recentCount,
    );
    return result.fold(
      (data) => Ok(
        data == null
            ? null
            : Dashboard(
                balance: _calculator.balance(
                  data.meta.openingBalance,
                  data.sums,
                ),
                summary: _calculator.summarize(span, data.inRange),
                recent: data.recent,
                meta: data.meta,
              ),
      ),
      Err.new,
    );
  }
}
