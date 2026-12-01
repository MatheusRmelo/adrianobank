import '../../../core/error/failure.dart';
import '../../../core/result/cancel_signal.dart';
import '../../../core/result/guard.dart';
import '../../../core/result/result.dart';
import '../../../core/time/clock.dart';
import '../domain/asset_position.dart';
import '../domain/market.dart';
import '../domain/market_repository.dart';
import 'market_local_datasource.dart';
import 'market_remote_datasource.dart';

class MarketRepositoryImpl implements MarketRepository {
  const MarketRepositoryImpl(this._remote, this._local, this._clock);

  static const quotesTtl = Duration(minutes: 5);
  static const historyTtl = Duration(hours: 6);

  /// Protege a cota contra pull-to-refresh repetido.
  static const minRefreshInterval = Duration(seconds: 30);

  final MarketRemoteDataSource _remote;
  final MarketLocalDataSource _local;
  final Clock _clock;

  @override
  Stream<Result<List<Position>>> watchPositions() =>
      guardCacheStream(_local.watchPositions());

  @override
  Stream<Result<AssetLedger>> watchAsset(CryptoAsset asset) =>
      guardCacheStream(_local.watchAsset(asset));

  @override
  Future<Result<Cached<List<Quote>>>> quotes({
    bool force = false,
    CancelSignal? cancel,
  }) => _cacheFirst(
    read: _local.quotes,
    fetch: () => _remote.quotes(cancel: cancel),
    save: _local.saveQuotes,
    ttl: force ? minRefreshInterval : quotesTtl,
  );

  @override
  Future<Result<Cached<List<PricePoint>>>> history(
    CryptoAsset asset, {
    CancelSignal? cancel,
  }) => _cacheFirst(
    read: () => _local.history(asset),
    fetch: () => _remote.history(asset, cancel: cancel),
    save: (points, at) => _local.saveHistory(asset, points, at),
    ttl: historyTtl,
  );

  /// Cache válido → rede → cache vencido, sinalizado como desatualizado.
  Future<Result<Cached<T>>> _cacheFirst<T>({
    required Future<Cached<T>?> Function() read,
    required Future<Result<T>> Function() fetch,
    required Future<void> Function(T value, DateTime at) save,
    required Duration ttl,
  }) async {
    final cached = await read();
    final now = _clock.nowUtc();
    if (cached != null) {
      final age = now.difference(cached.fetchedAt);
      // Idade negativa: o relógio voltou; não dá para confiar no prazo.
      if (!age.isNegative && age < ttl) return Ok(cached);
    }

    final result = await fetch();
    switch (result) {
      case Ok(:final value):
        // Falha ao gravar o cache não invalida o dado recém-obtido.
        await guardCache(() => save(value, now));
        return Ok(Cached(value, fetchedAt: now));
      case Err(failure: CancelledFailure()):
        return const Err(CancelledFailure());
      case Err(:final failure):
        return cached == null
            ? Err(failure)
            : Ok(
                Cached(
                  cached.value,
                  fetchedAt: cached.fetchedAt,
                  isStale: true,
                ),
              );
    }
  }
}
