import 'package:equatable/equatable.dart';

import '../../../core/money/money.dart';
import '../../../core/result/result.dart';
import '../../../core/time/period.dart';
import '../../transactions/domain/ledger.dart';
import '../../transactions/domain/ledger_calculator.dart';
import '../../transactions/domain/period_summary.dart';
import '../../transactions/domain/spending_comparison.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/domain/transaction_repository.dart';

class Dashboard extends Equatable {
  const Dashboard({
    required this.balance,
    required this.summary,
    required this.recent,
    required this.meta,
    this.comparison,
  });

  final Balance balance;
  final PeriodSummary summary;
  final List<Transaction> recent;
  final LedgerMeta meta;

  /// `null` quando não há histórico suficiente para comparar.
  final SpendingComparison? comparison;

  @override
  List<Object?> get props => [balance, summary, recent, meta, comparison];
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
    final previous = period.previous(_periods.today);
    // Uma leitura só para os dois períodos: ambos do mesmo instante.
    final result = await _repository.snapshot(
      DateSpan(previous?.first ?? span.first, span.last).toUtc(_periods.zone),
      recent: recentCount,
    );
    return result.fold((data) {
      if (data == null) return const Ok(null);
      final summary = _calculator.summarize(span, data.inRange);
      return Ok(
        Dashboard(
          balance: _calculator.balance(data.meta.openingBalance, data.sums),
          summary: summary,
          comparison: previous == null
              ? null
              : _compare(span, previous, summary.expense, data),
          recent: data.recent,
          meta: data.meta,
        ),
      );
    }, Err.new);
  }

  SpendingComparison? _compare(
    DateSpan span,
    DateSpan previous,
    Money current,
    LedgerSnapshot data,
  ) {
    final range = previous.toUtc(_periods.zone);
    final oldest = data.oldest;
    // Histórico incompleto faria o passado parecer mais barato do que foi.
    if (oldest == null || oldest.isAfter(range.start)) return null;
    final cutoff = _cutoff(span, previous);
    final total = _calculator
        .summarize(
          previous,
          data.inRange.where((tx) => !tx.occurredAt.isAfter(cutoff)),
        )
        .expense;
    return SpendingComparison(current: current, previous: total);
  }

  /// Se o período termina hoje, o anterior para na mesma hora do dia.
  DateTime _cutoff(DateSpan span, DateSpan previous) {
    final zone = _periods.zone;
    final today = _periods.today;
    if (span.last != today) return previous.toUtc(zone).end;
    // Mês anterior mais curto: o último dia conta inteiro.
    if (previous.days < span.days) return previous.toUtc(zone).end;
    final elapsed = _periods.clock.nowUtc().difference(
      zone.startOfDayUtc(today),
    );
    return zone.startOfDayUtc(previous.last).add(elapsed);
  }
}
