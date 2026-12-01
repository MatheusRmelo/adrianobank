import '../../../core/error/failure.dart';
import '../../../core/money/money.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/json_reader.dart';
import '../../../core/result/result.dart';
import '../domain/transaction.dart';
import 'ledger_dtos.dart';

abstract interface class LedgerRemoteDataSource {
  Future<Result<RemoteLedger>> fetchAll();
}

class ApiLedgerDataSource implements LedgerRemoteDataSource {
  const ApiLedgerDataSource(this._client);

  static const _pageSize = 200;
  static const _maxPages = 1000;

  final ApiClient _client;

  @override
  Future<Result<RemoteLedger>> fetchAll() async {
    try {
      final account = JsonReader.of(await _get('/v1/account'));
      final opening = Money(account.integer('opening_balance_cents'));
      final transactions = <String, Transaction>{};
      var inconsistent = 0;

      String? cursor;
      final visited = <String>{};
      do {
        final page = JsonReader.of(
          await _get('/v1/transactions', {
            'limit': '$_pageSize',
            'cursor': ?cursor,
          }),
        );
        for (final json in page.list('data')) {
          try {
            final item = TransactionDto.parse(json);
            if (item.status == TransactionStatus.unknown) inconsistent++;
            // Id repetido contaria duas vezes no saldo.
            if (transactions.containsKey(item.id)) {
              inconsistent++;
            } else {
              transactions[item.id] = item;
            }
          } on FormatException {
            inconsistent++;
          }
        }
        cursor = page.optionalString('next_cursor');
        if (cursor != null &&
            (!visited.add(cursor) || visited.length >= _maxPages)) {
          throw const FormatException('next_cursor');
        }
      } while (cursor != null);

      final positions = <String, PositionDto>{};
      for (final json in JsonReader.of(
        await _get('/v1/positions'),
      ).list('data')) {
        try {
          final item = PositionDto.parse(json);
          positions[item.assetId] = item;
        } on FormatException {
          inconsistent++;
        }
      }

      return Ok(
        RemoteLedger(
          openingBalance: opening,
          transactions: transactions.values.toList(),
          positions: positions.values.toList(),
          inconsistentItems: inconsistent,
        ),
      );
    } on _Abort catch (abort) {
      return Err(abort.failure);
    } on FormatException {
      return const Err(InvalidDataFailure());
    }
  }

  Future<Object?> _get(
    String path, [
    Map<String, String> query = const {},
  ]) async {
    final result = await _client.get(path, query: query);
    return result.fold((value) => value, (failure) => throw _Abort(failure));
  }
}

/// Interrompe a paginação; não sai deste arquivo.
class _Abort implements Exception {
  const _Abort(this.failure);

  final Failure failure;
}
