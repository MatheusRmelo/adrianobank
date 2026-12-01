import 'package:equatable/equatable.dart';

import '../../../core/money/money.dart';
import '../../../core/time/calendar_date.dart';
import 'transaction.dart';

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

class CategoryTotal extends Equatable {
  const CategoryTotal(this.category, this.total);

  final TransactionCategory category;
  final Money total;

  @override
  List<Object?> get props => [category, total];
}

class PeriodSummary extends Equatable {
  const PeriodSummary({required this.buckets, required this.byCategory});

  final List<PeriodBucket> buckets;

  /// Saídas concluídas por categoria, da maior para a menor.
  final List<CategoryTotal> byCategory;

  /// Derivados dos intervalos: gráfico e totais não têm como divergir.
  Money get income =>
      buckets.fold(Money.zero, (total, bucket) => total + bucket.income);

  Money get expense =>
      buckets.fold(Money.zero, (total, bucket) => total + bucket.expense);

  @override
  List<Object?> get props => [buckets, byCategory];
}
