import '../../../core/result/cancel_signal.dart';
import '../../../core/result/result.dart';
import 'asset_position.dart';
import 'market.dart';

abstract interface class MarketRepository {
  Stream<Result<List<Position>>> watchPositions();

  Stream<Result<AssetLedger>> watchAsset(CryptoAsset asset);

  Future<Result<Cached<List<Quote>>>> quotes({
    bool force,
    CancelSignal? cancel,
  });

  Future<Result<Cached<List<PricePoint>>>> history(
    CryptoAsset asset, {
    CancelSignal? cancel,
  });
}
