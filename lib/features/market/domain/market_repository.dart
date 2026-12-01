import '../../../core/result/cancel_signal.dart';
import '../../../core/result/result.dart';
import 'market.dart';

abstract interface class MarketRepository {
  Stream<Result<List<Position>>> watchPositions();

  Future<Result<Cached<List<Quote>>>> quotes({
    bool force,
    CancelSignal? cancel,
  });

  Future<Result<Cached<List<PricePoint>>>> history(
    CryptoAsset asset, {
    CancelSignal? cancel,
  });
}
