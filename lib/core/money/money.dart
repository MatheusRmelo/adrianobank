import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';

/// Valor em reais, guardado em centavos inteiros.
class Money extends Equatable implements Comparable<Money> {
  const Money(this.cents);

  /// Arredonda half-up (meio centavo se afasta do zero).
  factory Money.fromDecimal(Decimal reais) =>
      Money((reais * Decimal.fromInt(100)).round().toBigInt().toIntChecked());

  static const zero = Money(0);

  final int cents;

  bool get isZero => cents == 0;

  bool get isNegative => cents < 0;

  Money operator +(Money other) => Money(cents + other.cents);

  Money operator -(Money other) => Money(cents - other.cents);

  Money operator -() => Money(-cents);

  @override
  int compareTo(Money other) => cents.compareTo(other.cents);

  @override
  List<Object?> get props => [cents];
}

extension on BigInt {
  int toIntChecked() {
    if (!isValidInt) throw RangeError('Valor fora do intervalo monetário.');
    return toInt();
  }
}
