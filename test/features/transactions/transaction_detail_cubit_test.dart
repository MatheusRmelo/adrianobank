import 'dart:async';

import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/result/result.dart';
import 'package:adrianobank/features/transactions/domain/transaction.dart';
import 'package:adrianobank/features/transactions/presentation/detail/transaction_detail_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fakes.dart';
import '../../helpers/mocks.dart';

void main() {
  test('acompanha mudanças, ausência e falha', () async {
    final repository = MockTransactions();
    final source = StreamController<Result<Transaction?>>();
    when(() => repository.watchById('a')).thenAnswer((_) => source.stream);
    final cubit = TransactionDetailCubit(repository, 'a');
    expect(cubit.state, const DetailLoading());
    for (final (result, state) in <(Result<Transaction?>, Object)>[
      (Ok(tx(status: TransactionStatus.pending)), isA<DetailReady>()),
      (Ok(tx()), DetailReady(tx())),
      (const Ok(null), const DetailNotFound()),
      (const Err(CacheFailure()), const DetailFailure(CacheFailure())),
    ]) {
      source.add(result);
      await pumpEventQueue();
      expect(cubit.state, state);
    }
    await cubit.close();
    expect(source.hasListener, isFalse);
  });

  test('id inválido nem consulta o banco', () async {
    final repository = MockTransactions();
    final cubit = TransactionDetailCubit(repository, '../x');
    expect(cubit.state, const DetailNotFound());
    verifyNever(() => repository.watchById(any()));
    await cubit.close();
  });
}
