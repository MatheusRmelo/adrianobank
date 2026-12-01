import 'package:equatable/equatable.dart';

import '../../../core/money/money.dart';

/// Gasto do período em relação ao anterior equivalente.
class SpendingComparison extends Equatable {
  const SpendingComparison({required this.current, required this.previous});

  final Money current;
  final Money previous;

  /// Variação inteira, arredondada half-up. `null` sem base de comparação.
  int? get percent {
    if (previous.cents <= 0) return null;
    // BigInt: centavos * 100 pode não caber em 64 bits.
    final delta = BigInt.from(current.cents) - BigInt.from(previous.cents);
    final base = BigInt.from(previous.cents);
    final rounded =
        (delta.abs() * BigInt.from(200) + base) ~/ (base * BigInt.two);
    return (delta.isNegative ? -rounded : rounded).toInt();
  }

  @override
  List<Object?> get props => [current, previous];
}
