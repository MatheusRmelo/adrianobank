import 'package:equatable/equatable.dart';

import '../../../core/money/money.dart';
import '../../../core/time/calendar_date.dart';

class PeriodBucket extends Equatable {
  const PeriodBucket({
    required this.first,
    required this.last,
    required this.income,
    required this.expense,
  });

  final CalendarDate first;
  final CalendarDate last;
  final Money income;
  final Money expense;

  @override
  List<Object?> get props => [first, last, income, expense];
}

class PeriodSummary extends Equatable {
  const PeriodSummary({required this.buckets});

  final List<PeriodBucket> buckets;

  /// Derivados dos intervalos: gráfico e totais não têm como divergir.
  Money get income =>
      buckets.fold(Money.zero, (total, bucket) => total + bucket.income);

  Money get expense =>
      buckets.fold(Money.zero, (total, bucket) => total + bucket.expense);

  @override
  List<Object?> get props => [buckets];
}
