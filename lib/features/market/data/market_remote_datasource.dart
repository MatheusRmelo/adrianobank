import '../../../core/error/failure.dart';
import '../../../core/network/api_client.dart';
import '../../../core/result/cancel_signal.dart';
import '../../../core/result/result.dart';
import '../domain/market.dart';
import 'market_dtos.dart';

abstract interface class MarketRemoteDataSource {
  Future<Result<List<Quote>>> quotes({CancelSignal? cancel});

  Future<Result<List<PricePoint>>> history(
    CryptoAsset asset, {
    CancelSignal? cancel,
  });
}

class CoinGeckoDataSource implements MarketRemoteDataSource {
  const CoinGeckoDataSource(this._client);

  final ApiClient _client;

  /// Uma chamada para todos os ativos, para poupar a cota.
  @override
  Future<Result<List<Quote>>> quotes({CancelSignal? cancel}) => _fetch(
    '/simple/price',
    {
      'ids': CryptoAsset.values.map((asset) => asset.id).join(','),
      'vs_currencies': 'brl',
      'include_24hr_change': 'true',
      'include_last_updated_at': 'true',
      'precision': '2',
    },
    QuotesDto.parse,
    cancel,
  );

  @override
  Future<Result<List<PricePoint>>> history(
    CryptoAsset asset, {
    CancelSignal? cancel,
  }) => _fetch(
    '/coins/${asset.id}/market_chart',
    const {
      'vs_currency': 'brl',
      'days': '30',
      'interval': 'daily',
      'precision': '2',
    },
    HistoryDto.parse,
    cancel,
  );

  Future<Result<T>> _fetch<T>(
    String path,
    Map<String, String> query,
    T Function(Object? json) parse,
    CancelSignal? cancel,
  ) async {
    final result = await _client.get(path, query: query, cancel: cancel);
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        try {
          return Ok(parse(value));
        } on FormatException {
          return const Err(InvalidDataFailure());
        }
    }
  }
}
