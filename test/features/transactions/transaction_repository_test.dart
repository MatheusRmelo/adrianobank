import 'dart:async';

import 'package:adrianobank/core/error/failure.dart';
import 'package:adrianobank/core/money/money.dart';
import 'package:adrianobank/core/result/result.dart';
import 'package:adrianobank/core/time/period.dart';
import 'package:adrianobank/features/transactions/data/ledger_dtos.dart';
import 'package:adrianobank/features/transactions/data/ledger_local_datasource.dart';
import 'package:adrianobank/features/transactions/data/ledger_remote_datasource.dart';
import 'package:adrianobank/features/transactions/data/transaction_repository_impl.dart';
import 'package:adrianobank/features/transactions/domain/ledger.dart';
import 'package:adrianobank/features/transactions/domain/transaction_filter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fakes.dart';
import '../../helpers/ledgers.dart';

class _Remote extends Mock implements LedgerRemoteDataSource {}

class _Local extends Mock implements LedgerLocalDataSource {}

void main() {
  late _Remote remote;
  late _Local local;
  late TransactionRepositoryImpl repository;
  final clock = FakeClock();
  final data = ledger([tx()]);
  final meta = LedgerMeta(
    openingBalance: Money.zero,
    syncedAt: clock.now,
    inconsistentItems: 0,
  );
  final range = UtcRange(DateTime.utc(2026), DateTime.utc(2027));

  setUpAll(() {
    registerFallbackValue(data);
    registerFallbackValue(DateTime.utc(2026));
    registerFallbackValue(range);
    registerFallbackValue(const TransactionFilter());
  });

  setUp(() {
    remote = _Remote();
    local = _Local();
    repository = TransactionRepositoryImpl(remote, local, clock);
    when(() => local.replace(any(), any())).thenAnswer((_) async => meta);
  });

  test('sincroniza e grava com o horário do relógio', () async {
    when(remote.fetchAll).thenAnswer((_) async => Ok(data));
    final result = await repository.sync();
    expect(result.fold((v) => v, (_) => null), meta);
    verify(() => local.replace(data, clock.now)).called(1);
  });

  test('sincronizações simultâneas compartilham a mesma', () async {
    final gate = Completer<Result<RemoteLedger>>();
    when(remote.fetchAll).thenAnswer((_) => gate.future);
    final both = Future.wait([repository.sync(), repository.sync()]);
    gate.complete(Ok(data));
    await both;
    verify(remote.fetchAll).called(1);
    await repository.sync();
    verify(remote.fetchAll).called(1);
  });

  test('falha remota não toca no cache', () async {
    when(remote.fetchAll).thenAnswer((_) async => const Err(NetworkFailure()));
    expect((await repository.sync()).failureOrNull, const NetworkFailure());
    verifyNever(() => local.replace(any(), any()));
  });

  test('erro ao gravar vira CacheFailure', () async {
    when(remote.fetchAll).thenAnswer((_) async => Ok(data));
    when(() => local.replace(any(), any())).thenThrow(Exception('disco'));
    expect((await repository.sync()).failureOrNull, const CacheFailure());
  });

  test('exceção inesperada não escapa', () async {
    when(remote.fetchAll).thenThrow(StateError('x'));
    expect((await repository.sync()).failureOrNull, const UnexpectedFailure());
  });

  test('leituras e streams convertem erro em CacheFailure', () async {
    when(() => local.snapshot(any(), any())).thenThrow(Exception());
    when(() => local.page(filter: any(named: 'filter'), limit: 1))
        .thenThrow(Exception());
    when(local.watchMeta).thenAnswer((_) => Stream.error(Exception()));
    when(() => local.watchById('a')).thenAnswer((_) => Stream.value(tx()));

    expect(
      (await repository.snapshot(range)).failureOrNull,
      const CacheFailure(),
    );
    expect(
      (await repository.page(
        filter: const TransactionFilter(),
        limit: 1,
      )).failureOrNull,
      const CacheFailure(),
    );
    expect(
      (await repository.watchMeta().first).failureOrNull,
      const CacheFailure(),
    );
    expect(
      (await repository.watchById('a').first).fold((v) => v, (_) => null),
      tx(),
    );
  });
}
