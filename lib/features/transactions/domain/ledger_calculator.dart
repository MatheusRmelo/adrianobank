import '../../../core/money/money.dart';
import '../../../core/time/calendar_date.dart';
import '../../../core/time/local_zone.dart';
import '../../../core/time/period.dart';
import 'ledger.dart';
import 'period_summary.dart';
import 'transaction.dart';

/// Única implementação das regras de saldo e totais.
class LedgerCalculator {
  const LedgerCalculator(this._zone);

  static const _dailyBucketLimit = 31;

  final LocalZone _zone;

  Balance balance(Money opening, Iterable<LedgerSum> sums) {
    var available = opening;
    var reserved = Money.zero;
    for (final sum in sums) {
      switch ((sum.type, sum.status)) {
        case (TransactionType.credit, TransactionStatus.completed):
          available += sum.total;
        case (TransactionType.debit, TransactionStatus.completed):
          available -= sum.total;
        case (TransactionType.debit, TransactionStatus.pending):
          available -= sum.total;
          reserved += sum.total;
        case _:
          break;
      }
    }
    return Balance(available: available, reserved: reserved);
  }

  /// Totais e evolução. Por dia até 31 dias; por semana acima disso.
  PeriodSummary summarize(DateSpan span, Iterable<Transaction> transactions) {
    final step = span.days <= _dailyBucketLimit ? 1 : 7;
    final count = (span.days + step - 1) ~/ step;
    final income = List.filled(count, Money.zero);
    final expense = List.filled(count, Money.zero);
    final categories = <TransactionCategory, Money>{};

    for (final tx in transactions) {
      if (tx.status != TransactionStatus.completed) continue;
      final offset = _zone.dateOf(tx.occurredAt).differenceInDays(span.first);
      if (offset < 0 || offset >= span.days) continue;
      final target = switch (tx.type) {
        TransactionType.credit => income,
        TransactionType.debit => expense,
      };
      target[offset ~/ step] += tx.amount;
      if (tx.type == TransactionType.debit) {
        categories[tx.category] =
            (categories[tx.category] ?? Money.zero) + tx.amount;
      }
    }

    final byCategory =
        [
          for (final entry in categories.entries)
            if (!entry.value.isZero) CategoryTotal(entry.key, entry.value),
        ]..sort((a, b) {
          final order = b.total.compareTo(a.total);
          return order != 0
              ? order
              : a.category.index.compareTo(b.category.index);
        });

    return PeriodSummary(
      byCategory: byCategory,
      buckets: [
        for (var i = 0; i < count; i++)
          PeriodBucket(
            first: span.first.addDays(i * step),
            last: _earlier(span.first.addDays(i * step + step - 1), span.last),
            income: income[i],
            expense: expense[i],
          ),
      ],
    );
  }

  CalendarDate _earlier(CalendarDate a, CalendarDate b) =>
      a.isBefore(b) ? a : b;
}
