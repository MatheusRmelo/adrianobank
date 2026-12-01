import '../../../core/error/failure.dart';
import '../../../core/result/guard.dart';
import '../../../core/result/result.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/period.dart';
import '../domain/ledger.dart';
import '../domain/transaction.dart';
import '../domain/transaction_filter.dart';
import '../domain/transaction_repository.dart';
import 'ledger_local_datasource.dart';
import 'ledger_remote_datasource.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl(this._remote, this._local, this._clock);

  final LedgerRemoteDataSource _remote;
  final LedgerLocalDataSource _local;
  final Clock _clock;

  Future<Result<LedgerMeta>>? _syncing;

  @override
  Stream<Result<LedgerMeta?>> watchMeta() =>
      guardCacheStream(_local.watchMeta());

  @override
  Stream<Result<Transaction?>> watchById(String id) =>
      guardCacheStream(_local.watchById(id));

  @override
  Future<Result<LedgerSnapshot?>> snapshot(UtcRange range, {int recent = 5}) =>
      guardCache(() => _local.snapshot(range, recent));

  @override
  Future<Result<TransactionPage>> page({
    required TransactionFilter filter,
    required int limit,
    UtcRange? range,
    PageCursor? after,
  }) => guardCache(
    () => _local.page(filter: filter, limit: limit, range: range, after: after),
  );

  @override
  Future<Result<LedgerMeta>> sync() =>
      _syncing ??= _sync().whenComplete(() => _syncing = null);

  Future<Result<LedgerMeta>> _sync() async {
    try {
      final remote = await _remote.fetchAll();
      return switch (remote) {
        Ok(:final value) => await guardCache(
          () => _local.replace(value, _clock.nowUtc()),
        ),
        Err(:final failure) => Err(failure),
      };
    } on Object {
      return const Err(UnexpectedFailure());
    }
  }
}
