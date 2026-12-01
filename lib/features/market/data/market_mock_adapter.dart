import '../../../core/network/mock_scenario.dart';
import '../../../core/time/clock.dart';

/// Imita o formato da CoinGecko no ambiente dev, sem consumir cota.
class MarketMockAdapter extends MockAdapter {
  MarketMockAdapter(super.controller, this._clock);

  static const _prices = {
    'bitcoin': 337487.46,
    'ethereum': 9371.37,
    'solana': 407.58,
  };

  final Clock _clock;

  @override
  Object? handle(Uri uri) {
    final now = _clock.nowUtc();
    if (uri.path.endsWith('/simple/price')) {
      return {
        for (final entry in _prices.entries)
          entry.key: {
            'brl': entry.value,
            'brl_24h_change': 1.25,
            'last_updated_at': now.millisecondsSinceEpoch ~/ 1000,
          },
      };
    }
    final id = uri.pathSegments.length >= 2
        ? uri.pathSegments[uri.pathSegments.length - 2]
        : '';
    final price = _prices[id];
    if (price == null) return null;
    return {
      'prices': [
        for (var i = 30; i >= 0; i--)
          [
            now.subtract(Duration(days: i)).millisecondsSinceEpoch,
            price * (1 + ((i * 37) % 11 - 5) / 100),
          ],
      ],
    };
  }
}
