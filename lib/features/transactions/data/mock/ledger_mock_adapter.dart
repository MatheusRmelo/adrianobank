import '../../../../core/network/mock_scenario.dart';
import '../../../../core/time/clock.dart';
import 'ledger_generator.dart';

/// Backend simulado do extrato.
class LedgerMockAdapter extends MockAdapter {
  LedgerMockAdapter(super.controller, this._clock);

  static const _generator = LedgerGenerator();

  final Clock _clock;

  @override
  Object? handle(Uri uri) => switch (uri.path) {
    '/v1/account' => {
      'opening_balance_cents': LedgerGenerator.openingBalanceCents,
    },
    '/v1/transactions' => _transactions(uri.queryParameters),
    '/v1/positions' => {'data': _generator.positions(_clock.nowUtc())},
    _ => null,
  };

  /// O cursor fixa o instante da consulta: as páginas não se deslocam.
  Object _transactions(Map<String, String> query) {
    final limit = (int.tryParse(query['limit'] ?? '') ?? 50).clamp(1, 200);
    final cursor = (query['cursor'] ?? '').split('_');
    final asOf = cursor.length == 2
        ? DateTime.fromMillisecondsSinceEpoch(
            int.parse(cursor.first),
            isUtc: true,
          )
        : _clock.nowUtc();
    final offset = cursor.length == 2 ? int.parse(cursor.last) : 0;
    final all = _generator.until(asOf);
    final end = offset + limit;
    return {
      'data': all.skip(offset).take(limit).toList(),
      'next_cursor': end < all.length
          ? '${asOf.millisecondsSinceEpoch}_$end'
          : null,
    };
  }
}
