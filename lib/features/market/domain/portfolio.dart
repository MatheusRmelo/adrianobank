import 'package:equatable/equatable.dart';

import '../../../core/money/money.dart';
import 'market.dart';

class Holding extends Equatable {
  const Holding({required this.position, this.quote, this.value});

  final Position position;
  final Quote? quote;

  /// `null` quando não há cotação: ausência de preço não é valor zero.
  final Money? value;

  @override
  List<Object?> get props => [position, quote, value];
}

/// Estimativa da carteira. Nunca é somada ao saldo em reais.
class Portfolio extends Equatable {
  const Portfolio({required this.holdings, required this.total});

  factory Portfolio.estimate(List<Position> positions, List<Quote> quotes) {
    final byAsset = {for (final quote in quotes) quote.asset: quote};
    final holdings = [
      for (final position in positions)
        _value(position, byAsset[position.asset]),
    ];
    // Soma valores já arredondados: o total bate com as linhas exibidas.
    Money? total = Money.zero;
    for (final holding in holdings) {
      final value = holding.value;
      total = value == null || total == null ? null : total + value;
    }
    return Portfolio(holdings: holdings, total: total);
  }

  static Holding _value(Position position, Quote? quote) => Holding(
    position: position,
    quote: quote,
    value: quote == null
        ? null
        : Money.fromDecimal(position.quantity * quote.price),
  );

  final List<Holding> holdings;

  /// `null` se faltar a cotação de algum ativo.
  final Money? total;

  @override
  List<Object?> get props => [holdings, total];
}
