import 'package:decimal/decimal.dart';

import '../../../core/network/json_reader.dart';
import '../domain/market.dart';

/// Resposta de `/simple/price`.
class QuotesDto {
  const QuotesDto._();

  static List<Quote> parse(Object? json) {
    final root = JsonReader.of(json);
    final quotes = <Quote>[];
    for (final asset in CryptoAsset.values) {
      try {
        final reader = JsonReader.of(root.value(asset.id));
        quotes.add(
          Quote(
            asset: asset,
            price: reader.positiveDecimal('brl'),
            change24h: reader.optionalDecimal('brl_24h_change'),
            updatedAt: DateTime.fromMillisecondsSinceEpoch(
              // A API envia segundos.
              reader.nonNegativeInt('last_updated_at') * 1000,
              isUtc: true,
            ),
          ),
        );
      } on FormatException {
        continue; // Um ativo inválido não derruba os demais.
      }
    }
    if (quotes.isEmpty) throw const FormatException('quotes');
    return quotes;
  }

  static Map<String, Object?> toJson(List<Quote> quotes) => {
    for (final quote in quotes)
      quote.asset.id: {
        'brl': quote.price.toString(),
        'brl_24h_change': ?quote.change24h?.toString(),
        'last_updated_at': quote.updatedAt.millisecondsSinceEpoch ~/ 1000,
      },
  };
}

/// Resposta de `/coins/{id}/market_chart`.
class HistoryDto {
  const HistoryDto._();

  static List<PricePoint> parse(Object? json) {
    final points = <PricePoint>[];
    for (final item in JsonReader.of(json).list('prices')) {
      if (item case [final int millis, final Object? price] when millis >= 0) {
        try {
          points.add(
            PricePoint(
              DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true),
              JsonReader.decimalOf(price, positive: true),
            ),
          );
        } on FormatException {
          continue;
        }
      }
    }
    if (points.isEmpty) throw const FormatException('prices');
    return points..sort((a, b) => a.time.compareTo(b.time));
  }

  static Map<String, Object?> toJson(List<PricePoint> points) => {
    'prices': [
      for (final point in points)
        [point.time.millisecondsSinceEpoch, point.price.toString()],
    ],
  };
}

Decimal parseQuantity(String raw) => JsonReader.decimalOf(raw, positive: true);
