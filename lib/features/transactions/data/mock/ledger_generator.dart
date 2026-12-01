import 'package:decimal/decimal.dart';

/// Dados fictícios e determinísticos: cada dia gera sempre as mesmas
/// transações, em qualquer aparelho.
class LedgerGenerator {
  const LedgerGenerator();

  static final epoch = DateTime.utc(2026, 5);
  static const openingBalanceCents = 325000;

  static const _expenses = [
    ('Padaria Trigo Dourado', 'food', 'debito', 800, 4500),
    ('Mercado Bom Preço', 'food', 'credito', 4500, 24000),
    ('Restaurante Sabor da Vila', 'food', 'credito', 2800, 9500),
    ('Café da Praça', 'food', 'pix', 600, 2800),
    ('Posto Avenida', 'transport', 'debito', 5000, 18000),
    ('Corrida por aplicativo', 'transport', 'credito', 900, 4200),
    ('Farmácia Saúde Já', 'health', 'debito', 1200, 11000),
    ('Cinema Estação', 'leisure', 'credito', 2200, 7000),
    ('Livraria Página Um', 'leisure', 'pix', 2500, 12000),
    ('Transferência para Ana Exemplo', 'transfer', 'pix', 2000, 15000),
  ];

  static const _buys = [
    ('bitcoin', 'Bitcoin', '0.00080000', 41250000),
    ('ethereum', 'Ethereum', '0.02500000', 1185000),
    ('solana', 'Solana', '0.40000000', 62000),
  ];

  List<Map<String, Object?>> until(DateTime now) {
    final items = <Map<String, Object?>>[];
    final days = now.difference(epoch).inDays;
    for (var index = 0; index <= days; index++) {
      for (final item in _day(index, now)) {
        items.add(item);
      }
    }
    items.sort(
      (a, b) =>
          (b['occurred_at']! as String).compareTo(a['occurred_at']! as String),
    );
    return items;
  }

  /// Soma das compras concluídas: coerente com o próprio extrato.
  List<Map<String, Object?>> positions(DateTime now) {
    final totals = <String, Decimal>{};
    for (final item in until(now)) {
      final asset = item['asset_id'] as String?;
      if (asset == null || item['status'] != 'completed') continue;
      totals[asset] =
          (totals[asset] ?? Decimal.zero) +
          Decimal.parse(item['quantity']! as String);
    }
    return [
      for (final entry in totals.entries)
        {'asset_id': entry.key, 'quantity': entry.value.toString()},
    ];
  }

  Iterable<Map<String, Object?>> _day(int index, DateTime now) sync* {
    final day = DateTime.utc(epoch.year, epoch.month, epoch.day + index);
    final random = _Lcg(index * 7919 + 42);
    var sequence = 0;

    Map<String, Object?>? build(
      String description,
      String category,
      String method,
      int cents,
      int minute, {
      String direction = 'debit',
      bool fixed = false,
      Map<String, Object?> extra = const {},
    }) {
      final at = day.add(Duration(minutes: minute, seconds: random.next(60)));
      final id = 'tx-${index.toString().padLeft(4, '0')}-${++sequence}';
      final roll = random.next(100);
      if (at.isAfter(now)) return null;
      final recent = now.difference(at) < const Duration(hours: 36);
      return {
        'id': id,
        'description': description,
        'amount_cents': cents,
        'direction': direction,
        'status': fixed
            ? 'completed'
            : recent && roll < 45
            ? 'pending'
            : roll >= 96
            ? 'failed'
            : roll >= 91
            ? 'refunded'
            : 'completed',
        'occurred_at': at.toIso8601String(),
        'category': category,
        'method': method,
        ...extra,
      };
    }

    final items = <Map<String, Object?>?>[];
    if (day.day == 5) {
      items.add(
        build(
          'Salário Empresa Fictícia',
          'salary',
          'ted',
          780000,
          11 * 60,
          direction: 'credit',
          fixed: true,
          extra: {'counterparty': 'Empresa Fictícia Ltda.'},
        ),
      );
    }
    if (day.day == 10) {
      items.add(
        build('Aluguel', 'home', 'boleto', 185000, 13 * 60, fixed: true),
      );
    }
    if (day.day == 12) {
      items.add(
        build(
          'Energia elétrica',
          'home',
          'boleto',
          14890,
          14 * 60,
          fixed: true,
        ),
      );
    }
    if (day.day == 15) {
      final (asset, label, quantity, price) = _buys[(day.month) % _buys.length];
      final cents = (Decimal.parse(quantity) * Decimal.fromInt(price))
          .round()
          .toBigInt()
          .toInt();
      items.add(
        build(
          'Compra de $label',
          'crypto',
          'saldo',
          cents,
          15 * 60,
          fixed: true,
          extra: {
            'asset_id': asset,
            'quantity': quantity,
            'unit_price_cents': price,
          },
        ),
      );
    }
    if (random.next(6) == 0) {
      items.add(
        build(
          'Pix recebido de Bruno Exemplo',
          'transfer',
          'pix',
          3000 + random.next(22000),
          16 * 60 + random.next(300),
          direction: 'credit',
          extra: {'counterparty': 'Bruno Exemplo'},
        ),
      );
    }
    final count = 1 + random.next(3);
    for (var i = 0; i < count; i++) {
      final (description, category, method, min, max) =
          _expenses[random.next(_expenses.length)];
      // De 11:00Z a 02:59Z do dia seguinte: cobre a virada local do dia.
      items.add(
        build(
          description,
          category,
          method,
          min + random.next(max - min),
          11 * 60 + random.next(16 * 60),
        ),
      );
    }
    yield* items.nonNulls;
  }
}

/// Gerador próprio: a sequência de `Random(seed)` não é garantida pelo SDK.
class _Lcg {
  _Lcg(int seed) : _state = seed & 0x7fffffff;

  int _state;

  int next(int max) {
    _state = (_state * 1103515245 + 12345) & 0x7fffffff;
    return (_state >> 8) % max;
  }
}
