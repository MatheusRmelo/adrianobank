import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';
import 'package:rational/rational.dart';

import '../../../core/money/money.dart';
import 'market.dart';

/// Compra ou venda concluída de um ativo.
class Trade extends Equatable {
  const Trade({
    required this.isBuy,
    required this.quantity,
    required this.amount,
    required this.at,
  });

  final bool isBuy;
  final Decimal quantity;
  final Money amount;
  final DateTime at;

  @override
  List<Object?> get props => [isBuy, quantity, amount, at];
}

/// Posição e operações lidas no mesmo instante.
class AssetLedger extends Equatable {
  const AssetLedger({required this.quantity, required this.trades});

  final Decimal quantity;
  final List<Trade> trades;

  @override
  List<Object?> get props => [quantity, trades];
}

/// Posição pelo custo médio: vender reduz o custo na mesma proporção.
class AssetPosition extends Equatable {
  const AssetPosition({
    required this.quantity,
    this.cost,
    this.averagePrice,
    this.value,
  });

  factory AssetPosition.of(AssetLedger ledger, Quote? quote) {
    final cost = _cost(ledger);
    final quantity = ledger.quantity;
    return AssetPosition(
      quantity: quantity,
      cost: cost == null ? null : _money(cost),
      averagePrice: cost == null || quantity <= Decimal.zero
          ? null
          : _money(cost / quantity.toRational()),
      value: quote == null ? null : Money.fromDecimal(quantity * quote.price),
    );
  }

  /// Custo em centavos, exato. `null` se as operações não explicam a posição.
  static Rational? _cost(AssetLedger ledger) {
    var quantity = Rational.zero;
    var cost = Rational.zero;
    final trades = [...ledger.trades]..sort((a, b) => a.at.compareTo(b.at));
    for (final trade in trades) {
      final amount = trade.quantity.toRational();
      if (trade.isBuy) {
        quantity += amount;
        cost += Rational.fromInt(trade.amount.cents);
      } else {
        if (amount > quantity) return null;
        cost -= cost * amount / quantity;
        quantity -= amount;
      }
    }
    return quantity == ledger.quantity.toRational() ? cost : null;
  }

  /// Arredonda half-up só no fim, uma única vez.
  static Money _money(Rational cents) => Money(cents.round().toInt());

  final Decimal quantity;

  /// Quanto custou o que ainda está em carteira.
  final Money? cost;
  final Money? averagePrice;

  /// `null` sem cotação.
  final Money? value;

  Money? get result {
    final value = this.value;
    final cost = this.cost;
    return value == null || cost == null ? null : value - cost;
  }

  /// Resultado em relação ao custo, com duas casas.
  Decimal? get resultPercent {
    final result = this.result;
    final cost = this.cost;
    if (result == null || cost == null || cost.cents <= 0) return null;
    return (Decimal.fromInt(result.cents) *
            Decimal.fromInt(100) /
            Decimal.fromInt(cost.cents))
        .toDecimal(scaleOnInfinitePrecision: 8)
        .round(scale: 2);
  }

  @override
  List<Object?> get props => [quantity, cost, averagePrice, value];
}
